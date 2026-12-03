// Systole, patch 0033, SIMULATION ONLY (never in a synthesis file list; flow/fullchip adds it to fullchip_sim.f).
//
// The frozen Scratchpad's pin io_acc_write_0_valid is driven as a mode ("execute owns the accumulator write port"),
// and the macro's timing model (flow/_probe/scratchpad_export3) leaves the paths from that pin to the read pointers
// and full flags of three move-in queues, and to the DMA (Direct Memory Access) read response, untimed. That is only
// sound if those endpoints cannot react to the pin around the cycle it changes. This checker states the condition in
// the frozen shell's own signals: for K cycles before and K cycles after any change of the pin, the three queues are
// empty and the DMA (Direct Memory Access) read response is not valid. It stops the simulation on a violation and
// prints the smallest distances it saw at the end.
module SystoleAccModeChecker #(parameter K = 3) (
  input clock, input reset, input pin, input q_mvin_rep, input q_mvin_scale_acc, input q_zero_writer_rep, input resp);
  reg        pin_q, started;
  reg [15:0] since_chg, since_busy, min_before, min_after;
  reg [31:0] n_chg, cyc;
  wire busy = q_mvin_rep | q_mvin_scale_acc | q_zero_writer_rep | resp;
  wire chg  = started & (pin != pin_q);
  initial begin started = 0; since_chg = 16'hffff; since_busy = 16'hffff; min_before = 16'hffff; min_after = 16'hffff; n_chg = 0; cyc = 0; end
  always @(posedge clock) begin
    cyc   <= cyc + 1;
    pin_q <= pin;
    if (reset) begin started <= 0; since_chg <= 16'hffff; since_busy <= 16'hffff; end
    else begin
      started    <= 1;
      since_chg  <= chg  ? 16'd0 : (since_chg  == 16'hffff ? 16'hffff : since_chg  + 16'd1);
      since_busy <= busy ? 16'd0 : (since_busy == 16'hffff ? 16'hffff : since_busy + 16'd1);
      if (chg) begin
        n_chg <= n_chg + 1;
        if (since_busy < min_before) min_before <= since_busy;
        if (busy || since_busy < K) begin
          $display("SYSTOLE ACCMODE VIOLATION cyc %0d: pin changed to %0d, queues busy now %0d (rep %0d scale_acc %0d zero %0d resp %0d) or %0d cycles ago",
                   cyc, pin, busy, q_mvin_rep, q_mvin_scale_acc, q_zero_writer_rep, resp, since_busy + 1);
          $stop;
        end
      end
      if (busy && since_chg != 16'hffff) begin
        if (since_chg < min_after) min_after <= since_chg;
        if (since_chg < K) begin
          $display("SYSTOLE ACCMODE VIOLATION cyc %0d: queues busy (rep %0d scale_acc %0d zero %0d resp %0d) %0d cycles after the pin changed",
                   cyc, q_mvin_rep, q_mvin_scale_acc, q_zero_writer_rep, resp, since_chg + 1);
          $stop;
        end
      end
    end
  end
  final $display("SYSTOLE ACCMODE CHECK: %0d pin changes; fewest idle cycles before a change %0d, fewest after %0d (65535 = never busy); required %0d",
                 n_chg, min_before, min_after, K);
endmodule

bind HW_Scratchpad SystoleAccModeChecker systole_accmode_chk (
  .clock(clock), .reset(reset), .pin(io_acc_write_0_valid),
  .q_mvin_rep(~((mvin_rep_out_enq_ptr == mvin_rep_out_deq_ptr_0) & ~mvin_rep_out_maybe_full)),
  .q_mvin_scale_acc(~((mvin_scale_acc_out_enq_ptr == mvin_scale_acc_out_deq_ptr_0) & ~mvin_scale_acc_out_maybe_full)),
  .q_zero_writer_rep(~((zero_writer_rep_out_enq_ptr == zero_writer_rep_out_deq_ptr_0) & ~zero_writer_rep_out_maybe_full)),
  .resp(io_dma_read_resp_valid));
