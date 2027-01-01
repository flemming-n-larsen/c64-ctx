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
The whole program: [../examples/tasks/read-keyboard.asm](../examples/tasks/read-keyboard.asm)

The most important lines:

```kickass excerpt
.const GETIN = $ffe4
.const STOP  = $ffe1
// ...
// Wait for a key: PETSCII code in A
waitkey: {
    jsr GETIN
    beq waitkey                 // 0 = no key
    rts
}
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
- measurement: [../scripts/test-vice.ps1](../scripts/test-vice.ps1) and [../scripts/lib/measure.asm](../scripts/lib/measure.asm), run against the example of this page.
- The code is this repository's own.
