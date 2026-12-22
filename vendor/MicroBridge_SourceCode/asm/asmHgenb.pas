procedure asm_HGENB;

{***********************************************************************

  FUNCTION:   HAND GENERATION FOR BIDDING.

  INPUT:  BSUITMN_[0..3,0..3]   --- HAND CONDITION DERIVED FROM BIDDING INFORMATION.
          BSUITMX_[0..3,0..3]       BSUITMN(I,J): Side I, Suit J,
          BHCPMN_[0..3]             BHCPMN(I):    Side I
          BHCPMX_[0..3]
          BTPMN_[0..3]
          BTPMX_[0..3]
          BNACE_[0..3]
          BNKING_[0..3]
          BDPMN_[0..3]
          BDPMX_[0..3]

          PSUITMN_[0..3,0..3]

          OSUITMN_[0..3,0..3]   --- HAND CONDITION FOR PERSON PLAYER
          OSUITMX_[0..3,0..3]
          OHCPMN_[0..3]
          OHCPMX_[0..3]
          OTPMN_[0..3]
          OTPMX_[0..3]
          PERSON_[0..3]         --- 0=BID BY COMPUTER, 1=BID BY PERSON

          NSIDE_                --- CURRENT BID SIDE
          HANDO_[0..3,0..3] (word)
          SHIFTHCP_
          NSAMPLEB_ (word)      --- Number of Simulation for BID
          LIMITB_   (word)      --- Upper Limit of Hand Generation (BID)

  OUTPUT: HAND_[0..3,0..3]      --- HAND(I,J): GENERATED CARD HOLDING OF
          (word)                               SIDE I,SUIT J.

 *********************************************************************** }
begin
 asm
  CLD

  MOV   BL,[NSIDE_]
  XOR   BL,1
  MOV   [PSIDE_],BL                 { PSIDE: PARTNER OF NIDE }

  MOV   [NSCARD_],13

  MOV   BX,3                        { BX: SIDE NO. }

@X1:
  MOV   AL,[AGSUIT_]
  MOV   [AGSUITW_],AL               { SET AGSUITW FOR CLHDP }
  CMP   AL,4
  JNE   @X1_1
  MOV   [AGSUITW_],$FF

@X1_1:
  CMP   BL,[PSIDE_]                 { PARTNER SIDE? }
  JE    @X2
 {                                    / NOT PARTNER SIDE / }
  MOV   AL, byte [EBX+PSUITMN_]     { NSUITMN(SIDE,SUIT) = PSUITMN(SIDE,SUIT) }
  MOV   byte [EBX+NSUITMN_],AL
  MOV   AL, byte [EBX+PSUITMN_+4]
  MOV   byte [EBX+NSUITMN_+4],AL
  MOV   AL, byte [EBX+PSUITMN_+8]
  MOV   byte [EBX+NSUITMN_+8],AL
  MOV   AL, byte [EBX+PSUITMN_+12]
  MOV   byte [EBX+NSUITMN_+12],AL

  CMP   BL,1
  JG    @X1_2
  CMP   [BID4NS_],7
  JE    @X1_4
  MOV   AL,[BID4NS_]
  JMP   @X1_3

@X1_2:
  CMP   [BID4EW_],7
  JE    @X1_4
  MOV   AL,[BID4EW_]

@X1_3:
  MOV   AH,BL                       { SAVE BX (SIDE NNO.) }
  MOV   BL,AL
  SHL   BX,2
  ADD   BL,AH
  MOV   AL, byte [EBX+BSUITMN_]     { NSUITMN(SIDE,SUIT) = BSUITMN(SIDE,SUIT) }
  MOV   byte [EBX+NSUITMN_],AL      { IF BID4NS OR BID4EW<>7 }
  MOV   BL,AH                       { RECOVER BX }

@X1_4:
  MOV   AL, byte [EBX+OSUITMX_]     { NSUITMX(SIDE,SUIT) = OSUITMX(SIDE,SUIT) }
  MOV   byte [EBX+NSUITMX_],AL
  MOV   AL, byte [EBX+OSUITMX_+4]
  MOV   byte [EBX+NSUITMX_+4],AL
  MOV   AL, byte [EBX+OSUITMX_+8]
  MOV   byte [EBX+NSUITMX_+8],AL
  MOV   AL, byte [EBX+OSUITMX_+12]
  MOV   byte [EBX+NSUITMX_+12],AL
  MOV   AL, byte [EBX+OHCPMN_]      { HCPMN(SIDE) = OHCPMN(SIDE) }
  MOV   byte [EBX+HCPMN_],AL
  MOV   AL, byte [EBX+OHCPMX_]      { HCPMX(SIDE) = OHCPMX(SIDE) }
  MOV   byte [EBX+HCPMX_],AL
  MOV   AL, byte [EBX+PTPMN_]       { TPMN(SIDE) = PTPMN(SIDE) }
  MOV   byte [EBX+TPMN_],AL
  MOV   AL, byte [EBX+OTPMX_]       { TPMX(SIDE) = OTPMX(SIDE) }
  MOV   byte [EBX+TPMX_],AL
  JMP   @X3

 {                                    / PARTNER SIDE / }
@X2:
  MOV   AL, byte [EBX+BSUITMN_]     { NSUITMN(SIDE,SUIT) = BSUITMN(SIDE,SUIT) }
  MOV   byte [EBX+NSUITMN_],AL
  MOV   AL, byte [EBX+BSUITMN_+4]
  MOV   byte [EBX+NSUITMN_+4],AL
  MOV   AL, byte [EBX+BSUITMN_+8]
  MOV   byte [EBX+NSUITMN_+8],AL
  MOV   AL, byte [EBX+BSUITMN_+12]
  MOV   byte [EBX+NSUITMN_+12],AL
  MOV   AL, byte [EBX+BSUITMX_]     { NSUITMX(SIDE,SUIT) = BSUITMX(SIDE,SUIT) }
  MOV   byte [EBX+NSUITMX_],AL
  MOV   AL, byte [EBX+BSUITMX_+4]
  MOV   byte [EBX+NSUITMX_+4],AL
  MOV   AL, byte [EBX+BSUITMX_+8]
  MOV   byte [EBX+NSUITMX_+8],AL
  MOV   AL, byte [EBX+BSUITMX_+12]
  MOV   byte [EBX+NSUITMX_+12],AL
  MOV   AL, byte [EBX+BHCPMN_]      { HCPMN(SIDE) = BHCPMN(SIDE) }
  MOV   byte [EBX+HCPMN_],AL
  MOV   AL, byte [EBX+BHCPMX_]      { HCPMX(SIDE) = BHCPMX(SIDE) }
  MOV   byte [EBX+HCPMX_],AL
  MOV   AL, byte [EBX+BTPMN_]       { TPMN(SIDE) = BTPMN(SIDE) }
  MOV   byte [EBX+TPMN_],AL
  MOV   AL, byte [EBX+BTPMX_]       { TPMX(SIDE) = BTPMX(SIDE) }
  MOV   byte [EBX+TPMX_],AL

  TEST  [R2SEED_],$1000             { SUBTRACT DFITFLG FROM PARTNER'S HAND }
  JNZ   @X3                         { IN 50% OF FREQUENCY }
  MOV   AL, byte [EBX+DFITFLG_]
  SUB   byte [EBX+NSUITMN_],AL
  MOV   AL, byte [EBX+DFITFLG_+4]
  SUB   byte [EBX+NSUITMN_+4],AL
  MOV   AL, byte [EBX+DFITFLG_+8]
  SUB   byte [EBX+NSUITMN_+8],AL
  MOV   AL, byte [EBX+DFITFLG_+12]
  SUB   byte [EBX+NSUITMN_+12],AL

@X3:
  DEC   BX
  JS    @X4
  JMP   @X1

@X4:
{========================================================}

  MOV   SI,3                        { SI: SUIT NO. }

@X5:
  MOV   BX,SI
  SHL   BX,2
  ADD   BL,[NSIDE_]
  SHL   BX,1
  MOV   AX, word [EBX+HANDO_]
  MOV   BX,12
  XOR   CL,CL                       { CL: SUIT LENGTH }

@X5_2:
  SHR   AX,1
  JNC   @X5_4
  INC   CL

@X5_4:
  DEC   BX
  JNS   @X5_2

  MOV   BX,SI
  SHL   BX,2
  ADD   BL,[NSIDE_]
  CMP   CL,2                        { 2=<NSIDE LENGTH ? }
  JL    @X5_6
  CMP   CL, byte [EBX+BSUITMN_]     { NSIDE LENGTH < BSUITMN ? }
  JGE   @X5_6
  MOV   BX,SI
  SHL   BX,2
  ADD   BL,[PSIDE_]
  INC   byte [EBX+NSUITMN_]         { NSUITMN(PARTNER)=NSUITMN(PARTNER)+1 }
                                    { IF 2=<NSIDE LENGTH<BSUITMN          }
@X5_6:
  DEC   SI
  JNS   @X5

{========================================================}

  XOR   EAX,EAX
  MOV   dword [VOIDR_],EAX          { VOIDR(4,4)=0 }
  MOV   dword [VOIDR_+4],EAX
  MOV   dword [VOIDR_+8],EAX
  MOV   dword [VOIDR_+12],EAX
  MOV   ECX,13
  MOV   EDI,offset CSTAT_            { CSTAT(13,4)=0 }
  REP   STOSD
  XOR   EDI,EDI

  XOR   BX,BX
  MOV   BL,[PSIDE_]                 { BX: PARTNER OF NSIDE (P) }

  MOV   SI,3                        { HCPMN(I) = max( HCPMN(I), TPMN(I)/2, TPMN(I)-ALPHA ) }
@A0:                                {            ALPHA =  max(5, TPMN(I)/4)                }
  MOV   AL, byte [ESI+TPMN_]
  SHR   AL,1
  CMP   byte [ESI+HCPMN_],AL
  JGE   @A0_1
  MOV   byte [ESI+HCPMN_],AL

@A0_1:
  MOV   AH, byte [ESI+TPMN_]
  SHR   AH,2
  CMP   AH,5
  JGE   @A0_1_2
  MOV   AH,5

@A0_1_2:
  MOV   AL, byte [ESI+TPMN_]
  SUB   AL,AH
  JS    @A0_2
  CMP   byte [ESI+HCPMN_],AL
  JGE   @A0_2
  MOV   byte [ESI+HCPMN_],AL

@A0_2:
  CMP   SI,BX                       { PARTNER SIDE ? }
  JNE   @A0_4
  CMP   byte [ESI+HCPMX_],40        { UNLIMITED ? }
  JL    @A0_4
  MOV   AL, byte [ESI+HCPMN_]
  ADD   AL,3
  CMP   AL,8
  JGE   @A0_3
  MOV   AL,8

@A0_3:
  MOV   byte [ESI+HCPMX_],AL        { HCPMX(I)=max( HCPMN(I)+3, 8 ) IF HCPMX(I)=40 }

@A0_4:
  DEC   SI
  JNS   @A0

 {         SHIFT HCP & TP CONDITION OF OPPONENTS' HAND }

  XOR   BX,BX
  MOV   BL,[PSIDE_]
  XOR   BX,2                        { BX: OPPONENT SIDE }

  MOV   AL, byte [EBX+OHCPMN_]
  CMP   AL, byte [EBX+QHCPMN_]      { OHCPMN>QHCPMN ? }
  JLE   @A0_4_4
  CMP   byte [EBX+BHCPMN_],AL       { BHCPMN<=OHCPMN ? }
  JG    @A0_4_4
  DEC   byte [EBX+HCPMN_]           { HCPMN()=HCPMN()-1 }
  JNS   @A0_4_2
  MOV   byte [EBX+HCPMN_],0

@A0_4_2:
  DEC   byte [EBX+TPMN_]            { TPMN()=TPMN()-1 }
  JNS   @A0_4_4
  MOV   byte [EBX+TPMN_],0

@A0_4_4:
  XOR   BX,1                        { BX: ANOTHER OPPONENT SIDE }
  MOV   AL, byte [EBX+OHCPMN_]
  CMP   AL, byte [EBX+QHCPMN_]      { OHCPMN>QHCPMN ? }
  JLE   @A0_5
  CMP   byte [EBX+BHCPMN_],AL       { BHCPMN<=OHCPMN ? }
  JG    @A0_5
  DEC   byte [EBX+HCPMN_]           { HCPMN()=HCPMN()-1 }
  JNS   @A0_4_6
  MOV   byte [EBX+HCPMN_],0

@A0_4_6:
  DEC   byte [EBX+TPMN_]            { TPMN()=TPMN()-1 }
  JNS   @A0_5
  MOV   byte [EBX+TPMN_],0

 {         SHIFT HCP & TP CONDITION OF PARTNER'S HAND }

@A0_5:
  XOR   BX,BX
  MOV   BL,[PSIDE_]                 { BX: PARTNER OF NSIDE (P) }
  JMP   @A0_6

(************************** Deleted at 2011/4/17
  MOV   AL, byte [EBX+HCPMN_]
  CMP   byte [EBX+HCPMX_],AL
  JLE   @A0_6
  CMP   [SHIFTHCP_],0
  JE    @A0_6
  DEC   byte [EBX+HCPMX_]           { HCPMX(P)=HCPMX(P)-1 }
  JNS   @A0_5_1
  MOV   byte [EBX+HCPMX_],0

@A0_5_1:
  DEC   byte [EBX+HCPMN_]           { HCPMN(P)=HCPMN(P)-1 }
  JNS   @A0_5_2
  MOV   byte [EBX+HCPMN_],0

@A0_5_2:
  DEC   byte [EBX+TPMX_]            { TPMX(P)=TPMX(P)-1 }
  JNS   @A0_5_3
  MOV   byte [EBX+TPMX_],0

@A0_5_3:
  DEC   byte [EBX+TPMN_]            { TPMN(P)=TPMN(P)-1 }
  JNS   @A0_6
  MOV   byte [EBX+TPMN_],0
*****************************************)

@A0_6:
  MOV   AH, byte [EBX+TPMN_]
  SHR   AH,2
  CMP   AH,3
  JGE   @A0_6_0
  MOV   AH,3

@A0_6_0:
  MOV   AL, byte [EBX+TPMN_]
  SUB   AL,AH

  MOV   AH, byte [EBX+HCPMX_]
  SUB   AH,2
  CMP   AL,AH
  JL    @A0_6_1
  MOV   AL,AH

@A0_6_1:
  MOV   AH, byte [EBX+TPMN_]
  SUB   AH, byte [EBX+BDPMN_]
  CMP   AL,AH
  JL    @A0_6_2
  MOV   AL,AH

@A0_6_2:
  CMP   byte [EBX+HCPMN_],AL
  JGE   @A0_6_3
  MOV   byte [EBX+HCPMN_],AL        { HCPMN(P)=max( HCPMN(P),                                       }
                                    {               min(TPMN(P)-ALPHA,HCPMX(P)-2,TPMN(P)-BDPMN(P))) }
@A0_6_3:                            {               ALPHA =  max(3, TPMN(I)/4)                      }
  MOV   AL, byte [EBX+HCPMN_]
  CMP   byte [EBX+HCPMX_],AL
  JGE   @A0_6_4
  MOV   byte [EBX+HCPMX_],AL

@A0_6_4:
  ADD   AL,3
  CMP   AL,7
  JGE   @A0_6_6
  MOV   AL,7

@A0_6_6:
  CMP   byte [EBX+HCPMX_],AL
  JL    @A0_7
  MOV   byte [EBX+HCPMX_],AL        { HCPMX(P)=min( HCPMX(P),               }
 {                                                   max( HCPMN(P)+3, 7 ) ) }

@A0_7:
  MOV   AL, byte [EBX+TPMN_]
  ADD   AL,3
  CMP   AL,7
  JGE   @A0_7_2
  MOV   AL,7

@A0_7_2:
  CMP   byte [EBX+TPMX_],AL
  JL    @A0_8
  MOV   byte [EBX+TPMX_],AL         { TPMX(P)=min( TPMX(P),                }
 {                                                   max{ TPMN(P)+3, 7 ) ) }


@A0_8:                              {*** CHECK HCP OF BLACKWOOD CONDITION ***}
  CMP   byte [EBX+BNACE_],$FF
  JE    @A0_10
                                    { / SIMPLE BLACKWOOD / }
  MOV   CL, byte [EBX+BNACE_]       { CL: ALPHA=HCP OF ACE AND KING }
  SHL   CL,2
  CMP   byte [EBX+BNKING_],$FF
  JE    @A0_12
  ADD   CL, byte [EBX+BNKING_]
  ADD   CL, byte [EBX+BNKING_]
  ADD   CL, byte [EBX+BNKING_]
  JMP   @A0_12

@A0_10:
  CMP   byte [EBX+NKEYCRD1_],$FF
  JE    @A0_14
                                    { / RKCB / }
  XOR   CH,CH                       { CH: NUMBER OF KEY CARD IN NSIDE }
  MOV   DX,3
                                    { CHECK NSIDE CARD,  DX: SUIT=3,2,1,0 }
@A0_10_2:
  MOV   AX,DX
  SHL   AX,2
  ADD   AL,[NSIDE_]
  SHL   AX,1
  MOV   SI,AX
  TEST  word [ESI+HANDO_],1
  JZ    @A0_10_3
  INC   CH

@A0_10_3:
  CMP   DL,[AGSUIT_]
  JNE   @A0_10_4
  TEST  word [ESI+HANDO_],2
  JZ    @A0_10_4
  INC   CH

@A0_10_4:
  DEC   DX
  JNS   @A0_10_2

  XOR   DX,DX
  MOV   DL,[AGSUIT_]
  SHL   DX,2
  ADD   DL,[NSIDE_]
  SHL   DX,1
  MOV   SI,DX                       { SI: POINTER TO AGSUIT OF NSIDE }

  MOV   DL,byte [EBX+NKEYCRD1_]     { DL: ALPHA1=HCP OF KEY CARD 1 AND KING }
  MOV   DH,byte [EBX+NKEYCRD2_]     { DH: ALPHA2=HCP OF KEY CARD 2 AND KING }
  ADD   CH,DH
  CMP   CH,5                        { 6+ KEY CARD (IMPOSSIBLE CASE) ? }
  JLE   @A0_10_6
  MOV   DH,DL                       { ALPHA2=ALPHA1 (IGNORE NKEYCRD2 CONDITION) }

@A0_10_6:
  SHL   DL,2
  SHL   DH,2
  CMP   DL,0
  JE    @A0_10_8
  TEST  word [ESI+HANDO_],2         { NSIDE HAS TRUMP KING ? }
  JNZ   @A0_10_8
  DEC   DL
  DEC   DH

@A0_10_8:
  CMP   byte [EBX+BNKING_],$FF
  JE    @A0_11
  ADD   DL, byte [EBX+BNKING_]
  ADD   DL, byte [EBX+BNKING_]
  ADD   DL, byte [EBX+BNKING_]
  ADD   DH, byte [EBX+BNKING_]
  ADD   DH, byte [EBX+BNKING_]
  ADD   DH, byte [EBX+BNKING_]

@A0_11:
  MOV   CL,DL                       { CL: ALPHA=HCP OF KEY CARD AND KING }
  CMP   DH, byte [EBX+BHCPMX_]      { ALPHA2 =< BHCPMX(P) ? }
  JG    @A0_12
  MOV   CL,DH                       { ADOPT NKEYCRD2 FOR MAXIMUM HCP CONDITION }

@A0_12:                             {** UPDATE MAXIMUM HCP CONDITION **}
  MOV   AL,CL
  ADD   AL,3
  CMP   AL, byte [EBX+BHCPMX_]
  JLE   @A0_12_1
  MOV   AL, byte [EBX+BHCPMX_]

@A0_12_1:
  CMP   AL, byte [EBX+HCPMX_]
  JLE   @A0_12_3
  MOV   byte [EBX+HCPMX_],AL        { HCPMX(P)=max(HCPMX(P), min(ALPHA+3,BHCPMX(P))) }

@A0_12_3:
  MOV   AL,CL
  ADD   AL,5
  CMP   AL, byte [EBX+BTPMX_]
  JLE   @A0_12_4
  MOV   AL, byte [EBX+BTPMX_]

@A0_12_4:
  CMP   AL, byte [EBX+TPMX_]
  JLE   @A0_12_6
  MOV   byte [EBX+TPMX_],AL         { TPMX(P)=max(TPMX(P), min(ALPHA+5,BTPMX(P))) }

@A0_12_6:
  CMP   byte [EBX+BNKING_],$FF      { BLACKWOOD 5NT ? }
  JE    @A0_14                      { 5NT SUPPOSES HIGHER NUMBER OF KEYCARDS }

@A0_12_8:                           {** UPDATE MINIMUM HCP CONDITION **}
  CMP   CL, byte [EBX+HCPMN_]
  JLE   @A0_12_9
  MOV   byte [EBX+HCPMN_],CL        { HCPMN(P)=max(HCPMN(P), ALPHA) }

@A0_12_9:
  CMP   CL, byte [EBX+TPMN_]
  JLE   @A0_13
  MOV   byte [EBX+TPMN_],CL         { TPMN(P)=max(TPMN(P), ALPHA) }

@A0_13:
  CMP   byte [EBX+BNKING_],$FF
  JE    @A0_14
                                    {** SET CSTAT IF BOTH HANDS HAVE ALL KING **}
  XOR   CH,CH                       { CH: NUMBER OF KING IN NSIDE }
  MOV   DX,3
                                    { CHECK NSIDE CARD,  DX: SUIT=3,2,1,0 }
@A0_13_1:
  CMP   DL,[AGSUIT_]                { DO NOT COUNT TRUMP KING IF RKCB }
  JE    @A0_13_2
  MOV   AX,DX
  SHL   AX,2
  ADD   AL,[NSIDE_]
  SHL   AX,1
  MOV   SI,AX
  TEST  word [ESI+HANDO_],2
  JZ    @A0_13_2
  INC   CH

@A0_13_2:
  DEC   DX
  JNS   @A0_13_1

  ADD   CH, byte [EBX+BNKING_]
  CMP   CH,4                        { COMBINED HANDS HAVE 4 KINGS ? }
  JE    @A0_13_4
  CMP   byte [EBX+NKEYCRD1_],$FF    { RKCB ? }
  JE    @A0_14
  CMP   CH,3                        { 3 KINGS IF RKCB ? }
  JE    @A0_13_4
  JMP   @A0_14

@A0_13_4:                           { SET KING EXISTING FLAG TO CSTAT }
  MOV   DX,3
                                    { DX: SUIT=3,2,1,0 }
@A0_13_6:
  MOV   AX,DX
  SHL   AX,2
  ADD   AL,[NSIDE_]
  SHL   AX,1
  MOV   SI,AX
  TEST  word [ESI+HANDO_],2         { NSIDE HAS KING ? }
  JNZ   @A0_13_8
  MOV   AX,DX
  MOV   CL,13
  MUL   CL
  ADD   AL,1
  MOV   SI,AX
  MOV   AL,[PSIDE_]
  MOV   byte [ESI+CSTAT_],AL        { SET PSIDE KING TO CSTAT }
  OR    byte [ESI+CSTAT_],4

@A0_13_8:
  DEC   DX
  JNS   @A0_13_6

@A0_14:
  MOV   AL, byte [EBX+HCPMN_]
  CMP   AL, byte [EBX+HCPMX_]
  JLE   @A0_14_2
  MOV   byte [EBX+HCPMX_],AL        { HCPMX(P)=max( HCPMX(P), HCPMN(P) ) }

@A0_14_2:
  MOV   AL, byte [EBX+TPMX_]
  CMP   AL, byte [EBX+HCPMX_]
  JGE   @A0_15
  MOV   AL, byte [EBX+HCPMX_]

@A0_15:
  CMP   AL, byte [EBX+TPMN_]
  JGE   @A0_16
  MOV   AL, byte [EBX+TPMN_]

@A0_16:
  MOV   byte [EBX+TPMX_],AL         { TPMX(P)=max( TPMX(P), HCPMX(P), TPMN(P) ) }
  MOV   [NOACE_],0                  { NOACE: 0 OR 4 ACE CHECK. }
                                    {        0=NOCHECK. 1=CHANGE 4 ACE TO NO ACE CONDITION }
  MOV   BL,[NSIDE_]                 { BX: NSIDE }
  XOR   BH,BH
  MOV   SI,3

 {*******  LOOP A  SI=3, 2, 1, 0  (SUIT)  ****** }

 {                                  SET CSTAT }
@A1:
  MOV   DI,SI
  SHL   DI,2
  ADD   DI,BX
  SHL   DI,1
  MOV   DX, word [EDI+HANDO_]       { DX: HANDO(NSIDE,SUIT) }
  XOR   CH,CH

 {*******  LOOP B  CH=0, 1, ..., 12  (CARD NO)  ****** }

@A1_1:
  SHR   DX,1
  JNC   @A1_3
  CMP   CH,0
  JNE   @A1_2
  INC   [NOACE_]                    { SET NUMBER OF NSIDE'S ACE TO NOACE. }

@A1_2:
  MOV   AX,SI
  MOV   CL,13
  MUL   CL
  ADD   AL,CH
  MOV   DI,AX
  MOV   byte [EDI+CSTAT_],BL        { SET NSIDE HAND TO CSTAT }
  OR    byte [EDI+CSTAT_],4

@A1_3:
  INC   CH
  CMP   CH,12
  JLE   @A1_1

 {******   END OF LOOP B  ******* }

  DEC   SI
  JS    @B1
  JMP   @A1

 {******   END OF LOOP A  ****** }

@B1:
  CMP   [NOACE_],0                  { SET NOACE FLAG. }
  JE    @B1_1
  MOV   [NOACE_],0
  MOV   BL,[NSIDE_]
  XOR   BH,BH
  CMP   byte [EBX+BNACE_],4
  JE    @B1_1
  MOV   [NOACE_],1

@B1_1:
  MOV   BL,[NSIDE_]
  XOR   BH,BH
  XOR   BX,1
  CMP   byte [EBX+BNACE_],$FF
  JNE   @B1_1_2
  CMP   byte [EBX+NKEYCRD1_],$FF
  JNE   @B1_1_2
  MOV   AX,[LIMITB_]                { LIMITBW=LIMITB }
  MOV   [LIMITBW_],AX
  JMP   @B1_1_3

@B1_1_2:
  MOV   AX,[LIMITB_]                { LIMITBW=2*LIMITB AFTER BLACKWOOD CONVENTION }
  MOV   [LIMITBW_],AX
  ADD   [LIMITBW_],AX

@B1_1_3:
  MOV   [LOOPB_],0
  MOV   [SAHDP_],$FFF

 {******   LOOP A  LOOPB=1,2,..,LIMITB     HAND GENERATION TRIAL LOOP ********* }

@RANLP:
  INC   [LOOPB_]
  MOV   AX,[LOOPB_]
  CMP   AX,[LIMITBW_]
  JLE   @LOOP0
  JMP   @MAKEHAND

@LOOP0:
  MOV   AX,[LIMITBW_]
  SHR   AX,1
  CMP   AX,[LOOPB_]                 { THE LAST HALF TRIALS ? }
  JGE   @LOOP2
                                    { / SET WIDER RANGE FOR PARTNER'S HAND / }
  XOR   BX,BX
  MOV   BL,[PSIDE_]                 { PARTNER SIDE }

  MOV   AL, byte [EBX+NSUITMN_]     { NSUITMNO(PARTNER,SUIT) = NSUITMN(PARTNER,SUIT) }
  MOV   byte [EBX+NSUITMNO_],AL
  MOV   AL, byte [EBX+NSUITMN_+4]
  MOV   byte [EBX+NSUITMNO_+4],AL
  MOV   AL, byte [EBX+NSUITMN_+8]
  MOV   byte [EBX+NSUITMNO_+8],AL
  MOV   AL, byte [EBX+NSUITMN_+12]
  MOV   byte [EBX+NSUITMNO_+12],AL
  MOV   AL, byte [EBX+HCPMN_]       { HCPMNO(PARTNER) = HCPMN(PARTNER) }
  MOV   byte [EBX+HCPMNO_],AL

  MOV   AL, byte [EBX+NSUITMN_]     { NSUITMN(PARTNER,SUIT) =  }
  ADD   AL, byte [EBX+PSUITMN_]     { (NSUITMN(PARTNER,SUIT)+PSUITMN(PARTNER,SUIT))/2 }
  SHR   AL,1
  MOV   byte [EBX+NSUITMN_],AL
  MOV   AL, byte [EBX+NSUITMN_+4]
  ADD   AL, byte [EBX+PSUITMN_+4]
  SHR   AL,1
  MOV   byte [EBX+NSUITMN_+4],AL
  MOV   AL, byte [EBX+NSUITMN_+8]
  ADD   AL, byte [EBX+PSUITMN_+8]
  SHR   AL,1
  MOV   byte [EBX+NSUITMN_+8],AL
  MOV   AL, byte [EBX+NSUITMN_+12]
  ADD   AL, byte [EBX+PSUITMN_+12]
  SHR   AL,1
  MOV   byte [EBX+NSUITMN_+12],AL
  MOV   AL, byte [EBX+HCPMN_]       { HCPMN(PARTNER) = (HCPMN(PARTNER)+PHCPMN(PARTNER))/2 }
  ADD   AL, byte [EBX+PHCPMN_]
  SHR   AL,1
  MOV   byte [EBX+HCPMN_],AL
                                    { / END OF SET WIDER RANGE FOR PARTNER'S HAND / }

@LOOP2:
  CALL  asm_RNDHND
  CALL  asm_CLHDP
  CALL  asm_HANDI                   { GET RNKR(4,4) }
  CALL  asm_PLYTRK


  MOV   AX,[LIMITBW_]
  SHR   AX,1
  CMP   AX,[LOOPB_]                 { THE LAST HALF TRIALS ? }
  JGE   @LOOP4
                                    { / RESET WIDER RANGE FOR PARTNER'S HAND / }
  XOR   BX,BX
  MOV   BL,[PSIDE_]                 { PARTNER SIDE }

  MOV   AL, byte [EBX+NSUITMNO_]    { NSUITMN(PARTNER,SUIT) = NSUITMNO(PARTNER,SUIT) }
  MOV   byte [EBX+NSUITMN_],AL
  MOV   AL, byte [EBX+NSUITMNO_+4]
  MOV   byte [EBX+NSUITMN_+4],AL
  MOV   AL, byte [EBX+NSUITMNO_+8]
  MOV   byte [EBX+NSUITMN_+8],AL
  MOV   AL, byte [EBX+NSUITMNO_+12]
  MOV   byte [EBX+NSUITMN_+12],AL
  MOV   AL, byte [EBX+HCPMNO_]      { HCPMN(PARTNER) = HCPMNO(PARTNER) }
  MOV   byte [EBX+HCPMN_],AL

@LOOP4:
  XOR   CX,CX                       { CX: DIFFERENCE FACTOR FROM GIVEN CONDITION. }

  MOV   AL,[NSIDE_]
  CMP   AL,[OPENSIDE_]              { OPEN SIDE IS CURRENT SIDE ? }
  JE    @CHECKL0
  ADD   CL,[OPLENCHK_]              { OPLENCHK=2 IF OPENER HAS LONGER SUIT THAN OPENING SUIT }

 {  *****  CHECK SUIT LENGTH  ***** }

@CHECKL0:
  MOV   BX,15                       { BX: (I,J) }

@CHECKL:
  MOV   AL,BL
  AND   AL,3
  CMP   AL,[NSIDE_]                 { NSIDE ? }
  JE    @CLLOOP
  MOV   AL, byte [EBX+NSUITR_]      { AL=SUIT LENGTH }
  CMP   AL, byte [EBX+NSUITMN_]
  JL    @CLMIN2
  CMP   AL, byte [EBX+NSUITMX_]
  JG    @CLMAX2
  JMP   @CLLOOP

@CLMIN2:
  MOV   DL, byte [EBX+NSUITMN_]
  SUB   DL,AL
  XOR   DH,DH
  SHL   DX,1
  ADD   CX,DX                       { CX : 2*(NSUITMN - NSUITR) }
  MOV   AL,BL
  AND   AL,3
  CMP   AL,[PSIDE_]
  JNE   @CLLOOP
  ADD   CX,DX                       { CX : 4*(NSUITMN - NSUITR) IF PARTNER }
  JMP   @CLLOOP

@CLMAX2:
  MOV   DL, byte [EBX+NSUITMX_]
  SUB   AL,DL
  XOR   AH,AH
  SHL   AX,1
  ADD   CX,AX                       { CX : 2*(NSUITR - NSUITMX) }
  MOV   DL,BL
  AND   DL,3
  CMP   DL,[PSIDE_]
  JNE   @CLLOOP
  ADD   CX,AX                       { CX : 4*(NSUITR - NSUITMX) IF PARTNER }

@CLLOOP:
  DEC   BX
  JNS   @CHECKL

 {  *****  CHECK  HCP  ***** }

  MOV   BX,3                        { BX: (I) }

@CHECKH:
  CMP   BL,[NSIDE_]                 { NSIDE ? }
  JE    @CHLOOP
  MOV   AL, byte [EBX+HCPR_]        { AL=HCPR }

  CMP   BL,[PSIDE_]
  JNE   @CHMIN1
  CMP   byte [EBX+PERSON_],0
  JNE   @CHMIN1
  CMP   AL, byte [EBX+QHCPMN_]
  JGE   @CHMIN1
  MOV   DL, byte [EBX+QHCPMN_]
  SUB   DL,AL
  XOR   DH,DH
  SHL   DX,2
  ADD   CX,DX                       { CX: 4*(QHCPMN - HCPR) IF PARTNER AND COMPUTER }

@CHMIN1:
  CMP   AL, byte [EBX+HCPMN_]
  JL    @CHMIN5

  MOV   DL, byte [EBX+HCPMX_]
  INC   DL
  CMP   DL, byte [EBX+BHCPMX_]
  JLE   @CHMIN3
  MOV   DL, byte [EBX+BHCPMX_]

@CHMIN3:
  CMP   BL,[PSIDE_]                 { CHECK min(HCPMX+1,BHCPMX) IF PARTNER }
  JE    @CHMAX1

  MOV   DL, byte [EBX+HCPMX_]
  INC   DL
  CMP   DL, byte [EBX+OHCPMX_]      { CHECK min(HCPMX+1,OHCPMX) IF OPPONENTS }
  JLE   @CHMAX1
  MOV   DL, byte [EBX+OHCPMX_]
  JMP   @CHMAX1

@CHMIN5:
  MOV   DL, byte [EBX+HCPMN_]
  SUB   DL,AL
  XOR   DH,DH
  ADD   CX,DX                       { CX: HCPMN - HCPR  IF OPPONENTS }
  CMP   BL,[PSIDE_]
  JNE   @CHLOOP
  ADD   CX,DX                       { CX: 2*(HCPMN - HCPR) IF PARTNER }
  JMP   @CHLOOP

@CHMAX1:
  CMP   AL,DL
  JG    @CHMAX2
  JMP   @CHLOOP

@CHMAX2:
  SUB   AL,DL
  XOR   AH,AH
  ADD   CX,AX                       { CX: HCPR - OHCPMX IF OPPONENTS }
  CMP   BL,[PSIDE_]
  JNE   @CHLOOP
  ADD   CX,AX                       { CX: 2*(HCPR - BHCPMX) IF PARTNER }

@CHLOOP:
  DEC   BX
  JNS   @CHECKH

 {  *****  CHECK  TP  ***** }

  MOV   BX,3                        { BX: (I) }

@CHECKT:
  CMP   BL,[NSIDE_]                 { NSIDE ? }
  JE    @CTLOOP
  MOV   AL, byte [EBX+DPR_]
  CMP   [BLEVEL_],2
  JG    @CTMIN1
  CMP   AL,0
  JE    @CTMIN1
  DEC   AL                          { DP=DPR-1 IF BLEVEL=<2 AND DPR>0 }
                                    {   =DPR   OTHERWISE              }
@CTMIN1:
  ADD   AL, byte [EBX+HCPR_]        { AL: TP=HCP+DP+LPT }
  XOR   DL,DL                       { DL: LTP }
  CMP   byte [PLYTRK_+EBX],8        { LESS THAN 4 PLAYING TRK ? }
  JL    @CTMIN3
  MOV   AH, byte [HCPR_+EBX]
  ADD   AH, byte [HCPR_+EBX]
  ADD   AH, byte [HCPR_+EBX]
  SHR   AH,2
  MOV   DL, byte [PLYTRK_+EBX]
  SUB   DL,AH
  DEC   DL
  JS    @CTMIN2
  SHR   DL,1                        { LPT=(PLYTRK-3*HCP/4-1)/2 }
  JMP   @CTMIN3

@CTMIN2:
  XOR   DL,DL

@CTMIN3:
  ADD   AL,DL                       { ADD LPT TO TP }

                                    { /CHECK 9+ FIT/ }
  MOV   DH,BL                       { DH: SIDE }
  MOV   DL,3                        { DL: SUIT }

@CTMIN4:
  MOV   BL,DL
  SHL   BX,2
  ADD   BL,DH
  MOV   AH, byte [EBX+NSUITR_]
  XOR   BX,1
  ADD   AH, byte [EBX+BSUITMN_]
  SUB   AH, byte [EBX+DFITFLG_]
  CMP   AH,8
  JLE   @CTMIN6
  SUB   AH,8
  ADD   AL,AH                        { ADD 9+FIT TO TP }

@CTMIN6:
  DEC   DL
  JNS   @CTMIN4
  MOV   BL,DH                        { RECOVER BX }

  CMP   AL, byte [EBX+TPMN_]
  JL    @CTMIN9

  MOV   DL, byte [EBX+BTPMX_]
  CMP   BL,[PSIDE_]                  { CHECK BTPMX IF PARTNER }
  JE    @CTMAX1
  MOV   DL, byte [EBX+OTPMX_]        { CHECK OTPMX IF OPPONENTS }
  JMP   @CTMAX1

@CTMIN9:
  MOV   DL, byte [EBX+TPMN_]
  SUB   DL,AL
  XOR   DH,DH
  ADD   CX,DX                       { CX: TPMN - TP }
  CMP   BL,[PSIDE_]
  JNE   @CTLOOP
  ADD   CX,DX                       { CX: 2*(TPMN - TP) IF PARTNER }
  JMP   @CTLOOP

@CTMAX1:
  CMP   AL, DL
  JG    @CTMAX2
  JMP   @CTLOOP

@CTMAX2:
  SUB   AL,DL
  XOR   AH,AH
  ADD   CX,AX                       { CX: TP - OTPMX  IF OPPONENTS }
  CMP   BL,[PSIDE_]
  JNE   @CTLOOP
  ADD   CX,AX                       { CX: 2*(TP - BTPMX) IF PARTNER }

@CTLOOP:
  DEC   BX
  JNS   @CHECKT

 {  *****  CHECK  DP  ***** }

  MOV   BX,3                        { BX: (I) }

@CHECKD:
  CMP   BL,[NSIDE_]                 { NSIDE ? }
  JE    @CDLOOP
  MOV   AL, byte [EBX+DPR_]
  CMP   AL, byte [EBX+BDPMN_]
  JL    @CDMIN2
  CMP   AL, byte [EBX+BDPMX_]
  JG    @CDMAX2
  JMP   @CDLOOP

@CDMIN2:
  MOV   DL, byte [EBX+BDPMN_]
  SUB   DL,AL
  XOR   DH,DH
  ADD   CX,DX                       { CX: DPMN - DPR }
  CMP   BL,[PSIDE_]
  JNE   @CDLOOP
  ADD   CX,DX                       { CX: 2*(DPMN - DPR) IF PARTNER }
  JMP   @CDLOOP

@CDMAX2:
  MOV   DL, byte [EBX+BDPMX_]
  SUB   AL,DL
  XOR   AH,AH
  ADD   CX,AX                       { CX: DPR - DPMX }
  CMP   BL,[PSIDE_]
  JNE   @CDLOOP
  ADD   CX,AX                       { CX: 2*(DPR - DPMX) IF PARTNER }

@CDLOOP:
  DEC   BX
  JNS   @CHECKD


 {  *****  CHECK  NUMBER OF ACE  ***** }

  MOV   BX,3                        { BX: (SIDE I) }

@CHECKA:
  MOV   DL, byte [EBX+BNACE_]       { DL=ACE CONDITION. }
  CMP   DL,$FF
  JE    @CALOOP
  CMP   DL,4
  JNE   @CACE1
  CMP   [NOACE_],1
  JNE   @CACE1
  XOR   DL,DL                       { REGARDE 4 ACE AS NO ACE. }

@CACE1:
  MOV   AL, byte [EBX+NACER_]
  CMP   DL,AL
  JE    @CALOOP
  JL    @CACE2
  SUB   DL,AL
  JMP   @CACE3

@CACE2:
  SUB   AL,DL
  MOV   DL,AL

@CACE3:
  XOR   DH,DH
  SHL   DX,4
  ADD   CX,DX                       { CX: 16*(BNACE - NACER) }

@CALOOP:
  DEC   BX
  JNS   @CHECKA

 {  *****  CHECK  NUMBER OF KING  ***** }

  MOV   BX,3                        { BX: (SIDE I) }

@CHECKK:
  MOV   DL, byte [EBX+BNKING_]      { DL=KING CONDITION. }
  CMP   DL,$FF
  JE    @CKLOOP
  CMP   [AGSUIT_],4                 { RKCB BUT AGREED SUIT IS UNKNOWN ? }
  JE    @CKLOOP

  MOV   AL, byte [EBX+NKINGR_]
  SUB   AL, byte [EBX+TKINGR_]      { EXCLUDE TRUMP KING IF RKCB }
  CMP   DL,AL
  JE    @CKLOOP
  JL    @CKING2
  SUB   DL,AL
  JMP   @CKING3

@CKING2:
  SUB   AL,DL
  MOV   DL,AL

@CKING3:
  XOR   DH,DH
  SHL   DX,3
  ADD   CX,DX                       { CX: 8*(BNKING - NKINGR) }

@CKLOOP:
  DEC   BX
  JNS   @CHECKK

 {  *****  CHECK  NUMBER OF KEYCARD  ***** }

  MOV   BX,3                        { BX: (SIDE I) }

@CHECKKEY:
  CMP   [AGSUITW_],$FF              { NO KEYCARD CONDITION ? }
  JE    @CKEYLOOP
  CMP   byte [EBX+NKEYCRD1_],$FF
  JE    @CKEYLOOP
  MOV   AL, byte [EBX+QUEENFLG_]    { CHECK TRUMP QUEEN }
  CMP   AL,$FF
  JE    @CKEY1
  CMP   AL, byte [EBX+TQUEENR_]
  JE    @CKEY1
  ADD   CX,16                       { CX: 16 }

@CKEY1:
  MOV   AL, byte [EBX+NACER_]
  ADD   AL, byte [EBX+TKINGR_]
  CMP   AL, byte [EBX+NKEYCRD1_]
  JE    @CKEYLOOP
  CMP   AL, byte [EBX+NKEYCRD2_]
  JE    @CKEYLOOP

@CKEY2:
  MOV   AH,AL
  MOV   DL, byte [EBX+NKEYCRD1_]
  CMP   DL,AH
  JGE   @CKEY3
  XCHG  AH,DL

@CKEY3:
  SUB   DL,AH
  MOV   DH, byte [EBX+NKEYCRD2_]
  CMP   DH,AL
  JGE   @CKEY4
  XCHG  AL,DH

@CKEY4:
  SUB   DH,AL
  CMP   DL,DH
  JLE  @CKEY5
  MOV   DL,DH

@CKEY5:
  XOR   DH,DH
  SHL   DX,4
  ADD   CX,DX                       { CX: 16 * min(NKEYCARD - NKEYCRD1, }
                                    {             NKEYCARD - NKEYCRD2) }
@CKEYLOOP:
  DEC   BX
  JNS   @CHECKKEY

 {  *****  CHECK  TOTAL NUMBER OF ACE OR KEYCARD  *****             }
 {         WHEN GRANDSLAM TRY (5NT OR TRUMP QUEEN ASKING) HAS DONE, }
 {         BOTH SIDES HAVE ALL ACES OR KEYCARDS                     }

  MOV   BX,3                        { BX: (SIDE I) }

@CHECKTCON:
  CMP   byte [EBX+BNKING_],$FF      { 5NT KING ASKING HAS DONE ? }
  JNE   @CTCON2
  CMP   byte [EBX+QUEENFLG_],$FF    { TRUMP QUEEN ASKING HAS DONE ? }
  JE    @CTCON1
  CMP   [FQASK_],3
  JGE   @CTCON2

@CTCON1:
  DEC   BX
  JNS   @CHECKTCON
  JMP   @CHECKST0

@CTCON2:
  SHR   BX,1
  SHL   BX,1                        { BX: BASE POINTER TO SIDES THAT HAVE ALL CONTROLS }
  CMP   [AGSUIT_],$FF               { NON RKCB ? }
  JE    @CTCON5
  CMP   [AGSUIT_],4                 { RKCB BUT AGREED SUIT IS UNKNOWN ? }
  JE    @CTCON5
                                    { / RKCB / }
  MOV   AL, byte [EBX+NACER_]
  ADD   AL, byte [EBX+NACER_+1]
  ADD   AL, byte [EBX+TKINGR_]
  ADD   AL, byte [EBX+TKINGR_+1]
  CMP   AL,5                        { COMBINED SIDES HAS ALL KEY CARDS ? }
  JE    @CHECKST0
  ADD   CX,16                       { CX: 16 }
  JMP   @CHECKST0

@CTCON5:                            { / SIMPLE BLACK WOOD / }
  MOV   AL, byte [EBX+NACER_]
  ADD   AL, byte [EBX+NACER_+1]
  CMP   AL,4                        { COMBINED SIDES HAS ALL ACES ? }
  JE    @CHECKST0
  ADD   CX,16                       { CX: 16 }

 {  *****  CHECK  STOPPER  ***** }

@CHECKST0:
  MOV   DX,15                       { DX: (I,J) }

@CHECKST1:
  MOV   BX,DX
  CMP   byte [EBX+BSUITMN_],1       { BID NATURAL NOTRUMP ? }
  JNE   @CHECKST9
  CMP   byte [EBX+PSUITMN_],0
  JNE   @CHECKST9
  XOR   BX,1
  CMP   byte [EBX+BSUITMN_],2       { PARTNER GUARANTEE 2+CARD ? }
  JGE   @CHECKST9
  XOR   BX,2
  CMP   byte [EBX+BSUITMN_],4       { OPP'S REAL SUIT ? }
  JGE   @CHECKST3
  XOR   BX,1
  CMP   byte [EBX+BSUITMN_],4
  JL    @CHECKST9

@CHECKST3:
  MOV   BX,DX
  SHL   BX,1
  TEST  word [EBX+RNKR_],1          { ACE ? }
  JNZ   @CHECKST9
  TEST  word [EBX+RNKR_],2          { KING ? }
  JNZ   @CHECKST5
  TEST  word [EBX+RNKR_],4          { QUEEN ? }
  JZ    @CHECKST8
                                    { Qxx ? }
  SHR   BX,1
  CMP   byte [EBX+NSUITR_],3
  JGE   @CHECKST9
  JMP   @CHECKST8

@CHECKST5:                          { Kx ? }
  SHR   BX,1
  CMP   byte [EBX+NSUITR_],2
  JGE   @CHECKST9

@CHECKST8:
  INC   CX                          { CX=CX+2 IF NO STOPPER }
  INC   CX

@CHECKST9:
  DEC   DX
  JNS   @CHECKST1

 { ******  IF OPPS PREEMPT, THERE IS 9+FIT  ******* }

  MOV   DL,3                        { DL: SUIT NO. }
  XOR   BX,BX

@PREEMPT1:                          { OPPS HAVE FIT ? }
  MOV   BL,DL
  SHL   BX,2
  ADD   BL,[NSIDE_]
  XOR   BX,2
  CMP   byte [EBX+BSUITMN_],0
  JE    @PREEMPT2
  MOV   AL, byte [EBX+BSUITMN_]
  XOR   BX,1
  CMP   byte [EBX+BSUITMN_],0
  JE    @PREEMPT2
  ADD   AL, byte [EBX+BSUITMN_]
  CMP   AL,8
  JGE   @PREEMPT3

@PREEMPT2:
  DEC   DL
  JNS   @PREEMPT1
  JMP   @CHECKHS1

@PREEMPT3:                          { DL: FIT SUIT }
  MOV   BL,[NBID_]                  { BL=NBID-1, ..., 0 }

@PREEMPT4:
  DEC   BL
  JS    @CHECKHS1
  MOV   AL, byte [EBX+BIDSEQ1_]
  MOV   AH,[NSIDE_]
  SHR   AL,1
  SHR   AH,1
  CMP   AL,AH                       { OPPS BID ? }
  JE    @PREEMPT4
  CMP   DL, byte [EBX+BIDSEQ2_]
  JNE   @PREEMPT4

  MOV   DH, byte [EBX+BIDSEQ3_]     { DH: OPPS FIT LEVEL }
  XOR   BX,BX
  MOV   BL,[NSIDE_]
  MOV   AL, byte [EBX+HCPR_]
  XOR   BX,1
  ADD   AL, byte [EBX+BHCPMN_]      { AL: MINIMUM HCP OF OUR SIDE }
  CMP   DH,3
  JL    @CHECKHS1
  CMP   AL,22                       { TOTAL 22HCP AND OPP BID 3 LEVEL ? }
  JGE   @PREEMPT5
  CMP   DH,4
  JL    @CHECKHS1
  CMP   AL,21                       { TOTAL 21HCP AND OPP BID 4 LEVEL ? }
  JGE   @PREEMPT5
  CMP   DH,5
  JL    @CHECKHS1
  CMP   AL,20                       { TOTAL 20HCP AND OPP BID 5 LEVEL ? }
  JGE   @PREEMPT5
  JMP   @CHECKHS1

@PREEMPT5:
  XOR   BX,BX
  MOV   BL,DL
  SHL   BX,2
  ADD   BL,[NSIDE_]
  XOR   BX,2
  MOV   AL, byte [EBX+NSUITR_]
  XOR   BX,1
  ADD   AL, byte [EBX+NSUITR_]
  CMP   AL,9
  JGE   @CHECKHS1
  INC   CX                          { CX=CX+2 IF 8 OR LESS FIT }
  INC   CX

 { ******  CHECK BIDDING RULE HISTORY TABLE  ******* }

@CHECKHS1:
  PUSH  CX
  CALL  asm_HANDO
  MOV   [CHKFLG_],0                 { CHKFLG: 0=CALL FROM HGENB }
  CALL  asm_CHKHIS                  { CHKHIS IS DONE FOR PARTNER AND OPPONENTS }
  POP   CX
  ADD   CX,[FITRULE_]
  ADD   CX,[FITRULE_]
  ADD   CX,[FITRULE_]
  ADD   CX,[FITRULE_]
  ADD   CX,[FITRULE_]
  ADD   CX,[FITRULE_]

 { ******  CHECK TOTAL CONDITION  ******* }

  CMP   CX,0                        {  DIFFERENCE FACTOR = 0 ? }
  JE    @FOUND

  CMP   CX,[SAHDP_]                 { CX > MINIMUM DIFFERENCE FACTOR }
  JL    @CHANGE
  JMP   @RANLP

@CHANGE:
  XCHG  CX,[SAHDP_]
  MOV   [FLAG_],1
  MOV   ESI,offset RHND_            { RHNDW(13,4) <- RHND(13,4) }
  MOV   EDI,offset RHNDW_
  MOV   ECX,13
  REP   MOVSD
  XOR   ESI,ESI
  XOR   EDI,EDI
  JMP   @RANLP

 {  *****  END OF LOOP A  ********************************************* }

@FOUND:
  MOV   [FLAG_],0                   { ** FIND HAND ON CONDITION ** }

  MOV   ESI,offset RHND_            { RHNDW(13,4) <- RHND(13,4) }
  MOV   EDI,offset RHNDW_
  MOV   ECX,13
  REP   MOVSD
  XOR   ESI,ESI
  XOR   EDI,EDI

@MAKEHAND:
  MOV   ESI,offset RHNDW_           { RHNW(13,4) <- RHNDW(13,4) }
  MOV   EDI,offset RHND_
  MOV   ECX,13
  REP   MOVSD
  XOR   ESI,ESI
  XOR   EDI,EDI

  CALL  asm_HANDI

  MOV   ESI,offset RNKR_             { HAND(4,4) <- RNKR(4,4) }
  MOV   EDI,offset HAND_
  MOV   ECX,8
  REP   MOVSD
  XOR   ESI,ESI
  XOR   EDI,EDI
  RET

 end;
end;
