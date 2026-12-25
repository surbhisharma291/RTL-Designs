
class fifo_coverage extends uvm_subscriber #(fifo_seq_item);

    `uvm_component_utils(fifo_coverage)

    bit wr_en;
    bit rd_en;
    bit full;
    bit empty;

    // Embedded covergroup
    covergroup fifo_cg;

        option.per_instance = 1;

        cp_operation: coverpoint {wr_en, rd_en} {
            bins idle         = {2'b00};
            bins write        = {2'b10};
            bins read         = {2'b01};
            bins simultaneous = {2'b11};
        }

        cp_full: coverpoint full {
            bins not_full = {0};
            bins full     = {1};
        }

        cp_empty: coverpoint empty {
            bins not_empty = {0};
            bins empty     = {1};
        }

        operation_full: cross cp_operation, cp_full;
        operation_empty: cross cp_operation, cp_empty;

    endgroup

    // Constructor
    function new(string name = "fifo_coverage",
                 uvm_component parent = null);

        super.new(name, parent);
        fifo_cg = new();

    endfunction

    // Receives transactions from monitor
    function void write(fifo_seq_item t);

    if (!t.rst_n)
        return;

    wr_en = t.wr_en;
    rd_en = t.rd_en;
    full  = t.full;
    empty = t.empty;

    fifo_cg.sample();

endfunction

    // Display coverage
    function void report_phase(uvm_phase phase);

        super.report_phase(phase);

        `uvm_info("FIFO_COVERAGE",
            $sformatf("Functional Coverage = %0.2f%%",
                      fifo_cg.get_coverage()),
            UVM_NONE)


         fifo_cg.get_inst_coverage();

    endfunction

endclass
