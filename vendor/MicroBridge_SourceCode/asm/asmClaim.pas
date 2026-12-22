procedure asm_CLAIM;

{***********************************************************************

  FUNCTION:   CHECK DECLARER'S CLAIM.

  INPUT:  NTO_[0..3]            --- NTO(I): NUMBER OF CARDS IN SUIT I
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

          CWINT_                --- PLAYER'S TRUMP WINNERS
          CWIN0_                --- PLAYER'S QUICK WINNERS
          CLOSE0_               --- PLAYER'S QUICK LOSERS
          DECLS_                --- DECLARER SIDE NO.

  OUTPUT: CLMFLG_               --- 0=CLAIM NO    1=CLAIM OK    2=CONCEDE OK.

 *********************************************************************** }
begin
 asm

 {         **** INITIALIZE OUTPUT PARAMETERS **** }

  MOV   [CLMFLG_],0
  CMP   [OneHandPlay],0             {*** Skip claim check when One Hand Play ***}
  JE    @A0
  RET

@A0:
  MOV   [LFLGC_],0
  MOV   [WT_],0

 {         **** INITIAL CHECK **** }

  XOR   BX,BX
  MOV   BL,[LEADP_]
  SHL   BX,2
  ADD   BL,[NTURN_]
  MOV   DL, byte [EBX+SIDE_]
  MOV   [NTSIDE_],DL                { NTSIDE = SIDE NO. OF NTURN }
  MOV   DH,[DECLS_]
  SHR   DH,1
  SHR   DL,1
  CMP   DL,DH                       { NTURN IS DECLARER SIDE ? }
  JE    @A1
  RET

@A1:
  MOV   AL,[TRK_]
  INC   AL
  CMP   AL,[CLOSE0_]                { CLOSE0=TRK+1 ? }
  JNE   @A1_2
  JMP   @B2

@A1_2:
  CMP   AL,[CWIN0_]                 { CWIN0=TRK+1 ? }
  JE    @A2
  RET

 {  *****  CLAIM  ***** }

@A2:
  MOV   [NWIN_],0                   { NWIN=0 }
  MOV   CL,3

 {         **** LOOP A     CL = 3, 2, 1, 0 ****      CL: SUIT NO. }

@A3:
  XOR   BX,BX                       { SET NT, RN, RS (NTURN SIDE IS NS) }
  MOV   BL,CL
  XOR   AX,AX
  MOV   AL, byte [EBX+NTO_]
  MOV   [NT_S_],AX
  SHL   BX,2
  MOV   AL,[NTSIDE_]
  SHR   AL,1
  SHL   AL,1
  ADD   BL,AL

  MOV   AX, word [EBX+NSUITO_]
  CMP   AL,AH
  JLE   @A3_1
  XCHG  AL,AH

@A3_1:
  MOV   [NSMAX_],AH                 { SET NSMAX,NSMIN }
  MOV   [NSMIN_],AL
  SHL   BX,1
  MOV   AX, word [EBX+RNKO_]
  MOV   word [RN_],AX
  MOV   AX, word [EBX+RNKO_+2]
  MOV   word [RN_+2],AX

  MOV   BL,CL
  SHL   BX,2
  MOV   AL,[NTSIDE_]
  SHR   AL,1
  XOR   AL,1
  SHL   AL,1
  ADD   BL,AL
  MOV   AX, word [EBX+NSUITO_]
  ADD   AL,AH
  MOV   [EWSUM_],AL                 { SET EWSUM }

  PUSH  CX
  CALL  asm_NTWLCL
  POP   CX

  CMP   CL,[TSUIT_]                 { TRUMP SUIT }
  JNE   @A3_3

@A3_1_1:
  CMP   [EWSUM_],0                  { EWSUM=0 ? }
  JE    @A3_2
  RET

@A3_2:
  MOV   AL,[CWINT_]
  SUB   AL,[NSMAX_]
  MOV   [WT_],AL                    { WT=CWINT-NSMAX }

@A3_3:
  MOV   AL, byte [NTW_]
  MOV   AH,[NSMAX_]
  CMP   AL,[EWSUM_]                 { NTW0>=EWSUM ? }
  JGE   @A3_5
  CMP   AL,AH
  JLE   @A3_4
  XCHG  AL,AH

@A3_4:
  MOV   byte [NTW_],AL              { NTW0=min(NTW0,NSMAX) }
  JMP   @A3_7

@A3_5:
  MOV   byte [NTW_],AH              { NTW0=NSMAX }

@A3_7:
  MOV   AL, byte [NTW_]
  ADD   [NWIN_],AL                  { NWIN=NWIN+NTW0 }
  CMP   [NSMIN_],AL
  JLE   @A3_8
  MOV   [LFLGC_],1                  { LFLGC=1 IF NSMIN>NTW0 }

@A3_8:
  DEC   CL
  JS    @A4
  JMP   @A3

 {         **** END OF LOOP A **** }

@A4:
  CMP   [LFLGC_],0
  JNE   @A4_1
  MOV   AL,[WT_]
  ADD   [NWIN_],AL                  { NWIN=NWIN+WT   IF LFLGC=0 }

@A4_1:
  MOV   AL,[TRK_]
  INC   AL
  CMP   [NWIN_],AL
  JL    @A5
  MOV   [CLMFLG_],1                 { CLMFLG=1 }

@A5:
  RET

 {  *****  CONCEDE  ***** }

@B2:
  MOV   [NLOSE_],0                  { NLOSE=0 }
  MOV   CL,3

 {         **** LOOP A     CL = 3, 2, 1, 0 ****      CL: SUIT NO. }

@B3:
  XOR   BX,BX                       { SET NT, RN, RS (NTURN SIDE IS NS) }
  MOV   BL,CL
  XOR   AX,AX
  MOV   AL, byte [EBX+NTO_]
  MOV   [NT_S_],AX
  SHL   BX,2
  MOV   AL,[NTSIDE_]
  SHR   AL,1
  SHL   AL,1
  ADD   BL,AL

  MOV   AX, word [EBX+NSUITO_]
  ADD   AL,AH
  MOV   [NSSUM_],AL                 { SET NSSUM }
  SHL   BX,1
  MOV   AX, word [EBX+RNKO_]
  MOV   word [RN_],AX
  MOV   AX, word [EBX+RNKO_+2]
  MOV   word [RN_+2],AX

  MOV   BL,CL
  SHL   BX,2
  MOV   AL,[NTSIDE_]
  SHR   AL,1
  XOR   AL,1
  SHL   AL,1
  ADD   BL,AL
  MOV   AX, word [EBX+NSUITO_]
  CMP   AL,AH
  JLE   @B3_1
  XCHG  AL,AH

@B3_1:
  MOV   [EWMAX_],AH                 { SET EWMAX,EWMIN }
  MOV   [EWMIN_],AL

  PUSH  CX
  CALL  asm_NTWLCL
  POP   CX

  CMP   CL,[TSUIT_]                 { TRUMP SUIT }
  JNE   @B3_3

@B3_1_1:
  CMP   [NSSUM_],0                  { NSSUM=0 ? }
  JE    @B3_3
  RET

@B3_3:
  CMP   byte [NTW_],0
  JE    @B3_3B
  CMP   [EWMAX_],0
  JE    @B3_3B
  RET

@B3_3B:
  CMP   byte [NTW_+1],0
  JE    @B3_3F
  CMP   byte [NTL_],1
  JNE   @B3_3F
  MOV   AL,[EWMAX_]
  ADD   AL,[EWMIN_]
  CMP   AL,1                        { NE+NW>1 ? }
  JLE   @B3_3F
  RET

@B3_3F:
  MOV   AL, byte [NTL_]
  MOV   AH,[EWMAX_]
  CMP   AL,[NSSUM_]                 { NTL0>=NSSUM ? }
  JGE   @B3_5
  CMP   AL,AH
  JLE   @B3_4
  XCHG  AL,AH

@B3_4:
  MOV   byte [NTL_],AL              { NTL0=min(NTL0,EWMAX) }
  JMP   @B3_7

@B3_5:
  MOV   byte [NTL_],AH              { NTL0=EWMAX }

@B3_7:
  MOV   AL, byte [NTL_]
  ADD   [NLOSE_],AL                 { NLOSE=NLOSE+NTL0 }
  DEC   CL
  JS    @B4
  JMP   @B3

 {         **** END OF LOOP A **** }

@B4:
  MOV   AL,[TRK_]
  INC   AL
  CMP   [NLOSE_],AL
  JL    @B5
  MOV   [CLMFLG_],2                 { CLMFLG=2 }

@B5:
  RET

 end;
end;
