"""Genere la bande-son chiptune 16 bits d'EVAL'ARCADE (stdlib Python uniquement).

Usage : py tools/generate_audio.py --out assets/audio

Aucune banque sonore tierse : tout est synthetise (ondes carrees / triangles).
"""

import argparse
import math
import os
import struct
import wave

RATE = 22050


def note_freq(midi):
    return 440.0 * (2.0 ** ((midi - 69) / 12.0))


def tone(freq, dur, kind="square", vol=0.22, attack=0.006, release=0.04):
    n = max(1, int(dur * RATE))
    out = []
    phase = 0.0
    for i in range(n):
        t = i / RATE
        a = min(1.0, t / attack) if attack else 1.0
        r = min(1.0, (dur - t) / release) if release else 1.0
        env = max(0.0, min(a, r))
        if kind == "square":
            s = 1.0 if (phase % 1.0) < 0.5 else -1.0
        elif kind == "triangle":
            s = 2.0 * abs((phase % 1.0) * 2.0 - 1.0) - 1.0
        elif kind == "saw":
            s = 2.0 * (phase % 1.0) - 1.0
        else:
            s = math.sin(2.0 * math.pi * phase)
        out.append(s * env * vol)
        phase += freq / RATE
    return out


def silence(dur):
    return [0.0] * max(1, int(dur * RATE))


def mix(*tracks):
    n = max(len(t) for t in tracks)
    out = [0.0] * n
    for track in tracks:
        for i, v in enumerate(track):
            out[i] += v
    peak = max(1e-6, max(abs(v) for v in out))
    if peak > 0.95:
        out = [v * 0.95 / peak for v in out]
    return out


def melody(notes, beat, kind="square", vol=0.18):
    out = []
    for midi, length in notes:
        if midi is None:
            out += silence(beat * length)
        else:
            out += tone(note_freq(midi), beat * length * 0.96, kind, vol, 0.008, 0.03)
            out += silence(beat * length * 0.04)
    return out


def write_wav(path, samples):
    with wave.open(path, "wb") as w:
        w.setnchannels(1)
        w.setsampwidth(2)
        w.setframerate(RATE)
        w.writeframes(b"".join(struct.pack("<h", int(max(-1.0, min(1.0, v)) * 32767)) for v in samples))
    print("AUDIO ->", path)


def make_title():
    beat = 0.16
    lead = [(m, 1) for m in [69, 72, 76, 72, 74, 77, 81, 77, 69, 72, 76, 79, 77, 76, 74, 72]] * 2
    bass = [(m, 2) for m in [45, 45, 48, 48, 41, 41, 43, 43]] * 2
    arp = [(m, 0.5) for m in [57, 60, 64, 60, 57, 61, 64, 61]] * 8
    return mix(melody(lead, beat, "square", 0.16),
               melody(bass, beat, "triangle", 0.24),
               melody(arp, beat, "square", 0.055))


def make_game():
    beat = 0.15
    lead = [(m, 1) for m in [64, 67, 71, 67, 69, 72, 76, 72, 64, 67, 71, 74, 72, 71, 69, 67]] * 2
    bass = [(m, 2) for m in [40, 40, 43, 43, 38, 38, 41, 41]] * 2
    pulse = [(None if i % 4 else 84, 0.5) for i in range(32)]
    return mix(melody(lead, beat, "square", 0.13),
               melody(bass, beat, "triangle", 0.22),
               melody(pulse, beat, "square", 0.035))


def make_result():
    beat = 0.18
    lead = [(m, 1) for m in [60, 64, 67, 72, 71, 74, 79, 76, 72, 76, 79, 84, 83, 79, 76, 72]]
    bass = [(m, 2) for m in [48, 48, 53, 53, 55, 55, 48, 48]]
    return mix(melody(lead, beat, "square", 0.17),
               melody(bass, beat, "triangle", 0.23))


def make_sfx():
    sfx = {}
    sfx["select"] = tone(880, 0.06, "square", 0.16, 0.002, 0.01)
    sfx["confirm"] = tone(660, 0.06, "square", 0.18) + tone(990, 0.09, "square", 0.16)
    sfx["correct"] = sum((tone(f, 0.10, "square", 0.14) for f in (659, 784, 988, 1319)), [])
    sfx["wrong"] = tone(220, 0.18, "saw", 0.14) + tone(196, 0.22, "square", 0.10)
    sfx["tick"] = tone(1500, 0.025, "square", 0.08, 0.001, 0.005)
    sfx["start"] = sum((tone(f, 0.14, "square", 0.15) for f in (523, 659, 784)), []) + tone(1047, 0.30, "square", 0.16)
    sfx["page"] = tone(500, 0.04, "triangle", 0.12) + tone(700, 0.05, "triangle", 0.10)
    return sfx


def main():
    ap = argparse.ArgumentParser()
    ap.add_argument("--out", default="assets/audio")
    args = ap.parse_args()
    out = os.path.abspath(args.out)
    os.makedirs(out, exist_ok=True)
    for name, data in {
        "music_title.wav": make_title(),
        "music_game.wav": make_game(),
        "music_result.wav": make_result(),
    }.items():
        write_wav(os.path.join(out, name), data)
    for name, data in make_sfx().items():
        write_wav(os.path.join(out, "sfx_%s.wav" % name), data)
    print("TERMINE : 10 fichiers audio dans", out)


if __name__ == "__main__":
    main()
