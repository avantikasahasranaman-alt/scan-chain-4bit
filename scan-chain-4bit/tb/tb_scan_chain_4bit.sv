`timescale 1ns/1ps

module tb_scan_chain_4bit;
    reg clk = 0;
    reg reset_n = 1;
    reg scan_en = 0;
    reg scan_in = 0;
    reg [3:0] data_in = 0;
    wire scan_out;
    wire [3:0] data_out;

    scan_chain_4bit dut (
        .clk(clk), .reset_n(reset_n), .scan_en(scan_en),
        .scan_in(scan_in), .data_in(data_in),
        .scan_out(scan_out), .data_out(data_out)
    );

    always #5 clk = ~clk;

    // Drive on the falling edge and sample after the rising-edge updates.
    task automatic shift_and_check(
        input bit serial_in,
        input bit expected_serial_out,
        input [3:0] expected_register
    );
        @(negedge clk);
        scan_en = 1;
        scan_in = serial_in;
        if (scan_out !== expected_serial_out)
            $fatal(1, "Serial readout mismatch before shift at %0t", $time);
        @(posedge clk);
        #1;
        if (dut.scan_reg !== expected_register ||
            scan_out !== expected_register[3] || data_out !== 4'h0)
            $fatal(1, "Shift or output-hold mismatch at %0t", $time);
    endtask

    initial begin
        $dumpfile("scan_chain_4bit.vcd");
        $dumpvars(0, tb_scan_chain_4bit);

        // Assert reset between rising clock edges.
        #2 reset_n = 0;
        #1;
        if ({dut.scan_reg, data_out, scan_out} !== 9'b0)
            $fatal(1, "Initial asynchronous reset failed");

        @(negedge clk);
        reset_n = 1;
        data_in = 4'hA;
        @(posedge clk);
        #1;
        if (dut.scan_reg !== 4'hA || data_out !== 4'h0 || scan_out !== 1'b1)
            $fatal(1, "Initial functional load failed");

        // Shift 1, 0, 1, 1 to load 1011 and read out the original 1010.
        shift_and_check(1, 1, 4'h5);
        shift_and_check(0, 0, 4'hA);
        shift_and_check(1, 1, 4'h5);
        shift_and_check(1, 0, 4'hB);

        @(negedge clk);
        scan_en = 0;
        data_in = 4'h0;
        @(posedge clk);
        #1;
        if (data_out !== 4'hB || dut.scan_reg !== 4'h0 || scan_out !== 1'b0)
            $fatal(1, "Functional capture after scan failed");

        #1 reset_n = 0;
        #1;
        if ({dut.scan_reg, data_out, scan_out} !== 9'b0)
            $fatal(1, "Asynchronous clear of captured output failed");

        $display("PASS: asynchronous reset, functional load/capture, serial shift and readout");
        $finish;
    end
endmodule
