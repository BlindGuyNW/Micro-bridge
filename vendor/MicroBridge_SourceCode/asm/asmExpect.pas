procedure asm_EXPECT;

{***********************************************************************

  FUNCTION:  ESTIMATE THE NUMBER OF WINNERS IN THE NS AND EW SIDE.

  INPUT:  NT_E_[0..3]           --- HAND TABLE FOR EXPECT
          NSUIT_E_[0..3,0..3]
          RNK_E_[0..3,0..3] (word)
          TRK_E_
          LEAD_E_
          TSUIT_E_

          LCON_                 --- NUMBER OF CONTROLS TO BE LOST
          TRUMP1_[0..3]         --- NUMBER OF TRUMPS FOR RUFF
                                    WHEN COUNT NS SIDE WINNERS
          TRUMP2_[0..3]         --- NUMBER OF TRUMPS FOR RUFF
                                    WHEN COUNT EW SIDE WINNERS

          WSUIT1_               --- WINNER SUIT NO. FOR NO-LOSE DISCARD
          WSUIT2_                   4=NO DISCARD
          DSUIT1_               --- DISCARDED SUIT NO, 4=NO DISCARD
          DSUIT2_

          LEAD_A_               --- ORIGINAL LEAD SIDE NO.
          DECLS_                --- DECLARER SIDE NO.
          PLYSIDE_              --- PLAYER SIDE NO. (ORIGINAL)
          NTURN1ST_             --- NTURN AT SEARCH STARTING
          LSUIT1ST_             --- LEAD SUIT AT SEARCH STARTING

          NSUITO_[0..3,0..3]    --- ORIGINAL HAND TABLE AT THE START OF TRICK.
                                !!! DO NOT USE HIDE SIDE INFOMATION OF ORIGINAL HAND !!!

          MUSTHRUF_[0..3]       --- HAVE TO RUFF BY HIGH CARD
                                    NS IS SET IN EXB, EW IS SET IN EXC

  OUTPUT: WIN_E_                --- NUMBER OF WINNERS IN LEAD SIDE
          WIN0_E_               --- QUICK WINNERS
          WINT_E_               --- TRUMP WINNERS
          WINE_E_               --- BIT 0-1:NO ENTRY QUICK WINNERS
                                            LESS THAN TOTAL TRICKS
                                    BIT 2-3:FINESS QUICK WINNERS.
                                    BIT 4-5:NO ENTRY QUICK WINNERS
                                            OVER TOTAL TRICKS
                                            WE0-(BIT 0-1)
                                    BIT 6-7:ENTRY FACTOR(0,1,2)
          LOSE_E_               --- NUMBER OF LOSERS IN LEAD SIDE
          LOSE0_E_              --- QUICK LOSERS
          LOSET_E_              --- TRUMP LOSERS
          LOSEE_E_              --- LOWER: QUICK LOSERS WHICH CAN NOT
                                           BE CASHED BECAUSE LACK OF ENTRY
                                    UPPER: POTENTIAL LOSERS

 *********************************************************************** }
begin
 asm

 {         **** INITIALIZE **** }

  INC   [NEXPECT_]                  { NUMBER OF CALLS TO EXPECT }
  XOR   AX,AX
  MOV   [WIN_E_],AL                 { WIN=0 }
  MOV   [WIN0_E_],AL                { WIN0=0 }
  MOV   [WINT_E_],AL                { WINT=0 }
  MOV   [WINE_E_],AL                { WINE=0 }
  MOV   [LOSE_E_],AL                { LOSE=0 }
  MOV   [LOSE0_E_],AL               { LOSE0=0 }
  MOV   [LOSET_E_],AL               { LOSET=0 }
  MOV   [LOSEE_E_],AL               { LOSEE=0 }
  MOV   [WIN1_],AL                  { WIN1=0 }
  MOV   [WIN2_],AL                  { WIN2=0 }
  MOV   [LOSE1_],AL                 { LOSE1=0 }
  MOV   [LOSE2_],AL                 { LOSE2=0 }
  MOV   [WELF_],AL                  { WELF=0 }
  MOV   [LELF_],AL                  { LELF=0 }
  MOV   [LEST_],AL                  { LEST=0 }
  MOV   [TPWIN_],AL                 { TPWIN=0 }
  MOV   [W0B_],AL                   { W0B=0 }
  MOV   [L0B_],AL                   { L0B=0 }
  MOV   [W0REST_],AL                { W0REST=0 }
  MOV   [L0REST_],AL                { L0REST=0 }
  MOV   [L13_],0                    { L13=0 }
  MOV   [WST13_],0                  { WST13=0 }
  MOV   [WL13_],7                   { WL13=7 }

  MOV   AL,[LEAD_E_]
  MOV   AH,[LEAD_A_]
  SHR   AL,1
  SHR   AH,1
  CMP   AL,AH
  JE    @A_02_4
 {                                / SIDE HAS BEEN CHANGED / }
  MOV   AH,[DECLS_]
  SHR   AH,1
  XOR   AH,1
  JMP   @A_03
 {                                / SIDE HAS NOT BEEN CHANGED / }
@A_02_4:
  MOV   AH,[DECLS_]
  SHR   AH,1

@A_03:
  MOV   AL,[LEAD_E_]
  SHR   AL,1
  CMP   AL,AH                       { LEAD=DECLS ? }
  JE    @A_06

  CMP   [LCON_],0                   { LCON=<0 ? }
  JLE   @A_04
  MOV   [ATTKDECL_],1               { ATTKDECL=1 IF LEAD<>DECLS & LCON>0 }
  JMP   @A_09

@A_04:
  MOV   [ATTKDECL_],0               { ATTKDECL=0 IF LEAD<>DECLS & LCON=<0 }
  JMP   @A_09

@A_06:
  CMP   [LCON_],0                   { LCON=<0 ? }
  JLE   @A_08
  MOV   [ATTKDECL_],0               { ATTKDECL=0 IF LEAD=DECLS & LCON>0 }
  JMP   @A_09

@A_08:
  MOV   [ATTKDECL_],1               { ATTKDECL=1 IF LEAD=DECLS & LCON=<0 }

@A_09:

 {         ARRANGE TRUMP HOLDING }

  XOR   BX,BX
  XOR   DL,DL                       { DL: CASHTRP=max(NSUIT[I,TSUIT] -      }
  MOV   SI,3                        {             max(TRUMP1(I),TRUMP2(I))) }

@AA_0:
  MOV   BL,[TSUIT_E_]
  SHL   BX,2
  ADD   BX,SI
  MOV   AH, byte [EBX+NSUIT_E_]
  MOV   AL, byte [ESI+TRUMP1_]
  CMP   AL, byte [ESI+TRUMP2_]
  JGE   @AA_0_2
  MOV   AL, byte [ESI+TRUMP2_]

@AA_0_2:
  SUB   AH,AL
  JS    @AA_0_4
  CMP   DL,AH
  JGE   @AA_0_4
  MOV   DL,AH

@AA_0_4:
  DEC   SI
  JNS   @AA_0
  MOV   [CASHTRP_],DL

  CMP   byte [TRUMP2_+2],0
  JNE   @AA_01
  CMP   byte [TRUMP1_+2],0          { TRUMP1(E)=$7F IF TRUMP1(E)>0 & TRUMP2(E)=0}
  JE    @AA_01B
  MOV   byte [TRUMP1_+2],$7F
  JMP   @AA_01B

@AA_01:
  MOV   AL, byte [TRUMP2_+2]
  MOV   byte [TRUMP1_+2],AL         { TRUMP1(E)=TRUMP2(E) }

@AA_01B:
  CMP   byte [TRUMP2_+3],0
  JNE   @AA_01C
  CMP   byte [TRUMP1_+3],0          { TRUMP1(W)=$7F IF TRUMP1(W)>0 & TRUMP2(W)=0}
  JE    @AA_01D
  MOV   byte [TRUMP1_+3],$7F
  JMP   @AA_01D

@AA_01C:
  MOV   AL, byte [TRUMP2_+3]
  MOV   byte [TRUMP1_+3],AL         { TRUMP1(W)=TRUMP2(W) }

@AA_01D:
  CMP   byte [TRUMP1_],0
  JNE   @AA_01E
  CMP   byte [TRUMP2_],0            { TRUMP2(N)=$7F IF TRUMP2(N)>0 & TRUMP1(N)=0}
  JE    @AA_01F
  MOV   byte [TRUMP2_],$7F
  JMP   @AA_01F

@AA_01E:
  MOV   AL, byte [TRUMP1_]
  MOV   byte [TRUMP2_],AL           { TRUMP2(N)=TRUMP1(N) }

@AA_01F:
  CMP   byte [TRUMP1_+1],0
  JNE   @AA_01G
  CMP   byte [TRUMP2_+1],0          { TRUMP2(S)=$7F IF TRUMP2(S)>0 & TRUMP1(S)=0}
  JE    @AA_02
  MOV   byte [TRUMP2_+1],$7F
  JMP   @AA_02

@AA_01G:
  MOV   AL, byte [TRUMP1_+1]
  MOV   byte [TRUMP2_+1],AL         { TRUMP2(S)=TRUMP1(S) }

@AA_02:                             { /EXCEPTIONAL CASE/ }
  XOR   BX,BX                       {  CANCEL $7F FLAG   }
  MOV   BL,[TSUIT_E_]
  SHL   BX,3                        { BX: BASE POINTER TO TRUMP SUIT }
  CMP   [LEAD_E_],1
  JG    @AA_02A
  CMP   [LCON_],0
  JLE   @AA_02E
  JMP   @AA_02B

@AA_02A:
  CMP   [LCON_],0
  JG    @AA_02E

@AA_02B:                            { (LCON>0 AND LEAD=NS) OR (LCON=<0 AND LEAD=EW) }
  CMP   byte [TRUMP2_],$7F          { TRUMP2(N)<>$7F AND TRUMP2(S)<>$7F ? }
  JE    @AA_04
  CMP   byte [TRUMP2_+1],$7F
  JE    @AA_04
  CMP   byte [TRUMP1_+2],$7F
  JNE   @AA_02C
  CMP   word [EBX+RNK_E_+4],3
  JNE   @AA_02C
  CMP   word [EBX+RNK_E_+6],0
  JNE   @AA_02C
  MOV   byte [TRUMP1_+2],0          { TRUMP1(E)=0 IF TRUMP1(E)=$7F AND }
                                    {     ONLY EAST HAS 2 TOP TRUMPS ? }
@AA_02C:
  CMP   byte [TRUMP1_+3],$7F
  JNE   @AA_04
  CMP   word [EBX+RNK_E_+6],3
  JNE   @AA_04
  CMP   word [EBX+RNK_E_+4],0
  JNE   @AA_04
  MOV   byte [TRUMP1_+3],0          { TRUMP1(W)=0 IF TRUMP1(W)=$7F AND }
  JMP   @AA_04                      {     ONLY WEST HAS 2 TOP TRUMPS ? }

@AA_02E:                            { (LCON=<0 AND LEAD=NS) OR (LCON>0 AND LEAD=EW) }
  CMP   byte [TRUMP1_+2],$7F        { TRUMP1(E)<>$7F AND TRUMP1(W)<>$7F ? }
  JE    @AA_04
  CMP   byte [TRUMP1_+3],$7F
  JE    @AA_04
  CMP   byte [TRUMP2_],$7F
  JNE   @AA_02G
  CMP   word [EBX+RNK_E_],3
  JNE   @AA_02G
  CMP   word [EBX+RNK_E_+2],0
  JNE   @AA_02G
  MOV   byte [TRUMP2_],0            { TRUMP2(N)=0 IF TRUMP2(N)=$7F AND }
                                    {    ONLY NORTH HAS 2 TOP TRUMPS ? }
@AA_02G:
  CMP   byte [TRUMP2_+1],$7F
  JNE   @AA_04
  CMP   word [EBX+RNK_E_+2],3
  JNE   @AA_04
  CMP   word [EBX+RNK_E_],0
  JNE   @AA_04
  MOV   byte [TRUMP2_+1],0          { TRUMP2(S)=0 IF TRUMP2(S)=$7F AND }
  JMP   @AA_04                      {    ONLY SOUTH HAS 2 TOP TRUMPS ? }

 {         SET ATTACKING SIDE WINNERS. }

@AA_04:
  XOR   DX,DX                       { DX=0 }
  CALL  @SETWIN

 {         SET DEFENSIVE SIDE WINNERS. }

  MOV   DX,1                        { DX=1 }
  CALL  @SETWIN

{          INCREASE TRUMP WINNER IF LESS THAN POSSIBLE OPP'S TRUMP LOSER }

  MOV   AL,[TPMXATT_]
  CMP   AL,[TPMXDEF_]               { TPMXATT>TPMXDEF ? }
  JL    @AA_04E
  JE    @AA_04_1
                                    {/ (1) TPMXATT>TPMXDEF /}
  MOV   AL,[TPLATT_]
  SUB   AL,[LOSET_E_]
  JNS   @AA_04C
  XOR   AL,AL                       { AL: LOSETINC=max(TPLATT-LOSET,0) }

@AA_04C:
  ADD   [LOSET_E_],AL               { LOSET=LOSET+LOSETINC }
  ADD   [L0A_],AL                   { LOA=LOA+LOSETINC }
  ADD   [TPWIN_],AL                 { TPWIN=TPWIN+LOSETINC }
  JMP   @AA_04_1
                                    {/ (2) TPMXDEF>TPMXATT /}
@AA_04E:
  MOV   AL,[TPLDEF_]
  SUB   AL,[WINT_E_]
  JNS   @AA_04F
  XOR   AL,AL                       { AL: WINTINC=max(TPLDEF-WINT,0) }

@AA_04F:
  ADD   [WINT_E_],AL                { WINT=WINT+WINTINC }
  ADD   [W0A_],AL                   { W0A=W0A+WINTINC }
  ADD   [TPWIN_],AL                 { TPWIN=TPWIN+WINTINC }


 {         INCREASE TRUMP WINNER WHEN OPP RUFF BY TRUMP WINNER }

@AA_04_1:                           { CHECK ONLY MASTER TRUMP ? }
  XOR   BX,BX
  MOV   BL,[TSUIT_E_]
  SHL   BX,3
  MOV   AX, word [EBX+RNK_E_]
  OR    AX, word [EBX+RNK_E_+2]
  CMP   AX,1
  JE    @AA_05
  MOV   AX, word [EBX+RNK_E_+4]
  OR    AX, word [EBX+RNK_E_+6]
  CMP   AX,1
  JE    @AA_05

  MOV   AL,[TPMXATT_]
  CMP   AL,[TPMXDEF_]               { TPMXATT>TPMXDEF ? }
  JLE   @AA_04_4
                                    {/ (1) TPMXATT>TPMXDEF /}
  SUB   AL,[TPMXDEF_]
  JS    @AA_04_4
  CMP   AL,[TPRDEF_]
  JLE   @AA_04_2
  MOV   AL,[TPRDEF_]                { AL: WINTINC=                     }
                                    {     min(TPMXATT-TPMXDEF, TPRDEF) }

@AA_04_2:
  MOV   AH,[TRK_E_]
  SUB   AH,[W0A_]
  SUB   AH,[L0A_]
  JNS   @AA_04_2B
  XOR   AH,AH

@AA_04_2B:
  CMP   AL,AH
  JLE   @AA_04_3
  MOV   AL,AH                       { WINTINC=min(WINTINC, TRK-W0A-W0B) }

@AA_04_3:
  ADD   [WINT_E_],AL                { WINT=WINT+WINTINC }
  ADD   [W0A_],AL                   { W0A=W0A+WINTINC }

@AA_04_4:
  MOV   AL,[TPMXDEF_]
  CMP   AL,[TPMXATT_]               { TPMXDEF>TPMXATT ? }
  JLE   @AA_05
                                    {/ (2) TPMXDEF>TPMXATT /}
  SUB   AL,[TPMXATT_]
  JS    @AA_05
  CMP   AL,[TPRATT_]
  JLE   @AA_04_6
  MOV   AL,[TPRATT_]                { AL: LOSETINC                     }
                                    {     min(TPMXDEF-TPMXATT, TPRATT) }

@AA_04_6:
  MOV   AH,[TRK_E_]
  SUB   AH,[W0A_]
  SUB   AH,[L0A_]
  JNS   @AA_04_6B
  XOR   AH,AH

@AA_04_6B:
  CMP   AL,AH
  JLE   @AA_04_7
  MOV   AL,AH                       { WINTINC=min(WINTINC, TRK-W0A-W0B) }

@AA_04_7:
  ADD   [LOSET_E_],AL               { LOSET=LOSET+LOSETINC }
  ADD   [L0A_],AL                   { LOA=LOA+LOSETINC }

                                    {/ (3) /}
@AA_05:
  MOV   AL,[TPMXATT_]
  CMP   AL,[TPMXDEF_]               { TPMXATT=TPMXDEF ? }
  JE    @AA_05_1
  JL    @AA_06
  CMP   [TPRDEF_],0                 { TPMXATT>TPMXDEF AND TPRDEF=0 ? }
  JNE   @AA_06

@AA_05_1:
  MOV   AL,[TPMXATT2_]
  CMP   AL,[WINT_E_]                { TPMXATT2>WINT ? }
  JLE   @AA_06

  CMP   [W11_E_],0                  { W11>0 ? }
  JE    @AA_05_3
  CMP   [LL11_E_],0                 { LL11=0 ? }
  JNE   @AA_05_3
  MOV   DL,[ATTKSIDE_]              { DL = ATTACKING SIDE (0=NS, 1=EW) }
  XOR   BX,BX
  MOV   BL,[LST11_E_]
  SHL   BX,2
  SHL   DL,1
  ADD   BL,DL
  SHL   BX,1
  MOV   AX, word [EBX+RNK_E_]
  OR    AX, word [EBX+RNK_E_+2]
  TEST  AX,1                        { ATTACKING SIDE HAS TOP CARD IN SUIT LST11 ?}
  JZ    @AA_05_3
  JMP   @AA_05_5

@AA_05_3:
  CMP   [W12_E_],0                  { W12>0 ? }
  JE    @AA_06
  CMP   [LL12_E_],0                 { LL12=0 ? }
  JNE   @AA_06
  MOV   DL,[ATTKSIDE_]              { DL = ATTACKING SIDE (0=NS, 1=EW) }
  XOR   BX,BX
  MOV   BL,[LST12_E_]
  SHL   BX,2
  SHL   DL,1
  ADD   BL,DL
  SHL   BX,1
  MOV   AX, word [EBX+RNK_E_]
  OR    AX, word [EBX+RNK_E_+2]
  TEST  AX,1                        { ATTACKING SIDE HAS TOP CARD IN SUIT LST12 ?}
  JZ    @AA_06

@AA_05_5:
  CMP   [LOSET0_],1                 { LOSET0=1 ? }
  JNE   @AA_06
  XOR   BX,BX
  MOV   BL,[TSUIT_E_]
  SHL   BX,2
  MOV   DL,[ATTKSIDE_]
  XOR   DL,1
  SHL   DL,1
  ADD   BL,DL
  MOV   AX, word [EBX+NSUIT_E_]     { AL,AH: TRUMP LENGTH OF DEFENSIVE SIDE }
  CMP   AL,AH
  JE    @AA_06
  JG    @AA_05_6
  XCHG  AL,AH

@AA_05_6:
  CMP   AL,1                        { DEFENSIVE SIDE TRUMP IS 1-0 ? }
  JE    @AA_05_8
  CMP   AL,2                        { DEFENSIVE SIDE TRUMP IS 2-0 OR 2-1 ? }
  JNE   @AA_06
  CMP   [WR0_],0                    { AND NO TOP WINNER ? }
  JNE   @AA_06

@AA_05_8:
  MOV   AL,1
  MOV   AH,[TRK_E_]
  SUB   AH,[W0A_]
  SUB   AH,[L0A_]
  JNS   @AA_05_9
  XOR   AH,AH

@AA_05_9:
  CMP   AL,AH
  JLE   @AA_05_10
  MOV   AL,AH                       { WINTINC=min(1, TRK-W0A-W0B) }

@AA_05_10:
  ADD   [WINT_E_],AL                { WINT=WINT+WINTINC }
  ADD   [W0A_],AL                   { W0A=W0A+WINTINC }

 {         ARRANGE TRK }

@AA_06:
  MOV   AL,[TPWIN_]
  CMP   AL,[TRK_E_]
  JLE   @AA_06_2
  MOV   AL,[TRK_E_]

@AA_06_2:
  MOV   [TPWIN_],AL                 { TPWIN=min(TRK,TPWIN) }
  MOV   AL,[WINT_E_]
  CMP   AL,[WINT0_]
  JGE   @AA_06_3
  MOV   AL,[WINT0_]

@AA_06_3:
  MOV   [WINT_E_],AL                { WINT=max(WINT,WINT0) }
  MOV   AL,[TRK_E_]
  SUB   AL,[WINT_E_]
  CMP   AL,[LOSET_E_]
  JLE   @AA_06_4
  MOV   AL,[LOSET_E_]

@AA_06_4:
  CMP   AL,[LOSET0_]
  JGE   @AA_07
  MOV   AL,[LOSET0_]

@AA_07:
  MOV   [LOSET_E_],AL               { LOSET=max(min(TRK-WINT,LOSET),LOSET0) }

@AA_08:
  MOV   AL,[TRK_E_]
  MOV   [TRKSAVE_],AL               { TRKSAVE=TRK }
  XOR   BX,BX
  XOR   AX,AX                       { AL: TRUMP MAX }
  MOV   BL,[TSUIT_E_]
  CMP   BL,4                        { NOTRUMP ? }
  JE    @AA_6
  SHL   BX,2
  MOV   AX, word [EBX+NSUIT_E_]
  MOV   DX, word [EBX+2+NSUIT_E_]
  CMP   AL,AH
  JGE   @AA_2
  MOV   AL,AH

@AA_2:
  CMP   DL,DH
  JGE   @AA_4
  MOV   DL,DH

@AA_4:
  CMP   AL,DL
  JGE   @AA_6
  MOV   AL,DL

@AA_6:
  SUB   AL,[TPWIN_]
  JNS   @AA_6_1
  XOR   AL,AL

@AA_6_1:
  SUB   [TRK_E_],AL                 { TRK=TRK-max((TRUMP MAX - TPWIN),0) }
  MOV   AL,[TRKSAVE_]
  CMP   AL,[TRK_E_]                 { TRK=TRKSAVE ? }
  JE    @AA_6_4
  MOV   AH,[WINT_E_]
  ADD   AH,[LOSET_E_]
  CMP   AH,[TRK_E_]
  JLE   @AA_6_4
  DEC   AL
  CMP   AL,AH                       { TRK=min(TRKSAVE-1,WINT+LOSET) }
  JLE   @AA_6_2
  MOV   AL,AH

@AA_6_2:
  MOV   [TRK_E_],AL

@AA_6_4:
  MOV   AL,[TRK_E_]
  CMP   AL,[W0A_]
  JGE   @AA_7
  MOV   AH,[W0A_]
  MOV   [W0REST_],AH
  SUB   [W0REST_],AL                { W0REST=W0A-TRK }
  MOV   [W0A_],AL                   { W0A=min(W0A,TRK) }

@AA_7:
  MOV   AL,[TRK_E_]
  CMP   AL,[L0A_]
  JGE   @AA_8
  MOV   AH,[L0A_]
  MOV   [L0REST_],AH
  SUB   [L0REST_],AL                { L0REST=L0A-TRK }
  MOV   [L0A_],AL                   { L0A=min(L0A,TRK) }

@AA_8:
  MOV   AL,[TRK_E_]
  CMP   AL,[WINT_E_]
  JGE   @AA_9
  MOV   [WINT_E_],AL                { WINT=min(WINT,TRK) }

@AA_9:
  MOV   AL,[TRK_E_]
  CMP   AL,[LOSET_E_]
  JGE   @AA_10
  MOV   [LOSET_E_],AL               { LOSET=min(LOSET,TRK) }

@AA_10:
  MOV   AL,[W0A_]
  ADD   AL,[L0A_]
  ADD   AL,[W0B_]
  CMP   AL,[TRK_E_]                 { W0A+L0A+W0B>TRK? }
  JLE   @AA_12
  MOV   AL,[W0B_]
  SUB   [W0A_],AL                   { W0A=W0A-W0B }
  MOV   [W0B_],0                    { W0B=0 }
  JMP   @AA_14

@AA_12:
  MOV   AL,[W0A_]
  ADD   AL,[L0A_]
  ADD   AL,[L0B_]
  CMP   AL,[TRK_E_]                 { W0A+L0A+L0B>TRK? }
  JLE   @AA_14
  MOV   AL,[L0B_]
  SUB   [L0A_],AL                   { L0A=L0A-L0B }
  MOV   [L0B_],0                    { L0B=0 }

@AA_14:
  MOV   AL,[DECLS_]
  SHR   AL,1
  MOV   AH,[PLYSIDE_]
  SHR   AH,1
  CMP   AL,AH                       { PLYSIDE IS DECLARER ? }
  JNE   @A0_0
  CMP   [NTURN1ST_],0               { NTURN1ST=0 OR 2 ? }
  JE    @AA_14_2
  CMP   [NTURN1ST_],2
  JE    @AA_14_2
  XOR   BX,BX
  MOV   BL,[LSUIT1ST_]
  SHL   BX,2
  ADD   BL,[PLYSIDE_]
  CMP   byte [EBX+NSUITO_],0        { DISCARD (OR RUFF) PLAY ? }
  JG    @A0_0

@AA_14_2:
  MOV   AL,[W0A_]
  ADD   AL,[L0A_]
  MOV   AH,[TRK_E_]                 { W0A+L0A<TRK-1 ? }
  DEC   AH
  CMP   AL,AH
  JGE   @A0_0
  CMP   [ATTKDECL_],1
  JNE   @AA_16
                                    { /ATTKDECL=1/ }
  MOV   AL,[LOSEE_E_]
  AND   AL,$F
  MOV   AH,[TRK_E_]
  DEC   AH
  SUB   AH,[W0A_]
  SUB   AH,[L0A_]
  CMP   AL,AH                       { AL: WE0INC=min(TRK-1-W0A-L0A, LOSEE(0-3)) }
  JLE   @AA_15
  MOV   AL,AH

@AA_15:
  ADD   [L0A_],AL                   { L0A=L0A+WE0INC }
  MOV   AH,[LOSEE_E_]
  AND   AH,$F
  SUB   AH,AL                       { LOSEE(0-3)=LOSEE(0-3)-WE0INC }
  MOV   AL,[LOSEE_E_]
  AND   AL,$F0
  OR    AL,AH
  MOV   [LOSEE_E_],AL
  MOV   [LE0S1_],4
  MOV   [LE0S2_],4
  JMP   @A0_0

@AA_16:                              { /ATTKDECL=0/ }
  MOV   AL,[WINE_E_]
  AND   AL,$F
  MOV   AH,[TRK_E_]
  DEC   AH
  SUB   AH,[W0A_]
  SUB   AH,[L0A_]
  CMP   AL,AH                       { AL: WE0INC=min(TRK-1-W0A-L0A, WINE(0-3)) }
  JLE   @AA_17
  MOV   AL,AH

@AA_17:
  ADD   [W0A_],AL                   { W0A=W0A+WE0INC }
  MOV   AH,[WINE_E_]
  AND   AH,$F
  SUB   AH,AL                       { WINE(0-3)=WINE(0-3)-WE0INC }
  MOV   AL,[WINE_E_]
  AND   AL,$F0
  OR    AL,AH
  MOV   [WINE_E_],AL
  MOV   [WE0S1_E_],4
  MOV   [WE0S2_E_],4

 {         ARRANGE 1 LOSE WINNER. }

@A0_0:
  MOV   AL,[LST11_E_]
  CMP   AL,4
  JE    @A0_5
  CMP   AL,[LE0S1_]                 { LST11=LE0S1 ? }
  JE    @A0_1
  CMP   AL,[LE0S2_]                 { LST11=LE0S2 ? }
  JE    @A0_1
  JMP   @A0_2

@A0_1:
  MOV   [LL11_E_],6                 { LL11=6 }

@A0_2:
  MOV   AL,[LST12_E_]
  CMP   AL,4
  JE    @A0_5
  CMP   AL,[LE0S1_]                 { LST12=LE0S1 ? }
  JE    @A0_3
  CMP   AL,[LE0S2_]                 { LST12=LE0S2 ? }
  JE    @A0_3
  JMP   @A0_5

@A0_3:
  MOV   [LL12_E_],6                 { LL12=6 }

@A0_5:
  MOV   AL,[WST11_]
  CMP   AL,4
  JE    @A0_9
  CMP   AL,[WE0S1_E_]               { WST11=WE0S1 ? }
  JE    @A0_6
  CMP   AL,[WE0S2_E_]               { WST11=WE0S2 ? }
  JE    @A0_6
  JMP   @A0_7

@A0_6:
  MOV   [WL11_],6                   { WL11=6 }

@A0_7:
  MOV   AL,[WST12_]
  CMP   AL,4
  JE    @A0_9
  CMP   AL,[WE0S1_E_]               { WST12=WE0S1 ? }
  JE    @A0_8
  CMP   AL,[WE0S2_E_]               { WST12=WE0S2 ? }
  JE    @A0_8
  JMP   @A0_9

@A0_8:
  MOV   [WL12_],6                   { WL12=6 }

@A0_9:
  MOV   AL,[W11_E_]
  CMP   AL,0
  JE    @A0_10
  CMP   [W12_E_],AL                 { W11=W12>0 ? }
  JNE   @A0_10
  MOV   AL,[LST11_E_]
  CMP   [WST11_],AL                 { LST11=WST11 ? }
  JNE   @A0_10
  CMP   [WL11_],1                   { WL11=1 ? }
  JNE   @A0_10
  MOV   AL,[LST11_E_]               { LST11 <-> LST12 }
  MOV   AH,[LST12_E_]
  MOV   [LST11_E_],AH
  MOV   [LST12_E_],AL
  MOV   AL,[LL11_E_]                { LL11 <-> LL12 }
  MOV   AH,[LL12_E_]
  MOV   [LL11_E_],AH
  MOV   [LL12_E_],AL

@A0_10:
  MOV   AL,[L11_]
  CMP   AL,0
  JE    @A0_11
  CMP   AL,[L12_]                   { L11=L12>0? }
  JNE   @A0_11
  MOV   AL,[LST11_E_]
  CMP   AL,[WST12_]                 { LST11=WST12? }
  JNE   @A0_11
  MOV   AL,[L11_]
  MOV   AH,[L12_]
  MOV   [L11_],AH                   { L11 <--> L12 }
  MOV   [L12_],AL
  MOV   AL,[WL11_]
  MOV   AH,[WL12_]
  MOV   [WL11_],AH                  { WL11 <--> WL12 }
  MOV   [WL12_],AL
  MOV   AL,[WST11_]
  MOV   AH,[WST12_]
  MOV   [WST11_],AH                 { WST11 <--> WST12 }
  MOV   [WST12_],AL

@A0_11:
  MOV   AL,[LCON_]
  CMP   AL,0                        { LCON=0 ? }
  JE    @A1
  CMP   AL,1                        { LCON=1 ? }
  JE    @A1
  CMP   AL,2                        { LCON=2 ? }
  JE    @A0_12
  INC   AL                          { LCON=-1 ? }
  JZ    @A0_12
 {                                 /LCON=3 OR -2/ }
  MOV   AL,[L11_]
  MOV   [L13_],AL                   { L13=L11 }
  MOV   AL,[WST11_]
  MOV   [WST13_],AL                 { WST13=WST11 }
  MOV   AL,[WL11_]
  MOV   [WL13_],AL                  { WL13=WL11 }
  MOV   [L11_],0                    { L11=0 }
  MOV   [L12_],0                    { L12=0 }
  MOV   [WST11_],4                  { WST11=4 }
  MOV   [WST12_],4                  { WST12=4 }
  MOV   [WL11_],7                   { WL11=7 }
  MOV   [WL12_],7                   { WL12=7 }
  JMP   @A1
 {                                 /LCON=2 OR -1/ }
@A0_12:
  MOV   AL,[L12_]
  MOV   [L13_],AL                   { L13=L12 }
  MOV   AL,[WST12_]
  MOV   [WST13_],AL                 { WST13=WST12 }
  MOV   AL,[WL12_]
  MOV   [WL13_],AL                  { WL13=WL12 }
  MOV   AL,[L11_]
  MOV   [L12_],AL                   { L12=L11 }
  MOV   AL,[WST11_]
  MOV   [WST12_],AL                 { WST12=WST11 }
  MOV   AL,[WL11_]
  MOV   [WL12_],AL                  { WL12=WL11 }
  MOV   [L11_],0                    { L11=0 }
  MOV   [WST11_],4                  { WST11=4 }
  MOV   [WL11_],7                   { WL11=7 }

@A0_13:
  CMP   [LCON_],0                   { LCON=-1 ? }
  JGE   @A1
  CMP   [LEAD_E_],1
  JG    @A0_16
                                    { /ATTACKING SIDE=NS / }
  CMP   word [TRUMP2_],0            { TRUMP2(N)=TRUMP2(S)=0 ? }
  JNE   @A1
  XOR   BX,BX
  MOV   BL,[TSUIT_E_]
  SHL   BX,2
  MOV   AX, word [EBX+NSUIT_E_]
  CMP   AL,AH
  JG    @A0_14
  JL    @A0_15
  MOV   CL,$FF                      { CL: TRUMP LONG SIDE. -1=NS }
  JMP   @A0_20

@A0_14:
  MOV   CL,0
  JMP   @A0_20

@A0_15:
  MOV   CL,1
  JMP   @A0_20

@A0_16:                             { /ATTACKING SIDE=EW / }
  CMP   word [TRUMP1_+2],0          { TRUMP1(E)=TRUMP1(W)=0 ? }
  JNE   @A1
  XOR   BX,BX
  MOV   BL,[TSUIT_E_]
  SHL   BX,2
  MOV   AX, word [EBX+NSUIT_E_+2]
  CMP   AL,AH
  JG    @A0_17
  JL    @A0_18
  MOV   CL,4                        { CL: TRUMP LONG SIDE. 4=EW }
  JMP   @A0_20

@A0_17:
  MOV   CL,2
  JMP   @A0_20

@A0_18:
  MOV   CL,3

@A0_20:                             { CL: RUFF POSSIBLE SIDE. -1=BOTH NS, 4=BOTH EW }
  MOV   CH,3                        { CH: SUIT NO. ******************************** }

@A0_21:
  XOR   BX,BX
  MOV   BL,CH
  MOV   SI,BX
  MOV   DL, byte [ESI+LS0_]         { DL: NO-LOSE WINNER OF DEFENSIVE SIDE }
  MOV   BL,CL
  CMP   CL,0
  JGE   @A0_22
  XOR   BL,BL
  JMP   @A0_23

@A0_22:
  CMP   CL,4
  JL    @A0_23
  MOV   BL,2

@A0_23:
  SHL   SI,2
  MOV   DH, byte [ESI+EBX+NSUIT_E_] { DH: LENGTH OF RUFF POSSIBLE SIDE }
  CMP   CL,0
  JGE   @A0_24
  MOV   BL,1
  JMP   @A0_25

@A0_24:
  CMP   CL,4
  JL    @A0_26
  MOV   BL,3

@A0_25:
  CMP   DH, byte [ESI+EBX+NSUIT_E_]
  JLE   @A0_26
  MOV   DH, byte [ESI+EBX+NSUIT_E_]

@A0_26:
  INC   DH
  CMP   DL,DH                       { NO-LOSE WINNER > DH + 1 ? }
  JG    @A0_28
  DEC   CH
  JNS   @A0_21
  JMP   @A1

@A0_28:                             { CONVERT NO-LOSE WINNER TO ONE-LOSE WINNER }
  SUB   DL,DH
  SUB   [L0A_],DL                   { L0A=L0A-(NO-LOSE WINNER - (DH+1)) }
  MOV   [L11_],DL                   { L11=NO-LOSE WINNER - (DH+1) }
  MOV   [WST11_],CH                 { WST11=SUIT }
  MOV   [WL11_],$FF                 { WL11=-1 }

 {         **** CALCULATE ATTACKING SIDE WINNERS AND LOSERS **** }

@A1:
  MOV   AL,[W0A_]                   { AL: W0A }
  MOV   AH,[L0A_]                   { AH: LOSE0 }
  MOV   BL,[TRK_E_]                 { BL: TRK }
  CMP   AL,BL
  JLE   @A1_0
  MOV   AL,BL
  MOV   [W0B_],0                    { W0B=0 IF WIN0<W0A }

@A1_0:
  MOV   CL,[FSWTW_]                 { AL: WIN0=min(W0A, TRK) }
  ADD   CL,AL
  SUB   CL,[W0A_]
  JNS   @A1_1
  XOR   CL,CL                       { FSWTW=max(FSWTW-W0A+WIN0, 0) }

@A1_1:
  MOV   [WIN0_E_],AL
  MOV   [FSWTW_],CL
  MOV   BH,AL
  ADD   BH,AH
  SUB   BH,BL                       { BH: WIN0+L0A-TRK }
  JGE   @A1_4
  INC   BH
  JGE   @A1_1_2
  JMP   @A1_5
 {                                 /WIN0+L0A-TRK=-1/ }
@A1_1_2:
  CMP   [W0B_],0
  JNE   @A1_3
  CMP   [L0B_],0
  JNE   @A1_2

  CMP   [LL11_E_],0                 { LL11=0 OR -1 ? }
  JLE   @A1_2
  CMP   [LL12_E_],0                 { LL12=0 OR -1 ? }
  JLE   @A1_2
  CMP   [WL11_],0                   { WL11=0 OR -1 ? }
  JLE   @A1_3
  CMP   [WL12_],0                   { WL12=0 OR -1 ? }
  JLE   @A1_3

  MOV   [LOSE0_E_],AH               { LOSE0=L0A }
  JMP   @A8

@A1_2:
  MOV   [LOSE0_E_],AH               { LOSE0=L0A }
  MOV   [WIN1_],1                   { WIN1=1 }
  JMP   @B1

@A1_3:
  MOV   [LOSE0_E_],AH               { LOSE0=L0A }
  MOV   [LOSE1_],1                  { LOSE1=1 }
  JMP   @B1
 {                                 /WIN0+L0A-TRK>=0/ }
@A1_4:
  SUB   BL,AL
  CMP   BL,[LOSET_E_]
  JGE   @A1_4_1
  MOV   BL,[LOSET_E_]

@A1_4_1:
  MOV   [LOSE0_E_],BL               { LOSE0=max(TRK-WIN0,LOSET) }
  CMP   BL,[L0A_]
  JGE   @A1_4_1A
  MOV   [L0B_],0                    { L0B=0 IF LOSE0<L0A }

@A1_4_1A:
  MOV   AL,[TRK_E_]
  SUB   AL,BL
  MOV   [WIN0_E_],AL                { WIN0=TRK-LOSE0 }

  MOV   CL,[FSWTL_]
  ADD   CL,BL
  SUB   CL,[L0A_]
  JNS   @A1_4_2
  XOR   CL,CL                       { FSWTL=max(FSWTL-L0A+LOSE0, 0) }

@A1_4_2:
  MOV   [FSWTL_],CL
  MOV   CL,[W0A_]
  SUB   CL,[WIN0_E_]
  ADD   [W0REST_],CL                { W0REST=W0REST+W0A-WIN0 }
  MOV   CL,[L0A_]
  SUB   CL,[LOSE0_E_]
  ADD   [L0REST_],CL                { L0REST=L0REST+L0A-LOSE0 }

  CMP   [W0B_],0
  JE    @A1_4_4
  MOV   AL,[W0B_]
  SUB   [WIN0_E_],AL                { WIN0 =WIN0-W0B  IF W0B<>0 }
  ADD   [LOSE0_E_],AL               { LOSE0=LOSE0+W0B IF W0B<>0 }
  MOV   [W0B_],0
  JMP   @B1

@A1_4_4:
  CMP   [L0B_],0
  JE    @B1
  MOV   AL,[L0B_]
  SUB   [LOSE0_E_],AL               { LOSE0=LOSE0-L0B IF L0B<>0 }
  ADD   [WIN0_E_],AL                { WIN0 =WIN0+L0B  IF L0B<>0 }
  MOV   [L0B_],0
  JMP   @B1

 {                             /////WIN0+L0A=<TRK-2///// }

@A1_5:
  CMP   [LL11_E_],7                 { LL11=7 ? }
  JE    @A1_6
  CMP   [LL11_E_],0                 { LL11=0 OR -1 ? }
  JG    @A1_5_1
  CMP   [L0A_],0
  JNE   @A1_6
  MOV   AH,1                        { L0SE0=1 IF L0A=0 }
  JMP   @A1_6

@A1_5_1:
  INC   [LEST_]                     { LEST=1 }
  INC   AH                          { L0SE0=L0A+1 }
  CMP   [LL11_E_],6
  JNE    @A1_5_2
  MOV   [LELF_],1                   { LELF=1  IF LL11=6 }
  MOV   DL,[LE0S1_]
  CMP   [LST11_E_],DL
  JNE   @A1_5_1B
  MOV   [LE0S1_],4
  JMP   @A1_5_2

@A1_5_1B:
  MOV   DL,[LE0S2_]
  CMP   [LST11_E_],DL
  JNE   @A1_5_2
  MOV   [LE0S2_],4

{********** CHECK NO-ENTRY WINNER ON ENTER SIDE **********}

@A1_5_2:
  XOR   DH,DH                       { DH: NUMBER OF NO-ENTRY WINNER ON ENTER SIDE }
  PUSH  AX
  PUSH  BX
  MOV   DL,[ATTKSIDE_]              { ENTER SIDE }
  XOR   BX,BX
  MOV   BL,[LST11_E_]
  SHL   BX,2
  SHL   DL,1
  XOR   DL,2
  ADD   BL,DL
  SHL   BX,1
  TEST  word [EBX+RNK_E_],1         { A ? }
  JNZ   @A1_5_2E
  TEST  word [EBX+RNK_E_+2],1
  JNZ   @A1_5_2F
  SHR   BX,1
  MOV   AX, word [EBX+NSUIT_E_]
  SHL   BX,1
  CMP   AL,2                        { Kx ?}
  JL    @A1_5_2A
  TEST  word [EBX+RNK_E_],2
  JNZ   @A1_5_2E

@A1_5_2A:
  CMP   AH,2
  JL    @A1_5_2B
  TEST  word [EBX+RNK_E_+2],2
  JNZ   @A1_5_2F

@A1_5_2B:
  CMP   AL,3                        { Qxx ?}
  JL    @A1_5_2C
  TEST  word [EBX+RNK_E_],4
  JNZ   @A1_5_2E

@A1_5_2C:
  CMP   AH,3
  JL    @A1_5_2Z
  TEST  word [EBX+RNK_E_+2],4
  JNZ   @A1_5_2F
  JMP   @A1_5_2Z

@A1_5_2E:
  MOV   DL,[ATTKSIDE_]
  XOR   DL,1
  SHL   DL,1                       { DL: ENTER SIDE }
  JMP   @A1_5_2G

@A1_5_2F:
  MOV   DL,[ATTKSIDE_]
  XOR   DL,1
  SHL   DL,1
  INC   DL

@A1_5_2G:
  CMP   [LE0S1_],4                  { CHECK LE0S1 SUIT }
  JE    @A1_5_2L
  MOV   BL,[LE0S1_]
  SHL   BX,2
  ADD   BL,DL
  CMP   byte [EBX+NSUIT_E_],0
  JE    @A1_5_2L
  ADD   DH,[LE0X1_]
  MOV   [LE0S1_],4

@A1_5_2L:
  CMP   [LE0S2_],4                  { CHECK LE0S2 SUIT }
  JE    @A1_5_2Z
  MOV   BL,[LE0S2_]
  SHL   BX,2
  ADD   BL,DL
  CMP   byte [EBX+NSUIT_E_],0
  JE    @A1_5_2Z
  ADD   DH,[LE0X2_]
  MOV   [LE0S2_],4

@A1_5_2Z:
  POP   BX
  POP   AX
  CMP   DH,0                        { NO-ENTRY WINNER >0 ? }
  JE    @A1_6

  MOV   BH,[TRK_E_]
  SUB   BH,AL
  SUB   BH,AH
  CMP   [ATTKDECL_],1
  JE    @A1_5_3
  DEC   BH

@A1_5_3:
  CMP   BH,0
  JLE   @A1_6
  CMP   DH,BH
  JLE   @A1_5_4
  MOV   DH,BH                       { DH=min(DH,TRK-WIN0-LOSE0-ALPHA) }
                                    { ALPHA=0 IF ATTKDECL=1 }
@A1_5_4:                            { ALPHA=1 IF ATTKDECL=0 }
  ADD   [LELF_],DH                  { LELF=LELF+DH }
  ADD   AH,DH                       { LOSE0=LOSE0+DH }

{********** END OF CHECK NO-ENTRY WINNER **********}

@A1_6:
  MOV   [LOSE0_E_],AH               { AH: LOSE0 }
  MOV   BH,AL
  ADD   BH,AH
  ADD   BH,[W11_E_]
  SUB   BH,BL                       { BH: WIN0+LOSE0+W11-TRK }
  JGE   @A1_7
  INC   BH
  JZ    @A2
  JMP   @A3
 {                                 /WIN0+LOSE0+W11>=TRK/ }
@A1_7:
  SUB   BL,AL
  SUB   BL,AH
  MOV   [WIN1_],BL                  { WIN1=TRK-WIN0-LOSE0 }
  JMP   @B1
 {                                 /WIN0+LOSE0+W11=TRK-1/ }
@A2:
  MOV   BH,[W11_E_]
  MOV   [WIN1_],BH                  { WIN1=W11 }
  CMP   [WL11_],1                   { WL11 ? }
  JL    @A2_9
  JE    @A2_7
 {                                 /WL11>=2/ }
@A2_1:
  CMP   [WL12_],1                   { WL12 ? }
  JL    @A2_6
  JE    @A2_5
 {                                 /WL12>=2/ }
@A2_2:
  CMP   [LL12_E_],0                 { LL12=<0 ? }
  JLE   @A2_3
  JMP   @A8

@A2_3:
  MOV   [WIN2_],1                   { WIN2=1 }
  JMP   @B1
 {                                 /WL12=1/ }
@A2_5:
  MOV   AL,[LST11_E_]
  CMP   AL,[WST12_]                 { LST11=WST12 ? }
  JE    @A2_10
  JMP   @A2_2
 {                                 /WL12=-1, 0/ }
@A2_6:
  MOV   AL,[LST11_E_]
  CMP   AL,[WST12_]                 { LST11=WST12 ? }
  JE    @A2_2
  JMP   @A2_10

 {                                 /WL11=1/ }
@A2_7:
  MOV   AL,[LST11_E_]
  CMP   AL,[WST11_]                 { LST11=WST11 ? }
  JE    @A2_10
  JMP   @A2_1

 {                                 /WL11=-1, 0/ }
@A2_9:
  MOV   AL,[LST11_E_]
  CMP   AL,[WST11_]                 { LST11=WST11 ? }
  JE    @A2_1

@A2_10:
  MOV   [LOSE1_],1                  { LOSE1=1 }
  JMP   @B1

 {                             /////WIN0+LOSE0+W11=<TRK-2///// }

 {                                  AL: WIN0   AH: LOSE0   BL: TRK }

@A3:
  MOV   BH,[WL11_]
  CMP   BH,0                        { WL11=-1, 0 ? }
  JLE   @A3_3
  CMP   BH,7                        { WL11=7 ? }
  JE    @A3_4
  CMP   BH,2                        { WL11=2 OR 6 ? }
  JGE   @A3_2
 {                                 /WL11=1/ }
  MOV   BH,[LST11_E_]
  CMP   BH,[WST11_]                 { LST11=WST11 ? }
  JE    @A3_4

@A3_2:
  MOV   CL,[W11_E_]                 { CL: WIN1=W11 }
  CMP   [ATTKDECL_],0
  JE    @A3_2_1
  MOV   BH,[WST11_]
  CMP   BH,[LST12_E_]
  JNE   @A3_2_2

@A3_2_1:
  INC   CL                          { WIN1=WIN1+1 IF ATTKDECL=0 OR WST11=LST12 }

@A3_2_2:
  CMP   [WL11_],6
  JNE   @A3_2_3
  MOV   [WELF_],1                   { WELF=1  IF WL11=6 }
  MOV   DL,[WE0S1_E_]
  CMP   [WST11_],DL
  JNE   @A3_2_2B
  MOV   [WE0S1_E_],4
  JMP   @A3_2_3

@A3_2_2B:
  MOV   DL,[WE0S2_E_]
  CMP   [WST11_],DL
  JNE   @A3_2_3
  MOV   [WE0S2_E_],4

{********** CHECK NO-ENTRY WINNER ON ENTER SIDE **********}

@A3_2_3:
  XOR   DH,DH                       { DH: NUMBER OF NO-ENTRY WINNER ON ENTER SIDE }
  PUSH  AX
  PUSH  BX
  MOV   DL,[ATTKSIDE_]              { ENTER SIDE }
  XOR   BX,BX
  MOV   BL,[WST11_]
  SHL   BX,2
  SHL   DL,1
  ADD   BL,DL
  SHL   BX,1
  TEST  word [EBX+RNK_E_],1         { A ? }
  JNZ   @A3_2_3E
  TEST  word [EBX+RNK_E_+2],1
  JNZ   @A3_2_3F
  SHR   BX,1
  MOV   AX, word [EBX+NSUIT_E_]
  SHL   BX,1
  CMP   AL,2                        { Kx ?}
  JL    @A3_2_3A
  TEST  word [EBX+RNK_E_],2
  JNZ   @A3_2_3E

@A3_2_3A:
  CMP   AH,2
  JL    @A3_2_3B
  TEST  word [EBX+RNK_E_+2],2
  JNZ   @A3_2_3F

@A3_2_3B:
  CMP   AL,3                        { Qxx ?}
  JL    @A3_2_3C
  TEST  word [EBX+RNK_E_],4
  JNZ   @A3_2_3E

@A3_2_3C:
  CMP   AH,3
  JL    @A3_2_3Z
  TEST  word [EBX+RNK_E_+2],4
  JNZ   @A3_2_3F
  JMP   @A3_2_3Z

@A3_2_3E:
  MOV   DL,[ATTKSIDE_]
  SHL   DL,1                       { DL: ENTER SIDE }
  JMP   @A3_2_3G

@A3_2_3F:
  MOV   DL,[ATTKSIDE_]
  SHL   DL,1
  INC   DL

@A3_2_3G:
  CMP   [WE0S1_E_],4               { CHECK WE0S1 SUIT }
  JE    @A3_2_3L
  MOV   BL,[WE0S1_E_]
  SHL   BX,2
  ADD   BL,DL
  CMP   byte [EBX+NSUIT_E_],0
  JE    @A3_2_3L
  ADD   DH,[WE0X1_E_]
  MOV   [WE0S1_E_],4

@A3_2_3L:
  CMP   [WE0S2_E_],4                { CHECK WE0S2 SUIT }
  JE    @A3_2_3Z
  MOV   BL,[WE0S2_E_]
  SHL   BX,2
  ADD   BL,DL
  CMP   byte [EBX+NSUIT_E_],0
  JE    @A3_2_3Z
  ADD   DH,[WE0X2_E_]
  MOV   [WE0S2_E_],4

@A3_2_3Z:
  POP   BX
  POP   AX
  CMP   DH,0                        { NO-ENTRY WINNER >0 ? }
  JE    @A3_2_5

  MOV   BH,[TRK_E_]
  SUB   BH,AL
  SUB   BH,AH
  SUB   BH,CL
  CMP   [ATTKDECL_],0
  JE    @A3_2_4
  DEC   BH

@A3_2_4:
  CMP   BH,0
  JLE   @A3_2_5
  CMP   DH,BH
  JLE   @A3_2_4B
  MOV   DH,BH                       { DH=min(DH,TRK-WIN0-LOSE0-WIN1-ALPHA) }
                                    { ALPHA=0 IF ATTKDECL=0 }
@A3_2_4B:                           { ALPHA=1 IF ATTKDECL=1 }
  ADD   [WELF_],DH                  { WELF=WELF+DH }
  ADD   CL,DH                       { WIN1=WIN1+DH }

{********** END OF CHECK NO-ENTRY WINNER **********}

@A3_2_5:
  MOV   [WIN1_],CL
  JMP   @A3_5
 {                                 /WL11=-1, 0/ }
@A3_3:
  MOV   BH,[LST11_E_]
  CMP   BH,[WST11_]                 { LST11=WST11 ? }
  JNE   @A3_3_2

  MOV   BH,[L12_]
  MOV   [L11_],BH                   { L11=L12 }
  MOV   BH,[WL12_]
  MOV   [WL11_],BH                  { WL11=WL12 }
  MOV   BH,[WST12_]
  MOV   [WST11_],BH                 { WST11=WST12 }
  MOV   [L12_],0                    { L12=0 }
  MOV   [WL12_],7                   { WL12=7 }
  JMP   @A3

@A3_3_2:
  CMP   [W0A_],0
  JNE   @A3_4
  INC   AL                          { WIN0=WIN0+1 IF W0A=0 }
  INC   [WIN0_E_]

 {                                 /WL11=7/ }
@A3_4:
  MOV   CL,[W11_E_]
  MOV   [WIN1_],CL                  { CL: WIN1=W11 }

@A3_5:
  MOV   BH,AL
  ADD   BH,AH
  ADD   BH,CL
  ADD   BH,[L11_]
  SUB   BH,BL                       { BH: WIN0+LOSE0+WIN1+L11-TRK }
  JGE   @A3_6
  INC   BH
  JZ    @A4
  JMP   @A5
 {                                 /WIN0+LOSE0+WIN1+L11>=TRK/ }
@A3_6:
  SUB   BL,AL
  SUB   BL,AH
  SUB   BL,CL
  MOV   [LOSE1_],BL                 { LOSE1=TRK-WIN0-LOSE0-WIN1 }
  JMP   @B1
 {                                 /WIN0+LOSE0+WIN1+L11=TRK-1/ }
@A4:
  MOV   CH,[L11_]
  MOV   [LOSE1_],CH                 { LOSE1=L11 }
  CMP   [LL12_E_],1                 { LL12 ? }
  JE    @A4_6
  JL    @A4_7
 {                                 /LL12>=2/ }
@A4_1:
  CMP   [WL12_],1                   { WL12 ? }
  JE    @A4_3
  JL    @A4_4
 {                                 /WL12>=2/ }
@A4_2:
  JMP   @A8
 {                                 /WL12=1/ }
@A4_3:
  MOV   BH,[LST11_E_]
  CMP   BH,[WST12_]
  JNE   @A4_2
  MOV   [LOSE2_],1                  { LOSE2=1 }
  JMP   @B1
 {                                 /WL12=-1, 0/ }
@A4_4:
  MOV   BH,[LST11_E_]
  CMP   BH,[WST12_]
  JE    @A4_2
  MOV   [LOSE2_],1                  { LOSE2=1 }
  JMP   @B1
 {                                 /LL12=1/ }
@A4_6:
  MOV   BH,[WST11_]
  CMP   BH,[LST12_E_]
  JNE   @A4_1
  MOV   [WIN2_],1                   { WIN2=1 }
  JMP   @B1
 {                                 /LL12=-1, 0/ }
@A4_7:
  MOV   BH,[WST11_]
  CMP   BH,[LST12_E_]
  JE    @A4_1
  MOV   [WIN2_],1                   { WIN2=1 }
  JMP   @B1
 {                             /////WIN0+LOSE0+WIN1+L11=<TRK-2///// }

 {                                  AL: WIN0   AH: LOSE0   BL: TRK }
 {                                  CL: WIN1 }

@A5:
  MOV   BH,[LL12_E_]
  CMP   BH,0                        { LL12=-1, 0 ? }
  JLE   @A5_3
  CMP   BH,7                        { LL12=7 ? }
  JE    @A5_4
  CMP   BH,2                        { LL12=2 OR 6 ? }
  JGE   @A5_2
 {                                 /LL12=1/ }
  MOV   BH,[WST11_]
  CMP   BH,[LST12_E_]
  JE    @A5_4

@A5_2:
  MOV   CH,[L11_]                   { CH: LOSE1 }
  CMP   [ATTKDECL_],1
  JE    @A5_2_1
  MOV   BH,[LST12_E_]
  CMP   BH,[WST12_]
  JNE   @A5_2_2

@A5_2_1:
  INC   CH                          { LOSE1=LOSE1+1 IF ATTKDECL=1 OR LST12=WST12 }

@A5_2_2:
  CMP   [LL12_E_],6
  JNE   @A5_2_3
  MOV   DH,[LE0S1_]
  CMP   DH,[LST12_E_]
  JNE   @A5_2_2A
  MOV   [LE0S1_],4
  JMP   @A5_2_2B

@A5_2_2A:
  MOV   DH,[LE0S2_]
  CMP   DH,[LST12_E_]
  JNE   @A5_2_3
  MOV   [LE0S2_],4

@A5_2_2B:
  INC   [LELF_]                     { LELF=LELF+1 IF LL12=6 }

{********** CHECK NO-ENTRY WINNER ON ENTER SIDE **********}

@A5_2_3:
  XOR   DH,DH                       { DH: NUMBER OF NO-ENTRY WINNER ON ENTER SIDE }
  PUSH  AX
  PUSH  BX
  MOV   DL,[ATTKSIDE_]              { ENTER SIDE }
  XOR   BX,BX
  MOV   BL,[LST12_E_]
  SHL   BX,2
  SHL   DL,1
  XOR   DL,2
  ADD   BL,DL
  SHL   BX,1
  TEST  word [EBX+RNK_E_],1         { A ? }
  JNZ   @A5_2_3E
  TEST  word [EBX+RNK_E_+2],1
  JNZ   @A5_2_3F
  SHR   BX,1
  MOV   AX, word [EBX+NSUIT_E_]
  SHL   BX,1
  CMP   AL,2                        { Kx ?}
  JL    @A5_2_3A
  TEST  word [EBX+RNK_E_],2
  JNZ   @A5_2_3E

@A5_2_3A:
  CMP   AH,2
  JL    @A5_2_3B
  TEST  word [EBX+RNK_E_+2],2
  JNZ   @A5_2_3F

@A5_2_3B:
  CMP   AL,3                        { Qxx ?}
  JL    @A5_2_3C
  TEST  word [EBX+RNK_E_],4
  JNZ   @A5_2_3E

@A5_2_3C:
  CMP   AH,3
  JL    @A5_2_3Z
  TEST  word [EBX+RNK_E_+2],4
  JNZ   @A5_2_3F
  JMP   @A5_2_3Z

@A5_2_3E:
  MOV   DL,[ATTKSIDE_]
  XOR   DL,1
  SHL   DL,1                       { DL: ENTER SIDE }
  JMP   @A5_2_3G

@A5_2_3F:
  MOV   DL,[ATTKSIDE_]
  XOR   DL,1
  SHL   DL,1
  INC   DL

@A5_2_3G:
  CMP   [LE0S1_],4                  { CHECK LE0S1 SUIT }
  JE    @A5_2_3L
  MOV   BL,[LE0S1_]
  SHL   BX,2
  ADD   BL,DL
  CMP   byte [EBX+NSUIT_E_],0
  JE    @A5_2_3L
  ADD   DH,[LE0X1_]
  MOV   [LE0S1_],4

@A5_2_3L:
  CMP   [LE0S2_],4                  { CHECK LE0S2 SUIT }
  JE    @A5_2_3Z
  MOV   BL,[LE0S2_]
  SHL   BX,2
  ADD   BL,DL
  CMP   byte [EBX+NSUIT_E_],0
  JE    @A5_2_3Z
  ADD   DH,[LE0X2_]
  MOV   [LE0S2_],4

@A5_2_3Z:
  POP   BX
  POP   AX
  CMP   DH,0                        { NO-ENTRY WINNER >0 ? }
  JE    @A5_2_5

  MOV   BH,[TRK_E_]
  SUB   BH,AL
  SUB   BH,AH
  SUB   BH,CL
  SUB   BH,CH
  CMP   [ATTKDECL_],1
  JE    @A5_2_4
  DEC   BH

@A5_2_4:
  CMP   BH,0
  JLE   @A5_2_5
  CMP   DH,BH
  JLE   @A5_2_4B
  MOV   DH,BH                       { DH=min(DH,TRK-WIN0-LOSE0-WIN1-LOSE1-ALPHA) }
                                    { ALPHA=0 IF ATTKDECL=1 }
@A5_2_4B:                           { ALPHA=1 IF ATTKDECL=0 }
  ADD   [LELF_],DH                  { LELF=LELF+DH }
  ADD   CH,DH                       { LOSE1=LOSE1+DH }

{********** END OF CHECK NO-ENTRY WINNER **********}

@A5_2_5:
  MOV   [LOSE1_],CH
  JMP   @A5_5
 {                                 /LL12=-1, 0/ }
@A5_3:
  MOV   BH,[WST11_]
  CMP   BH,[LST12_E_]
  JNE   @A5_3_2
  MOV   [W12_E_],0                  { W12=0 }
  MOV   [LL12_E_],7                 { LL12=7 }
  JMP   @A5

@A5_3_2:
  CMP   [L0A_],0
  JNE   @A5_4
  INC   AH                          { LOSE0=LOSE0+1 IF LOA=0 }
  INC   [LOSE0_E_]

 {                                 /LL12=7/ }
@A5_4:
  MOV   CH,[L11_]
  MOV   [LOSE1_],CH                 { CH: LOSE1=L11 }

@A5_5:
  MOV   BH,AL
  ADD   BH,AH
  ADD   BH,CL
  ADD   BH,CH
  ADD   BH,[W12_E_]
  SUB   BH,BL                       { BH: WIN0+LOSE0+WIN1+LOSE1+W12-TRK }
  JGE   @A5_6
  INC   BH
  JZ    @A6
  JMP   @A7
 {                                 /WIN0+LOSE0+WIN1+LOSE1+W12>=TRK/ }
@A5_6:
  SUB   BL,AL
  SUB   BL,AH
  SUB   BL,CL
  SUB   BL,CH
  MOV   [WIN2_],BL                  { WIN2=TRK-WIN0-LOSE0-WIN1-LOSE1 }
  JMP   @B1
 {                                 /WIN0+LOSE0+WIN1+LOSE1+W12=TRK-1/ }
@A6:
  MOV   DL,[W12_E_]
  MOV   [WIN2_],DL                  { WIN2=W12 }
  CMP   [WL12_],1                   { WL12 ? }
  JE    @A6_2
  JL    @A6_4
 {                                 /WL12>=2/ }
@A6_1:
  JMP   @A8
 {                                 /WL12=1/ }
@A6_2:
  MOV   BH,[LST11_E_]
  CMP   BH,[WST12_]
  JE    @A6_3
  MOV   BH,[LST12_E_]
  CMP   BH,[WST12_]
  JNE   @A6_1

@A6_3:
  MOV   [LOSE2_],1                  { LOSE2=1 }
  JMP   @B1
 {                                 /WL12=-1, 0/ }
@A6_4:
  MOV   BH,[LST11_E_]
  CMP   BH,[WST12_]
  JE    @A6_1
  MOV   BH,[LST12_E_]
  CMP   BH,[WST12_]
  JE    @A6_1
  MOV   [LOSE2_],1                  { LOSE2=1 }
  JMP   @B1
 {                             /////WIN0+LOSE0+WIN1+LOSE1+W12=<TRK-2///// }

 {                                  AL: WIN0   AH: LOSE0   BL: TRK }
 {                                  CL: WIN1   CH: LOSE1 }

@A7:
  MOV   BH,[WL12_]
  CMP   BH,0                        { WL12=-1, 0 ? }
  JLE   @A7_3
  CMP   BH,7                        { WL12=7 ? }
  JE    @A7_5
  CMP   BH,2                        { WL12=2 OR 6 ? }
  JGE   @A7_2
 {                                 /WL12=1/ }
  MOV   BH,[LST11_E_]
  CMP   BH,[WST12_]
  JE    @A7_5
  MOV   BH,[LST12_E_]
  CMP   BH,[WST12_]
  JE    @A7_5

@A7_2:
  MOV   DL,[W12_E_]                 { DL: WIN2 }
  CMP   [ATTKDECL_],0
  JNE   @A7_2_2
  INC   DL                          { WIN2=WIN2+1 IF ATTKDECL=0 }

@A7_2_2:
  CMP   [WL12_],6
  JNE   @A7_2_3
  MOV   DH,[WE0S1_E_]
  CMP   DH,[WST12_]
  JNE   @A7_2_2A
  MOV   [WE0S1_E_],4
  JMP   @A7_2_2B

@A7_2_2A:
  MOV   DH,[WE0S2_E_]
  CMP   DH,[WST12_]
  JNE   @A7_2_3
  MOV   [WE0S2_E_],4

@A7_2_2B:
  INC   [WELF_]                     { WELF=WELF+1 IF WL12=6 }

{********** CHECK NO-ENTRY WINNER ON ENTER SIDE **********}

@A7_2_3:
  XOR   DH,DH                       { DH: NUMBER OF NO-ENTRY WINNER ON ENTER SIDE }
  PUSH  AX
  PUSH  BX
  MOV   AL,[ATTKSIDE_]              { ENTER SIDE }
  XOR   BX,BX
  MOV   BL,[WST12_]
  SHL   BX,2
  SHL   AL,1
  ADD   BL,AL
  SHL   BX,1
  TEST  word [EBX+RNK_E_],1         { A ? }
  JNZ   @A7_2_3E
  TEST  word [EBX+RNK_E_+2],1
  JNZ   @A7_2_3F
  SHR   BX,1
  MOV   AX, word [EBX+NSUIT_E_]
  SHL   BX,1
  CMP   AL,2                        { Kx ?}
  JL    @A7_2_3A
  TEST  word [EBX+RNK_E_],2
  JNZ   @A7_2_3E

@A7_2_3A:
  CMP   AH,2
  JL    @A7_2_3B
  TEST  word [EBX+RNK_E_+2],2
  JNZ   @A7_2_3F

@A7_2_3B:
  CMP   AL,3                        { Qxx ?}
  JL    @A7_2_3C
  TEST  word [EBX+RNK_E_],4
  JNZ   @A7_2_3E

@A7_2_3C:
  CMP   AH,3
  JL    @A7_2_3Z
  TEST  word [EBX+RNK_E_+2],4
  JNZ   @A7_2_3F
  JMP   @A7_2_3Z

@A7_2_3E:
  MOV   AL,[ATTKSIDE_]
  SHL   AL,1                       { AL: ENTER SIDE }
  JMP   @A7_2_3G

@A7_2_3F:
  MOV   AL,[ATTKSIDE_]
  SHL   AL,1
  INC   AL

@A7_2_3G:
  CMP   [WE0S1_E_],4               { CHECK WE0S1 SUIT }
  JE    @A7_2_3L
  MOV   BL,[WE0S1_E_]
  SHL   BX,2
  ADD   BL,AL
  CMP   byte [EBX+NSUIT_E_],0
  JE    @A7_2_3L
  ADD   DH,[WE0X1_E_]
  MOV   [WE0S1_E_],4

@A7_2_3L:
  CMP   [WE0S2_E_],4                { CHECK WE0S2 SUIT }
  JE    @A7_2_3Z
  MOV   BL,[WE0S2_E_]
  SHL   BX,2
  ADD   BL,AL
  CMP   byte [EBX+NSUIT_E_],0
  JE    @A7_2_3Z
  ADD   DH,[WE0X2_E_]
  MOV   [WE0S2_E_],4

@A7_2_3Z:
  POP   BX
  POP   AX
  CMP   DH,0                        { NO-ENTRY WINNER >0 ? }
  JE    @A7_2_5

  MOV   BH,[TRK_E_]
  SUB   BH,AL
  SUB   BH,AH
  SUB   BH,CL
  SUB   BH,CH
  SUB   BH,DL
  CMP   [ATTKDECL_],0
  JE    @A7_2_4
  DEC   BH

@A7_2_4:
  CMP   BH,0
  JLE   @A7_2_5
  CMP   DH,BH
  JLE   @A7_2_4B
  MOV   DH,BH                       { DH=min(DH,TRK-WIN0-LOSE0-WIN1-LOSE1-WIN2-ALPHA) }
                                    { ALPHA=0 IF ATTKDECL=0 }
@A7_2_4B:                           { ALPHA=1 IF ATTKDECL=1 }
  ADD   [WELF_],DH                  { WELF=WELF+DH }
  ADD   DL,DH                       { WIN2=WIN2+DH }

{********** END OF CHECK NO-ENTRY WINNER **********}

@A7_2_5:
  MOV   [WIN2_],DL
  JMP   @A7_6
 {                                 /WL12=-1, 0/ }
@A7_3:
  MOV   BH,[LST11_E_]
  CMP   BH,[WST12_]
  JE    @A7_4
  MOV   BH,[LST12_E_]
  CMP   BH,[WST12_]
  JE    @A7_4
  CMP   [W0A_],0
  JNE   @A7_5
  INC   AL                          { WIN0=WIN0+1 IF W0A=0 }
  INC   [WIN0_E_]
  JMP   @A7_5

@A7_4:
  MOV   DL,[W12_E_]
  MOV   [WIN2_],DL                  { DL: WIN2=W12 }
  JMP   @A8
 {                                 /WL12=7/ }
@A7_5:
  MOV   DL,[W12_E_]
  MOV   [WIN2_],DL                  { DL: WIN2=W12 }

@A7_6:
  SUB   BL,AL
  SUB   BL,AH
  SUB   BL,CL
  SUB   BL,CH
  SUB   BL,DL                       { BL: TRK-WIN0-LOSE0-WIN1-LOSE1-WIN2 }
  MOV   DH,[L12_]
  CMP   DH,BL
  JLE   @A7_7
  MOV   DH,BL

@A7_7:
  MOV   [LOSE2_],DH                 { LOSE2=min(L12, }
 {                                        TRK-WIN0-LOSE0-WIN1-LOSE1-WIN2) }


@A8:
  MOV   BH,[WIN0_E_]
  ADD   BH,[LOSE0_E_]
  ADD   BH,[WIN1_]
  ADD   BH,[LOSE1_]
  ADD   BH,[WIN2_]
  ADD   BH,[LOSE2_]                 { BH: WIN0+LOSE0+WIN1+LOSE1+WIN2+LOSE2 }
  CMP   BH,[TRK_E_]
  JL    @A8_0
  JMP   @B1

@A8_0:
  CMP   [W2FLG_],0
  JNE   @A8_0B
  CMP   [WE1_E_],0
  JNE   @A8_0B
  CMP   [L2FLG_],0
  JE    @A8_0B
  CMP   [ATTKDECL_],1
  JNE   @A8_0B
  INC   [LOSE2_]                    { LOSE2=LOSE2+1 IF W2FLG=0 AND WE1=>0 AND }
  INC   BH                          {                  L2FLG>0 AND ATTKDECL=1 }

@A8_0B:
  CMP   [W2FLG_],0
  JE    @A8_0D
  CMP   [L2FLG_],0
  JNE   @A8_0D
  CMP   [LE1_],0
  JNE   @A8_0D
  CMP   [ATTKDECL_],0
  JNE   @A8_0D
  INC   [WIN2_]                     { WIN2=WIN2+1 IF W2FLG>0 AND L2FLG=0 AND }
  INC   BH                          {                LE1=0 AND ATTKDECL=0 }

@A8_0D:
  INC   BH                          { BH: WIN0+LOSE0+WIN1+LOSE1+WIN2+LOSE2+1 }
  CMP   BH,[TRK_E_]
  JL    @A8_1
  JMP   @B1

 {                               // WIN0+LOSE0+WIN1+LOSE1+WIN2+LOSE2<TRK-1 // }
@A8_1:
  MOV   BH,[WL13_]
  CMP   BH,0                        { WL13=0 ? }
  JE    @A8_3
  CMP   BH,7                        { WL13=7 ? }
  JE    @A8_5
  CMP   BH,2                        { WL13=2 OR 6 ? }
  JGE   @A8_2
 {                                 /WL13=1/ }
  MOV   BH,[LST11_E_]
  CMP   BH,[WST13_]
  JE    @A8_5
  MOV   BH,[LST12_E_]
  CMP   BH,[WST13_]
  JE    @A8_5
 {                                 /WL13=2,6/ }
@A8_2:
  JMP   @B1
 {                                 /WL13=0/ }
@A8_3:
  MOV   BH,[LST11_E_]
  CMP   BH,[WST13_]
  JE    @A8_4
  MOV   BH,[LST12_E_]
  CMP   BH,[WST13_]
  JNE   @A8_5

@A8_4:
  JMP   @B1
 {                                 /WL13=7/ }
@A8_5:
  MOV   BH,[TRK_E_]
  DEC   BH
  SUB   BH,[WIN0_E_]
  SUB   BH,[LOSE0_E_]
  SUB   BH,[WIN1_]
  SUB   BH,[LOSE1_]
  SUB   BH,[WIN2_]
  SUB   BH,[LOSE2_]                 { BH: TRK-1-WIN0-LOSE0-WIN1-LOSE1-WIN2-LOSE2 }
  CMP   BH,[L13_]
  JLE   @A8_6
  MOV   BH,[L13_]

@A8_6:
  ADD   [LOSE2_],BH                 { LOSE2=LOSE2+min(L13, }
 {                                      TRK-1-WIN0-LOSE0-WIN1-LOSE1-WIN2-LOSE2) }

 {         **** CHECK LEAD SIDE AND TRUMP LOSER **** }

@B1:
  MOV   AL,[WIN0_E_]
  ADD   AL,[WIN1_]
  ADD   AL,[WIN2_]
  MOV   [WIN_E_],AL                 { WIN=WIN0+WIN1+WIN2 }
  MOV   AL,[LOSE0_E_]
  ADD   AL,[LOSE1_]
  ADD   AL,[LOSE2_]
  MOV   [LOSE_E_],AL                { LOSE=LOSE0+LOSE1+LOSE2 }
  MOV   AL,[LEST_]
  CMP   [ATTKDECL_],0
  JNE   @B1_0_5
  MOV   BH,[LST11_E_]
  CMP   BH,[WST11_]
  JE    @B1_0_5
  CMP   BH,[WST12_]
  JE    @B1_0_5
  SUB   [LOSE_E_],AL                { LOSE=LOSE-LEST IF ATTKDECL=0 AND }
 {                                                 LST11<>WST11 AND LST11<>WST12 }
@B1_0_5:
  SUB   [LOSE0_E_],AL               { LOSE0=LOSE0-LEST }

  MOV   AL,[TRK_E_]
  MOV   [EXALPHA_],0                { EXALPHA: ALPHA=1 IF (WIN=0  AND TRK>LOSE) OR }
  CMP   [WIN_E_],0
  JNE   @B1_0_6                     {          =0 OTHERWISE }
  CMP   [LOSE_E_],AL
  JGE   @B1_0_6
  MOV   [EXALPHA_],1
  JMP   @B1_0_8

@B1_0_6:
  CMP   [LOSE_E_],0
  JNE   @B1_0_8
  CMP   [WIN_E_],AL
  JGE   @B1_0_8
  MOV   [EXALPHA_],1

@B1_0_8:
  SUB   AX,[EXALPHA_]
  SUB   AL,[WIN_E_]
  SUB   AL,[LOSE_E_]
  JGE   @B1_1
  XOR   AL,AL                       { AL: RE=max(TRK-WIN-LOSE-ALPHA,0) }

@B1_1:
  MOV   BL,[WINE_E_]
  MOV   BH,BL
  AND   BL,$F
  AND   BH,$F
  SUB   BL,[WELF_]
  JGE   @B1_1_1
  XOR   BL,BL

@B1_1_1:
  CMP   [ATTKDECL_],0
  JNE   @B1_1_2
  ADD   AX,[EXALPHA_]

@B1_1_2:
  CMP   BL,AL
  JL    @B1_2
  MOV   BL,AL                       { BL: WINE(01)=min(max(WINEL-WELF,0),RE+ALPHA), }
  XOR   AL,AL                       {     ALPHA IS ONLY WHEN ATTKDECL=0 }
  CMP   [ATTKDECL_],0
  JNE   @B1_2_0
  MOV   [EXALPHA_],0                { ALPHA=0  IF ATTKDECL=0 }
  JMP   @B1_2_0

@B1_2:
  SUB   AL,BL                       { AL: max(RE-WINEL,0) }
  CMP   [ATTKDECL_],0
  JNE   @B1_2_0
  SUB   AX,[EXALPHA_]

@B1_2_0:
  ADD   BH,[W0REST_]
  SUB   BH,BL                       { BH:W0REST+WINEL-WINE(01) }
  MOV   AH,[FSWTW_]
  CMP   AH,3
  JLE   @B1_2_0B
  MOV   AH,3                        { AH: min(FSWTW,3) }

@B1_2_0B:
  CMP   BL,3
  JLE   @B1_2_0C
  MOV   BL,3                        { BL: min(WINE(01),3) }

@B1_2_0C:
  CMP   BH,3
  JLE   @B1_2_0D
  MOV   BH,3                        { BH: min(WINEL-WINE(01),3) }

@B1_2_0D:
  SHL   AH,2
  SHL   BH,4
  OR    BL,AH
  OR    BL,BH                       { WINE(01)=min(max(WINEL-WELF,0),RE,3) }
  MOV   BH,[WINE_E_]                { WINE(23)=min(FSWTW,3) }
  AND   BH,$C0                      { WINE(45)=min(W0REST+WINEL-WINE(01),3) }
  OR    BH,BL
  MOV   [WINE_E_],BH

  MOV   BL,[LOSEE_E_]
  MOV   BH,BL
  AND   BL,$F
  AND   BH,$F
  SUB   BL,[LELF_]
  JGE   @B1_2_1
  XOR   BL,BL

@B1_2_1:
  CMP   [ATTKDECL_],1
  JNE   @B1_2_2
  ADD   AX,[EXALPHA_]

@B1_2_2:
  CMP   BL,AL
  JL    @B1_2_4
  MOV   BL,AL                       { BL: LOSEE(01)=min(max(LOSEEL-LELF,0), }
  XOR   AL,AL                       {                   max(RE-WINEL,0)+ALPHA) }
  JMP   @B1_2_5                     {     ALPHA IS ONLY WHEN ATTKDECL=1 }

@B1_2_4:
  SUB   AL,BL

@B1_2_5:
  CMP   [ATTKDECL_],1
  JE    @B1_3
  ADD   AX,[EXALPHA_]               { AL: REE=max(RE+ALPHA-WINEL-LOSEEL,0) }

@B1_3:
  ADD   BH,[L0REST_]
  SUB   BH,BL                       { BH: L0REST+LOSEEL-LOSEE(01) }
  MOV   AH,[FSWTL_]
  CMP   AH,3
  JLE   @B1_3_1
  MOV   AH,3                        { AH: min(FSWTL,3) }

@B1_3_1:
  CMP   BL,3
  JLE   @B1_3_1B
  MOV   BL,3                        { BL: min(LOSEE(01),3) }

@B1_3_1B:
  CMP   BH,3
  JLE   @B1_3_1C
  MOV   BH,3                        { BH: min(L0REST+LOSEEL-LOSEE(01),3) }

@B1_3_1C:
  SHL   AH,2
  SHL   BH,4
  OR    BL,AH
  OR    BL,BH                       { LOSEE(01)=min(max(LOSEEL-LELF,0),max(RE-WINEL,0)+ALPHA,3) }
  MOV   BH,[LOSEE_E_]               { LOSEE(23)=min(FSWTL,3) }
  AND   BH,$C0                      { LOSEE(45)=min(L0REST+LOSEEL-LOSEE(01),3) }
  OR    BH,BL
  MOV   [LOSEE_E_],BH

  MOV   AH,AL
  CMP   AH,[WE1_E_]
  JLE   @B1_3_2
  MOV   AH,[WE1_E_]

@B1_3_2:
  CMP   [ATTKDECL_],0
  JNE   @B1_3_4
  MOV   BL,[WINE_E_]
  AND   BL,3
  ADD   BL,AH
  CMP   BL,3
  JLE   @B1_3_3
  MOV   BL,3

@B1_3_3:
  AND   [WINE_E_],$FC
  OR    [WINE_E_],BL                { WINE(01)=min(WINE(01)+min(WE1,REE),3) IF ATTKDECL=0 }

@B1_3_4:
  CMP   AL,[LE1_]
  JLE   @B1_3_6
  MOV   AL,[LE1_]

@B1_3_6:
  CMP   [ATTKDECL_],1
  JNE   @B1_4
  MOV   BL,[LOSEE_E_]
  AND   BL,3
  ADD   BL,AL
  CMP   BL,3
  JLE   @B1_3_7
  MOV   BL,3

@B1_3_7:
  AND   [LOSEE_E_],$FC
  OR    [LOSEE_E_],BL               { LOSEE(01)=min(LOSEE(01)+min(LE1,REE),3) IF ATTKDECL=1 }

 {         **** ADJUST 1 LOSE WINNER **** }

@B1_4:
  MOV   AL,[TRK_E_]
  CMP   [WIN_E_],AL                 { WIN=TRK ? }
  JNE   @B1_5
  CMP   [WIN0_E_],AL                { WIN0<TRK ? }
  JGE   @B1_5
  DEC   [WIN_E_]                    { WIN=WIN-1 }
  DEC   AL
  CMP   [WIN0_E_],AL                { WIN0<TRK-1 ? }
  JGE   @B1_6
  MOV   [LOSE_E_],1                 { LOSE=1 }

@B1_5:
  CMP   [LOSE_E_],AL                { LOSE=TRK ? }
  JNE   @B1_6
  CMP   [LOSE0_E_],AL               { LOSE0<TRK ? }
  JGE   @B1_6
  DEC   [LOSE_E_]                   { LOSE=LOSE-1 }
  DEC   AL
  CMP   [LOSE0_E_],AL               { LOSE0<TRK-1 ? }
  JGE   @B1_6
  MOV   [WIN_E_],1                  { WIN=1 }

@B1_6:
  MOV   AL,[TRKSAVE_]
  CMP   AL,[TRK_E_]                 { TRK=TRKSAVE ? }
  JE    @B1_6_5
  CMP   [WIN_E_],0                  { WIN=0 ? }
  JNE   @B1_6_2
  MOV   [WINT_E_],1
  INC   [WIN0_E_]
  INC   [WIN_E_]
  JMP   @B1_6_4

@B1_6_2:
  CMP   [LOSE_E_],0                 { LOSE=0 ? }
  JNE   @B1_6_4
  MOV   [LOSET_E_],1
  INC   [LOSE0_E_]
  INC   [LOSE_E_]

@B1_6_4:
  MOV   AL,[TRKSAVE_]
  MOV   [TRK_E_],AL                 { TRK=TRKSAVE }

@B1_6_5:                {         **** ADJUST TRUMP WINNER **** }
  CMP   [TSUIT_E_],4                 { TRUMP CONTRACT ? }
  JE    @B1_7
  CMP   word [TRUMP1_],0             { NS SIDE HAS NO TRUMPS FOR COUNTING NS SIDE WINNERS ? }
  JE    @B1_6_6
  CMP   word [TRUMP1_+2],0           { EW SIDE HAS NO TRUMPS TO PREVENT NS SIDE WINNERS ? }
  JNE   @B1_7
  MOV   DL,0                         { DL=0: ADJUST NS SIDE TRUMP WINNER }
  MOV   SI, word [TRUMP1_]           { SI: NS SIDE TRUMP HOLDING }
  JMP   @B1_6_7

@B1_6_6:
  CMP   word [TRUMP2_+2],0           { EW SIDE HAS NO TRUMPS FOR COUNTING EW SIDE WINNERS ? }
  JE    @B1_7
  CMP   word [TRUMP2_],0             { NS SIDE HAS NO TRUMPS TO PREVENT EW SIDE WINNERS ? }
  JNE   @B1_7
  MOV   DL,2                         { DL=2: ADJUST EW SIDE TRUMP WINNER }
  MOV   SI, word [TRUMP2_+2]         { SI: EW SIDE TRUMP HOLDING }

@B1_6_7:
  XOR   BX,BX
  XOR   AX,AX                        { AL: POSSIBLE RUFF BY N OR E }
                                     { AH: POSSIBLE RUFF BY S OR W }
  MOV   CL,3                         { ===== SUIT LOOP START ===== CL: SUIT NO. }

@B1_6_8:
  CMP   CL,[TSUIT_E_]
  JE    @B1_6_12
  MOV   BL,CL
  SHL   BX,2
  ADD   BL,DL
  CMP   byte [EBX+NSUIT_E_],2        { 2+ SMALL CARDS ? }
  JL    @B1_6_12
  CMP   byte [EBX+NSUIT_E_+1],2
  JL    @B1_6_12
  SHL   BX,1
  TEST  word [EBX+RNK_E_],3
  JNZ   @B1_6_12
  TEST  word [EBX+RNK_E_+2],3
  JNZ   @B1_6_12

  SHR   BX,1
  MOV   CH, byte [EBX+NSUIT_E_]
  CMP   CH, byte [EBX+NSUIT_E_+1]
  JGE   @B1_6_11
  ADD   AL, byte [EBX+NSUIT_E_+1]
  SUB   AL, byte [EBX+NSUIT_E_]
  JMP   @B1_6_12

@B1_6_11:
  ADD   AH, byte [EBX+NSUIT_E_]
  SUB   AH, byte [EBX+NSUIT_E_+1]

@B1_6_12:
  DEC   CL
  JNS   @B1_6_8                      { ===== SUIT LOOP END ===== }
                                     { BL: TRUMP N OR E AFTER POSSIBLE RUFF }
  XOR   BX,BX                        { BH: TRUMP S OR W AFTER POSSIBLE RUFF }
  MOV   CX,SI                        { CL: TRUMP N OR E,  CH: TRUMP S OR W}
  CMP   CL,AL
  JLE   @B1_6_14
  MOV   BL,CL
  SUB   BL,AL
  MOV   CL,AL                        { CL: TRUMP N OR E TO BE ABLE TO RUFF }

@B1_6_14:
  CMP   CH,AH
  JLE   @B1_6_16
  MOV   BH,CH
  SUB   BH,AH
  MOV   CH,AH                        { CH: TRUMP S OR W TO BE ABLE TO RUFF }

@B1_6_16:
  CMP   BL,BH
  JGE   @B1_6_18
  MOV   BL,BH                        { BL: MAXIMUM TRUMP LENGTH AFTER POSSIBLE RUFF }

@B1_6_18:
  ADD   BL,CL
  ADD   BL,CH                        { BL: NUMBER OF POSSIBLE TRUMP WINNER }
  SHR   DL,1
  CMP   [ATTKSIDE_],DL               { ATTACKING SIDE IS ADJUSTING SIDE ? }
  JNE   @B1_6_22
                                     { /ATTACKING SIDE IS TRUMP ADJUSTING SIDE/ }
  CMP   BL,[WINT_E_]
  JLE   @B1_7
  SUB   BL,[WINT_E_]                 { BL: TRUMP WINNER TO BE ADDED }
  XOR   BH,BH                        { BH: TRUMP WINNER TO BE CONVERTED }
  MOV   AL,[TRK_E_]
  SUB   AL,[WIN_E_]
  SUB   AL,[LOSE_E_]
  CMP   BL,AL
  JLE   @B1_6_19
  MOV   BH,BL
  SUB   BH,AL
  MOV   BL,AL

@B1_6_19:
  ADD   [WIN_E_],BL                  { ADD BL TO WINNER }
  ADD   [WIN0_E_],BL
  ADD   [WINT_E_],BL
  MOV   AL,[TRK_E_]
  SUB   AL,[WIN_E_]
  SUB   AL,[LOSE_E_]
  MOV   DL,[WINE_E_]
  MOV   DH,DL
  AND   DL,3
  CMP   AL,DL
  JGE   @B1_6_20
  AND   DH,$FC
  OR    DH,AL
  MOV   [WINE_E_],DH

@B1_6_20:
  CMP   BH,0
  JE    @B1_7
  MOV   AL,[WIN_E_]
  SUB   AL,[WIN0_E_]
  CMP   AL,BH
  JGE   @B1_6_21
  MOV   BH,AL

@B1_6_21:
  ADD   [WIN0_E_],BH                 { CONVERT 1-LOSE WINNER TO TRUMP WINNER }
  ADD   [WINT_E_],BH
  JMP   @B1_7

@B1_6_22:                            { /ATTACKING SIDE IS NOT TRUMP ADJUSTING SIDE/ }
  CMP   BL,[LOSET_E_]
  JLE   @B1_7
  SUB   BL,[LOSET_E_]                { BL: TRUMP WINNER TO BE ADDED }
  XOR   BH,BH                        { BH: TRUMP WINNER TO BE CONVERTED }
  MOV   AL,[TRK_E_]
  SUB   AL,[LOSE_E_]
  SUB   AL,[WIN_E_]
  CMP   BL,AL
  JLE   @B1_6_23
  MOV   BH,BL
  SUB   BH,AL
  MOV   BL,AL

@B1_6_23:
  ADD   [LOSE_E_],BL                 { ADD BL TO WINNER }
  ADD   [LOSE0_E_],BL
  ADD   [LOSET_E_],BL
  MOV   AL,[TRK_E_]
  SUB   AL,[LOSE_E_]
  SUB   AL,[WIN_E_]
  MOV   DL,[LOSEE_E_]
  MOV   DH,DL
  AND   DL,3
  CMP   AL,DL
  JGE   @B1_6_24
  AND   DH,$FC
  OR    DH,AL
  MOV   [LOSEE_E_],DH

@B1_6_24:
  CMP   BH,0
  JE    @B1_7
  MOV   AL,[LOSE_E_]
  SUB   AL,[LOSE0_E_]
  CMP   AL,BH
  JGE   @B1_6_25
  MOV   BH,AL

@B1_6_25:
  ADD   [LOSE0_E_],BH                { CONVERT 1-LOSE WINNER TO TRUMP WINNER }
  ADD   [LOSET_E_],BH

 {          ***** CONVERT ATTACKING SIDE'S WINNER TO LEAD SIDE'S WINNER ***** }
@B1_7:
  CMP   [LCON_],0                   { LCON ? }
  JL    @B1_7_1
  JG    @B1_7_6
  RET

@B1_7_1:
  RET

@B1_7_6:
  MOV   AL,[WIN_E_]
  XCHG  AL,[LOSE_E_]
  MOV   [WIN_E_],AL                 { WIN<==>LOSE }
  MOV   AL,[WIN0_E_]
  XCHG  AL,[LOSE0_E_]
  MOV   [WIN0_E_],AL                { WIN0<==>LOSE0 }
  MOV   AL,[WINT_E_]
  XCHG  AL,[LOSET_E_]
  MOV   [WINT_E_],AL                { WINT<==>LOSET }
  MOV   AL,[WINE_E_]
  XCHG  AL,[LOSEE_E_]
  MOV   [WINE_E_],AL                { WINT<==>LOSET  WINE<==>LOSEE }
  RET

 {*********< SETWIN >**************************************************** }

 { FUNCTION:       SET WINNER'S COUNT. }

 { INPUT:          DX: 0 = SET ATTACKING SIDE WINNERS. }
 {                     1 = SET DEFENSIVE SIDE WINNERS. }

 {                 INPUT PARAMETERS OF EXPECT. }

 { OUTPUT:         ATTACKING SIDE WINNERS:  W11, W12, LST11, LST12, }
 {                                          LL11, LL12, W0A, WINT, WINE }
 {                 DEFENSIVE SIDE WINNERS:  L11, L12, WST11, WST12, }
 {                                          WL11, WL12, L0A, LOSET, LOSEE }
 {                 TPWIN }

 { USED REGISTER:  AX, BX, CX, DX, DI, SI }

 {*********************************************************************** }

 {         SET HPLAY INPUT PARAMETERS  FROM NT.H TO WSIDE.H }

@SETWIN:
  MOV   [LOSER1_],0
  MOV   EAX, dword [NT_E_]
  MOV   dword [NT_H_],EAX

  MOV   EAX, dword [NSUIT_E_]
  MOV   dword [NSUIT_H_],EAX
  MOV   EAX, dword [NSUIT_E_+4]
  MOV   dword [NSUIT_H_+4],EAX
  MOV   EAX, dword [NSUIT_E_+8]
  MOV   dword [NSUIT_H_+8],EAX
  MOV   EAX, dword [NSUIT_E_+12]
  MOV   dword [NSUIT_H_+12],EAX

  CLD                                 { SET DIRECTION FLAG TO INCREMENT MODE. }
  MOV   ESI,offset RNK_E_             { RNK_H(4,4) <- RNK_E(4,4) }
  MOV   EDI,offset RNK_H_
  MOV   ECX,8
  REP   MOVSD
  XOR   ESI,ESI
  XOR   EDI,EDI

  MOV   AL,[TRK_E_]
  MOV   [TRK_H_],AL
  MOV   AL,[LEAD_E_]
  MOV   [LEAD_H_],AL
  MOV   AL,[TSUIT_E_]
  MOV   [TSUIT_H_],AL

 {         SET WSIDE.H (WINNER COUNT SIDE) }

  MOV   DH,[LEAD_E_]
  SAR   DH,1                        { DH: LEAD SIDE.  0 = NS, 1 = EW }
  CMP   [LCON_],0                   { LCON=<0 ? }
  JLE   @SETW1
  MOV   BH,DH                       { BH: ATTACKING SIDE = NON LEAD SIDE }
  XOR   BH,1
  MOV   BL,DH                       { BL: DEFENSIVE SIDE = LEAD SIDE }
  JMP   @SETW2

@SETW1:
  MOV   BH,DH                       { BH: ATTACKING SIDE = LEAD SIDE }
  MOV   BL,DH
  XOR   BL,1                        { BL: DEFENSIVE SIDE = NON LEAD SIDE }

@SETW2:
  AND   DL,DL                       { WINNER COUNT SIDE = ATTACKING SIDE ? }
  JZ    @SETW3
  MOV   [WSIDE_H_],BL               { WINNER COUNT SIDE = DEFENSIVE SIDE }
  JMP   @SETW4

@SETW3:
  MOV   [WSIDE_H_],BH               { WINNER COUNT SIDE = ATTACKING SIDE }
  MOV   [ATTKSIDE_],BH              { ATTKSIDE = ATTACKING SIDE (0=NS, 1=EW) }

 {         SET TRUMP.H, WSUIT.H, DSUIT.H }

@SETW4:
  MOV   EAX, dword [MUSTHRUF_]
  MOV   dword [MUSTHRUF_H_],EAX

  CMP   [WSIDE_H_],0                { WINNER COUNT SIDE = NS SIDE ? }
  JE    @SETW5
  MOV   AX, word [TRUMP2_]
  MOV   word [TRUMP_H_],AX
  MOV   AX, word [TRUMP2_+2]
  MOV   word [TRUMP_H_+2],AX
  MOV   AL,[WSUIT2_]
  MOV   [WSUIT_H_],AL
  MOV   AL,[DSUIT2_]
  MOV   [DSUIT_H_],AL
  JMP   @SETW6

@SETW5:
  MOV   EAX, dword [TRUMP1_]
  MOV   dword [TRUMP_H_],EAX
  MOV   AL,[WSUIT1_]
  MOV   [WSUIT_H_],AL
  MOV   AL,[DSUIT1_]
  MOV   [DSUIT_H_],AL


@SETW6:
  PUSH  DX
  CALL  asm_HPLAY
  CALL  @CHK_RUFFED_WINNER
  POP   DX

 {         SET TPWIN }

  MOV   AL,[WR0_]
  ADD   AL,[WR1_]
  ADD   AL,[WR2_]
  ADD   AL,[WR3_]
  ADD   [TPWIN_],AL                 { TPWIN=TPWIN+WR0+WR1+WR2+WR3 }

 {         COUNT TRUMP WINNERS. }

  MOV   AX, word [W1T_]
  ADD   AX, word [W1T_+2]
  ADD   AX, word [W1T_+4]           { AL: sigma(W1T(1,I)) }
  ADD   AX, word [W1T_+6]           { AH: sigma(W1T(2,I)) }

  ADD   AX, word [W0T_H_]
  ADD   AL,[WT0_]
  ADD   AL,[WT1_]
  ADD   AL,[WT2_]
  ADD   AL,[WT3_]
  ADD   AL,AH                       { AL: WINT=WT0+WT1+WT2+WT3+W0T(1)+W0T(2)+ }
 {                                           sigma(W1T(1,I))+sigma(W1T(2,I)) }

  XOR   CL,CL                       { CL: TRC }
  CMP   word [W1T_],0
  JE    @SETW6_2
  INC   CL
  CMP   byte [WS0_],0
  JE    @SETW6_2
  INC   [LOSER1_]

@SETW6_2:
  CMP   word [W1T_+2],0
  JE    @SETW6_3
  INC   CL
  CMP   byte [WS0_+1],0
  JE    @SETW6_3
  INC   [LOSER1_]

@SETW6_3:
  CMP   word [W1T_+4],0
  JE    @SETW6_4
  INC   CL
  CMP   byte [WS0_+2],0
  JE    @SETW6_4
  INC   [LOSER1_]

@SETW6_4:
  CMP   word [W1T_+6],0
  JE    @SETW6_5
  INC   CL
  CMP   byte [WS0_+3],0
  JE    @SETW6_5
  INC   [LOSER1_]

@SETW6_5:
  MOV   CH,[TRK_E_]
  SUB   CH,[W0_H_]
  SUB   CH,CL
  JNS   @SETW6_6
  XOR   CH,CH

@SETW6_6:
  CMP   AL,CH
  JLE   @SETW6_7
  MOV   AL,CH                       { AL: WINT=min(WINT, max(TRK-W0-TRC,0)) }

(************************************ deleted at 2009/8/27
@SETW6_7:
  MOV   AH,[WR0_]
  ADD   AH,[WR1_]
  ADD   AH,[WR2_]
  ADD   AH,[WR3_]
  CMP   AL,AH
  JG    @SETW6_9
  MOV   AL,AH                       { AL: WINT=max( WINT,WR0+WR1+WR2+WR3 ) }
  MOV   [LOSER1_],0                 { W0B or L0B=0  if WINT=<WR0+WR1+WR2+WR3 }
***************************************)

 {         SET OUTPUT PARAMETERS }

@SETW6_7:
  AND   DL,DL                       { WINNER COUNT SIDE = ATTACKING SIDE ? }
  JZ    @SETW7
 {                                 /WINNER COUNT SIDE IS DEFENSIVE SIDE/ }
  MOV   [LOSET_E_],AL               { SET LOSET }
  ADD   AL,[W0_H_]
  MOV   [L0A_],AL                   { SET L0A }

  MOV   AL,[WR0_]
  ADD   AL,[WR1_]
  ADD   AL,[WR2_]
  ADD   AL,[WR3_]
  MOV   [LOSET0_],AL                { LOSET0=WR0+WR1+WR2+WR3 }
  SUB   AL,[WT0_]
  SUB   AL,[WT1_]
  SUB   AL,[WT2_]
  SUB   AL,[WT3_]
  JNS   @SETW6_10A
  XOR   AL,AL

@SETW6_10A:
  MOV   [TPRDEF_],AL                { TPRDEF=WR0+WR1+WR2+WR3-WT0-WT1-WT2-WT3 }
                                    {        TRUMP WINNER LOST BY TRUMP RUFF }
  MOV   [TPMXDEF_],0
  MOV   [TPLDEF_],0                 { TPLDEF=POSSIBLE TRUMP LOSER }
  CMP   [TSUIT_E_],4
  JE    @SETW6_12
  MOV   [TPLDEF_],3
  CMP   [WR3_],0
  JG    @SETW6_10B
  MOV   [TPLDEF_],2
  CMP   [WR2_],0
  JG    @SETW6_10B
  MOV   [TPLDEF_],1
  CMP   [WR1_],0
  JG    @SETW6_10B
  MOV   [TPLDEF_],0

@SETW6_10B:
  XOR   BX,BX
  MOV   BL,[TSUIT_E_]
  SHL   BX,1
  ADD   BL,[WSIDE_H_]
  SHL   BX,1
  MOV   AL, byte [EBX+NSUIT_E_]
  MOV   AH, byte [EBX+NSUIT_E_+1]
  SUB   AX, word [W0T_H_]
  SUB   AX, word [W1T_]
  SUB   AX, word [W1T_+2]
  SUB   AX, word [W1T_+4]
  SUB   AX, word [W1T_+6]

  CMP   AL,AH
  JGE   @SETW6_11
  MOV   AL,AH

@SETW6_11:
  MOV   [TPMXDEF_],AL               { TPMXDEF=MAX TRUMP LENGTH OF DEFENSIVE SIDE }
                                    {         EXCLUDING RUFF CARD                }
@SETW6_12:
  MOV   EAX, dword [WS0_]
  MOV   dword [LS0_],EAX            { LS0(I): DEFENSIVE SIDE NO-LOSE WINNERS IN SUIT I }
  MOV   AL,[WE0_H_]
  MOV   AH,[WENT_]
  SHL   AH,6
  OR    AL,AH
  MOV   [LOSEE_E_],AL               { LOSEE=WE0 + WENT*64 }
  MOV   AL,[W11_H_]
  MOV   AH,[W12_H_]
  MOV   [L11_],AL                   { SET L11 }
  MOV   [L12_],AH                   { SET L12 }
  MOV   AL,[LST11_H_]
  MOV   AH,[LST12_H_]
  MOV   [WST11_],AL                 { SET WST11 }
  MOV   [WST12_],AH                 { SET WST12 }
  MOV   AL,[LL11_H_]
  MOV   AH,[LL12_H_]
  MOV   [WL11_],AL                  { SET WL11 }
  MOV   [WL12_],AH                  { SET WL12 }
  MOV   AL,[WE0S1_H_]
  MOV   AH,[WE0S2_H_]
  MOV   [LE0S1_],AL                 { SET LE0S1 }
  MOV   [LE0S2_],AH                 { SET LE0S2 }
  MOV   AL,[WE0X1_]
  MOV   AH,[WE0X2_]
  MOV   [LE0X1_],AL                 { SET LE0X1 }
  MOV   [LE0X2_],AH                 { SET LE0X2 }
  MOV   AL,[FSWT_]
  MOV   [FSWTL_],AL                 { SET FSWTL }
  MOV   AL,[WE1_H_]
  MOV   [LE1_],AL                   { SET LE1 }
  MOV   AL,[LOSER1_]
  MOV   [L0B_],AL                   { SET L0B }
  MOV   AL,[W2FLG_H_]
  MOV   [L2FLG_],AL                 { SET L2FLG }
  RET
 {                                 /WINNER COUNT SIDE IS ATTACKING SIDE/ }
@SETW7:
  MOV   [WINT_E_],AL                { SET WINT }
  ADD   AL,[W0_H_]
  MOV   [W0A_],AL                   { SET W0A }

  MOV   AL,[WR0_]
  ADD   AL,[WR1_]
  ADD   AL,[WR2_]
  ADD   AL,[WR3_]
  MOV   [WINT0_],AL                 { WINT0=WR0+WR1+WR2+WR3 }
  SUB   AL,[WT0_]
  SUB   AL,[WT1_]
  SUB   AL,[WT2_]
  SUB   AL,[WT3_]
  JNS   @SETW7_0A
  XOR   AL,AL

@SETW7_0A:
  MOV   [TPRATT_],AL                { TPRATT=WR0+WR1+WR2+WR3-WT0-WT1-WT2-WT3 }
                                    {        TRUMP WINNER LOST BY TRUMP RUFF }
  MOV   [TPMXATT_],0
  MOV   [TPMXATT2_],0
  MOV   [TPLATT_],0                 { TPLATT=POSSIBLE TRUMP LOSER }
  CMP   [TSUIT_E_],4
  JE    @SETW7_2
  MOV   [TPLATT_],3
  CMP   [WR3_],0
  JG    @SETW7_0B
  MOV   [TPLATT_],2
  CMP   [WR2_],0
  JG    @SETW7_0B
  MOV   [TPLATT_],1
  CMP   [WR1_],0
  JG    @SETW7_0B
  MOV   [TPLATT_],0

@SETW7_0B:
  XOR   BX,BX
  MOV   BL,[TSUIT_E_]
  SHL   BX,1
  ADD   BL,[WSIDE_H_]
  SHL   BX,1
  MOV   AL, byte [EBX+NSUIT_E_]
  MOV   AH, byte [EBX+NSUIT_E_+1]
  SUB   AX, word [W0T_H_]
  SUB   AX, word [W1T_]
  SUB   AX, word [W1T_+2]
  SUB   AX, word [W1T_+4]
  SUB   AX, word [W1T_+6]

  CMP   AL,AH
  JGE   @SETW7_1
  MOV   AL,AH

@SETW7_1:
  MOV   [TPMXATT_],AL               { TPMXATT=MAX TRUMP LENGTH OF ATTACKING SIDE }
                                    {         EXCLUDING RUFF CARD                }
  MOV   AL, byte [EBX+NSUIT_E_]
  CMP   AL, byte [EBX+NSUIT_E_+1]
  JGE   @SETW7_1B
  MOV   AL, byte [EBX+NSUIT_E_+1]

@SETW7_1B:
  MOV   [TPMXATT2_],AL              { TPMXATT2=MAX TRUMP LENGTH OF ATTACKING SIDE }

@SETW7_2:
  MOV   AL,[WE0_H_]
  MOV   AH,[WENT_]
  SHL   AH,6
  OR    AL,AH
  MOV   [WINE_E_],AL                { WINE=WE0 + WENT*64 }
  MOV   AL,[W11_H_]
  MOV   AH,[W12_H_]
  MOV   [W11_E_],AL                 { SET W11 }
  MOV   [W12_E_],AH                 { SET W12 }
  MOV   AL,[LST11_H_]
  MOV   AH,[LST12_H_]
  MOV   [LST11_E_],AL               { SET LST11 }
  MOV   [LST12_E_],AH               { SET LST12 }
  MOV   AL,[LL11_H_]
  MOV   AH,[LL12_H_]
  MOV   [LL11_E_],AL                { SET LL11 }
  MOV   [LL12_E_],AH                { SET LL12 }
  MOV   AL,[WE0S1_H_]
  MOV   AH,[WE0S2_H_]
  MOV   [WE0S1_E_],AL               { SET WE0S1 }
  MOV   [WE0S2_E_],AH               { SET WE0S2 }
  MOV   AL,[WE0X1_]
  MOV   AH,[WE0X2_]
  MOV   [WE0X1_E_],AL               { SET WE0X1 }
  MOV   [WE0X2_E_],AH               { SET WE0X2 }
  MOV   AL,[FSWT_]
  MOV   [FSWTW_],AL                 { SET FSWTW }
  MOV   AL,[WE1_H_]
  MOV   [WE1_E_],AL                 { SET WE1 }
  MOV   AL,[LOSER1_]
  MOV   [W0B_],AL                   { SET W0B }
  MOV   AL,[W2FLG_H_]
  MOV   [W2FLG_],AL                 { SET W2FLG }
  RET

{*********< CHK_RUFFED_WINNER >***************************************** }

{ IF RUFFED BY SHORT SIDE AND THEN CASH TRUMP, SHORT SIDE TRUMP MAY      }
{ PREVENT OPPS. FROM CASHING THE REST OF THE WINNER IN THE SUIT.         }

{ IF THIS IS TRUE, PROMOTE 1-LOSE WINNER TO NO LOSE WINNER IN THE SUIT.  }

{ EXAMPLE: HEART IS TRUMP. EW SHOULD PLAY H3 AND H5 TO KEEP SPADE CONTROL.
  HOWEVER, PLAYING HA DOES NOT LOSE SPADE CONTROL BECAUSE EW CAN RUFF
  SPADE ONCE. NS CAN NOT CASH THEIR WINNER QUICKLY EVEN AFTER EW CASH TRUMP
  AND NS GET LEAD. TO AVOID THIS MIS CALCULATION, PROMOTE 1-LOSE SPADE
  WINNER TO NO LOSE WINNER.

                  NORTH
                S QJ43          
                H QT            
       WEST                    EAST
     S 97                    S -             
     H AK765                 H 43
                  SOUTH
                S AT52          
                H J98
}

{*********************************************************************** }

@CHK_RUFFED_WINNER:
  XOR   BX,BX
  CMP   [TSUIT_E_],4
  JE    @CRW_RET
  CMP   [WSIDE_H_],0                { WINNER COUNT SIDE = NS SIDE ? }
  JNE   @CRW5

{***** WINNER COUNT SIDE = NS *****}

  CMP   [LEAD_E_],2                 { LEAD SIDE = E OR W ? }
  JGE   @CRW1
  CMP   [LCON_],0                   { LCON>0 ? }
  JG    @CRW1
  JMP   @CRW_RET

@CRW1:
  MOV   SI,3

 {  *** LOOP A   SI = 3, 2 (I: W, E) *** }

@CRW2_4:
  MOV   BL,[TSUIT_E_]
  SHL   BX,2
  ADD   BX,SI
  MOV   AL, byte [EBX+NSUIT_E_]
  CMP   AL,[CASHTRP_]               { NSUIT[I,TSUIT]=<CASHTRP ? }
  JG    @CRW4
  CMP   byte [ESI+TRUMP1_],1        { TRUMP1(I)=1 ? }
  JNE   @CRW4

  MOV   CL,3

 {  *** LOOP B   CL = 3, 2, 1, 0 (SUIT) *** }

@CRW2_6:
  CMP   CL,[TSUIT_E_]
  JE    @CRW3
  CMP   CL,[WE0S1_H_]               { SUIT=WE0S1 ? }
  JE    @CRW3
  CMP   CL,[WE0S2_H_]               { SUIT=WE0S2 ? }
  JE    @CRW3
  MOV   BL,CL
  MOV   DH, byte [EBX+WS0_]         { DH: WS0[SUIT] }
  SHL   BX,1
  CMP   word [EBX+W1T_],0           { W1T[0,SUIT]=W1T[1,SUIT]=0 }
  JNE   @CRW3
  SHL   BX,1
  ADD   BX,SI
  CMP   byte [EBX+NSUIT_E_],DH      { NSUIT[I,SUIT]=WS0[SUIT] ? }
  JNE   @CRW3
  MOV   BL,CL
  SHL   BX,3
  MOV   AX, word [EBX+RNK_E_]
  XOR   BX,2
  OR    AX, word [EBX+RNK_E_]
  MOV   BL,DH
  INC   BX
  SHL   BX,1
  AND   AX, word [EBX+MASK2_]       { NS SIDE HAS WS0[SUIT]+1 OR MORE TOP WINNERS ? }
  CMP   AX, word [EBX+MASK2_]
  JNE   @CRW3

  XOR   DL,DL                       { DL: ALPHA (DEFAULT 0) }
  CMP   [W11_H_],0
  JE    @CRW2_7
  CMP   [LL11_H_],0
  JG    @CRW2_7
  CMP   [LST11_H_],CL
  JNE   @CRW2_7
  MOV   DL,[W11_H_]                 { ALPHA=W11 IF W11>0 AND LL11=<0 AND SUIT=LST11 }
  JMP   @CRW2_8

@CRW2_7:
  CMP   [W12_H_],0
  JE    @CRW2_8
  CMP   [LL12_H_],0
  JG    @CRW2_8
  CMP   [LST12_H_],CL
  JNE   @CRW2_8
  MOV   DL,[W12_H_]                 { ALPHA=W12 IF W12>0 AND LL12=<0 AND SUIT=LST12 }

@CRW2_8:
  MOV   BL,CL
  SHL   BX,2
  MOV   AL, byte [EBX+NSUIT_E_]
  CMP   AL, byte [EBX+NSUIT_E_+1]
  JGE   @CRW2_9
  MOV   AL, byte [EBX+NSUIT_E_+1]

@CRW2_9:
  MOV   AH,DH
  ADD   AH,DL
  ADD   AH,2
  CMP   AL,AH                       { max(NSUIT[N,SUIT],NSUIT[S,SUIT])>=WS0[SUIT]+ALPHA+2 }
  JL    @CRW2_16
  MOV   BL,CL
  SHL   BX,2
  ADD   BX,SI
  XOR   BX,1
  CMP   byte [EBX+NSUIT_E_],AH      { NSUIT[PARTNER OF SIDE I,SUIT]>=WS0[SUIT]+ALPHA+2 }
  JL    @CRW2_16

  MOV   AL,DL
  ADD   AL,DH
  CMP   AL,0                        { ALPHA+WS0[SUIT]=0 ? }
  JE    @CRW2_11
  CMP   AL,1                        { ALPHA+WS0[SUIT]=1 ? }
  JNE   @CRW2_13
                                    { / ALPHA+WS0[SUIT]=1 / }
  MOV   BL,CL
  SHL   BX,3
  MOV   AX, word [EBX+RNK_E_]
  CMP   word [EBX+RNK_E_],3         { DOULETON AK ? }
  JE    @CRW2_16
  XOR   BX,2
  OR    AX, word [EBX+RNK_E_]
  CMP   word [EBX+RNK_E_],3         { DOUBLETON AK ? }
  JE    @CRW2_16
  JMP   @CRW2_13

@CRW2_11:                           { / ALPHA+WS0[SUIT]=0 / }
  MOV   BL,CL
  SHL   BX,3
  MOV   AX, word [EBX+RNK_E_]
  CMP   word [EBX+RNK_E_],1         { SINGLETON ACE ? }
  JE    @CRW3
  XOR   BX,2
  OR    AX, word [EBX+RNK_E_]
  CMP   word [EBX+RNK_E_],1         { SINGLETON ACE ? }
  JE    @CRW3

  AND   AX,7
  CMP   AX,1                        { KQ MISSING ? }
  JNE   @CRW2_13
  MOV   BL,CL
  SHL   BX,2
  ADD   BX,SI
  SUB   BX,2                        { W -> S, E -> N }
  SHL   BX,1
  TEST  word [EBX+RNK_E_],1         { RUFFING FINESS IS POSSIBLE ? }
  JNZ   @CRW3

@CRW2_13:
  INC   DL                          { ALPHA=ALPHA + 1 }

@CRW2_16:
  MOV   BL,CL
  ADD   byte [EBX+WS0_],DL          { WS0[SUIT]=WS0[SUIT]+ALPHA }
  ADD   [W0_H_],DL                  { W0=W0+ALPHA }
  CMP   [W11_H_],0
  JE    @CRW2_18
  CMP   CL,[LST11_H_]
  JNE   @CRW2_18
  MOV   [W11_H_],0                  { W11=0, LL11=7  IF W11>0 AND SUIT=LST11 }
  MOV   [LL11_H_],7
  JMP   @CRW3

@CRW2_18:
  CMP   [W12_H_],0
  JE    @CRW3
  CMP   CL,[LST12_H_]
  JNE   @CRW3
  MOV   [W12_H_],0                  { W12=0, LL12=7  IF W12>0 AND SUIT=LST12 }
  MOV   [LL12_H_],7

@CRW3:
  DEC   CL
  JNS   @CRW2_6

 {  *** END OF LOOP B *** }

@CRW4:
  DEC   SI
  CMP   SI,2
  JGE   @CRW2_4

 {  *** END OF LOOP A *** }

  JMP   @CRW_RET

{***** WINNER COUNT SIDE = EW *****}

@CRW5:
  CMP   [LEAD_E_],2                 { LEAD SIDE = N OR S ? }
  JL    @CRW6
  CMP   [LCON_],0                   { LCON>0 ? }
  JG    @CRW6
  JMP   @CRW_RET

@CRW6:
  MOV   SI,1

 {  *** LOOP A   SI = 1, 0 (I: S, N) *** }

@CRW7_4:
  MOV   BL,[TSUIT_E_]
  SHL   BX,2
  ADD   BX,SI
  MOV   AL, byte [EBX+NSUIT_E_]
  CMP   AL,[CASHTRP_]               { NSUIT[I,TSUIT]=<CASHTRP ? }
  JG    @CRW9
  CMP   byte [ESI+TRUMP2_],1        { TRUMP2(I)=1 ? }
  JNE   @CRW9

  MOV   CL,3

 {  *** LOOP B   CL = 3, 2, 1, 0 (SUIT) *** }

@CRW7_6:
  CMP   CL,[TSUIT_E_]
  JE    @CRW8
  CMP   CL,[WE0S1_H_]               { SUIT=WE0S1 ? }
  JE    @CRW8
  CMP   CL,[WE0S2_H_]               { SUIT=WE0S2 ? }
  JE    @CRW8
  MOV   BL,CL
  MOV   DH, byte [EBX+WS0_]         { DH: WS0[SUIT] }
  SHL   BX,1
  CMP   word [EBX+W1T_],0           { W1T[0,SUIT]=W1T[1,SUIT]=0 }
  JNE   @CRW8
  SHL   BX,1
  ADD   BX,SI
  CMP   byte [EBX+NSUIT_E_],DH      { NSUIT[I,SUIT]=WS0[SUIT] ? }
  JNE   @CRW8
  MOV   BL,CL
  SHL   BX,2
  ADD   BX,2
  SHL   BX,1
  MOV   AX, word [EBX+RNK_E_]
  XOR   BX,2
  OR    AX, word [EBX+RNK_E_]
  MOV   BL,DH
  INC   BX
  SHL   BX,1
  AND   AX, word [EBX+MASK2_]       { EW SIDE HAS WS0[SUIT]+1 OR MORE TOP WINNERS ? }
  CMP   AX, word [EBX+MASK2_]
  JNE   @CRW8

  XOR   DL,DL                       { DL: ALPHA (DEFAULT 0) }
  CMP   [W11_H_],0
  JE    @CRW7_7
  CMP   [LL11_H_],0
  JG    @CRW7_7
  CMP   [LST11_H_],CL
  JNE   @CRW7_7
  MOV   DL,[W11_H_]                 { ALPHA=W11 IF W11>0 AND LL11=<0 AND SUIT=LST11 }
  JMP   @CRW7_8

@CRW7_7:
  CMP   [W12_H_],0
  JE    @CRW7_8
  CMP   [LL12_H_],0
  JG    @CRW7_8
  CMP   [LST12_H_],CL
  JNE   @CRW7_8
  MOV   DL,[W12_H_]                 { ALPHA=W12 IF W12>0 AND LL12=<0 AND SUIT=LST12 }

@CRW7_8:
  MOV   BL,CL
  SHL   BX,2
  ADD   BX,2
  MOV   AL, byte [EBX+NSUIT_E_]
  CMP   AL, byte [EBX+NSUIT_E_+1]
  JGE   @CRW7_9
  MOV   AL, byte [EBX+NSUIT_E_+1]

@CRW7_9:
  MOV   AH,DH
  ADD   AH,DL
  ADD   AH,2
  CMP   AL,AH                       { max(NSUIT[E,SUIT],NSUIT[W,SUIT])>=WS0[SUIT]+ALPHA+2 }
  JL    @CRW7_16
  MOV   BL,CL
  SHL   BX,2
  ADD   BX,SI
  XOR   BX,1
  CMP   byte [EBX+NSUIT_E_],AH      { NSUIT[PARTNER OF SIDE I,SUIT]>=WS0[SUIT]+ALPHA+2 }
  JL    @CRW7_16

  MOV   AL,DL
  ADD   AL,DH
  CMP   AL,0                        { ALPHA+WS0[SUIT]=0 ? }
  JE    @CRW7_11
  CMP   AL,1                        { ALPHA+WS0[SUIT]=1 ? }
  JNE   @CRW7_13
                                    { / ALPHA+WS0[SUIT]=1 / }
  MOV   BL,CL
  SHL   BX,2
  ADD   BX,2
  SHL   BX,1
  MOV   AX, word [EBX+RNK_E_]
  CMP   word [EBX+RNK_E_],3         { DOULETON AK ? }
  JE    @CRW7_16
  XOR   BX,2
  OR    AX, word [EBX+RNK_E_]
  CMP   word [EBX+RNK_E_],3         { DOUBLETON AK ? }
  JE    @CRW7_16
  JMP   @CRW7_13

@CRW7_11:                           { / ALPHA+WS0[SUIT]=0 / }
  MOV   BL,CL
  SHL   BX,2
  ADD   BX,2
  SHL   BX,1
  MOV   AX, word [EBX+RNK_E_]
  CMP   word [EBX+RNK_E_],1         { SINGLETON ACE ? }
  JE    @CRW8
  XOR   BX,2
  OR    AX, word [EBX+RNK_E_]
  CMP   word [EBX+RNK_E_],1         { SINGLETON ACE ? }
  JE    @CRW8

  AND   AX,7
  CMP   AX,1                        { KQ MISSING ? }
  JNE   @CRW7_13
  MOV   BL,CL
  SHL   BX,2
  ADD   BX,SI
  ADD   BX,2                        { S -> W, N -> E }
  SHL   BX,1
  TEST  word [EBX+RNK_E_],1         { RUFFING FINESS IS POSSIBLE ? }
  JZ    @CRW8

@CRW7_13:
  INC   DL                          { ALPHA=ALPHA + 1 }

@CRW7_16:
  MOV   BL,CL
  ADD   byte [EBX+WS0_],DL          { WS0[SUIT]=WS0[SUIT]+ALPHA }
  ADD   [W0_H_],DL                  { W0=W0+ALPHA }
  CMP   [W11_H_],0
  JE    @CRW7_18
  CMP   CL,[LST11_H_]
  JNE   @CRW7_18
  MOV   [W11_H_],0                  { W11=0, LL11=7  IF W11>0 AND SUIT=LST11 }
  MOV   [LL11_H_],7
  JMP   @CRW8

@CRW7_18:
  CMP   [W12_H_],0
  JE    @CRW8
  CMP   CL,[LST12_H_]
  JNE   @CRW8
  MOV   [W12_H_],0                  { W12=0, LL12=7  IF W12>0 AND SUIT=LST12 }
  MOV   [LL12_H_],7

@CRW8:
  DEC   CL
  JNS   @CRW7_6

 {  *** END OF LOOP B *** }

@CRW9:
  DEC   SI
  JNS   @CRW7_4

 {  *** END OF LOOP A *** }

@CRW_RET:
  RET

 end;
end;
