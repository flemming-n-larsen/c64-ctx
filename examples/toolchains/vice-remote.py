# Explained in toolchains/remote.md: Control a VICE that is running: start a new build, change memory, take pictures. Needs only Python 3.
# Start VICE once:   x64sc -binarymonitor -binarymonitoraddress ip4://127.0.0.1:6502 -autostartprgmode 1
# python vice-remote.py run game.prg               start this program
# python vice-remote.py put font.bin 0x3000        write a file to memory; the program runs on
# python vice-remote.py put game.prg [from to]     the same with a PRG: to its own address, or only this part of it
# python vice-remote.py get score 4                read 4 bytes. Names come from a .vs file: --symbols game.vs
# python vice-remote.py regs | shot picture.png | joy 2 left,fire 10 | keys "RUN\r" | reset | quit
# python vice-remote.py save here.vsf | load here.vsf   the whole state of the machine
# python vice-remote.py video irq 500 demo.mp4      500 pictures with sound, one each time the program gets to "irq"
# python vice-remote.py watch game.asm             build and start again each time a file in the folder is saved
# python vice-remote.py watch game.asm --put font  the same, but only write from the label "font" to "font_end"
import argparse
import os
import re
import socket
import struct
import subprocess
import sys
import tempfile
import time
import zlib

JOYSTICK = {"up": 1, "down": 2, "left": 4, "right": 8, "fire": 16}


class Vice:
    """One connection. VICE stops the C64 at each command; "go" lets it run on."""

    def __init__(self, port=6502, host="127.0.0.1", timeout=10):
        self.socket = socket.create_connection((host, port), timeout)
        self.number = 0

    def __enter__(self):
        return self

    def __exit__(self, *_):
        self.socket.close()

    def read(self, size):
        data = b""
        while len(data) < size:
            part = self.socket.recv(size - len(data))
            if not part:
                raise ConnectionError("VICE has closed the connection")
            data += part
        return data

    def answer(self):
        """The next message: its type, the error, the number of the command, and the data."""
        _, _, size, kind, error, number = struct.unpack("<BBIBBI", self.read(12))
        return kind, error, number, self.read(size)

    def send(self, command, body=b""):
        """Send a command, and skip messages about other things until its answer is here."""
        self.number += 1
        self.socket.sendall(struct.pack("<BBIIB", 2, 2, len(body), self.number, command) + body)
        while True:
            _, error, number, data = self.answer()
            if number == self.number:
                if error:
                    raise RuntimeError(f"VICE refuses command ${command:02x}: error ${error:02x}")
                return data

    def go(self):
        self.send(0xAA)

    def get(self, address, size=1):
        return self.send(0x01, struct.pack("<BHHBH", 0, address, address + size - 1, 0, 0))[2:]

    def put(self, address, data):
        self.send(0x02, struct.pack("<BHHBH", 0, address, address + len(data) - 1, 0, 0) + data)

    def registers(self):
        def items(data, offset=2):
            for _ in range(struct.unpack_from("<H", data)[0]):
                yield data[offset + 1:offset + 1 + data[offset]]
                offset += 1 + data[offset]
        names = {i[0]: i[3:3 + i[2]].decode() for i in items(self.send(0x83, b"\0"))}
        return {names[i[0]]: struct.unpack_from("<H", i, 1)[0] for i in items(self.send(0x31, b"\0"))}

    def start(self, path):
        name = os.path.abspath(path).replace("\\", "/").encode()
        self.send(0xDD, struct.pack("<BHB", 1, 0, len(name)) + name)

    def keys(self, text):
        self.send(0x72, bytes([len(text)]) + text.encode("ascii"))

    def joystick(self, port, value, frames=0):
        self.send(0xA3, struct.pack("<BHH", port, value, frames))

    def state(self, command, path):
        """$41 saves the state of the machine in a file, $42 takes it back."""
        name = os.path.abspath(path).replace("\\", "/").encode()
        self.send(command, (b"\0\0" if command == 0x41 else b"") + bytes([len(name)]) + name)

    def resource(self, name, value):
        name, value = name.encode(), value.encode()
        self.send(0x52, bytes([0, len(name)]) + name + bytes([len(value)]) + value)

    def frame(self):
        """The visible part of the screen: width, height, lines of color numbers, and the colors."""
        data = self.send(0x84, b"\1\0")
        fields, width, lines, left, top = struct.unpack_from("<IHHHH", data)
        left -= 32                  # from the 320 x 200 pixels inside to the border, as in the screenshots of VICE
        top, inner, height = (top - 36, 384, 272) if lines == 312 else (top - 23, 384, 247)
        pixels = data[4 + fields + 4:]
        palette = self.send(0x91, b"\1")
        count = struct.unpack_from("<H", palette)[0]
        colors = b"".join(palette[3 + i * 4:6 + i * 4] for i in range(count))
        return inner, height, [pixels[(top + y) * width + left:][:inner] for y in range(height)], colors

    def picture(self, path):
        """The screen as a PNG, in the colors that VICE has now."""
        inner, height, lines, colors = self.frame()
        rows = b"".join(b"\0" + line for line in lines)

        def chunk(kind, body):
            return struct.pack(">I", len(body)) + kind + body + struct.pack(">I", zlib.crc32(kind + body))
        with open(path, "wb") as file:
            file.write(b"\x89PNG\r\n\x1a\n" + chunk(b"IHDR", struct.pack(">IIBBBBB", inner, height, 8, 3, 0, 0, 0))
                       + chunk(b"PLTE", colors) + chunk(b"IDAT", zlib.compress(rows)) + chunk(b"IEND", b""))


    def video(self, address, count, path):
        """One picture each time the program gets to the address, and the sound of the same time."""
        number = struct.unpack_from("<I", self.send(0x12, struct.pack("<HHBBBB", address, address, 1, 1, 4, 0)))[0]
        sound = os.path.join(tempfile.mkdtemp(), "sound.wav")
        movie = None
        for i in range(count + 1):
            self.go()
            while self.answer()[0] != 0x62:     # until the C64 has stopped again
                pass
            if i == 0:
                self.resource("SoundRecordDeviceArg", sound.replace("\\", "/"))
                self.resource("SoundRecordDeviceName", "wav")
                continue
            width, height, lines, colors = self.frame()
            if movie is None:
                rate = "985248/19656" if height == 272 else "1022730/17095"
                silent = path + ".silent.mp4"
                movie = subprocess.Popen(["ffmpeg", "-y", "-loglevel", "error", "-f", "rawvideo", "-pix_fmt", "rgb24", "-s",
                                          f"{width}x{height}", "-r", rate, "-i", "-", "-vf", "scale=iw*3:ih*3:flags=neighbor",
                                          "-pix_fmt", "yuv420p", "-crf", "16", silent], stdin=subprocess.PIPE)
                red, green, blue = (bytes(colors[j::3]).ljust(256, b"\0") for j in range(3))
            picture = b"".join(lines)
            rgb = bytearray(3 * len(picture))
            rgb[0::3], rgb[1::3], rgb[2::3] = picture.translate(red), picture.translate(green), picture.translate(blue)
            movie.stdin.write(rgb)
        self.resource("SoundRecordDeviceName", "\0")     # no name: stop recording
        self.send(0x13, struct.pack("<I", number))
        self.go()
        time.sleep(0.3)                         # VICE closes the sound file in the next frame
        movie.stdin.close()
        movie.wait()
        subprocess.run(["ffmpeg", "-y", "-loglevel", "error", "-i", silent, "-i", sound, "-c:v", "copy", "-b:a", "192k", path], check=True)
        os.remove(silent)
        os.remove(sound)
        os.rmdir(os.path.dirname(sound))


def labels(path):
    """Labels from the file that Kick Assembler writes with -vicesymbols."""
    with open(path) as file:
        return {m[2]: int(m[1], 16) for m in re.finditer(r"al C:([0-9a-f]+) \.(\S+)", file.read())}


def part_of_prg(path, start=None, end=None):
    """The address and the bytes of a PRG, or of the part from "start" to before "end"."""
    with open(path, "rb") as file:
        data = file.read()
    first = struct.unpack("<H", data[:2])[0]
    start = first if start is None else start
    end = first + len(data) - 2 if end is None else end
    if not first <= start < end <= first + len(data) - 2:
        sys.exit(f"${start:04x} to ${end:04x} is not in {path}")
    return start, data[2 + start - first:2 + end - first]


def build(source, kickass):
    result = subprocess.run(["java", "-jar", kickass, "-vicesymbols", source], capture_output=True, text=True)
    if result.returncode:
        print(result.stdout[result.stdout.find("Error"):].strip())
    return result.returncode == 0


def saved(folder):
    """When each file was saved, without those that the assembler writes."""
    made = (".prg", ".vs", ".sym", ".d64")
    return {i.path: i.stat().st_mtime for i in os.scandir(folder) if i.is_file() and not i.name.endswith(made)}


def watch(options):
    base = os.path.splitext(options.what[0])[0]
    folder = os.path.dirname(os.path.abspath(options.what[0]))
    before, running = None, False
    while True:
        now = saved(folder)
        if now != before and build(options.what[0], options.kickass):
            with Vice(options.port) as vice:
                if options.put and running:
                    names = labels(base + ".vs")
                    address, data = part_of_prg(base + ".prg", names[options.put], names[options.put + "_end"])
                    vice.put(address, data)
                    print(f"{len(data)} bytes written to ${address:04x}", flush=True)
                else:
                    vice.start(base + ".prg")
                    running = True
                    print("started", flush=True)
                vice.go()
        before = now
        time.sleep(0.1)


def main():
    parser = argparse.ArgumentParser()
    parser.add_argument("command", choices=["run", "put", "get", "regs", "shot", "joy", "keys", "save", "load", "video", "reset", "quit", "watch"])
    parser.add_argument("what", nargs="*")
    parser.add_argument("--port", type=int, default=6502)
    parser.add_argument("--symbols", help="a .vs file, to use labels as addresses")
    parser.add_argument("--put", metavar="LABEL", help="with watch: change only this part, and do not start again")
    parser.add_argument("--kickass", default=os.environ.get("KICKASS_JAR", "KickAss.jar"))
    options = parser.parse_args()
    if options.command == "watch":
        return watch(options)
    names = labels(options.symbols) if options.symbols else {}

    def address(text):
        return names[text] if text in names else int(text.replace("$", "0x"), 0)
    what = options.what
    with Vice(options.port) as vice:
        if options.command == "run":
            vice.start(what[0])
        elif options.command == "put" and what[0].endswith(".prg"):
            vice.put(*part_of_prg(what[0], *map(address, what[1:3])))
        elif options.command == "put":
            with open(what[0], "rb") as file:
                vice.put(address(what[1]), file.read())
        elif options.command == "get":
            print(vice.get(address(what[0]), int(what[1]) if len(what) > 1 else 1).hex(" "))
        elif options.command == "regs":
            print(" ".join(f"{name}={value:x}" for name, value in vice.registers().items()))
        elif options.command == "shot":
            vice.picture(what[0])
        elif options.command in ("save", "load"):
            vice.state(0x41 if options.command == "save" else 0x42, what[0])
        elif options.command == "video":
            vice.video(address(what[0]), int(what[1]), what[2])
        elif options.command == "joy":
            bits = sum(JOYSTICK[i] for i in what[1].split(",") if i)
            vice.joystick(int(what[0]), bits, int(what[2]) if len(what) > 2 else 0)
        elif options.command == "keys":
            vice.keys(what[0].replace("\\r", "\r"))
        elif options.command == "reset":
            vice.send(0xCC, b"\1")
        if options.command == "quit":
            vice.send(0xBB)
        else:
            vice.go()


if __name__ == "__main__":
    try:
        main()
    except (ConnectionError, TimeoutError) as error:
        sys.exit(f"No answer from VICE. Was it started with -binarymonitor? ({error})")
    except KeyboardInterrupt:
        pass
