"""Render three original 16-second environmental loops. Requires NumPy."""

from pathlib import Path
import wave

import numpy as np

OUT = Path(__file__).resolve().parents[1] / "assets/audio/ambience"
RATE = 22_050
LENGTH = 16
N = RATE * LENGTH
T = np.arange(N) / RATE
TAU = np.pi * 2


def tone(hz, phase=0):
    # Integer cycles, even with periodic phase modulation, wrap at sample N.
    return np.sin(TAU * round(hz * LENGTH) / LENGTH * T + phase)


def air(rng, hz, octaves=0.65):
    """Band-limited cyclic noise made directly in the loop's Fourier bins."""
    f = np.fft.rfftfreq(N, 1 / RATE)
    f[0] = 1
    mask = np.exp(-0.5 * (np.log2(f / hz) / octaves) ** 2)
    mask[(f < 32) | (f > 9000)] = 0
    data = np.fft.irfft(mask * np.exp(1j * rng.uniform(0, TAU, len(f))))
    return data / data.std()


def envelope(start, attack, decay):
    """Wrap event tails through the beginning of the next cycle."""
    t = (T - start) % LENGTH
    return (1 - np.exp(-t / attack)) * np.exp(-t / decay) * np.minimum(1, LENGTH - t)


def pass_by(center, width):
    cycle = tone(1 / LENGTH, np.pi / 2 - TAU * center / LENGTH)
    return np.exp((cycle - 1) * (LENGTH / (TAU * width)) ** 2)


def switchyard():
    rng = np.random.default_rng(411)
    # Behind the train, low grid hum and a breeze between poles.
    bed = 0.21 * air(rng, 170) + 0.07 * air(rng, 1170)
    bed += 0.11 * tone(120) + 0.064 * tone(240, tone(0.25))
    near = pass_by(7.5, 1.77)
    # A wheel motor glides down at the crossing. Integrate the change in
    # distance into phase directly so even the Doppler bend is periodic.
    travel = np.sqrt(0.16 + 17 * (1 - tone(1 / LENGTH, np.pi / 2 - TAU * 6 / LENGTH)))
    clock = T - travel * 0.036
    motor = np.sin(TAU * 86 * clock) + 0.37 * np.sin(TAU * 258 * clock)
    bed += near * (0.72 * air(rng, 92) + 0.33 * air(rng, 520) + 0.55 * motor)
    # Paired bogies, each crossing the same track joint.
    clack = air(rng, 1170, 0.85) + 1.1 * tone(173) + 0.37 * tone(742)
    for car in range(10):
        for axle in (0, 0.112):
            bed += 1.22 * near * clack * envelope(4.01 + car * 0.69 + axle, 0.002, 0.057)
    # Two distant blasts of a train horn, followed by a soft metallic squeal.
    horn = sum(np.sin(TAU * hz * clock) for hz in (294, 370, 440))
    bed += 0.32 * horn * (pass_by(3.43, 0.16) + pass_by(4.12, 0.28))
    bed += 0.16 * pass_by(9.4, 0.66) * air(rng, 1720, 0.038)
    return bed


def sky_market():
    rng = np.random.default_rng(412)
    gust = 0.57 + 0.25 * tone(0.125) + 0.16 * tone(0.3125, 1.4)
    bed = (0.11 + gust) * (air(rng, 215) * 0.43 + air(rng, 1850) * 0.125)
    bed += 0.08 * air(rng, 470) + 0.11 * gust * air(rng, 632, 0.075)
    # Distant market chatter. Several overlapping pairs of voiced pulses
    # in the midrange, without intelligible syllables or stock recordings.
    for _ in range(32):
        hz = rng.uniform(135, 284)
        start = rng.uniform(0, LENGTH)
        phrase = pass_by(start, 0.108) + 0.7 * pass_by(start + 0.25, 0.076)
        inflection = 9 * tone(0.625, rng.uniform(0, TAU))
        bed += 0.075 * phrase * (tone(hz, inflection) + 0.51 * tone(2 * hz, 2 * inflection))
    # A hanging glass mobile catches two gusts. Each tube has inharmonic
    # partials and an independent trailing echo over the roofs.
    chimes = np.zeros(N)
    for start, hz, gain in [
        (1.33, 1175, 0.44), (1.59, 880, 0.27), (2.06, 1320, 0.23),
        (5.66, 988, 0.26), (9.85, 880, 0.37), (9.98, 1480, 0.21),
        (10.68, 1175, 0.28), (14.83, 659, 0.34),
    ]:
        ring = tone(hz) + 0.34 * tone(hz + 1.75)
        chimes += gain * (ring * envelope(start, 0.003, 0.59) +
                          0.44 * tone(hz * 2.71) * envelope(start, 0.002, 0.089))
    return bed + chimes + np.roll(chimes, int(RATE * 0.207)) * 0.24


def orbit_nine():
    rng = np.random.default_rng(413)
    # Slow turbine beat and a narrow, ever-present ventilation hiss.
    spin = tone(0.1875)
    bed = 0.52 * tone(82.4, 0.68 * spin) + 0.28 * tone(82.7)
    bed += 0.22 * tone(164.8, 1.31 * spin) + 0.19 * air(rng, 151)
    bed += 0.058 * air(rng, 810) * (1 + 0.37 * spin)
    bed += 0.083 * tone(495, 1.5 * tone(0.125)) * (0.68 + 0.3 * tone(0.25))
    # Compressed air vent, then two telemetry answers across the hull.
    bed += air(rng, 1650) * 0.177 * envelope(6.39, 0.09, 0.62)
    radio = np.zeros(N)
    for start, hz in [(2.8, 659), (3.17, 988), (11.43, 824), (12.07, 659)]:
        radio += 0.26 * tone(hz, 1.2 * tone(2.5)) * envelope(start, 0.021, 0.31)
    for repeat in range(5):
        bed += np.roll(radio, round(RATE * repeat * 0.421)) * 0.59 ** repeat
    return bed


def render(scene):
    loop = scene()
    loop -= loop.mean()
    # Leave room for transients in the centre of the mix.
    loop = np.tanh(loop / loop.std() * 0.31)
    loop *= 10 ** (-28 / 20) / loop.std()
    pcm = np.rint(loop * 32767)
    assert np.abs(pcm).max() < 32767
    boundary = abs(pcm[-1] - pcm[0])
    assert boundary <= np.percentile(np.abs(np.diff(pcm)), 99.9)
    with wave.open(str(OUT / (scene.__name__ + ".wav")), "wb") as file:
        file.setparams((1, 2, RATE, N, "NONE", "not compressed"))
        file.writeframes(pcm.astype("<i2").tobytes())
    peak = 20 * np.log10(np.max(np.abs(loop)))
    print(f"{scene.__name__}  {LENGTH}s  -28 dBFS RMS  {peak:.1f} dBFS peak")


if __name__ == "__main__":
    OUT.mkdir(parents=True, exist_ok=True)
    for scene in (switchyard, sky_market, orbit_nine):
        render(scene)
