//add all the hex files as simulation sources - > ass files - > tick copy files to project

module logxLUT (
    input  wire  [5:0] addr,
    output wire [15:0] a,
    output wire [15:0] b,
    output wire [15:0] c
);
    // arrays populated via $readmemh
    reg [15:0] mem_a [0:63];
    reg [15:0] mem_b [0:63];
    reg [15:0] mem_c [0:63];

    initial begin
        $readmemh("a_log.hex", mem_a);
        $readmemh("b_log.hex", mem_b);
        $readmemh("c_log.hex", mem_c);
    end

    // Combinational read (tool dependent but commonly supported)
    assign a = mem_a[addr];
    assign b = mem_b[addr];
    assign c = mem_c[addr];
endmodule