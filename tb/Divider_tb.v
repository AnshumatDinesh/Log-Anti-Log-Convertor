
`include "rtl/Multiplier.v"

module Multiplier_tb ();
    reg [15:0] a;
    reg [15:0] b;
    reg mode;
    wire [15:0] Result;
    Multiplier dut(.a(a),.b(b),.mode(mode),.Result(Result));
    reg [15:0] input_mem[0:9999];
    reg [15:0] output_mem[0:9999];
    integer i;
    integer file_out;

    initial begin
        $dumpfile("Wave/Multiplier_tb.vcd");
        $dumpvars(0,Multiplier_tb);
        // $monitor("Time=%t fin=%h int= ",$time,);
        $readmemh("Hex/Inputs/fin_2x.hex",input_mem);
        file_out = $fopen("Hex/Ouputs/reciprocal.hex", "w");
        mode=1;
        $display("%h\n",input_mem[5611]);
        for (i = 0; i<10000 ;i=i+1 ) begin
            #10
            a=16'h3c00;
            b=input_mem[i];
            #10
            output_mem[i]= Result;
            #10
            if (i==5610) begin
                $display("%h,%h,%h\n",a,b,Result);
            end
            $fdisplay(file_out, "%04h", output_mem[i]);
        end
    end
endmodule
