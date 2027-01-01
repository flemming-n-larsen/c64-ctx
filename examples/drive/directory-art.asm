// Explained in drive/directory-art.md: PETSCII art in the directory of three disks, marked [1/3], [2/3] and [3/3].
// This source makes directory-art-1.d64 to directory-art-3.d64. The program types LOAD"$",8 and LIST by itself
//! run: cycles=60000000
//! disk: directory-art-1.d64

// ---- the art: 16 characters in each line ----
.encoding "petscii_upper"
.function Title(number) .return "C64 ATLAS  [" + number + "/3]"
.function Number(number) .return @"\$dd  DISK [" + number + @"/3]  \$dd"
.const TOP    = @"\$d5\$c0\$c0\$c0\$c0\$c0\$c0\$c0\$c0\$c0\$c0\$c0\$c0\$c0\$c0\$c9"
.const NAME   = @"\$dd  C64  ATLAS  \$dd"
.const MIDDLE = @"\$ab\$c0\$c0\$c0\$c0\$c0\$c0\$c0\$c0\$c0\$c0\$c0\$c0\$c0\$c0\$b3"
.const CARDS  = @"\$dd  \$c1\$d3\$d8\$da  \$c1\$d3\$d8\$da  \$dd"
.const WAVE   = @"\$dd \$a4\$af\$b9\$a2\$b9\$af\$a4\$af\$b9\$a2\$b9\$af \$dd"
.const BOTTOM = @"\$ca\$c0\$c0\$c0\$c0\$c0\$c0\$c0\$c0\$c0\$c0\$c0\$c0\$c0\$c0\$cb"

.segmentdef Main  [start=$0801]
.segmentdef Part2 [start=$4000]
.segmentdef Part3 [start=$4000]
.disk [filename="directory-art-1.d64", name=Title(1), id=" 2027"] {
    [name=TOP,       type="del"],
    [name=NAME,      type="del"],
    [name=MIDDLE,    type="del"],
    [name=Number(1), type="prg", segments="Main"],  // the first program: LOAD"*",8,1 finds it
    [name=CARDS,     type="del"],
    [name=WAVE,      type="del"],
    [name=BOTTOM,    type="del"]
}
.disk [filename="directory-art-2.d64", name=Title(2), id=" 2027"] {
    [name=TOP,       type="del"],
    [name=NAME,      type="del"],
    [name=MIDDLE,    type="del"],
    [name=Number(2), type="del"],
    [name=CARDS,     type="del"],
    [name=WAVE,      type="del"],
    [name=BOTTOM,    type="del"],
    [name="PART 2",  type="prg", hide, segments="Part2"]    // on the disk, but not in the directory
}
.disk [filename="directory-art-3.d64", name=Title(3), id=" 2027"] {
    [name=TOP,       type="del"],
    [name=NAME,      type="del"],
    [name=MIDDLE,    type="del"],
    [name=Number(3), type="del"],
    [name=CARDS,     type="del"],
    [name=WAVE,      type="del"],
    [name=BOTTOM,    type="del"],
    [name="PART 3",  type="prg", hide, segments="Part3"]
}
.segment Part2
    .fill 1000, i
.segment Part3
    .fill 1000, i

// ---- the program: shows the directory of each disk, and checks it ----
.const LINES = 8                // the title and seven lines
.const ROW   = 7                // the title is on this line of the screen
.segment Main
BasicUpstart2(start)
start:                          // the directory is loaded to $0801, so the program goes away from there
    ldx #0
!:  .for (var i = 0; i < 4; i++) {
        lda code + i*256,x
        sta $c000 + i*256,x
    }
    inx
    bne !-
    sei
    lda #<irq
    sta $0314
    lda #>irq
    sta $0315
    cli
    rts
code:
.pseudopc $c000 {
irq:
    lda pause                   // after a change, give the drive time to see the new disk
    beq !+
    dec pause
    jmp $ea31
!:  lda $c6                     // the next key, when the last one has been taken
    bne compare
    ldx key
    lda keys,x
    beq compare
    sta $0277
    inc $c6
    inc key
compare:
    ldx #15
!:  .for (var i = 0; i < LINES; i++) {
        lda $0400 + (ROW + i)*40 + (i == 0 ? 3 : 6),x
        cmp expected + i*16,x
        bne not_yet
    }
    dex
    bpl !-
    ldx disk
    inc disk
    dex
    bmi shown_1
    beq shown_2
!:  lda $d012                   // all three are right
    cmp #100
    bne !-
passed:                         //! pal: line=100 hits>=1
                                //! picture: images/directory-art.png
    nop
    dec disk
    lda #5
    sta $d020
not_yet:
    jmp $ea31
shown_1:                        //! insert: directory-art-2.d64
    nop
    jmp next
shown_2:                        //! insert: directory-art-3.d64
    nop
next:
    inc expected + 12           // the next number in the title
    inc expected + 4*16 + 9     // and in the art
    lda #200
    sta pause
    lda #0
    sta key                     // and all keys again
    jmp $ea31
key:  .byte 0
pause: .byte 0
disk: .byte 0
keys: .byte 147
      .text @"LOAD\$22$\$22,8"
      .byte 13
      .text "LIST"
      .byte 13, 0
expected:
    Screen(Title(1), $80)       // the title is reversed
    Screen(TOP, 0)
    Screen(NAME, 0)
    Screen(MIDDLE, 0)
    Screen(Number(1), 0)
    Screen(CARDS, 0)
    Screen(WAVE, 0)
    Screen(BOTTOM, 0)
}
.macro Screen(text, reverse) {  // from PETSCII to screen codes
    .encoding "petscii_upper"
    .for (var i = 0; i < text.size(); i++) {
        .var c = text.charAt(i).number() & 255
        .byte (c < $40 ? c : c < $60 ? c - $40 : c < $80 ? c - $20 : c < $c0 ? c - $40 : c - $80) | reverse
    }
}
