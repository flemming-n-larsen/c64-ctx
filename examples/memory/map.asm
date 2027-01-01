// Explained in memory/map.md: The whole address space: what is where after power on, mirrors, and the start values.
BasicUpstart2(start)
//! run: cycles=7000000

// address and value
.var defaults = List().add(
    $0000,$2f, $0001,$37, $002b,$01, $002c,$08, $0037,$00, $0038,$a0, $0288,$04,
    $0281,$00, $0282,$08, $0283,$00, $0284,$a0, $0800,$00,
    $0314,$31, $0315,$ea, $0316,$66, $0317,$fe, $0318,$47, $0319,$fe,
    $fffa,$43, $fffb,$fe, $fffc,$e2, $fffd,$fc, $fffe,$48, $ffff,$ff)
.const count = defaults.size() / 2

* = $0810
start:
    ldx #count - 1              // the values after power on, two bytes each
!:  lda where,x
    sta from
    lda wherehi,x
    sta from+1
    lda from: $ffff
    cmp value,x
    Equal()
    dex
    bpl !-
    sei

    ldx #0                      // VIC-II: 16 copies, every 64 bytes
vic:
    stx $d020
mirror1:
    lda $d020
    and #15
    sta now
    txa
    and #15
    cmp now
    Equal()
    lda mirror1+1
    clc
    adc #$40
    sta mirror1+1
    lda mirror1+2
    adc #0
    sta mirror1+2
    inx
    cmp #$d4
    bne vic
    cpx #16
    Equal()

    ldx #$2f                    // the holes behind the last register read $ff
!:  lda $d000,x
    cmp #$ff
    Equal()
    inx
    cpx #$40
    bne !-

    ldx #0                      // SID: 32 copies, every 32 bytes. Voice 3 is stopped and started.
    lda #$ff
    sta $d40f
sid:
    lda #$28                    // sawtooth with the test bit: the waveform stands at 0
mirror2:
    sta $d412
    lda $d41b
    cmp #0
    Equal()
    lda #$20                    // sawtooth
    sta $d412
    ldy #40
!:  dey
    bne !-
mirror3:
    lda $d41b
    bne !+
    Fail()
!:  lda mirror2+1
    clc
    adc #$20
    sta mirror2+1
    lda mirror3+1
    clc
    adc #$20
    sta mirror3+1
    bcc !+
    inc mirror3+2
!:  lda mirror2+1
    cmp #$12
    bne !+
    inc mirror2+2
!:  inx
    cpx #32
    bne sid

    ldx #0                      // CIA 1 and 2: 16 copies, every 16 bytes
cia:
    txa
    sta $dc03
    eor #$ff
    sta $dd03
mirror4:
    lda $dc03
    stx now
    cmp now
    Equal()
mirror5:
    lda $dd03
    eor #$ff
    cmp now
    Equal()
    lda mirror4+1
    clc
    adc #$10
    sta mirror4+1
    lda mirror5+1
    clc
    adc #$10
    sta mirror5+1
    inx
    cpx #16
    bne cia
    lda #0
    sta $dc03
    sta $dd03

    ldx #0                      // color RAM: all 1024 places can be used
!:  txa
    sta $d800,x
    sta $d900,x
    sta $da00,x
    eor #5
    sta $db00,x
    inx
    bne !-
!:  txa
    eor $d800,x
    and #15
    Equal()
    txa
    eor $db00,x
    and #15
    cmp #5
    Equal()
    inx
    bne !-

    lda #$c3                    // $de00 and $df00 without a cartridge: the byte the VIC reads
    sta $3fff
    lda #$ff                    // line 255: below the picture it reads $3fff
!:  cmp $d012
    bne !-
    ldy #4
!:  dey
    bne !-
    lda $de00
    ldx $df00
    cmp #$c3
    Equal()
    cpx #$c3
    Equal()
    jsr test_frame
passed:                         //! pal: line=100 hits>=100
    jmp *-3
now:     .byte 0

where:   .fill count, <defaults.get(i * 2)
wherehi: .fill count, >defaults.get(i * 2)
value:   .fill count, defaults.get(i * 2 + 1)

#import "measure.asm"
