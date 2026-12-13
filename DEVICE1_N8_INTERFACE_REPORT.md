# Device 1 N=8 Interface Report

Audit date: 2026-12-13

## Scope

I read `DEVICE1_VERIFICATION_AUDIT.md` completely and inspected the recommended main-tree RTL, N=8 testbench sources, formal harness/configuration, and saved N=8 SymbiYosys artifacts. I did not modify any existing file, compile RTL, run a simulation, invoke formal verification, or attempt N=16. The only file created is this report.

## Recommended configuration

The audit recommends the main `autoaccel/` snapshot at N=8, where conventional and single-level Karatsuba RTL are available together with testbenches and a saved equivalence proof. For interface completeness, both implementations are described below. The single-level Karatsuba module is the candidate architecture; the conventional module is the other multiplier in the comparison and the formal reference.

### Conventional multiplier

- **Exact module:** `conventional_multiplier`
- **Source path:** `autoaccel/rtl/multiplier/conventional_multiplier.sv` (relative to workspace root; from this report directory: `rtl/multiplier/conventional_multiplier.sv`)
- **Complete module declaration and port list:**

```systemverilog
module conventional_multiplier #(
    parameter int N = 8
)(
    input logic [N-1:0] A,
    input logic [N-1:0] B,
    output logic [2*N-1:0] P
);
```

- **Parameters:** `N`, integer, default `8`.
- **Operand signedness:** Unsigned. The ports are packed `logic` vectors without `signed`; arithmetic is unsigned.
- **N=8 ports:** `A[7:0]`, `B[7:0]`; `P[15:0]`.
- **Expected result:** Full product width `2*N` bits (16 bits at N=8).
- **Timing style:** Combinational. The implementation uses continuous assignments and `always_comb`; there are no clock/reset ports or sequential storage elements.

### Single-level Karatsuba multiplier

- **Exact module:** `karatsuba_multiplier`
- **Source path:** `autoaccel/rtl/multiplier/PARAMETERIZED_MUTLIPLIER.sv` (filename spelling is `MUTLIPLIER` in this tree; relative to this report directory: `rtl/multiplier/PARAMETERIZED_MUTLIPLIER.sv`)
- **Complete module declaration and port list:**

```systemverilog
module karatsuba_multiplier #(
    parameter int N = 8      // must be even, >= 2
)(
    input  logic [N-1:0]   A,
    input  logic [N-1:0]   B,
    output logic [2*N-1:0] P
);
```

- **Parameters:** `N`, integer, default `8`; the RTL's initial guard requires even `N >= 2`.
- **Operand signedness:** Unsigned. The ports are packed `logic` vectors without `signed`; the decomposition and multiplications operate on unsigned values.
- **N=8 ports:** `A[7:0]`, `B[7:0]`; `P[15:0]`.
- **Expected result:** Full product width `2*N` bits (16 bits at N=8).
- **Timing style:** Combinational. The output is built from continuous assignments; there are no clock/reset ports or sequential storage elements. The `initial` block checks the parameter only and does not make the datapath sequential.

## Existing N=8 testbench

The conventional multiplier testbench is `autoaccel/tb/tb_conventional_multiplier.sv` and its top module is `tb_conventional_multiplier`. `N` is a testbench parameter defaulting to 8. It tests 8 directed operand pairs and 100 `$urandom` pairs (108 total), compares the DUT output to an inline `a_test * b_test` expected value, and prints `STATUS: PASS` or `STATUS: FAIL`.

The single-level Karatsuba testbench is `autoaccel/tb/tb_PARAMETERIZED_KARATSUBA.sv`. It defines parameterized `karatsuba_multiplier_tb` and top `karatsuba_multiplier_tb_top`. The top instantiates N=8, N=16, and N=32 simultaneously. Its N=8 instance uses 25 corner pairs, 4 directed cases, 16 pattern pairs, and 1000 random pairs (1045 tests). It checks against the inline expression `A * B`, has a watchdog, and prints a summary and `ALL TESTS PASSED` on success. This existing top also contains N=16 and N=32 instances; no simulation was run. No N=8-only Karatsuba top was found.

## Simulator available on this machine

Icarus Verilog is present at:

- Compiler: `C:\Users\anshi\Downloads\oss-cad-suite-windows-x64-20261014\oss-cad-suite\bin\iverilog.exe`
- Runtime: `C:\Users\anshi\Downloads\oss-cad-suite-windows-x64-20261014\oss-cad-suite\bin\vvp.exe`
- Compiler version reported by `iverilog.exe -V`: `Icarus Verilog version 14.0 (devel) (s20260301-579-g15d870a52-dirty)`.

These binaries are not on the active PATH. `vvp.exe -V` was attempted strictly as a version query, not to execute a design; it reported its version lookup could not locate `/yosyshq/lib/ivl\ivlpp` and `/yosyshq/lib/ivl\ivl` helper paths. Therefore the compiler executable is confirmed available, while the runtime's usable environment/setup is not yet confirmed. No compilation or simulation was attempted.

## Saved formal PASS evidence

The saved proof is under `autoaccel/results/sby_N8/`:

- `PASS` contains `Elapsed clock time ... 0:00:06 (6)`, successful basecase and induction results, and `successful proof by k-induction.`
- `status` contains `PASS 0 0`.
- `logfile.txt` ends with `DONE (PASS, rc=0)` and records both the base case and temporal induction as passed using `smtbmc boolector`.
- `config.sby` specifies `mode prove`, depth 1, engine `smtbmc boolector`, and reads `conventional_multiplier.sv`, `PARAMETERIZED_MUTLIPLIER.sv`, and `multiplier_equiv_formal.sv`.
- The formal harness source is `autoaccel/formal/multiplier_equiv_formal.sv`; it asserts equality of `P_conventional` and `P_karatsuba` for shared inputs.
- The generated model at `autoaccel/results/sby_N8/model/design.il` declares `parameter \N 8`, 8-bit A/B signals, and 16-bit product signals, confirming the saved proof model is N=8 despite the harness source's default parameter being 16.
- `autoaccel/results/sby_N8/src/` holds the source copies used by that completed run.

This is evidence of formal equivalence between the conventional and single-level Karatsuba RTL at N=8. It is not a saved simulation transcript and does not establish that a simulation testbench passed.
