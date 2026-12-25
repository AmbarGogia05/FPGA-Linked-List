// Helpers for self-checking testbenches. `include this inside the test module.
// The Makefile treats a test as passed only if it exits with code 0 and prints PASS,
// so a test that stops early or never reaches finish_test also counts as a failure.
integer checks = 0;
integer errors = 0;

// Compares with !==, so an X or Z in the result is a failure and not a pass.
task check(input [8*56-1:0] name, input [31:0] got, input [31:0] want);
    begin
        checks = checks + 1;
        if (got !== want) begin
            errors = errors + 1;
            if (errors <= 20)
                $display("  FAIL %0s: got %0d (0x%0h), want %0d (0x%0h), t=%0t",
                         name, got, got, want, want, $time);
        end
    end
endtask

task finish_test;
    begin
        if (errors == 0 && checks > 0) begin
            $display("PASS (%0d checks)", checks);
            $finish(0);
        end else begin
            $display("FAILED (%0d of %0d checks)", errors, checks);
            $finish_and_return(1);
        end
    end
endtask
