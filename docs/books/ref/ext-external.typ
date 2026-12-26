#import "../bookmaster/bookmaster.typ": *

= Calling External Programs <ext-external>

#idx("external function")#idx("load module", "as a function")
A load module, written for example in assembler or PL/I, can be called
from an exec like a function. BREXX/370 passes the arguments in an
external function parameter list (EFPL) modelled on the one of TSO/E
REXX, and takes the value of the function from an evaluation block. A
compiled program is much faster than the same algorithm in REXX, which
pays for numeric work.

This chapter describes that interface. To run a program with a
parameter, as a command, use #cmd("ADDRESS LINK"), #cmd("LINKMVS") or
#cmd("LINKPGM") instead (@ext-address-link).

== Calling a Load Module <ext-external-call>

=== External Function Call <ext-external-fn>

#idx("external function", "call")
```
name([argument [, argument] ...])
CALL name [argument [, argument] ...]
```
#var("name") is the name of the load module; a longer name is cut to
its first 8 characters.
BREXX/370 calls a load module only when #var("name") is none of the
following, which it tries first: a label of the exec, a built-in
function, or an exec found in RXLIB, in the library of the main exec or
as a data set. The load module must then be in the program search
order (STEPLIB, JOBLIB, link list); it is called with #cmd("LINK").

Up to 32 arguments can be passed, as to any function. An omitted
argument, as in #cmd("F(a,,c)"), arrives with length 0.

The value of the function is the data the program puts into the
evaluation block, up to 4096 bytes. The return code of the program
(register 15) is put into #cmd("RC"), and the value also into
#cmd("RESULT"), whether the module was called as a function or with
#cmd("CALL"). If the program returns no data, #cmd("RC") is set to
#cmd("-3"), and the value of the function is not defined.

```
SAY rxpi()               /* 3.14159265358979323846... */
SAY rc                   /* the program's return code */
```

Differences from TSO/E REXX: TSO/E passes the address of the REXX
environment block in register 0, BREXX/370 passes 0. From release 3.1.0 the
program finds the block in the TSO field #cmd("ECTENVBK") and reads and
sets variables through the #cmd("IRXEXCOM") address in the vector
#cmd("IRXEXTE") of that block (_BREXX/370 User's Guide_, "Calling Programs
and Sharing Variables"). In release 3.0 it cannot read or set variables.
The evaluation block holds 4096 bytes and cannot be replaced by a
larger one (TSO/E: IRXRLT). TSO/E does not set #cmd("RC") for a
function, and a call as a function that returns no data ends in
error 44 there.

== The Program Interface <ext-external-interface>

=== Registers and EFPL <ext-external-efpl>

#idx("EFPL")
On entry to the program:

#deflist(width: 1.2in,
  [Register 0], [0.],
  [Register 1], [The address of the EFPL, with the high-order bit
    on.],
  [Register 13], [The address of a save area.],
  [Register 14], [The return address.],
  [Register 15], [The entry point address.],
)

The EFPL consists of six fullwords:

#deflist(width: 1.2in,
  [#cmd("EFPLCOM")], [Reserved, 0.],
  [#cmd("EFPLBARG")], [Reserved, 0.],
  [#cmd("EFPLEARG")], [Reserved, 0.],
  [#cmd("EFPLFB")], [Reserved, 0.],
  [#cmd("EFPLARG")], [The address of the argument table.],
  [#cmd("EFPLEVAL")], [The address of a fullword that holds the address
    of the evaluation block.],
)

=== Argument Table <ext-external-argtable>

#idx("argument table")
The argument table has an entry of two fullwords for each argument:

#deflist(width: 1.2in,
  [#cmd("ARGTABLE_ARGSTRING_PTR")], [The address of the argument.],
  [#cmd("ARGTABLE_ARGSTRING_LENGTH")], [Its length.],
)

Entry #var("i") describes argument #var("i"). The entries after the
last argument are filled with #cmd("X'FF'"), so that the first entry
whose address is #cmd("X'FFFFFFFF'") ends the list, as in TSO/E. An
argument is passed up to its
first #cmd("X'00'") byte, and is followed by #cmd("X'00'") in storage.

=== Evaluation Block <ext-external-evalblock>

#idx("EVALBLOCK")
#deflist(width: 1.2in,
  [#cmd("EVPAD1")], [Fullword, reserved, 0.],
  [#cmd("EVSIZE")], [Fullword: the size of the whole block in
    doublewords, 514 (16 bytes of header and 4096 of data).],
  [#cmd("EVLEN")], [Fullword: the length of the result. BREXX/370 sets
    it to #cmd("X'80000000'")\; the program stores the length of its
    result here.],
  [#cmd("EVPAD2")], [Fullword, reserved, 0.],
  [#cmd("EVDATA")], [The result, up to 4096 bytes.],
)

To return a value, the program moves it into #cmd("EVDATA") and its
length into #cmd("EVLEN"), and sets register 15 to the return code it
wants in #cmd("RC").

A length over 4096 in #cmd("EVLEN") is cut to 4096.

=== PL/I Sample <ext-external-pli>

#idx("PL/I")
Two sample jobs of the JCL library compile and link a PL/I external
function with the PL/I F compiler: #cmd("PL1PI") builds #cmd("RXPI"),
which computes 500 digits of pi, and #cmd("PL1CUT") builds
#cmd("RXCUT"). Both link the module into #cmd("SYS2.LINKLIB").
The package no longer installs the JCL library from release 3.2.0
(brexx370\#665; _BREXX/370 User's Guide_, "Installing with SMP"), and that
issue has not yet decided what becomes of these two jobs.

#idx("IHESAPD")#idx("IHESAPB")
A PL/I F main procedure is normally entered through #cmd("IHENTRY"),
which reads the first word of the parameter list as the address of a
PARM string, and cannot see the EFPL. The samples are therefore linked
with #cmd("ENTRY IHESAPD") (#cmd("IHESAPB") for a program compiled with
#cmd("OPT=0")): with that entry point, PL/I F passes register 1 on to
the main procedure unchanged, and the EFPL becomes its parameter list.
The procedure statement names its six words:

```
RXPI:  PROCEDURE(EFPLCOM, EFPLBARG, EFPLEARG, EFPLFB,
                 EFPLARG, EFPLEVAL) OPTIONS(MAIN);
  %INCLUDE RXCOMM;
  ...
  RESULT='3.'||SUBSTR(PI,3);
  RESULT_LEN=LENGTH(PI);
END RXPI;
```

The program must not use the first four: they are reserved.
#cmd("ADDR(EFPLARG)") is the address of the argument table, and
#cmd("EFPLEVAL") the address of the evaluation block. The compiler
warns about the parameters with #cmd("IEM0579I") and ends with
condition code 4; that is expected.

Up to release 2.5.1, BREXX/370 passed the address of the EFPL minus 2
as a PARM address, and the samples were linked through
#cmd("IHENTRY"). A program built that way does not work since release
2.5.2, which passes the EFPL in register 1 as TSO/E REXX does; relink it
with #cmd("ENTRY IHESAPD") and change its procedure statement and
declarations as shown here.

The interface declarations are at the start of the samples' source; they
can be moved into a library member #cmd("RXCOMM") and included with
#cmd("%INCLUDE RXCOMM;"). After it, the program finds:

#deflist(width: 1.2in,
  [#cmd("ARGNUM")], [The number of the last argument that is not
    empty.],
  [#cmd("ARG(")#var("i")#cmd(")")], [Argument #var("i"), up to 255
    characters.],
  [#cmd("ARG_LEN(")#var("i")#cmd(")")], [Its length.],
  [#cmd("RESULT")], [The result to return, declared
    #cmd("CHAR(1024)").],
  [#cmd("RESULT_LEN")], [Its length.],
)

The declarations take at most 15 arguments of up to 255 bytes each and
return at most 1024 bytes, less than the interface allows.

On a Hercules system, #cmd("RXPI") returned its 500 digits in under a
second; the same algorithm written in REXX took about 150 seconds.
