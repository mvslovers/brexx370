/* REXX - PRIVILEGE('OFF') after SYSVAR('SYSNODE') gives key 8 back (#690) */
/* MVSTEST RC=8                                                        */
/* MVSTEST ABEND=S0C4                                                  */
/* With NJE38 started, NJERLY returns in key 8 and SYSVAR puts key 0   */
/* back; without it, key 0 was never left. Either way PRIVILEGE('OFF')*/
/* must end in the key of the job step, so the store into the CVT      */
/* (key 0 storage) abends S0C4 and BREXX ends with RC 8. No abend is   */
/* the failure: the exec stayed in key 0. If PRIVILEGE('ON') is        */
/* refused, or SYSVAR says "not authorized": RC 3.                     */
say '----------------------------------------'
say 'File privsoff.rexx'
p = privilege('ON')
say 'PRIVSOFF - privilege(ON) rc' p
if p \= 0 then exit 3
node = sysvar('SYSNODE')
say 'PRIVSOFF - SYSVAR(SYSNODE) ->' node
if node == 'not authorized' then exit 3
call privilege 'OFF'
cvt = c2x(storage(10, 4))
old = storage(cvt, 1)
call storage cvt, 1, old
say 'PRIVSOFF - store into the CVT worked after OFF .. *FAIL*'
exit 0
