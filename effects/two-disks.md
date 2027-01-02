---
type: reference
domain: effects
granularity: recipe
verified: vice
summary: "A demo on two disks that asks for the other one, and notices by itself when it is in the drive."
keywords: [two disks, disk change, disk swap, disk side, disk ID, trackmo, multi-part demo]
---

# A demo on two disks
When a demo does not fit on one disk, somebody has to change it. This one shows a page that asks for the other disk while the music goes on. Nobody has to press a key: the demo goes on when the right disk is in the drive. It is [the demo in four parts](multi-part.md) with two parts on each disk.

## facts
- Here the files are loaded by name, and so the demo knows which disk is in the drive by the names of the files. It tries to load a part that is only on the other disk. If the file is not found or the disk cannot be read, it waits half a second and tries again.
- Loading runs in the main program and everything on the screen in the interrupt, so the failed tries cannot be seen or heard.
- No disk, the old disk and a wrong disk all give the same answer: not yet. The demo needs no list of errors.
- Files that are loaded by track and sector have no name to look for. Then the title of the disk tells which one it is: [../drive/direct-load.md](../drive/direct-load.md).
- Every disk has an ID of two characters, and the drive remembers the one it saw last. On a disk with another ID, each read ends with error 11. A search, job `$B0`, makes the drive take over the new ID. [Our loader](../drive/irq-loader.md) does this by itself.
- The page that asks is loaded before it is needed, and stays in memory for the way back to disk 1.

## lookup
Frames in VICE, 50 per second:

| | frames |
|---|---:|
| from one try to the next, with a wrong disk or the old one | 30 |
| the same without a disk | 34 |
| from the new disk in the drive until its first file is found | at the fourth try, about 2 seconds |

| on disk 1 | on disk 2 |
|---|---|
| the base, parts 1 and 2, and the page that asks | part 3 with its picture, and part 4 |

| address | what |
|---|---|
| `$4000`–`$4130` | the page that asks |
| all others | as in [multi-part.md](multi-part.md) |

## pictures
![A large floppy disk over the words PLEASE PUT IN DISK 2, in rainbow colors](../images/two-disks.png)

## examples
The whole program: [../examples/effects/two-disks.asm](../examples/effects/two-disks.asm). It imports the parts from [../examples/effects/multi-part.asm](../examples/effects/multi-part.asm) and makes both disks:

```
java -jar KickAss.jar examples/effects/two-disks.asm
x64sc examples/effects/two-disks-1.d64
```

When it asks, attach `two-disks-2.d64` to drive 8 in VICE.

Asking, in the script:

```kickass excerpt
    Ask("2", name3)             // part 3 is only on disk 2
    LoadPacked(name_picture, COLORS)
    jsr $4000 + LEAVE
```

```kickass excerpt
// Ask for a disk, and try to load a file that is only there, until it works
.macro Ask(number, name) {
    lda #number.charAt(0)
    sta ask.number
    Start($4000)
    lda #0
    sta tries
try:
    jsr test_insert
    ldx #<name
    ldy #>name
    jsr loader.load
    bcc found
    lda #25                     // not found, or no disk: again in half a second
    jsr wait
    jmp try
found:
}
```

Both disks, each with its own ID:

```kickass excerpt
.disk [filename="two-disks-1.d64", name="C64 ATLAS 1", id="A1", interleave=DISTANCE] {
    [name="DEMO", type="prg", segments="Base"],
    [name="PART 1", type="prg", segments="Part1"],
    [name="PART 2", type="prg", segments="Part2"],
    [name="ASK", type="prg", segments="Ask"]
}
.disk [filename="two-disks-2.d64", name="C64 ATLAS 2", id="A2", interleave=DISTANCE] {
    [name="PART 3", type="prg", segments="Part3"],
    [name="PICTURE", type="prg", segments="Picture"],
    [name="PART 4", type="prg", segments="Part4"]
}
```

How the loader takes over the ID in the drive stands in [../drive/irq-loader.md](../drive/irq-loader.md).

## constraints
- The file that is asked for MUST NOT be on the other disk.
- A file that was only half loaded when the disk was taken out is loaded again from the beginning. Do not use its memory until `load` has ended without an error.
- Everything that is needed while the demo asks MUST be in memory: the page itself, the music and the next name.
- The drive works the whole time while the demo asks. To let it rest, wait longer between two tries.
- The two sides of one disk work the same way, as two disks with one image each.
- PAL only, like the demo it is made from.

## verification
- Covers: one change to disk 2 and one back to disk 1, with the music running all the time, on PAL in VICE with a 1541. Real hardware and NTSC have not been run.
- The test script puts the other disk in the drive at the fourth try. The program then compares the number of calls to the music with the frames that a CIA timer has counted.
- Three more runs were made once: with an empty drive for five tries, with a wrong disk for six tries, and with no change for more than 25 tries. The demo went on in the first two, and was still asking in the third.
- `scripts/test-vice.ps1` builds both disks and runs the demo. Measured with VICE 3.11 x64sc and Kick Assembler 5.25.
- A copy whose loader does not take over the new ID never finds disk 2, and fails the test, as it should.

## links
- the same demo from one disk: [multi-part.md](multi-part.md)
- the loader: [../drive/irq-loader.md](../drive/irq-loader.md)
- a drawing and the number of the disk in the directory: [../drive/directory-art.md](../drive/directory-art.md)
- programs in the drive: [../drive/own-code.md](../drive/own-code.md)

## sources
- measurement: [../scripts/test-vice.ps1](../scripts/test-vice.ps1), run against the example of this page.
- The code is this repository's own.
