typedef class pwm_generator;
typedef class pwm_driver;
typedef class pwm_monitor;
typedef class pwm_scoreboard;

class pwm_environment;
    virtual pwm_if vif;
    int num_transactions;

    mailbox #(pwm_transaction) gen2drv;
    mailbox #(pwm_transaction) mon2scb;

    pwm_generator  gen;
    pwm_driver     drv;
    pwm_monitor    mon;
    pwm_scoreboard scb;

    function new(virtual pwm_if vif, int num_transactions = 20);
        this.vif = vif;
        this.num_transactions = num_transactions;
        gen2drv  = new();
        mon2scb  = new();

        gen = new(gen2drv, num_transactions);
        drv = new(vif, gen2drv);
        mon = new(vif, mon2scb);
        scb = new(mon2scb);
    endfunction

    task run();
        int total;
        total = num_transactions + 6;
        drv.reset();
        fork
            gen.run();
            drv.run();
            mon.run();
            scb.run();
        join_any

        // allow all transactions to be driven (512 clocks each: one settle
        // period + one measured period) and the last monitor window to
        // complete, then report
        repeat (total * 512 + 512) @(posedge vif.clk);
        scb.report();
    endtask
endclass