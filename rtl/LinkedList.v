`timescale 1ns / 1ps

module LinkedList #(parameter LENGTH = 32) (
    input clk,
    input reset,
    input [7:0] data,
    input insertAtHead,
    input insertAtTail,
    input deleteNode,
    input resetCurrentPointer,
    input goToNextNode,
    input resetOverflowUnderflow,
    
    output reg [7:0] currentValue,
    output reg overflow,
    output reg underflow,
    output reg traversalComplete
    );
    
    reg [7:0] linkedList [LENGTH-1:0];
    reg [$clog2(LENGTH):0] nextPointers [LENGTH-1:0];
    
    reg [$clog2(LENGTH):0] freeNodeLocations [LENGTH-1:0];
    reg [$clog2(LENGTH):0] top;
    
    reg [$clog2(LENGTH):0] head;
    reg [$clog2(LENGTH):0] tail;
    reg [$clog2(LENGTH):0] currentInTraversal; //maintaining an independent current pointer for the traversal
    
    reg [$clog2(LENGTH):0] curr;
    reg [$clog2(LENGTH):0] prev;
    reg deleteNodeBegin;
    reg [7:0] valueToDelete;
    
    always @(posedge clk) begin
        if (reset) begin
            currentValue <= 8'b0;
        end else begin
            if (currentInTraversal == LENGTH) begin
                currentValue <= 8'b0;
            end else begin
                currentValue <= linkedList[currentInTraversal];
            end
        end
    end
    
    integer i;
    always @(posedge clk) begin
        if (reset) begin
            head <= LENGTH;
            tail <= LENGTH;
            for (i = 0; i < LENGTH; i = i + 1) begin
                nextPointers[i] <= LENGTH;
                freeNodeLocations[i] <= i;
            end
            top <= 0;
            overflow <= 0;
            underflow <= 0;
            deleteNodeBegin <= 0;
            curr <= LENGTH;
            prev <= LENGTH;
            valueToDelete <= 0;
        end
        else begin
            if (resetOverflowUnderflow) begin
                overflow <= 0;
                underflow <= 0;
            end
            
            if (deleteNodeBegin) begin
                if (curr == LENGTH) begin
                    deleteNodeBegin <= 0;
                end else begin
                    if (valueToDelete == linkedList[curr]) begin
                        freeNodeLocations[top - 1] <= curr;
                        top <= top - 1;
                        deleteNodeBegin <= 0; 
                        curr <= LENGTH;
                        prev <= LENGTH;
                        
                        if (head == curr) begin
                            head <= nextPointers[head];
                        end else begin
                            nextPointers[prev] <= nextPointers[curr];
                        end
                        
                        nextPointers[curr] <= LENGTH; //similar to setting to nullptr
                        if (tail == curr) begin
                            tail <= prev;
                        end
                    end else begin
                        prev <= curr;
                        curr <= nextPointers[curr];
                    end
                end
            end
            else if (insertAtHead) begin
                if (top == LENGTH) begin
                    overflow <= 1;
                end else begin
                    linkedList[freeNodeLocations[top]] <= data;
                    nextPointers[freeNodeLocations[top]] <= head;
                    head <= freeNodeLocations[top];
                    top <= top + 1;
                    
                    if (tail == LENGTH) begin
                        tail <= freeNodeLocations[top];
                    end
                end
            end
            
            else if (insertAtTail) begin
                if (top == LENGTH) begin
                    overflow <= 1;
                end else begin
                    linkedList[freeNodeLocations[top]] <= data;
                    tail <= freeNodeLocations[top];
                    nextPointers[freeNodeLocations[top]] <= LENGTH; //set the next pointer for the last node to nullptr
                    top <= top + 1;
                    if (head == LENGTH) begin
                        head <= freeNodeLocations[top];
                    end else begin
                        nextPointers[tail] <= freeNodeLocations[top];
                    end
                end
            end
            
            else if (deleteNode) begin
                if (top == 0) begin
                    underflow <= 1;
                end else begin
                    deleteNodeBegin <= 1;
                    valueToDelete <= data;
                    curr <= head;
                    prev <= LENGTH;
                end
            end
        end
    end
    
    always @(posedge clk) begin
        if (reset) begin
            currentInTraversal <= LENGTH;
            traversalComplete <= 1;
        end
        else begin
            if (resetCurrentPointer) begin
                currentInTraversal <= head;
                traversalComplete <= 0;
            end 
            else if (currentInTraversal == LENGTH) begin
                traversalComplete <= 1;
            end
            else if (goToNextNode && !traversalComplete) begin
                currentInTraversal <= nextPointers[currentInTraversal];
            end
        end
    end
endmodule
