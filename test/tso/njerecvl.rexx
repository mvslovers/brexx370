/* REXX - __NJERECEIVE in the TSO foreground (#679, #680).            */
/* NJE38 handles the user's messages differently there than under a   */
/* batch TMP: it can return a blank entry before the first message.   */
signal on syntax name noNje
call __njeinit
signal on syntax
r = __njeregister(userid())
say 'NJEL register' r
s = __njesend(sysvar('SYSNODE'), userid(), 'LINE MODE TEXT')
say 'NJEL send' s
e = __njereceive(3000)
say 'NJEL first event' e
say 'NJEL first ['strip(_data)']'
do while e = #msg
   e = __njereceive(500)
end
say 'NJEL end event' e
say 'NJEL end length' length(_data)
call __njederegister userid()
say 'NJEL done'
exit
noNje:
say 'NJEL skipped: NJE38 is not active or NJERLY is missing'
exit
syntax:
say 'NJEL syntax' rc errortext(rc) 'line' sigl
exit
