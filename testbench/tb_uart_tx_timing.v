`timescale 1ns/1ps

module tb_uart_tx_timing;

    // Simulation parameters
    localparam integer CLK_FREQ = 100000000;
    localparam integer BAUD_RATE = 10000000;
    localparam integer CLKS_PER_BIT = CLK_FREQ / BAUD_RATE;

    reg clk;
    reg rst;
    reg tx_start;
    reg [7:0] tx_data;

    wire tx;
    wire tx_busy;
    wire tx_done;

    // Timing measurement registers
    integer cycle_count;
    integer last_transition_cycle;
    integer transition_count;
    integer stop_start_cycle;

    reg monitor_enable;

    // Generate 100 MHz clock
    always #5 clk = ~clk;

    // Count rising clock edges
    always @(posedge clk) begin
        cycle_count <= cycle_count + 1;
    end

    // Instantiate UART transmitter
    uart_tx #(
        .CLK_FREQ(CLK_FREQ),
        .BAUD_RATE(BAUD_RATE)
    ) dut (
        .clk(clk),
        .rst(rst),
        .tx_start(tx_start),
        .tx_data(tx_data),
        .tx(tx),
        .tx_busy(tx_busy),
        .tx_done(tx_done)
    );

    // Monitor every TX transition
    always @(tx) begin

        if (monitor_enable) begin

            #1;

            // Check interval between transitions
            if (transition_count > 0) begin

                if ((cycle_count - last_transition_cycle)
                    != CLKS_PER_BIT) begin

                    $fatal(1,
                        "FAIL: Incorrect bit interval at transition %0d",
                        transition_count);

                end

                $display(
                    "PASS: Bit interval %0d = %0d clock cycles",
                    transition_count,
                    cycle_count - last_transition_cycle
                );

            end

            // Expected levels for 0x55:
            // START=0, D0=1, D1=0 ... D7=0, STOP=1

            if ((transition_count % 2) == 0) begin

                if (tx !== 1'b0)
                    $fatal(1, "FAIL: Unexpected TX level");

            end
            else begin

                if (tx !== 1'b1)
                    $fatal(1, "FAIL: Unexpected TX level");

            end

            // Record beginning of STOP bit
            if (transition_count == 9)
                stop_start_cycle = cycle_count;

            last_transition_cycle = cycle_count;
            transition_count = transition_count + 1;

        end

    end

    // Main timing test
    initial begin

        clk = 0;
        rst = 1;
        tx_start = 0;
        tx_data = 0;

        cycle_count = 0;
        last_transition_cycle = 0;
        transition_count = 0;
        stop_start_cycle = -1;
        monitor_enable = 0;

        $dumpfile("simulation/uart_tx_timing.vcd");
        $dumpvars(0, tb_uart_tx_timing);

        $display("--------------------------------");
        $display("Starting UART timing verification");
        $display("--------------------------------");

        // Apply reset
        repeat (3) @(posedge clk);
        #1;

        @(negedge clk);
        rst = 0;

        // Start monitoring before transmission
        @(negedge clk);

        tx_data = 8'h55;
        monitor_enable = 1;
        tx_start = 1;

        // Deassert request after acceptance
        @(negedge clk);
        tx_start = 0;

        // Wait for transmission completion
        wait (tx_done === 1'b1);
        #1;

        monitor_enable = 0;

        // Check number of transitions
        if (transition_count != 10)
            $fatal(1, "FAIL: Expected 10 TX transitions");

        // Check STOP bit duration
        if ((cycle_count - stop_start_cycle)
            != CLKS_PER_BIT)
            $fatal(1, "FAIL: Incorrect STOP bit duration");

        if (tx_busy !== 1'b0)
            $fatal(1, "FAIL: BUSY should be LOW");

        $display("PASS: STOP bit duration = %0d clock cycles",
                 CLKS_PER_BIT);

        $display("PASS: All 8 data bits and frame boundaries verified");

        $display("--------------------------------");
        $display("ALL UART TIMING TESTS PASSED!");
        $display("--------------------------------");

        @(posedge clk);
        #1;

        if (tx_done !== 1'b0)
            $fatal(1, "FAIL: DONE pulse did not clear");

        $finish;

    end

endmodule