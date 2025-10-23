module Approximation (
    output wire [15:0] fout,
    input wire [15:0] fin,
    input wire [15:0] a,b,c
);
    // This module calculates the polynomial fout=a(fin^2)+b(fin)+c
    wire [15:0] bfin , fin_sq , afin_sq , bfinc;
    
    Multiplier mul1 (.a(b),.b(fin),.mode(0),.Result(bfin));
    Multiplier mul2 (.a(fin),.b(fin),.mode(0),.Result(fin_sq));
    Multiplier mul2 (.a(a),.b(fin_sq),.mode(0),.Result(afin_sq));

    Adder Add1(.A(bfin),.B(c),.op(0),.S(bfinc));
    Adder Add1(.A(bfinc),.B(afin_sq),.op(0),.S(fout));
    
endmodule