procedure asm_SETHND;

{***********************************************************************

  FUNCTION:   SET HAND(I,J) (string)

  INPUT:  REGISTER  EBX: POINTER TO REMC_[0..3] (word)
                    EDX: POINTER TO RNKW_[0..3,0..3] (word)
                    EAX: POINTER TO HANDS_ (HandType)
                         HandType:  array[0..3,0..3] of string[14]
  OUTPUT: HANDS_ (HandType)

 *********************************************************************** }
begin
 asm
  PUSH  AX
  PUSH  CX
  PUSH  EDI
  PUSH  ESI

  MOV   [HANDS_OFF_],EAX
  MOV   [RNKW_OFF_],EDX
  XOR   EDI,EDI
  SUB   DI,2

@LOOP1:
  ADD   DI,2
  CMP   DI,32
  JL    @A1
  JMP   @LOOPEX
@A1:
  MOV   [NCHR_],0
  PUSH  EDI
  ADD   EDI,[RNKW_OFF_]
  MOV   AX, word [EDI]              { AX= RNKW(I,J) }
  POP   EDI

  AND   AX,AX
  JNZ   @A2
  MOV   DX,14
  MOV   CH,16
  JMP   @A3

@A2:
  MOV   SI,DI
  SHR   SI,3                        { SI=DI/8 }
  SHL   SI,1
  MOV   SI, word [ESI+EBX]          { SI=REMC(I) }

  XOR   DX,DX
  XOR   CX,CX
@LOOP2:
  ADD   CL,1
  CMP   CL,16                       { CL >16 }
  JG    @LOOP4
  SHR   AX,1
  JAE   @LOOP2                      { CL BIT OF RNKW(I,J)= 1? }

@LOOP3:
  ADD   DL,1
  SHR   SI,1                        {  K BIT OF REMC(I) = 1 ? }
  JAE   @LOOP3

  ADD   CH,1
  CMP   CL,CH
  JNE   @LOOP3

 {************************* SET HAND$ (I,J) ***************************** }

@A3:
  ADD   [NCHR_],1
  PUSH  ESI
  PUSH  EBX
  XOR   ESI,ESI
  XOR   EBX,EBX
  MOV   ESI,EDI
  SHL   ESI,4
  SUB   ESI,EDI
  SHR   ESI,1
  INC   ESI                         { ESI: (EDI/2)*15, 15=length of string[14] }
  ADD   ESI,[HANDS_OFF_]

  MOV   BX,DX
  MOV   [CHADS_],ESI
  MOV   CL, byte [CHR_A_+EBX-1]     { CL=CHARACTER }
  PUSH  EBX
  MOV   BX,[NCHR_]

  MOV   byte [EBX+ESI-1],CL         { SET CHARACTER }
  MOV   CL,CH

  CMP   DL,$5                       { 1? }
  JNE   @LOOP2_EX
  CMP   [T10SW_],1
  JNE   @LOOP2_10
  MOV   byte [EBX+ESI-1],$54        { T }
  JMP   @LOOP2_EX

@LOOP2_10:
  ADD   [NCHR_],1
  MOV   byte [ESI+EBX],$30          { SET  "0" }

@LOOP2_EX:
  POP   EBX
  POP   EBX
  POP   ESI
  JMP   @LOOP2

@LOOP4:
  PUSH  ESI                          { SET BLANK }
@LOOP5:
  CMP   [NCHR_],13
  JG    @LOOP5EX

  ADD   [NCHR_],1
  XOR   ESI,ESI
  MOV   SI,[NCHR_]
  ADD   ESI,[CHADS_]
  MOV   byte [ESI-1],$20
  JMP   @LOOP5

@LOOP5EX:
  POP   ESI
  JMP   @LOOP1

@LOOPEX:
  POP   AX
  POP   CX
  POP   EDI
  POP   ESI

  RET

 end;
end;
