---
type: reference
domain: tasks
granularity: recipe
verified: vice
summary: "Get a key with `GETIN`, wait for one, and see which key is down now."
keywords: [read keyboard, GETIN, wait for key, keyboard buffer]
---

## facts
- `GETIN` at `$FFE4` returns the next key from the keyboard buffer as PETSCII in A, or 0 at once if there is none.
- The KERNAL's interrupt reads the keyboard about 60 times a second and fills the buffer. Without that interrupt, `GETIN` gets nothing new; read the keys directly instead.
- Most keys come once per press. To know if a key is held down, look at `$CB`.

## lookup
| address | holds |
|---:|---|
| `$0277`–`$0280` | keyboard buffer, 10 keys |
| `$C6` | number of keys in the buffer; write 0 to empty it |
| `$CB` | the key that is down now, as a number in the keyboard matrix; 64 = none |
| `$FFE4` | `GETIN` |
| `$FFE1` | `STOP`: zero flag is set when the STOP key is down |

## examples
The routines stand first. Everything after `// ---- test ----` is only the test.

```kickass
BasicUpstart2(start)
//! run: cycles=7000000

.const GETIN = $ffe4
.const STOP  = $ffe1

* = $0810
// Wait for a key: PETSCII code in A
waitkey: {
    jsr GETIN
    beq waitkey                 // 0 = no key
    rts
}

// ---- test ----
start:
    jsr GETIN                   // empty the buffer
    bne start
    jsr GETIN
    cmp #0                      // no key: 0, at once
    Equal()
    lda $cb                     // the key that is down now: 64 = none
    cmp #64
    Equal()
    jsr STOP                    // the STOP key is not down
    bne !+
    Fail()
!:  lda #'A'                    // as if A and then RETURN were pressed
    sta $0277                   // the keyboard buffer, 10 bytes
    lda #13
    sta $0278
    lda #2
    sta $c6                     // number of keys in it
    ldx #$12
    ldy #$34
    jsr waitkey
    cmp #$41
    Equal()
    lda $c6
    cmp #1
    Equal()
    jsr waitkey
    cmp #13
    Equal()
    jsr GETIN
    cmp #0
    Equal()
    TestInit()
    jsr test_frame
passed:                         //! pal: line=100 hits>=100
    jmp *-3

#import "measure.asm"
```

## constraints
- The KERNAL MUST be visible, and its interrupt MUST run.
- Do not trust X and Y after `GETIN`.
- A joystick in port 1 looks like key presses. For games, use the direct way in [../io/keyboard-with-joysticks.md](../io/keyboard-with-joysticks.md).

## verification
- Covers: the results of every step, in VICE. Real hardware has not been run.
- Empty buffer, two keys in the buffer in the right order, and an empty buffer again. The keys are put in the buffer by the program; no real key was pressed.
- `scripts/test-vice.ps1` runs the program. It only reaches `passed:` when every result is right. Measured with VICE 3.11 x64sc and Kick Assembler 5.25.
- The test was seen to fail on a copy with one key less in the buffer.

## links
- directly from the chip, several keys at once: [../io/keyboard-with-joysticks.md](../io/keyboard-with-joysticks.md)
- the matrix: [../charset/keyboard-matrix.md](../charset/keyboard-matrix.md)

## sources
- measurement: [../scripts/test-vice.ps1](../scripts/test-vice.ps1) and [../scripts/lib/measure.asm](../scripts/lib/measure.asm), run against the example on this page.
- The code is this repository's own.
