/* REXX - the end of an exec frees the storage of every level (#749)   */
/* MVSTEST TSO                                                         */
/* MVSTEST OWNJOB                                                      */
/* A job of its own: the inner run takes the storage up to the limit,  */
/* and in a long job the system's part of the private area grows with  */
/* every step, until none is left for the system itself (S80A, #804).  */
/* The outer exec starts a second BREXX with the TSO command BREXX.   */
/* Its storage is taken from the same address space, so what it does   */
/* not free is gone for the outer exec too, which asks TSTFREE for    */
/* the free storage in KB around 10 such runs. The inner exec goes    */
/* down 20 levels, each with a variable of 4000 bytes, and ends there  */
/* by EXIT or by an error. A run that returns from all levels before   */
/* it ends is the measure to compare with: a run that leaves the       */
/* levels behind loses 800 KB and more in 10 runs. A run that ends     */
/* out of memory also holds 1 MB at level 10, a level far above the    */
/* one that fails.                                                     */
/* The levels are mixed: PROCEDURE with EXPOSE, a routine without      */
/* PROCEDURE (it shares the variables of its caller, so they must not  */
/* be freed twice), INTERPRET, and ADDRESS to give a level its own     */
/* environment.                                                        */
parse arg mode how .
if mode = 'INNER' then do
  shared = 'kept'
  call down 20
  exit 7                                /* reached by RETURN only */
end

err = 0
say '----------------------------------------'
say 'File exitlvl.rexx'
parse source . . dsn .
dsn = strip(dsn, 'B', "'")
call outer
if err then exit 8
say 'Done exitlvl.rexx'
exit 0

/* the runs start from inside a procedure: their end must leave the    */
/* levels of this exec alone                                           */
outer: procedure expose dsn err
  local = copies('o', 4000)
  address value 'OUTERENV'
  call run 'RETURN', 7                  /* warm up, not measured */
  base = cost('RETURN', 7)
  say left('EXITLVL', 8) '- 10 runs with RETURN take' base 'KB'
  lost = cost('EXIT', 3) - base
  call check 'EXIT at level 20 frees all levels, KB lost' lost, lost < 100
  lost = cost('ERROR', 40) - base
  call check 'an error at level 20 frees all levels, KB lost' lost,,
             lost < 100
  address tso 'TSTFREE KB'
  before = rc
  call run 'MEMORY', 61
  address tso 'TSTFREE KB'
  lost = before - rc
  call check 'out of memory at level 20 frees all levels, KB lost' lost,,
             lost < 100
  call check 'the variables of this level are kept',,
             local = copies('o', 4000)
  call check 'the environment of this level is kept',,
             address() = 'OUTERENV'
  return

cost: procedure expose dsn err
  parse arg how, expected
  address tso 'TSTFREE KB'
  before = rc
  do 10
    call run how, expected
  end
  address tso 'TSTFREE KB'
  return before - rc

run: procedure expose dsn err
  parse arg how, expected
  address tso "BREXX '"dsn"' INNER" how
  if rc <> expected then
    call check 'inner run' how 'ends with RC' expected', RC' rc, 0
  return

down: procedure expose shared how
  parse arg level
  payload = copies('x', 4000)
  item.level = copies('y', 200)
  if how = 'MEMORY' & level = 10 then ballast = copies('b', 1000000)
  address value 'LEVEL'level
  call same level
  return

same:                                   /* no PROCEDURE */
  parse arg n
  interpret 'call next n'
  return

next: procedure expose shared how
  parse arg level
  if level > 1 then do
    call down level - 1
    return
  end
  if how = 'EXIT' then interpret "address 'BOTTOM'; exit 3"
  if how = 'ERROR' then x = right('a')  /* error 40 */
  if how = 'MEMORY' then do             /* error 61 */
    big = copies('x', 1000)
    do 40
      big = big || big
    end
  end
  return

check:
parse arg what, ok
if ok then say left('EXITLVL', 8) '-' what '.. PASS'
else do
  say left('EXITLVL', 8) '-' what '.. *FAIL*'
  err = 1
end
return
