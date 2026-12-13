# Device 1 N=8 Verification Methodology Review

Review date: 2026-12-13

## Verdict

**The recorded N=8 exhaustive simulation methodology is valid for checking the unsigned 8-bit multiplier’s 16-bit product.** Source inspection confirms that the testbench instantiates `karatsuba_multiplier` at exactly N=8, enumerates every ordered operand pair once, calculates a full-width unsigned reference, waits for combinational settling, and checks with `!==`. The saved transcript reports 65,536 comparisons, all passed, zero mismatches, and `$finish`; its recorded simulator exit code is 0.

No RTL or completed testbench was modified. No simulation was rerun. No N=16/N=32 or formal run was performed. No existing formal or PPA result was altered.

## Artifacts inspected

- Testbench: `autoaccel/tb/tb_karatsuba_n8_exhaustive.sv`
- Complete simulation transcript: `autoaccel/results/device1_n8_exhaustive.log`
- Run/tool report: `autoaccel/DEVICE1_N8_EXHAUSTIVE_REPORT.md`
- DUT RTL: `autoaccel/rtl/multiplier/PARAMETERIZED_MUTLIPLIER.sv`
- Existing compiled N=8 image in temporary storage was also inspected read-only to confirm the elaborated reference multiplication width.

## Methodology checks

| Check | Finding |
|---|---|
| Actual DUT | The only DUT instance is `karatsuba_multiplier #(.N(8)) dut`; no conventional multiplier or other design is instantiated by the testbench. |
| Parameter | N is explicitly overridden to the integer value `8`. |
| Operand ranges | Unsigned loop indices `i` and `j` each run from 0 through 255. Each is assigned to the corresponding 8-bit input. Thus each input takes every 8-bit value. |
| Pair coverage | The nested loops visit the Cartesian product in lexicographic order: for each `i`, each `j` is visited once. No loop variable is changed in the scoreboard. Therefore all 256 × 256 = 65,536 ordered pairs occur exactly once. |
| Reference calculation | `A` and `B` are unsigned packed `logic [7:0]`; the independent reference is `expected = A * B` in a separate `always_comb` process. This checks the candidate against the language’s unsigned multiplication operation, independent of the DUT’s Karatsuba decomposition. |
| Reference and DUT widths | `expected` and `P` are both declared `logic [15:0]`. The compiled image confirms the reference multiplication pads both unsigned operands to 16 bits before `%mul` and stores a 16-bit result (`%pad/u 16`, `%mul`, `%store ... 16`). The DUT output is 16 bits at N=8. No reference truncation is present. |
| X/Z sensitivity | `if (P !== expected)` uses case inequality. Inputs are assigned known 0/1 values, so the expected product is known; an X or Z in any DUT output bit compares unequal and counts as a mismatch. |
| Settling time | The testbench uses `` `timescale 1ns/1ps`` and waits `#1ns` after each operand assignment before checking. Both DUT and reference are combinational, giving them ample delta-cycle settling time before the scoreboard reads them. The initial `#1ns` occurs before the loop and adds no sampled vector. |
| Scoreboard totals | `tests` increments exactly once per pair. A case-inequality mismatch increments `mismatches`; only the `else` path increments `passed`. All are 32-bit unsigned integers, sufficient for 65,536. On success, `tests == 65536` and `mismatches == 0` are required before `STATUS: PASS`. Otherwise the bench prints FAIL and calls `$fatal`. |
| Failure display cap | Detailed mismatch lines are capped at 10, but every mismatch increments `mismatches`; later mismatches are neither ignored nor subtracted from totals. The final failure count and PASS gate use the uncapped counter. |
| Completion evidence | Transcript: `TOTAL TESTS: 65536`, `PASSED TESTS: 65536`, `FAILED TESTS: 0`, `STATUS: PASS`, followed by `$finish called at 65537000 (1ps)`. The captured process exit code is 0. Together these confirm the loop completed and the PASS gate was reached after all comparisons. |

## Race and arithmetic-width review

There is no apparent testbench scheduling race. Each pair is driven with blocking assignments in the testbench’s initial process, then sampled only after a 1 ns delay. The DUT’s continuous assignments and the reference `always_comb` update in earlier simulation time slots, so the check does not sample in the same delta cycle as the drive.

There is no reference arithmetic-width truncation. In addition to both declared 16-bit signals, the compiled image explicitly zero-extends each 8-bit unsigned input to 16 bits before multiplication and stores the product into the full 16-bit expected vector. This preserves the complete maximum product, 255 × 255 = 65,025 (`16'hFE01`).

The N=8 Karatsuba RTL also has consistent widths for this configuration: `HALF=4`; `P0` and `P2` are 8-bit 4×4 products; `A_sum` and `B_sum` are 5 bits; `P1` and `middle` are 10 bits; and the output is 16 bits. Operand vectors are unsigned because the RTL declares them as packed `logic` without `signed`. Its `initial` block only guards legal parameter values; there is no clocked or sequential datapath.

## Transcript and report consistency

The saved transcript’s totals, status, finish marker, and process exit code agree with the result documented in `DEVICE1_N8_EXHAUSTIVE_REPORT.md`. The report identifies the same RTL and testbench paths, N=8-only scope, tool versions, compile invocation, and temporary runtime workaround. No contradictory test count or failure record appears in the captured transcript.

## Remaining limitations

- The reference is the simulator’s built-in unsigned multiply operator. It is algorithmically independent of the Karatsuba RTL, but it is not a separately implemented software model or a second simulator.
- The exhaustive space covers all known 0/1 operand values at N=8. It does not deliberately inject X/Z into the input pins; case inequality ensures unknown DUT output bits cannot pass against the known expected product.
- This evidence applies to the single-level Karatsuba RTL snapshot and N=8 configuration only. It does not establish correctness at other widths, for the recursive implementation, or in hardware.
- This review relied on the saved source, compiled artifact metadata, and transcript; it did not rerun the simulation.

## Final assessment

The recorded exhaustive N=8 simulation is a complete, correctly counted, self-checking test of every ordered pair for the stated unsigned 8×8 multiplication behavior. The PASS conclusion is supported by the saved transcript and the testbench’s success gate. No methodology defect was found that would invalidate the result.
