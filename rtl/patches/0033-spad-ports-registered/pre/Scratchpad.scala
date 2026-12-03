
package gemmini

import chisel3.{Bool, _}
import chisel3.util._
import org.chipsalliance.cde.config.Parameters
import freechips.rocketchip.diplomacy.{LazyModule, LazyModuleImp}
import freechips.rocketchip.rocket._
import freechips.rocketchip.tile._
import freechips.rocketchip.tilelink._
import Util._

class ScratchpadMemReadRequest[U <: Data](local_addr_t: LocalAddr, scale_t_bits: Int)(implicit p: Parameters) extends CoreBundle {
  val vaddr = UInt(coreMaxAddrBits.W)
  val laddr = local_addr_t.cloneType

  val cols = UInt(16.W) // TODO don't use a magic number for the width here
  val repeats = UInt(16.W) // TODO don't use a magic number for the width here
  val scale = UInt(scale_t_bits.W)
  val has_acc_bitwidth = Bool()
  val all_zeros = Bool()
  val block_stride = UInt(16.W) // TODO magic numbers
  val pixel_repeats = UInt(8.W) // TODO magic numbers
  val cmd_id = UInt(8.W) // TODO don't use a magic number here
  val status = new MStatus

}

class ScratchpadMemWriteRequest(local_addr_t: LocalAddr, acc_t_bits: Int, scale_t_bits: Int)
                              (implicit p: Parameters) extends CoreBundle {
  val vaddr = UInt(coreMaxAddrBits.W)
  val laddr = local_addr_t.cloneType

  val dest = UInt(1.W)

  val acc_act = UInt(Activation.bitwidth.W) // TODO don't use a magic number for the width here
  val acc_scale = UInt(scale_t_bits.W)
  val acc_igelu_qb = UInt(acc_t_bits.W)
  val acc_igelu_qc = UInt(acc_t_bits.W)
  val acc_iexp_qln2 = UInt(acc_t_bits.W)
  val acc_iexp_qln2_inv = UInt(acc_t_bits.W)
  val acc_norm_stats_id = UInt(8.W) // TODO magic number

  val len = UInt(16.W) // TODO don't use a magic number for the width here
  val block = UInt(8.W) // TODO don't use a magic number for the width here

  val cmd_id = UInt(8.W) // TODO don't use a magic number here
  val status = new MStatus

  // Pooling variables
  val pool_en = Bool()
  val store_en = Bool()

}

class ScratchpadMemWriteResponse extends Bundle {
  val cmd_id = UInt(8.W) // TODO don't use a magic number here
}

class ScratchpadMemReadResponse extends Bundle {
  val bytesRead = UInt(16.W) // TODO magic number here
  val cmd_id = UInt(8.W) // TODO don't use a magic number here
}

class ScratchpadReadMemIO[U <: Data](local_addr_t: LocalAddr, scale_t_bits: Int)(implicit p: Parameters) extends CoreBundle {
  val req = Decoupled(new ScratchpadMemReadRequest(local_addr_t, scale_t_bits))
  val resp = Flipped(Valid(new ScratchpadMemReadResponse))
}

class ScratchpadWriteMemIO(local_addr_t: LocalAddr, acc_t_bits: Int, scale_t_bits: Int)
                         (implicit p: Parameters) extends CoreBundle {
  val req = Decoupled(new ScratchpadMemWriteRequest(local_addr_t, acc_t_bits, scale_t_bits))
  val resp = Flipped(Valid(new ScratchpadMemWriteResponse))
}

class ScratchpadReadReq(val n: Int) extends Bundle {
  val addr = UInt(log2Ceil(n).W)
  val fromDMA = Bool()
}

class ScratchpadReadResp(val w: Int) extends Bundle {
  val data = UInt(w.W)
  val fromDMA = Bool()
}

class ScratchpadReadIO(val n: Int, val w: Int) extends Bundle {
  val req = Decoupled(new ScratchpadReadReq(n))
  val resp = Flipped(Decoupled(new ScratchpadReadResp(w)))
}

class ScratchpadWriteIO(val n: Int, val w: Int, val mask_len: Int) extends Bundle {
  val valid = Output(Bool())
  val ready = Input(Bool())
  val addr = Output(UInt(log2Ceil(n).W))
  val mask = Output(Vec(mask_len, Bool()))
  val data = Output(UInt(w.W))
  def fire = valid && ready
}

class ScratchpadBank(n: Int, w: Int, aligned_to: Int, single_ported: Boolean, use_shared_ext_mem: Boolean, is_dummy: Boolean,
                     occ_shadow: Boolean = false, resp_data_local: Boolean = false) extends Module {
  // This is essentially a pipelined SRAM with the ability to stall pipeline stages

  require(w % aligned_to == 0 || w < aligned_to)
  val mask_len = (w / (aligned_to * 8)) max 1 // How many mask bits are there?
  val mask_elem = UInt((w min (aligned_to * 8)).W) // What datatype does each mask bit correspond to?

  val io = IO(new Bundle {
    val read = Flipped(new ScratchpadReadIO(n, w))
    val write = Flipped(new ScratchpadWriteIO(n, w, mask_len))
    val ext_mem = if (use_shared_ext_mem) Some(new ExtMemIO) else None
    // Systole (patch 0024): the response queue is empty and no read is in flight, both registers. A read accepted
    // then is accepted by io.read.req.ready too (unless a write blocks it, which the Scratchpad checks itself), so
    // the half-rate move-out issues on this instead of on ready's same-cycle queue arithmetic.
    val read_idle = Output(Bool())
  })

  val ren = io.read.req.fire
  val fromDMA = io.read.req.bits.fromDMA

  // Make a queue which buffers the result of an SRAM read if it can't immediately be consumed
  val q = Module(new Queue(new ScratchpadReadResp(w), 1, true, true))
  // Systole (patch 0028): with occ_shadow the bank's control (ready, read_idle) reads its own copy of the queue's
  // occupancy instead of the queue's full register, which also loads the queue's data bits and reached the control
  // through a 220 ps buffer tree (wp21: -41 ps typical from bank 1's full register to the move-out request register
  // and its SRAM enables). The copy follows the queue's rule exactly (one entry, pipe and flow): it enqueues when
  // empty or dequeuing, it dequeues when holding an entry or passing one through; the assertion checks it in
  // simulation.
  val (q_count, q_enq_fire, q_deq_fire) = if (occ_shadow) {
    val occ = RegInit(false.B); occ.suggestName("q_occ_shadow")
    val ef = q.io.enq.valid && (!occ || q.io.deq.ready)
    val df = q.io.deq.ready && (occ || q.io.enq.valid)
    when (ef =/= df) { occ := ef }
    assert(occ === (q.io.count =/= 0.U), "ScratchpadBank: occupancy copy differs from the queue")
    (occ.asUInt, ef, df)
  } else (q.io.count, q.io.enq.fire, q.io.deq.fire)
  val q_will_be_empty = (q_count +& q_enq_fire) - q_deq_fire === 0.U
  // When the scratchpad is single-ported, the writes take precedence
  val singleport_busy_with_write = single_ported.B && io.write.fire

  if (is_dummy) {
    q.io.enq.valid := RegNext(ren)
    q.io.enq.bits.data := 0.U
    q.io.enq.bits.fromDMA := RegNext(fromDMA)
    io.read.req.ready := q_will_be_empty && !singleport_busy_with_write
  } else if (use_shared_ext_mem) { // use ready-valid interface
    val ext_mem = io.ext_mem.get

    /* READ */
    ext_mem.read_req.valid := q_will_be_empty && io.read.req.valid
    ext_mem.read_req.bits := io.read.req.bits.addr
    io.read.req.ready := q_will_be_empty && ext_mem.read_req.ready

    // TODO (richard): the number of entries here should be configurable
    val dma_q = Module(new Queue(Bool(), 4, false, true))
    dma_q.io.enq.valid := ren
    dma_q.io.enq.bits := fromDMA
    dma_q.io.deq.ready := q.io.enq.fire
    assert(dma_q.io.enq.fire === ren, "DMA queue does not have enough entries") // TODO (richard): do backpressure
    assert(dma_q.io.deq.fire === q.io.enq.fire, "fromDMA should be dequeued only when read resp comes back")

    q.io.enq.valid := ext_mem.read_resp.valid
    q.io.enq.bits.data := ext_mem.read_resp.bits
    q.io.enq.bits.fromDMA := dma_q.io.deq.bits
    ext_mem.read_resp.ready := q.io.enq.ready

    /* WRITE */
    val wq = Module(new Queue(ext_mem.write_req.bits.cloneType, 4, pipe=true, flow=true))
    ext_mem.write_req <> wq.io.deq

    wq.io.enq.valid := io.write.valid
    io.write.ready := wq.io.enq.ready
    wq.io.enq.bits.addr := io.write.addr
    wq.io.enq.bits.data := io.write.data
    if (aligned_to >= w) {
      wq.io.enq.bits.mask := VecInit((~(0.U(mask_len.W))).asBools).asUInt
    } else {
      wq.io.enq.bits.mask := io.write.mask.asUInt
    }
    // assert(wq.io.enq.ready || (!io.write.en), "TODO (richard): fix this if triggered")
  } else { // use valid only interface
    val mem = SyncReadMem(n, Vec(mask_len, mask_elem))

    val raddr = io.read.req.bits.addr
    val rdata = if (single_ported) {
      assert(!(ren && io.write.fire))
      mem.read(raddr, ren && !io.write.fire).asUInt
    } else {
      mem.read(raddr, ren).asUInt
    }
    q.io.enq.valid := RegNext(ren)
    q.io.enq.bits.data := rdata
    q.io.enq.bits.fromDMA := RegNext(fromDMA)

    io.read.req.ready := q_will_be_empty && !singleport_busy_with_write

    io.write.ready := true.B
    when(io.write.fire) {
      if (aligned_to >= w)
        mem.write(io.write.addr, io.write.data.asTypeOf(Vec(mask_len, mask_elem)), VecInit((~(0.U(mask_len.W))).asBools))
      else
        mem.write(io.write.addr, io.write.data.asTypeOf(Vec(mask_len, mask_elem)), io.write.mask)
    }
  }

  if (resp_data_local) {
    // Systole (patch 0029): the response's data leaves from a register loaded whenever a read's data arrives, instead
    // of from the queue's entry, whose load enable is made from the queue's full register and the consumer's ready
    // (wp23 placed: -183 ps typical at 1 GHz from bank 1's full register to its 1024 data bits). Exact because a read
    // is issued only when the queue will be empty, so arriving data always finds the entry free (asserted): the
    // register then holds what the entry would, and with the queue empty the data flows through as before.
    require(occ_shadow && !use_shared_ext_mem, "resp_data_local (patch 0029) needs occ_shadow (patch 0028), plain SRAM banks")
    assert(!(q.io.enq.valid && !q.io.enq.ready), "ScratchpadBank: read data arrived with the response entry occupied")
    val d = RegEnable(q.io.enq.bits, q.io.enq.valid); d.suggestName("resp_data_r")
    io.read.resp.valid := q.io.deq.valid
    io.read.resp.bits := Mux(q_count =/= 0.U, d, q.io.enq.bits)
    q.io.deq.ready := io.read.resp.ready
  } else {
    io.read.resp <> q.io.deq
  }
  io.read_idle := q_count === 0.U && !RegNext(ren, false.B)
}


class Scratchpad[T <: Data, U <: Data, V <: Data](config: GemminiArrayConfig[T, U, V])
    (implicit p: Parameters, ev: Arithmetic[T]) extends LazyModule {

  import config._
  import ev._

  val maxBytes = dma_maxbytes
  val dataBits = dma_buswidth

  val block_rows = meshRows * tileRows
  val block_cols = meshColumns * tileColumns
  val spad_w = inputType.getWidth *  block_cols
  val acc_w = accType.getWidth * block_cols

  val id_node = TLIdentityNode()
  val xbar_node = TLXbar()

  val reader = LazyModule(new StreamReader(config, max_in_flight_mem_reqs, dataBits, maxBytes, spad_w, acc_w, aligned_to,
    sp_banks * sp_bank_entries, acc_banks * acc_bank_entries, block_rows, use_tlb_register_filter,
    use_firesim_simulation_counters))
  val writer = LazyModule(new StreamWriter(max_in_flight_mem_reqs, dataBits, maxBytes,
    if (acc_read_full_width) acc_w else spad_w, aligned_to, inputType, block_cols, use_tlb_register_filter,
    use_firesim_simulation_counters, config.dma_registered_ready, half_rate = config.dma_half_rate))
  val spad_writer = Option.when(config.use_tl_ext_mem)(LazyModule(new StreamWriter(max_in_flight_mem_reqs, dataBits, maxBytes,
    if (acc_read_full_width) acc_w else spad_w, aligned_to, inputType, block_cols, use_tlb_register_filter,
    use_firesim_simulation_counters, config.dma_registered_ready)))

  // TODO make a cross-bar vs two separate ports a config option
  // id_node :=* reader.node
  // id_node :=* writer.node

  xbar_node := TLBuffer() := reader.node // TODO
  xbar_node := TLBuffer() := writer.node
  id_node := TLWidthWidget(config.dma_buswidth/8) := TLBuffer() := xbar_node

  lazy val module = new Impl
  class Impl extends LazyModuleImp(this) with HasCoreParameters {
    val io = IO(new Bundle {
      // DMA ports
      val dma = new Bundle {
        val read = Flipped(new ScratchpadReadMemIO(local_addr_t, mvin_scale_t_bits))
        val write = Flipped(new ScratchpadWriteMemIO(local_addr_t, accType.getWidth, acc_scale_t_bits))
      }

      // SRAM ports
      val srams = new Bundle {
        val read = Flipped(Vec(sp_banks, new ScratchpadReadIO(sp_bank_entries, spad_w)))
        val write = Flipped(Vec(sp_banks, new ScratchpadWriteIO(sp_bank_entries, spad_w, (spad_w / (aligned_to * 8)) max 1)))
      }

      // Accumulator ports
      val acc = new Bundle {
        val read_req = Flipped(Vec(acc_banks, Decoupled(new AccumulatorReadReq(
          acc_bank_entries, accType, acc_scale_t.asInstanceOf[V]
        ))))
        val read_resp = Vec(acc_banks, Decoupled(new AccumulatorScaleResp(
          Vec(meshColumns, Vec(tileColumns, inputType)),
          Vec(meshColumns, Vec(tileColumns, accType))
        )))
        val write = Flipped(Vec(acc_banks, Decoupled(new AccumulatorWriteReq(
          acc_bank_entries, Vec(meshColumns, Vec(tileColumns, accType))
        ))))
      }

      val ext_mem = if (use_shared_ext_mem) {
        Some(new ExtSpadMemIO(sp_banks, acc_banks, acc_sub_banks))
      } else {
        None
      }

      // TLB ports
      val tlb = Vec(2 + spad_writer.map(_ => 1).getOrElse(0), new FrontendTLBIO)

      // Misc. ports
      val busy = Output(Bool())
      val flush = Input(Bool())
      val counter = new CounterEventIO()
    })

    // Systole (patch 0024, rtl/patches/0024-dma-half-rate): with dma_half_rate the DMA engines and the move-in and
    // move-out queues run at half rate on this clock. A phase bit toggles every cycle; hr_en_<x> (= phase | reset) is
    // the enable of every register in the region (whole modules: rtl/patches/half_rate/hr_region.py connects it to
    // their ce ports; inline queues: Util.regQueue2's en). Every ready/valid link that crosses between the region
    // and full-rate logic goes through hrX (Util.hrGate), so it fires only on the on phase, the cycle at whose end
    // the region updates. Links inside the region are not gated.
    // The phase is a set of identical copies, not one register: one register driving every enable in the region
    // (34535 registers) and every crossing put its own buffer tree on the critical path (probe wp11, 2026-10-22:
    // 17242 of the failing endpoints started at it, and how well the tree happened to be placed swung the count
    // from 49 to 12275 between two seeds). Each region instance and inline queue gets its own phase copy for its
    // enable (the whole modules' copies, hr_ce_<instance>, are made by rtl/patches/half_rate/hr_region.py next to the
    // ce it connects; the inline queues' here, hr_en_<queue>), and each crossing its own copy for the handshake.
    // All copies reset together and toggle every cycle, so they are equal.
    val hr = config.dma_half_rate
    def hrPhase(name: String): Bool = if (hr) { val r = RegInit(false.B); r.suggestName("hr_phase_" + name); r := !r; dontTouch(r); r } else true.B
    def hrEnable(name: String): Bool = if (hr) {
      val e = WireDefault(hrPhase("en_" + name) || reset.asBool); e.suggestName("hr_en_" + name); dontTouch(e); e } else true.B
    def hrX[T <: Data](x: DecoupledIO[T], name: String): DecoupledIO[T] = if (hr) {
      val y = hrGate(x, hrPhase(name)); hrRawMap.put(y, x); y } else x
    // patch 0026: the ungated source of each crossing's gated view, kept on the Scala side only (no hardware, no
    // names change), for logic that must see the region's value in the off phase too
    val hrRawMap = new java.util.IdentityHashMap[Data, Data]()
    def hrRawOf[T <: Data](y: DecoupledIO[T]): DecoupledIO[T] = {
      val x = hrRawMap.get(y); require(x != null, "hrRawOf: not a crossing view"); x.asInstanceOf[DecoupledIO[T]] }
    if (config.hr_bank_local) require(hr, "hr_bank_local (patch 0026) needs dma_half_rate (patch 0024)")
    if (config.hr_mvin_bank_local) require(config.hr_bank_local, "hr_mvin_bank_local (patch 0028) needs hr_bank_local (patch 0026)")
    reader.module.io.hr_phase.foreach(_ := hrPhase("reader_tl"))
    writer.module.io.hr_phase.foreach(_ := hrPhase("writer_tl"))

    // (patch 0024: both ends cross: the store controller's request in, the bank and accumulator reads out)
    val write_dispatch_q_raw = chisel3.experimental.noPrefix { // the instance keeps its name, write_dispatch_q_q
      val q = Module(new Queue(chiselTypeOf(io.dma.write.req.bits), 2)); q.suggestName("write_dispatch_q_q")
      q.io.enq <> hrX(io.dma.write.req, "dma_write_req"); q.io.deq }
    val write_dispatch_q = hrX(write_dispatch_q_raw, "write_dispatch")
    // Write norm/scale queues are necessary to maintain in-order requests to accumulator norm/scale units
    // Writes from main SPAD just flow directly between scale_q and issue_q, while writes
    // From acc are ordered
    // Systole (patch 0023): with queue_free_capture the wide non-flow queues on the write path are Util.RegQueue
    // with free capture (data enable "not full" instead of the late input valid); instance names unchanged.
    // (noPrefix: the instance keeps exactly its old name, so the boundary nets named after it do not move)
    def mkWideQueue[T <: Data](gen: T, n: Int, name: String): QueueIO[T] = chisel3.experimental.noPrefix {
      if (config.queue_free_capture) {
        // patch 0024: the half-rate enable comes in here (en), not through hr_region.py, so the free-capture data
        // writes stay outside it (Util.RegQueue)
        val q = Module(new RegQueue(gen, n, freeCapture = true, withEn = hr)); q.suggestName(name)
        q.en.foreach(_ := hrEnable(name)); q.io }
      else { val q = Module(new Queue(gen, n)); q.suggestName(name); q.io }
    }
    val write_norm_q_io = mkWideQueue(new ScratchpadMemWriteRequest(local_addr_t, accType.getWidth, acc_scale_t_bits), spad_read_delay+2, "write_norm_q")
    val write_scale_q_io = mkWideQueue(new ScratchpadMemWriteRequest(local_addr_t, accType.getWidth, acc_scale_t_bits), spad_read_delay+2, "write_scale_q")
    // (patch 0024: the dequeue sides cross into the accumulator macro, its read response and norm-to-scale step)
    case class QPorts[T <: Data](enq: DecoupledIO[T], deq: DecoupledIO[T])
    val write_norm_q = QPorts(write_norm_q_io.enq, hrX(write_norm_q_io.deq, "write_norm"))
    val write_scale_q = QPorts(write_scale_q_io.enq, hrX(write_scale_q_io.deq, "write_scale"))
    // (patch 0024: in the half-rate region, not a pipe: its enqueue ready, which the accumulator macro's scale-input
    // valid waits on, is "not full", a register, instead of a chain back through the writer's request queue; wp15's
    // routed-clock worst path, -358 ps typical at 1 GHz after the clock tree)
    val write_issue_q = Module(new Queue(new ScratchpadMemWriteRequest(local_addr_t, accType.getWidth, acc_scale_t_bits), spad_read_delay+1, pipe = !hr))
    val read_issue_q = Module(new Queue(new ScratchpadMemReadRequest(local_addr_t, mvin_scale_t_bits), spad_read_delay+1, pipe=true)) // TODO can't this just be a normal queue?

    write_dispatch_q.ready := false.B

    write_norm_q.enq.valid := false.B
    write_norm_q.enq.bits := write_dispatch_q.bits
    write_norm_q.deq.ready := false.B

    // Systole (patch 0027): the move-out request registered between the write dispatch queue and the banks. Before, a
    // pop waited on the target bank's read decision in the same cycle: dispatch head -> bank i's issue rule (its
    // response queue, its write decision) -> OR over the banks -> the dispatch and norm queues' pointers, 1.2 ns of
    // logic and wire across the die at 1 GHz (wp20: -331 ps typical after the clock tree). Now the queue pops into a
    // request register whenever all of them are empty (a decision made next to the queue; the norm queue's entry is
    // made at the same moment, so the order is unchanged), and the target bank fires its read from that register in a
    // later cycle (a loop local to the bank). One request at a time, as before: the dispatch queue pops at most every
    // other cycle (half rate) and the bank reads in the cycle between. The DMA write response still goes out when the
    // read fires; garbage requests also wait for the registers to be empty, so two responses never meet.
    val mvr_on = config.hr_mvout_req_registered
    if (mvr_on) require(hr, "hr_mvout_req_registered (patch 0027) needs dma_half_rate (patch 0024)")
    val mvr_valid = Seq.tabulate(sp_banks + acc_banks) { k => val r = RegInit(false.B); r.suggestName(s"mvr_valid_$k"); r }
    val mvr_bits = Reg(chiselTypeOf(write_dispatch_q.bits)); mvr_bits.suggestName("mvr_bits")
    val mvr_fire = WireDefault(VecInit(Seq.fill(sp_banks + acc_banks)(false.B)))
    val mvr_empty = !mvr_valid.reduce(_ || _)
    if (mvr_on) {
      when (mvr_empty) { mvr_bits := write_dispatch_q.bits }   // free capture: holds the request once it is taken
      val la = write_dispatch_q.bits.laddr
      val pop = write_dispatch_q.valid && !la.is_garbage() && write_norm_q.enq.ready && mvr_empty
      when (pop) {
        write_dispatch_q.ready := true.B
        write_norm_q.enq.valid := true.B
      }
      for (k <- 0 until sp_banks + acc_banks) {
        val hit = if (k < sp_banks) !la.is_acc_addr && la.sp_bank() === k.U else la.is_acc_addr && la.acc_bank() === (k - sp_banks).U
        when (pop && hit) { mvr_valid(k) := true.B } .elsewhen (mvr_fire(k)) { mvr_valid(k) := false.B }
      }
    }

    write_scale_q.enq.valid := false.B
    write_scale_q.enq.bits  := write_norm_q.deq.bits
    write_scale_q.deq.ready := false.B

    write_issue_q.io.enq.valid := false.B
    write_issue_q.io.enq.bits := write_scale_q.deq.bits

    // Garbage can immediately fire from dispatch_q -> norm_q
    when (write_dispatch_q.bits.laddr.is_garbage() && (if (mvr_on) mvr_empty else true.B)) {
      write_norm_q.enq <> write_dispatch_q
    }

    // Non-acc or garbage can immediately fire between norm_q and scale_q
    when (write_norm_q.deq.bits.laddr.is_garbage() || !write_norm_q.deq.bits.laddr.is_acc_addr) {
      write_scale_q.enq <> write_norm_q.deq
    }

    // Non-acc or garbage can immediately fire between scale_q and issue_q
    when (write_scale_q.deq.bits.laddr.is_garbage() || !write_scale_q.deq.bits.laddr.is_acc_addr) {
      write_issue_q.io.enq <> write_scale_q.deq
    }

    val writeData = Wire(Valid(UInt((spad_w max acc_w).W)))
    writeData.valid := write_issue_q.io.deq.bits.laddr.is_garbage()
    writeData.bits := DontCare
    val fullAccWriteData = Wire(UInt(acc_w.W))
    fullAccWriteData := DontCare
    val writeData_is_full_width = !write_issue_q.io.deq.bits.laddr.is_garbage() &&
      write_issue_q.io.deq.bits.laddr.is_acc_addr && write_issue_q.io.deq.bits.laddr.read_full_acc_row
    val writeData_is_all_zeros = write_issue_q.io.deq.bits.laddr.is_garbage()

    // Systole (patch 0017, default off): the DMA writer's request (its 2048-bit data merged here
    // from the accumulator read-out and the scratchpad read) goes through a two-entry queue, so the
    // writer's ready that this merge logic and the scratchpad read pipes see is a register, and the
    // merge can sit away from the writer. A store takes one cycle longer.
    val writer_req = if (config.dma_writer_req_registered) {
      val writer_req_q = mkWideQueue(chiselTypeOf(writer.module.io.req.bits), 2, "writer_req_q")
      writer.module.io.req <> writer_req_q.deq
      writer_req_q.enq
    } else writer.module.io.req

    writer_req.valid := write_issue_q.io.deq.valid && writeData.valid && !write_issue_q.io.deq.bits.dest.asBool
    // write_issue_q.io.deq.ready := writer_req.ready && writeData.valid
    writer_req.bits.vaddr := write_issue_q.io.deq.bits.vaddr
    writer_req.bits.physical := write_issue_q.io.deq.bits.dest
    writer_req.bits.len := Mux(writeData_is_full_width,
      write_issue_q.io.deq.bits.len * (accType.getWidth / 8).U,
      write_issue_q.io.deq.bits.len * (inputType.getWidth / 8).U)
    writer_req.bits.data := MuxCase(writeData.bits, Seq(
       writeData_is_all_zeros -> 0.U,
       writeData_is_full_width -> fullAccWriteData
    ))
    writer_req.bits.block := write_issue_q.io.deq.bits.block
    writer_req.bits.status := write_issue_q.io.deq.bits.status
    writer_req.bits.pool_en := write_issue_q.io.deq.bits.pool_en
    writer_req.bits.store_en := write_issue_q.io.deq.bits.store_en

    write_issue_q.io.deq.ready := writer_req.ready &&
      spad_writer.map(_.module.io.req.ready).getOrElse(true.B) && writeData.valid
    spad_writer.foreach { spad_writer =>
      spad_writer.module.io.req.valid := write_issue_q.io.deq.valid && writeData.valid && write_issue_q.io.deq.bits.dest.asBool
      spad_writer.module.io.req.bits.vaddr := config.tl_ext_mem_base.U |
        (write_issue_q.io.deq.bits.vaddr.asUInt << log2Ceil(config.DIM * config.inputType.getWidth / 8).U).asUInt
      spad_writer.module.io.req.bits.physical := write_issue_q.io.deq.bits.dest
      spad_writer.module.io.req.bits.len := Mux(writeData_is_full_width,
        write_issue_q.io.deq.bits.len * (accType.getWidth / 8).U,
        write_issue_q.io.deq.bits.len * (inputType.getWidth / 8).U)
      spad_writer.module.io.req.bits.data := MuxCase(writeData.bits, Seq(
        writeData_is_all_zeros -> 0.U,
        writeData_is_full_width -> fullAccWriteData
      ))
      spad_writer.module.io.req.bits.block := write_issue_q.io.deq.bits.block
      spad_writer.module.io.req.bits.status := write_issue_q.io.deq.bits.status
      spad_writer.module.io.req.bits.pool_en := write_issue_q.io.deq.bits.pool_en
      spad_writer.module.io.req.bits.store_en := write_issue_q.io.deq.bits.store_en
    }

    io.dma.write.resp.valid := false.B
    io.dma.write.resp.bits.cmd_id := (if (mvr_on) Mux(mvr_empty, write_dispatch_q.bits.cmd_id, mvr_bits.cmd_id) else write_dispatch_q.bits.cmd_id)
    when (write_dispatch_q.bits.laddr.is_garbage() && write_dispatch_q.fire) {
      io.dma.write.resp.valid := true.B
    }

    val dma_read_req = hrX(io.dma.read.req, "dma_read_req") // patch 0024: the load controller's request crosses in
    read_issue_q.io.enq <> dma_read_req

    val zero_writer = Module(new ZeroWriter(config, new ScratchpadMemReadRequest(local_addr_t, mvin_scale_t_bits)))

    when (dma_read_req.bits.all_zeros) {
      read_issue_q.io.enq.valid := false.B
      dma_read_req.ready := zero_writer.io.req.ready
    }

    zero_writer.io.req.valid := dma_read_req.valid && dma_read_req.bits.all_zeros
    zero_writer.io.req.bits.laddr := dma_read_req.bits.laddr
    zero_writer.io.req.bits.cols := dma_read_req.bits.cols
    zero_writer.io.req.bits.block_stride := dma_read_req.bits.block_stride
    zero_writer.io.req.bits.tag := dma_read_req.bits

    val zero_writer_pixel_repeater = Module(new PixelRepeater(inputType, local_addr_t, block_cols, aligned_to, new ScratchpadMemReadRequest(local_addr_t, mvin_scale_t_bits), passthrough = !has_first_layer_optimizations))
    zero_writer_pixel_repeater.io.req.valid := zero_writer.io.resp.valid
    zero_writer_pixel_repeater.io.req.bits.in := 0.U.asTypeOf(Vec(block_cols, inputType))
    zero_writer_pixel_repeater.io.req.bits.laddr := zero_writer.io.resp.bits.laddr
    zero_writer_pixel_repeater.io.req.bits.len := zero_writer.io.resp.bits.tag.cols
    zero_writer_pixel_repeater.io.req.bits.pixel_repeats := zero_writer.io.resp.bits.tag.pixel_repeats
    zero_writer_pixel_repeater.io.req.bits.last := zero_writer.io.resp.bits.last
    zero_writer_pixel_repeater.io.req.bits.tag := zero_writer.io.resp.bits.tag
    zero_writer_pixel_repeater.io.req.bits.mask := {
      val n = inputType.getWidth / 8
      val mask = zero_writer.io.resp.bits.mask
      val expanded = VecInit(mask.flatMap(e => Seq.fill(n)(e)))
      expanded
    }

    zero_writer.io.resp.ready := zero_writer_pixel_repeater.io.req.ready
    // Systole (patch 0018): with pixel_repeater_resp_registered the repeater's response (its multiply,
    // shift and floorSub, a full clock cycle at the slow corner) ends in a two-entry queue next to it;
    // the scratchpad and accumulator writes, and the finished signals, see the queue's dequeue side.
    // A move-in takes one cycle longer; the order of the writes is unchanged.
    // The queue is built from registers (Util.regQueue2): a chisel3.util.Queue memory kept an unread 2048-bit
    // tag field alive back through the macro's scaler. Systole (patch 0020): with
    // spad_write_head_registered the queue's head is a plain register (Util.headRegQueue2), so the write
    // data leaves it from flops instead of through a read-pointer select over all of its bits.
    def repQueue[T <: Data](x: DecoupledIO[T], name: String): DecoupledIO[T] =
      if (config.spad_write_head_registered) { require(!hr, "patch 0024 gates regQueue2 only"); headRegQueue2(x) }
      else regQueue2(x, config.queue_free_capture, hrEnable(name), sliceBits = if (hr) 128 else 0)
    // (patch 0024: the dequeue side crosses into the scratchpad and accumulator write arbitration)
    val zero_writer_rep_out = hrX(if (config.pixel_repeater_resp_registered) repQueue(zero_writer_pixel_repeater.io.resp, "zero_writer_rep_out")
      else zero_writer_pixel_repeater.io.resp, "zero_writer_rep_deq")
    zero_writer_rep_out.ready := false.B

    reader.module.io.req.valid := read_issue_q.io.deq.valid
    read_issue_q.io.deq.ready := reader.module.io.req.ready
    reader.module.io.req.bits.vaddr := read_issue_q.io.deq.bits.vaddr
    reader.module.io.req.bits.spaddr := Mux(read_issue_q.io.deq.bits.laddr.is_acc_addr,
      read_issue_q.io.deq.bits.laddr.full_acc_addr(), read_issue_q.io.deq.bits.laddr.full_sp_addr())
    reader.module.io.req.bits.len := read_issue_q.io.deq.bits.cols
    reader.module.io.req.bits.repeats := read_issue_q.io.deq.bits.repeats
    reader.module.io.req.bits.pixel_repeats := read_issue_q.io.deq.bits.pixel_repeats
    reader.module.io.req.bits.scale := read_issue_q.io.deq.bits.scale
    reader.module.io.req.bits.is_acc := read_issue_q.io.deq.bits.laddr.is_acc_addr
    reader.module.io.req.bits.accumulate := read_issue_q.io.deq.bits.laddr.accumulate
    reader.module.io.req.bits.has_acc_bitwidth := read_issue_q.io.deq.bits.has_acc_bitwidth
    reader.module.io.req.bits.block_stride := read_issue_q.io.deq.bits.block_stride
    reader.module.io.req.bits.status := read_issue_q.io.deq.bits.status
    reader.module.io.req.bits.cmd_id := read_issue_q.io.deq.bits.cmd_id

    val (mvin_scale_in, mvin_scale_out) = VectorScalarMultiplier(
      config.mvin_scale_args,
      config.inputType, config.meshColumns * config.tileColumns, chiselTypeOf(reader.module.io.resp.bits),
      is_acc = false,
      staged_float_scale = config.staged_float_scale,
      boundary_registered = config.macro_boundary_registered
    )
    val (mvin_scale_acc_in, mvin_scale_acc_out_vsm) = if (mvin_scale_shared) (mvin_scale_in, mvin_scale_out) else (
      VectorScalarMultiplier(
        config.mvin_scale_acc_args,
        config.accType, config.meshColumns * config.tileColumns, chiselTypeOf(reader.module.io.resp.bits),
        is_acc = true,
        staged_float_scale = config.staged_float_scale,
        boundary_registered = config.macro_boundary_registered
      )
    )

    // Systole (patch 0022): with mvin_boundary_registered the move-in path crosses the accumulator macro's
    // boundary through two-entry register queues (Util.regQueue2) on both sides of its scalers: the DMA
    // reader's response before it enters them (the beat packer's handshake no longer loops through the
    // macro's ready, and the macro sees a registered valid), and the accumulator scaler's response before the
    // accumulator write logic (its ready is a register: the round trip through the accumulator's write-ready
    // arc is cut). A move-in takes one cycle longer at each; one row per cycle as before.
    // (patch 0024: the reader's response queue dequeues into the macro's scalers; the accumulator scaler's queue
    // takes the macro's output and dequeues into the accumulator write arbitration: all three are crossings)
    require(!hr || (config.mvin_boundary_registered && !mvin_scale_shared), "patch 0024 needs patch 0022's queues")
    val reader_resp = hrX(if (config.mvin_boundary_registered) regQueue2(reader.module.io.resp, config.queue_free_capture, hrEnable("reader_resp"), sliceBits = if (hr) 128 else 0) else reader.module.io.resp, "reader_resp_deq")
    val mvin_scale_acc_out = hrX(if (config.mvin_boundary_registered && !mvin_scale_shared) regQueue2(hrX(mvin_scale_acc_out_vsm, "acc_scale_in"), config.queue_free_capture, hrEnable("mvin_scale_acc_out"), sliceBits = if (hr) 128 else 0)
      else mvin_scale_acc_out_vsm, "mvin_scale_acc_deq")

    mvin_scale_in.valid := reader_resp.valid && (mvin_scale_shared.B || !reader_resp.bits.is_acc ||
      (reader_resp.bits.is_acc && !reader_resp.bits.has_acc_bitwidth))

    mvin_scale_in.bits.in := reader_resp.bits.data.asTypeOf(chiselTypeOf(mvin_scale_in.bits.in))
    mvin_scale_in.bits.scale := reader_resp.bits.scale.asTypeOf(mvin_scale_t)
    mvin_scale_in.bits.repeats := reader_resp.bits.repeats
    mvin_scale_in.bits.pixel_repeats := reader_resp.bits.pixel_repeats
    mvin_scale_in.bits.last := reader_resp.bits.last
    mvin_scale_in.bits.tag := reader_resp.bits

    val mvin_scale_pixel_repeater = Module(new PixelRepeater(inputType, local_addr_t, block_cols, aligned_to, mvin_scale_out.bits.tag.cloneType, passthrough = !has_first_layer_optimizations))
    val mvin_scale_out_x = hrX(mvin_scale_out, "mvin_scale_out") // patch 0024: the macro's scaler output crosses in
    mvin_scale_pixel_repeater.io.req.valid := mvin_scale_out_x.valid
    mvin_scale_pixel_repeater.io.req.bits.in := mvin_scale_out_x.bits.out
    mvin_scale_pixel_repeater.io.req.bits.mask := mvin_scale_out_x.bits.tag.mask take mvin_scale_pixel_repeater.io.req.bits.mask.size
    mvin_scale_pixel_repeater.io.req.bits.laddr := mvin_scale_out_x.bits.tag.addr.asTypeOf(local_addr_t) + mvin_scale_out_x.bits.row
    mvin_scale_pixel_repeater.io.req.bits.len := mvin_scale_out_x.bits.tag.len
    mvin_scale_pixel_repeater.io.req.bits.pixel_repeats := mvin_scale_out_x.bits.tag.pixel_repeats
    mvin_scale_pixel_repeater.io.req.bits.last := mvin_scale_out_x.bits.last
    mvin_scale_pixel_repeater.io.req.bits.tag := mvin_scale_out_x.bits.tag

    mvin_scale_out_x.ready := mvin_scale_pixel_repeater.io.req.ready
    // Systole (patch 0018): see zero_writer_rep_out
    val mvin_rep_out = hrX(if (config.pixel_repeater_resp_registered) repQueue(mvin_scale_pixel_repeater.io.resp, "mvin_rep_out")
      else mvin_scale_pixel_repeater.io.resp, "mvin_rep_deq")
    mvin_rep_out.ready := false.B

    if (!mvin_scale_shared) {
      mvin_scale_acc_in.valid := reader_resp.valid &&
        (reader_resp.bits.is_acc && reader_resp.bits.has_acc_bitwidth)
      mvin_scale_acc_in.bits.in := reader_resp.bits.data.asTypeOf(chiselTypeOf(mvin_scale_acc_in.bits.in))
      mvin_scale_acc_in.bits.scale := reader_resp.bits.scale.asTypeOf(mvin_scale_acc_t)
      mvin_scale_acc_in.bits.repeats := reader_resp.bits.repeats
      mvin_scale_acc_in.bits.pixel_repeats := 1.U
      mvin_scale_acc_in.bits.last := reader_resp.bits.last
      mvin_scale_acc_in.bits.tag := reader_resp.bits

      mvin_scale_acc_out.ready := false.B
    }

    reader_resp.ready := Mux(reader_resp.bits.is_acc && reader_resp.bits.has_acc_bitwidth,
      mvin_scale_acc_in.ready, mvin_scale_in.ready)

    val mvin_scale_finished = mvin_rep_out.fire && mvin_rep_out.bits.last
    val mvin_scale_acc_finished = mvin_scale_acc_out.fire && mvin_scale_acc_out.bits.last
    val zero_writer_finished = zero_writer_rep_out.fire && zero_writer_rep_out.bits.last

    // Systole (patch 0026): "a move-in delivers its last beat this cycle", which keeps the zero writer from
    // finishing a DMA read in the same cycle (one read response per cycle). Both move-in queues are half-rate
    // region queues: their heads change only at the end of an on-phase cycle (free capture writes only the empty
    // slot), so the value in the off phase equals the value in the next on phase, and the term can come from a
    // register loaded in the off phase. It is used only together with the zero writer's gated valid (zero in the off
    // phase), so the registered term is exact. Before, the live term ran from a move-in queue's read pointer through
    // the bank's write decision and the 0021 read refusal to the far SRAMs' enables across the die (wp18: -136 ps
    // typical at 1 GHz after the clock tree). It reads the queues' ungated views (hrRawOf): the gated valids are
    // zero in the off phase.
    val mvin_last = if (config.hr_bank_local) {
      val r = hrRawOf(mvin_rep_out); val a = hrRawOf(mvin_scale_acc_out)
      val q = RegNext((r.valid && r.bits.last) || (a.valid && a.bits.last), false.B); q.suggestName("hr_mvin_last_r"); q
    } else (mvin_rep_out.valid && mvin_rep_out.bits.last) || (mvin_scale_acc_out.valid && mvin_scale_acc_out.bits.last)
    // Systole (patch 0026): each bank gates the write dispatch queue's (ungated) valid with its own phase copy,
    // instead of one gated valid made at the queue: that one crossed the die to every bank (wp18: -65 ps typical).
    // All phase copies toggle together, so the gated valid is the same signal.
    def wdValid(k: String): Bool = if (config.hr_bank_local) write_dispatch_q_raw.valid && hrPhase("wd_" + k)
      else write_dispatch_q.valid

    val zero_writer_bytes_read = Mux(zero_writer_rep_out.bits.laddr.is_acc_addr,
      zero_writer_rep_out.bits.tag.cols * (accType.getWidth / 8).U,
      zero_writer_rep_out.bits.tag.cols * (inputType.getWidth / 8).U)

    // For DMA read responses, mvin_scale gets first priority, then mvin_scale_acc, and then zero_writer
    io.dma.read.resp.valid := mvin_scale_finished || mvin_scale_acc_finished || zero_writer_finished

    // io.dma.read.resp.bits.cmd_id := MuxCase(zero_writer.io.resp.bits.tag.cmd_id, Seq(
    io.dma.read.resp.bits.cmd_id := MuxCase(zero_writer_rep_out.bits.tag.cmd_id, Seq(
      // mvin_scale_finished -> mvin_scale_out.bits.tag.cmd_id,
      mvin_scale_finished -> mvin_rep_out.bits.tag.cmd_id,
      mvin_scale_acc_finished -> mvin_scale_acc_out.bits.tag.cmd_id))

    io.dma.read.resp.bits.bytesRead := MuxCase(zero_writer_bytes_read, Seq(
      // mvin_scale_finished -> mvin_scale_out.bits.tag.bytes_read,
      mvin_scale_finished -> mvin_rep_out.bits.tag.bytes_read,
      mvin_scale_acc_finished -> mvin_scale_acc_out.bits.tag.bytes_read))

    // Systole (patch 0024): the TLB answers one cycle after a request, which in the half-rate region is an off
    // phase. The request is presented on the on phase only; the answer is captured at the end of the off phase
    // and held through the region's next update.
    def tlbPort(port: FrontendTLBIO, client: FrontendTLBIO, name: String): Unit = if (hr) {
      val hr_phase = hrPhase(name)
      port.req.valid := client.req.valid && hr_phase
      port.req.bits := client.req.bits
      client.resp := RegEnable(port.resp, !hr_phase)
    } else port <> client
    tlbPort(io.tlb(0), writer.module.io.tlb, "writer_tlb")
    tlbPort(io.tlb(1), reader.module.io.tlb, "reader_tlb")
    spad_writer match {
      case Some(sw) => {
        io.tlb(2) <> sw.module.io.tlb
        sw.module.io.flush := io.flush
      }
      case None => {}
    }

    writer.module.io.flush := io.flush
    reader.module.io.flush := io.flush

    io.busy := writer.module.io.busy || spad_writer.map(_.module.io.busy).getOrElse(false.B) || reader.module.io.busy ||
      write_issue_q.io.deq.valid || write_norm_q_io.deq.valid || write_scale_q_io.deq.valid || write_dispatch_q_raw.valid

    val spad_mems = {
      val banks = Seq.fill(sp_banks) { Module(new ScratchpadBank(
        sp_bank_entries, spad_w,
        aligned_to, config.sp_singleported,
        use_shared_ext_mem, is_dummy, occ_shadow = config.hr_mvin_bank_local, resp_data_local = config.bank_resp_data_local
      )) }
      val bank_ios = VecInit(banks.map(_.io))
      // Systole (patch 0021): with spad_write_registered each bank's arbitrated write (execute, move-in or zero
      // write: address, data, mask, valid) is registered and reaches the SRAM one cycle later, so the
      // arbitration's per-bank selects fan out over the 1024 data bits next to their source instead of across
      // the SRAM row. Reads stay exact: a bank refuses reads in the cycle its write is decided as well as in the
      // cycle the registered write lands (before: only the cycle the write fired), so every read returns what
      // it returned before, at most one cycle later.
      val spad_wr_decided = Wire(Vec(sp_banks, Bool()))
      // Reading from the SRAM banks
      bank_ios.zipWithIndex.foreach { case (bio, i) =>
        if (use_shared_ext_mem) {
          io.ext_mem.get.spad(i) <> bio.ext_mem.get
        }

        val ex_read_req = io.srams.read(i).req
        val exread = ex_read_req.valid
        // reads refused while this bank writes: the cycle the write fires, and with patch 0021 also the cycle it
        // is decided (the bank itself refuses execute reads while a write fires when single-ported)
        val rd_block = if (config.spad_write_registered) spad_wr_decided(i) || bio.write.fire
          else bio.write.fire && config.sp_singleported.B

        // TODO we tie the write dispatch queue's, and write issue queue's, ready and valid signals together here
        // (patch 0024: with half rate the move-out reads a bank only when its response queue is empty and no read
        // is in flight, both registers; the bank's ready is then true, so the pop below does not wait on its
        // same-cycle queue arithmetic, a one-cycle path from the bank to the dispatch queue across the die)
        val dmawrite = if (mvr_on) mvr_valid(i) && !rd_block && bio.read_idle   // patch 0027: from the request register
          else wdValid(s"sp$i") && write_norm_q.enq.ready &&
          !write_dispatch_q.bits.laddr.is_garbage() &&
          !rd_block &&
          !write_dispatch_q.bits.laddr.is_acc_addr && write_dispatch_q.bits.laddr.sp_bank() === i.U &&
          (if (hr) bio.read_idle else true.B)

        bio.read.req.valid := (exread && !(rd_block && config.spad_write_registered.B)) || dmawrite
        ex_read_req.ready := bio.read.req.ready && !(rd_block && config.spad_write_registered.B)

        // The ExecuteController gets priority when reading from SRAMs
        when (exread) {
          bio.read.req.bits.addr := ex_read_req.bits.addr
          bio.read.req.bits.fromDMA := false.B
        }.elsewhen (dmawrite) {
          bio.read.req.bits.addr := (if (mvr_on) mvr_bits.laddr.sp_row() else write_dispatch_q.bits.laddr.sp_row())
          bio.read.req.bits.fromDMA := true.B
          if (hr) assert(bio.read.req.ready, "patch 0024: a bank with read_idle refused the move-out read")

          when (if (hr) true.B else bio.read.req.fire) {
            if (mvr_on) mvr_fire(i) := true.B
            else {
              write_dispatch_q.ready := true.B
              write_norm_q.enq.valid := true.B
            }

            io.dma.write.resp.valid := true.B
          }
        }.otherwise {
          bio.read.req.bits := DontCare
        }

        val dma_read_resp = Wire(Decoupled(new ScratchpadReadResp(spad_w)))
        dma_read_resp.valid := bio.read.resp.valid && bio.read.resp.bits.fromDMA
        dma_read_resp.bits := bio.read.resp.bits
        val ex_read_resp = Wire(Decoupled(new ScratchpadReadResp(spad_w)))
        ex_read_resp.valid := bio.read.resp.valid && !bio.read.resp.bits.fromDMA
        ex_read_resp.bits := bio.read.resp.bits

        // (patch 0024: in the half-rate region, not a pipe: its ready to the bank is "not full", a register,
        // instead of a function of the writer's merge; the bank's read response crosses in)
        val dma_read_pipe = Module(new Queue(dma_read_resp.bits.cloneType, spad_read_delay, flow = false, pipe = !hr))
        val ex_read_pipe = Module(new Queue(ex_read_resp.bits.cloneType, spad_read_delay, flow = false, pipe = true))

        dma_read_pipe.io.enq <> hrX(dma_read_resp, s"dma_read_resp_$i")
        // Systole (patch 0024): a second, one-entry stage for the move-out data, fenced next to the writer: the pipe
        // stays by the bank (its capture from the bank is a one-cycle crossing), the trip up to the writer is a
        // register-to-register path inside the region, and the merge below selects from registers next to the
        // writer's request queue. Probe wp13: the merge sat by the pipes, so the write-issue select went down to
        // the banks and the merged data came back up, about 1700 um, over two cycles.
        val dma_read_top = if (hr) regSlot1(dma_read_pipe.io.deq, hrEnable(s"dma_read_top_$i")) else dma_read_pipe.io.deq
        ex_read_pipe.io.enq <> ex_read_resp

        bio.read.resp.ready := Mux(bio.read.resp.bits.fromDMA, dma_read_resp.ready, ex_read_resp.ready)

        dma_read_top.ready := writer_req.ready &&
          spad_writer.map(_.module.io.req.ready).getOrElse(true.B) &&
          (!write_issue_q.io.deq.bits.laddr.is_acc_addr && write_issue_q.io.deq.bits.laddr.sp_bank() === i.U && // I believe we don't need to check that write_issue_q is valid here, because if the SRAM's resp is valid, then that means that the write_issue_q's deq should also be valid
          write_issue_q.io.deq.valid) && !write_issue_q.io.deq.bits.laddr.is_garbage()
        when (dma_read_top.fire) {
          writeData.valid := true.B
          writeData.bits := dma_read_top.bits.data
        }

        io.srams.read(i).resp <> ex_read_pipe.io.deq
      }

      // Writing to the SRAM banks
      bank_ios.zipWithIndex.foreach { case (bio, i) =>
        val exwrite = io.srams.write(i).valid
        io.srams.write(i).ready := bio.write.ready

        // val laddr = mvin_scale_out.bits.tag.addr.asTypeOf(local_addr_t) + mvin_scale_out.bits.row
        val laddr = mvin_rep_out.bits.laddr

        // Systole (patch 0028): with hr_mvin_bank_local, "this move-in queue's head writes bank i" (and the same for the
        // zero writer's queue) comes from a register next to the bank, by the argument of patch 0026's mvin_last: both
        // queues are half-rate region queues whose heads change only at the end of an on-phase cycle, so the head in
        // the off phase is the head of the next on phase; the register is loaded every cycle from the ungated view
        // (hrRawOf) and used only with the bank's own phase copy (zero in the off phase), so the term equals the gated
        // valid's term in every cycle. Before, the live term ran from a queue's read pointer through the head's bank
        // compare, the bank's write decision and the 0021 read refusal to the SRAM enables across the die (wp21:
        // -120 ps typical at 1 GHz after the clock tree, the shell's last failing paths).
        def headBank[B <: Data](q: DecoupledIO[B], name: String)(hit: B => Bool): Bool = {
          val r = hrRawOf(q)
          val h = RegNext(r.valid && hit(r.bits), false.B); h.suggestName(s"hr_${name}_head_sp$i")
          h && hrPhase(s"${name}_sp$i")
        }
        // val dmaread = mvin_scale_out.valid && !mvin_scale_out.bits.tag.is_acc &&
        val dmaread = if (config.hr_mvin_bank_local) headBank(mvin_rep_out, "mvin")(b => !b.tag.is_acc && b.laddr.sp_bank() === i.U) && bio.write.ready
          else mvin_rep_out.valid && !mvin_rep_out.bits.tag.is_acc &&
          (laddr.sp_bank() === i.U) && bio.write.ready

        // We need to make sure that we don't try to return a dma read resp from both zero_writer and either mvin_scale
        // or mvin_acc_scale at the same time. The scalers always get priority in those cases
        /* val zerowrite = zero_writer.io.resp.valid && !zero_writer.io.resp.bits.laddr.is_acc_addr &&
          zero_writer.io.resp.bits.laddr.sp_bank() === i.U && */
        val zerowrite = (if (config.hr_mvin_bank_local) headBank(zero_writer_rep_out, "zw")(b => !b.laddr.is_acc_addr && b.laddr.sp_bank() === i.U)
          else zero_writer_rep_out.valid && !zero_writer_rep_out.bits.laddr.is_acc_addr &&
          zero_writer_rep_out.bits.laddr.sp_bank() === i.U) &&
          // !((mvin_scale_out.valid && mvin_scale_out.bits.last) || (mvin_scale_acc_out.valid && mvin_scale_acc_out.bits.last))
          !mvin_last &&
          bio.write.ready

        // the arbitrated write; with spad_write_registered (patch 0021) it reaches the bank one cycle later
        val wr_valid = Wire(Bool())
        val wr_addr = Wire(UInt(bio.write.addr.getWidth.W))
        val wr_data = Wire(UInt(bio.write.data.getWidth.W))
        val wr_mask = Wire(Vec(bio.write.mask.length, Bool()))
        wr_valid := exwrite || dmaread || zerowrite
        spad_wr_decided(i) := wr_valid

        when (exwrite) {
          wr_addr := io.srams.write(i).addr
          wr_data := io.srams.write(i).data
          wr_mask := io.srams.write(i).mask
        }.elsewhen (dmaread) {
          wr_addr := laddr.sp_row()
          wr_data := mvin_rep_out.bits.out.asUInt
          wr_mask := mvin_rep_out.bits.mask take ((spad_w / (aligned_to * 8)) max 1)

          mvin_rep_out.ready := true.B // TODO we combinationally couple valid and ready signals
        }.elsewhen (zerowrite) {
          wr_addr := zero_writer_rep_out.bits.laddr.sp_row()
          wr_data := 0.U
          wr_mask := zero_writer_rep_out.bits.mask

          zero_writer_rep_out.ready := true.B // TODO we combinationally couple valid and ready signals
        }.otherwise {
          wr_addr := DontCare
          wr_data := DontCare
          wr_mask := DontCare
        }
        if (config.spad_write_registered) {
          // plain registers, loaded every cycle (no enable): the bank's write valid never fans out over the data
          // (patch 0024 names them: flow/common/half_rate_region.sdc gives the region's paths into the address, data
          // and mask registers two cycles, because the bank only uses them under the registered valid)
          val v = RegNext(wr_valid, false.B); v.suggestName(s"spad_wr_valid_$i")
          val a = RegNext(wr_addr); a.suggestName(s"spad_wr_addr_$i")
          val d = RegNext(wr_data); d.suggestName(s"spad_wr_data_$i")
          val m = RegNext(wr_mask); m.suggestName(s"spad_wr_mask_$i")
          bio.write.valid := v
          bio.write.addr := a
          bio.write.data := d
          bio.write.mask := m
        } else {
          bio.write.valid := wr_valid
          bio.write.addr := wr_addr
          bio.write.data := wr_data
          bio.write.mask := wr_mask
        }
      }
      banks
    }

    val acc_row_t = Vec(meshColumns, Vec(tileColumns, accType))
    val spad_row_t = Vec(meshColumns, Vec(tileColumns, inputType))

    val (acc_norm_unit_in, acc_norm_unit_out) = Normalizer(
      is_passthru = !config.has_normalizations,
      max_len = block_cols,
      num_reduce_lanes = -1,
      num_stats = 2,
      latency = 4,
      fullDataType = acc_row_t,
      scale_t = acc_scale_t,
      boundary_registered = config.macro_boundary_registered,
    )

    acc_norm_unit_in.valid := false.B
    acc_norm_unit_in.bits.len := write_norm_q.deq.bits.len
    acc_norm_unit_in.bits.stats_id := write_norm_q.deq.bits.acc_norm_stats_id
    acc_norm_unit_in.bits.cmd := write_norm_q.deq.bits.laddr.norm_cmd
    acc_norm_unit_in.bits.acc_read_resp := DontCare

    val acc_scale_unit = Module(new AccumulatorScale(
      acc_row_t,
      spad_row_t,
      acc_scale_t.asInstanceOf[V],
      acc_read_small_width,
      acc_read_full_width,
      acc_scale_func,
      acc_scale_num_units,
      acc_scale_latency,
      has_nonlinear_activations,
      has_normalizations,
      config.staged_float_scale,
      out_registered = config.macro_boundary_registered,
    ))

    val acc_waiting_to_be_scaled = write_scale_q.deq.valid &&
      !write_scale_q.deq.bits.laddr.is_garbage() &&
      write_scale_q.deq.bits.laddr.is_acc_addr &&
      write_issue_q.io.enq.ready

    acc_norm_unit_out.ready := acc_scale_unit.io.in.ready && acc_waiting_to_be_scaled
    acc_scale_unit.io.in.valid := acc_norm_unit_out.valid && acc_waiting_to_be_scaled
    acc_scale_unit.io.in.bits  := acc_norm_unit_out.bits

    when (acc_scale_unit.io.in.fire) {
      write_issue_q.io.enq <> write_scale_q.deq
    }

    acc_scale_unit.io.out.ready := false.B

    val dma_resp_ready =
      (writer_req.ready && spad_writer.map(_.module.io.req.ready).getOrElse(true.B)) &&
        write_issue_q.io.deq.bits.laddr.is_acc_addr &&
        !write_issue_q.io.deq.bits.laddr.is_garbage()

    if (hr) {
      // Systole (patch 0024): the accumulator scaler's move-out results cross from the macro into the half-rate
      // region through a two-entry queue right at the macro's output pins: the macro's data is captured straight
      // into region registers, and the merge into the writer's request reads those registers (two cycles), instead
      // of the macro's output pins (one cycle: probe wp12, 1980 writer-queue endpoints started at the macro). The
      // queue is in order like the scaler, so each result still meets the move-out request it belongs to.
      class AccDmaOut extends Bundle {
        val data = UInt(acc_scale_unit.io.out.bits.data.asUInt.getWidth.W)
        val full_data = UInt(acc_scale_unit.io.out.bits.full_data.asUInt.getWidth.W)
      }
      val acc_dma_in = Wire(Decoupled(new AccDmaOut))
      acc_dma_in.valid := acc_scale_unit.io.out.valid && acc_scale_unit.io.out.bits.fromDMA
      acc_dma_in.bits.data := acc_scale_unit.io.out.bits.data.asUInt
      acc_dma_in.bits.full_data := acc_scale_unit.io.out.bits.full_data.asUInt
      when (acc_scale_unit.io.out.bits.fromDMA) { acc_scale_unit.io.out.ready := acc_dma_in.ready }
      val acc_dma_out = regQueue2(hrX(acc_dma_in, "acc_scale_out"), config.queue_free_capture, hrEnable("acc_dma_out"), sliceBits = 128)
      acc_dma_out.ready := false.B
      when (dma_resp_ready) {
        acc_dma_out.ready := true.B
        writeData.valid := acc_dma_out.valid
        writeData.bits  := acc_dma_out.bits.data
        fullAccWriteData := acc_dma_out.bits.full_data
      }
    } else {
      when (acc_scale_unit.io.out.bits.fromDMA && dma_resp_ready) {
        // Send the acc-scale result into the DMA
        acc_scale_unit.io.out.ready := true.B
        writeData.valid := acc_scale_unit.io.out.valid
        writeData.bits  := acc_scale_unit.io.out.bits.data.asUInt
        fullAccWriteData := acc_scale_unit.io.out.bits.full_data.asUInt
      }
    }
    for (i <- 0 until acc_banks) {
      // Send the acc-sccale result to the ExController
      io.acc.read_resp(i).valid := false.B
      io.acc.read_resp(i).bits  := acc_scale_unit.io.out.bits
      when (!acc_scale_unit.io.out.bits.fromDMA && acc_scale_unit.io.out.bits.acc_bank_id === i.U) {
        acc_scale_unit.io.out.ready := io.acc.read_resp(i).ready
        io.acc.read_resp(i).valid := acc_scale_unit.io.out.valid
      }
    }

    // Systole (patch 0014): one stage of the accumulate latency is spent registering the adder's
    // operands inside AccumulatorMem, so the shared adder pipeline is one stage shorter
    if (config.acc_adder_input_registered) require(acc_latency >= 5, "acc_adder_input_registered needs acc_latency >= 5")
    // Systole (patch 0025): the accumulate's SRAM read one cycle later (AccumulatorMem), so the adder pipeline keeps its
    // depth and acc_latency is one deeper
    if (config.macro_boundary_registered) require(acc_latency >= 6 && config.acc_adder_input_registered,
      "macro_boundary_registered needs acc_adder_input_registered and acc_latency >= 6")
    val acc_adders = Module(new AccPipeShared(acc_latency - 1 - (if (config.acc_adder_input_registered) 1 else 0) -
      (if (config.macro_boundary_registered) 1 else 0), acc_row_t, acc_banks))

    val acc_mems = {
      val banks = Seq.fill(acc_banks) { Module(new AccumulatorMem(
        acc_bank_entries, acc_row_t, acc_scale_func, acc_scale_t.asInstanceOf[V],
        acc_singleported, acc_sub_banks,
        use_shared_ext_mem, use_tl_ext_mem,
        acc_latency, accType, is_dummy,
        config.acc_read_resp_registered,
        config.acc_adder_input_registered,
        config.acc_read_req_registered,
        config.macro_boundary_registered
      )) }
      val bank_ios = VecInit(banks.map(_.io))

      // Getting the output of the bank that's about to be issued to the writer
      val bank_issued_io = bank_ios(write_issue_q.io.deq.bits.laddr.acc_bank())

      // Reading from the Accumulator banks
      bank_ios.zipWithIndex.foreach { case (bio, i) =>
        if (use_shared_ext_mem) {
          io.ext_mem.get.acc(i) <> bio.ext_mem.get
        }

        acc_adders.io.in_sel(i) := bio.adder.valid
        acc_adders.io.ina(i) := bio.adder.op1
        acc_adders.io.inb(i) := bio.adder.op2
        bio.adder.sum := acc_adders.io.out

        val ex_read_req = io.acc.read_req(i)
        val exread = ex_read_req.valid

        // TODO we tie the write dispatch queue's, and write issue queue's, ready and valid signals together here
        val dmawrite = if (mvr_on) mvr_valid(sp_banks + i)   // patch 0027: from the request register
          else wdValid(s"acc$i") && write_norm_q.enq.ready &&
          !write_dispatch_q.bits.laddr.is_garbage() &&
          write_dispatch_q.bits.laddr.is_acc_addr && write_dispatch_q.bits.laddr.acc_bank() === i.U
        val mvq = if (mvr_on) mvr_bits else write_dispatch_q.bits

        bio.read.req.valid := exread || dmawrite
        ex_read_req.ready := bio.read.req.ready

        // The ExecuteController gets priority when reading from accumulator banks
        when (exread) {
          bio.read.req.bits.addr := ex_read_req.bits.addr
          bio.read.req.bits.act := ex_read_req.bits.act
          bio.read.req.bits.igelu_qb := ex_read_req.bits.igelu_qb
          bio.read.req.bits.igelu_qc := ex_read_req.bits.igelu_qc
          bio.read.req.bits.iexp_qln2 := ex_read_req.bits.iexp_qln2
          bio.read.req.bits.iexp_qln2_inv := ex_read_req.bits.iexp_qln2_inv
          bio.read.req.bits.scale := ex_read_req.bits.scale
          bio.read.req.bits.full := false.B
          bio.read.req.bits.fromDMA := false.B
        }.elsewhen (dmawrite) {
          bio.read.req.bits.addr := mvq.laddr.acc_row()
          bio.read.req.bits.full := mvq.laddr.read_full_acc_row
          bio.read.req.bits.act := mvq.acc_act
          bio.read.req.bits.igelu_qb := mvq.acc_igelu_qb.asTypeOf(bio.read.req.bits.igelu_qb)
          bio.read.req.bits.igelu_qc := mvq.acc_igelu_qc.asTypeOf(bio.read.req.bits.igelu_qc)
          bio.read.req.bits.iexp_qln2 := mvq.acc_iexp_qln2.asTypeOf(bio.read.req.bits.iexp_qln2)
          bio.read.req.bits.iexp_qln2_inv := mvq.acc_iexp_qln2_inv.asTypeOf(bio.read.req.bits.iexp_qln2_inv)
          bio.read.req.bits.scale := mvq.acc_scale.asTypeOf(bio.read.req.bits.scale)
          bio.read.req.bits.fromDMA := true.B

          when (bio.read.req.fire) {
            if (mvr_on) mvr_fire(sp_banks + i) := true.B
            else {
              write_dispatch_q.ready := true.B
              write_norm_q.enq.valid := true.B
            }

            io.dma.write.resp.valid := true.B
          }
        }.otherwise {
          bio.read.req.bits := DontCare
        }
        bio.read.resp.ready := false.B

        when (write_norm_q.deq.valid &&
          acc_norm_unit_in.ready &&
          bio.read.resp.valid &&
          write_scale_q.enq.ready &&
          write_norm_q.deq.bits.laddr.is_acc_addr &&
          !write_norm_q.deq.bits.laddr.is_garbage() &&
          write_norm_q.deq.bits.laddr.acc_bank() === i.U)
        {
          write_norm_q.deq.ready := true.B
          acc_norm_unit_in.valid := true.B
          bio.read.resp.ready := true.B

          // Some normalizer commands don't write to main memory, so they don't need to be passed on to the scaling units
          write_scale_q.enq.valid := NormCmd.writes_to_main_memory(write_norm_q.deq.bits.laddr.norm_cmd)

          acc_norm_unit_in.bits.acc_read_resp := bio.read.resp.bits
          acc_norm_unit_in.bits.acc_read_resp.acc_bank_id := i.U
        }
      }

      // Writing to the accumulator banks
      bank_ios.zipWithIndex.foreach { case (bio, i) =>
        // Order of precedence during writes is ExecuteController, and then mvin_scale, and then mvin_scale_acc, and
        // then zero_writer

        val exwrite = io.acc.write(i).valid
        io.acc.write(i).ready := true.B
        assert(!(exwrite && !bio.write.ready), "Execute controller write to AccumulatorMem was skipped")

        // val from_mvin_scale = mvin_scale_out.valid && mvin_scale_out.bits.tag.is_acc
        val from_mvin_scale = mvin_rep_out.valid && mvin_rep_out.bits.tag.is_acc
        val from_mvin_scale_acc = mvin_scale_acc_out.valid && mvin_scale_acc_out.bits.tag.is_acc

        // val mvin_scale_laddr = mvin_scale_out.bits.tag.addr.asTypeOf(local_addr_t) + mvin_scale_out.bits.row
        val mvin_scale_laddr = mvin_rep_out.bits.laddr
        val mvin_scale_acc_laddr = mvin_scale_acc_out.bits.tag.addr.asTypeOf(local_addr_t) + mvin_scale_acc_out.bits.row

        val dmaread_bank = Mux(from_mvin_scale, mvin_scale_laddr.acc_bank(),
          mvin_scale_acc_laddr.acc_bank())
        val dmaread_row = Mux(from_mvin_scale, mvin_scale_laddr.acc_row(), mvin_scale_acc_laddr.acc_row())

        // We need to make sure that we don't try to return a dma read resp from both mvin_scale and mvin_scale_acc
        // at the same time. mvin_scale always gets priority in this cases
        val spad_last = mvin_rep_out.valid && mvin_rep_out.bits.last && !mvin_rep_out.bits.tag.is_acc

        val dmaread = (from_mvin_scale || from_mvin_scale_acc) &&
          dmaread_bank === i.U /* &&
          (mvin_scale_same.B || from_mvin_scale || !spad_dmaread_last) */

        // We need to make sure that we don't try to return a dma read resp from both zero_writer and either mvin_scale
        // or mvin_acc_scale at the same time. The scalers always get priority in those cases
        /* val zerowrite = zero_writer.io.resp.valid && zero_writer.io.resp.bits.laddr.is_acc_addr &&
          zero_writer.io.resp.bits.laddr.acc_bank() === i.U && */
        val zerowrite = zero_writer_rep_out.valid && zero_writer_rep_out.bits.laddr.is_acc_addr &&
          zero_writer_rep_out.bits.laddr.acc_bank() === i.U &&
          // !((mvin_scale_out.valid && mvin_scale_out.bits.last) || (mvin_scale_acc_out.valid && mvin_scale_acc_out.bits.last))
          !mvin_last

        val consecutive_write_block = RegInit(false.B)
        if (acc_singleported) {
          val consecutive_write_sub_bank = RegInit(0.U((1 max log2Ceil(acc_sub_banks)).W))
          when (bio.write.fire && bio.write.bits.acc &&
            (bio.write.bits.addr(log2Ceil(acc_sub_banks)-1,0) === consecutive_write_sub_bank)) {
            consecutive_write_block := true.B
          } .elsewhen (bio.write.fire && bio.write.bits.acc) {
            consecutive_write_block := false.B
            consecutive_write_sub_bank := bio.write.bits.addr(log2Ceil(acc_sub_banks)-1,0)
          } .otherwise {
            consecutive_write_block := false.B
          }
        }
        bio.write.valid := false.B

        // bio.write.bits.acc := MuxCase(zero_writer.io.resp.bits.laddr.accumulate,
        bio.write.bits.acc := MuxCase(zero_writer_rep_out.bits.laddr.accumulate,
          Seq(exwrite -> io.acc.write(i).bits.acc,
            // from_mvin_scale -> mvin_scale_out.bits.tag.accumulate,
            from_mvin_scale -> mvin_rep_out.bits.tag.accumulate,
            from_mvin_scale_acc -> mvin_scale_acc_out.bits.tag.accumulate))

        // bio.write.bits.addr := MuxCase(zero_writer.io.resp.bits.laddr.acc_row(),
        bio.write.bits.addr := MuxCase(zero_writer_rep_out.bits.laddr.acc_row(),
          Seq(exwrite -> io.acc.write(i).bits.addr,
            (from_mvin_scale || from_mvin_scale_acc) -> dmaread_row))

        when (exwrite) {
          bio.write.valid := true.B
          bio.write.bits.data := io.acc.write(i).bits.data
          bio.write.bits.mask := io.acc.write(i).bits.mask
        }.elsewhen (dmaread && !spad_last && !consecutive_write_block) {
          bio.write.valid := true.B
          bio.write.bits.data := Mux(from_mvin_scale,
            // VecInit(mvin_scale_out.bits.out.map(e => e.withWidthOf(accType))).asTypeOf(acc_row_t),
            VecInit(mvin_rep_out.bits.out.map(e => e.withWidthOf(accType))).asTypeOf(acc_row_t),
            mvin_scale_acc_out.bits.out.asTypeOf(acc_row_t))
          bio.write.bits.mask :=
            Mux(from_mvin_scale,
              {
                val n = accType.getWidth / inputType.getWidth
                // val mask = mvin_scale_out.bits.tag.mask take ((spad_w / (aligned_to * 8)) max 1)
                val mask = mvin_rep_out.bits.mask take ((spad_w / (aligned_to * 8)) max 1)
                val expanded = VecInit(mask.flatMap(e => Seq.fill(n)(e)))
                expanded
              },
              mvin_scale_acc_out.bits.tag.mask)

          when(from_mvin_scale) {
            mvin_rep_out.ready := bio.write.ready
          }.otherwise {
            mvin_scale_acc_out.ready := bio.write.ready
          }
        }.elsewhen (zerowrite && !spad_last && !consecutive_write_block) {
          bio.write.valid := true.B
          bio.write.bits.data := 0.U.asTypeOf(acc_row_t)
          bio.write.bits.mask := {
            val n = accType.getWidth / inputType.getWidth
            val mask = zero_writer_rep_out.bits.mask
            val expanded = VecInit(mask.flatMap(e => Seq.fill(n)(e)))
            expanded
          }

          zero_writer_rep_out.ready := bio.write.ready
        }.otherwise {
          bio.write.bits.data := DontCare
          bio.write.bits.mask := DontCare
        }
      }
      banks
    }

    // Counter connection
    io.counter := DontCare
    io.counter.collect(reader.module.io.counter)
    io.counter.collect(writer.module.io.counter)
    spad_writer.foreach(_.module.io.counter := DontCare)
//    io.counter.collect(spad_writer.module.io.counter)
  }
}
