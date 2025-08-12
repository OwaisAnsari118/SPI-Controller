
// Clock Divider for System clock to desired clock for your design.
module CLK_DIV
#(
    parameter SYSTEM_CLK_HZ = 50_000_000,  // 50 MHz system frequency
    parameter SERIAL_CLK_HZ = 10_000_000   // 10 MHz serial frequency
)
(
    input      clk,        // Main system clock
    input      n_reset,    // Active-low reset
    output reg serial_clk  // Output clock
);

// Calculation of Divisor
localparam integer DIVISOR = SYSTEM_CLK_HZ / (2 * SERIAL_CLK_HZ);

reg [15:0] clk_counter;

always @(posedge clk or negedge n_reset) begin
    if (!n_reset) begin
        clk_counter <= 1'b0;  
        serial_clk  <= 1'b0;
    end
    else begin
        if (clk_counter == DIVISOR - 1) begin
            clk_counter <= 1'b0;
            serial_clk  <= ~serial_clk;
        end
        else begin
            clk_counter <= clk_counter + 1;
        end
    end
end

endmodule