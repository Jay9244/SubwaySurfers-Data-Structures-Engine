module ring_counter(
    input clk_i,
    input advance_i,
    output [3:0] ring_o
);

    wire [3:0] Q;
    wire [3:0] Q_next;
    
    assign Q_next[3] = (advance_i & Q[0]) | (~advance_i & Q[3]);
    assign Q_next[2] = (advance_i & Q[3]) | (~advance_i & Q[2]);
    assign Q_next[1] = (advance_i & Q[2]) | (~advance_i & Q[1]);
    assign Q_next[0] = (advance_i & Q[1]) | (~advance_i & Q[0]);
    
    assign ring_o = Q;
    
    FDRE #(.INIT(1'b1)) a_ff (.C(clk_i), .R(1'b0), .CE(1'b1), .D(Q_next[3]), .Q(Q[3]));
    FDRE #(.INIT(1'b0)) b_ff (.C(clk_i), .R(1'b0), .CE(1'b1), .D(Q_next[2]), .Q(Q[2]));
    FDRE #(.INIT(1'b0)) c_ff (.C(clk_i), .R(1'b0), .CE(1'b1), .D(Q_next[1]), .Q(Q[1]));
    FDRE #(.INIT(1'b0)) d_ff (.C(clk_i), .R(1'b0), .CE(1'b1), .D(Q_next[0]), .Q(Q[0]));
    
endmodule