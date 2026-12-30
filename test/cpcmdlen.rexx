say '----------------------------------------'
say 'File cpcmdlen.rexx'
/* ADDRESS COMMAND 'CP ...' did not check the length of the command  */
/* (#747): it holds 132 characters after "CP ". A longer one reached */
/* the control program altered or abended the step; it gets RC -4    */
/* now, as with ADDRESS CONSOLE. A command of one character was      */
/* replaced by the default "Q T".                                    */
/* The answer to an unknown command repeats its first word, so it    */
/* shows what arrived.                                               */
/* MVSTEST TSO                                                       */
err = 0
p = privilege('ON')
if p \= 0 then do
  say 'CPCMDLEN - PRIVILEGE(ON) rc' p', nothing can be tested'
  exit 3
end
call privilege 'OFF'

call arrives 'one character',          'X',                'X'
call arrives 'one character, blanks',  'X    ',            'X'
call arrives 'only blanks',            '     ',            'Q'
call arrives 'no command',             '',                 'Q'
word = 'X' || copies('B', 130) || 'Z'
call arrives '132 characters',         word,               word

/* the longer ones last: they may abend the step without the check   */
call refused 133
call refused 165
call refused 255
say 'Done cpcmdlen.rexx'
exit err

arrives: procedure expose err
parse arg what, cmd, want
call outtrap 'OUT.'
address command 'CP' cmd
r = rc
call outtrap 'OFF'
answer = ''
do i = 1 to out.0
  answer = answer || strip(translate(out.i, '   ', '0D1525'x), 'T')
end
call check what', RC', r, 0
parse var answer 'Unknown command ' got ','
call check what, got, want
return

refused: procedure expose err
parse arg len
call outtrap 'OUT.'
address command 'CP' 'X' || copies('B', len - 2) || 'Z'
r = rc
call outtrap 'OFF'
call check len 'characters, RC', r, -4
call check len 'characters, answer lines', out.0, 0
return

check: procedure expose err
parse arg what, got, want
if got == want then say left('CPCMDLEN',8) '-' left(what,28) '.. PASS'
else do
   say left('CPCMDLEN',8) '-' left(what,28) '.. *FAIL* got' got 'want' want
   err = err + 1
end
return
