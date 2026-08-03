class pwm_scoreboard;
    mailbox #(pwm_transaction) mon2scb;
    int pass_count, fail_count;

    function new(mailbox #(pwm_transaction) mon2scb);
        this.mon2scb = mon2scb;
    endfunction

    task run();
        pwm_transaction tr;
        forever begin
            mon2scb.get(tr);
            // expected HIGH count == duty value (comparator: counter < duty over 256-cycle wrap)
            if (tr.meas_high_count == 16'(tr.duty)) begin
                pass_count++;
                $display("[SCB] PASS duty=%0d expected=%0d got=%0d", tr.duty, tr.duty, tr.meas_high_count);
            end else begin
                fail_count++;
                $error("[SCB] FAIL duty=%0d expected=%0d got=%0d", tr.duty, tr.duty, tr.meas_high_count);
            end
        end
    endtask

    function void report();
        $display("=================================");
        $display("[SCB] TOTAL PASS=%0d FAIL=%0d", pass_count, fail_count);
        $display("=================================");
    endfunction
endclass