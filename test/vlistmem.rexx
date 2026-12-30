say '----------------------------------------'
say 'File vlistmem.rexx'
/* MEMORY() takes all free storage to measure it, so this check runs in */
/* a step of its own: after the checks of vlist.rexx it ran out of     */
/* storage on TK5 (S80A).                                             */
err = 0
call novars
say 'Done vlistmem.rexx'
exit err

/* VLIST() without any variable kept its work areas on every call */
novars: procedure expose err
do 200
   call nothing
end
before = memory('N')
do 2000
   call nothing
end
lost = before - memory('N')
call check 'no variables',   nothing(), ''
call check 'storage, 2000 x', lost < 200000, 1
return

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
