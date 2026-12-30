/* REXX - SET COLOR on a 3270 (#748). Run by test/tso/setcolor.lua,  */
/* once for each part: NORMAL fields, STATIC fields and an FMTLIST.  */
/* Columns 12 and up hold the field data, one field to a row.        */
parse upper arg part
call import fssapi
if part = 'LIST' then signal list
address fss
'INIT'
if part = 'STATIC' then signal static

title = 'SETCOLOR NORMAL'
'TEXT 1 2' #prot 'title'
/*          row  name   attribute               contents             */
call field  3,  'PNUM',  #prot,                 'KEEPNUM'
call field  4,  'PNAM',  #prot,                 'KEEPNAME'
call field  5,  'NNUM',  #non,                  'HIDNUM'
call field  6,  'NNAM',  #non,                  'HIDNAME'
call field  7,  'HINUM', #hi+#uscore+#blue,     'BRIGHT'
call field  8,  'NUMF',  #num+#hi,              '123'
call field  9,  'PADD',  #green,                'ADDPROT'
call field 10,  'FREE',  #green,                'FREE'
call field 11,  'HREP',  #uscore+#green,        'HILITE'
call field 12,  'HOFF',  #uscore+#green,        'NOHILITE'

/* the value as a number and as the names, as FMTLIST and FSSMENU do */
'SET COLOR PNUM' #red
'SET COLOR PNAM #TURQ'
'SET COLOR NNUM' #yellow
'SET COLOR NNAM #PINK'
'SET COLOR HINUM' #yellow
'SET COLOR NUMF #WHITE'
'SET COLOR PADD #PROT#HI#RED'
'SET COLOR FREE #RED'
'SET COLOR HREP #REVERSE'
/* X'F00000' is "no highlighting": it switches one off             */
'SET COLOR HOFF' #red+15728640

'SET CURSOR PNAM'
'REFRESH'
/* FSS keeps the highlighting, a test cannot see it on the screen:  */
/* show the attribute of each field as FSS holds it                */
'GET METRICS metrics FIELDS'
names = 'PNUM PNAM NNUM NNAM HINUM NUMF PADD FREE HREP HOFF'
do i = 1 to words(names)
   name = word(names, i)
   attr.name = word(metrics, wordpos(name, metrics) - 1)
end
'GET FIELD PNUM pnum'
'GET FIELD PNAM pnam'
'TERM'
do i = 1 to words(names)
   name = word(names, i)
   say 'ATTR' name'='attr.name';'
end
say 'DATA PNUM=['strip(pnum)']'
say 'DATA PNAM=['strip(pnam)']'
say 'SETCOLOR NORMAL DONE'
exit 0

/* static fields: written once by SHOW, under the dynamic ones      */
static:
'STATIC'
title = 'SETCOLOR STATIC'
'TEXT 1 2' #prot 'title'
call field  3,  'SPROT', #prot+#hi,             'KEEPSTAT'
call field  4,  'SNON',  #non,                  'HIDSTAT'
call field  5,  'SINP',  #green,                'FREE'
call field  6,  'SADD',  #green,                'ADDPROT'
'SET COLOR SPROT' #red
'SET COLOR SNON #PINK'
'SET COLOR SINP #YELLOW'
'SET COLOR SADD #PROT#HI#RED'
'SHOW 1'
call field  8,  'DYN',   #green,                'DYNAMIC'
'SET CURSOR SPROT'
'REFRESH 0 0'
'GET FIELD SPROT sprot'
'TERM'
say 'DATA SPROT=['strip(sprot)']'
say 'SETCOLOR STATIC DONE'
exit 0

/* FMTLIST colors list lines with SET COLOR; line command S does it */
/* for one line                                                     */
list:
do i = 1 to 5
   buffer.i = 'ENTRY 0'i
end
buffer.0 = 5
call fmtlist 5,,,,'test'
peeks = getg('PEEKS')
do i = 1 to words(peeks)
   tag = word(peeks, i)
   say 'PEEK' tag getg('PEEK.'tag)
end
say 'SETCOLOR LIST DONE'
exit 0

test_s:
setcolor1 = 61952                     /* line area: red              */
setcolor2 = 62976                     /* list line: yellow           */
return 0

test_h:                               /* with highlighting           */
setcolor1 = 15921664                  /* line area: red, reverse     */
setcolor2 = 16053760                  /* list line: yellow, uscore   */
return 0

/* PEEK tag n: keep the attributes of list row n under the tag      */
test_primary: procedure
parse arg command, operands
if command <> 'PEEK' then return 8
parse var operands tag row .
address fss 'GET METRICS metrics FIELDS'
area = word(metrics, wordpos('LINEA.'row, metrics) - 1)
line = word(metrics, wordpos('_LIST.'row, metrics) - 1)
call setg 'PEEKS', getg('PEEKS') tag
call setg 'PEEK.'tag, 'AREA='area' LINE='line';'
return 0

field:
parse arg row, name, attr, contents
'FIELD' row 12 attr name 8 'contents'
return
