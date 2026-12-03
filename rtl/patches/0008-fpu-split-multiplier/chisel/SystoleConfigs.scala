package chipyard

import org.chipsalliance.cde.config.{Config}
import gemmini._
import saturn.common.VectorParams

// Saturn shares Rocket's scalar FPU for its vector floating-point multiply-add (useScalarFPFMA), so
// the scalar FMA latency is fixed to fmaPipeDepth - 1. Depth 6 makes that latency 5: the 53x53
// mantissa multiply is split across two stages and the rounded result is registered, which is what
// lets the FPU reach the 1 GHz core clock (it was 636 MHz typical with the stock depth of 4).
object SystoleVector {
  val params = VectorParams(fmaPipeDepth = 6)
}

// Rocket + Saturn only (no Gemmini): the small model used to run the riscv-tests floating-point
// suites in Verilator against the deeper FMA pipeline. Same core and FPU parameters as the flagship.
class SystoleFPUCheckConfig extends Config(
  new saturn.rocket.WithRocketVectorUnit(256, 128, SystoleVector.params) ++
  new freechips.rocketchip.rocket.WithNHugeCores(1) ++
  new chipyard.config.AbstractConfig)

// De-risk (already elaborated OK): Saturn + stock Gemmini + Rocket.
class SystoleSaturnTestConfig extends Config(
  new saturn.rocket.WithRocketVectorUnit(256, 128) ++
  new gemmini.DefaultGemminiConfig ++
  new freechips.rocketchip.rocket.WithNHugeCores(1) ++
  new chipyard.config.AbstractConfig)

// The Systole FP8 datapath: E4M3 in/weight, FP16 partials + FP16 accumulate, output-stationary.
object SystoleGemmini {
  def fp8(dim: Int) = GemminiFPConfigs.FP16DefaultConfig.copy(
    inputType = Float(4,4), weightType = Float(4,4),
    spatialArrayInputType = Float(4,4), spatialArrayWeightType = Float(4,4),
    spatialArrayOutputType = Float(5,11), accType = Float(5,11),
    dataflow = Dataflow.OS, has_nonlinear_activations = false,
    meshRows = dim, meshColumns = dim,
    sp_capacity = CapacityInKilobytes(1024), acc_capacity = CapacityInKilobytes(128))
}

// The Systole INTEGER datapath: int8 in/weight, int32 accumulate, output-stationary.
// The accumulate recurrence becomes an int8 multiply plus an int32 add (no floating-point
// align/normalize/round in the loop), which lifts the Fmax ceiling well past the FP
// recurrence. This is the v1 TPU (Tensor Processing Unit) datapath. Based on Gemmini's
// native default integer config (already SInt(8) in/weight, SInt(32) accumulate).
object SystoleGemminiInt {
  def int8(dim: Int) = GemminiConfigs.defaultConfig.copy(
    dataflow = Dataflow.OS, has_nonlinear_activations = false,
    meshRows = dim, meshColumns = dim,
    sp_capacity = CapacityInKilobytes(1024), acc_capacity = CapacityInKilobytes(128))
}

// Saturn + int8 Gemmini (16x16) + Rocket - the integer Processing Element Fmax experiment.
// Small mesh so the Processing Element module (defined once, instantiated 256x) is cheap.
class SystoleInt8Saturn16Config extends Config(
  new saturn.rocket.WithRocketVectorUnit(256, 128) ++
  new gemmini.DefaultGemminiConfig(SystoleGemminiInt.int8(16)) ++
  new freechips.rocketchip.rocket.WithNHugeCores(1) ++
  new chipyard.config.AbstractConfig)

// Saturn + FP8 Gemmini (16x16) + Rocket - verify the FP8 migration.
class SystoleFP8SaturnConfig extends Config(
  new saturn.rocket.WithRocketVectorUnit(256, 128) ++
  new gemmini.DefaultGemminiConfig(SystoleGemmini.fp8(16)) ++
  new freechips.rocketchip.rocket.WithNHugeCores(1) ++
  new chipyard.config.AbstractConfig)

// The flagship (PD target): Saturn + FP8 Gemmini (128x128) + Rocket.
class SystoleFP8SaturnFlagshipConfig extends Config(
  new saturn.rocket.WithRocketVectorUnit(256, 128) ++
  new gemmini.DefaultGemminiConfig(SystoleGemmini.fp8(128)) ++
  new freechips.rocketchip.rocket.WithNHugeCores(1) ++
  new chipyard.config.AbstractConfig)

// Largest-flat-mesh candidates (128x128 OOMs flat - needs hierarchical sub-array macro for PD).
class SystoleFP8Saturn64Config extends Config(
  new saturn.rocket.WithRocketVectorUnit(256, 128) ++
  new gemmini.DefaultGemminiConfig(SystoleGemmini.fp8(64)) ++
  new freechips.rocketchip.rocket.WithNHugeCores(1) ++
  new chipyard.config.AbstractConfig)

class SystoleFP8Saturn32Config extends Config(
  new saturn.rocket.WithRocketVectorUnit(256, 128) ++
  new gemmini.DefaultGemminiConfig(SystoleGemmini.fp8(32)) ++
  new freechips.rocketchip.rocket.WithNHugeCores(1) ++
  new chipyard.config.AbstractConfig)

// HIERARCHICAL 128x128: a 4x4 mesh of 32x32 sub-array Tiles. Chisel elaborates the Tile
// (1024 PEs) once and instantiates it 16x, so the flat-instance count never hits 16384.
// The Tile becomes the natural hardening macro (harden once, array 16x for PD).
object SystoleGemminiHier {
  def fp8(meshDim: Int, tileDim: Int) = GemminiFPConfigs.FP16DefaultConfig.copy(
    inputType = Float(4,4), weightType = Float(4,4),
    spatialArrayInputType = Float(4,4), spatialArrayWeightType = Float(4,4),
    spatialArrayOutputType = Float(5,11), accType = Float(5,11),
    dataflow = Dataflow.OS, has_nonlinear_activations = false,
    meshRows = meshDim, meshColumns = meshDim,
    tileRows = tileDim, tileColumns = tileDim,
    sp_capacity = CapacityInKilobytes(1024), acc_capacity = CapacityInKilobytes(128))
}

// 128x128 as 4x4 mesh of 32x32 tiles + Saturn + Rocket (the PD flagship, hierarchical).
class SystoleFP8SaturnHierConfig extends Config(
  new saturn.rocket.WithRocketVectorUnit(256, 128, SystoleVector.params) ++
  new gemmini.DefaultGemminiConfig(SystoleGemminiHier.fp8(4, 32)) ++
  new freechips.rocketchip.rocket.WithNHugeCores(1) ++
  new chipyard.config.AbstractConfig)

// 128x128 as an 8x8 mesh of 16x16 tiles. Shallower combinational tile (16-deep instead
// of 32) roughly doubles the combinational Fmax, still elaborates hierarchically (the
// 256-PE Tile is built once and stamped 64x). This is the Option B foundation; the Tile
// internals later get pipelined (Option C) on the SAME hierarchy for the single-PE Fmax.
class SystoleFP8SaturnHier816Config extends Config(
  new saturn.rocket.WithRocketVectorUnit(256, 128) ++
  new gemmini.DefaultGemminiConfig(SystoleGemminiHier.fp8(8, 16)) ++
  new freechips.rocketchip.rocket.WithNHugeCores(1) ++
  new chipyard.config.AbstractConfig)
