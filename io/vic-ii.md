---
type: reference
domain: io
granularity: chip
verified: vice
summary: "Every VIC-II register with its bit fields: raster, screen, sprites, interrupts, color."
keywords: [VIC-II registers, bit fields, raster register, memory pointers, 6569]
---

# VIC-II registers
The VIC-II is the video chip. This page lists all its registers and what each bit does, for the screen, sprites, raster line, interrupts and colors. It also tells you which bits do not exist and what they read as.

## facts
- The name VIC-II covers the MOS 6567 and 8562 (NTSC) and the 6569 and 8565 (PAL).
- It has 47 registers at `$D000-$D02E`. The block repeats every `$40` bytes through `$D3FF`.
- The VIC-II sees memory in banks of 16 KB. Bits 1-0 of `$DD00` in CIA2 select the bank, and they are inverted: `11`=bank 0, `10`=bank 1, `01`=bank 2, `00`=bank 3.
- The default is bank 0 (`$0000-$3FFF`), with `$DD00` bits 1-0 = `11`.
- The VIC-II sees the character ROM only at `$1000-$1FFF` (bank 0) and `$9000-$9FFF` (bank 2).

## lookup

| address | name | bits/fields | R/W | notes |
|---:|---|---|:---:|---|
| `$D000` | sprite 0 X low | 7-0: X coordinate low byte | R/W | MSB in `$D010` bit 0 |
| `$D001` | sprite 0 Y | 7-0: Y coordinate | R/W | |
| `$D002` | sprite 1 X low | 7-0: X coordinate low byte | R/W | MSB in `$D010` bit 1 |
| `$D003` | sprite 1 Y | 7-0: Y coordinate | R/W | |
| `$D004` | sprite 2 X low | 7-0: X coordinate low byte | R/W | MSB in `$D010` bit 2 |
| `$D005` | sprite 2 Y | 7-0: Y coordinate | R/W | |
| `$D006` | sprite 3 X low | 7-0: X coordinate low byte | R/W | MSB in `$D010` bit 3 |
| `$D007` | sprite 3 Y | 7-0: Y coordinate | R/W | |
| `$D008` | sprite 4 X low | 7-0: X coordinate low byte | R/W | MSB in `$D010` bit 4 |
| `$D009` | sprite 4 Y | 7-0: Y coordinate | R/W | |
| `$D00A` | sprite 5 X low | 7-0: X coordinate low byte | R/W | MSB in `$D010` bit 5 |
| `$D00B` | sprite 5 Y | 7-0: Y coordinate | R/W | |
| `$D00C` | sprite 6 X low | 7-0: X coordinate low byte | R/W | MSB in `$D010` bit 6 |
| `$D00D` | sprite 6 Y | 7-0: Y coordinate | R/W | |
| `$D00E` | sprite 7 X low | 7-0: X coordinate low byte | R/W | MSB in `$D010` bit 7 |
| `$D00F` | sprite 7 Y | 7-0: Y coordinate | R/W | |
| `$D010` | sprite X MSB | bit n: MSB of sprite n X | R/W | set for X > 255 |
| `$D011` | control register 1 | RST8, ECM, BMM, DEN, RSEL, YSCROLL | R/W | see breakdown below |
| `$D012` | raster line | 7-0: raster low byte | R/W | read=current line; write=compare low byte |
| `$D013` | light pen X | 7-0: latched X | R | latched on LP trigger |
| `$D014` | light pen Y | 7-0: latched Y | R | |
| `$D015` | sprite enable | bit n: 1=enable sprite n | R/W | |
| `$D016` | control register 2 | MCM, CSEL, XSCROLL | R/W | bit 5 MUST be 0; see breakdown |
| `$D017` | sprite Y expand | bit n: 1=double height sprite n | R/W | |
| `$D018` | memory pointers | VM[13:10], CB[13:11] | R/W | see breakdown below |
| `$D019` | interrupt flags | IRQ, LP, IMMC, IMBC, RST | R/W | write 1 to clear; see breakdown |
| `$D01A` | interrupt enable | ELPE, EMMC, EMBC, ERST | R/W | see breakdown below |
| `$D01B` | sprite priority | bit n: 0=front, 1=behind BG | R/W | |
| `$D01C` | sprite multicolor | bit n: 1=multicolor mode sprite n | R/W | uses shared colors `$D025`/`$D026` |
| `$D01D` | sprite X expand | bit n: 1=double width sprite n | R/W | |
| `$D01E` | sprite-sprite collision | bit n: sprite n collided with another | R | cleared on read |
| `$D01F` | sprite-BG collision | bit n: sprite n hit non-transparent BG | R | cleared on read |
| `$D020` | border color | 3-0: color 0-15; 7-4: unused | R/W | |
| `$D021` | background color 0 | 3-0: color 0-15; 7-4: unused | R/W | standard background |
| `$D022` | background color 1 | 3-0: color 0-15; 7-4: unused | R/W | MCM and ECM |
| `$D023` | background color 2 | 3-0: color 0-15; 7-4: unused | R/W | MCM and ECM |
| `$D024` | background color 3 | 3-0: color 0-15; 7-4: unused | R/W | ECM only |
| `$D025` | sprite multicolor 0 | 3-0: shared color 0-15; 7-4: unused | R/W | shared across all multicolor sprites |
| `$D026` | sprite multicolor 1 | 3-0: shared color 0-15; 7-4: unused | R/W | shared across all multicolor sprites |
| `$D027` | sprite 0 color | 3-0: color 0-15; 7-4: unused | R/W | |
| `$D028` | sprite 1 color | 3-0: color 0-15; 7-4: unused | R/W | |
| `$D029` | sprite 2 color | 3-0: color 0-15; 7-4: unused | R/W | |
| `$D02A` | sprite 3 color | 3-0: color 0-15; 7-4: unused | R/W | |
| `$D02B` | sprite 4 color | 3-0: color 0-15; 7-4: unused | R/W | |
| `$D02C` | sprite 5 color | 3-0: color 0-15; 7-4: unused | R/W | |
| `$D02D` | sprite 6 color | 3-0: color 0-15; 7-4: unused | R/W | |
| `$D02E` | sprite 7 color | 3-0: color 0-15; 7-4: unused | R/W | |

### $D011 — control register 1 bits

| bits | name | values |
|:---:|---|---|
| 7 | RST8 | raster line bit 8 (MSB); combined with `$D012` for raster compare >255 |
| 6 | ECM | 1 = extended color mode (bits 6-7 of char byte select `$D021-$D024`) |
| 5 | BMM | 1 = bitmap mode (320×200 hires or 160×200 multicolor) |
| 4 | DEN | 1 = display on; 0 = entire display shows border color |
| 3 | RSEL | 0 = 24 rows (border 4 lines larger at the top and bottom), 1 = 25 rows |
| 2-0 | YSCROLL | vertical fine scroll 0-7 (default 3) |

### $D016 — control register 2 bits

| bits | name | values |
|:---:|---|---|
| 7-6 | — | unused; reads as 1, ignore on write |
| 5 | — | MUST be written as 0 |
| 4 | MCM | 1 = multicolor character or bitmap mode |
| 3 | CSEL | 0 = 38 columns (border 7 pixels larger at the left, 9 at the right), 1 = 40 columns |
| 2-0 | XSCROLL | horizontal fine scroll 0-7 (default 0) |

### $D018 — memory pointers bits

| bits | name | description |
|:---:|---|---|
| 7-4 | VM13-VM10 | video matrix base offset = `(bits 7-4) × $0400` within VIC bank |
| 3-1 | CB13-CB11 | char/bitmap base offset = `(bits 3-1) × $0800` within VIC bank |
| 0 | — | unused |

- The default `$14` is `0001 0100`. VM=1 puts the screen RAM at `$0400`. CB=2 puts the characters at `$1000`, where the VIC-II sees the character ROM in bank 0.
- In bitmap mode, only bit 3 of `$D018` selects where the bitmap starts (`0`=`$0000`, `1`=`$2000` within the bank). Bits 2-1 are ignored.
- The start of the VIC bank is added to all these addresses. Bits 1-0 of CIA2 `$DD00` (inverted) set the bank.

### $D019 — interrupt flags bits

| bits | name | description |
|:---:|---|---|
| 7 | IRQ | 1 = any enabled interrupt is pending (read-only composite) |
| 6-4 | — | unused |
| 3 | LP | light pen triggered |
| 2 | IMMC | sprite-sprite collision detected |
| 1 | IMBC | sprite-background collision detected |
| 0 | RST | raster compare match |

To clear (acknowledge) a flag, write `1` to its bit, 3-0.

### $D01A — interrupt enable bits

| bits | name | description |
|:---:|---|---|
| 7-4 | — | unused |
| 3 | ELPE | 1 = enable light pen IRQ |
| 2 | EMMC | 1 = enable sprite-sprite collision IRQ |
| 1 | EMBC | 1 = enable sprite-background collision IRQ |
| 0 | ERST | 1 = enable raster compare IRQ |

### $D020-$D02E — color register layout

All color registers have the same layout:

| bits | description |
|:---:|---|
| 7-4 | unused, read as 1 |
| 3-0 | color value 0-15 |

## lookup — bits that do not exist
You cannot change these bits. They always read as 1:

| register | bits read as 1 |
|---|---|
| `$D016` | 6, 7 |
| `$D018` | 0 |
| `$D019` | 4, 5, 6 |
| `$D01A` | 4–7 |
| `$D020`-`$D02E` | 4–7 |
| `$D02F`-`$D03F` | all |

You cannot write to `$D01E` and `$D01F`. All other registers give back what was written, except:
- `$D011` bit 7 and `$D012`, which give the line now
- `$D013` and `$D014` (light pen)
- `$D019`

## examples
The program writes `$00` and `$FF` to the registers and reads them from two of the copies of the register block. It only reaches `passed` when every value is right:

```kickass
// What the VIC-II registers give back after $00 and after $FF was written.
BasicUpstart2(start)
//! run: cycles=16000000

* = $0810
start:
    sei
    ldx #$3f
next:
    lda test,x                  // skip raster line, light pen and interrupt flags
    beq skip
    lda #$00
    sta $d000,x
    lda $d3c0,x                 // read from another copy: the block repeats every $40
    cmp zeros,x
    bne failed
    lda #$ff
    sta $d000,x
    lda $d040,x
    cmp ones,x
    bne failed
    lda #$00
    sta $d000,x
skip:
    dex
    bpl next
passed:                         //! pal: line=0-311 hits>=1000
    jmp start
failed:
    inc $0400
    jmp failed

.function free(r) {             // bits that do not exist and are read as 1
    .if (r == $16) .return $c0
    .if (r == $18) .return $01
    .if (r == $1a) .return $f0
    .if (r >= $20 && r <= $2e) .return $f0
    .if (r >= $2f) .return $ff
    .return $00
}
test:  .fill $40, i == $11 || i == $12 || i == $13 || i == $14 || i == $19 ? 0 : 1
zeros: .fill $40, free(i)
ones:  .fill $40, i == $1e || i == $1f ? $00 : $ff
```

## constraints
- A raster interrupt handler MUST acknowledge the interrupt by writing the flag bit back to `$D019`. Write `$01` to clear RST.
- The raster line to compare with has 9 bits: bit 7 of `$D011` and the 8 bits of `$D012`. For lines > 255 you MUST set both.
- Bit 5 of `$D016` MUST stay 0.
- When you calculate an address from `$D018`, you MUST add the start of the VIC bank (from CIA2 `$DD00`).
- In bitmap mode, bits 2-1 of `$D018` are ignored. Only bit 3 selects the start of the bitmap (`$0000` or `$2000` within the bank).
- Reading a collision register, `$D01E` or `$D01F`, clears it. Your code MUST save the value immediately after reading.
- For a sprite with an X coordinate > 255, set its bit in `$D010` and also write the low byte to `$D000+n×2`.

## verification
- Covers: PAL in VICE. Real hardware has not been run.
- `scripts/test-vice.ps1` runs the example in x64sc and checks the stated labels.
- Measured with VICE 3.11 x64sc and Kick Assembler 5.25.
- The bits of `$D019` and the size of the borders come from separate runs. The addresses are compared with mist64/c64ref by `scripts/test-sources.ps1`.
- A copy that expects bit 6 of `$D016` to be 0 fails the test, as it should.

## links

- more about the VIC-II: [../vic/README.md](../vic/README.md)
- VIC memory and banking: [../vic/memory-and-banking.md](../vic/memory-and-banking.md)
- VIC timing: [../vic/timing.md](../vic/timing.md)
- all pages about sprites: [../sprites/README.md](../sprites/README.md)
- sprite display: [../sprites/display.md](../sprites/display.md)
- screen modes: [../graphics/screen-modes.md](../graphics/screen-modes.md)
- VIC bank select: [cia2.md](cia2.md)
- interrupts: [../irq/overview.md](../irq/overview.md)
- screen memory: [../vic/memory-and-banking.md](../vic/memory-and-banking.md)
- colors: [../colors/palette.md](../colors/palette.md)
- set up a raster interrupt: [../irq/raster-interrupt.md](../irq/raster-interrupt.md)

## sources

- measurement: [../scripts/test-vice.ps1](../scripts/test-vice.ps1) run against the example on this page.
- upstream: [mist64/c64ref src/c64io](https://github.com/mist64/c64ref/tree/master/src/c64io)
- I/O index: [README.md](README.md)
- memory I/O area: [../tasks/bank-switch-rom-ram.md](../tasks/bank-switch-rom-ram.md)
