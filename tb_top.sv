`timescale 1ns/1ps

typedef class pwm_environment;

module tb_top;

    logic clk = 0;
    always #5 clk = ~clk;   // 100MHz

    pwm_if intf (.clk(clk));

    pwm dut (
        .clk     (clk),
        .rst_n   (intf.rst_n),
        .duty    (intf.duty),
        .pwm_out (intf.pwm_out)
    );

    pwm_environment env;

    initial begin
        env = new(intf, 20);   // 20 random + 6 directed transactions
        env.run();
        $display("[TB] simulation finished at time=%0t", $time);
        $finish;
    end

    // waveform dump for debug
    initial begin
        $dumpfile("pwm_tb.vcd");
        $dumpvars(0, tb_top);
    end

endmodule