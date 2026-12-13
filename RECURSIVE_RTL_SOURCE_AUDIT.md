# Recursive Karatsuba RTL Source Audit

Audit date: 2026-12-10

## Executive finding

The discrepancy is explained by a stale local clone. The checked-out repository has only two multiplier implementations, but the configured public remote now contains a third implementation: `rtl/multiplier/karatsuba_recursive.sv`, top `karatsuba_recursive_multiplier`, with `N` defaulting to 8 and `THRESHOLD` defaulting to 8. The file is present on remote `main` at `947df247a26c224bf9142934a8205eb60b721c1a`; GitHub reports it was added in `a1e05ff5750cf1ee938ece40f48a13575d4a7fb7`.

The upstream SKY130 PPA driver explicitly synthesizes all three architectures at N=8, 16, 32, and 64. The checked-in upstream `sky130_baseline.csv` contains four `karatsuba_recursive` rows and points to one corresponding synthesis log per width. Therefore the recursive RTL used for the upstream mapped results is recoverable from the public remote without altering the existing local source. It was read from the remote into the inspection output only; it was not downloaded into or written over the AutoAccel working tree.

The implementation matches the requested architectural description (recursive split/recombine above a conventional threshold-8 base case), but the exact ISQED paper revision cannot be verified from this repository: no paper manuscript is present, and the remote commit that added the code is titled “Finalize AutoAccel ISSCC 2027 submission.”

## Repository refs and history

### Local clone

- Checked-out branch: `main` at `40bc0f756ca35da1627bd33da9688f5afe635eba` (`Clean generated artifacts and track formal wrapper`).
- Local refs: `main`, `origin/main`, and `origin/HEAD -> origin/main`; all point to the same commit. No other local or remote-tracking branches were listed.
- Local tags: none.
- Local reachable history: 35 commits. Reflog contains the local history and its existing push/clone updates. `git fsck --full --no-reflogs --unreachable` reported no unreachable objects, so there is no hidden dangling recursive commit in this clone.
- Searches of all locally available source files and all commits found no `THRESHOLD`, `karatsuba_recursive_multiplier`, or recursive Karatsuba implementation.

### Configured public remote

- Remote: `https://github.com/AS24b/autoaccel.git`.
- A read-only `git ls-remote --heads --tags` query returned one branch, `main` at `947df247a26c224bf9142934a8205eb60b721c1a`, and no tags.
- The local `origin/main` ref is stale relative to that remote head; it remains at `40bc0f756ca35da1627bd33da9688f5afe635eba`. No fetch or branch switch was performed.
- The remote recursive RTL path history has one reported commit: `a1e05ff5750cf1ee938ece40f48a13575d4a7fb7`, dated 2026-10-31, subject “Finalize AutoAccel ISSCC 2027 submission”; the commit marks `rtl/multiplier/karatsuba_recursive.sv` as added.
- The current remote tree contains the recursive RTL blob `c9fdcaef208815bc9fe3907e6f1ab0532b01eed2` at that path.

## Architecture inventory

| Architecture | RTL path | Module / parameters | Git location | Supported widths and PPA configuration | Match to stated research architecture? |
|---|---|---|---|---|---|
| Conventional | `rtl/multiplier/conventional_multiplier.sv` | `conventional_multiplier`; parameter `N`, default 8 | Present at local `main` commit `40bc0f7…`; also present at remote `main` `947df247…` | RTL is parameterized by N. Existing/upstream PPA sweep uses N = 8, 16, 32, 64. PPA top is `conventional_multiplier`, with `hierarchy -chparam N <width>`. | Yes. It is the shift-and-add partial-product multiplier described in the project README. |
| Single-level Karatsuba | Local: `rtl/multiplier/PARAMETERIZED_MUTLIPLIER.sv` (filename contains the existing `MUTLIPLIER` typo). Upstream: `rtl/multiplier/PARAMETERIZED_MULTIPLIER.sv`. | `karatsuba_multiplier`; parameter `N`, default 8; RTL requires even N >= 2. It splits once and uses `*` for each subproduct, with no recursive self-instantiation. | Local file is in `main` at `40bc0f7…`; history includes `aa863ca5011471e2e747d2364c297c03a0e604a2` (“Add parameterized Karatsuba multiplier module”). Correctly spelled upstream path is present at remote `main` `947df247…`. | Existing/upstream PPA sweep uses N = 8, 16, 32, 64. PPA top is `karatsuba_multiplier`, with N set by the sweep; other parameters are not present. | Yes. This is the single-level three-product split. |
| Recursive threshold-based Karatsuba | `rtl/multiplier/karatsuba_recursive.sv` | `karatsuba_recursive_multiplier`; parameters `N=8`, `THRESHOLD=8`. For N <= threshold, instantiate `conventional_multiplier`; otherwise recurse for low/high half products and use a conventional multiplier for the `(N/2+1)`-bit middle product. | Absent from local refs/history. Present on remote `main` `947df247…`; added in `a1e05ff5750cf1ee938ece40f48a13575d4a7fb7`. | PPA driver sets top `karatsuba_recursive_multiplier` and sets N to 8, 16, 32, 64. It does not override THRESHOLD, so the RTL default 8 is used. Source requires even N >= 2 and the recursive halving path must preserve legal even child widths. The source and README identify 8/16/32/64 as the verified/measured widths. | It matches the stated recursive/threshold-8 architecture. Whether this is byte-for-byte the ISQED submission revision is unconfirmed; the available remote history labels its introduction as an ISSCC 2027 submission. |

All three designs use unsigned N-bit operands and return a full 2N-bit product in the upstream README/source. The recursive RTL does not simply wrap the current single-level module: its half-width `Z0` and `Z2` products recurse, while its middle product is deliberately conventional at width `N/2+1`.

## PPA script, result CSVs, and logs

### Local checkout

- `scripts/run_synthesis.py` configures only two architectures: conventional and single-level Karatsuba.
- `results/baseline.csv`, `results/comparison.csv`, and `results/architecture_recommendations.csv` contain only `conventional` and `karatsuba` rows. The baseline has 8 rows total: two architectures at widths 8, 16, 32, and 64.
- The local `conventional_N*_yosys.log` files use top `conventional_multiplier`; local `karatsuba_N*_yosys.log` files use top `karatsuba_multiplier`. The logs show generic Yosys synthesis, not a third recursive run.
- No local PPA CSV or synthesis log identifies a recursive source path or threshold parameter.

### Upstream remote at `947df247…`

The read-only inspection of `scripts/run_sky130_ppa.py` found three configurations:

1. `conventional` -> top `conventional_multiplier` -> `rtl/multiplier/conventional_multiplier.sv`.
2. `karatsuba_single` -> top `karatsuba_multiplier` -> `rtl/multiplier/PARAMETERIZED_MULTIPLIER.sv`.
3. `karatsuba_recursive` -> top `karatsuba_recursive_multiplier` -> both `conventional_multiplier.sv` and `karatsuba_recursive.sv`.

The driver sets `WIDTHS = [8, 16, 32, 64]`, applies each width using `hierarchy -top <top> -chparam N <width>`, and writes `sky130_baseline.csv`, `sky130_comparison.csv`, and per-run logs under `results/sky130_logs/`. The recursive parameter `THRESHOLD` is omitted from `-chparam`, so its module default of 8 is active. Each recursive CSV row references the correspondingly named `karatsuba_recursive_N<width>_sky130.log`.

The upstream `sky130_baseline.csv` recursive rows report:

| N | Area (µm²) | Mapped cells | Delay (ps) | Logic depth | Static leakage (nW) | Referenced log |
|---:|---:|---:|---:|---:|---:|---|
| 8 | 2,862.75 | 462 | 3,629.06 | 29 | 1.2413 | `results/sky130_logs/karatsuba_recursive_N8_sky130.log` |
| 16 | 12,781.01 | 2,248 | 6,871.16 | 52 | 5.2491 | `results/sky130_logs/karatsuba_recursive_N16_sky130.log` |
| 32 | 44,480.16 | 7,141 | 12,208.25 | 92 | 18.9988 | `results/sky130_logs/karatsuba_recursive_N32_sky130.log` |
| 64 | 145,170.48 | 24,322 | 18,010.81 | 131 | 60.1316 | `results/sky130_logs/karatsuba_recursive_N64_sky130.log` |

This is strong repository evidence that the upstream recursive module/top above supplied the recorded SKY130 mapped rows. These are pre-layout mapped metrics from the project's Yosys/ABC script, not OpenROAD routed physical results. The current local CSVs and logs are from the older two-architecture state and cannot be used to reproduce or attribute the recursive measurements.

## Can the original be recovered without modifying it?

Yes. The exact recursive RTL is present in the public remote commit history, and its content was inspected without saving it locally. Its source is recoverable from the immutable introducing commit or current upstream `main`. The safer recovery path is to export that file (and the associated versioned PPA script/results needed for provenance) into a separate temporary directory or worktree after approval. Do not replace the local single-level file or move the ISQED baseline branch to the newer remote head as part of recovery.

## Provenance limitation and recommended next step

The source and mapped CSV establish that recursive threshold-8 RTL produced the remote project's reported recursive PPA rows. They do not by themselves prove that this is the exact source version used in an ISQED manuscript. The only manuscript-related artifact found in the local project was none; the remote source-introduction commit is labeled ISSCC 2027. Before using the RTL/results for an ISQED comparison, compare the immutable remote file/blob and CSV against the manuscript's archived revision or supplementary artifact. No files were fetched into the working tree, and no RTL, results, refs, or branches were changed in this audit.

## References

- [Upstream AutoAccel README at the audited remote head](https://github.com/AS24b/autoaccel/blob/947df247a26c224bf9142934a8205eb60b721c1a/README.md)
- [Recursive RTL at its introducing commit](https://github.com/AS24b/autoaccel/blob/a1e05ff5750cf1ee938ece40f48a13575d4a7fb7/rtl/multiplier/karatsuba_recursive.sv)
- [Recursive RTL at the audited remote head](https://github.com/AS24b/autoaccel/blob/947df247a26c224bf9142934a8205eb60b721c1a/rtl/multiplier/karatsuba_recursive.sv)
- [Upstream SKY130 PPA driver](https://github.com/AS24b/autoaccel/blob/947df247a26c224bf9142934a8205eb60b721c1a/scripts/run_sky130_ppa.py)
- [Upstream recursive SKY130 baseline CSV](https://github.com/AS24b/autoaccel/blob/947df247a26c224bf9142934a8205eb60b721c1a/results/sky130_baseline.csv)
