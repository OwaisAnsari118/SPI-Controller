`timescale 1ns / 1ps

module tb_SPI_Master;

// parameters
parameter DATA = 8;
    
// TB signals
reg               serial_clk;
reg               n_reset;
reg  [DATA - 1:0] data_in;
reg               I_MISO;
wire              O_CS;
wire              O_MOSI;
wire [DATA - 1:0] data_out;

// Instantiate SPI Master
SPI_Master
#(
    .DATA(8)
) DUT (
    .serial_clk ( serial_clk ),
    .n_reset    ( n_reset    ),
    .data_in    ( data_in    ),
    .I_MISO     ( I_MISO     ),
    .O_CS       ( O_CS       ),
    .O_MOSI     ( O_MOSI     ),
    .data_out   ( data_out   )
);    
    
// Clock generation
initial begin
    serial_clk = 0;
    forever #5 serial_clk = ~serial_clk; // 100 MHz
end

// Manual slave data to send (MSB first)
reg [DATA-1:0] MISO_DATA = 8'b10101111;
integer i;

initial begin
    n_reset = 0;
    data_in = 8'b10101100;  // Master sends this
    I_MISO  = 0;

    // Apply reset
    #10;
    n_reset = 1;

    // Wait until O_CS is LOW
    wait(O_CS == 0);
    @(posedge serial_clk);  // extra delay to ensure FSM is in TRANSFER

    // Send 8 bits from slave to master (MSB first)
    for (i = DATA-1; i >= 0; i = i - 1) begin
        @(negedge serial_clk);  // change I_MISO on falling edge
        I_MISO = MISO_DATA[i];
    end

    // Wait for STOP state to latch final data
    #50;

    $display("Received data from slave: %b", data_out);
    if (data_out === MISO_DATA)
        $display("Test Passed!");
    else
        $display("Test Failed. Expected: %b", MISO_DATA);

    #20;
    $finish;
end

endmodule
