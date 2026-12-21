"""Rebuild only the Sky Market and Switchyard scores.

Run python3 -B tools/render_districts.py with NumPy, SciPy and FFmpeg.
Each piece is 32 bars. All notes and percussion are synthesized locally.
"""

import numpy as np

from render_tracks import RATE, TAU, Score


class District(Score):
    def instrument(self, tick, length, pitch, voice, level, pan=0):
        """Pitches use MIDI numbers. Timing uses sixteenths with per-song swing."""
        t = np.arange(self.frame(tick + length) - self.frame(tick)) / RATE
        p = 440 * 2 ** ((pitch - 69) / 12) * t
        if voice == "brass":
            # A quick scoop into the note, soft vibrato and a detuned second horn.
            p += 0.21 * np.exp(-33*t) + 0.06 * np.sin(TAU*5*t) * np.minimum(1, 4*t)
            pulse = (p % 1 < 0.31) * 1.0 - 0.31
            wave = 0.64 * pulse + 0.30 * np.sin(TAU*p)
            wave += 0.54 * ((p * 1.006 + 0.06) % 1 - 0.5)
            wave *= (1 - np.exp(-120*t)) * (0.6 + 0.4*np.exp(-8*t))
        elif voice == "tine":
            wave = np.sin(TAU*p + 0.37 * np.sin(TAU*3*p) * np.exp(-19*t))
            wave += 0.42 * np.sin(TAU*2.002*p) * np.exp(-6*t)
            wave *= 0.68 * np.exp(-4*t)
        elif voice == "slap":
            p -= 0.047 * np.exp(-108*t)
            wave = 0.8 * np.sin(TAU*p + np.sin(TAU*p)*np.exp(-22*t))
            wave += 0.56 * np.sign(np.sin(TAU*p*2)) * np.exp(-24*t)
            wave += self.rng.normal(0, 0.17, len(t)) * np.exp(-150*t)
            wave *= 0.64 + 0.36 * np.exp(-4*t)
        elif voice == "whistle":
            p += 0.034 * np.sin(TAU*6.8*t)
            wave = 0.59 * np.sin(TAU*p) + 0.22 * np.sign(np.sin(TAU*p))
            wave += 0.13 * np.sin(TAU*3.012*p)
            wave *= (1 - np.exp(-35*t)) * np.exp(-1.9*t)
        else:
            raise ValueError(voice)
        wave *= np.minimum(1, t*510) * np.minimum(1, (t[-1]-t)*86)
        self.add(tick, wave, level, pan)
        if voice in ("whistle", "brass"):
            self.add(tick+3, wave, level*0.17, 0.57)
            self.add(tick+6, wave, level*0.085, -0.65)

    def wheels(self, tick, level):
        # Paired transients, like two bogies passing over a rail joint.
        t = np.arange(int(0.10 * RATE)) / RATE
        for offset, hz, pan, gain in [(0, 342, -0.44, 1), (0.84, 498, 0.38, 0.64)]:
            p = TAU * hz * t
            wave = np.sin(p) + 0.56*np.sin(p*2.61)
            wave += self.rng.normal(0, 0.6, len(t))
            self.add(tick+offset, wave*np.exp(-68*t), level*gain, pan)


def mango_static():
    song = District(116, 0.136)
    # Bass note and upper voicing. Inverted ninth chords leave the centre open.
    chords = {
        "Fmaj9": (41, [57, 60, 64, 67]),
        "E7": (40, [56, 59, 62, 64]),
        "Am9": (33, [55, 59, 60, 64]),
        "Gm9": (43, [57, 58, 62, 65]),
        "C13": (36, [58, 62, 64, 69]),
        "Em7": (40, [55, 59, 62, 67]),
        "Dm9": (38, [53, 57, 60, 64]),
        "G13": (31, [53, 59, 62, 64]),
    }
    verse = ["Fmaj9", "E7", "Am9", "Gm9", "Fmaj9", "Em7", "Dm9", "G13"]
    chorus = ["Am9", "Em7", "Fmaj9", "G13", "Am9", "Em7", "Dm9", "E7"]
    # Horn hits answer the keyboard chops, with anticipations on the sixteenths.
    call = [
        [(2, 2, 69), (5, 1, 72), (6, 3, 76), (11, 2, 74), (14, 2, 72)],
        [(0, 3, 71), (5, 2, 68), (8, 3, 64), (14, 2, 68)],
        [(0, 2, 69), (3, 3, 72), (6, 1, 71), (7, 3, 69), (12, 2, 67)],
        [(2, 1, 65), (3, 2, 67), (6, 2, 70), (10, 4, 69)],
        [(2, 2, 69), (5, 1, 72), (6, 3, 76), (11, 2, 79), (14, 2, 76)],
        [(0, 3, 74), (5, 2, 71), (8, 3, 67), (14, 1, 64)],
        [(0, 3, 65), (5, 1, 69), (6, 4, 72), (12, 2, 69)],
        [(0, 2, 67), (4, 2, 64), (7, 4, 62), (14, 1, 64), (15, 1, 67)],
    ]
    reply = [
        [(0, 5, 76), (7, 1, 72), (8, 2, 71), (11, 3, 69)],
        [(2, 3, 67), (6, 1, 71), (7, 5, 74), (14, 2, 76)],
        [(0, 3, 79), (4, 2, 76), (7, 1, 74), (8, 3, 72), (14, 1, 69)],
        [(0, 3, 71), (5, 1, 69), (6, 4, 67), (12, 2, 62)],
        [(0, 5, 64), (7, 1, 67), (8, 2, 69), (11, 3, 72)],
        [(2, 3, 71), (6, 1, 74), (7, 3, 76), (12, 3, 79)],
        [(0, 2, 77), (3, 2, 76), (6, 2, 74), (10, 4, 72)],
        [(0, 3, 71), (5, 2, 68), (8, 4, 64), (14, 1, 68)],
    ]
    for bar in range(32):
        section, k = divmod(bar, 8)
        tick = bar * 16
        hook = section in (1, 3)
        breakbeat = 16 <= bar < 20
        chord = (chorus if hook else verse)[k]
        root, notes = chords[chord]
        # Hold the last tonic, then let its delay return into open space.
        if bar == 31:
            root, notes = chords["Am9"]
            for i, n in enumerate(notes):
                song.instrument(tick+i*0.14, 12, n, "tine", 0.10, (i-1.5)*0.4)
            song.instrument(tick, 7, root, "slap", 0.24)
            song.instrument(tick, 6, 69, "brass", 0.15)
            song.drum(tick, "kick", 0.36)
            continue
        for j, length, n in (reply if hook else call)[k]:
            if breakbeat:
                song.voice(tick+j, length, n, "chime", 0.134, 0.28)
            else:
                song.instrument(tick+j, length, n, "brass", 0.137, -0.15)
                if section == 3 and length >= 3:
                    song.instrument(tick+j, length, n-12, "brass", 0.069, 0.42)
        chops = [0, 3, 6, 10, 13] if k%2 == 0 else [0, 2, 7, 11, 14]
        for j in chops:
            if j >= 8 and chord == "Gm9":
                notes = chords["C13"][1]
            for i, n in enumerate(notes):
                duration = 1.8 if j in (0, 6, 7) else 0.92
                song.instrument(tick+j+i*0.045, duration, n, "tine", 0.08, (i-1.5)*0.35)
        bass = [(0, 3, 0), (3, 1, 7), (5, 2, 12), (8, 2, 0),
                (10, 1, 12), (12, 1, 7), (14, 1.6, 12)]
        for j, length, n in bass:
            if j >= 8 and chord == "Gm9":
                root = chords["C13"][0]
            if not breakbeat or j in (0, 8):
                song.instrument(tick+j, length, root+n, "slap", 0.212)
        if not breakbeat:
            song.hats(tick, 10)
            for j in ([0, 4, 8, 12] if hook else [0, 6, 8, 11]):
                song.drum(tick+j, "kick", 0.4)
            for j in [4, 12]:
                for delay, gain in [(0, 0.14), (0.11, 0.086), (0.22, 0.065)]:
                    song.drum(tick+j+delay, "snare", gain)
        if k in (3, 7):
            for j in range(12, 16):
                song.impact(tick+j, 160 - (j-12)*24, 0.128)
    song.save("mango_static")


def signal_rush():
    song = District(144, 0.018)
    # C minor. A two-note signal starts each phrase, then the square lead
    # mimics it over the gallop. The bridge drops to alternating wheel clacks.
    ride = [
        "7 - 12 . 7 12 15 14", "12 - . 7 8 . 7 3",
        "5 7 8 - 7 . 5 2", "3 - 0 . 2 3 5 .",
        "7 - 12 . 7 12 15 19", "20 - 19 15 . 12 8 .",
        "10 12 14 . 17 14 12 10", "11 - 7 . 5 2 - .",
    ]
    lift = [
        "15 - 14 12 . 8 12 15", "17 14 - 10 5 10 14 .",
        "19 - 15 . 12 15 14 12", "7 - . 3 7 10 12 .",
        "8 12 15 . 20 - 19 15", "17 - 14 . 10 14 15 17",
        "19 15 . 12 7 - 10 7", "11 . 14 11 7 - - .",
    ]
    for bar in range(32):
        section, k = divmod(bar, 8)
        tick = bar * 16
        rising = section in (1, 3)
        tunnel = 16 <= bar < 20
        bass = [32, 34, 36, 39, 32, 34, 36, 31] if rising else [36, 32, 34, 36, 36, 32, 34, 31]
        root = bass[k]
        if bar == 31:
            root = 36
        if k in (0, 4) or tunnel:
            for j, note in [(0, 67), (3, 72)]:
                song.instrument(tick+j, 3, note, "whistle", 0.12, -0.24)
        phrase = (lift if rising else ride)[k]
        if bar == 31:
            phrase = "12 - - - . . . ."
        if section == 0 or tunnel:
            song.motif(bar, phrase, 60, "pluck", 0.15, 0.22)
        else:
            for j, cell in enumerate(phrase.split()):
                if cell.isdigit():
                    tied = j < 7 and phrase.split()[j+1] == "-"
                    song.tone(tick+j*2, 3.7 if tied else 1.72, 60+int(cell), "lead", 0.112, 0.14)
                    if section == 3 and tied:
                        song.instrument(tick+j*2, 3.7, 48+int(cell), "whistle", 0.078, -0.34)
        for j in [0, 4, 8, 12]:
            song.wheels(tick+j, 0.107 if tunnel else 0.067)
        for j, n in [(0, 0), (3, 7), (5, 12), (6, 7), (8, 0), (11, 7), (14, 12)]:
            if tunnel and j not in (0, 8):
                continue
            song.tone(tick+j, 2.8 if j in (0, 8) else 1.0, root+n, "bass", 0.22)
        if not tunnel:
            song.hats(tick, 6)
            for j in ([0, 3, 8, 11, 14] if rising else [0, 6, 10]):
                song.drum(tick+j, "kick", 0.345)
            for j in [4, 12]:
                song.drum(tick+j, "snare", 0.175)
            if k in (3, 7):
                for j in (11, 13, 14, 15):
                    song.drum(tick+j, "snare", 0.048 + (j-11)*0.02)
    song.save("signal_rush")


if __name__ == "__main__":
    mango_static()
    signal_rush()
