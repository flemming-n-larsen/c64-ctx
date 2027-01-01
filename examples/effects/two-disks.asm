// Explained in effects/two-disks.md: The demo of multi-part.asm on two disks. It asks for the other disk while the music
// goes on, and finds out by itself when it is in the drive. This source makes two-disks-1.d64 and two-disks-2.d64
#define TWO_DISKS
//! run: cycles=90000000
//! disk: two-disks-1.d64

#import "multi-part.asm"        // the base and the four parts

.segmentdef Ask [start=$4000]   // stays in memory: it is needed for both changes

.disk [filename="two-disks-1.d64", name="C64 ATLAS 1", id="A1", interleave=DISTANCE] {
    [name="DEMO", type="prg", segments="Base"],
    [name="PART 1", type="prg", segments="Part1"],
    [name="PART 2", type="prg", segments="Part2"],
    [name="ASK", type="prg", segments="Ask"]
}
.disk [filename="two-disks-2.d64", name="C64 ATLAS 2", id="A2", interleave=DISTANCE] {
    [name="PART 3", type="prg", segments="Part3"],
    [name="PICTURE", type="prg", segments="Picture"],
    [name="PART 4", type="prg", segments="Part4"]
}

// ---- the script ----
.segment Base
start:
    jsr loader.install
    jsr setup
    Load(name1)
    Start($2000)
    Load(name2)
    Load(name_ask)
    Until(300)
    jsr $2000 + LEAVE
again:
    Start($3000)
    Until(300)
    jsr $3000 + LEAVE
    Ask("2", name3)             // part 3 is only on disk 2
    Load(name_picture)
    Unpack(COLORS)
    jsr $4000 + LEAVE
    Start($2000)
    Load(name4)
    Until(300)
    jsr $2000 + LEAVE
    Start($3000)
    Until(300)
    jsr $3000 + LEAVE
    Ask("1", name1)             // and part 1 only on disk 1
    jsr $4000 + LEAVE
    Start($2000)
    Load(name2)
    Until(300)
    jsr $2000 + LEAVE
    jsr test
both_changed:                   //! pal: line=100 hits>=1
    jmp again

// Ask for a disk, and try to load a file that is only there, until it works
.macro Ask(number, name) {
    lda #number.charAt(0)
    sta ask.number
    Start($4000)
    lda #0
    sta tries
try:
    jsr test_insert
    ldx #<name
    ldy #>name
    jsr loader.load
    bcc found
    lda #25                     // not found, or no disk: again in half a second
    jsr wait
    jmp try
found:
}
name_ask: .encoding "petscii_upper"
    Name("ASK")
.encoding "screencode_upper"

// ---- the part that asks ----
.segment Ask
ask: {
    jmp init
    jmp each
    jmp fade_out
.label DISK = $0340             // the sprite
init:
    ldx #39
!:  lda text,x
    sta SCREEN + 15*40,x
    lda text + 40,x
    sta SCREEN + 18*40,x
    dex
    bpl !-
    ldx #62
!:  lda picture,x
    sta DISK,x
    dex
    bpl !-
    lda #DISK/64
    sta SCREEN + $3f8
    lda #160
    sta $d000
    lda #1
    sta $d015
    sta $d017                   // twice as large
    sta $d01d
    rts
each:
    lda shown + LIGHT_BLUE
    sta $d027
    lda frame                   // the disk goes slowly up and down
    and #63
    tax
    lda wave,x
    sta $d001
    jsr wash
    ldx #39
!:  lda washed,x
    sta $d800 + 15*40,x
    lda shown + LIGHT_GRAY
    sta $d800 + 18*40,x
    dex
    bpl !-
    rts
text:   .text "          PLEASE PUT IN DISK "
number: .text "2          "
        .text "       THE DEMO GOES ON BY ITSELF       "
wave:   .fill 64, round(100 + 8*sin(toRadians(i*360/64)))
picture:
    .for (var y = 0; y < 21; y++) {
        .var bits = 0
        .for (var x = 0; x < 24; x++) {
            .var on = x > 1 && x < 22 && y < 20
            .var r = (x - 11.5)*(x - 11.5) + (y - 9.5)*(y - 9.5)
            .if (r < 9) .eval on = false                                        // the hole in the middle
            .if (x > 10 && x < 13 && y > 13 && y < 18) .eval on = false         // where the head reads
            .if (x > 19 && y > 3 && y < 6) .eval on = false                     // the notch
            .if (x > 3 && x < 14 && y > 0 && y < 5 && y != 2) .eval on = y == 1 || y == 4 || x == 4 || x == 13      // the label
            .eval bits = bits*2 + (on ? 1 : 0)
        }
        .byte bits >> 16, (bits >> 8) & 255, bits & 255
    }
}

// ---- test: change the disk after a few tries that failed ----
.segment Base
test_insert: {                  //! picture: images/two-disks.png cycles=29000000
    inc tries
    lda tries
    cmp #4
    bne !+
    lda ask.number
    cmp #'2'
    bne disk_1
    jsr insert_2
    rts
disk_1:
    jsr insert_1
!:  rts
}
tries: .byte 0
insert_1: rts                   //! insert: two-disks-1.d64
insert_2: rts                   //! insert: two-disks-2.d64
