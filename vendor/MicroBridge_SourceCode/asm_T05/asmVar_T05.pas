unit asmVar_T05; 

interface

var
{           Thread Local Variables List                                       }

{========== Parameters for Thread Routines ===================================}
{
            本体プログラムと各スレッド間の引数。

            本体のグローバル変数 *_THR[ThreadNumber]（Thread の数だけ用意）を
            Thread の先頭でこの引数にセットして asm_MCLOOP_BODY を呼び出し、
            終了したらグローバル変数に書き戻して Thread を終了する。          }

{ -----< IN / OUT >----- OUT is Thread 01 ONLY }

  R1SEED_T05:   word;
  R2SEED_T05:   word;
                                          { GENERATED HAND TABLE AT THE START OF TRICK. }
  NTP_T05:      array[0..3] of byte;      { These variables are basically work are for  }
  NSUITP_T05:   array[0..3,0..3] of byte; { Thread routines. But Known hands (dummy and }
  RNKP_T05:     array[0..3,0..3] of word; { player himself's) are refered from STRAT.   }

{ -----< IN / OUT >----- OUT is summarized }

  FREQP_T05, FTOP_T05,
  FMAKE_T05, FDOWN_T05,
  GAMMA_T05,
  FFINE_T05, FFTOT_T05,
  FWIN0_T05, FLOSE0_T05,
  FWINT_T05, FWIN_T05,
  FLOSE_T05, FFREQ_T05:      array[0..3,0..12] of word;    {--- Assembler Notation ---}
                                                           { array[0..12,0..3] }
  BTSUM_T05:                 word;
  ALLW0L0_T05, ALLW1L1_T05:  byte;

  NSAMPLE_T05:  word;

  NEXPECT_T05, NBRANCH_T05:  longword;    { USED FOR TIME LIMIT CHECKING. }
                                          { ONLY THREAD 01 IS OUTPUTTED.  }
{ -----< IN / WORK >----- NO OUTPUT }

  TRK_T05:      byte;                     { THE REST OF THE TRICKS AT THE END OF SEARCH }
  LEADP_T05:    byte;                     { LEAD SIDE AT THE START OF SEARCH }
  NTURN_T05:    byte;                     { TURN NO. OF THE 1ST PLAYER OF THE TRICK }
  PSUIT_T05:    array[0..3] of byte;      { PSUIT(I): SUIT NO. OF PLAYED CARD, SIDE I}
  PRNK_T05:     array[0..3] of byte;      { RANK(I):  RANK OF PLAYED CARD, SIDE I }
  BFKSIDE_T05:  array[0..3] of byte;      { KEY CARD SIDE OF CURRENT SAMPLE }

  ISERCH_T05:   byte;                     { CURRENT DEPTH OF RECURSIVE CALL }
  USEINFO_T05:  byte;

  WEHALF_T05,LEHALF_T05:     array[0..3,0..12] of word;    {--- Assembler Notation ---}
                                                           { array[0..12,0..3] }

{ -----< OUT ONLY,  Thread 01 ONLY >----- }

{ 以下のバッファエリアは基本は Thread ローカル変数であり　asm_MCLOOP_BODY　の
  先頭でクリヤする。デバッグ情報でキャッシュの情報を出力するためにスレッド 01
  のみグローバルに保存する。initp, initb, play でのグローバル変数のクリヤはそのまま。 }

  SPLAY_HIT1_T05, SPLAY_HIT2_T05, SPLAY_NOHIT_T05,
  HPLAY_HIT1_T05, HPLAY_HIT2_T05, HPLAY_NOHIT_T05,
  WLTAB_HIT1_T05, WLTAB_HIT2_T05, WLTAB_NOHIT_T05,
  BUF7_HIT1_T05, BUF7_HIT2_T05, BUF7_NOHIT_T05,
  BUF6_HIT1_T05, BUF6_HIT2_T05, BUF6_NOHIT_T05,
  BUF5_HIT1_T05, BUF5_HIT2_T05, BUF5_NOHIT_T05,
  BUF4_HIT1_T05, BUF4_HIT2_T05, BUF4_NOHIT_T05,
  BUF3_HIT1_T05, BUF3_HIT2_T05, BUF3_NOHIT_T05,
  BUF2_HIT1_T05, BUF2_HIT2_T05, BUF2_NOHIT_T05:    longword;

  BUFWLTAB1_T05:          array[0..65535,0..47]   { WLTABLE results buffer area 1 (3MB) }
                       of byte;
  BUFWLTAB2_T05:          array[0..65535,0..47]   { WLTABLE results buffer area 2 (3MB) }
                       of byte;
  BUFHPTAB1_T05:          array[0..65535,0..127]  { HPLAY results buffer area 1 (8MB) }
                       of byte;
  BUFHPTAB2_T05:          array[0..65535,0..127]  { HPLAY results buffer area 2 (8MB) }
                       of byte;
  BUFFAREA1_T05:          array[0..65535,0..63]   { SPLAY results buffer area 1 (4MB) }
                       of byte;
  BUFFAREA2_T05:          array[0..65535,0..63]   { SPLAY results buffer area 2 (4MB) }
                       of byte;


{========== Thread Local Variables ===========================================}
{
            各スレッドのローカル変数。同じ名前のグローバル変数がある。        }

{********** Local Variables for HGENP group routine ************************* }

  HAND_T05:     array[0..3,0..3] of         { HAND(I,J): GENERATED CARD HOLDING }
                word;                       {            OF SIDE I,SUIT J.      }
  AGSUITW_T05:  byte;                       { AGREED SUIT NO OF SIDE I. }
                                            { $FF=NO RKCB CONDITION     }
  OPLENCHK_T05: byte;
  NSCARD_T05:   byte;
  NSUITMN_T05:  array[0..3,0..3] of byte;
  NSUITMX_T05:  array[0..3,0..3] of byte;
  NSUITMNO_T05: array[0..3,0..3] of byte;
  HCPMN_T05:    array[0..3] of byte;
  HCPMX_T05:    array[0..3] of byte;
  VOIDR_T05:    array[0..3,0..3] of byte;
  CSTAT_T05:    array[0..3,1..13] of byte;  {--- Assembler Notation ---}
                                            { CSTAT(1..13,0..3)        }
  RHND_T05:     array[0..3,1..13] of byte;  {--- Assembler Notation ---}
                                            { RHND(1..13,0..3)         }

  HCPR_T05:     array[0..3] of byte;        { Strat ではGLOBAL変数が参照される }
  DPR_T05:      array[0..3] of byte;
  NTR_T05:      array[0..3] of byte;
  NSUITR_T05:   array[0..3,0..3] of byte;
  NHONOR_T05:   array[0..3,0..3] of byte;
  NTHONOR_T05:  array[0..3,0..3] of byte;
  RNKR_T05:     array[0..3,0..3] of word;
  NACER_T05:    array[0..3] of byte;
  NKINGR_T05:   array[0..3] of byte;
  TKINGR_T05:   array[0..3] of byte;
  TQUEENR_T05:  array[0..3] of byte;
  CFIT_T05:     word;
                                       { ===== RNDHND  WORK AREA =================== }
  SCARD_T05:    array[1..52] of byte;
  SHCPT_T05:    byte;

  SNT_T05:      array[0..3] of byte;
  DST_T05:      array[0..3] of byte;
  DSUITMN_T05:  array[0..3,0..3] of byte;
  DSUITMX_T05:  array[0..3,0..3] of byte;
  DHCPMN_T05:   array[0..3] of byte;
  DHCPMX_T05:   array[0..3] of byte;
  DSUITMNS_T05: array[0..3] of byte;
  DSUITMXS_T05: array[0..3] of byte;
  DHCPMNS_T05:  byte;
  DHCPMXS_T05:  byte;
  FLG_T05:      array[0..3] of byte;
  RNPTR_T05:    word;
  RANDN_T05:    array[1..106] of word;{ 52 words * 2 SET + 2 words (NEXT NUMBER) }
  K_T05:        byte;
  L_T05:        byte;
  KH_T05:       byte;
  DERAND_T05:   byte;
  DESIDE_T05:   word;

                                       { ===== CLHDP  WORK AREA ==================== }
  FACE_T05:     array[0..3,0..3] of byte;
  NSUITX_T05:   array[0..3,0..3] of byte;
  TSUBKQJ_T05:  array[0..3] of byte;
  CSUITW_T05:   word;

                                       { ===== HANDI  WORK AREA ==================== }
  RANKW_T05:    array[0..3,0..12] of byte; {--- Assembler Notation ---}
                                           { RANKW(0..12,0..3)        }
  HSUITW_T05:   word;

                                       { ===== HGENP  WORK AREA ==================== }
  RHNDW_T05 :   array[0..3,1..13] of byte; {--- Assembler Notation ---}
                                           { RHNDW(1..13,0..3)        }
  TPMN_T05:     array[0..3] of byte;
  TPMX_T05:     array[0..3] of byte;
  SAHDP_T05 :   word;                 { DEFFERENCE FROM GIVEN CONDITION. }
  FLAG_T05 :    byte;                 { 0 : FIND HAND ON CONDITION  }
                                      { 1: NOT FIND HAND ON CONDITION }

                                   { ===== HEVAL, SERTBL, CHKHIS, HANDO, PLYTRK  WORK AREA ========= }

  TP_T05:       array[0..3] of byte;  { TP(I):  TOTAL POINT OF SIDE I (HCP+DP)    }
  HCP_T05:      array[0..3] of byte;  { HCP(I): HIGH CARD POINTS OF SIDE I.       }
  HCP_S_T05:    array[0..3] of byte;  { HCP(I): SIMPLE HIGH CARD POINTS OF SIDE I.}
  DP_T05:       array[0..3] of byte;  { DP(I):  DISTRIBUTIONAL POINTS OF SIDE I.  }
  LEN_T05:      array[0..3,0..3] of   { LEN(I,J):  SUIT LENGTH OF SIDE I,SUIT J   }
                byte;
  STRG_T05:     array[0..3,0..3] of   { STRG(I,J): SUIT STRENGTH OF SIDE I,SUIT J.}
                byte;
  CTRLT_T05:    array[0..3,0..3] of   { CTRLT(I,J):SUIT CONTROL OF SIDE I,        }
                byte;                 {            SUIT J.(SUIT CONTRACT)         }
  CTRLN_T05:    array[0..3,0..3] of   { CTRLN(I,J):SUIT CONTROL OF SIDE I,        }
                byte;                 {            SUIT J.(NOTRUMP CONTRACT)      }

  PLYTRK_T05:   array[0..3] of byte;  { PLYTRK(I): 2*(PLAYING TRICKS) OF SIDE I }

  NSIDE_T05:    byte;                 { CURRENT BID SIDE }

  LPT_T05:      array[0..3] of byte;  { LPT(I):  LONG SUIT POINT OF SIDE I }
  APT_T05:      array[0..3] of byte;  { APT(I):  ACE POINT OF SIDE I       }
                                      { ACE=0.5, Q & J=-0.25, MAX=1, MIN=0 }
  D4333_T05:    array[0..3] of byte;
  PLYEXTRA_T05: array[0..3] of byte;

  HCPPLUS_T05:  array[0..3] of byte;
  LPPLUS_T05:   array[0..3] of byte;
  SUBKQJ_T05:   array[0..3] of byte;
  ADDHCP_T05, ADDTP_T05:   byte;

                                       { ===== SERBID  WORK AREA =================== }
  NOPBIDS_T05, OMAT_T05, OPRT_T05: byte;
  OI_T05:                          word;

                                       { ===== SERTBL  WORK AREA =================== }
  BIDTBL_T05:   array[0..19] of byte;
  ACE_T05:      array[0..3]  of byte;
  KING_T05:     array[0..3]  of byte;
  QUEEN_T05:    array[0..3]  of byte;

  SLAMZONE_T05, DIFFSOL_T05,
  SSIDE_T05,    MAT_T05,
  VL_T05,       FIT9_T05,
  DPMAX_T05,    MATMINUS_T05,
  MINOR4_T05,   NCONTROL_T05:  byte;
  FITRULE_T05:                 word;

  CHKFLG_T05:   byte;
  SHPT_T05:     byte;
                                       { ===== HEVAL  WORK AREA ==================== }
  DPMINUS_T05:               array[0..3] of byte;
  HCPSUB1_T05, TEN9_T05, TEN9_W_T05,
  NENTRY_T05, QJDBLTON_T05:  byte;
  HANDIJ_T05:                word;
  GOOD5CARD_T05:             array[0..3] of byte;

{********** Local Variables for CARDPLAY group routine ********************** }

  PTURN_T05:           byte;              { TURN NO. OF THE TARGET PLAYER TO CALCULATE }

  PLEA_T05, PLEB_T05,
  PLEC_T05, PLED_T05,
  PLEE_T05:            array[0..15] of byte; { PLE TABLE }

  PLEY_T05, PLEZ_T05:  array[0..15] of byte; { PLEZ TABLE }
  PLEY_TRP_T05,
  PLEZ_TRP_T05: byte;

  TCHECK_T05:   byte;                     { TRUMP HOLDING FLAG. 1=BOTH SIDE }

  CWINT_T05:    byte;                     { PLAYER'S TRUMP WINNERS }
  CWIN0_T05:    byte;                     { PLAYER'S QUICK WINNERS }
  CLOSE0_T05:   byte;                     { PLAYER'S QUICK LOSERS }
  PSX_T05:      byte;                     { SUIT NO. OF PLAY CARD }
  PRX_T05:      byte;                     { RANK OF PLAY CARD }

                                     { ===== BOTH FINESS SUIT INFORMATION ============= }
                                     {       DECLARER SIDE AND NOT TRUMP SUIT ONLY      }
  BFTYPE_T05:   array[0..3] of byte; { BFTYPE(I): BOTH FINESS TYPE OF SUIT I.   }
                                     { 0=NON BOTH FINESS SUIT                   }
                                     { 1=AJ-KT TYPE, 2=KT-Q9 TYPE, 3=Q9-J8 TYPE }
  BFTLEN_T05:   array[0..3] of byte; { TOTAL NUMBER OF BOTH FINESS SUIT IN DECLARER SIDE }
  BFTLENOPP_T05:array[0..3] of byte; { TOTAL NUMBER OF BOTH FINESS SUIT IN DEFENDER SIDE }
  BFKEY_T05:    array[0..3] of byte; { 0=KEY CARD SIDE IS SAME AS PREVIOUS SAMPLE }
                                     { 1=KEY CARD SIDE IS DIFFERENT FROM PREVIOUS SAMPLE }

  BFTLENW_T05, BFTLENOPPW_T05, BFTYPEW_T05:    byte;

  ORSIDE_T05,
  DFF_T05, ESIDE_T05,
  WP_T05, LP_T05,
  TDBLDMY2_T05, TDBLDMY3_T05,
  DBLDMY_T05, DBLDMY2_T05, DBLDMY3_T05,
  HFLAG_T05, HFLAG3_T05, CHNG_T05,
  CHNGFLG_T05:                                 byte;

                                       { ===== EXA INPUT DATA ====================== }

  NT_A_T05:     array[0..3] of      byte;  { HAND TABLE FOR EXB }
  NSUIT_A_T05:  array[0..3,0..3] of byte;
  RNK_A_T05:    array[0..3,0..3] of word;
  TRK_A_T05:    byte;
  LEAD_A_T05:   byte;
  TSUIT_A_T05:  byte;

  WLTB_T05:     array[0..17,0..7] of byte; {--- Assembler Notation ---}
                                           { WLTB(0..7,0..17)                }
                                           { WIN-LOSE TABLE (1)-(18)         }
                                           { WLTB(I): WIN, WIN0, WINT, WINE, }
                                           {          LOSE,LOSE0,LOSET,LOSEE }

                                       { ===== EXB INPUT DATA ====================== }

  NT_B_T05:     array[0..3] of byte;       { HAND TABLE FOR EXB }
  NSUIT_B_T05:  array[0..3,0..3] of byte;
  RNK_B_T05:    array[0..3,0..3] of word;
  TRK_B_T05:    byte;
  LEAD_B_T05:   byte;
  TSUIT_B_T05:  byte;

  LCONA_B_T05:  byte;                     { 1-LOSE RUFF BY LEAD SIDE.  0=NO, 1=YES }
  OINDEX_B_T05: longword;                 { TOP ADDRESS OF WIN-LOSE TABLE (1) }

                                       { ===== EXC INPUT DATA ====================== }

  NT_C_T05:     array[0..3] of byte;      { HAND TABLE FOR EXC }
  NSUIT_C_T05:  array[0..3,0..3] of byte;
  RNK_C_T05:    array[0..3,0..3] of word;
  TRK_C_T05:    byte;
  LEAD_C_T05:   byte;
  TSUIT_C_T05:  byte;

  TCASH_C_T05:  byte;                     { CASHED TRUMP TRICKS }
  TRP_T05:      array[0..3] of byte;      { THE REST OF THE TRUMPS }
  LCONA_C_T05:  byte;                     { 1-LOSE RUFF BY LEAD SIDE.  0=NO, 1=YES }

  LCONB_T05:    byte;                     { NUMBER OF CONTROLS LOSED BY LEAD SIDE }
  RUFFN_T05:    byte;                     { NUMBER OF THE RUFF BY NORTH }
  RUFFS_T05:    byte;                     { NUMBER OF THE RUFF BY SOUTH }
  WSUIT_C_T05:  byte;                     { WINNER SUIT NO. FOR NO-LOSE DISCARD }
                                          { 4=NO DISCARD                        }
  DSUIT_C_T05:  byte;                     { DISCARDED SUIT NO, 4=NO DISCARD     }
  OINDEX_C_T05: longword;                 { TOP ADDRESS OF WIN-LOSE TABLE (1) }
  TRUMPN_B_T05: byte;
  TRUMPS_B_T05: byte;

                                       { ===== EXPECT INPUT DATA =================== }

  NT_E_T05:     array[0..3] of byte;      { HAND TABLE FOR EXPECT }
  NSUIT_E_T05:  array[0..3,0..3] of byte;
  RNK_E_T05:    array[0..3,0..3] of word;
  TRK_E_T05:    byte;
  LEAD_E_T05:   byte;
  TSUIT_E_T05:  byte;

  LCON_T05:     byte;                     { NUMBER OF CONTROLS TO BE LOST }
  TRUMP1_T05:   array[0..3] of byte;      { NUMBER OF TRUMPS FOR RUFF     }
                                          { WHEN COUNT NS SIDE WINNERS    }
  TRUMP2_T05:   array[0..3] of byte;      { NUMBER OF TRUMPS FOR RUFF }
                                          { WHEN COUNT EW SIDE WINNERS }

  WSUIT1_T05,                             { WINNER SUIT NO. FOR NO-LOSE DISCARD }
  WSUIT2_T05:   byte;                     { 4=NO DISCARD                        }
  DSUIT1_T05,
  DSUIT2_T05:   byte;                     { DISCARDED SUIT NO, 4=NO DISCARD     }


                                       { ===== EXPECT OUTPUT DATA ================== }

  WIN_E_T05:    byte;                     { NUMBER OF WINNERS IN LEAD SIDE }
  WIN0_E_T05:   byte;                     { QUICK WINNERS }
  WINT_E_T05:   byte;                     { TRUMP WINNERS }
  WINE_E_T05:   byte;                     { BIT 0-1:NO ENTRY QUICK WINNERS }
                                          {         LESS THAN TOTAL TRICKS }
                                          { BIT 2-3:FINESS QUICK WINNERS.  }
                                          { BIT 4-5:NO ENTRY QUICK WINNERS }
                                          {         OVER TOTAL TRICKS      }
                                          {         WE0-(BIT 0-1)          }
                                          { BIT 6-7:ENTRY FACTOR(0,1,2)    }
  LOSE_E_T05:   byte;                     { NUMBER OF LOSERS IN LEAD SIDE }
  LOSE0_E_T05:  byte;                     { QUICK LOSERS }
  LOSET_E_T05:  byte;                     { TRUMP LOSERS }
  LOSEE_E_T05:  byte;                     { LOWER: QUICK LOSERS WHICH CAN NOT      }
                                          {        BE CASHED BECAUSE LACK OF ENTRY }
                                          { UPPER: POTENTIAL LOSERS }

                                       { ===== DCARD INPUT DATA ==================== }

  LOSERF_T05:   byte;                     { 0=DISCARD THE QUICK LOSERS }
                                          { 1=DISCARD THE 2ND LOSERS }
  DSIDE_T05:    byte;                     { DISCARD SIDE. 0=NS, 1=EW }
  TSUIT_D_T05:  byte;
  TRUMP_D_T05:  array[0..3] of byte;      { NUMBER OF TRUMPS FOR RUFFIN EACH SIDE }

                                       { ===== DCARD INPUT/OUTPUT DATA ============= }

  NT_D_T05:     array[0..3] of byte;      { HAND TABLE FOR DCARD }
  NSUIT_D_T05:  array[0..3,0..3] of byte;
  RNK_D_T05:    array[0..3,0..3] of word;

                                       { ===== DCARD OUTPUT DATA =================== }

  WSUIT_D_T05:  byte;                     { WINNER SUIT NO. FOR NO-LOSE DISCARD }
                                          { 4=NO DISCARD                        }
  DSUIT_D_T05:  byte;                     { DISCARDED SUIT NO, 4=NO DISCARD     }

                                       { ===== HPLAY INPUT DATA ==================== }

  NT_H_T05:     array[0..3] of byte;      { HAND TABLE FOR HPLAY }
  NSUIT_H_T05:  array[0..3,0..3] of byte;
  RNK_H_T05:    array[0..3,0..3] of word;
  TRK_H_T05:    byte;
  LEAD_H_T05:   byte;
  TSUIT_H_T05:  byte;

  WSIDE_H_T05:  byte;                     { WINNER COUNT SIDE.  0=NS, 1=EW }
  TRUMP_H_T05:  array[0..3] of byte;      { NUMBER OF TRUMPS FOR RUFFIN EACH SIDE }
  WSUIT_H_T05:  byte;                     { WINNER SUIT NO. FOR NO-LOSE DISCARD }
                                          { 4=NO DISCARD                        }
  DSUIT_H_T05:  byte;                     { DISCARDED SUIT NO, 4=NO DISCARD     }
  MUSTHRUF_H_T05: array[0..3] of byte;    { HAVE TO RUFF BY HIGH CARD }

                                       { ===== HPLAY OUTPUT DATA =================== }

  W0_H_T05:     byte;                     { NO-LOSE WINNERS }
  WE0_H_T05:    byte;                     { NO-LOSE WINNERS WHICH CAN NOT CASHED }
                                          { BECAUSE LACK OF ENTRY                }
  W0T_H_T05:    array[0..1] of byte;      { W0T(I): NO-LOSE WINNERS BY RUFF }
                                          {         IN WINNER COUNT SIDE    }
                                          { W0T(1)=N OR E, W0T(2)=S OR W    }
  W11_H_T05:    byte;                     { 1-LOSE WINNERS }
  W12_H_T05:    byte;                     { 1-LOSE WINNERS }
  LST11_H_T05:  byte;                     { ESTABLISH SUIT NO FOR W11 }
  LST12_H_T05:  byte;                     { ESTABLISH SUIT NO FOR W12 }
  LL11_H_T05:   byte;                     { LOSER TYPE FOR W11              }
                                          {-1=NEED TO CASH OPPONENT'S TRUMP.     }
                                          { 0=NO-LOSE WINNER OF OPPONENT OR RUFF }
                                          { 1= 1-LOSE WINNER                     }
                                          { 2= 2 OR MORE LOSE WINNER             }
                                          { 7=W11 IS 0.                          }
  LL12_H_T05:   byte;                     { LOSER TYPE FOR W12           }

  WS0_T05:      array[0..3] of byte;      { NO-LOSE WINNERS IN EACH SUITS }
  WS1_T05:      array[0..3] of byte;      {  1-LOSE WINNERS IN EACH SUITS }
  WS0T_T05:     array[0..3] of byte;      { NO-LOSE WINNERS BY RUFF IN EACH SUITS }
  W1T_T05:      array[0..3,0..1] of byte; {--- Assembler Notation ---}
                                          { W1T(0..1,0..3) }
                                          { W1T(J,I): 1-LOSE WINNERS BY RUFF }
                                          {           OF SUIT I.             }
                                          {           J=1: RUFF BY N OR E    }
                                          {           J=2: RUFF BY S OR W    }

  WT0_T05:      byte;                     { NO-LOSE TRUMP WINNERS }
  WT1_T05:      byte;                     {  1-LOSE TRUMP WINNERS }
  WT2_T05:      byte;                     {  2-LOSE TRUMP WINNERS }
  WT3_T05:      byte;                     {  THE REST OF THE TRUMP WINNERS }
  TRLOSE_T05:   byte;                     { NUMBER OF TRUMP SUIT LOSER }
  WR0_T05:      byte;                     { NO-LOSE TRUMP WINNERS IF NO RUFF }
  WR1_T05:      byte;                     {  1-LOSE TRUMP WINNERS IF NO RUFF }
  WR2_T05:      byte;                     {  2-LOSE TRUMP WINNERS IF NO RUFF }
  WR3_T05:      byte;                     {  THE REST OF THE TRUMP WINNERS }
  WENT_T05:     byte;                     { REMAINING ENTRY FACTOR }

  HRNT_T05:     byte;                     { NUMBER OF HIGH RUFF BY N }
  HRST_T05:     byte;                     { NUMBER OF HIGH RUFF BY S }

  WE0S1_H_T05, WE0S2_H_T05,
  WE0X1_T05, WE0X2_T05,
  TCASH_H_T05, FSWT_T05,
  WE1_H_T05, W2FLG_H_T05:     byte;

                                       { ===== SPLAY INPUT DATA ==================== }

  NT_S_T05:               word;           { NUMBER OF CARDS IN THE SUIT }
  NN_T05:                 array[0..3]     { NUMBER OF CARDS IN EACH SIDE }
                          of byte;
  RN_T05:                 array[0..3]     { CARDS HOLDING IN EACH SIDE }
                          of word;

  TRUMP_S_T05:            array[0..3]     { NUMBER OF TRUMPS IN EACH SIDE FOR RUFF }
                          of byte;
  NTRUMP_S_T05:           array[0..3]     { REAL NUMBER OF TRUMPS IN EACH SIDE }
                          of byte;
  ME0_T05:                array[0..1]     { NUMBER OF NO-LOSE ENTRY TO NORTH/SOUTH }
                          of byte;
  CLS_T05:                byte;           { CURRENT LEAD SIDE             }
                                          { 0=NORTH, 1=SOUTH, 7=OPPONENTS }
  TRS_T05:                byte;           { 0=NOT A TRUMP SUIT, 1=TRUMP SUIT }
  FINESSE_T05, FINESSW_T05:  byte;        { COUNT SWITCH OF QUICK WINNERS TAKEN BY       }
                                          { FINESS TO EAST/WEST.                          }
                                          { 1=COUNT AS FINESS QUICK WINNERS, 0=NOT COUNT }
  HRW_S_T05:              array[0..1]     { NUMBER OF HIGH TRUMPS FOR HIGH-RUFF (NS)}
                          of byte;
  OPPTOPTR_T05:           byte;           { OPPTOPTR=1 IF OPP HAS ONLY ONE TOP TRUMP }
                                          {         =0 OTHERWISE }

                                       { ===== SPLAY OUTPUT DATA =================== }

  EF1_T05:                byte;           { NEEDED ENTRY TO CASH W1 }
                                          { 0=NEED 1 ENTRY   TO NORTH   }
                                          { 1=NEED 2 ENTRIES TO NORTH   }
                                          { 2=NEED 1 ENTRY   TO SOUTH   }
                                          { 3=NEED 2 ENTRIES TO SOUTH   }
                                          { 7=NO ENTRY NEEDED.      }
  W0_S_T05:               byte;           { NO-LOSE WINNERS }
  W0T_S_T05:              array[0..1]     { NO-LOSE WINNERS BY NORTH/SOUTH'S RUFF }
                          of byte;
  E0_T05:                 array[0..1]     { USED ENTRY TO NORTH/SOUTH FOR CASH W0 }
                          of byte;
  GE0_T05:                array[0..1]     { GENERATED ENTRY TO NORTH/SOUTH }
                          of byte;
  GE0COM_T05:             byte;           { GENERATED ENTRY TO BOTH SIDE }
  EP_T05:                 byte;           { AVAILABILITY OF CURRENT LEAD SIDE }
                                          { 1=YES, 0=NO                       }
  GEP_T05:                byte;           { KEEP OF LEAD SIDE IF EP=1 }
                                          { 1=YES, 0=NO }
  W1_T05:                 byte;           { 1-LOSE WINNERS }
  W1T_S_T05:              array[0..1]     { 1-LOSE WINNERS BY NORTH/SOUTH'S RUFF }
                          of byte;
  W2_T05:                 byte;           { 2-LOSE WINNERS }
  LL1_T05:                byte;           { OPPONENT'S WINNER FOR CASH W1        }
                                          {-1=NEED TO CASH OPPONENT'S TRUMP.     }
                                          { 0=OPPONENT'S NO-LOSE WINNER OR RUFF. }
                                          { 1=            1                      }
                                          { 2=            2 OR MORE LOSE WINNER  }
                                          { 7=NO 1-LOSE WINNERS (W1=0).          }
  ET1_T05:                byte;           { NEEDED ENTRY TO ESTABLISH W1.        }
                                          { BIT 0-3: 0=NEED ONE ENTRY TO NORTH   }
                                          {          1=NEED TWO ENTRY TO NORTH   }
                                          {          2=NEED ONE ENTRY TO SOUTH   }
                                          {          3=NEED TWO ENTRY TO SOUTH   }
                                          {          7=NO ENTRY NEEDED.          }
                                          { BIT 4-7: WINNERS THAT CAN BE CASHED  }
                                          {          WITHOUT ENTRY               }
  WE0_S_T05:              byte;           { NO-LOSE WINNERS WHICH CAN NOT CASHED }
                                          { BECAUSE LACK OF ENTRY                }
  KE_T05:                 array[0..1]     { ENTRY KEEP SWITCH OF E0N/E0S. 0=NO, 1=KEEP }
                          of byte;
  TE_T05:                 array[0..1]
                          of byte;
  BL_T05:                 array[0..1]
                          of byte;
  FSW_T05:                byte;
  NHR_T05:                array[0..1]     { NUMBER OF HIGH-RUFF BY NORTH/SOUTH }
                          of byte;
  TOPW_T05, POVT_T05:     byte;

  EWRFSIDE_T05:           byte;           { RUFF SIDE NO. (2 OR 3) IF EW RUFF NS TOP WINNER }
                                          { 0 = OTHERWISE                                   }

                                       { ===== STRAT  WORK AREA ==================== }
  ALPHBETA_T05:           array[0..3,0..12] of word;
                                          {--- Assembler Notation ---}
                                          { array[0..12,0..3] }

  PLE2_T05:               array[0..8,0..15] of byte;
                                          {--- Assembler Notation ---}
                                          { PLE2(0..15,0..8) }

  FACTFLG_T05:            byte;
  CXSAVE_T05:             word;

                                       { ===== HGENP  WORK AREA ==================== }
  DEALTRIAL_T05,
  DCLSUITW_T05, KQFLAG_T05,
  CNTSIGW_T05, CNTCARDW_T05,
  CARD10_T05, CARD9_T05,
  CARD8_T05, CARD7_T05,

  HLEADW_T05, HSUIT_T05,
  XSUIT_T05, XLEADW_T05,
  XCARDW_T05, HCARDW_T05,
  K2LEADW_T05, K2CARDW_T05,
  L2LEADW_T05, L2CARDW_T05,
  ZEROTWOW_T05, AKCOUNT_T05,
  ACOUNT_T05, KQCOUNT_T05, AQTCOUNT_T05,
  QJCOUNT_T05, JTCOUNT_T05, AKTCOUNT_T05,
  JCOUNT_T05, HIGHERC_T05,
  DUMMYW_T05, PLSIDE_T05,
  MHSUIT_T05, OPPDECLS_T05,
  MHSIDEW_T05, MHCARDW_T05,
  DECLLEN_T05,
  DRPSUIT_T05, DRPSIDEW_T05,
  DRPCARD1W_T05,DRPCARD2W_T05,
  APPLYQS_T05, CNTLOOP_T05,
  SCN2_T05, SCN3_T05:               byte;

  PNACE_T05:              array[0..3] of byte;
  NACEPLY_T05:            array[0..3] of byte;
  TKINGPLY_T05:           array[0..3] of byte;
  DIFFHCP_T05:            array[0..3] of byte;

  DFACT_T05, LOOPP_T05,
  SCN_T05:                word;

                                       { ===== CMP2  WORK AREA ===================== }

  BLKA_T05, BLKB_T05,
  PTDECLS_T05, EQFLAG_T05, TRAFTCASH_T05,
  SBLKA_T05, SBLKB_T05,
  DHIGHA_T05, DHIGHB_T05,
  PSAFIN_T05, PSBFIN_T05,
  TRBOTH_T05, FINJUMP_T05,
  GA_T05, GB_T05, DFF0_T05,
  PTSIDE_T05, PTSIDE1ST_T05,
  TSHORT0_T05, TSHORT3_T05,
  ELIMIN_A_T05, ELIMIN_B_T05,
  TOPWIN_T05, ANOTHERF_T05,
  TOPWIN_A_T05, TOPWIN_B_T05,
  VOID_A_T05, VOID_B_T05,
  RUFFN_A_T05, RUFFN_B_T05,
  TFA2_T05, TFB2_T05,
  TFA_T05, TFB_T05, ENOUGHTOP_T05,
  ENOUGHTRP_T05, DEEPFIN_T05,
  HIGH1ST_T05, ALLHIGH_T05,
  AKSPLIT_T05, HCOVER_T05,
  TOPTRUMP_T05, DUCKFLG_T05:         byte;
  HCMASK_T05,
  CMPTRP1_T05, CMPTRP2_T05,
  HANDA_T05, HANDB_T05:              word;

                                       { ===== NEXTTR  WORK AREA =================== }

  SAVE_T05:   array[0..8,0..255] of byte; {--- Assembler Notation ---}
                                          { SAVE(0..255,0..8) }
                                          { SAVE[I,J]: DATA SAVE AREA        }
                                          {            FOR J-TH DEPTH SEARCH }

  SUIT2A_T05, RNK2A_T05,
  SUIT2B_T05, RNK2B_T05,
  SUIT1A_T05, RNK1A_T05,
  SUIT1B_T05, RNK1B_T05:     array[0..3] of byte;

  PLEF_T05:                  array[0..7] of byte;     { PLE TABLE WORK}

  WIN1X_T05, WINT1X_T05,
  LOSE1X_T05, LOSET1X_T05,
  WIN2X_T05, WINT2X_T05,
  LOSE2X_T05, LOSET2X_T05,
  WIN3X_T05, WINT3X_T05,
  LOSE3X_T05, LOSET3X_T05,
  WIN4X_T05, WINT4X_T05,
  LOSE4X_T05, LOSET4X_T05,
  WIN5X_T05, WINT5X_T05,
  LOSE5X_T05, LOSET5X_T05,
  PATREP_T05, TFLGF_T05,
  SBLKF_T05:                 byte;
  SIDE4TH_T05:               word;

                                       { ===== TPOST  WORK AREA ==================== }

  PRNKW_T05:                 array[0..3] of byte;
  ESTFLG_T05, NTURNLOS_T05,
  OPPMAX_T05,
  OPPMIN_T05, OPPSUM_T05,
  OPPSUMORG_T05:             byte;

                                       { ===== WLTABL  WORK AREA =================== }

  K1_T05, K2_T05, K3_T05, K4_T05,
  K5_T05, K6_T05, K7_T05, K8_T05:  longword;

                                       { ===== EXA  WORK AREA ====================== }

  TRUMP_A_T05:               array[0..3] of byte;

                                       { ===== EXB  WORK AREA ====================== }

  TRUMPE_B_T05, TRUMPW_B_T05,
  NSTMAX_B_T05, EWTMAX_B_T05,
  TCSAVE_B_T05, LOSET1_T05,
  LOSET2_T05, TRLOSEA_T05:   byte;

  MUSTHRUF_T05, LOWRUF_T05:  array[0..3] of byte;

                                       { ===== EXC  WORK AREA ====================== }

  TRUMPN_C_T05, TRUMPS_C_T05,
  TRUMPE_C_T05, TRUMPW_C_T05,
  NSTMAX_C_T05, EWTMAX_C_T05,
  RUFFE_T05, RUFFW_T05,
  TCSAVE_C_T05, WR1SAVE_T05,
  TRLOSEB_T05:                byte;

  WL_TEMP_T05:                array[0..7] of byte;

                                       { ===== EXPECT  WORK AREA =================== }

  W0REST_T05, L0REST_T05,
  L13_T05, WST13_T05, WL13_T05,
  WINT0_T05, LOSET0_T05, LOSER1_T05,
  W0B_T05, L0B_T05,
  W11_E_T05, W12_E_T05,
  LST11_E_T05, LST12_E_T05,
  LL11_E_T05, LL12_E_T05,
  L11_T05, L12_T05,
  WST11_T05, WST12_T05,
  WL11_T05, WL12_T05,
  W0A_T05, L0A_T05,
  WE0S1_E_T05, WE0S2_E_T05,
  WE0X1_E_T05, WE0X2_E_T05,
  WIN1_T05, WIN2_T05,
  LOSE1_T05, LOSE2_T05,
  LE0S1_T05, LE0S2_T05,
  LE0X1_T05, LE0X2_T05,
  WELF_T05, LELF_T05,
  LEST_T05, TPWIN_T05,
  TRKSAVE_T05, FSWTW_T05,
  FSWTL_T05, WE1_E_T05,
  LE1_T05, ATTKDECL_T05,
  ATTKSIDE_T05, CASHTRP_T05,
  W2FLG_T05, L2FLG_T05,
  TPRATT_T05, TPRDEF_T05,
  TPLATT_T05, TPLDEF_T05,
  TPMXATT_T05, TPMXATT2_T05,
  TPMXDEF_T05:             byte;
  EXALPHA_T05:             word;
  LS0_T05:                 array[0..3] of byte;

                                       { ===== DCARD  WORK AREA ==================== }

  SSIDEM_T05:   byte;                     { DISCARDED SIDE.  0=N OR E, 1=S OR W }
  NSUITM_T05:   byte;                     { NUMBER OF DISCARD }
  NWINM_T05:    byte;                     { NUMBER OF WINNER }
  LOSEM_T05:    byte;
  LOSEDM_T05:   byte;
  LOSED_T05:    byte;                     { NUMBER OF LOSERS BEFOR DISCARD }
  RUFFD_T05:    byte;                     { NUMBER OF RUFF }
  DW0_T05:      byte;                     { NUMBER OF DISCARD BEFOR RUFF }
  NSMIND_T05:   byte;
  W0ADJ_T05:    byte;
  TESTFLAG_T05: word;
  WS0_D_T05:      array[0..3] of byte;    { NO-LOSE WINNERS IN EACH SUITS }

                                       { ===== HPLAY  WORK AREA ==================== }

  CLSR_T05:     byte;                     { CURRENT LEAD SIDE AVAILABILITY }
                                          { FOR ESTABLISH 1-LOSE WINNERS   }
                                          { 0=NORTH'S LEAD IS AVAILABLE    }
                                          { 1=SOUTH'S LEAD IS AVAILABLE    }
                                          { 7=LEAD SIDE IS NOT AVAILABLE   }
  IBLK_T05:     array[0..1] of longword;
  INDEX_T05:    array[0..3] of longword;  { INDEX POINTER TO SPLAY OUTPUT PARAMETER   }
                                          { TABLE. DECENDING ORDER OF THE VALUE OF W0 }
  WSINDEX_T05:  longword;                 { INDEX POINTER TO WSUIT }
  DSINDEX_T05:  longword;                 { INDEX POINTER TO DSUIT }
  TSINDEX_T05:  longword;                 { INDEX POINTER TO TSUIT }
  ESTINDEX_T05: longword;                 { INDEX POINTER TO ESTABLISH SUIT }
  SPOUT_T05:    array[0..3,0..29] of byte;{--- Assembler Notation ---}
                                          { SPOUT(0..29,0..3) }
  E0NADJST_T05: array[0..3] of byte;
  E0SADJST_T05: array[0..3] of byte;

  BLOCK_T05:    array[0..1] of byte;
  GE0T_T05:     array[0..1] of byte;
  W0TORG_T05:   array[0..1] of byte;
  MAXRUF_T05:   array[0..1] of byte;

  ITER_T05, E0NT_T05, E0ST_T05,
  KENT_T05, KEST_T05,
  GE0COMT_T05, EPT_T05, GEPT_T05,
  CHECK_T05, CHK_T05,
  TENT_T05, TEST_T05,
  AFTERRUF_T05, TOPWT_T05,
  HRN_T05, HRS_T05,
  E0NTSUIT_T05, E0STSUIT_T05,
  FINESS_T05, WR1NOENT_T05,
  POVT1N_T05, POVT1S_T05,

  ENT1N_T05, ENT1S_T05,
  GN_T05, GS_T05, GC_T05,
  TRCASH_T05, MINW0_T05,
  POVT2N_T05, POVT2S_T05,
  SUITI_T05, TRENTN_T05, TRENTS_T05,
  HRWN_H_T05, HRWS_H_T05,
  RUFFBYE_T05, RUFFBYW_T05,
  W1TNTOT_T05, W1TSTOT_T05,
  LEAD_ORG_T05 :              byte;

  DLTRANK_T05:                word;

  BUFWPOINT_T05:             longword;
  BUFHPOINT_T05:             longword;
  BUFPOINT_T05:              longword;

  MASKW_T05, CASHFLAG_T05:   word;

  NSMAX_T05, NSMIN_T05,
  EWMAX_T05, EWMIN_T05:   byte;
  LONG_T05, SHORT_T05:    byte;           { LONG/SHORT SIDE.  0=NORTH, 1=SOUTH }
  NTRICK_T05:             byte;           { NUMBER OF TRICKS TO BE CASHED }
  CBLOCKF_T05:            byte;           { COMPLETE BLOCKING FLAG, 0=NO, 1=BLOCKING }
  BLOCKF_T05:             byte;           { WINNER BLOCKING FLAG, 0=NO, 1=BLOCKING }
  BLK2ND_T05:             byte;           { 2ND WINNER OMPLETE BLOCKING FLAG, 0=NO, 1=BLOCKING }
  EWRUFF_T05:             byte;           { NUMBER OF TRICKS UNTIL EW CAN RUFF }
  PICKUP_T05:             byte;           { 2ND LOSER PICKUP FLAG }
  W0BOTH_T05:             byte;
  W1FLAG_T05:             byte;


  NTW_T05:                array[0..2]    { 0=NUMBER OF 1ST WINNER CARD }
                          of byte;       { 1=NUMBER OF 2ND WINNER CARD }
                                        { 2=NUMBER OF 3RD WINNER CARD }
  NTL_T05:                array[0..2]   { 0=NUMBER OF 1ST LOSER  CARD }
                          of byte;      { 1=NUMBER OF 2ND LOSER  CARD }
                                        { 2=NUMBER OF 3RD LOSER  CARD }

  NTWP_T05:               array[0..3]   { 0=POINTER TO 1ST WINNER CARD (=0) }
                          of byte;      { 1=POINTER TO 2ND WINNER CARD }
                                        { 2=POINTER TO 3RD WINNER CARD }
                                        { 3=WORK AREA }
  NTLP_T05:               array[0..3]   { 0=POINTER TO 1ST LOSER  CARD (=0) }
                          of byte;      { 1=POINTER TO 2ND LOSER  CARD }
                                        { 2=POINTER TO 3RD LOSER  CARD }
                                        { 3=WORK AREA }
  NTWMASK_T05:            array[0..2]   { 0=MASK BIT OF 1ST WINNER CARD }
                          of word;      { 1=MASK BIT OF 2ND WINNER CARD }
                                        { 2=MASK BIT OF 3RD WINNER CARD }
  NTLMASK_T05:            array[0..2]   { 0=MASK BIT OF 1ST LOSER  CARD }
                          of word;      { 1=MASK BIT OF 2ND LOSER  CARD }
                                        { 2=MASK BIT OF 3RD LOSER  CARD }

  NTW1OLD_T05, NCASH_T05, NNL1SIDE_T05,
  SCASH_T05, NSMIN0_T05, EWMAX0_T05,
  HRUFF_T05, JMPI1_T05, ENTRYI1_T05,
  EV_T05, STEAL_T05, NTL1OLD_T05,
  PICKUPET_T05, RUFFSIDE_T05,
  FEFLAG_T05, DROPFLG_T05:           byte;

{********** Cache Buffer Area *********************************************** }

{ バッファエリアは基本は Thread ローカル変数であり　asm_MCLOOP_BODY　の
  先頭でクリヤする。initp, initb, play でのグローバル変数のクリヤはそのまま。 }

  BUF7AREA1_T05:          array[0..65535,0..63] {  7TH trick results buffer area 1 (4MB) }
                          of byte;
  BUF6AREA1_T05:          array[0..65535,0..63] {  8TH trick results buffer area 1 (4MB) }
                          of byte;
  BUF5AREA1_T05:          array[0..65535,0..63] {  9TH trick results buffer area 1 (4MB) }
                          of byte;
  BUF4AREA1_T05:          array[0..65535,0..63] { 10TH trick results buffer area 1 (4MB) }
                          of byte;
  BUF3AREA1_T05:          array[0..65535,0..63] { 11TH trick results buffer area 1 (4MB) }
                          of byte;
  BUF2AREA1_T05:          array[0..65535,0..63] { 12TH trick results buffer area 1 (4MB) }
                          of byte;

  BUF7AREA2_T05:          array[0..65535,0..63] {  7TH trick results buffer area 2 (4MB) }
                          of byte;
  BUF6AREA2_T05:          array[0..65535,0..63] {  8TH trick results buffer area 2 (4MB) }
                       of byte;
  BUF5AREA2_T05:          array[0..65535,0..63] {  9TH trick results buffer area 2 (4MB) }
                       of byte;
  BUF4AREA2_T05:          array[0..65535,0..63] { 10TH trick results buffer area 2 (4MB) }
                       of byte;
  BUF3AREA2_T05:          array[0..65535,0..63] { 11TH trick results buffer area 2 (4MB) }
                       of byte;
  BUF2AREA2_T05:          array[0..65535,0..63] { 12TH trick results buffer area 2 (4MB) }
                       of byte;

  BUF7POINT_T05,
  BUF6POINT_T05,
  BUF5POINT_T05,
  BUF4POINT_T05,
  BUF3POINT_T05,
  BUF2POINT_T05:          longword;

implementation
end.
