// Systole, patch 0033, SIMULATION ONLY (never in a synthesis file list; flow/fullchip adds it to fullchip_sim.f).
//
// The frozen Scratchpad was signed off with a constraint hole (flow/common/half_rate_region.sdc picked the half-rate
// region's registers by name prefix and so took in the phase copies, which toggle every cycle): its move-in path
// into the accumulator misses one cycle at 1 GHz typical. The chip closes the hole without rebuilding the block:
//   1. the pin io_acc_write_0_valid is the constant 1 (execute owns the accumulator write port for good), and
//   2. no load into the accumulator ever enters the block.
// With 1 and 2 every path from a phase copy meets one cycle (flow/_probe/minmodels/Scratchpad/phase_paths3.tcl).
// This checker states 1 and 2 in the frozen shell's own signals, and adds the launch rule that the two-cycle
// constraint of the remaining region paths rests on:
//   3. the queue pointers that the constraint treats as half-rate launchers but that have no enable pin in the
//      netlist (82 registers; phase_paths4.tcl) change only at the end of an on-phase cycle.
// It stops the simulation on a violation and prints a summary at the end.
module SystoleAccModeChecker #(parameter N = 82) (
  input clock, input reset, input pin, input req_valid, input req_is_acc, input q_mvin_scale_acc,
  input phase, input [N-1:0] hr_regs);
  reg         started, phase_q;
  reg [N-1:0] hr_regs_q;
  reg [31:0]  cyc, n_chg;
  initial begin started = 0; cyc = 0; n_chg = 0; end
  always @(posedge clock) begin
    cyc       <= cyc + 1;
    phase_q   <= phase;
    hr_regs_q <= hr_regs;
    if (reset) started <= 0;
    else begin
      started <= 1;
      if (!pin) begin
        $display("SYSTOLE ACCMODE VIOLATION cyc %0d: the accumulator write valid is 0", cyc); $stop;
      end
      if (req_valid && req_is_acc) begin
        $display("SYSTOLE ACCMODE VIOLATION cyc %0d: a load into the accumulator is requested from the Scratchpad", cyc); $stop;
      end
      if (q_mvin_scale_acc) begin
        $display("SYSTOLE ACCMODE VIOLATION cyc %0d: the accumulator move-in queue is not empty", cyc); $stop;
      end
      if (started && hr_regs != hr_regs_q) begin
        n_chg <= n_chg + 1;
        if (!phase_q) begin
          $display("SYSTOLE ACCMODE VIOLATION cyc %0d: half-rate queue pointers changed after an off-phase cycle (changed bits %0h)",
                   cyc, hr_regs ^ hr_regs_q); $stop;
        end
      end
    end
  end
  final $display("SYSTOLE ACCMODE CHECK: valid held at 1, no accumulator load requested, %0d pointer changes all after an on-phase cycle, %0d cycles",
                 n_chg, cyc);
endmodule

bind HW_Scratchpad SystoleAccModeChecker systole_accmode_chk (
  .clock(clock), .reset(reset), .pin(io_acc_write_0_valid),
  .req_valid(io_dma_read_req_valid), .req_is_acc(io_dma_read_req_bits_laddr_is_acc_addr),
  .q_mvin_scale_acc(~((mvin_scale_acc_out_enq_ptr == mvin_scale_acc_out_deq_ptr_0) & ~mvin_scale_acc_out_maybe_full)),
  .phase(mvin_rep_out_y_hr_phase_mvin_rep_deq),
  .hr_regs({
    acc_dma_out_deq_ptr_0, acc_dma_out_deq_ptr_1, acc_dma_out_deq_ptr_2, acc_dma_out_deq_ptr_3,
    acc_dma_out_deq_ptr_4, acc_dma_out_deq_ptr_5, acc_dma_out_deq_ptr_6, acc_dma_out_deq_ptr_7,
    acc_dma_out_deq_ptr_8, acc_dma_out_deq_ptr_9, acc_dma_out_deq_ptr_10, acc_dma_out_deq_ptr_11,
    acc_dma_out_deq_ptr_12, acc_dma_out_deq_ptr_13, acc_dma_out_deq_ptr_14, acc_dma_out_deq_ptr_15,
    acc_dma_out_deq_ptr_16, acc_dma_out_deq_ptr_17, acc_dma_out_deq_ptr_18, acc_dma_out_deq_ptr_19,
    acc_dma_out_deq_ptr_20, acc_dma_out_deq_ptr_21, acc_dma_out_deq_ptr_22, acc_dma_out_deq_ptr_23,
    acc_dma_out_enq_ptr, mvin_rep_out_deq_ptr_0, mvin_rep_out_deq_ptr_18, mvin_rep_out_deq_ptr_19,
    mvin_rep_out_deq_ptr_20, mvin_rep_out_deq_ptr_21, mvin_rep_out_deq_ptr_22, mvin_rep_out_deq_ptr_23,
    mvin_rep_out_deq_ptr_24, mvin_rep_out_deq_ptr_25, mvin_rep_out_deq_ptr_26, mvin_rep_out_deq_ptr_27,
    mvin_rep_out_enq_ptr, mvin_scale_acc_out_deq_ptr_0, mvin_scale_acc_out_deq_ptr_1, mvin_scale_acc_out_deq_ptr_2,
    mvin_scale_acc_out_deq_ptr_18, mvin_scale_acc_out_deq_ptr_19, mvin_scale_acc_out_deq_ptr_20,
    mvin_scale_acc_out_deq_ptr_21, mvin_scale_acc_out_deq_ptr_22, mvin_scale_acc_out_deq_ptr_23,
    mvin_scale_acc_out_deq_ptr_24, mvin_scale_acc_out_deq_ptr_25, mvin_scale_acc_out_deq_ptr_26,
    mvin_scale_acc_out_deq_ptr_27, mvin_scale_acc_out_deq_ptr_28, mvin_scale_acc_out_deq_ptr_29,
    mvin_scale_acc_out_deq_ptr_30, mvin_scale_acc_out_deq_ptr_31, mvin_scale_acc_out_deq_ptr_32,
    mvin_scale_acc_out_deq_ptr_33, mvin_scale_acc_out_deq_ptr_34, mvin_scale_acc_out_enq_ptr,
    reader_resp_deq_ptr_0, reader_resp_deq_ptr_1, reader_resp_deq_ptr_2, reader_resp_deq_ptr_3,
    reader_resp_deq_ptr_4, reader_resp_deq_ptr_5, reader_resp_deq_ptr_6, reader_resp_deq_ptr_7,
    reader_resp_deq_ptr_8, reader_resp_deq_ptr_9, reader_resp_deq_ptr_10, reader_resp_deq_ptr_11,
    reader_resp_deq_ptr_12, reader_resp_deq_ptr_13, reader_resp_deq_ptr_14, reader_resp_deq_ptr_15,
    reader_resp_deq_ptr_16, reader_resp_deq_ptr_17, reader_resp_enq_ptr, zero_writer_rep_out_deq_ptr_0,
    zero_writer_rep_out_deq_ptr_1, zero_writer_rep_out_deq_ptr_2, zero_writer_rep_out_deq_ptr_3,
    zero_writer_rep_out_enq_ptr}));
