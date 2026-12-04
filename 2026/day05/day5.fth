#! /usr/bin/env gforth 
: warn ( c-addr u -- ) 
    stderr write-file throw ;

: die ( c-addr u -- )
    warn #lf stderr emit-file throw 1 (bye) ;

: usage ( -- )
    s" Usage: " warn sourcefilename warn s"  filename" die ;

: check-args ( -- )
    next-arg dup 0= if usage then ;

: scan-lines {: addr len -- line-count :}  
    addr {: line-addr :} 
    0 {: line-length :}
    0 {: line-count :}
    addr len bounds ?do 
        i c@ #lf = if 
            1 +to line-count
            line-addr , 
            line-length , 
            addr 1+ to line-addr
            0 to line-length
        else 
            1 +to line-length
        then
    loop
    line-addr , line-length , line-count ;

check-args
slurp-file 
create lines
scan-lines

\ in case it's a matrix problem
: read-cell {: y x -- c :}
    lines y 2 * cells + @ x + c@ ;
