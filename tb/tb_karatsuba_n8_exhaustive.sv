`timescale 1ns/1ps

module tb_karatsuba_n8_exhaustive;
    logic [7:0] A;
    logic [7:0] B;
    logic [15:0] P;

    logic [15:0] expected;
    integer unsigned tests = 0;
    integer unsigned passed = 0;
    integer unsigned mismatches = 0;
    integer unsigned failure_examples = 0;
    integer unsigned i;
    integer unsigned j;

    localparam integer MAX_FAILURE_EXAMPLES = 10;

    karatsuba_multiplier #(.N(8)) dut (
        .A(A),
        .B(B),
        .P(P)
    );

    // Independent behavioral reference: unsigned SystemVerilog multiply.
    always_comb expected = A * B;

    task automatic check_result;
        begin
            tests++;
            if (P !== expected) begin
                mismatches++;
                if (failure_examples < MAX_FAILURE_EXAMPLES) begin
                    $display("MISMATCH[%0d]: A=0x%02h B=0x%02h expected=0x%04h actual=0x%04h",
                             failure_examples + 1, A, B, expected, P);
                    failure_examples++;
                end
            end else begin
                passed++;
            end
        end
    endtask

    initial begin
        A = '0;
        B = '0;
        #1ns;

        for (i = 0; i < 256; i++) begin
            for (j = 0; j < 256; j++) begin
                A = i[7:0];
                B = j[7:0];
                #1ns;
                check_result();
            end
        end

        $display("TOTAL TESTS: %0d", tests);
        $display("PASSED TESTS: %0d", passed);
        $display("FAILED TESTS: %0d", mismatches);

        if ((tests == 65536) && (mismatches == 0)) begin
            $display("STATUS: PASS");
            $finish;
        end else begin
            $display("STATUS: FAIL");
            $fatal(1, "Expected 65536 tests with zero mismatches");
        end
    end
endmodule
