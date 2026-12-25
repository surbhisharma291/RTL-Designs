class fifo_base_sequence extends uvm_sequence #(fifo_seq_item);
  `uvm_object_utils(fifo_base_sequence)
  function new(string name="fifo_base_sequence");
    super.new(name);
  endfunction

  task send(bit wr, bit rd, bit [DATA_WIDTH-1:0] data=0);
    fifo_seq_item req;
    req = fifo_seq_item::type_id::create("req");
    start_item(req);
    req.rst_n = 1'b1;
    req.wr_en = wr;
    req.rd_en = rd;
    req.wdata = data;
    finish_item(req);
  endtask
endclass

class fifo_directed_sequence extends fifo_base_sequence;
  `uvm_object_utils(fifo_directed_sequence)
  function new(string name="fifo_directed_sequence");
    super.new(name);
  endfunction

  task body();
    int i;
    // Reset is driven by the driver at startup.
    // Single write/read.
    send(1,0,8'd55);
    send(0,1,0);

    // FIFO ordering.
    send(1,0,8'd10);
    send(1,0,8'd20);
    send(1,0,8'd30);
    send(1,0,8'd40);
    repeat (4) send(0,1,0);

    // Read while empty (ignored by DUT).
    send(0,1,0);

    // Fill to capacity, then attempt an extra write (ignored).
    for (i=0;i<DEPTH;i++) send(1,0,DATA_WIDTH'(i));
    send(1,0,8'hFF);

    // Drain and verify no underflow.
    repeat (DEPTH) send(0,1,0);
    send(0,1,0);

    // Simultaneous operation while FIFO is non-empty.
    send(1,0,8'd100);
    send(1,0,8'd200);
    send(1,1,8'd254);
    send(0,1,0);
    send(0,1,0);

    // Mixed traffic.
    send(1,0,8'd11);
    send(1,0,8'd22);
    send(0,1,0);
    send(1,0,8'd33);
    send(1,0,8'd44);
    repeat (3) send(0,1,0);
    send(0,0,0);
  endtask
endclass

class fifo_random_sequence extends fifo_base_sequence;
  `uvm_object_utils(fifo_random_sequence)
  function new(string name="fifo_random_sequence");
    super.new(name);
  endfunction

  task body();
    fifo_seq_item req;
    repeat (300) begin
      req = fifo_seq_item::type_id::create("req");
      start_item(req);
      if (!req.randomize())
        `uvm_error("RAND","Randomization failed")
      req.rst_n = 1'b1;
      finish_item(req);
    end
  endtask
endclass
