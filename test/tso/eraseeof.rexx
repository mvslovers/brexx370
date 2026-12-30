/* REXX - a field cleared on a 3270 comes back empty (#750). Run by   */
/* test/tso/eraseeof.lua: five rounds on one panel, each with the     */
/* three fields set back to their old contents. After each Enter the  */
/* exec keeps what it got, and says it at the end.                    */
call import fssapi
address fss
'INIT'
title = 'ERASEEOF'
'TEXT 1 2' #prot 'title'
round = 'ROUND 1'
'FIELD 2 2' #prot 'ROUND 10 round'
fa = 'ALPHAONE'
fb = 'BRAVOTWO'
fc = 'CHARLIE3'
'FIELD 3 12' #green 'FA 8 fa'
'FIELD 4 12' #green 'FB 8 fb'
'FIELD 5 12' #green 'FC 8 fc'
do n = 1 to 5
   round = 'ROUND' n
   'SET FIELD ROUND round'
   'SET FIELD FA fa'
   'SET FIELD FB fb'
   'SET FIELD FC fc'
   'SET CURSOR FA'
   'REFRESH'
   'GET FIELD FA ga'
   'GET FIELD FB gb'
   'GET FIELD FC gc'
   got.n = 'ROUND' n 'FA=['strip(ga)'] FB=['strip(gb)'] FC=['strip(gc)']'
end
'TERM'
do n = 1 to 5
   say got.n
end
say 'ERASEEOF DONE'
exit 0
