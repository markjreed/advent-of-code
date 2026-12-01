#!/usr/bin/env tclsh
package require struct::list

proc main {filename} {
    set fp [open $filename r]
    set counts [dict create]
    while {[gets $fp id] >= 0} {
        dict incr counts $id
    }
    set counts [lmap {id count} $counts {list $id $count}]
    set top3 [lmap pair [lrange [lsort -index 1 -decreasing $counts] 0 2] {lindex $pair 0}]
    set bottom3 [lmap pair [lrange [lsort -index 1 $counts] 0 2] {lindex $pair 0}]
    puts [::struct::list fold $top3 1  [list ::apply {{id product} {expr {$product * $id}}}]]
    puts [::struct::list fold $bottom3 1 [list ::apply {{id product} {expr {$product * $id}}}]] 
}

if {[llength $argv] != 1} {
    puts stderr "Usage: $argv0 filename"
    exit 1
}
main [lindex $argv 0]
