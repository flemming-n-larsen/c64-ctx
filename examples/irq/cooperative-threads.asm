// Explained in irq/cooperative-threads.md: Several endless programs at once: each has a part of the stack; switched by interrupt or by JSR.
// Three endless programs share the CPU. A raster interrupt changes to the next one every frame.
BasicUpstart2(start)

.const THREADS = 3
.const SLICE   = 64             // stack bytes for each thread
.const LINE    = 251

* = $0810
start:
    sei
    lda #$35
    sta $01
    lda #$7f
    sta $dc0d
    sta $dd0d
    lda $dc0d
    lda $dd0d
    lda #<switch
    sta $fffe
    lda #>switch
    sta $ffff
    lda #<nmi
    sta $fffa
    lda #>nmi
    sta $fffb
    .for (var t = 1; t < THREADS; t++) {
        .var top = $1ff - t*SLICE
        lda #>thread(t)         // the frame that an interrupt would have left
        sta top
        lda #<thread(t)
        sta top - 1
        lda #0                  // flags, A, X, Y
        .for (var i = 2; i < 6; i++) sta top - i
        lda #<(top - 6)
        sta pointer + t
    }
    lda #LINE
    sta $d012
    lda #$1b
    sta $d011
    lda #1
    sta $d01a
    asl $d019
    ldx #$ff                    // thread 0 starts here, with the top slice
    txs
    cli
    jmp thread0

switch:                         //! pal: line=251 cycle=9-15 hits>=1000
    pha
    txa
    pha
    tya
    pha
    asl $d019
    ldy current
    tsx                         // keep the stack pointer of this thread
    txa
    sta pointer,y
    iny
    cpy #THREADS
    bne !+
    ldy #0
!:  sty current
    ldx pointer,y               // take the one of the next thread
    txs
switched:
    pla
    tay
    pla
    tax
    pla
nmi:
    rti

.function thread(n) { .return List().add(thread0, thread1, thread2).get(n) }

thread0:                        // three counters on the screen
    inc $0400
    bne thread0
round0:                         //! pal: line=0-311 hits>=1000
    inc $0401
    jmp thread0
thread1:
    inc $0428
    bne thread1
round1:                         //! pal: line=0-311 hits>=1000
    inc $0429
    jmp thread1
thread2:
    inc $0450
    bne thread2
round2:                         //! pal: line=0-311 hits>=1000
    inc $0451
    jmp thread2

current: .byte 0
pointer: .fill THREADS, 0
