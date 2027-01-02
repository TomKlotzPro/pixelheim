# The game's newer sounds (PIX-158), generated in code in the chiptune voice
# of the rest: square, triangle and stepped noise, each note shaped and the
# whole normalised to the levels the older sounds sit at. Writes WAVs the
# game plays as they are (Godot compresses them on import):
# - sfx/: the dodge, a named monster's roar, a bounty claimed, Teo's bell,
#   a boss's way out opening where it fell (PIX-339), a crystal singing, a
#   duck on the water, Undertow's bell under the sea;
# - ambience/: one-shots for birds, crickets, town chatter and fire, a few
#   variants each, the looping wind beds of the mountain's floors and the
#   rain's (PIX-224), and thunder near, far and under a roof (PIX-491);
# - music/theme_*.wav: the short story themes, from the notes in
#   assets/data/audio.json "themes"; and a track written the same way (one
#   of "tracks" with "voices": the Night of Ash's, PIX-498), as its loop.
# Seeded, so a rerun writes the same files.
#   python3 godot/tools/synth.py
import json
import math
import os
import random
import struct
import wave

ROOT = os.path.join(os.path.dirname(os.path.abspath(__file__)), "..")
AUDIO = os.path.join(ROOT, "assets", "audio")
FX_RATE = 44100
MUSIC_RATE = 22050
NOTES = {"C": -9, "C#": -8, "Db": -8, "D": -7, "D#": -6, "Eb": -6, "E": -5, "F": -4, "F#": -3,
         "Gb": -3, "G": -2, "G#": -1, "Ab": -1, "A": 0, "A#": 1, "Bb": 1, "B": 2}


def hz(note):
    """'A4' -> 440.0."""
    name, octave = note[:-1], int(note[-1])
    return 440.0 * 2 ** ((NOTES[name] + 12 * (octave - 4)) / 12)


def wave_at(kind, phase, duty=0.5):
    if kind == "square":
        return 1.0 if phase < duty else -1.0
    if kind == "triangle":
        return 4.0 * abs(phase - 0.5) - 1.0
    if kind == "saw":
        return 2.0 * phase - 1.0
    return math.sin(2 * math.pi * phase)


def tone(seconds, kind, f0, f1, vol, rate, duty=0.5, attack=0.01, release=1.0, vibrato=0.0, rng=None):
    """A blip: `kind` sweeping f0 -> f1 Hz; noise steps at the frequency (low
    is a rumble, high a hiss). Attack in seconds, then a fade over the last
    `release` share of it."""
    count = int(seconds * rate)
    out = []
    phase = 0.0
    held = 0.0
    rng = rng or random.Random(1)
    for i in range(count):
        t = i / max(1, count)
        freq = f0 + (f1 - f0) * t
        if vibrato:
            freq *= 1.0 + vibrato * math.sin(2 * math.pi * 5.5 * i / rate)
        before = phase
        phase = (phase + freq / rate) % 1.0
        if kind == "noise":
            if phase < before or i == 0:
                held = rng.uniform(-1.0, 1.0)
            sample = held
        else:
            sample = wave_at(kind, phase, duty)
        env = min(1.0, (i / rate) / attack) if attack > 0 else 1.0
        if t > 1.0 - release:
            env *= (1.0 - t) / release
        out.append(sample * vol * env)
    return out


def silence(seconds, rate):
    return [0.0] * int(seconds * rate)


def mix(length, *parts):
    """Sums [(offset_seconds, samples, rate)] into one track of `length` samples."""
    out = [0.0] * length
    for offset, samples, rate in parts:
        start = int(offset * rate)
        for i, s in enumerate(samples):
            if start + i < length:
                out[start + i] += s
    return out


def write(path, samples, rate, peak, rms=None, loop=False):
    """Writes 16-bit mono at `peak` (or quieter, at `rms` for music, so a
    theme sits at the loops' loudness), the narrow squares' offset removed -
    except from a loop, whose seam the filter would open."""
    if not loop:
        out, last_in, last_out = [], 0.0, 0.0
        for s in samples:
            last_out = s - last_in + 0.995 * last_out
            last_in = s
            out.append(last_out)
        samples = out
    top = max(1e-9, max(abs(s) for s in samples))
    scale = peak / top
    if rms is not None:
        level = max(1e-9, (sum(s * s for s in samples) / len(samples)) ** 0.5)
        scale = min(scale, rms / level)
    with wave.open(path, "wb") as out:
        out.setnchannels(1)
        out.setsampwidth(2)
        out.setframerate(rate)
        out.writeframes(b"".join(struct.pack("<h", int(max(-32767, min(32767, s * scale)))) for s in samples))


# ---- effects ---------------------------------------------------------------

def dodge():
    rng = random.Random(11)
    whoosh = tone(0.17, "noise", 7000, 1400, 1.0, FX_RATE, attack=0.05, release=0.7, rng=rng)
    tail = tone(0.12, "triangle", 760, 380, 0.25, FX_RATE, attack=0.01)
    return mix(len(whoosh), (0, whoosh, FX_RATE), (0.03, tail, FX_RATE))


def roar():
    rng = random.Random(23)
    length = 0.8
    growl = tone(length, "square", 118, 58, 0.7, FX_RATE, duty=0.25, attack=0.06, release=0.5, vibrato=0.06)
    breath = tone(length, "noise", 1100, 260, 0.6, FX_RATE, attack=0.08, release=0.6, rng=rng)
    out = mix(int(length * FX_RATE), (0, growl, FX_RATE), (0, breath, FX_RATE))
    # A rattle in the throat.
    return [s * (0.75 + 0.25 * math.sin(2 * math.pi * 21 * i / FX_RATE)) for i, s in enumerate(out)]


def bounty():
    parts = []
    for i, note in enumerate(["C5", "E5", "G5"]):
        parts.append((i * 0.07, tone(0.08, "square", hz(note), hz(note), 0.5, FX_RATE, attack=0.004), FX_RATE))
    parts.append((0.21, tone(0.32, "square", hz("C6"), hz("C6"), 0.5, FX_RATE, attack=0.004, release=0.6), FX_RATE))
    parts.append((0.21, tone(0.32, "triangle", hz("C4"), hz("C4"), 0.6, FX_RATE, attack=0.004, release=0.6), FX_RATE))
    for i, note in enumerate(["G6", "C7"]):
        parts.append((0.3 + i * 0.05, tone(0.05, "triangle", hz(note), hz(note), 0.25, FX_RATE), FX_RATE))
    return mix(int(0.55 * FX_RATE), *parts)


def bell():
    """Teo's bell on the Night of Bells (PIX-253 step 9): struck, then left
    to ring down, its partials fading at their own pace, a slow beat in it."""
    rng = random.Random(31)
    length = 1.4
    strike = tone(0.03, "noise", 6000, 3000, 0.5, FX_RATE, attack=0.001, rng=rng)
    hum = tone(length, "triangle", hz("G4"), hz("G4") * 0.998, 0.8, FX_RATE, attack=0.004)
    prime = tone(length * 0.8, "triangle", hz("G5"), hz("G5"), 0.45, FX_RATE, attack=0.004)
    tierce = tone(length * 0.6, "square", hz("B5"), hz("B5"), 0.12, FX_RATE, duty=0.25, attack=0.004)
    nominal = tone(length * 0.4, "triangle", hz("D6"), hz("D6"), 0.3, FX_RATE, attack=0.002)
    out = mix(int(length * FX_RATE), (0, strike, FX_RATE), (0, hum, FX_RATE), (0, prime, FX_RATE), (0, tierce, FX_RATE), (0, nominal, FX_RATE))
    return [s * (0.85 + 0.15 * math.cos(2 * math.pi * 3.2 * i / FX_RATE)) for i, s in enumerate(out)]


def sunken_bell():
    """Undertow's bell, from under the sea: a great low one in D, its lip two hums a hair apart so it swells and sinks as
    it dies, no clapper heard, only the blow's weight, and the same stroke again off the bed of the bay."""
    base = hz("D3")
    parts = [(1.0, 0.55, 2.6), (1.0045, 0.4, 2.6), (1.995, 0.5, 1.5), (2.38, 0.3, 1.2), (2.99, 0.16, 0.8), (4.0, 0.12, 0.45), (5.33, 0.05, 0.2)]
    length = 5.0
    out = []
    for i in range(int(length * FX_RATE)):
        t = i / FX_RATE
        out.append(min(1.0, t / 0.014) * min(1.0, (length - t) / 1.2) * sum(loud * math.exp(-t / fades) * math.sin(2 * math.pi * base * ratio * t) for ratio, loud, fades in parts))
    blow = tone(0.16, "sine", 92, 61, 0.6, FX_RATE, attack=0.008)
    return mix(len(out), (0, out, FX_RATE), (0, blow, FX_RATE), (0.42, [s * 0.26 for s in out], FX_RATE))


def crystal():
    """A crystal passed close by (SingingCrystals), on C6: a glass's rim more than a bell's lip, two waves a hair apart, its high
    partials gone at once. Tuned up and down for its seven notes, F major's five, as the mine's own music."""
    base = hz("C6")
    out = []
    parts = [(1.0, 0.62, 0.9), (1.0028, 0.38, 0.9), (2.0, 0.2, 0.45), (2.756, 0.14, 0.2), (5.404, 0.07, 0.06)]
    for i in range(int(2.6 * FX_RATE)):
        t = i / FX_RATE
        out.append(min(1.0, t / 0.006) * min(1.0, (2.6 - t) / 0.3) * sum(loud * math.exp(-t / fades) * math.sin(2 * math.pi * base * ratio * t) for ratio, loud, fades in parts))
    return out


def through(samples, middle, wide):
    """`samples` heard through a hollow that rings at `middle` Hz, `wide` Hz across."""
    r = math.exp(-math.pi * wide / FX_RATE)
    out, last, before = [], 0.0, 0.0
    for s in samples:
        last, before = (1 - r) * s + 2 * r * math.cos(2 * math.pi * middle / FX_RATE) * last - r * r * before, last
        out.append(last)
    return out


def duck():
    """A duck on her water (Ducks), talking low to her young: two short quacks, the second under the first, a reed's buzz
    through a bill."""
    parts = []
    for at, f, loud in [(0.0, 262, 1.0), (0.21, 236, 0.65)]:
        reed = tone(0.15, "saw", f * 1.08, f * 0.9, loud, FX_RATE, attack=0.012, release=0.6)
        parts += [(at, through(reed, 1050, 260), FX_RATE), (at, [0.5 * s for s in through(reed, 2200, 420)], FX_RATE)]
    return mix(int(0.42 * FX_RATE), *parts)


def shutter():
    """A postcard taken (PhotoScreen): a small wooden shutter, open and shut, and the plate settling behind it."""
    rng = random.Random(7)
    parts = []
    for at, f, loud in [(0.0, 900, 0.8), (0.075, 620, 1.0)]:
        leaf = tone(0.045, "noise", f * 4, f * 1.6, loud, FX_RATE, attack=0.002, release=0.9, rng=rng)
        parts += [(at, through(leaf, f, 500), FX_RATE), (at, tone(0.05, "triangle", f * 0.5, f * 0.3, 0.3 * loud, FX_RATE, attack=0.002), FX_RATE)]
    return mix(int(0.2 * FX_RATE), *parts)


def whistle():
    """Two fingers and a breath for Tomorrow (features/horse): up a fifth, held, and let fall, a little air round it."""
    rng = random.Random(4)
    parts = []
    for at, long, f0, f1, loud in [(0.0, 0.13, 1180, 1620, 0.8), (0.12, 0.2, 1620, 1660, 1.0), (0.31, 0.19, 1640, 1120, 0.7)]:
        parts.append((at, tone(long, "triangle", f0, f1, loud, FX_RATE, attack=0.03, release=0.5, vibrato=0.006), FX_RATE))
        parts.append((at, [0.25 * s for s in through(tone(long, "noise", 9000, 9000, loud, FX_RATE, attack=0.03, release=0.6, rng=rng), 1700, 500)], FX_RATE))
    return mix(int(0.55 * FX_RATE), *parts)


def snort():
    """Tomorrow pulling up: a breath let out through loose lips, a flutter that slows."""
    rng = random.Random(11)
    air = through(tone(0.5, "noise", 5200, 2600, 1.0, FX_RATE, attack=0.03, release=0.95, rng=rng), 420, 360)
    nose = through(tone(0.5, "noise", 7000, 4200, 0.5, FX_RATE, attack=0.02, release=0.9, rng=rng), 1150, 700)
    out, phase = [], 0.0
    for i, s in enumerate(air):
        phase += (27 - 11 * i / len(air)) / FX_RATE
        out.append((s + nose[i]) * (0.25 + 0.75 * abs(math.sin(math.pi * phase))))
    return mix(int(0.5 * FX_RATE), (0.0, out, FX_RATE))


def sail():
    """The boat's sail let fall from its yard (Boat): cloth running out in soft claps, closer and closer, the last of them
    the wind in it. Its light is where the packs' cloth in the wind has its own, from 750 to 2600 Hz."""
    rng = random.Random(19)
    parts = []
    for at, long, loud in [(0.0, 0.11, 0.3), (0.12, 0.1, 0.42), (0.21, 0.09, 0.55), (0.29, 0.34, 1.0)]:
        clap = tone(long, "noise", 9000, 3200, loud, FX_RATE, attack=0.016, release=0.9, rng=rng)
        parts += [(at, through(clap, 900, 800), FX_RATE), (at, [0.6 * s for s in through(clap, 1700, 1300)], FX_RATE)]
    parts.append((0.29, tone(0.14, "triangle", 150, 90, 0.18, FX_RATE, attack=0.008), FX_RATE))
    return mix(int(0.64 * FX_RATE), *parts)


def stair_rise():
    """A way out opening where a boss fell (PIX-339), timed to StairRise: a
    rumble as the floor cracks, stone grinding as the slabs sink into steps
    (three of them settling, at 0.3 s), then a gust of air down the stair as
    it opens (1.1 s)."""
    rng = random.Random(41)
    length = 1.6
    rumble = tone(0.8, "noise", 90, 55, 0.8, FX_RATE, attack=0.08, release=0.5, rng=rng)
    under = tone(0.8, "square", 48, 40, 0.25, FX_RATE, duty=0.25, attack=0.08, release=0.5)
    grind = tone(0.45, "noise", 420, 180, 0.45, FX_RATE, attack=0.03, release=0.6, rng=rng)
    parts = [(0, rumble, FX_RATE), (0, under, FX_RATE), (0.3, grind, FX_RATE)]
    for i, at in enumerate([0.32, 0.55, 0.78]):
        parts.append((at, tone(0.06, "square", 140 - i * 15, 60, 0.5, FX_RATE, attack=0.002), FX_RATE))
    gust = tone(0.5, "noise", 2600, 900, 0.35, FX_RATE, attack=0.15, release=0.7, rng=rng)
    parts.append((1.1, gust, FX_RATE))
    return mix(int(length * FX_RATE), *parts)


# ---- ambience one-shots ----------------------------------------------------

def birds(seed):
    rng = random.Random(100 + seed)
    parts, at = [], 0.0
    for _ in range(rng.randint(2, 4)):
        f = rng.uniform(2300, 3500)
        up = rng.random() < 0.6
        length = rng.uniform(0.04, 0.08)
        parts.append((at, tone(length, "triangle", f, f * (1.35 if up else 0.75), 0.6, FX_RATE, attack=0.005), FX_RATE))
        at += length + rng.uniform(0.04, 0.11)
    return mix(int((at + 0.1) * FX_RATE), *parts)


def crickets(seed):
    rng = random.Random(200 + seed)
    f = rng.uniform(4200, 4900)
    parts, at = [], 0.0
    for _ in range(2):
        for _ in range(rng.randint(3, 5)):
            parts.append((at, tone(0.018, "square", f, f, 0.35, FX_RATE, attack=0.002, release=0.5), FX_RATE))
            at += 0.042
        at += rng.uniform(0.12, 0.2)
    return mix(int((at + 0.05) * FX_RATE), *parts)


def chatter(seed):
    """Two neighbours talking far off: syllables of a voice's pitch, each with
    a breath of a consonant, the second voice answering lower."""
    rng = random.Random(300 + seed)
    parts, at = [], 0.0
    for speaker in range(2):
        base = rng.uniform(190, 250) if speaker == 0 else rng.uniform(130, 170)
        for _ in range(rng.randint(3, 6)):
            length = rng.uniform(0.05, 0.11)
            f = base * rng.uniform(0.9, 1.2)
            parts.append((at, tone(0.012, "noise", 3000, 2000, 0.25, FX_RATE, attack=0.001, rng=rng), FX_RATE))
            parts.append((at + 0.01, tone(length, "triangle", f, f * rng.uniform(0.85, 1.1), 0.6, FX_RATE, attack=0.01, release=0.5), FX_RATE))
            at += length + rng.uniform(0.02, 0.06)
        at += rng.uniform(0.15, 0.3)
    return mix(int((at + 0.05) * FX_RATE), *parts)


def chimes(seed):
    """The night market's glass, hung in its rigging: a breath of wind goes through it and three or four pieces ring, never the
    same twice, on E minor's five notes (the theme's there), higher than any voice."""
    rng = random.Random(500 + seed)
    notes = ["E5", "G5", "A5", "B5", "D6", "E6", "G6"]
    parts, at = [(1.0, 0.6, 0.55), (1.003, 0.3, 0.55), (2.756, 0.22, 0.16), (5.404, 0.07, 0.05)], 0.0
    rung = []
    for k in range(rng.randint(3, 4)):
        base, loud = hz(notes.pop(rng.randrange(len(notes)))), rng.uniform(0.45, 1.0) * (0.85 ** k)
        rung.append((at, [loud * min(1.0, i / (0.003 * FX_RATE)) * sum(much * math.exp(-i / FX_RATE / fades) * math.sin(2 * math.pi * base * ratio * i / FX_RATE) for ratio, much, fades in parts)
                          for i in range(int(1.6 * FX_RATE))], FX_RATE))
        at += rng.uniform(0.1, 0.34)
    out = mix(int((at + 1.6) * FX_RATE), *rung)
    return [s * min(1.0, (len(out) - i) / (0.2 * FX_RATE)) for i, s in enumerate(out)]


def fire(seed):
    """A fire's crackle: pops of noise over a low hiss."""
    rng = random.Random(400 + seed)
    length = 0.7
    parts = [(0, tone(length, "noise", 1600, 1200, 0.18, FX_RATE, attack=0.1, release=0.4, rng=rng), FX_RATE)]
    at = rng.uniform(0.0, 0.08)
    while at < length - 0.05:
        pop = rng.uniform(0.004, 0.014)
        parts.append((at, tone(pop, "noise", rng.uniform(5000, 11000), 2000, rng.uniform(0.5, 1.0), FX_RATE, attack=0.0005, release=0.9, rng=rng), FX_RATE))
        at += rng.uniform(0.03, 0.16)
    return mix(int(length * FX_RATE), *parts)


# ---- beds ------------------------------------------------------------------

def wind(deep):
    """Wind on the mountain's floors: stepped noise through a slowly opening
    and closing low-pass, swelling and falling. Its moves repeat exactly
    over the loop, and the end is folded into the start so it never clicks."""
    rng = random.Random(500 + deep)
    seconds, fold = 8.0, 0.6
    count = int((seconds + fold) * MUSIC_RATE)
    low, high = (90, 380) if deep else (260, 900)
    out, level, held, phase = [], 0.0, 0.0, 0.0
    for i in range(count):
        t = i / MUSIC_RATE
        sweep = 0.5 + 0.5 * math.sin(2 * math.pi * t / 4.0) * math.sin(2 * math.pi * t / 8.0 + 1.0)
        cutoff = low + (high - low) * sweep
        before = phase
        phase = (phase + 3000 / MUSIC_RATE) % 1.0
        if phase < before:
            held = rng.uniform(-1.0, 1.0)
        alpha = 1 - math.exp(-2 * math.pi * cutoff / MUSIC_RATE)
        level += alpha * (held - level)
        gust = 0.55 + 0.45 * math.sin(2 * math.pi * t / 8.0) ** 2
        sample = level * gust
        if deep:
            sample += 0.12 * math.sin(2 * math.pi * 44 * t) * gust
        out.append(sample)
    body = out[: int(seconds * MUSIC_RATE)]
    tail = out[int(seconds * MUSIC_RATE):]
    for i, s in enumerate(tail):
        w = i / len(tail)
        body[i] = body[i] * w + s * (1 - w)
    return body


def rain():
    """A shower on the land (PIX-224): a soft hiss of fine noise, breathing
    once over the loop, under many small drops - each a short, falling tick
    of a high tone. Folded like the wind, so it loops without a click."""
    rng = random.Random(900)
    seconds, fold = 8.0, 0.6
    count = int((seconds + fold) * MUSIC_RATE)
    out, low, lower = [], 0.0, 0.0
    for i in range(count):
        t = i / MUSIC_RATE
        noise = rng.uniform(-1.0, 1.0)
        low += 0.45 * (noise - low)
        lower += 0.08 * (low - lower)
        breath = 0.85 + 0.15 * math.sin(2 * math.pi * t / seconds)
        out.append((0.55 * (low - lower) + 0.25 * lower) * breath)
    for _ in range(int((seconds + fold) * 70)):
        at = rng.randrange(0, count - 500)
        level = rng.uniform(0.08, 0.35)
        f0 = rng.uniform(2200.0, 4800.0)
        for j in range(480):
            t = j / MUSIC_RATE
            f = f0 * (1.0 - 0.35 * j / 480)
            out[at + j] += level * math.exp(-j / 55.0) * math.sin(2 * math.pi * f * t)
    body = out[: int(seconds * MUSIC_RATE)]
    tail = out[int(seconds * MUSIC_RATE):]
    for i, s in enumerate(tail):
        w = i / len(tail)
        body[i] = body[i] * w + s * (1 - w)
    return body


def thunder(kind):
    """Thunder (PIX-491): stepped noise through a low-pass that closes as it
    rolls away. `near` cracks at once - a bright burst, two smaller ones on
    its heels - then rumbles; `far` only rumbles, swelling in slowly and
    rolling on in a few waves; `inside` is the far one through a roof,
    duller and shorter. A low hum under each, so it is felt."""
    rng = random.Random({"near": 4910, "far": 4911, "inside": 4912}[kind])
    seconds = {"near": 3.6, "far": 4.6, "inside": 3.8}[kind]
    top, floor = {"near": (520.0, 70.0), "far": (240.0, 55.0), "inside": (130.0, 45.0)}[kind]
    count = int(seconds * MUSIC_RATE)
    # The rolls: a few swells, each later one smaller.
    rolls = [(rng.uniform(0.25, seconds * 0.7), rng.uniform(0.25, 0.6), rng.uniform(0.35, 0.8)) for _ in range(5)]
    out, level, lower, held, phase = [], 0.0, 0.0, 0.0, 0.0
    for i in range(count):
        t = i / MUSIC_RATE
        before = phase
        phase = (phase + 5200 / MUSIC_RATE) % 1.0
        if phase < before:
            held = rng.uniform(-1.0, 1.0)
        cutoff = floor + (top - floor) * math.exp(-t / (seconds * 0.3))
        alpha = 1 - math.exp(-2 * math.pi * cutoff / MUSIC_RATE)
        level += alpha * (held - level)
        lower += alpha * (level - lower)
        swell = min(1.0, t / (0.04 if kind == "near" else 0.45)) * math.exp(-t / (seconds * 0.34))
        for at, wide, high in rolls:
            swell += high * math.exp(-((t - at) / wide) ** 2) * math.exp(-t / (seconds * 0.5))
        hum = 0.1 * math.sin(2 * math.pi * 43 * t) * math.exp(-t / (seconds * 0.4))
        out.append((lower * 2.2 + hum) * swell * min(1.0, (seconds - t) / 0.5))
    if kind == "near":
        for at, vol in [(0.0, 1.0), (0.07, 0.55), (0.19, 0.4)]:
            crack = tone(0.11, "noise", 6000, 1400, vol * max(abs(s) for s in out) * 0.9, MUSIC_RATE, attack=0.002, release=0.85, rng=rng)
            for j, s in enumerate(crack):
                out[int(at * MUSIC_RATE) + j] += s
    return out


# ---- themes ----------------------------------------------------------------

def theme(spec, loop=False):
    """A short story theme: voices of notes ("D4:1", "-:0.5" a rest, "x:1" a
    drum hit) at `bpm`, each voice its wave, duty and volume. A `loop` ends
    on its last beat, no tail: it plays round from there."""
    beat = 60.0 / spec["bpm"]
    parts, end = [], 0.0
    for voice in spec["voices"]:
        at = 0.0
        rng = random.Random(7)
        for token in voice["notes"].split():
            note, beats = token.split(":")
            length = float(beats) * beat
            if note == "x":
                hit = tone(min(length, 0.12), "noise", 900, 120, voice["vol"], MUSIC_RATE, attack=0.001, release=0.9, rng=rng)
                parts.append((at, hit, MUSIC_RATE))
            elif note != "-":
                f = hz(note)
                body = tone(length * 0.95, voice["wave"], f, f, voice["vol"], MUSIC_RATE, duty=voice.get("duty", 0.5),
                            attack=0.012, release=voice.get("release", 0.35), vibrato=voice.get("vibrato", 0.0))
                parts.append((at, body, MUSIC_RATE))
            at += length
        end = max(end, at)
    return mix(round(end * MUSIC_RATE) if loop else int((end + 0.4) * MUSIC_RATE), *parts)


def main():
    doc = json.load(open(os.path.join(ROOT, "assets", "data", "audio.json")))
    write(os.path.join(AUDIO, "sfx", "dodge.wav"), dodge(), FX_RATE, 1900)
    write(os.path.join(AUDIO, "sfx", "roar.wav"), roar(), FX_RATE, 2600)
    write(os.path.join(AUDIO, "sfx", "bounty.wav"), bounty(), FX_RATE, 2300)
    write(os.path.join(AUDIO, "sfx", "bell.wav"), bell(), FX_RATE, 2400)
    write(os.path.join(AUDIO, "sfx", "sunkenBell.wav"), sunken_bell(), FX_RATE, 2400)
    write(os.path.join(AUDIO, "sfx", "stairRise.wav"), stair_rise(), FX_RATE, 2400)
    write(os.path.join(AUDIO, "sfx", "crystal.wav"), crystal(), FX_RATE, 2400)
    write(os.path.join(AUDIO, "sfx", "duck.wav"), duck(), FX_RATE, 1500)
    write(os.path.join(AUDIO, "sfx", "shutter.wav"), shutter(), FX_RATE, 1500)
    write(os.path.join(AUDIO, "sfx", "sail.wav"), sail(), FX_RATE, 1500)
    write(os.path.join(AUDIO, "sfx", "whistle.wav"), whistle(), FX_RATE, 1300)
    write(os.path.join(AUDIO, "sfx", "snort.wav"), snort(), FX_RATE, 1500)
    makers = {"birds": (birds, 650), "crickets": (crickets, 420), "chatter": (chatter, 520), "chimes": (chimes, 520), "fire": (fire, 760)}
    for name, extra in doc["ambienceExtras"].items():
        make, peak = makers[name]
        for v in range(extra["variants"]):
            write(os.path.join(AUDIO, "ambience", "%s_%d.wav" % (name, v)), make(v), FX_RATE, peak)
    for name in doc["beds"]:
        bed, peak = (rain(), 1300) if name == "rain" else (wind(name == "deepwind"), 900)
        write(os.path.join(AUDIO, "ambience", "bed_%s.wav" % name), bed, MUSIC_RATE, peak, loop=True)
    for kind, peak in [("near", 4800), ("far", 2600), ("inside", 1700)]:
        write(os.path.join(AUDIO, "ambience", "thunder_%s.wav" % kind), thunder(kind), MUSIC_RATE, peak)
    for name, spec in doc["themes"].items():
        write(os.path.join(AUDIO, "music", "theme_%s.wav" % name), theme(spec), MUSIC_RATE, 4000, rms=520)
    # A loop keeps its offset (write), so a looped track's squares are duty 0.5.
    for name, spec in doc["tracks"].items():
        if "voices" in spec:
            write(os.path.join(AUDIO, "music", "%s.wav" % name), theme(spec, loop=True), MUSIC_RATE, 4000, rms=520, loop=True)
    print("wrote the effects, %d ambience sets, %d beds and %d themes" % (len(doc["ambienceExtras"]), len(doc["beds"]), len(doc["themes"])))


if __name__ == "__main__":
    main()
