say '----------------------------------------'
say 'File vlistmem.rexx'
/* VLIST() without any variable kept its work areas, about 700 bytes,  */
/* on every call: 20000 calls then need more storage than the step     */
/* has, and the exec ends before it reaches the check.                 */
err = 0
do 20000
   call nothing
end
call check '20000 x, no vars', nothing(), ''
say 'Done vlistmem.rexx'
exit err

/* no variable exists here, so that VLIST() has nothing to list */
nothing: procedure
return vlist('')

check:
parse arg what, got, want
if got == want then say left('VLISTMEM',8) '-' left(what,18) '.. PASS'
else do
   say left('VLISTMEM',8) '-' left(what,18) '.. *FAIL* got' got 'want' want
   err = err + 1
end
return
