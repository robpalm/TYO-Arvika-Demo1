# Refined: PAL timing and original audio

Copperline 1.4.0 CPU/beam traces showed one animation update per emulated
PAL frame (~20 ms): 12 frames on original A500/KS1.3, 8 on original
A1000/KS1.2, and 3 on A500 Refined with audio. The original waits for raster
line 297; Refined updates around line 7. Both poll the beam rather than
using a graphics interrupt. This measures emulated time, not the playback
speed of a specific physical machine or display.

The initial horizontal repeat should start at the curve originally at
`$565A4`, independently of the curves in the later 100-update sequence.
With that correction, 360 successive states matched: bitplane offset,
fine-scroll value, and the leading X positions of both sprite columns.
That is an exact state comparison, not a byte-identical frame capture.

Refined plays the same 70,658 signed PCM bytes as the original, in both
Paula channels 0 and 1, with period `$0166` and volume `$40`. It reserves
the channels through [audio.device](https://d0.se/autodocs/audio.device/OpenDevice)
at the lowest allocation priority; if unavailable it runs silently. It
disables its DMA and releases the channels on exit. The bitplanes and PCM
load directly into a Chip RAM HUNK; only Copper and sprite buffers are
allocated separately. See [sample provenance](../assets/audio/README.md).

The loop measured 7.132 s on the original and Refined in Copperline.
A500/KS1.3 and A1000/KS1.2 ADF captures contained the same sample passages
(r = 0.966–0.983 across three aligned one-second windows compared with the
original A500 capture); the full mixer output was not byte-identical. Direct
A500 launch still returned DOS code 0 on left click. 22 Python tests passed.
Real hardware and NTSC were not verified.
