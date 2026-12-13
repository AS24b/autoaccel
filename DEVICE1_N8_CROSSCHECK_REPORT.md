# Device 1 N=8 Conventional/Karatsuba Cross-Check Report

Date: 2026-12-13

## Result

**PASS.** The conventional and single-level Karatsuba multipliers were compared against an independent 16-bit shift-and-add reference over every ordered pair of unsigned 8-bit operands.

- Total vectors: 65,536
- Conventional mismatches: 0
- Karatsuba mismatches: 0
- DUT-to-DUT mismatches: 0
- Compile exit code: 0
- Simulator exit code: 0
- Final status: `PASS`

The complete compile and simulation transcript is saved in `DEVICE1_N8_CROSSCHECK_TRANSCRIPT.txt`.

## Files created

- `DEVICE1_N8_CROSSCHECK_TB.sv` — new standalone testbench
- `DEVICE1_N8_CROSSCHECK_TRANSCRIPT.txt` — complete tool commands, compiler output, simulation output, and exit codes
- `DEVICE1_N8_CROSSCHECK_REPORT.md` — this report

No existing report, testbench, RTL, formal artifact, synthesis/PPA result, or simulation transcript was overwritten or modified.

## Method

The testbench instantiates exactly:

- `conventional_multiplier #(.N(8))`
- `karatsuba_multiplier #(.N(8))`

Nested unsigned integer loops assign `A=i[7:0]` and `B=j[7:0]` for `i,j` from 0 through 255. This covers each ordered pair exactly once (256 × 256 = 65,536). Both outputs and the DUT-to-DUT comparison use case inequality (`!==`). A `#1ns` delay follows each input assignment before comparisons.

The reference function `shift_add_multiply` has 8-bit unsigned inputs and a 16-bit return value, accumulator, and zero-extended multiplicand. It examines each multiplier bit and conditionally adds the left-shifted 16-bit multiplicand. The function contains no multiplication operator (`*`).

Three independent counters report conventional-versus-reference mismatches, Karatsuba-versus-reference mismatches, and conventional-versus-Karatsuba mismatches. A detailed example cap only limits printed examples; it does not cap or suppress counter increments. PASS requires exactly 65,536 vectors and all three mismatch counts equal to zero; otherwise the testbench prints FAIL and calls `$fatal`.

## Toolchain and execution

- Compiler: OSS CAD Suite `bin\iverilog.exe`, Icarus Verilog 14.0 (devel), `s20260301-579-g15d870a52-dirty`.
- Runtime: temporary copy of the same suite's `vvp.exe` and required files under `%TEMP%\device1_n8_runtime`, using the established safe runtime path workaround.
- Compilation included both RTL source files and this new testbench, selected top `DEVICE1_N8_CROSSCHECK_TB`, and wrote the compiled image under `%TEMP%\device1_n8_crosscheck`.
- Compilation emitted no output or warnings and returned exit code 0.
- Simulation completed at 65,537 ns, reported all three mismatch counts as zero, printed `FINAL STATUS: PASS`, and returned exit code 0.
- No N=16/N=32 run, PPA operation, or formal verification was performed.

The exact absolute compilation and simulation commands and complete stdout/stderr are preserved in `DEVICE1_N8_CROSSCHECK_TRANSCRIPT.txt`.

## Conclusion

For the tested N=8 configuration and the source files compiled for this run, the conventional multiplier and single-level Karatsuba multiplier each matched the independent shift-and-add reference for all 65,536 ordered input pairs, and matched each other on every pair.
