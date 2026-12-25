`timescale 1ns/1ps

module uart_tx #(
    parameter integer CLK_FREQ  = 50000000,
    parameter integer BAUD_RATE = 9600
)(
    input wire clk,
    input wire rst,
    input wire tx_start,
    input wire [7:0] tx_data,

    output reg tx,
    output reg tx_busy,
    output reg tx_done
);

// Calculate clock cycles required for one UART bit
localparam integer CLKS_PER_BIT =
    CLK_FREQ / BAUD_RATE;

// Calculate counter width
localparam integer COUNT_WIDTH =
    $clog2(CLKS_PER_BIT);

// FSM state declarations
localparam [1:0] S_IDLE  = 2'b00;
localparam [1:0] S_START = 2'b01;
localparam [1:0] S_DATA  = 2'b10;
localparam [1:0] S_STOP  = 2'b11;

// Internal registers
reg [1:0] state;

reg [COUNT_WIDTH-1:0] clk_count;
reg [2:0] bit_index;
reg [7:0] shift_reg;
always @(posedge clk) begin

    if (rst) begin

        state     <= S_IDLE;
        clk_count <= 0;
        bit_index <= 0;
        shift_reg <= 0;

        tx      <= 1'b1;
        tx_busy <= 1'b0;
        tx_done <= 1'b0;

    end
    else begin

        tx_done <= 1'b0;

        case (state)

            S_IDLE: begin

                tx        <= 1'b1;
                tx_busy   <= 1'b0;
                clk_count <= 0;
                bit_index <= 0;

                if (tx_start) begin

                    shift_reg <= tx_data;

                    tx      <= 1'b0;
                    tx_busy <= 1'b1;

                    state <= S_START;

                end

            end
            S_START: begin

                tx <= 1'b0;
                tx_busy <= 1'b1;

                if (clk_count == CLKS_PER_BIT - 1) begin

                    clk_count <= 0;
                    bit_index <= 0;

                    tx <= shift_reg[0];

                    state <= S_DATA;

                end
                else begin

                    clk_count <= clk_count + 1'b1;

                end

            end
                        S_DATA: begin

                tx_busy <= 1'b1;

                if (clk_count == CLKS_PER_BIT - 1) begin

                    clk_count <= 0;

                    if (bit_index == 3'd7) begin

                        tx <= 1'b1;
                        state <= S_STOP;

                    end
                    else begin

                        bit_index <= bit_index + 1'b1;

                        shift_reg <= {1'b0, shift_reg[7:1]};

                        tx <= shift_reg[1];

                    end

                end
                else begin

                    clk_count <= clk_count + 1'b1;

                end

            end
                        S_STOP: begin

                tx <= 1'b1;
                tx_busy <= 1'b1;

                if (clk_count == CLKS_PER_BIT - 1) begin

                    clk_count <= 0;

                    tx_busy <= 1'b0;
                    tx_done <= 1'b1;

                    state <= S_IDLE;

                end
                else begin

                    clk_count <= clk_count + 1'b1;

                end

            end

default: begin

    state     <= S_IDLE;
    clk_count <= 0;
    bit_index <= 0;

    tx      <= 1'b1;
    tx_busy <= 1'b0;

end

        endcase

    end

end

endmodule