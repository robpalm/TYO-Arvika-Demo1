# TYO-Arvika-Demo1: display startup

Addresses refer to the unpacked image (base `$38000`). The order and side
effects below were checked by stopping at each return site in Copperline 1.4.0
(A500, Kickstart 1.3, PAL, 512 KiB Chip RAM + default 512 KiB slow RAM, ADF boot).
The raw trace is in `analysis/generated/sabb/startup-trace.json`.

| Call site → target | Role | Verified result on return |
|---|---|---|
| `$56000 → $569B6` | Initialize sprite position/control words | Four chained sprite streams at `$5B000`, `$5B3C0`, `$5C000`, `$5C3C0`; 14 records of 68 bytes per stream, then a zero terminator. Only header bytes differ from the unpacked image. |
| `$56006 → $561AE` | Install the first Copper list | Opens graphics.library, saves its old list pointer at `$56414` and changes the list slot at library base + `$32` to `$5642E`. |
| `$5600C → $56864` | Prepare the second list's color ramps | Writes palette data into the value slots beginning at `$50006`, `$5000A` and `$5000E`. Register/WAIT words are built by the next call. |
| `$56012 → $563BE` | Complete the second Copper list | `$50000–$51543` contains 340 × 16-byte WAIT/palette blocks, then `$FFFFFFFE`. Checked each block for its WAIT word/mask and writes to COLOR05–07. |

## Display and assets

The first list at `$5642E` configures three playfield bitplanes
(`$60000`, `$6A000` and `$74000` at startup) and four sprite pointers.
Its final instructions set COP2LC to `$50000` and strobe COPJMP2.
The sampled main-loop passes changed both the bitplane pointers and sprite
position words. The three plane addresses start a **640 × 512 bitmap** with
80 bytes per row. In a one-frame Copperline bus trace, 271 complete lines had
69 bitplane transfers (23 words per plane). The 46 fetched bytes plus the
Copper's `$22` bytes of modulo yield an 80-byte row pitch. The apparent
46-byte fetch is not the full width of the underlying artwork.

An offline render using the initial eight colors reproduced the shape of the
playfield in a native 358 × 272 framebuffer at 18.1 emulated seconds. The
matching rectangle began at bitmap pixel (32, 214): all 12,637 nonzero
bitmap pixels overlaid nonblack pixels in the screenshot, and all 389 visible
pixels of unchanged colors 1–3 matched in position and color. The rest of the
screenshot also includes sprites and scanline palette changes. The raw trace
and reference crop are in `analysis/generated/sabb/`.
[Asset inventory and full preview](../assets/display/README.md).

![THE YOUNG ONES, decoded from the attached hardware sprite planes](../assets/preview/the-young-ones-sprites.png)

The two vertical titles use the same raw graphic data. The preview places
the 14 records side by side, combines the two attached two-bitplane sprites,
and uses COLOR17–31 from the original first Copper list. Each 68-byte record
contains a four-byte sprite header and 16 lines of four graphics bytes.
Every previewed pixel word matched both the original unpacked data and the
bytes after sprite initialization. The preview is not a screenshot or build
input.

After display setup, `$56018–$56063` assigns both Paula channels 0 and 1
the same start pointer `$38000`, length `$8A01` words and period `$0166`.
This establishes a raw DMA sample path for these channels, not a tracker
module. Nothing was exported as audio.

## Next restoration slice

The verified graphics are ready to drive a relocatable display-only build.
Keep the display buffers and Copper lists in owned Chip RAM, patch both words
of each DMA address, and separate Copper generation from system takeover.
The original exit at `$560A6` installs `$5A000` rather than reusing the pointer
saved at `$56414`; Refined should restore the actual caller's display state
instead of copying that exit convention. No assembled source has been changed
in this pass.
