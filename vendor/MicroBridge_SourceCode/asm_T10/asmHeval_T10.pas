procedure asm_HEVAL;

{***********************************************************************

  FUNCTION:   CALCULATE THE HAND EVALUATION VALUE.

  INPUT:  VUL_                  --- VULNERABILITY.
                                    0 = BOTH NON-VUL      1 = NS VUL
                                    2 = EW VUL            3 = BOTH VUL
          HAND_T10[0..3,0..3]      --- HAND(I,J): CARD HOLDING OF SIDE I,SUIT J.
          (word)                    ORIGINAL HAND WHEN CALLED FROM ASMBID
                                    GENERATED HAND OTHERWISE.
                                    USE ONLY NSIDE HAND !!!!!!!!!!!!!!!!

          NSIDE_T10                --- CURRENT BID SIDE

          TEAMMODE_             --- 0 = Match Point Algorithm
                                    1 = IMP Algorithm
          BLEVEL_               --- BIDDING AGGRESSIVENESS: 1, 2, 3, 4

          BTPMN_[0..3]          --- USE ONLY BTPMN(PARTNER)
          BHCPMN_[0..3]         --- USE ONLY PHCPMN(PARTNER)
          PHCPMN_[0..3]         --- USE ONLY PHCPMN(PARTNER)
          BSUITMN_[0..3,0..3]   --- USE ONLY BSUITMN(PARTNER,J): Suit J

          NBID_
          BIDSEQ2_
          BIDSEQ3_

  OUTPUT: TP_T10[0..3]             --- TP(I):  TOTAL POINT OF SIDE I (HCP+DP+APT)
          HCP_T10[0..3]            --- HCP(I): HIGH CARD POINTS OF SIDE I.
          HCP_S_T10[0..3]          --- HCP_S(I): SIMPLE HIGH CARD POINTS OF SIDE I.
          DP_T10[0..3]             --- DP(I):  DISTRIBUTIONAL POINTS OF SIDE I.
          LEN_T10[0..3,0..3]       --- LEN(I,J):  SUIT LENGTH OF SIDE I,SUIT J
          STRG_T10[0..3,0..3]      --- STRG(I,J): SUIT STRENGTH OF SIDE I,SUIT J.
          CTRLT_T10[0..3,0..3]     --- CTRLT(I,J):SUIT CONTROL OF SIDE I,SUIT J.
                                               (SUIT CONTRACT)
          CTRLN_T10[0..3,0..3]     --- CTRLN(I,J):SUIT CONTROL OF SIDE I,
                                               (NOTRUMP CONTRACT)
          PLYTRK_T10[0..3]         --- PLYTRK(I): 2*(PLAYING TRICKS) OF SIDE I
          PLYEXTRA_T10[0..3]
          LPT_T10[0..3]            --- LPT(I):  LONG SUIT POINT OF SIDE I
          APT_T10[0..3]            --- APT(I):  ACE POINT OF SIDE I
                                             ACE=0.5, Q & J=-0.25, MAX=1, MIN=0
          D4333_T10[0..3]

          HCPPLUS_T10[0..3]        --- 0.5 HCP
          LPPLUS_T10[0..3]         --- 0.5 LP
          SUBKQJ_T10[0..3]         --- 0 IF REDUCES 1HCP FROM SINGLETON K,Q,J
                                    1 IF DOES NOT REDUCE 1HCP FROM SINGLETON K,Q,J
                                      BECAUSE HAND CONTAINS GOOD 10 AND 9.
          ADDHCP_T10               --- 1 IF INCREASES 1HCP BECAUSE OF GAME ZONE
                                      (TOTAL 24 POINTS)
                                    0 OTHERWISE
          ADDTP_T10               --- 1 IF INCREASES 1TP BECAUSE OF GAME ZONE
                                      (TOTAL 24 POINTS) AND 5+MAJOR
                                    0 OTHERWISE

 *********************************************************************** }
begin
 asm

  PUSH  AX
  PUSH  BX
  PUSH  CX
  PUSH  DX
  PUSH  SI
  PUSH  DI
  MOV   CL,3

 {         ** LOOP A   CL = 3, 2, 1, 0 **  SIDE }

@A1:
  XOR   BX,BX
  MOV   BL,CL
  MOV   DI,BX                       { DI: POINTER TO TP(I), HCP(I), DP(I), PLYTRK(I) }
  MOV   byte [EDI+D4333_T10],1         { D4333(I)=1 }
  MOV   byte [EDI+HCP_T10],0           { HCP(I)=0 }
  MOV   byte [EDI+DP_T10],0            { DP(I)=0 }
  MOV   byte [EDI+APT_T10],0           { APT(I)=0 }
  MOV   byte [EDI+HCPPLUS_T10],0       { HCPPLUS(I)=0 }
  MOV   byte [EDI+LPPLUS_T10],0        { LPPLUS(I)=0 }
  MOV   byte [EDI+DPMINUS_T10],0       { DPMINUS(I)=0 }
  MOV   byte [EDI+SUBKQJ_T10],0        { SUBKQJ(I)=0 }
  MOV   [TEN9_T10],0                   { TEN9=0 }
  MOV   [HCPSUB1_T10],0                { HCPSUB1=0.  CLEAR SINGLETON HIGH CARD FLAG 1 (HCP) }
  MOV   [QJDBLTON_T10],0               { QJDBLTON=0 }
  MOV   byte [EDI+GOOD5CARD_T10],0     { GOOD5CARD(I)=0 }
  MOV   CH,3

 {         ** LOOP B   CH = 3, 2, 1, 0 **  SUIT }

@B1:
  MOV   [TEN9_W_T10],0
  MOV   BL,CH
  SHL   BX,2
  ADD   BL,CL                       { BX: POINTER TO LEN(I,J), STRG(I,J), }
 {                                      CTRLT(I,J),CTRLN(I,J) }
  MOV   SI,BX
  SHL   SI,1
  MOV   SI, word [ESI+HAND_T10]        { SI:     HAND(I,J) }

  MOV   [HANDIJ_T10],SI                { HANDIJ: HAND(I,J) }
  MOV   AH,0
  MOV   DL,4

 {         ** LOOP C   DL = 4, 3, 2, 1 ** }

@C1:
  SHR   SI,1
  JNC   @C1_1
  ADD   AH,DL                       { AH: HCP OF SIDE I, SUIT J. }
  CMP   DL,3
  JE    @C1_1
  JL    @C1_0
  ADD   byte [EDI+APT_T10],2           { 2 FOR ACE }
  JMP   @C1_1

@C1_0:
  SUB   byte [EDI+APT_T10],1           { -1 FOR QUEEN AND JACK }

@C1_1:
  DEC   DL
  CMP   DL,1
  JGE   @C1
  SHR   SI,1
  JNC   @C1_1_2
  ADD   [TEN9_W_T10],3                 { TEN9=TEN9+3  IF TEN OF CARD. }
  XOR   BX,1
  MOV   AL, byte [EBX+BSUITMX_]
  XOR   BX,1
  CMP   AL,1
  JG    @C1_1_2
  DEC   [TEN9_W_T10]                   { TEN9=TEN9-1 IF PARTNER HAS SINGLETON }

@C1_1_2:
  SHR   SI,1
  JNC   @C1_3
  INC   [TEN9_W_T10]                   { TEN9=TEN9+1  IF 9 OF CARD. }
  XOR   BX,1
  MOV   AL, byte [EBX+BSUITMX_]
  XOR   BX,1
  CMP   AL,1
  JG    @C1_3
  DEC   [TEN9_W_T10]                   { TEN9=TEN9-1 IF PARTNER HAS SINGLETON }

 {         ** END OF LOOP C ** }

@C1_3:
  ADD   byte [EDI+HCP_T10],AH          { HCP(I)=HCP(I) + HCP OF SUIT J }
  MOV   SI,[HANDIJ_T10]
  MOV   DL,12
  XOR   DH,DH

 {         ** LOOP D   DL = 12, ..., 0 ** }

@D1:
  SHR   SI,1
  JNC   @D1_1
  INC   DH

@D1_1:
  DEC   DL
  JNS   @D1

 {         ** END OF LOOP D ** }

  MOV   SI,[HANDIJ_T10]
  MOV   byte [EBX+LEN_T10],DH          { LEN(I,J) = SUIT LENGTH }
  CMP   DH,3
  JGE   @D1_2
  MOV   byte [EDI+D4333_T10],0         { D4333(I)=0 IF LEN<3 }

@D1_2:
  CMP   DH,0
  JNE   @D2
  ADD   byte [EDI+DP_T10],5            { 5 POINT FOR VOID. }
  JMP   @D4

@D2:
  CMP   DH,1
  JNE   @D3
  ADD   byte [EDI+DP_T10],3            { 3 POINTS FOR SINGLETON. }
  TEST  SI,16
  JZ    @D2_1
  SUB   [TEN9_W_T10],3                 { NO COUNT FOR TEN OF CARD. }

@D2_1:
  TEST  SI,32
  JZ    @D2_2
  DEC   [TEN9_W_T10]                   { NO COUNT FOR 9 OF CARD. }

@D2_2:
  CMP   SI,8
  JG    @D4
  CMP   SI,1
  JG    @D2_3
  SUB   byte [EDI+APT_T10],1           { DEDUCT 1 FROM SINGLETON ACE }
  JMP   @D4

@D2_3:
  XOR   BX,1
  MOV   AL, byte [EBX+BSUITMN_]
  XOR   BX,1
  CMP   AL,6                        { BSUITMN(PARTNER,J)>=6 ? }
  JGE   @D4

  INC   [HCPSUB1_T10]                  { DEDUCT 1HCP FROM SINGLETON K, Q, J. }
  INC   byte [EDI+HCPPLUS_T10]         { HCPPLUS(I)=HCPPLUS(I)+1 }
  CMP   SI,8
  JNE   @D4
  ADD   byte [EDI+APT_T10],1           { CANCEL -1 FOR JACK }
  JMP   @D4

@D3:
  CMP   DH,2
  JNE   @D4
  ADD   byte [EDI+DP_T10],1            { 1 POINTS FOR DOUBLETON. }
  TEST  SI,16
  JZ    @D3_1
  DEC   [TEN9_W_T10]                   { -1 FOR TEN OF CARD. }

@D3_1:
  TEST  SI,32
  JZ    @D3_2
  DEC   [TEN9_W_T10]                   { NO COUNT FOR 9 OF CARD. }

@D3_2:
  CMP   SI,$C                       { KQ, KJ, QJ DOUBLETON ? }
  JE    @D3_2_2
  CMP   SI,$A                       { KJ DOUBLETON ? }
  JE    @D3_2_2
  CMP   SI,$6                       { KQ DOUBLETON ? }
  JNE   @D3_3

@D3_2_2:
  ADD   [QJDBLTON_T10],2
  JMP   @D3_4

@D3_3:
  CMP   SI,5
  JE    @D3_4
  CMP   SI,9
  JE    @D3_4
  TEST  SI,$C                       { Q OR J IN DOUBLETON SUIT ? }
  JZ    @D3_4                       { EXCEPTING AQ, AJ COMBINATION }
  INC   [QJDBLTON_T10]

@D3_4:
  TEST  SI,1
  JZ    @D4
  SUB   byte [EDI+APT_T10],1           { DEDUCT 1 FROM DOUBLETON ACE }

 {         *** SET STRG(I,J) *** }

@D4:
  MOV   byte [EBX+STRG_T10],0          { STRG(I,J)=0 }
  CMP   byte [EBX+LEN_T10],2           { DOUBLETON OR LONGER ? }
  JGE   @D5
  JMP   @E1

@D5:
  CMP   AH,9                        { 9HCP ? }
  JL    @D6
  MOV   byte [EBX+STRG_T10],6          { SOLID }
  CMP   byte [EBX+LEN_T10],5
  JL    @E1
  MOV   byte [EDI+GOOD5CARD_T10],1
  JMP   @E1

@D6:
  CMP   AH,7                        { 7HCP ? }
  JL    @D7
  MOV   byte [EBX+STRG_T10],5          { SEMI-SOLID. }
  CMP   byte [EBX+LEN_T10],5
  JL    @E1
  MOV   byte [EDI+GOOD5CARD_T10],1
  JMP   @E1

@D7:
  MOV   DX,SI
  AND   DL,$E                       { KQJ ? }
  XOR   DL,$E
  JNZ   @D7_1
  MOV   byte [EBX+STRG_T10],5          { SEMI-SOLID. }
  CMP   byte [EBX+LEN_T10],5
  JL    @E1
  MOV   byte [EDI+GOOD5CARD_T10],1
  JMP   @E1

@D7_1:
  MOV   DX,SI
  AND   DL,$15                      { AQ10 ? }
  XOR   DL,$15
  JZ    @D7_2
  MOV   DX,SI
  AND   DL,$19                      { AJ10 ? }
  XOR   DL,$19
  JZ    @D7_2
  MOV   DX,SI
  AND   DL,$16                      { KQ10 ? }
  XOR   DL,$16
  JNZ   @D8

@D7_2:
  MOV   byte [EBX+STRG_T10],4          { GOOD. }
  CMP   byte [EBX+LEN_T10],5
  JL    @E1
  MOV   byte [EDI+GOOD5CARD_T10],1
  JMP   @E1

@D8:
  CMP   AH,6                        { 6HCP ? }
  JGE   @D8_2
  CMP   byte [EBX+LEN_T10],3           { 3-CARD OR LONGER ? }
  JL    @D9
  CMP   AH,5                        { 5HCP ? }
  JGE   @D8_2
  MOV   DX,SI
  AND   DL,$11                      { A10x ? }
  CMP   DL,$11
  JE    @D8_2
  CMP   byte [EBX+LEN_T10],7           { 7+CARD AND Axx.. ? }
  JL    @D8_1
  CMP   DL,1
  JE    @D8_2

@D8_1:
  MOV   DX,SI
  AND   DL,$A                       { KJx ? }
  XOR   DL,$A
  JZ    @D8_2
  MOV   DX,SI
  AND   DL,$32                      { K109 ? }
  XOR   DL,$32
  JZ    @D8_2
  MOV   DX,SI
  AND   DL,$C                       { QJx ? }
  XOR   DL,$C
  JZ    @D8_2
  MOV   DX,SI
  AND   DL,$34                      { Q109 ? }
  XOR   DL,$34
  JZ    @D8_2
  CMP   byte [EBX+LEN_T10],4           { 4-CARD OR LONGER ? }
  JL    @D9
  MOV   DX,SI
  AND   DL,$38                      { J109x ? }
  XOR   DL,$38
  JNZ   @D9

@D8_2:
  MOV   byte [EBX+STRG_T10],3          { MODERATE. }
  JMP   @E1

@D9:
  CMP   AH,4                        { 4HCP ? }
  JGE   @D9_2
  MOV   DX,SI
  AND   DL,$2                       { Kx ? }
  XOR   DL,$2
  JZ    @D9_2
  CMP   byte [EBX+LEN_T10],3           { 3-CARD OR LONGER ? }
  JL    @D10
  MOV   DX,SI
  AND   DL,$14                      { Q10x ? }
  XOR   DL,$14
  JZ    @D9_2
  CMP   byte [EBX+LEN_T10],4           { 4-CARD OR LONGER ? }
  JL    @D10
  MOV   DX,SI
  AND   DL,$4                       { Qxxx ? }
  XOR   DL,$4
  JZ    @D9_2
  MOV   DX,SI
  AND   DL,$18                      { J10xx ? }
  XOR   DL,$18
  JZ    @D9_2
  MOV   DX,SI
  AND   DL,$28                      { J9xx ? }
  XOR   DL,$28
  JZ    @D9_2
  CMP   byte [EBX+LEN_T10],5           { 5-CARD OR LONGER ? }
  JL    @D10
  MOV   DX,SI
  AND   DL,$30                      { 109xxx ? }
  XOR   DL,$30
  JNZ   @D10

@D9_2:
  MOV   byte [EBX+STRG_T10],2          { SURE STOP. }
  JMP   @E1

@D10:
  CMP   AH,2                        { Qx ? }
  JGE   @D10_2
  CMP   byte [EBX+LEN_T10],3           { 3-CARD OR LONGER ? }
  JL    @E1
  CMP   AH,1                        { Jxx ? }
  JGE   @D10_2
  CMP   byte [EBX+LEN_T10],4
  JL    @E1
  MOV   DX,SI
  AND   DL,$30                      { 109xx ? }
  XOR   DL,$30
  JZ    @D10_2
  MOV   DX,SI
  AND   DL,$70                      { 108xx ? }
  XOR   DL,$50
  JNZ   @E1

@D10_2:
  MOV   byte [EBX+STRG_T10],1          { HALF STOP. }

 {         *** SET CTRLT(I,J) AND CTRLN(I,J) *** }

@E1:
  CMP   byte [EBX+LEN_T10],0           { VOID ? }
  JNE   @E2
  CMP   byte [EBX+BSUITMX_],0
  JE    @E1_2
  TEST  [R2SEED_T10],$3000             { 25% OF FREQUENCY ? }
  JNZ   @E1_2
  CMP   CL,[NSIDE_T10]                 { DO NOT COUNT VOID IF PARTNER AND NOT SURE. }
  JNE   @E2

@E1_2:
  MOV   byte [EBX+CTRLT_T10],3
  MOV   byte [EBX+CTRLN_T10],0
  JMP   @F1

@E2:
  MOV   DX,SI
  AND   DL,3                        { AK ? }
  XOR   DL,3
  JNZ   @E3
  MOV   byte [EBX+CTRLT_T10],4
  MOV   byte [EBX+CTRLN_T10],4
  JMP   @F1

@E3:
  TEST  SI,1                        { ACE ? }
  JZ    @E4
  MOV   byte [EBX+CTRLT_T10],3
  MOV   byte [EBX+CTRLN_T10],3
  JMP   @F1

@E4:
  CMP   byte [EBX+LEN_T10],1           { SINGLETON ? }
  JG    @E5
  MOV   byte [EBX+CTRLT_T10],1
  MOV   byte [EBX+CTRLN_T10],0
  JMP   @F1

@E5:
  TEST  SI,2                        { KING ? }
  JZ    @E6
  MOV   byte [EBX+CTRLT_T10],1
  MOV   byte [EBX+CTRLN_T10],1
  JMP   @F1


@E6:
  MOV   byte [EBX+CTRLT_T10],0
  MOV   byte [EBX+CTRLN_T10],0

@F1:
  CMP   [TEN9_W_T10],0
  JLE   @F1_1
  MOV   AL,[TEN9_W_T10]
  ADD   [TEN9_T10],AL

@F1_1:
  DEC   CH
  JNS   @B1

 {         ** END OF LOOP B ** }

  MOV   AL, byte [EDI+HCP_T10]
  MOV   byte [EDI+HCP_S_T10],AL        { HCP_S(I)=HCP(I) }

  CMP   CL,[NSIDE_T10]                 { DO NOT DEDUCT A POINT FROM SINGLETON K,Q,J }
  JNE   @F3                         { WHEN SLAM ZONE OR PARTNER HAS 20+HCP }
  MOV   AL, byte [EDI+HCP_T10]
  XOR   EDI,1
  MOV   AH, byte [EDI+PHCPMN_]
  ADD   AL, AH
  XOR   EDI,1
  CMP   AL,31                       { HCP(NSIDE)+PHCPMN(PARTNER)>=31 ? }
  JGE   @F2
  CMP   AH,20                       { PHCPMN(PARTNER)>=20 ? }
  JL    @F3

@F2:
  MOV   [HCPSUB1_T10],0                { HCPSUB1=0 }
  MOV   byte [EDI+HCPPLUS_T10],0       { HCPPLUS(NSIDE)=0 }

@F3:
  CMP   CL,[NSIDE_T10]                 { DO NOT COUNT APT IF NOT NSIDE. }
  JNE   @F4_7
  CMP   byte [EDI+APT_T10],3
  JLE   @F4_7
  CMP   byte [EDI+APT_T10],6
  JLE   @F4_5
  MOV   byte [EDI+APT_T10],2           { APT=2 IF ACE(0.5)+Q(-0.25)+J(-0.25)>=1.75(4 ACES) }
  JMP   @F4_8

@F4_5:
  MOV   byte [EDI+APT_T10],1           { APT=1 IF 2>ACE(0.5)+Q(-0.25)+J(-0.25)>=1 }
  JMP   @F4_8

@F4_7:
  MOV   byte [EDI+APT_T10],0           { APT=0 IF ACE(0.5)+Q(-0.25)+J(-0.25)<1 }

@F4_8:
  CMP   byte [EDI+DP_T10],1            { DP(I)=1 ? }
  JNE   @F5
  MOV   byte [EDI+DP_T10],0            { DP(I)=0 }
  JMP   @F6

@F5:
  CMP   byte [EDI+DP_T10],1            { DP(I)=<1 ? }
  JLE   @F6

  CMP   [BLEVEL_],2                 { BLEVEL=<2 ? }
  JG    @F5_2
  INC   byte [EDI+DPMINUS_T10]         { DPMINUS(I)=DPMINUS(I)+1 }

@F5_2:
  CMP   [QJDBLTON_T10],2               { KQ, KJ, QJ DOUBLETON OR 2 DOUBLETON SUITS ARE Qx OR Jx ? }
  JL    @F6
  INC   byte [EDI+DPMINUS_T10]         { DPMINUS(I)=DPMINUS(I)+1 }

@F6:
  MOV   AL,11
  CMP   [BLEVEL_],1
  JE    @F6_2
  MOV   AL,10
  CMP   [BLEVEL_],3
  JLE   @F6_2
  MOV   AL,9

@F6_2:
  CMP   [TEN9_T10],AL
  JL    @F6_2_1
  INC   byte [EDI+HCP_T10]             { HCP(I)=HCP(I)+1 IF TEN9>=ALPHA }
  INC   byte [EDI+HCP_S_T10]           { HCP_S(I)=HCP_S(I)+1 }
  MOV   byte [EDI+APT_T10],0           { APT=0 }
  JMP   @F6_3

@F6_2_1:
  DEC   AL
  CMP   [TEN9_T10],AL
  JL    @F6_2_2
  CMP   byte [EDI+GOOD5CARD_T10],1
  JNE   @F6_2_2
  INC   byte [EDI+HCP_T10]             { HCP(I)=HCP(I)+1 IF TEN9=ALPHA-1 AND GOOD 5+CARD }
  INC   byte [EDI+HCP_S_T10]           { HCP_S(I)=HCP_S(I)+1 }
  MOV   byte [EDI+APT_T10],0           { APT=0 }
  JMP   @F6_3

@F6_2_2:
  SUB   AL,4
  CMP   [TEN9_T10],AL
  JL    @F6_2_4
  INC   byte [EDI+HCPPLUS_T10]         { HCPPLUS(I)=HCPPLUS(I)+ }
  JMP   @F6_3                       {            (TEN9)/(ALPHA-5)-(TEN9)/ALPHA }

@F6_2_4:                            { /TEN9<ALPHA-5/ ************************************** }
  CMP   byte [EDI+GOOD5CARD_T10],1
  JNE   @F6_3
  CMP   byte [EDI+HCPPLUS_T10],0
  JG    @F6_3
  INC   byte [EDI+HCPPLUS_T10]         { HCPPLUS(I)=1 IF GOOD 5+CARD AND HCPPLUS(I)=0 }

@F6_3:
  MOV   AL,[HCPSUB1_T10]
  SUB   byte [EDI+HCP_T10],AL          { DEDUCT 1 HCP FROM SINGLETON K, Q, J. }
  SUB   byte [EDI+HCP_S_T10],AL
  CMP   byte [EDI+HCPPLUS_T10],2
  JL    @F6_5
  INC   byte [EDI+HCP_T10]             { HCP(I)=HCP(I)+1 IF HCPPLUS(I)>=2 }
  INC   byte [EDI+HCP_S_T10]           { HCP_S(I)=HCP_S(I)+1 IF HCPPLUS(I)>=2 }
  MOV   byte [EDI+HCPPLUS_T10],0       { HCPPLUS(I)=0                     }
  MOV   byte [EDI+APT_T10],0           { APT=0 }
  CMP   [HCPSUB1_T10],0
  JE    @F6_5
  MOV   byte [EDI+SUBKQJ_T10],1        { SUBKQJ(I)=1 IF HCPSUB1>=1 AND HCPPLUS(I)>=2 }

@F6_5:
  DEC   CL
  JNS   @A1

 {         ** END OF LOOP A ** }

 {         SET LONG SUIT POINT }

  CLD
  MOV   ESI,offset HAND_T10            { RNKR(4,4) <- HAND(4,4) }
  MOV   EDI,offset RNKR_T10
  MOV   ECX,8
  REP   MOVSD
  MOV   ESI,offset LEN_T10             { NSUITR(4,4) <- LEN(4,4) }
  MOV   EDI,offset NSUITR_T10
  MOV   ECX,4
  REP   MOVSD
  XOR   ESI,ESI
  XOR   EDI,EDI

  CALL  asm_PLYTRK

  MOV   BX,3

 {         ** LOOP D   BX = 3, 2, 1, 0 **    BX: SIDE NO. }

@G2:
  MOV   byte [EBX+LPT_T10],0           { LP(I)=0 }
  XOR   DL,DL                       { DL: ALPHA }
  MOV   SI,12

 {         ** LOOP E   SI = 12, 8, 4, 0 **    SI: SUIT NO. }

@G3:
  CMP   byte [ESI+EBX+LEN_T10],5
  JL    @G4
  JG    @G3_2
                                    { / 5-CARD / }
  CMP   byte [ESI+EBX+STRG_T10],5      { SOLID OR SEMI-SOLID SUIT ? }
  JGE   @G4
  INC   DL
  CMP   byte [ESI+EBX+STRG_T10],3      { MODERATE SUIT ? }
  JGE   @G4
  INC   DL                          { LESS STRENGTH ? }
  JMP   @G4

@G3_2:                              { / 6-CARD OR LONGER / }
  CMP   byte [ESI+EBX+STRG_T10],5      { SOLID OR SEMI-SOLID SUIT ? }
  JGE   @G4
  INC   DL
  CMP   byte [ESI+EBX+STRG_T10],4      { GOOD SUIT ? }
  JGE   @G3_3
  INC   DL
  CMP   byte [ESI+EBX+STRG_T10],3      { MODERATE SUIT ? }
  JGE   @G3_3
  INC   DL                          { LESS STRENGTH ? }

@G3_3:
  MOV   AL, byte [ESI+EBX+LEN_T10]
  XOR   BX,1
  ADD   AL, byte [ESI+EBX+BSUITMN_]
  XOR   BX,1
  CMP   AL,8
  JL    @G4

  DEC   DL                          { ALPHA=ALPHA+1 IF SURE 8-CARD FIT }
  CMP   DL,0
  JE    @G4
  CMP   AL,9
  JL    @G4
  DEC   DL                          { ALPHA=ALPHA+1 IF SURE 9+CARD FIT }

 {         ** END OF LOOP E ** }

@G4:
  SUB   SI,4
  JNS   @G3

  CMP   byte [PLYTRK_T10+EBX],8        { LESS THAN 4 PLAYING TRK ? }
  JL    @G6
  MOV   AH, byte [HCP_T10+EBX]
  ADD   AH, byte [HCP_T10+EBX]
  ADD   AH, byte [HCP_T10+EBX]
  CMP   DL,0                        { GAMMA=1 IF ALPHA=0 }
  JG    @G5
  INC   AH

@G5:
  SHR   AH,2
  MOV   AL, byte [PLYTRK_T10+EBX]
  SUB   AL,AH
  SUB   AL,DL
  JS    @G6
  SHR   AL,1
  MOV   byte [LPT_T10+EBX],AL          { LP=(PLYTRK-3*HCP/4-ALPHA)/2 }

@G6:
  CMP   byte [LPT_T10+EBX],0
  JE    @G6_2
  MOV   byte [HCPPLUS_T10+EBX],0       { HCPPLUS(I)=0 IF LPT(I)>0 }

@G6_2:
  CMP   byte [HCPPLUS_T10+EBX],0
  JNE   @G7
  CMP   byte [LPT_T10+EBX],0           { NSIDE AND LP(NSIDE)=0 AND HCPPLUS(NSIDE)=0 ? }
  JNE   @G7
  MOV   AL, byte [PLYTRK_T10+EBX]
  CMP   AL,8                        { LESS THAN 4 PLAYING TRK ? }
  JL    @G7
  SHL   AL,1
  ADD   AL, byte [PLYEXTRA_T10+EBX]    { ADD EXTRA 0.25 TRICK }
  MOV   AH, byte [HCP_T10+EBX]
  ADD   AH, byte [HCP_T10+EBX]
  ADD   AH, byte [HCP_T10+EBX]
  SHR   AH,1
  SUB   AL,AH
  SUB   AL,DL
  SUB   AL,DL
  JS    @G7
  SHR   AL,1
  CMP   AL,0
  JE    @G7
  MOV   byte [LPPLUS_T10+EBX],1        { LPPLUS(NSIDE)=1 IF (2*PLYTRK+PLYEXTRA-3*HCP/2-2*ALPHA)/2>=1 }

@G7:
  MOV   AL, byte [EBX+HCP_T10]
  ADD   AL, byte [EBX+DP_T10]

  CMP   byte [EBX+APT_T10],2
  JL    @G7_0
  MOV   byte [EBX+APT_T10],1           { APT(I)=1 IF 2+ ACE POINT (4 ACES). }
  JMP   @G7_2

@G7_0:
  CMP   byte [EBX+DP_T10],0
  JE    @G7_1
  CMP   byte [EBX+LPT_T10],0
  JG    @G7_1
  JMP   @G7_2

@G7_1:
  MOV   byte [EBX+APT_T10],0           { APT(I)=0 IF 1 ACE POINT AND (DP=0 OR LP>0) }

@G7_2:
  ADD   AL, byte [EBX+APT_T10]
  SUB   AL, byte [EBX+DPMINUS_T10]
  MOV   byte [EBX+TP_T10],AL           { TP(I)=HCP(I)+DP(I)+APT(I)-DPMINUS(I) }

  DEC   BX
  JS    @G8
  JMP   @G2

(*
@G7_4:
  XOR   BX,BX
  MOV   BL,[NSIDE_T10]
  CMP   byte [HCPPLUS_T10+EBX],0       { HCPPLUS(I)>0 ? }
  JE    @G8
  CMP   byte [EBX+GOOD5CARD_T10],1     { GOOD5CARD(I)=1 ? }
  JNE   @G8
  MOV   AL, byte [EBX+HCP_T10]
  XOR   BX,1
  ADD   AL, byte [EBX+BHCPMN_]
  XOR   BX,1
  CMP   AL,32                       { 32>=HCP(NSIDE)+BHCPMN(PSIDE)>=29 ? }
  JG    @G8
  CMP   AL,29
  JL    @G8
  MOV   AL, byte [EBX+TP_T10]
  XOR   BX,1
  ADD   AL, byte [EBX+BTPMN_]
  XOR   BX,1
  CMP   AL,32                       { 32>=TP(NSIDE)+BTPMN(PSIDE)>=30 ? }
  JG    @G8
  CMP   AL,30
  JL    @G8
  INC   byte [EBX+HCP_T10]             { HCP(NSIDE)=HCP(NSIDE)+1 }
  INC   byte [EBX+TP_T10]              { TP(NSIDE)=TP(NSIDE)+1 }
  MOV   byte [HCPPLUS_T10+EBX],0       { HCPPLUS(NSIDE)=0 ? }
*)

{ ***** ADD EXTRA POINT IF TEAMMODE=1 GAME ZONE  ***** }

@G8:
  MOV   [ADDHCP_T10],0                 { ADDHCP=0 }
  MOV   [ADDTP_T10],0                  { ADDTP=0 }
  CMP   [TEAMMODE_],0               { MATCH POINT MODE? }
  JE    @G9

  XOR   BX,BX
  MOV   BL,[NSIDE_T10]
  CMP   byte [EBX+DP_T10],3            { DP(NSIDE)=<3 ? }
  JG    @G9
  CMP   byte [EBX+HCP_T10],6           { HCP(NSIDE)>=6 ? }
  JL    @G9
  CMP   byte [EBX+HCP_T10],18          { HCP(NSIDE)<=18 ? }
  JG    @G9
                                    { SURE 9+ MAJOR FIT ? }
  MOV   AL, byte [EBX+LEN_T10+8]
  MOV   AH, byte [EBX+LEN_T10+12]
  XOR   BX,1
  ADD   AL, byte [EBX+BSUITMN_+8]
  ADD   AH, byte [EBX+BSUITMN_+12]
  CMP   AL,9
  JGE   @G9
  CMP   AH,9
  JGE   @G9

{ / 24 HCP ZONE ? / }

  XOR   BX,BX
  MOV   BL,[NSIDE_T10]
  MOV   AL, byte [HCP_T10+EBX]
  CMP   [NOPBID_],5                 { AFTER OPENER'S REBID ? }
  JL    @G8_2
  CMP   byte [LPT_T10+EBX],0
  JE    @G8_2
  INC   AL                          { ADD 1 TO HCP IF LPT(NSIDE)>0 }

@G8_2:
  XOR   BX,1
  MOV   AH, byte [PHCPMN_+EBX]
  ADD   AH,2
  CMP   AH, byte [BHCPMN_+EBX]      { BHCPMN(PARTNER)=<PHCPMN(PARTNER)+2 ? }
  JL    @G8_2_2
  ADD   AL, byte [BHCPMN_+EBX]
  CMP   AL,24                       { HCP(NSIDE)+BHCPMN(PARTNER) = 24 ? }
  JNE   @G8_2_2
  SUB   AL, byte [BHCPMN_+EBX]
  ADD   AL, byte [BTPMN_+EBX]
  CMP   AL,25                       { HCP(NSIDE)+BTPMN(PARTNER) <= 25 ? }
  JG    @G8_2_2
  JMP   @G8_3

{ / 24 TOTAL POINT ZONE WITH 5-3 OR 4-4 MAJOR FIT ? / }

@G8_2_2:
  XOR   BX,BX
  MOV   BL,[NSIDE_T10]
                                    { SURE 5-3 OR 4-4 MAJOR FIT ? }
  MOV   AL, byte [EBX+LEN_T10+8]
  MOV   AH, byte [EBX+LEN_T10+12]
  XOR   BX,1
  ADD   AL, byte [EBX+PSUITMN_+8]
  ADD   AH, byte [EBX+PSUITMN_+12]
  XOR   BX,1
  CMP   AL,8
  JGE   @G8_2_3
  CMP   AH,8
  JGE   @G8_2_4
  JMP   @G9

@G8_2_3:
  MOV   CL,2                        { CL: FIT SUIT }
  CMP   byte [EBX+LEN_T10+8],3         { 3, 4, OR 5-CARD HEART ? }
  JE    @G8_2_5
  CMP   byte [EBX+LEN_T10+8],4
  JE    @G8_2_5
  CMP   byte [EBX+LEN_T10+8],5
  JE    @G8_2_5
  JMP   @G9

@G8_2_4:
  MOV   CL,3                        { CL: FIT SUIT }
  CMP   byte [EBX+LEN_T10+12],3        { 3, 4 OR 5-CARD SPADE ? }
  JE    @G8_2_5
  CMP   byte [EBX+LEN_T10+12],4
  JE    @G8_2_5
  CMP   byte [EBX+LEN_T10+12],5
  JE    @G8_2_5
  JMP   @G9

@G8_2_5:
  XOR   BX,BX
  MOV   BL,[NSIDE_T10]
  CMP   byte [EBX+DP_T10],0            { DP(NSIDE)=0 ? }
  JNE   @G9
  CMP   BYTE [EBX+D4333_T10],0         { 4333 ? }
  JNE   @G9
  MOV   AL, byte [HCP_T10+EBX]
  CMP   [NOPBID_],5                 { AFTER OPENER'S REBID ? }
  JL    @G8_2_6
  CMP   byte [LPT_T10+EBX],0
  JE    @G8_2_6
  INC   AL                          { ADD 1 TO HCP IF LPT(NSIDE)>0 }

@G8_2_6:
  XOR   BX,1
  ADD   AL, byte [BTPMN_+EBX]
  CMP   AL,24                       { HCP(NSIDE)+BTPMN(PARTNER) = 24 ? }
  JNE   @G9
  MOV   AL, byte [BTPMN_+EBX]
  CMP   AL, byte [BTPMX_+EBX]       { BTPMN(PARTNER)<BTPMX(PARTNER) ? }
  JE    @G9
  MOV   BL,[NBID_]

@G8_2_7:
  CMP   BX,0
  JLE   @G9
  DEC   BX
  CMP   byte [EBX+BIDSEQ2_],4       { BID OF RIGHT OPPONENT ? }
  JG    @G8_2_7
  MOV   DL, byte [EBX+BIDSEQ2_]     { DL: LAST BID SUIT }
  MOV   DH, byte [EBX+BIDSEQ3_]     { DH: LAST BID LEVEL }
  CMP   DL,CL                       { LAST BID LEVEL IS 3-MAJOR TO 4-MAJOR ?}
  JGE   @G8_2_8
  CMP   DH,4
  JE    @G8_3
  JMP   @G9

@G8_2_8:
  CMP   DH,3
  JE    @G8_3
  JMP   @G9

{ / GOOD 24 HCP ==> 25 HCP (ANY VULNERABILITY) / }

@G8_3:
  MOV   BL,[NSIDE_T10]
  CMP   byte [HCPPLUS_T10+EBX],0       { HCPPLUS(NSIDE)>0 ? }
  JE    @G8_4
  INC   byte [HCP_T10+EBX]             { HCP(NSIDE)=HCP(NSIDE)+1 }
  JMP   @G8_10

@G8_4:
  CMP   [NOPBID_],5                 { AFTER OPENER'S REBID ? }
  JL    @G8_5
  CMP   byte [LPPLUS_T10+EBX],0        { LPPLUS(NSIDE)>0 ? }
  JE    @G8_5
  INC   byte [HCP_T10+EBX]             { HCP(NSIDE)=HCP(NSIDE)+1 }
  JMP   @G8_10

{ / 24 HCP (8-16 OR MORE BALANCED) ==> 25 HCP (VUL) / }
{ / 24 HCP (9-15 OR MORE BALANCED) ==> 25 HCP (NON-VUL) / }

@G8_5:
  XOR   BX,BX
(*      Deleted at 2013/5/27
  MOV   BL,[NSIDE_T10]
  XOR   BX,2                        { OPPONENTS 5+CARD SUIT ? }
  CMP   byte [EBX+BSUITMN_],5
  JGE   @G8_7
  CMP   byte [EBX+BSUITMN_+4],5
  JGE   @G8_7
  CMP   byte [EBX+BSUITMN_+8],5
  JGE   @G8_7
  CMP   byte [EBX+BSUITMN_+12],5
  JGE   @G8_7
  XOR   BX,1
  CMP   byte [EBX+BSUITMN_],5
  JGE   @G8_7
  CMP   byte [EBX+BSUITMN_+4],5
  JGE   @G8_7
  CMP   byte [EBX+BSUITMN_+8],5
  JGE   @G8_7
  CMP   byte [EBX+BSUITMN_+12],5
  JGE   @G8_7
*)
  MOV   AL,1
  CMP   [NSIDE_T10],1
  JLE   @G8_6
  MOV   AL,2                        { AL: 1=NS SIDE, 2=EW SIDE }

@G8_6:
  TEST  [VUL_],AL
  JZ    @G8_6_2
  MOV   BL,[NSIDE_T10]                 { /VUL/ }
  CMP   byte [EBX+HCP_T10],8           { HCP(NSIDE)>=8 ? }
  JL    @G8_7
  CMP   byte [EBX+HCP_T10],16          { HCP(NSIDE)<=16 ? }
  JG    @G8_7
  INC   byte [HCP_T10+EBX]             { HCP(NSIDE)=HCP(NSIDE)+1 }
  JMP   @G8_10

@G8_6_2:
  MOV   BL,[NSIDE_T10]                 { /NON-VUL/ }
  CMP   byte [EBX+HCP_T10],9          { HCP(NSIDE)>=9 ? }
  JL    @G8_7
  CMP   byte [EBX+HCP_T10],15          { HCP(NSIDE)<=15 ? }
  JG    @G8_7
  INC   byte [HCP_T10+EBX]             { HCP(NSIDE)=HCP(NSIDE)+1 }
  JMP   @G8_10

{ / 24 HCP (SURE 5-3 FIT) ==> 25 HCP (ANY VULNERABILITY) / }

@G8_7:
  XOR   BX,BX
  MOV   SI,12

@G8_8:                              { SURE 5-3 OR MORE FIT ? (EXCLUDING 4-4)}
  MOV   BL,[NSIDE_T10]
  MOV   AL, byte [EBX+ESI+LEN_T10]
  XOR   BX,1
  MOV   AH, byte [EBX+ESI+BSUITMN_]
  CMP   AL,3
  JL    @G8_9
  CMP   AH,3
  JL    @G8_9
  CMP   AL,5
  JGE   @G8_8_2
  CMP   AH,5
  JGE   @G8_8_2
  JMP   @G8_9

@G8_8_2:
  ADD   AL,AH
  CMP   AL,8
  JL    @G8_9
  MOV   BL,[NSIDE_T10]
  INC   byte [HCP_T10+EBX]             { HCP(NSIDE)=HCP(NSIDE)+1 }
  JMP   @G8_10

@G8_9:
  SUB   SI,4
  JNS   @G8_8
  JMP   @G9

{ / INCREASE TP WHEN HAVING 5-CARD MAJOR OR 3-5, 4-4 MAJOR FIT / }

@G8_10:
  MOV   [ADDHCP_T10],1                 { ADDHCP=1 }
  XOR   BX,BX
  MOV   BL,[NSIDE_T10]
  MOV   AL, byte [EBX+LEN_T10+8]       { AL: HEART LENGTH}
  MOV   AH, byte [EBX+LEN_T10+12]      { AL: SPADE LENGTH}
  CMP   AL,5                        { 5+ HEART ? }
  JGE   @G8_13
  CMP   AH,5                        { 5+ SPADE ? }
  JGE   @G8_13
  CMP   AL,3                        { 3 OR 4-CARD HEART ? }
  JL    @G8_12
  XOR   BX,1
  ADD   AL, byte [EBX+LEN_T10+8]
  CMP   AL,8                        { 8+ HEART FIT ? }
  JGE   @G8_13
  XOR   BX,1

@G8_12:
  CMP   AH,3                        { 3 OR 4-CARD SPADE ? }
  JL    @G9
  XOR   BX,1
  ADD   AH, byte [EBX+BSUITMN_+12]
  CMP   AH,8                        { 8+ SPADE FIT ? }
  JGE   @G8_13
  JMP   @G9

@G8_13:
  MOV   BL,[NSIDE_T10]
  MOV   AL, byte [TP_T10+EBX]
  XOR   BX,1
  ADD   AL, byte [BTPMN_+EBX]
  CMP   AL,24                       { TP(NSIDE)+BTPMN(PARTNER) <= 24 ? }
  JG    @G9

  MOV   BL,[NSIDE_T10]
  INC   byte [TP_T10+EBX]              { TP(NSIDE)=TP(NSIDE)+1 IF 5-3 MAJOR }
  MOV   [ADDTP_T10],1                  { ADDTP=1 }

@G9:
  POP   DI
  POP   SI
  POP   DX
  POP   CX
  POP   BX
  POP   AX
  RET

 end;
end;
