# Refined: initial graphics milestone

Historical checkpoint. See [the subsequent timing and audio pass](refined-timing-audio.md)
for the current build.

This is a graphic restoration in relocatable 68000 source, not a byte-identical
rebuild or yet a complete audiovisual restoration. Sound is intentionally absent.
No audio DMA registers are programmed.

The three original bitplanes and the sprite streams are copied to a cleared
137,216-byte Chip RAM allocation. Both halves of every Copper pointer are derived
from that allocation. The Copper generator writes the original 340-row color
sequence from the verified palette words; panning and sprite offsets use tables
recovered from the original code/data. The shift keeps the chained-sprite
terminator zero instead of writing a position byte into it. Updates are paced by
frame wrap. Timing and phase are not claimed identical to the original.

System takeover and restoration live in `src/main.s`. The program closes
graphics.library and exits with DOS code 20 if Chip RAM allocation fails,
before taking over the screen. On left-click, it stops its display DMA, restores
the OS Copper/View and its saved display DMA bits, then frees the buffer.
Existing audio DMA channels and interrupt vectors are not used by Refined.

## Verification

- Built through the shared VS Code task definitions using vasm and vlink. Local
  vlink 0.17 warns that it ignores `-kick1`; both tested Kickstart profiles boot.
- Copperline 1.4.0: A500/KS1.3 PAL direct and bootable ADF with 512 KiB Chip RAM
  and no expansion; original bitmap, palette ramp and both sprite columns visible.
  Direct left-click exited with DOS return code 0.
- A500/KS1.3: booted a test disk with two consecutive AmigaDOS
  invocations, clicked out of both, and saw the AmigaDOS screen again. Direct
  launch with 1 MiB Fast RAM also displayed the graphics.
- A1000/KS1.2 PAL with 512 KiB Chip RAM: booted the Refined ADF after the
  Kickstart disk swap and displayed the animated scene.
- A test build asking for all 512 KiB as one allocation exited with DOS code 20
  without taking over the screen.
- The ADF's executable matches the locally built file. The historical original
  hashes unchanged. Sampled captures show the original effects, but the
  original and Refined frame sequences were not pixel-identical under the
  tested alignments. Actual hardware, NTSC and audio fidelity were not tested.

Next: validate animation phases/timing in a frame-relative trace, then decide
how to restore the original DMA sample playback and verify it independently.
