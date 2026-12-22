procedure bidpr( var bfunc: integer;  var bid: BidCardType;
                 var illg, decls: integer;  var cntrct: ContractType;
                 var alt, eot, nxtsgn, opside: integer );

{***********************************************************************

  FUNCTION:  1. COMPUTE THE COMPUTER PLAYER'S BIDDING.
             2. RECIEVE THE PERSON PLAYER'S BIDDING.

  INPUT:  VUL_                  --- VULNERABILITY.
                                    0 = BOTH NON-VUL      1 = NS VUL
                                    2 = EW VUL            3 = BOTH VUL
          HANDO_[0..3,0..3]     --- HANDO(I,J): ORIGINAL CARD HOLDING OF
          (word)                                SIDE I,SUIT J.
          NSIDE_                --- CURRENT BID SIDE
          NBID_
          BIDSEQ1_[0..51]
          BIDSEQ2_[0..51]
          BIDSEQ3_[0..51]
          BIDSEQ4_[0..51]       --- 1=BIDDING TABLE BID (OR MANUAL INPUT),
                                    0=COMPUTER SIMULATION BID
          ST2_[0..1]
          STP2_[0..1]

          LIMRAISE_
          EOT_
          NXTSGN_
          NXTSEG_ (longword)
          NXTADR_ (word)
          SEGBID_ (longword)    --- SEGMENT ADDRESS OF CURRENT BIDDING TABLE.
          R1SEEDO_ (word)       --- RANDOM NUMBER SEED. 12345=FIX RANDOM MODE
          R2SEEDO_ (word)
          R1SEED_  (word)       --- RANDOM NUMBER
          R2SEED_  (word)
          AUTOSET_[0..3]        --- AUTOSET[SIDE]: For computer tournament only.
                                    0: Updates bidding information automatically
                                    1: Not update automatically. (Manual Input)
          AUTOSETONCE_[0..3]    --- AUTOSETONCE[SIDE]: For computer tournament only.
                                    Once AUTOSET[SIDE] has set to 1,
                                    AUTOSETONCE[SIDE]=1, otherwise =0.
                                    If AUTOSETONCE[SIDE]=1, bidding table is not refered
                                    when SIDE or partner of SIDE makes bids.

          SEGBIDNS_ (longword)  --- SEGMENT ADDRESS OF NS OPENING BID TABLE.
          SEGBIDEW_ (longword)  --- SEGMENT ADDRESS OF EW OPENING BID TABLE.

          TEAMMODE_             ---  0 = Match Point Algorithm
                                     1 = IMP Algorithm

  INPUT/OUTPUT:
          BSUITMN_[0..3,0..3]   --- HAND CONDITION DERIVED FROM BIDDING INFORMATION.
          BSUITMX_[0..3,0..3]       BSUITMN(I,J): Side I, Suit J,
          BHCPMN_[0..3]             BHCPMN(I):    Side I
          BHCPMX_[0..3]
          BTPMN_[0..3]
          BTPMX_[0..3]
          BNACE_[0..3]
          BKING_[0..3]
          BDPMN_[0..3]
          BDPMX_[0..3]

          PSUITMN_[0..3,0..3]   --- HAND CONDITION FOR PLAY STAGE
          PSUITMX_[0..3,0..3]
          PHCPMN_[0..3]
          PTPMN_[0..3]
          QSUITMN_[0..3,0..3]
          QSUITMX_[0..3,0..3]
          QHCPMN_[0..3]
          QHCPMX_[0..3]

          OSUITMN_[0..3,0..3]   --- HAND CONDITION FOR PERSON PLAYER
          OSUITMX_[0..3,0..3]
          OHCPMN_[0..3]
          OHCPMX_[0..3]
          OTPMN_[0..3]
          OTPMX_[0..3]

          PERSON_[0..3]         --- 0=BID BY COMPUTER, 1=BID BY PERSON

  OUTPUT: DECLS_                --- DECLARER SIDE NO. 4 = BIDDING CONTINUED.
          CNTRCT_[0..2]         --- CNTRCT(0): TRUMP SUIT NO.
                                          (1): CONTRACT LEVEL.
                                          (2): 0=NON DOUBLED, 1=DOUBLED, 2=REDOUBLED.
          ALT_                  --- ALERT MESSAGE NUMBER.
          OPSIDEP_              --- OPENING BID FLAG
                                    0=NS, 1=EW, 2=NOT OPENED YET, 3=ALREADY OPENED.

 *********************************************************************** }

begin

BFUNC_   :=bfunc;
BIDS_    :=bid;
CNTRCTS_ :=cntrct;  { Output variable but needs assignment for setting string length }
EOT_     :=eot;
NXTSGN_  :=nxtsgn;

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

{********** CACHE CLEAR **********  NEED TO CLEAR EVERY TIME BEFORE EACH PLAY }
{                                   BSIMULATからCARDPLAYがコールされるが      }
{                                   常に13枚の状態でのトリックが計算されるので}
{                                   たぶん CLEAR は必要ないが念のため。       }
{                                   TSUITはここでクリアしているキャッシュでは }
{                                   一致しているかがチェックされるので異なる  }
{                                   トランプスートでキャッシュに誤ってヒット　}
{                                   することはない。SPLAYのキャッシュはスート }
{                                   単位なのでここでクリヤする必要はない。    }

  MOV   ECX,65535                 { CLEAR WLTABL AND HPTAB BUFFER }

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

@INIT_2:                          { CLEAR BUF7. BUF7 IS USED WHEN PLAY DEPTH=3 }
  MOV   ECX,65535                 {             BUF6 IS USED WHEN PLAY DEPTH=4 }

@INIT_3:
  XOR   EBX,EBX
  MOV   BX,CX
  SHL   EBX,6
  MOV   word [EBX+BUF7AREA1_],$FFFF
  MOV   word [EBX+BUF6AREA1_],$FFFF
  MOV   word [EBX+BUF7AREA2_],$FFFF
  MOV   word [EBX+BUF6AREA2_],$FFFF
  DEC   ECX
  JNS   @INIT_3
  XOR   EBX,EBX

 {         **** RESET  RANDOM NUMBER SEED WHEN FIX RANDOM NUMBER MODE **** }

  CMP   [R1SEEDO_],12345           { FIX RANDOM NUMBER MODE ? }
  JNE   @A0_INIT0
  MOV   AX,[R1SEEDO_]
  MOV   [R1SEED_],AX
  MOV   AX,[R2SEEDO_]
  MOV   [R2SEED_],AX

@A0_INIT0:
  CMP   [NBID_],0                   { NBID=0 ? }
  JE    @A0_INIT
  JMP   @A0_0

@A0_INIT:
  MOV   BX,14

@A0_INIT2:
  MOV   word [DFITFLG_+EBX],0
  SUB   BX,2
  JNS   @A0_INIT2

  MOV   word [ST2_],0               { ST2(0)=0,  ST2(1)=0 }
  MOV   word [STP2_],0              { STP2(0)=0, STP2(1)=0 }
  MOV   word [LIMRAIS2_],0          { LIMRAIS2(0)=0, LIMRAIS2(1)=0 }
  MOV   word [LIMRAIS2_+2],0        { LIMRAIS2(2)=0, LIMRAIS2(3)=0 }
  MOV   [ARTIF_],0
  MOV   word [ARTIF5_],0
  MOV   word [ARTIF5_+2],0
  MOV   [JMP6OVER4NT_],0
  MOV   [NOPBID_],0
  MOV   [EOT_],0                    { EOT=0 }

  JMP   @A0_2

@A0_0:
  CMP   [NBID_],3                   { 3>=NBID>=1 ? }
  JG    @A0_1C
  XOR   BX,BX                       { ALL PASS ? }
  MOV   BL,[NBID_]

@A0_1:
  DEC   BX
  JS    @A0_2
  CMP   byte [BIDSEQ2_+EBX],7       { PASS ? }
  JE    @A0_1

@A0_1C:
  INC   [NOPBID_]                   { NOPBID=NOPBID+1 }
  JMP   @A0_3

@A0_2:
  MOV   EAX,[SEGBIDNS_]
  CMP   [NSIDE_],2
  JL    @A0_2B
  MOV   EAX,[SEGBIDEW_]

@A0_2B:
  MOV   [SEGBID_],EAX
  MOV   [NXTSEG_],EAX
  MOV   [NXTADR_],0
  CMP   [NBID_],0
  JE    @A0_3
  CALL  @OPSEARCH
  CMP   AL,0
  JNE   @A0_3

  CMP   [NBID_],1
  JE    @A0_3
  CALL  @OPSEARCH
  CMP   AL,0
  JNE   @A0_3

  CMP   [NBID_],2
  JE    @A0_3
  CALL  @OPSEARCH
  CMP   AL,0
  JNE   @A0_3

  CMP   [NBID_],3
  JE    @A0_3
  CALL  @OPSEARCH
  CMP   AL,0
  JNE   @A0_3

@A0_3:
  CMP   [NOPBID_],0
  JLE   @A0_4
  CALL  asm_BSEQINFO

@A0_4:
  MOV   [ALT_],0                    { ALT=0 }
  CMP   [BFUNC_],0                  { BFUNC=0 ? }
  JNE   @A1
  JMP   @C1


 {         ****** BID ===> SUIT,LEVEL ****** }

@A1:
  CMP   byte [BIDS_+3],$20          { 3RD CHARACTER MUST BE ' ' }
  JE    @A1_2
  CMP   byte [BIDS_+2],$4E          { OR 2-3RD CHARACTER MUST BE "NT". }
  JNE   @A1_1
  CMP   byte [BIDS_+3],$54
  JNE   @A1_1
  MOV   byte [BIDS_+3],$20
  JMP   @A1_2

@A1_1:
  JMP   @BIDERROR

@A1_2:
  MOV   DX, word [BIDS_+1]          { DL: 1ST CHARACTER.  DH: 2ND CHARACTER }
  MOV   [LEVEL_],0
  CMP   DX,$2050                    { BID='P ' ? }
  JE    @A6_7
  CMP   DX,$2058                    { BID="X " ? }
  JE    @A6_5
  CMP   DX,$5858                    { BID="XX" ? }
  JE    @A6_6

  MOV   BX,6
@A2:
  CMP   DL, byte [LEVMK_+EBX]       { LEVEL ? }
  JE    @A3
  DEC   BX
  JNS   @A2
  JMP   @BIDERROR

@A3:
  INC   BX
  MOV   [LEVEL_],BL
  MOV   BX,4

@A4:
  CMP   DH, byte [BIDMK_+EBX]       { SUIT ? }
  JE    @A5
  DEC   BX
  JNS   @A4
  JMP   @BIDERROR

@A5:
  MOV   [SUIT_],BL
  JMP   @A7

@A6_5:
  MOV   [SUIT_],5
  JMP   @A7
@A6_6:
  MOV   [SUIT_],6
  JMP   @A7

@A6_7:
  MOV   [SUIT_],7
  JMP   @B1

 {         *** CHECK BID SEQUENCE *** }

@A7:
  XOR   BX,BX
  MOV   BL,[NBID_]
  CMP   [SUIT_],5                   { DOUBLE ? }
  JE    @A8_DBL
  CMP   [SUIT_],6                   { REDOUBLE ? }
  JE    @A9_REDBL

@A7_1:
  DEC   BX
  JS    @B1
  CMP   byte [BIDSEQ2_+EBX],5       { DOUBLE, REDOUBLE, PASS ? }
  JGE   @A7_1

  MOV   AL,[LEVEL_]
  CMP   AL, byte [BIDSEQ3_+EBX]     { LEVEL ? }
  JG    @B1
  JL    @BIDERROR
  MOV   AL,[SUIT_]
  CMP   AL, byte [BIDSEQ2_+EBX]     { SUIT ? }
  JG    @B1
  JMP   @BIDERROR

@A8_DBL:
  DEC   BX
  JS    @BIDERROR
  CMP   byte [BIDSEQ2_+EBX],7       { PASS ? }
  JE    @A8_1
  CMP   byte [BIDSEQ2_+EBX],5       { DOUBLE, REDOUBLE ? }
  JGE   @BIDERROR
  JMP   @B1

@A8_1:
  DEC   BX
  JS    @BIDERROR
  CMP   byte [BIDSEQ2_+EBX],7       { PASS ? }
  JNE   @BIDERROR
  DEC   BX
  JS    @BIDERROR
  CMP   byte [BIDSEQ2_+EBX],5       { DOUBLE, REDOUBLE, PASS ? }
  JGE   @BIDERROR
  JMP   @B1

@A9_REDBL:
  DEC   BX
  JS    @BIDERROR
  CMP   byte [BIDSEQ2_+EBX],5       { DOUBLE ? }
  JE    @B1
  CMP   byte [BIDSEQ2_+EBX],7       { PASS ? }
  JNE   @BIDERROR
  DEC   BX
  JS    @BIDERROR
  CMP   byte [BIDSEQ2_+EBX],7       { PASS ? }
  JNE   @BIDERROR
  DEC   BX
  JS    @BIDERROR
  CMP   byte [BIDSEQ2_+EBX],5       { DOUBLE ? }
  JE    @B1

@BIDERROR:
  MOV   word [ILLG_],1              { ILLG%=1 }
  JMP   @RET

@B1:
  MOV   word [ILLG_],0              { ILLG=0 }
  MOV   [CURLEN_],0                 { CURLEN=0 }
  CMP   [EOT_],0                    { EOT=0 ? }
  JNE   @B1_1
  JMP   @B5

 {---------------------------------- GET ARTIF USING CALBID ROUTINE. (START) }

@B1_1:
  XOR   BX,BX
  MOV   BL,[NSIDE_]
  SHR   BX,1                        { BX: I }
  MOV   AL, byte [EBX+ST2_]
  MOV   [ST_],AL                    { ST=ST2(I) }
  MOV   AL, byte [EBX+STP2_]
  MOV   [STP_],AL                   { STP=STP2(I) }
  MOV   BL,[NSIDE_]
  MOV   AL, byte [EBX+LIMRAIS2_]
  MOV   [LIMRAISE_],AL              { LIMRAISE=LIMRAIS2(NSIDE) }
  MOV   AL,[SUIT_]
  MOV   AH,[LEVEL_]
  PUSH  AX                          { PUSH  SUIT, LEVEL }

  MOV   ECX,8
  MOV   ESI, offset HANDO_
  MOV   EDI, offset HAND_           { HAND(4,4)=HANDO(4,4) }
  REP   MOVSD
  XOR   ESI,ESI
  XOR   EDI,EDI
  CALL  asm_HEVAL
  CALL  asm_CALBID

  POP   AX                          { POP  SUIT, LEVEL }
  MOV   [SUIT_],AL
  MOV   [LEVEL_],AH
  CMP   AX,$400                     { 4C  ? }
  JNE   @B1_3
  CMP   [NTOPEN_],1                 { AFTER 1NT, 2NT OR 1NT OVERCALL ? }
  JNE   @B1_5
  MOV   [ARTIF_],1
  JMP   @B1_5

@B1_3:
  CMP   AX,$500                     { 5C  ? }
  JNE   @B1_5
  CMP   [GERBER_],0                 { GERBER SEQUENCE ? }
  JE    @B1_5
  MOV   [ARTIF_],1
  JMP   @B1_5

 {---------------------------------- GET ARTIF USING CALBID ROUTINE. (END) }

@B1_5:
  XOR   BX,BX
  MOV   BL,[NSIDE_]
  SHR   BX,1
  CMP   byte [ST2_+EBX],2           { ST2(I)=2 ? }
  JE    @B2
  MOV   byte [ST2_+EBX],0           { ST2(I)=0 }

@B2:
  CMP   [SUIT_],7                   { PASS ? }
  JNE   @B2_1
  CMP   [EOT_],1                    { EOT=1 ? }
  JNE   @B3
  MOV   [EOT_],0                    { EOT=0 }
  JMP   @D1

@B2_1:
  CMP   [SUIT_],5                   { DOUBLE ? }
  JNE   @B2_3
  XOR   BX,BX
  MOV   BL,[NBID_]
  DEC   BL
  MOV   AL,[EBX+BIDSEQ1_]
  MOV   BL,[EBX+BIDSEQ2_]           { PREVIOUS BID IS ARTIFICIAL ? }
  CMP   BL,4
  JGE   @B2_3
  SHL   BX,2
  ADD   BL,AL
  CMP   byte [EBX+BSUITMN_],0
  JNE   @B2_3
  CMP   [EOT_],1                    { EOT=1 ? }
  JNE   @B3
  MOV   [EOT_],0                    { EOT=0 }
  JMP   @D1

@B2_3:
  CMP   [EOT_],1
  JNE   @B3
  MOV   [EOT_],2

@B3:
  INC   [EOT_]                      { EOT=EOT+1 }
  JMP   @D1

 {         ****** SEARCH BIDDING TABLE ****** }

@B5:
  MOV   EAX,[NXTSEG_]
  MOV   [TSEG_],EAX                 { TSEG=NXTSEG }
  MOV   AX,[NXTADR_]
  MOV   [TADR_],AX                  { TADR=NXTADR }
  CALL  asm_SAVTBL                  { SAVE TO BIDDING RULE HISTORY TABLE }

  CALL  @BTSEARCH
  CMP   AL,1                        { TABLE NOT FOUND ? }
  JE    @B5_2
  JMP   @D1

@B5_2:
  MOV   [EOT_],2
  JMP   @B1_1

 {         ****** COMPUTER PLAYER'S BIDDING ****** }

@C1:
  MOV   [CURLEN_],0
  XOR   BX,BX
  MOV   BL,[NSIDE_]
  SHR   BX,1                        { BX: I }
  MOV   AL,[EOT_]
  MOV   [EOTOLD_],AL                { EOTOLD=EOT }
  CMP   AL,0                        { EOT=0 ? }
  JNE   @C2
  JMP   @C7

@C2:
  MOV   AL, byte [EBX+ST2_]
  MOV   [ST_],AL                    { ST=ST2(I) }
  MOV   AL, byte [EBX+STP2_]
  MOV   [STP_],AL                   { STP=STP2(I) }
  PUSH  BX
  MOV   BL,[NSIDE_]
  MOV   AL, byte [EBX+LIMRAIS2_]
  MOV   [LIMRAISE_],AL              { LIMRAISE=LIMRAIS2(NSIDE) }
  CALL  asm_RCALBID
  CMP   [EOTOLD_],0                 { EOTOLD=0 ? }
  JNE   @C2_2

  MOV   EAX,[NXTSEG_]
  MOV   [TSEG_],EAX                 { TSEG=NXTSEG }
  MOV   AX,[NXTADR_]
  MOV   [TADR_],AX                  { TADR=NXTADR }
  CALL  asm_SAVTBL                  { SAVE TO BIDDING RULE HISTORY TABLE }

  CALL  @BTSEARCH
  CMP   AL,1                        { TABLE NOT FOUND ? }
  JE    @C2_2
  POP   BX
  JMP   @C10

@C2_2:
  POP   BX
  CMP   byte [EBX+ST2_],2           { ST2(I)=2 ? }
  JE    @C3
  MOV   byte [EBX+ST2_],0           { ST2(I)=0 }

@C3:
  CMP   [SUIT_],7                   { PASS ? }
  JNE   @C3_1
  CMP   [EOT_],1                    { EOT=1 ? }
  JNE   @C4
  MOV   [EOT_],0                    { EOT=0 }
  JMP   @C10

@C3_1:
  CMP   [SUIT_],5                   { DOUBLE ? }
  JNE   @C3_3
  XOR   BX,BX
  MOV   BL,[NBID_]
  DEC   BL
  MOV   AL,[EBX+BIDSEQ1_]
  MOV   BL,[EBX+BIDSEQ2_]           { PREVIOUS BID IS ARTIFICIAL ? }
  CMP   BL,4
  JGE   @C3_3
  SHL   BX,2
  ADD   BL,AL
  CMP   byte [EBX+BSUITMN_],0
  JNE   @C3_3
  CMP   [EOT_],1                    { EOT=1 ? }
  JNE   @C4
  MOV   [EOT_],0                    { EOT=0 }
  JMP   @C10

@C3_3:
  CMP   [EOT_],1
  JNE   @C4
  MOV   [EOT_],2

@C4:
  INC   [EOT_]                      { EOT=EOT+1 }

@C5:
  JMP   @C10


@C7:
  CLD
  MOV   ECX,8
  MOV   ESI, offset HANDO_
  MOV   EDI, offset HAND_           { HAND(4,4)=HANDO(4,4) }
  REP   MOVSD
  XOR   ESI,ESI
  XOR   EDI,EDI
  CALL  asm_HEVAL

  MOV   EAX,[NXTSEG_]
  MOV   [TSEG_],EAX                 { TSEG=NXTSEG }
  MOV   AX,[NXTADR_]
  MOV   [TADR_],AX                  { TADR=NXTADR }
  CALL  asm_SERBID
  CMP   [FIND_],0                   { BID WAS FOUND ? }
  JE    @C7_1
  MOV   [EOT_],2                    { EOT=2 }
  JMP   @C2

@C7_1:
  MOV   AL,[ST_]
  CMP   AL,0
  JNE   @C7_3
  CMP   byte [EBX+ST2_],2           { GAME FORCING ? }
  JE    @C7_4

@C7_3:
  MOV   byte [EBX+ST2_],AL          { ST2(I)=ST }

@C7_4:
  MOV   AL,[STP_]
  OR    byte [EBX+STP2_],AL         { STP2(I)=STP OR STP2(I) }

  MOV   AL,[BIDLEN_]
  MOV   [CURLEN_],AL                { CURLEN =BIDLEN }

  MOV   AX,[BIDADR_]
  MOV   [CURADR_],AX                { CURADR =BIDADR }

  MOV   EAX,[BIDSEG_]
  MOV   [CURSEG_],EAX               { CURSEG =BIDSEG }

 {         ****** SUIT, LEVEL ===> BID ****** }

@C10:
  CMP   [SUIT_],7                   { PASS ? }
  JNE   @C11
  MOV   DX,$2050                    { 'P ' }
  JMP   @C15

@C11:
  CMP   [SUIT_],6                   { REDOUBLE ? }
  JNE   @C12
  MOV   DX,$5858                    { 'XX' }
  JMP   @C15

@C12:
  CMP   [SUIT_],5                   { DOUBLE ? }
  JNE   @C13
  MOV   DX,$2058                    { 'X ' }
  JMP   @C15

@C13:
  XOR   BX,BX
  MOV   BL,[SUIT_]
  MOV   DH, byte [EBX+BIDMK_]
  MOV   BL,[LEVEL_]
  MOV   DL, byte [EBX+LEVMK_-1]

@C15:
  MOV   word [BIDS_+1],DX
  MOV   byte [BIDS_+3],$20

 {         ****** SET CONTRACT ****** }

@D1:
  CMP   [SUIT_],7                   { PASS ? }
  JE    @D1_3

  CMP   [SUIT_],5                   { DOUBLE ? }
  JE    @D1_2
  XOR   BX,BX
  MOV   BL,[NSIDE_]
  SHR   BX,1
  XOR   BX,1
  CMP   byte [ST2_+EBX],2           { ST2(J)=2 ? }
  JE    @D1_2
  MOV   byte [ST2_+EBX],0           { ST2(J)=0 }

@D1_2:
  CMP   [NOPBID_],0
  JNE   @D1_2_5
  MOV   AL,[NSIDE_]
  MOV   [OPENSIDE_],AL              { OPENSIDE=NSIDE }
  MOV   AL,[SUIT_]
  MOV   [OPENSUIT_],AL              { OPENSUIT=SUIT }
  MOV   AL,[LEVEL_]
  MOV   [OPENLEV_],AL               { OPENLEV=LEVEL }
  CMP   [NSIDE_],2
  JGE   @D1_2_3
  MOV   word [OPSIDEP_],0           { OPSIDES=0 IF NOPBID=0 AND NSIDE=NS }
  JMP   @D1_4

@D1_2_3:
  MOV   word [OPSIDEP_],1           { OPSIDES=1 IF NOPBID=0 AND NSIDE=EW }
  JMP   @D1_4

@D1_2_5:
  MOV   word [OPSIDEP_],3           { OPSIDES=3 IF NOPBID<>0 }
  JMP   @D1_4

@D1_3:
  CMP   [NOPBID_],0
  JNE   @D1_3_5
  MOV   word [OPSIDEP_],2           { OPSIDES=2 IF NOPBID=0 }
  JMP   @D1_4

@D1_3_5:
  MOV   word [OPSIDEP_],3           { OPSIDES=3 IF NOPBID<>0 }


 {*******  UPDATE HAND CONDITION TABLE ***************************** }

@D1_4:
  XOR   BX,BX
  MOV   BL,[NBID_]
  MOV   byte [EBX+BIDSEQ4_],1       { SET DEFAULT BIDSEQ4 (1=BID BY BIDDING TABLE) }

  XOR   BX,BX
  MOV   BL,[NSIDE_]
  CMP   byte [EBX+AUTOSET_],1       { SET BIDDING INFO MANUALLY ? }
  JE    @D1_5
  JMP   @D1_8

 {                                  / SET MANUALLY ENTERED CONDITIONS / }

@D1_5:
  MOV   byte [EBX+AUTOSETONCE_],1   { AUTOSETONCE(NSIDE)=1 }
  XOR   BX,BX
  MOV   BL,[NSIDE_]
  MOV   AL, byte [EBX+OSUITMN_]     { BSUITMN(NSIDE,*)=OSUITMN(NSIDE,*) }
  MOV   byte [EBX+BSUITMN_],AL      { PSUITMN(NSIDE,*)=OSUITMN(NSIDE,*) }
  MOV   byte [EBX+PSUITMN_],AL
  MOV   AL, byte [EBX+OSUITMN_+4]
  MOV   byte [EBX+BSUITMN_+4],AL
  MOV   byte [EBX+PSUITMN_+4],AL
  MOV   AL, byte [EBX+OSUITMN_+8]
  MOV   byte [EBX+BSUITMN_+8],AL
  MOV   byte [EBX+PSUITMN_+8],AL
  MOV   AL, byte [EBX+OSUITMN_+12]
  MOV   byte [EBX+BSUITMN_+12],AL
  MOV   byte [EBX+PSUITMN_+12],AL

  MOV   AL, byte [EBX+OSUITMX_]     { BSUITMX(NSIDE,*)=OSUITMX(NSIDE,*) }
  MOV   byte [EBX+BSUITMX_],AL      { PSUITMX(NSIDE,*)=OSUITMX(NSIDE,*) }
  MOV   byte [EBX+PSUITMX_],AL
  MOV   AL, byte [EBX+OSUITMX_+4]
  MOV   byte [EBX+BSUITMX_+4],AL
  MOV   byte [EBX+PSUITMX_+4],AL
  MOV   AL, byte [EBX+OSUITMX_+8]
  MOV   byte [EBX+BSUITMX_+8],AL
  MOV   byte [EBX+PSUITMX_+8],AL
  MOV   AL, byte [EBX+OSUITMX_+12]
  MOV   byte [EBX+BSUITMX_+12],AL
  MOV   byte [EBX+PSUITMX_+12],AL

  MOV   AL, byte [EBX+OHCPMN_]      { BHCPMN(NSIDE)=OHCPMN(NSIDE) }
  MOV   byte [EBX+BHCPMN_],AL       { PHCPMN(NSIDE)=OHCPMN(NSIDE) }
  MOV   byte [EBX+PHCPMN_],AL
  MOV   AL, byte [EBX+OHCPMX_]      { BHCPMX(NSIDE)=OHCPMX(NSIDE) }
  MOV   byte [EBX+BHCPMX_],AL
  MOV   AL, byte [EBX+OTPMN_]       { BTPMN(NSIDE)=OTPMN(NSIDE) }
  MOV   byte [EBX+BTPMN_],AL        { PTPMN(NSIDE)=OTPMN(NSIDE) }
  MOV   byte [EBX+PTPMN_],AL
  MOV   AL, byte [EBX+OTPMX_]       { BTPMX(NSIDE)=OTPMX(NSIDE) }
  MOV   byte [EBX+BTPMX_],AL
  JMP   @D5

 {                                  / COMPUTE HAND CONDITIONS / }

@D1_8:
  MOV   AX, word [BSUITMN_]           { BSUITMNORG(*,*)=BSUITMN(*,*) }
  MOV   word [BSUITMNORG_],AX
  MOV   AX, word [BSUITMN_+2]
  MOV   word [BSUITMNORG_+2],AX
  MOV   AX, word [BSUITMN_+4]
  MOV   word [BSUITMNORG_+4],AX
  MOV   AX, word [BSUITMN_+6]
  MOV   word [BSUITMNORG_+6],AX
  MOV   AX, word [BSUITMN_+8]
  MOV   word [BSUITMNORG_+8],AX
  MOV   AX, word [BSUITMN_+10]
  MOV   word [BSUITMNORG_+10],AX
  MOV   AX, word [BSUITMN_+12]
  MOV   word [BSUITMNORG_+12],AX
  MOV   AX, word [BSUITMN_+14]
  MOV   word [BSUITMNORG_+14],AX

  XOR   BX,BX
  MOV   BL,[NSIDE_]
  MOV   AL, byte [EBX+PTPMN_]
  MOV   [PTPMNORG_],AL               { PTPMNORG=PTPMN(NSIDE) }

  CMP   byte [EBX+AUTOSETONCE_],1    { MANUAL INPUT HAS BEEN DONE (NSIDE) ? }
  JE    @D1_9
  XOR   BX,1
  CMP   byte [EBX+AUTOSETONCE_],1    { MANUAL INPUT HAS BEEN DONE (PARTNER OF NSIDE) ? }
  JE    @D1_9

  MOV   CH,[CURLEN_]
  CMP   CH,0
  JLE   @D1_9
  MOV   [ILLCHK_],0
  CALL  @GETBTCON
  CMP   [UPFLAG_],0
  JNE   @D2_0

@D1_9:
  XOR   BX,BX
  MOV   BL,[NBID_]
  MOV   byte [EBX+BIDSEQ4_],0        { BIDSEQ4=0: COMPUTER SIMULATION BID }
  CALL  @HCUPDATE
  JMP   @D4

 {         UPDATE HAND CONDITION TABLE (Bxxxx FOR BIDDING). }

@D2_0:
  XOR   BX,BX
  MOV   BL,[NSIDE_]                 { BX: SIDE NO. }
  MOV   AL,[WHCPMN_]
  CMP   [WTPMN_],AL
  JGE   @D2_1
  MOV   [WTPMN_],AL

@D2_1:
  CMP   byte [EBX+BHCPMX_],AL
  JGE   @D2_1_4
  SUB   AL, byte [EBX+BHCPMX_]
  SUB   [WTPMN_],AL                 { WTPMN=WTPMN-(WHCPMN-BHCPMX(I)) IF WHCPMN>BHCPMX(I) }

@D2_1_4:
  MOV   AL,[WTPMX_]
  CMP   [WHCPMX_],AL
  JLE   @D2_2
  MOV   [WHCPMX_],AL

@D2_2:
  MOV   AL,[WTPMN_]
  CMP   AL,0                        { MIN ? }
  JE    @D2_5
  CMP   byte [EBX+BTPMX_],AL
  JGE   @D2_4
  MOV   AL, byte [EBX+BTPMX_]

@D2_4:
  CMP   byte [EBX+BTPMN_],AL        { IF BTPMN IS LESS THAN OLD BTPMN, }
  JLE   @D2_4_2                     { max(BTPMN,PTPMN) IS APPLIED      }
  CMP   byte [EBX+PTPMN_],AL
  JLE   @D2_4_2
  MOV   AL,byte [EBX+PTPMN_]

@D2_4_2:
  MOV   byte [EBX+BTPMN_],AL

@D2_5:
  MOV   AL,[WTPMX_]
  CMP   AL,$28                      { MAX ? }
  JE    @D2_6
  CMP   byte [EBX+BTPMX_],AL
  JLE   @D2_6
  MOV   byte [EBX+BTPMX_],AL

@D2_6:
  MOV   AL, byte [EBX+BTPMX_]
  CMP   AL, byte [EBX+BTPMN_]       { CHECK MIN-MAX }
  JGE   @D2_6_2
  ADD   AL, byte [EBX+BTPMN_]
  SHR   AL,1
  MOV   byte [EBX+BTPMX_],AL
  MOV   byte [EBX+BTPMN_],AL

@D2_6_2:
  MOV   AL,[WHCPMN_]
  CMP   AL,0
  JE    @D2_7
  CMP   byte [EBX+BHCPMX_],AL
  JGE   @D2_6_4
  MOV   AL, byte [EBX+BHCPMX_]

@D2_6_4:
  CMP   byte [EBX+BHCPMN_],AL       { IF BHCPMN IS LESS THAN OLD BHCPMN, }
  JLE   @D2_6_6                     { max(BHCPMN,PHCPMN) IS APPLIED      }
  CMP   byte [EBX+PHCPMN_],AL
  JLE   @D2_6_6
  MOV   AL,byte [EBX+PHCPMN_]

@D2_6_6:
  MOV   byte [EBX+BHCPMN_],AL

@D2_7:
  MOV   [BHCPMXORG_],$FF
  MOV   AL,[WHCPMX_]
  CMP   AL,$28
  JE    @D2_8
  CMP   byte [EBX+BHCPMX_],AL       { HCPMAX IS UPDATED ONLY WHEN }
  JLE   @D2_8                       {           LESS THAN OLD HCPMAX !! }
  MOV   AH, byte [EBX+BHCPMX_]
  MOV   [BHCPMXORG_],AH
  MOV   byte [EBX+BHCPMX_],AL

@D2_8:
  MOV   AL, byte [EBX+BHCPMX_]
  CMP   AL, byte [EBX+BHCPMN_]
  JGE   @D2_8_2
  ADD   AL, byte [EBX+BHCPMN_]
  SHR   AL,1
  MOV   byte [EBX+BHCPMX_],AL
  MOV   byte [EBX+BHCPMN_],AL

@D2_8_2:
  MOV   AL,[WDPMN_]
  CMP   AL,0
  JE    @D2_8B
  MOV   byte [EBX+BDPMN_],AL

@D2_8B:
  MOV   AL,[WDPMX_]
  CMP   AL,$28
  JE    @D2_8D
  MOV   byte [EBX+BDPMX_],AL

@D2_8D:
  MOV   AL, byte [EBX+BDPMX_]
  CMP   AL, byte [EBX+BDPMN_]
  JGE   @D2_9
  ADD   AL, byte [EBX+BDPMN_]
  SHR   AL,1
  MOV   byte [EBX+BDPMX_],AL
  MOV   byte [EBX+BDPMN_],AL


 {******   LOOP C   SI = 3, 2, 1, 0  (SUIT NO.) ******************** }

@D2_9:
  MOV   SI,3

@D2_A:
  MOV   AL, byte [ESI+WSUITMN_]
  MOV   AH, byte [ESI+WSUITMX_]
  SHL   SI,2
  MOV   BL,[NSIDE_]
  CMP   byte [EBX+ESI+BSUITMN_],AL
  JL    @D2_A_4
  CMP   AL,0
  JNE   @D2_B
  CMP   byte [EBX+ESI+BSUITMN_],AH
  JLE   @D2_B
  MOV   byte [EBX+ESI+BSUITMN_],AH
  JMP   @D2_B

@D2_A_4:
  MOV   byte [EBX+ESI+BSUITMN_],AL
  XOR   BL,1                        { BX: PSIDE }
  ADD   AL, byte [EBX+ESI+BSUITMN_] { BSUITMN(NSIDE,I)+BSUITMN(PSIDE,I)>GAMMA ? }
  CMP   byte [EBX+ESI+BSUITMN_],3
  JL    @D2_A_6
  XOR   BL,1
  CMP   byte [EBX+ESI+BSUITMN_],3
  JL    @D2_A_6

  CMP   AL,8                        { GAMMA=8 IF BOTH SIDES HAVE 3+CARD }
  JLE   @D2_B
  MOV   BL,[NSIDE_]
  MOV   byte [EBX+ESI+DFITFLG_],1   { DFITFLG(NSIDE,I)=1 }
  JMP   @D2_B

@D2_A_6:
  CMP   AL,9                        { GAMMA=9 OTHERWISE }
  JLE   @D2_B
  MOV   BL,[NSIDE_]
  MOV   byte [EBX+ESI+DFITFLG_],1   { DFITFLG(NSIDE,I)=1 }

@D2_B:
  MOV   BL,[NSIDE_]
  CMP   AH,$D
  JE    @D2_B_2
  MOV   byte [EBX+ESI+BSUITMX_],AH
  JMP   @D2_C

@D2_B_2:
  MOV   AL, byte [EBX+ESI+BSUITMN_]
  CMP   byte [EBX+ESI+BSUITMX_],AL
  JGE   @D2_C
  MOV   byte [EBX+ESI+BSUITMX_],AL

@D2_C:
  MOV   AL, byte [EBX+ESI+BSUITMX_]
  CMP   AL, byte [EBX+ESI+BSUITMN_]
  JGE   @D2_E
  ADD   AL, byte [EBX+ESI+BSUITMN_]
  SHR   AL,1
  MOV   byte [EBX+ESI+BSUITMX_],AL
  MOV   byte [EBX+ESI+BSUITMN_],AL

@D2_E:                              { CHECK DPMX CONDITION }
  CMP   byte [EBX+BDPMX_],3
  JL    @D2_F
  JG    @D2_H
                                    { DPMAX=3 }
  CMP   byte [EBX+ESI+BSUITMN_],1
  JGE   @D2_H
  MOV   byte [EBX+ESI+BSUITMN_],1   { AT LEAST ONE CARD }
  MOV   byte [EBX+ESI+PSUITMN_],1
  JMP   @D2_H

@D2_F:                              { DPMAX=0 OR 2 }
  CMP   byte [EBX+ESI+BSUITMN_],2
  JGE   @D2_H
  MOV   byte [EBX+ESI+BSUITMN_],2   { AT LEAST TWO CARDS }
  MOV   byte [EBX+ESI+PSUITMN_],2

@D2_H:
  SHR   SI,2
  DEC   SI
  JNS   @D2_A

 {*****    END OF LOOP C   ***************************** }


 {         UPDATE HAND CONDITION TABLE (Pxxxx FOR PLAY). }

  MOV   [ILLCHK_],1
  CALL  @GETBTCON

  XOR   BX,BX
  MOV   BL,[NSIDE_]                 { BX: SIDE NO. }
  MOV   AL,[WHCPMN_]
  CMP   [WTPMN_],AL
  JGE   @D3_1
  MOV   [WTPMN_],AL

@D3_1:
  CMP   byte [EBX+BHCPMX_],AL
  JGE   @D3_1_4
  SUB   AL, byte [EBX+BHCPMX_]
  SUB   [WTPMN_],AL                 { WTPMN=WTPMN-(WHCPMN-BHCPMX(I)) IF WHCPMN>BHCPMX(I) }

@D3_1_4:
  MOV   AL,[WTPMX_]
  CMP   [WHCPMX_],AL
  JLE   @D3_2
  MOV   [WHCPMX_],AL

@D3_2:
  MOV   AL,[WTPMN_]
  CMP   AL,0                        { MIN ? }
  JE    @D3_5
  CMP   byte [EBX+PTPMN_],AL        { PTPMN IS UPDATED ONLY WHEN }
  JGE   @D3_5                       {     GREATER THAN OLD PTPMN }
  MOV   byte [EBX+PTPMN_],AL

@D3_5:
  MOV   AL,[WTPMX_]
  CMP   AL, byte [EBX+PTPMN_]       { CHECK MIN>MAX ? }
  JGE   @D3_5_2
  CMP   byte [EBX+PTPMN_],AL        { PTPMN IS UPDATED ONLY WHEN }
  JGE   @D3_5_2                     {     GREATER THAN OLD PTPMN }
  MOV   byte [EBX+PTPMN_],AL

@D3_5_2:
  MOV   AL, byte [EBX+BTPMX_]
  CMP   AL, byte [EBX+PTPMN_]
  JGE   @D3_6_2
  CMP   byte [EBX+PTPMN_],AL        { PTPMN IS UPDATED ONLY WHEN }
  JGE   @D3_6_2                     {     GREATER THAN OLD PTPMN }
  MOV   byte [EBX+PTPMN_],AL

@D3_6_2:
  MOV   AL,[WHCPMN_]
  CMP   AL,0
  JE    @D3_7
  CMP   byte [EBX+BHCPMX_],AL
  JGE   @D3_6_4
  MOV   AL, byte [EBX+BHCPMX_]

@D3_6_4:
  CMP   byte [EBX+PHCPMN_],AL       { PHCPMN IS UPDATED ONLY WHEN }
  JGE   @D3_7                       {     GREATER THAN OLD PHCPMN }
  MOV   byte [EBX+PHCPMN_],AL

@D3_7:
  MOV   AL,[WHCPMX_]
  CMP   AL, byte [EBX+PHCPMN_]
  JGE   @D3_7_2
  CMP   byte [EBX+PHCPMN_],AL       { PHCPMN IS UPDATED WHEN }
  JGE   @D3_7_2                     {    GREATER THAN WHCPMX }
  MOV   byte [EBX+PHCPMN_],AL

@D3_7_2:
  CMP   [BHCPMXORG_],$FF            { BHCPMX IS UPDATED ? }
  JE    @D3_8
  CMP   AL,[BHCPMXORG_]
  JLE   @D3_7_3
  MOV   AL,[BHCPMXORG_]             { DO NOT EXCEED ORIGINAL BHCPMX }

@D3_7_3:
  CMP   byte [EBX+BHCPMX_],AL       { UPDATE BHCPMX BY ILLEGAL CONDITION }
  JGE   @D3_8
  MOV   byte [EBX+BHCPMX_],AL

@D3_8:
  MOV   AL, byte [EBX+BHCPMX_]
  CMP   AL, byte [EBX+PHCPMN_]
  JGE   @D3_8_2
  CMP   byte [EBX+PHCPMN_],AL
  JGE   @D3_8_2
  MOV   byte [EBX+PHCPMN_],AL

@D3_8_2:
  CMP   [NOPBID_],0
  JNE   @D3_9
  CMP   [LEVEL_],1
  JNE   @D3_9
  CMP   [SUIT_],4                   { OPENING ONE IN A SUIT BID ? }
  JGE   @D3_9
  CMP   byte [EBX+PHCPMN_],10
  JGE   @D3_9
  MOV   byte [EBX+PHCPMN_],10       { PHCPMN(NSIDE)=10 IF PHCPMN(NSIDE)<10 }

 {******   LOOP C   SI = 3, 2, 1, 0  (SUIT NO.) ******************** }

@D3_9:
  MOV   SI,3

@D3_A:
  MOV   AL, byte [ESI+WSUITMN_]
  MOV   AH, byte [ESI+WSUITMX_]
  SHL   SI,2
  CMP   AL,0
  JE    @D3_B
  MOV   byte [EBX+ESI+PSUITMN_],AL

@D3_B:
  CMP   AH,$D
  JE    @D3_C
  MOV   byte [EBX+ESI+PSUITMX_],AH

@D3_C:
  MOV   AL, byte [EBX+ESI+PSUITMX_]
  CMP   AL, byte [EBX+ESI+PSUITMN_]
  JGE   @D3_E
  ADD   AL, byte [EBX+ESI+PSUITMN_]
  SHR   AL,1
  MOV   byte [EBX+ESI+PSUITMX_],AL
  MOV   byte [EBX+ESI+PSUITMN_],AL

@D3_E:
  SHR   SI,2
  DEC   SI
  JNS   @D3_A

 {*****    END OF LOOP C   ***************************** }

 {         EVALUATE DP FROM SUIT LENGTH AND UPDATE BTPMN, PTMMIN }

@D4:                                { /***** CHECK DP FROM LONG SUIT *****/ }
  XOR   DX,DX                       { DL: 0=NO 5-CARD OR LONGER SUIT }
  XOR   BX,BX                       {     1=EXIST 5-CARD OR LONGER SUIT }
  MOV   BL,[NSIDE_]                 { BX: SIDE NO. }
  MOV   SI,3
  XOR   AH,AH                       { AH:DP }

 {******   LOOP D   SI = 3, 2, 1, 0  (SUIT NO.) ******************** }

@D4_A:
  SHL   SI,2
  MOV   AL, byte [EBX+ESI+BSUITMN_]
  SUB   AL, byte [EBX+ESI+DFITFLG_]
  CMP   AL,8
  JGE   @D4_D0                      { 8-CARD OR LONGER }
  CMP   AL,4
  JL    @D4_C
  ADD   AH,AL                       { 4 TO 7-CARD }
  CMP   AL,4
  JE    @D4_C
  MOV   DL,1                        { 5-CARD OR LONGER }

@D4_C:
  SHR   SI,2
  DEC   SI
  JNS   @D4_A
  JMP   @D4_D

 {*****    END OF LOOP D   ***************************** }

@D4_D0:
  MOV   AH,5                        { DP=5  IF 8-CARD OR LONGER }
  JMP   @D4_J

@D4_D:
  CMP   AH,7
  JNE   @D4_E
  MOV   AH,3                        { DP=3  IF 7-CARD }
  JMP   @D4_J

@D4_E:
  CMP   AH,6
  JNE   @D4_F
  MOV   AH,2                        { DP=2  IF 6-CARD }
  JMP   @D4_J

@D4_F:
  CMP   AH,9
  JNE   @D4_G
  MOV   AH,2                        { DP=2  IF 5-4 }
  JMP   @D4_J

@D4_G:
  CMP   AH,10
  JNE   @D4_H
  MOV   AH,4                        { DP=4  IF 5-5 OR 6-4 }
  JMP   @D4_J

@D4_H:
  CMP   AH,11
  JL    @D4_I
  MOV   AH,5                        { DP=5  IF 6-5 OR 7-4 }
  CMP   DL,1
  JE    @D4_J
  MOV   AH,3                        { DP=3  IF 4441 }
  JMP   @D4_J

@D4_I:
  XOR   AH,AH                       { DP=0  BALANCED HAND }

@D4_J:                              { /***** CHECK DP FROM SHORT SUIT *****/ }
  XOR   BX,BX
  MOV   BL,[NSIDE_]                 { BX: SIDE NO. }
  MOV   SI,3
  XOR   CL,CL                       { CL: NUMBER OF DOUBLETON }
  XOR   DX,DX                       { DL: NUMBER OF SINGLETON }
                                    { DH: NUMBER OF VOID }

 {******   LOOP E   SI = 3, 2, 1, 0  (SUIT NO.) ******************** }

@D4_J_2:
  SHL   SI,2
  CMP   byte [EBX+ESI+BSUITMX_],1
  JL    @D4_J_3
  JE    @D4_J_4
  CMP   byte [EBX+ESI+BSUITMX_],2
  JG    @D4_J_6
  INC   CL
  JMP   @D4_J_6

@D4_J_3:
  INC   DH
  JMP   @D4_J_6

@D4_J_4:
  INC   DL
  JMP   @D4_J_6

@D4_J_6:
  SHR   SI,2
  DEC   SI
  JNS   @D4_J_2

 {*****    END OF LOOP E   ***************************** }

  CMP   DH,1
  JGE   @D4_J_8
  CMP   DL,1
  JG    @D4_J_8
  JL    @D4_J_7
  CMP   CL,1
  JG    @D4_J_8
  JE    @D4_J_9
  JMP   @D4_J_10

@D4_J_7:
  CMP   CL,2
  JG    @D4_J_10
  JE    @D4_J_11
  JMP   @D4_J_12

@D4_J_8:
  MOV   AL,5                        { DP=5 IF VOID OR 2 SINGLETON OR SINGLETON+2 DOUBLETON }
  JMP   @D4_J_14

@D4_J_9:
  MOV   AL,4                        { DP=4 IF SINGLETON+DOUBLETON }
  JMP   @D4_J_14

@D4_J_10:
  MOV   AL,3                        { DP=3 IF SINGLETON OR 3 DOUBLETON }
  JMP   @D4_J_14

@D4_J_11:
  MOV   AL,2                        { DP=2 IF 2 DOUBLETON }
  JMP   @D4_J_14

@D4_J_12:
  MOV   AL,0                        { DP=0 OTHERWISE }

@D4_J_14:
  CMP   AH,AL                       { CHOOSE LARGER DP }
  JG    @D4_K
  MOV   AH,AL

@D4_K:
  CMP   byte [EBX+BDPMN_],AH
  JGE   @D4_K_2
  MOV   byte [EBX+BDPMN_],AH

@D4_K_2:
  MOV   AH, byte [EBX+BDPMN_]
  DEC   AH                          { DP=max(BDPMN(I)-1,0) }
  JS    @D4_N
  MOV   AL, byte [EBX+PHCPMN_]
  CMP   AL,0
  JE    @D4_M
  ADD   AL,AH
  CMP   byte [EBX+BHCPMN_],AL
  JLE   @D4_L
  MOV   AL, byte [EBX+BHCPMN_]

@D4_L:
  CMP   byte [EBX+BTPMN_],AL
  JGE   @D4_M
  MOV   byte [EBX+BTPMN_],AL
  CMP   byte [EBX+BTPMX_],AL
  JGE   @D4_M
  MOV   byte [EBX+BTPMX_],AL

@D4_M:
  MOV   AL, byte [EBX+PHCPMN_]
  CMP   AL,0
  JE    @D4_N
  ADD   AL,AH
  CMP   byte [EBX+PTPMN_],AL
  JGE   @D4_N
  MOV   byte [EBX+PTPMN_],AL

@D4_N:
  MOV   AL, byte [EBX+BDPMX_]
  CMP   AL,7
  JGE   @D4_P
  ADD   AL, byte [EBX+BHCPMX_]
  INC   AL
  CMP   AL, byte [EBX+BTPMX_]
  JGE   @D4_P
  MOV   byte [EBX+BTPMX_],AL

@D4_P:
  MOV   AL, byte [EBX+BTPMN_]
  CMP   AL, byte [EBX+BTPMX_]
  JLE   @D4_P2
  MOV   byte [EBX+BTPMX_],AL

@D4_P2:
  MOV   AL, byte [EBX+BTPMX_]
  CMP   AL, byte [EBX+PTPMN_]
  JGE   @D4_Q
  MOV   byte [EBX+PTPMN_],AL

 {         REDUCE PTPMN IF PERSON PLAYER RAISE COMPETITIVELY. }

@D4_Q:
  XOR   BX,BX
  MOV   BL,[NBID_]
  DEC   BL
  JS    @D4_Q6
  CMP   byte [EBX+BIDSEQ2_],7       { BIDSEQ2(NBID-1)=PASS ? }
  JNE   @D4_Q1
  SUB   BL,2
  JS    @D4_Q6
  CMP   byte [EBX+BIDSEQ2_],7       { BIDSEQ2(NBID-3)=PASS ? }
  JE    @D4_Q6

@D4_Q1:
  MOV   BL,[NSIDE_]
  CMP   byte [EBX+PERSON_],1        { PERSON PLAYER'S BID ? }
  JNE   @D4_Q6
  MOV   BL,[SUIT_]
  CMP   BL,4                        { SUIT BID ? }
  JGE   @D4_Q6
  SHL   BX,2
  ADD   BL,[NSIDE_]
  XOR   BX,1
  CMP   byte [EBX+BSUITMN_],4       { BSUITMN(PSIDE,SUIT)>=4 ? }
  JL    @D4_Q6
  MOV   BL,[NSIDE_]
  SUB   byte [EBX+PTPMN_],4         { PTPMN(NSIDE)=PTPMN(NSIDE)-4 }
  JNS   @D4_Q2
  MOV   byte [EBX+PTPMN_],0

@D4_Q2:
  MOV   AL,[PTPMNORG_]
  CMP   byte [EBX+PTPMN_],AL        { PTPMN(NSIDE)=PTPMNORG IF PTPMN(NSIDE)<PTPMNORG  }
  JGE   @D4_Q4
  MOV   byte [EBX+PTPMN_],AL

@D4_Q4:
  MOV   AL, byte [EBX+PHCPMN_]      { PTPMN(NSIDE)=PHCPMN(NSIDE) IF PTPMN(NSIDE)<PHCPMN(NSIDE) }
  CMP   byte [EBX+PTPMN_],AL
  JGE   @D4_Q6
  MOV   byte [EBX+PTPMN_],AL

 {         SET LSUITNEW (LAST BID SUIT IS NEW) }

@D4_Q6:
  MOV   [LSUITNEW_],0               { LAST BID IS NOT A NEW SUIT BID }
  CMP   [SUIT_],5                   { PASS, DOUBLE, OR REDOUBLE ? }
  JGE   @D4_R
  XOR   BX,BX
  MOV   CL,3                        { CL: SUIT NO. }

@D4_Q7:
  MOV   BL,CL
  SHL   BX,2
  ADD   BL,[NSIDE_]
  CMP   byte [EBX+BSUITMN_],4
  JL    @D4_Q10
  CMP   byte [EBX+BSUITMNORG_],3
  JGE   @D4_Q10
  XOR   BX,1
  CMP   byte [EBX+BSUITMNORG_],3
  JGE   @D4_Q10
  MOV   [LSUITNEW_],1               { LAST BID IS NEW SUIT BID }
  JMP   @D4_R

@D4_Q10:
  DEC   CL
  JNS   @D4_Q7

 {         UPDATE HAND CONDITION TABLE (Oxxxx FOR PERSON PLAYER'S PLAY). }

@D4_R:
  CMP   [NOPBID_],7                 { SECOND BID AFTER OPENING ? }
  JLE   @D4_R4
 {                                   '3 LEVEL OR LOWER BID (INCLUDING PASS AND DOUBLE)? }

  CMP   [SUIT_],6                   { REDOUBLE ? }
  JE    @D4_R3_6
  CMP   [SUIT_],5                   { PASS OR DOUBLE ? }
  JGE   @D4_R3_2
 {                                   / SUIT BID / }
  CMP   [LEVEL_],3                  { 3 LEVEL OR LOWER ? }
  JG    @D4_R3_6
  JMP   @D4_R4
 {                                   / PASS OR DOUBLE / }
@D4_R3_2:
  XOR   BX,BX
  MOV   BL,[NBID_]
  CMP   byte [EBX+BIDSEQ2_-1],4     { SUIT OR NT BID ? }
  JG    @D4_R3_3
  CMP   byte [EBX+BIDSEQ3_-1],3     { 3 LEVEL OR LOWER ? }
  JG    @D4_R3_6
  JMP   @D4_R4

@D4_R3_3:
  CMP   byte [EBX+BIDSEQ2_-2],4     { SUIT OR NT BID ? }
  JG    @D4_R3_4
  CMP   byte [EBX+BIDSEQ3_-2],3     { 3 LEVEL OR LOWER ? }
  JG    @D4_R3_6
  JMP   @D4_R4

@D4_R3_4:
  CMP   byte [EBX+BIDSEQ2_-3],4     { SUIT OR NT BID ? }
  JG    @D4_R3_6
  CMP   byte [EBX+BIDSEQ3_-3],3     { 3 LEVEL OR LOWER ? }
  JG    @D4_R3_6
  JMP   @D4_R4

@D4_R3_6:
  JMP   @D5

 {         UPDATE HAND CONDITION TABLE (Oxxxx). }

@D4_R4:
  XOR   BX,BX
  MOV   BL,[NSIDE_]
  MOV   AL, byte [EBX+PSUITMN_]     { OSUITMN(NSIDE,*)=PSUITMN(NSIDE,*) }
  MOV   byte [EBX+OSUITMN_],AL
  MOV   AL, byte [EBX+PSUITMN_+4]
  MOV   byte [EBX+OSUITMN_+4],AL
  MOV   AL, byte [EBX+PSUITMN_+8]
  MOV   byte [EBX+OSUITMN_+8],AL
  MOV   AL, byte [EBX+PSUITMN_+12]  { }
  MOV   byte [EBX+OSUITMN_+12],AL
  MOV   AL, byte [EBX+PSUITMX_]     { OSUITMX(NSIDE,*)=PSUITMX(NSIDE,*) }
  MOV   byte [EBX+OSUITMX_],AL
  MOV   AL, byte [EBX+PSUITMX_+4]
  MOV   byte [EBX+OSUITMX_+4],AL
  MOV   AL, byte [EBX+PSUITMX_+8]
  MOV   byte [EBX+OSUITMX_+8],AL
  MOV   AL, byte [EBX+PSUITMX_+12]  { }
  MOV   byte [EBX+OSUITMX_+12],AL

  CMP   [NOPBID_],8                 { NOPBID>=8 ? }
  JGE   @D4_R4_2
  CMP   [NOPBID_],3                 { NOPBID=<3 ? }
  JLE   @D4_R4_4
  CMP   [OVSIDE_],4                 { 8>NOPBID>=4 AND OVERCALLED ? }
  JE    @D4_R4_4

@D4_R4_2:
  XOR   BX,BX
  MOV   BL,[NSIDE_]
  SHR   BX,1                        { BX: I }
  CMP   byte [EBX+ST2_],1           { ST2(I)=1 (FORCING)? }
  JE    @D4_R5
  CMP   byte [EBX+ST2_],2           { ST2(I)=2 (GAME FORCING)? }
  JE    @D4_R5
  CMP   [LSUITNEW_],1               { NON-FORCING NEW SUIT BID ? }
  JE    @D4_R5_6

@D4_R4_4:
  MOV   BL,[NSIDE_]
  MOV   AL, byte [EBX+PHCPMN_]      { OHCPMN(NSIDE)=PHCPMN(NSIDE) }
  MOV   byte [EBX+OHCPMN_],AL
  MOV   AL, byte [EBX+PTPMN_]       { OTPMN(NSIDE)=PTPMN(NSIDE) }
  MOV   byte [EBX+OTPMN_],AL
  MOV   AL, byte [EBX+BHCPMX_]      { OHCPMX(NSIDE)=BHCPMX(NSIDE) }
  MOV   byte [EBX+OHCPMX_],AL
  MOV   AL, byte [EBX+BTPMX_]       { OTPMX(NSIDE)=BTPMX(NSIDE) }
  MOV   byte [EBX+OTPMX_],AL
  JMP   @D4_R6

@D4_R5:                             { /FORCING/ }
  MOV   BL,[NSIDE_]
  MOV   AL, byte [EBX+BHCPMX_]      { OHCPMX(NSIDE)=BHCPMX(NSIDE) }
  MOV   byte [EBX+OHCPMX_],AL
  MOV   AL, byte [EBX+BTPMX_]       { OTPMX(NSIDE)=BTPMX(NSIDE) }
  MOV   byte [EBX+OTPMX_],AL

  MOV   AL, byte [EBX+BHCPMN_]      { OHCPMN(NSIDE)=max(min(BHCPMN(NSIDE)-2, PHCPMN(NSIDE)), OHCPMN(NSIDE)) }
  SUB   AL,2
  JS    @D4_R5_1
  CMP   AL, byte [EBX+PHCPMN_]
  JLE   @D4_R5_2

@D4_R5_1:
  MOV   AL, byte [EBX+PHCPMN_]

@D4_R5_2:
  CMP   AL, byte [EBX+OHCPMN_]
  JLE   @D4_R5_3
  MOV   byte [EBX+OHCPMN_],AL

@D4_R5_3:
  MOV   AL, byte [EBX+BTPMN_]       { OTPMN(NSIDE)=max(min(BTPMN(NSIDE)-2, PTPMN(NSIDE)), OTPMN(NSIDE)) }
  SUB   AL,2
  JS    @D4_R5_4
  CMP   AL, byte [EBX+PTPMN_]
  JLE   @D4_R5_5

@D4_R5_4:
  MOV   AL, byte [EBX+PTPMN_]

@D4_R5_5:
  CMP   AL, byte [EBX+OTPMN_]
  JLE   @D4_R6
  MOV   byte [EBX+OTPMN_],AL
  JMP   @D4_R6

@D4_R5_6:                           { /NON-FORCING NEW SUIT/ }
  MOV   BL,[NSIDE_]
  MOV   AL, byte [EBX+PHCPMN_]      { OHCPMN(NSIDE)=PHCPMN(NSIDE) }
  MOV   byte [EBX+OHCPMN_],AL
  MOV   AL, byte [EBX+PTPMN_]       { OTPMN(NSIDE)=PTPMN(NSIDE) }
  MOV   byte [EBX+OTPMN_],AL

  MOV   AL, byte [EBX+BHCPMX_]      { OHCPMX(NSIDE)=min(BHCPMX(NSIDE)+2, OHCPMX(NSIDE)) }
  ADD   AL,2
  CMP   AL,40
  JLE   @D4_R5_7
  MOV   AL,40

@D4_R5_7:
  CMP   AL, byte [EBX+OHCPMX_]
  JGE   @D4_R5_8
  MOV   byte [EBX+OHCPMX_],AL

  CMP   byte [EBX+PERSON_],1        { WIDEN BHCPMX OF PERSON PLAYER BECAUSE }
  JNE   @D4_R5_8                    { NON NEW SUIT BID AFTER NON-FORCING NEW SUIT BID }
  MOV   byte [EBX+BHCPMX_],AL       { MAY UPDATE OHCPMAX BY 2-POINT LESS BHCPMX VALUE }

@D4_R5_8:
  MOV   AL, byte [EBX+BTPMX_]       { OTPMX(NSIDE)=mix(BTPMX(NSIDE)+2, OTPMX(NSIDE)) }
  ADD   AL,2
  CMP   AL,40
  JLE   @D4_R5_9
  MOV   AL,40

@D4_R5_9:
  CMP   AL, byte [EBX+OTPMX_]
  JGE   @D4_R6
  MOV   byte [EBX+OTPMX_],AL

  CMP   byte [EBX+PERSON_],1        { WIDEN BTPMX OF PERSON PLAYER BECAUSE }
  JNE   @D4_R6                      { NON NEW SUIT BID AFTER NON-FORCING NEW SUIT BID }
  MOV   byte [EBX+BTPMX_],AL        { MAY UPDATE OTPMAX BY 2-POINT LESS BTPMX VALUE }

 {         UPDATE HAND CONDITION TABLE (Qxxxx FOR OPEN AND OVERCALL). }

@D4_R6:
  CMP   [CURLEN_],0                 { BIDDING TABLE BID ? }
  JE    @D5
  CMP   [NOPBID_],4                 { OPENER'S REBID OR EARLIER BIDS ? }
  JL    @D4_R6_2
  JG    @D5
                                    { WHEN OPENER'S REBID, NON-COMPETITIVE ONLY }
  XOR   BX,BX
  MOV   BL,[NBID_]
  DEC   BX
  CMP   byte [EBX+BIDSEQ2_],7       { RIGHT OPPONENT PASS ? }
  JNE   @D5
  SUB   BX,2
  CMP   byte [EBX+BIDSEQ2_],7       { LEFT OPPONENT PASS ? }
  JNE   @D5

@D4_R6_2:
  XOR   BX,BX
  MOV   BL,[NSIDE_]
  MOV   AL, byte [EBX+PSUITMN_]     { QSUITMN(NSIDE,*)=PSUITMN(NSIDE,*) }
  MOV   byte [EBX+QSUITMN_],AL
  MOV   AL, byte [EBX+PSUITMN_+4]
  MOV   byte [EBX+QSUITMN_+4],AL
  MOV   AL, byte [EBX+PSUITMN_+8]
  MOV   byte [EBX+QSUITMN_+8],AL
  MOV   AL, byte [EBX+PSUITMN_+12]
  MOV   byte [EBX+QSUITMN_+12],AL
  MOV   AL, byte [EBX+PSUITMX_]     { QSUITMX(NSIDE,*)=PSUITMX(NSIDE,*) }
  MOV   byte [EBX+QSUITMX_],AL
  MOV   AL, byte [EBX+PSUITMX_+4]
  MOV   byte [EBX+QSUITMX_+4],AL
  MOV   AL, byte [EBX+PSUITMX_+8]
  MOV   byte [EBX+QSUITMX_+8],AL
  MOV   AL, byte [EBX+PSUITMX_+12]
  MOV   byte [EBX+QSUITMX_+12],AL

  CMP   [NOPBID_],1                 { OPEN OR OVERCALL ? }
  JG    @D4_R7
  MOV   AL, byte [EBX+PHCPMN_]      { QHCPMN(NSIDE)=PHCPMN(NSIDE) }
  MOV   byte [EBX+QHCPMN_],AL
  MOV   AL, byte [EBX+BHCPMX_]      { QHCPMX(NSIDE)=BHCPMX(NSIDE) }
  MOV   byte [EBX+QHCPMX_],AL
  JMP   @D5

@D4_R7:
  CMP   [NOPBID_],2                 { RESPONSES TO OPENING BIDS ? }
  JNE   @D4_R7_2
  XOR   BX,BX
  MOV   BL,[NBID_]
  DEC   BX
  CMP   byte [EBX+BIDSEQ2_],7       { RIGHT OPPONENT PASS ? }
  JNE   @D5
  DEC   BX
  JMP   @D4_R7_4

@D4_R7_2:
  CMP   [NOPBID_],3                 { REOPENING BIDS ? }
  JNE   @D5
  XOR   BX,BX
  MOV   BL,[NBID_]
  DEC   BX
  CMP   byte [EBX+BIDSEQ2_],7       { RIGHT OPPONENT PASS ? }
  JNE   @D5
  DEC   BX
  CMP   byte [EBX+BIDSEQ2_],7       { PARTNER PASS ? }
  JNE   @D5
  DEC   BX

@D4_R7_4:
  CMP   byte [EBX+BIDSEQ3_],1       { OPENING BID IS 1-LEVEL (1C,1D,1H,1S,1NT)? }
  JNE   @D5
  MOV   BL,[NSIDE_]
  MOV   AL, byte [EBX+BHCPMN_]      { QHCPMN(NSIDE)=min(BHCPMN(NSIDE)-1,  }
  CMP   AL,0                        {                      PHCPMN(NSIDE)) }
  JE    @D4_R9
  DEC   AL
  CMP   AL, byte [EBX+PHCPMN_]
  JLE   @D4_R8
  MOV   AL, byte [EBX+PHCPMN_]

@D4_R8:
  MOV   byte [EBX+QHCPMN_],AL

@D4_R9:
  MOV   AL, byte [EBX+BHCPMX_]      { QHCPMX(NSIDE)=min(BHCPMX(NSIDE)+1, }
  CMP   AL,$28                      {               QHCPMX(NSIDE))       }
  JE    @D5
  INC   AL
  CMP   byte [EBX+QHCPMX_],AL
  JLE   @D5
  MOV   byte [EBX+QHCPMX_],AL

 {============================================================= }

@D5:
  XOR   BX,BX
  MOV   BL,[NBID_]
  INC   BL
  MOV   [NBID_],BL
  MOV   AL,[NSIDE_]
  MOV   byte [EBX+BIDSEQ1_-1],AL
  MOV   AL,[SUIT_]
  MOV   byte [EBX+BIDSEQ2_-1],AL
  MOV   AL,[LEVEL_]
  MOV   byte [EBX+BIDSEQ3_-1],AL
  MOV   BL,[NSIDE_]
  MOV   AL, byte [EBX+NXTSIDE_]
  MOV   [NSIDE_],AL

  MOV   BL,[NBID_]
  XOR   CL,CL                       { CL: NUMBER OF PASS. }

@D5_1:
  DEC   BL
  JS    @D6
  CMP   byte [EBX+BIDSEQ2_],7       { PASS ? }
  JNE   @D5_3
  INC   CL
  CMP   CL,4                        { PASS OUT ? }
  JE    @D5_2
  JMP   @D5_1

@D5_2:
  MOV   [DECLS_],5                  { DECLS=5 }
  JMP   @RET

@D5_3:
  CMP   CL,3                        { CONTRACT WAS SET ? }
  JE    @D7

@D6:
  MOV   [DECLS_],4                  { DECLS=4 }
  JMP   @RET

 {                                  / SET CONTRACT / }
@D7:
  XOR   BX,BX
  MOV   BL,[NBID_]
  MOV   byte [CNTRCT_+2],0          { NON DOUBLED. }

@D8:
  DEC   BX
  JS    @D5_2                       { PROGRAM ERROR. }
  CMP   byte [EBX+BIDSEQ2_],7       { PASS ? }
  JE    @D8
  CMP   byte [EBX+BIDSEQ2_],6       { REDOUBLE ? }
  JNE   @D9
  MOV   byte [CNTRCT_+2],2
  JMP   @D8

@D9:
  CMP   byte [EBX+BIDSEQ2_],5       { DOUBLED ? }
  JNE   @D11
  CMP   byte [CNTRCT_+2],2
  JE    @D8
  MOV   byte [CNTRCT_+2],1
  JMP   @D8

@D11:
  MOV   AL, byte [EBX+BIDSEQ2_]
  MOV   byte [CNTRCT_],AL
  MOV   AL, byte [EBX+BIDSEQ3_]
  MOV   byte [CNTRCT_+1],AL
  MOV   DL, byte [EBX+BIDSEQ1_]
  SHR   DL,1                        { DL: DECLARER SIDE. 0=NS, 1=EW }

 {                                  / SET DECLARER / }
  XOR   BX,BX
  MOV   AL, byte [CNTRCT_]          { AL: SUIT NO. }

@D12:
  CMP   byte [EBX+BIDSEQ2_],AL
  JE    @D12_1
  INC   BX
  JMP   @D12

@D12_1:
  MOV   DH, byte [EBX+BIDSEQ1_]
  SHR   DH,1
  CMP   DL,DH
  JE    @D13
  INC   BX
  JMP   @D12

@D13:
  MOV   AL, byte [EBX+BIDSEQ1_]
  MOV   [DECLS_],AL

  MOV   BX,3

@D13_3:
  CMP   byte [EBX+PERSON_],1
  JE    @D13_3_2
  JMP   @D13_5

@D13_3_2:
  MOV   AL, byte [EBX+OSUITMN_]     { PSUITMN(SIDE,*)=max(OSUITMN(SIDE,*),PSUITMN(SIDE,*)-1) }
  MOV   AH, byte [EBX+PSUITMN_]
  DEC   AH
  CMP   AL,AH
  JGE   @D13_3_3
  MOV   AL,AH

@D13_3_3:
  MOV   byte [EBX+PSUITMN_],AL
  MOV   AL, byte [EBX+OSUITMN_+4]
  MOV   AH, byte [EBX+PSUITMN_+4]
  DEC   AH
  CMP   AL,AH
  JGE   @D13_3_4
  MOV   AL,AH

@D13_3_4:
  MOV   byte [EBX+PSUITMN_+4],AL
  MOV   AL, byte [EBX+OSUITMN_+8]
  MOV   AH, byte [EBX+PSUITMN_+8]
  DEC   AH
  CMP   AL,AH
  JGE   @D13_3_5
  MOV   AL,AH

@D13_3_5:
  MOV   byte [EBX+PSUITMN_+8],AL
  MOV   AL, byte [EBX+OSUITMN_+12]
  MOV   AH, byte [EBX+PSUITMN_+12]
  DEC   AH
  CMP   AL,AH
  JGE   @D13_3_6
  MOV   AL,AH

@D13_3_6:
  MOV   byte [EBX+PSUITMN_+12],AL
  MOV   AL, byte [EBX+OSUITMX_]     { PSUITMX(SIDE,*)=OSUITMX(SIDE,*) }
  MOV   byte [EBX+PSUITMX_],AL
  MOV   AL, byte [EBX+OSUITMX_+4]
  MOV   byte [EBX+PSUITMX_+4],AL
  MOV   AL, byte [EBX+OSUITMX_+8]
  MOV   byte [EBX+PSUITMX_+8],AL
  MOV   AL, byte [EBX+OSUITMX_+12]
  MOV   byte [EBX+PSUITMX_+12],AL
  MOV   AL, byte [EBX+OHCPMN_]      { PHCPMN(SIDE)=OHCPMN(SIDE) }
  MOV   byte [EBX+PHCPMN_],AL
  MOV   AL, byte [EBX+OHCPMX_]      { BHCPMX(SIDE)=OHCPMX(SIDE) }
  MOV   byte [EBX+BHCPMX_],AL
  MOV   AL, byte [EBX+OTPMN_]       { PTPMN(SIDE)=OTPMN(SIDE) }
  MOV   byte [EBX+PTPMN_],AL
  MOV   AL, byte [EBX+OTPMX_]       { BTPMX(SIDE)=OTPMX(SIDE) }
  MOV   byte [EBX+BTPMX_],AL

  MOV   AL,[DECLS_]
  CMP   BL,AL                       { DECLARER? }
  JE    @D13_4
  XOR   AL,1
  CMP   BL,AL                       { DUMMY? }
  JNE   @D13_5

@D13_4:
  CMP   byte [CNTRCT_],3            { TRUMP CPNTRACT ? }
  JG    @D13_5
  CMP   byte [CNTRCT_+1],4          { 4 LEVEL OR HIGHER? }
  JL    @D13_5
  XOR   AX,AX
  MOV   AL, byte [CNTRCT_]
  SHL   AX,2
  MOV   SI,AX
  CMP   byte [ESI+EBX+PSUITMN_],0   { PSUITMN(SIDE,TRUMP)=0? }
  JNE   @D13_5
  XOR   BX,1
  MOV   AL, byte [ESI+EBX+PSUITMN_] { AL:PARTNER'S LENGTH }
  XOR   BX,1
  CMP   AL,0                        { PSUITMN(BOTH SIDE,TRUMP)=0? }
  JNE   @D13_4_1
  MOV   AH,4
  JMP   @D13_4_2

@D13_4_1:
  CMP   AL,6
  JGE   @D13_5
  MOV   AH,8
  SUB   AH,AL

@D13_4_2:
  CMP   AH, byte [ESI+EBX+PSUITMX_]
  JLE   @D13_4_3
  MOV   AH, byte [ESI+EBX+PSUITMX_]

@D13_4_3:
  MOV   byte [ESI+EBX+PSUITMN_],AH  { PSUITMN(SIDE,TRUMP)= }
 {                                        min(8-PSUIT(PARTNER,TRUMP),PSUITMX(SIDE,TRUMP)) }
 {                                                              }
@D13_5:
  DEC   BX
  JS    @D13_5_2
  JMP   @D13_3

 {                                  / SET PARAMETERS TO BASIC / }
@D13_5_2:
  CMP   byte [CNTRCT_+2],2          { REDOUBLE ? }
  JNE   @D14
  MOV   CX,$5858
  JMP   @D17

@D14:
  CMP   byte [CNTRCT_+2],1          { DOUBLE ? }
  JNE   @D15
  MOV   CX,$2058
  JMP   @D17

@D15:
  MOV   CX,$2020

@D17:
  XOR   BX,BX
  MOV   BL, byte [CNTRCT_]          { BX: TRUMP SUIT NO. }
  MOV   DH, byte [EBX+BIDMK_]
  MOV   BL, byte [CNTRCT_+1]        { BX: CONTRACT LEVEL. }
  MOV   DL, byte [EBX+LEVMK_-1]

  MOV   word [CNTRCTS_+1],DX        { SET LOWER 2 BYTES OF BID$ }
  MOV   word [CNTRCTS_+3],CX        { SET UPPER 2 BYTES OF BID$ }
  JMP   @RET

 {*******< BTSEARCH >********************************************* }

 {         SEARCH BIDDING TABLE }

 {         ALL REGISTER ARE NOT SAVED. }

 {         OUTPUT   AL:  0=TABLE IS FOUND }
 {                       1=TABLE IS NOT FOUND }

 {**************************************************************** }

@BTSEARCH:
  MOV   EBX,[NXTSEG_]
  MOV   SI,[NXTADR_]

@BT6:
  MOV   AL, byte [EBX+ESI+1]
  MOV   AH,AL
  SHR   AL,2
  AND   AL,7                        { AL: LEVEL }
  SHR   AH,5                        { AH: SUIT }
  CMP   AH,[SUIT_]
  JNE   @BT7
  CMP   AH,5                        { DOUBLE, REDOUBLE, PASS ? }
  JGE   @BT9
  CMP   AL,[LEVEL_]
  JNE   @BT7
  JMP   @BT9

@BT7:
  MOV   CH, byte [EBX+ESI+6]
  ADD   SI,20
  AND   CH,1                        { EOB ? }
  JZ    @BT6
 {                                  / BIDDING TABLE NOT FOUND / }
  MOV   AL,1
  XOR   EBX,EBX
  RET
 {                                  / BIDDING TABLE WAS FOUND / }

@BT9:
  MOV   [CURADR_],SI
  MOV   [CURSEG_],EBX
  MOV   AL, byte [EBX+ESI+7]        { ALT }
  XOR   AH,AH
  MOV   [ALT_],AX                   { SET ALT }
  MOV   AL, byte [EBX+ESI+1]
  MOV   AH,AL
  SHR   AH,2                        { AH: LEVEL & SUIT }

  MOV   DI,SI
  MOV   CL,1                        { CL: NUMBER OF SAME BID }

@BT9_3:
  MOV   CH, byte [EBX+EDI+6]
  AND   CH,1                        { EOB ? }
  JNZ   @BT10                       { YES }
  ADD   DI,20
  MOV   AL, byte [EBX+EDI+1]
  SHR   AL,2
  CMP   AH,AL                       { SAME BID ? }
  JNE   @BT10
  INC   CL
  JMP   @BT9_3

@BT10:
  MOV   [CURLEN_],CL
 {                                  UPDATE  EOT, NXTADR, NXTSEG, NXTSGN }
  XOR   AX,AX
  MOV   AL,[NSIDE_]
  SHR   AX,1
  MOV   DI,AX                       { DI: I }
  MOV   AX, word [EBX+ESI+4]
  SHR   AH,2
  AND   AH,3
  MOV   [EOT_],AH

  MOV   AX, word [EBX+ESI+18]
  AND   AX,$7FF
  MOV   CX,AX
  SHL   AX,3
  ADD   AX,CX
  ADD   AX,CX
  SHL   AX,1                        { AX: 20*NXTADR }
  MOV   [NXTADR_],AX
  MOV   AL, byte [EBX+ESI+17]
  SHR   AL,2
  MOV   [NXTSGN_],AL

  MOV   EAX,[SEGBID_]
  MOV   [NXTSEG_],EAX               { SEGMENT ADDRESS IS SAME EVEN IF NXTSGN IS CHANGED. }

  MOV   AL, byte [EBX+ESI+6]
  SHR   AL,3                        { ST }
  AND   AL,3
  JNZ   @BT11
  CMP   byte [EDI+ST2_],2           { GAME FORCING ? }
  JE    @BT12

@BT11:
  MOV   byte [EDI+ST2_],AL          { ST2(I) }

@BT12:
  MOV   [ST_],AL
  MOV   AL, byte [EBX+ESI+6]
  SHR   AL,1                        { STP }
  AND   AL,1
  OR    byte [EDI+STP2_],AL         { STP2(I) }

  MOV   AL,0
  XOR   EBX,EBX
  RET

 {*******< OPSEARCH >********************************************* }

 {         SEARCH OPENING BID TABLE ADDRESS }

 {         ALL REGISTER ARE NOT SAVED. }

 {         INPUT    NXTSEG: SEGMENT ADDRESS OF BIDDING TABLE NO. 0 }
 {                  NXTADR: CURRENT ADDRESS }

 {         OUTPUT   AL:  0=OPENING BID TABLE IS FOUND }
 {                       1=OPENING BID TABLE IS NOT FOUND }
 {                  NXTADR: NEXT ADDRESS (IF AL=0) }

 {**************************************************************** }

@OPSEARCH:
  MOV   EBX,[NXTSEG_]
  MOV   SI,[NXTADR_]

@OPS6:
  MOV   AH, byte [EBX+ESI+1]
  SHR   AH,5                        { AH: SUIT }
  CMP   AH,7                        { PASS ?  }
  JE    @OPS9
  MOV   CH, byte [EBX+ESI+6]
  ADD   SI,20
  AND   CH,1                        { EOB ? }
  JZ    @OPS6
 {                                  / BIDDING TABLE NOT FOUND / }
  MOV   AL,1
  XOR   EBX,EBX
  RET
 {                                  / BIDDING TABLE WAS FOUND / }

@OPS9:
  MOV   AX, word [EBX+ESI+4]
  SHR   AH,2
  AND   AH,3                        { AH: EOT }
  CMP   AH,0
  JE    @OPS10
 {                                  / NEXT TABLE NOT EXIST / }
  MOV   AL,1
  XOR   EBX,EBX
  RET

 {                                  UPDATE  NXTADR }
@OPS10:
  MOV   AL, byte [EBX+ESI+17]
  SHR   AL,2
  CMP   AL,0                        { NXTSGN=0 ? }
  JE    @OPS11
 {                                  / NEXT TABLE NO. IS NOT 0 / }
  MOV   AL,1
  XOR   EBX,EBX
  RET

@OPS11:
  MOV   AX, word [EBX+ESI+18]
  AND   AX,$7FF
  MOV   CX,AX
  SHL   AX,3
  ADD   AX,CX
  ADD   AX,CX
  SHL   AX,1                        { AX: 20*NXTADR }
  MOV   [NXTADR_],AX
  MOV   AL,0
  XOR   EBX,EBX
  RET


 {*******< HCUPDATE >******************************************** }

 { FUNCTION: UPDATE HAND CONDITION TABLE. }

 {************************************************************** }

@HCUPDATE:
  MOV   [NEWSUIT_],0
  MOV   [REBID_],0
  MOV   [CUEBID_],0
  MOV   AL,[NSIDE_]
  XOR   AH,AH
  MOV   SI,AX                       { SI: NSIDE }
  XOR   AL,1
  MOV   DI,AX                       { DI: PSIDE }
  MOV   AL, byte [ESI+BTPMN_]
  MOV   [TPMNOLD_],AL               { TPMNOLD=BTPMN(NSIDE) }
  MOV   AL, byte [ESI+PTPMN_]
  MOV   [PTPMNOLD_],AL              { PTPMNOLD=PTPMN(NSIDE) }
  MOV   AL, byte [ESI+BHCPMN_]
  MOV   [HCPMNOLD_],AL              { HCPMNOLD=BHCPMN(NSIDE) }
  MOV   AL, byte [ESI+PHCPMN_]
  MOV   [PHCMNOLD_],AL              { PHCMNOLD=PHCPMN(NSIDE) }

  MOV   [JMPBID_],0                 { JMPBID=0 }
  MOV   [REVERSE_],0                { REVERSE=0 }
  MOV   [COMPBID_],0                { COMPBID=0 }
  MOV   [COMPBID2_],0               { COMPBID2=0 }
  MOV   [JMP5MINR_],0               { JMP5MINR=0 }
  MOV   [DRAISE_],0                 { DRAISE=0 }
  MOV   [PREFER_],0                 { PREFER=0 }
  MOV   [DBLSUIT_],4                { DBLSUIT=4 }
  MOV   [DBLEVEL_],0                { DBLEVEL=0 }
  MOV   [DBLBID_],0                 { DBLBID=0 }
  MOV   [PTDBLBID_],0               { PTDBLBID=0 }
  CMP   [SUIT_],5
  JL    @R4_0F
  JE    @R4_0A
  CMP   [SUIT_],7
  JE    @R4_0F
  JMP   @R4_1E
 {                                   /** DOUBLE CASE **/ }
@R4_0A:
  MOV   BL,[NBID_]
  XOR   BH,BH
  DEC   BX
  CMP   byte [EBX+BIDSEQ2_],4       { BID OF RIGHT OPPONENT ? }
  JLE   @R4_0C
  DEC   BX
  DEC   BX

@R4_0C:
  MOV   AL, byte [EBX+BIDSEQ2_]
  MOV   [DBLSUIT_],AL
  MOV   AL, byte [EBX+BIDSEQ3_]
  MOV   [DBLEVEL_],AL
  JMP   @R4_1E
 {                                   /** PASS, SUIT OR NT BID CASE **/ }
@R4_0F:
  MOV   [PARTNERBID_],0
  MOV   BL,[NBID_]
  XOR   BH,BH
  DEC   BX
  JS    @R4_1E
  CMP   byte [EBX+BIDSEQ2_],4       { BID OF RIGHT OPPONENT ? }
  JLE   @R4_0
  DEC   BX
  JS    @R4_1E
  CMP   byte [EBX+BIDSEQ2_],4       { BID OF PARTNER ? }
  JG    @R4_0G
  MOV   [PARTNERBID_],1
  JMP   @R4_1

@R4_0G:
  DEC   BX
  JS    @R4_1E
  CMP   byte [EBX+BIDSEQ2_],4       { BID OF LEFT OPPONENT ? }
  JLE   @R4_0
  DEC   BX
  JS    @R4_1E
  CMP   byte [EBX+BIDSEQ2_],4       { BID OF NSIDE ? }
  JLE   @R4_1
  DEC   BX
  JS    @R4_1E
  CMP   byte [EBX+BIDSEQ2_],4       { BID OF RIGHT OPPONENT ? }
  JLE   @R4_0
  DEC   BX
  JS    @R4_1E
  CMP   byte [EBX+BIDSEQ2_],4       { BID OF PARTNER ? }
  JLE   @R4_1
  JMP   @R4_1E                      { OTHER CASE. }

@R4_0:
  MOV   [COMPBID_],1
  MOV   [COMPBID2_],1

@R4_1:
  MOV   AL, byte [EBX+BIDSEQ2_]     { AL: LAST SUIT }
  MOV   AH, byte [EBX+BIDSEQ3_]     { AH: LAST LEVEL }
  CMP   AL,4
  JNE   @R4_1B
  CMP   [PARTNERBID_],1
  JNE   @R4_1B
  CMP   AH,3
  JNE   @R4_1B
  CMP   [LEVEL_],5
  JNE   @R4_1B
  CMP   [SUIT_],2
  JGE   @R4_1B
  CMP   [COMPBID_],0
  JNE   @R4_1B
  MOV   [JMP5MINR_],1                { JMP5MINR=1 IF 3NT->5MINOR }

@R4_1B:
  CMP   [PARTNERBID_],1
  JNE   @R4_1B_2
  CMP   AL,[SUIT_]
  JNE   @R4_1B_2
  MOV   [DRAISE_],1                  { DRAISE=1 IF DIRECT RAISE }

@R4_1B_2:
  CMP   [PARTNERBID_],1
  JNE   @R4_1B_6
  CMP   [SUIT_],AL
  JE    @R4_1B_6
  JL    @R4_1B_3
  CMP   [LEVEL_],AH                  { MINIMUM LEVEL BID ? }
  JNE   @R4_1B_6
  JMP   @R4_1B_4

@R4_1B_3:
  MOV   DL,[LEVEL_]
  DEC   DL
  CMP   AH,DL                        { MINIMUM LEVEL BID ? }
  JNE   @R4_1B_6

@R4_1B_4:
  XOR   BX,BX
  MOV   BL,[SUIT_]
  SHL   BX,2
  CMP   byte [EDI+EBX+BSUITMN_],3    { PARTNER'S REAL SUIT ? }
  JL    @R4_1B_6
  MOV   BL,AL
  SHL   BX,2
  CMP   byte [EDI+EBX+BSUITMN_],3    { PARTNER'S REAL SUIT ? }
  JL    @R4_1B_6
  MOV   [PREFER_],1                  { PREFER=1 IF SIMPLE PREFERENCE BID }

@R4_1B_6:                            { /CHECK REVERSE BID/ }
  XOR   BX,BX
  MOV   BL,[SUIT_]
  CMP   BL,AL                        { LOWER THAN LAST SUIT ? }
  JGE   @R4_1B_12
  SHL   BX,2
  CMP   byte [ESI+EBX+BSUITMN_],3    { NEW SUIT ? }
  JGE   @R4_1B_12
  CMP   byte [EDI+EBX+BSUITMN_],3
  JGE   @R4_1B_12
  SUB   BX,4
  JS    @R4_1B_12
  CMP   byte [ESI+EBX+BSUITMN_],3    { ALREADY BID SUIT BY NSIDE ? }
  JL    @R4_1B_7
  JMP   @R4_1B_10

@R4_1B_7:
  SUB   BX,4
  JS    @R4_1B_12
  CMP   byte [ESI+EBX+BSUITMN_],3    { ALREADY BID SUIT BY NSIDE ? }
  JL    @R4_1B_8
  JMP   @R4_1B_10

@R4_1B_8:
  SUB   BX,4
  JS    @R4_1B_12
  CMP   byte [ESI+EBX+BSUITMN_],3    { ALREADY BID SUIT BY NSIDE ? }
  JL    @R4_1B_12

@R4_1B_10:                           { / REVERSE SEQUENCE /}
  INC   AH
  CMP   [LEVEL_],AH
  JG    @R4_1C                       { JUMP CASE }
  MOV   [REVERSE_],1                 { REVERSE=1 IF NON-JUMP REVERSE BID }
  JMP   @R4_1C

@R4_1B_12:                           { /CHECK JUMP BID/ }
  CMP   [LEVEL_],AH
  JE    @R4_1E
  INC   AH
  CMP   [LEVEL_],AH
  JG    @R4_1C
  CMP   [SUIT_],AL
  JG    @R4_1C
  JMP   @R4_1E

@R4_1C:
  MOV   [JMPBID_],1                 { JMPBID=1 IF REVERSE OR JUMP BID }
  MOV   [COMPBID_],0

@R4_1E:
  CMP   byte [EDI+ARTIF5_],0
  JE    @R4_1F
  MOV   [JMPBID_],1                 { JMPBID=1 IF ARTIF5(PSIDE)<>0 }

@R4_1F:
  MOV   BL,[NBID_]
  XOR   BH,BH
  DEC   BX
  JS    @R4_1N

  CMP   byte [EBX+BIDSEQ2_],5       { DOUBLE OF RIGHT OPPONENT ? }
  JE    @R4_1W
  CMP   byte [EBX+BIDSEQ2_],6       { REDOUBLE OF RIGHT OPPONENT ? }
  JE    @R4_1Y
  CMP   byte [EBX+BIDSEQ2_],7       { PASS OF RIGHT OPPONENT ? }
  JNE   @R4_1N
  DEC   BX
  JS    @R4_1N

  CMP   byte [EBX+BIDSEQ2_],5       { DOUBLE OF PARTBER ? }
  JE    @R4_1V
  CMP   byte [EBX+BIDSEQ2_],6       { REDOUBLE OF PARTNER ? }
  JE    @R4_1Y
  CMP   byte [EBX+BIDSEQ2_],7       { PASS OF PARTNER ? }
  JNE   @R4_1N
  DEC   BX
  JS    @R4_1N

  CMP   byte [EBX+BIDSEQ2_],5       { DOUBLE OF LEFT OPPONENT ? }
  JE    @R4_1Y
  CMP   byte [EBX+BIDSEQ2_],6       { REDOUBLE OF LEFT OPPONENT ? }
  JE    @R4_1Y

@R4_1N:
  MOV   [DBLBID_],0                 { DBLBID=0 }
  MOV   [PTDBLBID_],0               { PTDBLBID=0 }
  JMP   @R4_1Z

@R4_1V:                             { PARTNER DOUBLES }
  MOV   [PTDBLBID_],1               { PTDBLBID=1 }
  DEC   BX
  CMP   byte [EBX+BIDSEQ2_],7
  JNE   @R4_1V_2
  DEC   BX
  DEC   BX

@R4_1V_2:                             { PARTNER DOUBLES }
  MOV   AL, byte [EBX+BIDSEQ2_]
  MOV   [PTDBLSUIT_],AL
  MOV   AL, byte [EBX+BIDSEQ3_]
  MOV   [PTDBLEVEL_],AL
  JMP   @R4_1Y

@R4_1W:                             { DOUBLED BY RHO }
  DEC   BX
  CMP   byte [EBX+BIDSEQ2_],7
  JNE   @R4_1W2
  DEC   BX
  CMP   byte [EBX+BIDSEQ2_],7
  JNE   @R4_1W2
  DEC   BX

@R4_1W2:
  MOV   AL, byte [EBX+BIDSEQ2_]     { AL: DOUBLED SUIT }
  CMP   AL,4
  JGE   @R4_1Y

  XOR   BX,BX
  MOV   BL,[NSIDE_]
  SHL   BX,2
  MOV   AH, byte [EBX+SIDE_+3]      { AH: RHO SIDE NO. }
  MOV   BL,AL
  SHL   BX,2
  ADD   BL,AH
  CMP   byte [EBX+BSUITMN_],3       { PENALTY DOUBLE ? }
  JGE   @R4_1Y
  CMP   [DRAISE_],0
  JE    @R4_1Z
  CMP   [LEVEL_],2
  JG    @R4_1Z
  MOV   [COMPBID_],1                { COMPBID=1 IF 2-RAISE AFTER NON-PENALTY DOUBLE }
  MOV   [COMPBID2_],1
  JMP   @R4_1Z

@R4_1Y:
  MOV   [DBLBID_],1                 { DBLBID=1 }

@R4_1Z:
  XOR   BH,BH
  MOV   BL,[NSIDE_]
  CMP   [F4NT_],1
  JNE   @R4_1_2
  CMP   [SUIT_],3
  JG    @R4_1_2
  CMP   [LEVEL_],5
  JNE   @R4_1_1J
  CMP   [AUTOSETB_],1               { MANUAL SETTING ? ** Tournament Only ** }
  JE    @R7
  CMP   [COMPBID_],0                { COMPBID=0 ? }
  JNE   @R4_1_2

  CMP   [AGSUIT_],$FF
  JNE   @R4_1_1
                                    { / SIMPLE BLACKWOOD / }
  MOV   AL,[SUIT_]
  MOV   byte [EBX+BNACE_],AL        { BNACE(NSIDE) = SUIT }
  JMP   @R4_1_4

@R4_1_1:                            { / RKCB 4NT / }
  CMP   [SUIT_],2
  JL    @R4_1_1C
  JE    @R4_1_1B
  MOV   byte [EBX+NKEYCRD1_],2      { 5S }
  MOV   byte [EBX+NKEYCRD2_],5
  MOV   byte [EBX+QUEENFLG_],1
  MOV   [ALT_],1007                 { ALT=1007 }
  JMP   @R7

@R4_1_1B:
  MOV   byte [EBX+NKEYCRD1_],2      { 5H }
  MOV   byte [EBX+NKEYCRD2_],5
  MOV   byte [EBX+QUEENFLG_],0
  MOV   [ALT_],1006                 { ALT=1006 }
  JMP   @R7

@R4_1_1C:
  CMP   [SUIT_],0
  JE    @R4_1_1E
  CMP   [RKCBTYPE_],0
  JE    @R4_1_1G                    { 5D, 0314 TYPE }
  JMP   @R4_1_1F                    { 5D, 1430 TYPE }

@R4_1_1E:
  CMP   [RKCBTYPE_],0
  JE    @R4_1_1F                    { 5C, 0314 TYPE }
  JMP   @R4_1_1G                    { 5C, 1430 TYPE }

@R4_1_1F:
  MOV   byte [EBX+NKEYCRD1_],0
  MOV   byte [EBX+NKEYCRD2_],3
  MOV   [ALT_],1004                 { ALT=1004 }
  JMP   @R7

@R4_1_1G:
  MOV   byte [EBX+NKEYCRD1_],1
  MOV   byte [EBX+NKEYCRD2_],4
  MOV   [ALT_],1005                 { ALT=1005 }
  JMP   @R7

@R4_1_1J:                           { / CHECK JUMP TO 6 (VOID SOMEWHERE) / }
  CMP   [LEVEL_],6
  JNE   @R4_1_2
  CMP   [AUTOSETB_],1               { MANUAL SETTING ? ** Tournament Only ** }
  JE    @R7
  CMP   [COMPBID_],0                { COMPBID=0 ? }
  JNE   @R4_1_2

  CMP   [AGSUIT_],$FF               { RKCB 4NT ? }
  JE    @R4_1_2
  MOV   AL,[AGSUIT_]
  CMP   [SUIT_],AL                  { 4NT -> 6 OF AGREED SUIT ? }
  JNE   @R4_1_2
  MOV   [JMP6OVER4NT_],1
  MOV   AX,3

@R4_1_1K:                           { IS THERE A KNOWN SINGLETON ? }
  MOV   BX,AX
  SHL   BX,2
  ADD   BL,[NSIDE_]
  CMP   byte [EBX+BSUITMX_],1       { KNOWN SINGLETON ? }
  JNE   @R4_1_1L
  CMP   byte [EBX+BSUITMN_],0
  JNE   @R4_1_1L
  MOV   byte [EBX+BSUITMX_],0
  JMP   @R4_1_1M

@R4_1_1L:
  DEC   AX
  JNS   @R4_1_1K

@R4_1_1M:
  MOV   [ALT_],1011                 { ALT=1011 }
  JMP   @R7

@R4_1_2:                            { /GERBER 4NT / }
  CMP   [GERBER_],1
  JNE   @R4_1_12
  CMP   [LEVEL_],4
  JNE   @R4_1_12
  CMP   [SUIT_],4
  JG    @R4_1_12
  CMP   [AUTOSETB_],1               { MANUAL SETTING ? ** Tournament Only ** }
  JE    @R7
  CMP   [COMPBID_],0                { COMPBID=0 ? }
  JNE   @R4_1_12
  MOV   AL,[SUIT_]
  DEC   AL
  MOV   byte [EBX+BNACE_],AL        { BNACE(NSIDE) = SUIT-1 }

@R4_1_4:
  CMP   byte [EBX+BNACE_],0
  JE    @R4_1_6
  JMP   @R7

@R4_1_6:
  CMP   byte [EBX+BHCPMX_],16
  JGE   @R4_1_8
  JMP   @R7

@R4_1_8:
  CMP   byte [EBX+BHCPMN_],12
  JGE   @R4_1_10
  JMP   @R7

@R4_1_10:
  MOV   byte [EBX+BNACE_],4         { BNACE(NSIDE) = 4 }
  JMP   @R7

@R4_1_12:
  CMP   [F5NT_],1
  JNE   @R4_1_14
  CMP   [LEVEL_],6
  JNE   @R4_1_14
  CMP   [SUIT_],4
  JG    @R4_1_14
  CMP   [AUTOSETB_],1               { MANUAL SETTING ? ** Tournament Only ** }
  JE    @R7
  CMP   [COMPBID_],0                { COMPBID=0 ? }
  JNE   @R4_1_14
  MOV   AL,[SUIT_]
  MOV   byte [EBX+BNKING_],AL       { BNKING(NSIDE) = SUIT }
  JMP   @R7

@R4_1_14:
  CMP   [GERBER_],2
  JNE   @R4_1_18
  CMP   [LEVEL_],6
  JNE   @R4_1_16
  CMP   [SUIT_],0                   { 6C? }
  JNE   @R4_1_18
  CMP   [AUTOSETB_],1               { MANUAL SETTING ? ** Tournament Only ** }
  JE    @R7
  CMP   [COMPBID_],0                { COMPBID=0 ? }
  JNE   @R4_1_18
  MOV   byte [EBX+BNKING_],4        { BNKING(NSIDE) = 4 }
  JMP   @R7

@R4_1_16:
  CMP   [LEVEL_],5
  JNE   @R4_1_18
  CMP   [SUIT_],4
  JG    @R4_1_18
  CMP   [SUIT_],0
  JE    @R4_1_18
  CMP   [AUTOSETB_],1               { MANUAL SETTING ? ** Tournament Only ** }
  JE    @R7
  CMP   [COMPBID_],0                { COMPBID=0 ? }
  JNE   @R4_1_18
  MOV   AL,[SUIT_]
  DEC   AL
  MOV   byte [EBX+BNKING_],AL       { BNKING(NSIDE) = SUIT-1 }
  JMP   @R7

@R4_1_18:
  CMP   [LEVEL_],5
  JNE   @R4_2
  CMP   [COMPBID_],0                { COMPBID=0 ? }
  JNE   @R4_2
  CMP   [FQASK_],3                  { TRUMP QUEEN ASKING ? }
  JE    @R4_1_20
  CMP   [FQASK_],4
  JE    @R4_1_22

  CMP   [SUIT_],4                   { 5NT ? }
  JNE   @R4_2
  CMP   [F4NT_],2                   { KING ASKING 5NT ? }
  JE    @R4_1_18B
  CMP   [FQASK_],5
  JE    @R4_1_18B
  CMP   [FQASK_],6
  JE    @R4_1_18B
  JMP   @R4_2
                                    { ASSUME 5NT BIDDER HAS THE REST OF CONTROLS }
@R4_1_18B:
  CMP   [AGSUIT_],$FF               { RKCB ON ? }
  JNE   @R4_1_18D
                                    {/ SIMPLE BLACKWOOD /}
  XOR   BX,BX
  MOV   BL,[NSIDE_]
  XOR   BX,1
  CMP   byte [BNACE_+EBX],$FF
  JE    @R4_2
  MOV   AL,4
  SUB   AL, byte [BNACE_+EBX]
  MOV   BL,[NSIDE_]
  MOV   byte [BNACE_+EBX],AL
  JMP   @R4_2

@R4_1_18D:                          {/ RKCB /}
  MOV   [ALT_],1012                 { ALT=1012 }
  XOR   BX,BX
  MOV   BL,[NSIDE_]
  XOR   BX,1
  CMP   byte [NKEYCRD1_+EBX],$FF
  JE    @R4_2
  MOV   AL,5
  MOV   AH,5
  SUB   AL, byte [NKEYCRD1_+EBX]
  SUB   AH, byte [NKEYCRD2_+EBX]
  MOV   BL,[NSIDE_]
  MOV   byte [NKEYCRD2_+EBX],AL
  MOV   byte [NKEYCRD1_+EBX],AH

  XOR   BX,1
  CMP   byte [QUEENFLG_+EBX],$FF
  JNE   @R4_1_18F
  MOV   BL,[NSIDE_]
  MOV   byte [QUEENFLG_+EBX],1
  JMP   @R4_2

@R4_1_18F:
  MOV   AL,1
  SUB   AL, byte [QUEENFLG_+EBX]
  MOV   BL,[NSIDE_]
  MOV   byte [QUEENFLG_+EBX],AL
  JMP   @R4_2

@R4_1_20:
  CMP   [AUTOSETB_],1               { MANUAL SETTING ? ** Tournament Only ** }
  JE    @R7
  CMP   [SUIT_],2
  JNE   @R4_1_21
  MOV   byte [EBX+QUEENFLG_],0      { 4NT(RKCB)-5C-5D-5H }
  MOV   [ALT_],1009                 { ALT=1009 }
  JMP   @R7

@R4_1_21:
  CMP   [SUIT_],3
  JNE   @R4_2
  MOV   byte [EBX+QUEENFLG_],1      { 4NT(RKCB)-5C-5D-5S }
  MOV   [ALT_],1010                 { ALT=1010 }
  JMP   @R7

@R4_1_22:
  CMP   [AUTOSETB_],1               { MANUAL SETTING ? ** Tournament Only ** }
  JE    @R7
  CMP   [SUIT_],3
  JNE   @R4_1_23
  MOV   byte [EBX+QUEENFLG_],0      { 4NT(RKCB)-5D-5H-5S }
  MOV   [ALT_],1009                 { ALT=1009 }
  JMP   @R7

@R4_1_23:
  CMP   [SUIT_],4
  JNE   @R4_2
  MOV   byte [EBX+QUEENFLG_],1      { 4NT(RKCB)-5D-5H-5NT }
  MOV   [ALT_],1010                 { ALT=1010 }
  JMP   @R7

@R4_2:
  CMP   [SUIT_],4                   { SUIT=<4 ? }
  JLE   @R4_2_2
  JMP   @R4B

@R4_2_2:
  CMP   [SUIT_],4                   { SUIT=4 ? }
  JE    @R4_4
  CMP   [ARTIF_],0                  { ARTIF=0 ? }
  JNE   @R4_3
  JMP   @R5

@R4_3:
  JMP   @R7

 {     *** NOTRUMP BID *** }

@R4_4:
  CMP   [LEVEL_],4                  { 4NT ? }
  JNE   @R4_4A_6
  CMP   [GERBER_],0                 { GERBER 4C SEQUENCE ? }
  JNE   @R4_4A_6
  CMP   [BWTYPE_],0
  JE    @R4_4A_8
  CMP   [BWTYPE_],2
  JE    @R4_4A_4
  MOV   CX,3                        { CX: SUIT NO. }

@R4_4A_2:
  MOV   BX,CX
  SHL   BX,2
  ADD   BL,[NSIDE_]
  MOV   AL, byte [EBX+BSUITMN_]
  XOR   BX,1
  ADD   AL, byte [EBX+BSUITMN_]
  CMP   AL,8                        { FIT SUIT ? }
  JGE   @R4_4A_4
  DEC   CX
  JNS   @R4_4A_2
  JMP   @R4_4A_8                    { NO AGREED SUIT }

@R4_4A_4:
  MOV   AL,[RKCBTYPE_]
  XOR   AH,AH
  ADD   AX,1002
  MOV   [ALT_],AX                   { ALT=1002+RKCBTYPE }
  JMP   @R4_4A_8

@R4_4A_6:
  CMP   [LEVEL_],5                  { 5NT AND (F4NT=2 OR                 }
  JNE   @R4_4B                      { (FQASK=5 AND QUEENFLG(PSIDE)=1)) ? }
  CMP   [F4NT_],2
  JE    @R4_4A_8
  CMP   [FQASK_],5
  JNE   @R4_4B
  XOR   BX,BX
  MOV   BL,[NSIDE_]
  XOR   BX,1
  CMP   byte [EBX+QUEENFLG_],1
  JE    @R4_4A_8
  JMP   @R4_4B

@R4_4A_8:
  XOR   BX,BX
  MOV   BL,[NSIDE_]
  SHR   BX,1
  MOV   byte [EBX+ST2_],1           { ST2(I)=1 (FORCING) }

@R4_4B:
  XOR   BX,BX
  MOV   BL,[NSIDE_]

@R4_4C:
  CMP   [LEVEL_],4                  { 4NT? }
  JE    @R4_4D
  CMP   [LEVEL_],5                  { 5NT? }
  JE    @R4_4D
  CMP   byte [EBX+BSUITMX_],0
  JE    @R4_4D
  CMP   byte [EBX+BSUITMN_],0
  JNE   @R4_4D
  INC   byte [EBX+BSUITMN_]         { BSUITMN(NSIDE,I)=1 }

@R4_4D:
  ADD   BX,4
  CMP   BX,16
  JL    @R4_4C

  CMP   [LEVEL_],2
  JLE   @R4_4G
  CMP   [LEVEL_],5
  JE    @R4_4G
 {                                   / LEVEL=3,4,6,7 / }
  XOR   BX,BX
  MOV   BL,[NSIDE_]
  CMP   byte [EBX+PERSON_],1
  JE    @R4_4D_1
  CMP   [LEVEL_],3
  JNE   @R4_4D_1
  CMP   [JMPBID_],1                 { JUMP 3NT BY COMPUTER PLAYER ? }
  JE    @R4_4G

@R4_4D_1:
  XOR   AL,AL
  SUB   AL, byte [ESI+BHCPMN_]      { AL:TOTMIN=-BHCPMN(NSIDE)          }
  MOV   AH, byte [EDI+BTPMN_]       {    -max( max(BTPMN(PSIDE)-BDPMN(PSIDE)+1,BHCPMN(PSIDE)), 4 ) }
  SUB   AH, byte [EDI+BDPMN_]
  CMP   byte [EDI+BDPMN_],0
  JE    @R4_4D_2
  INC   AH

@R4_4D_2:
  CMP   AH, byte [EDI+BHCPMN_]
  JGE   @R4_4D_4
  MOV   AH, byte [EDI+BHCPMN_]

@R4_4D_4:
  CMP   AH,4
  JGE   @R4_4E
  MOV   AH,4

@R4_4E:
  SUB   AL,AH
  JMP   @R4_4_0
 {                                   / LEVEL=1,2,JUMP 3,5 / }
@R4_4G:
  MOV   AL, byte [EDI+BTPMN_]       { AL:TOTMIN=-BHCPMN(NSIDE)                 }
  CMP   AL,4                        {           -max( max(BTPMN(PSIDE),4)*7/8, }
  JGE   @R4_4H                      {            BHCPMN(PSIDE)                 }
  MOV   AL,4

@R4_4H:
  MOV   AH,AL
  SHL   AH,3
  SUB   AH,AL
  SHR   AH,3
  CMP   AH, byte [EDI+BHCPMN_]
  JGE   @R4_4K
  MOV   AH, byte [EDI+BHCPMN_]

@R4_4K:
  XOR   AL,AL
  SUB   AL, byte [ESI+BHCPMN_]
  SUB   AL,AH

@R4_4_0:
  CMP   [LEVEL_],1
  JE    @R4_4_1
  CMP   [LEVEL_],2
  JE    @R4_4_2
  CMP   [LEVEL_],3
  JE    @R4_4_3
  CMP   [LEVEL_],4
  JE    @R4_4_3
  CMP   [LEVEL_],5
  JE    @R4_4_5
  CMP   [LEVEL_],6
  JE    @R4_4_6
  JMP   @R7

@R4_4_1:
  ADD   AL,19
  JMP   @R4_6

@R4_4_2:
  ADD   AL,22
  ADD   AL,[DRAISE_]
  JMP   @R4_6

@R4_4_3:
  ADD   AL,23
  JMP   @R4_5

@R4_4_5:
  CMP   [F4NT_],0                   { F4NT=0  (NO 4NT BID ?) }
  JNE   @R4_4_3
  ADD   AL,29
  JMP   @R4_5

@R4_4_6:
  ADD   AL,31

@R4_5:
  XOR   BX,BX
  MOV   BL,[NSIDE_]
  CMP   byte [EBX+LIMRAIS2_],1      { LIMRAIS2(NSIDE)=0 OR }
  JNE   @R4_5_2
  CMP   [JMPBID_],1                 { JMPBID=1 }
  JE    @R4_5_2
  JMP   @R4_6

@R4_5_2:
  CMP   [LEVEL_],3
  JG    @R4_5_4
  INC   AL                          { ADP=ADP+1  IF  3NT }
  JMP   @R4_5_6

@R4_5_4:
  CMP   [LEVEL_],6
  JGE   @R4_5_6
  ADD   AL,2                        { ADP=ADP+2  IF  4NT OR 5NT }

@R4_5_6:
  MOV   byte [EBX+LIMRAIS2_],1

@R4_6:
  MOV   AH, byte [ESI+BHCPMX_]
  SUB   AH, byte [ESI+BHCPMN_]
  JNS   @R4_6_1
  XOR   AH,AH

@R4_6_1:
  CMP   AL,AH                       { ADP = min (ADP, BHCPMX(NSIDE) - }
  JLE   @R4_6_2                     {                      BHCPMN(NSIDE)) }
  MOV   AL,AH

@R4_6_2:
  CMP   AL,0                        { ADP>0 ? }
  JLE   @R4_8

  CMP   [DBLBID_],1                 { DBLBID=1? }
  JNE   @R4_6_4
  CMP   [PTDBLBID_],1               { PTDBLBID=1? }
  JE    @R4_6_4
  SUB   AL,2                        { ADP=max(ADP-2,0) }
  JS    @R4_7

@R4_6_4:
  ADD   byte [ESI+BHCPMN_],AL
  ADD   byte [ESI+PHCPMN_],AL

@R4_7:
  CMP   byte [ESI+BHCPMN_],2
  JGE   @R4_7_2
  MOV   byte [ESI+BHCPMN_],2

@R4_7_2:
  CMP   byte [ESI+PHCPMN_],2
  JGE   @R4_7_4
  MOV   byte [ESI+PHCPMN_],2

@R4_7_4:
  MOV   AL, byte [ESI+BHCPMN_]
  CMP   byte [ESI+BTPMN_],AL
  JGE   @R4_7_5
  MOV   byte [ESI+BTPMN_],AL

@R4_7_5:
  MOV   AL, byte [ESI+PHCPMN_]
  CMP   byte [ESI+PTPMN_],AL
  JGE   @R4_8
  MOV   byte [ESI+PTPMN_],AL

@R4_8:
  CMP   [LEVEL_],4
  JNE   @R4_8A
  MOV   AL,30                       { GAMMA=30 IF 4NT }
  JMP   @R4_8C

@R4_8A:
  CMP   [LEVEL_],5
  JNE   @R4_8F
  CMP   [F4NT_],2
  JE    @R4_8B
  CMP   [FQASK_],5
  JE    @R4_8B
  CMP   [FQASK_],6
  JE    @R4_8B
  JMP   @R4_8F

@R4_8B:
  MOV   AL,31                       { GAMMA=32 IF 5NT AND F4NT=2 OR }
                                    { FQASK=5 OR 6 }
@R4_8C:
  SUB   AL, byte [EDI+BTPMN_]       { AL: GAMMA-BTPMN(PSIDE) }
  JS    @R4_8F
  CMP   byte [ESI+BTPMN_],AL
  JGE   @R4_8D
  MOV   byte [ESI+BTPMN_],AL

@R4_8D:
  CMP   byte [ESI+PTPMN_],AL
  JGE   @R4_8E
  MOV   byte [ESI+PTPMN_],AL

@R4_8E:
  ADD   AL,4
  CMP   byte [ESI+BTPMX_],AL
  JGE   @R4_8F
  MOV   byte [ESI+BTPMX_],AL

@R4_8F:
  MOV   AL,4                        { ALPHA=4 }
  CMP   [LEVEL_],4                  { 4NT ? }
  JE    @R4_8_3
  CMP   [LEVEL_],5                  { 5NT ? }
  JNE   @R4_8_1
  CMP   [F4NT_],0                   { F4NT=0 ? }
  JNE   @R4_8_3
  XOR   AL,AL                       { ALPHA=0 }
  JMP   @R4_8_4

@R4_8_1:
  CMP   [LEVEL_],1
  JNE   @R4_8_2
  MOV   AL,3                        { ALPHA=3 IF LEVEL=1 }
  JMP   @R4_8_4

@R4_8_2:
  CMP   [LEVEL_],2
  JNE   @R4_8_4
  MOV   AL,2                        { ALPHA=2-DRAISE IF LEVEL=2 }
  SUB   AL,[DRAISE_]
  JMP   @R4_8_4

@R4_8_3:
  MOV   AL,$28                      { ALPHA=40 }

@R4_8_4:
  ADD   AL, byte [ESI+BHCPMN_]
  CMP   byte [ESI+BHCPMX_],AL
  JL    @R4_8_5
  MOV   byte [ESI+BHCPMX_],AL

@R4_8_5:
  MOV   AL, byte [ESI+BHCPMX_]
  ADD   AL,3
  CMP   byte [ESI+BTPMX_],AL
  JL    @R4_8_6
  MOV   byte [ESI+BTPMX_],AL

@R4_8_6:
  CMP   [LEVEL_],4                  { 4NT? }
  JE    @R4_8_6B
  CMP   [LEVEL_],5                  { 5NT? }
  JNE   @R4_8_6D

@R4_8_6B:
  JMP   @R7

@R4_8_6D:
  CMP   byte [EDI+BSUITMN_+12],2
  JL    @R4_9_2
  MOV   AL,7
  SUB   AL, byte [EDI+BSUITMN_+12]
  CMP   AL, byte [ESI+BSUITMN_+12]
  JGE   @R4_8_6E
  MOV   AL, byte [ESI+BSUITMN_+12]

@R4_8_6E:
  CMP   AL,1
  JGE   @R4_8_7
  MOV   AL,1

@R4_8_7:
  CMP   byte [ESI+BSUITMX_+12],AL
  JL    @R4_8_9
  MOV   byte [ESI+BSUITMX_+12],AL   { NO SPADE FIT. }

@R4_8_9:
  MOV   AL,8
  SUB   AL, byte [EDI+BSUITMN_+12]
  CMP   AL, byte [ESI+BSUITMN_+12]
  JGE   @R4_8_9A
  MOV   AL, byte [ESI+BSUITMN_+12]

@R4_8_9A:
  CMP   AL,1
  JGE   @R4_8_A
  MOV   AL,1

@R4_8_A:
  CMP   byte [ESI+PSUITMX_+12],AL
  JL    @R4_9_2
  MOV   byte [ESI+PSUITMX_+12],AL

@R4_9_2:
  CMP   byte [EDI+BSUITMN_+8],2
  JL    @R4_9_6
  MOV   AL,7
  SUB   AL, byte [EDI+BSUITMN_+8]
  CMP   AL, byte [ESI+BSUITMN_+8]
  JGE   @R4_9_2A
  MOV   AL, byte [ESI+BSUITMN_+8]

@R4_9_2A:
  CMP   AL,1
  JGE   @R4_9_4
  MOV   AL,1

@R4_9_4:
  CMP   byte [ESI+BSUITMX_+8],AL
  JL    @R4_9_5
  MOV   byte [ESI+BSUITMX_+8],AL    { NO HEART FIT. }

@R4_9_5:
  MOV   AL,8
  SUB   AL, byte [EDI+BSUITMN_+8]
  CMP   AL, byte [ESI+BSUITMN_+8]
  JGE   @R4_9_5A
  MOV   AL, byte [ESI+BSUITMN_+8]

@R4_9_5A:
  CMP   AL,1
  JGE   @R4_9_5B
  MOV   AL,1

@R4_9_5B:
  CMP   byte [ESI+PSUITMX_+8],AL
  JL    @R4_9_6
  MOV   byte [ESI+PSUITMX_+8],AL

@R4_9_6:
  JMP   @R7

 {     *** DOUBLE, REDOUBLE, PASS *** }

@R4B:
  MOV   [PENALTYPASS_],0
  CMP   [SUIT_],6                   { SUIT=6 ? }
  JL    @R4B_4
  JE    @R4B_1
  JMP   @R4D                        { SUIT=7 (PASS) }

@R4B_1:
  MOV   AL, byte [ESI+BTPMN_]       { SUIT=6 (REDOUBLE) }
  CMP   AL,6
  JGE   @R4B_2
  MOV   AL,6

@R4B_2:
  MOV   byte [ESI+BTPMN_],AL        { BTPMN(NSIDE)=MAX(BTPMN(NSIDE),6) }
  MOV   AL, byte [ESI+BHCPMN_]
  CMP   AL,6
  JGE   @R4B_2B
  MOV   AL,6

@R4B_2B:
  MOV   byte [ESI+BHCPMN_],AL       { BHCPMN(NSIDE)=MAX(BHCPMN(NSIDE),6) }
  MOV   AL, byte [ESI+PTPMN_]
  CMP   AL,4
  JGE   @R4B_3
  MOV   AL,4

@R4B_3:
  MOV   byte [ESI+PTPMN_],AL        { BHCPMN(NSIDE)=MAX(BHCPMN(NSIDE),4) }
  MOV   AL, byte [ESI+PHCPMN_]
  CMP   AL,4
  JGE   @R4B_3B
  MOV   AL,4

@R4B_3B:
  MOV   byte [ESI+PHCPMN_],AL       { PHCPMN(NSIDE)=MAX(PHCPMN(NSIDE),4) }
  JMP   @R7

 {                                    SUIT=5 (DOUBLE) }
@R4B_4:
  MOV   [DBLARTIF_],0               { OPPONENT ARTIFICIAL BID OFF }
  XOR   BX,BX
  MOV   BL,[DBLSUIT_]
  CMP   BL,4                        { NOTRUMP ? }
  JE    @R4B_4A_3
  SHL   BX,2
  ADD   BX,SI
  XOR   BX,2
  CMP   byte [EBX+BSUITMN_],3       { ARTIFICIAL BID ? }
  JGE   @R4B_4A_3
  XOR   BX,1
  CMP   byte [EBX+BSUITMN_],3
  JG    @R4B_4A_3
  MOV   [DBLARTIF_],1               { DBLARTIF=1 }
  JMP   @R4C                        { PENALTY IF ARTIFICIAL BID }

@R4B_4A_3:
  MOV   AL,[DBLSUIT_]
  CMP   AL,4                        { OPPONENT BIDS NOTRUMP ? }
  JE    @R4C
  CMP   [DBLEVEL_],3                { DBLEVEL=<3 ? }
  JG    @R4C
  CMP   byte [EDI+BTPMN_],0         { BTPMN(PSIDE)=0 ? }
  JE    @R4B_4A_7

  CMP   [COMPDBL_],1                { Competitive Double ON ? }
  JNE   @R4C
  CMP   [DBLEVEL_],3                { LAST BID IS 3D OR LOWER ? }
  JL    @R4B_4A_5
  CMP   [DBLSUIT_],1
  JG    @R4C

@R4B_4A_5:
  MOV   BL,[DBLSUIT_]
  SHL   BX,2
  ADD   BL,[NSIDE_]
  XOR   BX,2
  MOV   AL,byte [EBX+BSUITMN_]
  CMP   AL,0
  JE    @R4C
  XOR   BX,1
  CMP   byte [EBX+BSUITMN_],0
  JE    @R4C
  ADD   AL,byte [EBX+BSUITMN_]
  CMP   AL,7                        { OPPONENTS HAVE FIT ? }
  JL    @R4C

@R4B_4A_7:
  XOR   BX,BX
  MOV   AL,[DBLSUIT_]
  MOV   BL,AL
  SHL   BX,2
  ADD   BL,[NSIDE_]
  CMP   byte [EBX+PSUITMN_],3       { DOUBLED SUIT IS NSIDE'S REAL SUIT ? }
  JGE   @R4C

  MOV   [NUNBID_],0                 { NUNBID: NUMBER OF UNBID SUIT }
  MOV   [NBIDSUIT_],0               { NBIDSUIT: NUMBER OF BID SUIT }
  MOV   CL,3                        { CL: SUIT NO. }

@R4B_4A_9:
  MOV   BL,CL
  CMP   byte [EBX+OPPSUIT_],1
  JE    @R4B_4C
  JG    @R4B_4B
  INC   [NUNBID_]
  JMP   @R4B_4C

@R4B_4B:                            { OPPSUIT=2 (OUR SIDE BID THE SUIT FIRST) }
  MOV   BL,CL
  SHL   BX,2
  ADD   BL,[NSIDE_]
  MOV   AL,byte [EBX+BSUITMN_]
  XOR   BX,1
  ADD   AL,byte [EBX+BSUITMN_]
  CMP   AL,7
  JG    @R4C                        { THERE IS A FIT SUIT ==> PENALTY DOUBLE }
  INC   [NBIDSUIT_]

@R4B_4C:
  DEC   CL
  JNS   @R4B_4A_9
  CMP   [NUNBID_],1
  JL    @R4C
  JG    @R4B_4D                     { TWO OR MORE UNBID SUIT ==> TAKEOUT }
  CMP   [NBIDSUIT_],0               { ONE UNBID SUIT + BID SUIT ==> TAKEOUT }
  JE    @R4C

@R4B_4D:                            { / TAKEOUT DOUBLE / }
  CMP   byte [EDI+BTPMN_],0         { BTPMN(PSIDE)=0 ? }
  JE    @R4B_4E
                                    { ** BTPMN(PSIDE)>0 **}
  CMP   [DBLEVEL_],2
  JG    @R4B_4D_2
  JL    @R4B_4D_3
  CMP   [DBLSUIT_],3
  JNE   @R4B_4D_4

@R4B_4D_2:
  MOV   AH,21                      { ALPHA=21 IF 2S OR HIGHER }
  JMP   @R4B_4D_6

@R4B_4D_3:
  MOV   AH,18                       { ALPHA=18 IF 1 LEVEL }
  JMP   @R4B_4D_6

@R4B_4D_4:
  MOV   AH,20
  CMP   [DBLSUIT_],2                { ALPHA=20 IF 2H }
  JE    @R4B_4D_6
  MOV   AH,19
  CMP   [DBLSUIT_],1                { ALPHA=19 IF 2D }
  JE    @R4B_4D_6
  MOV   AH,18                       { ALPHA=18 IF 2C }

@R4B_4D_6:
  MOV   AL,1
  CMP   [NSIDE_],1
  JLE   @R4B_4D_7
  MOV   AL,2                        { AL: 1=NS SIDE, 2=EW SIDE }

@R4B_4D_7:
  TEST  [VUL_],AL                   { BID SIDE IS NON-VUL ? }
  JNZ   @R4B_4D_8
  SUB   AH,2                        { ALPHA=ALPHA-2 }

@R4B_4D_8:
  MOV   AL,AH                       { BTPMN(NSIDE)=MAX(BTPMN(NSIDE),      }
  SUB   AL,byte [EDI+BTPMN_]        {                  ALPHA-BTPMN(PSIDE)}
  CMP   AL,byte [ESI+BTPMN_]
  JLE   @R4B_4D_9
  MOV   byte [ESI+BTPMN_],AL

@R4B_4D_9:
  MOV   AL,AH                       { BHCPMN(NSIDE)=MAX(BHCPMN(NSIDE),      }
  SUB   AL,byte [EDI+BHCPMN_]       {                  ALPHA-BHCPMN(PSIDE)-2}
  SUB   AL,2
  CMP   AL,byte [ESI+BHCPMN_]
  JLE   @R4B_4D_10
  MOV   byte [ESI+BHCPMN_],AL

@R4B_4D_10:
  MOV   AL,byte [ESI+BHCPMN_]
  CMP   byte [ESI+BTPMN_],AL
  JGE   @R4B_4D_11
  MOV   byte [ESI+BTPMN_],AL

@R4B_4D_11:
  MOV   AL,AH                       { PTPMN(NSIDE)=MAX(PTPMN(NSIDE),      }
  SUB   AL,byte [EDI+BTPMN_]        {                  ALPHA-BTPMN(PSIDE)-2}
  DEC   AL
  DEC   AL
  CMP   AL,byte [ESI+PTPMN_]
  JLE   @R4B_4D_12
  MOV   byte [ESI+PTPMN_],AL

@R4B_4D_12:
  MOV   AL,AH                       { PHCPMN(NSIDE)=MAX(PHCPMN(NSIDE),      }
  SUB   AL,byte [EDI+BHCPMN_]       {                   ALPHA-BHCPMN(PSIDE)-2}
  DEC   AL
  DEC   AL
  CMP   AL,byte [ESI+PHCPMN_]
  JLE   @R4B_4D_13
  MOV   byte [ESI+PHCPMN_],AL

@R4B_4D_13:
  MOV   AL,byte [ESI+PHCPMN_]
  CMP   byte [ESI+PTPMN_],AL
  JGE   @R4B_8
  MOV   byte [ESI+PTPMN_],AL
  JMP   @R4B_8
                                    { ** BTPMN(PSIDE)=0 **}
@R4B_4E:
  MOV   AH,[DBLEVEL_]               { AH: ALPHA=3*DBLEVEL+DBLSUIT+BETA }
  ADD   AH,[DBLEVEL_]
  ADD   AH,[DBLEVEL_]
  ADD   AH,[DBLSUIT_]

  ADD   AH,4                        { BETA=4 }
(*
  INC   AH                          { BETA=5 IF NONVUL }
  MOV   AL,1                        { BETA=6 IF VUL    }
  CMP   [NSIDE_],1
  JLE   @R4B_4F
  MOV   AL,2                        { AL: 1=NS SIDE, 2=EW SIDE }

@R4B_4F:
  TEST  [VUL_],AL                   { BID SIDE IS NON-VUL ? }
  JZ    @R4B_4G
  INC   AH

@R4B_4G:
*)
  MOV   AL, byte [ESI+BTPMN_]
  ADD   AH,2
  CMP   AL,AH
  JGE   @R4B_6
  MOV   AL,AH

@R4B_6:
  MOV   byte [ESI+BTPMN_],AL        { BTPMN(NSIDE)=MAX(BTPMN(NSIDE),ALPHA+2) }
  MOV   AL, byte [ESI+BHCPMN_]
  SUB   AH,2
  CMP   AL,AH
  JGE   @R4B_6B
  MOV   AL,AH

@R4B_6B:
  MOV   byte [ESI+BHCPMN_],AL       { BHCPMN(NSIDE)=MAX(BHCPMN(NSIDE),ALPHA) }
  MOV   AL, byte [ESI+PTPMN_]
  CMP   AL,AH
  JGE   @R4B_7
  MOV   AL,AH

@R4B_7:
  MOV   byte [ESI+PTPMN_],AL        { PTPMN(NSIDE)=MAX(PTPMN(NSIDE),ALPHA) }
  MOV   AL, byte [ESI+PHCPMN_]
  SUB   AH,2
  CMP   AL,AH
  JGE   @R4B_7B
  MOV   AL,AH

@R4B_7B:
  MOV   byte [ESI+PHCPMN_],AL       { PHCPMN(NSIDE)=MAX(PHCPMN(NSIDE),ALPHA-2) }

@R4B_8:
  XOR   BX,BX
  MOV   CL,3                        { CL: SUIT NO. }

@R4B_8A:
  MOV   BL,CL
  CMP   byte [EBX+OPPSUIT_],0
  JNE   @R4B_10
                                    { CL IS UNBID SUIT }
  MOV   BL,CL
  SHL   BX,2
  ADD   BL,[NSIDE_]
  CMP   [NUNBID_],2
  JG    @R4B_9
  JL    @R4B_8B
  CMP   [NBIDSUIT_],0
  JG    @R4B_9

@R4B_8B:                            { / NUNBID=1 OR (NUNBID=2 AND NBIDSUIT=0) / }
  MOV   byte [EBX+BSUITMN_],4       { BSUITMN(NSIDE,UNBIDSUIT)=4 }
  MOV   byte [EBX+PSUITMN_],4       { PSUITMN(NSIDE,UNBIDSUIT)=4 }
  JMP   @R4B_12

@R4B_9:                             { / NUNBID>2 OR (NUNBID=2 AND NBIDSUIT>0) / }
  MOV   byte [EBX+BSUITMN_],3       { BSUITMN(NSIDE,UNBIDSUIT)=3 }
  MOV   byte [EBX+PSUITMN_],3       { PSUITMN(NSIDE,UNBIDSUIT)=3 }
  JMP   @R4B_12

@R4B_10:
  CMP   byte [EBX+OPPSUIT_],2
  JNE   @R4B_12
  SHL   BX,2                        { CL IS OUR SIDE SUIT }
  ADD   BL,[NSIDE_]
  CMP   byte [EBX+PSUITMN_],3       { PSUITMN(NSIDE,BIDSUIT)=3 ? }
  JNE   @R4B_11
  CMP   byte [EBX+BSUITMN_],3       { BSUITMN(NSIDE,BIDSUIT)=3 ? }
  JNE   @R4B_11
  MOV   byte [EBX+BSUITMN_],4       { BSUITMN(NSIDE,BIDSUIT)=4 }
  JMP   @R4B_12

@R4B_11:
  CMP   byte [EBX+PSUITMN_],3       { PSUITMN(NSIDE,BIDSUIT)<3 ? }
  JGE   @R4B_12
                                    { 2+CARD SUPPORT IN PARTNER'S SUIT }
  CMP   byte [EBX+PSUITMN_],2
  JGE   @R4B_11B
  MOV   byte [EBX+PSUITMN_],2       { PSUITMN(NSIDE,BIDSUIT)=2 }

@R4B_11B:
  CMP   byte [EBX+BSUITMN_],2
  JGE   @R4B_11C
  MOV   byte [EBX+BSUITMN_],2       { BSUITMN(NSIDE,BIDSUIT)=2 }

@R4B_11C:
  XOR   BX,1
  MOV   AL,7
  SUB   AL,byte [EBX+BSUITMN_]
  CMP   AL,2
  JGE   @R4B_11D
  MOV   AL,2

@R4B_11D:
  XOR   BX,1
  MOV   byte [EBX+BSUITMX_],AL       { BSUITMX(NSIDE,BIDSUIT)=7-BSUITMN(PSIDE,BIDSUIT) }

@R4B_12:
  DEC   CL
  JNS   @R4B_8A

  MOV   BL,[LSUIT_]
  SHL   BX,2
  ADD   BL,[NSIDE_]
  MOV   byte [EBX+BSUITMX_],3        { BSUITMX(NSIDE,LSUIT)=3 }
  MOV   byte [EBX+PSUITMX_],3        { PSUITMX(NSIDE,LSUIT)=3 }
  JMP   @R7
                                    { /PENALTY DOUBLE/ }
                                    {  ALSO JUMP HERE FROM PENALTY PASS }
@R4C:
  MOV   AH,24
  SUB   AH,[PENALTYPASS_]
  SUB   AH,[PENALTYPASS_]
  SUB   AH,[PENALTYPASS_]
  SUB   AH,[DBLEVEL_]               { AH: ALPHA=24-2*DBLEVEL-BETA-3*PENALTYPASS                     }
  SUB   AH,[DBLEVEL_]               {       -max(BHCPMN(PSIDE),BTPMN(PSIDE)-2,3) }

  XOR   BX,BX
  MOV   BL,[NSIDE_]
  CMP   byte [EBX+PERSON_],0
  JE    @R4C_0A0                    { ** Computer Tournament Only ** }
  CMP   [LIGHTDBL_],1               { OPP'S ROBOTS MAKE LIGHT PENALTY DOUBLE ? }
  JNE   @R4C_0A0
  SUB   AH,3                        { ALPHA=ALPHA-3 }

@R4C_0A0:
  XOR   BX,BX
  MOV   BL,[DBLSUIT_]
  CMP   BL,4                        { NOTRUMP ? }
  JNE   @R4C_0A1
  SUB   AH,2                        { BETA=2 IF NOTRUMP }
  JMP   @R4C_0D

@R4C_0A1:
  CMP   [DBLARTIF_],1
  JNE   @R4C_0A3

  XOR   BX,BX
  MOV   BL,[NSIDE_]
  CMP   byte [EBX+PERSON_],0
  JE    @R4C_0A2
  SUB   AH,4                        { BETA=4+BSUITMN(NSIDE,DBLSUIT)       }
  MOV   BL,[DBLSUIT_]               {   IF PERSON PLAYER'S DOUBLE BID }
  SHL   BX,2
  SUB   AH, byte [EBX+ESI+BSUITMN_]
  JMP   @R4C_0D

@R4C_0A2:
  CMP   [DBLEVEL_],5
  JL    @R4C_0D                     { BETA=0 IF ARTIFICIAL BID AND DBLEVEL=<4 }
  SUB   AH,2                        { BETA=2 IF ARTIFICIAL BID AND DBLEVEL>=5 }
  JMP   @R4C_0D

@R4C_0A3:
  XOR   BX,BX
  MOV   BL,[DBLSUIT_]
  SHL   BX,2
  CMP   byte [EBX+ESI+BSUITMN_],4   { BSUITMN(NSIDE,DBLSUIT)>=4 ? }
  JL    @R4C_0C
  JE    @R4C_0B
  SUB   AH,3                        { BETA=3 IF BSUITMN(NSIDE,DBLSUIT)>=5 }
  JMP   @R4C_0D

@R4C_0B:
  DEC   AH                          { BETA=1 IF BSUITMN(NSIDE,DBLSUIT)=4 }
  JMP   @R4C_0D

@R4C_0C:
  CMP   byte [EBX+EDI+BSUITMN_],4   { BSUITMN(PSIDE,DBLSUIT)>=4 ? }
  JL    @R4C_0D
  JE    @R4C_0C2
  SUB   AH,3                        { BETA=3 IF BSUITMN(PSIDE,DBLSUIT)>=5 }
  JMP   @R4C_0D

@R4C_0C2:
  DEC   AH                          { BETA=1 IF BSUITMN(PSIDE,DBLSUIT)=4 }

@R4C_0D:
  MOV   AL, byte [EDI+BTPMN_]
  CMP   AL,2
  JL    @R4C_0E
  SUB   AL,2

@R4C_0E:
  CMP   AL, byte [EDI+BHCPMN_]
  JGE   @R4C_0F
  MOV   AL, byte [EDI+BHCPMN_]

@R4C_0F:
  CMP   AL,3
  JGE   @R4C_0G
  SUB   AH,3
  JMP   @R4C_1

@R4C_0G:
  SUB   AH,AL

@R4C_1:
  CMP   AH,3
  JGE   @R4C_2
  MOV   AH,3

@R4C_2:
  MOV   AL, byte [ESI+BTPMN_]
  CMP   AL,AH
  JGE   @R4C_6
  MOV   AL,AH

@R4C_6:
  MOV   byte [ESI+BTPMN_],AL        { BTPMN(NSIDE)=MAX(BTPMN(NSIDE),ALPHA,3) }
  MOV   AL, byte [ESI+BHCPMN_]
  CMP   AL,AH
  JGE   @R4C_6B
  MOV   AL,AH

@R4C_6B:
  MOV   byte [ESI+BHCPMN_],AL       { BHCPMN(NSIDE)=MAX(BHCPMN(NSIDE),ALPHA,3) }
  DEC   AH
  DEC   AH
  MOV   AL, byte [ESI+PTPMN_]
  CMP   AL,AH
  JGE   @R4C_7
  MOV   AL,AH

@R4C_7:
  MOV   byte [ESI+PTPMN_],AL        { PTPMN(NSIDE)=MAX(PTPMN(NSIDE),ALPHA-2,1) }
  MOV   AL, byte [ESI+PHCPMN_]
  CMP   AL,AH
  JGE   @R4C_7B
  MOV   AL,AH

@R4C_7B:
  MOV   byte [ESI+PHCPMN_],AL       { PHCPMN(NSIDE)=MAX(PHCPMN(NSIDE),ALPHA-2,1) }
  XOR   BX,BX
  MOV   BL,[DBLSUIT_]
  CMP   BL,4                        { NOTRUMP ? }
  JE    @R4C_14

  MOV   BL,[NSIDE_]
  CMP   byte [EBX+PERSON_],1        { IF DOUBLED BY PERSON PAIR AND }
  JNE   @R4C_7E                     { 8+CARD FIT IN DOUBLED SUIT AND }
  XOR   BX,1                        { 3-LEVEL OR LOWER BID THEN }
  CMP   byte [EBX+PERSON_],1        { DO NOT ASSUME DOUBLE IS PENALTY. }
  JNE   @R4C_7E
  MOV   BL,[DBLSUIT_]
  SHL   BX,2
  ADD   BL,[NSIDE_]
  XOR   BX,2
  MOV   AL, byte [EBX+BSUITMN_]
  XOR   BX,1
  ADD   AL, byte [EBX+BSUITMN_]
  CMP   AL,8
  JL    @R4C_7E
  CMP   [DBLEVEL_],3
  JG    @R4C_7E
  JMP   @R4C_14

@R4C_7E:
  MOV   BL,[DBLSUIT_]
  SHL   BX,2
  CMP   byte [EBX+EDI+BSUITMN_],3   { BSUITMN(PSIDE,DBLSUIT)>3 ? }
  JG    @R4C_14
  JL    @R4C_8
                                    { /BSUITMN(PSIDE,DBLSUIT)=3/ }
  CMP   [DBLEVEL_],2
  JG    @R4C_14
  MOV   AH,3                        { BETA=3 IF DBLEVEL=1 OR 2 }
  JMP   @R4C_9B

@R4C_8:                             { /BSUITMN(PSIDE,DBLSUIT)=<2/ }
  MOV   AH,3                        { BETA=3 }
  CMP   [DBLEVEL_],3
  JL    @R4C_9
  CMP   [DBLEVEL_],5
  JE    @R4C_9
  JG    @R4C_14
  CMP   byte [EDI+BTPMN_],0         { BTPMN(PSIDE)=0 ? }
  JNE   @R4C_9
  MOV   AH,4                        { BETA=4  IF DBLEVEL=3,4 }

@R4C_9:
  CMP   [DBLEVEL_],2
  JG    @R4C_9B
  JL    @R4C_9A
  MOV   AH,4                        { BETA=4  IF DBLEVEL=2 }
  JMP   @R4C_9B

@R4C_9A:
  MOV   AH,5                        { BETA=5  IF DBLEVEL=1 }

@R4C_9B:
  MOV   AL, byte [EBX+ESI+BSUITMN_]
  CMP   AL,AH
  JGE   @R4C_10
  MOV   AL,AH

@R4C_10:
  ADD   AL,[DBLARTIF_]
  MOV   byte [EBX+ESI+BSUITMN_],AL  { BSUITMN(NSIDE,DBLSUIT)=                      }
                                    {    MAX(BSUITMN(NSIDE,DBLSUIT),BETA+DBLARTIF) }
  CMP   [DBLEVEL_],4
  JLE   @R4C_10_2
  CMP   [DBLARTIF_],0
  JE    @R4C_14                     { SKIP PSUITMN SETTING IF DBLEVEL>=5 AND DBLARTIF=0 }

@R4C_10_2:
  MOV   AH,4                        { ALPHA=4 IF DBLEVEL=1 }
  CMP   [DBLEVEL_],2
  JL    @R4C_11
  MOV   AH,3                        { ALPHA=3 IF DBLEVEL=2 }
  CMP   [DBLEVEL_],3
  JL    @R4C_11
  MOV   AH,2                        { ALPHA=2 IF 3=<DBLEVEL }

@R4C_11:
  CMP   byte [EDI+BTPMN_],0         { BTPMN(PSIDE)=0 ? }
  JNE   @R4C_11B
  INC   AH                          { ALPHA=ALPHA+1 }

@R4C_11B:
  ADD   AH,[DBLARTIF_]
  CMP   byte [EBX+ESI+PSUITMN_],AH
  JGE   @R4C_12
  MOV   byte [EBX+ESI+PSUITMN_],AH  { PSUITMN(NSIDE,DBLSUIT)=                         }
                                    {      MAX(PSUITMN(NSIDE,DBLSUIT),ALPHA+DBLARTIF) }

@R4C_12:
  CMP   byte [EBX+ESI+OSUITMN_],AH
  JGE   @R4C_14
  MOV   byte [EBX+ESI+OSUITMN_],AH  { OSUITMN(NSIDE,DBLSUIT)=            }
                                    {      MAX(OSUITMN(NSIDE,DBLSUIT),ALPHA+DBLARTIF) }
@R4C_14:
  JMP   @R7

 {     *** PASS *** }

@R4D:
  MOV   BL,[NBID_]
  XOR   BH,BH
  DEC   BX
  MOV   DL, byte [EBX+BIDSEQ2_]     { DL: BID SUIT OF RHO. }
  MOV   DH, byte [EBX+BIDSEQ3_]     { DH: BID LEVEL OF RHO. }
  DEC   BX
  MOV   CL, byte [EBX+BIDSEQ2_]     { CL: BID SUIT OF PARTNER. }
  MOV   CH, byte [EBX+BIDSEQ3_]     { CH: BID LEVEL .OF PARTNER. }

  CMP   CL,4                        { PARTNER BID SUIT ? }
  JGE   @R4D_6
  CMP   DL,5                        { RHO PASS OR DOUBLE ? }
  JL    @R4D_6

  CMP   CH,5                        { 4NT-5 SUIT-PASS ?}
  JNE   @R4D_1
  CMP   [F4NT_],2
  JNE   @R4D_2
  JMP   @R4D_1B

@R4D_1:
  CMP   CH,6                        { 5NT-6 LEVEL-PASS ?}
  JNE   @R4D_2
  CMP   [F5NT_],2
  JNE   @R4D_2

@R4D_1B:
  XOR   BX,BX
  MOV   BL,CL
  SHL   BX,2
  MOV   AL,7
  SUB   AL, byte [EBX+EDI+BSUITMN_]
  JS    @R4D_2
  CMP   byte [EBX+ESI+BSUITMN_],AL
  JGE   @R4D_2
  MOV   byte [EBX+ESI+BSUITMN_],AL   { BSUITMN(NSIDE,SUIT)=max(BSUITMN(NSIDE,SUIT),  }
  JMP   @R4D_6
                                     {                         7-BSUITMN(PSIDE,SUIT))}
@R4D_2:
  XOR   BX,BX
  MOV   BL,CL
  SHL   BX,2
  CMP   byte [EBX+EDI+BSUITMN_],4   { PARTNER'S REAL SUIT ? }
  JL    @R4D_2B

  MOV   AL,6
  SUB   AL, byte [EBX+EDI+BSUITMN_]
  JS    @R4D_2B
  CMP   byte [EBX+ESI+BSUITMN_],AL
  JGE   @R4D_2B
  MOV   byte [EBX+ESI+BSUITMN_],AL   { BSUITMN(NSIDE,SUIT)=max(BSUITMN(NSIDE,SUIT),  }
                                     {                         6-BSUITMN(PSIDE,SUIT))}
@R4D_2B:
  CMP   CL,1                         { MINOR SUIT ? }
  JG    @R4D_6
  MOV   BX,8                         { / NO FIT IN PARTNER'S HEART / }
  MOV   AL,7
  SUB   AL, byte [EBX+EDI+BSUITMN_]
  JNS   @R4D_3
  XOR   AL,AL

@R4D_3:
  CMP   byte [EBX+ESI+BSUITMX_],AL
  JLE   @R4D_4
  CMP   byte [EBX+ESI+BSUITMN_],AL
  JLE   @R4D_3A
  MOV   AL, byte [EBX+ESI+BSUITMN_]

@R4D_3A:
  MOV   byte [EBX+ESI+BSUITMX_],AL   { BSUITMX(NSIDE,HEART)=min(BSUITMX(NSIDE,HEART),
                                     {                      max(7-BSUITMN(PSIDE,HEART), 0)) }

@R4D_4:
  MOV   BX,12                        { / NO FIT IN PARTNER'S SPADE / }
  MOV   AL,7
  SUB   AL, byte [EBX+EDI+BSUITMN_]
  JNS   @R4D_5
  XOR   AL,AL

@R4D_5:
  CMP   byte [EBX+ESI+BSUITMX_],AL
  JLE   @R4D_6
  CMP   byte [EBX+ESI+BSUITMN_],AL
  JLE   @R4D_5A
  MOV   AL, byte [EBX+ESI+BSUITMN_]

@R4D_5A:
  MOV   byte [EBX+ESI+BSUITMX_],AL   { BSUITMX(NSIDE,SPADE)=min(BSUITMX(NSIDE,SPADE),
                                     {                      max(7-BSUITMN(PSIDE,SPADE), 0)) }

@R4D_6:
  CMP   [DBLBID_],1                 { DBLBID=1 ? }
  JE    @R4G

  CMP   DL,5                        { RHO'S TAKEOUT DOUBLE ? }
  JNE   @R4D_12
  MOV   DL,7                        { REGARD TAKEOUT DOUBLE AS PASS }
  CMP   CL,7
  JNE   @R4E
  XOR   BX,BX
  MOV   BL,[NBID_]
  DEC   BX
  DEC   BX
  DEC   BX
  MOV   DL, byte [EBX+BIDSEQ2_]     { DL: BID SUIT OF LHO. }
  MOV   DH, byte [EBX+BIDSEQ3_]     { DH: BID LEVEL OF LHO. }
  CMP   DL,7
  JE    @R7                         { X-P-P-DBL(TAKEOUT)-P }
  JMP   @R4E

@R4D_12:
  CMP   DL,7                        { PARTNER AND RHO ARE PASS ? }
  JNE   @R4E
  CMP   CL,7
  JNE   @R4E
  XOR   BX,BX
  MOV   BL,[NBID_]
  DEC   BX
  DEC   BX
  DEC   BX
  MOV   DL, byte [EBX+BIDSEQ2_]     { DL: BID SUIT OF LHO. }
  MOV   DH, byte [EBX+BIDSEQ3_]     { DH: BID LEVEL OF LHO. }

@R4E:
  CMP   DL,7                        { RHO PASS ? }
  JE    @R4E_1
  MOV   BX,3

@R4E_0:                             { SEARCH FIT SUIT }
  SHL   BX,2
  MOV   AL, byte [EBX+ESI+BSUITMN_] { BSUITMN(NSIDE,SUIT) }
  ADD   AL, byte [EBX+EDI+BSUITMN_] {      + BSUITMN(PSIDE,SUIT)>=8 > }
  SHR   BX,2
  CMP   AL,8
  JGE   @R4E_0B
  DEC   BX
  JNS   @R4E_0
  JMP   @R4E_1

@R4E_0B:
  CMP   BL,2                        { MAJOR FIT ? }
  JL    @R4E_0D
  MOV   CL,BL                       { CL: FIT MAJOR SUIT }
  JMP   @R4E_1

@R4E_0D:
  CMP   CL,4                        { PARTNER BID NT ? }
  JE    @R4E_1
  MOV   CL,BL                       { CL: FIT MINOR SUIT }
  JMP   @R4E_1

@R4E_1:
  CMP   CL,5                        { DOUBLE, REDOUBLE, PASS OF PARTNER }
  JGE   @R4E_10
  CMP   CL,4                        { SUIT BID ? }
  JNE   @R4E_2
  JMP   @R4E_15

@R4E_2:
  MOV   BL,CL
  XOR   BH,BH
  SHL   BX,2
  MOV   AL, byte [EBX+ESI+BSUITMN_] { BSUITMN(NSIDE,SUIT) }
  ADD   AL, byte [EBX+EDI+BSUITMN_] {      + BSUITMN(PSIDE,SUIT)>=8 > }
  CMP   AL,8
  JL    @R4E_10
 {                                    /** SUIT FIT CASE **/ }
  CMP   DL,7                        { RHO PASS ? }
  JE    @R4E_3
  CMP   CL,DL
  JG    @R4E_3
  INC   DH

@R4E_3:
  INC   CH
  CMP   CH,DH
  JGE   @R4E_4
  MOV   CH,DH                       { CH: CHEAPEST LEVEL TO BE ABLE TO BID }

@R4E_4:
  CMP   CH,6
  JGE   @R4E_8
  CMP   CL,1
  JG    @R4E_5
 {                                    / MINOR SUIT / }
  MOV   AL,27
  CMP   CH,5
  JE    @R4E_6
  MOV   AL,25
  CMP   CH,4
  JE    @R4E_6
  MOV   AL,23
  JMP   @R4E_6
 {                                    / MAJOR SUIT / }
@R4E_5:
  MOV   AL,29                       { AL: ALPHA }
  CMP   CH,5
  JNE   @R4E_5B
  CMP   DL,4                        { OPP BID ? }
  JG    @R4E_6
  MOV   AL,27
  JMP   @R4E_6

@R4E_5B:
  MOV   AL,24
  CMP   CH,4
  JE    @R4E_6
  MOV   AL,22

@R4E_6:
  CMP   DL,4                        { RHO BID SUIT OR NT ? }
  JG    @R4E_6_2
                                    { / COMPETITIVE CASE / }
  DEC   AL                          { BETA=1 }
  MOV   BL,CL
  XOR   BH,BH
  SHL   BX,2
  MOV   CH, byte [EBX+ESI+BSUITMN_] { BSUITMX(NSIDE,SUIT)=BSUITMN(NSIDE,SUIT)+1 }
  INC   CH
  MOV   byte [EBX+ESI+BSUITMX_],CH

@R4E_6_2:
  SUB   AL, byte [EDI+BTPMN_]
  JNS   @R4E_7
  XOR   AL,AL

@R4E_7:
  CMP   byte [ESI+BTPMX_],AL
  JLE   @R4E_8                      { BTPMX(NSIDE)=max(min(BTPMX(NSIDE),         }
  MOV   byte [ESI+BTPMX_],AL        {                  ALPHA-BETA-BTPMN(PSIDE)), }
                                    {                  BTPMN(NSIDE))             }
@R4E_8:
  MOV   AL, byte [ESI+BTPMN_]
  CMP   byte [ESI+BTPMX_],AL
  JGE   @R4E_20
  MOV   byte [ESI+BTPMX_],AL
  JMP   @R4E_20

 {                                    /** NO SUIT FIT CASE **/ }
@R4E_10:
  CMP   DL,7                        { RHO PASS ? }
  JE    @R4E_11
  MOV   CH,DH                       { CH: CHEAPEST NT LEVEL TO BE ABLE TO BID }

@R4E_11:
  CMP   CH,7
  JGE   @R4E_14
  MOV   AL,36                       { AL: ALPHA }
  CMP   CH,6
  JGE   @R4E_12
  MOV   AL,33
  CMP   CH,4
  JGE   @R4E_12
  MOV   AL,27
  CMP   CH,3
  JE    @R4E_12
  MOV   AL,24
  CMP   CH,2
  JE    @R4E_12
  MOV   AL,20

@R4E_12:
  SUB   AL, byte [EDI+BHCPMN_]
  JNS   @R4E_13
  XOR   AL,AL

@R4E_13:
  CMP   byte [ESI+BHCPMX_],AL
  JLE   @R4E_14
  MOV   byte [ESI+BHCPMX_],AL       { BHCPMX(NSIDE)=max(min(BHCPMX(NSIDE),ALPHA-BHCPMN(PSIDE)), }
                                    {                   BHCPMN(NSIDE) }
@R4E_14:
  MOV   AL, byte [ESI+BHCPMN_]
  CMP   byte [ESI+BHCPMX_],AL
  JGE   @R4E_20
  MOV   byte [ESI+BHCPMX_],AL
  JMP   @R4E_20

 {                                    /** NOTRUMP CASE **/ }
@R4E_15:
  CMP   CH,7                        { CH: PARTNER'S NT LEVEL }
  JGE   @R4E_20
  MOV   AL,36                       { AL: ALPHA }
  CMP   CH,6
  JGE   @R4E_16
  MOV   AL,32
  CMP   CH,3
  JGE   @R4E_16
  MOV   AL,24
  CMP   CH,2
  JE    @R4E_16
  MOV   AL,22

@R4E_16:
  SUB   AL, byte [EDI+BHCPMN_]
  JNS   @R4E_17
  XOR   AL,AL

@R4E_17:
  CMP   byte [ESI+BHCPMX_],AL
  JLE   @R4E_18
  MOV   byte [ESI+BHCPMX_],AL       { BHCPMX(NSIDE)=max(min(BHCPMX(NSIDE),ALPHA-BHCPMN(PSIDE)), }
                                    {               BHCPMN(NSIDE) }
@R4E_18:
  MOV   AL, byte [ESI+BHCPMN_]
  CMP   byte [ESI+BHCPMX_],AL
  JGE   @R4E_20
  MOV   byte [ESI+BHCPMX_],AL

 {                                    /** CHECK BTPMX>=BHCPMX **/ }
@R4E_20:
  MOV   AL, byte [ESI+BTPMX_]
  CMP   byte [ESI+BHCPMX_],AL
  JLE   @R4E_21
  MOV   byte [ESI+BHCPMX_],AL

@R4E_21:
  JMP   @R7
                                    { / NSIDE=PASS AND DBLBID=1 / }
@R4G:
  CMP   [PTDBLBID_],1
  JNE   @R7
  CMP   [PTDBLEVEL_],6              { PARTNER'S PENALTY DOUBLE ? }
  JGE   @R7
  XOR   BX,BX
  MOV   BL,[PTDBLSUIT_]
  SHL   BX,2
  CMP   byte [EBX+EDI+BSUITMN_],3   { BSUITMN(PSIDE,PTDBLSUIT)>=3 ? }
  JGE   @R7

  MOV   [DBLBID_],0                 { DBLBID=0 }
  MOV   [DBLARTIF_],0               { DBLARTIF=0 }
  MOV   AL,[PTDBLSUIT_]
  MOV   [DBLSUIT_],AL               { DBLSUIT=PTDBLSUIT }
  MOV   AL,[PTDBLEVEL_]
  MOV   [DBLEVEL_],AL               { DBLEVEL=PTDBLEVEL }
  MOV   [PENALTYPASS_],1
  JMP   @R4C

 {     *** SUIT BID *** }

@R5:
  MOV   [MJFIT_],0
  MOV   [MNFIT_],0
  MOV   AL, byte [ESI+BSUITMN_+12]  { AL: TOTAL LENGTH OF SPADE }
  ADD   AL, byte [EDI+BSUITMN_+12]
  CMP   AL,8
  JL    @R5_0A
  MOV   [MJFIT_],1
  JMP   @R5_1

@R5_0A:
  MOV   AL, byte [ESI+BSUITMN_+8]   { AL: TOTAL LENGTH OF HEART }
  ADD   AL, byte [EDI+BSUITMN_+8]
  CMP   AL,8
  JL    @R5_0B
  MOV   [MJFIT_],1
  JMP   @R5_1

@R5_0B:
  MOV   AL, byte [ESI+BSUITMN_+4]   { AL: TOTAL LENGTH OF DIAMOND }
  ADD   AL, byte [EDI+BSUITMN_+4]
  CMP   AL,8
  JL    @R5_0C
  MOV   [MNFIT_],1
  JMP   @R5_1

@R5_0C:
  MOV   AL, byte [ESI+BSUITMN_]     { AL: TOTAL LENGTH OF CLUB }
  ADD   AL, byte [EDI+BSUITMN_]
  CMP   AL,8
  JL    @R5_1
  MOV   [MNFIT_],1

@R5_1:
  CMP   [LEVEL_],4
  JL    @R5_1B
  CMP   [NSIDE_],1
  JG    @R5_1A
  CMP   [BID4NS_],7
  JNE   @R5_1B
  MOV   AL,[SUIT_]
  MOV   [BID4NS_],AL                { BIDNS=SUIT IF NS BID 4+LEVEL }
  JMP   @R5_1B

@R5_1A:
  CMP   [BID4EW_],7
  JNE   @R5_1B
  MOV   AL,[SUIT_]
  MOV   [BID4EW_],AL                { BIDEW=SUIT IF EW BID 4+LEVEL }

@R5_1B:
  MOV   BL,[SUIT_]
  XOR   BH,BH
  SHL   BX,2
  MOV   AL, byte [EBX+ESI+BSUITMN_] { DL: TOTLENGT = BSUITMN(NSIDE,SUIT) }
  MOV   AH, byte [EBX+EDI+BSUITMN_] {              + BSUITMN(PSIDE,SUIT) }
  MOV   DL, AL                      {              - DFITFLG(NSIDE,SUIT) }
  ADD   DL, AH                      {              - DFITFLG(PSIDE,SUIT) }
  SUB   DL, byte [EBX+ESI+DFITFLG_]
  SUB   DL, byte [EBX+EDI+DFITFLG_]
  MOV   [TOTLENGT_],DL

  CMP   DL,8
  JL    @R5_1C
  INC   byte [EBX+ESI+AFTERFIT_]    { AFTERFIT(NSIDE,SUIT)=AFTERFIT(NSIDE,SUIT)+1 }
                                    { IF TOTLENGT>=8                              }
@R5_1C:
  MOV   [OPPSUITF_],0
  ADD   BX,SI
  XOR   BX,2
  MOV   DL, byte [EBX+BSUITMN_]
  XOR   BX,1
  CMP   DL, byte [EBX+BSUITMN_]
  JGE   @R5_1E
  MOV   DL, byte [EBX+BSUITMN_]

@R5_1E:                             { DL: max(BSUITMN(OPP SIDE,SUIT),4) }
  CMP   DL,4
  JGE   @R5_1F
  MOV   DL,4

@R5_1F:
  CMP   AL,DL                       { REAL SUIT OF OUR SIDE ? }
  JGE   @R5_1N
  CMP   AH,DL
  JGE   @R5_1N
                                    { CLUB SUIT ONLY }
  CMP   byte [EBX+PSUITMN_],3       { 3-CARD OR LONGER (REAL SUIT) ? }
  JGE   @R5_1K                      { CHECK USING PSUITMN BECAUSE    }
  XOR   BX,1                        { WHEN PENALTY DOUBLE, BSUITMN=3 }
  CMP   byte [EBX+PSUITMN_],3       { MUST BE SAME CONDITION AS ASM_CALBID }
  JGE   @R5_1K
  JMP   @R5_1N

@R5_1K:
  CMP   BX,4
  JL    @R5_1M                      { NON CLUB SUIT }
  CMP   byte [EBX+BSUITMN_],4       { 4-CARD OR LONGER (REAL SUIT) ? }
  JGE   @R5_1M                      { CHECK USING BSUITMN            }
  XOR   BX,1                        { MUST BE SAME CONDITION AS ASM_CALBID }
  CMP   byte [EBX+BSUITMN_],4
  JGE   @R5_1M
  CMP   byte [EBX+PSUITMN_],3       { BOTH OPPS SHOW 3+ CARD ? }
  JL    @R5_1N
  XOR   BX,1
  CMP   byte [EBX+PSUITMN_],3
  JGE   @R5_1M
  JMP   @R5_1N

@R5_1M:
  MOV   [OPPSUITF_],1

@R5_1N:
  CMP   [TOTLENGT_],8               { TOTLENGT>=8 ? }
  JL    @R5_2
  JMP   @R5_3_1

@R5_2:
  MOV   BL,[SUIT_]
  CMP   BL,[AGSUIT_]                { QUEEN ASKING BID ? }
  JE    @R5_2D
  CMP   [LEVEL_],5
  JNE   @R5_2D
  CMP   [FQASK_],1
  JE    @R5_2B
  CMP   [FQASK_],2
  JNE   @R5_2D
  CMP   [SUIT_],2                   { 4NT(RKCB)-5D-5H ? }
  JNE   @R5_2D
  JMP   @R5_2C

@R5_2B:
  CMP   [SUIT_],1                   { 4NT(RKCB)-5C-5D ? }
  JNE   @R5_2D

@R5_2C:
  MOV   [ALT_],1008                 { ALT=1008 }
  XOR   BX,BX
  MOV   BL,[NSIDE_]
  MOV   byte [EBX+QUEENFLG_],0      { BIDDER DOES NOT HAVE TRUMP QUEEN }
  SHR   BX,1                        { BX: I }
  MOV   byte [EBX+ST2_],1           { ST2(I)=1 (FORCING) }
  JMP   @R7

@R5_2D:
  XOR   BX,BX
  MOV   BL,[SUIT_]
  SHL   BX,2                        { BX: SUIT }
  CMP   [OPPSUITF_],0               { OPPSUITF=0 AND }
  JNE   @R5_2_0                     { CAUTION: WHEN PENALTY DOUBLE, BSUITMN=3 }
  CMP   byte [EBX+ESI+BSUITMN_],3   { BSUITMN(NSIDE,SUIT)>=3 OR }
  JGE   @R5_3
  CMP   byte [EBX+EDI+BSUITMN_],3   { BSUITMN(PSIDE,SUIT)>=3 OR }
  JGE   @R5_3

@R5_2_0:
  CMP   [MJFIT_],0                  { ESCAPE BID TO 5NT ? }
  JNE   @R5_2_0A
  CMP   [F4NT_],2
  JNE   @R5_2_0A
  CMP   [LEVEL_],5
  JNE   @R5_2_0A

  XOR   BX,BX
  MOV   BL,[NSIDE_]
  SHR   BX,1                        { BX: I }
  MOV   byte [EBX+ST2_],1           { ST2(I)=1 (FORCING) }
  MOV   [COMPBID_],0
  JMP   @R6

@R5_2_0A:
  CMP   [OPPSUITF_],1               { OPPONENT'S BID SUIT? }
  JNE   @R5_2_1
  CMP   [LEVEL_],3
  JG    @R5_2_0A_2
  CMP   [JMPBID_],0
  JNE   @R5_2_0C
  CMP   [DBLBID_],1                 { ESCAPE BID ? }
  JE    @R5_2_0B
  CMP   byte [ESI+BTPMN_],5         { BTPMN(NSIDE)=<5 and COMPBID=0 and }
  JG    @R5_2_0C                    { MJFIT=0 and MNFIT=0 ? }
  CMP   [COMPBID_],0
  JNE   @R5_2_0C
  CMP   [MJFIT_],0
  JNE   @R5_2_0C
  CMP   [MNFIT_],0
  JNE   @R5_2_0C
  JMP   @R5_2_0B

@R5_2_0A_2:                         { LEVEL>=4 AND NO AGREED SUIT ? }
  XOR   BX,BX
  MOV   BL,[NSIDE_]
  CMP   byte [EBX+PERSON_],0        { COMPUTER PLAYER'S BID ? }
  JNE   @R5_2_0C
  CMP   [MJFIT_],0
  JNE   @R5_2_0C
  CMP   [MNFIT_],0
  JNE   @R5_2_0C

@R5_2_0B:
  XOR   BX,BX
  MOV   BL,[SUIT_]
  SHL   BX,2                        { BX: SUIT }
  MOV   AL,[LEVEL_]
  ADD   AL,4
  MOV   AH,8
  SUB   AH, byte [EBX+EDI+BSUITMN_]
  CMP   AH,0
  JG    @R5_2_0B_1
  MOV   AH,1

@R5_2_0B_1:
  CMP   AL,AH
  JLE   @R5_2_0B_2
  MOV   AL,AH

@R5_2_0B_2:
  MOV   byte [EBX+ESI+BSUITMN_],AL   { BSUITMN(NSIDE,SUIT)=min(LEVEL+4, }
  DEC   AL                           { 8-BSUITMN(PSIDE,SUIT)) }
  MOV   byte [EBX+ESI+PSUITMN_],AL   { PSUITMN(NSIDE,SUIT)=BSUITMN(NSIDE,SUIT)-1 }
  JMP   @R6

@R5_2_0C:
  XOR   BX,BX
  MOV   BL,[SUIT_]
  MOV   byte [EBX+CUEBYSIM_],1       { CUEBYSIM(SUIT)=1 }
  MOV   [CUEBID_],2
  MOV   [DBLBID_],0
  MOV   [COMPBID_],0
  CMP   [LEVEL_],5
  JLE   @R5_2_0D
  JMP   @R5_2_0E

@R5_2_0D:
  XOR   BX,BX
  MOV   BL,[NSIDE_]
  SHR   BX,1                        { BX: I }
  MOV   byte [EBX+ST2_],1           { ST2(I)=1 (FORCING) }
  MOV   [ALT_],1001

  MOV   BL,[NSIDE_]
  CMP   byte [EBX+PERSON_],0        { COMPUTER PLAYER'S BID ? }
  JNE   @R5_2_0E
  CMP   [LEVEL_],3
  JG    @R5_2_0E
                                    { /* CHECK OTHER OPP SUIT */ }
  MOV   CL,3                        { CL: SUIT NO. }

@R5_2_0D_2:
  CMP   CL,[SUIT_]
  JE    @R5_2_0D_6

  MOV   BL,CL
  SHL   BX,2
  ADD   BL,[NSIDE_]
  MOV   AL, byte [EBX+BSUITMN_]
  XOR   BX,1
  CMP   AL, byte [EBX+BSUITMN_]
  JGE   @R5_2_0D_3
  MOV   AL, byte [EBX+BSUITMN_]

@R5_2_0D_3:
  CMP   AL,4                        { REAL SUIT OF OUR SIDE ? }
  JGE   @R5_2_0D_6
  MOV   BL,CL
  CMP   byte [OPPSUIT_+EBX],1       { OPPONENT'S BID SUIT ? }
  JNE   @R5_2_0D_6

  MOV   BL,[SUIT_]
  SHL   BX,2
  ADD   BL,[NSIDE_]
  MOV   byte [EBX+BSUITMN_],3       { BSUITMN(NSIDE,SUIT)=3 }
  MOV   byte [EBX+PSUITMN_],2       { PSUITMN(NSIDE,SUIT)=2 }
  JMP   @R5_2_0E

@R5_2_0D_6:
  DEC   CL
  JNS   @R5_2_0D_2

@R5_2_0E:
  CMP   [MJFIT_],1
  JE    @R6
  MOV   BX,12

{***** SUIT LOOP  BX=12,8,4,0 *****}

@R5_2_0F:
  CMP   [LEVEL_],4                  { LEVEL>=4 ? }
  JGE   @R5_2_0G
  CMP   byte [EBX+ESI+BSUITMN_],2   { BSUITMN(NSIDE,I)>=2 ? }
  JGE   @R5_2_0G
  CMP   byte [EBX+ESI+BSUITMX_],2   { BSUITMX(NSIDE,I)<2 ? }
  JL    @R5_2_0G
  CMP   byte [EBX+BSUITMN_],2
  JG    @R5_2_0G
  CMP   byte [EBX+BSUITMN_+1],2
  JG    @R5_2_0G
  CMP   byte [EBX+BSUITMN_+2],2
  JG    @R5_2_0G
  CMP   byte [EBX+BSUITMN_+3],2
  JG    @R5_2_0G
  MOV   byte [EBX+ESI+BSUITMN_],2   { BSUITMN(NSIDE,I)=2 }
  CMP   byte [EBX+ESI+PSUITMN_],2   { PSUITMN(NSIDE,I)>=2 ? }
  JGE   @R5_2_0G
  MOV   byte [EBX+ESI+PSUITMN_],1   { PSUITMN(NSIDE,I)=1 }

@R5_2_0G:
  CMP   BX,4
  JLE   @R5_2_0K
  CMP   byte [EBX+EDI+BSUITMN_],4   { PARTNER'S BID MAJOR ? }
  JL    @R5_2_0K
  MOV   AL,7
  SUB   AL, byte [EBX+EDI+BSUITMN_]
  JNS   @R5_2_0H
  XOR   AL,AL

@R5_2_0H:
  CMP   byte [EBX+ESI+BSUITMX_],AL  { BSUITMX(NSIDE,I)>7-BSUITMN(PSIDE,I) ? }
  JLE   @R5_2_0L
  CMP   byte [EBX+ESI+BSUITMN_],AL  { BSUITMN(NSIDE,I)<=7-BSUITMN(PSIDE,I) ? }
  JG    @R5_2_0L
  MOV   byte [EBX+ESI+BSUITMX_],AL  { BSUITMX(NSIDE,I)=7-BSUITMN(PSIDE,I) }
  MOV   byte [EBX+ESI+PSUITMX_],AL  { PSUITMX(NSIDE,I)=7-BSUITMN(PSIDE,I) }
  JMP   @R5_2_0L

@R5_2_0K:
  CMP   byte [EBX+ESI+BSUITMX_],5
  JLE   @R5_2_0L
  CMP   byte [EBX+BSUITMN_],2
  JG    @R5_2_0L
  CMP   byte [EBX+BSUITMN_+1],2
  JG    @R5_2_0L
  CMP   byte [EBX+BSUITMN_+2],2
  JG    @R5_2_0L
  CMP   byte [EBX+BSUITMN_+3],2
  JG    @R5_2_0L
  MOV   byte [EBX+ESI+BSUITMX_],5   { BSUITMX(NSIDE,I)=5 }
  MOV   byte [EBX+ESI+PSUITMX_],6   { PSUITMX(NSIDE,I)=6 }

@R5_2_0L:
  SUB   BX,4
  JNS   @R5_2_0F
  JMP   @R6

@R5_2_1:
  CMP   [MJFIT_],1
  JNE   @R5_2_1A
  JMP   @R5_2_1B

@R5_2_1A:
  CMP   [MNFIT_],1
  JNE   @R5_2_1E
  CMP   [LEVEL_],4
  JL    @R5_2_1E
  CMP   [JMPBID_],0                 { NON JUMP BID ? }
  JE    @R5_2_1B
  CMP   [REVERSE_],0
  JE    @R5_2_1E

@R5_2_1B:
  MOV   [CUEBID_],2
  MOV   [COMPBID_],0
  CMP   [LEVEL_],5
  JLE   @R5_2_1C
  JMP   @R6

@R5_2_1C:
  XOR   BX,BX
  MOV   BL,[NSIDE_]
  SHR   BX,1                        { BX: I }
  MOV   byte [EBX+ST2_],1           { ST2(I)=1 (FORCING) }
  MOV   [ALT_],1001
  JMP   @R6

@R5_2_1E:
  MOV   [NEWSUIT_],1                { NEWSUIT=1 IF BSUITMN(PSIDE,SUIT)>=2 }
  CMP   byte [EBX+EDI+BSUITMN_],2
  JGE   @R5_2_1E2
  MOV   AX,DI
  CMP   AL,[OVSIDE_]                {           OR PARTNER MAKE TAKEOUT DOUBLE }
  JNE   @R5_2_1E1
  CMP   [OVTKOUT_],0
  JNE   @R5_2_1E2

@R5_2_1E1:
  MOV   [NEWSUIT_],2                { NEWSUIT=2 OTHERWISE }

@R5_2_1E2:
  MOV   byte [EBX+ESI+BSUITMN_],4   { BSUITMN(NSIDE,SUIT)=4 }
  MOV   byte [EBX+ESI+PSUITMN_],4   { PSUITMN(NSIDE,SUIT)=4 }
  CMP   [JMPBID_],1
  JNE   @R5_2_1E3
  CMP   [REVERSE_],1
  JNE   @R5_2_1E4

@R5_2_1E3:
  CMP   [LEVEL_],4
  JL    @R5_2_1F
  CMP   [ST_],0
  JNE   @R5_2_1F

@R5_2_1E4:
  MOV   AL,[LEVEL_]
  INC   AL
  ADD   AL,[JMPBID_]
  CMP   AL,5
  JGE   @R5_2_1E5
  MOV   AL,5

@R5_2_1E5:
  MOV   byte [EBX+ESI+BSUITMN_],AL  { BSUITMN(NSIDE,SUIT)=max(5,LEVEL+1+JMPBID) }
                                    { IF (LEVEL>=4 AND ST=0) OR (JMPBID=1 AND REVERSE=0) }
  MOV   byte [EBX+ESI+DFITFLG_],1   { DFITFLG(NSIDE,SUIT)=1 }

@R5_2_1F:
  PUSH  BX
  ADD   BX,4
  CMP   BX,8
  JGE   @R5_2_1K
  CMP   byte [EBX+ESI+BSUITMN_],3   { BSUITMN(NSIDE,*)=4 IF =3 }
  JNE   @R5_2_1H
  MOV   byte [EBX+ESI+BSUITMN_],4

@R5_2_1H:
  CMP   byte [EBX+ESI+PSUITMN_],3
  JNE   @R5_2_1K                    { PSUITMN(NSIDE,*)=4 IF =3 }
  MOV   byte [EBX+ESI+PSUITMN_],4

@R5_2_1K:
  POP   BX
  PUSH  BX

@R5_2_1K2:
  SUB   BX,4
  JS    @R5_2_1K6
  CMP   byte [EBX+ESI+BSUITMN_],3   { BSUITMN(NSIDE,*)=4 IF =3 }
  JNE   @R5_2_1K2                   { DFITFLG(NSIDE,*)=1 }
  CMP   byte [EBX+ESI+PSUITMN_],3
  JNE   @R5_2_1K2
  MOV   byte [EBX+ESI+BSUITMN_],4
  MOV   byte [EBX+ESI+DFITFLG_],1
  JMP   @R5_2_1K2

@R5_2_1K6:
  POP   BX
  CMP   [JMPBID_],1                 { IF JMPBID=1 OR (LEVEL>=4 AND ST=0) THEN }
  JE    @R5_2_1L
  CMP   [LEVEL_],4                  { BSUITMN(NSIDE,*)=5 IF =4 }
  JL    @R5_2_1X                    { FOR EXAMPLE, * = H,C  IF SUIT=D }
  CMP   [ST_],0
  JNE   @R5_2_1X

@R5_2_1L:
  MOV   AX,BX
  CMP   BX,12
  JE    @R5_2_1M
  CMP   BX,4
  JE    @R5_2_1M
  ADD   BX,4

@R5_2_1M:
  CMP   AX,BX                         { CURRENT SUIT ? }
  JE    @R5_2_1P
  CMP   byte [EBX+ESI+BSUITMN_],4
  JNE   @R5_2_1P
  MOV   byte [EBX+ESI+BSUITMN_],5   { BSUITMN(NSIDE,suit)=5 }
  MOV   byte [EBX+ESI+DFITFLG_],1   { DFITFLG(NSIDE,suit)=1 }
  CMP   byte [EBX+ESI+PSUITMN_],3   { PSUITMN(NSIDE,suit)=3 ? }
  JG    @R5_2_1P
  MOV   byte [EBX+ESI+PSUITMN_],4   { PSUITMN(NSIDE,suit)=4 }

@R5_2_1P:
  SUB   BX,4
  JNS   @R5_2_1M
  MOV   BX,AX

 {-------- CHECK OPENER'S SECOND BID ? }

@R5_2_1X:
  PUSH  DI
  XOR   DI,DI

@R5_2_2:
  CMP   byte [BIDSEQ2_+EDI],7       { PASS ? }
  JNE   @R5_2_4
  INC   DI
  JMP   @R5_2_2

@R5_2_4:
  CMP   byte [BIDSEQ2_+EDI],4
  JE    @R5_2_8
  CMP   byte [BIDSEQ3_+EDI],2
  JGE   @R5_2_8
  MOV   CL, byte [BIDSEQ2_+EDI]     { CL: OPENING SUIT }
  MOV   AL, byte [BIDSEQ1_+EDI]
  XOR   AH,AH                       { AX: 1 IN A SUIT OPENING SIDE. }
  CMP   SI,AX                       { NSIDE IS OPENER ? }
  JNE   @R5_2_8

  MOV   BL,[SUIT_]                  { / CURRENT BID SUIT / }
  XOR   BH,BH
  SHL   BX,2
  CMP   byte [EBX+ESI+BSUITMN_],6
  JL    @R5_2_5
  DEC   byte [EBX+ESI+BSUITMN_]     { BSUITMN(NSIDE,suit)=BSUITMN(NSIDE,suit)-1  }
                                    { if BSUITMN(NSIDE,suit)>=6 }
@R5_2_5:
  CMP   byte [EBX+ESI+BSUITMN_],5
  JGE   @R5_2_6
  CMP   [SUIT_],2                   { MAJOR BID ? }
  JGE   @R5_2_8
  CMP   [REVERSE_],1                { REVERSE=1 OR LEVEL>=3 ? }
  JE    @R5_2_6
  CMP   [LEVEL_],3
  JL    @R5_2_8


@R5_2_6:
  MOV   BL,CL                       { / OPENING SUIT / }
  SHL   BX,2
  CMP   byte [EBX+ESI+BSUITMN_],4   { BSUITMN(NSIDE,suit)=<4 ? }
  JG    @R5_2_8
  MOV   byte [EBX+ESI+BSUITMN_],5   { BSUITMN(NSIDE,suit)=5 }
  MOV   byte [EBX+ESI+DFITFLG_],1   { DFITFLG(NSIDE,suit)=1 }
  CMP   byte [EBX+ESI+PSUITMN_],3   { PSUITMN(NSIDE,suit)=3 ? }
  JG    @R5_2_8
  MOV   byte [EBX+ESI+PSUITMN_],4   { PSUITMN(NSIDE,suit)=4 }

@R5_2_8:
  POP   DI

 {-------- CHECK FIRST BID ? }

  XOR   AX,AX
  CMP   byte [ESI+BSUITMN_],3
  JLE   @R5_2_8A
  ADD   AL, byte [ESI+BSUITMN_]

@R5_2_8A:
  CMP   byte [ESI+BSUITMN_+4],3
  JLE   @R5_2_8B
  ADD   AL, byte [ESI+BSUITMN_+4]

@R5_2_8B:
  CMP   byte [ESI+BSUITMN_+8],3
  JLE   @R5_2_8C
  ADD   AL, byte [ESI+BSUITMN_+8]

@R5_2_8C:
  CMP   byte [ESI+BSUITMN_+12],3
  JLE   @R5_2_8D
  ADD   AL, byte [ESI+BSUITMN_+12]

@R5_2_8D:
  CMP   AL,7                        { FIRST BID SUIT? }
  JLE   @R5_2_8E
  JMP   @R5B

@R5_2_8E:
  CMP   [LEVEL_],5
  JL    @R5_2_9
  CMP   byte [EBX+EDI+BSUITMN_],2   { BSUITMN(PSIDE,SUIT)>=2 ? }
  JGE   @R5_2_8F
  MOV   byte [EBX+ESI+BSUITMN_],7   { BSUITMN(NSIDE,SUIT)=7        IF LEVEL>=5 }
  MOV   byte [EBX+ESI+PSUITMN_],6   { PSUITMN(NSIDE,SUIT)=6+JMPBID IF LEVEL>=5 }
  MOV   AL,[JMPBID_]
  ADD   byte [EBX+ESI+PSUITMN_],AL
  MOV   byte [EBX+ESI+DFITFLG_],0   { DFITFLG(NSIDE,SUIT)=0 }
  JMP   @R5B

@R5_2_8F:
  MOV   byte [EBX+ESI+BSUITMN_],6   { BSUITMN(NSIDE,SUIT)=6  IF LEVEL>=5 }
  MOV   byte [EBX+ESI+PSUITMN_],6   { PSUITMN(NSIDE,SUIT)=6  IF LEVEL>=5 }
  MOV   byte [EBX+ESI+DFITFLG_],0   { DFITFLG(NSIDE,SUIT)=0 }
  JMP   @R5B

@R5_2_9:
  CMP   byte [EDI+BSUITMN_],7       { PARTNER HAS 7+CARD SUIT }
  JGE   @R5_2_9B
  CMP   byte [EDI+BSUITMN_+4],7
  JGE   @R5_2_9B
  CMP   byte [EDI+BSUITMN_+8],7
  JGE   @R5_2_9B
  CMP   byte [EDI+BSUITMN_+12],7
  JGE   @R5_2_9B
  CMP   [DBLBID_],1                 { PARTNER HAS 6-CARD SUIT AND DOUBLED }
  JNE   @R5_2_9A
  CMP   byte [EDI+BSUITMN_],6
  JE    @R5_2_9B
  CMP   byte [EDI+BSUITMN_+4],6
  JE    @R5_2_9B
  CMP   byte [EDI+BSUITMN_+8],6
  JE    @R5_2_9B
  CMP   byte [EDI+BSUITMN_+12],6
  JE    @R5_2_9B

@R5_2_9A:
  MOV   AH,0
  JMP   @R5_2_9C

@R5_2_9B:                           { ALPHA=1 IF PARTNER HAS 7+CARD SUIT OR }
  MOV   AH,1                        {            PARTNER HAS 6-CARD AND DOUBLED }
                                    {      =0 OTHERWISE }
@R5_2_9C:
  CMP   [LEVEL_],3
  JG    @R5_2_A
  JE    @R5_2_B
  CMP   [LEVEL_],2
  JE    @R5_2_B
  JMP   @R5B

@R5_2_A:
  MOV   byte [EBX+ESI+BSUITMN_],6   { BSUITMN(NSIDE,SUIT)=6+ALPHA  IF LEVEL=4 }
  ADD   byte [EBX+ESI+BSUITMN_],AH
  MOV   byte [EBX+ESI+PSUITMN_],5   { PSUITMN(NSIDE,SUIT)=5+ALPHA+JMPBID IF LEVEL=4 }
  ADD   byte [EBX+ESI+PSUITMN_],AH
  MOV   AL,[JMPBID_]
  ADD   byte [EBX+ESI+PSUITMN_],AL
  MOV   byte [EBX+ESI+DFITFLG_],0   { DFITFLG(NSIDE,SUIT)=0 }
  JMP   @R5B

@R5_2_B:
  MOV   byte [EBX+ESI+BSUITMN_],5   { BSUITMN(NSIDE,SUIT)=5+ALPHA  IF LEVEL=2 OR 3 }
  CMP   [LEVEL_],2                  {  OR                                          }
  JE    @R5_2_D                     { BSUITMN(NSIDE,SUIT)=5+JMPBID IF LEVEL= 3     }
  CMP   [JMPBID_],1
  JNE   @R5_2_D
  MOV   AH,1

@R5_2_D:
  ADD   byte [EBX+ESI+BSUITMN_],AH
  MOV   byte [EBX+ESI+DFITFLG_],0   { DFITFLG(NSIDE,SUIT)=0 }
  JMP   @R5B

 {    **** 8-CARD NON-SURE FIT? **** }
@R5_3:
  MOV   AL, byte [EBX+ESI+BSUITMN_]
  ADD   AL, byte [EBX+EDI+BSUITMN_] { BSUITMN(NSIDE,SUIT)+BSUITMN(PSIDE,SUIT)>=8 ? }
  CMP   AL,8
  JL    @R5_3_1F

@R5_3_1:
  MOV   byte [EBX+ESI+DFITFLG_],0   { DFITFLG(NSIDE,SUIT)=0 }
  MOV   AL, byte [EBX+ESI+BSUITMN_]
  MOV   byte [EBX+ESI+PSUITMN_],AL  { PSUITMN(NSIDE,SUIT)=BSUITMN(NSIDE,SUIT) }
  CMP   [SUIT_],2                   { SUIT>=2 ? }
  JGE   @R6

  CMP   [MJFIT_],1                  { MJFIT=1 ? }
  JNE   @R5B
  CMP   [LEVEL_],5                  { LEVEL>=5 ? }
  JL   @R5B
  MOV   AL, byte [EBX+ESI+BSUITMN_]
  ADD   AL, byte [EBX+EDI+BSUITMN_] { BSUITMN(NSIDE,SUIT)+BSUITMN(PSIDE,SUIT)=8 ? }
  CMP   AL,8
  JG    @R5B                        { ASSUME 9+ MINOR FIT IF MAJOR FIT IS ALREADY FOUND }
  INC   byte [EBX+ESI+BSUITMN_]     { BSUITMN(NSIDE,SUIT)=BSUITMN(NSIDE,SUIT)+1 }
  JMP   @R5B

 {    **** REBID CASE ? **** }

@R5_3_1F:
  MOV   [ASSUME6_],0                { ASSUME6=0 }
  CMP   byte [EBX+ESI+BSUITMN_],3   { BSUITMN(NSIDE,SUIT)<3 ? }
  JGE   @R5_3_1G
  JMP   @R5_6

@R5_3_1G:
  CMP   byte [EBX+ESI+BSUITMN_],4   { BSUITMN(NSIDE,SUIT)>=5 ? }
  JG    @R5_3_3
  JE    @R5_3_1H                    { BSUITMN(NSIDE,SUIT)=4 ? }
  CMP   byte [EBX+EDI+BSUITMN_],1   { BSUITMN(NSIDE,SUIT)=3 AND }
  JLE   @R5_3_1H                    { BSUITMN(PSIDE,SUIT)=<1  ? }
  JMP   @R5_6

@R5_3_1H:
  CMP   [ST_],0
  JNE   @R5_3_1S
  CMP   [LEVEL_],3
  JL    @R5_3_1S
  CMP   byte [EBX+EDI+BSUITMN_],0   { LEVEL>=3 AND BSUITMN(PSIDE,SUIT)=0 ? }
  JE    @R5_3_1J
  CMP   [LEVEL_],3
  JE    @R5_3_1S
  CMP   byte [EBX+EDI+BSUITMN_],1   { LEVEL>=4 AND BSUITMN(PSIDE,SUIT)=1 ? }
  JG    @R5_3_1S

@R5_3_1J:                           { NO OTHER 5-CARD SUIT ? (LLEVEL=>4) }
  MOV   AL,5                        { NO OTHER 4-CARD SUIT ? (LLEVEL=3)}
  CMP   [LEVEL_],3
  JG    @R5_3_1K
  MOV   AL,4

@R5_3_1K:
  CMP   byte [ESI+BSUITMN_],AL      { CLUB SUIT ? }
  JL    @R5_3_1L
  CMP   BX,0
  JNE   @R5_3_1S

@R5_3_1L:
  CMP   byte [4+ESI+BSUITMN_],AL    { DIAMON SUIT ? }
  JL    @R5_3_1M
  CMP   BX,4
  JNE   @R5_3_1S

@R5_3_1M:
  CMP   byte [8+ESI+BSUITMN_],AL    { HEART SUIT ? }
  JL    @R5_3_1N
  CMP   BX,8
  JNE   @R5_3_1S

@R5_3_1N:
  CMP   byte [12+ESI+BSUITMN_],AL   { SPADE SUIT ? }
  JL    @R5_3_2
  CMP   BX,12
  JNE   @R5_3_1S
  JMP   @R5_3_2

@R5_3_1S:
  MOV   byte [EBX+ESI+BSUITMN_],4   { BSUITMN(NSIDE,SUIT)=4 }
  MOV   byte [EBX+ESI+PSUITMN_],4   { PSUITMN(NSIDE,SUIT)=4 }
  JMP   @R5_3_3

@R5_3_2:
  MOV   byte [EBX+ESI+BSUITMN_],5   { BSUITMN(NSIDE,SUIT)=5 }
                                    { IF LEVEL>=4 AND NO OTHER 5-CARD SUITS AND }
                                    { IF LEVEL=3 AND NO OTHER 4-CARD SUITS }
  MOV   byte [EBX+ESI+PSUITMN_],5   { PSUITMN(NSIDE,SUIT)=5 }
  MOV   byte [EBX+ESI+OSUITMN_],5   { OSUITMN(NSIDE,SUIT)=5 }
  MOV   [ASSUME6_],1                { ASSUME 6-CARD SUIT }


@R5_3_3:
  MOV   [REBID_],2                  { REBID=2 IF BSUITMN(PSIDE,SUIT)<2}
  CMP   byte [EBX+EDI+BSUITMN_],2
  JL    @R5_3_3A
  MOV   [REBID_],1                  { REBID=1 IF BSUITMN(PSIDE,SUIT)>=2}

@R5_3_3A:
  PUSH  EBX
  XOR   BX,BX
  CMP   byte [EBX+BIDSEQ2_],7       { 1ST HAND PASS ? }
  JNE   @R5_3_3B
  INC   BX
  CMP   byte [EBX+BIDSEQ2_],7       { 2ND HAND PASS ? }
  JNE   @R5_3_3B
  INC   BX
  CMP   byte [EBX+BIDSEQ2_],7       { 3RD HAND PASS ? }
  JNE   @R5_3_3B
  INC   BX

@R5_3_3B:
  MOV   AL, byte [EBX+BIDSEQ2_]
  CMP   AL,4
  JGE   @R5_3_3D
  CMP   AL,[SUIT_]                  { OPENING SUIT = BID SUIT ? }
  JE    @R5_3_3D
  MOV   DL, byte [EBX+BIDSEQ1_]
  XOR   DH,DH
  CMP   DX,SI                       { NSIDE'S BID ? }
  JNE   @R5_3_3D
  CMP   byte [EBX+BIDSEQ3_],1       { ONE IN A SUIT OPENING ? }
  JNE   @R5_3_3D

  MOV   BL,AL
  SHL   BX,2                        { BX: OPENING SUIT }
  CMP   byte [EBX+ESI+BSUITMN_],3   { BSUITMN(NSIDE,SUIT)=3 ? }
  JL    @R5_3_3D
  CMP   byte [EBX+ESI+BSUITMN_],4   { BSUITMN(NSIDE,SUIT)=4 ? }
  JG    @R5_3_3D
  MOV   byte [EBX+ESI+BSUITMN_],5   { BSUITMN(NSIDE,OPENING SUIT)=5 }
  MOV   byte [EBX+ESI+PSUITMN_],4   { PSUITMN(NSIDE,OPENING SUIT)=4 }
  MOV   byte [EBX+ESI+OSUITMN_],4   { OSUITMN(NSIDE,OPENING SUIT)=4 }

@R5_3_3D:
  POP   EBX

  CMP   byte [EBX+ESI+BSUITMN_],7   { BSUITMN(NSIDE,SUIT)>=7 ? }
  JL    @R5_3_3E
  MOV   byte [EBX+ESI+DFITFLG_],0
  JMP   @R5B

@R5_3_3E:
  MOV   AL,[JMPBID_]
  CMP   AL,0
  JE    @R5_3_3F
  CMP   [LEVEL_],4
  JGE   @R5_3_3F
  CMP   [ASSUME6_],0
  JE    @R5_3_3F
  XOR   AL,AL                       { DO NOT ADD JMPBID IF LEVEL=<3 AND ASSUME6=1 }

@R5_3_3F:
  MOV   DL, byte [EBX+ESI+PSUITMN_] { DL: ORIGINAL PSUITMN }
  MOV   DH, byte [EBX+ESI+OSUITMN_] { DH: ORIGINAL OSUITMN }
  ADD   byte [EBX+ESI+BSUITMN_],AL
  ADD   byte [EBX+ESI+PSUITMN_],AL
  ADD   byte [EBX+ESI+OSUITMN_],AL

  INC   byte [EBX+ESI+BSUITMN_]     { BSUITMN(NSIDE,SUIT) =                }
  MOV   AL,8                        {    min(BSUITMN(NSIDE,SUIT)+1+JMPBID, }
  SUB   AL, byte [EBX+EDI+BSUITMN_] {        8-BSUITMN(PSIDE,SUIT))        }
  JS    @R5_3_3G
  CMP   byte [EBX+ESI+BSUITMN_],AL
  JLE   @R5_3_3G
  MOV   byte [EBX+ESI+BSUITMN_],AL

  CMP   byte [EBX+ESI+PSUITMN_],AL
  JLE   @R5_3_3G
  MOV   byte [EBX+ESI+PSUITMN_],AL
  CMP   byte [EBX+ESI+OSUITMN_],AL
  JLE   @R5_3_3G
  MOV   byte [EBX+ESI+OSUITMN_],AL

@R5_3_3G:
  CMP   byte [EBX+ESI+BSUITMN_],7   { BSUITMN(NSIDE,SUIT)>=7 ? }
  JL    @R5_3_3H
  MOV   byte [EBX+ESI+BSUITMN_],7
  JMP   @R5_4

@R5_3_3H:
  CMP   [JMPBID_],1
  JE    @R5_4
  MOV   AL, byte [EBX+ESI+BSUITMN_]
  ADD   AL, byte [EBX+EDI+BSUITMN_]
  CMP   AL,8
  JNE   @R5_4

@R5_3_4:
  MOV   byte [EBX+ESI+DFITFLG_],1
  JMP   @R5_5

@R5_4:
  MOV   byte [EBX+ESI+DFITFLG_],0

@R5_5:
  CMP   byte [EBX+ESI+PSUITMN_],DL  { PSUITMN IS GRATER THAN ORIGINAL ? }
  JLE   @R5_5_4
  MOV   AL, byte [EBX+ESI+BSUITMN_]
  CMP   AL, byte [EBX+ESI+PSUITMN_]
  JG    @R5_5_4
  DEC   byte [EBX+ESI+PSUITMN_]     { PSUITMN(NSIDE,SUIT)=PSUITMN(NSIDE,SUIT)-1 }
                                    { IF BSUITMN(NSIDE,SUIT)=PSUITMN(NSIDE,SUIT)}
@R5_5_4:
  CMP   byte [EBX+ESI+OSUITMN_],DH  { OSUITMN IS GRATER THAN ORIGINAL ? }
  JLE   @R5B
  MOV   AL, byte [EBX+ESI+BSUITMN_]
  CMP   AL, byte [EBX+ESI+OSUITMN_]
  JG    @R5B
  DEC   byte [EBX+ESI+OSUITMN_]     { OSUITMN(NSIDE,SUIT)=OSUITMN(NSIDE,SUIT)-1 }
                                    { IF BSUITMN(NSIDE,SUIT)=OSUITMN(NSIDE,SUIT)}
  JMP   @R5B

@R5_6:
  CMP   byte [EBX+EDI+BSUITMN_],3   { BSUITMN(PSIDE,SUIT)>=3 ? }
  JGE   @R5_6_1
  JMP   @R5_2_1E

 {    **** SUPPORT CASE ? **** }

@R5_6_1:
  CMP   byte [EBX+ESI+DFITFLG_],0
  JE    @R5_6_2
  MOV   byte [EBX+ESI+DFITFLG_],0
  JMP   @R5_6_4

@R5_6_2:
  CMP   [LEVEL_],4
  JNE   @R5_6_2A
  CMP   [SUIT_],4
  JE    @R5_6_2A
  CMP   [SUIT_],1
  JLE   @R5_6_2A
  JMP   @R5_6_2B

@R5_6_2A:
  CMP   [JMPBID_],0
  JNE   @R5_6_2D
  CMP   [DRAISE_],0
  JNE   @R5_6_2D

@R5_6_2B:
  MOV   byte [EBX+ESI+DFITFLG_],1   { DFITFLG(NSIDE,SUIT)=1 }
                                    { IF 4-MAJOR BID OR (JMPBID=0 AND DRAISE=0) }
@R5_6_2D:
  MOV   AL,8
  SUB   AL, byte [EBX+EDI+BSUITMN_]
  INC   byte [EBX+ESI+BSUITMN_]
  CMP   byte [EBX+ESI+BSUITMN_],AL  { BSUITMN(NSIDE,SUIT) }
  JGE   @R5_6_3                     {    = max(BSUITMN(NSIDE,SUIT)+1, }
  MOV   byte [EBX+ESI+BSUITMN_],AL  {      8 - BSUITMN(PSIDE,SUIT)) }

@R5_6_3:
  CMP   [LEVEL_],4                  { NON JUMP 4 MAJOR SUPPORT ? }
  JNE   @R5_6_3B
  CMP   [SUIT_],4
  JE    @R5_6_3B
  CMP   [SUIT_],1
  JLE   @R5_6_3B
  CMP   [COMPBID_],0
  JNE   @R5_6_3B
  CMP   [JMPBID_],0
  JNE   @R5_6_3B
  DEC   byte [EBX+ESI+BSUITMN_]      { BSUITMN(NSIDE,SUIT)=BSUITMN(NSIDE,SUIT)-1 }
  MOV   byte [EBX+ESI+DFITFLG_],0    { DFITFLG(NSIDE,SUIT)=0 }

@R5_6_3B:
  CMP   byte [EBX+ESI+BSUITMN_],2
  JGE   @R5_6_3C
  CMP   [LEVEL_],5
  JL    @R5_6_3C                    { BSUITMN(NSIDE,SUIT)=BSUITMN(NSIDE,SUIT)+1 }
  INC   byte [EBX+ESI+BSUITMN_]     {   IF BSUITMN(NSIDE,SUIT)<2 AND LEVEL>=5 }
  MOV   AL, byte [EBX+ESI+BSUITMN_]
  MOV   byte [EBX+ESI+PSUITMN_],AL  { PSUITMN(NSIDE,SUIT)=BSUITMN(NSIDE,SUIT) }

@R5_6_3C:
  MOV   AL,7
  SUB   AL, byte [EBX+EDI+BSUITMN_]
  CMP   byte [EBX+ESI+PSUITMN_],AL  { PSUITMN(NSIDE,SUIT) }
  JGE   @R5_6_4                     {    = max(PSUITMN(NSIDE,SUIT), }
  MOV   byte [EBX+ESI+PSUITMN_],AL  {      7 - BSUITMN(PSIDE,SUIT))+JMPBID }

@R5_6_4:
  MOV   AL,[JMPBID_]
  ADD   byte [EBX+ESI+PSUITMN_],AL
  CMP   [MJFIT_],1
  JNE   @R5_6_5
  CMP   [LEVEL_],5
  JL    @R5_6_5                     { BSUITMN(NSIDE,SUIT)=BSUITMN(NSIDE,SUIT)+1 }
  INC   byte [EBX+ESI+BSUITMN_]     { IF MJFIT=1 AND LEVEL>=5 }

                                    { / SUPPORT TO 3-CARD SUIT / }
@R5_6_5:
  CMP   [LEVEL_],4
  JG    @R5B
  CMP   byte [EBX+EDI+BSUITMN_],3   { BSUITMN(PSIDE,SUIT)=3 ? }
  JNE   @R5B
  CMP   byte [EBX+ESI+DFITFLG_],1   { DFITFLG(NSIDE,SUIT)=1 ? }
  JNE   @R5B
  CMP   byte [EBX+ESI+BSUITMN_],5   { BSUITMN(NSIDE,SUIT)=5 ? }
  JNE   @R5B
  MOV   byte [EBX+ESI+BSUITMN_],4   { BSUITMN(NSIDE,SUIT)=4 }
  MOV   byte [EBX+ESI+PSUITMN_],4   { PSUITMN(NSIDE,SUIT)=4 }
  MOV   byte [EBX+ESI+DFITFLG_],0   { DFITFLG(NSIDE,SUIT)=0 }

 {         NO MAJOR FIT. }

@R5B:
  CMP   [MJFIT_],1                  { MJFIT=1 ? }
  JE    @R6
  CMP   [SUIT_],3
  JE    @R5B_2
  CMP   byte [EDI+BSUITMN_+12],2
  JL    @R5B_2
  MOV   AL,7
  SUB   AL, byte [EDI+BSUITMN_+12]
  CMP   AL,1
  JGE   @R5B_1
  MOV   AL,1

@R5B_1:
  CMP   byte [ESI+BSUITMX_+12],AL
  JL    @R5B_1B
  MOV   byte [ESI+BSUITMX_+12],AL   { NO SPADE FIT. }
  CMP   byte [ESI+PSUITMN_+12],AL
  JLE   @R5B_1B
  MOV   AL, byte [ESI+PSUITMN_+12]
  MOV   byte [ESI+BSUITMX_+12],AL

@R5B_1B:
  MOV   AL,7
  SUB   AL, byte [EDI+PSUITMN_+12]
  CMP   AL,1
  JGE   @R5B_1C
  MOV   AL,1

@R5B_1C:
  CMP   byte [ESI+PSUITMX_+12],AL
  JL    @R5B_1D
  MOV   byte [ESI+PSUITMX_+12],AL
  CMP   byte [ESI+BSUITMN_+12],AL
  JLE   @R5B_1D
  MOV   AL, byte [ESI+BSUITMN_+12]
  MOV   byte [ESI+PSUITMX_+12],AL

@R5B_1D:
  MOV   AL, byte [ESI+BSUITMX_+12]
  CMP   byte [ESI+BSUITMN_+12],AL
  JLE   @R5B_2
  MOV   byte [ESI+BSUITMN_+12],AL


@R5B_2:
  CMP   [SUIT_],2
  JE    @R5B_4
  CMP   byte [EDI+BSUITMN_+8],2
  JL    @R5B_4
  MOV   AL,7
  SUB   AL, byte [EDI+BSUITMN_+8]
  CMP   AL,1
  JGE   @R5B_3
  MOV   AL,1

@R5B_3:
  CMP   byte [ESI+BSUITMX_+8],AL
  JL    @R5B_3B
  MOV   byte [ESI+BSUITMX_+8],AL    { NO HEART FIT. }
  CMP   byte [ESI+PSUITMN_+8],AL
  JLE   @R5B_3B
  MOV   AL, byte [ESI+PSUITMN_+8]
  MOV   byte [ESI+BSUITMX_+8],AL

@R5B_3B:
  MOV   AL,7
  SUB   AL, byte [EDI+PSUITMN_+8]
  CMP   AL,1
  JGE   @R5B_3C
  MOV   AL,1

@R5B_3C:
  CMP   byte [ESI+PSUITMX_+8],AL
  JL    @R5B_3D
  MOV   byte [ESI+PSUITMX_+8],AL
  CMP   byte [ESI+BSUITMN_+8],AL
  JLE   @R5B_3D
  MOV   AL, byte [ESI+BSUITMN_+8]
  MOV   byte [ESI+PSUITMX_+8],AL

@R5B_3D:
  MOV   AL, byte [ESI+BSUITMX_+8]
  CMP   byte [ESI+BSUITMN_+8],AL
  JLE   @R5B_4
  MOV   byte [ESI+BSUITMN_+8],AL

@R5B_4:
  CMP   [SUIT_],1                  { SUIT=<1 ? }
  JLE   @R5B_4A
  CMP   [LEVEL_],4                 { LEVEL>=4 ? }
  JL    @R6

@R5B_4A:
  CMP   [SUIT_],1
  JE    @R5B_6
  CMP   [SUIT_],0
  JNE   @R5B_4B
  MOV   AL, byte [EDI+BSUITMN_]
  ADD   AL, byte [ESI+BSUITMN_]
  CMP   AL,8
  JGE   @R5B_6

@R5B_4B:
  CMP   byte [EDI+BSUITMN_+4],2
  JL    @R5B_6
  MOV   AL,7
  SUB   AL, byte [EDI+BSUITMN_+4]
  CMP   AL,1
  JGE   @R5B_5
  MOV   AL,1

@R5B_5:
  CMP   byte [ESI+BSUITMX_+4],AL
  JL    @R5B_5B
  MOV   byte [ESI+BSUITMX_+4],AL    { NO DIAMOND FIT. }
  CMP   byte [ESI+PSUITMN_+4],AL
  JLE   @R5B_5B
  MOV   AL, byte [ESI+PSUITMN_+4]
  MOV   byte [ESI+BSUITMX_+4],AL

@R5B_5B:
  MOV   AL, byte [ESI+BSUITMX_+4]
  CMP   byte [ESI+BSUITMN_+4],AL
  JLE   @R5B_6
  MOV   byte [ESI+BSUITMN_+4],AL

@R5B_6:
  CMP   [SUIT_],0
  JE    @R6
  CMP   [SUIT_],1
  JNE   @R5B_6B
  MOV   AL, byte [EDI+BSUITMN_+4]
  ADD   AL, byte [ESI+BSUITMN_+4]
  CMP   AL,8
  JGE   @R6

@R5B_6B:
  CMP   byte [EDI+BSUITMN_],2
  JL    @R6
  MOV   AL,7
  SUB   AL, byte [EDI+BSUITMN_]
  CMP   AL,1
  JGE   @R5B_7
  MOV   AL,1

@R5B_7:
  CMP   byte [ESI+BSUITMX_],AL
  JL    @R5B_7B
  MOV   byte [ESI+BSUITMX_],AL      { NO CLUB FIT. }
  CMP   byte [ESI+PSUITMN_],AL
  JLE   @R5B_7B
  MOV   AL, byte [ESI+PSUITMN_]
  MOV   byte [ESI+BSUITMX_],AL

@R5B_7B:
  MOV   AL, byte [ESI+BSUITMX_]
  CMP   byte [ESI+BSUITMN_],AL
  JLE   @R6
  MOV   byte [ESI+BSUITMN_],AL

@R6:
  XOR   AL,AL
  SUB   AL, byte [ESI+BTPMN_]       { AL: TOTMIN = -BTPMN(NSIDE) }
  MOV   AH, byte [EDI+BTPMN_]       {              -max( BTPMN(PSIDE), 3 ) }
  CMP   AH,3                        {              -max( TOTLENGT-GAMMA, 0 ) }
  JGE   @R6_4_0
  MOV   AH,3

@R6_4_0:
  SUB   AL,AH
  MOV   AH,[TOTLENGT_]

  XOR   BX,BX
  MOV   BL,[SUIT_]
  SHL   BX,2
  CMP   byte [EBX+ESI+BSUITMN_],3   { GAMMA=8 IF BOTH SIDE HAS 3+ }
  JL    @R6_4_0A                    {       9 OTHERWISE }
  CMP   byte [EBX+EDI+BSUITMN_],3
  JL    @R6_4_0A
  SUB   AH,8
  JNS   @R6_4_0C
  XOR   AH,AH
  JMP   @R6_4_0C

@R6_4_0A:
  SUB   AH,9
  JNS   @R6_4_0C
  XOR   AH,AH

@R6_4_0C:
  SUB   AL,AH
  CMP   [LEVEL_],1
  JNE   @R6_4_0E
  JMP   @R6_8

@R6_4_0E:
  CMP   [LEVEL_],2
  JE    @R6_4_2
  CMP   [LEVEL_],3
  JE    @R6_4_3
  CMP   [LEVEL_],4
  JE    @R6_4_4
  CMP   [LEVEL_],5
  JE    @R6_4_5
  CMP   [LEVEL_],6
  JE    @R6_4_6
  ADD   AL,33
  JMP   @R6_6

@R6_4_2:
  ADD   AL,18
  ADD   AL,[CUEBID_]
  JMP   @R6_6

@R6_4_3:
  ADD   AL,21
  CMP   [COMPBID_],1
  JE    @R6_6
  XOR   BX,BX
  MOV   BL,[SUIT_]
  SHL   BX,2
  MOV   AH, byte [EBX+ESI+BSUITMN_]
  ADD   AH, byte [EBX+EDI+BSUITMN_]
  CMP   AH,8                         { 8-CARD FIT ? }
  JL    @R6_6
  CMP   [SUIT_],2
  JGE   @R6_6
  INC   AL
  JMP   @R6_6

@R6_4_4:
  ADD   AL,23
  ADD   AL,[CUEBID_]
  CMP   [CUEBID_],0
  JNE   @R6_6
  CMP   [COMPBID_],1
  JE    @R6_6
  CMP   [SUIT_],2
  JGE   @R6_6
  INC   AL
  JMP   @R6_6

@R6_4_5:
  ADD   AL,26
  CMP   [COMPBID_],1
  JE    @R6_6
  CMP   [SUIT_],2
  JL    @R6_6
  CMP   [JMPBID_],1
  JE    @R6_4_5A
  CMP   [DRAISE_],1
  JE    @R6_4_5A
  JMP   @R6_6

@R6_4_5A:
  ADD   AL,2
  MOV   AH, byte [EDI+BHCPMX_]
  INC   AH
  CMP   AH, byte [EDI+BTPMX_]
  JLE   @R6_4_5B
  MOV   AH, byte [EDI+BTPMX_]       { AH: min(BHCPMX(PSIDE)+1,BTPMX(PSIDE)) }

@R6_4_5B:
  SUB   AH, byte [EDI+BTPMN_]
  CMP   AH,2
  JG    @R6_6
  INC   AL
  JMP   @R6_6

@R6_4_6:
  ADD   AL,30

@R6_6:
  CMP   [NSIDE_],1
  JG    @R6_6A_2
  CMP   [ST2_],2                    { BID AFTER GAME FORCING? }
  JNE   @R6_6A_8
  JMP   @R6_6A_4

@R6_6A_2:
  CMP   [ST2_+1],2                  { BID AFTER GAME FORCING? }
  JNE   @R6_6A_8

@R6_6A_4:                           { BELOW THE GAME LEVEL ? }
  CMP   [SUIT_],2
  JL    @R6_6A_6
  CMP   [LEVEL_],3
  JG    @R6_6A_8
  ADD   AL,4                        { ADP=ADP+4 IF BID IS BELOW THE GAME CONTRACT }
  JMP   @R6_6A_8

@R6_6A_6:
  CMP   [LEVEL_],4
  JG    @R6_6A_8
  ADD   AL,4                        { ADP=ADP+4 IF BID IS BELOW THE GAME CONTRACT }

@R6_6A_8:
  CMP   byte [EDI+BTPMN_],0
  JNE   @R6_6B
  CMP   byte [ESI+BTPMN_],0
  JNE   @R6_6B
  SUB   AL,4                        { ADP=ADP-4 IF BTPMN(NSIDE)=0 AND BTPMN(PSIDE)=0 }
                                    {           REOPENING CASE (FIRST BIDS) }
@R6_6B:
  CMP   [COMPBID2_],0               { COMPETITIVE (JUMP) GAME BID ? }
  JE    @R6_6C
  CMP   [LEVEL_],4
  JL    @R6_6C
  CMP   [LEVEL_],5
  JG    @R6_6_0
  JE    @R6_6B_2
  CMP   [SUIT_],2
  JGE   @R6_6_0
  JMP   @R6_6C

@R6_6B_2:
  CMP   [SUIT_],2                   { EXCEPTION: 5-MAJOR }
  JL    @R6_6_0

@R6_6C:
  XOR   BX,BX
  MOV   BL,[NSIDE_]
  CMP   byte [EBX+LIMRAIS2_],1
  JE    @R6_6D
  CMP   [COMPBID_],0
  JE    @R6_6E
  CMP   [LEVEL_],4
  JL    @R6_6E
  JG    @R6_6D
  CMP   [SUIT_],2
  JL    @R6_6E

@R6_6D:
  CMP   [JMPBID_],1
  JE    @R6_6E
  CMP   [CUEBID_],0
  JNE   @R6_6E
  JMP   @R6_6_0

@R6_6E:
  CMP   byte [NEWSUIT_],2           { NEWSUIT=2 AND JMPBID=1 ? }
  JL    @R6_6E_1
  CMP   [JMPBID_],1
  JE    @R6_6G

@R6_6E_1:
  CMP   byte [EDI+BTPMN_],0
  JG    @R6_6G
  CMP   byte [EDI+BTPMX_],8
  JGE   @R6_6H                      { ALPHA=0 IF BTPMN(PSIDE)=0 AND BTPMX(PSIDE)>=8 }
  CMP   byte [EDI+BTPMX_],6
  JL    @R6_6G
  ADD   AL,1                        { ALPHA=1 IF BTPMN(PSIDE)=0 AND 8>BTPMX(PSIDE)>=6 }
  JMP   @R6_6H                      { ALPHA=2 OTHERWISE }

@R6_6G:
  ADD   AL,2                        { ADP=ADP+ALPHA-NEWSUIT                   }
                                    {     IF (((COMPBID=0) OR PART SCORE) AND }
@R6_6H:                             {           LIMRAIS2(NSIDE)=0 )           }
  SUB   AL,[NEWSUIT_]               {           OR JMPBID=1 OR CUEBID<>0      }
  CMP   [JMPBID_],0                 {           OR JMPBID=1 OR CUEBID<>0      }
  JNE   @R6_6_0
  CMP   [CUEBID_],0
  JNE   @R6_6_0
  MOV   byte [EBX+LIMRAIS2_],1      { LIMRAIS2(NSIDE)=1 IF JMPBID=0 AND CUEBID=0 }

@R6_6_0:
  MOV   AH, byte [ESI+BTPMX_]
  SUB   AH, byte [ESI+BTPMN_]
  JNS   @R6_6_1
  XOR   AH,AH

@R6_6_1:
  CMP   AL,AH                       { ADP = min(ADP,BTPMX(NSIDE)-BTPMN(NSIDE)) }
  JLE   @R6_6_2                     {     + NEWSUIT + REBID + CUEBID - 2*PREFER }
  MOV   AL,AH                       {     + JMP5MINR - BETA      IF LEVEL=<4 }

@R6_6_2:
  ADD   AL,[JMP5MINR_]              { ADP = min(ADP,BTPMX(NSIDE)-BTPMN(NSIDE)) }
  SUB   AL,[PREFER_]                {       - 2*PREFER                         }
  SUB   AL,[PREFER_]                {       + JMP5MINR - BETA      IF LEVEL>=5 }
  CMP   [LEVEL_],4
  JG    @R6_6_2B
  ADD   AL,[CUEBID_]
  ADD   AL,[NEWSUIT_]

  XOR   BX,BX
  MOV   BL,[SUIT_]
  SHL   BX,2
  CMP   byte [EBX+ESI+BSUITMN_],7   { BSUITMN(NSIDE,SUIT)>=7 ? }
  JGE   @R6_6_2B
  ADD   AL,[REBID_]

@R6_6_2B:
  MOV   AH,[NSIDE_]
  AND   AH,2
  JNZ   @R6_6_3
  MOV   AH,1

@R6_6_3:
  CMP   [LEVEL_],2
  JL    @R6_6_5
  CMP   [COMPBID_],0
  JE    @R6_6_5
  MOV   DL,[REBID_]
  SHR   DL,1
  SUB   AL,[COMPBID_]
  SUB   AL,[COMPBID_]               { BETA=2*COMPBID-NEWSUIT-REBID/2  IF LEVEL>=2 AND NSIDE=VUL }
  ADD   AL,[NEWSUIT_]
  ADD   AL,DL
  TEST  [VUL_],AH
  JNZ   @R6_6_5
  SUB   AL,[COMPBID_]
  SUB   AL,[COMPBID_]               { BETA=4*COMPBID-2*NEWSUIT-REBID  IF LEVEL>=2 AND NSIDE=NON-VUL }
  ADD   AL,[NEWSUIT_]
  ADD   AL,DL

@R6_6_5:
  CMP   [LEVEL_],4
  JG    @R6_6_8
  CMP   byte [EDI+BTPMN_],3         { / LEVEL=<4 / }
  JLE   @R6_6_6
  CMP   [COMPBID_],0
  JE    @R6_6_7
  MOV   AH,[NEWSUIT_]
  SHR   AH,1
  ADD   AL,AH                       { ADP=ADP+NEWSUIT/2 IF COMPBID<>0 AND BTPMN(PSIDE)>3 }
  JMP   @R6_6_8

@R6_6_6:
  MOV   AH,[NEWSUIT_]
  INC   AH
  SHR   AH,1
  SUB   AL,AH
  SUB   AL,[REBID_]                  { ADP=ADP-(NEWSUIT+1)/2-REBID IF BTPMN(PSIDE)=<3 }
  JMP   @R6_6_8

@R6_6_7:
  SUB   AL,[REBID_]                  { ADP=ADP-REBID IF COMPBID=0 }

@R6_6_8:
  CMP   [COMPBID_],0
  JE    @R6_6_8C
  CMP   [LEVEL_],4
  JL    @R6_6_8C
  JG    @R6_6_8A
  CMP   [SUIT_],2
  JL    @R6_6_8C

@R6_6_8A:
  MOV   AH,3                        { AH: DELTA }
  CMP   [VUL_],0                    { DELTA=3 IF NUNVUL-NONVUL }
  JE    @R6_6_8B
  MOV   AH,2                        { DELTA=2 IF VUL-VUL }
  CMP   [VUL_],3
  JE    @R6_6_8B
  CMP   [NSIDE_],1
  JG    @R6_6_8A_2
  MOV   AH,2
  CMP   [VUL_],2                    { DELTA=2 IF NONVUL-VUL }
  JE    @R6_6_8B
  MOV   AH,3                        { DELTA=3 IF VUL-NONVUL }
  JMP   @R6_6_8B

@R6_6_8A_2:
  MOV   AH,2
  CMP   [VUL_],1                    { DELTA=2 IF NONVUL-VUL }
  JE    @R6_6_8B
  MOV   AH,3                        { DELTA=3 IF VUL-NONVUL }

@R6_6_8B:
  ADD   AL,AH                       { ADP=ADP-LEVEL+DELTA IF COMPBID<>0 & GAME BID  }
  SUB   AL,[LEVEL_]

@R6_6_8C:
  CMP   AL,0
  JG    @R6_6_8E
  CMP   [LEVEL_],5
  JNE   @R6_6_8E
  CMP   [COMPBID_],1
  JE    @R6_6_8E
  CMP   [SUIT_],2
  JL    @R6_6_8E
  CMP   [JMPBID_],1
  JE    @R6_6_8D
  CMP   [DRAISE_],1
  JE    @R6_6_8D
  JMP   @R6_6_8E

@R6_6_8D:
  INC   AL                          { ADP=1 IF 5 MAJOR AND COMPBID=0 AND ADP=0 }

@R6_6_8E:
  CMP   [LEVEL_],5
  JGE   @R6_6_9
  CMP   [LEVEL_],4
  JNE   @R6_6_8F
  CMP   [SUIT_],2
  JL    @R6_6_8F
  JMP   @R6_6_9

@R6_6_8F:
  CMP   [JMPBID_],1
  JNE   @R6_6_9
  CMP   AL,1
  JG    @R6_6_9
  ADD   AL,2                        { ADP=min(ADP+2,2) IF JMPBID=1 AND ADP=<1 AND NON GAME BID}
  CMP   AL,2
  JLE   @R6_6_9
  MOV   AL,2

@R6_6_9:
  CMP   AL,0                        { ADP>0 ? }
  JGE   @R6_6_10
  XOR   AL,AL

@R6_6_10:
  ADD   byte [ESI+BTPMN_],AL

@R6_7:
  CMP   byte [ESI+BTPMN_],3
  JGE   @R6_7B
  MOV   byte [ESI+BTPMN_],3

@R6_7B:
  MOV   AH, byte [ESI+BTPMX_]
  CMP   byte [ESI+BTPMN_],AH
  JLE   @R6_7C
  MOV   byte [ESI+BTPMN_],AH

@R6_7C:
  MOV   AH,AL
  SHL   AH,1
  ADD   AH,AL
  SHR   AH,2
  ADD   byte [ESI+PTPMN_],AH        { PTPMN(NSIDE)=PTPMN(NSIDE)+3*ADP/4 }
  MOV   AH, byte [ESI+BTPMX_]
  CMP   byte [ESI+PTPMN_],AH
  JLE   @R6_8
  MOV   byte [ESI+PTPMN_],AH

@R6_8:
  CMP   [COMPBID_],0
  JE    @R6_8_0C
  CMP   [LEVEL_],4
  JL    @R6_8_0C
  JG    @R6_8_0B
  CMP   [SUIT_],2
  JL    @R6_8_0C

@R6_8_0B:
  MOV   AL,6                        { ALPHA=6 IF COMPBID=1 AND GAME BID }
  JMP   @R6_8_3

@R6_8_0C:
  CMP   [NEWSUIT_],0
  JE    @R6_8_1
  MOV   AL,13                       { ALPHA=6-LEVEL/2  IF NEW SUIT BID. }
  SUB   AL,[LEVEL_]
  SHR   AL,1
  JMP   @R6_8_3

@R6_8_1:
  MOV   AL,4                        { ALPHA=4 }
  CMP   [LEVEL_],3
  JE    @R6_8_1B
  CMP   [LEVEL_],4
  JNE   @R6_8_2
  CMP   [SUIT_],2
  JGE   @R6_8_2

@R6_8_1B:
  CMP   [COMPBID_],1
  JE    @R6_8_3
  MOV   AL,2                        { ALPHA=2 }
  JMP   @R6_8_3

@R6_8_2:
  CMP   [LEVEL_],5
  JNE   @R6_8_3
  MOV   AL,3                        { ALPHA=3 }
  CMP   [SUIT_],2
  JL    @R6_8_3
  CMP   [COMPBID_],1
  JE    @R6_8_3
  MOV   AL,1                        { ALPHA=1 }

@R6_8_3:
  CMP   byte [ESI+BTPMN_],4         { ALPHA=ALPHA+4-BTPMN(NSIDE) }
  JGE   @R6_8_4                     {         IF BTPMN(NSIDE)<4 }
  ADD   AL,4
  SUB   AL, byte [ESI+BTPMN_]

@R6_8_4:
  CMP   [SUIT_],4
  JNE   @R6_8_4C
  CMP   [LEVEL_],3                  { UNDER 3NT ? }
  JGE   @R6_8_6
  JMP   @R6_8_4G

@R6_8_4C:
  CMP   [SUIT_],2
  JL    @R6_8_4E
  CMP   [LEVEL_],4                  { UNDER 4 MAJOR ? }
  JGE   @R6_8_6
  JMP   @R6_8_4G

@R6_8_4E:
  CMP   [LEVEL_],5                  { UNDER 5 MINOR ? }
  JGE   @R6_8_6
 {                                  / UNDER GAME LEVEL / }
@R6_8_4G:
  XOR   BX,BX
  MOV   BL,[NSIDE_]
  SHR   BX,1                        { BX: I }
  CMP   byte [EBX+ST2_],2           { ST2(I)=2 (GAME FORCING)? }
  JNE   @R6_8_4H

  ADD   AL,10                       { ALPHA=ALPHA+10 }
  JMP   @R6_8_6

@R6_8_4H:
  MOV   BL,[SUIT_]
  CMP   BL,4
  JE    @R6_8_6
  SHL   BX,2
  CMP   byte [EBX+EDI+BSUITMN_],0   { NO SUPPORT ? }
  JNE   @R6_8_6
  CMP   [NEWSUIT_],0
  JNE   @R6_8_6
  ADD   AL,2                        { ALPHA=ALPHA+2 IF REBID THE SUIT }

@R6_8_6:
  ADD   AL, byte [ESI+BTPMN_]
  CMP   byte [ESI+BTPMX_],AL
  JL    @R6_8_7
  MOV   byte [ESI+BTPMX_],AL

@R6_8_7:
  CMP   [LEVEL_],4
  JNE   @R6_8_7A
  CMP   [SUIT_],2
  JGE   @R6_8_7B
  JMP   @R6_8_7C

@R6_8_7A:
  CMP   [LEVEL_],5
  JNE   @R6_8_7C

@R6_8_7B:
  MOV   AL,31                       { GAMMA=31 IF LEVEL=4 AND MAJOR OR LEVEL=5 }
  JMP   @R6_8_7F
                                    { PART SCORE ZONE }
@R6_8_7C:
  XOR   BX,BX
  MOV   BL,[NSIDE_]
  SHR   BX,1                        { BX: I }
  CMP   byte [EBX+ST2_],2           { ST2(I)=2 (GAME FORCING)? }
  JE    @R6_8_7H

  MOV   BL,[SUIT_]
  SHL   BX,2
  MOV   AH, byte [EBX+ESI+BSUITMN_]
  ADD   AH, byte [EBX+EDI+BSUITMN_]
  CMP   AH,8                        { FIT SHOWING BID ? }
  JL    @R6_8_7H
  CMP   [SUIT_],2
  JL    @R6_8_7D

  CMP   [LEVEL_],4
  JGE   @R6_8_7H
  MOV   AL,24                       { GAMMA=24 IF LEVEL=3 AND MAJOR }
  CMP   [LEVEL_],3
  JE    @R6_8_7F
  MOV   AL,22                       { GAMMA=22 IF LEVEL=2 AND MAJOR }
  CMP   [LEVEL_],2
  JE    @R6_8_7F
  JMP   @R6_8_7H

@R6_8_7D:
  CMP   [LEVEL_],5
  JGE   @R6_8_7H
  MOV   AL,27                       { GAMMA=27 IF LEVEL=4 AND MINOR }
  CMP   [LEVEL_],4
  JE    @R6_8_7F
  MOV   AL,25                       { GAMMA=25 IF LEVEL=3 AND MINOR }
  CMP   [LEVEL_],3
  JE    @R6_8_7F
  MOV   AL,22                       { GAMMA=22 IF LEVEL=2 AND MINOR }
  CMP   [LEVEL_],2
  JE    @R6_8_7F
  JMP   @R6_8_7H

@R6_8_7F:
  SUB   AL, byte [EDI+BTPMN_]
  JS    @R6_8_7H
  CMP   AL, byte [ESI+BTPMX_]
  JGE   @R6_8_7H
  CMP   AL, byte [ESI+BTPMN_]
  JGE   @R6_8_7G
  MOV   AL, byte [ESI+BTPMN_]

@R6_8_7G:
  MOV   byte [ESI+BTPMX_],AL        { BTPMX(NSIDE)=min(BTPMX(NSIDE),GAMMA-BTPMX(PSIDE))}

@R6_8_7H:
  MOV   AL, byte [ESI+BTPMX_]       { BHCPMX(NSIDE)=BTPMX(NSIDE)    }
  CMP   byte [ESI+BHCPMX_],AL       { IF BHCPMX(NSIDE)>BTPMX(NSIDE) }
  JLE   @R6_8_8
  MOV   byte [ESI+BHCPMX_],AL

@R6_8_8:
  MOV   AL, byte [ESI+BTPMN_]
  CMP   [CUEBID_],0
  JE    @R6_8_9

  MOV   AH,24                       { DELTA=24 IF LEVEL>=3 }
  CMP   [LEVEL_],3
  JGE   @R6_8_8B
  MOV   AH,22                       { DELTA=22 IF LEVEL=2 }

@R6_8_8B:
  SUB   AH, byte [EDI+BHCPMN_]      { GAMMA=1 IF DELTA-BHCPMN(PSIDE)     }
  CMP   AH, byte [ESI+BTPMN_]       {                     >=BTPMN(NSIDE) }
  JGE   @R6_8_12                    { GAMMA=0 OTHERWISE }
  DEC   AL                          { BETA=1-GAMMA  IF CUEBID<>0 }
  JMP   @R6_8_12

@R6_8_9:
  MOV   BL,[SUIT_]
  XOR   BH,BH
  SHL   BX,2
  MOV   AH, byte [EBX+ESI+BSUITMN_]
  ADD   AH, byte [EBX+EDI+BSUITMN_]
  CMP   AH,8
  JGE   @R6_8_9D

  CMP   [SUIT_],4
  JE    @R6_8_10
  CMP   [LEVEL_],4
  JL    @R6_8_10
  JG    @R6_8_9D
  CMP   [SUIT_],2
  JGE   @R6_8_9D
  JMP   @R6_8_10

@R6_8_9D:
  SUB   AL,5                        { BETA=5 IF BSUITMN(NSIDE,SUIT)+}
  JMP   @R6_8_12                    {        BSUITMN(PSIDE,SUIT)>=8 }
                                    {        OR SUIT GAME BID       }
@R6_8_10:
  CMP   byte [EDI+BTPMN_],5         { BETA=3  IF BTPMN(PSIDE)=<5 }
  JG    @R6_8_11
  SUB   AL,3
  JMP   @R6_8_12

@R6_8_11:
  SUB   AL,3                        { BETA=3  IF OTHERWISE }

@R6_8_12:
  CMP   AL, byte [ESI+BHCPMN_]
  JLE   @R6_8_15
  MOV   AH, byte [ESI+BHCPMX_]
  DEC   AH
  CMP   AL,AH
  JLE   @R6_8_13
  MOV   AL,AH

@R6_8_13:
  MOV   byte [ESI+BHCPMN_],AL       { BHCPMN(NSIDE)=max(BHCPMN(NSIDE), }
                                    { min(BHCPMX(NSIDE)-1,BTPMN(NSIDE)-BETA)) }
@R6_8_15:
  MOV   BL,[NBID_]
  XOR   BH,BH
  SUB   BX,2
  CMP   byte [EBX+BIDSEQ2_],4       { PARTNER BIDS NOTRUMP ? }
  JNE   @R7
  CMP   [SUIT_],4                   { NOTRUMP ? }
  JE    @R7
  CMP   [SUIT_],2                   { MAJOR RAISE ? }
  JL    @R6_8_18
  MOV   BL,[SUIT_]
  SHL   BX,2
  CMP   byte [EDI+EBX+BSUITMN_],3
  JGE   @R7

@R6_8_18:
  MOV   AL, byte [ESI+BHCPMN_]
  ADD   AL,2
  CMP   AL, byte [ESI+BTPMN_]
  JLE   @R7                         { BTPMN=max(BHCPMN+2,BTPMN) }
  MOV   byte [ESI+BTPMN_],AL        {       WHEN SUIT BID AFTER NOTRUMP }
  CMP   byte [ESI+BTPMX_],AL
  JG    @R7
  MOV   AL, byte [ESI+BTPMX_]
  MOV   byte [ESI+BTPMN_],AL
  INC   AL
  MOV   byte [ESI+BTPMX_],AL
                                    { SI: NSIDE }

@R7:
  CMP   byte [ESI+BHCPMX_],$28      { BHCPMX(NSIDE)>40 ? }
  JLE   @R7_0
  MOV   byte [ESI+BHCPMX_],$28

@R7_0:
  CMP   byte [ESI+BTPMX_],$28       { BHCPMX(NSIDE)>40 ? }
  JLE   @R7_1
  MOV   byte [ESI+BTPMX_],$28

@R7_1:
  MOV   AL, byte [ESI+BHCPMX_]      { CHECK MIN-MAX RANGE. }
  CMP   byte [ESI+BHCPMN_],AL
  JLE   @R7_2
  MOV   byte [ESI+BHCPMN_],AL

@R7_2:
  MOV   AL, byte [ESI+BTPMX_]
  CMP   byte [ESI+BTPMN_],AL
  JLE   @R7_3
  MOV   byte [ESI+BTPMN_],AL

@R7_3:
  MOV   AL, byte [ESI+BTPMX_]
  CMP   byte [ESI+PTPMN_],AL
  JLE   @R7_4
  MOV   byte [ESI+PTPMN_],AL

@R7_4:
  MOV   AL, byte [ESI+BHCPMX_]
  CMP   byte [ESI+PHCPMN_],AL
  JLE   @R7_4B
  MOV   byte [ESI+PHCPMN_],AL

@R7_4B:
  MOV   BL,[SUIT_]
  CMP   BL,4
  JGE   @R7_6
  XOR   BH,BH
  SHL   BX,2
  MOV   AL, byte [EBX+ESI+BSUITMX_]
  CMP   byte [EBX+ESI+BSUITMN_],AL
  JLE   @R7_5
  MOV   byte [EBX+ESI+BSUITMN_],AL
  MOV   byte [EBX+ESI+DFITFLG_],0

@R7_5:
  MOV   AL, byte [EBX+ESI+BSUITMN_]
  DEC   AL
  CMP   byte [EBX+ESI+PSUITMN_],AL
  JGE   @R7_5B
  MOV   byte [EBX+ESI+PSUITMN_],AL  { PSUITMN=max(BSUITMN-1,PSUITMN) }

@R7_5B:
  MOV   AL, byte [EBX+ESI+BSUITMN_]
  CMP   byte [EBX+ESI+PSUITMN_],AL
  JLE   @R7_5C
  MOV   byte [EBX+ESI+PSUITMN_],AL  { PSUITMN=min(BSUITMN,PSUITMN) }

@R7_5C:
  MOV   AL, byte [EBX+ESI+PSUITMX_]
  CMP   byte [EBX+ESI+PSUITMN_],AL
  JLE   @R7_6
  MOV   byte [EBX+ESI+PSUITMN_],AL

@R7_6:
  CMP   [JMPBID_],0                 { JMPBID=0? }
  JNE   @EXIT
  CMP   [CUEBID_],0                 { CUEBID=0? }
  JNE   @EXIT
  CMP   [SUIT_],4                   { NOTRUMP? }
  JE    @R7_7
  CMP   [DBLBID_],1
  JNE   @R7_8
  JMP   @R7OLD

@R7_7:                              { / NOTRUMP CASE / }
  CMP   [ST_],0                     { ST=0  NON FORCING ? }
  JE    @EXIT
  CMP   [LEVEL_],3                  { 3NT OR LOWER BID ? }
  JG    @EXIT
  SUB   byte [ESI+BTPMN_],3         { BTPMN(NSIDE)=BTPMN(NSIDE)-3 }
  JNS   @R7_7B
  MOV   byte [ESI+BTPMN_],0

@R7_7B:
  SUB   byte [ESI+PTPMN_],3         { PTPMN(NSIDE)=PTPMN(NSIDE)-3 }
  JNS   @R7_7C
  MOV   byte [ESI+PTPMN_],0

@R7_7C:
  SUB   byte [ESI+BHCPMN_],3        { BHCPMN(NSIDE)=BHCPMN(NSIDE)-3 }
  JNS   @R7_7D
  MOV   byte [ESI+BHCPMN_],0

@R7_7D:
  SUB   byte [ESI+PHCPMN_],3        { PHCPMN(NSIDE)=PHCPMN(NSIDE)-3 }
  JNS   @R7_7E
  MOV   byte [ESI+PHCPMN_],0

@R7_7E:
  MOV   AL,[HCPMNOLD_]
  CMP   AL,byte [ESI+BHCPMN_]       { HCPMNOLD>BHCPMN(NSIDE) ? }
  JG    @R7OLD
  JMP   @EXIT

@R7_8:                              { / SUIT BID CASE / }
  CMP   [ST_],1                     { ST=1  FORCING ? }
  JNE   @R7_9
  JMP   @R7OLD

@R7_9:                              { / JUMPBID, CUEBID, SUIT BID CASE / }
  CMP   [ST_],2                     { ST=2  GAME FORCING ? }
  JNE   @EXIT
  CMP   [SUIT_],4                   { SUIT>=4 ? }
  JGE   @EXIT

  CMP   [SUIT_],2                   { SUIT=2,3 (MAJOR) ? }
  JL    @R7_12
  CMP   [LEVEL_],4
  JE    @R7OLD
  JMP   @EXIT

@R7_12:
  CMP   [LEVEL_],5                  { SUIT=0,1 (MINOR) }
  JE    @R7OLD
  JMP   @EXIT

@R7OLD:
  MOV   AL,[TPMNOLD_]
  MOV   byte [ESI+BTPMN_],AL        { BTPMN(NSIDE)=TPMNOLD }
  MOV   AL,[PTPMNOLD_]
  MOV   byte [ESI+PTPMN_],AL        { PTPMN(NSIDE)=PTPMNOLD }
  MOV   AL,[HCPMNOLD_]
  MOV   byte [ESI+BHCPMN_],AL       { BHCPMN(NSIDE)=HCPMNOLD }
  MOV   AL,[PHCMNOLD_]
  MOV   byte [ESI+PHCPMN_],AL       { PHCPMN(NSIDE)=PHCMNOLD }

@EXIT:
  RET


 {*******< GETBTCON >********************************************* }

 {         GET BIDDING TABLE CONDITION. }


@GETBTCON:
  MOV   word [WSUITMN_],$D0D
  MOV   word [WSUITMN_+2],$D0D
  MOV   word [WSUITMX_],0 
  MOV   word [WSUITMX_+2],0
  MOV   [WHCPMN_],$28
  MOV   [WHCPMX_],0
  MOV   [WTPMN_],$28
  MOV   [WTPMX_],0
  MOV   [WDPMN_],$28
  MOV   [WDPMX_],0
  MOV   [WPLYMN_],13
  MOV   [UPFLAG_],0                 { CLEAR UPDATE FLAG. }

  MOV   SI,[CURADR_]                { SI: OFFSET }
  SUB   SI,20
  MOV   EBX,[CURSEG_]               { EBX: TOP ADDRESS }
  MOV   CH,[CURLEN_]

 {*******  LOOP A  CH = CURLEN-1, ... , 1, 0  ***************** }

@G1_5:
  ADD   SI,20
  DEC   CH
  JNS   @G1_6

  CMP   [UPFLAG_],0                 { UPDATED ? }
  JE    @G1_5E
 {                                 CHECK TP AND HCP CONDITION }
 {                                 IF ALL CONDITION'S PLY=1 }
  CMP   [WTPMN_],$28
  JNE   @G1_5B
  MOV   AL,[WPLYMN_]
  ADD   AL,[WPLYMN_]
  ADD   AL,[WPLYMN_]
  SHR   AL,2
  ADD   AL,[WPLYMN_]
  MOV   [WTPMN_],AL                 { WTPMN=1.75*WPLYMN }

@G1_5B:
  CMP   [WHCPMN_],$28
  JNE   @G1_5C
  MOV   [WHCPMN_],0

@G1_5C:
  CMP   [WTPMX_],0
  JNE   @G1_5D
  MOV   [WTPMX_],31

@G1_5D:
  CMP   [WHCPMX_],0
  JNE   @G1_5E
  MOV   [WHCPMX_],31

@G1_5E:
  XOR  ESI,ESI
  XOR  EBX,EBX
  RET

@G1_6:
  CMP   [ILLCHK_],1
  JE    @G1_6A
  MOV   AL, byte [EBX+ESI+6]
  TEST  AL,4                        { ILLEGAL CONDITION ? }
  JNZ   @G1_5

@G1_6A:
  MOV   AL, byte [EBX+ESI+3]        { SCORING MODE CHECK. }
  SHR   AL,6
  CMP   AL,0
  JE    @G1_6A1
  DEC   AL
  CMP   AL,[TEAMMODE_]
  JE    @G1_6A1
  JMP   @G1_5

@G1_6A1:
  MOV   AL, byte [EBX+ESI+5]
  AND   AL,3                        { CHECK VULNERABILITY CONDITION }
  JZ    @G1_6D
  CMP   AL,3                        { EXTENDED VULNERABILITY CONDITION? }
  JE    @G1_6C_1
  MOV   AH,[NSIDE_]
  AND   AH,2
  JNZ   @G1_6B
  MOV   AH,1

@G1_6B:
  TEST  [VUL_],AH
  JZ    @G1_6C
  CMP   AL,2                        { VUL ? }
  JNE   @G1_5
  JMP   @G1_6D

@G1_6C:
  CMP   AL,1                        { NON-VUL ? }
  JE    @G1_6D
  JMP   @G1_5

@G1_6C_1:
  MOV   AL, byte [EBX+ESI+6]
  SHR   AL,5
  AND   AL,3                        { AL: 0=BOTH  NON-VUL  1=THEY ARE VUL }
  MOV   AH,[NSIDE_]                 {     2=WE ARE VUL     3=BOTH VUL }
  CMP   AH,2                        { EW SIDE? }
  JGE   @G1_6C_4
  CMP   AL,1                        { WE(NS) ARE NON-VUL, THEY(EW) ARE VUL? }
  JNE   @G1_6C_2
  MOV   AL,2
  JMP   @G1_6C_4

@G1_6C_2:
  CMP   AL,2                        { WE(NS) ARE NON-VUL, THEY(EW) ARE VUL? }
  JNE   @G1_6C_4
  MOV   AL,1
                                    { VUL: 0 = BOTH NON-VUL  1 = NS VUL }
@G1_6C_4:
  CMP   AL,[VUL_]                   {      2 = EW VUL        3 = BOTH VUL }
  JE    @G1_6D
  JMP   @G1_5

@G1_6D:
  MOV   [UPFLAG_],1                 { SET UPDATE FLAG. }
  MOV   [PLYFLG_],0
  MOV   AL, byte [EBX+ESI+17]
  AND   AL,1                        { PLY = 1 ? }
  JZ    @G1_6E
  MOV   [PLYFLG_],1                 { SET PLYFLG=1 }
  MOV   AL, byte [EBX+ESI+16]
  AND   AL,$F
  CMP   [WPLYMN_],AL
  JLE   @G1_6E
  MOV   [WPLYMN_],AL                { UPDATE MINIMUM PLAYING TRICKS. }

@G1_6E:
  MOV   AX, word [EBX+ESI]
  AND   AX,$1F                      { AL: TPMIN }
  MOV   DX, word [EBX+ESI+2]
  AND   DX,$1F                      { DL: HCPMIN }
  CMP   AL,DL
  JGE   @G1_6F
  MOV   AL,DL

@G1_6F:
  CMP   AL,0
  JNE   @G1_6G
  CMP   [PLYFLG_],1                 { IGNORE TPMIN=0 IF PLY=1 }
  JE    @G1_7

@G1_6G:
  CMP   [WTPMN_],AL
  JLE   @G1_7
  MOV   [WTPMN_],AL

@G1_7:
  CMP   AL,0
  JNE   @G1_7A
  CMP   DL,0
  JNE   @G1_7A
  CMP   [PLYFLG_],1                 { IGNORE HCPMIN=0 IF PLY=1 AND TPMIN=0 }
  JE    @G1_8

@G1_7A:
  CMP   [WHCPMN_],DL
  JLE   @G1_8
  MOV   [WHCPMN_],DL

@G1_8:
  CMP   [PLYFLG_],0                 { PLY = 1 ? }
  JE    @G1_8B
  MOV   AL,2                        { DPMIN=2 IF PLY=1. }
  JMP   @G1_8C

@G1_8B:
  MOV   AL, byte [EBX+ESI+16]
  AND   AL,$F                       { AL: DPMIN }

@G1_8C:
  CMP   [WDPMN_],AL
  JLE   @G1_8D
  MOV   [WDPMN_],AL

@G1_8D:
  MOV   DX, word [EBX+ESI+2]
  SHL   DX,3
  AND   DH,$1F                      { DH: HCPMAX }
  CMP   DH,$1F                      { HCPMAX=31 ? }
  JNE   @G1_A
  MOV   DH,$28                      { HCPMAX=Max }


@G1_A:
  MOV   AX, word [EBX+ESI]
  SHL   AX,3
  AND   AH,$1F                      { AH: TPMAX }
  CMP   AH,$1F                      { TPMAX=31 ? }
  JNE   @G1_B

  MOV   AL, byte [EBX+ESI+17]
  AND   AL,1                        { PLY = 1 ? }
  JNZ   @G1_A3
  MOV   AL, byte [EBX+ESI+16]
  SHR   AL,4                        { AL: DPMAX }
  CMP   AL,3
  JG    @G1_A3

@G1_A1:
  CMP   DH,$28
  JE    @G1_A3
  ADD   AL,2
  ADD   AL,DH
  MOV   AH,AL                       { TPMAX=HCPMAX+DPMAX+2 IF DPMAX=<3 }
  JMP   @G1_B

@G1_A3:
  MOV   AH,$28                      { TPMAX=Max }

@G1_B:
  CMP   DH,AH
  JLE   @G1_C
  MOV   DH,AH

@G1_C:
  CMP   [WTPMX_],AH
  JGE   @G1_D
  MOV   [WTPMX_],AH

@G1_D:
  CMP   [WHCPMX_],DH
  JGE   @G1_D2
  MOV   [WHCPMX_],DH

@G1_D2:
  MOV   AL, byte [EBX+ESI+17]
  AND   AL,1                        { PLY = 1 ? }
  JZ    @G1_D3
  MOV   AL,$28                      { DPMAX=Max IF PLY=1. }
  JMP   @G1_D4

@G1_D3:
  MOV   AL, byte [EBX+ESI+16]
  SHR   AL,4                        { AL: DPMAX }
  CMP   AL,15                       { DPMAX=15 ? }
  JNE   @G1_D4
  MOV   AL,$28                      { DPMAX=Max }

@G1_D4:
  CMP   [WDPMX_],AL
  JGE   @G1_D6
  MOV   [WDPMX_],AL

 {******   LOOP B   DI = 3, 2, 1, 0  (SUIT NO.) ******************** }

@G1_D6:
  MOV   EDI,3

@G1_E:
  SHL   DI,1
  PUSH  EBX
  ADD   EBX,EDI
  MOV   AX, word [EBX+ESI+8]
  SHR   EDI,1
  SHR   AX,5
  AND   AX,$1F                      { AL: LENGTH MAX }
  TEST  AL,$10
  JZ    @G1_E3
  MOV   AL,13                       { CASE OF RELATIVE LENGTH }

@G1_E3:
  CMP   byte [EDI+WSUITMX_],AL
  JGE   @G1_E5
  MOV   byte [EDI+WSUITMX_],AL

@G1_E5:
  MOV   AX, word [EBX+ESI+8]
  AND   AX,$1F                      { AL: LENGTH MIN }
  TEST  AL,$10
  JZ    @G1_E6
  MOV   AL,0                        { CASE OF RELATIVE LENGTH }

@G1_E6:
  CMP   byte [EDI+WSUITMN_],AL
  JLE   @G1_E7
  MOV   byte [EDI+WSUITMN_],AL

@G1_E7:
  POP   EBX
  DEC   DI
  JNS   @G1_E

 {******   END OF LOOP B ************************************* }

  JMP   @G1_5

 {******   END OF LOOP A ************************************** }

@RET:
  POP   ES                        { Recover EBX,ESI,EDI,EBP,ES }
  POP   EBP                       { when called from Pascal }
  POP   EDI
  POP   ESI
  POP   EBX
  POPFD
 end;

bfunc :=BFUNC_;
bid   :=BIDS_;
illg  :=ILLG_;
decls :=DECLS_;
cntrct:=CNTRCTS_;
alt   :=ALT_;
eot   :=EOT_;
nxtsgn:=NXTSGN_;
opside:=OPSIDEP_;

end;




