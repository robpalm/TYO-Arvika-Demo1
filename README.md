# Vortex 42 Party Demo 1

**The Young Ones (TYO) · Arvika, Sweden · 15 May 1988 · Amiga OCS / Motorola 68000**

Restored in 2026 by Robert Palmqvist (Fenzie). A single panoramic bitmap,
two columns of animated hardware sprites and a looped sample make up this
early Amiga demo.

![Refined Vortex 42 Party Demo 1 running in Copperline](assets/preview/refined-a500.png)

*Refined booted from ADF on a PAL A500 with Kickstart 1.3 in Copperline 1.4.0.*

## Historical Background

[Demozoo](https://demozoo.org/productions/1321/) dates Demo 1 to 15 May 1988
and lists it in the Amiga demo competition at the
[Vortex 42 Computer Meeting](https://demozoo.org/parties/29/), held 13–15 May
in Arvika, Sweden. The Young Ones also entered
[Vortex 42 Party Demo 2](https://demozoo.org/productions/1323/). Digitech
collected both on its [Arvika Demodisk](https://demozoo.org/productions/1318/),
issued the day after the party.

## The Original Production

The screen pans over a larger drawing of the group logo and members' handles.
Two vertical “The Young Ones” titles weave over the picture, with the
Copper changing the colours of the playfield line by line. A short sampled
passage loops under the animation; there is no tracker replay.

**Original** is the unchanged packed executable, `original/TYO-1988`.
**Refined** is the maintained, relocatable AmigaDOS version built from
`src/main.s` and the recovered assets.

## Original Credits

The production is credited to **The Young Ones**. Handles including Fenzie,
Vyvyan and The Black Adder appear in the artwork, but the display does not
assign individual roles. A [comment on the Demozoo entry](https://demozoo.org/productions/1321/)
identifies the sampled recording as “Young Ones Everywhere” by Stéphanie of Monaco
(1986). Fenzie confirms the performer; the PCM is byte-identical to the
Reaktionstest sample. The restoration verified the sample against the original
executable, not against an independently sourced recording.

## Original Scrolltext

No scrolltext is present in the recovered running effect. The moving names
are drawn into the playfield bitmap, and the two vertical titles are sprite
graphics. There is no text stream to transcribe.

## Technical Overview

- **Playfield:** three 640 × 512 bitplanes, with an 80-byte row pitch.
  The display fetches only a window into that bitmap; bitplane pointers and
  fine-scroll values move the view without copying the picture every frame.
- **Copper:** the original first list sets up the display and sprites, then
  hands off to a second list with 340 WAIT-and-palette blocks for COLOR05–07.
- **Sprites:** four chained streams form two attached sprite pairs. Each
  pair supplies one title column, with independent horizontal positioning
  for its letter blocks.
- **Paula:** channels 0 and 1 loop the same 70,658 signed 8-bit PCM bytes
  with period `$0166` and volume `$40`.
- **Timing:** both versions poll the beam and advance the animation once
  per emulated PAL frame, roughly every 20 ms, rather than using a
  graphics interrupt.

See the [display map](analysis/display-map.md) and
[timing and audio notes](analysis/refined-timing-audio.md) for measurements.

## Director's Cut experiment (2026)

On this branch both the panoramic camera and the two sprite title columns
move at half the original speed while still being updated every PAL field.
The original bitmaps, palette ramp, sprite artwork and sampled audio remain
unchanged. Original and Refined on `main` are unaffected.

- **Pan:** each signed pixel delta is divided into two integer steps whose
  sum equals the original. The 100-update schedule now takes 200 PAL fields
  (4 s), and the peak per-field step decreases from 14 to 7 horizontal pixels
  and from 11 to 6 vertical pixels. The original 320 × 256 pan limits and
  scheduled trajectories are retained.
- **Sprites:** each original 8-bit HSTART history state is advanced every
  other field. Intermediate frames use the exact halfway positions, writing
  the ninth HSTART bit in SPRxCTL as well as SPRxPOS. Peak motion decreases
  from 12 to 6 low-resolution pixels per field, without changing the title
  artwork or original trajectories.
- **Verification:** 136 consecutive reference frames match every second
  field of Director's Cut pixel for pixel in A500 PAL Copperline captures
  (480 distinct Director's Cut frames). An initial one-field pan delay
  preserves the original relative phase of Copper and sprite DMA. 25
  regression tests pass.

## Restoration Journey

1. Decoded the original SABB stream using the Demo 2 unpacker, and verified
   all 290,816 decoded bytes against Copperline memory at the handoff to
   `$56000`. IRA helped distinguish startup code from tables and asset data.
2. Traced the Copper and sprite initialisation, then rebuilt the display
   in relocatable 68000 assembly. Refined derives both words of its DMA
   pointers rather than assuming the original memory addresses. The
   bitplanes and PCM load into a Chip RAM hunk; mutable Copper and sprite
   buffers are allocated separately.
3. Matched the panorama's starting curve and the original frame-relative
   animation, then restored the Paula loop. Refined reserves channels 0
   and 1 via `audio.device` at the lowest allocation priority; if they
   are unavailable, it runs silently.
4. Made left-click return to AmigaDOS. Refined stops its own DMA, restores
   the saved display state and releases its allocations and audio channels.
   It does not install the fixed Copper pointer used by the original on exit.

The verified unpacked image is a research reference, not a byte-identical
rebuild requirement. See the [original analysis](analysis/baseline.md) and
[initial graphics checkpoint](analysis/refined-graphics.md).

## Recovered Assets

| Asset | What was recovered |
|---|---|
| [Playfield PNG](assets/preview/the-young-ones-playfield.png) | All three original bitplanes rendered with the base palette, without runtime Copper colour changes |
| [Sprite atlas PNG](assets/preview/the-young-ones-sprites.png) | The original attached sprite graphics rendered as a flat atlas, not a runtime capture |
| [Display data](assets/display/README.md) | Build assets and provenance for the bitplanes, sprites and Copper colours |
| [PCM sample](assets/audio/README.md) | Original signed 8-bit audio bytes; no MOD or reconstructed instrument data |

The PNGs are for inspection. The assembler consumes the local binary assets.

## Project Structure

| Path | Contents |
|---|---|
| `original/` | Unchanged historical executable |
| `analysis/` | Original loader, display and timing research |
| `assets/` | Recovered graphics and audio; PNGs under `assets/preview/` |
| `src/` | Maintained Refined assembly |
| `tools/`, `tests/` | Analysis helpers and regression tests |
| `.vscode/` | Build and emulator tasks, launch presets and project settings |
| `build/` | Generated binaries and ADFs; not tracked |

## Build & Run

Install **vasm** (`vasmm68k_mot`) and **vlink** on PATH. The Refined build
uses the checked-in source and assets; it does not unpack the original or
require access to the private template.

1. In VS Code, press **Cmd+Shift+B** to build `build/TYO-Arvika-Demo1-2026`.
2. Run **Copperline / Refined / A500 / KS1.3** for direct launch, or use
   **Amiga: ADF Refined** to build `build/TYO-Arvika-Demo1-2026.adf`.
   ADF creation requires `copperline-ctl`. Keep local emulator and legally
   obtained Kickstart paths in VS Code user settings, not the repository.
3. Left-click to return to AmigaDOS.

Equivalent build from the repository root:

```sh
mkdir -p build
vasmm68k_mot -m68000 -Fhunk -linedebug -no-opt -o build/TYO-Arvika-Demo1-2026.o src/main.s
vlink -bamigahunk -Bstatic -kick1 -o build/TYO-Arvika-Demo1-2026 build/TYO-Arvika-Demo1-2026.o
```

Local vlink 0.17 warned that it ignores `-kick1`; the resulting executable
booted on both Kickstart profiles below. For analysis and project tooling,
see [TOOLKIT.md](TOOLKIT.md).

## Compatibility & Validation

| Copperline 1.4.0, PAL | Verified result |
|---|---|
| A500 / Kickstart 1.3, Refined direct launch | Animation and audio; left-click returned DOS code 0 |
| A500 / Kickstart 1.3, Refined ADF | Graphics and original sample passages |
| A1000 / Kickstart 1.2, Refined ADF | Graphics and original sample passages after the Kickstart disk swap |

Across 360 successive animation states, the playfield offset, fine-scroll
value and leading X positions of both sprite columns matched the original.
The measured sample loop was 7.132 s in both versions. Those are state and
timing comparisons, not a claim of pixel-identical frames or bit-identical
mixer output. Real hardware, NTSC and later Kickstart releases were not
verified.

## Preservation & Checksums

| Artifact | Size | SHA-256 |
|---|---:|---|
| `original/TYO-1988` | 85,380 bytes | `87b6cb4dd128a2bea15031d61ed4c155e539e042314a410d02c8328e40eb04d7` |
| Derived SABB payload (not a DOS executable) | 290,816 bytes | `f813a506f8a239d7fcd4d8fce0f4b257821338846e5c4b6e7b4f4cc871f9b2d3` |

The [baseline notes](analysis/baseline.md) document how to reproduce the
payload and inspect the original loader. The historical binary remains
untouched. No new licence is asserted for the original demo or its sampled
recording.

## Acknowledgements & References

- The Young Ones for the original production; Fenzie for the restoration,
  with assistance from ChatGPT.
- [Demozoo production entry](https://demozoo.org/productions/1321/),
  [party archive](https://demozoo.org/parties/29/) and
  [Digitech pack entry](https://demozoo.org/productions/1318/).
- [Copperline](https://copperline.dev/) for runtime traces and emulator
  checks; [IRA](https://github.com/AgileEhsan/ira-m68k-reassembler),
  [vasm](https://sun.hasenbraten.de/vasm/) and
  [vlink](https://sun.hasenbraten.de/vlink/) for analysis and assembly.
