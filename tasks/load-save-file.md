---
type: reference
domain: tasks
granularity: recipe
verified: vice
summary: "Load and save a file with the KERNAL, check errors, and how long it takes."
keywords: [load file, save file, SETLFS, SETNAM, disk speed]
---

# Load and save a file
How to load and save a file on disk with the KERNAL, see if it went well, and know how long it takes.

## facts
- Call `SETNAM`, then `SETLFS`, and then `LOAD` or `SAVE`. If carry is set afterwards, there was an error, and A holds its number.
- The file starts with two bytes that hold the address it was saved from. `LOAD` can use that address or another one.
- The KERNAL is slow: a file of 10003 bytes, such as a Koala picture, takes 24 to 27 seconds from a 1541. That is about 400 bytes per second. For anything bigger, use a fast loader; see [../tools/irq-loaders.md](../tools/irq-loaders.md).

## lookup
| call | address | in |
|---|---:|---|
| `SETNAM` | `$FFBD` | A = length of the name, X/Y = its address |
| `SETLFS` | `$FFBA` | A = file number, X = device (8 = first drive), Y = secondary address |
| `LOAD` | `$FFD5` | A = 0, X/Y = target address when the secondary address was 0. Out: X/Y = address after the last byte |
| `SAVE` | `$FFD8` | A = zero-page address that holds the start, X/Y = address after the last byte |

| secondary address for `LOAD` | the file goes to |
|---:|---|
| 0 | the address in X/Y |
| 1 | the address in the file |

| error in A | means |
|---:|---|
| 4 | file not found |

X/Y means the low byte in X and the high byte in Y.

## examples
The whole program: [../examples/tasks/load-save-file.asm](../examples/tasks/load-save-file.asm)

The most important lines:

```kickass excerpt
.const SETLFS = $ffba
.const SETNAM = $ffbd
.const LOAD   = $ffd5
.const SAVE   = $ffd8

.const DATA   = $2000           // 10003 bytes, as long as a Koala picture
.const LENGTH = 10003
.const COPY   = $6000
// ...
// Save DATA to DATA + LENGTH - 1 as a program file. Carry set = error, number in A.
savefile: {
    lda #name_end - name
    ldx #<name
    ldy #>name
    jsr SETNAM
    lda #1                      // file number
    ldx #8                      // drive 8
    ldy #0
    jsr SETLFS
    lda #<DATA
    sta $fb
    lda #>DATA
    sta $fc
    lda #$fb                    // zero-page address that holds the start
    ldx #<DATA + LENGTH         // the first address after the data
    ldy #>DATA + LENGTH
    jmp SAVE
}

// Load it to COPY. Carry set = error, number in A. Else X/Y = the address after the last byte.
loadfile: {
    lda #name_end - name
    ldx #<name
    ldy #>name
    jsr SETNAM
    lda #1
    ldx #8
    ldy #0                      // 0 = to the address in X/Y; 1 = to the address in the file
    jsr SETLFS
    lda #0                      // 0 = load, 1 = verify
    ldx #<COPY
    ldy #>COPY
    jmp LOAD
}
.encoding "petscii_upper"
name: .text "PICTURE"
name_end:
```

## constraints
- Turn sprites off before `LOAD`. With eight on the screen it never came back: see [../drive/load-picture.md](../drive/load-picture.md).
- The KERNAL MUST be visible, and the zero page bytes it uses MUST be intact.

## verification
- Covers: saving, loading, the error and the time, with a 1541 in VICE. Real hardware has not been run.
- The program runs with an empty disk in an emulated 1541. First it loads a file that is not there, which gives error 4. Then it saves 10003 random bytes, loads them to another address and compares them. A CIA timer measured the time.
- `scripts/test-vice.ps1` runs the program. It only reaches `passed:` when every result is right. Measured with VICE 3.11 x64sc and Kick Assembler 5.25.
- A copy that saved one byte less fails the test, as it should.

## links
- make this `LOAD` fast: [../drive/fast-load.md](../drive/fast-load.md)
- load faster, while the demo runs: [../drive/irq-loader.md](../drive/irq-loader.md)
- replace a file, and ask the drive if all went well: [../game/hiscore-names.md](../game/hiscore-names.md)
- KERNAL calls: [../kernal/file-io.md](../kernal/file-io.md)
- loaders for demos: [../tools/irq-loaders.md](../tools/irq-loaders.md)
- packing: [../tools/crunchers.md](../tools/crunchers.md)

## sources
- measurement: [../scripts/test-vice.ps1](../scripts/test-vice.ps1) and [../scripts/lib/measure.asm](../scripts/lib/measure.asm), run against the example of this page.
- The code is this repository's own.
- names of the calls: [../kernal/jump-table.md](../kernal/jump-table.md)
