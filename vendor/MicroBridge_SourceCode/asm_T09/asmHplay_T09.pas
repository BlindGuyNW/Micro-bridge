procedure asm_HPLAY;

{***********************************************************************

  FUNCTION:  ESTIMATE THE POTENTIAL WINNERS OF THE
             SPECIFIED SIDE (NS OR EW).

  INPUT:  NT_H_T09[0..3]           --- HAND TABLE FOR HPLAY
          NSUIT_H_T09[0..3,0..3]
          RNK_H_T09[0..3,0..3]
          TRK_H_T09
          LEAD_H_T09
          TSUIT_H_T09

          WSIDE_H_T09              --- WINNER COUNT SIDE.  0=NS, 1=EW
          TRUMP_H_T09[0..3]        --- NUMBER OF TRUMPS FOR RUFFIN EACH SIDE
          WSUIT_H_T09              --- WINNER SUIT NO. FOR NO-LOSE DISCARD
                                    4=NO DISCARD
          DSUIT_H_T09              --- DISCARDED SUIT NO, 4=NO DISCARD

          VOIDMK_[0..3,0..3]    --- VOIDMK(I,J): THE SUIT J OF SIDE I IS KNOWN
                                                 VOID ?  NO=0,  YES=1
          DECLS_
          SIDE_[0..3,0..3]      --- SIDE NO. TABLE
          ORSIDE_T09
          PLYSIDE_              --- PLAYER SIDE NO. (ORIGINAL)
          LEAD1ST_              --- LEADP AT SEARCH STARTING
          NTURN1ST_             --- NTURN AT SEARCH STARTING

          MUSTHRUF_H_T09[0..3]     --- HAVE TO RUFF BY HIGH CARD

          BFTYPE_T09[0..3]         --- BOTH FINESS TYPE. 0=NON BOTH FINESS SUIT
                                    1=AJ-KT TYPE, 2=KT-Q9 TYPE, 3=Q9-J8 TYPE
          BFTLEN_T09[0..3]         --- TOTAL NUMBER OF BOTH FINESS SUIT IN DECLARER SIDE
          BFKEY_T09[0..3]          --- 0=KEY CARD SIDE IS SAME AS PREVIOUS SAMPLE
                                    1=KEY CARD SIDE IS DIFFERENT FROM PREVIOUS SAMPLE


  OUTPUT: W0_H_T09                 --- NO-LOSE WINNERS
          WE0_H_T09                --- NO-LOSE WINNERS WHICH CAN NOT CASHED
                                    BECAUSE LACK OF ENTRY
          W0T_H_T09[0..1]          --- W0T(I): NO-LOSE WINNERS BY RUFF
                                            IN WINNER COUNT SIDE
                                            W0T(0)=N OR E, W0T(1)=S OR W
          W11_H_T09                --- 1-LOSE WINNERS
          W12_H_T09                --- 1-LOSE WINNERS
          LST11_H_T09              --- ESTABLISH SUIT NO FOR W11
          LST12_H_T09              --- ESTABLISH SUIT NO FOR W12
          LL11_H_T09               --- LOSER TYPE FOR W11
                                   -1=NEED TO CASH OPPONENT'S TRUMP.
                                    0=NO-LOSE WINNER OF OPPONENT OR RUFF
                                    1= 1-LOSE WINNER
                                    2= 2 OR MORE LOSE WINNER
                                    7=W11 IS 0.
          LL12_H_T09               --- LOSER TYPE FOR W12

          WS0_T09[0..3]            --- NO-LOSE WINNERS IN EACH SUITS
          WS1_T09[0..3]            --- 1-LOSE WINNERS IN EACH SUITS
          WS0T_T09[0..3]           --- NO-LOSE (POSSIBLE) WINNERS BY RUFF
                                    IN EACH SUITS
          W1T_T09[0..1,0..3]       --- W1T(J,I): 1-LOSE WINNERS BY RUFF
                                              OF SUIT I.
                                              J=1: RUFF BY N OR E
                                              J=2: RUFF BY S OR W

          WT0_T09                  --- NO-LOSE TRUMP WINNERS
          WT1_T09                  --- 1-LOSE TRUMP WINNERS
          WT2_T09                  --- 2-LOSE TRUMP WINNERS
          WT3_T09                  --- THE REST OF THE TRUMP WINNERS
          TRLOSE_T09               --- NUMBER OF TRUMP SUIT LOSER
          WR0_T09                  --- NO-LOSE TRUMP WINNERS IF NO RUFF
          WR1_T09                  --- 1-LOSE TRUMP WINNERS IF NO RUFF
          WR2_T09                  --- 2-LOSE TRUMP WINNERS IF NO RUFF
          WR3_T09                  --- THE REST OF THE TRUMP WINNERS
          WENT_T09                 --- REMAINING ENTRY FACTOR

          HRNT_T09                 --- NUMBER OF HIGH RUFF BY N
          HRST_T09                 --- NUMBER OF HIGH RUFF BY S

          WE0S1_H_T09, WE0S2_H_T09
          WE0X1_T09, WE0X2_T09
          TCASH_H_T09, FSWT_T09
          WE1_H_T09, W2FLG_H_T09

 *********************************************************************** }
begin
 asm

 { **** SEARCH HPLAY OUTPUT BUFFER **** }

{*** HASH CODE (BIT 15-0) ***********************************

     HC=((RNK_H[0,0] shl 7)  xor (RNK_H[0,1] shl 6)  xor
         (RNK_H[0,2] shl 5)  xor (RNK_H[0,3] shl 4)  xor
         (RNK_H[1,0] shl 23) xor (RNK_H[1,1] shl 22) xor
         (RNK_H[1,2] shl 21) xor (RNK_H[1,3] shl 20) xor
         (RNK_H[2,0] shl 3)  xor (RNK_H[2,1] shl 2)  xor
         (RNK_H[2,2] shl 1)  xor (RNK_H[2,3] shl 0)  xor
         (RNK_H[3,0] shl 19) xor (RNK_H[3,1] shl 18) xor
         (RNK_H[3,2] shl 17) xor (RNK_H[3,3] shl 16) xor
         (BFKEY[0]   shl 0)  xor (BFKEY[1]   shl 8)  xor
         (BFKEY[2]   shl 16) xor (BFKEY[3]   shl 24) xor
         (TRUMP_H[0] shl 1)  xor (TRUMP_H[1] shl 9)  xor
         (TRUMP_H[2] shl 17) xor (TRUMP_H[3] shl 25) xor
         (MUSTHRUF_H[0] shl 5)  xor (MUSTHRUF_H[1] shl 13) xor
         (MUSTHRUF_H[2] shl 21) xor (MUSTHRUF_H[3] shl 29)

     HASH CODE = HC(BIT 15-0) xor
                 (HC(BIT 23-16) shr 8) xor
                 (HC(BIT 31-24) xor
                 (LEAD_H shl 11) xor (TSUIT_H shl 8) xor
                 (WSIDE_H shl 7) xor (ORSIDE shl 6) xor
                 (WSUIT_H shl 3) xor (DSUIT_H)

*************************************************************}

  MOV   EAX, dword [RNK_H_T09]
  SHL   EAX,1
  XOR   EAX, dword [RNK_H_T09+8]
  SHL   EAX,1
  XOR   EAX, dword [RNK_H_T09+16]
  SHL   EAX,1
  XOR   EAX, dword [RNK_H_T09+24]
  SHL   EAX,1
  XOR   EAX, dword [RNK_H_T09+4]
  SHL   EAX,1
  XOR   EAX, dword [RNK_H_T09+12]
  SHL   EAX,1
  XOR   EAX, dword [RNK_H_T09+20]
  SHL   EAX,1
  XOR   EAX, dword [RNK_H_T09+28]
  XOR   EAX, dword [BFKEY_T09]
  MOV   EDX, dword [TRUMP_H_T09]
  SHL   EDX,1
  XOR   EAX,EDX
  MOV   EDX, dword [MUSTHRUF_H_T09]
  SHL   EDX,5
  XOR   EAX,EDX
  XOR   EDX,EDX
  MOV   DX,AX
  SHR   EAX,16
  XCHG  AL,AH
  XOR   DX,AX

  XOR   AX,AX
  MOV   AL,[LEAD_H_T09]
  SHL   AX,3
  XOR   AL,[TSUIT_H_T09]                  { TSUIT MAY BE CHANGED WHEN CALLED FROM BSIMULAT }
  SHL   AX,1
  XOR   AL,[WSIDE_H_T09]
  SHL   AX,1
  XOR   AL,[ORSIDE_T09]
  SHL   AX,3
  XOR   AL,[WSUIT_H_T09]
  SHL   AX,3
  XOR   AL,[DSUIT_H_T09]
  XOR   DX,AX

  XOR   EBX,EBX
  MOV   BX,DX
  SHL   EBX,7
  MOV   [BUFHPOINT_T09],EBX               { BUFHPOINT: POINTER TO BUFFER }

  MOV   AL, [LEAD_H_T09]
  MOV   AH, [TSUIT_H_T09]                 { TSUIT MAY BE CHANGED WHEN CALLED FROM BSIMULAT }
  CMP   word [EBX+BUFHPTAB1_T09],AX
  JNE   @BUFF_NEXT
  MOV   AL, [WSIDE_H_T09]
  MOV   AH, [ORSIDE_T09]
  CMP   word [EBX+BUFHPTAB1_T09+2],AX
  JNE   @BUFF_NEXT
  MOV   EAX, dword [RNK_H_T09]
  CMP   dword [EBX+BUFHPTAB1_T09+4],EAX
  JNE   @BUFF_NEXT
  MOV   EAX, dword [RNK_H_T09+4]
  CMP   dword [EBX+BUFHPTAB1_T09+8],EAX
  JNE   @BUFF_NEXT
  MOV   EAX, dword [RNK_H_T09+8]
  CMP   dword [EBX+BUFHPTAB1_T09+12],EAX
  JNE   @BUFF_NEXT
  MOV   EAX, dword [RNK_H_T09+12]
  CMP   dword [EBX+BUFHPTAB1_T09+16],EAX
  JNE   @BUFF_NEXT
  MOV   EAX, dword [RNK_H_T09+16]
  CMP   dword [EBX+BUFHPTAB1_T09+20],EAX
  JNE   @BUFF_NEXT
  MOV   EAX, dword [RNK_H_T09+20]
  CMP   dword [EBX+BUFHPTAB1_T09+24],EAX
  JNE   @BUFF_NEXT
  MOV   EAX, dword [RNK_H_T09+24]
  CMP   dword [EBX+BUFHPTAB1_T09+28],EAX
  JNE   @BUFF_NEXT
  MOV   EAX, dword [RNK_H_T09+28]
  CMP   dword [EBX+BUFHPTAB1_T09+32],EAX
  JNE   @BUFF_NEXT
  MOV   EAX, dword [TRUMP_H_T09]
  CMP   dword [EBX+BUFHPTAB1_T09+36],EAX
  JNE   @BUFF_NEXT
  MOV   EAX, dword [MUSTHRUF_H_T09]
  CMP   dword [EBX+BUFHPTAB1_T09+40],EAX
  JNE   @BUFF_NEXT
  MOV   EAX, dword [BFKEY_T09]
  CMP   dword [EBX+BUFHPTAB1_T09+44],EAX
  JNE   @BUFF_NEXT
  MOV   AL, [WSUIT_H_T09]
  MOV   AH, [DSUIT_H_T09]
  CMP   word [EBX+BUFHPTAB1_T09+48],AX
  JNE   @BUFF_NEXT
  MOV   AL, [DECLS_]                   { DECLS MAY BE CHANGED WHEN CALLED FROM BSIMULAT }
  CMP   byte [EBX+BUFHPTAB1_T09+50],AL
  JNE   @BUFF_NEXT

 {     *** HIT BUFFER 1 *** }

  CMP   [HPLAYCACHEOFF_],1
  JE    @BUFF_NOHIT                 { ==============> FOR HPLAY DEBUGGING }

  INC   [HPLAY_HIT1_T09]
  MOV   AX, word [EBX+BUFHPTAB1_T09+60]
  MOV   [W0_H_T09],AL
  MOV   [WE0_H_T09],AH
  MOV   AX, word [EBX+BUFHPTAB1_T09+62]
  MOV   word [W0T_H_T09],AX
  MOV   AX, word [EBX+BUFHPTAB1_T09+64]
  MOV   [W11_H_T09],AL
  MOV   [W12_H_T09],AH
  MOV   AX, word [EBX+BUFHPTAB1_T09+66]
  MOV   [LST11_H_T09],AL
  MOV   [LST12_H_T09],AH
  MOV   AX, word [EBX+BUFHPTAB1_T09+68]
  MOV   [LL11_H_T09],AL
  MOV   [LL12_H_T09],AH
  MOV   EAX, dword [EBX+BUFHPTAB1_T09+70]
  MOV   dword [WS0_T09],EAX
  MOV   EAX, dword [EBX+BUFHPTAB1_T09+74]
  MOV   dword [WS1_T09],EAX
  MOV   EAX, dword [EBX+BUFHPTAB1_T09+78]
  MOV   dword [WS0T_T09],EAX
  MOV   EAX, dword [EBX+BUFHPTAB1_T09+82]
  MOV   dword [W1T_T09],EAX
  MOV   EAX, dword [EBX+BUFHPTAB1_T09+86]
  MOV   dword [W1T_T09+4],EAX
  MOV   AX, word [EBX+BUFHPTAB1_T09+90]
  MOV   [WT0_T09],AL
  MOV   [WT1_T09],AH
  MOV   AX, word [EBX+BUFHPTAB1_T09+92]
  MOV   [WT2_T09],AL
  MOV   [WT3_T09],AH
  MOV   AX, word [EBX+BUFHPTAB1_T09+94]
  MOV   [WR0_T09],AL
  MOV   [WR1_T09],AH
  MOV   AX, word [EBX+BUFHPTAB1_T09+96]
  MOV   [WR2_T09],AL
  MOV   [WR3_T09],AH
  MOV   AX, word [EBX+BUFHPTAB1_T09+98]
  MOV   [TRLOSE_T09],AL
  MOV   [WENT_T09],AH
  MOV   AX, word [EBX+BUFHPTAB1_T09+100]
  MOV   [HRNT_T09],AL
  MOV   [HRST_T09],AH
  MOV   AX, word [EBX+BUFHPTAB1_T09+102]
  MOV   [WE0S1_H_T09],AL
  MOV   [WE0S2_H_T09],AH
  MOV   AX, word [EBX+BUFHPTAB1_T09+104]
  MOV   [WE0X1_T09],AL
  MOV   [WE0X2_T09],AH
  MOV   AX, word [EBX+BUFHPTAB1_T09+106]
  MOV   [TCASH_H_T09],AL
  MOV   [FSWT_T09],AH
  MOV   AX, word [EBX+BUFHPTAB1_T09+108]
  MOV   [WE1_H_T09],AL
  MOV   [W2FLG_H_T09],AH
  XOR   EBX,EBX
  RET

 { TRY 2ND BUFFER }

@BUFF_NEXT:
  MOV   AL, [LEAD_H_T09]
  MOV   AH, [TSUIT_H_T09]
  CMP   word [EBX+BUFHPTAB2_T09],AX
  JNE   @BUFF_NOHIT
  MOV   AL, [WSIDE_H_T09]
  MOV   AH, [ORSIDE_T09]
  CMP   word [EBX+BUFHPTAB2_T09+2],AX
  JNE   @BUFF_NOHIT
  MOV   EAX, dword [RNK_H_T09]
  CMP   dword [EBX+BUFHPTAB2_T09+4],EAX
  JNE   @BUFF_NOHIT
  MOV   EAX, dword [RNK_H_T09+4]
  CMP   dword [EBX+BUFHPTAB2_T09+8],EAX
  JNE   @BUFF_NOHIT
  MOV   EAX, dword [RNK_H_T09+8]
  CMP   dword [EBX+BUFHPTAB2_T09+12],EAX
  JNE   @BUFF_NOHIT
  MOV   EAX, dword [RNK_H_T09+12]
  CMP   dword [EBX+BUFHPTAB2_T09+16],EAX
  JNE   @BUFF_NOHIT
  MOV   EAX, dword [RNK_H_T09+16]
  CMP   dword [EBX+BUFHPTAB2_T09+20],EAX
  JNE   @BUFF_NOHIT
  MOV   EAX, dword [RNK_H_T09+20]
  CMP   dword [EBX+BUFHPTAB2_T09+24],EAX
  JNE   @BUFF_NOHIT
  MOV   EAX, dword [RNK_H_T09+24]
  CMP   dword [EBX+BUFHPTAB2_T09+28],EAX
  JNE   @BUFF_NOHIT
  MOV   EAX, dword [RNK_H_T09+28]
  CMP   dword [EBX+BUFHPTAB2_T09+32],EAX
  JNE   @BUFF_NOHIT
  MOV   EAX, dword [TRUMP_H_T09]
  CMP   dword [EBX+BUFHPTAB2_T09+36],EAX
  JNE   @BUFF_NOHIT
  MOV   EAX, dword [MUSTHRUF_H_T09]
  CMP   dword [EBX+BUFHPTAB2_T09+40],EAX
  JNE   @BUFF_NOHIT
  MOV   EAX, dword [BFKEY_T09]
  CMP   dword [EBX+BUFHPTAB2_T09+44],EAX
  JNE   @BUFF_NOHIT
  MOV   AL, [WSUIT_H_T09]
  MOV   AH, [DSUIT_H_T09]
  CMP   word [EBX+BUFHPTAB2_T09+48],AX
  JNE   @BUFF_NOHIT
  MOV   AL, [DECLS_]
  CMP   byte [EBX+BUFHPTAB2_T09+50],AL
  JNE   @BUFF_NOHIT

 {     *** HIT BUFFER 2 *** }

  CMP   [HPLAYCACHEOFF_],1
  JE    @BUFF_NOHIT                 { ==============> FOR HPLAY DEBUGGING }

  INC   [HPLAY_HIT2_T09]
  MOV   AX, word [EBX+BUFHPTAB2_T09+60]
  MOV   [W0_H_T09],AL
  MOV   [WE0_H_T09],AH
  MOV   AX, word [EBX+BUFHPTAB2_T09+62]
  MOV   word [W0T_H_T09],AX
  MOV   AX, word [EBX+BUFHPTAB2_T09+64]
  MOV   [W11_H_T09],AL
  MOV   [W12_H_T09],AH
  MOV   AX, word [EBX+BUFHPTAB2_T09+66]
  MOV   [LST11_H_T09],AL
  MOV   [LST12_H_T09],AH
  MOV   AX, word [EBX+BUFHPTAB2_T09+68]
  MOV   [LL11_H_T09],AL
  MOV   [LL12_H_T09],AH
  MOV   EAX, dword [EBX+BUFHPTAB2_T09+70]
  MOV   dword [WS0_T09],EAX
  MOV   EAX, dword [EBX+BUFHPTAB2_T09+74]
  MOV   dword [WS1_T09],EAX
  MOV   EAX, dword [EBX+BUFHPTAB2_T09+78]
  MOV   dword [WS0T_T09],EAX
  MOV   EAX, dword [EBX+BUFHPTAB2_T09+82]
  MOV   dword [W1T_T09],EAX
  MOV   EAX, dword [EBX+BUFHPTAB2_T09+86]
  MOV   dword [W1T_T09+4],EAX
  MOV   AX, word [EBX+BUFHPTAB2_T09+90]
  MOV   [WT0_T09],AL
  MOV   [WT1_T09],AH
  MOV   AX, word [EBX+BUFHPTAB2_T09+92]
  MOV   [WT2_T09],AL
  MOV   [WT3_T09],AH
  MOV   AX, word [EBX+BUFHPTAB2_T09+94]
  MOV   [WR0_T09],AL
  MOV   [WR1_T09],AH
  MOV   AX, word [EBX+BUFHPTAB2_T09+96]
  MOV   [WR2_T09],AL
  MOV   [WR3_T09],AH
  MOV   AX, word [EBX+BUFHPTAB2_T09+98]
  MOV   [TRLOSE_T09],AL
  MOV   [WENT_T09],AH
  MOV   AX, word [EBX+BUFHPTAB2_T09+100]
  MOV   [HRNT_T09],AL
  MOV   [HRST_T09],AH
  MOV   AX, word [EBX+BUFHPTAB2_T09+102]
  MOV   [WE0S1_H_T09],AL
  MOV   [WE0S2_H_T09],AH
  MOV   AX, word [EBX+BUFHPTAB2_T09+104]
  MOV   [WE0X1_T09],AL
  MOV   [WE0X2_T09],AH
  MOV   AX, word [EBX+BUFHPTAB2_T09+106]
  MOV   [TCASH_H_T09],AL
  MOV   [FSWT_T09],AH
  MOV   AX, word [EBX+BUFHPTAB2_T09+108]
  MOV   [WE1_H_T09],AL
  MOV   [W2FLG_H_T09],AH
  XOR   EBX,EBX
  RET

@BUFF_NOHIT:
  INC   [HPLAY_NOHIT_T09]
  CMP   word [EBX+BUFHPTAB1_T09],$FFFF
  JE    @BUFF_NOHIT5

{ MOV BUFFER 1 TO BUFFER 2 }

  MOV   EAX, dword [EBX+BUFHPTAB1_T09]
  MOV   dword [EBX+BUFHPTAB2_T09],EAX
  MOV   EAX, dword [EBX+BUFHPTAB1_T09+4]
  MOV   dword [EBX+BUFHPTAB2_T09+4],EAX
  MOV   EAX, dword [EBX+BUFHPTAB1_T09+8]
  MOV   dword [EBX+BUFHPTAB2_T09+8],EAX
  MOV   EAX, dword [EBX+BUFHPTAB1_T09+12]
  MOV   dword [EBX+BUFHPTAB2_T09+12],EAX
  MOV   EAX, dword [EBX+BUFHPTAB1_T09+16]
  MOV   dword [EBX+BUFHPTAB2_T09+16],EAX
  MOV   EAX, dword [EBX+BUFHPTAB1_T09+20]
  MOV   dword [EBX+BUFHPTAB2_T09+20],EAX
  MOV   EAX, dword [EBX+BUFHPTAB1_T09+24]
  MOV   dword [EBX+BUFHPTAB2_T09+24],EAX
  MOV   EAX, dword [EBX+BUFHPTAB1_T09+28]
  MOV   dword [EBX+BUFHPTAB2_T09+28],EAX
  MOV   EAX, dword [EBX+BUFHPTAB1_T09+32]
  MOV   dword [EBX+BUFHPTAB2_T09+32],EAX
  MOV   EAX, dword [EBX+BUFHPTAB1_T09+36]
  MOV   dword [EBX+BUFHPTAB2_T09+36],EAX
  MOV   EAX, dword [EBX+BUFHPTAB1_T09+40]
  MOV   dword [EBX+BUFHPTAB2_T09+40],EAX
  MOV   EAX, dword [EBX+BUFHPTAB1_T09+44]
  MOV   dword [EBX+BUFHPTAB2_T09+44],EAX
  MOV   EAX, dword [EBX+BUFHPTAB1_T09+48]
  MOV   dword [EBX+BUFHPTAB2_T09+48],EAX

  MOV   EAX, dword [EBX+BUFHPTAB1_T09+60]
  MOV   dword [EBX+BUFHPTAB2_T09+60],EAX
  MOV   EAX, dword [EBX+BUFHPTAB1_T09+64]
  MOV   dword [EBX+BUFHPTAB2_T09+64],EAX
  MOV   EAX, dword [EBX+BUFHPTAB1_T09+68]
  MOV   dword [EBX+BUFHPTAB2_T09+68],EAX
  MOV   EAX, dword [EBX+BUFHPTAB1_T09+72]
  MOV   dword [EBX+BUFHPTAB2_T09+72],EAX
  MOV   EAX, dword [EBX+BUFHPTAB1_T09+76]
  MOV   dword [EBX+BUFHPTAB2_T09+76],EAX
  MOV   EAX, dword [EBX+BUFHPTAB1_T09+80]
  MOV   dword [EBX+BUFHPTAB2_T09+80],EAX
  MOV   EAX, dword [EBX+BUFHPTAB1_T09+84]
  MOV   dword [EBX+BUFHPTAB2_T09+84],EAX
  MOV   EAX, dword [EBX+BUFHPTAB1_T09+88]
  MOV   dword [EBX+BUFHPTAB2_T09+88],EAX
  MOV   EAX, dword [EBX+BUFHPTAB1_T09+92]
  MOV   dword [EBX+BUFHPTAB2_T09+92],EAX
  MOV   EAX, dword [EBX+BUFHPTAB1_T09+96]
  MOV   dword [EBX+BUFHPTAB2_T09+96],EAX
  MOV   EAX, dword [EBX+BUFHPTAB1_T09+100]
  MOV   dword [EBX+BUFHPTAB2_T09+100],EAX
  MOV   EAX, dword [EBX+BUFHPTAB1_T09+104]
  MOV   dword [EBX+BUFHPTAB2_T09+104],EAX
  MOV   EAX, dword [EBX+BUFHPTAB1_T09+108]
  MOV   dword [EBX+BUFHPTAB2_T09+108],EAX

@BUFF_NOHIT5:
  MOV   AL, [LEAD_H_T09]
  MOV   AH, [TSUIT_H_T09]
  MOV   word [EBX+BUFHPTAB1_T09],AX
  MOV   AL, [WSIDE_H_T09]
  MOV   AH, [ORSIDE_T09]
  MOV   word [EBX+BUFHPTAB1_T09+2],AX
  MOV   EAX, dword [RNK_H_T09]
  MOV   dword [EBX+BUFHPTAB1_T09+4],EAX
  MOV   EAX, dword [RNK_H_T09+4]
  MOV   dword [EBX+BUFHPTAB1_T09+8],EAX
  MOV   EAX, dword [RNK_H_T09+8]
  MOV   dword [EBX+BUFHPTAB1_T09+12],EAX
  MOV   EAX, dword [RNK_H_T09+12]
  MOV   dword [EBX+BUFHPTAB1_T09+16],EAX
  MOV   EAX, dword [RNK_H_T09+16]
  MOV   dword [EBX+BUFHPTAB1_T09+20],EAX
  MOV   EAX, dword [RNK_H_T09+20]
  MOV   dword [EBX+BUFHPTAB1_T09+24],EAX
  MOV   EAX, dword [RNK_H_T09+24]
  MOV   dword [EBX+BUFHPTAB1_T09+28],EAX
  MOV   EAX, dword [RNK_H_T09+28]
  MOV   dword [EBX+BUFHPTAB1_T09+32],EAX
  MOV   EAX, dword [TRUMP_H_T09]
  MOV   dword [EBX+BUFHPTAB1_T09+36],EAX
  MOV   EAX, dword [MUSTHRUF_H_T09]
  MOV   dword [EBX+BUFHPTAB1_T09+40],EAX
  MOV   EAX, dword [BFKEY_T09]
  MOV   dword [EBX+BUFHPTAB1_T09+44],EAX
  MOV   AL, [WSUIT_H_T09]
  MOV   AH, [DSUIT_H_T09]
  MOV   word [EBX+BUFHPTAB1_T09+48],AX
  MOV   AL, [DECLS_]
  MOV   byte [EBX+BUFHPTAB1_T09+50],AL
  XOR   EBX,EBX

 {         **** SET FINESS ****   [ INITIALIZE  A ] }

  XOR   BX,BX
  MOV   BL,[LEAD1ST_]
  SHL   BX,2
  ADD   BL,[NTURN1ST_]
  MOV   AL, byte [EBX+SIDE_]        { AL: SIDE NO. OF NTURN1ST }
  SHR   AL,1
  MOV   AH,[WSIDE_H_T09]
  XOR   AH,[ORSIDE_T09]                { AH: WINNER COUNT SIDE (ORIGINAL). }
  CMP   AL,AH                       { NTURN IS WINNER COUNT SIDE ? }
  JNE   @FIN5
  MOV   AL,[DECLS_]
  SHR   AL,1
  CMP   AL,AH                       { DEFENDER IS WINNER COUNT SIDE ? }
  JE    @FIN5
  MOV   [FINESS_T09],0                 { DOES NOT COUNT FINESS WINNERS ONLY WHEN }
  JMP   @INIT0                      { NTURN IS DEFENDER AND COUNTS WINNERS    }

@FIN5:
  MOV   [FINESS_T09],1                 { COUNT FINESS WINNERS WHEN           }
                                    { NTURN IS DECLARER OR                }
                                    { NTURN IS DEFENDER AND COUNTS LOSERS }

 {         **** INITIALIZE ****    [ INITIALIZE  B ] }

@INIT0:
  MOV   [ITER_T09],0                   { ITER=0 }
  MOV   [HRN_T09],0                    { HRN=0 }
  MOV   [HRS_T09],0                    { HRS=0 }
  MOV   [WE1_H_T09],0                  { WE1=0 }
  MOV   [WR1NOENT_T09],0               { WR1NOENT=0 }
  MOV   [WE0S1_H_T09],4                { WE0S1=4 }
  MOV   [WE0S2_H_T09],4                { WE0S2=4 }
  MOV   word [MAXRUF_T09],$D0D         { MAXRUF(N)=13, MAXRUF(S)=13 }
  MOV   [TSINDEX_T09],$FFFFFFFF        { CLEAR SPECIAL SUIT INDEX }
  MOV   [WSINDEX_T09],$FFFFFFFF
  MOV   [DSINDEX_T09],$FFFFFFFF
  MOV   [ESTINDEX_T09],$FFFFFFFF
  MOV   AL,[LEAD_H_T09]
  MOV   [LEAD_ORG_T09],AL               { LEAD_ORG=LEAD }

 {         SET WINNER COUNT SIDE TO NS. }

  MOV   AL,[WSIDE_H_T09]
  AND   AL,AL                       { WSIDE=NS ? }
  JNZ   @INIT1
  JMP   @X1
 {                                  CHANGE NSUIT & RNK }
@INIT1:
  MOV   CX,3
@INIT2:
  MOV   SI,CX
  SAL   SI,2                        { SI: 4*CX }
  MOV   AX, word [ESI+NSUIT_H_T09]
  XCHG  AL,AH
  XCHG  AX, word [ESI+NSUIT_H_T09+2]
  MOV   word [ESI+NSUIT_H_T09],AX

  SAL   SI,1                        { SI: 8*CX }
  MOV   AX, word [ESI+RNK_H_T09]
  XCHG  AX, word [ESI+RNK_H_T09+6]
  MOV   BX, word [ESI+RNK_H_T09+2]
  XCHG  BX, word [ESI+RNK_H_T09+4]
  MOV   word [ESI+RNK_H_T09+2],AX
  MOV   word [ESI+RNK_H_T09],BX
  DEC   CX
  JNS   @INIT2
 {                                  CHANGE TRUMP SUIT }
  MOV   AX, word [TRUMP_H_T09]
  XCHG  AL,AH
  XCHG  AX, word [TRUMP_H_T09+2]
  MOV   word [TRUMP_H_T09],AX

  MOV   AX, word [MUSTHRUF_H_T09]
  XCHG  AL,AH
  XCHG  AX, word [MUSTHRUF_H_T09+2]
  MOV   word [MUSTHRUF_H_T09],AX
 {                                  CHANGE LEAD }
  CMP   [LEAD_H_T09],1
  JG    @INIT5
  JE    @INIT3
  MOV   [LEAD_H_T09],3
  JMP   @X1

@INIT3:
  MOV   [LEAD_H_T09],2
  JMP   @X1
@INIT5:
  SUB   [LEAD_H_T09],2

 {         **** SET HIGH-RUFF ****    [ INITIALIZE  C ] }

@X1:
  CMP   [TSUIT_H_T09],4                { TRUMP CONTRACT ? }
  JE    @A0
  CMP   byte [MUSTHRUF_H_T09],$FF      { MUSTHRUF(0)=-1 ? }
  JNE   @X1_1
  MOV   byte [MUSTHRUF_H_T09],0
  MOV   byte [MUSTHRUF_H_T09+1],0
  JMP   @A0

@X1_1:
  MOV   [OPPTOPTR_T09],0
  XOR   BX,BX
  MOV   BL,[TSUIT_H_T09]
  SHL   BX,3
  MOV   AX, word [EBX+RNK_H_T09+4]
  OR    AX, word [EBX+RNK_H_T09+6]
  CMP   AX,1
  JNE   @X1_1_1
  MOV   [OPPTOPTR_T09],1               { OPPTOPTR=1 IF OPP HAS ONLY ONE TOP TRUMP }

@X1_1_1:
  XOR   BX,BX
  MOV   BL,[TSUIT_H_T09]
  XOR   AX,AX
  MOV   AL, byte [EBX+NT_H_T09]
  MOV   [NT_S_T09],AX
  SHL   BX,3
  MOV   EAX, dword [EBX+RNK_H_T09]
  MOV   dword [RN_T09],EAX

  PUSH  BX
  CALL  asm_NTWLCL
  POP   BX                          { BX: POINTER TO TRUMP SUIT HOLDING. }

  CMP   byte [NTL_T09],1               { NTL0 ? }
  JL    @X1_3
  JE    @X1_2
  JMP   @A0

@X1_2:
  XOR   DL,DL                       { DL=1: IF BOTH N AND S HAVE TRUMPS AND }
  CMP   word [EBX+RNK_H_T09],0         {       OPP. HAS ONLY ONE TRUMP ?       }
  JE    @X1_2_1
  CMP   word [EBX+RNK_H_T09+2],0
  JE    @X1_2_1
  MOV   AX, word [EBX+RNK_H_T09+4]
  OR    AX, word [EBX+RNK_H_T09+6]
  CMP   AX,1
  JNE   @X1_2_1
  MOV   DL,1

@X1_2_1:
  MOV   AX, word [EBX+RNK_H_T09]
  AND   AX, word [NTWMASK_T09+2]
  CALL  @COUNT
  TEST  word [EBX+RNK_H_T09+4],1       { ALPHA1=1 IF EAST HAS TOP TRUMP }
  JZ    @X1_2_3
  CMP   DL,1
  JE    @X1_2_3
  DEC   CL
  JNS   @X1_2_3
  XOR   CL,CL

@X1_2_3:
  MOV   [HRN_T09],CL                   { HRN=(NORTH'S 2ND WINNERS)-ALPHA1 }
  MOV   AX, word [EBX+RNK_H_T09+2]
  AND   AX, word [NTWMASK_T09+2]
  CALL  @COUNT
  TEST  word [EBX+RNK_H_T09+6],1       { BETA1=1 IF WEST HAS TOP TRUMP }
  JZ    @X1_2_4
  CMP   DL,1
  JE    @X1_2_4
  DEC   CL
  JNS   @X1_2_4
  XOR   CL,CL

@X1_2_4:
  MOV   [HRS_T09],CL                   { HRS=(SOUTH'S 2ND WINNERS)-BETA1 }
  JMP   @X1_7

@X1_3:
  MOV   AX, word [EBX+RNK_H_T09]
  AND   AX, word [NTWMASK_T09]
  CALL  @COUNT
  MOV   [HRN_T09],CL                   { HRN=(NORTH'S 1ST WINNERS) }
  MOV   AX, word [EBX+RNK_H_T09+2]
  AND   AX, word [NTWMASK_T09]
  CALL  @COUNT
  MOV   [HRS_T09],CL                   { HRS=(SOUTH'S 1ST WINNERS) }

  CMP   byte [NTL_T09+1],1             { NTL1=1 ? }
  JNE   @X1_6

 {================================ 00/4/23 COMMENTED =================== }
(*
                                    { NTL1 IS NOT CASHABLE ? }
  SHR   BX,1
  MOV   DX, word [EBX+NSUIT_H_T09+2]
  SHL   BX,1
  MOV   AX, word [EBX+RNK_H_T09+4]
  AND   AX,[NTL1MASK]               { EAST HAS NTL1? }
  JNZ   @X1_4
  MOV   DL,DH                       { DL: TRUMP LENGTH OF THE NLT1 SIDE. }

@X1.4:
  CMP   [NTW0],DL                   { NTW0>=LENGTH OF THE NLT1 SIDE }
  JGE   @X1_7                       { NTL1 IS CASHABLE. }
*)
 {================================ 00/12/11 ADDED ======================= }

  SHR   BX,1
  MOV   DL, byte [EBX+NSUIT_H_T09+2]
  ADD   DL, byte [EBX+NSUIT_H_T09+3]
  SHL   BX,1
  CMP   DL,1                        { NTL1 IS SINGLETON ? }
  JE    @X1_6

 {======================================================================= }

  MOV   AX, word [EBX+RNK_H_T09]
  AND   AX, word [NTWMASK_T09+2]
  CALL  @COUNT
  CMP   CL, byte [TRUMP_H_T09]
  JLE   @X1_4_2
  MOV   CL, byte [TRUMP_H_T09]

@X1_4_2:
  MOV   AX, word [EBX+RNK_H_T09+4]
  AND   AX, word [NTLMASK_T09+2]       { ALPHA2=1 IF EAST HAS NTL1? }
  JZ    @X1_4_3
  DEC   CL
  JNS   @X1_4_3
  XOR   CL,CL

@X1_4_3:
  ADD   [HRN_T09],CL                   { HRN=(NORTH'S 1ST WINNERS)+          }
  MOV   AX, word [EBX+RNK_H_T09+2]     {     min(2ND WINNERS,TRUMP(N))-ALPHA2}
  AND   AX, word [NTWMASK_T09+2]
  CALL  @COUNT
  CMP   CL, byte [TRUMP_H_T09+1]
  JLE   @X1_4_5
  MOV   CL, byte [TRUMP_H_T09+1]

@X1_4_5:
  MOV   AX, word [EBX+RNK_H_T09+6]
  AND   AX, word [NTLMASK_T09+2]       { BETA2=1 IF WEST HAS NTL1? }
  JZ    @X1_4_6
  DEC   CL
  JNS   @X1_4_6
  XOR   CL,CL

@X1_4_6:
  ADD   [HRS_T09],CL                   { HRS=(SOUTH'S 1ST WINNERS)+         }
  JMP   @X1_7                       {     min(2ND WINNERS,TRUMP(S))-BETA2}

@X1_6:
  CMP   [HRN_T09],1
  JE    @X1_6_1
  JG    @X1_7
  CMP   [HRS_T09],1
  JNE   @X1_7
  MOV   [HRS_T09],0                    { HRS=0 IF HRS=1 AND HRN=0 }
  JMP   @X1_7

@X1_6_1:
  CMP   [HRS_T09],0
  JNE   @X1_7
  MOV   [HRN_T09],0                    { HRN=0 IF HRS=0 AND HRN=1 }

@X1_7:
  MOV   AL, byte [TRUMP_H_T09]
  CMP   [HRN_T09],AL
  JLE   @X1_8
  MOV   [HRN_T09],AL                   { HRN=min(HRN,TRUMP(N)) }

@X1_8:
  MOV   AL, byte [TRUMP_H_T09+1]
  CMP   [HRS_T09],AL
  JLE   @X1_9
  MOV   [HRS_T09],AL                   { HRS=min(HRS,TRUMP(S)) }

@X1_9:
  JMP   @A0

 {     **  CARD COUNT  **      INPUT   AX: CARD HOLDING }
 {                             OUTPUT  CX: NUMBER OF CARDS. }

@COUNT:
  MOV   CH,12
  XOR   CL,CL

@COUNT_1:
  SHR   AL,1
  JNC   @COUNT_2
  INC   CL

@COUNT_2:
  DEC   CH
  JNS   @COUNT_1
  XOR   CH,CH
  RET

 {         **** CALCULATE THE WINNERS AND ENTRYS OF EACH SUIT **** }

@A0:
  MOV   [AFTERRUF_T09],0               { AFTERRUF=0 }
  MOV   [POVT1N_T09],4                 { POVT1N=4 }
  MOV   [POVT1S_T09],4                 { POVT1S=4 }
  MOV   [POVT2N_T09],4                 { POVT2N=4 }
  MOV   [POVT2S_T09],4                 { POVT2S=4 }
  MOV   [FSWT_T09],0                   { FSWT=0 }
  MOV   [TOPWT_T09],0                  { TOPWT=0 }
  MOV   [W2FLG_H_T09],0                { W2FLG=0 }
  MOV   EAX, dword [TRUMP_H_T09]       { SET TRUMPN }
  MOV   dword [TRUMP_S_T09],EAX
  MOV   [RUFFBYE_T09],0                { RUFFBYE=0 }
  MOV   [RUFFBYW_T09],0                { RUFFBYW=0 }

  MOV   AL,[HRN_T09]                   { HRWN=HRN }
  MOV   [HRWN_H_T09],AL
  MOV   AL,[HRS_T09]                   { HRWS=HRS }
  MOV   [HRWS_H_T09],AL
  MOV   [HRNT_T09],0                   { HRNT=0 }
  MOV   [HRST_T09],0                   { HRST=0 }
  MOV   [TRENTN_T09],0                 { TRENTN=0 }
  MOV   [TRENTS_T09],0                 { TRENTS=0 }
  MOV   AL,[LEAD_H_T09]
  CMP   AL,1
  JLE   @A0_0
  MOV   AL,7

@A0_0:
  MOV   [CLSR_T09],AL                  { CLSR=CURRENT LEAD SIDE }
  XOR   AX,AX
  MOV   word [W0T_H_T09],AX            { INITIALIZE W0T(N), W0T(S), }
  MOV   word [W0TORG_T09],AX           { INITIALIZE W0TORG(N), W0TORG(S), }
  MOV   word [WS0T_T09],AX             {            WS0T(4)         }
  MOV   word [WS0T_T09+2],AX
  MOV   word [GE0T_T09],AX             {            GE0NT, GE0ST, }
  MOV   [GE0COMT_T09],AL               {            GE0COMT, }
  MOV   [EPT_T09],AL                   {            EPT }
  MOV   [GEPT_T09],AL                  {            GEPT }
  MOV   [KENT_T09],AL                  {            KENT }
  MOV   [KEST_T09],AL                  {            KEST }
  MOV   [TENT_T09],AL                  {            TENT }
  MOV   [TEST_T09],AL                  {            TEST }
  MOV   word [BLOCK_T09],AX            {            BLOCKN, BLOCKS }
  MOV   [W1TNTOT_T09],AL               {            W1TNTOT }
  MOV   [W1TSTOT_T09],AH               {            W1TSTOT }

  MOV   BX,3                        { SET LOOP COUNTER. }
  MOV   ESI,C_SPLEN_
  SAL   ESI,1
  ADD   ESI,C_SPLEN_
  ADD   ESI, offset SPOUT_T09          { SI: SPOUT+3*C.SPLEN }

 {         ** LOOP A   BX = 3 TO 0 ** }

@A0_1:
  SAL   BX,2
  MOV   dword [EBX+INDEX_T09],ESI
  SAR   BX,2
 {                                  SAVE SPECIAL SUIT INDEX }
  CMP   [WSUIT_H_T09],BL
  JNE   @A0_1_1
  MOV   [WSINDEX_T09],ESI
  JMP   @A0_1_3

@A0_1_1:
  CMP   [DSUIT_H_T09],BL
  JNE   @A0_1_2
  MOV   [DSINDEX_T09],ESI
  JMP   @A0_1_3

@A0_1_2:
  CMP   [TSUIT_H_T09],BL
  JNE   @A0_1_3
  MOV   [TSINDEX_T09],ESI

@A0_1_3:
  CMP   [ITER_T09],0                   { ITER=0 ? }
  JNE   @A0_3
  MOV   word [ME0_T09],$A0A            { ME0N=10, ME0S=10 }
  MOV   AL,[CLSR_T09]
  MOV   [CLS_T09],AL                   { CLS=CURRENT LEAD SIDE }
  JMP   @A0_4

@A0_3:
  MOV   AX, word [ESI+C_E0N_]
  ADD   AL, byte [ESI+C_REN_]
  JGE   @A0_3_1
  XOR   AL,AL

@A0_3_1:
  ADD   AH, byte [ESI+C_RES_]
  JGE   @A0_3_2
  XOR   AH,AH

@A0_3_2:
  ADD   AL, byte [EBX+E0NADJST_T09]
  ADD   AH, byte [EBX+E0SADJST_T09]
  MOV   word [ME0_T09],AX              { ME0S=max(E0N(I)+REN(I),0)+E0NADJST(I) }
  MOV   AL, byte [ESI+C_CLS_]       { ME0S=max(E0S(I)+RES(I),0)+E0SADJST(I) }
  MOV   [CLS_T09],AL                   { CLS=CLS(I) }
                                    { SET NT.S & TRS }
  CMP   AL,6                        { CLS="SEMI-OFF" ? }
  JNE   @A0_4
  CMP   word [ESI+C_E0N_],0         { E0N(I)=0 AND E0S(I)=0 ? }
  JE    @A0_3_3
  MOV   [CLS_T09],7                    { CLS="OFF" }
  JMP   @A0_4

@A0_3_3:
  MOV   AL,[CLSR_T09]
  MOV   [CLS_T09],AL                   { CLS = CURRENT LEAD SIDE }
  MOV   word [TRUMP_S_T09],0           { TRUMPN=TRUMPS=0 }

@A0_4:
  XOR   AX,AX
  MOV   AL, byte [EBX+NT_H_T09]
  MOV   [NT_S_T09],AX
  MOV   AL,[HRWN_H_T09]
  MOV   AH,[HRWS_H_T09]
  MOV   word [HRW_S_T09],AX

  CMP   BL,[TSUIT_H_T09]
  JNE   @A0_5
  MOV   [TRS_T09],1
  MOV   dword [TRUMP_S_T09],0
  MOV   word [HRW_S_T09],0
  JMP   @A0_6

@A0_5:
  MOV   [TRS_T09],0

@A0_6:
  MOV   DI,BX                       { SAVE BX }
  SHL   BX,2
  MOV   AL,[WSIDE_H_T09]
  XOR   AL,[ORSIDE_T09]
  ADD   BL,AL
  ADD   BL,AL
  CMP   byte [EBX+VOIDMK_],0
  JNE   @A0_7
  INC   BX
  CMP   byte [EBX+VOIDMK_],0
  JNE   @A0_7
  MOV   AL,[FINESS_T09]
  MOV   [FINESSE_T09],AL
  MOV   [FINESSW_T09],AL
  MOV   BX,DI
  JMP   @A0_7_1

@A0_7:
  MOV   [FINESSE_T09],0
  MOV   [FINESSW_T09],0
  MOV   BX,DI

 {                               ** COPY NN & RN ** }

@A0_7_1:
  SAL   BX,2
  MOV   EAX, dword [EBX+NSUIT_H_T09]   { NSUIT+4*BX -> NN }
  MOV   dword [NN_T09],EAX

  SAL   BX,1
  MOV   EAX, dword [EBX+RNK_H_T09]     { RNK+8*BX -> RN }
  MOV   dword [RN_T09],EAX
  MOV   EAX, dword [EBX+RNK_H_T09+4]
  MOV   dword [RN_T09+4],EAX
  SHR   BX,3
  PUSH  ESI                         { SAVE ESI, BX }
  PUSH  BX
  XOR   ESI,ESI

  CMP   [AFTERRUF_T09],1               { AFTERRUF=1 ? }
  JE    @A0_7_2
  JMP   @A0_8

 {                               ** DELETE RUFF CARD FROM TRUMP SUIT ** }

@A0_7_2:                            { MODIFY HIGH RUFF CONDITION }
  MOV   AL, byte [W0T_H_T09]
  ADD   AL,[W1TNTOT_T09]
  CMP   AL, byte [MUSTHRUF_H_T09]
  JLE   @A0_7_2B
  MOV   AL, byte [MUSTHRUF_H_T09]

@A0_7_2B:
  CMP   [HRNT_T09],AL                  { HRNT=max(HRNT, min(MUSTHRUF(N),W0T(N)+W1TNTOT)) }
  JGE   @A0_7_2C
  MOV   [HRNT_T09],AL

@A0_7_2C:
  MOV   AL, byte [W0T_H_T09+1]
  ADD   AL,[W1TSTOT_T09]
  CMP   AL, byte [MUSTHRUF_H_T09+1]
  JLE   @A0_7_2D
  MOV   AL, byte [MUSTHRUF_H_T09+1]

@A0_7_2D:
  CMP   [HRST_T09],AL                  { HRST=max(HRST, min(MUSTHRUF(S),W0T(S)+W1TSTOT)) }
  JGE   @A0_7_2E
  MOV   [HRST_T09],AL

@A0_7_2E:
  XOR   BX,BX
  MOV   BL,[TSUIT_H_T09]
  SHL   BX,2
  MOV   CX, word [EBX+NSUIT_H_T09+2]
  CMP   CH,CL
  JGE   @A0_7_2F
  MOV   CH,CL                       { CH: MAXTREW=max(NSUIT(E,TRUMP),NSUIT(W,TRUMP)) }

@A0_7_2F:
  MOV   [DLTRANK_T09],0                { FLAG OF DELETED RANK }
  XOR   DX,DX                       { DL: NUMBER OF DELETED CARD IN NORTH }
                                    { DH: NUMBER OF DELETED CARD IN SOUTH }

                                    { *** NORTH'S LOW RUFF *** }
  MOV   CL, byte [W0T_H_T09]
  ADD   CL,[W1TNTOT_T09]
  CMP   CL, byte [TRUMP_H_T09]
  JLE   @A0_7_2H
  MOV   CL, byte [TRUMP_H_T09]

@A0_7_2H:
  MOV   AL,CH
  ADD   AL,CL
  XOR   BX,BX
  MOV   BL,[TSUIT_H_T09]
  SHL   BX,2                        { SHORTER THAN MAXTREW AFTER RUFF ? }
  CMP   byte [EBX+NSUIT_H_T09],AL      { NSUIT(N,TRUMP)>=min(W0T(N)+W1TNTOT,TRUMP(N))+MAXTREW ? }
  JG    @A0_7_4
  JL    @A0_7_2G
  CMP   CH,0                        { NO TRUMPS AFTER RUFF ? }
  JNE   @A0_7_4

@A0_7_2G:
  SUB   CL,[HRNT_T09]                  { CL: min(W0T(N)+W1TNTOT,TRUMP(N))-HRNT }
  MOV   BX,[NT_S_T09]
  DEC   BX
  SHL   BX,1
  MOV   AX, word [EBX+MASK1_]       { AX: TEST MASK }

@A0_7_3A:
  CMP   CL,0
  JLE   @A0_7_4

@A0_7_3B:
  TEST  word [RN_T09],AX
  JNZ   @A0_7_3D
  SHR   AX,1
  JC    @A0_7_4
  JMP   @A0_7_3B

@A0_7_3D:
  OR    [DLTRANK_T09],AX
  INC   DL
  DEC   CL
  SHR   AX,1
  JC    @A0_7_4
  JMP   @A0_7_3A

                                    { *** SOUTH'S LOW RUFF *** }
@A0_7_4:
  MOV   CL, byte [W0T_H_T09+1]
  ADD   CL,[W1TSTOT_T09]
  CMP   CL, byte [TRUMP_H_T09+1]
  JLE   @A0_7_4A
  MOV   CL, byte [TRUMP_H_T09+1]

@A0_7_4A:
  MOV   AL,CH
  ADD   AL,CL
  XOR   BX,BX
  MOV   BL,[TSUIT_H_T09]
  SHL   BX,2                        { SHORTER THAN MAXTREW AFTER RUFF ? }
  CMP   byte [EBX+NSUIT_H_T09+1],AL    { NSUIT(S,TRUMP)>=min(W0T(S)+W1TSTOT,TRUMP(S))+MAXTREW ? }
  JG    @A0_7_5
  JL    @A0_7_4A2
  CMP   CH,0                        { NO TRUMPS AFTER RUFF ? }
  JNE   @A0_7_5

@A0_7_4A2:
  SUB   CL,[HRST_T09]                  { CL: min(W0T(S)+W1TSTOT,TRUMP(S))-HRST }
  MOV   BX,[NT_S_T09]
  DEC   BX
  SHL   BX,1
  MOV   AX, word [EBX+MASK1_]       { AX: TEST MASK }

@A0_7_4B:
  CMP   CL,0
  JLE   @A0_7_5

@A0_7_4C:
  TEST  word [RN_T09+2],AX
  JNZ   @A0_7_4D
  SHR   AX,1
  JC    @A0_7_5
  JMP   @A0_7_4C

@A0_7_4D:
  OR    [DLTRANK_T09],AX
  INC   DH
  DEC   CL
  SHR   AX,1
  JC    @A0_7_5
  JMP   @A0_7_4B

 {                               ** NORTH'S HIGH RUFF ** }

@A0_7_5:
  MOV   CL,[HRNT_T09]                  { CL: HRNT }
  MOV   AX,1                        { AX: TEST MASK }

@A0_7_5A:
  CMP   CL,0
  JLE   @A0_7_6

@A0_7_5B:
  TEST  word [RN_T09],AX
  JNZ   @A0_7_5D
  SHL   AX,1
  JC    @A0_7_6
  JMP   @A0_7_5B

@A0_7_5D:
  TEST  [DLTRANK_T09],AX
  JNZ   @A0_7_6                     { --> PROGRAM ERROR }
  OR    [DLTRANK_T09],AX
  INC   DL
  DEC   CL
  SHL   AX,1
  JC    @A0_7_6
  JMP   @A0_7_5A

 {                               ** SOUTH'S HIGH RUFF ** }

@A0_7_6:
  MOV   CL,[HRST_T09]                  { CL: HRST }
  MOV   AX,1                        { AX: TEST MASK }

@A0_7_6A:
  CMP   CL,0
  JLE   @A0_7_7

@A0_7_6B:
  TEST  word [RN_T09+2],AX
  JNZ   @A0_7_6D
  SHL   AX,1
  JC    @A0_7_7
  JMP   @A0_7_6B

@A0_7_6D:
  TEST  [DLTRANK_T09],AX
  JNZ   @A0_7_7                     { --> PROGRAM ERROR }
  OR    [DLTRANK_T09],AX
  INC   DH
  DEC   CL
  SHL   AX,1
  JC    @A0_7_7
  JMP   @A0_7_6A


@A0_7_7:
  MOV   BX,[NT_S_T09]
  DEC   BX
  SHL   BX,1
  MOV   AX, word [EBX+MASK1_]       { AX: TEST MASK,  BX: TEST RANK * 2}
  SUB   byte [NN_T09],DL
  SUB   byte [NN_T09+1],DH
  ADD   DL,DH
  XOR   DH,DH
  SUB   [NT_S_T09],DX

@A0_7_8:
  TEST  [DLTRANK_T09],AX
  JZ    @A0_7_9
  MOV   SI,6                        { SI: SIDE  6, 4, 2, 0 }

@A0_7_8B:
  MOV   DX, word [ESI+RN_T09]
  MOV   CX,DX
  SHR   CX,1
  AND   DX, word [EBX+MASK2_]
  AND   CX, word [EBX+MASK3_]
  OR    DX,CX
  MOV   word [ESI+RN_T09],DX
  SUB   SI,2
  JNS   @A0_7_8B

@A0_7_9:
  SHR   AX,1
  SUB   BX,2
  JNS   @A0_7_8


@A0_8:
  MOV   AL, byte [MAXRUF_T09]
  CMP   byte [TRUMP_S_T09],AL
  JLE   @A0_8_0A_2
  MOV   byte [TRUMP_S_T09],AL          { TRUMPN=min(TRUMPN,MAXRUF(N)) }

@A0_8_0A_2:
  MOV   AL, byte [MAXRUF_T09+1]
  CMP   byte [TRUMP_S_T09+1],AL
  JLE   @A0_8_0A_3
  MOV   byte [TRUMP_S_T09+1],AL        { TRUMPS=min(TRUMPS,MAXRUF(S)) }

@A0_8_0A_3:
  MOV   dword [NTRUMP_S_T09],0
  CMP   [TSUIT_H_T09],4
  JE    @A0_8_0A_9
  XOR   BX,BX
  MOV   BL,[TSUIT_H_T09]
  SHL   BX,2
  MOV   EAX, dword [EBX+NSUIT_H_T09]   { NSUIT(TRUMP) -> NTRUMP }
  MOV   dword [NTRUMP_S_T09],EAX

{===== ADJUST RUFF->OVER RUFF BY OPP ==================================}

  MOV   BX,DI
  CMP   BL,[TSUIT_H_T09]               { I=TSUIT ? }
  JE    @A0_8_0A_9
  SHL   BX,2
  CMP   byte [EBX+NSUIT_H_T09],0       { N AND E ARE VOID ? }
  JNE   @A0_8_0A_6
  CMP   byte [EBX+NSUIT_H_T09+2],0
  JNE   @A0_8_0A_9

  MOV   BL,[TSUIT_H_T09]
  SHL   BX,3
  MOV   AX, word [EBX+RNK_H_T09]
  MOV   DX, word [EBX+RNK_H_T09+4]
  CMP   AX,0
  JE    @A0_8_0A_9
  TEST  DX,1                        { E HAS TOP TRUMP ? }
  JNZ   @A0_8_0A_9

@A0_8_0A_4:                         { DOES E HAS HIGER TRUMP ? }
  SHR   AX,1
  JC    @A0_8_0A_9
  SHR   DX,1
  JNC   @A0_8_0A_4

  MOV   AL, byte [HRW_S_T09]
  MOV   BX,DI
  SHL   BX,2
  MOV   AH, byte [EBX+NSUIT_H_T09+1]
  DEC   AH
  JS    @A0_8_0A_9
  CMP   AL,AH
  JLE   @A0_8_0A_5
  MOV   AL,AH

@A0_8_0A_5:
  MOV   byte [HRW_S_T09],AL            { HRW(N)=min(HRW(N),NSUIT(S,I)-1) }
  JMP   @A0_8_0A_9

@A0_8_0A_6:
  CMP   byte [EBX+NSUIT_H_T09+1],0     { S AND W ARE VOID ? }
  JNE   @A0_8_0A_9
  CMP   byte [EBX+NSUIT_H_T09+3],0
  JNE   @A0_8_0A_9

  MOV   BL,[TSUIT_H_T09]
  SHL   BX,3
  MOV   AX, word [EBX+RNK_H_T09+2]
  MOV   DX, word [EBX+RNK_H_T09+6]
  CMP   AX,0
  JE    @A0_8_0A_9
  TEST  DX,1                        { W HAS TOP TRUMP ? }
  JNZ   @A0_8_0A_9

@A0_8_0A_7:                         { DOES W HAS HIGER TRUMP ? }
  SHR   AX,1
  JC    @A0_8_0A_9
  SHR   DX,1
  JNC   @A0_8_0A_7

  MOV   AL, byte [HRW_S_T09+1]
  MOV   BX,DI
  SHL   BX,2
  MOV   AH, byte [EBX+NSUIT_H_T09]
  DEC   AH
  JS    @A0_8_0A_9
  CMP   AL,AH
  JLE   @A0_8_0A_8
  MOV   AL,AH

@A0_8_0A_8:
  MOV   byte [HRW_S_T09+1],AL          { HRW(S)=min(HRW(S),NSUIT(N,I)-1) }

{===== END OF ADJUST RUFF->OVER RUFF BY OPP ===============================}

@A0_8_0A_9:
  CALL  asm_SPLAY

  POP   BX
  POP   ESI
 {                               ** SAVE OUTPUT INFORMATION ** }

  MOV   AL,[W0_S_T09]
  MOV   byte [ESI+C_W0_],AL
  MOV   AX, word [W0T_S_T09]
  MOV   word [ESI+C_W0TN_],AX
  MOV   AX, word [E0_T09]
  MOV   word [ESI+C_E0N_],AX
  MOV   AX, word [GE0_T09]
  MOV   word [ESI+C_GE0N_],AX
  MOV   AL,[GE0COM_T09]
  MOV   AH,[EP_T09]
  MOV   word [ESI+C_GE0COM_],AX
  MOV   AL,[GEP_T09]
  MOV   AH,[W1_T09]
  MOV   word [ESI+C_GEP_],AX
  MOV   AX, word [W1T_S_T09]
  MOV   word [ESI+C_W1TN_],AX
  MOV   AL,[W2_T09]
  MOV   AH,[LL1_T09]
  MOV   word [ESI+C_W2_],AX
  MOV   AL,[ET1_T09]
  MOV   AH,[WE0_S_T09]
  MOV   word [ESI+C_ET1_],AX
  MOV   AX, word [KE_T09]
  MOV   word [ESI+C_KEN_],AX
  MOV   AX, word [TE_T09]
  MOV   word [ESI+C_TEN_],AX

  MOV   AL,[EF1_T09]
  MOV   byte [ESI+C_EF1_],AL
  MOV   AL, byte [NHR_T09]
  ADD   AL, byte [NHR_T09+1]
  MOV   byte [ESI+C_NHR_],AL
  MOV   AL,[TOPW_T09]
  MOV   byte [ESI+C_TOPW_],AL

  MOV   byte [EBX+E0NADJST_T09],0      { E0NADJST(I)=0 }
  MOV   byte [EBX+E0SADJST_T09],0      { E0SADJST(I)=0 }

  CMP   [TSUIT_H_T09],BL               { TRUMP SUIT ? }
  JE    @A0_8_0F
  CMP   [POVT_T09],0                   { SET POVT1N }
  JNE   @A0_8_0B
  MOV   [POVT1N_T09],BL
  JMP   @A0_8_0F

@A0_8_0B:
  CMP   [POVT_T09],1                   { SET POVT1S }
  JNE   @A0_8_0C
  MOV   [POVT1S_T09],BL
  JMP   @A0_8_0F

@A0_8_0C:
  CMP   [POVT_T09],2                   { SET POVT2N }
  JNE   @A0_8_0D
  MOV   [POVT2N_T09],BL
  JMP   @A0_8_0F

@A0_8_0D:
  CMP   [POVT_T09],3                   { SET POVT2S }
  JNE   @A0_8_0F
  MOV   [POVT2S_T09],BL

{********** CONVERT WE0 TO W1 IF THERE IS ONE LOSE ENTRY **********}

@A0_8_0F:
  CMP   [TSUIT_H_T09],BL               { TRUMP SUIT ? }
  JE    @A0_8_0Z
  CMP   [WE0_S_T09],0
  JE    @A0_8_0Z
  CMP   [W1_T09],0
  JNE   @A0_8_0Z

  MOV   DX,0                        { DX: NO ENTRY SIDE }
  MOV   DI,BX
  SHL   DI,2
  MOV   AL, byte [EDI+NSUIT_H_T09]
  XOR   DI,1
  CMP   AL, byte [EDI+NSUIT_H_T09]
  JE    @A0_8_0Z
  JG    @A0_8_0H
  MOV   DX,1

@A0_8_0H:
  MOV   CX,3                        { CX: SUIT NO. }

@A0_8_0J:
  CMP   CL,BL
  JE    @A0_8_0P
  MOV   DI,CX
  SHL   DI,2
  CMP   byte [EDI+NSUIT_H_T09],2       { BOTH SIDE HAVE 2+ CARD ? }
  JL    @A0_8_0P
  CMP   byte [EDI+NSUIT_H_T09+1],2
  JL    @A0_8_0P
  ADD   DI,DX
  SHL   DI,1
  MOV   AX, word [EDI+RNK_H_T09]
  AND   AX,$7
  CMP   AX,$6                       { NO ENTRY SIDE HAS KQ? }
  JNE   @A0_8_0K
  XOR   DI,2
  TEST  word [EDI+RNK_H_T09],1         { PARTNER HAS NO ACE ? }
  JNZ   @A0_8_0P
  JMP   @A0_8_0L

@A0_8_0K:
  TEST  AX,2                        { NO ENTRY SIDE HAS KING? }
  JZ    @A0_8_0P
  XOR   DI,6
  TEST  word [EDI+RNK_H_T09],1         { OPP HAS ACE AND CAN STEAL KING? }
  JZ    @A0_8_0P

@A0_8_0L:
  MOV   DI,CX
  SHL   DI,2
  CMP   byte [EDI+NSUIT_H_T09+2],2     { OPP CAN RUFF 2ND ROUND ? }
  JGE   @A0_8_0M
  CMP   byte [TRUMP_H_T09+2],0
  JNE   @A0_8_0P

@A0_8_0M:
  CMP   byte [EDI+NSUIT_H_T09+3],2
  JGE   @A0_8_0Q
  CMP   byte [TRUMP_H_T09+3],0
  JE    @A0_8_0Q

@A0_8_0P:
  DEC   CX
  JNS   @A0_8_0J
  JMP   @A0_8_0Z

                                    { THERE IS A ONE LOSE ENTRY }
@A0_8_0Q:                           { / CHECK IF WE0 WILL CONVER TO W0   }
  MOV   AL,[DECLS_]                 {   AT @AA_14 OF EXPECT            / }
  SHR   AL,1
  MOV   AH,[PLYSIDE_]
  SHR   AH,1
  CMP   AL,AH                       { PLYSIDE IS DECLARER ? }
  JNE   @A0_8_0Z
  CMP   [NTURN1ST_],0               { NTURN1ST=0 OR 2 ? }
  JE    @A0_8_0R
  CMP   [NTURN1ST_],2
  JE    @A0_8_0R
  PUSH  BX
  XOR   BX,BX
  MOV   BL,[LSUIT1ST_]
  SHL   BX,2
  ADD   BL,[PLYSIDE_]
  MOV   AL, byte [EBX+NSUITO_]
  POP   BX
  CMP   AL,0                        { DISCARD (OR RUFF) PLAY ? }
  JG    @A0_8_0Z

@A0_8_0R:
  MOV   AL,[DECLS_]
  SHR   AL,1
  MOV   AH,[WSIDE_H_T09]
  XOR   AH,[ORSIDE_T09]                { AH: WINNER COUNT SIDE (ORIGINAL). }
  CMP   AL,AH
  JNE   @A0_8_0Z                    { WINNER COUNT SIDE = DEFENDER }

@A0_8_0X:                           { WINNER COUNT SIDE = DECLARER }
  MOV   AL,[WE0_S_T09]                 { CONVERT WE0 TO W1 }
  MOV   byte [ESI+C_W1_],AL
  MOV   byte [ESI+C_LL1_],$FF
  MOV   byte [ESI+C_WE0_],0

{********** END OF CONVERSION **********}

@A0_8_0Z:
  CMP   [AFTERRUF_T09],0               { AFTERRUF=0 ? }
  JNE   @A0_8_3
  CMP   [TSUIT_H_T09],BL               { TRUMP SUIT ? }
  JNE   @A0_8_3

 {      ** AFTERRUF=0 AND TRUMP SUIT ** }

  MOV   AL,[W0_S_T09]
  MOV   [TCASH_H_T09],AL               { TCASH=W0(I) }
  CMP   [CLS_T09],7                    { CLS="OFF" ? (OPPONENT'S LEAD ?) }
  JNE   @A0_8_1
  CMP   [TCASH_H_T09],0                { TCASH>0 ? }
  JNE   @A0_8_1
  MOV   AL,[WE0_S_T09]
  DEC   AL
  JS    @A0_8_1
  MOV   [TCASH_H_T09],AL               { TCASH=WE0(I)-1 }

@A0_8_1:
  MOV   AL,[WE0_S_T09]
  ADD   AL,[W0_S_T09]
  MOV   [WR0_T09],AL                   { WR0=W0(I)+WE0(I) }
  MOV   AL,[W1_T09]
  MOV   [WR1_T09],AL                   { WR1=W1(I) }
  MOV   AL,[W2_T09]
  MOV   [WR2_T09],AL                   { WR2=W2(I) }
  MOV   [WR3_T09],0                    { WR3=0     }
  MOV   AL, byte [E0_T09]
  MOV   [E0NTSUIT_T09],AL              { E0NTSUIT=E0N(I) }
  MOV   AL, byte [E0_T09+1]
  MOV   [E0STSUIT_T09],AL              { E0STSUIT=E0S(I) }
  JMP   @A0_9

 {      ** NOT A TRUMP SUIT OR AFTERRUF=1** }

@A0_8_3:
  CMP   [AFTERRUF_T09],1
  JNE   @A0_8_4

  MOV   AL, byte [ESI+C_WE0_]
  ADD   byte [ESI+C_W0_],AL         { W0(I)=W0(I)+WE0(I) }
  MOV   byte [ESI+C_WE0_],0         { WE0(I)=0 }
  MOV   AL,[E0NTSUIT_T09]
  CMP   byte [ESI+C_E0N_],AL
  JGE   @A0_8_3B
  MOV   byte [ESI+C_E0N_],AL        { E0N(I)=max(E0N(I), E0NTSUIT) }

@A0_8_3B:
  MOV   AL,[E0STSUIT_T09]
  CMP   byte [ESI+C_E0S_],AL
  JGE   @A0_8_3C
  MOV   byte [ESI+C_E0S_],AL        { E0S(I)=max(E0S(I), E0STSUIT) }

@A0_8_3C:                           { / SET 1 LOSE ENTRY BY TRUMP / }
  MOV   AL,[W1_T09]
  ADD   AL,[W2_T09]                    { W1=W2=0 ? }
  CMP   AL,0
  JE    @A0_8_6

  PUSH  BX
  MOV   BL,[TSUIT_H_T09]
  SHL   BX,3
  MOV   AX, word [EBX+RNK_H_T09]       { AX: TRUMP SUIT OF NORTH }
  MOV   DX, word [EBX+RNK_H_T09+2]     { DX: TRUMP SUIT OF SOUTH }
  MOV   CX,AX
  OR    CX,DX                       { CX: COMBINED HANDS }
  POP   BX

@A0_8_3C4:
  CMP   CX,0
  JE    @A0_8_3D
  SHR   AX,1                        { REMOVE 1ST WINNER }
  SHR   DX,1
  SHR   CX,1
  JC    @A0_8_3C4

@A0_8_3C5:
  CMP   CX,0
  JE    @A0_8_3D
  SHR   CX,1
  JC    @A0_8_3C6
  SHR   AX,1                        { REMOVE 1ST LOSER }
  SHR   DX,1
  JMP   @A0_8_3C5

@A0_8_3C6:
  SHR   AX,1                        { COUNT NORTH'S ENTRY }
  JNC   @A0_8_3C7
  INC   [TRENTN_T09]

@A0_8_3C7:
  SHR   DX,1                        { COUNT SOUTH'S ENTRY }
  JNC   @A0_8_3C8
  INC   [TRENTS_T09]

@A0_8_3C8:
  CMP   CX,0
  JE    @A0_8_3D
  SHR   CX,1
  JC    @A0_8_3C6

@A0_8_3D:
  CMP   [TRENTN_T09],1                 { TRENTN=max(TRENTN,1) }
  JLE   @A0_8_3D1
  MOV   [TRENTN_T09],1

@A0_8_3D1:
  CMP   [TRENTS_T09],1                 { TRENTS=max(TRENTS,1) }
  JLE   @A0_8_3D2
  MOV   [TRENTS_T09],1

@A0_8_3D2:
  PUSH  BX
  XOR   BX,BX
  MOV   BL,[TSUIT_H_T09]
  SHL   BX,2
  MOV   AX, word [EBX+NSUIT_H_T09]
  MOV   DX, word [EBX+NSUIT_H_T09+2]
  POP   BX
  SUB   AX, word [W0T_H_T09]
  CMP   DL,DH
  JGE   @A0_8_3D3
  MOV   DL,DH                       { DL: LOMG SIDE TRUMP LENGTH }

@A0_8_3D3:
  CMP   AL,DL                       { NORTH'S TRUMP IS LONGER THAN EWMAX ? }
  JGE   @A0_8_3D4
  MOV   [TRENTN_T09],0

@A0_8_3D4:
  CMP   AH,DL                       { NORTH'S TRUMP IS LONGER THAN EWMAX ? }
  JGE   @A0_8_3D5
  MOV   [TRENTN_T09],0

@A0_8_3D5:
  JMP   @A0_8_6

                                    {***** ADJUST ENTRY FOR RUFF *****}
@A0_8_4:
  MOV   AL,[W0_S_T09]
  CMP   AL,[TOPW_T09]                  { W0(I)=TOPW(I)? }
  JNE   @A0_8_4C
  PUSH  BX
  XOR   BX,BX
  MOV   BL,[TSUIT_H_T09]
  SHL   BX,2
  MOV   AX, word [EBX+NSUIT_H_T09]     { AL:NSUIT(N,TRUMP)  AH:NSUIT(S,TRUMP) }
  ADD   BX,2
  MOV   DX, word [EBX+NSUIT_H_T09]     { DL:NSUIT(E,TRUMP)  DH:NSUIT(W,TRUMP) }
  POP   BX
  CMP   DL,DH
  JGE   @A0_8_4B
  MOV   DL,DH                       { DL:MAXTREW=max(NSUIT(E,TRUMP),NSUIT(W,TRUMP)) }

@A0_8_4B:
  CMP   byte [W0T_S_T09],0             { W0TN(I)>0 }
  JG    @A0_8_4D
  CMP   byte [W0T_S_T09+1],0           { W0TS(I)>0 }
  JLE   @A0_8_4C
  JMP   @A0_8_4J

@A0_8_4C:
  JMP   @A0_8_5

@A0_8_4D:
  SUB   AL, byte [W0T_S_T09]
  SUB   AL, byte [W0T_H_T09]
  CMP   AL,DL                       { NSUIT(N,TRUMP)-W0TN(I)-W0T(N)>=MAXTREW? }
  JGE   @A0_8_4E
  JMP   @A0_8_5

@A0_8_4E:
  XOR   AH,AH                       { AH: ALPHA }
  SHL   BX,2
  MOV   AL, byte [NSUIT_H_T09+EBX]
  SHR   BX,2
  CMP   AL,0                        { NORTH IS VOID? }
  JE    @A0_8_4E2
  CMP   byte [BL_T09],1                { NORTH WINNER BLOCKING? }
  JE    @A0_8_4F2
  CMP   byte [ESI+C_TES_],1
  JNE   @A0_8_4G
  MOV   byte [ESI+C_TES_],0         { IF TES(I)=1 }
  MOV   byte [TE_T09+1],0              {    TES(I)=0 }
  INC   byte [ESI+C_GE0S_]          {    GE0S(I)=GE0S(I)+1 }
  INC   byte [GE0_T09+1]
  JMP   @A0_8_4G

@A0_8_4E2:
  CMP   [LEAD_H_T09],1
  JNE   @A0_8_4F
  MOV   byte [ESI+C_EP_],1          { EP(I)=ON, GEP(I)=ON }
  MOV   byte [ESI+C_GEP_],1         {       IF LEAD=SOUTH AND W0(I)>0 }
  MOV   [EP_T09],1
  MOV   [GEP_T09],1
  JMP   @A0_8_4G

@A0_8_4F:
  CMP   [W0_S_T09],0
  JE    @A0_8_4G

@A0_8_4F2:
  MOV   byte [ESI+C_KES_],1         { KES(I)=1, TES(I)=0 }
  MOV   byte [ESI+C_TES_],0         {            IF LEAD<>SOUTH }
  MOV   byte [KE_T09+1],1
  MOV   byte [TE_T09+1],0
  MOV   AH,1                        { ALPHA=1 }

@A0_8_4G:
  MOV   AL, byte [E0_T09+1]
  SUB   AL, byte [W0T_S_T09]
  ADD   AL,AH
  JNS   @A0_8_4H
  XOR   AL,AL

@A0_8_4H:
  MOV   AH, byte [ESI+C_E0S_]
  MOV   byte [EBX+E0SADJST_T09],AH     { E0SADJUST(I)=E0S(I) }
  MOV   byte [ESI+C_E0S_],AL        { E0S(I)=max(0,E0S(I)-W0TN(I)+ALPHA) }
  SUB   byte [EBX+E0SADJST_T09],AL     { E0SADJUST(I)=E0SADJUST(I)-E0S(I) }
  JMP   @A0_8_5

@A0_8_4J:
  SUB   AH, byte [W0T_S_T09+1]
  SUB   AH, byte [W0T_H_T09+1]
  CMP   AH,DL                       { NSUIT(S,TRUMP)-W0TS(I)-W0T(S)>=MAXTREW? }
  JGE   @A0_8_4J2
  JMP   @A0_8_5

@A0_8_4J2:
  XOR   AH,AH                       { AH: ALPHA }
  SHL   BX,2
  MOV   AL, byte [NSUIT_H_T09+EBX+1]
  SHR   BX,2
  CMP   AL,0                        { SOUTH IS VOID? }
  JE    @A0_8_4K
  CMP   byte [BL_T09+1],1              { SOUTH WINNER BLOCKING? }
  JE    @A0_8_4L2
  CMP   byte [ESI+C_TEN_],1
  JNE   @A0_8_4M
  MOV   byte [ESI+C_TEN_],0         { IF TEN(I)=1 }
  MOV   byte [TE_T09],0                {    TEN(I)=0 }
  INC   byte [ESI+C_GE0N_]          {    GE0N(I)=GE0N(I)+1 }
  INC   byte [GE0_T09]
  JMP   @A0_8_4M

@A0_8_4K:
  CMP   [LEAD_H_T09],0
  JNE   @A0_8_4L
  MOV   byte [ESI+C_EP_],1          { EP(I)=ON, GEP(I)=ON }
  MOV   byte [ESI+C_GEP_],1         {            IF LEAD=NORTH }
  MOV   [EP_T09],1
  MOV   [GEP_T09],1
  JMP   @A0_8_4M

@A0_8_4L:
  CMP   [W0_S_T09],0
  JE    @A0_8_4M

@A0_8_4L2:
  MOV   byte [ESI+C_KEN_],1         { KEN(I)=1, TEN(I)=0 }
  MOV   byte [ESI+C_TEN_],0         {            IF LEAD<>NORTH }
  MOV   byte [KE_T09],1
  MOV   byte [TE_T09],0
  MOV   AH,1                        { ALPHA=1 }

@A0_8_4M:
  MOV   AL, byte [E0_T09]
  SUB   AL, byte [W0T_S_T09+1]
  ADD   AL,AH
  JNS   @A0_8_4N
  XOR   AL,AL

@A0_8_4N:
  MOV   AH, byte [ESI+C_E0N_]
  MOV   byte [EBX+E0NADJST_T09],AH     { E0NADJUST(I)=E0N(I) }
  MOV   byte [ESI+C_E0N_],AL        { E0N(I)=max(0,E0N(I)-W0TS(I)+ALPHA) }
  SUB   byte [EBX+E0NADJST_T09],AL     { E0NADJUST(I)=E0NADJUST(I)-E0N(I) }


                                    {***** ADJUST BOTH FINESS WINNER *****}
                                    {***** NOTE: NS HAND (NSUIT_H_T09,RNK_H_T09)}
                                    {*****       IS WINNER COUNT SIDE     }
@A0_8_5:
  MOV   AH,[WSIDE_H_T09]
  XOR   AH,[ORSIDE_T09]                { AH: WINNER COUNT SIDE (ORIGINAL). }
  MOV   AL,[DECLS_]
  SHR   AL,1
  CMP   AL,AH                       { DECLARER IS WINNER COUNT SIDE ? }
  JNE   @A0_8_5P

  CMP   byte [EBX+BFTYPE_T09],0        { BOTH FINESS SUIT ? }
  JE    @A0_8_5P
  CMP   byte [EBX+BFKEY_T09],1         { BFKEY(I)=1 ? }
  JNE   @A0_8_5P

  MOV   DI,BX                       {/ BOTH FINESS SUIT HAS NOT PLAYED ? /}
  SHL   DI,2
  CMP   byte [EDI+NSUIT_H_T09],2        { 2+CARD IN BOTH HAND ? }
  JL    @A0_8_5D
  MOV   AL, byte [EDI+NSUIT_H_T09]
  XOR   DI,1
  CMP   byte [EDI+NSUIT_H_T09],2
  JL    @A0_8_5D
  ADD   AL, byte [EDI+NSUIT_H_T09]
  CMP   AL,5                        { 5+CARD IN THE COMBINED HAND ? }
  JL    @A0_8_5D
  INC   AL
  CMP   AL, byte [EBX+BFTLEN_T09]      { TOTAL LENGTH >= BFTLEN(I) -1 }
  JL    @A0_8_5D                    { ONE DISCARD IS ALLOWED    }
  CMP   byte [EBX+BFTYPE_T09],3
  JE    @A0_8_5C
  CMP   byte [EBX+BFTYPE_T09],2
  JE    @A0_8_5B
                                    { / TYPE 1: AJ vs K10 / }
  CMP   [FSW_T09],0                    { FINESS WINNER EXIST ? }
  JE    @A0_8_5P
  CMP   [W0_S_T09],2
  JLE   @A0_8_5P
  DEC   [W0_S_T09]
  DEC   byte [ESI+C_W0_]
  JMP   @A0_8_5P

@A0_8_5B:                           { / TYPE 2: K10 vs Q9 / }
  CMP   [W1_T09],1
  JLE   @A0_8_5P
  DEC   [W1_T09]
  DEC   byte [ESI+C_W1_]
  JMP   @A0_8_5P

@A0_8_5C:                           { / TYPE 3: Q9 vs J8 / }
  CMP   [W2_T09],0
  JE    @A0_8_5P
  DEC   [W2_T09]
  DEC   byte [ESI+C_W2_]
  JMP   @A0_8_5P

@A0_8_5D:                          {/ BOTH FINESS SUIT HAS PLAYED ONCE ? /}
  MOV   DI,BX
  SHL   DI,2
  CMP   byte [EDI+NSUIT_H_T09],1       { 1+CARD IN BOTH HAND ? }
  JL    @A0_8_5P
  MOV   AL, byte [EDI+NSUIT_H_T09]
  XOR   DI,1
  CMP   byte [EDI+NSUIT_H_T09],1       { 1+CARD IN BOTH HAND ? }
  JL    @A0_8_5P
  ADD   AL, byte [EDI+NSUIT_H_T09]
  ADD   AL,2
  CMP   AL, byte [EBX+BFTLEN_T09]      { TOTAL LENGTH = BFTLEN(I) -2 }
  JE    @A0_8_5E
  ADD   AL,1
  CMP   AL, byte [EBX+BFTLEN_T09]      { TOTAL LENGTH = BFTLEN(I) -3 }
  JE    @A0_8_5E                    { ONE DISCARD IS ALLOWED      }
  JMP   @A0_8_5P

@A0_8_5E:
  SHL   DI,1
  MOV   DX, word [EDI+RNK_H_T09]
  XOR   DI,2
  OR    DX, word [EDI+RNK_H_T09]       { DX: COMBINED HAND OF DECLARER SIDE }
  CMP   byte [EBX+BFTYPE_T09],3
  JE    @A0_8_5K
  CMP   byte [EBX+BFTYPE_T09],2
  JE    @A0_8_5G
                                    { / TYPE 1: 2ND ROUND PLAY OF AJ vs K10 / }
  AND   DX,3
  CMP   DX,1                        { 1ST ROUND: A OR K WON }
  JNE   @A0_8_5P
  CMP   [FSW_T09],0                    { FINESS WINNER EXIST ? }
  JE    @A0_8_5P
  CMP   [W0_S_T09],1
  JLE   @A0_8_5P
  DEC   [W0_S_T09]
  DEC   byte [ESI+C_W0_]
  JMP   @A0_8_5P

@A0_8_5G:                           { / TYPE 2: 2ND ROUND PLAY OF K10 vs Q9 / }
  AND   DX,7
  CMP   DX,2                        { 1ST ROUND: K OR Q WON }
  JNE   @A0_8_5J
  CMP   [W1_T09],0
  JE    @A0_8_5P
  DEC   [W1_T09]
  DEC   byte [ESI+C_W1_]
  CMP   [W1_T09],0
  JNE   @A0_8_5P
  MOV   byte [ESI+C_LL1_],7         { LL1(I)=7 IF W1(I)=0 }
  JMP   @A0_8_5P

@A0_8_5J:
  AND   DX,3
  CMP   DX,1                        { 1ST ROUND: K OR Q IS TAKEN BY OPP'S A }
  JNE   @A0_8_5P
  CMP   [FSW_T09],0                    { FINESS WINNER EXIST ? }
  JE    @A0_8_5P
  CMP   [W0_S_T09],1
  JLE   @A0_8_5P
  DEC   [W0_S_T09]
  DEC   byte [ESI+C_W0_]
  JMP   @A0_8_5P

@A0_8_5K:                           { / TYPE 3: 2ND ROUND PLAY OF Q9 vs J8 / }
  AND   DX,7
  CMP   DX,2                        { 1ST ROUND: Q OR J IS TAKEN BY OPP'S A }
  JNE   @A0_8_5P
  CMP   [W1_T09],0
  JE    @A0_8_5P
  DEC   [W1_T09]
  DEC   byte [ESI+C_W1_]
  CMP   [W1_T09],0
  JNE   @A0_8_5P
  MOV   byte [ESI+C_LL1_],7         { LL1(I)=7 IF W1(I)=0 }

                                    {***** SET W2FLG, TOPWT, FSWT *****}

@A0_8_5P:
  MOV   AL, byte [ESI+C_W2_]
  ADD   [W2FLG_H_T09],AL               { W2FLG=W2FLG+W2(I) }
  MOV   AL,[TOPW_T09]
  CMP   AL,[W0_S_T09]
  JLE   @A0_8_5Q
  MOV   AL,[W0_S_T09]

@A0_8_5Q:
  ADD   [TOPWT_T09],AL                 { TOPWT=TOPWT+min(W0(I),TOPW(I)) }
  CMP   [FSW_T09],0                    { CHECK FINESS SWITCH. }
  JLE   @A0_8_6
  MOV   AL,[W0_S_T09]
  SUB   AL,[TOPW_T09]
  JNS   @A0_8_5R
  XOR   AL,AL

@A0_8_5R:
  ADD   [FSWT_T09],AL                  { FSWT=FSWT + max(W0(I)-TOPW, 0) }

                                    {***** SAVE OUTPUT INFORMATION *****}
@A0_8_6:
  MOV   AX, word [W0T_S_T09]           { W0T(N)=W0T(N)+W0TN(I) }
  ADD   word [W0T_H_T09],AX            { W0T(S)=W0T(S)+W0TS(I) }
  ADD   word [W0TORG_T09],AX           { W0TORG(N)=W0TORG(N)+W0TN(I) }
                                    { W0TORG(S)=W0TORG(S)+W0TS(I) }
  ADD   AL,AH
  MOV   byte [WS0T_T09+EBX],AL         { WS0T(I)=W0TN(I)+W0TS(I)}
  MOV   AX, word [W1T_S_T09]
  ADD   [W1TNTOT_T09],AL               { W1TNTOT=W1TNTOT+W1TN(I) }
  ADD   [W1TSTOT_T09],AH               { W1TSTOT=W1TSTOT+W1TS(I) }
  MOV   AX, word [KE_T09]
  ADD   [KENT_T09],AL                  { KENT=KENT+KEN(I) }
  ADD   [KEST_T09],AH                  { KEST=KEST+KES(I) }
  MOV   AX, word [TE_T09]
  ADD   [TENT_T09],AL                  { TENT=TENT+TEN(I) }
  ADD   [TEST_T09],AH                  { TEST=TEST+TES(I) }
  MOV   AX, word [GE0_T09]             { GE0NT=GE0NT+GE0N(I) }
  ADD   word [GE0T_T09],AX             { GE0ST=GE0ST+GE0S(I) }
  MOV   AL,[GE0COM_T09]
  ADD   [GE0COMT_T09],AL               { GE0COMT=GE0COMT+GE0COM(I) }
  CMP   [EP_T09],1                     { EP(I)="ON" ? }
  JNE   @A0_8_7
  INC   [EPT_T09]
  CMP   [GEP_T09],1                    { GEP(I)="ON" ? }
  JNE   @A0_8_7
  INC   [GEPT_T09]

@A0_8_7:
  CMP   byte [BL_T09],1                { BLN(I)=1 ? }
  JNE   @A0_8_9
  CMP   byte [E0_T09+1],0              { E0S(I)<>0 ? }
  JE    @A0_8_9
  CMP   [FSW_T09],0                    { FSW=0 ? }
  JNE   @A0_8_9
  MOV   byte [BLOCK_T09],1             { BLOCK(N)=1 }
  MOV   dword [IBLK_T09],ESI           { IBLK(N)=I }

@A0_8_9:
  CMP   byte [BL_T09+1],1              { BLS(I)=1 ? }
  JNE   @A0_9
  CMP   byte [E0_T09],0                { E0N(I)<>0 ? }
  JE    @A0_9
  CMP   [FSW_T09],0                    { FSW=0 ? }
  JNE   @A0_9
  MOV   byte [BLOCK_T09+1],1           { BLOCK(S)=1 }
  MOV   dword [IBLK_T09+4],ESI         { IBLK(S)=I }

@A0_9:
  CMP   [AFTERRUF_T09],1               { AFTERRUF=1 ? }
  JNE   @A0_9_2
  JMP   @A0_11
 {                                          SET TRUMP FOR NEXT SPLAY }
@A0_9_2:
  MOV   AX, word [TRUMP_H_T09]
  SUB   AX, word [W0T_H_T09]           { TRUMPN=TRUMP(N)-W0T(N) }
  MOV   word [TRUMP_S_T09],AX          { TRUMPS=TRUMP(S)-W0T(S) }
  MOV   AX, word [TRUMP_H_T09+2]       { TRUMPE=TRUMP(E) }
  MOV   word [TRUMP_S_T09+2],AX        { TRUMPW=TRUMP(W) }

  CMP   [EWRFSIDE_T09],0
  JE    @A0_9_5
  CMP   [EWRFSIDE_T09],3
  JE    @A0_9_4
  MOV   [RUFFBYE_T09],1                { RUFFBYE=1 IF EWRFSIDE=2 }
  JMP   @A0_9_5

@A0_9_4:
  MOV   [RUFFBYW_T09],1                { RUFFBYW=1 IF EWRFSIDE=3 }

@A0_9_5:
  CMP   [RUFFBYE_T09],0
  JE    @A0_9_6
  CMP   byte [TRUMP_H_T09+2],1
  JNE   @A0_9_6
  MOV   byte [TRUMP_S_T09+2],$7F       { TRUMPE=&H7F IF RUFFBYE=1 AND TRUMP(E)=1 }

@A0_9_6:
  CMP   [RUFFBYW_T09],0
  JE    @A0_9_8
  CMP   byte [TRUMP_H_T09+3],1
  JNE   @A0_9_8
  MOV   byte [TRUMP_S_T09+3],$7F       { TRUMPW=&H7F IF RUFFBYW=1 AND TRUMP(W)=1 }

@A0_9_8:
  MOV   AL,[HRWN_H_T09]
  MOV   AH,[HRWS_H_T09]
  MOV   CX, word [NHR_T09]
  SUB   AL,CL
  SUB   AH,CH
  MOV   [HRWN_H_T09],AL                { HRWN=HRWN-NHRN }
  MOV   [HRWS_H_T09],AH                { HRWS=HRWS-NHRS }
  MOV   AX, word [NHR_T09]
  ADD   [HRNT_T09],AL                  { HRNT=HRNT+NHRN }
  ADD   [HRST_T09],AH                  { HRST=HRST+NHRS }

  SUB   ESI,C_SPLEN_
  DEC   BX
  JS    @A0_10
  JMP   @A0_1

 {         ** END OF LOOP A ** }

@A0_10:
  CMP   [TSUIT_H_T09],4                { NOTRUMP ? }
  JNE   @A0_10_2
  JMP   @A0_11

@A0_10_2:
  CMP   [AFTERRUF_T09],0               { AFTERRUF=0 ? }
  JE    @A0_10_4
  JMP   @A0_11

@A0_10_4:
  MOV   [AFTERRUF_T09],1               { AFTERRUF=1 }
  XOR   BX,BX
  MOV   BL,[TSUIT_H_T09]               { BX: TRUMP SUIT }
  MOV   AX,C_SPLEN_
  MUL   BX
  XOR   ESI,ESI
  MOV   SI,AX
  ADD   ESI, offset SPOUT_T09           { SI: SPOUT+BX*C.SPLEN }
  JMP   @A0_1

 {         **** SET INDEX POINTER IN DECENDING ORDER OF **** }
 {         **** W0, TRUMP SUIT, W0T-NHR(LOW RUFF)       **** }

 {                                  COMPARE UPPER 2 PART  I=0,1 }
@A0_11:
  MOV   ESI, dword [INDEX_T09]
  MOV   EDI, dword [INDEX_T09+4]
  MOV   AH, byte [ESI+C_W0_]        { PREFER MAXIMUM W0 }
  MOV   AL, byte [EDI+C_W0_]
  CMP   AH,AL
  JG    @A0_12
  JL    @A0_11_2
  CMP   ESI,[TSINDEX_T09]              { PREFER TRUMP SUIT }
  JE    @A0_12
  CMP   EDI,[TSINDEX_T09]
  JE    @A0_11_2
  MOV   AH, byte [ESI+C_W0TN_]      { PREFER MAXIMUM W0T-NHR }
  ADD   AH, byte [ESI+C_W0TS_]
  SUB   AH, byte [ESI+C_NHR_]
  MOV   AL, byte [EDI+C_W0TN_]
  ADD   AL, byte [EDI+C_W0TS_]
  SUB   AL, byte [EDI+C_NHR_]
  CMP   AH,AL
  JGE   @A0_12

@A0_11_2:
  MOV   dword [INDEX_T09],EDI
  MOV   dword [INDEX_T09+4],ESI
  MOV   EDI,ESI

@A0_12:
  PUSH  EDI                         { SAVE LOWER POINTER }
                                    { COMPARE LOWER 2 PART  I=2,3 }
  MOV   ESI, dword [INDEX_T09+8]
  MOV   EDI, dword [INDEX_T09+12]
  MOV   AH, byte [ESI+C_W0_]        { PREFER MAXIMUM W0 }
  MOV   AL, byte [EDI+C_W0_]
  CMP   AL,AH
  JG    @A0_13
  JL    @A0_12_2
  CMP   ESI,[TSINDEX_T09]              { PREFER TRUMP SUIT }
  JE    @A0_13
  CMP   EDI,[TSINDEX_T09]
  JE    @A0_12_2
  MOV   AH, byte [ESI+C_W0TN_]      { PREFER MAXIMUM W0T-NHR }
  ADD   AH, byte [ESI+C_W0TS_]
  SUB   AH, byte [ESI+C_NHR_]
  MOV   AL, byte [EDI+C_W0TN_]
  ADD   AL, byte [EDI+C_W0TS_]
  SUB   AL, byte [EDI+C_NHR_]
  CMP   AH,AL
  JGE   @A0_13

@A0_12_2:
  MOV   dword [INDEX_T09+8],EDI
  MOV   dword [INDEX_T09+12],ESI
  MOV   ESI,EDI
                                    { COMPARE MID PART  I=1,2 }
@A0_13:
  POP   EDI                         { RECOVER LOWER POINTER }
  MOV   AH, byte [EDI+C_W0_]        { PREFER MAXIMUM W0 }
  MOV   AL, byte [ESI+C_W0_]
  CMP   AH,AL
  JG    @A0_14
  JL    @A0_13_2
  CMP   ESI,[TSINDEX_T09]              { PREFER TRUMP SUIT }
  JE    @A0_13_2
  CMP   EDI,[TSINDEX_T09]
  JE    @A0_14
  MOV   AH, byte [EDI+C_W0TN_]      { PREFER MAXIMUM W0T-NHR }
  ADD   AH, byte [EDI+C_W0TS_]
  SUB   AH, byte [EDI+C_NHR_]
  MOV   AL, byte [ESI+C_W0TN_]
  ADD   AL, byte [ESI+C_W0TS_]
  SUB   AL, byte [ESI+C_NHR_]
  CMP   AH,AL
  JGE   @A0_14

@A0_13_2:
  MOV   dword [INDEX_T09+4],ESI
  MOV   dword [INDEX_T09+8],EDI
  JMP   @A0_11

@A0_14:
  MOV   BX,3                        { SET LOOP COUNTER. }
  MOV   ESI, offset SPOUT_T09          { SI: SPOUT }
 {                                *** LOOP  BX = 3 TO 0 *** }
@A0_14_1:
  MOV   word [ESI+C_REN_],0         { REN(I)=0, RES(I)=0 }
  ADD   ESI,C_SPLEN_
  DEC   BX
  JNS   @A0_14_1
  MOV   BX,3                        { SET LOOP COUNTER. }
  MOV   ESI, offset SPOUT_T09          { SI: SPOUT }

 {         ** LOOP AA   BX = 3 TO 0 **     ADJUST TEMPORALY ENTRY. }

@A0_14_2:
  MOV   AL,[TENT_T09]
  SUB   AL, byte [ESI+C_TEN_]       { TENT-TEN(I)=0 ? }
  JZ    @A0_14_4
  CMP   byte [ESI+C_KEN_],0         { KEN(I)=0 ? }
  JE    @A0_14_4

  INC   byte [ESI+C_REN_]           { REN(I)=REN(I)+1 }
  DEC   byte [ESI+C_E0N_]           { E0N(I)=E0N(I)-1 }
  DEC   byte [ESI+C_KEN_]           { KEN(I)=KEN(I)-1 }
  DEC   [KENT_T09]                     { KENT=KENT-1 }

@A0_14_4:
  MOV   AL,[TEST_T09]
  SUB   AL, byte [ESI+C_TES_]       { TEST-TES(I)=0 ? }
  JZ    @A0_14_6
  CMP   byte [ESI+C_KES_],0         { KES(I)=0 ? }
  JE    @A0_14_6

  INC   byte [ESI+C_RES_]           { RES(I)=RES(I)+1 }
  DEC   byte [ESI+C_E0S_]           { E0S(I)=E0S(I)-1 }
  DEC   byte [ESI+C_KES_]           { KES(I)=KES(I)-1 }
  DEC   [KEST_T09]                     { KEST=KEST-1 }

@A0_14_6:
  ADD   ESI,C_SPLEN_
  DEC   BX
  JNS   @A0_14_2
  CMP   [KENT_T09],1
  JLE   @A0_14_6A
  MOV   [KENT_T09],1                   { KENT=min(KENT,1) }

@A0_14_6A:
  CMP   [KEST_T09],1
  JLE   @A0_14_7
  MOV   [KEST_T09],1                   { KEST=min(KEST,1) }

 {         **** ENTRY FOR THE SUIT WITH BLOCKING WINNERS **** }

@A0_14_7:
  CMP   byte [BLOCK_T09],0             { BLOCK(N)=0 ? }
  JE    @A0_14_7E
  CMP   byte [BLOCK_T09+1],0           { BLOCK(S)=0 ? }
  JE    @A0_14_7E

  XOR   AL,AL                       { AL: ENTRY OF NON-BLOCKING SUIT }
  CMP   [CLSR_T09],7
  JE    @A0_14_7A_1
  INC   AL                          { ADD 1 ENTRY IF CLSR=ON }

@A0_14_7A_1:
  MOV   CX,3
  MOV   EBX, offset SPOUT_T09

@A0_14_7A_2:
  CMP   EBX, dword [IBLK_T09]          { I=IBLK(N) ? }
  JE    @A0_14_7A_6
  CMP   EBX, dword [IBLK_T09+4]        { I=IBLK(S) ? }
  JE    @A0_14_7A_6
  ADD   AL, byte [EBX+C_GE0COM_]
  ADD   AL, byte [EBX+C_GE0N_]
  ADD   AL, byte [EBX+C_GE0S_]

@A0_14_7A_6:
  ADD   EBX,C_SPLEN_
  DEC   CX
  JNS   @A0_14_7A_2
  CMP   AL,2                        { 2+ ENTRY IN NON-BLOCKING SUIT ? }
  JGE   @A0_14_7E

@A0_14_7A_8:
  MOV   EBX, dword [IBLK_T09]          { BX: IBLK(N) }
  MOV   AL, byte [EBX+C_W0_]
  MOV   EBX, dword [IBLK_T09+4]        { BX: IBLK(S) }
  CMP   AL, byte [EBX+C_W0_]        { W0(IBLK(N))>W0(IBLK(S)) }
  JG    @A0_14_7B
  CMP   [CLSR_T09],7                   { CLSR=OFF ? (OPPONENT LEAD ?) }
  JNE   @A0_14_7C
  JMP   @A0_14_7D

@A0_14_7B:
  CMP   [CLSR_T09],7                   { CLSR=OFF ? (OPPONENT LEAD ?) }
  JNE   @A0_14_7D

@A0_14_7C:
  MOV   EBX, dword [IBLK_T09]          { BX: IBLK(N) }
  INC   byte [EBX+C_E0S_]           { E0(S,IBLK(N))= ... + 1 }
  DEC   byte [EBX+C_RES_]           { RE(S,IBLK(N))= ... - 1 }
  JMP   @A0_15

@A0_14_7D:
  MOV   EBX, dword [IBLK_T09+4]        { BX: IBLK(S) }
  INC   byte [EBX+C_E0N_]           { E0(N,IBLK(S))= ... + 1 }
  DEC   byte [EBX+C_REN_]           { RE(N,IBLK(S))= ... - 1 }
  JMP   @A0_15

@A0_14_7E:
  CMP   [CLSR_T09],7                   { CLSR=OFF ? (OPPONENT LEAD ?) }
  JE    @A0_14_8
  JMP   @A0_15

@A0_14_8:
  XOR   EDI,EDI
  MOV   ESI,4                       { SI: SIDE*4 }

 {         **  LOOP AB  SI = 4, 0 ** }

@A0_14_9:
  MOV   DI,SI
  SHR   DI,2
  CMP   byte [EDI+BLOCK_T09],0         { BLOCK(SIDE)=0 ? }
  JNE   @A0_14_10
  JMP   @A0_14_20

@A0_14_10:
  XOR   DI,1                        { DI: PSD ( PARTNER SIDE ) }
  MOV   AL,[GE0COMT_T09]
  ADD   AL, byte [EDI+GE0T_T09]
  CMP   AL,1                        { GE0COMT+GE0(PSD)T=1 ? }
  JE    @A0_14_11
  JMP   @A0_14_20

@A0_14_11:
  MOV   CX,3
  MOV   EBX, offset SPOUT_T09

 {         **  LOOP AC  CX = 3, 2, 1, 0 ** }

@A0_14_13:
  MOV   AL, byte [EBX+C_GE0COM_]
  ADD   AL, byte [EBX+EDI+C_GE0N_]
  CMP   AL,1                        { GE0COM(I)+GE0(PSD,I)=1 ? }
  JE    @A0_14_15
  ADD   EBX,C_SPLEN_
  DEC   CX
  JNS   @A0_14_13

 {         **  END OF LOOP AC  ** }

@A0_14_15:
  XOR   DI,1
  MOV   AL, byte [EBX+EDI+C_GE0N_]
  SUB   AL, byte [EBX+EDI+C_W0TN_]
  CMP   AL,0                        { GE0(SIDE,I)-W0T(SIDE,I)=0 }
  JNE   @A0_14_20                   { (ENTRY IS PROTECTED) ?    }
  XOR   DI,1
  MOV   EBX, dword [ESI+IBLK_T09]      { BX: IBLK(SIDE) }
  INC   byte [EBX+EDI+C_E0N_]       { E0(PSD,IBLK(SIDE))= ... + 1 }
  DEC   byte [EBX+EDI+C_REN_]       { RE(PSD,IBLK(SIDE))= ... - 1 }

@A0_14_20:
  SUB   SI,4
  JS    @A0_15
  JMP   @A0_14_9

 {         ** END OF LOOP AB ** }

 {         **** ENTRY FOR THE SUIT WITH ESTABLISHED WINNER BY RUFF **** }

@A0_15:
  MOV   ESI,1                       { SI: SIDE }

 {         **  LOOP BB  SI = 1, 0 ** }

@A0_15_2:
  XOR   CL,CL
  MOV   EBX, offset SPOUT_T09

 {         **  LOOP BC  CL = 0, 1, 2, 3 (I:SUIT) ** }

@A0_15_4:
  MOV   AL, byte [EBX+C_W0_]
  CMP   AL, byte [EBX+C_TOPW_]      { W0(I)>TOPW(I) ? }
  JLE   @A0_15_5
  CMP   byte [EBX+ESI+C_W0TN_],0    { W0T(SIDE,I)>0 ? }
  JE    @A0_15_5
  MOV   CH,CL                       { CH: ESTABLISH SUIT BY RUFF }
  MOV   [ESTINDEX_T09],EBX             { ESTINDEX: POINTER TO ESTABLISH SUIT }
  JMP   @A0_15_6

@A0_15_5:
  ADD   EBX,C_SPLEN_
  INC   CL
  CMP   CL,4
  JL    @A0_15_4
  JMP   @A0_15_20

 {         **  END OF LOOP BC  ** }

@A0_15_6:
  MOV   EDI,ESI
  XOR   DI,1                        { DI: PSD ( PARTNER SIDE ) }
  XOR   CL,CL
  MOV   EBX, offset SPOUT_T09
  XOR   AL,AL                       { AL: TOTAL GENERATED ENTRY TO PARTNER }
                                    {     EXCEPTING ESTABLISH SUIT.        }

 {         **  LOOP BD  CL = 0, 1, 2, 3 (I:SUIT) ** }

@A0_15_8:
  CMP   CL,CH                       { ESTABLISH SUIT ? }
  JE    @A0_15_9
  ADD   AL, byte [EBX+C_GE0COM_]
  ADD   AL, byte [EBX+EDI+C_GE0N_]

@A0_15_9:
  ADD   EBX,C_SPLEN_
  INC   CL
  CMP   CL,4
  JL   @A0_15_8

 {         **  END OF LOOP BD  ** }

  CMP   AL,1                        { TOTAL GENERATED ENTRY=1 ? }
  JNE   @A0_15_20
  XOR   CL,CL
  MOV   EBX, offset SPOUT_T09

 {         **  LOOP BE  CL = 0, 1, 2, 3 (I:SUIT) ** }

@A0_15_12:
  CMP   CL,CH
  JE    @A0_15_13
  MOV   AL, byte [EBX+C_GE0COM_]
  ADD   AL, byte [EBX+EDI+C_GE0N_]
  CMP   AL,1                        { GE0COM(I)+GE0(PSD,I)=1 ? }
  JE    @A0_15_15

@A0_15_13:
  ADD   EBX,C_SPLEN_
  INC   CL
  CMP   CL,4
  JL    @A0_15_12
  JMP   @A0_15_20

 {         **  END OF LOOP BE  ** }

@A0_15_15:
  CMP   [CLSR_T09],7                   { CLSR=OFF ? (OPPONENT LEAD ?) }
  JNE   @A0_15_16
  MOV   AL, byte [EBX+ESI+C_GE0N_]
  SUB   AL, byte [EBX+ESI+C_W0TN_]
  CMP   AL,0                        { GE0(SIDE,I)-W0T(SIDE,I)=0 }
  JNE   @A0_15_20                   { (ENTRY IS PROTECTED) ?    }
  MOV   EBX,[ESTINDEX_T09]             { BX: POINTER TO SUIT CH }
  INC   byte [EBX+EDI+C_E0N_]       { E0(PSD,CH)= ... + 1 }
  DEC   byte [EBX+EDI+C_REN_]       { RE(PSD,CH)= ... - 1 }
  JMP   @A0_15_20

@A0_15_16:
  CMP   byte [EBX+EDI+C_W0TN_],0    { W0T(PSD,I)>0 ? }
  JE    @A0_15_20
  XOR   EBX,EBX
  MOV   BL,[TSUIT_H_T09]
  SHL   BX,2
  MOV   DX, word [EBX+NSUIT_H_T09+2]   { DL: TRUMP EAST, DH: TRUMP WEST}
  MOV   AH, byte [EBX+EDI+NSUIT_H_T09]
  CMP   AH, DL                      { PSD TRUMP IS LONGER THAN EW ? }
  JLE   @A0_15_17
  CMP   AH, DH
  JG    @A0_15_20

@A0_15_17:
  INC   DL
  INC   DH
  SUB   DL,AH                       { DL, DH: EW TRUMP LENGTH AFTER   }
  SUB   DH,AH                       {         CASHING (PSD TRUMP - 1) }
  MOV   BL,CH
  SHL   BX,2
  MOV   AX, word [EBX+NSUIT_H_T09+2]
  CMP   DL,0
  JG    @A0_15_17B
  MOV   AL,13

@A0_15_17B:
  CMP   DH,0
  JG    @A0_15_17D
  MOV   AH,13

@A0_15_17D:
  CMP   AL,AH
  JLE   @A0_15_18
  MOV   AL,AH                       { AL: TRICKS UNTIL EW CAN RUFF }

@A0_15_18:
  DEC   AL
  MOV   EBX,[ESTINDEX_T09]             { BX: POINTER TO SUIT CH }
  MOV   AH, byte [EBX+C_W0_]
  CMP   AH,AL                       { W0(CH)>AL -1 ? }
  JLE   @A0_15_20
  SUB   AH,AL
  ADD   byte [EBX+C_WE0_],AH        { WE0(CH)=WE0(CH)+W0(CH)-AL+1 }
  MOV   byte [EBX+C_W0_],AL         { W0(CH)=AL-1 }

@A0_15_20:
  DEC   SI
  JS    @A0_16
  JMP   @A0_15_2

 {         ** END OF LOOP BB ** }

 {         **** TRUMP RUFF ENTRY ****   ADD 1 ENTRY FOR THE HAND THAT HAS }
 {                                      NO OTHER ENTRYS BUT A TRUMP SUIT. }

@A0_16:
  XOR   EBX,EBX
  XOR   ESI,ESI
  XOR   EDI,EDI
  CMP   byte [TRUMP_H_T09],0           { TRUMP(N)=0 OR TRUMP(S)=0 ? }
  JE    @A0_16_1
  CMP   byte [TRUMP_H_T09+1],0
  JE    @A0_16_1
  JMP   @A0_24

                                    { / ONE SIDE HAS TRUMP BUT NO ENTRY / }
@A0_16_1:
  CMP   word [TRUMP_H_T09+2],0         { TRUMP(E)=0 AND TRUMP(W)=0 ? }
  JE    @A0_16_2
  JMP   @A0_30

@A0_16_2:
  CMP   [GE0COMT_T09],0                { GE0COMT=0 ? }
  JE    @A0_17
  JMP   @A0_30

@A0_17:
  CMP   byte [GE0T_T09],0              { GE0NT=0 AND TENT=0 AND TRUMP(N)>0 ? }
  JNE   @A0_20
  CMP   [TENT_T09],0
  JNE   @A0_20
  CMP   byte [TRUMP_H_T09],0
  JE    @A0_20
  MOV   BL,[TSUIT_H_T09]
  MOV   ESI, offset SPOUT_T09

@A0_18:
  DEC   BL
  JS    @A0_19
  ADD   ESI,C_SPLEN_                { SI: TRUMP SUIT POINTER. }
  JMP   @A0_18

@A0_19:
  INC   byte [ESI+C_GE0N_]          { GE0N(I)=1 }
  INC   byte [GE0T_T09]                { GE0NT=1 }
  JMP   @A0_30

@A0_20:
  CMP   byte [GE0T_T09+1],0            { GE0ST=0 AND TEST=0 AND TRUMP(S)>0 ? }
  JNE   @A0_30
  CMP   [TEST_T09],0
  JNE   @A0_30
  CMP   byte [TRUMP_H_T09+1],0
  JE    @A0_30

  MOV   BL,[TSUIT_H_T09]
  MOV   ESI, offset SPOUT_T09

@A0_21:
  DEC   BL
  JS    @A0_22
  ADD   ESI,C_SPLEN_                { SI: TRUMP SUIT POINTER. }
  JMP   @A0_21

@A0_22:
  INC   byte [ESI+C_GE0S_]          { GE0S(I)=1 }
  INC   byte [GE0T_T09+1]              { GE0ST=1 }
  JMP   @A0_30

                                    { / BOTH SIDES HAVE TRUMP AND NO ENTRY SIDE HAS VOID / }

@A0_24:
  CMP   word [TRUMP_H_T09+2],0         { TRUMP(E)=0 AND TRUMP(W)=0 ? }
  JNE   @A0_30
  CMP   [LEAD_H_T09],2                 { OPPONENT LEAD ? }
  JL    @A0_30

  CMP   [GE0COMT_T09],0                { GE0COMT=0 ? }
  JNE   @A0_30

  CMP   byte [GE0T_T09],0              { GE0NT=0 AND TENT=0 ? }
  JNE   @A0_27
  CMP   [TENT_T09],0
  JNE   @A0_27
  XOR   BX,BX
  MOV   ESI, offset SPOUT_T09          { ESI: POINTER TO VOID SUIT }

@A0_25:
  CMP   byte [EBX+NSUIT_H_T09],0       { VOID SUIT ? }
  JNE   @A0_25_2
  CMP   byte [EBX+NSUIT_H_T09+1],0     { PARTNER IS NOT VOID ? }
  JG    @A0_26

@A0_25_2:
  ADD   BX,4
  CMP   BX,16
  JGE   @A0_30
  ADD   ESI,C_SPLEN_
  JMP   @A0_25

@A0_26:
  INC   byte [ESI+C_GE0N_]          { GE0N(VOID SUIT)=1 }
  INC   byte [GE0T_T09]                { GE0NT=1 }
  JMP   @A0_30

@A0_27:
  CMP   byte [GE0T_T09+1],0            { GE0ST=0 AND TEST=0 ? }
  JNE   @A0_30
  CMP   [TEST_T09],0
  JNE   @A0_30
  XOR   BX,BX
  MOV   ESI, offset SPOUT_T09

@A0_28:
  CMP   byte [EBX+NSUIT_H_T09+1],0     { VOID SUIT ? }
  JNE   @A0_28_2
  CMP   byte [EBX+NSUIT_H_T09],0       { PARTNER IS NOT VOID ? }
  JG    @A0_29

@A0_28_2:
  ADD   BX,4
  CMP   BX,16
  JGE   @A0_30
  ADD   ESI,C_SPLEN_
  JMP   @A0_28

@A0_29:
  INC   byte [ESI+C_GE0S_]          { GE0S(VOID SUIT)=1 }
  INC   byte [GE0T_T09+1]              { GE0ST=1 }

 {         **** ADJUST NO ENTRY SIDE WINNER **** }

@A0_30:
  CMP   [TSUIT_H_T09],4                { TRUMP CONTRACT ? }
  JE    @A0_32

  XOR   BX,BX
  MOV   BL,[TSUIT_H_T09]
  SHL   BX,2
  MOV   AX, word [EBX+NSUIT_H_T09]
  MOV   CH,0                        { CH: TRUMP SHORT SIDE (0=N, 1=S) }
  CMP   AL,AH
  JL    @A0_30_2
  JE    @A0_32
  MOV   CH,1

@A0_30_2:
  CMP   CH,[LEAD_H_T09]                { TRUMP SHORT SIDE IS LEAD SIDE ? }
  JNE   @A0_30_4

  MOV   BL,CH
  MOV   AL, byte [EBX+GE0T_T09]
  ADD   AL,[GE0COMT_T09]
  CMP   AL,0                        { GE0T(TRUMP SHORT SIDE)+GE0COMT=0 ? }
  JNE   @A0_32
  JMP   @A0_30_10

@A0_30_4:
  CMP   [CLSR_T09],7                   { CLSR=OFF ? (OPPONENT LEAD ?) }
  JNE   @A0_32
  MOV   BL,CH
  MOV   AL, byte [EBX+GE0T_T09]
  ADD   AL,[GE0COMT_T09]
  CMP   AL,1                        { GE0T(TRUMP SHORT SIDE)+GE0COMT=1 ? }
  JNE   @A0_32

  MOV   BL,[TSUIT_H_T09]
  MOV   AL,C_SPLEN_
  MUL   BL
  MOV   BX,AX
  MOV   AL, byte [EBX+SPOUT_T09+C_GE0COM_]
  ADD   BL,CH
  ADD   AL, byte [EBX+SPOUT_T09+C_GE0N_]
  CMP   AL,0                        { GE0(TRUMP SHORT SIDE,TSUIT)+GE0COM(TSUIT)=0 ? }
  JNE   @A0_32

  XOR   CL,CL
  XOR   EBX,EBX
  MOV   BL,CH
  MOV   EDI,EBX                     { DI: TRUMP SHORT SIDE }
  MOV   EBX, offset SPOUT_T09

 {         **  LOOP CL = 0, 1, 2, 3 (I:SUIT) ** }

@A0_30_6:
  CMP   CL,[TSUIT_H_T09]
  JE    @A0_30_7
  MOV   AL, byte [EBX+C_GE0COM_]
  ADD   AL, byte [EBX+EDI+C_GE0N_]
  CMP   AL,1                        { GE0COM(I)+GE0(TRUMP SHORT SIDE,I)=1 ? }
  JE    @A0_30_8

@A0_30_7:
  ADD   EBX,C_SPLEN_
  INC   CL
  CMP   CL,4
  JL    @A0_30_6
  JMP   @A0_32

 {         **  END OF LOOP CL  ** }

@A0_30_8:
  XOR   DI,1
  MOV   AL, byte [EBX+EDI+C_GE0N_]
  SUB   AL, byte [EBX+EDI+C_W0TN_]
  CMP   AL,0                        { GE0(TRUMP LONG SIDE,I)-W0T(TRUMP LONG SIDE,I)=0 }
  JNE   @A0_32                      { (ENTRY IS PROTECTED) ? }


@A0_30_10:
  XOR   EBX,EBX
  MOV   BL,[TSUIT_H_T09]
  SHL   BX,2
  MOV   DX, word [EBX+NSUIT_H_T09+2]   { DL: ORIGINAL TRUMP EAST, DH: WEST}
  MOV   CL,0                        { SET LOOP COUNTER. }
  MOV   ESI, offset SPOUT_T09          { SI: SPOUT }

 {        *** SUIT LOOP  CL = 0 TO 3 *** }
@A0_31:
  CMP   CL,[TSUIT_H_T09]               { TRUMP SUIT ? }
  JE    @A0_31_8
  CMP   byte [ESI+C_W0_],0          { W0(I)=0 ? }
  JE    @A0_31_8
  MOV   BL,CL
  SHL   BX,2
  MOV   AX, word [EBX+NSUIT_H_T09+2]
  ADD   BL,CH
  XOR   BX,1
  CMP   byte [EBX+NSUIT_H_T09],0       { TRUMP LONG SIDE IS VOID (SHORT SIDE'S WINNER) ? }
  JNE   @A0_31_8
  CMP   DL,0
  JG    @A0_31_2
  MOV   AL,13

@A0_31_2:
  CMP   DH,0
  JG    @A0_31_4
  MOV   AH,13

@A0_31_4:
  CMP   AL,AH
  JLE   @A0_31_6
  MOV   AL,AH                       { AL: TRICKS UNTIL EW CAN RUFF }

@A0_31_6:
  MOV   AH, byte [ESI+C_W0_]
  CMP   AH,AL                       { W0(I)>TRICKS UNTIL EW CAN RUFF ? }
  JLE   @A0_31_8
  SUB   AH,AL
  ADD   byte [ESI+C_WE0_],AH        { WE0(I)=WE0(I)+W0(I)-TRICKS UNTIL EW CAN RUFF}
  MOV   byte [ESI+C_W0_],AL         { W0(I)=TRICKS UNTIL EW CAN RUFF }

@A0_31_8:
  ADD   ESI,C_SPLEN_
  INC   CL
  CMP   CL,3
  JLE   @A0_31
  JMP   @A1

 {         **** ADJUST ONLY TRUMP ENTRY SIDE WINNER **** }

@A0_32:
  XOR   EBX,EBX
  CMP   [TSUIT_H_T09],4                { TRUMP CONTRACT ? }
  JE    @A0_34

  MOV   BL,[TSUIT_H_T09]
  SHL   BX,2
  MOV   AX, word [EBX+NSUIT_H_T09]
  MOV   CH,0                        { CH: TRUMP SHORT SIDE (0=N, 1=S) }
  CMP   AL,AH
  JL    @A0_32_2
  JE    @A0_34
  MOV   CH,1
  MOV   AL,AH

@A0_32_2:
  MOV   BL,CH
  SUB   AL, byte [EBX+W0T_H_T09]
  MOV   BL,[TSUIT_H_T09]
  SHL   BX,2
  MOV   DX, word [EBX+NSUIT_H_T09+2]
  CMP   DL,DH
  JGE   @A0_32_4
  MOV   DL,DH

@A0_32_4:
  CMP   AL,DL                       { NSUIT(TRUMP SHORT SIDE,TSUIT)-WOT(TRUMP SHORT SIDE) }
  JGE   @A0_34                      { < max(NSUIT(E,TSUIT),NSUIT(W,TSUIT)) ? }

  MOV   BL,[TSUIT_H_T09]
  MOV   AL,C_SPLEN_
  MUL   BL
  MOV   BX,AX
  MOV   CL, byte [EBX+SPOUT_T09+C_GE0COM_]
  ADD   BL,CH
  ADD   CL, byte [EBX+SPOUT_T09+C_GE0N_]
  MOV   BL,CH
  ADD   CL, byte [EBX+W0T_H_T09]
  MOV   AL, byte [EBX+GE0T_T09]
  ADD   AL,[GE0COMT_T09]
  CMP   AL,CL                       { GE0T(TRUMP SHORT SIDE)+GE0COMT= }
  JE    @A0_32_12                   {   GE0(TRUMP SHORT SIDE,TSUIT) + }
  INC   CL                          {   WOT(TRUMP SHORT SIDE) +       }
  CMP   AL,CL                       {   GE0COM(TSUIT) + ALPHA         }
  JNE   @A0_34
                                    { / ALPHA=1: TRUMP SHORT SIDE HAS ONE OUTSIDE ENTRY / }
  CMP   [CLSR_T09],7                   { CLSR=OFF ? (OPPONENT LEAD ?) }
  JNE   @A0_34
  XOR   CL,CL
  XOR   EBX,EBX
  MOV   BL,CH
  MOV   EDI,EBX                     { DI: TRUMP SHORT SIDE }
  MOV   EBX, offset SPOUT_T09

 {         **  LOOP CL = 0, 1, 2, 3 (I:SUIT) ** }

@A0_32_6:
  CMP   CL,[TSUIT_H_T09]
  JE    @A0_32_7
  MOV   AL, byte [EBX+C_GE0COM_]
  ADD   AL, byte [EBX+EDI+C_GE0N_]
  CMP   AL,1                        { GE0COM(I)+GE0(TRUMP SHORT SIDE,I)=1 ? }
  JE    @A0_32_8

@A0_32_7:
  ADD   EBX,C_SPLEN_
  INC   CL
  CMP   CL,4
  JL    @A0_32_6
  JMP   @A0_34

 {         **  END OF LOOP CL  ** }

@A0_32_8:
  XOR   DI,1
  MOV   AL, byte [EBX+EDI+C_GE0N_]
  SUB   AL, byte [EBX+EDI+C_W0TN_]
  CMP   AL,0                        { GE0(TRUMP LONG SIDE,I)-W0T(TRUMP LONG SIDE,I)=0 }
  JNE   @A0_34                      { (ENTRY IS PROTECTED) ? }

@A0_32_12:
  XOR   EBX,EBX
  MOV   BL,[TSUIT_H_T09]
  SHL   BX,2
  MOV   DX, word [EBX+NSUIT_H_T09+2]   { DL: ORIGINAL TRUMP EAST, DH: WEST}
  MOV   BL,CH
  ADD   DL, byte [EBX+W0T_H_T09]
  ADD   DH, byte [EBX+W0T_H_T09]
  MOV   BL,[TSUIT_H_T09]
  SHL   BX,2
  ADD   BL,CH
  SUB   DL, byte [EBX+NSUIT_H_T09]     { DL: EAST TRUMP AFTER DRAWING }
  JNS   @A0_32_14                   { NSUIT(TRUMP SHORT SIDE,TSUIT)-WOT(TRUMP SHORT SIDE) TIMES }
  MOV   DL,0

@A0_32_14:
  SUB   DH, byte [EBX+NSUIT_H_T09]     { DH: WEST TRUMP AFTER DRAWING }
  JNS   @A0_32_16                   { NSUIT(TRUMP SHORT SIDE,TSUIT)-WOT(TRUMP SHORT SIDE) TIMES }
  MOV   DH,0

@A0_32_16:
  MOV   CL,0                        { SET LOOP COUNTER. }
  MOV   ESI, offset SPOUT_T09          { SI: SPOUT }

 {        *** SUIT LOOP  CL = 0 TO 3 *** }
@A0_33:
  CMP   CL,[TSUIT_H_T09]               { TRUMP SUIT ? }
  JE    @A0_33_8
  CMP   byte [ESI+C_W0_],0          { W0(I)=0 ? }
  JE    @A0_33_8
  MOV   BL,CL
  SHL   BX,2
  MOV   AX, word [EBX+NSUIT_H_T09+2]
  ADD   BL,CH
  XOR   BX,1
  CMP   byte [EBX+NSUIT_H_T09],0       { (TRUMP LONG SIDE IS VOID) OR (ACE SINGLETON AND W0(I)>=2 ? }
  JE    @A0_33_1                    { (THE SUIT HAS NO ENTRY TO LONG SIDE) }
  SHL   BX,1
  CMP   word [EBX+RNK_H_T09],1
  JNE   @A0_33_8
  CMP   byte [ESI+C_W0_],2          { W0(I)>=2 ? }
  JL    @A0_33_8

@A0_33_1:
  CMP   DL,0
  JG    @A0_33_2
  MOV   AL,13

@A0_33_2:
  CMP   DH,0
  JG    @A0_33_4
  MOV   AH,13

@A0_33_4:
  CMP   AL,AH
  JLE   @A0_33_5
  MOV   AL,AH                       { AL: TRICKS UNTIL EW CAN RUFF }

@A0_33_5:
  MOV   AH, byte [ESI+C_W0_]
  CMP   byte [ESI+C_TOPW_],AH       { TOPW(I)>=W0(I) ? }
  JGE   @A0_33_7
  CMP   byte [ESI+C_TOPW_],AL       { TOPW(I)>=TRICKS UNTIL EW CAN RUFF ? }
  JGE   @A0_33_7
  CMP   byte [ESI+C_W0TN_],0
  JE    @A0_33_6
  SUB   AL, byte [ESI+C_W0TN_]      { TRICKS UNTIL EW CAN RUFF=...-NS RUFF }
  JNS   @A0_33_6B
  MOV   AL,0
  JMP   @A0_33_6B

@A0_33_6:
  CMP   byte [ESI+C_W0TS_],0
  JE    @A0_33_6B
  SUB   AL, byte [ESI+C_W0TS_]      { TRICKS UNTIL EW CAN RUFF=...-NS RUFF }
  JNS   @A0_33_6B
  MOV   AL,0

@A0_33_6B:
  CMP   AL, byte [ESI+C_TOPW_]      { AL LEAST TOPW(I) CAN BE CASHED }
  JGE   @A0_35_7
  MOV   AL, byte [ESI+C_TOPW_]

@A0_33_7:
  CMP   AH,AL                       { W0(I)>TRICKS UNTIL EW CAN RUFF ? }
  JLE   @A0_33_8
  SUB   AH,AL
  ADD   byte [ESI+C_WE0_],AH        { WE0(I)=WE0(I)+W0(I)-TRICKS UNTIL EW CAN RUFF}
  MOV   byte [ESI+C_W0_],AL         { W0(I)=TRICKS UNTIL EW CAN RUFF }

@A0_33_8:
  ADD   ESI,C_SPLEN_
  INC   CL
  CMP   CL,3
  JLE   @A0_33
  JMP   @A1

 {         **** ADJUST NO ENTRY CASE TO TRUMP LONG SIDE **** }

@A0_34:
  XOR   EBX,EBX
  CMP   [TSUIT_H_T09],4                { TRUMP CONTRACT ? }
  JE    @A1
  CMP   [CLSR_T09],7                   { CLSR=7 ? }
  JE    @A1

  MOV   BL,[TSUIT_H_T09]
  SHL   BX,2
  MOV   AX, word [EBX+NSUIT_H_T09]
  SUB   AX, word [W0T_H_T09]  

  MOV   CH,0                        { CH: TRUMP SHORT SIDE (0=N, 1=S) }
  CMP   AL,AH                       {     AFTER NO LOSE RUFF          }
  JL    @A0_34_2
  JE    @A1
  MOV   CH,1
  MOV   AL,AH

@A0_34_2:
  MOV   BL,[TSUIT_H_T09]
  SHL   BX,2
  MOV   DX, word [EBX+NSUIT_H_T09+2]
  CMP   DL,DH
  JGE   @A0_34_4
  MOV   DL,DH

@A0_34_4:
  CMP   DL,0                        { W0(TRUMP)>=max(NSUIT(E,TSUIT),NSUIT(W,TSUIT))>0 ? }
  JE    @A1
  MOV   ESI,[TSINDEX_T09]
  CMP   byte [ESI+C_W0_],DL
  JL    @A1

  MOV   BL,CH
  MOV   CL, byte [EBX+W0T_H_T09]
  XOR   BX,1
  MOV   AL, byte [EBX+GE0T_T09]
  ADD   AL,[GE0COMT_T09]
  CMP   BL,[CLSR_T09]
  JNE   @A0_34_6
  INC   AL

@A0_34_6:
  CMP   AL,CL                       { GE0T(TRUMP LONG SIDE)+GE0COMT+ALPHA }
  JG    @A1                         {   =< WOT(TRUMP SHORT SIDE)          }
                                    { ALPHA=1  IF CLSR=TRUMP LONG SIDE    }
                                    {      =0  OTHERWISE                  }
  XOR   EBX,EBX
  MOV   BL,[TSUIT_H_T09]
  SHL   BX,2
  MOV   DX, word [EBX+NSUIT_H_T09+2]   { DL: ORIGINAL TRUMP EAST, DH: WEST}
  MOV   BL,CH
  ADD   DL, byte [EBX+W0T_H_T09]
  ADD   DH, byte [EBX+W0T_H_T09]
  MOV   BL,[TSUIT_H_T09]
  SHL   BX,2
  ADD   BL,CH
  SUB   DL, byte [EBX+NSUIT_H_T09]     { DL: EAST TRUMP AFTER DRAWING }
  JNS   @A0_34_14                   { NSUIT(TRUMP SHORT SIDE,TSUIT)-WOT(TRUMP SHORT SIDE) TIMES }
  MOV   DL,0

@A0_34_14:
  SUB   DH, byte [EBX+NSUIT_H_T09]     { DH: WEST TRUMP AFTER DRAWING }
  JNS   @A0_34_16                   { NSUIT(TRUMP SHORT SIDE,TSUIT)-WOT(TRUMP SHORT SIDE) TIMES }
  MOV   DH,0

@A0_34_16:
  MOV   CL,0                        { SET LOOP COUNTER. }
  MOV   ESI, offset SPOUT_T09          { SI: SPOUT }

 {        *** SUIT LOOP  CL = 0 TO 3 *** }
@A0_35:
  CMP   CL,[TSUIT_H_T09]               { TRUMP SUIT ? }
  JE    @A0_35_8
  MOV   AL, byte [ESI+C_W0_]
  CMP   AL,0                        { W0(I)=0 ? }
  JE    @A0_35_8
  MOV   BL,CL
  SHL   BX,2
  ADD   BL,CH
  XOR   BX,1
  CMP   AL, byte [EBX+NSUIT_H_T09]     { W0(I)>NSUIT(TRUMP LONG SIDE,I) ? }
  JLE   @A0_35_8                    { SHORT SIDE'S WINNER AND CAN DISCARD FROM LONG SIDE ? }

  MOV   BL,CL
  SHL   BX,2
  MOV   AX, word [EBX+NSUIT_H_T09+2]
  CMP   DL,0
  JG    @A0_35_2
  MOV   AL,13

@A0_35_2:
  CMP   DH,0
  JG    @A0_35_4
  MOV   AH,13

@A0_35_4:
  CMP   AL,AH
  JLE   @A0_35_5
  MOV   AL,AH                       { AL: TRICKS UNTIL EW CAN RUFF }

@A0_35_5:
  MOV   AH, byte [ESI+C_W0_]
  CMP   byte [ESI+C_TOPW_],AH       { TOPW(I)>=W0(I) ? }
  JGE   @A0_35_7
  CMP   byte [ESI+C_TOPW_],AL       { TOPW(I)>=TRICKS UNTIL EW CAN RUFF ? }
  JGE   @A0_35_7
  CMP   byte [ESI+C_W0TN_],0
  JE    @A0_35_6
  SUB   AL, byte [ESI+C_W0TN_]      { TRICKS UNTIL EW CAN RUFF=...-NS RUFF }
  JNS   @A0_35_6B
  MOV   AL,0
  JMP   @A0_35_6B

@A0_35_6:
  CMP   byte [ESI+C_W0TS_],0
  JE    @A0_35_6B
  SUB   AL, byte [ESI+C_W0TS_]      { TRICKS UNTIL EW CAN RUFF=...-NS RUFF }
  JNS   @A0_35_6B
  MOV   AL,0

@A0_35_6B:
  CMP   AL, byte [ESI+C_TOPW_]      { AL LEAST TOPW(I) CAN BE CASHED }
  JGE   @A0_35_7
  MOV   AL, byte [ESI+C_TOPW_]

@A0_35_7:
  CMP   AH,AL                       { W0(I)>TRICKS UNTIL EW CAN RUFF ? }
  JLE   @A0_35_8
  CMP   byte [ESI+C_W1_],0
  JNE   @A0_35_7B
  MOV   byte [ESI+C_LL1_],0         { LL1(I)=0 IF W1(I)=0 }

@A0_35_7B:
  SUB   AH,AL
  ADD   byte [ESI+C_W1_],AH         { W1(I)=W1(I)+W0(I)-TRICKS UNTIL EW CAN RUFF}
  MOV   byte [ESI+C_W0_],AL         { W0(I)=TRICKS UNTIL EW CAN RUFF }

@A0_35_8:
  ADD   ESI,C_SPLEN_
  INC   CL
  CMP   CL,3
  JLE   @A0_35

 {         **** POSITIONAL ENTRY **** }

@A1:
  XOR   EBX,EBX
  XOR   ESI,ESI
  XOR   EDI,EDI
  MOV   AL,[EPT_T09]
  SUB   AL,[GEPT_T09]
  DEC   AL                          { EPT-GEPT-1>=0 ? }
  JS    @A1_0
  MOV   [CLSR_T09],7                   { CLSR=OFF }
  JMP   @A1_1

@A1_0:
  XOR   AL,AL

@A1_1:
  MOV   DL,AL                       { DL: LENT=max(EPT-GEPT-1,0) }
  MOV   BX,12                       { SET LOOP COUNTER. }

 {         ** LOOP B  BX = 12,8,4,0 ** }

@A1_2:
  MOV   ESI, dword [EBX+INDEX_T09]     { GET INDEX POINTER. }
  AND   DL,DL                       { LENT>0 ? }
  JNZ   @A1_2_0
  CMP   ESI,[DSINDEX_T09]              { I=DSUIT ? }
  JE    @A1_2_0
  JMP   @A1_4

@A1_2_0:
  CMP   byte [ESI+C_EP_],1          { EP(I)="ON" ? }
  JNE   @A1_4
  CMP   byte [ESI+C_GEP_],0         { GEP(I)="OFF" ? }
  JNE   @A1_4

  CMP   byte [ESI+C_W0TN_],0        { W0TN(I)=0 AND W0TS(I)=0 ? }
  JNE   @A1_2_1
  CMP   byte [ESI+C_W0TS_],0
  JNE   @A1_2_1
  MOV   byte [ESI+C_CLS_],7         { CLS(I)="OFF" }
  JMP   @A1_2_2

@A1_2_1:
  MOV   byte [ESI+C_CLS_],6         { CLS(I)="SEMI-OFF" }

@A1_2_2:
  DEC   DL                          { LENT=LENT-1 }
  CMP   [LEAD_H_T09],0
  JNE   @A1_3
  INC   byte [ESI+C_E0N_]           { E0N(I)=E0N(I)+1  IF LEAD="N" }

@A1_3:
  CMP   [LEAD_H_T09],1
  JNE   @A1_6
  INC   byte [ESI+C_E0S_]           { E0S(I)=E0S(I)+1  IF LEAD="S" }
  JMP   @A1_6

@A1_4:
  MOV   AL,[LEAD_H_T09]
  CMP   AL,1
  JLE   @A1_5
  MOV   AL,7

@A1_5:
  MOV   byte [ESI+C_CLS_],AL        { CLS(I)=LEAD SIDE }

@A1_6:
  SUB   BX,4
  JNS   @A1_2

 {         ** END OF LOOPB ** }

 {         **** EACH SIDE HAS NO ENTRY EXCEPTING OVERTAKE SUIT *** }

 {         ** CHECK NORTH ** }

  XOR   ESI,ESI
  MOV   AL,byte [GE0T_T09]
  ADD   AL,[GE0COMT_T09]               { NO ENTRY TO NORTH? }
  CMP   AL,0
  JE    @A1_8_1
  JMP   @A1_9

@A1_8_1:
  CMP   [POVT2S_T09],4                 { SOUTH OVERTAKE NORTH'S ENTRY? }
  JNE   @A1_8_2
  JMP   @A1_9

@A1_8_2:
  XOR   CX,CX                       { CL:TOTAL OF E0N, CH: NO LOSE WINNER }
  MOV   BX,C_SPLEN_
  ADD   BX,C_SPLEN_
  ADD   BX,C_SPLEN_
  MOV   DL,3                        { DL: SUIT NO. }

@A1_8_3:
  CMP   byte [EBX+SPOUT_T09+C_E0N_],0
  JE    @A1_8_4
  CMP   [TSUIT_H_T09],DL               { TRUMP SUIT ? }
  JE    @A1_8_4
  ADD   CL, byte [EBX+SPOUT_T09+C_E0N_]
  ADD   CH, byte [EBX+SPOUT_T09+C_W0_]

@A1_8_4:
  DEC   DL
  SUB   BX,C_SPLEN_
  JNS   @A1_8_3

  CMP   CL,1                        { NEEDED ENTRY TO NORTH IS 1? }
  JNE   @A1_9
  XOR   BX,BX
  MOV   BL,[POVT2S_T09]
  MOV   AX,C_SPLEN_
  MUL   BX
  XOR   ESI,ESI
  MOV   SI,AX
  ADD   ESI, offset SPOUT_T09          { SI: OVERTAKE SUIT POINTER }
  MOV   AH, byte [ESI+C_W0_]        { AH: NO LOSE WINNER OF OVERTAKE SUIT }

  CMP   byte [GE0T_T09+1],1            { GE0ST=1 (ONLY ONE ENTRY TO SOUTH?) }
  JNE   @A1_8_7
  MOV   BX,C_SPLEN_
  ADD   BX,C_SPLEN_
  ADD   BX,C_SPLEN_

@A1_8_5:
  CMP   byte [EBX+SPOUT_T09+C_E0S_],0
  JE    @A1_8_6
  ADD   AH, byte [EBX+SPOUT_T09+C_W0_] { AH: NO LOSE WINNER OF OVERTAKE SUIT }
 {                                          AND SUITS THAT NEEDS ENTRY TO SOUTH. }
@A1_8_6:
  SUB   BX,C_SPLEN_
  JNS   @A1_8_5

@A1_8_7:
  CMP   AH,CH                       { NON-OVERTAKE IS BETTER THAN OVERTAKE ? }
  JG    @A1_9
 {                                  / REJECT OVERTAKE / }
  MOV   AL, byte [ESI+C_W0_]
  MOV   byte [ESI+C_WE0_],AL        { WE0[POVT2S]=W0 }
  MOV   byte [ESI+C_W0_],1          { W0[POVT2S]=1 }
  MOV   byte [ESI+C_GE0N_],1        { GE0N[POVT2S]=1 }
  MOV   byte [GE0T_T09],1              { GE0NT=1 }
  MOV   AL, byte [ESI+C_GE0S_]
  SUB   byte [GE0T_T09+1],AL           { GE0ST=GE0ST-GE0S[POVT2S] }
  MOV   byte [ESI+C_GE0S_],0        { GE0S[POVT2S]=0 }
  JMP   @A2


 {         ** CHECK SOUTH ** }

@A1_9:
  MOV   AL, byte [GE0T_T09+1]
  ADD   AL,[GE0COMT_T09]               { NO ENTRY TO SOUTH? }
  CMP   AL,0
  JE    @A1_9_1
  JMP   @A2

@A1_9_1:
  CMP   [POVT2N_T09],4                 { NORTH OVERTAKE SOUTH'S ENTRY? }
  JNE   @A1_9_2
  JMP   @A2

@A1_9_2:
  XOR   CX,CX                       { CL:TOTAL OF E0S, CH: NO LOSE WINNER }
  MOV   BX,C_SPLEN_
  ADD   BX,C_SPLEN_
  ADD   BX,C_SPLEN_
  MOV   DL,3                        { DL: SUIT NO. }

@A1_9_3:
  CMP   byte [EBX+SPOUT_T09+C_E0S_],0
  JE    @A1_9_4
  CMP   [TSUIT_H_T09],DL               { TRUMP SUIT ? }
  JE    @A1_9_4
  ADD   CL, byte [EBX+SPOUT_T09+C_E0S_]
  ADD   CH, byte [EBX+SPOUT_T09+C_W0_]

@A1_9_4:
  DEC   DL
  SUB   BX,C_SPLEN_
  JNS   @A1_9_3

  CMP   CL,1                        { NEEDED ENTRY TO SOUTH IS 1? }
  JNE   @A2
  XOR   BX,BX
  MOV   BL,[POVT2N_T09]
  MOV   AX,C_SPLEN_
  MUL   BX
  XOR   ESI,ESI
  MOV   SI,AX
  ADD   ESI, offset SPOUT_T09          { SI: OVERTAKE SUIT POINTER }
  MOV   AH, byte [ESI+C_W0_]        { AH: NO LOSE WINNER OF OVERTAKE SUIT }

  CMP   byte [GE0T_T09],1              { GE0NT=1 (ONLY ONE ENTRY TO NORTH?) }
  JNE   @A1_9_7
  MOV   BX,C_SPLEN_
  ADD   BX,C_SPLEN_
  ADD   BX,C_SPLEN_

@A1_9_5:
  CMP   byte [EBX+SPOUT_T09+C_E0N_],0
  JE    @A1_9_6
  ADD   AH, byte [EBX+SPOUT_T09+C_W0_] { AH: NO LOSE WINNER OF OVERTAKE SUIT }
 {                                          AND SUITS THAT NEEDS ENTRY TO NORTH. }
@A1_9_6:
  SUB   BX,C_SPLEN_
  JNS   @A1_9_5

@A1_9_7:
  CMP   AH,CH                       { NON-OVERTAKE IS BETTER THAN OVERTAKE ? }
  JG    @A2
 {                                  / REJECT OVERTAKE / }
  MOV   AL, byte [ESI+C_W0_]
  MOV   byte [ESI+C_WE0_],AL        { WE0[POVT2N]=W0 }
  MOV   byte [ESI+C_W0_],1          { W0[POVT2]=1 }
  MOV   byte [ESI+C_GE0S_],1        { GE0S[POVT2N]=1 }
  MOV   byte [GE0T_T09+1],1            { GE0ST=1 }
  MOV   AL, byte [ESI+C_GE0N_]
  SUB   byte [GE0T_T09],AL             { GE0NT=GE0NT-GE0N[POVT2N] }
  MOV   byte [ESI+C_GE0N_],0        { GE0N[POVT2N]=0 }


 {         **** CHECK ENTRY CONDITION (1 SUIT) **** }

@A2:
  MOV   BX,12                       { SET LOOP COUNTER }
  MOV   [CHECK_T09],0                  { CHECK="OFF" }

 {         ** LOOP C  BX = 12, 8, 4, 0 ** }

@A2_1:
  MOV   ESI, dword [EBX+INDEX_T09]     { GET INDEX POINTER }
  MOV   AX, word [GE0T_T09]            { GS=GE0ST-GE0S(I) }
  SUB   AX, word [ESI+C_GE0N_]            { GN=GE0NT-GE0N(I) }
  MOV   [GN_T09],AL
  MOV   [GS_T09],AH
  MOV   AL,[GE0COMT_T09]
  SUB   AL, byte [ESI+C_GE0COM_]    { GC=GE0COMT-GE0COM(I) }
  MOV   [GC_T09],AL

 {############################################################## }

  {***** CHECK TRUMP RELATED ENTRY BEFORE CASHING WINNER *****}

  CMP   [TSUIT_H_T09],4                { TSUIT=4? }
  JNE   @A2_2B
  JMP   @A2_V

@A2_2B:
  CMP   ESI,[TSINDEX_T09]              { I=TSUIT? }
  JNE   @A2_2D
  JMP   @A2_V

@A2_2D:
  XOR   CX,CX                       { CX: SUIT }
  MOV   EAX,ESI
  SUB   EAX, offset SPOUT_T09
  JZ    @A2_3
  INC   CX
  SUB   EAX,C_SPLEN_
  JZ    @A2_3
  INC   CX
  SUB   EAX,C_SPLEN_
  JZ    @A2_3
  INC   CX

@A2_3:
  SHL   CX,2                        { CX: BASE INDEX TO SUIT I }
  MOV   [SUITI_T09],CL
  XOR   AX,AX
  MOV   AL,[TSUIT_H_T09]
  SHL   AX,2                        { AX: BASE INDEX TO SUIT TSUIT }

  XOR   EDI,EDI
  MOV   DI,CX
  MOV   DL, byte [NSUIT_H_T09+EDI+2]
  MOV   DH, byte [NSUIT_H_T09+EDI+3]
  MOV   DI,AX
  CMP   byte [NSUIT_H_T09+EDI+2],0     { NEGLECT IF NO TRUMPS }
  JNE   @A2_3B
  MOV   DL,13

@A2_3B:
  CMP   byte [NSUIT_H_T09+EDI+3],0     { NEGLECT IF NO TRUMPS }
  JNE   @A2_3C
  MOV   DH,13

@A2_3C:
  CMP   DH,DL
  JLE   @A2_3D
  MOV   DH,DL

@A2_3D:
  MOV   [MINW0_T09],DH                 { MINW0=min(NSUIT(EAST,I),NSUIT(WEST,I)) }
  CMP   DH,0                        { MINW0>0 ? }
  JE    @A2_3H
  MOV   DI,AX
  MOV   DX, word [NSUIT_H_T09+EDI]
  CMP   DL,DH
  JL    @A2_3G
  JE    @A2_3H
                                    { / NSUIT(N,TSUIT)>NSUIT(S,TSUIT) / }
  CMP   byte [ESI+C_E0S_],0
  JE    @A2_3H                      { EOS(I)>0 ? }
  MOV   DI,CX
  MOV   DL, byte [NSUIT_H_T09+EDI]
  CMP   DL, byte [ESI+C_W0_]        { NSUIT(N,I)>=W0(I) ? }
  JL    @A2_3H
  INC   [MINW0_T09]                    { MINW0=MINW0+ALPHA(=1) }
  JMP   @A2_3H

@A2_3G:                             { / NSUIT(N,TSUIT)<NSUIT(S,TSUIT) / }
  CMP   byte [ESI+C_E0N_],0
  JE    @A2_3H                      { EON(I)>0 ? }
  MOV   DI,CX
  MOV   DL, byte [NSUIT_H_T09+EDI+1]
  CMP   DL, byte [ESI+C_W0_]        { NSUIT(S,I)>=W0(I) ? }
  JL    @A2_3H
  INC   [MINW0_T09]                    { MINW0=MINW0+ALPHA(=1) }

@A2_3H:
  CMP   byte [ESI+C_W0TN_],0
  JNE   @A2_3J
  CMP   byte [ESI+C_W0TS_],0
  JNE   @A2_3J
  MOV   DL, byte [ESI+C_W0_]        { DL: BETA=W0(I) IF W0TN(I)=W0TS(I)=0 }
  JMP   @A2_3N

@A2_3J:
  MOV   DI,CX
  MOV   DL, byte [NSUIT_H_T09+EDI]
  CMP   DL, byte [NSUIT_H_T09+EDI+1]
  JLE   @A2_3K
  MOV   DL, byte [NSUIT_H_T09+EDI+1]

@A2_3K:
  CMP   DL, byte [ESI+C_TOPW_]
  JGE   @A2_3N
  MOV   DL, byte [ESI+C_TOPW_]      { DL: BETA=max(TOPW(I),min(NSUIT(N,I),NSUIT(S,I))) }

@A2_3N:
  MOV   DH,[MINW0_T09]
  CMP   DH,DL                       { MINW0>=BETA ? }
  JL    @A2_3P
  JMP   @A2_V

@A2_3P:
  MOV   [TRCASH_T09],0                 { TRCASH=0 }
  MOV   DI,CX
  CMP   byte [NSUIT_H_T09+EDI+2],DH    { NSUIT(EAST,I)=<MINW0 ? }
  JG    @A2_4
  MOV   DI,AX
  MOV   DL, byte [NSUIT_H_T09+EDI+2]
  MOV   [TRCASH_T09],DL                { TRCASH=NSUIT(EAST,TSUIT) }

@A2_4:
  MOV   DI,CX
  CMP   byte [NSUIT_H_T09+EDI+3],DH    { NSUIT(WEST,I)=<MINW0 ? }
  JG    @A2_5
  MOV   DI,AX
  MOV   DL, byte [NSUIT_H_T09+EDI+3]
  CMP   [TRCASH_T09],DL                { TRCASH=max(TRCASH,NSUIT(WEST,TSUIT)) }
  JGE   @A2_5
  MOV   [TRCASH_T09],DL

@A2_5:
  CMP   [TRCASH_T09],1
  JG    @A2_6
  JMP   @A2_G
                                    {/ TRUMP SUIT ENTRY /}
@A2_6:
  MOV   DI,AX
  MOV   DL, byte [NSUIT_H_T09+EDI]
  INC   DL
  SUB   DL, byte [W0T_H_T09]
  SUB   DL,[TRCASH_T09]
  JNS   @A2_7
  XOR   DL,DL                       { DL: RTN=max(NSUIT(NORTH,TSUIT) }
                                    {             -W0T(N)-TRCASH+1,0) }

@A2_7:
  MOV   DH, byte [NSUIT_H_T09+EDI+1]
  INC   DH
  SUB   DH, byte [W0T_H_T09+1]
  SUB   DH,[TRCASH_T09]
  JNS   @A2_8
  XOR   DH,DH                       { DH: RTS=max(NSUIT(SOUTH,TSUIT) }
                                    {             -W0T(S)-TRCASH+1,0) }

@A2_8:
  MOV   CL,DL
  CMP   CL,DH
  JLE   @A2_9
  MOV   CL,DH                       { CL: RTCOM=min(RTN,RTS) }

@A2_9:
  MOV   EDI,[TSINDEX_T09]
  MOV   AL, byte [EDI+C_GE0N_]
  SUB   AL,DL
  JNS   @A2_A
  XOR   AL,AL

@A2_A:
  MOV   AH, byte [ESI+C_E0N_]
  ADD   AH,AL
  SUB   AH,[GN_T09]
  JNS   @A2_B
  XOR   AH,AH
 {                                   DL: LNF=max(0,E0N(I)- }
@A2_B:
  MOV   DL,AH                       {          (GN-max(0,GE0N(TSUIT)-RTN))) }
  MOV   AL, byte [EDI+C_GE0S_]
  SUB   AL,DH
  JNS   @A2_C
  XOR   AL,AL

@A2_C:
  MOV   AH, byte [ESI+C_E0S_]
  ADD   AH,AL
  SUB   AH,[GS_T09]
  JNS   @A2_D
  XOR   AH,AH
 {                                   DH: LSF=max(0,E0S(I)- }
@A2_D:
  MOV   DH,AH                       {          (GS-max(0,GE0S(TSUIT)-RTS))) }
  MOV   AL, byte [EDI+C_GE0COM_]    { }
  SUB   AL,CL
  JNS   @A2_E
  XOR   AL,AL

@A2_E:
  MOV   AH,DL
  ADD   AH,DH
  ADD   AH,AL
  SUB   AH,[GC_T09]
  JNS   @A2_F
  XOR   AH,AH
 {                                   AH: LCF=max(0,LNF+LSF- }
@A2_F:
  CMP   AH,1                        {          (GC-max(0,GE0COM(TSUIT)-RTCOM))) }
  JL    @A2_G
  JMP   @A2_T

@A2_G:
  CMP   [TRCASH_T09],0
  JNE   @A2_G2
  JMP   @A2_V

                                    {/ SUIT IS NO ENTRY OR BLOCKING ? /}
@A2_G2:
  MOV   AL,[TSUIT_H_T09]
  SHL   AX,2
  XOR   EDI,EDI
  MOV   DI,AX                       { DI: BASE INDEX TO SUIT TSUIT }

  MOV   AL, byte [NSUIT_H_T09+EDI]
  CMP   AL, byte [W0T_H_T09]           { NSUIT(N,SUIT)=W0T(N)? }
  JNE   @A2_H
  MOV   AL, byte [GE0T_T09]
  ADD   AL,[GE0COMT_T09]
  CMP   AL, byte [W0T_H_T09]           { GE0NT+GE0COMT<=W0T(N)? }
  JG    @A2_H
  MOV   AL,[SUITI_T09]
  MOV   DI,AX                       { DI: BASE INDEX TO SUIT I }
  CMP   byte [NSUIT_H_T09+EDI+1],0     { NSUIT(S,I)=0 ? }
  JE    @A2_G4
  CMP   byte [NSUIT_H_T09+EDI],2       { NSUIT(N,I)>=2 ? }
  JL    @A2_H
  SHL   DI,1
  CMP   word [RNK_H_T09+EDI+2],1       { SINGLETON TOP WINNER IN SOUTH? }
  JNE   @A2_H

@A2_G4:
  JMP   @A2_T

@A2_H:
  MOV   AL,[TSUIT_H_T09]
  SHL   AX,2
  MOV   DI,AX                       { DI: BASE INDEX TO SUIT TSUIT }

  MOV   AL, byte [NSUIT_H_T09+EDI+1]
  CMP   AL, byte [W0T_H_T09+1]         { NSUIT(S,SUIT)=W0T(S)? }
  JNE   @A2_K
  MOV   AL, byte [GE0T_T09+1]
  ADD   AL,[GE0COMT_T09]
  CMP   AL, byte [W0T_H_T09+1]         { GE0NT+GE0COMT<=W0T(S)? }
  JG    @A2_K
  MOV   AL,[SUITI_T09]
  MOV   DI,AX                       { DI: BASE INDEX TO SUIT I }
  CMP   byte [NSUIT_H_T09+EDI],0       { NSUIT(N,I)=0 ? }
  JE    @A2_H2
  CMP   byte [NSUIT_H_T09+EDI+1],2     { NSUIT(S,I)>=2 ? }
  JL    @A2_K
  SHL   DI,1
  CMP   word [RNK_H_T09+EDI],1         { SINGLETON TOP WINNER IN NORTH? }
  JNE   @A2_K

@A2_H2:
  JMP   @A2_T

                                    {/ RUFFING ENTRY /}
@A2_K:
  XOR   AX,AX
  MOV   AL,[TSUIT_H_T09]
  SHL   AX,2                        { AX: BASE INDEX TO SUIT TSUIT }
  MOV   DI,AX
  MOV   DL, byte [NSUIT_H_T09+EDI]
  SUB   DL,[TRCASH_T09]
  JNS   @A2_K2
  XOR   DL,DL                       { DL: RTN=min(NSUIT(NORTH,TSUIT) }
                                    {             -TRCASH, W0T(N)) }
@A2_K2:
  CMP   DL, byte [W0T_H_T09]
  JLE   @A2_K3
  MOV   DL, byte [W0T_H_T09]

@A2_K3:
  MOV   DH, byte [NSUIT_H_T09+EDI+1]
  SUB   DH,[TRCASH_T09]
  JNS   @A2_K6
  XOR   DH,DH                       { DH: RTS=min(NSUIT(SOUTH,TSUIT) }
                                    {             -TRCASH, W0T(S)) }
@A2_K6:
  CMP   DH, byte [W0T_H_T09+1]
  JLE   @A2_K7
  MOV   DH, byte [W0T_H_T09+1]

@A2_K7:
  MOV   AL, byte [ESI+C_E0N_]
  SUB   AL, byte [GN_T09]
  ADD   AL, byte [W0T_H_T09]
  SUB   AL,DL
  JNS   @A2_K9
  XOR   AL,AL
                                    { DL: LNF=max(0,E0N(I)-          }
@A2_K9:                             {               (GN-W0T(N)+RTN)) }
  MOV   DL,AL
  MOV   AL, byte [ESI+C_E0S_]
  SUB   AL, byte [GS_T09]
  ADD   AL, byte [W0T_H_T09+1]
  SUB   AL,DH
  JNS   @A2_K10
  XOR   AL,AL
                                    { DH: LSF=max(0,E0S(I)-          }
@A2_K10:                            {               (GS-W0T(S)+RTS)) }
  MOV   DH,AL
  MOV   AH,DL
  ADD   AH,DH
  SUB   AH,[GC_T09]
  JNS   @A2_K12
  XOR   AH,AH
                                    { AH: LCF=max(0,LNF+LSF-GC }
@A2_K12:
  CMP   AH,1                        { LCF >=1 ? }
  JL    @A2_V

@A2_T:
  MOV   AL,[MINW0_T09]
  MOV   AH, byte [ESI+C_W0_]
  SUB   AH,AL
  ADD   byte [ESI+C_WE0_],AH        { WE0(I)=WE0(I)+W0(I)-MINW0 }
  MOV   byte [ESI+C_W0_],AL         { W0(I)=MINW0 }

 {############################################################## }

@A2_V:
  CMP   [DSUIT_H_T09],4
  JGE   @A3
  MOV   EDX,[DSINDEX_T09]              { I=DSUIT ? }
  CMP   ESI,EDX
  JNE   @A3
  MOV   EDI,[WSINDEX_T09]
  MOV   AX, word [EDI+C_GE0N_]
  SUB   [GN_T09],AL                    { GN=GN-GE0N(WSUIT) }
  SUB   [GS_T09],AH                    { GS=GS-GE0S(WSUIT) }
  MOV   AL, byte [EDI+C_GE0COM_]    { }
  SUB   [GC_T09],AL                    { GC=GC-GE0COM(WSUIT) }
  PUSH  BX
  MOV   BL,[WSUIT_H_T09]
  SAL   BX,2
  MOV   CL, byte [EBX+NSUIT_H_T09]
  CMP   CL, byte [EBX+NSUIT_H_T09+1]
  JL    @A2_Y
 {                                 /LONG SIDE IS NORTH/ }
  POP   BX
  CMP   byte [EDI+C_GE0N_],0
  JE    @A3
  INC   [GN_T09]                       { G(LONG)=G(LONG)+1 IF GE0N(WSUIT)>0 }
  JMP   @A3
 {                                 /LONG SIDE IS SOUTH/ }
@A2_Y:
  POP   BX
  CMP   byte [EDI+C_GE0S_],0
  JE    @A3
  INC   [GS_T09]                       { G(LONG)=G(LONG)+1 IF GE0S(WSUIT)>0 }

@A3:
  MOV   DX, word [ESI+C_E0N_]
  SUB   DL,[GN_T09]                    { DL: LNF=max(E0N(I)-GN,0) }
  JNS   @A3_1
  XOR   DL,DL
@A3_1:
  SUB   DH,[GS_T09]                    { DH: LSF=max(E0S(I)-GS,0) }
  JNS   @A3_2
  XOR   DH,DH

@A3_2:
  MOV   CL,DL
  ADD   CL,DH
  SUB   CL,[GC_T09]                    { CL: LCF=max(LNF+LSF-GC,0) }
  JLE   @A3_8
  MOV   [CHECK_T09],1                  { CHECK=ON }

 {                                 /CHECK OVERTAKE SUIT/ }
  CMP   DL,0
  JE    @A3_2_4
  CMP   DH,0
  JG    @A3_3
 {                                 /LSF=0, LNF>0/ }
  CMP   [POVT1N_T09],4
  JE    @A3_3
  PUSH  BX
  XOR   BX,BX
  MOV   BL,[POVT1N_T09]
  MOV   AX,C_SPLEN_
  MUL   BX
  POP   BX
  XOR   ESI,ESI
  MOV   SI,AX
  ADD   ESI, offset SPOUT_T09          { SI: SPOUT+POVT1N*C.SPLEN }
  DEC   byte [ESI+C_E0N_]           { E0N(POVT1N)=E0N(POVT1N)-1 }
  JMP   @A3_8
 {                                 /LSF>0, LNF=0/ }
@A3_2_4:
  CMP   [POVT1S_T09],4
  JE    @A3_3
  PUSH  BX
  XOR   BX,BX
  MOV   BL,[POVT1S_T09]
  MOV   AX,C_SPLEN_
  MUL   BX
  POP   BX
  XOR   ESI,ESI
  MOV   SI,AX
  ADD   ESI, offset SPOUT_T09          { SI: SPOUT+POVT1N*C.SPLEN }
  DEC   byte [ESI+C_E0S_]           { E0S(POVT1S)=E0S(POVT1S)-1 }
  JMP   @A3_8

@A3_3:
  DEC   CL
  JZ    @A3_5
 {                                 /LCF>=2/ }
  AND   DL,DL                       { LNF<>0 ? }
  JZ    @A3_4
  DEC   byte [ESI+C_E0N_]           { E0N(I)=E0N(I)-1  IF LNF <> 0 }

@A3_4:
  AND   DH,DH                       { LSF<>0 ? }
  JZ    @A3_8
  DEC   byte [ESI+C_E0S_]           { E0S(I)=E0S(I)-1  IF LSF <> 0 }
  JMP   @A3_8

 {                                 /LCF=1/ }
@A3_5:
  AND   DL,DL                       { LNF=0 ? }
  JZ    @A3_6
  DEC   byte [ESI+C_E0N_]           { E0N(I)=E0N(I)-1  IF LNF <> 0 }
  JMP   @A3_8

@A3_6:
  DEC   byte [ESI+C_E0S_]           { E0S(I)=E0S(I)-1  IF LNF = 0 }
  JMP   @A3_8

@A3_8:
  SUB   BX,4
  JS    @A4
  JMP   @A2_1

 {         ** END OF LOOPC ** }

@A4:
  XOR   ESI,ESI
  XOR   EDI,EDI
  CMP   [CHECK_T09],1                  { CHECK=ON }
  JNE   @A4_A
  JMP   @A8

 {         **** CHECK ENTRY CONDITION  (4 SUIT) **** }

@A4_A:
  MOV   ESI, dword [INDEX_T09]
  MOV   DX, word [ESI+C_E0N_]
  MOV   ESI, dword [INDEX_T09+4]
  ADD   DX, word [ESI+C_E0N_]
  MOV   ESI, dword [INDEX_T09+8]
  ADD   DX, word [ESI+C_E0N_]
  MOV   ESI, dword [INDEX_T09+12]
  ADD   DX, word [ESI+C_E0N_]
  MOV   [E0NT_T09],DL                  { E0NT=sum(E0N(I)) }
  MOV   [E0ST_T09],DH                  { E0ST=sum(E0S(I)) }

  MOV   AX, word [GE0T_T09]
  ADD   AL,[KENT_T09]
  ADD   AH,[KEST_T09]                  { GE0NT=GE0NT+KENT }
  MOV   word [GE0T_T09],AX             { GE0ST=GE0ST+KEST }

  MOV   AL,[E0NT_T09]
  ADD   AL, byte [E0NADJST_T09]
  ADD   AL, byte [E0NADJST_T09+1]
  ADD   AL, byte [E0NADJST_T09+2]
  ADD   AL, byte [E0NADJST_T09+3]
  SUB   AL, byte [GE0T_T09]
  SUB   AL, [GE0COMT_T09]
  JNS   @A4_B
  XOR   AL,AL

@A4_B:
  MOV   AH, byte [W0T_H_T09+1]
  SUB   AH,AL
  JNS   @A4_B2
  XOR   AH,AH
                                    { W0T(S)=max(0, W0T(S)-               }
@A4_B2:                             {        max(0, E0NT+sum(E0NADJST(I)) }
  MOV   byte [W0T_H_T09+1],AH          {               -GE0NT-GE0COMT))      }

  CMP   byte [W0TORG_T09+1],AH         { W0TORG(S)>W0T(S) ? }
  JE    @A4_B4
  CMP   byte [MAXRUF_T09+1],13         { FIRST TIME ? }
  JNE   @A4_B4
  ADD   AH,[W1TSTOT_T09]
  MOV   byte [MAXRUF_T09+1],AH         { MAXRUF(S)=WOT(S)+W1TSTOT IF W0TORG(S)>W0T(S) }
  MOV   [CHECK_T09],1                  { CHECK=ON }

@A4_B4:
  MOV   AL,[E0ST_T09]
  ADD   AL, byte [E0SADJST_T09]
  ADD   AL, byte [E0SADJST_T09+1]
  ADD   AL, byte [E0SADJST_T09+2]
  ADD   AL, byte [E0SADJST_T09+3]
  SUB   AL, byte [GE0T_T09+1]
  SUB   AL, [GE0COMT_T09]
  JNS   @A4_C
  XOR   AL,AL

@A4_C:
  MOV   AH, byte [W0T_H_T09]
  SUB   AH,AL
  JNS   @A4_C2
  XOR   AH,AH
                                    { W0T(N)=max(0, W0T(N)-               }
@A4_C2:                             {        max(0, E0ST+sum(E0SADJST(I)) }
  MOV   byte [W0T_H_T09],AH            {               -GE0ST-GE0COMT))      }

  CMP   byte [W0TORG_T09],AH           { W0TORG(N)>W0T(N) ? }
  JE    @A4_C4
  CMP   byte [MAXRUF_T09],13           { FIRST TIME ? }
  JNE   @A4_C4
  ADD   AH,[W1TNTOT_T09]
  MOV   byte [MAXRUF_T09],AH           { MAXRUF(N)=WOT(N)+W1TNTOT IF W0TORG(N)>W0T(N)}
  MOV   [CHECK_T09],1                  { CHECK=ON }

@A4_C4:
  XOR   AL,AL                       { WENT=0 }
  MOV   AH,[GE0COMT_T09]
  ADD   AH, byte [GE0T_T09]
  CMP   AH,[E0NT_T09]                  { WENT=WENT+1 IF GE0COMT+GE0NT-E0NT>0 }
  JLE   @A4_D
  INC   AL

@A4_D:
  MOV   AH,[GE0COMT_T09]
  ADD   AH, byte [GE0T_T09+1]
  CMP   AH,[E0ST_T09]                  { WENT=WENT+1 IF GE0COMT+GE0ST-E0ST>0 }
  JLE   @A4_0
  INC   AL

@A4_0:
  MOV   [WENT_T09],AL
  SUB   DL, byte [GE0T_T09]
  JNS   @A4_1
  XOR   DL,DL                       { DL: LNF=max(E0NT-GE0NT,0) }

@A4_1:
  SUB   DH, byte [GE0T_T09+1]
  JNS   @A4_2
  XOR   DH,DH                       { DH: LSF=max(E0ST-GE0ST,0) }

@A4_2:
  MOV   CH,DL
  ADD   CH,DH
  SUB   CH,[GE0COMT_T09]
  JG    @A4_3                       { CH: LCF=LNF+LSF-GE0COMT }
  JMP   @A8

@A4_3:
  MOV   [CHECK_T09],1                  { CHECK=ON }

 {                                 /CHECK OVERTAKE SUIT/ }
  CMP   DL,0
  JE    @A4_3_4
  CMP   DH,0
  JG    @A4_4
 {                                 /LSF=0, LNF>0/ }
  CMP   [POVT1N_T09],4
  JE    @A4_4
  XOR   BX,BX
  MOV   BL,[POVT1N_T09]
  MOV   AX,C_SPLEN_
  MUL   BX
  XOR   ESI,ESI
  MOV   SI,AX
  ADD   ESI, offset SPOUT_T09          { SI: SPOUT+POVT1N*C.SPLEN }
  DEC   byte [ESI+C_E0N_]           { E0N(POVT1N)=E0N(POVT1N)-1 }
  JMP   @A8
 {                                 /LSF>0, LNF=0/ }
@A4_3_4:
  CMP   [POVT1S_T09],4
  JE    @A4_4
  XOR   BX,BX
  MOV   BL,[POVT1S_T09]
  MOV   AX,C_SPLEN_
  MUL   BX
  XOR   ESI,ESI
  MOV   SI,AX
  ADD   ESI, offset SPOUT_T09          { SI: SPOUT+POVT1N*C.SPLEN }
  DEC   byte [ESI+C_E0S_]           { E0S(POVT1S)=E0S(POVT1S)-1 }
  JMP   @A8

@A4_4:
  MOV   BX,12                       { SET LOOP COUNTER }

 {         ** LOOP D  BX = 12, 8, 4, 0 ** }

@A5:
  MOV   ESI, dword [EBX+INDEX_T09]     { GET INDEX POINTER }
  CMP   CH,1                        { LCF ? }
  JG    @A6
  JE    @A5_1
  JMP   @A8
 {                                 /LCF=1/ }
@A5_1:
  AND   DL,DL                       { LNF<>0 ? }
  JZ    @A5_2
  CMP   byte [ESI+C_E0N_],0         { E0N(I)<>0 ? }
  JE    @A5_2
  DEC   byte [ESI+C_E0N_]
  JMP   @A8

@A5_2:
  AND   DH,DH                       { LSF<>0 ? }
  JZ    @A5_3
  CMP   byte [ESI+C_E0S_],0         { E0S(I)<>0 ? }
  JE    @A5_3
  DEC   byte [ESI+C_E0S_]
  JMP   @A8

@A5_3:
  JMP   @A7
 {                                 /LCF=2/ }
@A6:
  MOV   [CHK_T09],0                    { CHK=OFF }
  AND   DL,DL                       { LNF<>0 ? }
  JZ    @A6_1
  CMP   byte [ESI+C_E0N_],0         { E0N(I)<>0 ? }
  JE    @A6_1
  DEC   byte [ESI+C_E0N_]           { E0N(I)=E0N(I)-1 }
  DEC   CH                          { LCF=LCF-1 }
  DEC   DL                          { LNF=LNF-1 }
  MOV   [CHK_T09],1                    { CHK=ON }

@A6_1:
  AND   DH,DH                       { LSF<>0 ? }
  JZ    @A6_2
  CMP   byte [ESI+C_E0S_],0         { E0S(I)<>0 ? }
  JE    @A6_2
  DEC   byte [ESI+C_E0S_]           { E0S(I)=E0S(I)-1 }
  DEC   CH
  DEC   DH
  MOV   [CHK_T09],1                    { CHK=ON }

@A6_2:
  CMP   [CHK_T09],0                    { CHK=OFF }
  JE    @A7
  JMP   @A5

@A7:
  SUB   BX,4
  JS    @A8
  JMP   @A5

 {         ** END OF LOOPD ** }

@A8:
  XOR   EDI,EDI
  XOR   ESI,ESI
  CMP   [ITER_T09],10                  { ITER=<10 ? }
  JG    @B1
  CMP   [CHECK_T09],1                  { CHECK=ON ? }
  JE    @A9
  CMP   [ITER_T09],0                   { ITER=0 ? }
  JE    @B1

  MOV   BX,3                        { SET LOOP COUNTER. }
  MOV   ESI,C_SPLEN_
  SAL   ESI,1
  ADD   ESI,C_SPLEN_
  ADD   ESI, offset SPOUT_T09          { SI: SPOUT+3*C.SPLEN }

@A8_2:
  MOV   AX, word [ESI+C_GE0N_]
  MOV   DX, word [ESI+C_GE0NOLD_]
  CMP   AL,DL                       { GE0N(I)>GE0NOLD(I) }
  JG    @A8_4
  CMP   AH,DH                       { GE0S(I)>GE0SOLD(I) }
  JG    @A8_4
  MOV   AL, byte [ESI+C_GE0COM_]
  MOV   DL, byte [ESI+C_GE0COMOLD_]
  CMP   AL,DL                       { GE0COM(I)>GE0COMOLD(I) }
  JG    @A8_4
  SUB   ESI,C_SPLEN_
  DEC   BX
  JNS   @A8_2
  XOR   ESI,ESI
  JMP   @B1

@A8_4:
  XOR   CX,CX                       { CL: E0NPLUS=max(GE0N(I)-GE0NOLD(I))+   }
  MOV   AL, byte [ESI+C_GE0COM_]    {             max(GE0COM(I)-GE0COMOLD(I))}
  MOV   DL, byte [ESI+C_GE0COMOLD_] { CH: E0SPLUS=max(GE0S(I)-GE0SOLD(I))+   }
  CMP   AL,DL                       {             max(GE0COM(I)-GE0COMOLD(I))}
  JLE   @A8_4_2
  SUB   AL,DL
  ADD   CL,AL
  ADD   CH,AL

@A8_4_2:
  MOV   AX, word [ESI+C_GE0N_]
  MOV   DX, word [ESI+C_GE0NOLD_]
  CMP   AL,DL
  JLE   @A8_4_4
  SUB   AL,DL
  ADD   CL,AL

@A8_4_4:
  CMP   AH,DH
  JLE   @A8_5
  SUB   AH,DH
  ADD   CH,AH

@A8_5:
  MOV   BX,3                        { SET LOOP COUNTER. }
  MOV   ESI,C_SPLEN_
  SAL   ESI,1
  ADD   ESI,C_SPLEN_
  ADD   ESI, offset SPOUT_T09          { SI: SPOUT+3*C.SPLEN }

@A8_6:
  MOV   AX, word [ESI+C_GE0N_]
  MOV   DX, word [ESI+C_GE0NOLD_]
  CMP   AL,DL                       { GE0N(I)>GE0NOLD(I) }
  JG    @A8_8
  CMP   AH,DH                       { GE0S(I)>GE0SOLD(I) }
  JG    @A8_8
  MOV   AL, byte [ESI+C_GE0COM_]
  MOV   DL, byte [ESI+C_GE0COMOLD_]
  CMP   AL,DL                       { GE0COM(I)>GE0COMOLD(I) }
  JG    @A8_8
  ADD   byte [ESI+C_E0N_],CL        { E0N(J)=E0N(J)+E0NPLUS }
  ADD   byte [ESI+C_E0S_],CH        { E0S(J)=E0S(J)+E0SPLUS }

@A8_8:
  SUB   ESI,C_SPLEN_
  DEC   BX
  JNS   @A8_6
  JMP   @A9_1

@A9:
  CMP   [ITER_T09],0                   { ITER=0 ? }
  JNE   @A9_3

@A9_1:
  MOV   BX,3                        { SET LOOP COUNTER. }
  MOV   ESI,C_SPLEN_
  SAL   ESI,1
  ADD   ESI,C_SPLEN_
  ADD   ESI, offset SPOUT_T09          { SI: SPOUT+3*C.SPLEN }

@A9_2:
  MOV   AX, word [ESI+C_GE0N_]      { GE0NOLD(I)=GE0N(I) }
  MOV   word [ESI+C_GE0NOLD_],AX    { GE0SOLD(I)=GE0S(I) }
  MOV   AL, byte [ESI+C_GE0COM_]    { GE0COMOLD(I)=GE0COM(I) }
  MOV   byte [ESI+C_GE0COMOLD_],AL
  SUB   ESI,C_SPLEN_
  DEC   BX
  JNS   @A9_2

@A9_3:
  XOR   ESI,ESI
  INC   [ITER_T09]                     { ITER=ITER+1 }
  JMP   @A0

 {********* CALCULATE W11 ***************************** }

@B1:
  MOV   AL, byte [TRUMP_H_T09]
  SUB   AL, byte [W0T_H_T09]
  MOV   [W1TNTOT_T09],AL               { W1TNTOT=TRUMP(N)-W0T(N) }
  MOV   AL, byte [TRUMP_H_T09+1]
  SUB   AL, byte [W0T_H_T09+1]
  MOV   [W1TSTOT_T09],AL               { W1TSTOT=TRUMP(S)-W0T(S) }

  MOV   BX,3                        { SET LOOP COUNTER. }
  MOV   ESI,C_SPLEN_
  SAL   ESI,1
  ADD   ESI,C_SPLEN_
  ADD   ESI, offset SPOUT_T09          { SI: SPOUT+3*C.SPLEN }
  MOV   [W0_H_T09],0                   { W0=0 }
  MOV   [WE0_H_T09],0                  { WE0=0 }
  MOV   [W11_H_T09],0                  { W11=0 }
  MOV   [LST11_H_T09],4                { LST11=4 }
  MOV   [LL11_H_T09],7                 { LL11=7 }

 {         ** LOOP E  BX = 3 TO 0 ** }

@B1_0_2D:
  MOV   [GN_T09],0
  MOV   [GS_T09],0

  MOV   AL,[DECLS_]
  SHR   AL,1
  MOV   AH,[PLYSIDE_]
  SHR   AH,1
  CMP   AL,AH                       { PLYSIDE IS DECLARER ? }
  JNE   @B1_0_2F
  MOV   AH,[LEAD1ST_]
  SHR   AH,1
  CMP   AL,AH                       { ORIGINAL LEAD SIDE IS DECLARER ? }
  JNE   @B1_0_2F
  MOV   AH,[WSIDE_H_T09]
  XOR   AH,[ORSIDE_T09]                { AH: WINNER COUNT SIDE (ORIGINAL). }
  CMP   AL,AH                       { WINNER COUNT SIDE IS DEFENDER ? }
  JE    @B1_0_2F
  MOV   [ENT1N_T09],2                  { ENT1N=2, ENT1S=2  IF PLYSIDE IS DECLARER & }
  MOV   [ENT1S_T09],2                  {                   WINNER COUNT SIDE IS DEFENDER }
  JMP   @B1_1_6

{***** CALCULATE ENTRY CONDITION ENT1N, ENT1S ***** }

@B1_0_2F:
  CMP   [TSUIT_H_T09],4                { TSUIT=4? }
  JNE   @B1_0_3
  JMP   @B1_1

@B1_0_3:
  MOV   CX,BX                       { CX: SUIT }
  SHL   CX,2                        { CX: BASE INDEX TO SUIT I }
  XOR   AX,AX
  MOV   AL,[TSUIT_H_T09]
  SHL   AX,2                        { AX: BASE INDEX TO SUIT TSUIT }

  XOR   EDI,EDI
  MOV   DI,CX
  MOV   DL, byte [NSUIT_H_T09+EDI+2]
  MOV   DH, byte [NSUIT_H_T09+EDI+3]

  MOV   DI,AX
  CMP   byte [NSUIT_H_T09+EDI+2],0     { NEGLECT IF NO TRUMPS }
  JNE   @B1_0_3A
  MOV   DL,13

@B1_0_3A:
  CMP   byte [NSUIT_H_T09+EDI+3],0     { NEGLECT IF NO TRUMPS }
  JNE   @B1_0_3B
  MOV   DH,13

@B1_0_3B:
  CMP   DH,DL
  JLE   @B1_0_4
  MOV   DH,DL

@B1_0_4:
  MOV   [MINW0_T09],DH                 { DH: MINW0=min(NSUIT(EAST,I),NSUIT(WEST,I)) }
  SUB   DH,2                        { MINW0>=2 ? }
  JS    @B1_0_5
  JMP   @B1_1

@B1_0_5:
  MOV   DH,[MINW0_T09]
  MOV   [TRCASH_T09],0                 { TRCASH=0 }
  MOV   DI,CX
  CMP   byte [NSUIT_H_T09+EDI+2],DH    { NSUIT(EAST,I)=<MINW0 ? }
  JG    @B1_0_6
  MOV   DI,AX
  MOV   DL, byte [NSUIT_H_T09+EDI+2]
  MOV   [TRCASH_T09],DL                { TRCASH=NSUIT(EAST,TSUIT) }

@B1_0_6:
  MOV   DI,CX
  CMP   byte [NSUIT_H_T09+EDI+3],DH    { NSUIT(WEST,I)=<MINW0 ? }
  JG    @B1_0_7
  MOV   DI,AX
  MOV   DL, byte [NSUIT_H_T09+EDI+3]
  CMP   [TRCASH_T09],DL                { TRCASH=max(TRCASH,NSUIT(WEST,TSUIT)) }
  JGE   @B1_0_7
  MOV   [TRCASH_T09],DL

@B1_0_7:
  MOV   DI,AX
  MOV   DX, word [NSUIT_H_T09+EDI]
  CMP   DL,DH
  JGE   @B1_0_7B
  MOV   DL,DH

@B1_0_7B:
  CMP   [TRCASH_T09],DL
  JLE   @B1_0_7C                    { TRCASH=min(TRCASH,                  }
  MOV   [TRCASH_T09],DL                { max(NSUIT(N,TSUIT),NSUIT(S,TSUIT))) }

@B1_0_7C:
  CMP   [TRCASH_T09],1
  JG    @B1_0_8
  JMP   @B1_0_C
                                    {/ TRUMP SUIT ENTRY /}
@B1_0_8:
  MOV   DL, byte [NSUIT_H_T09+EDI]
  INC   DL
  SUB   DL,[TRCASH_T09]
  JNS   @B1_0_9
  XOR   DL,DL                       { DL: RTN=max(NSUIT(NORTH,TSUIT)-TCASH+1,0) }

@B1_0_9:
  MOV   DH, byte [NSUIT_H_T09+EDI+1]
  INC   DH
  SUB   DH,[TRCASH_T09]
  JNS   @B1_0_A
  XOR   DH,DH                       { DH: RTS=max(NSUIT(SOUTH,TSUIT)-TCASH+1,0) }

@B1_0_A:
  MOV   EDI,[TSINDEX_T09]
  MOV   AL, byte [EDI+C_GE0N_]
  ADD   AL, byte [EDI+C_GE0COM_]
  CMP   AL,DL
  JL    @B1_0_B
  SUB   AL,DL                       { GN=GE0N(TSUIT)+GE0COM(TSUIT)-RTN }
  MOV   [GN_T09],AL                    {    IF GE0N(TSUIT)+GE0COM(TSUIT)>=RTN }

@B1_0_B:
  MOV   AL, byte [EDI+C_GE0S_]
  ADD   AL, byte [EDI+C_GE0COM_]
  CMP   AL,DH
  JL    @B1_1
  SUB   AL,DH                       { GS=GE0S(TSUIT)+GE0COM(TSUIT)-RTS }
  MOV   [GS_T09],AL                    {    IF GE0S(TSUIT)+GE0COM(TSUIT)>=RTS }
  XOR   EDI,EDI

@B1_0_C:                            {/ RUFFING ENTRY /}
  CMP   [TRCASH_T09],0                 { TRCASH=0 ? }
  JE    @B1_1
  XOR   AX,AX
  MOV   AL,[TSUIT_H_T09]
  SHL   AX,2                        { AX: BASE INDEX TO SUIT TSUIT }
  MOV   DI,AX
  MOV   DL, byte [NSUIT_H_T09+EDI]
  SUB   DL,[TRCASH_T09]
  JNS   @B1_0_D
  XOR   DL,DL                       { DL: RTN=min(NSUIT(NORTH,TSUIT) }
                                    {             -TRCASH, W0T(N)) }
@B1_0_D:
  CMP   DL, byte [W0T_H_T09]
  JLE   @B1_0_E
  MOV   DL, byte [W0T_H_T09]

@B1_0_E:
  MOV   DH, byte [NSUIT_H_T09+EDI+1]
  SUB   DH,[TRCASH_T09]
  JNS   @B1_0_F
  XOR   DH,DH                       { DH: RTS=min(NSUIT(SOUTH,TSUIT) }
                                    {             -TRCASH, W0T(S)) }
@B1_0_F:
  CMP   DH, byte [W0T_H_T09+1]
  JLE   @B1_0_G
  MOV   DH, byte [W0T_H_T09+1]

@B1_0_G:
  MOV   AL, byte [W0T_H_T09]
  SUB   AL,DL
  ADD   [GN_T09],AL                    { GN=GN+(W0T(N)-RTN) }
  MOV   AL, byte [W0T_H_T09+1]
  SUB   AL,DH
  ADD   [GS_T09],AL                    { GS=GS+(W0T(S)-RTS) }

@B1_1:
  MOV   AL, byte [GE0T_T09]
  ADD   AL,[GE0COMT_T09]
  ADD   AL,[TRENTN_T09]
  SUB   AL, byte [ESI+C_GE0N_]
  SUB   AL, byte [ESI+C_GE0COM_]
  SUB   AL, byte [ESI+C_KEN_]
  SUB   AL,[GN_T09]
  SUB   AL,[E0NT_T09]
  JNS   @B1_1_1
  XOR   AL,AL

@B1_1_1:
  MOV   [ENT1N_T09],AL                 { ENT1N=GE0NT+GE0COMT+TRENTN-GE0N(I)-GE0COM(I)-KEN(I)-GN-E0NT }
  MOV   AL, byte [GE0T_T09+1]
  ADD   AL,[GE0COMT_T09]
  ADD   AL,[TRENTS_T09]
  SUB   AL, byte [ESI+C_GE0S_]
  SUB   AL, byte [ESI+C_GE0COM_]
  SUB   AL, byte [ESI+C_KES_]
  SUB   AL,[GS_T09]
  SUB   AL,[E0ST_T09]
  JNS   @B1_1_2
  XOR   AL,AL

@B1_1_2:
  MOV   [ENT1S_T09],AL                 { ENT1S=GE0ST+GE0COMT+TRENTS-GE0S(I)-GE0COM(I)-KES(I)-GS-E0ST ? }

{********** CHECK ENTRY AND SET W1 ********** }

@B1_1_6:
  CMP   [TSUIT_H_T09],BL               { TRUMP SUIT ? }
  JNE   @B1_2
  MOV   byte [EBX+WS0_T09],0           { WS0(I)=0 }
  MOV   byte [EBX+WS1_T09],0           { WS1(I)=0 }
  SAL   BX,1                        { W1T(N,I)=0 }
  MOV   word [EBX+W1T_T09],0           { W1T(S,I)=0 }
  SAR   BX,1
                                    { / CHECK TRUMP FINESS ENTRY / }
  MOV   AL,[DECLS_]                 { / WHEN DECLARER PLAY       / }
  SHR   AL,1
  MOV   AH,[WSIDE_H_T09]
  XOR   AH,[ORSIDE_T09]                { AH: WINNER COUNT SIDE (ORIGINAL). }
  CMP   AL,AH                       { WINNER COUNT SIDE IS DECLARER ? }
  JE    @B1_1_6B
  JMP   @B1_6                       { DO NOT CHECK TRUMP FINESS ENTRY IF DEFENDER }

@B1_1_6B:
  MOV   AL, byte [ESI+C_EF1_]       { AL:EF1(I) }
  CMP   AL,7                        { EF1(I)=7 ? }
  JE    @B1_6

  MOV   DL,[ENT1N_T09]                 { DL: ENT1N+ALPHA, ALPHA=1 IF CLSR=0 }
  MOV   DH,[ENT1S_T09]                 { DH: ENT1S+BETA,  BETA=1  IF CLSR=1 }
  CMP   [CLSR_T09],0
  JE    @B1_1_7
  CMP   [CLSR_T09],1
  JNE   @B1_1_8
  INC   DH
  JMP   @B1_1_8

@B1_1_7:
  INC   DL

@B1_1_8:
  CMP   AL,1
  JG    @B1_1_9
  INC   AL
  CMP   DL,AL                       { ENT1N+ALPHA>=EF1(I)+1 ?  IF EF1(I)=<1 }
  JGE   @B1_6
  JMP   @B1_1_10

@B1_1_9:
  DEC   AL
  CMP   DH,AL                       { ENT1S+BETA>=EF1(I)-1 ?   IF EF1(I)>=2 }
  JGE   @B1_6

@B1_1_10:                           { / LACK OF TRUMP FINESS ENTRY / }
  CMP   [WR1_T09],0
  JE    @B1_6
  DEC   [WR1_T09]                      { WR1=WR1-1     IF WR0=0 }
  DEC   byte [ESI+C_W1_]            { W1(I)=W1(I)-1 }
  MOV   [WR1NOENT_T09],1               { WR1NOENT=1    }
  JMP   @B1_6

@B1_2:
  MOV   AL, byte [ESI+C_ET1_]
  AND   AL,$F                       { AL:ET1(I) BIT 0-3 }
  CMP   AL,7                        { ET1(I)=7 ? }
  JE    @B1_2_2
                                    { / CHECK EXCEPTIONAL CASE / }
  CMP   byte [ESI+C_W0_],0          { W0(I)=0 ? }
  JNE   @B1_2_0F
  CMP   AL,1                        { ET1(I)=1 ? }
  JNE   @B1_2_0C
  CMP   [CLSR_T09],0                   { CLSR=0 ? }
  JNE   @B1_2_0F
  CMP   [ENT1N_T09],1                  { ENT1N>=1 ? }
  JGE   @B1_2_2
  JMP   @B1_2_1B

@B1_2_0C:
  CMP   AL,3                        { ET1(I)=3 ? }
  JNE   @B1_2_0F
  CMP   [CLSR_T09],1                   { CLSR=1 ? }
  JNE   @B1_2_0F
  CMP   [ENT1S_T09],1                  { ENT1S>=1 ? }
  JGE   @B1_2_2
  JMP   @B1_2_1B

@B1_2_0F:                           { / CHECK NORMAL CASE / }
  CMP   AL,1
  JG    @B1_2_1A
  INC   AL
  CMP   [ENT1N_T09],AL                 { ET1(I)=<1 AND ENT1N>=ET1(I)+1 ? }
  JGE   @B1_2_2
  JMP   @B1_2_1B

@B1_2_1A:
  DEC   AL
  CMP   [ENT1S_T09],AL                 { ET1(I)>=2 AND ENT1S>=ET1(I)-1 ? }
  JGE   @B1_2_2
                                    { / LACK OF ENTRY /}
@B1_2_1B:
  MOV   AH, byte [ESI+C_ET1_]
  SHR   AH,4                        { AH:ET1(I) BIT 4-7 }

  MOV   AL, byte [ESI+C_W1_]        { WE1=WE1+W1(I)-ET1(I) BIT 4-7 }
  ADD   [WE1_H_T09],AL
  SUB   [WE1_H_T09],AH
  MOV   byte [ESI+C_W1_],AH         { W1(I)=ET1(I) BIT 4-7 }
  CMP   AH,0
  JNE   @B1_2_2
  MOV   byte [ESI+C_LL1_],7         { LL1(I)=7 IF W1(I)=0 }
  JMP   @B1_2_4

@B1_2_2:
  MOV   AL, byte [ESI+C_EF1_]       { AL:EF1(I) }
  CMP   AL,7                        { EF1(I)=7 ? }
  JE    @B1_2_4

  MOV   DL,[ENT1N_T09]                 { DL: ENT1N+ALPHA, ALPHA=1 IF CLSR=0 }
  MOV   DH,[ENT1S_T09]                 { DH: ENT1S+BETA,  BETA=1  IF CLSR=1 }
  CMP   [CLSR_T09],0
  JE    @B1_2_2C
  CMP   [CLSR_T09],1
  JNE   @B1_2_2D
  INC   DH
  JMP   @B1_2_2D

@B1_2_2C:
  INC   DL

@B1_2_2D:
  CMP   AL,1
  JG    @B1_2_2F
  INC   AL
  CMP   DL,AL                       { ENT1N+ALPHA>=EF1(I)+1 ?  IF EF1(I)=<1 }
  JGE   @B1_2_4
  CMP   DL,1
  JE    @B1_2_2H
  JMP   @B1_2_3

@B1_2_2F:
  DEC   AL
  CMP   DH,AL                       { ENT1S+BETA>=EF1(I)-1 ?   IF EF1(I)>=2 }
  JGE   @B1_2_4
  CMP   DH,1
  JE    @B1_2_2H
  JMP   @B1_2_3

@B1_2_2H:                           { / NEED 2 ENTRIES BUT HAS ONLY 1 ENTRY / }
  MOV   AL,[DECLS_]
  SHR   AL,1
  MOV   AH,[PLYSIDE_]
  SHR   AH,1
  CMP   AL,AH                       { PLYSIDE IS DEFENDER ? }
  JE    @B1_2_2J
  MOV   AH,[LEAD1ST_]
  SHR   AH,1
  CMP   AL,AH                       { ORIGINAL LEAD SIDE IS DEFENDER ? }
  JE    @B1_2_2J
  MOV   AH,[WSIDE_H_T09]
  XOR   AH,[ORSIDE_T09]                { AH: WINNER COUNT SIDE (ORIGINAL). }
  CMP   AL,AH                       { WINNER COUNT SIDE IS DEFENDER ? }
  JE    @B1_2_2J
  JMP   @B1_2_4                     { 1 ENTRY IS OK  IF PLYSIDE IS DEFENDER & }
                                    {                WINNER COUNT SIDE IS DEFENDER }
@B1_2_2J:
  SHL   BX,3
  MOV   AX, word [EBX+RNK_H_T09]
  OR    AX, word [EBX+RNK_H_T09+2]
  SHR   BX,3
  AND   AX,$F
  CMP   AX,$A                       { KJ ? }
  JNE   @B1_2_3

@B1_2_2K:
  MOV   AL, byte [ESI+C_W1_]
  DEC   AL
  ADD   [WE1_H_T09],AL                 { WE1=WE1+W1(I)-1 }
  MOV   byte [ESI+C_W1_],1          { W1(I)=1 }
  JMP   @B1_2_4

                                    { / LACK OF ENTRY (NEED 1 OR 2 ENTRY) /}
@B1_2_3:
  SHL   BX,3
  MOV   AX, word [EBX+RNK_H_T09]
  OR    AX, word [EBX+RNK_H_T09+2]
  SHR   BX,3
  AND   AX,$F
  CMP   AX,$D                       { AQJ ? }
  JE    @B1_2_2K
  AND   AX,7
  CMP   AX,6                        { KQ ? }
  JE    @B1_2_2K
                                    { OTHER CASE }
  MOV   AL, byte [ESI+C_W1_]
  ADD   [WE1_H_T09],AL                 { WE1=WE1+W1(I) }
  MOV   byte [ESI+C_W1_],0          { W1(I)=0 }
  MOV   byte [ESI+C_LL1_],7         { LL1(I)=7 }

@B1_2_4:
  MOV   AL, byte [ESI+C_W0_]
  ADD   [W0_H_T09],AL                  { W0=W0+W0(I) }
  MOV   byte [EBX+WS0_T09],AL          { WS0(I)=W0(I) }
  MOV   AL, byte [ESI+C_WE0_]
  ADD   [WE0_H_T09],AL                 { WE0=WE0+WE0(I) }
  CMP   AL,0
  JE    @B1_2_6
  CMP   [WE0S1_H_T09],4
  JNE   @B1_2_5
  MOV   [WE0S1_H_T09],BL
  MOV   [WE0X1_T09],AL
  JMP   @B1_2_6

@B1_2_5:
  MOV   [WE0S2_H_T09],BL
  MOV   [WE0X2_T09],AL

@B1_2_6:
  MOV   AL, byte [ESI+C_W1_]
  MOV   byte [EBX+WS1_T09],AL          { WS1(I)=W1(I) }

  MOV   AL, byte [ESI+C_W1TN_]      { AL: W1T(N,I)=min(W1TN(I),W1TNTOT) }
  CMP   AL,[W1TNTOT_T09]
  JLE   @B1_3
  MOV   AL,[W1TNTOT_T09]

@B1_3:
  MOV   AH, byte [ESI+C_W1TS_]      { AH: W1T(S,I)=min(W1TS(I),W1TSTOT) }
  CMP   AH,[W1TSTOT_T09]
  JLE   @B1_4
  MOV   AH,[W1TSTOT_T09]

@B1_4:
  SAL   BX,1
  MOV   word [EBX+W1T_T09],AX
  SAR   BX,1
  SUB   [W1TNTOT_T09],AL               { W1TNTOT=W1TNTOT-W1T(N,I) }
  SUB   [W1TSTOT_T09],AH               { W1TSTOT=W1TSTOT-W1T(S,I) }
  MOV   AL, byte [ESI+C_W1_]
  CMP   [W11_H_T09],AL                 { W11>=W1(I) ? }
  JL    @B1_5
  JG    @B1_6
  MOV   AH, byte [ESI+C_LL1_]
  CMP   [LL11_H_T09],AH                { LL11>LL1(I) ? }
  JLE   @B1_6

@B1_5:
  MOV   [W11_H_T09],AL                 { W11=W1(I) }
  MOV   [LST11_H_T09],BL               { LST11=I }
  MOV   AL, byte [ESI+C_LL1_]
  MOV   [LL11_H_T09],AL                { LL11=LL1(I) }

@B1_6:
  SUB   ESI,C_SPLEN_
  DEC   BX
  JS    @B2
  JMP   @B1_0_2D

 {         ** END OF LOOP E ** }

@B2:
  MOV   BX,3                        { SET LOOP COUNTER. }
  MOV   ESI,C_SPLEN_
  SAL   ESI,1
  ADD   ESI,C_SPLEN_
  ADD   ESI, offset SPOUT_T09          { SI: SPOUT+3*C.SPLEN }
  MOV   [W12_H_T09],0                  { W12=0 }
  MOV   [LST12_H_T09],4                { LST12=4 }
  MOV   [LL12_H_T09],7                 { LL12=7 }

 {         ** LOOP F  BX = 3 TO 0 ** }

@B2_2:
  CMP   [TSUIT_H_T09],BL               { TRUMP SUIT ? }
  JNE   @B2_3
  JMP   @B2_7

@B2_3:
  CMP   [LST11_H_T09],BL               { LST11=I }
  JNE   @B2_4
  JMP   @B2_7

@B2_4:
  MOV   AL, byte [ESI+C_W1_]
  CMP   [W12_H_T09],AL                 { W12>=W1(I) ? }
  JL    @B2_5
  JG    @B2_7
  MOV   AH, byte [ESI+C_LL1_]
  CMP   [LL12_H_T09],AH                { LL12>LL1(I) ? }
  JLE   @B2_7

@B2_5:
  MOV   [W12_H_T09],AL                 { W12=W1(I) }
  MOV   [LST12_H_T09],BL               { LST12=I }
  MOV   AL, byte [ESI+C_LL1_]
  MOV   [LL12_H_T09],AL                { LL12=LL1(I) }

@B2_7:
  SUB   ESI,C_SPLEN_
  DEC   BX
  JS    @B2_10
  JMP   @B2_2

 {         ** END OF LOOP F ** }

 {         **** PROMOTE WE0 TO W1 IF TERE IS 1 LOSE RUFF ENTRY **** }

@B2_10:
  MOV   DX, word [W1T_T09]             { DL: SUM(W1T(N,*)) }
  ADD   DX, word [W1T_T09+2]           { DH: SUM(W1T(S,*)) }
  ADD   DX, word [W1T_T09+4]
  ADD   DX, word [W1T_T09+6]
                                    { ** CHECK WE0S1 ** }
  XOR   BX,BX
  MOV   BL,[WE0S1_H_T09]
  CMP   BL,4
  JE    @B3
  SHL   BX,2
  MOV   AX, word [EBX+NSUIT_H_T09]
  CMP   AL,AH
  JG    @B2_11
                                    { NORTH IS SHORT: NO ENTRY WINNER IS SOUTH }
  CMP   DH,0                        { SOUTH HAS 1 LOSE TRUMP RUFF ? }
  JE    @B2_15
  JMP   @B2_12

@B2_11:                             { SOUTH IS SHORT: NO ENTRY WINNER IS NORTH }
  CMP   DL,0                        { NORTH HAS 1 LOSE TRUMP RUFF ? }
  JE    @B2_15

@B2_12:
  CMP   [W11_H_T09],0                  { W11=0 ? }
  JNE   @B2_13
  MOV   AL,[WE0X1_T09]
  MOV   [W11_H_T09],AL                 { W11=WE0X1 }
  MOV   AL,[WE0S1_H_T09]
  MOV   [LST11_H_T09],AL               { LST11=WE0S1 }
  MOV   [LL11_H_T09],1                 { LL11=1 IF WSIDE=LEAD SIDE }
  MOV   AL,[LEAD_ORG_T09]
  SHR   AL,1
  CMP   AL,[WSIDE_H_T09]
  JE    @B2_14
  MOV   [LL11_H_T09],0                 { LL11=0 IF WSIDE<>LEAD SIDE }
  JMP   @B2_14

@B2_13:
  CMP   [W12_H_T09],0                  { W12=0 ? }
  JNE   @B3
  MOV   AL,[WE0X1_T09]
  MOV   [W12_H_T09],AL                 { W12=WE0X1 }
  MOV   AL,[WE0S1_H_T09]
  MOV   [LST12_H_T09],AL               { LST12=WE0S1 }
  MOV   [LL12_H_T09],1                 { LL12=1 IF WSIDE=LEAD SIDE }
  MOV   AL,[LEAD_ORG_T09]
  SHR   AL,1
  CMP   AL,[WSIDE_H_T09]
  JE    @B2_13_2
  MOV   [LL12_H_T09],0                 { LL12=0 IF WSIDE<>LEAD SIDE }

@B2_13_2:
  MOV   AL,[W11_H_T09]                 { W11>=W12 ? }
  CMP   AL,[W12_H_T09]
  JGE   @B2_14
  MOV   AH,[W12_H_T09]                 { W11<->W12 }
  MOV   [W11_H_T09],AH
  MOV   [W12_H_T09],AL
  MOV   AL,[LST11_H_T09]               { LST11<->LST12 }
  MOV   AH,[LST12_H_T09]
  MOV   [LST11_H_T09],AH
  MOV   [LST12_H_T09],AL
  MOV   AL,[LL11_H_T09]                { LL11<->LL12 }
  MOV   AH,[LL12_H_T09]
  MOV   [LL11_H_T09],AH
  MOV   [LL12_H_T09],AL

@B2_14:
  MOV   AL,[WE0X1_T09]
  SUB   [WE0_H_T09],AL                 { WE0=WE0-WE0X1 }
  MOV   AL,[WE0S2_H_T09]
  MOV   [WE0S1_H_T09],AL               { WE0S1=WE0S2 }
  MOV   [WE0S2_H_T09],4
  MOV   AL,[WE0X2_T09]
  MOV   [WE0X1_T09],AL                 { WE0X1=WE0X2 }
  MOV   [WE0X2_T09],0
  JMP   @B3

@B2_15:                             { ** CHECK WE0S2 ** }
  XOR   BX,BX
  MOV   BL,[WE0S2_H_T09]
  CMP   BL,4
  JE    @B3
  SHL   BX,2
  MOV   AX, word [EBX+NSUIT_H_T09]
  CMP   AL,AH
  JG    @B2_16
                                    { NORTH IS SHORT: NO ENTRY WINNER IS SOUTH }
  CMP   DH,0                        { SOUTH HAS 1 LOSE TRUMP RUFF ? }
  JE    @B3
  JMP   @B2_17

@B2_16:                             { SOUTH IS SHORT: NO ENTRY WINNER IS NORTH }
  CMP   DL,0                        { NORTH HAS 1 LOSE TRUMP RUFF ? }
  JE    @B3

@B2_17:
  CMP   [W11_H_T09],0                  { W11=0 ? }
  JNE   @B2_18
  MOV   AL,[WE0X2_T09]
  MOV   [W11_H_T09],AL                 { W11=WE0X2 }
  MOV   AL,[WE0S2_H_T09]
  MOV   [LST11_H_T09],AL               { LST11=WE0S2 }
  MOV   [LL11_H_T09],1                 { LL11=1 IF WSIDE=LEAD SIDE }
  MOV   AL,[LEAD_ORG_T09]
  SHR   AL,1
  CMP   AL,[WSIDE_H_T09]
  JE    @B2_19
  MOV   [LL11_H_T09],0                 { LL11=0 IF WSIDE<>LEAD SIDE }
  JMP   @B2_19

@B2_18:
  CMP   [W12_H_T09],0                  { W12=0 ? }
  JNE   @B3
  MOV   AL,[WE0X2_T09]
  MOV   [W12_H_T09],AL                 { W12=WE0X2 }
  MOV   AL,[WE0S2_H_T09]
  MOV   [LST12_H_T09],AL               { LST12=WE0S2 }
  MOV   [LL12_H_T09],1                 { LL12=1 IF WSIDE=LEAD SIDE }
  MOV   AL,[LEAD_ORG_T09]
  SHR   AL,1
  CMP   AL,[WSIDE_H_T09]
  JE    @B2_18_2
  MOV   [LL12_H_T09],0                 { LL12=0 IF WSIDE<>LEAD SIDE }

@B2_18_2:
  MOV   AL,[W11_H_T09]                 { W11>=W12 ? }
  CMP   AL,[W12_H_T09]
  JGE   @B2_19
  MOV   AH,[W12_H_T09]                 { W11<->W12 }
  MOV   [W11_H_T09],AH
  MOV   [W12_H_T09],AL
  MOV   AL,[LST11_H_T09]               { LST11<->LST12 }
  MOV   AH,[LST12_H_T09]
  MOV   [LST11_H_T09],AH
  MOV   [LST12_H_T09],AL
  MOV   AL,[LL11_H_T09]                { LL11<->LL12 }
  MOV   AH,[LL12_H_T09]
  MOV   [LL11_H_T09],AH
  MOV   [LL12_H_T09],AL

@B2_19:
  MOV   AL,[WE0X2_T09]
  SUB   [WE0_H_T09],AL                 { WE0=WE0-WE0X2 }
  MOV   [WE0S2_H_T09],4
  MOV   [WE0X2_T09],0

 {         **** TRUMP WINNERS **** }

@B3:
  XOR   BX,BX
  MOV   BL,[TSUIT_H_T09]
  CMP   BL,4                        { NOTRUMP ? }
  JNE   @B3_0_1
  XOR   AL,AL                       { AL: MAXIMUM TRUMP LENGTH }
  JMP   @B3_0_5

@B3_0_1:
  SHL   BX,2
  MOV   AX, word [EBX+NSUIT_H_T09]
  MOV   DX, word [EBX+NSUIT_H_T09+2]
  CMP   AL,AH
  JGE   @B3_0_2
  MOV   AL,AH

@B3_0_2:
  CMP   DL,DH
  JGE   @B3_0_3
  MOV   DL,DH

@B3_0_3:
  CMP   AL,DL
  JGE   @B3_0_5
  MOV   AL,DL                       { AL: MAXIMUM TRUMP LENGTH }

@B3_0_5:
  MOV   AH,[TRK_H_T09]
  SUB   AH,AL
  MOV   AL,[W0_H_T09]
  CMP   AL,AH
  JLE   @B3_0_7
  MOV   AL,AH                       { AL: W0MAX=min(TRK-MAX LENGTH OF TRUMP, W0)}

@B3_0_7:
  SUB   AL,[TOPWT_T09]
  JNS   @B3_1
  XOR   AL,AL

@B3_1:
  CMP   [FSWT_T09],AL
  JLE   @B3_2
  MOV   [FSWT_T09],AL                  { FSWT=min(FSWT, max(W0MAX-TOPWT, 0)) }

@B3_2:
  XOR   BX,BX
  MOV   BL,[TSUIT_H_T09]
  CMP   BL,4                        { NOTRUMP ? }
  JNE   @B3_3
  XOR   AX,AX
  MOV   [TRLOSE_T09],AL                { TRLOSE=0 }
  MOV   [WT0_T09],AL                   { WT0=0 }
  MOV   [WT1_T09],AL                   { WT1=0 }
  MOV   [WT2_T09],AL                   { WT2=0 }
  MOV   [WT3_T09],AL                   { WT3=0 }
  MOV   [WR0_T09],AL                   { WR0=0 }
  MOV   [WR1_T09],AL                   { WR1=0 }
  MOV   [WR2_T09],AL                   { WR2=0 }
  MOV   [WR3_T09],AL                   { WR3=0 }
  XOR   ESI,ESI
  XOR   EDI,EDI
  JMP   @RET

@B3_3:
  MOV   ESI,[TSINDEX_T09]              { SI: TRUMP SUIT INDEX. }
  SAL   BX,2                        { DL: NNT=NORTH'S TRUMP LENGTH }
  MOV   DX, word [EBX+NSUIT_H_T09]     { DH: NST=SOUTH'S TRUMP LENGTH }
  MOV   CL,DL
  CMP   CL,DH
  JGE   @B3_4
  MOV   CL,DH                       { CL: TMAX=max(NNT,NST) }

@B3_4:
  CMP   [WR0_T09],CL                   { WR0>=TMAX ? }
  JL    @B3_5
  MOV   [TRLOSE_T09],0                 { TRLOSE=0 }
  JMP   @B3_7

@B3_5:
  MOV   AL,CL
  SUB   AL,[WR1NOENT_T09]
  SUB   AL,[WR0_T09]
  DEC   AL
  CMP   [WR1_T09],AL                   { WR0+WR1+1>=TMAX-WR1NOENT ? }
  JL    @B3_6
  CMP   [WR1NOENT_T09],1
  JE    @B3_5_2
  MOV   [TRLOSE_T09],1
  JMP   @B3_7

@B3_5_2:
  MOV   [TRLOSE_T09],2
  MOV   [WR1_T09],0
  MOV   [WR2_T09],AL
  JMP   @B3_7

@B3_6:
  MOV   [TRLOSE_T09],2
  MOV   AL,CL
  SUB   AL,[WR1NOENT_T09]
  SUB   AL,[WR0_T09]
  SUB   AL,[WR1_T09]
  SUB   AL,2
  JS    @B3_6_1
  CMP   [WR2_T09],AL                   { WR0+WR1+WR2+2>=TMAX-WR1NOENT ? }
  JL    @B3_6_2
  MOV   [WR2_T09],AL
  JMP   @B3_7

@B3_6_1:
  MOV   [WR2_T09],0
  JMP   @B3_7

@B3_6_2:
  MOV   CH,[WR0_T09]
  ADD   CH,[WR1_T09]
  ADD   CH,[WR2_T09]
  ADD   CH,2                        { CH: WR0+WR1+WR2+2 }
  XOR   BX,BX
  MOV   BL,[TSUIT_H_T09]
  SAL   BX,2
  MOV   AX, word [EBX+NSUIT_H_T09+2]
  CMP   AL,AH
  JGE   @B3_6_4
  MOV   AL,AH                       { AL: MAX LENGTH OF EW TRUMP }

@B3_6_4:
  CMP   CH,AL
  JGE   @B3_6_6
  MOV   CH,AL

@B3_6_6:
  SUB   CL,CH
  SUB   CL,[WR1NOENT_T09]
  JNS   @B3_6_8
  MOV   CL,0

@B3_6_8:                            { WR3=max(0, TMAX-WR1NOENT-max(WR0+WR1+WR2+2,}
  MOV   [WR3_T09],CL                   {            MAX LENGTH OF EW TRUMP))        }

@B3_7:                              { / ADJUST W1T / }
  XOR   BX,BX
  MOV   BL,[TSUIT_H_T09]
  SAL   BX,2                        { DL: NORTH'S TRUMP LENGTH }
  MOV   DX, word [EBX+NSUIT_H_T09]     { DH: SOUTH'S TRUMP LENGTH }
  SUB   DX, word [W0T_H_T09]           {     AFTER QUICK RUFF AND CASH TRUMP }
  MOV   AX, word [EBX+NSUIT_H_T09+2]
  CMP   AL,AH
  JGE   @B3_7_1                     { AL: MAX TRUMP LENGTH OF OPPONENTS }
  MOV   AL,AH

@B3_7_1:
  SUB   DL,AL
  JNS   @B3_7_2
  XOR   DL,DL

@B3_7_2:
  SUB   DH,AL
  JNS   @B3_7_3
  XOR   DH,DH

@B3_7_3:
  CMP   DL,DH
  JL    @B3_7_10
  JE    @B3_8
                                    { / NORTH IS TRUMP LONG SIDE / }
  MOV   AL, byte [W1T_T09]
  ADD   AL, byte [W1T_T09+2]
  ADD   AL, byte [W1T_T09+4]
  ADD   AL, byte [W1T_T09+6]
  SUB   DL,DH
  CMP   AL,DL                       { EFFECTIVE RUFF ? }
  JG    @B3_8
  MOV   BX,3

@B3_7_5:
  SHL   BX,1
  MOV   AL, byte [EBX+W1T_T09]
  SHR   BX,1
  CMP   AL,0
  JE    @B3_7_6
  CMP   BL,[LST11_H_T09]               { ONE LOSE WINNER SUIT ? }
  JE    @B3_8
  CMP   BL,[LST12_H_T09]               { ONE LOSE WINNER SUIT ? }
  JE    @B3_8

@B3_7_6:
  DEC   BX
  JNS   @B3_7_5
                                    { CANCEL ONE LOSE RUFF BY NORTH }
  MOV   AL, byte [W1T_T09]
  ADD   AL, byte [W1T_T09+2]
  ADD   AL, byte [W1T_T09+4]
  ADD   AL, byte [W1T_T09+6]           { AL: TOTAL W1T CANCELED }
                                    {     THAT IS ADDED TO W0(I),W1(I),W2(I) }
  MOV   AH,[WR0_T09]
  ADD   AH,[WR1_T09]
  ADD   AH,[WR2_T09]
  SUB   AH, byte [ESI+C_W0_]
  SUB   AH, byte [ESI+C_W1_]
  SUB   AH, byte [ESI+C_W2_]
  JS    @B3_7_8
  CMP   AL,AH
  JLE   @B3_7_7
  MOV   AL,AH

@B3_7_7:
  MOV   AH,[WR0_T09]
  SUB   AH, byte [ESI+C_W0_]
  JS    @B3_7_7B
  CMP   AL,AH
  JG    @B3_7_7A
  ADD   byte [ESI+C_W0_],AL
  JMP   @B3_7_8

@B3_7_7A:
  ADD   byte [ESI+C_W0_],AH
  SUB   AL,AH

@B3_7_7B:
  MOV   AH,[WR1_T09]
  SUB   AH, byte [ESI+C_W1_]
  JS    @B3_7_7D
  CMP   AL,AH
  JG    @B3_7_7C
  ADD   byte [ESI+C_W1_],AL
  JMP   @B3_7_8

@B3_7_7C:
  ADD   byte [ESI+C_W1_],AH
  SUB   AL,AH

@B3_7_7D:
  MOV   AH,[WR2_T09]
  SUB   AH, byte [ESI+C_W2_]
  JS    @B3_7_8
  CMP   AL,AH
  JG    @B3_7_7E
  ADD   byte [ESI+C_W2_],AL
  JMP   @B3_7_8

@B3_7_7E:
  ADD   byte [ESI+C_W2_],AH

@B3_7_8:
  MOV   byte [W1T_T09],0
  MOV   byte [W1T_T09+2],0
  MOV   byte [W1T_T09+4],0
  MOV   byte [W1T_T09+6],0
  JMP   @B3_8

@B3_7_10:                           { / SOUTH IS TRUMP LONG SIDE / }
  MOV   AL, byte [W1T_T09+1]
  ADD   AL, byte [W1T_T09+3]
  ADD   AL, byte [W1T_T09+5]
  ADD   AL, byte [W1T_T09+7]
  SUB   DH,DL
  CMP   AL,DH                       { EFFECTIVE RUFF ? }
  JG    @B3_8
  MOV   BX,3

@B3_7_15:
  SHL   BX,1
  MOV   AL, byte [EBX+W1T_T09+1]
  SHR   BX,1
  CMP   AL,0
  JE    @B3_7_16
  CMP   BL,[LST11_H_T09]               { ONE LOSE WINNER SUIT ? }
  JE    @B3_8
  CMP   BL,[LST12_H_T09]               { ONE LOSE WINNER SUIT ? }
  JE    @B3_8

@B3_7_16:
  DEC   BX
  JNS   @B3_7_15
                                    { CANCEL ONE LOSE RUFF BY SOUTH }
  MOV   AL, byte [W1T_T09+1]
  ADD   AL, byte [W1T_T09+3]
  ADD   AL, byte [W1T_T09+5]
  ADD   AL, byte [W1T_T09+7]           { AL: TOTAL W1T CANCELED }
                                    {     THAT IS ADDED TO W0(I),W1(I),W2(I) }
  MOV   AH,[WR0_T09]
  ADD   AH,[WR1_T09]
  ADD   AH,[WR2_T09]
  SUB   AH, byte [ESI+C_W0_]
  SUB   AH, byte [ESI+C_W1_]
  SUB   AH, byte [ESI+C_W2_]
  JS    @B3_7_18
  CMP   AL,AH
  JLE   @B3_7_17
  MOV   AL,AH

@B3_7_17:
  MOV   AH,[WR0_T09]
  SUB   AH, byte [ESI+C_W0_]
  JS    @B3_7_17B
  CMP   AL,AH
  JG    @B3_7_17A
  ADD   byte [ESI+C_W0_],AL
  JMP   @B3_7_18

@B3_7_17A:
  ADD   byte [ESI+C_W0_],AH
  SUB   AL,AH

@B3_7_17B:
  MOV   AH,[WR1_T09]
  SUB   AH, byte [ESI+C_W1_]
  JS    @B3_7_17D
  CMP   AL,AH
  JG    @B3_7_17C
  ADD   byte [ESI+C_W1_],AL
  JMP   @B3_7_18

@B3_7_17C:
  ADD   byte [ESI+C_W1_],AH
  SUB   AL,AH

@B3_7_17D:
  MOV   AH,[WR2_T09]
  SUB   AH, byte [ESI+C_W2_]
  JS    @B3_7_18
  CMP   AL,AH
  JG    @B3_7_17E
  ADD   byte [ESI+C_W2_],AL
  JMP   @B3_7_18

@B3_7_17E:
  ADD   byte [ESI+C_W2_],AH

@B3_7_18:
  MOV   byte [W1T_T09+1],0
  MOV   byte [W1T_T09+3],0
  MOV   byte [W1T_T09+5],0
  MOV   byte [W1T_T09+7],0

@B3_8:
  XOR   BX,BX
  MOV   BL,[TSUIT_H_T09]
  SAL   BX,2                        { DL: NNT=NORTH'S TRUMP LENGTH }
  MOV   DX, word [EBX+NSUIT_H_T09]     { DH: NST=SOUTH'S TRUMP LENGTH }
  SUB   DX, word [W0TORG_T09]
  SUB   DX, word [W1T_T09]
  SUB   DX, word [W1T_T09+2]
  SUB   DX, word [W1T_T09+4]
  SUB   DX, word [W1T_T09+6]
  MOV   CL,DL
  CMP   CL,DH
  JGE   @B3_8_1
  MOV   CL,DH                       { CL: RMAX }

@B3_8_1:
  XOR   BX,BX
  MOV   BL,[TSUIT_H_T09]
  SHL   BX,2                        { DL: NNT=NORTH'S TRUMP LENGTH }
  MOV   DX, word [EBX+NSUIT_H_T09]     { DH: NST=SOUTH'S TRUMP LENGTH }
  CMP   DL,DH
  JGE   @B3_8_2
  MOV   DL,DH

@B3_8_2:
  CMP   CL,DL                       { RMAX=max(NNT,NST) ? }
  JNE   @B3_8_4
  MOV   AL, byte [ESI+C_W0_]        { AL: W0(I) }
  MOV   AH, byte [ESI+C_W1_]        { AH: W1(I) }
  MOV   BL, byte [ESI+C_W2_]        { BL: W2(I) }
  JMP   @B3_11

@B3_8_4:
  MOV   AL, byte [ESI+C_W0_]        { AL: W0(I) }
  CMP   AL,CL                       { W0(I)>=RMAX ? }
  JL    @B3_9
  MOV   [WT0_T09],CL                   { WT0=RMAX }
  MOV   [WT1_T09],0                    { WT1=0 }
  MOV   [WT2_T09],0                    { WT2=0 }
  MOV   [WT3_T09],0                    { WT3=0 }
  JMP   @B4

@B3_9:
  MOV   AH, byte [ESI+C_W1_]        { AH: W1(I) }
  MOV   CH,AL
  ADD   CH,AH
  INC   CH
  CMP   CH,CL                       { W0(I)+W1(I)+1>=RMAX ? }
  JL    @B3_10
  MOV   [WT0_T09],AL                   { WT0=W0(I) }
  MOV   CH,CL
  SUB   CH,AL
  DEC   CH
  MOV   [WT1_T09],CH                   { WT1=RMAX-W0(I)-1 }
  MOV   [WT2_T09],0                    { WT2=0 }
  MOV   [WT3_T09],0                    { WT3=0 }
  JMP   @B4

@B3_10:
  MOV   BL, byte [ESI+C_W2_]        { BL: W2(I) }
  ADD   CH,BL
  INC   CH
  CMP   CH,CL                       { W0(I)+W1(I)+W2(I)+2>=RMAX ? }
  JL    @B3_11
  MOV   [WT0_T09],AL                   { WT0=W0(I) }
  MOV   [WT1_T09],AH                   { WT1=W1(I) }
  MOV   CH,CL
  SUB   CH,AL
  SUB   CH,AH
  SUB   CH,2
  MOV   [WT2_T09],CH                   { WT2=RMAX-W0(I)-W1(I)-2 }
  MOV   [WT3_T09],0                    { WT3=0 }
  JMP   @B4

@B3_11:
  MOV   [WT0_T09],AL                   { WT0=W0(I) }
  MOV   [WT1_T09],AH                   { WT1=W1(I) }
  MOV   [WT2_T09],BL                   { WT2=W2(I) }

  ADD   AL,AH
  ADD   AL,BL
  ADD   AL,2                        { AL: W0(I)+W1(I)+W2(I)+2 }
  XOR   BX,BX
  MOV   BL,[TSUIT_H_T09]
  SAL   BX,2
  MOV   DX, word [EBX+NSUIT_H_T09+2]
  CMP   DL,DH
  JGE   @B3_12
  MOV   DL,DH                       { DL: MAX LENGTH OF EW TRUMP }

@B3_12:
  CMP   AL,DL
  JGE   @B3_13
  MOV   AL,DL

@B3_13:
  MOV   CH,CL
  SUB   CH,AL
  JNS   @B3_14
  MOV   CH,0
 {                                  WT3=max(0, RMAX-max(W0(I)+W1(I)+W2(I)+2, }
@B3_14:
  MOV   [WT3_T09],CH                   {                     MAX LENGTH OF EW TRUMP)) }

@B4:
  XOR   BX,BX
  MOV   BL,[TSUIT_H_T09]
  SAL   BX,2                        { DL: NNT=NORTH'S TRUMP LENGTH }
  MOV   DX, word [EBX+NSUIT_H_T09]     { DH: NST=SOUTH'S TRUMP LENGTH }
  SUB   DX, word [W0T_H_T09]
  SUB   DX, word [W1T_T09]
  SUB   DX, word [W1T_T09+2]
  SUB   DX, word [W1T_T09+4]
  SUB   DX, word [W1T_T09+6]
  CMP   DL,DH
  JGE   @B4_2
  MOV   DL,DH

@B4_2:
  SUB   DL,CL                       { DL: R  (CL: RMAX) }

@B4_3:
  CMP   DL,0                        { R>0 ? }
  JLE   @B4_8
  MOV   AL,[WT0_T09]
  CMP   AL,[WR0_T09]                   { WT0<WR0 ? }
  JGE   @B4_4
  INC   [WT0_T09]                      { WT0=WT0+1 }
  DEC   DL                          { R=R-1 }
  JMP   @B4_3

@B4_4:
  MOV   AL,[WT1_T09]
  CMP   AL,[WR1_T09]                   { WT1<WR1 ? }
  JGE   @B4_5
  INC   [WT1_T09]                      { WT1=WT1+1 }
  DEC   DL                          { R=R-1 }
  JMP   @B4_3

@B4_5:
  MOV   AL,[WT2_T09]
  CMP   AL,[WR2_T09]                   { WT2<WR2 ? }
  JGE   @B4_6
  INC   [WT2_T09]                      { WT2=WT2+1 }
  DEC   DL                          { R=R-1 }
  JMP   @B4_3

@B4_6:
  INC   [WT3_T09]                      { WT3=WT3+1 }
  DEC   DL                          { R=R-1 }
  JMP   @B4_3

@B4_8:
  XOR   ESI,ESI
  XOR   EDI,EDI

@RET:
  MOV   EBX,[BUFHPOINT_T09]            { BUFHPOINT: POINTER TO BUFFER }
  MOV   AL,[W0_H_T09]
  MOV   AH,[WE0_H_T09]
  MOV   word [EBX+BUFHPTAB1_T09+60],AX
  MOV   AX, word [W0T_H_T09]
  MOV   word [EBX+BUFHPTAB1_T09+62],AX
  MOV   AL,[W11_H_T09]
  MOV   AH,[W12_H_T09]
  MOV   word [EBX+BUFHPTAB1_T09+64],AX
  MOV   AL,[LST11_H_T09]
  MOV   AH,[LST12_H_T09]
  MOV   word [EBX+BUFHPTAB1_T09+66],AX
  MOV   AL,[LL11_H_T09]
  MOV   AH,[LL12_H_T09]
  MOV   word [EBX+BUFHPTAB1_T09+68],AX
  MOV   EAX, dword [WS0_T09]
  MOV   dword [EBX+BUFHPTAB1_T09+70],EAX
  MOV   EAX, dword [WS1_T09]
  MOV   dword [EBX+BUFHPTAB1_T09+74],EAX
  MOV   EAX, dword [WS0T_T09]
  MOV   dword [EBX+BUFHPTAB1_T09+78],EAX
  MOV   EAX, dword [W1T_T09]
  MOV   dword [EBX+BUFHPTAB1_T09+82],EAX
  MOV   EAX, dword [W1T_T09+4]
  MOV   dword [EBX+BUFHPTAB1_T09+86],EAX
  MOV   AL,[WT0_T09]
  MOV   AH,[WT1_T09]
  MOV   word [EBX+BUFHPTAB1_T09+90],AX
  MOV   AL,[WT2_T09]
  MOV   AH,[WT3_T09]
  MOV   word [EBX+BUFHPTAB1_T09+92],AX
  MOV   AL,[WR0_T09]
  MOV   AH,[WR1_T09]
  MOV   word [EBX+BUFHPTAB1_T09+94],AX
  MOV   AL,[WR2_T09]
  MOV   AH,[WR3_T09]
  MOV   word [EBX+BUFHPTAB1_T09+96],AX
  MOV   AL,[TRLOSE_T09]
  MOV   AH,[WENT_T09]
  MOV   word [EBX+BUFHPTAB1_T09+98],AX
  MOV   AL,[HRNT_T09]
  MOV   AH,[HRST_T09]
  MOV   word [EBX+BUFHPTAB1_T09+100],AX
  MOV   AL,[WE0S1_H_T09]
  MOV   AH,[WE0S2_H_T09]
  MOV   word [EBX+BUFHPTAB1_T09+102],AX
  MOV   AL,[WE0X1_T09]
  MOV   AH,[WE0X2_T09]
  MOV   word [EBX+BUFHPTAB1_T09+104],AX
  MOV   AL,[TCASH_H_T09]
  MOV   AH,[FSWT_T09]
  MOV   word [EBX+BUFHPTAB1_T09+106],AX
  MOV   AL,[WE1_H_T09]
  MOV   AH,[W2FLG_H_T09]
  MOV   word [EBX+BUFHPTAB1_T09+108],AX
  XOR   EBX,EBX
  RET

 end;
end;
