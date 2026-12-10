# Hardware test notes

This repository preserves the FPGA-side bring-up and interface-test work for the AM Radio senior design project.

## Verified FPGA-side functions

- Cmod A7-35T programmed successfully from Vivado.
- 12 MHz onboard clock converted to 20 MHz with the Clocking Wizard.
- 20 MHz ADC clock observed on the oscilloscope.
- TMUX1104 control logic exercised.
- Tap 1 / Acquisition Point 1 verified as **S2** with `A1=0`, `A0=1`, EN high.
- Test signal traced through S2, TMUX common output, and THS4503 input.
- Standalone FPGA-to-DAC SPI activity generated.

## ADC isolation test

The ADC path was tested while the DAC interface was disabled:

```verilog
assign dac_clk  = 1'b0;
assign dac_sync = 1'b1;
assign dac_sdin = 1'b0;
```

The ADC still received the FPGA-generated sampling clock.

An unwanted component followed the sampling-clock frequency during troubleshooting. This was treated as evidence that the distortion was associated with the ADC sampling interface. ADC sampling kickback / insufficient isolation was identified as the likely cause.

## DAC isolation test

The standalone DAC test disabled the ADC clock and held the MUX static:

```verilog
assign adc_clk = 1'b0;
assign mux_a0  = 1'b0;
assign mux_a1  = 1'b0;
```

The FPGA then generated DAC80501 SPI traffic and a 32-point 1 kHz sine lookup-table sequence.

The DAC analog output was **not fully verified** because the final PCB contained a grounding error at the DAC interface.

## Important limitation

The final hardware did **not** demonstrate a fully verified:

```text
ADC -> FPGA DSP -> DAC -> audio output
```

chain.

This repository should be read as engineering bring-up and test code rather than a claim of a complete production-ready SDR implementation.
