say '----------------------------------------'
say 'File vlist.rexx'
/* VLIST.0 counted plain variables only: the elements of a stem, which */
/* BinVarDumpV() lists, were left out (#386). The docs' example shows  */
/* VLIST.0 = 2 for ADDRESS.MIG with two elements.                      */
err = 0
address.pej.city = 'Munich'
address.mig.city = 'Berlin'
address.pej.pub  = 'Hofbrauhaus'
address.mig.pub  = 'Steakhaus'
address = 'set'
l = vlist('ADDRESS.MIG')
call check 'ADDRESS.MIG count', vlist.0, 2
call check 'ADDRESS.MIG lines', words(translate(l, ' ', '0a15'x)), 2
l = vlist('ADDRESS.*.CITY')
call check '*.CITY count',      vlist.0, 2
l = vlist('ADDRESS')
call check 'ADDRESS count',     vlist.0, 5
/* A stem name of 31 characters: VLIST appended the "*" behind the   */
/* end of its copy of the argument and abended S30A (#746).         */
do len = 29 to 34
  name = left('LONGSTEM', len - 1, 'X')'.'
  call value name'1', 'one'
  l = vlist(name)
  call check len 'character stem', vlist.0, 1
end
call pattern
call longname
call longtail
call stemlong
call target
call novars
say 'Done vlist.rexx'
exit err

/* A pattern also matched the rest of a longer name met before (#744) */
pattern: procedure expose err
aaaaxyz = 1
b = 2
l = vlist('XYZ')
call check 'XYZ count', vlist.0, 1
call check 'XYZ list',  strip(translate(l, ' ', '0a15'x)), 'AAAAXYZ="1"'
return

/* a name longer than the buffer it is filtered in */
longname: procedure expose err
call value copies('q', 200), 1
l = vlist('QQQ')
call check 'long name', vlist.0, 1
return

longtail: procedure expose err
t = copies('T', 900)
s.t.city = 1
l = vlist('S.*.CITY')
call check 'long tail', vlist.0, 1
return

/* STEMHI with a long stem name */
stemlong: procedure expose err
name = copies('s', 45)
interpret name || '.1 = 1'
interpret name || '.7 = 7'
call check 'STEMHI long name', stemhi(name || '.'), 7
t = copies('T', 300)
m.t.3 = 1
m.t.9 = 1
arg = 'm.' || t || '.'
call check 'STEMHI long tail', stemhi(arg), 9
call check 'STEMHI argument',  arg, 'm.' || t || '.'
return

/* the variable that takes the result is one of those listed */
target: procedure expose err
one = 'a'
l = 'old'
l = vlist('')
call check 'target, ONE', pos('ONE="a"', l) > 0, 1
call check 'target, itself', pos('L="old"', l) > 0, 1
return

/* VLIST() without any variable kept its work areas, about 700 bytes, */
/* on every call: 20000 calls then need more storage than the step    */
/* has, and the exec ends before it reaches the check. Keep it last.  */
novars: procedure expose err
do 20000
   call nothing
end
call check '20000 x, no vars', nothing(), ''
return

/* no variable exists here, so that VLIST() has nothing to list */
nothing: procedure
return vlist('')

check:
parse arg what, got, want
if got == want then say left('VLIST',8) '-' left(what,18) '.. PASS'
else do
   say left('VLIST',8) '-' left(what,18) '.. *FAIL* got' got 'want' want
   err = err + 1
end
return
