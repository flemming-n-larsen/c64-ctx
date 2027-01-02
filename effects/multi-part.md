---
type: reference
domain: effects
granularity: recipe
verified: vice
summary: "A demo in four parts on one disk: each part is loaded while the one before it runs."
keywords: [trackmo, multi-part demo, demo parts, load between parts, memory plan, disk image, d64, demo disk]
---

# A demo in several parts from one disk
Large letters, a plasma, a picture and a last page of text follow each other, and the music never stops. Each part comes from disk while the one before it is on the screen, so nobody sees the loading. The source makes the whole disk, ready to start. Use it as the frame for a demo that is larger than the memory. For a demo that fits in memory, [demo.md](demo.md) is simpler.

## facts
- A small base stays in memory: loader, unpacker, music, interrupt, fade and script. Everything else comes and goes.
- The picture is packed and is [unpacked while it loads](../drive/load-unpack.md). It never needs room for the packed file, and is ready 37 frames sooner than with unpacking afterwards.
- There are two places for the code of the parts, `$2000` and `$3000`. One part runs in the first place while the next one is loaded into the second. Then they change roles.
- Every part begins with the same three jumps: set up, once per frame, and leave. The base needs to know nothing else about a part.
- The script shows a part for a fixed time, but waits longer if the next one is not in memory yet. A slow disk makes a part longer, and the change stays clean.
- Between two parts the screen is black for 1 or 2 frames. That is the time to clear the screen and set up the next part. The fades before and after take 16 frames each.
- With an even number of parts, the last one and the first one are in different places, so the demo can begin again.

## lookup
### Time until the next part is in memory
Frames after the start of a part, in eight runs that began with the disk in different positions. 50 frames are one second.

| while this part runs | its cycles per frame | this is loaded | disk blocks | files on tracks 1 and 2 | on tracks 17 and 16 |
|---|---:|---|---:|---:|---:|
| 1, letters | 7,900 | part 2 | 7 | 151 | 99 |
| 2, plasma | 10,500 | part 3 and the packed picture | 4 + 9 | 298–302 | 200–250 |
| 3, picture | 2,700 | part 4 | 2 | 96–105 | 59–100 |
| 4, text | 7,100 | part 1 | 2 | 146 | 101 |

- The directory is on track 18, and the loader reads it for each file. Files close to it are found sooner. Kick Assembler fills the disk from track 1. With track and sector in place of the names, this way is saved: [../drive/direct-load.md](../drive/direct-load.md) has the numbers for this demo.
- A small file is not much faster than a large one when the drive has had a pause: the two blocks of part 4 need about as long as the nine blocks of the picture that follow directly after part 3.

### Is it worth packing the parts too?
The parts are not packed here, so that one call of Kick Assembler makes the disk. In a copy they were packed with ZX0 first:

| part | bytes | packed | blocks | packed | ready after, files on tracks 1 and 2 |
|---|---:|---:|---:|---:|---|
| 1 | 317 | 207 | 2 | 1 | 141 frames instead of 146 |
| 2 | 1,536 | 346 | 7 | 2 | 98 instead of 151 |
| 3, with the picture | 1,009 | 733 | 4 | 3 | 339 instead of 298–302 |
| 4 | 421 | 330 | 2 | 2 | 96 instead of 96–105 |

Only part 2, with its tables, gets much smaller, and only there it pays. For a small file the time goes to finding it, and a change in the files also changes where the disk is when the next one is asked for.

### The same demo, loaded in a black pause
| before | black screen |
|---|---:|
| part 2 | 3.7 s |
| part 3, with the picture | 7.1 s |
| part 4 | 2.6 s |

### Memory
| address | what |
|---|---|
| `$0200`–`$02FD` | one block of a packed file |
| `$0400` | screen of parts 1, 2 and 4 |
| `$0801`–`$12C0` | the base |
| `$2000`–`$2FFF` | parts 1 and 3 |
| `$3000`–`$3FFF` | parts 2 and 4 |
| `$5000`–`$7FFF` | the picture of part 3, its colors and its sprite; empty or being filled in all other parts |

### What a part may do
| | |
|---|---|
| its own time | from line 251, after the music |
| colors | only from the table `shown`, so the fade works by itself |
| at the start | the screen is empty and black, text mode, VIC bank 0, no sprites |
| at the end | `LEAVE` comes back when everything is black |

## pictures
| part 1 | part 2 |
|---|---|
| ![The word ATLAS in very large letters with rainbow colors](../images/multi-part-1.png) | ![Plasma in large blocks](../images/multi-part-2.png) |

| part 3 | part 4 |
|---|---|
| ![Eight balls over a sunset with a palm tree](../images/multi-part-3.png) | ![Five lines of text in rainbow colors, with stars behind them](../images/multi-part-4.png) |

## examples
The whole program: [../examples/effects/multi-part.asm](../examples/effects/multi-part.asm). It makes the disk `multi-part.d64`:

```
java -jar KickAss.jar examples/effects/multi-part.asm
x64sc examples/effects/multi-part.d64
```

The script:

```kickass excerpt
start:
    jsr loader.install
    jsr setup
    Load(name1)                 // the only time that the screen is black while the disk turns
again:
    Start($2000)
    Load(name2)
    Until(300)                  // part 1 is shown for 300 frames, or longer if the disk needs it
    jsr $2000 + LEAVE
    Start($3000)
    Load(name3)
    LoadPacked(name_picture, COLORS)
    Until(450)
    jsr $3000 + LEAVE
```

Starting a part, and waiting for its end:

```kickass excerpt
.macro Start(part) {
    lda #0                      // no part: only the music goes on
    sta running
    jsr normal_screen
    jsr part + INIT
    lda #>part                  // all parts start at a page
    sta part_call+1
// ...
    inc running
    jsr fade_in
}
.macro Until(frames) {          // wait until the part has run so long
    jsr test_ready
!:  lda since
    cmp #<frames
    lda since+1
    sbc #>frames
    bcc !-
}
```

The disk. Each part is a segment with its own address, and becomes a file:

```kickass excerpt
.segmentdef Base  [start=$0801] // always in memory: loader, unpacker, music, fade and script
.segmentdef Part1 [start=$2000] // two places for the code of the parts, used in turn:
.segmentdef Part2 [start=$3000] // one part runs while the next one is loaded into the other place
// ...
.disk [filename="multi-part.d64", name="C64 ATLAS", id="01", interleave=DISTANCE] {
    [name="DEMO", type="prg", segments="Base"],
    [name="PART 1", type="prg", segments="Part1"],
```

To add a part, give it a segment, a name, a line in `.disk`, and the lines in the script.

## constraints
- A part MUST NOT touch the place where the next one is being loaded, also not for tables or sprites.
- All work in the interrupt MUST end before line 251 of the next frame. Otherwise a frame of music is lost.
- The sectors of the files MUST be far enough apart for the part that takes most time. 18 is right for about 10,500 cycles: see the table in [../drive/load-picture.md](../drive/load-picture.md).
- Interrupts MUST NOT write to `$DD00`. Parts change the VIC bank with `$DD02`.
- The disk MUST stay in the drive. To use more than one disk, see [two-disks.md](two-disks.md).
- When a file cannot be read, the script stops there, and the part on the screen goes on.
- PAL only: the frame counter and the notes are made for it.

## verification
- Covers: one whole round of the demo and the start of the next one, from its own disk, on PAL in VICE with a 1541. Real hardware and NTSC have not been run.
- The program compares the number of calls to the music with the number of frames that a CIA timer has counted. It also checks that the next part was in memory before each part had been shown for its time.
- Eight runs began with the disk in different positions, and all passed. The program counted the frames, and the cycle counter of VICE gave the seconds of the pause. For the last column of the table, the same files were put on tracks 17 and 16 by a script.
- The packed parts were measured with a copy, in six runs. Both ways passed the test of the program.
- The pause was measured with a copy that loads after `LEAVE`.
- The pictures are not compared, because they change all the time.
- `scripts/test-vice.ps1` builds the disk, starts it with `LOAD"*",8,1`, and runs it. It only reaches `passed:` when no frame was lost and every part was ready in time. Measured with VICE 3.11 x64sc and Kick Assembler 5.25.
- Two broken copies fail, as they should: one where a part takes longer than a frame, and one that gives part 2 only 250 frames.

## links
- begin on the BASIC screen: [basic-start.md](basic-start.md)
- the same demo on two disks: [two-disks.md](two-disks.md)
- the loader: [../drive/irq-loader.md](../drive/irq-loader.md)
- fades: [../colors/luma-clusters.md](../colors/luma-clusters.md)
- unpack while it loads: [../drive/load-unpack.md](../drive/load-unpack.md)
- segments in Kick Assembler: [../asm/kickassembler.md](../asm/kickassembler.md)

## sources
- measurement: [../scripts/test-vice.ps1](../scripts/test-vice.ps1) run against the example of this page.
- picture, loader and unpacker: [../drive/load-picture.md](../drive/load-picture.md)
- The code is this repository's own.
