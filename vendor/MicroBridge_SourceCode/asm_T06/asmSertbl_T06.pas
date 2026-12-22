procedure asm_SERTBL;

{***********************************************************************

  FUNCTION:   SEARCH NEXT BID FROM BIDDING TABLE.

  INPUT:  TP_T06[0..3]             --- TP(I):  TOTAL POINT OF SIDE I (HCP+DP+APT)
          HCP_S_T06[0..3]          --- HCP_S(I): HIGH CARD POINTS OF SIDE I.
          DP_T06[0..3]             --- DP(I):  DISTRIBUTIONAL POINTS OF SIDE I.
          LEN_T06[0..3,0..3]       --- LEN(I,J):  SUIT LENGTH OF SIDE I,SUIT J
          HAND_T06[0..3,0..3]      --- HAND(I,J): CARD HOLDING OF SIDE I,SUIT J.
          (word)                    USE ONLY SSIDE HAND !!!
          STRG_T06[0..3,0..3]      --- STRG(I,J): SUIT STRENGTH OF SIDE I,SUIT J.
          PLYTRK_T06[0..3]         --- 2*(PLAYING TRICKS)

          LPT_T06[0..3]            --- LPT(I):  LONG SUIT POINT OF SIDE I
          HCPPLUS_T06[0..3]        --- 0.5 HCP
          LPPLUS_T06[0..3]         --- 0.5 LP

          VUL_                  --- VULNERABILITY.
                                    0 = BOTH NON-VUL      1 = NS VUL
                                    2 = EW VUL            3 = BOTH VUL

          TEAMMODE_             ---  0 = Match Point Algorithm
                                     1 = IMP Algorithm
          BLEVEL_               --- BIDDING AGGRESSIVENESS: 1, 2, 3, 4

<<< NEED TO SET >>>

          NOPBIDS_T06              --- NUMBER OF BIDS AFTER OPENING.

          SSIDE_T06                --- BID TABLE SEARCH SIDE
          BIDTBL_T06[0..19]        --- ONE RULE TABLE (20 BYTE)

          VL_T06                   --- 0=SSIDE IS NON-VUL.
                                    1=SSIDE IS VUL.
          SHPT_T06                 --- SHORT SUIT POINT ADJUSTMENT
          FIT9_T06                 --- FIT POINT
          SLAMZONE_T06             --- 0=NOT SLAM ZONE
                                    1=SLAM ZONE (TP=29)
                                    2=SLAM ZONE (TP>=30)
          NCONTROL_T06             --- CONTROL OF SSIDE = 2*NACE+NKING

          ACE_T06[0..3]            --- ACE(I)=0: NO ACE IN SUIT I OF SSIDE
                                          =1: ACE IN SUIT I OF SSIDE
          KING_T06[0..3]
          QUEEN_T06[0..3]

  OUTPUT: MAT_T06                  --- DEVIATION FROM BIDDING RULE
                                    99=NOT MATCH

 *********************************************************************** }
begin
 asm
  MOV   [MAT_T06],0                    { MAT=0 }
  MOV   [DIFFSOL_T06],0                { DIFFSOL=0 }
  MOV   [MINOR4_T06],0                 { MINOR4=0 }
  MOV   AL, byte [BIDTBL_T06+3]        { SCORING MODE CHECK. }
  SHR   AL,6
  CMP   AL,0
  JE    @A0_0_0
  DEC   AL
  CMP   AL,[TEAMMODE_]
  JE    @A0_0_0
  MOV   [MAT_T06],99                   { NOT MATCH }
  JMP   @D1

@A0_0_0:
  MOV   AL, byte [BIDTBL_T06+5]        { VULNERABILITY CHECK. }
  AND   AL,3
  CMP   AL,0
  JE    @A0_1
  CMP   AL,3                        { EXTENDED VULNERABILITY CONDITION? }
  JE    @A0_0_1
  SHR   AL,1
  CMP   AL,[VL_T06]
  JE    @A0_1
  MOV   [MAT_T06],99                   { NOT MATCH }
  JMP   @D1

@A0_0_1:
  MOV   AL, byte [BIDTBL_T06+6]
  SHR   AL,5
  AND   AL,3                        { AL: 0=BOTH  NON-VUL  1=THEY ARE VUL }
  MOV   AH,[SSIDE_T06]                 {     2=WE ARE VUL     3=BOTH VUL }
  CMP   AH,2                        { EW SIDE? }
  JGE   @A0_0_4
  CMP   AL,1                        { WE(NS) ARE NON-VUL, THEY(EW) ARE VUL? }
  JNE   @A0_0_2
  MOV   AL,2
  JMP   @A0_0_4

@A0_0_2:
  CMP   AL,2                        { WE(NS) ARE NON-VUL, THEY(EW) ARE VUL? }
  JNE   @A0_0_4
  MOV   AL,1
                                    { VUL: 0 = BOTH NON-VUL  1 = NS VUL   }
@A0_0_4:                            {      2 = EW VUL        3 = BOTH VUL }
  CMP   AL,[VUL_]
  JE    @A0_1
  MOV   [MAT_T06],99                   { NOT MATCH }
  JMP   @D1

@A0_1:
  MOV   AL, byte [BIDTBL_T06+1]
  SHR   AL,5
  CMP   AL,1                        { MINOR ? }
  JG    @A0_2
  MOV   AL, byte [BIDTBL_T06+1]
  SHR   AL,2
  AND   AL,7
  CMP   AL,4
  JL    @A0_2                       { 4 OR HIGHER LEVEL ? }
  MOV   [MINOR4_T06],1                 { MINOR4=1 IF 4 OR HIGER MINOR BID }

@A0_2:
  XOR   BX,BX                       { BX: SIDE NO. }
  MOV   BL,[SSIDE_T06]
  MOV   CH, byte [EBX+TP_T06]          { CH: TP(SSIDE) }
  ADD   CH, byte [EBX+LPT_T06]
  ADD   CH,[FIT9_T06]
  CMP   [SHPT_T06],0
  JGE   @A0_3
  MOV   AX, word [BIDTBL_T06]
  AND   AX,$1F
  CMP   AL,0
  JE    @A0_3
  MOV   CL,AL
  ADD   CL,[SHPT_T06]
  MOV   AX, word [BIDTBL_T06+2]
  AND   AX,$1F
  CMP   AL,0
  JE    @A0_3
  CMP   CL,AL
  JL    @A0_4                       { TP(SSIDE)=TP+LPT+FIT9             }
                                    {   IF TPMIN+SHPT<HCPMIN AND SHPT<0 }
@A0_3:
  ADD   CH,[SHPT_T06]                  { TP(SSIDE)=TP+LPT+FIT9+SHPT        }
                                    {   IF TPMIN+SHPT>=HCPMIN OR SHPT>=0}
@A0_4:
  CMP   [MINOR4_T06],1
  JNE   @A0_4_2
  SUB   CH,[ADDTP_T06]                { TP(SSIDE)=TP(SSIDE)-ADDTP IF 4 OR HIGHER LEVEL MINOR BID }

@A0_4_2:
  CMP   CH,0
  JGE   @A0_5
  XOR   CH,CH

@A0_5:
  MOV   AX, word [BIDTBL_T06]
  AND   AX,$1F
  MOV   DL,AL                       { DL: TPMIN }
  MOV   AL,[OVSIDE_]
  CMP   AL,[SSIDE_T06]
  JNE   @A0_7
  CMP   [OVTKOUT_],0
  JE    @A0_7
  CMP   DL,0
  JE    @A0_7
  CMP   DL,10                       { IF TPMIN=<10 AND OVTKOUT=1, THEN }
  JG    @A0_7                       { THIS CONDITION IS NOT FOR TAKEOUT DOUBLER }
  MOV   [MAT_T06],99                   { NOT MATCH }
  JMP   @D1

@A0_7:
  MOV   AX, word [BIDTBL_T06]
  SHL   AX,3
  AND   AH,$1F
  MOV   DH,AH                       { DH: TPMAX }
  XOR   AH,$1F                      { TPMAX=31 ? }
  JNZ   @A1
  MOV   DH,$7F                      { TPMAX=Max }

@A1:
  CALL  @RCHECK                     { TOTAL POINT CHECK. }
  CMP   [SLAMZONE_T06],0
  JE    @A1_2
  SHL   AL,1

@A1_2:
  MOV   CL,AL                       { CL: TP DEVIATION }
  ADD   [MAT_T06],AL                   { MAT=MAT+(TP DEVIATION) }

  MOV   CH, byte [EBX+HCP_S_T06]       { CH: HCP_S(SSIDE) }
  CMP   [NOPBIDS_T06],5                { AFTER OPENER'S REBID ? }
  JL    @A1_3
  CMP   byte [EBX+LPT_T06],0
  JE    @A1_3
  INC   CH                          { ADD 1 TO HCP IF LPT(NSIDE)>0 }

@A1_3:
  MOV   AX, word [BIDTBL_T06+2]
  AND   AX,$1F
  MOV   DL,AL                       { DL: HCPMIN }
  MOV   AL,[OVSIDE_]
  CMP   AL,[SSIDE_T06]
  JNE   @A1_4
  CMP   [OVTKOUT_],0
  JE    @A1_4
  CMP   DL,0
  JE    @A1_4
  CMP   DL,9                        { IF HCPMIN=<9 AND OVTKOUT=1, THEN }
  JG    @A1_4                       { THIS CONDITION IS NOT FOR TAKEOUT DOUBLER }
  MOV   [MAT_T06],99                   { NOT MATCH }
  JMP   @D1

@A1_4:
  MOV   AX, word [BIDTBL_T06+2]
  SHL   AX,3
  AND   AH,$1F
  MOV   DH,AH                       { DH: HCPMAX }
  XOR   AH,$1F                      { HCPMAX=31 ? }
  JNZ   @A2
  MOV   DH,$7F                      { HCPMAX=Max }

@A2:
  CALL  @RCHECK                     { HCP CHECK. }
  CMP   byte [EBX+LPT_T06],0
  JE    @A2_4
  CMP   AL,0
  JE    @A2_4
  CMP   [NOPBIDS_T06],5                { AFTER OPENER'S REBID ? }
  JL    @A2_4
  PUSH  AX
  DEC   CH
  CALL  @RCHECK
  CMP   AL,0
  JE    @A2_2
  POP   AX
  JMP   @A2_4

@A2_2:
  POP   AX
  MOV   [DIFFSOL_T06],AL               { DIFFSOL=DEVIATION }
  XOR   AL,AL

@A2_4:
  CMP   [SLAMZONE_T06],0
  JE    @A2_5
  SHL   AL,1

@A2_5:
  SUB   AL,CL                       { DEDUCT TP DEVIATION }
  JS    @A2_5_1
  ADD   [MAT_T06],AL                   { MAT=MAT+(HCP DEVIATION) }

@A2_5_1:
 {                                 / CHECK HCPMINUS / }
  CMP   DH,CH
  JNE   @A2_5_4
  MOV   AL, byte [BIDTBL_T06+3]
  TEST  AL,8
  JZ    @A2_5_4
  CMP   byte [EBX+HCPPLUS_T06],0
  JNE   @A2_5_3
  CMP   byte [EBX+LPPLUS_T06],0
  JNE   @A2_5_3
  CMP   [NOPBIDS_T06],5                { AFTER OPENER'S REBID ? }
  JGE   @A2_5_4
  CMP   byte [EBX+LPT_T06],0
  JNE   @A2_5_3
  JMP   @A2_5_4

@A2_5_3:
  INC   [MAT_T06]
 {                                 / CHECK HCPPLUS / }
@A2_5_4:
  CMP   DL,CH
  JNE   @A2_5_7
  MOV   AL, byte [BIDTBL_T06+3]
  TEST  AL,4
  JZ    @A2_5_7
  CMP   byte [EBX+HCPPLUS_T06],0
  JNE   @A2_5_7
  CMP   byte [EBX+LPPLUS_T06],0
  JNE   @A2_5_7
  CMP   [NOPBIDS_T06],5                { AFTER OPENER'S REBID ? }
  JGE   @A2_5_6
  CMP   byte [EBX+LPT_T06],0
  JNE   @A2_5_7

@A2_5_6:
  INC   [MAT_T06]

@A2_5_7:
  MOV   [DPMAX_T06],$7F
  MOV   AL, byte [BIDTBL_T06+17]
  AND   AL,1                        { DP OR PLAYING-TRICK CONDITION ? }
  JNZ   @A3_3

  MOV   CH, byte [EBX+DP_T06]          { CH: DP(SSIDE) }
  MOV   DL, byte [BIDTBL_T06+16]
  AND   DL,$F                       { DL: DPMIN }
  MOV   DH, byte [BIDTBL_T06+16]
  SHR   DH,4                        { DH: DPMAX }
  CMP   DH,15                       { DPMAX=15 ? }
  JNE   @A3
  MOV   DH,$7F                      { DPMAX=Max }

@A3:
  MOV   [DPMAX_T06],DH
  CALL  @RCHECK                     { DP CHECK }
  ADD   [MAT_T06],AL                   { MAT=MAT+(DP DEVIATION) }
  JMP   @A3_6

@A3_3:
  MOV   CH, byte [EBX+PLYTRK_T06]      { CH: 2*PLYTRK(SSIDE) }
  MOV   DL, byte [BIDTBL_T06+16]
  AND   DL,$F
  MOV   DH, byte [BIDTBL_T06+16]
  SHR   DH,4
  SHL   DL,1                        { DL: 2*PLYMIN }
  SHL   DH,1                        { DH: 2*PLYMAX }
  MOV   AL, byte [BIDTBL_T06+3]
  TEST  AL,$20                      { PLYMINUS ? }
  JNZ   @A3_3_3
  INC   DH

@A3_3_3:
  TEST  AL,$10                      { PLYPLUS ? }
  JZ    @A3_4
  INC   DL

@A3_4:
  CALL  @RCHECK                     { PLY CHECK }
  ADD   [MAT_T06],AL
  INC   AL
  SHR   AL,1
  ADD   [MAT_T06],AL                   { MAT=MAT+3*(PLY DEVIATION) }

@A3_6:
  MOV   CH,[NCONTROL_T06]              { CH: CONTROL. 2*NACE+NKING. }
  MOV   AL, byte [BIDTBL_T06+4]
  MOV   DL,AL
  AND   DL,$F                       { DL: CNTMIN }
  SHR   AL,4
  MOV   DH,AL
  AND   DH,$F                       { DH: CNTMAX }
  CALL  @RCHECK                     { CONTROL CHECK. }
  SHL   AL,1
  ADD   [MAT_T06],AL                   { MAT=MAT+2*(CONTROL DEVIATION) }

  MOV   BX,0
  CALL  @SCHECK                     { CLUB SUIT CHECK. }
  MOV   BX,1
  CALL  @SCHECK                     { DIAMOND SUIT CHECK. }
  MOV   BX,2
  CALL  @SCHECK                     { HEART SUIT CHECK. }
  MOV   BX,3
  CALL  @SCHECK                     { SPADE SUIT CHECK. }

  MOV   AL, byte [BIDTBL_T06+5]
  SHR   AL,4
  AND   AL,1                        { AL: WK(I) }
  CMP   AL,1                        { WK(I)=1 ? }
  JNE   @C2
  CMP   [MAT_T06],0                    { MAT=0 ? }
  JE    @C1
  MOV   [MAT_T06],99                   { NOT MATCH }
  JMP   @D1

@C1:
  CMP   [DIFFSOL_T06],0
  JE    @D1
  INC   [MAT_T06]                      { MAT=1 IF WK(I)=1 AND DIFFSOL=1 }
  CMP   [DIFFSOL_T06],1
  JE    @D1
  INC   [MAT_T06]                      { MAT=2 IF WK(I)=1 AND DIFFSOL>=2 }
  JMP   @D1

@C2:
  MOV   AL,[DIFFSOL_T06]               { MAT=MAT+DIFFSOL IF OTHERWISE }
  ADD   [MAT_T06],AL                   { MAT=MAT+DIFFSOL IF OTHERWISE }

@D1:
  RET


 {*******< SCHECK >****************************************************** }

 { FUNCTION:       SUIT CHECK. }

 { INPUT:          BX:    SUIT NO. }
 {                 SSIDE: }

 { OUTPUT          MAT:   DEVIATION FROM LENGTH AND STRENGTH RANGE. }

 { USED REGISTER:  AX, BX, CX, DX }

 {*********************************************************************** }


 {         *** LENGTH CHECK *** }

@SCHECK:
  PUSH  BX
  SHL   BX,1
  MOV   AX, word [EBX+BIDTBL_T06+8]
  SHR   AX,5
  AND   AX,$1F                      { AL: ?LMAX }
  CALL  @GETLEN
  MOV   DH,DL                       { DH: LENGTH MAX. }
  MOV   AX, word [EBX+BIDTBL_T06+8]
  AND   AX,$1F                      { AL: ?LMIN }
  CALL  @GETLEN                     { DL: LENGTH MIN. }
  SHL   BX,1
  ADD   BL,[SSIDE_T06]
  MOV   CH, byte [EBX+LEN_T06]

  MOV   [MATMINUS_T06],0
  CMP   [DPMAX_T06],2
  JG    @SCHK_1
  CMP   DL,2
  JNE   @SCHK_1
  CMP   CH,1
  JNE   @SCHK_1                     { MATMINUS=1 IF DPMAX=<2 AND LENGTH MIN=2 AND }
  MOV   [MATMINUS_T06],1               {               LENGTH=1                      }

@SCHK_1:
  CALL  @RCHECK
  CMP   [SLAMZONE_T06],0
  JE    @SCHK_2
  SHL   AL,1

@SCHK_2:
  ADD   [MAT_T06],AL
  SHL   AL,1
  ADD   [MAT_T06],AL                   { MAT=MAT+3*(LENGTH DEVIATION) }

 {         *** STRENGTH CHECK *** }

  POP   BX
  SHL   BX,1
  MOV   AX, word [EBX+BIDTBL_T06+8]
  SHR   AH,2                        { AH: SUIT QUALITY CODE }
  CMP   AH,$37                      { STRENGTH 7 (ACE)? }
  JNE   @SCHK_3
  MOV   AH,$1A                      { CONVERT TO THE EQUIVALENT CONDITION. }

@SCHK_3:
  CMP   AH,$30
  JNE   @SCHK_3A
  MOV   AL,[MATMINUS_T06]
  SUB   [MAT_T06],AL                   { MAT=MAT-MATMINUS IF NO STRENGTH CONDITION }

@SCHK_3A:
  MOV   AL,AH
  AND   AL,$30
  CMP   AL,$30
  JNE   @SCHK_3B
  JMP   @SCHK_5

@SCHK_3B:
  MOV   AL,AH
  AND   AL,$C
  CMP   AL,$C
  JNE   @SCHK_4
  JMP   @SCHK_6
 {                                / ACE ? / }
@SCHK_4:
  SHR   BX,1                        { BX: SUIT NO. }
  MOV   AL,AH
  AND   AL,$30
  CMP   AL,$20
  JE    @SCHK_4D
  CMP   AL,0
  JE    @SCHK_4B
  CMP   byte [EBX+ACE_T06],1
  JE    @SCHK_4D
  CMP   AH,$1A                      { A CONDITION ? }
  JNE   @SCHK_4A
  CMP   byte [EBX+KING_T06],1
  JNE   @SCHK_4A
  ADD   [MAT_T06],1                    { MAT=MAT+1 IF KING EXISTS INSTEAD OF ACE }
  RET                               {           FOR QUE BIDDING CONDITION     }

@SCHK_4A:
  ADD   [MAT_T06],5
  RET

@SCHK_4B:
  CMP   byte [EBX+ACE_T06],1
  JNE   @SCHK_4D
  ADD   [MAT_T06],5
  RET
 {                                / KING ? / }
@SCHK_4D:
  MOV   AL,AH
  AND   AL,$C
  CMP   AL,8
  JE    @SCHK_4G
  CMP   AL,0
  JE    @SCHK_4E
  CMP   byte [EBX+KING_T06],1
  JE    @SCHK_4G
  ADD   [MAT_T06],5
  RET

@SCHK_4E:
  CMP   byte [EBX+KING_T06],1
  JNE   @SCHK_4G
  ADD   [MAT_T06],5
  RET
 {                                / QUEEN ? / }
@SCHK_4G:
  MOV   AL,AH
  AND   AL,3
  CMP   AL,2
  JE    @SCHK_4K
  CMP   AL,0
  JE    @SCHK_4H
  CMP   byte [EBX+QUEEN_T06],1
  JE    @SCHK_4K
  ADD   [MAT_T06],5
  RET

@SCHK_4H:
  CMP   byte [EBX+QUEEN_T06],1
  JNE   @SCHK_4K
  ADD   [MAT_T06],5
  RET

@SCHK_4K:
  RET

 {                                / MINIMUM STRENGTH / }
@SCHK_5:
  MOV   AL,AH
  AND   AL,$F
  CMP   AL,7                        { LONGER SUIT IS PERMITTED WEAKER STRENGTH ? }
  JL    @SCHK_5G
  MOV   DL, byte [EBX+BIDTBL_T06+8]
  AND   DL,$1F                      { DL: ?LMIN }
  TEST  DL,$10                      { ABSOLUTE LENGTH? }
  JNZ   @SCHK_5G
  PUSH  BX
  SHL   BX,1
  ADD   BL,[SSIDE_T06]
  MOV   DH, byte [EBX+LEN_T06]
  POP   BX
  SUB   DH,DL
  JS    @SCHK_5G
  AND   AL,7
  MOV   DL,AL
  SUB   DL,DH                       { DL: STRENGTH MIN. }
  JNS   @SCHK_5D
  XOR   DL,DL

@SCHK_5D:
  MOV   DH,$7F                      { DH: STRENGTH MAX. }
  JMP   @SCHK_8

@SCHK_5G:
  AND   AL,7
  MOV   DL,AL                       { DL: STRENGTH MIN. }
  MOV   DH,$7F                      { DH: STRENGTH MAX. }
  JMP   @SCHK_8

 {                                / MAXIMUM STRENGTH / }
@SCHK_6:
  MOV   AL,AH
  AND   AL,3
  XOR   DL,DL                       { DL: STRENGTH MIN. }
  MOV   DH,AL                       { DH: STRENGTH MAX. }

@SCHK_8:
  SHL   BX,1
  ADD   BL,[SSIDE_T06]
  MOV   CH, byte [EBX+STRG_T06]
                                    { / EXCEPTIONAL CASE / }
  SHL   BX,1
  MOV   AX, word [EBX+HAND_T06]
  CMP   AX,$3A
  JE    @SCHK_8B
  AND   AX,$3F
  CMP   AX,$3A                      { STRG=4 IF KJ109x }
  JNE   @SCHK_8B
  MOV   CH,4
  JMP   @SCHK_8D

@SCHK_8B:
  MOV   AX, word [EBX+HAND_T06]
  CMP   AX,$3C
  JE    @SCHK_8D
  AND   AX,$3F
  CMP   AX,$3C                      { STRG=4 IF QJ109x }
  JNE   @SCHK_8D
  MOV   CH,4

@SCHK_8D:
  CALL  @RCHECK
  CMP   [SLAMZONE_T06],0
  JE    @SCHK_9
  SHL   AL,1

@SCHK_9:
  ADD   [MAT_T06],AL
  SHR   AL,1
  ADD   [MAT_T06],AL                   { MAT=MAT+1.5*(STRENGTH DEVIATION) }
  RET


 {*******< RCHECK >****************************************************** }

 { FUNCTION:       RANG CHECK. }

 { INPUT:          CH:  VALUE TO BE CHECKED. }
 {                 DL:  RANGE MIN. }
 {                 DH:  RANGE MAX. }

 { OUTPUT:         AL:  DEVIATION FROM RANGE. }
 {                      AL=0 IF CH IS IN THE RANGE (DL,DH). }

 { USED REGISTER:  NONE }

 {*********************************************************************** }


@RCHECK:
  CMP   CH,DL                       { CH>=DL ? }
  JGE   @P1
  MOV   AL,DL
  SUB   AL,CH                       { AL=DL-CH }
  RET

@P1:
  CMP   DH,CH                       { DH>=CH ? }
  JGE   @P2
  MOV   AL,CH
  SUB   AL,DH                       { AL=CH-DH }
  RET

@P2:
  XOR   AL,AL                       { AL=0 }
  RET


 {*******< GETLEN >****************************************************** }

 { FUNCTION:       GET REAL LENGTH. }

 { INPUT:          AL: SUIT LENGTH DATA. }
 {                 SSIDE }

 { OUTPUT:         DL: REAL LENGTH. }

 { USED REGISTER:  NONE }

 {*********************************************************************** }

@GETLEN:
  PUSH  BX
  TEST  AL,$10
  JNZ   @G1
  MOV   DL,AL
  POP   BX
  RET

@G1:
  MOV   BL,AL
  SHR   BL,2
  AND   BX,3                        { BX: SUIT NO. }
  SHL   BX,2
  ADD   BL,[SSIDE_T06]
  MOV   DL, byte [EBX+LEN_T06]
  POP   BX
  AND   AL,3
  JNZ   @G2
  RET

@G2:
  CMP   AL,1
  JNE   @G3
  INC   DL
  RET

@G3:
  DEC   DL
  RET

 end;
end;
