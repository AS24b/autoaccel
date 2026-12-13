# Device 1 Paper Verification Section — Consistency Audit

Audit date: 2026-12-13

## Scope

Read `DEVICE1_PAPER_VERIFICATION_SECTION.md` and cross-checked its technical and numerical statements against only the four specified evidence reports:

- `DEVICE1_N8_COMPLETE_VERIFICATION_EVIDENCE.md`
- `DEVICE1_FORMAL_PROVENANCE_AUDIT.md`
- `DEVICE1_N8_VERIFICATION_REVIEW.md`
- `DEVICE1_N8_CROSSCHECK_REPORT.md`

No experiment was rerun. The paper section, RTL, and existing evidence were not modified.

## Findings

| Audit item | Finding |
|---|---|
| Exhaustive input coverage | Correct. Both simulation testbenches use nested operand sweeps covering values 0 through 255, testing each of 256 × 256 = 65,536 ordered pairs once. The Karatsuba-only test checks each pair against its unsigned SV multiplication reference; the cross-check test applies all pairs to both DUTs. |
| Mismatch and pass counts | Correct. Karatsuba-only simulation: 65,536 passed, 0 failed. Cross-check simulation: 0 conventional/reference mismatches, 0 Karatsuba/reference mismatches, and 0 DUT-to-DUT mismatches. Both recorded simulator exit codes are 0. |
| Simulation versus formal distinction | Clear and correct. The section describes two simulation experiments separately from the saved SBY proof, does not present the formal result as a vector count, and states that simulation does not establish a formal proof. |
| Formal proof width and provenance | Accurate. The staged harness and generated/prepared models specify N=8; the SBY run log records source staging and basecase/induction PASS; archived RTL hashes match current RTL. The section also notes that the current harness defaults to N=16, the saved config has no explicit `chparam N 8`, and the outer command, launch environment, hash manifest, and exact SBY/Boolector versions are missing. |
| Unsupported wider-width, recursive, or PPA claims | None found. The section explicitly limits conclusions to N=8 and disclaims N=16, N=32, recursive Karatsuba, and PPA/performance claims. |
| Limitations | Explicitly stated: same simulator for both simulation oracles, no X/Z input injection, N=8 scope, formal provenance/reproduction metadata gaps, and no physical metrics. |
| Terminology | Consistent. The RTL `conventional_multiplier` is distinguished from the separate shift-and-add reference function; `karatsuba_multiplier` is identified as single-level/non-recursive; simulation, formal equivalence, mismatch counts, and exit codes are used consistently. |

Additional numerical details in the section are supported: 1 ns settling intervals, simulator completion at 65,537 ns, Icarus Verilog 14.0 devel version string, Yosys 0.70+16 identifier, SBY `mode prove`/depth 1/`smtbmc boolector`, and SBY return code 0. The section correctly describes the shift-and-add reference as a 16-bit accumulator using zero extension and conditional shifted additions without a multiplication operator.

## Corrections needed

**None.** No factual, numerical, terminology, scope, or evidence-attribution corrections are required based on the specified reports.
