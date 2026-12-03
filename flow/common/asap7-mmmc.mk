# ============================================================================
# flow/common/asap7-mmmc.mk
# Multi-corner (MMMC = Multi-Mode Multi-Corner) sign-off setup for ASAP7.
#
# ORFS's read_liberty.tcl, when CORNERS is set, runs `define_corners` and reads
# a <NAME>_LIB_FILES list for each NAME. OpenROAD then reports worst slack across
# ALL corners, so setup is dominated by the SLOW corner and hold by the FAST
# corner automatically. That is exactly multi-corner sign-off.
#
# ASAP7 is NOT pre-wired for multi-corner (only the IHP platform is). It names its
# per-corner library lists BC_/WC_/TC_<model>_LIB_FILES. We bridge those to the
# corner names the reader expects:
#
#   ss = Slow-Slow  = ASAP7 WC (Worst Case)   -> the corner that signs off SETUP (Fmax)
#   ff = Fast-Fast  = ASAP7 BC (Best Case)    -> the corner that signs off HOLD
#   tt = Typical    = ASAP7 TC (Typical Case) -> the corner we quote POWER at
#
# Include this from a block's config.mk (PLATFORM must be asap7). Values use make's
# recursive assignment so the ASAP7 lists (defined later, when the platform config
# is included) are resolved at use time.
# ============================================================================

export CORNERS       = ss ff tt
export SS_LIB_FILES  = $(WC_$(LIB_MODEL)_LIB_FILES)
export FF_LIB_FILES  = $(BC_$(LIB_MODEL)_LIB_FILES)
export TT_LIB_FILES  = $(TC_$(LIB_MODEL)_LIB_FILES)
