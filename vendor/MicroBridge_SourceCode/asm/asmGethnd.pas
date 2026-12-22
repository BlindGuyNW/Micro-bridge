procedure gethand( var dealno, vul, dealer: integer;
                   var hand: HandType );

{***********************************************************************

  FUNCTION:  GET ONE DEAL.
 
  INPUT:  DEALNO_ (word)
          VULT_[1..32]
          DEALERT_[1..32]
          HANDT_[1..32,0..3,0..3] (word)

  OUTPUT: VUL_                  --- VULNERABILITY.
                                    0 = BOTH NON-VUL      1 = NS VUL
                                    2 = EW VUL            3 = BOTH VUL
          DEALER_
          HANDO_[0..3,0..3]     --- HANDO(I,J): ORIGINAL CARD HOLDING OF
          (word)                                SIDE I,SUIT J.

  WORK:   REMC_[0..3] (word)
          HANDS_ (HandType)

 *********************************************************************** }
var
 i, j:  integer;

begin

DEALNO_:=dealno;
for i:=0 to 3 do    { Output variable but needs assignment for setting string length }
  for j:=0 to 3 do
    HANDS_[j,i]:=hand[i,j];  {** Change subscripts order **}

 asm
  PUSHFD
  PUSH  EBX                       { Save EBX,ESI,EDI,EBP,ES }
  PUSH  ESI                       { when called from Pascal }
  PUSH  EDI
  PUSH  EBP
  PUSH  ES
  XOR   EBX,EBX
  XOR   ESI,ESI
  XOR   EDI,EDI

  MOV   AX,DS                      { FOR STRING MOV INSTRUCTION. }
  MOV   ES,AX
  CLD

  MOV   SI,[DEALNO_]
  DEC   SI                          { SI=DEALNO-1 }
  MOV   AL, byte [ESI+VULT_]
  MOV   [VUL_],AL                   { SET VUL }
  MOV   AL, byte [ESI+DEALERT_]
  MOV   [DEALER_],AL                { SET DEALER }

  MOV   [HANDT_OFF_], offset HANDT_
  SHL   SI,5                        { SI=(DEALNO-1) * 32 }
  ADD   [HANDT_OFF_],ESI

  MOV   SI,8
@REMC_IN:
  DEC   SI                          { INITIAL REMC }
  DEC   SI
  JS    @SET1_IN
  MOV   word [REMC_+ESI],$1FFF
  JMP   @REMC_IN

@SET1_IN:
  MOV   SI,32

 {  ***************************SET MEMORY HAND(I,J) ******** }

@SET1:
  XOR   EBX,EBX
  XOR   EDX,EDX
  DEC   SI
  DEC   SI
  JS    @SET1EX
  MOV   BX,SI
  SHR   BX,3                        { BX=SI/8 SYO }
  SHL   BX,1
  MOV   DX,SI                       { DX=SI/8 AMARI }
  AND   DX,$7
  SHL   DX,2                        { DX=AMARI * 4 }
  ADD   BX,DX
  MOV   DX,BX
  ADD   EDX,offset RNKW_            { DX=RNKW OFFSET }
  ADD   EBX,offset HANDO_           { BX=HANDO OFFSET }
  MOV   EDI,[HANDT_OFF_]
  ADD   EDI,ESI
  MOV   AX, word [EDI]
  MOV   word [EBX],AX               { SET HAND }
  MOV   EBX,EDX
  MOV   word [EBX],AX               { SET RNKW }
  JMP   @SET1

@SET1EX:
  MOV   EBX, offset REMC_
  MOV   EDX, offset RNKW_
  MOV   EAX, offset HANDS_          { EAX=POINTER TO HAND STRING ARRAY }

  CALL  asm_SETHND

@RET:
  POP   ES                        { Recover EBX,ESI,EDI,EBP,ES }
  POP   EBP                       { when called from Pascal }
  POP   EDI
  POP   ESI
  POP   EBX
  POPFD
 end;

 dealno:=DEALNO_;
 vul   :=VUL_;
 dealer:=DEALER_;
 for i:=0 to 3 do
   for j:=0 to 3 do
     hand[i,j]:=HANDS_[j,i]; {** Change subscripts order **}

end;
