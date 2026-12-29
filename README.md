# FIFO Designs in Verilog

This repository contains the Verilog design and simulation of both **Asynchronous FIFO** and **Synchronous FIFO**.

The files are organized into two separate folders:

- `Asynchronous_FIFO`
- `Synchronous_FIFO`

Each folder includes:

- ✅ Design files  
- ✅ Testbench files  
- ✅ Waveform simulation results  
- ✅ Block diagrams of the FIFO architecture

The designs were simulated in **Xilinx Vivado**, and the waveform pictures come from those runs. The benches also run in **Icarus Verilog**. They drive the inputs and stop. They do not check or print anything, so the result is read from the waveform.

---

## 📂 Folder Details

### 🔄 Asynchronous FIFO

Implements a **First-In First-Out** buffer that allows data to be written and read using **different clock domains**. The read and write pointers cross between the clocks in Gray code through two-flip-flop synchronizers. This keeps the risk of metastability low, and because only one bit changes at a time, a pointer is never read half updated.

The benches use a 100 MHz write clock, a 50 MHz read clock and a FIFO of 8 words of 8 bits:

| Bench | What it does | What the waveform shows |
|---|---|---|
| `FIFO_tb1.v` | writes 0 to 9, one word every 20 ns, while reading all the time | the words come out in the order they went in; the run ends with 7 on the output |
| `FIFO_tb2.v` | writes 12 words without reading | `fifoFullOut` rises with the eighth write and the last four words are not stored |
| `FIFO_tb3.v` | writes 4 words, then keeps reading | 0 to 3 come out, then `fifoEmptyOut` rises and the read pointer stops; the output shows X because that memory word was never written |

Other clock ratios and random traffic are not tested here. The pictures for benches 1 and 3 were taken with a shorter reset, so the same sequence appears 20 ns earlier in them.

### 🔁 Synchronous FIFO

Implements a **FIFO queue** where both write and read operations share the **same clock**. It uses circular buffer logic with full and empty flag generation and is simpler than asynchronous FIFO due to no clock domain crossing.

`FIFO_Sync.v` is credited in its first line to the YouTube channel **Explore Electronics Plus**.

The benches use a 100 MHz clock and a FIFO of 8 words (32 bits wide in benches 1 and 3, 8 bits in bench 2):

| Bench | What it does | What the waveform shows |
|---|---|---|
| `sync_tb1.v` | writes and reads one word at a time, 0 to 7 | each word comes out unchanged; `empty` falls after each write and rises after each read |
| `sync_tb2.v` | writes 12 words without reading | `full` rises with the eighth write and stays high |
| `sync_tb3.v` | writes 200, 201 and 202, then reads six times | the three words come out in order, then `empty` rises and the output holds 202 |

---

## 🛠 Tools Used

- **Vivado** – For simulation and waveform analysis
- **Icarus Verilog** and **GTKWave** – To run the same benches without Vivado

---

## ✅ How to Simulate

With **Vivado**:

1. Open **Vivado**
2. Create a new project and add the design files and one testbench from the appropriate folder. Add one testbench at a time, because several of them use the same module name
3. Set the testbench as the top module
4. Run **Behavioral Simulation**
5. View the waveforms in Vivado

With **Icarus Verilog** (shown for bench 1; change the number for the others):

```bash
cd Asynchronous_FIFO
iverilog -g2012 -o tb1.vvp FIFO_tb1.v FIFOTop.v FIFOMemory.v fullGenerator.v emptyGenerator.v synchronizer.v
vvp tb1.vvp              # writes FIFO_tb1.vcd
gtkwave FIFO_tb1.vcd
```

```bash
cd Synchronous_FIFO
iverilog -g2012 -o tb1.vvp sync_tb1.v FIFO_Sync.v
vvp tb1.vvp              # writes sync_tb1.vcd
gtkwave sync_tb1.vcd
```

---

## 📧 Contact

Feel free to open an issue or reach out for suggestions, bugs, or feedback.

---
