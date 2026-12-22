procedure asm_SAVTBL;

{***********************************************************************

  FUNCTION:   SAVE TO BIDDING RULE HISTORY TABLE.

  INPUT:  TADR_ (word)
          TSEG_ (longword)

          NSIDE_                --- CURRENT BID SIDE
          NBID_                 --- NUMBER OF BIDS.
          NOPBID_               --- NUMBER OF BIDS AFTER OPENING.
          HINT_                 --- HINT MODE

          SUIT_
          LEVEL_

  OUTPUT: HT_NBID_[0..15]       --- BIDDING RULE HISTORY TABLE
          HT_ADDR_[0..15] (word)
          HT_NOPBID_[0..15]
          HT_SIDE_[0..15]
          HT_SUIT_[0..15]
          HT_LEVEL_[0..15]
          HT_BSUITMN_[0..3,0..3,0..15]
          HT_DFITFLG_[0..3,0..3,0..15]
          HT_RULE_[0..19,0..3275]

 *********************************************************************** }
begin
 asm

  CMP   [HINT_],1                   { CALLED BY HINT COMMAND ? }
  JE    @G1
  XOR   BX,BX
  MOV   BL,[NSIDE_]
  CMP   byte [EBX+PERSON_],0        { COMPUTER PLAYER ? }
  JE    @F0
  CMP   byte [EBX+AUTOSET_],1       { MANUAL SETTING ? }
  JE    @G1
  CMP   [pmode],1                   { 1 PERSON MODE ? }
  JE    @F0
  CMP   [pmode],4                   { BEGGINER'S MODE ? }
  JE    @F0
  CMP   [NOPBID_],1                 { HUMAN PLAYER'S OPENING BID OR DIRECT OVERCALL ?}
  JLE   @F0
  CMP   [NOPBID_],3                 { HUMAN PLAYER'S REOPENING BID ?}
  JNE   @G1
  MOV   BL,[NBID_]
  DEC   BL
  CMP   byte [BIDSEQ2_+EBX],7       { RESPONDER PASS ? }
  JNE   @G1
  DEC   BL
  CMP   byte [BIDSEQ2_+EBX],7       { PARTNER PASS ? }
  JNE   @G1

@F0:
  CMP   [NBID_],15
  JG    @G1
  MOV   AL,[NBID_]
  XOR   BX,BX

@F1:
  CMP   byte [EBX+HT_NBID_],AL
  JGE   @F2
  INC   BX
  CMP   BX,15
  JLE   @F1
  JMP   @G1

@F2:
  MOV   byte [EBX+HT_NBID_],AL
  MOV   AL,[NOPBID_]
  MOV   byte [EBX+HT_NOPBID_],AL
  MOV   AL,[NSIDE_]
  MOV   byte [EBX+HT_SIDE_],AL
  MOV   AL,[SUIT_]
  MOV   byte [EBX+HT_SUIT_],AL
  MOV   AL,[LEVEL_]
  MOV   byte [EBX+HT_LEVEL_],AL

  MOV   SI,BX
  SHL   SI,4
  MOV   EAX, dword [BSUITMN_]
  MOV   dword [ESI+HT_BSUITMN_],EAX
  MOV   EAX, dword [BSUITMN_+4]
  MOV   dword [ESI+HT_BSUITMN_+4],EAX
  MOV   EAX, dword [BSUITMN_+8]
  MOV   dword [ESI+HT_BSUITMN_+8],EAX
  MOV   EAX, dword [BSUITMN_+12]
  MOV   dword [ESI+HT_BSUITMN_+12],EAX
  MOV   EAX, dword [DFITFLG_]
  MOV   dword [ESI+HT_DFITFLG_],EAX
  MOV   EAX, dword [DFITFLG_+4]
  MOV   dword [ESI+HT_DFITFLG_+4],EAX
  MOV   EAX, dword [DFITFLG_+8]
  MOV   dword [ESI+HT_DFITFLG_+8],EAX
  MOV   EAX, dword [DFITFLG_+12]
  MOV   dword [ESI+HT_DFITFLG_+12],EAX

  XOR   ESI,ESI
  MOV   SI,[TADR_]
  ADD   ESI,[TSEG_]
  XOR   ECX,ECX
  SHL   BX,1
  MOV   CX, word [EBX+HT_ADDR_]
  SHR   BX,1
  MOV   EDI, offset HT_RULE_
  ADD   EDI,ECX

 {         ** LOOP F   UNTIL EOB IS ON **  }

@F3:
  CMP   CX,65500                    { MAX 3276 RULES }
  JA    @F5
  CLD
  MOVSD                             { COPY BIDDING TABLE TO HT_RULE. }
  MOVSD
  MOVSD
  MOVSD
  MOVSD

  MOV   AL, byte [ESI-20+6]
  AND   AL,1
  JNZ   @F4                         { EOB ? }

  ADD   CX,20                       { ESI & EDI ARE INCREMENTED AUTOMATICALLY }
  JMP   @F3

 {         *** END OF LOOP F *** }

@F4:
  CMP   BX,15
  JE    @F6
  SHL   BX,1
  ADD   CX,20
  MOV   word [EBX+HT_ADDR_+2],CX
  SHR   BX,1
  JMP   @F6

@F5:
  MOV   byte [EBX+HT_NBID_],$7F

@F6:
  XOR   ESI,ESI
  XOR   EDI,EDI

@G1:
  RET

 end;
end;
