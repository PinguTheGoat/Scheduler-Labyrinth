import math
import os
import random
import struct
import wave
from pathlib import Path

ROOT = Path(r"c:\Users\l3br0\Desktop\leb folder\college\2nd year\2nd sem\Operating Systems\Finals\scheduler's-labyrinth")
BGM_DIR = ROOT / "audio" / "bgm"
SFX_DIR = ROOT / "audio" / "sfx"
BGM_DIR.mkdir(parents=True, exist_ok=True)
SFX_DIR.mkdir(parents=True, exist_ok=True)

SR = 22050

NOTE_MAP = {}
NAMES = ["C", "C#", "D", "D#", "E", "F", "F#", "G", "G#", "A", "A#", "B"]
for octave in range(1, 8):
    for i, name in enumerate(NAMES):
        midi = (octave + 1) * 12 + i
        NOTE_MAP[f"{name}{octave}"] = 440.0 * (2.0 ** ((midi - 69) / 12.0))


def write_wav(path: Path, samples: list[float]) -> None:
    peak = max((abs(s) for s in samples), default=1.0)
    scale = 0.85 / max(1.0, peak)
    pcm = bytearray()
    for s in samples:
        val = max(-1.0, min(1.0, s * scale))
        pcm += struct.pack("<h", int(val * 32767))
    with wave.open(str(path), "wb") as wf:
        wf.setnchannels(1)
        wf.setsampwidth(2)
        wf.setframerate(SR)
        wf.writeframes(bytes(pcm))


def osc_pulse(phase: float, duty: float = 0.5) -> float:
    return 1.0 if (phase % 1.0) < duty else -1.0


def osc_tri(phase: float) -> float:
    p = phase % 1.0
    return 4.0 * p - 1.0 if p < 0.5 else 3.0 - 4.0 * p


def osc_sine(phase: float) -> float:
    return math.sin(2.0 * math.pi * phase)


def env_adsr(t: float, dur: float, a: float = 0.01, d: float = 0.08, s: float = 0.65, r: float = 0.05) -> float:
    if t < 0.0 or t >= dur:
        return 0.0
    if t < a:
        return t / max(1e-5, a)
    if t < a + d:
        return 1.0 - (1.0 - s) * ((t - a) / max(1e-5, d))
    if t > dur - r:
        return s * max(0.0, (dur - t) / max(1e-5, r))
    return s


def render_bgm(path: Path, bpm: float, lead_notes: list, bass_notes: list, lead_duty: float = 0.25) -> None:
    beat_sec = 60.0 / bpm
    step_sec = beat_sec / 2.0  # 8th notes
    total_steps = max(len(lead_notes), len(bass_notes))
    total_samples = int(total_steps * step_sec * SR)
    buf = [0.0] * total_samples

    def add_track(notes, is_bass=False):
        phase = 0.0
        for idx, n in enumerate(notes):
            if n is None:
                continue
            freq = NOTE_MAP[n]
            start_i = int(idx * step_sec * SR)
            dur = step_sec * (0.92 if not is_bass else 0.85)
            n_samp = int(dur * SR)
            for k in range(n_samp):
                pos = start_i + k
                if pos >= total_samples:
                    break
                t = k / SR
                phase += freq / SR
                w = osc_tri(phase) * 0.42 if is_bass else osc_pulse(phase, lead_duty) * 0.24
                e = env_adsr(t, dur, 0.012, 0.06, 0.6, 0.05)
                buf[pos] += w * e

    add_track(lead_notes, is_bass=False)
    add_track(bass_notes, is_bass=True)
    write_wav(path, buf)


def render_sfx_sweep(path: Path, f0: float, f1: float, dur: float, wave_fn, vol: float = 0.45) -> None:
    n = int(dur * SR)
    buf = []
    phase = 0.0
    for i in range(n):
        t = i / SR
        u = t / dur
        f = f0 + (f1 - f0) * u
        phase += f / SR
        e = env_adsr(t, dur, 0.005, dur * 0.3, 0.5, dur * 0.25)
        buf.append(wave_fn(phase) * e * vol)
    write_wav(path, buf)


def render_sfx_arp(path: Path, notes: list[str], step_dur: float, vol: float = 0.4) -> None:
    total = int(len(notes) * step_dur * SR)
    buf = [0.0] * total
    for idx, note in enumerate(notes):
        f = NOTE_MAP[note]
        start = int(idx * step_dur * SR)
        n = int(step_dur * 1.15 * SR)
        phase = 0.0
        for k in range(n):
            if start + k >= total:
                break
            t = k / SR
            phase += f / SR
            e = env_adsr(t, step_dur * 1.15, 0.005, 0.03, 0.55, 0.04)
            buf[start + k] += osc_pulse(phase, 0.25) * e * vol
    write_wav(path, buf)


def render_noise_hit(path: Path, dur: float, f_tone: float = 140.0, vol: float = 0.5) -> None:
    rng = random.Random(42)
    n = int(dur * SR)
    buf = []
    phase = 0.0
    for i in range(n):
        t = i / SR
        phase += (f_tone * (1.0 - 0.5 * (t / dur))) / SR
        e = math.exp(-t * (8.0 / dur))
        noise = rng.uniform(-1.0, 1.0) * 0.45
        tone = osc_tri(phase) * 0.55
        buf.append((noise + tone) * e * vol)
    write_wav(path, buf)


# 1. BGM Tracks (seamless 32-step loops)
render_bgm(
    BGM_DIR / "title.wav",
    bpm=104,
    lead_notes=[
        "E4", "G4", "B4", "E5", "D5", "B4", "G4", "B4",
        "C4", "E4", "G4", "C5", "B4", "G4", "E4", "G4",
        "A3", "C4", "E4", "A4", "G4", "E4", "C4", "E4",
        "B3", "D#4", "F#4", "B4", "A4", "F#4", "D#4", "F#4",
    ],
    bass_notes=[
        "E2", None, "E2", None, "E2", None, "G2", None,
        "C2", None, "C2", None, "C2", None, "G2", None,
        "A2", None, "A2", None, "A2", None, "E2", None,
        "B2", None, "B2", None, "B2", None, "F#2", None,
    ],
    lead_duty=0.25,
)

render_bgm(
    BGM_DIR / "forest.wav",
    bpm=112,
    lead_notes=[
        "D4", "F4", "A4", None, "G4", "F4", "E4", "D4",
        "F4", "A4", "C5", None, "A4", "G4", "F4", None,
        "G4", "A#4", "D5", None, "C5", "A#4", "A4", "G4",
        "A4", "G4", "F4", "E4", "D4", None, "A3", None,
    ],
    bass_notes=[
        "D2", None, "A2", None, "D2", None, "A2", None,
        "F2", None, "C3", None, "F2", None, "C3", None,
        "G2", None, "D3", None, "G2", None, "D3", None,
        "A2", None, "E3", None, "D2", None, "A2", None,
    ],
    lead_duty=0.5,
)

render_bgm(
    BGM_DIR / "battle.wav",
    bpm=138,
    lead_notes=[
        "E4", "E4", "G4", "A4", "B4", None, "A4", "G4",
        "E4", "G4", "B4", "D5", "C5", "B4", "A4", None,
        "C5", "B4", "A4", "G4", "F#4", "G4", "A4", "B4",
        "E4", "G4", "F#4", "D#4", "E4", None, "B3", None,
    ],
    bass_notes=[
        "E2", "E3", "E2", "E3", "E2", "E3", "G2", "B2",
        "C2", "C3", "C2", "C3", "A2", "A3", "A2", "E2",
        "A2", "A3", "A2", "A3", "D2", "D3", "D2", "F#2",
        "B2", "B3", "B2", "F#2", "E2", "G2", "B2", "E3",
    ],
    lead_duty=0.25,
)

render_bgm(
    BGM_DIR / "boss.wav",
    bpm=152,
    lead_notes=[
        "A4", "C5", "E5", "A5", "G#5", "E5", "C5", "E5",
        "F4", "A4", "C5", "F5", "E5", "C5", "A4", "C5",
        "D4", "F4", "A4", "D5", "C5", "A4", "F4", "A4",
        "E4", "G#4", "B4", "E5", "D5", "B4", "G#4", "E4",
    ],
    bass_notes=[
        "A2", "A2", "A3", "A2", "A2", "A3", "E2", "A2",
        "F2", "F2", "F3", "F2", "F2", "F3", "C2", "F2",
        "D2", "D2", "D3", "D2", "D2", "D3", "A2", "D2",
        "E2", "E2", "E3", "E2", "G#2", "B2", "E3", "E2",
    ],
    lead_duty=0.125,
)

render_bgm(
    BGM_DIR / "victory.wav",
    bpm=118,
    lead_notes=[
        "C5", None, "E5", "G5", "C6", None, "B5", "G5",
        "A5", None, "F5", "C5", "G5", None, "E5", None,
        "F5", "G5", "A5", "F5", "E5", "D5", "C5", "E5",
        "D5", None, "G5", "B5", "C6", None, None, None,
    ],
    bass_notes=[
        "C3", None, "G3", None, "C3", None, "G3", None,
        "F3", None, "C4", None, "C3", None, "G3", None,
        "F3", None, "F3", None, "C3", None, "C3", None,
        "G2", None, "G3", None, "C3", None, "G3", None,
    ],
    lead_duty=0.5,
)

# 2. SFX
render_sfx_sweep(SFX_DIR / "jump.wav", 210.0, 520.0, 0.14, lambda p: osc_pulse(p, 0.25), 0.4)
render_noise_hit(SFX_DIR / "land.wav", 0.08, 110.0, 0.35)
render_sfx_sweep(SFX_DIR / "dash.wav", 680.0, 220.0, 0.16, osc_tri, 0.45)
render_noise_hit(SFX_DIR / "step.wav", 0.045, 95.0, 0.22)
render_sfx_arp(SFX_DIR / "shard.wav", ["E5", "G#5", "B5", "E6"], 0.055, 0.42)
render_sfx_arp(SFX_DIR / "heal.wav", ["C5", "E5", "G5", "C6"], 0.075, 0.4)
render_sfx_sweep(SFX_DIR / "ui_hover.wav", 480.0, 560.0, 0.045, osc_sine, 0.25)
render_sfx_sweep(SFX_DIR / "ui_click.wav", 620.0, 880.0, 0.065, lambda p: osc_pulse(p, 0.25), 0.32)
render_sfx_sweep(SFX_DIR / "dialog_blip.wav", 420.0, 440.0, 0.035, lambda p: osc_pulse(p, 0.25), 0.20)
render_sfx_arp(SFX_DIR / "attack_hit.wav", ["C5", "G5"], 0.055, 0.45)
render_sfx_arp(SFX_DIR / "crit_hit.wav", ["E5", "G#5", "B5", "E6"], 0.045, 0.5)
render_noise_hit(SFX_DIR / "player_hurt.wav", 0.22, 160.0, 0.55)
render_sfx_sweep(SFX_DIR / "timer_tick.wav", 900.0, 850.0, 0.04, osc_sine, 0.28)
render_sfx_arp(SFX_DIR / "stage_clear.wav", ["C5", "E5", "G5", "C6", "E6"], 0.08, 0.48)
render_sfx_arp(SFX_DIR / "skill_use.wav", ["D5", "F#5", "A5", "D6"], 0.05, 0.4)

print("Generated all BGM and SFX WAV files.")
