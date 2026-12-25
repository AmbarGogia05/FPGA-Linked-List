`timescale 1ns / 1ps

module SevenSegmentDisplay(
    input clk,
    input reset,
    
    input enable,    
    input [7:0] data,
    
    output reg [3:0] an,
    output dp,
    
    // 0 -> top, 1 -> top left, 2 -> top right
    // 3 -> middle
    // 4 -> bottom, 5 -> bottom left, 6 -> bottom right
    output reg [6:0] cathodes
    );
    
    task hex_to_cathodes;
        input [3:0] digit;
        output [6:0] out_cathodes;
        
        begin
            case (digit)
                4'h0: out_cathodes = 7'b0001000;
                4'h1: out_cathodes = 7'b0111011;
                4'h2: out_cathodes = 7'b1000010;
                4'h3: out_cathodes = 7'b0100010;
                4'h4: out_cathodes = 7'b0110001;
                4'h5: out_cathodes = 7'b0100100;
                4'h6: out_cathodes = 7'b0000100;
                4'h7: out_cathodes = 7'b0111010;
                4'h8: out_cathodes = 7'b0000000;
                4'h9: out_cathodes = 7'b0100000;
                4'hA: out_cathodes = 7'b0010000;
                4'hB: out_cathodes = 7'b0000101;
                4'hC: out_cathodes = 7'b1001100;
                4'hD: out_cathodes = 7'b0000011;
                4'hE: out_cathodes = 7'b1000100;
                4'hF: out_cathodes = 7'b1010100;
            endcase
        end
    endtask
    
    assign dp = 1;
    reg [1:0] position;
    reg [16:0] counter;
    
    always @(posedge clk or posedge reset) begin
        if (reset) begin
            position <= 2'b0;
            counter <= 17'b0;
        end else begin
            if (counter == 100000 - 1) begin
                position <= position + 1;
                counter <= 0;
            end else begin
                counter <= counter + 1;
            end
        end
    end
    
    reg [6:0] cathodes0;
    reg [6:0] cathodes1;
    reg [6:0] cathodes2;
    reg [6:0] cathodes3;
    
    reg showReset;

    always @(*) begin
        an = 4'b1111;
        cathodes = 7'b1111111;
        
        if (showReset || enable) begin
            case (position)
                2'b00 : begin
                    cathodes = cathodes0;
                    an = 4'b1111;
                    an[0] = 0;
                end
                2'b01 : begin
                    cathodes = cathodes1;
                    an = 4'b1111;
                    an[1] = 0;
                end
                2'b10 : begin
                     cathodes = cathodes2;
                     an = 4'b1111;
                     an[2] = 0;
                end
                2'b11 : begin
                      cathodes = cathodes3;
                      an = 4'b1111;
                      an[3] = 0;
                end
            endcase
        end    
    end
    
    reg [28:0] resetCounter;
    
    always @(posedge reset or posedge clk) begin
        if (reset) begin
            showReset <= 1;
            resetCounter <= 0;
        end else if (showReset) begin
            if (resetCounter == 500000000 - 1) begin
                showReset <= 0;
                resetCounter <= 0;
            end else begin
                resetCounter <= resetCounter + 1;
            end
        end
    end
    
    always @(*) begin
        if (showReset) begin
            cathodes3 = 7'b1110111;
            cathodes2 = 7'b1010111;
            cathodes1 = 7'b0100100;
            cathodes0 = 7'b1000101;
        end
        else begin
            hex_to_cathodes(data[7:4], cathodes1);
            hex_to_cathodes(data[3:0], cathodes0);
            cathodes2 = 7'b1111111;
            cathodes3 = 7'b1111111;
        end       
    end    
endmodule
