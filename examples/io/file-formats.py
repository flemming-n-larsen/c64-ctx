"""Explained in io/file-formats.md: Write a program as P00, T64 and TAP, and read programs back out of them.

    python file-formats.py write game.prg       makes game.p00, game.t64 and game.tap beside it
    python file-formats.py read game.tap        lists the programs in a file, and writes each as a PRG
"""
import sys
from pathlib import Path

SHORT, MEDIUM, LONG = 0x30, 0x42, 0x56      # pulses of the KERNAL, in units of 8 cycles


def petscii(name, length, fill):
    return name.upper().encode('ascii', 'replace')[:length].ljust(length, fill)


def word(value):
    return value.to_bytes(2, 'little')


def to_p00(prg, name):
    return b'C64File\0' + petscii(name, 16, b'\0') + b'\0\0' + prg


def to_t64(prg, name):
    start = prg[0] + 256 * prg[1]
    head = b'C64S tape image file'.ljust(32, b'\0') + word(0x0101) + word(1) + word(1) + word(0) + petscii(name, 24, b' ')
    entry = bytes([1, 0x82]) + word(start) + word(start + len(prg) - 2) + word(0) + (96).to_bytes(4, 'little') + bytes(4)
    return head + entry + petscii(name, 16, b' ') + prg[2:]


def tape_byte(value):
    bits = [value >> i & 1 for i in range(8)]
    bits.append(1 ^ sum(bits) & 1)                              # the number of ones is odd
    return bytes([LONG, MEDIUM]) + b''.join(bytes([MEDIUM, SHORT] if bit else [SHORT, MEDIUM]) for bit in bits)


def tape_block(data, leader):
    check = 0
    for value in data:
        check ^= value
    out = bytes([SHORT]) * leader
    for first in (0x80, 0):                                     # everything is on the tape twice
        for value in [*(first + i for i in range(9, 0, -1)), *data, check]:
            out += tape_byte(value)
        out += bytes([LONG, SHORT]) + bytes([SHORT]) * 79
    return out


def to_tap(prg, name):
    start = prg[0] + 256 * prg[1]
    kind = 1 if start == 0x0801 else 3                          # 1: LOAD may move it. 3: it stays at its address
    header = (bytes([kind]) + word(start) + word(start + len(prg) - 2) + petscii(name, 16, b' ')).ljust(192, b' ')
    pause = bytes([0]) + (500000).to_bytes(3, 'little')         # half a second: 0, and then a number of cycles
    pulses = pause + tape_block(header, 6000) + pause + tape_block(prg[2:], 2000) + pause
    return b'C64-TAPE-RAW' + bytes([1, 0, 0, 0]) + len(pulses).to_bytes(4, 'little') + pulses


def read_pulses(tap):
    """The pulses of a TAP file, in cycles"""
    at, end = 20, 20 + int.from_bytes(tap[16:20], 'little')
    while at < min(end, len(tap)):
        if tap[at]:
            yield tap[at] * 8
        elif tap[12] == 0:
            yield 256 * 8                                       # version 0 only says: longer than 255
        else:
            yield int.from_bytes(tap[at + 1:at + 4], 'little')
            at += 3
        at += 1


def read_blocks(tap):
    """The first copy of each block of the KERNAL, with the countdown taken off. Turbo loaders are left out"""
    kinds = ''.join('s' if c < 456 else 'm' if c < 608 else 'l' if c < 900 else ' ' for c in read_pulses(tap))
    data, at = bytearray(), kinds.find('lm')
    while at >= 0:
        pairs = [kinds[i:i + 2] for i in range(at + 2, at + 20, 2)]
        bits = [pair == 'ms' for pair in pairs]
        if sum(bits) & 1 == 0 or any(pair not in ('ms', 'sm') for pair in pairs):
            raise SystemExit('a bad byte on the tape')
        data.append(sum(bit << i for i, bit in enumerate(bits[:8])))
        at += 20
        if kinds[at:at + 2] == 'lm':
            continue
        check = 0
        for value in data[9:]:
            check ^= value
        if data[0] == 0x89:
            if check:
                raise SystemExit('a wrong sum on the tape')
            yield bytes(data[9:-1])
        data, at = bytearray(), kinds.find('lm', at)


def read(file):
    """(name, PRG) for each program in the file"""
    raw = file.read_bytes()
    if raw.startswith(b'C64File\0'):
        yield raw[8:24].rstrip(b'\0'), raw[26:]
    elif raw.startswith(b'C64-TAPE-RAW'):
        header = None
        for block in read_blocks(raw):
            if header:
                yield header[5:21].rstrip(), header[1:3] + block
                header = None
            elif block[0] in (1, 3):
                header = block
    elif raw.startswith(b'C64'):
        for at in range(64, 64 + 32 * int.from_bytes(raw[34:36], 'little'), 32):
            entry = raw[at:at + 32]
            if entry[0] == 1:
                start, end = int.from_bytes(entry[2:4], 'little'), int.from_bytes(entry[4:6], 'little')
                data = int.from_bytes(entry[8:12], 'little')
                yield entry[16:].rstrip(), entry[2:4] + raw[data:data + end - start]
    else:
        raise SystemExit('not a P00, T64 or TAP file')


if __name__ == '__main__':
    if len(sys.argv) != 3 or sys.argv[1] not in ('read', 'write'):
        raise SystemExit(__doc__)
    path = Path(sys.argv[2])
    if sys.argv[1] == 'write':
        for ending, make in (('.p00', to_p00), ('.t64', to_t64), ('.tap', to_tap)):
            path.with_suffix(ending).write_bytes(make(path.read_bytes(), path.stem))
    else:
        for number, (name, prg) in enumerate(read(path), 1):
            target = path.with_name(f'{path.stem}-{number}.prg')
            target.write_bytes(prg)
            start = prg[0] + 256 * prg[1]
            print(f'{name.decode("ascii", "replace"):16}  ${start:04x}-${start + len(prg) - 3:04x}  {target.name}')
