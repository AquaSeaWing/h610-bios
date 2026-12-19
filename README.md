# h610-bios — SSTC-H61MSA20 / H610M-HDV-2M2 LARIT BIOS mods

Greg the i9 bee hive board: SSTC (Allied) H610M-HDV-2M2 V2.0A, AMI Aptio V,
BIOS 2025-06-09, ME 16.1.25.1917, microcode B0671 0x12C (13900K safe).
Verified live Dec 18 2026: i9-13900K POSTs, 8P+16E, PCH H610 B1 consumer ME.

## Images (bios/parts/<name>/part-00..03 — decode with scripts/decode.sh)

Each 16MB image is xz-compressed, base64-encoded, and split into 3MB parts
(whole-file push 413s). Reassemble one image with:

    cat bios/parts/<name>/part-* | base64 -d | xz -d > <name>.bin

or run `scripts/decode.sh` to rebuild all four and print SHA256s.

| File | What | SHA256 of .bin |
|---|---|---|
| base-H61MSA20.bin | Original USB image, restore image | 4d16a524389d0bf37bf91d1325cd68d93538a87f19a352db3874dcdf30d6a866 |
| v1-larit-logo.bin | Flash #1: bee+dragon 378x100 logo only. Flashed + booted Dec 18 (AMI logo still at POST) | 075c60b0e5d1d4734327c83abdfdc4509d1b64c5e03a9e778fb89cb499953082 |
| v2-larit-logo-text.bin | Logo v2: emblem + gold LARIT text (not flashed) | aa10d6e8e2b9e4c7d4562d8f8a715d22bea57c4f9d147a63d45bb10ca24a3dfb |
| v3-pentagram-v2.0B.bin | Flash #2: pentagram website logo, de-OEM TSE backgrounds, DMI version V2.0A -> V2.0B | 36a9ada1b48e35934afa7deed58214c3e65a83ce861e26e103b6450d2260f392 |
| v4-bartlett-experimental.bin | EXPERIMENTAL: v3 + D0670 Bartlett microcode (see below). NOT flashed, POST not guaranteed | e2bf90f541323c6641bdc17ba89cb95238f12edca92fe2149d9f07fff1f4b2a6 |
| v5-pl-unlock.bin | v3 + PL defaults capped 65W (see below). Load Optimized Defaults after flash | 00dfdbb24f31f4167d318f321e70ad40024f255c33213677a01e4db036510d30 |
| v6-bee-only.bin | v5 + Active P-cores default 1, E-cores All (1P+16E bee hive, see below). Load Optimized Defaults after flash | 0b528283467bb97168ec1a1c72162096a3e4f6d5f97531400af7be9bd4bac945 |
| v7-all-p-off-test.bin | EXPERIMENTAL TEST: v6 + Per Core Disable default Enabled + Processor Disable[0..15] default checked (all P threads off, 16E only if it POSTs). May NO-POST, CMOS clear will NOT fix (see below) | 98cd23658791e8fb2dba3eefe5e704066a47dae41e64180d5fdd8324ec937a2f |
| v8-experimental.bin | EXPERIMENTAL: v6 + darker TSE backgrounds/logo, small bee, V2.0C, Larit Labs manufacturer, BIOS date 12/18/2026 (see below). NOT flashed | e78511432a6d5de4983b10f424d4a4d53c7826b7a58d860bbebeb70ee6379c4c |

| v9-asrock-transplant.bin | EXPERIMENTAL TRANSPLANT: v8 + ASRock H610M-HDV/M.2 R2.0 AMITSE/Setup/EZ UI set, V2.0D (see below). NOT flashed, may NO-POST / Setup blank | 725e393e353dd53ad0896df515dddb0e1595cb5e482a72d38d140dc03d8781c1 |

| v10-asrock-retry.bin | EXPERIMENTAL RETRY: v9 + ASRock AMITSESetupData/AmiSync/PlatformSetup + FanTuning/MemoryInfo/NCT6796/OEMBOARD, V2.0E. v9 POSTed, Setup blank. NOT flashed, may NO-POST / Setup blank | c36081fa759f3d68c0773dbaa6d9ff41fe30516ce69b8b725c0958f1b3fea3c6 |

## v10 ASRock retry — EXPERIMENTAL, read before flashing

**WARNING: may NO-POST or Setup blank like v9. Programmer restore v8/v7/base mandatory. CMOS clear / Load Optimized Defaults first boot (old SSTC NVRAM shape). Verify RAPL 65W in Linux before load.**

v9 result Dec 18: POSTs, Setup blank cursor blink. Likely cause: v9 kept SSTC AMITSESetupData fe612b72 (0x15d8f) mismatched to ASRock AMITSE/Setup. v10 replaces it with ASRock (0x19474), plus AmiSyncSetupData, PlatformSetup, and adds FanTuningDxe, MemoryInfoDxe, NCT6796DSmm, OEMBOARDSmm. Base v8, DMI V2.0E 121826, Larit Labs. Descriptor/ME identical.

## v9 ASRock transplant — EXPERIMENTAL, read before flashing

**WARNING: may NO-POST or boot with blank/broken Setup. Programmer restore
of v7/v8/base is the recovery path. Do not flash without programmer in hand.**

Based on **v8** (Larit Labs, 12/18/2026; DMI bumped V2.0C -> V2.0D).
Donor: ASRock H610M-HDV/M.2 R2.0 BIOS 9.01 official ROM
(sha256 a3f6e9196cabd6f69defa0090b565e00ae74de2a249ab6dab6ec970268cde693).
SSTC descriptor/ME/microcode/drivers kept; only the DXE UI set transplanted:

- Replaced: Setup HII 899407d7 (0xecaaa -> 0x190f8a), AMITSE/BootManager
  b1da0adf (0x12d14 -> 0x5e0a3, ASRock Easy Setup), small Setup e6a7a1ce.
- Added: 393 ASRock-only files referenced by ASRock AMITSE (icon/theme
  freeforms + iFlashDxeBin), plus EzConfigDxe and AAFTblDxe.
- Removed: SSTC Skia TSE a2df5376 and orphaned SSTC TSE backgrounds
  (3dd936f6/e3ba1793/e3ba17aa) — needed for size and to avoid two TSEs.
- DXE FV rebuilt (0xdc1000 -> 0xf2b000), LZMA recompressed 4,949,985 B,
  grown into outer FV free space (file 0x4910c0, ends before 0x990000).
  FFS/FV checksums recomputed; re-parsed clean, 829 files, 0 bad checksums.
- Descriptor+ME (0..0x3D9000) byte-identical to v8/base. Diff confined to
  DXE compressed file region 0x4910d0..0x9498d0.
- NOT transplanted: ASRock FanTuning/MemoryInfo/NCT6796 SMM etc.
  (board-specific SuperIO) — ASRock Setup pages depending on them may be
  blank or crash. ASRock Setup defaults replace v5/v6 PL/core defaults:
  verify RAPL/lscpu in Linux, cap 65W there before any load on H610 VRM.
  Existing NVRAM (AMITSESetup) is SSTC-shaped; Load Optimized Defaults /
  CMOS clear may be needed, and may still not render.
- Parts: bios/parts/v9-asrock-transplant/part-00..04 (5 parts, less
  compressible). Reassemble as usual. NOT flashed yet.

## v8 experimental — read before flashing

Based on **v6 bee-only** (PL 65W defaults + Active P-cores default 1 +
pentagram), NOT v7 all-P-off. ASRock H610M-HDV/M.2 R2.0 TSE/UI transplant
assessed and **not done**: donor TSE depends on its matching Setup HII +
AMITSESetupData access table; swapping without them risks a Setup that will
not render (same gating hit in v5). In-place edits instead:

- TSE backgrounds (E3BA1793 / 3DD936F6 JPEG, E3BA17AA PNG) darkened ~28%,
  redrawn text `LARIT // H610M-HDV-2M2  V2.0C` + `Larit Labs  2026-12-18`,
  small bee. Exact-size replacement (JPEG COM / PNG tEXt padding).
- Boot logo (52BF7D53, 378x100 BMP): `AQUALABS / LARIT V2.0C` + small bee.
- Same-length string patches in DXE: `SSTC Technology Inc.` ->
  `Larit Labs          ` (x4, SMBIOS system/board/chassis manufacturer +
  sign-on), `V2.0B 090625` -> `V2.0C 121826` (DMI version),
  BIOS dates `06/09/2025`, `04/15/2025` (x3 ASCII + x1 UTF-16) and SMBIOS
  release `12/12/2012` (x2) -> `12/18/2026`. AMI vendor string
  (`American Megatrends International, LLC.`) left unchanged.
- White TSE panel colour is hardcoded in AMITSE/Skia resources — not changed;
  backgrounds/logo only are darker.
- Verification: descriptor+ME (0..0x3D9000) byte-identical to base; diff vs
  v6 confined to DXE compressed section (0x491245..0x827B7B) + PEI compressed
  section (0xC81674..0xCAFEE1); LZMA round-trip exact; images re-extracted
  and decoded; FFS headers/sizes unchanged (file checksum byte 0xAA = none).
- Caveats: v6 defaults did not visibly bite live (Setup showed 8P+16E, RAPL
  300W) — after flashing, Load Optimized Defaults, then verify lscpu/RAPL
  in Linux and cap at 65W there before any load. Programmer backup mandatory;
  restore base or v6/v7 if it misbehaves. NOT flashed yet.

## v7 all-P-off TEST — EXPERIMENTAL, read before flashing

v6 + Setup IFR default patches: **Per Core Disable Configuration default
Disabled -> Enabled** (options at IFR 0x5F5A8/0x5F5AF) and **Processor
Disable checkboxes 0..15 default checked** (checkbox flags byte 0x00 -> 0x03
at IFR 0x6126A + i*0x35; VarOffsets 0x35F..0x36E). Checkboxes 16..31
(VarOffsets 0x36F..0x37E) stay default unchecked. v5 PL 65W defaults, v6
Active P-cores default 1 (fallback setting), pentagram V2.0B unchanged.

Mapping assumption: checkbox i = logical processor i (each checkbox is
SuppressIf-gated on availability bitmap bit 1<<i, prompts are N/A strings).
On 13900K, logical 0..15 = 8 P-cores x2 HT and 16..31 = 16 E-cores under
both plausible enumerations (thread-interleaved or core-major); ordering
within the first 16 is unproven, the P/E split at 16 is the assumption.
If it POSTs: 16 E-cores only, 16 threads. Verify live (Setup / lscpu).

**WARNING: may NO-POST.** pcode acceptance of all P-cores disabled
(including BSP thread 0) is unproven. The defaults themselves are
all-P-off, so **CMOS clear / Load Optimized Defaults will NOT fix it** —
they re-apply the test defaults. Recovery is programmer restore of
base-H61MSA20.bin or v6-bee-only.bin. Programmer backup mandatory before
flashing. After flashing, Load Optimized Defaults once to apply, then
verify core count before any load test.

## v6 bee-only — read before flashing

v5 + Setup IFR default patch: **Active Performance-cores default All -> 1**
(option default flags moved in Setup module at IFR 0x32827/0x328BF).
Active Efficient-cores stays default All; Per Core Disable Configuration stays
default Disabled; v5 PL 65W defaults and pentagram V2.0B unchanged.
Result after **Load Optimized Defaults**: 1 P-core (2 threads w/ HT) + 16 E-cores.

Why not 0 P-cores: firmware floor is 1 — Active Performance-cores OneOf is
Min 1, options All/7/6/5/4/3/2/1, no 0. The Processor Disable form has 32
per-logical-processor checkboxes, but prompt/mapping (N/A strings) and pcode
acceptance of all-P-disabled are unproven; blind defaulting those risks a
no-POST default that CMOS clear cannot undo (defaults themselves would be
bee-only), so not patched. Verify core count live after flash
(Setup CPU info / OS lscpu: expect 1P+16E, 18 threads with HT).

## v5 PL cap — read before flashing

Live Setup (Dec 18) hides Platform PL1/PL2 + Turbo Options (form ends at
Dual Tau Boost) despite unsuppressed IFR — AMITSESetupData gating, not safely
patchable blind. v5 instead patches Setup IFR **defaults** in the Setup module:
Package PL1/PL2 300000 -> 65000 mW (override already default Enabled),
Platform PL1/PL2 Enable default Disabled -> Enabled, Platform PL1/PL2 Power
default 0 -> 65000 mW. **After flashing, Load Optimized Defaults** or existing
NVRAM values (300W) persist. Verify cap live (RAPL/package power) before load.
Unlimited ICCMAX untouched.

All images 16,777,216 bytes. Descriptor + ME byte-identical to base in every mod;
verified by re-parse (UEFIExtract clean).

## v4 Bartlett experimental — read before flashing

- Microcode source: Intel's official Intel-Linux-Processor-Microcode-Data-Files,
  `intel-ucode/06-d7-00` (sha256 b44b64226a0592240216396f9de11a8cf63b55f7455f261dba342d2103b8e859).
  Blob header sig B0671, revision 0x137, date 2026-02-18, platform flags 0x36,
  total size 246,784, dword checksum sums to 0. Extended signature table lists
  B0671 + B0674 + **D0670** (Bartlett Lake P-core-only, family 6 model D7) —
  one blob serves all three.
- Splice: blob written into microcode-FV padding file at file offset 0xB50000
  (was all 0xFF); FIT microcode entry 7 repointed 0xFFAAB400 -> 0xFFB50000.
  All other FIT entries and microcodes untouched; old B0671 rev 0x12C blob remains
  in the microcode file. Side effect: 13900K early microcode becomes rev 0x137.
- Diff vs v3 confined to 0xB4A1F1 (FIT entry) + 0xB50000..0xB8C3FF (blob).
- **POST not guaranteed**: base firmware has zero D0670 references (no CPU-init /
  FSP / reference-code support found) — microcode alone may not POST a Bartlett.
  H610 (non-E) PCH support is also unproven; MSI Z690/Z790 and H610E industrial
  boards are the known-working routes.
- Flash only when a Bartlett chip is in hand. Programmer backup mandatory first.
  Restore image is base-H61MSA20.bin.

## Flashing

FPT software flash works on this board (open descriptor). Rename image to
H61MSA20.bin for the flash script. Keep base image as restore; programmer backup
is brick insurance.

## Menu unlock status

PL1/PL2, Active P/E-cores, turbo ratios, voltage offsets, memory OC exist in Setup
IFR and are conditional (override toggles), not OEM-suppressed. Visibility gating
if any lives in proprietary AMITSESetupData access table — AMIBCP route, not blind
patched. Unlimited ICCMAX (512A) defaults never touched: H610 VRM would die.
Base firmware has no D0670 CPU-init reference; v4 adds microcode only.
