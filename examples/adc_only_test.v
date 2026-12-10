`timescale 1ns / 1ps

// ADC-only isolation test.
// DAC disabled; ADC clock active at 20 MHz; Tap 1 / S2 selected.

module adc_only_test (
    input  wire        sysclk,
    input  wire [13:0] adc_data,
    output wire        adc_clk,
    output wire        mux_a0,
    output wire        mux_a1,
    output wire        dac_clk,
    output wire        dac_sync,
    output wire        dac_sdin,
    output wire        led
);

    wire clk_20mhz;
    wire clk_locked;

    clk_wiz_1 clock_generator (
        .clk_in1  (sysclk),
        .clk_out1 (clk_20mhz),
        .locked   (clk_locked)
    );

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

    // S2 / Tap 1
    assign mux_a1 = 1'b0;
    assign mux_a0 = 1'b1;

    // DAC disabled during ADC isolation testing.
    assign dac_clk  = 1'b0;
    assign dac_sync = 1'b1;
    assign dac_sdin = 1'b0;

    reg [13:0] adc_sample = 14'd0;
    always @(posedge clk_20mhz) begin
        if (clk_locked)
            adc_sample <= adc_data;
    end

    assign led = clk_locked;

endmodule
