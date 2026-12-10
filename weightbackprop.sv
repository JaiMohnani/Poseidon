///MODIFY IT FOR WEIGHTS PLEASE///////////////
module WEIGHT_buf (
    input wire                      clk,
    input wire                      reset,
    input wire                      transpose,
    input wire                      swap,

    input wire                      write_enable,
    input wire  [3:0]                    write_address,
   // input wire                      write_column,
    input wire [255:0]              write_data,

    input wire           [3:0]           read_address,
  //  input wire                      read_column,
    output wire [255:0]                    read_data,
    output wire                     read_valid
);
    reg [15:0] read_valid_vector;
    reg [255:0] write_data_align_array ;
    reg [255:0] read_data_align_array_rowwise;
    reg [255:0] read_data_align_array_columnwise;

    wire [255:0] read_data_array ;

// // write_data_align_array = {write_data, write_data}[write_address * 16 +: 256]; baseindex+ , width would yield same thing as writing 16 case staement
always_comb begin : write_alignment_block
    //write_data_align_array = {write_data , write_data} << (write_address*16); it keeps wrong half of data
    write_data_align_array = ({write_data, write_data} << (write_address*16)) [511:256];
end
genvar i;
generate
    for(i=0 ; i<16 ; i=i+1)begin : activation_array
        ppb ppb_inst (clk, reset, swap, write_enable, write_data_align_array[(1+i)*16-1:i*16], write_address,(~transpose) ? read_address : (i - read_address) & 4'hF, read_data_array[(1+i)*16-1:i*16], read_valid_vector[i]);
    end
endgenerate    

always_comb begin : read_activation_array_rowwise
    read_data_align_array_rowwise = {read_data_array,read_data_array}[read_address*16 + :256];
   // read_data_align_array_columnwise 
   read_data_align_array_columnwise = {read_data_array, read_data_array}[read_address*16 +: 256];
   // read_data_align_array_columnwise = read_data_array;//{read_data_array,read_data_array}[read_address*16 + :256];
end

always_comb begin : read_activation_array
    if(transpose) read_data = read_data_align_array_columnwise;
    else read_data = read_data_align_array_rowwise ;
end
assign read_valid = &read_valid_vector;
endmodule
