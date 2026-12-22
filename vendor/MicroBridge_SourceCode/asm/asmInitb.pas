procedure initb( var manual, decls: integer;  var cntrct: ContractType;
                 var illg: integer );

{*********************************************************************

  FUNCTION:   1. INITIALIZE FOR BID.
              2. RECIEVE THE MANUAL SET CONTRACT.

  INPUT:  DEALER_               --- DEALER SIDE NO.
          R1SEEDO_ (word)       --- RANDOM NUMBER SEED. 12345=FIX RANDOM MODE
          R2SEEDO_ (word)

  OUTPUT: DECLS_                --- DECLARER SIDE NO. 4 = BIDDING CONTINUED.
          CNTRCT_[0..2]         --- CNTRCT(0): TRUMP SUIT NO.
                                          (1): CONTRACT LEVEL.
                                          (2): 0=NON DOUBLED, 1=DOUBLED, 2=REDOUBLED.

          NSIDE_                --- CURRENT BID SIDE
          NBID_                 --- NUMBER OF BIDS

          R1SEED_  (word)       --- RANDOM NUMBER
          R2SEED_  (word)

          BSUITMN_[0..3,0..3]   --- HAND CONDITION DERIVED FROM BIDDING INFORMATION.
          BSUITMX_[0..3,0..3]       BSUITMN(I,J): Side I, Suit J,
          BHCPMN_[0..3]             BHCPMN(I):    Side I
          BHCPMX_[0..3]
          BTPMN_[0..3]
          BTPMX_[0..3]
          BNACE_[0..3]
          BDPMN_[0..3]
          BDPMX_[0..3]
          NKEYCRD1_[0..3]       --- NUMBER OF KEY CARDS 1. $FF=NO CONDITION
          NKEYCRD2_[0..3]       --- NUMBER OF KEY CARDS 2. NKEYCRD1 OR NKEYCRD2
          AGSUIT_               --- AGREED SUIT NO. $FF=RKCB 4NT HAS NOT BEEN CALLED.
          QUEENFLG_[0..3]       --- 0=NO QUEEN IN THE TRUMP SUIT
                                    1=THRER IS QUEEN IN THE TRUMP SUIT.
                                    $FF=UNKNOWN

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

          CUEBYSIM_[0..3]       --- 1=CUE BID HAS DONE BY COMPUTER SIMULATION
                                    0=NO CUE BID BY COMPUTER SYMULATION
 ********************************************************************* }
begin

MANUAL_  :=manual;
CNTRCTS_ :=cntrct; { Output variable when manual=0, but needs assignment for setting string length }
if manual<>0  then
begin
  DECLS_   :=decls;
end;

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

 {         **** RESET  RANDOM NUMBER SEED **** }

  MOV   AX,[R1SEEDO_]
  MOV   [R1SEED_],AX
  MOV   AX,[R2SEEDO_]
  MOV   [R2SEED_],AX

  CMP   [MANUAL_],0                 { MANUAL=0 ? }
  JNE   @A1

 {         ****** INITIALIZE MODE. ****** }

  MOV   AL,[DEALER_]
  MOV   [NSIDE_],AL                 { NSIDE=DEALER }
  MOV   [NBID_],0                   { NBID =0 }
  JMP   @INITHC

 {         ****** SET CONTRACT MODE. ****** }

@A1:
  MOV   [NBID_],0                   { NBID =0 }
  MOV   AL,[DECLS_]
  CMP   AL,0
  JL    @A1_1
  CMP   AL,3
  JLE   @A2
@A1_1:
  JMP   @ERROR

@A2:
  MOV   DX, word [CNTRCTS_+1]       { DX: LOWER 2 BYTES OF CNTRCTS }
  MOV   CX, word [CNTRCTS_+3]       { CX: UPPER 2 BYTES OF CNTRCTS }

  CMP   CX,$5858                    { 'XX': REDOUBLE ? }
  JNE   @A3
  MOV   byte [CNTRCT_+2],2
  JMP   @A5

@A3:
  CMP   CX,$2058                    { 'X ' }
  JNE   @A4
  MOV   byte [CNTRCT_+2],1
  JMP   @A5

@A4:
  MOV   byte [CNTRCT_+2],0
  CMP   CX,$2020                    { '  ' }
  JE    @A5
  JMP   @ERROR

@A5:
  MOV   BX,7

@A6:
  CMP   DL, byte [EBX+LEVMK_-1]
  JE    @A7
  DEC   BX
  JNZ   @A6
  JMP   @ERROR

@A7:
  MOV   byte [CNTRCT_+1],BL         { SET LEVEL. }
  MOV   BX,4

@A8:
  CMP   DH, byte [EBX+BIDMK_]
  JE    @A9
  DEC   BX
  JNS   @A8
  JMP   @ERROR

@A9:
  MOV   byte [CNTRCT_],BL           { SET SUIT. }
  MOV   [ILLG_],0                   { ILLG%=0 }

@INITHC:
  MOV   word [BHCPMN_],0
  MOV   word [BHCPMN_+2],0
  MOV   word [BHCPMX_],$2828
  MOV   word [BHCPMX_+2],$2828
  MOV   word [BTPMN_],0
  MOV   word [BTPMN_+2],0
  MOV   word [BTPMX_],$2828
  MOV   word [BTPMX_+2],$2828
  MOV   word [BNACE_],$FFFF
  MOV   word [BNACE_+2],$FFFF
  MOV   word [BNKING_],$FFFF
  MOV   word [BNKING_+2],$FFFF
  MOV   word [BDPMN_],0
  MOV   word [BDPMN_+2],0
  MOV   word [BDPMX_],$2828
  MOV   word [BDPMX_+2],$2828
  MOV   word [NKEYCRD1_],$FFFF
  MOV   word [NKEYCRD1_+2],$FFFF
  MOV   word [NKEYCRD2_],0
  MOV   word [NKEYCRD2_+2],0
  MOV   [AGSUIT_],$FF
  MOV   word [QUEENFLG_],$FFFF
  MOV   word [QUEENFLG_+2],$FFFF

  MOV   word [PHCPMN_],0
  MOV   word [PHCPMN_+2],0
  MOV   word [PTPMN_],0
  MOV   word [PTPMN_+2],0
  MOV   word [QHCPMN_],0
  MOV   word [QHCPMN_+2],0
  MOV   word [QHCPMX_],$2828
  MOV   word [QHCPMX_+2],$2828

  MOV   word [OHCPMN_],0
  MOV   word [OHCPMN_+2],0
  MOV   word [OHCPMX_],$2828
  MOV   word [OHCPMX_+2],$2828
  MOV   word [OTPMN_],0
  MOV   word [OTPMN_+2],0
  MOV   word [OTPMX_],$2828
  MOV   word [OTPMX_+2],$2828

  MOV   BX,14

@A10:
  MOV   word [BSUITMN_+EBX],0
  MOV   word [BSUITMX_+EBX],$D0D
  MOV   word [PSUITMN_+EBX],0
  MOV   word [PSUITMX_+EBX],$D0D
  MOV   word [QSUITMN_+EBX],0
  MOV   word [QSUITMX_+EBX],$D0D
  MOV   word [OSUITMN_+EBX],0
  MOV   word [OSUITMX_+EBX],$D0D
  MOV   word [AFTERFIT_+EBX],0
  SUB   BX,2
  JNS   @A10
  MOV   [OPENSIDE_],4
  MOV   dword [CUEBYSIM_],0
  MOV   [BID4NS_],7
  MOV   [BID4EW_],7

{*****************************************************************************
   INITIALIZE FOR asm_CARDPLAY ROUTINE.
   asm_CARDPLAY IS CALLED FROM asm_BIDLEV FOR CALCULATING EXPECTED WINNING
   TRICKS BY DOUBLE DUMMY.

  OUTPUT: NTO_[0..3]            --- NTO(I): NUMBER OF CARDS IN SUIT I
          NSUITO_[0..3,0..3]    --- NSUITO(I,J): NUMBER OF CARDS IN THE
                                                 SIDE I OF THE SUIT J
          RNKO_[0..3,0..3]      --- RNKO(I,J):   CONTENTS OF THE SIDE I
          (word)                                 OF THE SUIT J
                                    K-TH BIT SHOWS CARD HOLDING OF RANK K
                                             0=NOT HOLDING   1=HOLDING.

          REMC_[0..3]           --- REMAINING CARD TABLE AT THE START OF
                                    A TRICK. UPDATED AT THE END OF TRICK.

          DCLSUIT1_
          DCLSUIT2_
          AKQASUM_[0..3]
          AKQCARD_[0..3]
          OLSUIT_:              --- OPENING LEAD SUIT

          VOIDMK_[0..3,0..3]    --- VOIDMK(I,J): THE SUIT J OF SIDE I IS KNOWN
                                                 VOID ?  NO=0,  YES=1
          PLAYEDMK_[0..3,0..3]  --- PLAYEDMK(I,J): NUMBER OF PLAY OF SUIT J BY
                                                   SIDE I ?  0=NOT PLAYED YET
          LASTPLAY_[0..3,0..3]  --- LASTPLAY(I,J): 0=NOT PLAYED (SIDE I, SUIT J)
                                                   1=LAST PLAY IS SUIT LEAD
                                                   2=LAST PLAY IS SUIT FOLLOW
                                                   3=LAST PLAY IS DISCARD
          PCSTAT_[0..12,0..3]   --- CARD STATUS TABLE

                                    ===== SIGNAL RELATED VARIABLE =============
          XLEAD_[0..3]
          HLEAD_[0..3]
          K2LEAD_[0..3]
          L2LEAD_[0..3]
          MUDLEAD_[0..3]
          DFSIGN_[0..3]
          DFCARD_[0..3]
          CNTSIG1_[0..3]
          CNTSIG2_[0..3]
          MHSIDE_[0..3]
          DRPSIDE_[0..3]
          RTRNLEAD_[0..3]
          DECLNOAQ_

 *****************************************************************************}

 {         **** CLEAR  PCSTAT(13,4) }

  CLD
  MOV   ECX,13
  XOR   EAX,EAX                     { PCSTAT(13,4)=0,  }
  MOV   EDI, offset PCSTAT_
  REP   STOSD
  XOR   EDI,EDI

 {         **** CLEAR  VOIDMK(I,J), PLAYEDMK(I,J), LASTPLAY(I,J) **** }

  XOR   EAX,EAX
  MOV   dword [VOIDMK_],EAX
  MOV   dword [VOIDMK_+4],EAX
  MOV   dword [VOIDMK_+8],EAX
  MOV   dword [VOIDMK_+12],EAX
  MOV   dword [PLAYEDMK_],EAX
  MOV   dword [PLAYEDMK_+4],EAX
  MOV   dword [PLAYEDMK_+8],EAX
  MOV   dword [PLAYEDMK_+12],EAX
  MOV   dword [LASTPLAY_],EAX
  MOV   dword [LASTPLAY_+4],EAX
  MOV   dword [LASTPLAY_+8],EAX
  MOV   dword [LASTPLAY_+12],EAX

 {         **** INITIALIZE SPLAY BUFFER **** }

  MOV   ECX,65535

@B0:
  XOR   EBX,EBX
  MOV   BX,CX
  SHL   EBX,6
  MOV   word [EBX+BUFFAREA1_+$6],$FFFF
  MOV   word [EBX+BUFFAREA2_+$6],$FFFF
  DEC   ECX
  JNS   @B0

  MOV   ECX,65535

@B0_1:
  XOR   EBX,EBX
  MOV   BX,CX
  SHL   EBX,6
  MOV   word [EBX+BUF7AREA1_],$FFFF
  MOV   word [EBX+BUF6AREA1_],$FFFF
  MOV   word [EBX+BUF5AREA1_],$FFFF
  MOV   word [EBX+BUF4AREA1_],$FFFF
  MOV   word [EBX+BUF3AREA1_],$FFFF
  MOV   word [EBX+BUF2AREA1_],$FFFF
  MOV   word [EBX+BUF7AREA2_],$FFFF
  MOV   word [EBX+BUF6AREA2_],$FFFF
  MOV   word [EBX+BUF5AREA2_],$FFFF
  MOV   word [EBX+BUF4AREA2_],$FFFF
  MOV   word [EBX+BUF3AREA2_],$FFFF
  MOV   word [EBX+BUF2AREA2_],$FFFF
  DEC   ECX
  JNS   @B0_1
  XOR   EBX,EBX

 {         **** INITIALIZE SIGNAL FLAGS **** }

  MOV   word [HLEAD_],$404
  MOV   word [HLEAD_+2],$404
  MOV   word [XLEAD_],$404
  MOV   word [XLEAD_+2],$404
  MOV   word [K2LEAD_],$404
  MOV   word [K2LEAD_+2],$404
  MOV   word [L2LEAD_],$404
  MOV   word [L2LEAD_+2],$404
  MOV   word [MUDLEAD_],0
  MOV   word [MUDLEAD_+2],0
  MOV   word [DFSIGN_],$404
  MOV   word [DFSIGN_+2],$404
  MOV   word [CNTSIG1_],$404
  MOV   word [CNTSIG1_+2],$404
  MOV   word [CNTSIG2_],$404
  MOV   word [CNTSIG2_+2],$404
  MOV   [DCLSUIT1_],4
  MOV   [DCLSUIT2_],4
  MOV   [OLSUIT_],4
  MOV   word [AKQASUM_],$404
  MOV   word [AKQASUM_+2],$404
  MOV   word [MHSIDE_],$404
  MOV   word [MHSIDE_+2],$404
  MOV   word [DRPSIDE_],$404
  MOV   word [DRPSIDE_+2],$404
  MOV   word [RTRNLEAD_],$404
  MOV   word [RTRNLEAD_+2],$404
  MOV   word [DECLNOAQ_],$D0D
  MOV   word [DECLNOAQ_+2],$D0D

 {         **** SET HAND TABLE **** }

  CLD
  MOV   ESI, offset HANDO_
  MOV   EDI, offset RNKO_
  MOV   ECX,8
  REP   MOVSD
  XOR   ESI,ESI
  XOR   EDI,EDI

  MOV   word [NTO_],$D0D            { NTO(0)=13  NTO(1)=13 }
  MOV   word [NTO_+2],$D0D          { NTO(2)=13  NTO(3)=13 }

  MOV   SI,15                       { SET LOOP COUNTER. }

 {         **  LOOP  SI = 15, 14, ..., 0  ** }

@B1:
  SHL   SI,1
  MOV   DI, word [ESI+RNKO_]
  SHR   SI,1
  XOR   CL,CL
  MOV   CH,12                       { SET INNER LOOP COUNTER. }

@B1_1:
  SHR   DI,1
  JNC   @B1_2
  INC   CL

@B1_2:
  DEC   CH
  JNS   @B1_1

  MOV   byte [ESI+NSUITO_],CL       { SET NSUITO(I) }
  DEC   SI
  JNS   @B1

 {         **  END OF LOOP  ** }

  MOV   word [REMC_],$1FFF          { SET REMC }
  MOV   word [REMC_+2],$1FFF
  MOV   word [REMC_+4],$1FFF
  MOV   word [REMC_+6],$1FFF

 {         **** CLEAR  WLTABL BUFFER ****  }

  MOV   ECX,65535

@B2:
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
  JNS   @B2
  XOR   EBX,EBX

{***** END OF INITIALIZE FOR asm_CARDPLAY ROUTINE ****************************}

  JMP   @RET

@ERROR:
  MOV   word [ILLG_],1              { ILLG=1 }

@RET:
  POP   ES                        { Recover EBX,ESI,EDI,EBP,ES }
  POP   EBP                       { when called from Pascal }
  POP   EDI
  POP   ESI
  POP   EBX
  POPFD
 end;

manual :=MANUAL_;
decls  :=DECLS_;
cntrct :=CNTRCTS_;
illg   :=ILLG_;

end;
