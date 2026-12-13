# Device 1 Research Handoff

Prepared for Siddhesh (Device 2) and final paper integration.

## 1. Project and architecture overview

Device 1 verification covers two unsigned, combinational multiplier architectures in the main AutoAccel source tree at N=8. Both accept 8-bit operands and return the full 16-bit product.

| Architecture | RTL module | Source file | Structure |
|---|---|---|---|
| Conventional | `conventional_multiplier` | `rtl/multiplier/conventional_multiplier.sv` | Generates one masked partial product per multiplier bit, shifts each into the 16-bit product position, then accumulates them. |
| Single-level Karatsuba | `karatsuba_multiplier` | `rtl/multiplier/PARAMETERIZED_MUTLIPLIER.sv` | Splits each operand into 4-bit high and low halves, computes low/high/sum products, derives the cross term, and recombines to 16 bits. The file spelling `MUTLIPLIER` is intentional as present in the project. This module is single-level and non-recursive. |

All reported verification evidence below refers to the main-tree implementations above and N=8.

## 2. Simulation evidence

### Karatsuba-only exhaustive simulation

Testbench: `tb/tb_karatsuba_n8_exhaustive.sv` (top `tb_karatsuba_n8_exhaustive`). It instantiates only `karatsuba_multiplier #(.N(8))`. Nested loops apply every unsigned operand pair `(A,B)` where both range from 0 through 255, exactly once: 65,536 total combinations. The 16-bit expected product is computed with unsigned SystemVerilog multiplication; the testbench waits 1 ns before comparing with case inequality. The recorded outcome is 65,536 passed, zero failed, `STATUS: PASS`, simulator exit code 0.

### Independent conventional/Karatsuba cross-check

Testbench: `DEVICE1_N8_CROSSCHECK_TB.sv` (top `DEVICE1_N8_CROSSCHECK_TB`). It instantiates both RTL modules at N=8 and uses a 16-bit `shift_add_multiply` function as the independent behavioral reference. The function zero-extends the multiplicand and conditionally adds shifted terms for each multiplier bit; it contains no multiplication operator. All 65,536 ordered operand pairs are applied exactly once. After 1 ns settling, it compares each DUT to the reference and compares the DUTs to each other using `!==`, with separate mismatch counters.

Recorded result: conventional/reference mismatches 0; Karatsuba/reference mismatches 0; conventional/Karatsuba mismatches 0; `FINAL STATUS: PASS`; simulator exit code 0.

Both simulation runs used Icarus Verilog 14.0 (devel), `s20260301-579-g15d870a52-dirty`, with a temporary copy of the matching VVP runtime to work around a Windows path lookup failure. The permanent tool installation and PATH were not changed. The shift-and-add reference is algorithmically independent of the DUTs but was executed in the same simulator, not in an independent simulator.

## 3. Saved formal equivalence evidence

The archived SymbiYosys work directory `results/sby_N8/` reports a proof of equality between `conventional_multiplier` and `karatsuba_multiplier` for an N=8 miter. The staged formal harness declares `N=8`; the generated and prepared Yosys models also declare N=8, with 8-bit inputs and 16-bit outputs. SBY logs report both basecase and induction passed, successful k-induction, `status` PASS, and `DONE (PASS, rc=0)`. The model metadata records Yosys `0.70+16` (git `3bb533450`).

The formal provenance audit compared the staged multiplier source files with the current documented RTL and found matching SHA-256 hashes. It concludes that N=8 formal proof provenance is confirmed within the internal saved-artifact chain. Preserve the qualification: the current harness defaults to N=16, while the staged harness used by the historical run defaults to N=8; the SBY config has no explicit `chparam N 8`. The outer SBY launch command, launch-time environment, proof-time source-hash manifest, and exact SBY/Boolector versions were not preserved. Do not imply that the current harness/configuration reproduces the old N=8 setup unchanged.

Simulation and formal verification are distinct results: exhaustive simulation reports concrete test-vector counts; the formal artifact reports a solver proof outcome, not a simulation vector count.

## 4. Device 1 reports and transcripts

All paths are relative to the `autoaccel/` project directory unless shown under `results/`.

### Reports

- `DEVICE1_VERIFICATION_AUDIT.md` — repository inventory and initial N=8 recommendation.
- `DEVICE1_N8_INTERFACE_REPORT.md` — N=8 interfaces, simulator discovery, and saved formal artifact location.
- `DEVICE1_N8_EXHAUSTIVE_REPORT.md` — exhaustive Karatsuba-only simulation setup, results, tool/runtime handling, and reproduction details.
- `DEVICE1_N8_VERIFICATION_REVIEW.md` — independent methodology and scoreboard audit for the exhaustive Karatsuba test.
- `DEVICE1_N8_CROSSCHECK_REPORT.md` — independent shift-and-add cross-check method and results.
- `DEVICE1_N8_COMPLETE_VERIFICATION_EVIDENCE.md` — consolidated N=8 simulation and formal evidence, commands, and limitations.
- `DEVICE1_FORMAL_PROVENANCE_AUDIT.md` — forensic audit of the saved N=8 SBY proof provenance.
- `DEVICE1_PAPER_VERIFICATION_SECTION.md` — paper-ready verification section.
- `DEVICE1_PAPER_SECTION_AUDIT.md` — consistency audit of the paper-ready section.

### Testbench sources and run transcripts

- `tb/tb_karatsuba_n8_exhaustive.sv` — Karatsuba-only exhaustive testbench.
- `results/device1_n8_exhaustive.log` — exhaustive simulation output and recorded simulator exit code.
- `DEVICE1_N8_CROSSCHECK_TB.sv` — conventional/Karatsuba testbench with shift-and-add reference.
- `DEVICE1_N8_CROSSCHECK_TRANSCRIPT.txt` — exact cross-check compile/runtime commands, compiler/simulator output, results, and exit codes.

### Paper integration location

Use `DEVICE1_PAPER_VERIFICATION_SECTION.md` as the paper-ready section. It contains the titled section “Functional Verification and Formal Equivalence of the N=8 Multiplier Architectures.” `DEVICE1_PAPER_SECTION_AUDIT.md` found no corrections necessary based on the designated evidence reports.

## 5. Claims the combined research paper may make

Subject to retaining the N=8 scope and provenance qualifications, the paper may state that:

1. The main-tree `conventional_multiplier` and single-level `karatsuba_multiplier` were evaluated at N=8 with unsigned 8-bit inputs and 16-bit outputs.
2. The Karatsuba-only testbench examined every one of the 65,536 ordered input pairs and reported 65,536 passes, zero failures, and simulator exit code 0 against an unsigned multiplication reference.
3. In a separate exhaustive cross-check over the same 65,536 pairs, both DUTs matched a 16-bit shift-and-add reference with zero mismatches, and the DUTs matched each other with zero mismatches; simulator exit code was 0.
4. A saved SBY artifact reports a formal equivalence PASS for the captured N=8 miter of the conventional and single-level Karatsuba RTL. The staged RTL copies match the current source files, and the staged harness/model evidence specifies N=8.
5. The two simulation results and the saved formal result provide complementary N=8 functional evidence; they are different verification methods and should be described separately.

## 6. Claims that require further evidence and must not be made

Do not claim that:

- N=16 or N=32 was verified by these Device 1 experiments.
- Recursive Karatsuba was simulated or formally verified by these artifacts.
- The formal run is exactly reproducible from the current harness and SBY configuration without restoring the staged N=8 harness and documenting a launch procedure.
- A particular SBY or Boolector version was used; exact version strings are absent from the saved N=8 proof logs.
- The independent shift-and-add reference was evaluated by an independent simulator or external software model.
- The work demonstrates PPA, lower area, shorter delay, lower power, higher performance, or any physical implementation advantage.
- These N=8 results establish correctness at widths or configurations not tested here.

## 7. Known limitations and handoff notes

N=16 and N=32 verification are not completed in the Device 1 evidence package. No PPA experiment was completed as part of the Device 1 verification milestone, and these verification artifacts do not support a PPA claim. The simulations exhaust the two-state operand space but do not deliberately drive X/Z input values. Both simulation references use the same simulator, although the cross-check reference uses a different algorithm from either DUT. Formal launch metadata and exact SBY/Boolector versions are missing.

For paper integration, use the exact module/source names above, preserve the distinction between the two simulations and the formal proof, retain all historical metadata qualifications, and keep conclusions bounded to N=8.

