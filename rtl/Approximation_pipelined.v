
module ApproximationPipelined (
    output wire [15:0] fout,
    input wire [15:0] fin,
    input wire [15:0] a,b,c,
    input wire clk
);
    // This module calculates the polynomial fout=a(fin^2)+b(fin)+c in a three stage pipeline
    reg [15:0] bfin_reg , afin_reg , afin_sq_reg , bfinc_reg;// pipeline regs for calculation results
    reg [15:0] c_reg , fin_reg; // pipelining reg for passing c and fin
    wire [15:0] bfin , afin , afin_sq , bfinc;

    always @(posedge clk ) begin// pipelining 
    // stage 1
        bfin_reg <= bfin;
        afin_reg  <= afin;
        c_reg<=c;
        fin_reg<= fin;
    //stage 2
        bfinc_reg <= bfinc;
        afin_sq_reg<= afin_sq;
    end
    // stage 1 
    Multiplier mul1 (.a(fin),.b(b),.mode(0),.Result(bfin));
    Multiplier mul2 (.a(a),.b(fin),.mode(0),.Result(afin));
    
    //stage 2
    Multiplier mul3 (.a(afin_reg),.b(fin_reg),.mode(0),.Result(afin_sq));

    Adder Add1(.A(bfin_reg),.B(c_reg),.op(0),.S(bfinc));
    //stage 3
    Adder Add2(.A(bfinc_reg),.B(afin_sq_reg),.op(0),.S(fout));
    
endmodule