// Explained in drive/load-unpack.md: One picture loaded in three ways, with the time for each: not packed; packed, and
// then unpacked; and unpacked while it loads. This source makes load-unpack.d64
//! run: cycles=70000000
//! disk: load-unpack.d64

.const DISTANCE = 12            // sectors from one block to the next
.const EFFECT = 20              // the work of the interrupt in each frame, in steps of 64 cycles
.const ROUNDS = 2
.const RAW    = $5800           // the picture, not packed
.const PACKED = $c000           // the packed file
.const OUT    = $9800           // and here it is unpacked
.const SIZE   = $2740           // bytes of the picture
.const p = $f1                  // page zero, 2 bytes each
.const q = $f3

.segmentdef Main   [start=$0801]
.segmentdef Raw    [start=RAW]
.segmentdef Packed [start=PACKED]
.segmentdef Short  [start=PACKED]
.segmentdef Noise  [start=PACKED]
.disk [filename="load-unpack.d64", name="PACKING", id="LU", interleave=DISTANCE] {
    [name="DEMO", type="prg", segments="Main"],
    [name="RAW", type="prg", segments="Raw"],
    [name="PACKED", type="prg", segments="Packed"],
    [name="SHORT", type="prg", segments="Short"],
    [name="NOISE", type="prg", segments="Noise"]
}
.segment Raw                    // the same bytes that koala-to-block.asm gives to the packer
    .const kla = LoadBinary("picture.kla", BF_KOALA)
    .fill 1000, kla.getColorRam(i)
    .byte kla.getBackgroundColor()
    .fill 23, 0
    .fill 1000, kla.getScreenRam(i)
    .fill 24, 0
    .fill 8000, kla.getBitmap(i)
.segment Packed
    .import binary "picture.zx0"
.segment Short                  // the same file, but the end is missing
    .import binary "picture.zx0", 0, 1000

.segment Noise                  // 600 bytes that nobody can pack: one long piece over three blocks
    .byte $04, $50, $35         // as the packer writes it: "600 bytes follow"
    NoiseBytes()
    .byte $55, $58              // and "the end"
.macro NoiseBytes() { .fill 600, (i*i*i>>5) + i*167 }

.segment Main
BasicUpstart2(start)
* = $0810
#import "stream.asm"            // unpacks while it loads
#import "../algorithms/unzx0.asm" // unpacks what is in memory

start:
    jsr loader.install
    sei
    lda #$35
    sta $01
    lda #$7f
    sta $dc0d
    lda $dc0d
    lda #<irq
    sta $fffe
    lda #>irq
    sta $ffff
    lda #251
    sta $d012
    lda #$1b
    sta $d011
    lda #1
    sta $d01a
    sta $d019
    ldx #0
    lda #' '
!:  .for (var i = 0; i < 4; i++) sta $0400 + i*250,x
    inx
    cpx #250
    bne !-
    ldx #119
!:  lda title,x
    sta $0400 + 8*40,x
    lda title + 120,x
    sta $0400 + 11*40,x
    dex
    bpl !-
    cli

round:
    Clear(RAW)
    Time(0)                     // ---- 1: not packed ----
    ldx #<raw
    ldy #>raw
    jsr loader.load
    jsr check_carry
    Stop(0)

    Clear(OUT)
    Time(1)                     // ---- 2: load, and then unpack ----
    ldx #<packed
    ldy #>packed
    jsr loader.load
    jsr check_carry
    Stop(1)
    lda #<PACKED
    sta zx0.from
    lda #>PACKED
    sta zx0.from+1
    lda #<OUT
    sta zx0.to
    lda #>OUT
    sta zx0.to+1
    jsr zx0.unzx0
    Stop(2)
    jsr compare

    Clear(OUT)
    Time(3)                     // ---- 3: unpack while it loads ----
    Unpack(packed)
    jsr check_carry
    Stop(3)
    jsr compare
    dec rounds
    beq !+
    jmp round
!:
    ldx #<missing               // a file that is not there
    ldy #>missing
    jsr stream.load
    bcc !+
    ldx #<short                 // a file without its end
    ldy #>short
    jsr stream.load
    bcs !++
!:  jmp wrong
!:  Unpack(noise)
    jsr check_carry
    ldx #0
!:  .for (var i = 0; i < 3; i++) {
        lda OUT + i*172,x       // 0, 172 and 344: all 600 bytes
        cmp noise_bytes + i*172,x
        bne noisy
    }
    inx
    bne !-
    lda zx0_stream.to           // 600 and no more
    cmp #<(OUT + 600)
    bne noisy
    lda zx0_stream.to+1
    cmp #>(OUT + 600)
    bne noisy
    jsr print
    lda frames + 3*2            // 3 MUST be faster than 2, and 2 faster than 1
    cmp frames + 2*2
    lda frames + 3*2 + 1
    sbc frames + 2*2 + 1
    bcs wrong
    lda frames + 2*2
    cmp frames + 0*2
    lda frames + 2*2 + 1
    sbc frames + 0*2 + 1
    bcs wrong
    lda #5
    sta $d020
!:  lda $d012
    cmp #100
    bne !-
passed:                         //! pal: line=100 hits>=1
                                //! picture: images/load-unpack.png
    nop
!:  lda $d012
    cmp #100
    beq !-
    bne !--
noisy:
    jmp wrong
check_carry:
    bcs wrong
    rts
wrong:
    lda #2
    sta $d020
    jmp wrong

.macro Time(number) {
    lda since
!:  cmp since                   // begin with a new frame
    beq !-
    lda #0
    sta since
    sta since+1
}
.macro Unpack(name) {
    lda #<OUT
    sta stream.target
    lda #>OUT
    sta stream.target+1
    ldx #<name
    ldy #>name
    jsr stream.load
}
.macro Stop(number) {           // the sum of all rounds
    sei
    lda frames + number*2
    clc
    adc since
    sta frames + number*2
    lda frames + number*2 + 1
    adc since+1
    sta frames + number*2 + 1
    cli
}
.macro Clear(address) {
    lda #>address
    jsr clear
}
clear: {
    sta to+1
    ldy #>(SIZE + 255)
    ldx #0
    lda #$ee
!:  sta to: $ff00,x
    inx
    bne !-
    inc to+1
    dey
    bne !-
    rts
}
compare: {                      // is every byte right?
    lda #>RAW
    sta p+1
    lda #>OUT
    sta q+1
    ldy #0
    sty p
    sty q
!:  lda (p),y
    cmp (q),y
    bne bad
    iny
    bne !-
    inc p+1
    inc q+1
    lda p+1
    cmp #>(RAW + SIZE)
    bne !-
!:  lda (p),y
    cmp (q),y
    bne bad
    iny
    cpy #<SIZE
    bne !-
    rts
bad:
    jmp wrong
}
print: {                        // the average of the rounds, three digits
    ldx #3
next:
    txa
    asl
    tay
    lda frames+1,y
    sta high
    lda frames,y
    .for (var i = 1; i < ROUNDS; i = i*2) {
        lsr high
        ror
    }
    sta low
    lda place_low,x
    sta to
    lda place_high,x
    sta to+1
    ldy #2
digit:
    lda #0                      // number / 10, the rest is the digit
    stx old_x
    ldx #16
!:  asl low
    rol high
    rol
    cmp #10
    bcc !+
    sbc #10
    inc low
!:  dex
    bne !--
    ldx old_x
    ora #'0'
    sta to: $0500,y
    dey
    bpl digit
    dex
    bpl next
    rts
low:   .byte 0
high:  .byte 0
old_x: .byte 0
.const LINES = List().add(9, 10, 11, 13)
place_low:  .fill 4, <($0400 + LINES.get(i)*40 + 33)
place_high: .fill 4, >($0400 + LINES.get(i)*40 + 33)
}
irq:
    pha
    txa
    pha
    lda #1
    sta $d019
    inc since
    bne !+
    inc since+1
!:  ldx effect                  // the effect of a demo, here only its time
    beq !+
wait:
    .fill 29, NOP
    dex
    bne wait
!:  pla
    tax
    pla
    rti
effect: .byte EFFECT
since:  .word 0
frames: .fill 4*2, 0
rounds: .byte ROUNDS
.encoding "petscii_upper"
.macro Name(text) {
    .text text
    .fill 16 - text.size(), $a0
}
noise_bytes: NoiseBytes()
raw:     Name("RAW")
packed:  Name("PACKED")
missing: Name("NOTHING")
short:   Name("SHORT")
noise:   Name("NOISE")
.encoding "screencode_upper"
title:  .text "   10 KB PICTURE                FRAMES  "
        .text "   NOT PACKED                           "
        .text "   PACKED: LOAD                         "
        .text "           LOAD AND THEN UNPACK         "
        .text "                                        "
        .text "   UNPACK WHILE IT LOADS                "
