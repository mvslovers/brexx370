say '----------------------------------------'
say 'File execiolk.rexx'
/* EXECIO error paths (#740): DISKW with an empty queue, and STEM     */
/* without a name, returned RC 8 with the data set still open. The     */
/* storage DISKR kept is not checked here: MEMORY() takes the whole    */
/* free area and can end a step of the suite job with S80A.            */
err = 0
VER = UPPER(VERSION())
if index(VER,'(') > 0 then do
  VER = DELSTR(VER,INDEX(VER,'('),1)
  VER = DELSTR(VER,INDEX(VER,')'),1)
end
a = 'recfm=vb,lrecl=255,blksize=3120,pri=1,sec=1'
w.0 = 3; w.1 = 'one'; w.2 = 'two'; w.3 = 'three'
ds1 = "'BREXX."||VER||".EXIOLK1'"
ds2 = "'BREXX."||VER||".EXIOLK2'"
ds3 = "'BREXX."||VER||".EXIOLK3'"
call make ds1
call make ds2
call make ds3
do queued(); parse pull .; end

/* DISKW opens the data set, which empties it, then finds the queue    */
/* empty: it has to close it again                                     */
"EXECIO * DISKW" ds1
call check 'DISKW empty rc',    rc, 8
"EXECIO * DISKR" ds1 "(STEM r."
call check 'DISKW empty count', rc r.0, '0 0'
call check 'DISKW closed',      remove(ds1), 0
/* DISKA appends nothing and keeps what is there */
"EXECIO * DISKA" ds2
call check 'DISKA empty rc',    rc, 8
"EXECIO * DISKR" ds2 "(STEM r."
call check 'DISKA empty count', rc r.0, '0 3'
call check 'DISKA closed',      remove(ds2), 0
/* the same way out after the open: STEM without a name */
"EXECIO * DISKW" ds3 "(STEM"
call check 'STEM no name rc',   rc, 8
call check 'STEM closed',       remove(ds3), 0

say 'Done execiolk.rexx'
exit err

make:
parse arg ds
call remove ds
call check 'CREATE',            create(ds, a), 0
"EXECIO * DISKW" ds "(STEM w."
return

check:
parse arg what, got, want
if got == want then say left('EXECIOLK',8) '-' left(what,20) '.. PASS'
else do
   say left('EXECIOLK',8) '-' left(what,20) '.. *FAIL* got' got 'want' want
   err = err + 1
end
return
