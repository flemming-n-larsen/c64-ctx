---
type: reference
domain: game
granularity: recipe
verified: vice
summary: "Names in the high score table with the joystick, and the table on disk."
keywords: [high score, enter name, initials, save scores, scratch file, drive status, file exists]
---

# Names in the high score table
Let the player enter a name of three letters with the joystick, and keep the high score table on disk.

## facts
- Call `enter` once per frame. It remembers the joystick from the last frame and only counts what is newly pressed. So one push gives one letter, however long the player holds it.
- The letters go in a circle: space, A to Z, and space again.
- The first time, there is no file. `LOAD` then comes back with carry set and error 4, and the table in the program is still there.
- **`SAVE` does not replace a file.** If there is an old file with the same name, nothing is saved, and `SAVE` still comes back without an error. Only the drive knows: its status is 63, "file exists".
- So remove the old file first, with the command `S0:name`. Then save, and ask the drive for its status. Status 0 means that all went well.

## lookup
| routine | does | in | out | bytes | cycles |
|---|---|---|---|---:|---:|
| `enter` | one frame of entering a name of 3 letters | A = joystick, 1 = pressed: bit 0 up, 1 down, 4 fire. X = place | carry set = finished | 99 | 51–75 |

Bytes include `RTS`. Cycles do not include `JSR` and `RTS`, which take 12 together, and there are no bad lines.

| routine | does | out |
|---|---|---|
| `load_table` | the table from the file `SCORES` | carry set = no file or no drive; the old table is kept |
| `save_table` | remove the old file, save, ask the drive | A = status of the drive |
| `drive_status` | read the two digits from channel 15 | A = its number |

| status | means |
|---:|---|
| 0 | all is well |
| 26 | the disk is write protected |
| 63 | the file exists |
| 67 | no block at all is free |
| 72 | the disk ran full while saving |
| 21 | no disk in the drive |

## examples
The whole program: [../examples/game/hiscore-names.asm](../examples/game/hiscore-names.asm)

The most important lines:

```kickass excerpt
// Save the table: the old file goes first. Out: A = number from the drive, 0 = all is well.
save_table: {
    lda #15                     // command channel: S0:SCORES removes the file
    ldx #8
    ldy #15
    jsr SETLFS
    lda #file_end - command
    ldx #<command
    ldy #>command
    jsr SETNAM
    jsr OPEN
    lda #15
    jsr CLOSE
}
save_only: {
    lda #file_end - file
    ldx #<file
    ldy #>file
    jsr SETNAM
    lda #1
    ldx #8
    ldy #0
    jsr SETLFS
    lda #<table
    sta $fb
    lda #>table
    sta $fc
    lda #$fb
    ldx #<table_end
    ldy #>table_end
    jsr SAVE
    bcs !+                      // no drive
}
```

## constraints
- The joystick gives 0 for pressed, and `enter` needs 1. Turn the bits round first: `LDA $DC00`, `EOR #$FF`, `AND #$1F`.
- The KERNAL MUST be visible, and its interrupts and zero page MUST be as after power on. Music and raster effects stop while the disk works.
- Between removing the old file and saving the new one, there is no table on the disk. To be safe, save under a new name, remove the old file, and rename the new one.
- The letters are in PETSCII here. To show them on the screen, `AND #$3F` turns them into screen codes.
- The file is 32 bytes, but takes a whole block of 254.

## verification
- Covers: the results and cycles of every routine on the page, in VICE. Real hardware has not been run.
- The program runs with an emulated 1541 and an empty disk. It loads when there is no file, and then saves. It enters a name with 17 frames of joystick, compared letter by letter. `SAVE` over the old file gives 63, and then it removes the file and saves. At the end it clears the table, loads it and compares.
- Status 21, 26, 67 and 72 were read once by hand, with no disk, a write protected disk, 0 free blocks, and a file longer than the free blocks. The test does not repeat this.
- `scripts/test-vice.ps1` runs the program. It only reaches `passed:` when every result, cycle number and size is right. Measured with VICE 3.11 x64sc and Kick Assembler 5.25.
- A copy that counts a held joystick again fails the test, as it should.

## links
- the place in the table: [hiscore.md](hiscore.md)
- files with the KERNAL: [../tasks/load-save-file.md](../tasks/load-save-file.md)
- joystick: [../io/joystick.md](../io/joystick.md)

## sources
- measurement: [../scripts/test-vice.ps1](../scripts/test-vice.ps1) and [../scripts/lib/measure.asm](../scripts/lib/measure.asm), run against the example of this page.
- The code is this repository's own.
