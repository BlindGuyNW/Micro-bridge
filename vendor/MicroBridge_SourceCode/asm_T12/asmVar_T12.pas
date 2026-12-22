unit asmVar_T12; 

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

  R1SEED_T12:   word;
  R2SEED_T12:   word;
                                          { GENERATED HAND TABLE AT THE START OF TRICK. }
  NTP_T12:      array[0..3] of byte;      { These variables are basically work are for  }
  NSUITP_T12:   array[0..3,0..3] of byte; { Thread routines. But Known hands (dummy and }
  RNKP_T12:     array[0..3,0..3] of word; { player himself's) are refered from STRAT.   }

{ -----< IN / OUT >----- OUT is summarized }

  FREQP_T12, FTOP_T12,
  FMAKE_T12, FDOWN_T12,
  GAMMA_T12,
  FFINE_T12, FFTOT_T12,
  FWIN0_T12, FLOSE0_T12,
  FWINT_T12, FWIN_T12,
  FLOSE_T12, FFREQ_T12:      array[0..3,0..12] of word;    {--- Assembler Notation ---}
                                                           { array[0..12,0..3] }
  BTSUM_T12:                 word;
  ALLW0L0_T12, ALLW1L1_T12:  byte;

  NSAMPLE_T12:  word;

  NEXPECT_T12, NBRANCH_T12:  longword;    { USED FOR TIME LIMIT CHECKING. }
                                          { ONLY THREAD 01 IS OUTPUTTED.  }
{ -----< IN / WORK >----- NO OUTPUT }

  TRK_T12:      byte;                     { THE REST OF THE TRICKS AT THE END OF SEARCH }
  LEADP_T12:    byte;                     { LEAD SIDE AT THE START OF SEARCH }
  NTURN_T12:    byte;                     { TURN NO. OF THE 1ST PLAYER OF THE TRICK }
  PSUIT_T12:    array[0..3] of byte;      { PSUIT(I): SUIT NO. OF PLAYED CARD, SIDE I}
  PRNK_T12:     array[0..3] of byte;      { RANK(I):  RANK OF PLAYED CARD, SIDE I }
  BFKSIDE_T12:  array[0..3] of byte;      { KEY CARD SIDE OF CURRENT SAMPLE }

  ISERCH_T12:   byte;                     { CURRENT DEPTH OF RECURSIVE CALL }
  USEINFO_T12:  byte;

  WEHALF_T12,LEHALF_T12:     array[0..3,0..12] of word;    {--- Assembler Notation ---}
                                                           { array[0..12,0..3] }

{ -----< OUT ONLY,  Thread 01 ONLY >----- }

{ 以下のバッファエリアは基本は Thread ローカル変数であり　asm_MCLOOP_BODY　の
  先頭でクリヤする。デバッグ情報でキャッシュの情報を出力するためにスレッド 01
  のみグローバルに保存する。initp, initb, play でのグローバル変数のクリヤはそのまま。 }

  SPLAY_HIT1_T12, SPLAY_HIT2_T12, SPLAY_NOHIT_T12,
  HPLAY_HIT1_T12, HPLAY_HIT2_T12, HPLAY_NOHIT_T12,
  WLTAB_HIT1_T12, WLTAB_HIT2_T12, WLTAB_NOHIT_T12,
  BUF7_HIT1_T12, BUF7_HIT2_T12, BUF7_NOHIT_T12,
  BUF6_HIT1_T12, BUF6_HIT2_T12, BUF6_NOHIT_T12,
  BUF5_HIT1_T12, BUF5_HIT2_T12, BUF5_NOHIT_T12,
  BUF4_HIT1_T12, BUF4_HIT2_T12, BUF4_NOHIT_T12,
  BUF3_HIT1_T12, BUF3_HIT2_T12, BUF3_NOHIT_T12,
  BUF2_HIT1_T12, BUF2_HIT2_T12, BUF2_NOHIT_T12:    longword;

  BUFWLTAB1_T12:          array[0..65535,0..47]   { WLTABLE results buffer area 1 (3MB) }
                       of byte;
  BUFWLTAB2_T12:          array[0..65535,0..47]   { WLTABLE results buffer area 2 (3MB) }
                       of byte;
  BUFHPTAB1_T12:          array[0..65535,0..127]  { HPLAY results buffer area 1 (8MB) }
                       of byte;
  BUFHPTAB2_T12:          array[0..65535,0..127]  { HPLAY results buffer area 2 (8MB) }
                       of byte;
  BUFFAREA1_T12:          array[0..65535,0..63]   { SPLAY results buffer area 1 (4MB) }
                       of byte;
  BUFFAREA2_T12:          array[0..65535,0..63]   { SPLAY results buffer area 2 (4MB) }
                       of byte;


{========== Thread Local Variables ===========================================}
{
            各スレッドのローカル変数。同じ名前のグローバル変数がある。        }

{********** Local Variables for HGENP group routine ************************* }

  HAND_T12:     array[0..3,0..3] of         { HAND(I,J): GENERATED CARD HOLDING }
                word;                       {            OF SIDE I,SUIT J.      }
  AGSUITW_T12:  byte;                       { AGREED SUIT NO OF SIDE I. }
                                            { $FF=NO RKCB CONDITION     }
  OPLENCHK_T12: byte;
  NSCARD_T12:   byte;
  NSUITMN_T12:  array[0..3,0..3] of byte;
  NSUITMX_T12:  array[0..3,0..3] of byte;
  NSUITMNO_T12: array[0..3,0..3] of byte;
  HCPMN_T12:    array[0..3] of byte;
  HCPMX_T12:    array[0..3] of byte;
  VOIDR_T12:    array[0..3,0..3] of byte;
  CSTAT_T12:    array[0..3,1..13] of byte;  {--- Assembler Notation ---}
                                            { CSTAT(1..13,0..3)        }
  RHND_T12:     array[0..3,1..13] of byte;  {--- Assembler Notation ---}
                                            { RHND(1..13,0..3)         }

  HCPR_T12:     array[0..3] of byte;        { Strat ではGLOBAL変数が参照される }
  DPR_T12:      array[0..3] of byte;
  NTR_T12:      array[0..3] of byte;
  NSUITR_T12:   array[0..3,0..3] of byte;
  NHONOR_T12:   array[0..3,0..3] of byte;
  NTHONOR_T12:  array[0..3,0..3] of byte;
  RNKR_T12:     array[0..3,0..3] of word;
  NACER_T12:    array[0..3] of byte;
  NKINGR_T12:   array[0..3] of byte;
  TKINGR_T12:   array[0..3] of byte;
  TQUEENR_T12:  array[0..3] of byte;
  CFIT_T12:     word;
                                       { ===== RNDHND  WORK AREA =================== }
  SCARD_T12:    array[1..52] of byte;
  SHCPT_T12:    byte;

  SNT_T12:      array[0..3] of byte;
  DST_T12:      array[0..3] of byte;
  DSUITMN_T12:  array[0..3,0..3] of byte;
  DSUITMX_T12:  array[0..3,0..3] of byte;
  DHCPMN_T12:   array[0..3] of byte;
  DHCPMX_T12:   array[0..3] of byte;
  DSUITMNS_T12: array[0..3] of byte;
  DSUITMXS_T12: array[0..3] of byte;
  DHCPMNS_T12:  byte;
  DHCPMXS_T12:  byte;
  FLG_T12:      array[0..3] of byte;
  RNPTR_T12:    word;
  RANDN_T12:    array[1..106] of word;{ 52 words * 2 SET + 2 words (NEXT NUMBER) }
  K_T12:        byte;
  L_T12:        byte;
  KH_T12:       byte;
  DERAND_T12:   byte;
  DESIDE_T12:   word;

                                       { ===== CLHDP  WORK AREA ==================== }
  FACE_T12:     array[0..3,0..3] of byte;
  NSUITX_T12:   array[0..3,0..3] of byte;
  TSUBKQJ_T12:  array[0..3] of byte;
  CSUITW_T12:   word;

                                       { ===== HANDI  WORK AREA ==================== }
  RANKW_T12:    array[0..3,0..12] of byte; {--- Assembler Notation ---}
                                           { RANKW(0..12,0..3)        }
  HSUITW_T12:   word;

                                       { ===== HGENP  WORK AREA ==================== }
  RHNDW_T12 :   array[0..3,1..13] of byte; {--- Assembler Notation ---}
                                           { RHNDW(1..13,0..3)        }
  TPMN_T12:     array[0..3] of byte;
  TPMX_T12:     array[0..3] of byte;
  SAHDP_T12 :   word;                 { DEFFERENCE FROM GIVEN CONDITION. }
  FLAG_T12 :    byte;                 { 0 : FIND HAND ON CONDITION  }
                                      { 1: NOT FIND HAND ON CONDITION }

                                   { ===== HEVAL, SERTBL, CHKHIS, HANDO, PLYTRK  WORK AREA ========= }

  TP_T12:       array[0..3] of byte;  { TP(I):  TOTAL POINT OF SIDE I (HCP+DP)    }
  HCP_T12:      array[0..3] of byte;  { HCP(I): HIGH CARD POINTS OF SIDE I.       }
  HCP_S_T12:    array[0..3] of byte;  { HCP(I): SIMPLE HIGH CARD POINTS OF SIDE I.}
  DP_T12:       array[0..3] of byte;  { DP(I):  DISTRIBUTIONAL POINTS OF SIDE I.  }
  LEN_T12:      array[0..3,0..3] of   { LEN(I,J):  SUIT LENGTH OF SIDE I,SUIT J   }
                byte;
  STRG_T12:     array[0..3,0..3] of   { STRG(I,J): SUIT STRENGTH OF SIDE I,SUIT J.}
                byte;
  CTRLT_T12:    array[0..3,0..3] of   { CTRLT(I,J):SUIT CONTROL OF SIDE I,        }
                byte;                 {            SUIT J.(SUIT CONTRACT)         }
  CTRLN_T12:    array[0..3,0..3] of   { CTRLN(I,J):SUIT CONTROL OF SIDE I,        }
                byte;                 {            SUIT J.(NOTRUMP CONTRACT)      }

  PLYTRK_T12:   array[0..3] of byte;  { PLYTRK(I): 2*(PLAYING TRICKS) OF SIDE I }

  NSIDE_T12:    byte;                 { CURRENT BID SIDE }

  LPT_T12:      array[0..3] of byte;  { LPT(I):  LONG SUIT POINT OF SIDE I }
  APT_T12:      array[0..3] of byte;  { APT(I):  ACE POINT OF SIDE I       }
                                      { ACE=0.5, Q & J=-0.25, MAX=1, MIN=0 }
  D4333_T12:    array[0..3] of byte;
  PLYEXTRA_T12: array[0..3] of byte;

  HCPPLUS_T12:  array[0..3] of byte;
  LPPLUS_T12:   array[0..3] of byte;
  SUBKQJ_T12:   array[0..3] of byte;
  ADDHCP_T12, ADDTP_T12:   byte;

                                       { ===== SERBID  WORK AREA =================== }
  NOPBIDS_T12, OMAT_T12, OPRT_T12: byte;
  OI_T12:                          word;

                                       { ===== SERTBL  WORK AREA =================== }
  BIDTBL_T12:   array[0..19] of byte;
  ACE_T12:      array[0..3]  of byte;
  KING_T12:     array[0..3]  of byte;
  QUEEN_T12:    array[0..3]  of byte;

  SLAMZONE_T12, DIFFSOL_T12,
  SSIDE_T12,    MAT_T12,
  VL_T12,       FIT9_T12,
  DPMAX_T12,    MATMINUS_T12,
  MINOR4_T12,   NCONTROL_T12:  byte;
  FITRULE_T12:                 word;

  CHKFLG_T12:   byte;
  SHPT_T12:     byte;
                                       { ===== HEVAL  WORK AREA ==================== }
  DPMINUS_T12:               array[0..3] of byte;
  HCPSUB1_T12, TEN9_T12, TEN9_W_T12,
  NENTRY_T12, QJDBLTON_T12:  byte;
  HANDIJ_T12:                word;
  GOOD5CARD_T12:             array[0..3] of byte;

{********** Local Variables for CARDPLAY group routine ********************** }

  PTURN_T12:           byte;              { TURN NO. OF THE TARGET PLAYER TO CALCULATE }

  PLEA_T12, PLEB_T12,
  PLEC_T12, PLED_T12,
  PLEE_T12:            array[0..15] of byte; { PLE TABLE }

  PLEY_T12, PLEZ_T12:  array[0..15] of byte; { PLEZ TABLE }
  PLEY_TRP_T12,
  PLEZ_TRP_T12: byte;

  TCHECK_T12:   byte;                     { TRUMP HOLDING FLAG. 1=BOTH SIDE }

  CWINT_T12:    byte;                     { PLAYER'S TRUMP WINNERS }
  CWIN0_T12:    byte;                     { PLAYER'S QUICK WINNERS }
  CLOSE0_T12:   byte;                     { PLAYER'S QUICK LOSERS }
  PSX_T12:      byte;                     { SUIT NO. OF PLAY CARD }
  PRX_T12:      byte;                     { RANK OF PLAY CARD }

                                     { ===== BOTH FINESS SUIT INFORMATION ============= }
                                     {       DECLARER SIDE AND NOT TRUMP SUIT ONLY      }
  BFTYPE_T12:   array[0..3] of byte; { BFTYPE(I): BOTH FINESS TYPE OF SUIT I.   }
                                     { 0=NON BOTH FINESS SUIT                   }
                                     { 1=AJ-KT TYPE, 2=KT-Q9 TYPE, 3=Q9-J8 TYPE }
  BFTLEN_T12:   array[0..3] of byte; { TOTAL NUMBER OF BOTH FINESS SUIT IN DECLARER SIDE }
  BFTLENOPP_T12:array[0..3] of byte; { TOTAL NUMBER OF BOTH FINESS SUIT IN DEFENDER SIDE }
  BFKEY_T12:    array[0..3] of byte; { 0=KEY CARD SIDE IS SAME AS PREVIOUS SAMPLE }
                                     { 1=KEY CARD SIDE IS DIFFERENT FROM PREVIOUS SAMPLE }

  BFTLENW_T12, BFTLENOPPW_T12, BFTYPEW_T12:    byte;

  ORSIDE_T12,
  DFF_T12, ESIDE_T12,
  WP_T12, LP_T12,
  TDBLDMY2_T12, TDBLDMY3_T12,
  DBLDMY_T12, DBLDMY2_T12, DBLDMY3_T12,
  HFLAG_T12, HFLAG3_T12, CHNG_T12,
  CHNGFLG_T12:                                 byte;

                                       { ===== EXA INPUT DATA ====================== }

  NT_A_T12:     array[0..3] of      byte;  { HAND TABLE FOR EXB }
  NSUIT_A_T12:  array[0..3,0..3] of byte;
  RNK_A_T12:    array[0..3,0..3] of word;
  TRK_A_T12:    byte;
  LEAD_A_T12:   byte;
  TSUIT_A_T12:  byte;

  WLTB_T12:     array[0..17,0..7] of byte; {--- Assembler Notation ---}
                                           { WLTB(0..7,0..17)                }
                                           { WIN-LOSE TABLE (1)-(18)         }
                                           { WLTB(I): WIN, WIN0, WINT, WINE, }
                                           {          LOSE,LOSE0,LOSET,LOSEE }

                                       { ===== EXB INPUT DATA ====================== }

  NT_B_T12:     array[0..3] of byte;       { HAND TABLE FOR EXB }
  NSUIT_B_T12:  array[0..3,0..3] of byte;
  RNK_B_T12:    array[0..3,0..3] of word;
  TRK_B_T12:    byte;
  LEAD_B_T12:   byte;
  TSUIT_B_T12:  byte;

  LCONA_B_T12:  byte;                     { 1-LOSE RUFF BY LEAD SIDE.  0=NO, 1=YES }
  OINDEX_B_T12: longword;                 { TOP ADDRESS OF WIN-LOSE TABLE (1) }

                                       { ===== EXC INPUT DATA ====================== }

  NT_C_T12:     array[0..3] of byte;      { HAND TABLE FOR EXC }
  NSUIT_C_T12:  array[0..3,0..3] of byte;
  RNK_C_T12:    array[0..3,0..3] of word;
  TRK_C_T12:    byte;
  LEAD_C_T12:   byte;
  TSUIT_C_T12:  byte;

  TCASH_C_T12:  byte;                     { CASHED TRUMP TRICKS }
  TRP_T12:      array[0..3] of byte;      { THE REST OF THE TRUMPS }
  LCONA_C_T12:  byte;                     { 1-LOSE RUFF BY LEAD SIDE.  0=NO, 1=YES }

  LCONB_T12:    byte;                     { NUMBER OF CONTROLS LOSED BY LEAD SIDE }
  RUFFN_T12:    byte;                     { NUMBER OF THE RUFF BY NORTH }
  RUFFS_T12:    byte;                     { NUMBER OF THE RUFF BY SOUTH }
  WSUIT_C_T12:  byte;                     { WINNER SUIT NO. FOR NO-LOSE DISCARD }
                                          { 4=NO DISCARD                        }
  DSUIT_C_T12:  byte;                     { DISCARDED SUIT NO, 4=NO DISCARD     }
  OINDEX_C_T12: longword;                 { TOP ADDRESS OF WIN-LOSE TABLE (1) }
  TRUMPN_B_T12: byte;
  TRUMPS_B_T12: byte;

                                       { ===== EXPECT INPUT DATA =================== }

  NT_E_T12:     array[0..3] of byte;      { HAND TABLE FOR EXPECT }
  NSUIT_E_T12:  array[0..3,0..3] of byte;
  RNK_E_T12:    array[0..3,0..3] of word;
  TRK_E_T12:    byte;
  LEAD_E_T12:   byte;
  TSUIT_E_T12:  byte;

  LCON_T12:     byte;                     { NUMBER OF CONTROLS TO BE LOST }
  TRUMP1_T12:   array[0..3] of byte;      { NUMBER OF TRUMPS FOR RUFF     }
                                          { WHEN COUNT NS SIDE WINNERS    }
  TRUMP2_T12:   array[0..3] of byte;      { NUMBER OF TRUMPS FOR RUFF }
                                          { WHEN COUNT EW SIDE WINNERS }

  WSUIT1_T12,                             { WINNER SUIT NO. FOR NO-LOSE DISCARD }
  WSUIT2_T12:   byte;                     { 4=NO DISCARD                        }
  DSUIT1_T12,
  DSUIT2_T12:   byte;                     { DISCARDED SUIT NO, 4=NO DISCARD     }


                                       { ===== EXPECT OUTPUT DATA ================== }

  WIN_E_T12:    byte;                     { NUMBER OF WINNERS IN LEAD SIDE }
  WIN0_E_T12:   byte;                     { QUICK WINNERS }
  WINT_E_T12:   byte;                     { TRUMP WINNERS }
  WINE_E_T12:   byte;                     { BIT 0-1:NO ENTRY QUICK WINNERS }
                                          {         LESS THAN TOTAL TRICKS }
                                          { BIT 2-3:FINESS QUICK WINNERS.  }
                                          { BIT 4-5:NO ENTRY QUICK WINNERS }
                                          {         OVER TOTAL TRICKS      }
                                          {         WE0-(BIT 0-1)          }
                                          { BIT 6-7:ENTRY FACTOR(0,1,2)    }
  LOSE_E_T12:   byte;                     { NUMBER OF LOSERS IN LEAD SIDE }
  LOSE0_E_T12:  byte;                     { QUICK LOSERS }
  LOSET_E_T12:  byte;                     { TRUMP LOSERS }
  LOSEE_E_T12:  byte;                     { LOWER: QUICK LOSERS WHICH CAN NOT      }
                                          {        BE CASHED BECAUSE LACK OF ENTRY }
                                          { UPPER: POTENTIAL LOSERS }

                                       { ===== DCARD INPUT DATA ==================== }

  LOSERF_T12:   byte;                     { 0=DISCARD THE QUICK LOSERS }
                                          { 1=DISCARD THE 2ND LOSERS }
  DSIDE_T12:    byte;                     { DISCARD SIDE. 0=NS, 1=EW }
  TSUIT_D_T12:  byte;
  TRUMP_D_T12:  array[0..3] of byte;      { NUMBER OF TRUMPS FOR RUFFIN EACH SIDE }

                                       { ===== DCARD INPUT/OUTPUT DATA ============= }

  NT_D_T12:     array[0..3] of byte;      { HAND TABLE FOR DCARD }
  NSUIT_D_T12:  array[0..3,0..3] of byte;
  RNK_D_T12:    array[0..3,0..3] of word;

                                       { ===== DCARD OUTPUT DATA =================== }

  WSUIT_D_T12:  byte;                     { WINNER SUIT NO. FOR NO-LOSE DISCARD }
                                          { 4=NO DISCARD                        }
  DSUIT_D_T12:  byte;                     { DISCARDED SUIT NO, 4=NO DISCARD     }

                                       { ===== HPLAY INPUT DATA ==================== }

  NT_H_T12:     array[0..3] of byte;      { HAND TABLE FOR HPLAY }
  NSUIT_H_T12:  array[0..3,0..3] of byte;
  RNK_H_T12:    array[0..3,0..3] of word;
  TRK_H_T12:    byte;
  LEAD_H_T12:   byte;
  TSUIT_H_T12:  byte;

  WSIDE_H_T12:  byte;                     { WINNER COUNT SIDE.  0=NS, 1=EW }
  TRUMP_H_T12:  array[0..3] of byte;      { NUMBER OF TRUMPS FOR RUFFIN EACH SIDE }
  WSUIT_H_T12:  byte;                     { WINNER SUIT NO. FOR NO-LOSE DISCARD }
                                          { 4=NO DISCARD                        }
  DSUIT_H_T12:  byte;                     { DISCARDED SUIT NO, 4=NO DISCARD     }
  MUSTHRUF_H_T12: array[0..3] of byte;    { HAVE TO RUFF BY HIGH CARD }

                                       { ===== HPLAY OUTPUT DATA =================== }

  W0_H_T12:     byte;                     { NO-LOSE WINNERS }
  WE0_H_T12:    byte;                     { NO-LOSE WINNERS WHICH CAN NOT CASHED }
                                          { BECAUSE LACK OF ENTRY                }
  W0T_H_T12:    array[0..1] of byte;      { W0T(I): NO-LOSE WINNERS BY RUFF }
                                          {         IN WINNER COUNT SIDE    }
                                          { W0T(1)=N OR E, W0T(2)=S OR W    }
  W11_H_T12:    byte;                     { 1-LOSE WINNERS }
  W12_H_T12:    byte;                     { 1-LOSE WINNERS }
  LST11_H_T12:  byte;                     { ESTABLISH SUIT NO FOR W11 }
  LST12_H_T12:  byte;                     { ESTABLISH SUIT NO FOR W12 }
  LL11_H_T12:   byte;                     { LOSER TYPE FOR W11              }
                                          {-1=NEED TO CASH OPPONENT'S TRUMP.     }
                                          { 0=NO-LOSE WINNER OF OPPONENT OR RUFF }
                                          { 1= 1-LOSE WINNER                     }
                                          { 2= 2 OR MORE LOSE WINNER             }
                                          { 7=W11 IS 0.                          }
  LL12_H_T12:   byte;                     { LOSER TYPE FOR W12           }

  WS0_T12:      array[0..3] of byte;      { NO-LOSE WINNERS IN EACH SUITS }
  WS1_T12:      array[0..3] of byte;      {  1-LOSE WINNERS IN EACH SUITS }
  WS0T_T12:     array[0..3] of byte;      { NO-LOSE WINNERS BY RUFF IN EACH SUITS }
  W1T_T12:      array[0..3,0..1] of byte; {--- Assembler Notation ---}
                                          { W1T(0..1,0..3) }
                                          { W1T(J,I): 1-LOSE WINNERS BY RUFF }
                                          {           OF SUIT I.             }
                                          {           J=1: RUFF BY N OR E    }
                                          {           J=2: RUFF BY S OR W    }

  WT0_T12:      byte;                     { NO-LOSE TRUMP WINNERS }
  WT1_T12:      byte;                     {  1-LOSE TRUMP WINNERS }
  WT2_T12:      byte;                     {  2-LOSE TRUMP WINNERS }
  WT3_T12:      byte;                     {  THE REST OF THE TRUMP WINNERS }
  TRLOSE_T12:   byte;                     { NUMBER OF TRUMP SUIT LOSER }
  WR0_T12:      byte;                     { NO-LOSE TRUMP WINNERS IF NO RUFF }
  WR1_T12:      byte;                     {  1-LOSE TRUMP WINNERS IF NO RUFF }
  WR2_T12:      byte;                     {  2-LOSE TRUMP WINNERS IF NO RUFF }
  WR3_T12:      byte;                     {  THE REST OF THE TRUMP WINNERS }
  WENT_T12:     byte;                     { REMAINING ENTRY FACTOR }

  HRNT_T12:     byte;                     { NUMBER OF HIGH RUFF BY N }
  HRST_T12:     byte;                     { NUMBER OF HIGH RUFF BY S }

  WE0S1_H_T12, WE0S2_H_T12,
  WE0X1_T12, WE0X2_T12,
  TCASH_H_T12, FSWT_T12,
  WE1_H_T12, W2FLG_H_T12:     byte;

                                       { ===== SPLAY INPUT DATA ==================== }

  NT_S_T12:               word;           { NUMBER OF CARDS IN THE SUIT }
  NN_T12:                 array[0..3]     { NUMBER OF CARDS IN EACH SIDE }
                          of byte;
  RN_T12:                 array[0..3]     { CARDS HOLDING IN EACH SIDE }
                          of word;

  TRUMP_S_T12:            array[0..3]     { NUMBER OF TRUMPS IN EACH SIDE FOR RUFF }
                          of byte;
  NTRUMP_S_T12:           array[0..3]     { REAL NUMBER OF TRUMPS IN EACH SIDE }
                          of byte;
  ME0_T12:                array[0..1]     { NUMBER OF NO-LOSE ENTRY TO NORTH/SOUTH }
                          of byte;
  CLS_T12:                byte;           { CURRENT LEAD SIDE             }
                                          { 0=NORTH, 1=SOUTH, 7=OPPONENTS }
  TRS_T12:                byte;           { 0=NOT A TRUMP SUIT, 1=TRUMP SUIT }
  FINESSE_T12, FINESSW_T12:  byte;        { COUNT SWITCH OF QUICK WINNERS TAKEN BY       }
                                          { FINESS TO EAST/WEST.                          }
                                          { 1=COUNT AS FINESS QUICK WINNERS, 0=NOT COUNT }
  HRW_S_T12:              array[0..1]     { NUMBER OF HIGH TRUMPS FOR HIGH-RUFF (NS)}
                          of byte;
  OPPTOPTR_T12:           byte;           { OPPTOPTR=1 IF OPP HAS ONLY ONE TOP TRUMP }
                                          {         =0 OTHERWISE }

                                       { ===== SPLAY OUTPUT DATA =================== }

  EF1_T12:                byte;           { NEEDED ENTRY TO CASH W1 }
                                          { 0=NEED 1 ENTRY   TO NORTH   }
                                          { 1=NEED 2 ENTRIES TO NORTH   }
                                          { 2=NEED 1 ENTRY   TO SOUTH   }
                                          { 3=NEED 2 ENTRIES TO SOUTH   }
                                          { 7=NO ENTRY NEEDED.      }
  W0_S_T12:               byte;           { NO-LOSE WINNERS }
  W0T_S_T12:              array[0..1]     { NO-LOSE WINNERS BY NORTH/SOUTH'S RUFF }
                          of byte;
  E0_T12:                 array[0..1]     { USED ENTRY TO NORTH/SOUTH FOR CASH W0 }
                          of byte;
  GE0_T12:                array[0..1]     { GENERATED ENTRY TO NORTH/SOUTH }
                          of byte;
  GE0COM_T12:             byte;           { GENERATED ENTRY TO BOTH SIDE }
  EP_T12:                 byte;           { AVAILABILITY OF CURRENT LEAD SIDE }
                                          { 1=YES, 0=NO                       }
  GEP_T12:                byte;           { KEEP OF LEAD SIDE IF EP=1 }
                                          { 1=YES, 0=NO }
  W1_T12:                 byte;           { 1-LOSE WINNERS }
  W1T_S_T12:              array[0..1]     { 1-LOSE WINNERS BY NORTH/SOUTH'S RUFF }
                          of byte;
  W2_T12:                 byte;           { 2-LOSE WINNERS }
  LL1_T12:                byte;           { OPPONENT'S WINNER FOR CASH W1        }
                                          {-1=NEED TO CASH OPPONENT'S TRUMP.     }
                                          { 0=OPPONENT'S NO-LOSE WINNER OR RUFF. }
                                          { 1=            1                      }
                                          { 2=            2 OR MORE LOSE WINNER  }
                                          { 7=NO 1-LOSE WINNERS (W1=0).          }
  ET1_T12:                byte;           { NEEDED ENTRY TO ESTABLISH W1.        }
                                          { BIT 0-3: 0=NEED ONE ENTRY TO NORTH   }
                                          {          1=NEED TWO ENTRY TO NORTH   }
                                          {          2=NEED ONE ENTRY TO SOUTH   }
                                          {          3=NEED TWO ENTRY TO SOUTH   }
                                          {          7=NO ENTRY NEEDED.          }
                                          { BIT 4-7: WINNERS THAT CAN BE CASHED  }
                                          {          WITHOUT ENTRY               }
  WE0_S_T12:              byte;           { NO-LOSE WINNERS WHICH CAN NOT CASHED }
                                          { BECAUSE LACK OF ENTRY                }
  KE_T12:                 array[0..1]     { ENTRY KEEP SWITCH OF E0N/E0S. 0=NO, 1=KEEP }
                          of byte;
  TE_T12:                 array[0..1]
                          of byte;
  BL_T12:                 array[0..1]
                          of byte;
  FSW_T12:                byte;
  NHR_T12:                array[0..1]     { NUMBER OF HIGH-RUFF BY NORTH/SOUTH }
                          of byte;
  TOPW_T12, POVT_T12:     byte;

  EWRFSIDE_T12:           byte;           { RUFF SIDE NO. (2 OR 3) IF EW RUFF NS TOP WINNER }
                                          { 0 = OTHERWISE                                   }

                                       { ===== STRAT  WORK AREA ==================== }
  ALPHBETA_T12:           array[0..3,0..12] of word;
                                          {--- Assembler Notation ---}
                                          { array[0..12,0..3] }

  PLE2_T12:               array[0..8,0..15] of byte;
                                          {--- Assembler Notation ---}
                                          { PLE2(0..15,0..8) }

  FACTFLG_T12:            byte;
  CXSAVE_T12:             word;

                                       { ===== HGENP  WORK AREA ==================== }
  DEALTRIAL_T12,
  DCLSUITW_T12, KQFLAG_T12,
  CNTSIGW_T12, CNTCARDW_T12,
  CARD10_T12, CARD9_T12,
  CARD8_T12, CARD7_T12,

  HLEADW_T12, HSUIT_T12,
  XSUIT_T12, XLEADW_T12,
  XCARDW_T12, HCARDW_T12,
  K2LEADW_T12, K2CARDW_T12,
  L2LEADW_T12, L2CARDW_T12,
  ZEROTWOW_T12, AKCOUNT_T12,
  ACOUNT_T12, KQCOUNT_T12, AQTCOUNT_T12,
  QJCOUNT_T12, JTCOUNT_T12, AKTCOUNT_T12,
  JCOUNT_T12, HIGHERC_T12,
  DUMMYW_T12, PLSIDE_T12,
  MHSUIT_T12, OPPDECLS_T12,
  MHSIDEW_T12, MHCARDW_T12,
  DECLLEN_T12,
  DRPSUIT_T12, DRPSIDEW_T12,
  DRPCARD1W_T12,DRPCARD2W_T12,
  APPLYQS_T12, CNTLOOP_T12,
  SCN2_T12, SCN3_T12:               byte;

  PNACE_T12:              array[0..3] of byte;
  NACEPLY_T12:            array[0..3] of byte;
  TKINGPLY_T12:           array[0..3] of byte;
  DIFFHCP_T12:            array[0..3] of byte;

  DFACT_T12, LOOPP_T12,
  SCN_T12:                word;

                                       { ===== CMP2  WORK AREA ===================== }

  BLKA_T12, BLKB_T12,
  PTDECLS_T12, EQFLAG_T12, TRAFTCASH_T12,
  SBLKA_T12, SBLKB_T12,
  DHIGHA_T12, DHIGHB_T12,
  PSAFIN_T12, PSBFIN_T12,
  TRBOTH_T12, FINJUMP_T12,
  GA_T12, GB_T12, DFF0_T12,
  PTSIDE_T12, PTSIDE1ST_T12,
  TSHORT0_T12, TSHORT3_T12,
  ELIMIN_A_T12, ELIMIN_B_T12,
  TOPWIN_T12, ANOTHERF_T12,
  TOPWIN_A_T12, TOPWIN_B_T12,
  VOID_A_T12, VOID_B_T12,
  RUFFN_A_T12, RUFFN_B_T12,
  TFA2_T12, TFB2_T12,
  TFA_T12, TFB_T12, ENOUGHTOP_T12,
  ENOUGHTRP_T12, DEEPFIN_T12,
  HIGH1ST_T12, ALLHIGH_T12,
  AKSPLIT_T12, HCOVER_T12,
  TOPTRUMP_T12, DUCKFLG_T12:         byte;
  HCMASK_T12,
  CMPTRP1_T12, CMPTRP2_T12,
  HANDA_T12, HANDB_T12:              word;

                                       { ===== NEXTTR  WORK AREA =================== }

  SAVE_T12:   array[0..8,0..255] of byte; {--- Assembler Notation ---}
                                          { SAVE(0..255,0..8) }
                                          { SAVE[I,J]: DATA SAVE AREA        }
                                          {            FOR J-TH DEPTH SEARCH }

  SUIT2A_T12, RNK2A_T12,
  SUIT2B_T12, RNK2B_T12,
  SUIT1A_T12, RNK1A_T12,
  SUIT1B_T12, RNK1B_T12:     array[0..3] of byte;

  PLEF_T12:                  array[0..7] of byte;     { PLE TABLE WORK}

  WIN1X_T12, WINT1X_T12,
  LOSE1X_T12, LOSET1X_T12,
  WIN2X_T12, WINT2X_T12,
  LOSE2X_T12, LOSET2X_T12,
  WIN3X_T12, WINT3X_T12,
  LOSE3X_T12, LOSET3X_T12,
  WIN4X_T12, WINT4X_T12,
  LOSE4X_T12, LOSET4X_T12,
  WIN5X_T12, WINT5X_T12,
  LOSE5X_T12, LOSET5X_T12,
  PATREP_T12, TFLGF_T12,
  SBLKF_T12:                 byte;
  SIDE4TH_T12:               word;

                                       { ===== TPOST  WORK AREA ==================== }

  PRNKW_T12:                 array[0..3] of byte;
  ESTFLG_T12, NTURNLOS_T12,
  OPPMAX_T12,
  OPPMIN_T12, OPPSUM_T12,
  OPPSUMORG_T12:             byte;

                                       { ===== WLTABL  WORK AREA =================== }

  K1_T12, K2_T12, K3_T12, K4_T12,
  K5_T12, K6_T12, K7_T12, K8_T12:  longword;

                                       { ===== EXA  WORK AREA ====================== }

  TRUMP_A_T12:               array[0..3] of byte;

                                       { ===== EXB  WORK AREA ====================== }

  TRUMPE_B_T12, TRUMPW_B_T12,
  NSTMAX_B_T12, EWTMAX_B_T12,
  TCSAVE_B_T12, LOSET1_T12,
  LOSET2_T12, TRLOSEA_T12:   byte;

  MUSTHRUF_T12, LOWRUF_T12:  array[0..3] of byte;

                                       { ===== EXC  WORK AREA ====================== }

  TRUMPN_C_T12, TRUMPS_C_T12,
  TRUMPE_C_T12, TRUMPW_C_T12,
  NSTMAX_C_T12, EWTMAX_C_T12,
  RUFFE_T12, RUFFW_T12,
  TCSAVE_C_T12, WR1SAVE_T12,
  TRLOSEB_T12:                byte;

  WL_TEMP_T12:                array[0..7] of byte;

                                       { ===== EXPECT  WORK AREA =================== }

  W0REST_T12, L0REST_T12,
  L13_T12, WST13_T12, WL13_T12,
  WINT0_T12, LOSET0_T12, LOSER1_T12,
  W0B_T12, L0B_T12,
  W11_E_T12, W12_E_T12,
  LST11_E_T12, LST12_E_T12,
  LL11_E_T12, LL12_E_T12,
  L11_T12, L12_T12,
  WST11_T12, WST12_T12,
  WL11_T12, WL12_T12,
  W0A_T12, L0A_T12,
  WE0S1_E_T12, WE0S2_E_T12,
  WE0X1_E_T12, WE0X2_E_T12,
  WIN1_T12, WIN2_T12,
  LOSE1_T12, LOSE2_T12,
  LE0S1_T12, LE0S2_T12,
  LE0X1_T12, LE0X2_T12,
  WELF_T12, LELF_T12,
  LEST_T12, TPWIN_T12,
  TRKSAVE_T12, FSWTW_T12,
  FSWTL_T12, WE1_E_T12,
  LE1_T12, ATTKDECL_T12,
  ATTKSIDE_T12, CASHTRP_T12,
  W2FLG_T12, L2FLG_T12,
  TPRATT_T12, TPRDEF_T12,
  TPLATT_T12, TPLDEF_T12,
  TPMXATT_T12, TPMXATT2_T12,
  TPMXDEF_T12:             byte;
  EXALPHA_T12:             word;
  LS0_T12:                 array[0..3] of byte;

                                       { ===== DCARD  WORK AREA ==================== }

  SSIDEM_T12:   byte;                     { DISCARDED SIDE.  0=N OR E, 1=S OR W }
  NSUITM_T12:   byte;                     { NUMBER OF DISCARD }
  NWINM_T12:    byte;                     { NUMBER OF WINNER }
  LOSEM_T12:    byte;
  LOSEDM_T12:   byte;
  LOSED_T12:    byte;                     { NUMBER OF LOSERS BEFOR DISCARD }
  RUFFD_T12:    byte;                     { NUMBER OF RUFF }
  DW0_T12:      byte;                     { NUMBER OF DISCARD BEFOR RUFF }
  NSMIND_T12:   byte;
  W0ADJ_T12:    byte;
  TESTFLAG_T12: word;
  WS0_D_T12:      array[0..3] of byte;    { NO-LOSE WINNERS IN EACH SUITS }

                                       { ===== HPLAY  WORK AREA ==================== }

  CLSR_T12:     byte;                     { CURRENT LEAD SIDE AVAILABILITY }
                                          { FOR ESTABLISH 1-LOSE WINNERS   }
                                          { 0=NORTH'S LEAD IS AVAILABLE    }
                                          { 1=SOUTH'S LEAD IS AVAILABLE    }
                                          { 7=LEAD SIDE IS NOT AVAILABLE   }
  IBLK_T12:     array[0..1] of longword;
  INDEX_T12:    array[0..3] of longword;  { INDEX POINTER TO SPLAY OUTPUT PARAMETER   }
                                          { TABLE. DECENDING ORDER OF THE VALUE OF W0 }
  WSINDEX_T12:  longword;                 { INDEX POINTER TO WSUIT }
  DSINDEX_T12:  longword;                 { INDEX POINTER TO DSUIT }
  TSINDEX_T12:  longword;                 { INDEX POINTER TO TSUIT }
  ESTINDEX_T12: longword;                 { INDEX POINTER TO ESTABLISH SUIT }
  SPOUT_T12:    array[0..3,0..29] of byte;{--- Assembler Notation ---}
                                          { SPOUT(0..29,0..3) }
  E0NADJST_T12: array[0..3] of byte;
  E0SADJST_T12: array[0..3] of byte;

  BLOCK_T12:    array[0..1] of byte;
  GE0T_T12:     array[0..1] of byte;
  W0TORG_T12:   array[0..1] of byte;
  MAXRUF_T12:   array[0..1] of byte;

  ITER_T12, E0NT_T12, E0ST_T12,
  KENT_T12, KEST_T12,
  GE0COMT_T12, EPT_T12, GEPT_T12,
  CHECK_T12, CHK_T12,
  TENT_T12, TEST_T12,
  AFTERRUF_T12, TOPWT_T12,
  HRN_T12, HRS_T12,
  E0NTSUIT_T12, E0STSUIT_T12,
  FINESS_T12, WR1NOENT_T12,
  POVT1N_T12, POVT1S_T12,

  ENT1N_T12, ENT1S_T12,
  GN_T12, GS_T12, GC_T12,
  TRCASH_T12, MINW0_T12,
  POVT2N_T12, POVT2S_T12,
  SUITI_T12, TRENTN_T12, TRENTS_T12,
  HRWN_H_T12, HRWS_H_T12,
  RUFFBYE_T12, RUFFBYW_T12,
  W1TNTOT_T12, W1TSTOT_T12,
  LEAD_ORG_T12 :              byte;

  DLTRANK_T12:                word;

  BUFWPOINT_T12:             longword;
  BUFHPOINT_T12:             longword;
  BUFPOINT_T12:              longword;

  MASKW_T12, CASHFLAG_T12:   word;

  NSMAX_T12, NSMIN_T12,
  EWMAX_T12, EWMIN_T12:   byte;
  LONG_T12, SHORT_T12:    byte;           { LONG/SHORT SIDE.  0=NORTH, 1=SOUTH }
  NTRICK_T12:             byte;           { NUMBER OF TRICKS TO BE CASHED }
  CBLOCKF_T12:            byte;           { COMPLETE BLOCKING FLAG, 0=NO, 1=BLOCKING }
  BLOCKF_T12:             byte;           { WINNER BLOCKING FLAG, 0=NO, 1=BLOCKING }
  BLK2ND_T12:             byte;           { 2ND WINNER OMPLETE BLOCKING FLAG, 0=NO, 1=BLOCKING }
  EWRUFF_T12:             byte;           { NUMBER OF TRICKS UNTIL EW CAN RUFF }
  PICKUP_T12:             byte;           { 2ND LOSER PICKUP FLAG }
  W0BOTH_T12:             byte;
  W1FLAG_T12:             byte;


  NTW_T12:                array[0..2]    { 0=NUMBER OF 1ST WINNER CARD }
                          of byte;       { 1=NUMBER OF 2ND WINNER CARD }
                                        { 2=NUMBER OF 3RD WINNER CARD }
  NTL_T12:                array[0..2]   { 0=NUMBER OF 1ST LOSER  CARD }
                          of byte;      { 1=NUMBER OF 2ND LOSER  CARD }
                                        { 2=NUMBER OF 3RD LOSER  CARD }

  NTWP_T12:               array[0..3]   { 0=POINTER TO 1ST WINNER CARD (=0) }
                          of byte;      { 1=POINTER TO 2ND WINNER CARD }
                                        { 2=POINTER TO 3RD WINNER CARD }
                                        { 3=WORK AREA }
  NTLP_T12:               array[0..3]   { 0=POINTER TO 1ST LOSER  CARD (=0) }
                          of byte;      { 1=POINTER TO 2ND LOSER  CARD }
                                        { 2=POINTER TO 3RD LOSER  CARD }
                                        { 3=WORK AREA }
  NTWMASK_T12:            array[0..2]   { 0=MASK BIT OF 1ST WINNER CARD }
                          of word;      { 1=MASK BIT OF 2ND WINNER CARD }
                                        { 2=MASK BIT OF 3RD WINNER CARD }
  NTLMASK_T12:            array[0..2]   { 0=MASK BIT OF 1ST LOSER  CARD }
                          of word;      { 1=MASK BIT OF 2ND LOSER  CARD }
                                        { 2=MASK BIT OF 3RD LOSER  CARD }

  NTW1OLD_T12, NCASH_T12, NNL1SIDE_T12,
  SCASH_T12, NSMIN0_T12, EWMAX0_T12,
  HRUFF_T12, JMPI1_T12, ENTRYI1_T12,
  EV_T12, STEAL_T12, NTL1OLD_T12,
  PICKUPET_T12, RUFFSIDE_T12,
  FEFLAG_T12, DROPFLG_T12:           byte;

{********** Cache Buffer Area *********************************************** }

{ バッファエリアは基本は Thread ローカル変数であり　asm_MCLOOP_BODY　の
  先頭でクリヤする。initp, initb, play でのグローバル変数のクリヤはそのまま。 }

  BUF7AREA1_T12:          array[0..65535,0..63] {  7TH trick results buffer area 1 (4MB) }
                          of byte;
  BUF6AREA1_T12:          array[0..65535,0..63] {  8TH trick results buffer area 1 (4MB) }
                          of byte;
  BUF5AREA1_T12:          array[0..65535,0..63] {  9TH trick results buffer area 1 (4MB) }
                          of byte;
  BUF4AREA1_T12:          array[0..65535,0..63] { 10TH trick results buffer area 1 (4MB) }
                          of byte;
  BUF3AREA1_T12:          array[0..65535,0..63] { 11TH trick results buffer area 1 (4MB) }
                          of byte;
  BUF2AREA1_T12:          array[0..65535,0..63] { 12TH trick results buffer area 1 (4MB) }
                          of byte;

  BUF7AREA2_T12:          array[0..65535,0..63] {  7TH trick results buffer area 2 (4MB) }
                          of byte;
  BUF6AREA2_T12:          array[0..65535,0..63] {  8TH trick results buffer area 2 (4MB) }
                       of byte;
  BUF5AREA2_T12:          array[0..65535,0..63] {  9TH trick results buffer area 2 (4MB) }
                       of byte;
  BUF4AREA2_T12:          array[0..65535,0..63] { 10TH trick results buffer area 2 (4MB) }
                       of byte;
  BUF3AREA2_T12:          array[0..65535,0..63] { 11TH trick results buffer area 2 (4MB) }
                       of byte;
  BUF2AREA2_T12:          array[0..65535,0..63] { 12TH trick results buffer area 2 (4MB) }
                       of byte;

  BUF7POINT_T12,
  BUF6POINT_T12,
  BUF5POINT_T12,
  BUF4POINT_T12,
  BUF3POINT_T12,
  BUF2POINT_T12:          longword;

implementation
end.
