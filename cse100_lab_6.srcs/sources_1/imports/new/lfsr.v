module lfsr(
    input clk_i,
    output [7:0] q_o
);

wire feedback;
assign feedback = q_o[0] ^ q_o[5] ^ q_o[6] ^q_o[7];

//assigns next using concatenation, so feedback goes on right and is essentialy shifting left
wire [7:0] next;
assign next = {q_o[6:0], feedback};

//stores next value into the q_o
FDRE #(.INIT(1'b1)) a_ff (.C(clk_i), .R(1'b0), .CE(1'b1), .D(next[7]), .Q(q_o[7]));
FDRE #(.INIT(1'b0)) b_ff (.C(clk_i), .R(1'b0), .CE(1'b1), .D(next[6]), .Q(q_o[6]));
FDRE #(.INIT(1'b0)) c_ff (.C(clk_i), .R(1'b0), .CE(1'b1), .D(next[5]), .Q(q_o[5]));
FDRE #(.INIT(1'b0)) d_ff (.C(clk_i), .R(1'b0), .CE(1'b1), .D(next[4]), .Q(q_o[4]));
FDRE #(.INIT(1'b0)) e_ff (.C(clk_i), .R(1'b0), .CE(1'b1), .D(next[3]), .Q(q_o[3]));
FDRE #(.INIT(1'b0)) f_ff (.C(clk_i), .R(1'b0), .CE(1'b1), .D(next[2]), .Q(q_o[2]));
FDRE #(.INIT(1'b0)) g_ff (.C(clk_i), .R(1'b0), .CE(1'b1), .D(next[1]), .Q(q_o[1]));
FDRE #(.INIT(1'b0)) h_ff (.C(clk_i), .R(1'b0), .CE(1'b1), .D(next[0]), .Q(q_o[0]));

endmodule
