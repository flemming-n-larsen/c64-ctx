---
type: reference
domain: sid
granularity: recipe
verified: vice
summary: "Play 8-bit samples on one SID voice, 7819 per second on PAL, with a picture and a tune."
keywords: [8-bit samples, digi, PCM, TEST bit, triangle, oscillator, NMI, jitter]
---

# Play samples with 8 bits
How to play recorded sound with 8 bits on one voice. The other two voices are free for music, and the screen stays on. The idea is SounDemon's. Samples through the volume register have 4 bits and take less time: see [digi-samples.md](digi-samples.md).

## facts
- TEST sets the oscillator of a voice back to 0 and holds it there. When TEST goes off, the oscillator climbs with a speed that the frequency registers set.
- If it always climbs for the same number of cycles, its speed decides how far it gets. So the sample is written to the high byte of the frequency, and the triangle waveform turns the place it reached into a level.
- With no waveform selected, the voice keeps its last level. The triangle is on for 6 cycles to put the new level out. Then the waveform goes off, and the oscillator can start on the next sample unheard.
- The climb takes 112 cycles on a 6581. A read of `$D41B` fits 111 cycles on an 8580.
- One cycle more or less changes the level, so the NMI must take away its own jitter. Timer B runs 7 cycles behind the timer that makes the NMI. Its low 3 bits tell how late the NMI is, and a jump into a row of `CMP` instructions waits for the rest.
- 126 cycles are two raster lines, so each NMI comes at the same place in an even line. Bad lines are odd here. They stop the processor after the last write to the SID.
- The NMI can be stopped for 43 cycles by a bad line before it is done. If it then reads `$DD0D` after the next timer underflow, that NMI is lost. So `$DD0D` is read right after the last write to the SID, and the number of the next page is ready in advance.

## lookup
| | here |
|---|---|
| samples per second | 7819 on PAL: one every 126 cycles |
| memory | 7819 bytes per second |
| time | 67 % of what the processor has left with the screen on |
| voices | one |
| used chips | voice 3, both timers of CIA 2 |

The sound that VICE makes, compared with the sample. A higher number of dB is a cleaner sound. Both methods played at 126 cycles per sample:

| signal to rest | 8 bits, 6581 | 8 bits, 8580 | 4 bits, 6581 | 4 bits, 8580 |
|---|---:|---:|---:|---:|
| sine, 440 Hz | 36 dB | 41 dB | 25 dB | 26 dB |
| drums | 27 dB | 41 dB | 16 dB | 17 dB |
| loudness of the sine | 1940 | 887 | 7403 | 1045 |

The loudness is the root mean square of the 16-bit sound. On a 6581, samples with 4 bits are almost 4 times as loud.

| sprites in the same lines, 8580 | sine |
|---|---|
| none | 41 dB |
| 1 | 33 dB |
| 2 | 30 dB |
| 3 | 28 dB |
| 4 or 8 | 5 samples lost per frame with sprites of 42 lines: the pitch falls |

## examples
The whole program, with drums and a tune: [../examples/sid/samples-8bit.asm](../examples/sid/samples-8bit.asm). The drums are in [../examples/sid/drums.bin](../examples/sid/drums.bin).

The NMI:

```kickass excerpt
nmi: {
    pha
    lda $dd06                   // how late are we? 0 to 7 cycles
    and #7
    eor #7
    sta skip
    bpl skip: *+2               // wait so much less
    cmp #$c9                    // entered at any byte, this takes 9 to 2 cycles
    cmp #$c9
    cmp #$c9
    bit $ea
    lda #%00010001              // triangle: the level that the oscillator has reached goes out
    sta $d412
    lda #%00001001              // no waveform: the level stays. TEST: the oscillator goes back to 0
    sta $d412
    lda from: $ffff             // the next sample is the speed of the oscillator
    sta $d40f
    lda #%00000001              // it starts, and has 112 cycles to reach the level
    sta $d412
    bit $dd0d                   // the next NMI can come
    inc from
    beq page
    pla
    rti
page:
    lda next: #0                // ready since the last page: a bad line can take 43 cycles here
    sta from+1
    clc                         // from here on the next NMI may interrupt us
    adc #1
    cmp end: #0
    bne !+
    lda first: #0
!:  sta next
    pla
    rti
}
```

`play` wants the first page in X and the page after the last one in A, with interrupts off. To play pages `$40` to `$5F` again and again: X = `$40`, A = `$60`.

### use your own sound
[../examples/sid/wav-to-sample.py](../examples/sid/wav-to-sample.py) turns a WAV file into samples. It needs Python 3 and nothing else:

```
python wav-to-sample.py in.wav out.bin
python wav-to-sample.py in.wav out.bin 4 123
```

The first line makes 8 bits at 126 cycles for this page. The second makes 4 bits at 123 cycles for [digi-samples.md](digi-samples.md).

1. Other sound files must become WAV first. With ffmpeg: `ffmpeg -i in.mp3 -c:a pcm_s16le in.wav`.
2. Cut the sound to the part you need. From the end of this program to `$CFFF` there is room for 193 pages, which is 6.3 seconds with 8 bits.
3. Run the script. It mixes stereo to mono, removes the tones that are too high for the new rate, makes the sound as loud as possible and fills the last page with silence.
4. Put the new file in the `.import binary` line in place of `drums.bin`.

Without Python, ffmpeg can make the file alone:

```
ffmpeg -i in.mp3 -ac 1 -af volume=6dB -ar 7819 -f u8 out.bin
```

It does not find the right loudness. `volume=6dB` makes the sound twice as loud, and what gets too loud is cut off. The last page does not have to be full: the program fills it with the middle level, 128.

The drums are not a recording. [../examples/sid/make-drums.py](../examples/sid/make-drums.py) calculates them from sine tones and noise, and needs Python 3 with numpy.

## constraints
- PAL only. NTSC has lines of 65 cycles, so the period and the places in the line do not fit.
- YSCROLL MUST be odd, as with the usual `$1B` in `$D011`. Otherwise the bad lines come in the even lines, where the NMI writes.
- A raster interrupt MUST start in an odd line. In an even line it can make the NMI later than the 7 cycles it can take away.
- The NMI delays the raster interrupt too. In one test run, a handler for line 251 reached its seventh instruction in line 253. Effects that need an exact cycle do not fit together with these samples.
- Keep sprites away, or use at most three in the same lines.
- The RAM vector `$FFFA` is used, so the KERNAL ROM must be off and the I/O chips on: `$01` = `$35`.
- `wav-to-sample.py` reads WAV files with whole numbers of 8, 16, 24 or 32 bits. Files with floating point numbers must be converted first, for example with the ffmpeg line above.
- Tones above 3.9 kHz cannot be played at this rate, so cymbals and the letter S get dull.
- The sample MUST start at a page, and the NMI MUST lie in one page.
- `play` waits for line 268 in the lower border, so it can take a whole frame.
- Voice 3 cannot play notes meanwhile, and `$D41B` is no longer a source of random numbers.

## verification
- Covers: PAL, with both SID models, in VICE. Real hardware has not been run.
- The program plays all 256 values and compares `$D41B` with the calculated level 10,240 times, with the screen on. Then it plays the drums with the tune.
- It was started at 12 different moments on each model: no wrong level in any of the 24 runs.
- Of 35,025 samples in one run, each came exactly 126 cycles after the one before, except where the test itself stops and starts the sound.
- The sound, the processor time and the sprites were measured once, outside this test. For the sound, the average of each 126 cycles was compared with the sample, without what lies below 60 Hz.
- `scripts/test-vice.ps1` runs the program. Measured with VICE 3.11 x64sc and Kick Assembler 5.25.
- `make-drums.py` was run again and made the same `drums.bin`, byte for byte, with numpy 2.4.2.
- `wav-to-sample.py` was tried with a tone of 1000 Hz and one of 6000 Hz in five WAV files: 8 to 32 bits, 8000 to 48,000 samples per second, mono and stereo. The 1000 Hz came out right, and what was left of the 6000 Hz was more than 75 dB weaker. One file was also played by the SID in VICE, with 8 and with 4 bits.
- The ffmpeg line was tried with two of the same files: the 1000 Hz came out right, and the 6000 Hz was more than 75 dB weaker.
- A copy that does not take the jitter away fails the test, as it should.

## links
- samples with 4 bits: [digi-samples.md](digi-samples.md)
- waveforms and TEST: [waveforms.md](waveforms.md)
- NMI: [../irq/nmi.md](../irq/nmi.md)
- bad lines: [../concepts/vic-bad-lines.md](../concepts/vic-bad-lines.md)

## sources
- [MIDIbox forum: waveform fragments](https://forum.midibox.org/t/combined-waveforms-with-noise-uses-for-waveform-fragments/13019): a copy of SounDemon's article from Vandalism News 50, with the method and the order of the writes.
- [Linus Åkesson: Platform Hopping](https://www.linusakesson.net/music/platform-hopping/index.php): the same method with a timer of 126 cycles and the jitter taken away in the NMI.
- measurement: [../scripts/test-vice.ps1](../scripts/test-vice.ps1), run against the example of this page.
- The program, the tune and the drums are this repository's own. The NMI follows the two sources.
