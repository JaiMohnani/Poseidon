module wge (
    input wire clk,
    input wire reset,
    input wire [3:0] [15:0]  actin,
    input wire [3:0] [15:0]  deltain,
    input  logic                    accumulate_en, // 1 = Accumulate outer products
    input  logic                    clear_acc,     // 1 = Reset accumulation registers
    output wire [3:0] [3:0] [31:0] out
);
genvar r,c ;
reg [31:0] dwacc [3:0] ; 
    generate
        for (r=0 ;r<4   ;r=r+1 ) begin
            for (c =0 ;c<4 ;c=c+1 ) begin
                reg [31:0] product ;
                product = actin[r] * deltain[c] ;                                         
            end
            always_ff @( posedge clk or posedge reset ) begin : addblock
                if(reset ) dwacc <='b0;
                else if (clear_acc) begin
                        dWacc[r][c] <= '0;
                    end else if (accumulate_en) begin
                        // Accumulate rank-1 outer product into grid registers
                        dWacc[r][c] <= dWacc[r][c] + product;
                    end
                assign out[r][c] = dWacc[r][c];
            end            
        end
    endgenerate
endmodule
