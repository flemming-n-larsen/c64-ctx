# Explained in music/goattracker.md: Write a song file (.sng) for GoatTracker 2 from Python. Needs only Python 3.
# python goattracker-song.py tune.sng
# gt2reloc tune.sng tune.prg -W10                 export it to $1000 with the packer that comes with GoatTracker
import struct
import sys

NAMES = ["C-", "C#", "D-", "D#", "E-", "F-", "F#", "G-", "G#", "A-", "A#", "B-"]
REST, KEYOFF, END = 0xBD, 0xBE, 0xFF

# attack/decay, sustain/release, first row in the wave, pulse, filter and speed table,
# vibrato delay, ticks of hard restart, waveform in the first frame, name
INSTRUMENTS = [
    (0x09, 0x40, 1, 1, 0, 0, 0, 2, 0x09, "BASS"),
    (0x0A, 0x00, 3, 3, 0, 0, 0, 2, 0x09, "MINOR CHORD"),
    (0x0A, 0x00, 8, 3, 0, 0, 0, 2, 0x09, "MAJOR CHORD"),
    (0x19, 0x88, 13, 0, 0, 1, 12, 2, 0x09, "LEAD"),
    (0x08, 0x00, 15, 1, 0, 0, 0, 2, 0x09, "SNARE"),
]
# Each table has rows of two bytes, counted from 1. $FF jumps to the row on the right; $00 there means stop.
WAVE = [
    (0x41, 0x00), (0xFF, 0x00),                                         # 1: pulse
    (0x41, 0x00), (0x00, 0x03), (0x00, 0x07), (0x00, 0x00), (0xFF, 4),  # 3: note, +3, +7
    (0x41, 0x00), (0x00, 0x04), (0x00, 0x07), (0x00, 0x00), (0xFF, 9),  # 8: note, +4, +7
    (0x21, 0x00), (0xFF, 0x00),                                         # 13: sawtooth
    (0x81, 0xC8), (0x41, 0xA0), (0x80, 0xC0), (0x80, 0xBC), (0xFF, 0),  # 15: noise
]
PULSE = [(0x88, 0x00), (0xFF, 0x00), (0x84, 0x00), (0x20, 0x20), (0x20, 0xE0), (0xFF, 4)]
FILTER = []
SPEED = [(0x03, 0x30)]                                                  # vibrato

# Patterns: "note instrument", "." for a row without anything, "off" to let the note fade
BASS = "A-1 1|.|A-1 1|.|G-3 5|.|A-2 1|.|F-1 1|.|F-1 1|.|G-3 5|.|F-2 1|.|" \
       "C-2 1|.|C-2 1|.|G-3 5|.|C-3 1|.|G-1 1|.|G-1 1|.|G-3 5|.|G-2 1|."
CHORDS = "A-3 2|.|.|A-3 2|.|.|A-3 2|.|F-3 3|.|.|F-3 3|.|.|F-3 3|.|" \
         "C-4 3|.|.|C-4 3|.|.|C-4 3|.|G-3 3|.|.|G-3 3|.|.|G-3 3|."
LEAD1 = "E-4 4|.|.|.|D-4 4|.|C-4 4|.|A-3 4|.|.|.|.|.|off|.|" \
        "G-4 4|.|.|.|E-4 4|.|C-4 4|.|D-4 4|.|.|.|.|.|off|."
LEAD2 = "A-4 4|.|.|.|G-4 4|.|E-4 4|.|F-4 4|.|.|.|A-4 4|.|off|.|" \
        "G-4 4|.|E-4 4|.|C-4 4|.|E-4 4|.|D-4 4|.|.|.|B-3 4|.|off|."
PATTERNS = [BASS, CHORDS, LEAD1, LEAD2]
ORDER = [[0, 0], [1, 1], [2, 3]]            # one list of patterns for each voice; it starts over at the end


def row(text):
    """One row: note, instrument, command, parameter."""
    if text == ".":
        return bytes([REST, 0, 0, 0])
    if text == "off":
        return bytes([KEYOFF, 0, 0, 0])
    note, instrument = text.split()
    return bytes([0x60 + NAMES.index(note[:2]) + 12 * int(note[2]), int(instrument), 0, 0])


def table(rows):
    return bytes([len(rows)]) + bytes(r[0] for r in rows) + bytes(r[1] for r in rows)


def song(name, author, released):
    data = b"GTS5" + b"".join(struct.pack("32s", text.encode("ascii")) for text in (name, author, released))
    data += bytes([1])                                                  # number of tunes
    for patterns in ORDER:
        data += bytes([len(patterns) + 1, *patterns, 0xFF, 0])          # $FF, start again at place 0
    data += bytes([len(INSTRUMENTS)])
    for *values, title in INSTRUMENTS:
        data += bytes(values) + struct.pack("16s", title.encode("ascii"))
    data += table(WAVE) + table(PULSE) + table(FILTER) + table(SPEED)
    data += bytes([len(PATTERNS)])
    for pattern in PATTERNS:
        rows = [row(text) for text in pattern.split("|")]
        data += bytes([len(rows) + 1]) + b"".join(rows) + bytes([END, 0, 0, 0])
    return data


if __name__ == "__main__":
    with open(sys.argv[1], "wb") as file:
        file.write(song("SMALL TUNE", "C64 ATLAS", "2027"))
