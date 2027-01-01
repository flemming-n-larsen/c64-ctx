---
type: reference
domain: vic
granularity: atomic
verified: vice
summary: "VIC-II banks, $DD00 and $D018 values with a tested formula, and where character ROM is seen."
keywords: [VIC bank, bank select, screen base, charset base, screen setup, bank calculation, character ROM]
---

## facts
- The VIC-II sees 16 KB of memory at a time, a bank. Bits 0 and 1 of `$DD00` choose it, and they count backwards.
- `$D018` chooses the screen and the graphics inside the bank. Its value does not say which bank.
- In banks 0 and 2 the VIC-II sees character ROM at `$1000`-`$1FFF` of the bank, never the RAM there. In banks 1 and 3 it sees RAM.
- The VIC-II always sees RAM in all other places, also under BASIC, KERNAL and I/O. `$01` does not matter to it.
- Color RAM is always at `$D800`.

## lookup — banks
| `$DD00` bits 1–0 | bank | addresses | character ROM |
|:---:|:---:|---|---|
| `%11` | 0 | `$0000`-`$3FFF` | `$1000`-`$1FFF` |
| `%10` | 1 | `$4000`-`$7FFF` | no |
| `%01` | 2 | `$8000`-`$BFFF` | `$9000`-`$9FFF` |
| `%00` | 3 | `$C000`-`$FFFF` | no |

## lookup — `$D018`
| bits | chooses | value |
|:---:|---|---|
| 4–7 | screen, on a 1 KB boundary | address in the bank / `$0400` |
| 1–3 | characters, on a 2 KB boundary | address in the bank / `$0800` |
| 3 | bitmap: `$0000` or `$2000` in the bank | bits 1 and 2 are ignored |
| 0 | nothing | — |

Let the assembler calculate both from normal addresses:

```text
.function bank(address)          { .return (address >> 14) ^ 3 }
.function d018(screen, graphics) { .return ((screen & $3fff) / $400) << 4 | ((graphics & $3fff) / $800) << 1 }
```

| screen | graphics | bits for `$DD00` | `$D018` |
|---|---|:---:|:---:|
| `$0400` | `$1000` (character ROM) | `%11` | `$14` |
| `$0400` | `$2000` | `%11` | `$18` |
| `$4400` | `$6000` | `%10` | `$18` |
| `$CC00` | `$E000` | `%00` | `$38` |

## pictures
![Four bands: text, checkerboard, text, checkerboard](../images/vic-banks.png)

`$D018` is `$14` in all four bands. RAM at `$1000` in banks 1, 2 and 3 holds a checkerboard pattern:

| band | bank | background | seen |
|---|:---:|---|---|
| 1 | 0 | ![blue](../images/color-6.png) blue | letters: ROM |
| 2 | 1 | ![red](../images/color-2.png) red | checkerboard: RAM at `$5000` |
| 3 | 2 | ![dark gray](../images/color-b.png) dark gray | letters: ROM hides the RAM at `$9000` |
| 4 | 3 | ![black](../images/color-0.png) black | checkerboard: RAM at `$D000`, under I/O |

## examples
```kickass
// The four banks of the VIC-II, one band each, all with the same $D018.
BasicUpstart2(start)
//! run: cycles=15000000

.const SCREEN = $0400           // inside the bank
.const CHARS  = $1000           // inside the bank

.function bank(address)  { .return (address >> 14) ^ 3 }    // for $DD00, bits 0 and 1
.function d018(screen, graphics) {
    .return ((screen & $3fff) / $400) << 4 | ((graphics & $3fff) / $800) << 1
}

* = $0810
start:
    sei
    lda #$7f
    sta $dc0d
    lda $dc0d
    lda #$34                    // RAM everywhere
    sta $01
    ldx #0
copy:
    txa
    and #$3f
    .for (var b = 0; b < 4; b++) {              // the same text in all banks
        .for (var p = 0; p < 4; p++) sta b*$4000 + SCREEN + p*$100,x
    }
    lda stripes,x
    .for (var b = 1; b < 4; b++) {              // stripes at $1000 in banks 1, 2 and 3
        sta b*$4000 + CHARS,x
        sta b*$4000 + CHARS + $100,x
    }
    inx
    bne copy
    lda #$37
    sta $01
    ldx #0
    lda #1
!:  sta $d800,x
    sta $d900,x
    sta $da00,x
    sta $db00,x
    inx
    bne !-
    lda #d018(SCREEN, CHARS)
    sta $d018

frame:
    ldx #3
next:
    lda colors,x
    sta color
    lda $dd00                   // bits 2-7 belong to the serial bus
    and #$fc
    ora banks,x
    tay
    lda lines,x
!:  cmp $d012
    bne !-
    .fill 25, NOP               // to the border at the right
    sty $dd00
    lda color: #0
    sta $d021
    dex
    bpl next
finished:                       //! pal: line=195 hits>=500
                                //! image: pal=1e8c9fb730a25a5c
                                //! picture: images/vic-banks.png
    jmp frame

lines:  .byte 194, 146, 98, 20  // the line above each band
banks:  .byte bank($c000), bank($8000), bank($4000), bank($0000)
colors: .byte 0, 11, 2, 6
stripes: .fill 256, (i & 4) == 0 ? $f0 : $0f
```

## constraints
- Writes to `$DD00` MUST keep bits 2–7. They belong to the serial bus and the user port.
- Screen and graphics MUST be in the same bank.
- RAM at `$1000`-`$1FFF` and `$9000`-`$9FFF` cannot be used for graphics or sprites. Code and music can be there.
- To write to RAM under I/O, switch I/O off with `$01` and interrupts off, as the example does.

## verification
- Covers: PAL in VICE. NTSC and real hardware have not been run.
- `scripts/test-vice.ps1` runs the example in x64sc and checks the stated labels.
- Measured with VICE 3.11 x64sc and Kick Assembler 5.25.
- The picture was compared with a separate model that uses the character ROM: 0 wrong pixels of 104,448. The test locks it.
- The values in the last table were calculated with the two functions.
- The test was seen to fail on a copy with two banks exchanged.

## links
- screen modes: [../graphics/screen-modes.md](../graphics/screen-modes.md)
- what the CPU sees: [../tasks/bank-switch-rom-ram.md](../tasks/bank-switch-rom-ram.md)
- CIA 2: [../io/cia2.md](../io/cia2.md)

## sources
- measurement: [../scripts/test-vice.ps1](../scripts/test-vice.ps1) run against the example on this page.
- same calculation: codebase64.net, [Quick VIC-II Screen Setup](https://codebase64.net/doku.php?id=base:quick_vicii_screen_setup) — CC BY-NC-SA 4.0
