module selector(
    input [3:0] Sel_i,
    input [15:0] N_i,
    output [3:0] H_o
);

    wire [3:0] sel3, sel2, sel1, sel0;
    
    assign sel3 = {4{Sel_i[3]}};
    assign sel2 = {4{Sel_i[2]}};
    assign sel1 = {4{Sel_i[1]}};
    assign sel0 = {4{Sel_i[0]}};
    
    assign H_o = (N_i[15:12] & sel3) | (N_i[11:8] & sel2) | (N_i[7:4] & sel1) | (N_i[3:0] & sel0);
    
endmodule