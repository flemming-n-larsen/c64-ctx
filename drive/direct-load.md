---
type: reference
domain: drive
granularity: recipe
verified: vice
summary: "Load files by track and sector: the directory is read once, and each file comes sooner."
keywords: [load by track and sector, directory, loader without directory, seek time, trackmo, file table]
---

# Load without the directory
A loader that gets a name has to look it up on track 18 before every file. If it gets the track and sector where the file begins, it can go there at once. This page shows how to do that with [our loader](irq-loader.md), and how many frames it saves.

## facts
- A loader that gets a name moves the head to track 18, reads the directory, and moves the head back to the file. With a place, the head goes straight from the end of one file to the beginning of the next.
- On tracks 1 and 2 this saves 61 to 72 frames for each file, large or small. Next to the directory it saves 10 to 37.
- The program reads the directory itself, once for each disk, and finds the places there. Then nobody has to write track numbers into the source, and they are still right when the files change.
- The directory is a chain of sectors like a file. It begins on track 18, sector 1, so the loader can load it as one.

## lookup
### Time to load a file by name and by place
Frames in VICE on PAL, 50 per second, the average of four rounds. The files were loaded in the order A, B, C, D.

| file | blocks | tracks 1 and 2: by name | by place | tracks 17 and 16: by name | by place |
|---|---:|---:|---:|---:|---:|
| A | 2 | 81 | 19 | 42 | 25 |
| B | 9 | 121 | 60 | 69 | 59 |
| C | 1 | 84 | 12 | 45 | 15 |
| D | 5 | 109 | 37 | 74 | 37 |

C and D stand in the second sector of the directory, so the drive has to read one more sector to find their names. Reading the whole directory, two sectors here, takes 21 frames, once.

### The demo in four parts
Frames from the start of a part until the next one is in memory, for [../effects/multi-part.md](../effects/multi-part.md):

| this is loaded | blocks | tracks 1 and 2: by name | by place | tracks 17 and 16: by name | by place |
|---|---:|---:|---:|---:|---:|
| part 2 | 7 | 151 | 79 | 99 | 79 |
| part 3 and the picture | 4 + 9 | 335–339 | 234 | 237–287 | 226–227 |
| part 4 | 2 | 145–146 | 36–84 | 60–103 | 83–84 |
| part 1 | 2 | 98–146 | 84 | 101 | 81 |

By place, it makes little difference for this demo whether the files are close to track 18.

### What the loader takes
| call | the 16 bytes at X/Y | where the file goes |
|---|---|---|
| `loader.load` | a name, filled up with `$A0` | the address in its first two bytes |
| `loader.load` | 1, track, sector, and 13 bytes that do not matter | the address in its first two bytes |
| `loader.load_to` | a name or a place, as above | `loader.to`, with the first two bytes of the file too |

### A file in the directory
Each sector has 8 files of 32 bytes. [../io/disk-formats.md](../io/disk-formats.md) has all the bytes. After `load_to` the first two bytes of a sector are gone, so these numbers begin at the type:

| byte | what |
|---:|---|
| 0 | type, bit 7 set: the file was closed |
| 1, 2 | track and sector where it begins |
| 3–18 | name, filled up with `$A0` |

## pictures
![A table with the frames for four files, loaded by name and by place, and the time for the directory](../images/direct-load.png)

## examples
The whole program: [../examples/drive/direct-load.asm](../examples/drive/direct-load.asm). It makes its own disk, `direct-load.d64`, and shows the table in the picture.

Loading the directory as a file:

```kickass excerpt
read_directory: {               // the directory itself is loaded as a file that begins on track 18, sector 1
    lda #<DIRECTORY
    sta loader.to
    lda #>DIRECTORY
    sta loader.to+1
    ldx #<directory
    ldy #>directory
    jmp loader.load_to
directory: .byte 1, 18, 1
           .fill 13, 0
}
```

`find` looks for a name there. It gives the track in A and the sector in X, and the program keeps them:

```kickass excerpt
    jsr find
    bcc !+
    jmp wrong
!:  ldy at
    sta places + 1,y
    txa
    sta places + 2,y
    lda #1
    sta places,y
```

After that, `places` is used like a name, with `jsr loader.load`.

In the drive, the program of [the loader](../examples/drive/loader.asm) goes past the directory when the first byte is 1:

```kickass excerpt
search:
    cmp #1                      // no name: we get track and sector
    bne by_name
    lda name + 1
    ldx name + 2
    jmp block
```

## constraints
- The places are only right for the disk they were read from. After a [disk change](../effects/two-disks.md), or when a file has been saved again, read the directory again.
- The loader does not check a place. If it points to the wrong sector, the loader loads what is there, to the address in its first two bytes.
- To see whether the right disk is in the drive, load by name. A place exists on every disk.
- The directory needs up to 254 bytes of memory for each 8 files, and only until the places are found.
- The name of a file MUST NOT begin with the byte 1.
- `loader.to` is in zero page and is changed by every load. Set it before each call of `load_to`.
- The other limits are those of [the loader](irq-loader.md).

## verification
- Covers: the directory as a file, `find`, and four files by name and by place, in four rounds on PAL in VICE with a 1541. Real hardware and NTSC have not been run.
- Every byte of each file is compared after each load. A name that is not on the disk must not be found. Each file must load faster by place than by name.
- For the numbers on tracks 17 and 16, and for the demo in four parts, a script moved the files and replaced the names, outside the test. The demo ran eight times for each column, with the disk in different positions.
- The directory has two sectors, with two of the files in each.
- `scripts/test-vice.ps1` builds the disk and runs the program. Measured with VICE 3.11 x64sc and Kick Assembler 5.25.
- A copy whose drive program does not know the 1 fails the test, as it should.

## links
- the loader: [irq-loader.md](irq-loader.md)
- tracks, sectors and directory: [../io/disk-formats.md](../io/disk-formats.md)
- a demo that loads its parts: [../effects/multi-part.md](../effects/multi-part.md)

## sources
- measurement: [../scripts/test-vice.ps1](../scripts/test-vice.ps1), run against the example of this page.
- The code is this repository's own.
