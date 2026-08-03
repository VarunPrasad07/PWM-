class pwm_monitor;
    virtual pwm_if       vif;
    mailbox #(pwm_transaction) mon2scb;

    function new(virtual pwm_if vif, mailbox #(pwm_transaction) mon2scb);
        this.vif     = vif;
        this.mon2scb = mon2scb;
    endfunction

    task run();
        forever begin
            pwm_transaction tr;
            bit [15:0] high_count;
            bit [7:0] sampled_duty;

            // wait for the driver's duty_valid pulse marking a clean window
            while (!vif.duty_valid) @(posedge vif.clk);
            sampled_duty = vif.duty;
            high_count   = 0;

            // measure one full 256-cycle window (duty is stable throughout)
            for (int i = 0; i < 256; i++) begin
                if (vif.pwm_out) high_count++;
                @(posedge vif.clk);
            end

            tr                 = new();
            tr.duty            = sampled_duty;
            tr.meas_high_count = high_count;
            $display("[MON] time=%0t duty=%0d measured_high_count=%0d", $time, sampled_duty, high_count);
            mon2scb.put(tr);
        end
    endtask
endclass