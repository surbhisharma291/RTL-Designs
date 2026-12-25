
class fifo_test extends uvm_test;

    `uvm_component_utils(fifo_test)

    fifo_env env;

    virtual fifo_if vif;

    function new(string name = "fifo_test",
                 uvm_component parent = null);
        super.new(name, parent);
    endfunction

    function void build_phase(uvm_phase phase);
        super.build_phase(phase);

        env = fifo_env::type_id::create("env", this);

        if (!uvm_config_db #(virtual fifo_if)::get(
                this, "", "vif", vif)) begin

            `uvm_fatal("TEST",
                       "Virtual interface not found in test")

        end

    endfunction

    task run_phase(uvm_phase phase);

        fifo_directed_sequence directed_seq;
        fifo_random_sequence random_seq;

        phase.raise_objection(this);

        // Directed sequence
        directed_seq =
            fifo_directed_sequence::type_id::create("directed_seq");

        directed_seq.start(env.agt.sequencer);

        // Random sequence
        random_seq =
            fifo_random_sequence::type_id::create("random_seq");

        random_seq.start(env.agt.sequencer);

        // Allow monitor to capture final transactions
        repeat (3) @(posedge vif.clk);

        phase.drop_objection(this);

    endtask

endclass
