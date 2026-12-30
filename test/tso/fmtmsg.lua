-- Messages of FSSAPI and FMTLIST and the line colors after an insert, on a
-- real 3270 (#751). FSSFSET lost the message of a ZERRSM field, a message a
-- line command handed to a new list was not shown, and a line that an insert
-- moved down could lose the color of its data. Every check is collected,
-- so a failing run names all of them. The BREXX called is the one deployed by
-- `mbt deploy`.

local BREXX = "CALL 'BREXX370.DEV.LINKLIB(BREXX)' "

local failed = {}

local function check(ok, what)
  if not ok then failed[#failed + 1] = what end
end

local function shows(t, s, what)
  check(t:text():find(s, 1, true), what .. ": no '" .. s .. "'")
end

local function lacks(t, s, what)
  check(not t:text():find(s, 1, true), what .. ": '" .. s .. "' is shown")
end

local function run(t, part)
  t:clear()
  t:type(BREXX .. "'" .. t.fixtures.TSOTEST .. "(FMTMSG) " .. part .. "'"):enter()
end

local function rowof(t, s)
  for n, l in ipairs(t:screen()) do
    if l:find(s, 1, true) then return n end
  end
  error("no row with " .. s .. ":\n" .. t:text())
end

local function tabto(t, row)
  for _ = 1, 200 do
    t:tab()
    if t:cursor() == row then return end
  end
  error("no input field in row " .. row .. ":\n" .. t:text())
end

local function field(t)
  run(t, "FIELD")
  t:expect("FMTMSG FIELD")
  shows(t, "SAVED BY FSSFSET", "the ZERRSM field")
  t:enter()
  t:expect("FMTMSG FIELD DONE")
  shows(t, "DATA ZERRSM=[SAVED BY FSSFSET]", "the value of the ZERRSM field")
end

local function list(t)
  run(t, "LIST")
  t:expect("ENTRY 01", { timeout = 30 })
  local function linecommand(line, cmd)
    tabto(t, rowof(t, line))
    t:type(cmd):enter()
  end
  local function color(line, what)
    local row = rowof(t, line)
    local area, data = t:color(row, 2), t:color(row, 8)
    check(area == "red" and data == "yellow", what .. ": " .. line ..
      " is " .. area .. "/" .. data .. ", not red/yellow")
  end

  -- a colored line keeps both colors when lines are inserted above it; with
  -- 30 lines it lands where no line was before
  local function command(cmd)
    tabto(t, rowof(t, "==>"))
    t:type(cmd)
  end
  linecommand("ENTRY 05", "c")
  color("ENTRY 05", "after C")
  linecommand("ENTRY 02", "i")
  lacks(t, "ENTRY 05", "30 lines inserted above ENTRY 05")
  command("30")
  t:pf(8)
  color("ENTRY 05", "moved down by I")
  command("top")
  t:enter()
  t:expect("ENTRY 01")

  -- the message a routine hands to a new list is shown there
  linecommand("ENTRY 01", "n")
  t:expect("DETAIL 01")
  shows(t, "NEW LIST", "short message on the new list")
  shows(t, "handed this message", "long message on the new list")

  -- once: it does not come back when the new list is drawn again, and it
  -- does not replace the message of a later line command
  linecommand("DETAIL 01", "j")
  lacks(t, "NEW LIST", "the new list drawn again")
  lacks(t, "handed this message", "the new list drawn again")
  linecommand("DETAIL 02", "m")
  shows(t, "OWN MESSAGE", "short message of a later line command")
  shows(t, "reports its own insert", "long message of a later line command")

  t:pf(3)
  t:expect("ENTRY 01")

  -- a primary command that opens a new list hands over its own messages
  -- only, not one an earlier line command left behind
  linecommand("ENTRY 01", "m")
  shows(t, "OWN MESSAGE", "message before the primary command")
  t:enter()
  lacks(t, "OWN MESSAGE", "the list after Enter")
  command("quiet")
  t:enter()
  t:expect("QUIET 01")
  lacks(t, "OWN MESSAGE", "new list of a primary command without a message")
  lacks(t, "reports its own insert",
    "new list of a primary command without a message")
  t:pf(3)
  t:expect("ENTRY 01")
  command("tell")
  t:enter()
  t:expect("TOLD 01")
  shows(t, "PRIMARY SAYS", "short message of a primary command")
  shows(t, "the primary command set this", "long message of a primary command")
  t:pf(3)
  t:expect("ENTRY 01")
  t:pf(3)
  t:expect("FMTMSG LIST DONE")
end

return function(t)
  t:logon()
  t:type("ALLOC F(RXLIB) DA('" .. t.fixtures.RXLIB .. "') SHR REUSE"):enter()
  field(t)
  list(t)
  t:logoff()
  assert(#failed == 0, #failed .. " checks failed:\n  " ..
    table.concat(failed, "\n  "))
end
