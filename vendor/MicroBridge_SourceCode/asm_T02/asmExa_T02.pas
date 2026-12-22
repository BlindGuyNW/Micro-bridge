procedure asm_EXA;

{***********************************************************************

  FUNCTION:  ESTIMATE THE NUMBER OF EACH SIDE WINNERS ON SOME
             PLAY LINES (NO-LOSE DISCARD & TRUMP HANDLING)

  INPUT:  NT_A_T02[0..3]           --- HAND TABLE FOR EXB 
          NSUIT_A_T02[0..3,0..3]
          RNK_A_T02[0..3,0..3] (word)
          TRK_A_T02
          LEAD_A_T02
          TSUIT_A_T02

          NSERCH_               --- MAXIMUM DEPTH OF RECURSIVE CALL.

  OUTPUT: WLTB_T02[0..7,0..17]     --- WIN-LOSE TABLE (1)-(18)        
                                    WLTB(I): WIN, WIN0, WINT, WINE,
                                             LOSE,LOSE0,LOSET,LOSEE

 *********************************************************************** }
begin
 asm

 {         **** INITIALIZE **** }

 {         INITIALIZE OUTPUT TABLE. }

  MOV   [ORSIDE_T02],0                 { ORSIDE=0 }
  MOV   BX,$88
@INIT1:
  MOV   byte [EBX+WLTB_T02+C_WIN_],$FF { WIN(I)=-1 }
  SUB   BX,8
  JNS   @INIT1

 {         SET TRUMP LENGTH. }

  XOR   BX,BX
  MOV   BL,[TSUIT_A_T02]
  CMP   BL,4                        { NOTRUMP ? }
  JE    @INIT2

  SAL   BX,2
  MOV   AX, word [EBX+NSUIT_A_T02]     { TRUMPN=NSUIT(N,TSUIT) }
  MOV   word [TRUMP_A_T02],AX          { TRUMPS=NSUIT(N,TSUIT) }
  MOV   AX, word [EBX+NSUIT_A_T02+2]   { TRUMPE=NSUIT(N,TSUIT) }
  MOV   word [TRUMP_A_T02+2],AX        { TRUMPW=NSUIT(N,TSUIT) }

@INIT2:

 {         **** CHECK TRUMP HOLDING **** }

  CMP   [TSUIT_A_T02],4                { NOTRUMP ? }
  JNE   @A1_1
  JMP   @A5

@A1_1:
  MOV   AX, word [TRUMP_A_T02]
  OR    AL,AH                       { NS SIDE HAS TRUMPS ? }
  JNZ   @A2

  MOV   DL,1                        { DL: TRUMP SIDE. 1=EW }
  MOV   AX, word [TRUMP_A_T02+2]
  OR    AL,AH                       { EW SIDE HAS TRUMPS ? }
  JNZ   @A2_1
  JMP   @A5

@A2:
  XOR   DL,DL                       { DL: TRUMP SIDE. 0=NS }
  MOV   AX, word [TRUMP_A_T02+2]
  OR    AL,AH                       { EW SIDE HAS TRUMPS ? }
  JZ    @A2_1
  JMP   @B1

 {         **** EITHER NS OR EW SIDE HAS TRUMPS **** }

 {         EXPECT(1): USE ALL TRUMP FOR RUFF }
@A2_1:
  MOV   EAX, dword [NT_A_T02]          { SET HAND TABLE 0 }
  MOV   dword [NT_H_T02],EAX
  MOV   EAX, dword [NSUIT_A_T02]
  MOV   dword [NSUIT_H_T02],EAX
  MOV   EAX, dword [NSUIT_A_T02+4]
  MOV   dword [NSUIT_H_T02+4],EAX
  MOV   EAX, dword [NSUIT_A_T02+8]
  MOV   dword [NSUIT_H_T02+8],EAX
  MOV   EAX, dword [NSUIT_A_T02+12]
  MOV   dword [NSUIT_H_T02+12],EAX
  CLD                                 { SET DIRECTION FLAG TO INCREMENT MODE. }
  MOV   ESI,offset RNK_A_T02             { RNK_H(4,4) <- RNK_A(4,4) }
  MOV   EDI,offset RNK_H_T02
  MOV   ECX,8
  REP   MOVSD
  XOR   ESI,ESI
  XOR   EDI,EDI

  MOV   AL,[TRK_A_T02]
  MOV   [TRK_H_T02],AL
  MOV   AL,[LEAD_A_T02]
  MOV   [LEAD_H_T02],AL
  MOV   AL,[TSUIT_A_T02]
  MOV   [TSUIT_H_T02],AL
  MOV   [WSIDE_H_T02],DL               { WSIDE=TRUMP SIDE. }
  MOV   AX, word [TRUMP_A_T02]         { SET TRUMP }
  MOV   word [TRUMP_H_T02],AX
  MOV   AX, word [TRUMP_A_T02+2]
  MOV   word [TRUMP_H_T02+2],AX
  MOV   [WSUIT_H_T02],4                { WSUIT=4 }
  MOV   [DSUIT_H_T02],4                { DSUIT=4 }
  MOV   dword [MUSTHRUF_H_T02],0

  PUSH  DX                          { SAVE TRUMP SIDE. }
  CALL  asm_HPLAY
  POP   DX                          { RECOVER TRUMP SIDE. }

  MOV   EAX, dword [NT_A_T02]          { SET HAND TABLE 0 }
  MOV   dword [NT_D_T02],EAX
  MOV   EAX, dword [NSUIT_A_T02]
  MOV   dword [NSUIT_D_T02],EAX
  MOV   EAX, dword [NSUIT_A_T02+4]
  MOV   dword [NSUIT_D_T02+4],EAX
  MOV   EAX, dword [NSUIT_A_T02+8]
  MOV   dword [NSUIT_D_T02+8],EAX
  MOV   EAX, dword [NSUIT_A_T02+12]
  MOV   dword [NSUIT_D_T02+12],EAX
  CLD                                 { SET DIRECTION FLAG TO INCREMENT MODE. }
  MOV   ESI,offset RNK_A_T02             { RNK_D(4,4) <- RNK_A(4,4) }
  MOV   EDI,offset RNK_D_T02
  MOV   ECX,8
  REP   MOVSD
  XOR   ESI,ESI
  XOR   EDI,EDI

  MOV   AL,[LEAD_A_T02]
  SAR   AL,1
  CMP   AL,DL                       { LEAD SIDE = TRUMP SIDE ? }
  JE    @A2_4
  MOV   [LOSERF_T02],1                 { LOSERF=1 }
  JMP   @A2_5

@A2_4:
  MOV   [LOSERF_T02],0                 { LOSERF=0 }

@A2_5:
  MOV   [DSIDE_T02],DL                 { DSIDE=TRUMP SIDE }
  MOV   AL,[TSUIT_A_T02]
  MOV   [TSUIT_D_T02],AL
  MOV   AX, word [TRUMP_A_T02]
  MOV   word [TRUMP_D_T02],AX
  MOV   AX, word [TRUMP_A_T02+2]
  MOV   word [TRUMP_D_T02+2],AX

  PUSH  DX                          { SAVE TRUMP SIDE. }
  CALL  asm_DCARD
  POP   DX                          { RECOVER TRUMP SIDE. }

  MOV   AL,[WSUIT_D_T02]
  MOV   AH,[DSUIT_D_T02]
  CMP   DL,0                        { TRUMP SIDE=NS ? }
  JNE   @A2_6
  MOV   [WSUIT1_T02],AL                { WSUIT1=WSUIT }
  MOV   [DSUIT1_T02],AH                { DSUIT1=DSUIT }
  MOV   [WSUIT2_T02],4                 { WSUIT2=4 }
  MOV   [DSUIT2_T02],4                 { DSUIT2=4 }
  JMP   @A2_7

@A2_6:
  MOV   [WSUIT1_T02],4                 { WSUIT1=4 }
  MOV   [DSUIT1_T02],4                 { DSUIT1=4 }
  MOV   [WSUIT2_T02],AL                { WSUIT2=WSUIT }
  MOV   [DSUIT2_T02],AH                { DSUIT2=DSUIT }

@A2_7:
  MOV   AX, word [TRUMP_A_T02]         { SET TRUMP }
  MOV   word [TRUMP1_T02],AX
  MOV   word [TRUMP2_T02],AX
  MOV   AX, word [TRUMP_A_T02+2]
  MOV   word [TRUMP1_T02+2],AX
  MOV   word [TRUMP2_T02+2],AX

  MOV   [LCON_T02],0                   { LCON=0 }
  MOV   AL,[TRK_A_T02]
  MOV   [TRK_E_T02],AL
  MOV   AL,[LEAD_A_T02]
  MOV   [LEAD_E_T02],AL
  MOV   AL,[TSUIT_A_T02]
  MOV   [TSUIT_E_T02],AL               { SET TSUIT }

  MOV   EAX, dword [NT_D_T02]          { SET HAND TABLE 1 }
  MOV   dword [NT_E_T02],EAX
  MOV   EAX, dword [NSUIT_D_T02]
  MOV   dword [NSUIT_E_T02],EAX
  MOV   EAX, dword [NSUIT_D_T02+4]
  MOV   dword [NSUIT_E_T02+4],EAX
  MOV   EAX, dword [NSUIT_D_T02+8]
  MOV   dword [NSUIT_E_T02+8],EAX
  MOV   EAX, dword [NSUIT_D_T02+12]
  MOV   dword [NSUIT_E_T02+12],EAX
  CLD                                 { SET DIRECTION FLAG TO INCREMENT MODE. }
  MOV   ESI,offset RNK_D_T02             { RNK_E(4,4) <- RNK_D(4,4) }
  MOV   EDI,offset RNK_E_T02
  MOV   ECX,8
  REP   MOVSD
  XOR   ESI,ESI
  XOR   EDI,EDI

  PUSH  DX                          { SAVE TRUMP SIDE. }
  CALL  asm_EXPECT
  POP   DX                          { RECOVER TRUMP SIDE. }
                                       { SET OUTPUT TABLE (1) }
  MOV   AL,[WIN_E_T02]
  MOV   AH,[WIN0_E_T02]
  MOV   word [WLTB_T02+C_WIN_],AX
  MOV   AL,[WINT_E_T02]
  MOV   AH,[WINE_E_T02]
  MOV   word [WLTB_T02+C_WINT_],AX
  MOV   AL,[LOSE_E_T02]
  MOV   AH,[LOSE0_E_T02]
  MOV   word [WLTB_T02+C_LOSE_],AX
  MOV   AL,[LOSET_E_T02]
  MOV   AH,[LOSEE_E_T02]
  MOV   word [WLTB_T02+C_LOSET_],AX

 {         EXPECT(2): DRAW 1 ROUND OF TRUMP (USE TRUMP SUIT ENTRY) }

@A3:
  MOV   EAX, dword [NT_A_T02]          { SET HAND TABLE 0 }
  MOV   dword [NT_H_T02],EAX
  MOV   EAX, dword [NSUIT_A_T02]
  MOV   dword [NSUIT_H_T02],EAX
  MOV   EAX, dword [NSUIT_A_T02+4]
  MOV   dword [NSUIT_H_T02+4],EAX
  MOV   EAX, dword [NSUIT_A_T02+8]
  MOV   dword [NSUIT_H_T02+8],EAX
  MOV   EAX, dword [NSUIT_A_T02+12]
  MOV   dword [NSUIT_H_T02+12],EAX
  CLD                                 { SET DIRECTION FLAG TO INCREMENT MODE. }
  MOV   ESI,offset RNK_A_T02             { RNK_H(4,4) <- RNK_A(4,4) }
  MOV   EDI,offset RNK_H_T02
  MOV   ECX,8
  REP   MOVSD
  XOR   ESI,ESI
  XOR   EDI,EDI

  MOV   AL,[TRK_A_T02]
  MOV   [TRK_H_T02],AL
  MOV   AL,[LEAD_A_T02]
  MOV   [LEAD_H_T02],AL
  MOV   AL,[TSUIT_A_T02]
  MOV   [TSUIT_H_T02],AL
  MOV   [WSIDE_H_T02],DL               { WSIDE=TRUMP SIDE. }
  MOV   AX, word [TRUMP_A_T02]         { SET TRUMP }
  MOV   word [TRUMP_H_T02],AX
  MOV   AX, word [TRUMP_A_T02+2]
  MOV   word [TRUMP_H_T02+2],AX
  CMP   DL,1
  JE    @A3_1
  CMP   byte [TRUMP_H_T02],0
  JE    @RET
  CMP   byte [TRUMP_H_T02+1],0
  JE    @RET
  DEC   byte [TRUMP_H_T02]             { TRUMP(N)=TRUMP(N)-1 IF BOTH N & S HAS TRUMP }
  DEC   byte [TRUMP_H_T02+1]           { TRUMP(S)=TRUMP(S)-1 IF BOTH N & S HAS TRUMP }
  JMP   @A3_2

@A3_1:
  CMP   byte [TRUMP_H_T02+2],0
  JE    @RET
  CMP   byte [TRUMP_H_T02+3],0
  JE    @RET
  DEC   byte [TRUMP_H_T02+2]           { TRUMP(E)=TRUMP(E)-1 IF BOTH E & W HAS TRUMP }
  DEC   byte [TRUMP_H_T02+3]           { TRUMP(W)=TRUMP(W)-1 IF BOTH E & W HAS TRUMP }

@A3_2:
  MOV   [WSUIT_H_T02],4                { WSUIT=4 }
  MOV   [DSUIT_H_T02],4                { DSUIT=4 }
  MOV   dword [MUSTHRUF_H_T02],0

  PUSH  DX                          { SAVE TRUMP SIDE. }
  CALL  asm_HPLAY
  POP   DX                          { RECOVER TRUMP SIDE. }

  MOV   EAX, dword [NT_A_T02]          { SET HAND TABLE 0 }
  MOV   dword [NT_D_T02],EAX
  MOV   EAX, dword [NSUIT_A_T02]
  MOV   dword [NSUIT_D_T02],EAX
  MOV   EAX, dword [NSUIT_A_T02+4]
  MOV   dword [NSUIT_D_T02+4],EAX
  MOV   EAX, dword [NSUIT_A_T02+8]
  MOV   dword [NSUIT_D_T02+8],EAX
  MOV   EAX, dword [NSUIT_A_T02+12]
  MOV   dword [NSUIT_D_T02+12],EAX
  CLD                                 { SET DIRECTION FLAG TO INCREMENT MODE. }
  MOV   ESI,offset RNK_A_T02             { RNK_D(4,4) <- RNK_A(4,4) }
  MOV   EDI,offset RNK_D_T02
  MOV   ECX,8
  REP   MOVSD
  XOR   ESI,ESI
  XOR   EDI,EDI

  MOV   AL,[LEAD_A_T02]
  SAR   AL,1
  CMP   AL,DL                       { LEAD SIDE = TRUMP SIDE ? }
  JE    @A3_4
  MOV   [LOSERF_T02],1                 { LOSERF=1 }
  JMP   @A3_5

@A3_4:
  MOV   [LOSERF_T02],0                 { LOSERF=0 }

@A3_5:
  MOV   [DSIDE_T02],DL                 { DSIDE=TRUMP SIDE }
  MOV   AL,[TSUIT_A_T02]
  MOV   [TSUIT_D_T02],AL
  MOV   AX, word [TRUMP_A_T02]
  MOV   word [TRUMP_D_T02],AX
  MOV   AX, word [TRUMP_A_T02+2]
  MOV   word [TRUMP_D_T02+2],AX

  CMP   DL,1
  JE    @A3_5_1
  DEC   byte [TRUMP_D_T02]             { TRUMP(N)=TRUMP(N)-1 IF BOTH N & S HAS TRUMP }
  DEC   byte [TRUMP_D_T02+1]           { TRUMP(S)=TRUMP(S)-1 IF BOTH N & S HAS TRUMP }
  JMP   @A3_5_2

@A3_5_1:
  DEC   byte [TRUMP_D_T02+2]           { TRUMP(E)=TRUMP(E)-1 IF BOTH E & W HAS TRUMP }
  DEC   byte [TRUMP_D_T02+3]           { TRUMP(W)=TRUMP(W)-1 IF BOTH E & W HAS TRUMP }

@A3_5_2:
  PUSH  DX                          { SAVE TRUMP SIDE. }
  CALL  asm_DCARD
  POP   DX                          { RECOVER TRUMP SIDE. }

  MOV   AL,[WSUIT_D_T02]
  MOV   AH,[DSUIT_D_T02]
  CMP   DL,0                        { TRUMP SIDE=NS ? }
  JNE   @A3_6
  MOV   [WSUIT1_T02],AL                { WSUIT1=WSUIT }
  MOV   [DSUIT1_T02],AH                { DSUIT1=DSUIT }
  MOV   [WSUIT2_T02],4                 { WSUIT2=4 }
  MOV   [DSUIT2_T02],4                 { DSUIT2=4 }
  JMP   @A3_7

@A3_6:
  MOV   [WSUIT1_T02],4                 { WSUIT1=4 }
  MOV   [DSUIT1_T02],4                 { DSUIT1=4 }
  MOV   [WSUIT2_T02],AL                { WSUIT2=WSUIT }
  MOV   [DSUIT2_T02],AH                { DSUIT2=DSUIT }

@A3_7:
  MOV   AX, word [TRUMP_A_T02]         { SET TRUMP }
  CMP   AL,0
  JE    @A3_7_1
  DEC   AL

@A3_7_1:
  CMP   AH,0
  JE    @A3_7_2
  DEC   AH

 @A3_7_2:                           { TRUMP1(N)=TRUMP1(N)-1 IF >0 }
  MOV   word [TRUMP1_T02],AX           { TRUMP1(S)=TRUMP1(S)-1 IF >0 }
  MOV   word [TRUMP2_T02],AX           { TRUMP2(N)=TRUMP2(N)-1 IF >0 }
                                    { TRUMP2(S)=TRUMP2(S)-1 IF >0 }
  MOV   AX, word [TRUMP_A_T02+2]
  CMP   AL,0
  JE    @A3_7_3
  DEC   AL

@A3_7_3:
  CMP   AH,0
  JE    @A3_7_4
  DEC   AH

 @A3_7_4:                           { TRUMP1(E)=TRUMP1(E)-1 IF >0 }
  MOV   word [TRUMP1_T02+2],AX         { TRUMP1(W)=TRUMP1(W)-1 IF >0 }
  MOV   word [TRUMP2_T02+2],AX         { TRUMP2(E)=TRUMP2(E)-1 IF >0 }
                                    { TRUMP2(W)=TRUMP2(W)-1 IF >0 }

  MOV   [LCON_T02],0                   { LCON=0 }
  MOV   AL,[TRK_A_T02]
  MOV   [TRK_E_T02],AL
  MOV   AL,[LEAD_A_T02]
  MOV   [LEAD_E_T02],AL
  MOV   AL,[TSUIT_A_T02]
  MOV   [TSUIT_E_T02],AL               { SET TSUIT }

  MOV   EAX, dword [NT_D_T02]          { SET HAND TABLE 1 }
  MOV   dword [NT_E_T02],EAX
  MOV   EAX, dword [NSUIT_D_T02]
  MOV   dword [NSUIT_E_T02],EAX
  MOV   EAX, dword [NSUIT_D_T02+4]
  MOV   dword [NSUIT_E_T02+4],EAX
  MOV   EAX, dword [NSUIT_D_T02+8]
  MOV   dword [NSUIT_E_T02+8],EAX
  MOV   EAX, dword [NSUIT_D_T02+12]
  MOV   dword [NSUIT_E_T02+12],EAX
  CLD                               { SET DIRECTION FLAG TO INCREMENT MODE. }
  MOV   ESI,offset RNK_D_T02           { RNK_E(4,4) <- RNK_D(4,4) }
  MOV   EDI,offset RNK_E_T02
  MOV   ECX,8
  REP   MOVSD
  XOR   ESI,ESI
  XOR   EDI,EDI

  PUSH  DX                          { SAVE TRUMP SIDE. }
  CALL  asm_EXPECT
  POP   DX                          { RECOVER TRUMP SIDE. }

  MOV   AL,[LEAD_A_T02]
  SHR   AL,1
  CMP   AL,DL
  JNE   @A3_9
                                    { SET OUTPUT TABLE (4) IF LEAD SIDE=TRUMP SIDE }
  MOV   AL,[WIN_E_T02]
  MOV   AH,[WIN0_E_T02]
  MOV   word [WLTB_T02+C_WIN_+24],AX
  MOV   AL,[WINT_E_T02]
  MOV   AH,[WINE_E_T02]
  MOV   word [WLTB_T02+C_WINT_+24],AX
  MOV   AL,[LOSE_E_T02]
  MOV   AH,[LOSE0_E_T02]
  MOV   word [WLTB_T02+C_LOSE_+24],AX
  MOV   AL,[LOSET_E_T02]
  MOV   AH,[LOSEE_E_T02]
  MOV   word [WLTB_T02+C_LOSET_+24],AX
  RET

@A3_9:                              { SET OUTPUT TABLE (2) IF LEAD SIDE<>TRUMP SIDE }
  MOV   AL,[WIN_E_T02]
  MOV   AH,[WIN0_E_T02]
  MOV   word [WLTB_T02+C_WIN_+8],AX
  MOV   AL,[WINT_E_T02]
  MOV   AH,[WINE_E_T02]
  MOV   word [WLTB_T02+C_WINT_+8],AX
  MOV   AL,[LOSE_E_T02]
  MOV   AH,[LOSE0_E_T02]
  MOV   word [WLTB_T02+C_LOSE_+8],AX
  MOV   AL,[LOSET_E_T02]
  MOV   AH,[LOSEE_E_T02]
  MOV   word [WLTB_T02+C_LOSET_+8],AX

@RET:
  RET

 {         **** NEITHER SIDE HAVE TRUMPS **** }

@A5:
  MOV   [WSUIT1_T02],4                 { WSUIT1=4 }
  MOV   [DSUIT1_T02],4                 { DSUIT1=4 }
  MOV   [WSUIT2_T02],4                 { WSUIT2=4 }
  MOV   [DSUIT2_T02],4                 { DSUIT2=4 }
  XOR   AX,AX
  MOV   word [TRUMP1_T02],AX           { SET TRUMP }
  MOV   word [TRUMP1_T02+2],AX
  MOV   word [TRUMP2_T02],AX
  MOV   word [TRUMP2_T02+2],AX
  MOV   [LCON_T02],0                   { LCON=0 }
  MOV   AL,[TRK_A_T02]
  MOV   [TRK_E_T02],AL
  MOV   AL,[LEAD_A_T02]
  MOV   [LEAD_E_T02],AL
  MOV   AL,[TSUIT_A_T02]
  MOV   [TSUIT_E_T02],AL               { SET TSUIT }

  MOV   EAX, dword [NT_A_T02]          { SET HAND TABLE 0 }
  MOV   dword [NT_E_T02],EAX
  MOV   EAX, dword [NSUIT_A_T02]
  MOV   dword [NSUIT_E_T02],EAX
  MOV   EAX, dword [NSUIT_A_T02+4]
  MOV   dword [NSUIT_E_T02+4],EAX
  MOV   EAX, dword [NSUIT_A_T02+8]
  MOV   dword [NSUIT_E_T02+8],EAX
  MOV   EAX, dword [NSUIT_A_T02+12]
  MOV   dword [NSUIT_E_T02+12],EAX
  CLD                                 { SET DIRECTION FLAG TO INCREMENT MODE. }
  MOV   ESI,offset RNK_A_T02             { RNK_E(4,4) <- RNK_A(4,4) }
  MOV   EDI,offset RNK_E_T02
  MOV   ECX,8
  REP   MOVSD
  XOR   ESI,ESI
  XOR   EDI,EDI

  CALL  asm_EXPECT
                                       { SET OUTPUT TABLE (1) }
  MOV   AL,[WIN_E_T02]
  MOV   AH,[WIN0_E_T02]
  MOV   word [WLTB_T02+C_WIN_],AX
  MOV   AL,[WINT_E_T02]
  MOV   AH,[WINE_E_T02]
  MOV   word [WLTB_T02+C_WINT_],AX
  MOV   AL,[LOSE_E_T02]
  MOV   AH,[LOSE0_E_T02]
  MOV   word [WLTB_T02+C_LOSE_],AX
  MOV   AL,[LOSET_E_T02]
  MOV   AH,[LOSEE_E_T02]
  MOV   word [WLTB_T02+C_LOSET_],AX
  RET

 {         **** BOTH NS & EW HAVE TRUMPS **** }

@B1:
  MOV   EAX, dword [NT_A_T02]          { SET HAND TABLE 0 }
  MOV   dword [NT_B_T02],EAX
  MOV   EAX, dword [NSUIT_A_T02]
  MOV   dword [NSUIT_B_T02],EAX
  MOV   EAX, dword [NSUIT_A_T02+4]
  MOV   dword [NSUIT_B_T02+4],EAX
  MOV   EAX, dword [NSUIT_A_T02+8]
  MOV   dword [NSUIT_B_T02+8],EAX
  MOV   EAX, dword [NSUIT_A_T02+12]
  MOV   dword [NSUIT_B_T02+12],EAX
  CLD                                 { SET DIRECTION FLAG TO INCREMENT MODE. }
  MOV   ESI,offset RNK_A_T02             { RNK_B(4,4) <- RNK_A(4,4) }
  MOV   EDI,offset RNK_B_T02
  MOV   ECX,8
  REP   MOVSD
  XOR   ESI,ESI
  XOR   EDI,EDI

  MOV   AL,[TRK_A_T02]
  MOV   [TRK_B_T02],AL
  MOV   AL,[LEAD_A_T02]
  MOV   [LEAD_B_T02],AL
  MOV   AL,[TSUIT_A_T02]
  MOV   [TSUIT_B_T02],AL               { SET TSUIT }
  MOV   [LCONA_B_T02],0                { LCONA=1 }
  MOV   [OINDEX_B_T02], offset WLTB_T02

  CALL  asm_EXB

  CMP   [NSERCH_],1                 { NSERCH=1 ? }
  JE    @B1_1
  RET

 {  ****** CHECK 1-LOSE RUFF ****** }

@B1_1:
  MOV   EAX, dword [NT_A_T02]          { SET HAND TABLE 0 }
  MOV   dword [NT_H_T02],EAX
  MOV   EAX, dword [NSUIT_A_T02]
  MOV   dword [NSUIT_H_T02],EAX
  MOV   EAX, dword [NSUIT_A_T02+4]
  MOV   dword [NSUIT_H_T02+4],EAX
  MOV   EAX, dword [NSUIT_A_T02+8]
  MOV   dword [NSUIT_H_T02+8],EAX
  MOV   EAX, dword [NSUIT_A_T02+12]
  MOV   dword [NSUIT_H_T02+12],EAX
  CLD                                 { SET DIRECTION FLAG TO INCREMENT MODE. }
  MOV   ESI,offset RNK_A_T02             { RNK_H(4,4) <- RNK_A(4,4) }
  MOV   EDI,offset RNK_H_T02
  MOV   ECX,8
  REP   MOVSD
  XOR   ESI,ESI
  XOR   EDI,EDI

  MOV   AL,[TRK_A_T02]
  MOV   [TRK_H_T02],AL
  MOV   AL,[LEAD_A_T02]
  MOV   [LEAD_H_T02],AL
  MOV   AL,[TSUIT_A_T02]               { SET TSUIT }
  MOV   [TSUIT_H_T02],AL
  MOV   AL,[LEAD_A_T02]                { WSIDE=LEAD SIDE. }
  SAR   AL,1
  MOV   [WSIDE_H_T02],AL
  MOV   AX, word [TRUMP_A_T02]
  MOV   word [TRUMP_H_T02],AX
  MOV   AX, word [TRUMP_A_T02+2]
  MOV   word [TRUMP_H_T02+2],AX
  MOV   [WSUIT_H_T02],4                { WSUIT=4 }
  MOV   [DSUIT_H_T02],4                { DSUIT=4 }
  MOV   dword [MUSTHRUF_H_T02],0

  CALL  asm_HPLAY

  CMP   [WR0_T02],0                    { WR0=0 ? }
  JE    @B1_3
  MOV   DL,1                        { DL: NRC=1 }
  JMP   @B3

@B1_3:
  CMP   [WR1_T02],0                    { WR1=0 ? }
  JE    @B1_4
  MOV   DL,2                        { DL: NRC=2 }
  JMP   @B3

@B1_4:
  CMP   [WR2_T02],0                    { WR2=0 ? }
  JE    @B1_5
  MOV   DL,3                        { DL: NRC=3 }
  JMP   @B3

@B1_5:
  RET

@B3:
  XOR   BX,BX
  MOV   BL,[LEAD_A_T02]
  SAR   BL,1
  SAL   BX,1                        { BX: LEAD SIDE POINTER. }
  MOV   CX, word [EBX+TRUMP_A_T02]     { CL: TRUMPN OR TRUMPE }
                                    { CH: TRUMPS OR TRUMPW }
  XOR   BX,2                        { BX: NON LEAD SIDE POINTER. }
  MOV   AL, byte [W1T_T02]             { W1T(1,I)=0 FOR ALL I ? }
  OR    AL, byte [W1T_T02+2]
  OR    AL, byte [W1T_T02+4]
  OR    AL, byte [W1T_T02+6]
  JZ    @B3_4

  CMP   CL,CH
  JLE   @B3_2
  CMP   CL, byte [EBX+TRUMP_A_T02]
  JLE   @B3_2
  CMP   CL, byte [EBX+TRUMP_A_T02+1]
  JLE   @B3_2
  JMP   @B3_4

@B3_2:
  CMP   CL,DL                       { TRUMPN>NRC ? }
  JG    @B4

@B3_4:
  MOV   AL, byte [W1T_T02+1]           { W1T(2,I)=0  FOR ALL I ? }
  OR    AL, byte [W1T_T02+3]
  OR    AL, byte [W1T_T02+5]
  OR    AL, byte [W1T_T02+7]
  JZ    @B3_6

  CMP   CH,CL
  JLE   @B3_5
  CMP   CH, byte [EBX+TRUMP_A_T02]
  JLE   @B3_5
  CMP   CH, byte [EBX+TRUMP_A_T02+1]
  JLE   @B3_5
  RET

@B3_5:
  CMP   CH,DL                       { TRUMPS>NRC ? }
  JG    @B4

@B3_6:
  RET

 {         ** 1-LOSE RUFF ** }

@B4:
  MOV   EAX, dword [NT_A_T02]          { SET HAND TABLE 0 }
  MOV   dword [NT_B_T02],EAX
  MOV   EAX, dword [NSUIT_A_T02]
  MOV   dword [NSUIT_B_T02],EAX
  MOV   EAX, dword [NSUIT_A_T02+4]
  MOV   dword [NSUIT_B_T02+4],EAX
  MOV   EAX, dword [NSUIT_A_T02+8]
  MOV   dword [NSUIT_B_T02+8],EAX
  MOV   EAX, dword [NSUIT_A_T02+12]
  MOV   dword [NSUIT_B_T02+12],EAX
  CLD                                 { SET DIRECTION FLAG TO INCREMENT MODE. }
  MOV   ESI,offset RNK_A_T02             { RNK_B(4,4) <- RNK_A(4,4) }
  MOV   EDI,offset RNK_B_T02
  MOV   ECX,8
  REP   MOVSD
  XOR   ESI,ESI
  XOR   EDI,EDI

  MOV   AL,[TRK_A_T02]
  MOV   [TRK_B_T02],AL
  MOV   AL,[LEAD_A_T02]
  MOV   [LEAD_B_T02],AL
  MOV   AL,[TSUIT_A_T02]
  MOV   [TSUIT_B_T02],AL               { SET TSUIT }
  MOV   [LCONA_B_T02],1                { LCONA=1 }
  MOV   [OINDEX_B_T02], offset WLTB_T02
  ADD   [OINDEX_B_T02],$48

  CALL  asm_EXB
  RET

 end;
end;
