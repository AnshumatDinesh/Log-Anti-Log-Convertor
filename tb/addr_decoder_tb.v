`include "rtl/addr_decoder.v"

module addr_decoder_tb ();
    wire [5:0] addr;
    reg [15:0] x_in;
    reg Sel;
    decoder_addr dut(.addr(addr),.mfp(x_in),.isLogelse2x(Sel));
    reg [15:0] input_mem[0:99];
    reg [5:0] output_mem[0:99];
    integer i;
    integer file_out;

    initial begin
        $dumpfile("Wave/addr_decoder_tb.vcd");
        $dumpvars(0,addr_decoder_tb);
        // $monitor("Time=%t fin=%h int= ",$time,);
        
        $readmemh("Hex/Inputs/fin_log.hex",input_mem);
        file_out = $fopen("Hex/Ouputs/adress.hex", "w");
        Sel=1;
        for (i = 0; i<100 ;i=i+1 ) begin
            #10
            x_in=input_mem[i];
            #10
            output_mem[i]= addr;
            #10
            $display("%d/10000 done",i);
            $fdisplay(file_out, "%d", output_mem[i]);
        end
    end
endmodule
