# Sinclair QL with floppies for MiST, SiDi, SiDi128 and Poseidon

[Versión en español](README_es.md)

The 1984 Sinclair QL for the boards of the MiST family, with a Trump Card of Miracle Systems:
768 KB of RAM and three 720 KB floppy drives that can be read, written and formatted. It also
has the QSound card (AY-3-8910) and the "OS card" of QICT, which the CP/M-68K of Álvaro Alea needs.

It starts from the MiSTer core ([QL_MiSTer](https://github.com/MiSTer-devel/QL_MiSTer), by Till
Harbaum, Sorgelig, Marcel Kilgus and Daniele Terdina), which Ramón Martínez had already brought
to the Poseidon ([rampa069/QL_MiSTer](https://github.com/rampa069/QL_MiSTer)). None of the QL
cores for these boards had floppies.

| | Poseidon | SiDi128 | MiST | SiDi |
|---|---|---|---|---|
| FPGA | EP4CGX150 | 10CL120 | EP3C25 | EP4CE22 |
| Logic elements | 13,719 (9%) | 14,925 (13%) | 13,836 (56%) | 13,729 (62%) |
| Video | 6-bit VGA | 8-bit VGA | 6-bit VGA | 6-bit VGA |
| Audio | I2S | I2S | sigma-delta | sigma-delta |
| HDMI | – | yes, with sound | – | – |

## Status

It compiles and meets timing on the four boards. The floppies work on real hardware with version
2.19 of the ROM of the Trump Card. Not every board has been tested: reports are welcome.

In simulation, with the whole core: Minerva starts, QL-SD boots from a `.WIN` file, and
CP/M-68K 1.3 starts and reads two floppies, one of the QL and one of CP/M. A
test program (`test/`) checks the controller with the read and write loops of the BIOS of that CP/M:
reading, writing, formatting, two drives and errors. With version 2.19 of the ROM of the Trump Card,
the card starts and `DIR` lists a QL disk from QDOS. The QSound starts with Minerva and with the JS ROM,
`BELL` sounds, and the demo Kizuna loads from its microdrive and plays its music. It has not been
tested on the boards yet.

## Files

In the root of the SD card:

| File | Contents |
|---|---|
| `QL.ROM` | The operating system: 48 KB (JS, Minerva...) or 64 KB, with a 16 KB ROM for the cartridge port (QL-SD, Toolkit II...). The one that you already used is fine |
| `QL.R01` | The ROM of the Trump Card, 32 KB. There are no floppies without it. Not included; version 2.19 (`tc219`) has Toolkit II |
| `QL.R02` | Optional: the ROM of the "MiSTer Gold Card", for the 4 MB mode. It is in `releases/` |
| `QL.R06` | Optional: the ROM of the QSound card, 8 KB. Not included, see [QSound](#qsound) |
| `QL.HD1`, `QL.HD2`, `QL.HD3` | Optional: floppy images that are mounted by themselves in FLP1, FLP2 and FLP3 |

### Getting `QL.R01`

The ROM of the Trump Card is copyrighted and is not in this repository. Dilwyn Jones keeps a copy
in his QL pages:

1. Open <https://www.sinclairql.net/djw/qlrom/index.html> and download `tc219.zip`, in the
   section "Assorted ROM Images". It does not ask to register.
2. Extract `tc219_bin` (32,768 bytes, MD5 `5b293218f719cfeef34c51dd6be77ba5`).
3. Rename it to `QL.R01`, with no other extension, and copy it to the root of the SD, next to `QL.ROM`.
4. Load the core. "Miracle Systems V2.19" and "Trump Card 896K RAM" appear at the top of the screen.
   If "No floppies: QL.R01 is missing" appears, choose the file with *Load Trump Card ROM* in the
   menu: firmwares older than September 2022 do not load it by themselves.

`QL.ROM` and `QL.R01` can be loaded from the menu too. The automatic load of `QL.R01` needs a firmware
of September 2022 or later. A `QL.ROM` of 96 KB works with any of them: the 64 KB of the system (with zeros from 48 KB on
if there is no cartridge ROM) followed by the 32 KB of the Trump Card.

If `No floppies: QL.R01 is missing` appears at the start, the ROM of the Trump Card has not reached the core.

## Floppies

*Mount FLP1*, *FLP2* and *FLP3* take 720 KB images without a header (`.IMG`, `.FLP`, `.DSK`): 80
cylinders, 2 sides, 9 sectors of 512 bytes, cylinder after cylinder. It is the format of sQLux,
Q-emuLator and Greaseweazle.

- The Trump Card needs more than 256 KB of RAM: *RAM* at 896K (the default) or 640K. With 128K
  chosen the card still brings its own; for a 128K QL, take the card out.
- With a disk in FLP1 at the start, the ROM of the card calls it `MDV1_`, to boot from it. `FLP_USE flp`
  makes it `FLP1_` again.
- A new disk: copy `releases/BLANK720.IMG`, mount it and use `FORMAT flp1_name`. The firmware cannot
  make a file longer, so the image must have its 737,280 bytes already.
- What is written goes to the SD card at once, sector by sector.
- *Protect Floppies* write-protects the three drives.
- High density disks do not work, as in the original card.
- The speed is the real one: a turn (200 ms) for each side of a track.

## CP/M-68K

For [QL_CPM68K](https://github.com/alvaroalea/QL_CPM68K), by Álvaro Alea:

1. Have `QL.ROM` and `QL.R01`, and leave *RAM* at 896K.
2. Turn on *Hardware > OS Card (CP/M)*.
3. Mount `cpm68k_boot.img` in FLP1 and reset. `A>` appears.

The OS card puts 1 KB of RAM over the vectors of the ROM (`$000-$3FF`) and is switched by a write to
`$3FE`. Leave it off for everything else.

With the QSound card in, the RAM is 640K: for CP/M-68K take it out (*QSound*: Off).

## QSound

The sound card of ABC Elektronik: an AY-3-8910, the chip of the Spectrum 128, behind a MC6821. The demos
of the QL with music use it.

1. Download `Qsound_V1.94.rom` (8,192 bytes) from the
   [clone of the card by Álvaro Alea](https://github.com/alvaroalea/QL_QsoundQprint_clone/tree/main/ROM).
2. Rename it to `QL.R06` and copy it to the root of the SD, or choose it with *Load QSound ROM*.
3. The name of the QSound appears at the start. `BELL`, `EXPLODE`, `SHOOT` and `PLAY` work from BASIC.

- The card is at `$C0000`, where the last 256 KB of the Trump Card would be: with its ROM loaded there are
  640K of RAM. *QSound*: Off gives the 896K back. It is not there with the Gold Card (4096K).
- With a JS ROM and the Trump Card, it is at `$C8000` too: the JS finds the Trump Card at `$C0000`.
- For the demos made for an unexpanded QL: JS ROM, *RAM* 128K, *Trump Card* Off and *CPU Speed* QL. Load the
  `.MDV` with *Load MDV1*, reset and press F1.
- The AY works at 750 kHz, as in the card. *QSound Clock* at 2 MHz is that of the
  [QSound2](https://github.com/alvaroalea/QL_Qsound2), whose direct registers (`$C3000`) are here too, without
  the FM of its YM2203.
- The printer port (QPrint) is not there.

## Microdrives and QL-SD

- *Load MDV1* and *Load MDV2* load MDV images in QLAY format (174,930 bytes), read only. *MDV Direction*
  plays them backwards, for images with the sectors in ascending order.
- With the driver of the QL-SD in `QL.ROM`, the QL starts from the SD card and not from the microdrive after F1:
  type `LRUN mdv1_boot`.
- *Mount QL-SD* takes a `.WIN` file, or an image of a whole SD card. Without one, QL-SD has no card. It needs its
  driver in the upper 16 KB of `QL.ROM`.

## OSD

| Option | Notes |
|---|---|
| CPU Speed | QL (with the wait states of the video RAM), 16 or 21 MHz |
| RAM | 896K, 640K, 128K or 4096K with the Gold Card. There is no Trump Card and no floppies with 4096K |
| Trump Card | takes it out, for software that only runs on an unexpanded QL |
| OS Card (CP/M) | 1 KB of RAM over the vectors |
| Protect Floppies | write-protects the three drives |
| QSound | takes the card out |
| QSound Clock, QSound Stereo | 750 kHz or 2 MHz; mono (as the card), ABC or ACB |
| MDV Direction, Eject MDV1 and MDV2 | microdrives |
| Video Mode, Scanlines | PAL or NTSC; scanlines |

Changes of RAM, Trump Card, OS Card and QSound work from the next reset. The LED lights with the microdrives,
the floppies and the SD card.

## HDMI (SiDi128)

On the SiDi128 the core also gives picture and sound through the HDMI connector (ITE IT6613 transmitter),
always at 31 kHz: 624 lines at 50 Hz, 42 MHz clock.

- The ARM of the board configures the transmitter over I2C 1 or 2 s after the core is loaded. The core
  waits in reset for 2.5 s at power-on (not after a reset from the OSD), so that its first screen can be seen.
- The HDMI output has its own video chain (`rtl/hdmi_sidi128.sv`). The video timing never stops, so the TV
  keeps its sync through a reset. It loses it when PAL is changed to NTSC, as the picture is another one.

## Changes from the MiSTer core

- Safe writes to the SD card (`rtl/user_io_sd.v`): no write goes to a drive without an image, and one that was waiting when
  you change the disk is not done in the new one.
- Without an image in *Mount QL-SD*, the QL-SD has no card. Before, it saw the whole SD card of the board, with writes.
- Trump Card: `rtl/trump_fdc.sv` (WD1772, drive latch, three drives and track buffer) and, in
  `rtl/ql_core.sv`, its ROM and the latches that show it at `$C0000` for the JS ROMs. It follows the
  emulation by Álvaro Alea in [sQLux](https://github.com/alvaroalea/sQLux).
- QSound: `rtl/qsound.sv` (the registers of the MC6821 and the direct ones), with the AY of
  [JT49](https://github.com/jotego/jt49) in `rtl/jt49/`. Its ROM is in the SDRAM.
- Every memory is in the SDRAM (`rtl/sdram_ql.sv`): RAM, screen, ROMs and microdrives. The MiSTer core
  needs more than 400 KB of block RAM, which the MiST and the SiDi do not have.
- Two microdrives.
- Bit 5 of `$18021` is the 32,768 Hz signal of the ZX8302. On MiSTer it changes once a second, and
  CP/M-68K measures its delays with it: the floppy never went on.
- The line of the IPC is high after a reset; it did not answer until the system wrote to `$18002`.
- Only the video RAM, the internal 128 KB and the I/O have wait states; the RAM of the cards has none, as
  in the real one. The WD1772 needs it.
- Speeds of 16 and 21 MHz in place of 16, 24 and 42 MHz.
- The time of the board, if it has a clock.
- The options of the OSD start at bit 16: the other QL cores use the same `QL.CFG` with another meaning
  in the low bits.

## Building

```
git clone --recursive https://github.com/rwmist-devel/QL_MiST.git
```

Each board has its project in `boards/<board>/` (`ql_<board>.qpf`):

- Poseidon, SiDi128, SiDi: Quartus Prime Lite 17.0.
- MiST: Quartus II 13.1 (the last one with Cyclone III).

`tools/mkboards.py` writes the `pll.v` and the `.qsf` files; the timing constraints are common
(`boards/ql.sdc`). GitHub Actions (`.github/workflows/build.yml`) builds the four boards.

`ql_core` takes the size of the SDRAM as parameters, for boards with another chip: `SDRAM_ROWS` and `SDRAM_COLS`
(bits of the rows and the columns; 13 and 9, 32 MB, by default), `BANK_ROM` and `BANK_MDV` (banks of the ROMs and
of the microdrives; 1 and 2). With 8 MB: 12, 8, 2 and 3. The [port to the Calypso](https://github.com/teiram/calypso-ports)
of Manuel Teira has such a chip.

`sim/run_sdram.sh` tests the SDRAM controller against a model of the chip. `test/build.sh` and
`sim/build.sh` prepare the simulation of the whole core (Verilator and GHDL).

## Credits

- **Till Harbaum**, **Sorgelig**, **Marcel Kilgus** and **Daniele Terdina**: the QL core.
- **Ramón Martínez (rampa069)**: the port of the MiSTer core to the Poseidon.
- **squidrpi** and **Gyorgy Szombathelyi**: the improvements of the MiST core, with its two microdrives.
- **Álvaro Alea**: the emulation of the Trump Card in sQLux, the study of the card, CP/M-68K, and the
  clone of the QSound and its documentation.
- **Jose Tejada (jotego)**: JT49, the AY-3-8910.
- **Jorge Cwik** (fx68k) and **Arnim Läuger** (T48).
- **mist-devel** and **Manuel Teira (teiram)**: mist-modules and the firmware. Manuel also brought this core to the
  Calypso, and found the error of a test and the missing notice with the JS ROM.

## Thanks

- To the **[Retro-Wiki](https://www.retrowiki.es) FPGA-dev Team**.
- To **Ron (RetroCripta)**, for his ideas and for testing the versions.

## AI help and resources

Parts of this port have been developed with the help of Claude (Anthropic): code, simulation and
documentation. The access was provided by [Advanced Computer Trading, S.L.](https://www.actsl.com), which
has authorised its publication. The design decisions, the integration, the hardware tests and the final
review are the author's.

## License

This program is free software: you can redistribute it and/or modify it under the terms of the GNU General
Public License as published by the Free Software Foundation, either version 3 of the License, or (at your
option) any later version. See [LICENSE](LICENSE). Third party files keep their own notices. The ROM
`QL.R02` is by Marcel Kilgus and comes from the QL_MiSTer repository.

## Disclaimer

This project is provided "as is", without warranty of any kind. The authors are not liable for any damage
that may come from its use; use it at your own risk.
