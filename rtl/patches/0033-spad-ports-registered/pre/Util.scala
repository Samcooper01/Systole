package gemmini

import chisel3._
import chisel3.util._

object Util {
  def wrappingAdd(u: UInt, n: UInt, max_plus_one: Int): UInt = {
    val max = max_plus_one - 1
    if (max == 0) {
      0.U
    } else {
      assert(n <= max.U, "cannot wrapAdd when n is larger than max")
      Mux(u >= max.U - n + 1.U && n =/= 0.U, n - (max.U - u) - 1.U, u + n)
    }
  }

  def wrappingAdd(u: UInt, n: UInt, max_plus_one: UInt, en: Bool = true.B): UInt = {
    val max = max_plus_one - 1.U
    assert(n <= max || max === 0.U, "cannot wrapAdd when n is larger than max, unless max is 0")

    /*
    Mux(!en, u,
      Mux (max === 0.U, 0.U,
        Mux(u >= max - n + 1.U && n =/= 0.U, n - (max - u) - 1.U, u + n)))
    */

    MuxCase(u + n, Seq(
      (!en) -> u,
      (max === 0.U) -> 0.U,
      (u >= max - n + 1.U && n =/= 0.U) -> (n - (max - u) - 1.U)
    ))
  }

  def satAdd(u: UInt, v: UInt, max: UInt): UInt = {
    Mux(u +& v > max, max, u + v)
  }

  def floorAdd(u: UInt, n: UInt, max_plus_one: UInt, en: Bool = true.B): UInt = {
    val max = max_plus_one - 1.U

    MuxCase(u + n, Seq(
      (!en) -> u,
      ((u +& n) > max) -> 0.U
    ))
  }

  def sFloorAdd(s: SInt, n: UInt, max_plus_one: SInt, min: SInt, en: Bool = true.B): SInt = {
    val max = max_plus_one - 1.S

    MuxCase(s + n.zext, Seq(
      (!en) -> s,
      ((s +& n.zext) > max) -> min
    ))
  }

  def wrappingSub(u: UInt, n: UInt, max_plus_one: Int): UInt = {
    val max = max_plus_one - 1
    assert(n <= max.U, "cannot wrapSub when n is larger than max")
    Mux(u < n, max.U - (n-u) + 1.U, u - n)
  }

  def ceilingDivide(numer: Int, denom: Int): Int = {
    if (numer % denom == 0) { numer / denom }
    else { numer / denom + 1}
  }

  def closestLowerPowerOf2(u: UInt): UInt = {
    // TODO figure out a more efficient way of doing this. Is this many muxes really necessary?
    val exp = u.asBools.zipWithIndex.map { case (b, i) =>
        Mux(b, i.U, 0.U)
    }.reduce((acc, u) => Mux(acc > u, acc, u))

    (1.U << exp).asUInt
  }

  def closestAlignedLowerPowerOf2(u: UInt, addr: UInt, stride: UInt, rowBytes: Int): UInt = {
    val lgRowBytes = log2Ceil(rowBytes)

    // TODO figure out a more efficient way of doing this. Is this many muxes really necessary?
    val exp = u.asBools.zipWithIndex.map { case (b, i) =>
      Mux(b && addr(i + lgRowBytes - 1, 0) === 0.U && stride(i + lgRowBytes - 1, 0) === 0.U, i.U, 0.U)
    }.reduce((acc, u) => Mux(acc > u, acc, u))

    (1.U << exp).asUInt
  }

  // This function will return "next" with a 0-cycle delay when the "enable" signal is high. It's like a queue with
  // the "pipe" and "flow" parameters set to "true"
  def RegEnableThru[T <: Data](next: T, enable: Bool): T = {
    val buf = RegEnable(next, enable)
    Mux(enable, next, buf)
  }

  def RegEnableThru[T <: Data](next: T, init: T, enable: Bool): T = {
    val buf = RegEnable(next, init, enable)
    Mux(enable, next, buf)
  }

  def maxOf(u1: UInt, u2: UInt): UInt = {
    Mux(u1 > u2, u1, u2)
  }

  def maxOf[T <: Data](x: T, y: T)(implicit ev: Arithmetic[T]): T = {
    import ev._
    Mux(x > y, x, y)
  }

  def minOf(u1: UInt, u2: UInt): UInt = {
    Mux(u1 < u2, u1, u2)
  }

  def accumulateTree[T <: Data](xs: Seq[T])(implicit ev: Arithmetic[T]): T = {
    import ev._

    assert(xs.nonEmpty, "can't accumulate 0 elements")

    if (xs.length == 1) {
      xs.head
    } else {
      val upperRowLen = 1 << log2Ceil(xs.length)
      val upperRow = xs.padTo(upperRowLen, xs.head.zero)
      val pairs = upperRow.grouped(2)
      val lowerRow = pairs.map { case Seq(a, b) => a + b }
      accumulateTree(lowerRow.toSeq)
    }
  }

  // An undirectioned Valid bundle
  class UDValid[T <: Data](t: T) extends Bundle {
    val valid = Bool()
    val bits = t.cloneType

    def push(b: T): Unit = {
      valid := true.B
      bits := b
    }

    def pop(dummy: Int = 0): T = {
      valid := false.B
      bits
    }

  }

  object UDValid {
    def apply[T <: Data](t: T): UDValid[T] = new UDValid(t)
  }

  // creates a Reg and the next-state Wire, and returns both
  def regwire(bits: Int) = {
    val wire = Wire(UInt(bits.W))
    val reg = RegNext(wire)
    wire := reg // default wire to read from reg
    (reg, wire)
  }

  // Systole (patches 0018 to 0020): two-entry queues built from registers in the calling module, with the
  // behaviour of chisel3.util.Queue(_, 2): enq.ready is "not full", deq.valid is "not empty", no flow-through.
  // chisel3.util.Queue keeps its entries in a memory, and the compiler narrows the memory only after it has
  // decided which ports are live, so an unread field stays alive upstream (an unread 2048-bit tag carried the
  // move-in data back through the accumulator macro's scaler, 2026-10-21). In registers each unread bit is
  // removed.

  // Entries in a two-slot register file, read through the read pointer (patch 0018).
  // freeCapture (patch 0023): the free slot at the write pointer takes the input every cycle the queue has
  // room, valid or not; the pointer advances only on an enqueue (see RegQueue).
  // en (patch 0024): every register of the queue updates only when en is high (the half-rate region's hr_en).
  // sliceBits (patch 0024): the read pointer is kept in several identical copies, each selecting about sliceBits of
  // the payload, so no single pointer register drives a select over thousands of bits (probe wp12: the reader
  // response and move-in queues' read pointers fanned out over ~2400 bits each into the accumulator macro's
  // pins, -1.2 ns at the slow corner). 0 keeps one pointer.
  def regQueue2[T <: Data](enq: DecoupledIO[T], freeCapture: Boolean = false, en: Bool = true.B, sliceBits: Int = 0): DecoupledIO[T] = {
    val ram = Reg(Vec(2, chiselTypeOf(enq.bits)))
    val enq_ptr = RegInit(false.B)
    val w = enq.bits.getWidth
    val nCopies = if (sliceBits > 0) ((w + sliceBits - 1) / sliceBits) max 1 else 1
    val deq_ptrs = Seq.tabulate(nCopies) { k =>
      val r = RegInit(false.B); if (nCopies > 1) { r.suggestName(s"deq_ptr_$k"); dontTouch(r) }; r }
    val deq_ptr = deq_ptrs.head
    val maybe_full = RegInit(false.B)
    val ptr_match = enq_ptr === deq_ptr
    val deq = Wire(Decoupled(chiselTypeOf(enq.bits)))
    enq.ready := !(ptr_match && maybe_full)
    deq.valid := !(ptr_match && !maybe_full)
    if (nCopies == 1) deq.bits := ram(deq_ptr)
    else {
      // field by field (never the whole entry as one UInt, which would read every bit and keep unread fields
      // alive, the 0018 lesson); a field's pointer copy is the one whose slice its bits fall in
      def leaves(d: Data): Seq[Data] = d match {
        case r: Record => r.elements.values.toSeq.flatMap(leaves)
        case v: Vec[_] => v.flatMap(leaves)
        case e => Seq(e)
      }
      var off = 0
      for (((dl, a), b) <- leaves(deq.bits).zip(leaves(ram(0))).zip(leaves(ram(1)))) {
        val lw = dl.getWidth
        if (lw <= sliceBits) {
          dl := Mux(deq_ptrs((off / sliceBits) min (nCopies - 1)), b, a)
        } else {
          // one expression over the whole field, with a select mask made of the pointer copies (each repeated over
          // its slice): a field built as a concatenation of per-slice multiplexers stays one net per slice through
          // the compiler, and the partition turned those nets into separate macro ports (wp13: 1601 -> 1616 ports)
          val sel = Cat((0 until lw by sliceBits).reverse.map { lo =>
            Fill((lo + sliceBits min lw) - lo, deq_ptrs(((off + lo) / sliceBits) min (nCopies - 1))) })
          dl := ((b.asUInt & sel) | (a.asUInt & ~sel)).asTypeOf(dl)
        }
        off += lw
      }
    }
    // free capture writes the free slot outside en (patch 0024): the slot holds nothing valid until an enqueue,
    // which happens on an en cycle and writes it then, so a write on another cycle is never observed. Gating it put
    // the half-rate enable on every data bit's load (probe wp13: the enable trees of the wide queues).
    if (freeCapture) { when (enq.ready) { ram(enq_ptr) := enq.bits } }
    when (en) {
      if (!freeCapture) { when (enq.fire) { ram(enq_ptr) := enq.bits } }
      when (enq.fire) { enq_ptr := !enq_ptr }
      when (deq.fire) { deq_ptrs.foreach(p => p := !p) }
      when (enq.fire =/= deq.fire) { maybe_full := enq.fire }
    }
    deq
  }

  // Systole (patch 0024): a one-entry register stage with free capture: the data register takes the input whenever
  // the stage is empty (outside en, for the reason given in regQueue2), the full flag updates only when en is high.
  // One transfer per two en cycles; used where a stage is needed for distance, not for throughput.
  def regSlot1[T <: Data](enq: DecoupledIO[T], en: Bool): DecoupledIO[T] = {
    val full = RegInit(false.B)
    val data = Reg(chiselTypeOf(enq.bits))
    val deq = Wire(Decoupled(chiselTypeOf(enq.bits)))
    enq.ready := !full
    deq.valid := full
    deq.bits := data
    when (!full) { data := enq.bits }
    when (en) { when (enq.fire) { full := true.B } .elsewhen (deq.fire) { full := false.B } }
    deq
  }

  // Systole (patch 0024): a ready/valid link that crosses between the half-rate region and full-rate logic.
  // Both valid and ready are ANDed with the phase bit, so the link fires only on the on phase, the cycle at
  // whose end the region's registers update; on the off phase neither side can see a transfer. Use it only on
  // crossings: inside the region the phase bit would enter deep logic as a one-cycle path.
  def hrGate[T <: Data](x: DecoupledIO[T], phase: Bool): DecoupledIO[T] = {
    val y = Wire(Decoupled(chiselTypeOf(x.bits)))
    y.valid := x.valid && phase
    y.bits := x.bits
    x.ready := y.ready && phase
    y
  }

  // The head entry is a plain register and the second slot is a tail register (patch 0020): deq.bits leaves
  // the queue straight from flops, with no read-pointer select fanning out over every bit of a wide payload;
  // the select is on the head's input, next to the queue. Invariant: the tail is valid only if the head is.
  def headRegQueue2[T <: Data](enq: DecoupledIO[T]): DecoupledIO[T] = {
    val head = Reg(chiselTypeOf(enq.bits))
    val tail = Reg(chiselTypeOf(enq.bits))
    val head_valid = RegInit(false.B)
    val tail_valid = RegInit(false.B)
    val deq = Wire(Decoupled(chiselTypeOf(enq.bits)))
    enq.ready := !tail_valid
    deq.valid := head_valid
    deq.bits := head
    when (deq.fire) {
      when (tail_valid) { head := tail; tail_valid := false.B }
        .otherwise { head_valid := false.B }
    }
    when (enq.fire) {
      val head_free = !head_valid || (deq.fire && !tail_valid)
      when (head_free) { head := enq.bits; head_valid := true.B }
        .otherwise { tail := enq.bits; tail_valid := true.B }
    }
    deq
  }

}

// Systole (patch 0023): an N-entry queue in registers with the interface and behaviour of chisel3.util.Queue (no
// pipe, no flow-through; count as Queue computes it). With freeCapture the free slot at the write pointer takes the
// input every cycle the queue has room, valid or not, and the pointer advances only on an enqueue: the slot is
// free when the queue is not full, so nothing valid is overwritten. The data registers' load enable is then
// "not full" (registers) instead of the input's valid, which on a wide payload is a late signal fanning out over
// every data bit (the writer request queue, write_norm_q and the reader response queue in the Scratchpad shell).
class RegQueue[T <: Data](gen: T, val entries: Int, freeCapture: Boolean, withEn: Boolean = false) extends Module {
  require(entries >= 2, "RegQueue: at least two entries")
  val io = IO(new QueueIO(gen, entries))
  // patch 0024: with withEn the pointers update only when en is high (the half-rate region's enable); free-capture
  // data writes stay outside it (see Util.regQueue2)
  val en = if (withEn) Some(IO(Input(Bool()))) else None
  val e = en.getOrElse(true.B)
  val ram = Reg(Vec(entries, gen))
  val enq_ptr = Counter(entries)
  val deq_ptr = Counter(entries)
  val maybe_full = RegInit(false.B)
  val ptr_match = enq_ptr.value === deq_ptr.value
  val empty = ptr_match && !maybe_full
  val full = ptr_match && maybe_full
  io.enq.ready := !full
  io.deq.valid := !empty
  io.deq.bits := ram(deq_ptr.value)
  if (freeCapture) { when (io.enq.ready) { ram(enq_ptr.value) := io.enq.bits } }
  when (e) {
    if (!freeCapture) { when (io.enq.fire) { ram(enq_ptr.value) := io.enq.bits } }
    when (io.enq.fire) { enq_ptr.inc() }
    when (io.deq.fire) { deq_ptr.inc() }
    when (io.enq.fire =/= io.deq.fire) { maybe_full := io.enq.fire }
  }
  val ptr_diff = enq_ptr.value - deq_ptr.value
  if (isPow2(entries)) {
    io.count := Mux(maybe_full && ptr_match, entries.U, 0.U) | ptr_diff
  } else {
    io.count := Mux(ptr_match, Mux(maybe_full, entries.asUInt, 0.U),
      Mux(deq_ptr.value > enq_ptr.value, entries.asUInt + ptr_diff, ptr_diff))
  }
}


// Systole (patch 0032, revision 2, 2026-11-16): a read-request port toward a receiver whose ready arrives too late
// to use in the cycle it answers. The frozen Scratchpad's bank read ready leaves the macro about 1.4 ns into the next
// cycle (its IO was never timed when it was built), so any requester whose next request depends on this cycle's
// ready forms a loop through the macro that no clock schedule can meet (fp4: -475 ps mean over two registers).
// Go-back-N replay: requests leave one per cycle from a buffer without looking at ready. Ready is registered twice
// (rd1, rd2), aligned with a record of which entry was sent, and only then compared: an accepted entry at the head
// retires; a refused head rewinds the send pointer to itself; an entry accepted while an earlier one was refused is
// speculative and its answer is discarded. The receiver answers every accepted request, in acceptance order, so a
// keep/discard FIFO written at the comparison removes those answers. Reads have no side effects, so a read accepted
// twice is harmless. Nothing driven to the receiver depends on ready from the same or the previous cycle: a loop
// through ready crosses at least four registers.
//   in:   requests from the requester          out:  requests to the receiver (out.ready is the late ready)
//   rin:  the receiver's answers (registered by the caller)   rout: kept answers, in request order
class LateReadyReadPort[Req <: Data, Resp <: Data](reqT: Req, respT: Resp, W: Int = 8, KD: Int = 16, tag: Int = 0) extends Module {
  require(isPow2(W) && W >= 4 && KD >= 8)
  val io = IO(new Bundle {
    val in = Flipped(Decoupled(reqT))
    val out = Decoupled(reqT)
    val rin = Flipped(Decoupled(respT))
    val rout = Decoupled(respT)
    val rewinds = Output(UInt(32.W))   // refused heads so far (simulation visibility)
  })
  val n = log2Ceil(W)
  val buf = Reg(Vec(W, reqT))
  val h = RegInit(0.U((n + 1).W))   // oldest entry not yet accepted
  val s = RegInit(0.U((n + 1).W))   // next entry to send
  val t = RegInit(0.U((n + 1).W))   // next free slot
  io.in.ready := (t - h) < W.U
  when (io.in.fire) { buf(t(n - 1, 0)) := io.in.bits; t := t + 1.U }

  // keep (true) or discard (false), one entry per accepted request, in acceptance order
  val kq = Module(new Queue(Bool(), KD))
  val sent1 = RegInit(false.B); val idx1 = Reg(UInt((n + 1).W)); val rd1 = RegInit(false.B)
  val sent2 = RegInit(false.B); val idx2 = Reg(UInt((n + 1).W)); val rd2 = RegInit(false.B)
  // room in the keep FIFO for every request whose outcome is still unknown, and for this one
  val room = (kq.io.count +& sent1.asUInt +& sent2.asUInt) < KD.U
  io.out.valid := s =/= t && room
  io.out.bits := buf(s(n - 1, 0))

  sent1 := io.out.valid; idx1 := s; rd1 := io.out.ready
  sent2 := sent1; idx2 := idx1; rd2 := rd1

  val atHead = idx2 === h
  val retire = sent2 && rd2 && atHead
  val rewind = sent2 && !rd2 && atHead
  kq.io.enq.valid := sent2 && rd2
  kq.io.enq.bits := atHead
  assert(!kq.io.enq.valid || kq.io.enq.ready, "LateReadyReadPort: keep FIFO overflow")
  when (retire) { h := h + 1.U }
  when (rewind) { s := h }.elsewhen (io.out.valid) { s := s + 1.U }
  val nrew = RegInit(0.U(32.W)); when (rewind) { nrew := nrew + 1.U }; io.rewinds := nrew
  // simulation only: the port's state every 65536 cycles while it holds anything
  val dbg_cyc = RegInit(0.U(32.W)); dbg_cyc := dbg_cyc + 1.U
  when (dbg_cyc(15, 0) === 0.U && (s =/= t || h =/= t || kq.io.count =/= 0.U || io.rin.valid)) {
    printf(p"LateReadyReadPort ${tag.U} STATE cyc $dbg_cyc h $h s $s t $t kq ${kq.io.count} kqv ${kq.io.deq.valid} keep ${kq.io.deq.bits} rinv ${io.rin.valid} routv ${io.rout.valid} routr ${io.rout.ready} outv ${io.out.valid} outr ${io.out.ready} inv ${io.in.valid} inr ${io.in.ready} rew $nrew\n")
  }
  // simulation only: the first eight rewinds, then every 4096th, with the port's state
  when (rewind && (nrew < 8.U || nrew(11, 0) === 0.U)) {
    printf(p"LateReadyReadPort ${tag.U} rewind ${nrew + 1.U} h $h s $s t $t kq ${kq.io.count} kqv ${kq.io.deq.valid} keep ${kq.io.deq.bits} rinv ${io.rin.valid} routr ${io.rout.ready} sent1 $sent1 rd1 $rd1\n")
  }

  val take = io.rin.valid && kq.io.deq.valid && (!kq.io.deq.bits || io.rout.ready)
  io.rout.valid := io.rin.valid && kq.io.deq.valid && kq.io.deq.bits
  io.rout.bits := io.rin.bits
  io.rin.ready := take
  kq.io.deq.ready := take
}
