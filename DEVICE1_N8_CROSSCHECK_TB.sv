`timescale 1ns/1ps

module DEVICE1_N8_CROSSCHECK_TB;
    logic [7:0] A;
    logic [7:0] B;
    logic [15:0] P_conventional;
    logic [15:0] P_karatsuba;
    logic [15:0] expected;

    integer unsigned tests = 0;
    integer unsigned conventional_mismatches = 0;
    integer unsigned karatsuba_mismatches = 0;
    integer unsigned dut_mismatches = 0;
    integer unsigned failure_examples = 0;
    integer unsigned i;
    integer unsigned j;

    localparam integer MAX_FAILURE_EXAMPLES = 12;

    conventional_multiplier #(.N(8)) conventional_dut (
        .A(A),
        .B(B),
        .P(P_conventional)
    );

    karatsuba_multiplier #(.N(8)) karatsuba_dut (
        .A(A),
        .B(B),
        .P(P_karatsuba)
    );

    // Independent unsigned 8x8 reference using 16-bit shift-and-add only.
    function automatic logic [15:0] shift_add_multiply(
        input logic [7:0] lhs,
        input logic [7:0] rhs
    );
        logic [15:0] accumulator;
        logic [15:0] lhs_extended;
        integer bit_index;
        begin
            accumulator = 16'h0000;
            lhs_extended = {8'h00, lhs};
            for (bit_index = 0; bit_index < 8; bit_index++) begin
                if (rhs[bit_index] === 1'b1)
                    accumulator = accumulator + (lhs_extended << bit_index);
            end
            shift_add_multiply = accumulator;
        end
    endfunction

    task automatic check_results;
        logic conventional_bad;
        logic karatsuba_bad;
        logic dut_pair_bad;
        begin
            tests++;
            conventional_bad = (P_conventional !== expected);
            karatsuba_bad = (P_karatsuba !== expected);
            dut_pair_bad = (P_conventional !== P_karatsuba);

            if (conventional_bad)
                conventional_mismatches++;
            if (karatsuba_bad)
                karatsuba_mismatches++;
            if (dut_pair_bad)
                dut_mismatches++;

            if ((conventional_bad || karatsuba_bad || dut_pair_bad) &&
                (failure_examples < MAX_FAILURE_EXAMPLES)) begin
                $display("MISMATCH[%0d]: A=0x%02h B=0x%02h REF=0x%04h CONV=0x%04h KARA=0x%04h",
                         failure_examples + 1, A, B, expected,
                         P_conventional, P_karatsuba);
                failure_examples++;
            end
        end
    endtask

    initial begin
        A = 8'h00;
        B = 8'h00;
        expected = 16'h0000;
        #1ns;

        for (i = 0; i < 256; i++) begin
            for (j = 0; j < 256; j++) begin
                A = i[7:0];
                B = j[7:0];
                expected = shift_add_multiply(A, B);
                #1ns;
                check_results();
            end
        end

        $display("TOTAL TEST VECTORS: %0d", tests);
        $display("CONVENTIONAL MISMATCHES: %0d", conventional_mismatches);
        $display("KARATSUBA MISMATCHES: %0d", karatsuba_mismatches);
        $display("DUT-TO-DUT MISMATCHES: %0d", dut_mismatches);

        if ((tests == 65536) &&
            (conventional_mismatches == 0) &&
            (karatsuba_mismatches == 0) &&
            (dut_mismatches == 0)) begin
            $display("FINAL STATUS: PASS");
            $finish;
        end else begin
            $display("FINAL STATUS: FAIL");
            $fatal(1, "Cross-check failed or did not evaluate all 65536 pairs");
        end
    end
endmodule
