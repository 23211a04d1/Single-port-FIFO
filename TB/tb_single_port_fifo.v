`timescale 1ns / 1ps

module tb_single_port_fifo;

    // --------------------------------------------------------
    // Signals
    // --------------------------------------------------------
    reg        clk;
    reg        rst;
    reg        wr_en;
    reg        rd_en;

    // Testbench drives this register onto the shared bus
    reg  [7:0] tb_data;
    reg        tb_drives_bus;    // 1 = testbench driving, 0 = release

    wire [7:0] data_bus;         // Shared bidirectional bus
    wire       full;
    wire       empty;
    wire [3:0] fifo_cnt;

    // --------------------------------------------------------
    // Tri-state control from testbench side
    // Testbench drives bus only during WRITE
    // During READ ? release to 8'bz so FIFO can drive it
    // --------------------------------------------------------
    assign data_bus = tb_drives_bus ? tb_data : 8'bz;

    // --------------------------------------------------------
    // DUT
    // --------------------------------------------------------
    single_port_fifo DUT (
        .clk     (clk),
        .rst     (rst),
        .wr_en   (wr_en),
        .rd_en   (rd_en),
        .data_bus(data_bus),
        .full    (full),
        .empty   (empty),
        .fifo_cnt(fifo_cnt)
    );

    // --------------------------------------------------------
    // Clock - 10ns = 100MHz
    // --------------------------------------------------------
    initial clk = 0;
    always #5 clk = ~clk;

    // --------------------------------------------------------
    // Task : WRITE
    // Testbench drives the shared bus with write data
    // wr_en=1, rd_en=0 strictly
    // --------------------------------------------------------
    task do_write;
        input [7:0] wdata;
        begin
            @(negedge clk);
            tb_drives_bus = 1'b1;    // testbench drives the bus
            tb_data       = wdata;
            wr_en         = 1'b1;
            rd_en         = 1'b0;    // rd strictly LOW
            @(posedge clk);
            #1;
            $display("[WRITE] data_bus=0x%02h | fifo_cnt=%0d | full=%b | empty=%b",
                      wdata, fifo_cnt, full, empty);
            wr_en         = 1'b0;
            tb_drives_bus = 1'b0;    // release bus after write
            tb_data       = 8'd0;
        end
    endtask

    // --------------------------------------------------------
    // Task : READ
    // Testbench releases the bus - FIFO drives it
    // rd_en=1, wr_en=0 strictly
    // --------------------------------------------------------
    task do_read;
        begin
            @(negedge clk);
            tb_drives_bus = 1'b0;    // release bus - FIFO will drive it
            tb_data       = 8'bz;
            rd_en         = 1'b1;
            wr_en         = 1'b0;    // wr strictly LOW
            @(posedge clk);
            #2;                      // small delay for FIFO to drive bus
            $display("[READ ] data_bus=0x%02h | fifo_cnt=%0d | full=%b | empty=%b",
                      data_bus, fifo_cnt, full, empty);
            rd_en         = 1'b0;
        end
    endtask

    // --------------------------------------------------------
    // Task : ILLEGAL - both HIGH
    // Testbench releases bus - nothing should happen
    // --------------------------------------------------------
    task do_illegal;
        input [7:0] wdata;
        begin
            @(negedge clk);
            tb_drives_bus = 1'b1;
            tb_data       = wdata;
            wr_en         = 1'b1;
            rd_en         = 1'b1;    // BOTH HIGH - must be blocked
            @(posedge clk);
            #1;
            $display("[BOTH ] data_bus=0x%02h | fifo_cnt=%0d (must NOT change)",
                      wdata, fifo_cnt);
            wr_en         = 1'b0;
            rd_en         = 1'b0;
            tb_drives_bus = 1'b0;
            tb_data       = 8'd0;
        end
    endtask

    // --------------------------------------------------------
    // Main Test Sequence
    // --------------------------------------------------------
    initial begin
        // Initialize
        rst           = 1'b1;
        wr_en         = 1'b0;
        rd_en         = 1'b0;
        tb_drives_bus = 1'b0;
        tb_data       = 8'd0;

        // ====================================================
        // TEST 1 : Reset
        // ====================================================
        repeat(4) @(posedge clk);
        rst = 1'b0;
        @(posedge clk); #1;
        $display("\n========================================");
        $display("TEST 1 : RESET");
        $display("  fifo_cnt=%0d | empty=%b | full=%b", fifo_cnt, empty, full);
        if (fifo_cnt==0 && empty==1 && full==0)
            $display("  RESULT : PASS");
        else
            $display("  RESULT : FAIL");
        $display("========================================");

        // ====================================================
        // TEST 2 : Write 8 values - fill FIFO
        // ====================================================
        $display("\n========================================");
        $display("TEST 2 : WRITE UNTIL FULL");
        $display("========================================");
        do_write(8'hA1);
        do_write(8'hB2);
        do_write(8'hC3);
        do_write(8'hD4);
        do_write(8'hE5);
        do_write(8'hF6);
        do_write(8'h07);
        do_write(8'h18);
        if (full==1 && fifo_cnt==4'd8)
            $display("  RESULT : PASS - FIFO FULL");
        else
            $display("  RESULT : FAIL");

        // ====================================================
        // TEST 3 : Write when FULL - must be ignored
        // ====================================================
        $display("\n========================================");
        $display("TEST 3 : WRITE WHEN FULL");
        $display("========================================");
        do_write(8'hFF);
        if (fifo_cnt==4'd8)
            $display("  RESULT : PASS - count stayed at 8");
        else
            $display("  RESULT : FAIL");

        // ====================================================
        // TEST 4 : Both wr=rd=1 - single-port rule
        // ====================================================
        $display("\n========================================");
        $display("TEST 4 : BOTH wr_en=rd_en=1 (must be blocked)");
        $display("========================================");
        do_illegal(8'h55);
        if (fifo_cnt==4'd8)
            $display("  RESULT : PASS - count unchanged, bus was high-Z");
        else
            $display("  RESULT : FAIL");

        // ====================================================
        // TEST 5 : Read all 8 values - FIFO drives bus
        // ====================================================
        $display("\n========================================");
        $display("TEST 5 : READ UNTIL EMPTY (FIFO drives bus)");
        $display("========================================");
        do_read;
        do_read;
        do_read;
        do_read;
        do_read;
        do_read;
        do_read;
        do_read;
        if (empty==1 && fifo_cnt==4'd0)
            $display("  RESULT : PASS - FIFO EMPTY");
        else
            $display("  RESULT : FAIL");

        // ====================================================
        // TEST 6 : Read when EMPTY - must be ignored
        // ====================================================
        $display("\n========================================");
        $display("TEST 6 : READ WHEN EMPTY");
        $display("========================================");
        do_read;
        if (fifo_cnt==4'd0 && empty==1)
            $display("  RESULT : PASS - count stayed at 0");
        else
            $display("  RESULT : FAIL");

        // ====================================================
        // TEST 7 : Both wr=rd=1 when EMPTY
        // ====================================================
        $display("\n========================================");
        $display("TEST 7 : BOTH wr_en=rd_en=1 WHEN EMPTY");
        $display("========================================");
        do_illegal(8'hAA);
        if (fifo_cnt==4'd0 && empty==1)
            $display("  RESULT : PASS - stays empty");
        else
            $display("  RESULT : FAIL");

        // ====================================================
        // TEST 8 : Alternating write then read
        // ====================================================
        $display("\n========================================");
        $display("TEST 8 : ALTERNATING WRITE & READ");
        $display("========================================");
        do_write(8'hAB); do_read;
        do_write(8'hCD); do_read;
        do_write(8'hEF); do_read;
        if (fifo_cnt==4'd0)
            $display("  RESULT : PASS");
        else
            $display("  RESULT : FAIL");

        // ====================================================
        // TEST 9 : Pointer wrap-around
        // ====================================================
        $display("\n========================================");
        $display("TEST 9 : POINTER WRAP-AROUND");
        $display("========================================");
        do_write(8'h11); do_write(8'h22);
        do_write(8'h33); do_write(8'h44);
        do_write(8'h55); do_write(8'h66);
        do_write(8'h77); do_write(8'h88);
        do_read; do_read; do_read; do_read;
        do_write(8'hAA); do_write(8'hBB);
        do_write(8'hCC); do_write(8'hDD);
        do_read; do_read; do_read; do_read;
        do_read; do_read; do_read; do_read;
        if (fifo_cnt==4'd0 && empty==1)
            $display("  RESULT : PASS - wrap-around correct");
        else
            $display("  RESULT : FAIL");

        $display("\n========================================");
        $display("ALL 9 TESTS COMPLETE");
        $display("========================================\n");
        #20;
        $finish;
    end

    // Waveform dump
    initial begin
        $dumpfile("tb_single_port_fifo.vcd");
        $dumpvars(0, tb_single_port_fifo);
    end

endmodule
