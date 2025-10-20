`timescale 1ns/1ps

module tb_simple_LeadingIndex;
    reg  [5:0] erawbin;
    wire [2:0] position;
    wire       Empty;

    // Instantiate DUT (assumes LeadingIndex is in the same project)
    LeadingIndex dut (
        .position(position),
        .Empty(Empty),
        .erawbin(erawbin)
    );

    initial begin
        $display("time\t\terawbin\t\tEmpty\tpos");
        $display("-----------------------------------------");
        // simple vector list: zero, single bits, mixed patterns
        erawbin = 6'b000000; #10; $display("%0t\t%b\t%b\t%0d", $time, erawbin, Empty, position);
        erawbin = 6'b000001; #10; $display("%0t\t%b\t%b\t%0d", $time, erawbin, Empty, position);
        erawbin = 6'b000010; #10; $display("%0t\t%b\t%b\t%0d", $time, erawbin, Empty, position);
        erawbin = 6'b000100; #10; $display("%0t\t%b\t%b\t%0d", $time, erawbin, Empty, position);
        erawbin = 6'b001000; #10; $display("%0t\t%b\t%b\t%0d", $time, erawbin, Empty, position);
        erawbin = 6'b010000; #10; $display("%0t\t%b\t%b\t%0d", $time, erawbin, Empty, position);
        erawbin = 6'b100000; #10; $display("%0t\t%b\t%b\t%0d", $time, erawbin, Empty, position);
        erawbin = 6'b101010; #10; $display("%0t\t%b\t%b\t%0d", $time, erawbin, Empty, position);
        erawbin = 6'b011000; #10; $display("%0t\t%b\t%b\t%0d", $time, erawbin, Empty, position);
        erawbin = 6'b000101; #10; $display("%0t\t%b\t%b\t%0d", $time, erawbin, Empty, position);
        erawbin = 6'b000011; #10; $display("%0t\t%b\t%b\t%0d", $time, erawbin, Empty, position);

        $display("Finished simple test.");
        $finish;
    end
endmodule