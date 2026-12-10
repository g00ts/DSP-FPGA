`timescale 1ns / 1ps

// Standalone DAC test used during board bring-up.
// ADC clock disabled; MUX held static; DAC SPI active.
// Generates a 32-point, 1 kHz sine sequence using the 12 MHz Cmod clock.

module dac_only_1khz (
    input  wire sysclk,

    output wire adc_clk,
    output wire mux_a0,
    output wire mux_a1,

    output wire dac_clk,
    output wire dac_sync,
    output wire dac_sdin,

    output wire led
);

    // Disable unused circuits.
    assign adc_clk = 1'b0;
    assign mux_a0  = 1'b0;
    assign mux_a1  = 1'b0;

    assign led = 1'b1;

    // ------------------------------------------------------------
    // 32-point sine LUT
    // Center = 32768, amplitude = 12288
    // ------------------------------------------------------------
    reg [4:0] sine_index = 5'd0;
    reg [15:0] sine_sample;

    always @(*) begin
        case (sine_index)
            5'd0:  sine_sample = 16'd32768;
            5'd1:  sine_sample = 16'd35165;
            5'd2:  sine_sample = 16'd37470;
            5'd3:  sine_sample = 16'd39595;
            5'd4:  sine_sample = 16'd41457;
            5'd5:  sine_sample = 16'd42985;
            5'd6:  sine_sample = 16'd44121;
            5'd7:  sine_sample = 16'd44820;
            5'd8:  sine_sample = 16'd45056;
            5'd9:  sine_sample = 16'd44820;
            5'd10: sine_sample = 16'd44121;
            5'd11: sine_sample = 16'd42985;
            5'd12: sine_sample = 16'd41457;
            5'd13: sine_sample = 16'd39595;
            5'd14: sine_sample = 16'd37470;
            5'd15: sine_sample = 16'd35165;
            5'd16: sine_sample = 16'd32768;
            5'd17: sine_sample = 16'd30371;
            5'd18: sine_sample = 16'd28066;
            5'd19: sine_sample = 16'd25941;
            5'd20: sine_sample = 16'd24079;
            5'd21: sine_sample = 16'd22551;
            5'd22: sine_sample = 16'd21415;
            5'd23: sine_sample = 16'd20716;
            5'd24: sine_sample = 16'd20480;
            5'd25: sine_sample = 16'd20716;
            5'd26: sine_sample = 16'd21415;
            5'd27: sine_sample = 16'd22551;
            5'd28: sine_sample = 16'd24079;
            5'd29: sine_sample = 16'd25941;
            5'd30: sine_sample = 16'd28066;
            5'd31: sine_sample = 16'd30371;
            default: sine_sample = 16'd32768;
        endcase
    end

    // 12 MHz / 375 = 32 kS/s
    // 32 samples / cycle => 1 kHz output waveform
    reg [8:0] sample_counter = 9'd0;
    wire sample_tick = (sample_counter == 9'd374);

    always @(posedge sysclk) begin
        if (sample_tick)
            sample_counter <= 9'd0;
        else
            sample_counter <= sample_counter + 1'b1;
    end

    // DAC SPI signals
    reg dac_clk_reg  = 1'b0;
    reg dac_sync_reg = 1'b1;
    reg dac_sdin_reg = 1'b0;

    assign dac_clk  = dac_clk_reg;
    assign dac_sync = dac_sync_reg;
    assign dac_sdin = dac_sdin_reg;

    reg [23:0] spi_word = 24'd0;
    reg [5:0]  bit_count = 6'd0;
    reg [2:0]  spi_div = 3'd0;
    reg spi_active = 1'b0;
    reg spi_finish = 1'b0;

    reg initialized = 1'b0;
    reg startup_wait_done = 1'b0;
    reg [11:0] startup_counter = 12'd0;

    always @(posedge sysclk) begin
        if (!startup_wait_done) begin
            dac_clk_reg  <= 1'b0;
            dac_sync_reg <= 1'b1;
            dac_sdin_reg <= 1'b0;

            if (startup_counter == 12'd2000) begin
                startup_wait_done <= 1'b1;
                startup_counter   <= 12'd0;
            end else begin
                startup_counter <= startup_counter + 1'b1;
            end
        end

        else if (!initialized && !spi_active && !spi_finish) begin
            spi_word <= 24'h040000;
            bit_count <= 6'd0;
            spi_div   <= 3'd0;
            dac_sync_reg <= 1'b0;
            dac_clk_reg  <= 1'b0;
            dac_sdin_reg <= 1'b0;
            spi_active <= 1'b1;
        end

        else if (initialized && sample_tick && !spi_active && !spi_finish) begin
            spi_word <= {8'h08, sine_sample};
            bit_count <= 6'd0;
            spi_div   <= 3'd0;
            dac_sync_reg <= 1'b0;
            dac_clk_reg  <= 1'b0;
            dac_sdin_reg <= 1'b0;
            spi_active <= 1'b1;
        end

        else if (spi_active) begin
            // Toggle every six 12 MHz clocks => ~1 MHz SCLK
            if (spi_div == 3'd5) begin
                spi_div <= 3'd0;

                if (dac_clk_reg == 1'b0) begin
                    dac_clk_reg <= 1'b1;
                end else begin
                    dac_clk_reg <= 1'b0;

                    if (bit_count == 6'd23) begin
                        spi_active <= 1'b0;
                        spi_finish <= 1'b1;
                    end else begin
                        bit_count <= bit_count + 1'b1;
                        dac_sdin_reg <= spi_word[22 - bit_count];
                    end
                end
            end else begin
                spi_div <= spi_div + 1'b1;
            end
        end

        else if (spi_finish) begin
            dac_sync_reg <= 1'b1;
            dac_clk_reg  <= 1'b0;
            dac_sdin_reg <= 1'b0;
            spi_finish <= 1'b0;

            if (!initialized) begin
                initialized <= 1'b1;
                sine_index <= 5'd0;
            end else begin
                if (sine_index == 5'd31)
                    sine_index <= 5'd0;
                else
                    sine_index <= sine_index + 1'b1;
            end
        end

        else begin
            dac_clk_reg  <= 1'b0;
            dac_sync_reg <= 1'b1;
            dac_sdin_reg <= 1'b0;
        end
    end

endmodule
