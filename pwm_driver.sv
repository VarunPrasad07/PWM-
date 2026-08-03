class pwm_driver;
    virtual pwm_if       vif;
    mailbox #(pwm_transaction) gen2drv;

    function new(virtual pwm_if vif, mailbox #(pwm_transaction) gen2drv);
        this.vif     = vif;
        this.gen2drv = gen2drv;
    endfunction

    task reset();
        vif.rst_n      = 1'b0;
        vif.duty       = 8'd0;
        vif.duty_valid = 1'b0;
        repeat (4) @(posedge vif.clk);
        vif.rst_n = 1'b1;
        @(posedge vif.clk);
        $display("[DRV] reset complete at time=%0t", $time);
    endtask

    task run();
        pwm_transaction tr;
        forever begin
            gen2drv.get(tr);
            @(posedge vif.clk);
            vif.duty       <= tr.duty;
            vif.duty_valid <= 1'b0;
            // first period: let the PWM settle
            repeat (256) @(posedge vif.clk);
            // pulse duty_valid to mark the start of the clean measurement period
            vif.duty_valid <= 1'b1;
            @(posedge vif.clk);
            vif.duty_valid <= 1'b0;
            tr.display("DRV");
            // hold duty constant for a full second period (256 clocks)
            repeat (255) @(posedge vif.clk);
        end
    endtask
endclass