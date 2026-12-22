procedure asm_DCARD;

{***********************************************************************

  FUNCTION:  DISCARD THE LOSER CARDS BY NO-LOSE WINNERS.

  INPUT:  LOSERF_T01               --- 0=DISCARD THE QUICK LOSERS
                                    1=DISCARD THE 2ND LOSERS
          DSIDE_T01                --- DISCARD SIDE. 0=NS, 1=EW
          TSUIT_D_T01
          TRUMP_D_T01[0..3]        --- NUMBER OF TRUMPS FOR RUFFIN EACH SIDE

          WS0_T01[0..3]            --- NO-LOSE WINNERS IN EACH SUITS
          WS1_T01[0..3]            --- 1-LOSE WINNERS IN EACH SUITS
          WS0T_T01[0..3]           --- NO-LOSE (POSSIBLE) WINNERS BY RUFF
                                    IN EACH SUITS

  INPUT/OUTPUT:
          NT_D_T01[0..3]           --- HAND TABLE FOR DCARD
          NSUIT_D_T01[0..3,0..3]
          RNK_D_T01[0..3,0..3] (word)

  OUTPUT: WSUIT_D_T01              --- WINNER SUIT NO. FOR NO-LOSE DISCARD
                                    4=NO DISCARD
          DSUIT_D_T01              --- DISCARDED SUIT NO, 4=NO DISCARD

 *********************************************************************** }
begin
 asm
 {         **** MODIFY WS0 IF OPPS HAVE ONLY MASTER TRUMP **** }

  MOV   [OPPTOPTR_T01],0
  MOV   BX,3

@MD1:
  MOV   AL, byte [EBX+WS0_T01]
  MOV   byte [EBX+WS0_D_T01],AL        { SAVE ORIGINAL WS0 }
  DEC   BX
  JNS   @MD1

  XOR   BX,BX
  MOV   BL,[TSUIT_D_T01]
  SHL   BX,2
  MOV   AL,[DSIDE_T01]
  XOR   AL,1
  SHL   AL,1
  ADD   BL,AL
  SHL   BX,1
  MOV   AX, word [EBX+RNK_D_T01]
  OR    AX, word [EBX+RNK_D_T01+2]
  CMP   AX,1                        { OPPS HAVE ONLY ONE TOP TRUMP ? }
  JNE   @A0
  MOV   [OPPTOPTR_T01],1

  MOV   CL,3                        { CL: SUIT NO. I }

@MD2:
  CMP   CL,[TSUIT_D_T01]
  JE    @MD8
  XOR   BX,BX
  MOV   BL,CL
  MOV   DL, byte [EBX+WS0_D_T01]       { DL: WS0(I) }
  SHL   BX,2
  MOV   AL,[DSIDE_T01]
  SHL   AL,1
  ADD   BL,AL
  MOV   AL, byte [EBX+NSUIT_D_T01]
  CMP   AL, byte [EBX+NSUIT_D_T01+1]
  JGE   @MD3
  MOV   AL, byte [EBX+NSUIT_D_T01+1]

@MD3:
  CMP   AL,DL                       { LONGERSUIT THAN WS0(I) ? }
  JLE   @MD8
  SHL   BX,1
  MOV   AX, word [EBX+RNK_D_T01]
  OR    AX, word [EBX+RNK_D_T01+2]
  XOR   CH,CH                       { CH: NUMBE OF TOP CARD }

@MD4:
  SHR   AX,1
  JNC   @MD5
  INC   CH
  JMP   @MD4

@MD5:
  CMP   CH,DL                       { NUMBER OF TOP CARD > WS0(I) ? }
  JLE   @MD8
  XOR   BX,BX
  MOV   BL,CL
  INC   byte [EBX+WS0_D_T01]           { WS0(I)=WS0(I)+1 }

@MD8:
  DEC   CL
  JNS   @MD2

 {         **** INITIALIZE **** }

@A0:
  MOV   [WSUIT_D_T01],4                { WSUIT=4 }
  MOV   [DSUIT_D_T01],4                { DSUIT=4 }
  MOV   [LOSEM_T01],0                  { LOSEM=0 }
  MOV   [LOSED_T01],0                  { LOSED=0 }

  MOV   CL,3                        { SET LOOP COUNTER }

 {         **** LOOP A   CL = 3,2,1,0 **** }

@A1:
  CMP   [TSUIT_D_T01],CL               { TRUMP SUIT ? }
  JNE   @A1_1
  JMP   @B2

@A1_1:
  XOR   BX,BX
  MOV   BL,CL
  MOV   SI,BX                       { SI: SUIT NO. I }
  SAL   BX,2                        { BX: BASE POINER TO NSUIT(0,I) }

  XOR   AX,AX
  MOV   AL,[DSIDE_T01]
  SAL   AL,1
  MOV   DI,AX
  MOV   AL, byte [EBX+EDI+NSUIT_D_T01] { AL: NSUIT(N,I) }
  CMP   AL, byte [EBX+EDI+NSUIT_D_T01+1]
  JLE   @A1_2                       { DI: SSIDE }
  INC   DI

@A1_2:
  CMP   byte [EDI+TRUMP_D_T01],0       { TRUMP(SSIDE)=0 ? }
  JNE   @A1_3
  JMP   @B2

@A1_3:
  XOR   AX,AX
  MOV   AL,[DSIDE_T01]
  XOR   AL,1
  SAL   AL,1
  PUSH  DI
  MOV   DI,AX                       { DI: POINTER TO EW SIDE }
  MOV   AX, word [EBX+EDI+NSUIT_D_T01] { AL: NSUIT(E,I)  AH: NSUIT(W,I) }
  CMP   byte [EDI+TRUMP_D_T01],0       { TRUMPE=0 ? }
  JNE   @A1_4
  MOV   AL,13

@A1_4:
  CMP   byte [EDI+TRUMP_D_T01+1],0     { TRUMPW=0 ? }
  JNE   @A1_5
  MOV   AH,13

@A1_5:
  CMP   AH,AL
  JL    @A1_6
  XCHG  AL,AH                       { AH: RUFF+OPPTOPTR }

@A1_6:
  ADD   AH,[OPPTOPTR_T01]

  POP   DI                          { DI: SSIDE }
  MOV   AL, byte [ESI+WS0_D_T01]
  CMP   AL,AH
  JL    @A1_7
  MOV   AL,AH                       { AL: min(WS0(I), RUFF) }

@A1_7:
  SUB   AL, byte [EBX+EDI+NSUIT_D_T01]
  MOV   [DW0_T01],AL                   { DW0=min(WS0(I),RUFF)-NSUIT(SSIDE,I) }
  JG    @A1_8
  JMP   @B2

@A1_8:
  MOV   CH,3                        { SET LOOP COUNTER. }

 {         **** LOOP B  CH = 3,2,1,0 **** }

@A2:
  CMP   [TSUIT_D_T01],CH               { TRUMP SUIT ? }
  JE    @B1
  CMP   CL,CH                       { I=J ? }
  JE    @B1
                                    {/ SUIT J IS SOLID ? /}
  XOR   BX,BX
  MOV   BL,CH
  SHL   BX,1
  ADD   BL,[DSIDE_T01]
  SHL   BX,1
  MOV   AX, word [EBX+NSUIT_D_T01]
  CMP   AL,AH
  JGE   @A2_0B
  MOV   AL,AH                       { AL: MAX LENGTH OF DISCARD SIDE }

@A2_0B:
  XOR   BX,2
  MOV   DX, word [EBX+NSUIT_D_T01]
  CMP   DL,DH
  JGE   @A2_0D
  MOV   DL,DH                       { DL: MAX LENGTH OF OPP SIDE }

@A2_0D:
  CMP   AL,DL
  JLE   @A2_0F
  MOV   AL,DL                       { AL: REQUIRED NUMBER OF TOP WINNERS }

@A2_0F:
  XOR   BX,BX
  MOV   BL,CH
  SHL   BX,1
  ADD   BL,[DSIDE_T01]
  SHL   BX,2
  MOV   DX, word [EBX+RNK_D_T01]
  OR    DX, word [EBX+RNK_D_T01+2]
  MOV   BL,AL
  SHL   BX,1
  MOV   AX, word [EBX+MASK2_]
  AND   DX,AX
  CMP   DX,AX
  JE    @B1                         { DO NOT DISCARD FROM SOLID SUIT }

  XOR   BX,BX
  MOV   BL,CH
  SHL   BX,2
  ADD   BX,DI
  XOR   BX,1
  CMP   byte [EBX+NSUIT_D_T01],1       { SINGLETON OR VOID IN SSIDE'S PARTNER ? }
  JL    @A2_1
  JG    @A2_2
  XOR   BX,1
  SHL   BX,1
  TEST  word [EBX+RNK_D_T01],1         { SSIDE HAS TOP RANK ? }
  JZ    @A2_2

@A2_1:
  MOV   BL,CH
  CMP   byte [EBX+WS0T_T01],0          { WS0T(I)>0 ? }
  JG    @B1

 {                                 / ADJUST NUMBER OF QUICK WINNER / }
@A2_2:
  XOR   BX,BX
  MOV   BL,CH
  SAL   BX,2
  MOV   AL,[DSIDE_T01]
  SAL   AL,1
  ADD   BL,AL
  SAL   BX,1                        { BX: POINTER TO RNK(DSIDE,J) }
  MOV   AX, word [EBX+RNK_D_T01]
  OR    AX, word [EBX+RNK_D_T01+2]
  XOR   BL,BL

@A2_2B:
  SHR   AX,1
  JNC   @A2_2D
  INC   BL
  JMP   @A2_2B

@A2_2D:
  MOV   [W0ADJ_T01],BL                 { BL: NUMBER OF TOP CARDS }
  MOV   BL,CH
  SAL   BX,2
  MOV   AL,[DSIDE_T01]
  SAL   AL,1
  ADD   BL,AL                       { BX: POINTER TO NSUIT(DSIDE,J) }
  MOV   AX, word [EBX+NSUIT_D_T01]
  CMP   AL,AH
  JGE   @A2_2E
  MOV   AL,AH                       { AL: max( NN, NS ) }

@A2_2E:
  CMP   [W0ADJ_T01],AL
  JGE   @A2_2F
  MOV   AL,[W0ADJ_T01]                 { AL: NUMBER OF TOP WINNERS. }

@A2_2F:
  MOV   BL,CH
  SUB   AL, byte [EBX+WS0_D_T01]       { AL: WS0(J) }
  JNS   @A2_2G
  XOR   AL,AL

@A2_2G:
  MOV   [W0ADJ_T01],AL                 { W0ADJ:  max( TOP WINNER - WS0(J), 0 ) }

  XOR   BX,BX
  MOV   BL,CH
  MOV   SI,BX                       { SI: SUIT NO. J }
  SAL   BX,2                        { BX: BASE POINTER TO NSUIT(0,J) }

  PUSH  DI                          { SAVE DI }
  XOR   AX,AX
  MOV   AL,[DSIDE_T01]
  SAL   AX,1
  MOV   DI,AX
  MOV   AX, word [EDI+EBX+NSUIT_D_T01]
  CMP   byte [EDI+TRUMP_D_T01],0
  JG    @A2_2_1
  MOV   AL,13                       { AL: NSN }

@A2_2_1:
  CMP   byte [EDI+TRUMP_D_T01+1],0
  JG    @A2_2_2
  MOV   AH,13                       { AH: NSS }

@A2_2_2:
  CMP   AL,AH
  JL    @A2_3
  MOV   AL,AH

@A2_3:
  POP   DI                          { RECOVER DI }

{**************************************************************************}

  PUSH  DI                          { SAVE DI }

  MOV   AH, byte [EDI+EBX+NSUIT_D_T01]
  XOR   DI,1
  SUB   AH, byte [EDI+TRUMP_D_T01]
  JNS   @A2_3_1
  XOR   AH,AH

@A2_3_1:
  CMP   AL,AH
  JGE   @A2_3_2
  MOV   AL,AH

@A2_3_2:
  MOV   [NSMIND_T01],AL                { NSMIND=max(min(NSN,NSS),      }
                                    { max(0, NSUIT(SSIDE,J)-TRUMP(SSIDE'S PARTNER))) }
  POP   DI                          { RECOVER DI }

{**************************************************************************}

  MOV   AH, byte [EDI+EBX+NSUIT_D_T01]
  MOV   [RUFFD_T01],AH
  SUB   [RUFFD_T01],AL                 { RUFFD=NSUIT(SSIDE,J)-NSMIND }

@A2_3_4:
  SUB   AL, byte [ESI+WS0_D_T01]
  SUB   AL,[W0ADJ_T01]                 { AL: LOSED=NSMIND-WS0(J)-W0ADJ }
  JG    @A2_4                       { LOSED>0 ? }
  JMP   @B1

@A2_4:
  SUB   AL, byte [ESI+WS1_T01]
  CMP   AL,1
  JGE   @A2_5
  MOV   AL,1

@A2_5:
  MOV   [LOSED_T01],AL                 { LOSED=max(1, LOSED-WS1(J)) }
  CMP   byte [ESI+WS0_D_T01],0         { WS0(J)=0 ? }
  JNE   @A2_8
  CMP   [W0ADJ_T01],0                  { W0ADJ=0 ? }
  JNE   @A2_8
  CMP   [LOSERF_T01],1                 { LOSERF=1 ? }
  JNE   @A2_8
  CMP   byte [ESI+WS1_T01],0           { WS1(J)=0 ? }
  JNE   @A2_6
  JMP   @B1

@A2_6:
  MOV   DL, byte [EBX+EDI+NSUIT_D_T01]
  SUB   DL,[DW0_T01]
  CMP   DL,1
  JGE   @A3                         { DL: NSUITA=max(1, NSUIT(SSIDE,J)-DW0) }
  MOV   DL,1
  JMP   @A3

@A2_8:
  MOV   DL, byte [EBX+EDI+NSUIT_D_T01]
  SUB   DL,[DW0_T01]
  MOV   AL, byte [ESI+WS0_D_T01]
  ADD   AL,[W0ADJ_T01]
  CMP   DL,AL
  JGE   @A3                         { DL: NSUITA=max(WS0(J)+W0ADJ, }
  MOV   DL,AL                       {                NSUIT(SSIDE,J)-DW0) }

@A3:

{***************************************************************}

  MOV   DH,DL
  XOR   DI,1
  SUB   DH, byte [EBX+EDI+NSUIT_D_T01]
  JNS   @A3_0_2
  XOR   DH,DH

@A3_0_2:
  MOV   AH, byte [EDI+TRUMP_D_T01]
  XOR   DI,1
  CMP   DH,AH
  JLE   @A3_0_4
  MOV   DH,AH                       {DH: min(TRUMP(SSIDE'S PARTNER),  }
                                    {    max(NSUITA-NSUIT(SSIDE'S PARTNER,J),0) }
{***************************************************************}
@A3_0_4:
  MOV   AL,[NSMIND_T01]
  MOV   AH,DL
  SUB   AH,DH
  CMP   AL,AH
  JL    @A3_1                       { AL: NSMIND=min(NSMIND, NSUITA-DH) }
  MOV   AL,AH

@A3_1:
  SUB   AL, byte [ESI+WS0_D_T01]
  SUB   AL,[W0ADJ_T01]                 { AL: LOSEA=max(NSMIND-WS0(J)-W0ADJ,0) }
  JNS   @A3_1_2
  XOR   AL,AL

@A3_1_2:
  CMP   AL,0
  JLE   @A3_3                       { LOSEA>0 ? }
  SUB   AL, byte [ESI+WS1_T01]
  CMP   AL,1
  JGE   @A3_3                       { AL: LOSEA=max(1, LOSEA-WS1(J)) }
  MOV   AL,1

@A3_3:
  NEG   AL
  ADD   AL,[LOSED_T01]                 { AL: LOSED-LOSEA }
  CMP   [LOSEM_T01],AL                 { LOSEM<LOSED-LOSEA ? }
  JG    @B1
  JL    @A3_5
  CMP   AL,0
  JE    @B1

  MOV   AH, byte [ESI+WS0_D_T01]
  ADD   AH,[W0ADJ_T01]
  ADD   AH, byte [ESI+WS1_T01]
  ADD   AH,[RUFFD_T01]
  CMP   [NWINM_T01],AH                 { NWINM IS FEWER ? }
  JG    @A3_5
  JL    @B1

  MOV   AH,[LOSED_T01]
  CMP   AH,[LOSEDM_T01]                { LOSED<LOSEDM }
  JGE   @B1

                                    {*** UPDATE DISCARD SUIT. ***}
@A3_5:
  MOV   [LOSEM_T01],AL                 { LOSEM=LOSED-LOSEA }
  MOV   [WSUIT_D_T01],CL               { WSUIT=I }
  MOV   [DSUIT_D_T01],CH               { DSUIT=J }
  MOV   AX,DI
  MOV   [SSIDEM_T01],AL                { SSIDEM=SSIDE }
  MOV   AL, byte [EBX+EDI+NSUIT_D_T01]
  SUB   AL,DL
  MOV   [NSUITM_T01],AL                { NSUITM=NSUIT(SSIDE,J)-NSUITA }
  MOV   AH, byte [ESI+WS0_D_T01]
  ADD   AH,[W0ADJ_T01]
  ADD   AH, byte [ESI+WS1_T01]
  ADD   AH,[RUFFD_T01]
  MOV   [NWINM_T01],AH                 { NWINM=WS0(J)+W0ADJ+WS1(J)+RUFFD }
  MOV   AH,[LOSED_T01]
  MOV   [LOSEDM_T01],AH                { LOSEDM=LOSED }

@B1:
  DEC   CH
  JS    @B2
  JMP   @A2

 {         ** END OF LOOP B ** }

@B2:
  DEC   CL
  JS    @C1
  JMP   @A1

 {         ** END OF LOOP A ** }

@C1:
  CMP   [DSUIT_D_T01],4                { DSUIT=4 ? }
  JNE   @C1_2
  RET

@C1_2:
  XOR   BX,BX
  MOV   BL,[DSUIT_D_T01]               { BX: DSUIT }
  XOR   AX,AX
  MOV   AL, byte [EBX+NT_D_T01]
  MOV   CX,AX                       { CX: NT(DSUIT) }
  SUB   AL,[NSUITM_T01]
  MOV   byte [EBX+NT_D_T01],AL         { NT(DSUIT)=NT(DSUIT)-NSUITM }

  SAL   BX,2                        { BX: DSUIT*4 }
  XOR   AX,AX
  MOV   AL,[SSIDEM_T01]
  MOV   DI,AX                       { DI: SSIDEM }
  MOV   AL,[NSUITM_T01]                { NSUIT(SSIDEM,DSUIT)= }
  SUB   byte [EBX+EDI+NSUIT_D_T01],AL  {   NSUIT(SSIDEM,DSUIT)-NSUITM }

  SAL   BX,1                        { BX: DSUIT*8 }
  SAL   DI,1                        { DI: SSIDEM*2 }
  MOV   DX, word [EBX+EDI+RNK_D_T01]   { DX: RNK(SSIDEM,DSUIT) }
  MOV   SI,CX
  DEC   SI
  SAL   SI,1
  MOV   AX, word [ESI+MASK1_]
  MOV   [TESTFLAG_T01],AX

 {         ** LOOP C  UNTIL NSUITM=0 **    UPDATE CARD HOLDING }
 {                                         BX: DSUIT*8 }
 {                                         DX: RNK(SSIDEM,DSUIT) }
 {                                         SI: POINTER TO MASK TABLE. }
 {                                         TESTFLAG: TEST FLAG. }
@C2:
  TEST  [TESTFLAG_T01],DX
  JNZ   @C2_2

@C2_1:
  SAR   [TESTFLAG_T01],1
  SUB   SI,2
  JMP   @C2

@C2_2:
  MOV   DI,6                        { SET LOOP COUNTER }

 {         ** LOOP D  DI=6, 4, 2, 0 ** }

@C2_3:
  MOV   CX, word [EBX+EDI+RNK_D_T01]   { CX: RNK(I,DSUIT) }
  MOV   AX,CX
  AND   CX, word [ESI+MASK2_]
  SAR   AX,1
  AND   AX, word [ESI+MASK3_]
  OR    CX,AX
  MOV   word [EBX+EDI+RNK_D_T01],CX    { UPDATE RNK(I,DSUIT) }
  SUB   DI,2
  JNS   @C2_3

 {         ** END OF LOOP D ** }

  DEC   [NSUITM_T01]                   { NSUITM=NSUITM-1 }
  JLE   @C2_5
  JMP   @C2_1

 {         ** END OF LOOP C ** }

@C2_5:
  RET

 end;
end;
