# Device 1 N=8 Complete Verification Evidence

Date: 2026-12-13

## Executive result

The available evidence supports functional correctness of the main AutoAccel conventional and single-level Karatsuba multiplier RTL at **N=8**:

| Evidence | Coverage / comparison | Result | Exit code |
|---|---|---:|---:|
| Karatsuba exhaustive simulation | `karatsuba_multiplier` against unsigned SV multiplication reference; all ordered 8-bit input pairs | 65,536 passed, 0 failed | 0 |
| Independent cross-check simulation | Conventional and Karatsuba DUTs each against a 16-bit shift-and-add reference, plus DUT-to-DUT comparison; all ordered pairs | Conventional mismatches 0; Karatsuba mismatches 0; DUT-to-DUT mismatches 0 | 0 |
| Saved formal equivalence | Conventional RTL versus single-level Karatsuba RTL, captured N=8 formal model | PASS by k-induction | SBY reports `rc=0` |

The simulation results and formal result are separate evidence types: the two simulations exhaust the finite 8-bit input space for their stated checks; the saved formal artifact reports a proof of an equivalence assertion for its captured N=8 model. No N=16 or N=32 correctness is claimed. No PPA result or area, timing, power, or performance improvement is claimed.

## RTL under verification

The source files are relative to the `autoaccel/` project directory.

| Architecture | Module | Source | N=8 interface |
|---|---|---|---|
| Conventional shift-and-add | `conventional_multiplier` | `rtl/multiplier/conventional_multiplier.sv` | Unsigned `A[7:0]`, `B[7:0]`; `P[15:0]`; parameter `N=8` |
| Single-level Karatsuba | `karatsuba_multiplier` | `rtl/multiplier/PARAMETERIZED_MUTLIPLIER.sv` (the filename contains this spelling) | Unsigned `A[7:0]`, `B[7:0]`; `P[15:0]`; parameter `N=8` |

Both implementations are combinational. Their packed `logic` ports are not declared `signed`. The conventional implementation forms shifted partial products; the Karatsuba implementation splits each operand once and recombines three subproducts. This report covers these exact files in the main `autoaccel/` tree, not the sibling physical-PPA snapshot.

## Simulation evidence

### A. Exhaustive Karatsuba-only simulation

- Testbench: `tb/tb_karatsuba_n8_exhaustive.sv`
- Top: `tb_karatsuba_n8_exhaustive`
- DUT: only `karatsuba_multiplier #(.N(8))`
- Reference: unsigned SystemVerilog `A * B`, stored in a 16-bit `expected` signal.
- Check: `P !== expected` so any X/Z in DUT output differs from the known expected product.
- Coverage: nested loops drive every `i,j` from 0 through 255 once, assigning `A=i[7:0]`, `B=j[7:0]`; this is all 256 × 256 = 65,536 ordered pairs.
- Timing: `#1ns` after each pair is driven before comparison.
- Scoreboard: counts total, pass, and mismatch totals; detailed failure output is capped, but the mismatch count is not capped. PASS requires 65,536 tests and zero errors.
- Transcript: `results/device1_n8_exhaustive.log`.
- Recorded output: 65,536 total, 65,536 passed, 0 failed, `STATUS: PASS`, `$finish` at 65,537 ns, simulator exit code 0.

This test exercises the Karatsuba DUT exhaustively, but its oracle uses the simulator's multiplication operator; it is not the shift-and-add reference experiment described next.

### B. Independent reference and DUT cross-check

- Testbench: `DEVICE1_N8_CROSSCHECK_TB.sv`
- Top: `DEVICE1_N8_CROSSCHECK_TB`
- DUTs: `conventional_multiplier #(.N(8))` and `karatsuba_multiplier #(.N(8))`.
- Reference: `shift_add_multiply`, returning 16 bits. It zero-extends the 8-bit multiplicand, iterates over all 8 bits of the multiplier, and conditionally accumulates left-shifted 16-bit terms. The reference function contains no `*` operator.
- Coverage: the same nested 0..255 loops test each ordered input pair exactly once (65,536 pairs).
- Checks: conventional versus reference, Karatsuba versus reference, and conventional versus Karatsuba, each using `!==` and separate mismatch counters.
- Settling: `#1ns` after applying each operand pair before sampling outputs.
- Transcript: `DEVICE1_N8_CROSSCHECK_TRANSCRIPT.txt`.
- Recorded output: 65,536 total vectors; conventional mismatches 0; Karatsuba mismatches 0; DUT-to-DUT mismatches 0; `FINAL STATUS: PASS`; `$finish` at 65,537 ns; simulator exit code 0.

This cross-check is independent of the Karatsuba decomposition and the conventional DUT structure. The arithmetic reference is still implemented and executed by the same simulator; it is not an external software package or a second simulator.

## Formal equivalence evidence (separate from simulation)

Saved evidence is in `results/sby_N8/`:

- `PASS` records successful basecase and induction, elapsed time of 6 seconds, and “successful proof by k-induction.”
- `status` contains `PASS 0 0`.
- `logfile.txt` ends with `DONE (PASS, rc=0)` and reports both basecase and induction passed using `smtbmc boolector`.
- `config.sby` specifies `mode prove`, `depth 1`, and engine `smtbmc boolector`; it reads conventional RTL, single-level Karatsuba RTL, and the formal harness.
- `src/multiplier_equiv_formal.sv` inside the saved work directory declares `N=8` and asserts equality of the two product outputs for common inputs.
- The generated `model/design.il` declares `parameter \N 8`; generated model signals include 8-bit operands and 16-bit products.
- The model metadata identifies Yosys `0.70+16` (git `3bb533450`).

**Provenance qualification:** the current source file `formal/multiplier_equiv_formal.sv` defaults to `N=16`, whereas the copied harness in `results/sby_N8/src/` defaults to `N=8`. The saved model independently confirms N=8 for the completed proof artifact. The saved `config.sby` does not contain an explicit `chparam N 8`, and the outer SBY invocation command/source hash is not preserved in the inspected artifacts. Therefore the PASS is evidence for the captured N=8 staged source/model, but the current tracked harness and config should not be assumed to reproduce that N=8 setup unchanged. No formal rerun was made for this consolidation.

Formal equivalence compares the two RTL implementations; it does not substitute for the independent shift-and-add simulation oracle. Conversely, simulation results do not establish a formal proof.

## Tool versions and environment

### Simulation

- OSS CAD Suite compiler: `iverilog.exe`, Icarus Verilog 14.0 (devel), `s20260301-579-g15d870a52-dirty`.
- Runtime: matching `vvp.exe`, same Icarus version. The runtime copy used under `%TEMP%` was made from the installed OSS CAD Suite to avoid its Windows short-path lookup failure; the original suite and persistent PATH were not changed.
- The package also contains matching `libvvp-1.dll` and `lib\ivl` modules. Exact paths and the reason for the temporary runtime copy are in `DEVICE1_N8_EXHAUSTIVE_REPORT.md`.

### Formal

- Saved SBY log uses `smtbmc boolector` and Yosys `0.70+16` (git `3bb533450`).
- The SBY and Boolector version strings are not recorded in the saved N=8 work log examined for this report; no version is inferred.

## Commands and reproducibility

Commands below describe the existing N=8 runs; they are provided for reproducibility and were not rerun while creating this consolidation. Run them from the `autoaccel/` project directory. `$suite` points to the already installed OSS CAD Suite. `$env:PATH` changes only the current PowerShell process.

### Exhaustive Karatsuba-only simulation

```powershell
$suite = 'C:\Users\anshi\Downloads\oss-cad-suite-windows-x64-20261014\oss-cad-suite'
$env:YOSYSHQ_ROOT = $suite
$env:PATH = "$suite\bin;$suite\lib;$env:PATH"
$build = Join-Path $env:TEMP 'device1_n8_exhaustive'
& "$suite\bin\iverilog.exe" -B "$suite\lib\ivl" -g2012 `
  -s tb_karatsuba_n8_exhaustive `
  -o (Join-Path $build 'tb_karatsuba_n8_exhaustive.vvp') `
  rtl/multiplier/PARAMETERIZED_MUTLIPLIER.sv `
  tb/tb_karatsuba_n8_exhaustive.sv
$runtime = Join-Path $env:TEMP 'device1_n8_runtime\bin\vvp.exe'
$image = Join-Path $build 'tb_karatsuba_n8_exhaustive.vvp'
& $runtime $image
```

Recorded compile exit: 0. Recorded simulator exit: 0. Full simulation output and status are in `results/device1_n8_exhaustive.log`.

### Conventional/Karatsuba independent shift-add cross-check

The exact absolute compile and simulator commands, exit codes, compiler output, simulator stdout, and stderr are recorded in `DEVICE1_N8_CROSSCHECK_TRANSCRIPT.txt`. The compile command is equivalent to:

```powershell
$suite = 'C:\Users\anshi\Downloads\oss-cad-suite-windows-x64-20261014\oss-cad-suite'
$env:YOSYSHQ_ROOT = $suite
$env:PATH = "$suite\bin;$suite\lib;$env:PATH"
$build = Join-Path $env:TEMP 'device1_n8_crosscheck'
& "$suite\bin\iverilog.exe" -B "$suite\lib\ivl" -g2012 `
  -s DEVICE1_N8_CROSSCHECK_TB `
  -o (Join-Path $build 'DEVICE1_N8_CROSSCHECK_TB.vvp') `
  rtl/multiplier/conventional_multiplier.sv `
  rtl/multiplier/PARAMETERIZED_MUTLIPLIER.sv `
  DEVICE1_N8_CROSSCHECK_TB.sv
$runtime = Join-Path $env:TEMP 'device1_n8_runtime\bin\vvp.exe'
$image = Join-Path $build 'DEVICE1_N8_CROSSCHECK_TB.vvp'
& $runtime $image
```

Recorded compile exit: 0, with no compiler output/warnings. Recorded simulator exit: 0. The exact absolute paths from the actual invocation are in the transcript.

### Formal evidence

The saved configuration is `results/sby_N8/config.sby`. Its result files record the proof outcome, but the outer command used to launch SBY is not present in the inspected work artifacts. Do not treat the current `formal/multiplier_equiv_formal.sv` default or config alone as a reproduced N=8 invocation; see the provenance qualification above.

## Limitations

- These exhaustive simulation results establish behavior only for unsigned N=8 inputs and the RTL files used for those runs.
- The first simulation uses built-in multiplication as its oracle. The cross-check adds a distinct shift-and-add oracle but still runs under the same Icarus simulator.
- Formal evidence is a saved N=8 proof artifact with the provenance limitation described above; it was not rerun during consolidation.
- No N=16 or N=32 verification is claimed here.
- No recursive Karatsuba verification is included.
- No PPA, synthesis-performance comparison, area, delay, power, or hardware improvement is established by these functional verification artifacts.

## Research-readiness assessment

The N=8 functional-verification evidence is strong enough to support a bounded research claim that the two available multiplier implementations agree with an independent shift-and-add arithmetic reference across the complete unsigned 8-bit input space, with an additional saved formal-equivalence PASS artifact. This is a solid verification milestone for the N=8 design point. Broader-width, recursive-architecture, formal-artifact provenance/reproducibility, and physical implementation claims remain outside the evidence assembled here.
