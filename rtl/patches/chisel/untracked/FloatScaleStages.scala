package gemmini

import chisel3._
import chisel3.util._
import hardfloat._

// Systole (patch 0012): the floating-point scale multiply cut into pipeline stages.
//
// Arithmetic[Float]'s `t * u` is: recode both operands, resize u to t's format (RecFNToRecFN,
// round-to-nearest-even), multiply in t's format (MulRecFN), unrecode; the accumulator scaler then
// clips the product to the read-out format (clippedToWidthOf: RecFNToRecFN again). The scalers apply
// all of that combinationally to a whole row and only then enter their `latency`-deep pipeline, so
// the pipeline is a delay line behind 2-3 ns of logic (the AccumulatorSubsystem's wall after patch
// 0011, 2026-09-27: 621 MHz typical register-to-register, 325 MHz on the port path).
//
// These four functions are the same computation with the registers moved between its natural
// pieces; each is pure, and the caller places the registers (gemmini's Pipeline with per-stage
// functions, which keeps the scalers' stall behaviour exactly). The cut inside the multiply is the one
// hardfloat's own MulRecFN is built from: MulFullRawFN (the full significand product) in one stage,
// its narrowing plus RoundRawFNToRecFN in the next. Only non-NaN values are promised bit-exact with
// the combinational form (a NaN's payload is canonicalised by the conversions either way).
//
//   stage 0  recode(e)            and, once per row,  scaleRec(scale)   (recode + resize)
//   stage 1  multiply(e_rec, scale_rec)               full significand product, packed
//   stage 2  round(packed)                            narrow + round to t's recoded format
//   stage 3  output(rec, t, r)                        resize to the output format r, unrecode
object FloatScaleStages {
  def supports(t: Data, u: Data): Boolean = (t, u) match {
    case (_: Float, _: Float) => true
    case _ => false
  }

  def recW(t: Float): Int = t.expWidth + t.sigWidth + 1

  class FullRaw(t: Float) extends Bundle {
    val invalidExc = Bool()
    val raw = new RawFloat(t.expWidth, t.sigWidth * 2 - 1)
  }
  def fullRawW(t: Float): Int = (new FullRaw(t)).getWidth

  // the width of the per-element scratch word every stage reads and writes
  def stageW(t: Float): Int = recW(t) max fullRawW(t)

  def recode(e: UInt, t: Float): UInt =
    if (t.isRecoded) e else recFNFromFN(t.expWidth, t.sigWidth, e)

  // the scale operand in two steps when the pipeline has a stage to spare (latency >= 5): recode it
  // in its own format in front of the first register, resize it to the element format in the next
  // stage. On the routed macro the resize (500 ps) behind the input queue's 2148-wide output mux was
  // the wall left after the SRAM path (2026-10-05, -161 ps at the typical corner).
  def scaleRecOwn(s: UInt, u: Float): UInt = if (u.isRecoded) s else recFNFromFN(u.expWidth, u.sigWidth, s)
  def scaleResize(s_rec_u: UInt, u: Float, t: Float): UInt =
    if (u.expWidth == t.expWidth && u.sigWidth == t.sigWidth) s_rec_u(recW(t) - 1, 0) else {
      val resizer = Module(new RecFNToRecFN(u.expWidth, u.sigWidth, t.expWidth, t.sigWidth))
      resizer.io.in := s_rec_u(recW(u) - 1, 0)
      resizer.io.roundingMode := consts.round_near_even
      resizer.io.detectTininess := consts.tininess_afterRounding
      resizer.io.out
    }
  def scaleRecW(u: Float, t: Float): Int = recW(u) max recW(t)

  def scaleRec(s: UInt, u: Float, t: Float): UInt = {
    val s_rec = if (u.isRecoded) s else recFNFromFN(u.expWidth, u.sigWidth, s)
    if (u.expWidth == t.expWidth && u.sigWidth == t.sigWidth) s_rec else {
      val resizer = Module(new RecFNToRecFN(u.expWidth, u.sigWidth, t.expWidth, t.sigWidth))
      resizer.io.in := s_rec
      resizer.io.roundingMode := consts.round_near_even
      resizer.io.detectTininess := consts.tininess_afterRounding
      resizer.io.out
    }
  }

  def multiply(e_rec: UInt, s_rec: UInt, t: Float): UInt = {
    val mul = Module(new MulFullRawFN(t.expWidth, t.sigWidth))
    mul.io.a := rawFloatFromRecFN(t.expWidth, t.sigWidth, e_rec(recW(t) - 1, 0))
    mul.io.b := rawFloatFromRecFN(t.expWidth, t.sigWidth, s_rec)
    val o = Wire(new FullRaw(t))
    o.invalidExc := mul.io.invalidExc
    o.raw := mul.io.rawOut
    o.asUInt
  }

  def round(packed: UInt, t: Float): UInt = {
    val full = packed(fullRawW(t) - 1, 0).asTypeOf(new FullRaw(t))
    // MulRawFN's narrowing of the full product, verbatim
    val narrow = Wire(new RawFloat(t.expWidth, t.sigWidth + 2))
    narrow.isNaN := full.raw.isNaN
    narrow.isInf := full.raw.isInf
    narrow.isZero := full.raw.isZero
    narrow.sign := full.raw.sign
    narrow.sExp := full.raw.sExp
    val sig = full.raw.sig
    narrow.sig := Cat(sig >> (t.sigWidth - 2), sig(t.sigWidth - 3, 0).orR)
    val rounder = Module(new RoundRawFNToRecFN(t.expWidth, t.sigWidth, 0))
    rounder.io.invalidExc := full.invalidExc
    rounder.io.infiniteExc := false.B
    rounder.io.in := narrow
    rounder.io.roundingMode := consts.round_near_even
    rounder.io.detectTininess := consts.tininess_afterRounding
    rounder.io.out
  }

  def output(rec: UInt, t: Float, r: Float): UInt = {
    val rec_t = rec(recW(t) - 1, 0)
    val rec_r = if (r.expWidth == t.expWidth && r.sigWidth == t.sigWidth) rec_t else {
      val resizer = Module(new RecFNToRecFN(t.expWidth, t.sigWidth, r.expWidth, r.sigWidth))
      resizer.io.in := rec_t
      resizer.io.roundingMode := consts.round_near_even
      resizer.io.detectTininess := consts.tininess_afterRounding
      resizer.io.out
    }
    if (r.isRecoded) rec_r else fNFromRecFN(r.expWidth, r.sigWidth, rec_r)
  }
}
