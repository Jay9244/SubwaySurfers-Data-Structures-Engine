`timescale 1ns / 1ps
//////////////////////////////////////////////////////////////////////////////////
// Pixel Generator
//////////////////////////////////////////////////////////////////////////////////

module pixel_generator(
    input clk_i,
    input reset_i,
    input [9:0] hcount_i,
    input [9:0] vcount_i,
    input active_i,
    input game_started_i,
    input game_over_i,
    input [9:0] slug_x_i,
    input hovering_i,
    input [7:0] energy_level_i,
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
    input flash_i,
    output [3:0] vgaRed_o,
    output [3:0] vgaGreen_o,
    output [3:0] vgaBlue_o
);

    wire in_border, in_energy_bar, in_slug, in_train;
    
    // Border (8 pixels on each edge)
    wire in_top_border, in_bottom_border, in_left_border, in_right_border;
    assign in_top_border = (vcount_i < 10'd8);
    assign in_bottom_border = (vcount_i >= 10'd472);
    assign in_left_border = (hcount_i < 10'd8);
    assign in_right_border = (hcount_i >= 10'd632);
    assign in_border = active_i & (in_top_border | in_bottom_border | in_left_border | in_right_border);
    
    // Energy bar - use input, fallback to 192 if zero
    wire h_in_energy, v_in_energy, v_below_current_energy;
    wire [9:0] current_energy_bottom;
    wire [7:0] energy_display;
    
    assign energy_display = (energy_level_i == 8'd0) ? 8'd192 : energy_level_i;  // Show full if input is 0
    assign h_in_energy = (hcount_i >= 10'd16) & (hcount_i < 10'd36);
    assign v_in_energy = (vcount_i >= 10'd144) & (vcount_i < 10'd336);
    assign current_energy_bottom = 10'd144 + {2'b0, energy_display};
    assign v_below_current_energy = (vcount_i >= 10'd144) & (vcount_i < current_energy_bottom);
    assign in_energy_bar = active_i & h_in_energy & v_in_energy & v_below_current_energy;
    
    // Slug (16x16 at row 360) - use input, fallback to 305 if zero
    wire h_in_slug, v_in_slug;
    wire [9:0] slug_right;
    wire [9:0] slug_x_display;
    
    assign slug_x_display = (slug_x_i == 10'd0) ? 10'd305 : slug_x_i;  // Center if input is 0
    assign slug_right = slug_x_display + 10'd16;
    assign h_in_slug = (hcount_i >= slug_x_display) & (hcount_i < slug_right);
    assign v_in_slug = (vcount_i >= 10'd360) & (vcount_i < 10'd376);
    assign in_slug = active_i & h_in_slug & v_in_slug;
    
    // Trains
    wire in_train_left_1, in_train_left_2;
    wire in_train_middle_1, in_train_middle_2;
    wire in_train_right_1, in_train_right_2;
    
    // Left track (213-273)
    wire h_in_left_track, v_in_left_1, v_in_left_2;
    assign h_in_left_track = (hcount_i >= 10'd213) & (hcount_i < 10'd273);
    assign v_in_left_1 = (vcount_i >= train_left_1_top_i) & (vcount_i < train_left_1_bottom_i);
    assign v_in_left_2 = (vcount_i >= train_left_2_top_i) & (vcount_i < train_left_2_bottom_i);
    assign in_train_left_1 = active_i & train_left_1_active_i & h_in_left_track & v_in_left_1;
    assign in_train_left_2 = active_i & train_left_2_active_i & h_in_left_track & v_in_left_2;
    
    // Middle track (283-343)
    wire h_in_middle_track, v_in_middle_1, v_in_middle_2;
    assign h_in_middle_track = (hcount_i >= 10'd283) & (hcount_i < 10'd343);
    assign v_in_middle_1 = (vcount_i >= train_middle_1_top_i) & (vcount_i < train_middle_1_bottom_i);
    assign v_in_middle_2 = (vcount_i >= train_middle_2_top_i) & (vcount_i < train_middle_2_bottom_i);
    assign in_train_middle_1 = active_i & train_middle_1_active_i & h_in_middle_track & v_in_middle_1;
    assign in_train_middle_2 = active_i & train_middle_2_active_i & h_in_middle_track & v_in_middle_2;
    
    // Right track (353-413)
    wire h_in_right_track, v_in_right_1, v_in_right_2;
    assign h_in_right_track = (hcount_i >= 10'd353) & (hcount_i < 10'd413);
    assign v_in_right_1 = (vcount_i >= train_right_1_top_i) & (vcount_i < train_right_1_bottom_i);
    assign v_in_right_2 = (vcount_i >= train_right_2_top_i) & (vcount_i < train_right_2_bottom_i);
    assign in_train_right_1 = active_i & train_right_1_active_i & h_in_right_track & v_in_right_1;
    assign in_train_right_2 = active_i & train_right_2_active_i & h_in_right_track & v_in_right_2;
    
    assign in_train = in_train_left_1 | in_train_left_2 | 
                      in_train_middle_1 | in_train_middle_2 |
                      in_train_right_1 | in_train_right_2;
    
    // Determine pixel color
    wire [11:0] pixel_color;
    wire [11:0] slug_color;
    wire show_slug;
    
    // Colors: WHITE=FFF, BLACK=000, YELLOW=FF0, GREEN=0F0, RED=F00, CYAN=0FF, MAGENTA=F0F
    wire [11:0] hover_color;
    wire [11:0] slug_color;
    wire show_slug;
    
    // Hover color alternates between CYAN and MAGENTA based on flash
    assign hover_color = flash_i ? 12'h0FF : 12'hF0F;
    
    // Slug color: hover_color when hovering, YELLOW when not
    assign slug_color = hovering_i ? hover_color : 12'hFF0;
    
    // Show slug unless game over AND flash is off
    assign show_slug = game_over_i ? flash_i : 1'b1;
    
    // Pixel color priority encoder (using nested ternary for proper priority)
    assign pixel_color = ~active_i ? 12'h000 :                              // Outside active area = black
                         in_border ? 12'hFFF :                              // Border = white (highest priority)
                         in_energy_bar ? 12'h0F0 :                          // Energy bar = green
                         (in_slug & show_slug) ? slug_color :               // Slug = yellow/cyan/magenta
                         in_train ? 12'hF00 :                               // Trains = red
                         12'h000;                                            // Background = black
    
    // Register outputs
    FDRE #(.INIT(1'b0)) red_ff[3:0] (.C(clk_i), .R(reset_i), .CE(1'b1), .D(pixel_color[11:8]), .Q(vgaRed_o));
    FDRE #(.INIT(1'b0)) green_ff[3:0] (.C(clk_i), .R(reset_i), .CE(1'b1), .D(pixel_color[7:4]), .Q(vgaGreen_o));
    FDRE #(.INIT(1'b0)) blue_ff[3:0] (.C(clk_i), .R(reset_i), .CE(1'b1), .D(pixel_color[3:0]), .Q(vgaBlue_o));

endmodule







