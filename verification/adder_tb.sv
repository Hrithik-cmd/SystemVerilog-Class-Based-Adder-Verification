import adder_verification_pkg::*;
`timescale 1ns / 1ps
module adder_tb;
logic [7:0] a;
logic [7:0] b;
logic [8:0] sum;
//instance of adder interface
adder_interface intf();

//mailbox for generator to driver
mailbox #(adder_transaction) gen_drv;

//mailbox for monitor to scoreboard
mailbox #(adder_transaction) mon_scb;

// Generator and driver handles
adder_generator gen;
adder_driver drv;
adder_monitor mon;
adder_scoreboard scb;

//instance of adder
adder dut(
        .a(intf.a),
        .b(intf.b),
        .sum(intf.sum)
);

initial begin
    // Create mailbox object
    gen_drv = new();
    mon_scb = new();
    // Create generator and driver objects
    gen = new(gen_drv);
    drv = new(intf, gen_drv);
    mon = new(intf, mon_scb);
    scb = new(mon_scb);

    // Start components parallely
    fork
        drv.run();
        mon.run();
        scb.run();
    join_none

    // Start generator
    gen.run();

    // Allow final transaction to be processed
    #32;

    //Report of scoreboard
    scb.report();
    $display("Test completed.");
    $finish;
end

endmodule
