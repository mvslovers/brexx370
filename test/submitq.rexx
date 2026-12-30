say '----------------------------------------'
say 'File submitq.rexx'
/* SUBMIT('*') and SUBMIT('stem.') wrote a line as a C string (#764): a */
/* queue entry has no X'00' behind it, so bytes the exec never queued   */
/* followed a short line up to column 80, and a number was submitted in */
/* its binary form. Each submitted job compares the in-stream cards it  */
/* really got with a data set of the cards it should get (IEBCOMPR, its */
/* step CHECK); the runner reads the result of the four jobs.           */
/* MVSTEST SUBJOB Q S R L */
err = 0
me = userid()
jn = left(me, min(length(me), 7))
chars = 'ABCDEFGHIJKLMNOPQRSTUVWXYZ0123456789'
do i = 1 to 80
   l.i = substr(copies(chars, 4), i // 36 + 1, i)
   w.i = left(l.i, 80)
end
/* the other lines and the card each of them must become: two numbers, */
/* an empty line, X'00' inside and alone, a line that is cut at 80     */
z = 'left' || '00'x || 'right'
w.81 = left('6', 80)
w.82 = left('0.25', 80)
w.83 = copies(' ', 80)
w.84 = left(z, 80)
w.85 = left(copies('00'x, 3), 80)
w.86 = copies('y', 79) || 'Z'
w.87 = left('END', 80)
w.0 = 87

/* the cards as they must arrive, written by EXECIO from a stem */
exp = me || '.BREXX370.CARDS'
call expected

/* from the queue */
call dirty
call card '//'jn'Q JOB (1),''SUBMITQ'',CLASS=A,MSGCLASS=H'
call header
do i = 1 to 80; queue l.i; end
queue 5 + 1
queue 1 / 4
queue ''
queue z
queue copies('00'x, 3)
queue w.86 || 'cut'
queue 'END'
call card '/*'
call check 'QUEUE submit',    submit('*'), 0
call check 'QUEUE left',      queued(), 0

/* from a stem */
call dirty
call card '//'jn'S JOB (1),''SUBMITQ'',CLASS=A,MSGCLASS=H'
call header
k = 0
do queued(); k = k + 1; parse pull j.k; end
do i = 1 to 80; k = k + 1; j.k = l.i; end
k = k + 1; j.k = 5 + 1
k = k + 1; j.k = 1 / 4
k = k + 1; j.k = ''
k = k + 1; j.k = z
k = k + 1; j.k = copies('00'x, 3)
k = k + 1; j.k = w.86 || 'cut'
k = k + 1; j.k = 'END'
k = k + 1; j.k = left('/*', 80)
j.0 = k
call check 'STEM submit',     submit('j.'), 0

/* from a string array and a linked list: the same lines of every       */
/* length and the cut one, against a second data set                   */
w.81 = w.86
w.0 = 81
exp = me || '.BREXX370.CARDS2'
call expected

a = screate(100)
call card '//'jn'R JOB (1),''SUBMITQ'',CLASS=A,MSGCLASS=H'
call header
do queued(); parse pull x; call sset(a, , x); end
do i = 1 to 80; call sset(a, , l.i); end
call sset(a, , w.81 || 'cut')
call sset(a, , left('/*', 80))
call check 'SARRAY submit',   submit('sarray', a), 0
call sfree a

b = llcreate()
call card '//'jn'L JOB (1),''SUBMITQ'',CLASS=A,MSGCLASS=H'
call header
do queued(); parse pull x; call lladd b, x; end
do i = 1 to 80; call lladd b, l.i; end
call lladd b, w.81 || 'cut'
call lladd b, left('/*', 80)
call check 'LLIST submit',    submit('llist', b), 0
call llfree b

say 'Done submitq.rexx'
exit err

/* write the w.0 cards of w. into the data set exp and check them there */
expected:
call remove "'"exp"'"                   /* left over from the last run */
attr = 'recfm=fb,lrecl=80,blksize=3120,pri=1,sec=1'
call check 'CREATE',          create("'"exp"'", attr), 0
"EXECIO * DISKW '"exp"' (STEM w."
call check 'expected written', rc, 0
f = open("'"exp"'", 'rb')
d = charin(f, , 80 * w.0 + 80)
call close f
all = ''
do i = 1 to w.0; all = all || w.i; end
call check 'expected cards',  length(d) / 80, w.0
call check 'expected bytes',  d == all, 1
return

/* a JCL card of the job, padded so that it arrives whole also without  */
/* the fix and the job gets as far as comparing the cards               */
card:
queue left(arg(1), 80)
return

/* the JCL between the JOB card and the cards to compare */
header:
call card '//CHECK    EXEC PGM=IEBCOMPR'
call card '//SYSPRINT DD SYSOUT=*'
call card '//SYSIN    DD DUMMY'
call card '//SYSUT2   DD DISP=SHR,DSN='exp
call card '//SYSUT1   DD *'
return

/* leave long strings behind in free storage, so that a line without a  */
/* X'00' of its own does not end at one by chance                      */
dirty: procedure
do i = 1 to 300
   queue copies('#', 40 + i // 220)
end
do queued(); parse pull .; end
return

check:
parse arg what, got, want
if got == want then say left('SUBMITQ',8) '-' left(what,20) '.. PASS'
else do
   say left('SUBMITQ',8) '-' left(what,20) '.. *FAIL* got' got 'want' want
   err = err + 1
end
return
