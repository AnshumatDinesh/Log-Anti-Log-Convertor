module BarrelShifter (
    output wire[15:0] Y,
    input wire [15:0] X,
    input wire [3:0] shift,
    input wire En
);
    assign Y = En? X<<shift : X;
    
endmodule