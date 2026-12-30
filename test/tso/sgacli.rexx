/* REXX - the clients of test/tso/sgasrv.rexx (#817). Two clients    */
/* log on to the first server, which is stopped with both connected.  */
/* No new client of the second server may count as logged on.         */
failed = 0
report = open('REPORT', 'W')
call tcpinit

/* the first server: two clients log on                              */
first = connect(38418, 60)            /* the server is coming up      */
oldfd1 = serverfd
call check 'the first client connects', first >= 0
if first < 0 then signal done
second = connect(38418, 5)
oldfd2 = serverfd
call check 'the second client connects', second >= 0
if second < 0 then signal done
call check 'the first one logs on',,
     pos('OK LOGON', ask(first, '$$$LOGON TEST.FIRST 4711')) = 1
call check 'the second one logs on',,
     pos('OK LOGON', ask(second, '$$$LOGON TEST.SECOND 4711')) = 1
call ask second, '$$$SHUTDOWN'        /* both are still connected     */
call wait 3000
call tcpclose first
call tcpclose second

/* The second server. Socket numbers are one pool for client and      */
/* server side. A new client is refused and keeps its own socket      */
/* open, the server frees its one: so the server side gets one number */
/* after the other, until one of the first run comes back.            */
again = 0
newfds = ''
do n = 1 to 8 until again
   new = connect(38419, 60)
   call check 'new client' n 'connects', new >= 0
   if new < 0 then signal done
   newfds = newfds serverfd
   again = serverfd = oldfd1 | serverfd = oldfd2
   call check 'new client' n 'on socket' serverfd 'is not logged on',,
        pos('ABORT', ask(new, '$$$HEARTBEAT')) = 1
   call wait 500                      /* the server closes its side   */
end
call lineout 'SOCKETS first server' oldfd1 oldfd2', second' strip(newfds)
call check 'a socket number is used again', again

/* a client of the second server logs on and works as before         */
known = connect(38419, 5)
call check 'a client of the second server connects', known >= 0
if known < 0 then signal done
call check 'it logs on',,
     pos('OK LOGON', ask(known, '$$$LOGON TEST.THIRD 4711')) = 1
call check 'it gets a heartbeat',,
     pos('Heartbeat', ask(known, '$$$HEARTBEAT')) > 0
call check 'and a second one',,
     pos('Heartbeat', ask(known, '$$$HEARTBEAT')) > 0
call check 'it shuts the server down',,
     pos('QUIT', ask(known, '$$$SHUTDOWN')) = 1

done:
call lineout 'CLIENT DONE' failed 'FAILED'
call close report
exit failed

/* connect and do the handshake the server expects of a client; its   */
/* answer names the socket number on the server side                  */
connect: procedure expose serverfd
parse arg port, tries
serverfd = -1
do tries
   if tcpopen('127.0.0.1', port, 5) = 0 then do
      socket = _fd
      _data = ''
      call tcpsend socket, '$$$MODE SEND' socket '127.0.0.1'
      if tcpreceive(socket, 10) > 0 then
         if word(_data, 2) = 'OK' then do
            serverfd = word(_data, 3)
            return socket
         end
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
