unit asmVar_T02; 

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

  R1SEED_T02:   word;
  R2SEED_T02:   word;
                                          { GENERATED HAND TABLE AT THE START OF TRICK. }
  NTP_T02:      array[0..3] of byte;      { These variables are basically work are for  }
  NSUITP_T02:   array[0..3,0..3] of byte; { Thread routines. But Known hands (dummy and }
  RNKP_T02:     array[0..3,0..3] of word; { player himself's) are refered from STRAT.   }

{ -----< IN / OUT >----- OUT is summarized }

  FREQP_T02, FTOP_T02,
  FMAKE_T02, FDOWN_T02,
  GAMMA_T02,
  FFINE_T02, FFTOT_T02,
  FWIN0_T02, FLOSE0_T02,
  FWINT_T02, FWIN_T02,
  FLOSE_T02, FFREQ_T02:      array[0..3,0..12] of word;    {--- Assembler Notation ---}
                                                           { array[0..12,0..3] }
  BTSUM_T02:                 word;
  ALLW0L0_T02, ALLW1L1_T02:  byte;

  NSAMPLE_T02:  word;

  NEXPECT_T02, NBRANCH_T02:  longword;    { USED FOR TIME LIMIT CHECKING. }
                                          { ONLY THREAD 01 IS OUTPUTTED.  }
{ -----< IN / WORK >----- NO OUTPUT }

  TRK_T02:      byte;                     { THE REST OF THE TRICKS AT THE END OF SEARCH }
  LEADP_T02:    byte;                     { LEAD SIDE AT THE START OF SEARCH }
  NTURN_T02:    byte;                     { TURN NO. OF THE 1ST PLAYER OF THE TRICK }
  PSUIT_T02:    array[0..3] of byte;      { PSUIT(I): SUIT NO. OF PLAYED CARD, SIDE I}
  PRNK_T02:     array[0..3] of byte;      { RANK(I):  RANK OF PLAYED CARD, SIDE I }
  BFKSIDE_T02:  array[0..3] of byte;      { KEY CARD SIDE OF CURRENT SAMPLE }

  ISERCH_T02:   byte;                     { CURRENT DEPTH OF RECURSIVE CALL }
  USEINFO_T02:  byte;

  WEHALF_T02,LEHALF_T02:     array[0..3,0..12] of word;    {--- Assembler Notation ---}
                                                           { array[0..12,0..3] }

{ -----< OUT ONLY,  Thread 01 ONLY >----- }

{ 以下のバッファエリアは基本は Thread ローカル変数であり　asm_MCLOOP_BODY　の
  先頭でクリヤする。デバッグ情報でキャッシュの情報を出力するためにスレッド 01
  のみグローバルに保存する。initp, initb, play でのグローバル変数のクリヤはそのまま。 }

  SPLAY_HIT1_T02, SPLAY_HIT2_T02, SPLAY_NOHIT_T02,
  HPLAY_HIT1_T02, HPLAY_HIT2_T02, HPLAY_NOHIT_T02,
  WLTAB_HIT1_T02, WLTAB_HIT2_T02, WLTAB_NOHIT_T02,
  BUF7_HIT1_T02, BUF7_HIT2_T02, BUF7_NOHIT_T02,
  BUF6_HIT1_T02, BUF6_HIT2_T02, BUF6_NOHIT_T02,
  BUF5_HIT1_T02, BUF5_HIT2_T02, BUF5_NOHIT_T02,
  BUF4_HIT1_T02, BUF4_HIT2_T02, BUF4_NOHIT_T02,
  BUF3_HIT1_T02, BUF3_HIT2_T02, BUF3_NOHIT_T02,
  BUF2_HIT1_T02, BUF2_HIT2_T02, BUF2_NOHIT_T02:    longword;

  BUFWLTAB1_T02:          array[0..65535,0..47]   { WLTABLE results buffer area 1 (3MB) }
                       of byte;
  BUFWLTAB2_T02:          array[0..65535,0..47]   { WLTABLE results buffer area 2 (3MB) }
                       of byte;
  BUFHPTAB1_T02:          array[0..65535,0..127]  { HPLAY results buffer area 1 (8MB) }
                       of byte;
  BUFHPTAB2_T02:          array[0..65535,0..127]  { HPLAY results buffer area 2 (8MB) }
                       of byte;
  BUFFAREA1_T02:          array[0..65535,0..63]   { SPLAY results buffer area 1 (4MB) }
                       of byte;
  BUFFAREA2_T02:          array[0..65535,0..63]   { SPLAY results buffer area 2 (4MB) }
                       of byte;


{========== Thread Local Variables ===========================================}
{
            各スレッドのローカル変数。同じ名前のグローバル変数がある。        }

{********** Local Variables for HGENP group routine ************************* }

  HAND_T02:     array[0..3,0..3] of         { HAND(I,J): GENERATED CARD HOLDING }
                word;                       {            OF SIDE I,SUIT J.      }
  AGSUITW_T02:  byte;                       { AGREED SUIT NO OF SIDE I. }
                                            { $FF=NO RKCB CONDITION     }
  OPLENCHK_T02: byte;
  NSCARD_T02:   byte;
  NSUITMN_T02:  array[0..3,0..3] of byte;
  NSUITMX_T02:  array[0..3,0..3] of byte;
  NSUITMNO_T02: array[0..3,0..3] of byte;
  HCPMN_T02:    array[0..3] of byte;
  HCPMX_T02:    array[0..3] of byte;
  VOIDR_T02:    array[0..3,0..3] of byte;
  CSTAT_T02:    array[0..3,1..13] of byte;  {--- Assembler Notation ---}
                                            { CSTAT(1..13,0..3)        }
  RHND_T02:     array[0..3,1..13] of byte;  {--- Assembler Notation ---}
                                            { RHND(1..13,0..3)         }

  HCPR_T02:     array[0..3] of byte;        { Strat ではGLOBAL変数が参照される }
  DPR_T02:      array[0..3] of byte;
  NTR_T02:      array[0..3] of byte;
  NSUITR_T02:   array[0..3,0..3] of byte;
  NHONOR_T02:   array[0..3,0..3] of byte;
  NTHONOR_T02:  array[0..3,0..3] of byte;
  RNKR_T02:     array[0..3,0..3] of word;
  NACER_T02:    array[0..3] of byte;
  NKINGR_T02:   array[0..3] of byte;
  TKINGR_T02:   array[0..3] of byte;
  TQUEENR_T02:  array[0..3] of byte;
  CFIT_T02:     word;
                                       { ===== RNDHND  WORK AREA =================== }
  SCARD_T02:    array[1..52] of byte;
  SHCPT_T02:    byte;

  SNT_T02:      array[0..3] of byte;
  DST_T02:      array[0..3] of byte;
  DSUITMN_T02:  array[0..3,0..3] of byte;
  DSUITMX_T02:  array[0..3,0..3] of byte;
  DHCPMN_T02:   array[0..3] of byte;
  DHCPMX_T02:   array[0..3] of byte;
  DSUITMNS_T02: array[0..3] of byte;
  DSUITMXS_T02: array[0..3] of byte;
  DHCPMNS_T02:  byte;
  DHCPMXS_T02:  byte;
  FLG_T02:      array[0..3] of byte;
  RNPTR_T02:    word;
  RANDN_T02:    array[1..106] of word;{ 52 words * 2 SET + 2 words (NEXT NUMBER) }
  K_T02:        byte;
  L_T02:        byte;
  KH_T02:       byte;
  DERAND_T02:   byte;
  DESIDE_T02:   word;

                                       { ===== CLHDP  WORK AREA ==================== }
  FACE_T02:     array[0..3,0..3] of byte;
  NSUITX_T02:   array[0..3,0..3] of byte;
  TSUBKQJ_T02:  array[0..3] of byte;
  CSUITW_T02:   word;

                                       { ===== HANDI  WORK AREA ==================== }
  RANKW_T02:    array[0..3,0..12] of byte; {--- Assembler Notation ---}
                                           { RANKW(0..12,0..3)        }
  HSUITW_T02:   word;

                                       { ===== HGENP  WORK AREA ==================== }
  RHNDW_T02 :   array[0..3,1..13] of byte; {--- Assembler Notation ---}
                                           { RHNDW(1..13,0..3)        }
  TPMN_T02:     array[0..3] of byte;
  TPMX_T02:     array[0..3] of byte;
  SAHDP_T02 :   word;                 { DEFFERENCE FROM GIVEN CONDITION. }
  FLAG_T02 :    byte;                 { 0 : FIND HAND ON CONDITION  }
                                      { 1: NOT FIND HAND ON CONDITION }

                                   { ===== HEVAL, SERTBL, CHKHIS, HANDO, PLYTRK  WORK AREA ========= }

  TP_T02:       array[0..3] of byte;  { TP(I):  TOTAL POINT OF SIDE I (HCP+DP)    }
  HCP_T02:      array[0..3] of byte;  { HCP(I): HIGH CARD POINTS OF SIDE I.       }
  HCP_S_T02:    array[0..3] of byte;  { HCP(I): SIMPLE HIGH CARD POINTS OF SIDE I.}
  DP_T02:       array[0..3] of byte;  { DP(I):  DISTRIBUTIONAL POINTS OF SIDE I.  }
  LEN_T02:      array[0..3,0..3] of   { LEN(I,J):  SUIT LENGTH OF SIDE I,SUIT J   }
                byte;
  STRG_T02:     array[0..3,0..3] of   { STRG(I,J): SUIT STRENGTH OF SIDE I,SUIT J.}
                byte;
  CTRLT_T02:    array[0..3,0..3] of   { CTRLT(I,J):SUIT CONTROL OF SIDE I,        }
                byte;                 {            SUIT J.(SUIT CONTRACT)         }
  CTRLN_T02:    array[0..3,0..3] of   { CTRLN(I,J):SUIT CONTROL OF SIDE I,        }
                byte;                 {            SUIT J.(NOTRUMP CONTRACT)      }

  PLYTRK_T02:   array[0..3] of byte;  { PLYTRK(I): 2*(PLAYING TRICKS) OF SIDE I }

  NSIDE_T02:    byte;                 { CURRENT BID SIDE }

  LPT_T02:      array[0..3] of byte;  { LPT(I):  LONG SUIT POINT OF SIDE I }
  APT_T02:      array[0..3] of byte;  { APT(I):  ACE POINT OF SIDE I       }
                                      { ACE=0.5, Q & J=-0.25, MAX=1, MIN=0 }
  D4333_T02:    array[0..3] of byte;
  PLYEXTRA_T02: array[0..3] of byte;

  HCPPLUS_T02:  array[0..3] of byte;
  LPPLUS_T02:   array[0..3] of byte;
  SUBKQJ_T02:   array[0..3] of byte;
  ADDHCP_T02, ADDTP_T02:   byte;

                                       { ===== SERBID  WORK AREA =================== }
  NOPBIDS_T02, OMAT_T02, OPRT_T02: byte;
  OI_T02:                          word;

                                       { ===== SERTBL  WORK AREA =================== }
  BIDTBL_T02:   array[0..19] of byte;
  ACE_T02:      array[0..3]  of byte;
  KING_T02:     array[0..3]  of byte;
  QUEEN_T02:    array[0..3]  of byte;

  SLAMZONE_T02, DIFFSOL_T02,
  SSIDE_T02,    MAT_T02,
  VL_T02,       FIT9_T02,
  DPMAX_T02,    MATMINUS_T02,
  MINOR4_T02,   NCONTROL_T02:  byte;
  FITRULE_T02:                 word;

  CHKFLG_T02:   byte;
  SHPT_T02:     byte;
                                       { ===== HEVAL  WORK AREA ==================== }
  DPMINUS_T02:               array[0..3] of byte;
  HCPSUB1_T02, TEN9_T02, TEN9_W_T02,
  NENTRY_T02, QJDBLTON_T02:  byte;
  HANDIJ_T02:                word;
  GOOD5CARD_T02:             array[0..3] of byte;

{********** Local Variables for CARDPLAY group routine ********************** }

  PTURN_T02:           byte;              { TURN NO. OF THE TARGET PLAYER TO CALCULATE }

  PLEA_T02, PLEB_T02,
  PLEC_T02, PLED_T02,
  PLEE_T02:            array[0..15] of byte; { PLE TABLE }

  PLEY_T02, PLEZ_T02:  array[0..15] of byte; { PLEZ TABLE }
  PLEY_TRP_T02,
  PLEZ_TRP_T02: byte;

  TCHECK_T02:   byte;                     { TRUMP HOLDING FLAG. 1=BOTH SIDE }

  CWINT_T02:    byte;                     { PLAYER'S TRUMP WINNERS }
  CWIN0_T02:    byte;                     { PLAYER'S QUICK WINNERS }
  CLOSE0_T02:   byte;                     { PLAYER'S QUICK LOSERS }
  PSX_T02:      byte;                     { SUIT NO. OF PLAY CARD }
  PRX_T02:      byte;                     { RANK OF PLAY CARD }

                                     { ===== BOTH FINESS SUIT INFORMATION ============= }
                                     {       DECLARER SIDE AND NOT TRUMP SUIT ONLY      }
  BFTYPE_T02:   array[0..3] of byte; { BFTYPE(I): BOTH FINESS TYPE OF SUIT I.   }
                                     { 0=NON BOTH FINESS SUIT                   }
                                     { 1=AJ-KT TYPE, 2=KT-Q9 TYPE, 3=Q9-J8 TYPE }
  BFTLEN_T02:   array[0..3] of byte; { TOTAL NUMBER OF BOTH FINESS SUIT IN DECLARER SIDE }
  BFTLENOPP_T02:array[0..3] of byte; { TOTAL NUMBER OF BOTH FINESS SUIT IN DEFENDER SIDE }
  BFKEY_T02:    array[0..3] of byte; { 0=KEY CARD SIDE IS SAME AS PREVIOUS SAMPLE }
                                     { 1=KEY CARD SIDE IS DIFFERENT FROM PREVIOUS SAMPLE }

  BFTLENW_T02, BFTLENOPPW_T02, BFTYPEW_T02:    byte;

  ORSIDE_T02,
  DFF_T02, ESIDE_T02,
  WP_T02, LP_T02,
  TDBLDMY2_T02, TDBLDMY3_T02,
  DBLDMY_T02, DBLDMY2_T02, DBLDMY3_T02,
  HFLAG_T02, HFLAG3_T02, CHNG_T02,
  CHNGFLG_T02:                                 byte;

                                       { ===== EXA INPUT DATA ====================== }

  NT_A_T02:     array[0..3] of      byte;  { HAND TABLE FOR EXB }
  NSUIT_A_T02:  array[0..3,0..3] of byte;
  RNK_A_T02:    array[0..3,0..3] of word;
  TRK_A_T02:    byte;
  LEAD_A_T02:   byte;
  TSUIT_A_T02:  byte;

  WLTB_T02:     array[0..17,0..7] of byte; {--- Assembler Notation ---}
                                           { WLTB(0..7,0..17)                }
                                           { WIN-LOSE TABLE (1)-(18)         }
                                           { WLTB(I): WIN, WIN0, WINT, WINE, }
                                           {          LOSE,LOSE0,LOSET,LOSEE }

                                       { ===== EXB INPUT DATA ====================== }

  NT_B_T02:     array[0..3] of byte;       { HAND TABLE FOR EXB }
  NSUIT_B_T02:  array[0..3,0..3] of byte;
  RNK_B_T02:    array[0..3,0..3] of word;
  TRK_B_T02:    byte;
  LEAD_B_T02:   byte;
  TSUIT_B_T02:  byte;

  LCONA_B_T02:  byte;                     { 1-LOSE RUFF BY LEAD SIDE.  0=NO, 1=YES }
  OINDEX_B_T02: longword;                 { TOP ADDRESS OF WIN-LOSE TABLE (1) }

                                       { ===== EXC INPUT DATA ====================== }

  NT_C_T02:     array[0..3] of byte;      { HAND TABLE FOR EXC }
  NSUIT_C_T02:  array[0..3,0..3] of byte;
  RNK_C_T02:    array[0..3,0..3] of word;
  TRK_C_T02:    byte;
  LEAD_C_T02:   byte;
  TSUIT_C_T02:  byte;

  TCASH_C_T02:  byte;                     { CASHED TRUMP TRICKS }
  TRP_T02:      array[0..3] of byte;      { THE REST OF THE TRUMPS }
  LCONA_C_T02:  byte;                     { 1-LOSE RUFF BY LEAD SIDE.  0=NO, 1=YES }

  LCONB_T02:    byte;                     { NUMBER OF CONTROLS LOSED BY LEAD SIDE }
  RUFFN_T02:    byte;                     { NUMBER OF THE RUFF BY NORTH }
  RUFFS_T02:    byte;                     { NUMBER OF THE RUFF BY SOUTH }
  WSUIT_C_T02:  byte;                     { WINNER SUIT NO. FOR NO-LOSE DISCARD }
                                          { 4=NO DISCARD                        }
  DSUIT_C_T02:  byte;                     { DISCARDED SUIT NO, 4=NO DISCARD     }
  OINDEX_C_T02: longword;                 { TOP ADDRESS OF WIN-LOSE TABLE (1) }
  TRUMPN_B_T02: byte;
  TRUMPS_B_T02: byte;

                                       { ===== EXPECT INPUT DATA =================== }

  NT_E_T02:     array[0..3] of byte;      { HAND TABLE FOR EXPECT }
  NSUIT_E_T02:  array[0..3,0..3] of byte;
  RNK_E_T02:    array[0..3,0..3] of word;
  TRK_E_T02:    byte;
  LEAD_E_T02:   byte;
  TSUIT_E_T02:  byte;

  LCON_T02:     byte;                     { NUMBER OF CONTROLS TO BE LOST }
  TRUMP1_T02:   array[0..3] of byte;      { NUMBER OF TRUMPS FOR RUFF     }
                                          { WHEN COUNT NS SIDE WINNERS    }
  TRUMP2_T02:   array[0..3] of byte;      { NUMBER OF TRUMPS FOR RUFF }
                                          { WHEN COUNT EW SIDE WINNERS }

  WSUIT1_T02,                             { WINNER SUIT NO. FOR NO-LOSE DISCARD }
  WSUIT2_T02:   byte;                     { 4=NO DISCARD                        }
  DSUIT1_T02,
  DSUIT2_T02:   byte;                     { DISCARDED SUIT NO, 4=NO DISCARD     }


                                       { ===== EXPECT OUTPUT DATA ================== }

  WIN_E_T02:    byte;                     { NUMBER OF WINNERS IN LEAD SIDE }
  WIN0_E_T02:   byte;                     { QUICK WINNERS }
  WINT_E_T02:   byte;                     { TRUMP WINNERS }
  WINE_E_T02:   byte;                     { BIT 0-1:NO ENTRY QUICK WINNERS }
                                          {         LESS THAN TOTAL TRICKS }
                                          { BIT 2-3:FINESS QUICK WINNERS.  }
                                          { BIT 4-5:NO ENTRY QUICK WINNERS }
                                          {         OVER TOTAL TRICKS      }
                                          {         WE0-(BIT 0-1)          }
                                          { BIT 6-7:ENTRY FACTOR(0,1,2)    }
  LOSE_E_T02:   byte;                     { NUMBER OF LOSERS IN LEAD SIDE }
  LOSE0_E_T02:  byte;                     { QUICK LOSERS }
  LOSET_E_T02:  byte;                     { TRUMP LOSERS }
  LOSEE_E_T02:  byte;                     { LOWER: QUICK LOSERS WHICH CAN NOT      }
                                          {        BE CASHED BECAUSE LACK OF ENTRY }
                                          { UPPER: POTENTIAL LOSERS }

                                       { ===== DCARD INPUT DATA ==================== }

  LOSERF_T02:   byte;                     { 0=DISCARD THE QUICK LOSERS }
                                          { 1=DISCARD THE 2ND LOSERS }
  DSIDE_T02:    byte;                     { DISCARD SIDE. 0=NS, 1=EW }
  TSUIT_D_T02:  byte;
  TRUMP_D_T02:  array[0..3] of byte;      { NUMBER OF TRUMPS FOR RUFFIN EACH SIDE }

                                       { ===== DCARD INPUT/OUTPUT DATA ============= }

  NT_D_T02:     array[0..3] of byte;      { HAND TABLE FOR DCARD }
  NSUIT_D_T02:  array[0..3,0..3] of byte;
  RNK_D_T02:    array[0..3,0..3] of word;

                                       { ===== DCARD OUTPUT DATA =================== }

  WSUIT_D_T02:  byte;                     { WINNER SUIT NO. FOR NO-LOSE DISCARD }
                                          { 4=NO DISCARD                        }
  DSUIT_D_T02:  byte;                     { DISCARDED SUIT NO, 4=NO DISCARD     }

                                       { ===== HPLAY INPUT DATA ==================== }

  NT_H_T02:     array[0..3] of byte;      { HAND TABLE FOR HPLAY }
  NSUIT_H_T02:  array[0..3,0..3] of byte;
  RNK_H_T02:    array[0..3,0..3] of word;
  TRK_H_T02:    byte;
  LEAD_H_T02:   byte;
  TSUIT_H_T02:  byte;

  WSIDE_H_T02:  byte;                     { WINNER COUNT SIDE.  0=NS, 1=EW }
  TRUMP_H_T02:  array[0..3] of byte;      { NUMBER OF TRUMPS FOR RUFFIN EACH SIDE }
  WSUIT_H_T02:  byte;                     { WINNER SUIT NO. FOR NO-LOSE DISCARD }
                                          { 4=NO DISCARD                        }
  DSUIT_H_T02:  byte;                     { DISCARDED SUIT NO, 4=NO DISCARD     }
  MUSTHRUF_H_T02: array[0..3] of byte;    { HAVE TO RUFF BY HIGH CARD }

                                       { ===== HPLAY OUTPUT DATA =================== }

  W0_H_T02:     byte;                     { NO-LOSE WINNERS }
  WE0_H_T02:    byte;                     { NO-LOSE WINNERS WHICH CAN NOT CASHED }
                                          { BECAUSE LACK OF ENTRY                }
  W0T_H_T02:    array[0..1] of byte;      { W0T(I): NO-LOSE WINNERS BY RUFF }
                                          {         IN WINNER COUNT SIDE    }
                                          { W0T(1)=N OR E, W0T(2)=S OR W    }
  W11_H_T02:    byte;                     { 1-LOSE WINNERS }
  W12_H_T02:    byte;                     { 1-LOSE WINNERS }
  LST11_H_T02:  byte;                     { ESTABLISH SUIT NO FOR W11 }
  LST12_H_T02:  byte;                     { ESTABLISH SUIT NO FOR W12 }
  LL11_H_T02:   byte;                     { LOSER TYPE FOR W11              }
                                          {-1=NEED TO CASH OPPONENT'S TRUMP.     }
                                          { 0=NO-LOSE WINNER OF OPPONENT OR RUFF }
                                          { 1= 1-LOSE WINNER                     }
                                          { 2= 2 OR MORE LOSE WINNER             }
                                          { 7=W11 IS 0.                          }
  LL12_H_T02:   byte;                     { LOSER TYPE FOR W12           }

  WS0_T02:      array[0..3] of byte;      { NO-LOSE WINNERS IN EACH SUITS }
  WS1_T02:      array[0..3] of byte;      {  1-LOSE WINNERS IN EACH SUITS }
  WS0T_T02:     array[0..3] of byte;      { NO-LOSE WINNERS BY RUFF IN EACH SUITS }
  W1T_T02:      array[0..3,0..1] of byte; {--- Assembler Notation ---}
                                          { W1T(0..1,0..3) }
                                          { W1T(J,I): 1-LOSE WINNERS BY RUFF }
                                          {           OF SUIT I.             }
                                          {           J=1: RUFF BY N OR E    }
                                          {           J=2: RUFF BY S OR W    }

  WT0_T02:      byte;                     { NO-LOSE TRUMP WINNERS }
  WT1_T02:      byte;                     {  1-LOSE TRUMP WINNERS }
  WT2_T02:      byte;                     {  2-LOSE TRUMP WINNERS }
  WT3_T02:      byte;                     {  THE REST OF THE TRUMP WINNERS }
  TRLOSE_T02:   byte;                     { NUMBER OF TRUMP SUIT LOSER }
  WR0_T02:      byte;                     { NO-LOSE TRUMP WINNERS IF NO RUFF }
  WR1_T02:      byte;                     {  1-LOSE TRUMP WINNERS IF NO RUFF }
  WR2_T02:      byte;                     {  2-LOSE TRUMP WINNERS IF NO RUFF }
  WR3_T02:      byte;                     {  THE REST OF THE TRUMP WINNERS }
  WENT_T02:     byte;                     { REMAINING ENTRY FACTOR }

  HRNT_T02:     byte;                     { NUMBER OF HIGH RUFF BY N }
  HRST_T02:     byte;                     { NUMBER OF HIGH RUFF BY S }

  WE0S1_H_T02, WE0S2_H_T02,
  WE0X1_T02, WE0X2_T02,
  TCASH_H_T02, FSWT_T02,
  WE1_H_T02, W2FLG_H_T02:     byte;

                                       { ===== SPLAY INPUT DATA ==================== }

  NT_S_T02:               word;           { NUMBER OF CARDS IN THE SUIT }
  NN_T02:                 array[0..3]     { NUMBER OF CARDS IN EACH SIDE }
                          of byte;
  RN_T02:                 array[0..3]     { CARDS HOLDING IN EACH SIDE }
                          of word;

  TRUMP_S_T02:            array[0..3]     { NUMBER OF TRUMPS IN EACH SIDE FOR RUFF }
                          of byte;
  NTRUMP_S_T02:           array[0..3]     { REAL NUMBER OF TRUMPS IN EACH SIDE }
                          of byte;
  ME0_T02:                array[0..1]     { NUMBER OF NO-LOSE ENTRY TO NORTH/SOUTH }
                          of byte;
  CLS_T02:                byte;           { CURRENT LEAD SIDE             }
                                          { 0=NORTH, 1=SOUTH, 7=OPPONENTS }
  TRS_T02:                byte;           { 0=NOT A TRUMP SUIT, 1=TRUMP SUIT }
  FINESSE_T02, FINESSW_T02:  byte;        { COUNT SWITCH OF QUICK WINNERS TAKEN BY       }
                                          { FINESS TO EAST/WEST.                          }
                                          { 1=COUNT AS FINESS QUICK WINNERS, 0=NOT COUNT }
  HRW_S_T02:              array[0..1]     { NUMBER OF HIGH TRUMPS FOR HIGH-RUFF (NS)}
                          of byte;
  OPPTOPTR_T02:           byte;           { OPPTOPTR=1 IF OPP HAS ONLY ONE TOP TRUMP }
                                          {         =0 OTHERWISE }

                                       { ===== SPLAY OUTPUT DATA =================== }

  EF1_T02:                byte;           { NEEDED ENTRY TO CASH W1 }
                                          { 0=NEED 1 ENTRY   TO NORTH   }
                                          { 1=NEED 2 ENTRIES TO NORTH   }
                                          { 2=NEED 1 ENTRY   TO SOUTH   }
                                          { 3=NEED 2 ENTRIES TO SOUTH   }
                                          { 7=NO ENTRY NEEDED.      }
  W0_S_T02:               byte;           { NO-LOSE WINNERS }
  W0T_S_T02:              array[0..1]     { NO-LOSE WINNERS BY NORTH/SOUTH'S RUFF }
                          of byte;
  E0_T02:                 array[0..1]     { USED ENTRY TO NORTH/SOUTH FOR CASH W0 }
                          of byte;
  GE0_T02:                array[0..1]     { GENERATED ENTRY TO NORTH/SOUTH }
                          of byte;
  GE0COM_T02:             byte;           { GENERATED ENTRY TO BOTH SIDE }
  EP_T02:                 byte;           { AVAILABILITY OF CURRENT LEAD SIDE }
                                          { 1=YES, 0=NO                       }
  GEP_T02:                byte;           { KEEP OF LEAD SIDE IF EP=1 }
                                          { 1=YES, 0=NO }
  W1_T02:                 byte;           { 1-LOSE WINNERS }
  W1T_S_T02:              array[0..1]     { 1-LOSE WINNERS BY NORTH/SOUTH'S RUFF }
                          of byte;
  W2_T02:                 byte;           { 2-LOSE WINNERS }
  LL1_T02:                byte;           { OPPONENT'S WINNER FOR CASH W1        }
                                          {-1=NEED TO CASH OPPONENT'S TRUMP.     }
                                          { 0=OPPONENT'S NO-LOSE WINNER OR RUFF. }
                                          { 1=            1                      }
                                          { 2=            2 OR MORE LOSE WINNER  }
                                          { 7=NO 1-LOSE WINNERS (W1=0).          }
  ET1_T02:                byte;           { NEEDED ENTRY TO ESTABLISH W1.        }
                                          { BIT 0-3: 0=NEED ONE ENTRY TO NORTH   }
                                          {          1=NEED TWO ENTRY TO NORTH   }
                                          {          2=NEED ONE ENTRY TO SOUTH   }
                                          {          3=NEED TWO ENTRY TO SOUTH   }
                                          {          7=NO ENTRY NEEDED.          }
                                          { BIT 4-7: WINNERS THAT CAN BE CASHED  }
                                          {          WITHOUT ENTRY               }
  WE0_S_T02:              byte;           { NO-LOSE WINNERS WHICH CAN NOT CASHED }
                                          { BECAUSE LACK OF ENTRY                }
  KE_T02:                 array[0..1]     { ENTRY KEEP SWITCH OF E0N/E0S. 0=NO, 1=KEEP }
                          of byte;
  TE_T02:                 array[0..1]
                          of byte;
  BL_T02:                 array[0..1]
                          of byte;
  FSW_T02:                byte;
  NHR_T02:                array[0..1]     { NUMBER OF HIGH-RUFF BY NORTH/SOUTH }
                          of byte;
  TOPW_T02, POVT_T02:     byte;

  EWRFSIDE_T02:           byte;           { RUFF SIDE NO. (2 OR 3) IF EW RUFF NS TOP WINNER }
                                          { 0 = OTHERWISE                                   }

                                       { ===== STRAT  WORK AREA ==================== }
  ALPHBETA_T02:           array[0..3,0..12] of word;
                                          {--- Assembler Notation ---}
                                          { array[0..12,0..3] }

  PLE2_T02:               array[0..8,0..15] of byte;
                                          {--- Assembler Notation ---}
                                          { PLE2(0..15,0..8) }

  FACTFLG_T02:            byte;
  CXSAVE_T02:             word;

                                       { ===== HGENP  WORK AREA ==================== }
  DEALTRIAL_T02,
  DCLSUITW_T02, KQFLAG_T02,
  CNTSIGW_T02, CNTCARDW_T02,
  CARD10_T02, CARD9_T02,
  CARD8_T02, CARD7_T02,

  HLEADW_T02, HSUIT_T02,
  XSUIT_T02, XLEADW_T02,
  XCARDW_T02, HCARDW_T02,
  K2LEADW_T02, K2CARDW_T02,
  L2LEADW_T02, L2CARDW_T02,
  ZEROTWOW_T02, AKCOUNT_T02,
  ACOUNT_T02, KQCOUNT_T02, AQTCOUNT_T02,
  QJCOUNT_T02, JTCOUNT_T02, AKTCOUNT_T02,
  JCOUNT_T02, HIGHERC_T02,
  DUMMYW_T02, PLSIDE_T02,
  MHSUIT_T02, OPPDECLS_T02,
  MHSIDEW_T02, MHCARDW_T02,
  DECLLEN_T02,
  DRPSUIT_T02, DRPSIDEW_T02,
  DRPCARD1W_T02,DRPCARD2W_T02,
  APPLYQS_T02, CNTLOOP_T02,
  SCN2_T02, SCN3_T02:               byte;

  PNACE_T02:              array[0..3] of byte;
  NACEPLY_T02:            array[0..3] of byte;
  TKINGPLY_T02:           array[0..3] of byte;
  DIFFHCP_T02:            array[0..3] of byte;

  DFACT_T02, LOOPP_T02,
  SCN_T02:                word;

                                       { ===== CMP2  WORK AREA ===================== }

  BLKA_T02, BLKB_T02,
  PTDECLS_T02, EQFLAG_T02, TRAFTCASH_T02,
  SBLKA_T02, SBLKB_T02,
  DHIGHA_T02, DHIGHB_T02,
  PSAFIN_T02, PSBFIN_T02,
  TRBOTH_T02, FINJUMP_T02,
  GA_T02, GB_T02, DFF0_T02,
  PTSIDE_T02, PTSIDE1ST_T02,
  TSHORT0_T02, TSHORT3_T02,
  ELIMIN_A_T02, ELIMIN_B_T02,
  TOPWIN_T02, ANOTHERF_T02,
  TOPWIN_A_T02, TOPWIN_B_T02,
  VOID_A_T02, VOID_B_T02,
  RUFFN_A_T02, RUFFN_B_T02,
  TFA2_T02, TFB2_T02,
  TFA_T02, TFB_T02, ENOUGHTOP_T02,
  ENOUGHTRP_T02, DEEPFIN_T02,
  HIGH1ST_T02, ALLHIGH_T02,
  AKSPLIT_T02, HCOVER_T02,
  TOPTRUMP_T02, DUCKFLG_T02:         byte;
  HCMASK_T02,
  CMPTRP1_T02, CMPTRP2_T02,
  HANDA_T02, HANDB_T02:              word;

                                       { ===== NEXTTR  WORK AREA =================== }

  SAVE_T02:   array[0..8,0..255] of byte; {--- Assembler Notation ---}
                                          { SAVE(0..255,0..8) }
                                          { SAVE[I,J]: DATA SAVE AREA        }
                                          {            FOR J-TH DEPTH SEARCH }

  SUIT2A_T02, RNK2A_T02,
  SUIT2B_T02, RNK2B_T02,
  SUIT1A_T02, RNK1A_T02,
  SUIT1B_T02, RNK1B_T02:     array[0..3] of byte;

  PLEF_T02:                  array[0..7] of byte;     { PLE TABLE WORK}

  WIN1X_T02, WINT1X_T02,
  LOSE1X_T02, LOSET1X_T02,
  WIN2X_T02, WINT2X_T02,
  LOSE2X_T02, LOSET2X_T02,
  WIN3X_T02, WINT3X_T02,
  LOSE3X_T02, LOSET3X_T02,
  WIN4X_T02, WINT4X_T02,
  LOSE4X_T02, LOSET4X_T02,
  WIN5X_T02, WINT5X_T02,
  LOSE5X_T02, LOSET5X_T02,
  PATREP_T02, TFLGF_T02,
  SBLKF_T02:                 byte;
  SIDE4TH_T02:               word;

                                       { ===== TPOST  WORK AREA ==================== }

  PRNKW_T02:                 array[0..3] of byte;
  ESTFLG_T02, NTURNLOS_T02,
  OPPMAX_T02,
  OPPMIN_T02, OPPSUM_T02,
  OPPSUMORG_T02:             byte;

                                       { ===== WLTABL  WORK AREA =================== }

  K1_T02, K2_T02, K3_T02, K4_T02,
  K5_T02, K6_T02, K7_T02, K8_T02:  longword;

                                       { ===== EXA  WORK AREA ====================== }

  TRUMP_A_T02:               array[0..3] of byte;

                                       { ===== EXB  WORK AREA ====================== }

  TRUMPE_B_T02, TRUMPW_B_T02,
  NSTMAX_B_T02, EWTMAX_B_T02,
  TCSAVE_B_T02, LOSET1_T02,
  LOSET2_T02, TRLOSEA_T02:   byte;

  MUSTHRUF_T02, LOWRUF_T02:  array[0..3] of byte;

                                       { ===== EXC  WORK AREA ====================== }

  TRUMPN_C_T02, TRUMPS_C_T02,
  TRUMPE_C_T02, TRUMPW_C_T02,
  NSTMAX_C_T02, EWTMAX_C_T02,
  RUFFE_T02, RUFFW_T02,
  TCSAVE_C_T02, WR1SAVE_T02,
  TRLOSEB_T02:                byte;

  WL_TEMP_T02:                array[0..7] of byte;

                                       { ===== EXPECT  WORK AREA =================== }

  W0REST_T02, L0REST_T02,
  L13_T02, WST13_T02, WL13_T02,
  WINT0_T02, LOSET0_T02, LOSER1_T02,
  W0B_T02, L0B_T02,
  W11_E_T02, W12_E_T02,
  LST11_E_T02, LST12_E_T02,
  LL11_E_T02, LL12_E_T02,
  L11_T02, L12_T02,
  WST11_T02, WST12_T02,
  WL11_T02, WL12_T02,
  W0A_T02, L0A_T02,
  WE0S1_E_T02, WE0S2_E_T02,
  WE0X1_E_T02, WE0X2_E_T02,
  WIN1_T02, WIN2_T02,
  LOSE1_T02, LOSE2_T02,
  LE0S1_T02, LE0S2_T02,
  LE0X1_T02, LE0X2_T02,
  WELF_T02, LELF_T02,
  LEST_T02, TPWIN_T02,
  TRKSAVE_T02, FSWTW_T02,
  FSWTL_T02, WE1_E_T02,
  LE1_T02, ATTKDECL_T02,
  ATTKSIDE_T02, CASHTRP_T02,
  W2FLG_T02, L2FLG_T02,
  TPRATT_T02, TPRDEF_T02,
  TPLATT_T02, TPLDEF_T02,
  TPMXATT_T02, TPMXATT2_T02,
  TPMXDEF_T02:             byte;
  EXALPHA_T02:             word;
  LS0_T02:                 array[0..3] of byte;

                                       { ===== DCARD  WORK AREA ==================== }

  SSIDEM_T02:   byte;                     { DISCARDED SIDE.  0=N OR E, 1=S OR W }
  NSUITM_T02:   byte;                     { NUMBER OF DISCARD }
  NWINM_T02:    byte;                     { NUMBER OF WINNER }
  LOSEM_T02:    byte;
  LOSEDM_T02:   byte;
  LOSED_T02:    byte;                     { NUMBER OF LOSERS BEFOR DISCARD }
  RUFFD_T02:    byte;                     { NUMBER OF RUFF }
  DW0_T02:      byte;                     { NUMBER OF DISCARD BEFOR RUFF }
  NSMIND_T02:   byte;
  W0ADJ_T02:    byte;
  TESTFLAG_T02: word;
  WS0_D_T02:      array[0..3] of byte;    { NO-LOSE WINNERS IN EACH SUITS }

                                       { ===== HPLAY  WORK AREA ==================== }

  CLSR_T02:     byte;                     { CURRENT LEAD SIDE AVAILABILITY }
                                          { FOR ESTABLISH 1-LOSE WINNERS   }
                                          { 0=NORTH'S LEAD IS AVAILABLE    }
                                          { 1=SOUTH'S LEAD IS AVAILABLE    }
                                          { 7=LEAD SIDE IS NOT AVAILABLE   }
  IBLK_T02:     array[0..1] of longword;
  INDEX_T02:    array[0..3] of longword;  { INDEX POINTER TO SPLAY OUTPUT PARAMETER   }
                                          { TABLE. DECENDING ORDER OF THE VALUE OF W0 }
  WSINDEX_T02:  longword;                 { INDEX POINTER TO WSUIT }
  DSINDEX_T02:  longword;                 { INDEX POINTER TO DSUIT }
  TSINDEX_T02:  longword;                 { INDEX POINTER TO TSUIT }
  ESTINDEX_T02: longword;                 { INDEX POINTER TO ESTABLISH SUIT }
  SPOUT_T02:    array[0..3,0..29] of byte;{--- Assembler Notation ---}
                                          { SPOUT(0..29,0..3) }
  E0NADJST_T02: array[0..3] of byte;
  E0SADJST_T02: array[0..3] of byte;

  BLOCK_T02:    array[0..1] of byte;
  GE0T_T02:     array[0..1] of byte;
  W0TORG_T02:   array[0..1] of byte;
  MAXRUF_T02:   array[0..1] of byte;

  ITER_T02, E0NT_T02, E0ST_T02,
  KENT_T02, KEST_T02,
  GE0COMT_T02, EPT_T02, GEPT_T02,
  CHECK_T02, CHK_T02,
  TENT_T02, TEST_T02,
  AFTERRUF_T02, TOPWT_T02,
  HRN_T02, HRS_T02,
  E0NTSUIT_T02, E0STSUIT_T02,
  FINESS_T02, WR1NOENT_T02,
  POVT1N_T02, POVT1S_T02,

  ENT1N_T02, ENT1S_T02,
  GN_T02, GS_T02, GC_T02,
  TRCASH_T02, MINW0_T02,
  POVT2N_T02, POVT2S_T02,
  SUITI_T02, TRENTN_T02, TRENTS_T02,
  HRWN_H_T02, HRWS_H_T02,
  RUFFBYE_T02, RUFFBYW_T02,
  W1TNTOT_T02, W1TSTOT_T02,
  LEAD_ORG_T02 :              byte;

  DLTRANK_T02:                word;

  BUFWPOINT_T02:             longword;
  BUFHPOINT_T02:             longword;
  BUFPOINT_T02:              longword;

  MASKW_T02, CASHFLAG_T02:   word;

  NSMAX_T02, NSMIN_T02,
  EWMAX_T02, EWMIN_T02:   byte;
  LONG_T02, SHORT_T02:    byte;           { LONG/SHORT SIDE.  0=NORTH, 1=SOUTH }
  NTRICK_T02:             byte;           { NUMBER OF TRICKS TO BE CASHED }
  CBLOCKF_T02:            byte;           { COMPLETE BLOCKING FLAG, 0=NO, 1=BLOCKING }
  BLOCKF_T02:             byte;           { WINNER BLOCKING FLAG, 0=NO, 1=BLOCKING }
  BLK2ND_T02:             byte;           { 2ND WINNER OMPLETE BLOCKING FLAG, 0=NO, 1=BLOCKING }
  EWRUFF_T02:             byte;           { NUMBER OF TRICKS UNTIL EW CAN RUFF }
  PICKUP_T02:             byte;           { 2ND LOSER PICKUP FLAG }
  W0BOTH_T02:             byte;
  W1FLAG_T02:             byte;


  NTW_T02:                array[0..2]    { 0=NUMBER OF 1ST WINNER CARD }
                          of byte;       { 1=NUMBER OF 2ND WINNER CARD }
                                        { 2=NUMBER OF 3RD WINNER CARD }
  NTL_T02:                array[0..2]   { 0=NUMBER OF 1ST LOSER  CARD }
                          of byte;      { 1=NUMBER OF 2ND LOSER  CARD }
                                        { 2=NUMBER OF 3RD LOSER  CARD }

  NTWP_T02:               array[0..3]   { 0=POINTER TO 1ST WINNER CARD (=0) }
                          of byte;      { 1=POINTER TO 2ND WINNER CARD }
                                        { 2=POINTER TO 3RD WINNER CARD }
                                        { 3=WORK AREA }
  NTLP_T02:               array[0..3]   { 0=POINTER TO 1ST LOSER  CARD (=0) }
                          of byte;      { 1=POINTER TO 2ND LOSER  CARD }
                                        { 2=POINTER TO 3RD LOSER  CARD }
                                        { 3=WORK AREA }
  NTWMASK_T02:            array[0..2]   { 0=MASK BIT OF 1ST WINNER CARD }
                          of word;      { 1=MASK BIT OF 2ND WINNER CARD }
                                        { 2=MASK BIT OF 3RD WINNER CARD }
  NTLMASK_T02:            array[0..2]   { 0=MASK BIT OF 1ST LOSER  CARD }
                          of word;      { 1=MASK BIT OF 2ND LOSER  CARD }
                                        { 2=MASK BIT OF 3RD LOSER  CARD }

  NTW1OLD_T02, NCASH_T02, NNL1SIDE_T02,
  SCASH_T02, NSMIN0_T02, EWMAX0_T02,
  HRUFF_T02, JMPI1_T02, ENTRYI1_T02,
  EV_T02, STEAL_T02, NTL1OLD_T02,
  PICKUPET_T02, RUFFSIDE_T02,
  FEFLAG_T02, DROPFLG_T02:           byte;

{********** Cache Buffer Area *********************************************** }

{ バッファエリアは基本は Thread ローカル変数であり　asm_MCLOOP_BODY　の
  先頭でクリヤする。initp, initb, play でのグローバル変数のクリヤはそのまま。 }

  BUF7AREA1_T02:          array[0..65535,0..63] {  7TH trick results buffer area 1 (4MB) }
                          of byte;
  BUF6AREA1_T02:          array[0..65535,0..63] {  8TH trick results buffer area 1 (4MB) }
                          of byte;
  BUF5AREA1_T02:          array[0..65535,0..63] {  9TH trick results buffer area 1 (4MB) }
                          of byte;
  BUF4AREA1_T02:          array[0..65535,0..63] { 10TH trick results buffer area 1 (4MB) }
                          of byte;
  BUF3AREA1_T02:          array[0..65535,0..63] { 11TH trick results buffer area 1 (4MB) }
                          of byte;
  BUF2AREA1_T02:          array[0..65535,0..63] { 12TH trick results buffer area 1 (4MB) }
                          of byte;

  BUF7AREA2_T02:          array[0..65535,0..63] {  7TH trick results buffer area 2 (4MB) }
                          of byte;
  BUF6AREA2_T02:          array[0..65535,0..63] {  8TH trick results buffer area 2 (4MB) }
                       of byte;
  BUF5AREA2_T02:          array[0..65535,0..63] {  9TH trick results buffer area 2 (4MB) }
                       of byte;
  BUF4AREA2_T02:          array[0..65535,0..63] { 10TH trick results buffer area 2 (4MB) }
                       of byte;
  BUF3AREA2_T02:          array[0..65535,0..63] { 11TH trick results buffer area 2 (4MB) }
                       of byte;
  BUF2AREA2_T02:          array[0..65535,0..63] { 12TH trick results buffer area 2 (4MB) }
                       of byte;

  BUF7POINT_T02,
  BUF6POINT_T02,
  BUF5POINT_T02,
  BUF4POINT_T02,
  BUF3POINT_T02,
  BUF2POINT_T02:          longword;

implementation
end.
