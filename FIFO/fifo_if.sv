interface fifo_if #(parameter DATA_WIDTH=8,
                    parameter DEPTH=16)
                   (input logic clk);
// Signals
  logic rst_n;
  logic wr_en;
  logic rd_en;

  logic [DATA_WIDTH-1:0] wdata;
  logic [DATA_WIDTH-1:0] rdata;

  logic full;
  logic empty;

  // Driver drives inputs on negative edge
  clocking drv_cb @(negedge clk);
    output rst_n;
    output wr_en;
    output rd_en;
    output wdata;
  endclocking

  // Driver modport
  modport DRIVER (clocking drv_cb);

  // Monitor accesses the interface signals directly
  modport MONITOR (
    input clk,
    input rst_n,
    input wr_en,
    input rd_en,
    input wdata,
    input rdata,
    input full,
    input empty
  );

endinterface
