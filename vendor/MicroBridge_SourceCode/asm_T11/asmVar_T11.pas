unit asmVar_T11; 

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

  R1SEED_T11:   word;
  R2SEED_T11:   word;
                                          { GENERATED HAND TABLE AT THE START OF TRICK. }
  NTP_T11:      array[0..3] of byte;      { These variables are basically work are for  }
  NSUITP_T11:   array[0..3,0..3] of byte; { Thread routines. But Known hands (dummy and }
  RNKP_T11:     array[0..3,0..3] of word; { player himself's) are refered from STRAT.   }

{ -----< IN / OUT >----- OUT is summarized }

  FREQP_T11, FTOP_T11,
  FMAKE_T11, FDOWN_T11,
  GAMMA_T11,
  FFINE_T11, FFTOT_T11,
  FWIN0_T11, FLOSE0_T11,
  FWINT_T11, FWIN_T11,
  FLOSE_T11, FFREQ_T11:      array[0..3,0..12] of word;    {--- Assembler Notation ---}
                                                           { array[0..12,0..3] }
  BTSUM_T11:                 word;
  ALLW0L0_T11, ALLW1L1_T11:  byte;

  NSAMPLE_T11:  word;

  NEXPECT_T11, NBRANCH_T11:  longword;    { USED FOR TIME LIMIT CHECKING. }
                                          { ONLY THREAD 01 IS OUTPUTTED.  }
{ -----< IN / WORK >----- NO OUTPUT }

  TRK_T11:      byte;                     { THE REST OF THE TRICKS AT THE END OF SEARCH }
  LEADP_T11:    byte;                     { LEAD SIDE AT THE START OF SEARCH }
  NTURN_T11:    byte;                     { TURN NO. OF THE 1ST PLAYER OF THE TRICK }
  PSUIT_T11:    array[0..3] of byte;      { PSUIT(I): SUIT NO. OF PLAYED CARD, SIDE I}
  PRNK_T11:     array[0..3] of byte;      { RANK(I):  RANK OF PLAYED CARD, SIDE I }
  BFKSIDE_T11:  array[0..3] of byte;      { KEY CARD SIDE OF CURRENT SAMPLE }

  ISERCH_T11:   byte;                     { CURRENT DEPTH OF RECURSIVE CALL }
  USEINFO_T11:  byte;

  WEHALF_T11,LEHALF_T11:     array[0..3,0..12] of word;    {--- Assembler Notation ---}
                                                           { array[0..12,0..3] }

{ -----< OUT ONLY,  Thread 01 ONLY >----- }

{ 以下のバッファエリアは基本は Thread ローカル変数であり　asm_MCLOOP_BODY　の
  先頭でクリヤする。デバッグ情報でキャッシュの情報を出力するためにスレッド 01
  のみグローバルに保存する。initp, initb, play でのグローバル変数のクリヤはそのまま。 }

  SPLAY_HIT1_T11, SPLAY_HIT2_T11, SPLAY_NOHIT_T11,
  HPLAY_HIT1_T11, HPLAY_HIT2_T11, HPLAY_NOHIT_T11,
  WLTAB_HIT1_T11, WLTAB_HIT2_T11, WLTAB_NOHIT_T11,
  BUF7_HIT1_T11, BUF7_HIT2_T11, BUF7_NOHIT_T11,
  BUF6_HIT1_T11, BUF6_HIT2_T11, BUF6_NOHIT_T11,
  BUF5_HIT1_T11, BUF5_HIT2_T11, BUF5_NOHIT_T11,
  BUF4_HIT1_T11, BUF4_HIT2_T11, BUF4_NOHIT_T11,
  BUF3_HIT1_T11, BUF3_HIT2_T11, BUF3_NOHIT_T11,
  BUF2_HIT1_T11, BUF2_HIT2_T11, BUF2_NOHIT_T11:    longword;

  BUFWLTAB1_T11:          array[0..65535,0..47]   { WLTABLE results buffer area 1 (3MB) }
                       of byte;
  BUFWLTAB2_T11:          array[0..65535,0..47]   { WLTABLE results buffer area 2 (3MB) }
                       of byte;
  BUFHPTAB1_T11:          array[0..65535,0..127]  { HPLAY results buffer area 1 (8MB) }
                       of byte;
  BUFHPTAB2_T11:          array[0..65535,0..127]  { HPLAY results buffer area 2 (8MB) }
                       of byte;
  BUFFAREA1_T11:          array[0..65535,0..63]   { SPLAY results buffer area 1 (4MB) }
                       of byte;
  BUFFAREA2_T11:          array[0..65535,0..63]   { SPLAY results buffer area 2 (4MB) }
                       of byte;


{========== Thread Local Variables ===========================================}
{
            各スレッドのローカル変数。同じ名前のグローバル変数がある。        }

{********** Local Variables for HGENP group routine ************************* }

  HAND_T11:     array[0..3,0..3] of         { HAND(I,J): GENERATED CARD HOLDING }
                word;                       {            OF SIDE I,SUIT J.      }
  AGSUITW_T11:  byte;                       { AGREED SUIT NO OF SIDE I. }
                                            { $FF=NO RKCB CONDITION     }
  OPLENCHK_T11: byte;
  NSCARD_T11:   byte;
  NSUITMN_T11:  array[0..3,0..3] of byte;
  NSUITMX_T11:  array[0..3,0..3] of byte;
  NSUITMNO_T11: array[0..3,0..3] of byte;
  HCPMN_T11:    array[0..3] of byte;
  HCPMX_T11:    array[0..3] of byte;
  VOIDR_T11:    array[0..3,0..3] of byte;
  CSTAT_T11:    array[0..3,1..13] of byte;  {--- Assembler Notation ---}
                                            { CSTAT(1..13,0..3)        }
  RHND_T11:     array[0..3,1..13] of byte;  {--- Assembler Notation ---}
                                            { RHND(1..13,0..3)         }

  HCPR_T11:     array[0..3] of byte;        { Strat ではGLOBAL変数が参照される }
  DPR_T11:      array[0..3] of byte;
  NTR_T11:      array[0..3] of byte;
  NSUITR_T11:   array[0..3,0..3] of byte;
  NHONOR_T11:   array[0..3,0..3] of byte;
  NTHONOR_T11:  array[0..3,0..3] of byte;
  RNKR_T11:     array[0..3,0..3] of word;
  NACER_T11:    array[0..3] of byte;
  NKINGR_T11:   array[0..3] of byte;
  TKINGR_T11:   array[0..3] of byte;
  TQUEENR_T11:  array[0..3] of byte;
  CFIT_T11:     word;
                                       { ===== RNDHND  WORK AREA =================== }
  SCARD_T11:    array[1..52] of byte;
  SHCPT_T11:    byte;

  SNT_T11:      array[0..3] of byte;
  DST_T11:      array[0..3] of byte;
  DSUITMN_T11:  array[0..3,0..3] of byte;
  DSUITMX_T11:  array[0..3,0..3] of byte;
  DHCPMN_T11:   array[0..3] of byte;
  DHCPMX_T11:   array[0..3] of byte;
  DSUITMNS_T11: array[0..3] of byte;
  DSUITMXS_T11: array[0..3] of byte;
  DHCPMNS_T11:  byte;
  DHCPMXS_T11:  byte;
  FLG_T11:      array[0..3] of byte;
  RNPTR_T11:    word;
  RANDN_T11:    array[1..106] of word;{ 52 words * 2 SET + 2 words (NEXT NUMBER) }
  K_T11:        byte;
  L_T11:        byte;
  KH_T11:       byte;
  DERAND_T11:   byte;
  DESIDE_T11:   word;

                                       { ===== CLHDP  WORK AREA ==================== }
  FACE_T11:     array[0..3,0..3] of byte;
  NSUITX_T11:   array[0..3,0..3] of byte;
  TSUBKQJ_T11:  array[0..3] of byte;
  CSUITW_T11:   word;

                                       { ===== HANDI  WORK AREA ==================== }
  RANKW_T11:    array[0..3,0..12] of byte; {--- Assembler Notation ---}
                                           { RANKW(0..12,0..3)        }
  HSUITW_T11:   word;

                                       { ===== HGENP  WORK AREA ==================== }
  RHNDW_T11 :   array[0..3,1..13] of byte; {--- Assembler Notation ---}
                                           { RHNDW(1..13,0..3)        }
  TPMN_T11:     array[0..3] of byte;
  TPMX_T11:     array[0..3] of byte;
  SAHDP_T11 :   word;                 { DEFFERENCE FROM GIVEN CONDITION. }
  FLAG_T11 :    byte;                 { 0 : FIND HAND ON CONDITION  }
                                      { 1: NOT FIND HAND ON CONDITION }

                                   { ===== HEVAL, SERTBL, CHKHIS, HANDO, PLYTRK  WORK AREA ========= }

  TP_T11:       array[0..3] of byte;  { TP(I):  TOTAL POINT OF SIDE I (HCP+DP)    }
  HCP_T11:      array[0..3] of byte;  { HCP(I): HIGH CARD POINTS OF SIDE I.       }
  HCP_S_T11:    array[0..3] of byte;  { HCP(I): SIMPLE HIGH CARD POINTS OF SIDE I.}
  DP_T11:       array[0..3] of byte;  { DP(I):  DISTRIBUTIONAL POINTS OF SIDE I.  }
  LEN_T11:      array[0..3,0..3] of   { LEN(I,J):  SUIT LENGTH OF SIDE I,SUIT J   }
                byte;
  STRG_T11:     array[0..3,0..3] of   { STRG(I,J): SUIT STRENGTH OF SIDE I,SUIT J.}
                byte;
  CTRLT_T11:    array[0..3,0..3] of   { CTRLT(I,J):SUIT CONTROL OF SIDE I,        }
                byte;                 {            SUIT J.(SUIT CONTRACT)         }
  CTRLN_T11:    array[0..3,0..3] of   { CTRLN(I,J):SUIT CONTROL OF SIDE I,        }
                byte;                 {            SUIT J.(NOTRUMP CONTRACT)      }

  PLYTRK_T11:   array[0..3] of byte;  { PLYTRK(I): 2*(PLAYING TRICKS) OF SIDE I }

  NSIDE_T11:    byte;                 { CURRENT BID SIDE }

  LPT_T11:      array[0..3] of byte;  { LPT(I):  LONG SUIT POINT OF SIDE I }
  APT_T11:      array[0..3] of byte;  { APT(I):  ACE POINT OF SIDE I       }
                                      { ACE=0.5, Q & J=-0.25, MAX=1, MIN=0 }
  D4333_T11:    array[0..3] of byte;
  PLYEXTRA_T11: array[0..3] of byte;

  HCPPLUS_T11:  array[0..3] of byte;
  LPPLUS_T11:   array[0..3] of byte;
  SUBKQJ_T11:   array[0..3] of byte;
  ADDHCP_T11, ADDTP_T11:   byte;

                                       { ===== SERBID  WORK AREA =================== }
  NOPBIDS_T11, OMAT_T11, OPRT_T11: byte;
  OI_T11:                          word;

                                       { ===== SERTBL  WORK AREA =================== }
  BIDTBL_T11:   array[0..19] of byte;
  ACE_T11:      array[0..3]  of byte;
  KING_T11:     array[0..3]  of byte;
  QUEEN_T11:    array[0..3]  of byte;

  SLAMZONE_T11, DIFFSOL_T11,
  SSIDE_T11,    MAT_T11,
  VL_T11,       FIT9_T11,
  DPMAX_T11,    MATMINUS_T11,
  MINOR4_T11,   NCONTROL_T11:  byte;
  FITRULE_T11:                 word;

  CHKFLG_T11:   byte;
  SHPT_T11:     byte;
                                       { ===== HEVAL  WORK AREA ==================== }
  DPMINUS_T11:               array[0..3] of byte;
  HCPSUB1_T11, TEN9_T11, TEN9_W_T11,
  NENTRY_T11, QJDBLTON_T11:  byte;
  HANDIJ_T11:                word;
  GOOD5CARD_T11:             array[0..3] of byte;

{********** Local Variables for CARDPLAY group routine ********************** }

  PTURN_T11:           byte;              { TURN NO. OF THE TARGET PLAYER TO CALCULATE }

  PLEA_T11, PLEB_T11,
  PLEC_T11, PLED_T11,
  PLEE_T11:            array[0..15] of byte; { PLE TABLE }

  PLEY_T11, PLEZ_T11:  array[0..15] of byte; { PLEZ TABLE }
  PLEY_TRP_T11,
  PLEZ_TRP_T11: byte;

  TCHECK_T11:   byte;                     { TRUMP HOLDING FLAG. 1=BOTH SIDE }

  CWINT_T11:    byte;                     { PLAYER'S TRUMP WINNERS }
  CWIN0_T11:    byte;                     { PLAYER'S QUICK WINNERS }
  CLOSE0_T11:   byte;                     { PLAYER'S QUICK LOSERS }
  PSX_T11:      byte;                     { SUIT NO. OF PLAY CARD }
  PRX_T11:      byte;                     { RANK OF PLAY CARD }

                                     { ===== BOTH FINESS SUIT INFORMATION ============= }
                                     {       DECLARER SIDE AND NOT TRUMP SUIT ONLY      }
  BFTYPE_T11:   array[0..3] of byte; { BFTYPE(I): BOTH FINESS TYPE OF SUIT I.   }
                                     { 0=NON BOTH FINESS SUIT                   }
                                     { 1=AJ-KT TYPE, 2=KT-Q9 TYPE, 3=Q9-J8 TYPE }
  BFTLEN_T11:   array[0..3] of byte; { TOTAL NUMBER OF BOTH FINESS SUIT IN DECLARER SIDE }
  BFTLENOPP_T11:array[0..3] of byte; { TOTAL NUMBER OF BOTH FINESS SUIT IN DEFENDER SIDE }
  BFKEY_T11:    array[0..3] of byte; { 0=KEY CARD SIDE IS SAME AS PREVIOUS SAMPLE }
                                     { 1=KEY CARD SIDE IS DIFFERENT FROM PREVIOUS SAMPLE }

  BFTLENW_T11, BFTLENOPPW_T11, BFTYPEW_T11:    byte;

  ORSIDE_T11,
  DFF_T11, ESIDE_T11,
  WP_T11, LP_T11,
  TDBLDMY2_T11, TDBLDMY3_T11,
  DBLDMY_T11, DBLDMY2_T11, DBLDMY3_T11,
  HFLAG_T11, HFLAG3_T11, CHNG_T11,
  CHNGFLG_T11:                                 byte;

                                       { ===== EXA INPUT DATA ====================== }

  NT_A_T11:     array[0..3] of      byte;  { HAND TABLE FOR EXB }
  NSUIT_A_T11:  array[0..3,0..3] of byte;
  RNK_A_T11:    array[0..3,0..3] of word;
  TRK_A_T11:    byte;
  LEAD_A_T11:   byte;
  TSUIT_A_T11:  byte;

  WLTB_T11:     array[0..17,0..7] of byte; {--- Assembler Notation ---}
                                           { WLTB(0..7,0..17)                }
                                           { WIN-LOSE TABLE (1)-(18)         }
                                           { WLTB(I): WIN, WIN0, WINT, WINE, }
                                           {          LOSE,LOSE0,LOSET,LOSEE }

                                       { ===== EXB INPUT DATA ====================== }

  NT_B_T11:     array[0..3] of byte;       { HAND TABLE FOR EXB }
  NSUIT_B_T11:  array[0..3,0..3] of byte;
  RNK_B_T11:    array[0..3,0..3] of word;
  TRK_B_T11:    byte;
  LEAD_B_T11:   byte;
  TSUIT_B_T11:  byte;

  LCONA_B_T11:  byte;                     { 1-LOSE RUFF BY LEAD SIDE.  0=NO, 1=YES }
  OINDEX_B_T11: longword;                 { TOP ADDRESS OF WIN-LOSE TABLE (1) }

                                       { ===== EXC INPUT DATA ====================== }

  NT_C_T11:     array[0..3] of byte;      { HAND TABLE FOR EXC }
  NSUIT_C_T11:  array[0..3,0..3] of byte;
  RNK_C_T11:    array[0..3,0..3] of word;
  TRK_C_T11:    byte;
  LEAD_C_T11:   byte;
  TSUIT_C_T11:  byte;

  TCASH_C_T11:  byte;                     { CASHED TRUMP TRICKS }
  TRP_T11:      array[0..3] of byte;      { THE REST OF THE TRUMPS }
  LCONA_C_T11:  byte;                     { 1-LOSE RUFF BY LEAD SIDE.  0=NO, 1=YES }

  LCONB_T11:    byte;                     { NUMBER OF CONTROLS LOSED BY LEAD SIDE }
  RUFFN_T11:    byte;                     { NUMBER OF THE RUFF BY NORTH }
  RUFFS_T11:    byte;                     { NUMBER OF THE RUFF BY SOUTH }
  WSUIT_C_T11:  byte;                     { WINNER SUIT NO. FOR NO-LOSE DISCARD }
                                          { 4=NO DISCARD                        }
  DSUIT_C_T11:  byte;                     { DISCARDED SUIT NO, 4=NO DISCARD     }
  OINDEX_C_T11: longword;                 { TOP ADDRESS OF WIN-LOSE TABLE (1) }
  TRUMPN_B_T11: byte;
  TRUMPS_B_T11: byte;

                                       { ===== EXPECT INPUT DATA =================== }

  NT_E_T11:     array[0..3] of byte;      { HAND TABLE FOR EXPECT }
  NSUIT_E_T11:  array[0..3,0..3] of byte;
  RNK_E_T11:    array[0..3,0..3] of word;
  TRK_E_T11:    byte;
  LEAD_E_T11:   byte;
  TSUIT_E_T11:  byte;

  LCON_T11:     byte;                     { NUMBER OF CONTROLS TO BE LOST }
  TRUMP1_T11:   array[0..3] of byte;      { NUMBER OF TRUMPS FOR RUFF     }
                                          { WHEN COUNT NS SIDE WINNERS    }
  TRUMP2_T11:   array[0..3] of byte;      { NUMBER OF TRUMPS FOR RUFF }
                                          { WHEN COUNT EW SIDE WINNERS }

  WSUIT1_T11,                             { WINNER SUIT NO. FOR NO-LOSE DISCARD }
  WSUIT2_T11:   byte;                     { 4=NO DISCARD                        }
  DSUIT1_T11,
  DSUIT2_T11:   byte;                     { DISCARDED SUIT NO, 4=NO DISCARD     }


                                       { ===== EXPECT OUTPUT DATA ================== }

  WIN_E_T11:    byte;                     { NUMBER OF WINNERS IN LEAD SIDE }
  WIN0_E_T11:   byte;                     { QUICK WINNERS }
  WINT_E_T11:   byte;                     { TRUMP WINNERS }
  WINE_E_T11:   byte;                     { BIT 0-1:NO ENTRY QUICK WINNERS }
                                          {         LESS THAN TOTAL TRICKS }
                                          { BIT 2-3:FINESS QUICK WINNERS.  }
                                          { BIT 4-5:NO ENTRY QUICK WINNERS }
                                          {         OVER TOTAL TRICKS      }
                                          {         WE0-(BIT 0-1)          }
                                          { BIT 6-7:ENTRY FACTOR(0,1,2)    }
  LOSE_E_T11:   byte;                     { NUMBER OF LOSERS IN LEAD SIDE }
  LOSE0_E_T11:  byte;                     { QUICK LOSERS }
  LOSET_E_T11:  byte;                     { TRUMP LOSERS }
  LOSEE_E_T11:  byte;                     { LOWER: QUICK LOSERS WHICH CAN NOT      }
                                          {        BE CASHED BECAUSE LACK OF ENTRY }
                                          { UPPER: POTENTIAL LOSERS }

                                       { ===== DCARD INPUT DATA ==================== }

  LOSERF_T11:   byte;                     { 0=DISCARD THE QUICK LOSERS }
                                          { 1=DISCARD THE 2ND LOSERS }
  DSIDE_T11:    byte;                     { DISCARD SIDE. 0=NS, 1=EW }
  TSUIT_D_T11:  byte;
  TRUMP_D_T11:  array[0..3] of byte;      { NUMBER OF TRUMPS FOR RUFFIN EACH SIDE }

                                       { ===== DCARD INPUT/OUTPUT DATA ============= }

  NT_D_T11:     array[0..3] of byte;      { HAND TABLE FOR DCARD }
  NSUIT_D_T11:  array[0..3,0..3] of byte;
  RNK_D_T11:    array[0..3,0..3] of word;

                                       { ===== DCARD OUTPUT DATA =================== }

  WSUIT_D_T11:  byte;                     { WINNER SUIT NO. FOR NO-LOSE DISCARD }
                                          { 4=NO DISCARD                        }
  DSUIT_D_T11:  byte;                     { DISCARDED SUIT NO, 4=NO DISCARD     }

                                       { ===== HPLAY INPUT DATA ==================== }

  NT_H_T11:     array[0..3] of byte;      { HAND TABLE FOR HPLAY }
  NSUIT_H_T11:  array[0..3,0..3] of byte;
  RNK_H_T11:    array[0..3,0..3] of word;
  TRK_H_T11:    byte;
  LEAD_H_T11:   byte;
  TSUIT_H_T11:  byte;

  WSIDE_H_T11:  byte;                     { WINNER COUNT SIDE.  0=NS, 1=EW }
  TRUMP_H_T11:  array[0..3] of byte;      { NUMBER OF TRUMPS FOR RUFFIN EACH SIDE }
  WSUIT_H_T11:  byte;                     { WINNER SUIT NO. FOR NO-LOSE DISCARD }
                                          { 4=NO DISCARD                        }
  DSUIT_H_T11:  byte;                     { DISCARDED SUIT NO, 4=NO DISCARD     }
  MUSTHRUF_H_T11: array[0..3] of byte;    { HAVE TO RUFF BY HIGH CARD }

                                       { ===== HPLAY OUTPUT DATA =================== }

  W0_H_T11:     byte;                     { NO-LOSE WINNERS }
  WE0_H_T11:    byte;                     { NO-LOSE WINNERS WHICH CAN NOT CASHED }
                                          { BECAUSE LACK OF ENTRY                }
  W0T_H_T11:    array[0..1] of byte;      { W0T(I): NO-LOSE WINNERS BY RUFF }
                                          {         IN WINNER COUNT SIDE    }
                                          { W0T(1)=N OR E, W0T(2)=S OR W    }
  W11_H_T11:    byte;                     { 1-LOSE WINNERS }
  W12_H_T11:    byte;                     { 1-LOSE WINNERS }
  LST11_H_T11:  byte;                     { ESTABLISH SUIT NO FOR W11 }
  LST12_H_T11:  byte;                     { ESTABLISH SUIT NO FOR W12 }
  LL11_H_T11:   byte;                     { LOSER TYPE FOR W11              }
                                          {-1=NEED TO CASH OPPONENT'S TRUMP.     }
                                          { 0=NO-LOSE WINNER OF OPPONENT OR RUFF }
                                          { 1= 1-LOSE WINNER                     }
                                          { 2= 2 OR MORE LOSE WINNER             }
                                          { 7=W11 IS 0.                          }
  LL12_H_T11:   byte;                     { LOSER TYPE FOR W12           }

  WS0_T11:      array[0..3] of byte;      { NO-LOSE WINNERS IN EACH SUITS }
  WS1_T11:      array[0..3] of byte;      {  1-LOSE WINNERS IN EACH SUITS }
  WS0T_T11:     array[0..3] of byte;      { NO-LOSE WINNERS BY RUFF IN EACH SUITS }
  W1T_T11:      array[0..3,0..1] of byte; {--- Assembler Notation ---}
                                          { W1T(0..1,0..3) }
                                          { W1T(J,I): 1-LOSE WINNERS BY RUFF }
                                          {           OF SUIT I.             }
                                          {           J=1: RUFF BY N OR E    }
                                          {           J=2: RUFF BY S OR W    }

  WT0_T11:      byte;                     { NO-LOSE TRUMP WINNERS }
  WT1_T11:      byte;                     {  1-LOSE TRUMP WINNERS }
  WT2_T11:      byte;                     {  2-LOSE TRUMP WINNERS }
  WT3_T11:      byte;                     {  THE REST OF THE TRUMP WINNERS }
  TRLOSE_T11:   byte;                     { NUMBER OF TRUMP SUIT LOSER }
  WR0_T11:      byte;                     { NO-LOSE TRUMP WINNERS IF NO RUFF }
  WR1_T11:      byte;                     {  1-LOSE TRUMP WINNERS IF NO RUFF }
  WR2_T11:      byte;                     {  2-LOSE TRUMP WINNERS IF NO RUFF }
  WR3_T11:      byte;                     {  THE REST OF THE TRUMP WINNERS }
  WENT_T11:     byte;                     { REMAINING ENTRY FACTOR }

  HRNT_T11:     byte;                     { NUMBER OF HIGH RUFF BY N }
  HRST_T11:     byte;                     { NUMBER OF HIGH RUFF BY S }

  WE0S1_H_T11, WE0S2_H_T11,
  WE0X1_T11, WE0X2_T11,
  TCASH_H_T11, FSWT_T11,
  WE1_H_T11, W2FLG_H_T11:     byte;

                                       { ===== SPLAY INPUT DATA ==================== }

  NT_S_T11:               word;           { NUMBER OF CARDS IN THE SUIT }
  NN_T11:                 array[0..3]     { NUMBER OF CARDS IN EACH SIDE }
                          of byte;
  RN_T11:                 array[0..3]     { CARDS HOLDING IN EACH SIDE }
                          of word;

  TRUMP_S_T11:            array[0..3]     { NUMBER OF TRUMPS IN EACH SIDE FOR RUFF }
                          of byte;
  NTRUMP_S_T11:           array[0..3]     { REAL NUMBER OF TRUMPS IN EACH SIDE }
                          of byte;
  ME0_T11:                array[0..1]     { NUMBER OF NO-LOSE ENTRY TO NORTH/SOUTH }
                          of byte;
  CLS_T11:                byte;           { CURRENT LEAD SIDE             }
                                          { 0=NORTH, 1=SOUTH, 7=OPPONENTS }
  TRS_T11:                byte;           { 0=NOT A TRUMP SUIT, 1=TRUMP SUIT }
  FINESSE_T11, FINESSW_T11:  byte;        { COUNT SWITCH OF QUICK WINNERS TAKEN BY       }
                                          { FINESS TO EAST/WEST.                          }
                                          { 1=COUNT AS FINESS QUICK WINNERS, 0=NOT COUNT }
  HRW_S_T11:              array[0..1]     { NUMBER OF HIGH TRUMPS FOR HIGH-RUFF (NS)}
                          of byte;
  OPPTOPTR_T11:           byte;           { OPPTOPTR=1 IF OPP HAS ONLY ONE TOP TRUMP }
                                          {         =0 OTHERWISE }

                                       { ===== SPLAY OUTPUT DATA =================== }

  EF1_T11:                byte;           { NEEDED ENTRY TO CASH W1 }
                                          { 0=NEED 1 ENTRY   TO NORTH   }
                                          { 1=NEED 2 ENTRIES TO NORTH   }
                                          { 2=NEED 1 ENTRY   TO SOUTH   }
                                          { 3=NEED 2 ENTRIES TO SOUTH   }
                                          { 7=NO ENTRY NEEDED.      }
  W0_S_T11:               byte;           { NO-LOSE WINNERS }
  W0T_S_T11:              array[0..1]     { NO-LOSE WINNERS BY NORTH/SOUTH'S RUFF }
                          of byte;
  E0_T11:                 array[0..1]     { USED ENTRY TO NORTH/SOUTH FOR CASH W0 }
                          of byte;
  GE0_T11:                array[0..1]     { GENERATED ENTRY TO NORTH/SOUTH }
                          of byte;
  GE0COM_T11:             byte;           { GENERATED ENTRY TO BOTH SIDE }
  EP_T11:                 byte;           { AVAILABILITY OF CURRENT LEAD SIDE }
                                          { 1=YES, 0=NO                       }
  GEP_T11:                byte;           { KEEP OF LEAD SIDE IF EP=1 }
                                          { 1=YES, 0=NO }
  W1_T11:                 byte;           { 1-LOSE WINNERS }
  W1T_S_T11:              array[0..1]     { 1-LOSE WINNERS BY NORTH/SOUTH'S RUFF }
                          of byte;
  W2_T11:                 byte;           { 2-LOSE WINNERS }
  LL1_T11:                byte;           { OPPONENT'S WINNER FOR CASH W1        }
                                          {-1=NEED TO CASH OPPONENT'S TRUMP.     }
                                          { 0=OPPONENT'S NO-LOSE WINNER OR RUFF. }
                                          { 1=            1                      }
                                          { 2=            2 OR MORE LOSE WINNER  }
                                          { 7=NO 1-LOSE WINNERS (W1=0).          }
  ET1_T11:                byte;           { NEEDED ENTRY TO ESTABLISH W1.        }
                                          { BIT 0-3: 0=NEED ONE ENTRY TO NORTH   }
                                          {          1=NEED TWO ENTRY TO NORTH   }
                                          {          2=NEED ONE ENTRY TO SOUTH   }
                                          {          3=NEED TWO ENTRY TO SOUTH   }
                                          {          7=NO ENTRY NEEDED.          }
                                          { BIT 4-7: WINNERS THAT CAN BE CASHED  }
                                          {          WITHOUT ENTRY               }
  WE0_S_T11:              byte;           { NO-LOSE WINNERS WHICH CAN NOT CASHED }
                                          { BECAUSE LACK OF ENTRY                }
  KE_T11:                 array[0..1]     { ENTRY KEEP SWITCH OF E0N/E0S. 0=NO, 1=KEEP }
                          of byte;
  TE_T11:                 array[0..1]
                          of byte;
  BL_T11:                 array[0..1]
                          of byte;
  FSW_T11:                byte;
  NHR_T11:                array[0..1]     { NUMBER OF HIGH-RUFF BY NORTH/SOUTH }
                          of byte;
  TOPW_T11, POVT_T11:     byte;

  EWRFSIDE_T11:           byte;           { RUFF SIDE NO. (2 OR 3) IF EW RUFF NS TOP WINNER }
                                          { 0 = OTHERWISE                                   }

                                       { ===== STRAT  WORK AREA ==================== }
  ALPHBETA_T11:           array[0..3,0..12] of word;
                                          {--- Assembler Notation ---}
                                          { array[0..12,0..3] }

  PLE2_T11:               array[0..8,0..15] of byte;
                                          {--- Assembler Notation ---}
                                          { PLE2(0..15,0..8) }

  FACTFLG_T11:            byte;
  CXSAVE_T11:             word;

                                       { ===== HGENP  WORK AREA ==================== }
  DEALTRIAL_T11,
  DCLSUITW_T11, KQFLAG_T11,
  CNTSIGW_T11, CNTCARDW_T11,
  CARD10_T11, CARD9_T11,
  CARD8_T11, CARD7_T11,

  HLEADW_T11, HSUIT_T11,
  XSUIT_T11, XLEADW_T11,
  XCARDW_T11, HCARDW_T11,
  K2LEADW_T11, K2CARDW_T11,
  L2LEADW_T11, L2CARDW_T11,
  ZEROTWOW_T11, AKCOUNT_T11,
  ACOUNT_T11, KQCOUNT_T11, AQTCOUNT_T11,
  QJCOUNT_T11, JTCOUNT_T11, AKTCOUNT_T11,
  JCOUNT_T11, HIGHERC_T11,
  DUMMYW_T11, PLSIDE_T11,
  MHSUIT_T11, OPPDECLS_T11,
  MHSIDEW_T11, MHCARDW_T11,
  DECLLEN_T11,
  DRPSUIT_T11, DRPSIDEW_T11,
  DRPCARD1W_T11,DRPCARD2W_T11,
  APPLYQS_T11, CNTLOOP_T11,
  SCN2_T11, SCN3_T11:               byte;

  PNACE_T11:              array[0..3] of byte;
  NACEPLY_T11:            array[0..3] of byte;
  TKINGPLY_T11:           array[0..3] of byte;
  DIFFHCP_T11:            array[0..3] of byte;

  DFACT_T11, LOOPP_T11,
  SCN_T11:                word;

                                       { ===== CMP2  WORK AREA ===================== }

  BLKA_T11, BLKB_T11,
  PTDECLS_T11, EQFLAG_T11, TRAFTCASH_T11,
  SBLKA_T11, SBLKB_T11,
  DHIGHA_T11, DHIGHB_T11,
  PSAFIN_T11, PSBFIN_T11,
  TRBOTH_T11, FINJUMP_T11,
  GA_T11, GB_T11, DFF0_T11,
  PTSIDE_T11, PTSIDE1ST_T11,
  TSHORT0_T11, TSHORT3_T11,
  ELIMIN_A_T11, ELIMIN_B_T11,
  TOPWIN_T11, ANOTHERF_T11,
  TOPWIN_A_T11, TOPWIN_B_T11,
  VOID_A_T11, VOID_B_T11,
  RUFFN_A_T11, RUFFN_B_T11,
  TFA2_T11, TFB2_T11,
  TFA_T11, TFB_T11, ENOUGHTOP_T11,
  ENOUGHTRP_T11, DEEPFIN_T11,
  HIGH1ST_T11, ALLHIGH_T11,
  AKSPLIT_T11, HCOVER_T11,
  TOPTRUMP_T11, DUCKFLG_T11:         byte;
  HCMASK_T11,
  CMPTRP1_T11, CMPTRP2_T11,
  HANDA_T11, HANDB_T11:              word;

                                       { ===== NEXTTR  WORK AREA =================== }

  SAVE_T11:   array[0..8,0..255] of byte; {--- Assembler Notation ---}
                                          { SAVE(0..255,0..8) }
                                          { SAVE[I,J]: DATA SAVE AREA        }
                                          {            FOR J-TH DEPTH SEARCH }

  SUIT2A_T11, RNK2A_T11,
  SUIT2B_T11, RNK2B_T11,
  SUIT1A_T11, RNK1A_T11,
  SUIT1B_T11, RNK1B_T11:     array[0..3] of byte;

  PLEF_T11:                  array[0..7] of byte;     { PLE TABLE WORK}

  WIN1X_T11, WINT1X_T11,
  LOSE1X_T11, LOSET1X_T11,
  WIN2X_T11, WINT2X_T11,
  LOSE2X_T11, LOSET2X_T11,
  WIN3X_T11, WINT3X_T11,
  LOSE3X_T11, LOSET3X_T11,
  WIN4X_T11, WINT4X_T11,
  LOSE4X_T11, LOSET4X_T11,
  WIN5X_T11, WINT5X_T11,
  LOSE5X_T11, LOSET5X_T11,
  PATREP_T11, TFLGF_T11,
  SBLKF_T11:                 byte;
  SIDE4TH_T11:               word;

                                       { ===== TPOST  WORK AREA ==================== }

  PRNKW_T11:                 array[0..3] of byte;
  ESTFLG_T11, NTURNLOS_T11,
  OPPMAX_T11,
  OPPMIN_T11, OPPSUM_T11,
  OPPSUMORG_T11:             byte;

                                       { ===== WLTABL  WORK AREA =================== }

  K1_T11, K2_T11, K3_T11, K4_T11,
  K5_T11, K6_T11, K7_T11, K8_T11:  longword;

                                       { ===== EXA  WORK AREA ====================== }

  TRUMP_A_T11:               array[0..3] of byte;

                                       { ===== EXB  WORK AREA ====================== }

  TRUMPE_B_T11, TRUMPW_B_T11,
  NSTMAX_B_T11, EWTMAX_B_T11,
  TCSAVE_B_T11, LOSET1_T11,
  LOSET2_T11, TRLOSEA_T11:   byte;

  MUSTHRUF_T11, LOWRUF_T11:  array[0..3] of byte;

                                       { ===== EXC  WORK AREA ====================== }

  TRUMPN_C_T11, TRUMPS_C_T11,
  TRUMPE_C_T11, TRUMPW_C_T11,
  NSTMAX_C_T11, EWTMAX_C_T11,
  RUFFE_T11, RUFFW_T11,
  TCSAVE_C_T11, WR1SAVE_T11,
  TRLOSEB_T11:                byte;

  WL_TEMP_T11:                array[0..7] of byte;

                                       { ===== EXPECT  WORK AREA =================== }

  W0REST_T11, L0REST_T11,
  L13_T11, WST13_T11, WL13_T11,
  WINT0_T11, LOSET0_T11, LOSER1_T11,
  W0B_T11, L0B_T11,
  W11_E_T11, W12_E_T11,
  LST11_E_T11, LST12_E_T11,
  LL11_E_T11, LL12_E_T11,
  L11_T11, L12_T11,
  WST11_T11, WST12_T11,
  WL11_T11, WL12_T11,
  W0A_T11, L0A_T11,
  WE0S1_E_T11, WE0S2_E_T11,
  WE0X1_E_T11, WE0X2_E_T11,
  WIN1_T11, WIN2_T11,
  LOSE1_T11, LOSE2_T11,
  LE0S1_T11, LE0S2_T11,
  LE0X1_T11, LE0X2_T11,
  WELF_T11, LELF_T11,
  LEST_T11, TPWIN_T11,
  TRKSAVE_T11, FSWTW_T11,
  FSWTL_T11, WE1_E_T11,
  LE1_T11, ATTKDECL_T11,
  ATTKSIDE_T11, CASHTRP_T11,
  W2FLG_T11, L2FLG_T11,
  TPRATT_T11, TPRDEF_T11,
  TPLATT_T11, TPLDEF_T11,
  TPMXATT_T11, TPMXATT2_T11,
  TPMXDEF_T11:             byte;
  EXALPHA_T11:             word;
  LS0_T11:                 array[0..3] of byte;

                                       { ===== DCARD  WORK AREA ==================== }

  SSIDEM_T11:   byte;                     { DISCARDED SIDE.  0=N OR E, 1=S OR W }
  NSUITM_T11:   byte;                     { NUMBER OF DISCARD }
  NWINM_T11:    byte;                     { NUMBER OF WINNER }
  LOSEM_T11:    byte;
  LOSEDM_T11:   byte;
  LOSED_T11:    byte;                     { NUMBER OF LOSERS BEFOR DISCARD }
  RUFFD_T11:    byte;                     { NUMBER OF RUFF }
  DW0_T11:      byte;                     { NUMBER OF DISCARD BEFOR RUFF }
  NSMIND_T11:   byte;
  W0ADJ_T11:    byte;
  TESTFLAG_T11: word;
  WS0_D_T11:      array[0..3] of byte;    { NO-LOSE WINNERS IN EACH SUITS }

                                       { ===== HPLAY  WORK AREA ==================== }

  CLSR_T11:     byte;                     { CURRENT LEAD SIDE AVAILABILITY }
                                          { FOR ESTABLISH 1-LOSE WINNERS   }
                                          { 0=NORTH'S LEAD IS AVAILABLE    }
                                          { 1=SOUTH'S LEAD IS AVAILABLE    }
                                          { 7=LEAD SIDE IS NOT AVAILABLE   }
  IBLK_T11:     array[0..1] of longword;
  INDEX_T11:    array[0..3] of longword;  { INDEX POINTER TO SPLAY OUTPUT PARAMETER   }
                                          { TABLE. DECENDING ORDER OF THE VALUE OF W0 }
  WSINDEX_T11:  longword;                 { INDEX POINTER TO WSUIT }
  DSINDEX_T11:  longword;                 { INDEX POINTER TO DSUIT }
  TSINDEX_T11:  longword;                 { INDEX POINTER TO TSUIT }
  ESTINDEX_T11: longword;                 { INDEX POINTER TO ESTABLISH SUIT }
  SPOUT_T11:    array[0..3,0..29] of byte;{--- Assembler Notation ---}
                                          { SPOUT(0..29,0..3) }
  E0NADJST_T11: array[0..3] of byte;
  E0SADJST_T11: array[0..3] of byte;

  BLOCK_T11:    array[0..1] of byte;
  GE0T_T11:     array[0..1] of byte;
  W0TORG_T11:   array[0..1] of byte;
  MAXRUF_T11:   array[0..1] of byte;

  ITER_T11, E0NT_T11, E0ST_T11,
  KENT_T11, KEST_T11,
  GE0COMT_T11, EPT_T11, GEPT_T11,
  CHECK_T11, CHK_T11,
  TENT_T11, TEST_T11,
  AFTERRUF_T11, TOPWT_T11,
  HRN_T11, HRS_T11,
  E0NTSUIT_T11, E0STSUIT_T11,
  FINESS_T11, WR1NOENT_T11,
  POVT1N_T11, POVT1S_T11,

  ENT1N_T11, ENT1S_T11,
  GN_T11, GS_T11, GC_T11,
  TRCASH_T11, MINW0_T11,
  POVT2N_T11, POVT2S_T11,
  SUITI_T11, TRENTN_T11, TRENTS_T11,
  HRWN_H_T11, HRWS_H_T11,
  RUFFBYE_T11, RUFFBYW_T11,
  W1TNTOT_T11, W1TSTOT_T11,
  LEAD_ORG_T11 :              byte;

  DLTRANK_T11:                word;

  BUFWPOINT_T11:             longword;
  BUFHPOINT_T11:             longword;
  BUFPOINT_T11:              longword;

  MASKW_T11, CASHFLAG_T11:   word;

  NSMAX_T11, NSMIN_T11,
  EWMAX_T11, EWMIN_T11:   byte;
  LONG_T11, SHORT_T11:    byte;           { LONG/SHORT SIDE.  0=NORTH, 1=SOUTH }
  NTRICK_T11:             byte;           { NUMBER OF TRICKS TO BE CASHED }
  CBLOCKF_T11:            byte;           { COMPLETE BLOCKING FLAG, 0=NO, 1=BLOCKING }
  BLOCKF_T11:             byte;           { WINNER BLOCKING FLAG, 0=NO, 1=BLOCKING }
  BLK2ND_T11:             byte;           { 2ND WINNER OMPLETE BLOCKING FLAG, 0=NO, 1=BLOCKING }
  EWRUFF_T11:             byte;           { NUMBER OF TRICKS UNTIL EW CAN RUFF }
  PICKUP_T11:             byte;           { 2ND LOSER PICKUP FLAG }
  W0BOTH_T11:             byte;
  W1FLAG_T11:             byte;


  NTW_T11:                array[0..2]    { 0=NUMBER OF 1ST WINNER CARD }
                          of byte;       { 1=NUMBER OF 2ND WINNER CARD }
                                        { 2=NUMBER OF 3RD WINNER CARD }
  NTL_T11:                array[0..2]   { 0=NUMBER OF 1ST LOSER  CARD }
                          of byte;      { 1=NUMBER OF 2ND LOSER  CARD }
                                        { 2=NUMBER OF 3RD LOSER  CARD }

  NTWP_T11:               array[0..3]   { 0=POINTER TO 1ST WINNER CARD (=0) }
                          of byte;      { 1=POINTER TO 2ND WINNER CARD }
                                        { 2=POINTER TO 3RD WINNER CARD }
                                        { 3=WORK AREA }
  NTLP_T11:               array[0..3]   { 0=POINTER TO 1ST LOSER  CARD (=0) }
                          of byte;      { 1=POINTER TO 2ND LOSER  CARD }
                                        { 2=POINTER TO 3RD LOSER  CARD }
                                        { 3=WORK AREA }
  NTWMASK_T11:            array[0..2]   { 0=MASK BIT OF 1ST WINNER CARD }
                          of word;      { 1=MASK BIT OF 2ND WINNER CARD }
                                        { 2=MASK BIT OF 3RD WINNER CARD }
  NTLMASK_T11:            array[0..2]   { 0=MASK BIT OF 1ST LOSER  CARD }
                          of word;      { 1=MASK BIT OF 2ND LOSER  CARD }
                                        { 2=MASK BIT OF 3RD LOSER  CARD }

  NTW1OLD_T11, NCASH_T11, NNL1SIDE_T11,
  SCASH_T11, NSMIN0_T11, EWMAX0_T11,
  HRUFF_T11, JMPI1_T11, ENTRYI1_T11,
  EV_T11, STEAL_T11, NTL1OLD_T11,
  PICKUPET_T11, RUFFSIDE_T11,
  FEFLAG_T11, DROPFLG_T11:           byte;

{********** Cache Buffer Area *********************************************** }

{ バッファエリアは基本は Thread ローカル変数であり　asm_MCLOOP_BODY　の
  先頭でクリヤする。initp, initb, play でのグローバル変数のクリヤはそのまま。 }

  BUF7AREA1_T11:          array[0..65535,0..63] {  7TH trick results buffer area 1 (4MB) }
                          of byte;
  BUF6AREA1_T11:          array[0..65535,0..63] {  8TH trick results buffer area 1 (4MB) }
                          of byte;
  BUF5AREA1_T11:          array[0..65535,0..63] {  9TH trick results buffer area 1 (4MB) }
                          of byte;
  BUF4AREA1_T11:          array[0..65535,0..63] { 10TH trick results buffer area 1 (4MB) }
                          of byte;
  BUF3AREA1_T11:          array[0..65535,0..63] { 11TH trick results buffer area 1 (4MB) }
                          of byte;
  BUF2AREA1_T11:          array[0..65535,0..63] { 12TH trick results buffer area 1 (4MB) }
                          of byte;

  BUF7AREA2_T11:          array[0..65535,0..63] {  7TH trick results buffer area 2 (4MB) }
                          of byte;
  BUF6AREA2_T11:          array[0..65535,0..63] {  8TH trick results buffer area 2 (4MB) }
                       of byte;
  BUF5AREA2_T11:          array[0..65535,0..63] {  9TH trick results buffer area 2 (4MB) }
                       of byte;
  BUF4AREA2_T11:          array[0..65535,0..63] { 10TH trick results buffer area 2 (4MB) }
                       of byte;
  BUF3AREA2_T11:          array[0..65535,0..63] { 11TH trick results buffer area 2 (4MB) }
                       of byte;
  BUF2AREA2_T11:          array[0..65535,0..63] { 12TH trick results buffer area 2 (4MB) }
                       of byte;

  BUF7POINT_T11,
  BUF6POINT_T11,
  BUF5POINT_T11,
  BUF4POINT_T11,
  BUF3POINT_T11,
  BUF2POINT_T11:          longword;

implementation
end.
