`timescale 1ns / 1ps
// 4000 random operations on an eight-node list, compared with a plain array after each one.
module LinkedList_random_tb;
    `include "check.vh"
    localparam N = 8;
    reg clk = 0, reset = 1;
    reg [7:0] data = 0;
    reg insertAtHead = 0, insertAtTail = 0, deleteNode = 0;
    reg resetCurrentPointer = 0, goToNextNode = 0, clearFlags = 0;
    wire [7:0] value;
    wire overflow, underflow, done;

    reg [7:0] model [0:N];
    integer size = 0, step, op, i, at, seed = 215;
    integer fulls = 0, empties = 0, misses = 0, removed = 0;
    reg want_over, want_under;
    always #5 clk = ~clk;

    LinkedList #(.LENGTH(N)) UUT(
        .clk(clk), .reset(reset), .data(data),
        .insertAtHead(insertAtHead), .insertAtTail(insertAtTail), .deleteNode(deleteNode),
        .resetCurrentPointer(resetCurrentPointer), .goToNextNode(goToNextNode),
        .resetOverflowUnderflow(clearFlags),
        .currentValue(value), .overflow(overflow), .underflow(underflow), .traversalComplete(done));

    initial begin
        repeat (2) @(negedge clk);
        reset = 0;
        for (step = 0; step < 4000; step = step + 1) begin
            clearFlags = 1; @(negedge clk) clearFlags = 0;
            // Alternate between mostly filling and mostly emptying.
            op = $urandom(seed) % 8;
            if ((step / 40) % 2) op = (op < 6) ? 2 : op - 6;
            else                 op = (op < 6) ? op % 2 : 2;
            data = $urandom(seed) % 5;
            want_over = 0; want_under = 0;
            case (op)
                0: begin
                    insertAtHead = 1;
                    if (size == N) want_over = 1;
                    else begin
                        for (i = size; i > 0; i = i - 1) model[i] = model[i-1];
                        model[0] = data; size = size + 1;
                    end
                end
                1: begin
                    insertAtTail = 1;
                    if (size == N) want_over = 1;
                    else begin model[size] = data; size = size + 1; end
                end
                2: begin
                    deleteNode = 1;
                    at = -1;
                    for (i = size - 1; i >= 0; i = i - 1) if (model[i] == data) at = i;
                    if (size == 0) want_under = 1;
                    else if (at < 0) misses = misses + 1;
                    else begin
                        for (i = at; i < size - 1; i = i + 1) model[i] = model[i+1];
                        size = size - 1; removed = removed + 1;
                    end
                end
            endcase
            fulls = fulls + want_over; empties = empties + want_under;
            @(negedge clk);
            insertAtHead = 0; insertAtTail = 0; deleteNode = 0;
            repeat (N + 2) @(negedge clk);
            check("overflow", overflow, want_over);
            check("underflow", underflow, want_under);
            check("nodes in use", UUT.top, size);

            resetCurrentPointer = 1; @(negedge clk) resetCurrentPointer = 0;
            for (i = 0; i < size; i = i + 1) begin
                @(negedge clk);
                check("list value", value, model[i]);
                check("traversal running", done, 0);
                goToNextNode = 1; @(negedge clk) goToNextNode = 0;
            end
            @(negedge clk);
            check("traversal finished", done, 1);
        end
        check("overflow was exercised", fulls > 20, 1);
        check("underflow was exercised", empties > 20, 1);
        check("missing values were exercised", misses > 20, 1);
        check("deletes were exercised", removed > 200, 1);
        finish_test;
    end
endmodule
