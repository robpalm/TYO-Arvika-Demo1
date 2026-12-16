# TYO-Arvika-Demo1: first-pass analysis

The repository's original and settings were left unchanged. `src/main.s` is
still the template smoke test, not a reconstruction.

| Finding | Evidence |
|---|---|
| Original | `original/TYO-1988`, 85,380 bytes; SHA-256 `87b6cb4dd128a2bea15031d61ed4c155e539e042314a410d02c8328e40eb04d7` |
| Container | Amiga HUNK: 85,320-byte CODE and 4-byte BSS; IRA reports zero RELOC32 entries |
| Packing | SABB backwards bitstream; the existing Demo 2 decoder consumed it and verified its embedded checksum |
| Unpacked image | 290,816 bytes at `[$38000, $7F000)`; SHA-256 `f813a506f8a239d7fcd4d8fce0f4b257821338846e5c4b6e7b4f4cc871f9b2d3` |
| Payload entry | `$56000` (file offset `$1E000` within the unpacked image). The loader jumps here after its checksum check. |

The standard template analyzer reports `expected one hunk numbered 0`:
its verifier only supports one CODE hunk. That does not indicate a damaged
original. The report remains a record of what that tool supports. The SABB
pass was done separately using the existing Demo 2 script, without copying
a packing recipe from another demo into `demo.json`.

## Runtime reference

The bootable `build/TYO-1988.adf` contains an executable identical to the
original by `cmp`. Booted on Copperline 1.4.0, A500/Kickstart 1.3, PAL and
512 KiB Chip RAM (plus the model's default 512 KiB slow RAM). At the first
instruction at `$56000`, a debugger read of the entire unpacked range matched
the decoded bytes. A separate boot reached the running demo and produced
`analysis/generated/sabb/original-a500.png` at 18 emulated seconds. These
checks do not establish music fidelity or compatibility on real hardware.

## Reproduce the local analysis

Run from the root of Demo 1 with IRA on PATH. The SABB step below uses the
existing sibling Demo 2 checkout (`tools/unpack.py` from its commit
`fb517116f5c5f41096e52e0f236a3792b48c2e94`); it is not a build dependency.

```sh
python3 tools/init-demo.py
python3 tools/analyze-demo.py
mkdir -p analysis/generated/sabb
python3 ../TYO-Arvika-Demo2/tools/unpack.py original/TYO-1988 analysis/generated/sabb/payload.raw
ira -BINARY '-OFFSET=$38000' -A analysis/generated/sabb/payload.raw analysis/generated/sabb/disassembly.asm
ira -INFO -A original/TYO-1988 analysis/generated/sabb/loader.asm
```

IRA's linear listing is a guide, not restored source: it also decodes data as
instructions. A focused entry listing is available at
`analysis/generated/sabb/entry.asm`. The next pass should map the four calls
starting at `$56000` and separate display assets from code and sample data.
The write of `$38000` to `AUD0LCH` at `$56018` already anchors one audio
pointer. Prefer tracing the display setup before giving raw blocks asset names.
