-- STARGATE and the fixed text that stops its server, with a client that is
-- logged on and others that are not (#752). The server runs in this TSO
-- session, the clients in a job it submits. The server runs under the
-- installed BREXX (SUBMIT needs the TSO command environment), the clients
-- under the one deployed by `mbt deploy`.

return function(t)
  t:logon()
  t:type("ALLOC F(RXLIB) DA('" .. t.fixtures.RXLIB .. "') SHR REUSE"):enter()
  t:clear()
  t:type("BREXX '" .. t.fixtures.TSOTEST .. "(SGSRV)'"):enter()
  t:expect("CLIENT DONE", { timeout = 180 })
  local text = t:text()
  assert(text:find("CLIENT DONE 0 FAILED", 1, true), "checks failed:\n" .. text)
  t:logoff()
end
