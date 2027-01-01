---
type: reference
domain: io
granularity: recipe
verified: vice
summary: "How a 1541 disk is laid out: tracks, free sectors, directory, files; read any sector."
keywords: [D64, disk layout, directory, BAM, track and sector, read sector, D71, D81]
---

## facts
- A disk has 35 tracks with 17 to 21 sectors of 256 bytes. The outer tracks are longer and hold more.
- Track 18 holds the list of free sectors and the directory. The files begin next to it, on track 17.
- A file is a chain. The first two bytes of a sector say where the next one is, and 254 bytes are left for data.
- The drive puts the sectors of a file 10 apart on a track, so that the slow bus has time in between.
- A `.d64` file holds these sectors one after the other: track 1 sector 0, track 1 sector 1, and so on.

## lookup
| tracks | sectors | numbers |
|---|---:|---|
| 1–17 | 21 | 0–20 |
| 18–24 | 19 | 0–18 |
| 25–30 | 18 | 0–17 |
| 31–35 | 17 | 0–16 |

683 sectors together, and 664 of them for files: 168,656 bytes.

### Track 18, sector 0
| offset | holds |
|---:|---|
| `$00` | `$12 $01`: the directory begins at track 18, sector 1 |
| `$02` | `$41`: format of the 1541 |
| `$04` + 4 × (track − 1) | number of free sectors, then three bytes with a bit for each: 1 = free |
| `$90` | name of the disk, 16 characters |
| `$A2` | ID, 2 characters |

### Directory entry: 32 bytes, 8 in a sector
| offset | holds |
|---:|---|
| `$00` | next directory sector, only in the first entry. `$00 $FF` = the last one |
| `$02` | type: `$81` SEQ, `$82` PRG, `$83` USR, `$84` REL. `$00` = no file |
| `$03` | track and sector where the file begins |
| `$05` | name, 16 characters, filled up with `$A0` |
| `$15` | REL only: track and sector of the list of its sectors |
| `$17` | REL only: length of a record |
| `$1E` | length in sectors, low and high |

### Sector of a file
| offset | holds |
|---:|---|
| `$00` | track and sector of the next one |
| `$00` in the last one | `$00`, then the offset of the last byte |
| `$02` | data. A program begins with its address |

### Image files
| | drive | tracks | sectors | bytes |
|---|---|---:|---:|---:|
| `.d64` | 1541 | 35 | 683 | 174,848 |
| `.d71` | 1571 | 2 × 35 | 1366 | 349,696 |
| `.d81` | 1581 | 80 | 3200 | 819,200 |

Some `.d64` files are longer. A program that reads images should accept these sizes too:

| bytes | what |
|---:|---|
| 175,531 | 35 tracks, and then one byte for each sector: `$01` = no error |
| 196,608 | 40 tracks, 17 sectors on each of the last five |
| 197,376 | 40 tracks and the bytes for errors |

### 1571 and 1581
| | 1571, `.d71` | 1581, `.d81` |
|---|---|---|
| sectors on a track | as the 1541. Tracks 36–70 are the other side, in the same way | 40 |
| directory | track 18, sector 1 | track 40, sector 3 |
| name of the disk | track 18, sector 0, `$90` | track 40, sector 0, `$04` |
| free sectors | side 1 as the 1541 | track 40, sector 1 for tracks 1–40, sector 2 for 41–80 |
| | side 2: the numbers in track 18, sector 0 from `$DD`; the bits in track 53, sector 0, three bytes for each track | from `$10`: 6 bytes for each track, the number and 40 bits |
| mark | `$80` at `$03` of track 18, sector 0: two sides | `$44` at `$02` of track 40, sector 0 |

## examples
The whole program: [../examples/io/disk-formats.asm](../examples/io/disk-formats.asm)

The most important lines:

```kickass excerpt
.const SETLFS = $ffba
.const SETNAM = $ffbd
.const OPEN   = $ffc0
.const CLOSE  = $ffc3
.const CHKIN  = $ffc6
.const CHKOUT = $ffc9
.const CLRCHN = $ffcc
.const CHRIN  = $ffcf
.const CHROUT = $ffd2
.const SAVE   = $ffd8
// ...
// Once before: open the command channel, and a buffer in the drive
opendrive: {
    lda #0
    jsr SETNAM
    lda #15
    ldx #8
    ldy #15
    jsr SETLFS
    jsr OPEN
    lda #1                      // the name "#" means: a buffer, not a file
    ldx #<hash
    ldy #>hash
    jsr SETNAM
    lda #2
    ldx #8
    ldy #2
    jsr SETLFS
    jmp OPEN
}

// Read the sector at track X, sector A into sector (256 bytes)
readsector: {
    stx track
    jsr figures
    sta command + 11
    stx command + 10
    lda track: #0
    jsr figures
    sta command + 8
    stx command + 7
    ldx #15
    jsr CHKOUT
    ldx #0
!:  lda command,x
    jsr CHROUT
    inx
    cpx #command_end - command
    bne !-
    jsr CLRCHN                  // the drive reads the sector into its buffer
    ldx #2
    jsr CHKIN
    ldx #0
!:  jsr CHRIN                   // X is kept
    sta sector,x
    inx
    bne !-
    jmp CLRCHN
// A = number from 0 to 99. Out: X and A = two figures in PETSCII
figures:
    ldx #'0'
!:  cmp #10
    bcc !+
    sbc #10
    inx
    bne !-
!:  ora #'0'
    rts
}
.encoding "petscii_upper"
hash:    .text "#"
command: .text "U1 2 0 00 00"   // channel 2, drive 0, track, sector
command_end:
```

## constraints
- `U1` takes the numbers of channel, drive, track and sector as text.
- One buffer MUST be open before `U1`, and both files MUST be closed afterwards.
- A program that writes sectors itself can destroy the disk. Only reading is shown here.
- The directory has room for 144 files.
- The layout of free sectors and directory is that of the 1541. The 1571 has a second list for side 2, and the directory of the 1581 is on track 40.

## verification
- Covers: the tables for the 1541, in VICE with its true drive. Real hardware has not been run.
- A new disk in a 1541 gets a file of 302 bytes. The program reads the sectors itself and compares: the free sectors of all 35 tracks, name and ID, the directory entry, and the two sectors of the file.
- The sizes of the three images, and the types `$81` to `$83`, were read from images made with c1541 of VICE 3.11.
- The layout of the 1571 and 1581 was read from images that c1541 made, with a file on them. The longer `.d64` files were made by hand, and c1541 reads them. The places for REL were read after a 1541 in VICE had made such a file.
- `scripts/test-vice.ps1` runs the program. It only reaches `passed:` when every result is right. Measured with VICE 3.11 x64sc and Kick Assembler 5.25.
- The test was seen to fail on a copy with 18 sectors in the inner tracks.

## links
- files with the KERNAL: [../kernal/file-io.md](../kernal/file-io.md)
- commands to the drive: [../kernal/serial-bus.md](../kernal/serial-bus.md)
- how slow it is: [../tasks/load-save-file.md](../tasks/load-save-file.md)

## sources
- measurement: [../scripts/test-vice.ps1](../scripts/test-vice.ps1) run against the example of this page.
- The code is this repository's own.
