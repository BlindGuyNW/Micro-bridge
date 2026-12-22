procedure asm_MCLOOP_BODY;

{ ******* Monte Carlo Simulation LOOP ******* }

begin
 asm

  XOR   EBX,EBX
  XOR   ESI,ESI
  XOR   EDI,EDI

  MOV   AX,DS                      { FOR STRING MOV INSTRUCTION. }
  MOV   ES,AX
  CLD

 {         **** RESET  CACHE HIT COUNTS **** }

  MOV   [WLTAB_HIT1_T03],0
  MOV   [WLTAB_HIT2_T03],0
  MOV   [WLTAB_NOHIT_T03],0
  MOV   [HPLAY_HIT1_T03],0
  MOV   [HPLAY_HIT2_T03],0
  MOV   [HPLAY_NOHIT_T03],0
  MOV   [SPLAY_HIT1_T03],0
  MOV   [SPLAY_HIT2_T03],0
  MOV   [SPLAY_NOHIT_T03],0
  MOV   [BUF7_HIT1_T03],0
  MOV   [BUF7_HIT2_T03],0
  MOV   [BUF7_NOHIT_T03],0
  MOV   [BUF6_HIT1_T03],0
  MOV   [BUF6_HIT2_T03],0
  MOV   [BUF6_NOHIT_T03],0
  MOV   [BUF5_HIT1_T03],0
  MOV   [BUF5_HIT2_T03],0
  MOV   [BUF5_NOHIT_T03],0
  MOV   [BUF4_HIT1_T03],0
  MOV   [BUF4_HIT2_T03],0
  MOV   [BUF4_NOHIT_T03],0
  MOV   [BUF3_HIT1_T03],0
  MOV   [BUF3_HIT2_T03],0
  MOV   [BUF3_NOHIT_T03],0
  MOV   [BUF2_HIT1_T03],0
  MOV   [BUF2_HIT2_T03],0
  MOV   [BUF2_NOHIT_T03],0

  MOV   AL,[SRCHBOTM_]
  CMP   [TRK_T03],AL                   { LAST N-TRICK ? }
  JLE   @INIT_3

 {         **** RESET  WLTABL BUFFER ****  NEED TO CLEAR EVERY TIME BEFORE EACH PLAY }

  MOV   ECX,65535                   { CLEAR WLTABL BUFFER }

@INIT_1:
  MOV   EAX,ECX
  SHL   EAX,4
  MOV   EBX,EAX
  ADD   EBX,EAX
  ADD   EBX,EAX
  MOV   word [EBX+BUFWLTAB1_T03],$FFFF
  MOV   word [EBX+BUFWLTAB2_T03],$FFFF
  MOV   EBX,ECX
  SHL   EBX,7
  MOV   word [EBX+BUFHPTAB1_T03],$FFFF
  MOV   word [EBX+BUFHPTAB2_T03],$FFFF
  DEC   ECX
  JNS   @INIT_1

 {         **** RESET  SPLAY BUFFER **** }

  MOV   ECX,65535

@INIT_2:
  XOR   EBX,EBX
  MOV   BX,CX
  SHL   EBX,6
  MOV   word [EBX+BUFFAREA1_T03+$6],$FFFF
  MOV   word [EBX+BUFFAREA2_T03+$6],$FFFF
  DEC   ECX
  JNS   @INIT_2

 {         **** RESET  LAST N-TRICK BUFFER ****  NEED TO CLEAR EVERY TIME BEFORE EACH PLAY }

@INIT_3:
  MOV   ECX,65535

@INIT_4:
  XOR   EBX,EBX
  MOV   BX,CX
  SHL   EBX,6
  MOV   word [EBX+BUF7AREA1_T03],$FFFF
  MOV   word [EBX+BUF6AREA1_T03],$FFFF
  MOV   word [EBX+BUF5AREA1_T03],$FFFF
  MOV   word [EBX+BUF4AREA1_T03],$FFFF
  MOV   word [EBX+BUF3AREA1_T03],$FFFF
  MOV   word [EBX+BUF2AREA1_T03],$FFFF
  MOV   word [EBX+BUF7AREA2_T03],$FFFF
  MOV   word [EBX+BUF6AREA2_T03],$FFFF
  MOV   word [EBX+BUF5AREA2_T03],$FFFF
  MOV   word [EBX+BUF4AREA2_T03],$FFFF
  MOV   word [EBX+BUF3AREA2_T03],$FFFF
  MOV   word [EBX+BUF2AREA2_T03],$FFFF
  DEC   ECX
  JNS   @INIT_4
  XOR   EBX,EBX


@A1:
  MOV   CX,[NSAMPLE_T03]
  DEC   CX

 { ******* Monte Carlo Simulation LOOP *******  CX: SIMULATION COUNTER }

@A5:
  PUSH  CX
  MOV   AX,[NSAMPLE_T03]
  SHR   AX,1
  CMP   AX,CX
  JNE   @A5_1
  MOV   [USEINFO_T03],1                { RESET USEINFO AFTER 50% SAMPLES HAS FINISHED }

@A5_1:
  CALL  asm_HGENP
  CALL  @SET_BOTH_FINESS_INFO       { SET BOTH FINESS INFORMATION }
  CALL  @CHK_SPECIAL_HAND           { CHECK SPECIAL FINESS PATTERN }

  XOR   BX,BX
  MOV   BL,[TSUIT_]
  SHL   BX,2
  CMP   word [EBX+NSUITP_T03],0        { NS SIDE HAS TRUMP ? }
  JE    @A5_1_1
  CMP   word [EBX+NSUITP_T03+2],0      { EW SIDE HAS TRUMP ? }
  JE    @A5_1_1
  INC   [BTSUM_T03]                    { BTSUM=BTSUM+1 IF BOTH SIDE HAVE TRUMP }

@A5_1_1:                            { / INITIALIZE ALPH-BETA TABLE / }
  CLD
  XOR   EAX,EAX
  MOV   EDI, offset ALPHBETA_T03       { ALPHBETA(13,4)=0 }
  MOV   ECX,26
  REP   STOSD
  XOR   EDI,EDI

  MOV   [FACTFLG_T03],0                { FACTFLG=0 }
  CALL  asm_CARDPLAY
  POP   CX

@A5_1_2F:                            { / SET RANKING FACTOR / }
  XOR   AX,AX
  XOR   BX,BX
  MOV   AL,[PSX_T03]
  MOV   BL,[PRX_T03]
  MOV   DL,13
  MUL   DL
  ADD   BL,AL
  SHL   BX,1
  ADD   word [EBX+FREQP_T03],4         { FREQP=FREQP+4 FOR 1ST RANK PLAY }
  INC   word [EBX+FTOP_T03]            { FTOP=FTOP+1 }

  MOV   ESI, offset PLE2_T03+$80
  CMP   byte [ESI+C_WIN_],$FF       { NO 2ND RANK PLAY ? }
  JNE   @A5_1_3
  CMP   [NTURN_T03],1                  { 2ND HAND PLAY ? }
  JNE   @A5_1_3
  CMP   [DECLSFLG_],1               { DECLARER SIDE ? }
  JNE   @A5_1_3
  MOV   AL, byte [PLEB_T03+C_TFLG_]
  SHR   AL,2
  CMP   AL,0                        { NEXT PLAY IS TRUMP LEAD FROM LONG SIDE ? }
  JE    @A5_1_3
  ADD   word [EBX+FREQP_T03],1         { FREQP=FREQP+1, ADD EXTRA POINT }

@A5_1_3:
  CMP   byte [ESI+C_WIN_],$FF       { WIN2(I)=-1 ? }
  JE    @A5_2
  MOV   AL, byte [ESI+C_PS_]
  MOV   BL, byte [ESI+C_PR_]
  MOV   DL,13
  MUL   DL
  ADD   BL,AL
  SHL   BX,1
  ADD   word [EBX+FREQP_T03],1         { FREQP=FREQP+1 FOR 4TH-10TH RANK PLAY }
  CMP   ESI, offset PLE2_T03+$70
  JL    @A5_1_4
  INC   word [EBX+FREQP_T03]           { FREQP=FREQP+2 FOR 3RD RANK PLAY }
  CMP   ESI, offset PLE2_T03+$80
  JL    @A5_1_4
  INC   word [EBX+FREQP_T03]           { FREQP=FREQP+3 FOR 2ND RANK PLAY }

@A5_1_4:
  SUB   ESI,$10
  CMP   ESI, offset PLE2_T03
  JGE   @A5_1_3

 {                                 / SET MAKE-DOWN FACTOR / }
@A5_2:
  XOR   DX,DX                       { DX: X=2 IF NON-DOUBLED PART SCORE }
  CMP   byte [CNTRCT_+2],0          {     X=0 OTHERWISE                 }
  JNE   @A5_2_1F
  CMP   byte [CNTRCT_],1
  JLE   @A5_2_1D
  CMP   byte [CNTRCT_],3
  JLE   @A5_2_1B
  CMP   byte [CNTRCT_+1],3
  JGE   @A5_2_1F
  MOV   DX,2
  JMP   @A5_2_1F

@A5_2_1B:
  CMP   byte [CNTRCT_+1],4
  JGE   @A5_2_1F
  MOV   DX,4
  JMP   @A5_2_1F

@A5_2_1D:
  CMP   byte [CNTRCT_+1],5
  JGE   @A5_2_1F
  MOV   DX,4

@A5_2_1F:
  XOR   ESI,ESI
  MOV   BX,102

@A5_2_2:
  CMP   word [EBX+ALPHBETA_T03],1      { ALPHA IS ON ? }
  JNE   @A5_2_2B
  INC   word [EBX+FMAKE_T03]           { FMAKE: MAKE COUNT IF DECLARER }
  JMP   @A5_2_2D                    {        DOWN COUNT IF DEFENDER }

@A5_2_2B:
  CMP   word [EBX+ALPHBETA_T03],2      { BETA IS ON ? }
  JNE   @A5_2_2D
  INC   word [EBX+FDOWN_T03]           { FDOWN: DOWN COUNT IF DECLARER }
                                    {        MAKE COUNT IF DEFENDER }
@A5_2_2D:
  CMP   [FACTFLG_T03],0
  JE    @A5_2_3
  CMP   word [EBX+ALPHBETA_T03],1      { ALPHA IS ON ? }
  JNE   @A5_2_2F
  CMP   [DECLSFLG_],1               { DECLARER SIDE ? }
  JNE   @A5_2_2E
  ADD   word [EBX+FWIN_T03],10         { FWIN=FWIN+10-X IF DECLARER }
  SUB   word [EBX+FWIN_T03],DX
  JMP   @A5_2_6

@A5_2_2E:
  ADD   word [EBX+FWIN_T03],3          { FWIN=FWIN+3 IF DEFENDER }
  JMP   @A5_2_6

@A5_2_2F:
  CMP   word [EBX+ALPHBETA_T03],2      { BETA IS ON ? }
  JNE   @A5_2_6
  CMP   [DECLSFLG_],0               { DEFENDER SIDE ? }
  JNE   @A5_2_2G
  ADD   word [EBX+FLOSE_T03],5         { FLOSE=FLOSE+5 IF DEFENDER }
  JMP   @A5_2_6

@A5_2_2G:
  ADD   word [EBX+FLOSE_T03],3         { FLOSE=FLOSE+3 IF DECLARE }
  JMP   @A5_2_6

@A5_2_3:
  CMP   word [EBX+ALPHBETA_T03],1      { ALPHA IS ON ? }
  JNE   @A5_2_4
  CMP   [DECLSFLG_],1               { DECLARER SIDE ? }
  JNE   @A5_2_3B
  ADD   word [EBX+FWIN_T03],8          { FWIN=FWIN+8-X  IF DECLARER AND ALLW0L0>=1 }
  SUB   word [EBX+FWIN_T03],DX
  CMP   [ALLW0L0_T03],1
  JGE   @A5_2_3A
  ADD   word [EBX+FWIN_T03],2          { FWIN=FWIN+10-X IF DECLARER AND ALLW0L0=0 }

@A5_2_3A:
  CMP   [USEINFO_T03],1
  JE    @A5_2_4
  ADD   word [EBX+FWIN_T03],6
  JMP   @A5_2_4

@A5_2_3B:
  ADD   word [EBX+FWIN_T03],5          { FWIN=FWIN+5  IF DEFENDER }
  CMP   [USEINFO_T03],1
  JE    @A5_2_4
  ADD   word [EBX+FWIN_T03],6

@A5_2_4:
  CMP   word [EBX+ALPHBETA_T03],2      { BETA IS ON ? }
  JNE   @A5_2_6
  CMP   [DECLSFLG_],1               { DECLARER SIDE ? }
  JNE   @A5_2_4B
  ADD   word [EBX+FLOSE_T03],8         { FLOSE=FLOSE+8-X  IF DECLARER AND ALLW0L0>=1 }
  SUB   word [EBX+FLOSE_T03],DX
  CMP   [ALLW0L0_T03],1
  JGE   @A5_2_4A
  ADD   word [EBX+FLOSE_T03],2         { FLOSE=FLOSE+10-X IF DECLARER AND ALLW0L0=0 }

@A5_2_4A:
  CMP   [USEINFO_T03],1
  JE    @A5_2_6
  ADD   word [EBX+FLOSE_T03],6
  JMP   @A5_2_6

@A5_2_4B:
  ADD   word [EBX+FLOSE_T03],5          { FLOSE=FLOSE+5  IF DEFENDER }
  CMP   [USEINFO_T03],1
  JE    @A5_2_6
  ADD   word [EBX+FLOSE_T03],6

@A5_2_6:
  SUB   BX,2
  JNS   @A5_2_2

 {    **** CHECK TIME LIMIT **** }

@A5_3:
  CMP   [NAMODE_],1                 { NAMODE=1: 1ST TRIALS COMPLETED. }
  JNE   @A5_9

  MOV   AL,[SRCHBOTM_]
  CMP   [TRK_T03],AL                   { LAST N-TRICK ? }
  JG    @A5_6
  MOV   EAX,[NBRANCH_T03]
  CMP   [TSUIT_],4
  JE    @A5_4
  CMP   EAX,[TMBRANCH_]
  JBE   @A5_9
  JMP   @A5_8

@A5_4:
  CMP   EAX,[NMBRANCH_]
  JBE   @A5_9
  JMP   @A5_8

@A5_6:
  MOV   EAX,[NEXPECT_T03]
  CMP   [TSUIT_],4
  JE    @A5_7
  CMP   EAX,[TMEXPECT_]
  JBE   @A5_9
  JMP   @A5_8

@A5_7:
  CMP   EAX,[NMEXPECT_]
  JBE   @A5_9

@A5_8:
  SUB   [NSAMPLE_T03],CX
  JMP   @RET

@A5_9:
  DEC   CX
  JNS   @A5

 { ******* END OF Monte Carlo Simulation LOOP ******* }

@RET:
  RET


 {=====< SET_BOTH_FINESS_INFO >=======================================

  FUNCTION: SET BOTH FINESS SUIT INFORMATION

  INPUT:
    NSUITP[0..3,0..3]
    RNKP[0..3,0..3]
    DECLSFLG
    PLYSIDE
    TSUIT
    BFKSIDE[0..3]   KEY CARD SIDE OF PREVIOUS SAMPLE

  OUTPUT:
    BFTYPE[0..3]    BOTH FINESS TYPE. 0=NON BOTH FINESS SUIT
                    1=AJ-KT TYPE, 2=KT-Q9 TYPE, 3=Q9-J8 TYPE
    BFTLEN[0..3]    TOTAL NUMBER OF BOTH FINESS SUIT IN DECLARER SIDE
    BFTLENOPP[0..3] TOTAL NUMBER OF BOTH FINESS SUIT IN DEFENDER SIDE
    BFKEY[0..3]     0=KEY CARD SIDE IS SAME AS PREVIOUS SAMPLE
                    1=KEY CARD SIDE IS DIFFERENT FROM PREVIOUS SAMPLE
    BFKSIDE[0..3]   KEY CARD SIDE OF CURRENT SAMPLE

 ==================================================================== }

@SET_BOTH_FINESS_INFO:
  MOV   dword [BFTYPE_T03],0           { RESET BFTYPE }
  MOV   dword [BFKEY_T03],0            { RESET BFKEY. NEED FOR CACHE TABLE }
  CMP   [DECLSFLG_],1               { PLYSIDE IS DECLARER SIDE ? }
  JE    @SBF_2
  RET

@SBF_2:
  MOV   SI,3

{ ********** SUIT LOOP **********  SI=3,2,1,0 (SUIT NO.) }

@SBF_3:
  CMP   [NTURN_T03],0                  { NTURN=0 ? }
  JE    @SBF_3_2
  XOR   BX,BX
  MOV   BL,[LEADP_T03]
  MOV   BL, byte [EBX+PSUIT_T03]
  CMP   BX,SI                       { LEAD SUIT ? }
  JE    @SBF_8

@SBF_3_2:
  MOV   BX,SI
  CMP   BL,[TSUIT_]                 { NOT TRUMP SUIT ? }
  JE    @SBF_8
  SHL   BX,2
  ADD   BL,[PLYSIDE_]
  CMP   byte [EBX+NSUITP_T03],2        { 2+CARD IN BOTH HANDS }
  JL    @SBF_8
  MOV   AL, byte [EBX+NSUITP_T03]
  XOR   BX,1
  CMP   byte [EBX+NSUITP_T03],2
  JL    @SBF_8
  ADD   AL, byte [EBX+NSUITP_T03]
  CMP   AL,5                        { 5+CARD IN THE COMBINED HAND ? }
  JL    @SBF_8
  MOV   byte [ESI+BFTLEN_T03],AL       { BFTLEN: TOTAL LENGTH OF DECLARER SIDE }

  XOR   BX,2
  CMP   byte [EBX+NSUITP_T03],1        { AT LEAST ONE CARD IN BOTH OPPONENTS ? }
  JL    @SBF_8
  MOV   AL, byte [EBX+NSUITP_T03]
  XOR   BX,1
  CMP   byte [EBX+NSUITP_T03],1
  JL    @SBF_8
  ADD   AL, byte [EBX+NSUITP_T03]
  MOV   byte [ESI+BFTLENOPP_T03],AL    { BFTLENOPP: TOTAL LENGTH OF DEFENDER SIDE }

  MOV   BX,SI
  SHL   BX,2
  ADD   BL,[PLYSIDE_]
  SHL   BX,1
  MOV   DX, word [EBX+RNKP_T03]
  XOR   BX,2
  MOV   AX, word [EBX+RNKP_T03]
  MOV   DH,AL

  MOV   byte [ESI+BFTYPE_T03],3        { CHECK TYPE 3 }
  AND   DX,$7F7F
  CMP   DX,$2448                    { Q9 - J8 ? }
  JE    @SBF_4
  CMP   DX,$4824                    { J8 - Q9 ? }
  JE    @SBF_4
  CMP   DX,$4428                    { Q8 - J9 ? }
  JE    @SBF_4
  CMP   DX,$2844                    { J9 - Q8 ? }
  JE    @SBF_4
  CMP   DX,$6408                    { Q98 - Jx ? }
  JE    @SBF_4
  CMP   DX,$864                     { Jx - Q98 ? }
  JE    @SBF_4
  CMP   DX,$468                     { Qx - J98 ? }
  JE    @SBF_4
  CMP   DX,$6804                    { J98 - Qx ? }
  JE    @SBF_4

  MOV   byte [ESI+BFTYPE_T03],2        { CHECK TYPE 2 }
  AND   DX,$3F3F
  CMP   DX,$1224                    { K10 - Q9 ? }
  JE    @SBF_4
  CMP   DX,$2412                    { Q9 - K10 ? }
  JE    @SBF_4
  CMP   DX,$2214                    { K9 - Q10 ? }
  JE    @SBF_4
  CMP   DX,$1422                    { Q10 - K9 ? }
  JE    @SBF_4
  CMP   DX,$3204                    { K109 - Qx ? }
  JE    @SBF_4
  CMP   DX,$432                     { Qx - K109 ? }
  JE    @SBF_4
  CMP   DX,$234                     { Kx - Q109 ? }
  JE    @SBF_4
  CMP   DX,$3402                    { Q109 - Kx ? }
  JE    @SBF_4

  MOV   byte [ESI+BFTYPE_T03],1        { CHECK TYPE 1 }
  AND   DX,$1F1F
  CMP   DX,$912                     { AJ - K10 ? }
  JE    @SBF_4
  CMP   DX,$1209                    { K10 - AJ ? }
  JE    @SBF_4
  CMP   DX,$110A                    { A10 - KJ ? }
  JE    @SBF_4
  CMP   DX,$A11                     { KJ - A10 ? }
  JE    @SBF_4
  CMP   DX,$1902                    { AJ10 - Kx ? }
  JE    @SBF_4
  CMP   DX,$219                     { Kx - AJ10 ? }
  JE    @SBF_4
  CMP   DX,$11A                     { Ax - KJ10 ? }
  JE    @SBF_4
  CMP   DX,$1A01                    { KJ10 - Ax ? }
  JE    @SBF_4
  MOV   byte [ESI+BFTYPE_T03],0        { RESET BFTYPE }
  JMP   @SBF_8

@SBF_4:
  MOV   BX,SI
  SHL   BX,2
  ADD   BL,[PLYSIDE_]
  XOR   BX,2
  MOV   AL, byte [EBX+NSUITP_T03]
  XOR   BX,1
  ADD   AL, byte [EBX+NSUITP_T03]
  CMP   AL,4
  JGE   @SBF_5                      { DEFENDERS HAVE 4+CARD IN COMBINATION ? }
  MOV   byte [ESI+BFTYPE_T03],0        { RESET BFTYPE }
  JMP   @SBF_8

@SBF_5:
  SHL   BX,1
  TEST  word [EBX+RNKP_T03],$1C
  JNZ   @SBF_6
  XOR   BX,2
  TEST  word [EBX+RNKP_T03],$1C
  JNZ   @SBF_6
  MOV   byte [ESI+BFTYPE_T03],0        { RESET BFTYPE }
  JMP   @SBF_8

@SBF_6:
  SHR   BX,1
  AND   BX,3                        { BL: DEFENDER'S SIDE WHO HAS KEY CARD }
  CMP   byte [ESI+BFKSIDE_T03],4       { FIRST SAMPLE. START BFKEY=0 }
  JE    @SBF_7
  CMP   byte [ESI+BFKSIDE_T03],5       { FIRST SAMPLE. START BFKEY=1 }
  JE    @SBF_6_2
  CMP   byte [ESI+BFKSIDE_T03],BL
  JE    @SBF_7

@SBF_6_2:
  MOV   byte [ESI+BFKEY_T03],1
  MOV   byte [ESI+BFKSIDE_T03],BL
  JMP   @SBF_8

@SBF_7:
  MOV   byte [ESI+BFKEY_T03],0
  MOV   byte [ESI+BFKSIDE_T03],BL

@SBF_8:
  DEC   SI
  JNS   @SBF_3
  RET

 {=====< CHK_SPECIAL_HAND >===========================================

  FUNCTION: CHECK SPECIAL FINESS PATTERN HAND

  1ST HAND-->    A9x..         Axx..          K9x..         Kxx..
             Qxx..   10x   Qxx..   10x    Qxx..   10x   Qxx..   10x
                 KJx..         KJ9..          AJx..         AJ9..

  CONVERT TO
                 A9x..         Axx..          K9x..         Kxx..
             Q10x..   xx   Q10x..   xx    Q10x..   xx   Q10x..   xx
                 KJx..         KJ9..          AJx..         AJ9..

  INPUT:
    NSUITP[0..3,0..3]
    RNKP[0..3,0..3]
    DECLSFLG
    NTURN
    PLEVELS_

  OUTPUT:
    RNKP[0..3,0..3]

 ==================================================================== }

@CHK_SPECIAL_HAND:
  CMP   [PLEVELS_],0                { PLEVEL=0 (DOUBLE DUMMY) ? }
  JE    @CSH_6
  CMP   [DECLSFLG_],1               { PLYSIDE IS DECLARER SIDE ? }
  JNE   @CSH_6
  CMP   [NTURN_T03],2                  { 3RD HAND PLAY ? }
  JNE   @CSH_6
  XOR   BX,BX
  MOV   BL,[LEADP_T03]
  MOV   CL, byte [EBX+PSUIT_T03]       { CL: SUIT }
  SHL   CL,2
  MOV   DI,0                        { DI: 0=1ST AND 2ND HAND PLAY LOW }
                                    {     1=1ST OR 2ND HAND PLAY 9    }
  CMP   byte [EBX+PRNK_T03],5          { 1ST HAND PLAYS 8 OR LOWER CARD ? }
  JL    @CSH_6
  JG    @CSH_1
  MOV   DI,1

@CSH_1:
  SHL   BX,2
  MOV   BL, byte [EBX+SIDE_+1]
  CMP   byte [EBX+PRNK_T03],5          { 2ND HAND PLAYS 8 OR LOWER CARD ? }
  JL    @CSH_6
  JG    @CSH_2
  MOV   DI,1

@CSH_2:
  ADD   BL,CL
  CMP   byte [EBX+NSUITP_T03],2        { 2ND HAND HAS 10x DOUBLETON ? }
  JNE   @CSH_6
  SHL   BX,1
  TEST  word [EBX+RNKP_T03],$10
  JZ    @CSH_6
  XOR   BX,2
  TEST  word [EBX+RNKP_T03],4          { 4TH HAND HAS Qxx.. ? }
  JZ    @CSH_6
  SHR   BX,1
  CMP   byte [EBX+NSUITP_T03],3
  JL    @CSH_6

  MOV   BL,[LEADP_T03]
  ADD   BL,CL
  CMP   byte [EBX+NSUITP_T03],3
  JL    @CSH_6
  SHL   BX,1
  MOV   AX, word [EBX+RNKP_T03]        { AX: 1ST HAND }
  XOR   BX,2
  MOV   DX, word [EBX+RNKP_T03]        { DX: 3RD HAND }
  SHR   BX,1
  CMP   byte [EBX+NSUITP_T03],3
  JL    @CSH_6
  TEST  AX,3                        { 1ST HAND HAS A OR K ? }
  JZ    @CSH_6
  TEST  DX,3                        { 3RD HAND HAS A OR K ? }
  JZ    @CSH_6
  TEST  DX,8                        { 3RD HAND HAS J ? }
  JZ    @CSH_6
  OR    AX,DX
  CMP   DI,1
  JE    @CSH_2_2
  TEST  DX,$20                      { 1ST OR 3RD HAND HAS 9 ? }
  JZ    @CSH_6
  JMP   @CSH_3
  
@CSH_2_2:
  TEST  DX,$40                      { 1ST OR 3RD HAND HAS 8 ? }
  JZ    @CSH_6

@CSH_3:                             { *** CHANGE 10'S POSITION *** }
  XOR   BX,BX
  MOV   BL,[LEADP_T03]
  MOV   CL, byte [EBX+PSUIT_T03]       { CL: SUIT }
  SHL   CL,2
  SHL   BX,2
  MOV   BL, byte [EBX+SIDE_+1]
  ADD   BL,CL
  SHL   BX,1
  MOV   AX, word [EBX+RNKP_T03]        { AX: 2ND HAND }
  XOR   BX,2
  MOV   DX, word [EBX+RNKP_T03]        { DX: 4TH HAND }
  MOV   SI,24

@CSH_4:
  TEST  word [ESI+MASK1_],DX
  JNZ   @CSH_5
  SUB   SI,2
  JNS   @CSH_4
  JMP   @CSH_6                      { IMPOSSIBLE CASE }

@CSH_5:
  MOV   CX, word [ESI+MASK1_]
  XOR   DX,CX                       { MOV LOWEST CARD TO 2ND HAND }
  OR    DX,$10                      { ADD 10 TO 4TH HAND }
  XOR   AX,$10
  OR    AX,CX
  MOV   word [EBX+RNKP_T03],DX
  XOR   BX,2
  MOV   word [EBX+RNKP_T03],AX

@CSH_6:
  RET

 end;
end;

