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
    sp_capacity = CapacityInKilobytes(1024), acc_capacity = CapacityInKilobytes(128),
    // Systole (patch 0011): the accumulate adder takes three pipeline stages (patch 0008's pipelined
    // multiply-add inside Gemmini's add), so the accumulator's read-modify-write latency is 4 (was 2):
    // AccPipe's latency is acc_latency - 1 and the forwarding of in-flight writes is acc_latency deep.
    // Systole (patch 0014): the accumulate adder's operands are registered after the SRAM read,
    // so the read-modify-write latency is 5 (patch 0011 made it 4 for the pipelined add).
    // 2026-10-07: 6. The routed macro's wall at 994.9 MHz typical was the adder's rounding stage
    // straight into the far SRAM banks' write data (-105 ps); the sixth stage is a plain register
    // after the rounding (patch 0011's addPipelined), so the write data leaves a register.
    // 2026-10-23 (patch 0025): 7. The accumulate's SRAM read is issued one cycle after the write is accepted
    // (from a register, not the macro's write-valid pin), so the read-modify-write pipeline is one deeper.
    acc_latency = 7,
    acc_adder_input_registered = true,
    // Systole (patch 0012): the accumulator and move-in scalers compute their Float multiply inside
    // their 4-deep pipelines instead of in front of them (the macro's wall after patch 0011).
    staged_float_scale = true,
    // the read-out scaler at latency 5: the scale factor's resize gets a stage of its own (2026-10-05)
    acc_scale_args = Some(GemminiFPConfigs.FP16DefaultConfig.acc_scale_args.get.copy(latency = 5)),
    // Systole (patch 0013): the accumulator's read-response queue is a registered two-entry queue
    // (the stock one-entry flow-through queue puts the SRAM output through a 2048-wide select).
    acc_read_resp_registered = true,
    // Systole (patch 0015): DMA engines ready from idle only (the shell's writer wall)
    dma_registered_ready = true,
    // Systole (patches 0016, 0017): the accumulator's read request and the DMA writer's request each
    // cross their boundary through a two-entry queue (registered ready; the shell's handshake loops)
    acc_read_req_registered = true,
    dma_writer_req_registered = true,
    // Systole (patch 0018): each pixel repeater's response through a two-entry queue (the shell's
    // move-in wall: the repeater's multiply, shift and floorSub took a full cycle at the slow corner)
    pixel_repeater_resp_registered = true,
    // Systole (patches 0019, 0020): the DMA reader's beat registered with its transaction entry; the
    // pixel repeater queues' head in a plain register (the shell's reader loop and SRAM write walls)
    dma_reader_beat_registered = true,
    // Systole (patch 0020, off since probe wp4): the head-register queue moved the select onto the queue's
    // input, where the dequeue (fed by the accumulator's write ready from the macro's far edge) drove 2352
    // register selects; patch 0021's write register fixes the scratchpad writes instead
    spad_write_head_registered = false,
    // Systole (patch 0021): each scratchpad bank's arbitrated write registered before the SRAM
    spad_write_registered = true,
    // Systole (patch 0022): the move-in path crosses the accumulator macro through register queues
    mvin_boundary_registered = true,
    // Systole (patch 0023): wide queues capture into their free slot whenever they have room
    queue_free_capture = true,
    // Systole (patch 0024): the DMA engines and the move-in/move-out queues at half rate, same clock
    dma_half_rate = true,
    // Systole (patch 0025): the accumulator macro's handshakes registered at its boundary
    macro_boundary_registered = true,
    // Systole (patch 0026): the banks' write and read decisions take the half-rate inputs from registers or
    // bank-local phase copies
    hr_bank_local = true,
    // Systole (patch 0027): the move-out request registered between the write dispatch queue and the banks
    hr_mvout_req_registered = true,
    // Systole (patch 0028): each bank's "a move-in queue head writes this bank" from its own register
    hr_mvin_bank_local = true)
}

// Rocket + the FP8 Gemmini at 16x16, no Saturn: the accumulator check model (patch 0011). The
// accumulator, scaler and DMA are the flagship's; only the array is small so the model builds fast.
class SystoleAccCheckConfig extends Config(
  new gemmini.DefaultGemminiConfig(SystoleGemmini.fp8(16)) ++
  new freechips.rocketchip.rocket.WithNHugeCores(1) ++
  new chipyard.config.AbstractConfig)

// The same check model with the STOCK accumulator latency (2), the control for patch 0011's tests
// (built with the Gemmini edits stashed, so the adder is the stock combinational one).
class SystoleAccCheckStockConfig extends Config(
  new gemmini.DefaultGemminiConfig(SystoleGemmini.fp8(16).copy(acc_latency = 2)) ++
  new freechips.rocketchip.rocket.WithNHugeCores(1) ++
  new chipyard.config.AbstractConfig)

// The check model with the registered accumulator read-response queue (the fallback for the macro's
// read-response wall, default off everywhere else): must print the same words as the other models.
class SystoleAccCheckRegRespConfig extends Config(
  new gemmini.DefaultGemminiConfig(SystoleGemmini.fp8(16).copy(acc_read_resp_registered = true)) ++
  new freechips.rocketchip.rocket.WithNHugeCores(1) ++
  new chipyard.config.AbstractConfig)

// The check model with the adder's operands registered after the SRAM read (patch 0014, accumulator
// latency 5): must print the same words as the stock model.
class SystoleAccCheckAdderInConfig extends Config(
  new gemmini.DefaultGemminiConfig(SystoleGemmini.fp8(16).copy(acc_latency = 5, acc_adder_input_registered = true)) ++
  new freechips.rocketchip.rocket.WithNHugeCores(1) ++
  new chipyard.config.AbstractConfig)

// Everything proposed for the next macro build: patches 0011-0014 plus the read-out scaler at
// latency 5 (its scale resize in a stage of its own). Must print the same words as the stock model.
class SystoleAccCheckAllConfig extends Config(
  new gemmini.DefaultGemminiConfig(SystoleGemmini.fp8(16).copy(acc_latency = 5, acc_adder_input_registered = true,
    acc_scale_args = Some(SystoleGemmini.fp8(16).acc_scale_args.get.copy(latency = 5)))) ++
  new freechips.rocketchip.rocket.WithNHugeCores(1) ++
  new chipyard.config.AbstractConfig)

// Patches 0016 and 0017 on top of everything: the accumulator read request and the DMA writer request
// each behind a two-entry queue. Must print the same words as the stock model.
class SystoleAccCheckBoundaryConfig extends Config(
  new gemmini.DefaultGemminiConfig(SystoleGemmini.fp8(16).copy(acc_latency = 5, acc_adder_input_registered = true,
    acc_scale_args = Some(SystoleGemmini.fp8(16).acc_scale_args.get.copy(latency = 5)), dma_registered_ready = true,
    acc_read_req_registered = true, dma_writer_req_registered = true)) ++
  new freechips.rocketchip.rocket.WithNHugeCores(1) ++
  new chipyard.config.AbstractConfig)

// Patches 0016 and 0017 plus acc_latency 6 (the sixth accumulate stage is a plain register after
// the rounding, in front of the SRAM write). Must print the same words as the stock model.
class SystoleAccCheckLat6Config extends Config(
  new gemmini.DefaultGemminiConfig(SystoleGemmini.fp8(16).copy(acc_latency = 6, acc_adder_input_registered = true,
    acc_scale_args = Some(SystoleGemmini.fp8(16).acc_scale_args.get.copy(latency = 5)), dma_registered_ready = true,
    acc_read_req_registered = true, dma_writer_req_registered = true)) ++
  new freechips.rocketchip.rocket.WithNHugeCores(1) ++
  new chipyard.config.AbstractConfig)

// Patch 0018 on the Lat6 model: each pixel repeater's response through a two-entry queue. Must print
// the same words as the stock model (every move-in word passes a pixel repeater).
class SystoleAccCheckRepConfig extends Config(
  new gemmini.DefaultGemminiConfig(SystoleGemmini.fp8(16).copy(acc_latency = 6, acc_adder_input_registered = true,
    acc_scale_args = Some(SystoleGemmini.fp8(16).acc_scale_args.get.copy(latency = 5)), dma_registered_ready = true,
    acc_read_req_registered = true, dma_writer_req_registered = true, pixel_repeater_resp_registered = true)) ++
  new freechips.rocketchip.rocket.WithNHugeCores(1) ++
  new chipyard.config.AbstractConfig)

// Patches 0019 and 0020 on the Rep model (0011 to 0020): the DMA reader's beat registered with its
// transaction entry, and the pixel repeater queues with their head in a plain register. Must print the
// same words as the stock model.
class SystoleAccCheckReaderConfig extends Config(
  new gemmini.DefaultGemminiConfig(SystoleGemmini.fp8(16).copy(acc_latency = 6, acc_adder_input_registered = true,
    acc_scale_args = Some(SystoleGemmini.fp8(16).acc_scale_args.get.copy(latency = 5)), dma_registered_ready = true,
    acc_read_req_registered = true, dma_writer_req_registered = true, pixel_repeater_resp_registered = true,
    dma_reader_beat_registered = true, spad_write_head_registered = true)) ++
  new freechips.rocketchip.rocket.WithNHugeCores(1) ++
  new chipyard.config.AbstractConfig)

// Patches 0011 to 0019 and 0021 (0020 off): the scratchpad bank writes registered before the SRAM, reads
// refused in the decide and land cycles. Must print the same words as the stock model.
class SystoleAccCheckWriteRegConfig extends Config(
  new gemmini.DefaultGemminiConfig(SystoleGemmini.fp8(16).copy(acc_latency = 6, acc_adder_input_registered = true,
    acc_scale_args = Some(SystoleGemmini.fp8(16).acc_scale_args.get.copy(latency = 5)), dma_registered_ready = true,
    acc_read_req_registered = true, dma_writer_req_registered = true, pixel_repeater_resp_registered = true,
    dma_reader_beat_registered = true, spad_write_head_registered = false, spad_write_registered = true)) ++
  new freechips.rocketchip.rocket.WithNHugeCores(1) ++
  new chipyard.config.AbstractConfig)

// Patches 0011 to 0019, 0021 and 0022 (0020 off): the move-in path crosses the accumulator macro through
// register queues. Must print the same words as the stock model.
class SystoleAccCheckMvinConfig extends Config(
  new gemmini.DefaultGemminiConfig(SystoleGemmini.fp8(16).copy(acc_latency = 6, acc_adder_input_registered = true,
    acc_scale_args = Some(SystoleGemmini.fp8(16).acc_scale_args.get.copy(latency = 5)), dma_registered_ready = true,
    acc_read_req_registered = true, dma_writer_req_registered = true, pixel_repeater_resp_registered = true,
    dma_reader_beat_registered = true, spad_write_head_registered = false, spad_write_registered = true,
    mvin_boundary_registered = true)) ++
  new freechips.rocketchip.rocket.WithNHugeCores(1) ++
  new chipyard.config.AbstractConfig)

// Patches 0011 to 0019 and 0021 to 0023 (0020 off): wide queues capture into their free slot whenever they have
// room. Must print the same words as the stock model.
class SystoleAccCheckFreeCapConfig extends Config(
  new gemmini.DefaultGemminiConfig(SystoleGemmini.fp8(16).copy(acc_latency = 6, acc_adder_input_registered = true,
    acc_scale_args = Some(SystoleGemmini.fp8(16).acc_scale_args.get.copy(latency = 5)), dma_registered_ready = true,
    acc_read_req_registered = true, dma_writer_req_registered = true, pixel_repeater_resp_registered = true,
    dma_reader_beat_registered = true, spad_write_head_registered = false, spad_write_registered = true,
    mvin_boundary_registered = true, queue_free_capture = true)) ++
  new freechips.rocketchip.rocket.WithNHugeCores(1) ++
  new chipyard.config.AbstractConfig)

// Patches 0011 to 0019 and 0021 to 0024 (0020 off): the DMA engines at half rate on the same clock. Must print the
// same words as the stock model. The simulator is built from the collateral after rtl/patches/half_rate/hr_region.py.
class SystoleAccCheckHalfRateConfig extends Config(
  new gemmini.DefaultGemminiConfig(SystoleGemmini.fp8(16).copy(acc_latency = 6, acc_adder_input_registered = true,
    acc_scale_args = Some(SystoleGemmini.fp8(16).acc_scale_args.get.copy(latency = 5)), dma_registered_ready = true,
    acc_read_req_registered = true, dma_writer_req_registered = true, pixel_repeater_resp_registered = true,
    dma_reader_beat_registered = true, spad_write_head_registered = false, spad_write_registered = true,
    mvin_boundary_registered = true, queue_free_capture = true, dma_half_rate = true)) ++
  new freechips.rocketchip.rocket.WithNHugeCores(1) ++
  new chipyard.config.AbstractConfig)

// Patch 0025 on top of 0011 to 0019 and 0021 to 0024: the accumulator macro's handshakes registered at its boundary
// (multiplier and scaler responses through two-entry register queues; the multiplier request queues and the
// normalizer's passthrough queue capture into their free slot). Must print the same words as the stock model. Built
// like SystoleAccCheckHalfRateConfig (hr_region.py on the collateral).
class SystoleAccCheckMacroBoundaryConfig extends Config(
  new gemmini.DefaultGemminiConfig(SystoleGemmini.fp8(16).copy(acc_latency = 7, acc_adder_input_registered = true,
    acc_scale_args = Some(SystoleGemmini.fp8(16).acc_scale_args.get.copy(latency = 5)), dma_registered_ready = true,
    acc_read_req_registered = true, dma_writer_req_registered = true, pixel_repeater_resp_registered = true,
    dma_reader_beat_registered = true, spad_write_head_registered = false, spad_write_registered = true,
    mvin_boundary_registered = true, queue_free_capture = true, dma_half_rate = true,
    macro_boundary_registered = true)) ++
  new freechips.rocketchip.rocket.WithNHugeCores(1) ++
  new chipyard.config.AbstractConfig)

// Patch 0026 on top of 0025: the move-in last-beat term registered, the write dispatch queue's valid gated at each bank.
// Must print the same words as the stock model. Built like SystoleAccCheckHalfRateConfig (hr_region.py on the collateral).
class SystoleAccCheckBankLocalConfig extends Config(
  new gemmini.DefaultGemminiConfig(SystoleGemmini.fp8(16).copy(acc_latency = 7, acc_adder_input_registered = true,
    acc_scale_args = Some(SystoleGemmini.fp8(16).acc_scale_args.get.copy(latency = 5)), dma_registered_ready = true,
    acc_read_req_registered = true, dma_writer_req_registered = true, pixel_repeater_resp_registered = true,
    dma_reader_beat_registered = true, spad_write_head_registered = false, spad_write_registered = true,
    mvin_boundary_registered = true, queue_free_capture = true, dma_half_rate = true,
    macro_boundary_registered = true, hr_bank_local = true)) ++
  new freechips.rocketchip.rocket.WithNHugeCores(1) ++
  new chipyard.config.AbstractConfig)

// Patch 0027 on top of 0026: the move-out request registered between the write dispatch queue and the banks. Must
// print the same words as the stock model. Built like SystoleAccCheckHalfRateConfig (hr_region.py on the collateral).
class SystoleAccCheckMvoutRegConfig extends Config(
  new gemmini.DefaultGemminiConfig(SystoleGemmini.fp8(16).copy(acc_latency = 7, acc_adder_input_registered = true,
    acc_scale_args = Some(SystoleGemmini.fp8(16).acc_scale_args.get.copy(latency = 5)), dma_registered_ready = true,
    acc_read_req_registered = true, dma_writer_req_registered = true, pixel_repeater_resp_registered = true,
    dma_reader_beat_registered = true, spad_write_head_registered = false, spad_write_registered = true,
    mvin_boundary_registered = true, queue_free_capture = true, dma_half_rate = true,
    macro_boundary_registered = true, hr_bank_local = true, hr_mvout_req_registered = true)) ++
  new freechips.rocketchip.rocket.WithNHugeCores(1) ++
  new chipyard.config.AbstractConfig)

// Patch 0028 on top of 0027: each scratchpad bank takes "a move-in or zero-writer queue head writes this bank" from its
// own register. Must print the same words as the stock model. Built like SystoleAccCheckHalfRateConfig.
class SystoleAccCheckMvinBankConfig extends Config(
  new gemmini.DefaultGemminiConfig(SystoleGemmini.fp8(16).copy(acc_latency = 7, acc_adder_input_registered = true,
    acc_scale_args = Some(SystoleGemmini.fp8(16).acc_scale_args.get.copy(latency = 5)), dma_registered_ready = true,
    acc_read_req_registered = true, dma_writer_req_registered = true, pixel_repeater_resp_registered = true,
    dma_reader_beat_registered = true, spad_write_head_registered = false, spad_write_registered = true,
    mvin_boundary_registered = true, queue_free_capture = true, dma_half_rate = true,
    macro_boundary_registered = true, hr_bank_local = true, hr_mvout_req_registered = true, hr_mvin_bank_local = true)) ++
  new freechips.rocketchip.rocket.WithNHugeCores(1) ++
  new chipyard.config.AbstractConfig)

// Patch 0029 on top of 0028: each scratchpad bank's response data from a register loaded on arrival. Must print the
// same words as the stock model. Built like SystoleAccCheckHalfRateConfig.
class SystoleAccCheckRespDataConfig extends Config(
  new gemmini.DefaultGemminiConfig(SystoleGemmini.fp8(16).copy(acc_latency = 7, acc_adder_input_registered = true,
    acc_scale_args = Some(SystoleGemmini.fp8(16).acc_scale_args.get.copy(latency = 5)), dma_registered_ready = true,
    acc_read_req_registered = true, dma_writer_req_registered = true, pixel_repeater_resp_registered = true,
    dma_reader_beat_registered = true, spad_write_head_registered = false, spad_write_registered = true,
    mvin_boundary_registered = true, queue_free_capture = true, dma_half_rate = true,
    macro_boundary_registered = true, hr_bank_local = true, hr_mvout_req_registered = true, hr_mvin_bank_local = true,
    bank_resp_data_local = true)) ++
  new freechips.rocketchip.rocket.WithNHugeCores(1) ++
  new chipyard.config.AbstractConfig)

// Patch 0015 on top of everything: the DMA engines' ready from idle only. Must print the same words
// as the stock model (the DMA writer and reader carry every word of both check programs).
class SystoleAccCheckWriterConfig extends Config(
  new gemmini.DefaultGemminiConfig(SystoleGemmini.fp8(16).copy(acc_latency = 5, acc_adder_input_registered = true,
    acc_scale_args = Some(SystoleGemmini.fp8(16).acc_scale_args.get.copy(latency = 5)), dma_registered_ready = true)) ++
  new freechips.rocketchip.rocket.WithNHugeCores(1) ++
  new chipyard.config.AbstractConfig)

// Stock adder, accumulator latency 4 only (built with the Gemmini edits stashed): separates the
// effect of the deeper accumulator from the effect of the pipelined adder.
class SystoleAccCheckLat4Config extends Config(
  new gemmini.DefaultGemminiConfig(SystoleGemmini.fp8(16).copy(acc_latency = 4)) ++
  new freechips.rocketchip.rocket.WithNHugeCores(1) ++
  new chipyard.config.AbstractConfig)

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
    sp_capacity = CapacityInKilobytes(1024), acc_capacity = CapacityInKilobytes(128),
    // Systole (patch 0011): three-stage pipelined accumulate adder, see SystoleGemmini.fp8
    // Systole (patch 0014): the accumulate adder's operands are registered after the SRAM read,
    // so the read-modify-write latency is 5 (patch 0011 made it 4 for the pipelined add).
    // 2026-10-07: 6. The routed macro's wall at 994.9 MHz typical was the adder's rounding stage
    // straight into the far SRAM banks' write data (-105 ps); the sixth stage is a plain register
    // after the rounding (patch 0011's addPipelined), so the write data leaves a register.
    // 2026-10-23 (patch 0025): 7. The accumulate's SRAM read is issued one cycle after the write is accepted
    // (from a register, not the macro's write-valid pin), so the read-modify-write pipeline is one deeper.
    acc_latency = 7,
    acc_adder_input_registered = true,
    staged_float_scale = true,
    // the read-out scaler at latency 5: the scale factor's resize gets a stage of its own (2026-10-05)
    acc_scale_args = Some(GemminiFPConfigs.FP16DefaultConfig.acc_scale_args.get.copy(latency = 5)),
    // Systole (patch 0013): the accumulator's read-response queue is a registered two-entry queue
    // (the stock one-entry flow-through queue puts the SRAM output through a 2048-wide select).
    acc_read_resp_registered = true,
    // Systole (patch 0015): DMA engines ready from idle only (the shell's writer wall)
    dma_registered_ready = true,
    // Systole (patches 0016, 0017): the accumulator's read request and the DMA writer's request each
    // cross their boundary through a two-entry queue (registered ready; the shell's handshake loops)
    acc_read_req_registered = true,
    dma_writer_req_registered = true,
    // Systole (patch 0018): each pixel repeater's response through a two-entry queue (the shell's
    // move-in wall: the repeater's multiply, shift and floorSub took a full cycle at the slow corner)
    pixel_repeater_resp_registered = true,
    // Systole (patches 0019, 0020): the DMA reader's beat registered with its transaction entry; the
    // pixel repeater queues' head in a plain register (the shell's reader loop and SRAM write walls)
    dma_reader_beat_registered = true,
    // Systole (patch 0020, off since probe wp4): the head-register queue moved the select onto the queue's
    // input, where the dequeue (fed by the accumulator's write ready from the macro's far edge) drove 2352
    // register selects; patch 0021's write register fixes the scratchpad writes instead
    spad_write_head_registered = false,
    // Systole (patch 0021): each scratchpad bank's arbitrated write registered before the SRAM
    spad_write_registered = true,
    // Systole (patch 0022): the move-in path crosses the accumulator macro through register queues
    mvin_boundary_registered = true,
    // Systole (patch 0023): wide queues capture into their free slot whenever they have room
    queue_free_capture = true,
    // Systole (patch 0024): the DMA engines and the move-in/move-out queues at half rate, same clock
    dma_half_rate = true,
    // Systole (patch 0025): the accumulator macro's handshakes registered at its boundary
    macro_boundary_registered = true,
    // Systole (patch 0026): the banks' write and read decisions take the half-rate inputs from registers or
    // bank-local phase copies
    hr_bank_local = true,
    // Systole (patch 0027): the move-out request registered between the write dispatch queue and the banks
    hr_mvout_req_registered = true,
    // Systole (patch 0028): each bank's "a move-in queue head writes this bank" from its own register
    hr_mvin_bank_local = true)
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

// 2026-11-15 (full-chip assembly): the flagship with the array as 128x128 tiles of ONE Processing Element each.
// The hardened Mesh (flow/soc/gemmini/systolic/mesh_int128_v2, MeshInt128) registers every Processing Element's
// outputs, which is Gemmini's Mesh with tileRows = tileColumns = 1, so MeshWithDelays and the execute controller
// must be generated for that shape. Every other parameter is the flagship's (SystoleFP8SaturnHierConfig).
class SystoleFP8SaturnMesh1Config extends Config(
  new saturn.rocket.WithRocketVectorUnit(256, 128, SystoleVector.params) ++
  new gemmini.DefaultGemminiConfig(SystoleGemminiHier.fp8(128, 1)) ++
  new freechips.rocketchip.rocket.WithNHugeCores(1) ++
  new chipyard.config.AbstractConfig)

// 2026-11-15 (full-chip assembly, Sam approved the integer Mesh wrapper): the FP8 flagship with the array's
// pipeline shaped like the hardened integer Mesh (MeshInt128): one register per Processing Element hop
// (tile_latency = 0) and one output register (mesh_output_delay = 1). FP16DefaultConfig sets tile_latency = 2 and
// mesh_output_delay = 0, which made the execute controller expect three registers per hop and 15 matmuls in flight.
// Only the array's controller (MeshWithDelays, ExecuteController) depends on these two parameters.
class SystoleFP8SaturnMesh1L0Config extends Config(
  new saturn.rocket.WithRocketVectorUnit(256, 128, SystoleVector.params) ++
  new gemmini.DefaultGemminiConfig(SystoleGemminiHier.fp8(128, 1).copy(tile_latency = 0, mesh_output_delay = 1)) ++
  new freechips.rocketchip.rocket.WithNHugeCores(1) ++
  new chipyard.config.AbstractConfig)

// 2026-11-15: golden reference for the hardened integer Mesh: Gemmini's own int8 Mesh at 128x128 with 1x1 tiles
// (the configuration family PE_256 came from). Only its Mesh module is used, to co-simulate against MeshInt128.
class SystoleInt8Mesh128Config extends Config(
  new gemmini.DefaultGemminiConfig(SystoleGemminiInt.int8(128)) ++
  new freechips.rocketchip.rocket.WithNHugeCores(1) ++
  new chipyard.config.AbstractConfig)

// 2026-11-15 night (Sam: option A two clocks, read-modify-write for the masked top memories): the full chip
// configuration. Identical to SystoleFP8SaturnMesh1L0Config except patch 0030: the L2 (level 2 cache) directory and the
// on-chip scratchpad RAM (random-access memory) write their memories only in whole words (read-modify-write), so the
// memory macros need no write mask. The two clock domains are a Verilog-level transform applied by
// tools/build_fullchip_rtl.sh (tools/fullchip_two_clock.py); see rtl/fullchip/SystoleFP8SaturnMesh1L0TwoClockConfig/DESIGN.md.
class WithSystoleDirectoryRMW extends Config((site, here, up) => {
  case freechips.rocketchip.subsystem.InclusiveCacheKey => up(freechips.rocketchip.subsystem.InclusiveCacheKey, site).copy(dirRMW = true)
})

class SystoleFP8SaturnMesh1L0TwoClockConfig extends Config(
  new WithSystoleDirectoryRMW ++
  new testchipip.soc.WithScratchpadFullWordWrites ++
  new SystoleFP8SaturnMesh1L0Config)

// 2026-11-16 (patch 0032): the two-clock chip with the Scratchpad's read ports registered in the Controller
// (spad_read_boundary_registered), outside the frozen Scratchpad macro; see rtl/patches/0032-spad-read-boundary-registered.
class SystoleFP8SaturnMesh1L0TwoClockSpadRdConfig extends Config(
  new WithSystoleDirectoryRMW ++
  new testchipip.soc.WithScratchpadFullWordWrites ++
  new saturn.rocket.WithRocketVectorUnit(256, 128, SystoleVector.params) ++
  new gemmini.DefaultGemminiConfig(SystoleGemminiHier.fp8(128, 1).copy(tile_latency = 0, mesh_output_delay = 1,
    spad_read_boundary_registered = true)) ++
  new freechips.rocketchip.rocket.WithNHugeCores(1) ++
  new chipyard.config.AbstractConfig)
