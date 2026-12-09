#!/usr/bin/env apl --script  -f
filename ← ↑(⎕ARG ⍳ ⊂'--') ↓ ⎕ARG

⍝ fn to trim trailing whitespace from a string
trim ← {(-+/∧\⌽⍵=' ')↓⍵}

⍝ read and parse input
input ← ⊃(⎕FIO[49] filename)
seed ← trim 6↓input[1;]
start ← ⍎16↓input[2;]
length ← ⍎17↓input[3;]

⍝ find nth triangular number
tri ← { 2 ÷⍨ ⍵ × ⍵ + 1 }

⍝ find the lowest N for which the Nth triangular number >= some minimum value 
⍝ - found by solving N(N+1)/2 >= M via quadratic formula:
⍝           N >= ceiling( (sqrt(8M + 1) - 1)/2 )
inv_tri ←{ ⌈2 ÷⍨ 1 -⍨ 0.5 *⍨ 1 + 8 × ⍵ }

⍝ given a seed and a position, find the character at that position once
⍝ the seed is grown that large 
∇ c ← seed char_at pos
    len ← ≢seed

    ⍝ while the position is not inside the seed
    loop: →(pos ≤ len)/done

        ⍝ find the growth step that makes the string long enough
        n ← inv_tri pos - len

        ⍝ and what the actual added length is at that point
        t ← tri n

        ⍝ replace the target position with the earlier one
        ⍝ from which it was copied in that growth step
        pos ← n + t + len - pos
        → loop
    done:

    ⍝ we've shrunk the position into the seed, so just return that char
    c ← seed[pos]
∇

⍝ part 1: as-is
⎕ ← { seed char_at ⍵ }¨ (start - 1) + ⍳ length

⍝ part 2: fly way out 
⎕ ← { seed char_at ⍵ }¨ (100000000000000 + start - 1) + ⍳ length

)OFF
