---
type: reference
domain: tasks
granularity: recipe
verified: vice
summary: "Get a key with `GETIN`, wait for one, and see which key is down now."
keywords: [read keyboard, GETIN, wait for key, keyboard buffer]
---

# Read the keyboard
How to get the next key with the KERNAL, wait for a key, and see which key is held down right now.

## facts
- `GETIN` at `$FFE4` takes the next key from the keyboard buffer and returns its PETSCII code in A. If there is no key, it returns 0 at once.
- The KERNAL's interrupt reads the keyboard about 60 times a second and fills the buffer. Without that interrupt, `GETIN` gets nothing new. Read the keys directly instead.
- Most keys come only once per press. To find out if a key is held down, look at `$CB`.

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
- The program tests an empty buffer, two keys in the right order, and an empty buffer again. It puts the keys in the buffer itself. No real key was pressed.
- `scripts/test-vice.ps1` runs the program. It only reaches `passed:` when every result is right. Measured with VICE 3.11 x64sc and Kick Assembler 5.25.
- A copy with one key less in the buffer fails the test, as it should.

## links
- directly from the chip, several keys at once: [../io/keyboard-with-joysticks.md](../io/keyboard-with-joysticks.md)
- the matrix: [../charset/keyboard-matrix.md](../charset/keyboard-matrix.md)

## sources
- measurement: [../scripts/test-vice.ps1](../scripts/test-vice.ps1) and [../scripts/lib/measure.asm](../scripts/lib/measure.asm), run against the example of this page.
- The code is this repository's own.
