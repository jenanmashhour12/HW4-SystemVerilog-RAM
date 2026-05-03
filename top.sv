`timescale 1ns/1ps
`default_nettype none

`include "mem_if.sv"
`include "mem_pkg.sv"
`include "my_mem.sv"
`include "test.sv"

module top;

   bit clk;

   initial clk = 0;

   always #50 clk = ~clk;

   mem_if mem_bus(clk);

   my_mem dut(mem_bus.DUT);

   test tb(mem_bus.TEST);

   initial begin
      $vcdplusfile("hw4.vpd");
      $vcdpluson(0, top);
   end

endmodule

`default_nettype wire
