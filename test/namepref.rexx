say '----------------------------------------'
say 'File namepref.rexx'
/* The prefix counts for the 44 characters of a data set name: with  */
/* it, an unquoted name got past the check, and RENAME() appended    */
/* the member behind the end of its 55-byte buffer (#746).           */
/* MVSTEST TSO                                                       */
/* MVSTEST SYSTSIN-BEFORE PROFILE PREFIX(BREXX)                      */
err = 0
call check 'SYSPREF', sysvar('SYSPREF'), 'BREXX'
/* "BREXX." and these: 44 characters, 45 and 54                      */
dsn38 = 'N1234567.B1234567.C1234567.D1234567.P1'
dsn39 = dsn38'X'
dsn48 = 'N1234567.B1234567.C1234567.D1234567.E1234567.F67'
a = 'dsorg=po,recfm=fb,lrecl=80,blksize=3120,pri=1,sec=0,dirblks=2'
call remove dsn38
call check 'CREATE 44', create(dsn38, a), 0
call check 'ALLOCATE 44', allocate('NAMEDD', dsn38'(MEMBER01)'), 0
queue 'one record'
'EXECIO 1 DISKW NAMEDD (FINIS'
call free 'NAMEDD'
call check 'RENAME 44',,
     rename(dsn38'(MEMBER01)', dsn38'(MEMBER02)'), 0
call check 'the new member', exists(dsn38'(MEMBER02)'), 1
call check 'REMOVE', remove(dsn38), 0

call check 'ALLOCATE 45', allocate('NAMEDD', dsn39), -1
call check 'RENAME 45', rename(dsn39, 'A.B'), -2
call check 'ALLOCATE 54', allocate('NAMEDD', dsn48'(MEMBER01)'), -1
call check 'RENAME 54, old name',,
     rename(dsn48'(MEMBER01)', dsn48'(MEMBER02)'), -2
say 'Done namepref.rexx'
exit err

check:
parse arg what, got, want
if got == want then say left('NAMEPREF',8) '-' left(what,22) '.. PASS'
else do
   say left('NAMEPREF',8) '-' left(what,22) '.. *FAIL* got' got 'want' want
   err = err + 1
end
return
