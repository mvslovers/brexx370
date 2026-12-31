# Changelog

All notable changes to BREXX/370 are listed here, newest first.

## 3.1.4 (2026-12-31)

Release 3.1.4 is a patch release of 3.1.3: it has no new language function.
It fixes abends, wrong records written by `VSAMIO` and `SUBMIT`, storage that
an exec left behind, the panel functions of FSS and `FMTLIST`, and the logon
of the `STARGATE` server. It is the SMP function `TBRX314`, which replaces
`TBRX313` of release 3.1.3, `TBRX312` of release 3.1.2, `TBRX311` of release
3.1.1 and `TBRX310` of release 3.1.0 in one step, so a system with TK5 Update
6 (release 3.1.0) goes to 3.1.4 directly. A system with release 3.0.0 still
installs release 3.1.0 first.

The modules are built with CC/370 1.6.6 (cc370), whose linker no longer leaves
a control section out of a load module (mvslovers/cc370#1052); the published
modules of release 3.1.3 were checked and are complete (#779).

### Fixed

- A `STARGATE` server had a built-in way to stop it that worked without a
  logon. It needs a logon now (#752).
- A logon to a `STARGATE` server could stay valid after the server was stopped
  and started again in the same exec: a new client could be taken for a logged
  on one. Every connection now starts without a logon (#817).
- An exec that ran out of memory could end with abend S80A, or with S40D and a
  drained initiator, instead of error 60 or 61: an `Out of memory` message and
  a trace were written to the job log first, and the system could have no
  storage left for them. The interpreter's requests no longer write them; the
  error message of BREXX/370 is unchanged (#804).
- `VARDUMP` abended with S0C4 or S0C1 as soon as a few variables existed, and
  `STEMPUT`, which uses it, did too (#741).
- `ADDR('')` abended with S0C4; it returns -1 again, as in 2.5.3. A variable
  name with several hundred periods, passed to `VALUE()` or built from a long
  value, abended too (#742).
- `VLIST` with a pattern of one part could also list variables that do not
  match it. `VLIST` with a very long stem tail or name, and `STEMHI` with a
  long stem name, abended. `x = VLIST('')` abended when `x` was one of the
  variables listed. `VLIST` in a routine without variables lost about 700 bytes
  of storage on each call (#744).
- `RENAME`, `ALLOCATE` and `VLIST` did not check the length of names and
  abended. A data set name of more than 44 characters (the prefix included) or
  a member of more than 8 is refused now: `RENAME` returns -2, `ALLOCATE` -1.
  `VLIST` takes a stem name of 31 characters and more (#746).
- `ADDRESS COMMAND 'CP ...'` did not check the length of the command: a
  command of more than 132 characters reached the control program altered or
  abended. It is not sent now, and the return code is -4, as for
  `ADDRESS CONSOLE`. A command of one character was replaced by `Q T` (#747).
- `VSAMIO WRITE` and `INSERT` that took the record from an empty data stack
  wrote unrelated storage into the data set, and `WRITE` could return 0. The
  same happened with an empty record, from the stack or from a variable named
  after `VAR`. Nothing is written now: the return code is 8 and `RCX` is
  `008-00000`. A data set that an earlier release wrote this way can hold such
  records (#745).
- `WRITE` and `INSERT` cut a record at its first `'00'X`, from the stack and
  from a variable, without a message. `READ` into the data stack did the same.
  The record is now passed on whole (#745).
- The result of a calculation could not be written: after `x = 90000000 + 1`,
  `INSERT` with `VAR x`, or with the value queued, was refused or wrote other
  bytes than the digits (#745).
- A record longer than 32767 bytes is refused with return code 8 and `RCX`
  `008-00000`. Beyond 65535 bytes its length was counted modulo 65536, and a
  shorter record was written with return code 0 (#745).
- `WRITE` and `INSERT` kept the storage of every record that they took from
  the data stack. With a DD name of more than 8 characters they return -1 as
  before, and the line now stays on the stack (#745).
- `SET COLOR` replaced the whole attribute of a field with the new value: with
  a color alone a protected field could be overtyped, a non-display field
  became visible, and intensity and highlighting were lost. `FMTLIST` colors
  its list lines this way, so they became input fields. The value is now merged
  into the attribute: a color or a highlighting that is given replaces the old
  one, and `#PROT`, `#NUM`, `#NON` and `#HI` are added to what the field has
  (#748).

  A change you may have to act on: `SET COLOR` no longer takes anything away.
  A color alone does not switch `#BLINK`, `#REVERSE` or `#USCORE` off any more,
  and a field stays protected, numeric, hidden or intensified. To switch a
  highlighting off, add X'F00000' (15728640) to the color, as in
  `'SET COLOR name' #RED+15728640`. `FMTLIST` does this itself for its list
  lines and for the colors of a line command, so there a color without
  highlighting still means none.
- A panel field cleared with Erase EOF came back with its old content when it
  was the last field the terminal sent. It is empty now, as a cleared field
  anywhere else on the panel already was (#750).
- A blank concatenation whose right part is empty, as in `a b` with `b = ''`,
  wrote one byte too many when the left part had 31, 63, 95 or 127
  characters. The exec could then end later with abend S30A (#743).
- `EXIT` or an error inside a procedure freed only the storage of the level it
  happened in. The variables of every caller stayed allocated until the TSO
  session or the job step ended, for example more than 10 KB at a depth of
  20 with a 500-byte variable on each level. All levels are freed now (#749).
- `SUBMIT('*')` could append unrelated bytes to a JCL line from the data
  stack that was shorter than 80 characters, which can turn a good job into a
  JCL error. A number that was the result of a calculation was not submitted
  as its digits, from the stack and from a stem, and often arrived as an
  empty line. A line with `'00'X` in it was cut there. A line from the stack
  or from a stem now arrives as it is, padded with blanks to 80 (#764). One
  case is still open: a line that holds `'15'X` is split into two cards
  (#810).
- `FSSFSET('ZERRSM',...)` cleared the field `ZERRSM` of a screen instead of
  writing the message into it (#751).
- `FMTLIST` did not show the messages that a line command set in `ZERRSM` and
  `ZERRLM` when it returned 7 to open a new list (#751).
- After `FMTLIST` inserted lines, a line that had moved down could lose the
  color of its data (#751).

### Added

- New tests in the MVS run: `test/vardump.rexx` (#741), `test/varnames.rexx`
  (#742), `test/bconcat.rexx` (#743), `test/vlist.rexx`, extended (#744, #746),
  `test/vsamrec.rexx` (#745), `test/namelen.rexx` and `test/namepref.rexx`
  (#746), `test/cpcmdlen.rexx` (#747), `test/exitlvl.rexx` with the assembler
  module `test/tstfree.asm`, which measures the free storage (#749), and
  `test/submitq.rexx`, which compares the cards of the submitted jobs byte for
  byte (#764). The MVS test run now counts 247 steps (232 before). It fails
  a run whose job log holds the out-of-memory message of the C library (#804).
- New 3270 tests under `test/tso`, run with `mbt test --tso`: `SET COLOR` and
  the line commands of `FMTLIST` (#748), a field cleared with Erase EOF
  (#750), the messages and line colors of `FSSAPI` and `FMTLIST` (#751), and
  the logon of a `STARGATE` server (#752, #817).

### Documentation

- The Reference and the Library and Samples book describe the behaviour of
  this release: `VSAMIO` records, `SET COLOR` and `FSSCOLOUR`, the lengths of
  names and of a `CP` command, `SUBMIT`, and the `STARGATE` logon.
- The Reference warns that `REMOVE` and `RENAME` take a data set name with `*`
  as generic: one call can delete or rename many data sets (#781).
- Earlier editions did not print some semicolons and set some numbers as list
  items. Both are corrected.
- The three manuals are in their Sixth Edition (ML03-0001-6, ML03-0002-6,
  ML03-0003-6) for release 3.1.4. The Installation chapter of the Guide
  describes the installation of `TBRX314` and the upgrade from releases 3.1.0
  to 3.1.3 (#828).

## 3.1.3 (2026-12-26)

Release 3.1.3 is a patch release of 3.1.2: it has no new language function.
It fixes the command `EXECIO`, which could write wrong records into a data set
with return code 0. It is the SMP function `TBRX313`, which replaces
`TBRX312` of release 3.1.2, `TBRX311` of release 3.1.1 and `TBRX310` of
release 3.1.0 in one step, so a system with TK5 Update 6 (release 3.1.0) goes
to 3.1.3 directly. A system with release 3.0.0 still installs release 3.1.0
first. The toolchain is that of release 3.1.2.

### Fixed

- `EXECIO DISKW` and `DISKA` that took their records from the data stack
  could append bytes to a record that the exec had never queued, and still
  returned 0; `FIFOR` did the same with the lines it put into a stem. Each
  record now holds exactly the queued string. A data set that an earlier
  release wrote from the stack can hold such records (#739).
- A number could be lost or garbled in `EXECIO`: the result of a
  calculation that was queued, or assigned to a stem element, was written
  (`DISKW`, `DISKA`) or passed on (`FIFOR`, `FIFOW`, `LIFOW`) in its internal
  binary form. After `line.1 = 5 + 1`, `EXECIO * DISKW` with `STEM line.`
  wrote an empty record instead of `6`. Writing from a stem instead of the
  stack therefore did not help with numbers (#739).
- A string that contains `'00'X` was cut off at that byte by `EXECIO DISKW`,
  `DISKA`, `FIFOR`, `FIFOW` and `LIFOW`, from the stack and from a stem
  alike. It is now passed on whole. `DISKR` still ends a record at its first
  `'00'X`, and `KEEP` and `DROP` still search only up to it (#739, #766).
- `EXECIO DISKW` with an empty data stack returned 8 and left the file open,
  and so did `DISKA`, and `DISKW` with `STEM` without a name. The file is now
  closed at once. The return code and the message are the same, and
  `DISKW` still leaves the data set empty; it used to be emptied only when
  the exec ended, so the exec itself could still read the old records (#740).
- Every `EXECIO` that ended with return code 0, `DISKR` among them, kept a
  small piece of storage allocated, so that a loop used more and more of it.
  It now frees it (#740).

### Added

- The test `test/execioq.rexx` writes records of every length from 1 to 200
  with `DISKW` and `DISKA` from the data stack and passes them through `FIFOR`,
  and checks numbers and strings with `'00'X` from the stack and from a stem.
  The test `test/execiolk.rexx` checks that the error paths of `EXECIO` close
  the file. The MVS test run now counts 232 steps (230 before) (#739, #740).

### Documentation

- The Reference describes what `EXECIO` writes from the data stack and from a
  stem (#739). The Running chapter of the Guide shows the output of
  `RX $VERSION` of release 3.1.3 (#736, #770). The Installation chapter of the
  Guide describes the installation of `TBRX313` and the upgrade from releases
  3.1.0, 3.1.1 and 3.1.2, and the three manuals are in their Fifth Edition
  (ML03-0001-5, ML03-0002-5, ML03-0003-5) for release 3.1.3 (#770). The
  Guide says that `RESTORE` takes the function out only after a first
  installation: after an upgrade SMP refuses it, and the system has to be
  saved before the installation job (#774).

## 3.1.2 (2026-12-24)

Release 3.1.2 is a patch release of 3.1.1: it has no new language function
and the BREXX sources are those of 3.1.1. It is a rebuild with a corrected
compiler, plus a corrected installation job. It is the SMP function
`TBRX312`, which replaces both `TBRX311` of release 3.1.1 and `TBRX310` of
release 3.1.0 in one step, so a system with TK5 Update 6 (release 3.1.0) goes
to 3.1.2 directly. A system with release 3.0.0 still installs release 3.1.0
first.

### Fixed

- An integer product below -2^31 (-2147483648) was wrong. The result of a
  multiplication of two integers was stored as the low 32 bits of the true
  product when it lay below -2^31: `SAY -1073741825 * 2` printed 2147483646
  instead of -2147483650, and `SAY 100000 * -100000` printed -1410065408
  instead of -10000000000. The same wrong value went into everything that
  used the product, such as a sum, `ABS` and `SIGN`. Products above 2^31-1
  and the two limits themselves were right. The fault was in the compiler
  (CC/370 1.6.4 and earlier compiled the range check of that product with a
  sign test where it needed an unsigned comparison, cc370#1031), not in
  BREXX code. Release 3.1.2 is built with CC/370 1.6.5, which compiles it
  correctly, and no source of BREXX/370 changed for it. The releases 3.0.0,
  3.1.0 and 3.1.1 have the fault (#724).
- The installation job of the SMP package (`brexx370-3.1.2-inst.jcl`) ran its
  steps `APPLYCHK` and `APPLY` behind an unpack step that had failed. The job
  unpacks the TSO TRANSMIT files in the steps `RECV1` to `RECV6` and receives
  the SYSMOD in the step `RECV` only if `RECV6` ended with condition code 0.
  `APPLYCHK` and `APPLY` tested only `RECV`; JCL makes no `COND` test against
  a step that was bypassed, so after a failed unpack step, which bypassed
  `RECV`, both still ran. The job is now built with MBT 3.2, whose `APPLYCHK`
  and `APPLY` name `RECV6` as well, so all three SMP steps end NOT EXECUTED
  behind a failed unpack (#722).

### Added

- The test `test/mult64.rexx` checks integer products around -2^31 and 2^31-1:
  the table of #724, the limits and the products just below and above them,
  the same through variables, and the results used in a sum, `ABS`, `SIGN`, a
  division and a remainder. Built with CC/370 1.6.3 it fails 27 of its 45
  checks; built with CC/370 1.6.5 it passes. The MVS test run now counts 230
  steps (229 before) (#724).

### Documentation

- The Installation chapter of the Guide shows the three cards of the
  installation job that decide whether the SMP steps run (`RECV`, `APPLYCHK`,
  `APPLY`) and says which steps they test, and it describes the installation
  of `TBRX312` and the upgrade from release 3.1.0 or 3.1.1 (#728, #731). The
  three manuals are in their Fourth Edition (ML03-0001-4, ML03-0002-4,
  ML03-0003-4) for release 3.1.2 (#728). The Guide quotes the condition codes
  and messages of runs of the package on TK5 systems: the upgrade over release
  3.1.1 and over release 3.1.0, each in both states (accepted, and applied and
  not accepted), and a clean installation (#728).

## 3.1.1 (2026-12-22)

Release 3.1.1 is a patch release of 3.1.0: it has no new language function.
It is the SMP function `TBRX311`, which replaces `TBRX310` of release 3.1.0
in one step.

### Added

- The sample library `BREXX.SAMPLIB` contains the job `$$CREKEY`, which
  creates the two VSAM clusters `BREXX.KEYVALUE` and `BREXX.KEYREFS` of the
  key/value database. The functions `DBOPEN`, `DBSET`, `DBGET`, `DBNEXT` and
  the others do not create their clusters, and the end mark `DBNEXT` looks for
  is a control record that the job writes into each of them. The releases
  3.0.0 and 3.1.0 did not contain the job. Before you submit it, enter a
  volume serial in its two `VOLUMES(......)` operands and check the job card;
  if `BREXX.LINKLIB` is not in the link list, remove the asterisk from its
  `STEPLIB` line. It starts with a `DELETE` of both clusters, so running it
  again on a database in use destroys the data; the job says so at the top and
  at each `DELETE`. The clusters start at 10 and 5 cylinders and extend
  themselves (#662, #669).
- Jobs in `BREXX.SAMPLIB` are named `$$` and six more characters, so that a
  job is told from a REXX sample by its name. The library now has 120 members
  (119 before).

### Fixed

- Every exec in `BREXX.SAMPLIB` now has a comment containing `REXX` on its
  first line, so `EXEC 'BREXX.SAMPLIB(member)'` without the `EXEC` keyword runs
  it instead of failing as a CLIST (#712). The data members that other samples
  read (`CITIES`, `COUNTRY`, `LLDATA`, `LLTEMP`, `HOUSING`, `HOUSING2`,
  `#VSAMDAT`, `SGTCPLST`) are unchanged.
- The `DATE()` examples in the sample `$DATE` mixed the years 2018 and 2023;
  the weekday example now shows Monday for 24 December 2018 (#711).
- `RXCONSOL` and `NJE38CMD`, which uses it, failed with error 40 when the exec
  ran under `IKJEFT01` in a batch job: they looked for the job's own command
  in the master trace table under a `TSU` number because `SYSVAR('SYSTSO')` is
  1 there, but the job is a `JOB`. The prefix now comes from
  `MVSVAR('JOBNUMBER')` (#676).
- `RXCONSOL` and `NJE38CMD` returned only the first line of a reply when the
  second line of the reply did not end in a number, for example the replies of
  the NJE38 `D NODES` command and of the JES2 command `$D Q`. They now return
  all lines of the reply, as the call with the `'STEM'` option does (#676).
- `SYSVAR('SYSNODE')` returns the NJE38 node name without the blanks it was
  padded with (`MVSA`, no longer `MVSA    `), so it can be compared with a
  plain node name. `-INACTIVE-` and `not authorized` are unchanged (#682).
- After `SYSVAR('SYSNODE')` an exec under `PRIVILEGE('ON')` stays authorized
  while the NJE38 started task is running. The NJE38 relay returned in the
  key of the job step, and the next store into protected storage, such as
  the CVT through `STORAGE()`, ended the exec with a caught S0C4 and RC 8.
  Without NJE38 started nothing changes (#690).
- `__NJEREGISTER` attaches the NJE38 subtask and registers the user with
  NJE38 at once, not at the first `__NJERECEIVE`. A message sent between the
  two was lost, because NJE38 drops a message for a user it does not know
  (#679).
- `__NJERECEIVE` sets `_DATA` to an empty string when it returns
  `#TIMEOUT`, `#STOP` or `#ERROR`; the text of the message before stayed in
  it (#679).
- `__NJERECEIVE` no longer returns `#MSG` with 120 blanks as the first
  message of a TSO session: NJE38 hands out a blank entry there, which is not
  a message (#680).

### Documentation

- ISPF dialog variables from an exec (`VPUT`, `VGET`, a `DISPLAY` of a panel
  that shows or fills variables) need the current version of the PTF
  `ZP60038`, which Rob Prins publishes on the web. The manuals and
  `tso/README.md` say where to get it and give the checksum of the download.
  BREXX/370 does not check whether it is installed (#655, #660).
- The manuals describe the job `$$CREKEY` (the Library Reference, the
  Installation chapter), and how to run an exec in a batch job with
  `PGM=BREXX,PARM='RXRUN'` or with `IKJEFT01` and `SYSTSIN`, without the
  procedures `RXTSO` and `RXBATCH` (#662, #669). They also state that
  `BREXX.JCL`, `BREXX.PROCLIB` and `BREXX.CMDLIB` are not installed from
  release 3.2.0 on; nothing is removed in this release (#665).
- The NJE38 sections of the Reference and the Library Reference give what was
  measured with two nodes: the forms of `_DATA` after `__NJERECEIVE`, what
  return code 0 of `__NJESEND` does and does not mean, the silent cut of a
  long text, a registration that `__NJEREGISTER` does not notice, and that
  `NJE38DIR` is not usable in release 3.x because the module `IRXNJE38` is
  not part of it (#674, #675, #677, #681, #685). `NJE38CMD` lists the
  operands of `D` that NJE38 accepts (#676).
- The Reference says where the NJE38 interface module `NJERLY` lives (the APF
  library of NJE38, which is not always in the link list), how a job step
  reaches it (the library in the link list, or as the only `STEPLIB` of the
  step), that a `STEPLIB` mixing it with a library that is not APF-authorized
  was observed to end in abend S306, and that `SYSVAR('SYSNODE')` returns
  `-INACTIVE-` while `MVSVAR('NJE')` is `1` when `NJERLY` is not reached
  (#683).

## 3.1.0 (2026-11-06)

Release 3.1.0 follows release 3.0.0 directly. A release 3.0.1 was planned and
never published; its fixes are listed here.

### Added

- ISPF variable access from an exec through the usermod ZMG0003 (an
  IKJCT441 with a REXX path). An exec can hand variables to ISPF (`VPUT`) and
  read them back (`VGET`), and `DISPLAY` a panel that shows or fills
  variables. ZMG0003 is a separate usermod, not part of the package
  `TBRX310`, and it may be installed beside ZMG0001. TK5 Update 6 comes with
  it installed. It requires PTF ZP60038 and changes a module in the link pack
  area, so it is active only after an IPL with CLPA: on MVS/CE, answer
  `IEA101A` with `r 00,clpa`, otherwise the old `IKJCT441` stays in use. Without it, release 3.1.0 behaves under ISPF as
  release 3.0.0 does: `VPUT` ends with return code 8 (#625, #632).
- BREXX/370 publishes its environment block in the TSO field `ECTENVBK`
  (ECT + X'30') while an exec runs and restores the previous value when the
  exec ends, also after an abend. A program that an exec calls reaches a
  variable routine through it, with the calling convention of IBM's variable
  access routine `IRXEXCOM`: it fetches, sets and drops variables of the
  running exec, direct and symbolic, and walks all variables with `N`
  (#602).
- The environment blocks of running execs form a chain. A request for an exec
  that is not the newest one (a nested exec has ended, or an abend happened
  inside it) is routed to the exec it is meant for. A request while no exec
  runs returns -1 (#609).

### Changed

- Under TSO, an attention (PA1) during a running exec now ends the exec as
  `HALT`: `SIGNAL ON HALT` catches it, otherwise the exec ends with "Program
  interrupted". `ECTENVBK` is restored. An attention while the exec waits
  inside a host command (a TSO command, an ISPF `DISPLAY`) is not handled by
  BREXX/370; that command decides (#610).
- Three load modules have new names, because the prefix `IRX` belongs to the
  IBM interface for REXX: `IRXVTOC` is now `BRXVTOC`, `IRXVSMIO` is
  `BRXVSMIO` and `IRXVSMTR` is `BRXVSMTR`. There is no alias. A job or a
  command of your own that names an old module must name the new one. The
  external symbol `IRXSTAM` of the program `BREXX` is now `BRXSTAM` (#608).
- Release 3.1.0 is the SMP function `TBRX310`. It replaces release 3.0.0 in
  one step and no longer names the usermod `MS00100` as a prerequisite, so
  it installs on a system without that usermod, for example MVS/CE. The User's
  Guide describes three ways to put `BREXX.LINKLIB` into the link list; the
  usermod is one of them (#586).
- `scripts/smpinstall.py install --tgtvol` and `--dlbvol` accept the
  allocation job that `mbt package` generates, including a `COND` operand on
  the `EXEC` statement (#598). `smpinstall.py restore` cuts the accept job at
  its last `SMPCNTL`, so that `RESTORE` runs in the step that has the data-set
  statements it needs (#616).
- `ZMG0001.xmit` is the same file on every build from the same sources: the
  XMIT statistics carry a fixed date (#580).
- The build follows the 3.0 series of the build tool (`mbt`) instead of a
  release candidate (#584).
- The regression suite (`mbt run mvstest`) fails a step in which BREXX/370
  caught an abend (message `BRX0003E`), unless the test declares the abend
  with `MVSTEST ABEND=Sxxx` in its source. It also fails a step whose
  declared abend was not caught, and a step whose output cannot be read.
  Before, the return code alone decided: the return code of a TSO step is
  that of its last command, so a caught abend could end the step with return
  code 0 and count as passed (#607).
- The manuals are published on Read the Docs. `latest`, `stable` (release
  3.0.0) and `v3.0.0` show the three books (#576).

### Documentation

- `internals/architecture.md`: the word at `ENVBLOCK+X'138'` is the owner
  word of the variable routine's chunks. It holds the task (TCB) that got the
  chunks anchored at `ENVBLOCK+X'134'`. It lives in the environment block and
  not in a chunk, because the chunks go with their task and reading a freed
  one abends (S0C4-11). BREXX/370 keeps both words zero and does not touch
  them (#620).
- User's Guide: the source of the usermod `MS00100` for MVS/CE, and the form
  `BREXX.LINKLIB(******)` for the link list (#578).
- User's Guide: the upgrade from release 3.0.0 describes both cases, 3.0.0
  accepted and 3.0.0 applied and not accepted, with the catalog that holds
  `BREXX.LINKLIB` after the last `DEFINE` (#597).
- User's Guide: what a batch step that runs BREXX/370 needs: an explicit
  `REGION` (8192K recommended), the symptoms of the default region on TK5
  and MVS/CE (`U0801`, `S106`, and a `S322` without output from the build
  V2R5M3 that ships with TK5 before Update 6), and a complete example job (#636).
- Library and Samples: how a line command is entered in an `FMTLIST` list
  such as the one of `JESQMENU`: type it into the line number field and
  blank the rest of the field with Erase EOF (#579).

### Fixed

- A number with digits after the decimal point is no longer slower to read
  than in BREXX/370 V2R5M3. Since 3.0.0 the interpreter formed the scale
  factor of such a number (`10**-n`) with the C library's `pow()`, which calls
  `log()` for a range check, and a loop that reads many numbers ran about
  20 % slower than in V2R5M3. The scale factor is now formed by repeated
  squaring, which gives the same bits `pow()` gave: no numeric literal
  changes its value. Numbers down to `1E-78` are still read as before (#611).
- An exec that runs out of memory under `PRIVILEGE('ON')` ends with error 60
  and return code 60, as it does without privilege. Release 3.0.0 ended the
  step with abend S40D and no return code, and the initiator was drained. A
  privileged allocation is now refused while less than 64 KB of the private
  area is free (#566).
- A literal from `1E75` up to about `7.2E75` is a number. Release 3.0.0
  refused it, so `pow(2,251.99) / 1E75` ended in error 41; it gives
  7.18701592828511 now, and `DATATYPE('1E75','N')` is 1. A literal above the
  limit of the long float is still not a number (#483).
- `COSH(x)` and `SINH(x)` give a result for |x| up to 175.36. Between 174.67
  and 175.36 release 3.0.0 ended in error 42, although the result is
  representable. Above 175.36 the result is error 42. The `//` operator
  returned a wrong remainder for a large quotient: a quotient of `1E15` or
  more is error 42 now, and between `1E13` and `1E15` the remainder has the
  right sign (`1E15 // 7` was -1). A division that was exact at a quotient of
  `1E15` or more, such as `1E20 // 10`, is error 42 as well (#460).
- `MNORMALISE` and `MPROPERTY` end with error 42 instead of abend S0CC when
  the mean, the variance or a squared sum of elements near the limit of the
  long float overflows (#472).
- The job `ZMG01CK` of the library `USERMOD.ZMG0001` no longer says that
  ZMG0003 must not be installed. ZMG0003 is the usermod that gives
  `IKJCT441` a REXX path; it does not change `EXEC` and may be installed
  beside ZMG0001. Only ZMG0002 (the TSO integration of REKX/370) excludes
  ZMG0001. The `ZMG01CK` of release 3.0.0 is wrong about ZMG0003 in the
  same way. The User's Guide says so in "Upgrading from Release 3.0.0" (#622).
