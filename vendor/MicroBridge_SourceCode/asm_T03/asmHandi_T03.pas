procedure asm_HANDI;

{***********************************************************************

  FUNCTION:  CONVERT RNDHND TO HAND TABLE.

  INPUT:  NSCARD_T03
          CSTAT_T03[1..13,0..3]
          RHND_T03[1..13,0..3]

  OUTPUT: RNKR_T03[0..3,0..3] (word)

 *********************************************************************** }
begin
 asm
 {*****    MAKE RANK TABLE.  ***** }

 {         RANKW(13,4):  RANKW(I,J)  RANK NO. OF CARD I OF THE SUIT J. }

  MOV   BX,39

 {*****    LOOP A    SI = 0, 1, ... 11, 12  (CARD  NO.)  ***** }
 {                   BX = 39, 26, 13, 0     (SUIT  NO.) }

@A1:
  XOR   DL,DL                       { DL: RANK NO. }
  XOR   SI,SI

@A2:
  MOV   AL, byte [EBX+ESI+CSTAT_T03]
  AND   AL,$80                      { CARD IS EXIST ? }
  JNZ   @A2_2
 {                                     EXIST. }
  MOV   byte [EBX+ESI+RANKW_T03],DL
  INC   DL

@A2_2:
  INC   SI
  CMP   SI,12
  JLE   @A2

  SUB   BX,13
  JNS   @A1

 {*****    END OF LOOP A  ********* }

  CLD
  MOV   ECX,8
  XOR   EAX,EAX
  MOV   EDI,offset RNKR_T03            { RNKR(4,4)=0 }
  REP   STOSD
  XOR   EDI,EDI

  XOR   AX,AX
  XOR   SI,SI

  MOV   BX,3
  MOV   [HSUITW_T03],39

 {*****    LOOP B    BX =  3,  2,  1, 0 (SIDE NO.)  ***** }
 {                   HSUITW = 39, 26, 13, 0 }


@B1:
  XOR   AX,AX
  MOV   AL,[NSCARD_T03]
  MOV   DI,AX
  DEC   DI

 {*****    LOOP C    DI = NSCARD-1, ... , 1, 0 ***** }

@C1:
  XCHG  BX,[HSUITW_T03]
  MOV   AL, byte [EBX+EDI+RHND_T03]
  XCHG  BX,[HSUITW_T03]
  MOV   DL,AL
  AND   DL,$F
  XOR   DH,DH
  MOV   SI,DX                       { SI: CARD NO. }
  SHR   AL,6
  MOV   DL,AL                       { DX: SUIT NO. }
  MOV   CL,13
  MUL   CL                          { AX: SUIT NO.*13 }
  ADD   SI,AX
  MOV   CL, byte [ESI+RANKW_T03]       { CL: RANK }
  MOV   AX,1
  SAL   AX,CL
  MOV   SI,DX
  SHL   SI,2
  ADD   SI,BX
  SHL   SI,1
  ADD   word [ESI+RNKR_T03],AX
  DEC   DI
  JNS   @C1

 {*****    END OF LOOP C  ***** }

  SUB   [HSUITW_T03],13
  DEC   BX
  JNS   @B1

 {*****    END OF LOOP A  ****** }

@EXIT:
  RET

 end;
end;
