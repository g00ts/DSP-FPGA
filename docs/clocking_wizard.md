# Clocking Wizard configuration

The Cmod A7-35T provides a **12 MHz onboard system clock**. The project required a **20 MHz ADC sampling clock**.

## Vivado settings

| Setting | Value |
|---|---:|
| IP instance name | `clk_wiz_1` |
| Input clock | 12.000 MHz |
| Output clock | 20.000 MHz |
| Output port | `clk_out1` |
| Lock indicator | `locked` |

The project used AMD Vivado 2026.1.

## Instantiation

```verilog
wire clk_20mhz;
wire clk_locked;

clk_wiz_1 clock_generator (
    .clk_in1  (sysclk),
    .clk_out1 (clk_20mhz),
    .locked   (clk_locked)
);
```

## External ADC clock

The 20 MHz internal clock was forwarded to the ADC output pin using an Artix-7 `ODDR`:

```verilog
ODDR #(
    .DDR_CLK_EDGE("SAME_EDGE")
) adc_clock_output (
    .Q  (adc_clk),
    .C  (clk_20mhz),
    .CE (1'b1),
    .D1 (1'b1),
    .D2 (1'b0),
    .R  (1'b0),
    .S  (1'b0)
);
```

At 20 MHz:

```text
T = 1 / 20 MHz = 50 ns
```

A ~50 ns period was observed on the oscilloscope during hardware testing.
