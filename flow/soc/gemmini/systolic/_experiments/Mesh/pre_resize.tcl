# Baseline slew relax: the 589um tiles force ~600um inter-tile wires whose slew exceeds the
# Liberty limit, triggering 636k slew-repair buffers that OOM legalization at 51GB. We do not
# chase timing for the baseline, so loosen the transition limit -> far fewer repeater buffers.
set_max_transition 1.0 [current_design]
puts "PRE_RESIZE: relaxed max_transition to 1.0ns for baseline (slew violations before this:)"
report_check_types -max_slew -violators -digits 3 | tail -2
