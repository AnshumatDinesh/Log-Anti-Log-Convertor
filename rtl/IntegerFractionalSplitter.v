`include "rtl/BarrelShifter.v"
`include "rtl/LeadingOneDetector.v"
module IntegerFractionalSplitter (
    output reg [4:0] int,
    output wire [15:0] frac,
    input wire [15:0] fin
);

    reg[9:0] fractional_unshifted;
    wire [9:0] fractional_shifted;
    wire [3:0] LOD;
    wire isAllZero;
    reg isOnlyfrac;
    LeadingOneDetector LOD_1(.position(LOD),.isAllZero(isAllZero),.mantissa(fractional_unshifted));
    BarrelShifter BS_1(.Y(fractional_shifted),.X(fractional_unshifted),.shift(LOD),.En(~isAllZero));

    assign frac[9:0]=isOnlyfrac? fractional_unshifted :  {fractional_shifted[8:0],1'b0};
    assign frac[15]=1'b0;
    assign frac[14:10]=isOnlyfrac? fin[14:10] :fin[14:10]-LOD-1;
    always @(*) begin
        case (fin[14:10])
            'd15: begin 
                int=5'd1;
                fractional_unshifted=fin[9:0];
                isOnlyfrac=0;
            end
            'd16: begin 
                int={4'b0001,fin[9]};
                fractional_unshifted={1'b0,fin[8:0]};
                isOnlyfrac=0;
            end
            'd17: begin 
                int={3'b001,fin[9:8]};
                fractional_unshifted={2'b00,fin[7:0]};
                isOnlyfrac=0;
            end
            'd18: begin 
                int={2'b01,fin[9:7]};
                fractional_unshifted={3'b000,fin[6:0]};
                isOnlyfrac=0;
            end
            default: begin
                int=5'd0;
                fractional_unshifted=fin[9:0];
                isOnlyfrac=1;
            end
        endcase
    end
endmodule