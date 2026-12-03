foreach c [lsort [info commands]] { if {[string match -nocase *rudy* $c] || [string match -nocase *congestion* $c] || [string match -nocase *heatmap* $c]} { puts "CMD $c" } }
foreach c [lsort [info commands ::grt::*]] { if {[string match -nocase *cong* $c] || [string match -nocase *rudy* $c]} { puts "GRT $c" } }
foreach c [lsort [info commands ::gpl::*]] { if {[string match -nocase *rudy* $c]} { puts "GPL $c" } }
puts "has getTermBBox: [llength [info commands ::odb::dbNet_getTermBBox]]"
exit
