`timescale 1ns / 1ps
//////////////////////////////////////////////////////////////////////////////////
// Flash Timer
//////////////////////////////////////////////////////////////////////////////////

module flash_timer(
    input clk_i,
    input reset_i,
    input frame_i,
    input enable_i,
    output flash_o
);

    wire [5:0] counter;
    wire [5:0] counter_next;
    wire counter_at_end;
    wire [5:0] counter_plus_one;
    
    assign counter_at_end = (counter >= 6'd30);
    assign counter_plus_one = counter + 6'd1;
    
    wire reset_counter, increment_counter;
    assign reset_counter = ~enable_i | counter_at_end;
    assign increment_counter = enable_i & ~counter_at_end;
    
    assign counter_next = reset_counter ? 6'd0 :
                          increment_counter ? counter_plus_one :
                          counter;
    
    FDRE #(.INIT(1'b0)) counter_ff[5:0] (.C(clk_i), .R(reset_i), .CE(frame_i), .D(counter_next), .Q(counter));
    
    assign flash_o = (counter < 6'd15);

endmodule


