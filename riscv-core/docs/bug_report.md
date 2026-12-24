# Bug Reports

## 2026-12-20: dmem stored enable signal instead of data

**Bug**: Every read-back test returned `00000001` instead of written address.

**Location**: `rtl\dmem.sv` line 14 ---> `mem[addr[7:2]] <= mem_write`

**Example**: `FAIL addr=8 got=00000001 expected=deadbeef`

**Root cause**: Wrong signal assigned. `mem_write` is a 1-bit write enable, so a `1` was stored in every word. Actual value to store is `write_data`.

**Fix**: `mem[addr[7:2]] <= write_data;`

**Bug Message**: `FAIL addr=8: got=00000001 expected=deadbeef`

## 2026-12-24: dmem_tb did not connect funct3

**Bug**: Every load returned `xxxxxxxx` (18 errors).

**Location**: `tb\dmem_tb.sv`, `dmem` instance

**Example**: `FAIL funct3=010 addr=8: got=xxxxxxxx expected=deadbeef`

**Root cause**: `funct3` was added to `dmem` but not connected in the testbench. With it floating, `byte_en` fell to its default of `0000`, so nothing was ever written.

**Fix**: Added `.funct3(funct3)` to the instance. Now compiling with `-Wall`, which warns about floating inputs.
