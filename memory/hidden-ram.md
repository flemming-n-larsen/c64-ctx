---
type: reference
domain: memory
granularity: recipe
verified: vice
summary: "Write and read the two RAM bytes behind the processor port at $00 and $01."
keywords: [hidden RAM, processor port, RAM under port, sprite collision, copy protection]
---

## facts
- The CPU never reaches the RAM at `$0000` and `$0001`. It sees its own port there.
- **Write:** when the CPU writes to its port, the RAM below is written too. But it gets the byte that the VIC-II has just read, not the value of the CPU. Below the picture the VIC-II reads `$3FFF` all the time, so the program can choose the byte.
- **Read:** the VIC-II has no port and sees the RAM. A sprite with pointer 0 shows the bytes from `$0000`. A second sprite with one single dot finds out which pixels are set.

## lookup
| | CPU reads | VIC-II reads |
|---|---|---|
| `$0000` | direction of the port | RAM |
| `$0001` | value of the port | RAM |

## examples
The routines stand first. Everything after `// ---- test ----` is only the test.

```kickass
BasicUpstart2(start)
//! run: cycles=9000000

* = $0810
// Write A into the RAM at $0000 (X = 0) or $0001 (X = 1). The port keeps its value.
writehidden: {
    sta $3fff                   // the VIC reads this byte all the time below the picture
    lda #$ff
!:  cmp $d012                   // line 255
    bne !-
    lda $00,x
    ldy #4                      // wait for the middle of the line
!:  dey
    bne !-
    sta $00,x                   // the port gets its own value, the RAM gets the VIC's byte
    rts
}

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

* = $0a00
dot: .byte $80
     .fill 62, 0

// ---- test ----
start:
    sei
    lda #0                      // no double size, standard colors
    sta $d01d
    sta $d017
    sta $d01c
    sta $d010
    ldy #5
!:  sty count
    lda first,y
    ldx #0
    jsr writehidden
    ldy count
    lda second,y
    ldx #1
    jsr writehidden
    ldx #0
    jsr readhidden
    ldy count
    cmp first,y
    Equal()
    ldx #1
    jsr readhidden
    ldy count
    cmp second,y
    Equal()
    lda $00                     // the port is as before
    cmp #$2f
    Equal()
    lda $01
    cmp #$37
    Equal()
    ldy count
    dey
    bpl !-
    jsr test_frame
passed:                         //! pal: line=100 hits>=100
    jmp *-3
count:  .byte 0
first:  .byte $00, $ff, $a5, $12, $81, $7e
second: .byte $ff, $00, $3c, $34, $01, $80

#import "measure.asm"
```

## constraints
- This gives two bytes that nearly no other program looks at. It is a curiosity, and was good for hiding things. It is not extra memory.
- Reading is slow: one frame for each bit.
- Both routines MUST run with interrupts off, and VIC bank 0 MUST be selected.
- `$3FFF` is used. With extended background color mode (bit 6 of `$D011`) the VIC-II reads `$39FF` instead.
- The reading uses sprites 0 and 1, and clears the collision register.
- Writing anywhere else in the frame stores the byte the VIC-II reads there, for example a part of the picture. So every program that changes `$01` also changes this RAM.

## verification
- Covers: writing and reading both bytes, in VICE. Real hardware has not been run.
- Six pairs of bytes are written and read back. The port itself has its old values after each.
- `scripts/test-vice.ps1` runs the program. It only reaches `passed:` when every byte comes back. Measured with VICE 3.11 x64sc and Kick Assembler 5.25.
- The test was seen to fail on a copy that puts the value of the port in `$3FFF`.

## links
- processor port: [../io/processor-port.md](../io/processor-port.md)
- collisions: [../sprites/collisions.md](../sprites/collisions.md)

## sources
- measurement: [../scripts/test-vice.ps1](../scripts/test-vice.ps1) run against the example on this page.
- idea: codebase64.net, [RAM beneath $00 and $01](https://codebase64.net/doku.php?id=base:ram_beneath_00_and_01) — CC BY-NC-SA 4.0. The code is this repository's own.
