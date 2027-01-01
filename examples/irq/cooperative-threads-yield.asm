// Explained in irq/cooperative-threads.md: Several endless programs at once: each has a part of the stack; switched by interrupt or by JSR.
// Three endless programs share the CPU. Each one gives it away with JSR YIELD.
BasicUpstart2(start)

.const THREADS = 3
.const SLICE   = 64             // stack bytes for each thread

* = $0810
start:
    sei
    .for (var t = 1; t < THREADS; t++) {
        .var top = $1ff - t*SLICE
        lda #>(thread(t) - 1)   // the return address that JSR would have left
        sta top
        lda #<(thread(t) - 1)
        sta top - 1
        lda #<(top - 2)
        sta pointer + t
    }
    ldx #$ff
    txs
    jmp thread0

yield:                          // changes A, X and Y
    ldy current
    tsx
    txa
    sta pointer,y
    iny
    cpy #THREADS
    bne !+
    ldy #0
!:  sty current
    ldx pointer,y
    txs
back:
    rts                         // returns in the next thread

.function thread(n) { .return List().add(thread0, thread1, thread2).get(n) }

thread0:                        //! run: cycles=10000000
                                //! pal: line=0-311 hits>=1000
    inc $0400
    jsr yield
    jmp thread0
thread1:                        //! pal: line=0-311 hits>=1000
    inc $0402
    jsr yield
    jmp thread1
thread2:                        //! pal: line=0-311 hits>=1000
    inc $0404
    jsr yield
    jmp thread2

current: .byte 0
pointer: .fill THREADS, 0
