# DEVICE1 Verification Audit

Audit date: 2026-12-13

## Scope and safety

Inspected the workspace root and its AutoAccel project directories (`autoaccel`, `autoaccel-physical-ppa`, and `autoaccel-recovery`), including tracked source, testbenches, scripts, logs, and result artifacts. No RTL, testbench, PPA/synthesis result, or branch was changed. No formal run, simulator run, N=16 experiment, or software installation was performed. This report is the only file created by this audit.

The workspace includes two AutoAccel source trees: `autoaccel/` and `autoaccel-physical-ppa/`. `autoaccel-recovery/` contains a Git metadata directory but no checked out RTL/worktree files. The two source trees are different snapshots: the main `autoaccel/` tree contains conventional and single-level Karatsuba RTL; the physical-PPA snapshot also contains recursive Karatsuba RTL.

## Executive finding

For independent verification using only code available in the current workspace and feasible configurations, use the **main `autoaccel/` snapshot, N=8**, comparing its conventional and single-level Karatsuba multipliers. This pair has an existing successful N=8 formal-equivalence result (`autoaccel/results/sby_N8/PASS`). The Karatsuba testbench also instantiates N=8, 16, and 32, and the conventional testbench defaults to N=8, but no captured simulation PASS transcript was found. Thus the repository confirms a formal pass at N=8, not a simulation pass. For an independent run, use the existing N=8 simulation testbenches as the next step after restoring/locating a simulator; keep outputs in a new temporary results directory. The current PATH lookup did not find a simulator.

The N=16 decision is respected: this audit did not run or recommend N=16. The recursive implementation in the sibling physical-PPA snapshot has no dedicated SV simulation testbench in that tree, so it is not the best first target for independent verification.

## 1. Multiplier RTL and parameter support

All paths below are relative to the workspace root unless prefixed with `autoaccel/` or `autoaccel-physical-ppa/`.

| Design | RTL path | Module and parameters | Width support evidenced by RTL |
|---|---|---|---|
| Conventional | `autoaccel/rtl/multiplier/conventional_multiplier.sv` | `conventional_multiplier`, `N=8` default | Parameterized N-bit unsigned inputs / 2N-bit output; RTL has no explicit width guard. Synthesis sweep scripts use N=8,16,32,64. The conventional SV testbench defaults to N=8. |
| Single-level Karatsuba | `autoaccel/rtl/multiplier/PARAMETERIZED_MUTLIPLIER.sv` (filename typo is present) | `karatsuba_multiplier`, `N=8` default | Explicitly requires even N >= 2. Synthesis sweep lists 8,16,32,64; SV testbench top instantiates 8,16,32. |
| Comparison wrapper, not a multiplier implementation | `autoaccel/rtl/multiplier/multiplier_equiv_wrapper.sv` | `multiplier_equiv_wrapper`, `N=8` default | Instantiates conventional and single-level Karatsuba at shared N. |
| Conventional | `autoaccel-physical-ppa/rtl/multiplier/conventional_multiplier.sv` | `conventional_multiplier`, `N=8` default | Parameterized; sibling synthesis/PPA artifacts cover 8,16,32,64. |
| Single-level Karatsuba | `autoaccel-physical-ppa/rtl/multiplier/PARAMETERIZED_MULTIPLIER.sv` | `karatsuba_multiplier`, `N=8` default | Requires even N >= 2; sibling scripts/results cover 8,16,32,64. Filename spelling differs from main snapshot. |
| Recursive Karatsuba | `autoaccel-physical-ppa/rtl/multiplier/karatsuba_recursive.sv` | `karatsuba_recursive_multiplier`, `N=8`, `THRESHOLD=8` defaults | Requires even N; source comment states verified/measured widths 8,16,32,64 with threshold 8. This source is only in the physical-PPA snapshot in the current workspace. |
| Equivalence wrappers/harnesses | `autoaccel/rtl/multiplier/multiplier_equiv_wrapper.sv`; `autoaccel-physical-ppa/rtl/multiplier/multiplier_equiv_wrapper.sv`; formal harnesses listed below | Comparison structures, not implementations | Width follows N parameter. |

The literal `*` in the single-level Karatsuba RTL denotes subproducts; the module does not recursively instantiate itself. The recursive implementation is a separate architecture in the sibling snapshot.

## 2. Existing successful result evidence

| Configuration / method | Evidence found | Audit conclusion |
|---|---|---|
| Main snapshot, conventional vs. single-level Karatsuba, N=8 formal equivalence | `autoaccel/results/sby_N8/PASS`, `status` (`PASS 0 0`), `logfile.txt` (base case and induction pass; successful proof by k-induction) | Confirmed successful formal proof in the existing artifact. It is existing evidence only; no formal run was performed for this audit. |
| Main snapshot, N=8 simulation | `autoaccel/results/conventional_sim.vvp`, `karatsuba_sim.vvp`, `multiplier.vcd`, `karatsuba_multiplier_8_tb.vcd`, and N=8 synthesis logs | Compiled simulation artifacts/waveforms exist, but no matching simulator output transcript demonstrating `STATUS: PASS` / `ALL TESTS PASSED` was found. Do not treat as confirmed simulation PASS. |
| Main snapshot, N=16 formal | `autoaccel/results/formal_N16.log` and `results/sby_N16/` contain historical run artifacts | Not used to recommend or claim a pass. No N=16 work was performed during this audit. |
| Generic synthesis | Main snapshot includes `*_N8_yosys.log` for conventional and Karatsuba, as well as width-specific Yosys logs for 16/32/64. Sibling physical-PPA snapshot has corresponding generic and mapped logs/results. | Evidence of synthesis activity, not functional simulation evidence. |
| Physical-PPA snapshot, recursive software model checks | `autoaccel-physical-ppa/README.md` describes exhaustive model checking through N<=8 and 150,000+ vectors at N=16,32,64; no standalone model source or raw vector transcript was found in the workspace file listing. | Documented claim, but underlying model artifact is unavailable here; treat as less directly reproducible evidence than the main tree's saved formal PASS artifact. |

No existing successful simulation result could be attributed with confidence to an exact configuration from captured stdout. Waveform files alone do not establish a clean testbench exit.

## 3. Testbenches

| Testbench | Path | Coverage visible in source |
|---|---|---|
| Single-level Karatsuba SV TB | `autoaccel/tb/tb_PARAMETERIZED_KARATSUBA.sv` and sibling copy `autoaccel-physical-ppa/tb/tb_PARAMETERIZED_KARATSUBA.sv` | Self-checks against `A * B`; corners, directed cases, patterns, 1000 `$urandom` operand pairs; top runs N=8,16,32. Watchdog and pass/fail text are included. |
| Conventional SV TB | `autoaccel/tb/tb_conventional_multiplier.sv` and sibling copy `autoaccel-physical-ppa/tb/tb_conventional_multiplier.sv` | Parameter defaults N=8 and 100 random vectors; 8 directed cases; compares output to `a_test * b_test`; prints `STATUS: PASS/FAIL`. |
| Formal comparison harness | `autoaccel/formal/multiplier_equiv_formal.sv`; sibling snapshot includes `autoaccel-physical-ppa/formal/multiplier_miter.sv` and `equiv_miter_recursive.sv` | Assertions compare implementations; these are formal harnesses, not simulation testbenches. No new formal work was performed. |

There is no dedicated recursive-Karatsuba SV testbench in the listed physical-PPA `tb/` directory. A VCD is an output artifact, not a testbench.

## 4. Reference models

- The simulation testbenches use the language-level unsigned multiplication expression (`expected = A * B` / `a_test * b_test`) as their expected-value calculation. This is inline in the testbench, not a separately maintained software reference model.
- The formal harnesses compare the candidate implementation to the conventional RTL multiplier; this is a second RTL implementation as a reference, not an independent software model.
- No standalone Python/C/C++ multiplier reference-model source was found in the workspace's AutoAccel files. The sibling PPA README documents software-model checking of the recursive implementation, but the source/model and associated raw run output are absent from the listed files.

## 5. Simulation and verification tools/scripts

### Present in current command environment

A read-only executable lookup (`Get-Command`) found `python.exe` and `git.exe`. It did not find `iverilog`, `vvp`, `verilator`, `yosys`, `sby`, or `boolector` on the active PATH. This is a PATH finding, not proof that no binary exists elsewhere on the machine. No software was installed.

### Repository scripts and configs

- `autoaccel/scripts/run_autoaccel.py`: orchestration for synthesis, comparison, plots, architecture selection, unit tests, and summary generation. It invokes synthesis and writes generated files under `autoaccel/results/`; do not run unchanged for this verification audit.
- `autoaccel/scripts/run_synthesis.py`: Yosys generic synthesis for conventional/Karatsuba, N=8,16,32,64; writes per-run logs and rewrites `results/baseline.csv`.
- `autoaccel/scripts/test_select_architecture.py`: Python unit tests for architecture-selection logic, not RTL verification.
- `autoaccel/formal/multiplier_equiv.sby`: SymbiYosys configuration; existing N=8 result is in `autoaccel/results/sby_N8/`. This audit did not invoke it.
- `autoaccel-physical-ppa/scripts/`: includes `run_synthesis.py`, `run_sky130_ppa.py`, comparison/plot/summary/selection scripts and selector tests. These are PPA/synthesis workflows, not a dedicated simulation runner. Do not run them as part of independent simulation without an output-isolation plan because they create/overwrite result artifacts.
- `autoaccel-physical-ppa/formal/`: formal configurations and historical logs. Not invoked.

The sibling `autoaccel-physical-ppa/README.md` records prior Icarus Verilog 14.0 development build, SymbiYosys v0.70-9, Bitwuzla 0.9.1 and Yosys versions used for prior results. These are historical documentation, not verified current installations.

## 6. Existing synthesis and verification reports/artifacts

Main repository reports:

- `autoaccel/README.md`
- `autoaccel/RECURSIVE_RTL_SOURCE_AUDIT.md`
- `autoaccel/PHYSICAL_PPA_READINESS.md`
- `autoaccel/N16_FORMAL_INVESTIGATION.md`
- `autoaccel/results/project_summary.md`
- `autoaccel/results/baseline.csv`, `comparison.csv`, `architecture_recommendations.csv`
- `autoaccel/results/conventional_N8.log`, `karatsuba_N8.log`, `*_yosys.log`, `formal_N16.log`
- `autoaccel/results/sby_N8/` and `autoaccel/results/sby_N16/` (formal work directories)

Physical-PPA snapshot reports/artifacts:

- `autoaccel-physical-ppa/README.md`
- `autoaccel-physical-ppa/PPA_SOURCE_PROVENANCE.md`
- `autoaccel-physical-ppa/HARDWARE_VIRTUALIZATION_COMPATIBILITY.md`
- `autoaccel-physical-ppa/OPENROAD_INSTALLATION_PLAN.md`
- `autoaccel-physical-ppa/results/project_summary.md`, CSVs, plots, generic Yosys logs, and `results/sky130_logs/`
- `autoaccel-physical-ppa/formal/logs/` historical verification logs

The physical-PPA snapshot includes a SKY130 liberty at `autoaccel-physical-ppa/pdk/sky130hd_tt.lib` and checked-in mapped result CSVs/logs. Those are synthesis/PPA artifacts, not proof that the simulator or PDK tools are currently available.

## 7. Verification readiness and recommended next steps

1. Use the main `autoaccel/` source snapshot and scope the first independent run to N=8 conventional and single-level Karatsuba. This configuration is the most suitable because its RTL, self-checking testbenches, and successful N=8 formal result are all present together.
2. Locate an already installed compatible simulator or have the team provide an approved tool environment; current PATH lookup does not find Icarus, Verilator, or another HDL simulator. Do not install software as part of this audit.
3. Run the existing conventional testbench and the existing Karatsuba testbench in an isolated temporary output directory, capturing the full simulator transcript and exit code. For the Karatsuba top, record its N=8/16/32 instances separately; if the intent is strictly the currently feasible N=8 scope, create a separate N=8-only test invocation/configuration only after authorization, rather than editing the checked-in testbench.
4. Preserve the current `results/` tree. `run_synthesis.py` and `run_autoaccel.py` write into it and are not required for the simulation check.
5. Record tool versions, exact source revision/hash, invocation, random seed (if controllable), vector count, output transcript, and exit status alongside any future result. A simulation PASS should be explicitly emitted and archived.

## Tool and evidence limits

- The report inventory is based on the workspace tree and artifacts available at audit time; inaccessible files outside it were not searched.
- Historical logs and README tool versions describe previous runs and do not establish current tool availability.
- No tests were run for this report. No claims of simulation PASS are made.
