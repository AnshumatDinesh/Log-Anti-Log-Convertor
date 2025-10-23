module ExponentInt (
    output wire [15:0] twoToint,
    input wire [4:0] int 
);
  assign twoToint={1'b0,int,10'd0};
endmodule