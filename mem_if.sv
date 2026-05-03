`default_nettype none

interface mem_if(input bit clk);

   logic write = 1'b0;
   logic read = 1'b0;
   logic [7:0] data_in = 8'h00;
   logic [15:0] address = 16'h0000;
   logic [8:0] data_out;

   always @(posedge clk) begin
      assert (!(read === 1'b1 && write === 1'b1))
      else $error("read and write asserted together at time %0t", $time);
   end

   clocking cb @(posedge clk);
      output write;
      output read;
      output data_in;
      output address;
      input data_out;
   endclocking

   modport DUT (
      input clk,
      input write,
      input read,
      input data_in,
      input address,
      output data_out
   );

   modport TEST (
      clocking cb,
      input clk
   );

endinterface

`default_nettype wire
