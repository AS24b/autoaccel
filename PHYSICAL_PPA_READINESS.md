# AutoAccel Physical PPA Readiness Audit

Audit date: 2026-12-10

## Executive finding

The repository is not ready to run OpenROAD physical-design experiments. It contains parameterized RTL and generic Yosys synthesis scripts/results, but no checked-in OpenROAD-flow-scripts setup, no SKY130 HD timing/physical libraries, no timing constraints, and no physical-design configuration. The current command environment is Windows 11 Home Single Language (25H2, build 26200.9974). OpenROAD, standalone ABC, OpenSTA, Yosys, and the PDK were not discoverable through the active PATH or the repository/workspace scan. Historical logs show that OSS CAD Suite/Yosys 0.70+16 was used for prior generic synthesis, but the logged installation path is not accessible in this audit environment.

No RTL or existing result was changed. No experiment was launched, no software was installed, and no formal-verification files were edited. The only new file is this audit.

## 1. Host environment

| Item | Finding | Evidence / limitation |
|---|---|---|
| OS | Windows 11 Home Single Language, 25H2, build 26200.9974 | Windows registry reports ProductName `Windows 10 Home Single Language`, DisplayVersion `25H2`, CurrentBuild `26200`, UBR `0x26f6`; command kernel version is `10.0.26200.9974`. |
| CPU | Intel64 Family 6 Model 154, GenuineIntel | `%PROCESSOR_IDENTIFIER%`; processor model name and physical core count were unavailable because WMI returned Access denied. |
| Logical processors | 12 | `%NUMBER_OF_PROCESSORS%`. This is the available logical processor count; physical core count is not confirmed. |
| Available RAM | Approximately 3,641 MB at audit time | Windows `\Memory\Available MBytes` performance counter. `systeminfo` and WMI queries for total physical RAM returned Access denied, so installed total RAM could not be confirmed. |

## 2. Tool and PDK availability

Executable lookup used Windows `where` against the active PATH. A repository/workspace scan searched for OpenROAD/flow files and SKY130 libraries, LEFs, SDCs, and platform configs.

| Tool / data | PATH result | Version / path evidence |
|---|---|---|
| OpenROAD | Not found | No executable path or current version available. |
| Yosys | Not found | Historical logs identify Yosys `0.70+16` (git `3bb533450`). The log's OSS CAD Suite path points under `C:\Users\anshi\Downloads\oss-cad-suite-windows-x64-20261014\oss-cad-suite\bin`, but that location was inaccessible to this audit, so current installation and executable path are unverified. |
| ABC | No standalone `abc` or `yosys-abc` found | Historical generic synthesis logs show Yosys/ABC activity in older logs; current tracked `run_synthesis.py` does not invoke ABC explicitly. No standalone executable path/version verified. |
| OpenSTA | Neither `sta` nor `opensta` found | No version or executable path available. |
| SKY130 HD | No PDK installation established | No SKY130 HD `.lib`, `.lib.gz`, `.lef`, or platform configuration was found in the AutoAccel repository or workspace scan. No installed-library path or corner/version can be identified. |
| OpenROAD-flow-scripts | Not found in the repository/workspace scan or checked common locations | No flow checkout, `flow.tcl`, platform `config.mk`, or flow Makefile is present in AutoAccel. A system-wide absence cannot be proven from the restricted environment. |
| Other utilities | Git is available at `C:\Program Files\Git\cmd\git.exe`; `make`, `klayout`, and Python were not found by the PATH lookup used here | Their absence from PATH does not prove they are absent from every location. |

The historical log path is evidence of a prior tool environment, not a guarantee that the same binaries remain installed or usable. No attempt was made to access or modify Siddhesh's formal results.

## 3. RTL inventory and configurations

### Conventional multiplier

- Source: `rtl/multiplier/conventional_multiplier.sv`
- Top module: `conventional_multiplier`
- Parameter: integer `N`, default `8`
- Ports: `A[N-1:0]`, `B[N-1:0]`, `P[2*N-1:0]`
- Existing synthesis width list: `8, 16, 32, 64` in `scripts/run_synthesis.py`.

### Single-level Karatsuba multiplier

- Source: `rtl/multiplier/PARAMETERIZED_MUTLIPLIER.sv`
- Top module: `karatsuba_multiplier`
- Parameter: integer `N`, default `8`; RTL requires even `N >= 2`
- Existing synthesis width list: `8, 16, 32, 64`.
- The implementation splits the inputs once into high and low halves, computes `P0`, `P2`, and the sum product `P1` with `*` operators, then recombines. The half multiplications are not recursive instances of `karatsuba_multiplier`; this is a single-level Karatsuba implementation.

### Recursive Karatsuba multiplier

- No separate recursive RTL module or recursive top was found in the tracked repository or workspace source scan.
- No recursive parameter configuration can be reported. The existing `karatsuba_multiplier` should not be labeled recursive based on the current RTL; it does not recursively instantiate itself.

### Wrapper

- `rtl/multiplier/multiplier_equiv_wrapper.sv` defines `multiplier_equiv_wrapper`, default `N=8`, which instantiates both existing designs. It exposes separate conventional/Karatsuba outputs and is an equivalence wrapper, not a candidate implementation top.

The repository's current synthesis sweep covers two implementations at four widths (8 runs), not three architectures or a 12-run physical matrix. The exact physical experiment matrix remains to be specified once the recursive design and flow target are available.

## 4. Existing synthesis scripts, results, and timing libraries

`scripts/run_synthesis.py` selects the conventional or single-level Karatsuba top, applies each width with `hierarchy -chparam N`, and runs:

```text
proc; opt; techmap; opt; stat
```

It writes logs to `results/<architecture>_N<width>_yosys.log` and rewrites `results/baseline.csv`. The existing script therefore overwrites files in the existing PPA results directory when run. It performs generic logic synthesis/statistics: it has no SKY130 cell mapping, timing constraints, OpenSTA timing analysis, floorplan, placement, CTS, routing, or physical parasitic extraction. It must not be used unchanged for the requested new experiments if existing results are to be preserved.

The checked-in results include generic cell-count CSVs and historical Yosys logs. The newer `*_yosys.log` command lines corroborate `proc; opt; techmap; opt; stat`. Older `conventional_yosys.log` and `karatsuba_yosys.log` also describe generic Yosys synthesis and include ABC-related output, but no technology library mapping or timing analysis. Generic cell counts are not SKY130 area or routed PPA measurements.

No timing library files (`.lib` / `.lib.gz`) or physical abstracts (`.lef`) were found in the repository/workspace. No corner (such as `tt_025C_1v80`), clock period, input/output delay, load, or transition constraint is defined in the current scripts. Thus there are no existing SKY130 timing libraries to inspect and no existing timing setup to reuse.

## 5. OpenROAD-flow-scripts reuse assessment

The RTL source files can serve as inputs to a later OpenROAD-flow-scripts setup. The existing flow itself cannot be reused for physical PPA because it is only a generic Yosys synthesis/stat script. There is no ORFS checkout or SKY130 HD platform in this project, and no physical constraints or flow configuration. A later setup will need an isolated output directory or a new script/configuration so it does not overwrite the established submission results.

The existing tracked commit can be preserved as the ISQED baseline. Do not alter it while building a physical-PPA environment; use a separate branch or worktree when implementation work is authorized. This audit did not create a branch or worktree.

## 6. Missing dependencies / blockers

Confirmed blockers for a local physical run are:

1. OpenROAD executable and OpenROAD-flow-scripts checkout.
2. SKY130 HD PDK platform data, including timing `.lib` corners and physical LEF data; a consistent PDK revision/platform configuration is not identified.
3. OpenSTA (if not supplied through the selected ORFS distribution) and a compatible Yosys/ABC toolchain.
4. Flow configuration and constraints: clock/IO assumptions, die/core sizing, utilization, corner selection, and required output/report paths.
5. A recursive Karatsuba RTL implementation/top, if the requested 12 experiments are meant to compare three architectures across four widths.
6. A results-isolation plan: current `run_synthesis.py` writes into the existing `results` paths.

No software was installed and no dependency download was attempted.

## 7. Git and submission baseline

- Repository: `autoaccel`
- Branch: `main`
- Current commit (`HEAD`): `40bc0f756ca35da1627bd33da9688f5afe635eba`
- Commit subject: `Clean generated artifacts and track formal wrapper`
- `HEAD` matches `origin/main` at audit time.
- Tracked working-tree changes: none were shown by `git status --short`.
- Pre-existing untracked entries at audit start: `N16_FORMAL_INVESTIGATION.md`, `formal/`, `results/formal_N16.log`, `results/sby_N16/`, and `results/sby_N8/`. These were left untouched. The formal entries are not part of the current commit and may be Siddhesh's ongoing verification work; they should remain untouched.
- This report is a new untracked audit artifact. No tracked file, RTL, existing PPA result, formal artifact, branch, or commit was changed.

The ISQED baseline remains the current `HEAD`; the tracked RTL and scripts were not changed during this audit.

## 8. Recommended next steps (not performed)

1. Confirm whether the physical matrix is intended to be two existing architectures or three including recursive Karatsuba; the recursive RTL is currently missing.
2. Select a supported Linux execution environment for ORFS and SKY130 HD, then install or expose the required toolchain only after authorization.
3. Preserve `main`/the submission commit and stage physical-flow work on a separate branch or worktree.
4. Build a dedicated SKY130 HD configuration with explicit library corner, clock/IO constraints, and output directory separated from `results/`.
5. Run a smoke test only after authorization, then execute the planned experiments serially with tool versions and PPA reports captured.
