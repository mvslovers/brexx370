# Testing: CI history and the mvsdev details

Moved verbatim from `CLAUDE.md` on 2026-10-19 so that the file every session
loads stays short. `CLAUDE.md` keeps the commands; this file keeps the
history, the `mvstest.py` directives and the measured facts about the stands.

## CI: `mvs-test.yml` history

- `mvs-test.yml` is green since #140: the expected state is "230/230 passed"
  (229 on master on 2026-12-22, run 51170703630; `mult64`, #724, made it 230.
  Older counts: 183 steps on 2026-10-11, master after #421, the first run on mbt 3, run
  38139090496; `hfpovfl` and `version` made it 185; #444 added five more:
  `vsamio` with the two IDCAMS steps around it, `vtoc` and `vtocbat`;
  #459 added `matovfl`).
  It builds against the
  libc370 release `2.28.0` and cc370 `1.6.6` (`1.6.5` from #724 to #779, `1.6.3` from #441 to #724; 2.4.0 or later for `__premain()`, #251; 2.5.0 for `*PUTLINE`, 2.6.0 for `*GETLINE`,
  2.6.2 for `fseek()` inside the buffer, libc370#473 / #380; 2.6.3 for `rand()`, libc370#387;
  2.8 takes the IBM macros from maclib370 and needs cc370 1.6.0, #426);
  when it turns red, read the step list. Since mvslovers/mvsmf#374
  (image `sha256:8ac89b97…`) the job lists its spool with 88+ steps; a
  "spool read error … /files" in the log means that listing failed again.
  A read error on single DDs ("first spool block belongs to another data
  set", `…/files/<id>/records`) is mvslovers/mvsmf#376 and does not affect
  the step results. It is fixed in mvsMF (closed 2026-09-30) but not yet
  deployed on mvsdev or in the MVS/CE image, so it still shows up.
- On 2026-10-01 the first run after a merge failed twice in "Wait for MVS
  IPL (mvsMF)" (`mvsMF not ready after 600s`, runs 36825396873 and
  36831499312), and `gh run rerun` passed both times. Read that step
  before suspecting the code. Tracked in #277 (6 of 11 attempts that day);
  fixed in the image `67b06bc5` (mvs-docker#8, #9). Since #286 the step
  gives up after 300 s or as soon as the container ends ("MVS container is
  exited"), and the logs are `mvs-test-logs-<attempt>`, one per rerun.

## `mvstest.py` and its `MVSTEST` directives

- `mvstest.py` judges a step by its RC and by the abends BREXX caught in
  it (below). It runs as `mbt run mvstest`
  (`mbt/init.lua`): mbt hands it the target and its mvsMF session token,
  `scripts/mvsmf.py` is its client. Without them it stops; it has no
  password and no fallback. A test that a failure could
  end early with RC 0 declares another RC (`MVSTEST RC=n` in the source,
  e.g. `callon.rexx`), so an early end reads as FAIL. `MVSTEST PARM=DSN`
  starts a step by its data set name (`PARM='<testlib>(member)'`, no
  RXRUN DD), as `RX 'DSN(MEMBER)'` does: `dsnmain.rexx`. `MVSTEST FULLDD`
  adds a DD FULLDD of one track without secondary space (`execfull.rexx`);
  `CREATE()` cannot make one, compat drops `pri`/`sec`. `MVSTEST TSO`
  runs the step under a batch TMP (`IKJEFT01`, SYSTSIN `BREXX
  '<testlib>(member)'`), for what needs a CPPL (`addrcmd.rexx`); each
  `MVSTEST SYSTSIN text` adds a SYSTSIN line after it, data that PULL
  reads through GETLINE (`pulltso.rexx`); `MVSTEST SYSTSIN-BEFORE text`
  adds one before it, and the step's RC is then that of the last command
  (`xcom*.rexx`: `TSTXSENT SET` and `CHK` around the exec). Under that
  RC, an abend that BREXX's ESTAE catches can end with RC 0, so the RC
  alone says nothing (#607, `abndtso.rexx`). Hence `mvstest.py` also reads
  the output of every step: message `BRX0003E - ABEND CAUGHT IN BREXX/370`
  and its `ABEND code` line. A step with a caught abend FAILs unless the
  test declares it, `MVSTEST ABEND=S0C4` (several: `ABEND=S0C4,S0C1`), and
  a declared abend that was not caught FAILs too; `MVSTEST RC=n` does not
  declare an abend. The output is taken per step
  from mvsMF's spool listing by the `stepname` of each DD; a DD without a
  step name that holds the message, or that could not be read, fails the
  job, and a step DD that could not be read fails its step (an abend in it
  would go unseen).
  A job whose log holds libc370's `Out of memory, bytes needed=` message
  FAILs as well: BREXX's allocator must not write it (#804). The `oom*.rexx`
  tests provoke the shortage in every run, so this is the check that turns
  red when an allocation goes back to `malloc()`; the S80A itself depends on
  a few KB.
  `scripts/test_mvstest.py` tests the judgement (CI, `build.yml`).
  `MVSTEST SUBJOB x y` is for a test that submits jobs of its own
  (`submitq.rexx`, #764): each letter names a job, the userid (cut to 7)
  plus that letter, and after the suite's job the newest such job of the
  run must have ended its step `CHECK` with RC 0. A job from the internal
  reader runs as RAKF's default user (`PROD`): it can read the suite's
  data sets but cannot create one, so it reports by its return code.
  `MVSTEST RXLIB name ...`
  uploads those `rxlib/` members into `…BREXX370.RXLIBX`, concatenated
  behind the step's RXLIB, which keeps RTEST alone (`rxlibfix.rexx`).
  An `EXIT` in an RXLIB routine ends the calling exec, so such a test
  declares another RC (`MVSTEST RC=3`). `MVSTEST VSAM` defines a KSDS for
  the step (an IDCAMS step before it, key 8, RECORDSIZE 100 200, one loaded
  record, on the target's volume, `MBT_TARGET_VOLUME`), gives it as DD
  VSAMTST and VSAMTS (six characters is all that is left of a DD name
  after the `#%` prefix of BRXVSMTR), and deletes it in an IDCAMS step
  after it; the two IDCAMS steps count in the summary (`vsamio.rexx`).
  `@CLUSTER@` in such a test becomes the cluster's name, for an
  `ALLOCATE()` of it instead of the DD (`vsamio.rexx`, #531).
  `vtoc.rexx` runs under TSO, `vtocbat.rexx` in batch: BRXVTOC needs
  TSO and answers -16 without it. `MVSTEST OWNJOB` moves the step into a
  second job `BRXTESTO` (spool `build/mvstest-own.spool`), run after the
  first: `oomstem.rexx` takes the whole private area, and in the job of
  ~190 steps the system failed its own GETMAIN (S80A, PSW in the nucleus,
  about every second run); alone in a job it ended RC 60 every time.
  `exitlvl.rexx` runs there too (#804): its inner run fills the storage up
  to the limit, and the system's part of the private area grows with every
  step of a job (about 5 to 8 KB per step on MVS/CE).
  A job takes at most 255 `EXEC` statements (`IEF602I`, then the whole job
  is not run); the first job had 239 of them when this was written.

## REXXCPS speed comparison (`rexxcps.py`, #611)

`mbt run rexxcps` runs `samples/REXXCPS.rexx` under IKJEFT01 (`RX`) once
per build and round and reports clauses per second, so builds are compared
on one system. It is meant for a throwaway system, never a stand:

```sh
eval "$(~/repos/mvs/mvs-docker/mvsce/mvsce-target up --dist tk5)"
mbt run rexxcps --target env -- \
    --load V2=BREXX.V2R5M3.LEVEL02.LLIB.zip --lib V3=HERC01.RXCPS.V3 \
    --rounds 4 --baseline V2 --candidate V3 --min-ratio 0.90
```

- A build is `--load NAME=FILE` (XMIT or a ZIP holding one, RECEIVEd into
  `{HLQ}.RXCPS.NAME`) or `--lib NAME=DSN` (a library `mbt deploy --linklib`
  wrote). The first one is the baseline unless `--baseline` says otherwise.
- The exec runs with `time('R')`, i.e. elapsed time: the number moves with
  the load of the host. The builds therefore run in turn, in the reverse
  order on every other round, and the report gives the median and the median
  of the per-round ratios. Measured on a shared 4-CPU host, one build
  scatters by about +-12 % around its median, and the release XMIT and a
  rebuild of the same source differ by about 5 %: a single run or a ratio
  within 5 % is no finding; use four rounds.
- `mbt deploy --linklib` rebuilds before it deploys. A build made against
  another libc370 than the one on the host (a sysroot copy first on `PATH`)
  needs that `PATH` for `mbt build` **and** `mbt deploy`; compare the size of
  `build/BREXX` after the deploy with the one after the build.
- The 1000-clause loop does not change, but a build whose parser mistakes
  the NOT sign (the first cc370 states, #176) stops at line 24 with error 13;
  `--no-not-sign` writes the two parameter checks without it.
- With `--candidate` and `--min-ratio` the exit status is 1 when the median
  ratio is lower: the hurdle for a release (3.0.0 measures 0.72 to 0.82 of V2R5M3 L02,
  see #611). The loss comes from libc370 `pow()` since 2.23.0 (libc370#754),
  not from BREXX source.
- Every step must end with CC 0; the `PARSE VERSION` line and the host load
  (`os.getloadavg()`) of every run are in `build/rexxcps.json`.

## Testing on mvsdev in detail

- `mbt deploy` writes `BREXX370.DEV.LINKLIB`, the mbt 3 default (until
  #420 mbt 2's `IBMUSER.BREXX370.V3R0M0D.LINKLIB`). It replaces the members
  with IEBCOPY and never deletes the library. On mvsdev mbt allocated it
  on WORK00 with the first deploy (2026-10-11, suite 183/183 JOB01978),
  deliberately **without** an APF entry: BREXX is no started task, and the
  suite measures BREXX running unauthorized (the maintainer's decision).
  mbt 2's `IBMUSER.BREXX370.V3R0M0D.LINKLIB` (PUB000) was deleted on
  2026-10-11; the `…V3R0M0D.TESTLIB` of `mbt test --mvs` stays.
- `mbt run mvstest [-- --only NAME ...]` runs the smoke test plus
  `test/*.rexx` as batch steps (`PGM=BREXX,PARM='RXRUN'`), spool in
  `build/mvstest.spool`; `-- --linklib DSN` names another library. The
  test PDS is `IBMUSER.BREXX370.TESTS`.
  Its STEPLIB is the LINKLIB plus, behind it, the `…V3R0M0D.TESTLIB` of
  `mbt test --mvs`: `test/addrlink.rexx` LINKs the test module `TSTLINK`
  from there (#102). When the TESTLIB or a test module is missing, the
  script stops: run `mbt test --mvs` first, and again after changing a
  test module. It does not start mbt itself: the inner mbt's logoff made
  mvsMF refuse the outer session's token (HTTP 401, #421).
- `mbt test --mvs --only NAME` runs a test module as a batch step and
  as a TSO step (`CALL` under IKJEFT01), from `…V3R0M0D.TESTLIB`.
- **TSO in the background:** an IKJEFT01 step with STEPLIB = the dev LINKLIB
  and `SYSTSIN` `BREXX 'IBMUSER.BREXX370.TESTS(member)'`. There,
  `SYSVAR('SYSENV')` is `BACK` and `SYSTSO` is 1.
- **A real 3270:** `mbt test --tso [--only NAME]` runs each
  `test/tso/*.lua` in a TSO session of its own, logged on as the target's
  `[tn3270]` user (IBMUSER on `dev1`; not while you are logged on with it
  yourself) and always logged off. `[tso.NAME] fixtures` in `mbt.toml`
  load the execs and RXLIB members a test needs into
  `IBMUSER.BREXX370.FIX.NAME.KEY` first (job MBTTSOFX); the test ALLOCs
  them through `t.fixtures`. FSS needs it (not batch, not a batch TMP):
  `test/tso/fssmenu.lua` (#422). Ad hoc 3270 work is a small Lua file of
  the same form (`scripts/tsodrive.py` went with #422). The `BREXX` TSO command
  runs the BREXX installed on the stand, not the dev LINKLIB (on mvsdev
  3.0.0-dev of 2026-10-07); an exec must `ADDRESS FSS` after
  `CALL IMPORT FSSAPI`. A session left logged on keeps the userid in use
  until `C U=IBMUSER`. FSSMENU was measured this way (#413).
- Long program arguments: `PARM=('part1','part2')` continuation, 100
  characters in total.

## Variable interface: `TSTVPOOL` and the `var*` execs (#602)

`test/tstvpool.asm` is a TSO command that plays the part of IKJCT441 or
ISPF: CPPL, ECT, ECTENVBK (ECT+X'30'), ENVBLOCK, the IRXEXTE vector, then
IRXEXCOM with an SHVBLOCK chain. Its operand is the mode; a check mode
ends with RC = the number of failed checks, and every failed check or
open observation is a WTO line `TSTVPOOL mode FAIL|INFO nnn text RC= RET=
VALL= VAL=` in the job log. It is a test module of `mbt.toml`
(`[test.TSTVPOOL]`): `mbt test --mvs` deploys it into the TESTLIB, which
`mbt run mvstest` has behind the LINKLIB.

| Exec | What |
|---|---|
| `varpool.rexx` | F, f, S, s, D, d, N, P, stems, a chain with a bad block, invalid codes and names; the exec sets the variables up before each call and looks at them afterwards |
| `ectenvbk.rexx` | ECTENVBK is the exec's ENVBLOCK while it runs (id, IRXEXTE, IRXEXCOM entry) |
| `varrest.rexx` | ECTENVBK is stable during the exec and 0 again afterwards |
| `varnest.rexx` | a BREXX started by an exec restores the outer value at its end |
| `varabort.rexx` | after an abend (S0C1) caught by BREXX, ECTENVBK is the previous value |
| `varstack.rexx` | contract word ENVBLOCK+X'130' = the input stack top (ECT, ECTIOWA, IOSTELM at +0) while the exec runs; a nested exec and a nested exec with an abend leave the outer value and ECTENVBK back; X'134'-X'13F' untouched. The word of the outermost exec cannot be read after its end (the ENVBLOCK is freed), and without TSO there is no ECT to find the ENVBLOCK, so both are not observed |
| `varsteal.rexx`, `varstabd.rexx` | ECTENVBK was changed by someone else (CVT address as marker): a normal end and an abend must leave the foreign value alone |

**The step RC is the RC of the last TMP command** and `mvstest.py` judges a
step by its RC only. A check that has to happen after BREXX returned
(`TSTVPOOL CHKZERO` or `CHKSENT`, added by `MVSTEST SYSTSIN`) is that last
command, and an exec that found a failure calls `TSTVPOOL STEAL` or `ZAP`,
so that this last check fails too. Without that, a red exec could end in a
green step.

Do not rely on a long `MVC`, `CLC` or `XC` in as370: a length above 256 is
accepted without a message and cut to 256 bytes (the first version of the
buffer fill moved 256 of 4000 bytes and made the "nothing behind the
value" checks pass vacuously).

`scripts/check_irx_symbols.py BUILD` fails on any IRX* name (load module CESD,
IEBCOPY members and aliases, object ESD): the IRX* namespace is REKX/370's
(#608). The `after_build` hook of `mbt/init.lua` runs it after every
`mbt build`, so it is part of the host build in CI; `mbt run irxcheck` runs it
alone, and `scripts/test_check_irx_symbols.py` tests the script itself. A file
of an older build in `build/` counts too (`rm -rf build` after a rename).
With two build dirs the script compares them instead (a name that only the
new build has is an error; #602).

## Facts about mvsdev that the measurements rely on (2026-09-27)

- `BREXX370.DEV.LINKLIB` and the `TESTLIB` are **not** in `IEAAPF00`, so
  BREXX and test modules run unauthorized. WTOs show the `+` prefix. (The
  measurements below were made with `IBMUSER.BREXX370.V3R0M0D.LINKLIB`,
  which was not APF-authorized either.)
- RAKF is active, and the libc370 `tstracmx` fixture is installed
  (`LIBC370.TSTRACMX.ALLOW/DENY`, `LIBC370.RACTEST.*`, user MVSCE02).
  IBMUSER is ADMIN: `FACILITY SVC244` READ yes, UPDATE no, `BRXALLAUTH` no.
- SVC 130 answers from problem state without APF. `racf_auth()` and
  `smf_write()` abend S047 without APF and work after SVC 244
  (`privilege(1)`). SVC 83 needs APF but not supervisor state. Details and
  the probe source are in mvslovers/libc370#197 (JOB00486/JOB00488).
- TK5: the mbt 3 target `m38b` is MVSTK5-BLD (mvsMF on port 8085, HERC01,
  volume TSO001), which has the PL/I F compiler. Measured there once: the
  PL/I F samples `jcl/PL1PI.jcl`/`PL1CUT.jcl` with BREXX built from that branch
  (#432, JOB01296). The REXX suite has not run on TK5. Deploy with
  `mbt deploy --target m38b`; `mbt run` takes the target from
  `MBT_TARGET=m38b`, it has no `--target` flag.
