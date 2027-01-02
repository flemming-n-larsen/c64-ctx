---
type: reference
domain: toolchains
granularity: recipe
verified: vice
summary: "Control a running VICE from outside: new builds, new graphics, pictures, saved states, video."
keywords: [binary monitor, live reload, hot swap, VICE remote, automation, save state, record video]
---

# Change a program while it runs in VICE
VICE can take commands from another program over the network. Save your source, and the new build starts by itself. Or write only the new character set into memory, and the effect runs on with it. An AI agent can use the same way to look into memory, press the joystick and take pictures, or record a demo as a video.

## facts
- VICE must be started with `-binarymonitor`. It then listens on a port of your own PC, 6502 unless you choose another one.
- Each command stops the C64 for a moment. The command "exit" (`$AA`) lets it go on. It also goes on when the connection is closed.
- To start a program, VICE resets the C64 and puts the new file into memory. That takes less than two seconds.
- Writing to memory resets nothing. Counters, music and the place in the demo stay as they are.
- Only one part of a program should change that way: graphics, a table, or a routine. Its address must stay the same, and it must not run at that moment.

## lookup
### The tool
[vice-remote.py](../examples/toolchains/vice-remote.py) needs Python 3 and nothing else.

| command | does |
|---|---|
| `run game.prg` | starts this program |
| `put font.bin 0x3000` | writes a file to memory |
| `put game.prg` | writes a PRG to its own address |
| `put game.prg 0x3000 0x3800` | the same, from the first address to before the second |
| `get 0xd020`, `get score 4` | reads 1 or 4 bytes. For names, add `--symbols game.vs` |
| `regs` | registers, raster line and cycle |
| `shot picture.png` | a picture, 384 x 272 on PAL and 384 x 247 on NTSC |
| `save here.vsf`, `load here.vsf` | the whole state of the machine: save it, and go on from it later |
| `video irq 500 demo.mp4` | 500 pictures with sound: one each time the program gets to the label `irq`, with `--symbols game.vs`. Needs [ffmpeg](https://ffmpeg.org/) |
| `joy 2 left,fire 10` | the joystick in port 2, for 10 frames |
| `keys "RUN\r"` | types |
| `watch game.asm` | builds and starts again each time a file in the folder is saved |
| `watch game.asm --put font` | builds, and writes only the bytes from the label `font` to `font_end` |
| `reset`, `quit` | switches the C64 off and on, ends VICE |

`watch` needs Kick Assembler: give its place with `--kickass` or in the variable `KICKASS_JAR`.

### A command, byte by byte
All numbers stand with the low byte first.

| byte | to VICE | from VICE |
|---:|---|---|
| 0 | 2 | 2 |
| 1 | 2, the version | 2 |
| 2–5 | length of the data | length of the data |
| 6 | a number of your own, 4 bytes | type of the answer |
| 7 | | error, 0 = none |
| 8–11 | from byte 10: the command, then the data | your number; `$FFFFFFFF` = not an answer, something happened |
| 12 | | the data |

| command | what | data |
|---:|---|---|
| `$01` | read memory | 0, first address, last address, 0 for the C64, bank in 2 bytes |
| `$02` | write memory | the same, then the bytes |
| `$12` | stop at an address | first, last, 1 = stop, 1 = on, 4 = when executed, 1 = only once |
| `$31` | registers | 0 |
| `$41` | save the state | 0 for the ROMs, 0 for the disks, length of the name, name |
| `$42` | take it back | length of the name, name |
| `$52` | change a setting | 0 for a text, length of the name, name, length of the value, value |
| `$72` | type | length, text |
| `$84` | picture | 1, 0 |
| `$A3` | joystick, from VICE 3.11 | port, value in 2 bytes, frames in 2 bytes |
| `$AA` | go on | |
| `$BB` | end VICE | |
| `$CC` | reset | 1 = off and on |
| `$DD` | start a program | 1 = run, 0 in 2 bytes, length of the name, name |

## examples
```
x64sc -binarymonitor -binarymonitoraddress ip4://127.0.0.1:6502 -autostartprgmode 1
python vice-remote.py watch game.asm
```

In the source, two labels mark the part that may change. This is from [remote.asm](../examples/toolchains/remote.asm):

```kickass excerpt
* = $3000
font:
    .fill 8, 0
    .byte %00111100, %01111110, %11100111, %11000011, %11000011, %11100111, %01111110, %00111100
font_end:
```

With `watch remote.asm --put font`, each saved change of the character can be seen at once on the running screen.

To find a fault late in a demo, save the state shortly before it. Each try then starts there, and not at the beginning.

To record a demo, give `video` a label that the program passes once per frame, such as its first raster interrupt:

```
python vice-remote.py --symbols demo.vs video irq 3000 demo.mp4
```

That is one minute on PAL. The video has the exact frame rate of the C64, 50.125 on PAL, and three pixels for each one.

## constraints
- For `video`, start VICE **without** `-warp`: with it the sound file stays empty. The program runs at most at its normal speed meanwhile.
- A frame where the program does not get to the label is missing in the video, and sound and picture drift apart.
- A state from another version of VICE may not load. Keep the source, and use a state only for a short time.
- Give VICE the address `127.0.0.1`. With another one, other computers could control it. There is no password.
- With `--put`, nothing before the part may get longer or shorter. When it does, run `watch` without `--put` again.
- A routine that runs while it is written may crash. Change it at a moment when it does not run, or start again.
- Only one program can be connected at a time. `vice-remote.py` connects for each command and leaves again.

## verification
- Covers: `run`, `put`, `get`, `regs`, `shot`, `save`, `load`, `video` and `joy` as functions, and `watch` with `--put`, on PAL with VICE 3.11 on Windows. The other commands of the tool were each run once. The size of a picture on NTSC was checked once.
- [remote-test.py](../examples/toolchains/remote-test.py) starts a VICE of its own, builds `remote.asm` and runs it. It changes the characters, and checks that the frame counter of the program runs on. It presses fire, and the border must turn red. It saves the state, and after loading it the frame counter has its old value. A video of 100 pictures must have sound of the same length, within 0.15 seconds. Then it changes the source and checks that only 16 bytes are written and the counter does not begin again.
- Writing the changed part came 0.5 to 0.6 seconds after the file was saved. A new program ran 0.5 to 1.8 seconds after the command.
- `scripts/test-vice.ps1` runs the small program alone.
- A copy whose `watch` always starts again fails the test, as it should.

## links
- the monitor by hand, and options of VICE: [vice.md](vice.md)
- programs that test themselves: [self-testing.md](self-testing.md)
- keys and joystick in the program: [../io/joystick.md](../io/joystick.md)

## sources
- measurement: [../examples/toolchains/remote-test.py](../examples/toolchains/remote-test.py) and [../scripts/test-vice.ps1](../scripts/test-vice.ps1), run against the examples of this page.
- manual: [VICE manual](https://vice-emu.sourceforge.io/vice_toc.html), chapter "Binary monitor"
- The code is this repository's own.
