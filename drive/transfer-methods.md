---
type: reference
domain: drive
granularity: recipe
verified: vice
summary: "Three ways for a loader to send a byte from the 1541: cycles, and what each one needs."
keywords: [serial protocol, one bit transfer, two bit transfer, ATN, fast loader, second drive, 1541]
---

# How loaders send a byte
Every fast loader has its own way over the cable between drive and C64. Here three ways are measured against each other. Which one fits depends on what is on the screen and on the cable, more than on speed.

## facts
- The drive can use two lines, CLOCK and DATA. The C64 also has ATN.
- **Bit by bit:** the drive uses DATA, and the C64 changes CLOCK when it wants the next bit. The C64 can be late, so bad lines, sprites and interrupts are allowed. It is the slowest way.
- **Two bits, with ATN as the signal:** the same idea with two bits at a time. The C64 can be late here too. But every other drive on the cable answers when ATN goes down, and the bytes are wrong.
- **Two bits at a fixed speed:** the C64 gives one signal, and the drive then sends four pairs, one every 12 cycles. Nothing may take a cycle from the C64 until the last pair is read. Another drive on the cable does no harm, because ATN is not used.

## lookup
| way | cycles per byte | bad lines, sprites, interrupts | another drive switched on |
|---|---:|---|---|
| KERNAL | 2,075 | yes | yes |
| bit by bit | 415 | yes | yes |
| two bits, with ATN | 126, and 134 with the picture on | yes | **no** |
| two bits at a fixed speed | 122 | **no** | yes |

The KERNAL and the way with ATN are measured in [fast-transfer.md](fast-transfer.md), which also has the code.

### When the C64 reads
| way | wait in the example | too short | too long |
|---|---:|---:|---:|
| bit by bit, before each reading | 28 | 20 | never |
| fixed speed, from the signal to the first reading | 10 | 8 | 14 |

These are the numbers in the macro `Wait`. Real lines are slower than those in VICE.

## examples
The whole program: [../examples/drive/transfer-methods.asm](../examples/drive/transfer-methods.asm)

Fixed speed, in the C64:

```kickass excerpt
twobits: {
    bit $dd00                   // CLOCK up: the drive has a byte
    bvc twobits
    lda #IDLE | DATA            // the signal
    sta $dd00
    lda #IDLE
    Wait(8)
    sta $dd00
    Wait(FIRST)
    lda $dd00                   // bits 7 and 6
    lsr
    lsr
    Wait(4)
    eor $dd00                   // 12 cycles from one reading to the next
```

And in the drive:

```kickass excerpt
!:  lda BUS                     // until DATA goes down
    lsr
    bcc !-
    nop
    nop
    nop
    lda first,y                 // a new pair every 12 cycles
    sta BUS
    nop
    nop
    lda second,y
    sta BUS
```

## constraints
- At a fixed speed, switch the picture off or wait for a line that is not bad before each byte. Use `SEI`, and no sprites near the lines where you load.
- A C64 on NTSC is about 4 % faster than the drive. The fixed speed has little room for that. The other two ways wait for each other.
- Many loaders ask the user to switch other drives off because of ATN. Some silence the other drives with a small program: Spindle does.
- A 1581 or an SD2IEC needs other code in the drive.

## verification
- Covers: 1024 bytes each way, every byte compared, on PAL in VICE with a 1541. Real hardware and NTSC have not been run.
- Both ways on this page were also run with a second 1541 as number 9, and every byte was right. The program in [fast-transfer.md](fast-transfer.md) got wrong bytes with that second drive.
- With the picture on, the fixed speed gave wrong bytes: a copy that leaves it on fails the test.
- The times are averages over a page and include storing the byte. The drive makes its test bytes while it sends.
- `scripts/test-vice.ps1` runs the program. Measured with VICE 3.11 x64sc and Kick Assembler 5.25.

## links
- the way with ATN: [fast-transfer.md](fast-transfer.md)
- a loader: [irq-loader.md](irq-loader.md)
- finished loaders: [../tools/irq-loaders.md](../tools/irq-loaders.md)
- the bits of `$DD00`: [../io/cia2.md](../io/cia2.md)

## sources
- measurement: [../scripts/test-vice.ps1](../scripts/test-vice.ps1) run against the example of this page.
- the three ways, and which loaders use them: [C64-Wiki: Comparison of IRQ loaders](https://www.c64-wiki.com/wiki/Comparison_of_IRQ_loaders)
- other drives: [Spindle 3.1 manual](https://www.linusakesson.net/software/spindle/v3manual.pdf)
- The code is this repository's own.
