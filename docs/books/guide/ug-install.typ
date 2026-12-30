#import "../bookmaster/bookmaster.typ": *

= Installing BREXX/370 <ug-install>

#idx("installation")
This chapter describes how BREXX/370 is installed on MVS 3.8j and how TSO is
set up to use it. Release 3.1.4 is installed with SMP, the System Modification
Program of MVS 3.8j, which keeps a record of what was installed and can
replace it with a later release in one step. The installation by hand that
earlier releases used is described as well, because the installations of
TK5 (before Update 6) and MVS/CE before 3.1.0 were made that way and an upgrade
has to deal with them.

== Before You Start <ug-install-pre>

#idx("TK4-")#idx("TK5")#idx("MVS/CE")
BREXX/370 is developed and tested on the MVS 3.8j distributions TK4-, TK5
and MVS/CE, and runs on others that keep to the same system level. TK5 and
MVS/CE come with an earlier BREXX/370 release installed.

#idx("MVS/CE", "releases")
*The MVS/CE releases differ.* MVS/CE 3.1.0 and later come with BREXX/370 3.1.0
installed with SMP, with the usermod #cmd("MS00100"), with
#cmd("BREXX.LINKLIB") in the link list and with the TSO integration ZMG0001.
Before 3.1.0, MVS/CE installed BREXX/370 by hand\; MVS/CE 3.0.0 comes with
V2R5M3 and without the other three. Where this chapter says something about
MVS/CE that holds for one of the two only, it names the release.

Check these points first:

- *A test system.* Install a new release on a copy of your system first. A
  Hercules system is a directory; copying it is enough.
- *Region size.* BREXX/370 itself asks for #cmd("REGION=8192K")\; the SMP
  installation jobs ask for #cmd("REGION=4096K"). A system that answers
  #cmd("REGION UNAVAILABLE, ERROR CODE=20") accepts 4 or 6 MB: change the
  #cmd("REGION") parameter of the job. TK4-, TK5 and MVS/CE accept 8 MB.
- *The BREXX alias.* The BREXX data sets are cataloged under the high-level
  qualifier #cmd("BREXX"). Define it as an alias of a user catalog, so that
  they are not cataloged in the master catalog:
  ```
  //ADDBREXX EXEC PGM=IDCAMS
  //SYSPRINT DD SYSOUT=*
  //SYSIN    DD *
    DEFINE ALIAS (NAME(BREXX) RELATE(your.user.catalog))
  ```
  #cmd("LISTCAT ENTRIES('BREXX') ALL") shows whether it exists. TK5 has it.
- *#cmd("NOTIFY=&SYSUID").* The sample jobs in #cmd("BREXX.JCL") carry it
  on the job card; the SMP jobs do not. A system
  without the usermod that resolves #cmd("&SYSUID") at submit time
  (ZP60034, applied in TK5 and MVS/CE) needs your user ID there instead.

#idx("full-screen environment")
BREXX/370 works in the TSO full-screen environments RFE and REVIEW, RPF and
the ISPF of Wally McLaughlin.

#idx("ISPF", "dialog variables")#idx("VPUT")#idx("VGET")#idx("ZP60038")
*ISPF dialog variables.* An exec that hands variables to ISPF or reads them
back (#cmd("VPUT"), #cmd("VGET"), and a #cmd("DISPLAY") of a panel that shows
or fills variables) needs the current version of the PTF #cmd("ZP60038"). Rob
Prins publishes it at
#cmd("https://prince-webdesign.nl/images/downloads/zp60038.zip")
(SHA-256 #cmd("d0120eaf75f992a17629b6c7bcb428b8ad5376672df8a4e225cea01bd655b626")
as of 2026-11-06; the address carries no version, so compare the sum of your
download). Installing it is described in the package. It is not part of the
package #cmd("TBRX314"), and BREXX/370 does not check whether it is installed.

== Installing with SMP <ug-install-smp>

#idx("SMP", "installation")#idx("TBRX314")
#note[*What has been run.* The package of release 3.1.0 (#cmd("TBRX310")) was
installed with the steps of this chapter in five systems, and after each step
the member lists (step 4) and the #cmd("LIST") output were read back, not
only the condition codes:

- *A clean TK5 system* (the package alone, with #cmd("TGTVOL=TK5RES") and
  #cmd("DLBVOL=TK5DLB")): installation job and accept job ended with
  condition code 0. Before the accept, the installation job was submitted a
  second time, the function was taken out with #cmd("RESTORE"), the accept job
  was submitted while the function was not applied (the #cmd("GUARD") refused
  it), and the installation job was run again and then accepted. All of this
  ended as steps 3 and 10 describe.
- *A clean MVS/CE system* (allocation job with the default volumes):
  installation job and accept job ended with condition code 0, and the
  installation ran through without the usermod #cmd("MS00100"), which MVS/CE
  did not have before 3.1.0, and without a message about a missing requisite
  (#cmd("HMA3022"), #cmd("HMA3590")). With the #cmd("VOLUME") lines
  of the installation job in effect (step 3) every #cmd("RECEIVE") found its
  data set.
- *TK5 over an accepted release 3.0.0* and *over a release 3.0.0 that was
  applied and not accepted*, and *MVS/CE over an accepted release 3.0.0*,
  in a system that had #cmd("MS00100") and release 3.0.0 installed first.

The test runs carried the version in the file names of their own build; the
names in this chapter are those of the release. Of the ten steps, the runs covered steps 1 to 4, step 9 (with a
#cmd("STEPLIB"), not through the link list) and step 10. The link list
entries of step 5 (_Putting BREXX.LINKLIB into the Link List_) and the TSO
setup of step 8 were run with the packages of release 3.0 and are marked so
where they come up. *Not run:* the procedures of step 6 and the FACILITY
profiles of step 7, in any release; the #cmd("VOLUME") lines of step 3 on TK5
(the job ran without them there); and the path in which the function is never
accepted and the staging libraries are deleted by hand (step 10).

*Release 3.1.4.* The package of release 3.1.4 (#cmd("TBRX314")) was built
from its sources with CC/370 1.6.6 and installed in these ways, each time on a
system started for the run and discarded after it:

- on TK5 Update 6, directly over release 3.1.0 *accepted*, as TK5 Update 6
  comes;
- on TK5 Update 6, over release 3.1.3, over release 3.1.2 and over release
  3.1.1, each *accepted*, which itself had replaced the release 3.1.0 of TK5
  Update 6;
- on TK5 Update 6, over release 3.1.2 *applied and not accepted*;
- on MVS/CE 4.1.2, which comes with release 3.1.0 *accepted*, over that
  release and over release 3.1.3 *accepted*;
- on MVS/CE 3.0.0, which has no release of version 3, a first installation
  (allocation job with the default volumes): allocation job, installation job
  and accept job ended with condition code 0.

In all of them the installation job and the accept job ran. The condition code
of every step and the messages of the apply and the accept were read, the
#cmd("LIST") output of both zones after the apply and after the accept, the
members of the libraries, the version line (step 9) in a batch job with a
#cmd("STEPLIB"), and #cmd("RX $VERSION") under the terminal monitor program. In
the runs on TK5 over releases 3.1.0 and 3.1.3, on MVS/CE 4.1.2 directly over
release 3.1.0 and on MVS/CE 3.0.0, #cmd("RX $VERSION") ran in a batch step
without TSO as well (@ug-run).

*The link list after an upgrade.* With the modules of this package, a batch
step without a #cmd("STEPLIB") ran release 3.1.4 without an IPL after each of
the upgrades on TK5 Update 6 named above and after the upgrade directly over
release 3.1.0 on MVS/CE 4.1.2. On MVS/CE 4.1.2 the path 3.1.0, 3.1.3, 3.1.4
ended with abend S106, and with #cmd("BREXX.LINKLIB") compressed before the
installation job it ran (@ug-install-upgrade). The other MVS/CE runs named in
this chapter, those of releases 3.0 to 3.1.3, were made on MVS/CE 3.0.0.

*The usermod ZMG0001* stayed applied in the upgrades on TK5 Update 6 and in the
one over release 3.1.3 on MVS/CE 4.1.2. Afterwards #cmd("%$VERSION") and
#cmd("$VERSION"), entered under the terminal monitor program, ran the exec with
release 3.1.4.

#cmd("RESTORE") of the function (step 10) was run after the first installation
on MVS/CE: it ended with condition code 0, and the installation job and the
accept job ran again afterwards. On TK5 Update 6 it was run after the upgrades
over release 3.1.0 accepted, over release 3.1.3 accepted and over release 3.1.2
applied and not accepted: SMP refused it each time with condition code 12.

*Not run with release 3.1.4:* a clean installation on TK5, and with it the
allocation job with the volumes of TK5 (step 1); an upgrade over a release
3.1.3, 3.1.1 or 3.1.0 that is applied and not accepted; #cmd("RESTORE") after
an upgrade on MVS/CE; the link list entries of step 5 with an IPL; putting back
a copy of a system after an upgrade; and a system with release 3.0.0, which
installs release 3.1.0 first.

*Release 3.1.3.* The package of release 3.1.3 (#cmd("TBRX313")) was
installed on TK5 over release 3.1.2 (accepted, and applied but not accepted),
over release 3.1.1 and over release 3.1.0 (both accepted), and on a clean
MVS/CE system without the usermod #cmd("MS00100"). #cmd("RESTORE") was run on
MVS/CE after the first installation, with condition code 0, and on TK5 after
two of the upgrades, with condition code 12. Where this chapter names a run of
release 3.1.3, it is one of these.

*Release 3.1.2.* The package of release 3.1.2 (#cmd("TBRX312")) was
installed on TK5 in five states: over release 3.1.1 and over release 3.1.0,
each accepted and applied but not accepted, and on a clean system (with the
allocation job, #cmd("TGTVOL=TK5RES") and #cmd("DLBVOL=TK5DLB")). Where this
chapter names a run of release 3.1.2, it is one of these. *Not run with
release 3.1.2:* MVS/CE, #cmd("RESTORE") of the function and a system with
release 3.0.0.]

TK5 Update 6 comes with BREXX/370 3.1.0 installed: #cmd("BREXX.LINKLIB") is
in #cmd("LNKLST00") before #cmd("SYS2.LINKLIB"), and the old BREXX modules
are gone from #cmd("SYS2.LINKLIB"). You install release 3.1.4 yourself over
it, on another system, or when you go over from V2R5M3 on your own. A
system with release 3.1.3, 3.1.2, 3.1.1 or 3.1.0 installed upgrades with one
step (_Upgrading from Release 3.1.1 to 3.1.3_ and _Upgrading from Release
3.1.0_ below); a
system with release 3.0.0 installs release 3.1.0 first (_A System with Release
3.0.0_ below).

Release 3.1.4 is the SMP function #cmd("TBRX314"). It deletes #cmd("TBRX313"),
#cmd("TBRX312"), #cmd("TBRX311") and #cmd("TBRX310"), the functions of
releases 3.1.3, 3.1.2, 3.1.1 and 3.1.0, and names no requisite. It deletes nothing else: a system that still has release
3.0.0 installs release 3.1.0 first (_A System with Release 3.0.0_
below). The SYSMOD carries:

- the load modules in #cmd("BREXX.LINKLIB"): #cmd("BREXX") with its aliases
  #cmd("REXX") and #cmd("RX"), and #cmd("BRXVTOC"), #cmd("BRXVSMIO") and
  #cmd("BRXVSMTR")\;
- the function library as #cmd("BREXX.RXLIB") and the samples as
  #cmd("BREXX.SAMPLIB"), as macro elements, so that all 80 columns of a
  member survive.

The package is a set of files, all named after the version, for example
#cmd("brexx370-3.1.4-alloc.jcl"):

- #cmd("alloc.jcl") and #cmd("inst.jcl"), the allocation job and the
  installation job, and a third job, the accept job. The SYSMOD itself is
  part of the installation job, as plain text.
- #cmd("load.xmit"), #cmd("rxlib.xmit") and #cmd("rxsamp.xmit"), TSO
  TRANSMIT files with the load modules, the function library and the
  samples. The installation job unpacks them into staging libraries
  (#cmd("BREXX.BRXLOAD"), #cmd("BREXX.TRXLIB"), #cmd("BREXX.TSAMPLIB")),
  from which SMP takes them. The accept job deletes the staging libraries.
- #cmd("cmdlib.xmit"), #cmd("jcl.xmit") and #cmd("proclib.xmit"), TSO
  TRANSMIT files with the TSO commands, the jobs and the procedures. They
  become the plain data sets #cmd("BREXX.CMDLIB"), #cmd("BREXX.JCL") and
  #cmd("BREXX.PROCLIB")\; they are not under SMP's control.

#note[*Planned for release 3.2.0* (brexx370\#665): the package no longer
installs #cmd("BREXX.PROCLIB"), #cmd("BREXX.CMDLIB") and #cmd("BREXX.JCL"),
only data sets that SMP manages. Release 3.1.4 still installs all three.
What takes their place: a job runs an exec without the procedures
#cmd("RXTSO") and #cmd("RXBATCH") (@ug-run-tsobatch, @ug-run-batch). The
TSO commands of #cmd("BREXX.CMDLIB") only start an exec, which ZMG0001 does
directly (@ug-install-zmg), and without ZMG0001 #cmd("RX") #var("name") does.
Of the jobs of #cmd("BREXX.JCL"), the issue names those that move to
#cmd("BREXX.SAMPLIB") and those that go.]

The release page of each version carries the package.

The data set names carry no version, so that an upgrade changes no
allocation. BREXX/370 needs no APF authorization: the load
library is not authorized and the installation does not add it to the APF
list.

#idx("MS00100")#idx("prerequisite")
*The usermod MS00100 is not a prerequisite.* #cmd("TBRX314") names no
requisite, and SMP installs it on a system without #cmd("MS00100"). Release
3.0.0 named it as a requisite (#cmd("REQ")); releases 3.1.0 to 3.1.4
do not. The
usermod serves one purpose only: it is one of three ways to make the link
list find #cmd("BREXX.LINKLIB") (step 5, @ug-install-linklist).

+ Run the allocation job (job #cmd("BREXXALC")) once. It allocates the
  target libraries #cmd("BREXX.LINKLIB"), #cmd("BREXX.RXLIB") and
  #cmd("BREXX.SAMPLIB") and the distribution libraries #cmd("BREXX.ARXLINK"),
  #cmd("BREXX.ARXLIB") and #cmd("BREXX.ARXSAMP"). It has no #cmd("DELETE")
  step on purpose: after the accept, the distribution libraries hold the
  accepted copy, and scratching them would leave SMP reporting an accepted
  function with empty libraries behind it. *Skip this job when you install
  over release 3.1.3, 3.1.2, 3.1.1 or 3.1.0*; the data sets exist (_Upgrading
  from Release 3.1.1 to 3.1.3_ and _Upgrading from Release 3.1.0_ below). If you submit it anyway, its step #cmd("CHECK") lists the
  libraries and ends with condition code 8, and #cmd("ALLOC") does not run.
  The job is an in-stream
  procedure, #cmd("SMPALLOC"), called by the step #cmd("ALLOC"). Its two
  symbolic parameters name the volumes: #cmd("TGTVOL") for the target
  libraries and #cmd("DLBVOL") for the distribution libraries. Every library
  is allocated on one of them. The defaults are the volumes of MVS/CE,
  #cmd("MVSRES") and #cmd("SMP000"). *On TK5, set*
  #cmd("TGTVOL=TK5RES") *and* #cmd("DLBVOL=TK5DLB"), on the
  #cmd("PROC") statement or on the #cmd("EXEC") statement. On the
  #cmd("EXEC") statement, add the two operands and keep the rest of the line:
  #cmd("//ALLOC EXEC SMPALLOC,COND=(0,NE,CHECK),TGTVOL=TK5RES,DLBVOL=TK5DLB").
  The operand #cmd("COND=(0,NE,CHECK)") is what keeps #cmd("ALLOC") from
  running when #cmd("CHECK") has found the libraries. A volume that
  the system does not have does not fail the job, it holds it: the console
  shows #cmd("IEF238D"). Reply #cmd("R 00,CANCEL"), correct the volume and
  submit the job again.
+ Upload the six #cmd("xmit") files to MVS in binary, to sequential data sets
  with #cmd("RECFM=FB") and #cmd("LRECL=80"). The names are up to you.
+ In the installation job (#cmd("BREXXINS")), replace every
  #cmd("CHANGE.ME.") name with the data set names you used, and adapt the
  job card. Each #cmd("RECEIVE") has a #cmd("VOLUME") line in comment marks.
  If a #cmd("RECEIVE") does not find the uploaded data set (the data set is
  not cataloged, say), take the comment marks off its line and name the
  volume of the data set. The job ran on MVS/CE and on TK5 without these
  lines, and on MVS/CE with them. Submit
  the job. Its steps delete the
  data sets the six files are unpacked into (#cmd("DELOLD")), unpack the six
  files, receive the function (#cmd("RECV")), check the apply
  (#cmd("APPLYCHK")) and apply it. #cmd("RECV") runs only if the last
  unpacking step, #cmd("RECV6"), ended with condition code 0.
  #cmd("APPLYCHK") and #cmd("APPLY") name #cmd("RECV6") as well as the SMP
  steps before them, because JCL makes no #cmd("COND") test against a step
  that was bypassed: a step that named only #cmd("RECV") would run behind a
  #cmd("RECV") that #cmd("RECV6") had bypassed. The steps #cmd("RECV1") to
  #cmd("RECV5") have no test, and no later step names them. The excerpt
  below shows the three cards, as releases 3.1.2 to 3.1.4 have them. In the job of release 3.1.1,
  #cmd("APPLYCHK") and #cmd("APPLY") do not name #cmd("RECV6"), so they run
  behind a failed #cmd("RECV6"). On a system
  that has no release of version 3 installed the whole job ends with
  condition code 0. Over an accepted release 3.1.3, 3.1.2, 3.1.1 or 3.1.0 it
  ends with condition code 4, and over one that is applied and not accepted
  the run over release 3.1.2 ended with condition code 0, as
  described under _Upgrading from Release 3.1.1 to 3.1.3_ and
  _Upgrading from Release 3.1.0_. The job does not accept the function and does
  not delete the staging libraries: the accept is the last step of this
  chapter (step 10), and you take it after you have tried the installation.
  #cmd("DELOLD") deletes #cmd("BREXX.CMDLIB"), #cmd("BREXX.JCL") and
  #cmd("BREXX.PROCLIB") of an earlier installation, so that the unpacking can
  run again: copy what you changed in them before you submit the job.

  ```
  //RECV    EXEC SMPREC,COND=(0,NE,RECV6)
  ...
  //APPLYCHK EXEC SMPAPP,COND=((0,NE,RECV6),(0,NE,RECV.HMASMP))
  ...
  //APPLY   EXEC SMPAPP,COND=((0,NE,RECV6),(0,NE,RECV.HMASMP),
  //             (0,NE,APPLYCHK.HMASMP))
  ```

  *The job cannot simply be submitted a second time.* The function is then
  received already: the #cmd("RECEIVE") ends with condition code 8 and
  #cmd("HMA3862 ** SYSMOD TBRX314 ALREADY RECEIVED"), the apply check and the
  apply do not run, and the job ends with condition code 8. After a *first
  installation* you can run the job again: take the function out with
  #cmd("RESTORE") (see the end of step 10), then submit the installation job.
  That sequence ended with condition code 0, and the function was accepted
  afterwards; a #cmd("REJECT") was not needed. After an upgrade SMP refuses
  the #cmd("RESTORE") (step 10).
+ *Check the result by listing the target libraries*, not by the condition
  codes. SMP can end every step with condition code 0 and still copy
  nothing, when another function owns a module of the same name. The load
  module #cmd("BREXX") with its aliases #cmd("REXX") and #cmd("RX") must be
  in #cmd("BREXX.LINKLIB"), and #cmd("LIST CDS SYSMOD(TBRX314)") must show
  the status #cmd("REC APP") (it becomes #cmd("REC APP ACC") with the accept,
  step 10). #cmd("LIST CDS MOD(BREXX,BRXVTOC,BRXVSMIO,BRXVSMTR)") shows the
  four modules with the aliases #cmd("REXX") and #cmd("RX") of #cmd("BREXX").
  The same stanza lists every member of the function library and of the
  samples as a macro element (#cmd("MAC")). #cmd("LIST CDS
  SYSMOD(TBRX313)"), #cmd("LIST CDS SYSMOD(TBRX312)"), #cmd("LIST CDS
  SYSMOD(TBRX311)") and #cmd("LIST CDS SYSMOD(TBRX310)") show the four
  functions that #cmd("TBRX314") deletes (the entry of #cmd("TBRX314") names
  them after #cmd("DELETE VER(001)")). Each
  shows #cmd("TYPE = FUNCTION") and a #cmd("DELBY") line. In a clean system SMP
  creates the entries for functions it never had, as the runs of releases
  3.1.2 to 3.1.4 showed. With release 3.1.4 they name #cmd("TBRX314")\; the
  CDS has them as soon as the apply has ended, the ACDS after the accept. A
  function that an earlier
  upgrade deleted keeps the #cmd("DELBY") it got then
  (_Upgrading from Release 3.1.1 to 3.1.3_ below).
+ Make the load library known to the system. There are three ways, and
  @ug-install-linklist describes each with what was run: a link list entry
  with the volume serial (with the usermod #cmd("MS00100"), the recommended
  way), a link list entry through the master catalog, or a #cmd("STEPLIB").
  The two link list entries are read at IPL, so an IPL follows. The modules
  of V2R5M3 in #cmd("SYS2.LINKLIB") then stay behind #cmd("BREXX.LINKLIB") and
  are no longer found; remove them anyway, so that no second copy is left:
  #cmd("BREXX"), #cmd("REXX"), #cmd("RX"), #cmd("IRXVTOC"), #cmd("IRXVSMIO")
  and #cmd("IRXVSMTR") (_Upgrading an Installation_ in the Appendix). They are
  also in #cmd("BREXX.V2R5M3.LINKLIB"), so that the removal can be undone.

  The entry needs the function applied, not accepted. Make it, take the IPL
  and try BREXX/370 *before* you accept (step 10).
+ Make the procedures #cmd("RXTSO") and #cmd("RXBATCH") known to JES2. The
  installation job receives them into #cmd("BREXX.PROCLIB"), a plain data set
  that no job searches by itself. Copy the
  members into a procedure library of the system, for example
  #cmd("SYS2.PROCLIB"), where V2R5M3 put them. Without them, a job that
  calls #cmd("RXTSO") or #cmd("RXBATCH") ends with a JCL error for a
  procedure that is not found. Release 3.0 has no counterpart to the V2R5M3
  procedure #cmd("RX2ASM"). A copy that V2R5M3 left in #cmd("SYS2.PROCLIB")
  stays as it is, and nothing in release 3.0 uses it. MVS/CE 3.1.0 and later
  have the two procedures in #cmd("SYS2.PROCLIB") already, the same as those
  of release 3.1.4. From release 3.2.0 the
  procedures are no longer delivered (see the note under the package list);
  the steps of @ug-run-tsobatch and @ug-run-batch need none.
+ Give the users who need the privileged functions their FACILITY profiles
  (@ug-install-facility).
+ Set up TSO (@ug-install-tso) and, if you want #cmd("EXEC") to run REXX,
  apply the usermod ZMG0001 (@ug-install-zmg). MVS/CE 3.1.0 and later come
  with it. MVS/CE 3.0.0 has PTF UY16532 applied but not accepted: ZMG0001
  applies anyway, but accept the PTF first if you want to be able to remove
  the usermod again.
+ Try the installation: run an exec with #cmd("PGM=BREXX"), #cmd("PGM=REXX")
  and #cmd("PGM=RX") without a #cmd("STEPLIB"), and a few execs of your own.
  Give the step #cmd("REGION=8192K") (@ug-install-pre), as the procedures
  #cmd("RXBATCH") and #cmd("RXTSO") do.
  The version line (#cmd("PARSE VERSION")) has the form
  #cmd("BREXX/370 V3R1M4 (Mmm dd yyyy)"): the product, the version of release
  3.1.4 and the date of the build, with a blank in front of a one-digit
  day. #cmd("version()") returns #cmd("V3R1M4").
  In the runs of release 3.1.4
  the line was #cmd("BREXX/370 V3R1M4 (Dec 30 2026)"), the date of the test
  build. In the runs of release 3.1.3
  the line was #cmd("BREXX/370 V3R1M3 (Dec 26 2026)"), the date of the test
  build. In the runs of release 3.1.2
  the line was #cmd("BREXX/370 V3R1M2 (Dec 23 2026)"), the date of the test
  build. In the runs of release 3.1.1 the line was #cmd("BREXX/370 V3R1M1 (Dec 22 2026)"), the date of the test
  build, and the programs #cmd("BREXX"), #cmd("REXX") and #cmd("RX") returned
  the same. In the runs of release 3.1.0 it was
  #cmd("BREXX/370 V3R1M0 (Nov  5 2026)").
+ *Accept the function, only when you are satisfied.* Submit the accept job
  of the package. Its first step, #cmd("GUARD"), looks for #cmd("TBRX314") in
  the target zone. If it is not applied, the step ends with condition code 4
  and the job ends with condition code 8 in the step #cmd("NOTAPPL")\; the
  accept and the cleanup do not run, and nothing is accepted or scratched.
  Otherwise the job accepts #cmd("TBRX314") and, after that, deletes the
  staging libraries #cmd("BREXX.BRXLOAD"), #cmd("BREXX.TRXLIB") and
  #cmd("BREXX.TSAMPLIB"). Submit it only after a normal apply (the
  installation job ended with condition code 0, or, over an accepted
  release 3.1.3, 3.1.2, 3.1.1 or 3.1.0, with condition code 4 from #cmd("HMA2461")
  alone, @ug-install-upgrade, @ug-install-from310) and after the
  tests above:
  *there is no way back from the accept*. #cmd("RESTORE") works only after a
  first installation, and there only while the function is applied and not
  accepted. The job ends with condition
  code 0. The cleanup step runs only if the
  accept ended with condition code 0\; after a failed accept the
  staging libraries stay, and you can submit the job again. Afterwards
  #cmd("LIST CDS SYSMOD(TBRX314)") and #cmd("LIST ACDS SYSMOD(TBRX314)")
  show #cmd("REC APP ACC").

  *Taking the function out before the accept.* This works *only after a first
  installation*, not after an upgrade (see below). #cmd("RESTORE") needs the
  #cmd("HMASMP.") DD statements of the step #cmd("ACCEPT"). Make a copy of the
  accept job and change two things. In the step #cmd("ACCEPT"), the second
  #cmd("SMPCNTL") of the job and not the one of #cmd("GUARD"), replace the
  statement
  #cmd("ACCEPT S(TBRX314) DIS(WRITE) .") by

  ```
   RESTORE S(TBRX314) .
  ```

  and delete the #cmd("CLEANUP") step, which would scratch the staging
  libraries. Keep the job card, the steps #cmd("GUARD") and #cmd("NOTAPPL")
  and all DD statements of the step #cmd("ACCEPT")\; #cmd("GUARD") ends with
  condition code 0 while the function is applied. The
  #cmd("RESTORE") ended with condition code 0, and
  #cmd("LIST CDS SYSMOD(TBRX314)") then no longer found the function. The
  entries of the four functions that #cmd("TBRX314") deletes stay in the CDS,
  with their #cmd("DELBY = TBRX314"). Afterwards you can submit the
  installation job again (step 3). With releases 3.1.0 and 3.1.4, the accept
  job, submitted after the #cmd("RESTORE"), ended with condition code 8 in the
  step #cmd("NOTAPPL"), as above, and left the staging libraries in place. A
  #cmd("RESTORE") after a first installation can run for a long time: in a run
  with release 3.1.4 on MVS/CE 3.0.0, in a container, it took about ten
  minutes. Wait for the job to end. A #cmd("RESTORE") in a step
  without the DD statements, run with release 3.1.0, ended with condition
  code 12 and
  #cmd("HMA2832 ** RXLIB DDCARD MISSING FOR ELEMENT") with the element name
  and #cmd("IN SYSMOD TBRX310"), and the function kept the status
  #cmd("REC APP RES ERR").

  #note[*A defect* (brexx370\#650): the #cmd("RESTORE") takes the load
  modules out of #cmd("BREXX.LINKLIB") but leaves the aliases #cmd("REXX") and
  #cmd("RX") behind. They have no module until the installation job runs
  again.]

  #idx("HMA2452")#idx("RESTORE", "after an upgrade")
  *After an upgrade there is no #cmd("RESTORE").* Where the installation job
  replaced an earlier release, SMP refuses the statement, and the step
  ends with condition code 12:
  ```
  HMA2452 ** SYSMOD TBRX314 SELECTED FOR RESTORE DELETES SYSMODS
  HMA3703 ** RESTORE PROCESSING TERMINATED BECAUSE FUNCTION SYSMOD TBRX314 FAILED
  ```
  The refused #cmd("RESTORE") changes nothing: #cmd("TBRX314") stays
  #cmd("REC APP"), the libraries keep their members, and the accept job,
  submitted afterwards, ended with condition code 0.
  This was run with release 3.1.4 over releases 3.1.0 and 3.1.3 accepted and
  over release 3.1.2 applied and not accepted.

  *If you never accept*, or if you have restored and do not install again,
  the staging libraries stay. Delete them yourself with IDCAMS, with the
  statements that the end of the installation job lists:
  ```
   DELETE BREXX.BRXLOAD NONVSAM SCRATCH PURGE
   DELETE BREXX.TRXLIB NONVSAM SCRATCH PURGE
   DELETE BREXX.TSAMPLIB NONVSAM SCRATCH PURGE
  ```
  This path was not run in the tests.

#idx("BRXVTOC")
#cmd("BRXVTOC") runs as a TSO command, so it must be in the link list or in
the #cmd("STEPLIB") of the session; the other modules are loaded by the
interpreter.

=== Upgrading from Release 3.1.1 to 3.1.3 <ug-install-upgrade>

#idx("upgrade", "from 3.1.3")#idx("upgrade", "from 3.1.2")#idx("upgrade", "from 3.1.1")#idx("HMA2461")#idx("TBRX313")#idx("TBRX312")#idx("TBRX311")
Release 3.1.4 replaces release 3.1.3, 3.1.2 or 3.1.1 in one step:
#cmd("TBRX314") deletes #cmd("TBRX313"), #cmd("TBRX312") and #cmd("TBRX311").
The load modules have the same names (#cmd("BREXX") with its aliases
#cmd("REXX") and #cmd("RX"), #cmd("BRXVTOC"), #cmd("BRXVSMIO") and
#cmd("BRXVSMTR")), and the libraries have the same members. Over release
3.1.3, what changes are the corrections of release 3.1.4, which its release
page lists. One of them can need a change in an exec of your own:
#cmd("SET COLOR") of the full-screen environment no longer takes an
attribute away (_BREXX/370 Reference_, "The FSS Host Command Environment").
Over release 3.1.2, #cmd("EXECIO") changes as well (_BREXX/370 Reference_,
"The EXECIO Command"). Over release 3.1.1, the correction of release 3.1.2
comes with it too: integer products below -2147483648 are right. The upgrade
is the way from a release that SMP has recorded: #cmd("LIST CDS
SYSMOD(TBRX313)"), #cmd("LIST CDS SYSMOD(TBRX312)") or #cmd("LIST CDS
SYSMOD(TBRX311)") shows the function.
The upgrade to release 3.1.4 was run on TK5 over an *accepted* release 3.1.3,
3.1.2 and 3.1.1 and over a release 3.1.2 that was *applied and not accepted*,
and on MVS/CE 4.1.2 over an *accepted* release 3.1.3 (_What has been run_
above).

#idx("backup", "before an upgrade")
#note[*An upgrade has no way back through SMP*, not even before the accept:
SMP refuses the #cmd("RESTORE") (step 10). *Before you submit the installation
job*, save the system, or the volumes that hold the #cmd("BREXX.*") libraries
and the SMP data sets, copied together and at the same state. Putting such a
copy back has not been run.]

The upgrade differs from the installation above in these places:

+ *Save the system first*, as the note above says.
+ *Compress* #cmd("BREXX.LINKLIB"), as described below this list.
+ *Do not run the allocation job.* The libraries exist.
+ *The installation job ends with condition code 4* over an accepted release.
  #cmd("RECV") and #cmd("APPLYCHK") end with condition code 0, and
  #cmd("APPLY") with condition code 4 with one warning, after the message that
  the apply of #cmd("TBRX314") succeeded (#cmd("HMA2270")):
  ```
  HMA2270    APPLY PROCESSING SUCCESSFULLY COMPLETED FOR SYSMOD TBRX314
  HMA2461    SYSMOD TBRX313 NOT FOUND ON SMPSCDS LIBRARY
  HMA3680    SMPCDS IN STORAGE DIRECTORY SUCCESSFULLY REWRITTEN
  ```
  SMP names the function it deletes and does not find it on its backup data
  set. The other functions in the list of #cmd("TBRX314") are deleted entries
  or are not there, and SMP has no message for them. Another message at
  condition code 4, or a code of 8 or higher, is not the normal end: do not
  accept.

  *Over a release that is applied and not accepted* the job ended with
  condition code 0, and the listing had no #cmd("HMA2461"). This was run over
  release 3.1.2.
+ *The accept ends with condition code 0.* It accepts #cmd("TBRX314") and
  deletes the staging libraries, as step 10 describes.

#idx("compress", "BREXX.LINKLIB")#idx("S106", "after an upgrade")#idx("link list", "after an upgrade")#idx("IEA703I")
*Compress the load library first.* An upgrade writes the load modules behind
the members that are already in #cmd("BREXX.LINKLIB")\; a partitioned data set
does not reuse the old space. When the library is full, it takes a new extent.
This matters where the library is in the link list, as on TK5 Update 6, on
MVS/CE 3.1.0 and later, and on every system that was set up so in step 5: the
system reads the extents of the link list at IPL and does not see a new one.
From then on, a step that loads BREXX/370 through the link list ends with
abend S106, although the installation job ended as described:
```
IEA703I 106- F BRXVER   BREXX    MODULE ACCESSED BREXX
```
The reason code is F\; a region that is too small gives #cmd("S106-0C")
(@ug-run). Compress the library before you submit the installation job, while
no job or session runs BREXX/370:
```
//COMPRESS JOB (BREXX),'LINKLIB',CLASS=A,
//         MSGCLASS=H,MSGLEVEL=(1,1)
//COPY     EXEC PGM=IEBCOPY,REGION=4096K
//SYSPRINT DD SYSOUT=*
//SYSUT3   DD UNIT=SYSDA,SPACE=(CYL,(1,1))
//SYSUT4   DD UNIT=SYSDA,SPACE=(CYL,(1,1))
//LIB      DD DSN=BREXX.LINKLIB,DISP=OLD
//SYSIN    DD *
  COPY INDD=LIB,OUTDD=LIB
/*
//
```
What was run with the modules of release 3.1.4, each time without a
#cmd("STEPLIB") and without an IPL afterwards:

#tab(caption: [BREXX.LINKLIB in the upgrade to release 3.1.4])[
  #table(columns: (1.3in, 1.6in, 1.5in, 1fr),
    [System], [Way to release 3.1.4], [Library after the apply], [A step ran],
    [TK5 Update 6], [directly over 3.1.0], [65 % of one extent], [yes],
    [TK5 Update 6], [3.1.0, a later 3.1.x, compress, 3.1.4], [65 % of one extent], [yes],
    [TK5 Update 6], [3.1.0, 3.1.2, 3.1.4], [97 % of one extent], [yes],
    [MVS/CE 4.1.2], [directly over 3.1.0], [99 % of one extent], [yes],
    [MVS/CE 4.1.2], [3.1.0, 3.1.3, 3.1.4], [three extents], [no, S106],
    [MVS/CE 4.1.2], [3.1.0, 3.1.3, compress, 3.1.4], [99 % of one extent], [yes],
  )
]

The compress job ended with condition code 0 on TK5 Update 6 and on MVS/CE
4.1.2. On MVS/CE 4.1.2 the same job also put the system with three extents
right: after the compress, the step ran
release 3.1.4 again, without an IPL.

No IPL is needed only as long as no module of BREXX/370 is named in the resident
BLDL list, #cmd("SYS1.PARMLIB(IEABLDxx)"). A compress moves the members, and the
system fetches a module of that list from its old place: abend S106 until the
next IPL.

The apply lists the deletion of the elements of the old function and the copy
of the new ones. The messages
#cmd("HMA2240") (#cmd("SUCCESSFULLY DELETED LMOD") or
#cmd("SUCCESSFULLY DELETED MACRO"), with the name of the element),
#cmd("HMA2380") (#cmd("COPY SUCCESSFUL - MOD=")) and #cmd("HMA4090")
(#cmd("COPY SUCCESSFUL - MAC=")) come in these numbers:

#tab(caption: [Messages of the APPLY step by the release the system had])[
  #table(columns: (1.95in, 0.7in, 1.45in, 0.7in, 0.7in, 0.7in),
    [System before the upgrade], [APPLY], [#cmd("HMA2461")],
      [#cmd("HMA2240")], [#cmd("HMA2380")], [#cmd("HMA4090")],
    [release 3.1.3 accepted], [4], [one, for #cmd("TBRX313")], [236], [4], [232],
    [release 3.1.2 accepted], [4], [one, for #cmd("TBRX312")], [236], [4], [232],
    [release 3.1.2 applied, not accepted], [0], [none], [236], [4], [232],
    [release 3.1.1 accepted], [4], [one, for #cmd("TBRX311")], [236], [4], [232],
    [release 3.1.0 accepted], [4], [one, for #cmd("TBRX310")], [235], [4], [232],
  )
]

The #cmd("HMA2240") messages are the 4 load modules and one macro element for
each member of #cmd("BREXX.RXLIB") and #cmd("BREXX.SAMPLIB") of the old
release (236 over releases 3.1.3, 3.1.2 and 3.1.1, which have 112 and 120
members, and 235 over release 3.1.0, whose sample library has 119). The
#cmd("HMA4090") messages are the 112 and 120 members of release 3.1.4.

The steps, in order:

+ Make the copy of the system that the note above describes.
+ Compress #cmd("BREXX.LINKLIB"), as described above.
+ Upload the six #cmd("xmit") files and adapt the installation job (steps 2
  and 3 above). The job deletes and receives #cmd("BREXX.CMDLIB"),
  #cmd("BREXX.JCL") and #cmd("BREXX.PROCLIB") again: copy what you changed in
  them first.
+ Submit the installation job. It ends with condition code 4 over an accepted
  release and with 0 over one that is applied and not accepted, as described.
+ *Check the result by listing the libraries*, not by the condition codes.
  The members of the libraries are these:
  #tab(caption: [Members of the libraries of release 3.1.4])[
    #table(columns: (2in, 1fr),
      [Library], [Members],
      [#cmd("BREXX.LINKLIB"), #cmd("BREXX.ARXLINK")], [6 each],
      [#cmd("BREXX.RXLIB"), #cmd("BREXX.ARXLIB")], [112 each],
      [#cmd("BREXX.SAMPLIB"), #cmd("BREXX.ARXSAMP")], [120 each],
      [#cmd("BREXX.CMDLIB")], [10],
      [#cmd("BREXX.JCL")], [15],
      [#cmd("BREXX.PROCLIB")], [2],
    )
  ]
  The accept, not the apply, writes the distribution libraries
  (#cmd("BREXX.ARXLINK"), #cmd("BREXX.ARXLIB"), #cmd("BREXX.ARXSAMP")). The
  counts above are those after the accept.
  #cmd("LIST CDS SYSMOD(TBRX314)") shows #cmd("REC APP"), and
  #cmd("LIST CDS MOD(BREXX,BRXVTOC,BRXVSMIO,BRXVSMTR)") shows the four
  modules with #cmd("TBRX314") as #cmd("FMID") and #cmd("RMID").
+ Try BREXX/370 as in step 9. The link list entry of step 5, the procedures
  of step 6 and the TSO setup stay as they are: the library has the name
  and the volume it had. #cmd("PARSE VERSION") begins with
  #cmd("BREXX/370 V3R1M4"). Where the library is in the link list, try a step
  without a #cmd("STEPLIB") as well.
+ Submit the accept job. It ends with condition code 0.
+ Check again, in both zones. #cmd("LIST CDS SYSMOD(TBRX314)") and
  #cmd("LIST ACDS SYSMOD(TBRX314)") show #cmd("REC APP ACC") (in the ACDS
  also #cmd("RGN")), with #cmd("DELETE VER(001) = TBRX313 TBRX312 TBRX311
  TBRX310"). A deleted predecessor stays as an entry:
  #cmd("LIST CDS SYSMOD(TBRX313)") and #cmd("LIST ACDS SYSMOD(TBRX313)") show
  it with #cmd("TYPE = FUNCTION") and #cmd("DELBY = TBRX314"). An entry that
  has a #cmd("DELBY") keeps it: where release 3.1.3 had replaced release
  3.1.0, #cmd("TBRX312"), #cmd("TBRX311") and #cmd("TBRX310") stay
  #cmd("DELBY = TBRX313") in both zones.

#note[*The check job of the usermod library.* The TSO integration ZMG0001 has
its own library, #cmd("USERMOD.ZMG0001"), and the upgrade does not change it.
If you hold the library of an earlier release, use the job #cmd("ZMG01CK") of
the library of release 3.1.2 or later instead of its own. Only ZMG0002 (the TSO
integration of REKX/370) excludes ZMG0001. See @ug-install-zmg.]

=== Upgrading from Release 3.1.0 <ug-install-from310>

#idx("upgrade", "from 3.1.0")#idx("TBRX310")
#cmd("TBRX314") deletes #cmd("TBRX310") as well as #cmd("TBRX311"),
#cmd("TBRX312") and #cmd("TBRX313"), so that a system with release 3.1.0, the
release of TK5 Update 6, goes to release 3.1.4 in one step and needs no
release in between. TK5 Update 6 comes with release 3.1.0 applied and
accepted. The steps are those of
_Upgrading from Release 3.1.1 to 3.1.3_ above, with release 3.1.0 where that
section says release 3.1.3: save the system, compress #cmd("BREXX.LINKLIB"),
do not run the allocation job, submit the installation job, check the lists of
members, try BREXX/370, submit the accept job.
The upgrade to release 3.1.4 was run over an *accepted* release 3.1.0, on TK5
and on MVS/CE (_What has been run_ above); over one that is applied and not accepted it was not run with
release 3.1.4.
*There is no way back through SMP*, not even before the accept: SMP refuses
#cmd("RESTORE") with #cmd("HMA2452") and condition code 12 (step 10). Save the
system, or the volumes with the #cmd("BREXX.*") libraries and the SMP data
sets, *before* you submit the installation job.

#cmd("LIST CDS SYSMOD(TBRX310)") must show the function before you start:
the upgrade is the way from a release that SMP has recorded. Three things
differ from the upgrade over release 3.1.3:

- #cmd("TBRX311"), #cmd("TBRX312") and #cmd("TBRX313") are not installed in such a system, and
  *SMP has no message for them*. Over release 3.1.0 accepted, #cmd("APPLY")
  ends with condition code 4 with exactly one #cmd("HMA2461"), for
  #cmd("TBRX310"):
  ```
  HMA2461    SYSMOD TBRX310 NOT FOUND ON SMPSCDS LIBRARY
  ```
  The numbers of the other messages of the apply are in the table under
  _Upgrading from Release 3.1.1 to 3.1.3_ above. The accept ends with
  condition code 0.
- #cmd("BREXX.SAMPLIB") has 119 members before the upgrade and 120 after it:
  the new member is #cmd("$$CREKEY"), which release 3.1.1 brought. The other
  libraries have the numbers of the table of step 3 before and after. Over
  an accepted release 3.1.0, #cmd("BREXX.ARXSAMP") has 119 members until the
  accept.
- #cmd("TBRX310"), #cmd("TBRX311"), #cmd("TBRX312") and #cmd("TBRX313") all
  end with #cmd("DELBY = TBRX314"), the last three although they were never
  installed.
  The CDS shows it as soon as the apply has ended. The ACDS shows it after the
  accept: until then its entry of #cmd("TBRX310") reads
  #cmd("REC APP ACC RGN"), and it has no entry for #cmd("TBRX311"),
  #cmd("TBRX312") and #cmd("TBRX313").

=== A System with Release 3.0.0 <ug-install-from300>

#idx("upgrade", "from 3.0.0")#idx("TBRX300")
#cmd("TBRX314") deletes neither #cmd("TBRX300") nor anything older. A system
that still has release 3.0.0 (#cmd("TBRX300")) installs release 3.1.0 first
(_BREXX/370 User's Guide_, Second Edition, ML03-0001-2, on the release page
of 3.1.0): #cmd("TBRX310") deletes #cmd("TBRX300"). It then installs release
3.1.4 as _Upgrading from Release 3.1.0_ describes. Release 3.1.0 renames three
load modules (@ug-migrate-renamed): a job or a command that runs one of the
old names needs the new one.

Both installation jobs write load modules into #cmd("BREXX.LINKLIB"). Compress
the library before each of the two, that of release 3.1.0 too, as
_Upgrading from Release 3.1.1 to 3.1.3_ above describes.

== Putting BREXX.LINKLIB into the Link List <ug-install-linklist>

#idx("link list")#idx("LNKLST00")#idx("STEPLIB")#idx("IEA327I")
A job finds the program #cmd("BREXX") without a #cmd("STEPLIB") only if the
library that holds it is in the link list. The link list is the member
#cmd("SYS1.PARMLIB(LNKLST00)"), and the system reads it at IPL. The jobs of
the package do not edit it. There are three ways to make the system find
#cmd("BREXX.LINKLIB"):

#tab(caption: [Three ways to find BREXX.LINKLIB])[
  #table(columns: (1.35in, 1.65in, 1.5in, 1fr),
    [Way], [Entry in #cmd("LNKLST00")], [Needs], [Changes],
    [1. With #cmd("MS00100") (recommended)],
      [#cmd("BREXX.LINKLIB(volser),") or #cmd("BREXX.LINKLIB(******),")],
      [the usermod #cmd("MS00100"), an IPL],
      [no catalog change],
    [2. Through the master catalog],
      [#cmd("BREXX.LINKLIB,")],
      [an entry of the library in the master catalog, an IPL],
      [on MVS/CE: the alias #cmd("BREXX") goes],
    [3. A #cmd("STEPLIB")],
      [none],
      [a #cmd("STEPLIB") statement in each job that runs BREXX/370],
      [nothing in the system, no IPL],
  )
]

Way 1 is the recommended way. It leaves the catalogs as they are and needs
one IPL.

#note[*What has been run.* Way 1 was run on MVS/CE and on TK5. Ways 2 and 3
were run on MVS/CE 3.0.0 only, in a clean system with the modules of release 3.0 in
#cmd("BREXX.LINKLIB") on the volume #cmd("WORK00") and BREXX/370 V2R5M3 in
#cmd("SYS2.LINKLIB"). Ways 2 and 3 end with a list of what was not run.]

*Control.* Before any change, a step with #cmd("PGM=BREXX"),
#cmd("PGM=REXX") or #cmd("PGM=RX") and no #cmd("STEPLIB") ran V2R5M3, the
copy in #cmd("SYS2.LINKLIB"). The same step with a #cmd("STEPLIB") for
#cmd("BREXX.LINKLIB") ran release 3.0. This job prints the version; it is the
test for all three ways:

```
//BRXVER   JOB (1),'VERSION',CLASS=A,MSGCLASS=H,NOTIFY=&SYSUID
//BREXX    EXEC PGM=BREXX,REGION=8192K,PARM='RXRUN'
//STDIN    DD DUMMY
//STDOUT   DD SYSOUT=*
//STDERR   DD SYSOUT=*
//RXRUN    DD *
say 'VERSION' version()
/*
```

Without a #cmd("STEPLIB") the step printed #cmd("VERSION V2R5M3"). With a
#cmd("STEPLIB") for #cmd("BREXX.LINKLIB") it printed the version of release
3.0. Run the same step with #cmd("PGM=REXX") and #cmd("PGM=RX") as well.
With release 3.1.0 installed and the #cmd("STEPLIB") in place, the step
printed #cmd("VERSION V3R1M0") for all three program names, on TK5 and on
MVS/CE. Release 3.1.1 prints #cmd("VERSION V3R1M1"), release 3.1.2
#cmd("VERSION V3R1M2"), release 3.1.3 #cmd("VERSION V3R1M3") and release
3.1.4 #cmd("VERSION V3R1M4").

*Rules for a link list entry (ways 1 and 2).*

- Put the entry *before* #cmd("SYS2.LINKLIB"). In the run of way 2 it stood
  between #cmd("SYS1.LINKLIB") and #cmd("SYS2.LINKLIB"). The first
  library that holds a module name wins, and V2R5M3 is in
  #cmd("SYS2.LINKLIB"). An entry behind it was not run.
- Copy the member #cmd("LNKLST00") first. The run of way 2 did, to
  #cmd("SYS1.PARMLIB(LNKLSTOR)").
- An entry that the IPL does not find is answered with
  #cmd("IEA327I LINK LIBRARY DATA SETS NOT FOUND") and the name of the entry.
  The system then comes up without the library, and the control job runs
  V2R5M3. A volume that is not online at IPL is answered with
  #cmd("IEA317A SPECIFY UNIT FOR BREXX.LINKLIB ON volser OR CANCEL"). In the
  run, the console gave an empty reply, #cmd("IEA327I") followed at once and
  the system came up.

=== Way 1: With the Usermod MS00100 <ug-install-linklist-ms>

#idx("MS00100")#idx("IEAVNP03")
#cmd("MS00100") changes #cmd("IEAVNP03"), the module that reads the link list
at IPL. With it, the entry can name the volume of the library, as
#cmd("BREXX.LINKLIB(MVSRES)"), and the system finds the library there,
and not through the catalogs. Without it, an entry of this form is not found and
the IPL answers #cmd("IEA327I").

- *TK5* has #cmd("MS00100"): #cmd("LIST CDS SYSMOD(MS00100)") shows a usermod
  with the status #cmd("REC APP"). Nothing is to be done. TK5 also holds the
  usermod as the member #cmd("SYS1.SMPPTS(MS00100)").
- *MVS/CE 3.1.0 and later* have it too, and their #cmd("LNKLST00") names
  #cmd("BREXX.LINKLIB") already: step 5 is done there, nothing is to be
  installed or added.
- *MVS/CE 3.0.0* does not have it. Install it through SMP before the IPL. It does
  not matter whether this is before or after you install #cmd("TBRX314"). It
  must be a usermod with the status #cmd("REC APP") in the CDS. A zap of the
  module with IMASPZAP is not enough: SMP looks at the CDS only. The usermod
  is not part of the BREXX/370 package. Rob Prins provides it as a download,
  #link("https://prince-webdesign.nl/images/downloads/ms00100.zip"):
  the file #cmd("ms00100.xmi") in it is a TSO TRANSMIT of the library
  #cmd("USERMOD.MS00100"). The library has two members: #cmd("@CVRLET"), the
  usermod itself, and #cmd("$INSTALL"), a job that receives and applies it.
  Unzip the file and upload #cmd("ms00100.xmi") in binary to a sequential
  data set with #cmd("RECFM=FB") and #cmd("LRECL=80"). Then receive it with
  the TSO command #cmd("RECEIVE"):

  ```
  RECEIVE INDSN('IBMUSER.MS00100.XMI')
  ```

  Use the name of your data set. #cmd("RECEIVE") puts the library under your
  own high-level qualifier, as #cmd("IBMUSER.MS00100"), and names it in its
  message `Receive into 'IBMUSER.MS00100' successful`. This job then receives
  and applies the usermod from the member #cmd("@CVRLET") (replace
  #cmd("IBMUSER.MS00100") with the name of your library):

  ```
  //MS00100  JOB (SYS),'MS00100',
  //             CLASS=A,MSGCLASS=H,MSGLEVEL=(1,1),
  //             REGION=4096K
  //RECV     EXEC SMPREC
  //SMPPTFIN DD  DISP=SHR,DSN=IBMUSER.MS00100(@CVRLET)
  //SMPCNTL  DD  *
   RECEIVE SELECT(MS00100) .
  /*
  //APPLYCHK EXEC SMPAPP,COND=(0,NE,RECV.HMASMP)
  //SMPCNTL  DD  *
   APPLY S(MS00100) CHECK .
  /*
  //APPLY    EXEC SMPAPP,COND=(0,NE,APPLYCHK.HMASMP)
  //SMPCNTL  DD  *
   APPLY S(MS00100) DIS(WRITE) .
   LIST CDS SYSMOD(MS00100) .
  /*
  ```

  The job ends with condition code 0, and the #cmd("LIST") shows the
  usermod as received and applied:

  ```
  MS00100   TYPE            = USERMOD
            STATUS          = REC  APP
            FMID            = EBB1102
            PRE    VER(001) = TNIP800
            SZAP            = IEAVNP03
  ```

  The text of the usermod says that an IPL is required after the apply. The
  link list entry below is read at IPL, so the usermod must be applied
  before that IPL.

  #cmd("MS00100") has a prerequisite of its own, #cmd("TNIP800"). #cmd("TNIP800")
  is applied but not accepted on MVS/CE and on TK5, so #cmd("MS00100") can be
  applied but not accepted: #cmd("ACCEPT S(MS00100) CHECK") ends with
  #cmd("HMA3022") and the line #cmd("HMA3590     --- TNIP800 PRE").

Then add the entry to #cmd("LNKLST00"), *with the volume serial* of the
library, the volume you gave as #cmd("TGTVOL"). On MVS/CE, with the default,
the line reads:

```
 BREXX.LINKLIB(MVSRES),
```

On TK5 it is #cmd("BREXX.LINKLIB(TK5RES),"). The stock member of TK5 has an
entry of this form, #cmd("NJE38.AUTHLIB(TK5001)").

With #cmd("MS00100"), six stars stand for the volume serial of the system
residence volume, the volume the system is loaded from:

```
 BREXX.LINKLIB(******),
```

When #cmd("TGTVOL") is the system residence volume, as with the defaults
#cmd("MVSRES") on MVS/CE and #cmd("TK5RES") on TK5, this is the same line on
both systems. After the IPL, #cmd("PGM=BREXX") without a #cmd("STEPLIB")
found release 3.0 on both. The stars always mean the system residence
volume: with a library that is on another volume, the IPL answers
#cmd("IEA319I") with the name of the library and the volume (on TK5,
#cmd("BREXX.ARXLINK NOT FOUND ON TK5RES")), then #cmd("IEA327I"). Give the
volume serial if #cmd("TGTVOL") is not the system residence volume.

=== Way 2: Through the Master Catalog <ug-install-linklist-master>

#idx("master catalog")#idx("alias", "BREXX")#idx("IDC3013I")
Without #cmd("MS00100"), the IPL finds a link list library only through the
master catalog, #cmd("SYS1.VSAM.MASTER.CATALOG"). On MVS/CE the master
catalog holds the alias #cmd("BREXX"), which points to the user catalog
#cmd("UCPUB001"), and #cmd("BREXX.LINKLIB") is cataloged there. An entry of
the name alone, #cmd("BREXX.LINKLIB,"), was answered with #cmd("IEA327I") and
the name of the library, and the control job ran V2R5M3.

The library has to be cataloged in the master catalog instead, and that
collides with the alias. A master catalog entry #cmd("BREXX.LINKLIB") and the
alias #cmd("BREXX") exclude each other. #cmd("DEFINE NONVSAM") of the entry
while the alias exists ends with condition code 12 and
#cmd("IDC3013I DUPLICATE DATA SET NAME"), also after the entry in the user
catalog is deleted. The alias has to go first. These are the steps that
worked, in this order.

+ Take the entry out of the user catalog. #cmd("NOSCRATCH") leaves the
  library on its volume. Run this as a job of its own, while the alias still
  exists:
  ```
   DELETE BREXX.LINKLIB NONVSAM NOSCRATCH
  ```
+ Delete the alias and define the library in the master catalog, in one job:
  ```
   DELETE BREXX ALIAS
   DEFINE NONVSAM -
     (NAME(BREXX.LINKLIB) -
      DEVICETYPES(3350) -
      VOLUMES(WORK00)) -
     CATALOG(SYS1.VSAM.MASTER.CATALOG)
  ```
  Both ended with condition code 0, and the alias message was
  #cmd("IDC0550I ENTRY (X) BREXX DELETED"). Name the volume of your
  #cmd("TGTVOL") and its device type; #cmd("WORK00") and #cmd("3350") are
  those of the measurement. Keep every line under column 72: a statement
  that ran past it gave #cmd("IDC0234I") with the text
  #cmd("WARNING: TOO FEW RIGHT PARENTHESES"), although the delete worked.
+ Enter the name alone in #cmd("LNKLST00"), before #cmd("SYS2.LINKLIB"):
  ```
   BREXX.LINKLIB,
  ```
+ Take the IPL. The console showed no #cmd("IEA327I"), and the control job
  with #cmd("PGM=BREXX"), #cmd("PGM=REXX") and #cmd("PGM=RX") and no
  #cmd("STEPLIB") ended with condition code 0 in all three steps and printed
  the version of release 3.0.

*What it costs.* Without the alias, a name that begins with #cmd("BREXX.")
no longer leads to the user catalog. On MVS/CE a job with
#cmd("DSN=BREXX.V2R5M3.LINKLIB") ended with
#cmd("IEF212I") and #cmd("DATA SET NOT FOUND"), a JCL error, and
#cmd("LISTCAT LEVEL(BREXX)") showed #cmd("BREXX.LINKLIB") only. The other
entries are still there: #cmd("LISTCAT LEVEL(BREXX) CATALOG(UCPUB001)")
listed them. On MVS/CE 3.0.0 these are the eight data sets #cmd("BREXX.V2R5M3.*")
and the alias #cmd("BREXX.CURRENT.RXLIB"). So way 2 has no side effect only
where no other data set under #cmd("BREXX") must be found by its name.

*The way back.* It needs no IPL, and these statements ended with condition
code 0:

```
 DELETE BREXX.LINKLIB NONVSAM NOSCRATCH -
   CATALOG(SYS1.VSAM.MASTER.CATALOG)
 DEFINE ALIAS (NAME(BREXX) RELATE(UCPUB001)) -
   CATALOG(SYS1.VSAM.MASTER.CATALOG)
```

The first statement is wrapped here to stay under column 72. The first run
had it on one line that went past column 72: it gave #cmd("IDC0234I") and
deleted the entry all the same. The wrapped form was run as well: condition
code 0, no #cmd("IDC0234I"), and #cmd("IDC0550I") reported the entry
#cmd("BREXX.LINKLIB") deleted.

Afterwards a job found #cmd("BREXX.V2R5M3.LINKLIB") again, so the alias
#cmd("BREXX") was back. The statements do not catalog #cmd("BREXX.LINKLIB")
again. This statement, without a #cmd("CATALOG") parameter, ended with
condition code 0:

```
 DEFINE NONVSAM (NAME(BREXX.LINKLIB) DEVICETYPES(3350) VOLUMES(WORK00))
```

After this statement, #cmd("BREXX.LINKLIB") is cataloged in
#cmd("UCPUB001"), the user catalog that the alias #cmd("BREXX") leads to.

Put the old #cmd("LNKLST00") back before the
next IPL, as an entry that the IPL does not find is answered with
#cmd("IEA327I").

*Not run:* way 2 on TK5; a library under another high-level qualifier, which
does not meet the alias; the logon of MVS/CE, which allocates
#cmd("BREXX.CURRENT.RXLIB"), with the alias gone; #cmd("JOBCAT") and
#cmd("STEPCAT") as a way to the other data sets; an SMP installation or an
upgrade after the library is cataloged in the master catalog.

=== Way 3: A STEPLIB <ug-install-linklist-steplib>

#idx("STEPLIB")
A job that names the library finds release 3.0 without any change to the
system. On MVS/CE 3.0.0, with #cmd("LNKLST00") and the catalogs as delivered, the
control job with this statement after the #cmd("EXEC") statement ran release
3.0 in all three steps (#cmd("PGM=BREXX"), #cmd("PGM=REXX"), #cmd("PGM=RX")):

```
//STEPLIB  DD DISP=SHR,DSN=BREXX.LINKLIB
```

It needs no IPL and no #cmd("MS00100"). It applies to the steps that carry it
and to no others. The procedures #cmd("RXTSO") and #cmd("RXBATCH") put
#cmd("BREXX.LINKLIB") into the #cmd("STEPLIB") of their step themselves
(@ug-run-tsobatch).

*Not run:* a #cmd("STEPLIB") for a TSO session (the logon procedure);
way 3 on TK5.

== Installations by Hand: V2R5M3 and Earlier <ug-install-manual>

#idx("installation", "by hand")
Release 3.1.4 is installed with SMP. V2R5M3 and the releases before it were
installed by hand, and so were the BREXX/370 of TK5 (before Update 6) and of
MVS/CE before 3.1.0; the steps
are described here so that you can recognise what such an installation
consists of (_Upgrading an Installation_ in the Appendix). V2R5M3 uploads one
TSO TRANSMIT file and unpacks it with a series of jobs:

+ Where #cmd("RECV370") is not in a library of the link list, a job that
  runs it needs a #cmd("STEPLIB") DD statement for it. On MVS/CE it is in
  #cmd("SYSC.LINKLIB")\; TK4- and TK5 need no #cmd("STEPLIB").
+ Upload the release file, a TSO TRANSMIT file, to a data set with
  #cmd("RECFM=FB") and #cmd("LRECL=80"), and RECEIVE it into
  #cmd("BREXX.")#var("version")#cmd(".INSTALL"). That data set must not be
  cataloged from an earlier attempt: RECEIVE then leaves the new one
  uncataloged with #cmd("NOT CATLG 2"), and the later jobs use the old one.
+ Submit #cmd("$UNPACK") from that library. It unpacks the libraries
  #cmd("CMDLIB"), #cmd("SAMPLE"), #cmd("JCL"), #cmd("LINKLIB"),
  #cmd("APFLLIB"), #cmd("PROCLIB") and #cmd("RXLIB") under
  #cmd("BREXX.")#var("version"). It deletes earlier copies first, and
  those delete steps end with return code 4 when there is nothing to
  delete.
+ Submit #cmd("$INSTALL"), which copies the load modules into
  #cmd("SYS2.LINKLIB") and the procedures into #cmd("SYS2.PROCLIB") -- or
  #cmd("$INSTAPF") instead, for the authorized form (@ug-install-apf).
+ Log off and on again, so that TSO loads the new modules.
+ Submit #cmd("$TESTRX") to test the installation. Every step should end
  with return code 0.
+ Submit #cmd("$CLEANUP") to delete the installation libraries that are no
  longer needed.

#note[If BREXX/370 abends with S106 after an installation, the copy into
#cmd("SYS2.LINKLIB") has taken a new extent of the library. MVS reads the
extents of the link list at IPL: re-IPL, or compress #cmd("SYS2.LINKLIB")
with IEBCOPY.]

== Setting Up TSO <ug-install-tso>

#idx("logon procedure", "allocations")#idx("SYSEXEC")#idx("SYSUEXEC")
For #cmd("RX") and #cmd("REXX") to find execs and the functions of RXLIB,
the TSO session needs some allocations. The example uses the names of
release 3.1.4, #cmd("BREXX.RXLIB") for the functions and #cmd("BREXX.CMDLIB")
for the TSO commands. The first comes with the SMP function; the installation
job receives the second under its fixed name. The allocations belong into
the CLIST that your users' logon procedure runs, and systems differ in
which one that is. Log on, enter #cmd("WHO") and read the name of the logon
procedure, then #cmd("LISTA ST") to see what is allocated. Back up the CLIST
before you change it: an error in it can keep every user from logging on.

*TK5.* The users log on with the procedure #cmd("ISPLOGON"), which runs the
CLIST #cmd("SYS1.CMDPROC(ISPLOGON)"). It allocates RXLIB and the samples
itself, through the exec #cmd("SYS2.EXEC($CONCAT)"), under the V2R5M3 names
#cmd("BREXX.V2R5M3.RXLIB") and #cmd("BREXX.V2R5M3.SAMPLES"). Change those
names there. Do not add the block below to
#cmd("SYS1.CMDPROC(USRLOGON)"): that CLIST belongs to the procedure
#cmd("TSOLOGON"), which TK5 refuses to the users, so the block would take
effect for nobody. The change in #cmd("ISPLOGON") goes together with a
change in #cmd("$CONCAT"), which calls #cmd("ListAlc") (@ug-migrate-install).

*MVS/CE.* The logon CLIST is #cmd("SYS1.CMDPROC(TSOLOGON)"). The CLIST of
a clean MVS/CE system has the BREXX/370 allocations already, under the
comment #cmd("Add Brexx allocations"): it allocates #cmd("RXLIB") to
#cmd("BREXX.CURRENT.RXLIB"), #cmd("SYSEXEC") to #cmd("SYS2.EXEC") and
#cmd("SYSUEXEC") to the #cmd("EXEC") library of the user, and calls
#cmd("%STDLOGON") at the end. Do not add the block below to it: it would
come after these lines and allocate #cmd("RXLIB") a second time. The data set
name #cmd("BREXX.CURRENT.RXLIB") is an alias in the catalog, and what it
stands for depends on the MVS/CE release.

- *MVS/CE 3.1.0 and later:* the alias stands for #cmd("BREXX.RXLIB"), the
  function library of the SMP installation. Nothing is to be changed.
- *MVS/CE 3.0.0:* the alias stands for #cmd("BREXX.V2R5M3.RXLIB"), so a
  session finds the functions of V2R5M3.

On MVS/CE 3.0.0, after you have installed release 3.1.4, change this one line: in the #cmd("ALLOC")
statement for #cmd("RXLIB"), replace #cmd("BREXX.CURRENT.RXLIB") by
#cmd("BREXX.RXLIB"). The line and the #cmd("FREE") statement before it then
read:

```
FREE FILE(RXLIB)
ALLOC FILE(RXLIB) DSN('BREXX.RXLIB') SHR
```

Leave the line alone until #cmd("BREXX.RXLIB") exists. The other
allocations stay as they are.

The block that follows is for a logon CLIST that has no BREXX/370
allocations yet -- on MVS/CE a CLIST of your own, not the stock one -- and
ends with #cmd("%STDLOGON"). Put it before that line:

```
/* ALLOCATE RXLIB IF PRESENT */
IF &SYSDSN('BREXX.RXLIB') EQ &STR(OK) THEN DO
  FREE FILE(RXLIB)
  ALLOC FILE(RXLIB) DSN('BREXX.RXLIB') SHR
END
/* ALLOCATE SYSEXEC TO SYS2 EXEC */
IF &SYSDSN('SYS2.EXEC') EQ &STR(OK) THEN DO
  FREE FILE(SYSEXEC)
  ALLOC FILE(SYSEXEC) DSN('SYS2.EXEC') SHR
END
/* ALLOCATE SYSUEXEC TO USER EXECS */
IF &SYSDSN('&SYSUID..EXEC') EQ &STR(OK) THEN DO
  FREE FILE(SYSUEXEC)
  ALLOC FILE(SYSUEXEC) DSN('&SYSUID..EXEC') SHR
END
```

To use the TSO commands of CMDLIB by name, add
#cmd("BREXX.CMDLIB") to the #cmd("SYSPROC")
concatenation of the same CLIST. Most of them run an exec of the samples
library, which must then be in #cmd("SYSEXEC") or #cmd("SYSUEXEC") as well.
From release 3.2.0 the package no longer installs CMDLIB (see the note under
the package list in @ug-install-smp): with ZMG0001 an exec runs by its name,
and #cmd("RX") #var("name") does the same without it.

After an upgrade from V2R5M3, change the data set name of the RXLIB
allocation to #cmd("BREXX.RXLIB"). @ug-calling describes in which order the libraries are
searched.

== Running Authorized <ug-install-apf>

#idx("authorized", "BREXX/370")#idx("APF")#idx("SVC 244")
BREXX/370 runs unauthorized, and most execs never notice. Release 3.1.4 links
the load module with authorization code 0, so it stays unauthorized even
when its library is APF-authorized, and TSO's table of authorized commands
does not change that. Work that needs authorization gets it in another way.

BREXX/370 never authorizes itself from the link attribute. It does use an
authorization that the caller already has: when the job step is authorized
-- a job step that starts out authorized, or an authorized program that
starts BREXX/370 with ATTACH -- BREXX/370 asks for nothing and gives
nothing back, and #cmd("SYSVAR('SYSAUTH')") is #cmd("1").

*Authorization from SVC 244.* These functions take the authorization for
the length of one call and give it back afterwards. They need READ access
to the RAKF profile #cmd("SVC244") in the class #cmd("FACILITY").
TSO does not have to be told anything about it.

- the NJE38 functions (_BREXX/370 Reference_, _NJE38 Messages_)
- #cmd("ADDRESS CONSOLE") and the function #cmd("CONSOLE")
- #cmd("ADDRESS COMMAND") with a #cmd("CP") command, which in addition needs
  READ access to the profile #cmd("DIAG8CMD") in the class #cmd("FACILITY")
- #cmd("SYSVAR('SYSCP')") and #cmd("SYSVAR('SYSCPLVL')")

#cmd("PRIVILEGE('ON')") gives an exec the same authorization for as long as
it wants it. Without the access none of them abends: each ends with a
return code, an error or a value that says so, as the _BREXX/370 Reference_
describes for each. _NJE38 Messages_ in the Reference shows the profile
lines.

*What release 3.1.4 does not give.* V2R5M3 could run APF-authorized: the load
modules were in an APF-authorized library, and #cmd("BREXX"), #cmd("REXX")
and #cmd("RX") were added to the table of authorized commands in
#cmd("IKJEFTE2") and #cmd("IKJEFTE8") by #cmd("$INSTAPF"). Release 3.1.4 needs
none of this and no longer supports it. Its SMP package neither authorizes
the library nor changes TSO's table, and BREXX/370 does not run authorized
from an APF-authorized library either, because the load module has
authorization code 0. An exec that calls a program which checks for
authorization itself -- IEBCOPY and other utilities -- therefore fails as
that program does when it is called from any unauthorized program.

== The TSO Integration: ZMG0001 <ug-install-zmg>

#idx("ZMG0001")#idx("EXEC command", "runs REXX")
With the usermod ZMG0001, the TSO command #cmd("EXEC") and the implicit
call of an exec run REXX through BREXX/370, by the rules of TSO/E:

- #cmd("%")#var("name") or #var("name"): the member is searched in
  #cmd("SYSUEXEC"), #cmd("SYSUPROC"), #cmd("SYSEXEC") and #cmd("SYSPROC"),
  in that order. A member found in #cmd("SYSUEXEC") or #cmd("SYSEXEC") is
  REXX. A member found in #cmd("SYSUPROC") or #cmd("SYSPROC") is REXX only
  if line 1 is a comment containing #cmd("REXX")\; otherwise a
  #cmd("SYSUPROC") member is passed over and a #cmd("SYSPROC") member runs
  as a CLIST.
- #cmd("EXEC '")#var("ds")#cmd("(")#var("member")#cmd(")'"): REXX if line
  1 is such a comment, whatever the library; otherwise a CLIST.
- #cmd("EXEC '")#var("ds")#cmd("(")#var("member")#cmd(")' EXEC") (also
  #cmd("E"), #cmd("EX"), #cmd("EXE")): REXX. An unqualified name gets the
  suffix #cmd(".EXEC") instead of #cmd(".CLIST").
- The exec gets its argument as on z/OS: called implicitly, the operands
  after the name as typed, without leading and trailing blanks; called with
  #cmd("EXEC"), the quoted value list without its outer quotes, with
  #cmd("''") halved.

=== When You Need It

You need ZMG0001 only to start an exec like a TSO command. Without it,
#cmd("RX"), #cmd("REXX") and #cmd("BREXX") run an exec at a terminal and
under TSO in a batch job, and a batch job runs it without TSO (@ug-run);
#cmd("EXEC") and the implicit call of a name stay CLIST-only.

TK5 Update 6 and MVS/CE 3.1.0 and later come with ZMG0001, so there is
nothing to do there. On every other system -- MVS/CE 3.0.0, TK5 before Update
6, other distributions -- you install it yourself from the release.

The usermod comes as source, in one library, #cmd("USERMOD.ZMG0001"). The release page of BREXX/370 3.0 and of every
later release carries the library twice: as #cmd("ZMG0001.xmit"), a TSO
TRANSMIT file, and as #cmd("ZMG0001.zip") with the same members as text files
(#cmd("@CVRLET.mcs"), #cmd("IKJCT430.asm"), #cmd("$INSTALL.jcl") and so on).
No object decks and no SMP package file go with them. The library holds the
assembler source of the two modules #cmd("IKJCT430") and #cmd("IKJCT437") and
the usermod itself, and the jobs assemble the modules on your system, so the
objects are made by your own assembler. The jobs read the source and the
usermod from the library; nothing is in-stream.

#tab(caption: [The members of USERMOD.ZMG0001, in the order they are used])[
  #table(columns: (1in, 1fr),
    [Member], [Purpose],
    [#cmd("@CVRLET")], [The cover letter and the usermod (MCS). The cover
      letter lists this order.],
    [#cmd("IKJCT430"), #cmd("IKJCT437")], [The assembler source of the two
      modules.],
    [#cmd("ZMG01CK")], [Job: lists PTF UY16532 and the usermods ZMG0001 and
      ZMG0002. UY16532 must be applied and ZMG0002 must not be installed.],
    [#cmd("ZMG01BK")], [Job: backs up #cmd("EXEC") and #cmd("EX").],
    [#cmd("$INSTALL")], [Job: assembles the two modules, receives the usermod
      and checks the apply.],
    [#cmd("ZMG01AP")], [Job: assembles the two modules again and applies the
      usermod.],
    [#cmd("ZMG01RS")], [Job: removes the usermod; an optional second step
      copies the backup back.],
  )
]

Change the job card before you submit a job, and the data set name
#cmd("YOUR.ZMG0001.BACKUP") in #cmd("ZMG01BK") and #cmd("ZMG01RS"): it is
the backup library, and both jobs must use the same name. #cmd("$INSTALL")
and #cmd("ZMG01AP") have no such name; no data set is renamed.

*Getting the library onto the system.* Upload #cmd("ZMG0001.xmit") in binary
to a sequential data set with #cmd("RECFM=FB"), #cmd("LRECL=80") and
#cmd("BLKSIZE=3120"), for example #cmd("YOUR.ZMG0001.XMIT"), and receive it in
TSO (or in a batch TMP):
```
 RECEIVE INDSN('YOUR.ZMG0001.XMIT') DATASET('USERMOD.ZMG0001')
```
The library has the members of the table. Without the XMIT, create a
partitioned data set #cmd("USERMOD.ZMG0001") (#cmd("RECFM=FB"),
#cmd("LRECL=80")) yourself and store each file of #cmd("ZMG0001.zip") as the
member of the same name without its extension.

=== What Changes

ZMG0001 changes the load module #cmd("EXEC") in #cmd("SYS1.CMDLIB") only,
and is active at once, with no IPL.

*A name in both SYSEXEC and SYSPROC.* With ZMG0001 the exec in
#cmd("SYSEXEC") runs, even when the #cmd("SYSPROC") member is a CLIST --
the TSO/E default. Without it, #cmd("EXEC") on MVS 3.8j searches
#cmd("SYSPROC") only, so installing the usermod changes what such a name
runs. Before you apply it, look for member names that are in a
#cmd("SYSEXEC") library and in a #cmd("SYSPROC") library of your logon
procedures, and rename one of the two. On MVS/CE 3.0.0, #cmd("SHUTDOWN") is
such a name.

*Restrictions.*
- An explicit #cmd("EXEC") of a sequential data set always runs as a CLIST;
  a REXX exec must be a member of a partitioned data set.
- The argument of an explicit #cmd("EXEC") loses its leading and trailing
  blanks.
- In a concatenation, a later library with larger blocks than the first
  cannot be read; a member there is taken for a CLIST.

=== Prerequisites

- BREXX/370 3.0 or later in the link list, as the load module
  #cmd("BREXX"). Without it, #cmd("EXEC") stays CLIST-only.
- PTF UY16532 applied. Check it with #cmd("LIST CDS SYSMOD(UY16532) .")
  (job #cmd("ZMG01CK")).
- The TSO integration of REKX/370 (rekx370), ZMG0002, not installed. ZMG0001
  and ZMG0002 change the same elements and exclude each other\; restore the
  one installed before you apply the other. That is possible only while the
  one installed is not accepted, and so neither of them is (see
  *Installation*). The PTF ZP60038 is a different one: it changes
  #cmd("IKJCT441") and the macro #cmd("SGIKJ441"), not #cmd("EXEC"). An exec
  needs its current version as soon as it hands variables to ISPF or reads
  them back (*ISPF dialog variables* in @ug-install-pre).
- The macro libraries #cmd("SYS1.MACLIB") and #cmd("SYS1.AMODGEN") and the
  assembler #cmd("IFOX00"), which #cmd("$INSTALL") and #cmd("ZMG01AP") use.
- *On MVS/CE 3.0.0, update TSO first.* MVS/CE 3.0.0 has UY16532 applied but
  not accepted (MVS/CE 3.1.0 and later come with it accepted): #cmd("LIST CDS SYSMOD(UY16532) .") shows status
  #cmd("REC APP"). Installing ZMG0001 works that way, but removing it does
  not, because RESTORE needs the PTF accepted (see *Removal*). Accept it
  before you install ZMG0001, as described next.

*Accepting UY16532.* This updates #cmd("SYS1.AOST4"), so it is your decision.
+ Back up #cmd("SYS1.AOST4(IKJCT430,IKJCT431)") with IEBCOPY. Change the
  name of the new library, #cmd("YOUR.AOST4.BACKUP"), and keep the library:
  ```
  //AOST4BK  JOB (BREXX),'AOST4',CLASS=A,
  //         MSGCLASS=H,MSGLEVEL=(1,1)
  //COPY     EXEC PGM=IEBCOPY,REGION=4096K
  //SYSPRINT DD SYSOUT=*
  //SYSUT3   DD UNIT=SYSDA,SPACE=(CYL,(1,1))
  //SYSUT4   DD UNIT=SYSDA,SPACE=(CYL,(1,1))
  //IN       DD DSN=SYS1.AOST4,DISP=SHR
  //OUT      DD DSN=YOUR.AOST4.BACKUP,
  //            DISP=(NEW,CATLG,DELETE),
  //            UNIT=SYSDA,SPACE=(TRK,(10,5,5)),
  //            DCB=(RECFM=U,BLKSIZE=19069,DSORG=PO)
  //SYSIN    DD *
    COPY INDD=IN,OUTDD=OUT
    SELECT MEMBER=(IKJCT430,IKJCT431)
  /*
  //
  ```
+ Run #cmd("ACCEPT SELECT(UY16532) .") with the SMPAPP procedure, as in the
  receive step of the installation below.
+ Check the listing. The accept relinks the two members and ends with
  condition code 4 (unresolved external references with NCAL), which is
  expected. The listing must show #cmd("ACCEPTED") for #cmd("IKJCT430") and
  #cmd("IKJCT431").

=== Installation

+ Receive the library #cmd("USERMOD.ZMG0001") from #cmd("ZMG0001.xmit"), as
  described under *Getting the library onto the system* above.
+ Check the prerequisites (job #cmd("ZMG01CK")).
+ Back up #cmd("SYS1.CMDLIB(EXEC,EX)") with IEBCOPY (job #cmd("ZMG01BK")).
  Do not skip it: without PTF UY16532 accepted, RESTORE does not work (see
  *Removal*), and the backup is then the only way back. The optional second
  step of #cmd("ZMG01RS") copies it back when you remove the usermod.
+ *Check how full* #cmd("SYS1.CMDLIB") is. The apply rewrites #cmd("EXEC"),
  about 26 KB, behind the last member\; a partitioned data set does not
  reuse the old space. On MVS/CE 3.0.0, #cmd("SYS1.CMDLIB") is one extent and
  93 % full: one apply took it to 95 %, and a removal with a second apply to
  100 %. Compress it before you install, with IEBCOPY copying the library
  onto itself, while no one is logged on to TSO. That brought it back to
  91 %. The job:
  ```
  //COMPRESS JOB (BREXX),'CMDLIB',CLASS=A,
  //         MSGCLASS=H,MSGLEVEL=(1,1)
  //COPY     EXEC PGM=IEBCOPY,REGION=4096K
  //SYSPRINT DD SYSOUT=*
  //SYSUT3   DD UNIT=SYSDA,SPACE=(CYL,(1,1))
  //SYSUT4   DD UNIT=SYSDA,SPACE=(CYL,(1,1))
  //CMD      DD DSN=SYS1.CMDLIB,DISP=OLD
  //SYSIN    DD *
    COPY INDD=CMD,OUTDD=CMD
  /*
  //
  ```
+ Note the extents of #cmd("SYS1.CMDLIB").
+ Assemble, receive and check (job #cmd("$INSTALL"), job name #cmd("ZMG01IN")).
  Change the job card of the member and submit it. The usermod is not
  uploaded again: the step #cmd("SMP") reads it from the member
  #cmd("@CVRLET"). Its steps are:
  - #cmd("ASM430") assembles #cmd("IKJCT430") with #cmd("IFOX00") against
    #cmd("SYS1.MACLIB") and #cmd("SYS1.AMODGEN"). #cmd("TXL430") writes
    the object, followed by the card #cmd("IDENTIFY IKJCT430('ZMG0001')"),
    as member #cmd("IKJCT430") of the temporary library #cmd("&&TXLIB"),
    which it creates. #cmd("ASM437") and #cmd("TXL437") do the same for
    #cmd("IKJCT437") and add the second member.
  - #cmd("REJ") runs the SMPAPP procedure with
    #cmd("REJECT S(ZMG0001) ."), so that the job can be run again.
    Its condition code is 12 (#cmd("HMA2462"), the usermod is not on
    #cmd("SMPPTS")) the first time. That is expected.
  - #cmd("SMP") runs the SMPAPP procedure on the member #cmd("@CVRLET") as
    #cmd("SMPPTFIN"), with the members of #cmd("&&TXLIB") as the
    #cmd("TXLIB") data of the two modules:
    ```
     RECEIVE SELECT(ZMG0001) .
     APPLY SELECT(ZMG0001) CHECK .
    ```
  The assemblies must end with condition code 0 and the listing line
  #cmd("NO STATEMENTS FLAGGED")\; a step is skipped when an earlier one
  ended with a code above 0. #cmd("REJ") is the one step whose code 12 does
  not stop the job, so the job as a whole ends with 12 the first time. The
  code that counts is the one of #cmd("SMP"), which must be 0. The apply check changes nothing. Its listing must show
  #cmd("IKJCT430") and #cmd("IKJCT437") as #cmd("APPLIED"), not as
  #cmd("NOT SEL"). The #cmd("IDENTIFY") card is what puts the name ZMG0001
  into the IDR record of the two CSECTs in the linked #cmd("EXEC").
+ Apply the usermod (job #cmd("ZMG01AP"), run only after the step
  #cmd("SMP") of #cmd("$INSTALL") ended with condition code 0). SMP reads the object of a
  #cmd("++MOD") from its #cmd("TXLIB") data when it applies, and the
  temporary library of #cmd("$INSTALL") is gone when that job ends. So
  #cmd("ZMG01AP") assembles #cmd("IKJCT430") and #cmd("IKJCT437") again,
  from the same source, in the same way, and then runs
  #cmd("APPLY SELECT(ZMG0001) ."). The usermod is received by now, so the
  job has no #cmd("SMPPTFIN") statement. A failing assembly stops the job
  before SMP. The output must show #cmd("HMA2390 LINK SUCCESSFUL") for
  #cmd("IKJCT430") and #cmd("IKJCT437").
+ Compare the extents of #cmd("SYS1.CMDLIB") with those you noted. If the
  apply took a new extent, #cmd("EXEC") cannot be loaded
  (#cmd("IEA703I 106-F")) until the next IPL. If the extents are the same,
  no IPL is needed.
+ *Verify the result.* A condition code says the job ran, not that the right
  bytes were linked. #cmd("zmginstall verify") compares the #cmd("EXEC") that
  SMP linked from the objects of your assembler with the #cmd("EXEC") linked
  from the object decks that as370 assembled and the tests ran, byte by
  byte. It belongs to the source tree of BREXX/370
  (#cmd("tso/lab/zmg_install.py"), run with
  #cmd("mbt run zmginstall -- verify")), and needs the test library
  #cmd("BREXX370.TSO.LOADLIB") (under your high-level qualifier) on the
  target, which #cmd("tso/build.sh exec") and
  #cmd("mbt run lmodlink -- testlib exec") build. The job lists the
  #cmd("EXEC") of #cmd("SYS1.CMDLIB") and the one of the test library with
  AMBLIST. The output must end with #cmd("VERIFY OK") and show
  #cmd("0 differ") for #cmd("EXEC"). It prints #cmd("VERIFY FAILED") when
  the modules differ, and says so when the test
  library or one of the two listings is missing.
+ Do not ACCEPT the usermod. ZMG0001 and ZMG0002 change the same
  elements and exclude each other. To change from one to another you
  #cmd("RESTORE") the one installed, and #cmd("RESTORE") works only while the
  usermod is applied and not accepted. The cover letter of the usermod says
  the same (#cmd("DO NOT ACCEPT THIS SYSMOD")).

#note[*Receiving twice.* #cmd("$INSTALL") can be run again before the
apply: #cmd("REJ") rejects the received usermod (condition code 0 this
time) and #cmd("SMP") receives it again. After the apply, the step
#cmd("REJ") does not remove the usermod: it ends with condition code 4
(#cmd("HMA4081")) and ZMG0001 stays applied. Remove it as described under
*Removal* instead.]

=== Removal

Removal needs PTF UY16532 _accepted_. MVS/CE 3.1.0 and later come with it
accepted. On MVS/CE 3.0.0, accept it as described under *Prerequisites* if you
did not do so before the installation. If it is only
applied, RESTORE ends with #cmd("HMA3022 ... MISSING/NOGO REQUISITES:
UY16532 PRE").

RESTORE, and the copy of the saved members if you run it, each write
#cmd("EXEC") behind the last member of #cmd("SYS1.CMDLIB"), as the apply
does. Make room first, as the installation step that checks how full the
library is describes. On MVS/CE 4.1.2, which comes with ZMG0001 installed,
#cmd("SYS1.CMDLIB") is one extent and 93 % full.

+ Check that #cmd("LIST CDS SYSMOD(UY16532) .") shows UY16532 as accepted
  (job #cmd("ZMG01CK")).
+ Note the extents of #cmd("SYS1.CMDLIB").
+ Run #cmd("RESTORE SELECT(ZMG0001) .") with the SMPAPP procedure of the
  installation (job #cmd("ZMG01RS")). RESTORE relinks #cmd("EXEC") from
  #cmd("SYS1.AOST4"), and takes ZMG0001 off the SMP data sets. #cmd("EXEC")
  is then at the level of #cmd("IKJCT430") in the distribution library
  (UY16532) and behaves as it did before the installation. The CSECT
  #cmd("IKJCT437") stays in the load module, but nothing references it. The
  usermod can be received again as it is: run #cmd("$INSTALL") unchanged.
+ _Optional:_ copy the saved #cmd("EXEC") and #cmd("EX") back into
  #cmd("SYS1.CMDLIB") (the second step of job #cmd("ZMG01RS"), delete it from
  the job if you do not want it). The backup is the level from before the
  apply, so this makes #cmd("EXEC") byte-identical to what it was before the
  installation, without #cmd("IKJCT437").
+ Compare the extents of #cmd("SYS1.CMDLIB") with those you noted, as for the
  installation.

Job #cmd("ZMG01RS") runs the RESTORE with #cmd("SMPAPP") and the two
DD statements #cmd("AOST4") and #cmd("CMDLIB"). The statements make one job
run on both systems: the #cmd("SMPAPP") of TK5 (Update 5) has
#cmd("CMDLIB") but no #cmd("AOST4"), and that of MVS/CE has both. On TK5,
#cmd("EXEC SMPACC") works as well (tried on Update 5) and needs neither
statement: that procedure of #cmd("SYS1.PROCLIB") has all distribution and
target libraries. MVS/CE has no #cmd("SMPACC").

If you do not want to accept the PTF, do not run job #cmd("ZMG01RS"): its
first step is the RESTORE. Copy the saved #cmd("EXEC") and #cmd("EX") back
with IEBCOPY instead. ZMG0001 then stays in the SMP inventory.

== Authorizing Users: the FACILITY Profiles <ug-install-facility>

#idx("FACILITY", "profiles")#idx("RAKF", "profiles")#idx("SVC244")#idx("DIAG8CMD")
BREXX/370 runs unauthorized. A few functions need more than that -- they
issue a restricted SVC, or send a command to Hercules -- and BREXX/370
takes the authorization for the call only if RAKF says the user may have
it. RAKF is the security product of TK4-, TK5 and MVS/CE; the decision is
READ access to one of two profiles in the class #cmd("FACILITY"):

#tab(caption: [FACILITY profiles of BREXX/370])[
  #table(columns: (1in, 1fr),
    [Profile], [What it permits],
    [#cmd("SVC244")], [The functions #cmd("PRIVILEGE"), #cmd("CONSOLE"),
      #cmd("MTT") and #cmd("MTTX"), and the environment
      #cmd("ADDRESS CONSOLE"), exist for the user. The authorization that
      #cmd("ADDRESS COMMAND"), #cmd("CONSOLE") and #cmd("ADDRESS CONSOLE")
      take for the call, and the values #cmd("SYSCP"), #cmd("SYSCPLVL") and
      #cmd("SYSNODE") of #cmd("SYSVAR") need it as well; #cmd("SYSVAR")
      gives #cmd("not authorized") without it.],
    [#cmd("DIAG8CMD")], [The environment #cmd("ADDRESS COMMAND") exists
      for the user (@ug-install-cp).],
  )
] <ug-install-facility-tab>

Without the profile the function is not registered: a call of
#cmd("PRIVILEGE") by a user with no access to #cmd("SVC244") ends with
error 43, #cmd("Routine not found"), and not with a message about
authorization. The Reference shows which return code each case gives
(_BREXX/370 Reference_, “Host Command Environments” and the function
#cmd("RACCHECK")).

TK5 defines both profiles and permits them to the groups #cmd("ADMIN") and
#cmd("STCGROUP"), and #cmd("SVC244") to #cmd("FTPD"). They are in
#cmd("SYS1.SECURE.CNTL(PROFILES)"), in this form:

```
FACILITYDIAG8CMD                                            NONE        00008800
FACILITYDIAG8CMD                                    ADMIN   READ        00008900
FACILITYDIAG8CMD                                    STCGROUPREAD        00009000
FACILITYSVC244                                              NONE        00015800
FACILITYSVC244                                      ADMIN   READ        00015900
FACILITYSVC244                                      FTPD    READ        00016013
FACILITYSVC244                                      STCGROUPREAD        00016100
```

The class begins in column 1, the profile in column 9, the user ID or group
in column 53 and the access in column 61. The line with #cmd("NONE") is the
universal access, and must come before the lines that permit an ID.
The profile must be defined: BREXX/370 takes a profile that RAKF does not
know as no access, so the users are refused #cmd("SVC244") and
#cmd("DIAG8CMD") until the profile exists and permits their ID.

To give a user the host command, add a line for the ID after the other
lines of the profile, and tell RAKF to read the profiles again from the
operator console:

```
FACILITYDIAG8CMD                                    HERC03  READ
```

```
S RAKFPROF
RAKFPROF7  RAKF PROFILES UPDATED
```

The change is in effect for a job that starts afterwards. An exec that is
running does not see it: #cmd("RACCHECK") keeps its answers for the length
of a run (_BREXX/370 Reference_, #cmd("RACCHECK")).
A system without RAKF needs no profiles; BREXX/370 then allows all.

*Check the result with RACCHECK* for the user concerned:

```
SAY raccheck('FACILITY', 'SVC244',   'READ')
SAY raccheck('FACILITY', 'DIAG8CMD', 'READ')
```

For the regular user HERC03 on TK5, who is in neither group, the two lines
show #cmd("0") and #cmd("0"). After the line above has been added for
HERC03, they show #cmd("0") and #cmd("1").

== Talking to the Host System <ug-install-cp>

#idx("ADDRESS COMMAND", "CP")
An exec can pass a command to the control program under which MVS runs --
Hercules, or VM -- with #cmd("ADDRESS COMMAND 'CP ")#var("command")#cmd("'").
Under Hercules the command is a Hercules command, such as
#cmd("ADDRESS COMMAND 'CP DEVLIST'"), and Hercules must accept commands
from the guest: #cmd("DIAG8CMD ENABLE") on the Hercules console. TK4-, TK5
and MVS/CE enable it.

The user also needs the two profiles of @ug-install-facility. Without
#cmd("DIAG8CMD") the environment does not exist for the user, and the
command ends with return code -3. With it, and without #cmd("SVC244"), the
command ends with return code -5, because BREXX/370 cannot obtain the
authorization the command needs, and nothing is sent. A user with both gets
the answer of Hercules.

#cmd("ADDRESS COMMAND") needs the exec to be started as a TSO command --
#cmd("RX"), #cmd("REXX") or #cmd("BREXX") at a terminal or under
#cmd("IKJEFT01") -- and ends with return code -3 in a batch step without
TSO (@ug-run-batch). The _BREXX/370 Reference_ describes the command
environment.

== Checking the Installation <ug-install-check>

#idx("installation", "checking")
Log off and on again, so that TSO loads the new modules, and run an exec
that shows the version:

```
/* REXX */
PARSE VERSION v
SAY v
```

The version shown must be the release you installed, in the form
#cmd("BREXX/370 V3R1M4 (Mmm dd yyyy)"), where the date is the build date of
your package, written with the month abbreviation and the day padded with a
blank (#cmd("Nov  5 2026") in a run of release 3.1.0).

#idx("line numbers", "in an exec")
*Keep execs free of line numbers.* BREXX/370 reads columns 73 to 80 as part
of the line, so the sequence numbers of a numbered member become program
text: an exec with numbers usually fails at once, with an error such as
#cmd("Invalid command name syntax") for the number after its first
comment. The primary command #cmd("UNNUM") of the RFE and RPF editors
removes them.
