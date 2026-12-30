-- SET COLOR on a real 3270 (#748). It replaced the whole attribute of a
-- field with the color: a protected field could be overtyped, a
-- non-display field became visible and highlighting was lost. FMTLIST
-- colors its list lines this way. Every check is collected, so a failing
-- run names all of them. The BREXX called is the one deployed by
-- `mbt deploy` (the BREXX command of the stand is the installed one).

local BREXX = "CALL 'BREXX370.DEV.LINKLIB(BREXX)' "

local failed = {}

local function check(ok, what)
  if not ok then failed[#failed + 1] = what end
end

-- every position the Tab key reaches, as "row,column" (1-based)
local function tabstops(t)
  local stops = {}
  for _ = 1, 200 do
    t:tab()
    local r, c = t:cursor()
    stops[r .. "," .. c] = true
  end
  return stops
end

-- an input field starting at column `col` or right of it in row `row`
local function inputfrom(stops, row, col)
  for c = col, 80 do
    if stops[row .. "," .. c] then return true end
  end
  return false
end

local function color(t, row, col, want, what)
  local got = t:color(row, col)
  check(got == want, what .. ": color " .. got .. ", not " .. want)
end

local function hidden(t, value)
  check(not t:text():find(value, 1, true), value .. " is visible")
end

local function says(t, line, what)
  check(t:text():find(line, 1, true), what .. ": no '" .. line .. "'")
end

local function run(t, part)
  t:clear()
  t:type(BREXX .. "'" .. t.fixtures.TSOTEST .. "(SETCOLOR) " .. part .. "'"):enter()
end

-- rows and columns are those of the exec; the field data starts in
-- column 12
local function normal(t)
  run(t, "NORMAL")
  t:expect("SETCOLOR NORMAL")

  -- the cursor is in PNAM, protected and colored: typing is refused
  check(not pcall(t.type, t, "Z"), "PNAM: a protected field took input")

  hidden(t, "HIDNUM")
  hidden(t, "HIDNAME")
  color(t, 3, 12, "red", "PNUM")
  color(t, 4, 12, "turquoise", "PNAM")
  color(t, 5, 12, "yellow", "NNUM")
  color(t, 6, 12, "pink", "NNAM")
  color(t, 7, 12, "yellow", "HINUM")
  color(t, 8, 12, "white", "NUMF")
  color(t, 9, 12, "red", "PADD")
  color(t, 10, 12, "red", "FREE")
  color(t, 11, 12, "green", "HREP")

  local stops = tabstops(t)
  check(not stops["3,12"], "PNUM is an input field")
  check(not stops["4,12"], "PNAM is an input field")
  check(not stops["9,12"], "PADD is an input field after #PROT#HI#RED")
  check(stops["10,12"], "FREE is no input field")

  t:enter()
  t:expect("SETCOLOR NORMAL DONE")
  says(t, "ATTR PNUM=62000;", "PNUM keeps #PROT")
  says(t, "ATTR PNAM=62768;", "PNAM keeps #PROT")
  says(t, "ATTR NNUM=62988;", "NNUM keeps #NON")
  says(t, "ATTR NNAM=62220;", "NNAM keeps #NON")
  says(t, "ATTR HINUM=16053768;", "HINUM keeps #HI and #USCORE")
  says(t, "ATTR NUMF=63256;", "NUMF keeps #NUM and #HI")
  says(t, "ATTR PADD=62008;", "PADD gets #PROT and #HI")
  says(t, "ATTR FREE=61952;", "FREE")
  says(t, "ATTR HREP=15922176;", "HREP: #REVERSE replaces #USCORE, green stays")
  says(t, "ATTR HOFF=15790592;", "HOFF: X'F00000' takes the highlighting off")
  says(t, "DATA PNUM=[KEEPNUM]", "PNUM unchanged")
  says(t, "DATA PNAM=[KEEPNAME]", "PNAM unchanged")
end

local function static(t)
  run(t, "STATIC")
  t:expect("DYNAMIC")
  t:expect("SETCOLOR STATIC")

  check(not pcall(t.type, t, "Z"), "SPROT: a protected field took input")

  hidden(t, "HIDSTAT")
  color(t, 3, 12, "red", "SPROT")
  color(t, 4, 12, "pink", "SNON")
  color(t, 5, 12, "yellow", "SINP")
  color(t, 6, 12, "red", "SADD")

  local stops = tabstops(t)
  check(not stops["3,12"], "SPROT is an input field")
  check(stops["5,12"], "SINP is no input field")
  check(not stops["6,12"], "SADD is an input field after #PROT#HI#RED")

  t:enter()
  t:expect("SETCOLOR STATIC DONE")
  says(t, "DATA SPROT=[KEEPSTAT]", "SPROT unchanged")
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

-- the line area starts in column 2, the list line in column 8
local function protectedline(t, row, what)
  check(not inputfrom(tabstops(t), row, 8), what .. " is an input field")
end

-- the highlighting byte of an attribute, as FSS holds it: a terminal of
-- a test does not show it
local PLAIN, REVERSE, USCORE = "none", "reverse", "uscore"
local hilite = { [0] = PLAIN, [0xF0] = PLAIN, [0xF2] = REVERSE,
                 [0xF4] = USCORE }

local function peeked(t, tag, area, line)
  local a, l = t:text():match("PEEK " .. tag .. " AREA=(%d+) LINE=(%d+);")
  if not a then
    check(false, tag .. ": no attributes")
    return
  end
  local got = hilite[math.floor(tonumber(a) / 65536)]
  check(got == area, tag .. ": line area " .. tostring(got) .. ", not " .. area)
  got = hilite[math.floor(tonumber(l) / 65536)]
  check(got == line, tag .. ": list line " .. tostring(got) .. ", not " .. line)
end

local function list(t)
  run(t, "LIST")
  t:expect("ENTRY 05", { timeout = 30 })
  local top = rowof(t, "Top of Data")
  local entry = rowof(t, "ENTRY 03")
  local bottom = rowof(t, "End of Data")
  local cmd = rowof(t, "==>")

  -- the first and the last line are colored when they are shown
  color(t, top, 8, "blue", "Top of Data")
  color(t, bottom, 8, "blue", "End of Data")
  protectedline(t, top, "Top of Data")
  protectedline(t, bottom, "End of Data")

  tabto(t, entry)
  t:type("s"):enter()
  color(t, entry, 8, "yellow", "list line after S")
  color(t, entry, 2, "red", "line area after S")
  protectedline(t, entry, "list line after S")
  check(tabstops(t)[entry .. ",2"], "the line command column is no input field")

  -- the column still takes a line command, and RESET colors the line back
  tabto(t, entry)
  t:type("s"):enter()
  color(t, entry, 8, "yellow", "list line after a second S")
  tabto(t, cmd)
  t:type("RESET"):enter()
  color(t, entry, 8, "green", "list line after RESET")
  protectedline(t, entry, "list line after RESET")

  -- in a list a color without highlighting means none (FMTLIST). The
  -- list rows are counted from the one under the command line
  local function command(s)
    tabto(t, cmd)
    t:type(s):enter()
  end
  local function linecommand(row, s)
    tabto(t, row)
    t:type(s):enter()
  end
  local function peek(tag, row) command("PEEK " .. tag .. " " .. (row - 1)) end

  linecommand(entry, "h")
  peek("HIGH", entry)
  linecommand(entry, "s")
  peek("PLAIN", entry)

  -- the highlighted line moves, another one comes to its row
  linecommand(entry, "h")
  tabto(t, cmd)
  t:type("1"):pf(8)
  local moved = rowof(t, "ENTRY 03")
  check(moved < entry, "the list did not scroll")
  check(not t:screen()[entry]:find("ENTRY 03", 1, true), "ENTRY 03 did not move")
  peek("OTHER", entry)
  peek("MOVED", moved)
  command("RESET")
  peek("RESET", moved)

  t:pf(3)
  t:expect("SETCOLOR LIST DONE")
  peeked(t, "HIGH", REVERSE, USCORE)
  peeked(t, "PLAIN", PLAIN, PLAIN)
  peeked(t, "OTHER", PLAIN, PLAIN)
  peeked(t, "MOVED", REVERSE, USCORE)
  peeked(t, "RESET", PLAIN, PLAIN)
end

return function(t)
  t:logon()
  t:type("ALLOC F(RXLIB) DA('" .. t.fixtures.RXLIB .. "') SHR REUSE"):enter()
  normal(t)
  static(t)
  list(t)
  t:logoff()
  assert(#failed == 0, #failed .. " checks failed:\n  " ..
    table.concat(failed, "\n  "))
end
