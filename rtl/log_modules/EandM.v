//erawbin is input to binto754 block
//Mfp is input to addr_decoder and approximation ckt block. 
//if input is negaative NOTDEFINED
module EandM(
input wire[15:0] fp,
output [5:0] erawbin,
output [15:0] Mfp,
output NOTDEFINED
    );
    
    assign Mfp = {6'b001111,fp[9:0]};
    assign erawbin = {1'b0,(fp[14:10] - 5'd15)};
    
    assign NOTDEFINED = (fp[15] == 1'b1) || (fp[14:10] == 5'b11111);
    
endmodule
