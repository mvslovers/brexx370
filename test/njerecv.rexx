say '----------------------------------------'
say 'File njerecv.rexx'
/* __NJERECEIVE (#679, #680): a message sent between __NJEREGISTER and */
/* the first receive is delivered, _DATA is empty unless a message     */
/* came, and the first receive after a message to oneself returns the  */
/* text. Needs the NJE38 started task, which is why it skips.          */
/* MVSTEST TSO                                                         */
err = 0
me = userid()
signal on syntax name noNje
call __njeinit
signal off syntax

before = sysvar('SYSAUTH')
r = __njeregister(me)
if r = -5 then do
   say left('NJERECV',8) '- no READ on FACILITY SVC244 .. SKIPPED'
   say 'Done njerecv.rexx'
   exit err
end
call check 'register',         r,                           0
call check 'auth registered',  sysvar('SYSAUTH'),           before
node = sysvar('SYSNODE')
s = __njesend(node, me, 'BEFORE FIRST RECEIVE')
if s = -3 then do
   call __njederegister me
   say left('NJERECV',8) '- send .. SKIPPED (no TMP)'
   say 'Done njerecv.rexx'
   exit err
end
call check 'send 1',           s,                           0
call check 'receive 1',        __njereceive(3000),          1
call check 'data 1',           pos('BEFORE FIRST', _data) > 0, 1
_data = 'STALE'
call check 'timeout',          __njereceive(300),           3
call check 'data empty',       length(_data),               0
s = __njesend(node, me, 'SECOND')
call check 'send 2',           s,                           0
call check 'receive 2',        __njereceive(3000),          1
call check 'data 2',           pos('SECOND', _data) > 0,    1
call check 'timeout 2',        __njereceive(300),           3
call check 'data empty 2',     length(_data),               0
call check 'dereg',            __njederegister(me),         0
call check 'auth dereg',       sysvar('SYSAUTH'),           before
say 'Done njerecv.rexx'
exit err

noNje:
signal off syntax
say left('NJERECV',8) '- NJE38 is not active or NJERLY is missing' ,
    '.. SKIPPED'
say 'Done njerecv.rexx'
exit err

check:
parse arg what, got, want
if got == want then say left('NJERECV',8) '-' left(what,16) '.. PASS'
else do
   say left('NJERECV',8) '-' left(what,16) '.. *FAIL* got' got,
       'want' want
   err = err + 1
end
return
