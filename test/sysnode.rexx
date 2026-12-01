say '----------------------------------------'
say 'File sysnode.rexx'
/* SYSVAR('SYSNODE') returns the node name without the blanks NJE38 pads */
/* it with (#682). Two other answers are defined: -INACTIVE- (NJE38 not  */
/* usable) and "not authorized" (no READ on FACILITY SVC244); the exec   */
/* skips on those, only a node name can show the padding.               */
/* MVSTEST TSO                                                          */
err = 0
n = sysvar('SYSNODE')
say left('SYSNODE',8) '- "'n'"'
if n == '-INACTIVE-' | n == 'not authorized' then do
   say left('SYSNODE',8) '- NJE38 node name not readable ('n') .. SKIPPED'
   say 'Done sysnode.rexx'
   exit 0
end
call check 'not empty',   n \== '',                  1
call check 'no padding',  length(n) = length(strip(n)), 1
call check 'no blank',    pos(' ', n) = 0,           1
call check 'at most 8',   length(n) <= 8,            1
call check 'repeatable',  sysvar('SYSNODE') == n,    1
/* a registered user: the node comes from the registration kept by the */
/* subtask, not from a register of its own                              */
call __njeinit
r = __njeregister(userid())
if r = 0 then do
   call check 'receive',     __njereceive(300),      3
   m = sysvar('SYSNODE')
   say left('SYSNODE',8) '- registered "'m'"'
   call check 'reg same',    m == n,                 1
   call check 'dereg',       __njederegister(userid()), 0
end
else say left('SYSNODE',8) '- register rc' r '.. registered case SKIPPED'
say 'Done sysnode.rexx'
exit err

check:
parse arg what, got, want
if got == want then say left('SYSNODE',8) '-' left(what,16) '.. PASS'
else do
   say left('SYSNODE',8) '-' left(what,16) '.. *FAIL* got' got,
       'want' want
   err = err + 1
end
return
