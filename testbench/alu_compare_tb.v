`timescale 1ns/1ps

module alu_compare_tb;

    reg clk = 0;
    reg rst;
    reg enable;
    reg [7:0] A, B;
    reg [3:0] opcode;

    wire [7:0] result_base, result_lp;
    wire c1, z1, n1, v1;
    wire c2, z2, n2, v2;

    integer i;
    integer errors = 0;
    integer seed = 12345;

    always #6.25 clk = ~clk;

    // Baseline ALU
    alu_8bit_baseline baseline (
        .clk(clk),
        .rst(rst),
        .enable(enable),
        .A(A),
        .B(B),
        .opcode(opcode),
        .result(result_base),
        .carry_flag(c1),
        .zero_flag(z1),
        .negative_flag(n1),
        .overflow_flag(v1)
    );

    // Low-power ALU
    alu_8bit_lp low_power (
        .clk(clk),
        .rst(rst),
        .enable(enable),
        .A(A),
        .B(B),
        .opcode(opcode),
        .result(result_lp),
        .carry_flag(c2),
        .zero_flag(z2),
        .negative_flag(n2),
        .overflow_flag(v2)
    );

    // Generate inputs and compare outputs
    task run_test;
        input integer active_percent;
        begin
            for (i = 0; i < 1000; i = i + 1)
            begin
                @(negedge clk);

                A = $random(seed);
                B = $random(seed);
                opcode = i % 10;

                enable = ((i % 100) < active_percent);

                @(posedge clk);
                #1;

                if ({result_base,c1,z1,n1,v1} !==
                    {result_lp,c2,z2,n2,v2})
                begin
                    errors = errors + 1;
                    $display("Mismatch at time %t", $time);
                end
            end
        end
    endtask

    initial begin
        rst = 1;
        enable = 0;
        A = 0;
        B = 0;
        opcode = 0;

        repeat (2) @(negedge clk);
        rst = 0;

        $display("TEST 1: 10 percent active");
        run_test(10);

        $display("TEST 2: 50 percent active");
        run_test(50);

        $display("TEST 3: 100 percent active");
        run_test(100);

        $display("Total comparisons: 3000");
        $display("Total errors: %0d", errors);

        if (errors == 0)
            $display("PASS: Both ALUs are equivalent for tested inputs");
        else
            $display("FAIL: Output mismatch detected");

        $finish;
    end

endmodule