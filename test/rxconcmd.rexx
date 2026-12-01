/* REXX - RXCONSOL() in a TSO step (IKJEFT01)                          */
/* MVSTEST RXLIB RXCONSOL                                              */
/* MVSTEST TSO                                                         */
/* RXCONSOL finds its own command in the master trace table by the job */
/* id. Under IKJEFT01 SYSTSO is 1 although the job is a batch job, so  */
/* the id must come from MVSVAR('JOBNUMBER'), not from SYSTSO (#676).  */
/* The trace table keeps running between the two calls, so the line    */
/* counts of the array and the stem path may differ by a few lines.    */
say '----------------------------------------'
say 'File rxconcmd.rexx'
err = 0
call check 'SYSTSO',           sysvar('SYSTSO'), 1
call check 'JOB id',           left(mvsvar('JOBNUMBER'), 3), 'JOB'
r1 = rxconsol('D A,L', 1000)
n1 = console.0
call check 'fast rc',          r1, 0
call check 'fast lines',       n1 >= 2, 1
call check 'fast echo',        pos('D A,L', console.1) > 0, 1
r2 = rxconsol('D A,L', 1000, 'STEM')
n2 = console.0
call check 'stem rc',          r2, 0
call check 'stem lines',       n2 >= 2, 1
call check 'stem echo',        pos('D A,L', console.1) > 0, 1
say left('RXCONSOL',8) '-' left('fast/stem',16) '..' n1 n2
call check 'fast vs stem',     abs(n1 - n2) <= 5, 1
/* The second reply line of $D Q ends in text, not in a trace table    */
/* number: the array path used to keep the echo and that one line only. */
r1 = rxconsol('$D Q', 1500)
n1 = console.0
r2 = rxconsol('$D Q', 1500, 'STEM')
n2 = console.0
call check '$D Q fast rc',     r1, 0
call check '$D Q stem rc',     r2, 0
call check '$D Q lines',       n1 >= 3, 1
call check '$D Q fast = stem', n1, n2
say 'Done rxconcmd.rexx'
exit err

check:
parse arg what, got, want
if got == want then say left('RXCONSOL',8) '-' left(what,16) '.. PASS'
else do
   say left('RXCONSOL',8) '-' left(what,16) '.. *FAIL* got' got 'want' want
   err = err + 1
end
return
