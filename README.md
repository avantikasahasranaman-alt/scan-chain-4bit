# 4-Bit Scan Chain for Design-for-Test

A Verilog RTL exercise showing how scan mode lets a testbench load and observe internal register state through a serial interface.

| Condition | Behavior |
| --- | --- |
| `reset_n = 0` | Asynchronously clears `scan_reg` and `data_out`. |
| `scan_en = 1` | Each rising clock edge shifts `scan_in` into bit 0. `scan_out` exposes bit 3, and `data_out` holds its previous value. |
| `scan_en = 0` | Each rising edge loads `data_in` into `scan_reg` and copies the **pre-edge** state of `scan_reg` into `data_out`. |

## Waveform from the original exercise

![Original waveform showing reset, functional load, four scan shifts, and parallel readback](docs/original-waveform.png)

The waveform displays bus values in hex. After loading `0xA` (binary `1010`), the testbench applies serial bits **1, 0, 1, 1** on successive rising edges. The scan register moves through `0x5 → 0xA → 0x5 → 0xB`. When scan mode is disabled, the next rising edge transfers `0xB` to `data_out` while loading `0x0` into the scan register.

## Run the self-checking testbench

Install Icarus Verilog and run these commands from the repository root:

```sh
iverilog -g2012 -Wall -s tb_scan_chain_4bit -o scan_chain.vvp rtl/scan_chain_4bit.v tb/tb_scan_chain_4bit.sv
vvp scan_chain.vvp
```

A successful run prints a `PASS` line. Open the generated `scan_chain_4bit.vcd` in a VCD viewer such as GTKWave. Add `clk`, `reset_n`, `scan_en`, `scan_in`, `scan_out`, `data_in`, `data_out`, and the DUT's `scan_reg` to inspect individual transitions.

The packaged testbench follows the sequence shown above and adds checks for shifted-out bits, output hold during scan, functional capture, and reset between clock edges. Its final reset check extends the sequence shown in the original waveform.

## Repository files

- [RTL design](rtl/scan_chain_4bit.v)
- [Self-checking testbench](tb/tb_scan_chain_4bit.sv)
- [Original waveform](docs/original-waveform.png)

