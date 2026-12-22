procedure asm_BIDLEV;

{***********************************************************************

  FUNCTION: CALCULATE  MAXIMUM BIDDING LEVEL(ML) AND
            REASENABLE BIDDING LEVEL (RL).

  INPUT:  TP_[0..3]             --- TP(I):  TOTAL POINT OF SIDE I (HCP+DP+APT)
          HCP_[0..3]            --- HCP(I): HIGH CARD POINTS OF SIDE I.
          DP_[0..3]             --- DP(I):  DISTRIBUTIONAL POINTS OF SIDE I.
          LEN_[0..3,0..3]       --- LEN(I,J):  SUIT LENGTH OF SIDE I,SUIT J
          STRG_[0..3,0..3]      --- STRG(I,J): SUIT STRENGTH OF SIDE I,SUIT J.
          PLYTRK_[0..3]         --- 2*(PLAYING TRICKS)

          NSIDE_                --- CURRENT BID SIDE
          NBID_
          NACE_
          NKING_

          CTRLN_[0..3,0..3]
          TOTCTT_[0..3]
          TOTCTN_[0..3]

          LPT_[0..3]
          D4333_[0..3]
          DFITFLG_[0..3,0..3]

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

          ST_
          STP_
          BLEVEL_               --- BIDDING AGGRESSIVENESS: 1, 2, 3, 4
          LEVTBL1_[0..7]        --- LEVTBL1(I): MINIMUM POINTS FOR
                                                LEVEL I SUIT CONTRACT.
          LEVTBL2_[0..7]        --- LEVTBL2(I): MINIMUM POINTS FOR
                                                LEVEL I NOTRUMP CONTRACT.
          TSUIT_                --- TRUMP SUIT NO.
          NOTCHNG_
          ARTIF5_[0..3]
          PSIDE_

          PERSON_[0..3]         --- 0=BID BY COMPUTER, 1=BID BY PERSON

  OUTPUT: RL_
          ML_
          DIFFTP_
          RLPOINT_

 *********************************************************************** }

begin
 asm
 {         ****** SET MAXIMUM LEVEL (ML) ***** }

  MOV   [MLINC_],0                  { MLINC=0 }
  MOV   BX,3

@K0_1:
  MOV   AL, byte [DP_+EBX]
  MOV   byte [WDP_+EBX],AL
  CMP   [BLEVEL_],2
  JG    @K0_3
  CMP   AL,0
  JE    @K0_3
  DEC   byte [WDP_+EBX]             { WDP(I)=DP(I)-1 IF BLEVEL=<2 & DP(I)>0 }
                                    { WDP(I)=DP(I)   OTHERWISE              }
@K0_3:
  DEC   BX
  JNS   @K0_1

  XOR   BX,BX
  MOV   BL,[NSIDE_]
  MOV   AL, byte [HCP_+EBX]
  MOV   [TOTHCP_],AL
  MOV   AL, byte [WDP_+EBX]
  MOV   [TOTDP_],AL

  MOV   BL,[PSIDE_]
  MOV   AH, byte [HCP_+EBX]
  CMP   AH, byte [BHCPMN_+EBX]
  JGE   @K0_9
  MOV   AH, byte [BHCPMN_+EBX]      { AH: MINHCP=max(HCP(PARTNER),BHCPMN(PARTNER)) }

@K0_9:
  MOV   AL, byte [BTPMN_+EBX]
  SHL   AL,1
  ADD   AL, byte [BTPMN_+EBX]
  SHL   AL,1
  ADD   AL, byte [BTPMN_+EBX]
  SHR   AL,3
  CMP   AL, byte [BHCPMN_+EBX]
  JGE   @K0_9C
  MOV   AL, byte [BHCPMN_+EBX]

@K0_9C:
  ADD   AL, byte [BHCPMX_+EBX]
  INC   AL
  SHR   AL,1
  CMP   AH,AL                       { AH: MINHCP = min(MINHCP,(max(BHCPMN(PSIDE), }
  JLE   @K0_9E                      {                  BTPMN(PSIDE)*7/8)+         }
  MOV   AH,AL                       {                  BHCPMX(PSIDE)+1)/2)        }

@K0_9E:
  CMP   [TSUIT_],4
  JNE   @K0_9F
  CMP   [LLEVEL_],3
  JGE   @K0_9F
  MOV   DL, byte [BHCPMN_+EBX]      { MINHCP = min(max(BHCPMN(PSIDE)+1,BETA), MINHCP) }
  INC   DL                          { IF TSUIT=4 AND LLEVEL=<2 }
  MOV   DH,AH
  ADD   DH,[TOTHCP_]
  CMP   DH,25
  JGE   @K0_9E_1
  MOV   DH,3                        { BETA=3 IF HCP(NSIDE)+MINHCP<25 }
  JMP   @K0_9E_2

@K0_9E_1:
  MOV   DH,4                        { BETA=4 IF HCP(NSIDE)+MINHCP>=25 }

@K0_9E_2:
  CMP   DL,DH
  JGE   @K0_9E_3
  MOV   DL,DH

@K0_9E_3:
  CMP   AH,DL
  JLE   @K0_9F
  MOV   AH,DL

@K0_9F:
  ADD   [TOTHCP_],AH                { TOTHCP = HCP(NSIDE) + MINHCP }
  CMP   [TOTHCP_],37
  JL    @K0_9G
  MOV   AL, byte [BHCPMN_+EBX]
  CMP   AL, byte [PHCPMN_+EBX]
  JLE   @K0_9G
  DEC   AH                          { MINHCP=MINHCP-1, TOTHCP=TOTHCP-1 }
  DEC   [TOTHCP_]                   { IF TOTHCP>=37 AND BHCPMN(PSIDE)>PHCPMN(PSIDE)}

@K0_9G:
  PUSH  BX
  XOR   BX,BX
  MOV   BL,[NSIDE_]
  XOR   BX,1
  MOV   AL, byte [TP_+EBX]
  INC   AL
  POP   BX
  CMP   AL, byte [BTPMN_+EBX]
  JLE   @K0_9H
  MOV   AL, byte [BTPMN_+EBX]

@K0_9H:
  CMP   AL, byte [PTPMN_+EBX]
  JGE   @K0_9J
  MOV   AL, byte [PTPMN_+EBX]       { AL: max(PTPMN(PARTNER),min(TP(PARTNER)+1,BTPMN(PARTNER)))}

@K0_9J:
  SUB   AL,AH
  JNS   @K0_10
  XOR   AL,AL

@K0_10:
  CMP   AL, byte [WDP_+EBX]
  JGE   @K0_11
  MOV   AL, byte [WDP_+EBX]

@K0_11:
  ADD   [TOTDP_],AL                 { TOTDP= WDP(NSIDE) + max(WDP(PARTNER), }
                                    { max(PTPMN(PARTNER),min(TP(PARTNER)+1,BTPMN(PARTNER)))-MINHCP) }

  CMP   [TSUIT_],4                  { TSUIT=4 ? }
  JNE   @K3
  MOV   AL,[TOTHCP_]                { AL: P=TOTHCP+LPT(NSIDE)+GAMMA }
  XOR   BX,BX
  MOV   BL,[NSIDE_]
  ADD   AL, byte [LPT_+EBX]
                                    { GAMMA=1 IF THERE IS A RUNNING SOLID SUIT }
  MOV   CL,3                        { CL: SUIT NO. }

@K0_12:
  MOV   BL,CL
  SHL   BX,2
  ADD   BL,[NSIDE_]
  CMP   byte [EBX+LEN_],6
  JL    @K0_12_4
  JG    @K0_12_2
  SHL   BX,1
  MOV   DX, word [EBX+HAND_]
  AND   DX,$F                       { AKQJxx ? }
  CMP   DX,$F
  JNE   @K0_12_4
  INC   AL
  JMP   @K0_12_4

@K0_12_2:
  SHL   BX,1
  MOV   DX, word [EBX+HAND_]
  AND   DX,7                        { AKQxxxx.. ? }
  CMP   DX,7
  JNE   @K0_12_4
  INC   AL

@K0_12_4:
  DEC   CL
  JNS   @K0_12

  MOV   DL,[LSIDE_]
  MOV   DH,[NSIDE_]
  SHR   DL,1
  SHR   DH,1
  CMP   DL,DH                       { LSIDE = PARTNER ? }
  JNE   @K0_18
  CMP   [LSUIT_],4                  { PARTNER BID NOTRUMP? }
  JNE   @K0_18
  CMP   [LLEVEL_],3
  JNE   @K0_14
  CMP   AL,25
  JGE   @K0_18
  ADD   AL,2                        { P=P+2 IF PARTNER BID 3NT AND P<25 }
  JMP   @K0_18

@K0_14:
  CMP   [LLEVEL_],2
  JNE   @K0_18
  CMP   AL,23
  JGE   @K0_18
  INC   AL                          { P=P+1 IF PARTNER BID 2NT AND P<23 }

@K0_18:
  MOV   BX,7                        { BX: I }

@K1:
  CMP   AL, byte [LEVTBL2_+EBX]     { P>=LEVTBL2(I) ? }
  JGE   @K2
  DEC   BX
  JNS   @K1
  XOR   BX,BX

@K2:
  MOV   [ML_],BL                    { ML=I  IF LEVTBL2(I)=<P<LEVTBL2(I+1) }
  CMP   BL,0
  JG    @K2_4
 {                                 /ML=0/ }
  MOV   AH, byte [LEVTBL2_+1]
  SUB   AH,2
  CMP   AL,AH
  JGE   @K2_4                       { ML=0  IF P>=LEVTBL2(1)-2 }
  MOV   [ML_],$FF
  SUB   AH,2
  CMP   AL,AH
  JGE   @K2_4                       { ML=-1 IF P>=LEVTBL2(1)-4 }
  MOV   [ML_],$FE                   { ML=-2 IF P<LEVTBL2(1)-4 }

@K2_4:
  MOV   [P_],AL
  MOV   [MLPLUS_],0                 { MLPLUS=0 }
  XOR   BX,BX
  MOV   BL,[NSIDE_]
  MOV   AL, byte [HCP_+EBX]
  ADD   AL, byte [LPT_+EBX]
  XOR   BX,1
  ADD   AL, byte [BHCPMN_+EBX]
  CMP   AL,32                       { HCP(NSIDE)+LP(NSIDE)+ }
  JNE   @K9                         { BHCPMN(PARTNER)=32 ?   }
  XOR   BX,1
  CMP   [EBX+HCPPLUS_],0            { GOOD HAND ? }
  JE    @K2_5
  MOV   [ML_],6                     { ML=6 IF GOOD 32HCP }
  MOV   [MLINC_],1                  { MLINC=1            }
  JMP   @K9


@K2_5:
  MOV   DL,[LSIDE_]
  MOV   DH,[NSIDE_]
  SHR   DL,1
  SHR   DH,1
  CMP   DL,DH                       { LSIDE = PARTNER ? }
  JNE   @K9
  CMP   [LSUIT_],4                  { PARTNER BID NOTRUMP? }
  JNE   @K9
  CMP   [LLEVEL_],4                 { LLEVEL<=4 ? }
  JG    @K9
  MOV   [ML_],6                     { ML=6 : ==> 5NT WILL BE CHOSEN }
  JMP   @K9                         {            AT RL LEVEL IN CALBID }

@K3:
  MOV   DL,[NSIDE_]
  AND   DL,2
  MOV   BL,[TSUIT_]
  SHL   BX,2
  ADD   BL,DL
  CMP   byte [LEN_+EBX],2
  JG    @K4
  JE    @K5
  JMP   @K6

@K4:
  INC   BX
  INC   DL
  CMP   byte [LEN_+EBX],2
  JE    @K5
  JL    @K6
 {                                  /BOTH SIDES HAVE 3+CARD/ }
  MOV   BL,[TSUIT_]
  SHL   BX,2
  ADD   BL,[PSIDE_]
  MOV   AL, byte [BSUITMN_+EBX]     { PARTNER PROMISE 3+CARD ? }
  CMP   AL,3
  JGE   @K4_2
  MOV   DL,[PSIDE_]
  JMP   @K5

@K4_2:
  MOV   AL,[TOTDP_]                 { TDP=TOTDP }
  JMP   @K7

@K5:                                { /DOUBLETON OR UNCERTAIN 3+/ }
  MOV   BL,[TSUIT_]
  SHL   BX,2
  ADD   BL,[PSIDE_]
  MOV   AL, byte [BSUITMN_+EBX]     { PARTNER PROMISE 2+CARD ? }
  CMP   AL,2
  JL    @K6

  MOV   BL,[NSIDE_]
  CMP   DL,BL                       { DL: DOUBLETON SIDE. }
  JNE   @K5_2
  MOV   AL,[TOTDP_]
  MOV   AH, byte [WDP_+EBX]
  INC   AH
  SHR   AH,1
  SUB   AL,AH                       { TDP=TOTDP-(WDP(NSIDE)+1)/2 }
  JMP   @K7

@K5_2:
  MOV   AL,[TOTDP_]
  MOV   BL,[PSIDE_]
  MOV   AH, byte [WDP_+EBX]
  INC   AH
  SHR   AH,1
  SUB   AL,AH                       { TDP=TOTDP-(WDP(PSIDE)+1)/2 }
  JMP   @K7

@K6:                                { /SINGLETON OR FEWER/ }
  MOV   BL,[NSIDE_]
  CMP   DL,BL                       { DL: TRUMP SHORT SIDE. }
  JNE   @K6_2
  MOV   AL,[TOTDP_]
  SUB   AL, byte [WDP_+EBX]         { TDP=TOTDP-WDP(NSIDE) }
  JMP   @K7

@K6_2:
  MOV   AL, byte [WDP_+EBX]         { TDP=WDP(NSIDE) }

@K7:                                { ********** SET P ********** }
  MOV   [TDP_],AL
  ADD   AL,[TOTHCP_]                { AL: P=TOTHCP+TDP+LPT(NSIDE)+APT(NSIDE) }
  MOV   BL,[NSIDE_]
  ADD   AL, byte [LPT_+EBX]
  CMP   byte [LPT_+EBX],0
  JG    @K7_0_1
  CMP   byte [DP_+EBX],0
  JE    @K7_0_1
  ADD   AL, byte [APT_+EBX]         { ADD APT(NSIDE) ONLY IF DP(NSIDE)>0 AND LPT(NSIDE)=0 }

@K7_0_1:
  CMP   byte [D4333_+EBX],0
  JNE   @K7_0_2
  CMP   [TSUIT_],1
  JG    @K7_0_3

@K7_0_2:
  SUB   AL,[ADDHCP_]                { P=P-ADDHCP IF D4333(NSIDE)=1 OR TSUIT=<1 }
  JNS   @K7_0_3
  XOR   AL,AL

@K7_0_3:
  MOV   BL,[TSUIT_]
  CMP   byte [TOTLEN_+EBX],8        { 7-CARD FIT ? }
  JGE   @K7_1
  DEC   AL                          { P=P-1+NOTCHNG-3*(7-TOTLEN) }
  CMP   [NOTCHNG_],0
  JE    @K7_0_4
  MOV   BL,[TSUIT_]
  SHL   BX,2
  ADD   BL,[NSIDE_]
  CMP   byte [LEN_+EBX],4           { REAL SUIT ? }
  JL    @K7_0_4
  ADD   AL,[NOTCHNG_]

@K7_0_4:
  MOV   BL,[TSUIT_]
  ADD   AL, byte [TOTLEN_+EBX]
  ADD   AL, byte [TOTLEN_+EBX]
  ADD   AL, byte [TOTLEN_+EBX]
  SUB   AL,21

  MOV   BL,[TSUIT_]
  SHL   BX,2
  ADD   BL,[NSIDE_]
  CMP   byte [LEN_+EBX],3
  JG    @K7_1
  MOV   BL,[NSIDE_]
  SUB   AL, byte [LPT_+EBX]         { P=P-LPT(NSIDE) IF 0-3 TRUMPS }

@K7_1:
  XOR   BX,BX
  MOV   BL,[TSUIT_]
  SHL   BX,2
  MOV   SI,BX
  MOV   BL,[PSIDE_]
  MOV   AH, byte [ESI+EBX+BSUITMN_]
  CMP   AH,0                        { BSUITMN(PSIDE,TSUIT)=0 ? }
  JNE   @K7_1_2

  CMP   BL,[OVSIDE_]                { ASSUME 3+CARD MAJOR OR 2+CARD MINOR }
  JNE   @K7_1_3                     { IF PARTNER'S TAKEOUT DOUBLE }
  CMP   [OVTKOUT_],1
  JNE   @K7_1_3
  CMP   byte [EBX+BSUITMN_],4       { DOUBLER BIDS HIS SUIT ? }
  JG    @K7_1_3
  CMP   byte [EBX+BSUITMN_+4],4
  JG    @K7_1_3
  CMP   byte [EBX+BSUITMN_+8],4
  JG    @K7_1_3
  CMP   byte [EBX+BSUITMN_+12],4
  JG    @K7_1_3
  CMP   [TSUIT_],2
  JL    @K7_1_1
  MOV   AH,3
  JMP   @K7_1_2

@K7_1_1:
  MOV   AH,2

@K7_1_2:
  MOV   BL,[NSIDE_]
  ADD   AH, byte [ESI+EBX+LEN_]
  CMP   AH,6                        { BSUITMN(PSIDE,TSUIT)+LEN(NSIDE,TSUIT)>6? }
  JG    @K7_1_5
  JMP   @K7_1_4

@K7_1_3:
  MOV   BL,[NSIDE_]
  CMP   byte [EBX+BTPMN_],0         { BTPMN(NSIDE)=0 ? }
  JNE   @K7_1_5
  MOV   BL,[NSIDE_]
  CMP   byte [ESI+EBX+LEN_],5
  JG    @K7_1_5
  JL    @K7_1_4                     { LEN(NSIDE,TSUIT)<=4 ? }
  CMP   [LLEVEL_],2                 { LEN(NSIDE,TSUIT)=5 }
  JG    @K7_1_4
  JL    @K7_1_5
  MOV   BL,[TSUIT_]                 { 3 LEVEL? }
  CMP   [LSUIT_],BL
  JL    @K7_1_5

@K7_1_4:
  DEC   AL
  DEC   AL                          { P=P-2 }

@K7_1_5:
  XOR   BX,BX
  MOV   DL,[NSIDE_]
  XOR   DL,2
  AND   DL,2
  MOV   BL,[TSUIT_]
  SHL   BX,2
  ADD   BL,DL
  CMP   byte [BSUITMN_+EBX],1       { EXCEPTION: }
  JNE   @K7_1_5B                    { PSUITMN=1 AND BSUITMN=1 DOES NOT MEAN NOTRUMP BID }
  CMP   byte [PSUITMN_+EBX],1
  JNE   @K7_1_5B
  XOR   DH,DH
  JMP   @K7_1_5C

@K7_1_5B:
  MOV   DH, byte [BSUITMN_+EBX]

@K7_1_5C:
  INC   BX
  CMP   byte [BSUITMN_+EBX],1
  JNE   @K7_1_5D
  CMP   byte [PSUITMN_+EBX],1
  JNE   @K7_1_5D
  JMP   @K7_1_6

@K7_1_5D:
  CMP   DH, byte [BSUITMN_+EBX]
  JGE   @K7_1_6
  MOV   DH, byte [BSUITMN_+EBX]

@K7_1_6:
  CMP   DH,3                        { BID BY OPPONENT OR DOUBLED ? }
  JGE   @K7_1_7
  CMP   DH,0
  JE    @K7_2
  CMP   [LLEVEL_],3                 { BIDDABLE AT 3 LEVEL ? }
  JL    @K7_2
  JG    @K7_1_6B
  MOV   AH,[LSUIT_]
  CMP   [TSUIT_],AH
  JG    @K7_2

@K7_1_6B:
  DEC   AL                          { P=P-1 IF OPP BIDS NOTRUMP }
  JMP   @K7_2

@K7_1_7:
  SHL   DH,1
  SUB   DH,4
  SUB   AL,DH                       { P=P-2*(OPPONENT'S LENGTH)+4 }

  MOV   BL,[TSUIT_]
  CMP   byte [OPPSUIT_+EBX],1       { OPPONENT'S BID SUIT ? }
  JNE   @K7_2
  MOV   BL,[TSUIT_]
  SHL   BX,2
  ADD   BL,[NSIDE_]
  MOV   AH, byte [EBX+LEN_]
  XOR   BX,1
  ADD   AH, byte [EBX+BSUITMN_]
  CMP   AH,8                        { SURE 8+FIT ? }
  JL    @K7_1_8
  ADD   AL,2                        { P=P-2*(OPPONENT'S LENGTH)+6 }
  JMP   @K7_2                       { IF SURE 8+FIT }

@K7_1_8:
  SUB   AL,2                        { P=P-2*(OPPONENT'S LENGTH)+2 }
                                    { IF NO SURE FIT }
@K7_2:
  MOV   BL,[TSUIT_]
  SHL   BX,2
  ADD   BL,[PSIDE_]
  MOV   AH, byte [EBX+BSUITMN_]
  XOR   BX,1
  ADD   AH, byte [LEN_+EBX]
  CMP   AH,8                        { SURE FIT ? }
  JGE   @K7_5
  CMP   byte [LEN_+EBX],1
  JG    @K7_4_2
  JE    @K7_4
  SUB   AL,9                        { P=P-(9-TOAL SURE FIT) IF VOID TRUMP. }
  ADD   AL,AH
  JMP   @K7_5

@K7_4:
  SUB   AL,8                        { P=P-(8-TOAL SURE FIT) IF SINGLETON TRUMP. }
  ADD   AL,AH
  JMP   @K7_5

@K7_4_2:
  CMP   byte [LEN_+EBX],2
  JG    @K7_5
  XOR   BX,1
  CMP   byte [BSUITMN_+EBX],4
  JG    @K7_5
  DEC   AL                          { P=P-1 IF DOUBLETON TRUMP AND     }
                                    {          BSUITMN(PSIDE,TSUIT)=<4 }
@K7_5:
  CALL  asm_SHEVAL                  { SHORT SUIT EVALUATION }
  ADD   AL,[SHPT_]                  { P=P+SHPT }

  XOR   BX,BX
  MOV   BL,[NSIDE_]
  MOV   SI,BX
  MOV   BX,3

@K7_5_1:
  CMP   BL,[TSUIT_]
  JNE   @K7_5_2
  JMP   @K7_5_9

@K7_5_2:
  SHL   BX,2
  MOV   AH, byte [ESI+EBX+LEN_]
  SHR   BX,2
  CMP   AH,2                        { LEN(NSIDE,I)>=2 ? }
  JL    @K7_5_9
 {                                  / DOUBLETON OR LONGER SUIT / }
  CMP   byte [OPPSUIT_+EBX],1       { OPPONENT'S BID SUIT ? }
  JNE   @K7_5_9
  MOV   DI,BX
  SHL   DI,2
  ADD   DI,SI
  XOR   DI,2
  MOV   DL, byte [EDI+BSUITMN_]
  XOR   DI,1
  ADD   DL, byte [EDI+BSUITMN_]
  CMP   DL,5                        { AT LEAST 5-CARD IN OPPONENTS ? }
  JL    @K7_5_9

  MOV   DI,BX
  SHL   DI,2
  ADD   DI,SI
  SHL   DI,1
  MOV   DX, word [EDI+HAND_]
  TEST  DX,$F                       { FACE CARD IN THE SUIT ? }
  JZ    @K7_5_9
  TEST  DX,$E                       { Ax.. ? }
  JZ    @K7_5_9
  TEST  DX,7                        { Jx.. ? }
  JNZ   @K7_5_3
  DEC   AL                          { P=P-1 IF Jx... }
  JMP   @K7_5_9

@K7_5_3:
  CMP   AH,4                        { LEN(NSIDE,I)>=4 ? }
  JL    @K7_5_4
  DEC   AL                          { P=P-1 IF 4+CARD WITH FACE CARD }
                                    {       EXCEPTING Axxx..         }
  CMP   AH,5
  JL    @K7_5_9
  DEC   AL                          { P=P-1 IF 5+CARD WITH K OR Q }
  JMP   @K7_5_9

@K7_5_4:                            {/ LEN(NSIDE,I)=2 OR 3 /}
  TEST  DX,1                        { A IN THE SUIT ? }
  JNZ   @K7_5_9
  TEST  DX,2                        { K IN THE SUIT ? }
  JNZ   @K7_5_7
  TEST  DX,$C                       { Qx(x) OR QJ(x) ? }
  JZ    @K7_5_9
  CMP   AH,2
  JNE   @K7_5_5
  DEC   AL                          { P=P-1 IF Qx OR QJ DOUBLETON }
  TEST  DX,$8                       { Qx DOUBLETON (NO JACK) ? }
  JZ    @K7_5_9

@K7_5_5:
  SHL   BX,2
  XOR   SI,1
  MOV   DL, byte [ESI+EBX+LEN_]
  SHR   BX,2
  XOR   SI,1
  CMP   DL,3                        { LEN(PSIDE,I)>=3 ? }
  JL    @K7_5_6
  XOR   DI,2
  MOV   DX, word [EDI+HAND_]
  XOR   DI,2
  TEST  DX,3                        { A OR K IN THE SUIT OF PARTNER ? }
  JNZ   @K7_5_9

@K7_5_6:
  DEC   AL                          { P=P-1 IF Qxx OR QJ(x) AND }
  JMP   @K7_5_9                     {          NO A, K SUPPORT }

@K7_5_7:
  TEST  DX,4                        { Q IN THE SUIT ? }
  JNZ   @K7_5_9
                                    {/ LEN(NSIDE,I)=2 OR 3, Kx. OR KJx /}
  XOR   DI,2
  MOV   DX, word [EDI+HAND_]
  TEST  DX,7                        { A OR Q IN THE SUIT OF PARTNER ? }
  JNZ   @K7_5_9

  PUSH  BX
  MOV   BL,[NSIDE_]
  SHL   BX,2
  MOV   BL, byte [EBX+SIDE_+1]
  MOV   DX,BX                       { DX: LHO SIDE NO. }
  POP   BX
  MOV   DI,BX
  SHL   DI,2
  ADD   DI,DX
  CMP   byte [BSUITMN_+EDI],4       { 4+CARD IN LHO ? }
  JL    @K7_5_9
  XOR   DI,1
  CMP   byte [BSUITMN_+EDI],4       { 4+CARD IN RHO ? }
  JGE   @K7_5_7B
                                    { /LHO HAVE 4+CARD/ }
  MOV   DI,DX
  CMP   byte [BTPMN_+EDI],6         { BTPMN(LHO)>=6 ? }
  JGE   @K7_5_8
  JMP   @K7_5_9

@K7_5_7B:                           { /BOTH RHO AND LHO HAVE 4+CARD/ }
  MOV   DI,DX
  MOV   AH, byte [BTPMN_+EDI]
  XOR   DI,1
  CMP   AH, byte [BTPMN_+EDI]       { BTPMN(LHO)>BTPMN(RHO) ? }
  JG    @K7_5_8
  JMP   @K7_5_9

@K7_5_8:
  DEC   AL                          { P=P-1 IF Kx(x) OR KJ(x) AND NO A, Q SUPPORT }
                                    {          AND NEXT OPPONENT HAS 4+CARD       }
@K7_5_9:
  DEC   BX
  JS    @K7_6
  JMP   @K7_5_1

@K7_6:
  XOR   AH,AH                       { AH: 2 SUIT FIT FLAG. }
  MOV   SI,12

@K7_6_1:
  XOR   BX,BX
  MOV   BL,[NSIDE_]
  MOV   DL, byte [ESI+EBX+BSUITMN_]
  MOV   BL,[PSIDE_]
  ADD   DL, byte [ESI+EBX+BSUITMN_]
  CMP   DL,8                        { AGREED FIT ? }
  JL    @K7_6_2

  MOV   BL,[NSIDE_]
  MOV   DL, byte [ESI+EBX+LEN_]
  MOV   BL,[PSIDE_]
  ADD   DL, byte [ESI+EBX+LEN_]
  JMP   @K7_6_3

@K7_6_2:
  MOV   BL,[NSIDE_]
  MOV   DL, byte [ESI+EBX+LEN_]
  MOV   BL,[PSIDE_]
  ADD   DL, byte [ESI+EBX+BSUITMN_]

@K7_6_3:
  SUB   DL, byte [ESI+EBX+DFITFLG_]
  SUB   DL,8
  JS    @K7_6_6
  MOV   BL,[NSIDE_]
  SUB   DL, byte [EBX+D4333_]
  JS    @K7_6_4
  ADD   AL,DL                       { P=P+max(0, LEN(NSIDE,I)+????? }
                                    {    -D4333(NSIDE)-DFITFLG(PSIDE,I)-GAMMA) }
@K7_6_4:                            { ?????=LEN(PSIDE,I)                   }
  INC   AH                          {       IF BSUITMN(NSIDE,I)+BSUITMN(PSIDE,I)>=8 }
  CMP   DL,0                        {      =BSUITMN(PSIDE,I) OTHERWISE              }
  JLE   @K7_6_6
                                    { 9+ FIT }
  MOV   BL,[NSIDE_]
  CMP   byte [ESI+EBX+LEN_],2
  JL    @K7_6_5
  MOV   BL,[PSIDE_]
  CMP   byte [ESI+EBX+BSUITMN_],2
  JL    @K7_6_5
  JMP   @K7_6_6

@K7_6_5:
  DEC   AL                           { GAMMA=8 IF BOTH SIDE HAS 2+ }
                                     {      =9 OTHERSIDE           }
@K7_6_6:
  SUB   SI,4
  JNS   @K7_6_1

  CMP   AH,2
  JL    @K7_7
  INC   AL                          { P=P+1 IF 2 SUIT FIT }


@K7_7:
  XOR   BX,BX
  MOV   BL,[TSUIT_]
  SHL   BX,2
  MOV   SI,BX
  MOV   BL,[NSIDE_]
  MOV   DH, byte [ESI+EBX+LEN_]     { DH: LENGTH OF TRUMP IN NSIDE. }
  MOV   BL,[PSIDE_]
  MOV   DL, byte [ESI+EBX+BSUITMN_] { DL: BSUITMN(PSIDE,TSUIT) }
  CMP   DL,3
  JGE   @K7_7_2

  CMP   BL,[OVSIDE_]                { ASSUME 3+CARD MAJOR OR 2+CARD MINOR }
  JNE   @K7_7_2                     { IF PARTNER'S TAKEOUT DOUBLE }
  CMP   [OVTKOUT_],1
  JNE   @K7_7_2
  CMP   byte [EBX+BSUITMN_],4       { DOUBLER BIDS HIS SUIT ? }
  JG    @K7_7_2
  CMP   byte [EBX+BSUITMN_+4],4
  JG    @K7_7_2
  CMP   byte [EBX+BSUITMN_+8],4
  JG    @K7_7_2
  CMP   byte [EBX+BSUITMN_+12],4
  JG    @K7_7_2
  CMP   [TSUIT_],2
  JL    @K7_7_1
  MOV   DL,3
  JMP   @K7_7_1B

@K7_7_1:
  MOV   DL,2

@K7_7_1B:
  MOV   AH,DH
  ADD   AH,DL                       { AH=ESTIMATED FIT CARD NUMBER WITH TAKEOUT DOUBLER}
  SUB   AH,8
  JS    @K7_7_2
  ADD   AL,AH                       { P=P+AH-8 :@ADD TRUMP FIT POINT }

@K7_7_2:
  ADD   DH,DL
  SUB   DH, byte [ESI+EBX+DFITFLG_] { SUB DFITFLG(PSIDE,TSUIT) }
  CMP   DH,7                        { AT LEAST 8-CARD FIT ? }
  JG    @K7_10
  JL    @K7_7_3
                                    { /*** 7-CARD FIT EXCEPTION ***/ }
                                    { IF OPP HAS 9-CARD FIT, BID AGGRESSIVELY }
  MOV   BL,[NSIDE_]
  MOV   DH, byte [ESI+EBX+LEN_]
  CMP   DH,4                        { NSIDE HAS 4 OR MORE TRUMP ? }
  JL    @K7_7_3
  XOR   BL,1
  ADD   DH, byte [ESI+EBX+BSUITMX_]
  CMP   DH,9                        { 9-CARD FIT IS POSSIBLE ? }
  JL    @K7_7_3
  SUB   DH, byte [ESI+EBX+BSUITMX_]
  ADD   DH, byte [ESI+EBX+LEN_]
  CMP   DH,8                        { 8-CARD OR MORE FIT ? }
  JL    @K7_7_3
  MOV   AH,3

@K7_7_2B:
  CMP   AH,[TSUIT_]
  JE    @K7_7_2D
  MOV   BL,AH
  SHL   BL,2
  ADD   BL,[NSIDE_]
  XOR   BL,2
  MOV   DH, byte [EBX+BSUITMN_]
  XOR   BL,1
  ADD   DH, byte [EBX+BSUITMN_]
  CMP   DH,9                        { OPPONENTS HAVE 9-CARD FIT ? }
  JL    @K7_7_2D
  MOV   BL,AH
  SHL   BL,2
  ADD   BL,[NSIDE_]
  ADD   DH, byte [EBX+LEN_]
  CMP   DH,11
  JL    @K7_7_2D                     { PAFTNER HAS AT MOST 2-CARD ? }
  JMP   @K7_10

@K7_7_2D:
  DEC   AH
  JNS   @K7_7_2B
                                    { /*** END OF 7-CARD FIT EXCEPTION ***/ }
@K7_7_3:
  MOV   AH,[LSUIT_]
  CMP   [TSUIT_],AH
  JGE   @K7_7_4
  MOV   AH,[LLEVEL_]
  INC   AH                          { AH: Minimum BID LEVEL }
  JMP   @K7_7_6

@K7_7_4:
  MOV   AH,[LLEVEL_]

@K7_7_6:
  CMP   DL,1
  JLE   @K7_7_8
  XOR   DL,DL                       { GAMMA=0 IF BSUITMN(PSIDE,TSUIT)>1 }
  JMP   @K7_8_0C

@K7_7_8:
  CMP   AH,3
  JG    @K7_8_0B
  JE    @K7_8_0A
  MOV   BL,[NSIDE_]
  MOV   DH, byte [ESI+EBX+LEN_]
  CMP   DH, byte [ESI+EBX+BSUITMN_]
  JLE   @K7_8_0B
  XOR   DL,DL                       { GAMMA=0 IF Minimum BID LEVEL=<2  AND             }
  JMP   @K7_8_0C                    {            LEN(NSIDE,TSUIT)>BSUITMN(NSIDE,TSUIT) }

@K7_8_0A:
  MOV   BL,[NSIDE_]
  MOV   DH, byte [ESI+EBX+LEN_]
  CMP   DH,7
  JL    @K7_8_0B
  CMP   DH, byte [ESI+EBX+BSUITMN_]
  JLE   @K7_8_0B
  XOR   DL,DL                       { GAMMA=0 IF Minimum BID LEVEL=<3  AND             }
  JMP   @K7_8_0C                    {            LEN(NSIDE,TSUIT)>=7   AND             }
                                    {            LEN(NSIDE,TSUIT)>BSUITMN(NSIDE,TSUIT) }

@K7_8_0B:
  MOV   DL,1                        { GAMMA=1 OTHERWISE                                }

@K7_8_0C:                           { DL: REDUC=ALPHA-BETA-F+G+GAMMA-NOTCHNG }
  XOR   BX,BX
  MOV   BL,[NSIDE_]
  MOV   DH, byte [ESI+EBX+LEN_]
  MOV   BL,[PSIDE_]
  ADD   DH, byte [ESI+EBX+BSUITMN_]
  CMP   DH,8                        { F=1 IF LEN(NSIDE,TSUIT)+BSUITMN(PSIDE,TSUIT)>=8 }
  JL    @K7_8_0D
  DEC   DL
  JMP   @K7_8_0E

@K7_8_0D:
  XOR   BX,BX
  MOV   BL,[TSUIT_]
  CMP   byte [EBX+TOTLEN_],9        { F=1 IF DFITFLG=1 OR 9+CARD IN TRUMP }
  JL    @K7_8_0E
  DEC   DL

@K7_8_0E:
  XOR   BX,BX
  MOV   BL,[TSUIT_]
  SHL   BX,2
  ADD   BL,[PSIDE_]
  MOV   DH, byte [EBX+BSUITMN_]
  CMP   DH,3
  JL    @K7_8_0F
  XOR   BL,1
  ADD   DH, byte [EBX+LEN_]
  CMP   DH,6
  JG    @K7_8_0F
  INC   DL                          { G=1 IF BSUITMN(PSIDE,TSUIT)>=3 AND }
                                    { LEN(NSIDE,TSUIT)+BSUITMN(PSIDE,TSUIT)=<6 }

@K7_8_0F:
  CMP   AL,24
  JG    @K7_8_1
  CMP   AH,3
  JG    @K7_8_1
                                    { / P=<24 AND BID LEVEL=<3 / }
  MOV   CL,1
  CMP   [NSIDE_],1
  JLE   @K7_8_0G
  MOV   CL,2                        { CL: 1=NS SIDE, 2=EW SIDE }

@K7_8_0G:
  TEST  [VUL_],CL                   { BID SIDE IS NON-VUL ? }
  JNZ   @K7_8_0H
  XOR   BX,BX
  MOV   BL,[PSIDE_]
  CMP   byte [EBX+BTPMN_],3         { ALPHA=0 IF BTPMN(PSIDE)<=3 AND NON-VUL }
  JLE   @K7_8_5

@K7_8_0H:
  XOR   BX,BX
  MOV   BL,[TSUIT_]
  CMP   byte [EBX+TOTLEN_],8        { 8+CARD IN TRUMP ? }
  JL    @K7_8_0M
  MOV   BL,[TSUIT_]
  SHL   BX,2
  ADD   BL,[NSIDE_]
  CMP   byte [EBX+LEN_],5           { 5+CARD NEW SUIT ? }
  JL    @K7_8_0M
  CMP   byte [EBX+BSUITMN_],2
  JG    @K7_8_0M
  MOV   BL,[NSIDE_]
  CMP   BL,[OVSIDE_]                { TAKEOUT DOUBLER?  }
  JNE   @K7_8_5
  CMP   [OVTKOUT_],1
  JNE   @K7_8_5                     { ALPHA=0 IF 8+FIT AND 5+CARD NEW SUIT }

@K7_8_0M:
  INC   DL                          { ALPHA=1 IF P=<24 AND BID LEVEL=<3 }
  JMP   @K7_8_5

@K7_8_1:
  CMP   AL,31
  JG    @K7_8_2
  CMP   AH,5
  JG    @K7_8_2
                                    { / P=<31 AND BID LEVEL=<5 / }
  MOV   CL,1
  CMP   [NSIDE_],1
  JLE   @K7_8_1B
  MOV   CL,2                        { CL: 1=NS SIDE, 2=EW SIDE }

@K7_8_1B:
  TEST  [VUL_],CL                   { BID SIDE IS VUL ? }
  JZ    @K7_8_1E
  CMP   AL,25
  JL    @K7_8_1E
  CMP   AL,27
  JG    @K7_8_1E                    { 25=<P=<27 ? }
  XOR   BX,BX
  MOV   BL,[TSUIT_]
  SHL   BX,2
  ADD   BL,[NSIDE_]
  MOV   DH, byte [EBX+LEN_]
  XOR   BX,1
  ADD   DH, byte [EBX+BSUITMN_]
  CMP   DH,8                        { LEN(NSIDE,TSUIT)+BSUITMN(PSIDE,TSUIT)>=8 ? }
  JL    @K7_8_1E
  ADD   DL,1                        { ALPHA=1 IF VUL & 25=<P=<28 & }
  JMP   @K7_8_5                     { LEN(NSIDE,TSUIT)+BSUITMN(PSIDE,TSUIT)>=8 }

@K7_8_1E:
  ADD   DL,2                        { ALPHA=2 OTHERWISE (P=<31 AND BID LEVEL=<5) }
  JMP   @K7_8_5

@K7_8_2:
  CMP   AL,35
  JG    @K7_8_3
  CMP   AH,6
  JG    @K7_8_3
  ADD   DL,3                        { ALPHA=3 IF P=<35 AND BID LEVEL=<6 }
  JMP   @K7_8_5

@K7_8_3:
  ADD   DL,4                        { ALPHA=4 IF OTHERWISE }

@K7_8_5:
  XOR   BX,BX
  MOV   BL,[TSUIT_]
  SHL   BX,2
  ADD   BL,[NSIDE_]
  CMP   byte [STRG_+EBX],0          { STRG(NSIDE)=0 ? }
  JNE   @K7_8_5B
  XOR   BX,1
  CMP   byte [STRG_+EBX],5          { STRG(PSIDE)<5 ? }
  JL    @K7_8_5F
  XOR   BX,1

@K7_8_5B:
  CMP   byte [LEN_+EBX],5           { 5-CARD NEW SUIT ? }
  JNE   @K7_8_5D
  CMP   byte [STRG_+EBX],2          { STRG(NSIDE)=<2 ? }
  JG    @K7_8_5D
  XOR   BX,1
  CMP   byte [BSUITMN_+EBX],0
  JE    @K7_8_5F

@K7_8_5D:
  CMP   byte [LEN_+EBX],4           { REBID 4-CARD SUIT ? }
  JG    @K7_8_6
  CMP   byte [BSUITMN_+EBX],4
  JL    @K7_8_6
  XOR   BX,1
  MOV   AH, byte [BSUITMN_+EBX]
  XOR   BX,1
  CMP   AH,3                        { NO SUPPORT ? }
  JGE   @K7_8_6

@K7_8_5F:
  INC   DL                          { BETA=-1 IF STRG=0 OR 4-CARD REBID WITHOUT SUPPORT }
  JMP   @K7_8_9

@K7_8_6:
  XOR   BX,1
  MOV   AH, byte [BSUITMN_+EBX]
  XOR   BX,1
  CMP   AH,5                        { BETA=1 IF PARTNER GURANTEES 5-CARD AND GOOD 2-CARD SUPPORT }
  JL    @K7_8_6D                    {        0R PARTNER GURANTEES 6-CARD AND A, K, OR Q SUPPORT  }
  JE    @K7_8_6B
  CMP   byte [LEN_+EBX],1
  JL    @K7_8_6D
  SHL   BX,1
  MOV   CX, word [HAND_+EBX]
  SHR   BX,1
  TEST  CX,7
  JZ    @K7_8_6D
  DEC   DL
  JMP   @K7_8_9

@K7_8_6B:
  CMP   byte [LEN_+EBX],2
  JL    @K7_8_6D
  CMP   byte [STRG_+EBX],1
  JL    @K7_8_6D
  DEC   DL
  JMP   @K7_8_9

@K7_8_6D:
  CMP   byte [LEN_+EBX],7
  JL    @K7_8_7
  CMP   byte [STRG_+EBX],3
  JL    @K7_8_9
  DEC   DL                          { BETA=1 IF 7-CARD AND STRG=3 }
  CMP   byte [STRG_+EBX],4
  JL    @K7_8_9
  DEC   DL                          { BETA=2 IF 7-CARD AND STRG=4 }
  CMP   byte [STRG_+EBX],5
  JL    @K7_8_9
  DEC   DL                          { BETA=3 IF 7-CARD AND STRG>=5 }
  CMP   byte [STRG_+EBX],6
  JL    @K7_8_9
  DEC   DL
  DEC   DL                          { BETA=5 IF 7-CARD AND STRG=6 }
  JMP   @K7_8_9

@K7_8_7:
  CMP   byte [LEN_+EBX],6
  JL    @K7_8_8
  CMP   byte [STRG_+EBX],4
  JL    @K7_8_9
  DEC   DL                          { BETA=1 IF 6-CARD AND STRG=4 }
  CMP   byte [STRG_+EBX],5
  JL    @K7_8_9
  DEC   DL                          { BETA=2 IF 6-CARD AND STRG=5 }
  CMP   byte [STRG_+EBX],6
  JL    @K7_8_9
  DEC   DL                          { BETA=3 IF 6-CARD AND STRG=6 }
  JMP   @K7_8_9

@K7_8_8:
  CMP   byte [LEN_+EBX],5
  JL    @K7_8_9
  XOR   BX,1
  CMP   byte [BSUITMN_+EBX],2
  JGE   @K7_8_8C
  XOR   BX,1
  CMP   byte [STRG_+EBX],6
  JL    @K7_8_9
  DEC   DL                          { BETA=1 IF 5-CARD AND STRG=6 }
  JMP   @K7_8_9

@K7_8_8C:
  XOR   BX,1
  CMP   byte [STRG_+EBX],5
  JL    @K7_8_9
  DEC   DL                          { BETA=1 IF 5-CARD AND 2-CARD SURE SUPPORT AND STRG=5 }

@K7_8_9:
  SUB   DL,[NOTCHNG_]
  CMP   DL,0                        { REDUC>0 }
  JLE   @K7_10
  SUB   AL,DL                       { P=P-REDUC IF REDUC>0 }

@K7_10:
(*      Deleted at 2008/11/10
  XOR   BX,BX
  MOV   BL,[TSUIT_]
  MOV   DL,byte [EBX+TOTSTRG_]
  SHL   BX,1
  SHL   BX,1
  ADD   BL,[PSIDE_]
  CMP   byte [EBX+BSUITMN_],1     { BSUITMN(PSIDE,TSUIT)>1 ? }
  JG    @K7_11
  CMP   byte [EBX+STRG_],0        { STRG(PSIDE,TSUIT)=0 ? }
  JE    @K7_12
  CMP   DL,0
  JLE   @K7_12
  DEC   DL
  JMP   @K7_12

@K7_11:
  MOV   AH, byte [EBX+BSUITMN_]
  XOR   BX,1
  ADD   AH, byte [EBX+LEN_]
  CMP   AH,10                     { LEN(NSIDE,TSUIT)+BSUITMN(PSIDE,TSUIT)>=10 ? }
  JL    @K7_12
  INC   DL

@K7_12:
  CMP   DL,5
  JG    @K7_15
  JE    @K7_14
  CMP   DL,4
  JE    @K7_13
  DEC   AL                          { P=P-1 IF TOTSTRG(TSUIT)=<3 }

@K7_13:
  CMP   AL,30
  JL    @K7_14
  DEC   AL                          { P=P-1 IF TOTSTRG(TSUIT)=<4 AND P>=30 }

@K7_14:
  CMP   AL,35
  JL    @K7_15
  DEC   AL                          { P=P-1 IF TOTSTRG(TSUIT)=<5 AND P>=35 }

@K7_15:
  MOV   DL, byte [TOTCTN_]
  ADD   DL, byte [TOTCTN_+1]
  ADD   DL, byte [TOTCTN_+2]
  ADD   DL, byte [TOTCTN_+3]
  CMP   AL,30
  JL    @K7_16
  CMP   DL,9
  JG    @K7_18
  DEC   AL                          { P=P-1 IF TOTCTN(all)=<9 AND P>=30 }
  JMP   @K7_17

@K7_16:
  CMP   AL,28
  JL    @K7_17
  CMP   DL,8
  JG    @K7_18
  DEC   AL                          { P=P-1 IF TOTCTN(all)=<8 AND P>=28 }

@K7_17:
  CMP   AL,25
  JL    @K7_18
  CMP   DL,6
  JG    @K7_18
  DEC   AL                          { P=P-1 IF TOTCTN(all)=<6 AND P>=25 }

@K7_18:
  CMP   AL,35
  JL    @K7_19
  CMP   [TOTHCP_],26
  JG    @K8
  DEC   AL                          { P=P-1 IF TOTHCP=<26 AND P>=35 }
  JMP   @K8

@K7_19:
  CMP   AL,30
  JL    @K8
  CMP   [TOTHCP_],24
  JG    @K8
  DEC   AL                          { P=P-1 IF TOTHCP=<24 AND P>=30 }
*)
@K8:
  MOV   DL,[LSIDE_]
  MOV   DH,[NSIDE_]
  SHR   DL,1
  SHR   DH,1
  CMP   DL,DH                       { OPPONENT BID 5 LEVEL ? }
  JE    @K8_0
  CMP   [LLEVEL_],5
  JNE   @K8_0
  CMP   AL,28                       { NEED 29 POINTS TO BID 5 OVER OPPS' 5 }
  JNE   @K8_0
  DEC   AL

@K8_0:

  MOV   BX,7                        { BX: I }

@K8_1:
  CMP   AL, byte [LEVTBL1_+EBX]     { P>=LEVTBL1(I) ? }
  JGE   @K8_2
  DEC   BX
  JNS   @K8_1
  XOR   BX,BX

@K8_2:
  MOV   [ML_],BL                    { ML=I  IF LEVTBL1(I)=<P<LEVTBL1(I+1) }
  CMP   BL,0
  JG    @K8_4
 {                                 /ML=0/ }
  MOV   AH, byte [LEVTBL1_+1]
  SUB   AH,3
  CMP   AL,AH
  JGE   @K8_4                       { ML=0  IF P>=LEVTBL1(1)-3 }
  MOV   [ML_],$FF
  SUB   AH,3
  CMP   AL,AH
  JGE   @K8_4                       { ML=-1 IF P>=LEVTBL1(1)-6 }
  MOV   [ML_],$FE                   { ML=-2 IF P<LEVTBL1(1)-6 }

@K8_4:
  CMP   AL,0
  JGE   @K8_5
  XOR   AL,AL

@K8_5:
  MOV   [P_],AL
  MOV   [MLPLUS_],0                 { MLPLUS=0 }
  XOR   BX,BX
  MOV   BL,[TSUIT_]
  SHL   BX,2
  ADD   BL,[NSIDE_]
  MOV   DL, byte [EBX+LEN_]
  XOR   BX,1
  ADD   DL, byte [EBX+LEN_]
  CMP   DL,9                        { 9+ FIT ? }
  JL    @K8_6
  MOV   BL,[ML_]
  CMP   BL,0
  JL    @K9
  CMP   BL,7
  JE    @K9
  INC   BX
  INC   AL
  CMP   AL, byte [LEVTBL1_+EBX]
  JNE   @K8_7
  MOV   [MLPLUS_],1                 { MLPLUS=1 IF P+1=LEVTBL1(I+1) AND 9+FIT }
  JMP   @K9

@K8_6:
  MOV   BL,[TSUIT_]
  SHL   BX,2
  ADD   BL,[NSIDE_]
  MOV   DL, byte [EBX+LEN_]
  XOR   BX,1
  ADD   DL, byte [EBX+BSUITMN_]
  CMP   DL,8                        { SURE 8+ FIT ? }
  JL    @K9
  MOV   CL,1
  CMP   [NSIDE_],1
  JLE   @K8_6_2
  MOV   CL,2                        { CL: 1=NS SIDE, 2=EW SIDE }

@K8_6_2:
  TEST  [VUL_],CL                   { BID SIDE IS VUL ? }
  JZ    @K9
  CMP   [LLEVEL_],2                 { BIDDABLE AT 2 LEVEL ? }
  JL    @K8_6_4
  JG    @K9
  MOV   BL,[TSUIT_]
  CMP   BL,[LSUIT_]
  JLE   @K9

@K8_6_4:
  MOV   BL,[ML_]
  CMP   BL,1                        { ML=1 ? }
  JNE   @K9
  INC   BX
  INC   AL
  CMP   AL, byte [LEVTBL1_+EBX]
  JNE   @K9
  MOV   [MLPLUS_],1                 { MLPLUS=1 IF P+1=LEVTBL1(I+1) AND SURE 8+FIT }
  JMP   @K9                         {          AND BIDDABLE AT 2 LEVEL AND ML=1 AND VUL }

@K8_7:
  MOV   BL,[TSUIT_]
  SHL   BX,2
  ADD   BL,[NSIDE_]
  MOV   DL, byte [EBX+LEN_]
  XOR   BX,1
  ADD   DL, byte [EBX+BSUITMN_]
  CMP   DL,9                        { SURE 9+ FIT ? }
  JL    @K9
  MOV   CL,1
  CMP   [NSIDE_],1
  JLE   @K8_8
  MOV   CL,2                        { CL: 1=NS SIDE, 2=EW SIDE }

@K8_8:
  TEST  [VUL_],CL                   { BID SIDE IS VUL ? }
  JZ    @K9
  CMP   [LLEVEL_],3                 { BIDDABLE AT 3 LEVEL ? }
  JL    @K8_9
  JG    @K9
  MOV   BL,[TSUIT_]
  CMP   BL,[LSUIT_]
  JLE   @K9

@K8_9:
  MOV   BL,[ML_]
  CMP   BL,0                        { ML=1 OR 2 ? }
  JLE   @K9
  CMP   BL,3
  JGE   @K9
  INC   BX
  INC   AL
  CMP   AL, byte [LEVTBL1_+EBX]
  JNE   @K9
  MOV   [MLPLUS_],1                 { MLPLUS=1 IF P+2=LEVTBL1(I+1) }

{         ****** ADJUST ML BY DOUBLE DUMMY CALCURATION ****** }

@K9:
  CMP   [ML_],0                     { ML>=0 ? }
  JL    @L1

  CALL  asm_BSIMULAT

  CMP   [TSUIT_],3                  { TSUIT=<3 AND ML=<0 ? }
  JG    @K9_2
  CMP   [ML_],0
  JG    @K9_2
  CMP   [BWIN_],8                   { BWIN>=8 ? }
  JL    @K9_2
  MOV   [ML_],2                     { ML=2 }
  MOV   [MLPLUS_],0                 { MLPLUS=0 }
  MOV   [MLINC_],1                  { MLINC=1 }
  JMP   @L1

@K9_2:
  MOV   AL,[BWIN_]
  SUB   AL,6
  CMP   AL,[ML_]                    { BWIN-6>ML ? }
  JL    @K9_4
  JG    @K9_2_4
  CMP   [TSUIT_],2
  JL    @K9_2_2
  CMP   [TSUIT_],4
  JE    @K9_2_2
  CMP   [ML_],5
  JE    @L1

@K9_2_2:
  MOV   [MLINC_],1                  { MLINC=1 IF BWIN-6=ML }
  JMP   @L1                         { AND NOT (ML=5) AND (TSUIT=MAJOR) }

@K9_2_4:                            { / BWIN-6>ML / }
  MOV   [MLINC_],1                  { MLINC=1 }
  CMP   [TSUIT_],4
  JNE   @K9_3
  CMP   [ML_],3
  JNE   @K9_3
  CMP   [P_],31
  JL    @L1
  CMP   [BWIN_],12                  { 12+ TRICK ? }
  JL    @L1
  MOV   [ML_],6                     { ML=6 }
  MOV   [MLPLUS_],0                 { MLPLUS=0 }
  JMP   @L1

@K9_3:
  CMP   [TSUIT_],4
  JE    @K9_3_2
  XOR   BX,BX
  MOV   BL,[TSUIT_]
  SHL   BX,2
  ADD   BL,[NSIDE_]
  MOV   DL, byte [EBX+LEN_]
  CMP   DL,7                        { 7+CARD ? }
  JL    @K9_3_0E
  XOR   BX,1
  CMP   byte [EBX+BSUITMN_],0
  JG    @K9_3_5
  CMP   byte [EBX+LEN_],3           { BSUITMN(PSIDE,TSUIT)=0 AND }
  JL    @K9_3_5                     { LEN(PSIDE,TSUIT)>=3 ? }
  MOV   AL,[BWIN_]
  SUB   AL,7
  CMP   AL,[ML_]                    { BWIN-6=ML+1 ? }
  JG    @K9_3_5
  JMP   @L1

@K9_3_0E:
  XOR   BX,1
  ADD   DL, byte [EBX+BSUITMN_]
                                    { EXCEPTIONAL CASE }
  CMP   byte [EBX+BSUITMN_],2       { HOPE 3-CARD SUPPORT IF PARTNER GUARANTEES BALANCED HAND }
  JNE   @K9_3_1
  MOV   BL,[PSIDE_]
  CMP   byte [EBX+BDPMX_],0
  JNE   @K9_3_1
  INC   DL

@K9_3_1:
  CMP   DL,8                        { SURE 8+ FIT ? }
  JGE   @K9_3_5
  XOR   BX,BX
  MOV   BL,[TSUIT_]
  SHL   BX,2
  ADD   BL,[NSIDE_]
  MOV   DL, byte [EBX+LEN_]
  XOR   BX,1
  ADD   DL, byte [EBX+LEN_]
  CMP   DL,7                        { 7 OR LESS FIT ? }
  JLE   @K9_3_5
  MOV   DL, byte [EBX+BSUITMN_]     { 7 OR LESS GUARANTEED FIT AND NO EXTRA CARD ? }
  INC   DL
  CMP   byte [EBX+LEN_],DL
  JL    @K9_3_5
  JG    @L1
  MOV   BL,[PSIDE_]
  MOV   DL, byte [EBX+BTPMN_]
  CMP   byte [EBX+TP_],DL           { ASSUME EXTRA TP ? }
  JG    @L1
  JMP   @K9_3_5

@K9_3_2:                            { NOTRUMP CASE }
  CMP   [BWIN_],9                   { 9+WINNER ? }
  JL    @K9_3_5
  CMP   [ML_],1                     { ML=1 AND P>=22 }
  JNE   @K9_3_5
  CMP   [P_],22
  JL    @K9_3_5
  XOR   BX,BX                       { 6+CARD SUIT ? }
  MOV   BL,[NSIDE_]
  CMP   byte [EBX+LEN_],6
  JGE   @K9_3_4
  CMP   byte [EBX+LEN_+4],6
  JGE   @K9_3_4
  CMP   byte [EBX+LEN_+8],6
  JGE   @K9_3_4
  CMP   byte [EBX+LEN_+12],6
  JGE   @K9_3_4
  MOV   BL,[PSIDE_]
  CMP   byte [EBX+BSUITMN_],6
  JGE   @K9_3_4
  CMP   byte [EBX+BSUITMN_+4],6
  JGE   @K9_3_4
  CMP   byte [EBX+BSUITMN_+8],6
  JGE   @K9_3_4
  CMP   byte [EBX+BSUITMN_+12],6
  JGE   @K9_3_4
  JMP   @K9_3_5

@K9_3_4:
  INC   [ML_]                       { ML=ML+1 }

@K9_3_5:
  INC   [ML_]                       { ML=ML+1 }
  MOV   [MLPLUS_],0                 { MLPLUS=0 }
  JMP   @L1

@K9_4:                              { / BWIN-6<ML / }
  MOV   AL,7
  SUB   AL,[BLOSE_]
  CMP   AL,[ML_]                    { 7-BLOSE<ML ? }
  JGE   @L1

  CMP   [TSUIT_],4
  JNE   @K9_5
  CMP   [ML_],3
  JNE   @K9_5
  XOR   BX,BX
  MOV   BL,[NSIDE_]
  MOV   AL, byte [EBX+HCP_S_]
  MOV   BL,[PSIDE_]
  ADD   AL, byte [EBX+BHCPMN_]
  CMP   AL,25                       { HCP_S(NSIDE)+BHCPMN(PSIDE)>=25 ? }
  JGE   @K9_4_2

  CMP   [LSUIT_],4
  JNE   @K9_5
  CMP   [LLEVEL_],3
  JNE   @K9_5
  MOV   AH,[LSIDE_]
  CMP   AH,[PSIDE_]                 { PARTNER BIDS 3NT ? }
  JNE   @K9_5
  CMP   [DBL_],1
  JE    @K9_5

@K9_4_2:
  MOV   BL,[NSIDE_]                 { DP(NSIDE)=<2 AND DP(PSIDE)=<2 ? }
  CMP   byte [EBX+DP_],3
  JGE   @K9_5
  MOV   BL,[PSIDE_]
  CMP   byte [EBX+DP_],3
  JGE   @K9_5
  JMP   @L1

@K9_5:
  CMP   [ML_],7                     { TRY 5NT IF ML=7 AND BLOSE=1 }
  JNE   @K9_6
  CMP   [BLOSE_],1
  JNE   @K9_8
  JMP   @L1

@K9_6:
  CMP   [ML_],6                     { TRY 4NT IF ML=6 AND BLOSE=2 }
  JNE   @K9_8
  CMP   [BLOSE_],2
  JNE   @K9_8
  JMP   @L1

@K9_8:
  DEC   [ML_]                       { ML=ML-1 }
  MOV   [MLINC_],$FF                { MLINC=-1 }
  MOV   [MLPLUS_],0
  MOV   AL,7
  SUB   AL,[BLOSE_]
  CMP   AL,[ML_]                    { 7-BLOSE=ML-1 ? }
  JNE   @K9_9
  MOV   [MLPLUS_],1                 { MLPLUS=1 }

@K9_9:
  CMP   [TSUIT_],4
  JNE   @L1
  CMP   [ML_],5
  JNE   @L1
  MOV   [ML_],3                     { ML=3 IF NOTRUMP AND ML=5 }

 {         ****** CHECK CONTROL ****** }

@L1:
  CMP   [NOTCHNG_],1                 { ML=ML-1 IF ML>=4 AND 4-CARD NEW SUIT AND NOTCHNG=1 }
  JNE   @L1_1
  CMP   [ML_],4
  JL    @L1_1
  XOR   BX,BX
  MOV   BL,[TSUIT_]
  SHL   BX,2
  ADD   BL,[NSIDE_]
  CMP   byte [EBX+LEN_],4
  JNE   @L1_1
  XOR   BX,1
  CMP   byte [EBX+BSUITMN_],0
  JNE   @L1_1
  DEC   [ML_]

@L1_1:
  XOR   BX,BX
  MOV   BL,[PSIDE_]
  CMP   byte [EBX+ARTIF5_],2        { RESPONSE TO KING ASKING HAS BEEN DONE ? }
  JE    @L1_2
  MOV   BL,[NSIDE_]
  CMP   byte [EBX+ARTIF5_],2        { RESPONSE TO KING ASKING HAS BEEN DONE ? }
  JE    @L1_2
  CMP   [FQRESP_],2                 { YES TO TRUMP QUEEN ASKING ? }
  JE    @L1_2
  CMP   [LLEVEL_],6                 { LLEVEL>6 ? }
  JG    @L1_2
  MOV   AL, byte [HCP_+EBX]
  MOV   BL,[PSIDE_]
  ADD   AL, byte [BHCPMN_+EBX]
  CMP   AL,36                       { HCP(NSIDE)+HCPMN(PSIDE)>=36 ? }
  JGE   @L1_2

{ *** SUIT LOOP *** / 1ST ROUND CONTROL IN ALL SUIT ? / }

  MOV   SI,3                        { SI: SUIT NO. }

@L1_1_1:
  MOV   BX,SI
  SHL   BX,2
  ADD   BL,[NSIDE_]
  CMP   [TSUIT_],4                  { NOTRUMP ? }
  JE    @L1_1_2
  CMP   byte [LEN_+EBX],0           { VOID ? }
  JE    @L1_1_3

@L1_1_2:
  SHL   BX,1
  TEST  word [HAND_+EBX],1          { ACE ? }
  JZ    @L1_1_4

@L1_1_3:
  DEC   SI
  JNS   @L1_1_1
  JMP   @L1_2
                                    { USUALLY PASS OVER PARTNER'S SMALL SLAM BID }
                                    { EXCEPTION 1: TP[NSIDE]>=BTPMN[NSIDE]+5 AND }
                                    {              HCP[NSIDE]>=BHCPMN[NSIDE]+5   }
                                    {              +(BTPMN[NSIDE]-BHCPMN[NSIDE])/2 }
                                    { EXCEPTION 2: 4NT-p-6x (VOID SHOWIN)        }
@L1_1_4:
  XOR   BX,BX
  MOV   BL,[NSIDE_]
  MOV   AL, byte [BTPMN_+EBX]
  ADD   AL,5
  CMP   byte [TP_+EBX],AL           { TP[NSIDE]>=BTPMN[NSIDE]+5 ? }
  JL    @L1_1_4A
  MOV   AL, byte [BTPMN_+EBX]
  SUB   AL, byte [BHCPMN_+EBX]
  SHR   AL,1
  ADD   AL, byte [BHCPMN_+EBX]
  ADD   AL,5                        { HCP[NSIDE]>=BHCPMN[NSIDE]+5     }
  CMP   byte [HCP_+EBX],AL          {   +(BTPMN[NSIDE]-BHCPMN[NSIDE])/2 ? }
  JGE   @L1_1_4B

@L1_1_4A:
  CMP   byte [EBX+ARTIF5_],1        { RESPONSE TO ACE ASKING HAS BEEN DONE ? }
  JE    @L1_1_5
  CMP   [JMP6OVER4NT_],1
  JE    @L1_1_4B
  CMP   [LLEVEL_],6                 { LLEVEL=6 ? }
  JE    @L1_1_5

@L1_1_4B:
  CMP   [ML_],7                     { ML=7 AND BLOSE=1 ? }
  JNE   @L1_2
  CMP   [BLOSE_],1
  JNE   @L1_2
  MOV   [ML_],6                     { ML=6 }
  JMP   @L1_2

@L1_1_5:
  MOV   AL,[LLEVEL_]
  CMP   [ML_],AL
  JLE   @L1_2
  MOV   [ML_],AL                    { ML= min(ML,LLEVEL) }

@L1_2:
  CMP   [GERBER_],0                 { GERBER=0 ? }
  JNE   @L1_7
                                    { LOWER THAN 4NT? }
  CMP   [LLEVEL_],4
  JG    @L1_7
  JL    @L1_3
  CMP   [LSUIT_],4
  JE    @L1_7

@L1_3:
  CMP   [BWTYPE_],0                 { SIMPLE BLACKWOOD ? }
  JE    @L1_4
  CMP   [BWTYPE_],2                 { RKC BLACKWOOD ? }
  JE    @L1_5
  CMP   [TSUIT_],4
  JE    @L1_4
  XOR   BX,BX
  MOV   BL,[TSUIT_]
  SHL   BX,2
  ADD   BL,[NSIDE_]
  MOV   AL, byte [EBX+BSUITMN_]
  XOR   BX,1
  ADD   AL, byte [EBX+BSUITMN_]
  CMP   AL,8                        { TRUMP FIT ? }
  JGE   @L1_5

@L1_4:                              { / SIMPLE BLACKWOOD / }
  CMP   [TSUIT_],0                  { CLUB ? }
  JNE   @L1_4_2
  CMP   [NACE_],2
  JL    @L1_7
  JMP   @M1

@L1_4_2:
  CMP   [TSUIT_],1                  { DIAMOND ? }
  JNE   @M1
  CMP   [NACE_],1
  JL    @L1_7
  JMP   @M1

@L1_5:                              { / RKC BLACKWOOD /}
  MOV   AH,[NACE_]
  XOR   BX,BX
  MOV   BL,[TSUIT_]
  SHL   BX,2
  ADD   BL,[NSIDE_]
  SHL   BX,1
  TEST  word [EBX+HAND_],2
  JZ    @L1_5_2
  INC   AH                          { ADD TRUMP KING TO NUMBER OF KEYCARD }

@L1_5_2:
  CMP   [TSUIT_],0                  { CLUB ? }
  JNE   @L1_5_4
  CMP   [RKCBTYPE_],1               { 1430 TYPE ? }
  JNE   @L1_5_3
  CMP   AH,2                        { 2 KEYCARD (1430 TYPE) ? }
  JE    @M1
  CMP   AH,4                        { 4+ KEYCARD ? }
  JGE   @M1
  JMP   @L1_7

@L1_5_3:
  CMP   AH,3                        { 3+ KEYCARD (0314 TYPE) ? }
  JL    @L1_7
  JMP   @M1

@L1_5_4:
  CMP   [TSUIT_],1                  { DIAMOND ? }
  JNE   @L1_5_6
  CMP   AH,2                        { 2+ KEYCARD ? }
  JL    @L1_7
  JMP   @M1

@L1_5_6:
  CMP   [TSUIT_],2                  { HEART ? }
  JNE   @M1
  CMP   AH,1                        { 2+ KEYCARD ? }
  JG    @M1
  JL    @L1_7
  XOR   BX,BX
  MOV   BL,[TSUIT_]
  SHL   BX,2
  ADD   BL,[NSIDE_]
  SHL   BX,1
  TEST  word [EBX+HAND_],4          { 1 KEYCARD + TRUMP Q ? }
  JZ    @L1_7
  JMP   @M1

@L1_7:
  CMP   [ML_],6                     { ML=6 AND BLOSE=2 ? }
  JNE   @L1_7_2
  CMP   [BLOSE_],2
  JNE   @L1_7_2
  DEC   [ML_]                       { ML=ML-1 }
  MOV   [MLINC_],$FF                { MLINC=-1 }
  MOV   [MLPLUS_],0
  MOV   AL,7
  SUB   AL,[BLOSE_]
  CMP   AL,[ML_]                    { 7-BLOSE=ML-1 ? }
  JNE   @L1_7_2
  MOV   [MLPLUS_],1                 { MLPLUS=1 }

@L1_7_2:
  CMP   [ML_],7                     { ML=7 ? }
  JNE   @L6

{/---------------------------------- IS THERE TOP 13 TRICKS ? /}

  XOR   CL,CL                       { CL: NUMBER OF TOP WINNER }

{ *** SUIT LOOP *** }

  MOV   SI,3                        { SI: SUIT NO. }

@L1_8:
  MOV   BX,SI
  SHL   BX,2
  ADD   BL,[NSIDE_]
  MOV   DL, byte [LEN_+EBX]
  XOR   BX,1
  MOV   DH, byte [LEN_+EBX]
  CMP   DL,DH
  JGE   @L1_8_2
  XCHG  DL,DH                       { DL: MAX SUIT LENGTH }

@L1_8_2:
  ADD   DH,DL                       { DH: TOTAL SUIT LENGTH }
  SHL   BX,1
  MOV   AX, word [HAND_+EBX]
  XOR   BX,2
  OR    AX, word [HAND_+EBX]
  XOR   CH,CH                       { CH: NUMBER OF TOP CARD }

@L1_8_4:
  SHR   AX,1
  JNC   @L1_8_5
  INC   CH
  JMP   @L1_8_4

@L1_8_5:
  CMP   CH,DL
  JLE   @L1_8_6
  MOV   CH,DL

@L1_8_6:                            { ALL WINNER ? }
  CMP   DH,12
  JL    @L1_8_6B
  CMP   CH,1
  JGE   @L1_8_8
  JMP   @L1_8_9

@L1_8_6B:
  CMP   DH,10
  JL    @L1_8_6C
  CMP   CH,2
  JGE   @L1_8_8
  JMP   @L1_8_9

@L1_8_6C:
  CMP   DH,8
  JL    @L1_8_6D
  CMP   CH,3
  JGE   @L1_8_8
  JMP   @L1_8_9

@L1_8_6D:
  CMP   DH,7
  JL    @L1_8_9
  CMP   CH,4
  JGE   @L1_8_8
  JMP   @L1_8_9

@L1_8_8:                            { ALL CARD IS WINNER }
  ADD   CL,DL
  MOV   BX,SI
  CMP   BL,[TSUIT_]
  JNE   @L1_9
  CMP   DH,9                        { 9+ TRUMP FIT }
  JL    @L1_9
  MOV   AL,DH
  SUB   AL,DL
  CMP   AL,3                        { AL LEAST 3-TRUMP IN BOTH SIDE ? }
  JL    @L1_9
  INC   CL                          { ADD 1 TRUMP RUFF WINNER WHEN 9+ TRUMP FIT }
  JMP   @L1_9

@L1_8_9:                            { ONLY TOP CARD IS WINNER }
  ADD   CL,CH

@L1_9:
  DEC   SI
  JNS   @L1_8

{ *** END OF SUIT LOOP *** }

  CMP   CL,13                       { 13 TOP WINNERS ? }
  JL    @L1_10
  INC   [MLINC_]                    { MLINC=MLINC+1 }
  XOR   AH,AH                       { NO NEED TO CHECK SECOND ROUND CONTROL }
  JMP   @L4_1_3

{/------------------------------------------------------------/}

@L1_10:
  XOR   AH,AH                       { AH: 1=NO SECOND ROUND CONTROL }
                                    {     2=ONE OF TRUMP AKQ IS MISSING (8,9 FIT) }
                                    {       ONE OF TRUMP AK  IS MISSING (10,11 FIT) }
                                    {       ACE              IS MISSING (12+ FIT) }
{ *** SUIT LOOP *** }

  MOV   SI,3                        { SI: SUIT NO. }

@L2:
  CMP   [TSUIT_],4                  { NOTRUMP ? }
  JE    @L3

  MOV   BX,SI
  SHL   BX,2
  ADD   BL,[NSIDE_]
  CMP   byte [LEN_+EBX],0           { VOID ? }
  JNE   @L2_2
  XOR   BX,1
  CMP   byte [CTRLN_+EBX],3         { PARTNER HAS ACE ? }
  JGE   @L2_2
  MOV   BX,SI
  CMP   BL,[TSUIT_]                 { TRUMP SUIT ? }
  JE    @L5
                                    { PARTNER DOES NOT HAVE ACE IN VOID SUIT }
  TEST  [R2SEED_],$3000             { DECREASE 25% OF FREQUENCY TO BID SEVEN }
  JZ    @L5

@L2_2:
  CMP   byte [TOTLEN_+ESI],6        { 6-CARD OR LONGER SUIT ? }
  JL    @L2_3
  CMP   byte [ESI+TOTCTT_],4        { 1ST AND 2ND ROUND CONTROL ? }
  JGE   @L4
  CMP   byte [ESI+TOTCTT_],3        { 1ST ROUND CONTROL ? }
  JNE   @L5
  INC   AH
  CMP   byte [TOTLEN_+ESI],6        { JUST 6-CARD ? }
  JE    @L4
  INC   AH
  JMP   @L4

@L2_3:
  CMP   byte [ESI+TOTCTT_],3        { 1ST ROUND CONTROL ? }
  JGE   @L4
  JMP   @L5

@L3:
  CMP   byte [TOTLEN_+ESI],6        { 6-CARD OR LONGER SUIT ? }
  JL    @L3_3
  CMP   byte [ESI+TOTCTN_],4        { 1ST AND 2ND ROUND CONTROL ? }
  JGE   @L4
  CMP   byte [ESI+TOTCTN_],3        { 1ST ROUND CONTROL ? }
  JNE   @L5
  INC   AH
  CMP   byte [TOTLEN_+ESI],6        { JUST 6-CARD ? }
  JE    @L4
  INC   AH
  JMP   @L4

@L3_3:
  CMP   byte [ESI+TOTCTN_],3        { 1ST ROUND CONTROL ? }
  JGE   @L4
  JMP   @L5

@L4:
  DEC   SI
  JNS   @L2

{ *** END OF SUIT LOOP *** }

  CMP   AH,1                        { NO SECOND ROUND CONTROL IN TOTAL 6-CARD SUIT ? }
  JL    @L4_1_3
  JE    @L4_1_2
  MOV   AH,1
  JMP   @L4_1_3

@L4_1_2:
  TEST  [R2SEED_],$3000             { 25% OF FREQUENCY TO IGNORE NO }
  JNZ   @L4_1_3                     { SECOND ROUND CONTROL IN TOTAL 6-CARD SUIT }
  MOV   AH,0

@L4_1_3:                            { JUMP HERE FROM @L1_9 }
  CMP   [TSUIT_],4
  JE    @L4_2
  XOR   BX,BX
  MOV   BL,[TSUIT_]
  SHL   BX,2
  ADD   BL,[NSIDE_]
  MOV   DL, byte [EBX+LEN_]
  XOR   BX,1
  ADD   DL, byte [EBX+LEN_]
  CMP   DL,9
  JG    @L4_1_4
  SHL   BX,1
  MOV   DX, word [EBX+HAND_]
  XOR   BX,2
  OR    DX, word [EBX+HAND_]
  AND   DX,7
  CMP   DX,7                        { 9 OR LESS TRUMP FIT: AKQ IN THE TRUMP SUIT ? }
  JE    @L4_2
  MOV   AH,2
  JMP   @L4_2

@L4_1_4:
  CMP   DL,11
  JG    @L4_1_6
  MOV   BL,[TSUIT_]
  CMP   byte [EBX+TOTCTN_],4        { 10,11 TRUMP FIT: AK IN THE TRUMP SUIT ? }
  JE    @L4_2
  MOV   AH,2
  JMP   @L4_2

@L4_1_6:
  MOV   BL,[TSUIT_]
  CMP   byte [EBX+TOTCTN_],3        { 12+ TRUMP FIT: A IN THE TRUMP SUIT ? }
  JGE   @L4_2
  MOV   AH,2

@L4_2:
  XOR   BX,BX
  MOV   BL,[AGSUIT_]
  CMP   BL,$FF
  JE    @L4_2_1
  CMP   BL,[TSUIT_]                 { AGSUIT=TSUIT ? }
  JE    @L4_2_1
  SHL   BX,2
  ADD   BL,[NSIDE_]
  SHL   BX,1
  MOV   DX, word [EBX+HAND_]
  XOR   BX,2
  OR    DX, word [EBX+HAND_]
  TEST  DX,2                        { IS THERE KING OF AGSUIT ?     }
  JNZ   @L4_2_1                     { IF KING OF AGSUIT IS MISSING, }
  JMP   @L5                         { MISUNDERSTAND NUMBER OF ACE   }

@L4_2_1:
  CMP   [BLOSE_],1                  { ML=7 AND BLOSE=1 ? }
  JE    @L4_2_2
  CMP   AH,0
  JE    @M1

@L4_2_2:
  CMP   [TSUIT_],4
  JE    @L4_2_3
  CMP   [AGSUIT_],$FF               { RKCB ? }
  JE    @L4_2_3
  CMP   AH,2
  JE    @L5

@L4_2_3:
  CMP   [F4NT_],2                   { F4NT=2 ? (4NT ACE ASKING IS DONE)}
  JNE   @L5
  CMP   [LLEVEL_],5
  JG    @L5

  CMP   [TSUIT_],0                  { CLUB ? }
  JNE   @L4_3
  CMP   [NKING_],2
  JGE   @M1
  JMP   @L5

@L4_3:
  CMP   [TSUIT_],1                  { DIAMOND ? }
  JNE   @M1
  CMP   [NKING_],1
  JGE   @M1

@L5:
  DEC   [ML_]                       { ML=ML-1 }

@L6:
  CMP   [ML_],6                     { ML=6 ? }
  JNE   @L12
  XOR   AL,AL                       { AL: NUMBER OF NO 1ST ROUND CONTROL. }
  MOV   BX,3                        { BX: SUIT NO. }

@L7:
  CMP   [TSUIT_],4                  { NOTRUMP ? }
  JE    @L8
  CMP   BL,[TSUIT_]                 { TRUMP SUIT ? }
  JNE   @L7_3
  CMP   byte [EBX+TOTCTN_],4        { AK IN THE TRUMP SUIT ? }
  JGE   @L9
  CMP   byte [EBX+TOTCTN_],3        { A AND 12-CARD FIT ? }
  JNE   @L7_2
  CMP   byte [TOTLEN_+EBX],12
  JE    @L9

@L7_2:
  CMP   byte [EBX+TOTCTN_],0        { AK MISSING IN THE TRUMP SUIT ? }
  JE    @L10
  CMP   AL,1
  JGE   @L10
  INC   AL
  JMP   @L9

@L7_3:
  CMP   byte [EBX+TOTCTT_],3        { 1ST ROUND CONTROL ? }
  JGE   @L9
  CMP   AL,1
  JGE   @L10
  INC   AL
  CMP   byte [EBX+TOTCTT_],1        { 2ND ROUND CONTROL ? }
  JGE   @L9
  JMP   @L10

@L8:
  CMP   byte [EBX+TOTCTN_],3        { 1ST ROUND CONTROL ? }
  JGE   @L9
  CMP   AL,1
  JGE   @L10
  INC   AL
  CMP   byte [EBX+TOTCTN_],1        { 2ND ROUND CONTROL ? }
  JGE   @L9
  JMP   @L10

@L9:
  DEC   BX
  JNS   @L7
  JMP   @M1

@L10:
  DEC   [ML_]                       { ML=ML-1 }

{**************************************************************************}

@L12:
  CMP   [ML_],5                     { ML=5 ? }
  JNE   @M1
  CMP   [TSUIT_],4                  { NOTRUMP ? }
  JE    @M1
  CMP   [BWIN_],11                  { BWIN>=11 ? }
  JGE   @M1
  XOR   AX,AX                       { AL: NUMBER OF 1ST ROUND CONTROL }
                                    { AH: NUMBER OF 2ND CONTROL THAT HAS NO 1ST CONTROL }
  MOV   BX,3                        { BX: SUIT NO. }

@L13:
  CMP   BL,[TSUIT_]                 { TRUMP SUIT ? }
  JNE   @L14
  PUSH  BX
  SHL   BX,2
  ADD   BL,[NSIDE_]
  SHL   BX,1
  MOV   DX, word [EBX+HAND_]
  XOR   BX,2
  OR    DX, word [EBX+HAND_]
  POP   BX
  TEST  DX,4
  JZ    @L13_4
                                    { / TRUMP QUEEN EXIST / }
  CMP   byte [EBX+TOTCTN_],3        { 1ST ROUND CONTROL ? }
  JGE   @L13_2
  CMP   byte [EBX+TOTCTN_],1        { 2ND ROUND CONTROL ? }
  JL    @L15
  INC   AH
  JMP   @L15

@L13_2:
  INC   AL
  JMP   @L15

@L13_4:                             { / NO TRUMP QUEEN / }
  CMP   byte [EBX+TOTCTN_],4        { AK ? }
  JGE   @L13_6
  CMP   byte [EBX+TOTCTN_],3        { BARE ACE  --> 1 LOSER (2ND CONTROL) }
  JL    @L15                        { BARE KING --> 2 LOSER (NO CONTROL)  }
  INC   AH
  JMP   @L15

@L13_6:
  INC   AL
  JMP   @L15

@L14:
  CMP   byte [EBX+TOTCTT_],3        { 1ST ROUND CONTROL ? }
  JGE   @L14_2
  CMP   byte [EBX+TOTCTT_],1        { 2ND ROUND CONTROL ? }
  JL    @L15
  INC   AH
  JMP   @L15

@L14_2:
  INC   AL
  JMP   @L15

@L15:
  DEC   BX
  JNS   @L13

  CMP   AL,3                        { 3+ 1ST CONTROL ?}
  JGE   @M1

  CMP   AL,1                        { 1 OR LESS 1ST CONTROL ?}
  JLE   @L16

  CMP   AH,2                        { 2 1ST CONTROL AND 2 2ND CONTROL ? }
  JGE   @M1

@L16:
  DEC   [ML_]                       { ML=ML-1 }

{**************************************************************************}

 {         ****** SET REASONABLE BIDDING LEVEL (RL) ****** }

@M1:
  CMP   [ML_],7
  JNE   @M2
  JMP   @M_RL7

@M2:
  CMP   [ML_],6
  JL    @M3
  JMP   @M_RL6

@M3:
  CMP   [ML_],5
  JL    @M4
  CMP   [TSUIT_],1
  JG    @M4
  JMP   @M_RL5

@M4:
  CMP   [ML_],4
  JL    @M5
  CMP   [TSUIT_],2
  JL    @M5
  CMP   [TSUIT_],4
  JNE   @M_RL4

@M5:
  CMP   [ML_],3
  JL    @M_RL0
  CMP   [TSUIT_],4
  JNE   @M_RL0

  CMP   [LLEVEL_],5
  JGE   @M5_3
  MOV   [ML_],3                     { ML=3 IF MAXLEVEL=4NT OR 5NT }

@M5_3:
  MOV   [RL_],3                     { RL=3 }
  JMP   @M7

@M_RL0:
  MOV   [RL_],0                     { RL=0 }
  JMP   @M7

@M_RL4:
  MOV   [RL_],4                     { RL=4 }
  JMP   @M7

@M_RL5:
  MOV   [RL_],5                     { RL=5 }
  JMP   @M7

@M_RL6:
  MOV   [RL_],6                     { RL=6 }
  JMP   @M7

@M_RL7:
  MOV   [RL_],7                     { RL=7 }


@M7:
  CMP   [ST_],2                     { ST=2 (GAME FORCING) ? }
  JNE   @N1
  CMP   [LSUIT_],1
  JLE   @M7_2
  CMP   [LSUIT_],3
  JLE   @M7_4
  CMP   [LLEVEL_],3                 { ALREADY 3NT OR HIGHER ? }
  JGE   @N1
  JMP   @M8

@M7_2:
  CMP   [LLEVEL_],5                 { ALREADY 5C/5D OR HIGHER ? }
  JGE   @N1
  JMP   @M8

@M7_4:
  CMP   [LLEVEL_],4                 { ALREADY 4H/4S OR HIGHER ? }
  JGE   @N1

@M8:
  CMP   [TSUIT_],1                  { TSUIT=0 OR 1 ? }
  JG    @M11
  MOV   AL,[RL_]
  CMP   AL,5
  JGE   @M9
  MOV   AL,5

@M9:
  MOV   [RL_],AL                    { RL=max(RL,5) }
  MOV   AL,[ML_]
  CMP   AL,5
  JGE   @M10
  MOV   AL,5

@M10:
  MOV   [ML_],AL                    { ML=max(ML,5) }
  JMP   @N1

@M11:
  CMP   [TSUIT_],3                  { TSUIT=2 OR 3 ? }
  JG    @M14
  MOV   AL,[RL_]
  CMP   AL,4
  JGE   @M12
  MOV   AL,4

@M12:
  MOV   [RL_],AL                    { RL=max(RL,4) }
  MOV   AL,[ML_]
  CMP   AL,4
  JGE   @M13
  MOV   AL,4

@M13:
  MOV   [ML_],AL                    { ML=max(ML,4) }
  JMP   @N1

@M14:
  MOV   AL,[RL_]
  CMP   AL,3
  JGE   @M15
  MOV   AL,3

@M15:
  MOV   [RL_],AL                    { RL=max(RL,3) }
  MOV   AL,[ML_]
  CMP   AL,3
  JGE   @M16
  MOV   AL,3

@M16:
  MOV   [ML_],AL                    { ML=max(ML,3) }

@N1:
  CMP   [TSUIT_],4
  JE    @N1_2
  MOV   AL,[TOTHCP_]                { / SUIT CONTRACT CASE / }
  SUB   AL,[P_]
  ADD   AL,[TDP_]

  XOR   BX,BX
  MOV   BL,[TSUIT_]
  SHL   BX,2
  ADD   BL,[NSIDE_]
  CMP   byte [LEN_+EBX],2           { TRUMP IN NSIDE ? }
  JG    @N1_0D
  JE    @N1_0B
                                    { / 1 OR LESS TRUMP / }
  JMP   @N1_1                       { ALPHA=TDP }

@N1_0B:                             { / 2 TRUMPS / }
  MOV   BL,[NSIDE_]
  MOV   AH, byte [WDP_+EBX]         { ALPHA=TDP-WDP(NSIDE)/2 }
  SHR   AH,1
  SUB   AL,AH
  JMP   @N1_1

@N1_0D:                             { / 3 OR MORE TRUMPS / }
  MOV   BL,[NSIDE_]
  CMP   byte [LPT_+EBX],0
  JG    @N1_1
  CMP   byte [DP_+EBX],0
  JE    @N1_1
  ADD   AL, byte [APT_+EBX]         { ALPHA=TDP+APT(NSIDE) IF DP>0 AND LPT=0 }
                                    { ALPHA=TDP            OTHERWISE         }
@N1_1:
  SUB   AL,[MLINC_]
  SUB   AL,[ADDHCP_]
  ADD   AL,[ADDTP_]
  MOV   [DIFFTP_],AL                { DIFFTP=TOTHCP+ALPHA-P-MLINC }
  XOR   BX,BX                       {        -ADDHCP+ADDTP        }
  MOV   BL,[RL_]
  ADD   AL, byte [LEVTBL1_+EBX]
  MOV   [RLPOINT_],AL               { RLPOINT=LEVTBL1(RL)+TOTHCP+ALPHA-P-MLINC }

  CMP   [DIFFTP_],0                 { DIFFTP>0 AND MLINC=0 ? }
  JLE   @RET
  CMP   [MLINC_],0
  JNE   @RET
  MOV   AL,[BWIN_]
  SUB   AL,6
  CMP   AL,[ML_]                    { BWIN-6>=ML ? }
  JL    @RET
  DEC   [DIFFTP_]                   { DIFFTP=DIFFTP-1 }
  DEC   [RLPOINT_]                  { RLPOINT=RLPOINT-1 }
  JMP   @RET

@N1_2:                              { / NOTRUMP CASE / }
  MOV   AL,[TOTHCP_]
  XOR   BX,BX
  MOV   BL,[NSIDE_]
  ADD   AL, byte [LPT_+EBX]
  SUB   AL,[P_]
  SUB   AL,[MLINC_]
  MOV   [DIFFTP_],AL
  XOR   BX,BX
  MOV   BL,[RL_]
  ADD   AL, byte [LEVTBL2_+EBX]
  MOV   [RLPOINT_],AL
                                    { / ADJUST FOR NOTRUMP CASE / }
@N2:
  CMP   [ML_],3                     { ML=1NT, 2NT, 3NT ? }
  JG    @RET
  CMP   [LSUIT_],4                  { PARTNER'S LAST BID IS NT }
  JNE   @N2_2                       { AND ML=<LLEVEL ? }
  MOV   AL,[LSIDE_]
  CMP   AL,[PSIDE_]
  MOV   AL,[ML_]
  CMP   AL,[LLEVEL_]
  JLE   @RET

@N2_2:
  XOR   BX,BX
  MOV   BL,[PSIDE_]
  MOV   DH, byte [EBX+BTPMN_]
  CMP   DH,4
  JGE   @N2_4
  MOV   DH,4

@N2_4:
  MOV   DL,DH
  SHL   DL,3
  SUB   DL,DH
  SHR   DL,3
  CMP   DL, byte [EBX+BHCPMN_]
  JGE   @N2_6
  MOV   DL, byte [EBX+BHCPMN_]

@N2_6:
  MOV   BL,[NSIDE_]
  ADD   DL, byte [EBX+HCP_]         { DL:P=HCP(NSIDE)+LPT(NSIDE)+MLINC+                  }
  ADD   DL, byte [EBX+LPT_]         {    max(max(BTPMN(PSIDE),4)*7/8,BHCPMN(PSIDE)) }
  ADD   DL,[MLINC_]   

  CMP   [ML_],3
  JNE   @N3_2
  CMP   [LLEVEL_],2
  JG    @RET
  CMP   DL,22
  JG    @RET
  MOV   [RL_],0                     { RL=0, ML=2, RLPOINT=0 }
  MOV   [ML_],2                     { IF ML=3 AND LLEVEL=<2 AND P=<22 }
  MOV   [RLPOINT_],0
  JMP   @RET

@N3_2:
  CMP   [ML_],2
  JNE   @N3_4
  CMP   [LLEVEL_],2
  JG    @RET
  CMP   DL,21
  JG    @RET
  MOV   [ML_],1                     { ML=1 IF ML=2 AND LLEVEL=<2 AND P=<21 }
  JMP   @RET

@N3_4:
  CMP   [ML_],1
  JNE   @RET
  CMP   [LLEVEL_],1
  JG    @RET
  CMP   DL,18
  JG    @RET
  MOV   [ML_],0                     { ML=0 IF ML=1 AND LLEVEL=<1 AND P=<18 }

@RET:
  RET

 end;
end;
