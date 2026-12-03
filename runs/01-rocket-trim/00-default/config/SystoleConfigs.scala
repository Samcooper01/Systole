package chipyard

import org.chipsalliance.cde.config.{Config}

// ------------------------------------------------------------
// Systole - open-source LLM inference accelerator
// ------------------------------------------------------------
// SystoleConfig (baseline): default Rocket control core + default Gemmini
// systolic array. This is the full-characterization baseline that the Rocket
// trim campaign (runs/01-rocket-trim) is measured against. It matches the
// upstream GemminiRocketConfig composition, renamed under the project.
class SystoleConfig extends Config(
  new gemmini.DefaultGemminiConfig ++                            // Gemmini systolic array (the matmul engine)
  new freechips.rocketchip.subsystem.WithNBigCores(1) ++        // fat control core (trimmed later)
  new chipyard.config.WithSystemBusWidth(128) ++
  new chipyard.config.AbstractConfig)
