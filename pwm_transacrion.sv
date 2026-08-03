class pwm_transaction;
    rand bit [7:0]  duty;
    bit     [15:0]  meas_high_count;  // used by monitor->scoreboard for measured HIGH cycles

    constraint c_duty { duty inside {[0:255]}; }

    function void display(string tag);
        $display("[%s] time=%0t duty=%0d meas_high_count=%0d", tag, $time, duty, meas_high_count);
    endfunction
endclass