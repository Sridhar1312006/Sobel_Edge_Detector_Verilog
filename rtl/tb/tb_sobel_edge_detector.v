`timescale 1ns / 1ps

module tb_sobel_edge_detector;

    parameter W      = 8;
    parameter H      = 8;
    parameter THRESH = 30;

    reg  clk;
    reg  rst;
    reg  start;
    wire done;

    integer r, c;

    sobel_edge_detector #(
        .IMAGE_WIDTH(W),
        .IMAGE_HEIGHT(H),
        .THRESHOLD(THRESH)
    ) dut (
        .clk(clk),
        .rst(rst),
        .start(start),
        .done(done)
    );

    // 100 MHz Clock (10ns period)
    always #5 clk = ~clk;

    initial begin
        r     = 0;
        c     = 0;
        clk   = 0;
        rst   = 1;
        start = 0;

        #20;
        rst = 0;

        #10;
        start = 1;
        #10;
        start = 0;

        wait(done == 1'b1);
        #10;

        $display("Edge Output (8x8):");
        for (r = 0; r < H; r = r + 1) begin
            for (c = 0; c < W; c = c + 1) begin
                $write("%0d ", dut.edge_mem[r*W + c]);
            end
            $write("\n");
        end

        $finish;
    end

endmodule
