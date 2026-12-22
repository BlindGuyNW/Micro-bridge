procedure asm_NTWLCL;

{***********************************************************************

  FUNCTION:   WINNER AND LOSER CALCULATION.
              CALLED FROM CLAIM, HPLAY, AND SPLAY

  INPUT:  NT_S_                 --- NUMBER OF CARDS IN THE SUIT.
          RN_[0..3] (word)      --- CARDS HOLDING IN EACH SIDE.
                                    BIT(I) SHOWS CARD HOLDING OF RANK I+1
                                    0=NOT HOLDING   1=HOLDING.

  OUTPUT: NTW_[0]               --- NUMBER OF 1ST WINNER CARD.
          NTW_[1]               ---           2ND
          NTW_[2]               ---           3RD
          NTL_[0]               --- NUMBER OF 1ST LOSER CARD.
          NTL_[1]               ---           2ND
          NTL_[2]               ---           3RD

          NTWP_[0]              --- POINTER TO 1ST WINNER CARD (=0).
          NTWP_[1]              ---            2ND
          NTWP_[2]              ---            3RD
          NTLP_[0]              --- POINTER TO 1ST LOSER CARD (=0).
          NTLP_[1]              ---            2ND
          NTLP_[2]              ---            3RD

          NTWMASK_[0]           --- MASK OF 1ST WINNER CARD.
          NTWMASK_[1]           ---         2ND
          NTWMASK_[2]           ---         3RD
          NTLMASK_[0]           --- MASK OF 1ST LOSER CARD.
          NTLMASK_[1]           ---         2ND
          NTLMASK_[2]           ---         3RD

 *********************************************************************** }
begin
 asm

  MOV   AX, word [RN_]
  OR    AX, word [RN_+2]            { AX: NS CARD HOLDING. }
  MOV   CX,[NT_S_]
  XOR   DI,DI                       { DI: POINTER TO NTW & NTL }
  XOR   BX,BX                       { CLEAR BH }
  XOR   DX,DX                       { DL: CARD COUNTER }
  MOV   word [NTW_],DX              { CLEAR NTW[0], NTW[1] }
  MOV   byte [NTW_+2],DL            { CLEAR NTW[2] }
  MOV   word [NTL_],DX              { CLEAR NTL[0], NTL[1] }
  MOV   byte [NTL_+2],DL            { CLEAR NTL[2] }
  MOV   byte [NTWP_],DL
  MOV   byte [NTLP_],DL
  MOV   word [NTWMASK_],DX
  MOV   word [NTWMASK_+2],DX
  MOV   word [NTWMASK_+4],DX
  MOV   word [NTLMASK_],DX
  MOV   word [NTLMASK_+2],DX
  MOV   word [NTLMASK_+4],DX
  AND   CX,CX
  JNZ   @NTWLCL0A
  RET

@NTWLCL0A:
  SHR   AX,1
  JNC   @NTWLCL0
  JMP   @NTWLCL4
@NTWLCL0:
  INC   DH                          { SET QUICK LOSER FLAG. }
 {                                  LOSER COUNTING. }
@NTWLCL1:
  INC   DL
  DEC   CX
  JCXZ  @NTWLCL2
  SHR   AX,1
  JNC   @NTWLCL1
 {                                  SET LOSER COUNT. }
@NTWLCL2:
  AND   DH,DH
  JNZ   @NTWLCL3
  INC   DI                          { /QUICK WINNER CASE/ }
  MOV   byte [EDI+NTL_],DL          { SET LOSER COUNT. }
  MOV   BL, byte [EDI+NTLP_]
  ADD   DL,BL
  MOV   byte [EDI+NTWP_],DL         { SET POINTER TO NEXT WINNER. }
  SHL   BX,1
  MOV   SI, word [EBX+MASK2_]
  NOT   SI
  MOV   BL,DL
  SHL   BX,1
  AND   SI, word [EBX+MASK2_]
  SHL   DI,1
  MOV   word [EDI+NTLMASK_],SI      { SET LOSER MASK. }
  SHR   DI,1
  JCXZ  @NTWLCL2A
  XOR   DL,DL
  JMP   @NTWLCL4
@NTWLCL2A:
  RET

@NTWLCL3:
  MOV   byte [EDI+NTL_],DL          { /QUICK LOSER CASE/ }
  MOV   BL, byte [EDI+NTLP_]
  ADD   DL,BL
  MOV   byte [EDI+NTWP_+1],DL
  SHL   BX,1
  MOV   SI, word [EBX+MASK2_]
  NOT   SI
  MOV   BL,DL
  SHL   BX,1
  AND   SI, word [EBX+MASK2_]
  SHL   DI,1
  MOV   word [EDI+NTLMASK_],SI
  SHR   DI,1
  JCXZ  @NTWLCL3A
  CMP   DI,2
  JL    @NTWLCL3B
@NTWLCL3A:
  RET
@NTWLCL3B:
  XOR   DL,DL
 {                                  WINNER COUNTING }
@NTWLCL4:
  INC   DL
  DEC   CX
  JCXZ  @NTWLCL5
  SHR   AX,1
  JC    @NTWLCL4
 {                                  SET WINNER COUNT }
@NTWLCL5:
  AND   DH,DH
  JNZ   @NTWLCL6
  MOV   byte [EDI+NTW_],DL          { /QUICK WINNER CASE/ }
  MOV   BL, byte [EDI+NTWP_]
  ADD   DL,BL
  MOV   byte [EDI+NTLP_+1],DL       { SET POINTER TO NEXT LOSER. }
  SHL   BX,1
  MOV   SI, word [EBX+MASK2_]
  NOT   SI
  MOV   BL,DL
  SHL   BX,1
  AND   SI, word [EBX+MASK2_]
  SHL   DI,1
  MOV   word [EDI+NTWMASK_],SI      { SET WINNER MASK. }
  SHR   DI,1
  JCXZ  @NTWLCL5A
  CMP   DI,2
  JL    @NTWLCL5B
@NTWLCL5A:
  RET
@NTWLCL5B:
  XOR   DL,DL
  JMP   @NTWLCL1

@NTWLCL6:
  INC   DI                          { /QUICK LOSER CASE/ }
  MOV   byte [EDI+NTW_],DL
  MOV   BL, byte [EDI+NTWP_]
  ADD   DL,BL
  MOV   byte [EDI+NTLP_],DL
  SHL   BX,1
  MOV   SI, word [EBX+MASK2_]
  NOT   SI
  MOV   BL,DL
  SHL   BX,1
  AND   SI, word [EBX+MASK2_]
  SHL   DI,1
  MOV   word [EDI+NTWMASK_],SI
  SHR   DI,1
  JCXZ  @NTWLCL6A
  XOR   DL,DL
  JMP   @NTWLCL1

@NTWLCL6A:
  RET

 end;
end;
