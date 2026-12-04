# Lab 8 — Dual-Port Memory Design

Open the project from the repo root.

```sh
./lab open lab_8
```

The project contains the three RAM designs and their testbenches required by
the Lab 8 handout. Following the instructor's clarification, all addresses
are eight bits and each RAM stores 256 words of eight bits, or 256 bytes.
Addresses range from 0 to 255. The PDF's original example used 128 locations
with seven-bit addresses.

The project starts with `tb_ram_single.v` enabled. To switch, close the
running simulation, then right-click the current file in **Simulation Sources**
and choose **Disable File**. Right-click the next testbench, choose
**Enable File**, and run **Behavioral Simulation**. Keep one testbench
enabled at a time. The project remembers which file is enabled.
All three testbench files use the simulation top `lab8_tb`.

| Design | Testbench file | What it checks |
|---|---|---|
| `ram_single` | `tb_ram_single.v` | Asynchronous reads, rising-edge writes, disabled writes, and pattern readback at all 256 addresses |
| `ram_dual_two_clocks` | `tb_ram_dual_two_clocks.v` | Full-memory cross-port readback with independent 10 ns and 14 ns clocks, read-first writes, and disabled writes |
| `ram_true_dual_port` | `tb_ram_true_dual_port.v` | Full-memory readback, simultaneous writes, A-priority collisions, and read-first access in both directions |

The given single-port RAM combines asynchronous reads with synchronous writes.
Both dual-port implementations have synchronous reads and writes with one
shared storage array per design.

## Two-clock RAM

In `ram_dual_two_clocks`, port A reads and writes on the rising edge of
`clk1`, and port B reads and writes on the rising edge of `clk2`.
Each port has its own address, data input, write enable, and output.
Both ports access the same memory array. Changing an address updates its
output at that port's next rising edge. On a same-port write edge, the
output returns the old byte.

Avoid same-address access while either port writes that location. Conflicting
access across the independent clocks has undefined results. The testbench
uses different addresses during writes and reads data through the other
port after writing finishes.

## True dual-port collision policy

In `ram_true_dual_port`, both ports execute on the shared clock.
Port A has priority when both ports write the same location on the same
edge. Port B's conflicting write is rejected. Concurrent writes to
different addresses both succeed. Both outputs read the value held before
the edge, including when either port writes that address.

The combinational output `collision` is high when both write enables
are high and the addresses match. Sample it at the write edge.

Unwritten locations have unspecified contents.
All three testbenches check the upper address bit and distinct storage across
the full address range, including addresses 0, 127, 128, and 255.

Use **Zoom Fit** in the waveform window and check the Tcl Console for the
`ALL ... TESTS PASSED` message. Expand the design instance to inspect the
memory. Capture compilation output and simulation waveforms for each design.

Submit the three implementations, their testbenches, and screenshots in a
report following the Canvas report guideline. See [the report guide](REPORT_GUIDE.md).
