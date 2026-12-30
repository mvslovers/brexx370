say '----------------------------------------'
say 'File varnames.rexx'
/* An empty name and a name with several hundred periods abended with   */
/* S0C4 (#742). The periods are passed to VALUE() or written in the     */
/* exec itself, which take different routes to the variable.            */
err = 0
call check "VALUE('')",      value(''),  ''
call check "SYMBOL('')",     symbol(''), 'BAD'
call check "ADDR('')",       addr(''),   -1

dots = copies('.', 600)
name = 'a' || dots || 'b'
call check 'VALUE, unset',   value(name),  'A' || dots || 'B'
call check 'SYMBOL, unset',  symbol(name), 'LIT'
call value name, 'x'
call check 'VALUE, set',     value(name),  'x'
call check 'SYMBOL, set',    symbol(name), 'VAR'

/* A name written in the exec holds at most 250 characters. A long    */
/* value in front of the periods still outgrows the buffer.          */
v = copies('x', 500)
dots = copies('.', 200)
interpret 'got = a.v' || dots
call check 'compound, unset',  got, 'A.' || v || dots
interpret 'a.v' || dots '= 5'
interpret 'got = a.v' || dots
call check 'compound, set',    got, 5
call check 'VALUE, long value', value('a.v' || dots), 5
say 'Done varnames.rexx'
exit err

check:
parse arg what, got, want
if got == want then say left('VARNAMES',8) '-' left(what,18) '.. PASS'
else do
   say left('VARNAMES',8) '-' left(what,18) '.. *FAIL* got' got 'want' want
   err = err + 1
end
return
