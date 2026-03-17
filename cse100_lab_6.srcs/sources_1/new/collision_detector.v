`timescale 1ns / 1ps
//////////////////////////////////////////////////////////////////////////////////
// Collision Detector
//////////////////////////////////////////////////////////////////////////////////

module collision_detector(
    input clk_i,
    input reset_i,
    input frame_i,
    input cheat_i,
    input hovering_i,
    input [9:0] slug_x_i,
    input [9:0] train_left_1_top_i,
    input [9:0] train_left_1_bottom_i,
    input [9:0] train_left_2_top_i,
    input [9:0] train_left_2_bottom_i,
    input [9:0] train_middle_1_top_i,
    input [9:0] train_middle_1_bottom_i,
    input [9:0] train_middle_2_top_i,
    input [9:0] train_middle_2_bottom_i,
    input [9:0] train_right_1_top_i,
    input [9:0] train_right_1_bottom_i,
    input [9:0] train_right_2_top_i,
    input [9:0] train_right_2_bottom_i,
    input train_left_1_active_i,
    input train_left_2_active_i,
    input train_middle_1_active_i,
    input train_middle_2_active_i,
    input train_right_1_active_i,
    input train_right_2_active_i,
    output crash_o
);

    // Slug boundaries
    wire [9:0] slug_left, slug_right;
    assign slug_left = slug_x_i;
    assign slug_right = slug_x_i + 10'd16;
    
    // Check vertical overlap
    wire v_overlap_left_1, v_overlap_left_2;
    wire v_overlap_middle_1, v_overlap_middle_2;
    wire v_overlap_right_1, v_overlap_right_2;
    
    assign v_overlap_left_1 = (train_left_1_bottom_i >= 10'd360) & (train_left_1_top_i <= 10'd376);
    assign v_overlap_left_2 = (train_left_2_bottom_i >= 10'd360) & (train_left_2_top_i <= 10'd376);
    assign v_overlap_middle_1 = (train_middle_1_bottom_i >= 10'd360) & (train_middle_1_top_i <= 10'd376);
    assign v_overlap_middle_2 = (train_middle_2_bottom_i >= 10'd360) & (train_middle_2_top_i <= 10'd376);
    assign v_overlap_right_1 = (train_right_1_bottom_i >= 10'd360) & (train_right_1_top_i <= 10'd376);
    assign v_overlap_right_2 = (train_right_2_bottom_i >= 10'd360) & (train_right_2_top_i <= 10'd376);
    
    // Check horizontal overlap
    wire h_overlap_left, h_overlap_middle, h_overlap_right;
    
    assign h_overlap_left = (slug_right >= 10'd213) & (slug_left <= 10'd273);
    assign h_overlap_middle = (slug_right >= 10'd283) & (slug_left <= 10'd343);
    assign h_overlap_right = (slug_right >= 10'd353) & (slug_left <= 10'd413);
    
    // Collision on each track
    wire collision_left, collision_middle, collision_right;
    
    assign collision_left = h_overlap_left & (
        (train_left_1_active_i & v_overlap_left_1) |
        (train_left_2_active_i & v_overlap_left_2)
    );
    
    assign collision_middle = h_overlap_middle & (
        (train_middle_1_active_i & v_overlap_middle_1) |
        (train_middle_2_active_i & v_overlap_middle_2)
    );
    
    assign collision_right = h_overlap_right & (
        (train_right_1_active_i & v_overlap_right_1) |
        (train_right_2_active_i & v_overlap_right_2)
    );
    
    wire any_collision;
    assign any_collision = collision_left | collision_middle | collision_right;
    assign crash_o = any_collision & ~hovering_i & ~cheat_i;

endmodule
