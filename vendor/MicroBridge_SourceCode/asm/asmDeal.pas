procedure deal( var ndeal, rseed1, rseed2, limitd: integer );

{***********************************************************************

  FUNCTION:  DEAL GIVEN NUMBER OF HANDS.

  INPUT:
   <RESTRICTED CONDITIONS>
    RHCPMN_[0..3], RHCPMX_[0..3],              RHCPMN(I),...  Side I
    RDPMN_[0..3],  RDPMX_[0..3],
    RTPMN_[0..3],  RTPMX_[0..3]

    RSUITMN_[0..3,0..3], RSUITMX_[0..3,0..3],  RSUITMN(I,J),...  Side I, Suit J
    RHONORMN_[0..3,0..3], RHONORMX_[0..3,0..3]
    RTHONORMN_[0..3,0..3], RTHONORMX_[0..3,0..3]

    RHCPNSMN_, RHCPNSMX_,
    RDPNSMN_,  RDPNSMX_,
    RTPNSMN_,  RTPNSMX_

    RSUITNSMN_[0..3], RSUITNSMX_[0..3]          RSUITNSMN(J),...  Suit J
    RHONORNSMN_[0..3], RHONORNSMX_[0..3]

  OUTPUT: VULT_[1..32]
          DEALERT_[1..32]
          HANDT_[1..32,0..3,0..3] (word)
          NDEALT_
          FITCOND_[1..32]       --- FITCOND(I)=0 : DEAL CONDITION SATISFIED
                                              =1 : NOT SATISFIED

 *********************************************************************** }
begin
 NDEAL_   :=ndeal;
 RSEED1_  :=rseed1;
 RSEED2_  :=rseed2;
 LIMITD_  :=limitd;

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

  MOV   AX,[NDEAL_]                 { SET NDEALT }
  MOV   [NDEALT_],AL
  MOV   [HANDN_],0

  MOV   dword [FITCOND_],$2020202   { INITIALIZE FITCOND(32) }
  MOV   dword [FITCOND_+4],$2020202
  MOV   dword [FITCOND_+8],$2020202
  MOV   dword [FITCOND_+12],$2020202
  MOV   dword [FITCOND_+16],$2020202
  MOV   dword [FITCOND_+20],$2020202
  MOV   dword [FITCOND_+24],$2020202
  MOV   dword [FITCOND_+28],$2020202

                                    {/ SET PARAMETER TO RNDHND. /}
  XOR   EAX,EAX
  MOV   dword [VOIDR_],EAX          { VOIDR(4,4)=0 }
  MOV   dword [VOIDR_+4],EAX
  MOV   dword [VOIDR_+8],EAX
  MOV   dword [VOIDR_+12],EAX
  MOV   ECX,13
  MOV   EDI,offset CSTAT_           { CSTAT(13,4)=0 }
  REP   STOSD
  XOR   EDI,EDI
  MOV   AX,[RSEED1_]
  MOV   [R1SEED_],AX
  MOV   AX,[RSEED2_]
  MOV   [R2SEED_],AX

                                    {/ SET SUIT LENGTH CONDITION FOR RNDHND /}
  MOV   [NSCARD_],13
  MOV   EAX, dword [RSUITMN_]
  MOV   dword [NSUITMN_],EAX
  MOV   EAX, dword [RSUITMN_+4]
  MOV   dword [NSUITMN_+4],EAX
  MOV   EAX, dword [RSUITMN_+8]
  MOV   dword [NSUITMN_+8],EAX
  MOV   EAX, dword [RSUITMN_+12]
  MOV   dword [NSUITMN_+12],EAX

  MOV   EAX, dword [RSUITMX_]
  MOV   dword [NSUITMX_],EAX
  MOV   EAX, dword [RSUITMX_+4]
  MOV   dword [NSUITMX_+4],EAX
  MOV   EAX, dword [RSUITMX_+8]
  MOV   dword [NSUITMX_+8],EAX
  MOV   EAX, dword [RSUITMX_+12]
  MOV   dword [NSUITMX_+12],EAX
                                    {/ SET HCP CONDITION FOR RNDHND /}
  MOV   EAX, dword [RHCPMN_]
  MOV   dword [HCPMN_],EAX
  MOV   EAX, dword [RHCPMX_]
  MOV   dword [HCPMX_],EAX
  JMP   @DEALS

 {******   LOOP A  HANDN=0,1,2,..,NDEAL-1     DEAL LOOP ********* }

@NEXTDEAL:
  CMP   [LIMITD_],1
  JE    @NEXTDEAL2
  CALL  UpdateSatisfyLabel

@NEXTDEAL2:
  MOV   AX,[HANDN_]                 {  HANDN - NDEAL >0 }
  CMP   AX,[NDEAL_]
  JL    @DEALS
  JMP   @RET

@DEALS:
  MOV   [FLAG_],0                   { INITIALIZE }
  MOV   [LOOPN_],0
  MOV   DI,[HANDN_]
  MOV   [SAHDP1_],$7FFF
  MOV   SI,DI
  CMP   SI,16
  JL    @DEALS1
  SUB   SI,16

@DEALS1:
  MOV   CH, byte [ESI+NVULT_]
  MOV   byte [EDI+VULT_],CH         { SET VULNERABILITY }
  MOV   DX,[HANDN_]
  AND   DX,$3
  SHL   DX,2
  MOV   CL,DL
  MOV   AX,[DEALSIDE_]
  SHR   AX,CL
  AND   AX,$F
  MOV   byte [EDI+DEALERT_],AL           { SET DEALER SIDE NO.TABLE }

 {******   LOOP B  LOOPN=1,2,..,LIMITD     SEARCH TRIAL LOOP ********* }

@NEXTTRY:
  INC   [LOOPN_]
  MOV   EAX,[LOOPN_]
  CMP   EAX,[LIMITD_]
  JLE   @LOOP0
  JMP   @MAKEHAND

@LOOP0:
  CALL  asm_RNDHND
  MOV   [OPENSIDE_],4
  MOV   [AGSUITW_],$FF
  CALL  asm_CLHDP

  XOR   CX,CX                       { CX: DIFFERENCE FACTOR FROM GIVEN CONDITION. }

                                    {===== CHECK EACH SIDE CONDITIONS =====}
  MOV   SI,3

 {******   LOOP C  SI=3,2,1,0  (SIDE LOOP) ********* }

@SIDE1:

  MOV   BX,12

 {******   LOOP D  BX=12,8,4,0  (SUIT LOOP) ********* }

@SUIT1:                             {/ CHECK SUIT LENGTH CONDITION /}
  MOV   AL, byte [ESI+EBX+NSUITR_]
  CMP   AL, byte [ESI+EBX+RSUITMN_]
  JL    @SUIT2
  CMP   AL, byte [ESI+EBX+RSUITMX_]
  JLE   @SUIT3
  SUB   AL, byte [ESI+EBX+RSUITMX_]
  XOR   AH,AH
  SHL   AX,1
  ADD   CX,AX                       { CX : 2*(NSUITR-RSUITMX) }
  JMP   @SUIT3

@SUIT2:
  MOV   DL, byte [ESI+EBX+RSUITMN_]
  SUB   DL,AL
  XOR   DH,DH
  SHL   DX,1
  ADD   CX,DX                       { CX : 2*(RSUITMN-NSUITR) }

@SUIT3:                             {/ CHECK HONORS CONDITION /}
  MOV   AL, byte [ESI+EBX+NHONOR_]
  CMP   AL, byte [ESI+EBX+RHONORMN_]
  JL    @SUIT4
  CMP   AL, byte [ESI+EBX+RHONORMX_]
  JLE   @SUIT5
  SUB   AL, byte [ESI+EBX+RHONORMX_]
  XOR   AH,AH
  ADD   CX,AX                       { CX : NHONOR-RHONORMX }
  JMP   @SUIT5

@SUIT4:
  MOV   DL, byte [ESI+EBX+RHONORMN_]
  SUB   DL,AL
  XOR   DH,DH
  ADD   CX,DX                       { CX : RHONORMN-NHONOR }

@SUIT5:                             {/ CHECK TOP HONORS CONDITION /}
  MOV   AL, byte [ESI+EBX+NTHONOR_]
  CMP   AL, byte [ESI+EBX+RTHONORMN_]
  JL    @SUIT6
  CMP   AL, byte [ESI+EBX+RTHONORMX_]
  JLE   @SUIT7
  SUB   AL, byte [ESI+EBX+RTHONORMX_]
  XOR   AH,AH
  ADD   CX,AX                       { CX : NTHONOR-RTHONORMX }
  JMP   @SUIT7

@SUIT6:
  MOV   DL, byte [ESI+EBX+RTHONORMN_]
  SUB   DL,AL
  XOR   DH,DH
  ADD   CX,DX                       { CX : RTHONORMN-NTHONOR }

@SUIT7:
  SUB   BX,4
  JNS   @SUIT1

 {  *****  END OF LOOP D  *************************** }

                                    { / CHECK HCP CONDITION / }
  MOV   AL, byte [ESI+HCPR_]
  CMP   AL, byte [ESI+RHCPMN_]
  JL    @HCP2
  CMP   AL, byte [ESI+RHCPMX_]
  JLE   @HCP3
  SUB   AL, byte [ESI+RHCPMX_]
  XOR   AH,AH
  ADD   CX,AX                       { CX : HCPR-RHCPMX }
  JMP   @HCP3

@HCP2:
  MOV   DL, byte [ESI+RHCPMN_]
  SUB   DL,AL
  XOR   DH,DH
  ADD   CX,DX                       { CX : RHCPMN-HCPR) }

@HCP3:                              { / CHECK DP CONDITION / }
  MOV   AL, byte [ESI+DPR_]
  CMP   AL,0
  JE    @DP1
  DEC   AL                          { DP=DPR-1 IF DPR>0 }

@DP1:
  CMP   AL, byte [ESI+RDPMN_]
  JL    @DP2
  CMP   AL, byte [ESI+RDPMX_]
  JLE   @DP3
  SUB   AL, byte [ESI+RDPMX_]
  XOR   AH,AH
  ADD   CX,AX                       { CX : DPR-RDPMX }
  JMP   @DP3

@DP2:
  MOV   DL, byte [ESI+RDPMN_]
  SUB   DL,AL
  XOR   DH,DH
  ADD   CX,DX                       { CX : RDPMN-DPR) }

@DP3:                               { / CHECK TP CONDITION / }
  MOV   AL, byte [ESI+DPR_]
  CMP   AL,0
  JE    @TP1
  DEC   AL                          { DP=DPR-1 IF DPR>0 }

@TP1:
  ADD   AL, byte [ESI+HCPR_]
  CMP   AL, byte [ESI+RTPMN_]
  JL    @TP2
  CMP   AL, byte [ESI+RTPMX_]
  JLE   @TP3
  SUB   AL, byte [ESI+RTPMX_]
  XOR   AH,AH
  ADD   CX,AX                       { CX : (DPR+HCPR)-RTPMX }
  JMP   @TP3

@TP2:
  MOV   DL, byte [ESI+RTPMN_]
  SUB   DL,AL
  XOR   DH,DH
  ADD   CX,DX                       { CX : RTPMN-(DPR+HCPR) }

@TP3:
  DEC   SI
  JNS   @SIDE1

 {  *****  END OF LOOP C  *************************** }

                                    {===== CHECK NS TOTAL CONDITIONS =====}
  MOV   BX,12
  MOV   SI,3

 {******   LOOP E  SI=3,2,1,0,  BX=12,8,4,0  (SUIT LOOP) ********* }

@SUITNS1:                           {/ CHECK SUIT LENGTH CONDITION /}
  MOV   AL, byte [EBX+NSUITR_]
  ADD   AL, byte [EBX+NSUITR_+1]
  CMP   AL, byte [ESI+RSUITNSMN_]
  JL    @SUITNS2
  CMP   AL, byte [ESI+RSUITNSMX_]
  JLE   @SUITNS3
  SUB   AL, byte [ESI+RSUITNSMX_]
  XOR   AH,AH
  SHL   AX,1
  ADD   CX,AX                       { CX : 2*((NSUITR(N)+NSUITR(S))-RSUITNSMX) }
  JMP   @SUITNS3

@SUITNS2:
  MOV   DL, byte [ESI+RSUITNSMN_]
  SUB   DL,AL
  XOR   DH,DH
  SHL   DX,1
  ADD   CX,DX                       { CX : 2*(RSUITNSMN-(NSUITR(N)+NSUITR(S))) }

@SUITNS3:                           {/ CHECK HONORS CONDITION /}
  MOV   AL, byte [EBX+NHONOR_]
  ADD   AL, byte [EBX+NHONOR_+1]
  CMP   AL, byte [ESI+RHONORNSMN_]
  JL    @SUITNS4
  CMP   AL, byte [ESI+RHONORNSMX_]
  JLE   @SUITNS5
  SUB   AL, byte [ESI+RHONORNSMX_]
  XOR   AH,AH
  ADD   CX,AX                       { CX : (NHONOR(N)+NHONOR(S))-RHONORNSMX }
  JMP   @SUITNS5

@SUITNS4:
  MOV   DL, byte [ESI+RHONORNSMN_]
  SUB   DL,AL
  XOR   DH,DH
  ADD   CX,DX                       { CX : RHONORNSMN-(NHONOR(N)+NHONOR(S)) }

@SUITNS5:                           {/ CHECK TOP HONORS CONDITION /}
  MOV   AL, byte [EBX+NTHONOR_]
  ADD   AL, byte [EBX+NTHONOR_+1]
  CMP   AL, byte [ESI+RTHONORNSMN_]
  JL    @SUITNS6
  CMP   AL, byte [ESI+RTHONORNSMX_]
  JLE   @SUITNS7
  SUB   AL, byte [ESI+RTHONORNSMX_]
  XOR   AH,AH
  ADD   CX,AX                       { CX : (NTHONOR(N)+NTHONOR(S))-RTHONORNSMX }
  JMP   @SUITNS7

@SUITNS6:
  MOV   DL, byte [ESI+RTHONORNSMN_]
  SUB   DL,AL
  XOR   DH,DH
  ADD   CX,DX                       { CX : RTHONORNSMN-(NTHONOR(N)+NTHONOR(S)) }

@SUITNS7:
  SUB   BX,4
  DEC   SI
  JNS   @SUITNS1

 {  *****  END OF LOOP E  *************************** }

                                    { / CHECK NS HCP CONDITION / }
  MOV   AL, byte [HCPR_]
  ADD   AL, byte [HCPR_+1]
  CMP   AL, byte [RHCPNSMN_]
  JL    @HCPNS2
  CMP   AL, byte [RHCPNSMX_]
  JLE   @HCPNS3
  SUB   AL, byte [RHCPNSMX_]
  XOR   AH,AH
  ADD   CX,AX                       { CX : (HCPR(N)+HCPR(S))-RHCPNSMX }
  JMP   @HCPNS3

@HCPNS2:
  MOV   DL, byte [RHCPNSMN_]
  SUB   DL,AL
  XOR   DH,DH
  ADD   CX,DX                       { CX : RHCPNSMN-(HCPR(N)+HCPR(S)) }

@HCPNS3:                            { / CHECK NS DP CONDITION / }
  MOV   AL, byte [DPR_]
  CMP   AL,0
  JE    @DPNS0
  DEC   AL                          { DP(N)=DPR(N)-1 IF DPR(N)>0 }

@DPNS0:
  MOV   AH, byte [DPR_+1]
  CMP   AH,0
  JE    @DPNS1
  DEC   AH                          { DP(S)=DPR(S)-1 IF DPR(S)>0 }

@DPNS1:
  ADD   AL,AH
  CMP   AL, byte [RDPNSMN_]
  JL    @DPNS2
  CMP   AL, byte [RDPNSMX_]
  JLE   @DPNS3
  SUB   AL, byte [RDPNSMX_]
  XOR   AH,AH
  ADD   CX,AX                       { CX : (DPR(N)+DPR(S))-RDPNSMX }
  JMP   @DPNS3

@DPNS2:
  MOV   DL, byte [RDPNSMN_]
  SUB   DL,AL
  XOR   DH,DH
  ADD   CX,DX                       { CX : RDPNSMN-(NDPR(N)+NDPR(S)) }

@DPNS3:                             { / CHECK NS TP CONDITION / }
  MOV   AL, byte [DPR_]
  CMP   AL,0
  JE    @TPNS0
  DEC   AL                          { DP(N)=DPR(N)-1 IF DPR(N)>0 }

@TPNS0:
  MOV   AH, byte [DPR_+1]
  CMP   AH,0
  JE    @TPNS1
  DEC   AH                          { DP(N)=DPR(N)-1 IF DPR(N)>0 }

@TPNS1:
  ADD   AL,AH
  ADD   AL, byte [HCPR_]
  ADD   AL, byte [HCPR_+1]
  CMP   AL, byte [RTPNSMN_]
  JL    @TPNS2
  CMP   AL, byte [RTPNSMX_]
  JLE   @CHECKDFF
  SUB   AL, byte [RTPNSMX_]
  XOR   AH,AH
  ADD   CX,AX                       { CX : (DPR(N)+HCPR(N)+DPR(S)+HCPR(S))-RTPNSMX }
  JMP   @CHECKDFF

@TPNS2:
  MOV   DL, byte [RTPNSMN_]
  SUB   DL,AL
  XOR   DH,DH
  ADD   CX,DX                       { CX : RTPNSMN-(DPR(N)+HCPR(N)+DPR(S)+HCPR(S)) }


 { ******  CHECK TOTAL CONDITION  ******* }

@CHECKDFF:
  CMP   CX,0                        { DIFFERENCE FACTOR = 0 ? }
  JE    @FOUND

  CMP   CX,[SAHDP1_]                { CX > MINIMUM DIFFERENCE FACTOR }
  JL    @CHANGE
  JMP   @NEXTTRY

@CHANGE:
  XCHG  CX,[SAHDP1_]
  MOV   [FLAG_],1
  MOV   ESI,offset RHND_             { RHNDW(13,4) <- RHND(13,4) }
  MOV   EDI,offset RHNDW_
  MOV   ECX,13
  REP   MOVSD
  XOR   ESI,ESI
  XOR   EDI,EDI
  JMP   @NEXTTRY

 {  *****  END OF LOOP B  ********************************************* }

@FOUND:
  MOV   [FLAG_],0                   { ** FIND HAND ON CONDITION ** }
  JMP   @MAKEHAND2

 {  *****  END OF LOOP A  ********************************************* }

@MAKEHAND:
  MOV   ESI,offset RHNDW_           { RHND(13,4) <- RHNDW(13,4) }
  MOV   EDI,offset RHND_
  MOV   ECX,13
  REP   MOVSD
  XOR   EDI,EDI
  XOR   ESI,ESI

@MAKEHAND2:
  MOV   [OPENSIDE_],4
  MOV   [AGSUITW_],$FF
  CALL  asm_CLHDP
  CALL  asm_HANDI

  MOV   DI,[HANDN_]
  SAL   EDI,5
  ADD   EDI,offset HANDT_                  { HANDT DATA TABLE ADDRESS }
  MOV   ESI,offset RNKR_
 {                                  HANDT(J,I) <- RNKR(I,J)  (CHANG SUFIX) }
  MOV   AX, word [ESI]
  MOV   word [EDI],AX
  MOV   AX, word [ESI+2]
  MOV   word [EDI+8],AX
  MOV   AX, word [ESI+4]
  MOV   word [EDI+16],AX
  MOV   AX, word [ESI+6]
  MOV   word [EDI+24],AX

  MOV   AX, word [ESI+8]
  MOV   word [EDI+2],AX
  MOV   AX, word [ESI+10]
  MOV   word [EDI+10],AX
  MOV   AX, word [ESI+12]
  MOV   word [EDI+18],AX
  MOV   AX, word [ESI+14]
  MOV   word [EDI+26],AX

  MOV   AX, word [ESI+16]
  MOV   word [EDI+4],AX
  MOV   AX, word [ESI+18]
  MOV   word [EDI+12],AX
  MOV   AX, word [ESI+20]
  MOV   word [EDI+20],AX
  MOV   AX, word [ESI+22]
  MOV   word [EDI+28],AX

  MOV   AX, word [ESI+24]
  MOV   word [EDI+6],AX
  MOV   AX, word [ESI+26]
  MOV   word [EDI+14],AX
  MOV   AX, word [ESI+28]
  MOV   word [EDI+22],AX
  MOV   AX, word [ESI+30]
  MOV   word [EDI+30],AX
  XOR   ESI,ESI
  XOR   EDI,EDI

@NEXT1:
  MOV   BX,[HANDN_]
  INC   [HANDN_]
  MOV   AL,[FLAG_]
  MOV   byte [FITCOND_+EBX],AL
  JMP   @NEXTDEAL

@RET:
  POP   ES                        { Recover EBX,ESI,EDI,EBP,ES }
  POP   EBP                       { when called from Pascal }
  POP   EDI
  POP   ESI
  POP   EBX
  POPFD
 end;

 ndeal   :=NDEAL_;
 rseed1  :=R1SEED_;               { Set next random number }
 rseed2  :=R2SEED_;
 limitd  :=LIMITD_;
end;
