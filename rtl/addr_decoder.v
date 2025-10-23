//Mfp from the EandM block. 
//frac from the Integerfrac splitter block.
//isLogelse2x is the select line for picking log or antilog.

module decoder_addr (
    input  wire [15:0] mfp,
    input  wire [15:0] frac,
    input  wire        isLogelse2x,
    output reg  [5:0]  addr
);

    // Threshold constants
    localparam [15:0] T0 = 16'h0400;
    localparam [15:0] T1 = 16'h2414;
    localparam [15:0] T2 = 16'h2812;
    localparam [15:0] T3 = 16'h2A1A;

    // New gating threshold: direct addressing only when frac >= 2C00h
    localparam [15:0] DIRECT_THRESH = 16'h2C00;

    always @(*) begin
        // default
        addr = 6'b000000;

        if (isLogelse2x) begin
            // direct mfp mapping when log mode
            addr = mfp[9:4];

        end else begin
            // 2X mode: decide between direct-addressing (only when >= DIRECT_THRESH)
            // and binary-search (only when < DIRECT_THRESH)
            if (frac >= DIRECT_THRESH) begin
                // DIRECT ADDRESSING PART (only active for frac >= 2C00h)
                case (frac[12:10])
                    3'b110: addr = {1'b1,  frac[9:5]};   // {1,5}
                    3'b101: addr = {2'b01, frac[9:6]};   // {2,4}
                    3'b100: addr = {3'b001, frac[9:7]};  // {3,3}
                    3'b011: addr = {4'b0001, frac[9:8]}; // {4,2}
                    default: begin
                        // If no pattern matched but frac >= 2C00h,
                        // we choose a safe default. Change if you want other behavior.
                        addr = 6'b000000;
                    end
                endcase

            end else begin
                // BINARY SEARCH (only when frac < 2C00h)
                // find greatest Ti <= frac (i = 0..3)
                if (frac >= T3)
                    addr = {4'b0000, 2'd3};
                else if (frac >= T2)
                    addr = {4'b0000, 2'd2};
                else if (frac >= T1)
                    addr = {4'b0000, 2'd1};
                else
                    addr = {4'b0000, 2'd0};
            end
        end
    end

endmodule
