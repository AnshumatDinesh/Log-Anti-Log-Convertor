`include "rtl/IntegratedCircuitPipelined.v"

module IntegratedCircuitPipelined_tb ();
    function real fp16_to_real(input [15:0] x);
        reg s;
        reg [4:0] e;
        reg [9:0] f;
        real m;
        integer exp_unbiased;
        begin
            s = x[15];
            e = x[14:10];
            f = x[9:0];
            if (e == 0 && f == 0) begin
                fp16_to_real = 0.0;
            end else if (e == 0) begin
                m = f / 1024.0;
                exp_unbiased = -14;
                fp16_to_real = (s ? -1.0 : 1.0) * m * (2.0 ** exp_unbiased);
            end else begin
                m = 1.0 + f / 1024.0;
                exp_unbiased = e - 15;
                fp16_to_real = (s ? -1.0 : 1.0) * m * (2.0 ** exp_unbiased);
            end
        end
    endfunction

    wire [15:0] g_x;
    reg [15:0] x_in;
    reg Sel;
    reg clk;
    IntegratedCircuitPipelined dut(.g_x(g_x),.x_in(x_in),.Sel(Sel),.clk(clk));
    real inp ,out;
    // reg [15:0] input_mem[0:9999];
    // reg [15:0] output_mem[0:9999];
    // integer i;
    // integer file_out;
    always #5 clk = ~clk;
    initial begin
        $dumpfile("Wave/IntegratedCircuitPipelined_tb.vcd");
        $dumpvars(0,IntegratedCircuitPipelined_tb);
        $monitor("-------------\nTime=%t \nx_in=%f\ng_x=%f\nSel=%b-------------\n",$time,inp,out,Sel);
        inp=fp16_to_real(x_in);
        out=fp16_to_real(g_x);
        clk=1'b0;
        x_in='hc28a;//3.27
        Sel=1'b0;//antilog
        inp=fp16_to_real(x_in);
        out=fp16_to_real(g_x);
        #10
        x_in='h4a4a;//12.58
        Sel=1'b0;//antilog
        inp=fp16_to_real(x_in);
        out=fp16_to_real(g_x);
        #10
        x_in='h7343;//14872.39 
        Sel=1'b1;//log
        inp=fp16_to_real(x_in);
        out=fp16_to_real(g_x);
        #10
        x_in='h7ba0;//62458.02   
        Sel=1'b1;//log
        inp=fp16_to_real(x_in);
        out=fp16_to_real(g_x);
        #10
        x_in='hc769;//-7.41 
        Sel=1'b0;//antilog
        inp=fp16_to_real(x_in);
        out=fp16_to_real(g_x);
        #10
        x_in='h77c3;//31790.71  
        Sel=1'b1;//log
        inp=fp16_to_real(x_in);
        out=fp16_to_real(g_x);
        #10
        x_in='h3b71;//0.93 
        Sel=1'b0;//antilog
        inp=fp16_to_real(x_in);
        out=fp16_to_real(g_x);
        #10
        x_in='h6cf9;//5093.56  
        Sel=1'b1;//log
        inp=fp16_to_real(x_in);
        out=fp16_to_real(g_x);
        #10
        x_in='h7968;//44281.17 
        Sel=1'b1;//log
        inp=fp16_to_real(x_in);
        out=fp16_to_real(g_x);
        #10
        x_in='h74d8;//19834.92  
        Sel=1'b1;//log
        inp=fp16_to_real(x_in);
        out=fp16_to_real(g_x);
        #10
        x_in='hcad4;//-13.66 
        Sel=1'b0;//antilog
        inp=fp16_to_real(x_in);
        out=fp16_to_real(g_x);
        #10
        x_in='h45d7;//5.84 
        Sel=1'b0;//antilog
        inp=fp16_to_real(x_in);
        out=fp16_to_real(g_x);
        #10
        x_in='h7b5a;//60211.48  
        Sel=1'b1;//log
        inp=fp16_to_real(x_in);
        out=fp16_to_real(g_x);
        #10
        x_in='h769e;//27109.63  
        Sel=1'b1;//log
        inp=fp16_to_real(x_in);
        out=fp16_to_real(g_x);
        #10
        x_in='h57ae;//122.88  
        Sel=1'b1;//log
        inp=fp16_to_real(x_in);
        out=fp16_to_real(g_x);
        #10
        x_in='h48a3;//9.27 
        Sel=1'b0;//antilog
        inp=fp16_to_real(x_in);
        out=fp16_to_real(g_x);
        #10
        x_in='hc90f;//-10.12 
        Sel=1'b0;//antilog
        inp=fp16_to_real(x_in);
        out=fp16_to_real(g_x);
        #10
        x_in='h40e6;//2.45 
        Sel=1'b0;//antilog
        inp=fp16_to_real(x_in);
        out=fp16_to_real(g_x);
        #10
        x_in='h78bb;//38765.04  
        Sel=1'b1;//log
        inp=fp16_to_real(x_in);
        out=fp16_to_real(g_x);
        #10
        x_in='hba3d;//-0.78 
        Sel=1'b0;//antilog
        inp=fp16_to_real(x_in);
        out=fp16_to_real(g_x);
        #70
        $finish();
    end
endmodule
