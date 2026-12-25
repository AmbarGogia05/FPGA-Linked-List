`timescale 1ns / 1ps

module Debouncer(
    input clk,
    input signal,
    output reg cleanSignal
    );
    
    reg [1:0] counter;
        
    always @(posedge clk) begin
        if (!signal) begin
            cleanSignal <= 0;
            counter <= 0;
        end else begin
            if (counter >= 2) begin
                cleanSignal <= 1;
                counter <= 0;
            end else begin
                counter <= counter + 1;
            end
        end
    end
    
endmodule
