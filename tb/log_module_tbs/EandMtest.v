`timescale 1ns/1ps

module EandMtest;

    reg [15:0] fp;

    wire [5:0] erawbin;
    wire [15:0] Mfp;
    wire NOTDEFINED;

    EandM DUT (
        .fp(fp),
        .erawbin(erawbin),
        .Mfp(Mfp),
        .NOTDEFINED(NOTDEFINED)
    );

    initial begin
        $display("Time | FP16(hex) | Exponent(raw) | Mantissa(1.M in bin)");
        $display("-------------------------------------------------------");

        fp = 16'h3C64; #10;
        $display("%4t | 0x%h | %d | %b", $time, fp, erawbin, Mfp,);

        fp = 16'h4064; #10;
        $display("%4t | 0x%h | %d | %b", $time, fp, erawbin, Mfp);

        fp = 16'h3800; #10;
        $display("%4t | 0x%h | %d | %b", $time, fp, erawbin, Mfp);

        fp = 16'hC000; #10;
        $display("%4t | 0x%h | %d | %b", $time, fp, erawbin, Mfp);

        fp = 16'h4200; #10;
        $display("%4t | 0x%h | %d | %b", $time, fp, erawbin, Mfp);

        fp = 16'h0400; #10;
        $display("%4t | 0x%h | %d | %b", $time, fp, erawbin, Mfp);

        $display("-------------------------------------------------------");
        $finish;
    end

endmodule