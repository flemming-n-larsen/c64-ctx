---
type: reference
domain: memory
granularity: recipe
verified: vice
summary: "Write and read the two RAM bytes behind the processor port at $00 and $01."
keywords: [hidden RAM, processor port, RAM under port, sprite collision, copy protection]
---

# The hidden RAM below `$00` and `$01`
The port of the CPU covers the first two bytes of RAM. They can still be written and read with help from the video chip, and this page has a routine for each.

## facts
- The CPU can never reach the RAM at `$0000` and `$0001` directly. It sees its own [port](../io/processor-port.md) there.
- **Write:** when the CPU writes to its port, the RAM below is written too. But the RAM gets the byte that the VIC-II has just read, not the value from the CPU. Below the picture the VIC-II reads `$3FFF` all the time, so the program can choose the byte by putting it there.
- **Read:** the VIC-II has no port and sees the RAM. A sprite with pointer 0 shows the bytes from `$0000`. A second sprite with a single dot finds out which pixels are set.

## lookup
| | CPU reads | VIC-II reads |
|---|---|---|
| `$0000` | direction of the port | RAM |
| `$0001` | value of the port | RAM |

## examples
The whole program: [../examples/memory/hidden-ram.asm](../examples/memory/hidden-ram.asm)

The most important lines:

```kickass excerpt
// Read the RAM at $0000 (X = 0) or $0001 (X = 1) into A.
// Sprite 0 shows address 0. Sprite 1 is a single dot that looks at one pixel after the other.
readhidden: {
    lda #0
    sta $07f8                   // sprite 0: data at $0000
    lda #dot/64
    sta $07f9
    lda #100
    sta $d000
    sta $d001
    sta $d003
    cpx #0
    beq !+
    lda #108
!:  sta $d002
    lda #%00000011
    sta $d015
    ldx #8
next:
    lda #200                    // below the sprites
!:  cmp $d012
    bne !-
    lda $d01e                   // forget old collisions
!:  lda $d012
    bne !-                      // the next frame
    lda #200
!:  cmp $d012
    bne !-
    lda $d01e                   // do the dot and sprite 0 meet?
    lsr
    rol bits
    inc $d002
    dex
    bne next
    stx $d015
    lda bits
    rts
bits: .byte 0
}
```

## constraints
- You only gain two bytes, but nearly no other program looks at them. It is a curiosity that was good for hiding things, not extra memory.
- Reading is slow: it takes one frame for each bit.
- Interrupts MUST be off while either routine runs, and VIC bank 0 MUST be selected.
- The program uses `$3FFF`. With extended background color mode (bit 6 of `$D011`) the VIC-II reads `$39FF` instead.
- Reading uses sprites 0 and 1, and clears the collision register.
- If you write at any other place in the frame, the RAM gets the byte that the VIC-II reads there, for example a part of the picture. So every program that changes `$01` also changes this RAM.

## verification
- Covers: writing and reading both bytes, in VICE. Real hardware has not been run.
- The test writes six pairs of bytes and reads them back. After each pair, the port itself has its old values.
- `scripts/test-vice.ps1` runs the program. It only reaches `passed:` when every byte comes back. Measured with VICE 3.11 x64sc and Kick Assembler 5.25.
- A copy that puts the value of the port in `$3FFF` fails the test, as it should.

## links
- processor port: [../io/processor-port.md](../io/processor-port.md)
- collisions: [../sprites/collisions.md](../sprites/collisions.md)

## sources
- measurement: [../scripts/test-vice.ps1](../scripts/test-vice.ps1) run against the example of this page.
- idea: codebase64.net, [RAM beneath $00 and $01](https://codebase64.net/doku.php?id=base:ram_beneath_00_and_01), by Sven Goldt and Marko Mäkelä — CC BY-NC-SA 4.0. The code is this repository's own.
