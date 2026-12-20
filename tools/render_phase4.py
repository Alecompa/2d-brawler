"""Rebuild the three original Phase 4 pieces with NumPy, SciPy and FFmpeg.

Run python3 tools/render_phase4.py. Shared timing, drum kit, panning, final
filter and mastering live in render_music.py. All instruments are synthesised.
"""
import numpy as np

from render_music import RATE, TAU, Track


class Score(Track):
    def voice(self, tick, steps, note, instrument, gain, pan=0):
        """One chip voice. Pitch is MIDI, duration in sixteenth notes."""
        t = np.arange(self.frame(tick + steps) - self.frame(tick)) / RATE
        hz = 440 * 2 ** ((note - 69) / 12)
        phase = hz * t
        sin = lambda p: np.sin(TAU * p)
        tri = lambda p: 1 - 4 * np.abs(p % 1 - 0.5)
        pulse = lambda p, width: (p % 1 < width) * 1.0 - width
        if instrument == "pluck":
            # A sharp pitch scoop, then a short metallic string decay.
            p = phase + 0.13 * (1 - np.exp(-75 * t))
            wave = 0.69 * tri(p) + 0.44 * pulse(p, 0.23) * np.exp(-10*t)
            wave += 0.22 * sin(2.013 * p) * np.exp(-14*t)
            wave *= np.exp(-7*t)
        elif instrument == "flute":
            p = phase + 0.075 * sin(5.8*t) * np.minimum(1, t*3)
            wave = 0.6 * sin(p) + 0.14 * sin(2*p) + 0.23 * pulse(p, 0.36)
            wave += self.rng.normal(0, 0.047, len(t)) * np.exp(-24*t)
            wave *= 1 - np.exp(-64*t)
        elif instrument == "grind":
            # Slightly detuned sub and a phase-modulated growl.
            p = phase + 0.06 * sin(phase * 2.003) * np.exp(-6*t)
            wave = np.tanh(1.45 * sin(p) + 0.63 * pulse(p * 2, 0.43))
            wave += 0.23 * sin(phase * 0.998)
            wave *= 0.58 + 0.42 * np.exp(-10*t)
        elif instrument == "siren":
            p = phase + 0.09 * sin(6*t) + 0.28 * np.exp(-28*t)
            wave = pulse(p, 0.38 + 0.09 * sin(2*t)) + 0.4 * pulse(p*1.005, 0.45)
            wave *= 0.49 + 0.51 * np.exp(-12*t)
        elif instrument == "keys":
            wave = 0.68 * tri(phase) + 0.22 * pulse(phase*1.003, 0.24)
            wave *= np.exp(-6*t)
        elif instrument == "chime":
            wave = 0.64 * sin(phase + 0.16 * sin(phase*2) * np.exp(-7*t))
            wave += 0.28 * tri(phase * 2.002)
            wave *= np.exp(-4*t)
        elif instrument == "funk":
            wave = 0.67 * sin(phase) + 0.44 * pulse(phase, 0.41) * np.exp(-6*t)
            wave += 0.29 * sin(2*phase) * np.exp(-12*t)
        else:
            raise ValueError(instrument)
        wave *= np.minimum(1, t*410) * np.minimum(1, (t[-1]-t)*90)
        self.add(tick, wave, gain, pan)
        if instrument in ("pluck", "flute", "chime", "siren"):
            self.add(tick + 3, wave, gain*0.23, 0.63)
            self.add(tick + 6, wave, gain*0.10, -0.58)

    def motif(self, bar, phrase, tonic, voice, level, pan=0):
        """Eight eighth notes per bar. Numbers are semitones, '-' ties, '.' rests."""
        notes = phrase.split()
        assert len(notes) == 8
        for i, cell in enumerate(notes):
            if cell in ("-", "."):
                continue
            end = i + 1
            while end < len(notes) and notes[end] == "-":
                end += 1
            self.voice(bar*16 + i*2, 2*(end-i), tonic+int(cell), voice, level, pan)

    def impact(self, tick, hz, level, metal=False):
        t = np.arange(int(0.47 * RATE)) / RATE
        if metal:
            p = TAU * hz * t
            wave = np.sin(p + 2.2 * np.sin(1.41*p) * np.exp(-14*t))
            wave += 0.4 * np.sin(2.57*p)
        else:
            wave = np.sin(TAU * (hz*t + 1.6*(1-np.exp(-65*t))))
            wave += 0.25 * np.sin(TAU * 1.51 * hz * t)
        self.add(tick, wave * np.exp(-11*t), level, -0.26 if metal else 0)

    def hats(self, tick, lift):
        for j in range(0, 16, 2):
            self.drum(tick+j, "open" if j == lift else "hat", 0.036 if j % 4 == 0 else 0.074)


def lantern_run():
    song = Score(136, 0.035)
    # D minor. The falling couplet passes from strings to flute at the bridge.
    call = [
        "12 . 9 10 9 - 5 2", "0 - . 2 5 - . .",
        "5 . 2 5 9 - 10 9", "7 - - . 5 2 . 5",
        "12 14 12 9 . 5 2 .", "0 - 5 7 9 - 10 .",
        "14 . 15 14 12 9 7 5", "2 - . 5 2 . 0 -",
    ]
    reply = [
        "5 - - 7 9 - 12 .", "10 - 9 . 7 - - .",
        "9 - 12 14 17 - 14 .", "12 - - - . 9 10 12",
        "17 - 14 . 12 10 9 .", "10 - - 7 5 - 2 .",
        "2 - 5 . 7 5 2 .", "0 - - - . . 2 5",
    ]
    for bar in range(32):
        section, b = divmod(bar, 8)
        tick = bar * 16
        root = [38, 34, 41, 36, 38, 34, 31, 33][b]
        quiet = bar < 2 or 16 <= bar < 20
        upper = section in (1, 3)
        song.motif(bar, reply[b] if upper else call[b], 62,
                   "flute" if upper or quiet else "pluck", 0.125 if upper else 0.17, -0.17)
        if upper or quiet:
            for j, n in [(0, 0), (3, 7), (6, 12), (11, 7), (14, 14)]:
                song.voice(tick+j, 4, root+12+n, "pluck", 0.112, 0.37)
        if section == 3:
            song.motif(bar, call[b], 50, "pluck", 0.092, 0.42)
        for j, n in [(0, 0), (6, 7), (8, 0), (12, 12), (15, 7)]:
            if not quiet or j == 0:
                song.tone(tick+j, 3 if j in (0, 8) else 1.5, root+n, "bass", 0.23)
        song.impact(tick, 77, 0.26)
        if not quiet:
            song.hats(tick, 10)
            for j in [0, 6, 10] if b%2 else [0, 3, 8, 10]:
                song.drum(tick+j, "kick", 0.3)
            for j in [4, 12]:
                song.drum(tick+j, "snare", 0.146)
                song.impact(tick+j, 211, 0.12)
        if b in (3, 7):
            for j, freq in [(11, 127), (13, 118), (14, 88), (15, 72)]:
                song.impact(tick+j, freq, 0.18)
    song.save("lantern_run")


def slag_hammer():
    song = Score(148, 0)
    # A Phrygian riff, snare on the third beat. Answer in double time.
    riff = [
        "0 . 0 1 - . 7 6", "0 - . 0 3 . 1 .",
        "0 . 0 1 - . 12 10", "7 . 6 . 3 1 0 .",
        "0 . 0 1 - . 7 6", "0 - . 0 3 . 7 10",
        "8 - 7 . 3 . 1 .", "1 . . 1 3 . 1 .",
    ]
    lead = [
        "12 - - . 13 12 7 .", "10 - 7 . 3 - . 7",
        "12 - - . 13 12 15 .", "10 - - 7 6 . 3 .",
        "12 - 12 . 13 12 7 .", "10 . 7 . 15 - 10 -",
        "8 - 7 8 7 - 3 .", "1 - - . 3 1 0 .",
    ]
    for bar in range(32):
        section, b = divmod(bar, 8)
        tick = bar * 16
        bridge = 16 <= bar < 20
        fast = section in (1, 3)
        song.motif(bar, riff[b], 33, "grind", 0.18)
        if fast:
            song.motif(bar, lead[b], 57, "siren", 0.135, -0.13)
        elif b%2:
            song.motif(bar, lead[b], 57, "siren", 0.122, -0.13)
        if bridge:
            song.drum(tick, "kick", 0.37)
            for j in [2, 6, 10, 14]:
                song.impact(tick+j, 198 if j != 10 else 397, 0.075, True)
            continue
        kicks = [0, 3, 6, 8, 11, 14] if fast else [0, 3, 6, 10, 12]
        for j in kicks:
            song.drum(tick+j, "kick", 0.40)
        for j in ([4, 12] if fast else [8]):
            song.drum(tick+j, "snare", 0.23)
            song.impact(tick+j, 160, 0.19)
        for j in [2, 7, 11, 14]:
            song.impact(tick+j, 290 if j != 7 else 441, 0.053, True)
        song.hats(tick, 6)
        if section == 3:
            for j in [0, 3, 6, 11]:
                song.tone(tick+j, 1, 57 + (1 if b == 7 else 0), "arp", 0.145, 0.42)
        if b in (3, 7):
            for j in range(12, 16):
                song.drum(tick+j, "snare", 0.05 + (j-12)*0.043)
    song.save("slag_hammer")


def satellite_fever():
    song = Score(120, 0.102)
    # F# Dorian. Bass octaves, offbeat electric keys and spatial echoes.
    a = [
        ". 9 7 . 4 - . 0", "2 . 4 7 9 - 12 .",
        "11 - . 9 7 . 4 .", "2 . 4 - . 7 . 4",
        ". 9 7 . 4 - . 0", "2 4 . 7 9 . 12 14",
        "16 - . 14 11 - 7 .", "9 - 7 . 4 . . .",
    ]
    b = [
        "12 - 9 12 . 16 - 14", "11 - . 9 7 . 9 .",
        ". 7 9 11 14 - 11 7", "4 - - . . 2 4 .",
        "9 12 . 14 16 - 19 .", "18 - 14 . 11 - 9 .",
        "11 14 . 16 11 - 7 .", "4 - 2 . 0 . . .",
    ]
    for bar in range(32):
        section, k = divmod(bar, 8)
        tick = bar*16
        root, chord = [
            (30, [57, 61, 64]), (35, [57, 63, 66]),
            (40, [56, 59, 63]), (37, [56, 59, 64]),
        ][k%4]
        bridge = 16 <= bar < 20
        for j, length, n in [(0, 3, 0), (3, 1, 12), (6, 2, 7),
                             (8, 2, 0), (10, 2, 12), (13, 2, 7), (15, 1, 12)]:
            if not bridge or j in (0, 8):
                song.voice(tick+j, length, root+n, "funk", 0.18)
        for j in ([2, 7, 10] if k%2 else [2, 5, 10, 14]):
            for i, note in enumerate(chord):
                song.voice(tick+j, 3 if bridge else 1.6, note, "keys", 0.092, (i-1)*0.5)
        song.motif(bar, b[k] if section%2 else a[k], 54,
                   "chime" if bridge else "flute", 0.134, -0.12)
        if bar >= 6:
            for j, i in [(0, 2), (3, 0), (7, 1), (12, 2), (14, 1)]:
                if section == 3 or j in (0, 3, 12):
                    song.voice(tick+j, 3, chord[i]+12, "chime", 0.078, 0.54)
        if not bridge:
            for j in [0, 4, 8, 12]:
                song.drum(tick+j, "kick", 0.36)
            for j in [4, 12]:
                song.drum(tick+j, "snare", 0.16)
                song.drum(tick+j+0.12, "snare", 0.074)
            song.hats(tick, 14)
        if k == 7:
            for j in [11, 13, 14, 15]:
                song.impact(tick+j, 120 - 10*(j-11), 0.145)
    song.save("satellite_fever")


if __name__ == "__main__":
    lantern_run()
    slag_hammer()
    satellite_fever()
