`timescale 1ns / 1ps
// Output rises on the third consecutive high sample and falls on the first low one.
module Debouncer_tb;
    `include "check.vh"
    reg clk = 0, signal = 0;
    wire clean;
    integer i;
    always #5 clk = ~clk;

    Debouncer UUT(.clk(clk), .signal(signal), .cleanSignal(clean));

    // Present one sample to the next rising edge, then look at the output after it.
    task sample(input value, input want, input [8*56-1:0] name);
        begin
            @(negedge clk) signal = value;
            @(posedge clk) #1 check(name, clean, want);
        end
    endtask

    initial begin
        sample(0, 0, "low input gives low output");
        // Glitches of one and two samples are ignored, however many arrive.
        for (i = 0; i < 5; i = i + 1) begin
            sample(1, 0, "one-sample glitch");
            sample(0, 0, "after one-sample glitch");
            sample(1, 0, "two-sample glitch, first");
            sample(1, 0, "two-sample glitch, second");
            sample(0, 0, "after two-sample glitch");
        end
        sample(1, 0, "press, sample 1");
        sample(1, 0, "press, sample 2");
        sample(1, 1, "press, sample 3");
        for (i = 0; i < 12; i = i + 1) sample(1, 1, "stays high while held");
        sample(0, 0, "falls on the first low sample");
        sample(1, 0, "must count again, sample 1");
        sample(1, 0, "must count again, sample 2");
        sample(1, 1, "must count again, sample 3");
        finish_test;
    end
endmodule
