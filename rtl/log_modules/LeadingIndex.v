module LeadingIndex (
    output wire [2:0] position,
    output wire Empty,
    output wire [5:0] Imag,
    input wire [5:0] erawbin
);

    
    
    assign Imag = erawbin[5] ? {1'b0,((~erawbin[4:0])+5'd1)} : {1'b0,(erawbin[4:0])};
  
   wire [2:0] isAllZero2bit;// 2 bit is zero signal
    assign isAllZero2bit[0]= ~(Imag[1]|Imag[0]);//b1 and b0
    assign isAllZero2bit[1]= ~(Imag[3]|Imag[2]);//b3 and b2
    assign isAllZero2bit[2] = ~(Imag[4]|Imag[5]);// b4

    wire isAllZero4bit;// 4bit is zero signal
    assign isAllZero4bit =(isAllZero2bit[1] & isAllZero2bit[2]);// b3 b2 b1 b0
 

    wire isAllZero;
    assign isAllZero=(isAllZero4bit & isAllZero2bit[0]);
    assign Empty = isAllZero;
    
    wire LOD10;
    assign LOD10 = (~isAllZero2bit[0])& Imag[1];
    
    wire[2:0] LOD52;
    assign LOD52 = isAllZero2bit[2] ? {2'b01, Imag[3]} : {2'b10, Imag[5]};

    wire[2:0] posifnotzero;
    assign posifnotzero = isAllZero4bit ? {2'b00,LOD10} : LOD52;
    
    assign position = Empty ? 3'b000 : posifnotzero;
endmodule