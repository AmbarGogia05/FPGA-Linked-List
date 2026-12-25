`timescale 1ns / 1ps
// The board design, driven by its switches and read from its seven-segment pins.
// The one-second and five-second counters are moved forward by the test.
module TopLevelController_tb;
    `include "check.vh"
    localparam IDLE = 3'b000, HEAD = 3'b100, TAIL = 3'b101, DELETE = 3'b110, SHOW = 3'b111;
    reg clk = 0, resetSignal = 0;
    reg [7:0] data = 0;
    reg [2:0] operation = IDLE;
    wire [3:0] anodes;
    wire [6:0] cathodes;
    wire dp, overflow, underflow;
    integer i;
    always #5 clk = ~clk;

    TopLevelController UUT(
        .clk(clk), .data(data), .operation(operation), .resetSignal(resetSignal),
        .anodes(anodes), .dp(dp), .cathodes(cathodes), .overflow(overflow), .underflow(underflow));

    // Set the switches, leave them there for a while, then go back to idle.
    task operate(input [2:0] op, input [7:0] v);
        begin
            data = v; operation = op;
            repeat (60) @(negedge clk);
        end
    endtask
    task idle;
        begin operation = IDLE; repeat (4) @(negedge clk); end
    endtask
    task press_reset;
        begin
            resetSignal = 1; repeat (6) @(negedge clk);
            resetSignal = 0; repeat (3) @(negedge clk);
        end
    endtask
    task next_second;
        begin
            UUT.counter = 100000000 - 1;
            repeat (5) @(negedge clk);
        end
    endtask
    // Active-low segments, in the bit order used by constraints/basys3.xdc.
    function [6:0] glyph(input [3:0] d);
        case (d)
            0: glyph = 7'h08; 1: glyph = 7'h3B; 2: glyph = 7'h42; 3: glyph = 7'h22;
            4: glyph = 7'h31; 5: glyph = 7'h24; 6: glyph = 7'h04; 7: glyph = 7'h3A;
            8: glyph = 7'h00; 9: glyph = 7'h20; 10: glyph = 7'h10; 11: glyph = 7'h05;
            12: glyph = 7'h4C; 13: glyph = 7'h03; 14: glyph = 7'h44; 15: glyph = 7'h54;
        endcase
    endfunction
    task expect_shown(input [8*56-1:0] name, input [7:0] v);
        begin
            UUT.display.position = 0; #1;
            check("right digit selected", anodes, 4'b1110);
            check(name, cathodes, glyph(v[3:0]));
            UUT.display.position = 1; #1;
            check("second digit selected", anodes, 4'b1101);
            check(name, cathodes, glyph(v[7:4]));
            @(negedge clk);
        end
    endtask

    initial begin
        repeat (3) @(negedge clk);
        press_reset;
        for (i = 0; i < 4; i = i + 1) begin
            UUT.display.position = i; #1;
            check("one digit on while showing reset", anodes, 4'b1111 ^ (1 << i));
            check("reset message", cathodes, i == 3 ? 7'h77 : i == 2 ? 7'h57 : i == 1 ? 7'h24 : 7'h45);
        end
        @(negedge clk) UUT.display.resetCounter = 500000000 - 1;
        repeat (2) @(negedge clk);
        check("blank when idle", anodes, 4'b1111);

        // Each switch change must act once, however long the switch is held.
        operate(HEAD, 8'h1A); idle;
        check("one insert per switch change", UUT.linkedList.top, 1);
        operate(HEAD, 8'h2B); idle;
        operate(TAIL, 8'h3C); idle;
        check("three nodes", UUT.linkedList.top, 3);

        operate(SHOW, 0);
        expect_shown("first value", 8'h2B);
        next_second; expect_shown("second value", 8'h1A);
        next_second; expect_shown("third value", 8'h3C);
        next_second; check("blank at the end of the list", anodes, 4'b1111);
        idle;

        operate(DELETE, 8'h1A); idle;
        operate(SHOW, 0);
        expect_shown("first value after delete", 8'h2B);
        next_second; expect_shown("second value after delete", 8'h3C);
        idle;

        // Flags last until the switches return to idle.
        press_reset;
        operate(DELETE, 1);
        check("underflow light", underflow, 1);
        idle;
        check("underflow light off", underflow, 0);
        for (i = 0; i < 32; i = i + 1) begin operate(TAIL, i); idle; end
        check("32 nodes fit", overflow, 0);
        operate(TAIL, 99);
        check("overflow light", overflow, 1);
        idle;
        check("overflow light off", overflow, 0);
        finish_test;
    end
endmodule
