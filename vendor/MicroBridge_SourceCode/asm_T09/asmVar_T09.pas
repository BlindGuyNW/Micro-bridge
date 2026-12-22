unit asmVar_T09; 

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

  R1SEED_T09:   word;
  R2SEED_T09:   word;
                                          { GENERATED HAND TABLE AT THE START OF TRICK. }
  NTP_T09:      array[0..3] of byte;      { These variables are basically work are for  }
  NSUITP_T09:   array[0..3,0..3] of byte; { Thread routines. But Known hands (dummy and }
  RNKP_T09:     array[0..3,0..3] of word; { player himself's) are refered from STRAT.   }

{ -----< IN / OUT >----- OUT is summarized }

  FREQP_T09, FTOP_T09,
  FMAKE_T09, FDOWN_T09,
  GAMMA_T09,
  FFINE_T09, FFTOT_T09,
  FWIN0_T09, FLOSE0_T09,
  FWINT_T09, FWIN_T09,
  FLOSE_T09, FFREQ_T09:      array[0..3,0..12] of word;    {--- Assembler Notation ---}
                                                           { array[0..12,0..3] }
  BTSUM_T09:                 word;
  ALLW0L0_T09, ALLW1L1_T09:  byte;

  NSAMPLE_T09:  word;

  NEXPECT_T09, NBRANCH_T09:  longword;    { USED FOR TIME LIMIT CHECKING. }
                                          { ONLY THREAD 01 IS OUTPUTTED.  }
{ -----< IN / WORK >----- NO OUTPUT }

  TRK_T09:      byte;                     { THE REST OF THE TRICKS AT THE END OF SEARCH }
  LEADP_T09:    byte;                     { LEAD SIDE AT THE START OF SEARCH }
  NTURN_T09:    byte;                     { TURN NO. OF THE 1ST PLAYER OF THE TRICK }
  PSUIT_T09:    array[0..3] of byte;      { PSUIT(I): SUIT NO. OF PLAYED CARD, SIDE I}
  PRNK_T09:     array[0..3] of byte;      { RANK(I):  RANK OF PLAYED CARD, SIDE I }
  BFKSIDE_T09:  array[0..3] of byte;      { KEY CARD SIDE OF CURRENT SAMPLE }

  ISERCH_T09:   byte;                     { CURRENT DEPTH OF RECURSIVE CALL }
  USEINFO_T09:  byte;

  WEHALF_T09,LEHALF_T09:     array[0..3,0..12] of word;    {--- Assembler Notation ---}
                                                           { array[0..12,0..3] }

{ -----< OUT ONLY,  Thread 01 ONLY >----- }

{ 以下のバッファエリアは基本は Thread ローカル変数であり　asm_MCLOOP_BODY　の
  先頭でクリヤする。デバッグ情報でキャッシュの情報を出力するためにスレッド 01
  のみグローバルに保存する。initp, initb, play でのグローバル変数のクリヤはそのまま。 }

  SPLAY_HIT1_T09, SPLAY_HIT2_T09, SPLAY_NOHIT_T09,
  HPLAY_HIT1_T09, HPLAY_HIT2_T09, HPLAY_NOHIT_T09,
  WLTAB_HIT1_T09, WLTAB_HIT2_T09, WLTAB_NOHIT_T09,
  BUF7_HIT1_T09, BUF7_HIT2_T09, BUF7_NOHIT_T09,
  BUF6_HIT1_T09, BUF6_HIT2_T09, BUF6_NOHIT_T09,
  BUF5_HIT1_T09, BUF5_HIT2_T09, BUF5_NOHIT_T09,
  BUF4_HIT1_T09, BUF4_HIT2_T09, BUF4_NOHIT_T09,
  BUF3_HIT1_T09, BUF3_HIT2_T09, BUF3_NOHIT_T09,
  BUF2_HIT1_T09, BUF2_HIT2_T09, BUF2_NOHIT_T09:    longword;

  BUFWLTAB1_T09:          array[0..65535,0..47]   { WLTABLE results buffer area 1 (3MB) }
                       of byte;
  BUFWLTAB2_T09:          array[0..65535,0..47]   { WLTABLE results buffer area 2 (3MB) }
                       of byte;
  BUFHPTAB1_T09:          array[0..65535,0..127]  { HPLAY results buffer area 1 (8MB) }
                       of byte;
  BUFHPTAB2_T09:          array[0..65535,0..127]  { HPLAY results buffer area 2 (8MB) }
                       of byte;
  BUFFAREA1_T09:          array[0..65535,0..63]   { SPLAY results buffer area 1 (4MB) }
                       of byte;
  BUFFAREA2_T09:          array[0..65535,0..63]   { SPLAY results buffer area 2 (4MB) }
                       of byte;


{========== Thread Local Variables ===========================================}
{
            各スレッドのローカル変数。同じ名前のグローバル変数がある。        }

{********** Local Variables for HGENP group routine ************************* }

  HAND_T09:     array[0..3,0..3] of         { HAND(I,J): GENERATED CARD HOLDING }
                word;                       {            OF SIDE I,SUIT J.      }
  AGSUITW_T09:  byte;                       { AGREED SUIT NO OF SIDE I. }
                                            { $FF=NO RKCB CONDITION     }
  OPLENCHK_T09: byte;
  NSCARD_T09:   byte;
  NSUITMN_T09:  array[0..3,0..3] of byte;
  NSUITMX_T09:  array[0..3,0..3] of byte;
  NSUITMNO_T09: array[0..3,0..3] of byte;
  HCPMN_T09:    array[0..3] of byte;
  HCPMX_T09:    array[0..3] of byte;
  VOIDR_T09:    array[0..3,0..3] of byte;
  CSTAT_T09:    array[0..3,1..13] of byte;  {--- Assembler Notation ---}
                                            { CSTAT(1..13,0..3)        }
  RHND_T09:     array[0..3,1..13] of byte;  {--- Assembler Notation ---}
                                            { RHND(1..13,0..3)         }

  HCPR_T09:     array[0..3] of byte;        { Strat ではGLOBAL変数が参照される }
  DPR_T09:      array[0..3] of byte;
  NTR_T09:      array[0..3] of byte;
  NSUITR_T09:   array[0..3,0..3] of byte;
  NHONOR_T09:   array[0..3,0..3] of byte;
  NTHONOR_T09:  array[0..3,0..3] of byte;
  RNKR_T09:     array[0..3,0..3] of word;
  NACER_T09:    array[0..3] of byte;
  NKINGR_T09:   array[0..3] of byte;
  TKINGR_T09:   array[0..3] of byte;
  TQUEENR_T09:  array[0..3] of byte;
  CFIT_T09:     word;
                                       { ===== RNDHND  WORK AREA =================== }
  SCARD_T09:    array[1..52] of byte;
  SHCPT_T09:    byte;

  SNT_T09:      array[0..3] of byte;
  DST_T09:      array[0..3] of byte;
  DSUITMN_T09:  array[0..3,0..3] of byte;
  DSUITMX_T09:  array[0..3,0..3] of byte;
  DHCPMN_T09:   array[0..3] of byte;
  DHCPMX_T09:   array[0..3] of byte;
  DSUITMNS_T09: array[0..3] of byte;
  DSUITMXS_T09: array[0..3] of byte;
  DHCPMNS_T09:  byte;
  DHCPMXS_T09:  byte;
  FLG_T09:      array[0..3] of byte;
  RNPTR_T09:    word;
  RANDN_T09:    array[1..106] of word;{ 52 words * 2 SET + 2 words (NEXT NUMBER) }
  K_T09:        byte;
  L_T09:        byte;
  KH_T09:       byte;
  DERAND_T09:   byte;
  DESIDE_T09:   word;

                                       { ===== CLHDP  WORK AREA ==================== }
  FACE_T09:     array[0..3,0..3] of byte;
  NSUITX_T09:   array[0..3,0..3] of byte;
  TSUBKQJ_T09:  array[0..3] of byte;
  CSUITW_T09:   word;

                                       { ===== HANDI  WORK AREA ==================== }
  RANKW_T09:    array[0..3,0..12] of byte; {--- Assembler Notation ---}
                                           { RANKW(0..12,0..3)        }
  HSUITW_T09:   word;

                                       { ===== HGENP  WORK AREA ==================== }
  RHNDW_T09 :   array[0..3,1..13] of byte; {--- Assembler Notation ---}
                                           { RHNDW(1..13,0..3)        }
  TPMN_T09:     array[0..3] of byte;
  TPMX_T09:     array[0..3] of byte;
  SAHDP_T09 :   word;                 { DEFFERENCE FROM GIVEN CONDITION. }
  FLAG_T09 :    byte;                 { 0 : FIND HAND ON CONDITION  }
                                      { 1: NOT FIND HAND ON CONDITION }

                                   { ===== HEVAL, SERTBL, CHKHIS, HANDO, PLYTRK  WORK AREA ========= }

  TP_T09:       array[0..3] of byte;  { TP(I):  TOTAL POINT OF SIDE I (HCP+DP)    }
  HCP_T09:      array[0..3] of byte;  { HCP(I): HIGH CARD POINTS OF SIDE I.       }
  HCP_S_T09:    array[0..3] of byte;  { HCP(I): SIMPLE HIGH CARD POINTS OF SIDE I.}
  DP_T09:       array[0..3] of byte;  { DP(I):  DISTRIBUTIONAL POINTS OF SIDE I.  }
  LEN_T09:      array[0..3,0..3] of   { LEN(I,J):  SUIT LENGTH OF SIDE I,SUIT J   }
                byte;
  STRG_T09:     array[0..3,0..3] of   { STRG(I,J): SUIT STRENGTH OF SIDE I,SUIT J.}
                byte;
  CTRLT_T09:    array[0..3,0..3] of   { CTRLT(I,J):SUIT CONTROL OF SIDE I,        }
                byte;                 {            SUIT J.(SUIT CONTRACT)         }
  CTRLN_T09:    array[0..3,0..3] of   { CTRLN(I,J):SUIT CONTROL OF SIDE I,        }
                byte;                 {            SUIT J.(NOTRUMP CONTRACT)      }

  PLYTRK_T09:   array[0..3] of byte;  { PLYTRK(I): 2*(PLAYING TRICKS) OF SIDE I }

  NSIDE_T09:    byte;                 { CURRENT BID SIDE }

  LPT_T09:      array[0..3] of byte;  { LPT(I):  LONG SUIT POINT OF SIDE I }
  APT_T09:      array[0..3] of byte;  { APT(I):  ACE POINT OF SIDE I       }
                                      { ACE=0.5, Q & J=-0.25, MAX=1, MIN=0 }
  D4333_T09:    array[0..3] of byte;
  PLYEXTRA_T09: array[0..3] of byte;

  HCPPLUS_T09:  array[0..3] of byte;
  LPPLUS_T09:   array[0..3] of byte;
  SUBKQJ_T09:   array[0..3] of byte;
  ADDHCP_T09, ADDTP_T09:   byte;

                                       { ===== SERBID  WORK AREA =================== }
  NOPBIDS_T09, OMAT_T09, OPRT_T09: byte;
  OI_T09:                          word;

                                       { ===== SERTBL  WORK AREA =================== }
  BIDTBL_T09:   array[0..19] of byte;
  ACE_T09:      array[0..3]  of byte;
  KING_T09:     array[0..3]  of byte;
  QUEEN_T09:    array[0..3]  of byte;

  SLAMZONE_T09, DIFFSOL_T09,
  SSIDE_T09,    MAT_T09,
  VL_T09,       FIT9_T09,
  DPMAX_T09,    MATMINUS_T09,
  MINOR4_T09,   NCONTROL_T09:  byte;
  FITRULE_T09:                 word;

  CHKFLG_T09:   byte;
  SHPT_T09:     byte;
                                       { ===== HEVAL  WORK AREA ==================== }
  DPMINUS_T09:               array[0..3] of byte;
  HCPSUB1_T09, TEN9_T09, TEN9_W_T09,
  NENTRY_T09, QJDBLTON_T09:  byte;
  HANDIJ_T09:                word;
  GOOD5CARD_T09:             array[0..3] of byte;

{********** Local Variables for CARDPLAY group routine ********************** }

  PTURN_T09:           byte;              { TURN NO. OF THE TARGET PLAYER TO CALCULATE }

  PLEA_T09, PLEB_T09,
  PLEC_T09, PLED_T09,
  PLEE_T09:            array[0..15] of byte; { PLE TABLE }

  PLEY_T09, PLEZ_T09:  array[0..15] of byte; { PLEZ TABLE }
  PLEY_TRP_T09,
  PLEZ_TRP_T09: byte;

  TCHECK_T09:   byte;                     { TRUMP HOLDING FLAG. 1=BOTH SIDE }

  CWINT_T09:    byte;                     { PLAYER'S TRUMP WINNERS }
  CWIN0_T09:    byte;                     { PLAYER'S QUICK WINNERS }
  CLOSE0_T09:   byte;                     { PLAYER'S QUICK LOSERS }
  PSX_T09:      byte;                     { SUIT NO. OF PLAY CARD }
  PRX_T09:      byte;                     { RANK OF PLAY CARD }

                                     { ===== BOTH FINESS SUIT INFORMATION ============= }
                                     {       DECLARER SIDE AND NOT TRUMP SUIT ONLY      }
  BFTYPE_T09:   array[0..3] of byte; { BFTYPE(I): BOTH FINESS TYPE OF SUIT I.   }
                                     { 0=NON BOTH FINESS SUIT                   }
                                     { 1=AJ-KT TYPE, 2=KT-Q9 TYPE, 3=Q9-J8 TYPE }
  BFTLEN_T09:   array[0..3] of byte; { TOTAL NUMBER OF BOTH FINESS SUIT IN DECLARER SIDE }
  BFTLENOPP_T09:array[0..3] of byte; { TOTAL NUMBER OF BOTH FINESS SUIT IN DEFENDER SIDE }
  BFKEY_T09:    array[0..3] of byte; { 0=KEY CARD SIDE IS SAME AS PREVIOUS SAMPLE }
                                     { 1=KEY CARD SIDE IS DIFFERENT FROM PREVIOUS SAMPLE }

  BFTLENW_T09, BFTLENOPPW_T09, BFTYPEW_T09:    byte;

  ORSIDE_T09,
  DFF_T09, ESIDE_T09,
  WP_T09, LP_T09,
  TDBLDMY2_T09, TDBLDMY3_T09,
  DBLDMY_T09, DBLDMY2_T09, DBLDMY3_T09,
  HFLAG_T09, HFLAG3_T09, CHNG_T09,
  CHNGFLG_T09:                                 byte;

                                       { ===== EXA INPUT DATA ====================== }

  NT_A_T09:     array[0..3] of      byte;  { HAND TABLE FOR EXB }
  NSUIT_A_T09:  array[0..3,0..3] of byte;
  RNK_A_T09:    array[0..3,0..3] of word;
  TRK_A_T09:    byte;
  LEAD_A_T09:   byte;
  TSUIT_A_T09:  byte;

  WLTB_T09:     array[0..17,0..7] of byte; {--- Assembler Notation ---}
                                           { WLTB(0..7,0..17)                }
                                           { WIN-LOSE TABLE (1)-(18)         }
                                           { WLTB(I): WIN, WIN0, WINT, WINE, }
                                           {          LOSE,LOSE0,LOSET,LOSEE }

                                       { ===== EXB INPUT DATA ====================== }

  NT_B_T09:     array[0..3] of byte;       { HAND TABLE FOR EXB }
  NSUIT_B_T09:  array[0..3,0..3] of byte;
  RNK_B_T09:    array[0..3,0..3] of word;
  TRK_B_T09:    byte;
  LEAD_B_T09:   byte;
  TSUIT_B_T09:  byte;

  LCONA_B_T09:  byte;                     { 1-LOSE RUFF BY LEAD SIDE.  0=NO, 1=YES }
  OINDEX_B_T09: longword;                 { TOP ADDRESS OF WIN-LOSE TABLE (1) }

                                       { ===== EXC INPUT DATA ====================== }

  NT_C_T09:     array[0..3] of byte;      { HAND TABLE FOR EXC }
  NSUIT_C_T09:  array[0..3,0..3] of byte;
  RNK_C_T09:    array[0..3,0..3] of word;
  TRK_C_T09:    byte;
  LEAD_C_T09:   byte;
  TSUIT_C_T09:  byte;

  TCASH_C_T09:  byte;                     { CASHED TRUMP TRICKS }
  TRP_T09:      array[0..3] of byte;      { THE REST OF THE TRUMPS }
  LCONA_C_T09:  byte;                     { 1-LOSE RUFF BY LEAD SIDE.  0=NO, 1=YES }

  LCONB_T09:    byte;                     { NUMBER OF CONTROLS LOSED BY LEAD SIDE }
  RUFFN_T09:    byte;                     { NUMBER OF THE RUFF BY NORTH }
  RUFFS_T09:    byte;                     { NUMBER OF THE RUFF BY SOUTH }
  WSUIT_C_T09:  byte;                     { WINNER SUIT NO. FOR NO-LOSE DISCARD }
                                          { 4=NO DISCARD                        }
  DSUIT_C_T09:  byte;                     { DISCARDED SUIT NO, 4=NO DISCARD     }
  OINDEX_C_T09: longword;                 { TOP ADDRESS OF WIN-LOSE TABLE (1) }
  TRUMPN_B_T09: byte;
  TRUMPS_B_T09: byte;

                                       { ===== EXPECT INPUT DATA =================== }

  NT_E_T09:     array[0..3] of byte;      { HAND TABLE FOR EXPECT }
  NSUIT_E_T09:  array[0..3,0..3] of byte;
  RNK_E_T09:    array[0..3,0..3] of word;
  TRK_E_T09:    byte;
  LEAD_E_T09:   byte;
  TSUIT_E_T09:  byte;

  LCON_T09:     byte;                     { NUMBER OF CONTROLS TO BE LOST }
  TRUMP1_T09:   array[0..3] of byte;      { NUMBER OF TRUMPS FOR RUFF     }
                                          { WHEN COUNT NS SIDE WINNERS    }
  TRUMP2_T09:   array[0..3] of byte;      { NUMBER OF TRUMPS FOR RUFF }
                                          { WHEN COUNT EW SIDE WINNERS }

  WSUIT1_T09,                             { WINNER SUIT NO. FOR NO-LOSE DISCARD }
  WSUIT2_T09:   byte;                     { 4=NO DISCARD                        }
  DSUIT1_T09,
  DSUIT2_T09:   byte;                     { DISCARDED SUIT NO, 4=NO DISCARD     }


                                       { ===== EXPECT OUTPUT DATA ================== }

  WIN_E_T09:    byte;                     { NUMBER OF WINNERS IN LEAD SIDE }
  WIN0_E_T09:   byte;                     { QUICK WINNERS }
  WINT_E_T09:   byte;                     { TRUMP WINNERS }
  WINE_E_T09:   byte;                     { BIT 0-1:NO ENTRY QUICK WINNERS }
                                          {         LESS THAN TOTAL TRICKS }
                                          { BIT 2-3:FINESS QUICK WINNERS.  }
                                          { BIT 4-5:NO ENTRY QUICK WINNERS }
                                          {         OVER TOTAL TRICKS      }
                                          {         WE0-(BIT 0-1)          }
                                          { BIT 6-7:ENTRY FACTOR(0,1,2)    }
  LOSE_E_T09:   byte;                     { NUMBER OF LOSERS IN LEAD SIDE }
  LOSE0_E_T09:  byte;                     { QUICK LOSERS }
  LOSET_E_T09:  byte;                     { TRUMP LOSERS }
  LOSEE_E_T09:  byte;                     { LOWER: QUICK LOSERS WHICH CAN NOT      }
                                          {        BE CASHED BECAUSE LACK OF ENTRY }
                                          { UPPER: POTENTIAL LOSERS }

                                       { ===== DCARD INPUT DATA ==================== }

  LOSERF_T09:   byte;                     { 0=DISCARD THE QUICK LOSERS }
                                          { 1=DISCARD THE 2ND LOSERS }
  DSIDE_T09:    byte;                     { DISCARD SIDE. 0=NS, 1=EW }
  TSUIT_D_T09:  byte;
  TRUMP_D_T09:  array[0..3] of byte;      { NUMBER OF TRUMPS FOR RUFFIN EACH SIDE }

                                       { ===== DCARD INPUT/OUTPUT DATA ============= }

  NT_D_T09:     array[0..3] of byte;      { HAND TABLE FOR DCARD }
  NSUIT_D_T09:  array[0..3,0..3] of byte;
  RNK_D_T09:    array[0..3,0..3] of word;

                                       { ===== DCARD OUTPUT DATA =================== }

  WSUIT_D_T09:  byte;                     { WINNER SUIT NO. FOR NO-LOSE DISCARD }
                                          { 4=NO DISCARD                        }
  DSUIT_D_T09:  byte;                     { DISCARDED SUIT NO, 4=NO DISCARD     }

                                       { ===== HPLAY INPUT DATA ==================== }

  NT_H_T09:     array[0..3] of byte;      { HAND TABLE FOR HPLAY }
  NSUIT_H_T09:  array[0..3,0..3] of byte;
  RNK_H_T09:    array[0..3,0..3] of word;
  TRK_H_T09:    byte;
  LEAD_H_T09:   byte;
  TSUIT_H_T09:  byte;

  WSIDE_H_T09:  byte;                     { WINNER COUNT SIDE.  0=NS, 1=EW }
  TRUMP_H_T09:  array[0..3] of byte;      { NUMBER OF TRUMPS FOR RUFFIN EACH SIDE }
  WSUIT_H_T09:  byte;                     { WINNER SUIT NO. FOR NO-LOSE DISCARD }
                                          { 4=NO DISCARD                        }
  DSUIT_H_T09:  byte;                     { DISCARDED SUIT NO, 4=NO DISCARD     }
  MUSTHRUF_H_T09: array[0..3] of byte;    { HAVE TO RUFF BY HIGH CARD }

                                       { ===== HPLAY OUTPUT DATA =================== }

  W0_H_T09:     byte;                     { NO-LOSE WINNERS }
  WE0_H_T09:    byte;                     { NO-LOSE WINNERS WHICH CAN NOT CASHED }
                                          { BECAUSE LACK OF ENTRY                }
  W0T_H_T09:    array[0..1] of byte;      { W0T(I): NO-LOSE WINNERS BY RUFF }
                                          {         IN WINNER COUNT SIDE    }
                                          { W0T(1)=N OR E, W0T(2)=S OR W    }
  W11_H_T09:    byte;                     { 1-LOSE WINNERS }
  W12_H_T09:    byte;                     { 1-LOSE WINNERS }
  LST11_H_T09:  byte;                     { ESTABLISH SUIT NO FOR W11 }
  LST12_H_T09:  byte;                     { ESTABLISH SUIT NO FOR W12 }
  LL11_H_T09:   byte;                     { LOSER TYPE FOR W11              }
                                          {-1=NEED TO CASH OPPONENT'S TRUMP.     }
                                          { 0=NO-LOSE WINNER OF OPPONENT OR RUFF }
                                          { 1= 1-LOSE WINNER                     }
                                          { 2= 2 OR MORE LOSE WINNER             }
                                          { 7=W11 IS 0.                          }
  LL12_H_T09:   byte;                     { LOSER TYPE FOR W12           }

  WS0_T09:      array[0..3] of byte;      { NO-LOSE WINNERS IN EACH SUITS }
  WS1_T09:      array[0..3] of byte;      {  1-LOSE WINNERS IN EACH SUITS }
  WS0T_T09:     array[0..3] of byte;      { NO-LOSE WINNERS BY RUFF IN EACH SUITS }
  W1T_T09:      array[0..3,0..1] of byte; {--- Assembler Notation ---}
                                          { W1T(0..1,0..3) }
                                          { W1T(J,I): 1-LOSE WINNERS BY RUFF }
                                          {           OF SUIT I.             }
                                          {           J=1: RUFF BY N OR E    }
                                          {           J=2: RUFF BY S OR W    }

  WT0_T09:      byte;                     { NO-LOSE TRUMP WINNERS }
  WT1_T09:      byte;                     {  1-LOSE TRUMP WINNERS }
  WT2_T09:      byte;                     {  2-LOSE TRUMP WINNERS }
  WT3_T09:      byte;                     {  THE REST OF THE TRUMP WINNERS }
  TRLOSE_T09:   byte;                     { NUMBER OF TRUMP SUIT LOSER }
  WR0_T09:      byte;                     { NO-LOSE TRUMP WINNERS IF NO RUFF }
  WR1_T09:      byte;                     {  1-LOSE TRUMP WINNERS IF NO RUFF }
  WR2_T09:      byte;                     {  2-LOSE TRUMP WINNERS IF NO RUFF }
  WR3_T09:      byte;                     {  THE REST OF THE TRUMP WINNERS }
  WENT_T09:     byte;                     { REMAINING ENTRY FACTOR }

  HRNT_T09:     byte;                     { NUMBER OF HIGH RUFF BY N }
  HRST_T09:     byte;                     { NUMBER OF HIGH RUFF BY S }

  WE0S1_H_T09, WE0S2_H_T09,
  WE0X1_T09, WE0X2_T09,
  TCASH_H_T09, FSWT_T09,
  WE1_H_T09, W2FLG_H_T09:     byte;

                                       { ===== SPLAY INPUT DATA ==================== }

  NT_S_T09:               word;           { NUMBER OF CARDS IN THE SUIT }
  NN_T09:                 array[0..3]     { NUMBER OF CARDS IN EACH SIDE }
                          of byte;
  RN_T09:                 array[0..3]     { CARDS HOLDING IN EACH SIDE }
                          of word;

  TRUMP_S_T09:            array[0..3]     { NUMBER OF TRUMPS IN EACH SIDE FOR RUFF }
                          of byte;
  NTRUMP_S_T09:           array[0..3]     { REAL NUMBER OF TRUMPS IN EACH SIDE }
                          of byte;
  ME0_T09:                array[0..1]     { NUMBER OF NO-LOSE ENTRY TO NORTH/SOUTH }
                          of byte;
  CLS_T09:                byte;           { CURRENT LEAD SIDE             }
                                          { 0=NORTH, 1=SOUTH, 7=OPPONENTS }
  TRS_T09:                byte;           { 0=NOT A TRUMP SUIT, 1=TRUMP SUIT }
  FINESSE_T09, FINESSW_T09:  byte;        { COUNT SWITCH OF QUICK WINNERS TAKEN BY       }
                                          { FINESS TO EAST/WEST.                          }
                                          { 1=COUNT AS FINESS QUICK WINNERS, 0=NOT COUNT }
  HRW_S_T09:              array[0..1]     { NUMBER OF HIGH TRUMPS FOR HIGH-RUFF (NS)}
                          of byte;
  OPPTOPTR_T09:           byte;           { OPPTOPTR=1 IF OPP HAS ONLY ONE TOP TRUMP }
                                          {         =0 OTHERWISE }

                                       { ===== SPLAY OUTPUT DATA =================== }

  EF1_T09:                byte;           { NEEDED ENTRY TO CASH W1 }
                                          { 0=NEED 1 ENTRY   TO NORTH   }
                                          { 1=NEED 2 ENTRIES TO NORTH   }
                                          { 2=NEED 1 ENTRY   TO SOUTH   }
                                          { 3=NEED 2 ENTRIES TO SOUTH   }
                                          { 7=NO ENTRY NEEDED.      }
  W0_S_T09:               byte;           { NO-LOSE WINNERS }
  W0T_S_T09:              array[0..1]     { NO-LOSE WINNERS BY NORTH/SOUTH'S RUFF }
                          of byte;
  E0_T09:                 array[0..1]     { USED ENTRY TO NORTH/SOUTH FOR CASH W0 }
                          of byte;
  GE0_T09:                array[0..1]     { GENERATED ENTRY TO NORTH/SOUTH }
                          of byte;
  GE0COM_T09:             byte;           { GENERATED ENTRY TO BOTH SIDE }
  EP_T09:                 byte;           { AVAILABILITY OF CURRENT LEAD SIDE }
                                          { 1=YES, 0=NO                       }
  GEP_T09:                byte;           { KEEP OF LEAD SIDE IF EP=1 }
                                          { 1=YES, 0=NO }
  W1_T09:                 byte;           { 1-LOSE WINNERS }
  W1T_S_T09:              array[0..1]     { 1-LOSE WINNERS BY NORTH/SOUTH'S RUFF }
                          of byte;
  W2_T09:                 byte;           { 2-LOSE WINNERS }
  LL1_T09:                byte;           { OPPONENT'S WINNER FOR CASH W1        }
                                          {-1=NEED TO CASH OPPONENT'S TRUMP.     }
                                          { 0=OPPONENT'S NO-LOSE WINNER OR RUFF. }
                                          { 1=            1                      }
                                          { 2=            2 OR MORE LOSE WINNER  }
                                          { 7=NO 1-LOSE WINNERS (W1=0).          }
  ET1_T09:                byte;           { NEEDED ENTRY TO ESTABLISH W1.        }
                                          { BIT 0-3: 0=NEED ONE ENTRY TO NORTH   }
                                          {          1=NEED TWO ENTRY TO NORTH   }
                                          {          2=NEED ONE ENTRY TO SOUTH   }
                                          {          3=NEED TWO ENTRY TO SOUTH   }
                                          {          7=NO ENTRY NEEDED.          }
                                          { BIT 4-7: WINNERS THAT CAN BE CASHED  }
                                          {          WITHOUT ENTRY               }
  WE0_S_T09:              byte;           { NO-LOSE WINNERS WHICH CAN NOT CASHED }
                                          { BECAUSE LACK OF ENTRY                }
  KE_T09:                 array[0..1]     { ENTRY KEEP SWITCH OF E0N/E0S. 0=NO, 1=KEEP }
                          of byte;
  TE_T09:                 array[0..1]
                          of byte;
  BL_T09:                 array[0..1]
                          of byte;
  FSW_T09:                byte;
  NHR_T09:                array[0..1]     { NUMBER OF HIGH-RUFF BY NORTH/SOUTH }
                          of byte;
  TOPW_T09, POVT_T09:     byte;

  EWRFSIDE_T09:           byte;           { RUFF SIDE NO. (2 OR 3) IF EW RUFF NS TOP WINNER }
                                          { 0 = OTHERWISE                                   }

                                       { ===== STRAT  WORK AREA ==================== }
  ALPHBETA_T09:           array[0..3,0..12] of word;
                                          {--- Assembler Notation ---}
                                          { array[0..12,0..3] }

  PLE2_T09:               array[0..8,0..15] of byte;
                                          {--- Assembler Notation ---}
                                          { PLE2(0..15,0..8) }

  FACTFLG_T09:            byte;
  CXSAVE_T09:             word;

                                       { ===== HGENP  WORK AREA ==================== }
  DEALTRIAL_T09,
  DCLSUITW_T09, KQFLAG_T09,
  CNTSIGW_T09, CNTCARDW_T09,
  CARD10_T09, CARD9_T09,
  CARD8_T09, CARD7_T09,

  HLEADW_T09, HSUIT_T09,
  XSUIT_T09, XLEADW_T09,
  XCARDW_T09, HCARDW_T09,
  K2LEADW_T09, K2CARDW_T09,
  L2LEADW_T09, L2CARDW_T09,
  ZEROTWOW_T09, AKCOUNT_T09,
  ACOUNT_T09, KQCOUNT_T09, AQTCOUNT_T09,
  QJCOUNT_T09, JTCOUNT_T09, AKTCOUNT_T09,
  JCOUNT_T09, HIGHERC_T09,
  DUMMYW_T09, PLSIDE_T09,
  MHSUIT_T09, OPPDECLS_T09,
  MHSIDEW_T09, MHCARDW_T09,
  DECLLEN_T09,
  DRPSUIT_T09, DRPSIDEW_T09,
  DRPCARD1W_T09,DRPCARD2W_T09,
  APPLYQS_T09, CNTLOOP_T09,
  SCN2_T09, SCN3_T09:               byte;

  PNACE_T09:              array[0..3] of byte;
  NACEPLY_T09:            array[0..3] of byte;
  TKINGPLY_T09:           array[0..3] of byte;
  DIFFHCP_T09:            array[0..3] of byte;

  DFACT_T09, LOOPP_T09,
  SCN_T09:                word;

                                       { ===== CMP2  WORK AREA ===================== }

  BLKA_T09, BLKB_T09,
  PTDECLS_T09, EQFLAG_T09, TRAFTCASH_T09,
  SBLKA_T09, SBLKB_T09,
  DHIGHA_T09, DHIGHB_T09,
  PSAFIN_T09, PSBFIN_T09,
  TRBOTH_T09, FINJUMP_T09,
  GA_T09, GB_T09, DFF0_T09,
  PTSIDE_T09, PTSIDE1ST_T09,
  TSHORT0_T09, TSHORT3_T09,
  ELIMIN_A_T09, ELIMIN_B_T09,
  TOPWIN_T09, ANOTHERF_T09,
  TOPWIN_A_T09, TOPWIN_B_T09,
  VOID_A_T09, VOID_B_T09,
  RUFFN_A_T09, RUFFN_B_T09,
  TFA2_T09, TFB2_T09,
  TFA_T09, TFB_T09, ENOUGHTOP_T09,
  ENOUGHTRP_T09, DEEPFIN_T09,
  HIGH1ST_T09, ALLHIGH_T09,
  AKSPLIT_T09, HCOVER_T09,
  TOPTRUMP_T09, DUCKFLG_T09:         byte;
  HCMASK_T09,
  CMPTRP1_T09, CMPTRP2_T09,
  HANDA_T09, HANDB_T09:              word;

                                       { ===== NEXTTR  WORK AREA =================== }

  SAVE_T09:   array[0..8,0..255] of byte; {--- Assembler Notation ---}
                                          { SAVE(0..255,0..8) }
                                          { SAVE[I,J]: DATA SAVE AREA        }
                                          {            FOR J-TH DEPTH SEARCH }

  SUIT2A_T09, RNK2A_T09,
  SUIT2B_T09, RNK2B_T09,
  SUIT1A_T09, RNK1A_T09,
  SUIT1B_T09, RNK1B_T09:     array[0..3] of byte;

  PLEF_T09:                  array[0..7] of byte;     { PLE TABLE WORK}

  WIN1X_T09, WINT1X_T09,
  LOSE1X_T09, LOSET1X_T09,
  WIN2X_T09, WINT2X_T09,
  LOSE2X_T09, LOSET2X_T09,
  WIN3X_T09, WINT3X_T09,
  LOSE3X_T09, LOSET3X_T09,
  WIN4X_T09, WINT4X_T09,
  LOSE4X_T09, LOSET4X_T09,
  WIN5X_T09, WINT5X_T09,
  LOSE5X_T09, LOSET5X_T09,
  PATREP_T09, TFLGF_T09,
  SBLKF_T09:                 byte;
  SIDE4TH_T09:               word;

                                       { ===== TPOST  WORK AREA ==================== }

  PRNKW_T09:                 array[0..3] of byte;
  ESTFLG_T09, NTURNLOS_T09,
  OPPMAX_T09,
  OPPMIN_T09, OPPSUM_T09,
  OPPSUMORG_T09:             byte;

                                       { ===== WLTABL  WORK AREA =================== }

  K1_T09, K2_T09, K3_T09, K4_T09,
  K5_T09, K6_T09, K7_T09, K8_T09:  longword;

                                       { ===== EXA  WORK AREA ====================== }

  TRUMP_A_T09:               array[0..3] of byte;

                                       { ===== EXB  WORK AREA ====================== }

  TRUMPE_B_T09, TRUMPW_B_T09,
  NSTMAX_B_T09, EWTMAX_B_T09,
  TCSAVE_B_T09, LOSET1_T09,
  LOSET2_T09, TRLOSEA_T09:   byte;

  MUSTHRUF_T09, LOWRUF_T09:  array[0..3] of byte;

                                       { ===== EXC  WORK AREA ====================== }

  TRUMPN_C_T09, TRUMPS_C_T09,
  TRUMPE_C_T09, TRUMPW_C_T09,
  NSTMAX_C_T09, EWTMAX_C_T09,
  RUFFE_T09, RUFFW_T09,
  TCSAVE_C_T09, WR1SAVE_T09,
  TRLOSEB_T09:                byte;

  WL_TEMP_T09:                array[0..7] of byte;

                                       { ===== EXPECT  WORK AREA =================== }

  W0REST_T09, L0REST_T09,
  L13_T09, WST13_T09, WL13_T09,
  WINT0_T09, LOSET0_T09, LOSER1_T09,
  W0B_T09, L0B_T09,
  W11_E_T09, W12_E_T09,
  LST11_E_T09, LST12_E_T09,
  LL11_E_T09, LL12_E_T09,
  L11_T09, L12_T09,
  WST11_T09, WST12_T09,
  WL11_T09, WL12_T09,
  W0A_T09, L0A_T09,
  WE0S1_E_T09, WE0S2_E_T09,
  WE0X1_E_T09, WE0X2_E_T09,
  WIN1_T09, WIN2_T09,
  LOSE1_T09, LOSE2_T09,
  LE0S1_T09, LE0S2_T09,
  LE0X1_T09, LE0X2_T09,
  WELF_T09, LELF_T09,
  LEST_T09, TPWIN_T09,
  TRKSAVE_T09, FSWTW_T09,
  FSWTL_T09, WE1_E_T09,
  LE1_T09, ATTKDECL_T09,
  ATTKSIDE_T09, CASHTRP_T09,
  W2FLG_T09, L2FLG_T09,
  TPRATT_T09, TPRDEF_T09,
  TPLATT_T09, TPLDEF_T09,
  TPMXATT_T09, TPMXATT2_T09,
  TPMXDEF_T09:             byte;
  EXALPHA_T09:             word;
  LS0_T09:                 array[0..3] of byte;

                                       { ===== DCARD  WORK AREA ==================== }

  SSIDEM_T09:   byte;                     { DISCARDED SIDE.  0=N OR E, 1=S OR W }
  NSUITM_T09:   byte;                     { NUMBER OF DISCARD }
  NWINM_T09:    byte;                     { NUMBER OF WINNER }
  LOSEM_T09:    byte;
  LOSEDM_T09:   byte;
  LOSED_T09:    byte;                     { NUMBER OF LOSERS BEFOR DISCARD }
  RUFFD_T09:    byte;                     { NUMBER OF RUFF }
  DW0_T09:      byte;                     { NUMBER OF DISCARD BEFOR RUFF }
  NSMIND_T09:   byte;
  W0ADJ_T09:    byte;
  TESTFLAG_T09: word;
  WS0_D_T09:      array[0..3] of byte;    { NO-LOSE WINNERS IN EACH SUITS }

                                       { ===== HPLAY  WORK AREA ==================== }

  CLSR_T09:     byte;                     { CURRENT LEAD SIDE AVAILABILITY }
                                          { FOR ESTABLISH 1-LOSE WINNERS   }
                                          { 0=NORTH'S LEAD IS AVAILABLE    }
                                          { 1=SOUTH'S LEAD IS AVAILABLE    }
                                          { 7=LEAD SIDE IS NOT AVAILABLE   }
  IBLK_T09:     array[0..1] of longword;
  INDEX_T09:    array[0..3] of longword;  { INDEX POINTER TO SPLAY OUTPUT PARAMETER   }
                                          { TABLE. DECENDING ORDER OF THE VALUE OF W0 }
  WSINDEX_T09:  longword;                 { INDEX POINTER TO WSUIT }
  DSINDEX_T09:  longword;                 { INDEX POINTER TO DSUIT }
  TSINDEX_T09:  longword;                 { INDEX POINTER TO TSUIT }
  ESTINDEX_T09: longword;                 { INDEX POINTER TO ESTABLISH SUIT }
  SPOUT_T09:    array[0..3,0..29] of byte;{--- Assembler Notation ---}
                                          { SPOUT(0..29,0..3) }
  E0NADJST_T09: array[0..3] of byte;
  E0SADJST_T09: array[0..3] of byte;

  BLOCK_T09:    array[0..1] of byte;
  GE0T_T09:     array[0..1] of byte;
  W0TORG_T09:   array[0..1] of byte;
  MAXRUF_T09:   array[0..1] of byte;

  ITER_T09, E0NT_T09, E0ST_T09,
  KENT_T09, KEST_T09,
  GE0COMT_T09, EPT_T09, GEPT_T09,
  CHECK_T09, CHK_T09,
  TENT_T09, TEST_T09,
  AFTERRUF_T09, TOPWT_T09,
  HRN_T09, HRS_T09,
  E0NTSUIT_T09, E0STSUIT_T09,
  FINESS_T09, WR1NOENT_T09,
  POVT1N_T09, POVT1S_T09,

  ENT1N_T09, ENT1S_T09,
  GN_T09, GS_T09, GC_T09,
  TRCASH_T09, MINW0_T09,
  POVT2N_T09, POVT2S_T09,
  SUITI_T09, TRENTN_T09, TRENTS_T09,
  HRWN_H_T09, HRWS_H_T09,
  RUFFBYE_T09, RUFFBYW_T09,
  W1TNTOT_T09, W1TSTOT_T09,
  LEAD_ORG_T09 :              byte;

  DLTRANK_T09:                word;

  BUFWPOINT_T09:             longword;
  BUFHPOINT_T09:             longword;
  BUFPOINT_T09:              longword;

  MASKW_T09, CASHFLAG_T09:   word;

  NSMAX_T09, NSMIN_T09,
  EWMAX_T09, EWMIN_T09:   byte;
  LONG_T09, SHORT_T09:    byte;           { LONG/SHORT SIDE.  0=NORTH, 1=SOUTH }
  NTRICK_T09:             byte;           { NUMBER OF TRICKS TO BE CASHED }
  CBLOCKF_T09:            byte;           { COMPLETE BLOCKING FLAG, 0=NO, 1=BLOCKING }
  BLOCKF_T09:             byte;           { WINNER BLOCKING FLAG, 0=NO, 1=BLOCKING }
  BLK2ND_T09:             byte;           { 2ND WINNER OMPLETE BLOCKING FLAG, 0=NO, 1=BLOCKING }
  EWRUFF_T09:             byte;           { NUMBER OF TRICKS UNTIL EW CAN RUFF }
  PICKUP_T09:             byte;           { 2ND LOSER PICKUP FLAG }
  W0BOTH_T09:             byte;
  W1FLAG_T09:             byte;


  NTW_T09:                array[0..2]    { 0=NUMBER OF 1ST WINNER CARD }
                          of byte;       { 1=NUMBER OF 2ND WINNER CARD }
                                        { 2=NUMBER OF 3RD WINNER CARD }
  NTL_T09:                array[0..2]   { 0=NUMBER OF 1ST LOSER  CARD }
                          of byte;      { 1=NUMBER OF 2ND LOSER  CARD }
                                        { 2=NUMBER OF 3RD LOSER  CARD }

  NTWP_T09:               array[0..3]   { 0=POINTER TO 1ST WINNER CARD (=0) }
                          of byte;      { 1=POINTER TO 2ND WINNER CARD }
                                        { 2=POINTER TO 3RD WINNER CARD }
                                        { 3=WORK AREA }
  NTLP_T09:               array[0..3]   { 0=POINTER TO 1ST LOSER  CARD (=0) }
                          of byte;      { 1=POINTER TO 2ND LOSER  CARD }
                                        { 2=POINTER TO 3RD LOSER  CARD }
                                        { 3=WORK AREA }
  NTWMASK_T09:            array[0..2]   { 0=MASK BIT OF 1ST WINNER CARD }
                          of word;      { 1=MASK BIT OF 2ND WINNER CARD }
                                        { 2=MASK BIT OF 3RD WINNER CARD }
  NTLMASK_T09:            array[0..2]   { 0=MASK BIT OF 1ST LOSER  CARD }
                          of word;      { 1=MASK BIT OF 2ND LOSER  CARD }
                                        { 2=MASK BIT OF 3RD LOSER  CARD }

  NTW1OLD_T09, NCASH_T09, NNL1SIDE_T09,
  SCASH_T09, NSMIN0_T09, EWMAX0_T09,
  HRUFF_T09, JMPI1_T09, ENTRYI1_T09,
  EV_T09, STEAL_T09, NTL1OLD_T09,
  PICKUPET_T09, RUFFSIDE_T09,
  FEFLAG_T09, DROPFLG_T09:           byte;

{********** Cache Buffer Area *********************************************** }

{ バッファエリアは基本は Thread ローカル変数であり　asm_MCLOOP_BODY　の
  先頭でクリヤする。initp, initb, play でのグローバル変数のクリヤはそのまま。 }

  BUF7AREA1_T09:          array[0..65535,0..63] {  7TH trick results buffer area 1 (4MB) }
                          of byte;
  BUF6AREA1_T09:          array[0..65535,0..63] {  8TH trick results buffer area 1 (4MB) }
                          of byte;
  BUF5AREA1_T09:          array[0..65535,0..63] {  9TH trick results buffer area 1 (4MB) }
                          of byte;
  BUF4AREA1_T09:          array[0..65535,0..63] { 10TH trick results buffer area 1 (4MB) }
                          of byte;
  BUF3AREA1_T09:          array[0..65535,0..63] { 11TH trick results buffer area 1 (4MB) }
                          of byte;
  BUF2AREA1_T09:          array[0..65535,0..63] { 12TH trick results buffer area 1 (4MB) }
                          of byte;

  BUF7AREA2_T09:          array[0..65535,0..63] {  7TH trick results buffer area 2 (4MB) }
                          of byte;
  BUF6AREA2_T09:          array[0..65535,0..63] {  8TH trick results buffer area 2 (4MB) }
                       of byte;
  BUF5AREA2_T09:          array[0..65535,0..63] {  9TH trick results buffer area 2 (4MB) }
                       of byte;
  BUF4AREA2_T09:          array[0..65535,0..63] { 10TH trick results buffer area 2 (4MB) }
                       of byte;
  BUF3AREA2_T09:          array[0..65535,0..63] { 11TH trick results buffer area 2 (4MB) }
                       of byte;
  BUF2AREA2_T09:          array[0..65535,0..63] { 12TH trick results buffer area 2 (4MB) }
                       of byte;

  BUF7POINT_T09,
  BUF6POINT_T09,
  BUF5POINT_T09,
  BUF4POINT_T09,
  BUF3POINT_T09,
  BUF2POINT_T09:          longword;

implementation
end.
