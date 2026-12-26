#import "../bookmaster/bookmaster.typ": *

= NJE38 Messages <ext-nje>

#idx("NJE38")#idx("NJE38", "messages")
NJE38 is the network job entry for MVS 3.8j (Bob Polmanter). Five
functions let an exec send a message to a user on another node and wait
for the messages that users send to it. They talk to NJE38 through its
interface module #cmd("NJERLY"). Their names begin with two underscores:
#cmd("__NJEINIT"), #cmd("__NJEREGISTER"), #cmd("__NJERECEIVE"),
#cmd("__NJESEND") and #cmd("__NJEDEREGISTER").

The RXLIB function #cmd("NJE38CMD") sends an operator command to NJE38
instead; it is described in _BREXX/370 Library and Samples_.

== Using the NJE38 Functions <ext-nje-use>

*Requirements.* All of these must hold:

+ The NJE38 started task is running. #cmd("MVSVAR('NJE')") is #cmd("1")
  when it is (@ext-tso-mvsvar).
+ The module #cmd("NJERLY") is in the program search order of the job step,
  like the #cmd("BREXX") module. It is in a library of NJE38, not in
  #cmd("BREXX.LINKLIB")\; _Reaching NJERLY_ below says how a step gets to
  it.
+ The user may use SVC 244, which is READ access to the RAKF profile
  #cmd("SVC244") in the class #cmd("FACILITY"). BREXX/370 is not
  APF-authorized. NJE38 needs the job step to be authorized while
  #cmd("NJERLY") runs, and the functions take that authorization from
  SVC 244 for the length of one call and give it back afterwards, as
  #cmd("ADDRESS CONSOLE") does. The profile is therefore always
  needed. _Running Authorized_ in the _BREXX/370 User's
  Guide_ describes it.

Without access to SVC 244, #cmd("__NJEREGISTER") and #cmd("__NJESEND")
return #cmd("-5") and write the message #cmd("BRX0010E") (once) to
#cmd("STDERR"). The user is then not registered, so a
#cmd("__NJERECEIVE") that follows ends with error 68 (@ext-nje-errors).
#cmd("__NJERECEIVE") returns #cmd("#ERROR") with #cmd("_RC") #cmd("-5") only
if the access is gone after the registration. Nothing abends.
#cmd("__NJEINIT") and #cmd("__NJEDEREGISTER") need no authorization of
their own.

*Granting the access.* RAKF keeps its profiles in the member
#cmd("PROFILES") of #cmd("SYS1.SECURE.CNTL"), one line per entry: the class
in columns 1 to 8, the profile in columns 9 to 52, the group in columns 53
to 60 (blank for every user), the access in columns 61 to 66. The
profile #cmd("SVC244") needs a line for all users, which gives no access,
and one line for each group that may use it. This is the entry on the TK5
system this example was taken from; the list that ships with TK5 Update 6
may differ:

```
FACILITYSVC244                                              NONE
FACILITYSVC244                                      ADMIN   READ
FACILITYSVC244                                      FTPD    READ
FACILITYSVC244                                      STCGROUPREAD
```

A user gets READ through the group that the member #cmd("USERS") of the
same data set assigns. On the system of this example #cmd("HERC01"),
#cmd("HERC02") and #cmd("IBMUSER") are in the group #cmd("ADMIN") and may
call the functions. #cmd("HERC03") and #cmd("HERC04") are in the group
#cmd("USER"), which the entry does not name: for them the functions return
#cmd("-5"). Look at the member of your own system, and add a line for every
group whose execs use the NJE38 functions.

The lines of the member must stay in ascending order, with the line for all
users first, or RAKF does not initialize the table. RAKF reads the member
when it starts: after a change, start it again with #cmd("S RAKF").

#idx("NJERLY")#idx("STEPLIB")#idx("S306")
*Reaching NJERLY.* #cmd("NJERLY") is in the APF-authorized load library of
NJE38, not in the library of BREXX/370. Installations differ in whether the
library is in the link list: the stock #cmd("LNKLST00") of TK5 names
#cmd("NJE38.AUTHLIB") (_Way 1: With the Usermod MS00100_ in the
_BREXX/370 User's Guide_), and a system that ran NJE38 with BREXX/370 3.1.0
had the library in the APF list and not in the link list. A job step reaches #cmd("NJERLY") in one of two ways:

+ The library of NJE38 is in the link list.
+ The library of NJE38 is the only #cmd("STEPLIB") of the step. The module
  #cmd("BREXX") then comes from the link list, so BREXX/370 must be in the
  link list too (_Putting BREXX.LINKLIB into the Link List_ in the
  _BREXX/370 User's Guide_).

A TSO session needs it too: #cmd("NJERLY") must be in the search order of
the logon procedure. If it is not, #cmd("__NJEINIT") ends with error 66
there, as measured in the foreground and under ISPF.

If #cmd("NJERLY") cannot be reached, #cmd("__NJEINIT") ends with error 66
and #cmd("SYSVAR('SYSNODE')") returns #cmd("-INACTIVE-"), while
#cmd("MVSVAR('NJE')") is #cmd("1") because the started task is running
(@ext-tso-sysvar). A step with #cmd("BREXX.LINKLIB") as its only
#cmd("STEPLIB") showed this on a system where the link list had no
#cmd("NJERLY").

A #cmd("STEPLIB") that holds the library of NJE38 together with a library
that is not APF-authorized, #cmd("BREXX.LINKLIB") for one, ends the step
with the abend S306 and the message #cmd("IEA703I 306-0C"), naming
#cmd("NJERLY"). It did so in either order of the two libraries. This is
what was observed; the cause is not established here. Give the step the
library of NJE38 alone, or put it into the link list.

*Order of the calls.* Call #cmd("__NJEINIT") once. Call
#cmd("__NJEREGISTER") with the user ID of the logged-on user, then
#cmd("__NJERECEIVE") in a loop, and #cmd("__NJESEND") whenever the exec
sends a message. At the end call #cmd("__NJEDEREGISTER"). Any other
function called before #cmd("__NJEINIT") ends in error 65 or 67.

*Errors.* These errors end the exec, as any REXX error:

#tab(caption: [Errors of the NJE38 functions])[
  #table(columns: (0.6in, 1fr, 1.8in),
    [Error], [Text], [Raised by],
    [40], [_Incorrect call to routine_ (a wrong number of arguments, or a
       user ID of more than 8 characters)],
      [all but #cmd("__NJEINIT")\; the user ID only for
       #cmd("__NJEREGISTER") and #cmd("__NJEDEREGISTER"), checked before
       the state of NJE38 (errors 65 and 67)],
    [65], [_NJE38 STC not active_],
      [all five: #cmd("__NJEINIT") finds NJE38 not running, or another
       function was called before it],
    [66], [_NJE38 interface modul NJERLY not found_],
      [#cmd("__NJEINIT")\; see _Reaching NJERLY_ above],
    [67], [_NJE38 subsystem not initialized_],
      [all but #cmd("__NJEINIT"), when called before it and NJE38 is
       running],
    [68], [_NJE38 user "..." not registered_ (the text shows the user ID
       of the last #cmd("__NJEREGISTER"), #cmd("(none)") if there was none)],
      [#cmd("__NJERECEIVE")],
    [71], [_NJE38 user "..." is not the logged-on user_ (the text shows the
       user ID as given, in upper case\; for an empty one the text ends
       after the first quotation mark)],
      [#cmd("__NJEREGISTER"), checked before the state of NJE38 (errors 65
       and 67)],
  )
] <ext-nje-errors>

*The subtask.* #cmd("__NJEREGISTER") attaches a subtask of the
address space. It registers the user with #cmd("NJERLY"), waits for
messages and queues them for #cmd("__NJERECEIVE"). It is ended by
#cmd("__NJEDEREGISTER"). The subtask calls #cmd("NJERLY") only while a
#cmd("__NJEREGISTER") or a #cmd("__NJERECEIVE") is in progress, and only
then is the job step authorized by SVC 244: the authorization is the one of
the whole job step, not of the subtask, so it ends with the call. Between
two calls, and after #cmd("__NJEREGISTER") or #cmd("__NJERECEIVE") has
returned, the job step is as unauthorized as it was
(#cmd("SYSVAR('SYSAUTH')") shows it). NJE38 keeps a message for the user
from the registration on, and the next #cmd("__NJERECEIVE") returns it. An exec that ends without
#cmd("__NJEDEREGISTER"), by an error or by an abend that BREXX/370 catches,
ends the subtask and returns the authorization itself. @ext-nje-limits
lists what the subtask cannot cope with.

*One receiving user.* #cmd("__NJERECEIVE") has no user argument. It
receives for the user that #cmd("__NJEREGISTER") registered, the
logged-on user. An exec cannot register another user.

*Registering again.* A user stays known to the functions until the exec
ends. After #cmd("__NJEDEREGISTER"), #cmd("__NJEREGISTER") of the same
user returns #cmd("24"), and #cmd("__NJERECEIVE") returns the event
#cmd("#STOP") at once. Run a new exec.

#tab(caption: [Variables set by the NJE38 functions])[
  #table(columns: (1.1in, 1fr),
    [Variable], [Contents],
    [#cmd("#MSG")], [1, the event of a message.],
    [#cmd("#STOP")], [2, the event of a subtask that has stopped.],
    [#cmd("#TIMEOUT")], [3, the event of a timeout.],
    [#cmd("#ERROR")], [4, the event of an error.],
    [#cmd("#COMPLETE")], [5\. No function returns it.],
    [#cmd("_DATA")], [The text of a message, set by
      #cmd("__NJERECEIVE")\; an empty string after every event other than
      #cmd("#MSG").],
    [#cmd("_RC")], [The return code of #cmd("NJERLY"), set by
      #cmd("__NJERECEIVE") when it returns #cmd("#STOP") or
      #cmd("#ERROR").],
  )
] <ext-nje-vars>

The event constants are set by #cmd("__NJEINIT").

== NJE38 Functions <ext-nje-functions>

=== \_\_NJEINIT <ext-nje-njeinit>

#idx("__NJEINIT")
```
__NJEINIT()
```
Checks that the NJE38 started task is running and that the module
#cmd("NJERLY") can be loaded, and sets the event constants
(@ext-nje-vars). It must be called before any other NJE38 function. If
NJE38 is not running it ends in error 65, if #cmd("NJERLY") is not found
in error 66 (see _Reaching NJERLY_ in @ext-nje-use). It returns no value;
call it with #cmd("CALL").

```
CALL __njeinit
```

=== \_\_NJEREGISTER <ext-nje-njeregister>

#idx("__NJEREGISTER")
```
__NJEREGISTER(userid)
```
Makes #var("userid") known to the NJE38 functions. The user ID is
converted to upper case and has at most 8 characters; a longer one ends
in error 40. It must be the user ID of the logged-on user, that is the
user of the job or TSO session, the value of #cmd("USERID()"). Any other
user ID, an empty one, or a call from an address space without a user,
ends in error 71 and registers nothing: an exec cannot receive the NJE38
messages of another user, also under #cmd("PRIVILEGE('ON')"). Returns #cmd("0")
if the user was registered, #cmd("24") if it already was, and #cmd("-5") if
the user has no access to SVC 244 (@ext-nje-use). The call attaches the
subtask (@ext-nje-use), which registers the user with #cmd("NJERLY")\; it
waits up to a second for that. A message sent from then on is kept by NJE38
until #cmd("__NJERECEIVE") fetches it. If the registration fails, the call
still returns #cmd("0") and the first #cmd("__NJERECEIVE") returns
#cmd("#ERROR").

```
IF __njeregister(userid()) = 24 THEN SAY 'already registered'
```

#note[*A defect* (brexx370\#677): *A registration of NJE38 is not noticed.*
The #cmd("24") of the call comes from the table of registered users that
the exec keeps itself: the subtask that the call attaches does register the
user with NJE38, but its failure shows only at the first
#cmd("__NJERECEIVE"). The call returns #cmd("0") also
when NJE38 has the user registered already, by an earlier job or after a user abend
(@ext-nje-limits). Measured in a second job of a user whose first job was
registered and receiving: #cmd("__NJEREGISTER") returned #cmd("0"),
#cmd("SYSVAR('SYSNODE')") returned #cmd("-INACTIVE-"), the first
#cmd("__NJERECEIVE") returned #cmd("#ERROR") with #cmd("_RC") #cmd("24"),
and #cmd("__NJEDEREGISTER") returned #cmd("24"). #cmd("__NJESEND") of that
job worked: its messages arrived in the first job. A user can be
registered once per system.]

=== \_\_NJERECEIVE <ext-nje-njereceive>

#idx("__NJERECEIVE")
```
__NJERECEIVE([timeout])
```
Waits for a message for the registered user, at most #var("timeout")
milliseconds (default 5000, counted in steps of 100). It returns the
number of the event:

#deflist(width: 1.2in,
  [#cmd("#MSG")], [A message arrived. Its text, of up to 120 characters,
    is in #cmd("_DATA")\; @ext-nje-data shows the forms it takes. One call
    returns one message. An entry of NJE38 that is all blanks is no message
    and is not returned.],
  [#cmd("#STOP")], [The subtask has stopped: after
    #cmd("__NJEDEREGISTER"), or because #cmd("NJERLY") ended its wait with
    return code 8 or 32. After #cmd("NJERLY") ended its wait, #cmd("_RC")
    holds its return code (8 or 32). After #cmd("__NJEDEREGISTER") the
    value of #cmd("_RC") is not defined.],
  [#cmd("#TIMEOUT")], [No message arrived in time.],
  [#cmd("#ERROR")], [The subtask failed. #cmd("_RC") holds the return code
    of #cmd("NJERLY"), or #cmd("-1") if the subtask could not be attached,
    #cmd("-2") if it ended in a system abend (the abend is not reported
    otherwise), #cmd("-5") if the user has no access to SVC 244. In that
    case the next call tries to attach it again.],
)

#cmd("_DATA") is set empty by every call and holds text only after
#cmd("#MSG"), also when the call returns #cmd("#TIMEOUT"), #cmd("#STOP")
or #cmd("#ERROR").

After #cmd("#STOP") or #cmd("#ERROR"), every further call returns the
same event at once. Call #cmd("__NJEDEREGISTER") then.

```
CALL __njeinit
CALL __njeregister userid()
DO FOREVER
  ev = __njereceive(30000)
  IF ev = #MSG THEN SAY _data
  ELSE IF ev <> #TIMEOUT THEN LEAVE
END
CALL __njederegister userid()
```

=== \_\_NJESEND <ext-nje-njesend>

#idx("__NJESEND")
```
__NJESEND(node, userid, text)
```
Sends #var("text") to user #var("userid") on the node #var("node"). It
issues the TSO command #cmd("NJE38 MSG") #var("node") #var("userid")
#var("text") the way #cmd("ADDRESS TSO") does, and returns its return
code. It therefore runs only under TSO, as a command processor: in an
ordinary batch step, without the terminal monitor program, it returns
#cmd("-3") and sends nothing. It also returns #cmd("-3") if the command
#cmd("NJE38") is not found, and #cmd("-4") if the command line, from
#cmd("NJE38") to the end of #var("text"), is longer than 265 characters.
It returns #cmd("-5") if the user has no access to SVC 244
(@ext-nje-use).

```
rc = __njesend('MVSA', 'HERC01', 'HELLO')
IF rc <> 0 THEN SAY 'message not sent, rc' rc
```

*What the return code says.* The return code is the one of the command
#cmd("NJE38 MSG"). #cmd("0") means that NJE38 accepted the command. It does
not mean that the message was delivered. In these cases
#cmd("__NJESEND") returned #cmd("0") and the exec got no notice at all:

- a node that NJE38 does not know, when no link works (with a link up, see
  below)\;
- a user on the own node who is not logged on, with no exec receiving\;
- a node that is defined to NJE38 and whose link is not active.

Nothing arrived anywhere, no message appeared on #cmd("STDERR") or in the
system log, and #cmd("F NJE38,D FILES") answered _No files queued_.

For a node behind a working link the other node answers in its own way: it
sends a reply message to the sender, which arrives later in the
#cmd("__NJERECEIVE") of the exec (@ext-nje-data). A user who is not logged
on and a node that is not defined there were answered that way, the first at
once, the second after more than 300 ms, in both cases after
#cmd("__NJESEND") had returned #cmd("0"). That reply is the only notice an
exec can get. It comes asynchronously, so a receive window of one case can
catch the reply of an earlier one, and it comes only when the link works:
messages sent over a default route while the TCP connection to the other
node was down disappeared without any reply, although
#cmd("F NJE38,D NODES") showed the other node as #cmd("Active"). The display
is no evidence of a working link.

#note[*A defect* (brexx370\#674): *A long text is cut, and #cmd("__NJESEND")
does not say so.* The check of 265 characters above is the only check. A
text that passes it can still arrive cut, with return code #cmd("0"), no
message on #cmd("STDERR") and no duplicate. Measured with messages to a user
of the own node: on one system the text arrived whole up to 104 characters
and cut to 104 from 105 on (texts of 105, 119, 120, 121, 130 and 200
characters)\; on another system, with an 8-character node name and a
7-character user ID, it was cut to 99 characters. The command line
#cmd("NJE38 MSG") #var("node") #var("userid") #var("text") was 126 characters
long in both cases, so the room left for the text is about 126 minus the
length of #cmd("NJE38 MSG ") #var("node") #cmd(" ") #var("userid")
#cmd(" ") and depends on the names. A node name taken unstripped from
#cmd("SYSVAR('SYSNODE')") counts with its blanks. What happens to a text of
that length that goes to another node was not part of these
measurements.]

Under #cmd("IKJEFT01") a message to oneself, #cmd("__NJESEND") to the node
of #cmd("SYSVAR('SYSNODE')") and the own user ID, arrives at the
#cmd("__NJERECEIVE") of the same exec, if it is sent after
#cmd("__NJEREGISTER"): NJE38 drops a message to a user it does not know. Without access to SVC 244 it returns
#cmd("-5") and writes the message #cmd("BRX0010E") (once) to
#cmd("STDERR").

=== \_\_NJEDEREGISTER <ext-nje-njederegister>

#idx("__NJEDEREGISTER")
```
__NJEDEREGISTER(userid)
```
Ends the subtask of #var("userid") and waits until it has ended. The user
ID is converted to upper case and limited to 8 characters, as with
#cmd("__NJEREGISTER"). Returns:

#deflist(width: 1.2in,
  [#cmd("0")], [The subtask ended normally, or there was nothing to end:
    the subtask could not be attached, or the user was deregistered before,
    or the subtask had stopped by itself (#cmd("#STOP")).],
  [#cmd("28")], [The user is not registered.],
  [#cmd("-2")], [The subtask had ended in a system abend.],
  [other], [The return code of the subtask: the one that #cmd("NJERLY")
    gave when it deregistered the user or, if the subtask failed while
    registering the user, the one it gave then.],
)

```
rc = __njederegister(userid())
```

== The Text of a Message <ext-nje-data>

#idx("_DATA")#idx("NJE38", "forms of a message")
After #cmd("__NJERECEIVE") returned #cmd("#MSG"), #cmd("_DATA") holds the
text. It is 120 characters long, padded with blanks, and the part that names
the sender counts into the 120. It has one of four forms, and an exec that
reads the sender or the text out of #cmd("_DATA") has to tell them apart:

#tab(caption: [The four forms of #cmd("_DATA")])[
  #table(columns: (1.5in, 1.6in, 1fr),
    [Origin], [Begins with], [Example],
    [A user on the own node], [#cmd("From ") #var("user") #cmd(": ")],
      [#cmd("From HERC01: hello world")],
    [A user on another node], [#cmd("From ") #var("node") #cmd("(")
      #var("user") #cmd("): ")], [#cmd("From NODEB(USERB): hello")],
    [The system of another node, an error reply], [#cmd("From ")
      #var("node") #cmd(": ")], [#cmd("From NODEB: USERB not logged on"),
      #cmd("From NODEB: Location NOSUCHND is not defined")],
    [The arrival of a file for the user], [no #cmd("From"), a message of NJE38
      with the number #cmd("NJE145I")], [#cmd("NJE145I Received file(0002)
      from NODEB MAINT for NODEA USERA")],
  )
]

The parentheses around the user ID appear only for a user on another node.
A reply of the other node's system has the node name and no parentheses. A
line without #cmd("From") announces a file.

*Replies.* The other node answered a message that it could not deliver with
a reply to the sender (@ext-nje-njesend). The replies seen were
#cmd("not logged on") for a user and #cmd("Location ... is not defined")
for a node. They arrive after #cmd("__NJESEND") has returned #cmd("0").

*Files.* When a file arrives for the user, the exec receives the message
#cmd("NJE145I"). The message of the example names the number of the file, the
sending node and user, and the receiving node and user.
#cmd("__NJERECEIVE") does not fetch the file.

*Code page.* All 17 special characters tested (X'4A', X'4F', X'5A', X'5F',
X'6A', X'A1', X'B0', X'BA', X'BB', X'AD', X'BD', X'C0', X'D0', X'E0',
X'7B', X'7C' and X'7D' in the sender's code page 037) arrived at another
node, with lower case kept, and each one showed on the other node as the
character that its byte has in that node's own code page (IBM-1047):
X'BA' and X'BB', the square brackets of code page 037, showed as
#cmd("Ý") and #cmd("¨"). It is inferred from that display that NJE38 does
not translate the text in transit. That was not confirmed with the bytes on
the other node, and the direction from another node to this one was not
measured. Sent to the own user on the own node, the characters arrived
unchanged.

== Limits <ext-nje-limits>

- *#cmd("PRIVILEGE('ON')") and #cmd("__NJEREGISTER").* If
  #cmd("PRIVILEGE('ON')") is in effect when #cmd("__NJEREGISTER")
  attaches the subtask, the job step runs in key 0 and the subtask ends in
  system abend S306. #cmd("__NJERECEIVE") returns #cmd("#ERROR") with
  #cmd("_RC") #cmd("-2"). Call #cmd("PRIVILEGE('OFF')") before
  #cmd("__NJEREGISTER").
- *A message sent before #cmd("__NJEREGISTER").* NJE38 drops it under
  #cmd("IKJEFT01") (measured with NJE38 2.5.0). It is not queued for a user
  who is not registered yet.
- *The order of messages.* Messages that wait together come newest first:
  four sent in a row under #cmd("IKJEFT01") were returned by four calls
  as the fourth, third, second, first (measured with NJE38 2.5.0).
- *Entries NJE38 returns twice, in a TSO session.* At a terminal (TSO line
  mode), NJE38 2.5.0 returned the message fetched last once more in front
  of the next one, and a blank entry in front of the first message. The
  blank entry is not returned (#cmd("#MSG")). A repeat is not dropped: only
  the text tells it from a second message with the same text, so an exec
  that must not act twice puts a number into the text. Under
  #cmd("IKJEFT01") each message came once.
- *A user abend of the job step.* An abend such as #cmd("ABEND 100") is no
  clean end: NJE38 keeps the registration of the user, and the next
  #cmd("__NJERECEIVE") of that user returns #cmd("#ERROR") with #cmd("_RC")
  #cmd("24"), the return code of NJE38 for a user that is registered
  already. It stays so until the operator restarts NJE38 (#cmd("P NJE38"),
  #cmd("S NJE38")). Measured afterwards, from a new job of another user and
  from a new TSO session of the same user: #cmd("__NJEREGISTER") returns
  #cmd("0"), not #cmd("24")\; #cmd("__NJEDEREGISTER") returns #cmd("24")\;
  and #cmd("SYSVAR('SYSNODE')") returns #cmd("-INACTIVE-") for every user,
  although #cmd("MVSVAR('NJE')") is still #cmd("1")
  (brexx370\#677). Do not read #cmd("-INACTIVE-") as "NJE38 is not running"
  (@ext-tso-sysvar).
- *A second job of the same user.* NJE38 knows a user once. While one job of
  the user is registered and receiving, a second job of that user gets
  #cmd("0") from #cmd("__NJEREGISTER"), #cmd("-INACTIVE-") from
  #cmd("SYSVAR('SYSNODE')"), #cmd("#ERROR") with #cmd("_RC") #cmd("24") from
  #cmd("__NJERECEIVE") and #cmd("24") from #cmd("__NJEDEREGISTER"). Its
  #cmd("__NJESEND") works (brexx370\#677).
- *#cmd("__NJESEND") only under TSO.* It runs the command #cmd("NJE38") and
  returns #cmd("-3") in a step without the terminal monitor program
  (@ext-nje-njesend).
- *#cmd("NOSTAE").* Without the abend handler of BREXX/370, nothing gives
  the authorization back after an abend inside #cmd("__NJESEND")\; the job
  step stays authorized, as it does after an abend with
  #cmd("PRIVILEGE('ON')"). This is read from the source, not measured.
- *A subtask that abends while it takes the authorization.* The take runs
  under a lock. If the subtask abends inside it, the lock may stay taken,
  and the end of the exec then waits for it. This is not measured; it is
  possible if SVC 244 is not installed.
