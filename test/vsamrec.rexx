/* MVSTEST VSAM */
say '----------------------------------------'
say 'File vsamrec.rexx'
/* The record of VSAMIO WRITE and INSERT, from the data stack and from a */
/* variable, and of READ into the data stack (#745). It is passed on by  */
/* its length: X'00' is part of it, and a number is written as its       */
/* digits. No record, an empty one or one over 32767 bytes is refused    */
/* with RC 8 and RCX 008-00000, and the data set stays as it was.        */
/* The cluster: key length 8, record sizes 100 to 200, one record.       */
err = 0
nul = '00'x
FIRST = left('00000000first record', 80)

/* ---- an empty data stack ---- */
call vs 'OPEN VSAMTST (UPDATE',                    0, '000-00000'
call eq 'stack empty', queued(), 0
call vs 'WRITE VSAMTST (KEY 00000000',             8, '008-00000'
call vs 'INSERT VSAMTST (KEY 00000005',            8, '008-00000'
call vs 'READ VSAMTST (NEXT UPDATE VAR REC',       0, '000-00000'
call vs 'WRITE VSAMTST (NEXT',                     8, '008-00000'
call unchanged 'empty stack'

/* ---- an empty record, and one that is too long ---- */
EMPTY = ''
LONG1 = '00000006' || copies('x', 32760)
LONG2 = '00000080' || copies('x', 65536)
call vs 'OPEN VSAMTST (UPDATE',                    0, '000-00000'
call vs 'INSERT VSAMTST (KEY 00000006 VAR EMPTY',  8, '008-00000'
call vs 'WRITE VSAMTST (KEY 00000000 VAR EMPTY',   8, '008-00000'
queue ''
call vs 'INSERT VSAMTST (KEY 00000006',            8, '008-00000'
call eq 'empty line consumed', queued(), 0
call vs 'INSERT VSAMTST (KEY 00000006 VAR LONG1',  8, '008-00000'
call vs 'INSERT VSAMTST (KEY 00000080 VAR LONG2',  8, '008-00000'
queue LONG2
call vs 'INSERT VSAMTST (KEY 00000080',            8, '008-00000'
call eq 'long line consumed', queued(), 0
call unchanged 'empty and long'

/* ---- a DD name that is too long leaves the line on the stack ---- */
queue '00000007kept line'
call vs 'WRITE TOOLONGDD (KEY 00000007',          -1
call vs 'INSERT TOOLONGDD (KEY 00000007',         -1
call eq 'line kept', queued(), 1
do queued(); parse pull .; end

/* ---- X'00' in the middle and at the end ---- */
/* 1x: INSERT from a variable, 2x: INSERT from the stack */
R10 = '00000010ab' || nul || 'cd'
R11 = '00000011ef' || nul || nul
R20 = '00000020ab' || nul || 'cd'
R21 = '00000021ef' || nul || nul
call vs 'OPEN VSAMTST (UPDATE',                    0, '000-00000'
call vs 'INSERT VSAMTST (KEY 00000010 VAR R10',    0, '000-00000'
call vs 'INSERT VSAMTST (KEY 00000011 VAR R11',    0, '000-00000'
queue R20
call vs 'INSERT VSAMTST (KEY 00000020',            0, '000-00000'
queue R21
call vs 'INSERT VSAMTST (KEY 00000021',            0, '000-00000'
call eq 'stack consumed', queued(), 0
/* WRITE by key, over a record just read for update */
R30 = '00000030first version of the record'
R31 = '00000031first version of the record'
call vs 'INSERT VSAMTST (KEY 00000030 VAR R30',    0, '000-00000'
call vs 'INSERT VSAMTST (KEY 00000031 VAR R31',    0, '000-00000'
R30 = '00000030' || nul || 'var' || nul
R31 = '00000031' || nul || 'stack' || nul
call vs 'READ VSAMTST (KEY 00000030 UPDATE VAR REC', 0, '000-00000'
call vs 'WRITE VSAMTST (KEY 00000030 VAR R30',     0, '000-00000'
call vs 'READ VSAMTST (KEY 00000031 UPDATE VAR REC', 0, '000-00000'
queue R31
call vs 'WRITE VSAMTST (KEY 00000031',             0, '000-00000'
call eq 'stack consumed', queued(), 0
call vs 'CLOSE ALL',                               0, '000-00000'

/* ---- WRITE NEXT from the stack ---- */
R40 = '00000040first version of the record'
call vs 'OPEN VSAMTST (UPDATE',                    0, '000-00000'
call vs 'INSERT VSAMTST (KEY 00000040 VAR R40',    0, '000-00000'
call vs 'CLOSE ALL',                               0, '000-00000'
R40 = '00000040' || nul || 'next' || nul
call vs 'OPEN VSAMTST (UPDATE',                    0, '000-00000'
call vs 'LOCATE VSAMTST (KEY 00000040',            0, '000-00000'
call vs 'READ VSAMTST (NEXT UPDATE VAR REC',       0, '000-00000'
queue R40
call vs 'WRITE VSAMTST (NEXT',                     0, '000-00000'
call eq 'stack consumed', queued(), 0
call vs 'CLOSE ALL',                               0, '000-00000'

/* ---- a number is written as its digits ---- */
N1 = 90000000 + 1
N3 = 90000000 + 3
call vs 'OPEN VSAMTST (UPDATE',                    0, '000-00000'
call vs 'INSERT VSAMTST (KEY 90000001 VAR N1',     0, '000-00000'
queue 90000000 + 2
call vs 'INSERT VSAMTST (KEY 90000002',            0, '000-00000'
call vs 'READ VSAMTST (KEY 90000002 UPDATE VAR REC', 0, '000-00000'
call vs 'WRITE VSAMTST (KEY 90000002 VAR REC',     0, '000-00000'
call vs 'INSERT VSAMTST (KEY 90000003 VAR N3',     0, '000-00000'

/* ---- a variable without a value is its own name, as anywhere in  */
/* REXX: too short for the key here, long enough there               */
call vs 'INSERT VSAMTST (KEY 00000050 VAR NOSUCH', 8, '008-00108'
call vs 'INSERT VSAMTST (KEY NOSUCH.1 VAR NOSUCH.1', 0, '000-00000'
call vs 'CLOSE ALL',                               0, '000-00000'

/* ---- read back, into a variable and into the stack ---- */
call vs 'OPEN VSAMTST (READ',                      0, '000-00000'
call both '00000010', R10
call both '00000011', R11
call both '00000020', R20
call both '00000021', R21
call both '00000030', R30
call both '00000031', R31
call both '00000040', R40
call both '90000001', '90000001'
call both '90000002', '90000002'
call both '90000003', '90000003'
/* in key order, and nothing else: letters come before digits */
call vs 'CLOSE ALL',                               0, '000-00000'
call vs 'OPEN VSAMTST (READ',                      0, '000-00000'
keys = ''
do forever
   address mvs 'VSAMIO READ VSAMTST (NEXT VAR REC'
   if rc <> 0 then leave
   keys = keys left(REC, 8)
end
call eq 'keys', space(keys), 'NOSUCH.1 00000000 00000010 00000011',
   '00000020 00000021 00000030 00000031 00000040 90000001 90000002',
   '90000003'
call vs 'CLOSE ALL',                               0, '000-00000'

say 'Done vsamrec.rexx'
exit err

/* the record with this key, by VAR and by the data stack */
both:
parse arg key, want
call vs 'READ VSAMTST (KEY' key 'VAR REC',         0, '000-00000'
call eq key 'by VAR', REC, want
call eq key 'by VAR, length', length(REC), length(want)
call vs 'READ VSAMTST (KEY' key,                   0, '000-00000'
call eq key 'queued', queued(), 1
parse pull REC
call eq key 'by stack', REC, want
call eq key 'by stack, length', length(REC), length(want)
return

/* close, and the data set holds the one record it had before */
unchanged:
parse arg when
call vs 'CLOSE ALL',                               0, '000-00000'
call vs 'OPEN VSAMTST (READ',                      0, '000-00000'
call vs 'READ VSAMTST (NEXT VAR REC',              0, '000-00000'
call eq when': record', REC, FIRST
call vs 'READ VSAMTST (NEXT VAR REC',              4
call vs 'CLOSE ALL',                               0, '000-00000'
return

/* run VSAMIO cmd; check RC, and RCX when one is given */
vs: procedure expose err rc rcx REC R10 R11 R20 R21 R30 R31 R40,
   EMPTY LONG1 LONG2 N1 N3
parse arg cmd, erc, ercx
address mvs 'VSAMIO' cmd
if rc = erc & (ercx = '' | rcx = ercx) then
   say left('VSAMREC',8) '-' left(cmd,44) '.. PASS'
else do
   say left('VSAMREC',8) '-' left(cmd,44) '.. *FAIL* rc' rc 'rcx' rcx,
       'expected' erc ercx
   err = err + 1
end
return

eq: procedure expose err
parse arg what, got, want
if got == want then say left('VSAMREC',8) '-' left(what,44) '.. PASS'
else do
   say left('VSAMREC',8) '-' left(what,44) '.. *FAIL* got' c2x(left(got,24)),
       'length' length(got) 'want' c2x(left(want,24)) 'length' length(want)
   err = err + 1
end
return
