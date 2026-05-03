`default_nettype none

module my_mem(mem_if.DUT mem);

   logic [8:0] mem_array[int];

   always @(posedge mem.clk) begin
      if (mem.write) begin
         mem_array[mem.address] <= {^mem.data_in, mem.data_in};
      end
      else if (mem.read) begin
         mem.data_out <= mem_array[mem.address];
      end
   end

endmodule

`default_nettype wire
