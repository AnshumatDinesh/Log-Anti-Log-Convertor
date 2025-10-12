module IntegerFractionalSplitter (
    output wire [4:0] int,
    output wire [15:0] frac,
    input wire [15:0] fin
);
    assign int= {1'b1,fin[9:7]};
    assign frac={6'b}    
endmodule