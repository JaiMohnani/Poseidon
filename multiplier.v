// This is a BF16 multiplier which yields a FP32 product
//adder
module (
input [31:0]   i_adder1 ,
input [31:0]   i_adder2 ,
output [31:0]  o_adder3
output valid
);

wire sign1 = i_adder1[31] ;
wire [7:0]  exp1  = i_adder1[30:23] ;
wire [23:0] mant11 =  {1'b1,i_adder1[22:0] } ;
wire [22:0] mant1 =  i_adder1[22:0]  ;

wire sign2 = i_adder2[31] ;
wire [7:0]  exp2  = i_adder2[30:23] ;
wire [23:0] mant12 =  {1'b1,i_adder2[22:0] } ;
wire [22:0] mant2 =  i_adder2 [22:0]  ;


////////////////////////////////////////////////////////////////////////////////////////////


wire is1qNaN = (exp1==8'hff) & i_adder1[22] == 1'b1 ;
wire is2qNaN = (exp2==8'hff) & i_adder2[22] == 1'b1 ;

wire is1sNaN = (exp1==8'hff) & i_adder1[22] == 1'b0 & mant1 != 23'b0 ;
wire is2sNaN = (exp2==8'hff) & i_adder2[22] == 1'b0 & mant2 != 23'b0 ;

wire is1NaN = is1qNaN | is1sNaN ;
wire is2NaN = is2qNaN | is2sNaN ;

wire is1zero = ({exp1,mant1} == 31'b0 ) ;
wire is2zero = ({exp2,mant2} == 31'b0 ) ;

wire is1pinifinity = (sign1==1'b0)&&(exp1==8'hff)&&(mant1==23'b0);
wire is1ninifinity = (sign1==1'b1)&&(exp1==8'hff)&&(mant1==23'b0);
wire is2pinifinity = (sign2==1'b0)&&(exp2==8'hff)&&(mant2==23'b0);
wire is2ninifinity = (sign2==1'b1)&&(exp2==8'hff)&&(mant2==23'b0);

wire is1normal = ~(1qNaN & 1sNaN  & 1zero &  is1pinifinity &  is1ninifinity );
wire is2normal = ~(2qNaN & 2sNaN  & 2zero &  is2pinifinity &  is2ninifinity );
////////////////////////////////////////////////////////////////////////////////////////////


//NaN
if (is1NaN | is2NaN) begin
		if(is1qNaN & is2qNaN) assign o_adder3 = i_adder1 ;
		else if (is1qNaN & ~is2qNaN)   assign o_adder3 = i_adder1 ;
		else if (~is2qNaN & is1qNaN)   assign o_adder3 = i_adder2 ;

		else if(is1sNaN & is2sNaN) assign o_adder3 = {exp1 , sign1 , 1'b1 ,i_adder1[21:0] } ;
		else if (is1sNaN & ~is2sNaN & ~is2qNaN)   assign o_adder3 = {exp1 , sign1 , 1'b1 ,i_adder1[21:0] } ;
		else if (~is1sNaN & is2sNaN & ~is1qNaN)   assign o_adder3 = {exp2 , sign2 , 1'b1 ,i_adder2[21:0] } ;
		assign valid =1'b0;
	end
//000000

else if(is1zero & ~is2NaN) assign o_adder3 = i_adder2; assign valid =1'b1;
else if(is2zero & ~is1NaN) assign o_adder3 = i_adder1; assign valid =1'b1;

//infinityyyyyyyyyyyyyyyyyyy
else if(is1pinifinity & is2pinifinity) assign o_adder3 = i_adder1; assign valid =1'b1;
else if(is1ninifinity & is2ninifinity) assign o_adder3 = i_adder1; assign valid =1'b1;

else if(is1pinifinity & is2normal) assign o_adder3 = i_adder1; assign valid =1'b1;
else if(is2pinifinity & is1normal) assign o_adder3 = i_adder2; assign valid =1'b1;

else if(is1ninifinity & is2normal) assign o_adder3 = i_adder1; assign valid =1'b1;
else if(is1normal & is2ninifinity) assign o_adder3 = i_adder2; assign valid =1'b1;

else if(is1pinifinity & is2ninifinity) assign o_adder3 = 32'h 7fc00000; assign valid =1'b0; //nan
else if(is1ninifinity & is2pinifinity) assign o_adder3 = 32'h 7fc00000; assign valid =1'b0; // nan



///////////////////////////////////////////////////////////////////////////////

else
if(a[31]==0 & b[31]==0){

if( b[30:23] >a[30:23] ) {shift = b-a} c= {1'b0 , b[22:0] , shift{1'b0}} + a[22:0] ;
else if( b[30:23] <a[30:23] ) {shift = a-b} c= {1'b0 , a[22:0] , shift{1'b0}} + b[22:0] ;
else c= {1'b0 , a [30:23] , a[22:0] + b[22:0] }

}

else if(a[31]==1 & b[31]==1){

if( b[30:23] >a[30:23] ) {shift = b-a} c= {1'b0 , b[22:0] , shift{1'b0}} + a[22:0] ;
else if( b[30:23] <a[30:23] ) {shift = a-b} c= {1'b0 , a[22:0] , shift{1'b0}} + b[22:0] ;
else c= {1'b1 , a [30:23] , a[22:0] + b[22:0] }

}
/*
// Extract G and R from the shifted-out positions
        g_bit = (exp_diff >= 1) ? mb[exp_diff - 1] : 1'b0;
        r_bit = (exp_diff >= 2) ? mb[exp_diff - 2] : 1'b0;

        // Sticky bit = OR of all remaining lower shifted bits
        if (exp_diff > 2)
            s_bit = |(mb & ((1 << (exp_diff - 2)) - 1));
        else
            s_bit = 1'b0;
    end else begin
        // Shift distance exceeds mantissa width: all original bits shifted into sticky
        aligned_mb = 24'b0;
        g_bit = 1'b0;
        r_bit = 1'b0;
        s_bit = |mb;

*/

endmodule
