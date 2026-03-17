`timescale 1ns / 1ps
//////////////////////////////////////////////////////////////////////////////////
// Train Controller - controls 2 trains on one track
//////////////////////////////////////////////////////////////////////////////////

module train_controller(
    input clk_i,
    input reset_i,
    input frame_i,
    input track_open_i,
    input game_over_i,
    input [7:0] random_bits_i,
    output [9:0] train1_top_o,
    output [9:0] train1_bottom_o,
    output [9:0] train2_top_o,
    output [9:0] train2_bottom_o,
    output train1_active_o,
    output train2_active_o,
    output score_pulse_o
);

    // TRAIN 1 wire declarations
    wire [9:0] train1_pos;
    wire [9:0] train1_pos_next;
    wire [6:0] train1_length_rand;
    wire [9:0] train1_length;
    wire [7:0] train1_wait_time;
    wire [7:0] train1_wait_counter;
    wire [7:0] train1_wait_next;
    wire train1_waiting, train1_moving, train1_done, train1_should_start;
    wire train1_active_next;
    
    // TRAIN 2 wire declarations (declare early to avoid forward reference)
    wire [9:0] train2_pos;
    wire [9:0] train2_pos_next;
    wire [6:0] train2_length_rand;
    wire [9:0] train2_length;
    wire [7:0] train2_wait_time;
    wire [7:0] train2_wait_counter;
    wire [7:0] train2_wait_next;
    wire train2_waiting, train2_moving, train2_done, train2_should_start;
    wire train2_active_next;
    
    // ===== TRAIN 1 LOGIC =====
    
    FDRE #(.INIT(1'b0)) train1_len_ff[6:0] (.C(clk_i), .R(reset_i), .CE(train1_should_start & frame_i), .D(random_bits_i[6:0]), .Q(train1_length_rand));
    
    assign train1_length = 10'd60 + {4'b0, train1_length_rand[5:0]};
    
    FDRE #(.INIT(1'b0)) train1_wait_time_ff[7:0] (.C(clk_i), .R(reset_i), .CE(train1_should_start & frame_i), .D(random_bits_i), .Q(train1_wait_time));
    
    wire train1_wait_done;
    wire [7:0] train1_wait_plus_one;
    wire train1_increment_wait, train1_reset_wait;
    
    assign train1_wait_done = (train1_wait_counter >= train1_wait_time);
    assign train1_wait_plus_one = train1_wait_counter + 8'd1;
    
    assign train1_waiting = train1_active_o & ~train1_wait_done;
    assign train1_increment_wait = train1_waiting & ~train1_wait_done;
    assign train1_reset_wait = ~train1_active_o;
    
    assign train1_wait_next = train1_reset_wait ? 8'd0 :
                               train1_increment_wait ? train1_wait_plus_one :
                               train1_wait_counter;
    
    FDRE #(.INIT(1'b0)) train1_wait_counter_ff[7:0] (.C(clk_i), .R(reset_i), .CE(frame_i), .D(train1_wait_next), .Q(train1_wait_counter));
    
    assign train1_moving = train1_active_o & train1_wait_done & ~game_over_i;
    
    wire [9:0] train1_length_plus_480;
    assign train1_length_plus_480 = 10'd480 + train1_length;
    assign train1_done = (train1_pos > train1_length_plus_480);
    
    wire [9:0] train1_pos_plus_one;
    wire train1_reset_pos;
    assign train1_pos_plus_one = train1_pos + 10'd1;
    assign train1_reset_pos = ~train1_active_o;
    
    assign train1_pos_next = train1_reset_pos ? 10'd0 :
                             train1_moving ? train1_pos_plus_one :
                             train1_pos;
    
    FDRE #(.INIT(1'b0)) train1_pos_ff[9:0] (.C(clk_i), .R(reset_i), .CE(frame_i), .D(train1_pos_next), .Q(train1_pos));
    
    assign train1_top_o = train1_pos;
    assign train1_bottom_o = train1_pos + train1_length;
    
    // Train1 starts when track opens AND either it's the first time OR train2 is done
    // At startup, train2 hasn't started yet, so we allow train1 to start
    assign train1_should_start = track_open_i & ~train1_active_o & (~train2_active_o | train2_done);
    assign train1_active_next = (train1_should_start | train1_active_o) & ~train1_done;
    
    FDRE #(.INIT(1'b0)) train1_active_ff (.C(clk_i), .R(reset_i), .CE(frame_i), .D(train1_active_next), .Q(train1_active_o));
    
    // ===== TRAIN 2 LOGIC =====
    
    FDRE #(.INIT(1'b0)) train2_len_ff[6:0] (.C(clk_i), .R(reset_i), .CE(train2_should_start & frame_i), .D(random_bits_i[6:0]), .Q(train2_length_rand));
    
    assign train2_length = 10'd60 + {4'b0, train2_length_rand[5:0]};
    
    FDRE #(.INIT(1'b0)) train2_wait_time_ff[7:0] (.C(clk_i), .R(reset_i), .CE(train2_should_start & frame_i), .D(random_bits_i), .Q(train2_wait_time));
    
    wire train2_wait_done;
    wire [7:0] train2_wait_plus_one;
    wire train2_increment_wait, train2_reset_wait;
    
    assign train2_wait_done = (train2_wait_counter >= train2_wait_time);
    assign train2_wait_plus_one = train2_wait_counter + 8'd1;
    
    assign train2_waiting = train2_active_o & ~train2_wait_done;
    assign train2_increment_wait = train2_waiting & ~train2_wait_done;
    assign train2_reset_wait = ~train2_active_o;
    
    assign train2_wait_next = train2_reset_wait ? 8'd0 :
                               train2_increment_wait ? train2_wait_plus_one :
                               train2_wait_counter;
    
    FDRE #(.INIT(1'b0)) train2_wait_counter_ff[7:0] (.C(clk_i), .R(reset_i), .CE(frame_i), .D(train2_wait_next), .Q(train2_wait_counter));
    
    assign train2_moving = train2_active_o & train2_wait_done & ~game_over_i;
    
    wire [9:0] train2_length_plus_480;
    assign train2_length_plus_480 = 10'd480 + train2_length;
    assign train2_done = (train2_pos > train2_length_plus_480);
    
    wire [9:0] train2_pos_plus_one;
    wire train2_reset_pos;
    assign train2_pos_plus_one = train2_pos + 10'd1;
    assign train2_reset_pos = ~train2_active_o;
    
    assign train2_pos_next = train2_reset_pos ? 10'd0 :
                             train2_moving ? train2_pos_plus_one :
                             train2_pos;
    
    FDRE #(.INIT(1'b0)) train2_pos_ff[9:0] (.C(clk_i), .R(reset_i), .CE(frame_i), .D(train2_pos_next), .Q(train2_pos));
    
    assign train2_top_o = train2_pos;
    assign train2_bottom_o = train2_pos + train2_length;
    
    wire train1_bottom_past_400;
    assign train1_bottom_past_400 = (train1_bottom_o >= 10'd400);
    assign train2_should_start = track_open_i & ~train2_active_o & train1_bottom_past_400;
    assign train2_active_next = (train2_should_start | train2_active_o) & ~train2_done;
    
    FDRE #(.INIT(1'b0)) train2_active_ff (.C(clk_i), .R(reset_i), .CE(frame_i), .D(train2_active_next), .Q(train2_active_o));
    
    // SCORING
    wire train1_score_now, train2_score_now;
    assign train1_score_now = train1_active_o & (train1_pos == 10'd361);
    assign train2_score_now = train2_active_o & (train2_pos == 10'd361);
    
    assign score_pulse_o = (train1_score_now | train2_score_now) & frame_i;

endmodule






