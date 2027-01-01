---
type: reference
domain: tools
granularity: transfer
verified: links
summary: "Get a program from the PC onto a real C64: network cartridges, Ultimate, SD card."
keywords: [file transfer, real hardware, Ultimate, REST API, RR-Net, Codenet, SD2IEC]
---

# Get a program onto a real C64
How to move a program from the PC to a real C64, over the network or on an SD card. With an Ultimate, one web request sends the program and starts it.

## facts
- While you program, a network connection is the fastest way. The program is in the C64's memory a moment after it has been assembled.
- For a last test, use a real 1541 disk. Loaders and timing are different on everything else.

## lookup
| way | needs | how |
|---|---|---|
| Ultimate 64, Commodore 64 Ultimate, 1541 Ultimate-II+ | network | Send the program with one web request, below. The machine resets, loads it and runs it. |
| [The Final Replay](https://www.oxyron.de/html/freplay.html) by Graham / Oxyron | Retro Replay cartridge with RR-Net | A ROM for the cartridge. Its CodeNet server takes programs from the PC; device 6 is a drive on the network. |
| SD card | SD2IEC or an Ultimate | Copy the PRG or D64 to the card. SD2IEC is not a 1541: only the fast loaders that its firmware knows will work, and all other code for the drive fails. |

| request to an Ultimate | does |
|---|---|
| `POST /v1/runners:run_prg` | loads the PRG in the request and runs it |
| `POST /v1/runners:load_prg` | loads it without running |
| `POST /v1/runners:run_crt` | starts a cartridge file |
| `GET /v1/info` | product and firmware version |

Here is the first request with `curl`. The address is that of your own machine:

```text
curl --data-binary @demo.prg http://192.168.1.64/v1/runners:run_prg
```

## constraints
- If the Ultimate has a network password, every request needs the header `X-Password`.

## verification
- Checked: names, versions, dates, licenses and links, on the projects' own pages on 2027-01-01. The programs have not been run. The requests are taken from the maker's documentation and have not been tried on a machine.

## links
- old source code from the C64 to the PC: [native-tools.md](native-tools.md)
- disk images: [irq-loaders.md](irq-loaders.md)

## sources
- [REST API of the Ultimate](https://1541u-documentation.readthedocs.io/en/latest/api/api_calls.html), Gideon Zweijtzer
- SD2IEC firmware: https://github.com/rkrajnc/sd2iec (README)
- project page: https://www.oxyron.de/html/freplay.html
