/* REXX - the clients of test/tso/sgsrv.rexx (#752): one logged on,   */
/* others not. STARGATE has a fixed text that stops the server; it is */
/* read from the member itself (DD SGSOURCE).                         */
port = 38417
failed = 0
report = open('REPORT', 'W')
text = stoptext()
call tcpinit

known = connect(60)                   /* the server is coming up      */
call check 'the logged on client connects', known >= 0
if known < 0 then signal done
call check 'it logs on',,
     pos('OK LOGON', ask(known, '$$$LOGON TEST.SGCLI 4711')) = 1

other = connect(5)
reply = ask(other, text)
call check 'the text without logon is refused', pos('ABORT', reply) = 1
call check 'the server is still there', alive()
if failed > 0 then signal done        /* no server left to ask       */

other = connect(5)
reply = ask(other, '$$$LOGON TEST.OTHER' text)
call check 'the text inside a logon is refused', pos('ABORT', reply) = 1
call check 'the server is still there after it', alive()

/* the logon ends with its connection, whose socket is used again     */
other = connect(5)
call check 'a second client logs on',,
     pos('OK LOGON', ask(other, '$$$LOGON TEST.SECOND 4711')) = 1
call tcpclose other
call wait 2000
other = connect(5)
reply = ask(other, text)
call check 'the next client is not logged on', pos('ABORT', reply) = 1
call check 'the server is still there then', alive()

/* logged on, the text still stops the server                         */
call ask known, text
call wait 3000
call check 'the logged on client stops the server', connect(1) < 0

done:
call lineout 'CLIENT DONE' failed 'FAILED'
call close report
exit failed

stoptext: procedure
source = open('SGSOURCE', 'R')
found = 0
do forever
   line = read(source)
   if eof(source) then leave
   if pos('TCPData:', line) = 1 then found = 1
   else if found & pos("if pos('", line) > 0 then do
      parse var line "if pos('" text "'"
      call close source
      return text
   end
end
say 'no stop text in STARGATE'
exit 8

/* connect and do the handshake the server expects of a client */
connect: procedure expose port
do arg(1)
   if tcpopen('127.0.0.1', port, 5) = 0 then do
      socket = _fd
      _data = ''
      call tcpsend socket, '$$$MODE SEND' socket '127.0.0.1'
      if tcpreceive(socket, 10) > 0 then
         if word(_data, 2) = 'OK' then return socket
      return -1
   end
   call wait 1000
end
return -1

ask: procedure
parse arg socket, message
_data = ''
call tcpsend socket, message
if tcpreceive(socket, 10) <= 0 then return ''
return _data

/* the logged on client gets an answer: the server runs               */
alive:
return pos('Heartbeat', ask(known, '$$$HEARTBEAT')) > 0

check:
if arg(2) then call lineout 'ok    ' arg(1)
else do
   call lineout 'FAILED' arg(1)
   failed = failed + 1
end
return

lineout:
call write report, arg(1), 'NEWLINE'
say arg(1)
return
