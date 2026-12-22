unit asmVar_T14; 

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

  R1SEED_T14:   word;
  R2SEED_T14:   word;
                                          { GENERATED HAND TABLE AT THE START OF TRICK. }
  NTP_T14:      array[0..3] of byte;      { These variables are basically work are for  }
  NSUITP_T14:   array[0..3,0..3] of byte; { Thread routines. But Known hands (dummy and }
  RNKP_T14:     array[0..3,0..3] of word; { player himself's) are refered from STRAT.   }

{ -----< IN / OUT >----- OUT is summarized }

  FREQP_T14, FTOP_T14,
  FMAKE_T14, FDOWN_T14,
  GAMMA_T14,
  FFINE_T14, FFTOT_T14,
  FWIN0_T14, FLOSE0_T14,
  FWINT_T14, FWIN_T14,
  FLOSE_T14, FFREQ_T14:      array[0..3,0..12] of word;    {--- Assembler Notation ---}
                                                           { array[0..12,0..3] }
  BTSUM_T14:                 word;
  ALLW0L0_T14, ALLW1L1_T14:  byte;

  NSAMPLE_T14:  word;

  NEXPECT_T14, NBRANCH_T14:  longword;    { USED FOR TIME LIMIT CHECKING. }
                                          { ONLY THREAD 01 IS OUTPUTTED.  }
{ -----< IN / WORK >----- NO OUTPUT }

  TRK_T14:      byte;                     { THE REST OF THE TRICKS AT THE END OF SEARCH }
  LEADP_T14:    byte;                     { LEAD SIDE AT THE START OF SEARCH }
  NTURN_T14:    byte;                     { TURN NO. OF THE 1ST PLAYER OF THE TRICK }
  PSUIT_T14:    array[0..3] of byte;      { PSUIT(I): SUIT NO. OF PLAYED CARD, SIDE I}
  PRNK_T14:     array[0..3] of byte;      { RANK(I):  RANK OF PLAYED CARD, SIDE I }
  BFKSIDE_T14:  array[0..3] of byte;      { KEY CARD SIDE OF CURRENT SAMPLE }

  ISERCH_T14:   byte;                     { CURRENT DEPTH OF RECURSIVE CALL }
  USEINFO_T14:  byte;

  WEHALF_T14,LEHALF_T14:     array[0..3,0..12] of word;    {--- Assembler Notation ---}
                                                           { array[0..12,0..3] }

{ -----< OUT ONLY,  Thread 01 ONLY >----- }

{ 以下のバッファエリアは基本は Thread ローカル変数であり　asm_MCLOOP_BODY　の
  先頭でクリヤする。デバッグ情報でキャッシュの情報を出力するためにスレッド 01
  のみグローバルに保存する。initp, initb, play でのグローバル変数のクリヤはそのまま。 }

  SPLAY_HIT1_T14, SPLAY_HIT2_T14, SPLAY_NOHIT_T14,
  HPLAY_HIT1_T14, HPLAY_HIT2_T14, HPLAY_NOHIT_T14,
  WLTAB_HIT1_T14, WLTAB_HIT2_T14, WLTAB_NOHIT_T14,
  BUF7_HIT1_T14, BUF7_HIT2_T14, BUF7_NOHIT_T14,
  BUF6_HIT1_T14, BUF6_HIT2_T14, BUF6_NOHIT_T14,
  BUF5_HIT1_T14, BUF5_HIT2_T14, BUF5_NOHIT_T14,
  BUF4_HIT1_T14, BUF4_HIT2_T14, BUF4_NOHIT_T14,
  BUF3_HIT1_T14, BUF3_HIT2_T14, BUF3_NOHIT_T14,
  BUF2_HIT1_T14, BUF2_HIT2_T14, BUF2_NOHIT_T14:    longword;

  BUFWLTAB1_T14:          array[0..65535,0..47]   { WLTABLE results buffer area 1 (3MB) }
                       of byte;
  BUFWLTAB2_T14:          array[0..65535,0..47]   { WLTABLE results buffer area 2 (3MB) }
                       of byte;
  BUFHPTAB1_T14:          array[0..65535,0..127]  { HPLAY results buffer area 1 (8MB) }
                       of byte;
  BUFHPTAB2_T14:          array[0..65535,0..127]  { HPLAY results buffer area 2 (8MB) }
                       of byte;
  BUFFAREA1_T14:          array[0..65535,0..63]   { SPLAY results buffer area 1 (4MB) }
                       of byte;
  BUFFAREA2_T14:          array[0..65535,0..63]   { SPLAY results buffer area 2 (4MB) }
                       of byte;


{========== Thread Local Variables ===========================================}
{
            各スレッドのローカル変数。同じ名前のグローバル変数がある。        }

{********** Local Variables for HGENP group routine ************************* }

  HAND_T14:     array[0..3,0..3] of         { HAND(I,J): GENERATED CARD HOLDING }
                word;                       {            OF SIDE I,SUIT J.      }
  AGSUITW_T14:  byte;                       { AGREED SUIT NO OF SIDE I. }
                                            { $FF=NO RKCB CONDITION     }
  OPLENCHK_T14: byte;
  NSCARD_T14:   byte;
  NSUITMN_T14:  array[0..3,0..3] of byte;
  NSUITMX_T14:  array[0..3,0..3] of byte;
  NSUITMNO_T14: array[0..3,0..3] of byte;
  HCPMN_T14:    array[0..3] of byte;
  HCPMX_T14:    array[0..3] of byte;
  VOIDR_T14:    array[0..3,0..3] of byte;
  CSTAT_T14:    array[0..3,1..13] of byte;  {--- Assembler Notation ---}
                                            { CSTAT(1..13,0..3)        }
  RHND_T14:     array[0..3,1..13] of byte;  {--- Assembler Notation ---}
                                            { RHND(1..13,0..3)         }

  HCPR_T14:     array[0..3] of byte;        { Strat ではGLOBAL変数が参照される }
  DPR_T14:      array[0..3] of byte;
  NTR_T14:      array[0..3] of byte;
  NSUITR_T14:   array[0..3,0..3] of byte;
  NHONOR_T14:   array[0..3,0..3] of byte;
  NTHONOR_T14:  array[0..3,0..3] of byte;
  RNKR_T14:     array[0..3,0..3] of word;
  NACER_T14:    array[0..3] of byte;
  NKINGR_T14:   array[0..3] of byte;
  TKINGR_T14:   array[0..3] of byte;
  TQUEENR_T14:  array[0..3] of byte;
  CFIT_T14:     word;
                                       { ===== RNDHND  WORK AREA =================== }
  SCARD_T14:    array[1..52] of byte;
  SHCPT_T14:    byte;

  SNT_T14:      array[0..3] of byte;
  DST_T14:      array[0..3] of byte;
  DSUITMN_T14:  array[0..3,0..3] of byte;
  DSUITMX_T14:  array[0..3,0..3] of byte;
  DHCPMN_T14:   array[0..3] of byte;
  DHCPMX_T14:   array[0..3] of byte;
  DSUITMNS_T14: array[0..3] of byte;
  DSUITMXS_T14: array[0..3] of byte;
  DHCPMNS_T14:  byte;
  DHCPMXS_T14:  byte;
  FLG_T14:      array[0..3] of byte;
  RNPTR_T14:    word;
  RANDN_T14:    array[1..106] of word;{ 52 words * 2 SET + 2 words (NEXT NUMBER) }
  K_T14:        byte;
  L_T14:        byte;
  KH_T14:       byte;
  DERAND_T14:   byte;
  DESIDE_T14:   word;

                                       { ===== CLHDP  WORK AREA ==================== }
  FACE_T14:     array[0..3,0..3] of byte;
  NSUITX_T14:   array[0..3,0..3] of byte;
  TSUBKQJ_T14:  array[0..3] of byte;
  CSUITW_T14:   word;

                                       { ===== HANDI  WORK AREA ==================== }
  RANKW_T14:    array[0..3,0..12] of byte; {--- Assembler Notation ---}
                                           { RANKW(0..12,0..3)        }
  HSUITW_T14:   word;

                                       { ===== HGENP  WORK AREA ==================== }
  RHNDW_T14 :   array[0..3,1..13] of byte; {--- Assembler Notation ---}
                                           { RHNDW(1..13,0..3)        }
  TPMN_T14:     array[0..3] of byte;
  TPMX_T14:     array[0..3] of byte;
  SAHDP_T14 :   word;                 { DEFFERENCE FROM GIVEN CONDITION. }
  FLAG_T14 :    byte;                 { 0 : FIND HAND ON CONDITION  }
                                      { 1: NOT FIND HAND ON CONDITION }

                                   { ===== HEVAL, SERTBL, CHKHIS, HANDO, PLYTRK  WORK AREA ========= }

  TP_T14:       array[0..3] of byte;  { TP(I):  TOTAL POINT OF SIDE I (HCP+DP)    }
  HCP_T14:      array[0..3] of byte;  { HCP(I): HIGH CARD POINTS OF SIDE I.       }
  HCP_S_T14:    array[0..3] of byte;  { HCP(I): SIMPLE HIGH CARD POINTS OF SIDE I.}
  DP_T14:       array[0..3] of byte;  { DP(I):  DISTRIBUTIONAL POINTS OF SIDE I.  }
  LEN_T14:      array[0..3,0..3] of   { LEN(I,J):  SUIT LENGTH OF SIDE I,SUIT J   }
                byte;
  STRG_T14:     array[0..3,0..3] of   { STRG(I,J): SUIT STRENGTH OF SIDE I,SUIT J.}
                byte;
  CTRLT_T14:    array[0..3,0..3] of   { CTRLT(I,J):SUIT CONTROL OF SIDE I,        }
                byte;                 {            SUIT J.(SUIT CONTRACT)         }
  CTRLN_T14:    array[0..3,0..3] of   { CTRLN(I,J):SUIT CONTROL OF SIDE I,        }
                byte;                 {            SUIT J.(NOTRUMP CONTRACT)      }

  PLYTRK_T14:   array[0..3] of byte;  { PLYTRK(I): 2*(PLAYING TRICKS) OF SIDE I }

  NSIDE_T14:    byte;                 { CURRENT BID SIDE }

  LPT_T14:      array[0..3] of byte;  { LPT(I):  LONG SUIT POINT OF SIDE I }
  APT_T14:      array[0..3] of byte;  { APT(I):  ACE POINT OF SIDE I       }
                                      { ACE=0.5, Q & J=-0.25, MAX=1, MIN=0 }
  D4333_T14:    array[0..3] of byte;
  PLYEXTRA_T14: array[0..3] of byte;

  HCPPLUS_T14:  array[0..3] of byte;
  LPPLUS_T14:   array[0..3] of byte;
  SUBKQJ_T14:   array[0..3] of byte;
  ADDHCP_T14, ADDTP_T14:   byte;

                                       { ===== SERBID  WORK AREA =================== }
  NOPBIDS_T14, OMAT_T14, OPRT_T14: byte;
  OI_T14:                          word;

                                       { ===== SERTBL  WORK AREA =================== }
  BIDTBL_T14:   array[0..19] of byte;
  ACE_T14:      array[0..3]  of byte;
  KING_T14:     array[0..3]  of byte;
  QUEEN_T14:    array[0..3]  of byte;

  SLAMZONE_T14, DIFFSOL_T14,
  SSIDE_T14,    MAT_T14,
  VL_T14,       FIT9_T14,
  DPMAX_T14,    MATMINUS_T14,
  MINOR4_T14,   NCONTROL_T14:  byte;
  FITRULE_T14:                 word;

  CHKFLG_T14:   byte;
  SHPT_T14:     byte;
                                       { ===== HEVAL  WORK AREA ==================== }
  DPMINUS_T14:               array[0..3] of byte;
  HCPSUB1_T14, TEN9_T14, TEN9_W_T14,
  NENTRY_T14, QJDBLTON_T14:  byte;
  HANDIJ_T14:                word;
  GOOD5CARD_T14:             array[0..3] of byte;

{********** Local Variables for CARDPLAY group routine ********************** }

  PTURN_T14:           byte;              { TURN NO. OF THE TARGET PLAYER TO CALCULATE }

  PLEA_T14, PLEB_T14,
  PLEC_T14, PLED_T14,
  PLEE_T14:            array[0..15] of byte; { PLE TABLE }

  PLEY_T14, PLEZ_T14:  array[0..15] of byte; { PLEZ TABLE }
  PLEY_TRP_T14,
  PLEZ_TRP_T14: byte;

  TCHECK_T14:   byte;                     { TRUMP HOLDING FLAG. 1=BOTH SIDE }

  CWINT_T14:    byte;                     { PLAYER'S TRUMP WINNERS }
  CWIN0_T14:    byte;                     { PLAYER'S QUICK WINNERS }
  CLOSE0_T14:   byte;                     { PLAYER'S QUICK LOSERS }
  PSX_T14:      byte;                     { SUIT NO. OF PLAY CARD }
  PRX_T14:      byte;                     { RANK OF PLAY CARD }

                                     { ===== BOTH FINESS SUIT INFORMATION ============= }
                                     {       DECLARER SIDE AND NOT TRUMP SUIT ONLY      }
  BFTYPE_T14:   array[0..3] of byte; { BFTYPE(I): BOTH FINESS TYPE OF SUIT I.   }
                                     { 0=NON BOTH FINESS SUIT                   }
                                     { 1=AJ-KT TYPE, 2=KT-Q9 TYPE, 3=Q9-J8 TYPE }
  BFTLEN_T14:   array[0..3] of byte; { TOTAL NUMBER OF BOTH FINESS SUIT IN DECLARER SIDE }
  BFTLENOPP_T14:array[0..3] of byte; { TOTAL NUMBER OF BOTH FINESS SUIT IN DEFENDER SIDE }
  BFKEY_T14:    array[0..3] of byte; { 0=KEY CARD SIDE IS SAME AS PREVIOUS SAMPLE }
                                     { 1=KEY CARD SIDE IS DIFFERENT FROM PREVIOUS SAMPLE }

  BFTLENW_T14, BFTLENOPPW_T14, BFTYPEW_T14:    byte;

  ORSIDE_T14,
  DFF_T14, ESIDE_T14,
  WP_T14, LP_T14,
  TDBLDMY2_T14, TDBLDMY3_T14,
  DBLDMY_T14, DBLDMY2_T14, DBLDMY3_T14,
  HFLAG_T14, HFLAG3_T14, CHNG_T14,
  CHNGFLG_T14:                                 byte;

                                       { ===== EXA INPUT DATA ====================== }

  NT_A_T14:     array[0..3] of      byte;  { HAND TABLE FOR EXB }
  NSUIT_A_T14:  array[0..3,0..3] of byte;
  RNK_A_T14:    array[0..3,0..3] of word;
  TRK_A_T14:    byte;
  LEAD_A_T14:   byte;
  TSUIT_A_T14:  byte;

  WLTB_T14:     array[0..17,0..7] of byte; {--- Assembler Notation ---}
                                           { WLTB(0..7,0..17)                }
                                           { WIN-LOSE TABLE (1)-(18)         }
                                           { WLTB(I): WIN, WIN0, WINT, WINE, }
                                           {          LOSE,LOSE0,LOSET,LOSEE }

                                       { ===== EXB INPUT DATA ====================== }

  NT_B_T14:     array[0..3] of byte;       { HAND TABLE FOR EXB }
  NSUIT_B_T14:  array[0..3,0..3] of byte;
  RNK_B_T14:    array[0..3,0..3] of word;
  TRK_B_T14:    byte;
  LEAD_B_T14:   byte;
  TSUIT_B_T14:  byte;

  LCONA_B_T14:  byte;                     { 1-LOSE RUFF BY LEAD SIDE.  0=NO, 1=YES }
  OINDEX_B_T14: longword;                 { TOP ADDRESS OF WIN-LOSE TABLE (1) }

                                       { ===== EXC INPUT DATA ====================== }

  NT_C_T14:     array[0..3] of byte;      { HAND TABLE FOR EXC }
  NSUIT_C_T14:  array[0..3,0..3] of byte;
  RNK_C_T14:    array[0..3,0..3] of word;
  TRK_C_T14:    byte;
  LEAD_C_T14:   byte;
  TSUIT_C_T14:  byte;

  TCASH_C_T14:  byte;                     { CASHED TRUMP TRICKS }
  TRP_T14:      array[0..3] of byte;      { THE REST OF THE TRUMPS }
  LCONA_C_T14:  byte;                     { 1-LOSE RUFF BY LEAD SIDE.  0=NO, 1=YES }

  LCONB_T14:    byte;                     { NUMBER OF CONTROLS LOSED BY LEAD SIDE }
  RUFFN_T14:    byte;                     { NUMBER OF THE RUFF BY NORTH }
  RUFFS_T14:    byte;                     { NUMBER OF THE RUFF BY SOUTH }
  WSUIT_C_T14:  byte;                     { WINNER SUIT NO. FOR NO-LOSE DISCARD }
                                          { 4=NO DISCARD                        }
  DSUIT_C_T14:  byte;                     { DISCARDED SUIT NO, 4=NO DISCARD     }
  OINDEX_C_T14: longword;                 { TOP ADDRESS OF WIN-LOSE TABLE (1) }
  TRUMPN_B_T14: byte;
  TRUMPS_B_T14: byte;

                                       { ===== EXPECT INPUT DATA =================== }

  NT_E_T14:     array[0..3] of byte;      { HAND TABLE FOR EXPECT }
  NSUIT_E_T14:  array[0..3,0..3] of byte;
  RNK_E_T14:    array[0..3,0..3] of word;
  TRK_E_T14:    byte;
  LEAD_E_T14:   byte;
  TSUIT_E_T14:  byte;

  LCON_T14:     byte;                     { NUMBER OF CONTROLS TO BE LOST }
  TRUMP1_T14:   array[0..3] of byte;      { NUMBER OF TRUMPS FOR RUFF     }
                                          { WHEN COUNT NS SIDE WINNERS    }
  TRUMP2_T14:   array[0..3] of byte;      { NUMBER OF TRUMPS FOR RUFF }
                                          { WHEN COUNT EW SIDE WINNERS }

  WSUIT1_T14,                             { WINNER SUIT NO. FOR NO-LOSE DISCARD }
  WSUIT2_T14:   byte;                     { 4=NO DISCARD                        }
  DSUIT1_T14,
  DSUIT2_T14:   byte;                     { DISCARDED SUIT NO, 4=NO DISCARD     }


                                       { ===== EXPECT OUTPUT DATA ================== }

  WIN_E_T14:    byte;                     { NUMBER OF WINNERS IN LEAD SIDE }
  WIN0_E_T14:   byte;                     { QUICK WINNERS }
  WINT_E_T14:   byte;                     { TRUMP WINNERS }
  WINE_E_T14:   byte;                     { BIT 0-1:NO ENTRY QUICK WINNERS }
                                          {         LESS THAN TOTAL TRICKS }
                                          { BIT 2-3:FINESS QUICK WINNERS.  }
                                          { BIT 4-5:NO ENTRY QUICK WINNERS }
                                          {         OVER TOTAL TRICKS      }
                                          {         WE0-(BIT 0-1)          }
                                          { BIT 6-7:ENTRY FACTOR(0,1,2)    }
  LOSE_E_T14:   byte;                     { NUMBER OF LOSERS IN LEAD SIDE }
  LOSE0_E_T14:  byte;                     { QUICK LOSERS }
  LOSET_E_T14:  byte;                     { TRUMP LOSERS }
  LOSEE_E_T14:  byte;                     { LOWER: QUICK LOSERS WHICH CAN NOT      }
                                          {        BE CASHED BECAUSE LACK OF ENTRY }
                                          { UPPER: POTENTIAL LOSERS }

                                       { ===== DCARD INPUT DATA ==================== }

  LOSERF_T14:   byte;                     { 0=DISCARD THE QUICK LOSERS }
                                          { 1=DISCARD THE 2ND LOSERS }
  DSIDE_T14:    byte;                     { DISCARD SIDE. 0=NS, 1=EW }
  TSUIT_D_T14:  byte;
  TRUMP_D_T14:  array[0..3] of byte;      { NUMBER OF TRUMPS FOR RUFFIN EACH SIDE }

                                       { ===== DCARD INPUT/OUTPUT DATA ============= }

  NT_D_T14:     array[0..3] of byte;      { HAND TABLE FOR DCARD }
  NSUIT_D_T14:  array[0..3,0..3] of byte;
  RNK_D_T14:    array[0..3,0..3] of word;

                                       { ===== DCARD OUTPUT DATA =================== }

  WSUIT_D_T14:  byte;                     { WINNER SUIT NO. FOR NO-LOSE DISCARD }
                                          { 4=NO DISCARD                        }
  DSUIT_D_T14:  byte;                     { DISCARDED SUIT NO, 4=NO DISCARD     }

                                       { ===== HPLAY INPUT DATA ==================== }

  NT_H_T14:     array[0..3] of byte;      { HAND TABLE FOR HPLAY }
  NSUIT_H_T14:  array[0..3,0..3] of byte;
  RNK_H_T14:    array[0..3,0..3] of word;
  TRK_H_T14:    byte;
  LEAD_H_T14:   byte;
  TSUIT_H_T14:  byte;

  WSIDE_H_T14:  byte;                     { WINNER COUNT SIDE.  0=NS, 1=EW }
  TRUMP_H_T14:  array[0..3] of byte;      { NUMBER OF TRUMPS FOR RUFFIN EACH SIDE }
  WSUIT_H_T14:  byte;                     { WINNER SUIT NO. FOR NO-LOSE DISCARD }
                                          { 4=NO DISCARD                        }
  DSUIT_H_T14:  byte;                     { DISCARDED SUIT NO, 4=NO DISCARD     }
  MUSTHRUF_H_T14: array[0..3] of byte;    { HAVE TO RUFF BY HIGH CARD }

                                       { ===== HPLAY OUTPUT DATA =================== }

  W0_H_T14:     byte;                     { NO-LOSE WINNERS }
  WE0_H_T14:    byte;                     { NO-LOSE WINNERS WHICH CAN NOT CASHED }
                                          { BECAUSE LACK OF ENTRY                }
  W0T_H_T14:    array[0..1] of byte;      { W0T(I): NO-LOSE WINNERS BY RUFF }
                                          {         IN WINNER COUNT SIDE    }
                                          { W0T(1)=N OR E, W0T(2)=S OR W    }
  W11_H_T14:    byte;                     { 1-LOSE WINNERS }
  W12_H_T14:    byte;                     { 1-LOSE WINNERS }
  LST11_H_T14:  byte;                     { ESTABLISH SUIT NO FOR W11 }
  LST12_H_T14:  byte;                     { ESTABLISH SUIT NO FOR W12 }
  LL11_H_T14:   byte;                     { LOSER TYPE FOR W11              }
                                          {-1=NEED TO CASH OPPONENT'S TRUMP.     }
                                          { 0=NO-LOSE WINNER OF OPPONENT OR RUFF }
                                          { 1= 1-LOSE WINNER                     }
                                          { 2= 2 OR MORE LOSE WINNER             }
                                          { 7=W11 IS 0.                          }
  LL12_H_T14:   byte;                     { LOSER TYPE FOR W12           }

  WS0_T14:      array[0..3] of byte;      { NO-LOSE WINNERS IN EACH SUITS }
  WS1_T14:      array[0..3] of byte;      {  1-LOSE WINNERS IN EACH SUITS }
  WS0T_T14:     array[0..3] of byte;      { NO-LOSE WINNERS BY RUFF IN EACH SUITS }
  W1T_T14:      array[0..3,0..1] of byte; {--- Assembler Notation ---}
                                          { W1T(0..1,0..3) }
                                          { W1T(J,I): 1-LOSE WINNERS BY RUFF }
                                          {           OF SUIT I.             }
                                          {           J=1: RUFF BY N OR E    }
                                          {           J=2: RUFF BY S OR W    }

  WT0_T14:      byte;                     { NO-LOSE TRUMP WINNERS }
  WT1_T14:      byte;                     {  1-LOSE TRUMP WINNERS }
  WT2_T14:      byte;                     {  2-LOSE TRUMP WINNERS }
  WT3_T14:      byte;                     {  THE REST OF THE TRUMP WINNERS }
  TRLOSE_T14:   byte;                     { NUMBER OF TRUMP SUIT LOSER }
  WR0_T14:      byte;                     { NO-LOSE TRUMP WINNERS IF NO RUFF }
  WR1_T14:      byte;                     {  1-LOSE TRUMP WINNERS IF NO RUFF }
  WR2_T14:      byte;                     {  2-LOSE TRUMP WINNERS IF NO RUFF }
  WR3_T14:      byte;                     {  THE REST OF THE TRUMP WINNERS }
  WENT_T14:     byte;                     { REMAINING ENTRY FACTOR }

  HRNT_T14:     byte;                     { NUMBER OF HIGH RUFF BY N }
  HRST_T14:     byte;                     { NUMBER OF HIGH RUFF BY S }

  WE0S1_H_T14, WE0S2_H_T14,
  WE0X1_T14, WE0X2_T14,
  TCASH_H_T14, FSWT_T14,
  WE1_H_T14, W2FLG_H_T14:     byte;

                                       { ===== SPLAY INPUT DATA ==================== }

  NT_S_T14:               word;           { NUMBER OF CARDS IN THE SUIT }
  NN_T14:                 array[0..3]     { NUMBER OF CARDS IN EACH SIDE }
                          of byte;
  RN_T14:                 array[0..3]     { CARDS HOLDING IN EACH SIDE }
                          of word;

  TRUMP_S_T14:            array[0..3]     { NUMBER OF TRUMPS IN EACH SIDE FOR RUFF }
                          of byte;
  NTRUMP_S_T14:           array[0..3]     { REAL NUMBER OF TRUMPS IN EACH SIDE }
                          of byte;
  ME0_T14:                array[0..1]     { NUMBER OF NO-LOSE ENTRY TO NORTH/SOUTH }
                          of byte;
  CLS_T14:                byte;           { CURRENT LEAD SIDE             }
                                          { 0=NORTH, 1=SOUTH, 7=OPPONENTS }
  TRS_T14:                byte;           { 0=NOT A TRUMP SUIT, 1=TRUMP SUIT }
  FINESSE_T14, FINESSW_T14:  byte;        { COUNT SWITCH OF QUICK WINNERS TAKEN BY       }
                                          { FINESS TO EAST/WEST.                          }
                                          { 1=COUNT AS FINESS QUICK WINNERS, 0=NOT COUNT }
  HRW_S_T14:              array[0..1]     { NUMBER OF HIGH TRUMPS FOR HIGH-RUFF (NS)}
                          of byte;
  OPPTOPTR_T14:           byte;           { OPPTOPTR=1 IF OPP HAS ONLY ONE TOP TRUMP }
                                          {         =0 OTHERWISE }

                                       { ===== SPLAY OUTPUT DATA =================== }

  EF1_T14:                byte;           { NEEDED ENTRY TO CASH W1 }
                                          { 0=NEED 1 ENTRY   TO NORTH   }
                                          { 1=NEED 2 ENTRIES TO NORTH   }
                                          { 2=NEED 1 ENTRY   TO SOUTH   }
                                          { 3=NEED 2 ENTRIES TO SOUTH   }
                                          { 7=NO ENTRY NEEDED.      }
  W0_S_T14:               byte;           { NO-LOSE WINNERS }
  W0T_S_T14:              array[0..1]     { NO-LOSE WINNERS BY NORTH/SOUTH'S RUFF }
                          of byte;
  E0_T14:                 array[0..1]     { USED ENTRY TO NORTH/SOUTH FOR CASH W0 }
                          of byte;
  GE0_T14:                array[0..1]     { GENERATED ENTRY TO NORTH/SOUTH }
                          of byte;
  GE0COM_T14:             byte;           { GENERATED ENTRY TO BOTH SIDE }
  EP_T14:                 byte;           { AVAILABILITY OF CURRENT LEAD SIDE }
                                          { 1=YES, 0=NO                       }
  GEP_T14:                byte;           { KEEP OF LEAD SIDE IF EP=1 }
                                          { 1=YES, 0=NO }
  W1_T14:                 byte;           { 1-LOSE WINNERS }
  W1T_S_T14:              array[0..1]     { 1-LOSE WINNERS BY NORTH/SOUTH'S RUFF }
                          of byte;
  W2_T14:                 byte;           { 2-LOSE WINNERS }
  LL1_T14:                byte;           { OPPONENT'S WINNER FOR CASH W1        }
                                          {-1=NEED TO CASH OPPONENT'S TRUMP.     }
                                          { 0=OPPONENT'S NO-LOSE WINNER OR RUFF. }
                                          { 1=            1                      }
                                          { 2=            2 OR MORE LOSE WINNER  }
                                          { 7=NO 1-LOSE WINNERS (W1=0).          }
  ET1_T14:                byte;           { NEEDED ENTRY TO ESTABLISH W1.        }
                                          { BIT 0-3: 0=NEED ONE ENTRY TO NORTH   }
                                          {          1=NEED TWO ENTRY TO NORTH   }
                                          {          2=NEED ONE ENTRY TO SOUTH   }
                                          {          3=NEED TWO ENTRY TO SOUTH   }
                                          {          7=NO ENTRY NEEDED.          }
                                          { BIT 4-7: WINNERS THAT CAN BE CASHED  }
                                          {          WITHOUT ENTRY               }
  WE0_S_T14:              byte;           { NO-LOSE WINNERS WHICH CAN NOT CASHED }
                                          { BECAUSE LACK OF ENTRY                }
  KE_T14:                 array[0..1]     { ENTRY KEEP SWITCH OF E0N/E0S. 0=NO, 1=KEEP }
                          of byte;
  TE_T14:                 array[0..1]
                          of byte;
  BL_T14:                 array[0..1]
                          of byte;
  FSW_T14:                byte;
  NHR_T14:                array[0..1]     { NUMBER OF HIGH-RUFF BY NORTH/SOUTH }
                          of byte;
  TOPW_T14, POVT_T14:     byte;

  EWRFSIDE_T14:           byte;           { RUFF SIDE NO. (2 OR 3) IF EW RUFF NS TOP WINNER }
                                          { 0 = OTHERWISE                                   }

                                       { ===== STRAT  WORK AREA ==================== }
  ALPHBETA_T14:           array[0..3,0..12] of word;
                                          {--- Assembler Notation ---}
                                          { array[0..12,0..3] }

  PLE2_T14:               array[0..8,0..15] of byte;
                                          {--- Assembler Notation ---}
                                          { PLE2(0..15,0..8) }

  FACTFLG_T14:            byte;
  CXSAVE_T14:             word;

                                       { ===== HGENP  WORK AREA ==================== }
  DEALTRIAL_T14,
  DCLSUITW_T14, KQFLAG_T14,
  CNTSIGW_T14, CNTCARDW_T14,
  CARD10_T14, CARD9_T14,
  CARD8_T14, CARD7_T14,

  HLEADW_T14, HSUIT_T14,
  XSUIT_T14, XLEADW_T14,
  XCARDW_T14, HCARDW_T14,
  K2LEADW_T14, K2CARDW_T14,
  L2LEADW_T14, L2CARDW_T14,
  ZEROTWOW_T14, AKCOUNT_T14,
  ACOUNT_T14, KQCOUNT_T14, AQTCOUNT_T14,
  QJCOUNT_T14, JTCOUNT_T14, AKTCOUNT_T14,
  JCOUNT_T14, HIGHERC_T14,
  DUMMYW_T14, PLSIDE_T14,
  MHSUIT_T14, OPPDECLS_T14,
  MHSIDEW_T14, MHCARDW_T14,
  DECLLEN_T14,
  DRPSUIT_T14, DRPSIDEW_T14,
  DRPCARD1W_T14,DRPCARD2W_T14,
  APPLYQS_T14, CNTLOOP_T14,
  SCN2_T14, SCN3_T14:               byte;

  PNACE_T14:              array[0..3] of byte;
  NACEPLY_T14:            array[0..3] of byte;
  TKINGPLY_T14:           array[0..3] of byte;
  DIFFHCP_T14:            array[0..3] of byte;

  DFACT_T14, LOOPP_T14,
  SCN_T14:                word;

                                       { ===== CMP2  WORK AREA ===================== }

  BLKA_T14, BLKB_T14,
  PTDECLS_T14, EQFLAG_T14, TRAFTCASH_T14,
  SBLKA_T14, SBLKB_T14,
  DHIGHA_T14, DHIGHB_T14,
  PSAFIN_T14, PSBFIN_T14,
  TRBOTH_T14, FINJUMP_T14,
  GA_T14, GB_T14, DFF0_T14,
  PTSIDE_T14, PTSIDE1ST_T14,
  TSHORT0_T14, TSHORT3_T14,
  ELIMIN_A_T14, ELIMIN_B_T14,
  TOPWIN_T14, ANOTHERF_T14,
  TOPWIN_A_T14, TOPWIN_B_T14,
  VOID_A_T14, VOID_B_T14,
  RUFFN_A_T14, RUFFN_B_T14,
  TFA2_T14, TFB2_T14,
  TFA_T14, TFB_T14, ENOUGHTOP_T14,
  ENOUGHTRP_T14, DEEPFIN_T14,
  HIGH1ST_T14, ALLHIGH_T14,
  AKSPLIT_T14, HCOVER_T14,
  TOPTRUMP_T14, DUCKFLG_T14:         byte;
  HCMASK_T14,
  CMPTRP1_T14, CMPTRP2_T14,
  HANDA_T14, HANDB_T14:              word;

                                       { ===== NEXTTR  WORK AREA =================== }

  SAVE_T14:   array[0..8,0..255] of byte; {--- Assembler Notation ---}
                                          { SAVE(0..255,0..8) }
                                          { SAVE[I,J]: DATA SAVE AREA        }
                                          {            FOR J-TH DEPTH SEARCH }

  SUIT2A_T14, RNK2A_T14,
  SUIT2B_T14, RNK2B_T14,
  SUIT1A_T14, RNK1A_T14,
  SUIT1B_T14, RNK1B_T14:     array[0..3] of byte;

  PLEF_T14:                  array[0..7] of byte;     { PLE TABLE WORK}

  WIN1X_T14, WINT1X_T14,
  LOSE1X_T14, LOSET1X_T14,
  WIN2X_T14, WINT2X_T14,
  LOSE2X_T14, LOSET2X_T14,
  WIN3X_T14, WINT3X_T14,
  LOSE3X_T14, LOSET3X_T14,
  WIN4X_T14, WINT4X_T14,
  LOSE4X_T14, LOSET4X_T14,
  WIN5X_T14, WINT5X_T14,
  LOSE5X_T14, LOSET5X_T14,
  PATREP_T14, TFLGF_T14,
  SBLKF_T14:                 byte;
  SIDE4TH_T14:               word;

                                       { ===== TPOST  WORK AREA ==================== }

  PRNKW_T14:                 array[0..3] of byte;
  ESTFLG_T14, NTURNLOS_T14,
  OPPMAX_T14,
  OPPMIN_T14, OPPSUM_T14,
  OPPSUMORG_T14:             byte;

                                       { ===== WLTABL  WORK AREA =================== }

  K1_T14, K2_T14, K3_T14, K4_T14,
  K5_T14, K6_T14, K7_T14, K8_T14:  longword;

                                       { ===== EXA  WORK AREA ====================== }

  TRUMP_A_T14:               array[0..3] of byte;

                                       { ===== EXB  WORK AREA ====================== }

  TRUMPE_B_T14, TRUMPW_B_T14,
  NSTMAX_B_T14, EWTMAX_B_T14,
  TCSAVE_B_T14, LOSET1_T14,
  LOSET2_T14, TRLOSEA_T14:   byte;

  MUSTHRUF_T14, LOWRUF_T14:  array[0..3] of byte;

                                       { ===== EXC  WORK AREA ====================== }

  TRUMPN_C_T14, TRUMPS_C_T14,
  TRUMPE_C_T14, TRUMPW_C_T14,
  NSTMAX_C_T14, EWTMAX_C_T14,
  RUFFE_T14, RUFFW_T14,
  TCSAVE_C_T14, WR1SAVE_T14,
  TRLOSEB_T14:                byte;

  WL_TEMP_T14:                array[0..7] of byte;

                                       { ===== EXPECT  WORK AREA =================== }

  W0REST_T14, L0REST_T14,
  L13_T14, WST13_T14, WL13_T14,
  WINT0_T14, LOSET0_T14, LOSER1_T14,
  W0B_T14, L0B_T14,
  W11_E_T14, W12_E_T14,
  LST11_E_T14, LST12_E_T14,
  LL11_E_T14, LL12_E_T14,
  L11_T14, L12_T14,
  WST11_T14, WST12_T14,
  WL11_T14, WL12_T14,
  W0A_T14, L0A_T14,
  WE0S1_E_T14, WE0S2_E_T14,
  WE0X1_E_T14, WE0X2_E_T14,
  WIN1_T14, WIN2_T14,
  LOSE1_T14, LOSE2_T14,
  LE0S1_T14, LE0S2_T14,
  LE0X1_T14, LE0X2_T14,
  WELF_T14, LELF_T14,
  LEST_T14, TPWIN_T14,
  TRKSAVE_T14, FSWTW_T14,
  FSWTL_T14, WE1_E_T14,
  LE1_T14, ATTKDECL_T14,
  ATTKSIDE_T14, CASHTRP_T14,
  W2FLG_T14, L2FLG_T14,
  TPRATT_T14, TPRDEF_T14,
  TPLATT_T14, TPLDEF_T14,
  TPMXATT_T14, TPMXATT2_T14,
  TPMXDEF_T14:             byte;
  EXALPHA_T14:             word;
  LS0_T14:                 array[0..3] of byte;

                                       { ===== DCARD  WORK AREA ==================== }

  SSIDEM_T14:   byte;                     { DISCARDED SIDE.  0=N OR E, 1=S OR W }
  NSUITM_T14:   byte;                     { NUMBER OF DISCARD }
  NWINM_T14:    byte;                     { NUMBER OF WINNER }
  LOSEM_T14:    byte;
  LOSEDM_T14:   byte;
  LOSED_T14:    byte;                     { NUMBER OF LOSERS BEFOR DISCARD }
  RUFFD_T14:    byte;                     { NUMBER OF RUFF }
  DW0_T14:      byte;                     { NUMBER OF DISCARD BEFOR RUFF }
  NSMIND_T14:   byte;
  W0ADJ_T14:    byte;
  TESTFLAG_T14: word;
  WS0_D_T14:      array[0..3] of byte;    { NO-LOSE WINNERS IN EACH SUITS }

                                       { ===== HPLAY  WORK AREA ==================== }

  CLSR_T14:     byte;                     { CURRENT LEAD SIDE AVAILABILITY }
                                          { FOR ESTABLISH 1-LOSE WINNERS   }
                                          { 0=NORTH'S LEAD IS AVAILABLE    }
                                          { 1=SOUTH'S LEAD IS AVAILABLE    }
                                          { 7=LEAD SIDE IS NOT AVAILABLE   }
  IBLK_T14:     array[0..1] of longword;
  INDEX_T14:    array[0..3] of longword;  { INDEX POINTER TO SPLAY OUTPUT PARAMETER   }
                                          { TABLE. DECENDING ORDER OF THE VALUE OF W0 }
  WSINDEX_T14:  longword;                 { INDEX POINTER TO WSUIT }
  DSINDEX_T14:  longword;                 { INDEX POINTER TO DSUIT }
  TSINDEX_T14:  longword;                 { INDEX POINTER TO TSUIT }
  ESTINDEX_T14: longword;                 { INDEX POINTER TO ESTABLISH SUIT }
  SPOUT_T14:    array[0..3,0..29] of byte;{--- Assembler Notation ---}
                                          { SPOUT(0..29,0..3) }
  E0NADJST_T14: array[0..3] of byte;
  E0SADJST_T14: array[0..3] of byte;

  BLOCK_T14:    array[0..1] of byte;
  GE0T_T14:     array[0..1] of byte;
  W0TORG_T14:   array[0..1] of byte;
  MAXRUF_T14:   array[0..1] of byte;

  ITER_T14, E0NT_T14, E0ST_T14,
  KENT_T14, KEST_T14,
  GE0COMT_T14, EPT_T14, GEPT_T14,
  CHECK_T14, CHK_T14,
  TENT_T14, TEST_T14,
  AFTERRUF_T14, TOPWT_T14,
  HRN_T14, HRS_T14,
  E0NTSUIT_T14, E0STSUIT_T14,
  FINESS_T14, WR1NOENT_T14,
  POVT1N_T14, POVT1S_T14,

  ENT1N_T14, ENT1S_T14,
  GN_T14, GS_T14, GC_T14,
  TRCASH_T14, MINW0_T14,
  POVT2N_T14, POVT2S_T14,
  SUITI_T14, TRENTN_T14, TRENTS_T14,
  HRWN_H_T14, HRWS_H_T14,
  RUFFBYE_T14, RUFFBYW_T14,
  W1TNTOT_T14, W1TSTOT_T14,
  LEAD_ORG_T14 :              byte;

  DLTRANK_T14:                word;

  BUFWPOINT_T14:             longword;
  BUFHPOINT_T14:             longword;
  BUFPOINT_T14:              longword;

  MASKW_T14, CASHFLAG_T14:   word;

  NSMAX_T14, NSMIN_T14,
  EWMAX_T14, EWMIN_T14:   byte;
  LONG_T14, SHORT_T14:    byte;           { LONG/SHORT SIDE.  0=NORTH, 1=SOUTH }
  NTRICK_T14:             byte;           { NUMBER OF TRICKS TO BE CASHED }
  CBLOCKF_T14:            byte;           { COMPLETE BLOCKING FLAG, 0=NO, 1=BLOCKING }
  BLOCKF_T14:             byte;           { WINNER BLOCKING FLAG, 0=NO, 1=BLOCKING }
  BLK2ND_T14:             byte;           { 2ND WINNER OMPLETE BLOCKING FLAG, 0=NO, 1=BLOCKING }
  EWRUFF_T14:             byte;           { NUMBER OF TRICKS UNTIL EW CAN RUFF }
  PICKUP_T14:             byte;           { 2ND LOSER PICKUP FLAG }
  W0BOTH_T14:             byte;
  W1FLAG_T14:             byte;


  NTW_T14:                array[0..2]    { 0=NUMBER OF 1ST WINNER CARD }
                          of byte;       { 1=NUMBER OF 2ND WINNER CARD }
                                        { 2=NUMBER OF 3RD WINNER CARD }
  NTL_T14:                array[0..2]   { 0=NUMBER OF 1ST LOSER  CARD }
                          of byte;      { 1=NUMBER OF 2ND LOSER  CARD }
                                        { 2=NUMBER OF 3RD LOSER  CARD }

  NTWP_T14:               array[0..3]   { 0=POINTER TO 1ST WINNER CARD (=0) }
                          of byte;      { 1=POINTER TO 2ND WINNER CARD }
                                        { 2=POINTER TO 3RD WINNER CARD }
                                        { 3=WORK AREA }
  NTLP_T14:               array[0..3]   { 0=POINTER TO 1ST LOSER  CARD (=0) }
                          of byte;      { 1=POINTER TO 2ND LOSER  CARD }
                                        { 2=POINTER TO 3RD LOSER  CARD }
                                        { 3=WORK AREA }
  NTWMASK_T14:            array[0..2]   { 0=MASK BIT OF 1ST WINNER CARD }
                          of word;      { 1=MASK BIT OF 2ND WINNER CARD }
                                        { 2=MASK BIT OF 3RD WINNER CARD }
  NTLMASK_T14:            array[0..2]   { 0=MASK BIT OF 1ST LOSER  CARD }
                          of word;      { 1=MASK BIT OF 2ND LOSER  CARD }
                                        { 2=MASK BIT OF 3RD LOSER  CARD }

  NTW1OLD_T14, NCASH_T14, NNL1SIDE_T14,
  SCASH_T14, NSMIN0_T14, EWMAX0_T14,
  HRUFF_T14, JMPI1_T14, ENTRYI1_T14,
  EV_T14, STEAL_T14, NTL1OLD_T14,
  PICKUPET_T14, RUFFSIDE_T14,
  FEFLAG_T14, DROPFLG_T14:           byte;

{********** Cache Buffer Area *********************************************** }

{ バッファエリアは基本は Thread ローカル変数であり　asm_MCLOOP_BODY　の
  先頭でクリヤする。initp, initb, play でのグローバル変数のクリヤはそのまま。 }

  BUF7AREA1_T14:          array[0..65535,0..63] {  7TH trick results buffer area 1 (4MB) }
                          of byte;
  BUF6AREA1_T14:          array[0..65535,0..63] {  8TH trick results buffer area 1 (4MB) }
                          of byte;
  BUF5AREA1_T14:          array[0..65535,0..63] {  9TH trick results buffer area 1 (4MB) }
                          of byte;
  BUF4AREA1_T14:          array[0..65535,0..63] { 10TH trick results buffer area 1 (4MB) }
                          of byte;
  BUF3AREA1_T14:          array[0..65535,0..63] { 11TH trick results buffer area 1 (4MB) }
                          of byte;
  BUF2AREA1_T14:          array[0..65535,0..63] { 12TH trick results buffer area 1 (4MB) }
                          of byte;

  BUF7AREA2_T14:          array[0..65535,0..63] {  7TH trick results buffer area 2 (4MB) }
                          of byte;
  BUF6AREA2_T14:          array[0..65535,0..63] {  8TH trick results buffer area 2 (4MB) }
                       of byte;
  BUF5AREA2_T14:          array[0..65535,0..63] {  9TH trick results buffer area 2 (4MB) }
                       of byte;
  BUF4AREA2_T14:          array[0..65535,0..63] { 10TH trick results buffer area 2 (4MB) }
                       of byte;
  BUF3AREA2_T14:          array[0..65535,0..63] { 11TH trick results buffer area 2 (4MB) }
                       of byte;
  BUF2AREA2_T14:          array[0..65535,0..63] { 12TH trick results buffer area 2 (4MB) }
                       of byte;

  BUF7POINT_T14,
  BUF6POINT_T14,
  BUF5POINT_T14,
  BUF4POINT_T14,
  BUF3POINT_T14,
  BUF2POINT_T14:          longword;

implementation
end.
