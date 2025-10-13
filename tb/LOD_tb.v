`include "rtl/LeadingOneDetector.v"

module LOD_tb ();
    reg[9:0] mantissa;
    wire[3:0] LZD;
    wire isAllZero;
    LeadingOneDetector LOD1(.position(LZD),.mantissa(mantissa),.isAllZero(isAllZero));
    initial begin
        $dumpfile("Wave/LOD_tb.vcd");
        $dumpvars(0,LOD_tb);
        $monitor("Time=%t \t mantissa=%b \t position=%d \t isAllZero=%b",$time,mantissa,LZD,isAllZero);
        #10
        mantissa=10'b0001100010;
        #10
        mantissa=10'b0011100010;
        #10
        mantissa=10'b0000000010;
        #10
        mantissa=10'b1001100010;
        #10
        mantissa=10'b0000100010;
        #10
        mantissa=10'b0000000010;
        #10
        mantissa=10'b0000000001;
        #10
        mantissa=10'b0000000000;

    end
endmodule