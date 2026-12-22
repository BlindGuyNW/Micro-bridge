procedure asm_EXC;

{***********************************************************************

  FUNCTION:  EW SIDE TRUMP HANDLING.

  INPUT:  NT_C_T01[0..3]           --- HAND TABLE FOR EXC 
          NSUIT_C_T01[0..3,0..3]
          RNK_C_T01[0..3,0..3] (word)
          TRK_C_T01
          LEAD_C_T01
          TSUIT_C_T01

          TCASH_C_T01              --- CASHED TRUMP TRICKS
          TRP_T01[0..3]            --- THE REST OF THE TRUMPS
          LCONA_C_T01              --- 1-LOSE RUFF BY LEAD SIDE.  0=NO, 1=YES

          LCONB_T01                --- NUMBER OF CONTROLS LOSED BY LEAD SIDE
          RUFFN_T01                --- NUMBER OF THE RUFF BY NORTH
          RUFFS_T01                --- NUMBER OF THE RUFF BY SOUTH 
          WSUIT_C_T01              --- WINNER SUIT NO. FOR NO-LOSE DISCARD 
                                    4=NO DISCARD                        
          DSUIT_C_T01              --- DISCARDED SUIT NO, 4=NO DISCARD     
          OINDEX_C_T01             --- TOP ADDRESS OF WIN-LOSE TABLE (1)
          TRUMPN_B_T01
          TRUMPS_B_T01

          MUSTHRUF_T01[0..3]       --- HAVE TO RUFF BY HIGH CARD
                                    NS IS SET IN EXB, EW IS SET IN EXC

  OUTPUT: WIN-LOSE TABLE (1) = WIN(1),  WIN0(1),  WINT(1),  WINE(1),
                               LOSE(1), LOSE0(1), LOSET(1), LOSEE(1)
          WIN-LOSE TABLE (2)
          WIN-LOSE TABLE (3)

 *********************************************************************** }
begin
 asm

 {         **** INITIALIZE **** }

  MOV   AX, word [TRP_T01]
  MOV   [TRUMPN_C_T01],AL              { TRUMPN=TRP(N) }
  MOV   [TRUMPS_C_T01],AH              { TRUMPS=TRP(S) }
  MOV   AX, word [TRP_T01+2]
  MOV   [TRUMPE_C_T01],AL              { TRUMPE=TRP(E) }
  MOV   [TRUMPW_C_T01],AH              { TRUMPW=TRP(W) }
  MOV   AL,[WSUIT_C_T01]
  MOV   [WSUIT1_T01],AL                { WSUIT1=WSUIT }
  MOV   AL,[DSUIT_C_T01]
  MOV   [DSUIT1_T01],AL                { DSUIT1=DSUIT }
  MOV   AL,[TRK_C_T01]
  MOV   [TRK_E_T01],AL
  MOV   AL,[LEAD_C_T01]
  MOV   [LEAD_E_T01],AL
  MOV   AL,[TSUIT_C_T01]               { SET TSUIT FOR EXPECT. }
  MOV   [TSUIT_E_T01],AL

  MOV   word [MUSTHRUF_T01+2],0        { MUSTHRUF(E)=0, MUSTHRUF(W)=0 }
  MOV   word [LOWRUF_T01+2],0          { LOWRUF(E)=0,   LOWRUF(W)=0   }

  MOV   AL,[TRUMPN_C_T01]
  MOV   AH,[TRUMPS_C_T01]
  CMP   AL,AH
  JG    @A1_1
  MOV   AL,AH

@A1_1:
  MOV   [NSTMAX_C_T01],AL              { NSTMAX=max(TRUMPN,TRUMPS) }
  MOV   AL,[TRUMPE_C_T01]
  MOV   AH,[TRUMPW_C_T01]
  CMP   AL,AH
  JG    @A1_2
  MOV   AL,AH

@A1_2:
  MOV   [EWTMAX_C_T01],AL              { EWTMAX=max(TRUMPE,TRUMPW) }

  CMP   [EWTMAX_C_T01],0               { EWTMAX>0 ? }
  JG    @A1_3
  MOV   [WSUIT2_T01],4                 { WSUIT2=4 }
  MOV   [DSUIT2_T01],4                 { DSUIT2=4 }
  JMP   @A3

 {         ** INITIAL HPLAY ** }

@A1_3:

  MOV   EAX, dword [NT_C_T01]          { SET HAND TABLE 0 }
  MOV   dword [NT_H_T01],EAX
  MOV   EAX, dword [NSUIT_C_T01]
  MOV   dword [NSUIT_H_T01],EAX
  MOV   EAX, dword [NSUIT_C_T01+4]
  MOV   dword [NSUIT_H_T01+4],EAX
  MOV   EAX, dword [NSUIT_C_T01+8]
  MOV   dword [NSUIT_H_T01+8],EAX
  MOV   EAX, dword [NSUIT_C_T01+12]
  MOV   dword [NSUIT_H_T01+12],EAX
  CLD                                 { SET DIRECTION FLAG TO INCREMENT MODE. }
  MOV   ESI,offset RNK_C_T01             { RNK_H(4,4) <- RNK_C(4,4) }
  MOV   EDI,offset RNK_H_T01
  MOV   ECX,8
  REP   MOVSD
  XOR   ESI,ESI
  XOR   EDI,EDI

  MOV   AL,[TRK_C_T01]
  MOV   [TRK_H_T01],AL
  MOV   AL,[LEAD_C_T01]
  MOV   [LEAD_H_T01],AL
  MOV   AL,[TSUIT_C_T01]
  MOV   [TSUIT_H_T01],AL               { SET TSUIT }
  MOV   [WSIDE_H_T01],1                { WSIDE=EW }

  MOV   AL,[TRUMPN_C_T01]
  ADD   AL,[RUFFN_T01]
  MOV   AH,[TRUMPS_C_T01]
  ADD   AH,[RUFFS_T01]                 { TRUMP(N)=TRUMPN+RUFFN }
  MOV   word [TRUMP_H_T01],AX          { TRUMP(S)=TRUMPS+RUFFS }

  MOV   AL,[TRUMPE_C_T01]
  MOV   AH,[TRUMPW_C_T01]
  MOV   word [TRUMP_H_T01+2],AX        { TRUMP(E)=TRUMPE, TRUMP(W)=TRUMPW }
  MOV   [WSUIT_H_T01],4                { WSUIT=4 }
  MOV   [DSUIT_H_T01],4                { DSUIT=4 }
  MOV   EAX, dword [MUSTHRUF_T01]
  MOV   dword [MUSTHRUF_H_T01],EAX

  CALL  asm_HPLAY

  MOV   AL,[TRLOSE_T01]
  MOV   [TRLOSEB_T01],AL               { TRLOSEB=TRLOSE }

  CMP   [NSTMAX_C_T01],0               { NSTMAX>0 ? }
  JE    @A1_4
  JMP   @B1

 {         ** NO-LOSE DISCARD (EW) ** }

@A1_4:
  MOV   EAX, dword [NT_C_T01]          { SET HAND TABLE 0 }
  MOV   dword [NT_D_T01],EAX
  MOV   EAX, dword [NSUIT_C_T01]
  MOV   dword [NSUIT_D_T01],EAX
  MOV   EAX, dword [NSUIT_C_T01+4]
  MOV   dword [NSUIT_D_T01+4],EAX
  MOV   EAX, dword [NSUIT_C_T01+8]
  MOV   dword [NSUIT_D_T01+8],EAX
  MOV   EAX, dword [NSUIT_C_T01+12]
  MOV   dword [NSUIT_D_T01+12],EAX
  CLD                                 { SET DIRECTION FLAG TO INCREMENT MODE. }
  MOV   ESI,offset RNK_C_T01             { RNK_H(4,4) <- RNK_E(4,4) }
  MOV   EDI,offset RNK_D_T01
  MOV   ECX,8
  REP   MOVSD
  XOR   ESI,ESI
  XOR   EDI,EDI

  MOV   AL,[LCONA_C_T01]               { LOSERF=1  IF LCONA=0 }
  XOR   AL,1                        { LOSERF=0  IF LCONA=1 }
  MOV   [LOSERF_T01],AL
  MOV   [DSIDE_T01],1                  { DSIDE=EW }
  MOV   AL,[TSUIT_C_T01]
  MOV   [TSUIT_D_T01],AL               { SET TSUIT }
  MOV   AL,[TRUMPN_C_T01]              { SET TRUMP }
  MOV   AH,[TRUMPS_C_T01]
  MOV   word [TRUMP_D_T01],AX
  MOV   AL,[TRUMPE_C_T01]
  MOV   AH,[TRUMPW_C_T01]
  MOV   word [TRUMP_D_T01+2],AX
  CALL  asm_DCARD

  MOV   AL,[WSUIT_D_T01]
  MOV   [WSUIT2_T01],AL                { WSUIT2=WSUIT }
  MOV   AL,[DSUIT_D_T01]
  MOV   [DSUIT2_T01],AL                { DSUIT2=DSUIT }

 {         ** EXPECT(1) ** }

@A2:
  MOV   AL,[RUFFN_T01]
  MOV   AH,[RUFFS_T01]
  MOV   word [TRUMP1_T01],AX           { TRUMP1(N)=TRUMP2(N)=RUFFN }
  MOV   word [TRUMP2_T01],AX           { TRUMP1(S)=TRUMP2(S)=RUFFS }
  MOV   AL,[TRUMPE_C_T01]
  MOV   AH,[TRUMPW_C_T01]
  MOV   word [TRUMP1_T01+2],AX         { TRUMP1(E)=TRUMP2(E)=TRUMPE }
  MOV   word [TRUMP2_T01+2],AX         { TRUMP1(W)=TRUMP2(W)=TRUMPW }

  MOV   EAX, dword [NT_D_T01]          { SET HAND TABLE 1 }
  MOV   dword [NT_E_T01],EAX
  MOV   EAX, dword [NSUIT_D_T01]
  MOV   dword [NSUIT_E_T01],EAX
  MOV   EAX, dword [NSUIT_D_T01+4]
  MOV   dword [NSUIT_E_T01+4],EAX
  MOV   EAX, dword [NSUIT_D_T01+8]
  MOV   dword [NSUIT_E_T01+8],EAX
  MOV   EAX, dword [NSUIT_D_T01+12]
  MOV   dword [NSUIT_E_T01+12],EAX
  CLD                                 { SET DIRECTION FLAG TO INCREMENT MODE. }
  MOV   ESI,offset RNK_D_T01             { RNK_E(4,4) <- RNK_D(4,4) }
  MOV   EDI,offset RNK_E_T01
  MOV   ECX,8
  REP   MOVSD
  XOR   ESI,ESI
  XOR   EDI,EDI
  MOV   AL,[LCONB_T01]
  MOV   [LCON_T01],AL                  { LCON=LCONB }

  CALL  asm_EXPECT                  { SET OUTPUT TABLE(1) IF LCONA=0 }
                                    { SET OUTPUT TABLE(2) IF LCONA=1 }
  MOV   EBX,[OINDEX_C_T01]
  CMP   [LCONA_C_T01],1                { LCONA=1 ? }
  JNE   @A2_2
  ADD   BX,8

@A2_2:
  MOV   AL,[WIN_E_T01]
  MOV   AH,[WIN0_E_T01]
  MOV   word [EBX+C_WIN_],AX
  MOV   AL,[WINT_E_T01]
  MOV   AH,[WINE_E_T01]
  MOV   word [EBX+C_WINT_],AX
  MOV   AL,[LOSE_E_T01]
  MOV   AH,[LOSE0_E_T01]
  MOV   word [EBX+C_LOSE_],AX
  MOV   AL,[LOSET_E_T01]
  MOV   AH,[LOSEE_E_T01]
  MOV   word [EBX+C_LOSET_],AX
  XOR   EBX,EBX
  RET

@A3:
  MOV   AL,[TRUMPN_C_T01]
  ADD   AL,[RUFFN_T01]
  MOV   AH,[TRUMPS_C_T01]
  ADD   AH,[RUFFS_T01]
  MOV   word [TRUMP1_T01],AX           { TRUMP1(N)=TRUMP2(N)=TRUMPN+RUFFN }
  MOV   word [TRUMP2_T01],AX           { TRUMP1(S)=TRUMP2(S)=TRUMPS+RUFFS }
  XOR   AX,AX
  MOV   word [TRUMP1_T01+2],AX         { TRUMP1(E)=TRUMP2(E)=0 }
  MOV   word [TRUMP2_T01+2],AX         { TRUMP1(W)=TRUMP2(W)=0 }

  MOV   EAX, dword [NT_C_T01]          { SET HAND TABLE 0 }
  MOV   dword [NT_E_T01],EAX
  MOV   EAX, dword [NSUIT_C_T01]
  MOV   dword [NSUIT_E_T01],EAX
  MOV   EAX, dword [NSUIT_C_T01+4]
  MOV   dword [NSUIT_E_T01+4],EAX
  MOV   EAX, dword [NSUIT_C_T01+8]
  MOV   dword [NSUIT_E_T01+8],EAX
  MOV   EAX, dword [NSUIT_C_T01+12]
  MOV   dword [NSUIT_E_T01+12],EAX
  CLD                                 { SET DIRECTION FLAG TO INCREMENT MODE. }
  MOV   ESI,offset RNK_C_T01             { RNK_E(4,4) <- RNK_C(4,4) }
  MOV   EDI,offset RNK_E_T01
  MOV   ECX,8
  REP   MOVSD
  XOR   ESI,ESI
  XOR   EDI,EDI
  MOV   AL,[LCONB_T01]
  MOV   [LCON_T01],AL                  { LCON=LCONB }

  CALL  asm_EXPECT                  { SET OUTPUT TO TEMP TABLE }

  MOV   AL,[WIN_E_T01]
  MOV   AH,[WIN0_E_T01]
  MOV   word [WL_TEMP_T01+C_WIN_],AX
  MOV   AL,[WINT_E_T01]
  MOV   AH,[WINE_E_T01]
  MOV   word [WL_TEMP_T01+C_WINT_],AX
  MOV   AL,[LOSE_E_T01]
  MOV   AH,[LOSE0_E_T01]
  MOV   word [WL_TEMP_T01+C_LOSE_],AX
  MOV   AL,[LOSET_E_T01]
  MOV   AH,[LOSEE_E_T01]
  MOV   word [WL_TEMP_T01+C_LOSET_],AX

{          ** CHECK ALTERNATIVE PLAY LINE ** }

  CMP   [LCONA_C_T01],0                { LCONA=0 ? }
  JNE   @A5
  MOV   AL,[LCONB_T01]
  CMP   AL,[LCONA_C_T01]               { LCONA<>LCONB ? }
  JE    @A5
  CMP   [TRUMPN_B_T01],0               { TRUMPN.B>0 OR TRUMPS.B>0 ? }
  JG    @A4
  CMP   [TRUMPS_B_T01],0
  JG    @A4
  JMP   @A5
                                    { / DO NOT PLAY LAST TRUMP AND / }
                                    { / FORCE OPPS TO RUFF         / }
@A4:
  MOV   AL, byte [TRUMPN_B_T01]
  SUB   AL,[RUFFN_T01]
  MOV   AH, byte [TRUMPS_B_T01]
  SUB   AH,[RUFFS_T01]
  CMP   AL,AH
  JLE   @A4_1
  XCHG  AL,AH                       {AL=min(TRUMPN.B-RUFFN,TRUMPS.B-RUFFS)}

@A4_1:
  CMP   AL,1                        {AL=<1 ?}
  JG    @A5

  MOV   AL,[TRUMPN_C_T01]              { RESET TRUMP SETTINGS }
  ADD   AL,[RUFFN_T01]
  MOV   AH,[TRUMPS_C_T01]
  ADD   AH,[RUFFS_T01]
  MOV   word [TRUMP1_T01],AX           { TRUMP1(N)=TRUMP2(N)=TRUMPN+RUFFN }
  MOV   word [TRUMP2_T01],AX           { TRUMP1(S)=TRUMP2(S)=TRUMPS+RUFFS }
  XOR   AX,AX
  MOV   word [TRUMP1_T01+2],AX         { TRUMP1(E)=TRUMP2(E)=0 }
  MOV   word [TRUMP2_T01+2],AX         { TRUMP1(W)=TRUMP2(W)=0 }

  MOV   AL,[LCONA_C_T01]
  MOV   [LCON_T01],AL                  { LCON=LCONA }
  MOV   AL,[TRUMPE_B_T01]
  CMP   AL,[TRUMPW_B_T01]              { TRUMPE.B=TRUMPW.B ? }
  JG    @A4_2
  JL    @A4_3
                                    { / TRUMPE.B=TRUMPW.B / }
  MOV   byte [TRUMP1_T01+2],1          { TRUMP1(E)=TRUMP2(E)=1 }
  MOV   byte [TRUMP2_T01+2],1
  MOV   byte [TRUMP1_T01+3],1          { TRUMP1(W)=TRUMP2(W)=1 }
  MOV   byte [TRUMP2_T01+3],1
  JMP   @A4_5

@A4_2:                               { / TRUMPE.B>TRUMPW.B / }
  MOV   byte [TRUMP1_T01+2],1           { TRUMP1(E)=TRUMP2(E)=1 }
  MOV   byte [TRUMP2_T01+2],1
  MOV   AL, byte [TRUMPN_B_T01]
  SUB   AL,[RUFFN_T01]
  CMP   AL,[TRUMPE_B_T01]
  JL    @A4_2_2
  INC   byte [TRUMP2_T01]               { TRUMP2(N)=TRUMP2(N)+1 }
                                     {     IF  TRUMPN.B-RUFFN>=TRUMPE.B }
@A4_2_2:
  MOV   AL, byte [TRUMPS_B_T01]
  SUB   AL,[RUFFS_T01]
  CMP   AL,[TRUMPE_B_T01]
  JL    @A4_5
  INC   byte [TRUMP2_T01+1]             { TRUMP2(S)=TRUMP2(S)+1 }
  JMP   @A4_5                        {     IF  TRUMPS.B-RUFFS>=TRUMPE.B }

@A4_3:                               { / TRUMPE.B<TRUMPW.B / }
  MOV   byte [TRUMP1_T01+3],1           { TRUMP1(W)=TRUMP2(W)=1 }
  MOV   byte [TRUMP2_T01+3],1
  MOV   AL, byte [TRUMPN_B_T01]
  SUB   AL,[RUFFN_T01]
  CMP   AL,[TRUMPW_B_T01]
  JL    @A4_3_2
  INC   byte [TRUMP2_T01]               { TRUMP2(N)=TRUMP2(N)+1 }
                                     {     IF  TRUMPN.B-RUFFN>=TRUMPW.B }
@A4_3_2:
  MOV   AL, byte [TRUMPS_B_T01]
  SUB   AL,[RUFFS_T01]
  CMP   AL,[TRUMPW_B_T01]
  JL    @A4_5
  INC   byte [TRUMP2_T01+1]             { TRUMP2(S)=TRUMP2(S)+1 }
  JMP   @A4_5                        {     IF  TRUMPS.B-RUFFS>=TRUMPE.B }

@A4_5:
  MOV   byte [MUSTHRUF_T01+2],$FF       { MUSTHRUF(E)=-1 }
  CALL  asm_EXPECT
                                     { ADJUST TRUMP LOSER }
  CMP   byte [WL_TEMP_T01+C_LOSET_],0
  JNE   @A4_5_6
  CMP   [LOSET_E_T01],0                 { DECREASE TRUMP LOSER IF    }
  JE    @A4_5_6                      { ALTERNATIVE PLAY LINE HAS  }
  DEC   [LOSE_E_T01]                    { ONE TRUMP LOSER BY RUFF.   }
  DEC   [LOSE0_E_T01]                   { THIS LOSER IS ADDED AT EXB }
  DEC   [LOSET_E_T01]

@A4_5_6:
  MOV   AL, byte [WL_TEMP_T01+C_WIN_]   { COMPARE 2 PLAY LINE AND  }
  CMP   AL,[WIN_E_T01]                  { CHOOSE WIN MAX, LOSE MIN }
  JG    @A5
  JL    @A4_6
  MOV   AL, byte [WL_TEMP_T01+C_LOSE_]
  CMP   AL,[LOSE_E_T01]
  JLE   @A5

@A4_6:                               { CHOOSE ALTERNATIVE PLAY LINE }
  MOV   AL,[WIN_E_T01]
  MOV   AH,[WIN0_E_T01]
  MOV   word [WL_TEMP_T01+C_WIN_],AX
  MOV   AL,[WINT_E_T01]
  MOV   AH,[WINE_E_T01]
  MOV   word [WL_TEMP_T01+C_WINT_],AX
  MOV   AL,[LOSE_E_T01]
  MOV   AH,[LOSE0_E_T01]
  MOV   word [WL_TEMP_T01+C_LOSE_],AX
  MOV   AL,[LOSET_E_T01]
  MOV   AH,[LOSEE_E_T01]
  MOV   word [WL_TEMP_T01+C_LOSET_],AX

@A5:
  MOV   EBX,[OINDEX_C_T01]
  CMP   [LCONA_C_T01],1                { LCONA=1 ? }
  JNE   @A5_2
  ADD   BX,8                        { SET TEMP TABLE TO TABLE(1) IF LCONA=0 }
                                    { SET TEMP TABLE TO TABLE(2) IF LCONA=1 }
@A5_2:
  MOV   AX, word [WL_TEMP_T01+C_WIN_]
  MOV   word [EBX+C_WIN_],AX
  MOV   AX, word [WL_TEMP_T01+C_WINT_]
  MOV   word [EBX+C_WINT_],AX
  MOV   AX, word [WL_TEMP_T01+C_LOSE_]
  MOV   word [EBX+C_LOSE_],AX
  MOV   AX, word [WL_TEMP_T01+C_LOSET_]
  MOV   word [EBX+C_LOSET_],AX
  XOR   EBX,EBX
  RET


 {         **** NS & EW SIDE HAVE TRUMPS **** }

 {         ** NO-LOSE TRUMP CASH (EW) ** }

@B1:
  CMP   [LCONA_C_T01],1                { LCONA=1 ? }
  JNE   @B1_0_1
  JMP   @C1

@B1_0_1:
(*                              === Deleted at 2004-4-19 ===
  MOV   AL,[NSTMAX_C_T01]
  CMP   AL,[EWTMAX_C_T01]              { NSTMAX>EWTMAX ? }
  JLE   @B1_0
  JMP   @C1
*)
@B1_0:
  CMP   [TCASH_C_T01],0                { TCASH=0 ? }
  JNE   @B1_2

  MOV   AL,[NSTMAX_C_T01]
  MOV   AH,[TCASH_H_T01]
  CMP   AL,AH
  JL    @B1_1
  MOV   AL,AH

@B1_1:
  MOV   BL,AL                       { BL: TTCASH=min(NSTMAX,TCASH) }
  JMP   @B1_7

@B1_2:
  CMP   [TCASH_H_T01],0                { TCASH.H=0 ? }
  JE    @B1_4

  MOV   AL,[NSTMAX_C_T01]
  MOV   AH,[TCASH_H_T01]
  DEC   AH
  CMP   AL,AH
  JL    @B1_3
  MOV   AL,AH

@B1_3:
  MOV   BL,AL                       { BL: TTCASH=min(NSTMAX,TCASH.H-1) }
  JMP   @B1_7

@B1_4:
  CMP   [WR1_T01],0                    { WR1=0 ? }
  JE    @B1_6

  MOV   AL,[NSTMAX_C_T01]
  MOV   AH,[WR1_T01]
  DEC   AH
  CMP   AL,AH
  JL    @B1_5
  MOV   AL,AH

@B1_5:
  MOV   BL,AL                       { BL: TTCASH=min(NSTMAX,WR1-1) }
  JMP   @B1_7

@B1_6:
  XOR   BL,BL                       { BL: TTCASH=0 }

@B1_7:
  MOV   CL,[TRUMPN_C_T01]
  MOV   CH,[TRUMPS_C_T01]
  MOV   DL,[TRUMPE_C_T01]
  MOV   DH,[TRUMPW_C_T01]
  SUB   CL,BL
  JNS   @B1_8
  XOR   CL,CL                       { CL: TTN=max(TRUMPN-TTCASH,0) }

@B1_8:
  SUB   CH,BL
  JNS   @B1_9
  XOR   CH,CH                       { CH: TTS=max(TRUMPS-TTCASH,0) }

@B1_9:
  SUB   DL,BL
  JNS   @B1_10
  XOR   DL,DL                       { DL: TTE=max(TRUMPE-TTCASH,0) }

@B1_10:
  SUB   DH,BL
  JNS   @B1_11
  XOR   DH,DH                       { DH: TTW=max(TRUMPW-TTCASH,0) }

 {         ** NO-LOSE DISCARD (EW) ** }

@B1_11:
  MOV   AL,[LCONA_C_T01]               { LOSERF=1  IF LCONA=1 }
  XOR   AL,1                        { LOSERF=0  IF LCONA=0 }
  MOV   [LOSERF_T01],AL
  MOV   [DSIDE_T01],1                  { DSIDE=EW }
  MOV   AL,[TSUIT_C_T01]
  MOV   [TSUIT_D_T01],AL               { SET TSUIT }
  PUSH  CX                          { SAVE CX: TTN, TTS }
  PUSH  DX                          { SAVE DX: TTE, TTW }
  ADD   CL,[RUFFN_T01]                 { SET TRUMP }
  ADD   CH,[RUFFS_T01]
  MOV   word [TRUMP_D_T01],CX
  MOV   word [TRUMP_D_T01+2],DX

  MOV   EAX, dword [NT_C_T01]          { SET HAND TABLE 0 }
  MOV   dword [NT_H_T01],EAX
  MOV   EAX, dword [NSUIT_C_T01]
  MOV   dword [NSUIT_H_T01],EAX
  MOV   EAX, dword [NSUIT_C_T01+4]
  MOV   dword [NSUIT_H_T01+4],EAX
  MOV   EAX, dword [NSUIT_C_T01+8]
  MOV   dword [NSUIT_H_T01+8],EAX
  MOV   EAX, dword [NSUIT_C_T01+12]
  MOV   dword [NSUIT_H_T01+12],EAX
  CLD                                 { SET DIRECTION FLAG TO INCREMENT MODE. }
  MOV   ESI,offset RNK_C_T01             { RNK_H(4,4) <- RNK_C(4,4) }
  MOV   EDI,offset RNK_H_T01
  MOV   ECX,8
  REP   MOVSD
  XOR   ESI,ESI
  XOR   EDI,EDI

  MOV   AL,[TRK_C_T01]
  MOV   [TRK_H_T01],AL
  MOV   AL,[LEAD_C_T01]
  MOV   [LEAD_H_T01],AL
  MOV   AL,[TSUIT_C_T01]
  MOV   [TSUIT_H_T01],AL               { SET TSUIT }
  MOV   [WSIDE_H_T01],1                { WSIDE=EW }
  MOV   AX, word [TRUMP_D_T01]         { SET TRUMP. }
  MOV   word [TRUMP_H_T01],AX
  MOV   AX, word [TRUMP_D_T01+2]
  MOV   word [TRUMP_H_T01+2],AX
  MOV   [WSUIT_H_T01],4                { WSUIT=4 }
  MOV   [WSUIT_H_T01],4                { DSUIT=4 }
  MOV   EAX, dword [MUSTHRUF_T01]
  MOV   dword [MUSTHRUF_H_T01],EAX

  CALL  asm_HPLAY

  MOV   EAX, dword [NT_C_T01]          { SET HAND TABLE 0 }
  MOV   dword [NT_D_T01],EAX
  MOV   EAX, dword [NSUIT_C_T01]
  MOV   dword [NSUIT_D_T01],EAX
  MOV   EAX, dword [NSUIT_C_T01+4]
  MOV   dword [NSUIT_D_T01+4],EAX
  MOV   EAX, dword [NSUIT_C_T01+8]
  MOV   dword [NSUIT_D_T01+8],EAX
  MOV   EAX, dword [NSUIT_C_T01+12]
  MOV   dword [NSUIT_D_T01+12],EAX
  CLD                                 { SET DIRECTION FLAG TO INCREMENT MODE. }
  MOV   ESI,offset RNK_C_T01             { RNK_D(4,4) <- RNK_C(4,4) }
  MOV   EDI,offset RNK_D_T01
  MOV   ECX,8
  REP   MOVSD
  XOR   ESI,ESI
  XOR   EDI,EDI

  CALL  asm_DCARD

  POP   DX                          { RECOVER DX: TTE, TTW }
  POP   CX                          { RECOVER CX: TTN, TTS }
  MOV   AL,[WSUIT_D_T01]
  MOV   [WSUIT2_T01],AL                { WSUIT2=WSUIT }
  MOV   AL,[DSUIT_D_T01]
  MOV   [DSUIT2_T01],AL                { DSUIT2=DSUIT }

@B2:
  MOV   BL,CL
  CMP   BL,CH
  JG    @B2_1
  MOV   BL,CH                       { BL: TNS=max(TTN,TTS) }

@B2_1:
  MOV   BH,DL
  CMP   BH,DH
  JG    @B2_2
  MOV   BH,DH                       { BH: TEW=max(TTE,TTW) }

@B2_2:
  AND   BL,BL                       { TNS=0 ? }
  JE    @B2_9
  AND   BH,BH                       { TEW=0 ? }
  JE    @B2_9

 {         ** TRUMP LEAD ** }

  DEC   BL
  JNS   @B2_2_1
  XOR   BL,BL                       { BL: TNS=max(TNS-1,0) }

@B2_2_1:
  DEC   BH
  JNS   @B2_2_2
  XOR   BH,BH                       { BH: TEW=max(TEW-1,0) }

@B2_2_2:
  DEC   CL
  JNS   @B2_3
  XOR   CL,CL                       { CL: TTN=max(TTN-1,0) }

@B2_3:
  DEC   CH
  JNS   @B2_4
  XOR   CH,CH                       { CH: TTS=max(TTS-1,0) }

@B2_4:
  DEC   DL
  JNS   @B2_5
  XOR   DL,DL                       { DL: TTE=max(TTE-1,0) }

@B2_5:
  DEC   DH
  JNS   @B2_6
  XOR   DH,DH                       { DH: TTW=max(TTW-1,0) }

@B2_6:
  MOV   AL,[LCONA_C_T01]
  MOV   AH,[LCONB_T01]
  AND   AL,AL                       { LCONA=0 ? }
  JZ    @B2_7
  INC   AH
  JMP   @B2_8

@B2_7:
  DEC   AH

@B2_8:
  MOV   [LCON_T01],AH                  { LCON=LCONB+1  IF LCONA=1 }
 {                                  LCON=LCONB-1  IF LCONA=0 }
  JMP   @B2_10

@B2_9:
  MOV   AL,[LCONB_T01]
  MOV   [LCON_T01],AL                  { LCON=LCONB }

 {         ** EXPECT(1) ** }

@B2_10:
  MOV   AX,CX
  SUB   AL,BH
  JNS   @B2_11
  XOR   AL,AL

@B2_11:
  SUB   AH,BH
  JNS   @B2_12
  XOR   AH,AH

@B2_12:
  ADD   AL,[RUFFN_T01]
  ADD   AH,[RUFFS_T01]                 { TRUMP1(N)=max(TTN-TEW,0)+RUFFN }
  MOV   word [TRUMP1_T01],AX           { TRUMP1(S)=max(TTS-TEW,0)+RUFFS }
  MOV   AL,[TRUMPE_C_T01]
  MOV   AH,[TRUMPW_C_T01]              { TRUMP1(E)=TRUMPE }
  MOV   word [TRUMP1_T01+2],AX         { TRUMP1(W)=TRUMPW }
  ADD   CL,[RUFFN_T01]
  ADD   CH,[RUFFS_T01]                 { TRUMP2(N)=TTN+RUFFN }
  MOV   word [TRUMP2_T01],CX           { TRUMP2(S)=TTS+RUFFS }
  SUB   DL,BL
  JNS   @B2_13
  XOR   DL,DL

@B2_13:
  SUB   DH,BL
  JNS   @B2_14
  XOR   DH,DH

@B2_14:
  MOV   word [TRUMP2_T01+2],DX         { TRUMP2(E)=max(TTE-TNS,0) }
                                    { TRUMP2(W)=max(TTW-TNS,0) }

  MOV   EAX, dword [NT_D_T01]          { SET HAND TABLE 1 }
  MOV   dword [NT_E_T01],EAX
  MOV   EAX, dword [NSUIT_D_T01]
  MOV   dword [NSUIT_E_T01],EAX
  MOV   EAX, dword [NSUIT_D_T01+4]
  MOV   dword [NSUIT_E_T01+4],EAX
  MOV   EAX, dword [NSUIT_D_T01+8]
  MOV   dword [NSUIT_E_T01+8],EAX
  MOV   EAX, dword [NSUIT_D_T01+12]
  MOV   dword [NSUIT_E_T01+12],EAX
  CLD                                 { SET DIRECTION FLAG TO INCREMENT MODE. }
  MOV   ESI,offset RNK_D_T01             { RNK_E(4,4) <- RNK_D(4,4) }
  MOV   EDI,offset RNK_E_T01
  MOV   ECX,8
  REP   MOVSD
  XOR   ESI,ESI
  XOR   EDI,EDI

  CALL  asm_EXPECT
                                      { SET OUTPUT TABLE(1) }
  MOV   EBX,[OINDEX_C_T01]
  MOV   AL,[WIN_E_T01]
  MOV   AH,[WIN0_E_T01]
  MOV   word [EBX+C_WIN_],AX
  MOV   AL,[WINT_E_T01]
  MOV   AH,[WINE_E_T01]
  MOV   word [EBX+C_WINT_],AX
  MOV   AL,[LOSE_E_T01]
  MOV   AH,[LOSE0_E_T01]
  MOV   word [EBX+C_LOSE_],AX
  MOV   AL,[LOSET_E_T01]
  MOV   AH,[LOSEE_E_T01]
  MOV   word [EBX+C_LOSET_],AX

  CALL  @CHKTLOSE

 {         ** NO-LOSE DISCARD (EW) ** }

@C1:
  XOR   EBX,EBX
  MOV   AL,[LCONA_C_T01]               { LOSERF=1  IF LCONA=0 }
  XOR   AL,1                        { LOSERF=0  IF LCONA=1 }
  MOV   [LOSERF_T01],AL
  MOV   [DSIDE_T01],1                  { DSIDE=EW }
  MOV   AL,[TSUIT_C_T01]
  MOV   [TSUIT_D_T01],AL               { SET TSUIT }
  MOV   AL,[TRUMPN_C_T01]              { SET TRUMP }
  MOV   AH,[TRUMPS_C_T01]
  ADD   AL,[RUFFN_T01]
  ADD   AH,[RUFFS_T01]
  MOV   word [TRUMP_D_T01],AX
  MOV   AL,[TRUMPE_C_T01]
  MOV   AH,[TRUMPW_C_T01]
  MOV   word [TRUMP_D_T01+2],AX

  MOV   EAX, dword [NT_C_T01]          { SET HAND TABLE 0 }
  MOV   dword [NT_H_T01],EAX
  MOV   EAX, dword [NSUIT_C_T01]
  MOV   dword [NSUIT_H_T01],EAX
  MOV   EAX, dword [NSUIT_C_T01+4]
  MOV   dword [NSUIT_H_T01+4],EAX
  MOV   EAX, dword [NSUIT_C_T01+8]
  MOV   dword [NSUIT_H_T01+8],EAX
  MOV   EAX, dword [NSUIT_C_T01+12]
  MOV   dword [NSUIT_H_T01+12],EAX
  CLD                                 { SET DIRECTION FLAG TO INCREMENT MODE. }
  MOV   ESI,offset RNK_C_T01             { RNK_H(4,4) <- RNK_C(4,4) }
  MOV   EDI,offset RNK_H_T01
  MOV   ECX,8
  REP   MOVSD
  XOR   ESI,ESI
  XOR   EDI,EDI

  MOV   AL,[TRK_C_T01]
  MOV   [TRK_H_T01],AL
  MOV   AL,[LEAD_C_T01]
  MOV   [LEAD_H_T01],AL
  MOV   AL,[TSUIT_C_T01]
  MOV   [TSUIT_H_T01],AL               { SET TSUIT }
  MOV   [WSIDE_H_T01],1                { WSIDE=EW }
  MOV   [WSUIT_H_T01],4                { SET WSUIT & DSUIT }
  MOV   [DSUIT_H_T01],4                { SET WSUIT & DSUIT }
  MOV   AX, word [TRUMP_D_T01]         { SET TRUMP }
  MOV   word [TRUMP_H_T01],AX
  MOV   AX, word [TRUMP_D_T01+2]
  MOV   word [TRUMP_H_T01+2],AX
  MOV   EAX, dword [MUSTHRUF_T01]
  MOV   dword [MUSTHRUF_H_T01],EAX

  CALL  asm_HPLAY

  MOV   EAX, dword [NT_C_T01]          { SET HAND TABLE 0 }
  MOV   dword [NT_D_T01],EAX
  MOV   EAX, dword [NSUIT_C_T01]
  MOV   dword [NSUIT_D_T01],EAX
  MOV   EAX, dword [NSUIT_C_T01+4]
  MOV   dword [NSUIT_D_T01+4],EAX
  MOV   EAX, dword [NSUIT_C_T01+8]
  MOV   dword [NSUIT_D_T01+8],EAX
  MOV   EAX, dword [NSUIT_C_T01+12]
  MOV   dword [NSUIT_D_T01+12],EAX
  CLD                                 { SET DIRECTION FLAG TO INCREMENT MODE. }
  MOV   ESI,offset RNK_C_T01             { RNK_D(4,4) <- RNK_C(4,4) }
  MOV   EDI,offset RNK_D_T01
  MOV   ECX,8
  REP   MOVSD
  XOR   ESI,ESI
  XOR   EDI,EDI

  CALL  asm_DCARD

  MOV   AL,[WSUIT_D_T01]
  MOV   [WSUIT2_T01],AL                { WSUIT2=WSUIT }
  MOV   AH,[DSUIT_D_T01]
  MOV   [DSUIT2_T01],AH                { DSUIT2=DSUIT }
  CMP   AX,$404                     { NO DISCARD ? }
  JE    @C1_0

 {         ** NO-LOSE RUFF (EW)  MAXIMUM RUFF ** }

  MOV   EAX, dword [NT_D_T01]          { SET HAND TABLE 1 }
  MOV   dword [NT_H_T01],EAX
  MOV   EAX, dword [NSUIT_D_T01]
  MOV   dword [NSUIT_H_T01],EAX
  MOV   EAX, dword [NSUIT_D_T01+4]
  MOV   dword [NSUIT_H_T01+4],EAX
  MOV   EAX, dword [NSUIT_D_T01+8]
  MOV   dword [NSUIT_H_T01+8],EAX
  MOV   EAX, dword [NSUIT_D_T01+12]
  MOV   dword [NSUIT_H_T01+12],EAX
  CLD                                 { SET DIRECTION FLAG TO INCREMENT MODE. }
  MOV   ESI,offset RNK_D_T01             { RNK_H(4,4) <- RNK_D(4,4) }
  MOV   EDI,offset RNK_H_T01
  MOV   ECX,8
  REP   MOVSD
  XOR   ESI,ESI
  XOR   EDI,EDI

  MOV   AL,[TRK_C_T01]
  MOV   [TRK_H_T01],AL
  MOV   AL,[LEAD_C_T01]
  MOV   [LEAD_H_T01],AL
  MOV   AL,[TSUIT_C_T01]
  MOV   [TSUIT_H_T01],AL               { SET TSUIT }
  MOV   [WSIDE_H_T01],1                { WSIDE=EW }
  MOV   AL,[WSUIT_D_T01]
  MOV   [WSUIT_H_T01],AL
  MOV   AL,[DSUIT_D_T01]
  MOV   [DSUIT_H_T01],AL
  MOV   AX, word [TRUMP_D_T01]         { SET TRUMP }
  MOV   word [TRUMP_H_T01],AX
  MOV   AX, word [TRUMP_D_T01+2]
  MOV   word [TRUMP_H_T01+2],AX
  MOV   EAX, dword [MUSTHRUF_T01]
  MOV   dword [MUSTHRUF_H_T01],EAX

  CALL  asm_HPLAY

@C1_0:
  MOV   AL,[TCASH_H_T01]               { SAVE TCASH, WR1 }
  MOV   [TCSAVE_C_T01],AL
  MOV   AL,[WR1_T01]
  MOV   [WR1SAVE_T01],AL
                                    { DL: RUFFE=W0T(E) }
  MOV   DX, word [W0T_H_T01]           { DH: RUFFW=W0T(W) }
  CMP   [LCONA_C_T01],1                { LCONA=1 ? }
  JNE   @C1_8
  MOV   AX, word [W1T_T01]
  MOV   BX, word [W1T_T01+2]
  CMP   AL,BL
  JG    @C1_1
  MOV   AL,BL

@C1_1:
  CMP   AH,BH
  JG    @C1_2
  MOV   AH,BH

@C1_2:
  MOV   BX, word [W1T_T01+4]
  MOV   CX, word [W1T_T01+6]
  CMP   BL,CL
  JG    @C1_3
  MOV   BL,CL

@C1_3:
  CMP   BH,CH
  JG    @C1_4
  MOV   BH,CH

@C1_4:
  CMP   AL,BL
  JG    @C1_5
  MOV   AL,BL

@C1_5:
  CMP   AH,BH
  JG    @C1_6
  MOV   AH,BH
 {                                  DL: RUFFE+max(W1T(E,I)) }
@C1_6:
  ADD   DX,AX                       { DH: RUFFW+max(W1T(W,I)) }

@C1_8:
  MOV   [RUFFE_T01],DL
  MOV   [RUFFW_T01],DH
  MOV   AX,DX
  SUB   AL,[HRNT_T01]
  MOV   byte [LOWRUF_T01+2],AL         { LOWRUF(E)=RUFFE-HRNT }
  SUB   AH,[HRST_T01]
  MOV   byte [LOWRUF_T01+3],AH         { LOWRUF(W)=RUFFW-HRST }
  MOV   AL,[HRNT_T01]
  MOV   byte [MUSTHRUF_T01+2],AL       { MUSTHRUF(E)=HRNT }
  MOV   AL,[HRST_T01]
  MOV   byte [MUSTHRUF_T01+3],AL       { MUSTHRUF(W)=HRST }

  MOV   AL,[TRUMPE_C_T01]
  MOV   AH,[TRUMPW_C_T01]
  SUB   AX,DX
  CMP   AL,AH
  JG    @C1_9
  MOV   AL,AH                       { AL:TEW=max(TRUMPE-RUFFE,TRUMPW-RUFFW) }

@C1_9:
  CMP   AL,[NSTMAX_C_T01]              { TEW>NSTMAX ? }
  JLE   @C1_10
  JMP   @D1

 {         ** EXPECT(2) ** }

@C1_10:
  MOV   AH,[LCONB_T01]
  MOV   [LCON_T01],AH                  { LCON=LCONB }
  MOV   BL,[TRUMPN_C_T01]
  MOV   BH,[TRUMPS_C_T01]
  SUB   BL,AL
  JNS   @C1_12
  XOR   BL,BL

@C1_12:
  SUB   BH,AL
  JNS   @C1_13
  XOR   BH,BH
                                    { SET TRUMP }
@C1_13:
  MOV   AL,[RUFFN_T01]
  MOV   AH,[RUFFS_T01]
  ADD   AX,BX                       { TRUMP1(N)=max(TRUMPN-TEW,0)+RUFFN }
  MOV   word [TRUMP1_T01],AX           { TRUMP1(S)=max(TRUMPS-TEW,0)+RUFFS }
  MOV   AL,[TRUMPE_C_T01]
  MOV   AH,[TRUMPW_C_T01]
  MOV   word [TRUMP1_T01+2],AX
  MOV   AL,[TRUMPN_B_T01]
  MOV   AH,[TRUMPS_B_T01]
  MOV   word [TRUMP2_T01],AX
  MOV   AL,[RUFFE_T01]
  MOV   AH,[RUFFW_T01]
  MOV   word [TRUMP2_T01+2],AX

  MOV   EAX, dword [NT_D_T01]          { SET HAND TABLE 1 }
  MOV   dword [NT_E_T01],EAX
  MOV   EAX, dword [NSUIT_D_T01]
  MOV   dword [NSUIT_E_T01],EAX
  MOV   EAX, dword [NSUIT_D_T01+4]
  MOV   dword [NSUIT_E_T01+4],EAX
  MOV   EAX, dword [NSUIT_D_T01+8]
  MOV   dword [NSUIT_E_T01+8],EAX
  MOV   EAX, dword [NSUIT_D_T01+12]
  MOV   dword [NSUIT_E_T01+12],EAX
  CLD                                 { SET DIRECTION FLAG TO INCREMENT MODE. }
  MOV   ESI,offset RNK_D_T01             { RNK_E(4,4) <- RNK_D(4,4) }
  MOV   EDI,offset RNK_E_T01
  MOV   ECX,8
  REP   MOVSD
  XOR   ESI,ESI
  XOR   EDI,EDI

  CALL  asm_EXPECT
                                      { SET OUTPUT TABLE(2) }
  MOV   EBX,[OINDEX_C_T01]
  ADD   EBX,8
  MOV   AL,[WIN_E_T01]
  MOV   AH,[WIN0_E_T01]
  MOV   word [EBX+C_WIN_],AX
  MOV   AL,[WINT_E_T01]
  MOV   AH,[WINE_E_T01]
  MOV   word [EBX+C_WINT_],AX
  MOV   AL,[LOSE_E_T01]
  MOV   AH,[LOSE0_E_T01]
  MOV   word [EBX+C_LOSE_],AX
  MOV   AL,[LOSET_E_T01]
  MOV   AH,[LOSEE_E_T01]
  MOV   word [EBX+C_LOSET_],AX

  CALL  @CHKTLOSE
  XOR   EBX,EBX

@C2:
  MOV   AL,[EWTMAX_C_T01]
  CMP   AL,[NSTMAX_C_T01]              { EWTMAX>=NSTMAX ? }
  JGE   @C2_1
  RET

 {         ** NO-LOSE RUFF (EW)  KEEP TRUMP CONTROL ** }

@C2_1:
  MOV   AL,[TRUMPE_C_T01]
  MOV   AH,[TRUMPW_C_T01]
  CMP   AL,AH                       { TRUMPE>TRUMPW ? }
  JG    @C2_6
  JL    @C2_4

  MOV   BL,[RUFFE_T01]
  MOV   BH,[RUFFW_T01]
  CMP   BL,BH                       { RUFFE<RUFFW ? }
  JL    @C2_6
  JG    @C2_4
  XOR   BX,BX
  MOV   BL,[TSUIT_C_T01]
  SHL   BX,3
  TEST  word [EBX+RNK_C_T01+4],1       { EAST HAS A ? }
  JNZ   @C2_6
  TEST  word [EBX+RNK_C_T01+6],1       { WEST HAS A ? }
  JNZ   @C2_4
  TEST  word [EBX+RNK_C_T01+4],2       { EAST HAS K ? }
  JNZ   @C2_6

@C2_4:
  SUB   AH,[NSTMAX_C_T01]
  MOV   [RUFFW_T01],AH                 { RUFFW=TRUMPW-NSTMAX }
  SUB   AH, byte [LOWRUF_T01+3]
  JNS   @C2_5
  XOR   AH,AH

@C2_5:
  MOV   byte [MUSTHRUF_T01+3],AH       { MUSTHRUF(W)=max(0, RUFFW-LOWRUF(W)) }
  JMP   @C3

@C2_6:
  SUB   AL,[NSTMAX_C_T01]
  MOV   [RUFFE_T01],AL                 { RUFFE=TRUMPE-NSTMAX }
  SUB   AL, byte [LOWRUF_T01+2]
  JNS   @C2_7
  XOR   AL,AL

@C2_7:
  MOV   byte [MUSTHRUF_T01+2],AL       { MUSTHRUF(E)=max(0, RUFFE-LOWRUF(E)) }

 {         ** NO-LOSE TRUMP CASH (EW) ** }

@C3:
  CMP   [TCASH_C_T01],0                { TCASH=0 ? }
  JNE   @C3_2

  MOV   AL,[NSTMAX_C_T01]
  MOV   AH,[TCSAVE_C_T01]
  CMP   AL,AH
  JL    @C3_1
  MOV   AL,AH

@C3_1:
  MOV   BL,AL                       { BL: TTCASH=min(NSTMAX,TCASH.H) }
  JMP   @C3_7

@C3_2:
  CMP   [TCSAVE_C_T01],0               { TCASH=0 ? }
  JE    @C3_4

  MOV   AL,[NSTMAX_C_T01]
  MOV   AH,[TCSAVE_C_T01]
  DEC   AH
  CMP   AL,AH
  JL    @C3_3
  MOV   AL,AH

@C3_3:
  MOV   BL,AL                       { BL: TTCASH=min(NSTMAX,TCASH.H-1) }
  JMP   @C3_7

@C3_4:
  CMP   [WR1SAVE_T01],0                { WR1=0 ? }
  JE    @C3_6

  MOV   AL,[NSTMAX_C_T01]
  MOV   AH,[WR1SAVE_T01]
  DEC   AH
  CMP   AL,AH
  JL    @C3_5
  MOV   AL,AH

@C3_5:
  MOV   BL,AL                       { BL: TTCASH=min(NSTMAX,WR1-1) }
  JMP   @C3_7

@C3_6:
  XOR   BL,BL                       { BL: TTCASH=0 }

@C3_7:
  MOV   CL,[TRUMPN_C_T01]
  MOV   CH,[TRUMPS_C_T01]
  MOV   DL,[TRUMPE_C_T01]
  MOV   DH,[TRUMPW_C_T01]
  SUB   CL,BL
  JNS   @C3_8
  XOR   CL,CL                       { CL: TTN=max(TRUMPN-TTCASH,0) }

@C3_8:
  SUB   CH,BL
  JNS   @C3_9
  XOR   CH,CH                       { CH: TTS=max(TRUMPS-TTCASH,0) }

@C3_9:
  SUB   DL,BL
  JNS   @C3_10
  XOR   DL,DL                       { DL: TTE=max(TRUMPE-TTCASH,0) }

@C3_10:
  SUB   DH,BL
  JNS   @C3_11
  XOR   DH,DH                       { DH: TTW=max(TRUMPW-TTCASH,0) }

@C3_11:
  MOV   BL,CL
  CMP   BL,CH
  JG    @C3_12
  MOV   BL,CH                       { BL: TNS=max(TTN,TTS) }

@C3_12:
  MOV   BH,DL
  CMP   BH,DH
  JG    @C3_13
  MOV   BH,DH                       { BH: TEW=max(TTE,TTW) }

@C3_13:
  AND   BL,BL                       { TNS=0 ? }
  JE    @C3_22
  AND   BH,BH                       { TEW=0 ? }
  JE    @C3_22

 {         ** TRUMP LEAD ** }

  DEC   BL
  JNS   @C3_14
  XOR   BL,BL                       { BL: TNS=max(TNS-1,0) }

@C3_14:
  DEC   BH
  JNS   @C3_15
  XOR   BH,BH                       { BH: TEW=max(TEW-1,0) }

@C3_15:
  DEC   CL
  JNS   @C3_16
  XOR   CL,CL                       { CL: TTN=max(TTN-1,0) }

@C3_16:
  DEC   CH
  JNS   @C3_17
  XOR   CH,CH                       { CH: TTS=max(TTS-1,0) }

@C3_17:
  DEC   DL
  JNS   @C3_18
  XOR   DL,DL                       { DL: TTE=max(TTE-1,0) }

@C3_18:
  DEC   DH
  JNS   @C3_19
  XOR   DH,DH                       { DH: TTW=max(TTW-1,0) }

@C3_19:
  MOV   AL,[LCONA_C_T01]
  MOV   AH,[LCONB_T01]
  AND   AL,AL                       { LCONA=0 ? }
  JZ    @C3_20
  INC   AH
  JMP   @C3_21

@C3_20:
  DEC   AH

@C3_21:
  MOV   [LCON_T01],AH                  { LCON=LCONB+1  IF LCONA=1 }
 {                                  LCON=LCONB-1  IF LCONA=0 }
  JMP   @C3_25

@C3_22:
  MOV   AL,[LCONB_T01]
  MOV   [LCON_T01],AL                  { LCON=LCONB }

 {         ** EXPECT(3) ** }

 {                                  SET TRUMP. }
@C3_25:
  MOV   AX,CX
  SUB   AL,BH
  JNS   @C3_26
  XOR   AL,AL

@C3_26:
  SUB   AH,BH
  JNS   @C3_27
  XOR   AH,AH

@C3_27:
  ADD   AL,[RUFFN_T01]
  ADD   AH,[RUFFS_T01]                 { TRUMP1(N)=max(TTN-TEW,0)+RUFFN }
  MOV   word [TRUMP1_T01],AX           { TRUMP1(S)=max(TTS-TEW,0)+RUFFS }
  MOV   AL,[TRUMPE_C_T01]
  MOV   AH,[TRUMPW_C_T01]              { TRUMP1(E)=TRUMPE }
  MOV   word [TRUMP1_T01+2],AX         { TRUMP1(W)=TRUMPW }
  ADD   CL,[RUFFN_T01]
  ADD   CH,[RUFFS_T01]                 { TRUMP2(N)=TTN+RUFFN }
  MOV   word [TRUMP2_T01],CX           { TRUMP2(S)=TTS+RUFFS }
  SUB   DL,BL
  SUB   DL,[RUFFE_T01]
  JNS   @C3_28
  XOR   DL,DL

@C3_28:
  SUB   DH,BL
  SUB   DH,[RUFFW_T01]
  JNS   @C3_29
  XOR   DH,DH

@C3_29:
  ADD   DL,[RUFFE_T01]
  ADD   DH,[RUFFW_T01]                 { TRUMP2(E)=max(TTE-RUFFE-TNS,0)+RUFFE }
  MOV   word [TRUMP2_T01+2],DX         { TRUMP2(W)=max(TTW-RUFFW-TNS,0)+RUFFW }

@C4:
  CMP   [RUFFE_T01],0                  { RUFFE=0 & RUFFW=0 ? }
  JNE   @C4_0
  CMP   [RUFFW_T01],0
  JNE   @C4_0
  JMP   @C4_2

@C4_0:
  MOV   EAX, dword [NT_D_T01]          { SET HAND TABLE 1 }
  MOV   dword [NT_E_T01],EAX
  MOV   EAX, dword [NSUIT_D_T01]
  MOV   dword [NSUIT_E_T01],EAX
  MOV   EAX, dword [NSUIT_D_T01+4]
  MOV   dword [NSUIT_E_T01+4],EAX
  MOV   EAX, dword [NSUIT_D_T01+8]
  MOV   dword [NSUIT_E_T01+8],EAX
  MOV   EAX, dword [NSUIT_D_T01+12]
  MOV   dword [NSUIT_E_T01+12],EAX
  CLD                                 { SET DIRECTION FLAG TO INCREMENT MODE. }
  MOV   ESI,offset RNK_D_T01             { RNK_E(4,4) <- RNK_D(4,4) }
  MOV   EDI,offset RNK_E_T01
  MOV   ECX,8
  REP   MOVSD
  XOR   ESI,ESI
  XOR   EDI,EDI

  CALL  asm_EXPECT
                                      { SET OUTPUT TABLE(3) }
  MOV   EBX,[OINDEX_C_T01]
  ADD   EBX,16
  MOV   AL,[WIN_E_T01]
  MOV   AH,[WIN0_E_T01]
  MOV   word [EBX+C_WIN_],AX
  MOV   AL,[WINT_E_T01]
  MOV   AH,[WINE_E_T01]
  MOV   word [EBX+C_WINT_],AX
  MOV   AL,[LOSE_E_T01]
  MOV   AH,[LOSE0_E_T01]
  MOV   word [EBX+C_LOSE_],AX
  MOV   AL,[LOSET_E_T01]
  MOV   AH,[LOSEE_E_T01]
  MOV   word [EBX+C_LOSET_],AX

  CALL  @CHKTLOSE

@C4_2:
  XOR   EBX,EBX
  RET

 {         ** CHECK EFFECTIVE RUFF ** }

@D1:
  MOV   AL,[RUFFE_T01]
  MOV   AH,[RUFFW_T01]
  MOV   BL,[TRUMPE_C_T01]
  MOV   BH,[TRUMPW_C_T01]
  SUB   BL,[NSTMAX_C_T01]
  JG    @D1_0
  XOR   BL,BL

@D1_0:
  CMP   AL,BL                       { RUFFE>max(TRUMPE-NSTMAX,0) }
  JLE   @D1_1
  MOV   byte [MUSTHRUF_T01+3],0        { MUSTHRUF(W)=0 }
  MOV   byte [LOWRUF_T01+3],0          { LOWRUF(W)=0 }
  MOV   [RUFFW_T01],0                  { RUFFW=0 }
  JMP   @C3

@D1_1:
  SUB   BH,[NSTMAX_C_T01]
  JG    @D1_2
  XOR   BH,BH

@D1_2:
  CMP   AH,BH                       { RUFFW>max(TRUMPW-NSTMAX,0) }
  JLE   @D1_3
  MOV   byte [MUSTHRUF_T01+2],0        { MUSTHRUF(E)=0 }
  MOV   byte [LOWRUF_T01+2],0          { LOWRUF(E)=0 }
  MOV   [RUFFE_T01],0                  { RUFFE=0 }
  JMP   @C3

@D1_3:
  RET

 {*******< CHKTLOSE >************************************************* }

 { ADD TRUMP LOSER IF WINT=0 }

 {INPUT:   LCONA }
 {         EBX: TOP ADDRESS }

 {******************************************************************** }

@CHKTLOSE:
  MOV   AL,[LEAD_C_T01]
  MOV   AH,[LEAD_A_T01]
  SHR   AL,1
  SHR   AH,1
  CMP   AL,AH
  JE    @CH_5
                                    { / SIDE HAS BEEN CHANGED / }
  CMP   [DECLS_],2                  { NS IS DECLARER ? }
  JGE   @CH_RET
  JMP   @CH_6
                                    { / SIDE HAS NOT BEEN CHANGED / }
@CH_5:
  CMP   [DECLS_],2                  { NS IS DECLARER ? }
  JL    @CH_RET

@CH_6:
  CMP   [TRLOSEB_T01],0                { TRLOSEB=0 ? }
  JE    @CH_RET
  CMP   byte [EBX+C_WIN_],$FF       { WIN=-1 ? }
  JE    @CH_RET
  MOV   AL, byte [EBX+C_WIN_]
  ADD   AL, byte [EBX+C_LOSE_]
  CMP   AL,[TRK_C_T01]                 { WIN+LOSE<TRK ? }
  JGE   @CH_RET
  CMP   [LCONA_C_T01],0                { LCONA=0 ? }
  JNE   @CH_17
  CMP   byte [EBX+C_WINT_],0        { WINT=0 ? }
  JNE   @CH_RET
  INC   byte [EBX+C_WIN_]
  INC   byte [EBX+C_WIN0_]
  INC   byte [EBX+C_WINT_]
  JMP   @CH_RET

@CH_17:
  CMP   byte [EBX+C_LOSET_],0       { LOSET=0 ? }
  JNE   @CH_RET
  INC   byte [EBX+C_LOSE_]
  INC   byte [EBX+C_LOSE0_]
  INC   byte [EBX+C_LOSET_]

@CH_RET:
  RET

 end;
end;
