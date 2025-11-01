`include "rtl/EandM.v"
`include "rtl/IntegerFractionalSplitter.v"
`include "rtl/ExponentInt.v"
`include "rtl/binto754.v"
`include "rtl/Approximation_pipelined.v"
`include "rtl/addr_decoder.v"
`include "rtl/fetch.v"
`include "rtl/logxLUT.v"
`include "rtl/antilogLUT.v"
`include "rtl/Adder.v"
`include "rtl/Multiplier.v"
module IntegratedCircuitPipelined (
    output wire[15:0] g_x,
    input wire [15:0] x_in,
    input wire Sel,
    input wire clk
);
    // Pipeline regs
    //Stage 1
    reg sign_stage1, Sel_stage1;
    reg[15:0] direct_stage1,fin_reg;
    reg [15:0] a_reg,b_reg,c_reg;
    //Stage 2
    reg sign_stage2, Sel_stage2;
    reg[15:0] direct_stage2;
    //Stage 3
    reg sign_stage3, Sel_stage3;
    reg[15:0] direct_stage3;
    //Stage 4
    reg sign_stage4, Sel_stage4;
    reg[15:0] direct_stage4, fout_stage4;
    //Stage 5
    reg sign_stage5, Sel_stage5;
    reg[15:0] direct_stage5, fout_stage5;
    // wires
    wire [15:0] frac;
    wire [4:0] int;

    wire sign ;

    wire [4:0] E;
    wire [15:0] m;

    wire[15:0] fin;
    
    wire [15:0] a,b,c;
    
    wire [4:0] e,i;

    wire [15:0] loge,exp_int;
    wire [15:0] direct;

    wire [5:0] addr;
    wire[15:0] fout;
    wire[15:0] fout_exp_neg;
    wire[15:0] fout_final;


    wire [15:0] log_f,exp_f;
//_______________________________________________________
//                      STAGE 1
//_______________________________________________________
//-------------Preprocessing and Coefficient Fetch------------------------------
assign fin= Sel? m:frac;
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
assign sign= x_in[15];
assign i= Sel? e:sign? 5'd15-e : 5'd15+e;
assign direct= Sel? loge:exp_int;
binto754 bnf1(
    .I({i[4],i}),
    .erawfp(loge)
);

ExponentInt EI1(
    .twoToint(exp_int),
    .int(i)
);
//_______________________________________________________
//                      STAGE 2,3,4
//_______________________________________________________
//-------------Approximation Path------------------------------

ApproximationPipelined Apprx1(
    .fout(fout),
    .fin(fin_reg),
    .a(a_reg),.b(b_reg),.c(c_reg),
    .clk(clk)
);
//_______________________________________________________
//                      STAGE 5
//_______________________________________________________
assign fout_final= Sel_stage4? fout_stage4: (sign_stage4? fout_exp_neg:fout_stage4);
Multiplier Div1(
  .a(16'h3c00),      
  .b(fout_stage4),
  .mode(1),  
  .Result(fout_exp_neg)
);
//_______________________________________________________
//                      STAGE 6
//_______________________________________________________
//-------------Output Stage------------------------------

assign g_x= Sel_stage5? log_f:exp_f;

Adder Add1(
    .op(0),
    .A(direct_stage5), .B(fout_stage5),
    .S(log_f)
);

Multiplier Mul1(
  .a(direct_stage5),      
  .b(fout_stage5),
  .mode(0),  
  .Result(exp_f)
);
// Pipelining
always @(posedge clk ) begin
    //Stage 1
    Sel_stage1<=Sel;
    sign_stage1<=sign;
    direct_stage1<=direct;
    a_reg<=a;
    b_reg<=b;
    c_reg<=c;
    fin_reg<=fin;
    //Stage 2
    direct_stage2<=direct_stage1;
    Sel_stage2<=Sel_stage1;
    sign_stage2<=sign_stage1;
    //Stage 3
    direct_stage3<=direct_stage2;
    Sel_stage3<=Sel_stage2;
    sign_stage3<=sign_stage2;
    //Stage 4
    direct_stage4<=direct_stage3;
    Sel_stage4<=Sel_stage3;
    sign_stage4<=sign_stage3;
    fout_stage4<=fout;
    //Stage 5
    direct_stage5<=direct_stage4;
    Sel_stage5<=Sel_stage4;
    sign_stage5<=sign_stage4;
    fout_stage5<=fout_final;
end

endmodule