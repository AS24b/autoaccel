# Device 1 N=8 Exhaustive Simulation Report

Date: 2026-12-13

## Result

**PASS.** The single-level Karatsuba multiplier passed an exhaustive N=8 simulation of all ordered 8-bit operand pairs:

- Total vectors: 65,536
- Passed: 65,536
- Failed: 0
- Simulator exit code: 0

The complete simulation stdout/stderr and exit code are saved in `autoaccel/results/device1_n8_exhaustive.log`.

Only the previously created N=8 testbench was compiled and run. No N=16/N=32 or formal runs were performed. No RTL, existing testbench, installed suite file, existing formal artifact, or PPA/synthesis result was modified. PATH changes were limited to the tool process. The runtime workaround used a temporary copy of installed runtime files under `%TEMP%`; no software was installed.

## Files used

- DUT RTL: `autoaccel/rtl/multiplier/PARAMETERIZED_MUTLIPLIER.sv`
- Testbench: `autoaccel/tb/tb_karatsuba_n8_exhaustive.sv`
- Compiled image: `%TEMP%\device1_n8_exhaustive\tb_karatsuba_n8_exhaustive.vvp`
- Captured run transcript: `autoaccel/results/device1_n8_exhaustive.log`

The testbench instantiates only `karatsuba_multiplier #(.N(8))`. It uses an unsigned behavioral multiplication reference, compares with case inequality (`!==`), and scores all 256 × 256 operand pairs.

## Toolchain and runtime diagnosis

Installed OSS CAD Suite root:

`C:\Users\anshi\Downloads\oss-cad-suite-windows-x64-20261014\oss-cad-suite`

Installed Icarus binaries and version:

- Compiler: `...\bin\iverilog.exe`
- Runtime: `...\bin\vvp.exe`
- Compiler: Icarus Verilog 14.0 (devel), `s20260301-579-g15d870a52-dirty`
- Runtime: Icarus Verilog 14.0 (devel), `s20260301-579-g15d870a52-dirty`
- Runtime DLL: `...\bin\libvvp-1.dll`
- Runtime modules/configuration: `...\lib\ivl\` (includes `system.vpi`, other VPI modules, `vvp.conf`, and `vvp.tgt`)
- `IVERILOG_ROOT` was unset in the original shell. The suite's own environment scripts set `YOSYSHQ_ROOT` and prepend `bin` and `lib` to PATH; they do not set `IVERILOG_ROOT`.

The suite includes `environment.ps1`, `environment.bat`, and `start.bat`. The PowerShell initializer sets process variables and also invokes `gdk-pixbuf-query-loaders.exe --update-cache`; I did not run that cache-writing step. Instead, I set the suite root and PATH only for the process. A temporary CMD environment with quoted absolute paths was also tried. Neither changed the runtime error.

The cause was the installed runtime's Windows executable-path handling under this restricted execution context. Icarus's Windows VPI loader obtains its executable path with `GetModuleFileName`, calls `GetShortPathName`, then derives the `lib\ivl` module directory. The installed `Downloads\...\bin\vvp.exe` path caused `GetShortPathName` to return 0 with Windows error 5 (access denied). The loader consequently emitted `Missing first \ in exe path!`. A direct read-only probe confirmed this API failure for the installed executable path, while the same API succeeded for a path under `%TEMP%`. The relevant upstream loader logic is in [Icarus `vpi_modules.cc`](https://github.com/steveicarus/iverilog/blob/master/vvp/vpi_modules.cc#L98-L116).

### Safe workaround used

I copied the existing `vvp.exe`, its adjacent `libvvp-1.dll`, and the existing `lib\ivl` module directory into a temporary runtime layout under `%TEMP%\device1_n8_runtime`. This gives the unchanged runtime executable a path for which `GetShortPathName` succeeds. The process-local PATH still includes the installed suite's `bin` and `lib` for DLL resolution. The original suite remains untouched. A small temporary smoke image ran successfully before the exhaustive test.

## Compilation

Compilation was performed from the `autoaccel/` project directory. The output image is in `%TEMP%`, not the repository results directory.

```powershell
$suite = 'C:\Users\anshi\Downloads\oss-cad-suite-windows-x64-20261014\oss-cad-suite'
$env:YOSYSHQ_ROOT = $suite
$env:PATH = "$suite\bin;$suite\lib;$env:PATH"
$build = Join-Path $env:TEMP 'device1_n8_exhaustive'
New-Item -ItemType Directory -Force -Path $build | Out-Null
& "$suite\bin\iverilog.exe" -B "$suite\lib\ivl" -g2012 `
  -s tb_karatsuba_n8_exhaustive `
  -o (Join-Path $build 'tb_karatsuba_n8_exhaustive.vvp') `
  rtl/multiplier/PARAMETERIZED_MUTLIPLIER.sv `
  tb/tb_karatsuba_n8_exhaustive.sv
```

Compilation exit code: `0`. No warnings or errors were emitted.

## Simulation command

The temporary runtime layout contains the installed suite's `vvp.exe` and matching `libvvp-1.dll` under `%TEMP%\device1_n8_runtime\bin`, plus the installed `lib\ivl` directory under `%TEMP%\device1_n8_runtime\lib\ivl`. With the suite `bin` and `lib` in process-local PATH, the compiled image was run as follows:

```powershell
$runtime = Join-Path $env:TEMP 'device1_n8_runtime\bin\vvp.exe'
$image = Join-Path $env:TEMP 'device1_n8_exhaustive\tb_karatsuba_n8_exhaustive.vvp'
& $runtime $image
```

The captured transcript confirms:

```text
TOTAL TESTS: 65536
PASSED TESTS: 65536
FAILED TESTS: 0
STATUS: PASS
```

No warnings or errors appeared in the simulation output.

## Reproduction

1. Use the same installed OSS CAD Suite binaries and source files listed above.
2. Set `YOSYSHQ_ROOT` and prepend suite `bin` and `lib` to PATH in the current process only.
3. Compile with the command shown above; `-B` points to the suite's existing `lib\ivl` helper directory.
4. If the installed `vvp.exe` again reports `Missing first \ in exe path!`, make a temporary copy of `bin\vvp.exe`, `bin\libvvp-1.dll`, and `lib\ivl\` under a short, accessible `%TEMP%` path, then invoke that copied executable on the compiled image. Do not run the suite initializer if avoiding its GDK cache update is required.
5. Archive the complete simulator output and exit code. Accept the run only when it reports 65,536 total, 65,536 passed, zero failed, `STATUS: PASS`, and exit code 0.
