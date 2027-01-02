# Explained in sid/samples-volume-table.md: Makes the table for samples through $D418. Needs only Python 3.
# python volume-levels.py recording.wav table.bin     a recording of volume-levels.asm, from VICE or from a real C64 on PAL
# The table has 256 bytes: for each sample, 0 to 255, the value for $D418 that comes closest.
import array
import math
import sys
import wave

with wave.open(sys.argv[1]) as w:
    rate, channels = w.getframerate(), w.getnchannels()
    if w.getsampwidth() != 2:
        sys.exit("16 bits, please")
    sound = array.array("h", w.readframes(w.getnframes()))[::channels]

hold = 2048 * rate / 985248             # samples of the recording for each level
loudest = max(map(abs, sound))
first = next((i for i in range(int(20 * hold), len(sound)) if abs(sound[i] - sound[i - int(hold / 4)]) > loudest / 8), None)
if first is None or len(sound) < first + (22 + 256 * 12) * hold:
    sys.exit("this is not a recording of volume-levels.asm, or its end is missing")


def middle(start):
    """The sound in the second half of one level, without the last part."""
    part = sound[int(first + (start + 0.45) * hold):int(first + (start + 0.9) * hold)]
    return sum(part) / len(part)


step = []
for value in range(256):
    at = 22 + value * 12
    step.append(sum(middle(at + 2 * i) - middle(at + 2 * i + 1) for i in range(1, 6)) / 5)
low, high = min(step), max(step)


def fault(values):
    """How far the sound is from the samples, for the same range: as bits."""
    far = [min(abs(low + (high - low) * (i + 0.5) / 2048 - step[v]) for v in values) for i in range(2048)]
    return math.log2((high - low) / math.sqrt(12 * sum(f * f for f in far) / len(far)))


table = bytes(min(range(256), key=lambda v: (abs(low + (high - low) * i / 255 - step[v]), v)) for i in range(256))
with open(sys.argv[2], "wb") as file:
    file.write(table)
print(f"steps from {low:.0f} to {high:.0f}; {len(set(table))} different values; as good as {fault(range(256)):.1f} bits")
