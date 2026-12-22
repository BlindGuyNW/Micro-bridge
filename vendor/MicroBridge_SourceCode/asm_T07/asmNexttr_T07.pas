procedure asm_NEXTTR;

{************ asm_NEXTTR ***************************************************

  FUNCTION:   EVALUATE THE HAND AT THE END OF TRICKS.

  INPUT:  NTP_T07[0..3]            --- GENERATED HAND TABLE AT THE START OF TRICK.
          NSUITP_T07[0..3,0..3]
          RNKP_T07[0..3,0..3] (word)
          TRK_T07                  --- THE REST OF THE TRICKS AT THE END OF SEARCH
          LEADP_T07                --- LEAD SIDE AT THE START OF SEARCH
          TSUIT_                --- TRUMP SUIT NO.
          NTURN_T07                --- TURN NO. OF THE 1ST PLAYER OF THE TRICK
          PTURN_T07                --- TURN NO. OF THE TARGET PLAYER TO CALCULATE
          PSUIT_T07[0..3]          --- PSUIT(I): SUIT NO. OF PLAYED CARD, SIDE I
          PRNK_T07[0..3]           --- RANK(I):  RANK OF PLAYED CARD, SIDE I
          TCHECK_T07               --- TRUMP HOLDING FLAG. 1=BOTH SIDE
          NSERCH_               --- MAXIMUM DEPTH OF RECURSIVE CALL
          ISERCH_T07               --- CURRENT DEPTH OF RECURSIVE CALL

          DECLS_                --- DECLARER SIDE NO.
          DUMMY_                --- DUMMY SIDE NO.

          TDBLDMY2_T07
          TDBLDMY3_T07
          DBLDMY2_T07
          DBLDMY3_T07
          HFLAG3_T07

          PLEA_T07[0..15]          --- PLE TABLE
          PLEB_T07[0..15]
          PLEC_T07[0..15]
          PLED_T07[0..15]
          PLEE_T07[0..15]

          DBLFINNT_[0..3]       --- DBLFINNT(I): INITIAL SUIT LENGTH OF SUIT I
          DBLFINS0_[0..3]       --- DBLFINS2(I): KEY CARD SIDE OF SUIT I (CURRENT SAMPLE)
          DBLFINS1_[0..3]       --- DBLFINS1(I): KEY CARD SIDE OF SUIT I (PREVIOUS SAMPLE)
          DBLFINS2_[0..3]       --- DBLFINS2(I): KEY CARD SIDE OF SUIT I (2 SAMPLE BEFORE)

  OUTPUT: PLEE_T07[0..15]          --- PLE TABLE
          NBRANCH_T07
          DBLFINS0_[0..3]

 *********************************************************************** }
begin
 asm

  CALL  asm_TPOST                   { TPOST(E) }
  MOV   AL,[ISERCH_T07]
  CMP   AL,[NSERCH_]                { ISERCH < NSERCH ? }
  JGE   @B0
                                    { CHECK IF ALREADY TMEXPECT>NEXPECT ? }
  CMP   [TSUIT_],4
  JE    @B1
  MOV   EAX,[NEXPECT_T07]
  CMP   EAX,[TMEXPECT_]
  JBE   @B1
  CMP   [ISERCH_T07],4                 { STOP FURTHER SEARCH WHEN ALREADY ISERCH>=4 }
  JL    @B1

{         ***** BOTTOM OF TRICK SEARCH ***** }

@B0:
  MOV   AL,[TRK_T07]
  MOV   [TRK_A_T07],AL                 { COPY TRK   FOR WLTABL. }
  MOV   AL,[TSUIT_]
  MOV   [TSUIT_A_T07],AL               { COPY TSUIT FOR WLTABL. }
  CALL  asm_WLTABL                  { WLTABL(E) }
  JMP   @D1

{ ***** CACHE CHECK: 7,8,9,10,11,12TH TRICKS ********************************* }

@B1:
{ *** SET PLEZ FOR EDAGARI AT 1ST PLAYER OF NEXT TRICK *** }

  MOV   dword [PLEY_T07+C_WIN_],$FF    { WINY=-1 }
  MOV   dword [PLEY_T07+C_LOSE_],0
  MOV   [PLEY_TRP_T07],0
  CMP   [NTURN_T07],2
  JGE   @B3
  CMP   [TRK_T07],3                    { LAST 3-TRICK DOES NOT USE EDAGARI    }
  JLE   @B3                         { BECAUSE SIMPLE CACHE TABLE IS FASTER }
  MOV   AL,[SRCHBOTM_]
  CMP   [TRKSTART_],AL              { LAST N TO 4-TRICK ALWAYS USE EDAGARI }
  JLE   @B1_1

  CMP   [ISERCH_T07],2                 { ISERCH>=2 }
  JGE   @B1_1
  XOR   BX,BX
  MOV   BL,[LEAD1ST_]
  SHL   BX,2
  ADD   BL,[NTURN1ST_]
  MOV   AH, byte [EBX+SIDE_]        { AH: PLAY SIDE OF 1ST SEARCH TRICK }
  SHR   AH,1
  MOV   AL,[LEAD_A_T07]     { !!! IF 1ST PLAY SIDE OF DEPTH-1 TRICK IS THE SAME  }
  SHR   AL,1             {     PAIR OF NEXT LEAD SIDE, DO NOT USE EDAGARI !!! }
  CMP   AL,AH            {     THIS CASE, FAST COMPARE OF CMP2 DOES NOT APPLY }
  JE    @B3              {     AND NEED LAST 8-BYTE INFO OF PLE-Z TABLE.      }

@B1_1:
  CMP   byte [PLEE_T07+C_WLFLG_],1     { WLFLGE=1 ? }
  JNE   @B3
  CMP   byte [PLED_T07+C_WIN_],$FF
  JE    @B3

  MOV   EAX, dword [PLED_T07+C_WIN_]   { WIN?Y=WIN?D }
  MOV   dword [PLEY_T07+C_WIN_],EAX
  MOV   EAX, dword [PLED_T07+C_LOSE_]  { LOSE?Y=LOSE?D }
  MOV   dword [PLEY_T07+C_LOSE_],EAX
  XOR   BX,BX
  MOV   BL,[LEADP_T07]
  MOV   AL, byte [EBX+PSUIT_T07]
  CMP   AL,[TSUIT_]                 { TRUMP LEAD ? }
  JNE   @B1_2
  MOV   [PLEY_TRP_T07],1               { PLEY_TRP_T07=1 }
  JMP   @B3

@B1_2:
  MOV   AL, byte [PLEE_T07+C_TRUFF_]   { PLEY_TRP_T07=TRUFFE }
  MOV   [PLEY_TRP_T07],AL

{ *** END OF SETTING PLEZ *** }

@B3:
  CMP   [ISERCH_T07],2                 { ISERCH >= 2 ? }
  JL    @B5                         {!!! DO NOT USE BUFFER WHEN ISERCH=1  !!!}
                                    {!!! BUFFER IS ONLY FOR 1ST HAND PLAY !!!}
  MOV   AL,[SRCHBOTM_]
  CMP   [TRKSTART_],AL              { LAST N-TRICK ? }
  JG    @B3_1

  CMP   [TRK_T07],7                    { TRK=2,3,4,5,6,7 ? }
  JG    @B5
  CMP   [TRK_T07],2
  JL    @B5
  CMP   [TRK_T07],3
  JLE   @B3_2

{*** HASH CODE (BIT 15-0) FOR TRK=4,5,6,7 ************************

     HC=((RNK_A[0,0] shl 7)  xor (RNK_A[0,1] shl 6)  xor
         (RNK_A[0,2] shl 5)  xor (RNK_A[0,3] shl 4)  xor
         (RNK_A[1,0] shl 23) xor (RNK_A[1,1] shl 22) xor
         (RNK_A[1,2] shl 21) xor (RNK_A[1,3] shl 20) xor
         (RNK_A[2,0] shl 3)  xor (RNK_A[2,1] shl 2)  xor
         (RNK_A[2,2] shl 1)  xor (RNK_A[2,3] shl 0)  xor
         (RNK_A[3,0] shl 19) xor (RNK_A[3,1] shl 18) xor
         (RNK_A[3,2] shl 17) xor (RNK_A[3,3] shl 16) xor
         (BFKEY[0]   shl 0)  xor (BFKEY[1]   shl 8)  xor
         (BFKEY[2]   shl 16) xor (BFKEY[3]   shl 24) xor
         (PLEY[0-3]  shl  4) xor
         (PLEY[4-7])         xor (PLEY_TRP_T07) )

     HASH CODE = HC(BIT 15-0) xor
                 (HC(BIT 23-16) shr 8) xor
                 (HC(BIT 31-24) xor
                 (LEAD_A shl 14)

*************************************************************}

@B3_1:
  MOV   EAX, dword [RNK_A_T07]
  SHL   EAX,1
  XOR   EAX, dword [RNK_A_T07+8]
  SHL   EAX,1
  XOR   EAX, dword [RNK_A_T07+16]
  SHL   EAX,1
  XOR   EAX, dword [RNK_A_T07+24]
  SHL   EAX,1
  XOR   EAX, dword [RNK_A_T07+4]
  SHL   EAX,1
  XOR   EAX, dword [RNK_A_T07+12]
  SHL   EAX,1
  XOR   EAX, dword [RNK_A_T07+20]
  SHL   EAX,1
  XOR   EAX, dword [RNK_A_T07+28]
  XOR   EAX, dword [BFKEY_T07]
  MOV   EDX, dword [PLEY_T07]
  SHL   EDX,4
  XOR   DL,[PLEY_TRP_T07]
  XOR   EDX, dword [PLEY_T07+4]
  XOR   EAX,EDX
  XOR   EDX,EDX
  MOV   DX,AX
  SHR   EAX,16
  XCHG  AL,AH
  XOR   DX,AX

  XOR   AX,AX
  MOV   AL,[LEAD_A_T07]
  SHL   AX,14
  XOR   DX,AX
  SHL   EDX,6
  MOV   EBX,EDX
  JMP   @B4

{*** HASH CODE (BIT 15-0) FOR TRK=2, 3 *********************************

     TRK=2, 3 DOES NOT NEED PLEZ INFO.

     HC=((RNK_A[0,0] shl 7)  xor (RNK_A[0,1] shl 6)  xor
         (RNK_A[0,2] shl 5)  xor (RNK_A[0,3] shl 4)  xor
         (RNK_A[1,0] shl 23) xor (RNK_A[1,1] shl 22) xor
         (RNK_A[1,2] shl 21) xor (RNK_A[1,3] shl 20) xor
         (RNK_A[2,0] shl 3)  xor (RNK_A[2,1] shl 2)  xor
         (RNK_A[2,2] shl 1)  xor (RNK_A[2,3] shl 0)  xor
         (RNK_A[3,0] shl 19) xor (RNK_A[3,1] shl 18) xor
         (RNK_A[3,2] shl 17) xor (RNK_A[3,3] shl 16) xor
         (BFKEY[0]   shl 0)  xor (BFKEY[1]   shl 8)  xor
         (BFKEY[2]   shl 16) xor (BFKEY[3]   shl 24)

     HASH CODE = HC(BIT 15-0) xor
                 (HC(BIT 23-16) shr 8) xor
                 (HC(BIT 31-24) xor
                 (LEAD_A shl 14)

*************************************************************}

@B3_2:
  MOV   EAX, dword [RNK_A_T07]
  SHL   EAX,1
  XOR   EAX, dword [RNK_A_T07+8]
  SHL   EAX,1
  XOR   EAX, dword [RNK_A_T07+16]
  SHL   EAX,1
  XOR   EAX, dword [RNK_A_T07+24]
  SHL   EAX,1
  XOR   EAX, dword [RNK_A_T07+4]
  SHL   EAX,1
  XOR   EAX, dword [RNK_A_T07+12]
  SHL   EAX,1
  XOR   EAX, dword [RNK_A_T07+20]
  SHL   EAX,1
  XOR   EAX, dword [RNK_A_T07+28]
  XOR   EAX, dword [BFKEY_T07]
  XOR   EDX,EDX
  MOV   DX,AX
  SHR   EAX,16
  XCHG  AL,AH
  XOR   DX,AX

  XOR   AX,AX
  MOV   AL,[LEAD_A_T07]
  SHL   AX,14
  XOR   DX,AX
  SHL   EDX,6
  MOV   EBX,EDX

@B4:
  MOV   AL,[SRCHBOTM_]
  CMP   [TRKSTART_],AL              { LAST N-TRICK ? }
  JLE   @B4_2
                                    { NOT LAST N-TRICK }
  CMP   [ISERCH_T07],2
  JE    @BUF7
  CMP   [ISERCH_T07],3
  JE    @BUF6
  CMP   [ISERCH_T07],4
  JE    @BUF5
  JMP   @BUF4

@B4_2:                              { LAST N-TRICK }
  CMP   [TRK_T07],2
  JE    @BUF2
  CMP   [TRK_T07],3
  JE    @BUF3
  CMP   [TRK_T07],4
  JE    @BUF4
  CMP   [TRK_T07],5
  JE    @BUF5
  CMP   [TRK_T07],6
  JE    @BUF6
                                       { /*** DEPTH 2 0R 7TH TRICK CACHE ***/ }
@BUF7:
  MOV   [BUF7POINT_T07],EBX               { BUF7POINT: POINTER TO BUFFER }

  CMP   [NEXTTRCACHEOFF_],1
  JE    @BUF7_NOHIT                    { ==============> FOR CACHE DEBUGGING }

  MOV   AL, [LEAD_A_T07]
  MOV   AH, [TSUIT_]
  CMP   word [EBX+BUF7AREA1_T07],AX
  JNE   @BUF7_NEXT

  MOV   EAX, dword [RNK_A_T07]
  CMP   dword [EBX+BUF7AREA1_T07+4],EAX
  JNE   @BUF7_NEXT
  MOV   EAX, dword [RNK_A_T07+4]
  CMP   dword [EBX+BUF7AREA1_T07+8],EAX
  JNE   @BUF7_NEXT
  MOV   EAX, dword [RNK_A_T07+8]
  CMP   dword [EBX+BUF7AREA1_T07+12],EAX
  JNE   @BUF7_NEXT
  MOV   EAX, dword [RNK_A_T07+12]
  CMP   dword [EBX+BUF7AREA1_T07+16],EAX
  JNE   @BUF7_NEXT
  MOV   EAX, dword [RNK_A_T07+16]
  CMP   dword [EBX+BUF7AREA1_T07+20],EAX
  JNE   @BUF7_NEXT
  MOV   EAX, dword [RNK_A_T07+20]
  CMP   dword [EBX+BUF7AREA1_T07+24],EAX
  JNE   @BUF7_NEXT
  MOV   EAX, dword [RNK_A_T07+24]
  CMP   dword [EBX+BUF7AREA1_T07+28],EAX
  JNE   @BUF7_NEXT
  MOV   EAX, dword [RNK_A_T07+28]
  CMP   dword [EBX+BUF7AREA1_T07+32],EAX
  JNE   @BUF7_NEXT
  MOV   EAX, dword [BFKEY_T07]
  CMP   dword [EBX+BUF7AREA1_T07+36],EAX
  JNE   @BUF7_NEXT
  MOV   EAX, dword [PLEY_T07]
  CMP   dword [EBX+BUF7AREA1_T07+40],EAX
  JNE   @BUF7_NEXT
  MOV   EAX, dword [PLEY_T07+4]
  CMP   dword [EBX+BUF7AREA1_T07+44],EAX
  JNE   @BUF7_NEXT
  MOV   AL,[PLEY_TRP_T07]
  CMP   byte [EBX+BUF7AREA1_T07+48],AL
  JNE   @BUF7_NEXT

{ HIT BUFFER 1 }

  INC   [BUF7_HIT1_T07]
  MOV   EAX, dword [EBX+BUF7AREA1_T07+50]
  MOV   dword [PLEE_T07],EAX
  MOV   EAX, dword [EBX+BUF7AREA1_T07+54]
  MOV   dword [PLEE_T07+4],EAX
  JMP   @BUF7_1

 { TRY 2ND BUFFER }

@BUF7_NEXT:
  MOV   AL, [LEAD_A_T07]
  MOV   AH, [TSUIT_]
  CMP   word [EBX+BUF7AREA2_T07],AX
  JNE   @BUF7_NOHIT

  MOV   EAX, dword [RNK_A_T07]
  CMP   dword [EBX+BUF7AREA2_T07+4],EAX
  JNE   @BUF7_NOHIT
  MOV   EAX, dword [RNK_A_T07+4]
  CMP   dword [EBX+BUF7AREA2_T07+8],EAX
  JNE   @BUF7_NOHIT
  MOV   EAX, dword [RNK_A_T07+8]
  CMP   dword [EBX+BUF7AREA2_T07+12],EAX
  JNE   @BUF7_NOHIT
  MOV   EAX, dword [RNK_A_T07+12]
  CMP   dword [EBX+BUF7AREA2_T07+16],EAX
  JNE   @BUF7_NOHIT
  MOV   EAX, dword [RNK_A_T07+16]
  CMP   dword [EBX+BUF7AREA2_T07+20],EAX
  JNE   @BUF7_NOHIT
  MOV   EAX, dword [RNK_A_T07+20]
  CMP   dword [EBX+BUF7AREA2_T07+24],EAX
  JNE   @BUF7_NOHIT
  MOV   EAX, dword [RNK_A_T07+24]
  CMP   dword [EBX+BUF7AREA2_T07+28],EAX
  JNE   @BUF7_NOHIT
  MOV   EAX, dword [RNK_A_T07+28]
  CMP   dword [EBX+BUF7AREA2_T07+32],EAX
  JNE   @BUF7_NOHIT
  MOV   EAX, dword [BFKEY_T07]
  CMP   dword [EBX+BUF7AREA2_T07+36],EAX
  JNE   @BUF7_NOHIT
  MOV   EAX, dword [PLEY_T07]
  CMP   dword [EBX+BUF7AREA2_T07+40],EAX
  JNE   @BUF7_NOHIT
  MOV   EAX, dword [PLEY_T07+4]
  CMP   dword [EBX+BUF7AREA2_T07+44],EAX
  JNE   @BUF7_NOHIT
  MOV   AL, [PLEY_TRP_T07]
  CMP   byte [EBX+BUF7AREA2_T07+48],AL
  JNE   @BUF7_NOHIT

{ HIT BUFFER 2 }

  INC   [BUF7_HIT2_T07]
  MOV   EAX, dword [EBX+BUF7AREA2_T07+50]
  MOV   dword [PLEE_T07],EAX
  MOV   EAX, dword [EBX+BUF7AREA2_T07+54]
  MOV   dword [PLEE_T07+4],EAX

@BUF7_1:
  MOV   AL,[LEADP_T07]
  MOV   AH,[LEAD_A_T07]
  SHR   AL,1
  SHR   AH,1
  CMP   AL,AH                       { LEAD PAIR OF TRICK 6TH = LEAD PAIR OF TRICK 7TH ? }
  JE    @BUF7_2

  MOV   EAX, dword [PLEE_T07+C_WIN_]
  MOV   EDX, dword [PLEE_T07+C_LOSE_]
  MOV   dword [PLEE_T07+C_WIN_],EDX
  MOV   dword [PLEE_T07+C_LOSE_],EAX

@BUF7_2:
  XOR   EBX,EBX
  JMP   @D1

@BUF7_NOHIT:
  INC   [BUF7_NOHIT_T07]
  CMP   word [EBX+BUF7AREA1_T07],$FFFF
  JE    @BUF7_NOHIT5

{ MOV BUFFER 1 TO BUFFER 2 }

  MOV   AX, word [EBX+BUF7AREA1_T07]
  MOV   word [EBX+BUF7AREA2_T07],AX
  MOV   EAX, dword [EBX+BUF7AREA1_T07+4]
  MOV   dword [EBX+BUF7AREA2_T07+4],EAX
  MOV   EAX, dword [EBX+BUF7AREA1_T07+8]
  MOV   dword [EBX+BUF7AREA2_T07+8],EAX
  MOV   EAX, dword [EBX+BUF7AREA1_T07+12]
  MOV   dword [EBX+BUF7AREA2_T07+12],EAX
  MOV   EAX, dword [EBX+BUF7AREA1_T07+16]
  MOV   dword [EBX+BUF7AREA2_T07+16],EAX
  MOV   EAX, dword [EBX+BUF7AREA1_T07+20]
  MOV   dword [EBX+BUF7AREA2_T07+20],EAX
  MOV   EAX, dword [EBX+BUF7AREA1_T07+24]
  MOV   dword [EBX+BUF7AREA2_T07+24],EAX
  MOV   EAX, dword [EBX+BUF7AREA1_T07+28]
  MOV   dword [EBX+BUF7AREA2_T07+28],EAX
  MOV   EAX, dword [EBX+BUF7AREA1_T07+32]
  MOV   dword [EBX+BUF7AREA2_T07+32],EAX
  MOV   EAX, dword [EBX+BUF7AREA1_T07+36]
  MOV   dword [EBX+BUF7AREA2_T07+36],EAX
  MOV   EAX, dword [EBX+BUF7AREA1_T07+40]
  MOV   dword [EBX+BUF7AREA2_T07+40],EAX
  MOV   EAX, dword [EBX+BUF7AREA1_T07+44]
  MOV   dword [EBX+BUF7AREA2_T07+44],EAX
  MOV   EAX, dword [EBX+BUF7AREA1_T07+48]
  MOV   dword [EBX+BUF7AREA2_T07+48],EAX
  MOV   EAX, dword [EBX+BUF7AREA1_T07+52]
  MOV   dword [EBX+BUF7AREA2_T07+52],EAX
  MOV   AX, word [EBX+BUF7AREA1_T07+56]
  MOV   word [EBX+BUF7AREA2_T07+56],AX

@BUF7_NOHIT5:
  MOV   AL, [LEAD_A_T07]
  MOV   AH, [TSUIT_]
  MOV   word [EBX+BUF7AREA1_T07],AX

  MOV   EAX, dword [RNK_A_T07]
  MOV   dword [EBX+BUF7AREA1_T07+4],EAX
  MOV   EAX, dword [RNK_A_T07+4]
  MOV   dword [EBX+BUF7AREA1_T07+8],EAX
  MOV   EAX, dword [RNK_A_T07+8]
  MOV   dword [EBX+BUF7AREA1_T07+12],EAX
  MOV   EAX, dword [RNK_A_T07+12]
  MOV   dword [EBX+BUF7AREA1_T07+16],EAX
  MOV   EAX, dword [RNK_A_T07+16]
  MOV   dword [EBX+BUF7AREA1_T07+20],EAX
  MOV   EAX, dword [RNK_A_T07+20]
  MOV   dword [EBX+BUF7AREA1_T07+24],EAX
  MOV   EAX, dword [RNK_A_T07+24]
  MOV   dword [EBX+BUF7AREA1_T07+28],EAX
  MOV   EAX, dword [RNK_A_T07+28]
  MOV   dword [EBX+BUF7AREA1_T07+32],EAX
  MOV   EAX, dword [BFKEY_T07]
  MOV   dword [EBX+BUF7AREA1_T07+36],EAX
  MOV   EAX, dword [PLEY_T07]
  MOV   dword [EBX+BUF7AREA1_T07+40],EAX
  MOV   EAX, dword [PLEY_T07+4]
  MOV   dword [EBX+BUF7AREA1_T07+44],EAX
  MOV   AL, [PLEY_TRP_T07]
  MOV   byte [EBX+BUF7AREA1_T07+48],AL
  XOR   EBX,EBX
  JMP   @B5
                                       { /*** DEPTH 3 0R 8TH TRICK CACHE ***/ }
@BUF6:
  MOV   [BUF6POINT_T07],EBX               { BUF6POINT: POINTER TO BUFFER }

  CMP   [NEXTTRCACHEOFF_],1
  JE    @BUF6_NOHIT                    { ==============> FOR CACHE DEBUGGING }

  MOV   AL, [LEAD_A_T07]
  MOV   AH, [TSUIT_]
  CMP   word [EBX+BUF6AREA1_T07],AX
  JNE   @BUF6_NEXT

  MOV   EAX, dword [RNK_A_T07]
  CMP   dword [EBX+BUF6AREA1_T07+4],EAX
  JNE   @BUF6_NEXT
  MOV   EAX, dword [RNK_A_T07+4]
  CMP   dword [EBX+BUF6AREA1_T07+8],EAX
  JNE   @BUF6_NEXT
  MOV   EAX, dword [RNK_A_T07+8]
  CMP   dword [EBX+BUF6AREA1_T07+12],EAX
  JNE   @BUF6_NEXT
  MOV   EAX, dword [RNK_A_T07+12]
  CMP   dword [EBX+BUF6AREA1_T07+16],EAX
  JNE   @BUF6_NEXT
  MOV   EAX, dword [RNK_A_T07+16]
  CMP   dword [EBX+BUF6AREA1_T07+20],EAX
  JNE   @BUF6_NEXT
  MOV   EAX, dword [RNK_A_T07+20]
  CMP   dword [EBX+BUF6AREA1_T07+24],EAX
  JNE   @BUF6_NEXT
  MOV   EAX, dword [RNK_A_T07+24]
  CMP   dword [EBX+BUF6AREA1_T07+28],EAX
  JNE   @BUF6_NEXT
  MOV   EAX, dword [RNK_A_T07+28]
  CMP   dword [EBX+BUF6AREA1_T07+32],EAX
  JNE   @BUF6_NEXT
  MOV   EAX, dword [BFKEY_T07]
  CMP   dword [EBX+BUF6AREA1_T07+36],EAX
  JNE   @BUF6_NEXT
  MOV   EAX, dword [PLEY_T07]
  CMP   dword [EBX+BUF6AREA1_T07+40],EAX
  JNE   @BUF6_NEXT
  MOV   EAX, dword [PLEY_T07+4]
  CMP   dword [EBX+BUF6AREA1_T07+44],EAX
  JNE   @BUF6_NEXT
  MOV   AL,[PLEY_TRP_T07]
  CMP   byte [EBX+BUF6AREA1_T07+48],AL
  JNE   @BUF6_NEXT

{ HIT BUFFER 1 }

  INC   [BUF6_HIT1_T07]
  MOV   EAX, dword [EBX+BUF6AREA1_T07+50]
  MOV   dword [PLEE_T07],EAX
  MOV   EAX, dword [EBX+BUF6AREA1_T07+54]
  MOV   dword [PLEE_T07+4],EAX
  JMP   @BUF6_1

 { TRY 2ND BUFFER }

@BUF6_NEXT:
  MOV   AL, [LEAD_A_T07]
  MOV   AH, [TSUIT_]
  CMP   word [EBX+BUF6AREA2_T07],AX
  JNE   @BUF6_NOHIT

  MOV   EAX, dword [RNK_A_T07]
  CMP   dword [EBX+BUF6AREA2_T07+4],EAX
  JNE   @BUF6_NOHIT
  MOV   EAX, dword [RNK_A_T07+4]
  CMP   dword [EBX+BUF6AREA2_T07+8],EAX
  JNE   @BUF6_NOHIT
  MOV   EAX, dword [RNK_A_T07+8]
  CMP   dword [EBX+BUF6AREA2_T07+12],EAX
  JNE   @BUF6_NOHIT
  MOV   EAX, dword [RNK_A_T07+12]
  CMP   dword [EBX+BUF6AREA2_T07+16],EAX
  JNE   @BUF6_NOHIT
  MOV   EAX, dword [RNK_A_T07+16]
  CMP   dword [EBX+BUF6AREA2_T07+20],EAX
  JNE   @BUF6_NOHIT
  MOV   EAX, dword [RNK_A_T07+20]
  CMP   dword [EBX+BUF6AREA2_T07+24],EAX
  JNE   @BUF6_NOHIT
  MOV   EAX, dword [RNK_A_T07+24]
  CMP   dword [EBX+BUF6AREA2_T07+28],EAX
  JNE   @BUF6_NOHIT
  MOV   EAX, dword [RNK_A_T07+28]
  CMP   dword [EBX+BUF6AREA2_T07+32],EAX
  JNE   @BUF6_NOHIT
  MOV   EAX, dword [BFKEY_T07]
  CMP   dword [EBX+BUF6AREA2_T07+36],EAX
  JNE   @BUF6_NOHIT
  MOV   EAX, dword [PLEY_T07]
  CMP   dword [EBX+BUF6AREA2_T07+40],EAX
  JNE   @BUF6_NOHIT
  MOV   EAX, dword [PLEY_T07+4]
  CMP   dword [EBX+BUF6AREA2_T07+44],EAX
  JNE   @BUF6_NOHIT
  MOV   AL, [PLEY_TRP_T07]
  CMP   byte [EBX+BUF6AREA2_T07+48],AL
  JNE   @BUF6_NOHIT

{ HIT BUFFER 2 }

  INC   [BUF6_HIT2_T07]
  MOV   EAX, dword [EBX+BUF6AREA2_T07+50]
  MOV   dword [PLEE_T07],EAX
  MOV   EAX, dword [EBX+BUF6AREA2_T07+54]
  MOV   dword [PLEE_T07+4],EAX

@BUF6_1:
  MOV   AL,[LEADP_T07]
  MOV   AH,[LEAD_A_T07]
  SHR   AL,1
  SHR   AH,1
  CMP   AL,AH                       { LEAD PAIR OF TRICK 7TH = LEAD PAIR OF TRICK 8TH ? }
  JE    @BUF6_2

  MOV   EAX, dword [PLEE_T07+C_WIN_]
  MOV   EDX, dword [PLEE_T07+C_LOSE_]
  MOV   dword [PLEE_T07+C_WIN_],EDX
  MOV   dword [PLEE_T07+C_LOSE_],EAX

@BUF6_2:
  XOR   EBX,EBX
  JMP   @D1

@BUF6_NOHIT:
  INC   [BUF6_NOHIT_T07]
  CMP   word [EBX+BUF6AREA1_T07],$FFFF
  JE    @BUF6_NOHIT5

{ MOV BUFFER 1 TO BUFFER 2 }

  MOV   AX, word [EBX+BUF6AREA1_T07]
  MOV   word [EBX+BUF6AREA2_T07],AX
  MOV   EAX, dword [EBX+BUF6AREA1_T07+4]
  MOV   dword [EBX+BUF6AREA2_T07+4],EAX
  MOV   EAX, dword [EBX+BUF6AREA1_T07+8]
  MOV   dword [EBX+BUF6AREA2_T07+8],EAX
  MOV   EAX, dword [EBX+BUF6AREA1_T07+12]
  MOV   dword [EBX+BUF6AREA2_T07+12],EAX
  MOV   EAX, dword [EBX+BUF6AREA1_T07+16]
  MOV   dword [EBX+BUF6AREA2_T07+16],EAX
  MOV   EAX, dword [EBX+BUF6AREA1_T07+20]
  MOV   dword [EBX+BUF6AREA2_T07+20],EAX
  MOV   EAX, dword [EBX+BUF6AREA1_T07+24]
  MOV   dword [EBX+BUF6AREA2_T07+24],EAX
  MOV   EAX, dword [EBX+BUF6AREA1_T07+28]
  MOV   dword [EBX+BUF6AREA2_T07+28],EAX
  MOV   EAX, dword [EBX+BUF6AREA1_T07+32]
  MOV   dword [EBX+BUF6AREA2_T07+32],EAX
  MOV   EAX, dword [EBX+BUF6AREA1_T07+36]
  MOV   dword [EBX+BUF6AREA2_T07+36],EAX
  MOV   EAX, dword [EBX+BUF6AREA1_T07+40]
  MOV   dword [EBX+BUF6AREA2_T07+40],EAX
  MOV   EAX, dword [EBX+BUF6AREA1_T07+44]
  MOV   dword [EBX+BUF6AREA2_T07+44],EAX
  MOV   EAX, dword [EBX+BUF6AREA1_T07+48]
  MOV   dword [EBX+BUF6AREA2_T07+48],EAX
  MOV   EAX, dword [EBX+BUF6AREA1_T07+52]
  MOV   dword [EBX+BUF6AREA2_T07+52],EAX
  MOV   AX, word [EBX+BUF6AREA1_T07+56]
  MOV   word [EBX+BUF6AREA2_T07+56],AX

@BUF6_NOHIT5:
  MOV   AL, [LEAD_A_T07]
  MOV   AH, [TSUIT_]
  MOV   word [EBX+BUF6AREA1_T07],AX

  MOV   EAX, dword [RNK_A_T07]
  MOV   dword [EBX+BUF6AREA1_T07+4],EAX
  MOV   EAX, dword [RNK_A_T07+4]
  MOV   dword [EBX+BUF6AREA1_T07+8],EAX
  MOV   EAX, dword [RNK_A_T07+8]
  MOV   dword [EBX+BUF6AREA1_T07+12],EAX
  MOV   EAX, dword [RNK_A_T07+12]
  MOV   dword [EBX+BUF6AREA1_T07+16],EAX
  MOV   EAX, dword [RNK_A_T07+16]
  MOV   dword [EBX+BUF6AREA1_T07+20],EAX
  MOV   EAX, dword [RNK_A_T07+20]
  MOV   dword [EBX+BUF6AREA1_T07+24],EAX
  MOV   EAX, dword [RNK_A_T07+24]
  MOV   dword [EBX+BUF6AREA1_T07+28],EAX
  MOV   EAX, dword [RNK_A_T07+28]
  MOV   dword [EBX+BUF6AREA1_T07+32],EAX
  MOV   EAX, dword [BFKEY_T07]
  MOV   dword [EBX+BUF6AREA1_T07+36],EAX
  MOV   EAX, dword [PLEY_T07]
  MOV   dword [EBX+BUF6AREA1_T07+40],EAX
  MOV   EAX, dword [PLEY_T07+4]
  MOV   dword [EBX+BUF6AREA1_T07+44],EAX
  MOV   AL, [PLEY_TRP_T07]
  MOV   byte [EBX+BUF6AREA1_T07+48],AL
  XOR   EBX,EBX
  JMP   @B5
                                       { /*** DEPTH 4 0R 9TH TRICK CACHE ***/ }
@BUF5:
  MOV   [BUF5POINT_T07],EBX               { BUF5POINT: POINTER TO BUFFER }

  CMP   [NEXTTRCACHEOFF_],1
  JE    @BUF5_NOHIT                    { ==============> FOR CACHE DEBUGGING }

  MOV   AL, [LEAD_A_T07]
  MOV   AH, [TSUIT_]
  CMP   word [EBX+BUF5AREA1_T07],AX
  JNE   @BUF5_NEXT

  MOV   EAX, dword [RNK_A_T07]
  CMP   dword [EBX+BUF5AREA1_T07+4],EAX
  JNE   @BUF5_NEXT
  MOV   EAX, dword [RNK_A_T07+4]
  CMP   dword [EBX+BUF5AREA1_T07+8],EAX
  JNE   @BUF5_NEXT
  MOV   EAX, dword [RNK_A_T07+8]
  CMP   dword [EBX+BUF5AREA1_T07+12],EAX
  JNE   @BUF5_NEXT
  MOV   EAX, dword [RNK_A_T07+12]
  CMP   dword [EBX+BUF5AREA1_T07+16],EAX
  JNE   @BUF5_NEXT
  MOV   EAX, dword [RNK_A_T07+16]
  CMP   dword [EBX+BUF5AREA1_T07+20],EAX
  JNE   @BUF5_NEXT
  MOV   EAX, dword [RNK_A_T07+20]
  CMP   dword [EBX+BUF5AREA1_T07+24],EAX
  JNE   @BUF5_NEXT
  MOV   EAX, dword [RNK_A_T07+24]
  CMP   dword [EBX+BUF5AREA1_T07+28],EAX
  JNE   @BUF5_NEXT
  MOV   EAX, dword [RNK_A_T07+28]
  CMP   dword [EBX+BUF5AREA1_T07+32],EAX
  JNE   @BUF5_NEXT
  MOV   EAX, dword [BFKEY_T07]
  CMP   dword [EBX+BUF5AREA1_T07+36],EAX
  JNE   @BUF5_NEXT
  MOV   EAX, dword [PLEY_T07]
  CMP   dword [EBX+BUF5AREA1_T07+40],EAX
  JNE   @BUF5_NEXT
  MOV   EAX, dword [PLEY_T07+4]
  CMP   dword [EBX+BUF5AREA1_T07+44],EAX
  JNE   @BUF5_NEXT
  MOV   AL,[PLEY_TRP_T07]
  CMP   byte [EBX+BUF5AREA1_T07+48],AL
  JNE   @BUF5_NEXT

{ HIT BUFFER 1 }

  INC   [BUF5_HIT1_T07]
  MOV   EAX, dword [EBX+BUF5AREA1_T07+50]
  MOV   dword [PLEE_T07],EAX
  MOV   EAX, dword [EBX+BUF5AREA1_T07+54]
  MOV   dword [PLEE_T07+4],EAX
  JMP   @BUF5_1

 { TRY 2ND BUFFER }

@BUF5_NEXT:
  MOV   AL, [LEAD_A_T07]
  MOV   AH, [TSUIT_]
  CMP   word [EBX+BUF5AREA2_T07],AX
  JNE   @BUF5_NOHIT

  MOV   EAX, dword [RNK_A_T07]
  CMP   dword [EBX+BUF5AREA2_T07+4],EAX
  JNE   @BUF5_NOHIT
  MOV   EAX, dword [RNK_A_T07+4]
  CMP   dword [EBX+BUF5AREA2_T07+8],EAX
  JNE   @BUF5_NOHIT
  MOV   EAX, dword [RNK_A_T07+8]
  CMP   dword [EBX+BUF5AREA2_T07+12],EAX
  JNE   @BUF5_NOHIT
  MOV   EAX, dword [RNK_A_T07+12]
  CMP   dword [EBX+BUF5AREA2_T07+16],EAX
  JNE   @BUF5_NOHIT
  MOV   EAX, dword [RNK_A_T07+16]
  CMP   dword [EBX+BUF5AREA2_T07+20],EAX
  JNE   @BUF5_NOHIT
  MOV   EAX, dword [RNK_A_T07+20]
  CMP   dword [EBX+BUF5AREA2_T07+24],EAX
  JNE   @BUF5_NOHIT
  MOV   EAX, dword [RNK_A_T07+24]
  CMP   dword [EBX+BUF5AREA2_T07+28],EAX
  JNE   @BUF5_NOHIT
  MOV   EAX, dword [RNK_A_T07+28]
  CMP   dword [EBX+BUF5AREA2_T07+32],EAX
  JNE   @BUF5_NOHIT
  MOV   EAX, dword [BFKEY_T07]
  CMP   dword [EBX+BUF5AREA2_T07+36],EAX
  JNE   @BUF5_NOHIT
  MOV   EAX, dword [PLEY_T07]
  CMP   dword [EBX+BUF5AREA2_T07+40],EAX
  JNE   @BUF5_NOHIT
  MOV   EAX, dword [PLEY_T07+4]
  CMP   dword [EBX+BUF5AREA2_T07+44],EAX
  JNE   @BUF5_NOHIT
  MOV   AL, [PLEY_TRP_T07]
  CMP   byte [EBX+BUF5AREA2_T07+48],AL
  JNE   @BUF5_NOHIT

{ HIT BUFFER 2 }

  INC   [BUF5_HIT2_T07]
  MOV   EAX, dword [EBX+BUF5AREA2_T07+50]
  MOV   dword [PLEE_T07],EAX
  MOV   EAX, dword [EBX+BUF5AREA2_T07+54]
  MOV   dword [PLEE_T07+4],EAX

@BUF5_1:
  MOV   AL,[LEADP_T07]
  MOV   AH,[LEAD_A_T07]
  SHR   AL,1
  SHR   AH,1
  CMP   AL,AH                       { LEAD PAIR OF TRICK 8TH = LEAD PAIR OF TRICK 9TH ? }
  JE    @BUF5_2

  MOV   EAX, dword [PLEE_T07+C_WIN_]
  MOV   EDX, dword [PLEE_T07+C_LOSE_]
  MOV   dword [PLEE_T07+C_WIN_],EDX
  MOV   dword [PLEE_T07+C_LOSE_],EAX

@BUF5_2:
  XOR   EBX,EBX
  JMP   @D1

@BUF5_NOHIT:
  INC   [BUF5_NOHIT_T07]
  CMP   word [EBX+BUF5AREA1_T07],$FFFF
  JE    @BUF5_NOHIT5

{ MOV BUFFER 1 TO BUFFER 2 }

  MOV   AX, word [EBX+BUF5AREA1_T07]
  MOV   word [EBX+BUF5AREA2_T07],AX
  MOV   EAX, dword [EBX+BUF5AREA1_T07+4]
  MOV   dword [EBX+BUF5AREA2_T07+4],EAX
  MOV   EAX, dword [EBX+BUF5AREA1_T07+8]
  MOV   dword [EBX+BUF5AREA2_T07+8],EAX
  MOV   EAX, dword [EBX+BUF5AREA1_T07+12]
  MOV   dword [EBX+BUF5AREA2_T07+12],EAX
  MOV   EAX, dword [EBX+BUF5AREA1_T07+16]
  MOV   dword [EBX+BUF5AREA2_T07+16],EAX
  MOV   EAX, dword [EBX+BUF5AREA1_T07+20]
  MOV   dword [EBX+BUF5AREA2_T07+20],EAX
  MOV   EAX, dword [EBX+BUF5AREA1_T07+24]
  MOV   dword [EBX+BUF5AREA2_T07+24],EAX
  MOV   EAX, dword [EBX+BUF5AREA1_T07+28]
  MOV   dword [EBX+BUF5AREA2_T07+28],EAX
  MOV   EAX, dword [EBX+BUF5AREA1_T07+32]
  MOV   dword [EBX+BUF5AREA2_T07+32],EAX
  MOV   EAX, dword [EBX+BUF5AREA1_T07+36]
  MOV   dword [EBX+BUF5AREA2_T07+36],EAX
  MOV   EAX, dword [EBX+BUF5AREA1_T07+40]
  MOV   dword [EBX+BUF5AREA2_T07+40],EAX
  MOV   EAX, dword [EBX+BUF5AREA1_T07+44]
  MOV   dword [EBX+BUF5AREA2_T07+44],EAX
  MOV   EAX, dword [EBX+BUF5AREA1_T07+48]
  MOV   dword [EBX+BUF5AREA2_T07+48],EAX
  MOV   EAX, dword [EBX+BUF5AREA1_T07+52]
  MOV   dword [EBX+BUF5AREA2_T07+52],EAX
  MOV   AX, word [EBX+BUF5AREA1_T07+56]
  MOV   word [EBX+BUF5AREA2_T07+56],AX

@BUF5_NOHIT5:
  MOV   AL, [LEAD_A_T07]
  MOV   AH, [TSUIT_]
  MOV   word [EBX+BUF5AREA1_T07],AX

  MOV   EAX, dword [RNK_A_T07]
  MOV   dword [EBX+BUF5AREA1_T07+4],EAX
  MOV   EAX, dword [RNK_A_T07+4]
  MOV   dword [EBX+BUF5AREA1_T07+8],EAX
  MOV   EAX, dword [RNK_A_T07+8]
  MOV   dword [EBX+BUF5AREA1_T07+12],EAX
  MOV   EAX, dword [RNK_A_T07+12]
  MOV   dword [EBX+BUF5AREA1_T07+16],EAX
  MOV   EAX, dword [RNK_A_T07+16]
  MOV   dword [EBX+BUF5AREA1_T07+20],EAX
  MOV   EAX, dword [RNK_A_T07+20]
  MOV   dword [EBX+BUF5AREA1_T07+24],EAX
  MOV   EAX, dword [RNK_A_T07+24]
  MOV   dword [EBX+BUF5AREA1_T07+28],EAX
  MOV   EAX, dword [RNK_A_T07+28]
  MOV   dword [EBX+BUF5AREA1_T07+32],EAX
  MOV   EAX, dword [BFKEY_T07]
  MOV   dword [EBX+BUF5AREA1_T07+36],EAX
  MOV   EAX, dword [PLEY_T07]
  MOV   dword [EBX+BUF5AREA1_T07+40],EAX
  MOV   EAX, dword [PLEY_T07+4]
  MOV   dword [EBX+BUF5AREA1_T07+44],EAX
  MOV   AL, [PLEY_TRP_T07]
  MOV   byte [EBX+BUF5AREA1_T07+48],AL
  XOR   EBX,EBX
  JMP   @B5
                                       { /*** DEPTH 5 0R 10TH TRICK CACHE ***/ }
@BUF4:
  MOV   [BUF4POINT_T07],EBX               { BUF4POINT: POINTER TO BUFFER }

  CMP   [NEXTTRCACHEOFF_],1
  JE    @BUF4_NOHIT                    { ==============> FOR CACHE DEBUGGING }

  MOV   AL, [LEAD_A_T07]
  MOV   AH, [TSUIT_]
  CMP   word [EBX+BUF4AREA1_T07],AX
  JNE   @BUF4_NEXT

  MOV   EAX, dword [RNK_A_T07]
  CMP   dword [EBX+BUF4AREA1_T07+4],EAX
  JNE   @BUF4_NEXT
  MOV   EAX, dword [RNK_A_T07+4]
  CMP   dword [EBX+BUF4AREA1_T07+8],EAX
  JNE   @BUF4_NEXT
  MOV   EAX, dword [RNK_A_T07+8]
  CMP   dword [EBX+BUF4AREA1_T07+12],EAX
  JNE   @BUF4_NEXT
  MOV   EAX, dword [RNK_A_T07+12]
  CMP   dword [EBX+BUF4AREA1_T07+16],EAX
  JNE   @BUF4_NEXT
  MOV   EAX, dword [RNK_A_T07+16]
  CMP   dword [EBX+BUF4AREA1_T07+20],EAX
  JNE   @BUF4_NEXT
  MOV   EAX, dword [RNK_A_T07+20]
  CMP   dword [EBX+BUF4AREA1_T07+24],EAX
  JNE   @BUF4_NEXT
  MOV   EAX, dword [RNK_A_T07+24]
  CMP   dword [EBX+BUF4AREA1_T07+28],EAX
  JNE   @BUF4_NEXT
  MOV   EAX, dword [RNK_A_T07+28]
  CMP   dword [EBX+BUF4AREA1_T07+32],EAX
  JNE   @BUF4_NEXT
  MOV   EAX, dword [BFKEY_T07]
  CMP   dword [EBX+BUF4AREA1_T07+36],EAX
  JNE   @BUF4_NEXT
  MOV   EAX, dword [PLEY_T07]
  CMP   dword [EBX+BUF4AREA1_T07+40],EAX
  JNE   @BUF4_NEXT
  MOV   EAX, dword [PLEY_T07+4]
  CMP   dword [EBX+BUF4AREA1_T07+44],EAX
  JNE   @BUF4_NEXT
  MOV   AL,[PLEY_TRP_T07]
  CMP   byte [EBX+BUF4AREA1_T07+48],AL
  JNE   @BUF4_NEXT

{ HIT BUFFER 1 }

  INC   [BUF4_HIT1_T07]
  MOV   EAX, dword [EBX+BUF4AREA1_T07+50]
  MOV   dword [PLEE_T07],EAX
  MOV   EAX, dword [EBX+BUF4AREA1_T07+54]
  MOV   dword [PLEE_T07+4],EAX
  JMP   @BUF4_1

 { TRY 2ND BUFFER }

@BUF4_NEXT:
  MOV   AL, [LEAD_A_T07]
  MOV   AH, [TSUIT_]
  CMP   word [EBX+BUF4AREA2_T07],AX
  JNE   @BUF4_NOHIT

  MOV   EAX, dword [RNK_A_T07]
  CMP   dword [EBX+BUF4AREA2_T07+4],EAX
  JNE   @BUF4_NOHIT
  MOV   EAX, dword [RNK_A_T07+4]
  CMP   dword [EBX+BUF4AREA2_T07+8],EAX
  JNE   @BUF4_NOHIT
  MOV   EAX, dword [RNK_A_T07+8]
  CMP   dword [EBX+BUF4AREA2_T07+12],EAX
  JNE   @BUF4_NOHIT
  MOV   EAX, dword [RNK_A_T07+12]
  CMP   dword [EBX+BUF4AREA2_T07+16],EAX
  JNE   @BUF4_NOHIT
  MOV   EAX, dword [RNK_A_T07+16]
  CMP   dword [EBX+BUF4AREA2_T07+20],EAX
  JNE   @BUF4_NOHIT
  MOV   EAX, dword [RNK_A_T07+20]
  CMP   dword [EBX+BUF4AREA2_T07+24],EAX
  JNE   @BUF4_NOHIT
  MOV   EAX, dword [RNK_A_T07+24]
  CMP   dword [EBX+BUF4AREA2_T07+28],EAX
  JNE   @BUF4_NOHIT
  MOV   EAX, dword [RNK_A_T07+28]
  CMP   dword [EBX+BUF4AREA2_T07+32],EAX
  JNE   @BUF4_NOHIT
  MOV   EAX, dword [BFKEY_T07]
  CMP   dword [EBX+BUF4AREA2_T07+36],EAX
  JNE   @BUF4_NOHIT
  MOV   EAX, dword [PLEY_T07]
  CMP   dword [EBX+BUF4AREA2_T07+40],EAX
  JNE   @BUF4_NOHIT
  MOV   EAX, dword [PLEY_T07+4]
  CMP   dword [EBX+BUF4AREA2_T07+44],EAX
  JNE   @BUF4_NOHIT
  MOV   AL,[PLEY_TRP_T07]
  CMP   byte [EBX+BUF4AREA2_T07+48],AL
  JNE   @BUF4_NOHIT

{ HIT BUFFER 2 }

  INC   [BUF4_HIT2_T07]
  MOV   EAX, dword [EBX+BUF4AREA2_T07+50]
  MOV   dword [PLEE_T07],EAX
  MOV   EAX, dword [EBX+BUF4AREA2_T07+54]
  MOV   dword [PLEE_T07+4],EAX

@BUF4_1:
  MOV   AL,[LEADP_T07]
  MOV   AH,[LEAD_A_T07]
  SHR   AL,1
  SHR   AH,1
  CMP   AL,AH                       { LEAD PAIR OF TRICK 9TH = LEAD PAIR OF TRICK 10TH ? }
  JE    @BUF4_2

  MOV   EAX, dword [PLEE_T07+C_WIN_]
  MOV   EDX, dword [PLEE_T07+C_LOSE_]
  MOV   dword [PLEE_T07+C_WIN_],EDX
  MOV   dword [PLEE_T07+C_LOSE_],EAX

@BUF4_2:
  XOR   EBX,EBX
  JMP   @D1

@BUF4_NOHIT:
  INC   [BUF4_NOHIT_T07]
  CMP   word [EBX+BUF4AREA1_T07],$FFFF
  JE    @BUF4_NOHIT5

{ MOV BUFFER 1 TO BUFFER 2 }

  MOV   AX, word [EBX+BUF4AREA1_T07]
  MOV   word [EBX+BUF4AREA2_T07],AX
  MOV   EAX, dword [EBX+BUF4AREA1_T07+4]
  MOV   dword [EBX+BUF4AREA2_T07+4],EAX
  MOV   EAX, dword [EBX+BUF4AREA1_T07+8]
  MOV   dword [EBX+BUF4AREA2_T07+8],EAX
  MOV   EAX, dword [EBX+BUF4AREA1_T07+12]
  MOV   dword [EBX+BUF4AREA2_T07+12],EAX
  MOV   EAX, dword [EBX+BUF4AREA1_T07+16]
  MOV   dword [EBX+BUF4AREA2_T07+16],EAX
  MOV   EAX, dword [EBX+BUF4AREA1_T07+20]
  MOV   dword [EBX+BUF4AREA2_T07+20],EAX
  MOV   EAX, dword [EBX+BUF4AREA1_T07+24]
  MOV   dword [EBX+BUF4AREA2_T07+24],EAX
  MOV   EAX, dword [EBX+BUF4AREA1_T07+28]
  MOV   dword [EBX+BUF4AREA2_T07+28],EAX
  MOV   EAX, dword [EBX+BUF4AREA1_T07+32]
  MOV   dword [EBX+BUF4AREA2_T07+32],EAX
  MOV   EAX, dword [EBX+BUF4AREA1_T07+36]
  MOV   dword [EBX+BUF4AREA2_T07+36],EAX
  MOV   EAX, dword [EBX+BUF4AREA1_T07+40]
  MOV   dword [EBX+BUF4AREA2_T07+40],EAX
  MOV   EAX, dword [EBX+BUF4AREA1_T07+44]
  MOV   dword [EBX+BUF4AREA2_T07+44],EAX
  MOV   EAX, dword [EBX+BUF4AREA1_T07+48]
  MOV   dword [EBX+BUF4AREA2_T07+48],EAX
  MOV   EAX, dword [EBX+BUF4AREA1_T07+52]
  MOV   dword [EBX+BUF4AREA2_T07+52],EAX
  MOV   AX, word [EBX+BUF4AREA1_T07+56]
  MOV   word [EBX+BUF4AREA2_T07+56],AX

@BUF4_NOHIT5:
  MOV   AL, [LEAD_A_T07]
  MOV   AH, [TSUIT_]
  MOV   word [EBX+BUF4AREA1_T07],AX

  MOV   EAX, dword [RNK_A_T07]
  MOV   dword [EBX+BUF4AREA1_T07+4],EAX
  MOV   EAX, dword [RNK_A_T07+4]
  MOV   dword [EBX+BUF4AREA1_T07+8],EAX
  MOV   EAX, dword [RNK_A_T07+8]
  MOV   dword [EBX+BUF4AREA1_T07+12],EAX
  MOV   EAX, dword [RNK_A_T07+12]
  MOV   dword [EBX+BUF4AREA1_T07+16],EAX
  MOV   EAX, dword [RNK_A_T07+16]
  MOV   dword [EBX+BUF4AREA1_T07+20],EAX
  MOV   EAX, dword [RNK_A_T07+20]
  MOV   dword [EBX+BUF4AREA1_T07+24],EAX
  MOV   EAX, dword [RNK_A_T07+24]
  MOV   dword [EBX+BUF4AREA1_T07+28],EAX
  MOV   EAX, dword [RNK_A_T07+28]
  MOV   dword [EBX+BUF4AREA1_T07+32],EAX
  MOV   EAX, dword [BFKEY_T07]
  MOV   dword [EBX+BUF4AREA1_T07+36],EAX
  MOV   EAX, dword [PLEY_T07]
  MOV   dword [EBX+BUF4AREA1_T07+40],EAX
  MOV   EAX, dword [PLEY_T07+4]
  MOV   dword [EBX+BUF4AREA1_T07+44],EAX
  MOV   AL,[PLEY_TRP_T07]
  MOV   byte [EBX+BUF4AREA1_T07+48],AL
  XOR   EBX,EBX
  JMP   @B5
                                       { /*** 11TH TRICK CACHE ***/ }
@BUF3:
  MOV   [BUF3POINT_T07],EBX               { BUF3POINT: POINTER TO BUFFER }

  CMP   [NEXTTRCACHEOFF_],1
  JE    @BUF3_NOHIT                    { ==============> FOR CACHE DEBUGGING }

  MOV   AL, [LEAD_A_T07]
  MOV   AH, [TSUIT_]
  CMP   word [EBX+BUF3AREA1_T07],AX
  JNE   @BUF3_NEXT

  MOV   EAX, dword [RNK_A_T07]
  CMP   dword [EBX+BUF3AREA1_T07+4],EAX
  JNE   @BUF3_NEXT
  MOV   EAX, dword [RNK_A_T07+4]
  CMP   dword [EBX+BUF3AREA1_T07+8],EAX
  JNE   @BUF3_NEXT
  MOV   EAX, dword [RNK_A_T07+8]
  CMP   dword [EBX+BUF3AREA1_T07+12],EAX
  JNE   @BUF3_NEXT
  MOV   EAX, dword [RNK_A_T07+12]
  CMP   dword [EBX+BUF3AREA1_T07+16],EAX
  JNE   @BUF3_NEXT
  MOV   EAX, dword [RNK_A_T07+16]
  CMP   dword [EBX+BUF3AREA1_T07+20],EAX
  JNE   @BUF3_NEXT
  MOV   EAX, dword [RNK_A_T07+20]
  CMP   dword [EBX+BUF3AREA1_T07+24],EAX
  JNE   @BUF3_NEXT
  MOV   EAX, dword [RNK_A_T07+24]
  CMP   dword [EBX+BUF3AREA1_T07+28],EAX
  JNE   @BUF3_NEXT
  MOV   EAX, dword [RNK_A_T07+28]
  CMP   dword [EBX+BUF3AREA1_T07+32],EAX
  JNE   @BUF3_NEXT
  MOV   EAX, dword [BFKEY_T07]
  CMP   dword [EBX+BUF3AREA1_T07+36],EAX
  JNE   @BUF3_NEXT

{ HIT BUFFER 1 }

  INC   [BUF3_HIT1_T07]
  MOV   EAX, dword [EBX+BUF3AREA1_T07+50]
  MOV   dword [PLEE_T07],EAX
  MOV   EAX, dword [EBX+BUF3AREA1_T07+54]
  MOV   dword [PLEE_T07+4],EAX
  JMP   @BUF3_1

 { TRY 2ND BUFFER }

@BUF3_NEXT:
  MOV   AL, [LEAD_A_T07]
  MOV   AH, [TSUIT_]
  CMP   word [EBX+BUF3AREA2_T07],AX
  JNE   @BUF3_NOHIT

  MOV   EAX, dword [RNK_A_T07]
  CMP   dword [EBX+BUF3AREA2_T07+4],EAX
  JNE   @BUF3_NOHIT
  MOV   EAX, dword [RNK_A_T07+4]
  CMP   dword [EBX+BUF3AREA2_T07+8],EAX
  JNE   @BUF3_NOHIT
  MOV   EAX, dword [RNK_A_T07+8]
  CMP   dword [EBX+BUF3AREA2_T07+12],EAX
  JNE   @BUF3_NOHIT
  MOV   EAX, dword [RNK_A_T07+12]
  CMP   dword [EBX+BUF3AREA2_T07+16],EAX
  JNE   @BUF3_NOHIT
  MOV   EAX, dword [RNK_A_T07+16]
  CMP   dword [EBX+BUF3AREA2_T07+20],EAX
  JNE   @BUF3_NOHIT
  MOV   EAX, dword [RNK_A_T07+20]
  CMP   dword [EBX+BUF3AREA2_T07+24],EAX
  JNE   @BUF3_NOHIT
  MOV   EAX, dword [RNK_A_T07+24]
  CMP   dword [EBX+BUF3AREA2_T07+28],EAX
  JNE   @BUF3_NOHIT
  MOV   EAX, dword [RNK_A_T07+28]
  CMP   dword [EBX+BUF3AREA2_T07+32],EAX
  JNE   @BUF3_NOHIT
  MOV   EAX, dword [BFKEY_T07]
  CMP   dword [EBX+BUF3AREA2_T07+36],EAX
  JNE   @BUF3_NOHIT

{ HIT BUFFER 2 }

  INC   [BUF3_HIT2_T07]
  MOV   EAX, dword [EBX+BUF3AREA2_T07+50]
  MOV   dword [PLEE_T07],EAX
  MOV   EAX, dword [EBX+BUF3AREA2_T07+54]
  MOV   dword [PLEE_T07+4],EAX

@BUF3_1:
  MOV   AL,[LEADP_T07]
  MOV   AH,[LEAD_A_T07]
  SHR   AL,1
  SHR   AH,1
  CMP   AL,AH                       { LEAD PAIR OF TRICK 10TH = LEAD PAIR OF TRICK 11TH ? }
  JE    @BUF3_2

  MOV   EAX, dword [PLEE_T07+C_WIN_]
  MOV   EDX, dword [PLEE_T07+C_LOSE_]
  MOV   dword [PLEE_T07+C_WIN_],EDX
  MOV   dword [PLEE_T07+C_LOSE_],EAX

@BUF3_2:
  XOR   EBX,EBX
  JMP   @D1

@BUF3_NOHIT:
  INC   [BUF3_NOHIT_T07]
  CMP   word [EBX+BUF3AREA1_T07],$FFFF
  JE    @BUF3_NOHIT5

{ MOV BUFFER 1 TO BUFFER 2 }

  MOV   AX, word [EBX+BUF3AREA1_T07]
  MOV   word [EBX+BUF3AREA2_T07],AX
  MOV   EAX, dword [EBX+BUF3AREA1_T07+4]
  MOV   dword [EBX+BUF3AREA2_T07+4],EAX
  MOV   EAX, dword [EBX+BUF3AREA1_T07+8]
  MOV   dword [EBX+BUF3AREA2_T07+8],EAX
  MOV   EAX, dword [EBX+BUF3AREA1_T07+12]
  MOV   dword [EBX+BUF3AREA2_T07+12],EAX
  MOV   EAX, dword [EBX+BUF3AREA1_T07+16]
  MOV   dword [EBX+BUF3AREA2_T07+16],EAX
  MOV   EAX, dword [EBX+BUF3AREA1_T07+20]
  MOV   dword [EBX+BUF3AREA2_T07+20],EAX
  MOV   EAX, dword [EBX+BUF3AREA1_T07+24]
  MOV   dword [EBX+BUF3AREA2_T07+24],EAX
  MOV   EAX, dword [EBX+BUF3AREA1_T07+28]
  MOV   dword [EBX+BUF3AREA2_T07+28],EAX
  MOV   EAX, dword [EBX+BUF3AREA1_T07+32]
  MOV   dword [EBX+BUF3AREA2_T07+32],EAX
  MOV   EAX, dword [EBX+BUF3AREA1_T07+36]
  MOV   dword [EBX+BUF3AREA2_T07+36],EAX
  MOV   EAX, dword [EBX+BUF3AREA1_T07+40]
  MOV   dword [EBX+BUF3AREA2_T07+40],EAX
  MOV   EAX, dword [EBX+BUF3AREA1_T07+44]
  MOV   dword [EBX+BUF3AREA2_T07+44],EAX
  MOV   EAX, dword [EBX+BUF3AREA1_T07+48]
  MOV   dword [EBX+BUF3AREA2_T07+48],EAX
  MOV   EAX, dword [EBX+BUF3AREA1_T07+52]
  MOV   dword [EBX+BUF3AREA2_T07+52],EAX
  MOV   AX, word [EBX+BUF3AREA1_T07+56]
  MOV   word [EBX+BUF3AREA2_T07+56],AX

@BUF3_NOHIT5:
  MOV   AL, [LEAD_A_T07]
  MOV   AH, [TSUIT_]
  MOV   word [EBX+BUF3AREA1_T07],AX

  MOV   EAX, dword [RNK_A_T07]
  MOV   dword [EBX+BUF3AREA1_T07+4],EAX
  MOV   EAX, dword [RNK_A_T07+4]
  MOV   dword [EBX+BUF3AREA1_T07+8],EAX
  MOV   EAX, dword [RNK_A_T07+8]
  MOV   dword [EBX+BUF3AREA1_T07+12],EAX
  MOV   EAX, dword [RNK_A_T07+12]
  MOV   dword [EBX+BUF3AREA1_T07+16],EAX
  MOV   EAX, dword [RNK_A_T07+16]
  MOV   dword [EBX+BUF3AREA1_T07+20],EAX
  MOV   EAX, dword [RNK_A_T07+20]
  MOV   dword [EBX+BUF3AREA1_T07+24],EAX
  MOV   EAX, dword [RNK_A_T07+24]
  MOV   dword [EBX+BUF3AREA1_T07+28],EAX
  MOV   EAX, dword [RNK_A_T07+28]
  MOV   dword [EBX+BUF3AREA1_T07+32],EAX
  MOV   EAX, dword [BFKEY_T07]
  MOV   dword [EBX+BUF3AREA1_T07+36],EAX
  XOR   EBX,EBX
  JMP   @B5
                                       { /*** 12TH TRICK CACHE ***/ }
@BUF2:
  INC   [NBRANCH_T07]                     { NUMBER OF BRANCHES TO BE SEARCHED }
  MOV   [BUF2POINT_T07],EBX               { BUF2POINT: POINTER TO BUFFER }

  CMP   [NEXTTRCACHEOFF_],1
  JE    @BUF2_NOHIT                    { ==============> FOR CACHE DEBUGGING }

  MOV   AL, [LEAD_A_T07]
  MOV   AH, [TSUIT_]
  CMP   word [EBX+BUF2AREA1_T07],AX
  JNE   @BUF2_NEXT

  MOV   EAX, dword [RNK_A_T07]
  CMP   dword [EBX+BUF2AREA1_T07+4],EAX
  JNE   @BUF2_NEXT
  MOV   EAX, dword [RNK_A_T07+4]
  CMP   dword [EBX+BUF2AREA1_T07+8],EAX
  JNE   @BUF2_NEXT
  MOV   EAX, dword [RNK_A_T07+8]
  CMP   dword [EBX+BUF2AREA1_T07+12],EAX
  JNE   @BUF2_NEXT
  MOV   EAX, dword [RNK_A_T07+12]
  CMP   dword [EBX+BUF2AREA1_T07+16],EAX
  JNE   @BUF2_NEXT
  MOV   EAX, dword [RNK_A_T07+16]
  CMP   dword [EBX+BUF2AREA1_T07+20],EAX
  JNE   @BUF2_NEXT
  MOV   EAX, dword [RNK_A_T07+20]
  CMP   dword [EBX+BUF2AREA1_T07+24],EAX
  JNE   @BUF2_NEXT
  MOV   EAX, dword [RNK_A_T07+24]
  CMP   dword [EBX+BUF2AREA1_T07+28],EAX
  JNE   @BUF2_NEXT
  MOV   EAX, dword [RNK_A_T07+28]
  CMP   dword [EBX+BUF2AREA1_T07+32],EAX
  JNE   @BUF2_NEXT
  MOV   EAX, dword [BFKEY_T07]
  CMP   dword [EBX+BUF2AREA1_T07+36],EAX
  JNE   @BUF2_NEXT

{ HIT BUFFER 1 }

  INC   [BUF2_HIT1_T07]
  MOV   EAX, dword [EBX+BUF2AREA1_T07+50]
  MOV   dword [PLEE_T07],EAX
  MOV   EAX, dword [EBX+BUF2AREA1_T07+54]
  MOV   dword [PLEE_T07+4],EAX
  JMP   @BUF2_1

 { TRY 2ND BUFFER }

@BUF2_NEXT:
  MOV   AL, [LEAD_A_T07]
  MOV   AH, [TSUIT_]
  CMP   word [EBX+BUF2AREA2_T07],AX
  JNE   @BUF2_NOHIT

  MOV   EAX, dword [RNK_A_T07]
  CMP   dword [EBX+BUF2AREA2_T07+4],EAX
  JNE   @BUF2_NOHIT
  MOV   EAX, dword [RNK_A_T07+4]
  CMP   dword [EBX+BUF2AREA2_T07+8],EAX
  JNE   @BUF2_NOHIT
  MOV   EAX, dword [RNK_A_T07+8]
  CMP   dword [EBX+BUF2AREA2_T07+12],EAX
  JNE   @BUF2_NOHIT
  MOV   EAX, dword [RNK_A_T07+12]
  CMP   dword [EBX+BUF2AREA2_T07+16],EAX
  JNE   @BUF2_NOHIT
  MOV   EAX, dword [RNK_A_T07+16]
  CMP   dword [EBX+BUF2AREA2_T07+20],EAX
  JNE   @BUF2_NOHIT
  MOV   EAX, dword [RNK_A_T07+20]
  CMP   dword [EBX+BUF2AREA2_T07+24],EAX
  JNE   @BUF2_NOHIT
  MOV   EAX, dword [RNK_A_T07+24]
  CMP   dword [EBX+BUF2AREA2_T07+28],EAX
  JNE   @BUF2_NOHIT
  MOV   EAX, dword [RNK_A_T07+28]
  CMP   dword [EBX+BUF2AREA2_T07+32],EAX
  JNE   @BUF2_NOHIT
  MOV   EAX, dword [BFKEY_T07]
  CMP   dword [EBX+BUF2AREA2_T07+36],EAX
  JNE   @BUF2_NOHIT

{ HIT BUFFER 2 }

  INC   [BUF2_HIT2_T07]
  MOV   EAX, dword [EBX+BUF2AREA2_T07+50]
  MOV   dword [PLEE_T07],EAX
  MOV   EAX, dword [EBX+BUF2AREA2_T07+54]
  MOV   dword [PLEE_T07+4],EAX

@BUF2_1:
  MOV   AL,[LEADP_T07]
  MOV   AH,[LEAD_A_T07]
  SHR   AL,1
  SHR   AH,1
  CMP   AL,AH                       { LEAD PAIR OF TRICK 11TH = LEAD PAIR OF TRICK 12TH ? }
  JE    @BUF2_2

  MOV   EAX, dword [PLEE_T07+C_WIN_]
  MOV   EDX, dword [PLEE_T07+C_LOSE_]
  MOV   dword [PLEE_T07+C_WIN_],EDX
  MOV   dword [PLEE_T07+C_LOSE_],EAX

@BUF2_2:
  XOR   EBX,EBX
  JMP   @D1

@BUF2_NOHIT:
  INC   [BUF2_NOHIT_T07]
  CMP   word [EBX+BUF2AREA1_T07],$FFFF
  JE    @BUF2_NOHIT5

{ MOV BUFFER 1 TO BUFFER 2 }

  MOV   AX, word [EBX+BUF2AREA1_T07]
  MOV   word [EBX+BUF2AREA2_T07],AX
  MOV   EAX, dword [EBX+BUF2AREA1_T07+4]
  MOV   dword [EBX+BUF2AREA2_T07+4],EAX
  MOV   EAX, dword [EBX+BUF2AREA1_T07+8]
  MOV   dword [EBX+BUF2AREA2_T07+8],EAX
  MOV   EAX, dword [EBX+BUF2AREA1_T07+12]
  MOV   dword [EBX+BUF2AREA2_T07+12],EAX
  MOV   EAX, dword [EBX+BUF2AREA1_T07+16]
  MOV   dword [EBX+BUF2AREA2_T07+16],EAX
  MOV   EAX, dword [EBX+BUF2AREA1_T07+20]
  MOV   dword [EBX+BUF2AREA2_T07+20],EAX
  MOV   EAX, dword [EBX+BUF2AREA1_T07+24]
  MOV   dword [EBX+BUF2AREA2_T07+24],EAX
  MOV   EAX, dword [EBX+BUF2AREA1_T07+28]
  MOV   dword [EBX+BUF2AREA2_T07+28],EAX
  MOV   EAX, dword [EBX+BUF2AREA1_T07+32]
  MOV   dword [EBX+BUF2AREA2_T07+32],EAX
  MOV   EAX, dword [EBX+BUF2AREA1_T07+36]
  MOV   dword [EBX+BUF2AREA2_T07+36],EAX
  MOV   EAX, dword [EBX+BUF2AREA1_T07+40]
  MOV   dword [EBX+BUF2AREA2_T07+40],EAX
  MOV   EAX, dword [EBX+BUF2AREA1_T07+44]
  MOV   dword [EBX+BUF2AREA2_T07+44],EAX
  MOV   EAX, dword [EBX+BUF2AREA1_T07+48]
  MOV   dword [EBX+BUF2AREA2_T07+48],EAX
  MOV   EAX, dword [EBX+BUF2AREA1_T07+52]
  MOV   dword [EBX+BUF2AREA2_T07+52],EAX
  MOV   AX, word [EBX+BUF2AREA1_T07+56]
  MOV   word [EBX+BUF2AREA2_T07+56],AX

@BUF2_NOHIT5:
  MOV   AL, [LEAD_A_T07]
  MOV   AH, [TSUIT_]
  MOV   word [EBX+BUF2AREA1_T07],AX

  MOV   EAX, dword [RNK_A_T07]
  MOV   dword [EBX+BUF2AREA1_T07+4],EAX
  MOV   EAX, dword [RNK_A_T07+4]
  MOV   dword [EBX+BUF2AREA1_T07+8],EAX
  MOV   EAX, dword [RNK_A_T07+8]
  MOV   dword [EBX+BUF2AREA1_T07+12],EAX
  MOV   EAX, dword [RNK_A_T07+12]
  MOV   dword [EBX+BUF2AREA1_T07+16],EAX
  MOV   EAX, dword [RNK_A_T07+16]
  MOV   dword [EBX+BUF2AREA1_T07+20],EAX
  MOV   EAX, dword [RNK_A_T07+20]
  MOV   dword [EBX+BUF2AREA1_T07+24],EAX
  MOV   EAX, dword [RNK_A_T07+24]
  MOV   dword [EBX+BUF2AREA1_T07+28],EAX
  MOV   EAX, dword [RNK_A_T07+28]
  MOV   dword [EBX+BUF2AREA1_T07+32],EAX
  MOV   EAX, dword [BFKEY_T07]
  MOV   dword [EBX+BUF2AREA1_T07+36],EAX
  XOR   EBX,EBX
  JMP   @B5

@B5:
{======== 13TH TRICK WINNER SETTING ======================================== }

  CMP   [TRK_T07],1                    { TRK=1 ? }
  JNE   @B5_2

 {         SET WINE, WIN0E, WINTE, WINEE }
 {             LOSEE, LOSE0E, LOSETE, LOSEEE FOR LAST 1 TRICK }

  CALL  @TRK13
  JMP   @D1

@B5_2:
{======== 12TH TRICK WINNER SETTING ======================================== }

  CMP   [TRK_T07],2                    { TRK=2? }
  JNE   @B6
  CMP   [ISERCH_T07],2                 { ISERCH >= 2 ? }
  JL    @B6
  CMP   dword [BFTYPE_T07],0           { BFTYPE[0..3]=0? }
  JE    @B5_4
  CMP   dword [BFKEY_T07],0            { BFKEY[0..3]=0? }
  JNE   @B6

 {         SET WINE, WIN0E, WINTE, WINEE }
 {             LOSEE, LOSE0E, LOSETE, LOSEEE FOR LAST 2 TRICKS }

@B5_4:
  CALL  @TRK1213

  MOV   EBX,[BUF2POINT_T07]            { BUF2POINT: POINTER TO BUFFER }
  MOV   EAX, dword [PLEE_T07]
  MOV   dword [EBX+BUF2AREA1_T07+50],EAX
  MOV   EAX, dword [PLEE_T07+4]
  MOV   dword [EBX+BUF2AREA1_T07+54],EAX
  XOR   EBX,EBX

  MOV   AL,[LEADP_T07]
  MOV   AH,[LEAD_A_T07]
  SHR   AL,1
  SHR   AH,1
  CMP   AL,AH                       { LEAD PAIR OF TRICK 11TH = LEAD PAIR OF TRICK 12TH ? }
  JE    @B5_1

  MOV   EAX, dword [PLEE_T07+C_WIN_]
  MOV   EDX, dword [PLEE_T07+C_LOSE_]
  MOV   dword [PLEE_T07+C_WIN_],EDX
  MOV   dword [PLEE_T07+C_LOSE_],EAX

@B5_1:
  JMP   @D1

{=========================================================================== }

{ ************ SEARCH NEXT TRICK RECURSIVELY ******************************* }

@B6:
  CLD

  XOR   EAX,EAX
  MOV   AH,[ISERCH_T07]
  DEC   AH                     { 256 BYTE }
  ADD   EAX, offset SAVE_T07
  MOV   EDI,EAX                { EDI: POINTER TO SAVE AREA ISERCH. }
                               { SAVE HAND TABLE }
  MOV   EAX, dword [NTP_T07]
  MOV   dword [EDI],EAX
  MOV   EAX, dword [NSUITP_T07]
  MOV   dword [EDI+$4],EAX
  MOV   EAX, dword [NSUITP_T07+4]
  MOV   dword [EDI+$8],EAX
  MOV   EAX, dword [NSUITP_T07+8]
  MOV   dword [EDI+$C],EAX
  MOV   EAX, dword [NSUITP_T07+12]
  MOV   dword [EDI+$10],EAX

  MOV   AL,[TRK_T07]
  MOV   [EDI+$34],AL
  MOV   AL,[LEADP_T07]
  MOV   [EDI+$35],AL
  MOV   AL,[NTURN_T07]
  MOV   [EDI+$37],AL
  MOV   EAX, dword [PSUIT_T07]
  MOV   dword [EDI+$38],EAX
  MOV   EAX, dword [PRNK_T07]
  MOV   dword [EDI+$3C],EAX
  MOV   AL,[TCHECK_T07]
  MOV   [EDI+$40],AL
  MOV   AL,[PTURN_T07]
  MOV   [EDI+$41],AL
  MOV   AL,[DBLDMY2_T07]
  MOV   [EDI+$42],AL
  MOV   AL,[DBLDMY3_T07]
  MOV   [EDI+$43],AL
  MOV   AL,[TDBLDMY2_T07]
  MOV   [EDI+$44],AL
  MOV   AL,[TDBLDMY3_T07]
  MOV   [EDI+$45],AL
  MOV   AL,[HFLAG3_T07]
  MOV   [EDI+$46],AL
                                    { SAVE PLE-TABLE. }
  MOV   EAX, dword [PLEA_T07]
  MOV   dword [EDI+$50],EAX
  MOV   EAX, dword [PLEA_T07+4]
  MOV   dword [EDI+$54],EAX
  MOV   EAX, dword [PLEA_T07+8]
  MOV   dword [EDI+$58],EAX
  MOV   EAX, dword [PLEA_T07+12]
  MOV   dword [EDI+$5C],EAX

  MOV   EAX, dword [PLEB_T07]
  MOV   dword [EDI+$60],EAX
  MOV   EAX, dword [PLEB_T07+4]
  MOV   dword [EDI+$64],EAX
  MOV   EAX, dword [PLEB_T07+8]
  MOV   dword [EDI+$68],EAX
  MOV   EAX, dword [PLEB_T07+12]
  MOV   dword [EDI+$6C],EAX

  MOV   EAX, dword [PLEC_T07]
  MOV   dword [EDI+$70],EAX
  MOV   EAX, dword [PLEC_T07+4]
  MOV   dword [EDI+$74],EAX
  MOV   EAX, dword [PLEC_T07+8]
  MOV   dword [EDI+$78],EAX
  MOV   EAX, dword [PLEC_T07+12]
  MOV   dword [EDI+$7C],EAX

  MOV   EAX, dword [PLED_T07]
  MOV   dword [EDI+$80],EAX
  MOV   EAX, dword [PLED_T07+4]
  MOV   dword [EDI+$84],EAX
  MOV   EAX, dword [PLED_T07+8]
  MOV   dword [EDI+$88],EAX
  MOV   EAX, dword [PLED_T07+12]
  MOV   dword [EDI+$8C],EAX

  MOV   EAX, dword [PLEE_T07]
  MOV   dword [EDI+$90],EAX
  MOV   EAX, dword [PLEE_T07+4]
  MOV   dword [EDI+$94],EAX
  MOV   EAX, dword [PLEE_T07+8]
  MOV   dword [EDI+$98],EAX
  MOV   EAX, dword [PLEE_T07+12]
  MOV   dword [EDI+$9C],EAX
                                    { SAVE PLEZ-TABLE. }
  MOV   EAX, dword [PLEZ_T07]
  MOV   dword [EDI+$A0],EAX
  MOV   EAX, dword [PLEZ_T07+4]
  MOV   dword [EDI+$A4],EAX
  MOV   AL,[PLEZ_TRP_T07]
  MOV   byte [EDI+$A8],AL
                                    { SAVE RNKP TO $14-$33 }
  ADD   EDI,$14
  MOV   ESI, offset RNKP_T07
  MOV   ECX,8
  REP   MOVSD

{ *** SET PLEZ FOR EDAGARI AT 1ST PLAYER OF NEXT TRICK *** }

  MOV   EAX, dword [PLEY_T07]
  MOV   dword [PLEZ_T07],EAX
  MOV   EAX, dword [PLEY_T07+4]
  MOV   dword [PLEZ_T07+4],EAX
  MOV   AL,[PLEY_TRP_T07]
  MOV   [PLEZ_TRP_T07],AL

{ *** END OF SETTING PLEZ *** }

{ ** SET HAND TABLE IN NEXT TRICK. ** }

@B8:
  MOV   EAX, dword [NT_A_T07]          { NTP(4)      <- NT_A(4) }
  MOV   dword [NTP_T07],EAX
  MOV   EAX, dword [NSUIT_A_T07]       { NSUITP(4,4) <- NSUIT_A(4,4) }
  MOV   dword [NSUITP_T07],EAX
  MOV   EAX, dword [NSUIT_A_T07+4]
  MOV   dword [NSUITP_T07+4],EAX
  MOV   EAX, dword [NSUIT_A_T07+8]
  MOV   dword [NSUITP_T07+8],EAX
  MOV   EAX, dword [NSUIT_A_T07+12]
  MOV   dword [NSUITP_T07+12],EAX

  MOV   ESI, offset RNK_A_T07          { RNKP(4,4)   <- RNK_A(4,4) }
  MOV   EDI, offset RNKP_T07
  MOV   ECX,8
  REP   MOVSD
  XOR   ESI,ESI
  XOR   EDI,EDI

  DEC   [TRK_T07]                      { TRK=TRK-1 }
  MOV   [NTURN_T07],0                  { NTURN=0 }
  MOV   AL,[LEAD_A_T07]
  MOV   [LEADP_T07],AL                 { LEADP=LEAD }
  INC   [ISERCH_T07]                   { ISERCH=ISERCH+1 }

  CALL  asm_CARDPLAY                { CALL CARDPLAY RECURSIVELY. ********** }

  DEC   [ISERCH_T07]                   { ISERCH=ISERCH-1 }


{ ***** SAVE RESULT TO CACHE BUFFER **************************************** }

  CMP   [ISERCH_T07],2                 { ISERCH >= 2 ? }
  JL    @B9
  MOV   AL,[SRCHBOTM_]
  CMP   [TRKSTART_],AL              { LAST N-TRICK ? }
  JLE   @B8_1

  CMP   [ISERCH_T07],2
  JE    @B8_7
  CMP   [ISERCH_T07],3
  JE    @B8_6
  CMP   [ISERCH_T07],4
  JE    @B8_5
  JMP   @B8_4

@B8_1:
  CMP   [TRK_T07],1                    { TRK=1 (ORIGINAL TRK=2) ? }
  JE    @B8_2
  CMP   [TRK_T07],2                    { TRK=2 (ORIGINAL TRK=3) ? }
  JE    @B8_3
  CMP   [TRK_T07],3                    { TRK=3 (ORIGINAL TRK=4) ? }
  JE    @B8_4
  CMP   [TRK_T07],4                    { TRK=4 (ORIGINAL TRK=5) ? }
  JE    @B8_5
  CMP   [TRK_T07],5                    { TRK=5 (ORIGINAL TRK=6) ? }
  JE    @B8_6
  CMP   [TRK_T07],6                    { TRK=6 (ORIGINAL TRK=7) ? }
  JE    @B8_7
  JMP   @B9

@B8_2:
  MOV   EBX,[BUF2POINT_T07]            { BUF2POINT: POINTER TO BUFFER }
  MOV   EAX, dword [PLEA_T07]
  MOV   dword [EBX+BUF2AREA1_T07+50],EAX
  MOV   EAX, dword [PLEA_T07+4]
  MOV   dword [EBX+BUF2AREA1_T07+54],EAX
  XOR   EBX,EBX
  JMP   @B9

@B8_3:
  MOV   EBX,[BUF3POINT_T07]            { BUF3POINT: POINTER TO BUFFER }
  MOV   EAX, dword [PLEA_T07]
  MOV   dword [EBX+BUF3AREA1_T07+50],EAX
  MOV   EAX, dword [PLEA_T07+4]
  MOV   dword [EBX+BUF3AREA1_T07+54],EAX
  XOR   EBX,EBX
  JMP   @B9

@B8_4:
  MOV   EBX,[BUF4POINT_T07]            { BUF4POINT: POINTER TO BUFFER }
  MOV   EAX, dword [PLEA_T07]
  MOV   dword [EBX+BUF4AREA1_T07+50],EAX
  MOV   EAX, dword [PLEA_T07+4]
  MOV   dword [EBX+BUF4AREA1_T07+54],EAX
  XOR   EBX,EBX
  JMP   @B9

@B8_5:
  MOV   EBX,[BUF5POINT_T07]            { BUF5POINT: POINTER TO BUFFER }
  MOV   EAX, dword [PLEA_T07]
  MOV   dword [EBX+BUF5AREA1_T07+50],EAX
  MOV   EAX, dword [PLEA_T07+4]
  MOV   dword [EBX+BUF5AREA1_T07+54],EAX
  XOR   EBX,EBX
  JMP   @B9

@B8_6:
  MOV   EBX,[BUF6POINT_T07]            { BUF6POINT: POINTER TO BUFFER }
  MOV   EAX, dword [PLEA_T07]
  MOV   dword [EBX+BUF6AREA1_T07+50],EAX
  MOV   EAX, dword [PLEA_T07+4]
  MOV   dword [EBX+BUF6AREA1_T07+54],EAX
  XOR   EBX,EBX
  JMP   @B9

@B8_7:
  MOV   EBX,[BUF7POINT_T07]            { BUF7POINT: POINTER TO BUFFER }
  MOV   EAX, dword [PLEA_T07]
  MOV   dword [EBX+BUF7AREA1_T07+50],EAX
  MOV   EAX, dword [PLEA_T07+4]
  MOV   dword [EBX+BUF7AREA1_T07+54],EAX
  XOR   EBX,EBX
  JMP   @B9

{ ***** RECOVER DATA FROM STACK ********************************************* }

@B9:
  XOR   EAX,EAX
  MOV   AH,[ISERCH_T07]
  DEC   AH
  ADD   EAX, offset SAVE_T07
  MOV   ESI,EAX                     { ESI: POINTER TO SAVE AREA ISERCH. }

  MOV   AL, byte [ESI+$35]
  MOV   AH,[LEADP_T07]
  SHR   AL,1
  SHR   AH,1
  CMP   AL,AH                       { CURRENT LEADP-PAIR = LEADP-PAIR IN }
  JE    @C1                         {              SAVE AREA ISERCH ? }

  MOV   EAX, dword [PLEA_T07+4]        { WINF=LOSEA     WIN0F=LOSE0A }
  MOV   dword [PLEF_T07],EAX           { WINTF=LOSETA   WINEF=LOSEEA }
  MOV   EAX, dword [PLEA_T07]          { LOSEF=WINA     LOSE0F=WIN0A }
  MOV   dword [PLEF_T07+4],EAX         { LOSETF=WINTA   LOSEEF=WINEA }
  JMP   @C2

@C1:
  MOV   EAX, dword [PLEA_T07]          { WINF=WINA      WIN0F=WIN0A }
  MOV   dword [PLEF_T07],EAX           { WINTF=WINTA    WINEF=WINEA }
  MOV   EAX, dword [PLEA_T07+4]        { LOSEF=LOSEA    LOSE0F=LOSE0A }
  MOV   dword [PLEF_T07+4],EAX         { LOSETF=LOSETA  LOSEEF=LOSEEA }

@C2:
  MOV   AL, byte [PLEA_T07+C_SBLK_]    { SBLKF=SBLKA }
  MOV   [SBLKF_T07],AL

  CMP   [ISERCH_T07],1                 { / SET BIT 2-3 OF TFLG / }
  JNE   @C3
  MOV   [TFLGF_T07],0                  { TFLGF=0 }
  XOR   BX,BX
  MOV   BL,[ESI+$35]                { LEADP OF TRICK N }
  SHL   BX,2
  ADD   BL,[ESI+$37]                { NTURN OF TRICK N }
  MOV   AL, byte [EBX+SIDE_]        { AL: SIDE NO. OF NTURN. }
  MOV   AH,[LEADP_T07]                 { LEAD SIDE OF CURRENT TRICK (N+1) }
  SHR   AL,1
  SHR   AH,1
  CMP   AL,AH                       { NTURN PAIR WINS THE TRICK N AND }
  JNE   @C3                         { THEN LEAD TRUMP ? }

  CMP   byte [PLEA_T07+C_TFLG_],0      { TFLGA=0 ? }
  JE    @C3                         { TFLGF=0 IF TFLGA=0 }

@C2_2:
  CMP   byte [PLEA_T07+C_WLFLG_],1     { WLFLGEA=1 ? }
  JE    @C2_4
  MOV   [TFLGF_T07],1                  { TFLGF=1 IF WLFLGEA=0 }
  JMP   @C3

@C2_4:
  MOV   [TFLGF_T07],3                  { TFLGF=3 IF WLFLGEA=1 }


@C3:
  CLD
                                    { RECOVER HAND TABLE. }
  MOV   EAX, dword [ESI]
  MOV   dword [NTP_T07],EAX
  MOV   EAX, dword [ESI+$4]
  MOV   dword [NSUITP_T07],EAX
  MOV   EAX, dword [ESI+$8]
  MOV   dword [NSUITP_T07+4],EAX
  MOV   EAX, dword [ESI+$C]
  MOV   dword [NSUITP_T07+8],EAX
  MOV   EAX, dword [ESI+$10]
  MOV   dword [NSUITP_T07+12],EAX

  MOV   AL, byte [ESI+$34]
  MOV   [TRK_T07],AL
  MOV   AL, byte [ESI+$35]
  MOV   [LEADP_T07],AL
  MOV   AL, byte [ESI+$37]
  MOV   [NTURN_T07],AL
  MOV   EAX, dword [ESI+$38]
  MOV   dword [PSUIT_T07],EAX
  MOV   EAX, dword [ESI+$3C]
  MOV   dword [PRNK_T07],EAX
  MOV   AL, byte [ESI+$40]
  MOV   [TCHECK_T07],AL
  MOV   AL, byte [ESI+$41]
  MOV   [PTURN_T07],AL
  MOV   AL, byte [ESI+$42]
  MOV   [DBLDMY2_T07],AL
  MOV   AL, byte [ESI+$43]
  MOV   [DBLDMY3_T07],AL
  MOV   AL, byte [ESI+$44]
  MOV   [TDBLDMY2_T07],AL
  MOV   AL, byte [ESI+$45]
  MOV   [TDBLDMY3_T07],AL
  MOV   AL, byte [ESI+$46]
  MOV   [HFLAG3_T07],AL
                                    { RECOVER PLE-TABLE. }
  MOV   EAX, dword [ESI+$50]
  MOV   dword [PLEA_T07],EAX
  MOV   EAX, dword [ESI+$54]
  MOV   dword [PLEA_T07+4],EAX
  MOV   EAX, dword [ESI+$58]
  MOV   dword [PLEA_T07+8],EAX
  MOV   EAX, dword [ESI+$5C]
  MOV   dword [PLEA_T07+12],EAX

  MOV   EAX, dword [ESI+$60]
  MOV   dword [PLEB_T07],EAX
  MOV   EAX, dword [ESI+$64]
  MOV   dword [PLEB_T07+4],EAX
  MOV   EAX, dword [ESI+$68]
  MOV   dword [PLEB_T07+8],EAX
  MOV   EAX, dword [ESI+$6C]
  MOV   dword [PLEB_T07+12],EAX

  MOV   EAX, dword [ESI+$70]
  MOV   dword [PLEC_T07],EAX
  MOV   EAX, dword [ESI+$74]
  MOV   dword [PLEC_T07+4],EAX
  MOV   EAX, dword [ESI+$78]
  MOV   dword [PLEC_T07+8],EAX
  MOV   EAX, dword [ESI+$7C]
  MOV   dword [PLEC_T07+12],EAX

  MOV   EAX, dword [ESI+$80]
  MOV   dword [PLED_T07],EAX
  MOV   EAX, dword [ESI+$84]
  MOV   dword [PLED_T07+4],EAX
  MOV   EAX, dword [ESI+$88]
  MOV   dword [PLED_T07+8],EAX
  MOV   EAX, dword [ESI+$8C]
  MOV   dword [PLED_T07+12],EAX

  MOV   EAX, dword [ESI+$90]
  MOV   dword [PLEE_T07],EAX
  MOV   EAX, dword [ESI+$94]
  MOV   dword [PLEE_T07+4],EAX
  MOV   EAX, dword [ESI+$98]
  MOV   dword [PLEE_T07+8],EAX
  MOV   EAX, dword [ESI+$9C]
  MOV   dword [PLEE_T07+12],EAX
                                    { RECOVER PLEZ-TABLE. }
  MOV   EAX, dword [ESI+$A0]
  MOV   dword [PLEZ_T07],EAX
  MOV   EAX, dword [ESI+$A4]
  MOV   dword [PLEZ_T07+4],EAX
  MOV   AL, byte [ESI+$A8]
  MOV   [PLEZ_TRP_T07],AL
                                    { RECOVER RNKP FROM $14-$33 }
  ADD   ESI,$14
  MOV   EDI, offset RNKP_T07
  MOV   ECX,8
  REP   MOVSD
  XOR   ESI,ESI
  XOR   EDI,EDI

  MOV   EAX, dword [PLEF_T07]          { WINE=WINF      WIN0E=WIN0F }
  MOV   dword [PLEE_T07+C_WIN_],EAX    { WINTE=WINTF    WINEE=WINEF }
  MOV   EAX, dword [PLEF_T07+4]        { LOSEE=LOSEF    LOSE0E=LOSE0F }
  MOV   dword [PLEE_T07+C_LOSE_],EAX   { LOSETE=LOSETF  LOSEEE=LOSEEF }
  CMP   [ISERCH_T07],1
  JNE   @D1
  MOV   AL,[TFLGF_T07]
  SHL   AL,2
  ADD   byte [PLEE_T07+C_TFLG_],AL     { TFLGE=TFLGE+4*TFLGF }

  MOV   AL,[SBLKF_T07]
  TEST  AL,$10
  JZ    @D1
  OR    byte [PLEE_T07+C_SBLK_],$10    { SBLKE=SBLKE+SBLKF(BIT 4-5) }

 {         ***** ADJUST WL-TABLE E  DEPENDING ON WINNING SIDE ***** }

@D1:
  MOV   AL, byte [PLEE_T07+C_WLFLG_]   { AL: WLFLGE }
  MOV   AH,1
  SUB   AH,AL                       { AH: 1-WLFLGE }
  ADD   byte [PLEE_T07+C_WIN_],AL      { WINE=WINE+WLFLGE }
  ADD   byte [PLEE_T07+C_LOSE_],AH     { LOSEE=LOSEE+1-WLFLGE }
  ADD   byte [PLEE_T07+C_WIN0_],AL     { WIN0E=WIN0E+WLFLGE }
  ADD   byte [PLEE_T07+C_LOSE0_],AH    { LOSE0E=LOSE0E+1-WLFLGE }

  XOR   CX,CX                       { CL: WRF        CH: LRF }
  XOR   BX,BX
  MOV   BL,[LEADP_T07]
  MOV   DL, byte [EBX+PSUIT_T07]
  CMP   DL,[TSUIT_]                 { TRUMP LEAD ? }
  JE    @D1_5
 {                                   /NOT A TRUMP LEAD / }
  CMP   AL,1                        { WLFLGE=1 ? }
  JE    @D1_4
  MOV   CH, byte [PLEE_T07+C_TRUFF_]   { LRF=TRUFFE }
  JMP   @D1_6

@D1_4:
  MOV   CL, byte [PLEE_T07+C_TRUFF_]   { WRF=TRUFFE }
  JMP   @D1_6
 {                                   /TRUMP LEAD/ }
@D1_5:
  MOV   CL,AL                       { WRF=WLFLGE }
  MOV   CH,AH                       { LRF=1-WLFLGE }

@D1_6:
  ADD   byte [PLEE_T07+C_WINT_],CL     { WINTE=WINTE+WRF }
  ADD   byte [PLEE_T07+C_LOSET_],CH    { LOSETE=LOSETE+LRF }

 {         ***** CHECK FINESS AND DOUBLE FINESS PATTERN ***** }

@D2:
  CMP   [NTURN_T07],0                  { NTURN=0 ? }
  JNE   @D4
  XOR   BX,BX
  MOV   BL,[LEADP_T07]
  MOV   AL, byte [EBX+PSUIT_T07]
  CMP   AL,[TSUIT_]                 { TRUMP LEAD ? }
  JE    @D4
  MOV   AL,[LEADP_T07]
  CMP   AL,[DECLS_]                 { 1ST PLAYER IS DECLARE SIDE ? }
  JE    @D2_2
  CMP   AL,[DUMMY_]
  JE    @D2_2
  JMP   @D4

@D2_2:
  XOR   BX,BX
  MOV   BL,[LEADP_T07]
  MOV   AL, byte [EBX+PSUIT_T07]
  MOV   CL, byte [EBX+PRNK_T07]
  XOR   BX,1
  CMP   AL, byte [EBX+PSUIT_T07]
  JNE   @D4
  CMP   CL, byte [EBX+PRNK_T07]
  JL    @D2_3
  MOV   CL, byte [EBX+PRNK_T07]        {*** CL: HIGHER PLAY RANK OF DECLARE SIDE }

@D2_3:
  XOR   DI,DI                       {*** DI: 0=FOUR PLAYERS PLAY THE SAME SUIT  }
  MOV   AH,[TSUIT_]                 {        1=ONE OF DEFENDER SHOW OUT         }
  XOR   BX,2                        {        OTHER CASE INCLUDING RUFF ===> D4  }
  CMP   AL, byte [EBX+PSUIT_T07]
  JE    @D2_3_2
  CMP   AH, byte [EBX+PSUIT_T07]       { RUFF BY DEFENDER ? }
  JE    @D4
  INC   DI
  MOV   CH,13
  JMP   @D2_3_4

@D2_3_2:
  MOV   CH, byte [EBX+PRNK_T07]

@D2_3_4:
  XOR   BX,1
  CMP   AL, byte [EBX+PSUIT_T07]
  JE    @D2_3_6
  CMP   AH, byte [EBX+PSUIT_T07]       { RUFF BY DEFENDER ? }
  JE    @D4
  INC   DI
  CMP   DI,2                        { BOTH DEFENDER SHOW OUT? }
  JE    @D4
  JMP   @D2_4

@D2_3_6:
  CMP   CH, byte [EBX+PRNK_T07]
  JL    @D2_4
  MOV   CH, byte [EBX+PRNK_T07]        {*** CH: HIGHER PLAY RANK OF DEFENDER SIDE }

                                    {***** CHECK FINESS PATTERN OR KING DROP ***** }
@D2_4:
  CMP   DI,0                        { FOUR PLAYERS PLAY THE SAME SUIT ? }
  JNE   @D2_8
  CMP   [ISERCH_T07],1                 { ISERCH = 1 ? }
  JE    @D2_4_1
  MOV   AL,[SRCHBOTM_]
  CMP   [TRKSTART_],AL              { NOT LAST N-TRICK ? }
  JLE   @D2_8

@D2_4_1:
  CMP   CL,CH                       { DECLARER WON ? }
  JG    @D2_8
  MOV   BL,[LEADP_T07]
  MOV   BL, byte [EBX+PSUIT_T07]
  CMP   byte [EBX+BFTYPE_T07],0        { BOTH FINESS SUIT AND BFKEY=1 ? }
  JE    @D2_4_2
  CMP   byte [EBX+BFKEY_T07],1
  JE    @D2_8

@D2_4_2:
  SHL   BX,2
  ADD   BL,[LEADP_T07]
  XOR   BX,2
  MOV   DL, byte [EBX+NSUITP_T07]
  XOR   BX,1
  ADD   DL, byte [EBX+NSUITP_T07]      { DL: DEFENDER'S COMBINED LENGTH }
  SHL   BX,1
  MOV   AX, word [EBX+RNKP_T07]
  XOR   BX,2
  OR    AX, word [EBX+RNKP_T07]        { AX: DEFENDER'S COMBINED HANDS }
  MOV   BL,CL
  SHL   BX,1
  AND   AX, word [EBX+MASK2_]
  CMP   AX,0                        { DEFENDER HAS HIGHER CARD ? }
  JE    @D2_4_3
  TEST  AX,1                        { NO ACE ? }
  JZ    @D2_5
  CMP   AX,5                        { EXCEPTIONAL CASE: DECLARER HAS KJ AND J WON }
  JE    @D2_5
  CMP   AX,9                        { EXCEPTIONAL CASE: DECLARER HAS KQ10 AND 10 WON }
  JE    @D2_5

@D2_4_3:
  CMP   CH,1                        { DEFENDER PLAY K ? }
  JNE   @D2_4_5
  XOR   BX,BX
  MOV   BL,[LEADP_T07]
  SHL   BX,2
  MOV   BL, byte [EBX+SIDE_+1]
  CMP   byte [EBX+PRNK_T07],1          { 2ND HAND PLAYS K ? }
  JNE   @D2_4_4
  CMP   DL,2                        { DEFENDER'S TOTAL>2 ? }
  JLE   @D2_4_4
  MOV   BL,[LEADP_T07]
  SHL   BX,2
  MOV   AL, byte [EBX+SIDE_+2]
  MOV   BL,[LEADP_T07]
  MOV   BL, byte [EBX+PSUIT_T07]
  SHL   BX,2
  ADD   BL,AL
  SHL   BX,1
  MOV   AX, word [EBX+RNKP_T07]
  TEST  AX,1                        { 3RD HAND HAS A ? }
  JZ    @D2_4_4
  TEST  AX,4
  JNZ   @D2_5                       { 3RD HAND HAS AQ ? }
  XOR   BX,2
  OR    AX, word [EBX+RNKP_T07]        { AX: DECLARER'S COMBINED HANDS }
  AND   AX,$F
  CMP   AX,$D                       { AQJ IN COMBINED HANDS ? }
  JE    @D2_5

                                    { / DEFENDER PLAY K BUT NOT FINESS CASE / }
@D2_4_4:                            { ** CHECK KING DROP CASE ** }
  MOV   AL,[SRCHBOTM_]
  CMP   [TRKSTART_],AL              { NOT LAST N-TRICK ? }
  JLE   @D2_7
  CMP   DL,2                        { DEFENDER'S TOTAL>2 ? }
  JLE   @D2_7

  MOV   BL,[LEADP_T07]
  MOV   BL, byte [EBX+PSUIT_T07]
  SHL   BX,2
  ADD   BL,[LEADP_T07]
  XOR   BX,2
  SHL   BX,1
  CMP   word [EBX+RNKP_T07],2          { KING SINGLETON ? }
  JE    @D2_4_4B
  XOR   BX,2
  CMP   word [EBX+RNKP_T07],2          { KING SINGLETON ? }
  JNE   @D2_7

@D2_4_4B:
  XOR   BX,4
  MOV   AX, word [EBX+RNKP_T07]
  XOR   BX,2
  OR    AX, word [EBX+RNKP_T07]
  AND   AX,$F
  CMP   AX,$D                       { DECLARER HAS AQJ ? }
  JE    @D2_4_4D
  CMP   AX,5                        { DECLARER HAS AQ  ? }
  JNE   @D2_7
  CMP   word [EBX+RNKP_T07],4          { Q SINGLETON ? }
  JE    @D2_7
  XOR   BX,2
  CMP   word [EBX+RNKP_T07],4          { Q SINGLETON ? }
  JE    @D2_7

@D2_4_4D:
  MOV   AL, byte [PLEE_T07+C_WINE_]
  MOV   AH,AL
  SHR   AH,2
  AND   AH,3                        { AH: WINE(BIT 2-3) }
  INC   AH
  CMP   AH,3
  JG    @D2_7
  SHL   AH,2
  AND   AL,$F3                      { UPDATE WINE(BIT 2-3) }
  OR    AL,AH
  MOV   byte [PLEE_T07+C_WINE_],AL
  JMP   @D2_7
                                    { ** END OF CHECK KING DROP CASE ** }

@D2_4_5:
  CMP   CH,2                        { DEFENDER PLAY Q ? }
  JNE   @D2_4_6
  XOR   BX,BX
  MOV   BL,[LEADP_T07]
  SHL   BX,2
  MOV   BL, byte [EBX+SIDE_+1]
  CMP   byte [EBX+PRNK_T07],2          { 2ND HAND PLAYS Q ? }
  JNE   @D2_7
  CMP   DL,4                        { DEFENDER'S TOTAL>4 ? }
  JLE   @D2_7
  MOV   BL,[LEADP_T07]
  SHL   BX,2
  MOV   AL, byte [EBX+SIDE_+2]
  MOV   BL,[LEADP_T07]
  MOV   BL, byte [EBX+PSUIT_T07]
  SHL   BX,2
  ADD   BL,AL
  SHL   BX,1
  MOV   AX, word [EBX+RNKP_T07]
  TEST  AX,3                        { 3RD HAND HAS A, K, OR AK ? }
  JZ    @D2_7
  TEST  AX,8
  JNZ   @D2_5                       { 3RD HAND HAS AKJ, AJ OR KJ ? }
  XOR   BX,2
  OR    AX, word [EBX+RNKP_T07]        { AX: DECLARER'S COMBINED HANDS }
  AND   AX,$1F
  CMP   AX,$1B                      { AKJ10.. IN COMBINED HANDS ? }
  JE    @D2_5
  CMP   AX,$1A                      { KJ10.. IN COMBINED HANDS ? }
  JE    @D2_5
  CMP   AX,$19                      { AJ10.. IN COMBINED HANDS ? }
  JE    @D2_5
  JMP   @D2_7

@D2_4_6:
  CMP   CH,3                        { DEFENDER PLAY J ? }
  JNE   @D2_7
  XOR   BX,BX
  MOV   BL,[LEADP_T07]
  SHL   BX,2
  MOV   BL, byte [EBX+SIDE_+1]
  CMP   byte [EBX+PRNK_T07],3          { 2ND HAND PLAYS J ? }
  JNE   @D2_7
  CMP   DL,4                        { DEFENDER'S TOTAL>4 ? }
  JLE   @D2_7
  MOV   BL,[LEADP_T07]
  SHL   BX,2
  MOV   AL, byte [EBX+SIDE_+2]
  MOV   BL,[LEADP_T07]
  MOV   BL, byte [EBX+PSUIT_T07]
  SHL   BX,2
  ADD   BL,AL
  SHL   BX,1
  MOV   AX, word [EBX+RNKP_T07]
  TEST  AX,7                        { 3RD HAND HAS AT LEAST ONE OF AKQ ? }
  JZ    @D2_7
  TEST  AX,$10
  JNZ   @D2_5                       { 3RD HAND HAS 10 AND ONE OF AKQ ? }
  XOR   BX,2
  OR    AX, word [EBX+RNKP_T07]        { AX: DECLARER'S COMBINED HANDS }
  AND   AX,$3F
  CMP   AX,$35                      { AQ109.. IN COMBINED HANDS ? }
  JE    @D2_5
  CMP   AX,$36                      { KQ109.. IN COMBINED HANDS ? }
  JE    @D2_5
  CMP   AX,$33                      { AK109.. IN COMBINED HANDS ? }
  JE    @D2_5
  JMP   @D2_7

@D2_5:                              { WON BY FINESS }
  CMP   [ISERCH_T07],2                 { ISERCH > 2 ? }
  JG    @D2_6
  JE    @D2_5_2
  MOV   AL, byte [PLEE_T07+C_SBLK_]
  OR    AL,4                        { SET 1 TO SBLK(BIT 2-3) IF ISERCH=1 }
  MOV   byte [PLEE_T07+C_SBLK_],AL

  CMP   [FINRETRY_],1               { SECOND SIMULATION TRY ? }
  JNE   @D2_8
  CMP   [NTURN_T07],0                  { NTURN = 0 ? }
  JNE   @D2_8
  XOR   BX,BX
  MOV   BL,[LEADP_T07]
  MOV   AL, byte [EBX+PSUIT_T07]
  CMP   AL,[FINSUIT_]               { 1ST PLAYER PLAY FINSUIT ? }
  JNE   @D2_8
  CMP   [FINTYPE_],1                { ALLOW FINESSE PLAY ONLY ? }
  JE    @D2_8
  MOV   AL, byte [PLEE_T07+C_WIN_]
  ADD   byte [PLEE_T07+C_LOSE_], AL    { LOSE=LOSE+WIN }
  MOV   byte [PLEE_T07+C_WIN_],0       { WIN =0        }
  MOV   AL, byte [PLEE_T07+C_WIN0_]
  ADD   byte [PLEE_T07+C_LOSE0_], AL   { LOSE0=LOSE0+WIN0 }
  MOV   byte [PLEE_T07+C_WIN0_],0      { WIN0 =0          }
  MOV   AL, byte [PLEE_T07+C_WINT_]
  ADD   byte [PLEE_T07+C_LOSET_], AL   { LOSET=LOSET+WINT }
  MOV   byte [PLEE_T07+C_WINT_],0      { WINT =0          }
  JMP   @D2_8
  JMP   @D2_8

@D2_5_2:
  MOV   AL, byte [PLEE_T07+C_SBLK_]
  OR    AL,$10                      { SET 1 TO SBLK(BIT 4-5) IF ISERCH=2 }
  MOV   byte [PLEE_T07+C_SBLK_],AL

@D2_6:
  MOV   AL, byte [PLEE_T07+C_WINE_]
  MOV   AH,AL
  SHR   AH,2
  AND   AH,3                        { AH: WINE(BIT 2-3) }
  INC   AH
  CMP   AH,3
  JG    @D2_8
  SHL   AH,2
  AND   AL,$F3                      { UPDATE WINE(BIT 2-3) }
  OR    AL,AH
  MOV   byte [PLEE_T07+C_WINE_],AL
  JMP   @D2_8

@D2_7:                              { WON BY NON-FINESS }
  CMP   [ISERCH_T07],1                 { ISERCH =1 ? }
  JNE   @D2_8
  CMP   [FINRETRY_],1               { SECOND SIMULATION TRY ? }
  JNE   @D2_8
  CMP   [NTURN_T07],0                  { NTURN = 0 ? }
  JNE   @D2_8
  XOR   BX,BX
  MOV   BL,[LEADP_T07]
  MOV   AL, byte [EBX+PSUIT_T07]
  CMP   AL,[FINSUIT_]               { 1ST PLAYER PLAY FINSUIT ? }
  JNE   @D2_8
  CMP   [FINTYPE_],0                { ALLOW NON FINESSE PLAY ONLY ? }
  JE    @D2_8
  MOV   AL, byte [PLEE_T07+C_WIN_]
  ADD   byte [PLEE_T07+C_LOSE_], AL    { LOSE=LOSE+WIN }
  MOV   byte [PLEE_T07+C_WIN_],0       { WIN =0        }
  MOV   AL, byte [PLEE_T07+C_WIN0_]
  ADD   byte [PLEE_T07+C_LOSE0_], AL   { LOSE0=LOSE0+WIN0 }
  MOV   byte [PLEE_T07+C_WIN0_],0      { WIN0 =0          }
  MOV   AL, byte [PLEE_T07+C_WINT_]
  ADD   byte [PLEE_T07+C_LOSET_], AL   { LOSET=LOSET+WINT }
  MOV   byte [PLEE_T07+C_WINT_],0      { WINT =0          }

                                    {***** CHECK BOTH FINESS PATTERN ***** }
@D2_8:
  XOR   BX,BX
  MOV   BL,[LEADP_T07]
  MOV   BL, byte [EBX+PSUIT_T07]
  CMP   byte [EBX+BFTYPE_T07],0        { BOTH FINESS SUIT ? }
  JE    @D4
  CMP   byte [EBX+BFKEY_T07],1         { BFKEY(I)=1 ? }
  JNE   @D4
  MOV   AL, byte [EBX+BFTLEN_T07]
  MOV   [BFTLENW_T07],AL
  MOV   AL, byte [EBX+BFTLENOPP_T07]
  MOV   [BFTLENOPPW_T07],AL
  MOV   AL, byte [EBX+BFTYPE_T07]
  MOV   [BFTYPEW_T07],AL
                                    {/ 1ST PLAY OF THE BOTH FINESS SUIT ? /}
  CMP   DI,0                        { FOUR PLAYERS PLAY THE SAME SUIT ? }
  JNE   @D3_2
  SHL   BX,2
  ADD   BL,[LEADP_T07]
  CMP   byte [EBX+NSUITP_T07],2        { 2+CARD IN BOTH HAND ? }
  JL    @D3_2
  MOV   AL, byte [EBX+NSUITP_T07]
  XOR   BX,1
  CMP   byte [EBX+NSUITP_T07],2
  JL    @D3_2
  ADD   AL, byte [EBX+NSUITP_T07]
  CMP   AL,5                        { 5+CARD IN THE COMBINED HAND ? }
  JL    @D3_2
  ADD   AL,2
  CMP   AL,[BFTLENW_T07]
  JG    @D2_9                       { TOTAL LENGTH > BFTLEN(I) -2 ==> 1ST PLAY }
  JL    @D3_2                       { TOTAL LENGTH < BFTLEN(I) -2 ==> 2ND PLAY }

                                    { TOTAL LENGTH = BFTLEN(I) -2 }
  XOR   BX,2                        { 2ND PLAY OR TWO DISCARDS ? }
  MOV   AL, byte [EBX+NSUITP_T07]
  XOR   BX,1
  ADD   AL, byte [EBX+NSUITP_T07]
  INC   AL
  CMP   AL,[BFTLENOPPW_T07]            { OPP TOTAL LENGTH >= BFTLENOPP(I) -1 ==> 1ST PLAY (TWO DISCARDS) }
  JL    @D3_2                       { OPP TOTAL LENGTH < BFTLENOPP(I) -1 ==> 2ND PLAY}

@D2_9:
  CMP   [BFTYPEW_T07],3
  JE    @D2_11
  CMP   [BFTYPEW_T07],2
  JE    @D2_10
                                    { / TYPE 1: AJ vs K10 / }
  CMP   CL,1                        { PLAY J OR LOWER CARD ? }
  JLE   @D4
  CMP   byte [PLEE_T07+C_WLFLG_],0     { WON BY DEFENDER ? }
  JE    @D4
  JMP   @D3_8

@D2_10:                             { / TYPE 2: K10 vs Q9 / }
  CMP   CL,2                        { PLAY 10 OR LOWER CARD ? }
  JLE   @D4
  CMP   CH,0                        { DEFENDER WON BY A ?}
  JLE   @D3_7
  CMP   byte [PLEE_T07+C_WLFLG_],0     { WON BY DEFENDER ? }
  JE    @D4
  JMP   @D3_7

@D2_11:                             { / TYPE 3: Q9 vs J8 / }
  CMP   CL,3                        { PLAY 9 OR LOWER CARD ? }
  JLE   @D4
  CMP   CH,1                        { DEFENDER WON BY A OR K ?}
  JLE   @D3_7
  CMP   byte [PLEE_T07+C_WLFLG_],0     { WON BY DEFENDER ? }
  JE    @D4
  JMP   @D3_7

@D3_2:                             {/ 2ND PLAY OF THE BOTH FINESS SUIT ? /}
  XOR   BX,BX
  MOV   BL,[LEADP_T07]
  MOV   BL, byte [EBX+PSUIT_T07]
  SHL   BX,2
  ADD   BL,[LEADP_T07]
  MOV   AL, byte [EBX+NSUITP_T07]
  XOR   BX,1
  ADD   AL, byte [EBX+NSUITP_T07]
  CMP   AL,3                        { 3+CARD IN THE COMBINED HAND ? }
  JL    @D4
  ADD   AL,2
  CMP   AL,[BFTLENW_T07]               { TOTAL LENGTH = BFTLEN(I) -2 }
  JE    @D3_3
  ADD   AL,1
  CMP   AL,[BFTLENW_T07]               { TOTAL LENGTH = BFTLEN(I) -3 }
  JE    @D3_3
  ADD   AL,1
  CMP   AL,[BFTLENW_T07]               { TOTAL LENGTH = BFTLEN(I) -4 }
  JE    @D3_3                       { TWO DISCARDS ARE ALLOWED      }
  JMP   @D4

@D3_3:
  SHL   BX,1
  MOV   DX, word [EBX+RNKP_T07]
  XOR   BX,2
  OR    DX, word [EBX+RNKP_T07]        { DX: COMBINED HAND OF DECLARER SIDE }
  CMP   [BFTYPEW_T07],3
  JE    @D3_5
  CMP   [BFTYPEW_T07],2
  JE    @D3_4
                                    { / TYPE 1: 2ND ROUND PLAY OF AJ vs K10 / }
  AND   DX,3
  CMP   DX,1                        { 1ST ROUND: A OR K WON }
  JNE   @D4
  CMP   CL,1                        { PLAY RANK 2 OR HIGHER CARD ? }
  JLE   @D4
  CMP   byte [PLEE_T07+C_WLFLG_],0     { WON BY DEFENDER ? }
  JE    @D4
  JMP   @D3_8

@D3_4:                              { / TYPE 2: 2ND ROUND PLAY OF K10 vs Q9 / }
  AND   DX,7
  CMP   DX,2                        { 1ST ROUND: K OR Q WON }
  JNE   @D3_4_2
  CMP   CL,2                        { PLAY RANK 3 OR HIGHER CARD ? }
  JLE   @D4
  CMP   CH,0                        { DEFENDER WON BY A ?}
  JLE   @D3_7
  CMP   byte [PLEE_T07+C_WLFLG_],0     { WON BY DEFENDER ? }
  JE    @D4
  JMP   @D3_7

@D3_4_2:
  AND   DX,3
  CMP   DX,1                        { 1ST ROUND: K OR Q IS TAKEN BY OPP'S A }
  JNE   @D4
  CMP   CL,1                        { PLAY RANK 2 OR HIGHER CARD ? }
  JLE   @D4
  CMP   byte [PLEE_T07+C_WLFLG_],0     { WON BY DEFENDER ? }
  JE    @D4
  JMP   @D3_8

@D3_5:                              { / TYPE 3: 2ND ROUND PLAY OF Q9 vs J8 / }
  AND   DX,7
  CMP   DX,2                        { 1ST ROUND: Q OR J IS TAKEN BY OPP'S A }
  JNE   @D4
  CMP   CL,2                        { PLAY RANK 3 OR HIGHER CARD ? }
  JLE   @D4
  CMP   CH,0                        { DEFENDER WON BY A ?}
  JLE   @D3_7
  CMP   byte [PLEE_T07+C_WLFLG_],0     { WON BY DEFENDER ? }
  JE    @D4

@D3_7:                              { / DECREASE WINNER / }
  MOV   AL, byte [PLEE_T07+C_WIN_]
  CMP   AL, byte [PLEE_T07+C_WIN0_]    { WIN0=WIN ? }
  JE    @D3_8
  CMP   byte [PLEE_T07+C_WIN_],0
  JE    @D4
  DEC   byte [PLEE_T07+C_WIN_]         { WINE=WINE-1 }
  INC   byte [PLEE_T07+C_LOSE_]        { LOSEE=LOSEE+1 }
  JMP   @D4

@D3_8:                              { / DECREASE QUICK WINNER / }
  CMP   byte [PLEE_T07+C_WIN_],0
  JE    @D4
  DEC   byte [PLEE_T07+C_WIN_]         { WINE=WINE-1 }
  INC   byte [PLEE_T07+C_LOSE_]        { LOSEE=LOSEE+1 }
  CMP   byte [PLEE_T07+C_WIN0_],0
  JE    @D4
  DEC   byte [PLEE_T07+C_WIN0_]        { WINE0=WINE0-1 }
  INC   byte [PLEE_T07+C_LOSE0_]       { LOSEE0=LOSEE0+1 }

@D4:
  RET

 {***************** TRK13 *******************************************

    DECIDE WINNING SIDE OF THE LAST 1 TRICK.

    OUTPUT: WINE, WIN0E, WINTE, WINEE, LOSEE, LOSE0E, LOSETE, LOSEEE

  ********************************************************************* }

@TRK13:
  XOR   BX,BX
  XOR   CH,CH                     { CH: TRUMP WINNER }
  MOV   BL,[TSUIT_]
  CMP   BL,4
  JE    @TRK1_2

  CMP   byte [EBX+NT_A_T07],0
  JNE   @TRK1_3

                                  { / TRUMPS ARE NOT EXISTING }
@TRK1_2:
  MOV   BL,[LEAD_A_T07]
  CMP   byte [EBX+NSUIT_A_T07],1     { CLUB LEAD IN 13TH TRICK ? }
  JE    @TRK1_2B
  ADD   BX,4
  CMP   byte [EBX+NSUIT_A_T07],1     { DIAMOND ? }
  JE    @TRK1_2B
  ADD   BX,4
  CMP   byte [EBX+NSUIT_A_T07],1     { HEART ? }
  JE    @TRK1_2B
  ADD   BX,4

@TRK1_2B:
  SUB   BL,[LEAD_A_T07]
  SHL   BX,1
  JMP   @TRK1_3B

                                  { TRUMPS ARE STILL EXISTING }
@TRK1_3:
  MOV   CH,1
  SHL   BX,3

@TRK1_3B:                         { BX: TARGET SUIT }
  XOR   CL,CL                     { CL: SIDE NO OF HIGHEST CARD }
  MOV   AX, word [EBX+RNK_A_T07]     { AX: RNK OF HIGHEST CARD }
  MOV   DX, word [EBX+RNK_A_T07+2]
  CMP   AX,0
  JNE   @TRK1_4
  MOV   AX,DX
  MOV   CL,1
  JMP   @TRK1_5

@TRK1_4:
  CMP   DX,0
  JE    @TRK1_5
  CMP   AX,DX
  JL    @TRK1_5
  MOV   AX,DX
  MOV   CL,1

@TRK1_5:
  MOV   DX, word [EBX+RNK_A_T07+4]
  CMP   AX,0
  JNE   @TRK1_6
  MOV   AX,DX
  MOV   CL,2
  JMP   @TRK1_7

@TRK1_6:
  CMP   DX,0
  JE    @TRK1_7
  CMP   AX,DX
  JL    @TRK1_7
  MOV   AX,DX
  MOV   CL,2

@TRK1_7:
  MOV   DX, word [EBX+RNK_A_T07+6]
  CMP   AX,0
  JNE   @TRK1_8
  MOV   AX,DX
  MOV   CL,3
  JMP   @TRK1_9

@TRK1_8:
  CMP   DX,0
  JE    @TRK1_9
  CMP   AX,DX
  JL    @TRK1_9
  MOV   AX,DX
  MOV   CL,3

@TRK1_9:                           { CL: WINNING SIDE }
  MOV     AL,[LEADP_T07]
  SHR     AL,1
  SHR     CL,1
  CMP     AL,CL                    { LEADP PAIR = WINNING SIDE        }
  JE      @TRK2                    {              OF THE 13TH TRICK ? }

  MOV   byte [PLEE_T07+C_WIN_],0
  MOV   byte [PLEE_T07+C_WIN0_],0
  MOV   byte [PLEE_T07+C_WINT_],0
  MOV   byte [PLEE_T07+C_WINE_],0
  MOV   byte [PLEE_T07+C_LOSE_],1
  MOV   byte [PLEE_T07+C_LOSE0_],1
  MOV   byte [PLEE_T07+C_LOSET_],CH
  MOV   byte [PLEE_T07+C_LOSEE_],0
  RET

@TRK2:
  MOV   byte [PLEE_T07+C_WIN_],1
  MOV   byte [PLEE_T07+C_WIN0_],1
  MOV   byte [PLEE_T07+C_WINT_],CH
  MOV   byte [PLEE_T07+C_WINE_],0
  MOV   byte [PLEE_T07+C_LOSE_],0
  MOV   byte [PLEE_T07+C_LOSE0_],0
  MOV   byte [PLEE_T07+C_LOSET_],0
  MOV   byte [PLEE_T07+C_LOSEE_],0
  RET

 {***************** TRK1213 *******************************************

    FIND OPTIMUM PLAY LINE OF THE LAST 2 TRICKS.

    OUTPUT: WINE, WIN0E, WINTE, WINEE, LOSEE, LOSE0E, LOSETE, LOSEEE

  ********************************************************************* }

 {   ************** }
 {         SET  }
 {         SUIT2A[I],RNK2A[I]: FIRST CARD OF SIDE I }
 {         SUIT2B[I],RNK2B[I]: SECOND CARD OF SIDE I }
 {   ************** }

@TRK1213:
  XOR   BX,BX
  MOV   SI,3                        { SI: SIDE NO. }

@TR2_1:
  XOR   CH,CH                       { CH: =1 IF FIRST CARD IS FOUND. }
  MOV   DH,3                        { DH: SUIT NO. }

@TR2_2:
  MOV   BL,DH
  SHL   BX,2
  ADD   BX,SI
  CMP   byte [EBX+NSUIT_A_T07],0
  JE    @TR2_5
  SHL   BX,1
  MOV   AX, word [EBX+RNK_A_T07]
  MOV   CL,$FF                      { CL: RANK }

@TR2_3:
  INC   CL
  SHR   AX,1
  JNC   @TR2_3
  CMP   CH,1                        { FOUND }
  JE    @TR2_6
  MOV   byte [ESI+SUIT2A_T07],DH
  MOV   byte [ESI+RNK2A_T07],CL
  MOV   CH,1
  SHR   BX,1
  CMP   byte [EBX+NSUIT_A_T07],1
  JE    @TR2_5

@TR2_4:
  INC   CL
  SHR   AX,1
  JNC   @TR2_4
  JMP   @TR2_6                      { FOUND SECOND CARD }

@TR2_5:
  DEC   DH
  JNS   @TR2_2                      { ALWAYS JMP TO B2.2 }

@TR2_6:
  MOV   byte [ESI+SUIT2B_T07],DH
  MOV   byte [ESI+RNK2B_T07],CL

  DEC   SI
  JNS   @TR2_1

 {                                  / SET PLAYER SIDE / }

  XOR   AX,AX
  XOR   BX,BX
  MOV   BL,[LEAD_A_T07]
  SHL   BX,2
  MOV   AL, byte [EBX+SIDE_+1]
  MOV   SI,AX                       { SI: SECOND HAND SIDE NO. }
  MOV   AL, byte [EBX+SIDE_+2]
  MOV   DI,AX                       { DI: THIRD HAND SIDE NO. }
  MOV   AL, byte [EBX+SIDE_+3]
  MOV   [SIDE4TH_T07],AX               { SIDE4TH: FOURTH HAND SIDE NO. }

 {   ************** }

 {         CHECK ALL PLAY PATTERN (2x2x2x2) }
 {         SUIT1A[I],RNK1A[I]: FIRST ROUND PLAY CARD OF SIDE I }
 {         SUIT1B[I],RNK1B[I]: SECOND ROUND PLAY CARD OF SIDE I }

 {   ************** }

  MOV   [PATREP_T07],0                 { PATREP=0:  ?=A   (FIRST PATTERN) }

 {     *** PATTERN 1.  TRICK 12: ?-A-A-A }

  XOR   BX,BX
  MOV   BL,[LEAD_A_T07]
  MOV   AL, byte [EBX+SUIT2A_T07]
  MOV   byte [EBX+SUIT1A_T07],AL
  MOV   AL, byte [EBX+RNK2A_T07]
  MOV   byte [EBX+RNK1A_T07],AL

  MOV   AL, byte [EBX+SUIT2B_T07]
  MOV   byte [EBX+SUIT1B_T07],AL
  MOV   AL, byte [EBX+RNK2B_T07]
  MOV   byte [EBX+RNK1B_T07],AL

@TR2_REP:
  MOV   AL, byte [ESI+SUIT2A_T07]
  MOV   byte [ESI+SUIT1A_T07],AL
  MOV   AL, byte [ESI+RNK2A_T07]
  MOV   byte [ESI+RNK1A_T07],AL

  MOV   AL, byte [ESI+SUIT2B_T07]
  MOV   byte [ESI+SUIT1B_T07],AL
  MOV   AL, byte [ESI+RNK2B_T07]
  MOV   byte [ESI+RNK1B_T07],AL

  MOV   AL, byte [EDI+SUIT2A_T07]
  MOV   byte [EDI+SUIT1A_T07],AL
  MOV   AL, byte [EDI+RNK2A_T07]
  MOV   byte [EDI+RNK1A_T07],AL

  MOV   AL, byte [EDI+SUIT2B_T07]
  MOV   byte [EDI+SUIT1B_T07],AL
  MOV   AL, byte [EDI+RNK2B_T07]
  MOV   byte [EDI+RNK1B_T07],AL

  MOV   BX,[SIDE4TH_T07]
  MOV   AL, byte [EBX+SUIT2A_T07]
  MOV   byte [EBX+SUIT1A_T07],AL
  MOV   AL, byte [EBX+RNK2A_T07]
  MOV   byte [EBX+RNK1A_T07],AL

  MOV   AL, byte [EBX+SUIT2B_T07]
  MOV   byte [EBX+SUIT1B_T07],AL
  MOV   AL, byte [EBX+RNK2B_T07]
  MOV   byte [EBX+RNK1B_T07],AL

  CALL  @LASTTRK
 {                                   / SAVE 4TH HAND PLAY / }
  MOV   AL,[WIN5X_T07]
  MOV   [WIN4X_T07],AL
  MOV   AL,[WINT5X_T07]
  MOV   [WINT4X_T07],AL
  MOV   AL,[LOSE5X_T07]
  MOV   [LOSE4X_T07],AL
  MOV   AL,[LOSET5X_T07]
  MOV   [LOSET4X_T07],AL

 {     *** PATTERN 2.  TRICK 12: ?-A-A-B }

  MOV   BX,[SIDE4TH_T07]
  MOV   AL, byte [EBX+SUIT2A_T07]
  MOV   byte [EBX+SUIT1B_T07],AL
  MOV   AL, byte [EBX+RNK2A_T07]
  MOV   byte [EBX+RNK1B_T07],AL

  MOV   AL, byte [EBX+SUIT2B_T07]
  MOV   byte [EBX+SUIT1A_T07],AL
  MOV   AL, byte [EBX+RNK2B_T07]
  MOV   byte [EBX+RNK1A_T07],AL

  CALL  @LASTTRK
 {                                   / COMPARE 4TH HAND PLAY / }
  CMP   [WIN5X_T07],$FF
  JE    @TR2_8
  CMP   [WIN4X_T07],$FF
  JE    @TR2_7
  MOV   AL,[LOSE5X_T07]
  CMP   [LOSE4X_T07],AL                { LOSE4X>LOSE5X }
  JG    @TR2_8
  JL    @TR2_7
  MOV   AL,[LOSET5X_T07]
  CMP   [LOSET4X_T07],AL               { LOSET4X=<LOSET5X }
  JLE   @TR2_8

@TR2_7:
  MOV   AL,[WIN5X_T07]
  MOV   [WIN4X_T07],AL
  MOV   AL,[WINT5X_T07]
  MOV   [WINT4X_T07],AL
  MOV   AL,[LOSE5X_T07]
  MOV   [LOSE4X_T07],AL
  MOV   AL,[LOSET5X_T07]
  MOV   [LOSET4X_T07],AL
 {                                   / SAVE 3RD HAND PLAY / }
@TR2_8:
  MOV   AL,[WIN4X_T07]
  MOV   [WIN3X_T07],AL
  MOV   AL,[WINT4X_T07]
  MOV   [WINT3X_T07],AL
  MOV   AL,[LOSE4X_T07]
  MOV   [LOSE3X_T07],AL
  MOV   AL,[LOSET4X_T07]
  MOV   [LOSET3X_T07],AL

 {     *** PATTERN 3.  TRICK 12: ?-A-B-A }

  MOV   AL, byte [EDI+SUIT2A_T07]
  MOV   byte [EDI+SUIT1B_T07],AL
  MOV   AL, byte [EDI+RNK2A_T07]
  MOV   byte [EDI+RNK1B_T07],AL

  MOV   AL, byte [EDI+SUIT2B_T07]
  MOV   byte [EDI+SUIT1A_T07],AL
  MOV   AL, byte [EDI+RNK2B_T07]
  MOV   byte [EDI+RNK1A_T07],AL

  MOV   BX,[SIDE4TH_T07]
  MOV   AL, byte [EBX+SUIT2A_T07]
  MOV   byte [EBX+SUIT1A_T07],AL
  MOV   AL, byte [EBX+RNK2A_T07]
  MOV   byte [EBX+RNK1A_T07],AL

  MOV   AL, byte [EBX+SUIT2B_T07]
  MOV   byte [EBX+SUIT1B_T07],AL
  MOV   AL, byte [EBX+RNK2B_T07]
  MOV   byte [EBX+RNK1B_T07],AL

  CALL  @LASTTRK
 {                                  / SAVE 4TH HAND PLAY / }
  MOV   AL,[WIN5X_T07]
  MOV   [WIN4X_T07],AL
  MOV   AL,[WINT5X_T07]
  MOV   [WINT4X_T07],AL
  MOV   AL,[LOSE5X_T07]
  MOV   [LOSE4X_T07],AL
  MOV   AL,[LOSET5X_T07]
  MOV   [LOSET4X_T07],AL

 {     *** PATTERN 4.  TRICK 12: ?-A-B-B }

  MOV   BX,[SIDE4TH_T07]
  MOV   AL, byte [EBX+SUIT2A_T07]
  MOV   byte [EBX+SUIT1B_T07],AL
  MOV   AL, byte [EBX+RNK2A_T07]
  MOV   byte [EBX+RNK1B_T07],AL

  MOV   AL, byte [EBX+SUIT2B_T07]
  MOV   byte [EBX+SUIT1A_T07],AL
  MOV   AL, byte [EBX+RNK2B_T07]
  MOV   byte [EBX+RNK1A_T07],AL

  CALL  @LASTTRK
 {                                   / COMPARE 4TH HAND PLAY / }
  CMP   [WIN5X_T07],$FF
  JE    @TR3_3
  CMP   [WIN4X_T07],$FF
  JE    @TR3_2
  MOV   AL,[LOSE5X_T07]
  CMP   [LOSE4X_T07],AL                { LOSE4X>LOSE5X }
  JG    @TR3_3
  JL    @TR3_2
  MOV   AL,[LOSET5X_T07]
  CMP   [LOSET4X_T07],AL               { LOSET4X=<LOSET5X }
  JLE   @TR3_3

@TR3_2:
  MOV   AL,[WIN5X_T07]
  MOV   [WIN4X_T07],AL
  MOV   AL,[WINT5X_T07]
  MOV   [WINT4X_T07],AL
  MOV   AL,[LOSE5X_T07]
  MOV   [LOSE4X_T07],AL
  MOV   AL,[LOSET5X_T07]
  MOV   [LOSET4X_T07],AL
 {                                   / COMPARE 3RD HAND PLAY / }
@TR3_3:
  CMP   [WIN4X_T07],$FF
  JE    @TR3_5
  CMP   [WIN3X_T07],$FF
  JE    @TR3_4
  MOV   AL,[WIN4X_T07]
  CMP   [WIN3X_T07],AL                 { WIN3X>WIN4X }
  JG    @TR3_5
  JL    @TR3_4
  MOV   AL,[WINT4X_T07]
  CMP   [WINT3X_T07],AL                { WINT3X=<WINT4X }
  JLE   @TR3_5

@TR3_4:
  MOV   AL,[WIN4X_T07]
  MOV   [WIN3X_T07],AL
  MOV   AL,[WINT4X_T07]
  MOV   [WINT3X_T07],AL
  MOV   AL,[LOSE4X_T07]
  MOV   [LOSE3X_T07],AL
  MOV   AL,[LOSET4X_T07]
  MOV   [LOSET3X_T07],AL
 {                                   / SAVE 2ND HAND PLAY / }
@TR3_5:
  MOV   AL,[WIN3X_T07]
  MOV   [WIN2X_T07],AL
  MOV   AL,[WINT3X_T07]
  MOV   [WINT2X_T07],AL
  MOV   AL,[LOSE3X_T07]
  MOV   [LOSE2X_T07],AL
  MOV   AL,[LOSET3X_T07]
  MOV   [LOSET2X_T07],AL

 {     *** PATTERN 5.  TRICK 12: ?-B-A-A }

  MOV   AL, byte [ESI+SUIT2A_T07]
  MOV   byte [ESI+SUIT1B_T07],AL
  MOV   AL, byte [ESI+RNK2A_T07]
  MOV   byte [ESI+RNK1B_T07],AL

  MOV   AL, byte [ESI+SUIT2B_T07]
  MOV   byte [ESI+SUIT1A_T07],AL
  MOV   AL, byte [ESI+RNK2B_T07]
  MOV   byte [ESI+RNK1A_T07],AL

  MOV   AL, byte [EDI+SUIT2A_T07]
  MOV   byte [EDI+SUIT1A_T07],AL
  MOV   AL, byte [EDI+RNK2A_T07]
  MOV   byte [EDI+RNK1A_T07],AL

  MOV   AL, byte [EDI+SUIT2B_T07]
  MOV   byte [EDI+SUIT1B_T07],AL
  MOV   AL, byte [EDI+RNK2B_T07]
  MOV   byte [EDI+RNK1B_T07],AL

  MOV   BX,[SIDE4TH_T07]
  MOV   AL, byte [EBX+SUIT2A_T07]
  MOV   byte [EBX+SUIT1A_T07],AL
  MOV   AL, byte [EBX+RNK2A_T07]
  MOV   byte [EBX+RNK1A_T07],AL

  MOV   AL, byte [EBX+SUIT2B_T07]
  MOV   byte [EBX+SUIT1B_T07],AL
  MOV   AL, byte [EBX+RNK2B_T07]
  MOV   byte [EBX+RNK1B_T07],AL

  CALL  @LASTTRK
 {                                   / SAVE 4TH HAND PLAY / }
  MOV   AL,[WIN5X_T07]
  MOV   [WIN4X_T07],AL
  MOV   AL,[WINT5X_T07]
  MOV   [WINT4X_T07],AL
  MOV   AL,[LOSE5X_T07]
  MOV   [LOSE4X_T07],AL
  MOV   AL,[LOSET5X_T07]
  MOV   [LOSET4X_T07],AL

 {     *** PATTERN 6.  TRICK 12: ?-B-A-B }

  MOV   BX,[SIDE4TH_T07]
  MOV   AL, byte [EBX+SUIT2A_T07]
  MOV   byte [EBX+SUIT1B_T07],AL
  MOV   AL, byte [EBX+RNK2A_T07]
  MOV   byte [EBX+RNK1B_T07],AL

  MOV   AL, byte [EBX+SUIT2B_T07]
  MOV   byte [EBX+SUIT1A_T07],AL
  MOV   AL, byte [EBX+RNK2B_T07]
  MOV   byte [EBX+RNK1A_T07],AL

  CALL  @LASTTRK
 {                                   / COMPARE 4TH HAND PLAY / }
  CMP   [WIN5X_T07],$FF
  JE    @TR4_3
  CMP   [WIN4X_T07],$FF
  JE    @TR4_2
  MOV   AL,[LOSE5X_T07]
  CMP   [LOSE4X_T07],AL                { LOSE4X>LOSE5X }
  JG    @TR4_3
  JL    @TR4_2
  MOV   AL,[LOSET5X_T07]
  CMP   [LOSET4X_T07],AL               { LOSET4X=<LOSET5X }
  JLE   @TR4_3

@TR4_2:
  MOV   AL,[WIN5X_T07]
  MOV   [WIN4X_T07],AL
  MOV   AL,[WINT5X_T07]
  MOV   [WINT4X_T07],AL
  MOV   AL,[LOSE5X_T07]
  MOV   [LOSE4X_T07],AL
  MOV   AL,[LOSET5X_T07]
  MOV   [LOSET4X_T07],AL
 {                                   / SAVE 3RD HAND PLAY / }
@TR4_3:
  MOV   AL,[WIN4X_T07]
  MOV   [WIN3X_T07],AL
  MOV   AL,[WINT4X_T07]
  MOV   [WINT3X_T07],AL
  MOV   AL,[LOSE4X_T07]
  MOV   [LOSE3X_T07],AL
  MOV   AL,[LOSET4X_T07]
  MOV   [LOSET3X_T07],AL

 {     *** PATTERN 7.  TRICK 12: ?-B-B-A }

  MOV   AL, byte [EDI+SUIT2A_T07]
  MOV   byte [EDI+SUIT1B_T07],AL
  MOV   AL, byte [EDI+RNK2A_T07]
  MOV   byte [EDI+RNK1B_T07],AL

  MOV   AL, byte [EDI+SUIT2B_T07]
  MOV   byte [EDI+SUIT1A_T07],AL
  MOV   AL, byte [EDI+RNK2B_T07]
  MOV   byte [EDI+RNK1A_T07],AL

  MOV   BX,[SIDE4TH_T07]
  MOV   AL, byte [EBX+SUIT2A_T07]
  MOV   byte [EBX+SUIT1A_T07],AL
  MOV   AL, byte [EBX+RNK2A_T07]
  MOV   byte [EBX+RNK1A_T07],AL

  MOV   AL, byte [EBX+SUIT2B_T07]
  MOV   byte [EBX+SUIT1B_T07],AL
  MOV   AL, byte [EBX+RNK2B_T07]
  MOV   byte [EBX+RNK1B_T07],AL

  CALL  @LASTTRK
 {                                  / SAVE 4TH HAND PLAY / }
  MOV   AL,[WIN5X_T07]
  MOV   [WIN4X_T07],AL
  MOV   AL,[WINT5X_T07]
  MOV   [WINT4X_T07],AL
  MOV   AL,[LOSE5X_T07]
  MOV   [LOSE4X_T07],AL
  MOV   AL,[LOSET5X_T07]
  MOV   [LOSET4X_T07],AL

 {     *** PATTERN 8.  TRICK 12: ?-A-B-B }

  MOV   BX,[SIDE4TH_T07]
  MOV   AL, byte [EBX+SUIT2A_T07]
  MOV   byte [EBX+SUIT1B_T07],AL
  MOV   AL, byte [EBX+RNK2A_T07]
  MOV   byte [EBX+RNK1B_T07],AL

  MOV   AL, byte [EBX+SUIT2B_T07]
  MOV   byte [EBX+SUIT1A_T07],AL
  MOV   AL, byte [EBX+RNK2B_T07]
  MOV   byte [EBX+RNK1A_T07],AL

  CALL  @LASTTRK
 {                                   / COMPARE 4TH HAND PLAY / }
  CMP   [WIN5X_T07],$FF
  JE    @TR5_3
  CMP   [WIN4X_T07],$FF
  JE    @TR5_2
  MOV   AL,[LOSE5X_T07]
  CMP   [LOSE4X_T07],AL                { LOSE4X>LOSE5X }
  JG    @TR5_3
  JL    @TR5_2
  MOV   AL,[LOSET5X_T07]
  CMP   [LOSET4X_T07],AL               { LOSET4X=<LOSET5X }
  JLE   @TR5_3

@TR5_2:
  MOV   AL,[WIN5X_T07]
  MOV   [WIN4X_T07],AL
  MOV   AL,[WINT5X_T07]
  MOV   [WINT4X_T07],AL
  MOV   AL,[LOSE5X_T07]
  MOV   [LOSE4X_T07],AL
  MOV   AL,[LOSET5X_T07]
  MOV   [LOSET4X_T07],AL
 {                                   / COMPARE 3RD HAND PLAY / }
@TR5_3:
  CMP   [WIN4X_T07],$FF
  JE    @TR5_5
  CMP   [WIN3X_T07],$FF
  JE    @TR5_4
  MOV   AL,[WIN4X_T07]
  CMP   [WIN3X_T07],AL                 { WIN3X>WIN4X }
  JG    @TR5_5
  JL    @TR5_4
  MOV   AL,[WINT4X_T07]
  CMP   [WINT3X_T07],AL                { WINT3X=<WINT4X }
  JLE   @TR5_5

@TR5_4:
  MOV   AL,[WIN4X_T07]
  MOV   [WIN3X_T07],AL
  MOV   AL,[WINT4X_T07]
  MOV   [WINT3X_T07],AL
  MOV   AL,[LOSE4X_T07]
  MOV   [LOSE3X_T07],AL
  MOV   AL,[LOSET4X_T07]
  MOV   [LOSET3X_T07],AL
 {                                   / COMPARE 2ND HAND PLAY / }
@TR5_5:
  CMP   [WIN3X_T07],$FF
  JE    @TR5_7
  CMP   [WIN2X_T07],$FF
  JE    @TR5_6
  MOV   AL,[LOSE3X_T07]
  CMP   [LOSE2X_T07],AL                { LOSE2X>LOSE3X }
  JG    @TR5_7
  JL    @TR5_6
  MOV   AL,[LOSET3X_T07]
  CMP   [LOSET2X_T07],AL               { LOSET2X=<LOSET3X }
  JLE   @TR5_7

@TR5_6:
  MOV   AL,[WIN3X_T07]
  MOV   [WIN2X_T07],AL
  MOV   AL,[WINT3X_T07]
  MOV   [WINT2X_T07],AL
  MOV   AL,[LOSE3X_T07]
  MOV   [LOSE2X_T07],AL
  MOV   AL,[LOSET3X_T07]
  MOV   [LOSET2X_T07],AL

@TR5_7:
  CMP   [PATREP_T07],1                 { SECOND PATTERN ? }
  JE    @TR6_2
 {                                   / SAVE 1ST HAND PLAY / }
  MOV   AL,[WIN2X_T07]
  MOV   [WIN1X_T07],AL
  MOV   AL,[WINT2X_T07]
  MOV   [WINT1X_T07],AL
  MOV   AL,[LOSE2X_T07]
  MOV   [LOSE1X_T07],AL
  MOV   AL,[LOSET2X_T07]
  MOV   [LOSET1X_T07],AL

  MOV   [PATREP_T07],1                 { PATREP=1: ?=B  (SECOND PATTERN) }
  XOR   BX,BX
  MOV   BL,[LEAD_A_T07]
  MOV   AL, byte [EBX+SUIT2A_T07]
  MOV   byte [EBX+SUIT1B_T07],AL
  MOV   AL, byte [EBX+RNK2A_T07]
  MOV   byte [EBX+RNK1B_T07],AL

  MOV   AL, byte [EBX+SUIT2B_T07]
  MOV   byte [EBX+SUIT1A_T07],AL
  MOV   AL, byte [EBX+RNK2B_T07]
  MOV   byte [EBX+RNK1A_T07],AL
  JMP   @TR2_REP

 {                                   / COMPARE 1ST HAND PLAY / }
@TR6_2:
  CMP   [WIN2X_T07],$FF
  JE    @TR6_5
  CMP   [WIN1X_T07],$FF
  JE    @TR6_4
  MOV   AL,[WIN2X_T07]
  CMP   [WIN1X_T07],AL                 { WIN1X>WIN2X }
  JG    @TR6_5
  JL    @TR6_4
  MOV   AL,[WINT2X_T07]
  CMP   [WINT1X_T07],AL                { WINT1X=<WINT2X }
  JLE   @TR6_5

@TR6_4:
  MOV   AL,[WIN2X_T07]
  MOV   [WIN1X_T07],AL
  MOV   AL,[WINT2X_T07]
  MOV   [WINT1X_T07],AL
  MOV   AL,[LOSE2X_T07]
  MOV   [LOSE1X_T07],AL
  MOV   AL,[LOSET2X_T07]
  MOV   [LOSET1X_T07],AL

@TR6_5:
  MOV   AL,[WIN1X_T07]
  MOV   AH,[WINT1X_T07]
  MOV   byte [PLEE_T07+C_WIN_],AL
  MOV   byte [PLEE_T07+C_WIN0_],AL
  MOV   byte [PLEE_T07+C_WINT_],AH
  MOV   byte [PLEE_T07+C_WINE_],0
  MOV   AL,[LOSE1X_T07]
  MOV   AH,[LOSET1X_T07]
  MOV   byte [PLEE_T07+C_LOSE_],AL
  MOV   byte [PLEE_T07+C_LOSE0_],AL
  MOV   byte [PLEE_T07+C_LOSET_],AH
  MOV   byte [PLEE_T07+C_LOSEE_],0
  RET

 { ************** LASTTRK *************************************

    CALCULATE LAST 2 TRICKS.

    DO NOT CHANGE THE VALUE OF REGISTER   SI, DI  !!!

    INPUT:  LEAD: LEAD SIDE OF THE TRICK 12TH
            SUIT1A[I],RNK1A[I]: FIRST ROUND PLAY CARD OF SIDE I
            SUIT1B[I],RNK1B[I]: SECOND ROUND PLAY CARD OF SIDE I

    OUTPUT: WIN5, WINT5, LOSE5, LOSET5
            WIN5=&HFF : ILLEGAL PLAY

  ************************************************************* }

@LASTTRK:
  MOV   [WIN5X_T07],$FF

 {  ****** FIRST TRICK (12TH TRICK) ******** }

  XOR   BX,BX
  MOV   BL,[LEAD_A_T07]
  MOV   AL, byte [EBX+SUIT1A_T07]      { AL: LEAD SUIT }
  MOV   AH,[TSUIT_]                 { AH: TRUMP SUIT (NOTRUMP=4) }
  MOV   CL,$F                       { CL: HIGHEST RANK OF LEADED SUIT. }
 {                                  'CH: SIDE NO. PLAYED THE HIGHEST CARD. }
  MOV   DL,$F                       { DL: HIGHEST RANK OF TRUMP SUIT. }
 {                                  'DH: SIDE NO. PLAYED THE HIGHEST CARD. }

 {                                  / NORTH / }
  CMP   byte [SUIT1A_T07],AL
  JE    @LA1_2
  CMP   byte [SUIT1B_T07],AL
  JNE   @LA1_4
  JMP   @LA_EXIT                    { ILLEGAL PLAY }

@LA1_2:
  CMP   byte [RNK1A_T07],CL            { LEADED SUIT }
  JG    @LA2_1
  MOV   CL, byte [RNK1A_T07]
  MOV   CH,0
  JMP   @LA2_1

@LA1_4:
  CMP   byte [SUIT1A_T07],AH
  JNE   @LA2_1
  CMP   byte [RNK1A_T07],DL            { TRUMP SUIT }
  JG    @LA2_1
  MOV   DL, byte [RNK1A_T07]
  MOV   DH,0

 {                                  / SOUTH / }
@LA2_1:
  CMP   byte [SUIT1A_T07+1],AL
  JE    @LA2_2
  CMP   byte [SUIT1B_T07+1],AL
  JNE   @LA2_4
  JMP   @LA_EXIT                    { ILLEGAL PLAY }

@LA2_2:
  CMP   byte [RNK1A_T07+1],CL          { LEADED SUIT }
  JG    @LA3_1
  MOV   CL, byte [RNK1A_T07+1]
  MOV   CH,1
  JMP   @LA3_1

@LA2_4:
  CMP   byte [SUIT1A_T07+1],AH
  JNE   @LA3_1
  CMP   byte [RNK1A_T07+1],DL          { TRUMP SUIT }
  JG    @LA3_1
  MOV   DL, byte [RNK1A_T07+1]
  MOV   DH,1

 {                                  / EAST / }
@LA3_1:
  CMP   byte [SUIT1A_T07+2],AL
  JE    @LA3_2
  CMP   byte [SUIT1B_T07+2],AL
  JNE   @LA3_4
  JMP   @LA_EXIT                    { ILLEGAL PLAY }

@LA3_2:
  CMP   byte [RNK1A_T07+2],CL          { LEADED SUIT }
  JG    @LA4_1
  MOV   CL, byte [RNK1A_T07+2]
  MOV   CH,2
  JMP   @LA4_1

@LA3_4:
  CMP   byte [SUIT1A_T07+2],AH
  JNE   @LA4_1
  CMP   byte [RNK1A_T07+2],DL          { TRUMP SUIT }
  JG    @LA4_1
  MOV   DL, byte [RNK1A_T07+2]
  MOV   DH,2

 {                                  / WEST / }
@LA4_1:
  CMP   byte [SUIT1A_T07+3],AL
  JE    @LA4_2
  CMP   byte [SUIT1B_T07+3],AL
  JNE   @LA4_4
  JMP   @LA_EXIT                    { ILLEGAL PLAY }

@LA4_2:
  CMP   byte [RNK1A_T07+3],CL          { LEADED SUIT }
  JG    @LA5_1
  MOV   CL, byte [RNK1A_T07+3]
  MOV   CH,3
  JMP   @LA5_1

@LA4_4:
  CMP   byte [SUIT1A_T07+3],AH
  JNE   @LA5_1
  CMP   byte [RNK1A_T07+3],DL          { TRUMP SUIT }
  JG    @LA5_1
  MOV   DL, byte [RNK1A_T07+3]
  MOV   DH,3

@LA5_1:
  CMP   DL,$F
  JE    @LA5_2
  MOV   CX,DX
 {                                CH: WINNING SIDE }
@LA5_2:
  MOV   [WIN5X_T07],0
  MOV   [WINT5X_T07],0
  MOV   [LOSE5X_T07],0
  MOV   [LOSET5X_T07],0
  MOV   BL,[LEAD_A_T07]
  MOV   BH,CH
  SHR   BL,1
  SHR   BH,1
  CMP   BL,BH                       { LEADP-PAIR = WINNING SIDE }
  JE    @LA5_3
  MOV   [LOSE5X_T07],1
  CMP   AL,AH                       { LEAD SUIT = TRUMP SUIT ? }
  JE    @LA5_2_2
  CMP   DL,$F                       { RUFF ? }
  JE    @LA5_4

@LA5_2_2:
  MOV   [LOSET5X_T07],1
  JMP   @LA5_4

@LA5_3:
  MOV   [WIN5X_T07],1
  CMP   AL,AH                       { LEAD SUIT = TRUMP SUIT ? }
  JE    @LA5_3_2
  CMP   DL,$F                       { RUFF ? }
  JE    @LA5_4

@LA5_3_2:
  MOV   [WINT5X_T07],1

 {  ****** SECOND TRICK (13TH TRICK) ******** }

@LA5_4:
  XOR   BX,BX
  MOV   BL,CH
  MOV   AL, byte [EBX+SUIT1B_T07]      { AL: LEAD SUIT }
  MOV   AH,[TSUIT_]                 { AH: TRUMP SUIT (NOTRUMP=4) }
  MOV   CL,$F                       { CL: HIGHEST RANK OF LEADED SUIT. }
 {                                  'CH: SIDE NO. PLAYED THE HIGHEST CARD. }
  MOV   DL,$F                       { DL: HIGHEST RANK OF TRUMP SUIT. }
 {                                  'DH: SIDE NO. PLAYED THE HIGHEST CARD. }

 {                                  / NORTH / }
  CMP   byte [SUIT1B_T07],AL
  JNE   @LA6_1
  CMP   byte [RNK1B_T07],CL            { LEADED SUIT }
  JG    @LA6_2
  MOV   CL, byte [RNK1B_T07]
  MOV   CH,0
  JMP   @LA6_2

@LA6_1:
  CMP   byte [SUIT1B_T07],AH
  JNE   @LA6_2
  CMP   byte [RNK1B_T07],DL            { TRUMP SUIT }
  JG    @LA6_2
  MOV   DL, byte [RNK1B_T07]
  MOV   DH,0

 {                                  / SOUTH / }
@LA6_2:
  CMP   byte [SUIT1B_T07+1],AL
  JNE   @LA6_3
  CMP   byte [RNK1B_T07+1],CL          { LEADED SUIT }
  JG    @LA6_4
  MOV   CL, byte [RNK1B_T07+1]
  MOV   CH,1
  JMP   @LA6_4

@LA6_3:
  CMP   byte [SUIT1B_T07+1],AH
  JNE   @LA6_4
  CMP   byte [RNK1B_T07+1],DL          { TRUMP SUIT }
  JG    @LA6_4
  MOV   DL, byte [RNK1B_T07+1]
  MOV   DH,1

 {                                  / EAST / }
@LA6_4:
  CMP   byte [SUIT1B_T07+2],AL
  JNE   @LA6_5
  CMP   byte [RNK1B_T07+2],CL          { LEADED SUIT }
  JG    @LA6_6
  MOV   CL, byte [RNK1B_T07+2]
  MOV   CH,2
  JMP   @LA6_6

@LA6_5:
  CMP   byte [SUIT1B_T07+2],AH
  JNE   @LA6_6
  CMP   byte [RNK1B_T07+2],DL          { TRUMP SUIT }
  JG    @LA6_6
  MOV   DL, byte [RNK1B_T07+2]
  MOV   DH,2

 {                                  / WEST / }
@LA6_6:
  CMP   byte [SUIT1B_T07+3],AL
  JNE   @LA6_7
  CMP   byte [RNK1B_T07+3],CL          { LEADED SUIT }
  JG    @LA7_1
  MOV   CL, byte [RNK1B_T07+3]
  MOV   CH,3
  JMP   @LA7_1

@LA6_7:
  CMP   byte [SUIT1B_T07+3],AH
  JNE   @LA7_1
  CMP   byte [RNK1B_T07+3],DL          { TRUMP SUIT }
  JG    @LA7_1
  MOV   DL, byte [RNK1B_T07+3]
  MOV   DH,3

@LA7_1:
  CMP   DL,$F
  JE    @LA7_2
  MOV   CX,DX
 {                                CH: WINNING SIDE }
@LA7_2:
  MOV   BL,[LEAD_A_T07]
  MOV   BH,CH
  SHR   BL,1
  SHR   BH,1
  CMP   BL,BH                       { LEADP-PAIR OF TRICK 12TH = WINNING SIDE }
  JE    @LA7_3                      {                   OF THE 13TH TRICK ? }
  INC   [LOSE5X_T07]
  CMP   AL,AH                       { LEAD SUIT = TRUMP SUIT ? }
  JE    @LA7_2_2
  CMP   DL,$F                       { RUFF ? }
  JE    @LA_EXIT

@LA7_2_2:
  INC   [LOSET5X_T07]
  JMP   @LA_EXIT

@LA7_3:
  INC   [WIN5X_T07]
  CMP   AL,AH                       { LEAD SUIT = TRUMP SUIT ? }
  JE    @LA7_3_2
  CMP   DL,$F                       { RUFF ? }
  JE    @LA_EXIT

@LA7_3_2:
  INC   [WINT5X_T07]

@LA_EXIT:
  RET

 end;
end;
