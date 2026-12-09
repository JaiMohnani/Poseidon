module romlut (

    input wire [15:0] a,
    input wire st ,
    input wire filllut,
    input wire [15:0] lutvalue,
    input wire [9:0]  lutaddress,

    output wire out_a

);
reg[15:0] tanh [9:0] ;
always_comb begin : lutfill
    if(filllut) begin
        tanh[lutaddress] = lutvalue ;        
    end
    else begin
        if(a>=0 10000000 1000000) out_a = 1 ;// i know galat h 
        else if(a<=1 10000000 1000000) out_a = -1 ;
        else if  
    end
end
    
endmodule
