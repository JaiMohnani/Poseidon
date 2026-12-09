module ReLU (
    input wire [31:0] a,
    output wire [31:0] out_a
);
always_comb begin : relu
    if(a[31] == 1'b1) out_a = 32'b0;
    else out_a <= a;
end
    
endmodule
