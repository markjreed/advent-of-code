#!/usr/bin/env apl --script  -f
filename ← ↑(⎕ARG ⍳ ⊂'--') ↓ ⎕ARG

trim ← {(-+/∧\⌽⍵=' ')↓⍵}
input ← ⊃(⎕FIO[49] filename)
seed ← trim 6↓input[1;]
start ← ⍎16↓input[2;]
length ← ⍎17↓input[3;]

⍝ nth triangular number
tri ← { 2 ÷⍨ ⍵ × ⍵ + 1 }

⍝ find the lowest N for which the Nth triangular number >= ⍵
inv_tri ←{ ⌈2 ÷⍨ 1-⍨ 0.5 *⍨ 1 + 8×⍵ }

⍝ given a seed and a position, find the character at that position once
⍝ the seed is grown that large 
∇ c ← seed char_at pos
    len ← ≢seed
    loop: →(pos ≤ len)/done
        n ← inv_tri pos - len
        t ← tri n
        pos ← n + t + len - pos
        → loop
    done:
    c ← seed[pos]
∇

⍝ part 1: as-is
⎕ ← { seed char_at ⍵ }¨ (start - 1) + ⍳ length

⍝ part 2: fly way out 
⎕ ← { seed char_at ⍵ }¨ (100000000000000 + start - 1) + ⍳ length

)OFF
