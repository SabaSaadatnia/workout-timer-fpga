module CalculateT_Struct(
    input  wire [1:0] Cal,
    input  wire [2:0] W,
    input  wire       G,
    input  wire [1:0] MET,
    output wire [8:0] T
);
    wire [8:0] base, scaled;
    lut_cal60_over_w lut(.Cal(Cal), .W(W), .base(base));
    assign scaled = G ? (base + (base >> 3)) : base; // Gender scaling
    
    // Divide by MET: MET 1, 2, 4, 8 maps to shift 0, 1, 2, 3
    assign T = (MET == 2'd0) ? scaled :
               (MET == 2'd1) ? (scaled >> 1) :
               (MET == 2'd2) ? (scaled >> 2) : (scaled >> 3);
endmodule