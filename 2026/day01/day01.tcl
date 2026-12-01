#!/usr/bin/env tclsh
package require struct::list

proc main {filename} {

    # make a histogram of the number of times each id appears
    set counts [dict create]

    set fp [open $filename r]
    while {[gets $fp id] >= 0} {
        dict incr counts $id
    }

    # the dict was useful while updating, but now we just want a list of pairs
    set counts [lmap {id count} $counts {list $id $count}]

    # part 1: get the top 3
    set top3 [lmap pair [lrange [lsort -index 1 -decreasing $counts] 0 2] {lindex $pair 0}]
    puts [::struct::list fold $top3 1  [list ::apply {{id product} {expr {$product * $id}}}]]

    # part 2: and the bottom 3
    set bottom3 [lmap pair [lrange [lsort -index 1 $counts] 0 2] {lindex $pair 0}]
    puts [::struct::list fold $bottom3 1 [list ::apply {{id product} {expr {$product * $id}}}]] 
}

if {[llength $argv] != 1} {
    puts stderr "Usage: $argv0 filename"
    exit 1
}
main [lindex $argv 0]
