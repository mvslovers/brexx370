say '----------------------------------------'
say 'File vardump.rexx'
/* VARDUMP() followed the threads of the variable tree as if they were  */
/* children and abended as soon as a few variables existed (#741).      */
err = 0
call plain
call many
call stems
say 'Done vardump.rexx'
exit err

plain: procedure expose err
one = 1
two = 2
three = 3
d = vardump()
call check 'three, ONE',   occurs(d, 'ONE="1"'),   1
call check 'three, TWO',   occurs(d, 'TWO="2"'),   1
call check 'three, THREE', occurs(d, 'THREE="3"'), 1
return

/* enough variables for the tree to be balanced, and one dropped */
many: procedure expose err
do i = 1 to 100
   call value 'v' || i, i
end
drop v50
d = vardump()
bad = 0
do i = 1 to 100
   if occurs(d, 'V' || i || '="' || i || '"') <> (i <> 50) then bad = bad + 1
end
call check 'many, each once', bad, 0
return

stems: procedure expose err
x = 'y'
do i = 1 to 20
   a.i = i
end
d = vardump('a.')
bad = 0
do i = 1 to 20
   if occurs(d, 'A.' || i || '="' || i || '"') <> 1 then bad = bad + 1
end
call check "'a.', each once", bad, 0
d = vardump()
call check 'all, X',    occurs(d, 'X="y"'),      1
call check 'all, A.7',  occurs(d, 'A.7="7"'),    1
h.1 = 'A'
d = vardump('h.', 'H')
call check 'hex, H.1',  occurs(d, 'H.1="C1"x'),  1
d = vardump(, 'D')
call check 'depth, X',  pos(' X="y"', d) > 0,   1
return

/* the number of lines of the dump that are exactly want */
occurs: procedure
parse arg dump, want
nl = '15'x
rest = translate(dump, nl, '0a'x)
n = 0
do while rest <> ''
   parse var rest line (nl) rest
   if line == want then n = n + 1
end
return n

check:
parse arg what, got, want
if got == want then say left('VARDUMP',8) '-' left(what,18) '.. PASS'
else do
   say left('VARDUMP',8) '-' left(what,18) '.. *FAIL* got' got 'want' want
   err = err + 1
end
return
