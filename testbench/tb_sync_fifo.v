`timescale 1ns/1ps
module tb_sync_fifo;
    localparam DATA_W = 8, ADDR_W = 4, DEPTH = 1 << ADDR_W;

    reg clk = 0, rst_n = 0, wr_en = 0, rd_en = 0;
    reg  [DATA_W-1:0] wr_data = 0;
    wire [DATA_W-1:0] rd_data;
    wire full, empty;

    sync_fifo #(.DATA_W(DATA_W), .ADDR_W(ADDR_W)) dut (.*);

    always #5 clk = ~clk;

    // Reference model: a circular array
    reg [DATA_W-1:0] model [0:DEPTH-1];
    reg [DATA_W-1:0] expected = 0;
    integer head = 0, tail = 0, count = 0;
    integer errors = 0, reads = 0, writes = 0, seen_full = 0, seen_empty_rd = 0, seen_both = 0;
    integer i;
    reg acc_wr, acc_rd;

    task step(input w, input r);
        begin
            @(negedge clk);
            wr_en = w; rd_en = r; wr_data = $random;
            acc_wr = w && (count < DEPTH);
            acc_rd = r && (count > 0);
            if (w && count == DEPTH) seen_full = seen_full + 1;
            if (r && count == 0)     seen_empty_rd = seen_empty_rd + 1;
            if (acc_wr && acc_rd)    seen_both = seen_both + 1;
            if (acc_rd) begin
                expected = model[head];
                head = (head + 1) % DEPTH;
                reads = reads + 1;
            end
            if (acc_wr) begin
                model[tail] = wr_data;
                tail = (tail + 1) % DEPTH;
                writes = writes + 1;
            end
            count = count + acc_wr - acc_rd;
            @(posedge clk); #1;
            if (rd_data !== expected || full !== (count == DEPTH) || empty !== (count == 0)) begin
                errors = errors + 1;
                $display("FAIL t=%0t data=%h exp=%h full=%b empty=%b count=%0d",
                         $time, rd_data, expected, full, empty, count);
            end
        end
    endtask

    initial begin
        $dumpfile("dump.vcd");
        $dumpvars(0, tb_sync_fifo);
        repeat (2) @(negedge clk);
        rst_n = 1;
        for (i = 0; i < DEPTH + 3; i = i + 1) step(1, 0);   // overflow attempt
        step(1, 1);                                          // both while full
        for (i = 0; i < DEPTH + 3; i = i + 1) step(0, 1);   // underflow attempt
        step(1, 1);                                          // both while empty
        for (i = 0; i < 2000; i = i + 1) step($random, $random);
        for (i = 0; i < 1000; i = i + 1) step(($random & 3) != 0, ($random & 3) == 0);
        for (i = 0; i < 1000; i = i + 1) step(($random & 3) == 0, ($random & 3) != 0);
        $display("writes=%0d reads=%0d write_when_full=%0d read_when_empty=%0d simultaneous=%0d",
                 writes, reads, seen_full, seen_empty_rd, seen_both);
        $display("%s errors=%0d", errors ? "TEST FAILED" : "TEST PASSED", errors);
        $finish;
    end
endmodule
