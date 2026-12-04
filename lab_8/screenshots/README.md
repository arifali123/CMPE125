# Lab 8 report screenshots

Captured from the actual Vivado 2025.2 editor and XSim waveform viewer on
December 3, 2026 (Pacific time), using the repository's unchanged RTL and
testbenches. All three behavioral simulations compiled, elaborated, and passed.

Use the cropped images below in the report. Matching `_vivado_full.png` files
preserve the application window. Source captures use enlarged text, syntax
highlighting, filenames, and line numbers; testbench sections overlap.

## Waveforms and suggested captions

| Image | Suggested caption |
|---|---|
| [Single-port writes and asynchronous reads](01_single_write_read_waveforms.png) | Rising-edge writes and asynchronous address selection. Address 05 receives 2A at 15 ns. With WE low, driving FF does not overwrite 2A. Driving D2 before the 45 ns write edge leaves the old value visible until that edge. |
| [Single-port upper-address readback](02_single_upper_address_readback_waveforms.png) | Readback across addresses 7F and 80 confirms distinct storage across the upper address bit. The pattern is address XOR A5: address 7F returns DA, while address 80 returns 25. WE remains low during readback. |
| [Independent clocks and cross-port reads](03_two_clock_cross_port_readback_waveforms.png) | Port A finishes writing the memory, then Port B reads the shared array using its independent clock. CLK1 has a 10 ns period and CLK2 a 14 ns period. Port B reads A5 from address 00 at 2583 ns, followed by A4 from address 01 at 2597 ns. |
| [Two-clock read-first writes](04_two_clock_read_first_writes_waveforms.png) | Port B overwrites memory with address XOR 5A. At 6167 ns it writes 5A to address 00, while Q2 returns the previously stored A5. Each port updates its output on its own rising edge. |
| [Two-clock disabled writes](05_two_clock_disabled_writes_waveforms.png) | With both write enables low, driving FF on either input leaves the stored byte at address 00 equal to 5A. Port B's output changes from A5 to 5A on its next rising edge after selecting address 00. |
| [True dual-port shared memory](06_true_dual_shared_memory_waveforms.png) | Both ports write different addresses on the same clock edge: address 02 receives 55 and address 03 receives AA. Swapping read addresses exchanges the outputs at 35 ns. Port B then writes F0 to address 03; both ports read F0 at 55 ns. |
| [True dual-port collision priority](07_true_dual_collision_priority_waveforms.png) | At 2625 ns, both ports write address FF with different data, asserting collision. Both outputs first return the old DA. The next read returns Port A's 12, confirming rejection of Port B's 34. Later accesses demonstrate read-first behavior for writes from either port. |

Addresses and bytes are hexadecimal; clocks, write enables, and collision are
binary. The value column corresponds to the yellow time cursor. Red `XX`
indicates unspecified contents of unwritten memory. The waveform trace ends
when the testbench calls `$finish`; the remaining visible time axis is blank.

## Source code

| Design | Implementation | Testbench |
|---|---|---|
| Single-port RAM | [ram_single.v](10_source_ram_single.png) | [Part 1](13_source_single_tb_part1.png), [part 2](14_source_single_tb_part2.png) |
| Two-clock dual-port RAM | [ram_dual_two_clocks.v](11_source_ram_dual_two_clocks.png) | [Part 1](15_source_two_clock_tb_part1.png), [part 2](16_source_two_clock_tb_part2.png) |
| True dual-port RAM | [ram_true_dual_port.v](12_source_ram_true_dual_port.png) | [Part 1](17_source_true_dual_tb_part1.png), [part 2](18_source_true_dual_tb_part2.png) |

## Simulation results

These application captures include the actual XSim completion message in the
Tcl Console and the corresponding testbench:

- [Single-port: ALL SINGLE-PORT TESTS PASSED](90_single_simulation_pass.png), completed at 5161 ns.
- [Two-clock: ALL TWO-CLOCK DUAL-PORT TESTS PASSED](91_two_clock_simulation_pass.png), completed at 12356 ns.
- [True dual-port: ALL TRUE DUAL-PORT TESTS PASSED](92_true_dual_simulation_pass.png), completed at 2696 ns.

Each testbench checks the full 256-byte memory. The waveform close-ups show
selected transactions from those runs. The two-clock implementation avoids
conflicting same-address writes across independent clocks; the true dual-port
implementation explicitly resolves simultaneous same-address writes through
Port A.
