/* REXX - messages of FSSAPI and FMTLIST and the line colors after an */
/* insert, on a 3270 (#751). Run by test/tso/fmtmsg.lua, once for    */
/* each part: FIELD and LIST.                                        */
parse upper arg part
call import fssapi
if part = 'LIST' then signal list

/* FSSFSET of a short message field                                  */
address fss
call fssinit
call fsstext 'FMTMSG FIELD',1,2
call fssfield 'ZERRSM',3,2,40,#prot+#red
call fssfset 'ZERRSM','SAVED BY FSSFSET'
call fssrefresh
'GET FIELD ZERRSM msg'
call fssterm
say 'DATA ZERRSM=['strip(msg)']'
say 'FMTMSG FIELD DONE'
exit 0

/* a list longer than the screen: line commands move and color lines  */
list:
_screen.Message = 1
do i = 1 to 60
   buffer.i = 'ENTRY' right(i,2,'0')
end
buffer.0 = 60
call fmtlist 5,,,,'test'
say 'FMTMSG LIST DONE'
exit 0

test_n:                               /* a new list with a message   */
zerrsm = 'NEW LIST'
zerrlm = 'The routine handed this message to the new list'
do i = 1 to 3
   buffer.i = 'DETAIL' right(i,2,'0')
end
buffer.0 = 3
return 7

test_m:                               /* insert with its own message */
zerrsm = 'OWN MESSAGE'
zerrlm = 'The routine reports its own insert'
addlines = 1
return 4

test_quiet:                           /* primary: new list, silent   */
do i = 1 to 3
   buffer.i = 'QUIET' right(i,2,'0')
end
buffer.0 = 3
return 7

test_tell:                            /* primary: new list, message  */
zerrsm = 'PRIMARY SAYS'
zerrlm = 'the primary command set this'
do i = 1 to 3
   buffer.i = 'TOLD' right(i,2,'0')
end
buffer.0 = 3
return 7

test_j:                               /* insert one line             */
addlines = 1
return 4

test_c:
setcolor1 = 61952                     /* line area: red              */
setcolor2 = 62976                     /* list line: yellow           */
return 0

test_i:
addlines = 30
return 4
