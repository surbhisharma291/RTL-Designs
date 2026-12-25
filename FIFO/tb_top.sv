
`timescale 1ns/1ps

module tb_top;

    import uvm_pkg::*;
    import fifo_uvm_pkg::*;

    logic clk = 0;

    always #5 clk = ~clk;

    fifo_if #(DATA_WIDTH, DEPTH) vif(clk);

    fifo #(
        .DATA_WIDTH(DATA_WIDTH),
        .DEPTH(DEPTH)
    ) dut (
        .clk   (clk),
        .rst_n (vif.rst_n),
        .wr_en (vif.wr_en),
        .rd_en (vif.rd_en),
        .wdata (vif.wdata),
        .rdata (vif.rdata),
        .full  (vif.full),
        .empty (vif.empty)
    );

    initial begin

        vif.rst_n = 0;
        vif.wr_en = 0;
        vif.rd_en = 0;
        vif.wdata = 0;

        repeat (5) @(negedge clk);

        vif.rst_n = 1;

        $display("[%0t] FIFO RESET DEASSERTED", $time);

    end

    // UVM configuration and test execution
    initial begin

        $display(" FIFO UVM TESTBENCH STARTED");
 
        uvm_config_db#(
            virtual fifo_if #(DATA_WIDTH, DEPTH)
        )::set(null, "*", "vif", vif);

        run_test("fifo_test");

        $display(" FIFO UVM TEST COMPLETED");
 
    end

    initial begin

        $dumpfile("dump.vcd");
        $dumpvars(0, tb_top);

    end

endmodule
