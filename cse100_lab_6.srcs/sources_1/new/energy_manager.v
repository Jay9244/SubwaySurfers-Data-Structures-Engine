`timescale 1ns / 1ps
//////////////////////////////////////////////////////////////////////////////////
// Energy Manager
//////////////////////////////////////////////////////////////////////////////////

module energy_manager(
    input clk_i,
    input reset_i,
    input frame_i,
    input game_started_i,
    input game_over_i,
    input hovering_i,
    output [7:0] energy_level_o,
    output energy_zero_o
);

    wire [7:0] energy;
    wire [7:0] energy_next;
    wire at_max, at_zero;
    wire should_decrease, should_increase;
    wire [7:0] energy_minus_one, energy_plus_one;
    
    assign at_max = (energy >= 8'd192);
    assign at_zero = (energy == 8'd0);
    assign energy_zero_o = at_zero;
    
    wire game_active;
    assign game_active = game_started_i & ~game_over_i;
    assign should_decrease = game_active & hovering_i & ~at_zero;
    assign should_increase = game_active & ~hovering_i & ~at_max;
    
    assign energy_minus_one = energy - 8'd1;
    assign energy_plus_one = energy + 8'd1;
    
    wire reset_energy, keep_energy;
    assign reset_energy = ~game_started_i | game_over_i;
    assign keep_energy = ~should_decrease & ~should_increase;
    
    // Use ternary for proper priority (not OR-based logic)
    assign energy_next = reset_energy ? 8'd192 :
                         should_decrease ? energy_minus_one :
                         should_increase ? energy_plus_one :
                         energy;
    
    FDRE #(.INIT(8'd192)) energy_ff[7:0] (.C(clk_i), .R(reset_i), .CE(frame_i), .D(energy_next), .Q(energy));
    
    assign energy_level_o = energy;

endmodule
