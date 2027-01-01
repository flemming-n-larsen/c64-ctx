// Explained in sprites/collisions.md: What $D01E and $D01F report in sixteen situations, and what they do not; tested.
// Sixteen situations, and what the two collision registers say about them.
BasicUpstart2(start)
//! run: cycles=8000000
.const CASES = 16
* = $0810
start:
    sei
    lda #$7f
    sta $dc0d
    lda $dc0d
    ldx #0
!:  lda #0
    sta $0400,x
    sta $0500,x
    sta $0600,x
    sta $06e8,x
    lda #9
    sta $d800,x
    sta $d900,x
    sta $da00,x
    sta $dae8,x
    inx
    bne !-
    ldx #39
!:  lda #1
    sta $0400 + 5*40,x
    lda #2
    sta $0400 + 10*40,x
    lda #3
    sta $0400 + 15*40,x
    dex
    bpl !-
    lda #$1c
    sta $d018
    lda #$1b
    sta $d011
again:
    lda #0
    sta case
next:
    lda case
    asl
    asl
    asl
    asl
    tax
    lda #0
    sta $d015
    ldy #0
!:  lda cases,x
    sta $d000,y
    inx
    iny
    cpy #6
    bne !-
    ldy #0
!:  lda cases,x
    sta $07f8,y
    inx
    iny
    cpy #3
    bne !-
    lda cases,x
    sta $d01c
    lda cases+1,x
    sta $d01b
    lda cases+2,x
    sta $d016
    jsr bottom
    lda cases+3,x
    sta $d015
    lda $d01e                   // reading clears both
    lda $d01f
    jsr bottom                  // one frame later
    ldy case
    lda $d01e
    cmp sprites,y
    bne failed
    lda $d01f
    cmp background,y
    bne failed
    inc case
    lda case
    cmp #CASES
    bne next
passed:                         //! pal: line=256 hits>=5
    jmp again
failed:
    inc $d020
    jmp failed

bottom:                         // wait for line 256
!:  bit $d011
    bmi !-
!:  bit $d011
    bpl !-
    rts
case: .byte 0
sprites:    .byte 3,0,7,0, 3,0,0,0, 0,0,3,3, 0,0,3,3
background: .byte 0,0,0,0, 0,1,0,1, 1,1,0,0, 3,0,0,3

// the five shapes
.const A = $80                  // full
.const L = $81                  // left half
.const R = $82                  // right half
.const D = $83                  // %01010101
.const E = $84                  // empty
.align $100
cases:
// x0 y0 x1 y1 x2 y2  shapes  mc  behind  d016 enable pad
.byte 100,60, 110,60, 200,60,  A,A,A, 0,0,$08, 3, 0,0,0          // 0 overlap
.byte 100,60, 100,60, 200,60,  L,R,A, 0,0,$08, 3, 0,0,0          // 1 boxes only
.byte 100,60, 120,60, 140,60,  A,A,A, 0,0,$08, 7, 0,0,0          // 2 chain
.byte 100,60, 124,60, 200,60,  A,A,A, 0,0,$08, 3, 0,0,0          // 3 side by side
.byte 100,60, 100,60, 200,60,  D,D,A, 3,0,$08, 3, 0,0,0          // 4 multicolor 01 on 01
.byte 100,80, 200,60, 200,60,  A,A,A, 0,0,$08, 1, 0,0,0          // 5 bg hires char 1
.byte 100,80, 200,60, 200,60,  A,A,A, 0,0,$18, 1, 0,0,0          // 6 bg multicolor 01
.byte 100,120, 200,60, 200,60, A,A,A, 0,0,$18, 1, 0,0,0          // 7 bg multicolor 10
.byte 100,160, 200,60, 200,60, A,A,A, 0,0,$18, 1, 0,0,0          // 8 bg multicolor 11
.byte 100,120, 200,60, 200,60, A,A,A, 0,1,$18, 1, 0,0,0          // 9 behind
.byte 0,120, 0,120, 200,60,    A,A,A, 0,0,$18, 3, 0,0,0          // 10 left border
.byte 100,10, 100,10, 200,60,  A,A,A, 0,0,$18, 3, 0,0,0          // 11 top border (and 266)
.byte 100,120, 200,120, 200,60, A,A,A, 0,0,$18, 3, 0,0,0         // 12 two on bg, apart
.byte 100,60, 100,60, 100,60,  E,A,A, 0,0,$18, 3, 0,0,0          // 13 empty sprite
.byte 100,252, 100,252, 200,60,A,A,A, 0,0,$18, 3, 0,0,0          // 14 bottom border
.byte 100,120, 104,120, 200,60, A,A,A, 0,0,$18, 3, 0,0,0         // 15 both kinds
* = $2000
.fill 64, $ff
.fill 21, [$ff,$f0,$00]
.byte 0
.fill 21, [$00,$0f,$ff]
.byte 0
.fill 64, $55
.fill 64, 0
* = $3000                       // characters: empty, 01, 10, 11
.fill 8, 0
.fill 8, $55
.fill 8, $aa
.fill 8, $ff
