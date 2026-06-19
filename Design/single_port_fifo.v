module single_port_fifo (
    input        clk,        // 100MHz system clock on Basys 3
    input        rst,        // Synchronous active-high reset
    input        wr_en,      // Write enable
    input        rd_en,      // Read enable
    inout  [7:0] data_bus,   // ONE shared bidirectional data bus
    output       full,       // FIFO full flag
    output       empty,      // FIFO empty flag
    output [3:0] fifo_cnt    // Current number of entries
);

    reg [7:0] mem [0:7];
    reg [2:0] wr_ptr;
    reg [2:0] rd_ptr;
    reg [3:0] count;
    reg [7:0] data_out_reg;
    reg fifo_drives_bus;

    assign full     = (count == 4'd8);
    assign empty    = (count == 4'd0);
    assign fifo_cnt =  count;

    assign data_bus = fifo_drives_bus ? data_out_reg : 8'bz;

    wire valid_op = wr_en ^ rd_en;
    wire do_write = valid_op & wr_en & ~full;
    wire do_read  = valid_op & rd_en & ~empty;

    always @(posedge clk) begin
        if (rst) begin
            wr_ptr          <= 3'd0;
            rd_ptr          <= 3'd0;
            count           <= 4'd0;
            data_out_reg    <= 8'd0;
            fifo_drives_bus <= 1'b0;
        end else begin
            if (do_write) begin
                mem[wr_ptr]     <= data_bus;
                wr_ptr          <= (wr_ptr == 3'd7) ? 3'd0 : wr_ptr + 1'd1;
                fifo_drives_bus <= 1'b0;
            end else if (do_read) begin
                data_out_reg    <= mem[rd_ptr];
                rd_ptr          <= (rd_ptr == 3'd7) ? 3'd0 : rd_ptr + 1'd1;
                fifo_drives_bus <= 1'b1;
            end else begin
                fifo_drives_bus <= 1'b0;
            end

            case ({do_write, do_read})
                2'b10   : count <= count + 4'd1;
                2'b01   : count <= count - 4'd1;
                default : count <= count;
            endcase
        end
    end
endmodule
