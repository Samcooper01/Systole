# 2026-10-30: ORFS util.tcl's physical-only master helpers (lines 230-297), copied because sourcing util.tcl outside the flow needs the flow's environment (REPORTS_DIR)
proc is_physical_only_master { master } {
  set physical_only_type_patterns [list \
    "COVER" \
    "COVER_BUMP" \
    "RING" \
    "PAD_SPACER" \
    "CORE_FEEDTHROUGH" \
    "CORE_SPACER" \
    "CORE_ANTENNACELL" \
    "CORE_WELLTAP" \
    "ENDCAP*"]
  set master_type [$master getType]
  foreach pattern $physical_only_type_patterns {
    if { [string match $pattern $master_type] } {
      return 1
    }
  }
  return 0
}

# Returns 1 if the master has no signal pins (only power/ground or none).
proc has_signal_pins { master } {
  foreach mterm [$master getMTerms] {
    set sig_type [$mterm getSigType]
    if { $sig_type != "POWER" && $sig_type != "GROUND" } {
      return 1
    }
  }
  return 0
}

# Returns 1 if the master has a corresponding liberty cell.
proc has_liberty_cell { master } {
  set master_name [$master getName]
  set lib_cells [get_lib_cells -quiet */$master_name]
  if { $lib_cells == {} } {
    return 0
  }
  return 1
}

# Finds all physical-only masters in the current database and
# returns their names.
proc find_physical_only_masters { } {
  set db [::ord::get_db]
  set libs [$db getLibs]
  set physical_only_masters [list]
  foreach lib $libs {
    foreach master [$lib getMasters] {
      set master_name [$master getName]
      if { [is_physical_only_master $master] } {
        lappend physical_only_masters $master_name
        continue
      }

      # Consider cells with no signal pins and no liberty cell as physical-only
      if { [has_liberty_cell $master] == 0 } {
        if { [has_signal_pins $master] == 0 } {
          lappend physical_only_masters $master_name
        } else {
          puts "Warning: master $master_name has signal pins but no liberty cell"
        }
      }
    }
  }
  return $physical_only_masters
}

