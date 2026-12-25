`timescale 1ns/1ps

module tb_uart_tx;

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

    integer i;

    // Generate 100 MHz clock
    always #5 clk = ~clk;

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

    // Task to transmit and verify one byte
    task automatic send_and_check(input [7:0] test_data);

        integer k;

        begin

            @(negedge clk);

            tx_data = test_data;
            tx_start = 1'b1;

            // Accept transmission
            @(posedge clk);
            #1;

            if (tx_busy !== 1'b1 || tx !== 1'b0)
                $fatal(1, "FAIL: START condition for %h", test_data);

            tx_start = 1'b0;

            // Verify start bit
            repeat (CLKS_PER_BIT/2) @(posedge clk);
            #1;

            if (tx !== 1'b0)
                $fatal(1, "FAIL: START bit for %h", test_data);

            // Verify eight data bits
            for (k = 0; k < 8; k = k + 1) begin

                repeat (CLKS_PER_BIT) @(posedge clk);
                #1;

                if (tx !== test_data[k])
                    $fatal(1,
                        "FAIL: Data %h, bit %0d",
                        test_data, k);

                if (tx_busy !== 1'b1)
                    $fatal(1, "FAIL: BUSY signal dropped early");

            end

            // Verify stop bit
            repeat (CLKS_PER_BIT) @(posedge clk);
            #1;

            if (tx !== 1'b1)
                $fatal(1, "FAIL: STOP bit for %h", test_data);

            // Wait for transmission completion
            wait (tx_done === 1'b1);
            #1;

            if (tx_busy !== 1'b0)
                $fatal(1, "FAIL: BUSY signal after transmission");

            // Check completion pulse
            @(posedge clk);
            #1;

            if (tx_done !== 1'b0)
                $fatal(1, "FAIL: DONE pulse width");

            $display("PASS: UART transmitted byte %h", test_data);

        end

    endtask
    task automatic reset_during_tx;

        begin

            $display("--------------------------------");
            $display("Testing reset during transmission");

            // Start a new transmission
            @(negedge clk);

            tx_data = 8'hA5;
            tx_start = 1'b1;

            @(posedge clk);
            #1;

            if (tx_busy !== 1'b1 || tx !== 1'b0)
                $fatal(1, "FAIL: Transmission did not start");

            tx_start = 1'b0;

            // Wait until the transmitter is sending data
            repeat (CLKS_PER_BIT * 3) @(posedge clk);
            #1;

            if (tx_busy !== 1'b1)
                $fatal(1, "FAIL: Transmitter not busy before reset");

            // Apply synchronous reset
            @(negedge clk);
            rst = 1'b1;

            @(posedge clk);
            #1;

            // Verify reset behaviour
            if (tx !== 1'b1)
                $fatal(1, "FAIL: TX not HIGH after reset");

            if (tx_busy !== 1'b0)
                $fatal(1, "FAIL: BUSY not LOW after reset");

            if (tx_done !== 1'b0)
                $fatal(1, "FAIL: DONE not LOW after reset");

            $display("PASS: Reset interrupted transmission safely");

            // Release reset
            @(negedge clk);
            rst = 1'b0;

        end

    endtask
    // Main test sequence
    initial begin

        clk = 0;
        rst = 1;
        tx_start = 0;
        tx_data = 0;


        $dumpfile("simulation/uart_tx_multi_pattern.vcd");
        $dumpvars(0, tb_uart_tx);

        $display("Starting UART TX verification...");

        // Apply reset
        repeat (3) @(posedge clk);
        #1;

        if (tx !== 1'b1)
            $fatal(1, "FAIL: Reset condition");

        @(negedge clk);
        rst = 0;

        // Test different data patterns
        send_and_check(8'h55);
        send_and_check(8'hA3);
        send_and_check(8'hFF);
        send_and_check(8'h00);
        $display("--------------------------------");
        $display("Testing consecutive transmissions");

        send_and_check(8'h12);
        send_and_check(8'h34);

        send_and_check(8'hAB);
        send_and_check(8'hCD);
        reset_during_tx();
        send_and_check(8'h3C);

        $display("--------------------------------");
        $display("ALL MULTI-PATTERN TESTS PASSED!");
        $display("--------------------------------");

        $finish;

    end

endmodule