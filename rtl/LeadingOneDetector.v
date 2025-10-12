module LeadingOneDetector (
    output wire [3:0] position,
    output wire isAllZero,
    input wire [9:0] mantissa
);
    wire [4:0] isAllZero2bit;// 2 bit is zero signal
    assign isAllZero2bit[0]= ~(mantissa[1]|mantissa[0]);//b1 and b0
    assign isAllZero2bit[1]= ~(mantissa[3]|mantissa[2]);//b3 and b2
    assign isAllZero2bit[2]= ~(mantissa[5]|mantissa[4]);//b5 and b4
    assign isAllZero2bit[3]= ~(mantissa[7]|mantissa[6]);//b7 and b6
    assign isAllZero2bit[4]= ~(mantissa[9]|mantissa[8]);//b9 and b8

    wire[1:0] isAllZero4bit;// 4bit is zero signal
    assign isAllZero4bit[0]=(isAllZero2bit[2] & isAllZero2bit[1]);// b5 b4 b3 b2
    assign isAllZero4bit[1]=(isAllZero2bit[4] & isAllZero2bit[3]);// b9 b8 b7 b6

    wire isAllZero8bit;
    assign isAllZero8bit=(isAllZero4bit[1] & isAllZero4bit[0]);//b9 b8 b7 b6 b5 b4 b3 b2

    assign isAllZero= (isAllZero8bit  &  isAllZero2bit[0]);

    wire[4:0] LZD2bit;// 2 bit LZD
    assign LZD2bit[0]=~mantissa[1];// b1 b0
    assign LZD2bit[1]=~mantissa[3];// b3 b2
    assign LZD2bit[2]=~mantissa[5];// b5 b4
    assign LZD2bit[3]=~mantissa[7];// b7 b6
    assign LZD2bit[4]=~mantissa[9];// b9 b8

    wire[3:0] LZD96;
    wire[3:0] LZD52;
    assign LZD96= isAllZero2bit[4] ? {3'b001,LZD2bit[3]} : {3'b000,LZD2bit[4]};
    assign LZD52= isAllZero2bit[2] ? {3'b011,LZD2bit[1]} : {3'b010,LZD2bit[2]};

    wire [3:0] LZD92;
    assign LZD92= isAllZero4bit[1] ? LZD52 : LZD96;
    
    assign position= isAllZero8bit ? {3'b100,LZD2bit[0]} : LZD92;
endmodule