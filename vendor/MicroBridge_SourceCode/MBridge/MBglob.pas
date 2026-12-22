unit MBglob;

interface

uses
  Windows, SysUtils, Messages, Classes, Graphics, Controls,
  Forms, Dialogs, Menus, StdCtrls, ExtCtrls, Buttons, ScktComp, PipeObjs;

type
  char1       = string;
  char3       = string;
  char4       = string;
  char5       = string;
  char255     = string;
  BidCardType = string[3];
  ContractType= string[4];
  HandType    = array[0..3,0..3] of string[14];      {handtype[side,suit]}
  handBintype = array[0..3,0..3] of word;        {handBintype[side,suit]}
  int32       = array[1..32] of integer;

  pscoretype   = record
                  rcnt:      char4;
                  rdecls:    integer;
                  rmd:       integer;
                  rpts:      integer;
                  rmpts:     integer;
                  rtie:      integer;
                 end;

  totaltype    = record
                  board:     integer;
                  cmp:       longint;
                  cave:      longint;
                  ctop:      longint;
                  tmp:       longint;
                  tave:      longint;
                  rank:      integer;
                 end;

  menutype = record
               title:   string;
               fname:   string;
               flag:    char1;
             end;

  BidTableType = array[0..40959] of byte;  {2048x20}

  BidTableTypePtr = ^BidTableType;

var

 {****************************************************************************
       (1)  Variable for Visual Component
  ****************************************************************************}

  ScreenSize, ScreenSizeReal,
  ScreenSizeMax:       integer;   {0=640x480, 1=800x600, 2=1024x768, 3=1280x1024}

  FixedPitchFontName,
  StatusLineFontName,
  StartLabelFontName,
  StandardFontName:     string;
  FixedPitchFontStyle,
  StatusLineFontStyle,
  StartLabelFontStyle,
  StandardFontStyle:    TFontStyles;
  FixedPitchFontHeight,
  StatusLineFontHeight,
  StartLabelFontHeight,
  StandardFontHeight:   integer;


 {***** Pointer to Bid Buttons *****}

  BidBtnPtr:		array[0..4, 1..7] of ^TBitBtn;
  PassBtnPtr,
  GuideBtnPtr,
  XBtnPtr, XXBtnPtr,
  NetAltBtnPtr,
  NetStopBtnPtr:        ^TBitBtn;
			{
			  BidBtnPtr[i,j] : Pointer to Bid Button
			    i : suit no.   0=Club, 1=Diamond, 2=Heart, 3=Spade
                                           4=Notrump
			    j : Level
                          PassBtnPtr : Pass
                          XBtnPtr    : X
                          XXBtnPtr   : XX
			}

 {***** Bidding Sequence *****}

  BidSeqPtr:             array[0..14,0..3] of ^TImage;
                              {0..14: 14th are overflow buffer}

  BidImageListPtr:	^TImageList;
                        { Index  0=1C,  1=1D,  2=1H,  3=1S,  4=1NT
                                 5=2C,  6=2D,  7=2H,  8=2S,  9=2NT,
                                 .....
                                30=7C, 31=7D, 32=7H, 33=2S, 34=2NT,
                                35=Pass, 36=Dbl, 37=Redbl }

 {***** Center Components *****}

  CenterPanelPtr:        ^TPanel;

  SideLabelPtr:          array[0..3] of ^TLabel; {Index [0..3] is position No.}
  BiddingPtr:            array[0..3] of ^TImage; {Index [0..3] is position No.}
  BidPanelPtr:           array[0..3] of ^TPanel; {Index [0..3] is position No.}
  AltBtnPtr:             array[0..3] of ^TBitBtn;{Index [0..3] is position No.}
  AltBtnType:            array[0..3] of integer; {0=Alert, 1=Stop,
                                                  Index [0..3] is position No.}

  PlayCardPtr:           array[0..3] of ^TImage; {Index [0..3] is position No.}
  PlayCardRankPtr:       array[0..3] of ^TImage; {Index [0..3] is position No.}
  PlayerTypePtr:         array[0..3] of ^TImage; {Index [0..3] is position No.}
  NetCirclePtr:          array[0..3] of ^TImage;

  DealerSidePtr:         ^TShape;
  DealerSideTop:         array[0..3] of integer; {Index [0..3] is position No.}
  DealerSideLeft:        array[0..3] of integer; {Index [0..3] is position No.}

  DummyShapePtr:         ^TShape;
  DummyLabelPtr:         ^TLabel;
  DummySideTop:          array[0..3] of integer; {Index [0..3] is position No.}
  DummySideLeft:         array[0..3] of integer; {Index [0..3] is position No.}

  AltImagePtr,
  StopImagePtr,
  ComputerTypePtr,
  YouTypePtr,
  NetPersonTypePtr,
  NetWaitTypePtr,
  NetComputerTypePtr,
  NetPlayerTypePtr,
  HostImagePtr,
  GuestImagePtr:         ^TImage;

 {***** Card Bitmap Data *****}

  CardImageListVPtr:	^TImageList;
			{ Index  0-12: Club (0=Ace, 1=King, ... 11=3,12=2)
			        13-25: Diamond
			        26-38: Heart
			        39-51: Spade }
  CardBackBmp:          array[0..3, 0..1] of TBitmap;
			{
			  CardBackBmp[j,k] : Card Back Bitmap Data
			    j : (Bord No.) mod 4
			    k : Direction  0=Vertical, 1=Horizontal
			}

{***** Card Image Data *****}

  CardPtr:		array[0..3, 0..12] of ^TImage;
			{
			  CardPtr[i,j] : Pointer to Card Face Image Data
			    i : suit no. 0=Club, 1=Diamond, 2=Heart, 3=Spade
			    j : Rank     0=Ace, 1=King, ..., 11=3, 12=2
			}

  CardTrickPtr:		array[1..13] of ^TImage;
			{
			  CardTrickPtr[j] : Pointer to Trick Card Image Data
			    j : Trick
			}


  CardPanelPtr:		array[0..3] of ^TImage;
                        {
                          CardPadPtr[i] : Pointer to panels of card characters.
                             i : Position No.}

 {***** Selecting Card by Key Board ***}

  CardSelectMarkPtr:     ^TImage;
  CardCursorPtr:         ^TImage;

  SelectPosX:            array[1..13,0..3] of integer;
			{ SelectPosX[i,j] = X coordinate of i-th card, position j
			         position:  bottom=0, left=1, top=2, right=3   }
  SelectPosY:            array[1..13,0..3] of integer;
			{ SelectPosY[i,j] = Y coordinate of i-th card, position j }

  SelectPosSuit:         array[1..13,0..3] of integer;
			{ SelectPosSuit[i,j] = suit no. of i-th card, position j
                          0-3: suit no.,  4: No card }
  SelectPosCard:         array[1..13,0..3] of char3;
			{ SelectPosCard[i,j] = i-th card, position j  }

  LeadSuitMark,
  SelectStart,
  SelectEnd,
  SelectCurrent:         integer;

 {***** Message Panel Components *****}

  FormMainPtr:                   ^TForm;
  TimerPtr:                      ^TTimer;

  InfoPanelPtr:                  ^TPanel;
    BoardNoLabelPtr,
    VulLabelPtr,
    DealerLabelPtr,
    ContractLabelPtr,
    DeclarerLabelPtr:            ^TLabel;

  AuctionPanelPtr:               ^TPanel;
    BidScrollBoxPtr:             ^TScrollBox;

  BidBtnPanelPtr:                ^TPanel;

  PlayPanelPtr:                  ^TPanel;
    TrickNsLabelPtr,
    TrickEwLabelPtr:             ^TLabel;

  ContractPanelPtr:              ^TPanel;
    ContractImage1Ptr,
    ContractImage2Ptr:           ^TImage;

  AuctionStartBtnPtr,
  PlayStartBtnPtr,
  ContinueBtnPtr:                ^TBitBtn;

  ButtonBorderPtr:               ^TShape;

  SessionStartLabelPtr:          ^TLabel;
  FreePlayLabelPtr:              ^TLabel;


  StatusBarPtr:                  ^TPanel;
     MsgPtr0,
     MsgPtr1,
     MsgPtr2,
     MsgPtr3,
     MsgPtr4:                    ^TPanel;

  OpenHandDialogPtr:             ^TOpenDialog;

 {***** Main Menu *****}

  NewSessionCmdPtr,
     PracticeCmdPtr,
     TeamMatch2CmdPtr,
       ContinuationOfTheLastSessionCmdPtr,
     NewSessLine1Ptr,
     N3TeamMatchCmdPtr,
     PairsGameCmdPtr,
     NewSessLine2Ptr,
     LoadPbnFileCmdPtr,
     NewSessLine3Ptr,
     ReviewHandRecordsCmdPtr,
     FollowHandRecordsCmdPtr,
     PlayHandRecordsCmdPtr,
     NewSessLine4Ptr,
     ExitCmdPtr,
  RecordCmdPtr,
     AboutThisSessionCmdPtr,
     SaveHandsCmdPtr,
     SaveHandRecordsCmdPtr,
     ViewHandRecordsCmdPtr,
     PrintHandsCmdPtr,
     PrintHandRecordsCmdPtr,
     PrinterSetupCmdPtr,
  ActionsCmdPtr,
     HintCmdPtr,
     UndoCmdPtr,
     ReviewAuctionCmdPtr,
     ReviewPlayCmdPtr,
     ClaimCmdPtr,
     ConcedeCmdPtr,
     StartFreePlayCmdPtr,
     EnableReclaimCmdPtr,
     RebidCmdPtr,
     ReplayCmdPtr,
     NextBoardCmdPtr,
     SelectBoardCmdPtr,
     CancelAndExposeCmdPtr,
     SetContractCmdPtr,
  ScoreCmdPtr,
     LastBoardCmdPtr,
     PrivateScoreCmdPtr,
     TravelingScoreCmdPtr,
     RankingSheetCmdPtr,
     ViewClosedRoomPlayCmdPtr,
     OriginalScoreCmdPtr,
  SystemCmdPtr,
     ConventionCardCmdPtr,
     SummaryCmdPtr,
     BiddingInformationBoxCmdPtr,
     NextBiddingRulesCmdPtr,
     BiddingSystemBrowserCmdPtr,
     HowtoChangeBiddingSystemCmdPtr,
  OptionsCmdPtr,
     PlayerModeCmdPtr,
     ChangeSeatCmdPtr,
     ShowAllHandsCmdPtr,
     LevelCmdPtr,
     BiddingAggressivenessCmdPtr,
     SignalsCmdPtr,
     ExtendedSignalsCmdPtr,
     N2TeamMatchCmdPtr,
     OthersCmdPtr,
     DebugModeCmdPtr,
     x2samplesCmdPtr,
     SearchCacheOffCmdPtr,
     SaveOptionSettingCmdPtr,
  NetworkCmdPtr,
     NetworkSettingsCmdPtr,
     SaveNetworkSettingsCmdPtr,
     ConnectCmdPtr,
     DisconnectCmdPtr,
     OpenNetworkPlayCmdPtr,
     CloseNetworkPlayCmdPtr,
     MessageBoxCmdPtr,
  HelpCmdPtr,
     ManualContentsCmdPtr,
     QuickStartCmdPtr,
     ChangingBiddingSystemCmdPtr,
     NetworkPlayCmdPtr,
     RobotCmdPtr,
     TableManagerCmdPtr,
     OtherFunctionsCmdPtr,
     TroubleshootingCmdPtr,
     AboutMicroBridgePtr:               ^TMenuItem;

     HintBtnPtr,
     UndoBtnPtr,
     ReviewAuctionBtnPtr,
     ReviewPlayBtnPtr,
     ClaimBtnPtr,
     ConcedeBtnPtr,
     StartFreePlayBtnPtr,
     RebidBtnPtr,
     ReplayBtnPtr,
     NextBoardBtnPtr,
     SelectBoardBtnPtr,
     CancelAndExposeBtnPtr:             ^TBitBtn;

 {***** Help *****}

  po:               TFarProc;
  DLLWnd:           THandle;
  HtmlHelp:         function(hwndCaller:Integer;pszFile:PChar;uCommand:Integer;
                             dwData:Integer):Integer;stdcall;
  HH_DISPLAY_TOPIC: integer=0;

  HTMLHelpFile,
  GuideHelpFile,
  GuideHtmlFile:    char255;

 {****************************************************************************
       (2)  Variable for Windows area
  ****************************************************************************}

  NsBidtblHandle,
  EwBidtblHandle:      array[0..63] of THandle;
  NsBidtblHandle_WK,
  EwBidtblHandle_WK:   THandle;

  segbidtblNS,
  segbidtblEW:         array[0..63] of BidTableTypePtr;

  segbidtblNS_WK,
  segbidtblEW_WK:      BidTableTypePtr;

 {****************************************************************************
       (3)  Variable for Original Micro Bridge
  ****************************************************************************}

 {***** Files *****}

  tfile:                      TextFile;   {work}
  wfile:                      TextFile;   {work}
  tbuff:                      char255;    {work}

  dfile:                      TextFile;   {pair matchi result file}

  ListFileName:               char255;    {List Output Filename}
  HandFileName:               char255;    {Hand Output Filename}
  HandRecordsFileName:        char255;    {Hand Records Output Filename}

  handfile,
  duplicatefile,
  ReturnFileName:             char255;
  ReturnFileFlag:             integer;

  GuideFlag:                  integer; { 0=No guide file }
                                       { 1=Help guide file }
                                       { 2=HTML guide file }
                                       { Guide file is used in Follow H.R mode }

  ExecDir:		      char255; {Exec directry}
  InstallDir:		      char255; {Parent dir of Exec directry}
  CardPath:		      char255; {InstallDir+'card\'}
  bidpath:                    char255; {InstallDir+'bidsys\'}
  SoundPath:                  char255; {InstallDir+'wave\'}
  HelpPath:                   char255; {InstallDir+'bin\'}

  nMenuFile:                  integer;
  nMenuList:                  integer;
  DilgMenuExtName:            char4;
  DilgMenuFileName:           char255;

  DirName:                    array[1..150] of string; {150=nDirMax}
  MenuFileName:               array[1..100] of string; {100=nMenuFileMax}
  MenuFileTitle:              array[1..100] of string; {100=nMenuFileMax}
  MenuList:                   array[1..99] of menutype;{99=MenuMax}
  svtitle:                    array[1..99] of string;  {99=MenuMax}

  titlebuf:                   array[1..400] of string; {400=TbufMax}

  GroupName, TournamentName:  string;
  ioresultw:                  integer;

 {***** Mode Switch *****}

  st: 			integer;  {Status:  1=Auction, 2=Play,
                                  -1=Initial status, 0=Deal completed}
  dealtype:		integer;  {0=Random dealing,  1=Load from file}

  teammatch:		integer;  {2-team match, Play H.R.: 0=Off, 1=On}
  teammatchscore:	integer;  {0=IMP, 1=Board-a-Match 1 1/2 0,
                                          2=Board-a-Match 2 1 0}
  teamfilemode:		integer;  {3-team match:  0=Off, 1=On}
  pairfilemode:		integer;  {Pair match:    0=Off, 1=On}
  pairmatchtype:	integer;  {Pair match type:  0=Pairs(Match point)
  						     1=Pairs(IMP)
    						     2=Butler Scoring}

  PBNmode:		integer;  {PBNmode: 0=Does not use PBN file
                                            1=No result       -> Practice mode
                                            2=1 result/board  -> 2-team match
                                            3=2 results/board -> 3-team match }
  reviewmode1,                    {Review H.R. mode: 0=off, 1=on}
  reviewmode2,                    {Follow H.R. mode: 0=off, 1=on}
  reviewmode3:          integer;  {Play   H.R. mode: 0=off, 1=on}
  FreeBid, FreePlay:    Boolean;  {True: Free Play mode in Follow H.R mode}

  language:             integer;  {0=English, 1=Japanese, 2=Other language}
  SymbolNo:             integer;  {0=English, 1=French, 2=German,
                                   3=Dutch,   4=Italian,5=Spanish,
                                   6=Danish,  7=Swedish }

  pmodesave,
  claimsw2,
  dummychangeflag, retract,
  retracttrk, retractturn,
  personplay, fixedmode,
  savescoresw, tboard,
  alt, ManualContract,
  nTitleLine, nHeaderPBN,
  LastBoardCmdFlag,
  ClickWaitingFlag,EndprocessFlag:	integer;

  AlreadyBrowseNS, AlreadyBrowseEW:     Boolean;


 {***** Option Switch *****}

  pmode:		integer;  {Player Mode: 0=All computer,  1=1 person,
                                                2=Network mode,
                                                3=Multi-control, 4=Begginer's mode}
  dmode:		integer;  {Hand Display Mode: 0=Normal, 1=Display all hands}

  CardFaceType:         string;   {'' or 'L'}
  CardBackType:         string;   {1,2,3,4,5,6}
  CardDisplayType:      integer;  {0=Graphics, 1=Character}
  TableTopColor:        integer;  {0=Windows Color, 1=Green, 2=Olive, 3=Teal}
  TableTopUserColor:    TColor;
  BitmapBidBtn:         integer;  {0=Character Button, 1=Bitmap Button}

  person1,                        {person1: Your side }
  t10sw, t10swSave,               {1='T'  2='10'}
  claimsw, concedesw,
  altsw,                          {0=Off, 1=Alert all, 2=Alert through 3S }
  soundsw,                        {Switch  0=Off, 1=On}
  PairsScoring,                   {0=Simple MP, 1=Percentage}
  BecomeDecls, TakeDeclsSeat,
  ShowCardBack, KeyboardPlay,
  StayBottom, DelayAfterTrick,
  DoubleDummyDefense, DoubleDummyPartner,
  PracticeStrategy,

  LeadFromAKSuitNS, LeadFromAKNtNS, LengthLeadSuitNS, LengthLeadNtNS,
  CountSignalNS, UpsideDownCountNS, UpsideDownAttitudeNS,
  LeadFromAKSuitEW, LeadFromAKNtEW, LengthLeadSuitEW, LengthLeadNtEW,
  CountSignalEW, UpsideDownCountEW, UpsideDownAttitudeEW,
  TrustHonorLead, TrustLengthLead, TrustAttitude, TrustCount,
  TrustLengthLeadNTonly, TrustSignals,

  LeadFromxxxSuitNS, LeadFromxxxNtNS,
  LeadFromxxxxSuitNS, LeadFromxxxxNtNS, Lead10SuitNS, Lead10NtNS,
  LeadFromxxxxxSuitNS, LeadFromxxxxxNtNS, ZeroTwoLeadNtNS, ZeroTwoLeadSuitNS,
  RusinowLeadNtNS, RusinowLeadSuitNS, LeadFromHxxNS, LeadFrom9xxxNS,
  LenLeadLowestSuitNS, Treat10AsSmallNS, Lead2ndIf109NS, CountSig4RoundNS,
  KfromAKvs5LevelNS, TrustNewLeadJackNS, TrustNewLeadJackEW,
  LowFromxxNS, LowFromxxEW,

  LeadFromxxxSuitEW, LeadFromxxxNtEW,
  LeadFromxxxxSuitEW, LeadFromxxxxNtEW, Lead10SuitEW, Lead10NtEW,
  LeadFromxxxxxSuitEW, LeadFromxxxxxNtEW, ZeroTwoLeadNtEW, ZeroTwoLeadSuitEW,
  RusinowLeadNtEW, RusinowLeadSuitEW, LeadFromHxxEW, LeadFrom9xxxEW,
  LenLeadLowestSuitEW, Treat10AsSmallEW, Lead2ndIf109EW, CountSig4RoundEW,
  KfromAKvs5LevelEW,

  LeadFromAKSuitNS2, LeadFromAKNtNS2, LengthLeadSuitNS2, LengthLeadNtNS2,
  CountSignalNS2, UpsideDownCountNS2, UpsideDownAttitudeNS2,
  LeadFromAKSuitEW2, LeadFromAKNtEW2, LengthLeadSuitEW2, LengthLeadNtEW2,
  CountSignalEW2, UpsideDownCountEW2, UpsideDownAttitudeEW2,
  TrustHonorLead2, TrustLengthLead2, TrustAttitude2, TrustCount2,

  LeadFromxxxSuitNS2, LeadFromxxxNtNS2,
  LeadFromxxxxSuitNS2, LeadFromxxxxNtNS2, LeadFrom9xxxNS2,
  LeadFromxxxxxSuitNS2, LeadFromxxxxxNtNS2, ZeroTwoLeadNtNS2, ZeroTwoLeadSuitNS2,
  LeadFromxxxSuitEW2, LeadFromxxxNtEW2,
  LeadFromxxxxSuitEW2, LeadFromxxxxNtEW2, LeadFrom9xxxEW2,
  LeadFromxxxxxSuitEW2, LeadFromxxxxxNtEW2, ZeroTwoLeadNtEW2, ZeroTwoLeadSuitEW2,

  plevel, blevelns, blevelew,
  LightPenaltyDouble,
  SpecifyOpeningLead, ShowActionButtons,
  dupscoresw:               integer;

  MCTrialNumber:       integer;
  ThreadNumberSetting: integer; { -1=Auto                                   }
                                { 0=No thread (old style)                   }
                                { 1=One thread. Only for debugging purpose. }
                                { 2,4,6,8,(12),(16)=Multi thread computing. }
  ThreadNumber:        integer; { 0=No thread (old style)                   }
                                { 1=One thread. Only for debugging purpose. }
                                { 2,4,6,8,(12),(16)=Multi thread computing. }


  CL_options,               {Closed Room Options. Use default if CL_options=0}
  CL_plevel,
  CL_blevelns, CL_blevelew,
  CL_ThreadNumberSetting,
  CL_ThreadNumber:            integer;

 {***** Player *****}

  decls,
  dummy, cside, pside:        integer;

  player:                     array[0..3] of integer;
  cplayer:                    array[0..3] of integer;  {Disconnected Player List}
  playersave:                 array[0..3] of integer;
                              {player[i]: Player type of side i.
                               0=Computer,
                               1=Person,
                               2=Net player (Person on other node),
                               3=Net player (Computer on the host node}

 {***** Deal parameters *****}

  ndeal, ndealCnd,
  n32BoardsBlock,
  limitd,
  rseed1, rseed2,
  vulnerableside,
  dealer_side:		integer;

  rseed:		longint;

  rseedchar:            string;
  rseedauto:            Boolean;

 {***** Auction & Play *****}

  dealno, vul, dealer,
  trkno, turn, LastPos,
  SelectedBoard,
  LastDealNo:     		  integer;
  hand, handsave, handold:        HandType;
  cntrct:			  ContractType;
  bid, pcard:			  BidCardType;
  LastCall:			  char3;

  bidsavew:         array[0..14,0..3] of string; {Hand record of current board}
                         {0..14: 14th are overflow buffer}
  bidsave:          array[0..14,0..3,1..32] of string;
                         {0..14: 14th are overflow buffer}
  AltMesSavew:      array[0..1,1..16] of string; {Alert message record of current board}
  AltMesSave:       array[0..1,1..16,1..32] of string;
  AltMesSaveNow:    integer;
  AltMesSaveNo:     array[1..32] of integer;
  playsavew:        array[0..12,0..4] of string; {Hand record of current board}
  playsave:         array[0..12,0..4,1..32] of string;

  AddressNS, AddressEW:           array[0..100000] of word;  {100000=BidSeqMax}
  SegmentNS, SegmentEW,
  EotNS, EotEW:                   array[0..100000] of byte;  {100000=BidSeqMax}

  altmesNS, altmesEW:             array[0..3,0..275] of string;
                                  {0..AltNoMax(255) = Alert No. of Bidding Table }
                                  {AltNoMax+1..275  = Alert No. of Non Bidding Table }

  bidsysNS:         string;
  bidsysEW:         string;
  bidsysNS24:       string;   {2nd/4th position system. **** Tournament only ****}
  bidsysEW24:       string;   {2nd/4th position system. **** Tournament only ****}
                              {Assume 2nd/4th alert message equals 1st/3rd alert message.}

  CL_bidsysNS:      string;   {Closed Room}
  CL_bidsysEW:      string;   {Closed Room}

  TitleNS:          string;
  TitleEW:          string;

  BWtypeNS,
  BWtypeEW:         integer; { 0=Simple Blackwood throughout }
                             { 1=Roman Key Card Blackwood If there is an agreed trump suit. }
                             {   Simple Blackwood if there has been no agreement. }
                             { 2=Roman Key Card Blackwood throughout }

  RKCBtypeNS,
  RKCBtypeEW:       integer; { 0=0314 TYPE }
                             { 1=1430 TYPE }

  StopAutoSetting:  array[0..3] of integer;
                    {StopAutoSetting[side]
                      =0: Computer updates bidding information automatically
                      =1: Computer does not update automatically. Usually 0}

  handw:                          array[0..3] of string;
  altmes:                         array[0..3,0..3] of string;
                                 {altmes[0..3,i]: alert message of position i}
  nbidtbl, 
  nbidtblNS,   nbidtblEW,
  nbidtblNS24, nbidtblEW24,
  nxtsgn:	          integer;

  nbid, trkwin, nswin, ewwin,
  BlockClaim, win0, lose0,
  wside, currentbidtbl, eot,
  opside, opsidesave,
  nextbid, nbidp,
  nextplay, compclmflg, clmflg:               integer;

 {***** Score *****}

  BoardNo, BoardNoBase,
  markboard,
  spts, sbyold, smdold,
  sptsold, PlayedMark,
  sbyoldc, smdoldc, sptsoldc,
  sby, svul, smd, simpscore:      int32;

  pscore:                         array[1..100] of pscoretype; {100=nScoreMax}
  totalpoint:                     array[1..800] of longint;    {800=nPairMax}
  scnt, scntold, scntoldc:        array[1..32]  of char4;

  ViewDealNo, PairYourScore,
  YourRankX, YourRankY, npair,
  TopScoreMP, BottomScoreMP,
  ntable, nscor:                  integer;

  IMPscoreFactor:                 real;
  dup:                            totaltype;

 {***** Timing *****}

  BidTiming, PlayTiming,
  NetTiming, NetDelay,
  IODelay:                        integer;

 {***** Network *****}

  NetPlayerType:    integer;   {NetPlayerType: 0=Host
                                               1=Guest }
  NetDir:           char255;   {Network Directory Name
                                               Use when Type=0 }
  NetConnected:     Boolean;   {True =Connected as Guest
                                False=Not Connected}
  NetPlayOpened:    Boolean;   {True =Net Opened. This Node is Host
                                False=Net Closed}
  NetYourSide:      integer;   {NetYourSide: 0=North, 1=South, 2=East, 3=West
                                South is host node, Others are caller node }
  HostPlayerSide:   integer;
  NetConnectedPlayer:  array[0..3] of integer;
                               {NetConnectedPlayer[i]:
                                0= side i is not connected
                                1= side i is connected
                                Only available on Host node }

  NetFile:         TextFile;   {Work file for LAN Play}
  NetTimerPtr:     ^TTimer;    {Timer for Network Play}

  AppProcessMessages: Boolean; {True=Application.ProcessMessages is called}

 {***** One Hand Play *****}

  OneHandPlay,                 {OneHandPlay=0: No One Hand Play                     }
                               {            1: Server is One Hand Manager           }
                               {            2: Server is Table Manager              }
                               {            3: Bridge Robot                         }
                               {               Calling sequence: MBxx.exe  PipeName }
  SocketPortNo,
  SocketLog,
  SocketLogOpen,
  SocketMonitor,
  WaitingDummyHand: integer;   {WaitingDummyHand=0: Bid or opening lead}
                               {                =1: Waiting dummy's hand}
                               {                =2: After receiving dummy's hand}

  OneHandReplay:    integer;   {=0: Normal One Hand Play}
                               {=1: Replay until restart point}
  ServerIPAddress:  string;
  SocketMesBuf:     char255;
  BoardInfoBuf:     char255;

  ClientSocket1Ptr,                  { Socket1: One Hand Manager }
  ClientSocket2Ptr: ^TClientSocket;  { Socket2: Table Manager    }

  TMTimerPtr:       ^TTimer;   { Timer for Table Manager Play }
  TMTiming:         integer;
  TMAlertString:    string;

  BidWaitForViewingTM:  integer; { 0=No dummy wait. }
                                 { 1=Insert 0.5sec at the end of each bid.}
                                 { 2=Insert 1.0sec  }
  PlayWaitForViewingTM: integer; { 0=No dummy wait. }
                                 { 1=Insert 0.5sec at the end of each trick.}
                                 { 2=Insert 1.0sec  }
  TMAlertIgnored:   integer;     { 0=Send and Detect "Alert."}
                                 { 1=Ignore "Alert.", ie. Do not send and detect "Alert." }
  OlympusProject:   integer;     { 0=Do not send "Alert.xxx" and "Infos.xxx" }
                                 { 1=Send and Detect "Alert.xxx" and "Infos.xxx" }
  HideAllHands:     integer;     { 0=Normal hand display mode    }
                                 { 1=Hide all hands (robot mode) }
  BidInfoSimpleDialog:  integer; { Type of Bidding Information Manual Input Dialog }
                                 { 0=Normal dialog }
                                 { 1=Simple dialog (bid stage and human player only) }

  SockStringBuff:   array [1..10] of string ;
  nSockstringBuff:  integer;

  TMProgramName:    string;
  TMProtocolVersion:integer;

  CardStatus:	    array[0..3, 0..12] of integer;
                               {CardStatus[suit,card]:                   }
                               {    0,1,2,3=Already Played by N,S,E,or W }
                               {    4=Belong to my hand                  }
                               {    5=Belong to dummy's hand             }
                               {    9=Position unknown                   }

  RobotMode:        integer;   { 0=Standard mode                            }
                               { 1=Robot mode                               }
                               {   Calling sequence: MBxx.exe PipeName      }
                               { 2=Robot mode ( Manual start mode )         }
                               {   PipeName is given by MB.ini file         }
                               {   Default PipeName is '\\.\pipe\TestServer'}

  Pipe:             TPipeClient;
  BrokenPipe,
  PipeInitialState: Boolean;
  PipeName:         string;  { Named pipe name, used when RobotMode=1 or 2 }

  PipeTimerPtr:     ^TTimer;   { Timer for e-biridge Robot Play }
  PipeTiming:       integer;

  PipeLog,
  PipeLogOpen:      integer;

  PipeVulString,
  PipeDealerString,
  PipeHandString:   string;

 {***** Others *****}

  err, cmerr,
  pairmatcherror:      	      integer;
  errMessage:                 string;
  cm:                         string;
  ShowAnimError,
  DialogCancel,
  DealCancel,
  Dialog1OK, Dialog2OK:       Boolean;

  UntilNextAuthentic,
  SeatNo, FormHelpType,
  ShowOpeningInfo,
  ShowClosedInfo,
  ShowClosedYesNo,
  Pbn2ndResultFlag,
  PbnOver32Flag,
  ScoreTableTagFlag,
  DilgCnd1Type:              integer;

  Mes:                        PChar; {Error Message}
  zError, zInfo,
  zConf, zWarn:               PChar; {Message Title}

  CroomProcessInfo:           TProcessInformation;
                                       {Process information of Crosed Room application}
  CroomStat:                  Word;    {Status of Crosed Room application
                                        =<32 : Application has finished.}

  CacheOffMenu:               integer; {1=Show Search Cache Off menu, 0=Off}
  DebugMenu:                  integer; {1=Show debug menu, 0=Off}
  x2samplesMenu:              integer; {1=Show x2samples menu, 0=Off}
  DebugMode:                  integer; {1=Show debug info, 0=Off}
  BidInfoManualSetting:       integer; {1=Show Setting Button, 0=Off}
  ExtendedSignals:            integer; {1=Show ExtendedSignals Menu, 0=Off}
  EnableReclaim:              integer; {1=Show EnableReclaim Menu, 0=Off}

  CardSelectMark:             integer; {0=Circle, 1=Rectangle}
  AutomaticRecording:         integer; {1=Write Hand Record Automatically,
                                          Filename='Lastsess.rec', 0=Off}
  RegardNSasComputer,
  RegardEWasComputer:         integer; {1=Regard NS or EW as a Computer, i.e.
                                          apply bidding conditions as a computer
                                          player even if the bids are entered
                                          manually.}
  NetworkPlayerMode:  integer; {Valid when One Hand play.
                                -1=All Micro Bridge mode.
                                   All four players are Micro Bridge and trust
                                   partner's and opponents' bidding completely.
                                 0=Team match mode. (default)
                                   Micro Bridge assumes his partner is also Micro
                                   Bridge and opponents are human or other robots.
                                   Micro Bridge does not fully trust opponents' bidding.
                                 1=Individual Match mode.
                                   Partner is assumed to be human or other robots.
                                   Micro Bridge does not fully trust other three players' bidding.}

  TrustOppSuitBids:           integer; {0=Trust opponents' suit length until }
                                       {   opener's rebid.                   }
                                       {1=Trust opponents' suit length until }
                                       {  rebid.                             }
  MonotoneColor:              integer; {1=Fill background with Windows color}

  ThinkContinuously:          integer; {1=Think without processing Windows messages. }
                                       {  This causes the menu bar to turn white for }
                                       {  a while when switching to another window   }
                                       {  on Windows XP. To set the program Win2000- }
                                       {  compatible solves this problem.            }
                                       {0=Invoke Application.ProcessMessages during  }
                                       {  thinking. Window switching becomes smooth. }

  qsuitmn, qsuitmx,
  psuitmn, psuitmx:           array[0..3,0..3,1..32] of byte;
  qhcpmn, qhcpmx,
  phcpmn, phcpmx,
  ptpmn, ptpmx, bnace,
  nkeycrd1, nkeycrd2:         array[0..3,1..32] of byte;


  BidInfoSave:                array[0..10,1..40,1..32] of string;

  ndealtw:    integer;                         { Buffer area to save hand }
  vultw:      array[1..32] of byte;            { Buffer area to save hand }
  dealertw:   array[1..32] of byte;            { Buffer area to save hand }
  handtw:     array[1..32,0..3,0..3] of word;  { Buffer area to save hand }


 {***** Message *****}

  z43:  string;
  z44:  string;
  z45:  string;

  z100: string;
  z101: string;
  z102: string;
  z103: string;

  z110: string;
  z111: string;
  z112: string;

  z120: string;
  z130: string;
  z131: string;

  z378: string;
  z379: string;
  z382: string;
  z384: string;

  v2:   string;
  v3:   string;
  v4:   string;
  v6:   string;
  v7:   string;
  v8:   string;

  v10a, v10b, v10c: string;
  v11a, v11b, v11c: string;

  v30,  v30a, v30b, v30c, v30d, v30e, v30f, v30g,
  v30h, v30i, v30p, v30q, v30r, v30s,
  v31,  v31a, v31b, v31c, v31d, v31e, v31f, v31g,
  v32,  v32a, v32b, v32c, v32d, v32e, v32f, v32g,
  v32h, v32i, v32j, v32k, v32m, v32n,
  v33,  v33a, v33b, v33c, v33d, v33e, v33f, v33g,
  v34,  v34a, v34b, v34c, v34d, v34e, v34f,
  v35,  v35a, v35b, v35c, v35d, v35e, v35f, v35g,
  v35h, v35i, v35j,
  v36,  v36a, v36b, v36c, v36d, v36e, v36f, v36g,
  v37,  v37a, v37b, v37c, v37e, v37g,
  v38,  v38a, v38b, v38c, v38d,
  v38e, v38f, v38g, v38i, v38j:        string;

  v45a, v45b, v45c, v45d, v45e, v45f,
  v45g, v45h, v45i, v45j, v45k, v45m:  string;

  v50:  string;

  v120: string;
  v121: string;
  v122: string;

  v144: string;
  v145: string;
  v146a:string;
  v146b:string;
  v147a:string;
  v147b:string;
  v147c:string;

  v153: string;
  v154: string;
  v155: string;
  v156: string;
  v157: string;

  v153a:string;
  v154a:string;
  v155a:string;
  v156a:string;
  v157a:string;

  v162: string;
  v163: string;
  v164: string;
  v165: string;
  v166: string;
  v167: string;

  v170: string;
  v171: string;
  v180: string;
  v181: string;

  v200: string;
  v201: string;
  v202: string;
  v203: string;
  v210: string;

  v240: string;
  v241: string;
  v250: string;
  v252: string;

  v262: string;
  v262a:string;
  v264: string;
  v265: string;
  v268: string;
  v269: string;
  v270: string;
  v271: string;

  v280: string;
  v282: string;

  v311: string;
  v320: string;
  v321: string;
  v322: string;
  v323: string;
  v324: string;
  v325: string;
  v330: string;
  v331: string;
  v355: string;
  v356: string;
  v357: string;
  v360: string;
  v361: string;
  v362: string;
  v363: string;
  v363a:string;
  v365: string;
  v365a:string;

  v387: string;
  v388: string;
  v398: string;
  v398a:string;
  v400: string;

  v454: string;
  v456: string;
  v458: string;
  v460: string;
  v462: string;
  v464: string;
  v466: string;
  v470: string;
  v472: string;
  v520: string;

  v532: string;
  v533: string;
  v540: string;
  v541: string;
  v542: string;
  v543: string;
  v544: string;
  v545: string;
  v546: string;
  v547: string;
  v548: string;
  v549: string;

  v700: string;
  v701: string;
  v702: string;
  v700a:string;
  v701a:string;
  v702a:string;
  v703: string;
  v705: string;
  v706: string;
  v707: string;
  v710: string;
  v711: string;
  v712: string;
  v715: string;
  v716: string;
  v717: string;
  v720: string;
  v721: string;
  v723: string;
  v725: string;
  v726: string;
  v730: string;
  v731: string;
  v732: string;

  v799: string;
  v800: string;
  v801: string;
  v802: string;
  v803: string;
  v804: string;
  v805: string;
  v806: string;
  v807: string;
  v808: string;
  v809: string;
  v810: string;
  v811: string;
  v812: string;
  v813: string;
  v814: string;

  v900: string;
  v901: string;
  v902: string;
  v905: string;
  v906: string;
  v907: string;
  v908: string;
  v909: string;
  v910: string;
  v911: string;
  v912: string;

const
  PGname:                     string='Micro Bridge';

  version:                    string  = '14.00';  { ==> Need to change AUTOPLAY too. }

{ ***** LocalizationCode Dependent Characters ******************************** }

  LocalizationCode:           integer = 0;  { 0=English/Japanese Version }
                                            { 2=French Version           }

  modechar:                   array[0..8] of string =
                              ( '2-Team Match ', '3-Team Match ',
                                'Pairs        ', 'Pairs (IMPs) ',
                                'Pairs(Butler)', 'Practice     ',
                                'Review H.R.  ', 'Follow H.R.  ',
                                'Play H.R.    ');

  modechar2:                   array[0..8] of string =
                              ( '2-Team Match         ', '3-Team Match         ',
                                'Pairs (Match-Point)  ', 'Pairs (IMPs)         ',
                                'Pairs (Butler)       ', 'Practice             ',
                                'Review Hand Records  ', 'Follow Hand Records  ',
                                'Play Hand Records    ');

  DummyChar:                   string='Dummy';
  Root:                        string='1st Hand Opening';
  LenRoot:                     integer=16;   { Used in Bidding System Browser }

(*
  LocalizationCode:           integer = 2;  { 0=English/Japanese Version }
                                            { 2=French Version           }

  modechar:                   array[0..8] of string =
                              ( 'Duplicate    ', '3 équipes    ',
                                'Paires       ', 'Paires (IMPs)',
                                'Paires:Butler', 'Entraû‹ement ',
                                'Revoir Enregi', 'Suivre Enregi',
                                'Jouer Enregis');

  modechar2:                   array[0..8] of string =
                              ( 'Duplicate            ', 'Match 3 équipes      ',
                                'Paires               ', 'Paires (IMPs)        ',
                                'Paires (Butler)      ', 'Entraû‹ement         ',
                                'Revoir Enregistrées  ', 'Suivre Enregistrées  ',
                                'Jouer Enregistrées   ');

  DummyChar:                   string='Mort';
  Root:                        string='Ouverture en premier'; { 1st Hand Opening'; }
  LenRoot:                     integer=20;   { Used in Bidding System Browser }
*)

{ ***** End of LocalizationCode Dependent Characters ************************* }

  nDirMax:		      integer = 150;   {Max size of DirName array}
  nMenuFileMax:		      integer = 100;   {Max size of MenuFileName
                                                and MenuFileTitle array}
  MenuMax:                    integer = 99;    {Max size of MenuList
                                                and svtitle}
  TbufMax:                    integer = 400;   {size of titlebuf }
  nPairMax:                   integer = 800;   {Max number of pairs }
  nScoreMax:                  integer = 100;   {Max number os traveling score }
  BidSeqMax:                  integer = 100000;{Max number of Bidding Sequence}
                                               {4 or 5 times larger than      }
                                               {Bidding System Manager        }
  AltNoMax:                   integer = 255;   {Max alert No. of Bidding Table}

  Section1:             string='Options';  {Section Name in MB.INI}
  Section2:             string='Network';  {Section Name in MB.INI}
  Section3:             string='Signals';  {Section Name in MB.INI}

  ActionButtonsWidth:   integer=134;   { Width of right side Action Buttons }

  OppHandLayout:        integer=0;     { How to show opponents hand.           }
                                       { 0=Horizontal 4-line, 1=Vertical Line  }
                                       { This is an option of MB8 and MB9, but }
                                       { not available in MB10 or later.       }
                                       { Need horizontal card face bitmap if =1}

  drvletter:            array[1..26] of string
                        = ( 'A:','B:','C:','D:','E:','F:','G:','H:','I:','J:',
                            'K:','L:','M:','N:','O:','P:','Q:','R:','S:','T:',
                            'U:','V:','W:','X:','Y:','Z:' );

  PassChar:             string = 'P  ';
  XChar:                string = 'X  ';
  XXChar:               string = 'XX ';
  BidChar:		array[0..4, 1..7] of string =
			( ('1C ','2C ','3C ','4C ','5C ','6C ','7C '),
			  ('1D ','2D ','3D ','4D ','5D ','6D ','7D '),
			  ('1H ','2H ','3H ','4H ','5H ','6H ','7H '),
			  ('1S ','2S ','3S ','4S ','5S ','6S ','7S '),
			  ('1N ','2N ','3N ','4N ','5N ','6N ','7N ') );

  CardChar:		array[0..3, 0..13] of string =
			( ('CA ','CK ','CQ ','CJ ','C10','C9 ','C8 ',
			   'C7 ','C6 ','C5 ','C4 ','C3 ','C2 ','CT '),
			  ('DA ','DK ','DQ ','DJ ','D10','D9 ','D8 ',
			   'D7 ','D6 ','D5 ','D4 ','D3 ','D2 ','DT '),
			  ('HA ','HK ','HQ ','HJ ','H10','H9 ','H8 ',
			   'H7 ','H6 ','H5 ','H4 ','H3 ','H2 ','HT '),
			  ('SA ','SK ','SQ ','SJ ','S10','S9 ','S8 ',
			   'S7 ','S6 ','S5 ','S4 ','S3 ','S2 ','ST ') );

  SuitChar:   array[0..3] of string =
              ( 'Club', 'Diamond',  'Heart', 'Spade' );

  RankChar:		array[0..12] of char =
			('A','K','Q','J','T','9','8','7','6','5','4','3','2');

  schr:                 array[0..3] of char = ( 'N', 'S', 'E', 'W' );

  nextside:             array[0..3] of integer = ( 2, 3, 1, 0 );

  dpos:			array[0..3,0..3] of integer =
			( ( 0, 2, 1, 3 ), ( 2, 0, 3, 1 ),
			  ( 3, 1, 0, 2 ), ( 1, 3, 2, 0 ) );

			{ dpos[i,j] = position no.
			              bottom=0, left=1, top=2, right=3
			          i = side of bottom position.
			          j = side no.  0=N, 1=S, 2=E, 3=W }

  bidmes4:                    array[0..3] of string =
                              ( 'NF', 'F ',  'FG', 'MP' );

  blevelnschar:               array[1..4] of char =
                              ( 'A',  'B',  'C',  'D'  );
  blevelewchar:               array[1..4] of string =
                              ( 'A-', 'B-', 'C-', 'D-' );
  doubledummychar:            array[0..1,0..1] of char =
                              (( ' ', 'p'), ('c', 'd'));
  fixmodechar:                array[0..1] of string =
                              ( '    ', 'Fix ' );

  imps:                       array[0..24] of integer =
                              ( 20,  50,  90, 130, 170, 220, 270, 320, 370,
                               430, 500, 600, 750, 900,1100,1300,1500,1750,
                              2000,2250,2500,3000,3500,4000,32000 );

  dblvl:                      array[1..4,0..6] of integer =
                              ( ( 21,19,17,14,11, 9, 8 ),
                                ( 20,18,16,13,10, 8, 7 ),
                                ( 20,18,16,13,10, 8, 7 ),
                                ( 19,17,15,12, 9, 7, 6 ) );

  levtbl1:                    array[1..4,0..7] of integer =
                              ( ( 0,18,20,23,25,28,32,36 ),
                                ( 0,18,20,23,25,28,32,36 ),
                                ( 0,18,20,23,25,28,32,36 ),
                                ( 0,18,20,23,25,28,32,36 ) );

  levtbl2:                    array[1..4,0..7] of integer =
                              ( ( 0,20,23,25,33,33,33,37 ),
                                ( 0,20,23,25,33,33,33,37 ),
                                ( 0,20,23,25,33,33,33,37 ),
                                ( 0,20,23,25,33,33,33,37 ) );

{ ***** Regional Characters ********************************************* }

  SymExtension: array[0..9] of string =
                ('',    '_fr', '_ge', '_du', '_it',
                 '_sp', '_dk', '_se', '***', '***');

  SymCard:      array[0..9,0..4] of string[1] =
                (( 'A', 'K', 'Q', 'J', 'T'),     { English }
                 ( 'A', 'R', 'D', 'V', 'X'),     { French  }
                 ( 'A', 'K', 'D', 'B', 'Z'),     { German  }
                 ( 'A', 'H', 'V', 'B', 'T'),     { Dutch   }
                 ( 'A', 'K', 'Q', 'J', 'D'),     { Italian }
                 ( 'A', 'K', 'Q', 'J', 'D'),     { Spanish }
                 ( 'E', 'K', 'D', 'B', 'T'),     { Danish  }
                 ( 'E', 'K', 'D', 'J', 'T'),     { Swedish }
                 ( 'A', 'K', 'Q', 'J', 'T'),     { Reserved}
                 ( 'A', 'K', 'Q', 'J', 'T'));    { Reserved}

  SymSuit:      array[0..9,0..4] of string =
                (( 'C ', 'D ', 'H ', 'S ', 'N '),   { English }
                 ( 'T ', 'K ', 'C ', 'P ', 'SA'),   { French  }
                 ( 'T ', 'K ', 'C ', 'P ', 'SA'),   { German  }
                 ( 'K ', 'R ', 'H ', 'S ', 'SA'),   { Dutch   }
                 ( 'F ', 'Q ', 'C ', 'P ', 'SA'),   { Italian }
                 ( 'T ', 'D ', 'C ', 'P ', 'ST'),   { Spanish }
                 ( 'K ', 'R ', 'H ', 'S ', 'ut'),   { Danish  }
                 ( 'K ', 'R ', 'H ', 'S ', 'NT'),   { Swedish }
                 ( 'C ', 'D ', 'H ', 'S ', 'N '),   { Reserved}
                 ( 'C ', 'D ', 'H ', 'S ', 'N '));  { Reserved}

 QualityCode: array[1..32] of byte
              =( $30,  $31,  $32,  $33,  $34,  $35,  $36,  $1A,
                       $39,  $3A,  $3B,  $3C,  $3D,  $3E,
                       $0C,  $0D,  $0E,  $0F,
                 $1A,  $16,  $19,  $15,  $26,  $25,  $29,
                 $10,  $14,  $11,        $04,  $05,  $01,  $00 );

 SymSuitQuality: array[0..9,1..32] of string
              =(('     ','  Qx ','  Kx ',' QJx ',' KQT ',' AQJ ',' AKQx','  A  ',
                         '  Qx%','  Kx%',' QJx%',' KQT%',' AQJ%',' AKQ%',
                         '  Qx>','  Kx>',' QJx>',' KQT>',
                 '  A  ','  AK ','  AQ ','  AKQ','  K  ','  KQ ','  Q  ',
                 '  A--','  AK-','  A-Q',        '  -K-','  -KQ','  --Q','  ---' ),
                ('     ','  Dx ','  Rx ',' DVx ',' RDX ',' ADV ',' ARDx','  A  ',
                         '  Dx%','  Rx%',' DVx%',' RDX%',' ADV%',' ARD%',
                         '  Dx>','  Rx>',' DVx>',' RDX>',
                 '  A  ','  AR ','  AD ','  ARD','  R  ','  RD ','  D  ',
                 '  A--','  AR-','  A-D',        '  -R-','  -RD','  --D','  ---' ),
                ('     ','  Dx ','  Kx ',' DBx ',' KDZ ',' ADB ',' AKDx','  A  ',
                         '  Dx%','  Kx%',' DBx%',' KDZ%',' ADB%',' AKD%',
                         '  Dx>','  Kx>',' DBx>',' KDZ>',
                 '  A  ','  AK ','  AD ','  AKD','  K  ','  KD ','  D  ',
                 '  A--','  AK-','  A-D',        '  -K-','  -KD','  --D','  ---' ),
                ('     ','  Vx ','  Hx ',' VBx ',' HVT ',' AVB ',' AHVx','  A  ',
                         '  Vx%','  Hx%',' VBx%',' HVT%',' AVB%',' AHV%',
                         '  Vx>','  Hx>',' VBx>',' HVT>',
                 '  A  ','  AH ','  AV ','  AHV','  H  ','  HV ','  V  ',
                 '  A--','  AH-','  A-V',        '  -H-','  -HV','  --V','  ---' ),
                ('     ','  Qx ','  Kx ',' QJx ',' KQD ',' AQJ ',' AKQx','  A  ',
                         '  Qx%','  Kx%',' QJx%',' KQD%',' AQJ%',' AKQ%',
                         '  Qx>','  Kx>',' QJx>',' KQD>',
                 '  A  ','  AK ','  AQ ','  AKQ','  K  ','  KQ ','  Q  ',
                 '  A--','  AK-','  A-Q',        '  -K-','  -KQ','  --Q','  ---' ),
                ('     ','  Qx ','  Kx ',' QJx ',' KQD ',' AQJ ',' AKQx','  A  ',
                         '  Qx%','  Kx%',' QJx%',' KQD%',' AQJ%',' AKQ%',
                         '  Qx>','  Kx>',' QJx>',' KQD>',
                 '  A  ','  AK ','  AQ ','  AKQ','  K  ','  KQ ','  Q  ',
                 '  A--','  AK-','  A-Q',        '  -K-','  -KQ','  --Q','  ---' ),
                ('     ','  Dx ','  Kx ',' DBx ',' KDT ',' EDB ',' EKDx','  E  ',
                         '  Dx%','  Kx%',' DBx%',' KDT%',' EDB%',' EKD%',
                         '  Dx>','  Kx>',' DBx>',' KDT>',
                 '  E  ','  EK ','  ED ','  EKD','  K  ','  KD ','  D  ',
                 '  E--','  EK-','  E-D',        '  -K-','  -KD','  --D','  ---' ),
                ('     ','  Dx ','  Kx ',' DJx ',' KDT ',' EDJ ',' EKDx','  E  ',
                         '  Dx%','  Kx%',' DJx%',' KDT%',' EDJ%',' EKD%',
                         '  Dx>','  Kx>',' DJx>',' KDT>',
                 '  E  ','  EK ','  ED ','  EKD','  K  ','  KD ','  D  ',
                 '  E--','  EK-','  E-D',        '  -K-','  -KD','  --D','  ---' ),
                ('     ','  Qx ','  Kx ',' QJx ',' KQT ',' AQJ ',' AKQx','  A  ',
                         '  Qx%','  Kx%',' QJx%',' KQT%',' AQJ%',' AKQ%',
                         '  Qx>','  Kx>',' QJx>',' KQT>',
                 '  A  ','  AK ','  AQ ','  AKQ','  K  ','  KQ ','  Q  ',
                 '  A--','  AK-','  A-Q',        '  -K-','  -KQ','  --Q','  ---' ),
                ('     ','  Qx ','  Kx ',' QJx ',' KQT ',' AQJ ',' AKQx','  A  ',
                         '  Qx%','  Kx%',' QJx%',' KQT%',' AQJ%',' AKQ%',
                         '  Qx>','  Kx>',' QJx>',' KQT>',
                 '  A  ','  AK ','  AQ ','  AKQ','  K  ','  KQ ','  Q  ',
                 '  A--','  AK-','  A-Q',        '  -K-','  -KQ','  --Q','  ---' ));

  SymBidmes2:  array[0..9,0..2,0..3] of char
               =((('C', 'D', 'H', 'S'),('L', 'I', 'E', 'P'),('c', 'd', 'h', 's')),
                 (('T', 'K', 'C', 'P'),('L', 'I', 'E', 'P'),('t', 'k', 'c', 'p')),
                 (('T', 'K', 'C', 'P'),('L', 'I', 'E', 'P'),('t', 'k', 'c', 'p')),
                 (('K', 'R', 'H', 'S'),('L', 'I', 'E', 'P'),('k', 'r', 'h', 's')),
                 (('F', 'Q', 'C', 'P'),('L', 'I', 'E', 'P'),('f', 'q', 'c', 'p')),
                 (('T', 'D', 'C', 'P'),('L', 'I', 'E', 'P'),('t', 'd', 'c', 'p')),
                 (('K', 'R', 'H', 'S'),('L', 'I', 'E', 'P'),('k', 'r', 'h', 's')),
                 (('K', 'R', 'H', 'S'),('L', 'I', 'E', 'P'),('k', 'r', 'h', 's')),
                 (('C', 'D', 'H', 'S'),('L', 'I', 'E', 'P'),('c', 'd', 'h', 's')),
                 (('C', 'D', 'H', 'S'),('L', 'I', 'E', 'P'),('c', 'd', 'h', 's')));

  SymPass:       array[0..9] of string =
                 ('Pass ', 'Passe', 'Passe', 'Pas  ', 'Passo',
                  'Paso ', 'pas  ', 'Pass ', '*****', '*****');

  SymDouble:     array[0..9] of string =
                 ('Double',   'Contre',   'Kontra', 'Dbl',   'Contro',
                  'Doblo',    'Dbl',      'Dbl',    '*****', '*****');

  SymRedouble:   array[0..9] of string =
                 ('Redouble', 'Surcontre','Rekntr.','Rdbl', 'SurContr',
                  'Redoblo',  'Rdbl',     'Rdbl',   '*****','*****');

  SymSidechr:    array[0..9,0..3] of string =
                 (('North', 'South',         'East ',      'West '),
                  ('Nord ', 'Sud  ',         'Est  ',      'Ouest'),
                  ('Nord ', 'S'+#$00FC+'d  ','Ost  ',      'West '),
                  ('Noord', 'Zuid ',         'Oost ',      'West '),
                  ('Nord ', 'Sud  ',         'Est  ',      'Ovest'),
                  ('Norte', 'Sur  ',         'Este ',      'Oeste'),
                  ('Nord ', 'Syd  ',         #$00D8+'st  ','Vest '),
                  ('Nord ', 'Syd  ',         #$00D6+'st  ','V'+#$00E4+'st '),
                  ('**   ', '**   ',         '**   ',      '**   '),
                  ('**   ', '**   ',         '**   ',      '**   '));

  SymSide:       array[0..9,0..3] of char =
                 (( 'N', 'S', 'E',   'W' ),
                  ( 'N', 'S', 'E',   'O' ),
                  ( 'N', 'S', 'O',   'W' ),
                  ( 'N', 'Z', 'O',   'W' ),
                  ( 'N', 'S', 'E',   'O' ),
                  ( 'N', 'S', 'E',   'O' ),
                  ( 'N', 'S', #$00D8,'V' ),
                  ( 'N', 'S', #$00D6,'V' ),
                  ( '*', '*', '*',   '*' ),
                  ( '*', '*', '*',   '*' ));

  SymNS:         array[0..9] of string =
                  ('NS', 'NS', 'NS', 'NZ', 'NS',
                   'NS', 'NS', 'NS', '**', '**');

  SymEW:         array[0..9] of string =
                  ('EW', 'EO',       'OW',      'OW', 'EO',
                   'EO', #$00D8+'V', #$00D6+'V','**', '**');

  SymVulchr:     array[0..9,0..3] of string =
(('Neither vul    ','NS vul         ',         'EW vul         ',         'Both vul       '), { English }
 ('Vuln: Personne ','Vuln: Nord-Sud ',         'Vuln: Est-Ouest',         'Vuln: Tous     '), { French  }
 ('Vul: Keiner    ','Vul: Nord-S'+#$00FC+'d  ','Vul: Ost-West  ',         'Vul: Alle      '), { German  }
 ('Vul: Niemand   ','Vul: Noord-Zuid',         'Vul: Oost-West ',         'Vul: Allen     '), { Dutch   }
 ('Vul: Nessuno   ','Vul: Nord-Sud  ',         'Vul: Est-Ovest ',         'Vul: Tutti     '), { Italian }
 ('Vul: Nadie     ','Vul: Norte-Sur ',         'Vul: Este-Oeste',         'Vul: Todos     '), { Spanish }
 ('Vul: Ingen     ','Vul: Nord-Syd  ',         'Vul: '+#$00D8+'st-Vest  ','Vul: Alle      '), { Danish  }
 ('Vul: Ingen     ','Vul: Nord-Syd  ','Vul: '+#$00D6+'st-V'+#$00E4+'st  ','Vul: Alla      '), { Swedish }
 ('**             ','**             ',         '**             ',         '**             '), { Finnish }
 ('**             ','**             ',         '**             ',         '**             '));{ Reserved}

  SymVchr:       array[0..9,0..3] of string =
                 (( 'None ', 'N-S  ', 'E-W  ',      'Both ' ),
                  ( 'Pers ', 'N-S  ', 'E-O  ',      'Tous ' ),
                  ( 'Kein ', 'N-S  ', 'O-W  ',      'Alle ' ),
                  ( 'Niem ', 'N-Z  ', 'O-W  ',      'Allen' ),
                  ( 'Ness ', 'N-S  ', 'E-O  ',      'Tutti' ),
                  ( 'Nadie', 'N-S  ', 'E-O  ',      'Todos' ),
                  ( 'Ingen', 'N-S  ', #$00D8+'-V  ','Alle ' ),
                  ( 'Ingen', 'N-S  ', #$00D6+'-V  ','Alla ' ),
                  ( '*****', '*****', '*****',      '*****' ),
                  ( '*****', '*****', '*****',      '*****' ));


{ ***** Play Level Parameters *******************************************

     Level 1=1.0GHz              Level 6=4.0GHz   8-Core
     Level 2=2.0GHz              Level 7=4.0GHz   8-Core
     Level 3=2.0GHz   4-Core     Level 8=5.0GHz   8-Core
     Level 4=2.0GHz   4-Core     Level 9=6.0GHz+ 16-Core
     Level 5=3.0GHz   4-Core     Level X=6.0GHz+ 16-Core

     ----- Level 9 is used for Tournament             }

{ ***** Upper limit of samples for play is about 780 ***** }

  depthtbl:                   array[1..8,0..25] of integer =
                              (( $101, $101,   $202, $202,   $303, $303,
  {1: Depth 2,       Last 7}     $404, $404,   $505, $505,   $606, $606,
                                 $707, $707,   $202, $202,   $202, $202,
                                 $202, $202,   $202, $202,   $202, $202,
                                 $202, $202 ),
                               ( $101, $101,   $202, $202,   $303, $303,
  {2: Depth 3(OP=2), Last 7}     $404, $404,   $505, $505,   $606, $606,
                                 $707, $707,   $303, $303,   $303, $303,
                                 $303, $303,   $303, $303,   $303, $303,
                                 $302, $303 ),
                               ( $101, $101,   $202, $202,   $303, $303,
  {3: Depth 3(OP=2), Last 8}     $404, $404,   $505, $505,   $606, $606,
                                 $707, $707,   $808, $808,   $303, $303,
                                 $303, $303,   $303, $303,   $303, $303,
                                 $302, $303 ),
                               ( $101, $101,   $202, $202,   $303, $303,
  {4: Depth 4(OP=3), Last 8}     $404, $404,   $505, $505,   $606, $606,
                                 $707, $707,   $808, $808,   $404, $404,
                                 $404, $404,   $404, $404,   $404, $404,
                                 $403, $404 ),
                               ( $101, $101,   $202, $202,   $303, $303,
  {5: Depth 4(OP=3), Last 9}     $404, $404,   $505, $505,   $606, $606,
                                 $707, $707,   $808, $808,   $909, $909,
                                 $404, $404,   $404, $404,   $404, $404,
                                 $403, $404 ),
                               ( $101, $101,   $202, $202,   $303, $303,
  {6: Depth 5(OP=4), Last 9}     $404, $404,   $505, $505,   $606, $606,
                                 $707, $707,   $808, $808,   $909, $909,
                                 $505, $505,   $505, $505,   $505, $505,
                                 $504, $505 ),
                               ( $101, $101,   $202, $202,   $303, $303,
  {7: Depth 5(OP=4), Last 10}    $404, $404,   $505, $505,   $606, $606,
                                 $707, $707,   $808, $808,   $909, $909,
                                 $A0A, $A0A,   $505, $505,   $505, $505,
                                 $504, $505 ),
                               ( $101, $101,   $202, $202,   $303, $303,
  {8: Depth 6(OP=4), Last 10}    $404, $404,   $505, $505,   $606, $606,
                                 $707, $707,   $808, $808,   $909, $909,
                                 $A0A, $A0A,   $606, $606,   $606, $606,
                                 $604, $606 )
                              );

  limitb:                     array[0..10] of integer =
                              ( 600, 164, 213, 300, 368, 425,
                                     521, 600, 600, 600, 600 );

  nsampleb:                   array[0..10] of integer =
                              ( 400, 260, 335, 200, 245, 283,
                                     346, 400, 400, 400, 400 );

  biddepth:                   array[0..10] of integer =
                              (   2,   1,   1,   2,   2,   2,
                                       2,   2,   2,   2,   2 );

  limitp:                     array[0..10] of integer =
                              ( 600, 164, 213, 300, 368, 425,
                                     521, 600, 600, 600, 600 );

  depthtypeNDeclarer:         array[0..10] of integer =
                              (   7,   1,   2,   2,   3,   4,
                                       4,   5,   6,   6,   8 );

  depthtypeNDefense:          array[0..10] of integer =
                              (   7,   1,   2,   2,   3,   4,
                                       4,   5,   6,   6,   8 );

  depthtypeTDeclarer:         array[0..10] of integer =
                              (   7,   1,   1,   2,   3,   3,
                                       4,   5,   5,   6,   7 );

  depthtypeTDefense:          array[0..10] of integer =
                              (   7,   1,   1,   2,   3,   3,
                                       4,   5,   5,   6,   7);

  lastdepthDeclarer:          array[0..10] of integer =
                              (  10,   7,   7,   7,   8,   8,
                                       8,   9,   9,   9,  10 );

  lastdepthDefense:           array[0..10] of integer =
                              (  10,   7,   7,   7,   8,   8,
                                       8,   9,   9,   9,  10 );
{ Opening Lead Sample Number = 144n }
  Nsamplep:                  array[0..10] of integer =
                              (   1, 432, 432, 432, 432, 432,
                                432, 432, 432, 432, 432 );

  Nsample1:                  array[0..10] of integer =
                              (   1,   0,   0,   0,   0,   0,
                                       0,   0,   0,   0,   0 );

  Nsample2:                  array[0..10] of integer =
                              (   1, 144,   0,   0,   0,   0,
                                       0,   0,   0,   0,   0 );

  Nsample3:                  array[0..10] of integer =
                              (   1,   0, 144, 144, 144,   0,
                                       0,   0,   0,   0,   0 );

  Nsample4:                  array[0..10] of integer =
                              (   1,   0,   0,   0,   0, 144,
                                     144, 144,   0,   0,   0 );

  Nsample5:                  array[0..10] of integer =
                              (   1,   0,   0,   0,   0,   0,
                                       0,   0, 144, 144,   0 );

  Nsample6:                  array[0..10] of integer =
                              (   1,   0,   0,   0,   0,   0,
                                       0,   0,   0,   0, 144 );

{ Opening Lead Sample Number = 144n }
  Tsamplep:                  array[0..10] of integer =
                              (   1, 432, 432, 432, 432, 432,
                                     432, 432, 432, 432, 432 );

  Tsample1:                  array[0..10] of integer =
                              (   1,   0,   0,   0,   0,   0,
                                       0,   0,   0,   0,   0 );

  Tsample2:                  array[0..10] of integer =
                              (   1, 144, 144,   0,   0,   0,
                                       0,   0,   0,   0,   0 );

  Tsample3:                  array[0..10] of integer =
                              (   1,   0,   0, 144, 144, 144,
                                       0,   0,   0,   0,   0 );

  Tsample4:                  array[0..10] of integer =
                              (   1,   0,   0,   0,   0,   0,
                                     144, 144, 144,   0,   0 );

  Tsample5:                  array[0..10] of integer =
                              (   1,   0,   0,   0,   0,   0,
                                       0,   0,   0, 144, 144 );

  Tsample6:                  array[0..10] of integer =
                              (   1,   0,   0,   0,   0,   0,
                                       0,   0,   0,   0,   0 );

  DynamicSearchDepth4:       array[0..10] of integer =
                              (   0,   0,   0,   0,   0,   0,
                                       0,   0,   0,   0,   0 );

  sampleL:                   array[0..10] of integer =
                              (   1, 144, 144, 144, 144, 144,
                                     144, 144, 144, 144, 144 );

  Tmexpect:                  array[0..10] of longword =
                              (   1, 1000000,1000000, 3000000, 4000000, 5000000,
                                    12000000,14000000,16000000,20000000,24000000 );

  Nmexpect:                  array[0..10] of longword =
                              (   1, 1000000, 3000000, 4000000, 5000000,12000000,
                                    14000000,16000000,26000000,28000000,30000000 );

  mbranch:                   array[0..10] of longword =
                              (   1, 3000000, 4000000, 5000000,10000000,12000000,
                                    14000000,24000000,26000000,28000000,60000000 );

{***** Constants for One Hand Play **************************************}

  PassChar_OH:          string = 'PASSES';
  XChar_OH:             string = 'DOUBLES';
  XXChar_OH:            string = 'REDOUBLES';
  BidChar_OH:		array[0..4, 1..7] of string =
			( ('BIDS 1C', 'BIDS 2C', 'BIDS 3C', 'BIDS 4C',
			   'BIDS 5C', 'BIDS 6C', 'BIDS 7C'),
			  ('BIDS 1D', 'BIDS 2D', 'BIDS 3D', 'BIDS 4D',
			   'BIDS 5D', 'BIDS 6D', 'BIDS 7D'),
			  ('BIDS 1H', 'BIDS 2H', 'BIDS 3H', 'BIDS 4H',
			   'BIDS 5H', 'BIDS 6H', 'BIDS 7H'),
			  ('BIDS 1S', 'BIDS 2S', 'BIDS 3S', 'BIDS 4S',
			   'BIDS 5S', 'BIDS 6S', 'BIDS 7S'),
			  ('BIDS 1NT','BIDS 2NT','BIDS 3NT','BIDS 4NT',
			   'BIDS 5NT','BIDS 6NT','BIDS 7NT') );

  CardChar_OH:		array[0..3, 0..12] of string =
			( ('AC','KC','QC','JC','TC','9C','8C',
			   '7C','6C','5C','4C','3C','2C'),
			  ('AD','KD','QD','JD','TD','9D','8D',
			   '7D','6D','5D','4D','3D','2D'),
			  ('AH','KH','QH','JH','TH','9H','8H',
			   '7H','6H','5H','4H','3H','2H'),
			  ('AS','KS','QS','JS','TS','9S','8S',
			   '7S','6S','5S','4S','3S','2S') );

  SideChr_OH:           array[0..4] of string =
                        ( 'NORTH', 'SOUTH', 'EAST', 'WEST', 'PLAYER' );
                        { 'PLAYER' is used by One Hand Manager }

  VulChr_OH:            array[0..3] of string =
                        ( 'NEITHER VULNERABLE', 'N/S VULNERABLE',
                          'E/W VULNERABLE',     'BOTH VULNERABLE');

  VulChr_OH2:           array[0..3] of string =
                        ( 'NONE', 'NS', 'EW', 'ALL');

  SuitChr_OH:           array[0..3] of char = ('C', 'D', 'H', 'S');


implementation

end.
