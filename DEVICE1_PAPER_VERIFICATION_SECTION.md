# Functional Verification and Formal Equivalence of the N=8 Multiplier Architectures

## Verification objectives

The verification objective was to establish the functional behavior of the unsigned, combinational N=8 conventional and single-level Karatsuba multipliers over the complete input space and to determine whether their 16-bit outputs agree. The work used two simulation strategies: exhaustive testing of the Karatsuba implementation against an unsigned multiplication expression, and a separate exhaustive cross-check of both implementations against a shift-and-add reference. A saved formal equivalence result was also audited as a distinct line of evidence.

The scope is limited to N=8 and the two multiplier implementations in the main AutoAccel RTL tree. No results are asserted for N=16, N=32, recursive Karatsuba, or physical implementation metrics.

## Architectures under verification

The conventional architecture is the combinational module `conventional_multiplier`, defined in `rtl/multiplier/conventional_multiplier.sv`. For each bit of the multiplier operand, the RTL forms a masked partial product, zero-extends and shifts it into a 2N-bit word, and accumulates the shifted partial products. At N=8, the operands are unsigned 8-bit vectors and the output is 16 bits.

The single-level Karatsuba architecture is the combinational module `karatsuba_multiplier`, defined in `rtl/multiplier/PARAMETERIZED_MUTLIPLIER.sv` (the filename uses this spelling). It divides each operand into 4-bit high and low halves, computes low, high, and sum products, forms the cross term, and recombines the terms into a 16-bit result. This is a single split level; it does not recursively instantiate itself. Both RTL interfaces use unsigned packed logic vectors.

## Exhaustive N=8 simulation methodology

A dedicated testbench, `tb/tb_karatsuba_n8_exhaustive.sv`, instantiated only `karatsuba_multiplier #(.N(8))`. Two nested loops assigned each operand every value from 0 through 255. Every ordered pair was visited exactly once, for 256 × 256 = 65,536 input combinations. The testbench calculated an unsigned 16-bit expected result using the SystemVerilog multiplication operator, waited 1 ns after applying each pair for combinational settling, and compared the DUT output with case inequality (`!==`). Its scoreboard counted total, passed, and mismatched cases; the mismatch count was not limited by the cap on detailed failure messages. The test reported PASS only when all 65,536 comparisons completed with zero mismatches.

This experiment exhaustively checks the Karatsuba DUT against the simulator's multiplication operation. Because the reference uses the multiplication operator, it is distinct from, but not a replacement for, the shift-and-add reference experiment below.

## Independent shift-and-add reference and architecture cross-check

A second testbench, `DEVICE1_N8_CROSSCHECK_TB.sv`, instantiated both `conventional_multiplier #(.N(8))` and `karatsuba_multiplier #(.N(8))`. Its independent `shift_add_multiply` reference returned 16 bits, zero-extended the multiplicand, and iterated through the eight multiplier bits. For each asserted bit it accumulated the corresponding shifted multiplicand. The reference function did not use the multiplication operator.

The same complete set of 65,536 ordered operand pairs was applied once. After a 1 ns settling interval, the testbench performed three case-inequality checks: conventional output against the reference, Karatsuba output against the reference, and conventional output against Karatsuba output. It maintained separate mismatch counters for each comparison. A cap on printed failure examples did not cap the counters or suppress failures. PASS required exactly 65,536 vectors and zero mismatches in all three comparisons.

The reference algorithm is independent of both DUT decompositions, but it was executed in the same Icarus Verilog simulator. It is not a separate software model or a result from an independent simulator.

## Results

| Verification method | Configuration and coverage | Result | Exit status |
|---|---|---|---:|
| Karatsuba-only exhaustive simulation | `karatsuba_multiplier`, N=8; all 65,536 ordered pairs against unsigned SV multiplication reference | 65,536 passed; 0 failed; `STATUS: PASS` | 0 |
| Conventional/Karatsuba shift-and-add cross-check | Both DUTs, N=8; all 65,536 ordered pairs | Conventional/reference mismatches: 0; Karatsuba/reference mismatches: 0; DUT-to-DUT mismatches: 0; `FINAL STATUS: PASS` | 0 |
| Saved formal equivalence | Captured N=8 miter comparing conventional and single-level Karatsuba full outputs | Basecase and induction passed; SBY reports successful k-induction and `DONE (PASS, rc=0)` | 0 |

For both simulations, the testbench recorded completion at 65,537 ns after the initial settling interval and the 65,536 per-vector intervals. The simulation transcript recorded Icarus Verilog 14.0 (devel), `s20260301-579-g15d870a52-dirty`. Compilation completed with exit code 0 and no warnings for the cross-check. The exhaustive simulation report likewise records successful compilation with no warnings or errors.

## Formal equivalence methodology and evidence

The saved SymbiYosys configuration uses `mode prove`, depth 1, and the `smtbmc boolector` engine. Its harness instantiates both RTL modules on common, unconstrained inputs and asserts equality of their full product outputs. The saved run directory contains a staged harness declaring N=8, a generated design and prepared design that both declare N=8, and model widths consistent with 8-bit inputs and 16-bit outputs. The historical run log records copying the staged sources, successful basecase and induction checks, and completion by k-induction. The archived conventional and Karatsuba RTL files have SHA-256 hashes matching the current documented RTL files.

This is formal-equivalence evidence, not a simulation result and not a count of simulated vectors. The provenance audit concludes that the saved PASS is attributable to an N=8 miter using the current multiplier RTL contents. The current harness file has a default N=16, while the staged harness used in the historical run has a default N=8; the saved configuration contains no explicit `chparam N 8`. The source-copy log, staged harness, generated model, and archived RTL identity support the N=8 attribution.

The historical artifacts do not preserve the outer SBY launch command, launch-time environment variables, or a source-hash manifest recorded at run time. They also do not record exact SBY or Boolector version strings. The model identifies Yosys `0.70+16` (git `3bb533450`). These omissions limit independent reconstruction of the original tool invocation and environment, even though the archived proof artifacts are internally consistent.

## Reproducibility considerations

Both simulations used the installed OSS CAD Suite Icarus Verilog compiler and a temporary copy of its matching VVP runtime. The temporary runtime layout addressed a Windows short-path lookup failure in the installed runtime; the installation and persistent PATH were not changed. The recorded compiler version is Icarus Verilog 14.0 (devel), `s20260301-579-g15d870a52-dirty`.

For the Karatsuba-only simulation, the recorded compile invocation selected `tb_karatsuba_n8_exhaustive`, compiled `rtl/multiplier/PARAMETERIZED_MUTLIPLIER.sv` with `tb/tb_karatsuba_n8_exhaustive.sv`, and wrote the image under `%TEMP%\device1_n8_exhaustive`. The image was run with `%TEMP%\device1_n8_runtime\bin\vvp.exe`.

For the architecture cross-check, the recorded command selected `DEVICE1_N8_CROSSCHECK_TB` and compiled `rtl/multiplier/conventional_multiplier.sv`, `rtl/multiplier/PARAMETERIZED_MUTLIPLIER.sv`, and `DEVICE1_N8_CROSSCHECK_TB.sv`. The exact absolute compile and runtime commands, output, and exit codes are preserved in `DEVICE1_N8_CROSSCHECK_TRANSCRIPT.txt`. The exhaustive simulation output and exit status are preserved in `results/device1_n8_exhaustive.log`; its report records the compile command. The formal result can be inspected in `results/sby_N8/`, but reproducing the historical setup exactly requires restoring the staged N=8 harness and documenting the launch command and tool versions, which were not archived.

## Limitations

The two exhaustive simulation runs cover all known 0/1 operand values for unsigned N=8 only. The testbenches use case inequality to detect unknown DUT outputs against known expected values, but they do not deliberately inject X or Z values on the inputs. The multiplication-reference test and shift-and-add cross-check both use the same simulator, although their reference algorithms differ.

The saved formal result is bounded to its captured N=8 miter and has the historical metadata gaps noted above. No N=16 or N=32 verification is claimed. No recursive Karatsuba verification is included. These functional results do not establish area, delay, power, performance improvement, or physical-design quality; no PPA claims are made.

## Conclusion

For the two main-tree multiplier implementations at N=8, the recorded simulations cover the complete unsigned input space. The Karatsuba-only exhaustive simulation passed all 65,536 cases, and the conventional and Karatsuba implementations both matched a no-multiply shift-and-add reference on all 65,536 pairs, with zero DUT-to-DUT mismatches. A separate saved formal artifact reports equivalence PASS for its captured N=8 model. The combined evidence supports an N=8 functional-verification claim, subject to the stated formal-provenance and tool-reproduction limitations.
