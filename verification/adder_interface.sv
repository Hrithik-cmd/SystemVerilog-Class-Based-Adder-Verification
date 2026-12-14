interface adder_interface;
    logic [7:0] a;
    logic [7:0] b;
    logic [8:0] sum;
    
    modport driver(
        output a,b
    );
    
    modport monitor(
        input a, b, sum
    );
endinterface
