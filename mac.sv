module bf16_mac (
    //input  wire        clk,
    //input  wire        reset,
   // input  wire        en,
   // input  wire        acc_clear,
    input  wire [15:0] a,
    input  wire [15:0] b,
    input wire [31:0] cin,
    output wire [31:0] result,
    output wire        valid
);
wire [31:0] product ;

bf16_multiply inst1(a,b,product);
fp32_adder inst (cin , product ,result,valid);

endmodule
