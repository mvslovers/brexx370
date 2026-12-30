/* REXX - a STARGATE server and the job with its clients (#752). Run  */
/* by test/tso/sgstop.lua on a 3270, the server needs one. The job    */
/* runs test/tso/sgcli.rexx in batch and reports into a data set that */
/* is shown here when the server has ended.                           */
user = userid()
fix = user'.BREXX370.FIX.SGSTOP'
report = user'.SGSTOP.REPORT'
jcl = user'.SGSTOP.JCL'
call remove "'"report"'"
call remove "'"jcl"'"

s = screate(20)
call sset s,, '//'user"S JOB (1),'SGCLI',CLASS=A,MSGCLASS=H"
call sset s,, "//CLIENT  EXEC PGM=BREXX,REGION=8192K,PARM='RXRUN'"
call sset s,, '//STEPLIB  DD DISP=SHR,DSN=BREXX370.DEV.LINKLIB'
call sset s,, '//RXRUN    DD DISP=SHR,DSN='fix'.TSOTEST(SGCLI)'
call sset s,, '//RXLIB    DD DISP=SHR,DSN='fix'.RXLIB'
call sset s,, '//SGSOURCE DD DISP=SHR,DSN='fix'.RXLIB(STARGATE)'
call sset s,, '//STDOUT   DD SYSOUT=*'
call sset s,, '//STDERR   DD SYSOUT=*'
call sset s,, '//REPORT   DD DSN='report',DISP=(NEW,CATLG),'
call sset s,, '//         UNIT=SYSDA,SPACE=(TRK,(1,1)),'
call sset s,, '//         DCB=(RECFM=FB,LRECL=80,BLKSIZE=800)'
call create "'"jcl"'", 'RECFM=FB,LRECL=80,BLKSIZE=800,UNIT=SYSDA,PRI=1'
call swrite s, "'"jcl"'"
call sfree s
address tso "SUBMIT '"jcl"'"

call setg 'SG_LOGONPW', '4711'
stargate_mslv = 4                     /* errors only: a short screen  */
rc = stargate('RECEIVE',,38417)
say 'SERVER ENDED RC='rc

do 60                                 /* until the clients are done   */
   call wait 2000
   file = open("'"report"'", 'R')
   if file < 0 then iterate
   lines = 0
   done = 0
   do forever
      line = read(file)
      if eof(file) then leave
      lines = lines + 1
      line.lines = strip(line, 'T')
      if pos('CLIENT DONE', line) = 1 then done = 1
   end
   call close file
   if done then do
      do i = 1 to lines               /* the screen is short          */
         if word(line.i, 1) <> 'ok' then say line.i
      end
      leave
   end
end
call remove "'"report"'"
call remove "'"jcl"'"
exit 0
