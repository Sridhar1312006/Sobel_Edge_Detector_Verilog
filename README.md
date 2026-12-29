# Sobel Edge Detector (Verilog RTL)

An 8×8 image Sobel edge detector implemented in Verilog using an FSM-based architecture, fixed-point RGB-to-grayscale conversion, 3×3 zero-padded convolution, and L1-norm gradient magnitude approximation.

## Features
- **Fixed-Point Grayscale Conversion:** `Y = (306*R + 601*G + 117*B) >> 10`
- **3×3 Sobel Convolution:** Horizontal (`Gx`) and vertical (`Gy`) gradients with zero padding at image boundaries
- **Hardware-Friendly Magnitude:** L1-norm approximation (`|Gx| + |Gy|`) instead of square root
- **Thresholding:** Binary edge classification (`magnitude > THRESHOLD`)
- **FSM Control:** `S_IDLE -> S_LOAD -> S_GRAY -> S_SOBEL -> S_DUMP -> S_DONE`

## Project Structure
- `rtl/` – Verilog DUT (`sobel_edge_detector.v`)
- `tb/` – Directed testbench (`tb_sobel_edge_detector.v`)
- `constraints/` – Vivado timing constraint (`constraints.xdc` for 100 MHz clock)
- `sim/` – Sample input RGB hex file (`image_rgb.hex`)
- `sobel_docs/` – Vivado simulation waveforms, schematic, and timing reports

## Implementation & Timing Summary (100 MHz Target)
- **Device:** Kintex-7 (`xc7k70tfbv676-1`)
- **Worst Negative Slack (WNS):** `6.933 ns` (Timing Met)
- **Worst Hold Slack (WHS):** `0.178 ns` (Timing Met)
- **Utilization:** `48 LUTs`, `52 Flip-Flops`
- **Total On-Chip Power:** `0.083 W`

## Results & Waveforms

### Elaborated Schematic & Utilization
![Schematic and Utilization](sobel_docs/schematic_and_utilization.png)

### Timing Summary (Implemented Design)
![Timing Summary](sobel_docs/timing_summary.png)

### Simulation Waveform (Start & Reset)
![Waveform Start](sobel_docs/waveform_start_console.png)

### Simulation Waveform (Done Signal at ~1355 ns)
![Waveform Done](sobel_docs/waveform_done.png)
