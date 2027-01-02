---
type: reference
domain: drive
granularity: recipe
verified: vice
summary: "Load files by track and sector: a table made with the disk, and no look at the directory."
keywords: [load by track and sector, loader without directory, hidden files, disk layout, file table, seek time, trackmo]
---

# Load without the directory
When you make the disk yourself, you know where every file is. The demo lies on track 1, 2, 3 and so on, and the loader gets a track and a sector in place of a name. The directory is then free for [PETSCII art](directory-art.md). This page shows how to make the disk and its table with Kick Assembler, and how many frames it saves with [our loader](irq-loader.md).

## facts
- A loader that gets a name moves the head to track 18, reads the directory, and moves the head back to the file. With a place, the head goes straight from the end of one file to the beginning of the next.
- On tracks 1 and 2 this saves 61 to 72 frames for each file, large or small. Next to the directory it saves 10 to 37.
- Kick Assembler fills the disk from track 1, in the order of the `.disk` list, and jumps over track 18. With `hide` a file is on the disk but not in the directory.
- The directory needs one program, so that `LOAD"*",8,1` can start the demo. All the other lines can be art.
- Kick Assembler does not give the program the places of the files. With `showInfo` it only prints them. But it always fills a disk in the same way, so a function in the source can calculate them from the sizes of the files.
- The table with the places is the last thing in the main program. The program is the first file on the disk, so its own size must be known before the places of the others.

## lookup
### Time to load a file by name and by place
Frames in VICE on PAL, 50 per second, the average of four rounds. The files were loaded in the order A, B, C, D by [../examples/drive/read-directory.asm](../examples/drive/read-directory.asm).

| file | blocks | tracks 1 and 2: by name | by place | tracks 17 and 16: by name | by place |
|---|---:|---:|---:|---:|---:|
| A | 2 | 81 | 19 | 42 | 25 |
| B | 9 | 121 | 60 | 69 | 59 |
| C | 1 | 84 | 12 | 45 | 15 |
| D | 5 | 109 | 37 | 74 | 37 |

C and D stand in the second sector of the directory, so the drive has to read one more sector to find their names. Reading the whole directory, two sectors here, takes 21 frames, once.

### The demo in four parts
Frames from the start of a part until the next one is in memory, for [../effects/multi-part.md](../effects/multi-part.md), which loads by place from tracks 1 and 2:

| this is loaded | blocks | tracks 1 and 2: by name | by place | tracks 17 and 16: by name | by place |
|---|---:|---:|---:|---:|---:|
| part 2 | 7 | 151 | 79 | 99 | 79 |
| part 3 and the picture | 4 + 9 | 298–302 | 196 | 200–250 | 189 |
| part 4 | 2 | 96–105 | 36–80 | 59–100 | 29–80 |
| part 1 | 2 | 146 | 84 | 101 | 81 |

By place, it makes little difference for this demo whether the files are close to track 18.

### What the loader takes
| call | the 16 bytes at X/Y | where the file goes |
|---|---|---|
| `loader.load` | a name, filled up with `$A0` | the address in its first two bytes |
| `loader.load` | 1, track, sector, and 13 bytes that do not matter | the address in its first two bytes |
| `loader.load_to` | a name or a place, as above | `loader.to`, with the first two bytes of the file too |

### How Kick Assembler fills a disk
| | |
|---|---|
| first sector | track 1, sector 0 |
| next sector | the last one + `interleave`. Past the end of the track, subtract the number of its sectors |
| that sector is taken | the next free one after it |
| the track is full | sector 0 of the next track; after 17 comes 19 |
| next file | goes on in the same way from the last sector of the file before |
| on tracks 1 to 17 | 357 sectors, 90,678 bytes |
| on the whole disk | 664 sectors, 168,656 bytes |

### A file in the directory
Each sector has 8 files of 32 bytes. [../io/disk-formats.md](../io/disk-formats.md) has all the bytes. After `load_to` the first two bytes of a sector are gone, so these numbers begin at the type:

| byte | what |
|---:|---|
| 0 | type, bit 7 set: the file was closed |
| 1, 2 | track and sector where it begins |
| 3–18 | name, filled up with `$A0` |

## pictures
![A table with block count, track, sector and frames for five files](../images/direct-load.png)

The five files of the example. The last one is on the second disk.

![A table with the frames for four files, loaded by name and by place, and the time for the directory](../images/read-directory.png)

By name and by place, in frames.

## examples
### The table is made with the disk
The whole program: [../examples/drive/direct-load.asm](../examples/drive/direct-load.asm). It makes two disks. The function that calculates the places is in [../examples/drive/disk-places.asm](../examples/drive/disk-places.asm), to import in your program.

The disk, with one visible program, one line of art and four hidden files:

```kickass excerpt
.disk [filename="direct-load-1.d64", name="ATLAS [1/2]", id="D1", interleave=INTERLEAVE] {
    [name="DEMO", type="prg", segments="Main"],
    [name=@"\$c0\$c0 C64 ATLAS \$c0\$c0", type="del"],
    [name="1", type="prg", hide, segments="File1"],
    [name="2", type="prg", hide, segments="File2"],
    [name="3", type="prg", hide, segments="File3"],
    [name="4", type="prg", hide, segments="File4"]
}
```

The table, at the end of the main program:

```kickass excerpt
places:
    .const MAIN = Blocks($0801, places + 16*FILES)      // the program comes first on disk 1
    .const DISK1 = Places(List().add(MAIN).addAll(SIZES1), INTERLEAVE)
    .const DISK2 = Places(SIZES2, INTERLEAVE)
    .for (var i = 1; i < DISK1.size(); i++) Place(DISK1.get(i))
    .for (var i = 0; i < DISK2.size(); i++) Place(DISK2.get(i))
.macro Place(place) {           // in place of a name
    .byte 1, >place, <place
    .fill 13, 0
}
```

`SIZES1` and `SIZES2` hold the blocks of each file, calculated from labels at its beginning and end. To load file 3, point X/Y to the third line of `places` and call `loader.load`.

### Is it the right disk?
Every disk has a track 1, so a place does not tell which disk is in the drive. The title does, when it has a mark like `[1/2]`. The title is in sector 0 of track 18, which can be loaded like any other place:

```kickass excerpt
which_disk: {
    lda #<TITLE
    sta loader.to
    lda #>TITLE
    sta loader.to+1
    ldx #<title
    ldy #>title
    jsr loader.load_to          // from sector 0 of track 18, and the directory comes after it
```

After that it looks for the `[` in the title, and the next character is the number. The program calls it again and again until the other disk is there. [../effects/two-disks.md](../effects/two-disks.md) shows what the demo can do meanwhile.

### When somebody else made the disk
If you do not know the places, read the directory once, and keep them. The program is [../examples/drive/read-directory.asm](../examples/drive/read-directory.asm). The directory is a chain of sectors like a file, so the loader can load it as one:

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

Its routine `find` then looks for a name, and gives the track in A and the sector in X.

### In the drive
The program of [the loader](../examples/drive/loader.asm) goes past the directory when the first byte is 1:

```kickass excerpt
search:
    cmp #1                      // no name: we get track and sector
    bne by_name
    lda name + 1
    ldx name + 2
    jmp block
```

## constraints
- `Places` MUST get the sizes of all files on the disk, in the order of the `.disk` list, and the same `interleave`. Leave out lines without a file.
- `Places` is made for one `interleave` for the whole disk, and for a `.disk` without `storeFilesInDir` and `dontSplitFilesOverDir`.
- It counts as Kick Assembler 5.25 does. Another version may fill the disk in another way: compare with `showInfo`.
- The source of the files MUST stand before the table, so that their sizes are known there.
- The loader does not check a place. If it points to the wrong sector, the loader loads what is there, to the address in its first two bytes.
- When you copy single files to another disk, they get new places. Copy the whole disk.
- `which_disk` needs 254 bytes of memory, and 254 more for each sector of the directory.
- The name of a file MUST NOT begin with the byte 1.
- `loader.to` is in zero page and is changed by every load. Set it before each call of `load_to`.
- The other limits are those of [the loader](irq-loader.md).

## verification
- Covers: five hidden files on two disks by place, the title of both disks, the directory as a file, `find`, and four files by name and by place, on PAL in VICE with a 1541. Real hardware and NTSC have not been run.
- Every byte of each file is compared after each load. In the second program, a name that is not on the disk must not be found, and each file must load faster by place than by name.
- `Places` was compared with what `showInfo` prints for 32 disks with files of random sizes and distances from 3 to 20. 14 of them were nearly full. All places were the same.
- For the numbers on tracks 17 and 16, and for the demo in four parts, a script moved the files and replaced the names, outside the test. The demo ran eight times for each column, with the disk in different positions.
- `scripts/test-vice.ps1` builds the disks, runs both programs and changes the disk. Measured with VICE 3.11 x64sc and Kick Assembler 5.25.
- A copy whose drive program does not know the 1 fails the test, as it should. So does one whose table is made for another `interleave` than the disk.

## links
- art in the directory: [directory-art.md](directory-art.md)
- the loader: [irq-loader.md](irq-loader.md)
- tracks, sectors and directory: [../io/disk-formats.md](../io/disk-formats.md)
- a demo that loads its parts: [../effects/multi-part.md](../effects/multi-part.md)

## sources
- measurement: [../scripts/test-vice.ps1](../scripts/test-vice.ps1), run against the examples of this page.
- `.disk`, `hide` and `showInfo`: Kick Assembler manual, chapter 11, in `KickAssembler.pdf`
- The code is this repository's own.
