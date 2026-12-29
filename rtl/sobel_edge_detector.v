`timescale 1ns / 1ps

module sobel_edge_detector #(
    parameter IMAGE_WIDTH  = 8,
    parameter IMAGE_HEIGHT = 8,
    parameter THRESHOLD    = 30
)(
    input  wire clk,
    input  wire rst,
    input  wire start,
    output reg  done
);

    localparam TOTAL_PIXELS = IMAGE_WIDTH * IMAGE_HEIGHT;

    // Memories
    reg [23:0] input_mem [0:TOTAL_PIXELS-1];
    reg [7:0]  gray_mem  [0:TOTAL_PIXELS-1];
    reg        edge_mem  [0:TOTAL_PIXELS-1];

    // FSM States
    localparam [2:0]
        S_IDLE  = 3'b000,
        S_LOAD  = 3'b001,
        S_GRAY  = 3'b010,
        S_SOBEL = 3'b011,
        S_DUMP  = 3'b100,
        S_DONE  = 3'b101;

    reg [2:0] state;

    // Counters
    reg [15:0] pix_count;
    reg [15:0] row_count;
    reg [15:0] col_count;

    // 3x3 Window Pixels
    reg signed [10:0] p00, p01, p02;
    reg signed [10:0] p10,      p12;
    reg signed [10:0] p20, p21, p22;

    // Gradients
    reg signed [10:0] gx, gy;
    reg [10:0] abs_gx, abs_gy;
    reg [11:0] magnitude;

    // Load 3x3 window with zero padding
    task automatic load_window(
        input [15:0] c_row,
        input [15:0] c_col
    );
        begin
            p00 = (c_row > 0 && c_col > 0) ?
                  {3'b000, gray_mem[(c_row-1)*IMAGE_WIDTH+(c_col-1)]} : 11'sd0;

            p01 = (c_row > 0) ?
                  {3'b000, gray_mem[(c_row-1)*IMAGE_WIDTH+c_col]} : 11'sd0;

            p02 = (c_row > 0 && c_col < IMAGE_WIDTH-1) ?
                  {3'b000, gray_mem[(c_row-1)*IMAGE_WIDTH+(c_col+1)]} : 11'sd0;

            p10 = (c_col > 0) ?
                  {3'b000, gray_mem[c_row*IMAGE_WIDTH+(c_col-1)]} : 11'sd0;

            p12 = (c_col < IMAGE_WIDTH-1) ?
                  {3'b000, gray_mem[c_row*IMAGE_WIDTH+(c_col+1)]} : 11'sd0;

            p20 = (c_row < IMAGE_HEIGHT-1 && c_col > 0) ?
                  {3'b000, gray_mem[(c_row+1)*IMAGE_WIDTH+(c_col-1)]} : 11'sd0;

            p21 = (c_row < IMAGE_HEIGHT-1) ?
                  {3'b000, gray_mem[(c_row+1)*IMAGE_WIDTH+c_col]} : 11'sd0;

            p22 = (c_row < IMAGE_HEIGHT-1 && c_col < IMAGE_WIDTH-1) ?
                  {3'b000, gray_mem[(c_row+1)*IMAGE_WIDTH+(c_col+1)]} : 11'sd0;
        end
    endtask

    // Sequential Processing
    always @(posedge clk or posedge rst) begin
        if (rst) begin
            state     <= S_IDLE;
            pix_count <= 16'd0;
            row_count <= 16'd0;
            col_count <= 16'd0;
            done      <= 1'b0;
        end
        else begin
            case (state)
                S_IDLE: begin
                    done <= 1'b0;
                    if (start)
                        state <= S_LOAD;
                end

                S_LOAD: begin
                    $readmemh("image_rgb.hex", input_mem);
                    pix_count <= 16'd0;
                    state <= S_GRAY;
                end

                S_GRAY: begin
                    gray_mem[pix_count] <=
                        (
                            input_mem[pix_count][23:16] * 18'd306 +
                            input_mem[pix_count][15:8]  * 18'd601 +
                            input_mem[pix_count][7:0]   * 18'd117
                        ) >> 10;

                    if (pix_count == TOTAL_PIXELS-1) begin
                        pix_count <= 16'd0;
                        row_count <= 16'd0;
                        col_count <= 16'd0;
                        state <= S_SOBEL;
                    end
                    else begin
                        pix_count <= pix_count + 1'b1;
                    end
                end

                S_SOBEL: begin
                    load_window(row_count, col_count);

                    gx = (p02 + (p12 <<< 1) + p22) - (p00 + (p10 <<< 1) + p20);
                    gy = (p20 + (p21 <<< 1) + p22) - (p00 + (p01 <<< 1) + p02);

                    abs_gx = gx[10] ? -gx : gx;
                    abs_gy = gy[10] ? -gy : gy;

                    magnitude = abs_gx + abs_gy;

                    edge_mem[row_count*IMAGE_WIDTH+col_count]
                        <= (magnitude > THRESHOLD) ? 1'b1 : 1'b0;

                    if (col_count == IMAGE_WIDTH-1) begin
                        col_count <= 16'd0;
                        if (row_count == IMAGE_HEIGHT-1)
                            state <= S_DUMP;
                        else
                            row_count <= row_count + 1'b1;
                    end
                    else begin
                        col_count <= col_count + 1'b1;
                    end
                end

                S_DUMP: begin
                    $writememb("output_edge.txt", edge_mem);
                    state <= S_DONE;
                end

                S_DONE: begin
                    done <= 1'b1;
                    state <= S_IDLE;
                end

                default:
                    state <= S_IDLE;
            endcase
        end
    end

endmodule
