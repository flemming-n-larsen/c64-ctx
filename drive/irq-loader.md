---
type: reference
domain: drive
granularity: recipe
verified: vice
summary: "A small loader of your own: files by name from a 1541 while an effect and music run."
keywords: [IRQ loader, trackmo, fast loader, interleave, load with music, disk loader, 1541]
---

# A loader that runs beside your demo
This loader fetches files by name while a raster interrupt shows an effect and plays music. It loads four to five times as fast as the KERNAL. You can use it as it is, or read it to see how the finished loaders work.

## facts
- The main program calls `load`. Everything you can see and hear runs in interrupts, which may come at any time.
- A program stays in the drive. It waits for a name, finds the file in the directory, reads one sector after the other and sends each with the routine in [fast-transfer.md](fast-transfer.md).
- The name goes to the drive one bit at a time. When ATN changes, a chip in the drive pulls DATA down until the program there has answered. So neither side has to count cycles.
- While the drive reads a sector, it holds CLOCK down. The C64 waits for it in a loop, or could do something else.
- The disk is the slow part, not the cable. Of about 94 milliseconds for a sector, the C64 fetches data for 35 and waits for 59.

## lookup
### Time to load a file, PAL, with effect and music
| file | KERNAL, without effect | this loader | |
|---|---:|---:|---|
| 4 KB | 10.6 s | 2.8 s | 1,460 bytes per second |
| 12 KB | 31.0 s | 6.3–8.1 s | 1,500 to 1,950, depending on where the file is |
| a name that is not on the disk | | 0.3 s | |

### Distance between the sectors of a file
When the DOS saves a file, it puts the next sector 10 further on along the track. Address `$69` in the drive holds this number, the interleave, and you can change it with `M-W` before you save.

| distance | 4 KB with this loader |
|---:|---:|
| 5 | 4.2 s |
| 6 | 4.3 s |
| 8 | 4.6 s |
| 9 | 4.7 s |
| 10 | 2.8–3.0 s |
| 11 | 2.6 s |
| 12 | 2.6 s |
| 14 | 3.1 s |

With less than 10, the next sector has already passed the head when the drive is ready for it. The disk then has to turn once more, which takes 200 milliseconds. An effect that takes more time than this small one needs a larger distance: [load-picture.md](load-picture.md) has the numbers.

### Memory
| what | bytes |
|---|---:|
| loader in the C64, must stay | 262 |
| program in the drive, from `$0500` | 417 |
| zero page in the C64, `$FB`–`$FE` | 4 |

## examples
The loader alone, to import in your program: [../examples/drive/loader.asm](../examples/drive/loader.asm). A program that uses and tests it: [../examples/drive/irq-loader.asm](../examples/drive/irq-loader.asm). Its names are in the namespace `loader`, so you write `jsr loader.install` and `jsr loader.load`. Call `install` once while the KERNAL is still there, and then `load` for each file. To work on the data while it comes, call `open` once and then `next_block` for each sector, as [load-unpack.md](load-unpack.md) does.

```kickass excerpt
load:
    jsr send
    jmp receive
```

Receiving a block:

```kickass excerpt
next_block: {
    bit $dd00                   // bit 6 = CLOCK: low while the drive reads from the disk
    bvc next_block
    jsr pause                   // and a moment more: the drive gets the first byte ready
    jsr getbyte                 // how many bytes: 0 = the end, 255 = error
    sta count
// ...
data:
    ldy #0
!:  jsr getbyte
    sta (to),y
    iny
    cpy count
    bne !-
```

In the drive, a sector is read with a job of the DOS:

```kickass excerpt
read:
    sta $06
    stx $07
    ldy #5                      // five tries
!:  lda #$80                    // read the sector
    jsr job
    bcc !+
    cmp #11                     // the disk has another ID than the last one: somebody changed it
    bne again
    lda #$b0                    // a search takes over the new ID
    jsr job
again:
    dey
    bne !-
    sec
!:  rts
job:                            // the interrupt of the DOS does it
    sta $00
    cli
wait:
    lda $00
    bmi wait
    sei
    cmp #2                      // 1 = done, the others are errors
    rts
```

## constraints
- Only one drive may be on the bus, and it MUST be a 1541 or work exactly like one.
- While `load` runs, no interrupt may write to `$DD00`. Change the VIC bank with `$DD02`: `$3C` is bank 0, `$3D` bank 1, `$3E` bank 2 and `$3F` bank 3. This works at any time, because the loader keeps bits 0 and 1 of `$DD00` at 0 and takes them out of what it reads.
- A name MUST have 16 characters. Fill it up with `$A0`. It MUST NOT begin with byte 0 or 1: these are commands, 0 for the way back to the DOS and 1 for [a file by track and sector](direct-load.md).
- The file goes to the address in its first two bytes. The loader does not check whether something else is there.
- The KERNAL cannot use the drive while the program is in it. Send 16 zero bytes with `send`, and the drive goes back to the DOS. Before the next `load`, call `install` again.
- The disk may be changed between two calls of `load`. The program in the drive takes over the ID of the new disk: see [../effects/two-disks.md](../effects/two-disks.md).
- Errors in a sector: the drive tries five times and then reports an error. Files of a type other than PRG are found too, because only the name is compared.

## verification
- Covers: loading, a missing file, and the way back to the DOS, in VICE with a 1541, on PAL and NTSC. Real hardware has not been run. Changing the disk is tested in [../effects/two-disks.md](../effects/two-disks.md). Disks with errors have not been tested.
- The test saves a file of 4 KB twice, with distances 10 and 6, and loads both. Every byte is compared. It then asks for a file that is not there, ends the program in the drive, and loads once more with the KERNAL.
- A timer counts frames during all loads, and the raster interrupt counts too. Both must agree, so no interrupt was lost.
- The test demands that the KERNAL takes more than 9.8 seconds and this loader less than 2.9, and that distance 6 is slower than 10.
- Eight sprites over each other during the load gave no errors. Neither did a copy whose interrupt changes the VIC bank in every frame.
- `scripts/test-vice.ps1` runs the program. It only reaches `passed:` when all this is right. Measured with VICE 3.11 x64sc and Kick Assembler 5.25.
- A copy that waits only 8 cycles before the first reading fails the test, as it should.

## links
- the transfer: [fast-transfer.md](fast-transfer.md)
- programs in the drive: [own-code.md](own-code.md)
- directory and sectors: [../io/disk-formats.md](../io/disk-formats.md)
- finished loaders: [../tools/irq-loaders.md](../tools/irq-loaders.md)
- a picture behind a running effect: [load-picture.md](load-picture.md)
- save the time for the directory: [direct-load.md](direct-load.md)
- unpack while it loads: [load-unpack.md](load-unpack.md)
- load less: [../algorithms/packers.md](../algorithms/packers.md)

## sources
- measurement: [../scripts/test-vice.ps1](../scripts/test-vice.ps1) run against the example of this page.
- background: [Cadaver: IRQ-loader dissected](https://cadaver.github.io/rants/irqload.html)
- The code is this repository's own.
