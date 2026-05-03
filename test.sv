`default_nettype none

program automatic test(mem_if.TEST mem);

   import mem_pkg::*;

   Transaction gen_q[$];
   Transaction exp_q[$];
   Transaction mon_q[$];
   Transaction act_q[$];

   bit used_addr[logic [15:0]];

   int NUM_TRANS = 10;

   task automatic generate_transactions();
      Transaction tr;

      repeat (NUM_TRANS) begin
         do begin
            tr = new();
         end while (used_addr.exists(tr.address));

         used_addr[tr.address] = 1'b1;
         tr.expected_data = {^tr.data_in, tr.data_in};

         gen_q.push_back(tr.copy());
         exp_q.push_back(tr.copy());

         $display("GENERATED Time=%0t address=%h data_in=%h expected=%h", $time, tr.address, tr.data_in, tr.expected_data);
      end
   endtask

   task automatic drive_write_transactions();
      Transaction tr;

      while (gen_q.size() > 0) begin
         tr = gen_q.pop_front();

         mem.cb.write   <= 1'b1;
         mem.cb.read    <= 1'b0;
         mem.cb.address <= tr.address;
         mem.cb.data_in <= tr.data_in;

         @mem.cb;

         mem.cb.write <= 1'b0;
         mem.cb.read  <= 1'b0;

         @mem.cb;
      end
   endtask

   task automatic drive_read_transactions();
      Transaction tr;

      foreach (exp_q[i]) begin
         tr = exp_q[i].copy();

         mem.cb.write   <= 1'b0;
         mem.cb.read    <= 1'b1;
         mem.cb.address <= tr.address;

         @mem.cb;

         mem.cb.read <= 1'b0;
         mon_q.push_back(tr.copy());

         @mem.cb;
      end
   endtask

   task automatic monitor_output();
      Transaction tr;

      repeat (NUM_TRANS) begin
         wait (mon_q.size() > 0);
         tr = mon_q.pop_front();

         @mem.cb;

         tr.data_out = mem.cb.data_out;
         act_q.push_back(tr.copy());
         tr.print_data_out();
      end
   endtask

   task automatic checker();
      Transaction tr;

      while (act_q.size() > 0) begin
         tr = act_q.pop_front();
         tr.check();
      end
   endtask

   initial begin
      $timeformat(-9, 1, " ns", 10);

      mem.cb.write   <= 1'b0;
      mem.cb.read    <= 1'b0;
      mem.cb.address <= 16'h0000;
      mem.cb.data_in <= 8'h00;

      repeat (2) @mem.cb;

      generate_transactions();
      drive_write_transactions();

      fork
         drive_read_transactions();
         monitor_output();
      join

      checker();
      Transaction::print_error();

      repeat (2) @mem.cb;
      $finish;
   end

endprogram

`default_nettype wire
