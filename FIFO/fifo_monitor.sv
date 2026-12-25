class fifo_monitor extends uvm_monitor;

    `uvm_component_utils(fifo_monitor)

    // Virtual interface
    virtual fifo_if vif;

    // Analysis port to broadcast transactions
    uvm_analysis_port #(fifo_seq_item) ap;

    // Constructor
    function new(string name = "fifo_monitor",
                 uvm_component parent = null);

        super.new(name, parent);

        ap = new("ap", this);

    endfunction

    // Build phase
    function void build_phase(uvm_phase phase);

        super.build_phase(phase);

        if (!uvm_config_db #(virtual fifo_if)::get(
                this, "", "vif", vif)) begin

            `uvm_fatal("MONITOR",
                       "Virtual interface not found")

        end

    endfunction

    // Run phase
    task run_phase(uvm_phase phase);

        fifo_seq_item tr;

        forever begin

            // Observe at positive clock edge
            @(posedge vif.clk);

            // Create transaction
            tr = fifo_seq_item::type_id::create("tr", this);

            // Capture reset
            tr.rst_n = vif.rst_n;

            if (!vif.rst_n) begin

                tr.wr_en = 0;
                tr.rd_en = 0;
                tr.wdata = 0;
                tr.rdata = 0;
                tr.full  = 0;
                tr.empty = 1;

                ap.write(tr);

                continue;

            end

            // Capture FIFO inputs and status
            tr.wr_en = vif.wr_en;
            tr.rd_en = vif.rd_en;
            tr.wdata = vif.wdata;

            tr.full  = vif.full;
            tr.empty = vif.empty;

            // Capture read data after sequential update
            #1step;

            tr.rdata = vif.rdata;

            // Send transaction to analysis subscribers
            ap.write(tr);

        end

    endtask

endclass
