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
    puts [::struct::list fold $top3 1 mul]
    puts [::struct::list fold $bottom3 1 mul]
}

proc mul {a b} {
    expr $a * $b
}

main [lindex $argv 0]
