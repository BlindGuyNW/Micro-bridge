procedure initp( var pside: integer );

{***********************************************************************

  FUNCTION:   INITIALIZE FOR PLAY.

  INPUT:  HANDO_[0..3,0..3]     --- HANDO(I,J): ORIGINAL CARD HOLDING OF
          (word)                                SIDE I,SUIT J
          DECLS_                --- DECLARER SIDE NO.
          CNTRCT_[0..2]         --- CNTRCT(0): TRUMP SUIT NO.
                                          (1): CONTRACT LEVEL.
                                          (2): 0=NON DOUBLED, 1=DOUBLED, 2=REDOUBLED.

  OUTPUT: NTO_[0..3]            --- NTO(I): NUMBER OF CARDS IN SUIT I
          NSUITO_[0..3,0..3]    --- NSUITO(I,J): NUMBER OF CARDS IN THE
                                                 SIDE I OF THE SUIT J
          RNKO_[0..3,0..3]      --- RNKO(I,J):   CONTENTS OF THE SIDE I
          (word)                                 OF THE SUIT J
                                    K-TH BIT SHOWS CARD HOLDING OF RANK K
                                             0=NOT HOLDING   1=HOLDING.

          TRK_                  --- THE REST OF THE TRICKS AT THE END OF SEARCH
          LEADP_                --- LEAD SIDE AT THE START OF SEARCH
          TSUIT_                --- TRUMP SUIT NO.
          NTURN_                --- TURN NO. OF THE 1ST PLAYER OF THE TRICK


          REMC_[0..3]           --- REMAINING CARD TABLE AT THE START OF
                                    A TRICK. UPDATED AT THE END OF TRICK.

          DUMMY_                --- DUMMY SIDE NO.
          DWIN_                 --- WINNING TRIKS OF DECLARE.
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

 *********************************************************************** }
begin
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

@A0:
  XOR   EBX,EBX
  MOV   BX,CX
  SHL   EBX,6
  MOV   word [EBX+BUFFAREA1_+$6],$FFFF
  MOV   word [EBX+BUFFAREA2_+$6],$FFFF
  DEC   ECX
  JNS   @A0

  MOV   ECX,65535

@A0_1:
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
  JNS   @A0_1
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

@A1:
  SHL   SI,1
  MOV   DI, word [ESI+RNKO_]
  SHR   SI,1
  XOR   CL,CL
  MOV   CH,12                       { SET INNER LOOP COUNTER. }

@A1_1:
  SHR   DI,1
  JNC   @A1_2
  INC   CL

@A1_2:
  DEC   CH
  JNS   @A1_1

  MOV   byte [ESI+NSUITO_],CL       { SET NSUITO(I) }
  DEC   SI
  JNS   @A1

 {         **  END OF LOOP  ** }

  MOV   AL, byte [CNTRCT_]
  MOV   [TSUIT_],AL                 { SET TSUIT. }

  MOV   [TRK_],12                   { SET TRK=12 }
  MOV   [DWIN_],0                   { SET DWIN=0 }
  MOV   [NTURN_],0                  { SET NTURN=0 }
  MOV   word [REMC_],$1FFF          { SET REMC }
  MOV   word [REMC_+2],$1FFF
  MOV   word [REMC_+4],$1FFF
  MOV   word [REMC_+6],$1FFF
  MOV   BL,[DECLS_]                 { SET DUMMY }
  MOV   BH,BL
  AND   BH,2
  AND   BL,1
  XOR   BL,1
  OR    BL,BH
  MOV   [DUMMY_],BL

  XOR   BX,BX
  XOR   AX,AX
  MOV   BL,[DECLS_]
  MOV   AL, byte [EBX+OPLEAD_]
  MOV   [LEADP_],AL

  POP   ES                        { Recover EBX,ESI,EDI,EBP,ES }
  POP   EBP                       { when called from Pascal }
  POP   EDI
  POP   ESI
  POP   EBX
  POPFD
 end;

pside:=LEADP_;

end;
