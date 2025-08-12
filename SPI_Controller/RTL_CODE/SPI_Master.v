
// THIS VERILOG CODE IS FOR SPI MASTER.
module SPI_Master 
#(
    parameter DATA = 8                    // Parametrized data
)(
    input                     serial_clk, // Serial Clock
    input                     n_reset,    // Active low reset
    input        [DATA - 1:0] data_in,    // 8 bit data in
    input                     I_MISO,     // Master in slave out [ MASTER <--- SLAVE ]
    output  reg               O_CS,       // Active low
    output  reg               O_MOSI,     // Master out slave in [ MASTER ---> SLAVE ]
    output  reg  [DATA - 1:0] data_out    // 8 bit data out
);

// FSM State..
localparam [1:0] IDLE     = 2'b00,
                 START    = 2'b01,
                 TRANSFER = 2'b10,
                 STOP     = 2'b11;
                 
reg [1:0] next_state, current_state;
                 
reg [DATA - 1:0] tx_shift_reg;
reg [DATA - 1:0] rx_shift_reg;
reg [3:0]        shift_count;

// Reset Logic
always@(posedge serial_clk or negedge n_reset) begin
    if(!n_reset)
        current_state <= IDLE;
    else
        current_state <= next_state;
end

// Next State Logic
always@(*) begin
    case(current_state)
        IDLE:     next_state = START;
        START:    next_state = TRANSFER;
        TRANSFER: next_state = (shift_count == DATA) ? STOP : TRANSFER;
        STOP:     next_state = IDLE;
        default:  next_state = IDLE;
    endcase 
end

// Output Logic
always@(posedge serial_clk or negedge n_reset) begin
    if(!n_reset) begin
        data_out     <= {DATA{1'b0}};
        O_CS         <= 1'b1; 
        O_MOSI       <= 1'b0;
        tx_shift_reg <= {DATA{1'b0}};
        rx_shift_reg <= {DATA{1'b0}};
        shift_count  <= 4'b0000;
    end
    else begin
        case(current_state)
            IDLE: begin
                O_CS   <= 1'b1;
                O_MOSI <= 1'b0;
            end
            START: begin
                O_CS         <= 1'b0;
                tx_shift_reg <= data_in;
                rx_shift_reg <= {DATA{1'b0}};
                shift_count  <= 4'b0000; 
            end
            
            TRANSFER: begin
                O_MOSI       <= tx_shift_reg[DATA - 1];
                tx_shift_reg <= {tx_shift_reg[DATA - 2:0], 1'b0};
                rx_shift_reg <= {rx_shift_reg[DATA - 2:0], I_MISO};
                shift_count  <= shift_count + 1;
            end
            
            STOP: begin
                O_CS <= 1'b1;
                data_out <= rx_shift_reg;
            end
        endcase
    end
end

endmodule