procedure asm_EXB;

{***********************************************************************

  FUNCTION:  NS SIDE TRUMP HANDLING.

  INTPUT:  NT_B_[0..3]          --- HAND TABLE FOR EXB 
           NSUIT_B_[0..3,0..3]
           RNK_B_[0..3,0..3] (word)
           TRK_B_
           LEAD_B_
           TSUIT_B_

           LCONA_B_             --- 1-LOSE RUFF BY LEAD SIDE.  0=NO, 1=YES 
           OINDEX_B_            --- TOP ADDRESS OF WIN-LOSE TABLE (1) 


  OUTPUT: WIN-LOSE TABLE (1) = WIN(1),  WIN0(1),  WINT(1),  WINE(1),
                               LOSE(1), LOSE0(1), LOSET(1), LOSEE(1)
          WIN-LOSE TABLE (2)
          WIN-LOSE TABLE (3)
          WIN-LOSE TABLE (4)
          WIN-LOSE TABLE (5)
          WIN-LOSE TABLE (6)
          WIN-LOSE TABLE (7)
          WIN-LOSE TABLE (8)
          WIN-LOSE TABLE (9)

 *********************************************************************** }
begin
 asm

 {         **** INITIALIZE **** }

 {         SET LEAD SIDE TO NS  IF LCONA=0 }
 {         SET LEAD SIDE TO EW  IF LCONA=1 }

  CMP   [LCONA_B_],0                { LCONA=0 ? }
  JE    @INIT0
  CMP   [LEAD_B_],1                 { LEAD SIDE=NS ? }
  JLE   @INIT1
  JMP   @INIT6

@INIT0:
  CMP   [LEAD_B_],1                 { LEAD SIDE=NS ? }
  JG    @INIT1
  JMP   @INIT6
 {                                  CHANG NSUIT & RNK }
@INIT1:
  MOV   CX,3
  MOV   [ORSIDE_],1                 { ORSIDE=1 }
@INIT2:
  MOV   SI,CX
  SAL   SI,2                        { SI: 4*CX }
  MOV   AX, word [ESI+NSUIT_B_]
  XCHG  AL,AH
  XCHG  AX, word [ESI+NSUIT_B_+2]
  MOV   word [ESI+NSUIT_B_],AX

  SAL   SI,1                        { SI: 8*CX }
  MOV   AX, word [ESI+RNK_B_]
  XCHG  AX, word [ESI+RNK_B_+6]
  MOV   BX, word [ESI+RNK_B_+2]
  XCHG  BX, word [ESI+RNK_B_+4]
  MOV   word [ESI+RNK_B_+2],AX
  MOV   word [ESI+RNK_B_],BX
  DEC   CX
  JNS   @INIT2
 {                                  CHANGE LEAD }
  CMP   [LEAD_B_],1
  JG    @INIT5
  JE    @INIT3
  MOV   [LEAD_B_],3
  JMP   @INIT6

@INIT3:
  MOV   [LEAD_B_],2
  JMP   @INIT6

@INIT5:
  SUB   [LEAD_B_],2

 {         SET TRUMP LENGTH }

@INIT6:
  XOR   BX,BX
  MOV   BL,[TSUIT_B_]
  SAL   BX,2
  MOV   AX, word [EBX+NSUIT_B_]
  MOV   [TRUMPN_B_],AL              { TRUMPN=NSUIT(N,TSUIT) }
  MOV   [TRUMPS_B_],AH              { TRUMPS=NSUIT(S,TSUIT) }
  MOV   AX, word [EBX+NSUIT_B_+2]
  MOV   [TRUMPE_B_],AL              { TRUMPE=NSUIT(E,TSUIT) }
  MOV   [TRUMPW_B_],AH              { TRUMPW=NSUIT(W,TSUIT) }
  MOV   AL,[TRK_B_]
  MOV   [TRK_C_],AL
  MOV   AL,[LEAD_B_]
  MOV   [LEAD_C_],AL
  MOV   AL,[TSUIT_B_]
  MOV   [TSUIT_C_],AL
  MOV   AL,[LCONA_B_]
  MOV   [LCONA_C_],AL

  MOV   AL,[TRUMPN_B_]
  MOV   AH,[TRUMPS_B_]
  CMP   AL,AH
  JG    @INIT8
  MOV   AL,AH

@INIT8:
  MOV   [NSTMAX_B_],AL              { NSTMAX=max(TRUMPN,TRUMPS) }
  MOV   AL,[TRUMPE_B_]
  MOV   AH,[TRUMPW_B_]
  CMP   AL,AH
  JG    @INIT9
  MOV   AL,AH

@INIT9:
  MOV   [EWTMAX_B_],AL              { EWTMAX=max(TRUMPE,TRUMPW) }
  MOV   word [MUSTHRUF_],0          { MUSTHRUF(N)=0, MUSTHRUF(S)=0 }
  MOV   word [LOWRUF_],0            { LOWRUF(N)=0,   LOWRUF(S)=0   }


 {         ** INITIAL HPLAY ** }

@A1_3:
  MOV   EAX, dword [NT_B_]          { SET HAND TABLE 0 }
  MOV   dword [NT_H_],EAX
  MOV   EAX, dword [NSUIT_B_]
  MOV   dword [NSUIT_H_],EAX
  MOV   EAX, dword [NSUIT_B_+4]
  MOV   dword [NSUIT_H_+4],EAX
  MOV   EAX, dword [NSUIT_B_+8]
  MOV   dword [NSUIT_H_+8],EAX
  MOV   EAX, dword [NSUIT_B_+12]
  MOV   dword [NSUIT_H_+12],EAX
  CLD                                 { SET DIRECTION FLAG TO INCREMENT MODE. }
  MOV   ESI,offset RNK_B_             { RNK_H(4,4) <- RNK_B(4,4) }
  MOV   EDI,offset RNK_H_
  MOV   ECX,8
  REP   MOVSD
  XOR   ESI,ESI
  XOR   EDI,EDI

  MOV   AL,[TRK_B_]
  MOV   [TRK_H_],AL
  MOV   AL,[LEAD_B_]
  MOV   [LEAD_H_],AL
  MOV   AL,[TSUIT_B_]
  MOV   [TSUIT_H_],AL               { SET TSUIT }
  MOV   [WSIDE_H_],0                { WSIDE=NS }
  MOV   AL,[TRUMPN_B_]              { TRUMP(N)=TRUMPN }
  MOV   AH,[TRUMPS_B_]              { TRUMP(S)=TRUMPS }
  MOV   word [TRUMP_H_],AX
  MOV   AL,[TRUMPE_B_]
  MOV   AH,[TRUMPW_B_]
  MOV   word [TRUMP_H_+2],AX        { TRUMP(E)=TRUMPE, TRUMP(W)=TRUMPW }
  MOV   [WSUIT_H_],4                { WSUIT=4 }
  MOV   [DSUIT_H_],4                { DSUIT=4 }
  MOV   dword [MUSTHRUF_H_],0

  CALL  asm_HPLAY

 {         ** NO-LOSE TRUMP CASH & NO-LOSE DISCARD (NS) ** }

  MOV   AL,[TRLOSE_]
  MOV   [TRLOSEA_],AL               { TRLOSEA=TRLOSE }

  MOV   AL,[LCONA_B_]
  MOV   [LOSERF_],AL                { LOSERF=LCONA }
  MOV   [DSIDE_],0                  { DSIDE=NS }
  MOV   AL,[TSUIT_B_]
  MOV   [TSUIT_D_],AL               { SET TSUIT }

  MOV   DL,[EWTMAX_B_]
  MOV   DH,[TCASH_H_]
  CMP   DL,DH
  JLE   @A1_5
  MOV   DL,DH                       { DL: TCASH=min(EWTMAX,TCASH.H) }

@A1_5:
  MOV   [TCASH_C_],DL               { SET TCASH FOR EXC. }
  MOV   AL,[TRUMPN_B_]
  MOV   AH,[TRUMPS_B_]
  SUB   AL,DL
  JNS   @A1_6
  XOR   AL,AL

@A1_6:
  SUB   AH,DL
  JNS   @A1_7
  XOR   AH,AH
 {                                  TRUMP(N)=max(TRUMPN-TCASH,0) }
@A1_7:
  MOV   word [TRUMP_D_],AX          { TRUMP(S)=max(TRUMPS-TCASH,0) }
  MOV   AL,[TRUMPE_B_]
  MOV   AH,[TRUMPW_B_]
  SUB   AL,DL
  JNS   @A1_8
  XOR   AL,AL

@A1_8:
  SUB   AH,DL
  JNS   @A1_9
  XOR   AH,AH
                                    { TRUMP(E)=max(TRUMPE-TCASH,0) }
@A1_9:
  MOV   word [TRUMP_D_+2],AX        { TRUMP(W)=max(TRUMPW-TCASH,0) }

  MOV   EAX, dword [NT_B_]          { SET HAND TABLE 0 }
  MOV   dword [NT_H_],EAX
  MOV   EAX, dword [NSUIT_B_]
  MOV   dword [NSUIT_H_],EAX
  MOV   EAX, dword [NSUIT_B_+4]
  MOV   dword [NSUIT_H_+4],EAX
  MOV   EAX, dword [NSUIT_B_+8]
  MOV   dword [NSUIT_H_+8],EAX
  MOV   EAX, dword [NSUIT_B_+12]
  MOV   dword [NSUIT_H_+12],EAX
  CLD                                 { SET DIRECTION FLAG TO INCREMENT MODE. }
  MOV   ESI,offset RNK_B_             { RNK_H(4,4) <- RNK_B(4,4) }
  MOV   EDI,offset RNK_H_
  MOV   ECX,8
  REP   MOVSD
  XOR   ESI,ESI
  XOR   EDI,EDI

  MOV   AL,[TRK_B_]
  MOV   [TRK_H_],AL
  MOV   AL,[LEAD_B_]
  MOV   [LEAD_H_],AL
  MOV   AL,[TSUIT_B_]
  MOV   [TSUIT_H_],AL               { SET TSUIT }
  MOV   [WSIDE_H_],0                { WSIDE=NS }
  MOV   AX, word [TRUMP_D_]         { SET TRUMP. }
  MOV   word [TRUMP_H_],AX
  MOV   AX, word [TRUMP_D_+2]
  MOV   word [TRUMP_H_+2],AX
  MOV   [WSUIT_H_],4                { WSUIT=4 }
  MOV   [DSUIT_H_],4                { DSUIT=4 }
  MOV   dword [MUSTHRUF_H_],0

  CALL  asm_HPLAY

  MOV   EAX, dword [NT_B_]          { SET HAND TABLE 0 }
  MOV   dword [NT_D_],EAX
  MOV   EAX, dword [NSUIT_B_]
  MOV   dword [NSUIT_D_],EAX
  MOV   EAX, dword [NSUIT_B_+4]
  MOV   dword [NSUIT_D_+4],EAX
  MOV   EAX, dword [NSUIT_B_+8]
  MOV   dword [NSUIT_D_+8],EAX
  MOV   EAX, dword [NSUIT_B_+12]
  MOV   dword [NSUIT_D_+12],EAX
  CLD                                 { SET DIRECTION FLAG TO INCREMENT MODE. }
  MOV   ESI,offset RNK_B_             { RNK_D(4,4) <- RNK_B(4,4) }
  MOV   EDI,offset RNK_D_
  MOV   ECX,8
  REP   MOVSD
  XOR   ESI,ESI
  XOR   EDI,EDI

  CALL  asm_DCARD

  MOV   AL,[WSUIT_D_]
  MOV   [WSUIT_C_],AL
  MOV   AL,[DSUIT_D_]
  MOV   [DSUIT_C_],AL

@B2:
  MOV   CX, word [TRUMP_D_]
  MOV   DX, word [TRUMP_D_+2]
  CMP   [TRLOSEA_],0                { TRLOSEA=0 ? }
  JE    @B2_9

 {         ** TRUMP LEAD ** }

  DEC   CL
  JNS   @B2_3
  XOR   CL,CL                       { CL: TRP(N)=max(TRUMP(N)-1,0) }

@B2_3:
  DEC   CH
  JNS   @B2_4
  XOR   CH,CH                       { CH: TRP(S)=max(TRUMP(S)-1,0) }

@B2_4:
  DEC   DL
  JNS   @B2_5
  XOR   DL,DL                       { DL: TRP(E)=max(TRUMP(E)-1,0) }

@B2_5:
  DEC   DH
  JNS   @B2_6
  XOR   DH,DH                       { DH: TRP(W)=max(TRUMP(W)-1,0) }

@B2_6:
  MOV   word [TRP_],CX
  MOV   word [TRP_+2],DX

  INC   [TCASH_C_]                  { TCASH=TCASH+1 }
  MOV   AL,[LCONA_B_]
  XOR   AL,1                        { LCONB=1  IF LCONA=0 }
  MOV   [LCONB_],AL                 { LCONB=0  IF LCONA=1 }
  JMP   @B2_10

@B2_9:
  MOV   word [TRP_],CX
  MOV   word [TRP_+2],DX
  MOV   AL,[LCONA_B_]
  MOV   [LCONB_],AL                 { LCONB=LCONA }


 {         ** EXC(1) ** }

@B2_10:
  MOV   [RUFFN_],0                  { RUFFN=0 }
  MOV   [RUFFS_],0                  { RUFFS=0 }
  MOV   EAX,[OINDEX_B_]
  MOV   [OINDEX_C_],EAX

  MOV   EAX, dword [NT_D_]          { SET HAND TABLE 1 }
  MOV   dword [NT_C_],EAX
  MOV   EAX, dword [NSUIT_D_]
  MOV   dword [NSUIT_C_],EAX
  MOV   EAX, dword [NSUIT_D_+4]
  MOV   dword [NSUIT_C_+4],EAX
  MOV   EAX, dword [NSUIT_D_+8]
  MOV   dword [NSUIT_C_+8],EAX
  MOV   EAX, dword [NSUIT_D_+12]
  MOV   dword [NSUIT_C_+12],EAX
  CLD                                 { SET DIRECTION FLAG TO INCREMENT MODE. }
  MOV   ESI,offset RNK_D_             { RNK_C(4,4) <- RNK_D(4,4) }
  MOV   EDI,offset RNK_C_
  MOV   ECX,8
  REP   MOVSD
  XOR   ESI,ESI
  XOR   EDI,EDI

  CALL  asm_EXC

  XOR   AX,AX
  MOV   EBX,[OINDEX_C_]
  CMP   byte [EBX+8+C_WIN_],$FF     { WIN(2)=-1 ? }
  JE    @B2_12
  CMP   [LCONA_B_],0                { LCONA=0 ? }
  JE    @B2_11
  MOV   AL, byte [EBX+8+C_WINT_]
  JMP   @B2_12

@B2_11:
  MOV   AL, byte [EBX+8+C_LOSET_]   { AL: LST1 }

@B2_12:
  CMP   byte [EBX+16+C_WIN_],$FF    { WIN(3)=-1 ? }
  JE    @B2_14
  CMP   [LCONA_B_],0                { LCONA=0 ? }
  JE    @B2_13
  MOV   AH, byte [EBX+16+C_WINT_]
  JMP   @B2_14

@B2_13:
  MOV   AH, byte [EBX+16+C_LOSET_]  { AH: LST2 }

@B2_14:
  CMP   AL,AH
  JGE   @B2_15
  MOV   AL,AH

@B2_15:
  MOV   [LOSET1_],AL                { LOSET1=max(LST1,LST2) }
  CALL  @CHKTLOSE
  XOR   EBX,EBX


 {         ** NO-LOSE DISCARD (NS) ** }

@C1:
  MOV   AL,[LCONA_B_]
  MOV   [LOSERF_],AL                { LOSERF=LCONA }
  MOV   [DSIDE_],0                  { DSIDE=NS }
  MOV   AL,[TSUIT_B_]
  MOV   [TSUIT_D_],AL               { SET TSUIT }
  MOV   AL,[TRUMPN_B_]              { SET TRUMP }
  MOV   AH,[TRUMPS_B_]
  MOV   word [TRUMP_D_],AX
  MOV   AL,[TRUMPE_B_]
  MOV   AH,[TRUMPW_B_]
  MOV   word [TRUMP_D_+2],AX

  MOV   EAX, dword [NT_B_]          { SET HAND TABLE 0 }
  MOV   dword [NT_H_],EAX
  MOV   EAX, dword [NSUIT_B_]
  MOV   dword [NSUIT_H_],EAX
  MOV   EAX, dword [NSUIT_B_+4]
  MOV   dword [NSUIT_H_+4],EAX
  MOV   EAX, dword [NSUIT_B_+8]
  MOV   dword [NSUIT_H_+8],EAX
  MOV   EAX, dword [NSUIT_B_+12]
  MOV   dword [NSUIT_H_+12],EAX
  CLD                                 { SET DIRECTION FLAG TO INCREMENT MODE. }
  MOV   ESI,offset RNK_B_             { RNK_H(4,4) <- RNK_B(4,4) }
  MOV   EDI,offset RNK_H_
  MOV   ECX,8
  REP   MOVSD
  XOR   ESI,ESI
  XOR   EDI,EDI

  MOV   AL,[TRK_B_]
  MOV   [TRK_H_],AL
  MOV   AL,[LEAD_B_]
  MOV   [LEAD_H_],AL
  MOV   AL,[TSUIT_B_]
  MOV   [TSUIT_H_],AL               { SET TSUIT }
  MOV   [WSIDE_H_],0                { WSIDE=NS }
  MOV   [WSUIT_H_],4                { SET WSUIT }
  MOV   [DSUIT_H_],4                { SET DSUIT }
  MOV   AX, word [TRUMP_D_]         { SET TRUMP }
  MOV   word [TRUMP_H_],AX
  MOV   AX, word [TRUMP_D_+2]
  MOV   word [TRUMP_H_+2],AX
  MOV   dword [MUSTHRUF_H_],0

  CALL  asm_HPLAY

  MOV   EAX, dword [NT_B_]          { SET HAND TABLE 0 }
  MOV   dword [NT_D_],EAX
  MOV   EAX, dword [NSUIT_B_]
  MOV   dword [NSUIT_D_],EAX
  MOV   EAX, dword [NSUIT_B_+4]
  MOV   dword [NSUIT_D_+4],EAX
  MOV   EAX, dword [NSUIT_B_+8]
  MOV   dword [NSUIT_D_+8],EAX
  MOV   EAX, dword [NSUIT_B_+12]
  MOV   dword [NSUIT_D_+12],EAX
  CLD                                 { SET DIRECTION FLAG TO INCREMENT MODE. }
  MOV   ESI,offset RNK_B_             { RNK_D(4,4) <- RNK_B(4,4) }
  MOV   EDI,offset RNK_D_
  MOV   ECX,8
  REP   MOVSD
  XOR   ESI,ESI
  XOR   EDI,EDI

  CALL  asm_DCARD

  MOV   AL,[WSUIT_D_]
  MOV   AH,[DSUIT_D_]
  MOV   [WSUIT_C_],AL
  MOV   [DSUIT_C_],AH
  CMP   AX,$404                     { NO DISCARD ? }
  JE    @C1_0

 {         ** NO-LOSE RUFF (NS)  MAXIMUM RUFF ** }

  MOV   EAX, dword [NT_D_]          { SET HAND TABLE 0 }
  MOV   dword [NT_H_],EAX
  MOV   EAX, dword [NSUIT_D_]
  MOV   dword [NSUIT_H_],EAX
  MOV   EAX, dword [NSUIT_D_+4]
  MOV   dword [NSUIT_H_+4],EAX
  MOV   EAX, dword [NSUIT_D_+8]
  MOV   dword [NSUIT_H_+8],EAX
  MOV   EAX, dword [NSUIT_D_+12]
  MOV   dword [NSUIT_H_+12],EAX
  CLD                                 { SET DIRECTION FLAG TO INCREMENT MODE. }
  MOV   ESI,offset RNK_D_             { RNK_H(4,4) <- RNK_D(4,4) }
  MOV   EDI,offset RNK_H_
  MOV   ECX,8
  REP   MOVSD
  XOR   ESI,ESI
  XOR   EDI,EDI

  MOV   AL,[TRK_B_]
  MOV   [TRK_H_],AL
  MOV   AL,[LEAD_B_]
  MOV   [LEAD_H_],AL
  MOV   AL,[TSUIT_B_]
  MOV   [TSUIT_H_],AL               { SET TSUIT }
  MOV   [WSIDE_H_],0                { WSIDE=NS }
  MOV   AL,[WSUIT_D_]
  MOV   [WSUIT_H_],AL
  MOV   AL,[DSUIT_D_]
  MOV   [DSUIT_H_],AL
  MOV   AX, word [TRUMP_D_]         { SET TRUMP }
  MOV   word [TRUMP_H_],AX
  MOV   AX, word [TRUMP_D_+2]
  MOV   word [TRUMP_H_+2],AX
  MOV   dword [MUSTHRUF_H_],0

  CALL  asm_HPLAY

@C1_0:
  MOV   AL,[TCASH_H_]               { SAVE TCASH.H }
  MOV   [TCSAVE_B_],AL
  MOV   DX, word [W0T_H_]
  MOV   [RUFFN_],DL                 { DL: RUFFN=W0T(N) }
  MOV   [RUFFS_],DH                 { DH: RUFFS=W0T(S) }
  MOV   AX,DX
  SUB   AL,[HRNT_]
  MOV   byte [LOWRUF_],AL           { LOWRUF(N)=RUFFN-HRNT }
  SUB   AH,[HRST_]
  MOV   byte [LOWRUF_+1],AH         { LOWRUF(S)=RUFFS-HRST }
  MOV   AL,[HRNT_]
  MOV   byte [MUSTHRUF_],AL         { MUSTHRUF(N)=HRNT }
  MOV   AL,[HRST_]
  MOV   byte [MUSTHRUF_+1],AL       { MUSTHRUF(S)=HRST }

  MOV   AL,[TRUMPN_B_]
  MOV   AH,[TRUMPS_B_]
  SUB   AX,DX
  CMP   AL,AH
  JG    @C1_2
  MOV   AL,AH                       { AL: NSRMAX=max(TRUMPN-RUFFN, }
 {                                                 TRUMPS-RUFFS) }
@C1_2:
  CMP   AL,[EWTMAX_B_]              { NSRMAX>EWTMAX ? }
  JLE   @C1_3
  JMP   @D1

 {         ** EXC(2) ** }

@C1_3:
  MOV   AL,[TRUMPN_B_]              { SET TRP }
  MOV   AH,[TRUMPS_B_]
  SUB   AX,DX
  MOV   word [TRP_],AX
  MOV   AL,[TRUMPE_B_]
  MOV   AH,[TRUMPW_B_]
  MOV   word [TRP_+2],AX
  MOV   [TCASH_C_],0                { TCASH=0 }
  MOV   AL,[LCONA_B_]
  MOV   [LCONB_],AL                 { LCONB=LCONA }
  MOV   EAX,[OINDEX_B_]
  ADD   EAX,$18
  MOV   [OINDEX_C_],EAX

  MOV   EAX, dword [NT_D_]          { SET HAND TABLE 1 }
  MOV   dword [NT_C_],EAX
  MOV   EAX, dword [NSUIT_D_]
  MOV   dword [NSUIT_C_],EAX
  MOV   EAX, dword [NSUIT_D_+4]
  MOV   dword [NSUIT_C_+4],EAX
  MOV   EAX, dword [NSUIT_D_+8]
  MOV   dword [NSUIT_C_+8],EAX
  MOV   EAX, dword [NSUIT_D_+12]
  MOV   dword [NSUIT_C_+12],EAX
  CLD                                 { SET DIRECTION FLAG TO INCREMENT MODE. }
  MOV   ESI,offset RNK_D_             { RNK_C(4,4) <- RNK_D(4,4) }
  MOV   EDI,offset RNK_C_
  MOV   ECX,8
  REP   MOVSD
  XOR   ESI,ESI
  XOR   EDI,EDI

  CALL  asm_EXC

  MOV   EBX,[OINDEX_C_]
  CALL  @CHKTLOSE

@C2:
  CMP   byte [EBX+8+C_WIN_],$FF     { WIN(5)=-1 ? }
  JE    @C2_0_2
  CMP   [LCONA_B_],0                { LCONA=0 ? }
  JE    @C2_0_1
  MOV   AL, byte [EBX+8+C_WINT_]
  JMP   @C2_0_2

@C2_0_1:
  MOV   AL, byte [EBX+8+C_LOSET_]   { AL: LST1 }

@C2_0_2:
  CMP   byte [EBX+16+C_WIN_],$FF    { WIN(6)=-1 ? }
  JE    @C2_0_4
  CMP   [LCONA_B_],0                { LCONA=0 ? }
  JE    @C2_0_3
  MOV   AH, byte [EBX+16+C_WINT_]
  JMP   @C2_0_4

@C2_0_3:
  MOV   AL, byte [EBX+16+C_LOSET_]  { AH: LST2 }

@C2_0_4:
  CMP   AL,AH
  JGE   @C2_0_5
  MOV   AL,AH

@C2_0_5:
  MOV   [LOSET2_],AL                { LOSET2=max(LST1,LST2) }
  MOV   AL,[NSTMAX_B_]
  CMP   AL,[EWTMAX_B_]              { NSTMAX>=EWTMAX ? }
  JGE   @C2_1
  MOV   AL,[LOSET1_]
  CMP   AL,[LOSET2_]                { LOSET1>LOSET2 ? }
  JG    @C2_0_6
  XOR   EBX,EBX
  RET

@C2_0_6:
  MOV   EBX,[OINDEX_B_]
  MOV   byte [EBX+C_WIN_],$FF       { WIN(1)=-1 }
  MOV   byte [EBX+8+C_WIN_],$FF     { WIN(2)=-1 }
  MOV   byte [EBX+16+C_WIN_],$FF    { WIN(3)=-1 }
  XOR   EBX,EBX
  RET

 {         ** NO-LOSE RUFF (NS)  KEEP TRUMP CONTROL ** }

@C2_1:
  XOR   EBX,EBX
  MOV   AL,[TRUMPN_B_]
  MOV   AH,[TRUMPS_B_]
  CMP   AL,AH                       { TRUMPN>TRUMPS ? }
  JG    @C2_6
  JL    @C2_4

  MOV   BL,[RUFFN_]
  MOV   BH,[RUFFS_]
  CMP   BL,BH                       { RUFFN<RUFFS ? }
  JL    @C2_6
  JG    @C2_4
  XOR   BX,BX
  MOV   BL,[TSUIT_B_]
  SHL   BX,3
  TEST  word [EBX+RNK_B_],1         { NORTH HAS A ? }
  JNZ   @C2_6
  TEST  word [EBX+RNK_B_+2],1       { SOUTH HAS A ? }
  JNZ   @C2_4
  TEST  word [EBX+RNK_B_],2         { NORTH HAS K ? }
  JNZ   @C2_6

@C2_4:
  SUB   AH,[EWTMAX_B_]
  MOV   [RUFFS_],AH                 { RUFFS=TRUMPS-EWTMAX }
  SUB   AH, byte [LOWRUF_+1]
  JNS   @C2_5
  XOR   AH,AH

@C2_5:
  MOV   byte [MUSTHRUF_+1],AH       { MUSTHRUF(S)=max(0, RUFFS-LOWRUF(S)) }
  JMP   @C3

@C2_6:
  SUB   AL,[EWTMAX_B_]
  MOV   [RUFFN_],AL                 { RUFFN=TRUMPN-EWTMAX }
  SUB   AL, byte [LOWRUF_]
  JNS   @C2_7
  XOR   AL,AL

@C2_7:
  MOV   byte [MUSTHRUF_],AL         { MUSTHRUF(N)=max(0, RUFFN-LOWRUF(N)) }

 {         ** TRUMP CASH (NS) ** }

@C3:
  MOV   AL,[EWTMAX_B_]
  MOV   AH,[TCSAVE_B_]
  INC   AH
  CMP   AL,AH
  JL    @C3_1
  MOV   AL,AH                       { AL: TCASH=min(EWTMAX,TCASH+1) }

 {         ** EXC(3) ** }

@C3_1:
  MOV   [TCASH_C_],AL
  MOV   BL,[TRUMPN_B_]
  MOV   BH,[TRUMPS_B_]
  SUB   BL,[RUFFN_]
  SUB   BH,[RUFFS_]
  SUB   BL,AL
  JNS   @C3_2
  XOR   BL,BL

@C3_2:
  SUB   BH,AL
  JNS   @C3_3
  XOR   BH,BH
 {                                  TRP(N)=max(TRUMPN-RUFFN-TCASH,0) }
@C3_3:
  MOV   word [TRP_],BX              { TRP(S)=max(TRUMPS-RUFFS-TCASH,0) }
  MOV   BL,[TRUMPE_B_]
  MOV   BH,[TRUMPW_B_]
  SUB   BL,AL
  JNS   @C3_4
  XOR   BL,BL

@C3_4:
  SUB   BH,AL
  JNS   @C3_5
  XOR   BH,BH
 {                                  TRP(E)=max(TRUMPE-TCASH,0) }
@C3_5:
  MOV   word [TRP_+2],BX            { TRP(W)=max(TRUMPW-TCASH,0) }
  CMP   AL,[TCSAVE_B_]              { TCASH>TCASH.H ? }
  JG    @C3_6
  MOV   AL,[LCONA_B_]
  MOV   [LCONB_],AL                 { LCONB=LCONA }
  JMP   @C4

@C3_6:
  MOV   AL,[LCONA_B_]
  XOR   AL,1                        { LCONB=1  IF LCONA=0 }
  MOV   [LCONB_],AL                 { LCONB=0  IF LCONA=1 }

@C4:
  CMP   [RUFFN_],0                  { RUFFN=0 & RUFFS=0 ? }
  JNE   @C4_0
  CMP   [RUFFS_],0
  JNE   @C4_0
  JMP   @C4_1

@C4_0:
  MOV   EAX,[OINDEX_B_]
  ADD   EAX,$30
  MOV   [OINDEX_C_],EAX

  MOV   EAX, dword [NT_D_]          { SET HAND TABLE 1 }
  MOV   dword [NT_C_],EAX
  MOV   EAX, dword [NSUIT_D_]
  MOV   dword [NSUIT_C_],EAX
  MOV   EAX, dword [NSUIT_D_+4]
  MOV   dword [NSUIT_C_+4],EAX
  MOV   EAX, dword [NSUIT_D_+8]
  MOV   dword [NSUIT_C_+8],EAX
  MOV   EAX, dword [NSUIT_D_+12]
  MOV   dword [NSUIT_C_+12],EAX
  CLD                                 { SET DIRECTION FLAG TO INCREMENT MODE. }
  MOV   ESI,offset RNK_D_             { RNK_C(4,4) <- RNK_D(4,4) }
  MOV   EDI,offset RNK_C_
  MOV   ECX,8
  REP   MOVSD
  XOR   ESI,ESI
  XOR   EDI,EDI

  CALL  asm_EXC

  MOV   EBX,[OINDEX_C_]
  CALL  @CHKTLOSE
  XOR   EBX,EBX

@C4_1:
  RET

 {         ** CHECK EFFECTIVE RUFF ** }

@D1:
  MOV   AL,[RUFFN_]
  MOV   AH,[RUFFS_]
  MOV   BL,[TRUMPN_B_]
  MOV   BH,[TRUMPS_B_]
  SUB   BL,[EWTMAX_B_]
  JG    @D1_0
  XOR   BL,BL

@D1_0:
  CMP   AL,BL                       { RUFFN>max(TRUMPN-EWTMAX,0) }
  JLE   @D1_1
  MOV   byte [MUSTHRUF_+1],0        { MUSTHRUF(S)=0 }
  MOV   byte [LOWRUF_+1],0          { LOWRUF(S)=0 }
  MOV   [RUFFS_],0                  { RUFFS=0 }
  JMP   @C3

@D1_1:
  SUB   BH,[EWTMAX_B_]
  JG    @D1_2
  XOR   BH,BH

@D1_2:
  CMP   AH,BH                       { RUFFS>max(TRUMPS-EWTMAX,0) }
  JLE   @D1_3
  MOV   byte [MUSTHRUF_],0          { MUSTHRUF(N)=0 }
  MOV   byte [LOWRUF_],0            { LOWRUF(N)=0 }
  MOV   [RUFFN_],0                  { RUFFN=0 }
  JMP   @C3

@D1_3:
  RET

 {*******< CHKTLOSE >************************************************* }

 { ADD TRUMP LOSER IF LOSET=0 }

 {INPUT:   LCONA }
 {         EBX: TOP ADDRESS }

 {******************************************************************** }

@CHKTLOSE:
  MOV   AL,[LEAD_C_]
  MOV   AH,[LEAD_A_]
  SHR   AL,1
  SHR   AH,1
  CMP   AL,AH
  JE    @CH_5
                                    { / SIDE HAS BEEN CHANGED / }
  CMP   [DECLS_],2                  { EW IS DECLARER ? }
  JL    @CH_RET
  JMP   @CH_6
                                    { / SIDE HAS NOT BEEN CHANGED / }
@CH_5:
  CMP   [DECLS_],2                  { EW IS DECLARER ? }
  JGE   @CH_RET

@CH_6:
  CMP   [TRLOSEA_],0                { TRLOSEA=0 ? }
  JNE   @CH_16
  JMP   @CH_RET

@CH_16:
  CMP   byte [EBX+C_WIN_],$FF       { WIN(7)=-1 ? }
  JE    @CH_18
  MOV   AL, byte [EBX+C_WIN_]
  ADD   AL, byte [EBX+C_LOSE_]
  CMP   AL,[TRK_B_]                 { WIN+LOSE<TRK ? }
  JGE   @CH_18
  CMP   [LCONA_B_],0                { LCONA=0 ? }
  JE    @CH_17
  CMP   byte [EBX+C_WINT_],0        { WINT(7)=0 ? }
  JNE   @CH_18
  INC   byte [EBX+C_WIN_]
  INC   byte [EBX+C_WIN0_]
  INC   byte [EBX+C_WINT_]
  JMP   @CH_18

@CH_17:
  CMP   byte [EBX+C_LOSET_],0       { LOSET(7)=0 ? }
  JNE   @CH_18
  INC   byte [EBX+C_LOSE_]
  INC   byte [EBX+C_LOSE0_]
  INC   byte [EBX+C_LOSET_]

@CH_18:
  CMP   byte [EBX+8+C_WIN_],$FF     { WIN(8)=-1 ? }
  JE    @CH_20
  MOV   AL, byte [EBX+8+C_WIN_]
  ADD   AL, byte [EBX+8+C_LOSE_]
  CMP   AL,[TRK_B_]                 { WIN+LOSE<TRK ? }
  JGE   @CH_20
  CMP   [LCONA_B_],0                { LCONA=0 ? }
  JE    @CH_19
  CMP   byte [EBX+8+C_WINT_],0      { WINT(8)=0 ? }
  JNE   @CH_20
  INC   byte [EBX+8+C_WIN_]
  INC   byte [EBX+8+C_WIN0_]
  INC   byte [EBX+8+C_WINT_]
  JMP   @CH_20

@CH_19:
  CMP   byte [EBX+8+C_LOSET_],0     { LOSET(8)=0 ? }
  JNE   @CH_20
  INC   byte [EBX+8+C_LOSE_]
  INC   byte [EBX+8+C_LOSE0_]
  INC   byte [EBX+8+C_LOSET_]

@CH_20:
  CMP   byte [EBX+16+C_WIN_],$FF    { WIN(9)=-1 ? }
  JE    @CH_RET
  MOV   AL, byte [EBX+16+C_WIN_]
  ADD   AL, byte [EBX+16+C_LOSE_]
  CMP   AL,[TRK_B_]                 { WIN+LOSE<TRK ? }
  JGE   @CH_RET
  CMP   [LCONA_B_],0                { LCONA=0 ? }
  JE    @CH_21
  CMP   byte [EBX+16+C_WINT_],0     { WINT(9)=0 ? }
  JNE   @CH_RET
  INC   byte [EBX+16+C_WIN_]
  INC   byte [EBX+16+C_WIN0_]
  INC   byte [EBX+16+C_WINT_]
  JMP   @CH_RET

@CH_21:
  CMP   byte [EBX+16+C_LOSET_],0    { LOSET(9)=0 ? }
  JNE   @CH_RET
  INC   byte [EBX+16+C_LOSE_]
  INC   byte [EBX+16+C_LOSE0_]
  INC   byte [EBX+16+C_LOSET_]

@CH_RET:
  RET

 end;
end;
