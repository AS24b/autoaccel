# Device 1 N=8 Formal Proof Provenance Audit

Audit date: 2026-12-13

## Conclusion

**A. N=8 formal proof provenance confirmed.**

The saved SBY work directory provides a mutually consistent provenance chain: its run log records copying the formal harness and both RTL files into the staged source directory; that staged harness has `N=8`; the generated Yosys scripts read those staged files; the generated and prepared designs declare `N=8`; and the basecase plus induction logs report PASS. The archived conventional and Karatsuba RTL copies are byte-identical to the currently documented source files by SHA-256.

This is a conclusion from the internal saved-artifact chain, not a signed or externally attested build record. The outer command that launched SBY and cryptographic hashes recorded at run time were not preserved. Those are provenance quality limitations, but the available evidence is sufficient to attribute this saved PASS to an N=8 miter using the current exact multiplier RTL.

No formal run was performed during this audit. No source, config, or proof artifact was modified or regenerated.

## 1. Configuration evidence

The project configuration present at audit time is `formal/multiplier_equiv.sby`; the saved run copy is `results/sby_N8/config.sby`. These formal/config/result paths are untracked in the current worktree. Their SHA-256 hashes match exactly:

`C398159CE3FAAAFEA31CD304022D282F7F8CBE6899E23624E28AD5B6B0DFFA69`

The configuration sets:

- `mode prove`
- `depth 1`
- engine `smtbmc boolector`
- top `multiplier_equiv_formal`, prepared flattened
- source inputs `conventional_multiplier.sv`, `PARAMETERIZED_MUTLIPLIER.sv`, and `multiplier_equiv_formal.sv`

There is **no explicit `chparam N 8`** in the SBY script. Therefore width attribution depends on the harness source copied for this run, which is preserved in the run directory and examined below.

## 2. Historical run records

`results/sby_N8/logfile.txt` records SBY beginning the run in `results\sby_N8` at 23:53:03 and copying these files from the project paths into `results\sby_N8\src\`:

- `rtl/multiplier/conventional_multiplier.sv`
- `rtl/multiplier/PARAMETERIZED_MUTLIPLIER.sv`
- `formal/multiplier_equiv_formal.sv`

It then records Yosys preparation, SMT2 generation, and two `yosys-smtbmc -s boolector` engines: basecase and induction. Both engine logs report passed. The run log ends with `successful proof by k-induction` and `DONE (PASS, rc=0)` at 23:53:09.

Other corroborating result files:

- `results/sby_N8/PASS`: basecase and induction pass, successful k-induction, 6 seconds elapsed.
- `results/sby_N8/status`: `PASS 0 0`.
- `results/sby_N8/multiplier_equiv.xml`: one passing build execution and the assertion testcase at `multiplier_equiv_formal.sv:25`.
- `results/sby_N8/engine_0/logfile_basecase.txt`: assertion check passed.
- `results/sby_N8/engine_0/logfile_induction.txt`: temporal induction passed.

The generated internal Yosys scripts (`model/design.ys`, `design_prep.ys`, and `design_smt2.ys`) are located in the same SBY result directory. `design.ys` explicitly says it is running in `results\sby_N8\src\` and reads the staged source names there. The subsequent scripts read `design.il` and `design_prep.il` from that run's model directory.

**Missing command record:** no saved shell history or outer `sby ...` invocation command was found in the inspected proof directory. The Yosys and solver child commands are recorded in `logfile.txt`, but they do not establish the exact outer command-line arguments used to start SBY. The SBY and Boolector version strings are also absent from these N=8 logs. The generated model identifies Yosys `0.70+16` (git `3bb533450`).

## 3. Staged harness and width

The staged harness at `results/sby_N8/src/multiplier_equiv_formal.sv` declares:

```systemverilog
parameter integer N = 8
```

It instantiates `conventional_multiplier #(.N(N))` and `karatsuba_multiplier #(.N(N))` on shared unconstrained inputs and asserts equality of their full product outputs.

The current file `formal/multiplier_equiv_formal.sv` declares a default of `N=16`. A read-only line comparison shows the parameter default is the only source-line difference between current and staged harnesses. File metadata is consistent with the change occurring after the archived run: staged harness and SBY log timestamps are 23:53:03/23:53:09; the current harness timestamp is 23:57:04. Timestamps are supporting filesystem metadata, not cryptographic proof by themselves.

The run log says SBY copied the harness from the current project path at 23:53:03, and the resulting staged copy is the N=8 version. This resolves the apparent discrepancy between the current default and the historical run width: the no-override configuration elaborated the N=8 default that existed at execution time.

## 4. Generated model parameter values

`results/sby_N8/model/design.il` declares the top module parameter as `N 8`. `design_prep.il` also declares `N 8`. In `design.il`, the elaborated miter includes:

- conventional input `A`: 8 bits
- Karatsuba input `A`: 8 bits
- conventional output `P`: 16 bits
- Karatsuba output `P`: 16 bits
- Karatsuba internal split widths consistent with `HALF=4`

The design model is not being used alone to infer provenance. It is linked to the staged sources by the generated `design.ys` path/comments, the SBY run log's source-copy records, the staged harness contents, the timestamps, and the recorded engine results.

## 5. Archived RTL identity versus current documented RTL

The staged RTL files are byte-identical to the current source files. SHA-256 comparisons performed during this audit:

| RTL | Current source SHA-256 | Staged proof copy SHA-256 | Match |
|---|---|---|---|
| `rtl/multiplier/conventional_multiplier.sv` vs. `results/sby_N8/src/conventional_multiplier.sv` | `336BF9C1794589987ECB97C38E36164DA17A0A32720A4E52C6440D3823644E00` | `336BF9C1794589987ECB97C38E36164DA17A0A32720A4E52C6440D3823644E00` | Yes |
| `rtl/multiplier/PARAMETERIZED_MUTLIPLIER.sv` vs. `results/sby_N8/src/PARAMETERIZED_MUTLIPLIER.sv` | `ACA0B29394A6BDE75BDD629C9C3E9095A4BAB9BAE05C70A5DF111DA20D5D5FB1` | `ACA0B29394A6BDE75BDD629C9C3E9095A4BAB9BAE05C70A5DF111DA20D5D5FB1` | Yes |

The proof therefore compares the exact conventional and single-level Karatsuba RTL contents currently documented in the main `autoaccel/rtl/multiplier/` directory. The proof harness itself used the staged N=8 default; it is not the current N=16-default harness file.

## 6. Confirmed facts and unresolved evidence

### Confirmed from saved artifacts

- The saved SBY result completed with PASS, both basecase and induction passed, and return code 0.
- The staged harness used by the logged run declares `N=8`.
- The generated top and prepared design declare `N=8`.
- The run-generated design scripts read the staged sources in the same result directory.
- The two staged multiplier RTL files match the current documented RTL byte-for-byte.
- The SBY config used for the saved run is byte-identical to `formal/multiplier_equiv.sby` currently present.

### Not preserved / cannot be independently attested

- The outer shell command and all launch-time environment variables for SBY.
- A cryptographic manifest created at proof time binding source hashes to the solver output.
- The exact SBY and Boolector version strings for this run.
- Git tracking/history for the saved proof directory and current formal harness: these paths are untracked in the current worktree, so Git history does not provide an independent commit record for them.

These gaps limit external auditability and exact environment reproduction. They do not contradict the run log, staged N=8 harness, generated N=8 model, or matching RTL hashes.

## Final determination

**A. N=8 formal proof provenance confirmed.** The saved PASS is attributable, within the internally consistent SBY run artifacts, to a proof of the conventional-versus-single-level-Karatsuba equivalence assertion at N=8 using multiplier RTL byte-identical to the current documented files. The missing outer invocation and launch-time manifest should be retained as provenance limitations in any external research package.

