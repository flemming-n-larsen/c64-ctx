# Explained in sid/samples-8bit.md: Makes drums.bin, the drum loop of samples-8bit.asm. Needs numpy.
# python make-drums.py drums.bin
import sys
import numpy as np

RATE = 985248 / 126             # samples per second on PAL
STEP = 8 * 312 * 63 // 126      # one step of the rhythm: 8 frames
LOOP = 16 * STEP                # 19,968 samples: 78 pages

noise = np.random.default_rng(1982)     # the same noise every time
t = np.arange(4000) / RATE


def high(x, a):                 # lets the high tones through
    y = np.zeros_like(x)
    before = now = 0
    for i, v in enumerate(x):
        now = a * (now + v - before)
        before = v
        y[i] = now
    return y


def tom(pitch):
    return .7 * np.sin(2 * np.pi * (pitch * t + 1.5 * (1 - np.exp(-20 * t)))) * np.exp(-12 * t)


# a sine that falls to 48 Hz, and a click
kick = (np.sin(2 * np.pi * (48 * t + 150 / 28 * (1 - np.exp(-28 * t)))) * np.exp(-9 * t)
        + .25 * noise.normal(size=4000) * np.exp(-400 * t))
# a tone and noise
snare = (.55 * np.sin(2 * np.pi * (185 * t + 1.2 * (1 - np.exp(-60 * t)))) * np.exp(-22 * t)
         + .42 * high(noise.normal(size=4000), .8) * np.exp(-15 * t))
closed_hat = .20 * high(noise.normal(size=4000), .3) * np.exp(-70 * t)
open_hat = .20 * high(noise.normal(size=4000), .3) * np.exp(-14 * t)

out = np.zeros(LOOP + 8000)


def put(steps, sound, volume=1.0):
    for s in steps:
        out[s * STEP:s * STEP + len(sound)] += volume * sound


put([0, 7, 10], kick, .95)
put([4, 12], snare)
put([2, 6, 10], closed_hat)
put([0, 4, 8, 12], closed_hat, .7)
put([13], closed_hat, .5)
put([14], open_hat)
put([14], tom(150))
put([15], tom(105))

out[:8000] += out[LOOP:]        # what rings after the end goes on at the start
out = np.tanh(out[:LOOP] * 1.15)
out /= abs(out).max()
np.clip(np.round(127.5 + 127 * out), 0, 255).astype(np.uint8).tofile(sys.argv[1])
