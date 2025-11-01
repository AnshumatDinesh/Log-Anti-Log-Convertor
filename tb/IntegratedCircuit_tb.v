`include "rtl/IntegratedCircuit.v"

module IntegratedCircuit_tb ();
    wire [15:0] g_x;
    reg [15:0] x_in;
    reg Sel;
    IntegratedCircuit dut(.g_x(g_x),.x_in(x_in),.Sel(Sel));
    reg [15:0] input_mem[0:9999];
    reg [15:0] output_mem[0:9999];
    integer i;
    integer file_out;

    initial begin
        $dumpfile("Wave/IntegratedCircuit_tb.vcd");
        $dumpvars(0,IntegratedCircuit_tb);
        // $monitor("Time=%t fin=%h int= ",$time,);
        
        // $readmemh("Hex/Inputs/fin_log.hex",input_mem);
        // file_out = $fopen("Hex/Ouputs/log.hex", "w");
        // $display("Testing log Circuit");
        // Sel=1;
        // for (i = 0; i<10000 ;i=i+1 ) begin
        //     #10
        //     x_in=input_mem[i];
        //     #10
        //     output_mem[i]= g_x;
        //     #10
        //     $display("%d/10000 done",i+1);
        //     $fdisplay(file_out, "%04h", output_mem[i]);
        // end
        $display("Normal Log testing done");
        $readmemh("Hex/Inputs/fin_log_sub0.hex",input_mem);
        file_out = $fopen("Hex/Ouputs/logsub0.hex", "w");
        $display("Testing sub 0 values");
        Sel=1;
        for (i = 0; i<10000 ;i=i+1 ) begin
            #10
            x_in=input_mem[i];
            #10
            output_mem[i]= g_x;
            #10
            $display("%d/10000 done",i+1);
            $fdisplay(file_out, "%04h", output_mem[i]);
        end
        $display("Sub 0 Log testing done");
        // $display("Testing anti-log Circuit");
        // $readmemh("Hex/Inputs/fin_2x.hex",input_mem);
        // file_out = $fopen("Hex/Ouputs/antilog.hex", "w");
        // Sel=0;
        // for (i = 0; i<10000 ;i=i+1 ) begin
        //     #10
        //     x_in=input_mem[i];
        //     #10
        //     output_mem[i]= g_x;
        //     #10
        //     $display("%d/10000 done",i+1);
        //     $fdisplay(file_out, "%04h", output_mem[i]);
        // end
        $display("Anti-Log testing done");
        $display("Integrated Circuit testing done");
    end
endmodule
