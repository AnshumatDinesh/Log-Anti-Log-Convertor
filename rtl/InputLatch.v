module InputLatch #(
    parameter N = 16
) (
    output reg [N-1:0] Q,
    input wire En,
    input wire [N-1:0] D
);
    always @(En) begin
        if(En)Q=D;
        else Q=Q;
    end
endmodule