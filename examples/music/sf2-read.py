# Explained in music/sid-factory-2.md: Read a song from SID Factory II (.sf2): notes, instruments, commands and tables. Needs only Python 3.
# python sf2-read.py song.sf2                     print the first 64 rows and the tables
# python sf2-read.py song.sf2 500                 print 500 rows
import struct
import sys

NAMES = ["C-", "C#", "D-", "D#", "E-", "F-", "F#", "G-", "G#", "A-", "A#", "B-"]
NOTE_OFF, NOTE_ON = 0x00, 0x7E


class Song:
    def __init__(self, data):
        self.start = data[0] | data[1] << 8
        self.memory = bytearray(self.start) + data[2:]
        self.memory += bytes(0x10000 - len(self.memory))
        if self.word(self.start) != 0x1337:
            raise ValueError("not a song from SID Factory II")
        self.blocks = {}
        at = self.start + 2
        while self.memory[at] != 0xFF:
            number, size = self.memory[at], self.memory[at + 1]
            self.blocks[number] = bytes(self.memory[at + 2:at + 2 + size])
            at += 2 + size
        self.driver = self.text(self.blocks[1], 3)[0]
        self.init, self.stop, self.play = struct.unpack_from("<3H", self.blocks[2])
        (self.voices, self.lists_low, self.lists_high, self.sequences, self.low, self.high) = \
            struct.unpack_from("<BHHBHH", self.blocks[5])
        self.tables = list(self.read_tables(self.blocks[3]))

    def word(self, at):
        return self.memory[at] | self.memory[at + 1] << 8

    @staticmethod
    def text(block, at):
        """Names are screen codes and end with 0."""
        end = block.index(0, at)
        return "".join(chr(c + 64) if c < 32 else chr(c) for c in block[at:end]), end + 1

    def read_tables(self, block):
        at = 0
        while block[at] != 0xFF:
            kind, number = block[at], block[at + 1]
            name, at = self.text(block, at + 3)
            by_column = block[at]
            address, columns, rows = struct.unpack_from("<3H", block, at + 5)
            at += 12
            right, down = (rows, 1) if by_column else (1, columns)
            yield kind, number, name, [[self.memory[address + row * down + column * right]
                                        for column in range(columns)] for row in range(rows)]

    def order(self, voice):
        """The sequences of a voice, each with its transpose, until the song ends."""
        at = self.memory[self.lists_low + voice] | self.memory[self.lists_high + voice] << 8
        i, transpose = 0, 0
        while True:
            value = self.memory[at + i]
            i += 1
            if value == 0xFE:
                return
            if value == 0xFF:
                i = self.memory[at + i]
            elif value >= 0x80:
                transpose = value - 0xA0
            else:
                yield value, transpose

    def rows(self, voice):
        """One item for each row: sequence, transpose, note, tied, instrument, command. None = no change."""
        for number, transpose in self.order(voice):
            at = self.memory[self.low + number] | self.memory[self.high + number] << 8
            length = 0                          # stays the same until the next duration
            while self.memory[at] != 0x7F:
                tied, command, instrument = False, None, None
                value = self.memory[at]
                if value >= 0xC0:
                    command = value & 0x3F
                    at += 1
                    value = self.memory[at]
                if value >= 0xA0:
                    instrument = value & 0x1F
                    at += 1
                    value = self.memory[at]
                if value >= 0x80:
                    length, tied = value & 0x0F, bool(value & 0x10)
                    at += 1
                    value = self.memory[at]
                at += 1
                yield number, transpose, value, tied, instrument, command
                for _ in range(length):
                    yield number, transpose, NOTE_ON if value else NOTE_OFF, False, None, None


def show(row):
    if row is None:
        return " " * 12
    _, transpose, note, tied, instrument, command = row
    if note == NOTE_OFF:
        name = "---"
    elif note == NOTE_ON:
        name = "+++"
    else:
        name = NAMES[(note + transpose) % 12] + str((note + transpose) // 12)
    return "%s %s %s %s" % ("**" if tied else ".." if instrument is None else "%02x" % instrument,
                            ".." if command is None else "%02x" % command, name, " ")


if __name__ == "__main__":
    with open(sys.argv[1], "rb") as file:
        song = Song(file.read())
    print(f"{song.driver}: init ${song.init:04x}, play ${song.play:04x}")
    voices = [song.rows(voice) for voice in range(song.voices)]
    for number in range(int(sys.argv[2]) if len(sys.argv) > 2 else 64):
        line = [next(voice, None) for voice in voices]
        if not any(line):
            break
        print(f"{number:4}  " + "| ".join(show(row) for row in line).rstrip())
    for kind, number, name, rows in song.tables:
        while rows and not any(rows[-1]):
            rows.pop()
        print(f"\ntable {number}: {name}")
        for index, row in enumerate(rows):
            print(f"  {index:02x}: " + " ".join(f"{value:02x}" for value in row))
