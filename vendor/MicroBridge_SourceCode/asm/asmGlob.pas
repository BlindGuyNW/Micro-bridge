unit asmGlob; 

interface

uses
  MBglob;

var

{ ===== Pascal - Assembler Interface Parameters ==================================== }

{ Warning !!!
  Pascal:    A multidimensional array is stored so that the RIGHTMOST
             subscripts vary most rapidly.
  Assembler: A multidimensional array is stored so that the LEFTMOST
             subscripts vary most rapidly.

  Interface Parameters are written by Pascal Notation because refered from
  Pascal. Others are written by Assembler Notation.
}

{ Parameters without Default Values }

  NSRT_:     array[0..12,0..3] of  { MAXIMUM DEPTH OF RECURSIVE CALL }
             byte;                 { FOR TRUMP CONTRACT. MAX 5. }
{                                   --- Assembler Notation ---
                                     NSRT(0..3,0..12)
                                     NSRT(I,J)  I: PLAYER TURN
                                                J: THE REST OF TRICKS-1 }

  NSRN_:     array[0..12,0..3] of  { MAXIMUM DEPTH OF RECURSIVE CALL }
             byte;                 { FOR NOTRUMP CONTRACT. MAX 5. }
{                                   --- Assembler Notation ---
                                     NSRN(0..3,0..12)
                                     NSRN(I,J)  I: PLAYER TURN
                                                J: THE REST OF TRICKS-1 }

  PLEVELS_:  byte;                 { PLAY LEVEL. 0, 1, 2, ..., 10 }
  NSAMPLEB_: word;                 { Number of Simulation for BID }
  BIDDEPTH_: word;                 { Search Depth of Play Simulation for BID }
  LIMITB_:   word;                 { Upper Limit of Hand Generation (BID) }
  LIMITP_:   word;                 { Upper Limit of Hand Generation (PLAY) }
  SRCHBOTM_: byte;                 { End Play Start Trick: THE REST TRICK - 1 }

                                   { Number of Simulation for: }
  NSAMPLEP_: word;                 { Opening Lead   (Notrump) }
  NSAMPLE1_: word;                 { Search Depth 1 (Notrump) }
  NSAMPLE2_: word;                 { Search Depth 2 (Notrump) }
  NSAMPLE3_: word;                 { Search Depth 3 (Notrump) }
  NSAMPLE4_: word;                 { Search Depth 4 (Notrump) }
  NSAMPLE5_: word;                 { Search Depth 5 (Notrump) }
  NSAMPLE6_: word;                 { Search Depth 6 (Notrump) }
  NSAMPLEL_: word;                 { End Play Zone }
  TSAMPLEP_: word;                 { Opening Lead   (Trump) }
  TSAMPLE1_: word;                 { Search Depth 1 (Trump) }
  TSAMPLE2_: word;                 { Search Depth 2 (Trump) }
  TSAMPLE3_: word;                 { Search Depth 3 (Trump) }
  TSAMPLE4_: word;                 { Search Depth 4 (Trump) }
  TSAMPLE5_: word;                 { Search Depth 5 (Trump) }
  TSAMPLE6_: word;                 { Search Depth 6 (Trump) }
  TSAMPLEL_: word;                 { End Play Zone }
  DSD4_:     byte;                 { Dynamic Search Depth 4: 0=off, 1=on }

  NMEXPECT_: longword;             { Upper Limit of EXPECT executions (Notrump) }
  NMBRANCH_: longword;             { Upper Limit of Branches (End Play: Notrump) }
  TMEXPECT_: longword;             { Upper Limit of EXPECT executions (Trump) }
  TMBRANCH_: longword;             { Upper Limit of Branches (End Play: Trump) }

  FITCOND_ : array[1..32] of byte; { FITCOND(I)=0 : DEAL CONDITION SATISFIED
                                               =1 : NOT SATISFIED
                                               =2 : NOT DEALT YET }

  DBLVL_:    array[0..6] of byte;  { DBLVL(I)+3: POINTS FOR DOUBLE I+1 LEVEL BIDS. }
  LEVTBL1_:  array[0..7] of byte;  { LEVTBL1(I): MINIMUM POINTS FOR
                                               LEVEL I SUIT CONTRACT.}
  LEVTBL2_:  array[0..7] of byte;  { LEVTBL2(I): MINIMUM POINTS FOR
                                               LEVEL I NOTRUMP CONTRACT.}

  SEGBIDNS_: longword;             { SEGMENT ADDRESS OF NS OPENING BID TABLE. }
  SEGBIDEW_: longword;             { SEGMENT ADDRESS OF EW OPENING BID TABLE. }

  MANUAL_, ILLG_, BFUNC_,
  ALT_, OPSIDEP_:            word;
  PFUNC_, P_SIDE_, W_SIDE_:  word;

  CNTRCTS_:  string[4];
  BIDS_:     string[3];
  PCARD_:    string[3];

  NDEALT_ :  byte;
  VULT_ :    array[1..32] of byte;
  DEALERT_ : array[1..32] of byte;
  HANDT_ :   array[1..32,0..3,0..3] of word;  {--- Assembler Notation ---}
                                              { HANDT(0..3,0..3,1..32)   }
                                              { HANDT(suit,side,ndeal),  }
                                              {  not (side,suit,ndeal)!  }
  NDEALT_SAVE_ :  byte;
  VULT_SAVE_ :    array[1..32] of byte;
  DEALERT_SAVE_ : array[1..32] of byte;
  HANDT_SAVE_ :   array[1..32,0..3,0..3] of word;

  HINT_:     byte;                 { Hint Mode: 0=off, 1=on }
                                   { When HINT=1, does not update bidding rule }
                                   { history table                             }

                                                  { RESTRICTED DEAL CONDITIONS }
  RHCPMN_, RHCPMX_,                               {--- Assembler Notation ---}
  RDPMN_,  RDPMX_,                                { RHCPMN(I):    Side I }
  RTPMN_,  RTPMX_:       array[0..3] of byte;
  RSUITMN_, RSUITMX_:    array[0..3,0..3] of byte;  { RSUITMN(I,J):  Side I, Suit J }
  RHONORMN_,RHONORMX_:   array[0..3,0..3] of byte;  { RHONORMN(I,J): Side I, Suit J }
  RTHONORMN_,RTHONORMX_: array[0..3,0..3] of byte;  { RTHONORMN(I,J): Side I, Suit J }
  RHCPNSMN_, RHCPNSMX_,
  RDPNSMN_,  RDPNSMX_,
  RTPNSMN_,  RTPNSMX_:   byte;
  RSUITNSMN_,
  RSUITNSMX_:            array[0..3] of byte;       { RSUITNSMN(J):  Suit J }
  RHONORNSMN_,
  RHONORNSMX_:           array[0..3] of byte;       { RHONORNSMN(J): Suit J }
  RTHONORNSMN_,
  RTHONORNSMX_:          array[0..3] of byte;       { RTHONORNSMN(J): Suit J }


{ Parameters with Default Values }

  T10SW_:    byte = 1;             { 10 OR T }
  LEADAK_:   byte = 0;             { 0=LEAD King FROM AK COMBINATION
                                     1=LEAD Ace  FROM AK COMBINATION }
  COUNTSG_:  byte = 1;             { 0=COUNT SIGNAL OFF
                                     1=COUNT SIGNAL ON }
  UPDWNA_:   byte = 0;             { UPSIDE-DOWN (ATTITUDE) 0=OFF, 1=ON }
  UPDWNC_:   byte = 0;             { UPSIDE-DOWN (COUNT SIGNAL) 0=OFF, 1=ON }
  LENLEADN_: byte = 0;             { LENGTH LEAD (NOTRUMP CONTRACT)
                                     0=4TH BEST, 1=3RD AND LOWEST, 2=Parity, 3=LOWEST }
  LENLEADT_: byte = 0;             { LENGTH LEAD (TRUMP CONTRACT)
                                     0=4TH BEST, 1=3RD AND LOWEST, 2=Parity, 3=LOWEST }

  SeeDummyWhenOL_: byte = 0;       { PARAMETER FOR MiniBRIDGE }
                                   { 0=DUMMY IS HIDDEN WHEN OPENING LEAD. }
                                   { 1=DUMMY IS OPENED WHEN OPENING LEAD. }

  TRSTSIGN_: byte = 1;             { PARAMETER FOR MiniBRIDGE }
                                   { 0=DECLARERE AND DEFENDER DOES NOT TRUST ANY SIGNALS }
                                   { 1=DECLARERE AND DEFENDER TRUST BASIC SIGNALS        }

  TRSTHONO_: byte = 1;             { DECLARERE TRUST HONOUR LEAD SIGNAL }
  TRSTLENG_: byte = 1;             { DECLARERE TRUST LENGTH LEAD SIGNAL }
  TRSTATTI_: byte = 0;             { DECLARERE TRUST ATTITUDE SIGNAL }
  TRSTCOUN_: byte = 0;             { DECLARERE TRUST COUNT SIGNAL }
  TRSTSUIT_: byte = 1;             { TRUST OPPONENTS' SUIT BID }

  S3LEADN_:  byte = 0;             { LEAD FROM xxx (NOTRUMP CONTRACT)
                                     0=TOP, 1=2nd, 2=3rd }
  S3LEADT_:  byte = 0;             { LEAD FROM xxx (TRUMP CONTRACT)
                                     0=TOP, 1=2nd, 2=3rd }
  S4LEADN_:  byte = 2;             { LEAD FROM xxxx (NOTRUMP CONTRACT)
                                     0=TOP, 1=2nd, 2=SAME AS LENGTH LEAD }
  S4LEADT_:  byte = 0;             { LEAD FROM xxxx (TRUMP CONTRACT)
                                     0=TOP, 1=2nd, 2=SAME AS LENGTH LEAD }
  S5LEADN_:  byte = 2;             { LEAD FROM xxxxx.. (NOTRUMP CONTRACT)
                                     0=TOP, 1=2nd, 2=SAME AS LENGTH LEAD }
  S5LEADT_:  byte = 0;             { LEAD FROM xxxxx.. (TRUMP CONTRACT)
                                     0=TOP, 1=2nd, 2=SAME AS LENGTH LEAD }
  ZEROTWON_: byte = 0;             { ZERO OR TWO HIGHER LEADS (NOTRUMP CONTRACT)
                                     10, 9 LEAD SHOW 0 OR 2 HIGHER CARDS
                                     J GUARANTEES NO HIGHER CARDS.
                                     0=OFF, 1=ON }
  ZEROTWOT_: byte = 0;             { ZERO OR TWO HIGHER LEADS (TRUMP CONTRACT)
                                     0=OFF, 1=ON }

{                                  / OPTIONS FOR COMPUTER TOURNAMENTS /
                                   / TO UNDERSTAND OPONENTS' LEADS    / }

  RUSINOWN_: byte = 0;             { RUSINOW LEADS (NOTRUMP CONTRACT)
                                     2ND FROM HONOR SEQUENCE
                                     0=OFF (STANDARD HONOR LEADS)
                                     1=ON ONLY WHEN OPENING LEAD
                                     2=ON WHEN 1ST LEAD OF EACH SUIT }
  RUSINOWT_: byte = 0;             { RUSINOW LEADS (TRUMP CONTRACT)
                                     0=OFF (STANDARD HONOR LEADS)
                                     1=ON ONLY WHEN OPENING LEAD
                                     2=ON WHEN 1ST LEAD OF EACH SUIT }

  L10CONVN_: byte = 0;             { 10 LEAD  (NOTRUMP CONTRACT)
                                     0=STANDARD, 1=CONVENTIONAL }
  L10CONVT_: byte = 0;             { 10 LEAD  (TRUMP CONTRACT)
                                     0=STANDARD, 1=CONVENTIONAL }
  LEADHXX_:  byte = 0;             { LEAD FROM Hxx (1 HONOR AND TWO SMALL)
                                     0=3RD, 1=2ND }
  EXLEADXXXX_: byte = 0;           { EXCEPTIONAL LEAD FROM xxxx
                                     (1) LEAD 2ND FROM 9xxx (vs SUIT & NT)
                                     (2) LENGTH LEAD FROM xxxx IF PARTNER'S SUIT (vs NT)
                                     0=OFF, 1=ON; VALID ONLY WHEN S4LEADN_=0}
  L10ASX_:   byte = 0;             { 0=TREAT 10 AS HONOR }
                                   { 1=TREAT 10 AS NON HONOR }
  L2ND109_:  byte = 0;             { 0=STANDARD }
                                   { 1=TOP FROM xxxx... BUT MAY HAVE 10 OR 9 HIGHER }
                                   {   S4LEADx AND S5LEADx ARE IGNORED }

  WBRIDGE5_: byte = 0;             { 0=NORMAL
                                     1=WBRIDGE5 DEFENSE MODE }
  JACKNEW_:  byte = 0;             { 0=NORMAL
                                     1=TRUST JACK'S NEW SUIT LEAD SIGNAL }
  LFROMXX_:  byte = 0;             { 0=HIGH FROM xx
                                     1=LOW FROM xx }
  LIGHTDBL_: byte = 0;             { 0=NORMAL
                                     1=LIGHT PENALTY DOUBLE BY OPP'S ROBOTS
                                       Q-Plus MODE  }

  R1SEEDO_:  word = $3039;         { =12345, RANDOM NUMBER SEED  }
  R2SEEDO_:  word = $A9FD;         { =43517, FOR FIX RANDOM MODE }
  TEAMMODE_: byte = 1;             { 0 = Match Point Algorithm
                                     1 = IMP Algorithm }

  BLEVEL_:   byte = 2;             { BIDDING AGGRESSIVENESS: 1, 2, 3, 4 }

  PERSON_:   array[0..3] of byte   { PERSON[SIDE]: 0=COMPUTER PLAYER }
             = (0, 0, 0, 0);       {               1=PERSON PLAYER   }

  AUTOSET_:  array[0..3] of byte   { AUTOSET[SIDE]: For computer tournament only.}
             = (0, 0, 0, 0);       { 0: Updates bidding information automatically
                                     1: Not update automatically. (Manual Input) }
  AUTOSETONCE_:
             array[0..3] of byte   { AUTOSETONCE[SIDE]: For computer tournament only.}
             = (0, 0, 0, 0);       { Once AUTOSET[SIDE] has set to 1,
                                     AUTOSETONCE[SIDE]=1, otherwise =0
                                     If AUTOSETONCE[SIDE]=1, bidding table is not refered
                                     when SIDE or partner of SIDE makes bids. }

  AUTOSETB_: byte                  { AUTOSETB: For computer tournament only.}
             = 0;                  { 0: Update Ace condition automatically
                                        (Blackwood and Gerber)
                                     1: Not update automatically. (Manual Input) }

  x2SAMPLES_: byte = 0;            {0=Normal sample numbers}
                                   {1=Double sample numbers}

  SPLAYCACHEOFF_: byte = 0;        { SPLAY cache buffer OFF.   1=Off, 0=On }
  HPLAYCACHEOFF_: byte = 0;        { HPLAY cache buffer OFF.   1=Off, 0=On }
  WLTABLECACHEOFF_: byte = 0;      { WLTABLE cache buffer OFF. 1=Off, 0=On }
  NEXTTRCACHEOFF_: byte = 0;       { NEXTTR cache buffer OFF.  1=Off, 0=On }

{ ===== Assembler Data Area ======================================================== }

{ ** PLAY ** }

  MASK1_:    array[0..12] of word  {     MASK TABLE }
             =( $1,                {             1B }
                $2,                {            10B }
                $4,                {           100B }
                $8,                {          1000B }
                $10,               {         10000B }
                $20,               {        100000B }
                $40,               {       1000000B }
                $80,               {      10000000B }
                $100,              {     100000000B }
                $200,              {    1000000000B }
                $400,              {   10000000000B }
                $800,              {  100000000000B }
                $1000 );           { 1000000000000B }

  MASK2_:    array[0..13] of word
             =( $0,                {             0B }
                $1,                {             1B }
                $3,                {            11B }
                $7,                {           111B }
                $F,                {          1111B }
                $1F,               {         11111B }
                $3F,               {        111111B }
                $7F,               {       1111111B }
                $FF,               {      11111111B }
                $1FF,              {     111111111B }
                $3FF,              {    1111111111B }
                $7FF,              {   11111111111B }
                $FFF,              {  111111111111B }
                $1FFF );           { 1111111111111B }

  MASK3_:    array[0..12] of word
             =( $FFF,              { 111111111111B }
                $FFE,              { 111111111110B }
                $FFC,              { 111111111100B }
                $FF8,              { 111111111000B }
                $FF0,              { 111111110000B }
                $FE0,              { 111111100000B }
                $FC0,              { 111111000000B }
                $F80,              { 111110000000B }
                $F00,              { 111100000000B }
                $E00,              { 111000000000B }
                $C00,              { 110000000000B }
                $800,              { 100000000000B }
                $0    );           { 000000000000B }


  SIDE_:     array[0..3,0..3] of   { SIDE NO. TABLE }
             byte = ((0, 2, 1, 3), {--- Assembler Notation ---}
                     (1, 3, 0, 2), { SIDE(I,J): SIDE NO. OF PLAYER }
                     (2, 1, 3, 0), { I-TH POSITION FROM LEAD SIDE NO. J }
                     (3, 0, 2, 1));

  SUITMK_:   array[0..3] of byte   { SUIT MARK TABLE }
             =( $43,               { 'C' }
                $44,               { 'D' }
                $48,               { 'H' }
                $53 );             { 'S' }

  OPLEAD_:   array[0..3] of byte   { OPENING LEAD TABLE }
             = ( 2, 3, 1, 0 );     { OPLEAD(I): OPENING LEAD SIDE NO. }
                                   {            FOR DECLARER I. }

{ ** DEAL ** }

  NVULT_:    array[0..15] of byte  { Vulnerability Table }
             =( 0, 1, 2, 3,
                1, 2, 3, 0,
                2, 3, 0, 1,
                3, 0, 1, 2 );

  DEALSIDE_: word = $3120;         { DEALER TABLE }

  CHR_A_:    array[0..13] of byte
             =( $41,               { A }
                $4B,               { K }
                $51,               { Q }
                $4A,               { J }
                $31,               { 1 }
                $39,               { 9 }
                $38,               { 8 }
                $37,               { 7 }
                $36,               { 6 }
                $35,               { 5 }
                $34,               { 4 }
                $33,               { 3 }
                $32,               { 2 }
                $2D  );            { - }

{ ** BID ** }
                                   {--- Assembler Notation ---}
(*                                 { 2014/11/17  Modified }
  DBFCT_:    array[0..3,0..3] of   { DBFCT(I,J): FACTER FOR DOUBLE SUIT CONTRACT }
             byte =((9, 8, 7, 6),  {       I: NUMBER OF CARDS IN OPPONENT'S SUIT.}
                    (8, 7, 5, 3),  {       I=0: 2-CARD OR LESS.}
                    (7, 6, 2,$FF), {       I=1: 3-CARD.}
                    (6, 4, 0,$FD));{       I=2: 4-CARD.}
*)
  DBFCT_:    array[0..3,0..3] of   { DBFCT(I,J): FACTER FOR DOUBLE SUIT CONTRACT }
             byte =((7, 7, 6, 5),  {       I: NUMBER OF CARDS IN OPPONENT'S SUIT.}
                    (7, 6, 4, 2),  {       I=0: 2-CARD OR LESS.}
                    (6, 5, 2,$FF), {       I=1: 3-CARD.}
                    (5, 3, 0,$FD));{       I=2: 4-CARD.}
                                   {       I=3: 5-CARD OR LONGER.}
                                   {       J: STRENGTH OF OPPONENT'S SUIT.}
                                   {       J=0: LEVEL 1 OR WEAKER.}
                                   {       J=1: LEVEL 2 }
                                   {       J=2: LEVEL 3 }
                                   {       J=3: LEVEL 4 OR STRONGER. }

                                   {--- Assembler Notation ---}
  DOWNTB_:   array[0..3,0..3] of   { DOWNTB(I,J): BOADER LINE DOWN TRICKS BY DOUBLED}
             byte =((2, 3, 4, 5),  {        I: BIDDING LEVEL. }
                    (2, 4, 5, 7),  {        I=0: PART SCORE. }
                    (1, 2, 3, 4),  {        I=1: GAME. }
                    (1, 3, 4, 6)); {        I=2: SMALL SLAM. }
                                   {        I=3: GRAND SLAM. }
                                   {        J: VULNERABILITY. }
                                   {        J=0: WE NONVUL  THEY NONVUL. }
                                   {        J=1:    VUL          NONVUL. }
                                   {        J=2:    NONVUL       VUL. }
                                   {        J=3:    VUL          VUL. }

  LEVMK_:    array[0..6] of byte   { BID LEVEL CHARACTER }
             =( $31,               { 1 }
                $32,               { 2 }
                $33,               { 3 }
                $34,               { 4 }
                $35,               { 5 }
                $36,               { 6 }
                $37  );            { 7 }

  BIDMK_:    array[0..4] of byte   { BID SUIT CHARACTERS }
             =( $43,               { 'C' }
                $44,               { 'D' }
                $48,               { 'H' }
                $53,               { 'S' }
                $4E );             { 'N' }

  NXTSIDE_:  array[0..3] of byte   { NEXT PLAYER SIDE }
             =( 2, 3, 1, 0 );


{ ===== Assembler Common Area ====================================================== }

  VUL_:      byte;                 { VULNERABILITY.
                                   { 0 = BOTH NON-VUL      1 = NS VUL  }
                                   { 2 = EW VUL            3 = BOTH VUL}
  DEALER_:   byte;
                                   {--- Assembler Notation ---}
  HANDO_:    array[0..3,0..3] of   { HANDO(I,J): ORIGINAL CARD HOLDING OF SIDE I,SUIT J.}
             word;

  HAND_:     array[0..3,0..3] of   { HAND(I,J): GENERATED CARD HOLDING OF SIDE I,SUIT J.}
             word;

  DECLS_:    byte;                 { DECLARER SIDE NO. }
                                   { 4 = BIDDING CONTINUED. }
  CNTRCT_:   array[0..2] of byte;  { CNTRCT(0): TRUMP SUIT NO.  }
                                   {       (1): CONTRACT LEVEL. }
                                   {       (2): 0=NON DOUBLED, 1=DOUBLED, 2=REDOUBLED.}

                                   { HAND CONDITION DERIVED FROM
                                     BIDDING INFORMATION.
                                     BSUITMN(I,J): Side I, Suit J,
                                     BHCPMN(I):    Side I }
  BSUITMN_, BSUITMX_,
  AFTERFIT_:           array[0..3,0..3] of byte;
  BSUITMNORG_:         array[0..3,0..3] of byte;
  BHCPMN_,  BHCPMX_:   array[0..3] of byte;
  BTPMN_,   BTPMX_:    array[0..3] of byte;
  BNACE_:              array[0..3] of byte;
  BNKING_:             array[0..3] of byte;
  BDPMN_, BDPMX_:      array[0..3] of byte;

                       { Roman Key Card Blackwood }

  BWTYPE_:             byte;
                       { 0=Simple Blackwood throughout }
                       { 1=Roman Key Card Blackwood If there is an agreed trump suit. }
                       {   Simple Blackwood if there has been no agreement. }
                       { 2=Roman Key Card Blackwood throughout }

  RKCBTYPE_:           byte; { 0=0314 TYPE }
                             { 1=1430 TYPE }
  NKEYCRD1_,
  NKEYCRD2_:           array[0..3] of byte;
                       { NUMBER OF KEY CARDS 1 (SIDE I). $FF=NO CONDITION         }
                       { NUMBER OF KEY CARDS 2 (SIDE I). NKEYCRD1 OR NKEYCRD2     }
                       { SET NKEYCRD1=NKEYCRD2 IF THERE IS ONE KEY CARD CONDITION }

  AGSUIT_:             byte;
                       { AGREED SUIT NO.                               }
                       { $FF=RKCB 4NT HAS NOT BEEN CALLED.             }
                       { ** Computer Tournament only **                }
                       { 4=RKCB 4NT HAS CALLED BUT NO AGREED SUIT.     }
                       {   AT THE AUCTION STAGE, IGNORE THE CONDITION. }
                       {   AT THE PLAY STAGE, TRUMP IS AGREED SUIT.    }
                       {   WHEN NOTRUMP, IGNORE THE CONDITION.         }
  AGSUITW_:            byte;
                       { AGREED SUIT NO OF SIDE I. }
                       { $FF=NO RKCB CONDITION     }

  QUEENFLG_:           array[0..3] of byte;
                       { 0=NO QUEEN IN THE TRUMP SUIT (SIDE I) }
                       { 1=THRER IS QUEEN IN THE TRUMP SUIT.   }
                       { $FF=UNKNOWN                           }

                       { Competitive Double }

  COMPDBL_:             byte;
                       { 0=Competitive Double OFF }
                       { 1=Competitive Double ON }
                       {   When last bid is opponent's fit suit (7+card),     }
                       {   double is for takeout through 3D showing two or    }
                       {   three unbid suit (or a suit with extra length)     }

  OPENSIDE_:           byte;       { Opening Side. 4=Not opened yet}
  OPENSUIT_:           byte;       { Opening Suit }
  OPENLEV_:            byte;       { Opening Level }
  OPLENCHK_:           byte;

                                   { HAND CONDITION FOR PLAY STAGE }
  PSUITMN_, PSUITMX_:  array[0..3,0..3] of byte;
  PHCPMN_,  PTPMN_:    array[0..3] of byte;

  QSUITMN_, QSUITMX_:  array[0..3,0..3] of byte;
  QHCPMN_,  QHCPMX_:   array[0..3] of byte;

  NCHR_:     word;
  CHADS_:    longword;

  NSCARD_:   byte;
  NSUITMN_:  array[0..3,0..3] of byte;
  NSUITMX_:  array[0..3,0..3] of byte;
  NSUITMNO_: array[0..3,0..3] of byte;
  HCPMN_:    array[0..3] of byte;
  HCPMX_:    array[0..3] of byte;
  HCPMNO_:   array[0..3] of byte;
  VOIDR_:    array[0..3,0..3] of byte;
  CSTAT_:    array[0..3,1..13] of byte;  {--- Assembler Notation ---}
                                         { CSTAT(1..13,0..3)        }
  R1SEED_:      word;
  R2SEED_:      word;
  RHND_:        array[0..3,1..13] of byte;  {--- Assembler Notation ---}
                                            { RHND(1..13,0..3)         }
  HCPR_:     array[0..3] of byte;
  DPR_:      array[0..3] of byte;
  NTR_:      array[0..3] of byte;
  NSUITR_:   array[0..3,0..3] of byte;
  NHONOR_:   array[0..3,0..3] of byte;
  NTHONOR_:  array[0..3,0..3] of byte;
  RNKR_:     array[0..3,0..3] of word;
  NACER_:    array[0..3] of byte;
  NKINGR_:   array[0..3] of byte;
  TKINGR_:   array[0..3] of byte;
  TQUEENR_:  array[0..3] of byte;
  CFIT_:     word;
                                         { ===== Bidding Rule History Table ===== }
                                         { Max 16 bids, 3000 rules                }
                                         { This table is used for hand generation }
  HT_NBID_:  array[0..15] of byte;
  HT_ADDR_:  array[0..15] of word;
  HT_NOPBID_:array[0..15] of byte;
  HT_SIDE_:  array[0..15] of byte;
  HT_SUIT_:  array[0..15] of byte;
  HT_LEVEL_: array[0..15] of byte;
  HT_BSUITMN_: array[0..15,0..3,0..3] of byte;
  HT_DFITFLG_: array[0..15,0..3,0..3] of byte;
  HT_RULE_:  array[0..3275,0..19] of byte;  {--- Assembler Notation ---}
                                            { HT_RULE(0..19,0..3275) }

                                       { ===== RNDHND  WORK AREA =================== }
  SCARD_:    array[1..52] of byte;
  SHCPT_:    byte;

  SNT_:      array[0..3] of byte;
  DST_:      array[0..3] of byte;
  DSUITMN_:  array[0..3,0..3] of byte;
  DSUITMX_:  array[0..3,0..3] of byte;
  DHCPMN_:   array[0..3] of byte;
  DHCPMX_:   array[0..3] of byte;
  DSUITMNS_: array[0..3] of byte;
  DSUITMXS_: array[0..3] of byte;
  DHCPMNS_:  byte;
  DHCPMXS_:  byte;
  FLG_:      array[0..3] of byte;
  RNPTR_:    word;
  RANDN_:    array[1..106] of word;{ 52 words * 2 SET + 2 words (NEXT NUMBER) }
  K_:        byte;
  L_:        byte;
  KH_:       byte;
  DERAND_:   byte;
  DESIDE_:   word;

                                       { ===== CLHDP  WORK AREA ==================== }
  FACE_:     array[0..3,0..3] of byte;
  NSUITX_:   array[0..3,0..3] of byte;
  TSUBKQJ_:  array[0..3] of byte;
  CSUITW_:   word;

                                       { ===== HANDI  WORK AREA ==================== }
  RANKW_:    array[0..3,0..12] of byte;{--- Assembler Notation ---}
                                       { RANKW(0..12,0..3)        }
  HSUITW_:   word;

{ ===== Assembler Work Area commonly used by DEAL, GETHAND, BID and PLAY =========== }

  RHNDW_ :   array[0..3,1..13] of byte;{--- Assembler Notation ---}
                                       { RHNDW(1..13,0..3)        }
  TPMN_:     array[0..3] of byte;
  TPMX_:     array[0..3] of byte;
  RNKW_:     array[0..3,0..3] of word;

  SAHDP_ :   word;                 { DEFFERENCE FROM GIVEN CONDITION. }
  FLAG_ :    byte;                 { 0 : FIND HAND ON CONDITION  }
                                   { 1: NOT FIND HAND ON CONDITION }
  TSUIT_:    byte;                 { TRUMP SUIT NO. }


{ ===== Assembler Work Area for DEAL =============================================== }


{         **** Parameter Area **** }

  LIMITD_:  integer;

  RSEED2_,  RSEED1_,  NDEAL_:   word;

{         **** WORK AREA **** }

  HANDN_ :   word;                 { NUMBER OF DEAL }
  LOOPN_ :   integer;

  SAHDP1_ :  word;                 { DEFFERENCE FROM GIVEN CONDITION. }

{ ===== Assembler Work Area for GETHAND ============================================ }

  HANDT_OFF_:longword;              { HAND(4,4,32) FIRST ADDRESS }
  HANDS_OFF_:longword;
  RNKW_OFF_: longword;
  DEALNO_:   word;
  REMC_:     array[0..3] of word;   { REMAINING CARD TABLE AT THE START OF  }
                                    { A TRICK. UPDATED AT THE END OF TRICK. }
  HANDS_:    HandType;


{ ===== Assembler Work Area for BID ================================================ }

  TP_:       array[0..3] of byte;  { TP(I):  TOTAL POINT OF SIDE I (HCP+DP)    }
  HCP_:      array[0..3] of byte;  { HCP(I): HIGH CARD POINTS OF SIDE I.       }
  HCP_S_:    array[0..3] of byte;  { HCP(I): SIMPLE HIGH CARD POINTS OF SIDE I.}
  DP_:       array[0..3] of byte;  { DP(I):  DISTRIBUTIONAL POINTS OF SIDE I.  }
  LEN_:      array[0..3,0..3] of   { LEN(I,J):  SUIT LENGTH OF SIDE I,SUIT J   }
             byte;
  STRG_:     array[0..3,0..3] of   { STRG(I,J): SUIT STRENGTH OF SIDE I,SUIT J.}
             byte;
  CTRLT_:    array[0..3,0..3] of   { CTRLT(I,J):SUIT CONTROL OF SIDE I,        }
             byte;                 {            SUIT J.(SUIT CONTRACT)         }
  CTRLN_:    array[0..3,0..3] of   { CTRLN(I,J):SUIT CONTROL OF SIDE I,        }
             byte;                 {            SUIT J.(NOTRUMP CONTRACT)      }

  TADR_:     word;
  TSEG_:     longword;
  PLYTRK_:   array[0..3] of byte;  { PLYTRK(I): 2*(PLAYING TRICKS) OF SIDE I }

  NSIDE_:    byte;                 { CURRENT BID SIDE }
  NBID_:     byte;                 { NUMBER OF BIDS }
  BIDSEQ1_:  array[0..51] of byte;
  BIDSEQ2_:  array[0..51] of byte;
  BIDSEQ3_:  array[0..51] of byte;
  BIDSEQ4_:  array[0..51] of byte; { 1=BIDDING TABLE BID (OR MANUAL INPUT), }
                                   { 0=COMPUTER SIMULATION BID              }
  CUEBYSIM_: array[0..3] of byte;  { 1=CUE BID HAS DONE BY COMPUTER SIMULATION }
                                   { 0=NO CUE BID BY COMPUTER SYMULATION       }

  ST2_:      array[0..1] of byte;
  STP2_:     array[0..1] of byte;


  WSUITMN_:  array[0..3] of byte;  { HAND CONDITION TABLE (WORK) }
  WSUITMX_:  array[0..3] of byte;

  FREQ_:     array[0..6,0..7] of word; {--- Assembler Notation ---}
                                       { FREQ(0..7,0..6) }
  FREQ_ORG_: array[0..6,0..7] of word; {--- Assembler Notation ---}
                                       { FREQ_ORG(0..7,0..6) }
  FREQ1_:    array[0..6,0..7] of word;
  FREQ2_:    array[0..6,0..7] of word;
  FREQ3_:    array[0..4] Of word;
  FREQPASS_, FREQDBL_:   word;

  LPT_:      array[0..3] of byte;  { LPT(I):  LONG SUIT POINT OF SIDE I }
  APT_:      array[0..3] of byte;  { APT(I):  ACE POINT OF SIDE I       }
                                   { ACE=0.5, Q & J=-0.25, MAX=1, MIN=0 }
  D4333_:    array[0..3] of byte;
  LIMRAIS2_: array[0..3] of byte;
  DFITFLG_:  array[0..3,0..3] of byte;

  OSUITMN_:  array[0..3,0..3] of   { HAND CONDITION FOR PERSON PLAYER }
             byte;
  OSUITMX_:  array[0..3,0..3] of byte;

  ARTIF5_:   array[0..3] of byte;
  PLYEXTRA_: array[0..3] of byte;
  OHCPMN_:   array[0..3] of byte;
  OHCPMX_:   array[0..3] of byte;
  OTPMN_:    array[0..3] of byte;
  OTPMX_:    array[0..3] of byte;

  HCPPLUS_:  array[0..3] of byte;
  LPPLUS_:   array[0..3] of byte;
  SUBKQJ_:   array[0..3] of byte;
  ADDHCP_, ADDTP_:   byte;

  NXTSGN_:   byte;
  NXTSEG_:   longword;
  NXTADR_:   word;

  BIDLEN_:   byte;
  BIDSEG_:   longword;
  BIDADR_:   word;

  CURLEN_:   byte;
  CURSEG_:   longword;
  CURADR_:   word;

  NSAM_:     word;
  SEGBID_:   longword;             { SEGMENT ADDRESS OF CURRENT BIDDING TABLE.}
  PASSEQU_:  word;
  MAXFREQ_:  word;
  AFTPASS_:  byte;

  WHCPMN_,  WHCPMX_,  WTPMN_,
  WTPMX_,   WDPMN_,   WDPMX_,
  NOPBID_,  UPFLAG_,  PLYFLG_,
  WPLYMN_,  MJFIT_,   MNFIT_,
  BID4NS_,  BID4EW_,
  DBLBID_,  PTDBLBID_, PTDBLSUIT_, PTDBLEVEL_,
  CUEBID_,  LIMRAISE_,
  SUIT_, SUIT2_, LEVEL_, LEVEL2_,
  ST_,      STP_,     EOT_,
  FIND_,    EOTOLD_,  ASSUME6_,
  NEWSUIT_, REBID_, PTPMNORG_, BHCPMXORG_,
  PTPMNOLD_,PHCMNOLD_,ILLCHK_,
  F4NT_,    PT4NT_, F5NT_,
  FQASK_, FQRESP_, JMP6OVER4NT_,
  LRSUIT_,  NTOPEN_,  OVTKOUT_,
  GERBER_,  ARTIF_,   ECHECK_, TKDOUBLE_,
  TPMNOLD_, HCPMNOLD_,JMPBID_, REVERSE_,
  TDP_,     SHIFTHCP_,PSIDE_,
  TOTLENGT_,COMPBID_, COMPBID2_, JMP5MINR_,
  DRAISE_,  PREFER_,  PARTNERBID_,
  DBLSUIT_, DBLEVEL_, DBLARTIF_,
  NOTSURE_, DIFFTP_, DIFFTP2_,
  FINDGAME_,OPPSUITF_, PENALTYPASS_:         byte;


                                       { ===== SERBID  WORK AREA =================== }
  NOPBIDS_,
  OMAT_, OPRT_, DBLDEF_:  byte;
  OI_:                    word;

                                       { ===== SERTBL  WORK AREA =================== }
  BIDTBL_:   array[0..19] of byte;
  ACE_:      array[0..3] of byte;
  KING_:     array[0..3] of byte;
  QUEEN_:    array[0..3] of byte;

  SLAMZONE_, DIFFSOL_,
  SSIDE_,    MAT_,
  VL_,       FIT9_,
  DPMAX_,    MATMINUS_,
  MINOR4_, NCONTROL_:   byte;
  FITRULE_:             word;

                                       { ===== HGENB  WORK AREA ==================== }
  LOOPB_, LIMITBW_:   word;
  CHKFLG_,  NOACE_:   byte;

                                       { ===== HEVAL  WORK AREA ==================== }
  DPMINUS_: array[0..3] of byte;
  HCPSUB1_, TEN9_, TEN9_W_,
  NENTRY_, QJDBLTON_: byte;
  HANDIJ_:            word;
  GOOD5CARD_:         array[0..3] of byte;

                                       { ===== SHEVAL  WORK AREA ==================== }
  KQJMINUS_,
  OPPSHRT_, SHPT_:    byte;
  BIDBYOPP_:          array[0..3] of byte;

                                       { ===== CALBID, BIDLEV  WORK AREA =========== }
  TOTLEN_:   array[0..3] of byte;
  TOTSTRG_:  array[0..3] of byte;
  TOTCTT_:   array[0..3] of byte;
  TOTCTN_:   array[0..3] of byte;
  MAXLEN_:   array[0..3] of byte;
  MAXSTRG_:  array[0..3] of byte;
  OPPSUIT_:  array[0..3] of byte;
  OPPCOUNT_: array[0..3] of byte;
  WDP_:      array[0..3] of byte;

  NACE_,    NKING_,
  MAJOR1_,  MAJOR2_,  MINOR1_,
  TSUIT2_,  MINOR2_,  BID1_,  BID2_,
  LSIDE_,   LSUIT_,  LLEVEL_,
  LSIDE2_,  LSUIT2_, LLEVEL2_,
  LSUITNEW_, NUNBID_, NBIDSUIT_, DBLSIDE_,
  PTPENDBL_, PTPENSUIT_,
  DBL_, PENDBL_, OPPSUITW_,
  CUESUIT1_, CUESUIT2_, CUELEVEL_, DB0_,
  RL_,      ML_,      MLPLUS_,  MLINC_,
  RL2_,     ML2_,     MLPLUS2_, MLNT_,
  TSUIT_2ND_, RL_2ND_,
  TOTHCP_,  TOTDP_,   DOWN_, CLOSE_,
  OPSIDE_,  OVSIDE_,  FITFLAG_,
  LNGSUIT_, RLPOINT_, RLPOINT2_,
  TOTACE_,  TOTKING_, KINGIN9_, BID0_,
  FIT8LEN_, FIT8NOTSURE_,
  BIDNT_,   NOTCHNG_,
  FIT8_,    AVOIDOPP_,
  STPFLG_,  SURESTOP_, OPPARTIF_,
  SOLID6_,
  MLADJ_,   MJREBID_, OPEN2C2D_,P_,
  FIT_SPADE_, FIT_HEART_,
  FIT_DIAMOND_, FIT_CLUB_,
  FIT_SUIT_, FIT_TOTLEN_,
  FIT_SURE_, FIT_LONG_, FIT_MORE_,
  BWIN_, BLOSE_, PLEVELS_ORG_:        byte;

  DOUBLED_SUIT_:   word;

{ ===== Assembler Work Area for PLAY =============================================== }

                                       { ===== HAND TABLE VARIABLES ================ }

                                       { ORIGINAL HAND TABLE AT THE START OF TRICK. }
  NTO_:      array[0..3] of byte;      { NTO(I): NUMBER OF CARDS IN SUIT I   }
                                       {--- Assembler Notation ---}
  NSUITO_:   array[0..3,0..3] of byte; { NSUITO(I,J): NUMBER OF CARDS IN THE }
                                       {              SIDE I OF THE SUIT J   }
                                       {--- Assembler Notation ---}
  RNKO_:     array[0..3,0..3] of word; { RNKO(I,J):   CONTENTS OF THE SIDE I }
                                       {              OF THE SUIT J          }
                                       { K-TH BIT SHOWS CARD HOLDING OF RANK K }
                                       {          0=NOT HOLDING   1=HOLDING.   }

  NSUITORG_: array[0..3,0..3] of byte; { ORIGINAL HAND WHEN DUMMY IS OPENED  }
  RNKORG_:   array[0..3,0..3] of word; { ORIGINAL HAND WHEN DUMMY IS OPENED }

                                       { GENERATED HAND TABLE AT THE START OF TRICK. }
  NTP_:      array[0..3] of byte;
  NSUITP_:   array[0..3,0..3] of byte;
  RNKP_:     array[0..3,0..3] of word;

  PCSTAT_:   array[0..3,0..12] of byte;{--- Assembler Notation ---}
                                       { PCSTAT(0..12,0..3)  CARD STATUS TABLE }

  TRK_:      byte;                     { THE REST OF THE TRICKS AT THE END OF SEARCH }
  LEADP_:    byte;                     { LEAD SIDE AT THE START OF SEARCH }
  NTURN_:    byte;                     { TURN NO. OF THE 1ST PLAYER OF THE TRICK }
  PTURN_:    byte;                     { TURN NO. OF THE TARGET PLAYER TO CALCULATE }
  PSUIT_:    array[0..3] of byte;      { PSUIT(I): SUIT NO. OF PLAYED CARD, SIDE I}
  PRNK_:     array[0..3] of byte;      { RANK(I):  RANK OF PLAYED CARD, SIDE I }

  LEAD1ST_:  byte;                     { LEADP AT SEARCH STARTING }
  NTURN1ST_: byte;                     { NTURN AT SEARCH STARTING }
  LSUIT1ST_: byte;                     { LEAD SUIT AT SEARCH STARTING }
  TRKSTART_: byte;                     { TRK   AT SEARCH STARTING }

                                       { ===== MISCELLANEOUS VARIABLES ============= }
  PLEA_, PLEB_,
  PLEC_, PLED_,
  PLEE_:         array[0..15] of byte; { PLE TABLE }

  PLEY_, PLEZ_:  array[0..15] of byte; { PLEZ TABLE }
  PLEY_TRP_,
  PLEZ_TRP_: byte;

  TCHECK_:   byte;                     { TRUMP HOLDING FLAG. 1=BOTH SIDE }
  NSERCH_:   byte;                     { MAXIMUM DEPTH OF RECURSIVE CALL }
  ISERCH_:   byte;                     { CURRENT DEPTH OF RECURSIVE CALL }
  CLMFLG_:   byte;                     { 0=CLAIM NO,  1=CLAIM OK,  2=CONCEDE OK }
                                       {--- Assembler Notation ---}
  VOIDMK_:   array[0..3,0..3] of byte; { VOIDMK(I,J): THE SUIT J OF SIDE I IS KNOWN }
                                       {              VOID ?  NO=0,  YES=1 }
  PLAYEDMK_: array[0..3,0..3] of byte; { PLAYEDMK(I,J): NUMBER OF PLAY OF SUIT J BY }
                                       {                SIDE I ?  0=NOT PLAYED YET  }
  LASTPLAY_: array[0..3,0..3] of byte; { LASTPLAY(I,J): 0=NOT PLAYED (SIDE I, SUIT J)}
                                       {                1=LAST PLAY IS SUIT LEAD     }
                                       {                2=LAST PLAY IS SUIT FOLLOW   }
                                       {                3=LAST PLAY IS DISCARD       }

  DWIN_:     byte;                     { WINNING TRIKS OF DECLARE }
  CWINT_:    byte;                     { PLAYER'S TRUMP WINNERS }
  CWIN0_:    byte;                     { PLAYER'S QUICK WINNERS }
  CLOSE0_:   byte;                     { PLAYER'S QUICK LOSERS }
  PSX_:      byte;                     { SUIT NO. OF PLAY CARD }
  PRX_:      byte;                     { RANK OF PLAY CARD }

  DUMMY_:    byte;                     { DUMMY SIDE NO. }

  SRCHBOTM_ORG:  byte;
  NSERCH_ORG:    byte;
                                  { ===== BOTH FINESS SUIT INFORMATION ============= }
                                  {       DECLARER SIDE AND NOT TRUMP SUIT ONLY      }
  BFTYPE_:   array[0..3] of byte; { BFTYPE(I): BOTH FINESS TYPE OF SUIT I.   }
                                  { 0=NON BOTH FINESS SUIT                   }
                                  { 1=AJ-KT TYPE, 2=KT-Q9 TYPE, 3=Q9-J8 TYPE }
  BFTLEN_:   array[0..3] of byte; { TOTAL NUMBER OF BOTH FINESS SUIT IN DECLARER SIDE }
  BFTLENOPP_:array[0..3] of byte; { TOTAL NUMBER OF BOTH FINESS SUIT IN DEFENDER SIDE }
  BFKEY_:    array[0..3] of byte; { 0=KEY CARD SIDE IS SAME AS PREVIOUS SAMPLE }
                                  { 1=KEY CARD SIDE IS DIFFERENT FROM PREVIOUS SAMPLE }
  BFKSIDE_:  array[0..3] of byte; { KEY CARD SIDE OF CURRENT SAMPLE }

  BFTLENW_, BFTLENOPPW_, BFTYPEW_:    byte;

  AKQASUM_, AKQCARD_:  array[0..3] of byte;

  NEXPECT_, NBRANCH_:  longword;
  NSAMPLE_:            word;

  ORSIDE_,
  DCLSUIT1_, DCLSUIT2_,
  DFF_, ESIDE_,
  WP_, LP_,
  TDBLDMY2_, TDBLDMY3_,
  DBLDMY_, DBLDMY2_, DBLDMY3_,
  HFLAG_, HFLAG3_, CHNG_,
  CHNGFLG_, PLYSIDE_:  byte;

                                       { ===== SIGNAL RELATED VARIABLE ============= }
  XLEAD_, XCARD_,
  HLEAD_, HCARD_,
  K2LEAD_, K2CARD_,
  L2LEAD_, L2CARD_,
  MUDLEAD_, RTRNLEAD_,
  DFSIGN_, DFCARD_,
  DFCARD2_,
  CNTSIG1_, CNTCARD1_,
  CNTSIG2_, CNTCARD2_,
  MHCARD_, MHSIDE_:    array[0..3] of byte;
  DRPCARD1_,DRPCARD2_,
  DRPSIDE_:            array[0..3] of byte;
  DECLNOAQ_:     array[0..3] of byte;  { DECLNOAQ_(SUIT NO.): INITIAL VALUE=13 }
                                       { CARD NO. OF RANK 0 IF DECLARER ASSUMED NOT TO HAVE BOTH RANK 0 AND 2 }

  RTRNCARD_, RTRNLOW_: byte;
  OLSUIT_:             byte;           { OPENING LEAD SUIT }
  OLSIDE_:             byte;           { OPENING LEAD SIDE }

                                       { ===== EXA INPUT DATA ====================== }

  NT_A_:     array[0..3] of byte;      { HAND TABLE FOR EXB }
  NSUIT_A_:  array[0..3,0..3] of byte;
  RNK_A_:    array[0..3,0..3] of word;
  TRK_A_:    byte;
  LEAD_A_:   byte;
  TSUIT_A_:  byte;

                                       { ===== EXA OUTPUT DATA ===================== }

  WLTB_:     array[0..17,0..7] of byte;{--- Assembler Notation ---}
                                       { WLTB(0..7,0..17)                }
                                       { WIN-LOSE TABLE (1)-(18)         }
                                       { WLTB(I): WIN, WIN0, WINT, WINE, }
                                       {          LOSE,LOSE0,LOSET,LOSEE }

                                       { ===== EXB INPUT DATA ====================== }

  NT_B_:     array[0..3] of byte;      { HAND TABLE FOR EXB }
  NSUIT_B_:  array[0..3,0..3] of byte;
  RNK_B_:    array[0..3,0..3] of word;
  TRK_B_:    byte;
  LEAD_B_:   byte;
  TSUIT_B_:  byte;

  LCONA_B_:  byte;                     { 1-LOSE RUFF BY LEAD SIDE.  0=NO, 1=YES }
  OINDEX_B_: longword;                 { TOP ADDRESS OF WIN-LOSE TABLE (1) }

                                       { ===== EXC INPUT DATA ====================== }

  NT_C_:     array[0..3] of byte;      { HAND TABLE FOR EXC }
  NSUIT_C_:  array[0..3,0..3] of byte;
  RNK_C_:    array[0..3,0..3] of word;
  TRK_C_:    byte;
  LEAD_C_:   byte;
  TSUIT_C_:  byte;

  TCASH_C_:  byte;                     { CASHED TRUMP TRICKS }
  TRP_:      array[0..3] of byte;      { THE REST OF THE TRUMPS }
  LCONA_C_:  byte;                     { 1-LOSE RUFF BY LEAD SIDE.  0=NO, 1=YES }

  LCONB_:    byte;                     { NUMBER OF CONTROLS LOSED BY LEAD SIDE }
  RUFFN_:    byte;                     { NUMBER OF THE RUFF BY NORTH }
  RUFFS_:    byte;                     { NUMBER OF THE RUFF BY SOUTH }
  WSUIT_C_:  byte;                     { WINNER SUIT NO. FOR NO-LOSE DISCARD }
                                       { 4=NO DISCARD                        }
  DSUIT_C_:  byte;                     { DISCARDED SUIT NO, 4=NO DISCARD     }
  OINDEX_C_: longword;                 { TOP ADDRESS OF WIN-LOSE TABLE (1) }
  TRUMPN_B_: byte;
  TRUMPS_B_: byte;

                                       { ===== EXPECT INPUT DATA =================== }

  NT_E_:     array[0..3] of byte;      { HAND TABLE FOR EXPECT }
  NSUIT_E_:  array[0..3,0..3] of byte;
  RNK_E_:    array[0..3,0..3] of word;
  TRK_E_:    byte;
  LEAD_E_:   byte;
  TSUIT_E_:  byte;

  LCON_:     byte;                     { NUMBER OF CONTROLS TO BE LOST }
  TRUMP1_:   array[0..3] of byte;      { NUMBER OF TRUMPS FOR RUFF     }
                                       { WHEN COUNT NS SIDE WINNERS    }
  TRUMP2_:   array[0..3] of byte;      { NUMBER OF TRUMPS FOR RUFF }
                                       { WHEN COUNT EW SIDE WINNERS }

  WSUIT1_,                             { WINNER SUIT NO. FOR NO-LOSE DISCARD }
  WSUIT2_:   byte;                     { 4=NO DISCARD                        }
  DSUIT1_,
  DSUIT2_:   byte;                     { DISCARDED SUIT NO, 4=NO DISCARD     }

                                       { ===== EXPECT OUTPUT DATA ================== }

  WIN_E_:    byte;                     { NUMBER OF WINNERS IN LEAD SIDE }
  WIN0_E_:   byte;                     { QUICK WINNERS }
  WINT_E_:   byte;                     { TRUMP WINNERS }
  WINE_E_:   byte;                     { BIT 0-1:NO ENTRY QUICK WINNERS }
                                       {         LESS THAN TOTAL TRICKS }
                                       { BIT 2-3:FINESS QUICK WINNERS.  }
                                       { BIT 4-5:NO ENTRY QUICK WINNERS }
                                       {         OVER TOTAL TRICKS      }
                                       {         WE0-(BIT 0-1)          }
                                       { BIT 6-7:ENTRY FACTOR(0,1,2)    }
  LOSE_E_:   byte;                     { NUMBER OF LOSERS IN LEAD SIDE }
  LOSE0_E_:  byte;                     { QUICK LOSERS }
  LOSET_E_:  byte;                     { TRUMP LOSERS }
  LOSEE_E_:  byte;                     { LOWER: QUICK LOSERS WHICH CAN NOT      }
                                       {        BE CASHED BECAUSE LACK OF ENTRY }
                                       { UPPER: POTENTIAL LOSERS }

                                       { ===== DCARD INPUT DATA ==================== }

  LOSERF_:   byte;                     { 0=DISCARD THE QUICK LOSERS }
                                       { 1=DISCARD THE 2ND LOSERS }
  DSIDE_:    byte;                     { DISCARD SIDE. 0=NS, 1=EW }
  TSUIT_D_:  byte;
  TRUMP_D_:  array[0..3] of byte;      { NUMBER OF TRUMPS FOR RUFFIN EACH SIDE }

                                       { ===== DCARD INPUT/OUTPUT DATA ============= }

  NT_D_:     array[0..3] of byte;      { HAND TABLE FOR DCARD }
  NSUIT_D_:  array[0..3,0..3] of byte;
  RNK_D_:    array[0..3,0..3] of word;

                                       { ===== DCARD OUTPUT DATA =================== }

  WSUIT_D_:  byte;                     { WINNER SUIT NO. FOR NO-LOSE DISCARD }
                                       { 4=NO DISCARD                        }
  DSUIT_D_:  byte;                     { DISCARDED SUIT NO, 4=NO DISCARD     }

                                       { ===== HPLAY INPUT DATA ==================== }

  NT_H_:     array[0..3] of byte;      { HAND TABLE FOR HPLAY }
  NSUIT_H_:  array[0..3,0..3] of byte;
  RNK_H_:    array[0..3,0..3] of word;
  TRK_H_:    byte;
  LEAD_H_:   byte;
  TSUIT_H_:  byte;

  WSIDE_H_:  byte;                     { WINNER COUNT SIDE.  0=NS, 1=EW }
  TRUMP_H_:  array[0..3] of byte;      { NUMBER OF TRUMPS FOR RUFFIN EACH SIDE }
  WSUIT_H_:  byte;                     { WINNER SUIT NO. FOR NO-LOSE DISCARD }
                                       { 4=NO DISCARD                        }
  DSUIT_H_:  byte;                     { DISCARDED SUIT NO, 4=NO DISCARD     }
  MUSTHRUF_H_: array[0..3] of byte;    { HAVE TO RUFF BY HIGH CARD }

                                       { ===== HPLAY OUTPUT DATA =================== }

  W0_H_:     byte;                     { NO-LOSE WINNERS }
  WE0_H_:    byte;                     { NO-LOSE WINNERS WHICH CAN NOT CASHED }
                                       { BECAUSE LACK OF ENTRY                }
  W0T_H_:    array[0..1] of byte;      { W0T(I): NO-LOSE WINNERS BY RUFF }
                                       {         IN WINNER COUNT SIDE    }
                                       { W0T(1)=N OR E, W0T(2)=S OR W    }
  W11_H_:    byte;                     { 1-LOSE WINNERS }
  W12_H_:    byte;                     { 1-LOSE WINNERS }
  LST11_H_:  byte;                     { ESTABLISH SUIT NO FOR W11 }
  LST12_H_:  byte;                     { ESTABLISH SUIT NO FOR W12 }
  LL11_H_:   byte;                     { LOSER TYPE FOR W11              }
                                       {-1=NEED TO CASH OPPONENT'S TRUMP.     }
                                       { 0=NO-LOSE WINNER OF OPPONENT OR RUFF }
                                       { 1= 1-LOSE WINNER                     }
                                       { 2= 2 OR MORE LOSE WINNER             }
                                       { 7=W11 IS 0.                          }
  LL12_H_:   byte;                     { LOSER TYPE FOR W12           }

  WS0_:      array[0..3] of byte;      { NO-LOSE WINNERS IN EACH SUITS }
  WS1_:      array[0..3] of byte;      {  1-LOSE WINNERS IN EACH SUITS }
  WS0T_:     array[0..3] of byte;      { NO-LOSE WINNERS BY RUFF IN EACH SUITS }
  W1T_:      array[0..3,0..1] of byte; {--- Assembler Notation ---}
                                       { W1T(0..1,0..3) }
                                       { W1T(J,I): 1-LOSE WINNERS BY RUFF }
                                       {           OF SUIT I.             }
                                       {           J=1: RUFF BY N OR E    }
                                       {           J=2: RUFF BY S OR W    }

  WT0_:      byte;                     { NO-LOSE TRUMP WINNERS }
  WT1_:      byte;                     {  1-LOSE TRUMP WINNERS }
  WT2_:      byte;                     {  2-LOSE TRUMP WINNERS }
  WT3_:      byte;                     {  THE REST OF THE TRUMP WINNERS }
  TRLOSE_:   byte;                     { NUMBER OF TRUMP SUIT LOSER }
  WR0_:      byte;                     { NO-LOSE TRUMP WINNERS IF NO RUFF }
  WR1_:      byte;                     {  1-LOSE TRUMP WINNERS IF NO RUFF }
  WR2_:      byte;                     {  2-LOSE TRUMP WINNERS IF NO RUFF }
  WR3_:      byte;                     {  THE REST OF THE TRUMP WINNERS }
  WENT_:     byte;                     { REMAINING ENTRY FACTOR }

  HRNT_:     byte;                     { NUMBER OF HIGH RUFF BY N }
  HRST_:     byte;                     { NUMBER OF HIGH RUFF BY S }

  WE0S1_H_, WE0S2_H_,
  WE0X1_, WE0X2_,
  TCASH_H_, FSWT_,
  WE1_H_, W2FLG_H_:     byte;

                                       { ===== SPLAY INPUT DATA ==================== }

  NT_S_:               word;           { NUMBER OF CARDS IN THE SUIT }
  NN_:                 array[0..3]     { NUMBER OF CARDS IN EACH SIDE }
                       of byte;
  RN_:                 array[0..3]     { CARDS HOLDING IN EACH SIDE }
                       of word;

  TRUMP_S_:            array[0..3]     { NUMBER OF TRUMPS IN EACH SIDE FOR RUFF }
                       of byte;
  NTRUMP_S_:           array[0..3]     { REAL NUMBER OF TRUMPS IN EACH SIDE }
                       of byte;
  ME0_:                array[0..1]     { NUMBER OF NO-LOSE ENTRY TO NORTH/SOUTH }
                       of byte;
  CLS_:                byte;           { CURRENT LEAD SIDE             }
                                       { 0=NORTH, 1=SOUTH, 7=OPPONENTS }
  TRS_:                byte;           { 0=NOT A TRUMP SUIT, 1=TRUMP SUIT }
  FINESSE_, FINESSW_:  byte;           { COUNT SWITCH OF QUICK WINNERS TAKEN BY       }
                                       { FINESS TO EAST/WEST.                          }
                                       { 1=COUNT AS FINESS QUICK WINNERS, 0=NOT COUNT }
  HRW_S_:              array[0..1]     { NUMBER OF HIGH TRUMPS FOR HIGH-RUFF (NS)}
                       of byte;
  OPPTOPTR_:           byte;           { OPPTOPTR=1 IF OPP HAS ONLY ONE TOP TRUMP }
                                       {         =0 OTHERWISE }

                                       { ===== SPLAY OUTPUT DATA =================== }

  EF1_:                byte;           { NEEDED ENTRY TO CASH W1 }
                                       { 0=NEED 1 ENTRY   TO NORTH   }
                                       { 1=NEED 2 ENTRIES TO NORTH   }
                                       { 2=NEED 1 ENTRY   TO SOUTH   }
                                       { 3=NEED 2 ENTRIES TO SOUTH   }
                                       { 7=NO ENTRY NEEDED.      }
  W0_S_:               byte;           { NO-LOSE WINNERS }
  W0T_S_:              array[0..1]     { NO-LOSE WINNERS BY NORTH/SOUTH'S RUFF }
                       of byte;
  E0_:                 array[0..1]     { USED ENTRY TO NORTH/SOUTH FOR CASH W0 }
                       of byte;
  GE0_:                array[0..1]     { GENERATED ENTRY TO NORTH/SOUTH }
                       of byte;
  GE0COM_:             byte;           { GENERATED ENTRY TO BOTH SIDE }
  EP_:                 byte;           { AVAILABILITY OF CURRENT LEAD SIDE }
                                       { 1=YES, 0=NO                       }
  GEP_:                byte;           { KEEP OF LEAD SIDE IF EP=1 }
                                       { 1=YES, 0=NO }
  W1_:                 byte;           { 1-LOSE WINNERS }
  W1T_S_:              array[0..1]     { 1-LOSE WINNERS BY NORTH/SOUTH'S RUFF }
                       of byte;
  W2_:                 byte;           { 2-LOSE WINNERS }
  LL1_:                byte;           { OPPONENT'S WINNER FOR CASH W1        }
                                       {-1=NEED TO CASH OPPONENT'S TRUMP.     }
                                       { 0=OPPONENT'S NO-LOSE WINNER OR RUFF. }
                                       { 1=            1                      }
                                       { 2=            2 OR MORE LOSE WINNER  }
                                       { 7=NO 1-LOSE WINNERS (W1=0).          }
  ET1_:                byte;           { NEEDED ENTRY TO ESTABLISH W1.        }
                                       { BIT 0-3: 0=NEED ONE ENTRY TO NORTH   }
                                       {          1=NEED TWO ENTRY TO NORTH   }
                                       {          2=NEED ONE ENTRY TO SOUTH   }
                                       {          3=NEED TWO ENTRY TO SOUTH   }
                                       {          7=NO ENTRY NEEDED.          }
                                       { BIT 4-7: WINNERS THAT CAN BE CASHED  }
                                       {          WITHOUT ENTRY               }
  WE0_S_:              byte;           { NO-LOSE WINNERS WHICH CAN NOT CASHED }
                                       { BECAUSE LACK OF ENTRY                }
  KE_:                 array[0..1]     { ENTRY KEEP SWITCH OF E0N/E0S. 0=NO, 1=KEEP }
                       of byte;
  TE_:                 array[0..1]
                       of byte;
  BL_:                 array[0..1]
                       of byte;
  FSW_:                byte;
  NHR_:                array[0..1]     { NUMBER OF HIGH-RUFF BY NORTH/SOUTH }
                       of byte;
  TOPW_, POVT_:        byte;

  EWRFSIDE_:           byte;           { RUFF SIDE NO. (2 OR 3) IF EW RUFF NS TOP WINNER }
                                       { 0 = OTHERWISE                                   }

                                       { ===== PLAY  WORK AREA ===================== }

  REMCW_:              array[0..3] of word;
  NTURNW_:             word;
  OPPREAL_:            byte;
                                       { ===== CLAIM  WORK AREA ==================== }

  NLOSE_, NSSUM_,
  EWSUM_, NTSIDE_,
  NWIN_, LFLGC_, WT_:  byte;

                                       { ===== STRAT  WORK AREA ==================== }

  FREQP_, FTOP_,
  FMAKE_, FDOWN_,
  ALPHBETA_,
  GAMMA_, PFACT1_,
  FWIN0_, FLOSE0_,
  FWINT_, FWIN_,
  FLOSE_, FFREQ_,
  WEHALF_,LEHALF_:     array[0..3,0..12] of word;
                                       {--- Assembler Notation ---}
                                       { array[0..12,0..3] }

  PLE2_:               array[0..8,0..15] of byte;
                                       {--- Assembler Notation ---}
                                       { PLE2(0..15,0..8) }

  FACTFLG_, NARROW_,
  DECLSFLG_, NAMODE_,
  LFLG_, ALLW0L0_,
  ALLW1L1_,
  CWINTW_, CWIN0W_,
  CLOSE0W_, USEINFO_,
  EQMXFWIN_, NTARGET_,
  NPLAYED_,
  EQUIVL_, EQUIVH_:      byte;

  PF1MAX_, PF2MAX_,
  BTSUM_, CXSAVE_,
  NEXMAX_, NEXEXP_:      word;

                                       { ===== HGENP  WORK AREA ==================== }
  DEALTRIAL_,
  DCLSUITW_, KQFLAG_,
  CNTSIGW_, CNTCARDW_,
  CARD10_, CARD9_,
  CARD8_, CARD7_,
  HLEADW_, HSUIT_,
  XSUIT_, XLEADW_,
  XCARDW_, HCARDW_,
  K2LEADW_, K2CARDW_,
  L2LEADW_, L2CARDW_,
  ZEROTWOW_, AKCOUNT_,
  ACOUNT_, KQCOUNT_, AQTCOUNT_,
  QJCOUNT_, JTCOUNT_, AKTCOUNT_,
  JCOUNT_, HIGHERC_,
  DUMMYW_, PLSIDE_,
  MHSUIT_, OPPDECLS_,
  MHSIDEW_, MHCARDW_,
  DECLLEN_,
  DRPSUIT_, DRPSIDEW_,
  DRPCARD1W_,DRPCARD2W_,
  APPLYQS_, CNTLOOP_,
  SCN2_, SCN3_:        byte;

  PNACE_:              array[0..3] of byte;
  NACEPLY_:            array[0..3] of byte;
  TKINGPLY_:           array[0..3] of byte;
  DIFFHCP_:            array[0..3] of byte;

  DFACT_, LOOPP_,
  SCN_:                word;

                                       { ===== CMP2  WORK AREA ===================== }

  BLKA_, BLKB_,
  PTDECLS_, EQFLAG_, TRAFTCASH_,
  SBLKA_, SBLKB_,
  DHIGHA_, DHIGHB_,
  PSAFIN_, PSBFIN_,
  TRBOTH_, FINJUMP_,
  GA_, GB_, DFF0_,
  PTSIDE_, PTSIDE1ST_,
  TSHORT0_, TSHORT3_,
  ELIMIN_A_, ELIMIN_B_,
  TOPWIN_, ANOTHERF_,
  TOPWIN_A_, TOPWIN_B_,
  VOID_A_, VOID_B_,
  RUFFN_A_, RUFFN_B_,
  TFA2_, TFB2_,
  TFA_, TFB_, ENOUGHTOP_,
  ENOUGHTRP_, DEEPFIN_,
  HIGH1ST_, ALLHIGH_,
  AKSPLIT_, HCOVER_,
  TOPTRUMP_, DUCKFLG_:     byte;
  HCMASK_,
  CMPTRP1_, CMPTRP2_,
  HANDA_, HANDB_:          word;

                                       { ===== NEXTTR  WORK AREA =================== }

  SAVE_:   array[0..8,0..255] of byte; {--- Assembler Notation ---}
                                       { SAVE(0..255,0..8) }
                                       { SAVE[I,J]: DATA SAVE AREA        }
                                       {            FOR J-TH DEPTH SEARCH }

  SUIT2A_, RNK2A_,
  SUIT2B_, RNK2B_,
  SUIT1A_, RNK1A_,
  SUIT1B_, RNK1B_:     array[0..3] of byte;

  PLEF_:               array[0..7] of byte;     { PLE TABLE WORK}

  WIN1X_, WINT1X_,
  LOSE1X_, LOSET1X_,
  WIN2X_, WINT2X_,
  LOSE2X_, LOSET2X_,
  WIN3X_, WINT3X_,
  LOSE3X_, LOSET3X_,
  WIN4X_, WINT4X_,
  LOSE4X_, LOSET4X_,
  WIN5X_, WINT5X_,
  LOSE5X_, LOSET5X_,
  PATREP_, TFLGF_,
  SBLKF_:              byte;
  SIDE4TH_:            word;

                                       { ===== TPOST  WORK AREA ==================== }

  PRNKW_:              array[0..3] of byte;
  ESTFLG_, NTURNLOS_,
  OPPMAX_,
  OPPMIN_, OPPSUM_,
  OPPSUMORG_:          byte;

                                       { ===== WLTABL  WORK AREA =================== }

  K1_, K2_, K3_, K4_,
  K5_, K6_, K7_, K8_:  longword;

                                       { ===== EXA  WORK AREA ====================== }

  TRUMP_A_:            array[0..3] of byte;

                                       { ===== EXB  WORK AREA ====================== }

  TRUMPE_B_, TRUMPW_B_,
  NSTMAX_B_, EWTMAX_B_,
  TCSAVE_B_, LOSET1_,
  LOSET2_, TRLOSEA_:   byte;

  MUSTHRUF_, LOWRUF_:  array[0..3] of byte;

                                       { ===== EXC  WORK AREA ====================== }

  TRUMPN_C_, TRUMPS_C_,
  TRUMPE_C_, TRUMPW_C_,
  NSTMAX_C_, EWTMAX_C_,
  RUFFE_, RUFFW_,
  TCSAVE_C_, WR1SAVE_,
  TRLOSEB_:            byte;

  WL_TEMP_:            array[0..7] of byte;

                                       { ===== EXPECT  WORK AREA =================== }

  W0REST_, L0REST_,
  L13_, WST13_, WL13_,
  WINT0_, LOSET0_, LOSER1_,
  W0B_, L0B_,
  W11_E_, W12_E_,
  LST11_E_, LST12_E_,
  LL11_E_, LL12_E_,
  L11_, L12_,
  WST11_, WST12_,
  WL11_, WL12_,
  W0A_, L0A_,
  WE0S1_E_, WE0S2_E_,
  WE0X1_E_, WE0X2_E_,
  WIN1_, WIN2_,
  LOSE1_, LOSE2_,
  LE0S1_, LE0S2_,
  LE0X1_, LE0X2_,
  WELF_, LELF_,
  LEST_, TPWIN_,
  TRKSAVE_, FSWTW_,
  FSWTL_, WE1_E_,
  LE1_, ATTKDECL_,
  ATTKSIDE_, CASHTRP_,
  W2FLG_, L2FLG_,
  TPRATT_, TPRDEF_,
  TPLATT_, TPLDEF_,
  TPMXATT_, TPMXATT2_,
  TPMXDEF_:             byte;
  EXALPHA_:             word;
  LS0_:                 array[0..3] of byte;

                                       { ===== DCARD  WORK AREA ==================== }

  SSIDEM_:   byte;                     { DISCARDED SIDE.  0=N OR E, 1=S OR W }
  NSUITM_:   byte;                     { NUMBER OF DISCARD }
  NWINM_:    byte;                     { NUMBER OF WINNER }
  LOSEM_:    byte;
  LOSEDM_:   byte;
  LOSED_:    byte;                     { NUMBER OF LOSERS BEFOR DISCARD }
  RUFFD_:    byte;                     { NUMBER OF RUFF }
  DW0_:      byte;                     { NUMBER OF DISCARD BEFOR RUFF }
  NSMIND_:   byte;
  W0ADJ_:    byte;
  TESTFLAG_: word;
  WS0_D_:      array[0..3] of byte;    { NO-LOSE WINNERS IN EACH SUITS }

                                       { ===== HPLAY  WORK AREA ==================== }

  CLSR_:     byte;                     { CURRENT LEAD SIDE AVAILABILITY }
                                       { FOR ESTABLISH 1-LOSE WINNERS   }
                                       { 0=NORTH'S LEAD IS AVAILABLE    }
                                       { 1=SOUTH'S LEAD IS AVAILABLE    }
                                       { 7=LEAD SIDE IS NOT AVAILABLE   }
  IBLK_:     array[0..1] of longword;
  INDEX_:    array[0..3] of longword;  { INDEX POINTER TO SPLAY OUTPUT PARAMETER   }
                                       { TABLE. DECENDING ORDER OF THE VALUE OF W0 }
  WSINDEX_:  longword;                 { INDEX POINTER TO WSUIT }
  DSINDEX_:  longword;                 { INDEX POINTER TO DSUIT }
  TSINDEX_:  longword;                 { INDEX POINTER TO TSUIT }
  ESTINDEX_: longword;                 { INDEX POINTER TO ESTABLISH SUIT }
  SPOUT_:    array[0..3,0..29] of byte;{--- Assembler Notation ---}
                                       { SPOUT(0..29,0..3) }
  E0NADJST_: array[0..3] of byte;
  E0SADJST_: array[0..3] of byte;

  BLOCK_:    array[0..1] of byte;
  GE0T_:     array[0..1] of byte;
  W0TORG_:   array[0..1] of byte;
  MAXRUF_:   array[0..1] of byte;

  ITER_, E0NT_, E0ST_,
  KENT_, KEST_,
  GE0COMT_, EPT_, GEPT_,
  CHECK_, CHK_,
  TENT_, TEST_,
  AFTERRUF_, TOPWT_,
  HRN_, HRS_,
  E0NTSUIT_, E0STSUIT_,
  FINESS_, WR1NOENT_,
  POVT1N_, POVT1S_,
  ENT1N_, ENT1S_,
  GN_, GS_, GC_,
  TRCASH_, MINW0_,
  POVT2N_, POVT2S_,
  SUITI_, TRENTN_, TRENTS_,
  HRWN_H_, HRWS_H_,
  RUFFBYE_, RUFFBYW_,
  W1TNTOT_, W1TSTOT_,
  LEAD_ORG_ :              byte;

  DLTRANK_:                word;

                                       { ===== SPLAY, etc.  WORK AREA ============== }

  BUFWLTAB1_:          array[0..65535,0..47]  { WLTABLE results buffer area 1 (3MB) }
                       of byte;
  BUFWLTAB2_:          array[0..65535,0..47]  { WLTABLE results buffer area 2 (3MB) }
                       of byte;
  BUFHPTAB1_:          array[0..65535,0..127]  { HPLAY results buffer area 1 (8MB) }
                       of byte;
  BUFHPTAB2_:          array[0..65535,0..127]  { HPLAY results buffer area 2 (8MB) }
                       of byte;
  BUFFAREA1_:          array[0..65535,0..63]  { SPLAY results buffer area 1 (4MB) }
                       of byte;
  BUFFAREA2_:          array[0..65535,0..63]  { SPLAY results buffer area 2 (4MB) }
                       of byte;

  BUFWPOINT_:          longword;
  BUFHPOINT_:          longword;
  BUFPOINT_:           longword;

  BUF7AREA1_:          array[0..65535,0..63] {  7TH trick results buffer area 1 (4MB) }
                       of byte;
  BUF6AREA1_:          array[0..65535,0..63] {  8TH trick results buffer area 1 (4MB) }
                       of byte;
  BUF5AREA1_:          array[0..65535,0..63] {  9TH trick results buffer area 1 (4MB) }
                       of byte;
  BUF4AREA1_:          array[0..65535,0..63] { 10TH trick results buffer area 1 (4MB) }
                       of byte;
  BUF3AREA1_:          array[0..65535,0..63] { 11TH trick results buffer area 1 (4MB) }
                       of byte;
  BUF2AREA1_:          array[0..65535,0..63] { 12TH trick results buffer area 1 (4MB) }
                       of byte;

  BUF7AREA2_:          array[0..65535,0..63] {  7TH trick results buffer area 2 (4MB) }
                       of byte;
  BUF6AREA2_:          array[0..65535,0..63] {  8TH trick results buffer area 2 (4MB) }
                       of byte;
  BUF5AREA2_:          array[0..65535,0..63] {  9TH trick results buffer area 2 (4MB) }
                       of byte;
  BUF4AREA2_:          array[0..65535,0..63] { 10TH trick results buffer area 2 (4MB) }
                       of byte;
  BUF3AREA2_:          array[0..65535,0..63] { 11TH trick results buffer area 2 (4MB) }
                       of byte;
  BUF2AREA2_:          array[0..65535,0..63] { 12TH trick results buffer area 2 (4MB) }
                       of byte;

  SPLAY_HIT1_, SPLAY_HIT2_, SPLAY_NOHIT_,
  HPLAY_HIT1_, HPLAY_HIT2_, HPLAY_NOHIT_,
  WLTAB_HIT1_, WLTAB_HIT2_, WLTAB_NOHIT_,
  BUF7_HIT1_, BUF7_HIT2_, BUF7_NOHIT_,
  BUF6_HIT1_, BUF6_HIT2_, BUF6_NOHIT_,
  BUF5_HIT1_, BUF5_HIT2_, BUF5_NOHIT_,
  BUF4_HIT1_, BUF4_HIT2_, BUF4_NOHIT_,
  BUF3_HIT1_, BUF3_HIT2_, BUF3_NOHIT_,
  BUF2_HIT1_, BUF2_HIT2_, BUF2_NOHIT_,
  BUF7POINT_,
  BUF6POINT_,
  BUF5POINT_,
  BUF4POINT_,
  BUF3POINT_,
  BUF2POINT_:          longword;

  MASKW_, CASHFLAG_:   word;

  NSMAX_, NSMIN_,
  EWMAX_, EWMIN_:      byte;
  LONG_, SHORT_:       byte;           { LONG/SHORT SIDE.  0=NORTH, 1=SOUTH }
  NTRICK_:             byte;           { NUMBER OF TRICKS TO BE CASHED }
  CBLOCKF_:            byte;           { COMPLETE BLOCKING FLAG, 0=NO, 1=BLOCKING }
  BLOCKF_:             byte;           { WINNER BLOCKING FLAG, 0=NO, 1=BLOCKING }
  BLK2ND_:             byte;           { 2ND WINNER OMPLETE BLOCKING FLAG, 0=NO, 1=BLOCKING }
  EWRUFF_:             byte;           { NUMBER OF TRICKS UNTIL EW CAN RUFF }
  PICKUP_:             byte;           { 2ND LOSER PICKUP FLAG }
  W0BOTH_:             byte;
  W1FLAG_:             byte;

  NTW_:                array[0..2]     { 0=NUMBER OF 1ST WINNER CARD }
                       of byte;        { 1=NUMBER OF 2ND WINNER CARD }
                                       { 2=NUMBER OF 3RD WINNER CARD }
  NTL_:                array[0..2]     { 0=NUMBER OF 1ST LOSER  CARD }
                       of byte;        { 1=NUMBER OF 2ND LOSER  CARD }
                                       { 2=NUMBER OF 3RD LOSER  CARD }

  NTWP_:               array[0..3]     { 0=POINTER TO 1ST WINNER CARD (=0) }
                       of byte;        { 1=POINTER TO 2ND WINNER CARD }
                                       { 2=POINTER TO 3RD WINNER CARD }
                                       { 3=WORK AREA }
  NTLP_:               array[0..3]     { 0=POINTER TO 1ST LOSER  CARD (=0) }
                       of byte;        { 1=POINTER TO 2ND LOSER  CARD }
                                       { 2=POINTER TO 3RD LOSER  CARD }
                                       { 3=WORK AREA }
  NTWMASK_:            array[0..2]     { 0=MASK BIT OF 1ST WINNER CARD }
                       of word;        { 1=MASK BIT OF 2ND WINNER CARD }
                                       { 2=MASK BIT OF 3RD WINNER CARD }
  NTLMASK_:            array[0..2]     { 0=MASK BIT OF 1ST LOSER  CARD }
                       of word;        { 1=MASK BIT OF 2ND LOSER  CARD }
                                       { 2=MASK BIT OF 3RD LOSER  CARD }

  NTW1OLD_, NCASH_, NNL1SIDE_,
  SCASH_, NSMIN0_, EWMAX0_,
  HRUFF_, JMPI1_, ENTRYI1_,
  EV_, STEAL_, NTL1OLD_,
  PICKUPET_, RUFFSIDE_,
  FEFLAG_, DROPFLG_:   byte;


{========== Multi Thread Related Variables ===================================}

  ThreadFinished:   array[1..16] of Boolean; { Turn to True when each thread }
                                             { calucuration has finished.    }

  R1SEED_THR:   array[1..16] of word;        { RANDOM NUMBER FOR EACH THREAD }
  R2SEED_THR:   array[1..16] of word;

  NSAMPLE_THR:  array[1..16] of word;        { SAMPLE NUMBER FOR EACH THREAD }

  BTSUM_THR:                   array[1..16] of word;
  ALLW0L0_THR, ALLW1L1_THR:    array[1..16] of byte;

  BFKSIDE_THR:                 array[0..3,1..16] of byte; 
                                             { KEY CARD SIDE INITIAL VALUE }

  FREQP_THR, FFREQ_THR,
  FWIN_THR,  FLOSE_THR,
  FTOP_THR,
  FMAKE_THR, FDOWN_THR,
  GAMMA_THR, FWINT_THR, 
  FWIN0_THR, FLOSE0_THR:       array[0..3,0..12,1..16] of word;

{========== 1st and 2nd Simulation Try Related Variables                       }
{           to Avoid Double Dummy Trap (Finesse)         ======================}

FINRETRY_:     byte;  { 0=First Try, 1=Second try }
FINSUIT_:      byte;  { Finesse retry suit. }
FINTYPE_:      byte;  { Finesse retry type. 0=Non finesse, 1=Finesse }
R1SEED_SAVE_:  word;  { RANDOM NUMBER SAVE AREA FOR 2ND SIMULATION TRY }
R2SEED_SAVE_:  word;

FFINE_:        array[0..3,0..12] of word;  { Freq of 3rd hand winning finess play }
FFTOT_:        array[0..3,0..12] of word;  { Freq of winning play }
FFINE_THR:     array[0..3,0..12,1..16] of word;
FFTOT_THR:     array[0..3,0..12,1..16] of word;

const

{ RELATIVE ADDRESS OF SPOUT TABLE }
  C_W0_       =$0;
  C_W0TN_     =$1;
  C_W0TS_     =$2;
  C_E0N_      =$3;
  C_E0S_      =$4;
  C_GE0N_     =$5;
  C_GE0S_     =$6;
  C_GE0COM_   =$7;
  C_EP_       =$8;
  C_GEP_      =$9;
  C_W1_       =$A;
  C_W1TN_     =$B;
  C_W1TS_     =$C;
  C_W2_       =$D;
  C_LL1_      =$E;
  C_ET1_      =$F;
  C_WE0_      =$10;
  C_KEN_      =$11;
  C_KES_      =$12;
  C_TEN_      =$13;
  C_TES_      =$14;
  C_CLS_      =$15;
  C_REN_      =$16;
  C_RES_      =$17;
  C_EF1_      =$18;
  C_NHR_      =$19;
  C_TOPW_     =$1A;
  C_GE0NOLD_  =$1B;
  C_GE0SOLD_  =$1C;
  C_GE0COMOLD_=$1D;

  C_SPLEN_  =$1E;     { LENGTH OF SPLAY OUTPUT PARAMETERS.}


{ RELATIVE ADDRESS OF PLE-TABLE. }
  C_WIN_    =0;
  C_WIN0_   =1;
  C_WINT_   =2;
  C_WINE_   =3;
  C_LOSE_   =4;
  C_LOSE0_  =5;
  C_LOSET_  =6;
  C_LOSEE_  =7;
  C_BLK_    =8;
  C_TFLG_   =9;
  C_WLFLG_  =10;
  C_LEAD_   =11;
  C_PS_     =12;
  C_PR_     =13;
  C_TRUFF_  =14;
  C_SBLK_   =15;

implementation
end.
