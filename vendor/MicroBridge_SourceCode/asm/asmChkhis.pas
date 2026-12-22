procedure asm_CHKHIS;

{***********************************************************************

  FUNCTION:   CHECK WHETHER GEBERATED PARTNER'S HAND FIT WITH
              BIDDING RULE HISTORY TABLE.

  INPUT:  CHKFLG_               --- 0=CALLED FROM HGENB (AUCTION STAGE)
                                    1=CALLED FROM HGENP (PLAY STAGE)
          NSIDE_                --- CURRENT BID/PLAY SIDE
          BTPMN_[0..3]          --- USE ONLY BTPMN(PARTNER)
          PHCPMN_[0..3]         --- USE ONLY PHCPMN(PARTNER)

          HAND_[0..3,0..3]      --- HAND(I,J): GENERATED CARD HOLDING OF
          (word)                               SIDE I,SUIT J.
          LEN_[0..3,0..3]       --- LEN(I,J):  GENERATED SUIT LENGTH OF
                                               SIDE I,SUIT J

          VUL_                  --- VULNERABILITY.
                                    0 = BOTH NON-VUL      1 = NS VUL
                                    2 = EW VUL            3 = BOTH VUL

          TEAMMODE_             ---  0 = Match Point Algorithm
                                     1 = IMP Algorithm
          BLEVEL_               --- BIDDING AGGRESSIVENESS: 1, 2, 3, 4

          NBID_                 --- NUMBER OF BIDS TO CHECK.

          HT_NBID_[0..15]       --- BIDDING RULE HISTORY TABLE
          HT_ADDR_[0..15] (word)
          HT_NOPBID_[0..15]
          HT_SIDE_[0..15]
          HT_SUIT_[0..15]
          HT_LEVEL_[0..15]
          HT_BSUITMN_[0..3,0..3,0..15]
          HT_DFITFLG_[0..3,0..3,0..15]
          HT_RULE_[0..19,0..3275]

  OUTPUT: FITRULE_ (word)       --- 0=HAND FITS WITH THE BIDDING HISTORY OR
                                      DOES NOT FIT WITH ANY RULES
                                    2=HAND FITS WITH OTHER BID (3RD OR LATER BID)
                                    3=HAND FITS WITH OTHER BID (2ND BID)
                                    4=HAND FITS WITH OTHER BID (1ST BID)

 *********************************************************************** }
begin
 asm
  CALL  asm_HEVAL
  MOV   [SSIDE_],3

@A2:
  MOV   AL,[NSIDE_]
  CMP   AL,[SSIDE_]
  JE    @D2
  XOR   AL,1
  CMP   [SSIDE_],AL                 { NSIDE'S PARTNER ? }
  JE    @A2_2
  CMP   [CHKFLG_],0                 { CALLED FROM HGENB ? }
  JE    @A2_2
  JMP   @D2                         { DO NOT CHECK OPPONENT'S HANDS ON PLAY STAGE }

@A2_2:
  MOV   [SLAMZONE_],0
  MOV   [SHPT_],0

  XOR   BX,BX
  MOV   [NCONTROL_],0               { CONTROL=2*NACE+NKING  EXCLUDING SINGLETON KING }
  MOV   CL,3

{ *** LOOP A    CL = 3, 2, 1, 0 *** }

@A3:
  MOV   BL,CL
  SHL   BX,2
  ADD   BL,[SSIDE_]
  SHL   BX,1
  MOV   DX, word [EBX+HAND_]
  MOV   BL,CL

  MOV   AX,DX
  AND   AX,1
  MOV   byte [EBX+ACE_],AL
  ADD   [NCONTROL_],AL
  ADD   [NCONTROL_],AL

  MOV   AX,DX
  SHR   AX,1
  AND   AX,1
  MOV   byte [EBX+KING_],AL
  CMP   DX,2                        { SINGLETON KING ? }
  JE    @A5
  ADD   [NCONTROL_],AL

@A5:
  MOV   AX,DX
  SHR   AX,2
  AND   AX,1
  MOV   byte [EBX+QUEEN_],AL
  DEC   CL
  JNS   @A3

 { *** END OF LOOP A *** }

  MOV   AL,[VUL_]
  CMP   [SSIDE_],2                  { NS SIDE ? }
  JL    @A6
  CMP   AL,0
  JE    @A6
  CMP   AL,3
  JE    @A6
  XOR   AL,3                        { 1 <==> 2 }

@A6:
  AND   AL,1
  MOV   [VL_],AL                    { VL: 0=SSIDE IS NON-VUL. }
                                    {     1=SSIDE IS VUL. }

  MOV   [FITRULE_],0
  XOR   BX,BX

{  ** LOOP B   BX = 0,..., UNTIL  HT_NBID(BX)>NBID **  BX: BID NO. }

@B1:
  MOV   AL, byte [EBX+HT_NBID_]
  CMP   AL,[NBID_]
  JG    @D2
  MOV   AL,[SSIDE_]
  CMP   AL, byte [EBX+HT_SIDE_]     { TARGET SIDE'S BID ? }
  JNE   @D1
                                    { /IGNORE 1ST OPP'S PASS IF THERE IS LATER BID TABLE/ }
  XOR   AL,1
  CMP   [NSIDE_],AL                 { NSIDE'S PARTNER ? }
  JE    @B1_4
  CMP   byte [EBX+HT_NBID_],3
  JGE   @B1_4
  CMP   byte [EBX+HT_SUIT_],7        { PASS ? }
  JNE   @B1_4
  CMP   byte [EBX+4+HT_NBID_],$7F
  JE    @B1_4
  MOV   AL,[SSIDE_]
  CMP   AL, byte [EBX+4+HT_SIDE_]    { IS THERE LATER BID TABLE? }
  JE    @D1

@B1_4:
  MOV   AL, byte [EBX+HT_NOPBID_]
  MOV   [NOPBIDS_],AL
                                    { / SET FIT9 / }
  MOV   [FIT9_],0
  XOR   AH,AH                       { AH: 2 SUIT FIT FLAG. }
  MOV   SI,12

@B2:
  PUSH  BX
  MOV   BL, byte [EBX+HT_SIDE_]
  MOV   DL, byte [ESI+EBX+LEN_]
  POP   BX
  PUSH  BX
  MOV   AL, byte [EBX+HT_SIDE_]
  XOR   AL,1
  SHL   BX,4
  ADD   BL,AL
  ADD   DL, byte [ESI+EBX+HT_BSUITMN_]
  SUB   DL, byte [ESI+EBX+HT_DFITFLG_]
  POP   BX
  SUB   DL,8
  JS    @B2_4
  SUB   DL, byte [EBX+D4333_]
  JS    @B2_1
  ADD   [FIT9_],DL                  { FIT9=max(0, LEN(NSIDE,I)+BSUITMN(PSIDE,I) }
                                    {     -D4333(NSIDE)-DFITFLG(PSIDE,I)-GAMMA) }
@B2_1:
  INC   AH
  CMP   DL,0
  JLE   @B2_4
                                    { 9+ FIT }
  PUSH  BX
  MOV   BL, byte [EBX+HT_SIDE_]
  MOV   DL, byte [ESI+EBX+LEN_]
  POP   BX
  CMP   DL,2
  JL    @B2_2
  PUSH  BX
  MOV   AL, byte [EBX+HT_SIDE_]
  XOR   AL,1
  SHL   BX,4
  ADD   BL,AL
  MOV   DL, byte [ESI+EBX+HT_BSUITMN_]
  POP   BX
  CMP   DL,2
  JL    @B2_2
  JMP   @B2_4

@B2_2:
  DEC   [FIT9_]                     { GAMMA=8 IF BOTH SIDE HAS 2+ }
                                    {      =9 OTHERSIDE           }
@B2_4:
  SUB   SI,4
  JNS   @B2
  CMP   AH,2
  JL    @B2_6
  INC   [FIT9_]                     { FIT9=FIT9+1 IF 2 SUIT FIT }

@B2_6:
  MOV   [OPRT_],$FF                 { OPRT=255 }
  XOR   CX,CX

{  ** LOOP C   CX = 0,..., UNTIL EOB IS ON **  CX: TABLE NO. }

@B3:
  CALL  @GETTBL
  PUSH  BX
  PUSH  CX
  CALL  asm_SERTBL
  POP   CX
  POP   BX
  CMP   [MAT_],3                    { FIT WITH THE RULE ? }
  JG    @B5

  MOV   AH,[MAT_]
  MOV   AL, byte [BIDTBL_+5]
  SHR   AL,5                        { AL: PRT(I) }
  CMP   [OPRT_],$FF
  JE    @B4
  CMP   [OMAT_],AH                  { OMAT>MAT(I) ? }
  JL    @B5
  JG    @B4
  CMP   AL,[OPRT_]                  { OPRT<PRT(I) ? }
  JLE   @B5

@B4:
  MOV   [OPRT_],AL                  { OPRT=PRT(I) }
  MOV   [OMAT_],AH                  { OMAT=MAT(I) }
  MOV   [OI_],CX                    { OI=I }

@B5:
  INC   CX
  MOV   AL, byte [BIDTBL_+6]
  AND   AL,1
  JNZ   @C1                         { EOB ? }
  JMP   @B3

 { *** END OF LOOP C *** }

@C1:
  CMP   [OPRT_],$FF                 { DOES NOT FIT WITH ANY RULES ? }
  JE    @D1

  MOV   CX,[OI_]
  CALL  @GETTBL                     { GET OPTIMUM BIDDING TABLE. }

  MOV   AL, byte [BIDTBL_+1]
  SHR   AL,2
  MOV   AH,AL
  SHR   AH,3
  CMP   AH, byte [EBX+HT_SUIT_]
  JNE   @E1
  CMP   AH,5
  JGE   @D1

  AND   AL,7
  CMP   AL, byte [EBX+HT_LEVEL_]
  JNE   @E1

@D1:
  INC   BX
  CMP   BX,15
  JLE   @B1

@D2:
  DEC   [SSIDE_]
  JNS   @A2
  JMP   @G1

 { *** END OF LOOP B *** }

@E1:                                { / FIT WITH OTHER BID / }
  MOV   [FITRULE_],4
  CMP   byte [EBX+HT_NBID_],3       { 1ST ROUND OF BIDDING ? }
  JLE   @G1
  DEC   [FITRULE_]
  CMP   byte [EBX+HT_NBID_],7       { 2ND ROUND OF BIDDING ? }
  JLE   @G1
  DEC   [FITRULE_]                  { 3RD ROUND OR LATER BIDDING ? }

@G1:
  RET

 {*******< GETTBL >****************************************************** }

 { FUNCTION:       SET BIDDING TABLE TO WORK AREA 'BIDTBL' }

 { INPUT:          BX:  BID NO.
                   CX:  TABLE NO. }

 { OUTPUT:         BIDTBL }

 { USED REGISTER:  AX, SI, DI }

 {*********************************************************************** }

@GETTBL:
  PUSH  CX
  XOR   ESI,ESI
  SHL   BX,1
  MOV   SI, word [EBX+HT_ADDR_]
  SHR   BX,1
  XOR   EAX,EAX
  ADD   AX,CX
  ADD   AX,CX
  SHL   CX,3
  ADD   AX,CX
  SHL   AX,1
  ADD   ESI,EAX
  ADD   ESI, offset HT_RULE_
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
  RET

 end;
end;
