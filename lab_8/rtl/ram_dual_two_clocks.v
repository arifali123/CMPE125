// Lab 8 - 256 x 8 dual-port RAM with two independent clocks.
// Each port reads and writes on its own rising clock edge.
// Avoid same-address access while either port writes that location.
module ram_dual_two_clocks (
    input  wire       clk1,
    input  wire       clk2,
    input  wire       we1,
    input  wire       we2,
    input  wire [7:0] a1,
    input  wire [7:0] a2,
    input  wire [7:0] d1,
    input  wire [7:0] d2,
    output reg  [7:0] q1,
    output reg  [7:0] q2
);
    reg [7:0] mem [0:255];

    always @(posedge clk1) begin
        q1 <= mem[a1];
        if (we1)
            mem[a1] <= d1;
    end

    always @(posedge clk2) begin
        q2 <= mem[a2];
        if (we2)
            mem[a2] <= d2;
    end
endmodule
