# DSP-FPGA — MUX Radio FPGA

FPGA bring-up and interface-test code for a UCCS senior design hybrid analog/digital AM radio receiver.

The digital subsystem uses a **Digilent Cmod A7-35T (Artix-7)** with Verilog in **AMD Vivado 2026.1** to control the TMUX1104 analog multiplexer, generate the ADC sampling clock, receive the 14-bit ADC bus, and communicate with a DAC.

> **Project status:** FPGA programming, 12 MHz → 20 MHz clock generation, TMUX control, signal routing to the ADC front end, and standalone DAC SPI activity were exercised. The complete ADC → FPGA DSP → DAC signal path was **not fully verified** on the final PCB because of ADC input-interface distortion and a DAC grounding fault.

## Hardware

- Digilent Cmod A7-35T / Xilinx Artix-7
- TI TMUX1104 4:1 analog multiplexer
- TI THS4503 fully differential amplifier
- ADC14L020 14-bit ADC
- DAC80501 DAC
- FPGA onboard clock: **12 MHz**
- ADC sampling target: **20 MSPS**

## Repository layout

```text
DSP-FPGA/
├── README.md
├── LICENSE
├── .gitignore
├── src/
│   └── mux_radio_top.v
├── examples/
│   ├── adc_only_test.v
│   ├── dac_only_1khz.v
│   └── mux_s2_test.v
├── clocking/
│   └── clk_wiz_1_inst.vh
├── constraints/
│   └── cmod_a7_mux_radio.xdc
└── docs/
    ├── clocking_wizard.md
    └── test_notes.md
```

## Main files

### `src/mux_radio_top.v`
Top-level FPGA bring-up file. It generates the 20 MHz ADC clock, selects Tap 1 / S2, captures the 14-bit ADC bus, and leaves the DAC inactive.

### `examples/adc_only_test.v`
ADC isolation test: ADC clock active at 20 MHz, Tap 1 / S2 selected, DAC disabled.

### `examples/dac_only_1khz.v`
Standalone DAC test: ADC clock disabled, MUX held static, FPGA generates a 1 kHz sine sequence and sends it over SPI.

### `examples/mux_s2_test.v`
Minimal TMUX selection test for Tap 1 / S2.

### `docs/clocking_wizard.md`
Clocking Wizard setup: 12 MHz input → 20 MHz output.

### `constraints/cmod_a7_mux_radio.xdc`
Cmod A7 package-pin assignments used during the project.

## Clock generation

```verilog
wire clk_20mhz;
wire clk_locked;

clk_wiz_1 clock_generator (
    .clk_in1  (sysclk),
    .clk_out1 (clk_20mhz),
    .locked   (clk_locked)
);
```

The external ADC clock was forwarded with an Artix-7 `ODDR`. The measured clock period was approximately **50 ns**, corresponding to **20 MHz**.

## TMUX1104 mapping

| Acquisition point | Source | A1 | A0 |
|---|---|---:|---:|
| Tap 1 | S2 | 0 | 1 |
| Tap 2 | S1 | 0 | 0 |
| Tap 3 | S3 | 1 | 0 |

EN must be high to connect a source to the common output. S4 was unused.

## Isolation strategy

**ADC-only test**

```text
ADC clock: 20 MHz ON
TMUX: Tap 1 / S2 selected
DAC SPI: OFF
```

**DAC-only test**

```text
ADC clock: OFF
TMUX: static
DAC SPI: ON
```

## Known limitations

During final integration, an unwanted clock-correlated disturbance appeared at the ADC input path and followed changes in the sampling-clock frequency. Sampling kickback / insufficient input isolation was identified as the likely cause, and a later PCB revision added an input network intended to address it.

The DAC analog output was not fully verified on the final PCB because the DAC ground connection was incorrect.

This repository therefore documents **FPGA interface and bring-up work**, not a fully verified production AM-radio DSP implementation.

## License

Released under the **MIT License**. See [LICENSE](LICENSE).
