module fifo #(
    parameter DATA_WIDTH = 8,
    parameter DEPTH      = 16
)(
    input  logic                  clk,
    input  logic                  rst_n,

    input  logic                  wr_en,
    input  logic                  rd_en,
    input  logic [DATA_WIDTH-1:0] wdata,

    output logic [DATA_WIDTH-1:0] rdata,
    output logic                  full,
    output logic                  empty
);

    // FIFO storage
    logic [DATA_WIDTH-1:0] mem [0:DEPTH-1];

    // Read/write pointers
    logic [$clog2(DEPTH)-1:0] wr_ptr;
    logic [$clog2(DEPTH)-1:0] rd_ptr;

    // Number of entries currently stored
    logic [$clog2(DEPTH+1)-1:0] count;

always_ff @(posedge clk)
begin
  if(!rst_n)
   begin
   wr_ptr<=0;
   rd_ptr<=0;
   count<=0;
   rdata<=0;
   end
  else 
  begin
    if(wr_en && !full)
    begin
      mem[wr_ptr]<=wdata;
      wr_ptr+=1;
    end
    
    if (rd_en && !empty) 
    begin
      rdata<=mem[rd_ptr];
      rd_ptr+=1;
    end
    
   if (wr_en && !full && !(rd_en && !empty)) 
    count <= count + 1'b1;
   else if (rd_en && !empty && !(wr_en && !full))
    count <= count - 1'b1;
  end  
end
  assign full = (count==DEPTH);
  assign empty = (count==0);

endmodule
