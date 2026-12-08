filename ← ↑(⎕ARG ⍳ ⊂'--') ↓ ⎕ARG

step←{⍵,⌽⍺↑(⍺-1)↓⍵}

⍝ DFN version for Dyalog
⍝grow ← {
⍝    min ← ⍺
⍝    {
⍝        ⍺ ← 1
⍝        min ≤ ≢⍵: ⍵
⍝        (⍺+1) ∇ ⍺ step ⍵
⍝    } ⍵
⍝}

⍝ tradfn for GNU
∇r←min grow s;i
 i←1
loop: →(min≤⍴s)/done
 s←i step s
 i←i+1
 →loop
done: r←s
∇

trim ← {(-+/∧\⌽⍵=' ')↓⍵}

input ← ⊃(⎕FIO[49] filename)
seed ← trim 6↓input[1;]
start ← ⍎16↓input[2;]
length ← ⍎17↓input[3;]
⎕←length↑(start - 1)↓(length + start) grow seed
)OFF
