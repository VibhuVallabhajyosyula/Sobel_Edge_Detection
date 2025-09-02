module rgb_to_gray (
    input  wire        clk,
    input  wire [3:0]  r,
    input  wire [3:0]  g,
    input  wire [3:0]  b,
    output reg  [7:0]  gray
);

    // Internal wires for scaled RGB
    wire [7:0] r_scaled = r << 4;
    wire [7:0] g_scaled = g << 4;
    wire [7:0] b_scaled = b << 4;

    // Combinational weighted gray calculation
    wire [7:0] gray_comb;
    assign gray_comb = (r_scaled >> 2) + (r_scaled >> 5) +   // ~0.3R
                       (g_scaled >> 1) + (g_scaled >> 4) +   // ~0.59G
                       (b_scaled >> 3);                      // ~0.11B

    // Register output on clk
    always @(posedge clk) begin
        gray <= gray_comb;
    end

endmodule
