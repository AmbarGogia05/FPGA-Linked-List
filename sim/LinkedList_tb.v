`timescale 1ns / 1ps
// Directed tests on a four-node list.
module LinkedList_tb;
    `include "check.vh"
    reg clk = 0, reset = 1;
    reg [7:0] data = 0;
    reg insertAtHead = 0, insertAtTail = 0, deleteNode = 0;
    reg resetCurrentPointer = 0, goToNextNode = 0, clearFlags = 0;
    wire [7:0] value;
    wire overflow, underflow, done;
    integer k;
    always #5 clk = ~clk;

    LinkedList #(.LENGTH(4)) UUT(
        .clk(clk), .reset(reset), .data(data),
        .insertAtHead(insertAtHead), .insertAtTail(insertAtTail), .deleteNode(deleteNode),
        .resetCurrentPointer(resetCurrentPointer), .goToNextNode(goToNextNode),
        .resetOverflowUnderflow(clearFlags),
        .currentValue(value), .overflow(overflow), .underflow(underflow), .traversalComplete(done));

    task head(input [7:0] v);
        begin data = v; insertAtHead = 1; @(negedge clk) insertAtHead = 0; end
    endtask
    task tail(input [7:0] v);
        begin data = v; insertAtTail = 1; @(negedge clk) insertAtTail = 0; end
    endtask
    // Waits long enough for the search to cross the whole list.
    task remove(input [7:0] v);
        begin data = v; deleteNode = 1; @(negedge clk) deleteNode = 0; repeat (6) @(negedge clk); end
    endtask
    task clear;
        begin clearFlags = 1; @(negedge clk) clearFlags = 0; end
    endtask
    task restart;
        begin reset = 1; @(negedge clk) reset = 0; end
    endtask

    // Walk the list and compare it with n values packed first-to-last, e.g. 24'h02_01_03.
    task expect_list(input [8*56-1:0] name, input integer n, input [31:0] values);
        begin
            resetCurrentPointer = 1; @(negedge clk) resetCurrentPointer = 0;
            for (k = n - 1; k >= 0; k = k - 1) begin
                @(negedge clk);
                check(name, value, (values >> (8*k)) & 8'hFF);
                check("not finished early", done, 0);
                goToNextNode = 1; @(negedge clk) goToNextNode = 0;
            end
            @(negedge clk);
            check("finished after the last node", done, 1);
        end
    endtask

    initial begin
        repeat (2) @(negedge clk);
        reset = 0;
        expect_list("empty after reset", 0, 0);

        // Insertion
        head(1); expect_list("insert at head of empty list", 1, 32'h01);
        head(2); expect_list("insert at head", 2, 32'h0201);
        tail(3); expect_list("insert at tail", 3, 32'h020103);
        tail(1); expect_list("insert duplicate at tail", 4, 32'h02010301);
        check("no overflow yet", overflow, 0);

        // Overflow
        tail(9); check("overflow from tail insert", overflow, 1);
        expect_list("full list unchanged", 4, 32'h02010301);
        clear;   check("overflow cleared", overflow, 0);
        head(9); check("overflow from head insert", overflow, 1);
        expect_list("full list still unchanged", 4, 32'h02010301);
        clear;

        // Deletion
        remove(7); expect_list("delete a missing value", 4, 32'h02010301);
        check("missing value is not underflow", underflow, 0);
        remove(1); expect_list("delete first match, middle", 3, 32'h020301);
        remove(2); expect_list("delete head", 2, 32'h0301);
        remove(1); expect_list("delete tail", 1, 32'h03);
        tail(4);   expect_list("tail pointer valid after tail delete", 2, 32'h0304);
        remove(3); remove(4); expect_list("delete down to empty", 0, 0);
        check("no underflow yet", underflow, 0);
        tail(5);   expect_list("tail insert into emptied list", 1, 32'h05);
        remove(5); head(6); tail(7);
        expect_list("head insert into emptied list", 2, 32'h0607);
        remove(6); remove(7);

        // Underflow
        remove(1); check("underflow", underflow, 1);
        clear;     check("underflow cleared", underflow, 0);

        // Every freed node can be used again.
        tail(1); tail(2); tail(3); tail(4);
        check("four inserts fit after deletes", overflow, 0);
        expect_list("refilled list", 4, 32'h01020304);
        remove(2); tail(5);
        expect_list("reuses the freed node, not one in use", 4, 32'h01030405);

        // Inserts take one clock each, back to back.
        restart;
        data = 5; insertAtTail = 1;
        repeat (4) @(negedge clk);
        check("four inserts in four clocks", UUT.top, 4);
        check("without overflow", overflow, 0);
        insertAtTail = 0;

        // A delete runs to the end before anything else is accepted.
        restart; tail(1); tail(2); tail(3);
        data = 3; deleteNode = 1; @(negedge clk) deleteNode = 0;
        data = 8; insertAtHead = 1; @(negedge clk) insertAtHead = 0;
        repeat (6) @(negedge clk);
        expect_list("insert during a delete is ignored", 2, 32'h0102);

        restart; expect_list("reset empties the list", 0, 0);
        finish_test;
    end
endmodule
