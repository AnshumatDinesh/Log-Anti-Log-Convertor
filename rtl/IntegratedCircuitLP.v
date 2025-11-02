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
`include "rtl/InputLatch.v"
module IntegratedCircuit (
    output wire[15:0] g_x,
    input wire [15:0] x_in,
    input wire Sel
);
    // Latch output wires
    wire [15:0] IFS1_fin;
    wire [15:0] EM1_fin;

    wire [5:0] BNF1_i;
    wire [4:0] EI1_i;

    wire[15:0] Div1_b;
    // Data wires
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
InputLatch #(.N(16)) IL_IFS1 (
    .Q(IFS1_fin),
    .En(~Sel),
    .D(x_in)
);
IntegerFractionalSplitter IFS1(
    .int(int),
    .frac(frac),
    .fin(IFS1_fin)
);

InputLatch #(.N(16)) IL_EM1 (
    .Q(EM1_fin),
    .En(Sel),
    .D(x_in)
);
EandM EM1(
    .fp(EM1_fin),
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
InputLatch #(.N(16)) IL_DIV1 (
    .Q(Div1_b),
    .En(~Sel),
    .D(fout)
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

InputLatch #(.N(6)) IL_BNF1 (
    .Q(BNF1_i),
    .En(Sel),
    .D({i[4],i})
);
binto754 bnf1(
    .I(BNF1_i),
    .erawfp(loge)
);

InputLatch #(.N(5)) IL_BNF2 (
    .Q(EI1_i),
    .En(~Sel),
    .D(i)
);
ExponentInt EI1(
    .twoToint(exp_int),
    .int(EI1_i)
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