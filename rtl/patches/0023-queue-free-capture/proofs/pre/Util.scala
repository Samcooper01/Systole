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
  def regQueue2[T <: Data](enq: DecoupledIO[T]): DecoupledIO[T] = {
    val ram = Reg(Vec(2, chiselTypeOf(enq.bits)))
    val enq_ptr = RegInit(false.B)
    val deq_ptr = RegInit(false.B)
    val maybe_full = RegInit(false.B)
    val ptr_match = enq_ptr === deq_ptr
    val deq = Wire(Decoupled(chiselTypeOf(enq.bits)))
    enq.ready := !(ptr_match && maybe_full)
    deq.valid := !(ptr_match && !maybe_full)
    deq.bits := ram(deq_ptr)
    when (enq.fire) { ram(enq_ptr) := enq.bits; enq_ptr := !enq_ptr }
    when (deq.fire) { deq_ptr := !deq_ptr }
    when (enq.fire =/= deq.fire) { maybe_full := enq.fire }
    deq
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
