`timescale 1ns/1ps

module scan_chain_4bit(
    input clk,
    input reset_n,
    input scan_en,
    input scan_in,
    input [3:0] data_in,
    output scan_out,
    output reg [3:0] data_out
);
    reg [3:0] scan_reg;

    always @(posedge clk or negedge reset_n) begin
        if (!reset_n) begin
            scan_reg <= 4'b0;
            data_out <= 4'b0;
        end else if (scan_en) begin
            scan_reg <= {scan_reg[2:0], scan_in};
        end else begin
            scan_reg <= data_in;
            data_out <= scan_reg;
        end
    end

    assign scan_out = scan_reg[3];
endmodule
