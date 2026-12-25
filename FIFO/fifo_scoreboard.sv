class fifo_scoreboard extends uvm_scoreboard;

    `uvm_component_utils(fifo_scoreboard)

    // Analysis implementation port
    uvm_analysis_imp #(fifo_seq_item, fifo_scoreboard) analysis_export;

    // Reference FIFO
    bit [DATA_WIDTH-1:0] model_q[$];

    // Counters
    int unsigned read_checks;
    int unsigned write_checks;
    int unsigned errors;
    int unsigned reset_count;


    // Constructor
    function new(string name = "fifo_scoreboard",
                 uvm_component parent = null);

        super.new(name, parent);

        analysis_export = new("analysis_export", this);

        read_checks  = 0;
        write_checks = 0;
        errors       = 0;
        reset_count  = 0;

    endfunction


    // ==========================================
    // RECEIVE TRANSACTIONS FROM MONITOR
    // ==========================================

    function void write(fifo_seq_item tr);

        bit do_write;
        bit do_read;

        bit expected_full;
        bit expected_empty;

        bit [DATA_WIDTH-1:0] expected;


        // ======================================
        // RESET CHECK
        // ======================================

        if (!tr.rst_n) begin

            model_q.delete();

            reset_count++;

            `uvm_info("FIFO_SB",
                "Reset detected. Reference FIFO cleared.",
                UVM_MEDIUM)

            return;

        end


        // ======================================
        // CHECK FULL AND EMPTY FLAGS
        // ======================================

        expected_full = (model_q.size() == DEPTH);
        expected_empty = (model_q.size() == 0);

        if (tr.full !== expected_full) begin

            errors++;

            `uvm_error("FIFO_SB",
                $sformatf(
                    "FULL FLAG MISMATCH: DUT=%0b EXPECTED=%0b OCCUPANCY=%0d",
                    tr.full,
                    expected_full,
                    model_q.size()
                ))

        end


        if (tr.empty !== expected_empty) begin

            errors++;

            `uvm_error("FIFO_SB",
                $sformatf(
                    "EMPTY FLAG MISMATCH: DUT=%0b EXPECTED=%0b OCCUPANCY=%0d",
                    tr.empty,
                    expected_empty,
                    model_q.size()
                ))

        end


        // ======================================
        // DETERMINE ACCEPTED OPERATIONS
        // ======================================

        do_write = tr.wr_en && (model_q.size() < DEPTH);
        do_read  = tr.rd_en && (model_q.size() > 0);


        // ======================================
        // READ CHECK
        // ======================================

        if (do_read) begin

            if (model_q.size() == 0) begin

                errors++;

                `uvm_error("FIFO_SB",
                    "READ ACCEPTED BUT REFERENCE FIFO IS EMPTY")

            end
            else begin

                // Get expected FIFO output
                expected = model_q.pop_front();

                read_checks++;

                // Compare DUT output with expected data
                if (tr.rdata !== expected) begin

                    errors++;

                    `uvm_error("FIFO_SB",
                        $sformatf(
                            "DATA MISMATCH: EXPECTED=%0h ACTUAL=%0h",
                            expected,
                            tr.rdata
                        ))

                end
                else begin

                    `uvm_info("FIFO_SB",
                        $sformatf(
                            "READ PASS: DATA=%0h",
                            tr.rdata
                        ),
                        UVM_MEDIUM)

                end

            end

        end


        // ======================================
        // WRITE CHECK
        // ======================================

        if (do_write) begin

            if (model_q.size() < DEPTH) begin

                model_q.push_back(tr.wdata);

                write_checks++;

                `uvm_info("FIFO_SB",
                    $sformatf(
                        "WRITE PASS: DATA=%0h",
                        tr.wdata
                    ),
                    UVM_MEDIUM)

            end
            else begin

                errors++;

                `uvm_error("FIFO_SB",
                    "WRITE ACCEPTED BUT REFERENCE FIFO IS FULL")

            end

        end


        // ======================================
        // CHECK REFERENCE FIFO CAPACITY
        // ======================================

        if (model_q.size() > DEPTH) begin

            errors++;

            `uvm_error("FIFO_SB",
                "REFERENCE FIFO EXCEEDED MAXIMUM DEPTH")

        end

    endfunction


    // ==========================================
    // REPORT PHASE
    // ==========================================

    function void report_phase(uvm_phase phase);

        super.report_phase(phase);

        `uvm_info("FIFO_SB",
            "========== FIFO SCOREBOARD REPORT ==========",
            UVM_NONE)

        `uvm_info("FIFO_SB",
            $sformatf("Total Writes Checked = %0d", write_checks),
            UVM_NONE)

        `uvm_info("FIFO_SB",
            $sformatf("Total Reads Checked  = %0d", read_checks),
            UVM_NONE)

        `uvm_info("FIFO_SB",
            $sformatf("Total Resets         = %0d", reset_count),
            UVM_NONE)

        `uvm_info("FIFO_SB",
            $sformatf("Total Errors         = %0d", errors),
            UVM_NONE)

        `uvm_info("FIFO_SB",
            $sformatf("Remaining Queue Items = %0d", model_q.size()),
            UVM_NONE)

        `uvm_info("FIFO_SB",
            "==============================================",
            UVM_NONE)

    endfunction

endclass
