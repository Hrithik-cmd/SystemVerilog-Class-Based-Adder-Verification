`timescale 1ns / 1ps
package adder_verification_pkg;
    // Transaction class
    class adder_transaction;
        rand bit [7:0] a;
        rand bit [7:0] b;
        bit [8:0] sum;
    endclass


    // Generator class
    class adder_generator;

        mailbox #(adder_transaction) gen_drv;

        function new(mailbox #(adder_transaction) gen_drv);
            this.gen_drv = gen_drv;
        endfunction

        task run();
            adder_transaction tr;

            //constraint transaction
            for(int i=0 ; i<7 ; i++) begin
                tr = new();
                case (i)
                     0: begin tr.a = 8'd0; tr.b = 8'd0; end
                     1: begin tr.a = 8'd0; tr.b = 8'd255; end
                     2: begin tr.a = 8'd255; tr.b = 8'd0; end
                     3: begin tr.a = 8'd255; tr.b = 8'd255; end
                     4: begin tr.a = 8'd0; tr.b = 8'd1; end
                     5: begin tr.a = 8'd1; tr.b = 8'd0; end
                endcase
                gen_drv.put(tr);
            end
            //Random transaction
            for(int i=0 ; i<25 ; i++) begin
                tr = new();
                if(!tr.randomize()) begin //automatically run tr.randomize then check the condition
                    $fatal(1, "Randomization failed"); //if successfull, tr.randomize returns 1;
                end
                gen_drv.put(tr);
            end
        endtask

    endclass


    // Driver class
    class adder_driver;

        virtual adder_interface.driver vif;
        mailbox #(adder_transaction) gen_drv;

        function new(
            virtual adder_interface.driver vif,
            mailbox #(adder_transaction) gen_drv
        );
            this.vif = vif;
            this.gen_drv = gen_drv;
        endfunction

        task run();
            adder_transaction tr;

            forever begin
                gen_drv.get(tr);

                vif.a = tr.a;
                vif.b = tr.b;

                #1;
            end
        endtask

    endclass

    // Monitor class
    class adder_monitor;
        virtual adder_interface.monitor vif;

        mailbox #(adder_transaction) mon_scb;

        function new(
            virtual adder_interface.monitor vif,
            mailbox #(adder_transaction) mon_scb
        );
        this.vif = vif;
        this.mon_scb = mon_scb;
        endfunction

        task run();
            adder_transaction tr;
            forever @(vif.a or vif.b) begin
                tr = new();
                #1ps;
                tr.a = vif.a;
                tr.b = vif.b;
                tr.sum = vif.sum;
                mon_scb.put(tr);
            end
        endtask
    endclass

    //Scoreboard
    class adder_scoreboard;
        adder_transaction tr;
        mailbox #(adder_transaction) mon_scb;
        bit [8:0] sum_ideal;
        int pass_count;
        int fail_count;

        function new(mailbox #(adder_transaction) mon_scb);
            this.mon_scb = mon_scb;
        endfunction

        task run();
            forever begin
                mon_scb.get(tr);
                sum_ideal = {1'b0, tr.a} + {1'b0, tr.b};
                if(sum_ideal !== tr.sum) begin
                    fail_count++;
                    $display("[%0t],Fail|A=%0d|B=%0d|Expected Sum=%0d|Sum=%0d ", $time, tr.a, tr.b, sum_ideal, tr.sum);
                end
                else begin
                    pass_count++;
                    $display("[%0t],Pass|A=%0d|B=%0d|Sum=%0d ", $time, tr.a, tr.b, tr.sum);
                end
            end
        endtask

        function void report();

        $display("\n========== SCOREBOARD REPORT ==========");
        $display("Passed transactions : %0d", pass_count);
        $display("Failed transactions : %0d", fail_count);
        $display("Total transactions  : %0d", pass_count + fail_count);

        if (fail_count == 0)
            $display("RESULT: TEST PASSED");
        else
            $display("RESULT: TEST FAILED");

        $display("=======================================\n");

        endfunction
    endclass

endpackage
