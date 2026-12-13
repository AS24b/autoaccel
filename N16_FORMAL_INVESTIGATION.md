# N=16 Formal Equivalence Investigation

Date: 2026-12-10

## Scope and integrity

This investigation was read-only with respect to project sources and existing results. No RTL, existing log, report, or script was changed. The requested report is the only new project file. No assumptions were added and no legal input values were constrained.

## Confirmed findings

- The formal area is `autoaccel/formal/`: `multiplier_equiv.sby` configures `mode prove`, `depth 1`, and `smtbmc boolector`; `multiplier_equiv_formal.sv` instantiates the conventional and Karatsuba multipliers on unconstrained `A` and `B`, then asserts equality of their full `2*N` outputs.
- The SBY preparation script flattens `multiplier_equiv_formal`. The current harness defaults to `N=16`; the parameterized miter compares only `P_conventional` and `P_karatsuba`.
- A preserved, genuine PASS is present for N=8: `results/sby_N8/status` says `PASS 0 0`, and `results/sby_N8/logfile.txt` records both basecase and induction passing, followed by `successful proof by k-induction` and `DONE (PASS, rc=0)`. The historical log reports 6 seconds elapsed. This is valid evidence that N=8 passed in that saved run.
- The saved N=16 SBY run uses `smtbmc boolector`. Preparation and SMT2 generation completed. The induction engine remained in its step-1 solver call for over 2 hours (last reported elapsed solver time 2:28:15); the basecase did not report a result before both engines were terminated at 22:48:55. There is no PASS or counterexample. This is a timeout/stall, not an equivalence result.
- The independent historical `results/formal_N16.log` records a Yosys `sat -prove ... -verify -timeout 30` flow. It imports 3,638 cells, builds a SAT instance with 20,431 variables and 53,953 clauses, selects `minisat`, and reaches `Solving problem`; the log ends without PASS before the 30-second limit. This is a different flow from SBY/Boolector.
- A separate `results/sby_N16` tree is present with model artifacts and engine logs, but no `PASS` marker or completed status file was found in the listed tree. Its log records the stalled run above. Existing result trees were not removed or overwritten.

## Arithmetic and miter inspection

The Karatsuba RTL splits unsigned N-bit operands into `HALF=N/2` chunks. `A_low`, `A_high`, `B_low`, and `B_high` are `HALF` bits. `A_sum` and `B_sum` are `HALF+1` bits, preserving the carry from adding the halves. `P0` and `P2` are `N` bits; `P1` and `middle` are `N+2` bits. The RTL declares no signed arithmetic; all datapath declarations are unsigned `logic` vectors and there are no signed casts.

For N=16, the sum operands are 9 bits and their product is represented in 18-bit `P1`; the maximum product is `511*511=261121`, less than `2^18`. `P0`/`P2` each hold an 8-by-8-bit unsigned product. The identity `P1-P2-P0` is nonnegative for these unsigned halves, and 18 bits can hold the result. The output expression uses zero extension and left shifts. Its largest intermediate concatenation is 34 bits for the shifted `middle` term, while `P` is 32 bits, so assignment truncates to the product width. This deserves explicit checking in future proofs, but the widths are consistent with a 32-bit unsigned product; no observed counterexample indicates a carry or truncation defect.

The conventional design forms one `N`-bit partial product per multiplier bit, zero-extends it to `2*N`, shifts by the bit index, then accumulates into a `2*N`-bit output. Both implementations are combinational. The equivalence miter has no environmental assumptions, and every N-bit `A`,`B` valuation is legal.

## Potential causes

- The SBY proof asks one bit-vector solver to establish equivalence between a schoolbook partial-product accumulation and a recursive multiply/add/subtract/shift network. With flattening, there are no named matched internal cutpoints. The 9-by-9 `P1` multiply and the carry propagation across output-width additions/subtractions are likely contributors to the hard SAT/bit-blasted instance.
- The proof setup uses a single output assertion rather than a compositional decomposition. SBY's k-induction machinery is unnecessary for a purely combinational design in principle, but the current run does invoke an induction proof obligation and it is the reported stall point.
- The existing older Yosys SAT run also stalls after Boolean encoding. This suggests general bit-blasted arithmetic complexity, rather than a failure isolated to Boolector. The logs do not establish that solver choice alone is the cause.
- Width truncation, especially the 34-bit shifted `middle` expression feeding a 32-bit output, can make equivalence harder to reason about even when it is mathematically sound. This is a hypothesis about proof complexity, not evidence of an RTL bug.

## Experiments performed

| Experiment | Outcome | Runtime / memory |
|---|---|---|
| Read saved N=8 SBY artifacts | Confirmed genuine historical PASS (Boolector, basecase and induction) | Saved elapsed time 6 s. Memory not recorded in the log. |
| Read saved N=16 SBY artifacts | Confirmed stall in induction; basecase not completed before termination | Solver waited for more than 2 h; last log update reports 2:28:15. Memory not recorded. |
| Read saved N=16 Yosys SAT log | Confirmed Minisat reached the solve stage, no PASS before configured 30-second timeout | 20,431 variables / 53,953 clauses; RAM usage not recorded. |
| Attempted fresh local reproduction | Not run: `sby`, `yosys`, `yosys-smtbmc`, Boolector, Bitwuzla, Z3, and CVC5 were not discoverable on PATH; the prior log references an OSS CAD Suite installation under Downloads which the current command sandbox could not access. | No solver process launched; no runtime or memory measurement. |

The exact historic N=16 SBY timing is internally inconsistent with the timestamps in its log (date/time formatting suggests a long-running session spanning a day boundary). Therefore only the engine's own elapsed durations are reported, not an inferred wall-clock total. No peak RSS data exists in the saved logs.

## Compositional checking

Compositional checking is a credible way to reduce complexity while preserving all legal inputs, provided each cutpoint has a proven relation and the final composition is sound. Useful candidate lemmas are:

1. Prove `P0 == A_low * B_low` and `P2 == A_high * B_high` at their natural widths.
2. Prove `P1 == (A_low + A_high) * (B_low + B_high)` with the sums extended to `HALF+1` bits.
3. Prove the identity `P1 - P2 - P0 == A_low*B_high + A_high*B_low`, including the required widths and carry behavior.
4. Prove the final shifted-and-added recombination equals the full unsigned product.

The current RTL exposes intermediate signals inside the flattened Karatsuba instance, but the present harness does not assert lemmas on them and flattening can make stable hierarchical cutpoints cumbersome. A clean future approach is a verification-only harness that names the halves, products, and recombination terms and proves each lemma independently, or a hierarchical equivalence flow that supports matched points. Any assumptions on cutpoints must be established as proven invariants or interface contracts; simply constraining intermediate values would not establish top-level equivalence. No such experiment was run because the solver binaries were unavailable.

## Solver availability and compatibility

The saved SBY run confirms historical compatibility of SBY + `yosys-smtbmc` + Boolector. The historical Yosys SAT flow confirms the built-in Minisat backend was selected. At investigation time, PATH lookup found none of `sby`, `yosys`, `yosys-smtbmc`, `boolector`, `bitwuzla`, `z3`, or `cvc5`. The OSS CAD Suite path printed in the old Yosys log was inaccessible from the current command sandbox. No current compatibility claim can be made for alternate solvers.

SBY/smtbmc commonly supports alternate SMT solvers when installed with compatible protocol support, but availability alone is not compatibility evidence. Before trying alternatives, verify the installed SBY engine interface and solver version; then run one solver at a time in a new output directory. Candidate comparison engines include Z3 and Bitwuzla, subject to the installed `yosys-smtbmc` support. AIG/CNF engines available through ABC or Yosys may also be worth measuring, but would constitute a separate proof flow.

## Remaining uncertainties

- Whether a fresh current-toolchain run reproduces the saved N=8 PASS.
- Whether a fresh N=16 SBY run still times out and its actual peak memory.
- Whether the N=16 arithmetic identity is accepted quickly by another solver or by a better arithmetic-aware backend.
- Whether the project has unlisted scripts, environment setup, or tool binaries that provide a non-PATH route to the original proof environment.
- Whether any bit-level mismatch exists; the current evidence is inconclusive because neither historical N=16 flow completed with PASS or a counterexample.

## Recommended next steps

1. Restore access to the OSS CAD Suite / SBY toolchain and record exact versions. Preserve the current results; use unique output directories for every run.
2. Reproduce N=8 first and verify both the SBY status and PASS marker. Do not change the N=8 configuration or existing result artifacts.
3. Run one bounded N=16 proof at a time while recording wall time and peak RSS externally. Keep the unconstrained miter and all legal inputs.
4. Prove the arithmetic lemmas in a verification-only harness, then compose them to the existing output assertion. Do not treat an unproven cutpoint assumption as a result.
5. Compare Boolector, Z3, and Bitwuzla only after confirming installed SBY/smtbmc support, one run at a time, with separate output directories.
6. Report formal equivalence only after the solver returns a genuine PASS for the complete unconstrained N=16 miter (or after a sound compositional proof establishes the same statement).
