#!/usr/bin/env python3
"""Build gapless Vorbis loops from the preserved user MP3s.

Requires Python 3, NumPy and FFmpeg. Run from any directory. Source ranges were
selected by rhythmic phase and chroma similarity, excluding intro/outro silence.
"""
import hashlib
import json
from pathlib import Path
import subprocess
import numpy as np

RATE = 48000
MUSIC = Path(__file__).resolve().parents[1] / 'sound' / 'music'
EDITS = [
    ('menu', 'Island Menu Theme.mp3', 16.794664196940516, 142.98969287762586, 2.868068833651943, 83.68, 44),
    ('village', 'Island Game Loop.mp3', 47.25445576066109, 169.46960534690905, 3.055378739656199, 78.55, 40),
    ('arena', 'Pixelated Kulintang Clash.mp3', 9.694841910916176, 54.0059427648269, 1.8462958689129496, 129.99, 24),
]


def decode(path):
    raw = subprocess.check_output([
        'ffmpeg', '-nostdin', '-v', 'error', '-i', str(path), '-map', '0:a:0',
        '-ar', str(RATE), '-ac', '2', '-f', 'f32le', '-',
    ])
    return np.frombuffer(raw, dtype='<f4').reshape(-1, 2).copy()


def encode(samples, destination):
    subprocess.run([
        'ffmpeg', '-nostdin', '-v', 'error', '-y', '-f', 'f32le', '-ar', str(RATE),
        '-ac', '2', '-i', '-', '-map_metadata', '-1', '-c:a', 'libvorbis',
        '-q:a', '7', str(destination),
    ], input=samples.astype('<f4').tobytes(), check=True)


def build():
    out = MUSIC / 'loops'
    out.mkdir(exist_ok=True)
    entries = []
    for role, source, start, end, fade, bpm, bars in EDITS:
        source_path = MUSIC / source
        x = decode(source_path)
        s, e, n = [round(v * RATE) for v in (start, end, fade)]
        assert 0 <= s - n < s < e <= len(x)
        loop = x[s:e].copy()
        tail = x[e-n:e].astype(np.float64)
        preroll = x[s-n:s].astype(np.float64)
        # Smooth weights have zero slope at both ends. The end of the blend
        # follows the source immediately preceding the chosen loop start, so
        # wrapping back to the first sample continues that same source waveform.
        w = (0.5 - 0.5 * np.cos(np.linspace(0, np.pi, n)))[:, None]
        rho = float(np.sum(tail * preroll) / max(
            np.sqrt(np.sum(tail**2) * np.sum(preroll**2)), 1e-12))
        rho = float(np.clip(rho, -0.25, 0.95))
        power = np.sqrt(np.maximum((1-w)**2 + w**2 + 2*rho*w*(1-w), 0.1))
        loop[-n:] = ((1-w)*tail + w*preroll) / power
        gain = min(1.0, 0.90 / max(float(np.max(np.abs(loop))), 1e-9))
        loop *= gain
        target = out / f'{role}_loop.ogg'
        encode(loop, target)
        decoded = decode(target)
        assert len(decoded) == len(loop), (role, len(decoded), len(loop))
        assert np.isfinite(decoded).all() and np.max(np.abs(decoded)) < 0.999
        # Check the encoded wrap against actual adjacent-sample slopes nearby.
        jump = float(np.max(np.abs(decoded[0] - decoded[-1])))
        window = np.concatenate((decoded[-4800:], decoded[:4800]))
        slope_p99 = float(np.quantile(np.abs(np.diff(window, axis=0)), 0.99))
        assert jump < max(0.025, 3*slope_p99), (role, jump, slope_p99)
        rms = np.sqrt(np.mean(window**2))
        assert rms > 0.01, (role, 'quiet seam')
        entries.append({
            'role': role, 'file': target.name, 'source': source,
            'source_sha256': hashlib.sha256(source_path.read_bytes()).hexdigest(),
            'sample_rate': RATE, 'channels': 2, 'frames': len(loop),
            'duration_seconds': len(loop)/RATE, 'estimated_bpm': bpm,
            'estimated_bars': bars, 'source_start_frame': s,
            'source_end_frame_exclusive': e, 'crossfade_frames': n,
            'gain': gain, 'decoded_wrap_jump': jump,
            'near_seam_adjacent_difference_p99': slope_p99,
            'seam_rms': float(rms),
        })
        print(f'{role}: {len(loop)/RATE:.3f}s, seam jump {jump:.6f}, peak {np.max(np.abs(decoded)):.4f}')
    (out / 'manifest.json').write_text(json.dumps({
        'format': 'Ogg Vorbis, stereo, 48000 Hz',
        'loop_offset_seconds': 0,
        'method': 'Same-phase passage selection with one estimated bar of raised-cosine, correlation-compensated tail-to-preroll crossfade; whole-file repeat.',
        'tracks': entries,
    }, indent=2) + '\n')


if __name__ == '__main__':
    build()
