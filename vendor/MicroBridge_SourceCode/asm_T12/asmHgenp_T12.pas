procedure asm_HGENP;

{$I asmPlytrk_T12}
{$I asmHeval_T12}
{$I asmSertbl_T12}
{$I asmChkhis_T12}
{$I asmHandi_T12}
{$I asmHando_T12}
{$I asmClhdp_T12}
{$I asmRndhnd_T12}

{***********************************************************************

  FUNCTION:   HAND GENERATION FOR PLAY.

  INPUT:  BHCPMN_[0..3]         --- HAND CONDITION DERIVED FROM
          BHCPMX_[0..3]             BIDDING INFORMATION.
          BTPMN_[0..3]              BHCPMN(I):    Side I
          BTPMX_[0..3]
          BNACE_[0..3]
          BDPMN_[0..3]
          BDPMX_[0..3]

          PSUITMN_[0..3,0..3]   --- HAND CONDITION FOR PLAY STAGE
          PSUITMX_[0..3,0..3]
          PHCPMN_[0..3]
          PTPMN_[0..3]

          QSUITMN_[0..3,0..3]   --- SURE HAND CONDITION FOR PLAY STAGE
          QSUITMX_[0..3,0..3]
          QHCPMN_[0..3]
          QHCPMX_[0..3]

          NKEYCRD1_[0..3]       --- NUMBER OF KEY CARDS 1. $FF=NO CONDITION
          NKEYCRD2_[0..3]       --- NUMBER OF KEY CARDS 2. NKEYCRD1 OR NKEYCRD2
                                    SET NKEYCRD1=NKEYCRD2 IF THERE IS ONE KEY CARD CONDITION
          AGSUIT_               --- AGREED SUIT NO. $FF=RKCB 4NT HAS NOT BEEN CALLED.
                                    ** Computer Tournament only **
                                    4=RKCB 4NT HAS CALLED BUT NO AGREED SUIT.
                                      AT THE AUCTION STAGE, IGNORE THE CONDITION.
                                      AT THE PLAY STAGE, TRUMP IS AGREED SUIT.
                                      WHEN NOTRUMP, IGNORE THE CONDITION.

          LIMITP_ (word)        --- Upper Limit of Hand Generation (PLAY)

                                    ===== SIGNAL SETTINGS =============

          LEADAK_               --- 0=LEAD King FROM AK COMBINATION
                                    1=LEAD Ace  FROM AK COMBINATION (O.L. ONLY)
          UPDWNA_               --- UPSIDE-DOWN (ATTITUDE) 0=OFF, 1=ON
          UPDWNC_                   UPSIDE-DOWN (COUNT SIGNAL) 0=OFF, 1=ON
          LENLEADN_             --- LENGTH LEAD (NOTRUMP CONTRACT)
                                    0=4TH BEST, 1=3RD AND LOWEST, 2=Parity
          LENLEADT_             --- LENGTH LEAD (TRUMP CONTRACT)
                                    0=4TH BEST, 1=3RD AND LOWEST, 2=Parity

          TRSTSIGN_             --- PARAMETER FOR MiniBRIDGE
                                    0=DECLARERE AND DEFENDER DOES NOT TRUST ANY SIGNALS
                                    1=DECLARERE AND DEFENDER TRUST BASIC SIGNALS
          TRSTHONO_             --- DECLARERE TRUST HONOUR LEAD SIGNAL
          TRSTLENG_                 DECLARERE TRUST LENGTH LEAD SIGNAL
          TRSTATTI_             --- DECLARERE TRUST ATTITUDE SIGNAL
          TRSTCOUN_                 DECLARERE TRUST COUNT SIGNAL

          S3LEADN_              --- LEAD FROM xxx (NOTRUMP CONTRACT)
                                    0=TOP, 1=2nd, 2=3rd
          S3LEADT_              --- LEAD FROM xxx (TRUMP CONTRACT)
                                    0=TOP, 1=2nd, 2=3rd
          S4LEADN_              --- LEAD FROM xxxx (NOTRUMP CONTRACT)
                                    0=TOP, 1=2nd, 2=SAME AS LENGTH LEAD
          S4LEADT_              --- LEAD FROM xxxx (TRUMP CONTRACT)
                                    0=TOP, 1=2nd, 2=SAME AS LENGTH LEAD
          S5LEADN_              --- LEAD FROM xxxxx.. (NOTRUMP CONTRACT)
                                    0=TOP, 1=2nd, 2=SAME AS LENGTH LEAD
          S5LEADT_              --- LEAD FROM xxxxx.. (TRUMP CONTRACT)
                                    0=TOP, 1=2nd, 2=SAME AS LENGTH LEAD

          ZEROTWON_             --- ZERO OR TWO HIGHER LEADS (NOTRUMP CONTRACT)
                                    0=OFF, 1=ON
          ZEROTWOT_             --- ZERO OR TWO HIGHER LEADS (TRUMP CONTRACT)
                                     0=OFF, 1=ON

                                   / OPTIONS FOR COMPUTER TOURNAMENTS /
                                   / TO UNDERSTAND OPONENTS' LEADS    /

          RUSINOWN_             --- RUSINOW LEADS (NOTRUMP CONTRACT)
                                     0=OFF,  1=ON ONLY WHEN O.L., 2=ON
          RUSINOWT_             --- RUSINOW LEADS (TRUMP CONTRACT)
                                     0=OFF,  1=ON ONLY WHEN O.L., 2=ON

          L10CONVN_             --- 10 LEAD  (NOTRUMP CONTRACT)
                                    0=STANDARD, 1=CONVENTIONAL
          L10CONVT_             --- 10 LEAD  (TRUMP CONTRACT)
                                    0=STANDARD, 1=CONVENTIONAL
          LEADHXX_              --- LEAD FROM Hxx (1 HONOR AND TWO SMALL)
                                    0=3RD, 1=2ND
          EXLEADXXXX_           --- EXCEPTIONAL LEAD FROM xxxx
                                    (1) LEAD 2ND FROM 9xxx (vs SUIT & NT)
                                    (2) LENGTH LEAD FROM xxxx IF PARTNER'S SUIT (vs NT)
                                    0=OFF, 1=ON; VALID ONLY WHEN S4LEADN_=0

                                    ===== SIGNAL RELATED VARIABLE =============
          XLEAD_[0..3]
          XCARD_[0..3]
          HLEAD_[0..3]
          HCARD_[0..3]
          K2LEAD_[0..3]
          K2CARD_[0..3]
          L2LEAD_[0..3]
          L2CARD_[0..3]
          DFSIGN_[0..3]
          DFCARD_[0..3]
          CNTSIG1_[0..3]
          CNTCARD1_[0..3]
          CNTSIG2_[0..3]
          CNTCARD2_[0..3]
          MHCARD_[0..3]
          MHSIDE_[0..3]
          RTRNLEAD_[0..3]
          RTRNCARD_
          RTRNLOW_
          OLSUIT_:              --- OPENING LEAD SUIT

                                    ===== OTHERS ==============================

          TRK_T12                  --- THE REST OF THE TRICKS AT THE END OF SEARCH
          LEADP_T12                --- LEAD SIDE AT THE START OF SEARCH
          NTURN_T12                --- TURN NO. OF THE 1ST PLAYER OF THE TRICK
          PSUIT_T12[0..3]          --- PSUIT(I): SUIT NO. OF PLAYED CARD, SIDE I
          PRNK_T12[0..3]           --- RANK(I):  RANK OF PLAYED CARD, SIDE I

          VOIDMK_[0..3,0..3]    --- VOIDMK(I,J): THE SUIT J OF SIDE I IS KNOWN
                                                 VOID ?  NO=0,  YES=1
          LASTPLAY_[0..3,0..3]  --- LASTPLAY(I,J): 0=NOT PLAYED (SIDE I, SUIT J)
                                                   1=LAST PLAY IS SUIT LEAD
                                                   2=LAST PLAY IS SUIT FOLLOW
                                                   3=LAST PLAY IS DISCARD

          REMC_[0..3]           --- REMAINING CARD TABLE AT THE START OF
                                    A TRICK. UPDATED AT THE END OF TRICK.

          NSUITORG_[0..3,0..3]  --- ORIGINAL HAND TABLE WHEN DUMMY IS OPENED.
          RNKO_[0..3,0..3]      --- ORIGINAL HAND TABLE AT THE START OF TRICK.
          (word)                !!! DO NOT USE HIDE SIDE INFOMATION OF ORIGINAL HAND !!!

          PCSTAT_[0..12,0..3]   --- CARD STATUS TABLE
          DCLSUIT1_
          DCLSUIT2_
          AKQASUM_[0..3]
          AKQCARD_[0..3]
          DRPSIDE_[0..3]
          DRPSUIT1_[0..3]
          DRPSUIT2_[0..3]
          DECLS_                --- DECLARER SIDE NO.
          DUMMY_
          TSUIT_                --- TRUMP SUIT NO.

          USEINFO_T12              --- 1=Use bid info. and signal info.
                                    0=Weaken bid info. ignore signal info.

  OUTPUT: NTP_T12[0..3]            --- GENERATED HAND TABLE AT THE START OF TRICK.
          NSUITP_T12[0..3,0..3]
          RNKP_T12[0..3,0..3] (word)

 *********************************************************************** }
begin
 asm

  CLD
  MOV   [DEALTRIAL_T12],1              { DEALTRIAL: 1=FIRST TRIAL }
                                    {            2=SECOND TRIAL WHEN SUITABLE }
@X0:                                {               HAND CAN NOT BE DEALT.    }
  MOV   CL,[NTURN_T12]
  XOR   BX,BX

@X1:
  MOV   BL,[LEADP_T12]
  SHL   BX,2
  ADD   BL,CL
  MOV   BL, byte [EBX+SIDE_]        { BX: SIDE NUMBER ON UNPLAYED HAND }
  MOV   byte [EBX+PSUIT_T12],$F        { SET UNPLAYED MARK. }
  INC   CL
  CMP   CL,3
  JLE   @X1

  MOV   BL,[LEADP_T12]
  SHL   BX,2
  ADD   BL,[NTURN_T12]
  MOV   DL, byte [EBX+SIDE_]        { PLSIDE: SIDE NO. OF NTURN }
  MOV   [PLSIDE_T12],DL

  MOV   AL,[TRK_T12]
  INC   AL
  MOV   [NSCARD_T12],AL

 {    **** SET SUIT LENGTH AND POINT RANGE **** }

  MOV   SI,3                        { SI: SIDE NO. }

@X1_0:
  MOV   AL,[AGSUIT_]
  MOV   [AGSUITW_T12],AL               { SET AGSUITW FOR CLHDP }
  CMP   AL,4
  JNE   @X1_0A
  MOV   AL,[TSUIT_]
  MOV   [AGSUITW_T12],AL               { AGSUITW=TSUIT IF AGSUIT=4 }
  CMP   AL,4
  JNE   @X1_0A
  MOV   [AGSUITW_T12],$FF

@X1_0A:
  XOR   AX,AX
  MOV   AL,[PLSIDE_T12]
  AND   AL,2
  CMP   SI,AX                       { SI IS PLSIDE OR ITS PARTNER? }
  JE    @X1_1
  INC   AX
  CMP   SI,AX
  JE    @X1_1
                                    {/ NOT A PLSIDE PAIR /}
  MOV   DL,1                        { DL: BETA1=1 }
  MOV   DH,2                        { DH: BETA2=2 }
  MOV   CH,2                        { CH: BETA3=2 }

  MOV   [APPLYQS_T12],0
  CMP   [TRSTSUIT_],1
  JE    @X1_2
  CMP   [TRK_T12],12                   { OPENING LEAD ? }
  JNE   @X1_0B
  CMP   [NTURN_T12],0
  JE    @X1_2

@X1_0B:
  MOV   [APPLYQS_T12],1                { APPLYQS=1 IF TRSTSUIT=0 AND }
  JMP   @X1_2                       { OPPONENT SIDE AND NOT OPENING LEAD  }

@X1_1:                              {/ A PLSIDE PAIR /}
  MOV   DL,0                        { DL: BETA1=0 }
  MOV   DH,2                        { DH: BETA2=2 }
  MOV   CH,2                        { CH: BETA3=2 }
  MOV   [APPLYQS_T12],0                { APPLYQS=0 IF TRSTSUIT=0 AND }
                                    { OUR SIDE OR OPENING LEAD }
@X1_2:
  MOV   BX,12                       { BX: (SUIT NO)*4 }

 {    **** SET SUIT LENGTH ****       BX=12, 8, 4, 0 }

@X1_3:
  MOV   DI,BX
  ADD   DI,SI

  CMP   [APPLYQS_T12],1                { USE QSUITxx CONDITION ? }
  JNE   @X1_3_3
  MOV   AL,[TSUIT_]
  SHL   AL,2
  CMP   AL,BL                       { TRUMP SUIT ? }
  JE    @X1_3_3

  MOV   AL, byte [EDI+QSUITMN_]     { NSUITMN(I)=QSUITMN(I,J) }
  CMP   AL,7
  JL    @X1_3_2
  DEC   AL

@X1_3_2:
  MOV   byte [EDI+NSUITMN_T12],AL
  MOV   AL, byte [EDI+QSUITMX_]     { NSUITMX(I)=QSUITMX(I,J) }
  MOV   byte [EDI+NSUITMX_T12],AL
  JMP   @X1_5D

@X1_3_3:
  MOV   AL, byte [EDI+PSUITMN_]
  MOV   AH, byte [EDI+BSUITMN_]
  CMP   AL,2                        { IF PSUITMN(I,J)>2 }
  JL    @X1_4
  CMP   AL,AH
  JL    @X1_3_4
  SUB   AL,DL                       { NSUITMN(I,J) = PSUITMN(I,J)-BETA1 }
  JMP   @X1_4                       { IF PSUITMN(I,J)>=BSUITMN(I,J) }

@X1_3_4:
  SUB   AH,DL
  CMP   AL,AH
  JLE   @X1_4
  MOV   AL,AH                       { NSUITMN(I,J) = BSUITMN(I,J)-BETA1 }
                                    { IF PSUITMN(I,J)>BSUITMN(I,J)-BETA1 }
@X1_4:
  MOV   byte [EDI+NSUITMN_T12],AL      { NSUITMN(I,J) = PSUITMN(I,J) OTHERWISE }

  MOV   AL, byte [EDI+PSUITMX_]
  MOV   AH, byte [EDI+BSUITMX_]
  CMP   AL,1                        { IF PSUITMX(I,J)>1 }
  JLE   @X1_5
  CMP   AL,AH
  JG    @X1_4_4
  ADD   AL,DL                       { NSUITMX(I,J) = PSUITMX(I,J)+BETA1 }
  JMP   @X1_5                       { IF PSUITMX(I,J)=<BSUITMX(I,J) }

@X1_4_4:
  ADD   AH,DL
  CMP   AL,AH
  JGE   @X1_5
  MOV   AL,AH                       { NSUITMX(I,J) = BSUITMX(I,J)+BETA1 }
                                    { IF PSUITMX(I,J)<BSUITMX(I,J)+BETA1 }
@X1_5:
  MOV   byte [EDI+NSUITMX_T12],AL      { NSUITMX(I,J) = PSUITMX(I,J) OTHERWISE }

  MOV   AL, byte [EDI+QSUITMN_]     { NSUITMN(I)=max(QSUITMN(I,J),NSUITMN(I,J)) }
  CMP   byte [EDI+NSUITMN_T12],AL
  JGE   @X1_5B
  MOV   byte [EDI+NSUITMN_T12],AL

@X1_5B:
  MOV   AL, byte [EDI+QSUITMX_]     { NSUITMX(I)=min(QSUITMX(I,J),NSUITMX(I,J)) }
  CMP   byte [EDI+NSUITMX_T12],AL
  JLE   @X1_5C
  MOV   byte [EDI+NSUITMX_T12],AL

@X1_5C:
  CMP   [TSUIT_],4
  JE    @X1_5D
  MOV   AL,[TSUIT_]
  SHL   AL,2
  CMP   BL,AL                       { TRUMP SUIT ? }
  JNE   @X1_5D
  MOV   AX,SI
  CMP   AL,[DECLS_]                 { DECLARER SIDE ? }
  JNE   @X1_5D
  CMP   [TRK_T12],12                   { OPENING LEAD ? }
  JNE   @X1_5C_1
  CMP   [NTURN_T12],0
  JE    @X1_5C_2

@X1_5C_1:
  MOV   AL, byte [EDI+NSUITMN_T12]
  CMP   AL, byte [EDI+PSUITMN_]
  JGE   @X1_5C_2
  XOR   EDI,1
  ADD   AL, byte [EDI+NSUITORG_]
  XOR   EDI,1
  CMP   AL,7
  JG    @X1_5C_2                    { J:TRUMP SUIT }
  INC   byte [EDI+NSUITMN_T12]         { NSUITMN(DECLS,J)=NSUITMN(DECLS,J)+1      }
  JMP   @X1_5C_3                    { IF PSUITMN(DECLS,J)>NSUITMN(DECLS,J) AND }
                                    {    NSUITMN(DECLS,J)+NSUITORG(DUMMY,J)=<7 }
@X1_5C_2:
  TEST  [R2SEED_T12],$C00
  JZ    @X1_5C_3                    { NSUITMN(I,J)=NSUITMN(I,J)+1 IN 75% PROBABILITY }
  MOV   AL, byte [EDI+BSUITMN_]     { IF BSUITMN(I,J)>NSUITMN(I,J)                   }
  CMP   AL, byte [EDI+NSUITMN_T12]
  JLE   @X1_5C_3
  INC   byte [EDI+NSUITMN_T12]

@X1_5C_3:
  TEST  [R2SEED_T12],$C0
  JNZ   @X1_5D                      { NSUITMN(I,J)=NSUITMN(I,J)+1 IN 25% PROBABILITY }
  CMP   [TRK_T12],5                    { IF LAST 6 TRICK }
  JG    @X1_5D
  INC   byte [EDI+NSUITMN_T12]

@X1_5D:
  SUB   BX,4
  JNS   @X1_3

 {    **** NO 8-CARD MAJOR FIT WHEN NOTRUMP OR MINOR CONTRACT **** }

  CMP   [TRK_T12],12                   { NON OPENING LEAD ? }
  JNE   @X1_5D_1
  CMP   [NTURN_T12],0
  JE    @X1_5E

@X1_5D_1:
  MOV   AL,[PLSIDE_T12]                { DEFENDER SIDE ? }
  CMP   AL,[DECLS_]
  JE    @X1_5E
  CMP   AL,[DUMMY_]
  JE    @X1_5E
  CMP   [TSUIT_],2                  { MAJOR CONTRACT ? }
  JE    @X1_5E
  CMP   [TSUIT_],3
  JE    @X1_5E
  XOR   BX,BX
  MOV   BL,[DECLS_]
  MOV   AL, byte [EBX+8+PSUITMX_]   { PSUITMX(DECLS,HEART)=BSUITMX(DECLS,HEART)? }
  CMP   AL, byte [EBX+8+BSUITMX_]
  JNE   @X1_5D_4
  MOV   BL,[DUMMY_]
  MOV   AH, byte [EBX+8+PSUITMN_]
  CMP   byte [EBX+8+NSUITORG_],AH   { DUMMY HAS AT LEAST PSUITMN(DUMMY,HEART) }
  JL    @X1_5D_4
  ADD   AL,AH
  CMP   AL,7                        { PSUITMN(DUMMY,HEART)+PSUITMX(DECLS,HEART)=7 ? }
  JNE   @X1_5D_4
  MOV   BL,[DECLS_]
  MOV   AL, byte [EBX+8+PSUITMX_]
  MOV   byte [EBX+8+NSUITMX_T12],AL    { NSUITMX(DECLS,HEART)=PSUITMX(DECLS,HEART) }

@X1_5D_4:
  MOV   BL,[DECLS_]
  MOV   AL, byte [EBX+12+PSUITMX_]  { PSUITMX(DECLS,SPADE)=BSUITMX(DECLS,SPADE)? }
  CMP   AL, byte [EBX+12+BSUITMX_]
  JNE   @X1_5E
  MOV   BL,[DUMMY_]
  MOV   AH, byte [EBX+12+PSUITMN_]
  CMP   byte [EBX+12+NSUITORG_],AH  { DUMMY HAS AT LEAST PSUITMN(DUMMY,SPADE) }
  JL    @X1_5E
  ADD   AL,AH
  CMP   AL,7                        { PSUITMN(DUMMY,SPADE)+PSUITMX(DECLS,SPADE)=7 ? }
  JNE   @X1_5E
  MOV   BL,[DECLS_]
  MOV   AL, byte [EBX+12+PSUITMX_]
  MOV   byte [EBX+12+NSUITMX_T12],AL   { NSUITMX(DECLS,SPADE)=PSUITMX(DECLS,SPADE) }

 {    **** SET POINT RANGE **** }
@X1_5E:
  MOV   AL, byte [ESI+PHCPMN_]
  MOV   AH, byte [ESI+PTPMN_]
  SHR   AH,1
  CMP   AL,AH
  JGE   @X1_5F
  MOV   AL,AH                       { AL: PHMIN = max(PHCPMN(I),PTPMN(I)/2) }

@X1_5F:
  MOV   AH, byte [ESI+BHCPMN_]
  SUB   AH,2
  JNS   @X1_5G
  XOR   AH,AH

@X1_5G:
  CMP   AL,AH
  JL    @X1_5H
  SUB   AL,DH                       { HCPMN(I) = max(PHMIN-BETA2, 0) }
  JNS   @X1_6                       { IF PHMIN>=BHCPMN(I)-2 }
  XOR   AL,AL
  JMP   @X1_6

@X1_5H:
  SUB   AH,DH
  JNS   @X1_5K
  XOR   AH,AH

@X1_5K:
  CMP   AL,AH
  JLE   @X1_6
  MOV   AL,AH                       { HCPMN(I) = max(BHCPMN(I)-2-BETA2, 0) }
                                    { IF PHMIN>max(BHCPMN(I)-2-BETA2, 0)   }
@X1_6:
  MOV   byte [ESI+HCPMN_T12],AL        { HCPMN(I) = PHMIN  OTHERWISE }
  MOV   AL, byte [ESI+BHCPMX_]
  ADD   AL,CH
  MOV   byte [ESI+HCPMX_T12],AL        { HCPMX(I) = BHCPMX(I)+BETA3 }

  MOV   AL, byte [ESI+PTPMN_]
  SUB   AL,DH
  JNS   @X1_7
  XOR   AL,AL

@X1_7:
  MOV   byte [ESI+TPMN_T12],AL         { TPMN(I) = max( PTPMN(I)-BETA2, 0 ) }

  MOV   AL, byte [ESI+BTPMX_]
  INC   AL
  MOV   byte [ESI+TPMX_T12],AL
  MOV   AL, byte [ESI+HCPMX_T12]
  ADD   AL,6
  CMP   byte [ESI+TPMX_T12],AL
  JLE   @X2_6
  MOV   byte [ESI+TPMX_T12],AL
 {                                   TPMX(I) = min(BTPMX(I)+1, HCPMX(I)+6)+BETA3 }
@X2_6:
  ADD   byte [ESI+TPMX_T12],CH
  MOV   AL, byte [ESI+QHCPMN_]      { HCPMN(I)=max(QHCPMN(I),HCPMN(I)) }
  CMP   byte [ESI+HCPMN_T12],AL
  JGE   @X2_8
  MOV   byte [ESI+HCPMN_T12],AL

@X2_8:
  MOV   AL, byte [ESI+QHCPMX_]      { HCPMX(I)=min(QHCPMX(I),HCPMX(I)) }
  CMP   byte [ESI+HCPMX_T12],AL
  JLE   @X2_8B
  MOV   byte [ESI+HCPMX_T12],AL

@X2_8B:
  MOV   AL, byte [ESI+BHCPMN_]
  SUB   AL, byte [ESI+HCPMN_T12]
  MOV   byte [ESI+DIFFHCP_T12],AL      { DIFFHCP(I)=BHCPMN(I)-HCPMN(I) }

@X2_8D:
  DEC   SI
  JS    @X2_8E
  JMP   @X1_0

 {    **** END OF SETTING SUIT LENGTH AND POINT RANGE **** }

@X2_8E:
  MOV   EAX, dword [BNACE_]
  MOV   dword [PNACE_T12],EAX
  CMP   [USEINFO_T12],1                { USEINFO: 1=Use bid info. and signal info.}
  JE    @X2_12                      {          0=Weaken bid info. ignore signal info.}

  MOV   BX,15

@X1_9A:                             { WEAKEN SUIT LENGTH CONDITIONS }
  MOV   AL,BL
  AND   AL,3
  XOR   AL,1
  CMP   AL,[PLSIDE_T12]                { PARTNER OF PLSIDE ? }
  JE    @X1_9C                      { DO NOT WEAKEN WHEN PARTNER }

  CMP   byte [EBX+NSUITMN_T12],0
  JLE   @X1_9B
  DEC   byte [EBX+NSUITMN_T12]

@X1_9B:
  CMP   byte [EBX+NSUITMX_T12],13
  JGE   @X1_9C
  INC   byte [EBX+NSUITMX_T12]

@X1_9C:
  DEC   BX
  JNS   @X1_9A

  MOV   BX,3

@X1_9E:                             { WEAKEN POINT CONDITIONS }
  SUB   byte [EBX+HCPMN_T12],2
  JNS   @X1_9F
  MOV   byte [EBX+HCPMN_T12],0

@X1_9F:
  ADD   byte [EBX+HCPMX_T12],2
  CMP   byte [EBX+HCPMX_T12],40
  JLE   @X1_9G
  MOV   byte [EBX+HCPMX_T12],40

@X1_9G:
  SUB   byte [EBX+TPMN_T12],4
  JNS   @X1_9H
  MOV   byte [EBX+TPMN_T12],0

@X1_9H:
  ADD   byte [EBX+TPMX_T12],2
  CMP   byte [EBX+TPMX_T12],40
  JLE   @X1_9J
  MOV   byte [EBX+TPMX_T12],40

@X1_9J:
  MOV   byte [EBX+PNACE_T12],$FF
  DEC   BX
  JNS   @X1_9E

@X2_12:
  MOV   EAX, dword [VOIDMK_]
  MOV   dword [VOIDR_T12],EAX
  MOV   EAX, dword [VOIDMK_+4]
  MOV   dword [VOIDR_T12+4],EAX
  MOV   EAX, dword [VOIDMK_+8]
  MOV   dword [VOIDR_T12+8],EAX
  MOV   EAX, dword [VOIDMK_+12]
  MOV   dword [VOIDR_T12+12],EAX

  MOV   ESI, offset PCSTAT_
  MOV   EDI, offset CSTAT_T12          { CSTAT(13,4) = PCSTAT(13,4) }
  MOV   ECX,13
  REP   MOVSD
  XOR   ESI,ESI
  XOR   EDI,EDI

  CMP   [USEINFO_T12],0                { USEINFO: 1=Use bid info. and signal info.}
  JNE   @X2_14                      {          0=Weaken bid info. ignore signal info.}
  MOV   BX,52
  MOV   CL,[PLSIDE_T12]
  XOR   CL,1
  MOV   AL,1
  SHL   AL,CL
  SHL   AL,3
  OR    AL,$87                      { AL: MASK FOR CLEAR "CARD DOES NOT EXIST" INFO }
                                    {     EXCEPTING PARTNER SIDE }
@X2_13:
  AND   byte [EBX+CSTAT_T12],AL
  DEC   BX
  JNS   @X2_13

 {    **** SET AKQASUM(4) CONDITION  IF DECLARER SIDE **** }
@X2_14:
  CMP   [USEINFO_T12],0
  JE    @A0
  MOV   AL,[PLSIDE_T12]
  MOV   AH,[DECLS_]
  SHR   AL,1
  SHR   AH,1
  CMP   AL,AH                       { PLSIDE IS DECLARER SIDE? }
  JNE   @A0
  MOV   SI,3                        { SI: SUIT NO. }

@X3:
  CMP   byte [ESI+AKQASUM_],4
  JE    @X3_6

  CMP   byte [ESI+AKQCARD_],1
  JNE   @X3_2
  MOV   CX,SI
  MOV   AX,$100
  SHL   AX,CL
  TEST  [R2SEED_T12],AX                { TRUST KING ASSMPTION 50% OF FREQUENCY }
  JZ    @X3_6

@X3_2:
  XOR   AX,AX
  MOV   AL, byte [ESI+AKQASUM_]
  MOV   DI,AX                       { DI: SIDE NO. }
  XOR   BX,BX
  MOV   BL, byte [ESI+AKQCARD_]     { BX: CARD NO. }
  MOV   AX,SI
  MOV   DL,13
  MUL   DL
  ADD   BL,AL
  SHL   DI,1
  MOV   AX, word [MASK1_+EDI]
  SHL   AX,3
  OR    byte [EBX+CSTAT_T12],AL        { SIDE DI DOES NOT HAVE CARD BX OF SUIT SI. }

@X3_6:
  DEC   SI
  JNS   @X3

 {*******  SET CSTAT  ************************************************** }

 {-------- STEP 1.  SET INFORMATION OF REMC(4)   }

@A0:
  MOV   SI,3

 {*******  LOOP 1A  SI=3, 2, 1, 0  (SUIT)  ****** }

@A1:
  SHL   SI,1
  MOV   DX, word [ESI+REMC_]        { DX: REMC(SI) }
  SHR   SI,1
  XOR   CH,CH

 {*******  LOOP 1B  CH=0, 1, ..., 12  (CARD NO)  ****** }

@A1_1:
  MOV   AX,SI
  MOV   CL,13
  MUL   CL
  ADD   AL,CH
  MOV   DI,AX                       { DI: POINTER TO CSTAT }
  SHR   DX,1
  JC    @A1_3
  OR    byte [EDI+CSTAT_T12],$80       { SET ALREADY PLAYED FLAG. }
  JMP   @A1_A

@A1_3:
  MOV   AL, byte [EDI+CSTAT_T12]
  TEST  AL,4                        { SIDE FIXED ? }
  JZ    @A1_A
  AND   AL,3                        { AL: SIDE NO. }
  MOV   AH,[PLSIDE_T12]
  CMP   [DUMMY_],AH
  JNE   @A1_4
  MOV   AH,[DECLS_]

@A1_4:
  CMP   AH,AL
  JE    @A1_8
  CMP   [TRK_T12],12                   { OPENING LEAD ? }
  JNE   @A1_5
  CMP   [NTURN_T12],0
  JE    @A1_A

@A1_5:
  CMP   AL,[DUMMY_]
  JNE   @A1_A

@A1_8:
  AND   byte [EDI+CSTAT_T12],$FB       { RESET SIDE FIXED FLAG. }

@A1_A:
  INC   CH
  CMP   CH,12
  JLE   @A1_1

 {******   END OF LOOP 1B  ******* }

  DEC   SI
  JNS   @A1

 {******   END OF LOOP 1A  ****** }

 {-------- STEP 2.  SET HAND OF PLAYER SIDE. }

@A2:
  XOR   BX,BX
  MOV   BL,[PLSIDE_T12]
  CMP   [DUMMY_],BL
  JNE   @A2_2
  MOV   BL,[DECLS_]

@A2_2:
  MOV   DI,BX                       { DI: PLAYER SIDE NO. }
  MOV   SI,3                        { SI: SUIT NO. }

@A2_3:
  MOV   BX,SI
  SHL   BX,2
  ADD   BX,DI
  SHL   BX,1
  MOV   AX, word [EBX+RNKO_]        { AX= RNKO(I,J) }
  MOV   CL,0                        { CL: RANK COUNTER }

@A2_5:
  SHR   AX,1
  JNC   @A2_15
  SHL   SI,1
  MOV   DX, word [ESI+REMC_]
  SHR   SI,1
  XOR   CH,CH
  XOR   BX,BX                       { BX: CARD NO. }

@A2_6:
  SHR   DX,1
  JNC   @A2_8
  CMP   CL,CH
  JLE   @A2_10
  INC   CH

@A2_8:
  INC   BX
  JMP   @A2_6

@A2_10:
  PUSH  AX
  MOV   AX,SI
  MOV   DL,13
  MUL   DL
  ADD   BL,AL
  MOV   AX,DI
  MOV   byte [EBX+CSTAT_T12],AL
  OR    byte [EBX+CSTAT_T12],4         { SET SIDE FIXED FLAG. }
  POP   AX

@A2_15:
  INC   CL
  CMP   CL,13
  JL    @A2_5

  DEC   SI
  JNS   @A2_3

 {-------- STEP 3.  SET HAND OF DUMMY SIDE. }

@A3:
  CMP   [SeeDummyWhenOL_],1         { DUMMY IS OPENED WHEN OPENING LEAD (MINIBRIDGE) ? }
  JE    @A3_2
  XOR   BX,BX
  CMP   [TRK_T12],12                   { OPENING LEAD ? }
  JNE   @A3_2
  CMP   [NTURN_T12],0
  JE    @A4

@A3_2:
  MOV   BL,[DUMMY_]
  MOV   DI,BX                       { DI: DUMMY SIDE NO. }
  MOV   SI,3                        { SI: SUIT NO. }

@A3_3:
  MOV   BX,SI
  SHL   BX,2
  ADD   BX,DI
  SHL   BX,1
  MOV   AX, word [EBX+RNKO_]        { AX= RNKO(I,J) }
  MOV   CL,0                        { CL: RANK COUNTER }

@A3_5:
  SHR   AX,1
  JNC   @A3_15
  SHL   SI,1
  MOV   DX, word [ESI+REMC_]
  SHR   SI,1
  XOR   CH,CH
  XOR   BX,BX                       { BX: CARD NO. }

@A3_6:
  SHR   DX,1
  JNC   @A3_8
  CMP   CL,CH
  JLE   @A3_10
  INC   CH

@A3_8:
  INC   BX
  JMP   @A3_6

@A3_10:
  PUSH  AX
  MOV   AX,SI
  MOV   DL,13
  MUL   DL
  ADD   BL,AL
  MOV   AX,DI
  MOV   byte [EBX+CSTAT_T12],AL
  OR    byte [EBX+CSTAT_T12],4         { SET SIDE FIXED FLAG. }
  POP   AX

@A3_15:
  INC   CL
  CMP   CL,13
  JL    @A3_5

  DEC   SI
  JNS   @A3_3

 {-------- STEP 4.  SET HAND OF KNOWN SIDE FROM VOIDMK INFO. }

@A4:
  CMP   [TRK_T12],12                   { OPENING LEAD ? }
  JNE   @A4_2
  CMP   [NTURN_T12],0
  JE    @A5

@A4_2:
  MOV   AL,[PLSIDE_T12]                { DL,DH: HIDDEN SIDE NO. }
  CMP   AL,[DUMMY_]
  JE    @A4_3
  CMP   AL,[DECLS_]
  JE    @A4_3
  MOV   DL,[PLSIDE_T12]                { /DEFENDER/ }
  XOR   DL,1
  MOV   DH,[DECLS_]
  JMP   @A4_4

@A4_3:                              { /DECLARER/ }
  MOV   DL,[DECLS_]
  XOR   DL,2
  MOV   DH,DL
  XOR   DH,1

@A4_4:
  MOV   SI,3                        { SI: SUIT NO. }

@A4_5:
  MOV   BX,SI
  SHL   BX,2
  ADD   BL,DL
  CMP   byte [EBX+VOIDMK_],1        { ONE OF HIDDEN SIDE IS VOID ? }
  JNE   @A4_6
  MOV   BX,SI
  SHL   BX,2
  ADD   BL,DH
  CMP   byte [EBX+VOIDMK_],1        { BOTH SIDE IS VOID ? }
  JE    @A4_13
  MOV   BL,DH                       { BL: CARD EXISTING SIDE }
  JMP   @A4_7

@A4_6:
  MOV   BX,SI
  SHL   BX,2
  ADD   BL,DH
  CMP   byte [EBX+VOIDMK_],1        { ONE OF HIDDEN SIDE IS VOID ? }
  JNE   @A4_13
  MOV   BL,DL                       { BL: CARD EXISTING SIDE }

@A4_7:
  XOR   CH,CH                       { CH: CARD NO. (0-12) }

@A4_8:
  MOV   AX,SI
  MOV   CL,13
  MUL   CL
  ADD   AL,CH
  MOV   DI,AX                       { DI: POINTER TO CSTAT }
  TEST  byte [EDI+CSTAT_T12],$80       { ALREADY PLAYED ? }
  JNZ   @A4_12

  MOV   AL, byte [EDI+CSTAT_T12]
  TEST  AL,4                        { SIDE FIXED ? }
  JZ    @A4_9
  AND   AL,3                        { AL: SIDE NO. }
  CMP   AL,DL                       { CANCEL FIXED INFO. IF CARD IS IN HIDDEN SIDE }
  JE    @A4_9
  CMP   AL,DH
  JE    @A4_9
  JMP   @A4_12

@A4_9:                              { SET CARD EXISTING SIDE }
  MOV   byte [EDI+CSTAT_T12],4         { SET SIDE FIXED FLAG. }
  OR    byte [EDI+CSTAT_T12],BL        { SET SIDE NO. }

@A4_12:
  INC   CH
  CMP   CH,12
  JLE   @A4_8

@A4_13:
  DEC   SI
  JNS   @A4_5

 {-------- STEP 5.  UPDATE SUIT LENGTH AND POINTS INFO. }

@A5:
  MOV   dword [NACEPLY_T12],0
  MOV   dword [TKINGPLY_T12],0
  MOV   SI,3

 {*******  LOOP A  SI=3, 2, 1, 0  (SUIT)  ****** }

@A5_0:
  XOR   CH,CH

 {*******  LOOP B  CH=0, 1, ..., 12  (CARD NO)  ****** }

@A5_1:
  MOV   AX,SI
  MOV   CL,13
  MUL   CL
  ADD   AL,CH
  MOV   DI,AX
  MOV   AL, byte [EDI+CSTAT_T12]
  TEST  AL,$80                      { ALREADY PLAYED ? }
  JZ    @A5_8
  AND   AL,3
  MOV   DI,AX
  CMP   CH,0                        { ACE ? }
  JNE   @A5_2
  INC   byte [EDI+NACEPLY_T12]
  CMP   byte [EDI+PNACE_T12],$FF
  JE    @A5_2
  DEC   byte [EDI+PNACE_T12]
  JNS   @A5_2
  MOV   byte [EDI+PNACE_T12],0

@A5_2:
  CMP   CH,1                        { TRUMP KING ? }
  JNE   @A5_2A
  MOV   AX,SI
  CMP   AL,[TSUIT_]
  JNE   @A5_2A
  INC   byte [EDI+TKINGPLY_T12]

@A5_2A:
  CMP   CH,3                        { FACE CARD ? }
  JG    @A5_4
  ADD   byte [EDI+HCPMN_T12],CH
  SUB   byte [EDI+HCPMN_T12],4
  JNS   @A5_2C
  MOV   AL, byte [EDI+HCPMN_T12]
  ADD   byte [EDI+DIFFHCP_T12],AL
  JNS   @A5_2B
  MOV   byte [EDI+DIFFHCP_T12],0

@A5_2B:
  MOV   byte [EDI+HCPMN_T12],0

@A5_2C:
  ADD   byte [EDI+TPMN_T12],CH
  SUB   byte [EDI+TPMN_T12],4
  JNS   @A5_3
  MOV   byte [EDI+TPMN_T12],0

@A5_3:
  ADD   byte [EDI+HCPMX_T12],CH
  SUB   byte [EDI+HCPMX_T12],4
  JNS   @A5_3A
  MOV   byte [EDI+HCPMX_T12],0

@A5_3A:
  ADD   byte [EDI+TPMX_T12],CH
  SUB   byte [EDI+TPMX_T12],4
  JNS   @A5_4
  MOV   byte [EDI+TPMX_T12],0

@A5_4:
  MOV   BX,SI
  SHL   BX,2
  ADD   BX,DI
  DEC   byte [EBX+NSUITMN_T12]
  JNS   @A5_5
  MOV   byte [EBX+NSUITMN_T12],0

@A5_5:
  DEC   byte [EBX+NSUITMX_T12]
  JNS   @A5_8
  MOV   byte [EBX+NSUITMX_T12],12      { IGNORE MAX LENGTH CONDITION }

@A5_8:
  INC   CH
  CMP   CH,12
  JG    @A5_9
  JMP   @A5_1

 {******   END OF LOOP B  ******* }

@A5_9:
  DEC   SI
  JS    @B1
  JMP   @A5_0

 {******   END OF LOOP A  ****** }

@B1:
  CMP   [TRK_T12],12                   { 1ST TRICK ? }
  JNE   @B2
  CMP   [NTURN_T12],2                  { 3RD HAND ? }
  JNE   @B2
  XOR   BX,BX
  MOV   DL,3                        { DL: SUIT NO. }

@B1_2:
  MOV   BL,DL
  SHL   BX,2
  ADD   BL,[DECLS_]
  CMP   byte [EBX+BSUITMN_],0
  JE    @B1_6
  CMP   byte [EBX+NSUITMN_T12],2
  JGE   @B1_6
  MOV   byte [EBX+NSUITMN_T12],2       { NSUITMN(DECLS,I)=2 }
                                    { IF NSUITMN(DECLS,I)<2 AND BSUITMN(DECLS,I)>=1(NOTRUMP BID) }
@B1_6:
  DEC   DL
  JNS   @B1_2

@B2:                                { WEAKEN SUIT MIN CONDITION FOR }
  MOV   BX,15                       { REMOVE CARD DEALING DEVIATION }
                                    { 1ST TRISL ONLY (DEALTRIAL=1)  }
@B3:
  MOV   AL, byte [EBX+NSUITMN_T12]
  MOV   byte [EBX+NSUITMNO_T12],AL
  CMP   [DEALTRIAL_T12],2
  JE    @B4
  CMP   AL,0
  JE    @B4
  DEC   AL
  MOV   byte [EBX+NSUITMN_T12],AL      { NSUITMN=NSUITMN-1 IF NSUITMN>0 }

@B4:
  DEC   BX
  JNS   @B3

  MOV   [LOOPP_T12],0
  MOV   [SAHDP_T12],$FFF

 {******   LOOP A  LOOPP=1,2,..,LIMITP     HAND GENERATION TRIAL LOOP ********* }

@RANLP:
  INC   [LOOPP_T12]
  MOV   AX,[LOOPP_T12]
  CMP   AX,[LIMITP_]
  JLE   @LOOP0
                                    { CAN NOT DEAL SUITABLE HAND }
  CMP   [DEALTRIAL_T12],1
  JNE   @MAKEHAND
  MOV   [DEALTRIAL_T12],2              { 2ND TRIAL }
  JMP   @X0

@LOOP0:
  CALL  asm_RNDHND
  CALL  asm_CLHDP                   { GET NSUITR_T12 ETC. }
  CALL  asm_HANDI                   { GET RNKR(4,4) }

  MOV   BX,3                        { BX: SIDE NO. }

@RECOVHCP1:
  CMP   byte [EBX+PERSON_],0        { COMPUTER PLAYER ? }
  JE    @RECOVHCP2
  MOV   AL, byte [EBX+TSUBKQJ_T12]     { DO NOT SUBTRACT 1 HCP FROM SINGLETON K,Q,J }
  ADD   byte [EBX+HCPR_T12],AL         { IF HUMAN PLAYER }

@RECOVHCP2:
  DEC   BX
  JNS   @RECOVHCP1

  MOV   [DFACT_T12],0                  { DFACT: DIFFERENCE FACTOR FROM GIVEN CONDITION. }

  MOV   AL,[PLSIDE_T12]
  CMP   [DUMMY_],AL
  JNE   @CHKSTAT1
  MOV   AL,[DECLS_]

@CHKSTAT1:
  CMP   AL,[OPENSIDE_]              { OPEN SIDE IS CURRENT SIDE ? }
  JE    @CHKSTAT4
  MOV   AL,[DUMMY_]
  CMP   AL,[OPENSIDE_]              { OPEN SIDE IS DUMMY ? }
  JNE   @CHKSTAT3
  CMP   [TRK_T12],12                   { OPENING LEAD ? }
  JNE   @CHKSTAT4
  CMP   [NTURN_T12],0
  JNE   @CHKSTAT4

@CHKSTAT3:
  XOR   CX,CX
  MOV   CL,[OPLENCHK_T12]              { OPLENCHK=2 IF OPENER HAS LONGER SUIT THAN OPENING SUIT }
  ADD   [DFACT_T12],CX

 {  *****  CHECK SUIT LENGTH  ***** }

@CHKSTAT4:
  MOV   AL,[DUMMY_]
  CMP   AL,[PLSIDE_T12]
  JNE   @CHKSTAT5
  MOV   AL,[DECLS_]

@CHKSTAT5:
  MOV   [DUMMYW_T12],AL
  CMP   [TRK_T12],12                   { OPENING LEAD ? }
  JNE   @CHKSTART
  CMP   [NTURN_T12],0
  JNE   @CHKSTART
  MOV   [DUMMYW_T12],4                 { CHECK DUMMY HAND ONLY WHEN OPENING LEAD. }

@CHKSTART:
  MOV   BX,15                       { BX: (I,J) }

@CHECKL:
  MOV   [OPPDECLS_T12],0               { OPPDECLS=1 WHEN BX IS OPPONENT AND DECLARER }
  CMP   [DEALTRIAL_T12],1              {         =0 OTHERSIDE                        }
  JE    @CLMIN1
  MOV   DH,[PLSIDE_T12]
  SHR   DH,1
  MOV   DL,[DECLS_]
  SHR   DL,1
  CMP   DL,DH                       { WE ARE DECLARER SIDE ? }
  JE    @CLMIN1

  MOV   DL,BL
  AND   DL,3
  SHR   DL,1
  MOV   DH,[PLSIDE_T12]
  SHR   DH,1
  CMP   DL,DH                       { PARTNER ? }
  JE    @CLMIN1

  MOV   [OPPDECLS_T12],1

@CLMIN1:
  MOV   AL,BL
  AND   AL,3
  CMP   AL,[PLSIDE_T12]                { PLSIDE ? }
  JE    @CLLOOP
  CMP   AL,[DUMMYW_T12]                { DUMMY ? }
  JE    @CLLOOP
  MOV   AL, byte [EBX+NSUITR_T12]      { AL=SUIT LENGTH }
  CMP   AL, byte [EBX+NSUITMNO_T12]
  JL    @CLMIN2
  CMP   AL, byte [EBX+NSUITMX_T12]
  JG    @CLMAX2
  JMP   @CLLOOP

@CLMIN2:
  CMP   [OPPDECLS_T12],0
  JE    @CLMIN3

  ADD   [DFACT_T12],1                  { DFACT=DFACT+1 IF OPPDECLS=1 }
  JMP   @CLLOOP                     { WHEN DEFENSE, TRUST PARTNER MORE THAN DECLARER }

@CLMIN3:
  MOV   DL, byte [EBX+NSUITMNO_T12]
  SUB   DL,AL
  XOR   DH,DH
  SHL   DX,1
  ADD   [DFACT_T12],DX                 { DFACT: 2*(NSUITMN - NSUITR) }
  JMP   @CLLOOP

@CLMAX2:
  CMP   [OPPDECLS_T12],0
  JE    @CLMAX3
  ADD   [DFACT_T12],1                  { DFACT=DFACT+1 IF OPPDECLS=1 }
  JMP   @CLLOOP                     { WHEN DEFENSE, TRUST PARTNER MORE THAN DECLARER }

@CLMAX3:
  MOV   DL, byte [EBX+NSUITMX_T12]
  SUB   AL,DL
  XOR   AH,AH
  SHL   AX,1
  ADD   [DFACT_T12],AX                 { DFACT : 2*(NSUITR - NSUITMX) }

@CLLOOP:
  DEC   BX
  JNS   @CHECKL
                                    { / CHECK TRUMP SUIT / }
  MOV   AL,[PLSIDE_T12]
  CMP   [DUMMY_],AL                 { PLSIDE IS DEFENDER ? }
  JE    @CHECKH0
  CMP   [DECLS_],AL
  JE    @CHECKH0
  CMP   [TSUIT_],4                  { TRUMP CONTRACT ? }
  JE    @CHECKH0

  XOR   AX,AX
  XOR   CX,CX                       { CL: NUMBER OF TRUMP PLAYED BY DECLS }
  MOV   AL,[TSUIT_]                 { CH: NUMBER OF TRUMP PLAYED BY DUMMY }
  MOV   BL,13
  MUL   BL                          { AX: TRUMP SUIT NO * 13 }
  XOR   BX,BX
  MOV   BL,12

@CHECKTR2:
  MOV   DI,AX
  ADD   DI,BX
  TEST  byte [EDI+CSTAT_T12],$80       { NOT PLAYED CARD ? }
  JZ    @CHECKTR6
  MOV   DL, byte [EDI+CSTAT_T12]
  AND   DL,3                        { DL: PLAYED SIDE. }
  CMP   [DECLS_],DL
  JNE   @CHECKTR4
  INC   CL
  JMP   @CHECKTR6

@CHECKTR4:
  CMP   [DUMMY_],DL
  JNE   @CHECKTR6
  INC   CH

@CHECKTR6:
  DEC   BX
  JNS   @CHECKTR2

  XOR   BX,BX
  MOV   BL,[TSUIT_]
  SHL   BX,2
  ADD   BL,[DECLS_]
  ADD   CL, byte [EBX+NSUITR_T12]      { DECLARER'S TRUMP LENGTH < PSUITMN ? }
  CMP   CL, byte [EBX+PSUITMN_]
  JGE   @CHECKH0
  XOR   BX,1
  ADD   CL,CH
  ADD   CL, byte [EBX+NSUITR_T12]      { AL: TOTAL LENGTH OF DECLARER AND DUMMY }
  CMP   CL,7
  JGE   @CHECKH0
  ADD   [DFACT_T12],2                  { DFACT=DFACT+2 IF DECLARER'S TRUMP IS SHORTER }
                                    { THAN PSUITMN AND TOTAL 6-CARD OR LESS CARDS. }
 {  *****  CHECK  HCP  ***** }
@CHECKH0:
  MOV   BX,3                        { BX: (I) }

@CHECKH:
  MOV   [OPPDECLS_T12],0               { OPPDECLS=1 WHEN BX IS OPPONENT AND DECLARER }
  CMP   [DEALTRIAL_T12],1              {         =0 OTHERSIDE                        }
  JE    @CHECKH1
  MOV   DH,[PLSIDE_T12]
  SHR   DH,1
  MOV   DL,[DECLS_]
  SHR   DL,1
  CMP   DL,DH                       { WE ARE DECLARER SIDE ? }
  JE    @CHECKH1

  MOV   DL,BL
  SHR   DL,1
  MOV   DH,[PLSIDE_T12]
  SHR   DH,1
  CMP   DL,DH                       { PARTNER ? }
  JE    @CHECKH1

  MOV   [OPPDECLS_T12],1

@CHECKH1:
  CMP   BL,[PLSIDE_T12]                { PLSIDE ? }
  JE    @CHLOOP
  CMP   BL,[DUMMYW_T12]                { DUMMY ? }
  JE    @CHLOOP
  MOV   AL, byte [EBX+HCPR_T12]        { AL=HCPR }
  MOV   AH, byte [EBX+HCPMN_T12]
  CMP   byte [EBX+DPR_T12],0           { BALANCED HAND ? }
  JNE   @CHMIN1
  CMP   byte [EBX+DIFFHCP_T12],2       { BHCPMN>=HCPMN+2 ? }
  JL    @CHMIN1
  INC   AH                          { HCPMN=HCPMN+1 }
  CMP   byte [EBX+DIFFHCP_T12],4       { BHCPMN>=HCPMN+4 ? }
  JL    @CHMIN1
  INC   AH                          { HCPMN=HCPMN+1 }

@CHMIN1:
  CMP   AL,AH
  JL    @CHMIN2
  CMP   AL, byte [EBX+HCPMX_T12]
  JG    @CHMAX2
  JMP   @CHLOOP

@CHMIN2:
  CMP   [OPPDECLS_T12],0
  JE    @CHMIN3

  ADD   [DFACT_T12],1                  { DFACT=DFACT+1 IF OPPDECLS=1 }
  JMP   @CHLOOP                     { WHEN DEFENSE, TRUST PARTNER MORE THAN DECLARER }

@CHMIN3:
  MOV   DL,AH
  SUB   DL,AL
  XOR   DH,DH
  ADD   [DFACT_T12],DX                 { DFACT: HCPMN - HCPR }
  JMP   @CHLOOP

@CHMAX2:
  CMP   [OPPDECLS_T12],0
  JE    @CHMAX3

  ADD   [DFACT_T12],1                  { DFACT=DFACT+1 IF OPPDECLS=1 }
  JMP   @CHLOOP                     { WHEN DEFENSE, TRUST PARTNER MORE THAN DECLARER }

@CHMAX3:
  MOV   DL, byte [EBX+HCPMX_T12]
  SUB   AL,DL
  XOR   AH,AH
  ADD   [DFACT_T12],AX                 { DFACT: HCPR - HCPMX }

@CHLOOP:
  DEC   BX
  JNS   @CHECKH

 {  *****  CHECK  TP  ***** }

  MOV   BX,3                        { BX: (I) }

@CHECKT:
  MOV   [OPPDECLS_T12],0               { OPPDECLS=1 WHEN BX IS OPPONENT AND DECLARER }
  CMP   [DEALTRIAL_T12],1              {         =0 OTHERSIDE                        }
  JE    @CHECKT1
  MOV   DH,[PLSIDE_T12]
  SHR   DH,1
  MOV   DL,[DECLS_]
  SHR   DL,1
  CMP   DL,DH                       { WE ARE DECLARER SIDE ? }
  JE    @CHECKT1

  MOV   DL,BL
  SHR   DL,1
  MOV   DH,[PLSIDE_T12]
  SHR   DH,1
  CMP   DL,DH                       { PARTNER ? }
  JE    @CHECKT1

  MOV   [OPPDECLS_T12],1

@CHECKT1:
  CMP   BL,[PLSIDE_T12]                { PLSIDE ? }
  JE    @CTLOOP
  CMP   BL,[DUMMYW_T12]                { DUMMY ? }
  JE    @CTLOOP
  MOV   AL, byte [EBX+DPR_T12]
  CMP   [BLEVEL_],2
  JG    @CTMIN1
  CMP   AL,0
  JE    @CTMIN1
  DEC   AL

@CTMIN1:
  ADD   AL, byte [EBX+HCPR_T12]        { AL=TP (=HCP+DP-1 IF BLEVEL=<2 AND DP>0) }
  CMP   AL, byte [EBX+TPMN_T12]        {       (=HCP+DP   OTHERWISE            ) }
  JL    @CTMIN2
  CMP   AL, byte [EBX+TPMX_T12]
  JG    @CTMAX2
  JMP   @CTLOOP

@CTMIN2:
  MOV   DL, byte [EBX+TPMN_T12]
  SUB   DL,AL
  XOR   DH,DH
  SHR   DX,1
  CMP   [OPPDECLS_T12],0
  JE    @CTMIN3
  CMP   DX,0
  JE    @CTLOOP
  MOV   DX,1                        { DFACT=DFACT+1 IF OPPDECLS=1 }
                                    { WHEN DEFENSE, TRUST PARTNER MORE THAN DECLARER }
@CTMIN3:
  ADD   [DFACT_T12],DX                 { DFACT: (TPMN - TP)/2 }
  JMP   @CTLOOP

@CTMAX2:
  MOV   DL, byte [EBX+TPMX_T12]
  SUB   AL,DL
  XOR   AH,AH
  SHR   AX,1
  CMP   [OPPDECLS_T12],0
  JE    @CTMAX3
  CMP   DX,0
  JE    @CTLOOP
  MOV   DX,1                        { DFACT=DFACT+1 IF OPPDECLS=1 }
                                    { WHEN DEFENSE, TRUST PARTNER MORE THAN DECLARER }
@CTMAX3:
  ADD   [DFACT_T12],AX                 { DFACT: (TP - TPMX)/2 }

@CTLOOP:
  DEC   BX
  JNS   @CHECKT

 {  *****  CHECK  DP  *****  2000/1/9: Deleted DP checking (V9.01 or later) }

 {          MOV     BX,3             'BX: (I) }

 {CHECKD    CMP     BL,[PLSIDE]      'PLSIDE ? }
 {          JE      CDLOOP }
 {          CMP     BL,[DUMMYW]      'DUMMY ? }
 {          JE      CDLOOP }
 {          MOV     AL,[BX+DPR] }
 {          CMP     AL,[BX+BDPMN] }
 {          JL      CDMIN2 }
 {          CMP     AL,[BX+BDPMX] }
 {          JG      CDMAX2 }
 {          JMPS    CDLOOP }
 {' }
 {CDMIN2    MOV     DL,[BX+BDPMN] }
 {          SUB     DL,AL }
 {          XOR     DH,DH }
 {          SHR     DX,1 }
 {          ADD     [DFACT],DX         'DFACT: (BDPMN - DPR)/2 }
 {          JMPS    CDLOOP }
 {' }
 {CDMAX2    MOV     DL,[BX+BDPMX] }
 {          SUB     AL,DL }
 {          XOR     AH,AH }
 {          SHR     AX,1 }
 {          ADD     [DFACT],AX         'DFACT: (DPR - BDPMX)/2 }
 {' }
 {CDLOOP    DEC     BX }
 {          JNS     CHECKD }

  CMP   [USEINFO_T12],0                { USEINFO: 1=Use bid info. and signal info.}
  JE    @CKEYEND                    {          0=Weaken bid info. ignore signal info.}
  CMP   [TRSTSUIT_],0
  JE    @CKEYEND

 {  *****  CHECK  NUMBER OF ACE  ***** }

  MOV   BX,3                        { BX: (I) }

@CHECKA:
  MOV   DL, byte [EBX+PNACE_T12]       { DL=ACE CONDITION. }
  CMP   DL,$FF
  JE    @CALOOP
  MOV   AL, byte [EBX+NACER_T12]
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
  SHL   DX,1
  ADD   [DFACT_T12],DX                 { DFACT: 2*(BNACE - NACER) }

@CALOOP:
  DEC   BX
  JNS   @CHECKA


 {  *****  CHECK  NUMBER OF KEYCARD  ***** }

  MOV   BX,3                        { BX: (SIDE I) }

@CHECKKEY:
  CMP   [AGSUITW_T12],$FF              { NO KEYCARD CONDITION ? }
  JE    @CKEYLOOP
  CMP   byte [EBX+NKEYCRD1_],$FF
  JE    @CKEYLOOP

@CKEY1:
  MOV   AL, byte [EBX+NACER_T12]
  ADD   AL, byte [EBX+NACEPLY_T12]
  ADD   AL, byte [EBX+TKINGR_T12]
  ADD   AL, byte [EBX+TKINGPLY_T12]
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
  JGE   @CKEY5
  MOV   DL,DH

@CKEY5:
  XOR   DH,DH
  SHL   DX,1
  ADD   [DFACT_T12],DX                 { DFACT: 2 * max(NKEYCARD - NKEYCRD1, }
                                    {                NKEYCARD - NKEYCRD2) }
@CKEYLOOP:
  DEC   BX
  JNS   @CHECKKEY

@CKEYEND:
  CMP   [TRSTSIGN_],0               { IGNORE ALL SIGNALS (MiniBRIDGE) ? }
  JE    @CDR1

 { ****** (1) CHECK HLEAD LOOP (HONOR CARD LEAD)  ****** }

  MOV   [HSUIT_T12],3                  { HSUIT: SUIT NO. }
  MOV   AL,[PLSIDE_T12]
  CMP   [DUMMY_],AL                 { DECLARER SIDE? }
  JE    @CKH1
  CMP   [DECLS_],AL
  JNE   @CKH2

@CKH1:
  CMP   [USEINFO_T12],1
  JNE   @CXL1
  CMP   [TRSTHONO_],1               { DECLARER TRUST HONOUR LEAD SIGNALS? }
  JE    @CKH2
  JMP   @CXL1

@CKH2:
  MOV   BL,[HSUIT_T12]
  XOR   BH,BH
  MOV   AL, byte [EBX+HCARD_]
  MOV   [HCARDW_T12],AL
  MOV   AL, byte [EBX+HLEAD_]
  MOV   [HLEADW_T12],AL
  CMP   AL,4
  JE    @CKL9
  CMP   AL,[PLSIDE_T12]                { HONOR LEAD SIGNAL OF PLSIDE? }
  JE    @CKL9

 { ****** CHECK 3+CARD FROM A TO 9 (HONOR CARD OPENING LEAD VS NT) IF 4+CARD ****** }

  CMP   [TSUIT_],4                  { NOTRUMP CONTRACT ? }
  JNE   @CKL1
  MOV   CL,[PLSIDE_T12]
  CMP   [DUMMY_],CL                 { DECLARER ? }
  JE    @CKL1
  CMP   [DECLS_],CL
  JE    @CKL1

  MOV   AL,[HSUIT_T12]
  CMP   AL,[OLSUIT_]                { OPENING LEAD SUIT ? }
  JNE   @CKL1
  XOR   BX,BX
  MOV   BL,[HSUIT_T12]
  SHL   BX,2
  ADD   BL,[HLEADW_T12]
  XOR   BX,1
  CMP   byte [EBX+PSUITMN_],4       { PARTNER'S REAL SUIT ? }
  JGE   @CKL1
  XOR   CH,CH                       { CH: TOTAL CARD COUNT }
  XOR   CL,CL                       { CL: CARD COUNT FROM A TO 9 }
                                    {     INCLUDING 8 IF HCARDW=J }
                                    {     INCLUDING 7 IF HCARDW=10 }
  XOR   AX,AX
  MOV   AL,[HLEADW_T12]
  MOV   BL,13
  MUL   BL                          { AX: SIDE NO * 13 }

{ *** CHECK DEALED CARD *** }

  XOR   BX,BX
  MOV   BL,[NSCARD_T12]
  DEC   BX

@CKH4:
  MOV   DI,AX
  ADD   DI,BX
  MOV   DL, byte [EDI+RHND_T12]
  SHR   DL,6
  CMP   DL,[HSUIT_T12]
  JNE   @CKH5
  INC   CH
  MOV   DL, byte [EDI+RHND_T12]
  AND   DL,$F
  CMP   DL,7                        { 7 OR HIGHER IF HCARDW=10 }
  JG    @CKH5
  CMP   [HCARDW_T12],4
  JNE   @CKH4_2
  INC   CL
  JMP   @CKH5

@CKH4_2:
  CMP   DL,6                        { 8 OR HIGHER IF HCARDW=J }
  JG    @CKH5
  CMP   [HCARDW_T12],3
  JNE   @CKH4_4
  INC   CL
  JMP   @CKH5

@CKH4_4:
  CMP   DL,5                        { 9 OR HIGHER IF HCARDW=A,K,Q }
  JG    @CKH5
  CMP   [HCARDW_T12],2
  JG    @CKH5
  INC   CL

@CKH5:
  DEC   BX
  JNS   @CKH4

{ *** CHECK PLAYED CARD *** }

  XOR   AX,AX
  MOV   AL,[HSUIT_T12]
  MOV   BL,13
  MUL   BL                          { AX: SUIT NO * 13 }
  XOR   BX,BX
  MOV   BL,12

@CKH7:
  MOV   DI,AX
  ADD   DI,BX
  TEST  byte [EDI+CSTAT_T12],$80       { NOT PLAYED CARD ? }
  JZ    @CKH9
  MOV   DL, byte [EDI+CSTAT_T12]
  AND   DL,3                        { DL: PLAYED SIDE. }
  CMP   DL,[HLEADW_T12]
  JNE   @CKH9
  INC   CH

  CMP   BL,7
  JG    @CKH9
  JL    @CKH7_2
  CMP   [HCARDW_T12],4                 { IF LEAD CARD IS 10, INCLUDES 7 }
  JNE   @CKH9
  INC   CL
  JMP   @CKH9

@CKH7_2:
  CMP   BL,6
  JL    @CKH8
  CMP   [HCARDW_T12],3                 { IF LEAD CARD IS J, INCLUDES 8 }
  JE    @CKH8
  CMP   [HCARDW_T12],4                 { IF LEAD CARD IS 10, INCLUDES 8 }
  JE    @CKH8
  JMP   @CKH9

@CKH8:
  INC   CL

@CKH9:
  DEC   BX
  JNS   @CKH7

  CMP   CH,4                        { 4+CARD ? }
  JL    @CKL1
  CMP   CL,3                        { 3+ A-9 ? }
  JGE   @CKL1
  INC   [DFACT_T12]                    { DFACT=DFACT+2 IF 2 OR LESS CARD FROM A TO 9}
  INC   [DFACT_T12]

 { ****** CHECK NEXT LOWER CARD (HONOR CARD LEAD)  ****** }

@CKL1:
  MOV   [KQFLAG_T12],0                 { KQFLAG: =1 IF FIND KQ. A FROM AK OPTION ONLY }

  CMP   [TSUIT_],4
  JNE   @CKL1_2
  CMP   [ZEROTWON_],1               { ZERO OR TWO HIGHER LEAD ? }
  JNE   @CKL2
  CMP   [HCARDW_T12],4                 { 10 OR 9 ? }
  JGE   @CKL9
  JMP   @CKL2

@CKL1_2:
  CMP   [ZEROTWOT_],1               { ZERO OR TWO HIGHER LEAD ? }
  JNE   @CKL2
  CMP   [HCARDW_T12],4                 { 10 OR 9 ? }
  JGE   @CKL9

@CKL2:
  MOV   DL,[HSUIT_T12]
  MOV   CL,6
  SHL   DL,CL                       { DL: SUIT NO. }
  MOV   DH,DL
  CMP   [HCARDW_T12],13                { RUSINOW LEAD ? }
  JG    @CKL2_3
  JL    @CKL2_2
  MOV   [HCARDW_T12],0                 { RUSINOW ACE LEAD IS TREATED AS STANDARD ACE LEAD }

@CKL2_2:                            { / STANDARD LEAD / }
  ADD   DH,[HCARDW_T12]
  INC   DH                          { DH: NEXT LOWER CARD OF LEAD CARD. }
  JMP   @CKL2_5

@CKL2_3:                            { / RUSINOW LEAD / }
  ADD   DH,[HCARDW_T12]
  SUB   DH,13
  DEC   DH                          { DH: NEXT HIGHER CARD OF LEAD CARD. }

@CKL2_5:
  XOR   AX,AX
  MOV   AL,[HLEADW_T12]
  MOV   BL,13
  MUL   BL                          { AX: SIDE NO * 13 }

{ *** CHECK DEALED CARD *** }

  CMP   [TSUIT_],4                  { TRUMP CONTRACT ? }
  JE    @CKL2_8
  CMP   [HCARDW_T12],2                 { Q, J, 10 LEAD ? }
  JL    @CKL2_8
                                    { /=== CHECK ACE UNDER LEAD WHEN Q, J, 10 LEAD ===/ }
  XOR   BX,BX
  MOV   BL,[NSCARD_T12]
  DEC   BX

@CKL2_6:
  MOV   DI,AX
  ADD   DI,BX
  CMP   byte [EDI+RHND_T12],DL         { ACE ? }
  JNE   @CKL2_7
  TEST  [R2SEED_T12],$1000             { ACE UNDER LEAD -> DECREASE 50% OF FREQUENCY }
  JNZ   @CKL8                       { ==> DFACT=DFACT+2 }
  MOV   CL,[HSUIT_T12]
  CMP   CL,[OLSUIT_]                { OPENING LEAD SUIT ? }
  JNE   @CKL2_7
  TEST  [R2SEED_T12],$2000             { ACE UNDER LEAD -> DECREASE 75% OF FREQUENCY }
  JNZ   @CKL8                      { ==> DFACT=DFACT+2 }
  MOV   AL,[PLSIDE_T12]
  CMP   [DUMMY_],CL                 { PLSIDE IS DEFENDER ? }
  JE    @CKL2_7
  CMP   [DECLS_],CL
  JE    @CKL2_7                     { ACE UNDER LEAD -> DECREASE 100% (NEVER) }
  JMP   @CXL15                      { ==> DFACT=DFACT+2 }

@CKL2_7:
  DEC   BX
  JNS   @CKL2_6

@CKL2_8:                            { /=== STANDARD HONOR LEAD CHECK ===/ }
  XOR   BX,BX
  MOV   BL,[NSCARD_T12]
  DEC   BX

@CKL3:
  MOV   DI,AX
  ADD   DI,BX
  CMP   [HCARDW_T12],1                 { KING LEAD ? }
  JNE   @CKL3_2
  CMP   byte [EDI+RHND_T12],DL         { ACE ? }
  JNE   @CKL3_2
  CMP   [LEADAK_],0                 { K FROM AK OPTION ? }
  JE    @CKL9
  MOV   CL,[HSUIT_T12]
  CMP   CL,[OLSUIT_]                { OPENING LEAD SUIT ? }
  JNE   @CKL9
  JMP   @CKL6_2                     { => DOUBLETON OR SINGLETON CHECK }

@CKL3_2:
  CMP   byte [EDI+RHND_T12],DH         { NEXT LOWER CARD (OR HIGHER IF RUSINOW)? }
  JNE   @CKL3_6
 {                                  / NEXT LOWER CARD EXISTS / }
  CMP   [HCARDW_T12],0                 { ACE LEAD ? }
  JNE   @CKL3_4
  CMP   [LEADAK_],0                 { K FROM AK OPTION ? }
  JE    @CKL6_2                     { => DOUBLETON OR SINGLETON CHECK }
  MOV   CL,[PLSIDE_T12]
  CMP   [DUMMY_],CL                 { A FROM AK IS OK FOR DECLARER }
  JE    @CKL9
  CMP   [DECLS_],CL
  JE    @CKL9
  MOV   CL,[HSUIT_T12]
  CMP   CL,[OLSUIT_]                { A FROM AK IS OK FOR DEFENDER ONLY WHEN O.L. }
  JE    @CKL9
  JMP   @CKL6_2                     { => DOUBLETON OR SINGLETON CHECK }

@CKL3_4:
  CMP   [HCARDW_T12],1                 { KING LEAD ? }
  JNE   @CKL9
  CMP   [LEADAK_],1                 { A FROM AK OPTION ? }
  JNE   @CKL9
  MOV   [KQFLAG_T12],1                 { K FROM KQ. CONTINUE TO CHECK IF ACE EXISTS OR NOT }

@CKL3_6:
  DEC   BX
  JNS   @CKL3
                            { / NO NEXT LOWER CARDS (OR HIGHER IF RUSINOW)          / }
                            { / EXCEPTIONAL CASE: LEADAK=1 AND KQFLAG=1 (K FROM KQ) / }
{ *** CHECK PLAYED CARD *** }

@CKL4:
  XOR   AX,AX
  MOV   AL,[HSUIT_T12]
  MOV   BL,13
  MUL   BL
  MOV   BX,AX
  CMP   [HCARDW_T12],1                 { KING LEAD ? }
  JE    @CKL4_2
  CMP   [HCARDW_T12],14                { KING LEAD (RUSINOW)? }
  JE    @CKL4_2
  JMP   @CKL5

@CKL4_2:
  TEST  byte [EBX+CSTAT_T12],$80       { ACE IS NOT PLAYED CARD ? }
  JZ    @CKL6
  MOV   AL, byte [EBX+CSTAT_T12]
  AND   AL,3                        { AL: PLAYED SIDE. }
  CMP   AL,[HLEADW_T12]
  JNE   @CKL6
  CMP   [LEADAK_],0                 { K FROM AK OPTION ? }
  JE    @CKL9
  MOV   CL,[HSUIT_T12]
  CMP   CL,[OLSUIT_]                { OPENING LEAD SUIT ? }
  JNE   @CKL9
  JMP   @CKL6_2                     { => DOUBLETON OR SINGLETON CHECK }

@CKL5:
  CMP   [HCARDW_T12],0                 { ACE LEAD? }
  JE    @CKL5_2
  JMP   @CKL6

@CKL5_2:
  TEST  byte [EBX+1+CSTAT_T12],$80     { KING IS NOT PLAYED CARD ? }
  JZ    @CKL6
  MOV   AL, byte [EBX+1+CSTAT_T12]
  AND   AL,3                        { AL: PLAYED SIDE. }
  CMP   AL,[HLEADW_T12]
  JNE   @CKL6
  CMP   [LEADAK_],0                 { K FROM AK OPTION ? }
  JE    @CKL6_2                     { => DOUBLETON OR SINGLETON CHECK }
  MOV   CL,[PLSIDE_T12]
  CMP   [DUMMY_],CL                 { A FROM AK IS OK FOR DECLARER }
  JE    @CKL9
  CMP   [DECLS_],CL
  JE    @CKL9
  MOV   CL,[HSUIT_T12]
  CMP   CL,[OLSUIT_]                { A FROM AK IS OK FOR DEFENDER ONLY WHEN O.L. }
  JE    @CKL9
  JMP   @CKL6_2                     { => DOUBLETON OR SINGLETON CHECK }

@CKL6:
  ADD   BL,[HCARDW_T12]
  INC   BX
  CMP   [HCARDW_T12],13
  JL    @CKL6_0
  SUB   BX,15

@CKL6_0:
  TEST  byte [EBX+CSTAT_T12],$80       { NEXT LOWER (HIGHER IF RUSINOW) CARD IS NOT PLAYED CARD ? }
  JZ    @CKL6_0B
  MOV   AL, byte [EBX+CSTAT_T12]
  AND   AL,3                        { AL: PLAYED SIDE. }
  CMP   AL,[HLEADW_T12]
  JE    @CKL9

@CKL6_0B:                           { / NO NEXT LOWER CARDS (OR HIGHER IF RUSINOW) / }
  CMP   [KQFLAG_T12],1
  JE    @CKL9
  CMP   [HCARDW_T12],0                 { ACE LEAD ? }
  JNE   @CKL6_2
  MOV   AL,[HSUIT_T12]                 { ACE LEAD IS OK UNLESS OPENING LEAD AND ACE FROM AK SIGNAL }
  CMP   AL,[OLSUIT_]                { OPENING LEAD ? }
  JNE   @CKL9
  CMP   byte [CNTRCT_+1],6          { SLAM CONTRCT ==> OK }
  JGE   @CKL9
  CMP   [LEADAK_],1                 { A FROM AK OPTION ? }
  JNE   @CKL9
  CMP   [TSUIT_],4                  { A FROM Axx.. IS NG WHEN NOTRUMP }
  JE    @CKL8
  TEST  [R2SEED_T12],$C000             { A FROM Axx.. IS OK IN 25% OF FREQUENCY WHEN TRUMP CONTRACT }
  JZ    @CKL9
  JMP   @CKL8

 {         DOUBLETONE OR SINGLETONE CHECK. }

@CKL6_2:                            { /DOUBLETONE OR SINGLETONE CHECK./ }
  XOR   CH,CH                       { CH: CARD COUNT }
  MOV   [HIGHERC_T12],0                { HIGHERC: =1 IF ONE HIGHER CARD THAN HCARD EXISTS }
  MOV   DL,[HSUIT_T12]
  MOV   CL,6
  SHL   DL,CL                       { DL: SUIT NO. }
  XOR   AX,AX
  MOV   AL,[HLEADW_T12]
  MOV   BL,13
  MUL   BL                          { AX: SIDE NO * 13 }
  XOR   BX,BX
  MOV   BL,[NSCARD_T12]
  DEC   BX

@CKL6_3:
  MOV   DI,AX
  ADD   DI,BX
  MOV   DH, byte [EDI+RHND_T12]
  AND   DH,$C0
  CMP   DL,DH
  JNE   @CKL6_4
  MOV   DH, byte [EDI+RHND_T12]
  AND   DH,$F
                                    { CHECK K FROM AK DOUBLETON (EXCEPTIONAL CASE) }
  CMP   [HCARDW_T12],1                 { A LEAD FROM AK DOUBLETON IS ALWAYS ALLOWED   }
  JNE   @CKL6_3D
  CMP   DH,0                        { K LEAD FROM AK ? }
  JNE   @CKL6_3D
  MOV   CL,[PLSIDE_T12]
  CMP   [DUMMY_],CL                 { K FROM AK IS OK FOR DECLARER }
  JE    @CKL6_3C
  CMP   [DECLS_],CL
  JE    @CKL6_3C
  CMP   [LEADAK_],0                 { K FROM AK OPTION ? ==>NG }
  JE    @CKL6_3D
  MOV   CL,[HSUIT_T12]
  CMP   CL,[OLSUIT_]                { NOT OPENING LEAD SUIT ? ==> NG }
  JNE   @CKL6_3D

@CKL6_3C:
  INC   CH
  JMP   @CKL6_4

@CKL6_3D:
  INC   CH
  CMP   DH,[HCARDW_T12]                { HIGHER RANK CARD ? }
  JGE   @CKL6_4
  CMP   [HIGHERC_T12],1                { TWO HIGHER CARDS ? }
  JE    @CKL8
  MOV   [HIGHERC_T12],1                { ONE HIGHER CARD EXISTS }

@CKL6_4:
  DEC   BX
  JNS   @CKL6_3

  XOR   AX,AX
  MOV   AL,[HSUIT_T12]
  MOV   BL,13
  MUL   BL                          { AX: SUIT NO * 13 }
  XOR   BX,BX
  MOV   BL,12

@CKL6_6:
  MOV   DI,AX
  ADD   DI,BX
  TEST  byte [EDI+CSTAT_T12],$80       { NOT PLAYED CARD ? }
  JZ    @CKL6_8
  MOV   DL, byte [EDI+CSTAT_T12]
  AND   DL,3                        { DL: PLAYED SIDE. }
  CMP   DL,[HLEADW_T12]
  JNE   @CKL6_8
  INC   CH

@CKL6_8:
  DEC   BX
  JNS   @CKL6_6

  CMP   CH,2                        { SINGLETON OR DOUBLETON ? }
  JG    @CKL6_10
  CMP   [HIGHERC_T12],0                { NO HIGHER CARD ? }
  JNE   @CKL8

  XOR   BX,BX
  CMP   [HCARDW_T12],1                 { K FROM K OR Kx ? }
  JE    @CKL6_9
  CMP   [HCARDW_T12],14
  JE    @CKL6_9
  CMP   CH,1                        { SINGLETON ? }
  JE    @CKL9
  CMP   [HCARDW_T12],2                 { Q FROM Qx ? }
  JE    @CKL6_9
  CMP   [HCARDW_T12],15
  JE    @CKL6_9
  JMP   @CKL9

@CKL6_9:
  MOV   BL,[HSUIT_T12]
  SHL   BX,2
  ADD   BL,[HLEADW_T12]
  XOR   BX,1                        { REAL SUIT OF LEADER'S PARTNER ? }
  CMP   byte [EBX+PSUITMN_],3
  JGE   @CKL9
                                    { DECREASE 50% 0F FREQUENCY    }
  TEST  [R2SEED_T12],$4000             { IF LEAD FROM Kx, Qx, or K }
  JZ    @CKL9
  JMP   @CKL8

@CKL6_10:                           { 3+CARD }
  CMP   [HIGHERC_T12],0                { NO HIGHER CARD ? }
  JNE   @CKL7
  XOR   BX,BX
  MOV   BL,[HSUIT_T12]
  SHL   BX,2
  ADD   BL,[HLEADW_T12]
  XOR   BX,1                        { REAL SUIT OF LEADER'S PARTNER ? }
  CMP   byte [EBX+PSUITMN_],3
  JL    @CKL7
  MOV   AL,[PLSIDE_T12]
  CMP   [DUMMY_],AL                 { HONOR LEAD FROM Hxx.. IS OK FOR DECLARER IF PARTNER'S REAL SUIT }
  JE    @CKL9
  CMP   [DECLS_],AL
  JE    @CKL9

@CKL7:
  MOV   AL,[HSUIT_T12]
  CMP   AL,[OLSUIT_]                { OPENING LEAD SUIT ? ==> NG }
  JE    @CKL8
                                    { 10 FROM (H)10xx.., J FROM (H)Jxx.. (EXCEPTIONAL CASE) }
  CMP   [HCARDW_T12],3
  JE    @CKL9
  CMP   [HCARDW_T12],4
  JE    @CKL9

@CKL8:
  INC   [DFACT_T12]                    { DFACT=DFACT+2 IF 3 OR MORE CARD }
  INC   [DFACT_T12]

@CKL9:
  DEC   [HSUIT_T12]
  JS    @CXL1
  JMP   @CKH2

 { ****** (2) CHECK XLEAD (SMALL CARD OPENING LEAD)       ****** }
 { ****** ALSO CHECK J, 10, 9 IF ZERO AND TWO HIGHER LEAD ****** }

@CXL1:
  MOV   [XSUIT_T12],3                  { XSUIT: SUIT NO. }
  MOV   AL,[PLSIDE_T12]
  CMP   [DUMMY_],AL                 { DECLARER SIDE? }
  JE    @CXL1_1
  CMP   [DECLS_],AL
  JNE   @CXL1A

@CXL1_1:
  CMP   [USEINFO_T12],1
  JNE   @CDF1
                                    {===== XSUIT LOOP START ===== }
@CXL1A:
  MOV   AL,[XSUIT_T12]                 { TRUMP SUIT LEAD ? }
  CMP   AL,[TSUIT_]
  JNE   @CXL1A_2
  MOV   AL,[PLSIDE_T12]
  CMP   [DUMMY_],AL                 { IGNORE IF DECLARER SIDE }
  JE    @CXL16
  CMP   [DECLS_],AL
  JE    @CXL16

@CXL1A_2:
  MOV   [ZEROTWOW_T12],0               { ZEROTWOW=0 IF SMALL CARD LEAD }
  MOV   [CARD10_T12],0                 {         =1 IF J, 10, 9 OF ZERO TWO LEAD }
  MOV   [CARD9_T12],0
  MOV   [CARD8_T12],0
  MOV   [CARD7_T12],0
  MOV   BL,[XSUIT_T12]
  XOR   BH,BH
  MOV   AL, byte [EBX+XCARD_]
  MOV   [XCARDW_T12],AL
  MOV   AL, byte [EBX+XLEAD_]
  MOV   [XLEADW_T12],AL
  CMP   AL,4
  JE    @CXL1B
  CMP   AL,[PLSIDE_T12]                { SMALL LEAD SIGNAL OF PLSIDE? }
  JE    @CXL16
  JMP   @CXL2

@CXL1B:
  CMP   [TSUIT_],4
  JNE   @CXL1C
  CMP   [ZEROTWON_],1               { ZERO OR TWO HIGHER LEAD ? }
  JE    @CXL1D
  JMP   @CXL16

@CXL1C:
  CMP   [ZEROTWOT_],1               { ZERO OR TWO HIGHER LEAD ? }
  JE    @CXL1D
  JMP   @CXL16

@CXL1D:
  MOV   AL, byte [EBX+HCARD_]
  MOV   [XCARDW_T12],AL
  MOV   AL, byte [EBX+HLEAD_]
  MOV   [XLEADW_T12],AL
  CMP   AL,4
  JE    @CXL16
  CMP   AL,[PLSIDE_T12]
  JE    @CXL16
  CMP   [XCARDW_T12],3                 { J, 10, 9? }
  JL    @CXL16
  MOV   [ZEROTWOW_T12],1

{ ===== COUNTING CARDS ====================================================== }

@CXL2:
  MOV   [SCN_T12],0         { SCN: SMALL CARD COUNT. }
                         { BIT 15-8   HIGHER CARD THAN LEAD CARD. (NOT INCLUDING HONOUR) }
                         { BIT  7-0   EQUAL OR LOWER CARD THAN LEAD CARD. }
  XOR   CH,CH            { CH: HONOR CARD COUNT (HIGHER CARD THAN LEAD CARD.)}
  MOV   [ACOUNT_T12],0      { ACOUNT:  ACE COUNT }
  MOV   [AKCOUNT_T12],0     { AKCOUNT: ACE AND KING COUNT }
  MOV   [KQCOUNT_T12],0     { KQCOUNT: KING AND QUEEN COUNT }
  MOV   [QJCOUNT_T12],0     { QJCOUNT: QUEEN AND JACK COUNT }
  MOV   [JTCOUNT_T12],0     { JTCOUNT: JACK AND TEN COUNT }
  MOV   [AQTCOUNT_T12],0    { AQTCOUNT: ACE, QUEEN, AND TEN COUNT }
  MOV   [AKTCOUNT_T12],0    { AKTCOUNT: ACE, KING, AND TEN COUNT }
  MOV   DL,[XSUIT_T12]
  MOV   CL,6
  SHL   DL,CL                       { DL: SUIT NO. }
  XOR   AX,AX
  MOV   AL,[XLEADW_T12]
  MOV   BL,13
  MUL   BL                          { AX: SIDE NO * 13 }
  XOR   BX,BX
  MOV   BL,[NSCARD_T12]
  DEC   BX

@CXL3:
  MOV   DI,AX
  ADD   DI,BX
  MOV   DH, byte [EDI+RHND_T12]
  AND   DH,$C0
  CMP   DL,DH
  JNE   @CXL5
  MOV   DH, byte [EDI+RHND_T12]
  AND   DH,$F
  CMP   DH,4                        { 10 ? }
  JNE   @CXL3_2
  MOV   [CARD10_T12],1

@CXL3_2:
  CMP   DH,5                        { 9 ? }
  JNE   @CXL3_4
  MOV   [CARD9_T12],1

@CXL3_4:
  CMP   DH,6                        { 8 ? }
  JNE   @CXL3_5
  MOV   [CARD8_T12],1

@CXL3_5:
  CMP   DH,7                        { 7 ? }
  JNE   @CXL3_6
  MOV   [CARD7_T12],1

@CXL3_6:
  CMP   DH,[XCARDW_T12]
  JGE   @CXL4_8
  CMP   DH,4                        { HONOUR CARD ? }
  JLE   @CXL4
  ADD   [SCN_T12],$100
  JMP   @CXL5

@CXL4:
  INC   CH
  CMP   DH,0                        { A ? }
  JNE   @CXL4_1
  INC   [ACOUNT_T12]
  INC   [AQTCOUNT_T12]
  INC   [AKCOUNT_T12]
  INC   [AKTCOUNT_T12]
  JMP   @CXL5

@CXL4_1:
  CMP   DH,1                        { K ? }
  JNE   @CXL4_2
  INC   [AKCOUNT_T12]
  INC   [KQCOUNT_T12]
  INC   [AKTCOUNT_T12]
  JMP   @CXL5

@CXL4_2:
  CMP   DH,2                        { Q ? }
  JNE   @CXL4_3
  INC   [KQCOUNT_T12]
  INC   [QJCOUNT_T12]
  INC   [AQTCOUNT_T12]
  JMP   @CXL5

@CXL4_3:
  CMP   DH,3                        { J ? }
  JNE   @CXL4_4
  INC   [QJCOUNT_T12]
  INC   [JTCOUNT_T12]
  JMP   @CXL5

@CXL4_4:
  CMP   DH,4                        { T ? }
  JNE   @CXL5
  INC   [AQTCOUNT_T12]
  INC   [JTCOUNT_T12]
  INC   [AKTCOUNT_T12]
  JMP   @CXL5

@CXL4_8:
  INC   [SCN_T12]

@CXL5:
  DEC   BX
  JNS   @CXL3

  XOR   AX,AX
  MOV   AL,[XSUIT_T12]
  MOV   BL,13
  MUL   BL                          { AX: SUIT NO * 13 }
  XOR   BX,BX
  MOV   BL,12

@CXL7:
  MOV   DI,AX
  ADD   DI,BX
  TEST  byte [EDI+CSTAT_T12],$80       { NOT PLAYED CARD ? }
  JZ    @CXL9
  MOV   DL, byte [EDI+CSTAT_T12]
  AND   DL,3                        { DL: PLAYED SIDE. }
  CMP   DL,[XLEADW_T12]
  JNE   @CXL9
  CMP   BL,4                        { 10 ? }
  JNE   @CXL7_2
  MOV   [CARD10_T12],1

@CXL7_2:
  CMP   BL,5                        { 9 ? }
  JNE   @CXL7_4
  MOV   [CARD9_T12],1

@CXL7_4:
  CMP   BL,6                        { 8 ? }
  JNE   @CXL7_5
  MOV   [CARD8_T12],1

@CXL7_5:
  CMP   BL,7                        { 7 ? }
  JNE   @CXL7_6
  MOV   [CARD7_T12],1

@CXL7_6:
  CMP   BL,[XCARDW_T12]
  JGE   @CXL8_8
  CMP   BL,4                        { HONOUR CARD ? }
  JLE   @CXL8
  ADD   [SCN_T12],$100
  JMP   @CXL9

@CXL8:
  INC   CH
  CMP   BL,0                        { A ? }
  JNE   @CXL8_1
  INC   [ACOUNT_T12]
  INC   [AQTCOUNT_T12]
  INC   [AKTCOUNT_T12]
  JMP   @CXL9

@CXL8_1:
  CMP   BL,1                        { K ? }
  JNE   @CXL8_2
  INC   [KQCOUNT_T12]
  INC   [AKTCOUNT_T12]
  JMP   @CXL9

@CXL8_2:
  CMP   BL,2                        { Q ? }
  JNE   @CXL8_3
  INC   [KQCOUNT_T12]
  INC   [QJCOUNT_T12]
  INC   [AQTCOUNT_T12]
  JMP   @CXL9

@CXL8_3:
  CMP   BL,3                        { J ? }
  JNE   @CXL8_4
  INC   [QJCOUNT_T12]
  INC   [JTCOUNT_T12]
  JMP   @CXL9

@CXL8_4:
  CMP   BL,4                        { T ? }
  JNE   @CXL9
  INC   [AQTCOUNT_T12]
  INC   [JTCOUNT_T12]
  INC   [AKTCOUNT_T12]
  JMP   @CXL9

@CXL8_8:
  INC   [SCN_T12]

@CXL9:
  DEC   BX
  JNS   @CXL7

{ ===== CHECKING SIGNALS ===================================================== }

  CMP   [ZEROTWOW_T12],1               { ZERO OR TWO HIGHER LEAD ? }
  JNE   @CXL9_2
  MOV   AL,[PLSIDE_T12]
  CMP   [DUMMY_],AL                 { DECLARER SIDE? }
  JE    @CXL9_0A
  CMP   [DECLS_],AL
  JNE   @CXL9_0B

@CXL9_0A:
  CMP   [TRSTHONO_],1               { DECLARER TRUST HONOUR LEAD SIGNALS? }
  JNE   @CXL9_2
                                    { / ZERO OR TWO HIGHER LEAD (J,10,9) / }
@CXL9_0B:
  CMP   CH,0                        { NO HIGHER CARDS ? }
  JNE   @CXL9_1
  CMP   [XCARDW_T12],4                 { 10 LEAD ? }
  JNE   @CXL16
  MOV   AX,[SCN_T12]
  CMP   AL,2                        { DOUBLETON OR SINGLETON ? }
  JLE   @CXL16
  CMP   [CARD9_T12],1
  JNE   @CXL15                      { ==> DFACT=DFACT+2 (10 GUARANTEES 9 IF NO HIGHER CARDS)}
  JMP   @CXL16

@CXL9_1:
  CMP   [XCARDW_T12],3                 { J LEAD ? }
  JE    @CXL15                      { ==> DFACT=DFACT+2 (J GUARANTEES NO HIGHER CARDS)}
  CMP   CH,2                        { TWO HIGHER CARDS ? }
  JE    @CXL16
  JMP   @CXL15                      { ==> DFACT=DFACT+2 }

@CXL9_2:                            { / SMALL CARD LEAD / }
  MOV   AL,[XSUIT_T12]
  CMP   AL,[TSUIT_]                 { TRUMP SUIT ? }
  JNE   @CXL9_2_2
  MOV   AX,[SCN_T12]
  CMP   AL,1                        { LOWEST CARD ? }
  JNE   @CXL15
  JMP   @CXL16

@CXL9_2_2:
  CMP   [SCN_T12],1                    { ONLY 1 SMALL CARD? }
  JNE   @CXL9_3
  CMP   CH,1                        { LEAD x FROM Hx ?  }
  JE    @CXL15                      { ==> DFACT=DFACT+2 }

@CXL9_3:
  CMP   CH,0                        { HONOUR CARD EXIST ? }
  JE    @CXL9_5
  CMP   [L10ASX_],1                 { TREAT 10 AS SMALL CARD ? }
  JNE   @CXL9_3_2
  CMP   [JACKNEW_],1                { ONLY SUIT CONTRACT WHEN JACK }
  JNE   @CXL9_3_1
  CMP   [TSUIT_],4
  JE    @CXL9_3_2

@CXL9_3_1:
  CMP   CH,1
  JNE   @CXL9_3_2
  CMP   [CARD10_T12],1                 { ONLY ONE HONOR (TEN) ? }
  JE    @CXL9_5

@CXL9_3_2:
  CMP   CH,2                        { 2 OR LESS HONOUR CARDS ? }
  JG    @CXL9_3_4
  CMP   [JTCOUNT_T12],2                { J109 ? }
  JNE   @CXL9_4
  CMP   [CARD9_T12],1
  JNE   @CXL9_4
  JMP   @CXL15

@CXL9_3_4:
  CMP   CH,3
  JNE   @CXL15
  CMP   [AQTCOUNT_T12],3               { AQ10 3 HONORS ?}
  JE    @CXL9_4
  CMP   [TSUIT_],4
  JNE   @CXL15                      { ==> DFACT=DFACT+2 }
  CMP   [AKTCOUNT_T12],3               { AK10 3 HONORS ?}
  JE    @CXL9_4
  JMP   @CXL15                      { ==> DFACT=DFACT+2 }

@CXL9_4:
  CMP   [SCN_T12],1                    { ONLY 1 SMALL CARD? }
  JNE   @CXL9_4_1
  CMP   [AKCOUNT_T12],2                { AKx ? }
  JE    @CXL15                      { ==> DFACT=DFACT+2 }
  CMP   [KQCOUNT_T12],2                { KQx ? }
  JE    @CXL15                      { ==> DFACT=DFACT+2 }
  CMP   [QJCOUNT_T12],2                { QJx ? }
  JE    @CXL15                      { ==> DFACT=DFACT+2 }
  CMP   [JTCOUNT_T12],2                { JTx ? }
  JE    @CXL15                      { ==> DFACT=DFACT+2 }

@CXL9_4_1:
  CMP   [TSUIT_],4                  { TRUMP CONTRACT ? }
  JE    @CXL9_8
  CMP   [ACOUNT_T12],0                 { NO ACE ? }
  JE    @CXL9_4_2
  CMP   [KQCOUNT_T12],1                { AK OR AQ EXISTS ? }
  JGE   @CXL15                      { ==> DFACT=DFACT+2 }

  TEST  [R2SEED_T12],$2000             { ACE UNDER LEAD -> DECREASE 50% OF FREQUENCY }
  JZ    @CXL15                      { ==> DFACT=DFACT+2 }
  MOV   AL,[XSUIT_T12]
  CMP   AL,[OLSUIT_]                { OPENING LEAD SUIT ? }
  JNE   @CXL9_4_2
  TEST  [R2SEED_T12],$1000             { ACE UNDER LEAD -> DECREASE 75% OF FREQUENCY }
  JZ    @CXL15                      { ==> DFACT=DFACT+2 }
  MOV   AL,[PLSIDE_T12]
  CMP   [DUMMY_],AL                 { PLSIDE IS DEFENDER ? }
  JE    @CXL9_4_2
  CMP   [DECLS_],AL
  JE    @CXL9_4_2                   { ACE UNDER LEAD -> DECREASE 100% (NEVER) }
  JMP   @CXL15                      { ==> DFACT=DFACT+2 }

@CXL9_4_2:
  MOV   AL,[XSUIT_T12]
  CMP   AL,[OLSUIT_]                { OPENING LEAD SUIT ? }
  JNE   @CXL9_8
  MOV   AL,[PLSIDE_T12]
  CMP   [DUMMY_],AL                 { PLSIDE IS DEFENDER ? }
  JE    @CXL9_8
  CMP   [DECLS_],AL
  JE    @CXL9_8
  CMP   [KQCOUNT_T12],2                { KQ EXISTS ? }
  JE    @CXL15                      { ==> DFACT=DFACT+2 }
  CMP   [QJCOUNT_T12],2                { QJ EXISTS ? }
  JE    @CXL15                      { ==> DFACT=DFACT+2 }
  CMP   [JTCOUNT_T12],2                { JT EXISTS ? }
  JE    @CXL15                      { ==> DFACT=DFACT+2 }
  JMP   @CXL9_8

 {      ** NO HONOUR CARDS ** }

@CXL9_5:
  MOV   AL,[PLSIDE_T12]
  CMP   [DUMMY_],AL                 { DECLARER SIDE? }
  JE    @CXL9_5A
  CMP   [DECLS_],AL
  JNE   @CXL9_5B

@CXL9_5A:
  CMP   [TRSTLENG_],1               { DECLARER TRUST LENGTH LEAD SIGNALS? }
  JNE   @CXL16
  CMP   [JACKNEW_],1                { DECLARER TRUST JACK'S NEW SUIT LEAD }
  JE    @CXL9_5B
  CMP   [TSUIT_],4
  JE    @CXL9_5A2
  CMP   [WBRIDGE5_],1               { DECLARER TRUST WBRIDGE5'S PARITY LEAD }
  JE    @CXL9_5B

@CXL9_5A2:
  MOV   AL,[XSUIT_T12]                 { DECLARER TRUST OPENING LEAD ONLY }
  CMP   AL,[OLSUIT_]
  JNE   @CXL16

@CXL9_5B:
  MOV   AX,[SCN_T12]                   { AH: HIGHER CARD THAN LEAD CARD }
  CMP   [L10ASX_],1
  JNE   @CXL9_5C
  CMP   [JACKNEW_],1                { ONLY SUIT CONTRACT WHEN JACK }
  JNE   @CXL9_5B2
  CMP   [TSUIT_],4
  JE    @CXL9_5C

@CXL9_5B2:
  ADD   AH,[CARD10_T12]                { TREAT 10 AS SMALL CARD }

@CXL9_5C:
  MOV   DL,AL
  ADD   DL,AH                       { DL: TOTAL LENGTH }
  CMP   DL,3
  JL    @CXL9_5G
{                                   / CHECK JACK'S SECOND LEAD / }
  MOV   AL,[XSUIT_T12]                 { OPENING LEAD? }
  CMP   AL,[OLSUIT_]
  JE    @CXL9_5E
  CMP   [JACKNEW_],1                { DECLARER TRUST JACK'S NEW SUIT LEAD }
  JNE   @CXL9_5E
  MOV   AX,[SCN_T12]                   { AL: EQUAL OR LOWER CARD THAN LEAD CARD }
  CMP   AL,1                        { LOWEST CARD FROM xxx...? }
  JE    @CXL15                      { ==> DFACT=DFACT+2 }
  JMP   @CXL16

@CXL9_5E:
  CMP   DL,3
  JE    @CXL9_6
  JMP   @CXL9_7

 {                                  / SINGLETON OR DOUBLETON / }
@CXL9_5G:
  CMP   [LFROMXX_],0
  JE    @CXL9_5K
  CMP   AL,1                        { LOWEST FROM xx OR x ? }
  JNE   @CXL15                      { ==> DFACT=DFACT+2 }
  JMP   @CXL16

@CXL9_5K:
  CMP   AH,0                        { TOP OF NOTHING ? }
  JNE   @CXL15                      { ==> DFACT=DFACT+2 }
  JMP   @CXL16

 {                                  / 3-CARD / }
@CXL9_6:
  CMP   [L10ASX_],1                 { SECOND FROM 10xx WHEN L10ASX=1 }
  JNE   @CXL9_6C
  CMP   [CARD10_T12],1
  JNE   @CXL9_6C
  CMP   [CARD9_T12],1
  JE    @CXL15                      { ==> DFACT=DFACT+2 (10 FROM 109x)}
  CMP   AH,1
  JNE   @CXL15                      { ==> DFACT=DFACT+2 }
  JMP   @CXL16

@CXL9_6C:
  MOV   DH,[S3LEADN_]
  CMP   [TSUIT_],4                  { NOTRUMP ? }
  JE    @CXL9_6D
  MOV   DH,[S3LEADT_]               { DH: S3LEADx }

@CXL9_6D:
  CMP   DH,0                        { Top from xxx ? }
  JNE   @CXL9_6E
  CMP   AH,0
  JNE   @CXL15                      { ==> DFACT=DFACT+2 }
  JMP   @CXL16

@CXL9_6E:
  CMP   DH,1                        { 2nd from xxx ? }
  JNE   @CXL9_6F
  CMP   AH,1
  JNE   @CXL15                      { ==> DFACT=DFACT+2 }
  JMP   @CXL16
 {                                    3rd from xxx }
@CXL9_6F:
  CMP   AH,2
  JNE   @CXL15                      { ==> DFACT=DFACT+2 }
  JMP   @CXL16
 {                                  / 4+CARD / }
@CXL9_7:
  CMP   [TSUIT_],4                  { DH: S4LEADx OR S5LEADx }
  JNE   @CXL9_7B
  MOV   DH,[S4LEADN_]
  CMP   DL,4
  JE    @CXL9_7C
  MOV   DH,[S5LEADN_]
  JMP   @CXL9_7D

@CXL9_7B:
  MOV   DH,[S4LEADT_]
  CMP   DL,4
  JE    @CXL9_7C
  MOV   DH,[S5LEADT_]
  JMP   @CXL9_7D

@CXL9_7C:                           { JUST 4-CARD }
  CMP   DH,0
  JNE   @CXL9_7D
  CMP   [EXLEADXXXX_],1             { EXCEPTIONAL LEAD CASE FROM xxxx ? }
  JNE   @CXL9_7D

  CMP   [TSUIT_],4
  JNE   @CXL9_7C_4
  MOV   BL,[XSUIT_T12]                 { LENGTH LEAD FROM xxxx IF PARTNER'S SUIT ? }
  XOR   BH,BH
  SHL   BX,2
  ADD   BL,[XLEADW_T12]
  CMP   byte [EBX+PSUITMN_],3       { LEADER SHOWS SUPPORT ? }
  JGE   @CXL9_7C_4
  XOR   BX,1
  CMP   byte [EBX+PSUITMN_],3       { REAL SUIT OF LEADER'S PARTNER ? }
  JL    @CXL9_7C_4
  MOV   DH,2
  JMP   @CXL9_7D

@CXL9_7C_4:                         { 2ND FROM 9xxx ? }
  CMP   [CARD9_T12],1
  JNE   @CXL9_7D
  CMP   [CARD8_T12],1                  { 98xx ? }
  JE    @CXL9_7D
  MOV   DH,1

@CXL9_7D:                           { EXCEPTIONAL CASE WHEN 2ND FROM xxxx.. }
  CMP   DH,1                        {   9 FROM 98xx.. POSSIBLE }
  JNE   @CXL9_7D_4                  {   8 FROM 87xx.. POSSIBLE }
  CMP   [CARD9_T12],1
  JNE   @CXL9_7D_2
  CMP   [CARD8_T12],1                  { 98xx.. ? }
  JNE   @CXL9_7D_4
  CMP   AH,0                        { TOP ? }
  JE    @CXL16
  JMP   @CXL9_7D_4

@CXL9_7D_2:
  CMP   [CARD8_T12],1
  JNE   @CXL9_7D_4
  CMP   [CARD7_T12],1                  { 87xx.. ? }
  JNE   @CXL9_7D_4
  CMP   AH,0                        { TOP ? }
  JE    @CXL16

@CXL9_7D_4:
  CMP   [L2ND109_],0                { 2ND FROM 10xxx.. AND 9xxx.., TOP FROM xxxx.. ? }
  JE    @CXL9_7F
  CMP   AH,0                        { TOP ? }
  JE    @CXL16
  CMP   AH,1
  JNE   @CXL15                      { ==> DFACT=DFACT+2 }
  CMP   [CARD10_T12],1
  JNE   @CXL9_7E
  CMP   [CARD9_T12],1                  { 109xx.. ? }
  JE    @CXL15                      { ==> DFACT=DFACT+2 }
  JMP   @CXL16

@CXL9_7E:
  CMP   [CARD9_T12],1
  JNE   @CXL15                      { ==> DFACT=DFACT+2 }
  CMP   [CARD8_T12],1                  { 98xx.. ? }
  JE    @CXL15                      { ==> DFACT=DFACT+2 }
  JMP   @CXL16

@CXL9_7F:
  CMP   DH,0                        { Top from xxxx.. ? }
  JNE   @CXL9_7G
  CMP   AH,0
  JNE   @CXL15                      { ==> DFACT=DFACT+2 }
  JMP   @CXL16

@CXL9_7G:
  CMP   DH,1                        { 2nd from xxxx.. ? }
  JNE   @CXL9_7H
  CMP   AH,1
  JNE   @CXL15                      { ==> DFACT=DFACT+2 }
  JMP   @CXL16
                                    { Same as Length Lead }
@CXL9_7H:
  JMP   @CXL10

 {      ** 1 OR 2 HONOUR CARDS ** }

@CXL9_8:
  MOV   AL,[PLSIDE_T12]
  CMP   [DUMMY_],AL                 { DECLARER SIDE? }
  JE    @CXL9_8A
  CMP   [DECLS_],AL
  JNE   @CXL9_8C

@CXL9_8A:
  CMP   [TRSTLENG_],1               { DECLARER TRUST LENGTH LEAD SIGNALS? }
  JNE   @CXL16
  CMP   [JACKNEW_],1                { DECLARER TRUST JACK'S NEW SUIT LEAD }
  JE    @CXL9_8C
  CMP   [TSUIT_],4
  JE    @CXL9_8B
  CMP   [WBRIDGE5_],1               { DECLARER TRUST WBRIDGE5'S PARITY LEAD }
  JE    @CXL9_8C

@CXL9_8B:
  MOV   AL,[XSUIT_T12]                 { DECLARER TRUST OPENING LEAD ONLY }
  CMP   AL,[OLSUIT_]
  JNE   @CXL16

@CXL9_8C:
  CMP   [LEADHXX_],0                { STANDARD LEAD FROM Hxx ? }
  JE    @CXL9_8_4
  CMP   CH,1                        { ONE HONOR? }
  JNE   @CXL9_8_4
  MOV   AX,[SCN_T12]                   { AH: HIGHER SMALL CARD THAN LEAD CARD }
  MOV   DL,AH                       { AL: EQUAL OR LOWER CARD THAN LEAD CARD }
  ADD   DL,AL
  CMP   DL,2                        { TWO SMALL CARDS ? }
  JNE   @CXL9_8_4
  CMP   AH,0                        { 2ND FROM Hxx ? }
  JNE   @CXL9_8_2
  JMP   @CXL16

@CXL9_8_2:
  JMP   @CXL15                      { ==> DFACT=DFACT+2 }

@CXL9_8_4:
  CMP   [XCARDW_T12],5                 { XLEAD IS 9? }
  JNE   @CXL9_10
  MOV   AL,[PLSIDE_T12]
  CMP   [DUMMY_],AL                 { DECLARER SIDE? }
  JE    @CXL9_9
  CMP   [DECLS_],AL
  JE    @CXL9_9
  CMP   [CARD10_T12],1                 { 9 FROM 10+9 ? }
  JE    @CXL15

@CXL9_9:
  CMP   [CARD8_T12],1                  { 9 FROM HONOUR+9+8 ? }
  JNE   @CXL10
  JMP   @CXL16

@CXL9_10:
  CMP   [XCARDW_T12],6                 { XLEAD IS 8? }
  JNE   @CXL10
  MOV   AL,[PLSIDE_T12]
  CMP   [DUMMY_],AL                 { DECLARER SIDE? }
  JE    @CXL10
  CMP   [DECLS_],AL
  JE    @CXL10
  CMP   [CARD10_T12],1                 { 8 FROM 10+9+8 ? }
  JNE   @CXL10
  CMP   [CARD9_T12],1
  JE    @CXL15

{ ** JUMP HERE EVEN IF NO HONORS ** }

@CXL10:
  MOV   AX,[SCN_T12]
  MOV   DL,AL
  ADD   DL,AH
  ADD   DL,CH                       { DL: TOTAL LENGTH }
  MOV   AL,AH
  XOR   AH,AH
  ADD   AL,CH                       { AX: PLAYED CARD ORDER }
  CMP   DL,3
  JE    @CXL10_1
  JG    @CXL10_2
  CMP   DL,1                        { SINGLETON ? }
  JE    @CXL16
  CMP   [JACKNEW_],1                { JACK MAY LEAD x FROM Hx DOUBLTON }
  JNE   @CXL15                      { WHEN NON OPENING LEAD            }
  MOV   AL,[XSUIT_T12]
  CMP   AL,[OLSUIT_]
  JE    @CXL15
  JMP   @CXL16

@CXL10_1:
  CMP   AX,2                        { LOWEST OF 3-CARD SUIT ? }
  JNE   @CXL15
  JMP   @CXL16

@CXL10_2:
  CMP   [TSUIT_],4
  JE    @CXL10_4
  CMP   [LENLEADT_],1
  JL    @CXL11
  JE    @CXL11_2
  CMP   [LENLEADT_],2
  JE    @CXL11_4
  JMP   @CXL11_4_2

@CXL10_4:
  CMP   [JACKNEW_],1                { LOWEST FROM Hxxx.. }
  JNE   @CXL10_6                    { WHEN JACK'S NON OPENING LEAD }
  MOV   CL,[XSUIT_T12]
  CMP   CL,[OLSUIT_]
  JE    @CXL10_6
  JMP   @CXL11_4_2

@CXL10_6:
  CMP   [LENLEADN_],1
  JL    @CXL11
  JE    @CXL11_2
  CMP   [LENLEADN_],2
  JE    @CXL11_4
  JMP   @CXL11_4_2

@CXL11:                             { / LENLEADx=0 / }
  CMP   AX,3                        { 4-TH BEST ? }
  JE    @CXL16
  JMP   @CXL15

@CXL11_2:                           { / LENLEADx=1 / }
  TEST  DL,1                        { 3RD FROM EVEN, LOW FROM ODD? }
  JNZ   @CXL11_3
  CMP   AX,2                        { 3RD FROM EVEN? }
  JE    @CXL16
  JMP   @CXL15

@CXL11_3:
  AND   [SCN_T12],$F
  CMP   [SCN_T12],1                    { LOWEST FROM ODD? }
  JE    @CXL16
  JMP   @CXL15

@CXL11_4:                           { / LENLEADx=2 / }
  TEST  DL,1                        { TOP/2ND/3RD FROM EVEN, 4TH FROM 6+EVEN, LOW FROM ODD? }
  JNZ   @CXL11_4A
  CMP   AX,0                        { TOP FROM EVEN? }
  JE    @CXL16
  CMP   AX,1                        { 2ND FROM EVEN? }
  JE    @CXL16
  CMP   AX,2                        { 3RD FROM EVEN? }
  JE    @CXL16
  CMP   DL,6
  JL    @CXL15
  CMP   AX,3                        { 4TH FROM 6+EVEN? }
  JE    @CXL16
  JMP   @CXL15

@CXL11_4A:
  AND   [SCN_T12],$F
  CMP   [SCN_T12],1                    { LOWEST FROM ODD? }
  JE    @CXL16
  JMP   @CXL15

@CXL11_4_2:                         { / LENLEADx=3 / }
  AND   [SCN_T12],$F                   { LOWEST ? }
  CMP   [SCN_T12],1
  JE    @CXL16
  JMP   @CXL15

@CXL15:
  ADD   [DFACT_T12],2                  { DFACT: DFACT+2 }

@CXL16:
  DEC   [XSUIT_T12]
  JS    @CDF1
  JMP   @CXL1A

 { ****** (3),(4) CHECK DEFENDER'S SIGNAL  ************************************ }

@CDF1:
  MOV   SI,3                        { SI: SUIT NO. }

@CDF2:                              { <=== SUIT LOOP TOP === }
  MOV   [CNTLOOP_T12],0
  CMP   byte [ESI+DFSIGN_],4
  JE    @CDF2_B
  MOV   AL,[PLSIDE_T12]
  CMP   byte [ESI+DFSIGN_],AL       { ATTITUDE SIGNAL OF PLSIDE? }
  JE    @C_NEXT
  JMP   @CDF2_2

@CDF2_B:                            { <=== COUNT SIGNAL LOOP TOP === }
  CMP   [CNTLOOP_T12],0
  JNE   @CDF2_C
  CMP   byte [ESI+CNTSIG1_],4
  JE    @CN_NEXT
  MOV   AL,[PLSIDE_T12]
  CMP   byte [ESI+CNTSIG1_],AL      { COUNT SIGNAL OF PLSIDE? }
  JE    @CN_NEXT
  MOV   AL, byte [ESI+CNTSIG1_]
  MOV   [CNTSIGW_T12],AL
  MOV   AL, byte [ESI+CNTCARD1_]
  MOV   [CNTCARDW_T12],AL
  JMP   @CNT2_2

@CDF2_C:
  CMP   byte [ESI+CNTSIG2_],4
  JE    @CN_NEXT
  MOV   AL,[PLSIDE_T12]
  CMP   byte [ESI+CNTSIG2_],AL      { COUNT SIGNAL OF PLSIDE? }
  JE    @CN_NEXT
  MOV   AL, byte [ESI+CNTSIG2_]
  MOV   [CNTSIGW_T12],AL
  MOV   AL, byte [ESI+CNTCARD2_]
  MOV   [CNTCARDW_T12],AL
  JMP   @CNT2_2

 {     *** (3) ATTITUDE SIGNAL *** }

@CDF2_2:
  MOV   AL,[PLSIDE_T12]
  CMP   [DUMMY_],AL                 { DECLARER SIDE? }
  JE    @CDF2_3
  CMP   [DECLS_],AL
  JNE   @CDF2_5

@CDF2_3:
  CMP   [USEINFO_T12],1
  JNE   @C_NEXT
  CMP   [TRSTATTI_],1               { DECLARER TRUST ATTITUDE SIGNALS? }
  JE    @CDF2_5
  JMP   @C_NEXT

@CDF2_5:
  MOV   [SCN_T12],0                    { SCN: SMALL CARD COUNT.(JACK OR LOWER) }
                                    { BIT 15-8  HIGHER CARD THAN PLAYED CARD. }
                                    { BIT  7-0  EQUAL OR LOWER CARD THAN PLAYED CARD. }
  MOV   [SCN3_T12],0                   { SCN3: HIGHER CARD THAN PLAYED CARD. }
                                    {       NOT INCLUDING A,K,Q,J,10,9,8  }
  XOR   CH,CH                       { CH: COUNT OF ACE, KING AND QUEEN }
  XOR   CL,CL                       { CL: COUNT OF ACE, KING, QUEEN, JACK, 10 }
  MOV   [AKCOUNT_T12],0                { AKCOUNT: COUNT OF ACE AND KING }
  MOV   [ACOUNT_T12],0                 { ACOUNT:  COUNT OF ACE }
  MOV   [JCOUNT_T12],0                 { JCOUNT:  COUNT OF JACK }
  MOV   DX,SI
  SHL   DL,6                        { DL: SUIT NO. }
  XOR   AX,AX
  MOV   AL, byte [ESI+DFSIGN_]
  MOV   BL,13
  MUL   BL                          { AX: SIDE NO * 13 }
  XOR   BX,BX
  MOV   BL,[NSCARD_T12]
  DEC   BX

@CDF3:
  MOV   DI,AX
  PUSH  AX
  ADD   DI,BX
  MOV   DH, byte [EDI+RHND_T12]
  AND   DH,$C0
  CMP   DL,DH
  JNE   @CDF5
  MOV   DH, byte [EDI+RHND_T12]
  AND   DH,$F
  CMP   DH,2                        { ACE, KING OR QUEEN ? }
  JLE   @CDF4

  MOV   AL, byte [ESI+DFCARD_]
  AND   AL,$F                       { LOWER 4-BIT: CARD NO. }
  CMP   DH,AL
  JL    @CDF3_2
  INC   [SCN_T12]
  JMP   @CDF3_4

@CDF3_2:
  ADD   [SCN_T12],$100
  CMP   DH,6                        { 8 OR HIGHER ? }
  JLE   @CDF3_4
  INC   [SCN3_T12]

@CDF3_4:
  CMP   DH,4                        { JACK, 10 ? }
  JG    @CDF5
  INC   CL
  CMP   DH,3                        { JACK ? }
  JNE   @CDF5
  INC   [JCOUNT_T12]
  JMP   @CDF5

@CDF4:
  INC   CH
  INC   CL
  CMP   DH,1                        { ACE OR KING ? }
  JG    @CDF5
  INC   [AKCOUNT_T12]
  CMP   DH,0                        { ACE ? }
  JG    @CDF5
  INC   [ACOUNT_T12]

@CDF5:
  POP   AX
  DEC   BX
  JNS   @CDF3

  MOV   AX,SI
  MOV   BL,13
  MUL   BL                          { AX: SUIT NO * 13 }
  XOR   BX,BX
  MOV   BL,12

@CDF7:
  MOV   DI,AX
  PUSH  AX
  ADD   DI,BX
  TEST  byte [EDI+CSTAT_T12],$80       { NOT PLAYED CARD ? }
  JZ    @CDF9
  MOV   DL, byte [EDI+CSTAT_T12]
  AND   DL,3                        { DL: PLAYED SIDE. }
  CMP   DL, byte [ESI+DFSIGN_]
  JNE   @CDF9
  CMP   BL,2                        { ACE, KING OR QUEEN ? }
  JLE   @CDF8

  MOV   AL, byte [ESI+DFCARD_]
  AND   AL,$F                       { LOWER 4-BIT: CARD NO. }
  CMP   BL,AL
  JL    @CDF7_2
  INC   [SCN_T12]
  JMP   @CDF7_4

@CDF7_2:
  ADD   [SCN_T12],$100
  CMP   BL,6                        { 8 OR HIGHER ? }
  JLE   @CDF7_4
  INC   [SCN3_T12]

@CDF7_4:
  CMP   BL,4                        { JACK, 10 ? }
  JG    @CDF9
  INC   CL
  CMP   BL,3                        { JACK ? }
  JNE   @CDF9
  INC   [JCOUNT_T12]
  JMP   @CDF9

@CDF8:
  INC   CH
  INC   CL
  CMP   BL,1                        { ACE OR KING ? }
  JG    @CDF9
  INC   [AKCOUNT_T12]
  CMP   BL,0                        { ACE ? }
  JG    @CDF9
  INC   [ACOUNT_T12]

@CDF9:
  POP   AX
  DEC   BX
  JNS   @CDF7

  MOV   AX,[SCN_T12]
  CMP   AL,1                        { LOWEST CARD ? }
  JG    @CDF9_2
  CMP   [UPDWNA_],0
  JNE   @CDF9_3
  JMP   @CDF9_2B

@CDF9_2:
  MOV   AL,[PLSIDE_T12]
  CMP   [DUMMY_],AL                 { DECLARER SIDE ? }
  JE    @CDF9_2A
  CMP   [DECLS_],AL
  JE    @CDF9_2A
  CMP   [SCN3_T12],0                   { NO HIGHER SPOT CARD(2-7)? }
  JG    @CDFA                       { --> NG }

@CDF9_2A:
  CMP   [UPDWNA_],0
  JE    @CDF9_3
                                    { / NOT COME ON / }
@CDF9_2B:
  CMP   [TSUIT_],4                  { NOTRUMP ? }
  JE    @CDF9_2C
  MOV   AL, byte [ESI+DFCARD_]
  TEST  AL,$20
  JZ    @CDF9_2C                    { PARTNER LEAD A OR K AT OPENING LEAD OR BEFORE TRUMP IS PLAYED ? }
  CMP   CH,0
  JNE   @CDF9_2C
  MOV   AX,[SCN_T12]
  ADD   AL,AH
  CMP   AL,2
  JE    @CDFA                       { DOUBLETONE --> NG }

@CDF9_2C:
  MOV   AX,[SCN_T12]
  ADD   AL,AH
  ADD   AL,CH
  SUB   AL,CL
  CMP   AL,1                        { AT MOST ONE SMALL CARDS (2-9) --> OK }
  JLE   @CDF9_2H
  CMP   CH,1                        { ACE, KING, OR QUEEN EXIST ? }
  JG    @CDFA                       { TWO OR THREE  --> NG }
  JE    @CDF9_2D

  CMP   [JCOUNT_T12],0
  JE    @C_NEXT                     { NO A,K,Q,J --> OK }
  MOV   AL,[PLSIDE_T12]                { / J EXIST / }
  CMP   [DUMMY_],AL                 { DECLARER SIDE --> OK }
  JE    @C_NEXT
  CMP   [DECLS_],AL
  JE    @C_NEXT
  MOV   AL, byte [ESI+DFCARD_]
  TEST  AL,$40
  JNZ   @CDFA                       { PARTNER LEAD K AND DUMMY HAS ACE --> NG }
  JMP   @C_NEXT

@CDF9_2D:
  MOV   AL,[PLSIDE_T12]                { / ONE A,K, OR Q / }
  CMP   [DUMMY_],AL                 { DECLARER SIDE --> OK }
  JE    @CDF9_2H
  CMP   [DECLS_],AL
  JE    @CDF9_2H
  CMP   [ACOUNT_T12],0
  JNZ   @CDFA                       { ACE --> NG }
  MOV   AL, byte [ESI+DFCARD_]
  TEST  AL,$80                      { PARTNER LEAD A FROM Ax.. ? }
  JZ    @CDF9_2G
  CMP   [AKCOUNT_T12],0
  JNZ   @CDFA                       { KING --> NG }
  JMP   @C_NEXT                     { NO KING (MAY HAVE QUEEN) --> OK }

@CDF9_2G:
  TEST  AL,$10
  JNZ   @CDFA                       { PARTNER LEAD A(FROM AK), K OR Q --> NG }

  TEST  byte [ESI+DFCARD2_],1       { LEAD IS LOWER THAN J AND 2ND HAND PLAY A OR K AND }
  JZ    @CDF9_2H                    { (1) 2ND HAND DUMMY HAS AK ? OR              }
  CMP   [AKCOUNT_T12],0                { (2) 4TH HAND DUMMY DOES NOT HAVE A NOR K  ? }
  JZ    @CDFA                       { QUEEN --> NG }

@CDF9_2H:
  JMP   @C_NEXT                     { OTHERWISE --> OK }

                                    { / COME ON / }
@CDF9_3:
  CMP   [AKCOUNT_T12],0                { ACE OR KING EXIST ? }
  JNE   @C_NEXT
  CMP   CH,0                        { QUEEN EXIST ? }
  JE    @CDF9_3B

  TEST  byte [ESI+DFCARD2_],1       { LEAD IS LOWER THAN J AND 2ND HAND PLAY A OR K AND }
  JNZ   @C_NEXT                     { (1) 2ND HAND DUMMY HAS AK --> OK                  }
                                    { (2) 4TH HAND DUMMY DOES NOT HAVE A NOR K --> OK   }

  MOV   AL, byte [ESI+DFCARD_]
  TEST  AL,$80
  JNZ   @CDFA                       { PARTNER LEAD A FROM Ax.. --> NG }
  TEST  AL,$10
  JZ    @CDFA                       { PARTNER DID NOT LEAD A(FROM AK), K NOR Q --> NG }
  AND   AL,$F
  CMP   AL,2                        { SIGNAL CARD IS QUEEN (EXCEPTIONAL CASE)? }
  JNE   @C_NEXT
  CMP   [JCOUNT_T12],0                 { JACK EXIST ? }
  JNE   @C_NEXT
  MOV   AX,[SCN_T12]
  CMP   AL,2
  JGE   @CDFA                       { Q FROM Qxx.. --> NG }
  JMP   @C_NEXT

@CDF9_3B:                           { NO QUEEN }
  TEST  byte [ESI+DFCARD2_],1       { LEAD IS LOWER THAN J AND 2ND HAND PLAY A OR K AND }
  JNZ   @CDFA                       { (1) 2ND HAND DUMMY HAS AK --> NG                  }
                                    { (2) 4TH HAND DUMMY DOES NOT HAVE A NOR K -->NG    }

  CMP   [JCOUNT_T12],0                 { JACK EXIST ? }
  JE    @CDF9_4
  MOV   AL, byte [ESI+DFCARD_]
  TEST  AL,$40
  JNZ   @C_NEXT                     { PARTNER LEAD K AND DUMMY HAS ACE --> OK }

@CDF9_4:
  MOV   AX,[SCN_T12]
  ADD   AL,AH
  ADD   AL,CH
  CMP   AL,3                        { TRIPLETONE ? }
  JNE   @CDF9_5
  CMP   CL,2                        { 2 HONORS + SMALL (UNBLOCK PLAY) ? }
  JNE   @CDFA
  JMP   @C_NEXT

@CDF9_5:
  CMP   AL,2                        { DOUBLETONE ? }
  JNE   @CDFA
  CMP   CL,1                        { HONOR + SMALL (UNBLOCK PLAY) ? }
  JNE   @CDF9_6
  JMP   @C_NEXT

@CDF9_6:
  CMP   [TSUIT_],4                  { NOTRUMP ? }
  JE    @CDFA
  MOV   AL, byte [ESI+DFCARD_]
  TEST  AL,$10                      { PARTNER LEAD A , K OR Q ? }
  JZ    @CDFA
  MOV   AX,[SCN_T12]
  MOV   AL,AH
  XOR   AH,AH
  ADD   AL,CH
  CMP   AX,0
  JNE   @CDFA
  AND   [SCN_T12],$F
  CMP   [SCN_T12],2                    { SMALL DOUBLETONE ? }
  JNE   @CDFA
  JMP   @C_NEXT

@CDFA:
  ADD   [DFACT_T12],2                  { DFACT: DFACT+2 }
  JMP   @C_NEXT

 {     *** (4) COUNT SIGNAL *** }

@CNT2_2:
  MOV   AL,[PLSIDE_T12]
  CMP   [DUMMY_],AL                 { DECLARER SIDE? }
  JE    @CNT2_3
  CMP   [DECLS_],AL
  JNE   @CNT2_5

@CNT2_3:
  CMP   [USEINFO_T12],1
  JNE   @C_NEXT
  CMP   [TRSTCOUN_],1               { DECLARER TRUST COUNT SIGNALS? }
  JE    @CNT2_5
  JMP   @C_NEXT

@CNT2_5:
  MOV   [SCN_T12],0                    { SCN: SMALL CARD COUNT.(NOT INCLUDING HONOUR) }
                                    { BIT 15-8  HIGHER CARD THAN PLAYED CARD. }
                                    { BIT  7-0  EQUAL OR LOWER CARD THAN PLAYED CARD. }
  MOV   [SCN2_T12],0                   { SCN2: HIGHER CARD THAN PLAYED CARD. }
                                    {       NOT INCLUDING A,K,Q,J,10,9    }
  MOV   [SCN3_T12],0                   { SCN3: HIGHER CARD THAN PLAYED CARD. }
                                    {       NOT INCLUDING A,K,Q,J,10,9,8  }
  XOR   CH,CH                       { CH: COUNT OF A, K, Q, J, 10 }
  MOV   DX,SI
  SHL   DL,6                        { DL: SUIT NO. }
  XOR   AX,AX
  MOV   AL,[CNTSIGW_T12]
  MOV   BL,13
  MUL   BL                          { AX: SIDE NO * 13 }
  XOR   BX,BX
  MOV   BL,[NSCARD_T12]
  DEC   BX

@CNT3:
  MOV   DI,AX
  ADD   DI,BX
  MOV   DH, byte [EDI+RHND_T12]
  AND   DH,$C0
  CMP   DL,DH
  JNE   @CNT5
  MOV   DH, byte [EDI+RHND_T12]
  AND   DH,$F
  CMP   DH,[CNTCARDW_T12]
  JGE   @CNT4_2
  CMP   DH,4                        { A, K, Q, J, 10 ? }
  JLE   @CNT4
  ADD   [SCN_T12],$100
  CMP   DH,5
  JLE   @CNT5                       { 9 ? }
  INC   [SCN2_T12]
  CMP   DH,6
  JLE   @CNT5                       { 8 ? }
  INC   [SCN3_T12]
  JMP   @CNT5

@CNT4:
  INC   CH
  JMP   @CNT5

@CNT4_2:
  INC   [SCN_T12]

@CNT5:
  DEC   BX
  JNS   @CNT3

  MOV   AX,SI
  MOV   BL,13
  MUL   BL                          { AX: SUIT NO * 13 }
  XOR   BX,BX
  MOV   BL,12

@CNT7:
  MOV   DI,AX
  ADD   DI,BX
  TEST  byte [EDI+CSTAT_T12],$80       { NOT PLAYED CARD ? }
  JZ    @CNT9
  MOV   DL, byte [EDI+CSTAT_T12]
  AND   DL,3                        { DL: PLAYED SIDE. }
  CMP   DL,[CNTSIGW_T12]
  JNE   @CNT9
  CMP   BL,[CNTCARDW_T12]
  JGE   @CNT8_2
  CMP   BL,4                        { A, K, Q, J, 10 ? }
  JLE   @CNT8
  ADD   [SCN_T12],$100
  CMP   BL,5                        { 9 ? }
  JLE   @CNT9
  INC   [SCN2_T12]
  CMP   BL,6                        { 8 ? }
  JLE   @CNT9
  INC   [SCN3_T12]
  JMP   @CNT9

@CNT8:
  INC   CH
  JMP   @CNT9

@CNT8_2:
  INC   [SCN_T12]

@CNT9:
  DEC   BX
  JNS   @CNT7

  MOV   AX,[SCN_T12]
  ADD   AH,AL
  ADD   AH,CH                       { AH: SUIT LENGTH }
  CMP   AL,1                        { LOWEST CARD ? }
  JE    @CNT9_3
 {                                   / NOT LOWEST / }
  MOV   AL,[PLSIDE_T12]
  CMP   [DUMMY_],AL                 { DECLARER SIDE ? }
  JE    @CNT9_1
  CMP   [DECLS_],AL
  JE    @CNT9_1
  CMP   [SCN3_T12],0                   { NO HIGHER SPOT CARD(2-7)? }
  JG    @CNTA                       { --> NG }

@CNT9_1:
  CMP   [UPDWNC_],0
  JE    @CNT9_2
  TEST  AH,1                        { ODD LENGTH }
  JZ    @CNTA
  JMP   @CN_NEXT

@CNT9_2:
  TEST  AH,1                        { EVEN LENGTH? }
  JNZ   @CNTA
  JMP   @CN_NEXT

 {                                   / LOWEST / }
@CNT9_3:
  CMP   [UPDWNC_],0
  JE    @CNT9_4
  TEST  AH,1                        { EVEN LENGTH }
  JNZ   @CNT9_5
  JMP   @CN_NEXT

@CNT9_4:
  TEST  AH,1                        { ODD LENGTH }
  JZ    @CNT9_5
  JMP   @CN_NEXT

@CNT9_5:
  MOV   DX,[SCN_T12]
  CMP   DH,0                        { NO HIGHER SPOT CARD(2-9)? }
  JZ    @CN_NEXT
  CMP   [SCN2_T12],0                   { NO HIGHER SPOT CARD(2-8)? }
  JNZ   @CNT9_6
                                    { ..9x }
  MOV   AL,[PLSIDE_T12]
  CMP   [DUMMY_],AL                 { 9x IS OK IF DECLARER SIDE }
  JE    @CN_NEXT
  CMP   [DECLS_],AL
  JE    @CN_NEXT
  CMP   AH,4                        { 4+CARD ? }
  JL    @CNTA
  JMP   @CN_NEXT

@CNT9_6:
  CMP   [SCN3_T12],0                   { NO HIGHER SPOT CARD(2-7)? }
  JNZ   @CNTA
                                    { ..8x OR ..98x }
  CMP   AH,4                        { 4+CARD ? }
  JL    @CNTA
  JMP   @CN_NEXT

@CNTA:
  ADD   [DFACT_T12],3                  { DFACT: DFACT+3 }

@CN_NEXT:
  INC   [CNTLOOP_T12]
  CMP   [CNTLOOP_T12],1
  JLE   @CDF2_B

@C_NEXT:
  DEC   SI
  JS    @DCL1
  JMP   @CDF2

 { ****** (5) CHECK DECLARER'S FIRST PLAY  ************ }

@DCL1:
  MOV   AL,[PLSIDE_T12]
  CMP   [DUMMY_],AL                 { DECLARER SIDE? }
  JE    @DCL1_1
  CMP   [DECLS_],AL
  JNE   @DCL1_2

@DCL1_1:
  JMP   @SNGL1
 {                                 DEFENDER ONLY }
@DCL1_2:
  CMP   [TSUIT_],4                  { NOTRUMP ? }
  JNE   @DCL1_1
  MOV   AL,[DCLSUIT1_]
  MOV   [DCLSUITW_T12],AL

 {      ** CHECK DCLSUIT1 AND DCLSUIT2 **   JUMP HERE TWO TIMES }

@DCL1_4:
  CMP   [DCLSUITW_T12],4               { DECLARER HAS NOT PLAYED FROM HIS SIDE ? }
  JE    @DCL1_1

  MOV   [SCN_T12],0                    { SCN: SMALL CARD COUNT.(10 OR LOWER) }
  XOR   CH,CH                       { CH: COUNT OF ACE, KING, QUEEN AND JACK }
  XOR   CL,CL                       { CL: COUNT OF ACE, KING, QUEEN, JACK, 10 }
  MOV   [AKCOUNT_T12],0                { AKCOUNT: COUNT OF ACE AND KING }

 {                                  / COUNT DECLARER SIDE / }
  MOV   DL,[DCLSUITW_T12]
  SHL   DL,6                        { DL: SUIT NO. }
  XOR   AX,AX
  MOV   AL,[DECLS_]
  MOV   BL,13
  MUL   BL                          { AX: SIDE NO * 13 }
  XOR   BX,BX
  MOV   BL,[NSCARD_T12]
  DEC   BX

@DCL2:
  MOV   DI,AX
  ADD   DI,BX
  MOV   DH, byte [EDI+RHND_T12]
  AND   DH,$C0
  CMP   DL,DH
  JNE   @DCL4
  MOV   DH, byte [EDI+RHND_T12]
  AND   DH,$F
  CMP   DH,1                       { ACE OR KING ? }
  JG    @DCL2_2
  INC   [AKCOUNT_T12]

@DCL2_2:
  CMP   DH,4                       { HONOUR ? }
  JG    @DCL2_4
  INC   CL

@DCL2_4:
  CMP   DH,3                        { ACE, KING, QUEEN, JACK ? }
  JLE   @DCL3
  INC   [SCN_T12]
  JMP   @DCL4

@DCL3:
  INC   CH

@DCL4:
  DEC   BX
  JNS   @DCL2

  MOV   AX,[SCN_T12]
  ADD   AL,CH
  MOV   [DECLLEN_T12],AL

 {                                  / COUNT DUMMY SIDE / }
  MOV   DL,[DCLSUITW_T12]
  SHL   DL,6                        { DL: SUIT NO. }
  XOR   AX,AX
  MOV   AL,[DUMMY_]
  MOV   BL,13
  MUL   BL                          { AX: SIDE NO * 13 }
  XOR   BX,BX
  MOV   BL,[NSCARD_T12]
  DEC   BX

@DCL5:
  MOV   DI,AX
  ADD   DI,BX
  MOV   DH, byte [EDI+RHND_T12]
  AND   DH,$C0
  CMP   DL,DH
  JNE   @DCL7
  MOV   DH, byte [EDI+RHND_T12]
  AND   DH,$F
  CMP   DH,1                       { ACE OR KING ? }
  JG    @DCL5_2
  INC   [AKCOUNT_T12]

@DCL5_2:
  CMP   DH,4                       { HONOUR ? }
  JG    @DCL5_4
  INC   CL

@DCL5_4:
  CMP   DH,3                        { ACE, KING, QUEEN, JACK ? }
  JLE   @DCL6
  INC   [SCN_T12]
  JMP   @DCL7

@DCL6:
  INC   CH

@DCL7:
  DEC   BX
  JNS   @DCL5

 {                                  / COUNT DECLARER AND DUMMY (PLAYED CARD) / }
  XOR   AX,AX
  MOV   AL,[DCLSUITW_T12]
  MOV   BL,13
  MUL   BL                          { AX: SUIT NO * 13 }
  XOR   BX,BX
  MOV   BL,12

@DCL8:
  MOV   DI,AX
  ADD   DI,BX
  TEST  byte [EDI+CSTAT_T12],$80       { NOT PLAYED CARD ? }
  JZ    @DCL11
  MOV   DL, byte [EDI+CSTAT_T12]
  AND   DL,3                        { DL: PLAYED SIDE. }
  CMP   DL,[DECLS_]
  JE    @DCL8_2
  CMP   DL,[DUMMY_]
  JE    @DCL9
  JMP   @DCL11

@DCL8_2:
  INC   [DECLLEN_T12]

@DCL9:
  CMP   BL,1                       { ACE OR KING ? }
  JG    @DCL9_2
  INC   [AKCOUNT_T12]

@DCL9_2:
  CMP   BL,4                       { HONOUR ? }
  JG    @DCL9_4
  INC   CL

@DCL9_4:
  CMP   BL,3                        { ACE, KING QUEEN JACK? }
  JLE   @DCL10
  INC   [SCN_T12]
  JMP   @DCL11

@DCL10:
  INC   CH

@DCL11:
  DEC   BX
  JNS   @DCL8

  MOV   AX,[SCN_T12]
  ADD   AL,CH                       { AL: TOTAL LENGTH }
  MOV   AH,AL
  SUB   AH,[DECLLEN_T12]
  CMP   AH,[DECLLEN_T12]
  JGE   @DCL11_2
  MOV   AH,[DECLLEN_T12]               { AH: MAX LENGTH }

@DCL11_2:
  CMP   AL,8                        { TOTAL 8+ OR MAX 7+ ? }
  JGE   @DCL16
  CMP   AH,7
  JGE   @DCL16
  CMP   AL,7                        { TOTAL 7 OR MAX 6 ? }
  JE    @DCL15
  CMP   AH,6
  JE    @DCL15
  CMP   AL,6                        { TOTAL 6 OR MAX 5 ? }
  JE    @DCL13
  CMP   AH,5
  JE    @DCL13
  CMP   AL,5                        { TOTAL 5 OR MAX 4 ? }
  JGE   @DCL11_4
  CMP   AH,4
  JE    @DCL11_4
  JMP   @DCL12

@DCL11_4:
  CMP   [AKCOUNT_T12],2                { (TOTAL 5-6 OR MAX 4) AND 3 HONOUR CARDS OR AK ? }
  JE    @DCL16
  CMP   CL,3
  JGE   @DCL16
  XOR   AX,AX
  MOV   AL,3
  SUB   AL,CL
  ADD   [DFACT_T12],AX                 { DFACT: DFACT+(DIFF OF HONOUR CARD) }
  JMP   @DCL16

@DCL12:
  CMP   AL,3
  JE    @DCL12_4
  JL    @DCL12_6

  CMP   [AKCOUNT_T12],2                { 4-CARD (3-1 BREAK) AND 3 FACE CARDS OR AK ? }
  JE    @DCL16
  XOR   BX,BX
  MOV   BL,[DCLSUITW_T12]
  SHL   BX,2
  ADD   BL,[DECLS_]
  MOV   AL, byte [EBX+NSUITR_T12]
  XOR   BX,1
  MOV   AH, byte [EBX+NSUITR_T12]
  CMP   AX,0
  JE    @DCL16                      { ALL CARDS ARE PLAYED ? }
  CMP   AL,AH                       { 3-1 BREAK ? }
  JE    @DCL12_6

  CMP   CH,3
  JGE   @DCL16
  XOR   AX,AX
  MOV   AL,3
  SUB   AL,CH
  ADD   [DFACT_T12],AX                 { DFACT: DFACT+(DIFF OF FACE CARD) }
  JMP   @DCL16

@DCL12_4:
  CMP   [AKCOUNT_T12],2                { 3 CARD AND AK ? }
  JE    @DCL16

@DCL12_6:
  ADD   [DFACT_T12],2                  { DFACT: DFACT+2 }
  JMP   @DCL16

@DCL13:
  CMP   CL,2                        { (TOTAL 7 OR MAX 5) AND 2 HONOUR CARDS ? }
  JGE   @DCL16

@DCL14:
  XOR   AX,AX
  MOV   AL,2
  SUB   AL,CL
  ADD   [DFACT_T12],AX                 { DFACT: DFACT+(DIFF OF HONOUR CARD) }
  JMP   @DCL16

@DCL15:
  CMP   CL,1                        { 8-CARD AND 1 HONOUR CARDS ? }
  JGE   @DCL16
  ADD   [DFACT_T12],1                  { DFACT: DFACT+1 }

@DCL16:
  MOV   AL,[DCLSUIT2_]
  CMP   [DCLSUITW_T12],AL              { DCLSUIT2 HAS CHECKED? }
  JE    @SNGL1
  MOV   [DCLSUITW_T12],AL
  JMP   @DCL1_4

 { ****** (6) CHECK DEFENDER'S SINGLETON KING  ************ }

@SNGL1:
  MOV   AL,[PLSIDE_T12]
  MOV   AH,[DECLS_]
  SHR   AL,1
  SHR   AH,1
  CMP   AL,AH                       { PLSIDE IS DECLARER SIDE? }
  JNE   @CDM1

  XOR   BX,BX
  MOV   SI,12                        { SI: SUIT NO.*4 }

@SNGL2:
  MOV   BL,[DECLS_]
  AND   BL,2                         { BX: BASE POINTER TO DECLARER SIDE }
  ADD   BX,SI
  CMP   byte [EBX+NSUITR_T12],0
  JE    @SNGL5
  CMP   byte [EBX+NSUITR_T12+1],0
  JE    @SNGL5
  MOV   CL, byte [EBX+NSUITR_T12]
  ADD   CL, byte [EBX+NSUITR_T12+1]
  CMP   CL,3                        { 3+CARD IN DECLS AND DUMMY COMBINED HAND ? }
  JL    @SNGL5
  SHL   BX,1
  MOV   AX, word [EBX+RNKR_T12]
  OR    AX, word [EBX+RNKR_T12+2]
  AND   AX,7
  CMP   AX,5                        { AQ IN DECLS AND DUMMY COMBINED HAND ? }
  JNE   @SNGL5

  MOV   BL,[DECLS_]
  AND   BL,2
  XOR   BL,2                        { BX: BASE POINTER TO DEFENDER SIDE }
  ADD   BX,SI
  MOV   CL, byte [EBX+NSUITR_T12]
  ADD   CL, byte [EBX+NSUITR_T12+1]
  CMP   CL,4
  JG    @SNGL5
  CMP   CL,2
  JL    @SNGL5
                                    { / 2,3 0R 4-CARD IN DEFENDER COMBINED HAND / }
  SHL   BX,1
  CMP   word [EBX+RNKR_T12],2          { ** K SINGLETON (NORTH OR EAST) ? }
  JNE   @SNGL2_5
  SHR   BX,1
  CMP   [NTURN_T12],0
  JE    @SNGL2_1
  PUSH  BX
  MOV   BL,[LEADP_T12]
  MOV   CL, byte [EBX+PSUIT_T12]
  POP   BX
  SHL   CL,2
  XOR   CH,CH
  CMP   CX,SI                       { LEAD SUIT ? }
  JE    @SNGL2_2

@SNGL2_1:
  CMP   byte [EBX+LASTPLAY_],3      { LAST PLAY OF SNGLETON SIDE IS DISCARD ? }
  JE    @SNGL4
  JMP   @SNGL3

@SNGL2_2:
  CMP   [NTURN_T12],1
  JNE   @SNGL2_3
  CMP   [PLSIDE_T12],1                 { K IS ALREADY PLAYED ? }
  JE    @SNGL5
  CMP   [PLSIDE_T12],2
  JE    @SNGL5
  CMP   byte [EBX+LASTPLAY_],3      { LAST PLAY OF SNGLETON SIDE IS DISCARD ? }
  JE    @SNGL4
  JMP   @SNGL3

@SNGL2_3:
  CMP   [NTURN_T12],2
  JNE   @SNGL5
  CMP   [PLSIDE_T12],1                 { K IS ALREADY PLAYED ? }
  JE    @SNGL5
  CMP   [PLSIDE_T12],2
  JE    @SNGL5
                                    { 3RD HAND IS NORTH OR WEST }
  CMP   byte [EBX+LASTPLAY_],3      { LAST PLAY OF SNGLETON SIDE IS DISCARD ? }
  JE    @SNGL4
  JMP   @SNGL3

@SNGL2_5:
  CMP   word [EBX+RNKR_T12+2],2        { ** K SINGLETON (SOUTH OR WEST) ? }
  JNE   @SNGL5
  SHR   BX,1
  CMP   [NTURN_T12],0
  JE    @SNGL2_6
  PUSH  BX
  MOV   BL,[LEADP_T12]
  MOV   CL, byte [EBX+PSUIT_T12]
  POP   BX
  SHL   CL,2
  XOR   CH,CH
  CMP   CX,SI                       { LEAD SUIT ? }
  JE    @SNGL2_7

@SNGL2_6:
  CMP   byte [EBX+LASTPLAY_+1],3    { LAST PLAY OF SNGLETON SIDE IS DISCARD ? }
  JE    @SNGL4
  JMP   @SNGL3

@SNGL2_7:
  CMP   [NTURN_T12],1
  JNE   @SNGL2_8
  CMP   [PLSIDE_T12],0                 { K IS ALREADY PLAYED ? }
  JE    @SNGL5
  CMP   [PLSIDE_T12],3
  JE    @SNGL5
  CMP   byte [EBX+LASTPLAY_+1],3    { LAST PLAY OF SNGLETON SIDE IS DISCARD ? }
  JE    @SNGL4
  JMP   @SNGL3

@SNGL2_8:
  CMP   [NTURN_T12],2
  JNE   @SNGL5
  CMP   [PLSIDE_T12],0                 { K IS ALREADY PLAYED ? }
  JE    @SNGL5
  CMP   [PLSIDE_T12],3
  JE    @SNGL5
                                    { 3RD HAND IS SOUTH OR EAST }
  CMP   byte [EBX+LASTPLAY_+1],3    { LAST PLAY OF SNGLETON SIDE IS DISCARD ? }
  JE    @SNGL4
  JMP   @SNGL3

@SNGL3:                             { / LAST PLAY OF SNGLETON SIDE IS NOT DISCARD / }
  XOR   BX,BX
  MOV   BL,[DECLS_]
  AND   BL,2
  XOR   BL,2                        { BX: BASE POINTER TO DEFENDER SIDE }
  ADD   BX,SI
  MOV   CL, byte [EBX+NSUITR_T12]
  ADD   CL, byte [EBX+NSUITR_T12+1]
  CMP   CL,3                        { 3 OR 4-CARD IN DEFENDER COMBINED HAND ? }
  JL    @SNGL5
  JMP   @SNGL4_2
                                    { / 2,3 OR 4-CARD IN DEFENDER AND           }
@SNGL4:                             { / LAST PLAY OF SNGLETON SIDE IS DISCARD / }
  TEST  [R2SEED_T12],$1000             { DECREASE 50% OF FREQUENCY FOR K SINGLETON }
  JNZ   @SNGL5
  ADD   [DFACT_T12],4                  { DFACT: DFACT+4 }
  JMP   @SNGL5
                                    { / 3 OR 4-CARD IN DEFENDER AND               / }
@SNGL4_2:                           { / LAST PLAY OF SNGLETON SIDE IS NOT DISCARD / }
  TEST  [R2SEED_T12],$3000             { DECREASE 25% OF FREQUENCY FOR K SINGLETON }
  JNZ   @SNGL5
  ADD   [DFACT_T12],4                  { DFACT: DFACT+4 }

@SNGL5:
  SUB   SI,4
  JNS   @SNGL2

 { ****** (7) CHECK DUMMY PLAY  ************ }

 {         SMALL FROM KQx(DUMMY)   ---  DECLARER MUST HAVE A, J, (10) OR VOID }
 {         SMALL FROM QJx(DUMMY)   ---  DECLARER MUST HAVE A, K, 10, (9) OR VOID }
 {         SMALL FROM AQx(DUMMY)   ---  DECLARER MUST HAVE K, J, (10) OR VOID }
 {         SMALL FROM KJx(DUMMY)   ---  DECLARER MUST HAVE A, Q, 10, (9) OR VOID }

@CDM1:
  MOV   AL,[PLSIDE_T12]
  CMP   [DUMMY_],AL                 { DEFENDER ? }
  JE    @CMH1
  CMP   [DECLS_],AL
  JE    @CMH1
  XOR   BX,BX
  MOV   BL,[DECLS_]
  CMP   byte [EBX+PSUIT_T12],$F        { DECLS IS NOT PLAYED ? }
  JNE   @CMH1
  MOV   BL,[DUMMY_]
  CMP   byte [EBX+PSUIT_T12],$F        { DUMMY WAS PLAYED ? }
  JE    @CMH1
  MOV   BL,[LEADP_T12]
  CMP   byte [EBX+PRNK_T12],1          { 1ST HAND PLAY A OR K ? }
  JLE   @CMH1
  MOV   BL,[DUMMY_]
  MOV   SI,BX                       { SI: DUMMY SIDE NO. }
  MOV   BL, byte [ESI+PSUIT_T12]
  SHL   BX,2
  ADD   BX,SI
  SHL   BX,1
  MOV   AX, word [EBX+RNKO_]        { AX= RNKO(I,J) }
  AND   AX,7                        { RANK 1&2 ? }
  CMP   AX,6
  JNE   @CDM5_2
  MOV   CL,3
  JMP   @CDM6

@CDM5_2:
  MOV   AX, word [EBX+RNKO_]        { AX= RNKO(I,J) }
  AND   AX,$F                       { RANK 2&3 ? }
  CMP   AX,$C
  JNE   @CDM5_3
  MOV   CL,4
  JMP   @CDM6

@CDM5_3:
  MOV   AX, word [EBX+RNKO_]        { AX= RNKO(I,J) }
  AND   AX,7                        { RANK 0&2 ? }
  CMP   AX,5
  JNE   @CDM5_4
  MOV   CL,3
  JMP   @CDM6

@CDM5_4:
  MOV   AX, word [EBX+RNKO_]        { AX= RNKO(I,J) }
  AND   AX,$F                       { RANK 1&3 ? }
  CMP   AX,$A
  JNE   @CMH1
  MOV   CL,4

@CDM6:
  MOV   AL,[LEADP_T12]
  CMP   AL,[DUMMY_]                 { LEAD FROM DUMMY ? }
  JE    @CDM6_2
  INC   CL                          { ONE RANK LOWER IS POSSIBLE }

@CDM6_2:
  MOV   AX, word [EBX+RNKO_]        { CL: LOWEST EQUIVALENT RANK COUNTER }
  SHR   AX,CL

@CDM7:
  SHR   AX,1
  JNC   @CDM8
  INC   CL
  JMP   @CDM7

@CDM8:
  MOV   BL, byte [ESI+PRNK_T12]
  CMP   CL,BL                       { DUMMY PLAY SMALL CARD ? }
  JGE   @CMH1
  XOR   BX,BX
  MOV   BL,CL
  INC   BX
  SHL   BX,1
  MOV   AX, word [EBX+MASK2_]       { AX: MASK BIT }
  MOV   BL, byte [ESI+PSUIT_T12]
  SHL   BX,2
  ADD   BL,[DECLS_]
  SHL   BX,1
  MOV   DX, word [EBX+RNKR_T12]        { DX= RNKR(I,J) }
  CMP   DX,0                        { VOID ? }
  JE    @CMH1
  AND   DX,AX
  JNZ   @CMH1
  ADD   [DFACT_T12],1                  { DFACT: DFACT+1 }

 { ****** (8) CHECK 3RD HAND DEFENDER'S PLAY (MAX HIGH CARD) ************ }

@CMH1:
  MOV   AL,[PLSIDE_T12]
  CMP   [DUMMY_],AL                 { DECLARER SIDE? }
  JE    @CDR1
  CMP   [DECLS_],AL
  JE    @CDR1
  MOV   [MHSUIT_T12],3                 { MHSUIT: SUIT NO. }

@CMH2:
  MOV   BL,[MHSUIT_T12]
  XOR   BH,BH
  MOV   AL, byte [EBX+MHCARD_]
  MOV   [MHCARDW_T12],AL
  MOV   AL, byte [EBX+MHSIDE_]
  MOV   [MHSIDEW_T12],AL
  CMP   AL,4
  JE    @CMH9
  CMP   AL,[PLSIDE_T12]
  JE    @CMH9

  XOR   AX,AX
  MOV   AL,[MHSIDEW_T12]
  MOV   BL,13
  MUL   BL                          { AX: SIDE NO * 13 }
  XOR   BX,BX
  MOV   BL,[NSCARD_T12]
  DEC   BX

 {         CHECK DEALED CARD }

@CMH3:
  MOV   DI,AX
  ADD   DI,BX
  MOV   DL, byte [EDI+RHND_T12]
  MOV   DH,DL
  SHR   DL,6
  CMP   DL,[MHSUIT_T12]                { SAME SUIT ? }
  JNE   @CMH4
  AND   DH,$F
  CMP   DH,[MHCARDW_T12]               { HIGHER THAN MHCARD ? }
  JGE   @CMH4
  INC   [DFACT_T12]                    { DFACT=DFACT+2 }
  INC   [DFACT_T12]

@CMH4:
  DEC   BX
  JNS   @CMH3

@CMH9:
  DEC   [MHSUIT_T12]
  JNS   @CMH2

 { ****** (9) CHECK DROPPING 2ND RANK CARD ************ }

@CDR1:
  MOV   [DRPSUIT_T12],3                { DRPSUIT: SUIT NO. }

@CDR2:
  MOV   BL,[DRPSUIT_T12]
  XOR   BH,BH
  CMP   [USEINFO_T12],1                { USEINFO: 1=Use bid info. and signal info.}
  JE    @CDR2_6
  MOV   AL, byte [EBX+DRPSIDE_]
  XOR   AL,1
  CMP   AL,[PLSIDE_T12]                { NOT USE OPP'S DROP INFO }
  JNE   @CDR9

@CDR2_6:
  MOV   AL, byte [EBX+DRPCARD1_]
  MOV   [DRPCARD1W_T12],AL
  MOV   AL, byte [EBX+DRPCARD2_]
  MOV   [DRPCARD2W_T12],AL
  MOV   AL, byte [EBX+DRPSIDE_]
  MOV   [DRPSIDEW_T12],AL
  CMP   AL,4
  JE    @CDR9
  CMP   AL,[PLSIDE_T12]
  JE    @CDR9
  CMP   AL,[DUMMY_]
  JE    @CDR9

  XOR   AX,AX
  MOV   AL,[DRPSIDEW_T12]
  MOV   BL,13
  MUL   BL                          { AX: SIDE NO * 13 }
  XOR   BX,BX
  MOV   BL,[NSCARD_T12]
  DEC   BX
  XOR   CL,CL                       { NUMBER OF CARDS LOWER THAN DRPCARD1 }
  XOR   CH,CH                       { BIT 1: DRPCARD1 EXISTS }
                                    { BIT 2: DRPCARD2 EXISTS }

 {         CHECK DEALED CARD }

@CDR3:
  MOV   DI,AX
  ADD   DI,BX
  MOV   DL, byte [EDI+RHND_T12]
  MOV   DH,DL
  SHR   DL,6
  CMP   DL,[DRPSUIT_T12]               { SAME SUIT ? }
  JNE   @CDR4
  AND   DH,$F
  CMP   DH,[DRPCARD1W_T12]             { HAVE A DRPCARD1 ? }
  JE    @CDR3_2
  JL    @CDR4                       { HIGHER RANK THAN DRPCARD1 ? }
  INC   CL
  CMP   DH,[DRPCARD2W_T12]             { HAVE A DRPCARD2 ? }
  JNE   @CDR4
  ADD   CH,2
  JMP   @CDR4

@CDR3_2:
  ADD   CH,1

@CDR4:
  DEC   BX
  JNS   @CDR3

  CMP   CL,0                        { NO LOWER CARD THAN DRPCARD1 ? ==> OK }
  JE    @CDR9
  CMP   [WBRIDGE5_],1               { WBRIDGE5 IS DEFENDER ? }
  JNE   @CDR4_4
  CMP   CL,1
  JNE   @CDR4_4
  CMP   [DRPCARD1W_T12],4              { WBRIDGE5 FREQUENTRY DROPS J FROM Jx }
  JGE   @CDR9
  CMP   [NAMODE_],0                 { FIRST 0.25*NSAMPLE TRIALS COMPLETED ? }
  JGE   @CDR4_4
  CMP   [DRPCARD1W_T12],3              { WBRIDGE5 SOMETIMES DROPS Q FROM Qx }
  JGE   @CDR9

@CDR4_4:
  TEST  CH,1                        { NO DPRCARD1 ? ==> NG }
  JZ    @CDR8
  CMP   CH,3                        { BOTH DPRCARD AND DPRCARD+1 EXIST ? ==>OK }
  JE    @CDR9
                                    { / DRPCARD1 AND SMALL CARDS EXIST / }
  MOV   AL,[DRPSIDEW_T12]
  CMP   AL,[DECLS_]
  JNE   @CDR8                       { DEFENDER ? ==> NG }

 {         CHECK IF DUMMY HAS DPRCARD+1 CARD }

  XOR   AX,AX
  MOV   AL,[DUMMY_]
  MOV   BL,13
  MUL   BL                          { AX: DUMMY SIDE NO * 13 }
  XOR   BX,BX
  MOV   BL,[NSCARD_T12]
  DEC   BX

@CDR5:
  MOV   DI,AX
  ADD   DI,BX
  MOV   DL, byte [EDI+RHND_T12]
  MOV   DH,DL
  SHR   DL,6
  CMP   DL,[DRPSUIT_T12]               { SAME SUIT ? }
  JNE   @CDR6
  AND   DH,$F
  CMP   DH,[DRPCARD2W_T12]             { HAVE A DRPCARD2 CARD ? ==> OK }
  JE    @CDR9

@CDR6:
  DEC   BX
  JNS   @CDR5                       { NO DRPCARD2 CARD ==> NG }

@CDR8:
  INC   [DFACT_T12]                    { DFACT=DFACT+1 }
  CMP   CL,1                        { DROP KING FROM Kx OR KQx ? }
  JE    @CDR9
  INC   [DFACT_T12]                    { DFACT=DFACT+2 }
  INC   [DFACT_T12]


@CDR9:
  DEC   [DRPSUIT_T12]
  JNS   @CDR2

 { ****** (10) CHECK K2LEAD LOOP (2ND ROUND 2ND RANK LEAD)  ****** }

  CMP   [TRSTSIGN_],0               { IGNORE ALL SIGNALS (MiniBRIDGE) ? }
  JE    @CKX1
  MOV   [HSUIT_T12],3                  { HSUIT: SUIT NO. }
  MOV   AL,[PLSIDE_T12]
  CMP   [DUMMY_],AL                 { DEFENDER ONLY }
  JE    @CRT1
  CMP   [DECLS_],AL
  JE    @CRT1

@K2L1:
  MOV   BL,[HSUIT_T12]
  XOR   BH,BH
  MOV   AL, byte [EBX+K2LEAD_]
  MOV   [K2LEADW_T12],AL
  MOV   AL, byte [EBX+K2CARD_]
  MOV   [K2CARDW_T12],AL
  CMP   [K2LEADW_T12],4
  JE    @K2L9

  MOV   DL,[HSUIT_T12]
  MOV   CL,6
  SHL   DL,CL                       { DL: SUIT NO. }
  MOV   DH,DL
  ADD   DH,[K2CARDW_T12]               { DH: 3RD RANK CARD }
  XOR   AX,AX
  MOV   AL,[K2LEADW_T12]
  MOV   BL,13
  MUL   BL                          { AX: SIDE NO * 13 }

{ *** CHECK DEALED CARD *** }

  XOR   BX,BX
  MOV   BL,[NSCARD_T12]
  DEC   BX

@K2L3:
  MOV   DI,AX
  ADD   DI,BX
  CMP   byte [EDI+RHND_T12],DH         { 3RD RANK CARD? }
  JE    @K2L9                       { 3RD RANK CARD EXISTS ==> OK }
  DEC   BX
  JNS   @K2L3

{ *** CHECK PLAYED CARD *** }

  XOR   AX,AX
  MOV   AL,[HSUIT_T12]
  MOV   BL,13
  MUL   BL                          { AX: SUIT NO * 13 }
  MOV   BX,AX
  ADD   BL,[K2CARDW_T12]
  TEST  byte [EBX+CSTAT_T12],$80       { 3RD RANK CARD IS NOT PLAYED CARD ? }
  JZ    @K2L4
  MOV   AL, byte [EBX+CSTAT_T12]
  AND   AL,3                        { AL: PLAYED SIDE. }
  CMP   AL,[K2LEADW_T12]
  JE    @K2L9

@K2L4:                              { / NO NEXT 3RD RANK CARDS / }
                                    { / DOUBLETONE OR SINGLETONE CHECK / }

  XOR   CH,CH                       { CH: CARD COUNT }
  MOV   DL,[HSUIT_T12]
  MOV   CL,6
  SHL   DL,CL                       { DL: SUIT NO. }
  XOR   AX,AX
  MOV   AL,[K2LEADW_T12]
  MOV   BL,13
  MUL   BL                          { AX: SIDE NO * 13 }
  XOR   BX,BX
  MOV   BL,[NSCARD_T12]
  DEC   BX

@K2L6_3:
  MOV   DI,AX
  ADD   DI,BX
  MOV   DH, byte [EDI+RHND_T12]
  AND   DH,$C0
  CMP   DL,DH
  JNE   @K2L6_4
  MOV   DH, byte [EDI+RHND_T12]
  AND   DH,$F

  INC   DH
  CMP   DH,[K2CARDW_T12]               { HIGHER RANK CARD THAN 2ND RANK ? }
  JL    @K2L8                       { HIGHER CARD (1ST RANK) EXIST ==> NG }
  INC   CH

@K2L6_4:
  DEC   BX
  JNS   @K2L6_3

  XOR   AX,AX
  MOV   AL,[HSUIT_T12]
  MOV   BL,13
  MUL   BL                          { AX: SUIT NO * 13 }
  XOR   BX,BX
  MOV   BL,12

@K2L6_6:
  MOV   DI,AX
  ADD   DI,BX
  TEST  byte [EDI+CSTAT_T12],$80       { NOT PLAYED CARD ? }
  JZ    @K2L6_8
  MOV   DL, byte [EDI+CSTAT_T12]
  AND   DL,3                        { DL: PLAYED SIDE. }
  CMP   DL,[K2LEADW_T12]
  JNE   @K2L6_8
  INC   CH

@K2L6_8:
  DEC   BX
  JNS   @K2L6_6
  CMP   CH,3                        { SINGLETON OR DOUBLETON AT 2ND ROUND PLAY ? }
  JLE   @K2L9                       { TOTAL 3-CARD MEANS DOUBLETON AT 2ND ROUND PLAY! }
  CMP   CH,5                        { 4+CARD AT 2ND ROUND PLAY ?                 }
  JGE   @K2L9                       { TOTAL 5+CARD MEANS 4+ AT 2ND ROUND PLAY! }

@K2L8:
  INC   [DFACT_T12]                    { DFACT=DFACT+2 IF 3 OR MORE CARD }
  INC   [DFACT_T12]

@K2L9:
  DEC   [HSUIT_T12]
  JS    @CRT1
  JMP   @K2L1

 { ****** (11) CHECK DEFENDER'S ORIGINAL 4TH BEST RETURN ********************* }

@CRT1:
  MOV   SI,3                        { SI: SUIT NO. }

@CRT2:                              { <=== SUIT LOOP TOP === }
  CMP   byte [ESI+RTRNLEAD_],4
  JE    @CRT_NEXT
  MOV   AL,[PLSIDE_T12]
  CMP   byte [ESI+RTRNLEAD_],AL     { RETURN SIGNAL OF PLSIDE? }
  JE    @CRT_NEXT

  MOV   AL,[PLSIDE_T12]
  CMP   [DUMMY_],AL                 { DECLARER SIDE? }
  JE    @CRT_NEXT
  CMP   [DECLS_],AL
  JE    @CRT_NEXT

  MOV   [SCN_T12],0                    { SCN: CARD COUNT.(INCLUDING HONOUR)      }
                                    { BIT 15-8  HIGHER CARD THAN RTRNCARD. }
                                    { BIT  7-0  EQUAL OR LOWER CARD THAN RTRNCARD. }
  MOV   [SCN2_T12],0                   { SCN2: NON-PLAYED HIGHER CARD THAN RTRNCARD. }

  MOV   DX,SI                       { / SEARCH DEALED CARD / }
  SHL   DL,6                        { DL: SUIT NO. }
  XOR   AX,AX
  MOV   AL,byte [ESI+RTRNLEAD_]
  MOV   BL,13
  MUL   BL                          { AX: SIDE NO * 13 }
  XOR   BX,BX
  MOV   BL,[NSCARD_T12]
  DEC   BX

@CRT3:
  MOV   DI,AX
  ADD   DI,BX
  MOV   DH, byte [EDI+RHND_T12]
  AND   DH,$C0
  CMP   DL,DH
  JNE   @CRT5
  MOV   DH, byte [EDI+RHND_T12]
  AND   DH,$F
  CMP   DH,[RTRNCARD_]
  JGE   @CRT4
  ADD   [SCN_T12],$100
  INC   [SCN2_T12]
  JMP   @CRT5

@CRT4:
  INC   [SCN_T12]

@CRT5:
  DEC   BX
  JNS   @CRT3
                                    { / SEARCH PLAYED CARD / }
  MOV   AX,SI
  MOV   BL,13
  MUL   BL                          { AX: SUIT NO * 13 }
  XOR   BX,BX
  MOV   BL,12

@CRT7:
  MOV   DI,AX
  ADD   DI,BX
  TEST  byte [EDI+CSTAT_T12],$80       { NOT PLAYED CARD ? }
  JZ    @CRT9
  MOV   DL, byte [EDI+CSTAT_T12]
  AND   DL,3                        { DL: PLAYED SIDE. }
  CMP   DL,byte [ESI+RTRNLEAD_]
  JNE   @CRT9
  CMP   BL,[RTRNCARD_]
  JGE   @CRT8
  ADD   [SCN_T12],$100
  JMP   @CRT9

@CRT8:
  INC   [SCN_T12]

@CRT9:
  DEC   BX
  JNS   @CRT7

  MOV   AX,[SCN_T12]
  MOV   CH,AL
  ADD   CH,AH                       { CH: SUIT LENGTH }
  CMP   CH,3
  JL    @CRT_NEXT                   { DOUBLETONE ==> OK }
  JG    @CRT12
                                    { / TRIPLETONE / }
  CMP   AH,0                        { TOP CARD RETRUN ==> OK }
  JE    @CRT_NEXT
  CMP   AH,1                        { LOWEST RETURN ==> NG }
  JG    @CRT10

  MOV   DL, byte [ESI+RTRNLEAD_]
  CMP   DL, byte [ESI+DFSIGN_]
  JNE   @CRT9_2
  MOV   DL, byte [ESI+DFCARD_]
  AND   DL,$F
  CMP   DL,[RTRNCARD_]              { PLAY CARD AGAINST O.L IS LOWER THAN RETURN CARD? }
  JG    @CRT10                      { LOWEST->2ND LOW ==> NG }
  JMP   @CRT_NEXT                   { TOP->2ND LOW ==> OK (IMPOSSIBLE COME-ON SIGNAL) }

@CRT9_2:
  CMP   [SCN2_T12],0
  JE    @CRT_NEXT                   { NO NON-PLAYED HIGHER CARD ==> OK }

@CRT10:
  ADD   [DFACT_T12],2                  { DFACT: DFACT+2 }
  JMP   @CRT_NEXT
                                    { / 4+ CARD / }
@CRT12:
  CMP   [RTRNLOW_],0
  JE    @CRT_NEXT                   { HIGH RETURN ==> OK }
  MOV   DL, byte [ESI+RTRNLEAD_]
  CMP   DL, byte [ESI+DFSIGN_]
  JNE   @CRT14
  MOV   DL, byte [ESI+DFCARD_]
  AND   DL,$F
  CMP   DL,[RTRNCARD_]              { PLAY CARD AGAINST O.L IS HIGHER THAN RETURN CARD? }
  JL    @CRT14
  CMP   AH,2
  JE    @CRT_NEXT                   { 3RD BEST RETURN ==> OK }
  ADD   [DFACT_T12],2                  { DFACT: DFACT+2 }
  JMP   @CRT_NEXT

@CRT14:
  CMP   AH,3
  JE    @CRT_NEXT                   { ORIGINAL 4TH BEST RETURN ==> OK }
  ADD   [DFACT_T12],2                  { DFACT: DFACT+2 }

@CRT_NEXT:
  DEC   SI
  JS    @CAQ1
  JMP   @CRT2

 { ****** (12) CHECK DECLARER HAS BOTH RANK 0 AND 2 ********************* }

@CAQ1:
  MOV   SI,3                        { SI: SUIT NO. }

@CAQ2:                              { <=== SUIT LOOP TOP === }
  CMP   byte [ESI+DECLNOAQ_],$D
  JE    @CAQ_NEXT

  MOV   AL,[PLSIDE_T12]
  CMP   [DUMMY_],AL                 { DECLARER SIDE? }
  JE    @CAQ_NEXT
  CMP   [DECLS_],AL
  JE    @CAQ_NEXT

  MOV   [SCN_T12],0                    { SCN:  NUMBER OF CARD DECLNOAQ AND 2 RANK LOWER }

  MOV   DX,SI                       { / SEARCH DEALED CARD / }
  SHL   DL,6                        { DL: SUIT NO. }
  XOR   AX,AX
  MOV   AL,[DECLS_]
  MOV   BL,13
  MUL   BL                          { AX: SIDE NO * 13 }
  XOR   BX,BX
  MOV   BL,[NSCARD_T12]
  DEC   BX

@CAQ3:
  MOV   DI,AX
  ADD   DI,BX
  MOV   DH, byte [EDI+RHND_T12]
  AND   DH,$C0
  CMP   DL,DH
  JNE   @CAQ5
  MOV   DH, byte [EDI+RHND_T12]
  AND   DH,$F
  CMP   DH, byte [ESI+DECLNOAQ_]
  JE    @CAQ4
  SUB   DH,2
  CMP   DH, byte [ESI+DECLNOAQ_]
  JE    @CAQ4
  JMP   @CAQ5

@CAQ4:
  INC   [SCN_T12]

@CAQ5:
  DEC   BX
  JNS   @CAQ3
                                    { / SEARCH PLAYED CARD / }
  MOV   AX,SI
  MOV   BL,13
  MUL   BL                          { AX: SUIT NO * 13 }
  XOR   BX,BX
  MOV   BL,12

@CAQ7:
  MOV   DI,AX
  ADD   DI,BX
  TEST  byte [EDI+CSTAT_T12],$80       { NOT PLAYED CARD ? }
  JZ    @CAQ9
  MOV   DL, byte [EDI+CSTAT_T12]
  AND   DL,3                        { DL: PLAYED SIDE. }
  CMP   DL,[DECLS_]
  JNE   @CAQ9
  CMP   BL, byte [ESI+DECLNOAQ_]
  JE    @CAQ8
  MOV   DH,BL
  SUB   DH,2
  CMP   DH, byte [ESI+DECLNOAQ_]
  JE    @CAQ8
  JMP   @CAQ9

@CAQ8:
  INC   [SCN_T12]

@CAQ9:
  DEC   BX
  JNS   @CAQ7

  CMP   [SCN_T12],2                    { DECLARER HAS BOTH RANK 0 AND 2 ? }
  JNE   @CAQ_NEXT
  ADD   [DFACT_T12],2                  { DFACT: DFACT+2 }

@CAQ_NEXT:
  DEC   SI
  JS    @CKX1
  JMP   @CAQ2

 { ****** (13) CHECK DEFENDER'S Kx IS FINESS ONSIDE ? ********************* }

@CKX1:
  MOV   AL,[PLSIDE_T12]                { DECLARER ? }
  CMP   AL,[DECLS_]
  JE    @CKX2
  CMP   AL,[DUMMY_]
  JE    @CKX2
  JMP   @CKS1

@CKX2:
  MOV   CL,3                        { CL: SUIT NO. }

@CKX3:
  CMP   [NTURN_T12],0                  { NTURN=0 ? }
  JE    @CKX4
  XOR   BX,BX
  MOV   BL,[LEADP_T12]
  CMP   CL, byte [EBX+PSUIT_T12]       { LEADED SUIT ? }
  JE    @CKX_NEXT

@CKX4:
  MOV   BL,CL
  SHL   BX,2
  ADD   BL,[DECLS_]
  XOR   BX,2
  CMP   byte [EBX+VOIDMK_],1        { KNOWN VOID ? }
  JE    @CKX_NEXT
  XOR   BX,1
  CMP   byte [EBX+VOIDMK_],1
  JE    @CKX_NEXT
  CMP   byte [EBX+NSUITR_T12],2         { / 2-0 BREAK ? / }
  JE    @CKX4_2
  CMP   byte [EBX+NSUITR_T12],0
  JNE   @CKX6
  XOR   BX,1
  CMP   byte [EBX+NSUITR_T12],2
  JNE   @CKX_NEXT
  JMP   @CKX5

@CKX4_2:
  XOR   BX,1
  CMP   byte [EBX+NSUITR_T12],0
  JNE   @CKX_NEXT
  XOR   BX,1

@CKX5:
  SHL   BX,1
  MOV   AX, word [EBX+RNKR_T12]
  AND   AX,7
  CMP   AX,2                        { Kx ? }
  JNE   @CKX_NEXT
  AND   BX,7
  SHL   BX,1
  MOV   CH, byte [EBX+SIDE_+1]      { CH: NEXT SIDE OF DEFENDER WHO HAS Kx }

  MOV   BL,CL
  SHL   BX,2
  ADD   BL,CH
  CMP   byte [EBX+NSUITR_T12],2        { FINESS IS SUCCESSFUL ? }
  JL    @CKX_NEXT
  XOR   BX,1
  CMP   byte [EBX+NSUITR_T12],1
  JL    @CKX_NEXT
  XOR   BX,1
  SHL   BX,1
  MOV   AX, word [EBX+RNKR_T12]
  TEST  AX,1
  JZ    @CKX_NEXT
  TEST  [R2SEED_T12],$400              { NG IN 50% PROBABILITY }
  JZ    @CKX_NEXT
  ADD   [DFACT_T12],1                  { DFACT: DFACT+1 }
  JMP   @CKX_NEXT

@CKX6:
  CMP   byte [EBX+NSUITR_T12],1        { / 1-1 BREAK ? / }
  JNE   @CKX_NEXT
  XOR   BX,1
  CMP   byte [EBX+NSUITR_T12],1
  JNE   @CKX_NEXT
  SHL   BX,1
  MOV   AX, word [EBX+RNKR_T12]
  XOR   BX,2
  OR    AX, word [EBX+RNKR_T12]
  AND   AX,7
  CMP   AX,2                        { K-x ? }
  JNE   @CKX_NEXT
  SHR   BX,1
  XOR   BX,2
  CMP   byte [EBX+NSUITR_T12],1        { DECLARER SIDE HAS 2-1 OR MORE ? }
  JL    @CKX_NEXT
  JE    @CKX7
  XOR   BX,1
  CMP   byte [EBX+NSUITR_T12],1
  JL    @CKX_NEXT
  JG    @CKX8
  SHL   BX,1
  CMP   word [EBX+RNKP_T12],1          { ACE SINGLETON ? }
  JE    @CKX_NEXT
  JMP   @CKX8

@CKX7:
  SHL   BX,1
  CMP   word [EBX+RNKP_T12],1          { ACE SINGLETON ? }
  JE    @CKX_NEXT
  SHR   BX,1
  XOR   BX,1
  CMP   byte [EBX+NSUITR_T12],1
  JLE   @CKX_NEXT

@CKX8:
  TEST  [R2SEED_T12],$A00              { NG IN 25% PROBABILITY }
  JNZ   @CKX_NEXT
  ADD   [DFACT_T12],1                  { DFACT: DFACT+1 }
  JMP   @CKX_NEXT

@CKX_NEXT:
  DEC   CL
  JS    @CKS1
  JMP   @CKX3

 { ****** (14) REJECT K SINGLETON WHEN SIDE=AKQASUM(SUIT) AND AKQCARD(SUIT)=1 ********** }

@CKS1:
  CMP   [USEINFO_T12],0
  JE    @L2L1
  MOV   AL,[PLSIDE_T12]
  MOV   AH,[DECLS_]
  SHR   AL,1
  SHR   AH,1
  CMP   AL,AH                       { PLSIDE IS DECLARER SIDE? }
  JNE   @L2L1
  MOV   SI,3                        { SI: SUIT NO. }

@CKS3:
  CMP   byte [ESI+AKQASUM_],4
  JE    @CKS6
  CMP   byte [ESI+AKQCARD_],1       { KING ? }
  JNE   @CKS6
  MOV   BX,SI
  SHL   BX,2
  ADD   BL, byte [ESI+AKQASUM_]     { SIDE NO. THAT IS ASSUMED NOT TO HAVE KING }
  SHL   BX,1
  CMP   word [EBX+RNKR_T12],2          { KING SINGLETON ? }
  JNE   @CKS6
  ADD   [DFACT_T12],4                  { DFACT: DFACT+4 }

@CKS6:
  DEC   SI
  JNS   @CKS3

{ ****** (15) CHECK L2LEAD LOOP (2ND RANK LEAD FROM UNDER TOP CARD)  ****** }

@L2L1:
  CMP   [USEINFO_T12],0
  JE    @CTC1
  CMP   [TSUIT_],4                  { TRUMP CONTRACT ? }
  JE    @CTC1
  MOV   [HSUIT_T12],3                  { HSUIT: SUIT NO. }

@L2L2:
  MOV   BL,[HSUIT_T12]
  CMP   BL,[TSUIT_]
  JE    @L2L9
  XOR   BH,BH
  MOV   AL, byte [EBX+L2LEAD_]
  MOV   [L2LEADW_T12],AL
  MOV   AL, byte [EBX+L2CARD_]
  MOV   [L2CARDW_T12],AL
  CMP   [L2LEADW_T12],4
  JE    @L2L9

  MOV   DL,[HSUIT_T12]
  MOV   CL,6
  SHL   DL,CL                       { DL: SUIT NO. }
  MOV   DH,DL
  ADD   DH,[L2CARDW_T12]               { DH: TOP RANK CARD }
  XOR   AX,AX
  MOV   AL,[L2LEADW_T12]
  MOV   BL,13
  MUL   BL                          { AX: SIDE NO * 13 }

{ *** CHECK DEALED CARD *** }

  XOR   BX,BX
  MOV   BL,[NSCARD_T12]
  DEC   BX

@L2L3:
  MOV   DI,AX
  ADD   DI,BX
  CMP   byte [EDI+RHND_T12],DH         { TOP RANK CARD? }
  JE    @L2L4
  DEC   BX
  JNS   @L2L3
  JMP   @L2L9

@L2L4:                              { TOP RANK CARD EXISTS ==> 50% NG }
  TEST  [R2SEED_T12],$2000
  JNZ   @L2L9
  INC   [DFACT_T12]                    { DFACT=DFACT+2 IF LEAD UNDER TOP CARD }
  INC   [DFACT_T12]

@L2L9:
  DEC   [HSUIT_T12]
  JNS   @L2L2

{*****  (16) CHECK STOPPER OF DECLARE SIDE *****}

@CTC1:
  CMP   [TRSTSIGN_],0               { IGNORE ALL SIGNALS (MiniBRIDGE) ? }
  JE    @CTC6
  MOV   AL,[PLSIDE_T12]
  CMP   [DUMMY_],AL                 { DEFENDER ? }
  JE    @CTC6
  CMP   [DECLS_],AL
  JE    @CTC6

  CALL  asm_HANDO

  CMP   [TSUIT_],4
  JNE   @CTC4
  XOR   BX,BX
  MOV   CL,3                        { CL: SUIT NO. }

@CTC2:
  MOV   BL,CL
  SHL   BX,2
  ADD   BL,[PLSIDE_T12]
  CMP   byte [BSUITMN_+EBX],5       { BSUITMN[SUIT,DEFENDER SIDE]>=5 ? }
  JGE   @CTC2_1
  MOV   AL,byte [BSUITMN_+EBX]
  XOR   BX,1
  CMP   byte [BSUITMN_+EBX],5
  JGE   @CTC2_1
  ADD   AL,byte [BSUITMN_+EBX]
  CMP   AL,8                        { DEFENDER HAS 4-4 FIT ? }
  JGE   @CTC2_1
  JMP   @CTC3

@CTC2_1:
  MOV   BL,CL
  SHL   BX,2
  ADD   BL,[DECLS_]
  SHL   BX,1
                                    { DECLARER HAS STOPPER ? }
  TEST  word [EBX+HAND_T12],1          { A ? }
  JNZ   @CTC3
  TEST  word [EBX+HAND_T12],2
  JZ    @CTC2_2
  SHR   BX,1
  CMP   byte [EBX+LEN_T12],2           { Kxx.. ? }
  JG    @CTC3
  JL    @CTC2_5
                                    { / Kx (NEVER DUCK OPENING LEAD) / }
  CMP   [TRK_T12],11                   { TRICK 2 ? }
  JNE   @CTC3
  SHL   BX,1
  TEST  word [EBX+HAND_T12],$C          { KQ OR KJ ? }
  JNZ   @CTC3
  MOV   BL,CL
  SHL   BX,2
  ADD   BL,[DUMMY_]
  SHL   BX,1
  TEST  word [EBX+HAND_T12],5          { DUMMY HAS A OR Q ? }
  JNZ   @CTC3

  MOV   BL,CL
  CMP   byte [EBX+NTR_T12],10          { OPENING LEAD IS SUIT CL ? }
  JG    @CTC3
  SHL   BX,2
  ADD   BL,[DECLS_]
  SHL   BX,1
  TEST  word [EBX+RNKR_T12],2          { A OR K IS NOT PLAYED ? }
  JZ    @CTC3
  JMP   @CTC2_9                     { DUCK FROM Kx IS IMPOSSIBLE }

@CTC2_2:
  TEST  word [EBX+HAND_T12],4
  JZ    @CTC2_3
  SHR   BX,1
  CMP   byte [EBX+LEN_T12],3           { Qxx ? }
  JGE   @CTC3
  JMP   @CTC2_5

@CTC2_3:
  TEST  word [EBX+HAND_T12],8
  JZ    @CTC2_5
  SHR   BX,1
  CMP   byte [EBX+LEN_T12],4           { Jxxx ? }
  JGE   @CTC3

@CTC2_5:
  MOV   BL,CL
  SHL   BX,2
  ADD   BL,[DUMMY_]
  SHL   BX,1
                                    { DUMMY HAS STOPPER ? }
  TEST  word [EBX+HAND_T12],1          { A ? }
  JNZ   @CTC3
  TEST  word [EBX+HAND_T12],2
  JZ    @CTC2_6
  SHR   BX,1
  CMP   byte [EBX+LEN_T12],2           { Kx ? }
  JGE   @CTC3
  JMP   @CTC2_9

@CTC2_6:
  TEST  word [EBX+HAND_T12],4
  JZ    @CTC2_7
  SHR   BX,1
  CMP   byte [EBX+LEN_T12],3           { Qxx ? }
  JGE   @CTC3
  JMP   @CTC2_9

@CTC2_7:
  TEST  word [EBX+HAND_T12],8
  JZ    @CTC2_9
  SHR   BX,1
  CMP   byte [EBX+LEN_T12],4           { Jxxx ? }
  JGE   @CTC3

@CTC2_9:
  ADD   [DFACT_T12],1                  { DFACT: DFACT+1 }

@CTC3:
  DEC   CL
  JNS   @CTC2

{*****  CHECK BIDDING HISTORY TABLE *****}

@CTC4:
  MOV   AL,[PLSIDE_T12]
  MOV   [NSIDE_T12],AL
  MOV   [CHKFLG_T12],1                 { CHKFLG: 1=CALL FROM HGENP }
  CALL  asm_CHKHIS                  { CHKHIS IS DONE FOR PARTNER ONLY }
  MOV   AX,[FITRULE_T12]
  ADD   [DFACT_T12],AX
  ADD   [DFACT_T12],AX
                                    { / O.L SUIT LENGTH CHECK WHEN NOTRUMP / }
  CMP   [TSUIT_],4
  JNE   @CTC6
  CMP   [OLSUIT_],4
  JE    @CTC6
  MOV   AL,[OLSIDE_]
  CMP   AL,[PLSIDE_T12]
  JE    @CTC6
  XOR   BX,BX
  MOV   BL,[OLSUIT_]
  SHL   BX,2
  ADD   BL,[OLSIDE_]
  CMP   byte [PSUITMN_+EBX],3       { PSUITMN[OLSUIT,OLSIDE]=3 ? }
  JNE   @CTC6
  CMP   byte [LEN_T12+EBX],4
  JGE   @CTC6
  TEST  [R2SEED_T12],$300              { O.L SHOULD BE 4+CARD IN 75% OF FREQUENCY }
  JZ    @CTC6
  ADD   [DFACT_T12],2                  { DFACT: DFACT+2 }

 { ******  CHECK TOTAL CONDITION  ******* }

@CTC6:
  CMP   [DFACT_T12],0                  {  DIFFERENCE FACTOR = 0 ? }
  JE    @FOUND

  MOV   CX,[DFACT_T12]
  CMP   CX,[SAHDP_T12]                 { DFACT > MINIMUM DIFFERENCE FACTOR }
  JL    @CHANGE
  JMP   @RANLP

@CHANGE:
  XCHG  CX,[SAHDP_T12]
  MOV   [FLAG_T12],1
  MOV   ESI, offset RHND_T12              { RHNDW(13,4) <- RHND(13,4) }
  MOV   EDI, offset RHNDW_T12
  MOV   ECX,13
  REP   MOVSD
  XOR   ESI,ESI
  XOR   EDI,EDI
  JMP   @RANLP

 {  *****  END OF LOOP A  ********************************************* }

@FOUND:
  MOV   [FLAG_T12],0                   { ** FIND HAND ON CONDITION ** }

  MOV   ESI, offset RHND_T12           { RHNDW(13,4) <- RHND(13,4) }
  MOV   EDI, offset RHNDW_T12
  MOV   ECX,13
  REP   MOVSD

@MAKEHAND:
  MOV   ESI, offset RHNDW_T12           { RHND(13,4) <- RHNDW(13,4) }
  MOV   EDI, offset RHND_T12
  MOV   ECX,13
  REP   MOVSD
  XOR   ESI,ESI
  XOR   EDI,EDI

  CALL  asm_CLHDP
  CALL  asm_HANDI

  MOV   EAX, dword [NTR_T12]           { NTP(4)      <- NTR(4) }
  MOV   dword [NTP_T12],EAX
  MOV   EAX, dword [NSUITR_T12]        { NSUITP(4,4) <- NSUITR(4,4) }
  MOV   dword [NSUITP_T12],EAX
  MOV   EAX, dword [NSUITR_T12+4]
  MOV   dword [NSUITP_T12+4],EAX
  MOV   EAX, dword [NSUITR_T12+8]
  MOV   dword [NSUITP_T12+8],EAX
  MOV   EAX, dword [NSUITR_T12+12]
  MOV   dword [NSUITP_T12+12],EAX

  MOV   ESI, offset RNKR_T12           { RNKP(4,4)   <- RNKR(4,4) }
  MOV   EDI, offset RNKP_T12
  MOV   ECX,8
  REP   MOVSD
  XOR   ESI,ESI
  XOR   EDI,EDI
  RET

 end;
end;
