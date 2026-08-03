class pwm_generator;
    mailbox #(pwm_transaction) gen2drv;
    int num_transactions;

    function new(mailbox #(pwm_transaction) gen2drv, int num_transactions = 20);
        this.gen2drv          = gen2drv;
        this.num_transactions = num_transactions;
    endfunction

    task run();
        pwm_transaction tr;
        // directed corner cases first
        int unsigned corners[$] = '{0, 1, 127, 128, 254, 255};
        foreach (corners[i]) begin
            tr = new();
            tr.duty = 8'(corners[i]);
            gen2drv.put(tr);
        end
        // then randoms
        repeat (num_transactions) begin
            tr = new();
            tr.duty = 8'($urandom_range(255, 0));
            gen2drv.put(tr);
        end
        $display("[GEN] done generating %0d transactions", num_transactions + 6);
    endtask
endclass