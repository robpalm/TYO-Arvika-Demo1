# Original graphics assets

These are unmodified slices of the [verified SABB-decoded image](../../analysis/baseline.md),
not bytes sampled from a screenshot. File offsets in that image are the
addresses below minus `$38000`. The assets contain no music or samples.

| Asset | Original address | Bytes | SHA-256 |
| --- | ---: | ---: | --- |
| `playfield-plane-1.bin` | `$60000` | 40,960 | `e70fa619fcb56f3a655d597d53fbf8e4d9b07393f3d055e98f80e2e5ab49b2ec` |
| `playfield-plane-2.bin` | `$6A000` | 40,960 | `ec16f3e3d1f3dfcd57e6f622ebd96d39ca90b904e543c8073e9c90afc15d1e36` |
| `playfield-plane-3.bin` | `$74000` | 40,960 | `fa9a43b2841b6f1bc7957119893eb9c13cc1f161cce95894a82328118f1846da` |
| `sprite-pair-even.bin` | `$5B000`, duplicate at `$5C000` | 956 | `74ca9e6f7103fca2fa9c814a96577483accfea43361173ca4842df8b96871e1d` |
| `sprite-pair-odd.bin` | `$5B3C0`, duplicate at `$5C3C0` | 956 | `397ffaf55b1fc0f82739310eab6c7b8d98e740cbcbe9c2c97238c517e4ea0d83` |

## Playfield

The three planes form **one 640 × 512 bitmap**, 80 bytes per row per plane.
Bits are MSB first. Plane 1 contributes the low bit of each palette index.
The fixed preview uses the first Copper list's eight initial colors:
`000 ECA C1F 507 F0A F80 B52 FC7` (12-bit RGB). It shows the full artwork;
the original pans a smaller viewport across it and changes colors 5–7 by
scanline.

![Full original playfield, using the initial palette](../preview/the-young-ones-playfield.png)

## Sprites

The two files form one four-plane attached sprite pair. The original copies
the same pixels into left and right streams, but animates their position bytes
separately. A record is 4 bytes of position/control plus 16 rows of 4 bytes,
followed by the next record; the 14-record stream has a four-byte terminator.
On the original, the setup routine initializes the header fields before display.
See the [sprite sheet](../preview/the-young-ones-sprites.png) and the
[display map](../../analysis/display-map.md). The PNGs are for inspection,
not inputs to the assembler.

## Copper color ramp

`copper-ramp-rgb12.bin` contains 340 × 3 big-endian color words in COLOR05,
COLOR06, COLOR07 order. They are the value words from the second Copper list
at `$50000`, captured at `PC=$56018` after the original generated the list.
Refined rebuilds the corresponding WAIT and MOVE commands. This is display
data, not a raw copy of the complete Copper list.
SHA-256: `469f383f40a32bc0e41c98cde6bca4bacbc3dc1b16a879e3abde8730a9435ffa`.
