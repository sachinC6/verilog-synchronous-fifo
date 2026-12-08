
`timescale 1ns/1ps

module fifo_tb;

    parameter DATA_WIDTH = 8;
    parameter DEPTH = 16;

    reg clk;
    reg rst;
    reg wr_en;
    reg rd_en;
    reg [DATA_WIDTH-1:0] data_in;

    wire [DATA_WIDTH-1:0] data_out;
    wire full;
    wire empty;

    integer i;

    // Instantiate FIFO
    synchronous_fifo #(
        .DATA_WIDTH(DATA_WIDTH),
        .DEPTH(DEPTH)
    ) dut (
        .clk(clk),
        .rst(rst),
        .wr_en(wr_en),
        .rd_en(rd_en),
        .data_in(data_in),
        .data_out(data_out),
        .full(full),
        .empty(empty)
    );

    // Clock generation: 10 ns period
    always #5 clk = ~clk;

    // Write task
    task write_data;
        input [DATA_WIDTH-1:0] value;
        begin
            @(negedge clk);
            data_in = value;
            wr_en = 1;
            rd_en = 0;

            @(posedge clk);
            #1;
            wr_en = 0;
        end
    endtask

    // Read and check task
    task read_expect;
        input [DATA_WIDTH-1:0] expected;
        begin
            @(negedge clk);
            rd_en = 1;
            wr_en = 0;

            @(posedge clk);
            #1;

            if (data_out !== expected) begin
                $display("FAIL: Expected %h, Got %h",
                         expected, data_out);
                $finish;
            end
            else begin
                $display("PASS: Read %h", data_out);
            end

            rd_en = 0;
        end
    endtask

    initial begin

        clk = 0;
        rst = 1;
        wr_en = 0;
        rd_en = 0;
        data_in = 0;

        $display("--------------------------------");
        $display("SYNCHRONOUS FIFO TEST STARTED");
        $display("--------------------------------");

        // Test 1: Reset
        repeat (2) @(posedge clk);
        #1;
        rst = 0;

        if (empty !== 1'b1 || full !== 1'b0) begin
            $display("FAIL: Reset test");
            $finish;
        end
        $display("PASS: Reset test");

        // Test 2: Empty FIFO read protection
        @(negedge clk);
        rd_en = 1;
        @(posedge clk);
        #1;
        rd_en = 0;

        if (empty !== 1'b1 || data_out !== 0) begin
            $display("FAIL: Empty read protection");
            $finish;
        end
        $display("PASS: Empty read protection");

        // Test 3: Basic write and read
        write_data(8'h10);
        write_data(8'h11);
        write_data(8'h12);

        read_expect(8'h10);
        read_expect(8'h11);
        read_expect(8'h12);

        if (empty !== 1'b1) begin
            $display("FAIL: FIFO should be empty");
            $finish;
        end
        $display("PASS: Basic FIFO operation");

        // Test 4: Simultaneous read and write
        write_data(8'hA1);
        write_data(8'hA2);

        @(negedge clk);
        wr_en = 1;
        rd_en = 1;
        data_in = 8'hA3;

        @(posedge clk);
        #1;

        if (data_out !== 8'hA1) begin
            $display("FAIL: Simultaneous read/write");
            $finish;
        end
        $display("PASS: Simultaneous read/write");

        wr_en = 0;
        rd_en = 0;

        read_expect(8'hA2);
        read_expect(8'hA3);

        // Test 5: Fill FIFO completely
        for (i = 0; i < DEPTH; i = i + 1)
            write_data(i);

        if (full !== 1'b1) begin
            $display("FAIL: Full flag");
            $finish;
        end
        $display("PASS: Full flag");

        // Attempt write when full
        write_data(8'hEE);

        if (full !== 1'b1) begin
            $display("FAIL: Full write protection");
            $finish;
        end
        $display("PASS: Full write protection");

        // Read all stored values
        for (i = 0; i < DEPTH; i = i + 1)
            read_expect(i);

        if (empty !== 1'b1) begin
            $display("FAIL: Empty flag after draining");
            $finish;
        end
        $display("PASS: Empty flag after draining");

        // Test 6: Pointer wraparound
        // Write 12 values
        for (i = 0; i < 12; i = i + 1)
            write_data(8'h20 + i);

        // Read 8 values
        for (i = 0; i < 8; i = i + 1)
            read_expect(8'h20 + i);

        // Write 12 more values, causing write pointer wraparound
        for (i = 0; i < 12; i = i + 1)
            write_data(8'h40 + i);

        // Read remaining original 4 values
        for (i = 8; i < 12; i = i + 1)
            read_expect(8'h20 + i);

        // Read newly written 12 values
        for (i = 0; i < 12; i = i + 1)
            read_expect(8'h40 + i);

        if (empty !== 1'b1) begin
            $display("FAIL: Wraparound test");
            $finish;
        end
        $display("PASS: Pointer wraparound");

        $display("--------------------------------");
        $display("ALL FIFO TESTS PASSED");
        $display("--------------------------------");

        $finish;
    end

endmodule
