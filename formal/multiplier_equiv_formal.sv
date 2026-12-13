
module multiplier_equiv_formal #(
    parameter integer N = 16
) (
    input logic [N-1:0] A,
    input logic [N-1:0] B
);

    wire [2*N-1:0] P_conventional;
    wire [2*N-1:0] P_karatsuba;

    conventional_multiplier #(.N(N)) u_conventional (
        .A(A),
        .B(B),
        .P(P_conventional)
    );

    karatsuba_multiplier #(.N(N)) u_karatsuba (
        .A(A),
        .B(B),
        .P(P_karatsuba)
    );

    always_comb begin
        assert (P_conventional == P_karatsuba);
    end

endmodule
