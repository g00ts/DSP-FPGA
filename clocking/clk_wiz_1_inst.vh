// Vivado Clocking Wizard instantiation
// clk_in1  = 12.000 MHz
// clk_out1 = 20.000 MHz

wire clk_20mhz;
wire clk_locked;

clk_wiz_1 clock_generator (
    .clk_in1  (sysclk),
    .clk_out1 (clk_20mhz),
    .locked   (clk_locked)
);
