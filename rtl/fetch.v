//this is the total fetch block that gives out a,b and c coefficients.
// inputs are frac from integer fraction splitter, mfp from E&M splitter, isLogelse2x select line(1 if Log).

module fetch(
    input  wire [15:0] mfp,
    input  wire [15:0] frac,
    input  wire        isLogelse2x,
    output wire [15:0] a,
    output wire [15:0] b,
    output wire [15:0] c
);

    wire [5:0] addr;

    decoder_addr Decoder (
        .mfp(mfp),
        .frac(frac),
        .isLogelse2x(isLogelse2x),
        .addr(addr)
    );

    
            wire [15:0] a_log, b_log, c_log;
            wire [15:0] a_antilog, b_antilog, c_antilog;

            logxLUT LOG (
                .addr(addr),
                .a(a_log),
                .b(b_log),
                .c(c_log)
            );

            antilogLUT ANTILOG (
                .addr(addr),
                .a(a_antilog),
                .b(b_antilog),
                .c(c_antilog)
            );

            assign a = isLogelse2x ? a_log : a_antilog;
            assign b = isLogelse2x ? b_log : b_antilog;
            assign c = isLogelse2x ? c_log : c_antilog;
        
endmodule