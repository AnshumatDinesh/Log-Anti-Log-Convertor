//add all the hex files as simulation sources - > ass files - > tick copy files to project
module logxLUT (
    input  wire [5:0] addr,
    output reg  [15:0] a,
    output reg  [15:0] b,
    output reg  [15:0] c
);
    reg [47:0] entry;
    always @(*) begin
        case (addr)
            6'd0:  entry = 48'hb9c541c5c054;
            6'd1:  entry = 48'hb99841aec049;
            6'd2:  entry = 48'hb96d4198c03d;
            6'd3:  entry = 48'hb9414181c030;
            6'd4:  entry = 48'hb91a416dc027;
            6'd5:  entry = 48'hb8f54159c01c;
            6'd6:  entry = 48'hb8d04145c011;
            6'd7:  entry = 48'hb8ac4131c006;
            6'd8:  entry = 48'hb88b411fbff7;
            6'd9:  entry = 48'hb86b410cbfe3;
            6'd10: entry = 48'hb84d40fbbfcf;
            6'd11: entry = 48'hb82f40eabfba;
            6'd12: entry = 48'hb81240d8bfa6;
            6'd13: entry = 48'hb7f040c8bf91;
            6'd14: entry = 48'hb7bc40b9bf80;
            6'd15: entry = 48'hb78640a8bf6c;
            6'd16: entry = 48'hb757409abf5a;
            6'd17: entry = 48'hb729408cbf48;
            6'd18: entry = 48'hb6fd407ebf35;
            6'd19: entry = 48'hb6cf406ebf22;
            6'd20: entry = 48'hb6a64061bf11;
            6'd21: entry = 48'hb67e4054beff;
            6'd22: entry = 48'hb6584047beee;
            6'd23: entry = 48'hb632403abedd;
            6'd24: entry = 48'hb60d402dbec9;
            6'd25: entry = 48'hb5ea4022bebb;
            6'd26: entry = 48'hb5c94016beaa;
            6'd27: entry = 48'hb5a8400abe9a;
            6'd28: entry = 48'hb5883ffebe89;
            6'd29: entry = 48'hb56a3fe7be77;
            6'd30: entry = 48'hb54d3fd2be67;
            6'd31: entry = 48'hb5303fbcbe58;
            6'd32: entry = 48'hb5133fa6be48;
            6'd33: entry = 48'hb4f93f92be38;
            6'd34: entry = 48'hb4df3f7fbe2b;
            6'd35: entry = 48'hb4c53f6bbe1a;
            6'd36: entry = 48'hb4ac3f57be0a;
            6'd37: entry = 48'hb4963f46bdfe;
            6'd38: entry = 48'hb47e3f33bdf0;
            6'd39: entry = 48'hb4683f21bde1;
            6'd40: entry = 48'hb4523f0fbdd2;
            6'd41: entry = 48'hb43c3efdbdc2;
            6'd42: entry = 48'hb4283eedbdb6;
            6'd43: entry = 48'hb4143edcbda6;
            6'd44: entry = 48'hb4023eccbd9a;
            6'd45: entry = 48'hb3db3ebbbd8a;
            6'd46: entry = 48'hb3b73eacbd7e;
            6'd47: entry = 48'hb3943e9dbd72;
            6'd48: entry = 48'hb3733e8ebd64;
            6'd49: entry = 48'hb34f3e7ebd56;
            6'd50: entry = 48'hb32e3e70bd4a;
            6'd51: entry = 48'hb30e3e61bd3c;
            6'd52: entry = 48'hb2f03e54bd30;
            6'd53: entry = 48'hb2cf3e44bd22;
            6'd54: entry = 48'hb2b13e36bc16;
            6'd55: entry = 48'hb2963e2abc0a;
            6'd56: entry = 48'hb27a3e1dbcfe;
            6'd57: entry = 48'hb25c3e0ebcf0;
            6'd58: entry = 48'hb2433e03bce4;
            6'd59: entry = 48'hb2293df6bcd8;
            6'd60: entry = 48'hb2103deabccc;
            6'd61: entry = 48'hb1f53ddcbcc0;
            6'd62: entry = 48'hb1de3dd2bcb4;
            6'd63: entry = 48'hb1c63dc6bca8;
            default: entry = 48'h000000000000;
        endcase

        // split into a,b,c (MSB first)
        a = entry[47:32];
        b = entry[31:16];
        c = entry[15:0];
    end
endmodule