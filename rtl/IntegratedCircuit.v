`include "rtl/EandM.v"
`include "rtl/IntegerFractionalSplitter.v"
`include "rtl/ExponentInt.v"
`include "rtl/binto754.v"
`include "rtl/Approximation.v"
`include "rtl/addr_decoder.v"
`include "rtl/fetch.v"
`include "rtl/logxLUT.v"
`include "rtl/antilogLUT.v"
`include "rtl/Adder.v"
`include "rtl/Multiplier.v"
module IntegratedCircuit (
    output wire[15:0] g_x,
    input wire [15:0] x_in,
    input wire Sel
);
    wire [15:0] frac;
    wire [4:0] int;

    wire [4:0] E;
    wire [15:0] m;

    wire[15:0] fin;
    wire [5:0] addr;
    wire [15:0] a,b,c;
    wire[15:0] fout;
    wire[15:0] fout_exp_neg;
    wire[15:0] fout_final;

    wire [4:0] e,i;

    wire [15:0] loge,exp_int;

    wire [15:0] log_f,exp_f;
//-------------Preprocessing------------------------------
IntegerFractionalSplitter IFS1(
    .int(int),
    .frac(frac),
    .fin(x_in)
);

EandM EM1(
    .fp(x_in),
    .erawbin(E),
    .Mfp(m),
    .NOTDEFINED()
);

//-------------Approximation Path------------------------------

assign fin= Sel? m:frac;

assign fout_final= Sel? fout: (x_in[15]? fout_exp_neg:fout);

Approximation Apprx1(
    .fout(fout),
    .fin(fin),
    .a(a),.b(b),.c(c)
);
Multiplier Div1(
  .a(16'h3c00),      
  .b(fout),
  .mode(1),  
  .Result(fout_exp_neg)
);
fetch Fth1(
    .mfp(m),
    .frac(frac),
    .isLogelse2x(Sel),
    .a(a),
    .b(b),
    .c(c)
);
//-------------Direct Path------------------------------
assign e= Sel? E:int;
assign i= Sel? e:x_in[15]? 5'd15-e : 5'd15+e;

binto754 bnf1(
    .I({i[4],i}),
    .erawfp(loge)
);

ExponentInt EI1(
    .twoToint(exp_int),
    .int(i)
);

//-------------Output Stage------------------------------

assign g_x= Sel? log_f:exp_f;

Adder Add1(
    .op(0),
    .A(loge), .B(fout_final),
    .S(log_f)
);

Multiplier Mul1(
  .a(exp_int),      
  .b(fout_final),
  .mode(0),  
  .Result(exp_f)
);

endmodule