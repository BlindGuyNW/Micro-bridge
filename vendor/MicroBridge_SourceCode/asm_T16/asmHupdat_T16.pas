procedure asm_HUPDAT;

{***********************************************************************

  FUNCTION:   CASH NTRICK AND UPDATE CARD HOLDING TABLE.
              CALLED FROM SPLAY

  INPUT:  REGISTER  SI: CASH-FLAG. BIT(I) SHOWS THE CARD OF RANK N+1
                        0=NOT CASHED, 1=CASHED

          NTRICK                --- NUMBER OF TRICKS TO BE CASHED.

  INPUT/OUTPUT:
          NT_S_T16                 --- NUMBER OF CARDS IN THE SUIT.
          NN_T16[0..3]             --- NUMBER OF CARDS IN EACH SIDE.
          RN_T16[0..3] (word)      --- CARDS HOLDING IN EACH SIDE.
                                    BIT(I) SHOWS CARD HOLDING OF RANK I+1
                                    0=NOT HOLDING   1=HOLDING.

          NSMAX_T16                --- MAX(NN,NS)
          NSMIN_T16                --- MIN(NN,NS)
          EWMAX_T16                --- MAX(NE,NW)
          EWMIN_T16                --- MIN(NE,NW)

          EWRUFF                --- NUMBER OF TRICKS UNTIL EW CAN RUFF.

 *********************************************************************** }
begin
 asm

  CMP   [NTRICK_T16],0
  JNE   @HUPDAT00
  RET

@HUPDAT00:
  MOV   [CASHFLAG_T16],SI              { SAVE SI }
  MOV   DI,[NT_S_T16]
  DEC   DI
  SHL   DI,1
  MOV   AX, word [RN_T16]
  MOV   BX, word [RN_T16+2]
  MOV   CX, word [RN_T16+4]
  MOV   DX, word [RN_T16+6]

@HUPDLOOP:
  PUSH  AX
  MOV   AX, word [EDI+MASK1_]       { CHECK NEXT BIT. }
  MOV   [MASKW_T16],AX
  TEST  [CASHFLAG_T16],AX
  JNZ   @HUPDAT0
  POP   AX
  SUB   DI,2                        { CHECK END OF LOOP. }
  JNS   @HUPDLOOP
  JMP   @HUPDAT10
 {                                  UPDATE NORTH'S HAND }
@HUPDAT0:
  POP   AX
  TEST  [MASKW_T16],AX
  JZ    @HUPDAT1
  DEC   [NT_S_T16]
  DEC   byte [NN_T16]
@HUPDAT1:
  MOV   SI,AX
  AND   AX, word [EDI+MASK2_]
  SHR   SI,1
  AND   SI, word [EDI+MASK3_]
  OR    AX,SI
 {                                  UPDATE SOUTH'S HAND }
  TEST  [MASKW_T16],BX
  JZ    @HUPDAT2
  DEC   [NT_S_T16]
  DEC   byte [NN_T16+1]

@HUPDAT2:
  MOV   SI,BX
  AND   BX, word [EDI+MASK2_]
  SHR   SI,1
  AND   SI, word [EDI+MASK3_]
  OR    BX,SI
 {                                  UPDATE EAST'S HAND }
  TEST  [MASKW_T16],CX
  JZ    @HUPDAT3
  DEC   [NT_S_T16]
  DEC   byte [NN_T16+2]

@HUPDAT3:
  MOV   SI,CX
  AND   CX, word [EDI+MASK2_]
  SHR   SI,1
  AND   SI, word [EDI+MASK3_]
  OR    CX,SI
 {                                  UPDATE WEST'S HAND }
  TEST  [MASKW_T16],DX
  JZ    @HUPDAT4
  DEC   [NT_S_T16]
  DEC   byte [NN_T16+3]

@HUPDAT4:
  MOV   SI,DX
  AND   DX, word [EDI+MASK2_]
  SHR   SI,1
  AND   SI, word [EDI+MASK3_]
  OR    DX,SI

  SUB   DI,2                        { CHECK END OF LOOP. }
  JS    @HUPDAT10
  JMP   @HUPDLOOP

@HUPDAT10:
  MOV   word [RN_T16],AX
  MOV   word [RN_T16+2],BX
  MOV   word [RN_T16+4],CX
  MOV   word [RN_T16+6],DX
  MOV   AL,[NTRICK_T16]
  SUB   [EWRUFF_T16],AL
  SUB   [NSMAX_T16],AL
  JNS   @HUPDAT11
  MOV   [NSMAX_T16],0

@HUPDAT11:
  SUB   [NSMIN_T16],AL
  JNS   @HUPDAT12
  MOV   [NSMIN_T16],0
@HUPDAT12:
  SUB   [EWMAX_T16],AL
  JNS   @HUPDAT13
  MOV   [EWMAX_T16],0
@HUPDAT13:
  SUB   [EWMIN_T16],AL
  JNS   @HUPDAT14
  MOV   [EWMIN_T16],0

@HUPDAT14:
  MOV   SI,[CASHFLAG_T16]              { RECOVER SI }
  RET

 end;
end;
