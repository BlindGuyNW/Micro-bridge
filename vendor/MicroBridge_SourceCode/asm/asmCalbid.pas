procedure asm_CALBID;

{***********************************************************************

  FUNCTION:  CALCULATE  NEXT BID.

  INPUT:  TP_[0..3]             --- TP(I):  TOTAL POINT OF SIDE I (HCP+DP+APT)
          HCP_[0..3]            --- HCP(I): HIGH CARD POINTS OF SIDE I.
          HCP_S_[0..3]          --- HCP(I): SIMPLE HIGH CARD POINTS OF SIDE I.
          DP_[0..3]             --- DP(I):  DISTRIBUTIONAL POINTS OF SIDE I.
          LEN_[0..3,0..3]       --- LEN(I,J):  SUIT LENGTH OF SIDE I,SUIT J
          STRG_[0..3,0..3]      --- STRG(I,J): SUIT STRENGTH OF SIDE I,SUIT J.
          CTRLT_[0..3,0..3]     --- CTRLT(I,J):SUIT CONTROL OF SIDE I,
                                               SUIT J.(SUIT CONTRACT)
          CTRLN_[0..3,0..3]     --- CTRLN(I,J):SUIT CONTROL OF SIDE I,
                                               SUIT J.(NOTRUMP CONTRACT)
          PLYTRK_[0..3]         --- 2*(PLAYING TRICKS)

          NSIDE_                --- CURRENT BID SIDE
          NBID_
          BIDSEQ1_[0..51]
          BIDSEQ2_[0..51]
          BIDSEQ3_[0..51]

          LPT_[0..3]            --- LPT(I):  LONG SUIT POINT OF SIDE I

          D4333_[0..3]
          DFITFLG_[0..3,0..3]
          LIMRAISE_
          NOTSURE_
          ST_
          STP_
          EOT_

          VUL_                  --- VULNERABILITY.
                                    0 = BOTH NON-VUL      1 = NS VUL
                                    2 = EW VUL            3 = BOTH VUL
          HAND_[0..3,0..3]      --- HAND(I,J): GENERATED CARD HOLDING OF
          (word)                               SIDE I,SUIT J.
          BSUITMN_[0..3,0..3]   --- HAND CONDITION DERIVED FROM BIDDING INFORMATION.
          BSUITMX_[0..3,0..3]       BSUITMN(I,J): Side I, Suit J,
          BHCPMN_[0..3]             BHCPMN(I):    Side I
          BHCPMX_[0..3]
          BTPMN_[0..3]
          BTPMX_[0..3]

          PSUITMN_[0..3,0..3]   --- HAND CONDITION FOR PLAY STAGE
          PHCPMN_[0..3]

          TEAMMODE_             --- 0 = Match Point Algorithm
          BLEVEL_               --- BIDDING AGGRESSIVENESS: 1, 2, 3, 4

          DBFCT_[0..3,0..3]     --- DBFCT(I,J): FACTER FOR DOUBLE SUIT CONTRACT
                                             I: NUMBER OF CARDS IN OPPONENT'S SUIT.

          DOWNTB_[0..3,0..3]    --- DOWNTB(I,J): BOADER LINE DOWN TRICKS BY DOUBLED
                                              I: BIDDING LEVEL.
                                              J: VULNERABILITY.

          DBLVL_[0..6]          --- DBLVL(I)+3: POINTS FOR DOUBLE I+1 LEVEL BIDS.
          LEVTBL1_[0..7]        --- LEVTBL1(I): MINIMUM POINTS FOR
                                                LEVEL I SUIT CONTRACT.
          LEVTBL2_[0..7]        --- LEVTBL2(I): MINIMUM POINTS FOR
                                                LEVEL I NOTRUMP CONTRACT.

          SUBKQJ_[0..3]         --- 0 IF REDUCES 1HCP FROM SINGLETON K,Q,J
                                    1 IF DOES NOT REDUCE 1HCP FROM SINGLETON K,Q,J
                                      BECAUSE HAND CONTAINS GOOD 10 AND 9.
          ADDHCP_               --- 1 IF INCREASES 1HCP BECAUSE OF GAME ZONE
                                      (TOTAL 24 POINTS)
                                    0 OTHERWISE

          BWTYPE_               --- 0=Simple Blackwood throughout
                                    1=Roman Key Card Blackwood If there is an agreed trump suit.
                                      Simple Blackwood if there has been no agreement.
                                    2=Roman Key Card Blackwood throughout
          RKCBTYPE_             --- 0=0314 TYPE
                                --- 1=1430 TYPE

  OUTPUT: SUIT_
          LEVEL_
          F4NT_
          F5NT_
          GERBER_
          ARTIF_
          FQASK_
          AGSUIT_               --- SET WHEN RESPONSE TO RKCB 4NT IS DONE
          OPPSUIT_
          TKDOUBLE_             --- 1=TAKEOUT DOUBLE IS CHOSEN
          SUIT2_                ---2ND CHOICE WHEN PENALTY DOUBLE (SUIT=5 AND TKDOUBLE=0)
          LEVEL2_
          LLEVEL_
          LSUIT_
          LSIDE_

 *********************************************************************** }

begin
 asm

  PUSH  AX
  PUSH  BX
  PUSH  CX
  PUSH  DX
  PUSH  SI
  PUSH  DI

  CALL  asm_BSEQINFO

  MOV   [NOTCHNG_],0
  MOV   [RL_],0
  MOV   [ML2_],0
  MOV   [LEVEL_],0
  MOV   [LEVEL2_],0
  MOV   [ARTIF_],0
  MOV   [MLADJ_],0
  MOV   [TSUIT2_],$FF
  MOV   [TSUIT_2ND_],$FF

 {                                 /SET NUMBER OF ACE AND KING/ }
@A16_5:
  XOR   BX,BX
  MOV   [NACE_],0
  MOV   [NKING_],0
  MOV   [TOTACE_],0
  MOV   [TOTKING_],0
  MOV   CL,3

 {         *** CL = 3, 2, 1, 0 *** }

@A17:
  MOV   BL,CL
  SHL   BX,2
  MOV   SI,BX
  ADD   BL,[NSIDE_]
  SHL   BX,1
  MOV   DX, word [EBX+HAND_]
  MOV   AX,DX
  AND   DX,1
  ADD   [NACE_],DL
  ADD   [TOTACE_],DL
  AND   AX,2
  ADD   [NKING_],AL
  ADD   [TOTKING_],AL

  MOV   BL,[PSIDE_]
  ADD   BX,SI
  SHL   BX,1
  MOV   DX, word [EBX+HAND_]
  MOV   AX,DX
  AND   DX,1
  ADD   [TOTACE_],DL
  AND   AX,2
  ADD   [TOTKING_],AL
  DEC   CL
  JNS   @A17

 {         *** END OF LOOP *** }

  SHR   [NKING_],1
  SHR   [TOTKING_],1

  MOV   BX,12                       { SET LNGSUIT. }
  ADD   BL,[NSIDE_]                 {               BX: POINTER TO LEN(I,J) }
  MOV   SI,BX                       { SI: POINTER TO LEN(I,J) }
  MOV   BX,3                        { BX = 3, 2, 1, 0 }

@A18:
  CMP   byte [OPPSUIT_+EBX],1       { OPPONENT'S BID SUIT ? }
  JE    @A19
  CMP   byte [LEN_+ESI],5           { 5-CARD OR LONGER SUIT ? }
  JGE   @A20

@A19:
  SUB   SI,4
  DEC   BX
  JNS   @A18
  MOV   [LNGSUIT_],4                { NO 5-CARD SUIT. }
  JMP   @B0

@A20:
  MOV   [LNGSUIT_],BL

 {         ****** CHECK ESCAPE TO 5NT BID (5 LEVEL NEW SUIT) ***** }

@B0:
  CMP   [F4NT_],3
  JNE   @B0_2
  CMP   [LLEVEL_],5
  JNE   @B0_2
  MOV   AL,[LSIDE_]
  CMP   AL,[PSIDE_]                 { PARTNER'S BID ? }
  JNE   @B0_2
                                    { / QUEEN ASKING ? (RKCB) / }
  CMP   [FQASK_],3
  JE    @B0_0_2
  CMP   [FQASK_],4
  JE    @B0_0_2
  JMP   @B0_1_1

@B0_0_2:
  XOR   BX,BX
  MOV   BL,[AGSUIT_]
  SHL   BX,2
  ADD   BL,[NSIDE_]
  SHL   BX,1
  TEST  word [EBX+HAND_],4
  JNZ   @B0_0_4
  SHR   BX,1
  MOV   AL, byte [EBX+LEN_]
  CMP   AL,9                        { 9+ TRUMP IN MY HAND ? }
  JGE   @B0_0_4
  XOR   BX,1
  ADD   AL, byte [EBX+BSUITMN_]
  CMP   AL,10                       { 10+ TRUMP ? }
  JGE   @B0_0_4
                                     { NO QUEEN }
  MOV   BL,[LSUIT_]
  INC   BL                           { 1 STEP RESPONSE }
  MOV   [SUIT_],BL
  MOV   [LEVEL_],5
  MOV   [ARTIF_],3
  JMP   @RET

@B0_0_4:                             { QUEEN OR 10+TRUMP EXISTS }
  MOV   BL,[LSUIT_]
  ADD   BL,2                         { 2 STEP RESPONSE }
  MOV   [SUIT_],BL
  MOV   [LEVEL_],5
  MOV   [ARTIF_],3
  JMP   @RET

@B0_1_1:                             { / ESCAPE TO 5NT ? / }
  MOV   BL,[LSUIT_]
  CMP   BL,4
  JE    @B0_2
  CMP   [FQASK_],5
  JE    @B0_2
  CMP   [FQASK_],6
  JE    @B0_2

  XOR   BH,BH
  SHL   BX,2
  ADD   BL,[NSIDE_]
  CMP   byte [EBX+BSUITMN_],3       { REAL SUIT }
  JGE   @B0_1_2
  SUB   BL,[NSIDE_]
  ADD   BL,[PSIDE_]
  CMP   byte [EBX+BSUITMN_],3       { REAL SUIT }
  JGE   @B0_1_2
                                    { ESCAPE TO 5NT }
  MOV   BL,[NSIDE_]
  MOV   AL, byte [EBX+HCP_]
  ADD   AL,2
  CMP   AL, byte [EBX+BHCPMN_]      { HCP(NSIDE)<BHCPMN(NSIDE)-2 ? }
  JGE   @B0_1_1D

  MOV   BL,[NSIDE_]
  MOV   DI,12
                                    { IS THERE A VOID SUIT ? }
@B0_1_1A:
  CMP   byte [EBX+EDI+LEN_],0
  JE    @B0_2
  SUB   DI,4
  JNS   @B0_1_1A

@B0_1_1D:
  MOV   [LEVEL_],5                  { 5NT }
  MOV   [SUIT_],4
  JMP   @RET

{          ***** VOID SHOWING AFTER BLACKWOOD ****** }

@B0_1_2:
  CMP   [NACE_],1
  JL    @PASS
  XOR   BX,BX
  MOV   BL,[NSIDE_]
  MOV   DI,12

 {         *** DI = 12, 8, 4, 0 *** }

@B0_1_3:
  CMP   byte [EBX+EDI+LEN_],0
  JE    @B0_1_4
  SUB   DI,4
  JNS   @B0_1_3
  JMP   @PASS

@B0_1_4:
  CMP   byte [EBX+EDI+BSUITMX_],0   { KNOWN VOID ? }
  JE    @PASS
  MOV   BL,[PSIDE_]
  CMP   byte [EBX+EDI+BSUITMN_],3   { PARTNER'S REAL SUIT ? }
  JG    @PASS
  MOV   AL,[LSUIT_]
  MOV   [SUIT_],AL
  MOV   [LEVEL_],6                  { RAISE TO 6 }
  JMP   @RET


 {         ****** CHECK SLAM LEVEL FIT ****** }

@B0_2:
  MOV   CL,3                        { CL: SUIT NO. }
  MOV   CH,[NSIDE_]
  SHR   CH,1
  SHL   CH,1                        { CH: 0 = NS SIDE,  2 = EW SIDE }

 {         ***  LOOP B  CL = 3, 2, 1, 0  *** }

@B0_3:
  XOR   BX,BX
  MOV   BL,CL
  SHL   BX,2
  ADD   BL,CH
  MOV   SI,BX
  MOV   AL, byte [LEN_+ESI]
  MOV   AH, byte [STRG_+ESI]
  MOV   DL, byte [CTRLT_+ESI]
  MOV   DH, byte [CTRLN_+ESI]
  MOV   BL,AL
  MOV   BH,AH

  INC   SI
  ADD   AL, byte [LEN_+ESI]
  ADD   AH, byte [STRG_+ESI]
  ADD   DL, byte [CTRLT_+ESI]
  ADD   DH, byte [CTRLN_+ESI]
  CMP   BL, byte [LEN_+ESI]
  JGE   @B0_4
  MOV   BL, byte [LEN_+ESI]

@B0_4:
  CMP   BH, byte [STRG_+ESI]
  JGE   @B0_6
  MOV   BH, byte [STRG_+ESI]

@B0_6:
  MOV   SI,CX
  AND   SI,$FF
  MOV   byte [TOTLEN_+ESI],AL       { TOTLEN(I)=LEN(NSIDE,I)+ }
 {                                            LEN(NSIDE'S PARTNER,I) }
  MOV   byte [TOTSTRG_+ESI],AH      { TOTSTRG(I) }
  MOV   byte [TOTCTT_+ESI],DL       { TOTCTT(I) }
  MOV   byte [TOTCTN_+ESI],DH       { TOTCTN(I) }
  MOV   byte [MAXLEN_+ESI],BL       { MAXLEN(I) }
  MOV   byte [MAXSTRG_+ESI],BH      { MAXSTRG(I) }
  DEC   CL
  JNS   @B0_3

 {         ***  END OF LOOP B  *** }

  MOV   [FIT8_],4                   { FIT8=4 }
  MOV   [ML2_],0                    { ML2=0 }
  CMP   [LLEVEL_],4                 { LLEVEL>=4 }
  JGE   @B0_8
  JMP   @B0_A

@B0_8:
  MOV   BX,3

 {         ***  LOOP C  BX = 3, 2, 1, 0  (TSUIT)  *** }

@B0_9:
  MOV   [TSUIT_],BL
  CMP   byte [TOTLEN_+EBX],8        { 8-CARD OR LONGER FIT ? }
  JGE   @B0_10
  JMP   @B0_30

@B0_10:
  PUSH  BX
  CALL  asm_BIDLEV
  POP   BX
  CALL  @SETFITF

  MOV   AL,[LLEVEL_]                { ML>LLEVEL OR }
  CMP   [ML_],AL                    { ML=<LLEVEL AND TSUIT>=LSUIT ? }
  JG    @B0_12
  CMP   BL,[LSUIT_]
  JL    @B0_30

@B0_12:
  CMP   [FITFLAG_],3                { FITFLAG=3 ? }
  JNE   @B0_30

  CMP   [FIT8_],4                   { FIT8=4 ? }
  JNE   @B0_14
  MOV   [FIT8_],BL                  { FIT8=TSUIT }
  MOV   AL,[NOTSURE_]
  MOV   [FIT8NOTSURE_],AL
  MOV   AL, byte [TOTLEN_+EBX]
  MOV   [FIT8LEN_],AL
  JMP   @B0_30

@B0_14:                             { / TWO SUITER FIT / }
  CMP   BL,2                        { SPADE AND HEART ? }
  JGE   @B0_15
  CMP   [FIT8_],2                   { DIAMOND AND CLUB ? }
  JL    @B0_15
                                    { *MINOR AND MAJOR* }
  MOV   AL,[FIT8LEN_]
  ADD   AL,2
  MOV   AH, byte [TOTLEN_+EBX]
  CMP   AH,AL                       { PREFER MINOR IF 2+ LONGER THAN MAJOR }
  JGE   @B0_20
  JMP   @B0_30

@B0_15:                             { *MAJOR-MAJOR OR MINOR-MINOR*}
  MOV   AL,[FIT8NOTSURE_]
  CMP   AL,[NOTSURE_]               { CHOOSE SURE FIT SUIT }
  JL    @B0_30
  JG    @B0_20

  MOV   AL,[FIT8LEN_]
  MOV   AH, byte [TOTLEN_+EBX]      { CHOOSE LONGER FIT SUIT }
  CMP   AL,AH
  JG    @B0_30
  JL    @B0_20
                                    { *SAME LENGTH CASE* }
  PUSH  BX
  SHL   BX,2
  ADD   BL,[NSIDE_]
  MOV   AH, byte [LEN_+EBX]
  XOR   BX,1
  SUB   AH, byte [LEN_+EBX]
  JNS   @B0_16
  NEG   AH

@B0_16:
  MOV   BL,[FIT8_]
  SHL   BX,2
  ADD   BL,[NSIDE_]
  MOV   AL, byte [LEN_+EBX]
  XOR   BX,1
  SUB   AL, byte [LEN_+EBX]
  JNS   @B0_17
  NEG   AL

@B0_17:
  POP   BX
  CMP   AL,AH
  JG    @B0_20
  JMP   @B0_30

@B0_20:
  MOV   [FIT8_],BL                  { FIT8=TSUIT }
  MOV   AL, byte [TOTLEN_+EBX]
  MOV   [FIT8LEN_],AL

@B0_30:
  DEC   BX
  JS    @B0_A
  JMP   @B0_9

 {         ***  END OF LOOP C  *** }

 {         ***** CHECK NEW 5-CARD OR LONGER SUIT ***** }

@B0_A:
  CMP   [FIT8_],4                   { FIT8=4 ? }
  JE    @B0_A_2
  MOV   AL,[LSUIT_]
  CMP   [FIT8_],AL
  JG    @B0_A_5

@B0_A_2:
  CMP   [F5NT_],0                   { F5NT=0 ? }
  JNE   @B0_A_5
  CMP   [LLEVEL_],6                 { LLEVEL>=6 ? }
  JL    @B0_A_5
  CMP   [ST_],1                     { FORCING ? }
  JE    @B0_A_5
  MOV   AL,[LSIDE_]
  CMP   AL,[PSIDE_]                 { PARTNER'S BID ? }
  JNE   @B0_A_5

  CMP   [LLEVEL_],7
  JE    @B0_A_2B
  CMP   [TOTHCP_],37
  JGE   @B0_A_5

@B0_A_2B:
  MOV   AL,[LSUIT_]
  CMP   [FIT8_],AL
  JE    @B0_A_3
  JMP   @PASS

@B0_A_3:
  MOV   [TSUIT_],AL
  CALL  asm_BIDLEV
  JMP   @E1

@B0_A_5:
  MOV   [MJREBID_],0                { MJREBID=0 }
  CMP   [FIT8_],4                   { FIT8=4 ? }
  JE    @B0_A_7
  MOV   AL,[FIT8_]
  MOV   [TSUIT_],AL                 { TSUIT=FIT8 }
  JMP   @B14

@B0_A_7:
  CMP   [LLEVEL_],4                 { LLEVEL<=4 ? }
  JL    @B0_A1
  JG    @B0_A_8
  CMP   [LSUIT_],2                  { LSUIT=<2 ? }
  JL    @B0_A1

@B0_A_8:                            { JUMP TO @B1 IF BID IS HIGHER THAN 4H }
  CMP   [LSUIT_],4
  JE    @B1
  XOR   BX,BX                       { EXCEPTIONAL CASE: }
  MOV   BL,[LSUIT_]                 { IF PARTNER'S LAST BID SHOWS 7+CARD OR }
  SHL   BX,2                        { SOLID 6-CARD, CHOOSE THAT SUIT. }
  ADD   BL,[PSIDE_]
  MOV   AL, byte [EBX+BSUITMN_]
  CMP   AL,6
  JL    @B1
  JG    @B0_A_11
  CMP   byte [EBX+STRG_],6
  JNE   @B1

@B0_A_11:
  MOV   CL,3                        { IS THERE BETTER SUIT THAN LSUIT }

@B0_A_12:
  CMP   CL,[LSUIT_]
  JE    @B0_A_13
  MOV   BL,CL
  SHL   BX,2
  ADD   BL,[PSIDE_]
  MOV   AH, byte [EBX+BSUITMN_]
  XOR   BX,1
  ADD   AH, byte [EBX+LEN_]
  CMP   AH,AL
  JG    @B1
  JL    @B0_A_13
  MOV   AH, byte [EBX+STRG_]
  MOV   BL,[LSUIT_]
  SHL   BX,2
  ADD   BL,[PSIDE_]
  CMP   AH, byte [EBX+STRG_]
  JG    @B1

@B0_A_13:
  DEC   CL
  JNS   @B0_A_12

  MOV   AL,[LSUIT_]
  MOV   [TSUIT_],AL
  JMP   @B14

 {         ** MAJOR FIT ? ** }

@B0_A1:
  MOV   [TSUIT_],3
  CALL  @SETFITF
  CMP   [FITFLAG_],3                { FITFLAG=3 ? }
  JNE   @B0_A2
  JMP   @B1

@B0_A2:
  MOV   [TSUIT_],2
  CALL  @SETFITF
  CMP   [FITFLAG_],3                { FITFLAG=3 ? }
  JNE   @B0_A3
  JMP   @B1

 {         ** NEW MAJOR 5-CARD ? ** }

@B0_A3:
  MOV   AH,3                        { AH: MINIMUM STRENGTH OF THE SUIT }
  CMP   [LLEVEL_],4
  JGE   @B0_A4
  CMP   [LLEVEL_],3
  JL    @B0_A3_3
  CMP   [LSUIT_],3                  { 3S OR HIGHER ? }
  JGE   @B0_A4
  MOV   AH,2
  JMP   @B0_A4

@B0_A3_3:
  MOV   AH,2
  CMP   [LLEVEL_],2
  JL    @B0_A3_5
  CMP   [LSUIT_],3                  { 2S OR HIGHER ? }
  JGE   @B0_A4

@B0_A3_5:
  MOV   AH,1

@B0_A4:
  MOV   AL,3                        { 5-CARD OR LONGER SPADE IN NSIDE'S HAND ? }
  CALL  @NEWSUIT5
  CMP   AL,0
  JE    @B0_A5
  JMP   @B14

@B0_A5:
  MOV   AL,2                        { 5-CARD OR LONGER HEART IN NSIDE'S HAND ? }
  CALL  @NEWSUIT5
  CMP   AL,0
  JE    @B0_A7
  JMP   @B14

 {         ** NEW MAJOR 4-CARD, BIDDABLE AT 2 OR 3-LEVEL ? ** }

@B0_A7:
  MOV   [TSUIT_],1
  CALL  @SETFITF
  CMP   [NOTSURE_],0                { SURE FIT ? }
  JNE   @B0_A8
  JMP   @B0_A12

@B0_A8:
  MOV   [TSUIT_],0
  CALL  @SETFITF
  CMP   [NOTSURE_],0                { SURE FIT ? }
  JNE   @B0_A9
  JMP   @B0_A12

@B0_A9:
  MOV   AL,1                        { 4-CARD OR LONGER DIAMOND IN NSIDE'S HAND ? }
  CALL  @NEWSUIT4
  CMP   AL,0
  JE    @B0_A9_2

  MOV   AL,0                        { NO NEW 5+CARD CLUB IN NSIDE'S HAND ? }
  MOV   [NOTCHNG_],0
  CALL  @NEWSUIT5
  CMP   AL,0
  JNE   @B0_A9_2
  MOV   [TSUIT_],1                  { RESET DIAMONDS TO TRUMP SUIT }
  MOV   [NOTCHNG_],1
  JMP   @B14

@B0_A9_2:
  MOV   AL,2                        { 4-CARD OR LONGER HEART IN NSIDE'S HAND ? }
  CALL  @NEWSUIT4
  CMP   AL,0
  JE    @B0_A10
  JMP   @B14

@B0_A10:
  MOV   AL,3                        { 4-CARD OR LONGER SPADE IN NSIDE'S HAND ? }
  CALL  @NEWSUIT4
  CMP   AL,0
  JE    @B0_A12
  JMP   @B14

 {         ** RIBIDDABLE MAJOR 5-CARD ? ** }

@B0_A12:
  MOV   AH,4                        { AH: MINIMUM STRENGTH OF THE SUIT }
  CMP   [LLEVEL_],4
  JGE   @B0_A14_1
  MOV   AH,3

@B0_A14_1:
  MOV   AL,2                        { REBIDDABLE HEART IN NSIDE'S HAND ? }
  CALL  @REBID5
  CMP   AL,0
  JE    @B0_A16
  MOV   [MJREBID_],2
  JMP   @B0_B7

@B0_A16:
  MOV   AL,3                        { REBIDDABLE SPADE IN NSIDE'S HAND ? }
  CALL  @REBID5
  CMP   AL,0
  JE    @B0_B7
  MOV   [MJREBID_],3

 {         ** NEW 3-CARD MAJOR SUPPORT AND 7+ FIT ? ** }

@B0_B7:
  MOV   AL,3
  CALL  @FIT7                       { NEW 3-CARD SPADES SUPPORT AND }
  CMP   AH,1                        { 7-CARD OR LONGER FIT ? }
  JNE   @B0_B7B
  JMP   @B0_C

@B0_B7B:
  MOV   AL,2
  CALL  @FIT7                       { NEW 3-CARD HEARTS SUPPORT AND }
  CMP   AH,1                        { 7-CARD OR LONGER FIT ? }
  JNE   @B0_B8
  JMP   @B0_C

 {         ** MINOR FIT ? ** }

@B0_B8:
  MOV   AH,[PSIDE_]
  CMP   AH,[LSIDE_]
  JNE   @B0_B8A
  CMP   [LSUIT_],4                  { PARTNER BID NOTRUMP ? }
  JNE   @B0_B8A
  JMP   @B0_C

@B0_B8A:
  MOV   [TSUIT_],1
  CALL  @SETFITF
  CMP   [FITFLAG_],3                { FITFLAG=3 ? }
  JNE   @B0_B8B
  JMP   @B0_C

@B0_B8B:
  MOV   [TSUIT_],0
  CALL  @SETFITF
  CMP   [FITFLAG_],3                { FITFLAG=3 ? }
  JNE   @B0_B9
  JMP   @B0_C

 {         ** NEW MINOR 5-CARD ? ** }

@B0_B9:
  CMP   [LLEVEL_],4
  JNE   @B0_B9_01
  CMP   [LSUIT_],1                  { LAST BID IS 4D ? (INHIBIT 5C) }
  JE    @B0_C

@B0_B9_01:
  MOV   AH,3                        { AH: MINIMUM STRENGTH OF THE SUIT }
  CMP   [LLEVEL_],4
  JGE   @B0_B9_1
  CMP   [LLEVEL_],3
  JL    @B0_B9_03
  CMP   [LSUIT_],1                  { 3D OR HIGHER ? }
  JGE   @B0_B9_1
  MOV   AH,2
  JMP   @B0_B9_1

@B0_B9_03:
  MOV   AH,2
  CMP   [LLEVEL_],2
  JL    @B0_B9_05
  CMP   [LSUIT_],1                  { 2D OR HIGHER ? }
  JGE   @B0_B9_1

@B0_B9_05:
  MOV   AH,1


@B0_B9_1:
  MOV   AL,1                        { 5-CARD OR LONGER DIAMOND IN NSIDE'S HAND ? }
  CALL  @NEWSUIT5
  CMP   AL,0
  JE    @B0_B11
  JMP   @B14

@B0_B11:
  MOV   AL,0                        { 5-CARD OR LONGER CLUB IN NSIDE'S HAND ? }
  CALL  @NEWSUIT5
  CMP   AL,0
  JE    @B0_B12
  JMP   @B14

 {         ** NEW MINOR 4-CARD, BIDDABLE AT 2 OR 3-LEVEL ? ** }

@B0_B12:
  MOV   AL,0                        { 4-CARD OR LONGER CLUB IN NSIDE'S HAND ? }
  CALL  @NEWSUIT4
  CMP   AL,0
  JE    @B0_B14
  JMP   @B14

@B0_B14:
  MOV   AL,1                        { 4-CARD OR LONGER DIAMOND IN NSIDE'S HAND ? }
  CALL  @NEWSUIT4
  CMP   AL,0
  JE    @B0_B16
  JMP   @B14

 {         ** RIBIDDABLE MINOR 5-CARD ? ** }

@B0_B16:
  CMP   [MJREBID_],0                { MJREBID=0 ? }
  JE    @B0_B19_A
  JMP   @B0_C

@B0_B19_A:
  MOV   AH,4                        { AH: MINIMUM STRENGTH OF THE SUIT }
  CMP   [LLEVEL_],3
  JGE   @B0_B19_0
  MOV   AH,3

@B0_B19_0:
  MOV   AL,0                        { REBIDDABLE CLUB IN NSIDE'S HAND ? }
  CALL  @REBID5
  CMP   AL,0
  JE    @B0_B20

  MOV   [TSUIT_],0
  MOV   [NOTCHNG_],1
  JMP   @B14

@B0_B20:
  MOV   AL,1                        { REBIDDABLE DIAMOND IN NSIDE'S HAND ? }
  CALL  @REBID5
  CMP   AL,0
  JE    @B0_C

  MOV   [TSUIT_],1
  MOV   [NOTCHNG_],1
  JMP   @B14

@B0_C:
  MOV   AL,[MJREBID_]               { SET MAJOR SUIT REBID. }
  CMP   AL,0
  JE    @B1
  MOV   [TSUIT_],AL
  MOV   [NOTCHNG_],1
  JMP   @B14

 {         ****** SET TRUMP AND CONTRUCT LEVEL ****** }

@B1:
  MOV   [FIT_SPADE_],0              { 0=NO 8-CARD FIT }
  MOV   [FIT_HEART_],0              { 1=EXPECTED 8-CARD FIT }
  MOV   [FIT_DIAMOND_],0            { 2=8-CARD FIT BUT NOT SURE }
  MOV   [FIT_CLUB_],0               { 3=8-CARD SURE FIT }

  XOR   BX,BX                       { ===== CHECK AGREED SUIT =============== }
  CMP   [AGSUIT_],$FF               { RKCB AGREED SUIT ON ? }
  JE    @B2_2
  CMP   [AGSUIT_],4
  JE    @B2_2
  MOV   BL,[AGSUIT_]
  MOV   AL, byte [EBX+TOTLEN_]
  CMP   AL,9                        { AGSUIT IS 9+ FIT ? }
  JGE   @B2_1_2
  MOV   BX,3
                                    { AGSUIT IS LONGEST ? }
@B2_1:
  CMP   AL, byte [EBX+TOTLEN_]
  JL    @B2_2
  DEC   BX
  JNS   @B2_1

@B2_1_2:
  MOV   AL,[AGSUIT_]
  MOV   [TSUIT_],AL                 { TSUIT=AGSUIT }
  JMP   @B14

@B2_2:
  XOR   BX,BX
  CMP   byte [OPPSUIT_+2],1         { ====== HEART CHECK ==================== }
  JNE   @B2_2B
  MOV   BL,[PSIDE_]
  CMP   byte [EBX+BSUITMN_+8],4     { PARTNER'S REAL SUIT ? }
  JGE   @B2_2B
  JMP   @B2_5

@B2_2B:
  MOV   AL,2                        { NEED 3-CARD IF PARTNER GUARANTY 4-CARD. }
  MOV   BL,[PSIDE_]                 { NEED 4-CARD IF PARTNER GUARANTY NO CARD. }
  CMP   byte [EBX+BSUITMN_+8],4
  JG    @B2_4
  JE    @B2_3
  INC   AL

@B2_3:
  MOV   BL,[NSIDE_]
  CMP   byte [EBX+LEN_+8],AL
  JLE   @B2_5

@B2_4:
  MOV   [TSUIT_],2
  CALL  @SETFITF
  CMP   [FITFLAG_],3                { AGREED SUIT ? }
  JNE   @B2_4_2
  CMP   [NOTSURE_],0
  JE    @B2_4_1
  MOV   [FIT_HEART_],2
  JMP   @B2_5

@B2_4_1:
  MOV   [FIT_HEART_],3
  JMP   @B2_5

@B2_4_2:
  CMP   byte [TOTLEN_+2],8          { 8-CARD HEART FIT ? }
  JL    @B2_5
  MOV   AL,byte [TOTLEN_+2]
  ADD   AL,2
  CMP   byte [TOTLEN_],AL           { CLUB IS 2+LONGER THAN HEART? }
  JGE   @B2_5
  CMP   byte [TOTLEN_+1],AL         { DIAMOND IS 2+LONGER THAN HEART? }
  JGE   @B2_5
  MOV   [FIT_HEART_],1

@B2_5:
  CMP   byte [OPPSUIT_+3],1         { ====== SPADE CHECK ==================== }
  JNE   @B2_5B
  MOV   BL,[PSIDE_]
  CMP   byte [EBX+BSUITMN_+12],4    { PARTNER'S REAL SUIT ? }
  JGE   @B2_5B
  JMP   @B3

@B2_5B:
  MOV   AL,2                        { NEED 3-CARD IF PARTNER GUARANTY 4-CARD. }
  MOV   BL,[PSIDE_]                 { NEED 4-CARD IF PARTNER GUARANTY NO CARD. }
  CMP   byte [EBX+BSUITMN_+12],4
  JG    @B2_6
  JE    @B2_5_2
  INC   AL

@B2_5_2:
  MOV   BL,[NSIDE_]
  CMP   byte [EBX+LEN_+12],AL
  JLE   @B3

@B2_6:
  MOV   [TSUIT_],3
  CALL  @SETFITF
  CMP   [FITFLAG_],3                { AGREED SUIT ? }
  JNE   @B2_6_2
  CMP   [NOTSURE_],0
  JE    @B2_6_1
  MOV   [FIT_SPADE_],2
  JMP   @B3

@B2_6_1:
  MOV   [FIT_SPADE_],3
  JMP   @B3

@B2_6_2:
  CMP   byte [TOTLEN_+3],8          { 8-CARD SPADE FIT ? }
  JL    @B3
  MOV   AL,byte [TOTLEN_+3]
  ADD   AL,2
  CMP   byte [TOTLEN_],AL           { CLUB IS 2+LONGER THAN SPADE? }
  JGE   @B3
  CMP   byte [TOTLEN_+1],AL         { DIAMOND IS 2+LONGER THAN SPADE? }
  JGE   @B3
  MOV   [FIT_SPADE_],1

@B3:                                { / CHECK MAJOR FIT / }
  CMP   [FIT_SPADE_],0
  JE    @B3_1
  CMP   [FIT_HEART_],0
  JE    @B3_2
  MOV   AL,[FIT_HEART_]
  CMP   AL,[FIT_SPADE_]            { PREFER SURE FIT SUIT WHEN BOTH MAJOR FIT }
  JL    @B3_2
  JG    @B3_3
  JMP   @B4

@B3_1:
  CMP   [FIT_HEART_],0
  JNE   @B3_3
  JMP   @B8                         { ==> MINOR CHECK }

@B3_2:
  MOV   [TSUIT_],3                  { TRUMP = SPADE }
  JMP   @B14

@B3_3:
  MOV   [TSUIT_],2                  { TRUMP = HEART }
  JMP   @B14
 {                                 / MAJOR TWO SUIT FIT / }

@B4:                                { CHOOSE EXTRA CARD AND LONGER FIT }
  XOR   BX,BX
  MOV   BL,[NSIDE_]
  MOV   AL, byte [TOTLEN_+3]
  CMP   AL, byte [TOTLEN_+2]
  JG    @B4_2
  JE    @B4_4
  MOV   AL, byte [EBX+LEN_+8]
  CMP   AL, byte [EBX+BSUITMN_+8]
  JLE   @B4_4
  MOV   [TSUIT_],2                  { TRUMP=HEART }
  JMP   @B14

@B4_2:
  MOV   AL, byte [EBX+LEN_+12]
  CMP   AL, byte [EBX+BSUITMN_+12]
  JLE   @B4_4
  MOV   [TSUIT_],3                  { TRUMP=SPADE }
  JMP   @B14

@B4_4:                              { CHOOSE LONGER ASSUMED SURE FIT }
  XOR   BX,BX
  MOV   BL,[NSIDE_]
  MOV   AL, byte [EBX+LEN_+8]
  CMP   AL, byte [EBX+BSUITMN_+8]
  JGE   @B4_4_1
  MOV   AL, byte [EBX+BSUITMN_+8]

@B4_4_1:
  MOV   DL, byte [EBX+LEN_+12]
  CMP   DL, byte [EBX+BSUITMN_+12]
  JGE   @B4_4_2
  MOV   DL, byte [EBX+BSUITMN_+12]

@B4_4_2:
  MOV   BL,[PSIDE_]
  ADD   AL, byte [EBX+BSUITMN_+8]
  ADD   DL, byte [EBX+BSUITMN_+12]
  CMP   AL,DL
  JL    @B4_4_3
  JE    @B4_4_4
  MOV   [TSUIT_],2                  { TRUMP=HEART }
  JMP   @B14

@B4_4_3:
  MOV   [TSUIT_],3                  { TRUMP=SPADE }
  JMP   @B14

@B4_4_4:                            { CHOOSE LONGER REAL SURE FIT }
  XOR   BX,BX
  MOV   BL,[NSIDE_]
  MOV   AL, byte [EBX+LEN_+8]
  MOV   DL, byte [EBX+LEN_+12]
  MOV   BL,[PSIDE_]
  ADD   AL, byte [EBX+BSUITMN_+8]
  ADD   DL, byte [EBX+BSUITMN_+12]
  CMP   AL,DL
  JL    @B4_4_5
  JE    @B4_4_6
  MOV   [TSUIT_],2                  { TRUMP=HEART }
  JMP   @B14

@B4_4_5:
  MOV   [TSUIT_],3                  { TRUMP=SPADE }
  JMP   @B14

@B4_4_6:                            { CHOOSE LONGER FIT }
  MOV   AL, byte [TOTLEN_+3]
  CMP   AL, byte [TOTLEN_+2]
  JG    @B4_4_7
  JE    @B4_4_8
  MOV   [TSUIT_],2                  { TRUMP=HEART }
  JMP   @B14

@B4_4_7:
  MOV   [TSUIT_],3                  { TRUMP=SPADE }
  JMP   @B14

@B4_4_8:                            { CHOOSE 7-CARD SUIT }
  XOR   BX,BX
  MOV   BL,[NSIDE_]
  CMP   byte [EBX+LEN_+8],7
  JL    @B4_4_9
  MOV   [TSUIT_],2                  { TRUMP=HEART }
  JMP   @B14

@B4_4_9:
  CMP   byte [EBX+LEN_+12],7
  JL    @B4_4_12
  MOV   [TSUIT_],3                  { TRUMP=SPADE }
  JMP   @B14

@B4_4_12:                           { CHOOSE BALANCED FIT }
  XOR   BX,BX
  MOV   BL,[NSIDE_]
  MOV   AL, byte [EBX+LEN_+8]
  MOV   DL, byte [EBX+LEN_+12]
  MOV   BL,[PSIDE_]
  MOV   AH, byte [EBX+LEN_+8]
  MOV   DH, byte [EBX+LEN_+12]
  CMP   AL,AH                       { AL: SHORTER LENGTH OF HEART }
  JLE   @B4_5
  MOV   AL,AH

@B4_5:
  CMP   DL,DH                       { DL: SHORTER LENGTH OF SPADE }
  JLE   @B4_6
  MOV   DL,DH

@B4_6:
  CMP   AL,DL
  JL    @B4_7
  JE    @B4_8
  MOV   [TSUIT_],2                  { TRUMP=HEART }
  JMP   @B14

@B4_7:
  MOV   [TSUIT_],3                  { TRUMP=SPADE }
  JMP   @B14

@B4_8:
  CMP   [LSUIT_],3
  JE    @B4_7
  CMP   [LSUIT_],2
  JE    @B6
  MOV   AL,[MAJOR1_]
  CMP   AL,4
  JE    @B4_9
  MOV   [TSUIT_],AL                 { TRUMP=MAJOR1 }
  JMP   @B14

@B4_9:
  XOR   BX,BX
  MOV   BL,[NSIDE_]
  CMP   byte [EBX+LEN_+8],5
  JL    @B6
  MOV   [TSUIT_],3                  { TRUMP=SPADE IF 5-5 NEW SUIT }
  JMP   @B14

@B6:
  MOV   [TSUIT_],2                  { TRUMP=HEART }
  JMP   @B14

@B8:
  XOR   BX,BX
  CMP   byte [OPPSUIT_],1           { ====== CLUB CHECK ==================== }
  JNE   @B8_B
  MOV   BL,[PSIDE_]
  CMP   byte [EBX+BSUITMN_],4       { PARTNER'S REAL SUIT ? }
  JGE   @B8_B
  JMP   @B8_1

@B8_B:
  MOV   AL,2                        { NEED 3-CARD IF PARTNER GUARANTY 4-CARD. }
  MOV   BL,[PSIDE_]                 { NEED 4-CARD IF PARTNER GUARANTY NO CARD. }
  CMP   byte [EBX+BSUITMN_],4
  JG    @B8_0_4
  JE    @B8_0_2
  INC   AL

@B8_0_2:
  MOV   BL,[NSIDE_]
  CMP   byte [EBX+LEN_],AL
  JLE   @B8_1

@B8_0_4:
  MOV   [TSUIT_],0
  CALL  @SETFITF
  CMP   [FITFLAG_],3                { AGREED SUIT ? }
  JNE   @B8_0_5
  CMP   [NOTSURE_],0
  JE    @B8_0_4A
  MOV   [FIT_CLUB_],2
  JMP   @B8_1

@B8_0_4A:
  MOV   [FIT_CLUB_],3
  JMP   @B8_1

@B8_0_5:
  CMP   byte [TOTLEN_],9            { 9-CARD CLUB FIT ? }
  JL    @B8_1
  MOV   [FIT_CLUB_],1

@B8_1:
  CMP   byte [OPPSUIT_+1],1         { ====== CHECK DIAMOND ==================== }
  JNE   @B8_1B
  MOV   BL,[PSIDE_]
  CMP   byte [EBX+BSUITMN_+4],4     { PARTNER'S REAL SUIT ? }
  JGE   @B8_1B
  JMP   @B9

@B8_1B:
  MOV   AL,2                        { NEED 3-CARD IF PARTNER GUARANTY 4-CARD. }
  MOV   BL,[PSIDE_]                 { NEED 4-CARD IF PARTNER GUARANTY NO CARD. }
  CMP   byte [EBX+BSUITMN_+4],4
  JG    @B8_1_4
  JE    @B8_1_2
  INC   AL

@B8_1_2:
  MOV   BL,[NSIDE_]
  CMP   byte [EBX+LEN_+4],AL
  JLE   @B9

@B8_1_4:
  MOV   [TSUIT_],1
  CALL  @SETFITF
  CMP   [FITFLAG_],3                { AGREED SUIT ? }
  JNE   @B8_1_6
  CMP   [NOTSURE_],0
  JE    @B8_1_5
  MOV   [FIT_DIAMOND_],2
  JMP   @B9

@B8_1_5:
  MOV   [FIT_DIAMOND_],3
  JMP   @B9

@B8_1_6:
  CMP   byte [TOTLEN_+1],9          { 9-CARD DIAMOND FIT ? }
  JL    @B9
  MOV   [FIT_DIAMOND_],1

@B9:                                { / CHECK MINOR FIT / }
  CMP   [FIT_DIAMOND_],0
  JE    @B9_1
  CMP   [FIT_CLUB_],0
  JE    @B9_2
  MOV   AL,[FIT_CLUB_]
  CMP   AL,[FIT_DIAMOND_]           { PREFER SURE FIT SUIT WHEN BOTH MINOR FIT }
  JL    @B9_2
  JG    @B9_3
  JMP   @B11

@B9_1:
  CMP   [FIT_CLUB_],0
  JNE   @B9_3
  JMP   @D1

@B9_2:
  MOV   [TSUIT_],1                  { TRUMP = DIAMOND }
  JMP   @B14

@B9_3:
  MOV   [TSUIT_],0                  { TRUMP = CLUB }
  JMP   @B14
 {                                 / MINOR TWO SUIT FIT / }

@B11:                               { CHOOSE EXTRA CARD AND LONGER FIT }
  XOR   BX,BX
  MOV   BL,[NSIDE_]
  MOV   AL, byte [TOTLEN_+1]
  CMP   AL, byte [TOTLEN_]
  JG    @B11_2
  JE    @B11_4
  MOV   AL, byte [EBX+LEN_]
  CMP   AL, byte [EBX+BSUITMN_]
  JLE   @B11_4
  MOV   [TSUIT_],0                  { TRUMP=CLUB }
  JMP   @B14

@B11_2:
  MOV   AL, byte [EBX+LEN_+4]
  CMP   AL, byte [EBX+BSUITMN_+4]
  JLE   @B11_4
  MOV   [TSUIT_],1                  { TRUMP=DIAMOND }
  JMP   @B14

@B11_4:                             { CHOOSE LONGER ASSUMED SURE FIT }
  XOR   BX,BX
  MOV   BL,[NSIDE_]
  MOV   AL, byte [EBX+LEN_]
  CMP   AL, byte [EBX+BSUITMN_]
  JGE   @B11_4_1
  MOV   AL, byte [EBX+BSUITMN_]

@B11_4_1:
  MOV   DL, byte [EBX+LEN_+4]
  CMP   DL, byte [EBX+BSUITMN_+4]
  JGE   @B11_4_2
  MOV   DL, byte [EBX+BSUITMN_+4]

@B11_4_2:
  MOV   BL,[PSIDE_]
  ADD   AL, byte [EBX+BSUITMN_]
  ADD   DL, byte [EBX+BSUITMN_+4]
  CMP   AL,DL
  JL    @B11_4_3
  JE    @B11_4_4
  MOV   [TSUIT_],0                  { TRUMP=CLUB }
  JMP   @B14

@B11_4_3:
  MOV   [TSUIT_],1                  { TRUMP=DIAMOND }
  JMP   @B14

@B11_4_4:                           { CHOOSE LONGER REAL SURE FIT }
  XOR   BX,BX
  MOV   BL,[NSIDE_]
  MOV   AL, byte [EBX+LEN_]
  MOV   DL, byte [EBX+LEN_+4]
  MOV   BL,[PSIDE_]
  ADD   AL, byte [EBX+BSUITMN_]
  ADD   DL, byte [EBX+BSUITMN_+4]
  CMP   AL,DL
  JL    @B11_4_5
  JE    @B11_4_6
  MOV   [TSUIT_],0                  { TRUMP=CLUB }
  JMP   @B14

@B11_4_5:
  MOV   [TSUIT_],1                  { TRUMP=DIAMOND }
  JMP   @B14

@B11_4_6:                           { CHOOSE LONGER FIT }
  MOV   AL, byte [TOTLEN_+1]
  CMP   AL, byte [TOTLEN_]
  JG    @B11_4_7
  JE    @B11_4_8
  MOV   [TSUIT_],0                  { TRUMP=CLUB }
  JMP   @B14

@B11_4_7:
  MOV   [TSUIT_],1                  { TRUMP=DIAMOND }
  JMP   @B14

@B11_4_8:                           { CHOOSE 7-CARD SUIT }
  XOR   BX,BX
  MOV   BL,[NSIDE_]
  CMP   byte [EBX+LEN_],7
  JL    @B11_4_9
  MOV   [TSUIT_],0                  { TRUMP=CLUB }
  JMP   @B14

@B11_4_9:
  CMP   byte [EBX+LEN_+4],7
  JL    @B11_4_12
  MOV   [TSUIT_],1                  { TRUMP=DIAMOND }
  JMP   @B14

@B11_4_12:                          { CHOOSE BALANCED FIT }
  XOR   BX,BX
  MOV   BL,[NSIDE_]
  MOV   AL, byte [EBX+LEN_]
  MOV   DL, byte [EBX+LEN_+4]
  MOV   BL,[PSIDE_]
  MOV   AH, byte [EBX+LEN_]
  MOV   DH, byte [EBX+LEN_+4]
  CMP   AL,AH                       { AL: SHORTER LENGTH OF CLUB }
  JLE   @B11_5
  MOV   AL,AH

@B11_5:
  CMP   DL,DH                       { DL: SHORTER LENGTH OF DIAMOND }
  JLE   @B11_6
  MOV   DL,DH

@B11_6:
  CMP   AL,DL
  JL    @B11_7
  JE    @B11_8
  MOV   [TSUIT_],0                  { TRUMP=CLUB }
  JMP   @B14

@B11_7:
  MOV   [TSUIT_],1                  { TRUMP=DIAMOND }
  JMP   @B14

@B11_8:
  CMP   [LSUIT_],1
  JE    @B11_7
  CMP   [LSUIT_],0
  JE    @B13

  MOV   AL,[MINOR1_]
  CMP   AL,4
  JE    @B11_9
  MOV   [TSUIT_],AL                 { TRUMP=MINOR1 }
  JMP   @B14

@B11_9:
  XOR   BX,BX
  MOV   BL,[NSIDE_]
  CMP   byte [EBX+LEN_],5
  JL    @B13
  MOV   [TSUIT_],1                  { TRUMP=DIAMOND IF 5-5 NEW SUIT }
  JMP   @B14

@B13:
  MOV   [TSUIT_],0                  { TRUMP=CLUB }

@B14:
  CALL  @SETFITF
  CALL  ASM_BIDLEV
  MOV   AL,[TSUIT_]
  MOV   [TSUIT2_],AL                { TSUIT2=TSUIT }
  MOV   AL,[RL_]
  MOV   [RL2_],AL                   { RL2=RL }
  MOV   AL,[ML_]
  MOV   [ML2_],AL                   { ML2=ML }
  MOV   AL,[MLPLUS_]
  MOV   [MLPLUS2_],AL               { MLPLUS2=MLPLUS }
  MOV   AL,[RLPOINT_]
  MOV   [RLPOINT2_],AL              { RLPOINT2=RLPOINT }
  MOV   AL,[DIFFTP_]
  MOV   [DIFFTP2_],AL               { DIFFTP2=DIFFTP }

  CMP   [RL_],7
  JNE   @B14_2
  CMP   [TOTHCP_],37                { 7NT IF TOTHCP>=37 }
  JL    @B14_4
  JMP   @C4

@B14_2:
  CMP   [TOTHCP_],33                { TRY 6NT IF TOTHCP>=33 }
  JL    @B14_4
  XOR   BX,BX
  MOV   BL,[TSUIT_]
  SHL   BX,2
  ADD   BL,[NSIDE_]
  MOV   AL, byte [EBX+LEN_]
  XOR   BX,1
  ADD   AL, byte [EBX+BSUITMN_]
  CMP   AL,8                        { 8-CARD FIT ? }
  JG    @B14_4
  XOR   BX,1
  CMP   byte [EBX+LEN_],6           { 6+ TRUMP ? }
  JGE   @B14_3
  CMP   byte [EBX+LEN_],4           { 4 OR 5 TRUMP ? }
  JL    @B14_4
  CMP   byte [EBX+STRG_],1          { NO TOP HONOR IN TRUMP SUIT ? }
  JG    @B14_4
  JMP   @C1

@B14_3:
  CMP   byte [EBX+STRG_],2          { WEAK TRUMP SUIT ? }
  JG    @B14_4
  JMP   @C1

 {%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%% }

@B14_4:
  MOV   AL,[TSUIT2_]
  MOV   [TSUIT_],AL
  CALL  @SETFITF
  MOV   CL,[FITFLAG_]               { CL: FITFLAG OF TSUIT2 }
  MOV   CH,[NOTSURE_]               { CH: NOTSURE OF TSUIT2 }

{========== TRY OTHER TRUMP LOOP: BX=SUIT NO. ==========}
  MOV   BX,3

@B14_5:
  CMP   BL,[TSUIT2_]
  JNE   @B14_5_1
  JMP   @B14_8

@B14_5_1:
  MOV   [TSUIT_],BL
  CALL  @SETFITF
  CMP   CL,3
  JE    @B14_5_3
                                  { / FITFLAG OF TSUIT2 <> 3/ }
  XOR   AX,AX
  MOV   AL,[TSUIT_]
  SHL   AX,2
  ADD   AL,[NSIDE_]
  MOV   SI,AX                       { SI: NSIDE }
  CMP   byte [ESI+LEN_],6           { 6-CARD OR LONGER SUIT AND }
  JL    @B14_5_2
  CMP   byte [EBX+TOTLEN_],9        { 9+ FIT ? }
  JL    @B14_5_2
  CMP   byte [EBX+TOTSTRG_],4       { TOTAL STRENGTH>=4 ? }
  JGE   @B14_5_5

@B14_5_2:
  CMP   [FITFLAG_],2                { FITFLAG=2 OR 3 ? }
  JL    @B14_8
  CMP   byte [EBX+TOTLEN_],7
  JL    @B14_8
  JMP   @B14_5_5

                                  { / FITFLAG OF TSUIT2 = 3/ }
@B14_5_3:
  CMP   [FITFLAG_],3                { FITFLAG=3 ? }
  JNE   @B14_8
  CMP   [NOTSURE_],CH               { NOTSURE=<NOTSURE OF TSUIT2 ? }
  JLE   @B14_5_5

  MOV   AL,[ML2_]                   { ML2>LLEVEL ? }
  CMP   AL,[LLEVEL_]
  JG    @B14_8

  MOV   AL,[TSUIT2_]                { TSUIT2 IS BIDDABLE AT LLEVEL ? }
  CMP   AL,[LSUIT_]
  JGE   @B14_8
                                    { TSUIT IS NOT BIDDABLE AT LLEVEL ? }
  MOV   AL,[TSUIT_]
  CMP   AL,[LSUIT_]
  JL    @B14_8

@B14_5_5:
  PUSH  BX
  PUSH  CX
  CALL  asm_BIDLEV                  { TRY OTHER TRUMP SUIT }
  POP   CX
  POP   BX
                                    { AVOID QUEEN ASKING BID }
  CMP   [FQASK_],1                  { 4NT(RKCB)-5C ? }
  JNE   @B14_5_5B
  CMP   [TSUIT2_],1
  JE    @B14_5_5D
  JMP   @B14_5_6

@B14_5_5B:
  CMP   [FQASK_],2                  { 4NT(RKCB)-5D ? }
  JNE   @B14_5_6
  CMP   [TSUIT2_],2
  JE    @B14_5_5D
  JMP   @B14_5_6

@B14_5_5D:
  CMP   [ML2_],5                     { ML2 =<5 ? }
  JG    @B14_5_6

  PUSH  BX
  XOR   BX,BX
  MOV   BL,[TSUIT2_]
  SHL   BX,2
  ADD   BL,[NSIDE_]
  MOV   AL, byte [EBX+BSUITMN_]
  XOR   BX,1
  ADD   AL, byte [EBX+BSUITMN_]
  POP   BX
  CMP   AL,8                        { AGREED SUIT ? }
  JL    @B14_7

@B14_5_6: {**********************  CHOOSE 4-MAJOR IF TSUIT IS SURE 7-CARD FIT }
                                          {  AND TSUIT2 IS NOT SURE FIT MINOR }
  CMP   [TSUIT2_],1
  JG    @B14_5_6E
  CMP   CL,3
  JE    @B14_5_6E
  CMP   [RL2_],6
  JGE   @B14_5_6E
  CMP   [RL_],4
  JNE   @B14_5_6E
  CMP   [LLEVEL_],4
  JL    @B14_5_6B
  JG    @B14_5_6E
  MOV   AL,[TSUIT_]
  CMP   AL,[LSUIT_]
  JL    @B14_5_6E

@B14_5_6B:
  XOR   AX,AX
  MOV   AL,[TSUIT_]
  SHL   AX,2
  ADD   AL,[NSIDE_]
  MOV   SI,AX                       { SI: NSIDE }
  MOV   AL, byte [ESI+LEN_]
  XOR   SI,1
  ADD   AL, byte [ESI+BSUITMN_]
  CMP   AL,7
  JGE   @B14_7

{******************************************************************}

@B14_5_6E:
  CMP   [NOTCHNG_],0                { NOTCHNG=0 ? }
  JE    @B14_5_6F
                                    { /NOTCHNG=1/ }
  CMP   [FITFLAG_],3                { FITFLAG=3 ? }
  JNE   @B14_9
  CMP   [NOTSURE_],0                { NOTSURE=0 (SURE FIT)? }
  JNE   @B14_9
  CMP   [ML_],6
  JL    @B14_9
  MOV   [NOTCHNG_],0                { NOTCHNG=0 }

@B14_5_6F:
  CMP   [RL_],0                     { RL>0 AND MAKABLE ? }
  JE    @B14_5_6G
  MOV   AL,[ML_]
  CMP   AL,[LLEVEL_]
  JG    @B14_5_9
  JL    @B14_5_6G
  MOV   AL,[TSUIT_]
  CMP   AL,[LSUIT_]
  JGE   @B14_5_9

@B14_5_6G:
  CMP   [RL2_],0                    { RL2>0 AND MAKABLE ? }
  JE    @B14_5_6H
  MOV   AL,[ML2_]
  CMP   AL,[LLEVEL_]
  JG    @B14_5_9
  JL    @B14_5_6H
  MOV   AL,[TSUIT2_]
  CMP   AL,[LSUIT_]
  JGE   @B14_5_9

@B14_5_6H:                          { / PART SCORE ZONE / }
  CMP   BL,[TSUIT2_]
  JG    @B14_5_8

  MOV   AL,[TSUIT2_]
  CMP   AL,[LSUIT_]
  JGE   @B14_5_7
                                    { TSUIT<TSUIT2<LSUIT }
  CMP   [NOTSURE_],CH
  JL    @B14_6
  JMP   @B14_6_0

@B14_5_7:
  CMP   BL,[LSUIT_]
  JL    @B14_6_1                    { TSUIT<LSUIT=<TSUIT2 }
                                    { LSUIT=<TSUIT<TSUIT2 }
  CMP   [NOTSURE_],CH
  JL    @B14_6
  JMP   @B14_6_0

@B14_5_8:
  MOV   AL,[TSUIT2_]
  CMP   AL,[LSUIT_]
  JL    @B14_5_8B
                                    { LSUIT=<TSUIT2<TSUIT }
  CMP   [NOTSURE_],CH
  JL    @B14_6
  JMP   @B14_6_0

@B14_5_8B:
  CMP   BL,[LSUIT_]
  JG    @B14_6                      { TSUIT2<LSUIT=<TSUIT }
                                    { TSUIT2<TSUIT<LSUIT  }
  CMP   [NOTSURE_],CH
  JL    @B14_6
  JMP   @B14_6_0

@B14_5_9:                           { / GAME ZONE / }
  CMP   [RL2_],0
  JNE   @B14_5_9B
  CMP   [RL_],0
  JNE   @B14_7                      { ==> BID TSUIT IF RL>0 AND RL2=0 }
  JMP   @B14_5_9C

@B14_5_9B:
  CMP   [RL_],0
  JE    @B14_8                      { ==> BID TSUIT2 IF RL=0 AND RL2>0 }

@B14_5_9C:                          { / SLAM ZONE / }
  MOV   AL,[RL_]
  CMP   AL,6
  JL    @B14_5_9D
  CMP   AL,[RL2_]
  JL    @B14_8                      { ==> BID TSUIT2 IF RL2>RL>=6 }
  JG    @B14_7                      { ==> BID TSUIT IF RL(>=6)>RL2 }
  JMP   @B14_5_9F

@B14_5_9D:
  CMP   [RL2_],6
  JGE   @B14_8                      { ==> BID TSUIT2 IF RL<6 AND RL2>=6 }

@B14_5_9F:
  CMP   [RL2_],4
  JNE   @B14_5_9H
  CMP   [RL_],5
  JNE   @B14_5_9H
                                    { MAJOR AND MINOR GAME }
  CMP   [LLEVEL_],4
  JG    @B14_5_9H
  JL    @B14_6_1
  MOV   AL,[TSUIT2_]
  CMP   AL,[LSUIT_]
  JGE   @B14_6_1

@B14_5_9H:
  CMP   BL,[TSUIT2_]
  JG    @B14_5_10
  CMP   BL,[LSUIT_]
  JL    @B14_6_1                    { TSUIT <LSUIT=<TSUIT2 }
  JMP   @B14_6_0                    { LSUIT=<TSUIT <TSUIT2 }

@B14_5_10:
  CMP   BL,[LSUIT_]
  JNE   @B14_6_0
  CMP   [RL_],0
  JNE   @B14_6_0

@B14_6:
  MOV   AL,[ML2_]                   { /1. EQUAL OR HIGHER THAN TSUIT2 ? / }
  CMP   [ML_],AL
  JGE   @B14_7

@B14_6_0:
  MOV   AL,[ML2_]                   { /2. ONE LEVEL HIGHER THAN TSUIT2 ? / }
  CMP   [ML_],AL
  JG    @B14_7

@B14_6_1:
  MOV   AL,[ML2_]                   { /3. TWO LEVEL HIGHER THAN TSUIT2 ? / }
  INC   AL
  CMP   [ML_],AL
  JG    @B14_7
                                    { /4. CHOOSE MAKABLE TRUMP SUIT / }
  MOV   AL,[ML_]
  CMP   AL,[LLEVEL_]
  JG    @B14_6_1B
  JL    @B14_6_1D
  MOV   AL,[TSUIT_]
  CMP   AL,[LSUIT_]
  JL    @B14_6_1D

@B14_6_1B:                          { TSUIT IS MAKABLE }
  MOV   AL,[ML2_]
  CMP   AL,[LLEVEL_]
  JG    @B14_6_2
  JL    @B14_7                      { ==> BID TSUIT }
  MOV   AL,[TSUIT2_]
  CMP   AL,[LSUIT_]
  JGE   @B14_6_2
  JMP   @B14_7                      { ==> BID TSUIT }

@B14_6_1D:                          { TSUIT IS NOT MAKABLE }
  MOV   AL,[ML2_]
  CMP   AL,[LLEVEL_]
  JG    @B14_8                      { ==> BID TSUIT2 }
  JL    @B14_6_2
  MOV   AL,[TSUIT2_]
  CMP   AL,[LSUIT_]
  JGE   @B14_8                      { ==> BID TSUIT2 }

@B14_6_2:
  CMP   [RL_],5                     { /5. 5 MINOR IS BETTER THAN 5 MAJOR ? / }
  JNE   @B14_6_5
  CMP   [TSUIT2_],2
  JL    @B14_6_5
  CMP   [LLEVEL_],5                 { LLEVEL<=5 ? }
  JG    @B14_8
  JE    @B14_6_2B
  CMP   [LLEVEL_],4                 { LLEVEL=4 ? }
  JNE   @B14_8
  MOV   AL,[TSUIT2_]
  CMP   [LSUIT_],AL
  JLE   @B14_8
  JMP   @B14_6_3

@B14_6_2B:
  CMP   [LSUIT_],BL
  JG    @B14_8

@B14_6_3:
  CMP   CL,3                        { TSUIT2 IS SURE FIT ? }
  JNE   @B14_6_4
  CMP   CH,0                        { NOTSURE=0 ? }
  JNE   @B14_6_4

  CMP   [FITFLAG_],3                { TSUIT IS SURE FIT ? }
  JNE   @B14_8
  CMP   [NOTSURE_],0                { NOTSURE=0 ? }
  JNE   @B14_8
  JMP   @B14_6_6                    { ==> CHOOSE LONGER SUIT }

@B14_6_4:
  CMP   [FITFLAG_],3                { TSUIT IS SURE FIT ? }
  JNE   @B14_6_6                    { ==> CHOOSE LONGER SUIT }
  CMP   [NOTSURE_],0                { NOTSURE=0 ? }
  JNE   @B14_6_6                    { ==> CHOOSE LONGER SUIT }
  JMP   @B14_7                      { ==> BID TSUIT }

@B14_6_5:
  MOV   AL,[RL_]                    { / SLAM LEVEL ? / }
  CMP   AL,6
  JL    @B14_8
                                    { / CHOOSE LONGER TRUMP WHEN SAME SLAM LEVEL / }
@B14_6_6:                           { / OR BETWEEN 5-LEVEL MINOR AND MAJOR / }
  XOR   AX,AX
  MOV   AL,[TSUIT_]
  SHL   AX,2
  ADD   AL,[NSIDE_]
  MOV   SI,AX                       { SI: NSIDE }
  MOV   DL, byte [ESI+LEN_]         { DL: TOTAL LENGTH OF TSUIT }
  XOR   SI,1                        { SI: PARTNET'S SIDE }
  ADD   DL, byte [ESI+BSUITMN_]

  MOV   AL,[TSUIT2_]
  SHL   AX,2
  ADD   AL,[NSIDE_]
  MOV   SI,AX                       { SI: NSIDE }
  MOV   DH, byte [ESI+LEN_]         { DH: TOTAL LENGTH OF TSUIT2 }
  XOR   SI,1                        { SI: PARTNET'S SIDE }
  ADD   DH, byte [ESI+BSUITMN_]
  CMP   DL,DH
  JG    @B14_6_7
  JL    @B14_6_8
                                    { / EQUAL LENGTH / }
  MOV   AL,[TSUIT_]                 { CHOOSE MORE BALANCED TRUMP. 4-4 IS BETTER THAN 5-3 ETC. }
  SHL   AX,2
  ADD   AL,[NSIDE_]
  MOV   SI,AX                       { SI: NSIDE }
  MOV   DL, byte [ESI+LEN_]         { DL: MAX LENGTH OF TSUIT }
  XOR   SI,1                        { SI: PARTNET'S SIDE }
  CMP   DL, byte [ESI+BSUITMN_]
  JGE   @B14_6_6B
  MOV   DL, byte [ESI+BSUITMN_]

@B14_6_6B:
  MOV   AL,[TSUIT2_]
  SHL   AX,2
  ADD   AL,[NSIDE_]
  MOV   SI,AX                       { SI: NSIDE }
  MOV   DH, byte [ESI+LEN_]         { DH: MAX LENGTH OF TSUIT2 }
  XOR   SI,1                        { SI: PARTNET'S SIDE }
  CMP   DH, byte [ESI+BSUITMN_]
  JGE   @B14_6_6D
  MOV   DH, byte [ESI+BSUITMN_]

@B14_6_6D:
  CMP   DL,DH
  JG    @B14_6_8
  JL    @B14_6_7

  MOV   AL,[LSUIT_]                 { CHOOSE LSUIT }
  CMP   AL,[TSUIT_]
  JE    @B14_7
  CMP   AL,[TSUIT2_]
  JE    @B14_8
  MOV   AL,[TSUIT_]                 { CHOOSE HIGHER TRUMP }
  CMP   AL,[TSUIT2_]
  JG    @B14_7
  JMP   @B14_8

@B14_6_7:                           { / TSUIT IS BETTER / }
  MOV   AL,[TSUIT_]
  CMP   AL,[TSUIT2_]
  JG    @B14_7
  MOV   AL,[RL_]
  CMP   AL,[LLEVEL_]                { RL=LLEVEL ? }
  JNE   @B14_7
  MOV   AL,[TSUIT_]                 { TSUIT IS BIDDABLE AT RL LEVEL ? }
  CMP   AL,[LSUIT_]
  JGE   @B14_7
  MOV   AL,[TSUIT2_]                { TSUIT2 IS BIDDABLE AT RL LEVEL ? }
  CMP   AL,[LSUIT_]
  JL    @B14_7
  JMP   @B14_8

@B14_6_8:                           { / TSUIT2 IS BETTER / }
  MOV   AL,[TSUIT2_]
  CMP   AL,[TSUIT_]
  JG    @B14_8
  MOV   AL,[RL_]
  CMP   AL,[LLEVEL_]                { RL=LLEVEL ? }
  JNE   @B14_8
  MOV   AL,[TSUIT2_]                { TSUIT2 IS BIDDABLE AT RL LEVEL ? }
  CMP   AL,[LSUIT_]
  JGE   @B14_8
  MOV   AL,[TSUIT_]                 { TSUIT IS BIDDABLE AT RL LEVEL ? }
  CMP   AL,[LSUIT_]
  JL    @B14_8
  JMP   @B14_7

 {                                 / ADOPT NEW TRUMP / }
@B14_7:
  MOV   AL,[TSUIT_]
  MOV   [TSUIT2_],AL                { TSUIT2=TSUIT }
  MOV   AL,[RL_]
  MOV   [RL2_],AL                   { RL2=RL }
  MOV   AL,[ML_]
  MOV   [ML2_],AL                   { ML2=ML }
  MOV   AL,[MLPLUS_]
  MOV   [MLPLUS2_],AL               { MLPLUS2=MLPLUS }
  MOV   AL,[RLPOINT_]
  MOV   [RLPOINT2_],AL              { RLPOINT2=RLPOINT }
  MOV   AL,[DIFFTP_]
  MOV   [DIFFTP2_],AL               { DIFFTP2=DIFFTP }
  JMP   @B14_9

@B14_8:
  DEC   BX
  JS    @B14_9
  JMP   @B14_5

{========== END OF TRY OTHER TRUMP LOOP ==========}

@B14_9:
  MOV   AL,[TSUIT2_]
  MOV   [TSUIT_],AL                 { TSUIT=TSUIT2 }
  CALL  @SETFITF
  MOV   AL,[RL2_]
  MOV   [RL_],AL                    { RL=RL2 }
  MOV   AL,[ML2_]
  MOV   [ML_],AL                    { ML=ML2 }
  MOV   AL,[MLPLUS2_]
  MOV   [MLPLUS_],AL                { MLPLUS=MLPLUS2 }
  MOV   AL,[RLPOINT2_]
  MOV   [RLPOINT_],AL               { RLPOINT=RLPOINT2 }
  MOV   AL,[DIFFTP2_]
  MOV   [DIFFTP_],AL                { DIFFTP=DIFFTP2 }

 {%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%% }

@B15:
  CMP   [NOTCHNG_],0                { NOTCHNG=0 ? }
  JNE   @B15_0
  JMP   @B16

@B15_0:
  CMP   [ST_],1                     { ST=1 ? }
  JNE   @B15_1
  JMP   @B16

@B15_1:
  MOV   BL,[LLEVEL_]
  MOV   AL,[TSUIT_]
  CMP   AL,[LSUIT_]
  JG    @B15_1A
  INC   BL

@B15_1A:
  CMP   BL,5                        { 5-LEVEL OR HIGHER }
  JL    @B15_1C
  XOR   BX,BX
  MOV   BL,[TSUIT_]
  SHL   BX,2
  ADD   BL,[NSIDE_]                 { BX: TRUMP SUIT OF NSIDE (USE B15.7) }
  CMP   byte [LEN_+EBX],6           { 6+ TRUMPS IN NSIDE ? }
  JL    @B15_7

@B15_1C:
  XOR   BX,BX
  MOV   BL,[NSIDE_]
  MOV   AH, byte [TP_+EBX]
  ADD   AH, byte [LPT_+EBX]
  XOR   BX,1
  ADD   AH, byte [BHCPMN_+EBX]
  CMP   byte [BHCPMN_+EBX],3
  JGE   @B15_1D
  SUB   AH, byte [BHCPMN_+EBX]
  ADD   AH,3                        { ADD 3 IF BHCPMN(PSIDE)=<3 }

@B15_1D:
  ADD   AH,2                        { BETA=2 }

  XOR   BX,BX
  MOV   BL,[TSUIT_]
  SHL   BX,2
  ADD   BL,[NSIDE_]
  CMP   byte [LEN_+EBX],5           { NEW 5-CARD ? }
  JL    @B15_1F
  CMP   byte [BSUITMN_+EBX],0
  JG    @B15_1F
  MOV   BL,[NSIDE_]
  CMP   byte [DP_+EBX],4            { DP>=4 ? }
  JL    @B15_1F
  INC   AH                          { BETA=3 }

@B15_1F:
  MOV   BL,[LLEVEL_]
  MOV   AL,[TSUIT_]
  CMP   AL,[LSUIT_]
  JG    @B15_1G
  INC   BL

@B15_1G:
  CMP   AH, byte [LEVTBL1_+EBX]     { TP(NSIDE)+LPT(NSIDE)+ }
  JL    @B15_7                      {    BHCPMN(PSIDE)+BETA >= LEVTBL1(LLEVEL) }

  MOV   AL,[ML_]                    { AL: ML+ALPHA }
                                    { ALPHA=0 }
  XOR   BX,BX
  MOV   BL,[TSUIT_]
  SHL   BX,2
  ADD   BL,[NSIDE_]                 { BX: TRUMP SUIT OF NSIDE }
  CMP   byte [LEN_+EBX],5           { NUMBER OF TRUMPS IN NSIDE ? }
  JL    @B15_3
  JE    @B15_2
  JMP   @B15_5                      { 6-CARD OR LONGER. }

@B15_2:
  CMP   byte [STRG_+EBX],2          { SURE STOP OR STRONGER 5-CARD ? }
  JL    @B15_3_2
  JMP   @B15_5

@B15_3:
  CMP   byte [LEN_+EBX],4           { NUMBER OF TRUMPS IN NSIDE ? }
  JL    @B15_4
  CMP   byte [STRG_+EBX],2          { SURE STOP OR STRONGER 4-CARD ? }
  JL    @B15_4

@B15_3_2:
  CMP   BX,12                       { SPADE ? }
  JGE   @B15_4
  CMP   byte [LEN_+EBX+4],5         { 5+CARD IN HIGHER RANK? }
  JGE   @B15_5
  CMP   BX,8                        { HEART ? }
  JGE   @B15_4
  CMP   byte [LEN_+EBX+8],5         { 5+CARD IN HIGHER RANK? }
  JGE   @B15_5
  CMP   BX,4                        { DIAMOND ? }
  JGE   @B15_4
  CMP   byte [LEN_+EBX+12],5        { 5+CARD IN HIGHER RANK? }
  JGE   @B15_5

@B15_4:
  ADD   AL,[MLPLUS_]                { ALPHA=MLPLUS-1 }
  DEC   AL

@B15_5:
  CMP   AL,[LLEVEL_]                { ML+ALPHA>=(LLEVEL,LSUIT) }
  JG    @B15_8
  JL    @B15_7
  MOV   AL,[TSUIT_]
  CMP   AL,[LSUIT_]
  JGE   @B15_8

@B15_7:
  XOR   BX,BX
  MOV   BL,[TSUIT_]
  SHL   BX,2
  ADD   BL,[NSIDE_]
  CMP   byte [LEN_+EBX],5           { NUMBER OF TRUMPS IN NSIDE>=5 ? }
  JL    @B15_7_8
  CMP   [LSUIT_],4
  JE    @B15_7_0
  XOR   BX,BX
  MOV   BL,[LSUIT_]
  SHL   BX,2
  ADD   BL,[PSIDE_]
  CMP   byte [EBX+BSUITMN_],6       { PARTNER HAS 6+CARD IN LSUIT ? }
  JGE   @B15_7_8

@B15_7_0:
  MOV   BL,[NSIDE_]
  CMP   byte [EBX+BSUITMN_+12],4    { SPADE IS CALLED? }
  JL    @B15_7_1
  MOV   AH,3
  JMP   @B15_7_4

@B15_7_1:
  CMP   byte [EBX+BSUITMN_+8],4     { HEART IS CALLED? }
  JL    @B15_7_2
  MOV   AH,2
  JMP   @B15_7_4

@B15_7_2:
  CMP   byte [EBX+BSUITMN_+4],4     { DIAMOND IS CALLED? }
  JL    @B15_7_8
  MOV   AH,1

@B15_7_4:
  MOV   AL,[TSUIT_]
  CMP   AH,AL                       { ALREADY BID SUIT>TSUIT? }
  JLE   @B15_7_8
  CMP   AL,[LSUIT_]
  JLE   @B15_7_6
  JMP   @B16

@B15_7_6:
  CMP   AH,[LSUIT_]
  JGE   @B15_7_8
  JMP   @B16

@B15_7_8:
  MOV   [NOTCHNG_],0                { NOTCHNG=0 }
  JMP   @B1

@B15_8:
  CMP   [ML_],6                     { ML<6 ? }
  JGE   @B16
  CALL  @SETFITF
  CMP   [FITFLAG_],1                { REBID ? }
  JNE   @B16
  CMP   [NOTCHNG_],1
  JNE   @B16
  XOR   BX,BX
  MOV   BL,[TSUIT_]
  SHL   BX,2
  ADD   BL,[NSIDE_]
  MOV   AL, byte [EBX+BSUITMN_]
  INC   AL
  CMP   byte [EBX+LEN_],AL          { TRUMP SUIT IS 2+ LONGER THAN ALREADY SHOWN LENGTH? }
  JG    @B16

  MOV   AL,[LSUIT_]                 { IS THERE ANY NEW SUIT FROM LSUIT TO TSUIT }

@B15_9:
  INC   AL
  CMP   AL,4
  JL    @B15_10
  MOV   AL,0

@B15_10:
  CMP   AL,[TSUIT_]
  JE    @B16
  CALL  @NEWSUITL
  CMP   AH,1
  JNE   @B15_9
                                    { AL: NEW SUIT }
  CMP   [TSUIT_],AL
  JG    @B15_12
  DEC   [ML_]                       { ML=ML-1 IF NEW SUIT>TSUIT }
  DEC   [ML2_]

@B15_12:                            { ADJUST RL }
  CMP   AL,2
  JGE   @B15_14
  CMP   [ML_],5                     { MINOR }
  JGE   @B15_13
  MOV   [RL_],0
  MOV   [RL2_],0
  JMP   @B15_16

@B15_13:
  MOV   [RL_],5
  MOV   [RL2_],5
  JMP   @B15_16

@B15_14:                            { MAJOR }
  CMP   [ML_],4
  JGE   @B15_15
  MOV   [RL_],0
  MOV   [RL2_],0
  JMP   @B15_16

@B15_15:
  MOV   [RL_],4
  MOV   [RL2_],4

@B15_16:
  MOV   [TSUIT_],AL                 { TSUIT=TSUIT2=NEW SUIT }
  MOV   [TSUIT2_],AL

{***********************************************************}

@B16:
  CMP   [LLEVEL_],6                 { LLEVEL>=6 ? }
  JL    @B18
  MOV   AL,[LLEVEL_]
  CMP   [RL_],AL
  JG    @B18
  JE    @B17
  JMP   @C1

@B17:
  MOV   AL,[TSUIT_]
  CMP   AL,[LSUIT_]
  JGE   @B18
  JMP   @C1

@B18:
  XOR   BX,BX
  MOV   BL,[TSUIT_]
  SHL   BX,2
  ADD   BL,[NSIDE_]
  CMP   byte [EBX+LEN_],3           { 3-CARD OR LONGER IN TSUIT ? }
  JGE   @B18_2
  MOV   AL, byte [EBX+LEN_]
  XOR   BX,1
  ADD   AL, byte [EBX+PSUITMN_]     { 2-CARD OR LESS TRUMP AND }
  CMP   AL,8                        { LEN(NSIDE,TSUIT)+PSUITMN(PSIDE,TSUIT)=<8? }
  JG    @B18_2
  JMP   @B19

@B18_2:
  MOV   BL,[NSIDE_]
  CMP   byte [EBX+DP_],2            { DP<=2 (NO SINGLETON) ? }
  JG    @B18_5
  MOV   AL,[LSIDE_]
  CMP   AL,[PSIDE_]
  JNE   @B18_5
  CMP   [LSUIT_],4
  JNE   @B18_5
  CMP   [LLEVEL_],3                 { PARTNER BIDS 3NT? }
  JNE   @B18_5
  CMP   [DBL_],0
  JNE   @B18_5

  MOV   BL,[TSUIT_]
  SHL   BX,2
  ADD   BL,[NSIDE_]
  CMP   byte [EBX+LEN_],6           { 6-CARD ? }
  JNE   @B18_3
  MOV   BL,[TSUIT_]
  SHL   BX,2
  ADD   BL,[PSIDE_]
  CMP   byte [EBX+BSUITMN_],2       { PARTNER GURANTEES AT MOST 2-CARD ? }
  JLE   @B19

@B18_3:
  MOV   BL,[TSUIT_]
  SHL   BX,2
  ADD   BL,[NSIDE_]
  MOV   AL, byte [EBX+LEN_]
  MOV   BL,[TSUIT_]
  SHL   BX,2
  ADD   BL,[PSIDE_]
  ADD   AL, byte [EBX+PSUITMN_]
  CMP   AL,8                        { LEN(NSIDE,TSUIT)+PSUITMN(PSIDE,TSUIT)<8 }
  JL    @B19                        { FIT MAY BE A 7-CARD ? }

@B18_5:
  CMP   [TSUIT_],2                  { TSUIT>=2 ? }
  JL    @B19
  CALL  @SETFITF
  CMP   [FITFLAG_],3                { FITFLAG=3 ? }
  JNE   @B19
  CMP   [NOTSURE_],0                { NOTSURE=0 ? }
  JNE   @B19

                                    { / ML<4 BUT HAS 25+HCP  ==> TRY 3NT / }
  CMP   [ML_],3
  JG    @B18_7
  XOR   BX,BX
  MOV   BL,[NSIDE_]
  MOV   AL, byte [HCP_+EBX]
  ADD   AL, byte [LPT_+EBX]         { ADD LPT(NSIDE) TO HCP }

@B18_6:
  XOR   BX,1
  ADD   AL, byte [BHCPMN_+EBX]
  CMP   AL,25                       { 25=<HCP(NSIDE)+BHCPMN(PARTNER) ? }
  JGE   @B19

                                    { / JUST 8-CARD FIT AND 22-26HCP ==> TRY NT / }
@B18_7:
  CMP   [TEAMMODE_],0               { TEAMMODE=1 ? }
  JE    @E1
  MOV   BL,[NSIDE_]
  CMP   byte [EBX+DP_],0            { DP=0 ? }
  JNE   @E1
  MOV   BL,[PSIDE_]
  CMP   byte [EBX+BDPMN_],0         { BDPMN(PSIDE)=0 ? }
  JNE   @E1
  MOV   BL,[TSUIT_]
  SHL   BX,2
  ADD   BL,[NSIDE_]
  MOV   AL, byte [EBX+LEN_]
  XOR   BX,1
  ADD   AL, byte [EBX+LEN_]         { JUST 8-CARD FIT ? }
  CMP   AL,8                        { LEN(TSUIT,NSIDE)+LEN(TSUIT,PARTNER)=8 ? }
  JNE   @E1
  MOV   AL, byte [EBX+BSUITMN_]
  XOR   BX,1
  ADD   AL, byte [EBX+BSUITMN_]
  CMP   AL,8                        { ALREADY AGREED 8-CARD FIT ? }
  JNE   @E1


  MOV   BL,[PSIDE_]
  MOV   DH, byte [EBX+BTPMN_]
  MOV   DL,DH
  SHL   DL,3
  SUB   DL,DH
  SHR   DL,3
  CMP   DL, byte [EBX+BHCPMN_]
  JGE   @B18_7_2
  MOV   DL, byte [EBX+BHCPMN_]

@B18_7_2:
  MOV   BL,[NSIDE_]
  MOV   AL, byte [HCP_+EBX]
  ADD   AL, byte [LPT_+EBX]         { ADD LPT(NSIDE) TO HCP }

@B18_8:
  ADD   AL,DL
  SUB   AL,[ADDHCP_]
  CMP   AL,22                       { 22=<HCP(NSIDE)+LPT(NSIDE)+ }
  JL    @E1                         { max(BHCPMN(PSIDE),7/8*BTPMN(PSIDE))-ADDHCP }
                                    { =< 26-ALPHA+BETA-GAMMA ? }
  MOV   BL,[TSUIT_]
  SHL   BX,2
  ADD   BL,[NSIDE_]
  CMP   byte [EBX+STRG_],1          { BETA=1 IF TRUMP STRENGTH=<1 ? }
  JG    @B18_8_2
  DEC   AL

@B18_8_2:
  MOV   BL,[NSIDE_]
  CMP   byte [EBX+D4333_],1         { 4333 ? }
  JE    @B18_9

  MOV   BL,[TSUIT_]
  SHL   BX,2
  ADD   BL,[NSIDE_]
  CMP   byte [EBX+LEN_],4           { 4-4 FIT ? }
  JNE   @B18_8_4
  CMP   [BIDNT_],1                  { PARTNER BID NOTRUMP ? }
  JNE   @B18_8_4
  JMP   @B18_9                      { ALPHA=0 IF 4333 OR 4-4 FIT AND PARTNER BID NOTRUMP }

@B18_8_4:
  INC   AL                          { ALPHA=1 OTHERWISE }

@B18_9:
  MOV   BL,[PSIDE_]
  MOV   DH, byte [EBX+BTPMN_]
  MOV   DL,DH
  SHL   DL,3
  SUB   DL,DH
  SHR   DL,3
  CMP   DL, byte [EBX+BHCPMN_]
  JGE   @B18_9_2
  MOV   DL, byte [EBX+BHCPMN_]

@B18_9_2:
  MOV   DH, byte [EBX+BTPMN_]
  SUB   DH, DL
  JS    @B18_10
  ADD   AL,DH                       { GAMMA=BTPMN(PSIDE)-                      }
                                    {       max(7/8*BTPMN(PSIDE),BHCPMN(PSIDE))}
@B18_10:
  CMP   AL,26
  JG    @E1
  JMP   @B19


@B19:
  CMP   [RL_],6                     { RL>=6 ? }
  JL    @C1
  CALL  @SETFITF
  CMP   [FITFLAG_],3                { FITFLAG=3 ? }
  JNE   @C1
  CMP   [NOTSURE_],0                { NOTSURE=0 ? }
  JNE   @C1
  JMP   @E1

 {         *** SUIT OR NORUMP ? *** }

@C1:
  CALL  @STPCHECK
  CMP   [SURESTOP_],1
  JE    @C4                         { NOTRUMP BID }
  CMP   [TSUIT_],2                  { TSUIT>=2 ? }
  JL    @C1_2
  CALL  @SETFITF
  CMP   [FITFLAG_],3                { FITFLAG=3 ? }
  JNE   @C1_1
  CMP   [NOTSURE_],0                { NOTSURE=0 ? }
  JNE   @C1_1
  JMP   @E1                         { SUIT BID }

@C1_1:
  CMP   [NOTCHNG_],1                { NOTCHNG=1 ? }
  JNE   @C1_2
  XOR   BX,BX
  MOV   BL,[TSUIT_]
  SHL   BX,2
  ADD   BL,[NSIDE_]
  MOV   AL, byte [EBX+LEN_]
  CMP   AL,5                        { 5+ MAJOR ? }
  JL    @C1_2
  SUB   AL,2
  CMP   AL, byte [EBX+BSUITMN_]     { +2 CARDS LONGER THAN ALREADY SHOWN LENGTH ? }
  JGE   @E1                         { SUIT BID }

@C1_2:
  CMP   [STP_],0                    { STP=0 ? }
  JE    @C1_3
  CMP   [BID2_],1                   { BID2=1 ? }
  JNE   @C4

@C1_3:
  CMP   [STPFLG_],0
  JE    @C4                         { NOTRUMP BID }

  CMP   [FITFLAG_],3                { FITFLAG=3 ? }
  JE    @E1                         { --> SUIT BID }

                                    { /***** FORCING PASS CHECK *****/ }
  CMP   [STPFLG_],2                 { STOPPER IN OPP SUIT ? }
  JE    @C1_3_12
  CMP   [ST_],2                     { ST=2 (GAME FORCING) ? }
  JNE   @C1_3_12
  CMP   [NSIDE_],0                  { LSIDE IS PREVIOUS PLAYER ? }
  JNE   @C1_3_2
  CMP   [LSIDE_],3
  JE    @C1_3_6
  JMP   @C1_3_12

@C1_3_2:
  CMP   [NSIDE_],1
  JNE   @C1_3_3
  CMP   [LSIDE_],2
  JE    @C1_3_6
  JMP   @C1_3_12

@C1_3_3:
  CMP   [NSIDE_],2
  JNE   @C1_3_4
  CMP   [LSIDE_],0
  JE    @C1_3_6
  JMP   @C1_3_12

@C1_3_4:
  CMP   [LSIDE_],1
  JE    @C1_3_6
  JMP   @C1_3_12

@C1_3_6:
  XOR   BX,BX
  MOV   CX,3                        { CX: SUIT }

@C1_3_8:
  MOV   BL,CL
  SHL   BX,2
  ADD   BL,[NSIDE_]
  CMP   byte [LEN_+EBX],5           { 5-CARD OR LONGER SUIT ? }
  JL    @C1_3_10
  MOV   AL, byte [BSUITMN_+EBX]
  CMP   byte [LEN_+EBX],AL          { EXTRA LENGTH ? }
  JG    @C1_3_12

@C1_3_10:
  DEC   CX
  JNS   @C1_3_8

  MOV   BL,[NSIDE_]
  MOV   AL, byte [EBX+BHCPMN_]
  ADD   AL,2
  CMP   byte [EBX+HCP_S_],AL        { HCP_S(NSIDE)=<BHCPMN(NSIDE)+2 ? }
  JLE   @PASS                       { ==> FORCING PASS }
                                    { /***** END OF FORCING PASS CHECK *****/ }
@C1_3_12:
  CMP   [TSUIT_],2
  JL    @C1_4
  XOR   BX,BX
  MOV   BL,[TSUIT_]
  SHL   BX,2
  ADD   BL,[NSIDE_]
  MOV   AL, byte [EBX+LEN_]
  XOR   BX,1
  ADD   AL, byte [EBX+BSUITMN_]
  CMP   AL,7                        { SURE 7-CARD MAJOR FIT ? }
  JGE   @E1                         { --> SUIT BID }

@C1_4:
  XOR   BX,BX
  MOV   BL,[NSIDE_]
  XOR   BX,1
  CMP   byte [EBX+DP_],2            { PARTNER HAS BALANCED OR SEMI-BALANCED HAND ? }
  JG    @E1                         { --> SUIT BID }
  CMP   [STPFLG_],2                 { NO STOPPER SUIT IS NOT OPPONENT'S SUIT ? }
  JNE   @E1                         { --> SUIT BID }
  MOV   BL,[NSIDE_]
  CMP   byte [EBX+DP_],2            { BALANCED OR SEMI-BALANCED HAND ? }
  JLE   @C4                         { --> NOTRUMP BID }
  JMP   @E1                         { --> SUIT BID }

@C4:
  MOV   [TSUIT_],4
  CALL  ASM_BIDLEV                  { SET NOTRUMP LEVEL. }

  CMP   [RL_],6                     { STOP AT 5NT, OR PASS NATURAL 4NT ? }
  JGE   @C4_0_4
  CMP   [RL2_],6
  JGE   @C4_0_4
  CMP   [TOTHCP_],29                { TOTHCP>=29 ? }
  JL    @C4_0_4
  CMP   [LLEVEL_],5
  JNE   @C4_0_2
  MOV   AL,[LSUIT_]
  CMP   AL,[TSUIT2_]
  JG    @C4_0_1
  CMP   [ML2_],5
  JNE   @C4_0_4
  JMP   @C7                         { --> BID 5-LEVEL SUIT }

@C4_0_1:
  MOV   AL,[ML_]
  INC   AL
  CMP   AL,[ML2_]                   { ML+1>=ML2 ? }
  JL    @C4_0_4
  JMP   @E1                         { SELECT NOTRUMP }

@C4_0_2:
  CMP   [LLEVEL_],4
  JNE   @C4_0_4
  CMP   [LSUIT_],4                  { PARTNER BID 4NT? }
  JNE   @C4_0_4
  MOV   AL,[TSUIT2_]
  MOV   [TSUIT_],AL
  CALL  @SETFITF
  MOV   [TSUIT_],4
  CMP   [NOTSURE_],1                { CHOOSE TO PASS NATURAL 4NT IF NO SURE FIT IN TSUIT2 }
  JE    @E1

@C4_0_4:
  CMP   [RL_],6                     { STOP AT 6NT ? }
  JL    @C4_1
  JE    @C4_0_6
  JMP   @E1                         { SELECT 7NT }

@C4_0_6:
  CMP   [RL2_],6
  JG    @C4_1
  CMP   [LLEVEL_],6
  JNE   @C4_1
  MOV   AL,[LSUIT_]
  CMP   AL,[TSUIT2_]
  JLE   @C4_1
  JMP   @E1                         { SELECT NOTRUMP }

@C4_1:
  XOR   BX,BX
  MOV   BL,[PSIDE_]
  MOV   DH, byte [EBX+BTPMN_]
  CMP   DH,4
  JGE   @C4_1_1
  MOV   DH,4

@C4_1_1:
  MOV   DL,DH
  SHL   DL,3
  SUB   DL,DH
  SHR   DL,3
  CMP   DL, byte [EBX+BHCPMN_]
  JGE   @C4_1_2
  MOV   DL, byte [EBX+BHCPMN_]

@C4_1_2:
  MOV   BL,[NSIDE_]
  ADD   DL, byte [EBX+HCP_]         { DL:P=HCP(NSIDE)+LPT(NSIDE)+                   }
  ADD   DL, byte [EBX+LPT_]         {    max(max(BTPMN(PSIDE),4)*7/8,BHCPMN(PSIDE)) }
  SUB   DL,[DIFFTP_]                { P=P-DIFFTP }

  MOV   [P_],DL
  CMP   [P_],28                     { SLAM INTEREST ? }
  JL    @C4_1_4

  MOV   AL,[TSUIT2_]
  MOV   [TSUIT_],AL                 { TSUIT=TSUIT2 }
  CALL  @CHKCUE
  MOV   [TSUIT_],4                  { RECOVER TSUIT }
  CMP   DL,0
  JE    @C4_1_4
  CMP   AH,2                        { 3C OR LOWER CUEBID IS POSSIBLE ? }
  JE    @C4_1_3
  CMP   DH,0
  JNE   @C4_1_4

@C4_1_3:
  MOV   [TSUIT_],DH                 { MAKE CUE BID OF OPPONENT'S SUIT. }
  JMP   @CHEAP_9D

@C4_1_4:
  MOV   AL,[ML_]
  CMP   AL,[LLEVEL_]                { ML<LLEVEL ? }
  JGE   @C4_8
  CMP   [LLEVEL_],4                 { LLEVEL=4 & LSUIT<>4 ? }
  JNE   @C4_1_5
  CMP   [LSUIT_],4
  JE    @C4_1_5
  JMP   @C7

@C4_1_5:
  CMP   [LLEVEL_],6                 { LLEVEL=6 & LSUIT=4 (6NT) ? }
  JNE   @C4_2
  CMP   [LSUIT_],4
  JNE   @C4_2
  CMP   [RL_],3                     { RL>=3 ? }
  JL    @C4_2
  CMP   [RL2_],6                    { RL=<6 ? }
  JG    @C4_2
  JMP   @E1                         { SELECT NOTRUMP }

@C4_2:
  CMP   [TOTHCP_],31                { TOTHCP>=31 ? }
  JGE   @C4_8

  XOR   BX,BX
  MOV   BL,[LSIDE_]
  CMP   BL,[PSIDE_]
  JNE   @C4_2_2
  CMP   [LLEVEL_],1                 { LAST BID IS NATURAL 1NT ? }
  JNE   @C4_2_2
  CMP   [LSUIT_],4
  JNE   @C4_2_2
  CMP   byte [EBX+BSUITMN_],1
  JL    @C4_2_2
  CMP   byte [EBX+BSUITMN_+4],1
  JL    @C4_2_2
  CMP   byte [EBX+BSUITMN_+8],1
  JL    @C4_2_2
  CMP   byte [EBX+BSUITMN_+12],1
  JL    @C4_2_2
  JMP   @C4_2_4

@C4_2_2:
  ADD   AL,[MLPLUS_]
  INC   AL
  CMP   AL,[LLEVEL_]                { ML+MLPLUS+1<LLEVEL ? }
  JL    @C7
  CMP   [LLEVEL_],3                 { LLEVEL=<3 ? }
  JG    @C7

@C4_2_4:
  MOV   AL,[ML2_]                   { ML2+ALPHA<(LLEVEL,LSUIT) ? }
  CMP   [LSUIT_],4
  JNE   @C4_3
  MOV   AH,[LSIDE_]
  CMP   AH,[PSIDE_]
  JNE   @C4_3
  CMP   [DBL_],1                    { ALPHA=MLPLUS2 IF LSUIT=4   AND }
  JE    @C4_3                       {               LSIDE=PSIDE  AND }
                                    {               DBL<>1           }
  CMP   [TSUIT2_],2
  JGE   @C4_2_6                     { EXCEPTION:                 }
  CMP   [LLEVEL_],3                 { ALPHA=0 IF PARTNER BID 3NT }
  JE    @C4_4                       {            AND TSUIT2=<1   }

@C4_2_6:
  ADD   AL,[MLPLUS2_]
  JMP   @C4_4

@C4_3:
  INC   AL                          { ALPHA=1 OTHERWISE }

@C4_4:
  CMP   AL,[LLEVEL_]
  JG    @C7
  JL    @C4_8
  MOV   AL,[TSUIT2_]
  CMP   AL,[LSUIT_]
  JGE   @C7

@C4_8:
  MOV   AL,[ML2_]                   { ML2<(LLEVEL,LSUIT) ? }
  CMP   AL,[LLEVEL_]
  JG    @C4_9
  JL    @E1
  MOV   AL,[TSUIT2_]
  CMP   AL,[LSUIT_]
  JL    @E1

@C4_9:
  CMP   [SURESTOP_],0               { SURESTOP=0 AND RL=3 AND RL2=5 AND }
  JNE   @C4_10                      { TP(NSIDE)+BTPMN(PSIDE)>=RLPOINT2  }
  CMP   [RL_],3                     { AND TSUIT2 IS SURE FIT ?          }
  JNE   @C4_10
  CMP   [RL2_],5
  JNE   @C4_10
  MOV   AL,[TSUIT2_]
  MOV   [TSUIT_],AL
  CALL  @SETFITF
  MOV   [TSUIT_],4
  CMP   [FITFLAG_],3
  JNE   @C4_10
  XOR   BX,BX
  MOV   BL,[TSUIT2_]
  SHL   BX,2
  ADD   BL,[NSIDE_]
  CMP   byte [EBX+LEN_],3           { TRUMP LENGTH OF NSIDE >= 3 ? }
  JL    @C4_9B
  MOV   BL,[NSIDE_]
  MOV   AL, byte [EBX+TP_]
  JMP   @C4_9D

@C4_9B:
  MOV   BL,[NSIDE_]
  MOV   AL, byte [EBX+HCP_]

@C4_9D:
  MOV   BL,[PSIDE_]
  ADD   AL, byte [EBX+BTPMN_]
  MOV   BL,[TSUIT2_]
  SHL   BX,2
  ADD   BL,[PSIDE_]
  MOV   AH, byte [EBX+LEN_]
  SUB   AH, byte [EBX+BSUITMN_]
  SHR   AH,1
  NEG   AH
  ADD   AH,[RLPOINT2_]              { TP(NSIDE)+BTPMN(PSIDE)>=RLPOINT2 -            }
  CMP   AL,AH                       { (LEN(TSUIT2,PSIDE)-BSUITMN(TSUIT2,PSIDE))/2 ? }
  JGE   @C7

@C4_10:
  MOV   AL,[RL2_]
  CMP   AL,7                        { RL2=7 ? }
  JNE   @C5
  CMP   AL,[RL_]                    { RL2>RL ? }
  JG    @C7

@C5:
  CMP   AL,6                        { RL2=6 ? }
  JNE   @C5_2
  CMP   AL,[RL_]                    { RL2>RL ? }
  JLE   @C8

@C5_2:
  CMP   AL,5                        { RL2=5 ? }
  CMP   AL,[RL_]                    { RL2>RL ? }
  JLE   @C8
                                    { *** CHOOSE TSUIT2 IF TSUIT2 HAS SLAM VALUE *** }
  MOV   AL,[TSUIT2_]                { *** BUT RL2=5 (RESULT OF BSIMULAT)         *** }
  MOV   [TSUIT_],AL
  CALL  @SETFITF
  MOV   [TSUIT_],4
  CMP   [FITFLAG_],3                { TSUIT2 IS SURE FIT ? }
  JNE   @C8
  CMP   [NOTSURE_],1
  JE    @C8

  XOR   BX,BX
  MOV   BL,[TSUIT2_]
  SHL   BX,2
  ADD   BL,[NSIDE_]
  CMP   byte [EBX+LEN_],3           { TRUMP LENGTH OF NSIDE >= 3 ? }
  JL    @C5_3
  MOV   BL,[NSIDE_]
  MOV   AL, byte [EBX+TP_]
  JMP   @C5_4

@C5_3:
  MOV   BL,[NSIDE_]
  MOV   AL, byte [EBX+HCP_]

@C5_4:
  MOV   BL,[PSIDE_]
  ADD   AL, byte [EBX+BTPMN_]
  SUB   AL,4
  CMP   AL,[RLPOINT2_]              { TP(NSIDE)+BTPMN(PSIDE)>=RLPOINT2 + 4 ? }
  JL   @C8

@C7:
  MOV   AL,[TSUIT_]                 { SAVE NT CONTRACT AS 2ND CHOICE }
  MOV   [TSUIT_2ND_],AL
  MOV   AL,[RL_]
  MOV   [RL_2ND_],AL

  MOV   AL,[TSUIT2_]
  MOV   [TSUIT_],AL                 { TSUIT=TSUIT2 }
  CALL  @SETFITF
  MOV   AL,[RL2_]
  MOV   [RL_],AL                    { RL=RL2 }
  MOV   AL,[ML2_]
  MOV   [ML_],AL                    { ML=ML2 }
  MOV   AL,[MLPLUS2_]
  MOV   [MLPLUS_],AL                { MLPLUS=MLPLUS2 }
  MOV   AL,[RLPOINT2_]
  MOV   [RLPOINT_],AL               { RLPOINT=RLPOINT2 }
  MOV   AL,[DIFFTP2_]
  MOV   [DIFFTP_],AL                { DIFFTP=DIFFTP2 }
  JMP   @E1                         { SELECT MINOR. }

@C8:
  CMP   [RL2_],4                    { RL2>=4 (GAME BID) ? }
  JL    @C9
  CMP   [RL_],3                     { RL=3 (3 NOTRUMP) ? }
  JL    @C7
  JG    @C9
  CMP   [RL2_],5
  JNE   @C10
  MOV   AL,[TOTHCP_]
  XOR   BX,BX
  MOV   BL,[NSIDE_]
  ADD   AL, byte [LPT_+EBX]
  CMP   AL,24                       { RL2=5 AND TOTHCP+LPT(NSIDE)=<24 }
  JLE   @C10
  JMP   @E1

@C9:
  MOV   AL,[RL2_]
  CMP   AL,[RL_]                    { RL2=RL ? }
  JE    @C10
  JMP   @E1                         { SELECT NOTRUMP }

@C10:
  CMP   [RL2_],5
  JE    @C10_0_0M
  CMP   [RL2_],0
  JNE   @C10_0_0K
  CMP   [TSUIT2_],2
  JGE   @C10_0_0K
  MOV   AL,[ML_]
  INC   AL
  CMP   [ML2_],AL
  JLE   @C10_0_0M
  JMP   @C10_0_0K
                                    { (RL2=0 AND TSUIT2<=1 AND ML2>ML+1) OR  }
@C10_0_0K:                          { (RL=3 AND RL2=4) OR (6=<RL=RL2)        }
  MOV   AL,[TSUIT2_]
  MOV   [TSUIT_],AL
  CALL  @SETFITF
  MOV   [TSUIT_],4
  CMP   [NOTSURE_],1                { SURE FIT FROM A POINT OF NSIDE'S VIEW }
  JE    @C10_0_0M
  XOR   BX,BX
  MOV   BL,[TSUIT2_]
  SHL   BX,2
  ADD   BL,[NSIDE_]
  MOV   AL, byte [EBX+BSUITMN_]
  CMP   AL, byte [EBX+PSUITMN_]     { NOT SURE FIT FROM A POINT OF PSIDE'S VIEW }
  JG    @C7                         { CHOOSE TRUMP EVEN IF PARTNER BID NOTRUMP  }

@C10_0_0M:
  CMP   [RL_],0                     { RL=0 ? }
  JE    @C10_0_2

  XOR   BX,BX
  MOV   BL,[TSUIT2_]
  SHL   BX,2
  ADD   BL,[NSIDE_]
  MOV   AL, byte [EBX+LEN_]
  XOR   BX,1
  ADD   AL, byte [EBX+LEN_]
  CMP   AL,9                        { 9+ FIT ? }
  JGE   @C10_0_2

  CMP   [SURESTOP_],1               { RL>0 AND SURESTOP=1 ? }
  JNE   @C10_0_1
  MOV   AL,[TSUIT2_]
  MOV   [TSUIT_],AL
  CALL  @SETFITF
  MOV   [TSUIT_],4
  CMP   [NOTSURE_],1                { SELECT NOTRUMP IF NOT SURE FIT }
  JE    @E1

@C10_0_1:
  CMP   [RL2_],5
  JE    @C10_0_8
                                    { / RL2=4,6,7 / }
  CMP   [SURESTOP_],0               { SURESTOP=0 ? }
  JNE   @C10_0_8

  XOR   BX,BX
  MOV   BL,[TSUIT2_]
  SHL   BX,2
  ADD   BL,[NSIDE_]
  MOV   AL, byte [EBX+LEN_]
  XOR   BX,1
  ADD   AL, byte [EBX+BSUITMN_]
  CMP   AL,7                        { 7+ FIT ? }
  JL    @C10_0_8

  XOR   BX,1
  CMP   byte [EBX+LEN_],6           { 6+CARD TRUMP IN EITHER SIDE ? }
  JGE   @C7
  XOR   BX,1
  CMP   byte [EBX+BSUITMN_],6
  JGE   @C7
  JMP   @C10_0_8

@C10_0_2:
  XOR   BX,BX
  MOV   BL,[TSUIT2_]
  SHL   BX,2
  ADD   BL,[NSIDE_]
  CMP   byte [EBX+LEN_],7           { 7+CARD TRUMP ? }
  JGE   @C7

  MOV   DL,[P_]
  MOV   AL,[LSIDE_]                 {  ENOUGH POINTS FOR NOTRUMP? }
  MOV   AH,[NSIDE_]
  SHR   AL,1
  SHR   AH,1
  CMP   AL,AH                       { LSIDE = PARTNER ? }
  JNE   @C10_0_3
  CMP   [LSUIT_],4                  { PARTNER BIDS NOTRUMP? }
  JNE   @C10_0_3
  MOV   AL,[LLEVEL_]
  CMP   [ML_],AL
  JGE   @C10_0_3
  ADD   DL,2                        { DELTA=2 }
  JMP   @C10_0_5

@C10_0_3:
  CMP   [LLEVEL_],1                 { LLEVEL=1 ? }
  JNE   @C10_0_5
  XOR   BX,BX
  MOV   BL,[TSUIT2_]
  SHL   BX,2
  ADD   BL,[NSIDE_]
  MOV   AL, byte [EBX+LEN_]
  XOR   BX,1
  ADD   AL, byte [EBX+BSUITMN_]
  CMP   AL,8                        { SURE 8-CARD FIT ? }
  JGE   @C10_0_5

@C10_0_4:
  ADD   DL,1                        { DELTA=1 }

@C10_0_5:
  CMP   DL,20                       { P>=20-DELTA? IF LLEVEL=1 }
  JGE   @C10_0_6
  JMP   @C7

@C10_0_6:
  CMP   [LLEVEL_],2
  JL    @C10_0_8
  CMP   DL,22                       { P>=22-DELTA? IF LLEVEL=2 }
  JGE   @C10_0_8
  JMP   @C7

@C10_0_8:
  CMP   [RL_],5                     { RL=<5 ? }
  JG    @C10_1
  CMP   [BIDNT_],1                  { BIDNT=1 ? }
  JNE   @C10_1

  XOR   BX,BX
  MOV   BL,[NSIDE_]
  CMP   byte [EBX+DP_],4            { DP=<4 ? }
  JG    @C10_1
  JMP   @C11

@C10_1:
  MOV   AL,7
  CMP   [TSUIT2_],2                 { TSUIT2>=2 ? }
  JL    @C10_2
  SUB   AL,2                        { BETA=2 IF TSUIT2>=2 }

@C10_2:
  XOR   BX,BX
  MOV   BL,[TSUIT2_]
  CMP   byte [EBX+TOTLEN_],10       { GAMMA=1 IF 10+ FIT }
  JL    @C10_2B
  DEC   AL

@C10_2B:
  XOR   BX,BX
  MOV   BL,[TSUIT2_]
  SHL   BX,2
  ADD   BL,[NSIDE_]                 { / BID SIDE / }
  CMP   byte [EBX+LEN_],0
  JE    @C10_2D
  CMP   byte [EBX+LEN_],2
  JL    @C10_2C
  JG    @C10_2F

  ADD   AL,1                        { ALPHA=1 FOR DOUBLETON TRUMP }
  JMP   @C10_2F

@C10_2C:
  ADD   AL,3                        { ALPHA=3 FOR SINGLETON TRUMP }
  JMP   @C10_2F

@C10_2D:
  ADD   AL,5                        { ALPHA=5 FOR VOID TRUMP }

@C10_2F:
  XOR   BX,1                        { / PARTNER SIDE / }
  CMP   byte [EBX+LEN_],0
  JE    @C10_2H
  CMP   byte [EBX+LEN_],2
  JL    @C10_2G
  JG    @C10_3

  ADD   AL,1                        { ALPHA=1 FOR DOUBLETON TRUMP }
  JMP   @C10_3

@C10_2G:
  ADD   AL,3                        { ALPHA=3 FOR SINGLETON TRUMP }
  JMP   @C10_3

@C10_2H:
  ADD   AL,5                        { ALPHA=5 FOR VOID TRUMP }

@C10_3:
  XOR   BX,BX
  MOV   BL,[TSUIT2_]
  SHL   BX,2
  ADD   BL,[NSIDE_]
  CMP   [TSUIT2_],2
  JGE   @C10_4
  CMP   byte [EBX+LEN_],8
  JL    @C10_5
  CMP   byte [EBX+STRG_],5         { 8+ SEMI-SOLID MINOR TRUMP ? }
  JGE   @C10_8
  JMP   @C10_5

@C10_4:
  CMP   byte [EBX+LEN_],7
  JL    @C10_5
  CMP   byte [EBX+STRG_],5         { 7+ SEMI-SOLID MAJOR TRUMP ? }
  JGE   @C10_8

@C10_5:
  MOV   CL,3                        { CL: SUIT NO. }

@C10_6:
  MOV   BL,CL
  SHL   BX,2
  ADD   BL,[NSIDE_]
  CMP   byte [EBX+LEN_],1           { SINGLETON OR VOID ? }
  JG    @C10_7
  XOR   BX,1
  CMP   byte [EBX+BSUITMN_],4       { PARTNER'S REAL SUIT ? }
  JGE   @C10_6_2
  CMP   byte [EBX+BSUITMN_],3
  JNE   @C10_7
  CMP   byte [EBX+LEN_],4
  JL    @C10_7

@C10_6_2:
  ADD   AL,2                        { ALPHA=ALPHA+2 IF PARTNER'S SUIT IS SHORT }

@C10_7:
  DEC   CL
  JNS   @C10_6

@C10_8:
  XOR   BX,BX
  MOV   BL,[NSIDE_]
  MOV   AH, byte [EBX+DP_]
  XOR   BX,1
  ADD   AH, byte [EBX+DP_]
  CMP   AH,AL                       { TOTAL DP>=7+ALPHA-BETA-GAMMA ? }
  JL    @C11
  JMP   @C7

@C11:                               { /(1)/ }
  CMP   [TSUIT2_],2
  JL    @C11_2
  XOR   BX,BX
  MOV   BL,[TSUIT2_]
  SHL   BX,2
  ADD   BL,[NSIDE_]
  CMP   byte [EBX+LEN_],7           { 7+CARD MAJOR ? }
  JL    @C11_2
  CMP   [RL2_],6
  JGE   @C11_1
  CMP   byte [EBX+STRG_],4          { RL2<6 AND GOOD TRUMP SUIT ? }
  JGE   @C7

  SHL   BX,1
  MOV   AX, word [EBX+HAND_]
  TEST  AX,1                        { A ? }
  JNZ   @C7
  AND   AX,7
  CMP   AX,6                        { KQ ? }
  JE    @C7
  MOV   AX, word [EBX+HAND_]
  AND   AX,$1F
  CMP   AX,$1A                      { KJ10 ? }
  JE    @C7
  CMP   AX,$1C                      { QJ10 ? }
  JE    @C7
  MOV   AX, word [EBX+HAND_]
  AND   AX,$7F
  CMP   AX,$6A                      { KJ98 ? }
  JE    @C7
  CMP   AX,$72                      { K1098 ? }
  JE    @C7
  CMP   AX,$6C                      { QJ98 ? }
  JE    @C7
  CMP   AX,$74                      { Q1098 ? }
  JE    @C7
  CMP   AX,$78                      { J1098 ? }
  JE    @C7
  JMP   @C11_2

@C11_1:
  CMP   byte [EBX+STRG_],5          { RL2>=6 AND SEMI-SOLID TRUMP SUIT ? }
  JL    @C11_2
  JMP   @C7

@C11_2:                             { /(2)/ }
  CMP   [RL_],0
  JNE   @C11_6
  MOV   AL,[ML2_]
  CMP   AL,[ML_]
  JLE   @C11_6
  CMP   [P_],21
  JG    @C11_6
  XOR   BX,BX
  MOV   BL,[NSIDE_]
  CMP   byte [EBX+DP_],3            { DP>=3 ? }
  JL    @C11_6
  MOV   BL,[TSUIT2_]
  SHL   BX,2
  ADD   BL,[NSIDE_]
  MOV   AL, byte [EBX+LEN_]
  XOR   BX,1
  ADD   AL, byte [EBX+PSUITMN_]
  CMP   AL,8                        { SURE 8-CARD FIT ? }
  JL    @C11_6
  JMP   @C7

@C11_6:                             { /(3)/ }
  CMP   [RL_],0
  JNE   @C11_8
  MOV   AL,2
  ADD   AL,[SURESTOP_]

  CMP   [LSUIT_],4                  { OUR SIDE NOTRUMP BID IS DOUBLED ? }
  JNE   @C11_6_4
  CMP   [DBL_],0
  JE    @C11_6_4
  MOV   AH,[LSIDE_]
  CMP   AH,[NSIDE_]
  JE    @C11_6_2
  CMP   AH,[PSIDE_]
  JNE   @C11_6_4

@C11_6_2:
  MOV   AH,[ML_]                    { ML>=LLEVEL }
  CMP   AH,[LLEVEL_]
  JGE   @C11_7

@C11_6_4:
  CMP   [NOTCHNG_],0
  JE    @C11_7
  SUB   AL,[NOTCHNG_]
  CMP   [TSUIT2_],1
  JLE   @C11_6_6
  SUB   AL,[NOTCHNG_]

@C11_6_6:
  CMP   [P_],21                     { P=<21 ? }
  JLE   @C11_7
  XOR   BX,BX
  MOV   BL,[TSUIT2_]
  SHL   BX,2
  ADD   BL,[NSIDE_]
  CMP   byte [EBX+LEN_],5           { TSUIT2 IS 5+CARD NEW SUIT ? }
  JL    @C11_6_8
  CMP   byte [EBX+BSUITMN_],0
  JE    @C11_7

@C11_6_8:
  INC   AL                          { DELTA=1 }

@C11_7:
  ADD   AL,[ML_]
  CMP   [ML2_],AL                   { ML2>=ML+2+SURESTOP-GAMMA*NOTCHNG }
  JL    @C11_8
  JMP   @C7

@C11_8:
  JMP   @E1                         { SELECT NOTRUMP. }

 {         *** NO SUIT FIT *** }

@D1:
  CMP   [TOTHCP_],37                { TOTHCP>=37 ? }
  JL    @D1_1
  JMP   @D12

@D1_1:
  CMP   [STP_],0                    { STP=0 ? }
  JE    @D2
  CMP   [BID2_],1                   { BID2=1 ? }
  JE    @D2
  JMP   @D12

@D2:
  CALL  @STPCHECK
  CMP   [STPFLG_],0                 { STOPPERS IN ALL SUIT ? }
  JE    @D12                        { --> NOTRUMP }
  CMP   [STPFLG_],2
  JE    @D2_1
                                    { /***** FORCING PASS CHECK *****/ }
  CMP   [ST_],2                     { ST=2 (GAME FORCING) ? }
  JNE   @D2_2
  CMP   [NSIDE_],0                  { LSIDE IS PREVIOUS PLAYER ? }
  JNE   @D2_0_2
  CMP   [LSIDE_],3
  JE    @D2_0_6
  JMP   @D2_2

@D2_0_2:
  CMP   [NSIDE_],1
  JNE   @D2_0_3
  CMP   [LSIDE_],2
  JE    @D2_0_6
  JMP   @D2_2

@D2_0_3:
  CMP   [NSIDE_],2
  JNE   @D2_0_4
  CMP   [LSIDE_],0
  JE    @D2_0_6
  JMP   @D2_2

@D2_0_4:
  CMP   [LSIDE_],1
  JE    @D2_0_6
  JMP   @D2_2

@D2_0_6:
  XOR   BX,BX
  MOV   CX,3                        { CX: SUIT }

@D2_0_8:
  MOV   BL,CL
  SHL   BX,2
  ADD   BL,[NSIDE_]
  CMP   byte [LEN_+EBX],5           { 5-CARD OR LONGER SUIT ? }
  JL    @D2_0_10
  MOV   AL, byte [BSUITMN_+EBX]
  CMP   byte [LEN_+EBX],AL          { EXTRA LENGTH ? }
  JG    @D2_2

@D2_0_10:
  DEC   CX
  JNS   @D2_0_8

  MOV   BL,[NSIDE_]
  MOV   AL, byte [EBX+BHCPMN_]
  ADD   AL,2
  CMP   byte [EBX+HCP_S_],AL        { HCP_S(NSIDE)=<BHCPMN(NSIDE)+2 ? }
  JLE   @PASS                       { ==> FORCING PASS }
  JMP   @D2_2                       { /***** END OF FORCING PASS CHECK *****/ }

@D2_1:
  MOV   AL,[LSIDE_]
  CMP   AL,[PSIDE_]
  JNE   @D2_2
  CMP   [LSUIT_],4
  JNE   @D2_2
  CMP   [LLEVEL_],3                 { PARTNER BID 3NT ? }
  JNE   @D2_2
  XOR   BX,BX
  MOV   BL,[NSIDE_]
  CMP   byte [EBX+DP_],4            { DP(NSIDE)=<4 ? }
  JG    @D2_2
  JMP   @D12                        { --> NOTRUMP }

@D2_2:
  MOV   [MLNT_],$FC                 { MLNT=-4 }
  XOR   BX,BX
  MOV   BL,3
  SHL   BX,2
  ADD   BL,[NSIDE_]
  MOV   AL, byte [EBX+LEN_]
  XOR   BX,1
  ADD   AL, byte [EBX+BSUITMN_]
  CMP   AL,7                        { SURE 7-CARD SPADE FIT ? }
  JGE   @D13_2                      { --> SUIT BID }
  MOV   BL,2
  SHL   BX,2
  ADD   BL,[NSIDE_]
  MOV   AL, byte [EBX+LEN_]
  XOR   BX,1
  ADD   AL, byte [EBX+BSUITMN_]
  CMP   AL,7                        { SURE 7-CARD HEART FIT ? }
  JGE   @D13_2                      { --> SUIT BID }

  XOR   BX,BX
  MOV   BL,[NSIDE_]
  XOR   BX,1
  CMP   byte [EBX+DP_],2            { PARTNER HAS BALANCED OR SEMI-BALANCED HAND ? }
  JG    @D13_2                      { --> SUIT BID }
  CMP   [STPFLG_],2                 { NO STOPPER SUIT IS NOT OPPONENT'S SUIT ? }
  JNE   @D13_2
  MOV   BL,[NSIDE_]
  CMP   byte [EBX+DP_],2            { BALANCED OR SEMI-BALANCED HAND ? }
  JLE   @D12                        { --> NOTRUMP BID }
  JMP   @D13_2

@D12:
  MOV   [TSUIT_],4                  { TSUIT=4 }
  CALL  ASM_BIDLEV
  MOV   AL,[ML_]
  MOV   [MLNT_],AL                  { MLNT=ML }
  CMP   AL,[LLEVEL_]                { ML<LLEVEL ? }
  JGE   @E1
  CMP   [TOTHCP_],29                { TOTHCP>=29 ? }
  JL    @D13
  CMP   [LLEVEL_],5                 { STOP AT 5NT ? }
  JNE   @D13
  JMP   @E1


@D13:
  INC   AL
  ADD   AL,[MLPLUS_]
  CMP   AL,[LLEVEL_]                { ML+MLPLUS+1>=LLEVEL ? }
  JL    @D13_2
  CMP   [LSUIT_],4                  { PARTNER BID NOTRUMP ? }
  JE    @E1
  CMP   [LLEVEL_],3                 { LLEVEL<=3 ? }
  JG    @D13_2
  CMP   [ST_],1                     { ST=1 (FORCING) ? }
  JE    @E1
  CMP   [ST_],2                     { ST=2 (GAME FORCING) ? }
  JE    @E1

@D13_2:
  MOV   [FIT_TOTLEN_],0
  MOV   [DOUBLED_SUIT_],4          { CURRENTLY DOUBLED SUIT }
  CMP   [DBL_],1
  JNE   @D13_6
  MOV   DL,[LSIDE_]
  CMP   DL,[NSIDE_]
  JE    @D13_4
  CMP   DL,[PSIDE_]
  JNE   @D13_6

@D13_4:
  XOR   DX,DX
  MOV   DL,[LSUIT_]
  MOV   [DOUBLED_SUIT_],DX

@D13_6:
  MOV   SI,3

{ ***** LOOP A *****     SI = 3, 2, 1, 0 (SUIT) }

@D14:
  XOR   BX,BX
  MOV   BL,[NSIDE_]
  CMP   byte [EBX+BTPMN_],6         { ALREADY SHOW STRENGTH ? }
  JL    @D14_1
  CMP   [DOUBLED_SUIT_],SI
  JE    @D14_1

  MOV   BX,SI
  SHL   BX,2
  ADD   BL,[NSIDE_]
  XOR   BX,2
  CMP   byte [EBX+BSUITMN_],3       { AVOID OPP'S BID SUIT OR DOUBLED SUIT }
  JGE   @D17
  XOR   BX,1
  CMP   byte [EBX+BSUITMN_],3
  JGE   @D17

@D14_1:
  CMP   byte [TOTLEN_+ESI],6        { 6-CARD OR LESS FIT ? }
  JLE   @D17
  CMP   byte [TOTLEN_+ESI],8        { 7 OR 8-CARD FIT ? }
  JLE   @D14_2
  JMP   @D20                        { 9-CARD OR LONGER FIT CASE. }

@D14_2:
  MOV   BX,SI
  SHL   BX,2
  ADD   BL,[NSIDE_]
  CMP   byte [EBX+LEN_],5           { 5-CARD OR LONGER IN NSIDE'S HAND ? }
  JL    @D15
  MOV   AL, byte [EBX+LEN_]
  XOR   BX,1
  ADD   AL, byte [EBX+BSUITMN_]
  XOR   BX,1
  CMP   AL,7                        { SURE 7+ FIT ? }
  JGE   @D16

  MOV   AL, byte [EBX+BSUITMN_]
  CMP   byte [EBX+LEN_],AL
  JLE   @D15
  MOV   AL, byte [EBX+BSUITMN_]
  INC   AL
  CMP   byte [EBX+LEN_],AL
  JG    @D16                        { 2+CARD IN NSIDE }
  CMP   byte [EBX+STRG_],4          { 1+CARD AND STRONGNESS 4 WHEN MINOR }
  JGE   @D16
  CMP   SI,2
  JL    @D15
  CMP   byte [EBX+STRG_],3          { 1+CARD AND STRONGNESS 3 WHEN MAJOR }
  JL    @D15
  JMP   @D16

@D15:
  MOV   BX,SI
  SHL   BX,2
  ADD   BL,[PSIDE_]
  CMP   byte [EBX+BSUITMN_],4       { 5-CARD OR LONGER IN PARTNER'S HAND ? }
  JG    @D16
  CMP   byte [EBX+BSUITMN_],3       { AT LEAST 3 OR 4-CARD IN PARTNER'S HAND ? }
  JL    @D17
  CMP   byte [TOTLEN_+ESI],8        { 8-CARD FIT ? }
  JGE   @D16
  MOV   DH, byte [EBX++BSUITMN_]
  XOR   BX,1
  ADD   DH, byte [EBX+LEN_]
  CMP   DH,7                        { SURE 7-CARD FIT ? }
  JGE   @D16
  JMP   @D17

@D16:
  MOV   DL, byte [TOTLEN_+ESI]      { PREFER LONGER FIT, LONGER SURE FIT }
  MOV   BX,SI
  SHL   BX,2
  ADD   BL,[NSIDE_]
  MOV   DH, byte [EBX+LEN_]
  SUB   BL,[NSIDE_]
  ADD   BL,[PSIDE_]
  CMP   DH, byte [EBX+LEN_]
  JGE   @D16_0
  MOV   CL, byte [EBX+LEN_]
  JMP   @D16_1

@D16_0:
  MOV   CL,DH

@D16_1:
  ADD   DH, byte [EBX+BSUITMN_]
  CMP   byte [EBX+BSUITMN_],0
  JNE   @D16_2
  CMP   byte [EBX+LEN_],2
  JL    @D16_2
  INC   DH                          { ADD 1 SURE FIT IF BSUITMN(PSIDE)=0 }
                                    { AND LEN(PSIDE)>=2 }
@D16_2:
  MOV   CH, byte [EBX+BSUITMN_]
  CMP   CH, byte [EBX+BSUITMX_]
  JE    @D16_2_2
  MOV   CH,1
  JMP   @D16_2_4

@D16_2_2:
  MOV   CH,0

@D16_2_4:
  CMP   [FIT_TOTLEN_],DL
  JG    @D17
  JL    @D16_3
  CMP   [FIT_SURE_],DH
  JG    @D17
  JL    @D16_3
  CMP   [FIT_MORE_],CH
  JG    @D17
  JL    @D16_3
  CMP   [FIT_LONG_],CL
  JGE   @D17

@D16_3:                             { FIND SUIT }
  CMP   [FIT_TOTLEN_],0             { 1ST SUIT ? }
  JE    @D16_4
  MOV   BX,SI
  CMP   BL,[LSUIT_]                 { SAME LEVEL BID IS POSSIBLE ? }
  JGE   @D16_4
  MOV   BL,[FIT_SUIT_]
  CMP   BL,[LSUIT_]
  JGE   @D17

@D16_4:
  MOV   BX,SI
  MOV   [FIT_SUIT_],BL
  MOV   [FIT_TOTLEN_],DL
  MOV   [FIT_SURE_],DH
  MOV   [FIT_MORE_],CH
  MOV   [FIT_LONG_],CL

@D17:
  DEC   SI
  JNS   @D14

{ ***** END OF LOOP A ***** }

  CMP   [FIT_TOTLEN_],0             { FOUND THE SUIT ? }
  JE    @D17_1
  XOR   BX,BX
  MOV   BL,[FIT_SUIT_]
  MOV   SI,BX
  JMP   @D20

@D17_1:
  XOR   BX,BX
  MOV   BL,[NSIDE_]
  CMP   byte [EBX+DP_],0            { TOTAL DP>0 ? }
  JG    @D17_2
  MOV   BL,[PSIDE_]
  CMP   byte [EBX+DP_],0            { TOTAL DP>0 ? }
  JG    @D17_2
  CMP   [STP_],0                    { STP=0 ? }
  JE    @D17_2
  CMP   [LLEVEL_],4                 { LLEVEL=4 ? }
  JE    @D17_2
  MOV   [TSUIT_],4                  { TSUIT=4 }
  CALL  asm_BIDLEV
  JMP   @E1

@D17_2:
  MOV   AL,[PSIDE_]
  CMP   [OPENSIDE_],AL             { PARTNER IS OPENER ?}
  JNE   @D17_5
  MOV   DL,[OPENSUIT_]
  CMP   DL,[LSUIT_]
  JL    @D17_5
  CMP   DL,3
  JE    @D17_3
  CMP   DL,2
  JNE   @D17_5

@D17_3:                            {*** (1) ***}
  XOR   BX,BX
  MOV   BL,DL
  SHL   BX,2
  ADD   BL,[PSIDE_]
  MOV   DH, byte [EBX+BSUITMN_]
  MOV   BL,DL
  SHL   BX,2
  ADD   BL,[NSIDE_]
  ADD   DH, byte [EBX+LEN_]
  CMP   DH,7                       { 7-CARD FIT IN OPENER'S MAJOR ? }
  JL    @D17_5
  MOV   [TSUIT_],DL
  JMP   @D22

{ ***** TRUMP SEARCH LOOP: AVOIDOPP=1, 0 *************** }

@D17_5:
  MOV   [AVOIDOPP_],1              { AVOID OPPONENT SUIT }

@D17_6:
  XOR   DX,DX
  MOV   DL,[LSUIT_]
  CMP   DX,4
  JNE   @D17_7
  XOR   DX,DX

@D17_7:
  MOV   SI,DX                       { SI = LSUIT, LSUIT+1, LSUIT+2, LSUIT+3 }
                                    {*** (2) ***}
@D17_7_1:
  CMP   [AVOIDOPP_],0
  JE    @D17_7_2
  CMP   [DOUBLED_SUIT_],SI
  JE    @D17_7_2

  MOV   BX,SI
  SHL   BX,2
  ADD   BL,[NSIDE_]
  XOR   BX,2
  CMP   byte [EBX+BSUITMN_],3       { OPP'S BID SUIT OR DOUBLED ? }
  JGE   @D17_7_5
  XOR   BX,1
  CMP   byte [EBX+BSUITMN_],3
  JGE   @D17_7_5

@D17_7_2:
  CMP   SI,2                        { MAJOR SUIT ? }
  JL    @D17_7_5
  MOV   BX,SI
  SHL   BX,2
  ADD   BL,[PSIDE_]
  MOV   CL, byte [EBX+BSUITMN_]
  XOR   BX,1
  MOV   CH, byte [EBX+LEN_]
  ADD   CL,CH
  CMP   CL,7                        { 7-CARD OR LONGER SURE FIT ? }
  JL    @D17_7_5
  CMP   CH, byte [EBX+BSUITMN_]     { ALREADY SHOWN ? }
  JG    @D20

@D17_7_5:
  INC   SI
  CMP   SI,4
  JNE   @D17_7_6
  XOR   SI,SI

@D17_7_6:
  CMP   SI,DX
  JNE   @D17_7_1
                                    {*** (3) ***}
  MOV   BX,DX
  SHL   BX,2
  ADD   BL,[NSIDE_]
  CMP   byte [EBX+BSUITMN_],3
  JL    @D17_7_9
  XOR   BX,1
  CMP   byte [EBX+BSUITMN_],3       { BOTHSIDE GUARANTEE 3-CARD IN LSUIT ? }
  JL    @D17_7_9
  MOV   CL, byte [EBX+LEN_]
  XOR   BX,1
  ADD   CL, byte [EBX+LEN_]
  CMP   CL,7                        { 7-CARD FIT IN LSUIT ? }
  JL    @D17_7_9
  MOV   SI,DX
  JMP   @D20

@D17_7_9:
  MOV   SI,DX                       { SI = LSUIT, LSUIT+1, LSUIT+2, LSUIT+3 }
                                    {*** (4) ***}
@D17_8:
  CMP   [AVOIDOPP_],0
  JE    @D17_8_2
  CMP   [DOUBLED_SUIT_],SI
  JE    @D17_8_2

  MOV   BX,SI
  SHL   BX,2
  ADD   BL,[NSIDE_]
  XOR   BX,2
  CMP   byte [EBX+BSUITMN_],3       { OPP'S BID SUIT OR DOUBLED ? }
  JGE   @D17_8_4
  XOR   BX,1
  CMP   byte [EBX+BSUITMN_],3
  JGE   @D17_8_4

@D17_8_2:
  CMP   byte [TOTLEN_+ESI],7        { 7-CARD FIT ? }
  JL    @D17_8_4
  MOV   BX,SI
  SHL   BX,2
  ADD   BL,[NSIDE_]
  CMP   byte [EBX+LEN_],4           { 4-CARD OR LONGER IN NSIDE'S HAND ? }
  JL    @D17_8_4
  MOV   CL, byte [EBX+BSUITMN_]
  CMP   byte [EBX+LEN_],CL          { ADDITIONAL LENGTH? }
  JG    @D20

@D17_8_4:
  INC   SI
  CMP   SI,4
  JNE   @D17_8_6
  XOR   SI,SI

@D17_8_6:
  CMP   SI,DX
  JNE   @D17_8

  MOV   SI,DX                       { SI = LSUIT, LSUIT+1, LSUIT+2, LSUIT+3 }
                                    {*** (5) ***}
@D17_9:
  CMP   [AVOIDOPP_],0
  JE    @D17_9_2
  CMP   [DOUBLED_SUIT_],SI
  JE    @D17_9_2

  MOV   BX,SI
  SHL   BX,2
  ADD   BL,[NSIDE_]
  XOR   BX,2
  CMP   byte [EBX+BSUITMN_],3       { OPP'S BID SUIT OR DOUBLED ? }
  JGE   @D17_9_4
  XOR   BX,1
  CMP   byte [EBX+BSUITMN_],3
  JGE   @D17_9_4

@D17_9_2:
  CMP   byte [TOTLEN_+ESI],7        { 7-CARD FIT ? }
  JL    @D17_9_4
  MOV   BX,SI
  SHL   BX,2
  ADD   BL,[PSIDE_]
  CMP   byte [EBX+BSUITMN_],3       { 3-CARD OR LONGER IN PARTNER'S HAND ? }
  JL    @D17_9_3
  MOV   BX,SI
  SHL   BX,2
  ADD   BL,[NSIDE_]
  CMP   byte [EBX+LEN_],3           { 3-CARD OR LONGER IN NSIDE'S HAND ? }
  JGE   @D20

@D17_9_3:
  MOV   BX,SI
  SHL   BX,2
  ADD   BL,[NSIDE_]
  CMP   byte [EBX+LEN_],5           { 5-CARD OR LONGER IN NSIDE'S HAND ? }
  JGE   @D20

@D17_9_4:
  INC   SI
  CMP   SI,4
  JNE   @D17_9_6
  XOR   SI,SI

@D17_9_6:
  CMP   SI,DX
  JNE   @D17_9

  MOV   SI,DX                       { SI = LSUIT, LSUIT+1, LSUIT+2, LSUIT+3 }
                                    {*** (6) ***}
@D17_10:
  CMP   [AVOIDOPP_],0
  JE    @D17_10_2
  CMP   [DOUBLED_SUIT_],SI
  JE    @D17_10_2

  MOV   BX,SI
  SHL   BX,2
  ADD   BL,[NSIDE_]
  XOR   BX,2
  CMP   byte [EBX+BSUITMN_],3       { OPP'S BID SUIT OR DOUBLED ? }
  JGE   @D17_11
  XOR   BX,1
  CMP   byte [EBX+BSUITMN_],3
  JGE   @D17_11

@D17_10_2:
  CMP   byte [TOTLEN_+ESI],7        { 7-CARD FIT ? }
  JL    @D17_11
  MOV   BX,SI
  SHL   BX,2
  ADD   BL,[NSIDE_]
  CMP   byte [EBX+LEN_],4           { 4-CARD OR LONGER IN NSIDE'S HAND ? }
  JGE   @D20

@D17_11:
  INC   SI
  CMP   SI,4
  JNE   @D17_11B
  XOR   SI,SI

@D17_11B:
  CMP   SI,DX
  JNE   @D17_10


  MOV   SI,DX                       { SI = LSUIT, LSUIT+1, LSUIT+2, LSUIT+3 }
                                    {*** (7) ***  SEARCH ANY 8+CARD FIT. }
@D19:
  CMP   [AVOIDOPP_],0
  JE    @D19_0
  CMP   [DOUBLED_SUIT_],SI
  JE    @D19_0

  MOV   BX,SI
  SHL   BX,2
  ADD   BL,[NSIDE_]
  XOR   BX,2
  CMP   byte [EBX+BSUITMN_],3       { OPP'S BID SUIT OR DOUBLED ? }
  JGE   @D19_1
  XOR   BX,1
  CMP   byte [EBX+BSUITMN_],3
  JGE   @D19_1

@D19_0:
  CMP   byte [TOTLEN_+ESI],8        { 8-CARD FIT ? }
  JGE   @D20

@D19_1:
  INC   SI
  CMP   SI,4
  JNE   @D19_1B
  XOR   SI,SI

@D19_1B:
  CMP   SI,DX
  JNE   @D19

  MOV   SI,DX                       { SI = LSUIT, LSUIT+1, LSUIT+2, LSUIT+3 }
                                    {*** (8) ***  SEARCH ANY 7+CARD FIT. }
@D19_2:
  CMP   [AVOIDOPP_],0
  JE    @D19_2B
  CMP   [DOUBLED_SUIT_],SI
  JE    @D19_2B

  MOV   BX,SI
  SHL   BX,2
  ADD   BL,[NSIDE_]
  XOR   BX,2
  CMP   byte [EBX+BSUITMN_],3       { OPP'S BID SUIT OR DOUBLED ? }
  JGE   @D19_3
  XOR   BX,1
  CMP   byte [EBX+BSUITMN_],3
  JGE   @D19_3

@D19_2B:
  CMP   byte [TOTLEN_+ESI],7        { 7-CARD FIT ? }
  JGE   @D20

@D19_3:
  INC   SI
  CMP   SI,4
  JNE   @D19_3B
  XOR   SI,SI

@D19_3B:
  CMP   SI,DX
  JNE   @D19_2

  CMP   [AVOIDOPP_],0
  JE    @D19_5

  XOR   BX,BX
  MOV   BL,[NSIDE_]
  CMP   byte [EBX+BTPMN_],5         { BTPMN(NSIDE)=<5 ? }
  JG    @D19_4
  MOV   [AVOIDOPP_],0               { TRY TO CHOOSE OPPSUIT WHEN BTPMN(NSIDE)=<5 }
  JMP   @D17_6

@D19_4:
  MOV   SI,DX                       { SI = LSUIT, LSUIT+1, LSUIT+2, LSUIT+3 }
                                    { SEARCH ANY 6+CARD FIT WHEN BTPMN(NSIDE)>=6 }
@D19_4A:
  MOV   BX,SI
  SHL   BX,2
  ADD   BL,[NSIDE_]
  XOR   BX,2
  CMP   byte [EBX+BSUITMN_],3       { OPP'S BID SUIT OR DOUBLED ? }
  JGE   @D19_4B
  XOR   BX,1
  CMP   byte [EBX+BSUITMN_],3
  JGE   @D19_4B
  CMP   byte [TOTLEN_+ESI],6        { 6-CARD FIT ? }
  JGE   @D20

@D19_4B:
  INC   SI
  CMP   SI,4
  JNE   @D19_4C
  XOR   SI,SI

@D19_4C:
  CMP   SI,DX
  JNE   @D19_4A

{ ***** END OF TRUMP SEARCH LOOP *************** }

@D19_5:
  MOV   SI,4                        { IMPOSIBLE CASE !!! }

@D20:
  MOV   AX,SI
  MOV   [TSUIT_],AL                 { TRUMP = 7 OR 8-CARD FIT SUIT. }

@D22:
  CALL  asm_BIDLEV

  CMP   [LLEVEL_],3
  JNE   @D23
  MOV   AL,[TSUIT_]
  CMP   AL,[LSUIT_]                 { TSUIT<LSUIT AND LLEVEL=3 ? }
  JGE   @D23
  MOV   AL,[ML_]
  ADD   AL,[MLPLUS_]
  CMP   [MLNT_],AL                  { MLNT>=ML+MLPLUS ? }
  JGE   @D24

@D23:
  CMP   [LLEVEL_],3                 { LLEVEL=3 AND MLNT=2 ? }
  JNE   @D23_2
  CMP   [MLNT_],2
  JE    @D23_4

@D23_2:
  MOV   AH,[PSIDE_]
  CMP   AH,[LSIDE_]                 { LAST BID IS PARTNET'S NT ? }
  JNE   @E1
  CMP   [LSUIT_],4
  JNE   @E1

@D23_4:
  MOV   AL,[ML_]
  CMP   [MLNT_],AL                  { MLNT>=ML ? }
  JL    @E1

@D24:
  MOV   [TSUIT_],4                  { CHOOSE NOTRUMP BID }
  CALL  asm_BIDLEV

 {         ****** SET FITFLAG ****** }

@E1:
  CALL  @SETFITF

 {         ***** CHANGE TRUMP SUIT ? ***** }

  CMP   [NOTCHNG_],0                { NOTCHNG=0 ? }
  JE    @E1_1
  JMP   @E3_1

@E1_1:
  CMP   [TSUIT_],4                  { NOTRUMP ? }
  JNE   @E1_1_2
  MOV   AL,[TSUIT2_]                { SAVE SUIT CONTRACT AS 2ND CHOICE }
  MOV   [TSUIT_2ND_],AL
  MOV   AL,[RL2_]
  MOV   [RL_2ND_],AL

@E1_1_2:
  CMP   [TSUIT_],1                  { TSUIT=<1 ? }
  JG    @E2
  CMP   [RL_],6                     { RL>=6 ? }
  JGE   @E2
  XOR   BX,BX
  MOV   BL,[TSUIT_]
  SHL   BX,2
  ADD   BL,[PSIDE_]
  MOV   AL, byte [EBX+BSUITMN_]
  XOR   BL,1
  ADD   AL, byte [EBX+LEN_]
  CMP   AL,9                        { 9-CARD OR LONGER TRUMP FIT  AND }
  JL    @E1_2
  MOV   BL,[TSUIT_]
  CMP   byte [TOTSTRG_+EBX],4       { TOTAL STRENGTH>=4  TRUMP FIT ? }
  JGE   @E2

@E1_2:
  MOV   BL,[TSUIT_]
  SHL   BX,2
  ADD   BL,[NSIDE_]
  CMP   byte [EBX+LEN_],7           { NSIDE HANS 7+CARD ? }
  JL    @E1_11
  MOV   AL, byte [EBX+BSUITMN_]
  ADD   AL,2
  CMP   byte [EBX+LEN_],AL          { NSIDE HAS 2 OR MORE EXTRA LENGTH AND }
  JL    @E1_11
  MOV   AL, byte [EBX+LEN_]
  XOR   BL,1
  ADD   AL, byte [EBX+LEN_]
  CMP   AL,10                       { 10-CARD OR LONGER TRUMP FIT }
  JL    @E1_11
  MOV   BL,[TSUIT_]
  CMP   byte [TOTSTRG_+EBX],5       { TOTAL STRENGTH>=5 TRUMP FIT ? }
  JGE   @E2

                                    { CHECK SPADE 7-CARD FIT }
@E1_11:
  XOR   BX,BX
  MOV   BL,[PSIDE_]
  MOV   AL, byte [EBX+BSUITMN_+12]
  MOV   BL,[NSIDE_]
  ADD   AL, byte [EBX+LEN_+12]
  CMP   AL,7
  JL    @E1_11_2
  CMP   byte [TOTSTRG_+3],5
  JL    @E1_12
                                    { FOUND GOOD 7-CARD SPADE FIT  }
  CMP   byte [EBX+LEN_+12],3        { CHECK HEART IF 4-3 SPADE FIT }
  JE    @E1_11_1
  CMP   byte [EBX+LEN_+12],4
  JE    @E1_11_1
  JMP   @E1_11_3

@E1_11_1:
  MOV   BL,[PSIDE_]
  MOV   AL, byte [EBX+BSUITMN_+8]
  MOV   BL,[NSIDE_]
  CMP   byte [EBX+LEN_+8],3
  JE    @E1_11_3
  CMP   byte [EBX+LEN_+8],4
  JE    @E1_11_3
  ADD   AL, byte [EBX+LEN_+8]
  CMP   AL,7
  JGE   @E1_11_1B
  MOV   BL,[NSIDE_]
  CMP   byte [EBX+BSUITMN_+8],5
  JG    @E1_11_3
  CMP   byte [EBX+LEN_+8],6
  JL    @E1_11_3

@E1_11_1B:
  CMP   byte [TOTSTRG_+2],5
  JL    @E1_11_3
  MOV   BX,2                        { BX: HEART (5-2 FIT OR 6+) }
  JMP   @E1_14

@E1_11_2:                           { CHECK GOOD 6-CARD SPADE }
  MOV   BL,[NSIDE_]
  CMP   byte [EBX+BSUITMN_+12],5
  JG    @E1_12
  CMP   byte [EBX+LEN_+12],6
  JL    @E1_12
  CMP   byte [TOTSTRG_+3],5
  JL    @E1_12

@E1_11_3:
  MOV   BX,3                        { BX: SPADE }
  JMP   @E1_14

                                    { CHECK 7-CARD HEART FIT }
@E1_12:
  MOV   BL,[PSIDE_]
  MOV   AL, byte [EBX+BSUITMN_+8]
  MOV   BL,[NSIDE_]
  ADD   AL, byte [EBX+LEN_+8]
  CMP   AL,7
  JGE   @E1_13
  MOV   BL,[NSIDE_]
  CMP   byte [EBX+BSUITMN_+8],5
  JG    @E2
  CMP   byte [EBX+LEN_+8],6
  JL    @E2

@E1_13:
  CMP   byte [TOTSTRG_+2],4
  JL    @E2
  MOV   BX,2                        { BX: HEART }

@E1_14:
  CMP   [LLEVEL_],4                 { LLEVEL ? }
  JG    @E2
  JL    @E1_16
  CMP   [LSUIT_],BL                 { LSUIT>FIT MAJOR ? }
  JG    @E2

@E1_16:
  CMP   byte [OPPSUIT_+EBX],1       { OPPONENT'S BID SUIT ? }
  JE    @E2
  MOV   AL,[TSUIT_]
  MOV   [TSUIT2_],AL                { TSUIT2=TSUIT }
  MOV   AL,[RL_]
  MOV   [RL2_],AL                   { RL2=RL }
  MOV   AL,[ML_]
  MOV   [ML2_],AL                   { ML2=ML }
  MOV   AL,[MLPLUS_]
  MOV   [MLPLUS2_],AL               { MLPLUS2=MLPLUS }
  MOV   AL,[RLPOINT_]
  MOV   [RLPOINT2_],AL              { RLPOINT2=RLPOINT }
  MOV   AL,[DIFFTP_]
  MOV   [DIFFTP2_],AL               { DIFFTP2=DIFFTP }

  MOV   [TSUIT_],BL                 { TRUMP=7 OR MORE FIT MAJOR }
  CALL  asm_BIDLEV

  CMP   [ML_],4                     { ML>=4 }
  JGE   @E1_18

  MOV   AL,[TSUIT2_]                { LSUIT>TSUIT2 ? }
  CMP   [LSUIT_],AL
  JLE   @E1_17

  MOV   AL,[ML2_]
  CMP   AL,[LLEVEL_]                { ML2=<LLEVEL ? }
  JG    @E1_16_2
  DEC   AL                          { ALPHA=1 IF ML2=<LLEVEL }
                                    { ALPHA=0 OTHERWISE      }
@E1_16_2:
  CMP   [ML_],AL                    { ML>=ML2-ALPHA ? }
  JL    @E1_17
  JMP   @E1_18
                                    { / RECOVER 5-MINOR CONTRACT / }
@E1_17:
  MOV   AL,[TSUIT2_]
  MOV   [TSUIT_],AL                 { TSUIT=TSUIT2 }
  CALL  @SETFITF
  MOV   AL,[RL2_]
  MOV   [RL_],AL                    { RL=RL2 }
  MOV   AL,[ML2_]
  MOV   [ML_],AL                    { ML=ML2 }
  MOV   AL,[MLPLUS2_]
  MOV   [MLPLUS_],AL                { MLPLUS=MLPLUS2 }
  MOV   AL,[RLPOINT2_]
  MOV   [RLPOINT_],AL               { RLPOINT=RLPOINT2 }
  MOV   AL,[DIFFTP2_]
  MOV   [DIFFTP_],AL                { DIFFTP=DIFFTP2 }
  JMP   @E3

 {                                 / CHOOSE 7-CARD FIT MAJOR CONTRACT / }
@E1_18:
  CALL  @SETFITF
  JMP   @E3


@E2:
  CMP   [RL_],0                     { RL=0 ? }
  JNE   @E3
  XOR   BX,BX
  MOV   BL,[TSUIT_]
  CMP   [LSUIT_],BL                 { LSUIT>TSUIT ? }
  JL    @E3
  JG    @E2_10
  CMP   [ST_],1                     { LSUIT=TSUIT<>4 AND FORCING ? }
  JNE   @E3
  CMP   BL,4
  JE    @E3

@E2_10:
  CMP   byte [TOTLEN_+EBX],8        { 8-CARD FIT ? }
  JG    @E3
  CMP   [FITFLAG_],2                { FITFLAG=<2 ? }
  JLE   @E2_11
  SHL   BX,2
  ADD   BL,[NSIDE_]
  MOV   AL, byte [EBX+BSUITMN_]
  CMP   byte [EBX+LEN_],AL          { EXTRA LENGTH IN TSUIT ? }
  JG    @E3
  MOV   BL,[LSUIT_]
  CMP   byte [TOTLEN_+EBX],7        { 7+CARD FIT IN LSUIT ? }
  JL    @E3

@E2_11:
  CMP   byte [TOTLEN_+3],7
  JNE   @E2_12
  CMP   byte [TOTSTRG_+3],4
  JL    @E2_12
  MOV   BX,3                        { BX: SPADE }
  JMP   @E2_14

@E2_12:
  CMP   byte [TOTLEN_+2],7
  JNE   @E2_13
  CMP   byte [TOTSTRG_+2],4
  JL    @E2_13
  MOV   BX,2                        { BX: HEART }
  JMP   @E2_14

@E2_13:
  CMP   byte [TOTLEN_+1],7
  JNE   @E3
  CMP   byte [TOTSTRG_+1],4
  JL    @E3
  MOV   BX,1                        { BX: DIAMOND }

@E2_14:
  CMP   [LSUIT_],BL                 { LSUIT>FIT SUIT ? }
  JG    @E3
  CMP   [TSUIT_],BL                 { TSUIT=FIT SUIT ? }
  JE    @E3

  XOR   AX,AX
  MOV   AL,[TSUIT_]
  SHL   AX,2
  ADD   AL,[NSIDE_]
  MOV   SI,AX
  MOV   AL, byte [ESI+BSUITMN_]
  CMP   byte [ESI+LEN_],AL          { NO EXTRA LENGTH IN TSUIT ? }
  JLE   @E2_15
  MOV   AL,BL
  SHL   AX,2
  ADD   AL,[NSIDE_]
  MOV   SI,AX
  MOV   AL, byte [ESI+BSUITMN_]
  CMP   byte [ESI+LEN_],AL          { EXTRA LENGTH IN FIT SUIT ? }
  JLE   @E3

@E2_15:
  MOV   AX,BX
  SHL   AX,2
  ADD   AL,[NSIDE_]
  MOV   SI,AX
  CMP   byte [OPPSUIT_+EBX],0       { NEW SUIT ? }
  JNE   @E2_16
  CMP   byte [LEN_+ESI],5           { 5-CARD OR LONGER ? }
  JL    @E3

@E2_16:
  CMP   byte [MAXLEN_+EBX],4        { 4-3 FIT ? }
  JG    @E2_18
  CMP   [LLEVEL_],4
  JGE   @E2_18
  CMP   byte [TOTSTRG_+EBX],5
  JL    @E3

@E2_18:
  CMP   byte [OPPSUIT_+EBX],1       { OPPONENT'S BID SUIT ? }
  JE    @E3
  MOV   AL, byte [LEN_+ESI]
  CMP   AL,2                        { 2-CARD OR LONGER ? }
  JL    @E3
  CMP   [LSUIT_],BL
  JE    @E2_19
  CMP   AL, byte [BSUITMN_+ESI]
  JLE   @E3

@E2_19:
  MOV   [TSUIT_],BL                 { TRUMP=7-CARD SUIT }
  CALL  asm_BIDLEV
  MOV   [FITFLAG_],3                { FITFLAG=3 }

 {         ****** ADJUST MAX LEVEL ? ****** }

@E3:
  CMP   [FITFLAG_],1                { FITFLAG>1 ? }
  JG    @E3_1
  MOV   AL,[OVSIDE_]
  CMP   AL,[PSIDE_]                 { PARTNER'S 1ST BID IS TAKEOUT DOUBLE ? }
  JNE   @E3A_2
  CMP   [OVTKOUT_],1
  JNE   @E3A_2
  XOR   BX,BX
  MOV   BL,[TSUIT_]
  SHL   BX,2
  ADD   BL,[NSIDE_]
  CMP   byte [LEN_+EBX],5           { 5+CARD IN MINOR ? }
  JGE   @E3_1
  CMP   [TSUIT_],2
  JL    @E3A_2
  CMP   byte [LEN_+EBX],4           { 4+CARD IN MAJOR ? }
  JGE   @E3_1

@E3A_2:
  XOR   BX,BX
  MOV   BL,[TSUIT_]
  SHL   BX,2
  ADD   BL,[NSIDE_]
  CMP   byte [STRG_+EBX],2          { SURE STOP OR STRONGER ? }
  JGE   @E3A_2_2
  CMP   byte [LEN_+EBX],4           { NUMBER OF TRUMPS IN NSIDE ? }
  JGE   @E3A_7
  JL    @E3A_4
                                    {/ SURE STOP OR STRONGER SUIT /}
@E3A_2_2:
  CMP   byte [LEN_+EBX],4
  JL    @E3A_4                      { 3-CARD OR SHORTER }
  JG    @E3A_2_3B                   { 5+CARD }

                                    { /4-CARD/ }
  CMP   BX,12                       { SPADE ? }
  JGE   @E3A_7
  CMP   byte [LEN_+EBX+4],5         { 5+CARD IN HIGHER RANK? }
  JGE   @E3A_2_3D
  CMP   BX,8                        { HEART ? }
  JGE   @E3A_7
  CMP   byte [LEN_+EBX+8],5         { 5+CARD IN HIGHER RANK? }
  JGE   @E3A_2_3D
  CMP   BX,4                        { DIAMOND ? }
  JGE   @E3A_7
  CMP   byte [LEN_+EBX+12],5        { 5+CARD IN HIGHER RANK? }
  JGE   @E3A_2_3D
  JMP   @E3A_7

@E3A_2_3B:
  CMP   byte [LEN_+EBX],6
  JL    @E3A_2_5
  JE    @E3A_2_3

@E3A_2_3D:
  JMP   @E3_1                       { 7-CARD OR LONGER }

                                    { / 6-CARD / }
@E3A_2_3:
  CMP   byte [STRG_+EBX],5          { SEMI-SOLID OR STRONGER ? }
  JL    @E3A_2_4
  JMP   @E3_1

@E3A_2_4:
  CMP   [ML_],5
  JGE   @E3A_7
  JMP   @E3_1
                                    { / 5-CARD / }
@E3A_2_5:
  CMP   [ML_],4
  JG    @E3A_7
  CMP   byte [STRG_+EBX],5          { SEMI-SOLID OR STRONGER ? }
  JL    @E3A_2_6
  JMP   @E3_1

@E3A_2_6:
  CMP   [ML_],4
  JE    @E3A_7
  JMP   @E3_1

@E3A_4:
  DEC   [ML_]                       { ML=ML-1 }

@E3A_7:
  CMP   [MLPLUS_],0
  JE    @E3A_8
  MOV   [MLPLUS_],0                 { MLPLUS=0 IF MLPLUS=1 }
  JMP   @E3A_10

@E3A_8:
  DEC   [ML_]                       { ML=ML-1, MLADJ=1 IF MLPLUS=0 }
  MOV   [MLADJ_],1

@E3A_10:
  CMP   [RL_],0                     { RL=0 ? }
  JNE   @E3A_11
  JMP   @E3_1

@E3A_11:
  MOV   AL,[ML_]
  CMP   [RL_],AL                    { RL=<ML ? }
  JG    @E3A_13
  JMP   @E3_1

@E3A_13:
  CMP   [TSUIT_],2                  { TRUMP IS MAJOR ? }
  JGE   @E3A_20
  CMP   AL,5
  JGE   @E3A_15
  CMP   [ST_],2                     { GAME FORCING ? }
  JNE   @E3A_14
  CMP   [LLEVEL_],4
  JNE   @E3A_13_2
  CMP   [LSUIT_],2                  { LAST BID IS 4-MAJOR ? (=>GAME FORCING OFF) }
  JGE   @E3A_14

@E3A_13_2:
  MOV   [RL_],5
  MOV   [ML_],5
  JMP   @E3_1

@E3A_14:
  MOV   [RL_],0                     { RL=0 IF ML=<4 }
  JMP   @E3_1

@E3A_15:
  MOV   [RL_],AL                    { RL=ML IF ML=5 OR 6 }
  JMP   @E3_1

@E3A_20:
  CMP   AL,6
  JNE   @E3A_22
  MOV   [RL_],6                     { RL=6  IF ML=6 }
  JMP   @E3_1

@E3A_22:
  CMP   AL,4
  JL    @E3A_24
  MOV   [RL_],4                     { RL=4  IF ML=4 OR 5 }
  JMP   @E3_1

@E3A_24:
  CMP   [ST_],2                     { GAME FORCING ? }
  JNE   @E3A_25
  MOV   [RL_],4
  MOV   [ML_],4
  JMP   @E3_1

@E3A_25:
  MOV   [RL_],0                     { RL=0 IF ML=<3 }


 {         ****** DOUBLE OPPONENT'S BID ? ****** }

@E3_1:
  MOV   AL,[LSIDE_]
  MOV   AH,[NSIDE_]
  SHR   AL,1
  SHR   AH,1
  CMP   AL,AH                       { LSIDE = OPPONENTS ? }
  JNE   @E3_2
  JMP   @I1

@E3_2:
  XOR   DL,DL                       { DL: DB1 }
  CMP   [LSUIT_],4                  { LSUIT=4 ? }
  JNE   @E3_4
  XOR   BX,BX
  MOV   BL,[NSIDE_]
  MOV   AL, byte [EBX+HCP_S_]
  MOV   BL,[PSIDE_]
  ADD   AL, byte [EBX+HCP_S_]
  MOV   [DB0_],AL
  MOV   AH,[PTPENDBL_]
  SHR   AH,1
  ADD   [DB0_],AH
  MOV   BL,[PSIDE_]
  CMP   byte [LPT_+EBX],1
  JL    @E3_2_2
  DEC   [DB0_]                      { DB0=TOTAL HCP+PTPENDBL/2 (ANY PTPENSUIT) }
                                    {              -min(LPT(PSIDE),1)          }
@E3_2_2:
  CMP   AL,22                       { DB1=0 IF LLEVEL>=1 and TOTAL HCP>=22 }
  JGE   @E3_3
  CMP   [LLEVEL_],2
  JL    @E3_2_3
  CMP   AL,21                       { DB1=0 IF LLEVEL>=2 and TOTAL HCP>=21 }
  JGE   @E3_3
  CMP   [LLEVEL_],3
  JL    @E3_2_3
  CMP   AL,20                       { DB1=0 IF LLEVEL>=3 and TOTAL HCP>=20 }
  JGE   @E3_3

@E3_2_3:
  INC   DL
  CMP   [LLEVEL_],3                 { DB1=1 IF LLEVEL<=3 }
  JG    @E3_2_4
  CMP   AL,14                       { DB1=2 IF TOTAL HCP=<14 }
  JG    @E3_3
  INC   DL
  JMP   @E3_3

@E3_2_4:
  INC   DL
  CMP   [LLEVEL_],5                 { DB1=2 IF LLEVEL=4,5 }
  JLE   @E3_3
  INC   DL                          { DB1=3 IF LLEVEL>=6 }
  SUB   DL,[NACE_]                  { DB1=DB1-NACE IF SLAM LEVEL. }

@E3_3:
  CMP   [LLEVEL_],3                 { DB1=1 IF LLEVEL<=3 }
  JG    @E3_3_4
  XOR   BX,BX
  MOV   BL,[NSIDE_]
  XOR   BL,2
  CMP   byte [EBX+HCP_S_],1
  JG    @E3_3_2
  DEC   DL                          { DB1=DB1-1 IF LLEVEL<=3 AND ONE OF OPP HAS 0 OR 1HCP (NO ENTRY)}
  JMP   @E3_3_4

@E3_3_2:
  XOR   BL,1
  CMP   byte [EBX+HCP_S_],1
  JG    @E3_3_4
  DEC   DL                          { DB1=DB1-1 IF LLEVEL<=3 AND ONE OF OPP HAS 0 OR 1HCP (NO ENTRY)}

@E3_3_4:
  XOR   BX,BX
  MOV   BL,[PSIDE_]
  MOV   AL, byte [EBX+HCP_S_]
  MOV   AH, byte [EBX+BTPMN_]
  ADD   AH, byte [EBX+BTPMN_]
  ADD   AH, byte [EBX+BTPMN_]
  ADD   AH,3
  SHR   AH,3
  CMP   AH, byte [EBX+BHCPMN_]
  JGE   @E3_3_5
  MOV   AH, byte [EBX+BHCPMN_]

@E3_3_5:
  ADD   AH, byte [EBX+BTPMN_]
  SHR   AH,1
  SUB   AL,AH
  INC   AL
  JS    @E8
  SHR   AL,1                        { DB1=DB1+(HCP(PSIDE)- }
  ADD   DL,AL                       {     (max(BHCPMN(PSIDE),3/8*BTPMN(PSIDE))+BTPMN(PSIDE))/2+1)/2 }
  JMP   @E8

@E3_4:
  XOR   BX,BX
  MOV   BL,[NSIDE_]
  MOV   AL, byte [EBX+HCP_S_]
  MOV   BL,[PSIDE_]
  ADD   AL, byte [EBX+HCP_S_]
  CMP   AL,26                       { DB0=TOTAL HCP IF TOTAL HCP=<26 }
  JLE   @E3_5
  SUB   AL,25
  SHR   AL,1
  ADD   AL,26                       { DB0=26+(TOTAL HCP-25)/2 IF TOTAL HCP>=27 }

@E3_5:
  MOV   [DB0_],AL
  MOV   AL,[LSUIT_]
  CMP   AL,[PTPENSUIT_]
  JNE   @E3_6

  XOR   BX,BX
  MOV   BL,[PTPENSUIT_]
  SHL   BX,2
  ADD   BL,[NSIDE_]
  CMP   byte [LEN_+EBX],0
  JNE   @E3_5_3
  CMP   [RL_],6
  JGE   @E3_6

@E3_5_3:
  MOV   AL,[PTPENDBL_]
  ADD   [DB0_],AL                   { DB0=DB0+PTPENDBL IF PTPENSUIT=LSUIT }
                                    { AND NOT (SLAM AND VOID IN OPP SUIT) }
@E3_6:
  XOR   BX,BX
  MOV   BL,[LSUIT_]
  SHL   BX,2
  ADD   BL,[NSIDE_]
  XOR   CX,CX                       { CL: I     CH: J }
  CMP   byte [LEN_+EBX],2
  JLE   @E4
  INC   CL
  CMP   byte [LEN_+EBX],3
  JLE   @E4
  INC   CL
  CMP   byte [LEN_+EBX],4
  JLE   @E4
  INC   CL

@E4:
  SHL   BX,1
  CMP   word [HAND_+EBX],1          { ACE SINGLETON ? }
  JNE   @E4_2
  SHR   BX,1
  INC   CH
  JMP   @E6

@E4_2:
  SHR   BX,1
  CMP   byte [STRG_+EBX],1
  JLE   @E6
  INC   CH
  CMP   byte [STRG_+EBX],2
  JLE   @E6
  INC   CH
  CMP   byte [STRG_+EBX],3
  JLE   @E6
  INC   CH

@E6:
  PUSH  BX
  CMP   byte [LEN_+EBX],4           { KJ10x.. --> STRG=4 (EXCEPTIONAL CASE) }
  JL    @E6_2
  SHL   BX,1
  MOV   AX, word [HAND_+EBX]
  AND   AX,$1F
  CMP   AX,$1A
  JNE   @E6_2
  MOV   CH,3

@E6_2:
  MOV   BL,CH
  SHL   BX,2
  ADD   BL,CL
  MOV   DL, byte [DBFCT_+EBX]
  MOV   BL,[PSIDE_]
  MOV   AL, byte [EBX+HCP_S_]
  MOV   AH, byte [EBX+BTPMN_]
  ADD   AH, byte [EBX+BTPMN_]
  ADD   AH, byte [EBX+BTPMN_]
  ADD   AH,3
  SHR   AH,3
  CMP   AH, byte [EBX+BHCPMN_]
  JGE   @E6_2_2
  MOV   AH, byte [EBX+BHCPMN_]

@E6_2_2:
  ADD   AH, byte [EBX+BTPMN_]
  SHR   AH,1
  SUB   AL,AH
  INC   AL
  JS    @E6_3
(*                                *** Modified 2014/11/17 ***
  CMP   AL,3
  JL    @E6_3                       { DL: DB1=DBFCT(I,J)+(HCP_S(PSIDE)- }
  INC   DL                          {    (max(BHCPMN(PSIDE),3/8*BTPMN(PSIDE))+BTPMN(PSIDE))/2)/3  }
  CMP   AL,6
  JL    @E6_3
  INC   DL
  CMP   AL,9
  JL    @E6_3
  INC   DL
*)
  SHR   AL,1                        { DL: DB1=DBFCT(I,J)+(HCP_S(PSIDE)- }
  ADD   DL,AL                       {    (max(BHCPMN(PSIDE),3/8*BTPMN(PSIDE))+BTPMN(PSIDE))/2+1)/2  }

@E6_3:
  POP   BX
  CMP   byte [LEN_+EBX],6
  JL    @E6_3B
  SUB   DL,3                        { DB1=DB1-3 IF 6-CARD OR LONGER SUIT }

@E6_3B:
  CMP   byte [LEN_+EBX],5
  JL    @E6_3B_2
  CMP   byte [STRG_+EBX],1
  JNE   @E6_3C
  SUB   DL,2                        { DB1=DB1-2 IF 5+CARD AND STRG=1 }
  JMP   @E6_3C

@E6_3B_2:
  CMP   byte [LEN_+EBX],4
  JNE   @E6_3D
  CMP   byte [STRG_+EBX],1
  JNE   @E6_3D
  SUB   DL,1                        { DB1=DB1-1 IF 4-CARD AND STRG=1 }
  JMP   @E6_3D

@E6_3C:                             { / 5+CARD / }
  SHL   BX,1
  MOV   AX, word [HAND_+EBX]
  SHR   BX,1
  CMP   byte [STRG_+EBX],2
  JL    @E6_3D
  JE    @E6_3C_2
  CMP   byte [STRG_+EBX],4
  JLE   @E6_3C_4
  JMP   @E6_3C_6

@E6_3C_2:                           { 5+CARD AND STRG=2 }
  TEST  AX,$30                      { DB1=DB1-3 IF INCLUDES 10 OR 9 }
  JZ    @E6_3D
  SUB   DL,3
  AND   AX,$7F
  CMP   AX,$52                      { DB1=DB1-2 IF K108.. }
  JNE   @E6_3C_2A
  SUB   DL,2
  JMP   @E6_3D

@E6_3C_2A:
  CMP   AX,$54                      { DB1=DB1-2 IF Q108.. }
  JNE   @E6_3D
  SUB   DL,2
  JMP   @E6_3D

@E6_3C_4:                           { 5+CARD AND STRG=3, 4 }
  TEST  AX,$60                      { DB1=DB1-3 IF INCLUDES 9 OR 8 }
  JZ    @E6_3D
  SUB   DL,3
  AND   AX,$7F
  CMP   AX,$5A                      { DB1=DB1-2 IF KJ108.. }
  JNE   @E6_3C_4A
  SUB   DL,2
  JMP   @E6_3D

@E6_3C_4A:
  CMP   AX,$6A                      { DB1=DB1-2 IF KJ98.. }
  JNE   @E6_3C_4B
  SUB   DL,2
  JMP   @E6_3D

@E6_3C_4B:
  CMP   AX,$69                      { DB1=DB1-2 IF AJ98.. }
  JNE   @E6_3C_4C
  SUB   DL,2
  JMP   @E6_3D

@E6_3C_4C:
  AND   AX,$3F
  CMP   AX,$3A                      { DB1=DB1-2 IF KJ109.. }
  JNE   @E6_3D
  SUB   DL,2
  JMP   @E6_3D

@E6_3C_6:                           { 5+CARD AND STRG=5, 6 }
  TEST  AX,$70                      { DB1=DB1-3 IF INCLUDES 10 OR 9 OR 8 }
  JZ    @E6_3D
  SUB   DL,3

@E6_3D:
  CMP   byte [LEN_+EBX],4
  JNE   @E6_3E
  CMP   byte [STRG_+EBX],2
  JNE   @E6_3E
  SHL   BX,1
  MOV   AX, word [HAND_+EBX]
  SHR   BX,1
  AND   AX,$1F
  CMP   AX,$12                      { DB1=DB1-2 IF K10xx OR Q10xx (4-CARD) }
  JE    @E6_3D_2
  CMP   AX,$14
  JNE   @E6_3E

@E6_3D_2:
  SUB   DL,2

@E6_3E:
  CMP   byte [LEN_+EBX],4
  JL    @E6_4
  XOR   AX,AX
  MOV   AL,[NSIDE_]
  MOV   SI,AX
  CMP   byte [DP_+ESI],5            { DB1=DB1-1 IF 4+CARD AND DP>=5 }
  JL    @E6_4
  DEC   DL

@E6_4:
  SHL   BX,1
  CMP   word [HAND_+EBX],2          {DB1=DB1+1 IF SINGLETON KING OR QUEEN }
  JE    @E6_4_1
  CMP   word [HAND_+EBX],4
  JE    @E6_4_1
  SHR   BX,1
  MOV   AL, byte [LEN_+EBX]
  SHL   BX,1
  CMP   AL,2
  JNE   @E6_4_1B
  MOV   AX, word [HAND_+EBX]        {DB1=DB1+1 IF AJ, KQ, KJ, Qx, Jx DOUBLETONE }
  CMP   AX,5
  JE    @E6_4_1B
  CMP   AX,$C                       {DB1=DB1+2 IF QJ DOUBLETONE }
  JNE   @E6_4_0
  ADD   DL,2
  JMP   @E6_4_1B

@E6_4_0:
  TEST  AX,4
  JNZ   @E6_4_1
  TEST  AX,8
  JNZ   @E6_4_1
  JMP   @E6_4_1B

@E6_4_1:
  INC   DL

@E6_4_1B:
  MOV   AX, word [HAND_+EBX]
  AND   AX,$F
  CMP   AX,$B                       {DB1=DB1+1 IF AKJ.. }
  JNE   @E6_4_1C
  INC   DL
  JMP   @E6_4_2

@E6_4_1C:
  AND   AX,3
  CMP   AX,3                        {DB1=DB1+2 IF AK.. (EXCLUDING AKJ..) }
  JNE   @E6_4_2
  ADD   DL,2

@E6_4_2:
  SHR   BX,1
  MOV   AH, byte [LEN_+EBX]
  XOR   BX,BX
  MOV   BL,[LSUIT_]
  SHL   BX,2
  ADD   BL,[PSIDE_]
  ADD   AH, byte [LEN_+EBX]
  CMP   AH,3
  JG    @E6_4_3                     {DB1=DB1+1 IF LEN(NSIDE)+LEN(PSIDE)<=3}
  INC   DL
  JMP   @E6_5

@E6_4_3:
  MOV   AL, byte [BSUITMN_+EBX]     { AL: BSUITMN(PSIDE) }
  CMP   AL,1                        { PARTNER BID NT, PENALTY DBL, OR REAL SUIT ? }
  JL    @E6_5

  MOV   BL,[PSIDE_]
  SHL   BX,2
  INC   BL
  MOV   AH, byte [SIDE_+EBX]
  MOV   BL,[LSUIT_]
  SHL   BX,2
  ADD   BL,AH
  CMP   byte [BSUITMN_+EBX],4       { 4+CARD IN THE NEXT OPPONENT OF PARTNER ? }
  JGE   @E6_4_6
                                    { / AT MOST 3-CARD / }
  CMP   AL,3
  JGE   @E6_4_4
  XOR   BX,BX
  MOV   BL,[LSUIT_]
  SHL   BX,2
  ADD   BL,[PSIDE_]
  CMP   byte [LEN_+EBX],3
  JL    @E6_5
  SUB   DL,2                        { DB1=DB1-2 IF BSUITMN(PSIDE)=1,2 AND LEN(PSIDE)>=3 }
  JMP   @E6_5

@E6_4_4:
  SUB   DL,AL
  SUB   DL,AL
  ADD   DL,2                        { DB1=DB1-2*(BSUITMN(PSIDE)-1) IF BSUITMN(PSIDE)>=3 }
  JMP   @E6_5

@E6_4_6:                            { / 4+CARD / }
  CMP   AL,3
  JL    @E6_5
  SUB   DL,AL                       { DB1=DB1-BSUITMN(PSIDE) IF BSUITMN(PSIDE)>=3 }

@E6_5:
  MOV   AH,[NSIDE_]
  AND   AH,2
  XOR   AH,2
  MOV   BL,[LSUIT_]
  SHL   BX,2
  ADD   BL,AH
  MOV   AH, byte [BSUITMN_+EBX]
  CMP   AH,6                        { 6-CARD OR LONGER IN OPPONENT ? }
  JL    @E6_7
  ADD   DL,AH
  SUB   DL,5                        { DB1=DB1+BSUITMN(OPP)-5-ALPHA }
  MOV   BL,[LSUIT_]
  SHL   BX,2
  ADD   BL,[NSIDE_]
  MOV   AH, byte [LEN_+EBX]
  XOR   BX,1
  ADD   AH, byte [BSUITMN_+EBX]
  CMP   AH,5
  JL    @E6_9
  DEC   DL                          { ALPHA=1 IF LEN(NSIDE)+BSUITMN(PSIDE)>=5 }
  JMP   @E6_9

@E6_7:
  INC   BX
  MOV   AH, byte [BSUITMN_+EBX]
  CMP   AH,6                        { 6-CARD OR LONGER IN OPPONENT ? }
  JL    @E6_9
  ADD   DL,AH
  SUB   DL,5                        { DB1=DB1+BSUITMN(OPP)-5-ALPHA }
  MOV   BL,[LSUIT_]
  SHL   BX,2
  ADD   BL,[NSIDE_]
  MOV   AH, byte [LEN_+EBX]
  XOR   BX,1
  ADD   AH, byte [BSUITMN_+EBX]
  CMP   AH,5
  JL    @E6_9
  DEC   DL                          { ALPHA=1 IF LEN(NSIDE)+BSUITMN(PSIDE)>=5 }

@E6_9:
  MOV   BL,[LSUIT_]
  SHL   BX,2
  ADD   BL,[NSIDE_]
  SHL   BX,1
  MOV   AX, word [HAND_+EBX]
  CMP   AX,5                        { AQ DOUBLETON ? }
  JE    @E6_9_1

  SHR   BX,1
  MOV   AL, byte [LEN_+EBX]
  CMP   AL,3                        { 3+CARD TRUMP ? }
  JL    @E6_10
  CMP   byte [STRG_+EBX],2          { STRG(NSIDE)>=2 ? }
  JL    @E6_10

  MOV   BL,[NSIDE_]
  SHL   BX,2
  INC   BL
  MOV   AH, byte [SIDE_+EBX]
  MOV   BL,[LSUIT_]
  SHL   BX,2
  ADD   BL,AH
  CMP   byte [BSUITMN_+EBX],5       { 5+CARD IN THE NEXT OPPONENT ? }
  JGE   @E6_9_1
  MOV   BL,AH
  CMP   byte [BTPMN_+EBX],0         { RESPONSE TO RIGHT HAND OPP'S TAKEOUT DOUBLE ? }
  JE    @E6_10

@E6_9_1:
  MOV   BL,[NSIDE_]
  SHL   BX,2
  INC   BL
  MOV   AH, byte [SIDE_+EBX]
  MOV   BL,[LSUIT_]
  SHL   BX,2
  ADD   BL,AH
  CMP   byte [BSUITMN_+EBX],4       { 4+CARD IN THE NEXT OPPONENT ? }
  JL    @E6_10
  XOR   BX,1
  MOV   AL, byte [LEN_+EBX]
  DEC   AL
  JNS   @E6_9_2
  XOR   AL,AL

@E6_9_2:
  CMP   AL,2
  JLE   @E6_9_3
  MOV   AL,2

@E6_9_3:
  ADD   DL,AL                       { DB1=DB1+min(2,LEN(RIGHT OPP)-1) }
  CMP   AL,0
  JE    @E6_10
  XOR   BX,BX                       { DB1=DB1-1 if 5+CARD }
  MOV   BL,[LSUIT_]                 { IF min(2,LEN(RIGHT OPP)-1)>0 }
  SHL   BX,2
  ADD   BL,[NSIDE_]
  CMP   byte [LEN_+EBX],5
  JL    @E6_10
  DEC   DL

@E6_10:
  XOR   AH,AH                       { AH: FITFCT }
  MOV   [KINGIN9_],0                { NUMBER OF KING IN 9+CARD }
  MOV   CL,3                        { CL: SUIT NO. }

 {         ***  LOOP C  CL = 3, 2, 1, 0  *** }

@E7:
  CMP   CL,[LSUIT_]
  JE    @E7_3
  XOR   BX,BX
  MOV   BL,CL
  SHL   BX,2
  ADD   BL,[NSIDE_]
  MOV   CH, byte [LEN_+EBX]         { CH: LENGTH OF NSIDE. }
  XOR   BX,1
  MOV   AL,CH
  ADD   AL, byte [LEN_+EBX]
  CMP   AL,7
  JLE   @E7_1_1
  INC   AH                          { FITFACT=FITFACT+1 FOR 8TH FIT CARD }
  CMP   AL,8
  JLE   @E7_1_1
  JMP   @E7_2_1

@E7_1_1:                            { /8 OR LESS FIT/ }
  XOR   BX,1
  SHL   BX,1
  TEST  word [EBX+HAND_],1          { ACE ? }
  JZ    @E7_2_4
  TEST  word [EBX+HAND_],2          { KING ? }
  JZ    @E7_2_4
  DEC   AH                          { FITFACT=FITFACT-1 IF AK COMBINATION }
  JMP   @E7_2_4

@E7_2_1:                            { /9+ FIT/ }
  SHL   BX,1
  TEST  word [EBX+HAND_],2          { KING IN 9+CARD ? }
  JZ    @E7_2_2
  INC   [KINGIN9_]
  JMP   @E7_2_3

@E7_2_2:
  XOR   BX,2
  TEST  word [EBX+HAND_],2          { KING IN 9+CARD ? }
  JZ    @E7_2_3
  INC   [KINGIN9_]

@E7_2_3:
  ADD   AH,2                        { FITFACT=FITFACT+2 FOR 9TH FIT CARD }
  CMP   AL,9
  JLE   @E7_2_4
  ADD   AH,3                        { FITFACT=FITFACT+3 FOR 10TH FIT CARD }
  CMP   AL,10
  JLE   @E7_2_4
  ADD   AH,3                        { FITFACT=FITFACT+3 FOR 11TH FIT CARD }
  CMP   AL,11
  JLE   @E7_2_4
  ADD   AH,2                        { FITFACT=FITFACT+2 FOR 12 OR 13TH FIT CARDS }

@E7_2_4:
  MOV   BL,CL
  SHL   BX,2
  ADD   BL,[NSIDE_]
  CMP   byte [LEN_+EBX],1            { NSIDE HAS A VOID OR SINGLETON ? }
  JG    @E7_3
  SUB   BL,[NSIDE_]
  ADD   BL,[PSIDE_]
  CMP   byte [BSUITMN_+EBX],4        { PARTNER'S REAL SUIT ? }
  JL    @E7_3
  DEC   AH                           { FITFACT=FITFACT -1 }

@E7_3:
  DEC   CL
  JNS   @E7

 {         ***  END OF LOOP C *** }

  ADD   DL,AH

  MOV   AH,[TOTACE_]
  SHL   AH,1
  ADD   AH,[TOTKING_]
  SUB   AH,[KINGIN9_]
  ADD   AH,[LLEVEL_]
  SUB   DL,AH
  ADD   DL,7                        { DL: DB1=DB1+DBFCT(I,J)+FITFCT- }
                                    {    (2*TOTACE+TOTKING+LLEVEL-7) }

  XOR   BX,BX
  MOV   BL,[LSUIT_]
  SHL   BX,2
  ADD   BL,[NSIDE_]
  MOV   AH, byte [LEN_+EBX]
  XOR   BX,1
  ADD   AH, byte [BSUITMN_+EBX]
  CMP   AH,5
  JLE   @E7_3_2
  SUB   AH,5
  SUB   DL,AH                       { DB1=DB1-(BSUITMN(PARTNER,LSUIT)+LEN(NSIDE,LSUIT)-5) }

@E7_3_2:
  CMP   [LLEVEL_],4                 { 4, 5-LEVEL OR SLAM ? }
  JL    @E8
  MOV   AH,[NKING_]
  SHR   AH,1
  ADD   AH,[NACE_]
  CMP   [LLEVEL_],5
  JG    @E7_5                       { DB1=DB1-NACE-NKING/2 IF SLAM LEVEL. }
  JL    @E7_4
  SHR   AH,1                        { DB1=DB1-(NACE+NKING/2)/2 IF 5-LEVEL. }
  JMP   @E7_5

@E7_4:
  SHR   AH,2                        { DB1=DB1-(NACE+NKING/2)/4 IF 4-LEVEL. }

@E7_5:
  SUB   DL,AH

@E8:
  XOR   BX,BX
  MOV   BL,[LLEVEL_]
  DEC   BX
  MOV   AL,[DB0_]
  SUB   AL,DL
  SUB   AL, byte [DBLVL_+EBX]
  MOV   [DOWN_],AL                  { DOWN=DB0-DB1-DBLVL(LLEVEL-1) }

@E10:
  CMP   [ML_],4
  JGE   @E10_6
  CMP   [TSUIT_],4
  JE    @E10_6
  CALL  @CHKTDBL
  CMP   DL,0                       { GOOD HAND PATTERN FOR TAKEOUT DOUBLE ? }
  JE    @E10_6

  CMP   [LLEVEL_],2
  JG    @E10_3

  MOV   AL,[VUL_]                   { AL: =0 IF NON-VUL   =1 IF VUL. }
  CMP   [NSIDE_],2
  JL    @E10_1
  SHR   AL,1
  JMP   @E10_2

@E10_1:
  AND   AL,1

@E10_2:
  CMP    AL,0
  JE     @E10_5

@E10_3:                            { OPP'S BID IS 3-LEVEL OR VULNERABLE }
  CMP   [MLPLUS_],0
  JNE   @E10_4
  MOV   [MLPLUS_],1
  JMP   @E10_6

@E10_4:
  MOV   [MLPLUS_],0
                                   { OPP'S BID IS 2-LEVEL }
@E10_5:
  INC   [ML_]

@E10_6:
  MOV   AL,[ML_]
  CMP   AL,[LLEVEL_]                { ML > OPPONENT'S BID LEVEL ? }
  JG    @F1
  JE    @E11
  JMP   @E12

@E11:
  MOV   AL,[TSUIT_]
  CMP   AL,[LSUIT_]
  JG    @F1

@E12:
  CMP   [TSUIT_],4                  { NOTRUMP ? }
  JNE   @E13
  CMP   [TSUIT2_],$FF               { ALTERNATIVE BID IS AVAILABLE ? }
  JE    @E13
  MOV   AL,[ML2_]
  CMP   AL,[ML_]                    { ML2>ML ? }
  JLE   @E13
  MOV   [ML_],AL                    { ML=ML2 }
  MOV   AL,[TSUIT2_]
  MOV   [TSUIT_],AL                 { TSUIT=TSUIT2 }
  CALL  @SETFITF
  MOV   AL,[RL2_]
  MOV   [RL_],AL                    { RL=RL2 }
  MOV   AL,[MLPLUS2_]
  MOV   [MLPLUS_],AL                { MLPLUS=MLPLUS2 }
  MOV   AL,[RLPOINT2_]
  MOV   [RLPOINT_],AL               { RLPOINT=RLPOINT2 }
  MOV   AL,[DIFFTP2_]
  MOV   [DIFFTP_],AL                { DIFFTP=DIFFTP2 }
  JMP   @E10

@E13:
  JMP   @H1

 {         ****** SAFTY BIDDING CASE. ****** }

@F1:
  CMP   [BID1_],1                   { BID1=1 ? }
  JE    @F2
  JMP   @G1

@F2:
  XOR   CL,CL                       { CL: I }
  CMP   [RL_],0
  JE    @F3
  INC   CL
  CMP   [RL_],5
  JLE   @F3
  INC   CL
  CMP   [RL_],6
  JLE   @F3
  INC   CL

@F3:
  MOV   CH,[VUL_]                   { CH: J }
  CMP   [NSIDE_],2                  { NS SIDE ? }
  JL    @F4
  CMP   CH,0
  JE    @F4
  CMP   CH,3
  JE    @F4
  XOR   CH,3                        { 1 <==> 2 }

@F4:
  XOR   BX,BX
  MOV   BL,CH
  SHL   BX,2
  ADD   BL,CL
  MOV   AL, byte [DOWNTB_+EBX]      { AL: DW = DOWNTB(I,J) }

  CMP   [RL_],3
  JNE   @F4_0
  XOR   BX,BX
  MOV   BL,[NSIDE_]                 { SURE 3NT? }
  MOV   AH, byte [EBX+HCP_]
  MOV   BL,[PSIDE_]
  ADD   AH, byte [EBX+BHCPMN_]
  SUB   AH,[DIFFTP_]
  CMP   AH,25                       { HCP(NSIDE)+BHCPMN(PARTNER)-DIFFTP>=25? }
  JGE   @F4_0
  DEC   AL                          { DW=DW-1 }

@F4_0:
  CMP   [LLEVEL_],1
  JNE   @F4_1_0
  CMP   [LSUIT_],4
  JNE   @F4_1_0
  INC   [DOWN_]                     { DOWN=DOWN+1 IF OPPONET'S BID IS 1NT }

@F4_1_0:
  CMP   [RL_],0
  JNE   @F4_1_2
  CMP   [DBL_],0
  JNE   @F4_1_2
  CMP   CH,1
  JG    @F4_1_1
  ADD   [DOWN_],2                   { DOWN=DOWN+2 IF RL=0 AND DBL=0 AND THEY ARE NON-VUL }
  JMP   @F4_1_2

@F4_1_1:
  SUB   [DOWN_],1                   { DOWN=DOWN-1 IF RL=0 AND DBL=0 AND THEY ARE VUL }

@F4_1_2:
  XOR   BX,BX
  MOV   BL,[PSIDE_]
  MOV   CL, byte [EBX+PTPMN_]
  SHR   CL,1
  CMP   CL, byte [EBX+PHCPMN_]
  JGE   @F4_1_3
  MOV   CL, byte [EBX+PHCPMN_]

@F4_1_3:
  ADD   CL, byte [EBX+BHCPMN_]
  SHR   CL,1
  MOV   BL,[NSIDE_]
  ADD   CL, byte [EBX+HCP_S_]     { CL: GAMMA= HCP_S(NSIDE)+}
                                    {    (BHCPMN(PSIDE)+max(PTPMN(PSIDE)/2,PHCPMN(PSIDE)))/2 }
  MOV   AH,AL
  ADD   AL,AH
  ADD   AL,AH                        { AL: DW*3-BETA }

  CMP   [FITFLAG_],3
  JE    @F4_1_4
  DEC   AL                           { BETA=1 IF FITFLAG<>3 OR       }
  JMP   @F4_1_6                      {          (GAMMA>=22 AND RL=0) }

@F4_1_4:
  CMP   CL,22
  JL    @F4_1_6
  CMP   [RL_],0
  JNE   @F4_1_6
  DEC   AL

@F4_1_6:
  CMP   [DOWN_],AL                  { DOWN>=DW*3-BETA ? }
  JL    @F6
  CMP   [OPPARTIF_],0               { OPPARTIF=0 OR DBL<>0 ? }
  JE    @F4_2
  CMP   [DBL_],0
  JNE   @F4_2
  JMP   @F6

@F4_2:
  CMP   [DBL_],0                    { DBL=0 ? }
  JNE   @PASS                       { PASS PARTNER'S DOUBLE OR OPP'S REDOUBLE. }
  CALL  @CHKTDBL
  CMP   DH,1                        { TAKEOUT DOUBLE POSITION ? }
  JNE   @DOUBLE
  CMP   [RL_],0
  JNE   @F6
  CALL  @CHKCUE
  CMP   DL,0
  JE    @PASS
  MOV   [TSUIT_],DH                 { MAKE CUE BID OF OPPONENT'S SUIT. }
  JMP   @CHEAP_9D

@F6:
  CMP   [ST_],3                     { ST=3 ? }
  JNE   @F6_2
  JMP   @PASS

@F6_2:
  CMP   [RL_],0                     { RL=0 ? }
  JG    @F7
  CMP   [TSUIT_],4                  { TSUIT<>4 ? }
  JE    @F7
  XOR   BX,BX
  MOV   BL,[LSUIT_]
  CMP   BL,4
  JE    @F7
  SHL   BX,2
  ADD   BL,[NSIDE_]
  CMP   byte [EBX+LEN_],4           { 4-CARD AND STRG>=3 IN OPPONENTS' SUIT ? }
  JNE   @F6_3
  CMP   byte [EBX+STRG_],3
  JL    @F7
  JMP   @F6_4

@F6_3:
  CMP   byte [EBX+LEN_],5           { 5+CARD AND STRG>=2 IN OPPONENTS' SUIT ? }
  JL    @F7
  CMP   byte [EBX+STRG_],2
  JL    @F7

@F6_4:
  CMP   [DOWN_],1                   { DOWN>=1 ? }
  JL    @F7
  CMP   [OPPARTIF_],0               { OPPARTIF=0 OR DBL<>0 ? }
  JE    @PASS
  CMP   [DBL_],0
  JNE   @PASS

@F7:                                { PARTNER'S PENALTY DOUBLE ? }
  XOR   BX,BX
  MOV   BL,[TSUIT_]
  CMP   BL,4
  JE    @F7_1_4
  SHL   BX,2
  ADD   BL,[PSIDE_]
  MOV   AH, byte [EBX+BSUITMN_]
  XOR   BX,1
  ADD   AH, byte [EBX+LEN_]
  CMP   AH,9                        { 9+ FIT ? }
  JL    @F7_1_4
  MOV   AH, byte [EBX+BSUITMN_]
  ADD   AH,2
  CMP   byte [EBX+LEN_],AH          { 2+ UNEXPECTED SUPPORT ? }
  JL    @F7_1_4
  JMP   @F7_2

@F7_1_4:
  CMP   [LSUIT_],4                  { NOTRUMP ? }
  JE    @F7_1_6
  CMP   [LLEVEL_],4
  JG    @F7_1_8
  XOR   BX,BX
  MOV   BL,[LSUIT_]
  SHL   BX,2
  ADD   BL,[PSIDE_]
  CMP   byte [EBX+BSUITMN_],3
  JGE   @F7_1_8
  JMP   @F7_2

@F7_1_6:
  CMP   [LLEVEL_],3
  JG    @F7_1_8
  XOR   BX,BX
  MOV   BL,[NSIDE_]
  CMP   byte [EBX+BTPMN_],0
  JG    @F7_1_8
  JMP   @F7_2

@F7_1_8:
  MOV   AH,[DOWN_]
  ADD   AH,4

  XOR   BX,BX
  MOV   BL,[NSIDE_]
  MOV   DL, byte [EBX+BHCPMN_]
  SUB   DL, byte [EBX+HCP_S_]
  JS    @F7_1_9
  SHR   DL,1
  SUB   AH,DL

@F7_1_9:
  CMP   AH,AL                       { DOWN+4-max((BHCPMN(NSIDE)-HCP_S(NSIDE))/2,0))>=DW*3-BETA ? }
  JL    @F7_2
  CMP   [DBL_],0
  JNE   @PASS

@F7_2:
  CMP   [RL_],0                     { RL=0 ? }
  JNE   @F8

@F7_3:                              { / DO NOT CALL 2NT OVER OPP'S 1NT / }
  CMP   [LSUIT_],4                  { LSUIT=TSUIT=4 ? }
  JNE   @F7_5
  CMP   [TSUIT_],4
  JNE   @F7_5
  XOR   BX,BX
  MOV   BL,[NSIDE_]
  XOR   BX,2
  MOV   AL, byte [EBX+BHCPMN_]
  XOR   BX,1
  ADD   AL, byte [EBX+BHCPMN_]
  CMP   AL,18                       { OPP'S TOTAL HCP>=18 ? }
  JL    @F7_5
  JMP   @PASS

@F7_5:
  CMP   [NSIDE_],0                  { LSIDE IS PREVIOUS PLAYER ? }
  JNE   @F7_6_1
  CMP   [LSIDE_],3
  JE    @F7_6_5
  JMP   @F7_10

@F7_6_1:
  CMP   [NSIDE_],1
  JNE   @F7_6_2
  CMP   [LSIDE_],2
  JE    @F7_6_5
  JMP   @F7_10

@F7_6_2:
  CMP   [NSIDE_],2
  JNE   @F7_6_3
  CMP   [LSIDE_],0
  JE    @F7_6_5
  JMP   @F7_10

@F7_6_3:
  CMP   [LSIDE_],1
  JE    @F7_6_5
  JMP   @F7_10

@F7_6_5:
  CMP   [DBL_],0                    { NON DOUBLE CASE ? }
  JNE   @F7_10

  CMP   [TSUIT_],4                  { TSUIT<>4 ? }
  JE    @F7_10

  XOR   BX,BX
  MOV   BL,[TSUIT_]
  SHL   BX,2
  ADD   BL,[NSIDE_]
  MOV   AH, byte [EBX+BSUITMN_]
  ADD   AH, byte [EBX+AFTERFIT_]
  CMP   AH, byte [EBX+LEN_]         { BSUITMN(NSIDE,TSUIT)+AFTERFIT(NSIDE,TSUIT) }
  JGE   @F7_6_7                     {                      >= LEN(NSIDE,TSUIT) ? }

  CMP   [FITFLAG_],3                { FITFLAG<>3 ? }
  JE    @F7_10
  CMP   byte [EBX+LEN_],2           { LEN(NSIDE,TSUIT)=<2 ? }
  JG    @F7_10
  JL    @F7_6_7
  CMP   byte [EBX+STRG_],0          { STRG(NSIDE,TSUIT)=0 ? }
  JG    @F7_10

@F7_6_7:                            { / SET P / }
  CMP   byte [EBX+LEN_],3           { TRUMP LENGTH OF NSIDE >= 3 ? }
  JL    @F7_7
  MOV   BL,[NSIDE_]
  MOV   DL, byte [EBX+TP_]          { P=TP(NSIDE) }
  JMP   @F7_8

@F7_7:
  MOV   BL,[NSIDE_]
  MOV   DL, byte [EBX+HCP_]         { P=HCP(NSIDE) }

@F7_8:
  SUB   DL,[DIFFTP_]                { P=P-DIFFTP }
  MOV   AL, byte [EBX+BTPMN_]
  INC   AL
  CMP   DL,AL                       { P=<BTPMN(NSIDE)+1 }
  JG    @F7_10
  JMP   @PASS

@F7_10:
  CALL  @SETFREQ3
  JMP   @UNDER_RL

@F8:
  CALL  @SETFREQ3
  MOV   AL,[LLEVEL_]                { CHEAPEST LEVEL > RL LEVEL ? }
  CMP   AL,[RL_]
  JLE   @F9
  JMP   @CHEAP

@F9:
  JE    @F10
  JMP   @RLLEV

@F10:
  MOV   AL,[LSUIT_]
  CMP   AL,[TSUIT_]
  JLE   @F11
  JMP   @CHEAP

@F11:
  JMP   @RLLEV

@G1:
  CMP   [RL_],0                     { RL>0 ? }
  JE    @G1_5
  XOR   BX,BX
  MOV   BL,[NSIDE_]
  MOV   AL, byte [PLYTRK_+EBX]
  SUB   AL,12
  JS    @G1_5
  SHR   AL,1
  CMP   AL,[LLEVEL_]                { (PLYTRK(NSIDE)-12)/2) > OPPONENT'S BID LEVEL ? }
  JG    @G3_1_1
  JE    @G1_3
  JMP   @G1_5

@G1_3:
  MOV   AL,[TSUIT_]
  CMP   AL,[LSUIT_]
  JG    @G3_1_1

@G1_5:
  CMP   [DOWN_],5                   { DOWN>=5 ? }
  JL    @G2
  CMP   [OPPARTIF_],0               { OPPARTIF=0 OR DBL<>0 ? }
  JE    @G1_6
  CMP   [DBL_],0
  JNE   @G1_6
  JMP   @G2

@G1_6:
  CMP   [DBL_],0                    { DBL=0 ? }
  JNE   @PASS
  CALL  @CHKTDBL
  CMP   DH,1                        { TAKEOUT DOUBLE POSITION ? }
  JNE   @DOUBLE
  CMP   [RL_],0
  JNE   @G2
  JMP   @PASS

@G2:
  CMP   [ST_],3                     { ST=3 ? }
  JE    @PASS

  XOR   BX,BX
  MOV   BL,[TSUIT_]
  CMP   BL,4                        { NOTRUMP ? }
  JNE   @G3
  CMP   [LLEVEL_],1
  JLE   @G4
  CMP   [LLEVEL_],3
  JLE   @G6
  JMP   @G5

@G3:
  SHL   BX,2
  ADD   BL,[NSIDE_]
  CMP   byte [EBX+LEN_],4           { TRUMP LENGTH >= 4 ? }
  JL    @G5

  MOV   BL,[NSIDE_]
  CMP   byte [EBX+PLYTRK_],18       { 9+ PLAYING TRICKS ? }
  JGE   @G3_1
  CMP   byte [EBX+PLYTRK_],17       { 8.5 PLAYING TRICKS AND 6+ TRUMP ? }
  JL    @G3_1_8
  MOV   BL,[TSUIT_]
  SHL   BX,2
  ADD   BL,[NSIDE_]
  CMP   byte [EBX+LEN_],6
  JGE   @G3_1
  JMP   @G3_1_8

@G3_1:
  CMP   [RL_],0                     { RL=0 ? }
  JE    @G3_1_8

                                    { / BID RL OR HIGHER CHEAPEST LEVEL / }
@G3_1_1:                            { JUMP HERE FROM @G1 }
  MOV   AL,[LLEVEL_]                { CHEAPEST LEVEL > RL LEVEL ? }
  CMP   AL,[RL_]
  JLE   @G3_1_2
  JMP   @CHEAP

@G3_1_2:
  JE    @G3_1_3
  JMP   @RLLEV

@G3_1_3:
  MOV   AL,[LSUIT_]
  CMP   AL,[TSUIT_]
  JLE   @G3_1_4
  JMP   @CHEAP

@G3_1_4:
  JMP   @RLLEV

@G3_1_8:
  CMP   [LLEVEL_],4                 { CAN BID 3-LEVEL ? }
  JGE   @G3_2
  CMP   [LLEVEL_],3
  JL    @G6
  MOV   AL,[TSUIT_]
  CMP   AL,[LSUIT_]
  JG    @G6

@G3_2:
  XOR   BX,BX
  MOV   BL,[TSUIT_]
  SHL   BX,2
  ADD   BL,[NSIDE_]
  CMP   byte [EBX+LEN_],5           { TRUMP LENGTH >= 5 ? }
  JL    @G5
  MOV   AL,[ML_]
  DEC   AL
  MOV   BL,[NSIDE_]
  MOV   AH, byte [PLYTRK_+EBX]
  SUB   AH,9
  JS    @G3_2_1
  SHR   AH,1
  CMP   AL,AH
  JGE   @G3_2_1
  MOV   AL,AH

@G3_2_1:
  CMP   AL,[LLEVEL_]                { max(ML-1,(PLYTRK(NSIDE)-9)/2) > OPPONENT'S BID LEVEL ? }
  JG    @G4
  JE    @G3_3
  JMP   @G3_4

@G3_3:
  MOV   AL,[TSUIT_]
  CMP   AL,[LSUIT_]
  JG    @G4

@G3_4:
  MOV   AH,[BLEVEL_]
  SHR   AH,1
  MOV   AL,[DOWN_]                  { DOWN>-6+BLEVEL/2 ? }
  ADD   AL,6
  CMP   AL,AH
  JG    @G5

@G4:
  JMP   @CHEAP

@G5:
  CALL  @CHKTDBL
  CMP   DH,1                        { TAKEOUT DOUBLE POSITION ? }
  JE    @CHEAP

  CMP   [OPPARTIF_],1               { OPPARTIF=1 ? }
  JNE   @PASS
  CMP   [DOWN_],5                   { DOWN>=5 ? }
  JLE   @PASS

  XOR   BX,BX
  MOV   BL,[PSIDE_]
  MOV   AH,24
  SUB   AH,[LLEVEL_]               { AH: 24-2*LLEVEL-                        }
  SUB   AH,[LLEVEL_]               {     max(BHCPMN(PSIDE),BTPMN(PSIDE)-2,3) }

  MOV   AL, byte [EBX+BTPMN_]
  CMP   AL,2
  JL    @G5_2
  SUB   AL,2

@G5_2:
  CMP   AL, byte [EBX+BHCPMN_]
  JGE   @G5_3
  MOV   AL, byte [EBX+BHCPMN_]


@G5_3:
  CMP   AL,3
  JGE   @G5_4
  MOV   AL,3

@G5_4:
  SUB   AH,AL
  MOV   BL,[NSIDE_]
  CMP   byte [EBX+HCP_],AH          { HCP(NSIDE)>=24-2*LLEVEL-                  }
  JL    @PASS                       {     max(BHCPMN(PSIDE),BTPMN(PSIDE)-2,3) ? }

  CMP   [DBL_],0                    { DBL=0 ? }
  JNE   @PASS
  JMP   @DOUBLE

@G6:
  JMP   @UNDER_RL

 {         ****** SACRIFICE ? ****** }

@H1:
  CMP   [OPPARTIF_],0              { OPPARTIF=0 ? }
  JE    @H1_6
  XOR   BX,BX
  MOV   BL,[PSIDE_]
  MOV   AH,24
  SUB   AH,[LLEVEL_]               { AH: 24-2*LLEVEL-GAMMA-                        }
  SUB   AH,[LLEVEL_]               {     max(BHCPMN(PSIDE),BTPMN(PSIDE)-2,3) }

  CMP   [LLEVEL_],5
  JL    @H1_1                       { GAMMA=0 IF LLEVEL=<4 }
  SUB   AH,2                        { GAMMA=2 IF LLEVEL>=5 }

@H1_1:                              { GAMMA=GAMMA+2 IF GOOD 5-CARD IN OPP SUIT }
  MOV   BL,[LSUIT_]
  SHL   BX,2
  ADD   BL,[NSIDE_]
  CMP   byte [EBX+LEN_],5           { 5+CARD IN OPP SUIT ? }
  JL    @H1_1_4
  SHL   BX,1
  MOV   DX, word [EBX+HAND_]
  AND   DX,7
  CMP   DX,7                        { AKQ ? }
  JE    @H1_1_2
  CMP   DX,3                        { AK ? }
  JE    @H1_1_2
  CMP   DX,5                        { AQ ? }
  JE    @H1_1_2
  CMP   DX,6                        { KQ ? }
  JE    @H1_1_2
  JMP   @H1_1_4

@H1_1_2:
  SUB   AH,2                        { GAMMA=GAMMA+2 }

@H1_1_4:
  MOV   BL,[PSIDE_]
  MOV   AL, byte [EBX+BTPMN_]
  CMP   AL,2
  JL    @H1_2
  SUB   AL,2

@H1_2:
  CMP   AL, byte [EBX+BHCPMN_]
  JGE   @H1_3
  MOV   AL, byte [EBX+BHCPMN_]

@H1_3:
  CMP   AL,3
  JGE   @H1_4
  MOV   AL,3

@H1_4:
  SUB   AH,AL
  CMP   AH,3
  JGE   @H1_5
  MOV   AH,3

@H1_5:
  MOV   BL,[NSIDE_]
  CMP   byte [EBX+HCP_S_],AH        { HCP_S(NSIDE)>=max(3, 24-2*LLEVEL-        }
  JGE   @H1_6                       {     max(BHCPMN(PSIDE),BTPMN(PSIDE)-2,3)) ? }

  CMP   [DOWN_],$F4                 { DOWN=min(DOWN, -12) }
  JLE   @H1_6
  MOV   [DOWN_],$F4

@H1_6:
  CMP   [TSUIT_],4
  JE    @H1_6_1
  XOR   BX,BX
  MOV   BL,[TSUIT_]
  SHL   BX,2
  ADD   BL,[NSIDE_]
  CMP   byte [EBX+BSUITMN_],5      { BSUITMN(NSIDE,TSUIT)=<5 ? }
  JLE   @H1_6_0

  MOV   BL,[NSIDE_]
  CMP   byte [EBX+PLYTRK_],16      { PLYTRK(NSIDE)>=16 ? }
  JL    @H1_6_1
  MOV   BL,[TSUIT_]
  SHL   BX,2
  ADD   BL,[NSIDE_]

@H1_6_0:
  CMP   byte [EBX+LEN_],7          { LEN(NSIDE,TSUIT)>=7 ? }
  JGE   @H2

@H1_6_1:
  CMP   [BID1_],1                   { BID1=1 ? }
  JE    @H2

  CMP   [LLEVEL_],3
  JNE   @H1_6_2
  CMP   [LSUIT_],4
  JE    @H1_6_4
  JMP   @H1_6_6

@H1_6_2:
  CMP   [LLEVEL_],4
  JL    @H1_6_6
  JG    @H1_6_4
  CMP   [LSUIT_],2
  JL    @H1_6_6

@H1_6_4:
  MOV   AH,3                        { ALPHA=3 IF OPP BIDS GAME }
  JMP   @H1_6_8

@H1_6_6:
  MOV   AH,4                        { ALPHA=4 OTHERWISE }

@H1_6_8:
  XOR   AL,AL                       { BETA=0 IF LSUIT=4 }
  CMP   [LSUIT_],4
  JE    @H1_6_9
  XOR   BX,BX
  MOV   BL,[PSIDE_]
  MOV   AL,1
  SUB   AL, byte [EBX+HCP_S_]       { BETA=max(1-HCP_S(PSIDE),0) IF LSUIT<>4 }
  JNS   @H1_6_9
  XOR   AL,AL

@H1_6_9:
  SUB   AH,AL
  CMP   [DOWN_],AH                  { DOWN>=ALPHA-BETA ?  }
  JL    @H1_7
  CMP   [DBL_],0                    { DBL=0 ? }
  JNE   @PASS
  JMP   @DOUBLE

@H1_7:
  CMP   [DOWN_],$FD                 { DOWN>=-3 ? }
  JGE   @PASS
  CMP   [ST_],3                     { ST=3 ? }
  JE    @PASS
  MOV   AH,[LLEVEL_]
  MOV   DL,[TSUIT_]
  CMP   DL,[LSUIT_]                 { TSUIT>LSUIT ? }
  JG    @H1_7_2
  INC   AH                          { AH: CHEAPEST LEVEL. }

@H1_7_2:
  CMP   AH,4                        { CHEAPEST LEVEL>=4 ? }
  JGE   @PASS

@H1_8:
  MOV   AL,[VUL_]
  CMP   [NSIDE_],2                  { NS SIDE ? }
  JL    @H1_9
  CMP   AL,0
  JE    @H1_9
  CMP   AL,3
  JE    @H1_9
  XOR   AL,3                        { 1 <==> 2 }

@H1_9:
  AND   AL,1                        { NSIDE IS VUL ? }
  JNZ   @PASS
  MOV   AL,[ML_]
  CMP   AH,2
  JG    @H1_10
  JL    @H1_9_2
  CMP   [TSUIT_],4
  JE    @H1_11

@H1_9_2:
  INC   AL
  JMP   @H1_11

@H1_10:
  ADD   AL,[MLPLUS_]

@H1_11:                             { ML+ALPHA>=CHEAPEST LEVEL ? (NON-VUL)}
  CMP   AL,AH                       { ALPHA=1  IF (CHEAPEST LEVEL=1) OR           }
  JL    @PASS                       {             (CHEAPEST LEVEL=2 AND TSUIT=<3) }
  JMP   @CHEAP                      {      =MLPLUS IF CHEAPEST LEVEL=3            }

{=============================================================================}

@H2:
  CMP   [LLEVEL_],3                 { LLEVEL=<3 ? }
  JG    @H3
  XOR   BX,BX
  MOV   BL,[LSUIT_]
  CMP   BL,4
  JE    @H3
  SHL   BX,2                        { / ARTIFICIAL SUIT BID ? / }
  ADD   BL,[LSIDE_]
  CMP   byte [EBX+BSUITMN_],3       { OPPONENTS' REAL SUIT ? }
  JGE   @H3
  XOR   BX,1
  CMP   byte [EBX+BSUITMN_],3       { OPPONENTS' REAL SUIT ? }
  JGE   @H3
  XOR   BX,2
  CMP   byte [EBX+BSUITMN_],4       { REAL SUIT OF OUR SIDE ? }
  JGE   @H2_2
  XOR   BX,1
  CMP   byte [EBX+BSUITMN_],4       { REAL SUIT OF OUR SIDE ? }
  JL    @H3

@H2_2:
  SUB   [DOWN_],12                  { DOWN=DOWN-12 WHEN OPPONETS' ARTIFICIAL BID}

{=============================================================================}

@H3:
  XOR   BX,BX
  MOV   BL,[PSIDE_]
  MOV   AL, byte [EBX+BHCPMN_]
  MOV   BL,[NSIDE_]
  ADD   AL, byte [EBX+HCP_S_]       { AL: GAMMA= HCP_S(NSIDE)+BHCPMN(PSIDE)+SL }
  CMP   [LLEVEL_],5
  JL    @H3_A1
  ADD   AL,2                        { SL=2 IF OPP BIDS 5-LEVEL }
  CMP   [LLEVEL_],6
  JL    @H3_A1
  ADD   AL,2                        { SL=4 IF OPP BIDS 6-LEVEL }
  CMP   [LLEVEL_],7
  JL    @H3_A1
  ADD   AL,2                        { SL=6 IF OPP BIDS 7-LEVEL }

@H3_A1:
  MOV   BL,[PSIDE_]
  MOV   AH, byte [EBX+PHCPMN_]
  ADD   AH,2
  CMP   byte [EBX+BHCPMN_],AH
  JL    @H3_A2
  DEC   AL                          { GAMMA=GAMMA-1 IF BHCPMN(PSIDE)>=PHCPMN(PSIDE)+2 }
  JNS   @H3_A2
  XOR   AL,AL

@H3_A2:
  MOV   AH,3                        { AH: ALPHA=3 }

  CMP   [LLEVEL_],3
  JNE   @H3_A3
  CMP   [LSUIT_],4
  JE    @H3_B
  JMP   @H3_C

@H3_A3:
  CMP   [LLEVEL_],4
  JL    @H3_C
  JG    @H3_B
  CMP   [LSUIT_],2
  JL    @H3_C

@H3_B:                              { / OPPONENT BID GAME / }
  MOV   AH,2                        { ALPHA=2 }
  JMP   @H3_D

@H3_C:                              { / OPPONENT BID PART SCORE / }
  CMP   [TEAMMODE_],0
  JNE   @H3_D
  MOV   AH,2                        { ALPHA=2 IF TEAMMODE=0 }

@H3_D:
  CMP   AL,23
  JL    @H3_E
  CMP   [LLEVEL_],3
  JL    @H3_E                       { BETA=1 IF LLEVEL>=3 AND 23HCP IN COMBINED HANDS }
  DEC   AH                          { BETA=0 OTHERWISE }

@H3_E:
  CMP   [LLEVEL_],6
  JL    @H3_F                       { DELTA=0 IF NOT SLAM }
  INC   AH
  XOR   BX,BX
  MOV   BL,[LSUIT_]
  CMP   BL,4
  JE    @H3_F                       { DELTA=1 IF 6NT OR 7NT }

  SHL   BX,2
  ADD   BL,[NSIDE_]
  CMP   byte [EBX+STRG_],3
  JE    @H3_F                       { DELTA=1 IF STRG(OPP SUIT)=3 }
  JG    @H3_E1
  INC   AH                          { DELTA=2 IF STRG(OPP SUIT)<3 }
  JMP   @H3_F

@H3_E1:
  DEC   AH                          { DELTA=0 IF STRG(OPP SUIT)=4 }
  CMP   byte [EBX+STRG_],5
  JL    @H3_F
  SUB   AH,2                        { DELTA=-2 IF STRG(OPP SUIT)>=5 }

@H3_F:                              { ======== CALCULATE TOTAL TRICKS ======== }
  MOV   AL,0
  CMP   [LSUIT_],4
  JE    @H3_F_8
  CMP   [ML_],0
  JLE   @H3_F_8
  MOV   DL,0                        { DL: MAX COMBINED LENGTH }
  MOV   DH,$F                       { DH: MIN COMBINED LENGTH }

  XOR   BX,BX
  MOV   BL,[NSIDE_]                 { START FROM CLUB }

@H3_F_1:
  MOV   AL, byte [LEN_+EBX]
  XOR   BX,1
  ADD   AL, byte [LEN_+EBX]
  CMP   AL,7
  JL    @H3_F_3
  CMP   DL,AL
  JGE   @H3_F_5
  MOV   DL,AL
  JMP   @H3_F_5

@H3_F_3:
  CMP   DH,AL
  JLE   @H3_F_5
  MOV   DH,AL

@H3_F_5:
  ADD   BL,4                        { NEXT SUIT }
  CMP   BL,16
  JL    @H3_F_1
                                    { ======== END OF CALCULATE TOTAL TRICKS ======== }
  MOV   AL,DL
  ADD   AL,13
  SUB   AL,DH                       { AL: Ttrump (TOTAL NUMBER OF TRUMPS NS AND EW) }
  SUB   AL,[ML_]                    {     Ttrick = (ML+6)+(LLEVEL+6)                }
  SUB   AL,[LLEVEL_]                { *** The Law of Total Tricks *** }
  SUB   AL,12                       { 60% sure Ttrump>=Ttrick }
  ADD   AL,3                        { 90% sure Ttrump+1>=Ttrick }
                                    { ADD (Ttrump+1)-Ttrick+2 TO DOUBLE FACTORE }
@H3_F_8:
  ADD   AH,AL
  CMP   [DOWN_],AH                  { DOWN>=ALPHA-BETA+DELTA ? }
  JL    @H4

  CMP   [NSIDE_],0                  { LSIDE IS PREVIOUS PLAYER ? }
  JNE   @H3_1_1
  CMP   [LSIDE_],3
  JE    @H3_2
  JMP   @H3_6

@H3_1_1:
  CMP   [NSIDE_],1
  JNE   @H3_1_2
  CMP   [LSIDE_],2
  JE    @H3_2
  JMP   @H3_6

@H3_1_2:
  CMP   [NSIDE_],2
  JNE   @H3_1_3
  CMP   [LSIDE_],0
  JE    @H3_2
  JMP   @H3_6

@H3_1_3:
  CMP   [LSIDE_],1
  JE    @H3_2
  JMP   @H3_6

@H3_2:
  CMP   [PT4NT_],1                  { PARTNER BID 4NT BLACKWOOD ? }
  JNE   @H3_2_3
  XOR   BX,BX
  MOV   BL,[LSUIT_]
  SHL   BX,2
  ADD   BL,[NSIDE_]
  CMP   byte [LEN_+EBX],3
  JL    @H4
  CMP   byte [STRG_+EBX],3          { LEN(NSIDE,LSUIT)>=3 AND STRG(NSIDE,LSUIT)>=3 ? }
  JL    @H4
  JMP   @H3_6

@H3_2_3:
  CMP   [TSUIT_],4                  { TSUIT<>4 ? }
  JE    @H3_6

  XOR   BX,BX
  MOV   BL,[LSUIT_]
  SHL   BX,2
  ADD   BL,[NSIDE_]
  CMP   byte [LEN_+EBX],3
  JG    @H3_6
  JE    @H3_2_5
  CMP   byte [STRG_+EBX],2          { LEN(NSIDE,LSUIT)=<2 AND STRG(NSIDE,LSUIT)=<2 ? }
  JG    @H3_6
  JMP   @H3_3

@H3_2_5:
  CMP   byte [STRG_+EBX],1          { LEN(NSIDE,LSUIT)=3 AND STRG(NSIDE,LSUIT)=<1 ? }
  JG    @H3_6

@H3_3:
  MOV   BL,[NSIDE_]
  MOV   AL, byte [EBX+BHCPMN_]
  ADD   AL,2
  CMP   byte [EBX+HCP_S_],AL        { HCP_S(NSIDE)<BHCPMN(NSIDE)+2 ? }
  JL    @H4

@H3_6:
  CMP   [DBL_],0                    { DBL=0 ? }
  JNE   @PASS
  JMP   @DOUBLE

@H4:                                { PENALTY ? }
  CMP   [LLEVEL_],4
  JG    @H4_2
  CMP   [LSUIT_],4
  JE    @H4_0D
  XOR   BX,BX
  MOV   BL,[LSUIT_]
  SHL   BX,2
  ADD   BL,[PSIDE_]
  CMP   byte [BSUITMN_+EBX],3       { PARTNER'S PENALTY DOUBLE OR PENALTY PASS ? }
  JGE   @H4_2
  CMP   [DBL_],2
  JNE   @H4_0D
  XOR   BX,1
  CMP   byte [BSUITMN_+EBX],3       { ..X-P-P-XX ? }
  JGE   @H4_2

@H4_0D:                             { TAKEOUT DOUBLE? }
  CMP   [LLEVEL_],3
  JG    @H4_3
  XOR   BX,BX
  MOV   BL,[NSIDE_]
  CMP   byte [EBX+BTPMN_],0         { BTPMN(NSIDE)=0 ? }
  JE    @H4_0F
  MOV   BL,[LSUIT_]
  SHL   BX,2
  ADD   BL,[PSIDE_]
  CMP   byte [BSUITMN_+EBX],0       { BSUITMN(PSIDE,LSUIT)=0 ? }
  JG    @H4_3
  CMP   byte [BSUITMX_+EBX],3       { BSUITMX(PSIDE,LSUIT)=<3 ? }
  JG    @H4_3

@H4_0F:
  MOV   CL,3                        {CL: SUIT NO.}
  MOV   CH,0                        {CH: NUMBER OF UNBID SUITS}

@H4_1:
  MOV   BL,CL
  CMP   byte [EBX+OPPSUIT_],1
  JE    @H4_1_3
  CMP   byte [EBX+OPPCOUNT_],0
  JNE   @H4_1_3
  SHL   BX,2
  ADD   BL,[PSIDE_]
  CMP   byte [BSUITMN_+EBX],2       { SUPPORT TO ALL UNBID SUITS ? }
  JL    @H4_3
  JE    @H4_1_3
  INC   CH

@H4_1_3:
  DEC   CL
  JNS   @H4_1
  CMP   CH,1                        { AT LEAST TWO 3+CARD UNBID SUIT? }
  JG    @H4_1_5
  JL    @H4_3
                                    { / ONLY ONE UNBID SUIT CASE / }
  MOV   CL,3                        {CL: SUIT NO.}

@H4_1_3B:
  MOV   BL,CL
  CMP   byte [EBX+OPPSUIT_],1
  JE    @H4_1_3D
  CMP   byte [EBX+OPPCOUNT_],0
  JNE   @H4_1_3D
  SHL   BX,2
  ADD   BL,[PSIDE_]
  CMP   byte [BSUITMN_+EBX],4       { 4+CARD IN THE UNBID SUITS ? }
  JGE   @H4_1_3E

@H4_1_3D:
  DEC   CL
  JNS   @H4_1_3B
  JMP   @H4_3

@H4_1_3E:
  MOV   CL,3                        {CL: SUIT NO.}

@H4_1_3G:
  MOV   BL,CL
  CMP   byte [EBX+OPPSUIT_],1
  JE    @H4_1_3H
  CMP   byte [EBX+OPPCOUNT_],0
  JE    @H4_1_3H
  SHL   BX,2
  ADD   BL,[PSIDE_]
  CMP   byte [BSUITMN_+EBX],4       { 4+CARD IN THE BID SUITS ? }
  JGE   @H4_1_5

@H4_1_3H:
  DEC   CL
  JNS   @H4_1_3G
  JMP   @H4_3

@H4_1_5:                            { / TAKEOUT DOUBLE CASE / }
  CMP   [DBL_],0
  JE    @H4_3
  MOV   [MLPLUS_],0
  MOV   AL,[MLADJ_]
  ADD   AL,2                        { MLPLUS=0 AND             }
  ADD   [ML_],AL                    { ML=ML+MLADJ+2  IF DBL<>0 }
  JMP   @H4_3

@H4_2:                              { / PENALTY DOUBLE CASE BY PARTNER / }
  XOR   AH,AH
  CMP   [DBL_],1
  JNE   @H4_2_2
  XOR   BX,BX
  MOV   BL,[NSIDE_]
  MOV   AL, byte [EBX+BHCPMN_]
  SUB   AL, byte [EBX+HCP_]
  JS    @H4_2_2
  SHR   AL,1
  MOV   AH,AL

@H4_2_2:
  SUB   [DOWN_],AH                  { DOWN=DOWN - (BHCPMN(NSIDE)-HCP(NSIDE))/3 IF DBL=1 }
  MOV   AH,$FB
  CMP   [FITFLAG_],3                { DOWN>=-5-ALPHA-BETA ? }
  JE    @H4_2_2A                    { ALPHA=0 IF FITFLAG=3}
  SUB   AH,2                        { ALPHA=2 IF FITFLAG<>3}
                                    { BETA=2 IF LLEVEL=5 }
@H4_2_2A:                           { BETA=5 IF LLEVEL>=6 }
  CMP   [LLEVEL_],5
  JL    @H4_2_3
  JG    @H4_2_2B
  SUB   AH,2
  JMP   @H4_2_3

@H4_2_2B:
  CMP   [LLEVEL_],6
  SUB   AH,5

@H4_2_3:
  CMP   [DOWN_],AH
  JL    @H4_3

@H4_2_4:
  CMP   [DBL_],0
  JNE   @PASS

@H4_3:
  CMP   [OPPARTIF_],0               { ARTIFICIAL SUIT BID ? }
  JE    @H4_3_1
  CMP   [DBL_],0                    { DBL<>0 ? }
  JE    @H4_3_1
  XOR   BX,BX
  MOV   BL,[LSUIT_]
  CMP   BL,4
  JE    @H4_3_1
  SHL   BX,2
  ADD   BL,[NSIDE_]
  CMP   byte [EBX+BSUITMN_],4       { REAL SUIT OF OUR SIDE ? }
  JGE   @PASS
  XOR   BX,1
  CMP   byte [EBX+BSUITMN_],4       { REAL SUIT OF OUR SIDE ? }
  JGE   @PASS

@H4_3_1:
  CMP   [DBL_],0                    { NON DOUBLE CASE ? }
  JNE   @H4_3_10

  CMP   [TSUIT_],4                  { TSUIT<>4 ? }
  JE    @H4_3_10

  XOR   BX,BX
  MOV   BL,[TSUIT_]
  SHL   BX,2
  ADD   BL,[NSIDE_]
  MOV   AH, byte [EBX+BSUITMN_]
  ADD   AH, byte [EBX+AFTERFIT_]
  CMP   AH, byte [EBX+LEN_]         { BSUITMN(NSIDE,TSUIT)+AFTERFIT(NSIDE,TSUIT) }
  JGE   @H4_3_2                     {                      >= LEN(NSIDE,TSUIT) ? }

  CMP   [FITFLAG_],3                { FITFLAG<>3 ? }
  JE    @H4_3_10
  CMP   byte [EBX+LEN_],2           { LEN(NSIDE,TSUIT)=<2 ? }
  JG    @H4_3_10
  JL    @H4_3_2
  CMP   byte [EBX+STRG_],0          { STRG(NSIDE,TSUIT)=0 ? }
  JG    @H4_3_10

@H4_3_2:
  MOV   BL,[NSIDE_]
  MOV   DL, byte [EBX+HCP_]
  ADD   DL,3
  CMP   DL, byte [EBX+BTPMN_]       { HCP(NSIDE)=<BTPMN(NSIDE)-3 }
  JG    @H4_3_4
  CMP   DL, byte [EBX+BHCPMX_]      { HCP(NSIDE)=<BHCPMX(NSIDE)-3 }
  JLE   @H4_3_10

@H4_3_4:                            { / SET P / }
  MOV   BL,[TSUIT_]
  SHL   BX,2
  ADD   BL,[NSIDE_]
  CMP   byte [EBX+LEN_],3           { TRUMP LENGTH OF NSIDE >= 3 ? }
  JL    @H4_3_5
  MOV   BL,[NSIDE_]
  MOV   DL, byte [EBX+TP_]          { P=TP(NSIDE) }
  JMP   @H4_3_6

@H4_3_5:
  MOV   BL,[NSIDE_]
  MOV   DL, byte [EBX+HCP_]         { P=HCP(NSIDE) }

@H4_3_6:
  SUB   DL,[DIFFTP_]                { P=P-DIFFTP }
  MOV   AL, byte [EBX+BTPMN_]
  INC   AL
  CMP   DL,AL                       { P=<BTPMN(NSIDE)+1 }
  JG    @H4_3_10
  JMP   @PASS

@H4_3_10:
  MOV   AL,[ML_]
  CMP   AL,[LLEVEL_]                { ML > OPPONENT'S BID LEVEL ?     }
  JL    @H4_3_13                    { THIS HAPPENS WHEN PARTNER'S TAKEOUT DOUBLE }
  JE    @H4_3_11
  JMP   @H4_3_12

@H4_3_11:
  MOV   AL,[TSUIT_]
  CMP   AL,[LSUIT_]
  JLE   @H4_3_13

@H4_3_12:
  CMP   [DOWN_],1                   { DOWN=<1 ? }
  JLE   @CHEAP

@H4_3_13:
  CMP   [OPPARTIF_],0               { OPPARTIF=0 OR NOT BIDDABLE AT 4 OR LOWER LEVEL ? }
  JE    @H4_3_14
  CMP   [LLEVEL_],5
  JGE   @H4_3_14
  CMP   [LLEVEL_],3
  JLE   @H4_3_13_4
  MOV   AL,[TSUIT_]
  CMP   AL,[LSUIT_]
  JLE   @H4_3_14

@H4_3_13_4:
  MOV   [CLOSE_],0                  { CLOSE=0 }
  JMP   @H5

@H4_3_14:
  MOV   AL,[LLEVEL_]
  INC   AL
  SHR   AL,1
  NEG   AL

  XOR   BX,BX
  MOV   BL,[LSUIT_]
  CMP   BL,4
  JE    @H4_3_18
  CMP   byte [TOTLEN_+EBX],5
  JL    @H4_3_16
  JE    @H4_3_15
  SUB   AL,2                        { ALPHA=2 IF 6+CARD IN OPP'S SUIT }
  JMP   @H4_3_18

@H4_3_15:
  CMP   [LLEVEL_],3
  JL    @H4_3_18
  SUB   AL,1                        { ALPHA=1 IF 5-CARD IN OPP'S SUIT AND LLEVEL>=3 }
  JMP   @H4_3_18

@H4_3_16:
  CMP   byte [TOTLEN_+EBX],3
  JG    @H4_3_18
  ADD   AL,1                        { ALPHA=-1 IF 3 OR LESS CARD IN OPP'S SUIT }

@H4_3_18:
  DEC   AL                          { BETA=1 IF FITFLAG=3 }
  CMP   [FITFLAG_],3
  JE    @H4_4
  SUB   AL,2                        { BETA=3 IF FITFLAG<>3 }

@H4_4:
  MOV   AH,[LLEVEL_]
  MOV   DL,[TSUIT_]
  CMP   DL,[LSUIT_]                 { TSUIT>LSUIT ? }
  JG    @H4_4A
  INC   AH                          { AH: CHEAPEST LEVEL. }

@H4_4A:
  CMP   [LLEVEL_],4
  JNE   @H4_4B
  CMP   [LSUIT_],1
  JG    @H4_4B
  SUB   AL,3                        { DELTA=3 IF LAST BID IS 4C, 4D }
  JMP   @H4_4C

@H4_4B:
  CMP   AH,4
  JL    @H4_4C
  SUB   AL,2                        { DELTA=2 IF CHEAPEST LEVEL>=4 }

@H4_4C:
  SUB   AH,[ML_]
  SUB   AH,[MLPLUS_]
  CMP   AH,2
  JL    @H4_4D
  SUB   AL,1                        { GAMMA=1 IF CHEAPEST LEVEL-ML-MLPLUS>=2 }

@H4_4D:
  CMP   [DOWN_],AL                  { DOWN>=-(LLEVEL+1)/2-ALPHA-BETA-GAMMA-DELTA ? }
  JL    @H4_6

  MOV   [CLOSE_],0                  { CLOSE=0 }
  CMP   [DBL_],0                    { DBL=0 ? }
  JE    @H4_5
  CMP   [DOWN_],0                   { DOWN>=0 ? }
  JL    @H5

@H4_5:
  JMP   @PASS

@H4_6:
  MOV   [CLOSE_],0
  SUB   AL,2
  CMP   [DOWN_],AL
  JL    @H5
  MOV   [CLOSE_],1                  { CLOSE=1 IF DOWN>=-(LLEVEL+1)/2-ALPHA-BETA-GAMMA-DELTA-2 }
                                    {       0 OTHERWISE }
@H5:
  CMP   [ST_],3                     { ST=3 ? }
  JNE   @H6
  JMP   @PASS

@H6:
  XOR   CL,CL                       { CL:  I }
  CMP   [DBL_],1                    { DBL ? }
  JL    @H6_4
  JE    @H6_2
 {                                 / REDOUBLE / }
  CMP   [LLEVEL_],1
  JNE   @H7
  CMP   [LSUIT_],1                  { 1DXX OR LOWER? }
  JLE   @H10
  JMP   @H7
 {                                 / DOUBLE / }
@H6_2:
  CMP   [LLEVEL_],2
  JL    @H10
  JG    @H7
  CMP   [LSUIT_],1                  { 2DX OR LOWER? }
  JLE   @H10
  JMP   @H7
 {                                 / NON DOUBLE / }
@H6_4:
  CMP   [LLEVEL_],3
  JL    @H10
  JG    @H6_6
  CMP   [LSUIT_],4                  { 3NT? }
  JNE   @H10
  INC   CL
  JMP   @H10

@H6_6:
  CMP   [LLEVEL_],4
  JG    @H7
  CMP   [LSUIT_],1
  JLE   @H10

@H7:
  INC   CL

@H8:
  CMP   [LLEVEL_],5
  JLE   @H10
  INC   CL
  CMP   [LLEVEL_],6
  JE    @H10
  INC   CL

@H10:
  MOV   CH,[VUL_]                   { CH: J }
  CMP   [NSIDE_],1                  { EW SIDE ? }
  JG    @H12
  CMP   CH,0
  JE    @H12
  CMP   CH,3
  JE    @H12
  XOR   CH,3

@H12:
  XOR   BX,BX
  MOV   BL,CH
  SHL   BX,2
  ADD   BL,CL
  MOV   AL, byte [DOWNTB_+EBX]      { AL: DW=DOWNTB(I,J) }
  CMP   AL,4
  JL    @H12_4
  CMP   [TSUIT_],4
  JE    @H12_4
  XOR   BX,BX
  MOV   BL,[TSUIT_]
  SHL   BX,2
  ADD   BL,[NSIDE_]
  MOV   AH, byte [EBX+LEN_]
  XOR   BX,1
  ADD   AH, byte [EBX+BSUITMN_]
  CMP   AH,9
  JGE   @H12_4
  DEC   AL                          { DW=DW-1 IF DW>=4 AND 8 OR LESS SURE FIT }

@H12_4:
  CMP   AL,1
  JG    @H13
  MOV   [CLOSE_],0                  { CLOSE=0 IF DW=1 }

@H13:
  MOV   AH,[LLEVEL_]
  MOV   DL,[TSUIT_]
  CMP   DL,[LSUIT_]                 { TSUIT>LSUIT ? }
  JG    @H13_0
  INC   AH                          { AH: CHEAPEST LEVEL. }

@H13_0:
  CMP   AH,5
  JGE   @H13_1
  CMP   [FITFLAG_],3
  JNE   @H13_1
  SUB   AH,[MLPLUS_]                { GAMMA=0      IF CHEPEST LEVEL>=5 OR FITFLAG<>3 }
                                    { GAMMA=MLPLUS OTHERWISE }
@H13_1:
  SUB   AH,[ML_]
  ADD   AH,[CLOSE_]
  CMP   AL,AH                       { DW > CHEAPEST LEVEL - ML - GAMMA + CLOSE ? }
  JLE   @H13_3

  CMP   [DBL_],0                    { DBL=0 ? }
  JNE   @H13_4
  CMP   [TSUIT_],4
  JE    @H13_4
  XOR   BX,BX
  MOV   BL,[NSIDE_]
  MOV   DL, byte [EBX+TP_]
  MOV   BL,[PSIDE_]
  MOV   CL, byte [EBX+BTPMN_]
  CMP   CL,3
  JGE   @H13_1_1
  MOV   CL,3

@H13_1_1:
  ADD   DL, CL
  SUB   DL,[DIFFTP_]                { DL: P=TP(NSIDE)+max(BTPMN(PSIDE),3)-DIFFTP }
  MOV   BL,[TSUIT_]
  SHL   BX,2
  ADD   BL,[NSIDE_]
  MOV   DH, byte [EBX+LEN_]
  SUB   BL,[NSIDE_]
  ADD   BL,[PSIDE_]
  ADD   DH, byte [EBX+BSUITMN_]
  CMP   DH,9
  JL    @H13_1_2
  INC   DL                          { ALPHAP=1 IF SURE 9 FIT }
  CMP   DH,9
  JE    @H13_1_2
  INC   DL                          { ALPHAP=2 IF SURE 10+ FIT }

@H13_1_2:
  MOV   CH,[VUL_]                   { CH: =0 IF NON-VUL   =1 IF VUL. }
  CMP   [NSIDE_],2
  JL    @H13_1_4
  SHR   CH,1
  JMP   @H13_1_5

@H13_1_4:
  AND   CH,1

@H13_1_5:
  MOV   CL,[LLEVEL_]
  MOV   DH,[TSUIT_]
  CMP   DH,[LSUIT_]                 { TSUIT>LSUIT ? }
  JG    @H13_1_6
  INC   CL                          { CL: CHEAPEST LEVEL. }

@H13_1_6:
  CMP   CL,2
  JE    @H13_1_8
  CMP   CL,3
  JE    @H13_1_10
  JMP   @H13_4

@H13_1_8:                           { / CHEAPEST LEVEL=2 / }
  CMP   CH,1
  JE    @H13_1_9
  CMP   DL,15                       { P>=15-ALPHA ? IF NON-VUL }
  JGE   @H13_4
  JMP   @H13_3

@H13_1_9:
  CMP   DL,17                       { P>=17-ALPHA ? IF VUL }
  JGE   @H13_4
  JMP   @H13_3

@H13_1_10:                          { / CHEAPEST LEVEL=3 / }
  CMP   CH,1
  JE    @H13_1_11
  CMP   DL,18                       { P>=18-ALPHA ? IF NON-VUL }
  JGE   @H13_4
  JMP   @H13_3

@H13_1_11:
  CMP   DL,20                       { P>=20-ALPHA ? IF VUL }
  JGE   @H13_4

@H13_3:                             { / NON-COMPETE CASE / }
  CMP   [DBL_],0                    { DBL<>0 ? }
  JNE   @H13_6
  JMP   @PASS

@H13_4:                             { / COMPETE CASE / }
  CMP   [DBL_],0                    { DBL=0 ? }
  JNE   @H13_9
  CMP   [TSUIT_],4                  { TSUIT=4 ? }
  JE    @PASS
  XOR   BX,BX
  MOV   BL,[TSUIT_]
  CMP   byte [TOTLEN_+EBX],7        { 7-CARD OR SHORTER TRUMP FIT ? }
  JLE   @PASS

  SHL   BX,2
  ADD   BL,[NSIDE_]
  CMP   byte [EBX+LEN_],4           { 4-CARD SUIT WHICH PARTNER DOES NOT BID ? }
  JG    @H13_9
  XOR   BX,1
  CMP   byte [EBX+BSUITMN_],2
  JLE   @PASS
  JMP   @H13_9

@H13_6:
  MOV   BL,$FB
  SUB   BL,[DOWN_]
  JS    @H13_8
  MOV   BH,[LLEVEL_]
  DEC   BH
  SHR   BH,1
  SUB   BL,BH
  JS    @H13_8
  SHR   BL,2
  ADD   AL,BL                       { BL: ALPHA=(-4-DOWN-(LLEVEL+1)/2)/4 }
  CMP   [LLEVEL_],1
  JG    @H13_7
  INC   AL                          { ALPHA=ALPHA+1 IF LLEVEL=1 }

@H13_7:
  CMP   AL,AH                       { CHEAP IF DW+ALPHA > CHEAPEST LEVEL - ML ? }
  JG    @H13_9

@H13_8:
  JMP   @PASS

@H13_9:
  JMP   @CHEAP

 {         ****** RESPONSE TO PARTNER'S BID ****** }

@I1:
  CMP   [GERBER_],0                 { GERBER=0 ? }
  JNE   @I1_5
  CMP   [EOT_],3                    { PARTNER'S BID IS BY BIDDING TABLE ? }
  JG    @I1_0
  JMP   @I1_8

@I1_0:
  CMP   [LSUIT_],4
  JE    @I1_1
  JMP   @I1_7

@I1_1:
  CMP   [LLEVEL_],4                 { 4NT ? }
  JNE   @I1_4
 {                                 /RESPONSE TO 4NT/ }
  XOR   BX,BX
  MOV   BL,[NSIDE_]                 { BX: NSIDE }
  MOV   [ARTIF_],1
  MOV   byte [EBX+ARTIF5_],1
  CMP   [AGSUIT_],4                 { MANUAL INPUT MODE ONLY (COMPUTER TOURNAMENT) }
  JNE   @I1_1_2
  MOV   [LEVEL_],5
  MOV   [SUIT_],0                   { DUMMY BID (5C) }
  JMP   @RET

@I1_1_2:
  CMP   [BWTYPE_],0                 { CHECK BLACKWOOD TYPE }
  JE    @I1_3

  MOV   CX,3                        { CX: SUIT NO. }

@I1_2:
  MOV   BX,CX
  SHL   BX,2
  ADD   BL,[NSIDE_]
  MOV   AL, byte [EBX+BSUITMN_]
  XOR   BX,1
  ADD   AL, byte [EBX+BSUITMN_]
  CMP   AL,8                        { FIT SUIT ? }
  JL    @I1_2_2
  CMP   CL,2
  JE    @I1_2_3
  CMP   CL,0
  JE    @I1_2_3
  SUB   BX,4                         { CHECK BOTH MAJOR OR BOTH MINOR FIT }
  MOV   AH, byte [EBX+BSUITMN_]
  XOR   BX,1
  ADD   AH, byte [EBX+BSUITMN_]
  CMP   AL,AH                        { CHOOSE LONGER FIT SUIT }
  JGE   @I1_2_3
  DEC   CL
  JMP   @I1_2_3

@I1_2_2:
  DEC   CX
  JNS   @I1_2
                                    { NO AGREED SUIT }
  CMP   [BWTYPE_],1                 { CHECK BLACKWOOD TYPE }
  JE    @I1_3
  MOV   CL,[LRSUIT_]                { THE LAST BID SUIT IS ASSUMED AS TRUMPS }
  CMP   CL,4
  JL    @I1_2_3
  MOV   CL,0                        { IF NO BID SUITS, ASSUME THE LOWEST NON-OPP SUIT AS TRUMPS }
  CMP   byte [OPPSUIT_],1
  JNE   @I1_2_3
  MOV   CL,1
  CMP   byte [OPPSUIT_+1],1
  JNE   @I1_2_3
  MOV   CL,2
  CMP   byte [OPPSUIT_+2],1
  JNE   @I1_2_3
  MOV   CL,3

@I1_2_3:
  MOV   [AGSUIT_],CL

@I1_2_4:
  MOV   AL,[NACE_]                  { AL: NUMBER OF KEY CARDS }
  MOV   BL,[AGSUIT_]
  SHL   BX,2
  ADD   BL,[NSIDE_]
  SHL   BX,1
  TEST  word [EBX+HAND_],2
  JZ    @I1_2_5
  INC   AL                          { ADD TRUMP KING TO NUMBER OF KEY CARDS }

@I1_2_5:
  CMP   AL,2
  JE    @I1_2_11
  CMP   AL,5
  JE    @I1_2_11
  CMP   [RKCBTYPE_],1
  JE    @I1_2_8
                                    { 0314 TYPE }
  CMP   AL,1
  JE    @I1_2_6
  CMP   AL,4
  JE    @I1_2_6
  MOV   [LEVEL_],5
  MOV   [SUIT_],0
  JMP   @I1_2_16

@I1_2_6:
  MOV   [LEVEL_],5
  MOV   [SUIT_],1
  JMP   @I1_2_16

@I1_2_8:                            { 1430 TYPE }
  CMP   AL,1
  JE    @I1_2_9
  CMP   AL,4
  JE    @I1_2_9
  MOV   [LEVEL_],5
  MOV   [SUIT_],1
  JMP   @I1_2_16

@I1_2_9:
  MOV   [LEVEL_],5
  MOV   [SUIT_],0
  JMP   @I1_2_16

@I1_2_11:                           { 2 OR 5 KEY CARDS }
  XOR   AH,AH                       { AH: NUMBER OF QUEEN IN TRUMPS }
  TEST  word [EBX+HAND_],4
  JZ    @I1_2_12
  INC   AH
  JMP   @I1_2_14

@I1_2_12:
  SHR   BX,1
  MOV   AL, byte [EBX+LEN_]
  CMP   AL,9                        { 9+ TRUMP IN MY HAND ? }
  JGE   @I1_2_13
  XOR   BX,1
  ADD   AL, byte [EBX+BSUITMN_]
  CMP   AL,10                       { 10+ TRUMP ? }
  JGE   @I1_2_13
  JMP   @I1_2_14

@I1_2_13:
  INC   AH

@I1_2_14:
  ADD   AH,2
  MOV   [LEVEL_],5
  MOV   [SUIT_],AH

@I1_2_16:                           { CHECK VOID SUIT }
  XOR   CX,CX
  MOV   CL,[AGSUIT_]
  MOV   BX,CX
  SHL   BX,2
  ADD   BL,[NSIDE_]
  MOV   AL, byte [EBX+LEN_]
  XOR   BX,1
  ADD   AL, byte [EBX+BSUITMN_]
  CMP   AL,8                        { AGREE SUIT IS FIT SUIT ? }
  JL    @RET
  CMP   [SUIT_],CL                  { RESPONSE SUIT IS TRUMP SUIT ? }
  JNE   @RET
  MOV   CX,3

@I1_2_18:
  MOV   BX,CX
  SHL   BX,2
  ADD   BL,[NSIDE_]
  CMP   byte [EBX+LEN_],0           { VOID SUIT ? }
  JNE   @I1_2_20
  XOR   BX,1
  CMP   byte [EBX+BSUITMN_],4       { PARTNER'S REAL SUIT ? }
  JGE   @I1_2_20
  XOR   BX,1
  CMP   byte [EBX+BSUITMX_],0       { KNOWN VOID ? }
  JE    @I1_2_20

@I1_2_19:
  MOV   [LEVEL_],6                  { JUMP TO 6 }
  JMP   @RET

@I1_2_20:
  DEC   CX
  JNS   @I1_2_18
  JMP   @RET

@I1_3:                              { / SIMPLE BLACKWOOD / }
  MOV   AL,[NACE_]
  CMP   AL,4                        { 4 ACES ? }
  JNE   @I1_3_2
  XOR   AL,AL

@I1_3_2:
  MOV   [LEVEL_],5
  MOV   [SUIT_],AL
  JMP   @RET

@I1_4:
  CMP   [LLEVEL_],5                 { 5NT ? }
  JE    @I1_4_2
  JMP   @I1_8

@I1_4_2:
  CMP   [FQASK_],6                  { EXCEPTIONAL CASE: }
  JE    @I1_8                       { RKCB 4NT-5D-5H-5N }
  CMP   [FQASK_],7                  { EXCEPTIONAL CASE: }
  JE    @I1_4_4                     { RKCB 4NT-5C-5D-5S-5N }
  CMP   [F4NT_],2                   { F4NT=2 ? }
  JE    @I1_4_4
  CMP   [F4NT_],3                   { F4NT=3 ? }
  JNE   @I1_4_3
  JMP   @PASS

@I1_4_3:
  JMP   @I1_8
 {                                 /RESPONSE TO 5NT/ }
@I1_4_4:
  XOR   BX,BX
  MOV   BL,[NSIDE_]
  MOV   [ARTIF_],2
  MOV   byte [EBX+ARTIF5_],2
  MOV   AL,[NKING_]

  CMP   [AGSUIT_],$FF               { RKCB ON ? }
  JE    @I1_4_6
  CMP   [AGSUIT_],4
  JE    @I1_4_6
  XOR   BX,BX
  MOV   BL,[AGSUIT_]
  SHL   BX,2
  ADD   BL,[NSIDE_]
  SHL   BX,1
  TEST  word [EBX+HAND_],2
  JZ    @I1_4_6
  DEC   AL                          { EXCLUDE TRUMP KING }

@I1_4_6:
  MOV   [LEVEL_],6
  MOV   [SUIT_],AL
  JMP   @RET

 {                                 /GERBER SEQUENCE/ }
@I1_5:
  CMP   [LSUIT_],0
  JE    @I1_5_2
  CMP   [GERBER_],3
  JNE   @I1_6
  CMP   [LSUIT_],4
  JNE   @I1_6
  CMP   [LLEVEL_],4                 { 4NT AFTER GERBER 4C ? }
  JNE   @I1_6
  MOV   [LEVEL_],5                  { BID 5C BECAUSE 4NT IS ESCAPE TO 5C. }
  MOV   [SUIT_],0
  JMP   @RET

@I1_5_2:
  CMP   [LLEVEL_],4                 { 4C ? }
  JNE   @I1_5_4
 {                                 /RESPONSE TO 4C/ }
  XOR   BX,BX
  MOV   BL,[NSIDE_]
  MOV   [ARTIF_],1
  MOV   byte [EBX+ARTIF5_],1
  MOV   AL,[NACE_]
  CMP   AL,4                        { 4 ACES ? }
  JNE   @I1_5_3
  XOR   AL,AL

@I1_5_3:
  MOV   [LEVEL_],4
  INC   AL
  MOV   [SUIT_],AL
  JMP   @RET

@I1_5_4:
  CMP   [LLEVEL_],5                 { 5C ? }
  JNE   @I1_6
  CMP   [GERBER_],3
  JE    @I1_6                       { 4C-4X-4NT-5C ESCAPE SEQUENCE }
 {                                 /RESPONSE TO 5C/ }
  XOR   BX,BX
  MOV   BL,[NSIDE_]
  MOV   [ARTIF_],2
  MOV   byte [EBX+ARTIF5_],2
  MOV   AL,[NKING_]
  CMP   AL,4                        { 4 KING ? }
  JNE   @I1_5_6
  MOV   [LEVEL_],6
  MOV   [SUIT_],0
  JMP   @RET

@I1_5_6:
  MOV   [LEVEL_],5
  INC   AL
  MOV   [SUIT_],AL
  JMP   @RET

@I1_6:
  MOV   AL,[NSIDE_]
  CMP   AL,[OPSIDE_]
  JE    @I1_6_2
  CMP   AL,[OVSIDE_]
  JE    @I1_6_2
  JMP   @I1_8

@I1_6_2:
  JMP   @PASS


@I1_7:
  CMP   [F4NT_],2                   { ESCAPE TO 5NT }
  JNE   @I1_8
  CMP   [LLEVEL_],5
  JNE   @I1_8
  MOV   AL,[LSIDE_]
  CMP   AL,[PSIDE_]                 { PARTNER'S BID ? }
  JNE   @I1_8
  CMP   [TSUIT_],4
  JNE   @I1_7_6
  CMP   [RL_],3
  JNE   @I1_8
  MOV   CL,[LSUIT_]
  CMP   [FQASK_],1
  JE    @I1_7_2
  CMP   [FQASK_],2
  JNE   @I1_7_3

@I1_7_2:                            { AVOID QUEEN ASKING BID WHEN FQASK=1,2  }
  INC   CL                          { 4NT-5C-5D(FQASK=1), 4NT-5D-5H(FQASK=2) }

 {  ****** LOOP  CL=LSUIT+1, ..., 3  ********* }

@I1_7_3:
  INC   CL
  CMP   CL,4
  JGE   @I1_7_4
  MOV   BL,CL
  XOR   BH,BH
  SHL   BX,2
  ADD   BL,[NSIDE_]
  CMP   byte [EBX+BSUITMN_],3       { REAL SUIT }
  JGE   @I1_7_3
  SUB   BL,[NSIDE_]
  ADD   BL,[PSIDE_]
  CMP   byte [EBX+BSUITMN_],3       { REAL SUIT }
  JGE   @I1_7_3
  MOV   [LEVEL_],5                  { 5 IN A NEW SUIT. }
  MOV   [SUIT_],CL
  JMP   @RET

@I1_7_4:
  MOV   [RL_],6                     { RL=6 }
  MOV   [ML_],6
  JMP   @I1_8

@I1_7_6:                            { CHECK IF TSUIT IS NEW SUIT ? }
  CMP   [ML_],6                     { ML>=6 ? }
  JGE   @I1_8
  MOV   CL,[LSUIT_]                 { LSUIT>=TSUIT ? }
  CMP   CL,[TSUIT_]
  JGE   @I1_8

  CMP   [FQASK_],1
  JE    @I1_7_7
  CMP   [FQASK_],2
  JNE   @I1_7_8

@I1_7_7:                            { TSUIT IS QUEEN ASKING BID ? }
  INC   CL                          { 4NT-5C-5D(FQASK=1), 4NT-5D-5H(FQASK=2) }
  CMP   CL,[AGSUIT_]
  JE    @I1_8
  CMP   CL,[TSUIT_]
  JE    @I1_7_9                     { ==> BID 6 }

 {  ****** LOOP  CL=LSUIT+1, ..., 3  ********* }

@I1_7_8:
  INC   CL
  CMP   CL,4
  JGE   @I1_8
  MOV   BL,CL
  XOR   BH,BH
  SHL   BX,2
  ADD   BL,[NSIDE_]
  CMP   byte [EBX+BSUITMN_],3       { REAL SUIT }
  JGE   @I1_7_8
  SUB   BL,[NSIDE_]
  ADD   BL,[PSIDE_]
  CMP   byte [EBX+BSUITMN_],3       { REAL SUIT }
  JGE   @I1_7_8
  CMP   CL,[TSUIT_]                 { TSUIT IS NEW SUIT ? }
  JNE   @I1_7_8

@I1_7_9:
  MOV   [RL_],6                     { RL=6 }
  MOV   [ML_],6

@I1_8:
  CMP   [PENDBL_],1                 { PENDBL=1 (OPP'S PENALTY DOUBLE) ? }
  JE    @J1

  CMP   [DBL_],1                    { 4-LEVEL OR HIGHER DOUBLE }
  JNE   @I1_9                       { AND WE HAVE 21+HCP ?     }
  CMP   [LLEVEL_],4
  JL    @I1_9
  CMP   [TOTHCP_],20
  JG    @J1

@I1_9:
  CMP   [DBL_],2                    { REDOUBLE BY BIDDING TABLE ? }
  JNE   @I2
  CMP   [EOT_],3
  JLE   @J1

@I2:
  CMP   [DBL_],2                    { DBL=2 ? (REDOUBLE) }
  JNE   @I3
  CMP   [EOT_],3                    { EOT>3 ? }
  JLE   @I3
  JMP   @PASS

@I3:
  CMP   [ST_],3                     { ST=3 ? }
  JNE   @I4
  JMP   @PASS

@I4:
  CMP   [RL_],0                     { RL=0 ? }
  JNE   @I4_2
  JMP   @I10

@I4_2:
  MOV   AL,[RL_]
  MOV   AH,[TSUIT_]
  CMP   [LLEVEL_],AL                { OVER RL LEVEL ? }
  JG    @I6
  JE    @I5
  JMP   @RLLEV

@I5:
  CMP   [LSUIT_],AH
  JGE   @I6
  JMP   @RLLEV

@I6:
  CMP   [ST_],1                     { ST=1 (FORCING) ? }
  JNE   @I6_1
  JMP   @CHEAP

@I6_1:
  MOV   BL,[LSUIT_]
  XOR   BH,BH
  CMP   AH,BL                       { LSUIT=TSUIT ? }
  JNE   @I7
  CMP   BL,4                        { NOTRUMP ? }
  JNE   @I7
                                    { / RAISE 3NT TO 5NT ? / }
  CMP   [RL_],3
  JNE   @PASS
  CMP   [LLEVEL_],4
  JG    @PASS
  XOR   BX,BX
  MOV   BL,[PSIDE_]
  MOV   DL, byte [EBX+PHCPMN_]
  INC   DL
  CMP   byte [EBX+BHCPMX_],DL       { BHCPMX(PSIDE)>PHCPMN(PSIDE)+1 ? }
  JLE   @PASS
  DEC   DL
  MOV   BL,[NSIDE_]
  ADD   DL, byte [EBX+HCP_]
  CMP   DL,31                       { HCP(NSIDE)+PHCPMN(PSIDE)>=31 ? }
  JL    @PASS
  MOV   [LEVEL_],5                  { RAISE TO 5NT }
  MOV   [SUIT_],4
  JMP   @RET

@I7:
  CMP   [LSUIT_],AH                 { LSUIT=TSUIT ? }
  JE    @I7_2
  JMP   @I20

@I7_2:
  CMP   [FITFLAG_],3                { FITFLAG=3 ? }
  JNE   @PASS
  CMP   [RL_],4                     { 4 IN A MAJOR BID ? }
  JNE   @PASS
  CMP   [ML_],5
  JNE   @PASS

  XOR   BX,BX
  MOV   BL,[TSUIT_]
  SHL   BX,2
  ADD   BL,[NSIDE_]
  CMP   byte [EBX+LEN_],3           { TRUMP LENGTH OF NSIDE >= 3 ? }
  JL    @I7_4
  MOV   BL,[NSIDE_]
  MOV   DL, byte [EBX+TP_]
  MOV   BL,[PSIDE_]
  ADD   DL, byte [EBX+BTPMN_]       { DL: P=TP(NSIDE)+BTPMN(PARTNER) }
  JMP   @I7_6

@I7_4:
  MOV   BL,[NSIDE_]
  MOV   DL, byte [EBX+HCP_]
  MOV   BL,[PSIDE_]
  ADD   DL, byte [EBX+BTPMN_]       { DL: P=HCP(NSIDE)+BTPMN(PARTNER) }

@I7_6:
  SUB   DL,5
  MOV   BL,[PSIDE_]
  MOV   DH, byte [EBX+BHCPMX_]
  CMP   DH, byte [EBX+BHCPMN_]      { BHCPMX(PARTNER)>BHCPMN(PARTNER) ? }
  JLE   @I8
  INC   DH
  CMP   DH, byte [EBX+BTPMX_]
  JLE   @I7_6A
  MOV   DH, byte [EBX+BTPMX_]       { DH: min(BHCPMX(PARTNER)+1,BTPMX(PARTNER)) }

@I7_6A:
  SUB   DH, byte [EBX+BTPMN_]
  CMP   DH,0                        { DH<=BTPMN(PARTNER) ? }
  JLE   @I8
  CMP   DH,2                        { BETA=6  IF DH-BTPMN(PARTNER)=<2 }
  JG    @I7_7                       {     =5  OTHERWISE }
  DEC   DL

@I7_7:
  CMP   DL,[RLPOINT_]               { P>=RLPOINT+BETA ? }
  JL    @I8
  CMP   [TOTACE_],3                 { TOTACE>=3 ? }
  JL    @I8
  CMP   [TOTKING_],2                { TOTKING>=2 ? }
  JL    @I8

@I7_8:
  MOV   BL,[NSIDE_]
  MOV   DL, byte [EBX+TP_]
  SUB   DL,[DIFFTP_]
  CMP   DL, byte [EBX+BTPMN_]       { TP(NSIDE)-DIFFTP>BTPMN(NSIDE) ? }
  JLE   @I8

  CMP   [TOTHCP_],28                { TOTHCP>=28 ? }
  JGE   @I7_9
  MOV   BL,[TSUIT_]
  CMP   byte [EBX+TOTLEN_],9        { 9+ FIT ? }
  JGE   @I7_9
  JMP   @I8

@I7_9:
  CMP   [LLEVEL_],4
  JG    @I8
  MOV   [LEVEL_],5                  { BID 5 MAJOR. }
  MOV   AL,[TSUIT_]
  MOV   [SUIT_],AL
  JMP   @RET

@I8:
  JMP   @PASS

@I10:
  MOV   AH,[TSUIT_]
  CMP   AH,[LSUIT_]                 { LSUIT=TSUIT ? }
  JE    @I11
  JMP   @I20

@I11:
  XOR   BX,BX
  MOV   BL,[NSIDE_]
  CMP   byte [EBX+TP_],17
  JGE   @I12
  MOV   BL,[PSIDE_]
  CMP   byte [EBX+BTPMN_],3
  JG    @I12                        { TP(NSIDE)<17 AND BTPMN(PARTNER)<=3 ? }
  JMP   @I15

@I12:
  MOV   AL,[LLEVEL_]
  CMP   AL,[ML_]                    { LLEVEL : ML ? }
  JE    @I13
  JL    @I12_2
  JMP   @I15

@I12_2:
  JMP   @UNDER_RL

@I13:
  CMP   AL,2                        { OVER 1 NT ? }
  JGE   @I15
  CMP   AH,4
  JE    @I15
  CMP   [FITFLAG_],3                { FITFLAG=3 ? }
  JNE   @I15
  JMP   @CHEAP

@I15:
  CMP   [ST_],1                     { ST=1 (FORCING) ? }
  JNE   @I16
  JMP   @CHEAP

@I16:
  CMP   [TSUIT_],4
  JE    @PASS
  XOR   BX,BX
  MOV   BL,[NSIDE_]
  MOV   AL, byte [EBX+HCP_]
  CMP   byte [EBX+HCPPLUS_],0
  JNE   @I17
  CMP   byte [EBX+LPT_],0
  JE    @I18

@I17:
  INC   AL                          { ADD 1HCP IF GOOD HAND }

@I18:
  MOV   BL,[PSIDE_]
  ADD   AL, byte [EBX+BHCPMN_]
  CMP   AL,26                       { TRY CUE BID IF COMBINED HAND HCP>=26 }
  JL    @PASS

  CALL  @CHKCUE
  CMP   DL,0
  JE    @PASS
  MOV   [TSUIT_],DH                 { MAKE CUE BID OF OPPONENT'S SUIT. }
  JMP   @CHEAP_9D

@I20:
  CMP   [RL_],0                     { RL=0 ? }
  JE    @I20_6
  CMP   [RL_],3                     { RL=3 ? }
  JNE   @I20_3
  CMP   [LSUIT_],2                  { GAME BID ? }
  JGE   @I20_2
  CMP   [LLEVEL_],5
  JGE   @I25
  JMP   @CHEAP

@I20_2:
  CMP   [LLEVEL_],4
  JGE   @I25
  JMP   @CHEAP

@I20_3:
  MOV   AL,[LLEVEL_]
  CMP   [RL_],AL                    { RL>LLEVEL ? }
  JLE   @I20_4
  JMP   @CHEAP

@I20_4:
  JE    @I20_5
  JMP   @I20_6

@I20_5:
  MOV   AL,[LSUIT_]
  CMP   [TSUIT_],AL                 { TSUIT>LSUIT ? }
  JG    @I23
  JMP   @I25

@I20_6:
  MOV   AL,[LLEVEL_]
  CMP   [ML_],AL                    { ML>LLEVEL ? }
  JLE   @I21
  JMP   @UNDER_RL

@I21:
  JE    @I22
  JMP   @I25

@I22:
  MOV   AL,[LSUIT_]
  CMP   [TSUIT_],AL                 { TSUIT>LSUIT ? }
  JG    @I23
  JMP   @I25

@I23:
  JMP   @CHEAP

@I25:
  XOR   BX,BX
  MOV   BL,[TSUIT_]
  CMP   BL,[LSUIT_]
  JL    @I25_0
  CMP   [NOTSURE_],0                { SURE FIT ? }
  JNE   @I25_0
  MOV   AL, byte [EBX+TOTLEN_]
  MOV   BL,[LSUIT_]
  CMP   AL, byte [EBX+TOTLEN_]      { TOTLEN(TSUIT)>=TOTLEN(LSUIT) ? }
  JL    @I25_0
  MOV   BL,[TSUIT_]
  SHL   BX,2
  ADD   BL,[NSIDE_]
  MOV   AL, byte [EBX+LEN_]
  CMP   AL, byte [EBX+BSUITMN_]     { LONGER THAN ALREADY SHOWN LENGTH ? }
  JG    @CHEAP

@I25_0:
  XOR   BX,BX
  MOV   BL,[LSUIT_]
  CMP   BL,4
  JE    @I25_3
  SHL   BX,2
  ADD   BL,[NSIDE_]
  MOV   AL, byte [EBX+LEN_]
  SUB   BL,[NSIDE_]
  ADD   BL,[PSIDE_]
  ADD   AL, byte [EBX+BSUITMN_]
  CMP   AL,6                        { BSUITMN(LSUIT,PSIDE)+LEN(LSUIT,PSIDE)>=6 ? }
  JL    @I25_1
  MOV   BL,[LSUIT_]
  MOV   AL, byte [EBX+TOTLEN_]
  INC   AL
  MOV   BL,[TSUIT_]
  CMP   AL, byte [EBX+TOTLEN_]      { TOTLEN(LSUIT)>=TOTLEN(TSUIT)-1 ? }
  JGE   @I25_3

@I25_1:                             { /** GET ML OF LSUIT **/ }
  MOV   AL,[TSUIT_]
  MOV   [TSUIT2_],AL                { TSUIT2=TSUIT }
  MOV   AL,[RL_]
  MOV   [RL2_],AL                   { RL2=RL }
  MOV   AL,[ML_]
  MOV   [ML2_],AL                   { ML2=ML }
  MOV   AL,[MLPLUS_]
  MOV   [MLPLUS2_],AL               { MLPLUS2=MLPLUS }
  MOV   AL,[RLPOINT_]
  MOV   [RLPOINT2_],AL              { RLPOINT2=RLPOINT }
  MOV   AL,[DIFFTP_]
  MOV   [DIFFTP2_],AL               { DIFFTP2=DIFFTP }

  MOV   AL,[LSUIT_]
  MOV   [TSUIT_],AL
  CALL  asm_BIDLEV
  MOV   DL,[ML_]                    { DL: ML OF LSUIT }

  MOV   AL,[TSUIT2_]                { RECOVER TSUIT }
  MOV   [TSUIT_],AL
  CALL  @SETFITF
  MOV   AL,[RL2_]
  MOV   [RL_],AL                    { RL=RL2 }
  MOV   AL,[ML2_]
  MOV   [ML_],AL                    { ML=ML2 }
  MOV   AL,[MLPLUS2_]
  MOV   [MLPLUS_],AL                { MLPLUS=MLPLUS2 }
  MOV   AL,[RLPOINT2_]
  MOV   [RLPOINT_],AL               { RLPOINT=RLPOINT2 }
  MOV   AL,[DIFFTP2_]
  MOV   [DIFFTP_],AL                { DIFFTP=DIFFTP2 }
                                    { /** END **/ }

  CMP   [ML_],DL                    { ML OF TSUIT > ML OF LSUIT ? }
  JG    @CHEAP

@I25_3:
  CMP   [PENDBL_],1                 { OPP'S PENALTY DOUBLE ? }
  JNE   @I26
  CMP   [LSUIT_],4
  JE    @CHEAP
  CMP   [FITFLAG_],3
  JE    @CHEAP

  MOV   AL,[LLEVEL_]                { AL: CHEAPEST LEVEL }
  MOV   AH,[TSUIT_]
  CMP   AH,[LSUIT_]
  JG    @I25_5
  INC   AL

@I25_5:
  MOV   AH,[ML_]
  ADD   AH,[MLPLUS_]
  INC   AH
  CMP   AH,AL                       { ML+MLPLUS+1>=CHEAPEST LEVEL ? }
  JGE   @CHEAP

@I26:
  CMP   [FITFLAG_],3
  JE    @I26_1
  XOR   BX,BX
  MOV   BL,[TSUIT_]
  SHL   BX,2
  ADD   BL,[NSIDE_]
  CMP   byte [EBX+LEN_],7           { TRUMP IS GOOD 7+CARD ? }
  JL    @I26_3
  CMP   byte [EBX+STRG_],5
  JGE   @I26_1
  JMP   @I26_3

@I26_1:
  CMP   [LLEVEL_],4
  JG    @I26_3
  MOV   AL,[ML_]
  INC   AL
  CMP   AL,[LLEVEL_]                { ML+1>=LLEVEL AND LLEVEL=<4 ? }
  JL    @I26_3
  JMP   @CHEAP

@I26_3:
  CMP   [PENDBL_],0                 { PENDBL=0 AND ST<>1 (NON-FORCING) ? }
  JNE   @I26_4
  CMP   [ST_],1
  JE    @I26_4
  CMP   [LSUIT_],4
  JE    @I26_4
  CMP   [TSUIT_],4
  JE    @I26_4
  XOR   BX,BX
  MOV   BL,[LSUIT_]
  MOV   AL,[EBX+TOTLEN_]
  MOV   BL,[TSUIT_]
  CMP   AL,[EBX+TOTLEN_]            { TOTLEN(LSUIT)>=TOTLEN(TSUIT) }
  JGE   @I27

@I26_4:
  CMP   [FITFLAG_],2                { FITFLAG>=2 ? }
  JL    @I26_5
  CMP   [TSUIT_],4                  { TSUIT<>4 ? }
  JE    @I27
  JMP   @I26_9

@I26_5:
  CMP   [LLEVEL_],4
  JG    @I27
  JL    @I26_6
  CMP   [LSUIT_],1                  { 4D OR LOWER ? }
  JG    @I27

@I26_6:
  XOR   BX,BX
  MOV   BL,[TSUIT_]
  SHL   BX,2
  ADD   BL,[NSIDE_]
  MOV   AL, byte [EBX+LEN_]         { AL: TRUMP LENGTH }
  CMP   AL,5                        { TRUMP LENGTH OF NSIDE >= 5 ? }
  JL    @I27

  MOV   DL,[LLEVEL_]                { DL: CHEAPEST LEVEL }
  MOV   DH,[TSUIT_]
  CMP   DH,[LSUIT_]
  JG    @I26_6A
  INC   DL

@I26_6A:
  MOV   DH, byte [EBX+STRG_]
  CMP   DH,DL                       { STRG(I)>=CHEAPEST LEVEL(GOOD SUIT) ? }
  JL    @I27

  CMP   AL,5                        { TRUMP LENGTH=<5 OR FITFLAG=0(NEW SUIT) ? }
  JLE   @I26_6C
  CMP   [FITFLAG_],0
  JNE   @I26_6E

@I26_6C:
  MOV   DL,[LLEVEL_]                { DL: CHEAPEST LEVEL }
  MOV   DH,[TSUIT_]
  CMP   DH,[LSUIT_]
  JG    @I26_6D
  INC   DL

@I26_6D:
  MOV   DH,DL
  SHL   DH,1
  ADD   DH,17
  CMP   [TOTHCP_],DH                { TOTHCP>=17+2*CHEAPEST LEVEL ? }
  JL    @I27
  ADD   DL,2
  CMP   [LLEVEL_],DL                { CHEAPEST LEVEL=<TRUMP LENGTH-2 ? }
  JG    @I27

@I26_6E:
  CMP   AL,6
  JLE   @I26_7
  MOV   AL,6

@I26_7:
  CMP   AL, byte [EBX+BSUITMN_]
  JLE   @I27

@I26_9:
  MOV   AL,[TSUIT_]
  CMP   AL,[LSUIT_]
  JLE   @I27
  JMP   @CHEAP

@I27:                               { /** GET ML OF LSUIT **/ }
  MOV   AL,[TSUIT_]
  MOV   [TSUIT2_],AL                { TSUIT2=TSUIT }
  MOV   AL,[RL_]
  MOV   [RL2_],AL                   { RL2=RL }
  MOV   AL,[ML_]
  MOV   [ML2_],AL                   { ML2=ML }
  MOV   AL,[MLPLUS_]
  MOV   [MLPLUS2_],AL               { MLPLUS2=MLPLUS }
  MOV   AL,[RLPOINT_]
  MOV   [RLPOINT2_],AL              { RLPOINT2=RLPOINT }
  MOV   AL,[DIFFTP_]
  MOV   [DIFFTP2_],AL               { DIFFTP2=DIFFTP }

  MOV   AL,[LSUIT_]
  MOV   [TSUIT_],AL
  CALL  asm_BIDLEV
  MOV   DL,[ML_]                    { DL: ML OF LSUIT }

  MOV   AL,[TSUIT2_]                { RECOVER TSUIT }
  MOV   [TSUIT_],AL
  CALL  @SETFITF
  MOV   AL,[RL2_]
  MOV   [RL_],AL                    { RL=RL2 }
  MOV   AL,[ML2_]
  MOV   [ML_],AL                    { ML=ML2 }
  MOV   AL,[MLPLUS2_]
  MOV   [MLPLUS_],AL                { MLPLUS=MLPLUS2 }
  MOV   AL,[RLPOINT2_]
  MOV   [RLPOINT_],AL               { RLPOINT=RLPOINT2 }
  MOV   AL,[DIFFTP2_]
  MOV   [DIFFTP_],AL                { DIFFTP=DIFFTP2 }
                                    { /** END **/ }
  XOR   AL,AL
  XOR   BX,BX
  MOV   BL,[LSUIT_]
  CMP   BX,4
  JE    @I27_2A
  MOV   AL, byte [EBX+TOTLEN_]      { AL: TOTAL LENGTH OF CURRENT BID SUIT. }

@I27_2:
  INC   BX
  CMP   BX,4
  JL    @I27_3

@I27_2A:
  CMP   [ST_],1                     { ST=1 (FORCING) ? }
  JE    @I27_2B
  CMP   [FQASK_],5                  { FQASK=5 OR 6 ? }
  JE    @I27_2B
  CMP   [FQASK_],6
  JE    @I27_2B
  CMP   [F4NT_],2                   { AFTER BLACKWOOD 4NT }
  JNE   @I27_2D
  CMP   [LLEVEL_],5
  JNE   @I27_2D

@I27_2B:
  JMP   @CHEAP

@I27_2D:
  CMP   [F5NT_],2                   { AFTER BLACKWOOD 5NT }
  JNE   @I27_2E
  CMP   [LLEVEL_],6
  JNE   @I27_2E
  JMP   @CHEAP

@I27_2E:
  CMP   AL,7                        { 7+ FIT IN LAST BID SUIT ? }
  JGE   @I27_2H

  MOV   DH,[ML_]
  MOV   AL,[LSUIT_]
  CMP   AL,[TSUIT_]
  JLE   @I27_2F
  DEC   DH                          { ALPHA=1 IF LSUIT>TSUIT }

@I27_2F:
  CMP   [LLEVEL_],DH                { LLEVEL > ML-ALPHA ? }
  JLE   @I27_2G
  CMP   DL,DH                       { ML OF LSUIT > ML-ALPHA ? }
  JG    @I27_2H

@I27_2G:
  CMP   [FITFLAG_],3                { FITFLAG=3 ? }
  JE    @CHEAP
  PUSH  BX
  XOR   BX,BX
  MOV   BL,[TSUIT_]
  SHL   BX,2
  ADD   BL,[NSIDE_]
  MOV   AH, byte [EBX+LEN_]
  XOR   BX,1
  ADD   AH, byte [EBX+BSUITMN_]
  POP   BX
  CMP   AH,7                        { SURE 7-CARD FIT ? }
  JGE   @CHEAP

  MOV   AL,[ML_]
  INC   AL
  CMP   AL,[LLEVEL_]                { ML+1=(LLEVEL,LSUIT) ? }
  JG    @CHEAP
  JL    @I27_2H
  MOV   AL,[TSUIT_]
  CMP   AL,[LSUIT_]
  JG    @CHEAP

@I27_2H:
  MOV   AL,[LSUIT_]                 { PASS IF LSUIT>=TSUIT OR }
  CMP   AL,[TSUIT_]
  JGE   @PASS

  CMP   DL,[LLEVEL_]
  JGE   @I27_2J
  CMP   DL,[ML_]                    { ML OF LSUIT >= ML OF TSUIT IF ML OF LSUIT<LLEVEL }
  JGE   @PASS
  JMP   @CHEAP

@I27_2J:
  CMP   DL,[ML_]                    { ML OF LSUIT > ML OF TSUIT IF ML OF LSUIT>=LLEVEL }
  JG    @PASS
  JMP   @CHEAP

@I27_3:
  PUSH  BX
  SHL   BX,2
  ADD   BL,[PSIDE_]
  CMP   byte [EBX+BSUITMN_],4       { PARTNER'S REAL SUIT ? }
  JL    @I27_5
  POP   BX
  CMP   AL, byte [EBX+TOTLEN_]
  JGE   @I27_2

  CMP   byte [EBX+TOTLEN_],7        { 7+ FIT ? }
  JGE   @I27_4
  CMP   [FITFLAG_],3                { FITFLAG=3 ? }
  JE    @CHEAP
  PUSH  BX
  XOR   BX,BX
  MOV   BL,[TSUIT_]
  SHL   BX,2
  ADD   BL,[NSIDE_]
  MOV   AH, byte [EBX+LEN_]
  XOR   BX,1
  ADD   AH, byte [EBX+BSUITMN_]
  POP   BX
  CMP   AH,7                        { SURE 7-CARD FIT ? }
  JGE   @CHEAP

  MOV   AL,[ML_]
  INC   AL
  CMP   AL,[LLEVEL_]                { ML+1=(LLEVEL,LSUIT) ? }
  JG    @CHEAP
  JL    @I27_4
  MOV   AL,[TSUIT_]
  CMP   AL,[LSUIT_]
  JG    @CHEAP

@I27_4:
  MOV   AL,[LLEVEL_]
  MOV   [LEVEL_],AL
  MOV   [SUIT_],BL                  { BID PARTNER'S SUIT. }
  JMP   @RET

@I27_5:
  POP   BX
  JMP   @I27_2

 {         ****** DOUBLED BY OPPONENT'S ****** }

@J1:
  MOV   AL,[LLEVEL_]
  MOV   AH,[LSUIT_]
  CMP   AH,[TSUIT_]                 { LSUIT=TSUIT ? }
  JNE   @J4

  CMP   [LLEVEL_],5
  JL    @J1_1
  ADD   AL,1
  CMP   [ML_],AL                    { LLEVEL>=5 AND ML >= LLEVEL+1 ? }
  JL    @J2
  XOR   BX,BX
  MOV   BL,[TSUIT_]
  SHL   BX,2
  ADD   BL,[NSIDE_]
  MOV   DL, byte [EBX+LEN_]
  XOR   BX,1
  ADD   DL, byte [EBX+BSUITMN_]
  CMP   DL,9                        { 9+ FIT ? }
  JL    @J2
  JMP   @J1_2

@J1_1:
  ADD   AL,2
  SUB   AL,[MLPLUS_]
  CMP   [ML_],AL                    { ML+MLPLUS >= LLEVEL+2 ? }
  JL    @J2

@J1_2:
  XOR   BX,BX
  MOV   BL,[PSIDE_]
  MOV   DL, byte [EBX+BHCPMN_]
  ADD   DL, byte [EBX+PHCPMN_]
  SHR   DL,1
  MOV   DH, byte [EBX+BTPMN_]
  ADD   DH, byte [EBX+PTPMN_]
  SHR   DH,2
  CMP   DL,DH
  JGE   @J1_4
  MOV   DL,DH

@J1_4:
  MOV   BL,[NSIDE_]
  ADD   DL, byte [EBX+LPT_]
  ADD   DL, byte [EBX+HCP_]         { LPT(NSIDE)+HCP(NSIDE)+ }
  CMP   DL,22                       { max((BHCPMN(PARTNER)+PHCPMN(PARTNER))/2, }
  JL    @J2                         { (BTPMN(PARTNER)+PTPMN(PARTNER))/4)>=22 ? }
  CMP   [DBL_],2
  JE    @PASS
  JMP   @REDBL

@J2:
  JMP   @PASS

@J4:
  CMP   [LLEVEL_],5
  JG    @J4_0_4
  CMP   [ML_],6                     { ML>=6 AND LLEVEL=<5 ? }
  JGE   @I2

  CMP   [LLEVEL_],1
  JNE   @J4_0_4
  CMP   [NOTCHNG_],1
  JNE   @J4_0_4
  JMP   @I2

@J4_0_4:
  CMP   AH,4                        { NOTRUMP ? }
  JE    @J4_0_6
  XOR   BX,BX
  MOV   BL,AH
  CMP   byte [TOTLEN_+EBX],8        { 8-CARD FIT IN LSUIT ? }
  JGE   @J5

@J4_0_6:
  CMP   [TSUIT_],4                  { TSUIT=4 ? }
  JE    @J4_1
  CMP   [LSUIT_],4                  { LSUIT=4 ? }
  JE    @I2
  XOR   BX,BX
  MOV   BL,[TSUIT_]
  MOV   AL, byte [TOTLEN_+EBX]
  MOV   DL, byte [TOTSTRG_+EBX]
  CMP   [TSUIT_],AH
  JG    @J4_0_8
  DEC   AL                          { ALPHA=-1 IF TSUIT<LSUIT }

@J4_0_8:
  MOV   BL,[LSUIT_]
  CMP   DL, byte [TOTSTRG_+EBX]
  JL    @J4_0_9
  INC   AL                          { ALPHA=+1 IF TOTSTRG(TSUIT)>=TOTSTRG(LSUIT) }

@J4_0_9:
  CMP   AL, byte [TOTLEN_+EBX]      { TOTLEN(TSUIT) + ALPHA > TOTLEN(LSUIT) ? }
  JLE   @PASS
  JMP   @I2

@J4_1:
  MOV   AL,[LLEVEL_]
  CMP   [ML_],AL                    { ML>=LLEVEL ? }
  JL    @J4_2
  JMP   @I2

@J4_2:
  CMP   byte [TOTLEN_+EBX],7        { 7-CARD FIT IN LSUIT ? }
  JGE   @J4_3
  JMP   @I2

@J4_3:
  JMP   @PASS

@J5:                                { /** GET ML OF LSUIT **/ }
  MOV   AL,[TSUIT_]
  MOV   [TSUIT2_],AL                { TSUIT2=TSUIT }
  MOV   AL,[RL_]
  MOV   [RL2_],AL                   { RL2=RL }
  MOV   AL,[ML_]
  MOV   [ML2_],AL                   { ML2=ML }
  MOV   AL,[MLPLUS_]
  MOV   [MLPLUS2_],AL               { MLPLUS2=MLPLUS }
  MOV   AL,[RLPOINT_]
  MOV   [RLPOINT2_],AL              { RLPOINT2=RLPOINT }
  MOV   AL,[DIFFTP_]
  MOV   [DIFFTP2_],AL               { DIFFTP2=DIFFTP }

  MOV   AL,[LSUIT_]
  MOV   [TSUIT_],AL
  CALL  asm_BIDLEV
  MOV   AH,[ML_]                    { AH: ML OF LSUIT }

  MOV   AL,[TSUIT2_]                { RECOVER TSUIT }
  MOV   [TSUIT_],AL
  CALL  @SETFITF
  MOV   AL,[RL2_]
  MOV   [RL_],AL                    { RL=RL2 }
  MOV   AL,[ML2_]
  MOV   [ML_],AL                    { ML=ML2 }
  MOV   AL,[MLPLUS2_]
  MOV   [MLPLUS_],AL                { MLPLUS=MLPLUS2 }
  MOV   AL,[RLPOINT2_]
  MOV   [RLPOINT_],AL               { RLPOINT=RLPOINT2 }
  MOV   AL,[DIFFTP2_]
  MOV   [DIFFTP_],AL                { DIFFTP=DIFFTP2 }
                                    { /** END **/ }

  MOV   AL,[LLEVEL_]
  INC   AL
  CMP   AH,AL                    { ML OF LSUIT>= LLEVEL+2 ? }
  JLE   @J6
  XOR   BX,BX
  MOV   BL,[PSIDE_]
  MOV   DL, byte [EBX+BHCPMN_]
  ADD   DL, byte [EBX+PHCPMN_]
  SHR   DL,1
  MOV   BL,[NSIDE_]
  ADD   DL, byte [EBX+HCP_]         { HCP(NSIDE)+ }
  CMP   DL,23                       { (BHCPMN(PARTNER)+PHCPMN(PARTNER))/2>=23 ? }
  JL    @J6
  CMP   [DBL_],2
  JE    @PASS
  JMP   @REDBL

@J6:
  DEC   AL
  CMP   AH,AL                    { ML OF LSUIT>= LLEVEL ? }
  JL    @J7
  JMP   @PASS

@J7:
  XOR   DL,DL
  MOV   AL,[LSUIT_]
  CMP   [TSUIT_],AL              { TSUIT > LSUIT ? }
  JGE   @J7_2
  INC   DL

@J7_2:
  MOV   AL,[ML_]
  SUB   AL,DL
  CMP   AL,AH                    { ML OF TSUIT - ALPHA > ML OF LSUIT ? }
  JG    @I2                      { ALPHA=1 IF LSUIT>TSUIT              }
  JMP   @PASS                    {      =0 OTHERWISE                   }

 {         ****** SET COMPUTER BIDDING ****** }

@PASS:
  MOV   [SUIT_],7
  JMP   @RET

@DOUBLE:
  CMP   [DBL_],2
  JE    @PASS
  CMP   [BID1_],1
  JE    @DOUBLE_3
  XOR   BX,BX
  MOV   BL,[LSUIT_]
  SHL   BX,2
  ADD   BL,[NSIDE_]
  CMP   byte [EBX+BSUITMN_],3       { BSUITMN(NSIDE,LSUIT)<3 ? }
  JGE   @DOUBLE_3
  CMP   [LLEVEL_],3                 { LLEVEL=<3 ? }
  JLE   @PASS

@DOUBLE_3:
  CALL  @CHKTDBL
  CMP   DH,1                        { TAKEOUT DOUBLE POSITION ? }
  JE    @PASS
  MOV   [SUIT_],5                   { PENALTY DOUBLE }
                                    { SET 2ND CHOICE }
  MOV   AL,[TSUIT_]
  MOV   AH,[LLEVEL_]
  CMP   AL,[LSUIT_]
  JG    @DOUBLE_4
  INC   AH

@DOUBLE_4:
  CMP   [ML_],AH
  JGE   @DOUBLE_5
  MOV   [SUIT2_],7
  JMP   @RET

@DOUBLE_5:
  CMP   AH,[RL_]
  JGE   @DOUBLE_6
  CMP   [ST_],2                     { ST=2 (GAME FORCING) ? }
  JNE   @DOUBLE_5_4
  CMP   [FITFLAG_],3                { FITFLAG=3 ? }
  JE    @DOUBLE_5_4
  CMP   AL,4
  JE    @DOUBLE_5_4
  CMP   AL,2
  JL    @DOUBLE_5_2
  CMP   AH,3                        { BIDDABLE AT 3 OR LOWER LEVEL MAJOR ? }
  JLE   @DOUBLE_6

@DOUBLE_5_2:
  CMP   AH,4                        { BIDDABLE AT 4 OR LOWER LEVEL MINOR ? }
  JLE   @DOUBLE_6

@DOUBLE_5_4:
  MOV   AH,[RL_]

@DOUBLE_6:
  MOV   [SUIT2_],AL
  MOV   [LEVEL2_],AH
  JMP   @RET

@REDBL:
  MOV   [SUIT_],6
  JMP   @RET

@RLLEV:
  CMP   [BID0_],1
  JE    @RL0
  CMP   [LLEVEL_],3
  JL    @RL0
  CMP   [NBID_],4
  JL    @RL0
  JMP   @PASS

@RL0:
  CMP   [RL_],5                     { RL=5 (MINOR GAME) ? }
  JE    @RL00
  CMP   [RL_],4                     { RL=4 (MAJOR GAME) ? }
  JE    @RL00
  CMP   [RL_],3                     { RL=3 (3NT) ? }
  JE    @RL00
  JMP   @RL0_0

@RL00:
  CALL  @CHKCUE                     { CUE BID IS BETTER ? (STOPPER ASKING) }
  CMP   DL,0
  JE    @RL0_0
  MOV   [TSUIT_],DH                 { MAKE CUE BID OF OPPONENT'S SUIT. }
  JMP   @CHEAP_9D

@RL0_0:
  CMP   [TSUIT_],4                  { NOTRUMP ? }
  JE    @RL1_2
  XOR   BX,BX
  MOV   BL,[TSUIT_]
  SHL   BX,2
  ADD   BL,[NSIDE_]
  CMP   byte [EBX+LEN_],3           { TRUMP LENGTH OF NSIDE >= 3 ? }
  JL    @RL1
  MOV   BL,[NSIDE_]
  MOV   DL, byte [EBX+TP_]
  MOV   BL,[PSIDE_]
  CMP   byte [EBX+BTPMN_],3
  JGE   @RL0_1

  CMP   [RL_],5                     { RL=<5 AND JUMP BID IS POSSIBLE ? }
  JG    @RL0_0C
  MOV   AH,[LLEVEL_]
  INC   AH
  MOV   AL,[LSUIT_]
  CMP   [TSUIT_],AL
  JGE   @RL0_0B
  INC   AH

@RL0_0B:
  CMP   [RL_],AH
  JG    @RL0_0D

@RL0_0C:
  ADD   DL,3                        { ALPHA=3 IF RL>=6 OR JUMP BID IS NOT POSSIBLE }
  JMP   @RL2_1

@RL0_0D:
  INC   DL                          { ALPHA=1 IF RL=<5 AND JUMP BID IS POSSIBLE }
  JMP   @RL2_1

@RL0_1:
  ADD   DL, byte [EBX+BTPMN_]       { DL: P=TP(NSIDE)+max(BTPMN(PARTNER),ALPHA) }
  JMP   @RL2_1

@RL1:
  MOV   BL,[NSIDE_]
  MOV   DL, byte [EBX+HCP_]
  MOV   BL,[PSIDE_]
  CMP   byte [EBX+BTPMN_],3
  JGE   @RL1_1

  MOV   AH,[LLEVEL_]                { JUMP BID IS POSSIBLE ? }
  INC   AH
  MOV   AL,[LSUIT_]
  CMP   [TSUIT_],AL
  JGE   @RL1_0B
  INC   AH

@RL1_0B:
  CMP   [RL_],AH
  JG    @RL1_0D
  ADD   DL,3                        { ALPHA=3 IF JUMP BID IS NOT POSSIBLE }
  JMP   @RL2_1

@RL1_0D:
  INC   DL                          { ALPHA=1 IF JUMP BID IS POSSIBLE }
  JMP   @RL2_1

@RL1_1:
  ADD   DL, byte [EBX+BTPMN_]       { DL: P=HCP(NSIDE)+max(BTPMN(PARTNER),ALPHA) }
  JMP   @RL2_1

@RL1_2:
  XOR   BX,BX
  MOV   BL,[PSIDE_]
  MOV   DH, byte [EBX+BTPMN_]
  CMP   DH,4
  JGE   @RL1_3
  MOV   DH,4

@RL1_3:
  MOV   DL,DH
  SHL   DL,3
  SUB   DL,DH
  SHR   DL,3
  CMP   DL, byte [EBX+BHCPMN_]
  JGE   @RL2_0
  MOV   DL, byte [EBX+BHCPMN_]

@RL2_0:
  MOV   BL,[NSIDE_]
  ADD   DL, byte [EBX+HCP_]         { DL:P=HCP(NSIDE)+LPT(NSIDE)+ }
  ADD   DL, byte [EBX+LPT_]         {    max(max(BTPMN(PSIDE),4)*7/8,BHCPMN(PSIDE)) }

@RL2_1:
  CMP   [TSUIT_],4
  JE    @RL2_2
  CMP   DL,[RLPOINT_]               { P<RLPOINT ? }
  JGE   @RL2_2
  XOR   BX,BX
  MOV   BL,[NSIDE_]
  MOV   AL, byte [EBX+BTPMN_]
  INC   AL
  MOV   AH, byte [EBX+TP_]
  SUB   AH,[DIFFTP_]
  CMP   AH,AL                       { TP(NSIDE)>BTPMN(NSIDE)+1 ? }
  JLE   @RL2_2

  MOV   AL,[LSIDE_]                 { LSIDE IS OPPONENT ? }
  MOV   AH,[NSIDE_]
  SHR   AL,1
  SHR   AH,1
  CMP   AL,AH
  JE    @RL2_2
  MOV   AL,[LLEVEL_]                { AL: MINIMUM BID LEVEL }
  MOV   AH,[TSUIT_]
  CMP   AH,[LSUIT_]
  JG    @RL2_1_2
  INC   AL

@RL2_1_2:
  MOV   AH,[RL_]
  DEC   AH
  CMP   AH,AL                       { RL-1 IS COMPETITIVE LEVEL ? }
  JLE   @RL2_1_4
  DEC   AH
  CMP   AH,AL                       { RL-2 IS COMPETITIVE LEVEL ? }
  JG    @RL2_2
  MOV   AL,DL
  ADD   AL,2
  CMP   AL,[RLPOINT_]               { P+2<RLPOINT ? }
  JGE   @RL2_2
  CMP   [FITFLAG_],3
  JE    @RL2_1_3
  SUB   [RLPOINT_],1
  JMP   @RL2_2

@RL2_1_3:
  SUB   [RLPOINT_],2
  JMP   @RL2_2

@RL2_1_4:
  CMP   [FITFLAG_],3
  JE    @RL2_1_5
  SUB   [RLPOINT_],2
  JMP   @RL2_2

@RL2_1_5:
  SUB   [RLPOINT_],5

@RL2_2:
  CMP   [FITFLAG_],0                { FITFLAG=0 ? }
  JNE   @RL2_3
  JMP   @RL6

@RL2_3:
  CMP   [RL_],6                     { RL>=6 }
  JL    @RL2_3_2
  CMP   [ST_],2                     { ST=2 ? }
  JNE   @RL2_3_2
  CMP   [TSUIT_],1                  { TSUIT=0 OR 1 (MINOR) }
  JG    @RL2_3_2
  XOR   BX,BX
  MOV   BL,[TSUIT_]
  SHL   BX,2
  ADD   BL,[NSIDE_]
  CMP   byte [EBX+BSUITMN_],3
  JL    @RL2_4_2

@RL2_3_2:
  CMP   [FITFLAG_],3                { FITFLAG=3 ? }
  JE    @RL3

@RL2_4:
  CMP   [ST_],2                     { ST=2 (GAME FORCING) ? }
  JNE   @RL3

@RL2_4_2:
  MOV   AH,[LSUIT_]
  CMP   [TSUIT_],AH
  JG    @RL2_4_4
  MOV   AH,[LLEVEL_]
  INC   AH                          { AH: Minimum BID LEVEL }
  JMP   @RL2_4_5

@RL2_4_4:
  MOV   AH,[LLEVEL_]

@RL2_4_5:
  CMP   [TSUIT_],4                  { NOTRUMP? }
  JE    @RL2_6
  CMP   [TSUIT_],2                  { TRUMP IS MAJOR? }
  JGE   @RL2_5
 {                                 / MINOR / }
  CMP   AH,4                        { Minimum BID LEVEL<=4 ? }
  JG    @RL3
  JMP   @RL2_8
 {                                 / MAJOR / }
@RL2_5:
  CMP   AH,3                        { Minimum BID LEVEL<=3 ? }
  JG    @RL3
  JMP   @RL2_8
 {                                 / MINOR / }
@RL2_6:
  CMP   AH,2                        { Minimum BID LEVEL<=2 ? }
  JG    @RL3

@RL2_8:
  CMP   [FITFLAG_],3                { FITFLAG=3 ? }
  JNE   @CHEAP_9
  CMP   [RL_],7
  JGE   @RL5_5
  JMP   @CHEAP_9

@RL3:
  CMP   [LIMRAISE_],1               { LIMRAISE=1 ? }
  JE    @RL3_2
  MOV   AL,[RLPOINT_]
  CMP   [RL_],7
  JNE   @RL3_0
  SUB   AL,2                        { ALPHA=2 IF RL=7 }

@RL3_0:
  CMP   DL,AL                       { P>=RLPOINT-ALPHA ? }
  JGE   @RL3_2
  CMP   [RL_],6
  JNE   @RL4
  CMP   [TSUIT_],4
  JNE   @RL3_1
  CMP   [LSUIT_],4
  JNE   @RL3_2
  JMP   @RL4

@RL3_1:
  CMP   [TSUIT_],1                  { 5-MINOR IS LOWEST AVAILABLE BID ? }
  JG    @RL4
  CMP   [LLEVEL_],4
  JL    @RL4
  JG    @RL3_2
  MOV   AL,[TSUIT_]
  CMP   AL,[LSUIT_]
  JG    @RL4

@RL3_2:
  CMP   [RL_],6                     { RL>=6 ? }
  JL    @RL3_3
  JMP   @RL5_5

@RL3_3:
  CMP   [FITFLAG_],2                { FITFLAG=0 OR 1 ? }
  JGE   @RL3_4
  XOR   BX,BX
  MOV   BL,[TSUIT_]
  SHL   BX,2
  ADD   BL,[NSIDE_]
  CMP   byte [EBX+LEN_],6           { 7-CARD OR LONGER TRUMP SUIT IN NSIDE? }
  JG    @RL3_4
  JL    @RL3_3_2                    { 5-CARD OR LESS TRUMP SUIT ? }
                                    { / 6-CARD TRUMPS / }
  MOV   AL,[RLPOINT_]
  INC   AL
  CMP   DL,AL                       { P=<RLPOINT+1 ? }
  JG    @RL3_4

  MOV   AL,[RL_]                    { RL-2 LEVEL IS BIDDABLE (RL-1 IS JUMP BID) ? }
  SUB   AL,2
  CMP   AL,[LLEVEL_]
  JG    @RL4_2
  JL    @RL3_4
  MOV   AL,[TSUIT_]
  CMP   AL,[LSUIT_]
  JG    @RL4_2
  JMP   @RL3_4

@RL3_3_2:                           { / 5-CARD OR LESS TRUMPS / }
  MOV   AL, byte [EBX+LEN_]
  XOR   BX,1
  ADD   AL, byte [EBX+BSUITMN_]
  CMP   AL,7                        { 7-CARD SURE FIT ? }
  JL    @RL4_2

@RL3_4:
  MOV   AL,[RL_]                    { /BID RL LEVEL/ }
  MOV   AH,[TSUIT_]
                                    { CHECK 5C AFTER GERBER 4C }
  CMP   [GERBER_],3
  JNE   @RL3_4_3
  CMP   AL,5                        { WANT TO BID 5C ? }
  JNE   @RL3_4_3
  CMP   AH,0
  JNE   @RL3_4_3
  CMP   [LLEVEL_],4
  JNE   @RL3_4_3
  CMP   [LSUIT_],4
  JE    @PASS
  MOV   [LEVEL_],4                  { ESCAPE TO 4NT }
  MOV   [SUIT_],4
  JMP   @RET

@RL3_4_3:
  CMP   [FITFLAG_],3                { FITFLAG=3 ? }
  JNE   @RL3_6
  CMP   AL,4                        { RL=4 ? }
  JNE   @RL3_6
  CMP   [ML_],5
  JNE   @RL3_6
  SUB   DL,5
  XOR   BX,BX
  MOV   BL,[PSIDE_]
  MOV   DH, byte [EBX+BHCPMX_]
  CMP   DH, byte [EBX+BHCPMN_]      { BHCPMX(PARTNER)>BHCPMN(PARTNER) ? }
  JLE   @RL3_6
  INC   DH
  CMP   DH, byte [EBX+BTPMX_]
  JLE   @RL3_4_5
  MOV   DH, byte [EBX+BTPMX_]       { DH: min(BHCPMX(PARTNER)+1,BTPMX(PARTNER)) }

@RL3_4_5:
  SUB   DH, byte [EBX+BTPMN_]
  CMP   DH,0                        { DH<=BTPMN(PARTNER) ? }
  JLE   @RL3_6
  CMP   DH,2                        { BETA=6  IF DH-BTPMN(PARTNER)=<2 }
  JG    @RL3_4_6                    {     =5  OTHERWISE }
  DEC   DL

@RL3_4_6:
  CMP   DL,[RLPOINT_]               { P>=RLPOINT+BETA ? }
  JL    @RL3_6
  CMP   [TOTACE_],3                 { TOTACE>=3 ? }
  JL    @RL3_6
  CMP   [TOTKING_],2                { TOTKING>=2 ? }
  JL    @RL3_6

  MOV   BL,[NSIDE_]
  MOV   DL, byte [EBX+TP_]
  SUB   DL,[DIFFTP_]
  CMP   DL, byte [EBX+BTPMN_]       { TP(NSIDE)-DIFFTP>BTPMN(NSIDE) ? }
  JLE   @RL3_6

  CMP   [TOTHCP_],28                { TOTHCP>=28 ? }
  JGE   @RL3_4_8
  MOV   BL,[TSUIT_]
  CMP   byte [EBX+TOTLEN_],9        { 9+ FIT ? }
  JGE   @RL3_4_8
  JMP   @RL3_6

@RL3_4_8:
  INC   AL                          { BID 5 MAJOR }
  MOV   [LEVEL_],AL
  MOV   [SUIT_],AH
  JMP   @RET
 {                               **** BID RL LEVEL (OR PASS) **** }
@RL3_6:
                                    { EXCEPTION: -----------------}
                                    { BID 4 MINOR IF RL=5 BUT HAVE SLAM VALUE  }
  MOV   AL,[RL_]                    { TOTAL 32 POINTS BUT BSIMULAT RESULT IS 5 }
  CMP   [ST_],2                     { ST=2 (GAME FORCING) ? }
  JNE   @RL3_7
  CMP   AL,5                        { RL LEVEL IS 5 MINOR ? }
  JNE   @RL3_7
  CALL  @SETFITF                    { SURE FIT ? }
  CMP   [FITFLAG_],3
  JNE   @RL3_7
  CMP   [NOTSURE_],1
  JE    @RL3_7

  XOR   BX,BX
  MOV   BL,[TSUIT_]
  SHL   BX,2
  ADD   BL,[NSIDE_]
  CMP   byte [EBX+LEN_],3           { TRUMP LENGTH OF NSIDE >= 3 ? }
  JL    @RL3_6_2
  MOV   BL,[NSIDE_]
  MOV   AH, byte [EBX+TP_]
  JMP   @RL3_6_3

@RL3_6_2:
  MOV   BL,[NSIDE_]
  MOV   AH, byte [EBX+HCP_]

@RL3_6_3:
  MOV   BL,[PSIDE_]
  ADD   AH, byte [EBX+BTPMN_]
  SUB   AH,4
  CMP   AH,[RLPOINT_]               { TP(NSIDE)+BTPMN(PSIDE)>=RLPOINT + 4 ? }
  JL    @RL3_7                      { TSUIT HAS SLAM VALUE }

  CMP   [LLEVEL_],4
  JG    @RL3_7
  JL    @RL3_6_6
  MOV   AH,[TSUIT_]
  CMP   AH,[LSUIT_]
  JLE   @RL3_7

@RL3_6_6:
  DEC   AL                          { BID 4 MINOR }
  MOV   AH,[TSUIT_]
  MOV   [LEVEL_],AL
  MOV   [SUIT_],AH
  JMP   @RET
                                    { END OF EXCEPTION ----------}
@RL3_7:
  MOV   AH,[TSUIT_]
  CMP   [LLEVEL_],AL                { LAST BID IS RL-LEVEL ? }
  JNE   @RL3_8
  CMP   AH,[LSUIT_]
  JNE   @RL3_8
  JMP   @PASS

@RL3_8:
  MOV   [LEVEL_],AL
  MOV   [SUIT_],AH
  JMP   @RET

@RL4:
  ADD   DL,2
  CMP   [RL_],6
  JG    @RL4_0
  JL    @RL4_1
  CMP   [TSUIT_],1
  JG    @RL4_1

@RL4_0:
  ADD   DL,2

@RL4_1:
  CMP   DL,[RLPOINT_]               { P+4>=RLPOINT ?  IF RL=7 OR (RL=6 AND MINOR) }
  JGE   @RL4_1_1                    { P+2>=RLPOINT ?  IF RL=<6 }
  CMP   [RL_],6
  JL    @RL5
  JG    @RL4_1_0
  CMP   [TSUIT_],1
  JG    @RL5

@RL4_1_0:
  SUB   DL,2
  JMP   @RL5

@RL4_1_1:
  CMP   [RL_],7
  JNE   @RL4_1_2
  CMP   [LLEVEL_],6                 { /6 LEVEL BID IS POSSIBLE ?/ }
  JG    @RL4_1_2
  JL    @RL4_1_1B
  MOV   AH,[TSUIT_]
  CMP   AH,[LSUIT_]
  JG    @RL4_1_2
  JE    @PASS

@RL4_1_1B:
  MOV   [RL_],6
  JMP   @RL5_5

@RL4_1_2:
  CMP   [RL_],6
  JNE   @RL4_2
  CMP   [TSUIT_],2
  JL    @RL4_2
  CMP   [TSUIT_],4
  JE    @RL4_2
  XOR   BX,BX
  MOV   BL,[NSIDE_]
  MOV   AL, byte [EBX+BTPMN_]
  INC   AL
  MOV   AH, byte [EBX+TP_]
  ADD   AH, byte [EBX+LPT_]
  MOV   BL,[TSUIT_]
  SHL   BX,2
  ADD   BL,[PSIDE_]
  ADD   AH, byte [EBX+BSUITMN_]
  XOR   BX,1
  ADD   AH, byte [EBX+LEN_]
  SUB   AH,8
  CMP   AH,AL                       { TP(NSIDE)+LPT(NSIDE)+FITPOINT<=BTPMN(NSIDE)+1 ? }
  JG    @RL4_2

  MOV   AH,[TSUIT_]
  CMP   [LLEVEL_],4                 { /4 LEVEL MAJOR BID IS POSSIBLE ?/ }
  JG    @RL4_2
  JE    @RL4_1_3
  JMP   @RL4_1_5

@RL4_1_3:
  CMP   AH,[LSUIT_]
  JL    @RL4_2

@RL4_1_5:
  MOV   [RL_],4                     { RL=4 }
  MOV   [ML_],4                     { ML=4 }
  SUB   [RLPOINT_],7
  SUB   DL,2
  JMP   @RL3_4

@RL4_2:                             { /BID RL-1 LEVEL/ }
  CMP   [TSUIT_],1
  JG    @RL4_2_2
  CMP   [RL_],6                     { RL-1 IS 5-MINOR ? }
  JNE   @RL4_2_2
  CALL  @CHKCUE                     { CUE BID IS BETTER ? (STOPPER ASKING) }
  CMP   DL,0
  JE    @RL4_2_2
  MOV   [TSUIT_],DH                 { MAKE CUE BID OF OPPONENT'S SUIT. }
  JMP   @CHEAP_9D

@RL4_2_2:
  MOV   AL,[RL_]
  DEC   AL
  MOV   AH,[TSUIT_]
  CMP   AL,[LLEVEL_]
  JG    @RL4_4
  JE    @RL4_3
  JMP   @RL4_3D

@RL4_3:
  CMP   AH,[LSUIT_]
  JG    @RL4_4
  JL    @RL4_3D
  CMP   [ST_],1
  JE    @RL4_3D
  CMP   [ST_],2
  JNE   @RL4_3B
  CMP   [RL_],6
  JL    @RL4_3D

@RL4_3B:
  INC   AL
  XOR   BX,BX
  MOV   BL,[PSIDE_]
  CMP   [TSUIT_],4
  JNE   @RL4_3C

  MOV   DH, byte [EBX+BHCPMX_]
  SUB   DH, byte [EBX+BHCPMN_]
  CMP   DH,1                        { IF NOTRUMP CONTRACT }
  JG    @RL4_4                      { BID RL LEVEL IF BHCPMX(PSIDE)-BHCPMN(PSIDE)>1 }
  JMP   @PASS

@RL4_3C:
  MOV   DH, byte [EBX+BTPMX_]
  SUB   DH, byte [EBX+BTPMN_]
  CMP   DH,1                        { IF TRUMP CONTRACT }
  JG    @RL4_4                      { BID RL LEVEL IF BTPMX(PSIDE)-BTPMN(PSIDE)>1 }
  JMP   @PASS

@RL4_3D:
  INC   AL
  CMP   [RL_],6
  JGE   @CHEAP_9
  XOR   BX,BX
  MOV   BL,[PSIDE_]
  MOV   DH, byte [EBX+BHCPMX_]
  SUB   DH, byte [EBX+BHCPMN_]
  CMP   DH,1
  JG    @RL4_4                      { BID RL LEVEL IF BHCPMX(PSIDE)-BHCPMN(PSIDE)>1 }
  JMP   @CHEAP_9                    { AND RL<6                                      }

@RL4_4:
  MOV   [LEVEL_],AL
  MOV   [SUIT_],AH
  JMP   @RET

@RL5:
  CMP   [RL_],6
  JL    @RL5_0_6
  CMP   [TSUIT_],4
  JNE   @RL5_0_6
  CMP   [LSUIT_],4
  JE    @RL5_0_2
  JMP   @RL3_2

@RL5_0_2:
  CMP   [RL_],6
  JE    @RL4_2
  JMP   @RL5_2

@RL5_0_6:
  ADD   DL,3
  CMP   [RL_],6
  JL    @RL5_1
  ADD   DL,3

@RL5_1:
  CMP   DL,[RLPOINT_]               { P+8>=RLPOINT ?  IF RL>=6 }
  JGE   @RL5_2                      { P+5>=RLPOINT ?  IF RL< 6 }
  JMP   @RL5_4_2

@RL5_2:
  MOV   AL,[RL_]                    { /BID RL-2 LEVEL/ }
  DEC   AL
  DEC   AL
  MOV   AH,[TSUIT_]
  CMP   AL,[LLEVEL_]
  JG    @RL5_4
  JE    @RL5_3
  JMP   @CHEAP_9

@RL5_3:
  CMP   AH,[LSUIT_]
  JG    @RL5_4
  JE    @PASS   
  JMP   @CHEAP_9

@RL5_4:
  MOV   [LEVEL_],AL
  MOV   [SUIT_],AH
  JMP   @RET

@RL5_4_2:
  ADD   DL,2
  CMP   DL,[RLPOINT_]               { P+10>=RLPOINT ? }
  JGE   @RL5_4_4
  JMP   @CHEAP_9

@RL5_4_4:
  MOV   AL,[RL_]                    { /BID RL-3 LEVEL/ }
  DEC   AL
  DEC   AL
  DEC   AL
  MOV   AH,[TSUIT_]
  CMP   AL,[LLEVEL_]
  JG    @RL5_4_8
  JE    @RL5_4_6
  JMP   @CHEAP_9

@RL5_4_6:
  CMP   AH,[LSUIT_]
  JG    @RL5_4_8
  JE    @PASS
  JMP   @CHEAP_9

@RL5_4_8:
  MOV   [LEVEL_],AL
  MOV   [SUIT_],AH
  JMP   @RET

@RL5_5:
  CMP   [GERBER_],0
  JE    @RL5_5_2
  JMP   @RL5_14

@RL5_5_2:
  CMP   [RL_],7                     { RL=7 ? }
  JE    @RL5_8

  XOR   BX,BX
  MOV   BL,[NSIDE_]
  CMP   [TSUIT_],4
  JE    @RL5_5_2A
  MOV   AL, byte [EBX+TP_]
  ADD   AL, byte [EBX+LPT_]
  MOV   BL,[PSIDE_]
  ADD   AL, byte [EBX+BTPMX_]
  CMP   AL,36                       { TP(NSIDE)+LPT(NSIDE)+BTPMX(PSIDE)>=36 ? }
  JGE   @RL5_5_4
  JMP   @RL5_5_2B

@RL5_5_2A:
  MOV   AL, byte [EBX+HCP_]
  ADD   AL, byte [EBX+LPT_]
  MOV   BL,[PSIDE_]
  ADD   AL, byte [EBX+BHCPMX_]
  CMP   AL,36                       { HCP(NSIDE)+LPT(NSIDE)+BHCPMX(PSIDE)>=36 ? }
  JGE   @RL5_5_4

@RL5_5_2B:
  CMP   [NACE_],3                   { NACE=<3 ? }
  JG    @RL5_7
  CMP   [BWTYPE_],0                 { SIMPLE BLACKWOOD ? }
  JE    @RL5_5_2D
  CMP   [BWTYPE_],2                 { RKC BLACKWOOD ? }
  JE    @RL5_5_3
  CMP   [TSUIT_],4
  JE    @RL5_5_2D
  XOR   BX,BX
  MOV   BL,[TSUIT_]
  SHL   BX,2
  ADD   BL,[NSIDE_]
  MOV   AL, byte [EBX+BSUITMN_]
  XOR   BX,1
  ADD   AL, byte [EBX+BSUITMN_]
  CMP   AL,8                        { TRUMP FIT ? }
  JGE   @RL5_5_3

@RL5_5_2D:
  CMP   [NACE_],2                   { NACE=<2 ? }
  JG    @RL5_7
  JMP   @RL5_5_4

@RL5_5_3:
  MOV   AH,[NACE_]
  XOR   BX,BX
  MOV   BL,[TSUIT_]
  SHL   BX,2
  ADD   BL,[NSIDE_]
  SHL   BX,1
  TEST  word [EBX+HAND_],2
  JZ    @RL5_5_3B
  INC   AH                          { ADD TRUMP KING TO NUMBER OF CONTROL }

@RL5_5_3B:
  CMP   AH,4                        { KEY CARDS >=4 ? }
  JGE   @RL5_7

@RL5_5_4:
  CMP   [LLEVEL_],4
  JG    @RL5_7
  JL    @RL5_6
  CMP   [LSUIT_],4
  JE    @RL5_7

@RL5_6:
  XOR   BX,BX
  ADD   BL,[NSIDE_]
  MOV   AH, byte [EBX+HCP_]
  XOR   BX,1
  ADD   AH, byte [EBX+BHCPMN_]
  CMP   AH,29                       { HCP(NSIDE)+BHCPMN(PSIDE)>=29 ? (ESCAPABLE TO 5NT ?)}
  JGE   @RL5_6_8
  XOR   AH,AH                       { AH: NUMBER OF 1ST ROUND CONTROL }
  XOR   BX,BX
  MOV   CL,3

@RL5_6_1:                           { SUIT LOOP CL=3,2,1,0 }
  MOV   BL,CL
  SHL   BX,2
  ADD   BL,[NSIDE_]
  CMP   byte [EBX+CTRLT_],3         { 1ST ROUND CONTROL ? (ACE,VOID=3, AK=4) }
  JL    @RL5_6_2
  INC   AH

@RL5_6_2:
  DEC   CL
  JNS   @RL5_6_1

  CMP   [BWTYPE_],0                 { SIMPLE BLACKWOOD ? }
  JE    @RL5_6_2B
  CMP   [BWTYPE_],2                 { RKC BLACKWOOD ? }
  JE    @RL5_6_4
  CMP   [TSUIT_],4
  JE    @RL5_6_2B
  XOR   BX,BX
  MOV   BL,[TSUIT_]
  SHL   BX,2
  ADD   BL,[NSIDE_]
  MOV   AL, byte [EBX+BSUITMN_]
  XOR   BX,1
  ADD   AL, byte [EBX+BSUITMN_]
  CMP   AL,8                        { TRUMP FIT ? }
  JGE   @RL5_6_4

@RL5_6_2B:                          { / SIMPLE BLACKWOOD / }
  CMP   [TSUIT_],0                  { CLUB ? }
  JNE   @RL5_6_3
  CMP   AH,2                        { 2+ CONTROL ? }
  JGE   @RL5_6_8
  JMP   @RL5_7

@RL5_6_3:
  CMP   [TSUIT_],1                  { DIAMOND ? }
  JNE   @RL5_6_8
  CMP   AH,1                        { 1+ CONTROL ? }
  JGE   @RL5_6_8
  JMP   @RL5_7

@RL5_6_4:                           { / ROMAN KEY CARD BLACKWOOD / }
  CMP   [TSUIT_],4
  JNE   @RL5_6_4B
  INC   AH
  JMP   @RL5_6_5

@RL5_6_4B:
  XOR   BX,BX
  MOV   BL,[TSUIT_]
  SHL   BX,2
  ADD   BL,[NSIDE_]
  SHL   BX,1
  TEST  word [EBX+HAND_],2
  JZ    @RL5_6_5
  INC   AH                          { ADD TRUMP KING TO NUMBER OF CONTROL }

@RL5_6_5:
  CMP   [TSUIT_],0                  { CLUB ? }
  JNE   @RL5_6_6
  CMP   [RKCBTYPE_],1               { 1430 TYPE ? }
  JNE   @RL5_6_5B
  CMP   AH,2                        { 2+ CONTROL (1430 TYPE) ? }
  JGE   @RL5_6_8
  JMP   @RL5_7

@RL5_6_5B:
  CMP   AH,3                        { 3+ CONTROL (0314 TYPE) ? }
  JGE   @RL5_6_8
  JMP   @RL5_7

@RL5_6_6:
  CMP   [TSUIT_],1                  { DIAMOND ? }
  JNE   @RL5_6_7
  CMP   AH,2                        { 2+ CONTROL ? }
  JGE   @RL5_6_8
  JMP   @RL5_7

@RL5_6_7:
  CMP   [TSUIT_],2                  { HEART ? }
  JNE   @RL5_6_8
  CMP   AH,1                        { 1+ CONTROL ? }
  JGE   @RL5_6_8
  XOR   BX,BX
  MOV   BL,[TSUIT_]
  SHL   BX,2
  ADD   BL,[NSIDE_]
  SHL   BX,1
  TEST  word [EBX+HAND_],4          { OR TRUMP Q }
  JNZ   @RL5_6_8
  JMP   @RL5_7

@RL5_6_8:
  MOV   [LEVEL_],4                  { 4NT }
  MOV   [SUIT_],4
  JMP   @RET

@RL5_7:                             {***** TRY Q ASKING BEFORE BID 6 *****}
  CMP   [TSUIT_],4                  { NOTRUMP ? }
  JE    @RL5_7_10
  CMP   [FQASK_],1                  { 4NT(RKCB)-5C ? }
  JE    @RL5_7_1
  CMP   [FQASK_],2                  { 4NT(RKCB)-5D ? }
  JNE   @RL5_7_10

@RL5_7_1:
  MOV   AL,[AGSUIT_]
  CMP   AL,[TSUIT_]                 { AGREED SUIT IS TRUMP ? }
  JNE   @RL5_7_10

  CMP   [TOTACE_],4                 { 5 KEY CARD ? }
  JNE   @RL5_7_10
  XOR   BX,BX
  MOV   BL,[TSUIT_]
  SHL   BX,2
  ADD   BL,[NSIDE_]
  SHL   BX,1
  TEST  word [EBX+HAND_],2          { KING OF THE TRUMP ? }
  JNZ   @RL5_7_2
  XOR   BX,2
  TEST  word [EBX+HAND_],2
  JZ    @RL5_7_10

@RL5_7_2:
  MOV   BL,[TSUIT_]
  SHL   BX,2
  ADD   BL,[NSIDE_]
  SHL   BX,1
  TEST  word [EBX+HAND_],4          { QUEEN OF THE TRUMP ? }
  JNZ   @RL5_7_10
  SHR   BX,1
  MOV   AL, byte [EBX+LEN_]
  CMP   AL,9                        { 9+ TRUMP IN MY HAND ? }
  JGE   @RL5_7_10
  XOR   BX,1
  ADD   AL, byte [EBX+BSUITMN_]
  CMP   AL,10                       { 10+ TRUMP ? }
  JGE   @RL5_7_10

  MOV   AL,[TSUIT_]
  MOV   BL,[LSUIT_]
  INC   BL
  CMP   BL,AL                       { NEXT RANK BID IS AGREED SUIT ? }
  JE    @RL5_7_10
  CMP   [LLEVEL_],5                 { QUEEN ASKING POSSIBLE ? }
  JNE   @RL5_7_10
  CMP   [FQASK_],1
  JE    @RL5_7_4
  CMP   BL,2                        { 4NT(RKCB)-5D-5H POSSIBLE ? }
  JNE   @RL5_7_10
  JMP   @RL5_7_6

@RL5_7_4:
  CMP   BL,1                        { 4NT(RKCB)-5C-5D POSSIBLE ? }
  JNE   @RL5_7_10

@RL5_7_6:                           {*** QUEEN ASKING BID (5D, 5H) BEFORE BID 6 }
  MOV   [LEVEL_],5
  MOV   [SUIT_],BL
  JMP   @RET

@RL5_7_10:                          {*** BID RL(6) LEVEL. }
  MOV   AL,[RL_]
  MOV   AH,[TSUIT_]
  MOV   [LEVEL_],AL
  MOV   [SUIT_],AH
  JMP   @RET
                                    { / RL=7 / }
@RL5_8:
  CMP   [TSUIT_],4                  { NOTRUMP ? }
  JE    @RL5_8_10

  MOV   AL,[AGSUIT_]
  CMP   AL,[TSUIT_]                 { AGREED SUIT IS TRUMP ? }
  JNE   @RL5_8_1
  XOR   BX,BX
  MOV   BL,[NSIDE_]
  XOR   BX,1
  CMP   byte [EBX+QUEENFLG_],1      { PARTNER HAS TRUMP QUEEN ? }
  JE    @RL5_8_10

@RL5_8_1:
  XOR   BX,BX
  MOV   BL,[TSUIT_]
  SHL   BX,2
  ADD   BL,[NSIDE_]
  SHL   BX,1
  TEST  word [EBX+HAND_],4          { QUEEN OF THE TRUMP ? }
  JNZ   @RL5_8_10
  SHR   BX,1
  MOV   AL, byte [EBX+LEN_]
  CMP   AL,9                        { 9+ TRUMP IN MY HAND ? }
  JGE   @RL5_8_10
  XOR   BX,1
  ADD   AL, byte [EBX+BSUITMN_]
  CMP   AL,10                       { 10+ TRUMP ? }
  JGE   @RL5_8_10

  CMP   [FQASK_],1                  { 4NT(RKCB)-5C ? }
  JE    @RL5_8_2
  CMP   [FQASK_],2                  { 4NT(RKCB)-5D ? }
  JE    @RL5_8_2
  JMP   @RL5_8_7

@RL5_8_2:
  MOV   AL,[AGSUIT_]
  CMP   AL,[TSUIT_]                 { AGREED SUIT IS TRUMP ? }
  JNE   @RL5_8_7
  MOV   BL,[LSUIT_]
  INC   BL
  CMP   BL,AL                       { NEXT RANK BID IS AGREED SUIT ? }
  JE    @RL5_8_7
  CMP   [LLEVEL_],5                 { QUEEN ASKING POSSIBLE ? }
  JNE   @RL5_8_7
  CMP   [FQASK_],1
  JE    @RL5_8_4
  CMP   BL,2                        { 4NT(RKCB)-5D-5H POSSIBLE ? }
  JNE   @RL5_8_7
  JMP   @RL5_8_6

@RL5_8_4:
  CMP   BL,1                        { 4NT(RKCB)-5C-5D POSSIBLE ? }
  JNE   @RL5_8_7

@RL5_8_6:
  MOV   [LEVEL_],5                  { QUEEN ASKING BID (5D, 5H) }
  MOV   [SUIT_],BL
  JMP   @RET

@RL5_8_7:
  CMP   [FQASK_],5
  JE    @RL5_8_8
  CMP   [FQASK_],6
  JNE   @RL5_8_14
  CMP   [LSUIT_],3                  { FQASK=6 AND LAST BID IS 5S(NO QUEEN)? }
  JE    @RL5_8_9
  JMP   @RL5_8_14

@RL5_8_8:
  CMP   [LSUIT_],2                  { FQASK=5 AND LAST BID IS 5H(NO QUEEN)? }
  JE    @RL5_8_9
  JMP   @RL5_8_14

@RL5_8_9:
  MOV   AL,[RL_]                    { BID RL-1(6) LEVEL. }
  DEC   AL
  CMP   AL,[LLEVEL_]
  JLE   @RL5_8_14
  MOV   AH,[TSUIT_]
  MOV   [LEVEL_],AL
  MOV   [SUIT_],AH
  JMP   @RET

@RL5_8_10:
  CMP   [NACE_],4                   { NACE=4 ? }
  JNE   @RL5_8_12
  CMP   [NKING_],3                  { NKING>=3 ? }
  JL    @RL5_8_12
  JMP   @RL5_12

@RL5_8_12:
  CMP   [TOTHCP_],37
  JGE   @RL5_12

@RL5_8_14:
  CMP   [LLEVEL_],4                 { 4NT BID IS POSSIBLE ? }
  JG    @RL5_10
  JL    @RL5_9
  CMP   [LSUIT_],4
  JE    @RL5_10

@RL5_9:
  MOV   [LEVEL_],4                  { 4NT }
  MOV   [SUIT_],4
  JMP   @RET

@RL5_10:
  CMP   [NKING_],4                  { NKING>=4 ? }
  JGE   @RL5_12
  CMP   [NKING_],3                  { NKING=3 ? }
  JL    @RL5_10_1
  CMP   [AGSUIT_],4                 { RKCB ? }
  JGE   @RL5_10_1
  CMP   [AGSUIT_],0
  JL    @RL5_10_1
  XOR   BX,BX
  MOV   BL,[AGSUIT_]
  SHL   BX,2
  ADD   BL,[NSIDE_]
  SHL   BX,1
  TEST  byte [EBX+HAND_],2          { AGREED SUIT KING IN NSIDE? }
  JZ    @RL5_12

@RL5_10_1:
  CMP   [F4NT_],2                   { F4NT=2 ? }
  JE    @RL5_10_2
  CMP   [FQASK_],5                  { FQASK=5 OR 6 ? }
  JE    @RL5_10_2
  CMP   [FQASK_],6
  JE    @RL5_10_2
  JMP   @RL5_12


@RL5_10_2:
  CMP   [LLEVEL_],5
  JG    @RL5_12
  JL    @RL5_11
  CMP   [LSUIT_],4
  JE    @RL5_12

@RL5_11:
  MOV   [LEVEL_],5                  { 5NT }
  MOV   [SUIT_],4
  JMP   @RET

@RL5_12:
  MOV   AL,[RL_]                    { BID RL LEVEL. }
  MOV   AH,[TSUIT_]
  MOV   [LEVEL_],AL
  MOV   [SUIT_],AH
  JMP   @RET

@RL5_14:
  CMP   [RL_],7                     { RL=7 ? }
  JNE   @RL5_12
  CMP   [LLEVEL_],4
  JG    @RL5_12
  MOV   [LEVEL_],5                  { 5C }
  MOV   [SUIT_],0
  JMP   @RET

@RL6:
  XOR   BX,BX
  MOV   BL,[TSUIT_]
  SHL   BX,2
  ADD   BL,[NSIDE_]
  CMP   byte [EBX+LEN_],4           { 4-CARD OR LONGER TRUMP SUIT IN NSIDE? }
  JL    @RL6_2
  CMP   byte [EBX+STRG_],4          { GOOD SUIT ? }
  JL    @RL6_0
  CMP   byte [EBX+LEN_],6           { 6-CARD OR LONGER TRUMP SUIT IN NSIDE? }
  JL    @RL6_0
  JMP   @RL2_3

@RL6_0:
  CMP   byte [EBX+LEN_],5           { 5-CARD OR LONGER TRUMP SUIT IN NSIDE? }
  JL    @RL6_1
  XOR   BX,1
  CMP   byte [EBX+BSUITMN_],2       { TRUMP LENGTH OF PSIDE >= 2 ? }
  JL    @RL6_1
  XOR   BX,1
  CMP   byte [EBX+STRG_],3          { STRG>3 ? }
  JG    @RL2_3
  JL    @RL6_1
  CMP   [RL_],4                     { RL=4 (MAJOR GAME) ? }
  JE    @RL2_3

@RL6_1:
  JMP   @CHEAP_9

@RL6_2:
  CMP   [LNGSUIT_],4                { NO 5-CARD SUIT ? }
  JE    @RL8
  MOV   AL,[LNGSUIT_]
  CMP   AL,[LSUIT_]                 { LSUIT=LNGSUIT ? }
  JNE   @RL6_3
  CMP   [DBL_],0                    { DBL=0 ? }
  JE    @RL6_3
  JMP   @PASS

@RL6_3:
  MOV   [TSUIT_],AL                 { TSUIT=LNGSUIT }
  JMP   @CHEAP_9

@RL8:
  MOV   AL,[LSIDE_]
  MOV   AH,[NSIDE_]
  SHR   AL,1
  SHR   AH,1
  CMP   AL,AH                       { LSIDE=OPPONENTS ? }
  JE    @RL8_1
  CMP   [DBL_],0                    { DBL=0 ? }
  JNE   @RL8_1
  MOV   AL,[ML_]
  CMP   AL,[LLEVEL_]
  JG    @RL8_4
  JL    @RL8_1
  MOV   AL,[TSUIT_]
  CMP   AL,[LSUIT_]
  JG    @RL8_4

@RL8_1:
  CMP   [MAJOR1_],4                 { MAJOR1=4 ? }
  JNE   @RL8_2
  JMP   @CHEAP_9

@RL8_2:
  XOR   BX,BX
  MOV   BL,[MAJOR1_]
  SHL   BX,2
  ADD   BL,[NSIDE_]
  CMP   byte [LEN_+EBX],2           { 2 OR 3 CARDS IN NSIDE ? }
  JE    @RL8_3
  CMP   byte [LEN_+EBX],3
  JE    @RL8_3
  JMP   @CHEAP_9

@RL8_3:
  MOV   AL,[MAJOR1_]
  MOV   [TSUIT_],AL                 { TSUIT=MAJOR1 }
  JMP   @CHEAP_9

@RL8_4:
  CMP   [BID1_],0
  JNE   @RL8_1
  CMP   [LLEVEL_],3                 { LEVEL=<3 }
  JG    @RL8_1
  CALL  @CHKTDBL
  CMP   DL,0
  JE    @PASS
  MOV   [SUIT_],5                   { TAKEOUT DOUBLE }
  MOV   [TKDOUBLE_],1               { TKDOUBLE=1 }
  JMP   @RET


@CHEAP:
  CMP   [BID0_],1                   { BID0=1 ? }
  JNE   @CHEAP_0B

@CHEAP_0:
  JMP   @CHEAP_7

@CHEAP_0B:
  XOR   BX,BX
  MOV   BL,[NSIDE_]
  MOV   AL, byte [PLYTRK_+EBX]
  SUB   AL,10
  JS    @CHEAP_0D
  SHR   AL,1
  CMP   AL,[LLEVEL_]                { (PLYTRK(NSIDE)-10)/2 > OPPONENT'S BID LEVEL ? }
  JG    @CHEAP_0
  JE    @CHEAP_0C
  JMP   @CHEAP_0D

@CHEAP_0C:
  MOV   AL,[TSUIT_]
  CMP   AL,[LSUIT_]
  JG    @CHEAP_0

@CHEAP_0D:
  CMP   [LLEVEL_],3
  JL    @CHEAP_1
  CMP   [NBID_],4
  JL    @CHEAP_1
  JMP   @PASS

@CHEAP_1:
  MOV   CH,[VUL_]
  CMP   [NSIDE_],2
  JL    @CHEAP_12
  SHR   CH,1
  JMP   @CHEAP_14

@CHEAP_12:
  AND   CH,1

@CHEAP_14:
  SHL   CH,1                        { CH: ALPHA  =0 IF NON-VUL   =2 IF VUL. }
  XOR   BX,BX
  MOV   BL,[TSUIT_]
  CMP   BL,4                        { NOTRUMP ? }
  JE    @CHEAP_3

  SHL   BX,2
  ADD   BL,[NSIDE_]
  CMP   byte [EBX+LEN_],5           { TRUMP SUIT LENGTH >= 5 ? }
  JL    @CHEAP_4
 {                                 /5-CARD OR LONGER TRUMP SUIT/ }
  MOV   AL,[LLEVEL_]
  MOV   AH,[TSUIT_]
  CMP   AH,[LSUIT_]                 { AH: CHLEVEL }
  JG    @CHEAP_21
  INC   AL

@CHEAP_21:
  MOV   AH,AL
  SHL   AL,1
  ADD   AL,AH
  ADD   AL,CH
  MOV   BL,[NSIDE_]
  CMP   byte [EBX+HCP_],AL          { HCP(NSIDE) >= CHLEVEL*3 + ALPHA  ? }
  JL    @CHEAP_22
  ADD   AL,2
  CMP   byte [EBX+TP_],AL           { TP(NSIDE) >= CHLEVEL*3 + 2 + ALPHA ? }
  JL    @CHEAP_22
  JMP   @CHEAP_9

@CHEAP_22:
  JMP   @PASS
 {                                 /4-CARD OR SHORTER TRUMP SUIT/ }
@CHEAP_3:
  MOV   BL,[NSIDE_]
  CMP   byte [EBX+HCP_],15          { HCP(NSIDE) >= 15  ? }
  JL    @CHEAP_22

@CHEAP_4:
  MOV   AL,[LLEVEL_]
  SHL   AL,1
  ADD   AL,[LLEVEL_]
  ADD   AL,[LSUIT_]
  ADD   AL,CH
  MOV   BL,[NSIDE_]
  CMP   byte [EBX+HCP_],AL          { HCP(NSIDE) >= LLEVEL*3 + LSUIT + ALPHA ? }
  JL    @CHEAP_6
  ADD   AL,2
  CMP   byte [EBX+TP_],AL           { TP(NSIDE) >= LLEVEL*3 + LSUIT + 2 + ALPHA ? }
  JL    @CHEAP_6
  CMP   [LSUIT_],4                  { OPPONENT'S BID IS NOTRUMP ? }
  JE    @CHEAP_6

  MOV   BL,[TSUIT_]
  CMP   BL,4                        { NOTRUMP ? }
  JE    @CHEAP_5
  SHL   BX,2
  ADD   BL,[NSIDE_]
  CMP   byte [EBX+LEN_],3           { TRUMP SUIT LENGTH>=3 ? }
  JGE   @CHEAP_5
  JMP   @CHEAP_6

@CHEAP_5:
  CALL  @CHKTDBL
  CMP   DL,0
  JE    @PASS
  MOV   [SUIT_],5                   { TAKEOUT DOUBLE }
  MOV   [TKDOUBLE_],1               { TKDOUBLE=1 }
  JMP   @RET

@CHEAP_6:
  JMP   @PASS

@CHEAP_7:
  XOR   BX,BX
  MOV   BL,[TSUIT_]
  CMP   [FITFLAG_],0
  JNE   @CHEAP_9
  SHL   BX,2
  ADD   BL,[NSIDE_]
  CMP   byte [EBX+LEN_],4           { 4-CARD OR LONGER TRUMP SUIT IN NSIDE? }
  JGE   @CHEAP_9
  CMP   [LNGSUIT_],4                { LNGSUIT=4 ? }
  JE    @CHEAP_71
  MOV   AL,[LNGSUIT_]
  CMP   AL,[LSUIT_]                 { LSUIT=LNGSUIT ? }
  JNE   @CHEAP_70
  CMP   [DBL_],0                    { DBL=0 ? }
  JE    @CHEAP_70
  JMP   @PASS

@CHEAP_70:
  MOV   [TSUIT_],AL                 { TSUIT=LNGSUIT }
  JMP   @CHEAP_9

@CHEAP_71:
  JMP   @RL8

 {                                 /***** BID CHEAPEST LEVEL *****/ }
@CHEAP_9:
  CALL  @CHKTDBL
  CMP   DL,0
  JE    @CHEAP_9A
  MOV   [SUIT_],5                   { TAKEOUT DOUBLE }
  MOV   [TKDOUBLE_],1               { TKDOUBLE=1 }
  JMP   @RET

@CHEAP_9A:
  CALL  @CHKCUE
  CMP   DL,0
  JE    @CHEAP_9B
  MOV   [TSUIT_],DH                 { MAKE CUE BID OF OPPONENT'S SUIT. }
  JMP   @CHEAP_9D

@CHEAP_9B:                          { JUMP BID POSSIBLE ? }
  MOV   AL,[LLEVEL_]
  MOV   AH,[TSUIT_]
  CMP   AH,[LSUIT_]
  JE    @CHEAP_9D
  JG    @CHEAP_9B_2
  INC   AL                          { AL: CHEAPEST BID LEVEL }

@CHEAP_9B_2:
  CMP   AL,3                        { CHEAPEST BID IS TWO OR LOWER / THREE MINOR ? }
  JG    @CHEAP_9C
  JL    @CHEAP_9B_5
  CMP   [TSUIT_],1
  JG    @CHEAP_9C
  CMP   [RL_],5
  JL    @CHEAP_9C

@CHEAP_9B_5:
  CMP   [ML_],AL                    { ML>CHEAPEST LEVEL ? }
  JLE   @CHEAP_9D
  MOV   AH,25
  CMP   AL,2                        { ALPHA=0 IF CHEAPEST BID IS TWO OR THREE }
  JGE   @CHEAP_9B_7
  SUB   AH,2                        { ALPHA=2 IF CHEAPEST BID IS ONE }

@CHEAP_9B_7:
  CMP   [TOTHCP_],AH                { TOTHCP>=25-ALPHA ? }
  JL    @CHEAP_9D
  XOR   BX,BX
  MOV   BL,[NSIDE_]
  MOV   AH, byte [EBX+BHCPMN_]
  ADD   AH,3
  CMP   byte [EBX+HCP_],AH          { HCP(NSIDE)>=BHCPMN(NSIDE)+3 ? }
  JL    @CHEAP_9D
  CMP   [TSUIT_],4
  JE    @CHEAP_9D
  MOV   BL,[TSUIT_]
  SHL   BX,2
  ADD   BL,[NSIDE_]
  MOV   AH, byte [EBX+LEN_]         { AT LEAST 5-CARD ? }
  CMP   AH,5
  JL    @CHEAP_9D
  CMP   AH, byte [EBX+BSUITMN_]     { ONE MORE EXTRA CARD ? }
  JL    @CHEAP_9D
  INC   AL                          { JUMP BID }
  CMP   AL,2
  JG    @CHEAP_9B_9
  CMP   [TOTHCP_],25                { TOTHCP>=25 ? }
  JL    @CHEAP_9B_9
  XOR   BX,BX
  MOV   BL,[NSIDE_]
  MOV   AH, byte [EBX+BHCPMN_]
  ADD   AH,7
  CMP   byte [EBX+HCP_],AH          { HCP(NSIDE)>=BHCPMN(NSIDE)+7 ? }
  JL    @CHEAP_9B_9
  INC   AL                          { JUMP TO 3-LEVEL }

@CHEAP_9B_9:
  MOV   [LEVEL_],AL
  MOV   AH,[TSUIT_]
  MOV   [SUIT_],AH
  JMP   @RET
                                    { / AL: CHEAPEST LEVEL >=3 / }
@CHEAP_9C:                          { / PREFER JUMP BID IF COMPETITVE AND ML+MLPLUS>CHEAPEST LEVEL / }
  CMP   [ST_],2                     { ST=2 (GAME FORCING) ? }
  JE    @CHEAP_9D
  CMP   AL,4                        { CHEAPEST LEVEL=PART SCORE ? }
  JG    @CHEAP_9D
  JL    @CHEAP_9C_3
  CMP   [TSUIT_],1
  JG    @CHEAP_9D

@CHEAP_9C_3:
  MOV   CL,[LSIDE_]
  MOV   CH,[NSIDE_]
  SHR   CL,1
  SHR   CH,1
  CMP   CL,CH                       { LSIDE=OPPONENTS(COMPETITIVE)? }
  JE    @CHEAP_9D
  MOV   CL,[ML_]                    { ML+MLPLUS=GAME BID ? }
  ADD   CL,[MLPLUS_]
  CMP   [TSUIT_],4
  JE    @CHEAP_9D
  CMP   [TSUIT_],2
  JGE   @CHEAP_9C_4
  CMP   CL,5
  JL    @CHEAP_9D
  JMP   @CHEAP_9C_5

@CHEAP_9C_4:
  CMP   CL,4
  JL    @CHEAP_9D

@CHEAP_9C_5:
  XOR   BX,BX
  MOV   BL,[NSIDE_]
  MOV   CL, byte [EBX+TP_]
  SUB   CL,[DIFFTP_]
  XOR   BX,1
  ADD   CL, byte [EBX+BTPMN_]       { CL=TP(NSIDE)-DIFFTP+BTPMN(PSIDE)}
  CMP   AL,3
  JG    @CHEAP_9C_6
  CMP   CL,23                       { CL>=23 ? IF JUMP LEVEL IS 4 }
  JL    @CHEAP_9D
  JMP   @CHEAP_9C_7

@CHEAP_9C_6:
  CMP   CL,26                       { CL>=26 ? IF JUMP LEVEL IS 5 }
  JL    @CHEAP_9D
  JMP   @CHEAP_9C_7

@CHEAP_9C_7:
  INC   AL                          { JUMP BID (USUALLY TO GAME) }
  MOV   [LEVEL_],AL
  MOV   AH,[TSUIT_]
  MOV   [SUIT_],AH
  JMP   @RET

 {                                 /*MAKE CHEAPEST BID*/ }
@CHEAP_9D:
  MOV   AL,[LLEVEL_]
  MOV   AH,[TSUIT_]
  CMP   AH,[LSUIT_]
  JG    @CHEAP_9Y
  JL    @CHEAP_9X

  MOV   CL,[LSIDE_]                 { /REBID OR RAISE. }
  MOV   CH,[NSIDE_]
  SHR   CL,1
  SHR   CH,1
  CMP   CL,CH                       { LSIDE=OPPONENTS ? }
  JNE   @CHEAP_9X
  CMP   [PENDBL_],1                 { PENALTY DOUBLE BY OPPONENTS ? }
  JNE   @CHEAP_9X
  JMP   @PASS

@CHEAP_9X:
  INC   AL
  CMP   AL,7                        { 8 LEVEL ? }
  JLE   @CHEAP_9Y
  JMP   @PASS

@CHEAP_9Y:                          { CHECK IF BID IS OPPONENT'S SUIT }
  CMP   [RL_],0                     { RL=0 ? }
  JNE   @CHEAP_9Z
  CMP   [ST_],0                     { ST=0 ? }
  JNE   @CHEAP_9Z
  CMP   AH,4                        { NOTRUMP BID ? }
  JE    @CHEAP_9Z
  CMP   AL,4                        { BID LEVEL IS 4 OR HIGHER ? }
  JGE   @CHEAP_9Z
  XOR   BX,BX
  MOV   BL,[NSIDE_]
  MOV   DL, byte [EBX+HCP_]
  XOR   BX,1
  ADD   DL, byte [EBX+BHCPMN_]
  CMP   AL,3
  JL    @CHEAP_9Y2
  CMP   DL,24                       { TOTAL 24HCP OR MORE IF LEVEL=3 }
  JGE   @CHEAP_9Z
  JMP   @CHEAP_9Y4

@CHEAP_9Y2:
  CMP   DL,22                       { TOTAL 22HCP OR MORE IF LEVEL=<2 }
  JGE   @CHEAP_9Z

@CHEAP_9Y4:
  MOV   BL,AH
  SHL   BX,2
  ADD   BL,[NSIDE_]
  XOR   BL,2
  CMP   byte [EBX+BSUITMN_],4       { OPPONENT'S REAL SUIT ? }
  JGE   @CHEAP_9Z_PASS
  CMP   AH,0
  JNE   @CHEAP_9Y6
  CMP   byte [EBX+BSUITMN_],3       { OPPONENT'S REAL SUIT ? }
  JGE   @CHEAP_9Z_PASS

@CHEAP_9Y6:
  XOR   BL,1
  CMP   byte [EBX+BSUITMN_],4       { OPPONENT'S REAL SUIT ? }
  JGE   @CHEAP_9Z_PASS
  CMP   AH,0
  JNE   @CHEAP_9Z
  CMP   byte [EBX+BSUITMN_],3       { OPPONENT'S REAL SUIT ? }
  JGE   @CHEAP_9Z_PASS

@CHEAP_9Z:
  MOV   [LEVEL_],AL
  MOV   [SUIT_],AH
  JMP   @RET

@CHEAP_9Z_PASS:
  MOV   [SUIT_],7
  JMP   @RET

@UNDER_RL:
  CALL  @CHKCUE
  CMP   DL,0
  JE    @UN_0
  MOV   [TSUIT_],DH                 { MAKE CUE BID OF OPPONENT'S SUIT. }
  JMP   @CHEAP_9D

@UN_0:
  CMP   [FITFLAG_],1
  JG    @UN_2
  XOR   BX,BX
  MOV   BL,[TSUIT_]
  SHL   BX,2
  ADD   BL,[NSIDE_]
  CMP   byte [EBX+STRG_],4          { GOOD SUIT ? }
  JL    @UN_1
  CMP   byte [EBX+LEN_],6           { 6-CARD OR LONGER TRUMP SUIT IN NSIDE? }
  JGE   @UN_2

@UN_1:
  MOV   AL, byte [EBX+BSUITMN_]
  CMP   byte [EBX+LEN_],AL          { LONGER THAN ALREADY SHOWN LENGTH? }
  JLE   @UN_1F
  CMP   byte [EBX+STRG_],3          { INTERMEDIATE SUIT ? }
  JL    @UN_1F
  CMP   byte [EBX+LEN_],6           { 6-CARD OR LONGER TRUMP SUIT IN NSIDE? }
  JL    @UN_1C
  CMP   [TSUIT_],2                  { MAJOR? }
  JL    @UN_1F
  JMP   @UN_2

@UN_1C:
  CMP   byte [EBX+LEN_],5           { 5-CARD OR LONGER TRUMP SUIT IN NSIDE? }
  JL    @UN_1F
  XOR   BX,1
  CMP   byte [EBX+BSUITMN_],2       { TRUMP LENGTH OF PSIDE >= 2 ? }
  JL    @UN_1F
  CMP   [TSUIT_],2                  { MAJOR? }
  JGE   @UN_2
  XOR   BX,1
  CMP   byte [EBX+STRG_],4          { GOOD SUIT WHEN MINOR ? }
  JGE   @UN_2

@UN_1F:
  JMP   @CHEAP

@UN_2:
  CMP   [FITFLAG_],2                { SUPPORT PARTNER ? }
  JNE   @UN_2_6
  MOV   AL,[LSUIT_]
  CMP   [TSUIT_],AL
  JE    @UN_2_6
  XOR   BX,BX
  MOV   BL,[TSUIT_]
  SHL   BX,2
  ADD   BL,[NSIDE_]
  CMP   byte [EBX+LEN_],3           { TRUMP LENGTH OF NSIDE >= 3 ? }
  JL    @UN_2_3
  MOV   BL,[NSIDE_]
  MOV   AL, byte [EBX+BTPMN_]
  INC   AL
  CMP   byte [EBX+TP_],AL            { TP(NSIDE)>BTPMIN(NSIDE)+1 ? }
  JG    @UN_2_6
  JMP   @CHEAP

@UN_2_3:
  MOV   BL,[NSIDE_]
  MOV   AL, byte [EBX+BHCPMN_]
  INC   AL
  CMP   byte [EBX+HCP_],AL            { HCP(NSIDE)>BHCPMIN(NSIDE)+1 ? }
  JG    @UN_2_6
  JMP   @CHEAP

@UN_2_6:
  CMP   [TSUIT_],4                  { NOTRUMP ? }
  JE    @UN_4
  XOR   BX,BX
  MOV   BL,[TSUIT_]
  SHL   BX,2
  ADD   BL,[NSIDE_]
  CMP   byte [EBX+LEN_],3           { TRUMP LENGTH OF NSIDE >= 3 ? }
  JL    @UN_3
  MOV   BL,[NSIDE_]
  MOV   DL, byte [EBX+TP_]
  MOV   BL,[PSIDE_]
  CMP   byte [EBX+BTPMN_],3
  JGE   @UN_2_8
  CMP   [FITFLAG_],3
  JE    @UN_2_7
  CMP   [ML_],2                     { DL: P=TP(NSIDE)+BTPMN(PARTNER) }
  JLE   @UN_2_8                     {     IF FITFLAG<>3 AND ML=<2    }

@UN_2_7:
  ADD   DL,3                        { DL: P=TP(NSIDE)+max(BTPMN(PARTNER),3) }
  JMP   @UN_5                       {     OTHERWISE }

@UN_2_8:
  ADD   DL, byte [EBX+BTPMN_]
  JMP   @UN_5

@UN_3:
  MOV   BL,[NSIDE_]
  MOV   DL, byte [EBX+HCP_]
  MOV   BL,[PSIDE_]
  CMP   byte [EBX+BTPMN_],3
  JGE   @UN_3_1
  ADD   DL,3
  JMP   @UN_5

@UN_3_1:
  ADD   DL, byte [EBX+BTPMN_]       { DL: P=HCP(NSIDE)+max(BTPMN(PARTNER),3) }
  JMP   @UN_5

@UN_4:
  XOR   BX,BX
  MOV   BL,[PSIDE_]
  MOV   DH, byte [EBX+BTPMN_]
  CMP   DH,4
  JGE   @UN4_1
  MOV   DH,4

@UN4_1:
  MOV   DL,DH
  SHL   DL,3
  SUB   DL,DH
  SHR   DL,3
  CMP   DL, byte [EBX+BHCPMN_]
  JGE   @UN4_2
  MOV   DL, byte [EBX+BHCPMN_]

@UN4_2:
  MOV   BL,[NSIDE_]
  ADD   DL, byte [EBX+HCP_]         { DL:P=HCP(NSIDE)+LPT(NSIDE)+ }
  ADD   DL, byte [EBX+LPT_]         {    max(max(BTPMN(PSIDE),4)*7/8,BHCPMN(PSIDE)) }


@UN_5:
  SUB   DL,[DIFFTP_]                { P=P-DIFFTP }
  MOV   DH,[LLEVEL_]
  MOV   AL,[LSUIT_]
  CMP   [TSUIT_],AL
  JG    @UN_8
  INC   DH                          { DH: CHEPEST BID LEVEL (CHL) }

@UN_8:
  CMP   DH,3
  JLE   @UN_11                      { CHL=1, 2, 3 }
  CMP   DL,26                       { P>=26 ? }
  JGE   @UN_9

@UN_8B:
  JMP   @UN_18

@UN_9:
  MOV   AL,[LSUIT_]
  CMP   [TSUIT_],AL                 { LSUIT=TSUIT ? }
  JNE   @UN_10
                                    { / LSUIT=TSUIT (CAN STOP 3 LEVEL) / }
  XOR   BX,BX
  MOV   BL,[PSIDE_]
  MOV   AH, byte [EBX+BTPMN_]       { AH: max(BTPMN(PARTNER),3) }
  CMP   AH,3
  JGE   @UN_9_2
  MOV   AH,3

@UN_9_2:
  MOV   AL,DL
  SUB   AL,AH
  SUB   AL,2
  MOV   BL,[NSIDE_]
  CMP   AL, byte [EBX+BTPMN_]       { P-BTPMN(PSIDE)>=BTPMN(NSIDE)+2 ? }
  JL    @UN_8B
  ADD   AL,4
  XOR   BX,BX
  MOV   BL,[PSIDE_]
  ADD   AL, byte [EBX+BHCPMX_]
  CMP   AL,28                       { P-BTPMN(PSIDE)+BHCPMX(PSIDE)+2>=28 ? }
  JL    @UN_8B

  XOR   BX,BX
  MOV   BL,[PSIDE_]
  MOV   AL, byte [EBX+BTPMX_]
  SUB   AL, byte [EBX+BTPMN_]
  CMP   AL,2                       { BTPMX(PSIDE)-BTPMN(PSIDE)>=2 ? }
  JL    @UN_8B

@UN_10:
  MOV   AL,[TSUIT_]
  MOV   [SUIT_],AL
  MOV   [LEVEL_],4                  { BID 4-MINOR. }
  JMP   @UN_DBL

@UN_11:
  CMP   [TSUIT_],1
  JLE   @UN_15
  CMP   [TSUIT_],3
  JLE   @UN_13
  CMP   DH,2
  JG    @UN_18

  CMP   [LLEVEL_],1
  JG    @UN_11_2
  XOR   BX,BX                       { DO NOT BID 2NT IF LLEVEL=1 AND }
  MOV   BL,[NSIDE_]                 { HCP(NSIDE)+LPT(NSIDE)+BHCPMX(PSIDE)<24 }
  MOV   AL, byte [EBX+HCP_]
  ADD   AL, byte [EBX+LPT_]
  XOR   BX,1
  ADD   AL, byte [EBX+BHCPMX_]
  CMP   AL,24
  JL    @UN_18

@UN_11_2:
  CMP   DL,22
  JL    @UN_18
  JG    @UN_12
  XOR   BX,BX
  MOV   BL,[NSIDE_]
  CMP   byte [EBX+HCP_],12
  JG    @UN_18
  CMP   byte [EBX+HCP_],10
  JL    @UN_18
  CMP   byte [EBX+HCPPLUS_],0
  JE    @UN_18

@UN_12:
  MOV   [SUIT_],4
  MOV   [LEVEL_],2                  { BID 2-NT. IF P>=23 OR P=22 AND }
  JMP   @UN_DBL                     { 12>=HCP(NSIDE)>=10 AND HCPPLUS(NSIDE)>0 }

@UN_13:
  CMP   DL,23
  JL    @UN_18
  CMP   [ML_],3                     { ML>3 ?}
  JG    @UN_14
  XOR   BX,BX
  MOV   BL,[PSIDE_]
  MOV   AH, byte [EBX+BTPMN_]       { AH: max(BTPMN(PARTNER),3) }
  CMP   AH,3
  JGE   @UN_13_2
  MOV   AH,3

@UN_13_2:
  MOV   AL,DL
  SUB   AL,AH
  ADD   AL,[EBX+BTPMX_]
  CMP   AL,25                       { P-BTPMN(PSIDE)+BTPMX(PSIDE)>=25 }
  JL    @UN_18

@UN_14:
  MOV   AL,[TSUIT_]
  MOV   [SUIT_],AL
  MOV   [LEVEL_],3                  { BID 3-MAJOR. }
  JMP   @UN_DBL

@UN_15:
  XOR   BX,BX
  MOV   BL,[PSIDE_]
  MOV   AL, byte [EBX+BHCPMX_]
  ADD   AL,3
  CMP   AL, byte [EBX+BTPMX_]
  JLE   @UN_15_1
  MOV   AL, byte [EBX+BTPMX_]

@UN_15_1:
  ADD   AL,DL
  SUB   AL, byte [EBX+BTPMN_]
  CMP   AL,28                       { P+min(BTPMX(PSIDE),BHCPMX(PSIDE)+3) }
  JL    @UN_18                      { -BTPMN(PSIDE)>=28 ? }

  CMP   DL,23                       { P>=24 ? }
  JG    @UN_15_2
  JL    @UN_18
  CMP   [DBL_],1                    { WHEN OPP BIDS COMPETITIVE DOUBLE, BID 3 WITH P=23 }
  JNE   @UN_18
  MOV   AL,[PSIDE_]
  CMP   [DBLSIDE_],AL               { DBLSIDE<>PSIDE ? }
  JE    @UN_18

@UN_15_2:
  MOV   AL,[TSUIT_]
  MOV   [SUIT_],AL
  CMP   DL,26
  JL    @UN_16
  XOR   BX,BX
  MOV   BL,[PSIDE_]
  MOV   AH, byte [EBX+BTPMN_]       { AH: max(BTPMN(PARTNER),3) }
  CMP   AH,3
  JGE   @UN_15_4
  MOV   AH,3

@UN_15_4:
  MOV   AL,DL
  SUB   AL,AH
  SUB   AL,2
  MOV   BL,[NSIDE_]
  CMP   AL, byte [EBX+BTPMN_]       { P-BTPMN(PSIDE)>=BTPMN(NSIDE)+2 ? }
  JL    @UN_16
  CMP   [ML_],4                     { ML>=4 ? }
  JL    @UN_16
  MOV   [LEVEL_],4                  { BID 4-MINOR. }
  JMP   @UN_DBL

@UN_16:
  MOV   [LEVEL_],3                  { BID 3-MINOR. }
  JMP   @UN_DBL

@UN_18:
  MOV   AL,[LSUIT_]
  CMP   [TSUIT_],AL
  JNE   @UN_19
  CMP   [ST_],1
  JE    @UN_19
  MOV   AL,[LSIDE_]
  CMP   AL,[NSIDE_]
  JE    @UN_18_1
  CMP   AL,[PSIDE_]
  JNE   @UN_19

@UN_18_1:
  CMP   [DBL_],1                    { DOUBLED BY OPPONENT? }
  JNE   @UN_18_2
  CMP   [PENDBL_],1                 { COMPETITIVE DOUBLE ? }
  JE    @UN_18_2
  CMP   DH,2                        { CHL=<2 ? }
  JG    @UN_18_2
  JMP   @UN_19

@UN_18_2:
  CMP   [LLEVEL_],2                 { OVER 1 NT ? }
  JGE   @UN_20
  CMP   [TSUIT_],4
  JE    @UN_20
  CMP   DL,20                       { P<20 AND FITFLAG<>3 ? }
  JGE   @UN_19
  CMP   [FITFLAG_],3
  JNE   @UN_20

@UN_19:
  JMP   @CHEAP

@UN_20:
  JMP   @PASS

@UN_DBL:
  MOV   AH,[TSUIT_]
  CMP   AH,[LSUIT_]
  JE    @UN_DBL_2
  JMP   @RET

@UN_DBL_2:
  MOV   CL,[LSIDE_]
  MOV   CH,[NSIDE_]
  SHR   CL,1
  SHR   CH,1
  CMP   CL,CH                       { LSIDE=opponents ? }
  JNE   @RET
  CMP   [DBL_],1                    { Doubled BY OPPONENT? }
  JNE   @RET
  CMP   [PENDBL_],1                 { OPP'S PENALTY DOUBLE ? }
  JE    @PASS
  CMP   [LLEVEL_],2
  JLE   @RET
  JMP   @PASS

@RET:
  POP   DI
  POP   SI
  POP   DX
  POP   CX
  POP   BX
  POP   AX
  RET

 {=======< STPCHECK >================================================== }

 {         STOPPER CHECK FOR NOTRUMP BID }

 { OUTPUT: STPFLG  0 = SUITABLE HAND FOR NOTRUMP.    }
 {                 1 = NO STOPPER IN OPPONENT'S SUIT }
 {                 2 = NO STOPPER IN OTHER SUIT      }
 {                 3 = NO STOPPER IN BOTH SUIT       }
 {       SURESTOP  0 = NOT SURE                      }
 {                 1 = SURE STOP                     }
 {                     PARTNER'S LAST BID IS NOTRUMP AND SEMI-BALANCED HAND.   }
 {                     PARTNER'S REAL SUIT.                                    }
 {                     1.5 SURE STOP IN MY HAND.                               }
 {                     PARTNER BIDS NT AND A, K, Qx, Jxx, OR 4+CARD IN MY HAND.}
 {                     NON-OPP SUIT AND 1.0 SURE STOP IN MY HAND.              }
 {                     NON-OPP SUIT AND PARTNER BIDS NT.                       }
 {                     NON-OPP SUIT AND PARTNER MADE STOPPER SHOWING BID.      }

 { USED REGISTER:  AX, BX, CX }

 {==================================================================== }

@STPCHECK:
  MOV   [STPFLG_],0
  MOV   [SURESTOP_],1

  MOV   AH,[PSIDE_]
  CMP   AH,[LSIDE_]                 { LAST BID IS PARTNET'S NT ? }
  JE    @STP1
  MOV   AH,[NSIDE_]
  CMP   AH,[LSIDE_]                 { LAST BID IS MY NT AND PARTNER REDOUBLES ? }
  JNE   @STP1_2
  CMP   [DBL_],2
  JNE   @STP1_2

@STP1:
  CMP   [LSUIT_],4
  JNE   @STP1_2
  CMP   [STP_],0                    { STP=0 ? }
  JE    @STP1_2
  RET

@STP1_2:
  MOV   [SOLID6_],0
  XOR   BX,BX
  MOV   CL,3                        { CL: SUIT NO. }

@STP1_3:
  MOV   BL,CL
  SHL   BX,2
  ADD   BL,[NSIDE_]
  CMP   byte [EBX+STRG_],6
  JNE   @STP1_5
  CMP   byte [EBX+LEN_],6           { SOLID6=1 IF 6+ SOLID SUIT }
  JL    @STP1_5
  MOV   [SOLID6_],1

@STP1_5:
  DEC   CL
  JNS   @STP1_3

  XOR   BX,BX
  MOV   CL,3                        { CL: SUIT NO. }

{ ***** SUIT LOOP 1,  CL=3,2,1,0 ***** }

@STP2:
  CMP   [SOLID6_],1                 { /CHECK EXCEPTIONAL STOPPER/ }
  JNE   @STP2_1
  MOV   BL,CL
  SHL   BX,2
  ADD   BL,[NSIDE_]
  SHL   BX,1
  TEST  word [EBX+HAND_],1          { ACE IS STOPPER (EVEN IF SINGLETON) }
  JZ    @STP2_1                     { IF THERE IS 6+ SOLID SUIT }
  JMP   @STP9

@STP2_1:
  MOV   BL,CL
  MOV   AL, byte [EBX+OPPSUIT_]
  MOV   [OPPSUITW_],AL              { OPPSUITW: 1=CL IS OPPONENT'S SUIT }
  SHL   BX,2
  ADD   BL,[PSIDE_]
  CMP   byte [EBX+BSUITMN_],3       { PARTNER'S REAL SUIT ? }
  JL    @STP2_2
  JMP   @STP9

@STP2_2:
  MOV   AL,[PSIDE_]
  CMP   [OVSIDE_],AL
  JNE   @STP2_4
  CMP   [OVTKOUT_],1                { PARTNER'S 1ST BID IS TAKEOUT DOUBLE ? }
  JNE   @STP2_4
  PUSH  BX
  MOV   BL,[PSIDE_]
  MOV   AL,byte [EBX+HCP_]
  POP   BX
  CMP   AL,16                       { PARTNER HAS LESS THAN 16HCP ? }
  JG    @STP2_4
  CMP   byte [EBX+BSUITMX_],3       { NOT A PARTNER'S REAL SUIT ? }
  JLE   @STP2_4
  CMP   [OPPSUITW_],1
  JE    @STP2_4
  CMP   CL,2
  JGE   @STP9                       { ASSUME UNBID MAJOR IS PARTNER'S REAL SUIT }

@STP2_4:
  CMP   byte [EBX+BSUITMN_],1       { PARTNER'S NT BID ? }
  JL    @STP5
  JG    @STP2_6
  CMP   byte [EBX+PSUITMN_],1       { EXCEPTION: }
  JE    @STP5                       { PSUITMN=1 AND BSUITMN=1 DOES NOT MEAN NOTRUMP BID }

@STP2_6:
  SUB   BL,[PSIDE_]
  ADD   BL,[NSIDE_]
  CMP   byte [EBX+LEN_],1           { 1-CARD OR LONGER ? }
  JL    @STP3
  CMP   [OPPSUITW_],1               { OPPONENT'S SUIT ? }
  JE    @STP3
  JMP   @STP9

@STP3:
  MOV   AH,[PSIDE_]
  CMP   AH,[LSIDE_]                 { LAST BID IS PARTNER'S NT ? }
  JNE   @STP3_2
  CMP   [LSUIT_],4
  JNE   @STP5
  CMP   [LLEVEL_],3                 { 3NT OR HIGHER ? (4NT IS ALWAYS NATURAL) }
  JL    @STP4
  JMP   @STP9

@STP3_2:
  MOV   AH,[PSIDE_]
  CMP   AH,[LSIDE2_]                { ONE BEFORE LAST BID IS PARTNER'S NT ? }
  JNE   @STP5                       { EXAMPLE: 1H-1S-P-1NT-2C-?                 }
  CMP   [LSUIT2_],4                 {          PARTNER GUARANTEES HEART STOPPER }
  JNE   @STP5
  CMP   [LLEVEL2_],3                { 3NT OR LOWER ? (4NT MAY BE ACE ASKING) }
  JG    @STP5
  CMP   [DBL_],1                    { ..-2NT-P-3NT-P-P-DBL ? }
  JE    @STP4
  MOV   AH,[LSIDE_]                 { SUIT (CL) IS OPPONENT'S LAST BID ? }
  CMP   [PSIDE_],AH
  JE    @STP5
  CMP   [NSIDE_],AH
  JE    @STP5
  CMP   CL,[LSUIT_]
  JNE   @STP4
  CMP   [LSUITNEW_],1               { OPP'S LAST BID IS A NEW SUIT ? }
  JE    @STP5

@STP4:
  CMP   [STP_],1
  JE    @STP9
  MOV   BL,CL
  SHL   BX,2
  ADD   BL,[NSIDE_]
  CMP   byte [EBX+LEN_],1           { STP=1 OR 1-CARD OR LONGER ? }
  JL    @STP5
  JMP   @STP9

@STP5:
  CALL  @SETSTOP
  MOV   BL,CL
  SHL   BX,2
  ADD   BL,[NSIDE_]
  CMP   CH,1                        { AT LEAST HALF STOP ? }
  JGE   @STP6
  CMP   byte [EBX+LEN_],4           { 4-CARD OR LONGER ? }
  JGE   @STP6

  CMP   [OPPSUITW_],1               { OPPONENT'S SUIT ? }
  JE    @STP5_4
  CMP   byte [OPPSUIT_],1           { OPPONENT BID OTHER SUIT ? }
  JE    @STP5_2
  CMP   byte [OPPSUIT_+1],1
  JE    @STP5_2
  CMP   byte [OPPSUIT_+2],1
  JE    @STP5_2
  CMP   byte [OPPSUIT_+3],1
  JE    @STP5_2
  JMP   @STP5_3

@STP5_2:
  CMP   byte [EBX+LEN_],1           { 2-CARD OR LONGER ? (IF OPP BID OTHER SUIT)}
  JG    @STP6
  JL    @STP5_3
  CMP   [RL_],4                     { SINGLETON IS OK IF NO SUIT GAME }
  JGE   @STP5_3                     { AND BHCPMN(PSIDE)+HCP(NSIDE)+LPT(NSIDE)>=24}
  PUSH  BX
  MOV   BL,[PSIDE_]
  MOV   AL,[EBX+BHCPMN_]
  MOV   BL,[NSIDE_]
  ADD   AL,[EBX+HCP_]
  ADD   AL,[EBX+LPT_]
  POP   BX
  CMP   AL,24
  JGE   @STP6

@STP5_3:
  OR    [STPFLG_],2
  JMP   @STP9

@STP5_4:
  OR    [STPFLG_],1
  JMP   @STP9
 {                                 /AT LEAST HALF STOPPER or 4-CARD/ }
@STP6:
  CMP   [OPPSUITW_],1               { OPPONENT'S SUIT ? }
  JE    @STP7

  CMP   CH,1                        { HALF STOP AND 4-CARD ? }
  JL    @STP6_2
  CMP   byte [EBX+LEN_],4
  JL    @STP6_2
  JMP   @STP9

@STP6_2:
  CMP   CH,2                        { SURE STOP ? }
  JGE   @STP9
  SUB   BL,[NSIDE_]
  ADD   BL,[PSIDE_]
  MOV   AL, byte [EBX+STRG_]        { ADD PARTNER'S STRENGTH }
  ADD   CH,AL
  CMP   CH,2                        { STOPPER CHECK. }
  JG    @STP9
  JE    @STP6_3
  MOV   BL,[NSIDE_]
  CMP   byte [DP_+EBX],2            { SEMI-BALANCED HAND ? }
  JG    @STP6_5

@STP6_3:
  MOV   BL,CL
  CMP   byte [TOTLEN_+EBX],5        { 5-CARD IN COMBINED HANDS }
  JGE   @STP9

@STP6_5:
  OR    [STPFLG_],2
  JMP   @STP9

@STP7:
  CMP   [BIDNT_],1                  { PARTNER BID NT ? }
  JNE   @STP8
  INC   CH

@STP8:
  MOV   BL,CL
  SHL   BX,2
  ADD   BL,[NSIDE_]
  CMP   byte [EBX+LEN_],4           { 4-CARD OR LONGER ? }
  JL    @STP8_1
  INC   CH
  JMP   @STP8_5

@STP8_1:
  CMP   [TOTHCP_],27                { TOTHCP>=27 }
  JGE   @STP8_3
  XOR   BX,BX
  MOV   BL,[NSIDE_]
  CMP   byte [EBX+PLYTRK_],14       { 7 PLAYING TRICK OR MORE ? }
  JGE   @STP8_3

  MOV   AL,[TSUIT_]
  MOV   [TSUIT_],4
  PUSH  EAX
  PUSH  EBX
  PUSH  ECX
  PUSH  EDX
  PUSH  ESI
  PUSH  EDI
  CALL  asm_BSIMULAT
  POP   EDI
  POP   ESI
  POP   EDX
  POP   ECX
  POP   EBX
  POP   EAX
  MOV   [TSUIT_],AL
  CMP   [BWIN_],9                   { 9+ NOTRUMP TRICK ? }
  JGE   @STP8_3
                                    { BALANCED HAND AND NO FIT ? }
  XOR   BX,BX
  MOV   BL,[NSIDE_]
  CMP   byte [EBX+DP_],0
  JNE   @STP8_1D
  MOV   AL, byte [EBX+LEN_]         { CLUB FIT ? }
  XOR   BX,1
  ADD   AL, byte [EBX+BSUITMN_]
  CMP   AL,8
  JGE   @STP8_1D
  XOR   BX,1
  MOV   AL, byte [EBX+LEN_+4]         { DIAMOND FIT ? }
  XOR   BX,1
  ADD   AL, byte [EBX+BSUITMN_+4]
  CMP   AL,8
  JGE   @STP8_1D
  XOR   BX,1
  MOV   AL, byte [EBX+LEN_+8]         { HEART FIT ? }
  XOR   BX,1
  ADD   AL, byte [EBX+BSUITMN_+8]
  CMP   AL,8
  JGE   @STP8_1D
  XOR   BX,1
  MOV   AL, byte [EBX+LEN_+12]         { SPADE FIT ? }
  XOR   BX,1
  ADD   AL, byte [EBX+BSUITMN_+12]
  CMP   AL,8
  JGE   @STP8_1D
  JMP   @STP8_3

@STP8_1D:
  MOV   AL,[NSIDE_]
  XOR   AL,2
  MOV   BL,CL
  SHL   BX,2
  ADD   BL,AL
  MOV   AH, byte [EBX+BSUITMN_]
  XOR   AL,1
  MOV   BL,CL
  SHL   BX,2
  ADD   BL,AL
  CMP   AH, byte [EBX+BSUITMN_]
  JGE   @STP8_1F
  MOV   AH, byte [EBX+BSUITMN_]     { AH: LENGTH OF OPPONENTS' SUIT (LONG SIDE) }

@STP8_1F:
  CMP   AH,5
  JG    @STP8_5                     { AT LEAST 6-CARD --> NEED STRENGTH 3 }
  JL    @STP8_3                     { AT LEAST 4-CARD --> NEED STRENGTH 2 }

  MOV   BL,CL                       { / AT LEAST 5-CARD IN OPPONENTS / }
  CMP   byte [EBX+TOTLEN_],6
  JGE   @STP8_3                     { 6+CARD IN COMBINED HAND --> NEED STRENGTH 2 }
  SHL   BX,2
  ADD   BL,[NSIDE_]
  SHL   BX,1
  MOV   AX, word [EBX+HAND_]
  AND   AX,$F
  CMP   AX,1
  JE    @STP8_5                     { Ax.. --> NEED STRENGTH 3 }
  CMP   AX,2
  JNE   @STP8_3
  SHR   BX,1
  CMP   byte [EBX+LEN_],2
  JNE   @STP8_3
  JMP   @STP8_5                     { Kx --> NEED STRENGTH 3 }

@STP8_3:
  INC   CH

@STP8_5:
  CMP   CH,3                        { STOPPER CHECK. }
  JGE   @STP9
  OR    [STPFLG_],1

@STP9:
  DEC   CL
  JS    @STP10
  JMP   @STP2

{ ***** END OF SUIT LOOP 1 ***** }

@STP10:
  CMP   [STPFLG_],0
  JE    @STP11
  MOV   [SURESTOP_],0
  RET
                                    {***** CHECK SURE STOP *****}
@STP11:
  XOR   BX,BX
  MOV   BL,[NSIDE_]
  CMP   byte [DP_+EBX],2            { SEMI-BALANCED HAND ? }
  JG    @STP12
  MOV   AH,[PSIDE_]                 { AH: PARTNER OF NSIDE. }
  CMP   AH,[LSIDE_]                 { LAST BID IS PARTNET'S NT ? }
  JNE   @STP12
  CMP   [LSUIT_],4
  JNE   @STP12
  RET

@STP12:
  MOV   CL,3                        { CL: SUIT NO. }

{ ***** SUIT LOOP 2,  CL=3,2,1,0 ***** }

@STP13:
  MOV   BL,CL
  SHL   BX,2
  ADD   BL,[PSIDE_]
  CMP   byte [EBX+BSUITMN_],3       { PARTNER'S REAL SUIT ? }
  JL    @STP14
  JMP   @STP16

@STP14:
  CALL  @SETSTOP
  MOV   BL,CL
  CMP   byte [EBX+OPPSUIT_],1
  JNE   @STP14_8
                                    { / OPPONEST SUIT / }
  CMP   CH,3                        { 1.5 STOP IN OPPONENT SUIT ? }
  JGE   @STP16
  CMP   [SOLID6_],1
  JNE   @STP14_1
  CMP   CH,2                        { 1 STOP IS ENOUGH IF 6+ SOLID SUIT EXISTS }
  JE    @STP16
  MOV   BL,CL
  SHL   BX,2
  ADD   BL,[NSIDE_]
  SHL   BX,1
  TEST  word [EBX+HAND_],1          { ACE IS STOPPER (EVEN IF SINGLETON) }
  JNZ   @STP16

@STP14_1:
  MOV   AH,[PSIDE_]
  CMP   AH,[LSIDE_]                 { LAST BID IS PARTNER'S NT ? }
  JNE   @STP14_2
  CMP   [LSUIT_],4
  JNE   @STP15
  CMP   [LLEVEL_],3                 { 3NT OR HIGHER ? (4NT IS ALWAYS NATURAL) }
  JL    @STP14_4
  JMP   @STP16

@STP14_2:
  MOV   AH,[PSIDE_]
  CMP   AH,[LSIDE2_]                { ONE BEFORE LAST BID IS PARTNER'S NT ? }
  JNE   @STP15                      { EXAMPLE: 1H-1S-P-1NT-2C-?                 }
  CMP   [LSUIT2_],4                 {          PARTNER GUARANTEES HEART STOPPER }
  JNE   @STP15
  CMP   [LLEVEL2_],3                { 3NT OR LOWER ? (4NT MAY BE ACE ASKING) }
  JG    @STP15
  MOV   AH,[LSIDE_]                 { SUIT (CL) IS OPPONENT'S LAST BID ? }
  CMP   [PSIDE_],AH
  JE    @STP15
  CMP   [NSIDE_],AH
  JE    @STP15
  CMP   CL,[LSUIT_]
  JNE   @STP14_4
  MOV   BL,CL
  SHL   BX,2
  ADD   BL,[LSIDE_]
  XOR   BL,1
  CMP   byte [EBX+BSUITMN_],4       { OPP'S LAST BID IS SUPPORT ? }
  JL    @STP15

@STP14_4:                           { A, K, Qx, Jxx, OR 4+CARD IN MY HAND ? }
  MOV   BL,CL
  SHL   BX,2
  ADD   BL,[NSIDE_]
  SHL   BX,1
  TEST  word [EBX+HAND_],3
  JNZ   @STP16

  TEST  word [EBX+HAND_],4
  JZ    @STP14_5
  SHR   BX,1
  CMP   byte [EBX+LEN_],2
  JGE   @STP16
  JMP   @STP15

@STP14_5:
  TEST  word [EBX+HAND_],8
  JZ    @STP14_6
  SHR   BX,1
  CMP   byte [EBX+LEN_],3
  JGE   @STP16
  JMP   @STP15

@STP14_6:
  SHR   BX,1
  CMP   byte [EBX+LEN_],4
  JGE   @STP16
  JMP   @STP15

@STP14_8:                           { / NOT AN OPPONENT SUIT / }
  CMP   CH,2                        { SURE STOP ? }
  JGE   @STP16
  CMP   [BIDNT_],1                  { PARTNER BID NT ? }
  JE    @STP16

  XOR   BX,BX                       { PARTNER MADE STOPPER SHOWING BID ? }
  MOV   BL,CL
  SHL   BX,2
  ADD   BL,[PSIDE_]
  CMP   byte [EBX+STRG_],2          { PARTNER HAS SURE STOPPER ? }
  JL    @STP15
  MOV   AH,[PSIDE_]
  CMP   AH,[LSIDE_]                 { LAST BID IS PARTNET'S BID ? }
  JNE   @STP15
  CMP   [LSUIT_],CL
  JE    @STP16

@STP15:
  MOV   [SURESTOP_],0
  RET

@STP16:
  DEC   CL
  JNS   @STP13

{ ***** END OF SUIT LOOP 2 ***** }

  RET

{  FUNCTION: SET SUIT STRENGTH. Qxx IS STRENGTH 2 IF RHO HAS 5+CARD
   INPUT:    CL: SUIT
   OUTPUT:   CH: STRENGTH OF THE SUIT }
@SETSTOP:
  XOR   BX,BX
  MOV   BL,CL
  SHL   BX,2
  ADD   BL,[NSIDE_]
  MOV   CH, byte [EBX+STRG_]
  CMP   CH,1
  JNE   @SETST8

  CMP   byte [EBX+LEN_],3           { Qxx.. ? }
  JL    @SETST8
  SHL   BX,1
  TEST  word [EBX+HAND_],4
  JZ    @SETST8

  MOV   BL,[NSIDE_]
  SHL   BX,2
  MOV   AL, byte [EBX+SIDE_+3]
  MOV   BL,CL
  SHL   BX,2
  ADD   BL,AL
  CMP   byte [EBX+BSUITMN_],5       { RHO HAS 5+CARD ? }
  JL    @SETST8
  INC   CH                          { Qxx IS SURE STOPPER WHEN RHO HAS 5+CARD }

@SETST8:
  RET

 {======<  REBID5  >=================================================== }

 {  CHECK REBIDDABLE 5-CARD OR LONGER SUIT. }

 {  INPUT:  AL  SUIT NO. }
 {          AH  MINIMUM STRENGTH OF THE SUIT }
 {              DECREASE IF EXTRA LENGTH }

 {  OUTPUT: AL  0 = NO }
 {              1 = YES }

 {======================================================================= }

@REBID5:
  PUSH  AX
  PUSH  BX
  PUSH  DX
  XOR   BX,BX
  MOV   BL,AL
  CMP   byte [EBX+OPPSUIT_],1       { OPPONENT'S SUIT ? }
  JE    @RB5_8
  SHL   BX,2
  ADD   BL,[NSIDE_]
  MOV   DL, byte [EBX+LEN_]
  CMP   DL,5                        { 5-CARD OR LONGER SUIT IN NSIDE'S HAND ? }
  JL    @RB5_8
  MOV   DH,DL
  PUSH  BX
  XOR   BX,1
  ADD   DH, byte [EBX+BSUITMX_]
  POP   BX
  CMP   DH,8                        { 8-CARD FIT IS POSSIBLE ? }
  JL    @RB5_8

  DEC   DL
  CMP   DL, byte [EBX+BSUITMN_]     { LONGER THAN ALREADY SHOWN LENGTH ? }
  JL    @RB5_8
  JG    @RB5_1
  CMP   byte [EBX+STRG_],AH         { GOOD SUIT ? }
  JL    @RB5_8
  DEC   AH
  JMP   @RB5_2

@RB5_1:
  DEC   AH                          { 2-CARD LONGER THAN ALREADY SHOWN LENGTH. }
  JS    @RB5_2
  CMP   byte [EBX+STRG_],AH         { GOOD SUIT (1-LEVEL WEAKER) ? }
  JL    @RB5_8

@RB5_2:                             { ***** CHECK OTHER LONGER SUIT *****  }
  CMP   AL,2                        { VERY RARE CASE: 6-5 IN S-H OR D-C,   }
  JE    @RB5_2_1B                   {          AND BOTH SUIT IS REBIDDABLE }
  CMP   AL,0
  JNE   @RB5_2_2

@RB5_2_1B:
  MOV   DL, byte [EBX+LEN_]         { DL:EXTRA LENGTH OF TARGET SUIT ? }
  SUB   DL, byte [EBX+BSUITMN_]

  ADD   BX,4                        { IF 5+ HEART, CHECK SPADE }
                                    { IF 5+ CLUB, CHECK DIAMOND }
  MOV   DH, byte [EBX+LEN_]
  CMP   DH,6                        { 6-CARD OR LONGER IN NSIDE'S HAND ? }
  JL    @RB5_2_2
  SUB   DH, byte [EBX+BSUITMN_]
  CMP   DH, DL                      { LONGER EXTRA LENGTH ? }
  JLE   @RB5_2_2
  CMP   byte [EBX+STRG_],AH         { GOOD SUIT (1-LEVEL WEAKER) ? }
  JL    @RB5_2_2
  MOV   BL,AL
  INC   BL
  CMP   byte [EBX+OPPSUIT_],1       { OPPONENT'S SUIT ? }
  JNE   @RB5_8                      { ==> NOT CHOOSE THE SUIT WHEN HIGHER }

@RB5_2_2:
  MOV   BL,AL
  CMP   byte [EBX+TOTLEN_],7        { 7-CARD OR LONGER FIT ? }
  JL    @RB5_8
  CMP   [ST_],2                     { GAME FORCING AND UNDER GAME LEVEL BID ? }
  JNE   @RB5_2_6
  MOV   BL,[LLEVEL_]
  CMP   AL,[LSUIT_]
  JG    @RB5_2_3
  INC   BL

@RB5_2_3:
  CMP   AL,2
  JGE   @RB5_2_4
  CMP   BL,4
  JG    @RB5_2_6
  JMP   @RB5_7

@RB5_2_4:
  CMP   BL,3
  JG    @RB5_2_6
  JMP   @RB5_7

@RB5_2_6:
  MOV   BX,3
  MOV   DL,0                        { DL: MAX FIT LENGTH IN OTHER SUITS }

@RB5_3:
  CMP   BL,AL
  JE    @RB5_4
  PUSH  BX
  SHL   BX,2
  ADD   BL,[NSIDE_]
  MOV   DH, byte [EBX+LEN_]
  XOR   BX,1
  ADD   DH, byte [EBX+BSUITMN_]
  POP   BX
  CMP   DL,DH
  JGE   @RB5_4
  MOV   DL,DH

@RB5_4:
  DEC   BX
  JNS   @RB5_3
  CMP   DL,7                        { SURE 7+ FIT IN OTHER SUIT ? }
  JL    @RB5_7
  XOR   BX,BX
  MOV   BL,AL
  SHL   BX,2
  ADD   BL,[NSIDE_]
  MOV   DH, byte [EBX+LEN_]
  XOR   BX,1
  ADD   DH, byte [EBX+BSUITMN_]     { DH: MINIMUM COMBINED LENGTH }
  CMP   [LLEVEL_],2
  JG    @RB5_4_3
  JL    @RB5_4_2
  CMP   AL,[LSUIT_]
  JLE   @RB5_4_3

@RB5_4_2:
  DEC   DL                          { ALPHA=1 IF 2-LEVEL }

@RB5_4_3:
  CMP   DH,DL                       { SUIT LENGTH >= OTHER SUIT LENGTH - ALPHA ? }
  JL    @RB5_8

@RB5_7:
  POP   DX
  POP   BX
  POP   AX
  MOV   AL,1
  RET

@RB5_8:
  POP   DX
  POP   BX
  POP   AX
  MOV   AL,0
  RET


 {======<  NEWSUIT4  >=================================================== }

 {  CHECK NEW 4-CARD OR LONGER SUIT. }

 {  INPUT:  AL  SUIT NO. }

 {  OUTPUT: AL  0 = NO }
 {              1 = YES }
 {          TSUIT  WHEN AL=1 }

 {======================================================================= }

@NEWSUIT4:
  PUSH  BX
  XOR   BX,BX
  MOV   BL,AL
  SHL   BX,2
  ADD   BL,[NSIDE_]
  CMP   byte [EBX+LEN_],4           { 4-CARD OR LONGER IN NSIDE'S HAND ? }
  JL    @NS4_3
  CMP   byte [EBX+STRG_],2          { GOOD SUIT ? }
  JL    @NS4_3
  XOR   BX,1
  CMP   byte [EBX+BSUITMX_],3       { PARTNER HAS MAX 3-CARD? }
  JLE   @NS4_3
  MOV   BL,AL
  CMP   byte [EBX+TOTLEN_],6        { 6-CARD OR LONGER FIT ? }
  JL    @NS4_3
  CMP   byte [EBX+OPPSUIT_],1       { OPPONENT'S SUIT ? }
  JE    @NS4_3
  MOV   [TSUIT_],AL
  CALL  @SETFITF
  CMP   [FITFLAG_],0                { NEW SUIT ? }
  JNE   @NS4_3
  CMP   [LLEVEL_],2
  JL    @NS4_1
  CMP   [LLEVEL_],3                 { BIDDABLE AT 2 OR 3 LEVEL AND SAME LEVEL AS LAST BID }
  JG    @NS4_3
  CMP   [LSUIT_],AL
  JGE   @NS4_3

  MOV   DL,[LSIDE_]
  CMP   DL,[PSIDE_]                 { PARTNER BIDS LAST SUIT ? }
  JNE   @NS4_1
  XOR   BX,BX
  MOV   BL,[LSUIT_]
  SHL   BX,2
  ADD   BL,[NSIDE_]
  MOV   DL, byte [EBX+LEN_]
  XOR   BX,1
  ADD   DL, byte [EBX+BSUITMN_]
  CMP   DL,7                        { 7-CARD FIT IN PARTNER'S LSUIT ? }
  JL    @NS4_1
  MOV   BL,[NSIDE_]
  MOV   DL, byte [EBX+HCP_]
  ADD   DL, byte [EBX+LPT_]
  MOV   BL,[PSIDE_]
  ADD   DL, byte [EBX+HCP_]
  CMP   [LLEVEL_],2
  JE    @NS4_0                      { ENOUGH HIGH CARD TO BID NEW SUIT ? }
  CMP   DL,25                       { 25+HCP IF LLEVEL=3 }
  JGE   @NS4_1
  JMP   @NS4_3

@NS4_0:
  CMP   DL,23                       { 23+HCP IF LLEVEL=2 }
  JGE   @NS4_1
  JMP   @NS4_3

@NS4_1:
  MOV   DL,3                        { DL: SUIT NO. }
  XOR   DH,DH                       { DH: TOTAL MIN-LEN IN OTHER SUITS }

@NS4_1A:
  MOV   BL,DL
  SHL   BX,2
  ADD   BL,[PSIDE_]
  CMP   DL,AL
  JE    @NS4_1B
  ADD   DH, byte [EBX+BSUITMN_]
  CMP   DL,2
  JL    @NS4_1D
  XOR   BX,1
  CMP   byte [EBX+LEN_],7           { 7-CARD OR LONGER MAJOR IN NSIDE'S HAND ? }
  JL    @NS4_1D
  CMP   byte [EBX+BSUITMN_],5       { GUARANTEE ONLY 5-CARD ? }
  JG    @NS4_1D
  JMP   @NS4_3

@NS4_1B:
  CMP   byte [EBX+BSUITMX_],2        { PARTNER IS DOUBLETON OR LESS ? }
  JLE   @NS4_3

@NS4_1D:
  DEC   DL
  JNS   @NS4_1A
  CMP   DH,9                         { PARTNER HAS 9+CARD IN OTHER SUIT ? }
  JGE   @NS4_3

  MOV   [NOTCHNG_],1
  MOV   AL,1
  POP   BX
  RET

@NS4_3:
  MOV   AL,0
  POP   BX
  RET


 {======<  NEWSUIT5  >=================================================== }

 {  CHECK NEW 5-CARD OR LONGER SUIT. }

 {  INPUT:  AL  SUIT NO. }
 {          AH  MINIMUM STRENGTH OF THE SUIT }

 {  OUTPUT: AL  0 = NO }
 {              1 = YES }

 {======================================================================= }

@NEWSUIT5:
  PUSH  DX
  PUSH  BX
  PUSH  AX
  DEC   AH
  JNS   @NS5_0
  XOR   AH,AH

@NS5_0:
  XOR   BX,BX
  MOV   BL,AL
  CMP   byte [EBX+OPPSUIT_],1       { OPPONENT'S SUIT ? }
  JE    @NS5_9
  SHL   BX,2
  ADD   BL,[NSIDE_]
  CMP   byte [EBX+LEN_],5           { 5-CARD OR LONGER IN NSIDE'S HAND ? }
  JL    @NS5_9
  JG    @NS5_1
  CMP   byte [EBX+STRG_],AH         { GOOD SUIT ? }
  JLE   @NS5_9
  JMP   @NS5_2

@NS5_1:                             { CASE OF 6-CARD OR LONGER SUIT. }
  CMP   byte [EBX+STRG_],AH         { GOOD SUIT ? }
  JL    @NS5_9

                              { ***** CHECK OTHER LONGER SUIT *****  }
@NS5_2:                       { VERY RARE CASE: 5-6 IN S-H OR D-C,   }
  CMP   AL,3                  {                 AND BOTH SUIT IS NEW }
  JE    @NS5_3
  CMP   AL,1
  JNE   @NS5_5

@NS5_3:
  MOV   DL,byte [EBX+LEN_]          { IF 5+ SPADE, CHECK HEART }
  SUB   BX,4                        { IF 5+ DIAMOND, CHECK CLUB }

  CMP   byte [EBX+LEN_],5           { 5-CARD OR LONGER IN NSIDE'S HAND ? }
  JL    @NS5_5
  JG    @NS5_3B
  CMP   byte [EBX+STRG_],AH         { GOOD SUIT ? }
  JLE   @NS5_5
  JMP   @NS5_3D

@NS5_3B:                            { CASE OF 6-CARD OR LONGER SUIT. }
  CMP   byte [EBX+STRG_],AH         { GOOD SUIT ? }
  JL    @NS5_5

@NS5_3D:
  CMP   byte [EBX+LEN_],DL          { LONGER THAN TARGET SUIT ? }
  JLE   @NS5_5
  MOV   BL,AL
  DEC   BL
  CMP   byte [EBX+OPPSUIT_],1       { OPPONENT'S SUIT ? }
  JE    @NS5_5
  MOV   [TSUIT_],BL
  CALL  @SETFITF
  CMP   [FITFLAG_],0                { NEW SUIT ? }
  JE    @NS5_9                      { ==> NOT CHOOSE THE SUIT WHEN LOWER }
                                    {     RANKING SUIT IS LONGER NEW SUIT }
@NS5_5:
  MOV   BL,AL
  CMP   byte [EBX+TOTLEN_],6        { 6-CARD OR LONGER FIT ? }
  JL    @NS5_9
  CMP   byte [EBX+OPPSUIT_],1       { OPPONENT'S SUIT ? }
  JE    @NS5_9
  MOV   [TSUIT_],AL
  CALL  @SETFITF
  CMP   [FITFLAG_],0                { NEW SUIT ? }
  JNE   @NS5_9

  XOR   BX,BX
  MOV   BL,AL
  SHL   BX,2
  ADD   BL,[NSIDE_]
  CMP   byte [EBX+LEN_],6           { 6-CARD OR LONGER IN NSIDE'S HAND ? }
  JL    @NS5_5B
  CMP   byte [EBX+STRG_],AH         { GOOD SUIT ? }
  JG    @NS5_8

@NS5_5B:
  MOV   DL,3                        { DL: SUIT NO. }
  XOR   DH,DH                       { DH: TOTAL MIN-LEN IN OTHER SUITS }

@NS5_6:
  MOV   BL,DL
  SHL   BX,2
  ADD   BL,[PSIDE_]
  CMP   DL,AL
  JE    @NS5_6B
  ADD   DH, byte [EBX+BSUITMN_]
  JMP   @NS5_6D

@NS5_6B:
  CMP   byte [EBX+BSUITMX_],1        { PARTNER IS SINGLETON ? }
  JLE   @NS5_9

@NS5_6D:
  DEC   DL
  JNS   @NS5_6
  CMP   DH,10                        { PARTNER HAS 10+CARD IN OTHER SUIT ? }
  JGE   @NS5_9

@NS5_8:
  MOV   [NOTCHNG_],1
  POP   AX
  MOV   AL,1
  POP   BX
  POP   DX
  RET

@NS5_9:
  POP   AX
  MOV   AL,0
  POP   BX
  POP   DX
  RET


 {======<  NEWSUITL  >=================================================== }

 {  CHECK NEW 4-CARD OR LONGER SUIT. }

 {  INPUT:  AL  SUIT NO. }

 {  OUTPUT: AH  0 = NO }
 {              1 = YES }

 {======================================================================= }

@NEWSUITL:
  PUSH  BX
  PUSH  DX
  XOR   BX,BX
  MOV   BL,AL
  CMP   byte [EBX+TOTLEN_],6        { 6-CARD OR LONGER FIT ? }
  JL    @NSL4_3
  CMP   byte [EBX+OPPSUIT_],1       { OPPONENT'S SUIT ? }
  JE    @NSL4_3
  MOV   BL,[TSUIT_]
  MOV   [TSUIT_],AL
  CALL  @SETFITF
  MOV   [TSUIT_],BL
  CMP   [FITFLAG_],0                { NEW SUIT ? }
  JNE   @NSL4_3

  MOV   BL,AL
  SHL   BX,2
  ADD   BL,[NSIDE_]
  CMP   byte [EBX+STRG_],1
  JL    @NSL4_3
  CMP   byte [EBX+LEN_],4           { 4-CARD OR LONGER IN NSIDE'S HAND ? }
  JL    @NSL4_3
  JG    @NSL4_1                     { --> 5-CARD OR LONGER CASE }
  CMP   byte [EBX+STRG_],2
  JL    @NSL4_3
  CMP   [LLEVEL_],3                 { 3-LEVEL BIDDABLE ? }
  JL    @NSL4_0
  JG    @NSL4_3
  CMP   [LSUIT_],AL
  JGE   @NSL4_3

@NSL4_0:
  XOR   BX,BX
  MOV   BL,[TSUIT_]
  SHL   BX,2
  MOV   DL,[NSIDE_]
  MOV   DH,DL
  AND   DH,2
  AND   DL,1
  XOR   DL,1
  OR    DL,DH                       { BX: PARTNER OF NSIDE. }
  ADD   BL,DL
  CMP   byte [EBX+BSUITMX_],4       { PARTNER'S MAX LENGTH < 4 ? }
  JL    @NSL4_3

@NSL4_1:
  MOV   AH,1
  POP   DX
  POP   BX
  RET

@NSL4_3:
  MOV   AH,0
  POP   DX
  POP   BX
  RET


 {======<  FIT7  >======================================================= }

 {  CHECK SURE 7-CARD OR LONGER FIT. }
 {  NSIDE HAS NOT SHOW HIS 3-CARD SUPPORT YET. }

 {  INPUT:  AL  SUIT NO. }

 {  OUTPUT: AH  0 = NO }
 {              1 = YES }

 {======================================================================= }

@FIT7:
  PUSH  BX
  PUSH  CX
  PUSH  DX
  MOV   AH,0

  XOR   BX,BX
  MOV   BL,AL
  SHL   BX,2
  MOV   DX,BX
  ADD   BL,[NSIDE_]
  CMP   byte [EBX+BSUITMN_],1       { PROMISED LENGTH OF THE SUIT IN NSIDE > 1 ? }
  JG    @FIT7_RET
  MOV   CH, byte [EBX+LEN_]         { CH: LENGTH OF THE SUIT IN NSIDE. }
  CMP   CH,3
  JL    @FIT7_RET                   { 3-CARD OR LONGER SUPPORT ? }
  MOV   BX,DX
  MOV   DL,[NSIDE_]
  MOV   DH,DL
  AND   DH,2
  AND   DL,1
  XOR   DL,1
  OR    DL,DH                       { DL: PARTNER OF NSIDE. }
  ADD   BL,DL
  ADD   CH, byte [EBX+BSUITMN_]
  CMP   CH,7                        { 7-CARD OR LONGER FIT ? }
  JL    @FIT7_RET
  MOV   AH,1

@FIT7_RET:
  POP   DX
  POP   CX
  POP   BX
  RET


 {******< SETFITF >***************************************************** }

 { FUNCTION:       SET FIT FLAG. }

 { INPUT:          NSIDE, TRUMP, BIDSEQ1, BIDSEQ2, BSUITMN }
 { OUTPUT:         FITFLAG: 0 = NEW SUIT. }
 {                          1 = BID NSIDE ONLY. }
 {                          2 = BID NSIDE'S PARTNER. }
 {                              PARTNER'S REAL SUIT OR 2+ SUPPORT }
 {                          3 = SUIT AGREED  OR  NOTRUMP. }
 {                 NOTSURE: 0 = SURE FIT. }
 {                          1 = NOT SURE FIT. }
 {                              IF FITFLAG<>3 THEN NOTSURE=1 }

 {********************************************************************** }

@SETFITF:
  MOV   [FITFLAG_],3
  MOV   [NOTSURE_],0
  CMP   [TSUIT_],4                  { NOTRUMP ? }
  JNE   @STF_0
  RET

@STF_0:
  PUSH  AX
  PUSH  BX
  PUSH  CX
  PUSH  DX
  PUSH  SI

  XOR   BX,BX
  MOV   BL,[TSUIT_]
  SHL   BX,2
  MOV   DX,BX
  ADD   BL,[NSIDE_]
  MOV   SI,BX                       { SI: NSIDE }
  MOV   CH, byte [EBX+LEN_]         { CH: LENGTH OF TRUMP IN NSIDE. }
  CMP   CH, byte [EBX+PSUITMN_]
  JGE   @STF_1
  MOV   CH, byte [EBX+PSUITMN_]     { SET PROMISED LENGTH IF SHORT. }

@STF_1:
  MOV   BX,DX
  MOV   AL,[NSIDE_]
  XOR   AL,1                        { BX: PARTNER OF NSIDE. }
  ADD   BL,AL
                                    { EXCEPTIONAL FIT(1) }
  CMP   [LLEVEL_],4
  JG    @STF_1_5
  CMP   byte [ESI+LEN_],7           { 7-CARD TRUMP ? }
  JNE   @STF_1_2
  SHL   SI,1
  MOV   AX, word [ESI+HAND_]
  SHR   SI,1
  AND   AX,$3F
  CMP   AX,$3C                      { QJ109 ? }
  JE    @STF_1_1
  CMP   byte [ESI+STRG_],4          { STRG>=5 ? }
  JG    @STF_1_1
  JL    @STF_1_1B
  TEST  AX,$20                      { STRG=4 + CARD 9 ? }
  JZ    @STF_1_1B

@STF_1_1:
  MOV   AL, byte [ESI+LEN_]
  ADD   AL, byte [EBX+LEN_]
  CMP   AL,8                        { 8+ FIT ? }
  JL    @STF_2
  JMP   @STF_8

@STF_1_1B:
  MOV   AL, byte [ESI+BSUITMN_]
  ADD   AL,2
  CMP   byte [ESI+LEN_],AL          { NSIDE HAS 2 OR MORE EXTRA LENGTH AND }
  JL    @STF_2
  MOV   AL, byte [ESI+LEN_]
  ADD   AL, byte [EBX+LEN_]
  CMP   AL,10                       { 10+ FIT AND }
  JL    @STF_2
  PUSH  BX
  MOV   BL,[TSUIT_]
  MOV   AL, byte [TOTSTRG_+EBX]
  POP   BX
  CMP   AL,5                        { TOTAL STRENGTH>=5 ? }
  JL    @STF_2
  MOV   [NOTSURE_],1
  JMP   @STF_8

@STF_1_2:
  CMP   byte [ESI+LEN_],6           { 6-CARD TRUMP ? }
  JNE   @STF_2
  SHL   SI,1
  MOV   AX, word [ESI+HAND_]
  SHR   SI,1
  AND   AX,$3F
  CMP   AX,$3C                      { QJ109 ? }
  JE    @STF_1_3
  CMP   byte [ESI+STRG_],4          { STRG>=5 ? }
  JG    @STF_1_3
  JL    @STF_2
  TEST  AX,$20                      { STRG=4 + CARD 9 ? }
  JZ    @STF_2

@STF_1_3:
  MOV   AL, byte [ESI+LEN_]
  ADD   AL, byte [EBX+LEN_]
  CMP   AL,8                        { 8+ FIT ? }
  JL    @STF_2
  MOV   AL, byte [ESI+LEN_]
  ADD   AL, byte [EBX+BSUITMN_]
  CMP   AL,7                        { SURE 7+ FIT ? }
  JL    @STF_2
  JG    @STF_8
  CMP   byte [EBX+PSUITMN_],0
  JG    @STF_8

  SHL   SI,1
  MOV   AX, word [ESI+HAND_]
  SHR   SI,1
  AND   AX,$1F
  CMP   AX,$1F                      { / TOP 3+ HONORS ? / }
  JE    @STF_8
  CMP   AX,$F
  JE    @STF_8
  CMP   AX,$17
  JE    @STF_8
  CMP   AX,7
  JE    @STF_8
  CMP   AX,$1E                      { / 4HONORS ? / }
  JE    @STF_8
  CMP   AX,$1D
  JE    @STF_8
  CMP   AX,$1B
  JE    @STF_8

  MOV   [NOTSURE_],1
  JMP   @STF_8

@STF_1_5:                           { / LLEVEL>=5 / }
  CMP   byte [ESI+LEN_],7           { 7-CARD TRUMP ? }
  JNE   @STF_2
  CMP   byte [ESI+STRG_],5          { STRG>=5 ? }
  JL    @STF_2

@STF_1_6:
  MOV   AL, byte [ESI+LEN_]
  ADD   AL, byte [EBX+LEN_]
  CMP   AL,8                        { 8+ FIT ? }
  JL    @STF_2
  JMP   @STF_8

@STF_2:
  ADD   CH, byte [EBX+BSUITMN_]
  CMP   CH,8                        { AT LEAST 8-CARD FIT ? }
  JL    @STF_3
  JG    @STF_8

  CMP   byte [ESI+LEN_],7           { 7-CARD TRUMP ? }
  JNE   @STF_2_1
  CMP   byte [ESI+STRG_],5          { STRG>=5 ? }
  JGE   @STF_8

@STF_2_1:
  CMP   byte [EBX+DFITFLG_],0       { SURE FIT ? }
  JNE   @STF_2_2
  MOV   AL, byte [EBX+BSUITMN_]
  CMP   AL, byte [EBX+PSUITMN_]
  JLE   @STF_8

@STF_2_2:
  MOV   [NOTSURE_],1
  JMP   @STF_8

@STF_3:                            { EXCEPTIONAL FIT(2) }
  CMP   [LLEVEL_],2
  JG    @STF_4
  CMP   byte [ESI+LEN_],6           { 6-CARD TRUMP ? }
  JNE   @STF_4
  MOV   AL,[LLEVEL_]
  CMP   byte [ESI+STRG_],AL         { STRG>LLEVEL ? }
  JLE   @STF_4
  CMP   byte [ESI+BSUITMN_],5       { AT LEAST ONE EXTRA CARD ? }
  JG    @STF_4
  CMP   byte [EBX+BSUITMN_],1       { PARTNER BID NOTRUMP ? }
  JNE   @STF_4
  MOV   AL, byte [ESI+LEN_]
  ADD   AL, byte [EBX+LEN_]
  CMP   AL,8                        { 8+ FIT ? }
  JL    @STF_4
  JMP   @STF_8                      { PREFER 6-CARD RATHER THAN 1NT/2NT }

@STF_4:
  CMP   byte [ESI+BSUITMN_],3       { REAL SUIT IN NSIDE ? }
  JL    @STF_6
  CMP   byte [ESI+BSUITMX_],4
  JL    @STF_6
  CMP   byte [EBX+BSUITMN_],2       { PARTNER SHOWS SOME SUPPORT ? }
  JL    @STF_5
  MOV   [FITFLAG_],2
  MOV   [NOTSURE_],1
  JMP   @STF_8

@STF_5:
  MOV   [FITFLAG_],1
  MOV   [NOTSURE_],1
  JMP   @STF_8

@STF_6:
  CMP   byte [EBX+BSUITMN_],3       { REAL SUIT IN PARTNER SIDE ? }
  JL    @STF_7
  CMP   byte [EBX+BSUITMX_],4
  JL    @STF_7
  MOV   [FITFLAG_],2
  MOV   [NOTSURE_],1
  JMP   @STF_8

@STF_7:
  MOV   [FITFLAG_],0
  MOV   [NOTSURE_],1

@STF_8:
  POP   SI
  POP   DX
  POP   CX
  POP   BX
  POP   AX
  RET


 {******< CHKCUE >****************************************************** }

 { FUNCTION:       CHECK TO CUEBID OF OPPONENTS' SUIT OR NOT. }
 {                 2 OR 3-LEVEL ONLY. }

 { OUTPUT:         DL: 0 = NO CUEBID }
 {                     1 = CUEBID }
 {                 DH: SUIT TO CUEBID. }
 {                 AH: CUE BID LEVEL (2 OR 3) }

 {********************************************************************** }

@CHKCUE:
  PUSH  CX
  PUSH  BX
  MOV   [CUESUIT1_],4
  MOV   [CUESUIT2_],4
  XOR   DX,DX
  MOV   BX,3

@CHKCU_3:
  CMP   byte [OPPSUIT_+EBX],1       { OPPONENT'S BID SUIT ? }
  JNE   @CHKCU_5
  CMP   byte [CUEBYSIM_+EBX],0      { ALREADY CUE BID HAS DONE BY COMPUTER SIMULATION ? }
  JNE   @CHKCU_9V

@CHKCU_5:
  DEC   BX
  JNS   @CHKCU_3

  XOR   BX,BX
  CALL  @SETFITF
  CMP   [FITFLAG_],3                { FITFLAG=3 ? }
  JNE   @CHKCU_9A
  CMP   [TSUIT_],1
  JLE   @CHKCU_9
  CMP   [TSUIT_],3
  JLE   @CHKCU_9V                   { MAJOR FIT }
                                    { / NOTRUMP / }
  XOR   BX,BX                       { CHOOSE CUE BID IF NSIDE HAS LONGER MAJOR }
  MOV   BL,[NSIDE_]                 { SUIT THAN ALREADY SHOWN. }
  MOV   AL, byte [EBX+8+BSUITMN_]
  CMP   AL,4
  JL    @CHKCU_6
  CMP   byte [EBX+8+LEN_],AL        { HEART IS LONGER THAN ALREADY SHOWN ? }
  JLE   @CHKCU_6
  XOR   BX,1
  MOV   AL, byte [EBX+8+BSUITMX_]
  XOR   BX,1
  ADD   AL, byte [EBX+8+LEN_]
  CMP   AL,8                        { MAY HAVE 8-CARD FIT ? }
  JGE   @CHKCU_9A

@CHKCU_6:
  MOV   AL, byte [EBX+12+BSUITMN_]
  CMP   AL,4
  JL    @CHKCU_9V
  CMP   byte [EBX+12+LEN_],AL       { SPADE IS LONGER THAN ALREADY SHOWN ? }
  JLE   @CHKCU_9V
  XOR   BX,1
  MOV   AL, byte [EBX+12+BSUITMX_]
  XOR   BX,1
  ADD   AL, byte [EBX+12+LEN_]
  CMP   AL,8                        { MAY HAVE 8-CARD FIT ? }
  JGE   @CHKCU_9A
  JMP   @CHKCU_9V

@CHKCU_9:                           { / MINOR FIT / }
  CMP   [RL_],6                     { RL>=6 ? }
  JGE   @CHKCU_9V
  MOV   BL,[NSIDE_]
  CMP   byte [EBX+DP_],2            { BALANCED OR SEMI-BALANCED HAND ? }
  JLE   @CHKCU_9A

  XOR   BX,BX
  MOV   BL,[TSUIT_]
  SHL   BX,2
  ADD   BL,[NSIDE_]
  MOV   AL, byte [EBX+LEN_]
  XOR   BX,1
  ADD   AL, byte [EBX+BSUITMN_]
  CMP   AL,8                        { JUST 8-CARD SURE FIT ? }
  JG    @CHKCU_9V                   { 9+CARD SURE FIT }

@CHKCU_9A:
  CMP   [TSUIT_],4
  JE    @CHKCU_9B
  XOR   BX,BX
  MOV   BL,[TSUIT_]
  SHL   BX,2
  ADD   BL,[NSIDE_]
  CMP   byte [EBX+LEN_],7           { 7-CARD OR LONGER TRUMP SUIT IN NSIDE? }
  JGE   @CHKCU_9V

@CHKCU_9B:
  CMP   [NOTCHNG_],1                { NOTCHNG=1 AND ST=2(GAME FORCING) ? }
  JNE   @CHKCU_9C
  CMP   [ST_],2
  JE    @CHKCU_9V

@CHKCU_9C:
  MOV   BL,[NSIDE_]
  CMP   byte [EBX+BTPMN_],6         { BTPMN(NSIDE)>=6 ? }
  JGE   @CHKCU_9D
  MOV   AL,[PSIDE_]
  CMP   AL,[LSIDE_]                 { LSIDE=PSIDE ? }
  JNE   @CHKCU_9D

  CMP   [TSUIT_],4
  JE    @CHKCU_9V
  XOR   BX,BX
  MOV   BL,[TSUIT_]
  SHL   BX,2
  ADD   BL,[NSIDE_]
  MOV   AL, byte [EBX+BSUITMN_]
  XOR   BX,1
  ADD   AL, byte [EBX+BSUITMN_]
  CMP   AL,8                        { AGREED FIT ? }
  JGE   @CHKCU_9D
  JMP   @CHKCU_9V

@CHKCU_9D:
  MOV   BL,[NSIDE_]
  MOV   AL, byte [EBX+BTPMN_]
  ADD   AL,2
  CMP   byte [EBX+TP_],AL           { TP(NSIDE)>=BTPMN(NSIDE)+2 ? }
  JGE   @CHKCU_9F

  CMP   [ST_],1                     { ST=1 (FORCING) ? }
  JE    @CHKCU_9F
  CMP   [ST_],2                     { ST=2 (GAME FORCING) ? }
  JE    @CHKCU_9F
  JMP   @CHKCU_9V

@CHKCU_9F:
  CMP   [DBL_],0                    { DBL=0 ? }
  JE    @CHKCU_9G
  JMP   @CHKCU_9V

@CHKCU_9G:
  MOV   AL, byte [EBX+HCP_]
  MOV   AH, byte [EBX+HCP_]
  ADD   AL, byte [EBX+LPT_]
  ADD   AH, byte [EBX+LPT_]
  MOV   BL,[PSIDE_]
  ADD   AL, byte [EBX+BHCPMN_]
  CMP   [TSUIT_],4
  JE    @CHKCU_9G_1
  MOV   BL,[TSUIT_]
  SHL   BX,2
  ADD   BL,[NSIDE_]
  MOV   CL, byte [EBX+BSUITMN_]
  INC   CL
  CMP   byte [EBX+LEN_],CL          { ONLY ONE CARD LONGER THAN GUARANTEED LENGTH ? }
  JLE   @CHKCU_9G_1
  SUB   AL,[NOTCHNG_]
  SUB   AL,[NOTCHNG_]

@CHKCU_9G_1:
  MOV   BL,[PSIDE_]
  ADD   AH, byte [EBX+HCP_]

  CMP   AL,22                       { GUARANTEE 22HCP+2*NOTCHNG IN THE COMBINED HANDS? }
  JL    @CHKCU_9V
  CMP   AH,23                       { AT LEAST 23HCP IN THE COMBINED HANDS? }
  JL    @CHKCU_9V
  MOV   [CUELEVEL_],2               { MAX CUE BID LEVEL = 2 }

  CMP   [FITFLAG_],3                { FITFLAG=3 ? }
  JNE   @CHKCU_9G_3
  CMP   [TSUIT_],4
  JE    @CHKCU_9G_3
  MOV   BL,[TSUIT_]
  SHL   BX,2
  ADD   BL,[NSIDE_]
  CMP   byte [EBX+LEN_],5           { 5-CARD OR LONGER TRUMP SUIT ? }
  JGE   @CHKCU_9G_2
  XOR   BX,1
  CMP   byte [EBX+BSUITMN_],5
  JL    @CHKCU_9G_3

@CHKCU_9G_2:
  CMP   [ML_],4
  JL    @CHKCU_9G_3
  INC   AL                          { 1 POINT LESS IF 5-CARD OR LONGER MINOR FIT AND ML>=4}
  INC   AH

@CHKCU_9G_3:
  CMP   AL,24                       { GUARANTEE 24HCP+2*NOTCHNG IN THE COMBINED HANDS? }
  JL    @CHKCU_9H
  CMP   [RL_],5                     { MINOR GAME ? }
  JE    @CHKCU_9G_4
  CMP   AH,25                       { AT LEAST 25HCP IN THE COMBINED HANDS? }
  JL    @CHKCU_9H

@CHKCU_9G_4:
  MOV   [CUELEVEL_],3               { MAX CUE BID LEVEL = 3 }

{***** START SEARCHING CUE BID SUIT *****}

@CHKCU_9H:
  MOV   BL,[LSUIT_]
  INC   BX
  CMP   BX,4
  JL    @CHKCU_9L
  XOR   BX,BX

@CHKCU_9L:
  PUSH  BX
  SHL   BX,2
  ADD   BL,[NSIDE_]
  MOV   AL, byte [EBX+BSUITMN_]
  XOR   BX,1
  CMP   AL, byte [EBX+BSUITMN_]
  JGE   @CHKCU_9L_1
  MOV   AL, byte [EBX+BSUITMN_]

@CHKCU_9L_1:
  POP   BX
  CMP   AL,4                        { REAL SUIT OF OUR SIDE ? }
  JGE   @CHKCU_9L_2
  CMP   byte [OPPSUIT_+EBX],1       { OPPONENT'S BID SUIT ? }
  JNE   @CHKCU_9L_2
  MOV   [CUESUIT1_],BL

@CHKCU_9L_2:
  INC   BX
  CMP   BX,4
  JL    @CHKCU_9M
  XOR   BX,BX

@CHKCU_9M:
  PUSH  BX
  SHL   BX,2
  ADD   BL,[NSIDE_]
  MOV   AL, byte [EBX+BSUITMN_]
  XOR   BX,1
  CMP   AL, byte [EBX+BSUITMN_]
  JGE   @CHKCU_9M_1
  MOV   AL, byte [EBX+BSUITMN_]

@CHKCU_9M_1:
  POP   BX
  CMP   AL,4                        { REAL SUIT OF OUR SIDE ? }
  JGE   @CHKCU_9M_3
  CMP   byte [OPPSUIT_+EBX],1       { OPPONENT'S BID SUIT ? }
  JNE   @CHKCU_9M_3
  CMP   [CUESUIT1_],4
  JNE   @CHKCU_9M_2
  MOV   [CUESUIT1_],BL
  JMP   @CHKCU_9M_3

@CHKCU_9M_2:
  MOV   [CUESUIT2_],BL
  JMP   @CHKCU_9Q

@CHKCU_9M_3:
  INC   BX
  CMP   BX,4
  JL    @CHKCU_9N
  XOR   BX,BX

@CHKCU_9N:
  PUSH  BX
  SHL   BX,2
  ADD   BL,[NSIDE_]
  MOV   AL, byte [EBX+BSUITMN_]
  XOR   BX,1
  CMP   AL, byte [EBX+BSUITMN_]
  JGE   @CHKCU_9N_1
  MOV   AL, byte [EBX+BSUITMN_]

@CHKCU_9N_1:
  POP   BX
  CMP   AL,4                        { REAL SUIT OF OUR SIDE ? }
  JGE   @CHKCU_9N_3
  CMP   byte [OPPSUIT_+EBX],1       { OPPONENT'S BID SUIT ? }
  JNE   @CHKCU_9N_3
  CMP   [CUESUIT1_],4
  JNE   @CHKCU_9N_2
  MOV   [CUESUIT1_],BL
  JMP   @CHKCU_9N_3

@CHKCU_9N_2:
  MOV   [CUESUIT2_],BL
  JMP   @CHKCU_9Q

@CHKCU_9N_3:
  INC   BX
  CMP   BX,4
  JL    @CHKCU_9O
  XOR   BX,BX

@CHKCU_9O:
  PUSH  BX
  SHL   BX,2
  ADD   BL,[NSIDE_]
  MOV   AL, byte [EBX+BSUITMN_]
  XOR   BX,1
  CMP   AL, byte [EBX+BSUITMN_]
  JGE   @CHKCU_9O_1
  MOV   AL, byte [EBX+BSUITMN_]

@CHKCU_9O_1:
  POP   BX
  CMP   AL,4                        { REAL SUIT OF OUR SIDE ? }
  JGE   @CHKCU_9Q
  CMP   byte [OPPSUIT_+EBX],1       { OPPONENT'S BID SUIT ? }
  JNE   @CHKCU_9Q
  CMP   [CUESUIT1_],4
  JNE   @CHKCU_9O_2
  MOV   [CUESUIT1_],BL
  JMP   @CHKCU_9Q

@CHKCU_9O_2:
  MOV   [CUESUIT2_],BL

{***** END OF SEARCHING CUE BID SUIT *****}

@CHKCU_9Q:
  CMP   [CUESUIT1_],4
  JE    @CHKCU_9V
  CMP   [CUESUIT2_],4
  JE    @CHKCU_9Q_1                 { ==> ONE CUE BID SUIT }

                                    { / THERE ARE TWO CUE BID SUIT /}
  MOV   BL,[CUESUIT1_]
  SHL   BX,2
  ADD   BL,[NSIDE_]
  CMP   byte [EBX+STRG_],2          { STOPPER IN 1ST CUE BID SUIT ? }
  JGE   @CHKCU_9Q_1
  MOV   BL,[CUESUIT2_]
  SHL   BX,2
  ADD   BL,[NSIDE_]
  CMP   byte [EBX+STRG_],2          { STOPPER IN 2ND CUE BID SUIT ? }
  JGE   @CHKCU_9Q_2
  JMP   @CHKCU_9V

@CHKCU_9Q_1:
  MOV   BL,[CUESUIT1_]
  JMP   @CHKCU_9Q_3

@CHKCU_9Q_2:
  MOV   BL,[CUESUIT2_]
                                    { /* FIND A CUE BID SUIT */ }
@CHKCU_9Q_3:
  CMP   [LLEVEL_],3                 { CAN MAKE A CUE BID AT 2 OR 3 LEVEL? }
  JG    @CHKCU_9V
  JL    @CHKCU_9R
                                    { / LLEVEL=3 / }
  CMP   BL,[LSUIT_]
  JLE   @CHKCU_9V
  CMP   [CUELEVEL_],3
  JNE   @CHKCU_9V
  CMP   [TSUIT_],4                  { CUE BID LEVEL SHOULD BE 2 IF TSUIT=4 }
  JE    @CHKCU_9V
  MOV   AH,3
  JMP   @CHKCU_9S

@CHKCU_9R:
  MOV   AH,2
  CMP   [LLEVEL_],2
  JL    @CHKCU_9S
                                    { / LLEVEL=2 / }
  CMP   BL,[LSUIT_]
  JG    @CHKCU_9S
  CMP   [CUELEVEL_],3
  JNE   @CHKCU_9V
  MOV   AH,3
  JMP   @CHKCU_9S

@CHKCU_9S:
  MOV   DL,1
  MOV   DH,BL                       { MAKE CUE BID OF OPPONENT'S SUIT. }

@CHKCU_9V:
  POP   BX
  POP   CX
  RET


 {******< CHKTDBL >****************************************************** }

 { FUNCTION:       CHECK TO MAKE TAKEOUT DOUBLE OR NOT. }
 {                 1, 2 OR 3-LEVEL ONLY. }

 { OUTPUT:         DL: 0 = NO TAKEOUT DOUBLE }
 {                     1 = TAKEOUT DOUBLE    }
 {                 DH: 0 = NO TAKEOUT DOUBLE POSITION }
 {                     1 = TAKEOUT DOUBLE POSITION }

 {********************************************************************** }

@CHKTDBL:
  PUSH  BX
  PUSH  AX
  XOR   BX,BX
  XOR   DX,DX

  MOV   AL,[NSIDE_]
  MOV   AH,[LSIDE_]
  SHR   AL,1
  SHR   AH,1
  CMP   AL,AH                       { LSIDE=OPPONENT ? }
  JE    @CHKTD_9
  CMP   [OPPARTIF_],1               { OPPARTIF=1 }
  JE    @CHKTD_9
  CMP   [LLEVEL_],3
  JG    @CHKTD_9
  CMP   [LSUIT_],4
  JE    @CHKTD_9
  CMP   [DBL_],0
  JNE   @CHKTD_9

  MOV   BL,[LSUIT_]
  SHL   BX,2
  ADD   BL,[NSIDE_]
  CMP   byte [EBX+PSUITMN_],2      { PSUITMN(NSIDE,LSUIT)=<2 ? }
  JG    @CHKTD_9

  MOV   BL,[PSIDE_]
  CMP   byte [EBX+BTPMN_],0        { BTPMN(PARTNER)=0 ? }
  JE    @CHKTD_1D

  CMP   [COMPDBL_],1               { Competitive Double ON ? }
  JNE   @CHKTD_9
  CMP   [LLEVEL_],3                { LAST BID IS 3D OR LOWER ? }
  JL    @CHKTD_1
  CMP   [LSUIT_],1
  JG    @CHKTD_9

@CHKTD_1:
  MOV   BL,[LSUIT_]
  SHL   BX,2
  ADD   BL,[NSIDE_]
  XOR   BX,2
  MOV   AL,byte [EBX+BSUITMN_]
  CMP   AL,0
  JE    @CHKTD_9
  XOR   BX,1
  CMP   byte [EBX+BSUITMN_],0
  JE    @CHKTD_9
  ADD   AL,byte [EBX+BSUITMN_]
  CMP   AL,7                        { OPPONENTS HAVE FIT ? }
  JL    @CHKTD_9

@CHKTD_1D:
  MOV   BX,3
  MOV   [NUNBID_],0                 { NUNBID: NUMBER OF UNBID SUIT }

@CHKTD_2:
  CMP   byte [EBX+OPPSUIT_],0
  JNZ   @CHKTD_2A
  INC   [NUNBID_]

@CHKTD_2A:
  DEC   BX
  JNS   @CHKTD_2
  CMP   [NUNBID_],1
  JL    @CHKTD_9
  JG    @CHKTD_3                    { TWO OR MORE UNBID SUIT ? }

  MOV   BX,3                        { ONE UNBID SUIT AND ONE+ BID SUIT ? }

@CHKTD_2B:
  CMP   byte [EBX+OPPSUIT_],2
  JNE   @CHKTD_2D
  SHL   BX,2
  ADD   BL,[NSIDE_]
  MOV   AL,byte [EBX+BSUITMN_]
  XOR   BX,1
  ADD   AL,byte [EBX+BSUITMN_]
  CMP   AL,7
  JLE   @CHKTD_3
  SHR   BX,2

@CHKTD_2D:
  DEC   BX
  JNS   @CHKTD_2B
  JMP   @CHKTD_9

@CHKTD_3:
  MOV   DH,1                        { TAKEOUT DOUBLE POSITION: YES }

  CALL  @SETFITF
  CMP   [FITFLAG_],3                { FITFLAG=3 ? }
  JE    @CHKTD_9
  CMP   [FITFLAG_],2                { FITFLAG=2 ? }
  JNE   @CHKTD_3B
  XOR   BX,BX
  MOV   BL,[TSUIT_]
  SHL   BX,2
  ADD   BL,[NSIDE_]
  MOV   AL,byte [EBX+BSUITMN_]
  XOR   BX,1
  ADD   AL,byte [EBX+BSUITMN_]
  CMP   AL,8
  JGE   @CHKTD_9                    { 8-CARD FIT (NOT SURE) ? }

@CHKTD_3B:
  XOR   BX,BX
  MOV   BL,[TSUIT_]
  SHL   BX,2
  ADD   BL,[NSIDE_]
  CMP   byte [EBX+LEN_],5           { 6-CARD OR LONGER TRUMP SUIT IN NSIDE? }
  JG    @CHKTD_4
  JL    @CHKTD_5
  CMP   [TSUIT_],2                  { 5-CARD MAJOR }
  JL    @CHKTD_5

@CHKTD_4:
  MOV   AL, byte [EBX+LEN_]
  SUB   AL,2
  CMP   AL, byte [EBX+BSUITMN_]     { 2+CARD LONGER THAN BSUITMN(NSIDE,TSUIT) }
  JGE   @CHKTD_9

@CHKTD_5:
  MOV   BX,3                        { CHECK IF BID SUIT IS 4+CARD OR }
                                    { 2+SUPPORT IN PARTNER'S SUIT    }
@CHKTD_5B:
  CMP   byte [EBX+OPPSUIT_],2
  JNE   @CHKTD_5D
  SHL   BX,2
  ADD   BL,[NSIDE_]
  CMP   byte [EBX+PSUITMN_],3
  JL    @CHKTD_5B_2
  CMP   byte [EBX+LEN_],4           { 4+ IN NSIDE'S BID SUIT }
  JL    @CHKTD_9
  JMP   @CHKTD_5C

@CHKTD_5B_2:
  CMP   byte [EBX+LEN_],2           { 2+CARD IN PSIDE'S BID SUIT }
  JL    @CHKTD_9

@CHKTD_5C:
  SHR   BX,2

@CHKTD_5D:
  DEC   BX
  JNS   @CHKTD_5B

  MOV   AH,3                        { AH: MINIMUM LENGTH OF UNBID SUIT. }
  CMP   [NUNBID_],2
  JG    @CHKTD_5H                   { 3+ IF 3 UNBID SUITS }
  JL    @CHKTD_5G                   { 4+ IF 1 UNBID SUITS }

  MOV   BX,3                        { 3+ IF 2 UNBID SUIT AND ONE BID SUIT }
                                    { 4+ IF 2 UNBID SUIT AND NO  BID SUIT }
@CHKTD_5E:
  CMP   byte [EBX+OPPSUIT_],2
  JNE   @CHKTD_5F
  SHL   BX,2
  ADD   BL,[NSIDE_]
  CMP   byte [EBX+PSUITMN_],3
  JGE   @CHKTD_5H
  SHR   BX,2

@CHKTD_5F:
  DEC   BX
  JNS   @CHKTD_5E

@CHKTD_5G:
  MOV   AH,4

@CHKTD_5H:
  MOV   BX,3

@CHKTD_6:
  CMP   byte [EBX+OPPSUIT_],0       { CHECK LENGTH OF UNBID SUIT. }
  JNZ   @CHKTD_7
  SHL   BX,2
  ADD   BL,[NSIDE_]
  MOV   AL, byte [LEN_+EBX]
  SHR   BX,2
  CMP   AL,AH
  JL    @CHKTD_9

@CHKTD_7:
  DEC   BX
  JNS   @CHKTD_6

  XOR   BX,BX
  MOV   BL,[LSUIT_]                 { 4-CARD OR LONGER IN OPPONENT'S SUIT ? }
  SHL   BX,2
  ADD   BL,[NSIDE_]
  CMP   byte [LEN_+EBX],4
  JGE   @CHKTD_9
  MOV   DL,1                        { TAKEOUT DOUBLE: YES }

@CHKTD_9:
  POP   AX
  POP   BX
  RET

 {******< SETFREQ3 >***************************************************** }

 { FUNCTION:       SET FREQ3. }

 { INPUT:          DBL, LSUIT, LLEVEL, TSUIT, DOWN, FREQ3 }
 { OUTPUT:         FREQ3(TSUIT): +1 IF SECOND CHOICE IS PENALTY DOUBLE }
 {                               -1 IF SECOND CHOICE IS PASS }

 {********************************************************************** }

@SETFREQ3:
  CMP   [DBL_],0                    { DBL=0 ? }
  JE    @SETFREQ3_1
  RET

@SETFREQ3_1:
  PUSH  BX
  CMP   [DOWN_],3                   { IF DOWN>=3  THEN  2ND CHOICE IS DOUBLE }
  JGE   @SETFREQ3_6
  MOV   BL,2
  CMP   [TOTHCP_],23
  JL    @SETFREQ3_2
  MOV   BL,1

@SETFREQ3_2:
  CMP   [DOWN_],BL                  { IF DOWN>=2-GAMMA AND OPPONENT BID GAME, }
  JL    @SETFREQ3_8                 { THEN 2ND CHOICE IS DOUBLE. }
  CMP   [LLEVEL_],4                 { GAMMA=0 IF TOTHCP<23  }
  JG    @SETFREQ3_6                 { GAMMA=1 IF TOTHCP>=23 }
  JE    @SETFREQ3_3
  CMP   [LLEVEL_],3
  JL    @SETFREQ3_8
  CMP   [LSUIT_],4
  JE    @SETFREQ3_6
  JMP   @SETFREQ3_8

@SETFREQ3_3:
  CMP   [LSUIT_],2
  JGE   @SETFREQ3_6
  JMP   @SETFREQ3_8

@SETFREQ3_6:
  XOR   BX,BX
  MOV   BL,[TSUIT_]
  SHL   BX,1
  INC   word [EBX+FREQ3_]
  POP   BX
  RET

@SETFREQ3_8:
  XOR   BX,BX
  MOV   BL,[TSUIT_]
  SHL   BX,1
  DEC   word [EBX+FREQ3_]
  POP   BX
  RET

 end;
end;
