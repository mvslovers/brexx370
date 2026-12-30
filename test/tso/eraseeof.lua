-- A field cleared with Erase EOF on a real 3270 (#750). The terminal sends
-- such a field as its address with no data; when it was the last field of
-- the input stream, FSS left it out and the exec got the old contents.
-- The driver has no Erase EOF key: nulls typed over the whole field give
-- the same stream, for a terminal never sends a null. The BREXX called is
-- the one deployed by `mbt deploy` (the BREXX command of the stand is the
-- installed one).

local BREXX = "CALL 'BREXX370.DEV.LINKLIB(BREXX)' "

local ERASED = string.rep("\0", 8)

-- the fields are in rows 3, 4 and 5; the cursor starts in the first
local function fill(t, fa, fb, fc)
  if fa then t:type(fa) end
  if fb then
    while t:cursor() ~= 4 do t:tab() end
    t:type(fb)
  end
  if fc then
    while t:cursor() ~= 5 do t:tab() end
    t:type(fc)
  end
end

local rounds = {
  { { nil, nil, ERASED },        "FA=[ALPHAONE] FB=[BRAVOTWO] FC=[]" },
  { { "NEWFIRST", nil, ERASED }, "FA=[NEWFIRST] FB=[BRAVOTWO] FC=[]" },
  { { nil, ERASED, ERASED },     "FA=[ALPHAONE] FB=[] FC=[]" },
  { { nil, ERASED, "NEWTHIRD" }, "FA=[ALPHAONE] FB=[] FC=[NEWTHIRD]" },
  { { nil, nil, nil },           "FA=[ALPHAONE] FB=[BRAVOTWO] FC=[CHARLIE3]" },
}

return function(t)
  t:logon()
  t:type("ALLOC F(RXLIB) DA('" .. t.fixtures.RXLIB .. "') SHR REUSE"):enter()
  t:clear()
  t:type(BREXX .. "'" .. t.fixtures.TSOTEST .. "(ERASEEOF)'"):enter()
  for n, round in ipairs(rounds) do
    t:expect("ROUND " .. n)
    fill(t, round[1][1], round[1][2], round[1][3])
    t:enter()
  end
  t:expect("ERASEEOF DONE")

  local failed = {}
  for n, round in ipairs(rounds) do
    local want = "ROUND " .. n .. " " .. round[2]
    if not t:text():find(want, 1, true) then
      failed[#failed + 1] = want
    end
  end
  local screen = t:text()
  t:logoff()
  assert(#failed == 0, "missing:\n  " .. table.concat(failed, "\n  ") ..
    "\nthe screen:\n" .. screen)
end
