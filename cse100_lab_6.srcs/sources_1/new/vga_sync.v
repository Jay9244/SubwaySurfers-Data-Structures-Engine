module vga_sync(
    input clk_i,
    input reset_i,
    output Hsync_o,
    output Vsync_o,
    output [9:0] hcount_o,
    output [9:0] vcount_o,
    output active_o
);

    wire [9:0] hcount;
    wire hcount_at_end;
    wire [9:0] hcount_plus_one;
    
    assign hcount_at_end = (hcount == 10'd799);
    assign hcount_plus_one = hcount + 10'd1;
    
    FDRE #(.INIT(1'b0)) hcount_ff[9:0] (.C(clk_i), .R(reset_i | hcount_at_end), .CE(1'b1), .D(hcount_plus_one), .Q(hcount));
    assign hcount_o = hcount;
    
    // Vertical counter
    wire [9:0] vcount;
    wire vcount_at_end;
    wire vcount_enable;
    wire [9:0] vcount_plus_one;
    
    assign vcount_enable = hcount_at_end;
    assign vcount_at_end = (vcount == 10'd524);
    assign vcount_plus_one = vcount + 10'd1;
    
    FDRE #(.INIT(1'b0)) vcount_ff[9:0] (.C(clk_i), .R(reset_i | (vcount_at_end & vcount_enable)), .CE(vcount_enable), .D(vcount_plus_one), .Q(vcount));
    assign vcount_o = vcount;
    
    // Hsync - LOW during 656-751
    wire hsync_in_range;
    wire hsync_val;
    assign hsync_in_range = (hcount >= 10'd656) & (hcount <= 10'd751);
    assign hsync_val = ~hsync_in_range;
    
    FDRE #(.INIT(1'b1)) hsync_ff (.C(clk_i), .R(reset_i), .CE(1'b1), .D(hsync_val), .Q(Hsync_o));
    
    // Vsync - LOW during 490-491
    wire vsync_in_range;
    wire vsync_val;
    assign vsync_in_range = (vcount >= 10'd490) & (vcount <= 10'd491);
    assign vsync_val = ~vsync_in_range;
    
    FDRE #(.INIT(1'b1)) vsync_ff (.C(clk_i), .R(reset_i), .CE(1'b1), .D(vsync_val), .Q(Vsync_o));
    
    // Active region
    wire h_active, v_active;
    assign h_active = (hcount < 10'd640);
    assign v_active = (vcount < 10'd480);
    assign active_o = h_active & v_active;

endmodule
