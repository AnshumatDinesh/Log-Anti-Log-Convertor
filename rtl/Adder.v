`timescale 1ns / 1ps

module Adder(
    input op,
    input [15:0] A, B,
    output reg [15:0] S
    );
    
    wire [15:0] se;
    wire enable, sa1, sb1, c1, co, so, So;
    wire [4:0] ex1, Eo;
    wire [14:0] ma1, mb1, m;
    wire [9:0] Mo;
        

//    wire sa, sb, c, co, so;
//    wire [4:0] e1;
//    wire [14:0] ma, mb, m;
    
    //exception handling
    Exceptions excep(.S(se), .en(enable),       //op
                    .A(A), .B(B), .op(op));     //ip
    
    //pre addition process to put max exponents, and Compare on A and B
    PreProcesssor AddPreperation(
        .A(A), .B(B),                           //ip
        .SA(sa1), .SB(sb1), .C(c1),             //op
        .Ex(ex1),                               //op
        .MA(ma1), .MB(mb1));                     //op
        
    // Adder stage
    Adder2 addd3(
        .M(m), .COut(co), .SOut(so),            // outputs
        .SA(sa1), .SB(sb1), .MA(ma1), .MB(mb1),     // inputs
        .op(op), .C(c1)
    );
    
    // Normalize stage
    Normalize2 normalisse3(
        .Eo(Eo), .Mo(Mo), .So(So),              // outputs directly assigned
        .Ei(ex1), .Mi(m), .Co(co), .Si(so)       // inputs
    );
    
    always@(*)
        begin
            if(enable)  S = {So, Eo, Mo};
            else        S = {se};
        end
    
    
endmodule

module Exceptions(S, en, A, B, op);

input [15:0] A, B;
input op;
output reg [15:0] S;
output reg en;
reg  [2:0] outA, outB;
reg  SA, SB;
reg [4:0] EA, EB;
reg [9:0] MA, MB;
parameter P0 = 3'b000;  //Zero
parameter P1 = 3'b001;  //Subnormal
parameter P2 = 3'b011;  //Normal
parameter P3 = 3'b100;  //Inf
parameter P4 = 3'b110;  //NaN
    
always @(*)
begin   
        SA = A[15];
        SB = B[15];
        EA = A[14:10];
        EB = B[14:10];
        MA = A[9:0];
        MB = B[9:0];
        
        
        //Input Coding for A
        if(~|EA==1 && ~|MA==1) outA = P0;               //A is 0
        else if (~|EA==1 && ~|MA==0) outA = P1;         //A is Subnormal
        else if (~&EA==0 && ~|MA==1) outA = P3;         //A is Inf
        else if (~&EA==0 && ~|MA==0) outA = P4;         //A is NaN
        else outA = P2;                                 //A is Normal
        
        
        //Input Coding for B
        if(~|EB==1 && ~|MB==1) outB = P0;               //B is 0
        else if (~|EB==1 && ~|MB==0) outB = P1;         //B is Subnormal
        else if (~&EB==0 && ~|MB==1) outB = P3;         //B is Inf
        else if (~&EB==0 && ~|MB==0) outB = P4;         //B is NaN
        else outB = P2;                                 //B is Normal
        
/* inputs are now coded*/

    // Generate outputs based on the coded inputs
    //Case1
    if (outA == P0) begin
        S[15] = op ^ SB;
        S[14:10] = EB;
        S[9:0] = MB;
        en = 0;  // Disable en when operated with zero
    end 
    //Case2
    else if (outB == P0) begin
        S[15] = SA;
        S[14:10] = EA;
        S[9:0] = MA;
        en = 0;  // Disable en when operated with zero
    end 
    //Case3
    else if (outA[0] == 1 && outB[2] == 1 && (outB[2] & outB[1] == 0)) begin
        S[15] = op ^ SB;
        S[14:10] = 5'b11111;
        S[9:0] = 10'd0;  
        en = 0;     // Disable en when S is Inf
    end 
    //Case4
    else if (outB[0] == 1 && outA[2] == 1 && (outA[2] & outA[1] == 0)) begin
        S[15] = SA;
        S[14:10] = 5'b11111;
        S[9:0] = 10'd0;  
        en = 0;     // Disable en when S is Inf
    end
    //Case5
    else if (outB == P3 && outA == P3) begin
        S[15] = 1'b1; 
        S[14:10] = 5'b11111;
        S[9:0] = (~(SA ^ SB ^ op)) ? 10'd0 : {1'b1,9'd0};  
        en = 0;     // Disable en when S is Inf or qNAN
    end
    //Case 6 and 7
    else if (outA == P4 || outB == P4) begin
        S[15] = 1'b1; 
        S[14:10] = 5'b11111;
        S[9:0] = {1'b1,9'd0};
        en = 0;     // Disable en when S is qNaN
    end
    //case 8
    else begin
        S = 16'd0;  // Default value for S
        en = 1;     // Enable signal for other cases
    end
    
end
endmodule
module PreProcesssor(
        input [15:0] A, B,
       // input en,
        output SA, SB, C,
        output [4:0] Ex,
        output [14:0] MA, MB);
        
//        wire [20:0] sa, sb, a0, b0, a1, b1, a2, b2, a21, b21, na, nb;
//        wire [1:0] s;
//        wire [14:0]  mas, mbs, man, mbn;
//        wire [4:0] es, enn;
//        wire sas, san, cs, sbs, sbn, cn;
        
//        Selector sel(.A(A), .B(B), .Anew(sa), .Bnew(sb), .SType(s), .en(en));
        
//        Demux1 dem(.A0(a0),.B0(b0), .A1(a1),.B1(b1), .A2(a2),.B2(b2),.Anew(sa), .Bnew(sb), .SType(s));
        
//        SubNormal_Prep snorm_prep(.Comp(cs), .SA(sas), .SB(sbs), .E0(es), .MA(mas), .MB(mbs),.A0(a0), .B0(b0));
        
//        MixToNormal mix2norm(.A21(a21), .B21(b21), .A2(a2), .B2(b2));
        
//        NormalMux norm_mux(.NA(na), .NB(nb), .SType(s), .A1(a1), .B1(b1), .A21(a21), .B21(b21));
        
        Preperation norm_prep3(.SA(SA), .SB(SB), .EMax(Ex), .MA(MA), .MB(MB), .Comp(C), .NA({A[15:10],1'b1,A[9:0],4'd0}), .NB({B[15:10],1'b1,B[9:0],4'd0}));
        
//        Prep_Mux prep_muxx(
//        .SAs(sas), .SBs(sbs), .SAn(san), .SBn(sbn), .Comps(cs), .Compn(cn),
//        .Es(es), .En(enn),
//        .MAs(mas), .MBs(mbs), .MAn(man), .MBn(mbn),
//        .SType(s),
//        .SAprep(SA), .SBprep(SB), .Compprep(C),
//        .Eprep(Ex),
//        .MAprep(MA), .MBprep(MB));
        
        
endmodule
module Adder2(
    output reg [14:0] M,          // Mantissa output
    output reg COut, SOut,        // Carry Out and Sign Out
    input SA, SB, op, C,          // Inputs for signs, operation type, and carry
    input [14:0] MA, MB           // Input mantissas
);
    
    wire [14:0] ma, mb;
    wire AorS, so;
    wire [14:0] as, a2;
    wire [16:0] Saux1;     // 16-bit BKA output (with carry)
    
    assign as = {15{AorS}};       // Replicate AorS to form 15-bit mask for 1's complement

    // Instantiate the Sign module
    Sign2 signOut2(
        .SOut(so),              // Assign so to the output from the Sign module
        .AorS(AorS), 
        .MAa(ma), 
        .MBb(mb),              // Outputs
        .SA(SA), 
        .SB(SB), 
        .op(op), 
        .C(C), 
        .MA(MA), 
        .MB(MB)                // Inputs
    );

    // Calculate B as mb XOR as (1's complement if AorS = 1)
    wire [14:0] B = mb ^ as;
    
    // 16-bit BKA for initial addition
    BKA adder12(
        .X({1'b0, ma}), 
        .Y({1'b0, B}),  // Use B here
        .Cin(AorS),      // Carry-in based on AorS
        .S(Saux1)        // Sum output, 17 bits
    );
    
    // Prepare a2 for potential 2's complement correction
    assign a2 = Saux1[14:0] ^ as;
    
    // Second 16-bit BKA for 2's complement correction
//    BKA adder22(
//        .X({1'b0, a2}), 
//        .Y(16'd0), 
//        .Cin(1'b1),      // Cin=1 for 2's complement adjustment
//        .S(Saux2)        // Sum output
//    );
    
    // Always block for M, COut, and SOut logic
    always @(*) begin
    
        M = Saux1[14:0];
//        // Assign M based on the computed results
//        if ((AorS & so) == 1)   
//            M = Saux2[14:0];  // Negative result
//        else                   
//            M = Saux1[14:0];  // Positive result

        // Carry Out Logic
//        if (((op ^ SB) ^ SA) == 1)
//            COut = 1'b0;      // No carry for subtraction
//        else
//            COut = Saux1[16]; // Carry-out from addition    *
        
        if(AorS)    COut = 1'b0;
        else        COut = Saux1[15];
        
        // Assign SOut based on the sign logic
        SOut = so;//(AorS ^ SA) ? 1'b1 : 1'b0; // Example: if AorS is set, SOut might be negative
    end
endmodule

module Normalize2(
Eo, Mo, So,
    Ei, Mi, Co, Si
    );
    
    //Mantissa in form say: ZX.YYYYYYYYYYYYYY   Z=Co; X=1/0
    
    input [4:0] Ei;
    input [14:0] Mi;
    input Co, Si;
    output reg [4:0] Eo;
    output reg [9:0] Mo;
    output reg So;
    
    reg [14:0] Maux;   //for storing the complete form of mantissa
    wire [10:0] Mround; //rounded mantissa
    wire [3:0] zeros;
    wire [14:0] M1, M2; // for shifer
    
    ZerosCount2 zc2(.Zcount(zeros), .SubMan(Mi));
    LogShifter left1 (.In(Mi), .S(Ei[3:0]), .Out(M1));
    LogShifter left2 (.In(Mi), .S(zeros), .Out(M2));
    Rounding2 round2(.Mout(Mround), .Min(Maux));
    
    always @(*)
    begin
        if (Co == 1)        //Z==1?
        begin
            Eo = Ei + 1;
            Maux = {1'b1, Mi[14:1]};
        end
        else if (Co == 0 && Mi[14] == 1)// Z==0 & X==1?
            begin
            Maux = Mi;    //1.YYYYY..
            if(Ei==5'd0)            //two subnormal numbers became normal numbers
                begin
                Eo = 5'd1;
                
                end
            else
                begin
                Eo = Ei;
               
                end
            end
        else                    // when subtraction happens
            begin
            if(zeros>Ei || zeros == 5'd15)      //There is no exponent left to handle the zeros     // 
                begin
                Eo = 5'd0;
                Maux = M1;      //shifting left till exponent zero
                end
            else                //There is few exponent to encorporate the zeros
                begin
                Eo = Ei - zeros;
                Maux = M2;      //shift left till 1 appears on MSB
                end
            end
    
        Mo = Mround[9:0];
        So = Si;
    end                               
endmodule
module Preperation(
    output reg SA, SB,
    output reg [4:0] EMax,
    output reg [14:0] MA, MB,
    output reg Comp,
    input [20:0] NA, NB
    );
    
    wire [14:0] MiniMan, ma, mb;
    wire [3:0] Sh;
    wire sa, sb, c;
    wire [4:0] em;
    
    ExpoCompare3 exp3(.NA(NA), .NB(NB), .SA(sa), .SB(sb), .EMax(em), .MMax(ma), .MMin(MiniMan), .ShiftControl(Sh), .Comp(c));
    RightShifter RS3(.MMin(MiniMan), .ShiftAmount(Sh), .ShiftedMMin(mb));
    
    
    always @(*)
    begin
    SA = sa;
    SB = sb;
    EMax = em;
    MA = ma;
    MB = mb;
    Comp = c;
    end
endmodule
module Sign2(
        SOut, AorS, MAa, MBb,   //outputs
        SA, SB, op, C, MA, MB   //inputs
    );
    
    input SA, SB, op, C;
    input [14:0] MA, MB;
    output reg AorS, SOut;
    output reg [14:0] MAa, MBb; 
    
    wire SBaux;
    assign SBaux = SB^op;
    
    always @(*)
        begin
        
            if(SA == SBaux) AorS=0; //if same signs, then add
            else            AorS=1; //else subtract
            
            MAa = MA;       
            MBb = MB;
            
        if(C)   
            begin
                SOut = SA;      //A>=B then Sign out is the sign of A
//                if ((SA == SBaux) || (SA == 0 && SBaux == 1))       //|A|+|B|; -|A|-|B|; |A|-|B| cases //second || logic changed
//                    begin
//                        MAa = MA;       //original A
//                        MBb = MB;       //Original B
//                    end
//                else                                              //|B|-|A|
//                    begin
//                        MAa = MB;     
//                        MBb = MA;       
//                    end
            end            
        else    
            begin
                SOut = SBaux;   //A<B -> it is SB^op
//                if ((SA == SBaux) || (SA == 0 && SBaux == 1))       //|A|+|B|; -|A|-|B|; |A|-|B| cases //second || logic changed
//                    begin
//                        MAa = MB;    //MB = Mantissa(A)    
//                        MBb = MA;      
//                    end
//                else
//                    begin
//                        MAa = MA;
//                        MBb = MB;
//                    end
            end
    end
endmodule
module BKA(X, Y, Cin, S);
output [16:0] S;
input Cin;
input [15:0] X, Y;
    
    wire [1:0] GP[15:0];
    // Generate block to instantiate 16 GenProp modules
    genvar i;
    generate
        for (i = 0; i < 16; i = i + 1) 
            begin : GenProp_Instances
        // Instantiate the GenProp module for each bit of X and Y
            GenProp GP_instance (
                .GP(GP[i]),   // Connect output GP to GP[i] wire
                .A(X[i]),     // Connect input A to X[i]
                .B(Y[i]) );      // Connect input B to Y[i]
            end
    endgenerate
    
    wire [1:0] GPab1[7:0];
    //Dot(GPab, GPa, GPb);
    //Stage 1
    Dot Dot10(.GPab(GPab1[0]), .GPa(GP[0]), .GPb(GP[1]));  //stage 1's 0tht Dot
    Dot Dot11(.GPab(GPab1[1]), .GPa(GP[2]), .GPb(GP[3]));  //stage 1's 1st Dot
    Dot Dot12(.GPab(GPab1[2]), .GPa(GP[4]), .GPb(GP[5]));  //stage 1's 2nd Dot
    Dot Dot13(.GPab(GPab1[3]), .GPa(GP[6]), .GPb(GP[7]));  //stage 1's 3rd Dot
    Dot Dot14(.GPab(GPab1[4]), .GPa(GP[8]), .GPb(GP[9]));  //stage 1's 4th Dot
    Dot Dot15(.GPab(GPab1[5]), .GPa(GP[10]), .GPb(GP[11]));  //stage 1's 5th Dot
    Dot Dot16(.GPab(GPab1[6]), .GPa(GP[12]), .GPb(GP[13]));  //stage 1's 6th Dot
    Dot Dot17(.GPab(GPab1[7]), .GPa(GP[14]), .GPb(GP[15]));  //stage 1's 7th Dot  
    
    //Stage 2 
    wire [1:0] GPab2[3:0];
    Dot Dot20(.GPab(GPab2[0]), .GPa(GPab1[0]), .GPb(GPab1[1]));  //stage 2's 0tht Dot
    Dot Dot21(.GPab(GPab2[1]), .GPa(GPab1[2]), .GPb(GPab1[3]));  //stage 2's 1st Dot
    Dot Dot22(.GPab(GPab2[2]), .GPa(GPab1[4]), .GPb(GPab1[5]));  //stage 2's 2nd Dot
    Dot Dot23(.GPab(GPab2[3]), .GPa(GPab1[6]), .GPb(GPab1[7]));  //stage 2's 3rd Dot
    
    //Stage 3 
    wire [1:0] GPab3[1:0];
    Dot Dot30(.GPab(GPab3[0]), .GPa(GPab2[0]), .GPb(GPab2[1]));  //stage 3's 0tht Dot
    Dot Dot31(.GPab(GPab3[1]), .GPa(GPab2[2]), .GPb(GPab2[3]));  //stage 3's 1st Dot
    
    //Stage 4
    wire [1:0] GPab4[1:0];
    Dot Dot40(.GPab(GPab4[0]), .GPa(GPab3[0]), .GPb(GPab2[2]));  //stage 4's 0tht Dot
    Dot Dot41(.GPab(GPab4[1]), .GPa(GPab3[0]), .GPb(GPab3[1]));  //stage 4's 1st Dot
    
    //Stage 5 
    wire [1:0] GPab5[2:0];
    Dot Dot50(.GPab(GPab5[0]), .GPa(GPab2[0]), .GPb(GPab1[2]));  //stage 5's 0tht Dot
    Dot Dot51(.GPab(GPab5[1]), .GPa(GPab3[0]), .GPb(GPab1[4]));  //stage 5's 1st Dot
    Dot Dot52(.GPab(GPab5[2]), .GPa(GPab4[0]), .GPb(GPab1[6]));  //stage 5's 2nd Dot

    //Stage 6
    wire [1:0] GPab6[6:0];
    Dot Dot60(.GPab(GPab6[0]), .GPa(GPab1[0]), .GPb(GP[2]));  //stage 6's 0tht Dot
    Dot Dot61(.GPab(GPab6[1]), .GPa(GPab2[0]), .GPb(GP[4]));  //stage 6's 1st Dot
    Dot Dot62(.GPab(GPab6[2]), .GPa(GPab5[0]), .GPb(GP[6]));  //stage 6's 2nd Dot
    Dot Dot63(.GPab(GPab6[3]), .GPa(GPab3[0]), .GPb(GP[8]));  //stage 6's 3rd Dot
    Dot Dot64(.GPab(GPab6[4]), .GPa(GPab5[1]), .GPb(GP[10]));  //stage 6's 4th Dot
    Dot Dot65(.GPab(GPab6[5]), .GPa(GPab4[0]), .GPb(GP[12]));  //stage 6's 5th Dot
    Dot Dot66(.GPab(GPab6[6]), .GPa(GPab5[2]), .GPb(GP[14]));  //stage 6's 6th Dot
    
    //carry bits
    wire [15:0] carry;
    assign carry = {(GPab4[1][1] | (GPab4[1][0] & Cin)),    (GPab6[6][1] | (GPab6[6][0]& Cin)),               //  
                    (GPab5[2][1] | (GPab5[2][0] & Cin)),    (GPab6[5][1] | (GPab6[5][0] & Cin)),
                    (GPab4[0][1] | (GPab4[0][0] & Cin)),    (GPab6[4][1] | (GPab6[4][0] & Cin)),
                    (GPab5[1][1] | (GPab5[1][0] & Cin)),    (GPab6[3][1] | (GPab6[3][0] & Cin)),
                    (GPab3[0][1] | (GPab3[0][0] & Cin)),    (GPab6[2][1] | (GPab6[2][0] & Cin)),
                    (GPab5[0][1] | (GPab5[0][0] & Cin)),    (GPab6[1][1] | (GPab6[1][0] & Cin)),
                    (GPab2[0][1] | (GPab2[0][0] & Cin)),    (GPab6[0][1] | (GPab6[0][0] & Cin)),
                    (GPab1[0][1] | (GPab1[0][0] & Cin)),    (GP[0][1] | (GP[0][0] & Cin))};
     
    wire [16:0] sum;
    assign sum = {  carry[15],
                    (GP[15][0] ^ carry[14]),    (GP[14][0] ^ carry[13]),    (GP[13][0] ^ carry[12]),
                    (GP[12][0] ^ carry[11]),    (GP[11][0] ^ carry[10]),    (GP[10][0] ^ carry[9]),
                    (GP[9][0] ^ carry[8]),      (GP[8][0] ^ carry[7]),      (GP[7][0] ^ carry[6]),
                    (GP[6][0] ^ carry[5]),      (GP[5][0] ^ carry[4]),      (GP[4][0] ^ carry[3]),
                    (GP[3][0] ^ carry[2]),      (GP[2][0] ^ carry[1]),      (GP[1][0] ^ carry[0]),
                    (GP[0][0] ^ Cin)    };
                    
    assign S = sum;
    
    //$display (GPab6[6][1]);
    
endmodule
module ZerosCount2(Zcount, SubMan);
input [14:0] SubMan;        //Mantissa, with implicit bit
output reg [3:0] Zcount;        // to save no. of leading zeros in start of Mantissa of Bsubnorm.. 

always @(*)
    begin
        Zcount = 4'd0;
        if (SubMan[14] == 1'b1) 
            Zcount = 5'd0;  // 0 leading zero
        else if (SubMan[13] == 1'b1) 
            Zcount = 5'd1;  // 1 leading zero
        else if (SubMan[12] == 1'b1) 
            Zcount = 5'd2;  // 2 leading zero
        else if (SubMan[11] == 1'b1)
            Zcount = 5'd3;  // 3 leading zeros
        else if (SubMan[10] == 1'b1)
            Zcount = 5'd4;  // 4 leading zeros
        else if (SubMan[9] == 1'b1)
            Zcount = 5'd5;  // 5 leading zeros
        else if (SubMan[8] == 1'b1)
            Zcount = 5'd6;  // 6 leading zeros
        else if (SubMan[7] == 1'b1)
            Zcount = 5'd7;  // 7 leading zeros
        else if (SubMan[6] == 1'b1)
            Zcount = 5'd8;  // 8 leading zeros
        else if (SubMan[5] == 1'b1)
            Zcount = 5'd9;  // 9 leading zeros
        else if (SubMan[4] == 1'b1)
            Zcount = 5'd10; // 10 leading zeros
        else if (SubMan[3] == 1'b1)
            Zcount = 5'd11; // 11 leading zeros
        else if (SubMan[2] == 1'b1)
            Zcount = 5'd12; // 12 leading zeros
        else if (SubMan[1] == 1'b1)
            Zcount = 5'd13; // 13 leading zeros
        else if (SubMan[0] == 1'b1)
            Zcount = 5'd14; // 14 leading zeros
        else if (SubMan == 15'd0)
            Zcount = 5'd15; // 15 leading zeros
        else
            Zcount = 4'd0;
            
end

endmodule
module Rounding2(Mout, Min);

    input [14:0] Min;
    output reg [10:0] Mout;
 
    
    wire [16:0] Saux;
    wire ms, mp1;
    assign ms = |Min[2:0];    //sticky bit
    assign mp = Min[3];        //rounding bit
    assign mp1= Min[4];        //initial lsb       
    
    BKA adder32(.X({1'b0,Min}), .Y(16'd0), .Cin(1'b1), .S(Saux));
    
    always @(*)
        begin
            //Implementing round ties to even.
            if (mp==1'b0)    begin Mout = Min[14:4]; end   
            else 
                begin
                if(ms == 1'b1)  begin Mout = Saux[14:4];  end        
                else
                    begin if (mp1 == 1'b1)  begin Mout = Saux[14:4];  end
                    else begin Mout = Min[14:4]; end
                    end
                end
                
        end
        
endmodule
module Mux21(Z, A, B, S);
    input A, B, S;
    output Z;

    assign Z = S ? B : A;  // If S is 1, Z = B; otherwise, Z = A

endmodule
module LogShifter(  output [14:0] Out, 
                    input [14:0] In, 
                    input [3:0] S);
    
    wire [14:0] stage1, stage2, stage3, stage4;

    // Stage 0: Shift Left by 1 if S[0] is set
    generate
        genvar i;
        for (i = 1; i < 15; i = i + 1) begin : stage0_loop
            Mux21 mux1(stage1[i], In[i], In[i-1], S[0]);
        end
        Mux21 mux1_last(stage1[0], In[0], 1'b0, S[0]); // For the lsb
    endgenerate

    // Stage 1: Shift Left by 2 if S[1] is set
    generate
        for (i = 2; i < 15; i = i + 1) begin : stage1_loop
            Mux21 mux2(stage2[i], stage1[i], stage1[i-2], S[1]);
        end
        Mux21 mux2_last1(stage2[1], stage1[1], 1'b0, S[1]); // for bit 1
        Mux21 mux2_last2(stage2[0], stage1[0], 1'b0, S[1]); // for lsb
    endgenerate

    // Stage 2: Shift Left by 4 if S[2] is set
    generate
        for (i = 4; i < 15; i = i + 1) begin : stage2_loop
            Mux21 mux3(stage3[i], stage2[i], stage2[i-4], S[2]);
        end
        Mux21 mux3_last1(stage3[3], stage2[3], 1'b0, S[2]); // Bit position 3
        Mux21 mux3_last2(stage3[2], stage2[2], 1'b0, S[2]); // Bit position 2
        Mux21 mux3_last3(stage3[1], stage2[1], 1'b0, S[2]); // for bit 1
        Mux21 mux3_last4(stage3[0], stage2[0], 1'b0, S[2]); // for lsb
    endgenerate

    // Stage 3: Shift Left by 8 if S[3] is set
    generate
        for (i = 8; i < 15; i = i + 1) begin : stage3_loop
            Mux21 mux4(stage4[i], stage3[i], stage3[i-8], S[3]);
        end
        Mux21 mux4_last1(stage4[7], stage3[7], 1'b0, S[3]);  // Bit position 7
        Mux21 mux4_last2(stage4[6], stage3[6], 1'b0, S[3]);  // Bit position 6
        Mux21 mux4_last3(stage4[5], stage3[5], 1'b0, S[3]);  // Bit position 5
        Mux21 mux4_last4(stage4[4], stage3[4], 1'b0, S[3]); // Bit position 4
        Mux21 mux4_last5(stage4[3], stage3[3], 1'b0, S[3]); // Bit position 3
        Mux21 mux4_last6(stage4[2], stage3[2], 1'b0, S[3]); // Bit position 2
        Mux21 mux4_last7(stage4[1], stage3[1], 1'b0, S[3]); // Bit position 1
        Mux21 mux4_last8(stage4[0], stage3[0], 1'b0, S[3]); // for lsb
    endgenerate

    // Final output is the result from the last stage
    assign Out = stage4;

endmodule
module GenProp(GP, A, B);
    output reg [1:0] GP;
    input A, B;
    
    always @(*)
        begin
        GP[1] = A & B;  //G
        GP[0] = A ^ B;  //P
        end
        
endmodule
module Dot(GPab, GPa, GPb);
output reg [1:0] GPab;                          //Ga:b Pa:b
input [1:0] GPa, GPb;                           //Ga Pa; Gb Pb

always @(*)
    begin
        GPab[1] = GPb[1] | (GPa[1] & GPb[0]) ;  //Ga:b
        GPab[0] = GPa[0] & GPb[0];              //Pa:b
    end
      
endmodule

module ExpoCompare3( output reg SA, SB,              //sign of  A and B
                    output reg [4:0] EMax,          //Max mantissa out of A and B
                    output reg [14:0]MMax, MMin,    //Min and max mantissa
                    output reg [3:0] ShiftControl,  //# Shift req to make expo equal
                    output reg Comp,                //1 if Ea>Eb or flag = 1; 0 if E1<Eb; else compare mantissa when both expo are equal.
                    input [20:0] NA, NB);           

    // Internal signals
    wire [4:0] EA, EB;
    wire [14:0] MA, MB;
    //wire flag;
    reg [4:0] diff;

    // Assign inputs
    assign EA = NA[19:15];
    assign EB = NB[19:15];
    assign MA = NA[14:0];
    assign MB = NB[14:0];
    //assign flag = NB[0];


    always @(*) begin
        // Sign assignments
        SA = NA[20];
        SB = NB[20];
        
        // Exponent comparison
        if (EA > EB)
            Comp = 1'b1;
        else if (EA < EB)
            Comp = 1'b0;
        else
            Comp = (MA >= MB) ? 1'b1 : 1'b0;  // When EA == EB, compare mantissa

        // Set max exponent
        if (Comp == 1'b1)
            EMax = EA;
        else
            EMax = EB;

        // Determine difference based on conditions
            diff = (Comp) ? (EA - EB) : (EB - EA);

        // Set ShiftControl based on the difference
        if (diff <= 4'd14)
            ShiftControl = diff[3:0];
        else
            ShiftControl = 4'd15;  // Max shift is 15 bits

        // Mantissa comparison: Assign max and min mantissa
        if (Comp == 1'b1) begin
            MMax = MA;
            MMin = MB;
        end else begin
            MMax = MB;
            MMin = MA;
        end
    end
    
endmodule
module RightShifter (   
    input [14:0] MMin,      
    input [3:0] ShiftAmount, // number of right shift
    output [14:0] ShiftedMMin 
);

    wire [14:0] reversedIn, reversedOut;

    // reversed input bits 
    assign reversedIn = {MMin[0], MMin[1], MMin[2], MMin[3], MMin[4], 
                         MMin[5], MMin[6], MMin[7], MMin[8], MMin[9], 
                         MMin[10], MMin[11], MMin[12], MMin[13], MMin[14]};
    
    //logshifter with rev input
    LogShifter ShiftR (
        .Out(reversedOut),    // Shifted (reversed) output
        .In(reversedIn),      // Reversed input
        .S(ShiftAmount)       // Shift amount
    );
    
    // Reverse the output bits to get the right-shifted result
    assign ShiftedMMin = {reversedOut[0], reversedOut[1], reversedOut[2], reversedOut[3], reversedOut[4], 
                          reversedOut[5], reversedOut[6], reversedOut[7], reversedOut[8], reversedOut[9], 
                          reversedOut[10], reversedOut[11], reversedOut[12], reversedOut[13], reversedOut[14]};
    
endmodule