---
type: reference
domain: io
granularity: recipe
verified: vice
summary: "Keyboard players together with one or two joysticks: safe keys and a tested read routine."
keywords: [keyboard and joystick, three players, extra buttons, ghost keys, key conflict, multiplayer]
---

# Keyboard players together with joysticks
Two joysticks and a third player on the keyboard can play at the same time, if the keys are chosen well. Here you can see which keys are safe, what goes wrong with others, and a routine that reads all three players.

## facts
- Both joysticks share the CIA1 chip with the keyboard. Port 1 uses the lines of `$DC01`, where keys are read. Port 2 uses the lines of `$DC00`, which select a keyboard row.
- **Port 1 disturbs the keyboard.** A direction or the fire button looks like keys that nobody pressed.
- **Port 2 disturbs it less.** It makes no keys by itself. But it can make a held key look like another key in the same `$DC01` column.
- A held key can also connect the two ports, so that one joystick shows up on the other.
- A joystick uses only 5 of the 8 lines of its port. Nine keys are on the lines that no joystick uses. They work at any time together with both joysticks.

## lookup — the nine safe keys
| `$DC00` bit cleared | `$DC01` bit 5 | bit 6 | bit 7 |
|---|---|---|---|
| 5 (`$DF`) | `:` | `@` | `,` |
| 6 (`$BF`) | `=` | `↑` | `/` |
| 7 (`$7F`) | `C=` | `Q` | `RUN/STOP` |

If three held keys are corners of a rectangle in this table, the fourth corner looks pressed too. You can choose five keys so that this never matters. This set is easy to reach:

| key | player 3 |
|---|---|
| `@` | up |
| `/` | down |
| `:` | left |
| `=` | right |
| `C=` | fire |

## lookup — wrong readings with random joystick movement
| keys in the game | joysticks | keys read wrong | joystick read wrong |
|---|---|---:|---:|
| the five keys above | both | 0 of 160 | 0 of 160 |
| `A` `S` `W` `SPACE` | port 2 only | 0 of 128 | 0 of 128 |
| `W` `A` `S` `D` | port 2 only | 17 of 128 | 10 of 128 |
| `A` `S` `W` `SPACE` | port 1 only | 50 of 128 | 10 of 128 |
| `A` `S` `W` `SPACE` | both | 35 of 80 | port 1: 16, port 2: 11 |
| the five keys above + `Q` + `RUN/STOP` | none | 54 of 128 | — |

With one joystick, use port 2, and choose keys from different `$DC01` columns. `A` and `D` share a column, so `WASD` fails.

## constraints
- Two joysticks and one keyboard player work at full speed: every direction and fire can be read in every frame. The routine takes 144 cycles, less than 1% of a PAL frame.
- A second keyboard player cannot get a full set of safe keys. Seven safe keys already give wrong readings.
- You can also use up to five of the safe keys as extra buttons for joystick players, as long as no four of them are the corners of a rectangle in the table.
- Other keys held at the same time can still disturb the reading.
- Before you read the joysticks, write `$FF` to `$DC00` so that no keyboard row is selected.

## examples
The whole program: [../examples/io/keyboard-with-joysticks.asm](../examples/io/keyboard-with-joysticks.asm)

The most important lines:

```kickass excerpt
frame:
    lda #248
!:  cmp $d012
    bne !-
read:
    lda #$ff                    // no keyboard row selected: only the joysticks answer
    sta $dc00
    lda $dc01
    ora #$e0
    sta joy1
    lda $dc00
    ora #$e0
    sta joy2
    lda #%11011111              // the three keyboard rows no joystick touches
    sta $dc00
    lda $dc01
    sta row5
    lda #%10111111
    sta $dc00
    lda $dc01
    sta row6
    lda #%01111111
    sta $dc00
    lda $dc01
    sta row7
    lda #$ff
    sta joy3
    key(row7, $20)              // C=   fire
    key(row6, $20)              // =    right
    key(row5, $20)              // :    left
    key(row6, $80)              // /    down
    key(row5, $40)              // @    up
done:
!:  lda $d012                   // the game runs here
    cmp #248
    beq !-
    jmp frame

.macro key(row, bit) {          // C = 1 when the key is up
    lda row
    and #bit
    cmp #bit
    rol joy3
}
```

## verification
- Covers: PAL in VICE. Real hardware has not been run.
- `scripts/test-vice.ps1` assembles and runs the example, and checks how long the reading takes. Measured with VICE 3.11 x64sc and Kick Assembler 5.25.
- The table and the routine were tested by sending key presses to the VICE window, for two joysticks and the keys at the same time. All 32 combinations of the five keys were run, with random joystick positions. The routine gave the right value for all three players in 408 of 408 cases. The test script does not repeat this.
- A copy with one `NOP` more in the routine fails the test, as it should.
- VICE follows every connection made by held keys and joysticks. Its notes say that the rules were checked against tests on one real C64.

## links
- joystick ports: [joystick.md](joystick.md)
- CIA1: [cia1.md](cia1.md)

## sources
- measurement: [../scripts/test-vice.ps1](../scripts/test-vice.ps1) run against the example of this page. The code is this repository's own.
- VICE: [c64cia1.c](https://svn.code.sf.net/p/vice-emu/code/trunk/vice/src/c64/c64cia1.c) and the notes on [CIA port tests](https://svn.code.sf.net/p/vice-emu/code/testprogs/CIA/ciaports/readme.txt)
- key positions: [../charset/keyboard-matrix.md](../charset/keyboard-matrix.md)
