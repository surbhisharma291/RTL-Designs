class fifo_seq_item extends uvm_sequence_item;

  rand bit wr_en;
  rand bit rd_en;
  rand bit [DATA_WIDTH-1:0] wdata;

  bit rst_n;

  // DUT outputs
  logic [DATA_WIDTH-1:0] rdata;
  logic full;
  logic empty;

  `uvm_object_utils_begin(fifo_seq_item)
    `uvm_field_int(wr_en, UVM_ALL_ON)
    `uvm_field_int(rd_en, UVM_ALL_ON)
    `uvm_field_int(wdata, UVM_ALL_ON)
    `uvm_field_int(rst_n, UVM_ALL_ON)
    `uvm_field_int(rdata, UVM_ALL_ON)
    `uvm_field_int(full, UVM_ALL_ON)
    `uvm_field_int(empty, UVM_ALL_ON)
  `uvm_object_utils_end

  function new(string name = "fifo_seq_item");
    super.new(name);
  endfunction

  constraint legal_controls_c {
    wr_en inside {0,1};
    rd_en inside {0,1};
  }

endclass
