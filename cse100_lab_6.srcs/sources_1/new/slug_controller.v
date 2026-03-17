`timescale 1ns / 1ps
//////////////////////////////////////////////////////////////////////////////////
// Slug Controller - SIMPLIFIED APPROACH (like example)
//////////////////////////////////////////////////////////////////////////////////

module slug_controller(
    input clk_i,
    input reset_i,
    input frame_i,
    input game_started_i,
    input game_over_i,
    input btnL_i,
    input btnR_i,
    input btnU_i,
    input energy_zero_i,
    output [9:0] slug_x_o,
    output slug_hovering_o,
    output slug_on_middle_o,
    output [2:0] state_o  // DEBUG: output state (binary for LEDs)
);

    // Track positions (centers)
    wire [9:0] left_pos, center_pos, right_pos;
    assign left_pos = 10'd243;
    assign center_pos = 10'd313;
    assign right_pos = 10'd383;
    
    // Current slug position (center)
    wire [9:0] slug_x_center;
    wire [9:0] slug_x_next;
    
    // Button detection for ACTIVE LOW buttons
    wire btnL_prev, btnR_prev;
    wire btnL_pressed, btnR_pressed;
    
    FDRE #(.INIT(1'b1)) btnL_ff (.C(clk_i), .R(reset_i), .CE(frame_i), .D(btnL_i), .Q(btnL_prev));
    FDRE #(.INIT(1'b1)) btnR_ff (.C(clk_i), .R(reset_i), .CE(frame_i), .D(btnR_i), .Q(btnR_prev));
    
    assign btnL_pressed = ~btnL_i & btnL_prev;
    assign btnR_pressed = ~btnR_i & btnR_prev;
    
    // Check which track we're at
    wire at_left, at_center, at_right;
    assign at_left = (slug_x_center == left_pos);
    assign at_center = (slug_x_center == center_pos);
    assign at_right = (slug_x_center == right_pos);
    
    // State: which track we're targeting
    // IDLE=0, LEFT=1, MIDDLE=2, RIGHT=3
    // Movement is always to ADJACENT tracks!
    wire [1:0] state;
    wire [1:0] state_next;
    
    wire state_idle, state_left, state_middle, state_right;
    assign state_idle = (state == 2'd0);
    assign state_left = (state == 2'd1);
    assign state_middle = (state == 2'd2);
    assign state_right = (state == 2'd3);
    
    // Next state logic - ADJACENCY BASED
    wire not_started_or_over;
    assign not_started_or_over = ~game_started_i | game_over_i;
    
    wire [1:0] next_from_idle, next_from_left, next_from_middle, next_from_right;
    
    // From IDLE: first button press moves to that direction
    assign next_from_idle = (btnL_pressed & ~slug_hovering_o & game_started_i & ~game_over_i) ? 2'd1 :
                            (btnR_pressed & ~slug_hovering_o & game_started_i & ~game_over_i) ? 2'd3 :
                            2'd0;
    
    // From LEFT: btnR → go to MIDDLE (adjacent right)
    assign next_from_left = (btnR_pressed & ~slug_hovering_o) ? 2'd2 : 2'd1;
    
    // From MIDDLE: btnL → LEFT, btnR → RIGHT (adjacent tracks)
    assign next_from_middle = (btnL_pressed & ~slug_hovering_o) ? 2'd1 :
                              (btnR_pressed & ~slug_hovering_o) ? 2'd3 :
                              2'd2;
    
    // From RIGHT: btnL → go to MIDDLE (adjacent left)
    assign next_from_right = (btnL_pressed & ~slug_hovering_o) ? 2'd2 : 2'd3;
    
    assign state_next = not_started_or_over ? 2'd0 :
                        state_idle ? next_from_idle :
                        state_left ? next_from_left :
                        state_middle ? next_from_middle :
                        state_right ? next_from_right :
                        2'd0;
    
    FDRE #(.INIT(1'b0)) state_ff[1:0] (.C(clk_i), .R(reset_i), .CE(frame_i), .D(state_next), .Q(state));
    
    // Target position based on state
    // IDLE stays at center, LEFT/MIDDLE/RIGHT go to their positions
    wire [9:0] target_pos;
    assign target_pos = state_idle ? center_pos :
                        state_left ? left_pos :
                        state_middle ? center_pos :
                        state_right ? right_pos :
                        center_pos;
    
    // Movement logic - move toward target
    wire move_left, move_right, at_target;
    assign move_left = (slug_x_center > target_pos);
    assign move_right = (slug_x_center < target_pos);
    assign at_target = (slug_x_center == target_pos);
    
    // Position update - only move when game has started
    wire [9:0] pos_minus_2, pos_plus_2;
    assign pos_minus_2 = slug_x_center - 10'd2;
    assign pos_plus_2 = slug_x_center + 10'd2;
    
    // Only allow movement when game has started
    wire allow_movement;
    assign allow_movement = game_started_i | game_over_i;
    
    assign slug_x_next = ~allow_movement ? center_pos :  // Before game starts, stay at center
                         move_left ? pos_minus_2 :
                         move_right ? pos_plus_2 :
                         slug_x_center;
    
    FDRE #(.INIT(10'd313)) slug_x_center_ff[9:0] (.C(clk_i), .R(reset_i), .CE(frame_i), .D(slug_x_next), .Q(slug_x_center));
    
    // Convert center to left edge (subtract 8)
    assign slug_x_o = slug_x_center - 10'd8;
    
    // Hovering logic - works when at center position (IDLE or MIDDLE state)
    wire can_hover;
    wire hovering_next;
    assign can_hover = btnU_i & ~energy_zero_i & (state_idle | state_middle) & at_center;
    assign hovering_next = game_started_i & ~game_over_i & can_hover;
    
    FDRE #(.INIT(1'b0)) hovering_ff (.C(clk_i), .R(reset_i), .CE(frame_i), .D(hovering_next), .Q(slug_hovering_o));
    
    assign slug_on_middle_o = (state_idle | state_middle) & at_center;
    
    // Debug output - convert state to match LED expectations
    // IDLE=0 (00) → 000, LEFT=1 (01) → 001, MIDDLE=2 (10) → 010, RIGHT=3 (11) → 011
    assign state_o[0] = state[0];  // Bit 0: set for LEFT(1) or RIGHT(3)
    assign state_o[1] = state[1];  // Bit 1: set for MIDDLE(2) or RIGHT(3)
    assign state_o[2] = 1'b0;      // Bit 2: never set (no moving states)

endmodule



