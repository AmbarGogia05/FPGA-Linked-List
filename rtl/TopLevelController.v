`timescale 1ns / 1ps

module TopLevelController(
    input clk,
    input [7:0] data,
    input [2:0] operation,
    input resetSignal,
    
    output [3:0] anodes,
    output dp,
    output [6:0] cathodes,
    
    output overflow,
    output underflow
    );
    
    // reset is the clean signal obtained on debouncing resetSignal
    wire reset;
    Debouncer debouncer(
        .clk (clk),
        .signal (resetSignal),
        .cleanSignal (reset)
    );
    
    reg [2:0] operationDel;
    always @(posedge clk) begin
        if (reset) operationDel <= 3'b0;
        else operationDel <= operation;
    end
    
    wire operationChange;
    assign operationChange = |(operation ^ operationDel);
    
    wire insertAtHeadRisingEdge;
    wire insertAtTailRisingEdge;
    wire deleteNodeRisingEdge;
    assign insertAtHeadRisingEdge = operationChange & operation[2] & ~operation[1] & ~operation[0];
    assign insertAtTailRisingEdge = operationChange & operation[2] & ~operation[1] & operation[0];
    assign deleteNodeRisingEdge = operationChange & operation[2] & operation[1] & ~operation[0];
    
    wire traversal;
    wire traversalRisingEdge;
    assign traversal = operation[2] & operation[1] & operation[0];
    assign traversalRisingEdge = operationChange & traversal;

    reg resetCurrentPointer;
    reg goToNextNode;
    reg [26:0] counter;
    
    always @(posedge clk) begin
        if (reset) begin
            resetCurrentPointer <= 0;
            goToNextNode <= 0;
            counter <= 0;
        end else begin
            if (traversalRisingEdge) begin
                resetCurrentPointer <= 1;
                counter <= 0;
            end else begin
                resetCurrentPointer <= 0;
                if (counter == 100000000 - 1) begin
                    counter <= 0;
                    goToNextNode <= 1;
                end else begin
                    counter <= counter + 1;
                    goToNextNode <= 0;
                end
            end
        end
    end
    
    wire [7:0] currentValue;
    LinkedList linkedList(
        .clk (clk),
        .reset (reset),
        .data (data),
        .insertAtHead (insertAtHeadRisingEdge),
        .insertAtTail (insertAtTailRisingEdge),
        .deleteNode (deleteNodeRisingEdge),
        .resetCurrentPointer (resetCurrentPointer),
        .goToNextNode (goToNextNode),
        .resetOverflowUnderflow (~operation[2]),
        
        .currentValue (currentValue),
        .overflow (overflow),
        .underflow (underflow),
        .traversalComplete (traversalComplete)
    );
    
    wire displayEnable;
    assign displayEnable = !traversalComplete & traversal;
    
    SevenSegmentDisplay display(
        .clk (clk),
        .reset (reset),
        .enable (displayEnable),    
        .data (currentValue),
    
        .an (anodes),
        .dp (dp),
        .cathodes (cathodes)
    );
endmodule
