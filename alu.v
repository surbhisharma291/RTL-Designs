module full_add(input a,b,cin,output sum,carry);
  assign sum=a^b^cin;
  assign carry=cin*(a^b)+a*b;
endmodule


module add(input [3:0]a,input [3:0]b,input cin,output [3:0]sum,output carry);
  wire[3:0] cout;
  
  full_add fa1(a[0],b[0],cin,sum[0],cout[0]);
  full_add fa2(a[1],b[1],cout[0],sum[1],cout[1]);
  full_add fa3(a[2],b[2],cout[1],sum[2],cout[2]);
  full_add fa4(a[3],b[3],cout[2],sum[3],cout[3]);
  
  assign carry=cout[3];
  
endmodule

module full_sub(input a,b,bin,output diff,borrow);
  
  assign diff=a~^b~^bin;
  assign borrow=(a>b)? bin*(a~^b)+(~a)*b : bin*(a~^b)+(~b)*a;
endmodule


module sub(input [3:0]a,input [3:0]b,input bin,output [3:0]diff,output borrow);
  
  wire[3:0] bout;
  
  full_sub fs1(a[0],b[0],bin,diff[0],bout[0]);
  full_sub fs2(a[1],b[1],bout[0],diff[1],bout[1]);
  full_sub fs3(a[2],b[2],bout[1],diff[2],bout[2]);
  full_sub fs4(a[3],b[3],bout[2],diff[3],bout[3]);
  
  assign borrow=bout[3];
  
endmodule


module mul(input [3:0]a,input [3:0]b,output [7:0]product);
wire [7:0] pp0 = b[0] ? {4'b0,a}       : 8'b0;
wire [7:0] pp1 = b[1] ? ({4'b0,a}<<1)  : 8'b0;
wire [7:0] pp2 = b[2] ? ({4'b0,a}<<2)  : 8'b0;
wire [7:0] pp3 = b[3] ? ({4'b0,a}<<3)  : 8'b0;

assign product = pp0 + pp1 + pp2 + pp3;
endmodule

module div(input [3:0]a,input [3:0]b,output [7:0]division);
wire [7:0] pp0 = b[0] ? {4'b0,a}       : 8'b0;
wire [7:0] pp1 = b[1] ? ({4'b0,a}>>1)  : 8'b0;
wire [7:0] pp2 = b[2] ? ({4'b0,a}>>2)  : 8'b0;
wire [7:0] pp3 = b[3] ? ({4'b0,a}>>3)  : 8'b0;

assign division = pp0 + pp1 + pp2 + pp3;
endmodule

module alu(
    input [3:0] a,
    input [3:0] b,
    input [1:0] mode,
    input cin,
    output reg [7:0] out,
    output reg c
);

wire cout;
wire [3:0] sum;
wire bout;
wire [3:0] diff;
wire [7:0] pro;
wire [7:0] divi;

add u1(a,b,cin,sum,cout);
sub u2(a,b,cin,diff,bout);
mul u3(a,b,pro);
div u4(a,b,divi);

always @(*) begin
    case(mode)
        2'b00: begin
            out = {4'b0000, sum};
            c   = cout;
        end

        2'b01: begin
            out = {4'b0000, diff};
            c   = bout;
        end

        2'b10: begin
            out = pro;
            c   = 0;
            end
            
        2'b11: begin
            out = divi;
            c   = 0;

        end
        
        default: begin
            out = 8'b0;
            c   = 1'b0;
        end
    endcase
end

endmodule