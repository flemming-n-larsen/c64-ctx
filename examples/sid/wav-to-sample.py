# Explained in sid/samples-8bit.md: Turns a WAV file into samples for the SID. Needs only Python 3.
# python wav-to-sample.py in.wav out.bin            8 bits, one sample every 126 cycles: samples-8bit.asm
# python wav-to-sample.py in.wav out.bin 4 123      4 bits, one sample every 123 cycles: digi-samples.asm
import math
import sys
import wave

name_in, name_out = sys.argv[1:3]
bits = int(sys.argv[3]) if len(sys.argv) > 3 else 8
period = int(sys.argv[4]) if len(sys.argv) > 4 else 126
if bits not in (4, 8):
    sys.exit("bits must be 4 or 8")
rate = 985248 / period          # PAL

with wave.open(name_in) as w:
    channels, size, rate_in = w.getnchannels(), w.getsampwidth(), w.getframerate()
    data = w.readframes(w.getnframes())

# all channels together, as one number per sample
values = [data[i] - 128 if size == 1 else int.from_bytes(data[i:i + size], "little", signed=True)
          for i in range(0, len(data) - size + 1, size)]
mono = [sum(values[i:i + channels]) / channels for i in range(0, len(values) - channels + 1, channels)]
if not mono:
    sys.exit("no sound in the file")
middle = sum(mono) / len(mono)
mono = [v - middle for v in mono]

# the new rate: tones above half of it must go away first, or they come back as wrong tones
cut = min(1, rate / rate_in) * .92
reach = 24 / cut
sound = []
for n in range(int(len(mono) * rate / rate_in)):
    x = n * rate_in / rate
    total = weight = 0
    for i in range(math.ceil(x - reach), math.floor(x + reach) + 1):
        d = (i - x) * cut
        h = (math.sin(math.pi * d) / (math.pi * d) if d else 1) * (.5 + .5 * math.cos(math.pi * (i - x) / reach))
        weight += h
        if 0 <= i < len(mono):
            total += h * mono[i]
    sound.append(total / weight)

# as loud as it can be, and silence until the page is full
top = max(map(abs, sound)) or 1
half = (2 ** bits - 1) / 2
out = [round(half + half * v / top) for v in sound]
page = 256 * 8 // bits
out += [2 ** (bits - 1)] * (-len(out) % page)
if bits == 4:
    out = [low | high << 4 for low, high in zip(out[::2], out[1::2])]
with open(name_out, "wb") as f:
    f.write(bytes(out))
print(f"{len(sound)} samples, {len(out) // 256} pages, {len(sound) / rate:.2f} seconds")
