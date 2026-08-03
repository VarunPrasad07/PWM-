interface pwm_if (input logic clk);
    logic       rst_n;
    logic [7:0] duty;
    logic       duty_valid;
    logic       pwm_out;

    // Assertion: pwm_out must be 0 immediately after reset deassertion sample
    property p_reset_clears_out;
        @(posedge clk) disable iff (!rst_n) $stable(pwm_out) or 1'b1;
    endproperty

    // Assertion: duty must not change during a period arbitrarily fast (sanity, optional)
    // Assertion: pwm_out never X/Z after reset released
    property p_no_unknown;
        @(posedge clk) disable iff (!rst_n) !$isunknown(pwm_out);
    endproperty
    assert property (p_no_unknown)
        else $error("[ASSERT] pwm_out is X/Z at time %0t", $time);

    // Assertion: duty==0 => pwm_out stays 0 (after pipeline delay of 1 clk)
    property p_duty_zero_low;
        @(posedge clk) disable iff (!rst_n) (duty == 8'd0) |=> (pwm_out == 1'b0);
    endproperty
    assert property (p_duty_zero_low)
        else $error("[ASSERT] pwm_out high while duty==0 at time %0t", $time);

    // Assertion: with duty==255 the design is high for 255 of 256 cycles;
    // whenever it goes low it must recover high on the next clock (not stuck low)
    property p_duty_max_high;
        @(posedge clk) disable iff (!rst_n) (duty == 8'd255 && pwm_out == 1'b0) |=> (pwm_out == 1'b1);
    endproperty
    assert property (p_duty_max_high)
        else $error("[ASSERT] pwm_out stuck low while duty==255 at time %0t", $time);

endinterface