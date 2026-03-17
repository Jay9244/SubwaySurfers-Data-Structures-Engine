`timescale 1ns / 1ps
//////////////////////////////////////////////////////////////////////////////////
// Score Counter - Modified for Lab 6
// Counts from 0-99 and outputs BCD digits
//////////////////////////////////////////////////////////////////////////////////

module score_counter(
    input clk_i,
    input inc_i,      // pulse to increment score
    output [3:0] ones_o,   // ones digit (0-9)
    output [3:0] tens_o    // tens digit (0-9)
);

    wire [7:0] current;
    wire [7:0] plus;
    
    // Simple increment
    assign plus = current + 8'd1;
    
    // Next value logic
    wire [7:0] next;
    assign next[0] = (inc_i & plus[0]) | (~inc_i & current[0]);
    assign next[1] = (inc_i & plus[1]) | (~inc_i & current[1]);
    assign next[2] = (inc_i & plus[2]) | (~inc_i & current[2]);
    assign next[3] = (inc_i & plus[3]) | (~inc_i & current[3]);
    assign next[4] = (inc_i & plus[4]) | (~inc_i & current[4]);
    assign next[5] = (inc_i & plus[5]) | (~inc_i & current[5]);
    assign next[6] = (inc_i & plus[6]) | (~inc_i & current[6]);
    assign next[7] = (inc_i & plus[7]) | (~inc_i & current[7]);
    
    // Store count in 8 bits (0-99)
    FDRE #(.INIT(1'b0)) ff7 (.C(clk_i), .R(1'b0), .CE(1'b1), .D(next[7]), .Q(current[7]));
    FDRE #(.INIT(1'b0)) ff6 (.C(clk_i), .R(1'b0), .CE(1'b1), .D(next[6]), .Q(current[6]));
    FDRE #(.INIT(1'b0)) ff5 (.C(clk_i), .R(1'b0), .CE(1'b1), .D(next[5]), .Q(current[5]));
    FDRE #(.INIT(1'b0)) ff4 (.C(clk_i), .R(1'b0), .CE(1'b1), .D(next[4]), .Q(current[4]));
    FDRE #(.INIT(1'b0)) ff3 (.C(clk_i), .R(1'b0), .CE(1'b1), .D(next[3]), .Q(current[3]));
    FDRE #(.INIT(1'b0)) ff2 (.C(clk_i), .R(1'b0), .CE(1'b1), .D(next[2]), .Q(current[2]));
    FDRE #(.INIT(1'b0)) ff1 (.C(clk_i), .R(1'b0), .CE(1'b1), .D(next[1]), .Q(current[1]));
    FDRE #(.INIT(1'b0)) ff0 (.C(clk_i), .R(1'b0), .CE(1'b1), .D(next[0]), .Q(current[0]));
    
    // Convert to BCD tens and ones
    wire is_90_or_more, is_80_or_more, is_70_or_more, is_60_or_more;
    wire is_50_or_more, is_40_or_more, is_30_or_more, is_20_or_more, is_10_or_more;
    
    assign is_90_or_more = (current >= 8'd90);
    assign is_80_or_more = (current >= 8'd80);
    assign is_70_or_more = (current >= 8'd70);
    assign is_60_or_more = (current >= 8'd60);
    assign is_50_or_more = (current >= 8'd50);
    assign is_40_or_more = (current >= 8'd40);
    assign is_30_or_more = (current >= 8'd30);
    assign is_20_or_more = (current >= 8'd20);
    assign is_10_or_more = (current >= 8'd10);
    
    assign tens_o = (is_90_or_more & 4'd9) |
                    (~is_90_or_more & is_80_or_more & 4'd8) |
                    (~is_90_or_more & ~is_80_or_more & is_70_or_more & 4'd7) |
                    (~is_90_or_more & ~is_80_or_more & ~is_70_or_more & is_60_or_more & 4'd6) |
                    (~is_90_or_more & ~is_80_or_more & ~is_70_or_more & ~is_60_or_more & is_50_or_more & 4'd5) |
                    (~is_90_or_more & ~is_80_or_more & ~is_70_or_more & ~is_60_or_more & ~is_50_or_more & is_40_or_more & 4'd4) |
                    (~is_90_or_more & ~is_80_or_more & ~is_70_or_more & ~is_60_or_more & ~is_50_or_more & ~is_40_or_more & is_30_or_more & 4'd3) |
                    (~is_90_or_more & ~is_80_or_more & ~is_70_or_more & ~is_60_or_more & ~is_50_or_more & ~is_40_or_more & ~is_30_or_more & is_20_or_more & 4'd2) |
                    (~is_90_or_more & ~is_80_or_more & ~is_70_or_more & ~is_60_or_more & ~is_50_or_more & ~is_40_or_more & ~is_30_or_more & ~is_20_or_more & is_10_or_more & 4'd1);
    
    // Calculate ones digit (score - tens*10)
    wire [7:0] tens_times_10;
    assign tens_times_10 = {tens_o, 3'b0} + {tens_o, 1'b0};  // tens*8 + tens*2 = tens*10
    assign ones_o = current[3:0] - tens_times_10[3:0];

endmodule
