# Explained in toolchains/remote.md: Tests vice-remote.py with remote.asm in a VICE of its own.
# python remote-test.py path/to/x64sc path/to/KickAss.jar
import importlib.util
import os
import shutil
import subprocess
import sys
import tempfile
import time
import zlib

sys.dont_write_bytecode = True
HERE = os.path.dirname(os.path.abspath(__file__))
PORT = 6517
spec = importlib.util.spec_from_file_location("remote", os.path.join(HERE, "vice-remote.py"))
remote = importlib.util.module_from_spec(spec)
spec.loader.exec_module(remote)


def wait(what, seconds=20):
    """Until what() is true. The time it took."""
    start = time.time()
    while time.time() - start < seconds:
        try:
            if what():
                return time.time() - start
        except (ConnectionError, OSError):
            pass
        time.sleep(0.05)
    sys.exit("FAIL: nothing happened in time")


def ask(function):
    with remote.Vice(PORT) as vice:
        result = function(vice)
        vice.go()
        return result


def check(name, good):
    print("PASS" if good else "FAIL", name, flush=True)
    if not good:
        sys.exit(1)


x64sc, kickass = sys.argv[1:3]
folder = tempfile.mkdtemp()
source = os.path.join(folder, "remote.asm")
shutil.copy(os.path.join(HERE, "remote.asm"), source)
vice = subprocess.Popen([x64sc, "-default", "-silent", "-sounddev", "dummy", "-autostartprgmode", "1", "-binarymonitor",
                         "-binarymonitoraddress", f"ip4://127.0.0.1:{PORT}"], cwd=folder,
                        stdout=subprocess.DEVNULL, stderr=subprocess.DEVNULL)
watcher = None
try:
    wait(lambda: ask(lambda v: True))
    check("build", remote.build(source, kickass))
    names = remote.labels(source[:-4] + ".vs")
    started = time.time()
    ask(lambda v: v.start(source[:-4] + ".prg"))
    frames = lambda v: int.from_bytes(v.get(names["frames"], 2), "little")
    wait(lambda: 5 < ask(frames) < 500)
    print(f"     running {time.time() - started:.1f} s after the command")
    one = ask(frames)
    time.sleep(1)
    check("the program runs on after each command", ask(frames) > one + 20)

    remote_registers = ask(lambda v: v.registers())
    check("registers", {"PC", "A", "X", "Y", "SP"} <= set(remote_registers) and 0x801 <= remote_registers["PC"] < 0x3000)

    before = ask(frames)
    ask(lambda v: v.put(names["font"] + 8, b"\xff" * 8))
    time.sleep(0.2)
    now = ask(lambda v: (v.get(names["font"] + 8, 8), frames(v)))
    check("new characters while it runs", now[0] == b"\xff" * 8 and now[1] > before)

    check("border black", ask(lambda v: v.get(0xD020))[0] & 15 == 0)
    ask(lambda v: v.joystick(2, remote.JOYSTICK["fire"], 5))
    time.sleep(0.5)
    check("joystick", ask(lambda v: v.get(0xD020))[0] & 15 == 2)

    picture = os.path.join(folder, "s.png")
    ask(lambda v: v.picture(picture))
    with open(picture, "rb") as file:
        data = file.read()
    check("picture", data[:8] == b"\x89PNG\r\n\x1a\n" and data[16:24] == (384).to_bytes(4, "big") + (272).to_bytes(4, "big"))
    place = data.index(b"IDAT")
    rows = zlib.decompress(data[place + 4:place + 4 + int.from_bytes(data[place - 4:place], "big")])
    corners = {rows[y * 385 + x] for y in (0, 271) for x in (1, 384)}
    check("all four corners of it show the red border", corners == {2})

    state = os.path.join(folder, "s.vsf")
    saved = ask(lambda v: (v.state(0x41, state), v.get(names["frames"], 2)))[1]
    time.sleep(0.5)
    check("the program goes on after the state is saved", ask(lambda v: v.get(names["frames"], 2)) != saved)
    check("and is back where it was", ask(lambda v: (v.state(0x42, state), v.get(names["frames"], 2)))[1] == saved)

    if shutil.which("ffmpeg"):
        movie = os.path.join(folder, "v.mp4")
        before = ask(frames)
        ask(lambda v: v.video(names["passed"], 100, movie))
        check("a video of 100 frames", 100 <= ask(frames) - before < 150)
        shown = subprocess.run(["ffprobe", "-v", "error", "-count_packets", "-show_entries",
                                "stream=codec_type,width,height,nb_read_packets,duration", "-of", "csv=p=0", movie],
                               capture_output=True, text=True).stdout.split()
        check("100 pictures", shown[0].startswith("video,1152,816,") and shown[0].endswith(",100"))
        check("and sound of the same length", shown[1].startswith("audio,") and abs(float(shown[1].split(",")[1]) - 2) < 0.15)

    watcher = subprocess.Popen([sys.executable, os.path.join(HERE, "vice-remote.py"), "watch", source, "--put", "font",
                                "--port", str(PORT), "--kickass", kickass], stdout=subprocess.PIPE, text=True)
    check("watch starts the program", watcher.stdout.readline() == "started\n")
    wait(lambda: 5 < ask(frames) < 500)
    before = ask(frames)
    with open(source) as file:
        text = file.read()
    with open(source, "w") as file:
        file.write(text.replace("%00111100, %01111110", "%10101010, %01010101"))
    changed = time.time()
    check("watch writes the changed part", "16 bytes written to $3000" in watcher.stdout.readline())
    print(f"     {time.time() - changed:.1f} s after the file was saved")
    now = ask(lambda v: (v.get(names["font"] + 8, 2), frames(v)))
    check("and the program runs on", now[0] == b"\xaa\x55" and before < now[1] < before + 1500)
finally:
    if watcher:
        watcher.kill()
    try:
        ask(lambda v: v.send(0xBB))
    except (ConnectionError, OSError, RuntimeError):
        pass
    try:
        vice.wait(5)
    except subprocess.TimeoutExpired:
        vice.kill()
    shutil.rmtree(folder, ignore_errors=True)
print("PASS all")
