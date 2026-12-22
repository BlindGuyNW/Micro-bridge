procedure asm_MCLOOP_NO_THREAD;
begin
 asm

 { **** RESET CALL COUNTS AND RANDOM NUMBER WHEN FIX RANDOM NUMBER MODE **** }
 {      THIS RESET IS DONE TO GUARANTEE REPRODUCIBILITY. }

  MOV   [NEXPECT_],0
  MOV   [NBRANCH_],0
  CMP   [R1SEEDO_],12345            { FIX RANDOM NUMBER MODE ? }
  JNE   @A3_1
  MOV   AX,[R1SEEDO_]
  MOV   [R1SEED_],AX
  MOV   AX,[R2SEEDO_]
  MOV   [R2SEED_],AX

 { **** INITIALIZE RESULT TABLE **** }

@A3_1:
  CLD
  XOR   EAX,EAX
  MOV   EDI, offset FREQP_          { FREQP(13,4)=0 }
  MOV   ECX,26
  REP   STOSD
  MOV   EDI, offset FTOP_           { FTOP(13,4)=0 }
  MOV   ECX,26
  REP   STOSD
  MOV   EDI, offset FMAKE_          { FMAKE(13,4)=0 }
  MOV   ECX,26
  REP   STOSD
  MOV   EDI, offset FDOWN_          { FDOWN(13,4)=0 }
  MOV   ECX,26
  REP   STOSD
  MOV   EDI, offset FWIN0_          { FWIN0(13,4)=0 }
  MOV   ECX,26
  REP   STOSD
  MOV   EDI, offset FWINT_          { FWINT(13,4)=0 }
  MOV   ECX,26
  REP   STOSD
  MOV   EDI, offset FWIN_           { FWIN(13,4)=0 }
  MOV   ECX,26
  REP   STOSD
  MOV   EDI, offset FLOSE0_         { FLOSE0(13,4)=0 }
  MOV   ECX,26
  REP   STOSD
  MOV   EDI, offset FLOSE_          { FLOSE(13,4)=0 }
  MOV   ECX,26
  REP   STOSD
  MOV   EDI, offset FFREQ_          { FFREQ(13,4)=0 }
  MOV   ECX,26
  REP   STOSD
  MOV   EDI, offset FFTOT_          { FFTOT(13,4)=0 }
  MOV   ECX,26
  REP   STOSD
  MOV   EDI, offset FFINE_          { FFINE(13,4)=0 }
  MOV   ECX,26
  REP   STOSD
  MOV   EDI, offset WEHALF_         { WEHALF(13,4)=0 }
  MOV   ECX,26
  REP   STOSD
  MOV   EDI, offset LEHALF_         { LEHALF(13,4)=0 }
  MOV   ECX,26
  REP   STOSD
  MOV   EDI, offset GAMMA_          { GAMMA(13,4)=0 }
  MOV   ECX,26
  REP   STOSD
  MOV   EDI, offset PFACT1_         { PFACT1(13,4)=0 }
  MOV   ECX,26
  REP   STOSD
  XOR   EDI,EDI

  MOV   [BTSUM_],0                  { BTSUM=0 }
  MOV   [ALLW0L0_],3                { ALLW0L0=3 IF ALL PLAY LINES ARE WIN0+LOSE0=TRK+1 }
                                    {        =2 ONLY ONE EXCEPTION. }
                                    {        =1 ONLY TWO EXCEPTIONS. }
                                    {        =0 THREE OR MORE EXCEPTIONS. }
  MOV   [ALLW1L1_],3                { ALLW1L1=3 IF ALL PLAY LINES ARE WIN+LOSE=TRK+1 }
                                    {        =2 ONLY ONE EXCEPTION. }
                                    {        =1 ONLY TWO EXCEPTION. }
                                    {        =0 THREE OR MORE EXCEPTIONS. }
  MOV   [USEINFO_],1                { USEINFO=1: Use bid info. and signal info.}
  MOV   dword [BFKSIDE_],$4040404   { INITIALIZE KEY CARD SIDE OF BOTH FINESS SUIT }

 {******** SET NSAMPLE ********* }

  CMP   [TRK_],12                   { OPENING LEAD ? }
  JNE   @A3_2
  CMP   [NTURN_],0
  JNE   @A3_2
  MOV   CX,[NSAMPLEP_]              { NSAMPLE=NSAMPLEP OR TSAMPLEP IF OPENING LEAD }
  MOV   DX,[TSAMPLEP_]
  JMP   @A3_5

@A3_2:
  MOV   AL,[PLYSIDE_]
  CMP   AL,[DUMMY_]                 { DUMMY ? }
  JNE   @A3_2_2
  CMP   [NTURN_],0
  JE    @A3_2_2                     { 2-4TH HAND ? }
  XOR   BX,BX
  MOV   BL,[LEADP_]
  MOV   BL, byte [EBX+PSUIT_]
  SHL   BX,2
  ADD   BL,[DUMMY_]
  CMP   byte [EBX+NSUITO_],1        { SINGLETON IN DUMMY HAND ? }
  JNE   @A3_2_2
  MOV   CX,32                       { NSAMPLE=32 }
  MOV   DX,32
  JMP   @A3_5

@A3_2_2:
  MOV   AL,[SRCHBOTM_]
  CMP   [TRK_],AL                   { LAST N-TRICK ? }
  JG    @A3_3
  MOV   CX,[NSAMPLEL_]              { NSAMPLE=NSAMPLEL OR TSAMPLEL IF LAST N-TRICK }
  MOV   DX,[TSAMPLEL_]
(**********************
  CMP   [TRK_],AL                   { LAST N-TRICK -1 ? }
  JE    @A3_5
  SHL   CX,1                        { x2 SAMPLES AFTER LAST N-1 TRICKS }
  SHL   DX,1
***********************)
  JMP   @A3_5

@A3_3:
  XOR   BX,BX
  MOV   BL,[TRK_]
  SHL   BX,2
  ADD   BL,[NTURN_]
  CMP   [TSUIT_],4                  { NOTRUMP ? }
  JE    @A3_4
  MOV   AL, byte [EBX+NSRT_]
  JMP   @A3_4B

@A3_4:
  MOV   AL, byte [EBX+NSRN_]

@A3_4B:
  CMP   AL,1
  JNE   @A3_4C
  MOV   CX,[NSAMPLE1_]              { NSAMPLE=NSAMPLE1 OR TSAMPLE1 IF SEARCH DEPTH=1 }
  MOV   DX,[TSAMPLE1_]
  JMP   @A3_5

@A3_4C:
  CMP   AL,2
  JNE   @A3_4D
  MOV   CX,[NSAMPLE2_]              { NSAMPLE=NSAMPLE2 OR TSAMPLE2 IF SEARCH DEPTH=2 }
  MOV   DX,[TSAMPLE2_]
  JMP   @A3_5

@A3_4D:
  CMP   AL,3
  JNE   @A3_4E
  MOV   CX,[NSAMPLE3_]              { NSAMPLE=NSAMPLE3 OR TSAMPLE3 IF SEARCH DEPTH=3 }
  MOV   DX,[TSAMPLE3_]
  JMP   @A3_5

@A3_4E:
  CMP   AL,4
  JNE   @A3_4F
  MOV   CX,[NSAMPLE4_]              { NSAMPLE=NSAMPLE4 OR TSAMPLE4 IF SEARCH DEPTH=4 }
  MOV   DX,[TSAMPLE4_]
  JMP   @A3_5

@A3_4F:
  CMP   AL,5
  JNE   @A3_4G
  MOV   CX,[NSAMPLE5_]              { NSAMPLE=NSAMPLE5 OR TSAMPLE5 IF SEARCH DEPTH=5 }
  MOV   DX,[TSAMPLE5_]
  JMP   @A3_5

@A3_4G:
  MOV   CX,[NSAMPLE6_]              { NSAMPLE=NSAMPLE6 OR TSAMPLE6 IF SEARCH DEPTH=6 }
  MOV   DX,[TSAMPLE6_]

@A3_5:
  CMP   [TSUIT_],4
  JE    @A4
  MOV   CX,DX
  CMP   [DSD4_],1
  JNE   @A4
  MOV   AL,[SRCHBOTM_]
  CMP   [TRK_],AL                   { LAST N-TRICK ? }
  JLE   @A4
(***********************************  2017/1/22
  CMP   [NTURN_],2                  { 4TH HAND PLAY ? }
  JLE   @A3_5_4
  XOR   BX,BX
  MOV   BL,[LEADP_]
  MOV   BL, byte [EBX+PSUIT_]
  SHL   BX,2
  ADD   BL,[PLYSIDE_]
  CMP   byte [EBX+NSUITO_],0        { 4TH HAND PLAY IS DISCARD OR RUFF ? }
  JE    @A3_5_4
  JMP   @A4
************************************)
@A3_5_4:
  CMP   [TRK_],12                   { OPENING LEAD ? }
  JNE   @A3_6
  CMP   [NTURN_],0
  JNE   @A3_6
  JMP   @A4

@A3_6:                              { IF DynamicSearchDepth4 IS ON             }
  SHR   DX,2                        { NSAMPLE OF DECLARER'S PLAY REDUCE TO 75% }
  SUB   CX,DX

@A4:
  MOV   [NEXMAX_],0                 { NEXMAX=0 IF NON DYMAMIC SEARCH DEPTH 4 MODE }
  MOV   [NSAMPLE_],CX
  DEC   CX

 { ******* Monte Carlo Simulation LOOP *******  CX: SIMULATION COUNTER }

@A5:
  PUSH  CX
                                    { CALL Application.ProcessMessage 16-17 TIMES }
  MOV   AX,[NSAMPLE_]               { DURING THINKING LOOP. THIS ENABLES SMOOTH   }
  SHR   AX,4                        { WINDOW MOVING AND AVOID WHITE-OUT OF MENU   }
  MOV   BX,17                       { BAR ON WINDOWS XP }
  XOR   DX,DX

@A5_0B:
  ADD   DX,AX
  CMP   DX,CX
  JE    @A5_0D
  DEC   BX
  JNS   @A5_0B
  JMP   @A5_1

@A5_0D:
  CALL  InvokeProcessMessage

@A5_1:
  CALL  asm_HGENP
  CALL  @SET_BOTH_FINESS_INFO       { SET BOTH FINESS INFORMATION }
  CALL  @CHK_SPECIAL_HAND           { CHECK SPECIAL FINESS PATTERN }

  XOR   BX,BX
  MOV   BL,[TSUIT_]
  SHL   BX,2
  CMP   word [EBX+NSUITP_],0        { NS SIDE HAS TRUMP ? }
  JE    @A5_1_1
  CMP   word [EBX+NSUITP_+2],0      { EW SIDE HAS TRUMP ? }
  JE    @A5_1_1
  INC   [BTSUM_]                    { BTSUM=BTSUM+1 IF BOTH SIDE HAVE TRUMP }

@A5_1_1:                            { / INITIALIZE ALPH-BETA TABLE / }
  CLD
  XOR   EAX,EAX
  MOV   EDI, offset ALPHBETA_       { ALPHBETA(13,4)=0 }
  MOV   ECX,26
  REP   STOSD
  XOR   EDI,EDI

  MOV   [FACTFLG_],0                { FACTFLG=0 }

{*********** DYNAMIC DEPTH CONTROL ******************************************}
  CMP   [DSD4_],1                   { DynamicSearchDepth4 is on ?}
  JNE   @A5_1_2E

  POP   CX
  PUSH  CX
  ADD   CX,4
  CMP   CX,[NSAMPLE_]               { 1-4TH LOOP ? }
  JL    @A5_1_2E
  MOV   AL,[SRCHBOTM_]
  CMP   [TRKSTART_],AL              { LAST N-TRICK ? }
  JLE   @A5_1_2E
  CMP   [TSUIT_],4                  { TRUMP CONTRACT ? }
  JE    @A5_1_2E
  CMP   [NSERCH_],3                 { NSERCH=3 ? }
  JNE   @A5_1_2E
(***********************************  2017/1/22
  CMP   [NTURN_],2                  { 4TH HAND PLAY ? }
  JLE   @A5_1_2
  XOR   BX,BX
  MOV   BL,[LEADP_]
  MOV   BL, byte [EBX+PSUIT_]
  SHL   BX,2
  ADD   BL,[PLYSIDE_]
  CMP   byte [EBX+NSUITO_],0        { 4TH HAND PLAY IS DISCARD OR RUFF ? }
  JE    @A5_1_2
  JMP   @A5_1_2E
************************************)
@A5_1_2:
  CMP   [TRK_],12                   { OPENING LEAD ? }
  JNE   @A5_1_2A
  CMP   [NTURN_],0
  JNE   @A5_1_2A
  JMP   @A5_1_2E

@A5_1_2A:
  INC   [NSERCH_]
  CALL  asm_CARDPLAY
  DEC   [NSERCH_]
  POP   CX

  MOV   AX,CX
  ADD   AX,4
  CMP   AX,[NSAMPLE_]               { 4TH LOOP ? }
  JNE   @A5_1_2F

  MOV   EAX,[TMEXPECT_]
  SHR   EAX,10
  CMP   [NTURN_],0                  { 1ST HAND PLAY ? }
  JE    @A5_1_2C
  CMP   [NTURN_],1                  { 2ND HAND PLAY ? }
  JE    @A5_1_2B
  SHR   AX,1                        { 3RD/4TH HAND PLAY }
  JMP   @A5_1_2C

@A5_1_2B:                           { 2ND HAND PLAY }
  MOV   DX,AX
  SHR   DX,2
  SUB   AX,DX

@A5_1_2C:
  XOR   DX,DX
  MOV   BX,[NSAMPLE_]
  DIV   BX
  MOV   EDX,[NEXPECT_]
  SHR   EDX,12                      { DIV BY 1024*4 }
  MOV   [NEXMAX_],AX
  MOV   [NEXEXP_],DX
  CMP   AX,DX                       { 1-LEVEL DEEPER IF  }
  JL    @A5_1_2D                    { 4/4*TMEXPECT/NSAMPLE > NEXPECT/1024/4 (1ST HAND) }
  INC   [NSERCH_]                   { 3/4*TMEXPECT/NSAMPLE > NEXPECT/1024/4 (2ND HAND) }
  JMP   @A5_1_2F                    { 2/4*TMEXPECT/NSAMPLE > NEXPECT/1024/4 (3RD/4TH HAND) }

@A5_1_2D:
  MOV   DX,[TSAMPLE3_]
  SHR   DX,2
  ADD   [NSAMPLE_],DX
  ADD   CX,DX
  JMP   @A5_1_2F

{****************************************************************************}

@A5_1_2E:
  CALL  asm_CARDPLAY
  POP   CX

@A5_1_2F:                            { / SET RANKING FACTOR / }
  XOR   AX,AX
  XOR   BX,BX
  MOV   AL,[PSX_]
  MOV   BL,[PRX_]
  MOV   DL,13
  MUL   DL
  ADD   BL,AL
  SHL   BX,1
  ADD   word [EBX+FREQP_],4         { FREQP=FREQP+4 FOR 1ST RANK PLAY }
  INC   word [EBX+FTOP_]            { FTOP=FTOP+1 }

  MOV   ESI, offset PLE2_+$80
  CMP   byte [ESI+C_WIN_],$FF       { NO 2ND RANK PLAY ? }
  JNE   @A5_1_3
  CMP   [NTURN_],1                  { 2ND HAND PLAY ? }
  JNE   @A5_1_3
  CMP   [DECLSFLG_],1               { DECLARER SIDE ? }
  JNE   @A5_1_3
  MOV   AL, byte [PLEB_+C_TFLG_]
  SHR   AL,2
  CMP   AL,0                        { NEXT PLAY IS TRUMP LEAD FROM LONG SIDE ? }
  JE    @A5_1_3
  ADD   word [EBX+FREQP_],1         { FREQP=FREQP+1, ADD EXTRA POINT }

@A5_1_3:
  CMP   byte [ESI+C_WIN_],$FF       { WIN2(I)=-1 ? }
  JE    @A5_2
  MOV   AL, byte [ESI+C_PS_]
  MOV   BL, byte [ESI+C_PR_]
  MOV   DL,13
  MUL   DL
  ADD   BL,AL
  SHL   BX,1
  ADD   word [EBX+FREQP_],1         { FREQP=FREQP+1 FOR 4TH-10TH RANK PLAY }
  CMP   ESI, offset PLE2_+$70
  JL    @A5_1_4
  INC   word [EBX+FREQP_]           { FREQP=FREQP+2 FOR 3RD RANK PLAY }
  CMP   ESI, offset PLE2_+$80
  JL    @A5_1_4
  INC   word [EBX+FREQP_]           { FREQP=FREQP+3 FOR 2ND RANK PLAY }

@A5_1_4:
  SUB   ESI,$10
  CMP   ESI, offset PLE2_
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
  CMP   word [EBX+ALPHBETA_],1      { ALPHA IS ON ? }
  JNE   @A5_2_2B
  INC   word [EBX+FMAKE_]           { FMAKE: MAKE COUNT IF DECLARER }
  JMP   @A5_2_2D                    {        DOWN COUNT IF DEFENDER }

@A5_2_2B:
  CMP   word [EBX+ALPHBETA_],2      { BETA IS ON ? }
  JNE   @A5_2_2D
  INC   word [EBX+FDOWN_]           { FDOWN: DOWN COUNT IF DECLARER }
                                    {        MAKE COUNT IF DEFENDER }
@A5_2_2D:
  CMP   [FACTFLG_],0
  JE    @A5_2_3
  CMP   word [EBX+ALPHBETA_],1      { ALPHA IS ON ? }
  JNE   @A5_2_2F
  CMP   [DECLSFLG_],1               { DECLARER SIDE ? }
  JNE   @A5_2_2E
  ADD   word [EBX+FWIN_],10         { FWIN=FWIN+10-X IF DECLARER }
  SUB   word [EBX+FWIN_],DX
  JMP   @A5_2_6

@A5_2_2E:
  ADD   word [EBX+FWIN_],3          { FWIN=FWIN+3 IF DEFENDER }
  JMP   @A5_2_6

@A5_2_2F:
  CMP   word [EBX+ALPHBETA_],2      { BETA IS ON ? }
  JNE   @A5_2_6
  CMP   [DECLSFLG_],0               { DEFENDER SIDE ? }
  JNE   @A5_2_2G
  ADD   word [EBX+FLOSE_],5         { FLOSE=FLOSE+5 IF DEFENDER }
  JMP   @A5_2_6

@A5_2_2G:
  ADD   word [EBX+FLOSE_],3         { FLOSE=FLOSE+3 IF DECLARE }
  JMP   @A5_2_6

@A5_2_3:
  CMP   word [EBX+ALPHBETA_],1      { ALPHA IS ON ? }
  JNE   @A5_2_4
  CMP   [DECLSFLG_],1               { DECLARER SIDE ? }
  JNE   @A5_2_3B
  ADD   word [EBX+FWIN_],8          { FWIN=FWIN+8-X  IF DECLARER AND ALLW0L0>=1 }
  SUB   word [EBX+FWIN_],DX
  CMP   [ALLW0L0_],1
  JGE   @A5_2_3A
  ADD   word [EBX+FWIN_],2          { FWIN=FWIN+10-X IF DECLARER AND ALLW0L0=0 }

@A5_2_3A:
  CMP   [USEINFO_],1
  JE    @A5_2_4
  ADD   word [EBX+FWIN_],6
  JMP   @A5_2_4

@A5_2_3B:
  ADD   word [EBX+FWIN_],5          { FWIN=FWIN+5  IF DEFENDER }
  CMP   [USEINFO_],1
  JE    @A5_2_4
  ADD   word [EBX+FWIN_],6

@A5_2_4:
  CMP   word [EBX+ALPHBETA_],2      { BETA IS ON ? }
  JNE   @A5_2_6
  CMP   [DECLSFLG_],1               { DECLARER SIDE ? }
  JNE   @A5_2_4B
  ADD   word [EBX+FLOSE_],8         { FLOSE=FLOSE+8-X  IF DECLARER AND ALLW0L0>=1 }
  SUB   word [EBX+FLOSE_],DX
  CMP   [ALLW0L0_],1
  JGE   @A5_2_4A
  ADD   word [EBX+FLOSE_],2         { FLOSE=FLOSE+10-X IF DECLARER AND ALLW0L0=0 }

@A5_2_4A:
  CMP   [USEINFO_],1
  JE    @A5_2_6
  ADD   word [EBX+FLOSE_],6
  JMP   @A5_2_6

@A5_2_4B:
  ADD   word [EBX+FLOSE_],5          { FLOSE=FLOSE+5  IF DEFENDER }
  CMP   [USEINFO_],1
  JE    @A5_2_6
  ADD   word [EBX+FLOSE_],6

@A5_2_6:
  SUB   BX,2
  JNS   @A5_2_2

 {    **** CHECK TIME LIMIT **** }

@A5_3:
  MOV   AX,[NSAMPLE_]
  SUB   AX,CX
  CMP   AX,20                       { AT LEAST 20 SAMPLES }
  JL    @A5_9

  MOV   AL,[SRCHBOTM_]
  CMP   [TRK_],AL                   { LAST N-TRICK ? }
  JG    @A5_6
  MOV   EAX,[NBRANCH_]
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
  MOV   EAX,[NEXPECT_]
  CMP   [TSUIT_],4
  JE    @A5_7
  CMP   EAX,[TMEXPECT_]
  JBE   @A5_9
  JMP   @A5_8

@A5_7:
  CMP   EAX,[NMEXPECT_]
  JBE   @A5_9
  JMP   @A5_8

@A5_8:
  SUB   [NSAMPLE_],CX
  JMP   @RET

 {    **** CHECK FREQP TO START NARROW SEARCH MODE **** }

@A5_9:
  MOV   AX,[NSAMPLE_]
  SHR   AX,1
  CMP   AX,CX
  JNE   @A5_10
  MOV   [NAMODE_],1                 { NAMODE=1: 0.5*NSAMPLE TRIALS COMPLETED. }
  JMP   @A5_12

@A5_10:
  MOV   AX,[NSAMPLE_]
  SHL   AX,1
  ADD   AX,[NSAMPLE_]
  SHR   AX,2
  CMP   AX,CX
  JE    @A5_11
  JMP   @A5_25

@A5_11:
  MOV   [NAMODE_],0                 { NAMODE=0: 0.25*NSAMPLE TRIALS COMPLETED. }
  MOV   [NPLAYED_],0                { NPLAYED: NUMBER OF PLAY. }
  MOV   BX,102

@A5_11_2:
  CMP   word [EBX+FFREQ_],0
  JE    @A5_11_4
  INC   [NPLAYED_]

@A5_11_4:
  SUB   BX,2
  JNS   @A5_11_2

  CMP   [NPLAYED_],1
  JNE   @A5_12
  SUB   [NSAMPLE_],CX               { IF SINGLETON, STOP TRIAL. }
  JMP   @RET

@A5_12:
  MOV   DI,0
  MOV   AX,$FFFF                    { AX: MAX OF FWIN }
  MOV   [EQMXFWIN_],0               { NUMBER OF PLAY THAT HAS EQUAL MAX-FWIN & FLOSE }
  MOV   BX,102

@A5_13:
  CMP   DI, word [EBX+FREQP_]       { DI: MAXIMUM OF FREQP[I] }
  JG    @A5_13_2                    { SI: POINTER TO MAXIMUM FREQP }
  MOV   DI, word [EBX+FREQP_]
  MOV   SI,BX

@A5_13_2:
  CMP   AX, word [EBX+FWIN_]
  JG    @A5_14
  JL    @A5_13_4
  CMP   DX, word [EBX+FLOSE_]
  JNE   @A5_14
  INC   [EQMXFWIN_]
  JMP   @A5_14

@A5_13_4:
  MOV   AX, word [EBX+FWIN_]
  MOV   DX, word [EBX+FLOSE_]
  MOV   [EQMXFWIN_],1

@A5_14:
  SUB   BX,2
  JNS   @A5_13
                                    { /=== SET USEINFO PARAMETER ===/ }
                                    { USEINFO: 1=Use bid info. and signal info.}
                                    {          0=Weaken bid info. ignore signal info.}
  MOV   [USEINFO_],1                { RESET USEINFO TO 1 }
  CMP   [NAMODE_],0                 { 0.25*NSAMPLE TRIALS COMPLETED ? }
  JNE   @A5_15
  MOV   AX,[NSAMPLE_]
  MOV   DX,AX
  SHR   DX,4
  SUB   AX,DX
  SHR   AX,2
  CMP   word [ESI+FMAKE_],AX        { ONE PLAY IS 15/16*SAMPLE TIMES MAKE OR DOWN }
  JGE   @A5_14_1
  CMP   word [ESI+FDOWN_],AX
  JL    @A5_15

@A5_14_1:
  CMP   word [ESI+FTOP_],AX         { ONE PLAY IS 15/16*SAMPLE TIMES TOP ? }
  JGE   @A5_14_2
  CMP   [EQMXFWIN_],2
  JL    @A5_15

@A5_14_2:
  MOV   [USEINFO_],0                { USEINFO=0 DURING NEXT 0.25*NSAMPLE TRIALS FOR SAFTY PLAY}
  JMP   @A5_25

@A5_15:                             { /=== Pruning ===/ }
  MOV   AL,[SRCHBOTM_]
  CMP   [TRK_],AL                    { NO PRUNING AT THE LAST N-TRICK - 1 TRICKS }
  JL    @A5_25
  MOV   [NARROW_],1                 { NARROW SEARCH MODE ON. }
  MOV   [NTARGET_],0                { NTARGET: NUMBER OF PLAY EXCEEDED CUT OFF VALUE. }
  MOV   BX,102

@A5_16:
  CMP   word [EBX+FFREQ_],0
  JE    @A5_18
  CMP   word [EBX+FREQP_],0        { FREQP[I]=0 ? }
  JE    @A5_17
  CMP   [NAMODE_],0
  JNE   @A5_16_1
                                    { / 0.25*NSAMPLE TRIALS / }
  MOV   AX,DI
  SHR   AX,2
  CMP   word [EBX+FREQP_],AX        { FREQP[I]<1/4*(MAX FREQP) ? }
  JGE   @A5_16_8
  MOV   AX, word [ESI+FWIN_]
  CMP   word [EBX+FWIN_],AX         { FWIN(I)=<FWIN(MAX FREQP)? }
  JG    @A5_16_8
  MOV   AX, word [ESI+FLOSE_]
  CMP   word [EBX+FLOSE_],AX        { FLOSE(I)>=FLOSE(MAX FREQP)? }
  JL    @A5_16_8
  JMP   @A5_17

@A5_16_1:                           { / 0.5*NSAMPLE TRIALS / }
  MOV   AX,DI
  ADD   AX,DI
  ADD   AX,DI
  SHR   AX,3                        { CONDITION 1: }
  CMP   word [EBX+FREQP_],AX        { FREQP[I]<3/8*(MAX FREQP) ? }
  JGE   @A5_16_4
  MOV   AX, word [ESI+FWIN_]
  CMP   word [EBX+FWIN_],AX         { FWIN(I)=<FWIN(MAX FREQP)? }
  JG    @A5_16_4
  MOV   AX, word [ESI+FLOSE_]
  CMP   word [EBX+FLOSE_],AX        { FLOSE(I)>=FLOSE(MAX FREQP)? }
  JL    @A5_16_4
  JMP   @A5_17

@A5_16_4:                           { CONDITION 2: }
  MOV   AX,DI
  SHR   AX,3                        { AX: CUTOFF VALUE   1/8*(MAX FREQP) }
  MOV   DX, word [EBX+FREQP_]
  ADD   DX, word [EBX+FWIN_]
  SUB   DX, word [ESI+FWIN_]
  SUB   DX, word [EBX+FLOSE_]       { FREQP[I]+FWIN(I) -FWIN(MAX FREQP)  }
  ADD   DX, word [ESI+FLOSE_]       {         -FLOSE(I)+FLOSE(MAX FREQP) }
  CMP   DX,AX                       {          <1/8*(MAX FREQP)          }
  JL    @A5_17

@A5_16_8:
  INC   [NTARGET_]
  JMP   @A5_18

@A5_17:
  MOV   word [EBX+FREQP_],0
  MOV   word [EBX+FWIN0_],0
  MOV   word [EBX+FLOSE0_],0
  MOV   word [EBX+FWINT_],0
  MOV   word [EBX+FWIN_],0
  MOV   word [EBX+FLOSE_],0
  MOV   word [EBX+FFREQ_],0         { IF NARROW=1 AND FFREQ[I]=0, PLAY I IS NOT }
                                    { A SEARCH TARGET ANY MORE. }
@A5_18:
  SUB   BX,2
  JS    @A5_19
  JMP   @A5_16

@A5_19:
  CMP   [NTARGET_],1
  JNE   @A5_20
  SUB   [NSAMPLE_],CX               { ONLY ONE PLAY IS LEFT. STOP TRIAL. }
  JMP   @RET

@A5_20:                             { /*** CHECK DYNAMIC SEARCH DEPTH 4 ***/ }
  CMP   [NAMODE_],0                 { 0.25*NSAMPLE TRIALS ? }
  JNE   @A5_25
  CMP   [NEXMAX_],0                 { DYNAMIC SEARCH DEPTH 4 MODE ? }
  JE    @A5_25
  CMP   [NSERCH_],4                 { ALREADY DEPTH 4 ? }
  JE    @A5_25
  XOR   DX,DX
  MOV   AX,[NEXEXP_]
  XOR   BX,BX
  MOV   BL,[NTARGET_]
  MUL   BX
  MOV   BL,[NPLAYED_]
  DIV   BX
  CMP   AX,[NEXMAX_]                { NEW EXPECTATION < NEXPECT/1024/4 }
  JGE   @A5_25
  INC   [NSERCH_]
  MOV   DX,[TSAMPLE3_]
  SHR   DX,3
  SUB   [NSAMPLE_],DX               { NSAMPLE=7/8*NSAMPLE }
  SUB   CX,DX

@A5_25:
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
  MOV   dword [BFTYPE_],0           { RESET BFTYPE }
  MOV   dword [BFKEY_],0            { RESET BFKEY. NEED FOR CACHE TABLE }
  CMP   [DECLSFLG_],1               { PLYSIDE IS DECLARER SIDE ? }
  JE    @SBF_2
  RET

@SBF_2:
  MOV   SI,3

{ ********** SUIT LOOP **********  SI=3,2,1,0 (SUIT NO.) }

@SBF_3:
  CMP   [NTURN_],0                  { NTURN=0 ? }
  JE    @SBF_3_2
  XOR   BX,BX
  MOV   BL,[LEADP_]
  MOV   BL, byte [EBX+PSUIT_]
  CMP   BX,SI                       { LEAD SUIT ? }
  JE    @SBF_8

@SBF_3_2:
  MOV   BX,SI
  CMP   BL,[TSUIT_]                 { NOT TRUMP SUIT ? }
  JE    @SBF_8
  SHL   BX,2
  ADD   BL,[PLYSIDE_]
  CMP   byte [EBX+NSUITP_],2        { 2+CARD IN BOTH HANDS }
  JL    @SBF_8
  MOV   AL, byte [EBX+NSUITP_]
  XOR   BX,1
  CMP   byte [EBX+NSUITP_],2
  JL    @SBF_8
  ADD   AL, byte [EBX+NSUITP_]
  CMP   AL,5                        { 5+CARD IN THE COMBINED HAND ? }
  JL    @SBF_8
  MOV   byte [ESI+BFTLEN_],AL       { BFTLEN: TOTAL LENGTH OF DECLARER SIDE }

  XOR   BX,2
  CMP   byte [EBX+NSUITP_],1        { AT LEAST ONE CARD IN BOTH OPPONENTS ? }
  JL    @SBF_8
  MOV   AL, byte [EBX+NSUITP_]
  XOR   BX,1
  CMP   byte [EBX+NSUITP_],1
  JL    @SBF_8
  ADD   AL, byte [EBX+NSUITP_]
  MOV   byte [ESI+BFTLENOPP_],AL    { BFTLENOPP: TOTAL LENGTH OF DEFENDER SIDE }

  MOV   BX,SI
  SHL   BX,2
  ADD   BL,[PLYSIDE_]
  SHL   BX,1
  MOV   DX, word [EBX+RNKP_]
  XOR   BX,2
  MOV   AX, word [EBX+RNKP_]
  MOV   DH,AL

  MOV   byte [ESI+BFTYPE_],3        { CHECK TYPE 3 }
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

  MOV   byte [ESI+BFTYPE_],2        { CHECK TYPE 2 }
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

  MOV   byte [ESI+BFTYPE_],1        { CHECK TYPE 1 }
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
  MOV   byte [ESI+BFTYPE_],0        { RESET BFTYPE }
  JMP   @SBF_8

@SBF_4:
  MOV   BX,SI
  SHL   BX,2
  ADD   BL,[PLYSIDE_]
  XOR   BX,2
  MOV   AL, byte [EBX+NSUITP_]
  XOR   BX,1
  ADD   AL, byte [EBX+NSUITP_]
  CMP   AL,4
  JGE   @SBF_5                      { DEFENDERS HAVE 4+CARD IN COMBINATION ? }
  MOV   byte [ESI+BFTYPE_],0        { RESET BFTYPE }
  JMP   @SBF_8

@SBF_5:
  SHL   BX,1
  TEST  word [EBX+RNKP_],$1C
  JNZ   @SBF_6
  XOR   BX,2
  TEST  word [EBX+RNKP_],$1C
  JNZ   @SBF_6
  MOV   byte [ESI+BFTYPE_],0        { RESET BFTYPE }
  JMP   @SBF_8

@SBF_6:
  SHR   BX,1
  AND   BX,3                        { BL: DEFENDER'S SIDE WHO HAS KEY CARD }
  CMP   byte [ESI+BFKSIDE_],4       { FIRST SAMPLE. START BFKEY=0 }
  JE    @SBF_7
  CMP   byte [ESI+BFKSIDE_],5       { FIRST SAMPLE. START BFKEY=1 }
  JE    @SBF_6_2
  CMP   byte [ESI+BFKSIDE_],BL
  JE    @SBF_7

@SBF_6_2:
  MOV   byte [ESI+BFKEY_],1
  MOV   byte [ESI+BFKSIDE_],BL
  JMP   @SBF_8

@SBF_7:
  MOV   byte [ESI+BFKEY_],0
  MOV   byte [ESI+BFKSIDE_],BL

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
  CMP   [NTURN_],2                  { 3RD HAND PLAY ? }
  JNE   @CSH_6
  XOR   BX,BX
  MOV   BL,[LEADP_]
  MOV   CL, byte [EBX+PSUIT_]       { CL: SUIT }
  SHL   CL,2
  MOV   DI,0                        { DI: 0=1ST AND 2ND HAND PLAY LOW }
                                    {     1=1ST OR 2ND HAND PLAY 9    }
  CMP   byte [EBX+PRNK_],5          { 1ST HAND PLAYS 8 OR LOWER CARD ? }
  JL    @CSH_6
  JG    @CSH_1
  MOV   DI,1

@CSH_1:
  SHL   BX,2
  MOV   BL, byte [EBX+SIDE_+1]
  CMP   byte [EBX+PRNK_],5          { 2ND HAND PLAYS 8 OR LOWER CARD ? }
  JL    @CSH_6
  JG    @CSH_2
  MOV   DI,1

@CSH_2:
  ADD   BL,CL
  CMP   byte [EBX+NSUITP_],2        { 2ND HAND HAS 10x DOUBLETON ? }
  JNE   @CSH_6
  SHL   BX,1
  TEST  word [EBX+RNKP_],$10
  JZ    @CSH_6
  XOR   BX,2
  TEST  word [EBX+RNKP_],4          { 4TH HAND HAS Qxx.. ? }
  JZ    @CSH_6
  SHR   BX,1
  CMP   byte [EBX+NSUITP_],3
  JL    @CSH_6

  MOV   BL,[LEADP_]
  ADD   BL,CL
  CMP   byte [EBX+NSUITP_],3
  JL    @CSH_6
  SHL   BX,1
  MOV   AX, word [EBX+RNKP_]        { AX: 1ST HAND }
  XOR   BX,2
  MOV   DX, word [EBX+RNKP_]        { DX: 3RD HAND }
  SHR   BX,1
  CMP   byte [EBX+NSUITP_],3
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
  MOV   BL,[LEADP_]
  MOV   CL, byte [EBX+PSUIT_]       { CL: SUIT }
  SHL   CL,2
  SHL   BX,2
  MOV   BL, byte [EBX+SIDE_+1]
  ADD   BL,CL
  SHL   BX,1
  MOV   AX, word [EBX+RNKP_]        { AX: 2ND HAND }
  XOR   BX,2
  MOV   DX, word [EBX+RNKP_]        { DX: 4TH HAND }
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
  MOV   word [EBX+RNKP_],DX
  XOR   BX,2
  MOV   word [EBX+RNKP_],AX

@CSH_6:
  RET

 end;
end;

