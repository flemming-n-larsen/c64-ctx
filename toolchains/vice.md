---
type: reference
domain: toolchains
granularity: recipe
verified: vice
summary: "Build with Kick Assembler, run in VICE, and find errors with the monitor; tested commands."
keywords: [VICE, x64sc, build and run, monitor, breakpoint, trace, stopwatch, screenshot]
---

# Build a program and run it in VICE
How to build with Kick Assembler, run the program in the emulator VICE, and find errors with its monitor. You can also time a piece of code without changing it.

## facts
- Build and run: `java -jar KickAss.jar -vicesymbols game.asm`, then `x64sc -moncommands game.vs game.prg`.
- `x64sc` is the C64 in VICE that is exact to the cycle. Give it a program file, and the program starts by itself.
- The monitor stops the machine and shows memory, registers and the place of the raster beam.
- With `-vicesymbols` the monitor knows your labels: write `.loop` for the label `loop`.
- `.break` in the source becomes a breakpoint in the monitor: the program stops there. `.break "if x == $10"` becomes one with a condition.

## lookup
### Options of `x64sc`
| option | does |
|---|---|
| `-pal`, `-ntsc` | the video standard |
| `-model c64c` | another C64. Also `c64`, `c64old`, `ntsc`, `drean`, `ultimax` |
| `-sidmodel 8580` | the newer SID. `6581` is the old one |
| `-default` | starts like a new installation, without your own settings |
| `-8 game.d64` | a disk in drive 8 |
| `-drive8truedrive` | the drive works as a real one. Fast loaders need it |
| `-autostartprgmode 1` | puts the program straight into memory: quick, and no disk is changed |
| `-warp` | as fast as the PC can |
| `-limitcycles 5000000` | ends after so many cycles, with exit code 1 |
| `-debugcart` | a write to `$D7FF` ends VICE with that exit code: see [self-testing.md](self-testing.md) |
| `-exitscreenshot s.png` | the last picture, when it ends |
| `-keybuf x`, `-keybuf-after-load` | types after the program has loaded |
| `-moncommands f.txt` | runs commands of the monitor at the start |
| `-monlog`, `-monlogname log.txt` | writes what the monitor says to a file |
| `-jamaction 5` | ends when the CPU hangs |
| `-cart8`, `-cart16`, `-cartcrt` | starts a cartridge |

### Commands of the monitor
| command | does |
|---|---|
| `ll "game.vs"` | loads the labels |
| `bk .loop` | stops at `loop` |
| `bk .loop if X == $05` | stops only when X is 5 |
| `watch store $0400` | stops when something writes to `$0400`. `load` is for reads |
| `trace exec .loop` | does not stop, but writes a line each time |
| `command 1 "sw"` | does this each time number 1 is reached |
| `del 1`, `dis 1`, `en 1` | removes it, switches it off or on |
| `r` | registers, raster line and cycle |
| `m $0400 $0427` | memory |
| `> $0400 01 02` | writes to memory |
| `d .start` | the instructions there |
| `io $d000` | the VIC-II in plain words. Also `$d400`, `$dc00`, `$dd00` |
| `z`, `n` | one instruction. `n` runs a whole subroutine |
| `sw reset`, `sw` | the stopwatch: sets it to 0, shows the cycles since |
| `chis` | the last instructions that were run |
| `scrsh "s.png" 2` | a picture of the screen |
| `g`, `x` | goes on |

### Time a piece of code without changing it
Put this in a file for `-moncommands`. Each round then writes the number of cycles to the log.

```
ll "game.vs"
trace exec .begin
command 1 "sw reset"
trace exec .end
command 2 "sw"
g
```

One line of `trace` looks like this: raster line 255 and cycle 7, the instruction, the registers, and the cycles since the start.

```
#1 (Trace  exec 081b)  255/$0ff,   7/$07
.C:081b  A2 32       LDX #$32       - A:FF X:00 Y:00 SP:f6 ..-..IZC    3082408
```

## examples
The routines stand first. Everything after `// ---- test ----` is only the test.

```kickass
BasicUpstart2(start)
//! run: cycles=6000000

start:
    TestInit()
    jsr test_line               // below the picture: no bad lines

begin:                          // measured by hand in the monitor: 251 cycles
    ldx #50
!:  dex
    bne !-
end:

    Timed(routine)              // the same loop, measured by the program
    Cycles(251, 251)
    jsr test_frame
passed:                         //! pal: line=100 hits>=100
    jmp *-3

routine: {
    ldx #50
!:  dex
    bne !-
    rts
}

#import "measure.asm"
```

## constraints
- When the monitor stops, it waits for you. In a script, use `trace` and not `bk`, or VICE never ends.
- A test in a script needs about 3,000,000 cycles before the program starts.
- `-monlogname` adds to a log that is already there. Use a new name for each run, or you read old lines.
- On Windows, `x64sc` shows messages only when its output goes to a file.
- `-autostartprgmode 1` starts with no disk. A program that loads more files needs them on a disk: see `.disk` in [../asm/kickassembler.md](../asm/kickassembler.md).
- Also try a program that works in VICE on a real C64, or on one with the original chips rebuilt.

## verification
- Covers: the number of cycles in the example, measured in two ways.
- The loop from `begin` to `end` was timed with the stopwatch as shown, and gave 251 each time. The program measures the same with its own code.
- These were tried once with VICE 3.11 on Windows: `ll`, `bk` with and without a condition, `watch`, `trace`, `command`, `sw`, `chis`, `del`, `dis`, `en`, `m`, `>`, `scrsh`, `d`, `io`, `r`, `g`, `.break`, `-keybuf`, `-limitcycles` and `-exitscreenshot`.
- The other commands are in the list that `help` gives, and the other options in `x64sc -help`.
- `scripts/test-vice.ps1` runs the program. It only reaches `passed:` when every result, cycle number and size is right. Measured with VICE 3.11 x64sc and Kick Assembler 5.25.
- A copy that expects 250 cycles fails the test, as it should.

## links
- control VICE from a script, save its state, record a video: [remote.md](remote.md)
- what the directives make: [../asm/kickassembler.md](../asm/kickassembler.md)
- colors in screenshots: [../colors/palettes.md](../colors/palettes.md)
- timing of interrupts: [../irq/stable-timing.md](../irq/stable-timing.md)

## sources
- measurement: [../scripts/test-vice.ps1](../scripts/test-vice.ps1) and [../scripts/lib/measure.asm](../scripts/lib/measure.asm), run against the example on this page.
- manual: [VICE manual](https://vice-emu.sourceforge.io/vice_toc.html)
- The code is this repository's own.
