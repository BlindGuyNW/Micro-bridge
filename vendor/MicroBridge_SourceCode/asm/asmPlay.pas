procedure play ( var hand: HandType;  var pcard: BidCardType;
                 var pfunc, pside, wside, win0, lose0, clmflg, illg: integer );

{***********************************************************************

  FUNCTION:   1. COMPUTE THE COMPUTER PLAYER'S PLAY.
              2. RECIEVE THE PERSON PLAYER'S PLAY.

  INPUT:  DECLS_                --- DECLARER SIDE NO.
          DUMMY_                --- DUMMY SIDE NO.
          T10SW_                --- 10 OR T
          COUNTSG_              --- 0=COUNT SIGNAL OFF
          PLEVELS_              --- PLAY LEVEL. 0, 1, 2, ..., 10
          PERSON_[0..3]         --- 0=COMPUTER PLAYER
                                    1=PERSON PLAYER

  INPUT/OUTPUT:
          NTO_[0..3]            --- NTO(I): NUMBER OF CARDS IN SUIT I
          NSUITO_[0..3,0..3]    --- NSUITO(I,J): NUMBER OF CARDS IN THE
                                                 SIDE I OF THE SUIT J
          RNKO_[0..3,0..3]      --- RNKO(I,J):   CONTENTS OF THE SIDE I
          (word)                                 OF THE SUIT J
                                    K-TH BIT SHOWS CARD HOLDING OF RANK K
                                             0=NOT HOLDING   1=HOLDING.

          TRK_                  --- THE REST OF THE TRICKS AT THE END OF SEARCH
          LEADP_                --- LEAD SIDE AT THE START OF SEARCH
          TSUIT_                --- TRUMP SUIT NO.
          NTURN_                --- TURN NO. OF THE 1ST PLAYER OF THE TRICK

          REMC_[0..3]           --- REMAINING CARD TABLE AT THE START OF
                                    A TRICK. UPDATED AT THE END OF TRICK.

          DWIN_                 --- WINNING TRIKS OF DECLARE.

          VOIDMK_[0..3,0..3]    --- VOIDMK(I,J): THE SUIT J OF SIDE I IS KNOWN
                                                 VOID ?  NO=0,  YES=1
          PLAYEDMK_[0..3,0..3]  --- PLAYEDMK(I,J): NUMBER OF PLAY OF SUIT J BY
                                                   SIDE I ?  0=NOT PLAYED YET
          LASTPLAY_[0..3,0..3]  --- LASTPLAY(I,J): 0=NOT PLAYED (SIDE I, SUIT J)
                                                   1=LAST PLAY IS SUIT LEAD
                                                   2=LAST PLAY IS SUIT FOLLOW
                                                   3=LAST PLAY IS DISCARD

          BSUITMN_[0..3,0..3]   --- MINIMUM SUIT LENTH FROM BIDDING INFORMATION.
                                    BSUITMN(I,J): THE SUIT J OF SIDE I
          PSUITMN_[0..3,0..3]   --- MINIMUM SUIT LENTH FOR PLAY STAGE
          QSUITMN_[0..3,0..3]   --- SURE MINIMUM SUIT LENTH FOR PLAY STAGE

          PSUIT_[0..3] of       --- PSUIT(I): SUIT NO. OF PLAYED CARD, SIDE I
          PRNK_[0..3] of        --- RANK(I):  RANK OF PLAYED CARD, SIDE I

                                    ===== SIGNAL RELATED VARIABLE =============
          TRSTSIGN_
          XLEAD_[0..3]
          HLEAD_[0..3]
          K2LEAD_[0..3]
          DFSIGN_[0..3]
          DFCARD_[0..3]
          CNTSIG1_[0..3]
          CNTCARD1_[0..3]
          CNTSIG2_[0..3]
          CNTCARD2_[0..3]
          MHCARD_[0..3]
          MHSIDE_[0..3]
          DRPCARD1_[0..3]
          DRPCARD2_[0..3]
          DRPSIDE_[0..3]
          OLSUIT_:              --- OPENING LEAD SUIT
          OLSIDE_:              --- OPENING LEAD SIDE

 *********************************************************************** }
var
 i, j:  integer;

begin

for i:=0 to 3 do
  for j:=0 to 3 do
    HANDS_[j,i]:=hand[i,j];  {** Change subscripts order **}
PCARD_:=pcard;
PFUNC_:=pfunc;
P_SIDE_:=pside;

 asm
  PUSHFD
  PUSH  EBX                       { Save EBX,ESI,EDI,EBP,ES }
  PUSH  ESI                       { when called from Pascal }
  PUSH  EDI
  PUSH  EBP
  PUSH  ES
  XOR   EBX,EBX
  XOR   ESI,ESI
  XOR   EDI,EDI

  MOV   AX,DS                      { FOR STRING MOV INSTRUCTION. }
  MOV   ES,AX
  CLD

 {         **** RESET  CACHE HIT COUNTS **** }

  MOV   [WLTAB_HIT1_],0
  MOV   [WLTAB_HIT2_],0
  MOV   [WLTAB_NOHIT_],0
  MOV   [HPLAY_HIT1_],0
  MOV   [HPLAY_HIT2_],0
  MOV   [HPLAY_NOHIT_],0
  MOV   [SPLAY_HIT1_],0
  MOV   [SPLAY_HIT2_],0
  MOV   [SPLAY_NOHIT_],0
  MOV   [BUF7_HIT1_],0
  MOV   [BUF7_HIT2_],0
  MOV   [BUF7_NOHIT_],0
  MOV   [BUF6_HIT1_],0
  MOV   [BUF6_HIT2_],0
  MOV   [BUF6_NOHIT_],0
  MOV   [BUF5_HIT1_],0
  MOV   [BUF5_HIT2_],0
  MOV   [BUF5_NOHIT_],0
  MOV   [BUF4_HIT1_],0
  MOV   [BUF4_HIT2_],0
  MOV   [BUF4_NOHIT_],0
  MOV   [BUF3_HIT1_],0
  MOV   [BUF3_HIT2_],0
  MOV   [BUF3_NOHIT_],0
  MOV   [BUF2_HIT1_],0
  MOV   [BUF2_HIT2_],0
  MOV   [BUF2_NOHIT_],0

  MOV   AL,[SRCHBOTM_]
  CMP   [TRK_],AL                   { LAST N-TRICK ? }
  JLE   @INIT_2

 {         **** RESET  WLTABL BUFFER ****  NEED TO CLEAR EVERY TIME BEFORE EACH PLAY }

  MOV   ECX,65535                   { CLEAR WLTABL BUFFER }

@INIT_1:
  MOV   EAX,ECX
  SHL   EAX,4
  MOV   EBX,EAX
  ADD   EBX,EAX
  ADD   EBX,EAX
  MOV   word [EBX+BUFWLTAB1_],$FFFF
  MOV   word [EBX+BUFWLTAB2_],$FFFF
  MOV   EBX,ECX
  SHL   EBX,7
  MOV   word [EBX+BUFHPTAB1_],$FFFF
  MOV   word [EBX+BUFHPTAB2_],$FFFF
  DEC   ECX
  JNS   @INIT_1
  XOR   EBX,EBX
  JMP   @INIT_4

 {         **** RESET  LAST N-TRICK BUFFER ****  NEED TO CLEAR EVERY TIME BEFORE EACH PLAY }

@INIT_2:
  MOV   ECX,65535

@INIT_3:
  XOR   EBX,EBX
  MOV   BX,CX
  SHL   EBX,6
  MOV   word [EBX+BUF7AREA1_],$FFFF
  MOV   word [EBX+BUF6AREA1_],$FFFF
  MOV   word [EBX+BUF5AREA1_],$FFFF
  MOV   word [EBX+BUF4AREA1_],$FFFF
  MOV   word [EBX+BUF3AREA1_],$FFFF
  MOV   word [EBX+BUF2AREA1_],$FFFF
  MOV   word [EBX+BUF7AREA2_],$FFFF
  MOV   word [EBX+BUF6AREA2_],$FFFF
  MOV   word [EBX+BUF5AREA2_],$FFFF
  MOV   word [EBX+BUF4AREA2_],$FFFF
  MOV   word [EBX+BUF3AREA2_],$FFFF
  MOV   word [EBX+BUF2AREA2_],$FFFF
  DEC   ECX
  JNS   @INIT_3
  XOR   EBX,EBX

 {         **** RESET  SUBROUTINE CALL COUNTS **** }

@INIT_4:
  MOV   [NEXPECT_],0
  MOV   [NBRANCH_],0
  MOV   AL,[TRK_]
  MOV   [TRKSTART_],AL              { TRKSTART=TRK }

 {         **** RESET  RANDOM NUMBER SEED WHEN FIX RANDOM NUMBER MODE **** }

  CMP   [R1SEEDO_],12345            { FIX RANDOM NUMBER MODE ? }
  JNE   @INIT_5
  MOV   AX,[R1SEEDO_]
  MOV   [R1SEED_],AX
  MOV   AX,[R2SEEDO_]
  MOV   [R2SEED_],AX

 {         **** SET  ORIGINAL HAND WHEN DUMMY IS OPENED **** }

@INIT_5:
  CMP   [TRK_],12
  JNE   @A0_1
  CMP   [NTURN_],1
  JNE   @A0_1

  MOV   EAX, dword [NSUITO_]        { NSUITORG(4,4) <- NSUITO(4,4) }
  MOV   dword [NSUITORG_],EAX
  MOV   EAX, dword [NSUITO_+4]
  MOV   dword [NSUITORG_+4],EAX
  MOV   EAX, dword [NSUITO_+8]
  MOV   dword [NSUITORG_+8],EAX
  MOV   EAX, dword [NSUITO_+12]
  MOV   dword [NSUITORG_+12],EAX

  MOV   ESI, offset RNKO_           { RNKORG(4,4)   <- RNKO(4,4) }
  MOV   EDI, offset RNKORG_
  MOV   ECX,8
  REP   MOVSD
  XOR   ESI,ESI
  XOR   EDI,EDI

@A0_1:
  XOR   BX,BX
  MOV   BL,[LEADP_]
  MOV   AL, byte [EBX+PSUIT_]
  MOV   [LSUIT1ST_],AL              { LSUIT1ST = LEAD SUIT }
  SHL   BX,2
  ADD   BL,[NTURN_]
  MOV   AL, byte [EBX+SIDE_]
  MOV   [PLYSIDE_],AL               { PLYSIDE = PLAYER SIDE NO. }

  MOV   AL,[LEADP_]
  MOV   [LEAD1ST_],AL               { LEAD1ST=LEADP }
  MOV   AL,[NTURN_]
  MOV   [NTURN1ST_],AL              { NTURN1ST=NTURN }

  MOV   [CLMFLG_],0                 { Initialize CLMFLG%}
  CMP   [PFUNC_],1                  { PFUNC%=1 ? }
  JNE   @A1
  JMP   @B1

 {         **** RECIEVE PERSON PLAYER'S PLAY **** }

 {         ** CHECK PCARD ** }

@A1:
{%%%%%%%%%%%%%%%%%% error %%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%}

  MOV   BX, word [PCARD_+1]         { BL: 1ST CHARACTER. }
                                    { BH: 2ND CHARACTER. }
  MOV   DH, byte [PCARD_+3]         { DH: 3RD CHARACTER. }

 {                                 / GET SUIT NO. / }
  STD                               { SET DIRECTION FLAG TO DECREMENT MODE. }
  MOV   EDI, offset SUITMK_
  ADD   EDI,3
  MOV   ECX,5
  MOV   AL,BL
  REPNE SCASB                       { SEARCH SUIT MARK ( 1ST CHARACTER ). }
  XOR   EDI,EDI
  DEC   CX
  JGE   @A2_1
  CMP   [NTURN_],0                  { LEADER ? }
  JNE   @A1_1
  JMP   @A3

{%%%%%%%%%%%%%%%%%% error %%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%}

@A1_1:
  MOV   SI,BX                       { / SUIT MARK IS OMITTED / }
  XOR   BX,BX
  MOV   BL,[LEADP_]
  MOV   CL, byte [EBX+PSUIT_]
  MOV   BX,SI
  MOV   DH,BH
  MOV   BH,BL
  MOV   AL, byte [PCARD_+2]
  MOV   byte [PCARD_+3],AL
  MOV   AL, byte [PCARD_+1]
  MOV   byte [PCARD_+2],AL
 {                                 / GET CARD RANK NO. / }
@A2_1:
  MOV   SI,BX                       { ADD SUIT MARK }
  XOR   BX,BX
  MOV   BL,CL
  MOV   AL, byte [EBX+SUITMK_]
  MOV   byte [PCARD_+1],AL
  MOV   BX,SI

  MOV   DL,CL                       { DL: SUIT NO. }

  CMP   BH,$54                      { T(Ten)  ? }
  JNE   @A2_1_4
  MOV   CX,4
  JMP   @A2_2_4

@A2_1_4:
  MOV   EDI, offset CHR_A_
  ADD   EDI,12
  MOV   ECX,14
  MOV   AL,BH
  REPNE SCASB                       { SEARCH CARD MARK  ( 2ND CHARACTER ). }
  XOR   EDI,EDI
  DEC   CX                          { CL: CARD MARK NO.  0="A", ..., 12="2" }
  JGE   @A2_2
  JMP   @A3

@A2_2:
  CMP   CX,4                        { CARD IS 10 ? }
  JE    @A2_3

@A2_2_4:
  CMP   DH,$20                      { 3RD CHARACTER = BLANK ? }
  JE    @A2_4
  JMP   @A3

@A2_3:
  CMP   DH,$30                      { 3RD CHARACTER = 0 ? }
  JE    @A2_4
  JMP   @A3

@A2_4:
  CMP   CX,4                        { CARD IS 10 ? }
  JNE   @A2_4_4
  CMP   [T10SW_],1
  JNE   @A2_4_2
  MOV   byte [PCARD_+2],$54         { "T" }
  MOV   byte [PCARD_+3],$20         { BLANK }
  JMP   @A2_4_4

@A2_4_2:
  MOV   byte [PCARD_+2],$31         { "1" }
  MOV   byte [PCARD_+3],$30         { "0" }

@A2_4_4:
  XOR   BX,BX
  MOV   BL,DL
  SHL   BX,1
  MOV   DI, word [EBX+REMC_]
  XOR   CH,CH

@A2_5:
  DEC   CL
  JL    @A2_6
  SHR   DI,1
  JNC   @A2_5
  INC   CH                          { CH: CARD RANK NO. }
  JMP   @A2_5

@A2_6:
  SHR   DI,1
  JC    @A2_7
  JMP   @A3
 {                                 / CARD HOLDING CHECK / }
@A2_7:
  MOV   DH,[PLYSIDE_]               { DH: PLAYER SIDE NO. }
  CMP   [OneHandPlay],0             {*** Skip check when One Hand Play ***}
  JNE   @A2_8
  MOV   BL,DL
  SHL   BX,2
  ADD   BL,DH
  SHL   BX,1
  MOV   DI, word [EBX+RNKO_]
  MOV   BL,CH
  SHL   BX,1
  AND   DI, word [EBX+MASK1_]
  JNZ   @A2_8
  JMP   @A3
 {                                 / SUIT CHECK / }
@A2_8:
  CMP   [NTURN_],0                  { LEADER ? }
  JE    @A2_11

  MOV   BL,[LEADP_]
  CMP   DL, byte [EBX+PSUIT_]       { PLAYED SUIT = LEAD SUIT ? }
  JE    @A2_11

  MOV   BL, byte [EBX+PSUIT_]
  SHL   BX,2
  ADD   BL,DH
  CMP   [OneHandPlay],0             {*** Skip check when One Hand Play ***}
  JNE   @A2_8A
  CMP   byte [EBX+NSUITO_],0        { LEAD SUIT IS VOID ? }
  JNE   @A2_9

@A2_8A:
  MOV   byte [EBX+VOIDMK_],1        { SET VOID MARK. }
  JMP   @A2_11

@A2_9:
  JMP   @A3

 {         ** UPDATE PSUIT AND PRNK **     CH:  RANK NO. }
 {                                         DL:  SUIT NO. }
 {                                         DH:  PLAYER SIDE NO. }
@A2_11:
  MOV   [ILLG_],0                   { ILLG%=0 }

  XOR   BX,BX
  MOV   BL,DH
  MOV   byte [EBX+PSUIT_],DL
  MOV   byte [EBX+PRNK_],CH
  MOV   [PSX_],DL
  MOV   [PRX_],CH
  JMP   @C1

 {         ** ILLEGAL CARD PLAY ** }

@A3:
  MOV   [ILLG_],1                   { ILLG%=1 }
  JMP   @RET

 {         **** COMPUTER PLAYER'S PLAY **** }

@B1:
  XOR   BX,BX
  MOV   BL,[TRK_]
  SHL   BX,2
  ADD   BL,[NTURN_]
  CMP   [TSUIT_],4                  { NOTRUMP ? }
  JE    @B1_0
  MOV   AL, byte [EBX+NSRT_]
  JMP   @B1_1

@B1_0:
  MOV   AL, byte [EBX+NSRN_]

@B1_1:
  MOV   [NSERCH_],AL                { SET NSERCH }
  MOV   [ISERCH_],1                 { ISERCH=1 }

  CALL  asm_STRAT
  MOV   DH,[PLYSIDE_]
  XOR   BX,BX
  MOV   BL,DH
  MOV   AL,[PSX_]                   { AL: PSX }
  MOV   AH,[PRX_]                   { AH: PRX }
  MOV   byte [EBX+PSUIT_],AL
  MOV   byte [EBX+PRNK_],AH
  CMP   [NTURN_],0                  { LEADER ? }
  JE    @B1_5

  MOV   BL,[LEADP_]
  MOV   BL, byte [EBX+PSUIT_]
  CMP   BL,AL                       { LEAD SUIT = PLAY SUIT ? }
  JE    @B1_5
  SHL   BX,2
  ADD   BL,[PLYSIDE_]
  MOV   byte [EBX+VOIDMK_],1        { SET VOID MARK. }

@B1_5:
  XOR   AX,AX

 {         ** CHECK CLAIM ** }

  CALL  asm_CLAIM

 {         ** SET PCARD$ ** }

  MOV   AL,[PSX_]
  MOV   AH,[PRX_]
  XOR   BX,BX
  MOV   BL,AL
  SHL   BX,1
  MOV   DI, word [EBX+REMC_]
  XOR   BX,BX

@B2_2:
  SHR   DI,1
  JNC   @B2_4
  DEC   AH
  JL    @B2_5

@B2_4:
  INC   BL
  JMP   @B2_2

@B2_5:
  MOV   CH, byte [EBX+CHR_A_]       { CH: CARD MARK. }
  CMP   BL,4                        { PLAYED SUIT IS 10 ? }
  JNE   @B2_6
  CMP   [T10SW_],1
  JNE   @B2_5_2
  MOV   CH,$54                      { "T" }
  JMP   @B2_6

@B2_5_2:
  MOV   DL,$30                      { DL: "0" }
  JMP   @B2_7

@B2_6:
  MOV   DL,$20                      { DL: BLANK }

@B2_7:
  MOV   BL,AL
  MOV   CL, byte [EBX+SUITMK_]      { CL: SUIT MARK. }
  MOV   word [PCARD_+1],CX
  MOV   byte [PCARD_+3],DL

 {******** UPDATE  PCSTAT(13,4) **************************************** }

@C1:
  CMP   [TRK_],12                   { SET OPENING LEAD SUIT AND SIDE }
  JNE   @C1_0_0
  CMP   [NTURN_],0
  JNE   @C1_0_0
  MOV   AL,[PSX_]
  MOV   [OLSUIT_],AL
  MOV   AL,[PLYSIDE_]
  MOV   [OLSIDE_],AL

@C1_0_0:
  XOR   BX,BX
  MOV   BL,[PLYSIDE_]

  MOV   DI,BX                       { DI: PLAYER SIDE NO. }
  MOV   BL,[PSX_]
  MOV   SI,BX                       { SI: SUIT NO. }
  MOV   CL,[PRX_]                   { CL: RANK NO. }
  SHL   SI,1
  MOV   DX, word [ESI+REMC_]
  SHR   SI,1
  XOR   CH,CH
  XOR   BX,BX                       { BX: CARD NO. }

@C1_0_1:
  SHR   DX,1
  JNC   @C1_0_2
  CMP   CL,CH
  JLE   @C1_0_4
  INC   CH

@C1_0_2:
  INC   BX
  JMP   @C1_0_1

@C1_0_4:
  MOV   AX,SI
  MOV   DL,13
  MUL   DL
  ADD   BL,AL
  MOV   AX,DI
  MOV   byte [EBX+PCSTAT_],AL
  OR    byte [EBX+PCSTAT_],4

 {         SET DEFENDER'S SIGNAL PLAY INFORMATION. }

  MOV   AL,[PLYSIDE_]
  AND   AL,2
  MOV   AH,[DECLS_]
  AND   AH,2
  CMP   AL,AH                       { DECLARER SIDE ? }
  JNE   @C1_0_6
  JMP   @C1_1

@C1_0_6:
  CMP   [NTURN_],0
  JE    @C1_0_6B
  JMP   @C1_0A

@C1_0_6B:
  CMP   [TRK_],12                   { OPENING LEAD ? }
  JNE   @C1_0_7
  CMP   [TSUIT_],4                  { NOTRUMP ? }
  JNE   @C1_0_7
  XOR   BX,BX
  MOV   BL,[PSX_]
  SHL   BX,2
  MOV   AL,[PLYSIDE_]
  XOR   AL,1
  ADD   BL,AL

  CMP   [OPENSIDE_],AL              { OPENSIDE=PARTNER ? }
  JNE   @C1_0_6D
  MOV   AH,[OPENSUIT_]
  CMP   AH,[PSX_]                   { OPENSUIT=LEAD SUIT ? }
  JNE   @C1_0_6D
  CMP   AH,1                        { OPENSUIT=MINOR SUIT ? }
  JG    @C1_0_6D
  CMP   byte [PSUITMN_+EBX],3       { PSUITMN[PSX,PARTNER SIDE]>=3 ? }
  JGE   @C1_0_7
  JMP   @C1_0_6E

@C1_0_6D:
  CMP   byte [PSUITMN_+EBX],4       { PSUITMN[PSX,PARTNER SIDE]>=4 ? }
  JGE   @C1_0_7

@C1_0_6E:
  SUB   BL,AL
  ADD   BL,[PLYSIDE_]
  CMP   byte [PSUITMN_+EBX],3       { PSUITMN[PSX,PLYSIDE]>=4 ? }
  JG    @C1_0_7
  JE    @C1_0_6L

  PUSH  BX
  MOV   DL,3

@C1_0_6F:
  CMP   DL,[PSX_]
  JE    @C1_0_6H
  MOV   BL,DL
  SHL   BX,2
  ADD   BL,[PLYSIDE_]
  XOR   BX,2
  CMP   byte [BSUITMN_+EBX],3       { OPPONENT'S REAL SUIT ? }
  JGE   @C1_0_6H
  XOR   BX,1
  CMP   byte [BSUITMN_+EBX],3
  JGE   @C1_0_6H
  JMP   @C1_0_6K

@C1_0_6H:
  DEC   DL
  JNS   @C1_0_6F
                                    { / ALL SUITS EXCEPT OPENING LEAD SUIT / }
  POP   BX                          { / ARE OPPONENT'S REAL SUIT.        / }
  MOV   byte [PSUITMN_+EBX],2       { PSUITMN[PSX,PLYSIDE]=2 }
  MOV   byte [QSUITMN_+EBX],2       { QSUITMN[PSX,PLYSIDE]=2 }
  JMP   @C1_0_7

@C1_0_6K:
  POP   BX
                                    { / THERE ARE ONE OR MORE UNBID SUITS /}
@C1_0_6L:                           { / EXCEPT OPENING LEAD SUIT          /}
  MOV   byte [PSUITMN_+EBX],3       { PSUITMN[PSX,PLYSIDE]=3 }
  MOV   byte [QSUITMN_+EBX],3       { QSUITMN[PSX,PLYSIDE]=3 }

@C1_0_7:
  XOR   BX,BX
  MOV   BL,[PSX_]
  CMP   byte [EBX+NTO_],10          { 1ST ROUND LEAD ? }
  JL    @C1_0_7_2
  SHL   BX,1
  MOV   DX, word [EBX+REMC_]
  AND   DX,$F
  CMP   DX,$F                       { NO FACE CARD DISCARD ? }
  JNE   @C1_0_7_1

  SHL   BX,1                        { 1ST LEAD OF THE SUIT ? }
  XOR   AL,AL                       { (ONLY 0, 1 OR 2 SIDES PLAYED THE SUIT ?) }
  CMP   byte [EBX+PLAYEDMK_],0
  JE    @C1_0_7A
  INC   AL

@C1_0_7A:
  CMP   byte [EBX+PLAYEDMK_+1],0
  JE    @C1_0_7B
  INC   AL

@C1_0_7B:
  CMP   byte [EBX+PLAYEDMK_+2],0
  JE    @C1_0_7C
  INC   AL

@C1_0_7C:
  CMP   byte [EBX+PLAYEDMK_+3],0
  JE    @C1_0_7D
  INC   AL

@C1_0_7D:
  CMP   AL,2
  JLE   @C1_0_8

@C1_0_7_1:
  MOV   BL,[PSX_]
  CMP   byte [EBX+NTO_],11
  JL    @C1_0_7_2
  CMP   [PRX_],1                    { A OR K LEAD ? }
  JLE   @C1_0_8

@C1_0_7_2:                          { / 2ND LEAD SIGNAL / }
  XOR   BX,BX
  MOV   BL,[PSX_]
  CMP   byte [EBX+NTO_],8           { 2ND ROUND LEAD ? }
  JL    @C1_0_7_6
  SHL   BX,2
  ADD   BL,[PLYSIDE_]
  CMP   byte [EBX+PLAYEDMK_],1      { ALREADY PLAYED ONCE ? }
  JNE   @C1_0_7_6
  CMP   [PRX_],1                    { 2ND OR 3RD RANK LEAD ? }
  JL    @C1_0_7_4
  CMP   [PRX_],2                    { 2ND OR 3RD RANK LEAD ? }
  JG    @C1_0_7_4

  XOR   BX,BX                       { DUMMY HAS SINGLETON JUST BELOW CARD ? }
  MOV   BL,[PSX_]
  SHL   BL,2
  ADD   BL,[DUMMY_]
  SHL   BL,1
  CMP   [PRX_],1
  JE    @C1_0_7_2B
  CMP   word [EBX+RNKO_],8
  JE    @C1_0_7_4
  JMP   @C1_0_7_2D

@C1_0_7_2B:
  CMP   word [EBX+RNKO_],4
  JE    @C1_0_7_4


@C1_0_7_2D:                         { / SET K2LEAD / }
  XOR   BX,BX
  MOV   BL,[PSX_]
  MOV   AL,[PLYSIDE_]
  MOV   byte [EBX+K2LEAD_],AL       { K2LEAD(I)=LEAD SIDE }

  MOV   SI,BX                       { SI: SUIT NO. }
  SHL   SI,1
  MOV   DX, word [ESI+REMC_]
  SHR   SI,1
  MOV   CL,[PRX_]                   { CL: NEXT LOWER RANK NO. OF PLAYED CARD. }
  INC   CL
  XOR   CH,CH
  XOR   BX,BX                       { BX: CARD NO. OF NEXT LOWER RANK }

@C1_0_7_3:
  SHR   DX,1
  JNC   @C1_0_7_3B
  CMP   CL,CH
  JLE   @C1_0_7_3D
  INC   CH

@C1_0_7_3B:
  INC   BX
  CMP   BX,13
  JL    @C1_0_7_3
  XOR   BX,BX
  MOV   BL,[PSX_]
  MOV   byte [EBX+K2LEAD_],4        { RESET K2LEAD(I) }
  JMP   @C1_0_7_4

@C1_0_7_3D:
  MOV   byte [ESI+K2CARD_],BL       { K2CARD(I)=NEXT LOWER CARD NO. }

@C1_0_7_4:                          { / SET L2LEAD / }
  CMP   [PRX_],2                    { 3RD RANK OR LOWER LEAD ? }
  JL    @C1_0_7_6
  XOR   BX,BX
  MOV   BL,[PSX_]
  MOV   AL,[PLYSIDE_]
  MOV   byte [EBX+L2LEAD_],AL       { L2LEAD(I)=LEAD SIDE }

  MOV   SI,BX                       { SI: SUIT NO. }
  SHL   SI,1
  MOV   DX, word [ESI+REMC_]
  SHR   SI,1
  XOR   BX,BX                       { BX: CARD NO. OF TOP RANK }

@C1_0_7_5:
  SHR   DX,1
  JC   @C1_0_7_5B
  INC   BX
  JMP   @C1_0_7_5

@C1_0_7_5B:
  MOV   byte [ESI+L2CARD_],BL       { L2CARD(I)=TOP RANK CARD NO. }

@C1_0_7_6:
  XOR   BX,BX
  CMP   [PRX_],1                    { EXCEPTION: }
  JNE   @C1_0_7_6D                  { KING LEAD BY PERSON PLAYER DOES NOT }
  MOV   BL,[PLYSIDE_]               { DENY ACE }
  CMP   byte [EBX+PERSON_],1
  JE    @C1_0_7_10

@C1_0_7_6D:
  MOV   BL,[PSX_]
  MOV   SI,BX                       { SI: SUIT NO. }
  MOV   CL,[PRX_]                   { CL: NEXT HIGER RANK NO. OF PLAYED CARD. }
  DEC   CL
  JS    @C1_0_7_10                  { PLAY CARD IS 1ST RANK ? }
  SHL   SI,1
  MOV   DX, word [ESI+REMC_]
  SHR   SI,1
  XOR   CH,CH
  XOR   BX,BX                       { BX: CARD NO. OF NEXT HIGER RANK }

@C1_0_7_7:
  SHR   DX,1
  JNC   @C1_0_7_8
  CMP   CL,CH
  JLE   @C1_0_7_9
  INC   CH

@C1_0_7_8:
  INC   BX
  CMP   BX,13
  JL    @C1_0_7_7
  JMP   @C1_0_7_10

@C1_0_7_9:
  CMP   BX,5                        { 9 - 2 ? }
  JGE   @C1_0_7_10
  CMP   BX,0                        { ACE ? }
  JNE   @C1_0_7_9B
  MOV   AL, byte [ESI+HLEAD_]       { PLYSIDE ALREADY LEAD KING ? }
  CMP   AL,[PLYSIDE_]
  JNE   @C1_0_7_9B
  CMP   byte [ESI+HCARD_],1
  JE    @C1_0_7_10                  { EXCEPTIONAL CASE: LEAD K AND Q FROM AKQ..}

@C1_0_7_9B:
  CMP   [TRSTSIGN_],0               { IGNORE ALL SIGNALS (MiniBRIDGE) ? }
  JE    @C1_0_7_10
  MOV   AX,SI
  MOV   DL,13
  MUL   DL
  ADD   BL,AL
  MOV   CL,[PLYSIDE_]
  MOV   AL,8
  SHL   AL,CL
  OR    byte [EBX+PCSTAT_],AL       { NOT EXIT NEXT HIGER CARD. }

@C1_0_7_10:                         { / ORIGINAL 4TH BEST RETURN ? / }
  CMP   [TSUIT_],4
  JNE   @C1_1
  MOV   AL,[OLSIDE_]
  XOR   AL,1
  CMP   AL,[PLYSIDE_]               { PARTNER OF OPENING LEADER ? }
  JNE   @C1_1
  MOV   AL,[PSX_]
  CMP   AL,[OLSUIT_]                { RETURN OPENING LEAD SUIT ? }
  JNE   @C1_1
  XOR   BX,BX
  MOV   BL,[PSX_]
  SHL   BX,2
  ADD   BL,[OLSIDE_]
  CMP   byte [EBX+PLAYEDMK_],1      { OPENING LEAD SIDE PLAY ONCE ? }
  JNE   @C1_1
  XOR   BX,1
  CMP   byte [EBX+PLAYEDMK_],1
  JNE   @C1_1

  MOV   BL,[PSX_]
  MOV   AL,[PLYSIDE_]
  MOV   byte [EBX+RTRNLEAD_],AL     { RTRNLEAD(I)=LEAD SIDE }

  MOV   SI,BX                       { SI: SUIT NO. }
  SHL   SI,1
  MOV   DX, word [ESI+REMC_]
  SHR   SI,1
  MOV   CL,[PRX_]                   { CL: RANK NO. OF PLAYED CARD. }
  XOR   CH,CH
  XOR   BX,BX                       { BX: CARD NO. OF PLAYED CARD. }

@C1_0_7_13:
  SHR   DX,1
  JNC   @C1_0_7_14
  CMP   CL,CH
  JLE   @C1_0_7_15
  INC   CH

@C1_0_7_14:
  INC   BX
  JMP   @C1_0_7_13

@C1_0_7_15:
  MOV   [RTRNCARD_],BL              { RTRNCARD=PLAYED CARD NO. }
  MOV   [RTRNLOW_],0                { RTRNLOW=0 IF PRX=<3 }
  CMP   [PRX_],3
  JLE   @C1_1
  MOV   [RTRNLOW_],1                { RTRNLOW=1 IF PRX>=4 }
  JMP   @C1_1

@C1_0_8:
  CMP   [PRX_],1                    { ACE OR KING ? }
  JG    @C1_0_B

  CMP   [TRK_],12                   { OPENING LEAD ? }
  JE    @C1_0_8C
  XOR   BX,BX
  MOV   BL,[PSX_]
  SHL   BX,2
  ADD   BL,[DUMMY_]
  SHL   BX,1
  MOV   AX, word [EBX+RNKO_]
  MOV   BL,[PRX_]
  INC   BX
  SHL   BX,1                        { DO NOT SET HLEAD IF }
  CMP   AX, word [EBX+MASK1_]       { DUMMY HAS SINGLETON JUST BELOW PRX }
  JE    @C1_1

@C1_0_8C:
  XOR   BX,BX
  MOV   BL,[PSX_]
  MOV   AL,[PLYSIDE_]
  MOV   byte [EBX+HLEAD_],AL        { HLEAD(I)=LEAD SIDE }
  MOV   AL,[PRX_]
  MOV   byte [EBX+HCARD_],AL        { HCARD(I)=PRX (ACE OR KING) }

  CMP   [TSUIT_],4
  JNE   @C1_0_9
  CMP   [RUSINOWN_],2               { RUSINOW LEAD ? }
  JE    @C1_0_10
  CMP   [TRK_],12                   { OPENING LEAD ? }
  JNE   @C1_1
  CMP   [RUSINOWN_],1               { RUSINOW LEAD (OPENING LEAD ONLY)? }
  JE    @C1_0_10
  JMP   @C1_1

@C1_0_9:
  CMP   [RUSINOWT_],2               { RUSINOW LEAD ? }
  JE    @C1_0_10
  CMP   [TRK_],12                   { OPENING LEAD ? }
  JNE   @C1_1
  CMP   [RUSINOWT_],1               { RUSINOW LEAD (OPENING LEAD ONLY)? }
  JE    @C1_0_10
  JMP   @C1_1

@C1_0_10:
  ADD   byte [EBX+HCARD_],13        { HCARD(I)=PRX (ACE OR KING) + 13 IF RUSINOW LEAD}
  JMP   @C1_1

@C1_0_B:
  CMP   [PRX_],5
  JL    @C1_0_E                     { 10, J, OR Q ? }
  JG    @C1_0_B5
                                    { 9 IS HIGH CARD WHEN ZEROTWO=1 OR RUSINOW=1,2 }
  CMP   [TSUIT_],4
  JNE   @C1_0_B2
  CMP   [ZEROTWON_],1               { ZERO OR TWO HIGHER LEAD ? }
  JE    @C1_0_E
  CMP   [RUSINOWN_],2               { RUSINOW LEAD ? }
  JE    @C1_0_E
  CMP   [TRK_],12                   { OPENING LEAD ? }
  JNE   @C1_0_B3
  CMP   [RUSINOWN_],1               { RUSINOW LEAD (OPENING LEAD ONLY)? }
  JE    @C1_0_E
  JMP   @C1_0_B3

@C1_0_B2:
  CMP   [ZEROTWOT_],1               { ZERO OR TWO HIGHER LEAD ? }
  JE    @C1_0_E
  CMP   [RUSINOWT_],2               { RUSINOW LEAD ? }
  JE    @C1_0_E
  CMP   [TRK_],12                   { OPENING LEAD ? }
  JNE   @C1_0_B3
  CMP   [RUSINOWT_],1               { RUSINOW LEAD (OPENING LEAD ONLY)? }
  JE    @C1_0_E

@C1_0_B3:                           { / 9 SHOWS LEADER DOES NOT HAS 10 / }
  XOR   BX,BX
  MOV   AL,[PSX_]
  MOV   DL,13
  MUL   DL
  MOV   BL,AL
  ADD   BL,[PRX_]
  MOV   CL,[PLYSIDE_]
  MOV   AL,8
  SHL   AL,CL
  DEC   BX                          { HIGH RANK CARD IS NOT EXIST. }
  OR    byte [EBX+PCSTAT_],AL

@C1_0_B5:                           { / SMALL CARD / }
  XOR   BX,BX
  MOV   BL,[PSX_]
  SHL   BX,2
  ADD   BL,[PLYSIDE_]
  CMP   byte [EBX+PLAYEDMK_],0      { NOT PLAYED YET ? }
  JNE   @C1_0_7_2

  MOV   BL,[PSX_]
  MOV   AL,[PLYSIDE_]
  MOV   byte [EBX+XLEAD_],AL        { XLEAD(I)=LEAD SIDE }
  MOV   SI,BX                       { SI: SUIT NO. }
  MOV   CL,[PRX_]                   { CL: RANK NO. OF PLAYED CARD. }
  SHL   SI,1
  MOV   DX, word [ESI+REMC_]
  SHR   SI,1
  XOR   CH,CH
  XOR   BX,BX                       { BX: CARD NO. }

@C1_0_B6:
  SHR   DX,1
  JNC   @C1_0_B7
  CMP   CL,CH
  JLE   @C1_0_B9
  INC   CH

@C1_0_B7:
  INC   BX
  CMP   BX,13
  JL    @C1_0_B6
  JMP   @C1_1

@C1_0_B9:
  MOV   byte [ESI+XCARD_],BL        { XCARD(I)=LEAD CARD NO. }
  JMP   @C1_1

@C1_0_E:                            { / HIGH CARD / }
  CMP   [PRX_],4
  JNE   @C1_0_E1
  CMP   [TSUIT_],4
  JNE   @C1_0_E0
  CMP   [L10CONVN_],1               { 10 IS CONVENTIONAL LEAD ? }
  JNE   @C1_0_E1
  JMP   @C1_1

@C1_0_E0:
  CMP   [L10CONVT_],1               { 10 IS CONVENTIONAL LEAD ? }
  JNE   @C1_0_E1
  JMP   @C1_1

@C1_0_E1:
  CMP   [TRKSTART_],5               { DO NOT SET HLEAD FOR Q,J,10 IF LAST 5-TRICK }
  JL    @C1_0_E5

  CMP   [TRK_],12                   { OPENING LEAD ? }
  JE    @C1_0_E1_2
  XOR   BX,BX
  MOV   BL,[PSX_]
  SHL   BX,2
  ADD   BL,[DUMMY_]
  SHL   BX,1
  MOV   AX, word [EBX+RNKO_]
  MOV   BL,[PRX_]
  INC   BX
  SHL   BX,1                        { DO NOT SET HLEAD IF }
  CMP   AX, word [EBX+MASK1_]       { DUMMY HAS SINGLETON JUST BELOW PRX }
  JE    @C1_0_E5

@C1_0_E1_2:
  XOR   BX,BX
  MOV   BL,[PSX_]
  MOV   AL,[PLYSIDE_]
  MOV   byte [EBX+HLEAD_],AL        { HLEAD(I)=LEAD SIDE }
  MOV   AL,[PRX_]
  MOV   byte [EBX+HCARD_],AL        { HCARD(I)=LEAD CARD NO. }

  CMP   [TSUIT_],4
  JNE   @C1_0_E2
  CMP   [ZEROTWON_],1               { ZERO OR TWO HIGHER LEAD ? }
  JE    @C1_0_E4
  CMP   [RUSINOWN_],2               { RUSINOW LEAD ? }
  JE    @C1_0_E3
  CMP   [TRK_],12                   { OPENING LEAD ? }
  JNE   @C1_0_E5
  CMP   [RUSINOWN_],1               { RUSINOW LEAD (OPENING LEAD ONLY)? }
  JE    @C1_0_E3
  JMP   @C1_0_E5

@C1_0_E2:
  CMP   [ZEROTWOT_],1               { ZERO OR TWO HIGHER LEAD ? }
  JE    @C1_0_E4
  CMP   [RUSINOWT_],2               { RUSINOW LEAD ? }
  JE    @C1_0_E3
  CMP   [TRK_],12                   { OPENING LEAD ? }
  JNE   @C1_0_E5
  CMP   [RUSINOWT_],1               { RUSINOW LEAD (OPENING LEAD ONLY)? }
  JE    @C1_0_E3
  JMP   @C1_0_E5

@C1_0_E3:
  ADD   byte [EBX+HCARD_],13        { HCARD(I)=LEAD CARD NO. + 13 IF RUSINOW LEAD}
  JMP   @C1_1

@C1_0_E4:
  CMP   [PRX_],4                    { 10 OR 9 ? }
  JGE   @C1_1

@C1_0_E5:
  CMP   [TRSTSIGN_],0               { IGNORE ALL SIGNALS (MiniBRIDGE) ? }
  JE    @C1_1
  XOR   BX,BX
  MOV   AL,[PSX_]
  MOV   DL,13
  MUL   DL
  MOV   BL,AL
  ADD   BL,[PRX_]
  MOV   CL,[PLYSIDE_]
  MOV   AL,8
  SHL   AL,CL
  DEC   BX                          { HIGH RANK CARD IS NOT EXIST. }
  OR    byte [EBX+PCSTAT_],AL
  JMP   @C1_1

@C1_0A:                             { / NTURN<>0 / }
  XOR   BX,BX
  MOV   BL,[LEADP_]
  MOV   AL, byte [EBX+PSUIT_]
  CMP   [PSX_],AL                   { LEAD SUIT ? }
  JE    @C1_0A_2
  JMP   @C1_0C_1                    { DISCARD }

@C1_0A_2:
  CMP   [NTURN_],2                  { 3RD HAND ? }
  JE    @C1_0A_4
  MOV   BL,[PLYSIDE_]
  CMP   byte [EBX+PERSON_],0        { COMPUTER PLAYER ? }
  JNE   @CU1
  CMP   [PRX_],1                    { A OR K IN 2ND OR 4TH HAND ? }
  JLE   @C1_0B_4
  JMP   @CU1

@C1_0A_4:
  MOV   BL,[PLYSIDE_]
  XOR   BL,1                        { BX: PARTNER OF PLYSIDE }
  MOV   AL, byte [EBX+PSUIT_]
  CMP   [PSX_],AL                   { SAME SUIT ? }
  JNE   @C1_0B
  MOV   AL, byte [EBX+PRNK_]
  CMP   AL,[PRX_]                   { LOWER RANK ? }
  JG    @C1_0A_5
  JMP   @C1_0C_3

@C1_0A_5:
  XOR   BX,BX
  MOV   BL,[LEADP_]
  SHL   BX,2
  ADD   BL,1
  MOV   BL, byte [EBX+SIDE_]        { BX: SECOND HAND SIDE. }
  MOV   AL, byte [EBX+PSUIT_]
  CMP   [PSX_],AL                   { SAME SUIT ? }
  JNE   @C1_0B
  MOV   AL, byte [EBX+PRNK_]
  CMP   [PRX_],AL                   { LOWER RANK THAN 2ND HAND? }
  JL    @C1_0B
  JMP   @C1_0C_3

@C1_0B:
  XOR   BX,BX
  MOV   BL,[LEADP_]
  SHL   BX,2
  ADD   BL,1
  MOV   BL, byte [EBX+SIDE_]        { BX: SECOND HAND SIDE. }
  MOV   AL, byte [EBX+PSUIT_]
  CMP   [PSX_],AL                   { SAME SUIT ? }
  JE    @C1_0B_2
  MOV   AL,[TSUIT_]
  CMP   byte [EBX+PSUIT_],AL        { 2ND HAND RUFF ? }
  JNE   @C1_0B_4
  JMP   @CU1

@C1_0B_2:
  MOV   AL, byte [EBX+PRNK_]
  CMP   [PRX_],AL                   { HIGHER RANK THAN 2ND HAND? }
  JL    @C1_0B_4
  JMP   @CU1

@C1_0B_4:
  XOR   BX,BX
  MOV   BL,[PSX_]
  MOV   SI,BX                       { SI: SUIT NO. }
  MOV   CL,[PRX_]                   { CL: NEXT LOWER RANK NO. OF PLAYED CARD. }
  INC   CL
  SHL   SI,1
  MOV   DX, word [ESI+REMC_]
  SHR   SI,1
  XOR   CH,CH
  XOR   BX,BX                       { BX: CARD NO. OF NEXT LOWER RANK }

@C1_0B_6:
  SHR   DX,1
  JNC   @C1_0B_7
  CMP   CL,CH
  JLE   @C1_0B_8
  INC   CH

@C1_0B_7:
  INC   BX
  CMP   BX,13
  JL    @C1_0B_6
  JMP   @CU1

@C1_0B_8:
  CMP   [TRSTSIGN_],0               { IGNORE ALL SIGNALS (MiniBRIDGE) ? }
  JE    @CU1
  PUSH  BX
  MOV   BL,[PLYSIDE_]
  MOV   AL, byte [EBX+PERSON_]
  POP   BX
  CMP   AL,1                        { PERSON PLAYER ? }
  JNE   @C1_0B_12
                                    { IGNORE IF PLAYED CARD IS 9 OR LOWER }
  MOV   CL,[PRX_]                   { CL: RANK NO. OF PLAYED CARD. }
  SHL   SI,1
  MOV   DX, word [ESI+REMC_]
  SHR   SI,1
  XOR   CH,CH
  XOR   AX,AX                       { AX: CARD NO. OF PLAYED CARD }

@C1_0B_9:
  SHR   DX,1
  JNC   @C1_0B_10
  CMP   CL,CH
  JLE   @C1_0B_11
  INC   CH

@C1_0B_10:
  INC   AX
  CMP   AX,13
  JL    @C1_0B_9
  JMP   @CU1

@C1_0B_11:
  CMP   AX,5                        { IGNORE IF PLAYED CARD IS 9 OR LOWER }
  JGE   @CU1

@C1_0B_12:
  MOV   AX,SI
  MOV   DL,13
  MUL   DL
  ADD   BL,AL
  MOV   CL,[PLYSIDE_]
  MOV   AL,8
  SHL   AL,CL
  OR    byte [EBX+PCSTAT_],AL       { NOT EXIST NEXT LOWER CARD. }
  JMP   @CU1

 {******** DEFENDER'S SIGNAL ********** }

@C1_0C_1:
  MOV   AL,[PSX_]                   { TRUMP RUFF ? }
  CMP   AL,[TSUIT_]
  JE    @C1_1
                                    { ** JUMP HERE FROM @C1_0A_4 & @C1_0A_5 ** }
@C1_0C_3:
  CMP   [COUNTSG_],1                { COUNTSG=1 AND WBRIDGE5=1 ? }
  JNE   @C1_0C_4
  CMP   [WBRIDGE5_],1
  JNE   @C1_0C_4
                                    { DISCARD OR AGAINST PARTNER'S LEAD SHOWS }
  XOR   BX,BX                       { COUNT SIGNAL WHEN WBRIDGE5              }
  MOV   BL,[PSX_]
  CMP   byte [EBX+NTO_],10          { NTO(PSX)>=10 ? }
  JL    @C1_1
  SHL   BX,2
  ADD   BL,[PLYSIDE_]
  CMP   byte [EBX+PLAYEDMK_],0      { NOT PLAYED YET ? }
  JNE   @C1_1
  MOV   BL,[PSX_]
  JMP   @CU5

 {      ** ATTITUDE SIGNAL ** }

@C1_0C_4:
  XOR   BX,BX
  MOV   BL,[PSX_]
  CMP   byte [EBX+NTO_],10          { NTO(PSX)>=10 ? }
  JL    @C1_1
  SHL   BX,2
  ADD   BL,[PLYSIDE_]
  CMP   byte [EBX+PLAYEDMK_],0      { NOT PLAYED YET ? }
  JE    @C1_0C_5
  JMP   @C1_1

@C1_0C_5:
  MOV   BL,[PSX_]
  CMP   byte [EBX+DFSIGN_],4        { DFSIGN(PSX)=4 ? }
  JE    @C1_0C_7
  JMP   @C1_1

@C1_0C_7:
  MOV   AL,[PLYSIDE_]
  MOV   byte [EBX+DFSIGN_],AL       { DFSIGN(PSX)=PLAY SIDE NO. }
  MOV   SI,BX                       { SI: SUIT NO. }
  MOV   CL,[PRX_]                   { CL: RANK NO. OF PLAYED CARD. }
  SHL   SI,1
  MOV   DX, word [ESI+REMC_]
  SHR   SI,1
  XOR   CH,CH
  XOR   BX,BX                       { BX: CARD NO. }

@C1_0C_8:
  SHR   DX,1
  JNC   @C1_0C_9
  CMP   CL,CH
  JLE   @C1_0C_A
  INC   CH

@C1_0C_9:
  INC   BX
  CMP   BX,13
  JL    @C1_0C_8
  JMP   @C1_1

@C1_0C_A:
  MOV   byte [ESI+DFCARD_],BL       { DFCARD(PSX)=PLAYED CARD NO. }
  MOV   byte [ESI+DFCARD2_],0       { INITIALIZE DFCARD2(PSX) }
  CMP   [NTURN_],2                  { NTURN=2 ? }
  JNE   @C1_1
  XOR   BX,BX
  MOV   BL,[LEADP_]
  MOV   AL, byte [EBX+PSUIT_]
  CMP   [PSX_],AL                   { DISCARD ? }
  JNE   @C1_1

  CMP   byte [EBX+PRNK_],3          { 1ST HAND LEADS J OR LOWER ? }
  JGE   @C1_0E
  OR    byte [ESI+DFCARD_],$10      { SET BIT-4 OF DFCARD(PSX) IF THE LEAD IS ACE, K, OR Q }

  CMP   byte [EBX+PRNK_],1          { K LEAD ? }
  JNE   @C1_0C_E
  MOV   BL,[PSX_]
  SHL   BX,2
  ADD   BL,[DUMMY_]
  SHL   BX,1
  TEST  word [EBX+RNKO_],1          { DUMMY HAS ACE ? }
  JZ    @C1_0C_E
  OR    byte [ESI+DFCARD_],$40      { SET BIT-6 OF DFCARD(PSX) IF THE LEAD IS K AND }
                                    { DUMMY HAS ACE }
@C1_0C_E:
  MOV   BL,[LEADP_]
  CMP   byte [EBX+PRNK_],2          { A OR K LEAD ? }
  JGE   @C1_1
  CMP   [TRK_],12                   { OPENING LEAD ? }
  JE    @C1_0C_E2
  CMP   [TSUIT_],4
  JE    @C1_0C_F
  PUSH  BX
  XOR   BX,BX
  MOV   BL,[TSUIT_]
  MOV   AL,byte [EBX+NTO_]
  POP   BX
  CMP   AL,13                       { NTO(TSUIT)=13 ? }
  JNE   @C1_0C_F

@C1_0C_E2:
  OR    byte [ESI+DFCARD_],$20      { SET BIT-5 OF DFCARD(PSX) IF THE LEAD IS ACE OR K }
                                    { WHEN OPENING LEAD OR BEFORE TRUMP IS PLAYED      }
@C1_0C_F:
  CMP   byte [EBX+PRNK_],0          { A LEAD ? }
  JNE   @C1_1
  CMP   [LEADAK_],1                 { A FROM AK OPTION ? }
  JNE   @C1_0C_G
  CMP   [TRK_],12                   { OPENING LEAD ? }
  JE    @C1_1

@C1_0C_G:
  OR    byte [ESI+DFCARD_],$80      { SET BIT-7 OF DFCARD(PSX) IF LEAD IS ACE }
                                    {     AND NOT (LEADAK=1 AND OPENING LEAD) }
  JMP   @C1_1

@C1_0E:                             { / 1ST HAND LEADS J OR LOWER / }
  XOR   BX,BX
  MOV   BL,[LEADP_]
  SHL   BX,2
  MOV   BL, byte [EBX+SIDE_+1]
  CMP   byte [EBX+PRNK_],1          { 2ND HAND PLAYS RANK 0 OR 1 ? }
  JG    @C1_1
  CMP   BL,[DUMMY_]                 { 2ND HAND IS DUMMY ? }
  JNE   @C1_0E_2
  SHL   [PSX_],2
  ADD   BL,[PSX_]
  SHR   [PSX_],2
  SHL   BX,1
  TEST  word [EBX+RNKO_],1          { 2ND HAND HAS RANK 0 AND 1 ? }
  JZ    @C1_1
  TEST  word [EBX+RNKO_],2
  JZ    @C1_1
  JMP   @C1_0E_4

@C1_0E_2:
  MOV   BL,[LEADP_]
  SHL   BX,2
  MOV   BL, byte [EBX+SIDE_+3]
  CMP   BL,[DUMMY_]                 { 4TH HAND IS DUMMY ? }
  JNE   @C1_1
  SHL   [PSX_],2
  ADD   BL,[PSX_]
  SHR   [PSX_],2
  SHL   BX,1
  TEST  word [EBX+RNKO_],3          { 4TH HAND DOES NOT HAVE RANK 0 NOR 1 ? }
  JNZ   @C1_1

@C1_0E_4:
  OR    byte [ESI+DFCARD2_],1       { SET BIT-1 OF DFCARD2(PSX) IF LEAD IS LOWER }
  JMP   @C1_1                       { THAN J AND 2ND HAND PLAY A OR K AND        }
                                    { (1) 2ND HAND DUMMY HAS AK OR               }
                                    { (2) 4TH HAND DUMMY DOES NOT HAVE A NOR K   }

 {      ** COUNT SIGNAL ** }

@CU1:
  CMP   [COUNTSG_],1
  JNE   @C1_1
  CMP   [NTURN_],1                  { 2ND OR 4TH HAND? }
  JE    @CU3
  CMP   [NTURN_],3
  JE    @CU3
  JMP   @C1_1

@CU3:
  XOR   BX,BX
  MOV   BL,[PSX_]
  CMP   BL,[TSUIT_]                 { TRUMP SUIT }
  JE    @C1_1

  CMP   byte [EBX+NTO_],10          { NTO(PSX)>=10 ? }
  JL    @C1_1
  SHL   BX,2
  ADD   BL,[PLYSIDE_]
  CMP   byte [EBX+PLAYEDMK_],0      { NOT PLAYED YET ? }
  JNE   @C1_1
  MOV   BL,[PSX_]
  CMP   byte [EBX+DFSIGN_],4        { DFSIGN(PSX)=4 ? }
  JNE   @C1_1

  CMP   [NTURN_],3                  { 4TH HAND? }
  JNE   @CU5

  MOV   AX, word [PRNK_]            { NOT A WINNING SIDE? }
  CMP   AL,[PRX_]
  JL    @CU5
  CMP   AH,[PRX_]
  JL    @CU5
  MOV   AX, word [PRNK_+2]
  CMP   AL,[PRX_]
  JL    @CU5
  CMP   AH,[PRX_]
  JL    @CU5
  JMP   @C1_1

                                    {** JUMP HERE FROM @C1_0C_3 WHEN WBRIDGE=1 **}
@CU5:
  CMP   [PRX_],5                    { SPOT CARD (2-9) ? }
  JL    @C1_1
  MOV   AL,[PLYSIDE_]
  CMP   byte [EBX+CNTSIG1_],4
  JE    @CU5_2
  MOV   byte [EBX+CNTSIG2_],AL      { CNTSIG2(PSX)=PLAY SIDE NO. }
  JMP   @CU6

@CU5_2:
  MOV   byte [EBX+CNTSIG1_],AL      { CNTSIG1(PSX)=PLAY SIDE NO. }

@CU6:
  MOV   SI,BX                       { SI: SUIT NO. }
  MOV   CL,[PRX_]                   { CL: RANK NO. OF PLAYED CARD. }
  SHL   SI,1
  MOV   DX, word [ESI+REMC_]
  SHR   SI,1
  XOR   CH,CH
  XOR   BX,BX                       { BX: CARD NO. }

@CU7:
  SHR   DX,1
  JNC   @CU8
  CMP   CL,CH
  JLE   @CU9
  INC   CH

@CU8:
  INC   BX
  CMP   BX,13
  JL    @CU7
  JMP   @C1_1

@CU9:
  CMP   byte [ESI+CNTSIG2_],4
  JE    @CU9_2
  MOV   byte [ESI+CNTCARD2_],BL     { CNTCARD2(PSX)=PLAYED CARD NO. }
  JMP   @C1_1

@CU9_2:
  MOV   byte [ESI+CNTCARD1_],BL     { CNTCARD1(PSX)=PLAYED CARD NO. }

 {         ** ASSUME POSITION OF DEFENDER'S A, K, Q ************************** }

@C1_1:
  CMP   [NTURN_],3                  { NTURN=3? }
  JNE   @C1_7

  XOR   BX,BX
  MOV   BL, byte [EBX+PSUIT_]
  CMP   byte [AKQASUM_+EBX],4       { AKQASUM(LEAD SUIT)=4 ? }
  JNE   @C1_7

  MOV   CH,$FF                      { CH: 2ND FINESSED CARD RANK IF EXIST   }
                                    {     DOUBLE FINESS CASE (AK10 OR AJ10) }
  MOV   AX, word [PSUIT_]           { ALL CARDS ARE SAME SUIT? }
  CMP   AL,AH
  JE    @C1_1_1
  JMP   @C1_1_2

@C1_1_1:
  CMP   AX, word [PSUIT_+2]
  JE    @C1_3

{========== CHECK RUFFING FINESS TYPE ==========}

@C1_1_2:
  MOV   BL,[LEADP_]                 { LEAD FROM DECLARER SIDE? }
  CMP   BL,[DECLS_]
  JE    @C1_1_3
  CMP   BL,[DUMMY_]
  JE    @C1_1_3
  JMP   @C1_7

@C1_1_3:
  MOV   AL, byte [EBX+PSUIT_]
  XOR   BX,1
  MOV   AH, byte [EBX+PSUIT_]
  CMP   AL,AH                       { 3RD HAND DISCARD ? }
  JE    @C1_7
  CMP   AH,[TSUIT_]
  JE    @C1_7
  MOV   BL,[LEADP_]
  SHL   BX,2
  ADD   BX,1
  MOV   BL, byte [EBX+SIDE_]
  CMP   AL, byte [EBX+PSUIT_]       { 2ND HAND FOLLOWS LEAD SUIT ? }
  JNE   @C1_7
  CMP   byte [EBX+PRNK_],0          { 2ND HAND DOES NOT PLAY RANK 0 ? }
  JE    @C1_7
  XOR   BX,1
  CMP   AL, byte [EBX+PSUIT_]       { 4TH HAND FOLLOWS LEAD SUIT ? }
  JNE   @C1_7
  CMP   byte [EBX+PRNK_],0          { 4TH HAND DOES NOT PLAY RANK 0 ? }
  JE    @C1_7

  MOV   BL,[LEADP_]
  MOV   BL, byte [EBX+PSUIT_]
  SHL   BX,2
  ADD   BL,[LEADP_]
  SHL   BX,1
  MOV   SI, word [EBX+RNKO_]        { SI: LEAD SIDE HAND }

  MOV   BL,[LEADP_]
  MOV   BL, byte [EBX+PRNK_]
  CMP   BL,1
  JL    @C1_7                       { 1ST HAND DOES NOT PLAY RANK 0 ? }
  JG    @C1_1_5
  INC   BX                          { ASSUME RANK 2 IF RANK 1 IS LEAD (AT LEAST FROM KQ) }

@C1_1_5:
  SHL   BX,1
  MOV   AX, word [EBX+MASK2_]
  SHL   AX,1
  AND   SI,AX
  CMP   SI,AX                       { LEAD FROM KQ... ? }
  JNE   @C1_7

  MOV   BL,[LEADP_]
  SHL   BX,2
  ADD   BX,3
  MOV   AH, byte [EBX+SIDE_]        { AH: 4TH HAND SIDE NO. }
  MOV   CL,0                        { CL: ACE }
  MOV   BL,[LEADP_]
  MOV   BL, byte [EBX+PSUIT_]
  MOV   SI,BX                       { SI: SUIT NO. }
  SHL   SI,1
  MOV   DX, word [ESI+REMC_]
  SHR   SI,1
  JMP   @C1_6

{========== CHECK FINESS TYPE ==========}

@C1_3:
  MOV   AX, word [PRNK_]
  CMP   AL,AH                       { AL:WINNING RANK }
  JL    @C1_3_0F
  MOV   AL,AH

@C1_3_0F:
  CMP   AL, byte [PRNK_+2]
  JL    @C1_3_0G
  MOV   AL, byte [PRNK_+2]

@C1_3_0G:
  CMP   AL, byte [PRNK_+3]
  JL    @C1_3_0H
  MOV   AL, byte [PRNK_+3]

@C1_3_0H:
  XOR   BX,BX
  MOV   BL, byte [PSUIT_]
  SHL   BX,2
  PUSH  BX
  ADD   BL,[DECLS_]
  SHL   BX,1
  MOV   SI, word [EBX+RNKO_]        { SI: DECLS HAND }
  POP   BX
  ADD   BL,[DUMMY_]
  SHL   BX,1
  MOV   DI, word [EBX+RNKO_]        { DI: DUMMY HAND }
  MOV   DX,SI
  OR    DX,DI                       { DX: DECLS AND DUMMY'S HAND }
  MOV   BL,AL
  SHL   BX,1
  TEST  word [EBX+MASK1_],DX        { DECLARER IS WINNING SIDE? }
  JNZ   @C1_3A

{********** DEFENDER IS WINNING SIDE **********}

  CMP   AL,0                        { WON BY ACE ? }
  JNE   @C1_7
  AND   DX,$1F
  CMP   DX,$16                      { KQ10? }
  JNE   @C1_3_1
  MOV   CL,3                        { CL: FINESSED CARD RANK }
  JMP   @C1_3_2

@C1_3_1:
  CMP   DX,$1A                      { KJ10? }
  JNE   @C1_7
  MOV   CL,2

@C1_3_2:
  XOR   BX,BX
  MOV   BL,[DECLS_]
  CMP   byte [EBX+PRNK_],3          { DECLARER PLAYS J OR LOWER ? }
  JL    @C1_7
  MOV   BL,[DUMMY_]
  CMP   byte [EBX+PRNK_],3          { DUMMY PLAYS J OR LOWER ? }
  JL    @C1_7

  XOR   BX,BX
  MOV   AH,[LEADP_]                 { LEAD FROM DECLARER SIDE? }
  CMP   AH,[DECLS_]
  JE    @C1_3_4
  CMP   AH,[DUMMY_]
  JE    @C1_3_4

  MOV   BL,[LEADP_]
  SHL   BX,2
  ADD   BX,3
  MOV   AH, byte [EBX+SIDE_]
  MOV   BL, byte [PSUIT_]
  SHL   BX,2
  ADD   BL,AH
  SHL   BX,1
  MOV   DX, word [EBX+RNKO_]
  TEST  DX,6                        { 4TH HAND DOES NOT HAVE 2ND NOR 3RD RANK }
  JZ    @C1_3_6
  JMP   @C1_7

 {                                  / 2ND HAND IS FINESSED / }
@C1_3_4:
  MOV   BL,[LEADP_]
  SHL   BX,2
  ADD   BX,3
  MOV   AH, byte [EBX+SIDE_]        { AH:4TH HAND SIDE NO. }
  MOV   BL,AH
  CMP   byte [EBX+PRNK_],0          { 4TH HAND PLAY ACE ? }
  JNE   @C1_7
  MOV   BL, byte [PSUIT_]
  MOV   SI,BX                       { SI: SUIT NO. }
  SHL   SI,1
  MOV   DX, word [ESI+REMC_]
  SHR   SI,1
  JMP   @C1_6
 {                                  / 1ST HAND IS FINESSED / }
@C1_3_6:
  MOV   BL,[LEADP_]
  SHL   BX,2
  ADD   BX,2
  MOV   AH, byte [EBX+SIDE_]        { AH:3RD HAND SIDE NO. }
  MOV   BL,AH
  CMP   byte [EBX+PRNK_],0          { 3RD HAND PLAY ACE ? }
  JNE   @C1_7
  MOV   BL, byte [PSUIT_]
  MOV   SI,BX                       { SI: SUIT NO. }
  SHL   SI,1
  MOV   DX, word [ESI+REMC_]
  SHR   SI,1
  JMP   @C1_6

{********** DECLARER IS WINNING SIDE **********}

@C1_3A:
  CMP   AL,2
  JG    @C1_3B_1                    { WON BY J OR LOWER? }
  JE    @C1_3B_3                    { WON BY Q? }
  CMP   AL,1                        { WON BY K? }
  JE    @C1_3C
                                    { / WON BY ACE / }
  AND   DX,$F
  CMP   DX,$5                       { AQ? }
  JNE   @C1_7
  MOV   BL,[LEADP_]
  SHL   BX,2
  ADD   BX,1
  MOV   BL, byte [EBX+SIDE_]
  CMP   byte [EBX+PRNK_],0          { 2ND HAND PLAY ACE ? }
  JE    @C1_3A_2
  MOV   BL,[LEADP_]
  SHL   BX,2
  ADD   BX,2
  MOV   BL, byte [EBX+SIDE_]
  CMP   byte [EBX+PRNK_],0          { 3RD HAND PLAY ACE ? }
  JNE   @C1_7
  MOV   BL,[LEADP_]
  SHL   BX,2
  ADD   BX,3
  MOV   BL, byte [EBX+SIDE_]
  CMP   byte [EBX+PRNK_],1          { 4TH HAND DROP KING ? }
  JNE   @C1_7
  MOV   CL,3                        { CL: JACK }
  MOV   AH, BL                      { AH:4TH HAND SIDE NO. }
  MOV   BL, byte [PSUIT_]
  MOV   SI,BX                       { SI: SUIT NO. }
  SHL   SI,1
  MOV   DX, word [ESI+REMC_]
  SHR   SI,1
  JMP   @C1_6

@C1_3A_2:
  MOV   BL,[LEADP_]
  SHL   BX,2
  ADD   BX,2
  MOV   BL, byte [EBX+SIDE_]
  CMP   byte [EBX+PRNK_],1          { 3RD HAND DROP KING ? }
  JNE   @C1_7
  MOV   CL,3                        { CL: JACK }
  MOV   AH, BL                      { AH: 3RD HAND SIDE NO. }
  MOV   BL, byte [PSUIT_]
  MOV   SI,BX                       { SI: SUIT NO. }
  SHL   SI,1
  MOV   DX, word [ESI+REMC_]
  SHR   SI,1
  JMP   @C1_6

@C1_3B_1:                           { WON BY J OR LOWER }
  AND   DX,$1F
  CMP   DX,$13                      { AK10? }
  JE    @C1_3F_2
  CMP   DX,$16                      { KQ10? }
  JE    @C1_3F

@C1_3B_3:                           { WON BY Q OR LOWER }
  AND   DX,$1F
  CMP   DX,$19                      { AJ10? }
  JE    @C1_3G_2
  CMP   DX,$1A                      { KJ10? }
  JE    @C1_3G
  AND   DX,$F
  CMP   DX,11                       { AKJ? }
  JE    @C1_3G
  CMP   DX,13                       { AQJ? }
  JE    @C1_3H
  CMP   DX,5                        { AQx? }
  JE    @C1_3H
  CMP   AL,2                        { WON BY Q? }
  JE    @C1_3C
  JMP   @C1_7
 {                                   / WON BY K OR Q / }
@C1_3C:
  AND   SI,$F
  AND   DI,$F                       { Kx, Qx, OR Jx  SPLITTED? }
  CMP   SI,2
  JE    @C1_3D
  CMP   SI,4
  JE    @C1_3D
  CMP   SI,8
  JE    @C1_3D
  JMP   @C1_7

@C1_3D:
  CMP   DI,2
  JE    @C1_3E
  CMP   DI,4
  JE    @C1_3E
  CMP   DI,8
  JE    @C1_3E
  JMP   @C1_7

@C1_3E:
  JMP   @C1_5

@C1_3F:
  MOV   CL,3                        { CL: FINESSED CARD RANK }
  JMP   @C1_3K

@C1_3F_2:
  MOV   CL,2                        { CL: FINESSED CARD RANK }
  MOV   CH,3                        { CH: ANOTHER FINESSED CARD RANK }
  JMP   @C1_3K

@C1_3G:
  MOV   CL,2
  JMP   @C1_3K

@C1_3G_2:
  MOV   CL,1
  MOV   CH,2
  JMP   @C1_3K

@C1_3H:
  MOV   CL,1

@C1_3K:
  XOR   BX,BX
  MOV   AH,[LEADP_]                 { LEAD FROM DECLARER SIDE? }
  CMP   AH,[DECLS_]
  JE    @C1_4
  CMP   AH,[DUMMY_]
  JE    @C1_4

  MOV   BL,[LEADP_]
  SHL   BX,2
  ADD   BX,3
  MOV   AH, byte [EBX+SIDE_]
  MOV   BL, byte [PSUIT_]
  SHL   BX,2
  ADD   BL,AH
  SHL   BX,1
  MOV   DX, word [EBX+RNKO_]
  TEST  DX,3                        { 4TH HAND DOES NOT HAVE 1ST NOR 2ND RANK }
  JZ    @C1_4_2
  JMP   @C1_7

 {                                  / 2ND HAND IS FINESSED / }
@C1_4:
  MOV   BL,[LEADP_]
  SHL   BX,2
  ADD   BX,3
  MOV   AH, byte [EBX+SIDE_]        { AH:4TH HAND SIDE NO. }
  MOV   BL, byte [PSUIT_]
  MOV   SI,BX                       { SI: SUIT NO. }
  SHL   SI,1
  MOV   DX, word [ESI+REMC_]
  SHR   SI,1
  JMP   @C1_6
 {                                  / 1ST HAND IS FINESSED / }
@C1_4_2:
  MOV   BL,[LEADP_]
  SHL   BX,2
  ADD   BX,2
  MOV   AH, byte [EBX+SIDE_]        { AH:3RD HAND SIDE NO. }
  MOV   BL, byte [PSUIT_]
  MOV   SI,BX                       { SI: SUIT NO. }
  SHL   SI,1
  MOV   DX, word [ESI+REMC_]
  SHR   SI,1
  JMP   @C1_6
 {                                  / Kx AND Qx / }

@C1_5:
  MOV   AL,[LEADP_]                 { LEAD FROM DECLARER SIDE? }
  CMP   AL,[DECLS_]
  JE    @C1_5_2
  CMP   AL,[DUMMY_]
  JE    @C1_5_2
  JMP   @C1_7

@C1_5_2:
  XOR   BX,BX
  MOV   BL,[LEADP_]
  SHL   BX,2
  ADD   BX,2
  MOV   BL, byte [EBX+SIDE_]
  CMP   byte [EBX+PRNK_],1          { 3RD HAND PLAYS K? }
  JE    @C1_5_4
  CMP   byte [EBX+PRNK_],2          { 3RD HAND PLAYS Q? }
  JE    @C1_5_4
  JMP   @C1_7
 {                                  / 4TH HAND DOES NOT HAVE ACE / }

@C1_5_4:                            { EXCEPTIONAL CASE: 1ST HAND HAS Kx OR Qx }
  MOV   BL, byte [EBX+PSUIT_]
  SHL   BX,2
  ADD   BL,[LEADP_]
  CMP   byte [EBX+NSUITO_],2
  JNE   @C1_5_5
  SHL   BX,1
  MOV   DX, word [EBX+RNKO_]        { DX: LEAD SIDE HAND }
  SHR   BX,1
  TEST  DX,6                        { LEAD SIDE HAS Kx OR Qx }
  JNZ   @C1_7

@C1_5_5:
  MOV   CL,0                        { CL: FINESSED CARD RANK }
  MOV   BL,[LEADP_]
  SHL   BX,2
  ADD   BX,3
  MOV   AH, byte [EBX+SIDE_]        { AH:4TH HAND SIDE NO. }
  MOV   BL, byte [PSUIT_]
  MOV   SI,BX                       { SI: SUIT NO. }
  SHL   SI,1
  MOV   DX, word [ESI+REMC_]
  SHR   SI,1

                                    { / CONVERT RANK TO CARD NO. / }
@C1_6:
  PUSH  DX
  XOR   AL,AL
  XOR   BX,BX                       { BX: CARD NO. }

@C1_6_1:
  SHR   DX,1
  JNC   @C1_6_2
  CMP   CL,AL                       { CL: TARGET CARD RANK }
  JLE   @C1_6_4
  INC   AL

@C1_6_2:
  INC   BX
  CMP   BX,13
  JL    @C1_6_1
  POP   DX
  JMP   @C1_7

@C1_6_4:
  MOV   byte [AKQASUM_+ESI],AH      { AH: SIDE NO. THAT DOES NOT HAVE SPECIFIC CARD }
  MOV   byte [AKQCARD_+ESI],BL      { BL: CARD NO. }

  POP   DX
  CMP   CH,$FF                      { DOUBLE FINESS ? }
  JE    @C1_7
                                    { / CONVERT RANK TO CARD NO. / }
  XOR   AL,AL
  XOR   BX,BX                       { BX: CARD NO. }

@C1_6_5:
  SHR   DX,1
  JNC   @C1_6_6
  CMP   CH,AL                       { CH: TARGET CARD RANK }
  JLE   @C1_6_7
  INC   AL

@C1_6_6:
  INC   BX
  CMP   BX,13
  JL    @C1_6_5
  JMP   @C1_7

@C1_6_7:                             { / 4TH HAND DOES NOT HAVE TARGET CARD / }
  MOV   CL,AH                        { CL: 4TH HAND SIDE NO. }
  XOR   AX,AX
  MOV   AL, byte [PSUIT_]
  MOV   DL,13
  MUL   DL
  ADD   BL,AL
  TEST  byte [EBX+PCSTAT_],4
  JNZ   @C1_7
  MOV   AL,8
  SHL   AL,CL
  OR    byte [EBX+PCSTAT_],AL

 {         ** SET DECLARER'S PLAY SUIT **************************** }

@C1_7:
  CMP   [TSUIT_],4                  { NOTRUMP? }
  JNE   @C1_8
  CMP   [NTURN_],0                  { NTURN=0? }
  JNE   @C1_8
  CMP   [TRK_],7                    { FIRST 5 TRICK ? }
  JLE   @C1_8

  XOR   BX,BX
  MOV   BL,[PSX_]
  CMP   byte [EBX+NTO_],10          { 1ST ROUND LEAD ? }
  JL    @C1_8
  SHL   BX,2
  ADD   BL,[PLYSIDE_]
  CMP   byte [EBX+PLAYEDMK_],0      { NOT PLAYED YET ? }
  JNE   @C1_8

  MOV   AL,[PLYSIDE_]
  AND   AL,2
  MOV   AH,[DECLS_]
  AND   AH,2
  CMP   AL,AH                       { DECLARER SIDE ? }
  JNE   @C1_8

  CMP   [DCLSUIT1_],4               { DCLSUIT1 ALREADY IS SET? }
  JNE   @C1_7_3
  XOR   BX,BX
  MOV   BL,[LEADP_]
  MOV   AL, byte [EBX+PSUIT_]
  MOV   [DCLSUIT1_],AL              { DCLSUIT1=PLAYED SUIT BY DECLARER }
  JMP   @C1_8

@C1_7_3:
  CMP   [DCLSUIT2_],4               { DCLSUIT2 ALREADY IS SET? }
  JNE   @C1_8
  XOR   BX,BX
  MOV   BL,[LEADP_]
  MOV   AL, byte [EBX+PSUIT_]
  CMP   AL,[DCLSUIT1_]              { PLAYED SUIT BY DECLARER=DCLSUIT1 ? }
  JE    @C1_8
  MOV   [DCLSUIT2_],AL              { DCLSUIT2=PLAYED SUIT BY DECLARER }

 {         ** SET MHSIDE AND MHLEAD (DEFENDER SIDE) ******************** }

@C1_8:
  CMP   [NTURN_],3                  { NTURN=3? }
  JNE   @C1_8_20
  MOV   AL,[PLYSIDE_]
  CMP   AL,[DECLS_]                 { 4TH HAND IS DECLARER ? }
  JNE   @C1_8_20

  XOR   BX,BX
  MOV   BL,[PSX_]
  CMP   byte [EBX+MHSIDE_],4        { MHSIDE(PSX)=4 ? }
  JNE   @C1_8_20
  CMP   byte [EBX+NTO_],7           { 1ST OR 2ND ROUND LEAD (7+CARD LEFT) ? }
  JL    @C1_8_20
  MOV   AX, word [PSUIT_]           { ALL CARDS ARE SAME SUIT? }
  CMP   AL,AH
  JNE   @C1_8_1
  CMP   AX, word [PSUIT_+2]
  JE    @C1_8_2

@C1_8_1:
  CMP   byte [EBX+NTO_],8           { 1ST OR 2ND ROUND LEAD (8+CARD LEFT) ? }
  JL    @C1_8_20
  XOR   BX,BX
  MOV   BL,[LEADP_]
  MOV   AL, byte [EBX+PSUIT_]
  MOV   BX,3

@C1_8_1B:
  MOV   AH, byte [EBX+PSUIT_]
  CMP   AL, AH
  JE    @C1_8_1C
  CMP   AH,[TSUIT_]                 { DUMMY(2ND HAND) IS VOID AND }
  JE    @C1_8_20                    { DISCARD (NOT RUFF) ?        }
  CMP   BL,[DUMMY_]
  JNE   @C1_8_20

@C1_8_1C:
  DEC   BX
  JNS   @C1_8_1B

@C1_8_2:
  XOR   BX,BX
  MOV   BL,[LEADP_]
  MOV   AL, byte [EBX+PSUIT_]       { AL: LEAD SUIT    }
  MOV   DL, byte [EBX+PRNK_]        { DL: WINNING RANK }
  MOV   DH,[LEADP_]                 { DH: WINNING SIDE }
  MOV   BX,3

@C1_8_2B:
  CMP   AL, byte [EBX+PSUIT_]
  JNE   @C1_8_2D
  CMP   DL, byte [EBX+PRNK_]
  JL    @C1_8_2D
  MOV   DL, byte [EBX+PRNK_]
  MOV   DH,BL

@C1_8_2D:
  DEC   BX
  JNS   @C1_8_2B

@C1_8_3:
  XOR   BX,BX
  MOV   BL,[LEADP_]
  MOV   BL, byte [EBX+PSUIT_]
  SHL   BX,2
  ADD   BL,[DUMMY_]
  SHL   BX,1
  MOV   DI, word [EBX+RNKO_]       { DI: DUMMY HAND }
  CMP   DH,[DECLS_]
  JE    @C1_8_5
  CMP   DH,[DUMMY_]
  JNE   @C1_8_12
                                   { /(1) WINNING SIDE IS DUMMY / }
  AND   DI,$F
  CMP   DI,0                       { Ax.., Jx.. OR xx.. IN DUMMY ? }
  JE    @C1_8_7
  CMP   DI,1
  JE    @C1_8_7
  CMP   DI,8
  JE    @C1_8_7

  CMP   DL,4                       { WON BY HONOR (A,K,Q,J,10) CARD ? }
  JG    @C1_8_20
  CMP   DI,2                       { Kx.., AJx.., Qx.., OR AQx.. ? }
  JE    @C1_8_7
  CMP   DI,4
  JE    @C1_8_7
  CMP   DI,5
  JE    @C1_8_7
  CMP   DI,9
  JE    @C1_8_7

  CMP   [TSUIT_],4                 { TRUMP CONTRACT OR }
  JNE   @C1_8_4                    { BSUITMN(3RD HAND SIDE,I)<4 ? }
  XOR   BX,BX
  MOV   BL,[LEADP_]
  SHL   BX,2
  MOV   AH, byte [EBX+SIDE_+2]     { 3RD HAND SIDE NO. }
  MOV   BL,[PSX_]
  SHL   BX,2
  ADD   BL,AH
  CMP   byte [EBX+BSUITMN_],4
  JGE   @C1_8_20

@C1_8_4:                            { KJx OR QJx ? }
  CMP   DI,$A
  JE    @C1_8_7
  CMP   DI,$C
  JE    @C1_8_7
  JMP   @C1_8_20

@C1_8_5:                           { /(2),(3) WINNING SIDE IS DECLARER / }
  AND   DI,$F
  CMP   DI,0                       { Ax.., AKx.. OR x.. IN DUMMY ? }
  JE    @C1_8_6
  CMP   DI,1
  JE    @C1_8_6
  CMP   DI,3
  JE    @C1_8_6
  JMP   @C1_8_12

@C1_8_6:
  XOR   BX,BX
  MOV   BL,[LEADP_]
  CMP   byte [EBX+PRNK_],2         { 1ST HAND LEAD Q ? }
  JNE   @C1_8_6A
  CMP   [TSUIT_],4                 { NOTRUMP ? }
  JE    @C1_8_12
  JMP   @C1_8_6C

@C1_8_6A:
  CMP   byte [EBX+PRNK_],3         { 1ST HAND LEAD J ? }
  JNE   @C1_8_6C
  CMP   DL,2                       { 4TH HAND WIN WITH Q ? }
  JNE   @C1_8_6C
  MOV   BL,[PSX_]
  CMP   byte [EBX+NTO_],13         { 1ST LEAD ? }
  JNE   @C1_8_6C
  CMP   DI,0                       { x.. IN DUMMY ? }
  JNE   @C1_8_6C

  MOV   BL,[LEADP_]
  SHL   BX,2
  ADD   BX,2
  MOV   CL, byte [EBX+SIDE_]        { CL: 3RD HAND SIDE NO. }
  MOV   BL,[PSX_]
  MOV   byte [EBX+MHSIDE_],CL       { MHSIDE(PSX)=3RD HAND SIDE NO. }
  MOV   byte [EBX+MHCARD_],1       { MHCARD(PSX)=KING }
  JMP   @C1_8_20

@C1_8_6C:
  MOV   BL, byte [EBX+PSUIT_]
  SHL   BX,2
  ADD   BL,[DUMMY_]
  CMP   byte [EBX+NSUITO_],2       { 2+CARD IN DUMMY ? }
  JL    @C1_8_7

  MOV   BL,[LEADP_]
  SHL   BX,2
  MOV   BL, byte [EBX+SIDE_+2]     { BL: 3RD HAND SIDE NO. }
  MOV   AH, byte [EBX+PRNK_]
  MOV   BL,[DUMMY_]
  CMP   AH, byte [EBX+PRNK_]       { 3RD HAND PLAYED HIGHER THAN 2ND HAND ? }
  JGE   @C1_8_7
  MOV   BL,[LEADP_]
  CMP   AH, byte [EBX+PRNK_]       { 3RD HAND PLAYED HIGHER THAN 1ST HAND ? }
  JGE   @C1_8_7

  MOV   BL, byte [EBX+PSUIT_]
  SHL   BX,2
  ADD   BL,[LEADP_]
  SHL   BX,1
  MOV   DI, word [EBX+RNKO_]        { REFER ORIGINAL HAND OF 1ST PLAYER }
  XOR   CL,CL                       { BUT THIS INFO. WILL BE USED ONLY WHEN }
                                    { 1ST PLAYER'S PLAY. (THIS IS NOT CHEATING) }
@C1_8_6D:
  SHR   DI,1
  JC    @C1_8_6E
  INC   CL                          { CL: HIGEST RANK IN 1ST PLAYER'S HAND }
  CMP   CL,12
  JL    @C1_8_6D

@C1_8_6E:
  CMP   CL,AH                       { 1ST HAND HAS HIGER CARD THAN 3RD HAND PLAY CARD ? }
  JG    @C1_8_7
  CMP   CL,DL
  JLE   @C1_8_7
  MOV   DL,CL

@C1_8_7:
  MOV   BL,[LEADP_]
  SHL   BX,2
  ADD   BX,2
  MOV   CL, byte [EBX+SIDE_]        { CL: 3RD HAND SIDE NO. }
  MOV   BL,[PSX_]
  MOV   byte [EBX+MHSIDE_],CL       { MHSIDE(PSX)=3RD HAND SIDE NO. }

  MOV   BL,[PSX_]
  MOV   SI,BX                       { SI: SUIT NO. }
  MOV   CL,DL                       { CL: RANK NO. OF WINNING CARD. }
  SHL   SI,1
  MOV   DX, word [ESI+REMC_]
  SHR   SI,1
  XOR   CH,CH
  XOR   BX,BX                       { BX: CARD NO. }

@C1_8_8:
  SHR   DX,1
  JNC   @C1_8_9
  CMP   CL,CH
  JLE   @C1_8_10
  INC   CH

@C1_8_9:
  INC   BX
  CMP   BX,13
  JL    @C1_8_8
  XOR   BX,BX

@C1_8_10:
  MOV   DL,BL
  MOV   BL,[PSX_]
  MOV   byte [EBX+MHCARD_],DL       { MHCARD(PSX)=WINNING CARD NO. }
  JMP   @C1_8_20

@C1_8_12:                           {(4) 3RD HAND CAN NOT FINNESS DUMMY'S CARD }
  XOR   BX,BX
  MOV   BL,[LEADP_]
  SHL   BX,2
  MOV   BL, byte [EBX+SIDE_+2]
  MOV   AH, byte [EBX+PRNK_]
  CMP   AH,2                        { 3RD HAND PLAY RANK 0, 1, OR 2 ?}
  JG    @C1_8_20
  INC   AH
  MOV   BL,[DUMMY_]
  CMP   AH, byte [EBX+PRNK_]        { DUMMY(2ND HAND) PLAYS JUST BELOW RANK ? }
  JE    @C1_8_20

  MOV   BL,[LEADP_]
  MOV   BL, byte [EBX+PSUIT_]
  SHL   BX,2
  ADD   BL,[DUMMY_]
  SHL   BX,1
  MOV   DI, word [EBX+RNKO_]       { DI: DUMMY HAND }
  MOV   BL,AH
  SHL   BX,1
  TEST  word [EBX+MASK1_],DI       { DUMMY HAS JUST BELOW RANK ? }
  JZ    @C1_8_20
                                   { 3RD HAND DOES NOT HAS 2 RANK BELOW CARD }
  MOV   CL,AH
  INC   CL                         { CL: TARGET CARD RANK }
  MOV   BL,[LEADP_]
  MOV   BL, byte [EBX+PSUIT_]
  SHL   BX,1
  MOV   DX, word [EBX+REMC_]
  XOR   CH,CH
  XOR   BX,BX                       { BX: CARD NO. }

@C1_8_14:
  SHR   DX,1
  JNC   @C1_8_15
  CMP   CL,CH
  JLE   @C1_8_16
  INC   CH

@C1_8_15:
  INC   BX
  CMP   BX,13
  JL    @C1_8_14
  JMP   @C1_8_20

@C1_8_16:                           { / 3RD HAND HAS TARGET CARD / }
  XOR   AX,AX
  PUSH  BX
  XOR   BX,BX
  MOV   BL,[LEADP_]
  MOV   AL, byte [EBX+PSUIT_]
  POP   BX
  MOV   DL,13
  MUL   DL
  ADD   BL,AL
  TEST  byte [EBX+PCSTAT_],4
  JNZ   @C1_8_20
  PUSH  BX
  XOR   BX,BX
  MOV   BL,[LEADP_]
  SHL   BX,2
  MOV   BL, byte [EBX+SIDE_+2]
  SHL   BX,1
  MOV   AX, word [EBX+MASK1_]
  POP   BX
  SHL   AX,3
  OR    byte [EBX+PCSTAT_],AL

 {** SET DRPSIDE AND DRPCARD1,DRPCARD2 (CASE 1: 2ND HIGH) *********** }

@C1_8_20:
  XOR   BX,BX
  MOV   BL,[LEADP_]
  MOV   AL, byte [EBX+PSUIT_]       { AL: LEAD SUIT }
  MOV   AH, byte [EBX+PRNK_]        { AH: LEAD RANK }

  CMP   [NTURN_],1                  { NTURN=1 OR 3 ?}
  JE    @C1_8_21
  CMP   [NTURN_],3
  JE    @C1_8_22
  JMP   @C1_9

@C1_8_21:
  MOV   BL,AL
  CMP   byte [DRPSIDE_+EBX],4       { NO DROP INFO ?}
  JNE   @C1_9

@C1_8_22:
  XOR   BX,BX
  MOV   BL,[LEADP_]
  SHL   BX,2
  MOV   BL, byte [EBX+SIDE_+1]
  CMP   AL, byte [EBX+PSUIT_]       { 2ND HAND FOLLOW THE SUIT ?}
  JNE   @C1_9
  MOV   DL, byte [EBX+PRNK_]        { DL: PLAY RANK OF 2ND HAND }
  CMP   DL,2                        { 2ND HAND PLAY RANK 0,1, OR 2 ?}
  JG    @C1_9
  MOV   DH,DL
  ADD   DH,3
  CMP   AH,DH                       { 1ST HAND PLAY 3 OR MORE LOWER CARD ?}
  JL    @C1_9
  MOV   DH,BL                       { DH: 2ND HAND SIDE NO.}

  MOV   BL,[LEADP_]
  SHL   BX,2
  MOV   BL, byte [EBX+SIDE_+2]
  CMP   BL,[DUMMY_]                 { 3RD HAND IS DUMMY ?}
  JNE   @C1_9
  MOV   BL,AH
  SHL   BX,1
  MOV   SI, word [EBX+MASK1_]       { SI: LEAD CARD MASK }
  MOV   BL,AL
  SHL   BX,2
  ADD   BL,[DUMMY_]
  SHL   BX,1
  MOV   CL,AH                       { CL: EQUIVALENT RANK OF LEAD CARD IN DUMMY }
  SHR   SI,1
  TEST  word [EBX+RNKO_],SI
  JZ    @C1_8_22_4
  DEC   CL
  SHR   SI,1
  TEST  word [EBX+RNKO_],SI
  JZ    @C1_8_22_2
  DEC   CL
  SHR   SI,1
  TEST  word [EBX+RNKO_],SI
  JZ    @C1_8_22_2
  DEC   CL

@C1_8_22_2:
  MOV   CH,DL
  ADD   CH,3
  CMP   CL,CH                       { 1ST HAND PLAY 3 OR MORE LOWER CARD ?}
  JL    @C1_9

@C1_8_22_4:
  MOV   BL,AL
  SHL   BX,2
  ADD   BL,[DUMMY_]
  SHL   BX,1
  CMP   word [EBX+RNKO_],0           { VOID ?}
  JNE   @C1_8_23
  CMP   [TSUIT_],4
  JE    @C1_9
  MOV   BL,[TSUIT_]
  SHL   BX,2
  ADD   BL,[DUMMY_]
  CMP   byte [EBX+NSUITO_],0         { DUMMY HAS TRUMP ?}
  JE    @C1_9
  JMP   @C1_8_25

@C1_8_23:
  MOV   CX, word [EBX+RNKO_]         { EXCEPTION: DUMMY HAS AJ.. AND 2ND HAND PLAY Q }
  AND   CX,$F
  CMP   CX,9
  JNE   @C1_8_24
  CMP   DL,2
  JE    @C1_9

@C1_8_24:
  TEST  word [EBX+RNKO_],1           { DUMMY HAS RANK 0 ?}
  JNZ   @C1_8_25
  CMP   DL,2
  JNE   @C1_9
  TEST  word [EBX+RNKO_],2           { DUMMY HAS RANK 1 ?}
  JZ    @C1_9

@C1_8_25:
  XOR   AH,AH
  MOV   SI,AX                       { SI: SUIT NO. }
  MOV   byte [DRPSIDE_+ESI],DH      { DRPSIDE(SUIT)=2ND HAND SIDE }
                                    { GET NEXT LOWER RANK CARD NO. }
  MOV   CL,DL
  INC   CL                          { CL: NEXT LOWER RANK OF 2ND HAND PLAY }
  XOR   CH,CH
  XOR   BX,BX                       { BX: CARD NO. }
  SHL   SI,1
  MOV   DX, word [ESI+REMC_]
  SHR   SI,1

@C1_8_27:
  SHR   DX,1
  JNC   @C1_8_29
  CMP   CH,CL
  JG    @C1_8_30
  JNE   @C1_8_28
  MOV   byte [DRPCARD1_+ESI],BL     { DRPCARD1(SUIT)=NEXT LOWER RANK CARD NO. }

@C1_8_28:
  INC   CH

@C1_8_29:
  INC   BX
  CMP   BX,13
  JL    @C1_8_27
  MOV   byte [DRPSIDE_+ESI],4       { <== NO NEXT-NEXT LOWER RANK CARDS (IMPOSSIBLE)}
  JMP   @C1_9

@C1_8_30:
  MOV   byte [DRPCARD2_+ESI],BL     { DRPCARD2(SUIT)=NEXT-NEXT LOWER RANK CARD NO. }
  JMP   @C1_10

 {** SET DRPSIDE AND DRPCARD1,DRPCARD2 (CASE 2: DROP) *************** }

@C1_9:
  CMP   [NTURN_],0                  { NTURN=0? }
  JE    @C1_10
  CMP   [NTURN_],3                  { NTURN=3? }
  JE    @C1_9_0B
  XOR   BX,BX
  MOV   BL,[LEADP_]
  MOV   BL, byte [EBX+PSUIT_]
  CMP   byte [DRPSIDE_+EBX],4       { DRPSIDE(I)=4 AND NTURN=1 OR 2 ? }
  JNE   @C1_10

@C1_9_0B:
  XOR   AX,AX
  MOV   AL,[NTURN_]
  MOV   [NTURNW_],AX

  MOV   [OPPREAL_],0
  XOR   BX,BX
  MOV   BL,[LEADP_]
  SHL   BX,2
  ADD   BX,[NTURNW_]
  MOV   BL, byte [EBX+SIDE_]
  MOV   AL, byte [EBX+SIDE_]
  MOV   BL, byte [EBX+PSUIT_]
  SHL   BX,2
  ADD   BL,AL
  XOR   BX,2
  CMP   byte [EBX+BSUITMN_],4       { OPPREDAL=1 IF PLAY SUIT IS OPP'S REAL SUIT ? }
  JL    @C1_9_0B_2
  MOV   [OPPREAL_],1
  JMP   @C1_9_0C

@C1_9_0B_2:
  XOR   BX,1
  CMP   byte [EBX+BSUITMN_],4
  JL    @C1_9_0C
  MOV   [OPPREAL_],1

@C1_9_0C:
  XOR   BX,BX
  MOV   BL,[LEADP_]
  MOV   BL, byte [EBX+PSUIT_]
  MOV   byte [DRPSIDE_+EBX],4       { RESET DRPSIDE(I) }

  XOR   BX,BX                       { NTURN=3: 3 OR 4 PLAYERS PLAY LEAD SUIT ? }
  MOV   BL,[LEADP_]                 { NTURN=1 OR 2: ALL LAYERS PLAY LEAD SUIT ?}
  MOV   AL, byte [EBX+PSUIT_]
  XOR   DL,DL
  MOV   SI,0                        { SI: PLAY TURN }

@C1_9_0D:
  XOR   BX,BX
  MOV   BL,[LEADP_]
  SHL   BX,2
  ADD   BX,SI
  MOV   BL, byte [EBX+SIDE_]
  CMP   AL, byte [EBX+PSUIT_]
  JE    @C1_9_0E
  INC   DL

@C1_9_0E:
  INC   SI
  CMP   SI,[NTURNW_]
  JLE   @C1_9_0D
  CMP   DL,1
  JG    @C1_10
  JL    @C1_9_1
  CMP   [NTURN_],3
  JNE   @C1_10
                                    { / CASE 1: ACE DROPPED / }
@C1_9_1:
  XOR   BX,BX
  MOV   BL,[LEADP_]
  MOV   AL, byte [EBX+PSUIT_]       { AL: LEAD SUIT    }
  MOV   AH,[TSUIT_]
  MOV   DL,0                        { DL: RUFF FLAG }
  MOV   DH,4                        { DH: DROP SIDE }
  MOV   SI,0                        { SI: PLAY TURN }

@C1_9_1B:
  XOR   BX,BX
  MOV   BL,[LEADP_]
  SHL   BX,2
  ADD   BX,SI
  MOV   BL, byte [EBX+SIDE_]
  CMP   AL, byte [EBX+PSUIT_]
  JE    @C1_9_1E
  CMP   AH, byte [EBX+PSUIT_]       { RUFF ? }
  JNE   @C1_9_1G
  MOV   DL,1
  JMP   @C1_9_1G

@C1_9_1E:
  CMP   byte [EBX+PRNK_],1          { SOMEONE PLAY 2ND RANK ? }
  JE    @C1_9_3
  CMP   DL,1                        { ALREADY RUFFED ? }
  JE    @C1_9_1F
  JMP   @C1_9_1G

@C1_9_1F:
  CMP   byte [EBX+PRNK_],0          { DROP 1ST RANK CARD ? }
  JNE   @C1_9_1G
  MOV   DH,BL

@C1_9_1G:
  INC   SI
  CMP   SI,[NTURNW_]
  JLE   @C1_9_1B

  CMP   DH,4                        { SOMEONE DROP 1ST RANK ? }
  JE    @C1_9_3

  CMP   [OPPREAL_],1                { PLAY SUIT IS OPP'S REAL SUIT ? }
  JE    @C1_9_1H

  MOV   AH,[LEADP_]
  XOR   AH,1
  CMP   AH,DH                       { DROP SIDE IS PARTNER OF LEAD SIDE ? }
  JE    @C1_9_3

@C1_9_1H:
  CMP   DH,[DUMMY_]                 { DUMMMY DROP 1ST RANK }
  JE    @C1_9_3
  XOR   BX,BX
  MOV   BL,[LEADP_]
  MOV   BL, byte [EBX+PSUIT_]
  MOV   SI,BX                       { SI: SUIT NO. }
  SHL   BX,2
  ADD   BL,[DUMMY_]
  SHL   BX,1
  TEST  word [EBX+RNKO_],2          { DUMMY HAS 2ND RANK CARD ? }
  JZ    @C1_9_2
  CMP   DH,[DECLS_]                 { DECLARER DROP 1ST RANK ? }
  JE    @C1_9_3

@C1_9_2:
  MOV   byte [DRPSIDE_+ESI],DH      { DRPSIDE(SUIT)=DROP SIDE }
  SHL   SI,1
  MOV   DX, word [ESI+REMC_]
  SHR   SI,1
  XOR   CH,CH                       { GET 2ND RANK CARD NO. }
  XOR   BX,BX                       { BX: CARD NO. }

@C1_9_2B:
  SHR   DX,1
  JNC   @C1_9_2D
  CMP   CH,1
  JG    @C1_9_2E
  JNE   @C1_9_2C
  MOV   byte [DRPCARD1_+ESI],BL    { DRPCARD1(SUIT)=2ND RANK CARD NO. }

@C1_9_2C:
  INC   CH

@C1_9_2D:
  INC   BX
  CMP   BX,13
  JL    @C1_9_2B
  MOV   byte [DRPSIDE_+ESI],4      { <== NO 3RD RANK OR LOWER CARDS }
  JMP   @C1_10

@C1_9_2E:
  MOV   byte [DRPCARD2_+ESI],BL     { DRPCARD2(SUIT)=3RD RANK CARD NO. }
  JMP   @C1_10

                                    { / CASE 2: KING DROPPED / }
@C1_9_3:
  XOR   BX,BX
  MOV   BL,[LEADP_]
  MOV   AL, byte [EBX+PSUIT_]       { AL: LEAD SUIT    }
  MOV   AH,[TSUIT_]
  MOV   DL,0                        { DL: RUFF OR RANK 0 PLAY FLAG }
  MOV   DH,4                        { DH: DROP SIDE }
  MOV   SI,0                        { SI: PLAY TURN }

@C1_9_3B:
  XOR   BX,BX
  MOV   BL,[LEADP_]
  SHL   BX,2
  ADD   BX,SI
  MOV   BL, byte [EBX+SIDE_]
  CMP   AL, byte [EBX+PSUIT_]
  JE    @C1_9_3E
  CMP   AH, byte [EBX+PSUIT_]       { RUFF ? }
  JNE   @C1_9_3G
  MOV   DL,1
  JMP   @C1_9_3G

@C1_9_3E:
  CMP   byte [EBX+PRNK_],2          { SOMEONE PLAY 3RD RANK ? }
  JE    @C1_9_5
  CMP   DL,1                        { ALREADY PLAYED TOP CARD ? }
  JE    @C1_9_3F
  CMP   byte [EBX+PRNK_],0          { PLAY TOP CARD ? }
  JNE   @C1_9_3G
  MOV   DL,1
  JMP   @C1_9_3G

@C1_9_3F:
  CMP   byte [EBX+PRNK_],1          { DROP 2ND RANK CARD ? }
  JNE   @C1_9_3G
  MOV   DH,BL

@C1_9_3G:
  INC   SI
  CMP   SI,[NTURNW_]
  JLE   @C1_9_3B

  CMP   DH,4                        { SOMEONE DROP 2ND RANK ? }
  JE    @C1_9_5

  CMP   [OPPREAL_],1                { PLAY SUIT IS OPP'S REAL SUIT ? }
  JE    @C1_9_3H

  MOV   AH,[LEADP_]
  XOR   AH,1
  CMP   AH,DH                       { DROP SIDE IS PARTNER OF LEAD SIDE ? }
  JE    @C1_9_5

@C1_9_3H:
  CMP   DH,[DUMMY_]                 { DUMMMY DROP 2ND RANK }
  JE    @C1_9_5
  XOR   BX,BX
  MOV   BL,[LEADP_]
  MOV   BL, byte [EBX+PSUIT_]
  MOV   SI,BX                       { SI: SUIT NO. }
  SHL   BX,2
  ADD   BL,[DUMMY_]
  SHL   BX,1
  TEST  word [EBX+RNKO_],4          { DUMMY HAS 3RD RANK CARD ? }
  JZ    @C1_9_4
  CMP   DH,[DECLS_]                 { DECLARER DROP 2ND RANK ? }
  JE    @C1_9_5

@C1_9_4:
  MOV   byte [DRPSIDE_+ESI],DH      { DRPSIDE(SUIT)=DROP SIDE }
  SHL   SI,1
  MOV   DX, word [ESI+REMC_]
  SHR   SI,1
  XOR   CH,CH                       { GET 3RD RANK CARD NO. }
  XOR   BX,BX                       { BX: CARD NO. }

@C1_9_4B:
  SHR   DX,1
  JNC   @C1_9_4D
  CMP   CH,2
  JG    @C1_9_4E
  JNE   @C1_9_4C
  MOV   byte [DRPCARD1_+ESI],BL    { DRPCARD1(SUIT)=3RD RANK CARD NO. }

@C1_9_4C:
  INC   CH

@C1_9_4D:
  INC   BX
  CMP   BX,13
  JL    @C1_9_4B
  MOV   byte [DRPSIDE_+ESI],4      { <== NO 4TH RANK OR LOWER CARDS }
  JMP   @C1_10

@C1_9_4E:
  MOV   byte [DRPCARD2_+ESI],BL     { DRPCARD2(SUIT)=4TH RANK CARD NO. }
  JMP   @C1_10

                                    { / CASE 3: QUEEN DROPPED / }
@C1_9_5:
  XOR   BX,BX
  MOV   BL,[LEADP_]
  MOV   AL, byte [EBX+PSUIT_]       { AL: LEAD SUIT    }
  MOV   AH,[TSUIT_]
  MOV   DL,0                        { DL: RUFF OR RANK 0 OR 1 PLAY FLAG }
  MOV   DH,4                        { DH: DROP SIDE }
  MOV   SI,0                        { SI: PLAY TURN }

@C1_9_5B:
  XOR   BX,BX
  MOV   BL,[LEADP_]
  SHL   BX,2
  ADD   BX,SI
  MOV   BL, byte [EBX+SIDE_]
  CMP   AL, byte [EBX+PSUIT_]
  JE    @C1_9_5E
  CMP   AH, byte [EBX+PSUIT_]       { RUFF ? }
  JNE   @C1_9_5G
  MOV   DL,1
  JMP   @C1_9_5G

@C1_9_5E:
  CMP   byte [EBX+PRNK_],3          { SOMEONE PLAY 4TH RANK ? }
  JE    @C1_9_7
  CMP   DL,1                        { ALREADY PLAYED RANK 0 OR 1 ? }
  JE    @C1_9_5F
  CMP   byte [EBX+PRNK_],1          { PLAY RANK 0 OR 1 ? }
  JG    @C1_9_5G
  MOV   DL,1
  MOV   CL,0
  CMP   byte [EBX+PRNK_],1          { PLAY RANK 1 ? }
  JNE   @C1_9_5G
  MOV   CL,1                        { CL=1 IF PLAY RANK 1 }
  JMP   @C1_9_5G

@C1_9_5F:
  CMP   byte [EBX+PRNK_],2          { DROP 3RD RANK CARD ? }
  JNE   @C1_9_5G
  MOV   DH,BL

@C1_9_5G:
  INC   SI
  CMP   SI,[NTURNW_]
  JLE   @C1_9_5B

  CMP   DH,4                        { SOMEONE DROP 3RD RANK ? }
  JE    @C1_9_7

  CMP   [OPPREAL_],1                { PLAY SUIT IS OPP'S REAL SUIT ? }
  JE    @C1_9_5H

  MOV   AH,[LEADP_]
  XOR   AH,1
  CMP   AH,DH                       { DROP SIDE IS PARTNER OF LEAD SIDE ? }
  JE    @C1_9_7

@C1_9_5H:
  CMP   DH,[DUMMY_]                 { DUMMMY DROP 3RD RANK }
  JE    @C1_9_7
  XOR   BX,BX
  MOV   BL,[LEADP_]
  MOV   BL, byte [EBX+PSUIT_]
  MOV   SI,BX                       { SI: SUIT NO. }
  SHL   BX,2
  ADD   BL,[DUMMY_]
  SHL   BX,1
  TEST  word [EBX+RNKO_],8          { DUMMY HAS 4TH RANK CARD ? }
  JZ    @C1_9_6
  CMP   DH,[DECLS_]                 { DECLARER DROP 3RD RANK ? }
  JE    @C1_9_7

@C1_9_6:
  MOV   byte [DRPSIDE_+ESI],DH      { DRPSIDE(SUIT)=DROP SIDE }
  MOV   [DRPSIDEW_],DH
  SHL   SI,1
  MOV   DX, word [ESI+REMC_]
  SHR   SI,1
  XOR   CH,CH                       { GET 4TH RANK CARD NO. }
  XOR   BX,BX                       { BX: CARD NO. }

@C1_9_6B:
  SHR   DX,1
  JNC   @C1_9_6D
  CMP   CH,3
  JG    @C1_9_6E
  JNE   @C1_9_6C
  MOV   byte [DRPCARD1_+ESI],BL    { DRPCARD1(SUIT)=4TH RANK CARD NO. }

@C1_9_6C:
  INC   CH

@C1_9_6D:
  INC   BX
  CMP   BX,13
  JL    @C1_9_6B
  MOV   byte [DRPSIDE_+ESI],4      { <== NO 5TH RANK OR LOWER CARDS }
  JMP   @C1_9_6F

@C1_9_6E:
  MOV   byte [DRPCARD2_+ESI],BL    { DRPCARD2(SUIT)=5TH RANK CARD NO. }

@C1_9_6F:                          { / IF Q DROPS UNDER K, A DOES NOT EXISTS / }
  CMP   CL,1                       { HIGHEST PLAY CARD = RANK 1 ? }
  JNE   @C1_10
  SHL   SI,1
  MOV   DX, word [ESI+REMC_]
  SHR   SI,1
  XOR   CH,CH                       { GET CARD NO. OF RANK 0 }
  XOR   BX,BX                       { BX: CARD NO. }

@C1_9_6G:
  SHR   DX,1
  JNC   @C1_9_6H
  CMP   CH,0                        { RANK 0 ? }
  JE    @C1_9_6J
  INC   CH

@C1_9_6H:
  INC   BX
  JMP   @C1_9_6G

@C1_9_6J:
  MOV   AX,SI
  MOV   DL,13
  MUL   DL
  ADD   BL,AL
  PUSH  BX
  MOV   BL,[DRPSIDEW_]
  SHL   BX,1
  MOV   AX, word [MASK1_+EBX]
  POP   BX
  SHL   AX,3
  OR    byte [EBX+PCSTAT_],AL       { RANK 0 DOES NOT EXIST IN DROP SIDE }
  JMP   @C1_10

                                    { / CASE 4: JACK DROPPED / }
@C1_9_7:
  XOR   BX,BX
  MOV   BL,[LEADP_]
  MOV   AL, byte [EBX+PSUIT_]       { AL: LEAD SUIT    }
  MOV   AH,[TSUIT_]
  MOV   DL,0                        { DL: RUFF OR RANK 0, 1 OR 2 PLAY FLAG }
  MOV   DH,4                        { DH: DROP SIDE }
  MOV   SI,0                        { SI: PLAY TURN }

@C1_9_7B:
  XOR   BX,BX
  MOV   BL,[LEADP_]
  SHL   BX,2
  ADD   BX,SI
  MOV   BL, byte [EBX+SIDE_]
  CMP   AL, byte [EBX+PSUIT_]
  JE    @C1_9_7E
  CMP   AH, byte [EBX+PSUIT_]       { RUFF ? }
  JNE   @C1_9_7G
  MOV   DL,1
  JMP   @C1_9_7G

@C1_9_7E:
  CMP   byte [EBX+PRNK_],4          { SOMEONE PLAY 5TH RANK ? }
  JE    @C1_10
  CMP   DL,1                        { ALREADY PLAYED RANK 0, 1 OR 2 ? }
  JE    @C1_9_7F
  CMP   byte [EBX+PRNK_],2          { PLAY RANK 0, 1 OR 2 ? }
  JG    @C1_9_7G
  MOV   DL,1
  MOV   CL,0
  CMP   byte [EBX+PRNK_],2          { PLAY RANK 2 ? }
  JNE   @C1_9_7G
  MOV   CL,1                        { CL=1 IF PLAY RANK 2 }
  JMP   @C1_9_7G

@C1_9_7F:
  CMP   byte [EBX+PRNK_],3          { DROP 4TH RANK CARD ? }
  JNE   @C1_9_7G
  MOV   DH,BL

@C1_9_7G:
  INC   SI
  CMP   SI,[NTURNW_]
  JLE   @C1_9_7B

  CMP   DH,4                        { SOMEONE DROP 4TH RANK ? }
  JE    @C1_10
  XOR   BX,BX
  MOV   BL,DH
  CMP   byte [EBX+PERSON_],0        { DROP SIDE IS COMPUTER PLAYER ? }
  JNE   @C1_10

  CMP   [OPPREAL_],1                { PLAY SUIT IS OPP'S REAL SUIT ? }
  JE    @C1_9_7H

  MOV   AH,[LEADP_]
  XOR   AH,1
  CMP   AH,DH                       { DROP SIDE IS PARTNER OF LEAD SIDE ? }
  JE    @C1_10

@C1_9_7H:
  CMP   DH,[DUMMY_]                 { DUMMMY DROP 4TH RANK }
  JE    @C1_10
  XOR   BX,BX
  MOV   BL,[LEADP_]
  MOV   BL, byte [EBX+PSUIT_]
  MOV   SI,BX                       { SI: SUIT NO. }
  SHL   BX,2
  ADD   BL,[DUMMY_]
  SHL   BX,1
  TEST  word [EBX+RNKO_],$10        { DUMMY HAS 5TH RANK CARD ? }
  JZ    @C1_9_8
  CMP   DH,[DECLS_]                 { DECLARER DROP 4TH RANK ? }
  JE    @C1_10

@C1_9_8:
  MOV   byte [DRPSIDE_+ESI],DH      { DRPSIDE(SUIT)=DROP SIDE }
  MOV   [DRPSIDEW_],DH
  SHL   SI,1
  MOV   DX, word [ESI+REMC_]
  SHR   SI,1
  XOR   CH,CH                       { GET 5TH RANK CARD NO. }
  XOR   BX,BX                       { BX: CARD NO. }

@C1_9_8B:
  SHR   DX,1
  JNC   @C1_9_8D
  CMP   CH,4
  JG    @C1_9_8E
  JNE   @C1_9_8C
  MOV   byte [DRPCARD1_+ESI],BL     { DRPCARD1(SUIT)=5TH RANK CARD NO. }

@C1_9_8C:
  INC   CH

@C1_9_8D:
  INC   BX
  CMP   BX,13
  JL    @C1_9_8B
  MOV   byte [DRPSIDE_+ESI],4      { <== NO 6TH RANK OR LOWER CARDS }
  JMP   @C1_9_8F

@C1_9_8E:
  MOV   byte [DRPCARD2_+ESI],BL    { DRPCARD2(SUIT)=6TH RANK CARD NO. }

@C1_9_8F:                          { / IF J DROPS UNDER Q, K DOES NOT EXISTS / }
  CMP   CL,1                       { HIGHEST PLAY CARD = RANK 2 ? }
  JNE   @C1_10
  SHL   SI,1
  MOV   DX, word [ESI+REMC_]
  SHR   SI,1
  XOR   CH,CH                       { GET CARD NO. OF RANK 1 }
  XOR   BX,BX                       { BX: CARD NO. }

@C1_9_8G:
  SHR   DX,1
  JNC   @C1_9_8H
  CMP   CH,1                        { RANK 1 ? }
  JE    @C1_9_8J
  INC   CH

@C1_9_8H:
  INC   BX
  JMP   @C1_9_8G

@C1_9_8J:
  MOV   AX,SI
  MOV   DL,13
  MUL   DL
  ADD   BL,AL
  PUSH  BX
  MOV   BL,[DRPSIDEW_]
  SHL   BX,1
  MOV   AX, word [MASK1_+EBX]
  POP   BX
  SHL   AX,3
  OR    byte [EBX+PCSTAT_],AL       { RANK 1 DOES NOT EXIST IN DROP SIDE }

{***** DEFENDER'S LEAD (Q,J,10) WON *****}

@C1_10:
  CMP   [NTURN_],3                  { NTURN=3? }
  JNE   @C1_10_10

  MOV   AX, word [PSUIT_]           { ALL CARDS ARE SAME SUIT? }
  CMP   AL,AH
  JNE   @C1_10_10
  CMP   AX, word [PSUIT_+2]
  JNE   @C1_10_10
  XOR   BX,BX
  MOV   BL,[LEADP_]
  MOV   AL, byte [EBX+PRNK_]
  CMP   AL,2                        { 1ST HAND PLAY RANK 2, 3, OR 4 ? }
  JL    @C1_10_10
  CMP   AL,4
  JG    @C1_10_10
  CMP   AL, byte [PRNK_]            { 1ST HAND WON ? }
  JG    @C1_10_10
  CMP   AL, byte [PRNK_+1]
  JG    @C1_10_10
  CMP   AL, byte [PRNK_+2]
  JG    @C1_10_10
  CMP   AL, byte [PRNK_+3]
  JG    @C1_10_10

  MOV   BL,[LEADP_]
  CMP   byte [EBX+PERSON_],0        { 1ST HAND IS COMPUTER PLAYER ? }
  JNE   @C1_10_10
  CMP   BL,[DECLS_]                 { 1ST HAND IS DEFENDER ? }
  JE    @C1_10_10
  CMP   BL,[DUMMY_]
  JE    @C1_10_10
  MOV   BL, byte [PSUIT_]
  SHL   BX,2
  ADD   BL,[LEADP_]
  SHL   BX,1
  MOV   AX, word [EBX+RNKO_]
  MOV   BL,[LEADP_]
  MOV   BL, byte [EBX+PRNK_]
  SHL   BX,1
  MOV   DX, word [EBX+MASK1_]
  SHL   DX,1
  TEST  AX,DX                       { LEAD FROM 3+ SEQUENCE CARDS ? }
  JZ    @C1_10_2
  SHL   DX,1
  TEST  AX,DX
  JZ    @C1_10_2
  JMP   @C1_10_10

@C1_10_2:
  MOV   BL, byte [PSUIT_]
  SHL   BX,2
  ADD   BL,[DUMMY_]
  SHL   BX,1
  MOV   AX, word [EBX+RNKO_]
  MOV   BL,[LEADP_]
  MOV   BL, byte [EBX+PRNK_]
  DEC   BL
  MOV   CL,BL                       { CL: TARGET CARD RANK }
  SHL   BX,1
  MOV   DX, word [EBX+MASK1_]
  TEST  AX,DX                       { DUMMY HAS ONE HIGHER CARD ? }
  JZ    @C1_10_4
  SHR   DX,1
  TEST  AX,DX                       { DUMMY HAS TWO HIGHER CARD ? }
  JNZ   @C1_10_10
  MOV   BL, byte [PSUIT_]
  SHL   BX,2
  ADD   BL,[LEADP_]
  SHL   BX,1
  MOV   AX, word [EBX+RNKO_]
  TEST  AX,DX                       { 1ST HAND HAS TWO HIGHER CARD ? }
  JNZ   @C1_10_10

  MOV   BL,[LEADP_]
  SHL   BX,2
  MOV   BL, byte [EBX+SIDE_+1]
  CMP   BL,[DUMMY_]                 { SECOND HAND IS DUMMY ? }
  JNE   @C1_10_10
  DEC   CL                          { TARGET IS TWO HIGHER RANK CARD }

@C1_10_4:
  MOV   BL, byte [PSUIT_]
  SHL   BX,1
  MOV   DX, word [EBX+REMC_]
  XOR   CH,CH
  XOR   BX,BX                       { BX: CARD NO. }

@C1_10_5:
  SHR   DX,1
  JNC   @C1_10_6
  CMP   CL,CH
  JLE   @C1_10_8
  INC   CH

@C1_10_6:
  INC   BX
  JMP   @C1_10_5

@C1_10_8:                           { / 3RD HAND HAS TARGET CARD / }
  XOR   AX,AX
  MOV   AL, byte [PSUIT_]
  MOV   DL,13
  MUL   DL
  ADD   BL,AL
  TEST  byte [EBX+PCSTAT_],4
  JNZ   @C1_10_10
  AND   byte [EBX+PCSTAT_],$FC
  MOV   AL,[LEADP_]
  XOR   AL,1
  ADD   byte [EBX+PCSTAT_],AL
  OR    byte [EBX+PCSTAT_],4

{***** 3RD HAND DEFENDER WON BY K *****}

@C1_10_10:
  CMP   [NTURN_],3                  { NTURN=3? }
  JNE   @C1_10_11

  MOV   AX, word [PSUIT_]           { ALL CARDS ARE SAME SUIT? }
  CMP   AL,AH
  JNE   @C1_10_11
  CMP   AX, word [PSUIT_+2]
  JNE   @C1_10_11

  XOR   BX,BX
  MOV   BL,[LEADP_]
  SHL   BX,2
  MOV   BL, byte [EBX+SIDE_+2]
  MOV   CL, byte [EBX+PRNK_]        { CL: PLAY RANK OF 3RD HAND }
  CMP   CL,1                        { 3RD HAND PLAY RANK 1 ? }
  JNE   @C1_10_11

  CMP   CL, byte [PRNK_]            { 3RD HAND WON ? }
  JG    @C1_10_11
  CMP   CL, byte [PRNK_+1]
  JG    @C1_10_11
  CMP   CL, byte [PRNK_+2]
  JG    @C1_10_11
  CMP   CL, byte [PRNK_+3]
  JG    @C1_10_11

  MOV   BL,[LEADP_]
  SHL   BX,2
  MOV   BL, byte [EBX+SIDE_+1]
  CMP   BL,[DUMMY_]                 { 2ND HAND IS DUMMY ? }
  JNE   @C1_10_11
  MOV   CH, byte [EBX+PRNK_]
  DEC   CH
  CMP   CL,CH                       { 2ND HAND PLAY ONE RANK LOWER CARD ? }
  JE    @C1_10_11

                                    { /CONVERT RANK 0 TO CARD NO./ }
  MOV   BL, byte [PSUIT_]
  SHL   BX,1
  MOV   DX, word [EBX+REMC_]
  DEC   CL                          { CL: TARGET RANK (ONE RANK HIGHER CARD) }
  XOR   CH,CH
  XOR   BX,BX                       { BX: CARD NO. }

@C1_10_10D:
  SHR   DX,1
  JNC   @C1_10_10E
  CMP   CL,CH
  JLE   @C1_10_10F
  INC   CH

@C1_10_10E:
  INC   BX
  JMP   @C1_10_10D

@C1_10_10F:                         { / DECLARER(4TH HAND) DOES NOT HAVE BOTH RANK 0 AND 2 / }
  MOV   CH,BL
  MOV   BL,[PSX_]
  MOV   byte [EBX+DECLNOAQ_],CH     { DECLNOAQ(PSX)=CARD NO. OF RANK 0 }

{***** 3RD HAND DEFENDER WON BY Q OR J *****}

@C1_10_11:
  CMP   [NTURN_],3                  { NTURN=3? }
  JNE   @C1_10_12

  MOV   AX, word [PSUIT_]           { ALL CARDS ARE SAME SUIT? }
  CMP   AL,AH
  JNE   @C1_10_12
  CMP   AX, word [PSUIT_+2]
  JNE   @C1_10_12

  XOR   BX,BX
  MOV   BL,[LEADP_]
  SHL   BX,2
  MOV   BL, byte [EBX+SIDE_+2]
  MOV   CL, byte [EBX+PRNK_]        { CL: PLAY RANK OF 3RD HAND }
  CMP   CL,2                        { 3RD HAND PLAY RANK 1 OR 2 ? }
  JE    @C1_10_11B
  CMP   CL,3
  JE    @C1_10_11B
  JMP   @C1_10_12

@C1_10_11B:
  CMP   CL, byte [PRNK_]            { 3RD HAND WON ? }
  JG    @C1_10_12
  CMP   CL, byte [PRNK_+1]
  JG    @C1_10_12
  CMP   CL, byte [PRNK_+2]
  JG    @C1_10_12
  CMP   CL, byte [PRNK_+3]
  JG    @C1_10_12

  MOV   BL,[LEADP_]
  SHL   BX,2
  MOV   BL, byte [EBX+SIDE_+1]
  CMP   BL,[DUMMY_]                 { 2ND HAND IS DUMMY ? }
  JNE   @C1_10_12

                                    { /CONVERT RANK TO CARD NO./ }
  MOV   BL, byte [PSUIT_]
  SHL   BX,1
  MOV   DX, word [EBX+REMC_]
  DEC   CL                          { CL: TARGET RANK (ONE RANK HIGHER CARD) }
  XOR   CH,CH
  XOR   BX,BX                       { BX: CARD NO. }

@C1_10_11D:
  SHR   DX,1
  JNC   @C1_10_11E
  CMP   CL,CH
  JLE   @C1_10_11F
  INC   CH

@C1_10_11E:
  INC   BX
  JMP   @C1_10_11D

@C1_10_11F:                         { / DECLARER(4TH HAND) DOES NOT HAVE TARGET CARD / }
  XOR   AX,AX
  MOV   AL, byte [PSUIT_]
  MOV   DL,13
  MUL   DL
  ADD   BL,AL
  TEST  byte [EBX+PCSTAT_],4
  JNZ   @C1_10_12
  MOV   CL,[DECLS_]
  MOV   AL,8
  SHL   AL,CL
  OR    byte [EBX+PCSTAT_],AL

{***** DUMMY'S SINGLETON KING WON *****}

@C1_10_12:
  CMP   [TSUIT_],4                  { NOTRUMP? }
  JE    @C1_11
  CMP   [NTURN_],3                  { NTURN=3? }
  JNE   @C1_11

  XOR   BX,BX
  MOV   BL,[DUMMY_]
  CMP   byte [EBX+PRNK_],1          { DUMMY PLAY RANK 1 ? }
  JNE   @C1_11
  MOV   AL, byte [EBX+PSUIT_]       { AL: SUIT NO. }
                                    { RANK 1 WON ? }
  MOV   BL,[LEADP_]
  CMP   AL, byte [EBX+PSUIT_]
  JNE   @C1_11
  MOV   AH,[TSUIT_]
  MOV   BL,3

@C1_10_12B:
  CMP   AH, byte [EBX+PSUIT_]        { RUFFED OR TRUMP SUIT PLAY ? }
  JE    @C1_11
  CMP   AL, byte [EBX+PSUIT_]
  JNE   @C1_10_12C
  CMP   byte [EBX+PRNK_],0           { RANK 0 WAS PLAYED ? }
  JE    @C1_11

@C1_10_12C:
  DEC   BX
  JNS   @C1_10_12B

  XOR   BX,BX                        { DUMMY'S CARD IS SINGLETON ? }
  MOV   BL,AL
  SHL   BX,2
  ADD   BL,[DUMMY_]
  SHL   BX,1
  CMP   word [EBX+RNKP_],2
  JNE   @C1_11

  MOV   BL,[TSUIT_]                  { DUMMY HAS TRUMP ? }
  SHL   BX,2
  ADD   BL,[DUMMY_]
  CMP   byte [EBX+NSUITP_],0
  JE    @C1_11

  MOV   BL,AL                        {/ CONVERT RANK 0 TO CARD NO. /}
  SHL   BX,1
  MOV   DX, word [EBX+REMC_]
  XOR   BX,BX                       { BX: CARD NO. }

@C1_10_12E:
  SHR   DX,1
  JC    @C1_10_12F
  INC   BX
  CMP   BX,13
  JL    @C1_10_12E
  XOR   BX,BX

@C1_10_12F:
  XOR   AH,AH                        { AX: SUIT NO. }
  MOV   DL,13
  MUL   DL
  ADD   BL,AL
  TEST  byte [EBX+PCSTAT_],4
  JNZ   @C1_11
  MOV   AL,[DECLS_]                  { DECLARE HAS RANK 0 }
  MOV   byte [EBX+PCSTAT_],AL
  OR    byte [EBX+PCSTAT_],4

 {         ** SET PLAYEDMK, LASTPLAY ************************************ }

@C1_11:
  XOR   BX,BX
  MOV   BL,[PLYSIDE_]
  MOV   AL, byte [EBX+PSUIT_]
  SHL   AL,2
  ADD   BL,AL
  INC   byte [EBX+PLAYEDMK_]        { SET NUMBER OF PLAY. }

  CMP   [NTURN_],0
  JNE   @C1_11_2
  MOV   byte [EBX+LASTPLAY_],1
  JMP   @C1_11_5

@C1_11_2:
  PUSH  BX
  MOV   BL,[LEADP_]
  MOV   AL, byte [EBX+PSUIT_]
  MOV   BL,[PLYSIDE_]
  MOV   AH, byte [EBX+PSUIT_]
  POP   BX
  CMP   AL,AH
  JNE   @C1_11_3
  MOV   byte [EBX+LASTPLAY_],2
  JMP   @C1_11_5

@C1_11_3:
  MOV   byte [EBX+LASTPLAY_],3

 {         ** SET HAND$ ************************************************* }

@C1_11_5:
  CLD                               { SET DIRECTION FLAG TO INCREMENT MODE. }
  MOV   EDI, offset RNKW_
  MOV   ESI, offset RNKO_
  MOV   ECX,16
  REP   MOVSW
  XOR   EDI,EDI
  XOR   ESI,ESI

  MOV   CL,[NTURN_]                 { SET LOOP COUNTER. }

 {         **  LOOP  CL = NTURN, ..., 0 ** }

@C1_11_8:
  XOR   BX,BX
  MOV   BL,[LEADP_]
  SHL   BX,2
  ADD   BL,CL
  MOV   BL, byte [EBX+SIDE_]        { BL: PLAYER SIDE NO. }
  MOV   AL, byte [EBX+PSUIT_]
  MOV   AH, byte [EBX+PRNK_]
  XCHG  BL,AL
  SHL   BX,2
  ADD   BL,AL
  SHL   BX,1
  MOV   DI,BX                       { DI: POINTER TO RNKW(SIDE, SUIT) }
  MOV   BL,AH
  SHL   BX,1
  MOV   DX, word [EBX+MASK1_]
  NOT   DX
  AND   word [EDI+RNKW_],DX         { DELETE THE ALREADY PLAYED CARD. }
  DEC   CL
  JGE   @C1_11_8

 {         **  END OF LOOP  ** }

  MOV   EBX, offset REMC_
  MOV   EDX, offset RNKW_
  MOV   EAX, offset HANDS_          { EAX=POINTER TO HAND STRING ARRAY }

  CALL  asm_SETHND
  XOR   EBX,EBX

  INC   [NTURN_]                    { NTURN=NTURN+1 }
  CMP   [NTURN_],4
  JE    @C2

  XOR   BX,BX
  XOR   AX,AX
  MOV   BL,[LEADP_]
  SHL   BX,2
  ADD   BL,[NTURN_]
  MOV   AL, byte [EBX+SIDE_]
  MOV   [P_SIDE_],AX                 { PSIDE%=NEXT PLAYER'S SIDE NO. }
  JMP   @RET

 {         **** END OF EACH TRICKS **** }

@C2:
  CLD
  MOV   EAX, dword [NTO_]           { NTP(4)      <- NTO(4) }
  MOV   dword [NTP_],EAX
  MOV   EAX, dword [NSUITO_]        { NSUITP(4,4) <- NSUITO(4,4) }
  MOV   dword [NSUITP_],EAX
  MOV   EAX, dword [NSUITO_+4]
  MOV   dword [NSUITP_+4],EAX
  MOV   EAX, dword [NSUITO_+8]
  MOV   dword [NSUITP_+8],EAX
  MOV   EAX, dword [NSUITO_+12]
  MOV   dword [NSUITP_+12],EAX

  MOV   ESI, offset RNKO_           { RNKP(4,4)   <- RNKO(4,4) }
  MOV   EDI, offset RNKP_
  MOV   ECX,8
  REP   MOVSD
  XOR   EDI,EDI
  XOR   ESI,ESI

  MOV   [ISERCH_],3
  CALL  asm_TPOST
                                    { UPDATE HAND TABLE. }
  CLD
  MOV   EAX, dword [NT_A_]          { NTO(4)      <- NT_A(4) }
  MOV   dword [NTO_],EAX
  MOV   EAX, dword [NSUIT_A_]       { NSUITO(4,4) <- NSUIT_A(4,4) }
  MOV   dword [NSUITO_],EAX
  MOV   EAX, dword [NSUIT_A_+4]
  MOV   dword [NSUITO_+4],EAX
  MOV   EAX, dword [NSUIT_A_+8]
  MOV   dword [NSUITO_+8],EAX
  MOV   EAX, dword [NSUIT_A_+12]
  MOV   dword [NSUITO_+12],EAX

  MOV   ESI, offset RNK_A_          { RNKO(4,4)   <- RNK_A(4,4) }
  MOV   EDI, offset RNKO_
  MOV   ECX,8
  REP   MOVSD
  XOR   EDI,EDI
  XOR   ESI,ESI

  XOR   AX,AX
  MOV   AL,[LEAD_A_]
  MOV   [LEADP_],AL                 { UPDATE LEADP }

  MOV   [P_SIDE_],AX                { PSIDE%=LEADP }
  MOV   [W_SIDE_],AX                { WSIDE%=LEADP }

  MOV   AX, word [REMC_]            { COPY REMC(4) TO WORK AREA. }
  MOV   word [REMCW_],AX
  MOV   AX, word [REMC_+2]
  MOV   word [REMCW_+2],AX
  MOV   AX, word [REMC_+4]
  MOV   word [REMCW_+4],AX
  MOV   AX, word [REMC_+6]
  MOV   word [REMCW_+6],AX
  MOV   SI,3

 {         **  LOOP  SI = 3, 2, 1, 0  **   UPDATE REMC(4) }

@C3:
  MOV   AL, byte [ESI+PRNK_]
  XOR   BX,BX
  MOV   BL, byte [ESI+PSUIT_]
  SHL   BX,1
  MOV   DI, word [EBX+REMCW_]
  XOR   BX,BX

@C3_1:
  SHR   DI,1
  JNC   @C3_2
  DEC   AL
  JL    @C3_3

@C3_2:
  INC   BL
  JMP   @C3_1

@C3_3:
  SHL   BX,1
  MOV   AX, word [EBX+MASK1_]
  NOT   AX
  MOV   BL, byte [ESI+PSUIT_]
  SHL   BX,1
  AND   word [EBX+REMC_],AX
  DEC   SI
  JNS   @C3

 {         **  END OF LOOP  ** }

  DEC   [TRK_]                      { TRK=TRK-1 }
  MOV   [NTURN_],0                  { NTURN=0 }
  MOV   AL,[DECLS_]
  SHR   AL,1
  MOV   AH,[LEADP_]
  SHR   AH,1
  CMP   AL,AH
  JNE   @RET
  INC   [DWIN_]                     { DWIN=DWIN+1 IF DECLARE WIN. }

@RET:
  POP   ES                        { Recover EBX,ESI,EDI,EBP,ES }
  POP   EBP                       { when called from Pascal }
  POP   EDI
  POP   ESI
  POP   EBX
  POPFD
 end;

 for i:=0 to 3 do
   for j:=0 to 3 do
     hand[i,j]:=HANDS_[j,i]; {** Change subscripts order **}
 pcard :=PCARD_;
 pside :=P_SIDE_;
 wside :=W_SIDE_;
 win0  :=CWIN0_;
 lose0 :=CLOSE0_;
 clmflg:=CLMFLG_;
 illg  :=ILLG_
end;
