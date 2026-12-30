say '----------------------------------------'
say 'File bconcat.rexx'
/* A blank concatenation with an empty right part (#743): the blank    */
/* was stored behind the left part without making room for it, so at   */
/* the lengths 31, 63, 95 and 127 the string filled one byte more     */
/* than its block holds. The X'00' that a built-in such as UPPER puts  */
/* behind its argument then destroyed the header of the next block,    */
/* and freeing that block ended the step with S30A. So the results are */
/* all kept, passed to UPPER and dropped at the end. The NAME.i stems  */
/* provide the neighbouring blocks.                                   */
err = 0
e = ''

/* the result in a variable of its own */
do i = 0 to 130
   a = copies('X', i)
   r.i = a e
   n.i = 'N'i
   call check 'r = a e', i, upper(r.i), a || ' '
end

/* the target is also the left operand */
do i = 0 to 130
   s.i = copies('Y', i)
   s.i = s.i e
   m.i = 'M'i
   call check 'a = a e', i, upper(s.i), copies('Y', i) || ' '
end

/* a number as the left part: an integer and a decimal fraction */
do i = 0 to 130
   t.i = (i + 0) e
   u.i = (i + 0.5) e
   k.i = 'K'i
   call check 'int e', i, upper(t.i), i || ' '
   call check 'dec e', i, upper(u.i), i || '.5 '
end

/* counter-check: the right part is not empty */
b = 'Q'
do i = 0 to 130
   a = copies('Z', i)
   v.i = a b
   w.i = a
   w.i = w.i b
   l.i = 'L'i
   call check 'r = a b', i, upper(v.i), a || ' Q'
   call check 'a = a b', i, upper(w.i), a || ' Q'
end

drop r. n. s. m. t. u. k. v. w. l.

say 'Done bconcat.rexx'
exit err

check:
parse arg what, n, got, want
if got == want & length(got) = length(want) then return
say left('BCONCAT',8) '-' left(what,8) 'length' n '.. *FAIL* got',
    length(got) '"'got'", want' length(want) '"'want'"'
err = err + 1
return
