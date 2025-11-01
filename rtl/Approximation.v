
module Approximation (
    output wire [15:0] fout,
    input wire [15:0] fin,
    input wire [15:0] a,b,c
);
    // This module calculates the polynomial fout=a(fin^2)+b(fin)+c
    wire [15:0] bfin , afin , afin_sq , bfinc;
    
    Multiplier mul1 (.a(fin),.b(b),.mode(0),.Result(bfin));
    Multiplier mul2 (.a(a),.b(fin),.mode(0),.Result(afin));
    Multiplier mul3 (.a(afin),.b(fin),.mode(0),.Result(afin_sq));

    Adder Add1(.A(bfin),.B(c),.op(0),.S(bfinc));
    Adder Add2(.A(bfinc),.B(afin_sq),.op(0),.S(fout));
    
endmodule