// Explained in irq/cooperative-threads.md: Threads switched by an NMI, so the IRQ is free for the screen.
// A timer changes the thread every 4,999 cycles. The raster interrupt draws a bar and is never cut in two.
BasicUpstart2(start)
//! run: cycles=12000000

.const THREADS = 3
.const SLICE   = 64             // stack bytes for each thread
.const LINE    = 120
.const PERIOD  = 4999           // cycles between two changes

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
    sta $fffa
    lda #>switch
    sta $fffb
    lda #<bar
    sta $fffe
    lda #>bar
    sta $ffff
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
    lda #0
    sta $0401
    sta $0401 + 40
    sta $0401 + 80
    lda #LINE
    sta $d012
    lda #$1b
    sta $d011
    lda #1
    sta $d01a
    asl $d019
    lda #<PERIOD - 1
    sta $dd04
    lda #>PERIOD - 1
    sta $dd05
    lda #$81                    // timer A makes the NMI
    sta $dd0d
    ldx #$ff                    // thread 0 starts here, with the top slice
    txs
    lda #%00010001
    sta $dd0e
    cli
    jmp thread0

switch:
    pha
    txa
    pha
    tya
    pha
    bit $dd0d                   // the next NMI can come
    tsx
    lda $0104,x                 // the flags of what was running
    and #%00000100
    bne during                  // I = 1: inside the raster interrupt, so go back to it
    lda busy
    bne failed
    txa
    ldy current
    sta pointer,y               // keep the stack pointer of this thread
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
    rti
during:
    inc caught
    pla
    tay
    pla
    tax
    pla
    rti

// The raster interrupt: 20 lines of work with a colored border
bar:
    pha
    txa
    pha
    asl $d019
    inc busy
    lda #6
    sta $d020
    ldx #250
!:  dex
    bne !-
    lda #0
    sta $d020
    dec busy
    dec frames                  // ---- test: after 256 frames ----
    beq !+
barend:
    pla
    tax
    pla
    rti
!:  lda #$7f
    sta $dd0d
    lda caught                  // the timer came during the bar
    beq failed
    lda $0401                   // and every thread has run
    beq failed
    lda $0401 + 40
    beq failed
    lda $0401 + 80
    beq failed
    lda #5
    sta $d020
wait:
    lda #252
!:  cmp $d012
    beq !-
!:  cmp $d012
    bne !-
passed:                         //! pal: line=252 hits>=100
    jmp wait

failed:
    sei
    lda #$7f                    // everything stops
    sta $dd0d
    lda #2
    sta $d020
    jmp failed

.function thread(n) { .return List().add(thread0, thread1, thread2).get(n) }

// Each thread counts on the screen and checks that its registers and its stack are its own
.macro Counter(n) {
again:
    lda #$11 * (n + 1)
    ldx #$11 * (n + 4)
    ldy #$11 * (n + 7)
    pha
    jsr deeper
    cmp #$11 * (n + 1)
    bne wrong
    cpx #$11 * (n + 4)
    bne wrong
    cpy #$11 * (n + 7)
    bne wrong
    pla
    cmp #$11 * (n + 1)
    bne wrong
    inc $0400 + 40*n
    bne again
    inc $0401 + 40*n
    jmp again
wrong:
    jmp failed
}
deeper:
    nop
    jsr !+
!:  rts
thread0: Counter(0)
thread1: Counter(1)
thread2: Counter(2)

current: .byte 0
pointer: .fill THREADS, 0
busy:    .byte 0
caught:  .byte 0
frames:  .byte 0
