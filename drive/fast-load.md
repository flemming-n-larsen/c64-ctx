---
type: reference
domain: drive
granularity: recipe
verified: vice
summary: "Make the normal LOAD fast from BASIC and machine code, through the vector at $0330."
keywords: [fast LOAD, fastload, ILOAD, LOAD vector, turbo, cartridge, tape speed]
---

# Make the normal LOAD fast
After this program has run once, `LOAD"GAME",8,1` in BASIC and `LOAD` in the KERNAL use a fast loader. If you write your own program and want to load beside an effect, use [irq-loader.md](irq-loader.md) instead.

## facts
- `LOAD` in the KERNAL jumps through the address in `$0330`/`$0331`. If you put your own address there, every `LOAD` comes to you first.
- The routine keeps the jobs it can do and hands the rest to the old address. So the directory, tape, verify and unknown drives work as before.
- For each `LOAD` it sends a program of 343 bytes to the drive, which finds the file and sends it two bits at a time. When the file is done, the drive goes back to its DOS. `SAVE` and all commands can be used between two loads.
- The program is sent with the slow routines of the KERNAL, which takes about a second. Short files therefore gain less than long ones.
- `*` and `?` in a name work.

## lookup
### Time to load 4 KB, PAL
| how | seconds | bytes per second |
|---|---:|---:|
| tape, KERNAL | 108 | 38 |
| 1541, KERNAL | 10.6 | 386 |
| 1541, this fast `LOAD` | 3.95 | 1,040 |
| 1541, [loader that stays in the drive](irq-loader.md) | 2.8 | 1,460 |

The tape stores everything twice. Its time begins with `LOAD` and includes the lead-in tones and the pause after `FOUND`.

### When the normal LOAD is used
| case | how the routine sees it |
|---|---|
| verify | A is not 0 |
| tape, device below 8 | `$BA` |
| directory, or a name with `:` | `$` or `:` in the name |
| the drive is not a 1541 or 1541-II | the four bytes at `$E5C4` in the drive are not `154` and `1` + `$80` |
| another drive or a printer is on the bus | it answers to `LISTEN` |
| VIC bank other than 0 | bits 0 and 1 of `$DD00` |

### What LOAD finds and gives back
| address | what |
|---:|---|
| `$B7`, `$BB`/`$BC` | length and address of the name |
| `$B9` | secondary address: 0 = load to the address in `$C3`/`$C4` |
| `$BA` | device |
| `$AE`/`$AF`, X/Y | address after the last byte |
| `$90` | `$40`: end of the file |
| carry and A | set and the error number: 4 = not found |

## examples
The whole program: [../examples/drive/fast-load.asm](../examples/drive/fast-load.asm). For a version to use, put `jsr setup` and `rts` right after `start:` and delete the test. It is then loaded and started like a BASIC program, and stays at `$C000`.

```kickass excerpt
install: {
    lda ILOAD+1
    cmp #>fastload
    beq done                    // on already
    sta normal+1
    lda ILOAD
    sta normal
    lda #<fastload
    sta ILOAD
    lda #>fastload
    sta ILOAD+1
done:
    rts
}
normal: .word 0
```

What it does not do itself goes to the old address:

```kickass excerpt
slow:
    lda verify
    jmp (normal)
```

## constraints
- The routine takes `$C000`–`$C3B4`. Files and programs MUST NOT use this memory.
- RUN/STOP with RESTORE sets the vector back. `SYS 49152` switches the fast `LOAD` on again.
- RUN/STOP does not stop a load.
- A program that loads its own fast loader, or calls `$F4A5` in the ROM directly, does not use the vector.
- While it loads, no interrupt may write to `$DD00`.
- Only files of type PRG are found.

## verification
- Covers: the fast and the normal way, in VICE with a 1541. Real hardware has not been run.
- The test saves 4 KB, loads it with the KERNAL and then with the fast `LOAD`: by name, as `O*`, and as `?NE` to another address. Every byte and the end address are compared. A missing file must give error 4, and the directory must still load.
- Typed in BASIC: a missing file, `LOAD`, `SAVE`, `LOAD` with `*`, `LOAD` of the saved file, and `RUN`.
- With a 1541-II it is as fast. With a 1571, a 1581 or a second drive, all loads went the normal way and were right.
- Files with errors on the disk have not been tested.
- The tape was a `.tap` file in the format of the KERNAL with 4 KB of data, loaded in VICE.
- `scripts/test-vice.ps1` runs the program. It only reaches `passed:` when all this is right, and the fast `LOAD` takes less than 4.3 seconds. Measured with VICE 3.11 x64sc and Kick Assembler 5.25.
- A copy that waits only 8 cycles before the first reading fails the test, as it should.

## links
- how the bits are sent: [fast-transfer.md](fast-transfer.md)
- load while the demo runs: [irq-loader.md](irq-loader.md)
- `LOAD` and its errors: [../tasks/load-save-file.md](../tasks/load-save-file.md)
- send a program to the drive: [own-code.md](own-code.md)

## sources
- measurement: [../scripts/test-vice.ps1](../scripts/test-vice.ps1) run against the example of this page.
- The code is this repository's own.
