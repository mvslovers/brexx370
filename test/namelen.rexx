say '----------------------------------------'
say 'File namelen.rexx'
/* RENAME() and ALLOCATE() split "dsn(member)" without a bound and    */
/* abended on long names (#746). A data set name of more than 44     */
/* characters or a member of more than 8 is rejected now: RENAME()   */
/* returns -2, ALLOCATE() -1. The longest valid names first, on      */
/* real data sets: the longer ones may abend the step on a build     */
/* without the check.                                                */
err = 0
po  = "'BREXX.N1234567.B1234567.C1234567.D1234567.E1'"
po2 = "'BREXX.N1234567.B1234567.C1234567.D1234567.E2'"
a = 'dsorg=po,recfm=fb,lrecl=80,blksize=3120,pri=1,sec=0,dirblks=2'
call remove po
call remove po2
call check 'CREATE 44', create(po, a), 0
call check 'ALLOCATE 44 and 8',,
     allocate('NAMEDD', strip(po,'T',"'")"(MEMBER01)'"), 0
queue 'one record'
'EXECIO 1 DISKW NAMEDD (FINIS'
call free 'NAMEDD'
call check 'RENAME member 44 and 8',,
     rename(strip(po,'T',"'")"(MEMBER01)'",,
            strip(po,'T',"'")"(MEMBER02)'"), 0
call check 'the new member', exists(strip(po,'T',"'")"(MEMBER02)'"), 1
call check 'RENAME data set 44', rename(po, po2), 0
call check 'the new data set', exists(po2), 1
call check 'REMOVE', remove(po2), 0

dsn45 = 'A1234567.B1234567.C1234567.D1234567.E123456.F'
call check 'RENAME 45, old name', rename("'"dsn45"'", "'A.B'"), -2
call check 'RENAME 45, new name', rename("'A.B'", "'"dsn45"'"), -2
call check 'RENAME member 9, old',,
     rename("'A.B(MEMBER012)'", "'A.B(C)'"), -2
call check 'RENAME member 9, new',,
     rename("'A.B(C)'", "'A.B(MEMBER012)'"), -2
call check 'ALLOCATE 45', allocate('NAMEDD', "'"dsn45"'"), -1
call check 'ALLOCATE member 9', allocate('NAMEDD', "'A.B(MEMBER012)'"), -1

call check 'RENAME member 120',,
     rename("'A.B("copies('M', 120)")'", "'A.B(C)'"), -2
call check 'ALLOCATE 199', allocate('NAMEDD', copies('A', 199)), -1
call check 'ALLOCATE member 120',,
     allocate('NAMEDD', "'A.B("copies('M', 120)")'"), -1
say 'Done namelen.rexx'
exit err

check:
parse arg what, got, want
if got == want then say left('NAMELEN',8) '-' left(what,22) '.. PASS'
else do
   say left('NAMELEN',8) '-' left(what,22) '.. *FAIL* got' got 'want' want
   err = err + 1
end
return
