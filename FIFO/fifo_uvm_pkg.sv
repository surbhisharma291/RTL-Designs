
package fifo_uvm_pkg;

    import uvm_pkg::*;
    `include "uvm_macros.svh"

    // FIFO configuration parameters
    parameter int DATA_WIDTH = 8;
    parameter int DEPTH      = 16;

    // UVM components
    `include "fifo_seq_item.sv"
    `include "fifo_sequences.sv"
    `include "fifo_sequencer.sv"
    `include "fifo_driver.sv"
    `include "fifo_monitor.sv"
    `include "fifo_scoreboard.sv"
    `include "fifo_coverage.sv"
    `include "fifo_agent.sv"
    `include "fifo_env.sv"
    `include "fifo_test.sv"

endpackage
