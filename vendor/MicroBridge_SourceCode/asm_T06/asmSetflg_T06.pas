procedure asm_SETFLG;

{***********************************************************************

' FUNCTION:   SET CASH-FLAG OF EACH CARDS FOR 1 TRICK.
              CALLED FROM SPLAY

  INPUT:  RN_T06[0..3] (word)      --- CARDS HOLDING IN EACH SIDE.
                                    BIT(I) SHOWS CARD HOLDING OF RANK I+1
                                    0=NOT HOLDING   1=HOLDING.
          
          REGISTER  AL:  NORTH'S CARD TYPE
                         0=NTW0, 1=NTW1, 7=SMALL CARD.
                    AH:  SOUTH'S CARD TYPE.
                    DL:  EAST'S  CARD TYPE
                         0=NTL0, 1=NTL1, 7=SMALL CARD.
                    DH:  WEST'S  CARD TYPE.
                    SI:  CASH-FLAG. BIT(I) SHOWS CARD OF RANK I+1.
                         0=HAS NOT CASHED, 1=ALREADY HAS CASHED.

  OUTPUT: REGISTER  SI:  CASH-FLAG AFTER NEXT 1 TRICK.

 *********************************************************************** }
begin
 asm
  PUSH  CX
  XOR   BX,BX
 {                                 //NORTH// }
  MOV   DI,SI
  NOT   DI
  AND   DI, word [RN_T06]
  JZ    @SETFLG3
  DEC   AL
  JG    @SETFLG2
  JZ    @SETFLG1
 {                                 /AL=0/ }
  MOV   CX,1
  CALL  @SETFLGB
  JMP   @SETFLG3
 {                                 /AL=1/ }
@SETFLG1:
  MOV   BL, byte [NTWP_T06+1]
  SHL   BX,1
  MOV   CX, word [EBX+MASK1_]
  CALL  @SETFLGB
  JMP   @SETFLG3
 {                                 /AL=7/ }
@SETFLG2:
  CALL  @SETFLGA
 {                                 //SOUTH// }
@SETFLG3:
  MOV   DI,SI
  NOT   DI
  AND   DI, word [RN_T06+2]
  JZ    @SETFLG6
  DEC   AH
  JG    @SETFLG5
  JZ    @SETFLG4
 {                                 /AH=0/ }
  MOV   CX,1
  CALL  @SETFLGB
  JMP   @SETFLG6
 {                                 /AH=1/ }
@SETFLG4:
  MOV   BL, byte [NTWP_T06+1]
  SHL   BX,1
  MOV   CX, word [EBX+MASK1_]
  CALL  @SETFLGB
  JMP   @SETFLG6
 {                                 /AH=7/ }
@SETFLG5:
  CALL  @SETFLGA
 {                                 //EAST// }
@SETFLG6:
  MOV   DI,SI
  NOT   DI
  AND   DI, word [RN_T06+4]
  JZ    @SETFLG8
  DEC   DL
  JG    @SETFLG7
  JZ    @SETFLG6_2
 {                                 /DL=0/ }
  MOV   CX,1
  CALL  @SETFLGB
  JMP   @SETFLG8
 {                                 /DL=1/ }
@SETFLG6_2:
  MOV   BL, byte [NTLP_T06+1]
  SHL   BX,1
  MOV   CX, word [EBX+MASK1_]
  CALL  @SETFLGB
  JMP   @SETFLG8
 {                                 /DL=7/ }
@SETFLG7:
  CALL  @SETFLGA
 {                                 //WEST// }
@SETFLG8:
  MOV   DI,SI
  NOT   DI
  AND   DI, word [RN_T06+6]
  JZ    @SETFLG10
  DEC   DH
  JG    @SETFLG9_2
  JZ    @SETFLG9
 {                                 /DH=0/ }
  MOV   CX,1
  CALL  @SETFLGB
  JMP   @SETFLG10
 {                                 /DH=1/ }
@SETFLG9:
  MOV   BL, byte [NTLP_T06+1]
  SHL   BX,1
  MOV   CX, word [EBX+MASK1_]
  CALL  @SETFLGB
  JMP   @SETFLG10
 {                                 /DH=7/ }
@SETFLG9_2:
  CALL  @SETFLGA

@SETFLG10:
  POP   CX
  RET

 {*********< SETFLGA >*************************************************** }

 { FUNCTION:       FOLLOW SMALL CARD. }

 { INPUT:          DI: CARDS HOLDING. }
 {                 SI: CASH-FLAG. }
 {                 NT.S }

 { OUTPUT:         SI: CASH-FLAG }

 { USED REGISTER:  BX, CX, SI }

 {*********************************************************************** }

@SETFLGA:
  MOV   BX,[NT_S_T06]
  DEC   BX
  SHL   BX,1
  MOV   CX, word [EBX+MASK1_]

  TEST  DI,CX
  JNZ   @SETFLGA1
  SHR   CX,1
  TEST  DI,CX
  JNZ   @SETFLGA1
  SHR   CX,1
  TEST  DI,CX
  JNZ   @SETFLGA1
  SHR   CX,1
  TEST  DI,CX
  JNZ   @SETFLGA1
  SHR   CX,1
  TEST  DI,CX
  JNZ   @SETFLGA1
  SHR   CX,1
  TEST  DI,CX
  JNZ   @SETFLGA1
  SHR   CX,1
  TEST  DI,CX
  JNZ   @SETFLGA1
  SHR   CX,1
  TEST  DI,CX
  JNZ   @SETFLGA1
  SHR   CX,1
  TEST  DI,CX
  JNZ   @SETFLGA1
  SHR   CX,1
  TEST  DI,CX
  JNZ   @SETFLGA1
  SHR   CX,1
  TEST  DI,CX
  JNZ   @SETFLGA1
  SHR   CX,1
  TEST  DI,CX
  JNZ   @SETFLGA1
  SHR   CX,1

@SETFLGA1:
  OR    SI,CX
  RET

 {*********< SETFLGB >*************************************************** }

 { FUNCTION:       FOLLOW SPECIFIED CARD. }

 { INPUT:          DI: CARDS HOLDING. }
 {                 SI: CASH-FLAG. }
 {                 CX: STARTING MASK BIT. }

 { OUTPUT:         SI: CASH-FLAG }

 { USED REGISTER:  CX, SI }

 {*********************************************************************** }

@SETFLGB:
  TEST  DI,CX
  JNZ   @SETFLGB1
  SHL   CX,1
  TEST  DI,CX
  JNZ   @SETFLGB1
  SHL   CX,1
  TEST  DI,CX
  JNZ   @SETFLGB1
  SHL   CX,1
  TEST  DI,CX
  JNZ   @SETFLGB1
  SHL   CX,1
  TEST  DI,CX
  JNZ   @SETFLGB1
  SHL   CX,1
  TEST  DI,CX
  JNZ   @SETFLGB1
  SHL   CX,1
  TEST  DI,CX
  JNZ   @SETFLGB1
  SHL   CX,1
  TEST  DI,CX
  JNZ   @SETFLGB1
  SHL   CX,1
  TEST  DI,CX
  JNZ   @SETFLGB1
  SHL   CX,1
  TEST  DI,CX
  JNZ   @SETFLGB1
  SHL   CX,1
  TEST  DI,CX
  JNZ   @SETFLGB1
  SHL   CX,1
  TEST  DI,CX
  JNZ   @SETFLGB1
  SHL   CX,1

@SETFLGB1:
  OR    SI,CX
  RET

 end;
end;
