"""Render the original Fuse Cats scores. Offline only: NumPy, SciPy and FFmpeg."""
from pathlib import Path
import subprocess

import numpy as np
from scipy.signal import butter, sosfilt

OUT = Path(__file__).resolve().parents[1] / "assets/audio/music"
RATE = 44100
TAU = 2 * np.pi

# Eight bars per phrase, two bars per line. Numbers are intervals from the tonic
# in semitones. A dot rests and a dash sustains the preceding eighth note.
VOLTAGE = [
    "7 . 7 10 12 - 10 7 | 3 - . 7 5 3 2 .",
    "0 . 3 7 10 - 7 . | 5 7 5 3 2 - . 3",
    "7 . 7 10 12 - 14 15 | 14 - 10 . 7 - 5 7",
    "3 5 7 . 3 2 0 . | 2 - 5 3 2 - . .",
]
SPARK = [
    "15 - 14 12 . 7 10 12 | 14 - . 14 10 7 5 .",
    "12 10 7 . 5 - 3 5 | 7 - 10 - 7 . 5 .",
    "15 - 14 12 . 15 14 12 | 10 - 7 5 7 - . 10",
    "12 - 10 7 5 3 2 . | 3 2 0 - . . 3 5",
]
NIGHT = [
    ". 7 11 - . 12 11 . | 7 - . 4 - . 2 .",
    ". 4 7 . 9 - . 7 | 4 - 2 . 0 - . .",
    ". 7 11 - 12 . 14 - | . 11 - 7 . 9 - 7",
    "4 . 2 4 - . 7 . | 6 - . 2 . . 4 6",
]
ROOFTOP = [
    "12 - . 11 . 9 - 7 | . 9 11 . 14 - 11 .",
    "9 - . 7 6 . 4 . | . 7 - 6 . 4 2 .",
    "12 - . 11 . 9 - 7 | . 9 11 . 14 - 16 .",
    "14 11 . 9 - 7 6 . | 4 - . 2 4 - . .",
]


class Track:
    def __init__(self, bpm, swing):
        self.step = 15 / bpm
        self.swing = swing
        self.mix = np.zeros((self.frame(512), 2))
        self.rng = np.random.default_rng(bpm)

    def frame(self, tick):
        return round((tick + self.swing * (int(tick) % 2)) * self.step * RATE)

    def add(self, tick, wave, level, pan=0):
        start = self.frame(tick)
        p = level * np.sqrt([1 - pan, 1 + pan])
        end = min(start + len(wave), len(self.mix))
        if end > start:
            self.mix[start:end] += wave[:end-start, None] * p

    def tone(self, tick, length, pitch, voice, level, pan=0):
        t = np.arange(self.frame(tick + length) - self.frame(tick)) / RATE
        freq = 440 * 2 ** ((pitch - 69) / 12)
        phase = t * freq
        if voice == "lead":
            phase += .055 * np.sin(TAU * 5.4 * t) * np.minimum(1, t * 6)
        tri = 1 - 4 * np.abs(phase % 1 - .5)
        width = {"lead": .32, "arp": .22, "bass": .5, "bell": .5}[voice]
        pulse = (phase % 1 < width) * 1.0 - width
        if voice == "bass":
            wave = .78 * tri + .46 * pulse
            env = .72 + .28 * np.exp(-t * 19)
        elif voice == "bell":
            wave = .65 * tri + .27 * np.sin(TAU * phase * 2) * np.exp(-t * 11) + .27 * pulse
            env = .3 + .7 * np.exp(-t * 7)
        elif voice == "arp":
            wave = pulse + .25 * tri
            env = np.exp(-t * 14)
        else:
            wave = 1.1 * pulse + .22 * np.sin(TAU * phase)
            env = .5 + .5 * np.exp(-t * 10)
        fade = np.minimum(1, t * 350) * np.minimum(1, (t[-1] - t) * 110)
        self.add(tick, wave * env * fade, level, pan)
        if voice in ("lead", "bell"):
            self.add(tick + 3, wave * env * fade, level * .19, .5)
            self.add(tick + 6, wave * env * fade, level * .08, -.6)

    def drum(self, tick, kind, level):
        t = np.arange(int(.26 * RATE)) / RATE
        noise = self.rng.choice([-1., 1.], len(t) // 4 + 1).repeat(4)[:len(t)]
        if kind == "kick":
            wave = np.sin(TAU * (51*t + 2.25*(1-np.exp(-t*61)))) * np.exp(-t*17)
            wave += noise * .16 * np.exp(-t*300)
        elif kind == "snare":
            wave = .67 * noise * np.exp(-t*22) + np.sin(TAU*177*t) * np.exp(-t*34)
        else:
            wave = np.diff(noise, prepend=0) * np.exp(-t*(20 if kind=="open" else 66))
        self.add(tick, wave, level, .22 if kind in ("hat", "open") else 0)

    def save(self, name):
        audio = sosfilt(butter(3, 7600, fs=RATE, output="sos"), self.mix, axis=0)
        audio = np.tanh(audio * 1.5)
        audio *= .105 / np.sqrt(np.mean(audio**2))
        audio[-RATE//4:] *= np.linspace(1, 0, RATE//4)[:, None]
        assert abs(audio).max() < .96
        OUT.mkdir(exist_ok=True, parents=True)
        subprocess.run(["ffmpeg","-loglevel","error","-y","-f","f32le","-ar",str(RATE),
                        "-ac","2","-i","pipe:0","-c:a","libmp3lame","-b:a","160k",
                        str(OUT/(name+".mp3"))], input=audio.astype("<f4").tobytes(), check=True)


def render(night):
    song = Track(122, .125) if night else Track(144, 0)
    # B minor and E minor. Chords are bass offsets with their third and seventh.
    base = 35 if night else 40
    chords = ([(0,3,10),(-4,4,11),(-2,4,10),(-7,3,10),
               (0,3,10),(-4,4,11),(-7,3,10),(-4,4,11)] if not night else
              [(0,3,10),(-4,4,11),(4,3,10),(3,4,11),
               (0,3,10),(-4,4,11),(4,3,10),(-2,4,10)])
    # Night melody uses the relative major tonic.
    tonic = base + 24 + (3 if night else 0)
    for bar in range(32):
        section, b = divmod(bar, 8)
        tick = bar * 16
        root, third, seventh = chords[b]
        notes = [base + root + 24 + x for x in [0, third, 7, seventh]]
        quiet = section == 2 and b < 4
        bass = [(0,4,0),(5,2,12),(8,3,0),(11,2,7),(14,2,12)] if night else [
            (0,3,0),(3,1,12),(4,2,0),(7,1,7),(8,3,0),(12,2,12),(14,2,7)]
        for beat, duration, offset in bass:
            if quiet and beat not in (0,8): continue
            song.tone(tick+beat, duration, base+root+offset, "bass", .21)
        for j in range(0,16,2 if night or quiet else 1):
            pattern = [0,2,1,3,2,1,2,3] if section%2 else [0,1,2,1,3,2,1,2]
            note = notes[pattern[(j//2 if night else j)%8]]
            song.tone(tick+j, 1.5 if night else 1, note, "arp", .105 if quiet else .072,
                      .53 if j%4<2 else -.53)
        if not quiet:
            for j in ([0,6,9,14] if night else [0,4,8,12]):
                song.drum(tick+j,"kick",.34)
            for j in [4,12]: song.drum(tick+j,"snare",.155)
            for j in range(0,16,2):
                song.drum(tick+j,"open" if j==10 else "hat",.071 if j%4 else .035)
        else:
            song.drum(tick,"kick",.29)
            song.drum(tick+12,"snare",.12)
        if b in [3,7]:
            for j in ([13,14,15] if b==7 else [15]):
                song.drum(tick+j,"snare",.044+.024*(j-13))
        phrase = (ROOFTOP if section%2 else NIGHT) if night else (SPARK if section%2 else VOLTAGE)
        cells = phrase[b//2].split("|")[b%2].split()
        for i, cell in enumerate(cells):
            if not cell.isdigit(): continue
            if quiet and i%2: continue
            length = 4 if i<7 and cells[i+1]=="-" else 2
            pitch = tonic+int(cell)
            song.tone(tick+i*2,length,pitch,"bell" if night or quiet else "lead",.155,-.12)
            if section==3 and length==4:
                song.tone(tick+i*2,length,pitch-12,"bell",.083,.29)
    song.save("midnight_express" if night else "voltage_alley")


if __name__=="__main__":
    render(False)
    render(True)
