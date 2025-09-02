module sobel_filter (
    input wire clk,
    input wire rst,
    input wire [7:0] pixel_in,         // Current grayscale pixel
    output reg [7:0] pixel_out,        // Edge-detected pixel output
    output reg pixel_out_valid         // High when pixel_out is valid
);

    // Parameters
    parameter IMG_WIDTH = 640;

    // Line buffers (each stores one row of pixels)
    reg [7:0] line1[0:IMG_WIDTH-1];
    reg [7:0] line2[0:IMG_WIDTH-1];

    // Shift registers for 3 pixels in each row
    reg [7:0] shift2[2:0];  // Top row
    reg [7:0] shift1[2:0];  // Middle row
    reg [7:0] shift0[2:0];  // Bottom row (current)

    integer i;
    reg [9:0] col_count = 0;
    reg [9:0] row_count = 0;

    // Derived valid signal
    wire pixel_valid = 1'b1;

    // Write pointer for line buffers
    always @(posedge clk) begin
        if (rst) begin
            col_count <= 0;
            row_count <= 0;
        end else if (pixel_valid) begin
            // Shift bottom row pixels
            shift0[2] <= shift0[1];
            shift0[1] <= shift0[0];
            shift0[0] <= pixel_in;

            // Load from line1/line2 into upper rows
            shift1[2] <= shift1[1];
            shift1[1] <= shift1[0];
            shift1[0] <= line1[col_count];

            shift2[2] <= shift2[1];
            shift2[1] <= shift2[0];
            shift2[0] <= line2[col_count];

            // Update line buffers
            line2[col_count] <= line1[col_count];
            line1[col_count] <= pixel_in;

            // Column increment
            if (col_count == IMG_WIDTH - 1) begin
                col_count <= 0;
                row_count <= row_count + 1;
            end else begin
                col_count <= col_count + 1;
            end
        end
    end

    // Sobel Convolution
    wire [11:0] gx, gy;
    wire [11:0] abs_gx = (gx < 0) ? -gx : gx;
    wire [11:0] abs_gy = (gy < 0) ? -gy : gy;
    wire [11:0] magnitude = abs_gx + abs_gy;

    assign gx = -shift2[2] - 2*shift1[2] - shift0[2]
                + shift2[0] + 2*shift1[0] + shift0[0];

    assign gy = -shift2[0] - 2*shift2[1] - shift2[2]
                + shift0[0] + 2*shift0[1] + shift0[2];

    // Output logic
    always @(posedge clk) begin
        if (rst) begin
            pixel_out <= 0;
            pixel_out_valid <= 0;
        end else if (row_count >= 2 && col_count >= 2) begin
            pixel_out <= (magnitude > 255) ? 8'd255 : magnitude[7:0];
            pixel_out_valid <= 1;
        end else begin
            pixel_out_valid <= 0;
        end
    end

endmodule
