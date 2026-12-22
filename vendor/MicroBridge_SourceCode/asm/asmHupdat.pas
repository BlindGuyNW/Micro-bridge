procedure asm_HUPDAT;

{***********************************************************************

  FUNCTION:   CASH NTRICK AND UPDATE CARD HOLDING TABLE.
              CALLED FROM SPLAY

  INPUT:  REGISTER  SI: CASH-FLAG. BIT(I) SHOWS THE CARD OF RANK N+1
                        0=NOT CASHED, 1=CASHED

          NTRICK                --- NUMBER OF TRICKS TO BE CASHED.

  INPUT/OUTPUT:
          NT_S_                 --- NUMBER OF CARDS IN THE SUIT.
          NN_[0..3]             --- NUMBER OF CARDS IN EACH SIDE.
          RN_[0..3] (word)      --- CARDS HOLDING IN EACH SIDE.
                                    BIT(I) SHOWS CARD HOLDING OF RANK I+1
                                    0=NOT HOLDING   1=HOLDING.

          NSMAX_                --- MAX(NN,NS)
          NSMIN_                --- MIN(NN,NS)
          EWMAX_                --- MAX(NE,NW)
          EWMIN_                --- MIN(NE,NW)

          EWRUFF                --- NUMBER OF TRICKS UNTIL EW CAN RUFF.

 *********************************************************************** }
begin
 asm

  CMP   [NTRICK_],0
  JNE   @HUPDAT00
  RET

@HUPDAT00:
  MOV   [CASHFLAG_],SI              { SAVE SI }
  MOV   DI,[NT_S_]
  DEC   DI
  SHL   DI,1
  MOV   AX, word [RN_]
  MOV   BX, word [RN_+2]
  MOV   CX, word [RN_+4]
  MOV   DX, word [RN_+6]

@HUPDLOOP:
  PUSH  AX
  MOV   AX, word [EDI+MASK1_]       { CHECK NEXT BIT. }
  MOV   [MASKW_],AX
  TEST  [CASHFLAG_],AX
  JNZ   @HUPDAT0
  POP   AX
  SUB   DI,2                        { CHECK END OF LOOP. }
  JNS   @HUPDLOOP
  JMP   @HUPDAT10
 {                                  UPDATE NORTH'S HAND }
@HUPDAT0:
  POP   AX
  TEST  [MASKW_],AX
  JZ    @HUPDAT1
  DEC   [NT_S_]
  DEC   byte [NN_]
@HUPDAT1:
  MOV   SI,AX
  AND   AX, word [EDI+MASK2_]
  SHR   SI,1
  AND   SI, word [EDI+MASK3_]
  OR    AX,SI
 {                                  UPDATE SOUTH'S HAND }
  TEST  [MASKW_],BX
  JZ    @HUPDAT2
  DEC   [NT_S_]
  DEC   byte [NN_+1]

@HUPDAT2:
  MOV   SI,BX
  AND   BX, word [EDI+MASK2_]
  SHR   SI,1
  AND   SI, word [EDI+MASK3_]
  OR    BX,SI
 {                                  UPDATE EAST'S HAND }
  TEST  [MASKW_],CX
  JZ    @HUPDAT3
  DEC   [NT_S_]
  DEC   byte [NN_+2]

@HUPDAT3:
  MOV   SI,CX
  AND   CX, word [EDI+MASK2_]
  SHR   SI,1
  AND   SI, word [EDI+MASK3_]
  OR    CX,SI
 {                                  UPDATE WEST'S HAND }
  TEST  [MASKW_],DX
  JZ    @HUPDAT4
  DEC   [NT_S_]
  DEC   byte [NN_+3]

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
  MOV   word [RN_],AX
  MOV   word [RN_+2],BX
  MOV   word [RN_+4],CX
  MOV   word [RN_+6],DX
  MOV   AL,[NTRICK_]
  SUB   [EWRUFF_],AL
  SUB   [NSMAX_],AL
  JNS   @HUPDAT11
  MOV   [NSMAX_],0

@HUPDAT11:
  SUB   [NSMIN_],AL
  JNS   @HUPDAT12
  MOV   [NSMIN_],0
@HUPDAT12:
  SUB   [EWMAX_],AL
  JNS   @HUPDAT13
  MOV   [EWMAX_],0
@HUPDAT13:
  SUB   [EWMIN_],AL
  JNS   @HUPDAT14
  MOV   [EWMIN_],0

@HUPDAT14:
  MOV   SI,[CASHFLAG_]              { RECOVER SI }
  RET

 end;
end;
