`include "rtl/LeadingIndex.v"
module binto754(
input [5:0]I,
output  [15:0]erawfp
    );
    wire Empty;
    wire [2:0] position;
   
    
    wire [5:0] Imag;
    assign erawfp[15] = I[5];
    
    
     LeadingIndex LOD (.position(position),.Empty(Empty),.erawbin(I),.Imag(Imag));
    
    wire [5:0] rawexp;
    assign rawexp = {2'b00,position};
    
    wire [2:0] shift;
    assign shift = 3'd6 - position;
   
    wire[4:0] exponent;
    assign exponent[4:0] = rawexp + 5'd15;
    
  
    
     wire [9:0] mantissa;
     assign mantissa =  {Imag,4'd0} << (3'd6-position);
     assign erawfp[14:0]= Empty ? 15'b0 : {exponent,mantissa};
    
endmodule 
