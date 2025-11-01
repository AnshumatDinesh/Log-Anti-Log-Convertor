`timescale 1ns/1ps
`include "rtl/binto754.v"
module bintofptest;
    reg  [5:0] I;           // must be reg to drive values
    wire [15:0] erawfp;

    binto754 dut (.I(I), .erawfp(erawfp));
integer i;
    initial begin
    
   
$display("  I(bin)   I(dec)   I(hex)   erawfp(hex)   sign exp   mant");
$display("------------------------------------------------------------");


for (i = -15; i <= 16; i = i + 1) begin
    I = i[5:0];   // automatic two's complement wrap to 6 bits
    #5;
    $display("%b  %4d   0x%02h     0x%04h      %b  %05b  %010b",
             I, $signed(I), I, erawfp, erawfp[15], erawfp[14:10], erawfp[9:0]);
end

$display("-----------------------------------------------------------");

        $finish;
    end
endmodule
