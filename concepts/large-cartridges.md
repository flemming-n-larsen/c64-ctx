---
type: reference
domain: concepts
granularity: recipe
verified: vice
summary: "Cartridges with banks: Magic Desk and EasyFlash, data across banks, and the CRT file."
keywords: [bank switching, Magic Desk, EasyFlash, CRT, Ocean cartridge, GMod2, "$DE00", large cartridge]
---

# Make a cartridge larger than 16 KB
The C64 sees at most 16 KB of a normal cartridge. A larger one is divided into banks, and the program writes to `$DE00` to choose the bank it sees. Here the same program is made for two types, Magic Desk and EasyFlash, and Kick Assembler writes the finished cartridge file.

## facts
- A bank takes the place of the one before in the same moment. Code that switches must lie in RAM, or at the same address in both banks.
- The type decides everything else: where the banks appear, how many there are, and how the program turns the cartridge off. An emulator reads the type from the file.
- Magic Desk is the simple choice: banks of 8 KB at `$8000`, and a normal start from the KERNAL.
- EasyFlash has 1 MB in 64 banks of 16 KB, and 256 bytes of RAM of its own at `$DF00`. It starts in Ultimax mode, so the program must have a reset vector and must set up the machine.
- Writes to the addresses of the cartridge go to the RAM below, in the 8 KB and the 16 KB mode. The program can unpack to `$8000` and turn the cartridge off afterwards.

## lookup
| type | number in the file | size | banks | write to `$DE00` | off |
|---|---:|---|---|---|---|
| Magic Desk | 19 | 32, 64 or 128 KB | 8 KB at `$8000` | bank | `$80` to `$DE00` |
| EasyFlash | 32 | 1 MB | 8 KB at `$8000`, and 8 KB at `$A000` or `$E000` | bank, 0 to 63 | `$04` to `$DE02` |
| Ocean | 5 | 32 to 512 KB | 8 KB at `$8000`; with 256 KB, banks 16–31 at `$A000` | bank + `$80` | not described |
| GMod2 | 60 | 512 KB, and an EEPROM of 2 KB | 8 KB at `$8000` | bank, 0 to 63 | bit 6 of `$DE00` |

Magic Desk and EasyFlash are tested here. The rows of Ocean and GMod2 are from the manual of VICE.

### EasyFlash: `$DE02`
| value | what the CPU sees |
|---:|---|
| `$04` | no cartridge; the RAM at `$DF00` is still there |
| `$05` | Ultimax: `$8000` and `$E000` |
| `$06` | 8 KB: `$8000` |
| `$07` | 16 KB: `$8000` and `$A000` |
| add `$80` | the lamp is on |

Both registers can only be written.

### The CRT file
Numbers have their high byte first.

| from | bytes | content |
|---:|---:|---|
| `$00` | 16 | `C64 CARTRIDGE` and three spaces |
| `$10` | 4 | length of this header, `$40` |
| `$14` | 2 | version, 1 and 0 |
| `$16` | 2 | type |
| `$18` | 1 | EXROM after reset |
| `$19` | 1 | GAME after reset |
| `$1A` | 6 | 0 |
| `$20` | 32 | name, filled with 0 |

Then there is one packet for each 8 KB:

| from | bytes | content |
|---:|---:|---|
| `$00` | 4 | `CHIP` |
| `$04` | 4 | length with this header, `$2010` |
| `$08` | 2 | 0: ROM, 2: flash |
| `$0A` | 2 | bank |
| `$0C` | 2 | address, such as `$8000` |
| `$0E` | 2 | size, `$2000` |
| `$10` | 8192 | the data |

EXROM and GAME are 0 and 1 for Magic Desk, and 1 and 0 for EasyFlash. [cartridge-modes.md](cartridge-modes.md) explains the two lines.

## examples
Both cartridges show three pictures. They need 30 KB and lie after each other without regard to the banks, so two of them go across a border. The copy routine goes on in the next bank by itself. A routine in a bank of its own adds up the bytes of each bitmap.

Shared by both, with the copy routine and the macros for the file: [../examples/concepts/large-cartridge-shared.asm](../examples/concepts/large-cartridge-shared.asm)

```kickass excerpt
next:
    lda bank
    sta $de00
    ldx #0
!:  lda from: $8000,x
    sta to: $2000,x
    inx
    bne !-
    inc to+1
    inc from+1
    lda from+1
    cmp #LAST_PAGE + 1
    bne same
    lda #$80                    // the end of the bank: go on at the start of the next one
    sta from+1
    inc bank
same:
    dey
    bne next
    rts
```

### Magic Desk
The whole program: [../examples/concepts/large-cartridge-magic-desk.asm](../examples/concepts/large-cartridge-magic-desk.asm)

The first lines of the file, and bank 0:

```kickass excerpt
.segmentdef Cartridge [outBin="magic-desk.crt"]
.segment Cartridge

.macro @Bank(number) {          // the next 8 KB, as the file wants them
    * = $40 + number * $2010 "bank"
    Chip(0, number, $8000)
}

* = 0 "header"
CrtHeader(19, 0, 1, "PICTURES")

Bank(0)
.pseudopc $8000 {
    .word start                 // the KERNAL jumps here right after reset
    .word nmi
    .byte $c3, $c2, $cd, $38, $30       // "CBM80"
```

### EasyFlash
After reset, bank 0 is at `$8000` and `$E000`. The code in the last page switches to 16 KB, and the page disappears in the same moment. So the switch is made from RAM.

The whole program: [../examples/concepts/large-cartridge-easyflash.asm](../examples/concepts/large-cartridge-easyflash.asm)

The start:

```kickass excerpt
reset:
    sei
    cld
    ldx #$ff
    txs
    lda #$37
    sta $01
    lda #$2f
    sta $00
    ldx #7                      // this page goes away with the mode, so the switch is made from RAM
!:  lda switch,x
    sta $0200,x
    dex
    bpl !-
    jmp $0200
switch:
    lda #$87                    // 16 KB from $8000, and the lamp on
    sta $de02
    jmp start
```

Start a file in VICE with `x64sc -cartcrt name.crt`. `cartconv -f name.crt` lists its header and packets.

## constraints
- The I/O chips must be visible when you write to `$DE00`, and the cartridge must be visible when you read it. Both are true with `$01` = `$37`.
- `$DE00` cannot be read back. An interrupt that switches banks MUST know the bank of the main program: keep a copy in RAM, and write the copy first.
- In Ultimax mode there is RAM only from `$0000` to `$0FFF`.
- Bits 6 and 7 of `$DE00` MUST be 0 on EasyFlash.
- EasyFlash files should fill unused places with `$FF`, which makes it faster to write them to the cartridge.
- An EasyFlash program should let the user leave it. The guide of its maker asks the program to look at the keyboard at the start, and to go to the KERNAL with the cartridge off when a certain key is held.
- The RAM of EasyFlash from `$DF80` is used by EasyAPI, the routines that write to the flash memory.

## verification
- Covers: start, 16 or 8 KB banks, data across banks, code in a bank, and turning off, for Magic Desk with 64 KB and EasyFlash with the first 64 KB of its memory, in VICE. Real cartridges have not been run.
- The sum of each bitmap is compared with the sum from the picture file. At the end, a byte written to `$8000` must be unreadable with the cartridge on, and right with it off.
- Screen, colors and bitmap of the last picture were also read from VICE and compared with the file: no differences. Both cartridges give the same picture, locked by `image:`.
- `cartconv` of VICE 3.11 read both files and listed the same packets.
- A copy that does not go on to the next bank gets a wrong sum and fails the test, as it should.
- `scripts/test-vice.ps1` runs both programs. Measured with VICE 3.11 x64sc and Kick Assembler 5.25.

## links
- cartridges of 8 and 16 KB, and what `$01` does: [cartridge-modes.md](cartridge-modes.md)
- the picture: [../drive/load-picture.md](../drive/load-picture.md)
- pack the data: [../algorithms/packers.md](../algorithms/packers.md)
- more memory instead of more program: [../io/reu.md](../io/reu.md)

## sources
- measurement: [../scripts/test-vice.ps1](../scripts/test-vice.ps1) run against the examples of this page.
- the file and the types: [VICE manual, chapter 17](https://vice-emu.sourceforge.io/vice_17.html)
- registers, start and advice for EasyFlash: [EasyFlash Programmer's Guide](https://skoe.de/easyflash/files/devdocs/EasyFlash-ProgRef.pdf) by Thomas Giesel (skoe)
