# TODO — BREXX/370: 3.1.4 being released

**BREXX/370 3.0.0 is released** (tag `v3.0.0`, merge commit e29b733 on
`master`, 2026-11-02; the milestone V3R0 and the release issue #446 are
closed). It is the release for TK5 Update 6: fixes, packaging (SMP),
documentation, **no new language functions** — new REXX function belongs in
REKX/370 (rekx370). The move to mbt 3 / cc370 + libc370 is done (§0).
**3.1.0 is released** (tag `v3.1.0`, 2026-11-06; the SMP function `TBRX310`
deletes `TBRX301` and `TBRX300`). V3R0M1 was skipped.
**3.1.1 is released** (patch release of 3.1.0, board 2026-12-22; milestone
V3R1M1, release issue #716): the fixes that were on `master` since `v3.1.0`,
no new feature. It is the SMP function `TBRX311`, which deletes `TBRX310`,
both explicit in `mbt.toml`.
**3.1.2 is released** (patch release of 3.1.1, board 2026-12-23; milestone
V3R1M2, release issue #728): a rebuild of 3.1.1 with cc370 1.6.5 (integer
products below -2^31, #724) and the install job of mbt 3.2 (#722), no new
feature.
It is the SMP function `TBRX312`, which deletes `TBRX311` and `TBRX310`
(board, 2026-12-23, #731: TK5 Update 6 comes with 3.1.0 and goes to 3.1.2 in
one step), both explicit in `mbt.toml`.
**3.1.3 is released** (patch release of 3.1.2, tag `v3.1.3`, 2026-12-26;
milestone V3R1M3, release issue #770):
the `EXECIO` fixes (#739, #740), no new feature. It is the SMP function
`TBRX313`, which deletes `TBRX312`, `TBRX311` and `TBRX310`, explicit in
`mbt.toml`.
**3.1.4 is being released** (patch release of 3.1.3; milestone V3R1M4,
release issue #828): the fixes that were on `master` since `v3.1.3`, no new
feature. It is the SMP function `TBRX314`, which deletes `TBRX313`,
`TBRX312`, `TBRX311` and `TBRX310`, explicit in `mbt.toml`; the next minor
(3.2.0) must name `TBRX314` in `delete` explicitly, and every older level it
is to replace in one step.

## Milestones (GitHub is the source; state 2026-12-27)

**V3R0** (version 3.0.0) — released, milestone closed. The release page is
`internals/release-page-3.0.0.md`; it also carries the documented limits of
the NJE38 functions (#505). What it delivered:

- SMP installation, umbrella **#273**: FMID `TBRX300`, RXLIB and SAMPLIB as
  `++MAC` with `TXLIB` (#435, #442), the renamed RXLIB routines `PRINTX`,
  `LISTCATX`, `LISTALCX` (#484), shipped JCL and PROCLIB names (#486), a DD
  name per library (#535), the mbt pin `3.0.0-rc5` (#488), `PARSE VERSION`
  reports V3R0M0 (#438), installation guide (#439).
- Documentation: the ML03 books (#396, #445), `RACCHECK` without a profile
  (#448, D2), ZMG0001 on the release (#440, #518, #528).
- Fixes and tests: S0CC beyond the float range (#267 with #456, #458, #459,
  #478), `MAX()`/`MIN()` beyond 32 bits (#481), the NJE38 functions (#328,
  #477, #492, #505), BREXX linked AC=0 (#547), VSAMIO and IRXVTOC tests
  (#444), VSAMIO `DELETE KEY` (#466), `MVSVAR('REXXDSN')` through a DD
  (#494), the defects found writing the manuals (#386), toolchain libc370
  2.28.0 (#441), license (#218), as370 warning on U+20AC (#315), SonarCloud
  S1172 (#447), line-end comma in RXLIB and SAMPLES (#513).

**V3R0M1** (version 3.0.1) — not released, skipped by board decision
(2026-11-05). Its fixes are done and listed in `CHANGELOG.md` under 3.1.0;
the Guide describes the way 3.0.0 to 3.1.0 only.

**V3R1M1** (version 3.1.1) — patch release of 3.1.0, released; `TBRX311` deleting
`TBRX310` (#716). It carries the job `$$CREKEY` in `BREXX.SAMPLIB` (#662,
#669; 120 members, 119 before), the `RXCONSOL`/`NJE38CMD` fixes (#676),
`SYSVAR('SYSNODE')` without blanks and without losing the authorization
(#682, #690), `__NJEREGISTER`/`__NJERECEIVE` (#679, #680), the first-line
comment of the SAMPLIB execs (#712) and the `$DATE` sample (#711), and the
documentation of the reworked ZP60038 (#655) and of `NJERLY` (#683). The
books are #717.

**V3R1M2** (version 3.1.2) — patch release of 3.1.1, released; `TBRX312` deleting
`TBRX311` and `TBRX310` (#728, #731). The BREXX sources are those of 3.1.1. It
is built with cc370 1.6.5, which stores integer products below -2^31
correctly (#724, cc370#1031; the test `test/mult64.rexx`), and its install job
comes from mbt 3.2, whose `APPLYCHK` and `APPLY` also name the unpack step `RECV6` (#722,
#726). The books are #729.

**V3R1M3** (version 3.1.3) — patch release of 3.1.2, `TBRX313` deleting
`TBRX312`, `TBRX311` and `TBRX310` (#770), released. It carries the `EXECIO` fixes: no
stray bytes, numbers and `'00'X` in records written or passed on (#739), and
the file closed and no storage kept (#740).

**V3R1M4** (version 3.1.4) — done: **#817**, a `STARGATE` logon no longer
survives a restart of the server in the same exec; **#751**, `FSSFSET`
and `FMTLIST` keep their messages and an insert keeps the data colour of a
moved line (the colours still follow the screen row, #808); **#752**, the
built-in stop of a `STARGATE` server needs a logon (`/CANCEL` of `TCPSF` is
#753); **#804**, an exec that runs out of memory ends with error 60 or 61, no
longer with S80A or S40D, because the allocator writes no console message
first; **#764**, `SUBMIT` writes each line from the stack, a stem, an array or
a list by its length (`test/submitq.rexx`); **#746**, `RENAME`, `ALLOCATE` and
`VLIST` check the length of names; **#747**, `ADDRESS COMMAND 'CP ...'` checks
the length of the command; **#741**, `VARDUMP` no longer abends; **#742**, an
empty variable name and names with very many periods; **#744**, `VLIST` and
`STEMHI` without unchecked buffers or a storage leak; **#749**, an `EXIT` or
error inside a procedure frees every level; **#750**, a cleared panel field
that ends the input stream comes back empty; **#743**, a blank concatenation
with an empty right part no longer writes past the string; **#745**, VSAMIO
`WRITE` and `INSERT` from the data stack; **#748**, `SET COLOR` keeps
protection, non-display and highlighting; **#779**, the cc370 pin raised to
1.6.6, because `ld370` up to 1.6.5 could leave a control section out of a load
module (cc370#1052). The books and the CHANGELOG
describe the fixes above, and the Reference warns about `*` in `REMOVE` and
`RENAME` (**#781**). Writing them showed that `SHUTD` cannot stop a
`STARGATE` server (#826).

**V3R1** (version 3.1.0) — cleanup and what 3.0.0 deferred, all open: #134
cleanup pass, #133 dead code, #316 which assembler modules have a caller, #150
host build, #264 external exec scope (D9), #284 the load-time macro rewrite
(D10); #608 the IRX* modules and `IRXSTAM` become `BRXVTOC`, `BRXVSMIO`,
`BRXVSMTR`, `BRXSTAM` (the namespace is REKX/370's; `mbt run irxcheck` and the
after_build hook keep it so); the hurdle `mbt run rexxcps` against `v3.0.0`
before the release (#611, `scripts/rexxcps.py`); defects: #508 load module fallback of LISTCAT/LISTALC/PRINT, #511 and
#512 `MAX()`/`MIN()` boundaries and omitted leading arguments, #516 second
OUTTRAP in one exec (V2R5M3), #521 `symbol('RXLIST.1')` makes `MVSVAR('REXX')`
empty, #529 STARGATE `CLASS(H)`, #546 `privilege()` wrapper in STARGFSS and
STARGATE, #557 BRX0010E and `rxnje.h` still name an APF-authorized BREXX, #563
`memoryExhausted`/NJE subtask hardening.

The cc370/libc370 build (history of the migration, done before 3.0.0). Background,
state and the reasoning behind each item:

* [internals/cc370-migration.md](internals/cc370-migration.md) — what changed, how the
  build and CI work, status of every JCC API and module, upstream issues
* [internals/libc370-jcc-gaps.md](internals/libc370-jcc-gaps.md) — JCC features libc370
  lacks, with a proposal per item (the input for retiring `compat/`)

Code locations are marked `TODO(cc370)` (`git grep -n "TODO(cc370)"`).

State on 2026-10-11 (history; the pins now are in `[toolchain]` of `mbt.toml`:
libc370 2.28.0, cc370 1.6.3): the CI builds against the libc370 release
`2.8.1` with cc370 1.6.0 and maclib370 1.0.0 (`[toolchain]` pin, #426) and
passes 183/183 steps on MVS/CE (smoke test plus the REXX suite, batch, and
TSO steps under a batch TMP). Locally the sysroot is the same (`mbt doctor`). TSO is tested on mvsdev in the background (batch
TMP) and in the foreground (s3270). The JCC layer `compat/` is gone
(#298), `rxmvs.c` is split (#302), and the TSO integration ZMG0001 is
merged (#359) and installed on mvsdev; BREXX in SYS2.LINKLIB there is the
master build of 2026-10-07 (3aff1a1, with #368; JOB01563, the members
before it in `IBMUSER.BREXX370.SYS2BK.D261007`). `%SHUTFAST` from TSO
runs clean with it and shuts the system down (maintainer, 2026-10-07).

How the work is done here (branches, PRs, testing on mvsdev, conventions):
see [CLAUDE.md](CLAUDE.md).

## 0. Next up (in this order)

Decided 2026-09-28: finish the migration first (everything that worked
under JCC works again), the cleanup (#133) waits. For every gap, first look
for a BREXX-side change on top of what libc370 already offers; a libc370
issue only when there is none.

1. ~~**TSO in the foreground**~~ (#158): SAY, PULL and `ADDRESS TSO` work
   on a 3270 (mvsdev, `s3270`). Still open in §1: the rest of the TSO list.
2. ~~**STAE stubs**~~ (#157, #166): `MTT()`/`MTTX()` on libc370 `cmtt_*()`,
   the X'75' probe on `try()`, the stubs are gone. 78/78 on mvsdev
   (JOB00647) and MVS/CE (JOB00061). Not reproduced: the case without
   SVC 244 / without the X'75' SVC.
3. ~~**Real numbers under the default `NUMERIC DIGITS 30`**~~ (#156, #181):
   a real prints with at most 15 digits, placed by the REXX rules
   (`lstring/numfmt.c`); decimal literals stay strings. A mitigation, not
   conformance (SC28-1883 ch. 6). libc370#225 still shows at the range
   edges. Follow-ups ~~#180~~ (#266: a literal outside the HFP range no
   longer abends at compile time) and ~~#267~~ (the same at run time).
4. **`fopen()` DCB options** (§2): the directory part is done (#144:
   `__walkpd()`); creating with DCB/space is left, now part of #299.
5. ~~`-Wall`, then `-Werror`~~ (#167, #168): the build runs with
   `-Wall -Wextra -Werror`, 616 warnings fixed. Real defects found on the way
   are fixed there (LLSEARCH, ISEARCH, `fssSetCurPos`, …). ~~#171~~ array
   bounds (integer/bit/fixed-string arrays) fixed in #174. Follow-ups: 6.
   below, D6/D7.
6. **Memory defects found in 5.** (read from the code, not reproduced):
   - [x] **#172** string arrays (`SCREATE`, `SGET`, …): the array number
         and SCREATE's slot past the table were fixed with the move in
         #338; the element index, offsets, empty arrays, the gap SSET
         left, `R_screate(0)` (now `sarray_new()`/`sarray_room()`), SREAD
         and LL2S in PR #382. Test `sarrbnd`: JOB01653 old build 16 FAIL,
         JOB01655 PASS, suite 157/157 JOB01687; MVS/CE master 157/157
         (run 37651600426). The grown module exposed libc370#473 in
         `lineread` (#380, libc370 2.6.2, PR #381).
   - [x] **#384** a call with 33 to 63 arguments overwrote the first
         literal of its clause (64 on: Error 5): the bitmask of present
         arguments has 32 bits, MAXARGS was 99. MAXARGS is 32 now, a 33rd
         argument is Error 40 at compile time (PR #385). Test `args32`:
         JOB01696 red, JOB01698 green, suite 158/158 JOB01699; MVS/CE
         master 158/158 (run 37748552303). Found cross-reading the
         manuals. Open from it: `MAX()`/`MIN()` with every argument
         omitted copy a NULL argument (`builtin.c:514/553`).
   - [x] **#170** `SYSDSN()`: a DSN with member overflowed `sDSName[45]`
         (into the message: "BER01)DATASET NOT FOUND"). `SYSDSN` and
         `LISTDSI` use `getDatasetName()` now; also `LISTDSI('dd FILE')`
         and `parseArgs()` bounds. Tests `sysdsn`, `listdsi`.
   - [x] **#283** `getDatasetName()`: `DIR()` passed `sDSN[45]` (the
         function clears 55 bytes); no length check (`EXISTS` of a
         300-character name abended S0C1); a lone quote; an unquoted name
         without a prefix (batch) became empty and now stands as it is,
         as in TSO/E and EXECIO. Test `dsnname`. `LISTDSI` and `SYSDSN`
         followed in #170.
   - [x] **#169** `SYSDSN()` gives the TSO/E messages: catalog and volume
         (`rxDsAttr()` says why in errno), `MEMBER SPECIFIED, BUT DATASET IS
         NOT PARTITIONED`, `MEMBER NOT FOUND`, `UNAVAILABLE DATASET`
         (`rxDsHeld()`, SVC 99 reason 0210; `dynalloc()` fills `__errcode`
         now), `INVALID` for a name over 44 or a member over 8. Test
         `sysdsn` on mvsdev: JOB01643 old build 5 FAIL, JOB01645 PASS, suite
         156/156 JOB01646. Not in the suite: `VOLUME NOT ON SYSTEM`
         (JOB01647, a catalog entry on a missing volume) and `UNAVAILABLE
         DATASET` (JOB01651 while JOB01650 held it DISP=OLD). PR #379;
         MVS/CE 156/156 (run 37628178878).
7. **#133** — dead code and unbuilt sources (D3 decided). Worked through
   item by item 2026-10-01: IRXEXCOM sources moved to #151, `cross/` to
   #150; `__BORLANDC__` branches and `rxconio.h`/`systemx.h` in #279;
   unused macros, `LSTRALLOC` and every `JCC`/`GCC` conditional in #280
   (`CAT_INC`/`CODE_INC` stay at the cc370 values); duplicate preload
   branches, `strcat` no-ops, `Lreradix` in #281; `strstr` against NULL
   in `SSEARCH`/`SSELECT` and the DSN check, with tests (`ssearch`,
   `dsnmain`, the first step started by DSN). Left: the six calls of the
   macro rewrite (#284). Split out:
   PUTENV (#282: the unreachable branch removed),
   `getDatasetName()` (#283, under 6.). The other platforms (WCE, WIN,
   MSDOS, `__CMS__`, …) removed in #278.
8. **#298** — remove the JCC compatibility layer (`compat/`), part by part.
   File handling (**#299**) is done: every open goes through `src/dsio.c`,
   `CREATE()` and `OPEN` apply their allocation information, `OPEN` and
   `EXECIO` take names from `getDatasetName()` (#322, TSO prefix measured,
   JOB01345), `fileno()`/`__get_ddndsnmemb()` are gone (#319); #294 (#317).
   `libgcc64.c` done (#300), authorisation (#323), small libc gaps (#324),
   TSO and runtime (#325), assembler entry names (#326), sockets and
   threads (#327; `compat/jccompat.c` is gone, the NJE subtask needs a
   stand with NJE38: #328), and `compat/` with `BREXX_CC370` is gone: the
   force-include is `inc/mvsnames.h` (renames, `__unused`). Done.
9. **#302** — split `src/rxmvs.c` into one `rx*.c` per function family, one
   PR each, pure moves (ESD compared, `git diff --color-moved`); faults
   the move exposes are fixed in separate commits of the same PR. Done:
   linked lists → `src/rxll.c` (#332; it also fixed unchecked list numbers,
   LLCREATE's `llist[32]`, name overflows, LLFREE's dangling pointer);
   matrices → `src/rxmatrix.c`, shared tables in `inc/rxarray.h` (#336;
   fixed unchecked matrix numbers, rows and columns, `matrix[128]`, the
   int size overflow in MCREATE); integer/bit/SF arrays →
   `src/rxiarray.c` (#337; S2IARRAY/S2HASH check the string array);
   string arrays → `src/rxsarray.c` (#338; array numbers checked,
   SCREATE's `sarray[128]`, SARRAY(128)); data sets → `src/rxdsn.c`
   (#339; DIR line and fields bounded, __SWRITE's buffer, SUBMIT's
   sources checked); helpers → `src/vars.c` (#340), `src/loadmod.c`
   (#341), `src/privilege.c` (#342); rxmvs.c's old SonarCloud findings
   and code smells cleared (#343, #345: OUTTRAP/RXLIST/SPLIT buffers,
   MEMORY's `memory[128]`, DATTIMBASE's `parmi[10]`, LCS, RXLIST 'R').
   ENCRYPT/DECRYPT/ROTATE/RHASH → `src/rxcrypt.c` (#347); DECRYPT
   reverses ENCRYPT now (#348: it ran 1 round of 7 and stepped its
   round value below 0, since 2.5.3); string functions → `src/rxstr.c`
   (#349; test `strfunc.rexx`). Done: `rxmvs.c` keeps the
   MVS/TSO functions, the environment block and the registration.
   QUOTE's debug print `is quited` is gone (#351).
10. ~~**TSO integration**~~ (`ZMG0001`, §4, #353, merged in #359) — the
   actual goal after the migration. Shape agreed 2026-10-05 (maintainer, rexx370 session): EXEC
   patch copied from rexx370's `ZMG0002`, an IKJCT437 that reads line 1 by
   BPAM and LINKs BREXX, no TMP patch. A usermod for both REXX side by
   side (`/* BREXX` in line 1 → BREXX, rexx370#330) was planned but never
   built. ISPF dialog variables need the current PTF ZP60038 (not part of
   the package; `tso/README.md`). Done on the
   BREXX side: ECTENVBK left alone, R0 = 0, IRXEXCOM gone (#355); RXINIT
   and RXTERM replaced by `src/tsoenv.c`, no terminal allocations, SYSUID
   in the background (#357); IRXISTAT removed (#356); the argument string
   comes unchanged from the CBUF (#358). The ZMG0001 usermod is in `tso/`
   (IKJCT430 from rexx370 f574e90, IKJCT437 our own) and installed on
   mvsdev: APPLY JOB01472, verify byte-identical JOB01473, case table
   24/24 installed JOB01478, foreground via s3270 green (#353).
   Under ISPF, PULL behaves as with 2.5.3 (§4, "PULL under ISPF").
11. ~~**Slow file I/O**~~ (#362, 2026-10-06): libc370's fgetc()/fputc()
   take an ENQ and a DEQ per byte (libc370#453). BREXX loads execs with
   fread(), reads lines with fgets(), skips/counts lines with
   Lskipline(), writes with fwrite(): IMPORT FSSAPI 6.0 -> 0.34 s, LINES
   of 2000 lines 18.5 -> 0.37 s, LINEOUT 11.5 -> 1.0 s, SAY 11.3 -> 1.2 s,
   `SYS2.EXEC(MVP) LIST` 9.0 -> 0.8 s CPU (mvsdev). Found on the way: a
   text-mode read cuts a record at its first X'00' (libc370#454; 2.5.3
   read it whole, JOB01508/01509/01511); EXECIO cut there already in 2.5.3.
12. ~~**Next, open** (2026-10-05)~~ superseded by the milestones at the top.
   What is still true of it:
   - History: the prerelease **v3.0.0-dev** (last renewed 2026-10-07 at
     d2e76f9, run 37618693623; its page source is
     internals/release-page-3.0.0-dev.md) was the preview before 3.0.0 and is
     not renewed any more. It stays on GitHub until the board decides to
     delete it. Its assets were the LINKLIB XMIT from the release workflow
     and `ZMG0001.smp` plus `ZMG0001-jobs.zip` (since #365; the stream's
     sha256 is `339fba40…e9097`, the one installed on mvsdev). On mvsdev
     UY16532 is accepted (2026-10-06, needed for RESTORE of ZMG0001).
     The mbt 3 route is a USERMOD distribution kind (mbt#168, §4).
   - Terminal/DD I/O (STDOUT/STDERR/STDIN, SYSTSPRT/SYSTSIN, PUTLINE,
     OUTTRAP, GETLINE) is done and documented in internals/dd-io.md;
     ~~SAY in a batch TMP goes to a SYSOUT of its own~~ (§4, #377).
   - ~~IRXNJE38 without IRXEXCOM~~ done: the NJE38 subtask is tested (#328)
     and the functions take their authorization from SVC 244 for the length
     of a call (#505, §4); BREXX itself is linked AC=0 (#547).
   - #267 (§7) is released in 3.0.0.
   - rekx370's side: a side-by-side usermod (rexx370#330, number still
     open) can reuse our IKJCT437's SYSEXEC/SYSPROC search.

## Decisions (maintainer)

The ones open on 2026-09-27 were settled for 3.0.0 as listed; what is not
struck is still open.

- ~~**D1**~~ decided 2026-09-29: the in-memory exec entry (`0X…`,
  c2c3d8b) is not used any more and is removed (#167, closes #129).
- ~~**D2**~~ decided for 3.0.0 (#448): `RACCHECK()` on a resource with **no
  profile** keeps returning RC 4 (SVC 130 with LOG=NONE; BREXX reports "not
  authorized", only 0 counts). Documented in the Reference and the
  installation guide (which profiles users define), not changed. Following
  libc370's contract (rc <= 4 = may proceed) with `racf_auth()` (libc370#197)
  is considered after 3.0.0.
- ~~**D3**~~ decided 2026-09-27 (#133 comment): IRXEXCOM (`irx/irxexcom.c`,
  `metal/`, `printf/`, `asm/svc.asm`, `asm/getsa.asm`) into the build (#151);
  remove `irx/irxinit.c`, `irx/irxsay.c`, `CMakeLists.txt`; `cross/` waits
  for #150 (host build for local debugging).
- ~~**D4**~~ decided 2026-09-29: the migration branch went to `master` under
  a neutral name (`mbt-cc370`); `mvs-test.yml` runs on pushes to `master`.
  The JCC line is kept in the branch `v2.5-jcc`.
- ~~**D5**~~ decided (#273): FMID `TBRX300`, one FMID per minor release;
  `PARSE VERSION` reports V3R0M0 (#438).
- ~~**D6**~~ decided 2026-10-07: **#169** (`SYSDSN()` reported only `OK` /
  `DATASET NOT FOUND`) is fixed in brexx370, PR #379.
- ~~**D7**~~ decided 2026-09-30: **#173** (a trap stays on after it fires)
  is fixed as an interpreter defect, PR #241.
- ~~**D8**~~ decided: switch SonarCloud rule c:S1172 off (§6, #447, 3.0.0).
- **D9** **#264** an external exec without `PROCEDURE` shares its caller's
  variables (standard REXX gives it a fresh set). Measured 2026-10-31
  (comment on #264): RXLIB and SAMPLIB rely on the sharing (FSSAPI, KEYVALUE
  and DBPROF, FSSTICKY and the `ST*` members, the STEM* members, DCL and
  others), so a fresh scope per external exec would break them. Decided: no
  change of behaviour in 3.0.0; it is documented in the books (User's Guide
  "Finding and Calling Execs", Restrictions; Reference; Library and Samples).
  The change needs a design for those members first and moved to the milestone V3R1.
- **D10** **#284** the load-time macro rewrite (`:code`/`:exec`/`:call`,
  `ARGIN#(…)`): keep, document and test it, or remove it? Moved to the milestone
  V3R1; the feature stays as it is until the talk with Peter Jacob (QUESTIONS.md).
- ~~**D11**~~ settled 2026-10-15 without a change to the interpreter: the
  PL/I (F) samples (`jcl/PL1PI.jcl`, `PL1CUT.jcl`) did not work since 2.5.2
  (d0093c6 dropped the `A(EFPL) - 2` list of 5a19f34); linked with
  `ENTRY IHESAPD` and an RXCOMM that takes the six EFPL words as parameters,
  they run with today's R1 -> EFPL (pl1c370's route; m38b JOB01296: RXCUT,
  RXPI, 501 characters, same digits as REXX RXPIR). PR #432.

## 1. Verify on MVS what CI does not cover

- [ ] **TSO**: run BREXX from TSO (CPPL via `tsoCppl()`, #175; `systemTSO()`,
      `USERID()`, SYSPREF handling in `open_file()`, terminal input
      `_getline()` fallback). CI runs batch only. Done in #158 (mvsdev,
      3270 via `s3270`, the build copied to `SYS2.LINKLIB(BRXDEV)`): SAY,
      PULL from the terminal, `ADDRESS TSO` in the foreground and under
      IKJEFT01; TSO `CALL` (no CPPL) gives `ADDRESS TSO` rc -3 instead of
      S0C4. Also the same as 2.5.3 in the foreground (2026-09-28): OUTTRAP
      of `LISTALC`, `ALLOC`/`FREE`, `EXEC` of a CLIST (queued, runs after
      BREXX ends, rc 0), unknown command rc -3; under ISPF (Wally ISPF
      V2.2) `SYSVAR('SYSISPF')` ACTIVE, `CONTROL ERRORS RETURN` rc 0,
      `VPUT`/`VGET` rc 8 in both builds, as expected: this ISPF supports
      CLIST variables only, no REXX. The cc370 build allocates two more
      TERMFILE DDs during a run (`SYS000nn`, presumably libc370's terminal
      streams), freed at the end. `systemTSO()` was not reachable in the
      cc370 build (callers: the ADDRESS redirection path, NJE38) and is
      replaced by `tsoCommand()` (#162).
      Open: SC28-1883-0 p. 24 lets `ADDRESS TSO` run CLISTs and execs;
      `__TSO()` only finds load modules. Measured under IKJEFT01 with
      SYSPROC (2.5.3 JOB00621, 3.0.0-dev JOB00622/JOB00624): `'%CLTEST'`
      and `'CLTEST'` give -3 in both builds - a deviation from the spec,
      not a regression. `EXEC '…(CLTEST)'` gives rc 0 and the CLIST runs
      after BREXX ends (the step ends with the CLIST's `EXIT CODE(4)`).
      Open: `lineout 'STDERR'` fails with error 57 although RXINIT has
      allocated DD STDERR to the terminal (cause not investigated; 2.5.3
      hangs there until PA1). Trace lines showed `d *-*` instead of the
      line number (§2, `%zd`, fixed in #160).
- [x] **Authorization**: `_testauth()`, `_modeset()` and `_write2op()`
      left compat (#298): `__isauth()`, rxmvs.c `keyZero()` (key 0 in
      problem state, #191) and `wto()` directly; test `authwto`.
      `PRIVILEGE('OFF')` answers 8 even when it worked (not changed).
- [ ] **Sockets** (`rxtcp.c`, X'75' SVC; `tcp132` in CI) and **threads**
      (`rxnje.c` via `src/subtask.c`, cthreads) — the NJE subtask works
      with an unauthorized BREXX since #505 (SVC 244 for the length of each
      NJERLY call, `njeauth`, `njeend`); `__NJEDEREGISTER` fixed and tested
      (`njedereg`), #328. Since libc370 2.3.x the CRT IDENTIFYs `CTHREAD` itself
      (BREXX links the thread driver); under crt1 nothing did.
- [x] **VSAM** (`rxvsamio.c`, IRXVSMIO/IRXVSMTR), **IRXVTOC** — tests
      `vsamio`, `vtoc`, `vtocbat` (#444); the tests found a leak after a
      failed OPEN, CLOSE ALL taken for CLOSE, a DELETE KEY on a missing key
      that erased the next record, and a record longer than the maximum that
      overran the subtask's buffer (all fixed there). MVSDUMP (a storage dump
      helper for the assembler modules, `DUMPIT` macro) was removed: no
      caller, and the 2.5.3 release did not ship it.
- [x] `ADDRESS` host commands without redirection (`address.c`): the
      redirection had no caller; removed in #278.
- [x] **#144 `DIR()` was wrong in the cc370 build**: `DIR`, `LOCATE` and
      `PDSdet()` read the directory with libc370's `__walkpd()` now (dsio
      `rxWalkDir()`); test `dirlist`. `SYSDIRBLK` is `n/a` (not available
      that way).

## 2. Replace compat stubs (see internals/cc370-migration.md, compat table)

- [x] Stream update modes `r+`/`w+`/`a+`, read after write — libc370#189
      (complete in `edge`) and BREXX's own read/write positions (#140).
- [ ] Stream follow-ups not in #140: the STREAM command vocabulary (TRL2
      leaves it to the implementation; `WRITE` still truncates), READ/WRITE/
      SEEK/EOF keep one file pointer, `LINES()` returning 0/1 (ANSI) instead
      of a count, O(1) backward seeks (libc370#206; `LINES()`/`CHARS()` are
      O(n) per call).
- [x] STAE recovery for `_setjmp_stae()` / `_setjmp_canc()` (#157, #166):
      `MTT()`/`MTTX()` read the `cmtt_new()` copy of the table (oldest
      entry dropped, SVC 244 via `__autask()`), `testX75()` runs under
      `try()`. Open: `cmtt_new()` copies the whole table on every call,
      also when nothing is new (about 300 entries on mvsdev, not measured
      in bytes).
- [x] **`%zd`/`%zu` print a literal `d`/`u`** (#160, libc370#211): libc370's `vsnprintf()`
      knows `h`, `l`, `ll`, `L`, but not C99's `z`/`j`/`t`. JCC did. Seen
      in every trace line (`src/trace.c:132`, `"%6zd *-* "`: `d *-* say`
      instead of `15 *-* say`); also `bmem.c` (out-of-memory messages),
      `rexx.c:660`, `interpre.c` debug output. Fixed on the BREXX side:
      cast to `long` and `%ld` (JOB00615 before, JOB00617 after).
- [x] `CAT_INC`/`CODE_INC` (`inc/rexx.h`, `lstring/lstring.c`): JCC only, so
      cc370 grows a concatenation to the exact length. Measured 2026-09-28 on
      mvsdev, 5000–40000 single-byte appends (`s=s||'x'` and `s=s'x'`):
      3.0.0-dev 0.07/0.13/0.30/0.66 s (JOB00601), 2.5.3 0.06/0.17/0.26/0.74 s
      (JOB00607), step CPU 2.22 s vs 2.44 s. No regression, no change.
- [ ] **Real to string** (`L2str()`, `lstring/lstring.c`): `snprintf("%.*g",
      lNumericDigits)` with BREXX's default `NUMERIC DIGITS 30`. libc370
      prints 30 digits, wrong from the 16th on, even for exact values:
      `1/4` -> `0.250000000000004996003610813204`, `2**0` ->
      `1.000000000000004884981308350688` (JOB00606). 2.5.3 (JCC) printed ~17
      digits, also noisy: `0.25000000000000002`, `1.0000000000000003`, and
      under `NUMERIC DIGITS 9` `0.1+0.2` -> `0.299999` where cc370 gives `0.3`
      (JOB00605). BREXX-side fix: cap the precision at the digits a double
      holds (15). libc370's digits beyond 15 may still deserve an issue.
- [ ] `fopen()` DCB attributes (`recfm=`, `lrecl=`, `blksize=`, `force`),
      dataset allocation keywords, `,vtoc` — `PDSdet()`, dataset creation.
      First look for a BREXX-side route (internals/libc370-jcc-gaps.md #3–#5);
      a libc370 issue only if there is none.
- [ ] The fd layer (`dup/dup2/fdopen`): no user left. `reopen()` became
      `bindStdin()` (#353), and #251 replaced that with `__premain()`
      (`src/stdstrm.c`).
      Memory files `//MEM:` have no user left: `OPEN(…,'VIO')` is removed
      (#299). The `ADDRESS ... (STACK/FIFO/LIFO`
      redirection was never reachable: `RxRedirectCmd()` (`address.c`) had no caller since 2019 (`3f79908`, #25), in 2.5.3 too, and was removed in #278;
      bringing it back would be a new feature (model: `v2.5-jcc`).
- [x] `__get_ddndsnmemb()`: volser and DSORG (SYSVOLUME/SYSDSORG) — from
      `__locate()` + `__dscbdv()` (dsio `rxDsAttr()`); `LISTDSI` of a PDS
      reports PO and its members now. The function itself, `fileno()`,
      `isatty()`, `O_*` and `STD*_FILENO` are gone from compat; dsio
      `rxFileInfo()` reads the open stream (#299).
- [x] **#305** built-ins that changed their argument in place (`Lupper(ARGn)`,
      53 sites) changed the caller's literal, every equal one, and a passed
      variable (#330): `ARG_OWN(n)` copies first; test `argkeep`.
- [x] **#334** the follow-up: numbers were converted in place (`ABS`,
      `SIGN`, the math functions, `POW`, `ROUND`, `D2P`, and the `*`
      operator turned a caller's `'1.50'` into `1.5`), `ARGIN`/`ARRAYGEN`
      overwrote their argument (#335): `Lrdnum()` reads without
      converting; test `argnum`.
- [x] `systemTSO()` removed from compat (#162): its callers use `tsoCommand()`,
      the `ADDRESS TSO` path.
- [x] Heap/stack statistics (`__libc_heap_*`, `__libc_stack_*`) and
      `__libc_tso_status`: gone (#298). `SYSVAR('SYSHEAP')`/`'SYSSTACK'`
      answer 0, documented; no exec used them (FMTMON's dead `oldsize`
      removed).
- [ ] `_msize()` from a libc370 `malloc_usable_size()` instead of the
      `getmain()` prefix layout (now `heapSize()` in `bmem.c`, #298).

## 3. Upstream issues — drop the BREXX work-arounds once fixed

| Issue | Work-around in BREXX |
|-------|----------------------|
| mvslovers/cc370#467 (`long long / const`) | `lstring/mult.c` digit count via `sprintf` |
| mvslovers/libc370#188 (`INT32_MIN` positive) — closed, not in a release yet | own `INT32_MIN/MAX` in `inc/lstring.h` |
| mvslovers/libc370#189 (update modes, read on output stream) — closed 2026-09-27, complete in `edge`: direction check (PR #203), slice 1 (PR #207: `r+`/`w+`/`a+`) and slice 2 (PR #208: overwrite in place, PS only). Contract: #140 comment | none — the read/`fseek` guards in compat are gone (#275); `rdout`, `updvb`, `updmem` test what they covered |
| mvslovers/libc370#198 (`"a"` truncates like `"w"`) — fixed (PR #205), in `edge`: appends on PS; on an existing PDS member `fopen` fails (EOPNOTSUPP) instead of overwriting (appending to a member: libc370#204, not planned) | none — `EXECIO DISKA` (`hostcmd.c:709`, `rxexecio.c:269`) and `STREAM … APPEND` now append on PS and fail on an existing member |
| mvslovers/libc370#199 (an empty line writes no record, FB and VB) — fixed (PR #201), in `edge` | none — **every BREXX program writing empty lines loses them today** |
| mvslovers/libc370#200 (`ftell` on a write stream wrong, `fseek` re-emits the write buffer) — fixed (PR #202), in `edge`: `ftell` counts from the start; `fseek` on a write-only stream fails with `ESPIPE` unless it stays in place | none — `Lcharout`/`Llineout` ignore the `fseek` result, so a positioned write on an `OPEN 'W'` handle should now land at the current position (from the code, not measured; #140) |
| mvslovers/libc370#182 (`fclose` lost the last short block and returned 0) — fixed (PR #227), in `edge` at 14edfa7: `EOF` + `ENOSPC`/`EIO` | none — `CLOSE()` passes the result through (`rxfiles.c:614`); EXECIO RC 20 since #178 |
| mvslovers/libc370#225 (`%f`/`%e` scaling inexact on HFP: `%e` of 1e-30 is `9.99…E-31`) — open, no pressure from BREXX | none — seen through REXX at the range edges (JOB00726, JOB00734: `trunc(1e40*1)`); literals and variables are exact in TRUNC since #177; reals print through `Lreal2str` since #181 (`1e-70*1` → `9.99999999999999E-71`) |
| mvslovers/libc370#197 (`racf_auth()` MODESETs, S047 without APF) | `rac/` issues SVC 130 itself; switch to `racf_auth()` once decided |
| mvslovers/libc370#210 (`ppacppl` never set) — fixed (PR #217), in `edge` at 832d794: `__start()` stores the CPPL of a TSO command processor (NULL under TSO CALL and in batch); measured on mvsdev by libc370 (JOB00683/00686/00689, 3270 foreground as MVSCE01) | none — `jcc_entry_r13()` removed, `tsoCppl()` reads `ppacppl` (needs a sysroot >= 832d794; an older one leaves `ADDRESS TSO` without a CPPL). Side finding libc370#218: the CPPL grtptrs loop records 10 words, only 0-3 are meaningful |
| mvslovers/libc370#754 (`pow()` with an integral exponent calls `log()` for a range check, since libc370 2.23.0; BREXX 3.0.0 is linked with 2.28.0) — open, milestone 2.29.0 | `_Lisnum()` (`lstring/lstring.c`) called `pow(10.0, n)` for every number with fraction digits, which cost REXXCPS about 20 % against V2R5M3 L02 (#611: 0.82 with libc370 2.28.0, 1.05 with the `pow.c` of 2.8.1). It forms 10**-e by squaring itself now (the products `pow()` formed, bit for bit; a plain loop of products moves literals from 1E-25 down). Raising the `[toolchain] libc370` pin to the release with the fix stays open |

- [x] ~~`[toolchain] libc370` pinned to the release `2.0.0` (#274)~~: the pin
      was 2.8.1 (#426) and is 2.28.0 since #441 (3.0.0). `build.yml`
      follows libc370 `main`. The fixes BREXX waited for in `edge`
      (#183/#187/#188, #198, #199, #200, #189) are in the releases.

## 4. Modules

- [x] **TSO integration** as a `++USERMOD` (`ZMG0001`, #353), shipped as
      source (since 2026-11-01, MVS-1373; object decks before: the target
      assembles with IFOX00, as RAKF's `$RAK0001`) with `++VER … FMID(EBB1102)`. `ZMG0001` (BREXX only)
      and `ZMG0002` (REKX/370 only) are mutually exclusive. ISPF dialog
      variables need the current PTF ZP60038, which does not change EXEC
      (`tso/README.md`).
      BREXX prerequisites: LINKable from IKJCT437 with member,
      DD and arguments (#358, done); ECTENVBK untouched (#355, done).
- [x] **Aliases REXX and RX** for BREXX (`aliases` in project.toml, mbt
      4c3d8e8). `LISTDS … MEMBERS` shows `BREXX ALIAS(REXX,RX)`; batch and TSO
      run through all three names (mvsdev JOB00531). SMP ships them with
      `TALIAS` (mbt#114). Never drop a released alias without reading
      mbt#115.
- [x] **Link attributes** declared per module (mbt v2.1.2, #318):
      IRXVTOC RENT REUS REFR; IRXVSMIO, IRXVSMTR NORENT REUS;
      BREXX neither. The assembler modules had been
      RENT+REUS only by ld370's default. mbt's 122 writable-data warnings
      for BREXX stay (NORENT, as 2.5.3 ran from its APF library).
- [x] **IRXEXCOM** dropped (maintainer, 2026-10-05; #355 closes #151):
      with BREXX/370 and REKX/370 side by side ECTENVBK and the IRX names
      belong to REKX/370. BREXX leaves ECTENVBK alone and LINKs with R0 = 0;
      `irx/`, `metal/`, `printf/`, `asm/svc.asm`, `asm/getsa.asm` are gone.
      #602: ECTENVBK holds BREXX's ENVBLOCK while an exec runs (restored
      at the end and after an abort); its IRXEXTE has a variable routine
      (`src/rxvarcom.c`, `asm/rxexcom.asm`) reachable only through that
      address, no IRX* symbol of BREXX's own. The word ENVBLOCK+X'130'
      holds the top input stack element while the exec runs (for IKJCT441,
      board decision). #609: the ENVBLOCKs of the running execs form a
      chain through X'13C' (LIFO, unlinked from any position), BRXEXCOM
      finds the exec the request is meant for before C is entered, and
      returns -1 when there is none.
      #610: an attention (PA1) ends the exec as HALT through BREXX's own
      end, so ECTENVBK is restored: STAX exit `asm/rxstax.asm` sets a flag,
      the interpreter reads it at the clause boundary (`src/rxattn.c`).
      Not solved: an attention while the exec waits in a host command (TSO
      command, ISPF DISPLAY). Test `test/tso/stax.lua`. #602, #609 and
      #610 are on `feature/irxexcom`; the feature branch is in review
      against master. Open (stage 2, an ESTAE in IKJCT441): the walk in
      the BRXEXCOM stub follows X'13C' of the own block unguarded, so a
      stale predecessor left in ECTENVBK by an earlier exec can end in
      S0C4 when a program under a CLIST calls IKJCT441; read, not
      measured.
- [x] **SAY in a batch TMP** went to a SYSOUT of its own per BREXX run,
      not to SYSTSPRT as under TSO/E (#353). Since #377 SAY, TRACE and
      messages go through PUTLINE under a TMP, and since #378 PULL reads
      through GETLINE (internals/dd-io.md).
- [x] **ZMG0001 in the release package** (#364, #365; source form since
      MVS-1373): the reference decks are committed in `tso/usermod/`
      (`build.sh exec` checks a rebuild against them) but no longer
      shipped; `release.yml`'s job `zmg0001` attaches `ZMG0001.xmit` and
      `ZMG0001.zip` (the library USERMOD.ZMG0001, MVS-1391; first
      `ZMG0001-jobs.zip`), built by `usermod.py` from the
      MCS and the two sources, after mbt's release job (`ZMG0001.smp` is gone; the
      prerelease v3.0.0-dev still carries it). Interim, agreed with mbt
      2026-10-06: mbt 3 plans project tasks (design §9), a USERMOD
      distribution kind is proposed for §6.4 (mbt#168, with
      the job as the golden file); `usermod.py` stays the reference until mbt reproduces
      it byte for byte. `usermod.py` fixes the XMIT statistics date
      (`USERMOD_DATE`, #580): two builds give the same sha256. Found on the way: `IKJCT430.ASM` named
      `EXPAROUT` in an EQU before defining it; IFOX00 answers IFO231 and
      the value 0 (cc370#89), as370 1.4.0 IFO231. Moved, deck unchanged;
      rexx370's copy (ZMG0002) has the same lines (fixed there locally,
      not yet committed). Verified on the release: run 37490673086,
      asset sha256 `339fba40…e9097`, jobs identical to `tso/jcl`.
- [ ] **PULL under ISPF** (known, before and after #357): from an ISPF
      panel (`tso rx …`) line-mode output is held back until the next
      terminal read, so input is typed after the first line; in option 6
      PULL gets no input (`GOT=<>`). TSO READY is correct. Measured by the
      maintainer 2026-10-05 (#357 comment). Not planned.
- [ ] **IRXNJE38**: needs the NJE38 macro library (`NSIO`, ...), and a
      new way to hand its results to `rxlib/NJE38DIR.rexx`: it reads and
      sets REXX variables through IRXEXCOM (RXGET/RXPUT), which BREXX no
      longer has (#355). Later (maintainer, 2026-10-05); no new function
      for 3.0.0. The subtask test is #328.
- [x] **IRXISTAT** (ISPF statistics of a PDS member through IRXEXCOM)
      removed with `asm/rxpdstat.asm`, `asm/rxpdstax.asm` and
      `maclib/RPFCOMM.mac`: no caller in 3.0 or 2.5.3, and no IRXEXCOM.
- [x] `asm/vtocprnt.asm`: the 11 cards as370 reported as consumed continuations
      belong to commented-out statements; nothing was lost (#165). The real
      find: as370 counts columns in **bytes** and translates UTF-8 byte by
      byte, so the `¬` in `vtocchek.asm` `OPERS2` became two bytes and
      shifted the operator table: `LIM(EXT < 2)`, `>=` etc. gave OPERERR and
      fell back to EQ (mvsdev JOB00635; 2.5.3 JOB00634; fixed JOB00637).

## 5. Release and packaging

**Release notes 3.0 — user-visible changes.** Written up in
`internals/release-page-3.0.0.md` and on the release page; this list stays as
the collection they were taken from. Changes for V3R0M1 get a list of their
own here when the first fix lands.

- The manuals are new: ML03-0001..0003, as PDF and on Read the Docs
  (#396, #576). `release.yml` job `books` attaches the PDFs and writes
  `SHA256SUMS` over every asset; the v3.0.0 release carries the three PDFs
  and `SHA256SUMS`.
- From #386 (the defects found writing them), what a caller notices:
  a `CALL` of a routine that returns no value drops `RESULT`; a `SELECT`
  with no true `WHEN` and no `OTHERWISE` is error 7.3; `QUOTE` takes a
  `qtype`; `DATE('GERMAN')` is `dd.mm.yy`; `ROUND` rounds once (3.141 to
  3.14); `C2D` of more than four significant bytes is error 40, and so
  is an `X2D` value beyond eight digits, where `X2D(s,0)` is 0 (#192);
  `PRIVILEGE('OFF')` returns 0; `ISORT`, `SQSORT`/`SHSORT` 'D' and
  `SREVERSE` return the count; `LL2STEM` returns the count; `TCPWAIT`
  reports one event per call and times out under 2 s; `EXECIO ... SKIP n`
  with the stack skips the first n; `STREAM()` reports NOTREADY after a
  failed operation; `MATCH [a-z]` takes letters only; RXLIB routines
  that ended the caller with `EXIT` (STDATE, FMTBANNR) return.

- Stream I/O follows the REXX standard (#149): separate read and write
  positions, `LINEOUT(name)` writes nothing, `CHAROUT` positions are 1-based,
  implicit opens never truncate, `OPEN(name,'W')` can be read back.
- `CHAROUT`/`LINEOUT` return the count **not** written (0 on success);
  `CHAROUT` returned `LENGTH(string)` before.
- FB records keep their trailing blanks in `LINEIN`, `EXECIO DISKR` and
  `READ()`, as TSO/E does (#146); `STRIP(x,'T')` restores the old form.
  `SREAD()` too, so `RXDIFF` of an FB data set against a VB one (or one
  with another LRECL) reports every line as changed.
- A normal comparison (`=`, `<`, `>`) ignores trailing blanks (#148):
  `'abc  ' = 'abc'` is 1.
- `PUTSMF` is gone (a call is error 51, as for any unknown function) and no
  SMF type 242 records are written (#152).
- The undocumented CLIST variable pool is gone (#366): `VALUE(name,,'CLIST')`
  is error 40 as for any unknown pool (it was already without a calling
  CLIST). `ADDRESS ISPEXEC` stays; ISPF dialog
  variables shared with REXX are rexx370's (#124).
- `ADDRESS` to an environment BREXX does not have gives RC -3, as in
  TSO/E, without the message `ERROR> please report this.` (#371; it was
  RC -42).
- `ADDRESS COMMAND 'CP …'` no longer abends S047 in an unauthorised task
  (#368): it takes the privilege for the call, as `CONSOLE()` did. Where
  RAKF denies FACILITY SVC244, `ADDRESS COMMAND` gives RC -5 (it exists
  only with FACILITY DIAG8CMD; without it the environment is unknown, RC
  -3 since #371). `CONSOLE()` returns 0 (it returned nothing before); like
  `PRIVILEGE`, `MTT`, `MTTX` and `ADDRESS CONSOLE` it exists only with
  FACILITY SVC244, as in 2.5.3 (error 43 for others). Measured as MVSCE02
  on mvsdev, 2026-10-07: error 43.1 without SVC244, RC -42 (now -3)
  without DIAG8CMD, RC -5 with DIAG8CMD and without SVC244. A `PRIVILEGE('ON')` of the exec now stays in effect after
  `CONSOLE()`, `ADDRESS CONSOLE` and `SYSVAR('SYSCP')`, which used to
  switch it off.
- `SOUNDEX` works on EBCDIC (#145); `LOCATE` with 4 arguments is error 40
  (#141).
- Load-module aliases `REXX` and `RX` (#143).
- `FORMAT` follows the TSO/E REXX Reference (#43): it rounds to NUMERIC
  DIGITS (`format(1/3)` gave `0.8`, `format(12.34)` gave `12`), `expp`/`expt`
  have their standard meaning (1/2 no longer select the C G/E formats; the
  old `format(x,2,n,2)` is `format(x,2,n,2,0)`), and a `before` too small is
  error 40 instead of a wider result.
- `WITH` is a keyword of `PARSE VALUE` only, as in TSO/E (#213): in
  `PARSE VAR`, `PULL`, `EXTERNAL` etc. it is a template target now.
  `parse var x with y` used to skip it; write `parse var x y`.
- Words are separated by blanks only, as in TSO/E (#212): TAB `'05'x`,
  NL `'15'x` and the other `isspace()` characters are ordinary characters
  in PARSE, WORD/WORDS/SUBWORD/…, SPACE, the `=` comparison and around
  numbers. Data with tabs no longer splits at the tab.
- Arguments are passed by value (#205); a term keeps its value across a
  later function call in the clause (#203); RETURN under INTERPRET returns
  from the routine (#201); `2=2=2`, `'.'` as a term, repeated prefix
  operators and prefix `+` work (#200, #207, #208, #193); `0**-1` is error
  42 (#199); PARSE word targets stop at the next trigger (#211).
- Numeric comparisons follow NUMERIC DIGITS (#223): values are compared
  rounded to DIGITS (at most 15 digits), so 100.5-50.6 = 49.9 is 1 and
  1E-20 = 0 is 0. NUMERIC FUZZ 0 is accepted (#219), NUMERIC set in an
  INTERPRET stays (#221), ARG(n) beyond the arguments is '' (#222).
- Integer results beyond 32 bits go on as reals instead of wrapping (#110);
  more precision than a double's ~15 digits is not available, whatever
  NUMERIC DIGITS says. NUMERIC FORM [VALUE] expression is accepted (#220;
  the first letter, E or S, decides).

SMP installation as a whole: umbrella issue **#273**. Decisions recorded
there:

- FMID `TBRX300`, one FMID for the minor release, first level (no `delete`).
  3.1.0 is `TBRX310`, derived from `prefix` and `version`, with an explicit
  `delete = ["TBRX301", "TBRX300"]`: `TBRX301` (3.0.1) was never published
  but is spent, and the derived delete would leave it standing on a system
  that installed the 3.0.1 package (`.workspace/context/smp.md`).
- Load modules as `++MOD` in `BREXX.LINKLIB`: `BREXX` (aliases `REXX`, `RX`
  as `TALIAS`), `IRXVTOC`, `IRXVSMIO`, `IRXVSMTR`. `IRXISTAT` and `MVSDUMP`
  are removed from the product.
- Unversioned data set names (`BREXX.LINKLIB`, `BREXX.RXLIB`,
  `BREXX.SAMPLIB`, …); users add `BREXX.LINKLIB` to the LNKLST or their
  STEPLIB.
- No APF: BREXX runs unauthorized. The installation guide says so and
  documents the FACILITY profile the privileged built-ins need under RAKF
  (#439).
- RXLIB and SAMPLIB as `++MAC` elements with `TXLIB(dd)` (a staging PDS
  delivered as an XMIT), so that all 80 columns survive (#435, #442). JCL,
  PROCLIB and CMDLIB stay `[[distribution.library]]` XMITs outside SMP.
- `ZMG0001` stays a separate usermod against IBM FMIDs, attached to the
  release as its own asset and documented in the installation guide (#440).
- Verify an install by member lists of every target library and the `LIST`
  stanza, not by condition codes.

- [x] SMP FMID **`TBRX300`** free on MVS/CE and TK5 (`LIST CDS` /
      `LIST ACDS SYSMOD(TBRX300)`, quoted with job numbers) and the module
      names free in the CDS: #436. RXLIB/SAMPLIB element names: #437.
- [x] Package the non-load-module parts with mbt (`[distribution]`): RXLIB,
      SAMPLIB, PROCLIB, JCL, installation JCL, documentation — only the
      JCC build knew how (`make -C legacy release`, branch `v2.5-jcc`). RXLIB and SAMPLES:
      #442 and #272: the sources fit FB80 now (five SAMPLES members reworked,
      the euro sign replaced by `¤`, Latin-1 maps to CP037) and `mbt run
      libcheck` guards it; `stage-libs` writes `build/stage/` for mbt's element
      libraries and `mbt run libverify` compares an install with the host
      files. The eight samples that carry IBM names are delivered under new
      names (board, 2026-10-31; `scripts/smplibs.toml`, books and callers
      follow). The three RXLIB routines with IBM names are renamed
      `PRINTX`, `LISTCATX`, `LISTALCX` (#484, board 2026-10-31; free in the
      CDS on MVS/CE and TK5), `BUILD` is gone (a sync note, not shipped).
      #442 is done (PR #480), #272 replaced by it. The
      `[distribution]`/`[smp]` block is in `mbt.toml` (board approved,
      PR #485); `mbt run smpinstall` installs, checks and removes
      the package in a throwaway container. The mbt pin is `3.0.0-rc5`: rc3 has
      mvslovers/mbt#316 (#488), rc4 the DD name per library (mvslovers/mbt#322),
      rc5 the accept job (mvslovers/mbt#328; `smpinstall` has `accept`,
      `restore`, `staging`, `usermod` and `check --applied` for it, #554).
      Install, check and remove were run on throwaway MVS/CE and TK5 containers. The installation chapter of the
      user's guide is in #445. The delivered `jcl/`, `proclib/` and `cmdlib/` use
      the new names (`BREXX.RXLIB`, `BREXX.SAMPLIB`, `BREXX.LINKLIB`), carry no
      `{version}`/`{date}`, and their README files are not members (#486);
      `MVSVAR('REXXDSN')` is empty under `RXTSO`/`RXBATCH` (#494). The SMP libraries
      have DD names of their own (#535): `RXLINK` (`BREXX.LINKLIB`), `ARXLINK`
      (`BREXX.ARXLINK`), `RXLIB`, `ARXLIB`, `RXSAMP` (`BREXX.SAMPLIB`) and `ARXSAMP`
      (`BREXX.ARXSAMP`), because `LINKLIB` and `SAMPLIB` are DDs of the SMP
      procedures; the sample DLIB is not `ASAMPLIB` (MVS/CE's SMPAPP has a DD of
      that name, TK5's has none). Replaces #127;
      #113 and #128 closed as
      obsolete with the SMP install.
- [x] **ZMG0001 in source form** (MVS-1373, #518, PR #520): code and
      measurements are in the PR (IFOX00 RC 0 on TK5 and MVS/CE, objects
      equal the as370 decks but for the END-card IDR, `verify` OK); the
      `release.yml` change (asset `ZMG0001.smp` dropped, `ZMG01RC` generated
      into `ZMG0001-jobs.zip`) is approved by the board; the guide (ML03
      "The TSO Integration: ZMG0001", `ug-install.typ`, `ug-restrict.typ`)
      is updated in the PR. Released with 3.0.0.
- [x] **ZMG0001: Rob Prins's proposals** (MVS-1391, #528; board
      2026-11-01): change-activity block in `IKJCT430.ASM` (comments only),
      `TXLIB` with `IDENTIFY name('ZMG0001')` in `$INSTALL`, `REJECT` before
      `RECEIVE`; delivered as one library USERMOD.ZMG0001 (`ZMG0001.xmit`,
      `ZMG0001.zip`; board, review of PR #533). `ZMG01AP` assembles again
      (SMP takes the TXLIB text at APPLY). Measured on TK5 and MVS/CE
      with the XMIT: `verify` 0 of 26840 bytes, `exectest installed`
      29/29, `EXEC` IDR shows ZMG0001, RESTORE back to UY16532. The
      `exec_test` fix (28/29 `%CLST`) is #534, PR #536.
      PRs #533 and #536 are merged; released with 3.0.0. Open: the board's
      approval for Rob Prins's review of the built library (state not
      re-checked on 2026-11-02). Rob's second
      `IEBGENER` is not adopted (board). Rob's answer: "Sounds good."
      Follow-up #539: his STATUS block is back in `IKJCT430.ASM`, the
      copy-back in `ZMG01RS` is optional, `ZMG01RS` notes `SMPACC` on TK5.
- [x] **ZMG0001 at the 3.0.0 release** (#440): the assets `ZMG0001.xmit` and
      `ZMG0001.zip` (first `ZMG0001.smp` and `ZMG0001-jobs.zip`, MVS-1391) come from `release.yml` job `zmg0001` (#364); the
      stream is unchanged (`339fba40…e9097`). The user's guide says when
      the usermod is needed, how to install and remove it, and that MVS/CE
      has UY16532 applied only, so TSO is updated first (accept it,
      `zmginstall -- acceptptf`). Measured on a throwaway MVS/CE container:
      install works, RESTORE ends HMA3022 until UY16532 is accepted,
      SYS1.CMDLIB goes 93 % -> 95 % -> 100 % used and IEBCOPY brings it to 91 %.
- [x] cc370 based release workflow: `release.yml` uses mbt's (tag `v*`);
      the JCC one lives on in the branch `v2.5-jcc` only.
- [x] ~~Decide the version scheme shown by `PARSE VERSION`~~: the old form,
      `V3R0M0` derived from the version in `mbt.toml` (`3.0.0-dev` shows
      `V3R0M0D`), `src/version.c` (#438).

## 6. Tests and CI

- [x] **mbt 3** (#420): `mbt.toml`, the submodule, `Makefile`, `VERSION`,
      `legacy/` and `test.yml` gone; `diff23` and `schema23` 164/164
      byte-identical. `scripts/mvstest.py` and the `tso/` tools run as
      `mbt run` commands (`mbt/init.lua`) on a client of their own
      (`scripts/mvsmf.py`, mbt's session token).
- [x] `BREXX370.DEV.LINKLIB` on mvsdev: allocated by the first
      `mbt deploy` on WORK00, no APF entry and no IPL (BREXX is no STC;
      the suite measures it unauthorized). Suite 183/183, JOB01978.
- [x] ~~Scratch `IBMUSER.BREXX370.V3R0M0D.LINKLIB` (PUB000)~~, the mbt 2
      library: deleted 2026-10-11 by the maintainer's decision (read
      back: gone; the TESTLIB stays).
- [x] (#422, on mbt#243: fixtures for `mbt test --tso`)
      `scripts/tsodrive.py` read host, user and password from
      `.env`: TSO logon needs the password, which mbt does not pass to Lua.
      Replaced by `mbt test --tso` (`test/tso/fssmenu.lua`, the FSSMENU
      measurement of #413 as a test) with `[tso.FSSMENU] fixtures`.
- [x] **#426** libc370 2.8.1 / cc370 1.6.0 / maclib370 1.0.0: objects
      identical but the build stamp, asm load modules one IDR byte, BREXX
      +8 bytes (`fclose()`). mvsdev JOB02014 183/183, FSSMENU JOB02015.
- [x] **#441** Toolchain raised to libc370 2.28.0 / cc370 1.6.3 /
      maclib370 1.0.0 (`[toolchain] cc370` is pinned now, and `mvs-test.yml`
      clones that tag instead of `main`). Host build green; MVS/CE
      (own container, 4 cores at load 10): JOB00042 183/183, FSSMENU in a
      real 3270 green, smoke + TSTABND/TSTEFUN/TSTLINK (batch + TSO) green.
      BREXX +20100 bytes (832933 -> 853033, the `.iebcopy`). `SETGLEAK`
      (60000 SETG/DYNREXX calls) needs 63 s CPU on a quiet host and ended S322
      in four runs at 1:31 to 1:38 CPU (JOB00038, 44 on 2.28.0; JOB00043,
      45 on 2.8.1) while 1:22 and 1:24 passed (JOB00042, 46): an overloaded
      host, the same with the old library, so not a regression; the step
      has no headroom on a slow runner.
- [x] **#429** `sysmac/` dropped: maclib370 had 30 of its 33 members
      byte-identical, CALLTSSR differed in three comment lines (encoding),
      IKJEFLWA was unused; YREGS (`asm/rxestae.asm`) moved to `maclib/`.
      All 164 outputs byte-identical without `-I sysmac`.
- [x] **#424** FSSMENU without a title stopped with "Mandatory field
      'ZERRSM' is not defined" since #409: it now defines that field in
      row 1 itself. `test/tso/fssmenu.lua` covers it (MENUNOT) and the
      "Invalid Option" message in all three menus.

- [x] **Books in CI**: `build.yml` job `books` builds ML03-0001..0003 as
      PDF and as the web form on every PR, Typst 0.15.1 pinned by sha256 as
      in `.readthedocs.yaml`; the PDFs are the artifact `books`.

- [x] The six I/O tests were rewritten with #140 (standard semantics, FB80
      byte view, `'15'x`); in-place tests on a sequential data set
      (`lnoutps`, `updps`). No test uses `!=` any more; the rewrite in
      `scripts/mvstest.py` can go.
- [x] libc370 2.0 (#274): includes per libc370's migration maps, `rxtcp.c`
      on libc370's `inet_addr()`/`inet_ntop()`, pinned to the release
      2.0.0. MVS/CE run 36871820955 113/113.
- [x] libc370#189 tested from BREXX (#275, #276): `rdout`, `updvb`,
      `updmem`; the compat read guards are gone. MVS/CE run 36872581503
      116/116; results in libc370#189.
- [x] **#277** (closed 2026-10-02, 14/14 IPLs on `67b06bc5`) `mvs-test.yml`: mvsMF never came up in about half the runs
      (ready after ~1 s or not within 600 s; 6 of 11 attempts on
      2026-10-01). A rerun passes; read "Wait for MVS IPL" before the code.
      Fixed in the image (mvs-docker#8, #9; `:latest` = `67b06bc5`, 24/24
      IPLs); #286 waits 300 s, stops when the container ends and keeps one
      log artifact per attempt. Close after a few green runs (mvs-docker
      proposes it with a pointer to hyperion#889).
- [ ] Run the 8-character name collision / duplicate symbol check in the
      build (ld370 drops duplicate definitions silently; the check used for
      the migration lives outside the repo).
- [ ] `mvs-test.yml` runs on pushes to `master` and by hand
      (`gh workflow run mvs-test.yml --ref <branch>`); decide whether PRs
      trigger it too (it needs an MVS/CE container, ~5 min).
- Decided 2026-09-27: `mvs-test.yml` stays red until #140 fixes the six
  stream I/O tests; no list of expected failures. Resolved by #140 (75/75).
- [x] Compiler warnings: none left under `-Wall -Wextra -Werror` (#168).
- [x] SonarCloud rule S1172 (unused parameter) does not accept
      `__unused`/`__attribute__((unused))` and duplicates `-Wextra`. Decided
      (D8): switched off for all languages as an issue exclusion in the
      SonarCloud project settings (`*:S1172`, `**/*`); `.sonarcloud.properties`
      cannot carry it, Automatic Analysis ignores `sonar.issue.ignore.*`
      there. Master showed 0 open S1172 after the analysis of c5815ee, #447.
- [x] `-std=gnu99` in `[build] cflags`, as in the other projects: the build
      was gnu89 (cc370's default), so C99 loop declarations failed (#177,
      SonarCloud c:S5955). 127 translation units build clean with it.
- [ ] Host build for local debugging (#150, V3R1); `CMakeLists.txt` goes
      with #133 (D3).
- [x] **#189** tests from RossPatterson/CMS-370-BREXX: blocks 1+2
      (EBCDIC cases, missing BIF cases) in #196; FORMAT cases in #198;
      block 3: PARSE (#214), expr_ (#207, #208), interpr_ (#201) and
      Ross's CALL-by-value case (#205) done. Group A (arithtst, maths,
      numeric, expose, queued, options, arg2) in #224; abbrev1-3 left out
      (Ross does not run them; stray clause, exit check always 0). Found and
      fixed: ~~#219 NUMERIC FUZZ 0 rejected~~ (#226), ~~#221 NUMERIC under
      INTERPRET lost~~ (#228), ~~#222 ARG(n) beyond the arguments~~ (#227),
      ~~#223 numeric comparison ignored DIGITS~~ (#229). Merged master:
      mvsdev JOB00899 101/101. Then ~~#110 32-bit integer overflow~~ (#230;
      more than ~15 digits stays a BREXX limit), ~~#220 NUMERIC FORM VALUE~~
      (#231), ~~#225 S0C4 after compile errors in INTERPRET~~ (#232).
      Merged master: mvsdev JOB00924 103/103.
      Step 2 (#240): signal, conditi, call. Found: #233 CONDITION('I'/'S')
      not '' before a trap, #234 CONDITION('D') for ERROR, #173 (trap stays
      on): ~~fixed~~ (#241). #235 SIGL as a CALL argument, #236 missing
      routine error 51 not 43, #237 PARSE SOURCE changes in internal
      routines: ~~fixed~~ (#242). Merged master: MVS/CE run 36705823563
      JOB00014 106/106. Follow-ups: ~~#243 SIGL as an argument to a
      load-module function~~ (#263), mvslovers/mvsmf#376 spool read error
      for some DDs (fixed in mvsMF, not deployed yet), mvslovers/libc370#273
      floor/ceil/modf/fmod through a 32-bit int. Decided 2026-09-30, both to be implemented
      (plans in the issues): ~~#238 FAILURE condition~~ (#244, also raises
      ERROR under TRACE OFF; MVS/CE 106/106), ~~#239 CALL ON with real
      CALL semantics~~ (#245; callon.rexx, callend.rexx; mvsdev JOB00953,
      MVS/CE 108/108).
      Step 3 (#250): address_, trace_, add_test (addtest), t_mult (tmult).
      Found: ~~#246 ADDRESS without an operand~~, ~~#247 TRACE F~~, ~~#248
      positive exponent off by one ULP~~ (all #252; also INTERPRET "ADDRESS"
      in a routine changed the caller's environment), #249 no rounding to
      NUMERIC DIGITS: decided, a documented limit (#253, closed not
      planned). Merged master: MVS/CE 110/110.
      date_ as date.rexx (#257), with the comparison of the built-in DATE
      with Ross's REXX version. Found: ~~#254 `%` rounded, `//` overflowed
      beyond 32 bits~~ (#256; libc370 floor/ceil/modf go through a 32-bit
      int, BREXX no longer uses them there), ~~#255 a quoted function name
      called the internal label~~ and ~~#258 DATE('B') offset by 2×1721426~~
      (#261), ~~#260 DATE N leading zero, 4-digit year windowed~~ (#262).
      Left out with the reason in date.rexx: TIME(out,time,in) (ANSI, not
      TSO/E) and O (BREXX's yyyy/mm/dd on purpose). Merged master: MVS/CE
      110/110. All of Ross's non-CMS tests are adopted; abbrev1-3 stay out.
- [x] ~~**#259** PARSE SOURCE named the first exec of a call chain~~
      (#265, user report from TK5/2.5.3; also INTERPRET in a called exec).
      test/psname.rexx; mvsdev JOB01039/JOB01040 red, JOB01044 111/111;
      MVS/CE run 36770529005 JOB00014 111/111. Found on the way: #264, D9.
- [x] **#188** fixes from vlachoudis/brexx and RossPatterson/CMS-370-BREXX:
      ~~#199 `0**-1` S0CF~~, ~~#200 `2=2=2` error 21~~, ~~#201 RETURN under
      INTERPRET S30A~~ (#202); ~~#203 function call mid-expression~~ (#204,
      own fix, not PR 24/26); ~~#205 arguments by name~~ (#206, Ross #119);
      ~~#207 `'.'` as a term~~ (9c994903). Upstream PR 22 (unset stem entry)
      does not reproduce here (JOB00815).
      ~~#208 repeated prefix operators, #193 prefix +~~ (#210).
      PARSE: Ross's parse_ is test/parse.rexx (#214), red blocks skipped
      with their issue. ~~#211 word targets between triggers~~ (#215,
      upstream PR 12). ~~#212 words split at isspace()~~ (#217);
      ~~#213 WITH as a keyword outside PARSE VALUE~~ (#216; KEYVALUE.rexx
      adapted). Merged master: mvsdev JOB00869 93/93.
- [x] ~~mvslovers/mvsmf#374: the MVS/CE image's files listing abended
      with 88+ steps~~: fixed in image `sha256:8ac89b97…`; CI green again
      (runs 36674728837 93/93, 36674731286 master 92/92). The test job was
      never split.
- [ ] mvslovers/mvsmf#373: empty SYSOUT DDs answer HTTP 500, so
      `mvstest.py` shows 75 "FAILED TO RETRIEVE" per run (return codes are
      unaffected).

## 7. Cleanup when done

- [x] **Removed the Sphinx manual**: `docs/source/`, `docs/markdown/`,
      `docs/Makefile`, `docs/make.bat`, `docs/requirements.txt` are gone,
      the logo moved to `docs/`, every reference points to the books.
      The web form is the subproject
      `mvslovers.readthedocs.io/projects/brexx370/`.

- [ ] **Cleanup pass** (V3R1) — defects from the 2026-02 code review,
      re-checked on this branch: #134 (tracking), #133 dead code and unbuilt
      sources.
      Done: ~~compiler warnings, `-Wall -Wextra -Werror`~~ (#168),
      ~~#129 uninitialised pointers~~ (#135; the `brexx.c` in-memory exec
      entry removed in #168),
      ~~#130/#131 buffer overflows~~ (#137, #136), ~~#132 logic errors~~
      (#141), ~~#40 SOUNDEX~~ (#145), ~~#147 `=` and trailing blanks~~
      (#148), ~~#140 stream I/O to the REXX standard~~ (#149), ~~#152 SMF removed~~
      (#153, supersedes #139), ~~#146 consumers of padded FB records~~ (#154),
      ~~#72 TRUNC rounded up, ignored NUMERIC DIGITS, changed its argument~~
      (#177), ~~#156 reals printed 30 digits of noise~~ (#181),
      ~~#183 S0C9 on the next RX after an abend: BREXX was linked REUS~~
      (#184, now NOREUS as 2.5.3 was), ~~#182 RX ran a CLIST from SYSPROC
      and called itself until SA06~~ (#186: SYSPROC/SYSUPROC members need
      a `/* REXX */` first line, as in TSO/E).
- [x] **#191** `PRIVILEGE('ON')`: compat's `_modeset(0)` went to supervisor
      state + key 0 where JCC stayed in problem state; MVS then maps
      subpool 0 to 252 and libc370's heap broke (S30A, S378). Key 0 in
      problem state again; `RxNoPriv()` at the end (#291). Tests
      `privend`, `privfree`; LISTALL RC 0 on mvsdev (JOB01153).
- [x] **#294** LISTNCAT on mvsdev: `fopen()` of
      `PUB001.NJE38.NETSPOOL.DATA` abended S913-0C. Not RAKF (RACHECK
      READ answers RC 0, JOB01325) but its password: outside the TSO
      foreground dsio refuses a password protected data set (EACCES,
      SYSDSN `PROTECTED DATASET`) (#317; JOB01327/01328, suite 134/134).
- [x] **#187** the code page is the one set in the user's emulator:
      CP037, x3270 "bracket" and IBM-1047 are accepted (NOT since #190,
      MATCH's `[ ] ^` since #350; docs: restrictions, "Code pages").
- [x] **#185** `rac_check`'s profile cache and `globalVariables` are freed
      and set to NULL (`hashMapFree()`, `rac_done()`).
- [ ] Still open from #93: a DYNREXX definition rejected with RC 8 keeps
      its code string, and `rxDynrexxCtx` is never freed. From #185's
      sweep: `rxnje.c`'s `subtasks` map is never freed (needs the NJE
      subtasks stopped first).
- [x] **#386** (V3R0, closed) defects found writing the ML03 manuals, one collecting
      issue: storage overruns (external functions, VSAMIO names, EXECIO
      FIFOW, MINVERT, JOIN, ROTATE, VLIST, ADDRESS LINK), two TCPWAIT
      hangs, some 20 wrong results (DYNREXX, ROUND, DATE GERMAN, RANDOM
      range, C2D, PRIVILEGE OFF, …), the TSO/E differences RESULT and
      SELECT, and RXLIB/sample faults. Work the storage overruns first.
      Done: EXECIO FIFOW/LIFOW (#387), VSAMIO KEY/VAR (#388), external
      functions (#390), libc370 2.6.3 for RANDOM's spread (#389), VLIST
      (#391), JOIN (#392), ROTATE (#393), MINVERT (#394); section 1 is
      done (ADDRESS LINK was not a defect: it matches TSO/E). TCPWAIT
      (section 2) in #395. The rest of the storage defects (section 7):
      CONSOLE (#397), linked lists (#398), array bounds (#399), SETG,
      FPOS and EVLEN (#400). The wrong results, in five groups: the
      preload REXX (#401), array and list counts (#402), numbers (#403),
      I/O (#404, with a TCPWAIT defect found on the way) and the rest
      (#405). Sections 1, 2, 3 and 7 are done; sections 5 and 8 (RXLIB,
      KEYVALUE, FSS routines, samples) in #407, #408, #409, with a TCPWAIT
      defect (timeout under 2 s) and RXCOPY's SYSDIRBLK found on the way.
      KEYVALUE and the FSS routines are fixed from the code, not measured
      (no VSAM space on mvsdev). Decided and done: RESULT and SELECT as in
      TSO/E (#411, consumers adapted), QUOTE built-in with qtype (#412).
      FSSMENU measured on a 3270 with s3270 (`scripts/tsodrive.py`): no
      option could be selected without MenuOption (#413). Left: #264
      (external exec without PROCEDURE shares variables), in the
      milestone V3R1 (D9).
- [ ] cc370 folds `strstr(s, "x")` / `strpbrk(s, "x")` with a
      one-character literal into `strchr(s, c)` with the ASCII value.
      DYNREXX works around it with `strchr(s, '}')` (#405); the cc370
      fix is on a branch there, not merged (2026-10-09). Once a cc370
      release has it, the workaround can stay; nothing else uses the
      pattern.
- [ ] `LLCOPY` exists twice: the C built-in `R_llcopy` (`src/rxll.c:637`)
      and a REXX version in `src/preload.c`. Registered built-ins are
      found before the external search, so the preload one is most likely
      dead (read from the lookup order, not measured). Check with a test,
      then remove it; the manuals document the C behaviour (Book session,
      2026-10-07).
- [x] ~~**#114** SGENTRY ended in error 40 when `userid.EXEC(SGTCPLST)`
      was missing~~ (#271): STARGFSS called `sdrop` before checking
      `sread`. It now ends with RC 8 and names the member; the docs say
      to copy the SAMPLE member there. mvsdev JOB01085 (batch + TSO,
      old RC 40, new RC 8); the 3270 screen itself not run.
- [x] ~~**#93** SETG and DYNREXX kept the value they replaced~~ (#268):
      a loop setting one global ran out of storage (error 61). The 2021
      `FREE() … unknown pointer` messages are not reproducible, most likely
      the old heap tracer. test/setgleak.rexx; mvsdev JOB01050/JOB01054
      red, JOB01052 green, JOB01056 113/113;
      MVS/CE run 36831499312 JOB00014 113/113 (a rerun, see CLAUDE.md CI).
- [x] ~~**#102** ADDRESS LINKMVS/LINKPGM did not write the parameters
      back~~ (#269), and LINKMVS gave no room past the value: a program
      lengthening it overwrote the heap (ABEND SB0A). LINKMVS now gives
      500 bytes and honours the halfword (< 0 keep, 0 null); LINKPGM writes
      back at the old length. ATTCHMVS/ATTCHPGM not added (rexx370).
      Test module TSTLINK in the TESTLIB (test/tstlink.asm); mvsdev
      JOB01070 red, JOB01072 113/113; MVS/CE run 36836696046 113/113.
      Since #270 mvstest.py deploys the TESTLIB itself when it or a
      [[test]] module is missing (mvsdev JOB01078/JOB01079/JOB01080,
      MVS/CE run 36838254979 113/113).
- [x] ~~**#180** a number literal outside the S/370 float range abended
      with S0CC while the program was compiled~~ (#266; also **#87**,
      `'030E80'` from CMS-370-BREXX #63). `_Lisnum()` checks the magnitude
      first: from 1E75 on a string, below 1E-78 zero. test/hfprange.rexx;
      mvsdev JOB01045 red, JOB01047 green, JOB01048 112/112;
      MVS/CE run 36825396873 JOB00014 112/112 (a rerun: the first try
      timed out waiting for mvsMF).
- [x] ~~**#267** arithmetic beyond the float range abended with S0CC at
      run time (`1E50*1E50`, `10**80`, `+ - / %`)~~: each operator checks
      the range first (`lstring/fprange.c`: `Lfpadd`/`Lfpmul`/`Lfpdiv`,
      used by `+ - * / % // **`) and gives error 42; no SPIE, which would
      leave a C function in the middle of a program check. So do EXP,
      COSH, SINH, POW10 and POW (`rxmath.c`) check the positive side of
      the result. Not done: `10**-76` and below gives error 42 (the power
      is formed before the reciprocal) although the result is in range;
      with the pin at 2.8.1, libc370 (before 2.23, libc370#389) still
      abends S0CC in the Taylor range, about |x| > 173: EXP(174),
      EXP(-200), POW10(-80), POW(10,-80), TANH(-90); that goes away with
      the pin (#441), then add `exp(174)` and `exp(-200)` to the "stay
      results" group of the test. The numeric comparison (`equal.c`,
      values above 7.2E73) was #456 (done, below). test/hfpovfl.rexx; MVS/CE run
      41224355306 JOB00038 red (S0CC, 183/184), run 41226231709 185/185.
      #458: `EXPLIMIT` 174.6731 let `POW(2,252)` (one ulp above the maximum)
      through, S0CC; now 174.667, below ln(16**63) = 174.67309. `exp(174.6731)`
      is error 42, `pow(2,251.99)` a result. Seen on the way and not fixed:
      `pow(2,251.99) / 1E75` gives error 41 (a dividend near 7.2E75 over 1E75).
- [x] **#456** the numeric comparison abended S0CC above 7.2E73 (`big*100`)
      and across signs above 3.6E75 (`ra-rb`): opposite signs are decided
      by the sign, above 1E70 the limit is formed by division
      (`lstring/equal.c`). test/hfpcmp.rexx; MVS/CE run 41236398323
      JOB00038 red (S0CC, 190/191), run 41237174005 191/191.
- [x] ~~**#459** MSCALAR, MMULTIPLY and MINVERT abended S0CC beyond the float
      range~~: error 42, also MADD, MSUBTRACT, MPROD and MSQR, with the new
      matrix freed first (`Lfp*ovf()` in `lstring/fprange.c`, `movf()` in
      `src/rxmatrix.c`). Not done: MNORMALISE and MPROPERTY still compute
      with plain doubles. test/matovfl.rexx; MVS/CE container, unfixed
      build JOB00039 S0CC, fixed build JOB00041 green, whole suite JOB00043
      191/191.
- [x] **#178** EXECIO DISKW/DISKA: a failed `fputs`/`fputc`/`fclose` gives
      RC 20 (test `execfull` on a one-track `FULLDD`, `MVSTEST FULLDD`).
      `hostcmd.c` (the other `RxEXECIO`) was one comment since 2019, removed.
- [x] ~~**#43** FORMAT returned wrong numbers (`format(1/3)` → `0.8`)~~:
      rewritten on the decimal digits after the TSO/E REXX Reference
      (#198); `MPRINT`, `RXDIFF`, `REXXCPS` adapted.
- [x] ~~**#192** X2D ignored length 0 and wrapped beyond 32 bits~~
      (#419: length 0 gives 0, a value beyond a long is error 40);
      ~~#193 prefix `+` was a no-op~~ (#210); ~~**#194**
      `DATATYPE(,'W')` ignored NUMERIC DIGITS~~ (rounds to DIGITS on the
      decimal digits now; `test/datatyp.rexx` 82-92).
- [x] ~~**#195** `rtest` passed a failed `\==` as `*WARN*` when the
      numbers were close~~ (#197; `test/rtestchk.rexx`).
- [x] Remove `compat/` pieces as libc370 catches up (goal: nothing left): done, #298.
- [x] ~~Remove `legacy/` once the cc370 build is the reference~~ (#420;
      the JCC state is in the branch `v2.5-jcc`).
