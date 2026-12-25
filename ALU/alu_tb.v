`timescale 1ns/1ps

module alu_tb;
  reg [3:0]a;
  reg [3:0]b;
  reg [1:0]mode;
  reg cin;
  wire [7:0]out;
  wire c;
  
  alu aa(.a(a),.b(b),.mode(mode),.cin(cin),.out(out),.c(c));
  
  initial begin
    a    = 0;
    b    = 0;
    mode = 0;
    cin  = 0;

    #10;
    a = 4'b0011;
    b = 4'b0100;
    mode = 2'b00;

    #10;
    a = 4'b0100;
    b = 4'b0010;
    mode = 2'b01;
    
    #10
    a = 4'b0100;
    b = 4'b0100;
    mode = 2'b10;

   #10
    a = 4'b0100;
    b = 4'b0100;
    mode = 2'b11;

    #10;
    $finish;
end
  initial
   begin
     $display("time : %0t,mode : %d ,a : %d ,b : %d ,cin : %d ,out : %d ,c : %d",$time,mode,a,b,cin,out,c);
     //$dumpfile(xyz.vcd);
     //$dumpvars;
     $finish;
   end
endmodule