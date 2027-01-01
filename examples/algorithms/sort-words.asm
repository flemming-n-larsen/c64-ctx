// Explained in algorithms/sort-words.md: Sort 16-bit numbers with Shell sort: 97 bytes, 4142 cycles for 16, 158634 for 255.
BasicUpstart2(start)
//! run: cycles=7000000

.const count = $f9              // number of words, 1 to 255; 0 is 256
.const gap = $fa
.const pass = $fb
.const place = $fc
.const item = $fd               // two bytes
.const low = $8000              // low bytes and high bytes, each on its own page
.const high = $8100

* = $0810
// Shell sort of 16-bit numbers without sign
sort_words: {
    lda #gaps_end - gaps - 1
    sta pass
nextpass:
    ldx pass
    lda gaps,x
    sta gap
    tax
    lda count                   // skip gaps that are longer than the list
    beq next
    cmp gap
    bcc skip
    beq skip
next:                           // X = the next number to put in place
    stx place
    lda low,x
    sta item
    lda high,x
    sta item+1
move:
    txa
    sec
    sbc gap
    bcc insert                  // nothing is before this one
    tay
    lda item
    cmp low,y
    lda item+1
    sbc high,y
    bcs insert                  // the one before is not higher
    lda low,y                   // move it up
    sta low,x
    lda high,y
    sta high,x
    tya
    tax
    bcc move                    // always
insert:
    lda item
    sta low,x
    lda item+1
    sta high,x
    ldx place
    inx
    cpx count
    bne next
skip:
    dec pass
    bpl nextpass
    rts
gaps: .byte 1, 4, 10, 23, 57, 132
gaps_end:
}
sort_words_end:

// ---- test: three kinds of lists with three lengths, compared with the assembler's own sort ----
.errorif sort_words_end - sort_words != 97, "size"
.macro Try(numbers, cycles) {
    .const sorted = List().addAll(numbers).sort()
    .const long = cycles > 65000
    jmp go
.align $100
a:  .fill numbers.size(), <numbers.get(i)
.align $100
b:  .fill numbers.size(), >numbers.get(i)
.align $100
c:  .fill numbers.size(), <sorted.get(i)
.align $100
d:  .fill numbers.size(), >sorted.get(i)
go: ldx #0
!:  lda a,x
    sta low,x
    lda b,x
    sta high,x
    inx
    bne !-
    lda #<numbers.size()
    sta count
    .if (long) {                // more than 65535 cycles: two timers
        ldx #$ff
        stx $dd04
        stx $dd05
        stx $dd06
        stx $dd07
        lda #%01010001          // timer B counts how often timer A runs out
        sta $dd0f
        lda #%00010001
        sta $dd0e
        jsr sort_words
        lda #0
        sta $dd0e
        lda $dd04
        sta left
        lda $dd05
        sta left+1
        lda $dd06
        sta left+2
    } else {
        Timed(sort_words)
    }
    ldx #0
!:  lda c,x
    cmp low,x
    Equal()
    lda d,x
    cmp high,x
    Equal()
    inx
    cpx #<numbers.size()
    bne !-
    .if (long) {
        .for (var b = 0; b < 3; b++) {
            lda left + b
            cmp #mod(floor(($ffffff - cycles - OVER) / pow(256, b)), 256)
            Equal()
        }
    } else {
        Cycles(cycles, cycles)
    }
}
.const OVER = 17                // measured with a routine of known length
left: .byte 0, 0, 0
.function up(n) {
    .var l = List()
    .for (var i = 0; i < n; i++) .eval l.add(i * 250 + 7)
    .return l
}
.function down(n) {
    .return up(n).reverse()
}
.function random(n) {
    .var l = List()
    .var r = 4711
    .for (var i = 0; i < n; i++) {
        .eval r = mod(r * 69069 + 12345, 4294967296)
        .eval l.add(floor(r / 65536))
    }
    .return l
}
start:
    TestInit()
    Try(up(16), 2566)
    Try(random(16), 4142)
    Try(down(16), 3548)
    Try(up(64), 16390)
    Try(random(64), 26634)
    Try(down(64), 23094)
    Try(up(255), 94006)
    Try(random(255), 158634)
    Try(down(255), 130006)
    Try(random(1), 192)
    Try(random(256), 158648)
    jsr test_frame
passed:                         //! pal: line=100 hits>=100
    jmp *-3

#import "measure.asm"
