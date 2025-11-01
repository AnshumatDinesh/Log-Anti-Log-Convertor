//add all the hex files as simulation sources - > ass files - > tick copy files to project

module antilogLUT (
    input  wire [5:0] addr,
    output reg  [15:0] a,
    output reg  [15:0] b,
    output reg  [15:0] c
);
    reg [47:0] entry;
    always @(*) begin
        case (addr)
            6'd0:  entry = 48'h33b0398c3c00;
            6'd1:  entry = 48'h33c5398b3bff;
            6'd2:  entry = 48'h33dc398c3c00;
            6'd3:  entry = 48'h33f1398b3bff;
            6'd4:  entry = 48'h3404398b3c00;
            6'd5:  entry = 48'h341039893c00;
            6'd6:  entry = 48'h341b39893c00;
            6'd7:  entry = 48'h342739883c00;
            6'd8:  entry = 48'h343239863c00;
            6'd9:  entry = 48'h343f39853c01;
            6'd10: entry = 48'h344a39833c00;
            6'd11: entry = 48'h345739813c01;
            6'd12: entry = 48'h3462397e3c00;
            6'd13: entry = 48'h346f397c3c00;
            6'd14: entry = 48'h347b39793c00;
            6'd15: entry = 48'h348939773c01;
            6'd16: entry = 48'h349539733c01;
            6'd17: entry = 48'h34a339713c02;
            6'd18: entry = 48'h34af396c3c01;
            6'd19: entry = 48'h34bd39683c02;
            6'd20: entry = 48'h34ca39643c02;
            6'd21: entry = 48'h34d839603c02;
            6'd22: entry = 48'h34e5395a3c03;
            6'd23: entry = 48'h34f339563c04;
            6'd24: entry = 48'h350139503c04;
            6'd25: entry = 48'h350f394b3c04;
            6'd26: entry = 48'h351e39463c05;
            6'd27: entry = 48'h352c39403c05;
            6'd28: entry = 48'h353b39393c06;
            6'd29: entry = 48'h354a39333c07;
            6'd30: entry = 48'h3558392c3c08;
            6'd31: entry = 48'h356839243c08;
            6'd32: entry = 48'h3577391c3c0a;
            6'd33: entry = 48'h358639153c0b;
            6'd34: entry = 48'h3596390c3c0b;
            6'd35: entry = 48'h35a639053c0d;
            6'd36: entry = 48'h35b738fa3c0f;
            6'd37: entry = 48'h35c638f03c10;
            6'd38: entry = 48'h35d638e73c11;
            6'd39: entry = 48'h35e738dd3c12;
            6'd40: entry = 48'h35f838d23c14;
            6'd41: entry = 48'h360838c83c16;
            6'd42: entry = 48'h361a38bd3c18;
            6'd43: entry = 48'h362b38b13c1a;
            6'd44: entry = 48'h363c38a63c1b;
            6'd45: entry = 48'h364e389a3c1e;
            6'd46: entry = 48'h3660388b3c20;
            6'd47: entry = 48'h3672387e3c23;
            6'd48: entry = 48'h368438713c25;
            6'd49: entry = 48'h369638633c28;
            6'd50: entry = 48'h36aa38543c2b;
            6'd51: entry = 48'h36bc38453c2e;
            6'd52: entry = 48'h36cf38363c31;
            6'd53: entry = 48'h36e238263c34;
            6'd54: entry = 48'h36f738143c38;
            6'd55: entry = 48'h370a38043c3c;
            6'd56: entry = 48'h371e37e63c3f;
            6'd57: entry = 48'h373237c03c44;
            6'd58: entry = 48'h3746379c3c48;
            6'd59: entry = 48'h375a37743c4c;
            6'd60: entry = 48'h3770374e3c50;
            6'd61: entry = 48'h378537263c56;
            6'd62: entry = 48'h379a36fa3c5b;
            6'd63: entry = 48'h37af36d03c60;
            default: entry = 48'h000000000000;
        endcase

        // Split into a,b,c (MSB first)
        a = entry[47:32];
        b = entry[31:16];
        c = entry[15:0];
    end
endmodule