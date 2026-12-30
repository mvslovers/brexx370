TSTFREE  TITLE 'FREE STORAGE OF THE REGION IN KB (#749)'
* --------------------------------------------------------------------
*   TEST HELPER FOR TEST/EXITLVL.REXX.
*
*   A TSO COMMAND THAT ENDS WITH THE FREE STORAGE OF THE REGION IN KB
*   WHEN IT IS GIVEN AN OPERAND (TSTFREE KB), AND WITH RC 0 WITHOUT
*   ONE, AS WHEN MBT RUNS IT AS A TEST MODULE. IT TAKES EVERY FREE AREA OF 4 KB AND MORE WITH A CONDITIONAL
*   GETMAIN, LARGEST FIRST, ADDS THE LENGTHS AND GIVES ALL OF THEM
*   BACK. A CONDITIONAL GETMAIN THAT FAILS IS SILENT, SO NOTHING IS
*   WRITTEN. NORENT.
* --------------------------------------------------------------------
TSTFREE  CSECT
         STM   R14,R12,12(R13)
         LR    R12,R15
         USING TSTFREE,R12
         SR    R4,R4               BYTES, AND THE RC WITHOUT OPERAND
         LTR   R1,R1
         BZ    RETURN
         L     R2,0(,R1)           COMMAND BUFFER, OR THE PARM FIELD
         LH    R3,0(,R2)           ITS LENGTH
         LA    R6,4
         SR    R3,R6               LENGTH OF THE TEXT
         BNP   RETURN              PARM='' AND CALL: NOTHING THERE
         CH    R3,2(,R2)           TEXT PAST THE COMMAND NAME?
         BNH   RETURN              NO OPERAND
         SR    R5,R5               OFFSET INTO THE TABLE
GET      C     R5,=A(AREAS*8)
         BNL   GIVE
         GETMAIN VC,LA=MINMAX,A=ANSWER
         LTR   R15,R15
         BNZ   GIVE
         LM    R2,R3,ANSWER        ADDRESS AND LENGTH
         LA    R6,TABLE(R5)
         STM   R2,R3,0(R6)
         AR    R4,R3
         LA    R5,8(,R5)
         B     GET
GIVE     LTR   R5,R5
         BZ    RETURN
         S     R5,=F'8'
         LA    R6,TABLE(R5)
         LM    R2,R3,0(R6)
         FREEMAIN R,LV=(R3),A=(R2)
         B     GIVE
RETURN   SRL   R4,10
         L     R14,12(,R13)
         LR    R15,R4
         LM    R0,R12,20(R13)
         BR    R14
         LTORG
MINMAX   DC    A(4096,X'FFFFF8')
ANSWER   DS    2F
AREAS    EQU   512
TABLE    DS    (AREAS*2)F
R0       EQU   0
R1       EQU   1
R2       EQU   2
R3       EQU   3
R4       EQU   4
R5       EQU   5
R6       EQU   6
R12      EQU   12
R13      EQU   13
R14      EQU   14
R15      EQU   15
         END   TSTFREE
