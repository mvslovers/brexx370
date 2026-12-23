say '----------------------------------------'
say 'File mult64.rexx'
/* Integer products outside the 32-bit range (#724).                    */
/* Lmult checks its 64-bit product against INT32_MIN..INT32_MAX; a      */
/* compiler that gets that range test wrong stores every product below  */
/* -2^31 as its low 32 bits (cc370 up to 1.6.4, cc370#1031). Products   */
/* above 2^31-1 and the two limits themselves must come out right too.  */
/* A product is compared as text (==): SAY prints exactly this.         */
say 'Testing MULT64 ...'

fail_count=0
Signal On Syntax

/* the table of #724 */
Call ver -1073741825 * 2   , '-2147483650'            ,  1
Call ver 100000 * -100000  , '-10000000000'           ,  2
Call ver -2147483648 * 1   , '-2147483648'            ,  3
Call ver 2147483647 * 2    , '4294967294'             ,  4
Call ver 46341 * 46341     , '2147488281'             ,  5

/* just below -2^31, and right at it */
Call ver -46341 * 46341    , '-2147488281'            ,  6
Call ver 46341 * -46341    , '-2147488281'            ,  7
Call ver -1073741824 * 2   , '-2147483648'            ,  8
Call ver 2 * -1073741824   , '-2147483648'            ,  9
Call ver 1 * -2147483648   , '-2147483648'            , 10
Call ver 2147483647 * -1   , '-2147483647'            , 11
Call ver -2147483647 * 1   , '-2147483647'            , 12
Call ver -65536 * 32768    , '-2147483648'            , 13
Call ver -65536 * 32769    , '-2147549184'            , 14

/* low 32 bits of the product are 0, 2 or positive: a wrong store shows */
Call ver -2147483648 * 2   , '-4294967296'            , 15
Call ver -2147483647 * 2   , '-4294967294'            , 16
Call ver -65536 * 65536    , '-4294967296'            , 17
Call ver -2147483648 * 4   , '-8589934592'            , 18
Call ver 3 * -2147483647   , '-6442450941'            , 19

/* above 2^31-1, and at the limit */
Call ver 2147483647 * 1    , '2147483647'             , 20
Call ver -2147483648 * -1  , '2147483648'             , 21
Call ver -46341 * -46341   , '2147488281'             , 22
Call ver 65536 * 65536     , '4294967296'             , 23
Call ver -65536 * -65536   , '4294967296'             , 24

/* the same through variables (no literal in the product) */
a=-1073741825; b=2
Call ver a * b             , '-2147483650'            , 25
a=100000; b=-100000
Call ver a * b             , '-10000000000'           , 26
a=-2147483648; b=1
Call ver a * b             , '-2147483648'            , 27
a=-2147483647; b=3
Call ver a * b             , '-6442450941'            , 28

/* the result used on: sign, a further product, the result as an operand */
p=-1073741825 * 2
Call ver p < 0             , 1                        , 29
Call ver p - -2147483650   , 0                        , 30
Call ver p + 2147483650    , 0                        , 31
Call ver -p                , '2147483650'             , 32
Call ver p * 1             , '-2147483650'            , 33
Call ver p * -1            , '2147483650'             , 34
Call ver abs(p)            , '2147483650'             , 35
Call ver sign(p)           , '-1'                     , 36

/* division and remainder of a product below -2^31 */
q=100000 * -100000
Call ver q % 100000        , '-100000'                , 37
Call ver q // 100000       , '0'                      , 38
Call ver q % 7             , '-1428571428'            , 39
Call ver q // 7            , '-4'                     , 40
Call ver q / -100000       , '100000'                 , 41
Call ver q % -7            , '1428571428'             , 42
Call ver q // -7           , '-4'                     , 43
Call ver (-1073741825 * 2) % 2 , '-1073741825'        , 44
Call ver (-1073741825 * 2) // 2, '0'                  , 45

Call over

over:
Parse Arg how
say 'Done mult64.rexx'
If how<>'' Then Do
  Say how
  Exit 12
  End
Exit fail_count

syntax:
say 'Unexpected syntax error in line' sigl
fail_count=fail_count+1
Call over 'premature end'

ver:
If arg(1)==arg(2) Then Return
say 'failed in test' arg(3)':' sourceline(sigl)
say 'expected:' arg(2)
say '   found:' arg(1)
fail_count=fail_count+1
Return
