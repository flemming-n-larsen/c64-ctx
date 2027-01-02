# Explained in music/sid-wizard.md: Read a song from SID-Wizard (.swm): notes, instruments, chords and tempos. Needs only Python 3.
# python swm-read.py song.swm                     print each voice's patterns, then instruments and tables
import sys

NAMES = ["C-", "C#", "D-", "D#", "E-", "F-", "F#", "G-", "G#", "A-", "A#", "B-"]
EFFECTS = {0x78: "por", 0x79: "syn", 0x7A: "sy-", 0x7B: "rng", 0x7C: "rn-", 0x7D: "+++", 0x7E: "---", 0x7F: "..."}


class Song:
    def __init__(self, data):
        start = data.find(b"SWM1", 0, 32)
        if start < 0:
            raise ValueError("not a song from SID-Wizard")
        data = data[start:]
        self.calls, self.author = data[4], data[24:64]
        voices, patterns, instruments, chords, tempos = data[12:17]
        self.end = len(data)
        self.data = data
        # The size of a part is stored after it, so the file is read from the end.
        self.funk = self.take(max(voices // 3, 1) * 2)      # two tempos for each tune in the file
        self.tempos = self.take(tempos)
        self.chords = self.take(chords)
        self.instruments = [self.instrument() for _ in range(instruments)][::-1]
        self.patterns = [self.pattern() for _ in range(patterns)][::-1]
        self.orders = [self.take(self.take(1)[0]) for _ in range(voices)][::-1]
        self.rest = self.end - 64                           # 0 when everything was read

    def take(self, size):
        self.end -= size
        return self.data[self.end:self.end + size]

    def instrument(self):
        name = self.take(8)
        return name, self.take(self.take(1)[0])

    def pattern(self):
        """The size counts the unpacked bytes and one end byte, so unpack from the end until they are all there."""
        length = self.take(1)[0]
        left = self.take(1)[0] - 1
        data = b""
        while len(data) < left:
            byte, before = self.take(1)[0], self.data[self.end - 1]
            if 0x70 <= byte <= 0x77 and (before == 0 or 0x70 <= before <= 0x77):
                data = bytes(byte - 0x6E) + data            # 2 to 9 empty rows
            else:
                data = bytes([byte]) + data
        return length, data

    def rows(self, number):
        """The rows of a pattern: note, instrument, effect, value of the effect. 0 = nothing. Patterns count from 1."""
        length, data = self.patterns[number - 1]
        at, rows = 0, []
        while at < len(data):
            row = [data[at], 0, 0, 0]
            at += 1
            for column in 1, 2:
                if row[column - 1] & 0x80:
                    row[column - 1] &= 0x7F
                    row[column] = data[at]
                    at += 1
            if 0 < row[2] < 0x20:
                row[3] = data[at]
                at += 1
            rows.append(row)
        return rows + [[0, 0, 0, 0]] * (length - len(rows))


def note_name(note):
    if note == 0:
        return "..."
    if note < 0x60:
        return NAMES[(note - 1) % 12] + str((note - 1) // 12)
    return EFFECTS.get(note, "v%02x" % note)


def text(data):
    return "".join(chr(c) if 32 <= c < 127 else " " for c in data).strip()


if __name__ == "__main__":
    with open(sys.argv[1], "rb") as file:
        song = Song(file.read())
    print(f"{text(song.author)}: {len(song.orders) // 3} tune(s), {len(song.patterns)} patterns, "
          f"{len(song.instruments)} instruments, {song.calls} call(s) per frame")
    for number, order in enumerate(song.orders):
        print(f"tune {number // 3} voice {number % 3 + 1}: {order.hex(' ')}")
    for number, (length, _) in enumerate(song.patterns, 1):
        print(f"\npattern {number:02x}, {length} rows")
        for index, row in enumerate(song.rows(number)):
            print(f"  {index:02x}: {note_name(row[0])} " + " ".join("%02x" % v if v else ".." for v in row[1:]))
    for number, (name, data) in enumerate(song.instruments, 1):
        print(f"\ninstrument {number:02x} {text(name)}\n  {data[:16].hex(' ')}\n  {data[16:].hex(' ')}")
    print(f"\nchords {song.chords.hex(' ')}\ntempos {song.tempos.hex(' ')}\ntwo tempos for each tune {song.funk.hex(' ')}")
