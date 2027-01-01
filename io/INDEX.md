---
type: index
domain: io
source: c64ref
---

## routes
| need | read | notes |
|---|---|---|
| VIC-II discovery route | [../vic/INDEX.md](../vic/INDEX.md) | Curated hub for VIC timing, banking, modes, and cross-domain routes. |
| Sprite discovery route | [../sprites/INDEX.md](../sprites/INDEX.md) | Curated hub for sprite setup, collisions, border usage, and advanced techniques. |
| 6510 port and banking bits | [processor-port.md](processor-port.md) | `$0000-$0001`; MUST be considered before `$A000`, `$D000`, `$E000` facts. |
| VIC-II registers | [vic-ii.md](vic-ii.md) | Raster, screen, sprites, interrupts, video control. |
| SID registers | [../sid/registers.md](../sid/registers.md) | Sound chip register route — full SID domain at [../sid/INDEX.md](../sid/INDEX.md). |
| CIA 1 | [cia1.md](cia1.md) | Timers, clock, interrupts; stopwatch and clock code. |
| CIA 2 | [cia2.md](cia2.md) | VIC bank and serial lines in `$DD00`; two ways to change the bank. |
| Mouse and paddles | [mouse-1351.md](mouse-1351.md) | Port choice, movement from the counter, buttons. |
| MIDI | [midi.md](midi.md) | Passport cartridge: send and receive. |
| Color RAM | [color-ram.md](color-ram.md) | Four bits per character; a read needs `AND #$0F`. |
| Layout of a disk | [disk-formats.md](disk-formats.md) | Sectors, directory, D64/D71/D81; read any sector. |
| Disk and tape with the KERNAL | [../kernal/file-io.md](../kernal/file-io.md) | Commands to the drive: [../kernal/serial-bus.md](../kernal/serial-bus.md). |
| Fast loaders | [../tools/irq-loaders.md](../tools/irq-loaders.md) | Load while music and effects run. |
| Keyboard | [../tasks/read-keyboard.md](../tasks/read-keyboard.md) | The matrix: [../charset/keyboard-matrix.md](../charset/keyboard-matrix.md). |
| Light pen | [vic-ii.md](vic-ii.md) | `$D013` and `$D014`. |

## pages
<!-- GENERATED:routes -->
| answers | read | terms |
|---|---|---|
| Read a joystick with new presses only, move an object, and keep the keyboard out of it. | [joystick.md](joystick.md) | joystick, fire button, control port, newly pressed, edge detection, move with joystick |
| Keyboard players together with one or two joysticks: safe keys and a tested read routine. | [keyboard-with-joysticks.md](keyboard-with-joysticks.md) | keyboard and joystick, three players, extra buttons, ghost keys, key conflict, multiplayer |
<!-- /GENERATED:routes -->

## related
| domain | read | why |
|---|---|---|
| Memory | [../tasks/bank-switch-rom-ram.md](../tasks/bank-switch-rom-ram.md) | `$D000-$DFFF` memory window. |
| VIC | [../vic/INDEX.md](../vic/INDEX.md) | Curated VIC-II routes over the raw register pages. |
| sprites | [../sprites/INDEX.md](../sprites/INDEX.md) | Sprite-specific route for the VIC-II sprite subset and related effects. |
| IRQ | [../irq/overview.md](../irq/overview.md) | IRQ/NMI constraints and vector overview. |
| Colors | [../colors/INDEX.md](../colors/INDEX.md) | VIC-II color values. |
| Tasks | [../irq/raster-interrupt.md](../irq/raster-interrupt.md) | Canonical practical VIC-II IRQ recipe. |
