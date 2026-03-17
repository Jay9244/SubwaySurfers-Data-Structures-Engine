`timescale 1ns / 1ps
//////////////////////////////////////////////////////////////////////////////////
// Game State Machine - ONE-HOT ENCODING
//////////////////////////////////////////////////////////////////////////////////
module game_state_machine(
    input clk_i,
    input reset_i,
    input frame_i,
    input btnC_i,
    input crash_i,
    output game_started_o,
    output game_over_o,
    output track_left_open_o,
    output track_middle_open_o,
    output track_right_open_o
);
    // One-hot state encoding: 3 bits, one per state
    // IDLE = 001 (bit 0)
    // PLAYING = 010 (bit 1)
    // GAME_OVER = 100 (bit 2)
    wire [2:0] state;
    wire [2:0] state_next;
    
    wire state_idle, state_playing, state_over;
    assign state_idle = state[0];
    assign state_playing = state[1];
    assign state_over = state[2];
    
    // Button detection
    wire btnC_prev, btnC_pressed;
    
    FDRE #(.INIT(1'b0)) btnC_ff (.C(clk_i), .R(reset_i), .CE(frame_i), .D(btnC_i), .Q(btnC_prev));
    assign btnC_pressed = btnC_i & ~btnC_prev;
    
    // State transitions - one-hot style
    wire [2:0] next_from_idle, next_from_playing, next_from_over;
    
    // From IDLE: press btnC → go to PLAYING
    assign next_from_idle[0] = ~btnC_pressed;  // Stay IDLE
    assign next_from_idle[1] = btnC_pressed;   // Go to PLAYING
    assign next_from_idle[2] = 1'b0;           // Never go to GAME_OVER
    
    // From PLAYING: crash → go to GAME_OVER
    assign next_from_playing[0] = 1'b0;        // Never go to IDLE
    assign next_from_playing[1] = ~crash_i;    // Stay PLAYING
    assign next_from_playing[2] = crash_i;     // Go to GAME_OVER
    
    // From GAME_OVER: stay forever
    assign next_from_over[0] = 1'b0;
    assign next_from_over[1] = 1'b0;
    assign next_from_over[2] = 1'b1;  // Stay GAME_OVER
    
    // Mux next state based on current state
    assign state_next = (state_idle ? next_from_idle : 3'b000) |
                        (state_playing ? next_from_playing : 3'b000) |
                        (state_over ? next_from_over : 3'b000);
    
    // State register - init to IDLE (bit 0 = 1)
    FDRE #(.INIT(1'b1)) state_ff0 (.C(clk_i), .R(reset_i), .CE(frame_i), .D(state_next[0]), .Q(state[0]));
    FDRE #(.INIT(1'b0)) state_ff1 (.C(clk_i), .R(reset_i), .CE(frame_i), .D(state_next[1]), .Q(state[1]));
    FDRE #(.INIT(1'b0)) state_ff2 (.C(clk_i), .R(reset_i), .CE(frame_i), .D(state_next[2]), .Q(state[2]));
    
    assign game_started_o = state_playing | state_over;
    assign game_over_o = state_over;
    
    // Frame counter
    wire [9:0] frame_counter;
    wire [9:0] frame_counter_next;
    wire counting;
    wire [9:0] counter_plus_one;
    
    assign counting = state_playing & ~crash_i;
    assign counter_plus_one = frame_counter + 10'd1;
    assign frame_counter_next = counting ? counter_plus_one : 10'd0;
    
    FDRE #(.INIT(10'd0)) frame_counter_ff[9:0] (.C(clk_i), .R(reset_i), .CE(frame_i), .D(frame_counter_next), .Q(frame_counter));
    
    // Track opening
    wire left_open, right_open, middle_open;
    
    assign left_open = state_playing;
    assign right_open = state_playing & (frame_counter >= 10'd120);
    assign middle_open = state_playing & (frame_counter >= 10'd480);
    
    FDRE #(.INIT(1'b0)) track_left_ff (.C(clk_i), .R(reset_i), .CE(frame_i), .D(left_open), .Q(track_left_open_o));
    FDRE #(.INIT(1'b0)) track_right_ff (.C(clk_i), .R(reset_i), .CE(frame_i), .D(right_open), .Q(track_right_open_o));
    FDRE #(.INIT(1'b0)) track_middle_ff (.C(clk_i), .R(reset_i), .CE(frame_i), .D(middle_open), .Q(track_middle_open_o));
endmodule

