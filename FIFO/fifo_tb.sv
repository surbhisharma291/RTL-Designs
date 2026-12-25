`timescale 1ns/1ps

module tb_fifo;

    // =========================================================
    // PARAMETERS
    // =========================================================
    parameter DATA_WIDTH = 8;
    parameter DEPTH      = 16;


    // =========================================================
    // TESTBENCH SIGNALS
    // =========================================================
    logic                  clk;
    logic                  rst_n;

    logic                  wr_en;
    logic                  rd_en;
    logic [DATA_WIDTH-1:0] wdata;

    logic [DATA_WIDTH-1:0] rdata;
    logic                  full;
    logic                  empty;


    // =========================================================
    // DUT
    // =========================================================
    fifo #(
        .DATA_WIDTH(DATA_WIDTH),
        .DEPTH(DEPTH)
    ) dut (
        .clk   (clk),
        .rst_n (rst_n),

        .wr_en (wr_en),
        .rd_en (rd_en),
        .wdata (wdata),

        .rdata (rdata),
        .full  (full),
        .empty (empty)
    );


    // =========================================================
    // CLOCK GENERATION
    // 10 ns clock period = 100 MHz
    // =========================================================
    initial begin
        clk = 0;

        forever #5 clk = ~clk;
    end


    // =========================================================
    // VARIABLES FOR TESTING
    // =========================================================
    integer pass_count;
    integer fail_count;

    integer i;

    logic [DATA_WIDTH-1:0] expected_data;


    // =========================================================
    // TASK: RESET FIFO
    // =========================================================
    task reset_fifo;
        begin

            rst_n = 0;
            wr_en = 0;
            rd_en = 0;
            wdata = 0;

            repeat (2) @(posedge clk);

            rst_n = 1;

            @(posedge clk);

            $display("");
            $display("========================================");
            $display("FIFO RESET COMPLETE");
            $display("========================================");

        end
    endtask


    // =========================================================
    // TASK: WRITE ONE DATA ITEM
    // =========================================================
    task write_fifo(input logic [DATA_WIDTH-1:0] data);
        begin

            @(negedge clk);

            wr_en = 1;
            wdata = data;

            @(posedge clk);

            @(negedge clk);

            wr_en = 0;

            $display("[%0t] WRITE : %0d", $time, data);

        end
    endtask


    // =========================================================
    // TASK: READ ONE DATA ITEM
    // =========================================================
    task read_fifo(output logic [DATA_WIDTH-1:0] data);
        begin

            @(negedge clk);

            rd_en = 1;

            @(posedge clk);

            #1;

            data = rdata;

            @(negedge clk);

            rd_en = 0;

            $display("[%0t] READ  : %0d", $time, data);

        end
    endtask


    // =========================================================
    // TASK: CHECK READ DATA
    // =========================================================
    task check_read(input logic [DATA_WIDTH-1:0] expected);
        begin

            read_fifo(expected_data);

            if (expected_data === expected) begin

                $display("          PASS: Expected = %0d, Actual = %0d",
                         expected,
                         expected_data);

                pass_count = pass_count + 1;

            end
            else begin

                $display("          FAIL: Expected = %0d, Actual = %0d",
                         expected,
                         expected_data);

                fail_count = fail_count + 1;

            end

        end
    endtask


    // =========================================================
    // TASK: CHECK EMPTY
    // =========================================================
    task check_empty;
        begin

            if (empty === 1'b1) begin

                $display("          PASS: EMPTY = 1");

                pass_count = pass_count + 1;

            end
            else begin

                $display("          FAIL: EMPTY should be 1");

                fail_count = fail_count + 1;

            end

        end
    endtask


    // =========================================================
    // TASK: CHECK FULL
    // =========================================================
    task check_full;
        begin

            if (full === 1'b1) begin

                $display("          PASS: FULL = 1");

                pass_count = pass_count + 1;

            end
            else begin

                $display("          FAIL: FULL should be 1");

                fail_count = fail_count + 1;

            end

        end
    endtask


    // =========================================================
    // MAIN TEST
    // =========================================================
    initial begin

        pass_count = 0;
        fail_count = 0;

        // -----------------------------------------------------
        // Initial values
        // -----------------------------------------------------
        rst_n = 0;
        wr_en = 0;
        rd_en = 0;
        wdata = 0;


        // =====================================================
        // TEST 1 : RESET
        // =====================================================

        $display("");
        $display("########################################");
        $display("TEST 1 : RESET");
        $display("########################################");

        reset_fifo();

        check_empty();


        // =====================================================
        // TEST 2 : SINGLE WRITE / READ
        // =====================================================

        $display("");
        $display("########################################");
        $display("TEST 2 : SINGLE WRITE / READ");
        $display("########################################");

        write_fifo(8'd55);

        check_read(8'd55);

        check_empty();


        // =====================================================
        // TEST 3 : MULTIPLE WRITE / FIFO ORDER
        // =====================================================

        $display("");
        $display("########################################");
        $display("TEST 3 : MULTIPLE WRITE / FIFO ORDER");
        $display("########################################");

        write_fifo(8'd10);
        write_fifo(8'd20);
        write_fifo(8'd30);
        write_fifo(8'd40);

        check_read(8'd10);
        check_read(8'd20);
        check_read(8'd30);
        check_read(8'd40);

        check_empty();


        // =====================================================
        // TEST 4 : READ WHEN EMPTY
        // =====================================================

        $display("");
        $display("########################################");
        $display("TEST 4 : READ WHEN EMPTY");
        $display("########################################");

        check_empty();

        @(negedge clk);

        rd_en = 1;

        @(posedge clk);

        #1;

        @(negedge clk);

        rd_en = 0;

        if (empty === 1'b1) begin

            $display("          PASS: FIFO remained EMPTY");

            pass_count = pass_count + 1;

        end
        else begin

            $display("          FAIL: FIFO should remain EMPTY");

            fail_count = fail_count + 1;

        end


        // =====================================================
        // TEST 5 : FILL FIFO COMPLETELY
        // =====================================================

        $display("");
        $display("########################################");
        $display("TEST 5 : FILL FIFO");
        $display("########################################");

        for (i = 0; i < DEPTH; i = i + 1) begin

            write_fifo(i);

        end

        check_full();


        // =====================================================
        // TEST 6 : WRITE WHEN FULL
        // =====================================================

        $display("");
        $display("########################################");
        $display("TEST 6 : WRITE WHEN FULL");
        $display("########################################");

        write_fifo(8'hFF);

        if (full === 1'b1) begin

            $display("          PASS: FIFO remained FULL");

            pass_count = pass_count + 1;

        end
        else begin

            $display("          FAIL: FIFO should remain FULL");

            fail_count = fail_count + 1;

        end


        // =====================================================
        // TEST 7 : READ ALL DATA
        // =====================================================

        $display("");
        $display("########################################");
        $display("TEST 7 : READ ALL DATA");
        $display("########################################");

        for (i = 0; i < DEPTH; i = i + 1) begin

            check_read(i);

        end

        check_empty();


        // =====================================================
        // TEST 8 : SIMULTANEOUS READ AND WRITE
        // =====================================================

        $display("");
        $display("########################################");
        $display("TEST 8 : SIMULTANEOUS READ / WRITE");
        $display("########################################");


        // Put some data into FIFO
        write_fifo(8'd100);
        write_fifo(8'd200);


        // Simultaneous read and write
        @(negedge clk);

        wr_en = 1;
        rd_en = 1;
        wdata = 8'd300;

        @(posedge clk);

        #1;

        // The first value should be read
        if (rdata === 8'd100) begin

            $display("          PASS: Simultaneous READ = %0d",
                     rdata);

            pass_count = pass_count + 1;

        end
        else begin

            $display("          FAIL: Expected READ = 100, Got = %0d",
                     rdata);

            fail_count = fail_count + 1;

        end


        @(negedge clk);

        wr_en = 0;
        rd_en = 0;


        // Check remaining data
        check_read(8'd200);

        check_read(8'd300);

        check_empty();


        // =====================================================
        // TEST 9 : MIXED OPERATIONS
        // =====================================================

        $display("");
        $display("########################################");
        $display("TEST 9 : MIXED OPERATIONS");
        $display("########################################");

        write_fifo(8'd11);
        write_fifo(8'd22);

        check_read(8'd11);

        write_fifo(8'd33);
        write_fifo(8'd44);

        check_read(8'd22);
        check_read(8'd33);
        check_read(8'd44);

        check_empty();


        // =====================================================
        // FINAL RESULT
        // =====================================================

        $display("");
        $display("========================================");
        $display("             TEST SUMMARY");
        $display("========================================");

        $display("PASS COUNT = %0d", pass_count);
        $display("FAIL COUNT = %0d", fail_count);

        if (fail_count == 0) begin

            $display("");
            $display("****************************************");
            $display("       ALL TESTS PASSED !!!");
            $display("****************************************");

        end
        else begin

            $display("");
            $display("!!!!!!!!!!!!!!!!!!!!!!!!!!!!!!!!!!!!!!!!");
            $display("       SOME TESTS FAILED");
            $display("!!!!!!!!!!!!!!!!!!!!!!!!!!!!!!!!!!!!!!!!");

        end


        #20;

        $finish;

    end


    // =========================================================
    // WAVEFORM
    // =========================================================
    initial begin

        $dumpfile("waveform.vcd");

        $dumpvars(0, tb_fifo);

    end


// =========================================================
// SYSTEMVERILOG ASSERTIONS
// =========================================================

// ---------------------------------------------------------
// A1: During reset, FIFO count must be zero
// ---------------------------------------------------------
assert property (
    @(posedge clk)
    !rst_n |-> (dut.count == 0)
)
else $error("A1 FAILED: FIFO count is not zero during reset");


// ---------------------------------------------------------
// A2: During reset, FIFO must be empty
// ---------------------------------------------------------
assert property (
    @(posedge clk)
    !rst_n |-> empty
)
else $error("A2 FAILED: FIFO is not EMPTY during reset");


// ---------------------------------------------------------
// A3: During reset, FIFO must not be full
// ---------------------------------------------------------
assert property (
    @(posedge clk)
    !rst_n |-> !full
)
else $error("A3 FAILED: FIFO is FULL during reset");


// ---------------------------------------------------------
// A4: EMPTY must mean count == 0
// ---------------------------------------------------------
assert property (
    @(posedge clk)
    empty |-> (dut.count == 0)
)
else $error("A4 FAILED: EMPTY=1 but count is not zero");


// ---------------------------------------------------------
// A5: FULL must mean count == DEPTH
// ---------------------------------------------------------
assert property (
    @(posedge clk)
    full |-> (dut.count == DEPTH)
)
else $error("A5 FAILED: FULL=1 but count != DEPTH");


// ---------------------------------------------------------
// A6: FIFO cannot be FULL and EMPTY at the same time
// ---------------------------------------------------------
assert property (
    @(posedge clk)
    !(full && empty)
)
else $error("A6 FAILED: FIFO is FULL and EMPTY simultaneously");


// ---------------------------------------------------------
// A7: Count must never exceed DEPTH
// ---------------------------------------------------------
assert property (
    @(posedge clk)
    dut.count <= DEPTH
)
else $error("A7 FAILED: FIFO count exceeded DEPTH");


// ---------------------------------------------------------
// A8: Count can never be negative
// ---------------------------------------------------------
// count is an unsigned logic vector, but this assertion
// still documents the FIFO requirement.
// ---------------------------------------------------------
assert property (
    @(posedge clk)
    dut.count >= 0
)
else $error("A8 FAILED: FIFO count became negative");

endmodule