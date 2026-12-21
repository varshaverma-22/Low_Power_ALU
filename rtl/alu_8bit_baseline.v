`timescale 1ns/1ps

module alu_8bit_baseline (
    input clk,
    input rst,
    input enable,
    input [7:0] A,
    input [7:0] B,
    input [3:0] opcode,

    output reg [7:0] result,
    output reg carry_flag,
    output reg zero_flag,
    output reg negative_flag,
    output reg overflow_flag
);

    wire [7:0] result_c;
    wire carry_c, zero_c, negative_c, overflow_c;

    // Normal ALU without input isolation
    alu core (
        .A(A),
        .B(B),
        .opcode(opcode),
        .result(result_c),
        .carry_flag(carry_c),
        .zero_flag(zero_c),
        .negative_flag(negative_c),
        .overflow_flag(overflow_c)
    );

    // Same output registers as the low-power ALU
    always @(posedge clk) begin
        if (rst) begin
            result        <= 8'b0;
            carry_flag    <= 1'b0;
            zero_flag     <= 1'b0;
            negative_flag <= 1'b0;
            overflow_flag <= 1'b0;
        end
        else if (enable) begin
            result        <= result_c;
            carry_flag    <= carry_c;
            zero_flag     <= zero_c;
            negative_flag <= negative_c;
            overflow_flag <= overflow_c;
        end
    end

endmodule