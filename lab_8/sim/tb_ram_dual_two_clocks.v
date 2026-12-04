`timescale 1ns/1ps
// Shared simulation top. Enable one testbench file at a time.
module lab8_tb;
    reg clk1 = 0, clk2 = 0, we1 = 0, we2 = 0;
    reg [7:0] a1 = 0, a2 = 0, d1 = 0, d2 = 0;
    wire [7:0] q1, q2;
    integer address_index;

    always #5 clk1 = ~clk1; // 10 ns period
    always #7 clk2 = ~clk2; // 14 ns period

    ram_dual_two_clocks dut (
        .clk1(clk1), .clk2(clk2), .we1(we1), .we2(we2),
        .a1(a1), .a2(a2), .d1(d1), .d2(d2), .q1(q1), .q2(q2)
    );

    task check_a;
        input [7:0] expected;
        begin
            #1;
            if (q1 !== expected)
                $fatal(1, "Port A got %h expected %h.", q1, expected);
        end
    endtask

    task check_b;
        input [7:0] expected;
        begin
            #1;
            if (q2 !== expected)
                $fatal(1, "Port B got %h expected %h.", q2, expected);
        end
    endtask

    initial begin
        // Fill all locations through A. Keep B on a different address.
        for (address_index = 0; address_index < 256; address_index = address_index + 1) begin
            @(negedge clk1);
            a1 = address_index[7:0];
            a2 = ~address_index[7:0];
            d1 = address_index[7:0] ^ 8'hA5;
            we1 = 1;
            @(posedge clk1); #1; we1 = 0;
        end

        // B reads every byte written by A, including addresses 128 through 255.
        for (address_index = 0; address_index < 256; address_index = address_index + 1) begin
            @(negedge clk2); a2 = address_index[7:0];
            @(posedge clk2); check_b(address_index[7:0] ^ 8'hA5);
        end

        // B overwrites each byte. Its write edge reads the previous value.
        for (address_index = 0; address_index < 256; address_index = address_index + 1) begin
            @(negedge clk2);
            a2 = address_index[7:0];
            a1 = ~address_index[7:0];
            d2 = address_index[7:0] ^ 8'h5A;
            we2 = 1;
            @(posedge clk2); check_b(address_index[7:0] ^ 8'hA5);
            we2 = 0;
        end

        // A reads every byte written by B.
        for (address_index = 0; address_index < 256; address_index = address_index + 1) begin
            @(negedge clk1); a1 = address_index[7:0];
            @(posedge clk1); check_a(address_index[7:0] ^ 8'h5A);
        end

        // Outputs hold until their own port's rising edge.
        @(negedge clk1); a1 = 0;
        check_a(8'hA5); // Previous address 255.
        @(posedge clk1); check_a(8'h5A);

        @(negedge clk2); a2 = 0;
        check_b(8'hA5); // Previous address 255.
        @(posedge clk2); check_b(8'h5A);

        // Disabled writes preserve the byte at address 0.
        @(negedge clk1); d1 = 8'hFF; we1 = 0;
        @(posedge clk1); check_a(8'h5A);
        @(negedge clk2); d2 = 8'hFF; we2 = 0;
        @(posedge clk2); check_b(8'h5A);

        $display("ALL TWO-CLOCK DUAL-PORT TESTS PASSED");
        $finish;
    end
endmodule
