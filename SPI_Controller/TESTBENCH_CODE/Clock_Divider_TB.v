
// Testbench of Clock Divider
module CLK_DIV_TB();
localparam SYSTEM_CLK_HZ = 50_000_000;
localparam SERIAL_CLK_HZ = 10_000_000;
    
reg     clk;
reg     n_reset;
wire    serial_clk;

// DUT Intantiation 
CLK_DIV
#(
    .SYSTEM_CLK_HZ ( 50_000_000 ),
    .SERIAL_CLK_HZ ( 10_000_000 )
) dut (
    .clk        ( clk        ),
    .n_reset    ( n_reset    ),
    .serial_clk ( serial_clk )
);

//Clock generation
initial begin
    clk = 1'b0;
    forever #10 clk = ~clk;
end

// Reset generation
initial begin
    n_reset = 1'b0;
    #10
    n_reset = 1'b1;
    
    #1000
    $finish;
end
     
endmodule
