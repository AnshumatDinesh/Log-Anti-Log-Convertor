`include "rtl/IntegerFractionalSplitter.v"
`include "rtl/BarrelShifter.v"
`include "rtl/LeadingOneDetector.v"

module IFS_tb ();
    wire[4:0] int;
    wire [15:0] frac;
    reg [15:0] fin;
    IntegerFractionalSplitter dut(.int(int),.frac(frac),.fin(fin));
    reg [15:0] input_mem[0:9999];
    reg [4:0] output_int_mem[0:9999];
    reg [15:0] output_frac_mem[0:9999];
    integer i;
    integer file_int,file_frac;

    initial begin
        $dumpfile("Wave/IFS_tb.vcd");
        $dumpvars(0,IFS_tb);
        // $monitor("Time=%t fin=%h int= ",$time,);
        $readmemh("Hex/Inputs/fin_2x.hex",input_mem);
        file_int = $fopen("Hex/Outputs/int_2x.hex", "w");
        file_frac = $fopen("Hex/Outputs/frac_2x.hex", "w");
        for (i = 0; i<10000 ;i=i+1 ) begin
            #10
            fin=input_mem[i];
            #10
            output_int_mem[i]= int;
            #10
            output_frac_mem[i]= frac;
            $fdisplay(file_int, "%02h", output_int_mem[i]);
            $fdisplay(file_frac, "%04h", output_frac_mem[i]);
        end
    end
endmodule