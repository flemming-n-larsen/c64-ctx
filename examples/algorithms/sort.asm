// Explained in algorithms/sort.md: Sort bytes: insertion, Shell and counting sort compared, 298 to 816750 cycles.
BasicUpstart2(start)
//! run: cycles=128000000

.const count = $fb              // number of bytes, 1 to 255; 0 is 256
.const item = $fc
.const place = $fd
.const list = $2000             // the bytes; each table on its own page
.const bins = $2100             // only for sort_count

* = $0810
// Insertion sort: short lists, and lists that are nearly in order
sort_insert: {
    ldx #0
    beq next
insert:
    sta list,x
    ldx place
next:
    inx
    cpx count
    beq done
    lda list,x
    cmp list-1,x
    bcs next                    // is in order already
    sta item
    stx place
move:
    lda list-1,x
    sta list,x
    dex
    beq first
    lda item
    cmp list-1,x
    bcc move
    bcs insert
first:
    lda item
    jmp insert
done:
    rts
}
sort_insert_end:

// Shell sort: the same with long steps first
sort_shell: {
    ldy #gaps_end-gaps-1
pass:
    lda gaps,y
    sta gap
    sta gap2
    eor #$ff
    clc
    adc #1                      // from1 = list - gap
    sta from1
    sta from2
    lda count                   // skip gaps that are longer than the list
    beq !+
    cmp gap
    bcc skip
    beq skip
!:  ldx gap
next:
    stx place
    lda list,x
    sta item
move:
    cmp from1: list-$100,x
    bcs insert
    lda from2: list-$100,x
    sta list,x
    txa
    sec
    sbc gap: #0
    tax
    lda item
    cpx gap2: #0
    bcs move
insert:
    sta list,x
    ldx place
    inx
    cpx count
    bne next
skip:
    dey
    bpl pass
    rts
gaps: .byte 1, 4, 10, 23, 57, 132
gaps_end:
}
sort_shell_end:

// Counting sort: count how often each value is there, then write the list again
sort_count: {
    lda #0
    tax
!:  sta bins,x
    inx
    bne !-
    ldx count
    clc
!:  dex
    ldy list,x
    lda bins,y
    adc #1
    sta bins,y
    txa
    bne !-
    tay                         // Y = place in the list, X = value
value:
    lda bins,x
    beq none
    sta item
    txa
!:  sta list,y
    iny
    dec item
    bne !-
none:
    inx
    bne value
    rts
}
sort_count_end:

// ---- test ----
.const kind = $02
.const seen = $03
.const right = $2200            // the sorted list
.errorif sort_insert_end - sort_insert != 50, "size"
.errorif sort_shell_end - sort_shell != 85, "size"
.errorif sort_count_end - sort_count != 48, "size"

.macro Try(routine, fill_list, cycles) {
    jsr fill_list
    jsr reference
    Timed(routine)
    jsr check
    Cycles(cycles, cycles)
}
.macro TryLong(routine, fill_list, cycles) {    // more than 65535 cycles: two timers
    jsr fill_list
    jsr reference
    ldx #$ff
    stx $dd04
    stx $dd05
    stx $dd06
    stx $dd07
    lda #%01010001              // timer B counts how often timer A runs out
    sta $dd0f
    lda #%00010001
    sta $dd0e
    jsr routine
    lda #0
    sta $dd0e
    lda $dd04
    ldx $dd05
    ldy $dd06
    .const left = $ffffff - cycles - OVER
    cmp #<left
    Equal()
    cpx #>left
    Equal()
    cpy #left>>16
    Equal()
    jsr check
}
.const OVER = 17                // measured with a routine of known length
start:
    TestInit()
    lda #16
    sta count
    Try(sort_insert, ordered, 298)
    Try(sort_insert, random, 2196)
    Try(sort_insert, backwards, 3433)
    Try(sort_shell, ordered, 1393)
    Try(sort_shell, random, 1960)
    Try(sort_shell, backwards, 2038)
    Try(sort_count, ordered, 6280)
    Try(sort_count, random, 6277)
    Try(sort_count, backwards, 6280)
    lda #64
    sta count
    Try(sort_insert, ordered, 1210)
    Try(sort_insert, random, 23724)
    Try(sort_insert, backwards, 52177)
    Try(sort_shell, ordered, 7929)
    Try(sort_shell, random, 13902)
    Try(sort_shell, backwards, 12261)
    Try(sort_count, ordered, 8200)
    Try(sort_count, random, 8179)
    Try(sort_count, backwards, 8200)
    lda #255
    sta count
    TryLong(sort_insert, ordered, 4839)
    TryLong(sort_insert, random, 398294)
    TryLong(sort_insert, backwards, 816750)
    TryLong(sort_shell, ordered, 44585)
    TryLong(sort_shell, random, 85376)
    TryLong(sort_shell, backwards, 67940)
    TryLong(sort_count, ordered, 15840)
    TryLong(sort_count, random, 15549)
    TryLong(sort_count, backwards, 15840)

    lda #0                      // 256, 251, 246 ... 1 random bytes
    sta count
lengths:
    jsr random
    jsr reference
    jsr sort_insert
    jsr check
    jsr random
    jsr reference
    jsr sort_shell
    jsr check
    jsr random
    jsr reference
    jsr sort_count
    jsr check
    lda count
    sec
    sbc #5
    sta count
    cmp #<-4
    beq !+
    jmp lengths
!:
    jsr test_frame
passed:                         //! pal: line=100 hits>=100
    jmp *-3

ordered:
    ldx #0
!:  txa
    sta list,x
    inx
    bne !-
    rts
backwards:
    ldx #0
!:  txa
    eor #$ff
    sta list,x
    inx
    bne !-
    rts
random:
    ldx #0
!:  jsr test_random
    sta list,x
    inx
    bne !-
    rts

reference: {                    // slow and simple: for each value, look through the list
    ldy #0
    sty seen
value:
    ldx #0
look:
    lda list,x
    cmp seen
    bne !+
    sta right,y
    iny
!:  inx
    cpx count
    bne look
    inc seen
    bne value
    rts
}
check: {
    ldx #0
!:  lda list,x
    cmp right,x
    Equal()
    inx
    cpx count
    bne !-
    rts
}

#import "measure.asm"
