`timescale 1ns / 1ps
module FR_first (
    input wire FA_input,
    input wire XOR_input,
    input and_in1, and_in2,
    input wire mode,    // mode = 0: AND path, mode = 1: Full Adder path
    output wire S,       // Final output
    output wire Cout     // Carry-out from Full Adder
);

    wire and_out, xor_out, sum_FA;

    // AND gate: used in mode 0
    assign and_out = and_in1 & and_in2;

    // XOR gate for input to FA
    assign xor_out = mode ^ XOR_input;

    // Full Adder: A0 + xor_out + mode
    full_adder FA1 (
        .a(FA_input),
        .b(xor_out),
        .cin(mode),
        .sum(sum_FA),
        .cout(Cout)
    );

    // MUX: select between AND and FA result
    assign S = (mode == 1'b0) ? and_out : sum_FA;

endmodule

// Full Adder Module
module full_adder (
    input wire a, b, cin,
    output wire sum, cout
);
    assign sum  = a ^ b ^ cin;
    assign cout = (a & b) | (b & cin) | (a & cin);
endmodule


module FR_unit (
    input wire and1_in1,         // Corresponds to A1
    input wire and1_in2, and2_input,        // Corresponds to B9
    input wire mux1_alt_input, mux2_alt_input,    // Corresponds to A10

    input wire or_input,         // Corresponds to A0

    input wire mode,             // Control: 0 = Mul, 1 = Div
    input wire Cin,              // Carry input to Full Adder

    output wire S,
    output wire Cout
);

    wire and1_out, or_out, and2_out;
    wire mux1_out, mux2_out, xor_out;

    // First AND gate
    assign and1_out = and1_in1 & and1_in2;

    // OR gate
    assign or_out = mode | or_input;

    // Second AND gate
    assign and2_out = or_out & and2_input;

    // MUX1: selects between and1_out and mux1_alt_input
    assign mux1_out = (mode == 1'b0) ? and1_out : mux1_alt_input;

    // MUX2: selects between and2_out and mux2_alt_input
    assign mux2_out = (mode == 1'b0) ? and2_out : mux2_alt_input;

    // XOR gate
    assign xor_out = mode ^ mux2_out;

    // Full Adder
    full_adder FA2 (
        .a(mux1_out),
        .b(xor_out),
        .cin(Cin),
        .sum(S),
        .cout(Cout)
    );

endmodule



module FR_last (
    input wire and_in1,
    input wire and_in2,
    input wire mode,   // 0 = use constant 1, 1 = use A1 & B10
    input wire Cin,    // Carry input to Full Adder
    output wire S,     // Sum output
    output wire Cout   // Carry output
);

    wire and_out;
    wire mux_out;

    // AND gate
    assign and_out = and_in1 & and_in2;

    // MUX: mode = 1 -> select constant 1, ctrl = 0 -> select AND output
    assign mux_out = (mode == 1'b0) ? and_out : 1'b1;

    // Full Adder: A = mux_out, B = 0
    full_adder FA3 (
        .a(mux_out),
        .b(1'b0),
        .cin(Cin),
        .sum(S),
        .cout(Cout)
    );

endmodule


module NR_unit (
    input wire mode,
    input wire OR_input,
    input wire AND_input,
    input wire FA_input,
    input wire Prev_Cout,
    input wire Cin,
    output wire S,
    output wire Cout
);

    wire or_out, and1_out, and2_out, xor_out;

    // Top OR gate: mode OR OR_input
    assign or_out = mode | OR_input;

    // Middle AND gates
    assign and1_out = mode & Prev_Cout;
    assign and2_out = AND_input & or_out;

    // Bottom XOR gate
    assign xor_out = and1_out ^ and2_out;

    // Full Adder instantiation
    full_adder FA4 (
        .a(FA_input),
        .b(xor_out),
        .cin(Cin),
        .sum(S),
        .cout(Cout)
    );

endmodule


module AS (
    input  A, B,
    input Cin, // mode = 0 for addition, mode = 1 for subtraction
  input Prev_Cout,
    output S,
    output Cout // Carry or Borrow output
);
    
    wire B_xor; // XOR B with mode to get two's complement when mode=1
    
    assign B_xor = B ^ Prev_Cout; // If mode=1, B is complemented (Two's complement technique)
    assign {Cout, S} = A + B_xor + Cin; // Perform addition with carry-in as mode
    
endmodule 


module TopModule(
  //input clk,                     //  Add clock for pipelining
  input [11:0] A, B,
  input mode,
  output [11:0] S,
  output Q
);

  wire C0, C1, C2, C4, C5;
  wire C3, C7;
  wire C6, C8, C9, C10;

  wire [11:0] S_int;




  // AS instances
FR_first aas_inst0 (.mode(mode), .FA_input(A[0]), .and_in1(A[0]), .and_in2(B[0]), .XOR_input(B[0]), .S(S_int[0]), .Cout(C0));
FR_unit aas_inst1 (.mode(mode), .and1_in1(A[1]), .and1_in2(B[0]), .and2_input(B[1]), .mux1_alt_input(A[1]), .mux2_alt_input(B[1]), .or_input(A[0]), .Cin(C0), .S(S_int[1]), .Cout(C1));
FR_unit aas_inst2 (.mode(mode), .and1_in1(A[1]), .and1_in2(B[1]), .and2_input(B[2]), .mux1_alt_input(A[2]), .mux2_alt_input(B[2]), .or_input(A[0]), .Cin(C1), .S(S_int[2]), .Cout(C2));
FR_unit aas_inst3 (.mode(mode), .and1_in1(A[1]), .and1_in2(B[2]), .and2_input(B[3]), .mux1_alt_input(A[3]), .mux2_alt_input(B[3]), .or_input(A[0]), .Cin(C2), .S(S_int[3]), .Cout(C3));




FR_unit aas_inst4 (.mode(mode), .and1_in1(A[1]), .and1_in2(B[3]), .and2_input(B[4]), .mux1_alt_input(A[4]), .mux2_alt_input(B[4]), .or_input(A[0]), .Cin(C3), .S(S_int[4]), .Cout(C4));
FR_unit aas_inst5 (.mode(mode), .and1_in1(A[1]), .and1_in2(B[4]), .and2_input(B[5]), .mux1_alt_input(A[5]), .mux2_alt_input(B[5]), .or_input(A[0]), .Cin(C4), .S(S_int[5]), .Cout(C5));
FR_unit aas_inst6 (.mode(mode), .and1_in1(A[1]), .and1_in2(B[5]), .and2_input(B[6]), .mux1_alt_input(A[6]), .mux2_alt_input(B[6]), .or_input(A[0]), .Cin(C5), .S(S_int[6]), .Cout(C6));
FR_unit aas_inst7 (.mode(mode), .and1_in1(A[1]), .and1_in2(B[6]), .and2_input(B[7]), .mux1_alt_input(A[7]), .mux2_alt_input(B[7]), .or_input(A[0]), .Cin(C6), .S(S_int[7]), .Cout(C7));



FR_unit aas_inst8 (.mode(mode), .and1_in1(A[1]), .and1_in2(B[7]), .and2_input(B[8]), .mux1_alt_input(A[8]), .mux2_alt_input(B[8]), .or_input(A[0]), .Cin(C7), .S(S_int[8]), .Cout(C8));
FR_unit aas_inst9 (.mode(mode), .and1_in1(A[1]), .and1_in2(B[8]), .and2_input(B[9]), .mux1_alt_input(A[9]), .mux2_alt_input(B[9]), .or_input(A[0]), .Cin(C8), .S(S_int[9]), .Cout(C9));
FR_unit aas_inst10 (.mode(mode), .and1_in1(A[1]), .and1_in2(B[9]), .and2_input(B[10]), .mux1_alt_input(A[10]), .mux2_alt_input(B[10]), .or_input(A[0]), .Cin(C9), .S(S_int[10]), .Cout(C10));
FR_last aas_inst11 (.mode(mode), .and_in1(A[1]), .and_in2(B[10]), .Cin(C10), .S(S_int[11]), .Cout(Q));



  // Output assignments
  assign S[11:0]  = S_int[11:0];


endmodule



module BotModule(
  //input clk,                     //  Add clock for pipelining
  input [11:0] A, B,
  input mode, OR_input, Prev_Cout,j,
  input [11:0] FA_input,
  output [11:0] S,
  output Q, k
);

  wire C0, C1, C2, C4, C5;
  wire C3, C7;
  wire C6, C8, C9, C10;

  wire [11:0] S_int;





  NR_unit as_iinst0 (.mode(mode), .FA_input(FA_input[0]), .OR_input(OR_input), .Prev_Cout(Prev_Cout), .AND_input(B[0]), .Cin(Prev_Cout), .S(S_int[0]), .Cout(C0)); 
  NR_unit as_iinst1 (.mode(mode), .FA_input(FA_input[1]), .OR_input(OR_input), .Prev_Cout(Prev_Cout), .AND_input(B[1]), .Cin(C0), .S(S_int[1]), .Cout(C1));
  NR_unit as_iinst2 (.mode(mode), .FA_input(FA_input[2]), .OR_input(OR_input), .Prev_Cout(Prev_Cout), .AND_input(B[2]), .Cin(C1), .S(S_int[2]), .Cout(C2));
  NR_unit as_iinst3 (.mode(mode), .FA_input(FA_input[3]), .OR_input(OR_input), .Prev_Cout(Prev_Cout), .AND_input(B[3]), .Cin(C2), .S(S_int[3]), .Cout(C3));



  NR_unit as_iinst4 (.mode(mode), .FA_input(FA_input[4]), .OR_input(OR_input), .Prev_Cout(Prev_Cout), .AND_input(B[4]), .Cin(C3), .S(S_int[4]), .Cout(C4)); 
  NR_unit as_iinst5 (.mode(mode), .FA_input(FA_input[5]), .OR_input(OR_input), .Prev_Cout(Prev_Cout), .AND_input(B[5]), .Cin(C4), .S(S_int[5]), .Cout(C5));
  NR_unit as_iinst6 (.mode(mode), .FA_input(FA_input[6]), .OR_input(OR_input), .Prev_Cout(Prev_Cout), .AND_input(B[6]), .Cin(C5), .S(S_int[6]), .Cout(C6));
  NR_unit as_iinst7 (.mode(mode), .FA_input(FA_input[7]), .OR_input(OR_input), .Prev_Cout(Prev_Cout), .AND_input(B[7]), .Cin(C6), .S(S_int[7]), .Cout(C7));



  NR_unit as_iinst8 (.mode(mode), .FA_input(FA_input[8]), .OR_input(OR_input), .Prev_Cout(Prev_Cout), .AND_input(B[8]), .Cin(C7), .S(S_int[8]), .Cout(C8)); 
  NR_unit as_iinst9 (.mode(mode), .FA_input(FA_input[9]), .OR_input(OR_input), .Prev_Cout(Prev_Cout), .AND_input(B[9]), .Cin(C8), .S(S_int[9]), .Cout(C9));
  NR_unit as_iinst10 (.mode(mode), .FA_input(FA_input[10]), .OR_input(OR_input), .Prev_Cout(Prev_Cout), .AND_input(B[10]), .Cin(C9), .S(S_int[10]), .Cout(C10));
  AS as_iinst11(.Prev_Cout(Prev_Cout), .A(j), .B(B[11]), .Cin(C10), .S(S_int[11]), .Cout(Q));
  

  // Output assignments
  assign S[11:0]  = S_int[11:0];
  assign k = C10;
  

endmodule

module last2rows(
  //input clk,                     //  Add clock for pipelining
  input [11:0] A, B,
  input Prev_Cout,
  output [11:0] S,
  output Q
);

  wire C0, C1, C2, C4, C5;
  wire C3, C7;
  wire C6, C8, C9, C10;

  wire [11:0] S_int;


  // AS instances
  AS as_instt0 (.A(A[0]), .B(B[0]), .Cin(Prev_Cout), .S(S_int[0]), .Cout(C0), .Prev_Cout(Prev_Cout));
  AS as_instt1 (.A(A[1]), .B(B[1]), .Cin(C0), .S(S_int[1]), .Cout(C1), .Prev_Cout(Prev_Cout));
  AS as_instt2 (.A(A[2]), .B(B[2]), .Cin(C1), .S(S_int[2]), .Cout(C2), .Prev_Cout(Prev_Cout));
  AS as_instt3 (.A(A[3]), .B(B[3]), .Cin(C2), .S(S_int[3]), .Cout(C3), .Prev_Cout(Prev_Cout));

 
  AS as_instt4 (.A(A[4]), .B(B[4]), .Cin(C3), .S(S_int[4]), .Cout(C4), .Prev_Cout(Prev_Cout));
  AS as_instt5 (.A(A[5]), .B(B[5]), .Cin(C4), .S(S_int[5]), .Cout(C5), .Prev_Cout(Prev_Cout)); 
  AS as_instt6 (.A(A[6]), .B(B[6]), .Cin(C5), .S(S_int[6]), .Cout(C6), .Prev_Cout(Prev_Cout));
  AS as_instt7 (.A(A[7]), .B(B[7]), .Cin(C6), .S(S_int[7]), .Cout(C7), .Prev_Cout(Prev_Cout));

  
  AS as_instt8 (.A(A[8]), .B(B[8]), .Cin(C7), .S(S_int[8]), .Cout(C8), .Prev_Cout(Prev_Cout));
  AS as_instt9 (.A(A[9]), .B(B[9]), .Cin(C8), .S(S_int[9]), .Cout(C9), .Prev_Cout(Prev_Cout));
  AS as_instt10(.A(A[10]), .B(B[10]), .Cin(C9), .S(S_int[10]), .Cout(C10), .Prev_Cout(Prev_Cout));
  AS as_instt11(.A(A[11]), .B(B[11]), .Cin(C10), .S(S_int[11]), .Cout(Q), .Prev_Cout(Prev_Cout));

  // Output assignments
  assign S[11:0]  = S_int[11:0];

endmodule


module MultiTopModule(
  //input clk,
  input [11:0] A,
  input [11:0] B,
  input mode,
  output [11:0] F,
  output carry
);

  wire [11:0] S1, S2, S3, S4, S5, S6, S7, S8, S9, S10, S11, S12, S13;
  wire [11:0] T1, T2, T3, T4, T5, T6, T7, T8, T9, T10, T11, T12;
  wire k1, k2, k3, k4, k5, k6, k7, k8, k9;
  wire [12:0] Q_wire;
  wire [21:0] p;



  // Stage 0
  TopModule top_inst0(.A(A), .B(B), .mode(mode), .S(S1), .Q(Q_wire[12]));
  assign T1 = (mode) ? (S1 << 1) : {Q_wire[12], S1[11:2]}; 

  // Stage 1
  BotModule top_inst1(.OR_input(A[2]), .j(T1[11]), .FA_input(T1), .Prev_Cout(Q_wire[12]), .A(A), .B(B), .mode(mode), .S(S2), .Q(Q_wire[11]), .k(k1));
  assign T2  = (mode) ? (S2  << 1) : {k1,  S2[10:1]};

  // Stage 2
  BotModule top_inst2(.OR_input(A[3]), .j(T2[11]), .FA_input(T2), .Prev_Cout(Q_wire[11]), .A(A),  .B(B), .mode(mode), .S(S3), .Q(Q_wire[10]), .k(k2));
   assign T3  = (mode) ? (S3  << 1) : {k2,  S3[10:1]}; 

  // Stage 3
  BotModule top_inst3(.OR_input(A[4]), .j(T3[11]), .FA_input(T3), .Prev_Cout(Q_wire[10]), .A(A),  .B(B), .mode(mode), .S(S4), .Q(Q_wire[9]), .k(k3));
  assign T4  = (mode) ? (S4  << 1) : {k3,  S4[10:1]}; 

  // Stage 4
  BotModule top_inst4(.OR_input(A[5]), .j(T4[11]), .FA_input(T4), .Prev_Cout(Q_wire[9]), .A(A),  .B(B), .mode(mode), .S(S5), .Q(Q_wire[8]), .k(k4));
  assign T5  = (mode) ? (S5  << 1) : {k4,  S5[10:1]};

  // Stage 5
  BotModule top_inst5(.OR_input(A[6]), .j(T5[11]), .FA_input(T5), .Prev_Cout(Q_wire[8]), .A(A),  .B(B), .mode(mode), .S(S6), .Q(Q_wire[7]), .k(k5));
  assign T6  = (mode) ? (S6  << 1) : {k5,  S6[10:1]};

  // Stage 6
  BotModule top_inst6(.OR_input(A[7]), .j(T6[11]), .FA_input(T6), .Prev_Cout(Q_wire[7]), .A(A),  .B(B), .mode(mode), .S(S7), .Q(Q_wire[6]), .k(k6));
   assign T7  = (mode) ? (S7  << 1) : {k6,  S7[10:1]};

  // Stage 7
  BotModule top_inst7(.OR_input(A[8]), .j(T7[11]), .FA_input(T7), .Prev_Cout(Q_wire[6]), .A(A),  .B(B), .mode(mode), .S(S8), .Q(Q_wire[5]), .k(k7));
  assign T8  = (mode) ? (S8  << 1) : {k7,  S8[10:1]};

  // Stage 8
  BotModule top_inst8(.OR_input(A[9]), .j(T8[11]), .FA_input(T8), .Prev_Cout(Q_wire[5]), .A(A),  .B(B), .mode(mode), .S(S9), .Q(Q_wire[4]), .k(k8));
  assign T9  = (mode) ? (S9  << 1) : {k8,  S9[10:1]}; 

  // Stage 9
  BotModule top_inst9(.OR_input(A[10]), .j(T9[11]), .FA_input(T9), .Prev_Cout(Q_wire[4]), .A(A),  .B(B), .mode(mode), .S(S10), .Q(Q_wire[3]), .k(k9));
  assign T10 = (mode) ? (S10 << 1) : {k9,  S10[10:1]}; 

  // Stage 10
  last2rows top_inst11(.A(T10), .B(B), .Prev_Cout(Q_wire[3]), .S(S11), .Q(Q_wire[2]));

  assign T11 = S11 << 1; 

  // Stage 11
  last2rows top_inst12(.A(T11), .B(B), .Prev_Cout(Q_wire[2]), .S(S12), .Q(Q_wire[1]));
  

  assign T12 = S12 << 1;

  // Stage 12 (Final Stage)
  last2rows top_inst13(.A(T12), .B(B), .Prev_Cout(Q_wire[1]), .S(S13), .Q(Q_wire[0]));
  
  assign p = k9? {k9, S10[10:0], S9[0], S8[0], S7[0], S6[0], S5[0], S4[0], S3[0], S2[0], S1[1:0]} : {S10[10:0], S9[0], S8[0], S7[0], S6[0], S5[0], S4[0], S3[0], S2[0], S1[1:0], 1'b0};
  
  assign carry = k9? 1'b1:1'b0;
  assign F = mode? ((A < B)?{1'b0, Q_wire[11:1]} + Q_wire[0] :{1'b0,Q_wire[12:2]} + Q_wire[1]): (p[21:11] + p[10]);
 
endmodule


module left_shift_check ( //input clk,
    input  [11:0] A,         // 12-bit input
    output reg [3:0] exp_dec // 4-bit output for shift count
);

    reg [11:0] temp_A;

    always @(*) begin
        temp_A = A; // Store A in temp variable
        
        case (1'b1)  // Case statement to check first occurrence of '1'
            temp_A[9]:  exp_dec = 4'd0;
            temp_A[8]:  exp_dec = 4'd1;
            temp_A[7]:  exp_dec = 4'd2;
            temp_A[6]:  exp_dec = 4'd3;
            temp_A[5]:  exp_dec = 4'd4;
            temp_A[4]:  exp_dec = 4'd5;
            temp_A[3]:  exp_dec = 4'd6;
            temp_A[2]:  exp_dec = 4'd7;
            temp_A[1]:  exp_dec = 4'd8;
            temp_A[0]:  exp_dec = 4'd9;
            default:    exp_dec = 4'd10; // If no '1' is found
        endcase
    end

endmodule



module Multiplier (
  //input clk,
  input [15:0] a,      // First 16-bit floating-point number
  input [15:0] b,
  input mode,  // Second 16-bit floating-point number
  output reg [15:0] Result  // Result of division
);

  reg sign_result;
  reg [5:0] exp_diff;        // Exponent difference with bias
  reg [9:0] MANTQ;           // Mantissa quotient

  // Special case checks
  wire zero_a = (a == 16'h0);
  wire zero_b = (b == 16'h0);
  wire inf_a  = (a[14:10] == 5'b11111) && (a[9:0] == 10'h0);
  wire inf_b  = (b[14:10] == 5'b11111) && (b[9:0] == 10'h0);
  wire nan_a  = (a[14:10] == 5'b11111) && (a[9:0] != 10'h0);
  wire nan_b  = (b[14:10] == 5'b11111) && (b[9:0] != 10'h0);

  
  reg [11:0] A, B;
  reg [11:0] mA, mB;
  wire [11:0] F;
  wire carry;
  wire [3:0] dec_A, dec_B;
  reg [3:0] exp_dec_A, exp_dec_B;

  // Left normalization logic
  always @(*) begin
    if (a[14:10] == 0 && a[9:0] != 0)
      mA = {2'b00, a[9:0]};
    else begin
      A = {2'b01, a[9:0]};
      exp_dec_A = 0;
    end

    if (b[14:10] == 0 && b[9:0] != 0)
      mB = {2'b00, b[9:0]};
    else begin
      B = {2'b01, b[9:0]};
      exp_dec_B = 0;
    end
  end

  // Normalize subnormal mantissas
  left_shift_check snA (
    .A(mA), 
    .exp_dec(dec_A)
  );

  left_shift_check snB (
    .A(mB), 
    .exp_dec(dec_B)
  );

  always @(*) begin
    if (a[14:10] == 0 && a[9:0] != 0) begin
      A = mA << (dec_A + 1);
      exp_dec_A = dec_A;
    end

    if (b[14:10] == 0 && b[9:0] != 0) begin
      B = mB << (dec_B + 1);
      exp_dec_B = dec_B;
    end
  end

  // Pipelined divider
  MultiTopModule fpdiv (
    //.clk(clk),
    .A(A),
    .B(B),
    .mode(mode),
    .F(F),
    .carry(carry)
  );

  // Final result construction with clocked output
  always @(*) begin
    MANTQ = F[9:0];

    if (nan_a || nan_b)
      Result = {1'b1, 5'b11111, 10'h100}; // NaN
    else if (zero_a && zero_b)
      Result = {1'b1, 5'b11111, 10'h100}; // NaN
    else if (zero_a)
      Result = 16'h0;
    else if (zero_b)
      Result = {1'b1, 5'b11111, 10'h0};   // Inf
    else if (inf_a && inf_b)
      Result = {1'b1, 5'b11111, 10'h100}; // NaN
    else if (inf_a)
      Result = {1'b1, 5'b11111, 10'h0};   // Inf
    else if (inf_b)
      Result = 16'h0;
    else begin
      sign_result = a[15] ^ b[15];

      // Exponent calculation with bias (15)
      if(mode) begin
      exp_diff = a[14:10] - exp_dec_A - b[14:10] + exp_dec_B + 5'd15;
      if (A<B) begin
        exp_diff = exp_diff - 1;
        end

      end

      else begin
      exp_diff = a[14:10] - exp_dec_A + b[14:10] - exp_dec_B - 5'd15 + carry;

      end

      
      if (exp_diff[5] == 1) // underflow (negative exponent)
        Result = 16'h0;
      else
        Result = {sign_result, exp_diff[4:0], MANTQ};
    end
  end

endmodule