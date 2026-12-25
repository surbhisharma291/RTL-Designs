class fifo_driver extends uvm_driver #(fifo_seq_item);

    `uvm_component_utils(fifo_driver)

    virtual fifo_if vif;

    function new(string name = "fifo_driver",
                 uvm_component parent = null);
        super.new(name, parent);
    endfunction

    // Get virtual interface
    function void build_phase(uvm_phase phase);
        super.build_phase(phase);

        if (!uvm_config_db #(virtual fifo_if)::get(
                this, "", "vif", vif)) begin
            `uvm_fatal("DRIVER",
                       "Virtual interface not found")
        end
    endfunction

    // Initialize and drive transactions
    task run_phase(uvm_phase phase);

        fifo_seq_item req;

        // Initialize DUT input signals
        vif.wr_en = 0;
        vif.rd_en = 0;
        vif.wdata = 0;

        // Wait until reset is released
        wait (vif.rst_n == 1'b1);

        forever begin

            seq_item_port.get_next_item(req);

            // Drive signals at negative edge
            @(negedge vif.clk);

            vif.wr_en = req.wr_en;
            vif.rd_en = req.rd_en;
            vif.wdata = req.wdata;

            `uvm_info("DRIVER",
                $sformatf("wr_en=%0b rd_en=%0b wdata=%0h",
                          req.wr_en,
                          req.rd_en,
                          req.wdata),
                UVM_MEDIUM)

            // Complete the transaction
            seq_item_port.item_done();

        end
    endtask

endclass