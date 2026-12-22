/* REXX */
call LISTDSI "'BREXX.RXLIB'"
say sysdsname sysdsorg
call LISTDSI "'SYS2.PROCLIB'"
say sysdsname sysdsorg
call LISTDSI "exec"
say sysdsname sysdsorg
