# How to Make a Testbench From Scratch

1. Make an EMPTY MODULE with no ports, named after the verilog file your testing
2. Declare signals for every port ***For ALU testbench its logic [31:0] a, b, y
3. Connect the design through DUT(Device Under Test)
4. Drive inputs, wait, check. Set values, wait #1 then compare whats expected
5. Cover edge cases( zero, negative numbers, largest values)
6. Report and Finish. Count and report failures
