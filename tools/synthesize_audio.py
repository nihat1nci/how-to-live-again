"""Rebuild the original HTLA sounds with Python 3 and NumPy. No samples required."""
import wave
from pathlib import Path

import numpy as np

OUT = Path(__file__).resolve().parents[1] / "assets" / "audio"
RATE = 32000
RNG = np.random.default_rng(317)
TAU = 2 * np.pi


def time(seconds):
    return np.arange(round(seconds * RATE)) / RATE


def noise(t, lo, hi):
    """Smooth band limits on a periodic noise buffer."""
    hz = np.fft.rfftfreq(len(t), 1 / RATE)
    band = (1 - np.exp(-(hz / lo) ** 2)) / (1 + (hz / hi) ** 4)
    value = np.fft.irfft(np.fft.rfft(RNG.standard_normal(len(t))) * band, len(t))
    return value / value.std()


def env(t, attack, decay):
    return -np.expm1(-t / attack) * np.exp(-t / decay)


def write(name, data, peak=0.75, loop=False):
    data -= data.mean(axis=0)
    if not loop:
        data[:64] *= np.linspace(0, 1, 64)
        data[-512:] *= np.linspace(1, 0, 512)
    pcm = np.rint(data * (32767 * peak / np.max(np.abs(data)))).astype("<i2")
    with wave.open(str(OUT / (name + ".wav")), "wb") as out:
        out.setparams((1 if pcm.ndim == 1 else pcm.shape[1], 2, RATE, 0, "NONE", ""))
        out.writeframes(pcm.tobytes())


def place(track, start, sound, pan):
    """Carry tails over the seam so loops have no hard cut or silent gap."""
    index = round(start * RATE) % len(track)
    count = min(len(track) - index, len(sound))
    voice = sound[:, None] * np.sqrt([1 - pan, 1 + pan])
    track[index:index + count] += voice[:count]
    track[:len(sound) - count] += voice[count:]


def rain(inside):
    t = time(12)
    shared = noise(t, 95, 900 if inside else 1800)
    wind = 0.93 + 0.1 * np.sin(TAU * t / 12) - 0.04 * np.cos(TAU * t / 3)
    track = np.column_stack([
        wind * (0.44 * shared + 0.38 * noise(t, 200, 1700 if inside else 4500)
                + (0.08 if inside else 0.39) * noise(t, 2100, 9500))
        for _ in range(2)
    ])
    for _ in range(560 if inside else 1350):
        d = time(0.13)
        freq = RNG.uniform(450, 2100) if inside else RNG.uniform(900, 5400)
        drop = np.sin(TAU * freq * d * (1 + 1.8 * d)) * env(d, 0.0006, 0.01)
        spray = RNG.normal(size=len(d)) * env(d, 0.001, 0.007)
        sound = (drop + spray * (0.24 if inside else 0.67)) * RNG.uniform(0.08, 1.45)
        place(track, RNG.uniform(0, 12), sound, RNG.uniform(-0.95, 0.95))
    write("window" if inside else "street", track, loop=True)


def pitch(midi):
    return 440 * 2 ** ((midi - 69) / 12)


def nocturne():
    # "Three Seventeen", eight six-second phrases in D minor.
    chords = [(38, 53, 57, 64), (34, 50, 57, 60), (41, 48, 55, 57), (36, 52, 55, 62),
              (38, 53, 60, 64), (31, 50, 53, 57), (34, 53, 57, 62), (33, 52, 55, 62)]
    melody = [[(0, 69), (1.55, 65), (3, 64)], [(0.45, 62), (4.4, 60)],
              [(0, 57), (2.95, 60), (3.74, 65)], [(0, 64), (1.48, 67)],
              [(0, 69), (1.49, 72), (2.28, 69), (3.05, 64)], [(0, 65), (3.71, 62)],
              [(0, 60), (1.48, 57), (4.55, 65)], [(0.1, 64), (2.24, 62)]]
    track = np.zeros((48 * RATE, 2))
    for bar, (chord, notes) in enumerate(zip(chords, melody)):
        t = time(11)
        for i, note in enumerate(chord):
            freq = pitch(note)
            pad = np.sin(TAU * freq * t) + 0.57 * np.sin(TAU * (freq + 0.23) * t)
            pad += 0.18 * np.sin(TAU * 2 * freq * t)
            pad *= np.sin(np.pi * t / 11) ** 2 * (0.22 if i == 0 else 0.095)
            place(track, 6 * bar - 2.45, pad, [-0.07, -0.59, 0.53, 0.24][i])
        for beat, note in [(0, chord[0] + 12), (1.02, chord[2])] + notes:
            t = time(8)
            tone = np.zeros_like(t)
            for n, gain in enumerate((1, 0.46, 0.18, 0.07, 0.035, 0.017), 1):
                hz = pitch(note) * n * (1 + n * n * 0.00008)
                partial = np.sin(TAU * hz * t) + 0.46 * np.sin(TAU * hz * 0.9989 * t)
                tone += gain * partial * env(t, 0.008, 1.72 / n ** 0.85)
            tone *= (0.2 if note < 60 else 0.49) * RNG.uniform(0.8, 1.07)
            place(track, bar * 6 + beat, tone, RNG.uniform(-0.36, 0.36))
    # Diffuse stereo tail with a separate impulse in each channel.
    for channel in track.T:
        t = time(4)
        impulse = noise(t, 180, 3200) * env(t, 0.035, 0.68)
        impulse *= 0.41 / np.linalg.norm(impulse)
        channel += np.fft.irfft(np.fft.rfft(channel) * np.fft.rfft(impulse, len(channel)))
    write("three_seventeen", track, loop=True)

def impact(t, at, freq, decay, rasp):
    u = np.maximum(0, t - at)
    body = np.sin(TAU * freq * u) + 0.37 * np.sin(TAU * 2.37 * freq * u)
    return (body + rasp * noise(t, freq, freq * 7)) * env(u, 0.0016, decay)


def footsteps():
    """Soft weight transfer, then a brushed sole. No pitched splash transients."""
    global RNG
    old = RNG
    RNG = np.random.default_rng(31705)
    try:
        t = time(0.42)
        for index, hz in enumerate((96, 89)):
            toe = np.maximum(0, t - (0.071 + index * 0.009))
            heel = (0.54 * noise(t, 45, 198) + 0.28 * np.sin(TAU * hz * t)) * env(t, 0.012, 0.047)
            fabric = noise(t, 180, 665) * env(toe, 0.023, 0.041)
            wood = heel + 0.17 * fabric + 0.14 * noise(t, 77, 285) * env(toe, 0.012, 0.052)
            write("wood_" + str(index), wood, peak=0.52)
            water = noise(t, 330, 1250) * env(t, 0.028, 0.048)
            wet = heel * 0.76 + 0.23 * fabric + 0.19 * water
            write("wet_" + str(index), wet, peak=0.47)
    finally:
        RNG = old


def effects():
    footsteps()
    t = time(0.42)
    latch = impact(t, 0, 713, 0.012, 0.63) + impact(t, 0.077, 375, 0.026, 0.58)
    write("latch", latch)
    write("handle", impact(t, 0, 190, 0.051, 0.76) + 0.63 * impact(t, 0.136, 252, 0.043, 0.8))
    t = time(1.16)
    door = impact(t, 0, 307, 0.019, 0.8) + 1.5 * impact(t, 0.776, 70, 0.07, 0.49)
    door += 0.7 * impact(t, 0.806, 372, 0.031, 0.59)
    creak = TAU * (318 * t - 56 * t ** 2 + 0.14 * np.sin(57 * t))
    door += (np.sin(creak) + 0.25 * np.sin(3.1 * creak)) * env(t, 0.19, 0.35) * (0.49 + 0.16 * np.sin(71 * t))
    write("door", door)
    t = time(0.94)
    buzz = np.zeros_like(t)
    for start in (0, 0.43):
        u = np.maximum(0, t - start)
        phase = TAU * 148 * (u + 0.021 * np.exp(-u / 0.032))
        motor = np.sin(phase) + 0.48 * np.sin(phase * 2.02) + 0.18 * np.sin(phase * 4)
        buzz += (motor + 0.075 * noise(t, 300, 1700)) * (1 - np.exp(-u / 0.02)) * np.exp(-np.maximum(0, u - 0.215) / 0.034)
    write("buzz", buzz)
    t = time(1.9)
    static = noise(t, 480, 7400) * (0.4 + 0.6 * (np.sin(19 * t) > -0.67))
    static += 0.19 * np.sin(TAU * 100 * t)
    write("static", static * env(t, 0.004, 0.8) * np.minimum(1, (1.9 - t) * 3))
    t = time(3.3)
    echo = np.zeros_like(t)
    for start, hz in [(0, 440), (0.17, 659.25), (0.39, 1046.5), (0.64, 880)]:
        u = np.maximum(0, t - start)
        echo += (np.sin(TAU * hz * u) + 0.74 * np.sin(TAU * (hz - 2) * u)) * env(u, 0.069, 0.59)
    write("echo", echo)


def story_cues():
    t = time(1.35)
    taps = impact(t, 0, 142, 0.038, 0.46) + impact(t, 0.23, 138, 0.038, 0.49)
    taps += impact(t, 0.58, 112, 0.16, 0.32)
    write("knock", taps)
    t = time(1.85)
    phase = TAU * (1170 * t + 18 * np.sin(4.8 * t) + 0.6 * np.sin(39 * t))
    hinge = (0.52 * np.sin(phase) + 0.32 * np.sin(1.49 * phase) + 0.14 * noise(t, 1300, 4800))
    write("chain", hinge * env(t, 0.09, 0.47) * (0.57 + 0.4 * np.sin(6 * t)))
    t = time(0.95)
    ring = sum(np.sin(TAU * hz * t) for hz in (688, 693, 1030, 1377))
    write("ring", ring * (0.66 + 0.29 * np.sin(TAU * 23 * t)) * env(t, 0.009, 0.29))


def school_cues():
    t = time(1.6)
    bell = sum(gain * np.sin(TAU * hz * t) for hz, gain in
               [(523, 1), (528, .38), (1031, .3), (1422, .16)])
    write("school_bell", bell * env(t, .008, .42))
    t = time(.32)
    write("pass", np.sin(TAU * (122 * t - 88 * t ** 2)) * env(t, .003, .055)
          + .23 * noise(t, 200, 1200) * env(t, .003, .032))
    t = time(1.55)
    track = np.zeros_like(t)
    for start in [0, .23, .59]:
        u = np.maximum(t - start, 0)
        track += np.sin(TAU * 392 * u) * env(u, .002, .035)
        track += noise(t, 400, 1650) * env(u, .002, .022) * .45
    track += noise(t, 170, 720) * env(np.maximum(t - .59, 0), .05, .29) * .36
    write("wheel", track)


def page_cue():
    t = time(2.05)
    paper = np.random.default_rng(204).standard_normal(len(t))
    track = np.convolve(paper, np.hanning(22) / 12, "same") * env(t, .045, .13)
    for start, hz, decay in [(.14, 392, .26), (.83, 440, .26), (1.52, 523, .075)]:
        u = np.maximum(t - start, 0)
        track += .34 * np.sin(TAU * hz * u) * env(u, .018, decay)
    write("page", track)


def left_hand():
    # A bass phrase that starts again without resolving. No timed input.
    track = np.zeros_like(time(5.1))
    for start in (0, 2.5):
        for delay, midi in [(0, 50), (.31, 57), (.65, 53)]:
            t = time(1.9)
            phase = TAU * pitch(midi) * t
            note = sum(gain * np.sin(phase * n) * env(t, .012, .53 / n)
                       for n, gain in [(1, 1), (2.001, .47), (3.006, .18), (4.02, .07)])
            i = round((start + delay) * RATE)
            track[i:i + len(note)] += note
    write("left_hand", track)


def distant_siren():
    t = time(4.6)
    hz = 542 - 68 * np.cos(TAU * t / 2.1) - 6 * t
    phase = TAU * np.cumsum(hz) / RATE
    tone = np.sin(phase) + .12 * np.sin(phase * 1.995)
    signal = tone * np.sin(np.pi * t / 4.6) ** 2
    write("distant_siren", signal + .28 * np.roll(signal, round(.17 * RATE)), peak=.48)


if __name__ == "__main__":
    OUT.mkdir(parents=True, exist_ok=True)
    nocturne()
    rain(True)
    rain(False)
    effects()
    story_cues()
    school_cues()
    page_cue()
    left_hand()
    distant_siren()
