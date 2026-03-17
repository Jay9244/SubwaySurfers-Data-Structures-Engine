`timescale 1ns / 1ps
//////////////////////////////////////////////////////////////////////////////////
// Lab 6 - Subway Slugging Game - Top Level
//////////////////////////////////////////////////////////////////////////////////

module lab6(
    input clkin,
    input btnC,
    input btnU,
    input btnL,
    input btnR,
    input btnD,
    input [15:0] sw,
    output [15:0] led,
    output [3:0] an,
    output [6:0] seg,
    output dp,
    output Hsync,
    output Vsync,
    output [3:0] vgaRed,
    output [3:0] vgaGreen,
    output [3:0] vgaBlue
);

    wire clk, digsel;
    wire reset;
    assign reset = btnD;
    
    // Clock module (provided by instructor)
    labVGA_clks clock_gen(
        .clkin(clkin),
        .greset(reset),
        .clk(clk),
        .digsel(digsel)
    );
    
    // VGA sync
    wire [9:0] hcount, vcount;
    wire active;
    
    vga_sync vga_sync_inst(
        .clk_i(clk),
        .reset_i(reset),
        .Hsync_o(Hsync),
        .Vsync_o(Vsync),
        .hcount_o(hcount),
        .vcount_o(vcount),
        .active_o(active)
    );
    
    // Frame pulse using YOUR synch module
    wire frame;
    wire vsync_unused;
    
    synch frame_gen(
        .clk(clk),
        .in(Vsync),
        .out(vsync_unused),
        .pulse(frame)
    );
    
    // Random number generator - YOUR lfsr module
    wire [7:0] random;
    
    lfsr random_gen(
        .clk_i(clk),
        .q_o(random)
    );
    
    // Game state machine
    wire game_started, game_over;
    wire track_left_open, track_middle_open, track_right_open;
    wire crash;
    
    game_state_machine game_fsm(
        .clk_i(clk),
        .reset_i(reset),
        .frame_i(frame),
        .btnC_i(btnC),
        .crash_i(crash),
        .game_started_o(game_started),
        .game_over_o(game_over),
        .track_left_open_o(track_left_open),
        .track_middle_open_o(track_middle_open),
        .track_right_open_o(track_right_open)
    );
    
    // Slug controller
    wire [9:0] slug_x;
    wire slug_hovering, slug_on_middle;
    wire energy_zero;
    
    slug_controller slug(
        .clk_i(clk),
        .reset_i(reset),
        .frame_i(frame),
        .game_started_i(game_started),
        .game_over_i(game_over),
        .btnL_i(btnL),
        .btnR_i(btnR),
        .btnU_i(btnU),
        .energy_zero_i(energy_zero),
        .slug_x_o(slug_x),
        .slug_hovering_o(slug_hovering),
        .slug_on_middle_o(slug_on_middle)
    );
    
    // Energy manager
    wire [7:0] energy_level;
    
    energy_manager energy(
        .clk_i(clk),
        .reset_i(reset),
        .frame_i(frame),
        .game_started_i(game_started),
        .game_over_i(game_over),
        .hovering_i(slug_hovering),
        .energy_level_o(energy_level),
        .energy_zero_o(energy_zero)
    );
    
    // Train controllers - LEFT
    wire [9:0] train_left_1_top, train_left_1_bottom;
    wire [9:0] train_left_2_top, train_left_2_bottom;
    wire train_left_1_active, train_left_2_active;
    wire score_pulse_left;
    
    train_controller train_left(
        .clk_i(clk),
        .reset_i(reset),
        .frame_i(frame),
        .track_open_i(track_left_open),
        .game_over_i(game_over),
        .random_bits_i(random),
        .train1_top_o(train_left_1_top),
        .train1_bottom_o(train_left_1_bottom),
        .train2_top_o(train_left_2_top),
        .train2_bottom_o(train_left_2_bottom),
        .train1_active_o(train_left_1_active),
        .train2_active_o(train_left_2_active),
        .score_pulse_o(score_pulse_left)
    );
    
    // Train controllers - MIDDLE
    wire [9:0] train_middle_1_top, train_middle_1_bottom;
    wire [9:0] train_middle_2_top, train_middle_2_bottom;
    wire train_middle_1_active, train_middle_2_active;
    wire score_pulse_middle;
    wire [7:0] random_xor_AA;
    assign random_xor_AA = random ^ 8'hAA;
    
    train_controller train_middle(
        .clk_i(clk),
        .reset_i(reset),
        .frame_i(frame),
        .track_open_i(track_middle_open),
        .game_over_i(game_over),
        .random_bits_i(random_xor_AA),
        .train1_top_o(train_middle_1_top),
        .train1_bottom_o(train_middle_1_bottom),
        .train2_top_o(train_middle_2_top),
        .train2_bottom_o(train_middle_2_bottom),
        .train1_active_o(train_middle_1_active),
        .train2_active_o(train_middle_2_active),
        .score_pulse_o(score_pulse_middle)
    );
    
    // Train controllers - RIGHT
    wire [9:0] train_right_1_top, train_right_1_bottom;
    wire [9:0] train_right_2_top, train_right_2_bottom;
    wire train_right_1_active, train_right_2_active;
    wire score_pulse_right;
    wire [7:0] random_xor_55;
    assign random_xor_55 = random ^ 8'h55;
    
    train_controller train_right(
        .clk_i(clk),
        .reset_i(reset),
        .frame_i(frame),
        .track_open_i(track_right_open),
        .game_over_i(game_over),
        .random_bits_i(random_xor_55),
        .train1_top_o(train_right_1_top),
        .train1_bottom_o(train_right_1_bottom),
        .train2_top_o(train_right_2_top),
        .train2_bottom_o(train_right_2_bottom),
        .train1_active_o(train_right_1_active),
        .train2_active_o(train_right_2_active),
        .score_pulse_o(score_pulse_right)
    );
    
    // Collision detection
    collision_detector collision(
        .clk_i(clk),
        .reset_i(reset),
        .frame_i(frame),
        .cheat_i(sw[3]),
        .hovering_i(slug_hovering),
        .slug_x_i(slug_x),
        .train_left_1_top_i(train_left_1_top),
        .train_left_1_bottom_i(train_left_1_bottom),
        .train_left_2_top_i(train_left_2_top),
        .train_left_2_bottom_i(train_left_2_bottom),
        .train_middle_1_top_i(train_middle_1_top),
        .train_middle_1_bottom_i(train_middle_1_bottom),
        .train_middle_2_top_i(train_middle_2_top),
        .train_middle_2_bottom_i(train_middle_2_bottom),
        .train_right_1_top_i(train_right_1_top),
        .train_right_1_bottom_i(train_right_1_bottom),
        .train_right_2_top_i(train_right_2_top),
        .train_right_2_bottom_i(train_right_2_bottom),
        .train_left_1_active_i(train_left_1_active),
        .train_left_2_active_i(train_left_2_active),
        .train_middle_1_active_i(train_middle_1_active),
        .train_middle_2_active_i(train_middle_2_active),
        .train_right_1_active_i(train_right_1_active),
        .train_right_2_active_i(train_right_2_active),
        .crash_o(crash)
    );
    
    // Score counter - YOUR score_counter module (modified)
    wire [3:0] ones_digit, tens_digit;
    wire score_pulse;
    assign score_pulse = score_pulse_left | score_pulse_middle | score_pulse_right;
    
    score_counter score(
        .clk_i(clk),
        .inc_i(score_pulse),
        .ones_o(ones_digit),
        .tens_o(tens_digit)
    );
    
    // Flash timer
    wire flash;
    
    flash_timer flasher(
        .clk_i(clk),
        .reset_i(reset),
        .frame_i(frame),
        .enable_i(1'b1),
        .flash_o(flash)
    );
    
    // Pixel generator
    pixel_generator pixels(
        .clk_i(clk),
        .reset_i(reset),
        .hcount_i(hcount),
        .vcount_i(vcount),
        .active_i(active),
        .game_started_i(game_started),
        .game_over_i(game_over),
        .slug_x_i(slug_x),
        .hovering_i(slug_hovering),
        .energy_level_i(energy_level),
        .train_left_1_top_i(train_left_1_top),
        .train_left_1_bottom_i(train_left_1_bottom),
        .train_left_2_top_i(train_left_2_top),
        .train_left_2_bottom_i(train_left_2_bottom),
        .train_middle_1_top_i(train_middle_1_top),
        .train_middle_1_bottom_i(train_middle_1_bottom),
        .train_middle_2_top_i(train_middle_2_top),
        .train_middle_2_bottom_i(train_middle_2_bottom),
        .train_right_1_top_i(train_right_1_top),
        .train_right_1_bottom_i(train_right_1_bottom),
        .train_right_2_top_i(train_right_2_top),
        .train_right_2_bottom_i(train_right_2_bottom),
        .train_left_1_active_i(train_left_1_active),
        .train_left_2_active_i(train_left_2_active),
        .train_middle_1_active_i(train_middle_1_active),
        .train_middle_2_active_i(train_middle_2_active),
        .train_right_1_active_i(train_right_1_active),
        .train_right_2_active_i(train_right_2_active),
        .flash_i(flash),
        .vgaRed_o(vgaRed),
        .vgaGreen_o(vgaGreen),
        .vgaBlue_o(vgaBlue)
    );
    
    // 7-segment display - YOUR modules
    wire [3:0] ring;
    wire [3:0] selected_digit;
    wire [6:0] segments;
    
    ring_counter ring_cnt(
        .clk_i(clk),
        .advance_i(digsel),
        .ring_o(ring)
    );
    
    selector digit_sel(
        .Sel_i(ring),
        .N_i({tens_digit, ones_digit}),
        .H_o(selected_digit)
    );
    
    hex7seg decoder(
        .N_i(selected_digit),
        .Seg_o(segments)
    );
    
    assign an[3:2] = 2'b11;
    assign an[1:0] = ~ring[1:0];
    assign seg = segments;
    assign dp = 1'b1;
    
    // LED outputs
    assign led[15:8] = energy_level;
    assign led[7] = game_started;
    assign led[6] = game_over;
    assign led[5] = crash;
    assign led[4] = slug_hovering;
    assign led[3] = track_left_open;
    assign led[2] = track_middle_open;
    assign led[1] = track_right_open;
    assign led[0] = sw[3];

endmodule
