procedure asm_HANDO;

{***********************************************************************

  FUNCTION:  CONVERT RNDHND & CSTAT TO ORIGINAL 13-CARD HAND TABLE.

  INPUT:  NSCARD_T10
          CSTAT_T10[1..13,0..3]
          RHND_T10[1..13,0..3]

  OUTPUT: HAND_T10[0..3,0..3] (word)
          LEN_T10[0..3,0..3]

 *********************************************************************** }
begin
 asm
  MOV   dword [HAND_T10],0
  MOV   dword [HAND_T10+4],0
  MOV   dword [HAND_T10+8],0
  MOV   dword [HAND_T10+12],0
  MOV   dword [HAND_T10+16],0
  MOV   dword [HAND_T10+20],0
  MOV   dword [HAND_T10+24],0
  MOV   dword [HAND_T10+28],0


 {*****    GET PLAYED CARD FROM CSTAT.  ***** }

  MOV   BX,39
  MOV   CX,24

 {*****    LOOP A    SI = 0, 1, ... 11, 12  (CARD  NO.)  ***** }
 {                   BX = 39, 26, 13, 0     (SUIT  NO.) }
 {                   CX = 24, 16,  8, 0     (SUIT  NO.) }

@A1:
  XOR   SI,SI
  XOR   AX,AX

@A2:
  MOV   AL, byte [EBX+ESI+CSTAT_T10]
  TEST  AL,$80                      { PLAYED CARD ? }
  JZ    @A2_2
  AND   AL,3
  SHL   AX,1
  MOV   DI,CX
  ADD   DI,AX
  SHL   SI,1
  MOV   DX, word [ESI+MASK1_]
  SHR   SI,1
  OR    word [EDI+HAND_T10],DX

@A2_2:
  INC   SI
  CMP   SI,12
  JLE   @A2

  SUB   BX,13
  SUB   CX,8
  JNS   @A1

 {*****    END OF LOOP A  ********* }

 {*****    GET DEALT CARD FROM RHND.  ***** }

  XOR   AX,AX
  XOR   SI,SI

  MOV   BX,3
  MOV   [HSUITW_T10],39

 {*****    LOOP B    BX =  3,  2,  1, 0 (SIDE NO.)  ***** }
 {                   HSUITW = 39, 26, 13, 0 (SIDE NO.) }


@B1:
  MOV   AL,[NSCARD_T10]
  MOV   DI,AX
  DEC   DI

 {*****    LOOP C    DI = NSCARD-1, ... , 1, 0 ***** }

@C1:
  XCHG  BX,[HSUITW_T10]
  MOV   AL, byte [EBX+EDI+RHND_T10]
  XCHG  BX,[HSUITW_T10]
  MOV   DL,AL
  AND   DL,$F
  XOR   DH,DH
  MOV   SI,DX                       { SI: CARD NO. }
  SHL   SI,1
  MOV   DX, word [ESI+MASK1_]       { DX: CARD MASK }
  SHR   SI,1
  SHR   AL,6
  MOV   SI,AX                       { AX: SUIT NO. }
  SHL   SI,2
  ADD   SI,BX
  SHL   SI,1
  OR    word [ESI+HAND_T10],DX
  DEC   DI
  JNS   @C1

 {*****    END OF LOOP C  ***** }

  SUB   [HSUITW_T10],13
  DEC   BX
  JNS   @B1

 {*****    END OF LOOP A  ****** }

                                    { / SET LEN FROM HAND / }
  MOV   CL,3

 {***** LOOP D   CL = 3, 2, 1, 0 *****  SIDE }

@D1:
  MOV   CH,3

 {      ** LOOP E   CH = 3, 2, 1, 0 **  SUIT }

@E1:
  XOR   BX,BX
  MOV   BL,CH
  SHL   BX,2
  ADD   BL,CL                       { BX: POINTER TO LEN(I,J) }
  MOV   SI,BX
  SHL   SI,1
  MOV   SI, word [ESI+HAND_T10]        { SI:     HAND(I,J) }

  MOV   DL,12
  XOR   DH,DH

@F1:
  SHR   SI,1
  JNC   @F1_1
  INC   DH

@F1_1:
  DEC   DL
  JNS   @F1
  MOV   byte [EBX+LEN_T10],DH          { LEN(I,J) = SUIT LENGTH }
  DEC   CH
  JNS   @E1

 {         ** END OF LOOP E ** }

  DEC   CL
  JNS   @D1

 {         ** END OF LOOP D ** }

@EXIT:
  RET

 end;
end;
