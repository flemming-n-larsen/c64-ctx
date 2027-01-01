// Explained in optimization/speedcode.md: A 91-byte generator writes 6,001 bytes of fast code that moves 1000 colors per frame; tested.
// Speedcode: a short generator writes 1000 LDA/STA pairs, and they run in every frame.
BasicUpstart2(start)
//! run: cycles=5000000
//! run: cycles=5000000

.const SCREEN = $0400
.const CODE   = $4000           // 6001 bytes
.const PERIOD = 64              // the colors repeat after 64 steps
.const dst    = $fb             // where the next byte of code goes
.const row    = $fd
.const target = $fe

* = $0810
start:
    sei
    ldx #0
    stx $d020
    stx $d021
!:  lda #$a0                    // solid characters
    sta SCREEN,x
    sta SCREEN+$100,x
    sta SCREEN+$200,x
    sta SCREEN+$2e8,x
    inx
    bne !-
    jsr generate

    lda #0
    sta phase
frame:
!:  bit $d011                   // below the screen
    bpl !-
!:  bit $d011
    bmi !-
    inc phase
    lda phase
    and #PERIOD-1
    tay                         // Y moves the whole pattern
    jsr CODE
    lda #200
!:  cmp $d012
    bne !-
finished:                       //! pal: line=200 hits>=50
                                //! picture: images/speedcode.png
    nop
    jmp frame

phase: .byte 0

generate:
    lda #<CODE
    sta dst
    lda #>CODE
    sta dst+1
    lda #<$d800
    sta target
    lda #>$d800
    sta target+1
    lda #0
    sta row
rows:
    ldx #0
cells:
    lda #$b9                    // LDA colors+n,y
    jsr emit
    ldy row
    lda columnWave,x            // n = one wave per column + one per row
    clc
    adc rowWave,y
    jsr emit
    lda #>colors
    jsr emit
    lda #$8d                    // STA $d800+i
    jsr emit
    lda target
    jsr emit
    lda target+1
    jsr emit
    inc target
    bne !+
    inc target+1
!:  inx
    cpx #40
    bne cells
    inc row
    lda row
    cmp #25
    bne rows
    lda #$60                    // RTS
emit:
    ldy #0
    sta (dst),y
    inc dst
    bne !+
    inc dst+1
!:  rts
generatorEnd:

columnWave: .fill 40, round(48 + 47*sin(toRadians(i*360/40)))
rowWave:    .fill 25, round(48 + 47*cos(toRadians(i*360/25)))

.align $100                     // n + Y stays below 256: no page is crossed
colors:
    .var ramp = List().add(6, 11, 4, 14, 3, 13, 1, 13, 3, 14, 4, 11, 6, 0, 0, 0)
    .fill 256, ramp.get(mod(floor(i/4), 16))
.print "generator bytes: " + (generatorEnd - generate)
