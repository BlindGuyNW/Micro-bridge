procedure asm_SERBID;

{***********************************************************************

  FUNCTION:   SEARCH NEXT BID FROM BIDDING TABLE.

  INPUT:  TP_[0..3]             --- TP(I):  TOTAL POINT OF SIDE I (HCP+DP)
          HCP_[0..3]            --- HCP(I): HIGH CARD POINTS OF SIDE I.
          DP_[0..3]             --- DP(I):  DISTRIBUTIONAL POINTS OF SIDE I.
          LEN_[0..3,0..3]       --- LEN(I,J):  SUIT LENGTH OF SIDE I,SUIT J
          HAND_[0..3,0..3]      --- HAND(I,J): CARD HOLDING OF SIDE I,SUIT J.
          (word)                    ORIGINAL HAND. USE ONLY NSIDE HAND !!!
          STRG_[0..3,0..3]      --- STRG(I,J): SUIT STRENGTH OF SIDE I,SUIT J.
          PLYTRK_[0..3]         --- 2*(PLAYING TRICKS)

          TADR_ (word)
          TSEG_ (longword)

          NSIDE_                --- CURRENT BID SIDE
          LPT_[0..3]            --- LPT(I):  LONG SUIT POINT OF SIDE I
          D4333_[0..3]
          HCPPLUS_[0..3]        --- 0.5 HCP
          LPPLUS_[0..3]         --- 0.5 LP

          DFITFLG_[0..3,0..3]

          VUL_                  --- VULNERABILITY.
                                    0 = BOTH NON-VUL      1 = NS VUL
                                    2 = EW VUL            3 = BOTH VUL
          HANDO_[0..3,0..3]     --- HANDO(I,J): ORIGINAL CARD HOLDING OF
          (word)                                SIDE I,SUIT J.
          BSUITMN_[0..3,0..3]   --- HAND CONDITION DERIVED FROM BIDDING INFORMATION.
          BSUITMX_[0..3,0..3]       BSUITMN(I,J): Side I, Suit J,
          BHCPMN_[0..3]             BHCPMN(I):    Side I
          BHCPMX_[0..3]
          BTPMN_[0..3]
          BTPMX_[0..3]

          TEAMMODE_             ---  0 = Match Point Algorithm
                                     1 = IMP Algorithm
          BLEVEL_               --- BIDDING AGGRESSIVENESS: 1, 2, 3, 4
          NOPBID_               --- NUMBER OF BIDS AFTER OPENING.
          NBID_                 --- NUMBER OF BIDS.

  OUTPUT: SUIT_
          LEVEL_
          ALT_
          ST_
          STP_
          EOT_
          NXTSGN_
          NXTSEG_  (longword)
          NXTADR_  (word)
          BIDLEN_
          BIDSEG_  (longword)
          BIDADR_  (word)
          FIND_

          HT_NBID_[0..15]       --- BIDDING RULE HISTORY TABLE
          HT_ADDR_[0..15] (word)
          HT_NOPBID_[0..15]
          HT_SIDE_[0..15]
          HT_SUIT_[0..15]
          HT_LEVEL_[0..15]
          HT_BSUITMN_[0..3,0..3,0..15]
          HT_DFITFLG_[0..3,0..3,0..15]
          HT_RULE_[0..19,0..3275]

 *********************************************************************** }
begin
 asm
  PUSH  AX
  PUSH  BX
  PUSH  CX
  PUSH  DX
  PUSH  SI
  PUSH  DI
  PUSH  ES

  MOV   [LSIDE_],4                  { SET LSIDE=4 (BEFORE OPENING BID. }
  MOV   [OVTKOUT_],0                { 1=DIRECT TAKEOUT DOUBLE BY NSIDE }
  XOR   CL,CL                       { CL: 0=NOT OPEN YET           }
  XOR   SI,SI                       {     1=JUST AFTER OPENING BID }
                                    {     2=RESPONSE OR LATER BID  }

 {         ***  SI = 0, 1, ..., NBID-1  ***  SET LSIDE, LSUIT, LLEVEL. }

@INIT1:
  MOV   AL, byte [BIDSEQ2_+ESI]
  CMP   AL,5
  JGE   @INIT1_4
  CMP   CL,0                        { NOT OPENING YET ? }
  JNE   @INIT1_1
  MOV   CL,1
  JMP   @INIT1_2

@INIT1_1:
  MOV   CL,2

@INIT1_2:
  MOV   AH, byte [BIDSEQ1_+ESI]
  MOV   BL, byte [BIDSEQ3_+ESI]
  MOV   [LSIDE_],AH                 { SET LSIDE. }
  MOV   [LSUIT_],AL                 { SET LSUIT. }
  MOV   [LLEVEL_],BL                { SET LLEVEL. }
  MOV   [DBL_],0                    { RESET DBL. }
  JMP   @INIT1_8

@INIT1_4:
  CMP   AL,7                        { PASS ? }
  JNE   @INIT1_5
  CMP   CL,0
  JE    @INIT1_8
  MOV   CL,2
  JMP   @INIT1_8

@INIT1_5:
  CMP   AL,6                        { REDOUBLE ? }
  JE    @INIT1_7
                                    { / DOUBLE CASE / }
  MOV   [DBL_],1                    { DBL = double. }
  CMP   CL,1
  JNE   @INIT1_6
  MOV   AH, byte [BIDSEQ1_+ESI]
  CMP   AH,[NSIDE_]
  JNE   @INIT1_6
  MOV   [OVTKOUT_],1                { OVTKOUT=1 WHEN NSIDE CALLS DIRECT TAKEOUT DOUBLE }

@INIT1_6:
  MOV   CL,2
  JMP   @INIT1_8

@INIT1_7:
  MOV   [DBL_],2                    { DBL = redouble. }
  MOV   CL,2

@INIT1_8:
  INC   SI
  XOR   AX,AX
  MOV   AL,[NBID_]
  CMP   SI,AX
  JL    @INIT1

 {         ***  END OF LOOP *** }

  MOV   AL,[NSIDE_]
  XOR   AL,1
  MOV   [PSIDE_],AL                 { PSIDE: PARTNER SIDE }

  MOV   [FIT9_],0
  MOV   [FIT8_],0
  XOR   AH,AH                       { AH: 2 SUIT FIT FLAG. }
  MOV   SI,12

@INIT2:
  XOR   BX,BX
  MOV   BL,[NSIDE_]
  MOV   DL, byte [ESI+EBX+LEN_]
  MOV   BL,[PSIDE_]
  ADD   DL, byte [ESI+EBX+BSUITMN_]
  SUB   DL, byte [ESI+EBX+DFITFLG_]
  SUB   DL,8
  JS    @INIT2_4
  MOV   BL,[NSIDE_]
  SUB   DL, byte [EBX+D4333_]
  JS    @INIT2_2
  ADD   [FIT9_],DL                  { FIT9=max(0, LEN(NSIDE,I)+BSUITMN(PSIDE,I) }
                                    {     -D4333(NSIDE)-DFITFLG(PSIDE,I)-GAMMA) }
@INIT2_2:
  MOV   [FIT8_],1
  INC   AH
  CMP   DL,0
  JLE   @INIT2_4
                                    { / 9+CARD FIT / }
  MOV   BL,[NSIDE_]
  CMP   byte [ESI+EBX+LEN_],2
  JL    @INIT2_3
  MOV   BL,[PSIDE_]
  CMP   byte [ESI+EBX+BSUITMN_],2
  JL    @INIT2_3
  JMP   @INIT2_4

@INIT2_3:
  DEC   [FIT9_]                      { GAMMA=8 IF BOTH SIDE HAS 2+ }
                                     {      =9 OTHERSIDE           }
@INIT2_4:
  SUB   SI,4
  JNS   @INIT2
  CMP   AH,2
  JL    @INIT3
  INC   [FIT9_]                     { FIT9=FIT9+1 IF 2 SUIT FIT }

 {                                 /SET SLAMZONE/ }
@INIT3:
  MOV   [SLAMZONE_],0
  XOR   BX,BX
  MOV   BL,[NSIDE_]
  CMP   byte [EBX+PLYTRK_],20       { 10+ PLAYING TRICKS ? }
  JL    @INIT3_1
  MOV   [SLAMZONE_],2
  JMP   @INIT4

@INIT3_1:
  CMP   [FIT8_],1
  JE    @INIT3_4
                                    { / NO 8-CARD FIT / }
  MOV   BL,[PSIDE_]
  MOV   AL, byte [EBX+BHCPMN_]
  MOV   DL, byte [EBX+BTPMN_]
  SUB   DL, byte [EBX+BHCPMN_]
  MOV   BL,[NSIDE_]
  ADD   AL, byte [EBX+HCP_]
  MOV   DH, byte [EBX+TP_]
  SUB   DH, byte [EBX+HCP_]
  CMP   DL,DH
  JGE   @INIT3_2
  MOV   DL,DH

@INIT3_2:
  ADD   AL, byte [EBX+LPT_]         { POINT=BHCPMN(PSIDE)+HCP(NSIDE)+LPT(NSIDE)+ }
  ADD   AL,DL                       {       max(BTPMN(PSIDE)-BHCPMN(PSIDE),TP(NSIDE)-HCP(NSIDE) }
  JMP   @INIT3_6

@INIT3_4:                           { / 8+CARD FIT / }
  MOV   BL,[PSIDE_]
  MOV   AL, byte [EBX+BTPMN_]
  MOV   BL,[NSIDE_]
  ADD   AL, byte [EBX+TP_]
  ADD   AL, byte [EBX+LPT_]
  ADD   AL,[FIT9_]                  { POINT=BTPMN(PSIDE)+TP(NSIDE)+LPT(NSIDE)+FIT9 }

@INIT3_6:
  CMP   AL,29
  JL    @INIT4
  MOV   [SLAMZONE_],1               {SLAMZONE=1 IF TOTAL POINT=29}
  CMP   AL,30
  JL    @INIT4
  MOV   [SLAMZONE_],2               {SLAMZONE=2 IF TOTAL POINT>=30}

 {                                 /SET ACE, KING, AND QUEEN/ }
@INIT4:
  XOR   BX,BX
  MOV   [NACE_],0                   { NACE=0, NKING=0, NCONTROL=0 }
  MOV   [NKING_],0                  { CONTROL=2*NACE+NKING        }
  MOV   [NCONTROL_],0               {         EXCLUDING SINGLETON KING }
  MOV   CL,3

 {         *** CL = 3, 2, 1, 0 *** }

@INIT5:
  MOV   BL,CL
  SHL   BX,2
  ADD   BL,[NSIDE_]
  SHL   BX,1
  MOV   DX, word [EBX+HANDO_]
  MOV   BL,CL

  MOV   AX,DX
  AND   AX,1
  ADD   [NACE_],AL
  MOV   byte [EBX+ACE_],AL
  ADD   [NCONTROL_],AL
  ADD   [NCONTROL_],AL

  MOV   AX,DX
  SHR   AX,1
  AND   AX,1
  ADD   [NKING_],AL
  MOV   byte [EBX+KING_],AL
  CMP   DX,2                        { SINGLETON KING ? }
  JE    @INIT5_1
  ADD   [NCONTROL_],AL

@INIT5_1:
  MOV   AX,DX
  SHR   AX,2
  AND   AX,1
  MOV   byte [EBX+QUEEN_],AL
  DEC   CL
  JNS   @INIT5

 {         *** END OF LOOP *** }

  MOV   AL,[VUL_]
  CMP   [NSIDE_],2                  { NS SIDE ? }
  JL    @INIT6
  CMP   AL,0
  JE    @INIT6
  CMP   AL,3
  JE    @INIT6
  XOR   AL,3                        { 1 <==> 2 }

@INIT6:
  AND   AL,1
  MOV   [VL_],AL                    { VL: 0=NSIDE IS NON-VUL. }
                                    {     1=NSIDE IS VUL. }
  MOV   [TSUIT_],4

  CLD
  MOV   ECX,8
  MOV   ESI, offset HANDO_
  MOV   EDI, offset HAND_           { HAND(4,4)=HANDO(4,4) }
  REP   MOVSD
  XOR   ESI,ESI
  XOR   EDI,EDI
  CALL  asm_SHEVAL                  { SHORT SUIT EVALUATION }

  MOV   AL,[NSIDE_]
  MOV   [SSIDE_],AL                 { SSIDE=NSIDE (SET SEARCH SIDE) }
  MOV   AL,[NOPBID_]
  MOV   [NOPBIDS_],AL               { NOPBIDS=NOPBID }
  MOV   [DBLDEF_],0                 { DBLDEF=0 }
  MOV   [OMAT_],$FF                 { OMAT=255 }
  MOV   CX,1

 {         ** LOOP A   CX = 1,..., UNTIL EOB IS ON **  CX: TABLE NO. }

@A0:
  CALL  @GETTBL

  MOV   AL, byte [BIDTBL_+1]        { SKIP IF DOUBLE AFTER DOUBLE (OR REDOUBLE) }
  SHR   AL,5
  CMP   AL,5                        { DOUBLE ? }
  JNE   @B1
  MOV   [DBLDEF_],1                 { DBLDEF=1 }
  CMP   [DBL_],0
  JE    @B1
  JMP   @D2

@B1:
  PUSH  CX
  CALL  asm_SERTBL
  POP   CX

  MOV   AL, byte [BIDTBL_+5]
  SHR   AL,5                        { AL: PRT(I) }
  MOV   DL,[MAT_]
  CMP   DL,[OMAT_]                  { MAT-OMAT ? }
  JA    @D2
  JB    @C3

  CMP   AL,[OPRT_]                  { OPRT<PRT(I) ? }
  JLE   @D2

@C3:
  MOV   [OMAT_],DL                  { OMAT=MAT }
  MOV   [OPRT_],AL                  { OPRT=PRT(I) }
  MOV   [OI_],CX                    { OI=I }

@D2:
  INC   CX
  MOV   AL, byte [BIDTBL_+6]
  AND   AL,1
  JNZ   @D3                         { EOB ? }
  JMP   @A0

 {         *** END OF LOOP A *** }

@D3:
  MOV   CX,[OI_]
  CALL  @GETTBL                     { GET OPTIMUM BIDDING TABLE. }

  CMP   [OMAT_],0                   { OMAT=0 ? }
  JE    @D3_8
  CMP   [SLAMZONE_],2
  JNE   @D3_5


  MOV   AL, byte [BIDTBL_+6]        { NON FORCING GAME BID (OR PASS) ? }
  SHR   AL,3
  AND   AL,3
  CMP   AL,1                        { FORCING ? }
  JE    @D3_5

  MOV   AL, byte [BIDTBL_+1]        { GAME BID (OR PASS) ? }
  SHR   AL,2
  MOV   AH,AL
  AND   AL,7                        { AL: LEVEL }
  SHR   AH,3                        { AH: SUIT  }
  CMP   AH,7
  JE    @D3_6
  CMP   AH,2
  JL    @D3_3
  CMP   AH,4
  JG    @D3_5
  JL    @D3_2
                                    { NOTRUMP }
  CMP   AL,3
  JL    @D3_5
  JMP   @D3_6
                                    { MAJOR }
@D3_2:
  CMP   AL,4
  JL    @D3_5
  JMP   @D3_6
                                    { MINOR }
@D3_3:
  CMP   AL,5
  JL    @D3_5
  JMP   @D3_6

@D3_5:
  CMP   [OMAT_],3                   { OMAT=<3 AND SLAMZONE<>2 ? }
  JBE   @D3_8
  MOV   [FIND_],1                   { FIND=1 }
  JMP   @G1

@D3_6:
  CMP   [OMAT_],1                   { OMAT=<1 AND SLAMZONE=2 AND NON FORCING GAME BID ? }
  JBE   @D3_8
  MOV   [FIND_],1                   { FIND=1 }
  JMP   @G1

@D3_8:                              { / BID TABLE WAS FOUND / }
  MOV   AL, byte [BIDTBL_+1]
  SHR   AL,5
  CMP   AL,7                        { FOUND BID IS PASS ? }
  JNE   @D3_10
                                    { / CHECK IF EXTREMELY UNBALANCED HAND IS PASSED / }
  CMP   [NOPBID_],2
  JLE   @D3_10                      { BEFORE RESPONDER'S 1ST BID ? }
  MOV   CL,[NSIDE_]
  MOV   CH,[LSIDE_]
  SHR   CL,1
  SHR   CH,1
  CMP   CL,CH                       { OPPONENT'S BID (COMPETITIVE POSITION) ? }
  JE    @D3_10
  CMP   [LLEVEL_],4                 { LLEVEL=<4 ? }
  JG    @D3_10

  XOR   BX,BX
  MOV   BL,[PSIDE_]
  MOV   CL, byte [EBX+BTPMN_]
  MOV   BL,[NSIDE_]
  ADD   CL, byte [EBX+TP_]
  ADD   CL, byte [EBX+LPT_]
  ADD   CL,[FIT9_]
  ADD   CL,[SHPT_]
  CMP   CL,28                       { BTPMN(PSIDE)+TP(NSIDE)+LPT(NSIDE)+FIT9+SHPT>=28 ? }
  JL    @D3_10
  MOV   CL,3

 {         *** LOOP A1  CL = 3, 2, 1, 0 (SUIT NO.) }

@D3_8_4:
  CMP   [DBLDEF_],0                 { DOUBLE IS NOT DEFINED IN THE TABLE ? }
  JE    @D3_8_5
  MOV   BL,CL
  SHL   BX,2
  ADD   BL,[LSIDE_]                  { OPPONENT'S REAL SUIT ? }
  CMP   byte [EBX+PSUITMN_],4
  JGE   @D3_8_6
  XOR   BX,1
  CMP   byte [EBX+PSUITMN_],4
  JGE   @D3_8_6

@D3_8_5:
  MOV   BL,CL
  SHL   BX,2
  ADD   BL,[NSIDE_]
  CMP   byte [EBX+LEN_],7            { LEN(NSIDE,I)>=7 ? }
  JGE   @D3_9
  MOV   AL, byte [EBX+LEN_]
  XOR   BX,1
  ADD   AL, byte [EBX+PSUITMN_]
  CMP   AL,8                         { SURE FIT ? }
  JGE   @D3_9

@D3_8_6:
  DEC   CL
  JNS   @D3_8_4
  JMP   @D3_10

 {         *** END OF LOOP A1 *** }

@D3_9:
  MOV   [FIND_],1                   { FIND=1 IF EXTREMELY UNBALANCED HAND IS PASSED }
  JMP   @G1

@D3_10:
  MOV   [FIND_],0                   { FIND=0 }
  MOV   AL, byte [BIDTBL_+1]
  SHR   AL,2
  MOV   AH,AL
  AND   AL,7
  MOV   [LEVEL_],AL
  SHR   AH,3
  MOV   [SUIT_],AH

  MOV   AL, byte [BIDTBL_+7]
  XOR   AH,AH
  MOV   [ALT_],AX

  MOV   AX, word [BIDTBL_+4]
  SHR   AH,2
  AND   AH,3
  MOV   [EOT_],AH

  MOV   AX, word [BIDTBL_+18]
  AND   AX,$7FF
  MOV   BX,AX
  SHL   AX,3
  ADD   AX,BX
  ADD   AX,BX
  SHL   AX,1
  MOV   [NXTADR_],AX
  MOV   AL, byte [BIDTBL_+17]
  SHR   AL,2
  MOV   [NXTSGN_],AL

  MOV   EAX,[SEGBID_]
  MOV   [NXTSEG_],EAX

  MOV   AL, byte [BIDTBL_+6]
  SHR   AL,3
  AND   AL,3
  MOV   [ST_],AL

  MOV   AL, byte [BIDTBL_+6]
  SHR   AL,1
  AND   AL,1
  MOV   [STP_],AL

 {         *** SET BIDLEN, BIDSEG, BIDADR *** }

  MOV   EAX,[TSEG_]
  MOV   [BIDSEG_],EAX

  MOV   AL, byte [BIDTBL_+1]
  SHR   AL,2                        { AL: SUIT, LEVEL }

  MOV   CX,[OI_]

 {         *** LOOP B  CX = OI-1, ..., 1 }

@E1:
  DEC   CX
  JZ    @E2
  CALL  @GETTBL
  MOV   AH, byte [BIDTBL_+1]
  SHR   AH,2
  CMP   AH,AL                       { SAME BID ? }
  JE    @E1

 {         *** END OF LOOP B *** }

@E2:
  MOV   BX,CX
  SHL   BX,3
  ADD   BX,CX
  ADD   BX,CX
  SHL   BX,1
  ADD   BX,[TADR_]
  MOV   [BIDADR_],BX
  XOR   DL,DL
  INC   CX
  CALL  @GETTBL

 {         *** LOOP C  CX = CX+1, ..., UNTIL EOB IS ON *** }

@E3:
  INC   DL
  MOV   AH, byte [BIDTBL_+6]
  AND   AH,1
  JNZ   @E4
  INC   CX
  CALL  @GETTBL
  MOV   AH, byte [BIDTBL_+1]
  SHR   AH,2
  CMP   AH,AL                       { SAME BID ? }
  JE    @E3

@E4:
  MOV   [BIDLEN_],DL

  CALL  asm_SAVTBL                  { SAVE TO BIDDING RULE HISTORY TABLE }

@G1:
  POP   ES
  POP   DI
  POP   SI
  POP   DX
  POP   CX
  POP   BX
  POP   AX
  RET

 {*******< GETTBL >****************************************************** }

 { FUNCTION:       SET BIDDING TABLE TO WORK AREA 'BIDTBL' }

 { INPUT:          CX:  TABLE NO. }
 {                 TADR, TSEG }

 { OUTPUT:         BIDTBL }

 { USED REGISTER:  SI, DI }

 {*********************************************************************** }

@GETTBL:
  PUSH  AX
  PUSH  CX
  XOR   ESI,ESI
  MOV   SI,[TADR_]
  ADD   ESI,[TSEG_]
  XOR   EAX,EAX
  MOV   AX,CX
  MOV   ECX,EAX                   { CLEAR UPPER 16-BIT OF ECX }
  DEC   CX
  MOV   AX,CX
  SHL   CX,3
  ADD   CX,AX
  ADD   CX,AX
  SHL   CX,1
  ADD   ESI,ECX
  MOV   EDI, offset BIDTBL_
  CLD
  MOVSD                             { COPY BIDDING TABLE TO WORK AREA. }
  MOVSD
  MOVSD
  MOVSD
  MOVSD

  XOR   ESI,ESI
  XOR   EDI,EDI
  POP   CX
  POP   AX
  RET

 end;
end;
