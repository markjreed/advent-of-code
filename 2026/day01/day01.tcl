#!/usr/bin/env tclsh
package require struct::list

proc main {filename} {
    set fp [open $filename r]
    set counts [dict create]
    while {[gets $fp id] >= 0} {
        dict incr counts $id
    }
    set counts [dict values [dict map {id count} $counts {list $id $count}]]
    set top3 [lmap item [lrange [lsort -index 1 -decreasing $counts] 0 2] {lassign $item id count; expr {$id}}]
    set bottom3 [lmap item [lrange [lsort -index 1 $counts] 0 2] {lassign $item id count; expr {$id}}]
    puts [::struct::list fold $top3 1  [list ::apply {{item acc} {expr {$acc * $item}}}]]
    puts [::struct::list fold $bottom3 1 [list ::apply {{item acc} {expr {$acc * $item}}}]] 
}

if {[llength $argv] != 1} {
    puts stderr "Usage: $argv0 filename"
    exit 1
}
main [lindex $argv 0]
