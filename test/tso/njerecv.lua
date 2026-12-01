-- __NJERECEIVE in the TSO foreground (#679, #680). NJE38 gave a blank
-- entry before the first message there, which came as a #MSG with 120
-- blanks, and the receive that ended without a message left the text of the
-- one before in _DATA. Needs the NJE38 started task: without it the exec
-- says so and the test is skipped.

return function(t)
  t:logon()
  t:clear()
  t:type("BREXX '" .. t.fixtures.TSOTEST .. "(NJERECVL)'"):enter()
  t:expect("READY", { timeout = 90 })
  local text = t:text()
  if text:find("NJEL skipped", 1, true) then
    print("NJE38 is not active .. SKIPPED")
    t:logoff()
    return
  end
  assert(text:find("NJEL done", 1, true), "exec did not end:\n" .. text)
  assert(text:find("NJEL first event 1", 1, true), "no message:\n" .. text)
  local first = text:match("NJEL first %[(.-)%]")
  assert(first and first:find("LINE MODE TEXT", 1, true),
         "first message is not the text:\n" .. text)
  assert(text:find("NJEL end event 3", 1, true), "no timeout:\n" .. text)
  assert(text:find("NJEL end length 0", 1, true), "_DATA not empty:\n" .. text)
  t:logoff()
end
