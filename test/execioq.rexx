say '----------------------------------------'
say 'File execioq.rexx'
/* EXECIO DISKW, DISKA and FIFOR from the queue (#739): a queue entry  */
/* has no X'00' behind it, but was written as a C string, so bytes the  */
/* exec never queued followed it into the record. A number, queued or  */
/* in a stem, was written and queued in its binary form. The data set  */
/* is VB: FB would pad with blanks and hide what was appended.         */
err = 0
VER = UPPER(VERSION())
if index(VER,'(') > 0 then do
  VER = DELSTR(VER,INDEX(VER,'('),1)
  VER = DELSTR(VER,INDEX(VER,')'),1)
end
ds = "'BREXX."||VER||".EXIOQ'"
call remove ds                          /* left over from a broken run */
a = 'recfm=vb,lrecl=255,blksize=3120,pri=5,sec=5'
call check 'CREATE',          create(ds, a), 0
n = 200
chars = 'ABCDEFGHIJKLMNOPQRSTUVWXYZ0123456789'
do i = 1 to n
   l.i = substr(copies(chars, 7), i // 36 + 1, i)
end
/* every length from 1 to 200, DISKW from the queue */
call dirty
do i = 1 to n; queue l.i; end
"EXECIO * DISKW" ds
call check 'DISKW rc',        rc queued(), '0 0'
call verify 'DISKW', 0
/* the same records appended with DISKA */
call dirty
do i = 1 to n; queue l.i; end
"EXECIO * DISKA" ds
call check 'DISKA rc',        rc queued(), '0 0'
call verify 'DISKA', n
/* FIFOR: from the queue into a stem */
call dirty
do i = 1 to n; queue l.i; end
"EXECIO * FIFOR (STEM s."
call check 'FIFOR rc',        rc s.0 queued(), '0' n '0'
bad = 0
do i = 1 to n
   if s.i \== l.i | length(s.i) \= i then bad = bad + 1
end
call check 'FIFOR wrong',     bad, 0

/* a number, an empty string and a X'00' inside the string */
z = 'left' || '00'x || 'right'
call dirty
queue 5 + 1
queue 1 / 4
queue ''
queue z
queue copies('00'x, 3)
queue 'end'
"EXECIO * DISKW" ds
call readds
call check 'DISKW count',     r.0, 6
call check 'DISKW integer',   r.1, '6'
call check 'DISKW real',      r.2, '0.25'
call check 'DISKW empty',     length(r.3), 0
call check 'DISKW X00',       c2x(r.4), c2x(z)
call check 'DISKW after',     r.6, 'end'
/* reading a record as text cuts the X'00' at its end: take the bytes. */
/* No empty record here, the binary read gives a byte for one.         */
call dirty
queue 5 + 1
queue 1 / 4
queue z
queue copies('00'x, 3)
queue 'end'
"EXECIO * DISKW" ds
f = open(ds, 'rb')
d = charin(f, , 200)
call close f
call check 'DISKW bytes',     c2x(d), c2x('60.25' || z || '000000'x || 'end')
call dirty
queue 5 + 1
queue 1 / 4
queue ''
queue z
"EXECIO * FIFOR (STEM t."
call check 'FIFOR integer',   t.1 length(t.1), '6 1'
call check 'FIFOR real',      t.2 length(t.2), '0.25 4'
call check 'FIFOR empty',     length(t.3), 0
call check 'FIFOR X00',       c2x(t.4), c2x(z)
/* numbers from a stem */
w.0 = 2; w.1 = 5 + 1; w.2 = 1 / 4
"EXECIO * DISKW" ds "(STEM w."
call readds
call check 'STEM integer',    r.0 c2x(r.1), '2' c2x('6')
call check 'STEM real',       c2x(r.2), c2x('0.25')
/* an X'00' from a stem */
w.0 = 1; w.1 = z
"EXECIO * DISKW" ds "(STEM w."
call readds
call check 'STEM X00',        c2x(r.1), c2x(z)

/* KEEP and DROP look at the queued string and nothing behind it */
call dirty
do i = 1 to 40; queue copies('a', 100 + i); end
queue 'one KEY'
queue 7000 + 7
"EXECIO * DISKW" ds "(KEEP KEY"
call readds
call check 'DISKW KEEP',      r.0 r.1, '1 one KEY'
call dirty
do i = 1 to 40; queue copies('a', 100 + i); end
queue 'one KEY'
"EXECIO * DISKW" ds "(DROP ZZZZ"
call readds
call check 'DISKW DROP',      r.0 queued(), '41 0'
bad = 0
do i = 1 to 40
   if r.i \== copies('a', 100 + i) then bad = bad + 1
end
call check 'DISKW DROP wrong', bad, 0
call dirty
queue copies('a', 100)
queue 'one KEY'
queue 7000 + 7
"EXECIO * FIFOR (STEM k. KEEP 700"
call check 'FIFOR KEEP',      k.0 k.1, '1 7007'
call dirty
do i = 1 to 40; queue copies('a', 100 + i); end
"EXECIO * FIFOR (STEM d. DROP ZZZZ"
call check 'FIFOR DROP',      d.0, 40

/* SUBSTR of a short, a long and a numeric entry */
call dirty
queue 'ab'
queue copies('x', 150)
queue 123000 + 456
"EXECIO * DISKW" ds "(SUBSTR 2 4"
call readds
call check 'SUBSTR 1',        c2x(r.1), c2x('b   ')
call check 'SUBSTR 2',        c2x(r.2), c2x('xxxx')
call check 'SUBSTR 3',        c2x(r.3), c2x('2345')
call dirty
queue 'ab'
queue 123000 + 456
"EXECIO * FIFOR (STEM u. SUBSTR 2 4"
call check 'FIFOR SUBSTR 1',  c2x(u.1), c2x('b   ')
call check 'FIFOR SUBSTR 2',  c2x(u.2), c2x('2345')


/* FIFOW: from a stem into the queue, the same numbers and X'00' */
n.0 = 3; n.1 = 5 + 1; n.2 = 1 / 4; n.3 = z
call dirty
"EXECIO * FIFOW (STEM n."
call check 'FIFOW queued',    queued(), 3
parse pull x
call check 'FIFOW integer',   x length(x), '6 1'
parse pull x
call check 'FIFOW real',      x length(x), '0.25 4'
parse pull x
call check 'FIFOW X00',       c2x(x), c2x(z)
"EXECIO * FIFOW (STEM n. KEEP 6"
call check 'FIFOW KEEP',      queued(), 1
do queued(); parse pull .; end

call check 'REMOVE',          remove(ds), 0
say 'Done execioq.rexx'
exit err

/* leave long strings behind in free storage, so that an entry without  */
/* a X'00' of its own does not end at one by chance                    */
dirty: procedure
do i = 1 to 300
   queue copies('#', 40 + i // 220)
end
do queued(); parse pull .; end
return

/* the data set into r., line by line with LINEIN: a X'00' survives     */
readds:
drop r.
f = open(ds, 'r')
k = 0
do while lines(f) > 0
   k = k + 1
   r.k = linein(f)
end
call close f
r.0 = k
return

verify:
parse arg what, skipped
drop r.
'EXECIO * DISKR' ds '(STEM r.'
call check what 'count',      r.0, skipped + n
bad = 0
first = ''
do i = 1 to n
   j = skipped + i
   if r.j \== l.i | length(r.j) \= i then do
      bad = bad + 1
      if first = '' then first = 'line' i 'length' length(r.j)
   end
end
call check what 'wrong',      strip(bad first), 0
return

check:
parse arg what, got, want
if got == want then say left('EXECIOQ',8) '-' left(what,20) '.. PASS'
else do
   say left('EXECIOQ',8) '-' left(what,20) '.. *FAIL* got' got 'want' want
   err = err + 1
end
return
