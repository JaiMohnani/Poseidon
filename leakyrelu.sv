module leakyrelu (
    input wire [31:0] a,
    input wire [15:0] const,
    output wire [31:0] out_a
); 
reg [31:0] product ;
bf16 multiplier (const, a[31:16], product);
    if(a[31] == 1'b1) out_a = product;
    else out_a = a;    
endmodule
