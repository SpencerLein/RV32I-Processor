# Bug Reports

## 2026-12-20: dmem stored enable signal instead of data

**Bug**: Every read-back test returned `00000001` instead of written address.

**Location**: `rtl\dmem.sv` line 14 ---> `mem[addr[7:2]] <= mem_write`

**Example**: `FAIL addr=8 got=00000001 expected=deadbeef`

**Root cause**: Wrong signal assigned. `mem_write` is a 1-bit write enable, so a `1` was stored in every word. Actual value to store is `write_data`.

**Fix**: `mem[addr[7:2]] <= write_data;`

**Bug Message**: `FAIL addr=8: got=00000001 expected=deadbeef`

