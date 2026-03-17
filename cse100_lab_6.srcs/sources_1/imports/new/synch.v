module synch(
    input clk,
    input in,
    output out,
    output pulse
);
    
    wire m;
    wire sync_out;
    wire p;
    
    FDRE #(.INIT(1'b0)) m_ff (.C(clk), .R(1'b0), .CE(1'b1), .D(in), .Q(m)); //takes raw input 
    FDRE #(.INIT(1'b0)) out_ff (.C(clk), .R(1'b0), .CE(1'b1), .D(m), .Q(sync_out)); //takes synchronized output from above and then makes it clean
    FDRE #(.INIT(1'b0)) p_ff (.C(clk), .R(1'b0), .CE(1'b1), .D(sync_out), .Q(p)); //creates a delayed copy on sync out
    
    assign out = sync_out;
    assign pulse = sync_out & ~p; //a single cycle pulse generated on rising edge of input
    
endmodule
