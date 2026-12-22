procedure asm_BSEQINFO;

{***********************************************************************

  FUNCTION:  SET SEVERAL PARAMETER REGARDING BIDDING SEQUENSE.

  INPUT:  NSIDE_                --- CURRENT BID SIDE
          NBID_
          OPENSUIT_
          OPENLEV_
          AGSUIT_

          BIDSEQ1_[0..51]
          BIDSEQ2_[0..51]
          BIDSEQ3_[0..51]
          BSUITMN_[0..3,0..3]
          PSUITMN_[0..3,0..3]
          BHCPMN_[0..3]
          BTPMN_[0..3]

  OUTPUT: PSIDE_                --- PARTNER SIDE OF CURRENT BID SIDE
          LSIDE_
          LSUIT_
          LLEVEL_
          LSIDE2_
          LSUIT2_
          LLEVEL2_

          MAJOR1_
          MAJOR2_
          MINOR1_
          MINOR2_

          OPSIDE_
          OVSIDE_
          LRSUIT_
          OPPSUIT_
          OPPCOUNT_
          BID1_
          BID2_
          BID0_
          BIDNT_
          DBL_
          PENDBL_
          DBLSIDE_

          F4NT_
          PT4NT_
          F5NT_
          FQASK_
          FQRESP_
          NTOPEN_
          OVTKOUT_
          GERBER_
          OPEN2C2D_
          PTPENDBL_
          PTPENSUIT_
          OPPARTIF_

 *********************************************************************** }

begin
 asm

  PUSH  AX
  PUSH  BX
  PUSH  CX
  PUSH  DX
  PUSH  SI
  PUSH  DI

  MOV   [MAJOR1_],$4
  MOV   [MAJOR2_],$4
  MOV   [MINOR1_],$4
  MOV   [MINOR2_],$4
  MOV   [OPSIDE_],$4
  MOV   [OVSIDE_],$4
  MOV   [LSIDE_],$4
  MOV   [LRSUIT_],$4
  MOV   dword [OPPSUIT_],0
  MOV   dword [OPPCOUNT_],0
  MOV   [BID1_],0
  MOV   [BID2_],0
  MOV   [BID0_],0
  MOV   [BIDNT_],0
  MOV   [DBL_],0
  MOV   [PENDBL_],0
  MOV   [DBLSIDE_],0
  MOV   [F4NT_],0
  MOV   [PT4NT_],0
  MOV   [F5NT_],0
  MOV   [FQASK_],0
  MOV   [FQRESP_],0
  MOV   [NTOPEN_],0
  MOV   [OVTKOUT_],0
  MOV   [GERBER_],0
  MOV   [OPEN2C2D_],0
  MOV   [PTPENDBL_],0
  MOV   [PTPENSUIT_],7
  MOV   [OPPARTIF_],0

  MOV   BL,[NSIDE_]                 { SET PARTNER SIDE. }
  MOV   BH,BL
  AND   BH,2
  AND   BL,1
  XOR   BL,1
  OR    BL,BH
  MOV   [PSIDE_],BL                 { PSIDE: PARTNER SIDE. }

  XOR   SI,SI

 {         ***  LOOP A  SI = 0, 1, ..., NBID-1  *** }

 {                                 SET INFORMATION FROM BIDDING SEQUENCE. }

@A1:
  MOV   AL,[NSIDE_]
  MOV   AH, byte [BIDSEQ1_+ESI]
  CMP   byte [BIDSEQ2_+ESI],7       { PASS ? }
  JE    @A1_6
  CMP   [OPSIDE_],4                 { OPENING BID ? }
  JE    @A1_5
  CMP   [OVSIDE_],4                 { OVERCALL ? }
  JNE   @A1_6
  MOV   BL,[OPSIDE_]
  MOV   BH,AH
  SHR   BL,1
  SHR   BH,1
  CMP   BL,BH
  JE    @A1_6
 {                                 /OVERCALL/ }
  MOV   [OVSIDE_],AH
  CMP   [NTOPEN_],1                { 1NT OR 2NT OPEN ? }
  JE    @A1_3
  CMP   byte [BIDSEQ2_+ESI],5
  JNE   @A1_3
  MOV   [OVTKOUT_],1               { 1ST CALL IS TAKEOUT DOUBLE. }
  JMP   @A1_6

@A1_3:
  CMP   byte [BIDSEQ2_+ESI],4
  JNE   @A1_6
  CMP   byte [BIDSEQ3_+ESI],1
  JNE   @A1_6
  MOV   [NTOPEN_],2                 { 1NT OVERCALL. }
  JMP   @A1_6
 {                                 /OPENING BID/ }
@A1_5:
  MOV   [OPSIDE_],AH
  CMP   byte [BIDSEQ2_+ESI],4
  JNE   @A1_5_2
  CMP   byte [BIDSEQ3_+ESI],2
  JG    @A1_5_2
  MOV   [NTOPEN_],2                 { 1NT OR 2NT OPEN. }
  JMP   @A1_6

@A1_5_2:
  CMP   byte [BIDSEQ2_+ESI],1
  JG    @A1_6
  CMP   byte [BIDSEQ3_+ESI],2
  JNE   @A1_6
  MOV   [OPEN2C2D_],1               { 2C or 2D OPEN. }

@A1_6:
  SHR   AL,1
  SHR   AH,1
  CMP   AL,AH                       { SIDE CHECK. }
  JE    @A3
 {                                  / OPPONENT'S BID / }
  XOR   BX,BX
  MOV   BL, byte [BIDSEQ2_+ESI]
  CMP   BL,7                        { PASS ? }
  JE    @A2
  MOV   [BID2_],1                   { BID2 = 1 }
  MOV   [NTOPEN_],0
  CMP   BL,5                        { DOUBLE ? }
  JE    @A1_8
  MOV   [GERBER_],0
  MOV   [FQASK_],0                  { RESET FQASK }

@A1_8:
  CMP   BL,3
  JG    @A2
  CMP   byte [OPPSUIT_+EBX],2       { OPPSUIT(I)=2 ? }
  JE    @A2
  PUSH  BX
  MOV   AL, byte [BIDSEQ1_+ESI]
  AND   AL,2
  SHL   BX,2
  ADD   BL,AL                       { CLUB SUIT ONLY }
  CMP   byte [EBX+PSUITMN_],3       { 3-CARD OR LONGER (REAL SUIT) ? }
  JGE   @A1_9                       { CHECK USING PSUITMN BECAUSE    }
  INC   BX                          { WHEN PENALTY DOUBLE, BSUITMN=3 }
  CMP   byte [EBX+PSUITMN_],3       { MUST BE SAME CONDITION AS ASM_BID }
  JGE   @A1_9
  POP   BX
  JMP   @A2

@A1_9:
  CMP   BX,4
  JL    @A1_10                      { NON CLUB SUIT }
  CMP   byte [EBX+BSUITMN_],4       { 4-CARD OR LONGER (REAL SUIT) ? }
  JGE   @A1_10                      { CHECK USING BSUITMN            }
  XOR   BX,1                        { MUST BE SAME CONDITION AS ASM_CALBID }
  CMP   byte [EBX+BSUITMN_],4
  JGE   @A1_10
  CMP   byte [EBX+PSUITMN_],3       { BOTH OPPS SHOW 3+ CARD ? }
  JL    @A1_9_2
  XOR   BX,1
  CMP   byte [EBX+PSUITMN_],3
  JGE   @A1_10

@A1_9_2:
  POP   BX
  JMP   @A2

@A1_10:
  POP   BX
  MOV   byte [OPPSUIT_+EBX],1       { OPPSUIT(I)=1 }

@A2:
  JMP   @A10
 {                                  / NSIDE'S BID / }
@A3:
  XOR   BX,BX
  MOV   BL, byte [BIDSEQ2_+ESI]     { BL: BID SUIT }
  CMP   byte [BIDSEQ3_+ESI],5       { 5 LEVEL ? }
  JNE   @A3_0_2
  CMP   [FQASK_],6
  JGE   @A3_0_2
  CMP   [FQASK_],5
  JE    @A3_0_1B
  CMP   [FQASK_],3
  JE    @A3_0_1
  CMP   [FQASK_],4
  JNE   @A3_0_3
  MOV   [FQASK_],6                  { 6=4NT(RKCB)-5D-5H(QUEEN ASKING)-5S/5NT}
  CMP   BL,3
  JNE   @A3_0_0
  MOV   [FQRESP_],1                 { FQRESP=1 WHEN 4NT(RKCB)-5D-5H-5S}
  JMP   @A3_0_3

@A3_0_0:
  CMP   BL,4
  JNE   @A3_0_3
  MOV   [FQRESP_],2                 { FQRESP=2 WHEN 4NT(RKCB)-5D-5H-5NT}
  JMP   @A3_0_3

@A3_0_1:
  CMP   BL,4                        { 5NT ? }
  JE    @A3_0_2
  MOV   [FQASK_],5                  { 5=4NT(RKCB)-5C-5D(QUEEN ASKING)-5H/5S}
  CMP   BL,2
  JNE   @A3_0_1A
  MOV   [FQRESP_],1                 { FQRESP=1 WHEN 4NT(RKCB)-5C-5D-5H}
  JMP   @A3_0_3

@A3_0_1A:
  CMP   BL,3
  JNE   @A3_0_3
  MOV   [FQRESP_],2                 { FQRESP=2 WHEN 4NT(RKCB)-5C-5D-5S}
  JMP   @A3_0_3

@A3_0_1B:
  CMP   BL,4                        { 5NT ? }
  JNE   @A3_0_2
  CMP   byte [BIDSEQ2_+ESI-2],3     { PREVIOUS BID IS 5S ? }
  JNE   @A3_0_2
  MOV   [FQASK_],7                  { 7=4NT(RKCB)-5C-5D(QUEEN ASKING)-5S-5NT}
  JMP   @A3_0_3

@A3_0_2:
  MOV   [FQASK_],0                  { RESET FQASK }

@A3_0_3:
  CMP   BL,3
  JG    @A3_2
  CMP   [F4NT_],1
  JE    @A3_0_4
  CMP   [F4NT_],2
  JE    @A3_0_6
  JMP   @A3_0_9

@A3_0_4:
  CMP   byte [BIDSEQ3_+ESI],6       { 6 LEVEL ? }
  JGE   @A3_0_9
  MOV   [F4NT_],2                   { 4NT-SUIT }
  CMP   [AGSUIT_],$FF               { RKCB ON ? }
  JE    @A3_0_9
  CMP   [AGSUIT_],4
  JE    @A3_0_9
  CMP   BL,1
  JG    @A3_0_9
  MOV   [FQASK_],BL                 { 1=4NT(RKCB)-5C }
  INC   [FQASK_]                    { 2=4NT(RKCB)-5D }
  JMP   @A3_0_9

@A3_0_6:
  CMP   byte [BIDSEQ3_+ESI],6       { 6 LEVEL ? }
  JGE   @A3_0_9
  MOV   [F4NT_],3                   { 4NT-SUIT-SUIT }
  CMP   [FQASK_],1
  JE    @A3_0_7
  CMP   [FQASK_],2
  JNE   @A3_0_9
  CMP   BL,2
  JNE   @A3_0_8
  CMP   [AGSUIT_],2                 { H IS NOT AN AGREED SUIT ? }
  JE    @A3_0_8
  MOV   [FQASK_],4                  { 4=4NT(RKCB)-5D-5H(QUEEN ASKING)}
  JMP   @A3_0_9

@A3_0_7:
  CMP   BL,1
  JNE   @A3_0_8
  CMP   [AGSUIT_],1                 { D IS NOT AN AGREED SUIT ? }
  JE    @A3_0_8
  MOV   [FQASK_],3                  { 3=4NT(RKCB)-5C-5D(QUEEN ASKING)}
  JMP   @A3_0_9

@A3_0_8:
  MOV   [FQASK_],0                  { RESET FQASK }

@A3_0_9:
  INC   byte [OPPCOUNT_+EBX]        { OPPCOUNT(I)=OPPCOUNT(I)+1 }
  CMP   byte [OPPSUIT_+EBX],1       { OPPSUIT(I)=1 ? }
  JE    @A3_2
  PUSH  BX
  MOV   AL,[NSIDE_]
  AND   AL,2
  SHL   BX,2
  ADD   BL,AL                       { CLUB SUIT ONLY }
  CMP   byte [EBX+PSUITMN_],3       { 3-CARD OR LONGER (REAL SUIT) ? }
  JGE   @A3_1                       { CHECK USING PSUITMN BECAUSE    }
  INC   BX                          { WHEN PENALTY DOUBLE, BSUITMN=3 }
  CMP   byte [EBX+PSUITMN_],3
  JGE   @A3_1
  POP   BX
  JMP   @A3_2

@A3_1:
  CMP   BX,4
  JGE   @A3_1_1                     { NON CLUB SUIT ? }
  CMP   [OPENSUIT_],0               { 1C OPEN ? }
  JNE   @A3_1_1
  CMP   [OPENLEV_],1
  JE    @A3_1_2

@A3_1_1:
  CMP   byte [EBX+BSUITMN_],4       { 4-CARD OR LONGER (REAL SUIT) ? }
  JGE   @A3_1_2                     { CHECK USING BSUITMN            }
  XOR   BX,1
  CMP   byte [EBX+BSUITMN_],4
  JGE   @A3_1_2
  POP   BX
  JMP   @A3_2

@A3_1_2:
  POP   BX
  MOV   [LRSUIT_],BL                { LRSUIT=LAST REAL SUIT BID BY NSIDE PAIR }
  MOV   byte [OPPSUIT_+EBX],2       { OPPSUIT(I)=2 }

@A3_2:
  CMP   [GERBER_],0
  JE    @A3_4
  CMP   BL,0                        { CHECK GERBER 5C }
  JNE   @A3_3
  CMP   byte [BIDSEQ3_+ESI],5       { 5C ? }
  JNE   @A3_3
  CMP   byte [BIDSEQ2_+ESI-2],4     { 4NT-(P)-5C ?  THIS IS AN ESCAPE TO 5C }
  JNE   @A3_2_2
  CMP   byte [BIDSEQ3_+ESI-2],4
  JE    @A3_6

@A3_2_2:
  MOV   [GERBER_],2
  JMP   @A3_6

@A3_3:
  MOV   [GERBER_],3
  JMP   @A3_6

@A3_4:
  CMP   BL,0                        { CHECK GERBER SEQUENCE. }
  JNE   @A3_5
  CMP   byte [BIDSEQ3_+ESI],4       { 4C ? }
  JNE   @A3_5
  CMP   [NTOPEN_],1
  JNE   @A3_5
  MOV   [GERBER_],1
  JMP   @A3_6

@A3_5:
  CMP   byte [BIDSEQ2_+ESI],7       { PASS ? }
  JE    @A3_6
  CMP   [NTOPEN_],2
  JNE   @A3_5_2
  MOV   [NTOPEN_],1
  JMP   @A3_6

@A3_5_2:
  MOV   [NTOPEN_],0

@A3_6:
  MOV   AL,BL
  CMP   AL,2
  JGE   @A5
  CMP   [MINOR1_],4
  JNE   @A4
  MOV   [MINOR1_],AL                { SET MINOR1 }
  JMP   @A8

@A4:
  CMP   [MINOR2_],4
  JNE   @A8
  MOV   [MINOR2_],AL                { SET MINOR2 }
  JMP   @A8

@A5:
  CMP   AL,4
  JL    @A5_2
  CMP   byte [BIDSEQ3_+ESI],4       { 4NT ? }
  JNE   @A5_1
  CMP   byte [BIDSEQ4_+ESI],0       { COMPUTER SIMULATION BID ? }
  JNE   @A5_1
  CMP   [GERBER_],0                 { GERBER 4NT ? }
  JNE   @A5_1
  MOV   [F4NT_],1
  MOV   DL,[NSIDE_]
  CMP   DL, byte [BIDSEQ1_+ESI]
  JE    @A8
  MOV   [PT4NT_],1                  { PARTNER BIDS BLACKWOOD 4NT }
  JMP   @A8

@A5_1:
  CMP   byte [BIDSEQ3_+ESI],5       { 5NT ? }
  JNE   @A8
  CMP   byte [BIDSEQ4_+ESI],0       { COMPUTER SIMULATION BID ? }
  JNE   @A8
  CMP   [F4NT_],0
  JE    @A8
  CMP   [FQASK_],6                  { 4NT(RKCB)-5D-5H(Q ASKING)-5NT ? }
  JE    @A8
  XOR   DX,DX
  MOV   DL,[NBID_]
  SUB   DX,2
  CMP   SI,DX
  JGE   @A5_1_2
  SUB   DX,2
  CMP   SI,DX
  JGE   @A5_1_4
  MOV   [F5NT_],0
  JMP   @A8

@A5_1_2:
  MOV   [F5NT_],1
  JMP   @A8

@A5_1_4:
  MOV   [F5NT_],2
  JMP   @A8

@A5_2:
  CMP   [MAJOR1_],4
  JNE   @A6
  MOV   [MAJOR1_],AL                { SET MAJOR1 }
  JMP   @A8

@A6:
  CMP   [MAJOR2_],4
  JNE   @A8
  MOV   [MAJOR2_],AL                { SET MAJOR2 }

@A8:
  CMP   AL,7                        { PASS ? }
  JE    @A10
  MOV   [BID0_],1                   { BID0 = 1 }
  MOV   AL, byte [BIDSEQ1_+ESI]
  CMP   AL,[NSIDE_]
  JE    @A10
  MOV   [BID1_],1                   { BID1 = 1 }
  CMP   byte [BIDSEQ2_+ESI],4       { NT ? }
  JNE   @A10
  MOV   [BIDNT_],1

@A10:
  MOV   AL, byte [BIDSEQ2_+ESI]
  CMP   AL,5
  JGE   @A13
  CMP   [PTPENDBL_],1
  JNE   @A11
  MOV   [PTPENDBL_],0               { RESET PTPENDBL }
  MOV   [PTPENSUIT_],7

@A11:
  MOV   AH, byte [BIDSEQ1_+ESI]
  MOV   BL, byte [BIDSEQ3_+ESI]
                                    {/ SET THE BID ONE BEFORE LAST BID /}
  MOV   BH,[LSIDE_]                 { LSIDE2=LSIDE, 4=NO SUCH BIDS }
  MOV   [LSIDE2_],BH
  MOV   BH,[LSUIT_]                 { LSUIT2=LSUIT }
  MOV   [LSUIT2_],BH
  MOV   BH,[LLEVEL_]                { LLEVEL2=LLEVEL }
  MOV   [LLEVEL2_],BH
                                    {/ SET THE LAST BID (EXCEPTING PASS, DBL, REDBL) /}
  MOV   [LSIDE_],AH                 { SET LSIDE. }
  MOV   [LSUIT_],AL                 { SET LSUIT. }
  MOV   [LLEVEL_],BL                { SET LLEVEL. }
  MOV   [DBL_],0                    { RESET DBL. }
  JMP   @A14_2

@A13:
  CMP   AL,7                        { PASS ? }
  JNE   @A13_4
  CMP   [PTPENDBL_],1
  JNE   @A14_2
  MOV   AH, byte [BIDSEQ1_+ESI]
  CMP   AH,[PSIDE_]
  JNE   @A14_2
  XOR   BX,BX
  MOV   BL,[LSUIT_]
  CMP   BL,4
  JE    @A13_2
  SHL   BX,2
  ADD   BL,AH
  CMP   byte [EBX+BSUITMN_],3
  JL    @A14_2

@A13_2:
  MOV   [PTPENDBL_],2               { PTPENDBL=2 IF PARTNER'S PENALTY PASS }
  MOV   AL,[LSUIT_]
  MOV   [PTPENSUIT_],AL
  JMP   @A14_2

@A13_4:
  CMP   AL,6                        { REDOUBLE ? }
  JE    @A14
  MOV   [DBL_],1                    { DBL = double. }
  MOV   AH, byte [BIDSEQ1_+ESI]
  MOV   [DBLSIDE_],AH

  CMP   [PTPENDBL_],2
  JE    @A14_2
  CMP   AH,[NSIDE_]
  JNE   @A13_5
  MOV   [PTPENDBL_],1               { PTPENDBL=1 IF NSIDE DOUBLES }
  JMP   @A14_2

@A13_5:
  CMP   AH,[PSIDE_]
  JNE   @A14_2
  XOR   BX,BX
  MOV   BL,[LSUIT_]
  CMP   BL,4
  JE    @A13_6
  CMP   [LLEVEL_],6
  JGE   @A13_6
  SHL   BX,2
  ADD   BL,AH
  CMP   byte [EBX+BSUITMN_],3
  JL    @A14_2

@A13_6:
  MOV   [PTPENDBL_],2               { PTPENDBL=2 IF PARTNER'S PENALTY DOUBLE }
  MOV   AL,[LSUIT_]
  MOV   [PTPENSUIT_],AL
  JMP   @A14_2

@A14:
  MOV   [DBL_],2                    { DBL = redouble. }

@A14_2:
  INC   SI
  XOR   AX,AX
  MOV   AL,[NBID_]
  CMP   SI,AX
  JGE   @A15
  JMP   @A1

 {         ***  END OF LOOP A  *** }

@A15:
  CMP   [PTPENDBL_],2
  JE    @A15_1
  MOV   [PTPENDBL_],0
  MOV   [PTPENSUIT_],7

@A15_1:
  CMP   [DBL_],1
  JNE   @A15_2
  MOV   [PENDBL_],1                 { PENDBL=1 IF PENALTY DOUBLE     }
  XOR   BX,BX                       {          OR OPP'S PENALTY PASS }
  MOV   BL,[LSUIT_]                 {        0 OTHERWISE             }
  CMP   BL,4
  JE    @A15_2
  SHL   BX,2
  ADD   BL,[DBLSIDE_]
  CMP   byte [EBX+BSUITMN_],3       { PENALTY DOUBLE ? }
  JGE   @A15_2
  XOR   BX,1
  CMP   byte [EBX+BSUITMN_],3
  JGE   @A15_2
  MOV   BL,[DBLSIDE_]
  CMP   BL,[PSIDE_]                 { PARTNER'S DOUBLE ? }
  JE    @A15_1_2
  SHL   BX,2
  MOV   AL, byte [EBX+SIDE_+1]
  CMP   [NSIDE_],AL                 { RIGHT HAND OPP DOUBLES ? }
  JNE   @A15_2                      { DOUBLE BY LHO AND RHO PASS }

@A15_1_2:
  MOV   [PENDBL_],0

 {         MODIFY OPPSUIT (TRANSFER BIDS OR TWO SUITER OVERCALL, ETC.) }

@A15_2:
  MOV   SI,3                        { SI: SUIT NO. }

@A15_3:
  CMP   byte [ESI+OPPSUIT_],0
  JNE   @A15_8
  MOV   BX,3

@A15_4:
  SHL   SI,2
  MOV   AL, byte [ESI+EBX+BSUITMN_]
  SHR   SI,2
  CMP   AL,4
  JL    @A15_6
  CMP   BL,[NSIDE_]
  JE    @A15_5
  CMP   BL,[PSIDE_]
  JE    @A15_5
  MOV   byte [ESI+OPPSUIT_],1
  JMP   @A15_6

@A15_5:
  MOV   byte [ESI+OPPSUIT_],2

@A15_6:
  DEC   BX
  JNS   @A15_4

@A15_8:
  DEC   SI
  JNS   @A15_3

 {         MODIFY BIDNT (REMOVE CONVENTIONAL NOTRUMP BID) }

  MOV   SI,3                        { SI: SUIT NO. }

@A15_11:
  CMP   byte [ESI+OPPSUIT_],2       { REAL SUIT OF OUR SIDE ? }
  JE    @A15_14
  MOV   BX,SI
  SHL   BX,2
  ADD   BL,[PSIDE_]
  CMP   byte [EBX+BSUITMN_],1
  JGE   @A15_14
  MOV   [BIDNT_],0                  { RESET BIDNT }

@A15_14:
  DEC   SI
  JNS   @A15_11

{         SET OPPARTIF=1 IF OPPONENT LAST BID IS ARTIFICIAL }

  MOV   AL,[LSIDE_]
  MOV   AH,[NSIDE_]
  SHR   AL,1
  SHR   AH,1
  CMP   AL,AH                       { LSIDE = OPPONENTS ? }
  JE    @A16

  XOR   BX,BX
  MOV   BL,[LSUIT_]
  CMP   BL,4
  JE    @A15_16
  SHL   BX,2                        { / ARTIFICIAL SUIT BID ? / }
  ADD   BL,[LSIDE_]
  CMP   byte [EBX+BSUITMN_],3       { OPPONENTS' REAL SUIT ? }
  JGE   @A16
  XOR   BX,1
  CMP   byte [EBX+BSUITMN_],3       { OPPONENTS' REAL SUIT ? }
  JGE   @A16
  MOV   [OPPARTIF_],1               { OPPARTIF=1 }
  JMP   @A16

@A15_16:
  MOV   BL,[LSIDE_]                 { / ARTIFICIAL NT BID ? / }

@A15_17:
  CMP   byte [EBX+BSUITMN_],1       { NATURAL NT ? }
  JGE   @A15_18
  MOV   SI,BX
  XOR   SI,1
  CMP   byte [ESI+BSUITMN_],1       { PARTNER'S SUIT OR PARTNER BIDS NT ? }
  JGE   @A15_18
  MOV   [OPPARTIF_],1               { OPPARTIF=1 }
  JMP   @A16

@A15_18:
  ADD   BX,4
  CMP   BX,16
  JL    @A15_17

 {    **** CHECK GERBER SEQ. 2C-2D-2N-4C, 2D-2H-2N-4C **** }

@A16:
  XOR   BX,BX
  MOV   BL,[PSIDE_]
  CMP   byte [EBX+BTPMN_],6         { BID1=1 IF BTPMN(PSIDE)>=6    }
  JL    @A16_1
  MOV   [BID1_],1
  JMP   @A16_1A

@A16_1:
  CMP   byte [EBX+BTPMN_],0         { BID1=0 IF BTPMN(PSIDE)=0 AND }
  JNE   @A16_1A                     {           BSUITMN(PSIDE,*)=0 }
  CMP   byte [EBX+BSUITMN_],0
  JNE   @A16_1A
  CMP   byte [EBX+BSUITMN_+4],0
  JNE   @A16_1A
  CMP   byte [EBX+BSUITMN_+8],0
  JNE   @A16_1A
  CMP   byte [EBX+BSUITMN_+12],0
  JNE   @A16_1A
  MOV   [BID1_],0

@A16_1A:
  CMP   [OPEN2C2D_],1               { 2C or 2D OPEN ? }
  JNE   @A16_1B
  XOR   BX,BX
  MOV   BL,[OPSIDE_]
  CMP   byte [EBX+BHCPMN_],22       { 22HCP- ? }
  JL    @A16_1B
  MOV   BH,BL
  AND   BH,2
  AND   BL,1
  XOR   BL,1
  OR    BL,BH
  XOR   BH,BH                       { BX: RESPONDER'S SIDE }
  CMP   byte [EBX+BHCPMN_],0        { NEGATIVE RESPONSE ? }
  JE    @A16_1D

@A16_1B:
  JMP   @A16_5

@A16_1D:
  MOV   [NTOPEN_],0
  XOR   SI,SI

 {         ***  LOOP A1  SI = 0, 1, ..., NBID-1  *** }

 {                          CHECK GERBER SEQ. 2C-2D-2N-4C, 2D-2H-2N-4C. }

@A16_2:
  CMP   byte [BIDSEQ2_+ESI],4
  JNE   @A16_3
  CMP   byte [BIDSEQ3_+ESI],2
  JNE   @A16_3
  MOV   [NTOPEN_],2                 { 2NT BID. }
  JMP   @A16_4

@A16_3:
  CMP   byte [BIDSEQ2_+ESI],7       { PASS ? }
  JE    @A16_3D
  CMP   [GERBER_],0
  JE    @A16_3C
  CMP   byte [BIDSEQ2_+ESI],0       { CHECK GERBER 5C }
  JNE   @A16_3B
  CMP   byte [BIDSEQ3_+ESI],5       { 5C ? }
  JNE   @A16_3B
  CMP   byte [BIDSEQ2_+ESI-2],4     { 4NT-(P)-5C ?  THIS IS AN ESCAPE TO 5C }
  JNE   @A16_3A
  CMP   byte [BIDSEQ3_+ESI-2],4
  JE    @A16_4

@A16_3A:
  MOV   [GERBER_],2
  JMP   @A16_4

@A16_3B:
  MOV   [GERBER_],3
  JMP   @A16_4

@A16_3C:
  CMP   byte [BIDSEQ2_+ESI],0
  JNE   @A16_3D
  CMP   byte [BIDSEQ3_+ESI],4       { 4C ? }
  JNE   @A16_3D
  CMP   [NTOPEN_],1
  JNE   @A16_3D
  MOV   [GERBER_],1
  JMP   @A16_4

@A16_3D:
  CMP   byte [BIDSEQ2_+ESI],7       { PASS ? }
  JNE   @A16_3E
  CMP   [NTOPEN_],0
  JE    @A16_4
  DEC   [NTOPEN_]
  JMP   @A16_4

@A16_3E:
  MOV   [NTOPEN_],0

@A16_4:
  INC   SI
  XOR   AX,AX
  MOV   AL,[NBID_]
  CMP   SI,AX
  JGE   @A16_5
  JMP   @A16_2

 {         ***  END OF LOOP A1  *** }

@A16_5:
  POP   DI
  POP   SI
  POP   DX
  POP   CX
  POP   BX
  POP   AX
  RET

 end;
end;
