unit Unitmain;

interface

uses
  Windows, SysUtils, Messages, Classes, Graphics, Controls,
  Forms, Dialogs, Menus, ExtCtrls, StdCtrls, Buttons, Inifiles,
  MPlayer, Math, Shellapi,
  MBglob, MBdisp, MButil, MBbid, MBplay, MBscP1, MBscP2, MBscP3, MBscP4,
  MBscO1, MBscO2, MBscT1, MBscR1, MBsc, MBclos, MBoneHnd, UnitSc, UnitTscr,
  MBnewses, MBnet, MBpbn, MBinit, asmGlob, asmModul,
  UnitPmod, UnitSeat, UnitCont, UnitLevl, UnitAgrs, UnitSign, UnitESig,
  Unit2tea, UnitWav, UnitSvHn, UnitSvPr, UnitSbrd, UnitScrm, UnitAlt,
  UnitAbou, UnitSess, UnitOthr, UnitPBNI, UnitDebg, UnitNbid,
  UnitBrow, UnitConv, UnitSumm, UnitInfo, UnitNets, UnitMsg, UnitHErr,
  Unitbinf, Unitbin2, UnitCinf, UnitIPad, UnitDeal, UnitCnd1,
  UnitDcls, UnitVauc, UnitVpla, UnitOInf, ImgList, ScktComp, PipeObjs;

type
  TFormMain = class(TForm)
    StatusBar: TPanel;
    StatusBar0: TPanel;
    StatusBar1: TPanel;
    StatusBar2: TPanel;
    StatusBar4: TPanel;
    MainMenu1: TMainMenu;
    RecordCmd: TMenuItem;
    SaveHandsCmd: TMenuItem;
    ActionsCmd: TMenuItem;
    HintCmd: TMenuItem;
    UndoCmd: TMenuItem;
    ClaimCmd: TMenuItem;
    ConcedeCmd: TMenuItem;
    RebidCmd: TMenuItem;
    ReplayCmd: TMenuItem;
    NextBoardCmd: TMenuItem;
    SelectBoardCmd: TMenuItem;
    CancelAndExposeCmd: TMenuItem;
    OptionsCmd: TMenuItem;
    PlayerModeCmd: TMenuItem;
    ChangeSeatCmd: TMenuItem;
    ShowAllHandsCmd: TMenuItem;
    LevelCmd: TMenuItem;
    OthersCmd: TMenuItem;
    N7: TMenuItem;
    N8: TMenuItem;
    HelpCmd: TMenuItem;
    Image1: TImage;
    Image2: TImage;
    Image3: TImage;
    Image4: TImage;
    Image5: TImage;
    Image6: TImage;
    Image7: TImage;
    Image8: TImage;
    Image9: TImage;
    Image10: TImage;
    Image11: TImage;
    Image12: TImage;
    Image13: TImage;
    Image14: TImage;
    Image15: TImage;
    Image16: TImage;
    Image17: TImage;
    Image18: TImage;
    Image19: TImage;
    Image20: TImage;
    Image21: TImage;
    Image22: TImage;
    Image23: TImage;
    Image24: TImage;
    Image25: TImage;
    Image26: TImage;
    Image27: TImage;
    Image28: TImage;
    Image29: TImage;
    Image30: TImage;
    Image31: TImage;
    Image32: TImage;
    Image33: TImage;
    Image34: TImage;
    Image35: TImage;
    Image36: TImage;
    Image37: TImage;
    Image38: TImage;
    Image39: TImage;
    Image40: TImage;
    Image41: TImage;
    Image42: TImage;
    Image43: TImage;
    Image44: TImage;
    Image45: TImage;
    Image46: TImage;
    Image47: TImage;
    Image48: TImage;
    Image49: TImage;
    Image50: TImage;
    Image51: TImage;
    Image52: TImage;
    InfoPanel: TPanel;
    BoardNoLabel: TLabel;
    VulLabel: TLabel;
    DealerLabel: TLabel;
    ContractLabel: TLabel;
    DeclarerLabel: TLabel;
    BidBtnPanel: TPanel;
    BitBtn1: TBitBtn;
    BitBtn2: TBitBtn;
    BitBtn3: TBitBtn;
    BitBtn4: TBitBtn;
    BitBtn5: TBitBtn;
    BitBtn6: TBitBtn;
    BitBtn7: TBitBtn;
    BitBtn8: TBitBtn;
    BitBtn9: TBitBtn;
    BitBtn10: TBitBtn;
    BitBtn11: TBitBtn;
    BitBtn12: TBitBtn;
    BitBtn13: TBitBtn;
    BitBtn14: TBitBtn;
    BitBtn15: TBitBtn;
    BitBtn16: TBitBtn;
    BitBtn17: TBitBtn;
    BitBtn18: TBitBtn;
    BitBtn19: TBitBtn;
    BitBtn20: TBitBtn;
    BitBtn21: TBitBtn;
    BitBtn22: TBitBtn;
    BitBtn23: TBitBtn;
    BitBtn24: TBitBtn;
    BitBtn25: TBitBtn;
    BitBtn26: TBitBtn;
    BitBtn27: TBitBtn;
    BitBtn28: TBitBtn;
    BitBtn29: TBitBtn;
    BitBtn30: TBitBtn;
    BitBtn31: TBitBtn;
    BitBtn32: TBitBtn;
    BitBtn33: TBitBtn;
    BitBtn34: TBitBtn;
    BitBtn35: TBitBtn;
    AuctionStartBtn: TBitBtn;
    CenterPanel: TPanel;
    SideLabel2: TLabel;
    SideLabel1: TLabel;
    SideLabel3: TLabel;
    SideLabel0: TLabel;
    AuctionPanel: TPanel;
    ScrollBox1: TScrollBox;
    Image209: TImage;
    Image210: TImage;
    Label6: TLabel;
    Label7: TLabel;
    Image211: TImage;
    Image212: TImage;
    Image213: TImage;
    Image214: TImage;
    Image215: TImage;
    Image216: TImage;
    Image217: TImage;
    Image218: TImage;
    Image219: TImage;
    Image220: TImage;
    Image221: TImage;
    Image222: TImage;
    Image223: TImage;
    Image224: TImage;
    Image225: TImage;
    Image226: TImage;
    Image227: TImage;
    Image228: TImage;
    Image229: TImage;
    Image230: TImage;
    Image231: TImage;
    Image232: TImage;
    Image233: TImage;
    Image234: TImage;
    Image235: TImage;
    Image236: TImage;
    Image237: TImage;
    Image238: TImage;
    Image239: TImage;
    Image240: TImage;
    Image241: TImage;
    Image242: TImage;
    Image243: TImage;
    Image244: TImage;
    Image245: TImage;
    Image246: TImage;
    Image247: TImage;
    Image248: TImage;
    Image249: TImage;
    Image250: TImage;
    Image251: TImage;
    Image252: TImage;
    Image253: TImage;
    Image254: TImage;
    Image255: TImage;
    Image256: TImage;
    Image257: TImage;
    Image258: TImage;
    Image259: TImage;
    Image260: TImage;
    Image261: TImage;
    Image262: TImage;
    Image263: TImage;
    Image264: TImage;
    Image265: TImage;
    Image266: TImage;
    Image267: TImage;
    Image268: TImage;
    ContractPanel: TPanel;
    ContractImage1: TImage;
    ContractImage2: TImage;
    BidPanel0: TPanel;
    BidPanel1: TPanel;
    BidPanel2: TPanel;
    BidPanel3: TPanel;
    Bidding0: TImage;
    Bidding1: TImage;
    Bidding2: TImage;
    Bidding3: TImage;
    AltBtn0: TBitBtn;
    AltBtn1: TBitBtn;
    AltBtn2: TBitBtn;
    AltBtn3: TBitBtn;
    Image343: TImage;
    Image344: TImage;
    Image345: TImage;
    Image346: TImage;
    Image347: TImage;
    Image348: TImage;
    Image349: TImage;
    Image350: TImage;
    Image351: TImage;
    Image352: TImage;
    Image353: TImage;
    Image354: TImage;
    Image355: TImage;
    PlayPanel: TPanel;
    Label1: TLabel;
    Label2: TLabel;
    Label3: TLabel;
    Label4: TLabel;
    TrickNsLabel: TLabel;
    TrickEwLabel: TLabel;
    Timer1: TTimer;
    PlayStartBtn: TBitBtn;
    ContinueBtn: TBitBtn;
    PlayCard0: TImage;
    PlayCard1: TImage;
    PlayCard2: TImage;
    PlayCard3: TImage;
    DealerSide: TShape;
    Image369: TImage;
    Image370: TImage;
    Image371: TImage;
    Image372: TImage;
    Image373: TImage;
    Image374: TImage;
    Image375: TImage;
    UpperLine: TBevel;
    ScoreCmd: TMenuItem;
    PrivateScoreCmd: TMenuItem;
    TravelingScoreCmd: TMenuItem;
    RankingSheetCmd: TMenuItem;
    N9: TMenuItem;
    OriginalScoreCmd: TMenuItem;
    SystemCmd: TMenuItem;
    ConventionCardCmd: TMenuItem;
    SummaryCmd: TMenuItem;
    BiddingSystemBrowserCmd: TMenuItem;
    SessionStartLabel: TLabel;
    OpenHandDialog: TOpenDialog;
    LastBoardCmd: TMenuItem;
    N4: TMenuItem;
    BiddingAggressivenessCmd: TMenuItem;
    SaveOptionSettingCmd: TMenuItem;
    N5: TMenuItem;
    N10: TMenuItem;
    SetContractCmd: TMenuItem;
    StatusBar3: TPanel;
    SaveHandRecordsCmd: TMenuItem;
    N12: TMenuItem;
    PrintHandsCmd: TMenuItem;
    PrintHandRecordsCmd: TMenuItem;
    PrinterSetupCmd: TMenuItem;
    PrinterSetupDialog1: TPrinterSetupDialog;
    ManualContentsCmd: TMenuItem;
    N14: TMenuItem;
    NetworkCmd: TMenuItem;
    NetworkSettingsCmd: TMenuItem;
    SaveNetworkSettingsCmd: TMenuItem;
    N15: TMenuItem;
    ConnectCmd: TMenuItem;
    DisconnectCmd: TMenuItem;
    Image53: TImage;
    Timer2: TTimer;
    N17: TMenuItem;
    MessageBoxCmd: TMenuItem;
    Image54: TImage;
    NetAltBtn: TBitBtn;
    NetStopBtn: TBitBtn;
    ViewHandRecordsCmd: TMenuItem;
    Image55: TImage;
    Image56: TImage;
    Image57: TImage;
    Image58: TImage;
    Image59: TImage;
    Image60: TImage;
    Image61: TImage;
    Image62: TImage;
    Image63: TImage;
    FreePlayLabel: TLabel;
    BiddingInformationBoxCmd: TMenuItem;
    N2TeamMatchCmd: TMenuItem;
    N6: TMenuItem;
    OpenNetworkPlayCmd: TMenuItem;
    CloseNetworkPlayCmd: TMenuItem;
    BitBtn36: TBitBtn;
    CardSelectMark: TShape;
    BitBtn37: TBitBtn;
    BitBtn38: TBitBtn;
    ViewClosedRoomPlayCmd: TMenuItem;
    SignalsCmd: TMenuItem;
    NewSessionCmd: TMenuItem;
    PracticeCmd: TMenuItem;
    TeamMatch2Cmd: TMenuItem;
    NewSessLine1: TMenuItem;
    N3TeamMatchCmd: TMenuItem;
    PairsGameCmd: TMenuItem;
    NewSessLine3: TMenuItem;
    ReviewHandRecordsCmd: TMenuItem;
    FollowHandRecordsCmd: TMenuItem;
    PlayHandRecordsCmd: TMenuItem;
    NewSessLine4: TMenuItem;
    ExitCmd: TMenuItem;
    DealAutomatically1: TMenuItem;
    DealConditionally1: TMenuItem;
    Loadhandfromfile1: TMenuItem;
    DealAutomatically2: TMenuItem;
    DealConditionally2: TMenuItem;
    LoadHandFromFile2: TMenuItem;
    N21: TMenuItem;
    ContinuationOfTheLastSessionCmd: TMenuItem;
    N1: TMenuItem;
    HandEditor1: TMenuItem;
    BiddingSystemManager1: TMenuItem;
    CardSelection1: TMenuItem;
    Environment1: TMenuItem;
    Tools1: TMenuItem;
    AboutThisSessionCmd: TMenuItem;
    N2: TMenuItem;
    N3: TMenuItem;
    ReviewAuctionCmd: TMenuItem;
    ReviewPlayCmd: TMenuItem;
    ChangingBiddingSystemCmd: TMenuItem;
    NetworkPlayCmd: TMenuItem;
    TroubleshootingCmd: TMenuItem;
    N11: TMenuItem;
    AboutMicroBridgeCmd: TMenuItem;
    QuickStartCmd: TMenuItem;
    ExtendedSignalsCmd: TMenuItem;
    ButtonBorder: TShape;
    CardImageListV: TImageList;
    BidImageList: TImageList;
    EnableReclaimCmd: TMenuItem;
    DebugModeCmd: TMenuItem;
    Image64: TImage;
    Image65: TImage;
    Image66: TImage;
    Image67: TImage;
    CardCursor: TImage;
    PlayCardRank0: TImage;
    PlayCardRank1: TImage;
    PlayCardRank2: TImage;
    PlayCardRank3: TImage;
    ClientSocket1: TClientSocket;
    ClientSocket2: TClientSocket;
    Timer4: TTimer;
    NewSessLine2: TMenuItem;
    LoadPBNFileCmd: TMenuItem;
    GuideBtn: TBitBtn;
    Timer5: TTimer;
    DummyShape: TShape;
    DummyLabel: TLabel;
    SearchCacheOffCmd: TMenuItem;
    N16: TMenuItem;
    NextBiddingRulesCmd: TMenuItem;
    StartFreePlayCmd: TMenuItem;
    N18: TMenuItem;
    HowtoChangeBiddingSystemCmd: TMenuItem;
    HintBtn: TBitBtn;
    UndoBtn: TBitBtn;
    ReviewAuctionBtn: TBitBtn;
    ReviewPlayBtn: TBitBtn;
    ClaimBtn: TBitBtn;
    ConcedeBtn: TBitBtn;
    StartFreePlayBtn: TBitBtn;
    RebidBtn: TBitBtn;
    ReplayBtn: TBitBtn;
    NextBoardBtn: TBitBtn;
    SelectBoardBtn: TBitBtn;
    CancelAndExposeBtn: TBitBtn;
    Shape1: TShape;
    ShowActionButtonsCmd: TMenuItem;
    x2SamplesCmd: TMenuItem;
    HandGenerator1: TMenuItem;
    N13: TMenuItem;
    RobotCmd: TMenuItem;
    TableManagerCmd: TMenuItem;
    OtherFunctionsCmd: TMenuItem;
    SPLAYCacheOffCmd: TMenuItem;
    HPLAYCacheOffCmd: TMenuItem;
    WLTABLECacheOffCmd: TMenuItem;
    NEXTTRCacheOffCmd: TMenuItem;
    procedure FormCreate(Sender: TObject);
    procedure CardClickCB(Sender: TObject);
    procedure BidClick(Sender: TObject);
    procedure AuctionStartBtnClick(Sender: TObject);
    procedure ExitCmdClick(Sender: TObject);
    procedure Timer1Timer(Sender: TObject);
    procedure PlayStartBtnClick(Sender: TObject);
    procedure ContinueBtnClick(Sender: TObject);
    procedure FormClick(Sender: TObject);
    procedure FormResize(Sender: TObject);
    procedure PrivateScoreCmdClick(Sender: TObject);
    procedure FormClose(Sender: TObject; var Action: TCloseAction);
    procedure UndoCmdClick(Sender: TObject);
    procedure RebidCmdClick(Sender: TObject);
    procedure ReplayCmdClick(Sender: TObject);
    procedure NextBoardCmdClick(Sender: TObject);
    procedure SelectBoardCmdClick(Sender: TObject);
    procedure CancelAndExposeCmdClick(Sender: TObject);
    procedure Loadhandfromfile1Click(Sender: TObject);
    procedure DealAutomatically1Click(Sender: TObject);
    procedure DealConditionally1Click(Sender: TObject);
    procedure ShowAllHandsCmdClick(Sender: TObject);
    procedure PlayerModeCmdClick(Sender: TObject);
    procedure ChangeSeatCmdClick(Sender: TObject);
    procedure PairsGameClick(Sender: TObject);
    procedure N3TeamMatchClick(Sender: TObject);
    procedure HintCmdClick(Sender: TObject);
    procedure ClaimCmdClick(Sender: TObject);
    procedure ConcedeCmdClick(Sender: TObject);
    procedure LastBoardCmdClick(Sender: TObject);
    procedure OriginalScoreCmdClick(Sender: TObject);
    procedure LevelCmdClick(Sender: TObject);
    procedure BiddingAggressivenessCmdClick(Sender: TObject);
    procedure TravelingScoreCmdClick(Sender: TObject);
    procedure RankingSheetCmdClick(Sender: TObject);
    procedure SaveHandsCmdClick(Sender: TObject);
    procedure SaveHandRecordsCmdClick(Sender: TObject);
    procedure PrinterSetupCmdClick(Sender: TObject);
    procedure PrintHandsCmdClick(Sender: TObject);
    procedure PrintHandRecordsCmdClick(Sender: TObject);
    procedure DealAutomatically2Click(Sender: TObject);
    procedure DealConditionally2Click(Sender: TObject);
    procedure LoadHandFromFile2Click(Sender: TObject);
    procedure AltBtnClick(Sender: TObject);
    procedure AboutMicroBridgeCmdClick(Sender: TObject);
    procedure AboutThisSessionCmdClick(Sender: TObject);
    procedure OthersCmdClick(Sender: TObject);
    procedure SaveOptionSettingCmdClick(Sender: TObject);
    procedure BiddingSystemBrowserCmdClick(Sender: TObject);
    procedure SetContractCmdClick(Sender: TObject);
    procedure ManualContentsCmdClick(Sender: TObject);
    procedure ConventionCardCmdClick(Sender: TObject);
    procedure SummaryCmdClick(Sender: TObject);
    procedure NetworkSettingsCmdClick(Sender: TObject);
    procedure SaveNetworkSettingsCmdClick(Sender: TObject);
    procedure OpenNetworkPlayCmdClick(Sender: TObject);
    procedure CloseNetworkPlayCmdClick(Sender: TObject);
    procedure ConnectCmdClick(Sender: TObject);
    procedure DisconnectCmdClick(Sender: TObject);
    procedure Timer2Timer(Sender: TObject);
    procedure MessageBoxCmdClick(Sender: TObject);
    procedure NetAltBtnClick(Sender: TObject);
    procedure NetStopBtnClick(Sender: TObject);
    procedure ViewHandRecordsCmdClick(Sender: TObject);
    procedure ReviewHandRecordsCmdClick(Sender: TObject);
    procedure BiddingInformationBoxCmdClick(Sender: TObject);
    procedure N2TeamMatchCmdClick(Sender: TObject);
    procedure PlayHandRecordsCmdClick(Sender: TObject);
    procedure FormCloseQuery(Sender: TObject; var CanClose: Boolean);
    procedure ViewClosedRoomPlayCmdClick(Sender: TObject);
    procedure ContinuationOfTheLastSessionCmdClick(Sender: TObject);
    procedure SignalsCmdClick(Sender: TObject);
    procedure HandEditor1Click(Sender: TObject);
    procedure BiddingSystemManager1Click(Sender: TObject);
    procedure CardSelection1Click(Sender: TObject);
    procedure Environment1Click(Sender: TObject);
    procedure ReviewAuctionCmdClick(Sender: TObject);
    procedure ReviewPlayCmdClick(Sender: TObject);
    procedure QuickStartCmdClick(Sender: TObject);
    procedure ChangingBiddingSystemCmdClick(Sender: TObject);
    procedure NetworkPlayCmdClick(Sender: TObject);
    procedure TroubleshootingCmdClick(Sender: TObject);
    procedure FormActivate(Sender: TObject);
    procedure ExtendedSignalsCmdClick(Sender: TObject);
    procedure EnableReclaimCmdClick(Sender: TObject);
    procedure DebugModeCmdClick(Sender: TObject);
    procedure CharacterCardMouseMove(Sender: TObject; Shift: TShiftState; X,
      Y: Integer);
    procedure CardPanelMouseMove(Sender: TObject; Shift: TShiftState; X,
      Y: Integer);
    procedure ClientSocket1Connect(Sender: TObject;
      Socket: TCustomWinSocket);
    procedure ClientSocket1Read(Sender: TObject; Socket: TCustomWinSocket);
    procedure ClientSocket1Disconnect(Sender: TObject;
      Socket: TCustomWinSocket);
    procedure ClientSocket2Connect(Sender: TObject;
      Socket: TCustomWinSocket);
    procedure ClientSocket2Disconnect(Sender: TObject;
      Socket: TCustomWinSocket);
    procedure ClientSocket2Read(Sender: TObject; Socket: TCustomWinSocket);
    procedure Timer4Timer(Sender: TObject);
    procedure LoadPBNFileCmdClick(Sender: TObject);
    procedure GuideBtnClick(Sender: TObject);
    procedure Timer5Timer(Sender: TObject);
    procedure NextBiddingRulesCmdClick(Sender: TObject);
    procedure StartFreePlayCmdClick(Sender: TObject);
    procedure HowtoChangeBiddingSystemCmdClick(Sender: TObject);
    procedure HintBtnClick(Sender: TObject);
    procedure UndoBtnClick(Sender: TObject);
    procedure ReviewAuctionBtnClick(Sender: TObject);
    procedure ReviewPlayBtnClick(Sender: TObject);
    procedure ClaimBtnClick(Sender: TObject);
    procedure ConcedeBtnClick(Sender: TObject);
    procedure StartFreePlayBtnClick(Sender: TObject);
    procedure RebidBtnClick(Sender: TObject);
    procedure ReplayBtnClick(Sender: TObject);
    procedure NextBoardBtnClick(Sender: TObject);
    procedure SelectBoardBtnClick(Sender: TObject);
    procedure CancelAndExposeBtnClick(Sender: TObject);
    procedure ShowActionButtonsCmdClick(Sender: TObject);
    procedure x2SamplesCmdClick(Sender: TObject);
    procedure HandGenerator1Click(Sender: TObject);
    procedure RobotCmdClick(Sender: TObject);
    procedure TableManagerCmdClick(Sender: TObject);
    procedure OtherFunctionsCmdClick(Sender: TObject);
    procedure SPLAYCacheOffCmdClick(Sender: TObject);
    procedure HPLAYCacheOffCmdClick(Sender: TObject);
    procedure WLTABLECacheOffCmdClick(Sender: TObject);
    procedure NEXTTRCacheOffCmdClick(Sender: TObject);
  private
    { Private declarations }
    procedure AppMessage(var Msg: TMsg; var Handled: Boolean);
  public
    { Public declarations }
  end;

var
  FormMain: TFormMain;

implementation

{$R *.DFM}

procedure TFormMain.FormCreate(Sender: TObject);
var
  DesktopWnd:   HWnd;
  Rect:         TRect;
begin

{ *** Check initial error. if no error, display opening message *** }

  FormMainPtr :=@FormMain;

  if err<>0  then
  begin
    StrPCopy(Mes,errMessage);
    Application.MessageBox(Mes,zError,MB_OK+MB_ICONSTOP);
    PostQuitMessage(8);
    Halt;
  end;

{ *** Initialize HTML Help *** }

  po := nil;
  DLLWnd := LoadLibrary('hhctrl.ocx');
  if DLLWnd > 0 then
  begin
    po := GetProcAddress(DLLWnd, PAnsiChar('HtmlHelpW'));
    if po <> nil then  @HtmlHelp := po;
  end;

{ *** Get Desktop window size and select Opening window size *** }

  DesktopWnd:=GetDesktopWindow;
  GetWindowRect(DesktopWnd,Rect);
  Caption:=PGname;

  FormMain.WindowState:=wsNormal;

  if ((Rect.bottom-Rect.top)>1022) and
     ((Rect.right-Rect.left)>1278) then ScreenSizeReal:=3  else
  if ((Rect.bottom-Rect.top)>766) and
     ((Rect.right-Rect.left)>1022) then ScreenSizeReal:=2  else
  if ((Rect.bottom-Rect.top)>598) and
     ((Rect.right-Rect.left)>798)  then ScreenSizeReal:=1  else
                                        ScreenSizeReal:=0;

  if (ScreenSizeReal=3)  and
     (ScreenSizeMax>=3)  then
  begin
    FormMain.ClientHeight:=922;
    FormMain.ClientWidth:= 1157;
    ScreenSize:=3;
  end else
  if (ScreenSizeReal>=2)  and
     (ScreenSizeMax>=2)  then
  begin
    FormMain.ClientHeight:=666;
    FormMain.ClientWidth:= 901;
    ScreenSize:=2;
  end else
  if (ScreenSizeReal>=1)  and
     (ScreenSizeMax>=1)  then
  begin
    FormMain.ClientHeight:=534;
    FormMain.ClientWidth:= 773;
    ScreenSize:=1;
  end else
  begin
    FormMain.ClientHeight:=422;
    FormMain.ClientWidth:=626;
    ScreenSize:=0;
  end;

  if (ScreenSize=0) and (CardDisplayType=0)  then
  begin
    StrPCopy(Mes,v540);
    Application.MessageBox(Mes,zInfo,MB_OK+MB_ICONINFORMATION);
    CardDisplayType:=1;
  end;

  if (FormMain.ClientWidth+ActionButtonsWidth+20)>(Rect.right-Rect.left)  then
  begin
    ShowActionButtonsCmd.Enabled:=False;
    ShowActionButtons:=0;
  end;
  if ShowActionButtons=1 then ShowActionButtonsCmd.Checked:=True;

{ *** Set Key event handler for bid and card selection *** }

  if OneHandPlay=0  then  Application.OnMessage := AppMessage;

  OpenHandDialog.InitialDir:=InstallDir+'MyHands\';
end;

procedure TFormMain.FormResize(Sender: TObject);
begin
 if ScreenSize=3  then
 begin
   FormMain.ClientHeight:=922;
   FormMain.ClientWidth:= 1157+ShowActionButtons*ActionButtonsWidth;
 end else
 if ScreenSize=2  then
 begin
   FormMain.ClientHeight:=666;
   FormMain.ClientWidth:=901+ShowActionButtons*ActionButtonsWidth;
 end else
 if ScreenSize=1  then
 begin
   FormMain.ClientHeight:=534;
   FormMain.ClientWidth:=773+ShowActionButtons*ActionButtonsWidth;
 end else
 if ScreenSize=0  then
 begin
   FormMain.ClientHeight:=422;
   FormMain.ClientWidth:=626+ShowActionButtons*ActionButtonsWidth;
 end;
end;

procedure TFormMain.FormActivate(Sender: TObject);
begin
  if ShowOpeningInfo=2  then  DilgOInf.SetFocus;
end;

procedure TFormMain.FormClose(Sender: TObject; var Action: TCloseAction);
begin
 if not endprocess then Action:=caNone;
end;

procedure TFormMain.FormCloseQuery(Sender: TObject; var CanClose: Boolean);
begin
 if not endprocess then CanClose:=False;
end;

procedure Timer1Process;
var
 i, j:  integer;
label  EXIT;

begin
  TimerPtr^.Enabled:=False;
  if (OneHandPlay<>0) and (WaitingDummyHand=1)  then  goto EXIT;

  if retract<>0  then    {retract=1 just after UNDO command}
  begin                  {retract=2 just after HINT command}
    if st=1  then
    begin
      i := ( dpos[1, dealer] + nbid - 1 )  div  4;
      j := ( dpos[1, dealer] + nbid - 1 )  mod  4;
      bid:= ShortString(bidsavew[i, j]);
      BidLoop;
    end else
    if st=2  then
    begin
      pcard:=ShortString(playsavew[trkno-1, dpos[1,pside]]);
      PlayLoop;
    end;
    goto EXIT;
  end;

  if st=1  then
  begin
    if (reviewmode1=1) or (reviewmode2=1)  then
    begin
      i := ( dpos[1, dealer] + nbid - 1 )  div  4;
      j := ( dpos[1, dealer] + nbid - 1 )  mod  4;
      bid:= ShortString(bidsave[i, j, dealno]);
    end;
    BidLoop;
  end  else
  if st=2  then
  begin
    if turn = 1  then
    begin
      ClearPlay;
      if nextplay<>4  then  DisplayLeadSide;
    end;
    if ClickWaitingFlag=1  then
    begin
      ClickWaitingFlag:=0;
      MainMenuEnabled;
    end;
    MsgPtr4^.Caption:='';
    MsgPtr4^.Update;
    if (reviewmode1=1) and (nextplay<>4)  then
    begin
      pcard:=ShortString(playsave[trkno-1, dpos[1,pside], dealno]);
      PlayLoop;
    end else
    if (reviewmode2=1) and (nextplay<>1) and (nextplay<>4) and (not FreePlay) then
    begin
      pcard:=ShortString(playsave[trkno-1, dpos[1,pside], dealno]);
      PlayLoop;
    end else
    if nextplay=0  then PlayLoop  else
    if nextplay=4  then
    begin
      HandExpose;
      DisplayScore;
    end;
  end;

  EXIT:
end;

procedure TFormMain.TableManagerCmdClick(Sender: TObject);
begin
 if po <> nil then
   HtmlHelp(0,PChar(HTMLHelpFile+'::/mi0105.html'),HH_DISPLAY_TOPIC,0);
end;

procedure TFormMain.Timer1Timer(Sender: TObject);
begin
  Timer1Process;
end;

{** Get Recorded Play if reviewmode2=1 and not FreePlay **}

procedure GetRecordedPlay;
var
  pw:  char3;
  k:   integer;
begin
  if (reviewmode2=1) and not FreePlay  then
  begin

    if ((playsave[trkno-1, dpos[1,pside], dealno]=' - ') and
        (playsave[trkno,   0, dealno]='C l')) or
        (playsave[trkno-1, 0, dealno]='C l') then {claim}
    begin
      SoundEffect(5);
      StrPCopy(Mes,v324);
      if Application.MessageBox(Mes,zConf,
                     MB_YESNO+MB_ICONQUESTION) = IDYES  then  clmflg:=1
                                                        else  FreePlay:=True;
    end else

    if ((playsave[trkno-1, dpos[1,pside], dealno]=' - ') and
        (playsave[trkno,   0, dealno]='C o')) or
        (playsave[trkno-1, 0, dealno]='C o') then {concession}
    begin
      SoundEffect(5);
      StrPCopy(Mes,v325);
      if Application.MessageBox(Mes,zConf,
                     MB_YESNO+MB_ICONQUESTION) = IDYES  then  clmflg:=2
                                                        else  FreePlay:=True;
    end else
    begin
      pw:=playsave[trkno-1, dpos[1,pside], dealno];
      if not ((String(pcard)=pw) or
              ((copy(String(pcard),1,1)=copy(pw,1,1)) and
               (((copy(pcard,2,1)='1') and (copy(pw,2,1)='T')) or
                ((copy(pcard,2,1)='T') and (copy(pw,2,1)='1')))))  then
      begin
        SoundEffect(5);
        for k:=0 to 3 do
          if copy(pw,1,1)=copy(SymSuit[0,k],1,1)  then
          begin
            pw:=copy(SymSuit[SymbolNo,k],1,1)+copy(pw,2,2);
            break;
          end;
        for k:=0 to 4 do
          if copy(pw,2,1)=String(SymCard[0,k])  then
          begin
            pw:=copy(pw,1,1)+String(SymCard[SymbolNo,k])+copy(pw,3,1);
            break;
          end;
        StrPCopy(Mes,v330 +pw+char(13)+v331);
        if Application.MessageBox(Mes,zConf,
                       MB_YESNO+MB_ICONQUESTION) = IDYES
           then  pcard:=ShortString(playsave[trkno-1, dpos[1,pside], dealno])
           else  FreePlay:=True;
      end;
    end;

    if FreePlay  then
    begin
      FreePlayLabelPtr^.Caption:=z130;
      FreePlayLabelPtr^.Visible:=True;
    end;
  end;
end;

procedure TFormMain.CardClickCB(Sender: TObject);
var
  i, j:  integer;
label
  EXIT;

begin
  if AppProcessMessages then  goto EXIT;
  if st<>2  then  goto EXIT;
  if AuctionStartBtnPtr^.Visible   then  goto EXIT;
  if PlayStartBtnPtr^.Visible      then  goto EXIT;
  if ContinueBtnPtr^.Visible       then  goto EXIT;
  if ClickWaitingFlag=1  then
  begin
    Timer1Process;
    goto EXIT;
  end;
  if TimerPtr^.Enabled             then  goto EXIT;
  if nextplay<>1                   then  goto EXIT;

  MsgPtr4^.Caption:='';
  CardSelectMarkPtr^.Visible:=False;
  i:=0;
  j:=0;
  while Sender<>CardPtr[i,j]^  do
  begin
    j:=j+1;
    if j=13  then
    begin
      j:=0;
      i:=i+1;
      if i>3  then  goto EXIT;
    end;
  end;
  pcard:=ShortString(CardChar[i,j]);

  GetRecordedPlay;
  PlayLoop;

  EXIT:
end;

procedure TFormMain.CharacterCardMouseMove(Sender: TObject; Shift: TShiftState; X,
  Y: Integer);
begin
  if (st=2) and (TControl(Sender).width<25)  then  { Character type card }
  begin
    CardCursorPtr^.Top :=TControl(Sender).Top-1;
    CardCursorPtr^.Left:=TControl(Sender).Left-1;
    CardCursorPtr^.BringToFront;
    CardCursorPtr^.Visible:=True;
    TControl(Sender).BringToFront;
  end;
end;

procedure TFormMain.CardPanelMouseMove(Sender: TObject; Shift: TShiftState;
  X, Y: Integer);
begin
  CardCursorPtr^.Visible:=False;
end;

{ *** Key event handler for bid and card selection *** }

procedure TFormMain.AppMessage(var Msg: TMsg; var Handled: Boolean);
var
  i, j, jd:  integer;
label  EXIT;
begin
  if AppProcessMessages then  goto EXIT;
  if (st=1) and (Msg.message = WM_KEYDOWN) and        {** Auction **}
    ((Msg.wParam = VK_UP) or (Msg.wParam = VK_DOWN))  then
  begin
    for i:=0 to 4 do
      for j:=1 to 7 do
        if Msg.hwnd = BidBtnPtr[i,j]^.Handle  then
        begin
          if Msg.wParam = VK_UP  then
          begin
            if j=1  then
            begin
              PassBtnPtr^.SetFocus;
              Handled := True;
              goto EXIT;
            end else
            if BidBtnPtr[i,j-1]^.Enabled  then
            begin
              BidBtnPtr[i,j-1]^.SetFocus;
              Handled := True;
              goto EXIT;
            end else
            begin
              PassBtnPtr^.SetFocus;
              Handled := True;
              goto EXIT;
            end;
          end else
          begin
            if j=7  then
            begin
              PassBtnPtr^.SetFocus;
              Handled := True;
              goto EXIT;
            end else
            begin
              BidBtnPtr[i,j+1]^.SetFocus;
              Handled := True;
              goto EXIT;
            end;
          end;
        end;
    goto EXIT;
  end;

  if (st=2) and (Msg.message = WM_KEYDOWN) and             {** Play **}
     (FormMain.Active ) and (ClickWaitingFlag=1) then
  begin
    if (Msg.wParam = VK_RETURN) then
    begin
      ClickWaitingFlag:=0;
      Handled := True;
      MainMenuEnabled;
      Timer1Process;
      goto EXIT;
    end;
  end;

  if TimerPtr^.Enabled  then  goto EXIT;

  if (st=2) and (Msg.message = WM_KEYDOWN) and              {** Play **}
     (FormMain.Active ) and (CardSelectMarkPtr^.Visible) then
  begin
    jd:=dpos[person1,pside];   {jd: position}

    if (Msg.wParam = VK_RIGHT) or (Msg.wParam = VK_DOWN) then
    begin
      if SelectCurrent=SelectEnd  then  SelectCurrent:=SelectStart
                                  else  SelectCurrent:=SelectCurrent+1;
      CardSelectMarkPtr^.Left:=SelectPosX[SelectCurrent,jd];
      CardSelectMarkPtr^.Top :=SelectPosY[SelectCurrent,jd];
      Handled := True;
      goto EXIT;
    end;

    if (Msg.wParam = VK_LEFT) or (Msg.wParam = VK_UP) then
    begin
      if SelectCurrent=SelectStart  then  SelectCurrent:=SelectEnd
                                    else  SelectCurrent:=SelectCurrent-1;
      CardSelectMarkPtr^.Left:=SelectPosX[SelectCurrent,jd];
      CardSelectMarkPtr^.Top :=SelectPosY[SelectCurrent,jd];
      Handled := True;
      goto EXIT;
    end;

    if (Msg.wParam = VK_RETURN) then
    begin
      CardSelectMarkPtr^.Visible:=False;
      pcard:=ShortString(SelectPosCard[SelectCurrent,jd]);
      GetRecordedPlay;
      Handled := True;
      PlayLoop;
      goto EXIT;
    end;
  end;

  EXIT:
end;

procedure TFormMain.BidClick(Sender: TObject);
var
  pw:      char3;
  i, j, k: integer;
label
  EXIT;

begin
  if AppProcessMessages then  goto EXIT;
  if TimerPtr^.Enabled or (nextbid>=2)  then  goto EXIT;
  MsgPtr4^.Caption:='';
  if Sender=PassBtnPtr^  then  bid:=ShortString(PassChar)  else
  if Sender=XBtnPtr^     then  bid:=ShortString(XChar)     else
  if Sender=XXBtnPtr^    then  bid:=ShortString(XXChar)    else
  begin
    i:=0;
    j:=1;
    while (Sender<>BidBtnPtr[i,j]^)  do
    begin
      i:=i+1;
      if i=5  then  begin  i:=0; j:=j+1; end;
    end;
    bid:=ShortString(BidChar[i,j]);
  end;

  if (reviewmode2=1) and not FreeBid  then
  begin
    i := ( dpos[1, dealer] + nbid - 1 )  div  4;
    j := ( dpos[1, dealer] + nbid - 1 )  mod  4;
    if String(bid)<>bidsave[i, j, dealno]  then
    begin
      SoundEffect(5);
      if bidsave[i, j, dealno]=PassChar
        then StrPCopy(Mes,v320+SymPass[SymbolNo]+char(13)+v321)  else
      if bidsave[i, j, dealno]=XChar
        then StrPCopy(Mes,v320+SymDouble[SymbolNo]+char(13)+v321)  else
      if bidsave[i, j, dealno]=XXChar
        then StrPCopy(Mes,v320+SymRedouble[SymbolNo]+char(13)+v321)  else
        begin
          pw:=bidsave[i, j, dealno];
          for k:=0 to 4 do
            if copy(pw,2,2)=SymSuit[0,k]  then
            begin
              pw:=copy(pw,1,1)+SymSuit[SymbolNo,k];
              break;
            end;
          StrPCopy(Mes,v320+pw+char(13)+v321);
        end;

      if Application.MessageBox(Mes,zConf,
                                MB_YESNO+MB_ICONQUESTION) = IDYES  then
      begin
        bid:=ShortString(bidsave[i, j, dealno]);
      end else
      begin
        FreeBid:=True;
        FreePlayLabelPtr^.Caption:=z131;
        FreePlayLabelPtr^.Visible:=True;
      end;
    end;
  end;
  BidLoop;

  EXIT:
end;


procedure GetNextBoard;
var
 i, j:    integer;
label
 EXIT;
begin
  st:=1;
  dealno:=dealno+1;
  cntrct := ' N  ';
  setpairresult;
  if pairmatcherror<>0  then  goto EXIT;

  gethand ( dealno, vul, dealer, hand );
  DisplayBoardTitle;

  for  i := 0 to 3 do
    for  j := 0 to 3 do
      handsave[i,j] := hand[i,j];

  ManualContract:=0;
  if reviewmode2=1 then
  begin
    FreeBid:=False;
    FreePlayLabelPtr^.Visible:=False;
  end;
  BidInitialize;
  if (nextbid=0) or (reviewmode1=1) then
  begin
    TimerPtr^.Enabled:=True;
    TimerPtr^.Interval:=5;
  end;
  EXIT:
end;

procedure TFormMain.AuctionStartBtnClick(Sender: TObject);
label  EXIT;
begin
  if AppProcessMessages then  goto EXIT;
  AuctionStartBtnPtr^.Visible:=False;
  ButtonBorderPtr^.Visible:=False;
  GetNextBoard;
  MainMenuEnabled;
  EXIT:
end;

procedure TFormMain.PlayStartBtnClick(Sender: TObject);
var
 isuit, j:  integer;
label  EXIT;
begin
 if AppProcessMessages then  goto EXIT;

 st:=2;

 {*** dummy change ***}

 if (pmode=1) and (person1=dummy) and (reviewmode1=0) and (OneHandPlay=0) then
 begin
   if BecomeDecls=1  then
   begin
     dummychange;
     dummychangeflag:=1;
   end else
   begin
     SoundEffect(5);
     StrPCopy(Mes,v311);
     if Application.MessageBox(Mes,zConf,
                               MB_YESNO+MB_ICONQUESTION) = IDYES  then
     begin
       dummychange;
       dummychangeflag:=1;
     end;
   end;
 end;

                   {For redraw Card Face hand to change suit sequence}
 for j:=0 to 3 do
   if (dmode=1) or (player[j]=1) or ((pmode<>3) and (j=person1))  then
      for isuit:=0 to 3 do  handold[j,isuit]:='';

 ClearBid;
 ClearBidTitle;
 ClearAlt;
 PlayStartBtnPtr^.Visible:=False;
 ButtonBorderPtr^.Visible:=False;

 if (reviewmode2=1) and FreeBid  then
 begin
   FreePlay:=True;
   FreePlayLabelPtr^.Caption:=z130;
   FreePlayLabelPtr^.Visible:=True;
 end else
 begin
   FreePlay:=False;
   FreePlayLabelPtr^.Visible:=False;
 end;
 MainMenuEnabled;
 PlayInitialize;
 TimerPtr^.Enabled:=True;
 TimerPtr^.Interval:=5;
 EXIT:
end;

procedure TFormMain.ContinueBtnClick(Sender: TObject);
var
  i, j:      integer;
label  EXIT;
begin
 if AppProcessMessages then  goto EXIT;

 TimerPtr^.Enabled:=False;
 TimerPtr^.Interval:=0;
 ContinueBtnPtr^.Visible:=False;
 ButtonBorderPtr^.Visible:=False;
 ButtonBorderPtr^.Update;
 ContinueBtnPtr^.Update;
 if st=1 then
 begin
   for i:=0 to 3 do
   begin
     BiddingPtr[i]^.Visible:=False;
     AltBtnPtr[i]^.Visible:=False;
   end;
   if reviewmode1=1  then
   begin
     i := ( dpos[1, dealer] + nbid - 1 )  div  4;
     j := ( dpos[1, dealer] + nbid - 1 )  mod  4;
     bid:= ShortString(bidsave[i, j, dealno]);
   end;
   BidLoop;
 end else  {st=2}
 begin
   if turn = 1    then
   begin
     ClearPlay;
     if nextplay<>4  then  DisplayLeadSide;
   end;
   if ((reviewmode1=1) or (reviewmode2=1)) and (nextplay<>4)  then
   begin
     pcard:=ShortString(playsave[trkno-1, dpos[1,pside], dealno]);
     PlayLoop;
   end else
   if nextplay=0  then  PlayLoop  else
   if nextplay=4  then
   begin
     HandExpose;
     DisplayScore;
   end;
 end;
 EXIT:
end;

procedure TFormMain.FormClick(Sender: TObject);
label
  EXIT;
begin
  if AppProcessMessages then  goto EXIT;

  if st<>2  then  goto EXIT;
  if AuctionStartBtnPtr^.Visible  then  goto EXIT;
  if PlayStartBtnPtr^.Visible     then  goto EXIT;
  if ContinueBtnPtr^.Visible      then  goto EXIT;

  if ClickWaitingFlag=1 then
  begin
    ClickWaitingFlag:=0;
    MainMenuEnabled;
    Timer1Process;
    goto EXIT;
  end;
  if TimerPtr^.Enabled  then  goto EXIT;

  EXIT:
end;

procedure TFormMain.AltBtnClick(Sender: TObject);
var
  i:  integer;
label
  RELEASE, EXIT;
begin
 if AppProcessMessages then  goto EXIT;
 DilgAlt:=TDilgAlt.Create(Application);
 for i:=0 to 3  do
   if Sender=AltBtnPtr[i]^  then
   begin
     if AltBtnType[i]=1  then
     begin
       StrPCopy(Mes,v210);
       Application.MessageBox(Mes,'Stop Call',MB_OK+MB_ICONINFORMATION);
       goto RELEASE;
     end;
     DilgAlt.Label1.Caption:=altmes[0,i];
     DilgAlt.Label2.Caption:=altmes[1,i];
     DilgAlt.Label3.Caption:=altmes[2,i];
     DilgAlt.Label4.Caption:=altmes[3,i];
     DilgAlt.Bid.Picture:=BiddingPtr[i]^.Picture;
   end;
 DilgAlt.ShowModal;

 RELEASE:
 DilgAlt.Release;

 EXIT:
end;


procedure TFormMain.GuideBtnClick(Sender: TObject);
var
 a:           string;
 b,c:              string;
 StartupInfo:          TstartupInfo;
 ProcessInfo:          TProcessInformation;

label
  EXIT;
begin
 if AppProcessMessages then  goto EXIT;
 if GuideFlag=1  then
 begin
   a:=IntToStr(BoardNo[dealno]);
   if po <> nil then
     HtmlHelp(0,PChar(GuideHelpFile+'::/Board_'+a+'.html'),HH_DISPLAY_TOPIC,0);
 end else
 begin
   a:=IntToStr(BoardNo[dealno]);
   b:=ExecDir+'HTMLBrowser.exe';
   c:='"'+b+'" "'+GuideHtmlFile+'#Board_'+a+'"';

   GetStartupInfo(StartupInfo);
   StartupInfo.dwFlags    :=StartupInfo.dwFlags or STARTF_USESHOWWINDOW;
   StartupInfo.wShowWindow:=SW_SHOW;
   StrPCopy(Mes,ExecDir);

   CreateProcess(PChar(b), PChar(c), nil, nil, False, 0, nil,
                  Mes, StartupInfo, ProcessInfo);
 end;

 EXIT:
end;


{*********** Main Menu *************************************}

{*** [NewSession] ***}

procedure TFormMain.DealAutomatically1Click(Sender: TObject);
begin
 if not AppProcessMessages then
 begin
   if AutomaticRecording=1  then  SaveLastHandRecord;
   DealAutomatically;
   TEAMMODE_:= PracticeStrategy; {0: Pair mode algorithm
                                  1: Team mode algorithm}
 end;
end;

procedure TFormMain.DealConditionally1Click(Sender: TObject);
begin
 if not AppProcessMessages then
 begin
   if AutomaticRecording=1  then  SaveLastHandRecord;
   DealConditionally;
   TEAMMODE_:= PracticeStrategy; {0: Pair mode algorithm
                                  1: Team mode algorithm}
 end;
end;

procedure TFormMain.Loadhandfromfile1Click(Sender: TObject);
var
 filename:    char255;
 b:           char255;
 c:           char255;
 extension:   char4;

label
 EXIT;

begin
 if AppProcessMessages then  goto EXIT;
 if AutomaticRecording=1  then  SaveLastHandRecord;

 if NetConnected then
 begin
   filename:=NetDir+'DBP_'+schr[NetYourSide]+'.HND';
 end else
 begin
   OpenHandDialog.FilterIndex :=1;
   if LocalizationCode=2  then
   begin
     OpenHandDialog.Filter:='Fichier de donnes(*.hnd)|*.hnd';
     OpenHandDialog.Title :='Fichier de donnes';
   end else
   begin
     OpenHandDialog.Filter:='Hand files (*.hnd)|*.hnd';
     OpenHandDialog.Title :='Hand File';
   end;
   if not OpenHandDialog.Execute  then  goto EXIT;
   filename:=OpenHandDialog.FileName;
   OpenHandDialog.InitialDir:='';
 end;

 st:=-1;
 fileextension(filename,b,c,extension);
 handload(filename, BoardNo, 1, 0);

 if cmerr=0  then
 begin
   dealtype    :=1;
   StartNextSession1;
   TEAMMODE_:= PracticeStrategy; {0: Pair mode algorithm
                                  1: Team mode algorithm}
   handfile := filename;
   ndeal    := NDEALT_;
   StartNetSession;
   StartNextSession2;
 end else
 begin
   ClearHand;
   ClearPlay;
   ClearTrick;
   ClearContract;
   MainMenuEnabled;
 end;

 EXIT:
end;

procedure TFormMain.PairsGameClick(Sender: TObject);
label  EXIT;
begin
  if not AppProcessMessages then
  begin
    if AutomaticRecording=1  then  SaveLastHandRecord;
    loadpairmatchresult;
  end;
end;

procedure TFormMain.N3TeamMatchClick(Sender: TObject);
begin
  if not AppProcessMessages then
  begin
    if AutomaticRecording=1  then  SaveLastHandRecord;
    loadteammatchresult;
  end;
end;

procedure TFormMain.LoadPBNFileCmdClick(Sender: TObject);
var
 filename:    char255;
label  EXIT;
begin
 if AppProcessMessages then  goto EXIT;
 if AutomaticRecording=1  then  SaveLastHandRecord;
 if NetConnected  then
 begin
   filename:=NetDir+'DBP_'+schr[NetYourSide]+'.PBN';
 end else
 begin
   OpenHandDialog.FilterIndex :=1;
   if LocalizationCode=2  then
   begin
     OpenHandDialog.Filter:='Fichier PBN (*.pbn)|*.pbn';
     OpenHandDialog.Title :='Fichier PBN';
   end else
   begin
     OpenHandDialog.Filter:='PBN files (*.pbn)|*.pbn';
     OpenHandDialog.Title :='PBN File';
   end;
   if not OpenHandDialog.Execute  then  goto EXIT;
   filename:=OpenHandDialog.FileName;
   OpenHandDialog.InitialDir:='';
 end;

 st:=-1;
 teammatchscore:=0;
 StartNextSession1;
 PBNhandload(filename, BoardNo, 1, 0);

 if cmerr=0  then
 begin
   dealtype      :=1;
   handfile     :=filename;
   duplicatefile:=filename;
   ndeal    := NDEALT_;
   if PBNmode=1  then     { No result }
   begin
     DilgPBNI:=TDilgPBNI.Create(Application);
     DilgPBNI.ShowModal;
     DilgPBNI.Release;

     TEAMMODE_:= PracticeStrategy; {0: Pair mode algorithm
                                    1: Team mode algorithm}
   end else               { 1 or 2 results }
   begin
     loadsavedscore;

     if cmerr<>0  then
     begin
       teamfilemode:=0;
       ClearHand;
       ClearPlay;
       ClearTrick;
       ClearContract;
       MainMenuEnabled;
     end else
     begin
       DilgPBNI:=TDilgPBNI.Create(Application);
       DilgPBNI.ShowModal;
       DilgPBNI.Release;

       dealno   := 0;
       while  (sby[dealno+1]<>4) and (ndeal<>(dealno+1))  do  dealno:=dealno+1;
       if ((dealno+1)=ndeal) and (sby[ndeal]<>4)  then  dealno:=0;
       TEAMMODE_ := 1;   {0: Pair mode algorithm
                          1: Team mode algorithm}
     end;
   end;
   StartNetSession;
   StartNextSession2;
 end else
 begin
   ClearHand;
   ClearPlay;
   ClearTrick;
   ClearContract;
   MainMenuEnabled;
 end;

 EXIT:
end;

procedure TFormMain.ReviewHandRecordsCmdClick(Sender: TObject);
var
 filename:   char255;
label EXIT;
begin
 if AppProcessMessages then  goto EXIT;
 if AutomaticRecording=1  then  SaveLastHandRecord;

 if LocalizationCode=2  then
 begin
   OpenHandDialog.Filter:='Fichier de donnes enregistrées(*.rec)|*.rec';
   OpenHandDialog.Title :='Fichier de donnes enregistrées';
end else
 begin
   OpenHandDialog.Filter:='Hand record files(*.rec)|*.rec';
   OpenHandDialog.Title :='Hand Record File';
 end;
 if OpenHandDialog.Execute  then
 begin
   OpenHandDialog.InitialDir:='';
   StartNextSession1;

   filename:=OpenHandDialog.FileName;
   LoadHandRecords(filename);

   if cmerr=0  then
   begin
    dealtype :=1;
    TEAMMODE_:= 1;   {0: Pair mode algorithm
                      1: Team mode algorithm}
    handfile := filename;
    ndeal    := NDEALT_;

    if Sender=ReviewHandRecordsCmd  then
    begin
      reviewmode1:=1
    end else
    if Sender=FollowHandRecordsCmd  then
    begin
      reviewmode2:=1;
      FreeBid:=False;
      FreePlayLabelPtr^.Visible:=False;
      pmode:=1;
      setplayer;
    end;

    GuideHelpFile:=ExtractFileBody(filename)+'.CHM';
    GuideHtmlFile:=ExtractFileBody(filename)+'.HTM';
    if FileExists(GuideHelpFile) then GuideFlag:=1 else
    if FileExists(GuideHtmlFile) then GuideFlag:=2 else
    begin
      GuideHtmlFile:=ExtractFileBody(filename)+'.HTML';
      if FileExists(GuideHtmlFile) then GuideFlag:=2
                                   else GuideFlag:=0;
    end;

    StartNextSession2;

   end else
   begin
    ClearHand;
    ClearPlay;
    ClearTrick;
    ClearContract;
    MainMenuEnabled;
   end;
 end;
 EXIT:
end;

procedure TFormMain.PlayHandRecordsCmdClick(Sender: TObject);
var
 i:          integer;
 filename:   char255;
label EXIT;
begin
 if AppProcessMessages then  goto EXIT;
 if AutomaticRecording=1  then  SaveLastHandRecord;

 if NetConnected then
 begin
   filename:=NetDir+'DBP_'+schr[NetYourSide]+'.REC';
 end else
 begin
   if LocalizationCode=2  then
   begin
     OpenHandDialog.Filter:='Fichier de donnes enregistrées(*.rec)|*.rec';
     OpenHandDialog.Title :='Fichier de donnes enregistrées';
   end else
   begin
     OpenHandDialog.Filter:='Hand record files(*.rec)|*.rec';
     OpenHandDialog.Title :='Hand Record File';
   end;
   if not OpenHandDialog.Execute  then  goto EXIT;
   OpenHandDialog.InitialDir:='';
   filename:=OpenHandDialog.FileName;
 end;

 StartNextSession1;
 if NetConnected  then DilgTscr.Show
                  else DilgTscr.ShowModal;
 LoadHandRecords(filename);

 if cmerr=0  then
 begin
   dealtype    :=1;
   if teammatchscore=0  then  TEAMMODE_:=1   {1: IMP mode}
                        else  TEAMMODE_:=0;  {0: Match Point Mode}

   handfile := filename;
   ndeal    := NDEALT_;

   reviewmode3:=1;
   teammatch  :=1;
   for  i := 1 to ndeal do
   begin
     sbyold[i]    := sby[i];
     sptsold[i]   := spts[i];
     smdold[i]    := smd[i];
     scntold[i]   := scnt[i];
     sby[i]       := 4;
     spts[i]      := 0;
     smd[i]       := 0;
     scnt[i]      := '    ';
     PlayedMark[i]:= 0;
   end;

   if not NetConnected  then
   begin
    GuideHelpFile:=ExtractFileBody(filename)+'.CHM';
    GuideHtmlFile:=ExtractFileBody(filename)+'.HTM';
    if FileExists(GuideHelpFile) then GuideFlag:=1 else
    if FileExists(GuideHtmlFile) then GuideFlag:=2 else
    begin
      GuideHtmlFile:=ExtractFileBody(filename)+'.HTML';
      if FileExists(GuideHtmlFile) then GuideFlag:=2
                                   else GuideFlag:=0;
    end;
   end;

   StartNetSession;
   StartNextSession2;
   if NetConnected  then DilgTscr.SetFocus;

 end else
 begin
   ClearHand;
   ClearPlay;
   ClearTrick;
   ClearContract;
   MainMenuEnabled;
 end;

 EXIT:
end;

procedure TFormMain.DealAutomatically2Click(Sender: TObject);
begin
 if not AppProcessMessages then
 begin
   if AutomaticRecording=1  then  SaveLastHandRecord;
   DealAutomatically;
   Start2TeamMatch;
   DisplayMode;
 end;
end;

procedure TFormMain.DealConditionally2Click(Sender: TObject);
begin
 if not AppProcessMessages then
 begin
   if AutomaticRecording=1  then  SaveLastHandRecord;
   if DealConditionally  then
   begin
     Start2TeamMatch;
     DisplayMode;
   end;
 end;
end;

procedure TFormMain.LoadHandFromFile2Click(Sender: TObject);
var
 filename:    char255;
 b:           char255;
 c:           char255;
 extension:   char4;

label EXIT;
begin
 if AppProcessMessages then  goto EXIT;
 if AutomaticRecording=1  then  SaveLastHandRecord;

 OpenHandDialog.FilterIndex :=1;
 if LocalizationCode=2  then
 begin
   OpenHandDialog.Filter:='Fichier de donnes (*.hnd)|*.hnd';
   OpenHandDialog.Title :='Fichier de donnes';
 end else
 begin
   OpenHandDialog.Filter:='Hand files (*.hnd)|*.hnd';
   OpenHandDialog.Title :='Hand File';
 end;
 if OpenHandDialog.Execute  then
 begin
   OpenHandDialog.InitialDir:='';
   st:=-1;
   filename:=OpenHandDialog.FileName;
   fileextension(filename,b,c,extension);
   handload(filename, BoardNo, 1, 0);

   if cmerr=0  then
   begin
    dealtype    :=1;
    StartNextSession1;
    handfile := filename;
    ndeal    := NDEALT_;
    StartNextSession2;
    Start2TeamMatch;
    DisplayMode;
   end else
   begin
    ClearHand;
    ClearPlay;
    ClearTrick;
    ClearContract;
    MainMenuEnabled;
   end;
 end;
 EXIT:
end;

procedure TFormMain.ContinuationOfTheLastSessionCmdClick(Sender: TObject);
var
 f:          TextFile;
 a:          char255;
 n1:         char255;
 i, err:     integer;

label ERREXIT, EXIT;
begin
 if AppProcessMessages then  goto EXIT;
 if CroomStat<>0    then  goto EXIT;

 st:=-1;
 handload(bidpath+'CLOSED.HND', BoardNo, 1, 0);

 if cmerr<>0  then  goto  ERREXIT;

 dealtype    :=1;
 StartNextSession1;
 handfile := bidpath+'CLOSED.HND';
 ndeal    := NDEALT_;
 StartNextSession2;

 teammatch :=1;

 {$I-}
 AssignFile(f,bidpath+'LASTSESS.2LG');
 Reset(f);
 {$I+}
 if ioresult<>0  then
 begin
   SoundEffect(6);
   StrPCopy(Mes,bidpath+'LASTSESS.2LG'+v4);
   Application.MessageBox(Mes,zError,MB_OK+MB_ICONSTOP);
   goto  ERREXIT;
 end;

 readln(f,a);
 if copy(a,4,14)='Board-a-Match1'  then  teammatchscore:=1  else
 if copy(a,4,14)='Board-a-Match2'  then  teammatchscore:=2
                                   else  teammatchscore:=0;
 if teammatchscore=0  then  TEAMMODE_:=1   {1: IMP mode}
                      else  TEAMMODE_:=0;  {0: Match Point Mode}

 geteffchar(copy(a,1,2),n1);
 Val(n1,i,err);
 if i<>ndeal  then
 begin
   SoundEffect(6);
   StrPCopy(Mes,bidpath+'LASTSESS.2LG'+v6);
   Application.MessageBox(Mes,zError,MB_OK+MB_ICONSTOP);
   goto  ERREXIT;
 end;

 dealno:=0;
 for i:=1 to ndeal  do
 begin
   if eof(f) then
   begin
     SoundEffect(6);
     StrPCopy(Mes,bidpath+'LASTSESS.2LG'+v6);
     Application.MessageBox(Mes,zError,MB_OK+MB_ICONSTOP);
     goto  ERREXIT;
   end;

   readln(f,a);

   scnt[i]:=copy(a,1,4);
   if scnt[i]<>'    '  then
   begin
     Val(copy(a,6,1),sby[i],err);
     geteffchar(copy(a,8,2),n1);
     Val(n1,smd[i],err);
     geteffchar(copy(a,11,5),n1);
     Val(n1,spts[i],err);
     if i<> ndeal  then  dealno:=i
                   else  dealno:=0;
   end;

   scntold[i]:=copy(a,21,4);
   Val(copy(a,26,1),sbyold[i],err);
   geteffchar(copy(a,28,2),n1);
   Val(n1,smdold[i],err);
   geteffchar(copy(a,31,5),n1);
   Val(n1,sptsold[i],err);
 end;

 CloseFile(f);
 DisplayMode;
 goto EXIT;

 ERREXIT:
 ClearHand;
 ClearPlay;
 ClearTrick;
 ClearContract;

 EXIT:
 MainMenuEnabled;
end;

procedure TFormMain.ExitCmdClick(Sender: TObject);
begin
 if not AppProcessMessages then Close;
end;


{*** [Record] ***}

procedure TFormMain.AboutThisSessionCmdClick(Sender: TObject);
begin
 if not AppProcessMessages then
 begin
   DilgSess:=TDilgSess.Create(Application);
   DilgSess.ShowModal;
   DilgSess.Release;
 end;
end;

procedure TFormMain.SaveHandsCmdClick(Sender: TObject);
begin
 if not AppProcessMessages then
 begin
   DilgSvHn:=TDilgSvHn.Create(Application);
   DilgSvHn.BitBtn1.Visible:=True;  {Save...}
   DilgSvHn.BitBtn5.Visible:=False; {Print...}
   if LocalizationCode=2  then  DilgSvHn.Caption:='Enregistrer les donnes'
                          else  DilgSvHn.Caption:='Save Hands';
   DilgSvHn.CheckBox33.Visible:=True;  {Renumber option}
   DilgSvHn.CheckBox34.Visible:=False;  {Print Comments}
   DilgSvHn.ShowModal;
   DilgSvHn.Release;
 end;
end;

procedure TFormMain.SaveHandRecordsCmdClick(Sender: TObject);
begin
 if not AppProcessMessages then
 begin
   DilgSvPr:=TDilgSvPr.Create(Application);
   DilgSvPr.BitBtn1.Visible:=True;  {Save...}
   DilgSvPr.BitBtn5.Visible:=False; {Print...}
   DilgSvPr.BitBtn6.Visible:=False; {View...}
   DilgSvPr.CheckBox34.Visible:=False;  {Print Comments}
   if LocalizationCode=2  then  DilgSvPr.Caption:='Enregistrer les donnes jouées'
                          else  DilgSvPr.Caption:='Save Hand Records';
   DilgSvPr.ShowModal;
   DilgSvPr.Release;
 end;
end;

procedure TFormMain.ViewHandRecordsCmdClick(Sender: TObject);
begin
 if not AppProcessMessages then
 begin
   DilgSvPr:=TDilgSvPr.Create(Application);
   DilgSvPr.BitBtn1.Visible:=False;  {Save...}
   DilgSvPr.BitBtn5.Visible:=False;  {Print...}
   DilgSvPr.BitBtn6.Visible:=True;   {View...}
   DilgSvPr.CheckBox34.Visible:=False;  {Print Comments}
   if LocalizationCode=2  then  DilgSvPr.Caption:='Voir les donnes jouées'
                          else  DilgSvPr.Caption:='View Hand Records';
   DilgSvPr.ShowModal;
   DilgSvPr.Release;
 end;
end;

procedure TFormMain.WLTABLECacheOffCmdClick(Sender: TObject);
begin
  if WLTABLECacheOffCmd.Checked then  WLTABLECacheOffCmd.Checked:=False
                                else  WLTABLECacheOffCmd.Checked:=True;
  if WLTABLECacheOffCmd.Checked then  WLTABLECACHEOFF_:=1
                                else  WLTABLECACHEOFF_:=0;

end;

procedure TFormMain.x2SamplesCmdClick(Sender: TObject);
begin
  if x2SamplesCmd.Checked then  x2SamplesCmd.Checked:=False
                          else  x2SamplesCmd.Checked:=True;
  if x2SamplesCmd.Checked then  x2SAMPLES_:=1
                          else  x2SAMPLES_:=0;
end;

procedure TFormMain.PrintHandsCmdClick(Sender: TObject);
begin
 if not AppProcessMessages then
 begin
   DilgSvHn:=TDilgSvHn.Create(Application);
   DilgSvHn.BitBtn1.Visible:=False;  {Save...}
   DilgSvHn.BitBtn5.Visible:=True;   {Print...}
   if LocalizationCode=2  then  DilgSvHn.Caption:='Imprimer les donnes'
                          else  DilgSvHn.Caption:='Print Hands';
   DilgSvHn.CheckBox33.Visible:=False; {Renumber option}
   DilgSvHn.CheckBox34.Visible:=True;  {Print Comments}
   DilgSvHn.ShowModal;
   DilgSvHn.Release;
 end;
end;

procedure TFormMain.PrintHandRecordsCmdClick(Sender: TObject);
begin
 if not AppProcessMessages then
 begin
   DilgSvPr:=TDilgSvPr.Create(Application);
   DilgSvPr.BitBtn1.Visible:=False;  {Save...}
   DilgSvPr.BitBtn5.Visible:=True;   {Print...}
   DilgSvPr.BitBtn6.Visible:=False;  {View...}
   DilgSvPr.CheckBox34.Visible:=True;  {Print Comments}
   if LocalizationCode=2  then  DilgSvPr.Caption:='Imprimer les donnes jouées'
                          else  DilgSvPr.Caption:='Print Hand Records';
   DilgSvPr.ShowModal;
   DilgSvPr.Release;
 end;
end;

procedure TFormMain.PrinterSetupCmdClick(Sender: TObject);
begin
 if not AppProcessMessages then  PrinterSetupDialog1.Execute;
end;


{*** [Actions] ***}

procedure TFormMain.HintCmdClick(Sender: TObject);
var
 cntrctw:			  ContractType;
 bidw, pcardw:			  BidCardType;
 i, bfunc, declsw, altw, eotw,
 opsidew, nxtsgnw, illg,
 pfunc, psidew, wsidew, win0w,
 lose0w, clmflgw:                integer;

label  EXIT;

begin
 if AppProcessMessages then  goto EXIT;

 if retract<>0  then  goto EXIT;
 if ((st=1) and (nextbid<>1)) or
    ((st=2) and (nextplay<>1)) then  goto EXIT;

 thinkingon;

 if st=1  then
 begin
   for i := 0 to 3 do
   begin
     if ((player[i]=0) or (player[i]=3))  then  PERSON_[i]:=0
                                          else  PERSON_[i]:=1;
     if (RegardNSasComputer=1) and (i<=1) then  PERSON_[i]:=0;
     if (RegardEWasComputer=1) and (i>=2) then  PERSON_[i]:=0;
   end;

   if (cside=0) or (cside=1)  then
   begin
     for i := 0 to 6 do  DBLVL_[i]  := dblvl[blevelns,i];
     for i := 0 to 7 do  LEVTBL1_[i]:= levtbl1[blevelns,i];
     for i := 0 to 7 do  LEVTBL2_[i]:= levtbl2[blevelns,i];
     BLEVEL_ := blevelns;
   end else
   begin
     for i := 0 to 6 do  DBLVL_[i]  := dblvl[blevelew,i];
     for i := 0 to 7 do  LEVTBL1_[i]:= levtbl1[blevelew,i];
     for i := 0 to 7 do  LEVTBL2_[i]:= levtbl2[blevelew,i];
     BLEVEL_ := blevelew;
   end;

   bfunc:=0;
   bidw:='   ';
   eotw:=eot;
   nxtsgnw:=nxtsgn;
   opsidew:=opside;
   HINT_:=1;
   bidpr ( bfunc, bidw, illg, declsw, cntrctw, altw, eotw,
           nxtsgnw, opsidew );
   thinkingoff;

   SoundEffect(5);
   if bidw='P  '  then
   begin
     StrPCopy(Mes,v180+SymPass[SymbolNo]);
     Application.MessageBox(Mes,zInfo,MB_OK+MB_ICONINFORMATION);
   end else
   begin
     for i:=0 to 4 do
       if copy(String(bidw),2,2)=SymSuit[0,i]  then
       begin
         bidw:=copy(bidw,1,1)+BidCardType(SymSuit[SymbolNo,i]);
         break;
       end;
     StrPCopy(Mes,v180+String(bidw));
     Application.MessageBox(Mes,zInfo,MB_OK+MB_ICONINFORMATION);
   end;
 end else

 if st=2  then
 begin
   for  i := 0 to 3 do    handw[i] := String(hand[cside,i]);
   pfunc:=1;
   pcardw:='   ';
   psidew:=0; { Need this for avoiding range check error (at the top of play(), P_SIDE_:=pside) }
   play ( hand, pcardw, pfunc, psidew, wsidew, win0w, lose0w, clmflgw, illg );
   thinkingoff;

   for  i := 0 to 3 do    hand[cside,i] := ShortString(handw[i]);

   for i:=0 to 3 do
     if copy(String(pcardw),1,1)=copy(SymSuit[0,i],1,1)  then
     begin
       pcardw:=copy(BidCardType(SymSuit[SymbolNo,i]),1,1)+copy(pcardw,2,2);
       break;
     end;
   for i:=0 to 4 do
     if copy(pcardw,2,1)=SymCard[0,i]  then
     begin
       pcardw:=copy(pcardw,1,1)+SymCard[SymbolNo,i]+copy(pcardw,3,1);
       break;
     end;

   SoundEffect(5);
   StrPCopy(Mes,v181+String(pcardw));
   Application.MessageBox(Mes,zInfo,MB_OK+MB_ICONINFORMATION);
 end;

 if (st=1) and (nbid>1) then  {If nbid=1 then treat as simply replay}
 begin
   retract:=2;
   retracttrk:=nbid;
 end else
 if (st=2) and ((trkno>1) or (turn>1)) then  {If trkno=1 and turn=1 then }
 begin                                       {treat as simply replay}
   retract:=2;
   retracttrk :=trkno;
   retractturn:=turn;
 end;

 if retract=2  then
 begin
   pmodesave:=pmode;
   pmode:=3;
   for i:=0 to 3 do
   begin
     playersave[i]:= player[i];
     player[i]:= 1;
   end;
 end;

 if st=1  then
 begin
   BidInitialize;
   if (nextbid=0) or (retract=2)  then
   begin
     TimerPtr^.Enabled:=True;
     TimerPtr^.Interval:=5;
   end;
 end else
 begin
   PlayInitialize;
   TimerPtr^.Enabled:=True;
   TimerPtr^.Interval:=5;
 end;

 EXIT:
end;

procedure TFormMain.HintBtnClick(Sender: TObject);
begin
  if HintBtn.Font.Color=clBlack then  HintCmdClick(Sender);
end;

procedure TFormMain.UndoCmdClick(Sender: TObject);
var
 i, j:  integer;
label  EXIT;

begin
 if AppProcessMessages then  goto EXIT;
 if retract<>0  then  goto EXIT;
 if st=1  then
 begin
   if (pmode=1) or (pmode=2)
               then  retracttrk:=nbid-nbidp-1
               else  retracttrk:=nbid-4;
 end else
 begin
   ClearPlay;
   ClearHand;
   if trkno<=13  then
   begin
     if (player[0]=0) and (player[1]=0) and (player[2]=0) and (player[3]=0) then
     begin
       retracttrk:=trkno-2;
       if retracttrk<0  then  retracttrk:=0;
       ContinueBtnPtr^.Visible :=False;
       ButtonBorderPtr^.Visible:=False;
     end else
     if  personplay=0 then  retracttrk:=trkno-1
                      else  retracttrk:=trkno;

     if retracttrk>0  then  CardTrickPtr[retracttrk]^.Visible:=False;
     if retracttrk<13 then  CardTrickPtr[retracttrk+1]^.Visible:=False;
   end else
   begin
     retracttrk:=12;
     CardTrickPtr[retracttrk]^.Visible:=False;
     CardTrickPtr[retracttrk+1]^.Visible:=False;
   end;
 end;

 if retracttrk>1  then   {If retracttrk=<1 then treat as simply replay}
 begin
   retract:=1;
   pmodesave:=pmode;
   pmode:=3;
   for i:=0 to 3 do
   begin
     playersave[i]:= player[i];
     player[i]:= 1;
   end;
 end;

 if st=1  then
 begin
   BidInitialize;
   if (nextbid=0) or (retract=1)  then
   begin
     TimerPtr^.Enabled:=True;
     TimerPtr^.Interval:=5;
   end;
 end else
 begin
   for  i := 0 to 3 do    { Recover PSUITMN_ : PSUITMN_ is updated in asmPlay  }
     for  j := 0 to 3 do  {                    Lead suit vs NT promises 3-card }
     begin
       PSUITMN_[j,i]:=psuitmn[i,j,dealno];
       PSUITMX_[j,i]:=psuitmx[i,j,dealno];
     end;
   PlayInitialize;
   TimerPtr^.Enabled:=True;
   TimerPtr^.Interval:=5;
 end;
 EXIT:
end;

procedure TFormMain.UndoBtnClick(Sender: TObject);
begin
  if UndoBtn.Font.Color=clBlack then  UndoCmdClick(Sender);
end;

procedure TFormMain.ReviewAuctionCmdClick(Sender: TObject);
begin
 if not AppProcessMessages then
 begin
   DilgVauc.Close;
   if StayBottom=1  then  DilgVauc.FormStyle:=fsStayOnTop
                    else  DilgVauc.FormStyle:=fsNormal;
   DilgVauc.Show;
 end;
end;

procedure TFormMain.ReviewAuctionBtnClick(Sender: TObject);
begin
  if ReviewAuctionBtn.Font.Color=clBlack then  ReviewAuctionCmdClick(Sender);
end;

procedure TFormMain.ReviewPlayCmdClick(Sender: TObject);
begin
 if not AppProcessMessages then
 begin
   DilgVpla.Close;
   if StayBottom=1  then  DilgVpla.FormStyle:=fsStayOnTop
                    else  DilgVpla.FormStyle:=fsNormal;
   DilgVpla.Show;
 end;
end;

procedure TFormMain.RobotCmdClick(Sender: TObject);
begin
 if po <> nil then
   HtmlHelp(0,PChar(HTMLHelpFile+'::/mi0100.html'),HH_DISPLAY_TOPIC,0);
end;

procedure TFormMain.ReviewPlayBtnClick(Sender: TObject);
begin
  if ReviewPlayBtn.Font.Color=clBlack then  ReviewPlayCmdClick(Sender);
end;

procedure TFormMain.ClaimCmdClick(Sender: TObject);
label
 EXIT;

begin
 if AppProcessMessages then  goto EXIT;
 if BlockClaim=1       then  goto EXIT;
 BlockClaim:=1;

{*** LAN Play ***}

 if pmode=2 then
 begin
   NetWriteFile('DBP_CLM.REQ', '');
   goto EXIT;
 end;

{*** Stand Alone Play ***}

{ Check Claim only when computer pair exists }

 if ((player[0]+player[1]=0) or (player[2]+player[3] =0))  and
    (
     (win0<>0) or ((turn=1) and (lose0<>(15-trkno))) or
                  ((turn<>1) and (lose0<>(14-trkno)))
    ) then
 begin
   SoundEffect(5);
   StrPCopy(Mes,v262);
   Application.MessageBox(Mes,zInfo,MB_OK+MB_ICONINFORMATION);
   BlockClaim:= 0;
 end else
 begin
   clmflg:=1;
   PlayLoop;
 end;

 EXIT:
end;

procedure TFormMain.ClaimBtnClick(Sender: TObject);
begin
  if ClaimBtn.Font.Color=clBlack then  ClaimCmdClick(Sender);
end;

procedure TFormMain.ConcedeCmdClick(Sender: TObject);
label
 EXIT;
begin
 if AppProcessMessages then  goto EXIT;
 if BlockClaim=1       then  goto EXIT;
 BlockClaim:=1;

{*** LAN Play ***}

 if pmode=2 then
 begin
   NetWriteFile('DBP_CON.REQ', '');
   goto EXIT;
 end;

{*** Stand Alone Play ***}

 if ((player[0]+player[1]=0) or (player[2]+player[3] =0))  and
    (
     ((turn=1)  and ((lose0<>1) or (win0<>(14-trkno)))) or
     ((turn<>1) and ((lose0<>0) or (win0<>(14-trkno))))
    ) then
 begin
   SoundEffect(5);
   StrPCopy(Mes,v262a);
   Application.MessageBox(Mes,zInfo,MB_OK+MB_ICONINFORMATION);
   BlockClaim:= 0;
 end else
 begin
   clmflg:=2;
   PlayLoop;
 end;

 EXIT:
end;

procedure TFormMain.ConcedeBtnClick(Sender: TObject);
begin
  if ConcedeBtn.Font.Color=clBlack then  ConcedeCmdClick(Sender);
end;

procedure TFormMain.RebidCmdClick(Sender: TObject);
var
 a:  string;
label  EXIT;
begin
 if AppProcessMessages then  goto EXIT;

 if (pmode=2) and NetPlayOpened then
 begin
   a:=IntToStr(dealno);
   if Length(a)=1  then  a:=' '+a;
   if a[1]=' ' then  a[1]:='0';
   NetSendCommand('SelectBoard'+a);
 end;

 if st>=1  then    {This condition needed when LAN play}
 begin
   st:=1;
   ClearButton;
   ManualContract:=0;
   MainMenuEnabled;

   if reviewmode2=1 then
   begin
     FreeBid:=False;
     FreePlayLabelPtr^.Visible:=False;
   end;
   BidInitialize;
   if (nextbid=0) or (reviewmode1=1) then
   begin
    TimerPtr^.Enabled:=True;
    TimerPtr^.Interval:=5;
   end;
 end;
 EXIT:
end;

procedure TFormMain.RebidBtnClick(Sender: TObject);
begin
  if RebidBtn.Font.Color=clBlack then  RebidCmdClick(Sender);
end;

procedure TFormMain.ReplayCmdClick(Sender: TObject);
var
  i, j:     integer;
label EXIT;
begin
 if AppProcessMessages then  goto EXIT;
{
 if (pmode=2) and NetPlayOpened then NetSendCommand('Replay');
}
 if st=2  then    {This condition needed when LAN play}
 begin
   ClearTrick;
   ClearPlay;
   ClearHand;
   ClearButton;

   if (reviewmode2=1) and FreeBid  then
   begin
     FreePlay:=True;
     FreePlayLabelPtr^.Caption:=z130;
     FreePlayLabelPtr^.Visible:=True;
   end else
   begin
     FreePlay:=False;
     FreePlayLabelPtr^.Visible:=False;
   end;
   for  i := 0 to 3 do    { Recover PSUITMN_ : PSUITMN_ is updated in asmPlay  }
     for  j := 0 to 3 do  {                    Lead suit vs NT promises 3-card }
     begin
       PSUITMN_[j,i]:=psuitmn[i,j,dealno];
       PSUITMX_[j,i]:=psuitmx[i,j,dealno];
     end;
   PlayInitialize;
   TimerPtr^.Enabled:=True;
   TimerPtr^.Interval:=5;
 end;
 EXIT:
end;

procedure TFormMain.ReplayBtnClick(Sender: TObject);
begin
  if ReplayBtn.Font.Color=clBlack then  ReplayCmdClick(Sender);
end;

procedure TFormMain.NextBoardCmdClick(Sender: TObject);
var
 a:  string;
label EXIT;
begin
 if AppProcessMessages then  goto EXIT;

 if (pmode=2) and NetPlayOpened then
 begin
   a:=IntToStr(dealno+1);
   if Length(a)=1  then  a:=' '+a;
   if a[1]=' ' then  a[1]:='0';
   NetSendCommand('SelectBoard'+a);
 end;
 ClearButton;
 GetNextBoard;
 MainMenuEnabled;
 EXIT:
end;

procedure TFormMain.NextBoardBtnClick(Sender: TObject);
begin
  if NextBoardBtn.Font.Color=clBlack then  NextBoardCmdClick(Sender);
end;

procedure TFormMain.SelectBoardCmdClick(Sender: TObject);
var
 a:  string;
label EXIT;
begin
 if AppProcessMessages then  goto EXIT;

 DilgSbrd:=TDilgSbrd.Create(Application);
 DilgSbrd.ShowModal;
 DilgSbrd.Release;
 if SelectedBoard<>0  then
 begin
   a:=IntToStr(SelectedBoard);
   if Length(a)=1  then  a:=' '+a;
   if a[1]=' ' then  a[1]:='0';
   if (pmode=2) and NetPlayOpened then  NetSendCommand('SelectBoard'+a);

   dealno:=SelectedBoard-1;
   ClearButton;
   GetNextBoard;
   MainMenuEnabled;
 end;
 EXIT:
end;

procedure TFormMain.SelectBoardBtnClick(Sender: TObject);
begin
  if SelectBoardBtn.Font.Color=clBlack then  SelectBoardCmdClick(Sender);
end;

procedure TFormMain.CancelAndExposeCmdClick(Sender: TObject);
label EXIT;
begin
 if AppProcessMessages then  goto EXIT;
{
 if (pmode=2) and NetPlayOpened then NetSendCommand('CancelAndExpose');
}
 HandExpose;
 EXIT:
end;

procedure TFormMain.CancelAndExposeBtnClick(Sender: TObject);
begin
  if CancelAndExposeBtn.Font.Color=clBlack then  CancelAndExposeCmdClick(Sender);
end;

procedure TFormMain.SetContractCmdClick(Sender: TObject);
label EXIT;
begin
 if AppProcessMessages then  goto EXIT;

 DilgCont:=TDilgCont.Create(Application);
 DilgCont.ShowModal;
 DilgCont.Release;
 if Dialog1OK  then
 begin
   ManualContract:=1;
   ClearButton;
   BidInitialize;
   BidLoop;
 end;
 EXIT:
end;


{*** [Score] ***}

procedure TFormMain.LastBoardCmdClick(Sender: TObject);
begin
 if not AppProcessMessages then
 begin
   if StayBottom=1  then  FormSc.FormStyle:=fsStayOnTop
                    else  FormSc.FormStyle:=fsNormal;
   FormSc.WindowState:=wsNormal;
   FormSc.Show;
 end;
end;

procedure TFormMain.PrivateScoreCmdClick(Sender: TObject);
label EXIT;
begin
 if AppProcessMessages then  goto EXIT;
 if (teammatch=1) or (PBNmode=2)  then
 begin
  PrivateScore2(1);
 end else
 if (teamfilemode=1) or (PBNmode=3)  then
 begin
  if ScreenSizeReal=0  then
  begin
    PrivateScore2(1);
    PrivateScore3(1);
  end else
  begin
    PrivateScore4(1);
  end;
 end else
 begin
  PrivateScore1(1);
 end;
 EXIT:
end;

procedure TFormMain.TravelingScoreCmdClick(Sender: TObject);
begin
 if not AppProcessMessages then
 begin
   if  sby[dealno]=4  then
   begin
     SoundEffect(5);
     StrPCopy(Mes,v355);
     Application.MessageBox(Mes,zWarn,MB_OK+MB_ICONEXCLAMATION);
   end else
   begin
     TravelingScore(1);
   end;
 end;
end;

procedure TFormMain.RankingSheetCmdClick(Sender: TObject);
begin
 if not AppProcessMessages then  RankingSheet(1);
end;

procedure TFormMain.ViewClosedRoomPlayCmdClick(Sender: TObject);
label EXIT;
begin
 if AppProcessMessages then  goto EXIT;
 DilgScrm:=TDilgScrm.Create(Application);
 DilgScrm.ShowModal;
 DilgScrm.Release;
 if SelectedBoard<>0  then
 begin
   if  sby[SelectedBoard]=4  then
   begin
     if ShowClosedInfo=1 then
     begin
       SoundEffect(5);
       DilgCinf:=TDilgCinf.Create(Application);
       DilgCinf.ShowModal;
       DilgCinf.Release;
     end else
     begin
       ShowClosedYesNo:=1;
     end;
     if ShowClosedYesNo=1  then
     begin
       ViewDealNo:=SelectedBoard;
       ViewClosedRoomPlay;
     end;
   end else
   begin
     ViewDealNo:=SelectedBoard;
     ViewClosedRoomPlay;
   end;
 end;
 EXIT:
end;

procedure TFormMain.OriginalScoreCmdClick(Sender: TObject);
begin
 if not AppProcessMessages then
 begin
   if (teamfilemode=1) or (PBNmode=3)  then  OriginalScore1(1)
                                       else  OriginalScore2(1);
 end;
end;


{*** [Bidding] ***}

procedure TFormMain.ConventionCardCmdClick(Sender: TObject);
begin
 if not AppProcessMessages then
 begin
   if StayBottom=1  then  FormConv.FormStyle:=fsStayOnTop
                    else  FormConv.FormStyle:=fsNormal;
   FormConv.WindowState:=wsNormal;
   FormConv.Show;
 end;
end;

procedure TFormMain.SummaryCmdClick(Sender: TObject);
begin
 if not AppProcessMessages then
 begin
   if StayBottom=1  then  FormSumm.FormStyle:=fsStayOnTop
                    else  FormSumm.FormStyle:=fsNormal;
   FormSumm.WindowState:=wsNormal;
   FormSumm.Show;
 end;
end;

procedure TFormMain.BiddingInformationBoxCmdClick(Sender: TObject);
begin
 if not AppProcessMessages then
 begin
   if StayBottom=1  then  FormInfo.FormStyle:=fsStayOnTop
                    else  FormInfo.FormStyle:=fsNormal;
   FormInfo.WindowState:=wsNormal;
   FormInfo.Show;
 end;
end;

procedure TFormMain.NextBiddingRulesCmdClick(Sender: TObject);
begin
  if StayBottom=1  then  FormNbid.FormStyle:=fsStayOnTop
                   else  FormNbid.FormStyle:=fsNormal;
  FormNbid.WindowState:=wsNormal;
  FormNbid.Show;
end;

procedure TFormMain.BiddingSystemBrowserCmdClick(Sender: TObject);
begin
 if not AppProcessMessages then
 begin
   if StayBottom=1  then  FormBrow.FormStyle:=fsStayOnTop
                    else  FormBrow.FormStyle:=fsNormal;
   FormBrow.WindowState:=wsNormal;
   FormBrow.Show;
 end;
end;

procedure TFormMain.HowtoChangeBiddingSystemCmdClick(Sender: TObject);
begin
 if po <> nil then
   HtmlHelp(0,PChar(HTMLHelpFile+'::/st0020.html'),HH_DISPLAY_TOPIC,0);
end;


procedure TFormMain.HPLAYCacheOffCmdClick(Sender: TObject);
begin
  if HPLAYCacheOffCmd.Checked then  HPLAYCacheOffCmd.Checked:=False
                              else  HPLAYCacheOffCmd.Checked:=True;
  if HPLAYCacheOffCmd.Checked then  HPLAYCACHEOFF_:=1
                              else  HPLAYCACHEOFF_:=0;
end;

{*** [Options] ***}

procedure TFormMain.PlayerModeCmdClick(Sender: TObject);
label  EXIT;
begin
 if AppProcessMessages then  goto EXIT;

 DilgPmod:=TDilgPmod.Create(Application);
 DilgPmod.ShowModal;
 DilgPmod.Release;
 if Dialog1OK  then
 begin
   setplayer;
   DisplayMode;
   ClearHand;
   MainMenuEnabled;
   if st<=0  then  goto EXIT;
   DisplayHand;
   if PlayStartBtnPtr^.Visible then goto EXIT;
   if AuctionStartBtnPtr^.Visible then goto EXIT;

   if (st=1) and (nextbid<>4)   then
   begin
     if (pmode=1) or (pmode=2) or (pmode=3)
                  then begin
                         ContinueBtnPtr^.Visible:=False;
                         ButtonBorderPtr^.Visible:=False;
                       end;
     if (pmode=0) or (pmode=4)
                  then ClearBidBtnPanel
                  else DisplayBidBtnPanel;
     if pmode=4   then nextbid:=0
                  else nextbid:=player[cside];
     if nextbid=0  then  Timer1Process;
   end else
   if (st=2) and (nextplay<>4)  then
   begin
     if pmode<>0  then
       if ContinueBtnPtr^.Visible then
       begin
         ContinueBtnPtr^.Visible:=False;
         ButtonBorderPtr^.Visible:=False;
         ClearPlay;
       end;
     if pmode=4   then  ReplayCmdClick(Sender);
     if trkno=13  then  nextplay:=0  else
     if  pside<>dummy   then  nextplay:=player[pside]
                        else  nextplay:=player[decls];
     if nextplay=1 then DisplayCardSelectionMark
                   else CardSelectMarkPtr^.Visible:=False;
     CardSelectMarkPtr^.Update;
     if turn=1      then  DisplayLeadSide;
     if nextplay=0  then  Timer1Process;
   end;
 end;
 EXIT:
end;

procedure TFormMain.ChangeSeatCmdClick(Sender: TObject);
label  EXIT;
begin
 if AppProcessMessages then  goto EXIT;

 DilgSeat:=TDilgSeat.Create(Application);
 DilgSeat.ShowModal;
 DilgSeat.Release;
 if not Dialog1OK  then  goto EXIT;

 if SeatNo=person1  then
 begin
   dummychangeflag:=0;
   goto EXIT;
 end;

 ClearHand;
 ClearBid;
 person1:=SeatNo;
 dummychangeflag:=0;
 setplayer;
 DisplaySide;
 DisplayMode;
 if st<0  then  goto EXIT;

 DisplayBoardTitle;

 if PlayStartBtnPtr^.Visible then goto EXIT;
 if AuctionStartBtnPtr^.Visible then goto EXIT;

 if st=0  then  goto EXIT;
 if st=1  then  RebidCmdClick(Sender);
 if st=2  then  ReplayCmdClick(Sender);

 EXIT:
end;

procedure TFormMain.ShowAllHandsCmdClick(Sender: TObject);
begin
 if not AppProcessMessages then
 begin
   if ShowAllHandsCmd.Checked  then
   begin
     ShowAllHandsCmd.Checked:=False;
     dmode:=0;
   end else
   begin
     ShowAllHandsCmd.Checked:=True;
     dmode:=1;
   end;
   ClearHand;
   if  st > 0   then  DisplayHand;
 end;
end;

procedure TFormMain.ShowActionButtonsCmdClick(Sender: TObject);
begin
   if ShowActionButtonsCmd.Checked  then
   begin
     ShowActionButtonsCmd.Checked:=False;
     ShowActionButtons:=0;
   end else
   begin
     ShowActionButtonsCmd.Checked:=True;
     ShowActionButtons:=1;
   end;
   FormResize(Sender);
end;

procedure TFormMain.LevelCmdClick(Sender: TObject);
begin
 if not AppProcessMessages then
 begin
   DilgLevl:=TDilgLevl.Create(Application);
   DilgLevl.ShowModal;
   DilgLevl.Release;
 end;
end;

procedure TFormMain.BiddingAggressivenessCmdClick(Sender: TObject);
begin
 if not AppProcessMessages then
 begin
   DilgAgrs:=TDilgAgrs.Create(Application);
   DilgAgrs.ShowModal;
   DilgAgrs.Release;
 end;
end;

procedure TFormMain.SignalsCmdClick(Sender: TObject);
begin
 if not AppProcessMessages then
 begin
   DilgSign:=TDilgSign.Create(Application);
   DilgSign.ShowModal;
   DilgSign.Release;
 end;
end;

procedure TFormMain.SPLAYCacheOffCmdClick(Sender: TObject);
begin
  if SPLAYCacheOffCmd.Checked then  SPLAYCacheOffCmd.Checked:=False
                              else  SPLAYCacheOffCmd.Checked:=True;
  if SPLAYCacheOffCmd.Checked then  SPLAYCACHEOFF_:=1
                              else  SPLAYCACHEOFF_:=0;
end;

procedure TFormMain.StartFreePlayCmdClick(Sender: TObject);
begin
  FreePlay:=True;
  FreePlayLabelPtr^.Caption:=z130;
  FreePlayLabelPtr^.Visible:=True;
end;

procedure TFormMain.StartFreePlayBtnClick(Sender: TObject);
begin
  if StartFreePlayBtn.Font.Color=clBlack then  StartFreePlayCmdClick(Sender);
end;

procedure TFormMain.ExtendedSignalsCmdClick(Sender: TObject);
begin
 if not AppProcessMessages then
 begin
   DilgESig:=TDilgESig.Create(Application);
   DilgESig.ShowModal;
   DilgESig.Release;
 end;
end;

procedure TFormMain.N2TeamMatchCmdClick(Sender: TObject);
begin
 if not AppProcessMessages then
 begin
   Dilg2tea:=TDilg2tea.Create(Application);
   Dilg2tea.ShowModal;
   Dilg2tea.Release;
 end;
end;

procedure TFormMain.OtherFunctionsCmdClick(Sender: TObject);
begin
 if po <> nil then
   HtmlHelp(0,PChar(HTMLHelpFile+'::/mi0120.html'),HH_DISPLAY_TOPIC,0);
end;

procedure TFormMain.OthersCmdClick(Sender: TObject);
begin
 if not AppProcessMessages then
 begin
   DilgOthr:=TDilgOthr.Create(Application);
   DilgOthr.ShowModal;
   DilgOthr.Release;
 end;
end;

procedure TFormMain.SaveOptionSettingCmdClick(Sender: TObject);
var
  IniFile:  TIniFile;

begin
 IniFile:=TIniFile.Create(ExecDir+'MB.INI');
 with IniFile do
 begin
   WriteInteger(Section1,'YourSeat',person1);
   WriteInteger(Section1,'PlayerMode',pmode);
   WriteInteger(Section1,'ControlNorth',player[0]);
   WriteInteger(Section1,'ControlSouth',player[1]);
   WriteInteger(Section1,'ControlEast', player[2]);
   WriteInteger(Section1,'ControlWest', player[3]);
   WriteInteger(Section1,'HandDisplayMode',dmode);
   WriteInteger(Section1,'ShowCardBack',ShowCardBack);
   WriteInteger(Section1,'PlayLevel',plevel);
   WriteInteger(Section1,'ThreadNumberSetting',ThreadNumberSetting);
   WriteInteger(Section1,'FixRandom',fixedmode);
   WriteInteger(Section1,'DoubleDummyDefense',DoubleDummyDefense);
   WriteInteger(Section1,'DoubleDummyPartner',DoubleDummyPartner);
   WriteInteger(Section1,'PracticeStrategy',PracticeStrategy);
   WriteInteger(Section1,'SpecifyOpeningLead',SpecifyOpeningLead);
   WriteInteger(Section1,'ShowActionButtons',ShowActionButtons);
   WriteInteger(Section1,'BiddingAggressivenessNS',blevelns);
   WriteInteger(Section1,'BiddingAggressivenessEW',blevelew);
   WriteInteger(Section1,'LightPenaltyDouble',LightPenaltyDouble);
   WriteInteger(Section1,'ClosedRoomOptions',CL_options);
   WriteInteger(Section1,'ClosedRoomPlayLevel',CL_plevel);
   WriteInteger(Section1,'ClosedRoomThreadNumberSetting',CL_ThreadNumberSetting);
   WriteInteger(Section1,'ClosedRoomBiddingAggressivenessNS',CL_blevelns);
   WriteInteger(Section1,'ClosedRoomBiddingAggressivenessEW',CL_blevelew);
   WriteString (Section1,'ClosedRoomBiddingSystemNS',CL_bidsysNS);
   WriteString (Section1,'ClosedRoomBiddingSystemEW',CL_bidsysEW);
   WriteInteger(Section1,'Claim',claimsw);
   WriteInteger(Section1,'Concede',concedesw);
   WriteInteger(Section1,'T-10',t10sw);
   WriteInteger(Section1,'Alert',altsw);
   WriteInteger(Section1,'DisplayDuplicateScore',dupscoresw);
   WriteInteger(Section1,'BecomeDeclarer',BecomeDecls);
   WriteInteger(Section1,'TakeDeclarersSeat',TakeDeclsSeat);
   WriteInteger(Section1,'KeyboardPlay',KeyboardPlay);
   WriteInteger(Section1,'StayAtBottom',StayBottom);
   WriteInteger(Section1,'DelayAfterTrick',DelayAfterTrick);
   WriteInteger(Section1,'BidTiming',BidTiming);
   WriteInteger(Section1,'PlayTiming',PlayTiming);
   WriteInteger(Section1,'PairsScoring',PairsScoring);

   WriteInteger(Section3,'LeadFromAKSuitNS',LeadFromAKSuitNS);
   WriteInteger(Section3,'LeadFromAKSuitEW',LeadFromAKSuitEW);
   WriteInteger(Section3,'LeadFromAKNtNS',LeadFromAKNtNS);
   WriteInteger(Section3,'LeadFromAKNtEW',LeadFromAKNtEW);
   WriteInteger(Section3,'LengthLeadSuitNS',LengthLeadSuitNS);
   WriteInteger(Section3,'LengthLeadSuitEW',LengthLeadSuitEW);
   WriteInteger(Section3,'LengthLeadNtNS',LengthLeadNtNS);
   WriteInteger(Section3,'LengthLeadNtEW',LengthLeadNtEW);
   WriteInteger(Section3,'LeadFromxxxSuitNS',LeadFromxxxSuitNS);
   WriteInteger(Section3,'LeadFromxxxSuitEW',LeadFromxxxSuitEW);
   WriteInteger(Section3,'LeadFromxxxNtNS',LeadFromxxxNtNS);
   WriteInteger(Section3,'LeadFromxxxNtEW',LeadFromxxxNtEW);
   WriteInteger(Section3,'LeadFromxxxxSuitNS',LeadFromxxxxSuitNS);
   WriteInteger(Section3,'LeadFromxxxxSuitEW',LeadFromxxxxSuitEW);
   WriteInteger(Section3,'LeadFromxxxxNtNS',LeadFromxxxxNtNS);
   WriteInteger(Section3,'LeadFromxxxxNtEW',LeadFromxxxxNtEW);
   WriteInteger(Section3,'LeadFromxxxxxSuitNS',LeadFromxxxxxSuitNS);
   WriteInteger(Section3,'LeadFromxxxxxSuitEW',LeadFromxxxxxSuitEW);
   WriteInteger(Section3,'LeadFromxxxxxNtNS',LeadFromxxxxxNtNS);
   WriteInteger(Section3,'LeadFromxxxxxNtEW',LeadFromxxxxxNtEW);
   WriteInteger(Section3,'ZeroTwoLeadSuitNS',ZeroTwoLeadSuitNS);
   WriteInteger(Section3,'ZeroTwoLeadSuitEW',ZeroTwoLeadSuitEW);
   WriteInteger(Section3,'ZeroTwoLeadNtNS',ZeroTwoLeadNtNS);
   WriteInteger(Section3,'ZeroTwoLeadNtEW',ZeroTwoLeadNtEW);
   WriteInteger(Section3,'LeadFrom9xxxNS',LeadFrom9xxxNS);
   WriteInteger(Section3,'LeadFrom9xxxEW',LeadFrom9xxxEW);

   WriteInteger(Section3,'CountSignalNS',CountSignalNS);
   WriteInteger(Section3,'CountSignalEW',CountSignalEW);
   WriteInteger(Section3,'UpsideDownAttitudeNS',UpsideDownAttitudeNS);
   WriteInteger(Section3,'UpsideDownAttitudeEW',UpsideDownAttitudeEW);
   WriteInteger(Section3,'UpsideDownCountNS',UpsideDownCountNS);
   WriteInteger(Section3,'UpsideDownCountEW',UpsideDownCountEW);
   WriteInteger(Section3,'TrustHonorLead',TrustHonorLead);
   WriteInteger(Section3,'TrustLengthLead',TrustLengthLead);
   WriteInteger(Section3,'TrustAttitude',TrustAttitude);
   WriteInteger(Section3,'TrustCount',TrustCount);
   WriteInteger(Section3,'TrustLengthLeadNTonly',TrustLengthLeadNTonly);
   WriteInteger(Section3,'TrustSignals',TrustSignals);

   WriteInteger(Section3,'LeadFromAKSuitNS2',LeadFromAKSuitNS2);
   WriteInteger(Section3,'LeadFromAKSuitEW2',LeadFromAKSuitEW2);
   WriteInteger(Section3,'LeadFromAKNtNS2',LeadFromAKNtNS2);
   WriteInteger(Section3,'LeadFromAKNtEW2',LeadFromAKNtEW2);
   WriteInteger(Section3,'LengthLeadSuitNS2',LengthLeadSuitNS2);
   WriteInteger(Section3,'LengthLeadSuitEW2',LengthLeadSuitEW2);
   WriteInteger(Section3,'LengthLeadNtNS2',LengthLeadNtNS2);
   WriteInteger(Section3,'LengthLeadNtEW2',LengthLeadNtEW2);
   WriteInteger(Section3,'LeadFromxxxSuitNS2',LeadFromxxxSuitNS2);
   WriteInteger(Section3,'LeadFromxxxSuitEW2',LeadFromxxxSuitEW2);
   WriteInteger(Section3,'LeadFromxxxNtNS2',LeadFromxxxNtNS2);
   WriteInteger(Section3,'LeadFromxxxNtEW2',LeadFromxxxNtEW2);
   WriteInteger(Section3,'LeadFromxxxxSuitNS2',LeadFromxxxxSuitNS2);
   WriteInteger(Section3,'LeadFromxxxxSuitEW2',LeadFromxxxxSuitEW2);
   WriteInteger(Section3,'LeadFromxxxxNtNS2',LeadFromxxxxNtNS2);
   WriteInteger(Section3,'LeadFromxxxxNtEW2',LeadFromxxxxNtEW2);
   WriteInteger(Section3,'LeadFromxxxxxSuitNS2',LeadFromxxxxxSuitNS2);
   WriteInteger(Section3,'LeadFromxxxxxSuitEW2',LeadFromxxxxxSuitEW2);
   WriteInteger(Section3,'LeadFromxxxxxNtNS2',LeadFromxxxxxNtNS2);
   WriteInteger(Section3,'LeadFromxxxxxNtEW2',LeadFromxxxxxNtEW2);
   WriteInteger(Section3,'ZeroTwoLeadSuitNS2',ZeroTwoLeadSuitNS2);
   WriteInteger(Section3,'ZeroTwoLeadSuitEW2',ZeroTwoLeadSuitEW2);
   WriteInteger(Section3,'ZeroTwoLeadNtNS2',ZeroTwoLeadNtNS2);
   WriteInteger(Section3,'ZeroTwoLeadNtEW2',ZeroTwoLeadNtEW2);
   WriteInteger(Section3,'LeadFrom9xxxNS2',LeadFrom9xxxNS2);
   WriteInteger(Section3,'LeadFrom9xxxEW2',LeadFrom9xxxEW2);

   WriteInteger(Section3,'CountSignalNS2',CountSignalNS2);
   WriteInteger(Section3,'CountSignalEW2',CountSignalEW2);
   WriteInteger(Section3,'UpsideDownAttitudeNS2',UpsideDownAttitudeNS2);
   WriteInteger(Section3,'UpsideDownAttitudeEW2',UpsideDownAttitudeEW2);
   WriteInteger(Section3,'UpsideDownCountNS2',UpsideDownCountNS2);
   WriteInteger(Section3,'UpsideDownCountEW2',UpsideDownCountEW2);
   WriteInteger(Section3,'TrustHonorLead2',TrustHonorLead2);
   WriteInteger(Section3,'TrustLengthLead2',TrustLengthLead2);
   WriteInteger(Section3,'TrustAttitude2',TrustAttitude2);
   WriteInteger(Section3,'TrustCount2',TrustCount2);

   WriteInteger(Section3,'RusinowLeadSuitNS',RusinowLeadSuitNS);
   WriteInteger(Section3,'RusinowLeadSuitEW',RusinowLeadSuitEW);
   WriteInteger(Section3,'RusinowLeadNtNS',RusinowLeadNtNS);
   WriteInteger(Section3,'RusinowLeadNtEW',RusinowLeadNtEW);
   WriteInteger(Section3,'Lead10SuitNS',Lead10SuitNS);
   WriteInteger(Section3,'Lead10SuitEW',Lead10SuitEW);
   WriteInteger(Section3,'Lead10NtNS',Lead10NtNS);
   WriteInteger(Section3,'Lead10NtEW',Lead10NtEW);
   WriteInteger(Section3,'LeadFromHxxNS',LeadFromHxxNS);
   WriteInteger(Section3,'LeadFromHxxEW',LeadFromHxxEW);
   WriteInteger(Section3,'LenLeadLowestSuitNS',LenLeadLowestSuitNS);
   WriteInteger(Section3,'LenLeadLowestSuitEW',LenLeadLowestSuitEW);
   WriteInteger(Section3,'Treat10AsSmallNS',Treat10AsSmallNS);
   WriteInteger(Section3,'Treat10AsSmallEW',Treat10AsSmallEW);
   WriteInteger(Section3,'Lead2ndIf109NS',Lead2ndIf109NS);
   WriteInteger(Section3,'Lead2ndIf109EW',Lead2ndIf109EW);
   WriteInteger(Section3,'CountSig4RoundNS',CountSig4RoundNS);
   WriteInteger(Section3,'CountSig4RoundEW',CountSig4RoundEW);
   WriteInteger(Section3,'KfromAKvs5LevelNS',KfromAKvs5LevelNS);
   WriteInteger(Section3,'KfromAKvs5LevelEW',KfromAKvs5LevelEW);
   WriteInteger(Section3,'TrustNewLeadJackNS',TrustNewLeadJackNS);
   WriteInteger(Section3,'TrustNewLeadJackEW',TrustNewLeadJackEW);
   WriteInteger(Section3,'LowFromxxNS',LowFromxxNS);
   WriteInteger(Section3,'LowFromxxEW',LowFromxxEW);

 end;
 IniFile.Free;
end;


{*** [Network] ***}

procedure TFormMain.NetworkSettingsCmdClick(Sender: TObject);
begin
 if not AppProcessMessages then
 begin
   DilgNets:=TDilgNets.Create(Application);
   DilgNets.ShowModal;
   DilgNets.Release;
 end;
end;

procedure TFormMain.SaveNetworkSettingsCmdClick(Sender: TObject);
var
  IniFile:  TIniFile;

begin
 IniFile:=TIniFile.Create(ExecDir+'MB.INI');
 with IniFile do
 begin
   WriteInteger(Section2,'PlayerType',NetPlayerType);
   WriteString (Section2,'NetworkDirectory',NetDir);
   WriteInteger(Section2,'NetTiming',NetTiming );        {msec}
 end;
 IniFile.Free;
end;

procedure TFormMain.OpenNetworkPlayCmdClick(Sender: TObject);
begin
 if not AppProcessMessages then OpenNetworkPlay;
end;

procedure TFormMain.CloseNetworkPlayCmdClick(Sender: TObject);
begin
 if not AppProcessMessages then CloseNetworkPlay;
end;

procedure TFormMain.ConnectCmdClick(Sender: TObject);
label  EXIT;
begin
 if not AppProcessMessages then
 begin
   if (OneHandPlay=1) or (OneHandPlay=2) then
   begin
     DilgIPad:=TDilgIPad.Create(Application);
     DilgIPad.ShowModal;
     DilgIPad.Release;
     if not Dialog1OK  then  goto EXIT;
   end;

   if OneHandPlay=0 then
   begin
     ConnectNetwork;
   end else
   if OneHandPlay=1 then
   begin
     ClientSocket1.Address := ServerIPAddress;
     ClientSocket1.Port := SocketPortNo;
     ClientSocket1.Open;
   end else
   begin
     ClientSocket2.Address := ServerIPAddress;
     ClientSocket2.Port := SocketPortNo;
     ClientSocket2.Open;
   end;
 end;

 EXIT:
end;

procedure TFormMain.DisconnectCmdClick(Sender: TObject);
begin
 if not AppProcessMessages then
 begin
   if OneHandPlay=0 then DisconnectNetwork  else
   if OneHandPlay=1 then ClientSocket1.Close
                    else ClientSocket2.Close;
 end;
end;

procedure TFormMain.MessageBoxCmdClick(Sender: TObject);
begin
 if not AppProcessMessages then
 begin
   if StayBottom=1  then  FormMsg.FormStyle:=fsStayOnTop
                    else  FormMsg.FormStyle:=fsNormal;
   FormMsg.WindowState:=wsNormal;
   FormMsg.Show;
 end;
end;


{*** [Tools] ***}

procedure TFormMain.HandEditor1Click(Sender: TObject);
var
 StartupInfo:          TstartupInfo;
 ProcessInfo:          TProcessInformation;
begin
   GetStartupInfo(StartupInfo);
   StartupInfo.dwFlags    :=StartupInfo.dwFlags or STARTF_USESHOWWINDOW;
   StartupInfo.wShowWindow:=SW_SHOW;
   StrPCopy(Mes,ExecDir);

   CreateProcess(PChar(ExecDir+'HEDIT.EXE'),
                 PChar('"'+ExecDir+'HEDIT.EXE'+'"'),
                 nil, nil, False, 0, nil,
                 Mes, StartupInfo, ProcessInfo);
end;

procedure TFormMain.HandGenerator1Click(Sender: TObject);
var
 i,j,k:              integer;
 a1, a2:             string;
 hand:               HandType;
 handBin:            handBintype;
 pbnhand:            array[0..3,0..3] of string;
 suit, side:         integer;
 SuccessNo, FailNo:  integer;

const
 sidechr:            array[0..4] of char = ( 'N', 'S', 'E', 'W', ' ' );
 vulchrPBN:          array[0..3] of string =
                     ( 'None', 'NS', 'EW', 'All' );

label  PB1, EXIT1, EXIT2;

begin
 if not AppProcessMessages then
 begin
 {*** Save current playing boards ***}
   NDEALT_SAVE_:=NDEALT_;
   R1SEED_SAVE_:=R1SEED_;
   R2SEED_SAVE_:=R2SEED_;
   for i:=1 to 32 do
   begin
     VULT_SAVE_[i]:=VULT_[i];
     DEALERT_SAVE_[i]:=DEALERT_[i];
     for j:=0 to 3 do
       for k:=0 to 3 do
         HANDT_SAVE_[i,j,k]:=HANDT_[i,j,k];
   end;

   cmerr:=0;
   DilgCnd1Type:=1; {max 9999 borads}
   DilgCnd1.ShowModal;
   if not Dialog1OK then  goto EXIT2;

   DilgDeal:=TDilgDeal.Create(Application);
   DilgDeal.LbTitle.Caption:='Dealing...';
   DilgDeal.Label1.Caption:='';
   DilgDeal.LbSatisfy1.Caption:='';
   DilgDeal.LbSatisfy2.Caption:='';
   DilgDeal.OKbutton.Visible:=False;
   DilgDeal.CancelButton.Visible:=True;
   DilgDeal.CancelButton.Left:=140;
   DealCancel:=False;
   DilgDeal.Show;
   DilgDeal.Update;

   {$I-}
   AssignFile(tfile,ReturnFileName);
   WaitNmsec(IODelay);
   rewrite(tfile);
   err:=ioresult;
   if err<>0 then  begin  cmerr:=12;  goto EXIT2;  end;
   {$I+}
   writeln(tfile, '% PBN 1.0');
   writeln(tfile, '% EXPORT');
   writeln(tfile, '%');
                            writeln(tfile,';Dealt by          : Micro Bridge ',version);
                            writeln(tfile,';Date              : ',DateTimeToStr(Now));
                            writeln(tfile,';');
                            writeln(tfile,';Number of boards  : ',ndealCnd);
   if dealer_side=0    then writeln(tfile,';Dealer            : North') else
   if dealer_side=1    then writeln(tfile,';Dealer            : South') else
   if dealer_side=2    then writeln(tfile,';Dealer            : East') else
   if dealer_side=3    then writeln(tfile,';Dealer            : West') else
   if dealer_side=4    then writeln(tfile,';Dealer            : Rotate');
   if vulnerableside=0 then writeln(tfile,';Vulnerability     : Neither vul') else
   if vulnerableside=1 then writeln(tfile,';Vulnerability     : NS vul') else
   if vulnerableside=2 then writeln(tfile,';Vulnerability     : EW vul') else
   if vulnerableside=3 then writeln(tfile,';Vulnerability     : Both vul') else
   if vulnerableside=4 then writeln(tfile,';Vulnerability     : Rotate');
   if limitd=4000      then writeln(tfile,';Accuracy          : Rough (Fast)') else
   if limitd=40000     then writeln(tfile,';Accuracy          : Normal (Slow)') else
                            writeln(tfile,';Accuracy          : Good (Slowest)');
   if rseedauto        then writeln(tfile,';Random Number Seed: Auto(',rseed,')') else
                            writeln(tfile,';Random Number Seed: ',rseedchar);

   writeln(tfile,';');
   writeln(tfile,';<Restrictions>       North+South  North     South     East      West');
   writeln(tfile,';                       min max   min max   min max   min max   min max');
   writeln(tfile,';     High Card Points:  ',RHCPNSMN_:2,'-',RHCPNSMX_:2,'     ',
                 RHCPMN_[0]:2,'-',RHCPMX_[0]:2,'     ',RHCPMN_[1]:2,'-',RHCPMX_[1]:2,'     ',
                 RHCPMN_[2]:2,'-',RHCPMX_[2]:2,'     ',RHCPMN_[3]:2,'-',RHCPMX_[3]:2);
   writeln(tfile,';Distributional Points:  ',RDPNSMN_:2, '-',RDPNSMX_:2, '     ',
                 RDPMN_[0]:2, '-',RDPMX_[0]:2, '     ',RDPMN_[1]:2, '-',RDPMX_[1]:2,'     ',
                 RDPMN_[2]:2, '-',RDPMX_[2]:2, '     ',RDPMN_[3]:2, '-',RDPMX_[3]:2);
   writeln(tfile,';         Total Points:  ',RTPNSMN_:2, '-',RTPNSMX_:2, '     ',
                 RTPMN_[0]:2, '-',RTPMX_[0]:2, '     ',RTPMN_[1]:2, '-',RTPMX_[1]:2,'     ',
                 RTPMN_[2]:2, '-',RTPMX_[2]:2, '     ',RTPMN_[3]:2, '-',RTPMX_[3]:2);
   writeln(tfile,';   Spade       Length:  ',RSUITNSMN_[3]:2,'-',RSUITNSMX_[3]:2,'     ',
                 RSUITMN_[3,0]:2,'-',RSUITMX_[3,0]:2,'     ',RSUITMN_[3,1]:2,'-',RSUITMX_[3,1]:2,'     ',
                 RSUITMN_[3,2]:2,'-',RSUITMX_[3,2]:2,'     ',RSUITMN_[3,3]:2,'-',RSUITMX_[3,3]:2);
   writeln(tfile,';   Heart       Length:  ',RSUITNSMN_[2]:2,'-',RSUITNSMX_[2]:2,'     ',
                 RSUITMN_[2,0]:2,'-',RSUITMX_[2,0]:2,'     ',RSUITMN_[2,1]:2,'-',RSUITMX_[2,1]:2,'     ',
                 RSUITMN_[2,2]:2,'-',RSUITMX_[2,2]:2,'     ',RSUITMN_[2,3]:2,'-',RSUITMX_[2,3]:2);
   writeln(tfile,';   Diamond     Length:  ',RSUITNSMN_[1]:2,'-',RSUITNSMX_[1]:2,'     ',
                 RSUITMN_[1,0]:2,'-',RSUITMX_[1,0]:2,'     ',RSUITMN_[1,1]:2,'-',RSUITMX_[1,1]:2,'     ',
                 RSUITMN_[1,2]:2,'-',RSUITMX_[1,2]:2,'     ',RSUITMN_[1,3]:2,'-',RSUITMX_[1,3]:2);
   writeln(tfile,';   Club        Length:  ',RSUITNSMN_[0]:2,'-',RSUITNSMX_[0]:2,'     ',
                 RSUITMN_[0,0]:2,'-',RSUITMX_[0,0]:2,'     ',RSUITMN_[0,1]:2,'-',RSUITMX_[0,1]:2,'     ',
                 RSUITMN_[0,2]:2,'-',RSUITMX_[0,2]:2,'     ',RSUITMN_[0,3]:2,'-',RSUITMX_[0,3]:2);
   writeln(tfile,';   Spade       Honors:   ',RHONORNSMN_[3],'-',RHONORNSMX_[3],'       ',
                 RHONORMN_[3,0],'-',RHONORMX_[3,0],'       ',RHONORMN_[3,1],'-',RHONORMX_[3,1],'       ',
                 RHONORMN_[3,2],'-',RHONORMX_[3,2],'       ',RHONORMN_[3,3],'-',RHONORMX_[3,3]);
   writeln(tfile,';   Heart       Honors:   ',RHONORNSMN_[2],'-',RHONORNSMX_[2],'       ',
                 RHONORMN_[2,0],'-',RHONORMX_[2,0],'       ',RHONORMN_[2,1],'-',RHONORMX_[2,1],'       ',
                 RHONORMN_[2,2],'-',RHONORMX_[2,2],'       ',RHONORMN_[2,3],'-',RHONORMX_[2,3]);
   writeln(tfile,';   Diamond     Honors:   ',RHONORNSMN_[1],'-',RHONORNSMX_[1],'       ',
                 RHONORMN_[1,0],'-',RHONORMX_[1,0],'       ',RHONORMN_[1,1],'-',RHONORMX_[1,1],'       ',
                 RHONORMN_[1,2],'-',RHONORMX_[1,2],'       ',RHONORMN_[1,3],'-',RHONORMX_[1,3]);
   writeln(tfile,';   Club        Honors:   ',RHONORNSMN_[0],'-',RHONORNSMX_[0],'       ',
                 RHONORMN_[0,0],'-',RHONORMX_[0,0],'       ',RHONORMN_[0,1],'-',RHONORMX_[0,1],'       ',
                 RHONORMN_[0,2],'-',RHONORMX_[0,2],'       ',RHONORMN_[0,3],'-',RHONORMX_[0,3]);
   writeln(tfile,';   Spade   Top Honors:   ',RTHONORNSMN_[3],'-',RTHONORNSMX_[3],'       ',
                 RTHONORMN_[3,0],'-',RTHONORMX_[3,0],'       ',RTHONORMN_[3,1],'-',RTHONORMX_[3,1],'       ',
                 RTHONORMN_[3,2],'-',RTHONORMX_[3,2],'       ',RTHONORMN_[3,3],'-',RTHONORMX_[3,3]);
   writeln(tfile,';   Heart   Top Honors:   ',RTHONORNSMN_[2],'-',RTHONORNSMX_[2],'       ',
                 RTHONORMN_[2,0],'-',RTHONORMX_[2,0],'       ',RTHONORMN_[2,1],'-',RTHONORMX_[2,1],'       ',
                 RTHONORMN_[2,2],'-',RTHONORMX_[2,2],'       ',RTHONORMN_[2,3],'-',RTHONORMX_[2,3]);
   writeln(tfile,';   Diamond Top Honors:   ',RTHONORNSMN_[1],'-',RTHONORNSMX_[1],'       ',
                 RTHONORMN_[1,0],'-',RTHONORMX_[1,0],'       ',RTHONORMN_[1,1],'-',RTHONORMX_[1,1],'       ',
                 RTHONORMN_[1,2],'-',RTHONORMX_[1,2],'       ',RTHONORMN_[1,3],'-',RTHONORMX_[1,3]);
   writeln(tfile,';   Club    Top Honors:   ',RTHONORNSMN_[0],'-',RTHONORNSMX_[0],'       ',
                 RTHONORMN_[0,0],'-',RTHONORMX_[0,0],'       ',RTHONORMN_[0,1],'-',RTHONORMX_[0,1],'       ',
                 RTHONORMN_[0,2],'-',RTHONORMX_[0,2],'       ',RTHONORMN_[0,3],'-',RTHONORMX_[0,3]);
   writeln(tfile,';');


 {***** Loop to create PBN file *****}
   SuccessNo:=0;
   FailNo:=0;
   i:=0;
   while (i<ndealCnd) and (not DealCancel) do
   begin
     ndeal:=min(16, ndealCnd-i);
     deal ( ndeal, rseed1, rseed2, limitd );

     if  dealer_side<>4  then
         for  j:=1 to ndeal do  DEALERT_[j]:=dealer_side;
     if  vulnerableside<>4  then
         for  j:=1 to ndeal do  VULT_[j]:=vulnerableside;
     for j:=1 to ndeal  do  BoardNo[j]:=i+1;
     for j:=1 to ndeal do
       if FITCOND_[j]=1  then  FailNo:=FailNo+1
                         else  SuccessNo:=SuccessNo+1;

     for j:=1 to ndeal do
     begin
       writeln(tfile, '[Event "?"]');
       writeln(tfile, '[Site "?"]');
       writeln(tfile, '[Date "?"]');
       writeln(tfile, '[Board "',i+j,'"]');
       writeln(tfile, '[West "?"]');
       writeln(tfile, '[North "?"]');
       writeln(tfile, '[East "?"]');
       writeln(tfile, '[South "?"]');
       writeln(tfile, '[Dealer "',sidechr[DEALERT_[j]],'"]');
       writeln(tfile, '[Vulnerable "',vulchrPBN[VULT_[j]],'"]');

       for  side := 0 to 3 do
         for  suit := 0 to 3 do
            handBin[side,suit]:=HANDT_[j,side,suit];
       t10swSave:=t10sw;
       t10sw:=1;
       ConvertHand(handBin, hand);
       t10sw:=t10swSave;

       for suit:=0 to 3 do
         for side:=0 to 3 do
         begin
           pbnhand[suit,side]:=String(hand[side,suit]); {** swap suit and side index **}
           for k:=14 downto 1 do
             if  (Copy(pbnhand[suit,side],k,1)<>' ') and
                 (Copy(pbnhand[suit,side],k,1)<>'-') and
                 (Copy(pbnhand[suit,side],k,1)<>'')  then
             begin
               pbnhand[suit,side]:=Copy(pbnhand[suit,side],1,k);
               goto PB1;
             end;
           pbnhand[suit,side]:='';

           PB1:
         end;

       writeln(tfile, '[Deal "N:',
           pbnhand[3,0],'.',pbnhand[2,0],'.',pbnhand[1,0],'.',pbnhand[0,0],' ',
           pbnhand[3,2],'.',pbnhand[2,2],'.',pbnhand[1,2],'.',pbnhand[0,2],' ',
           pbnhand[3,1],'.',pbnhand[2,1],'.',pbnhand[1,1],'.',pbnhand[0,1],' ',
           pbnhand[3,3],'.',pbnhand[2,3],'.',pbnhand[1,3],'.',pbnhand[0,3],'"]');

       writeln(tfile, '[Declarer "?"]');
       writeln(tfile, '[Contract "?"]');
       writeln(tfile, '[Result "?"]');
       writeln(tfile);
     end;

     i:=i+16;
     a1:=IntToStr(SuccessNo+FailNo);
     DilgDeal.Label1.Caption:=a1+' boards has Completed.';
     DilgDeal.LbSatisfy1.Caption:='';
     DilgDeal.LbSatisfy2.Caption:='';
     DilgDeal.Update;
     AppProcessMessages:=True;
     Application.ProcessMessages;
     AppProcessMessages:=False;
   end;
   DilgDeal.Close;
   DilgDeal.Release;
   AppProcessMessages:=True;
   Application.ProcessMessages;
   AppProcessMessages:=False;

   if DealCancel then
   begin
     SoundEffect(5);
     StrPCopy(Mes,'Hand generation has been canceled.');
     Application.MessageBox(Mes,zInfo,MB_OK+MB_ICONINFORMATION);
     goto EXIT1;
   end;

   if FailNo>0  then
   begin
     DilgDeal:=TDilgDeal.Create(Application);
     DilgDeal.Label1.Caption:='';
     DilgDeal.LbTitle.Caption:='Completed';
     a1:=IntToStr(SuccessNo);
     a2:=IntToStr(FailNo);
     DilgDeal.LbSatisfy1.Caption:='O = '+a1+' boards';
     DilgDeal.LbSatisfy2.Caption:='X = '+a2+' boards';
     DilgDeal.OKbutton.Visible:=True;
     DilgDeal.CancelButton.Visible:=False;
     DilgDeal.ShowModal;
     DilgDeal.Release;
   end;

   EXIT1: {*** Close PBN file ***}
   CloseFile(tfile);

   EXIT2: {*** Recover current playing boards ***}
   if cmerr=12  then
   begin
     SoundEffect(6);
     StrPCopy(Mes,v270+char(13)+ReturnFileName);
     Application.MessageBox(Mes,zError,MB_OK+MB_ICONSTOP);
   end;

   NDEALT_:=NDEALT_SAVE_;
   R1SEED_:=R1SEED_SAVE_;
   R2SEED_:=R2SEED_SAVE_;
   for i:=1 to 32 do
   begin
     VULT_[i]:=VULT_SAVE_[i];
     DEALERT_[i]:=DEALERT_SAVE_[i];
     for j:=0 to 3 do
       for k:=0 to 3 do
         HANDT_[i,j,k]:=HANDT_SAVE_[i,j,k];
   end;

 end;
end;

procedure TFormMain.BiddingSystemManager1Click(Sender: TObject);
var
 StartupInfo:          TstartupInfo;
 ProcessInfo:          TProcessInformation;
begin
   GetStartupInfo(StartupInfo);
   StartupInfo.dwFlags    :=StartupInfo.dwFlags or STARTF_USESHOWWINDOW;
   StartupInfo.wShowWindow:=SW_SHOW;
   StrPCopy(Mes,ExecDir);

   CreateProcess(PChar(ExecDir+'BSC.EXE'),
                 PChar('"'+ExecDir+'BSC.EXE'+'"'),
                 nil, nil, False, 0, nil,
                 Mes, StartupInfo, ProcessInfo);
end;

procedure TFormMain.CardSelection1Click(Sender: TObject);
var
 StartupInfo:          TstartupInfo;
 ProcessInfo:          TProcessInformation;
begin
   GetStartupInfo(StartupInfo);
   StartupInfo.dwFlags    :=StartupInfo.dwFlags or STARTF_USESHOWWINDOW;
   StartupInfo.wShowWindow:=SW_SHOW;
   StrPCopy(Mes,ExecDir);

   CreateProcess(PChar(ExecDir+'CARDBACK.EXE'),
                 PChar('"'+ExecDir+'CARDBACK.EXE'+'"'),
                 nil, nil, False, 0, nil,
                 Mes, StartupInfo, ProcessInfo);
end;

procedure TFormMain.Environment1Click(Sender: TObject);
var
 StartupInfo:          TstartupInfo;
 ProcessInfo:          TProcessInformation;
begin
   GetStartupInfo(StartupInfo);
   StartupInfo.dwFlags    :=StartupInfo.dwFlags or STARTF_USESHOWWINDOW;
   StartupInfo.wShowWindow:=SW_SHOW;
   StrPCopy(Mes,ExecDir);

   CreateProcess(PChar(ExecDir+'LANG.EXE'),
                 PChar('"'+ExecDir+'LANG.EXE'+'"'),
                 nil, nil, False, 0, nil,
                 Mes, StartupInfo, ProcessInfo);
end;


{*** [Help] ***}

procedure TFormMain.ManualContentsCmdClick(Sender: TObject);
begin
 if po <> nil then
   HtmlHelp(0,PChar(HTMLHelpFile+'::/toppage.html'),HH_DISPLAY_TOPIC,0);
end;

procedure TFormMain.QuickStartCmdClick(Sender: TObject);
begin
 if po <> nil then
   HtmlHelp(0,PChar(HTMLHelpFile+'::/st0010.html'),HH_DISPLAY_TOPIC,0);
end;

procedure TFormMain.ChangingBiddingSystemCmdClick(Sender: TObject);
begin
 if po <> nil then
   HtmlHelp(0,PChar(HTMLHelpFile+'::/st0020.html'),HH_DISPLAY_TOPIC,0);
end;

procedure TFormMain.NetworkPlayCmdClick(Sender: TObject);
begin
 if po <> nil then
   HtmlHelp(0,PChar(HTMLHelpFile+'::/mb0030.html'),HH_DISPLAY_TOPIC,0);
end;

procedure TFormMain.TroubleshootingCmdClick(Sender: TObject);
begin
   DilgHErr:=TDilgHErr.Create(Application);
   DilgHErr.ShowModal;
   DilgHErr.Release;
end;

procedure TFormMain.AboutMicroBridgeCmdClick(Sender: TObject);
begin
 DilgAbou:=TDilgAbou.Create(Application);
 DilgAbou.ShowModal;
 DilgAbou.Release;
end;


{****************************************************************************
 *
 *  Miscellaneous functions for Network Play.
 *
 *  YouAreChecker:               Are you checker for claim and concession?
 *  SearchAlertStopClaimConcede: Alert, Stop, Claim, Concede  command.
 *  ComCopyFile:                 Copy hand data etc, from COM to DBP_WORK.DAT
 *  ComSetFile:                  Setup hand data etc, and start NewSession
 *
 ****************************************************************************}

function YouAreChecker:  Boolean;
begin
  if ((decls<=1) and (NetYourSide=2)) or
     ((decls<=1) and (NetYourSide=3) and (player[2]<>2)) or
     ((decls>=2) and (NetYourSide=0)) or
     ((decls>=2) and (NetYourSide=1) and (player[0]<>2))
  then  YouAreChecker:=True
  else  YouAreChecker:=False;
end; {YouAreChecker}

function  SearchAlertStopClaimConcede(a: string): Boolean;
var
 i, j, err:   integer;
begin
  SearchAlertStopClaimConcede:=False;

  if copy(a,1,5)='Alert'       then
  begin
    Val(copy(a,6,1),i,err);  {i: Side No.}
    if (AltBtnPtr[dpos[person1,i]]^.Visible=False) or
       (AltBtnType[dpos[person1,i]]=1) then
    begin
      AltBtnPtr[dpos[person1,i]]^.Glyph.Assign(AltImagePtr^.Picture);
      AltBtnType[dpos[person1,i]]:=0;
      AltBtnPtr[dpos[person1,i]]^.Visible:=True;
      SoundEffect(3);
    end;
    SearchAlertStopClaimConcede:=True;
  end;

  if copy(a,1,4)='Stop'        then
  begin
    Val(copy(a,5,1),i,err);  {i: Side No.}
    AltBtnPtr[dpos[person1,i]]^.Glyph.Assign(StopImagePtr^.Picture);
    AltBtnType[dpos[person1,i]]:=1;
    AltBtnPtr[dpos[person1,i]]^.Visible:=True;
    SoundEffect(3);
    SearchAlertStopClaimConcede:=True;
  end;

  if a='Claim'       then
  begin
    if not YouAreChecker and (NetYourSide<>decls) then
    begin
      SoundEffect(5);
      StrPCopy(Mes,v154);
      Application.MessageBox(Mes,zInfo,MB_OK+MB_ICONINFORMATION);
    end;
    MsgPtr4^.Caption:='';
    if compclmflg=0  then  clmflg:=1;
    PlayLoop;
    SearchAlertStopClaimConcede:=True;
  end;

  if a='Concede'     then
  begin
    if not YouAreChecker and (NetYourSide<>decls) then
    begin
      SoundEffect(5);
      StrPCopy(Mes,v154a);
      Application.MessageBox(Mes,zInfo,MB_OK+MB_ICONINFORMATION);
    end;
    MsgPtr4^.Caption:='';
    if compclmflg=0  then  clmflg:=2;
    PlayLoop;
    SearchAlertStopClaimConcede:=True;
  end;

  if a='ClaimReject' then
  begin
    BlockClaim:= 0;
    if not YouAreChecker then
    begin
      SoundEffect(5);
      StrPCopy(Mes,v153);
      Application.MessageBox(Mes,zInfo,MB_OK+MB_ICONINFORMATION);
    end;

    MsgPtr4^.Caption:='';
    for  i := 0 to 3 do
      for  j := 0 to 3 do
        handold[i,j] := '-';
    DisplayHand;

    if compclmflg=1  then
    begin
      compclmflg:=2;  {Reject computer's claim or concession}
      PlayLoop;
    end;
    SearchAlertStopClaimConcede:=True;
  end;

  if a='ConcedeReject' then
  begin
    BlockClaim:= 0;
    if not YouAreChecker then
    begin
      SoundEffect(5);
      StrPCopy(Mes,v153a);
      Application.MessageBox(Mes,zInfo,MB_OK+MB_ICONINFORMATION);
    end;

    MsgPtr4^.Caption:='';
    for  i := 0 to 3 do
      for  j := 0 to 3 do
        handold[i,j] := '-';
    DisplayHand;

    if compclmflg=1  then
    begin
      compclmflg:=2;  {Reject computer's claim or concession}
      PlayLoop;
    end;
    SearchAlertStopClaimConcede:=True;
  end;

  if a='ClaimRequested'    then       {LAN play only}
  begin
    ShowHand;
    if not YouAreChecker then MsgPtr4^.Caption:=v155+v156;
    SearchAlertStopClaimConcede:=True;
  end;

  if a='ConcedeRequested'    then      {LAN play only}
  begin
    ShowHand;
    if not YouAreChecker then MsgPtr4^.Caption:=v155a+v156a;
    SearchAlertStopClaimConcede:=True;
  end;

end; {SearchAlertStopClaimConcede}


procedure  ComCopyFile(hnfile, rsfile, lgfile: string);
label
  EXIT;
begin
  AssignFile(wfile,ExecDir+'DBP_WORK.DAT');
  Reset(wfile);

 {** Hand File **}
  AssignFile(tfile,ExecDir+hnfile);
  Rewrite(tfile);

  readln(wfile,tbuff);
  while tbuff<>'@%!'  do
  begin
    writeln(tfile,tbuff);
    readln(wfile,tbuff);
  end;
  CloseFile(tfile);
  if rsfile='' then  goto EXIT;
  if eof(wfile) then
  begin
    DeleteFile(ExecDir+rsfile);
    goto EXIT;
  end;

 {** 2nd File **}
  AssignFile(tfile,ExecDir+rsfile);
  Rewrite(tfile);

  readln(wfile,tbuff);
  while tbuff<>'@%!'  do
  begin
    writeln(tfile,tbuff);
    readln(wfile,tbuff);
  end;
  CloseFile(tfile);

  if lgfile=''  then  goto EXIT;
  if eof(wfile) then
  begin
    DeleteFile(ExecDir+lgfile);
    goto EXIT;
  end;

 {** 3rd File **}
  AssignFile(tfile,ExecDir+lgfile);
  Rewrite(tfile);

  readln(wfile,tbuff);
  while tbuff<>'@%!'  do
  begin
    writeln(tfile,tbuff);
    readln(wfile,tbuff);
  end;
  CloseFile(tfile);

  EXIT:
  CloseFile(wfile);
end; {ComCopyFile}


{****************************************************************************
 *
 *   NetTimer for Network Play
 *
 *   Timer is used for poling timing.
 *   Search file in network directory evry NetTiming msec
 *
 ****************************************************************************}

procedure TFormMain.Timer2Timer(Sender: TObject);
var
 a:           string;
 b:           string;
 i, j, err:   integer;
label
 DCON1, NET_EXIT, EXIT;

begin
  if AppProcessMessages then  goto NET_EXIT; {Retry after NetTiming msec}
  NetTimerPtr^.Enabled:=False;
  if NetConnected then goto DCON1;

 {** Search New Guest Player ***************************************************}

  for i:=0 to 3 do
  begin
    if (NetConnectedPlayer[i]=0) and (FileExists(NetDir+'DBP_GUES.'+schr[i])) then
    begin
      NetConnectedPlayer[i]:=1;
      SoundEffect(5);
      StrPCopy(Mes,SymSidechr[SymbolNo,i]+v720+char(13)+v721);
      Application.MessageBox(Mes,zInfo,MB_OK+MB_ICONINFORMATION);
      DisplayMode;
    end;
    if (pmode<>2) and (NetConnectedPlayer[i]=1) and not (FileExists(NetDir+'DBP_GUES.'+schr[i])) then
    begin
      NetConnectedPlayer[i]:=0;
      DisplayMode;
    end;
  end;

 {** Search Closed or Desconnected Player ******************************************}

  DCON1:

  for i:=0 to 3 do  cplayer[i]:=0;

  if NetPlayOpened and not FileExists(NetDir+'DBP_HOST.'+schr[NetYourSide]) then
  begin
    NetPlayOpened:=False;
    ClearNetCircle;
    for i:=0 to 3 do  cplayer[i]:=player[i];
    pmode:=1;
    setplayer;
    for i:=0 to 3 do  if cplayer[i]=player[i] then cplayer[i]:=0
                                              else cplayer[i]:=1;
    ContinueToPlay;
    goto NET_EXIT;
  end;

  if NetConnected and not FileExists(NetDir+'DBP_GUES.'+schr[NetYourSide]) then
  begin
    NetConnected:=False;
    SessionStartLabelPtr^.Caption:=v10a+chr(13)+v10b+chr(13)+v10c;
    ClearNetCircle;
    for i:=0 to 3 do  cplayer[i]:=player[i];
    pmode:=1;
    setplayer;
    for i:=0 to 3 do  if cplayer[i]=player[i] then cplayer[i]:=0
                                              else cplayer[i]:=1;
    ContinueToPlay;
    goto NET_EXIT;
  end;

  if NetConnected and not FileExists(NetDir+'DBP_HOST.'+schr[HostPlayerSide]) then
  begin
    NetConnected:=False;
    SessionStartLabelPtr^.Caption:=v10a+chr(13)+v10b+chr(13)+v10c;
    ClearNetCircle;
    for i:=0 to 3 do  cplayer[i]:=player[i];
    pmode:=1;
    setplayer;
    for i:=0 to 3 do  if cplayer[i]=player[i] then cplayer[i]:=0
                                              else cplayer[i]:=1;
    DeleteFile(NetDir+'DBP_GUES.'+schr[NetYourSide]);

    SoundEffect(5);
    StrPCopy(Mes,v717);
    Application.MessageBox(Mes,zInfo,MB_OK+MB_ICONINFORMATION);
    ContinueToPlay;
    goto NET_EXIT;
  end;

  for i:=0 to 3 do
  begin
    if (pmode=2) and (player[i]=2) and (i<>HostPlayerSide) and
       not FileExists(NetDir+'DBP_GUES.'+schr[i]) then
    begin
      if NetPlayOpened  then
      begin
        NetConnectedPlayer[i]:=0;
        player[i]:=0;
        cplayer[i]:=1;
      end else
      begin
        player[i]:=3;
        cplayer[i]:=1;
      end;
      ContinueToPlay;
      goto NET_EXIT;
    end;
  end;


 {** Search Message ****************************************************}

  for i:=0 to 3 do if i<>NetYourSide then
  begin
    if FileExists(NetDir+'DBP_MES'+schr[i]+'.'+schr[NetYourSide]) then
    begin
      WaitNmsec(NetDelay);
      AssignFile(NetFile,NetDir+'DBP_MES'+schr[i]+'.'+schr[NetYourSide]);
      {$I-} Reset(NetFile); {$I+}
      if  ioresult<>0  then  {retry}
      begin
        WaitNmsec(NetDelay);
        AssignFile(NetFile,NetDir+'DBP_MES'+schr[i]+'.'+schr[NetYourSide]);
        Reset(NetFile);
      end;

      FormMsg.Memo1.Lines.Add('<'+SymSidechr[SymbolNo,i]+'>');
      while not Eof(NetFile) do
      begin
        readln(NetFile,a);
        FormMsg.Memo1.Lines.Add(a);
      end;
      CloseFile(NetFile);
      DeleteFile(NetDir+'DBP_MES'+schr[i]+'.'+schr[NetYourSide]);

      if StayBottom=1  then  FormMsg.FormStyle:=fsStayOnTop
                       else  FormMsg.FormStyle:=fsNormal;
      FormMsg.WindowState:=wsNormal;
      FormMsg.Show;
    end;
  end;

 {** Search Command *****************************************************}

  if FileExists(NetDir+'DBP_CMD.'+schr[NetYourSide]) then
  begin
    WaitNmsec(NetDelay);
    AssignFile(NetFile,NetDir+'DBP_CMD.'+schr[NetYourSide]);
    {$I-} Reset(NetFile); {$I+}
    if  ioresult<>0  then  {retry}
    begin
      WaitNmsec(NetDelay);
      AssignFile(NetFile,NetDir+'DBP_CMD.'+schr[NetYourSide]);
      Reset(NetFile);
    end;

    readln(NetFile,a);
    if copy(a,1,5)='Alert'  then
    begin
      Val(copy(a,6,1),i,err);  {i: Side No.}
      readln(NetFile,altmes[0,dpos[person1,i]]);
      readln(NetFile,altmes[1,dpos[person1,i]]);
      readln(NetFile,altmes[2,dpos[person1,i]]);
      readln(NetFile,altmes[3,dpos[person1,i]]);
    end else
    if (a='NewSession2') or (a='NewSession3') then
    begin
      readln(NetFile,GroupName);
      readln(NetFile,TournamentName);
    end;

    CloseFile(NetFile);
    DeleteFile(NetDir+'DBP_CMD.'+schr[NetYourSide]);

    SearchAlertStopClaimConcede(a);
{
    if a='Rebid'           then  RebidCmdClick(Sender);
    if a='Replay'          then  ReplayCmdClick(Sender);
    if a='CancelAndExpose' then  CancelAndExposeCmdClick(Sender);
}
    if a='NewSession1'     then  Loadhandfromfile1Click(Sender);
    if a='NewSession2'     then  N3TeamMatchClick(Sender);
    if a='NewSession3'     then  PairsGameClick(Sender);
    if a='NewSession4'     then
    begin
      teammatchscore:=0;
      PlayHandRecordsCmdClick(Sender);
    end;
    if a='NewSession5'     then
    begin
      teammatchscore:=1;
      PlayHandRecordsCmdClick(Sender);
    end;
    if a='NewSession6'     then
    begin
      teammatchscore:=2;
      PlayHandRecordsCmdClick(Sender);
    end;
    if a='NewSession7'     then  LoadPBNFileCmdClick(Sender);

    if copy(a,1,11)='SelectBoard' then
    begin
      b:=copy(a,12,2);
      Val(b,SelectedBoard,err);
      dealno:=SelectedBoard-1;
      ClearButton;
      GetNextBoard;
      MainMenuEnabled;
    end;
  end;

 {** Search Bid *******************************************************}

  if (st=1) and ((nextbid=2) or (nextbid=3))  then
  begin
    if FileExists(NetDir+'DBP_BID'+schr[cside]+'.'+schr[NetYourSide]) then
    begin
      WaitNmsec(NetDelay);
      AssignFile(NetFile,NetDir+'DBP_BID'+schr[cside]+'.'+schr[NetYourSide]);
      {$I-} Reset(NetFile); {$I+}
      if  ioresult<>0  then  {retry}
      begin
        WaitNmsec(NetDelay);
        AssignFile(NetFile,NetDir+'DBP_BID'+schr[cside]+'.'+schr[NetYourSide]);
        Reset(NetFile);
      end;

      read(NetFile,a);
      CloseFile(NetFile);
      DeleteFile(NetDir+'DBP_BID'+schr[cside]+'.'+schr[NetYourSide]);
      bid:=ShortString(a);
      BidLoop;
    end;
  end;

 {** Search Play ************************************************************}

  if (st=2) and (ClickWaitingFlag=0) and (not ContinueBtnPtr^.Visible) and
     ((nextplay=2) or (nextplay=3)) and (compclmflg=0)  then
  begin
    if FileExists(NetDir+'DBP_PLY'+schr[pside]+'.'+schr[NetYourSide]) then
    begin
      WaitNmsec(NetDelay);
      AssignFile(NetFile,NetDir+'DBP_PLY'+schr[pside]+'.'+schr[NetYourSide]);
      {$I-} Reset(NetFile); {$I+}
      if  ioresult<>0  then  {retry}
      begin
        WaitNmsec(NetDelay);
        AssignFile(NetFile,NetDir+'DBP_PLY'+schr[pside]+'.'+schr[NetYourSide]);
        Reset(NetFile);
      end;

      read(NetFile,a);
      CloseFile(NetFile);
      DeleteFile(NetDir+'DBP_PLY'+schr[pside]+'.'+schr[NetYourSide]);
      pcard:=ShortString(a);
      PlayLoop;
    end;
  end;

 {** Alert and Stop ********************************************************}

 {** Search Alert-Request **}

  if (st=1) and NetPlayOpened then
  begin
    i:=-1;
    if FileExists(NetDir+'DBP_ALT.0') then i:=0;  {i: Side No.}
    if FileExists(NetDir+'DBP_ALT.1') then i:=1;
    if FileExists(NetDir+'DBP_ALT.2') then i:=2;
    if FileExists(NetDir+'DBP_ALT.3') then i:=3;

    if i<>-1  then
    begin
      AltBtnPtr[dpos[person1,i]]^.Glyph.Assign(AltImagePtr^.Picture);
      AltBtnType[dpos[person1,i]]:=0;
      AltBtnPtr[dpos[person1,i]]^.Visible:=True;
      SoundEffect(3);

      altmes[0,dpos[person1,i]]:=v200;
      altmes[1,dpos[person1,i]]:=v201;
      altmes[2,dpos[person1,i]]:=v202;
      altmes[3,dpos[person1,i]]:=v203;
      b:=IntToStr(i);
      NetSendCommand('Alert'+b);
      WaitNmsec(NetDelay);
      DeleteFile(NetDir+'DBP_ALT.'+b);
    end;
  end;

 {** Search Stop-Request **}

  if (st=1) and NetPlayOpened then
  begin
    i:=-1;
    if FileExists(NetDir+'DBP_STOP.0') then i:=0;  {i: Side No.}
    if FileExists(NetDir+'DBP_STOP.1') then i:=1;
    if FileExists(NetDir+'DBP_STOP.2') then i:=2;
    if FileExists(NetDir+'DBP_STOP.3') then i:=3;

    if i<>-1  then
    begin
      AltBtnPtr[dpos[person1,i]]^.Glyph.Assign(StopImagePtr^.Picture);
      AltBtnType[dpos[person1,i]]:=1;
      AltBtnPtr[dpos[person1,i]]^.Visible:=True;
      SoundEffect(3);

      b:=IntToStr(i);
      NetSendCommand('Stop'+b);
      WaitNmsec(NetDelay);
      DeleteFile(NetDir+'DBP_STOP.'+b);
    end;
  end;

 {** Claim and Concede ******************************************************}

 {** Search Claim-Request **}

  if (st=2) and NetPlayOpened and FileExists(NetDir+'DBP_CLM.REQ') then
  begin
    ShowHand;
    NetSendCommand('ClaimRequested');
    WaitNmsec(NetDelay);
    DeleteFile(NetDir+'DBP_CLM.REQ');
    if not YouAreChecker then MsgPtr4^.Caption:=v155+v156;

    if (((player[0]+player[1]=0) and (decls>=2)) or
        ((player[2]+player[3]=0) and (decls<=1)))  then
    begin {Check by computer player}
      if (win0<>0) or ((turn=1)  and (lose0<>(15-trkno))) or
                      ((turn<>1) and (lose0<>(14-trkno))) then
      begin
        NetSendCommand('ClaimReject');
        BlockClaim:= 0;
        SoundEffect(5);
        StrPCopy(Mes,v153);
        Application.MessageBox(Mes,zInfo,MB_OK+MB_ICONINFORMATION);
        for  i := 0 to 3 do
          for  j := 0 to 3 do
            handold[i,j] := '-';
        DisplayHand;
      end else
      begin
        NetSendCommand('Claim');
        if NetYourSide<>decls  then
        begin
          SoundEffect(5);
          StrPCopy(Mes,v154);
          Application.MessageBox(Mes,zInfo,MB_OK+MB_ICONINFORMATION);
        end;
        clmflg:=1;
        PlayLoop;
      end;
    end else
    begin {Check by person player}
      NetWriteFile('DBP_CLM.ASK', '');
    end;
  end;

 {** Search Concede-Request **}

  if (st=2) and NetPlayOpened and FileExists(NetDir+'DBP_CON.REQ') then
  begin
    ShowHand;
    NetSendCommand('ConcedeRequested');
    WaitNmsec(NetDelay);
    DeleteFile(NetDir+'DBP_CON.REQ');
    if not YouAreChecker then MsgPtr4^.Caption:=v155a+v156a;

    if (((player[0]+player[1]=0) and (decls>=2)) or
        ((player[2]+player[3]=0) and (decls<=1)))  then
    begin {Check by computer player}
      if ((turn=1)  and ((lose0<>1) or (win0<>(14-trkno)))) or
         ((turn<>1) and ((lose0<>0) or (win0<>(14-trkno)))) then
      begin
        NetSendCommand('ConcedeReject');
        BlockClaim:= 0;
        SoundEffect(5);
        StrPCopy(Mes,v153a);
        Application.MessageBox(Mes,zInfo,MB_OK+MB_ICONINFORMATION);
        for  i := 0 to 3 do
          for  j := 0 to 3 do
            handold[i,j] := '-';
        DisplayHand;
      end else
      begin
        NetSendCommand('Concede');
        if NetYourSide<>decls  then
        begin
          SoundEffect(5);
          StrPCopy(Mes,v154a);
          Application.MessageBox(Mes,zInfo,MB_OK+MB_ICONINFORMATION);
        end;
        clmflg:=2;
        PlayLoop;
      end;
    end else
    begin {Check by person player}
      NetWriteFile('DBP_CON.ASK', '');
    end;
  end;

 {** Search Claim-Ask **}

  if (st=2) and FileExists(NetDir+'DBP_CLM.ASK') then
  begin
    if YouAreChecker then
    begin
      SoundEffect(5);
      DilgDcls:=TDilgDcls.Create(Application);
      DilgDcls.Label1.Caption:=v155;
      DilgDcls.Label2.Caption:=v156;
      DilgDcls.Label3.Caption:=v157;
      DilgDcls.ShowModal;
      DilgDcls.Release;
      if Dialog1OK  then  NetWriteFile('DBP_CLM.OK', '')
                    else  NetWriteFile('DBP_CLM.NG', '');
      DeleteFile(NetDir+'DBP_CLM.ASK');
    end;
  end;

 {** Search Concede-Ask **}

  if (st=2) and FileExists(NetDir+'DBP_CON.ASK') then
  begin
    if YouAreChecker then
    begin
      SoundEffect(5);
      DilgDcls:=TDilgDcls.Create(Application);
      DilgDcls.Label1.Caption:=v155a;
      DilgDcls.Label2.Caption:=v156a;
      DilgDcls.Label3.Caption:=v157a;
      DilgDcls.ShowModal;
      DilgDcls.Release;
      if Dialog1OK  then  NetWriteFile('DBP_CON.OK', '')
                    else  NetWriteFile('DBP_CON.NG', '');
      DeleteFile(NetDir+'DBP_CON.ASK');
    end;
  end;
 
 {** Search Claim-OK **}

  if (st=2) and NetPlayOpened and FileExists(NetDir+'DBP_CLM.OK') then
  begin
    NetSendCommand('Claim');
    WaitNmsec(NetDelay);
    DeleteFile(NetDir+'DBP_CLM.OK');
    if not YouAreChecker and (NetYourSide<>decls)  then
    begin
      SoundEffect(5);
      StrPCopy(Mes,v154);
      Application.MessageBox(Mes,zInfo,MB_OK+MB_ICONINFORMATION);
    end;
    if compclmflg=0  then  clmflg:=1;
    PlayLoop;
  end;

 {** Search Concede-OK **}

  if (st=2) and NetPlayOpened and FileExists(NetDir+'DBP_CON.OK') then
  begin
    NetSendCommand('Concede');
    WaitNmsec(NetDelay);
    DeleteFile(NetDir+'DBP_CON.OK');
    if not YouAreChecker and (NetYourSide<>decls)  then
    begin
      SoundEffect(5);
      StrPCopy(Mes,v154a);
      Application.MessageBox(Mes,zInfo,MB_OK+MB_ICONINFORMATION);
    end;
    if compclmflg=0  then  clmflg:=2;
    PlayLoop;
  end;

 {** Search Claim-NG **}

  if (st=2) and NetPlayOpened and FileExists(NetDir+'DBP_CLM.NG') then
  begin
    NetSendCommand('ClaimReject');
    WaitNmsec(NetDelay);
    DeleteFile(NetDir+'DBP_CLM.NG');
    BlockClaim:= 0;
    if not YouAreChecker  then
    begin
      SoundEffect(5);
      StrPCopy(Mes,v153);
      Application.MessageBox(Mes,zInfo,MB_OK+MB_ICONINFORMATION);
    end;

    MsgPtr4^.Caption:='';
    for  i := 0 to 3 do
      for  j := 0 to 3 do
        handold[i,j] := '-';
    DisplayHand;

    if compclmflg=1  then
    begin
      compclmflg:=2;  {Reject computer's claim}
      PlayLoop;
    end;
  end;

 {** Search Concede-NG **}

  if (st=2) and NetPlayOpened and FileExists(NetDir+'DBP_CON.NG') then
  begin
    NetSendCommand('ConcedeReject');
    WaitNmsec(NetDelay);
    DeleteFile(NetDir+'DBP_CON.NG');
    BlockClaim:= 0;
    if not YouAreChecker  then
    begin
      SoundEffect(5);
      StrPCopy(Mes,v153a);
      Application.MessageBox(Mes,zInfo,MB_OK+MB_ICONINFORMATION);
    end;

    MsgPtr4^.Caption:='';
    for  i := 0 to 3 do
      for  j := 0 to 3 do
        handold[i,j] := '-';
    DisplayHand;

    if compclmflg=1  then
    begin
      compclmflg:=2;  {Reject computer's claim or concession}
      PlayLoop;
    end;
  end;


  NET_EXIT:
  if NetConnected or NetPlayOpened then
  begin
    NetTimerPtr^.Enabled:=True;
    NetTimerPtr^.Interval:=Max(NetTiming,10);
  end;

  EXIT:
end;

{** Network Only **}

procedure TFormMain.NetAltBtnClick(Sender: TObject);
var
 a:  string;
label
 EXIT;
begin
 if AppProcessMessages then goto EXIT;

 a:=IntToStr(person1 xor 1);
 NetWriteFile('DBP_ALT.'+a, '');

 EXIT:
end;

{*** 4-person LAN Play only ***}

procedure TFormMain.NetStopBtnClick(Sender: TObject);
var
  a:  string;
begin
 if not AppProcessMessages then
 begin
   if cside=person1  then
   begin
     a:=IntToStr(cside);
     NetWriteFile('DBP_STOP.'+a, '');
   end;
 end;
end;

procedure TFormMain.EnableReclaimCmdClick(Sender: TObject);
begin
  claimsw2:=1;
end;

procedure TFormMain.DebugModeCmdClick(Sender: TObject);
begin
  if DebugModeCmd.Checked then  DebugModeCmd.Checked:=False
                          else  DebugModeCmd.Checked:=True;
  if DebugModeCmd.Checked then  DebugMode:=1
                          else  DebugMode:=0;

  if DebugMode=1  then
  begin
    if StayBottom=1  then  FormDebg.FormStyle:=fsStayOnTop
                     else  FormDebg.FormStyle:=fsNormal;
    FormDebg.Show;
  end;
end;

{****************************************************************************
 *
 *  One Hand Play << Using Socket Interface >>
 *
 *  Using: ClientSocket1
 *
 ****************************************************************************}

procedure TFormMain.ClientSocket1Connect(Sender: TObject;
  Socket: TCustomWinSocket);
begin
  if SocketLog=1  then    { Logfile for Debug }
  begin
    AssignFile(NetFile,ExecDir+'MBSocket.Log');
    Rewrite(NetFile);
    SocketLogOpen:=1;
    writeln(NetFile,'<S>=Send to One Hand Manager');
    writeln(NetFile,'<R>=Receive');
    writeln(NetFile);
  end;
  SocketSend('Connecting Micro Bridge');
  SocketMesBuf:='';
  if SocketMonitor=0  then  MsgPtr4^.Caption:='Connected';
  OneHandReplay:=0;
  MainMenuEnabled;
end;

procedure TFormMain.ClientSocket1Disconnect(Sender: TObject;
  Socket: TCustomWinSocket);
begin
  if SocketLogOpen=1  then  CloseFile(NetFile);
  SocketLogOpen:=0;
  st:=-1;
  MsgPtr4^.Caption:='Disconnected';
  MainMenuEnabled;
end;

procedure TFormMain.ClientSocket1Read(Sender: TObject;
  Socket: TCustomWinSocket);
var
  i,j,k: integer;
  a:     char255;
  b:     string;
label  EXIT;
begin
  a:=String(Socket.ReceiveText);
  if SocketLogOpen=1  then   write(NetFile,'<R>'+a);
  if SocketMonitor=1  then   MsgPtr4^.Caption:='<R>'+a;

  a:=UpperCase(a);

  if Copy(a,1,14)='END OF SESSION'  then
  begin
    ClientSocket1.Close;
    goto EXIT;
  end;

  if Copy(a,1,12)='START REPLAY'  then   {Undo}
  begin
    OneHandReplay:=1;

    if st=1  then
    begin
      ClearButton;
      WaitingDummyHand:=0;
      ManualContract:=0;
      BidInitialize;
      SocketSend(SideChr_OH[person1]+' ready for '+SideChr_OH[cside]+'''s bid');
    end else
    begin
      ClearTrick;
      ClearPlay;
      ClearHand;
      ClearButton;
      for i:=0 to 3 do
        for j:=0 to 12 do
          if CardStatus[i,j]=person1 then  CardStatus[i,j]:=4  else
          if (CardStatus[i,j]<=3) or (CardStatus[i,j]=5) then  CardStatus[i,j]:=9;
      st:=1;
      RandomizeHand(hand); { Remake other three hands }
      st:=2;

      for  i := 0 to 3 do    { Recover PSUITMN_ : PSUITMN_ is updated in asmPlay  }
        for  j := 0 to 3 do  {                    Lead suit vs NT promises 3-card }
        begin
          PSUITMN_[j,i]:=psuitmn[i,j,dealno];
          PSUITMX_[j,i]:=psuitmx[i,j,dealno];
        end;
      PlayInitialize;
      DisplayLeadSide;
      ClickWaitingFlag:=0;

      b:=IntToStr(trkno);
      SocketSend(SideChr_OH[person1]+' ready for '+SideChr_OH[pside]+'''s card to trick '+b);
    end;
    goto EXIT;
  end;

  if Copy(a,1,13)='END OF REPLAY'  then  {End of Undo}
  begin
    OneHandReplay:=0;
    if st=1  then
    begin
      SocketSend(SideChr_OH[person1]+' ready for '+SideChr_OH[cside]+'''s bid');
    end else
    begin
      b:=IntToStr(trkno);
      SocketSend(SideChr_OH[person1]+' ready for '+SideChr_OH[pside]+'''s card to trick '+b);
    end;
    goto EXIT;
  end;

  if st<0  then  { Initialize Step }
  begin
    if Pos('SEATED',a)>0  then
    begin
      for i:=0 to 3  do
        if Pos(SideChr_OH[i],a)>0  then  SeatNo:=i;
      ClearHand;
      person1:=SeatNo;
      player[0]:=1;
      player[1]:=1;
      player[2]:=1;
      player[3]:=1;
      player[person1]:=0;
      if NetworkPlayerMode=0 then
      begin
        if person1<=1  then
        begin
          RegardNSasComputer:=1;
          RegardEWasComputer:=0;
        end else
        begin
          RegardNSasComputer:=0;
          RegardEWasComputer:=1;
        end;
      end else
      if NetworkPlayerMode=-1 then
      begin
        RegardNSasComputer:=1;
        RegardEWasComputer:=1;
      end;
      dummychangeflag:=0;
      DisplaySide;
      DisplayMode;
      SocketSend('Micro Bridge Seated');
      if SocketMonitor=0  then  MsgPtr4^.Caption:='Player seated '+SymSidechr[SymbolNo,person1];
      goto EXIT;
    end;

    if Copy(a,1,5)='TEAMS'  then
    begin
      SocketSend(SideChr_OH[person1]+' ready for deal');

      if AutomaticRecording=1  then  SaveLastHandRecord;
      dealtype    :=0;
      StartNextSession1;
      ndeal    := 0;
      nTitleLine:=0;
      StartNextSession2;  { st=0 }
      TEAMMODE_:= PracticeStrategy; {0: Pair mode algorithm
                                    1: Team mode algorithm}
      if SocketMonitor=0  then  MsgPtr4^.Caption:='Ready for deal';
      goto EXIT;
    end;
  end;

  if (Copy(a,1,12)='BOARD NUMBER')  then  { New Deal }
  begin
    st:=1;
    if dealno=0                 then  dealno:=dealno+1  else
    if (PlayedMark[dealno]<>0)  then  dealno:=dealno+1;
    cntrct := ' N  ';

    GetOneHand( a, dealno, vul, dealer, hand );
    DisplayBoardTitle;

    for  i := 0 to 3 do
      for  j := 0 to 3 do
        handsave[i,j] := hand[i,j];

    WaitingDummyHand:=0;
    ManualContract:=0;
    ClearButton;
    BidInitialize;
    if nextbid=0 then
    begin
      TimerPtr^.Enabled:=True;
      TimerPtr^.Interval:=5;
    end else
    begin
      SocketSend(SideChr_OH[person1]+' ready for '+SideChr_OH[cside]+'''s bid');
    end;
    goto EXIT;
  end;

  if st=1  then      { Bid }
  begin
    if SocketMonitor=0  then  MsgPtr4^.Caption:='';
    for k:=0 to 4 do
      if Pos(SideChr_OH[k],a)>0  then
      begin
        if (k=person1) and (OneHandReplay=0)  then   { Echo back case }
        begin
          if SocketMesBuf<>'' then SocketSend(SocketMesBuf); {Send buffered message }
          SocketMesBuf:='';
          goto EXIT;
        end;
        if Pos(PassChar_OH,a)>0  then  bid:=ShortString(PassChar)  else
        if Pos(XXChar_OH,a)>0    then  bid:=ShortString(XXChar)    else { Check before XChar!! }
        if Pos(XChar_OH,a)>0     then  bid:=ShortString(XChar)     else
        begin
          i:=0;
          j:=1;
          while (Pos(BidChar_OH[i,j],a)=0)  do
          begin
            i:=i+1;
            if i=5  then  begin  i:=0; j:=j+1; end;
          end;
          bid:=ShortString(BidChar[i,j]);
        end;
        BidLoop;
        goto EXIT;
      end;

    if Copy(a,1,16)='LET''S START PLAY'  then
    begin
      st:=2;
      for i:=0 to 3 do  handold[person1,i]:='';  {For redraw Card Face hand to change suit sequence}
      ClearBid;
      ClearBidTitle;
      ClearAlt;
      PlayStartBtnPtr^.Visible:=False;
      ButtonBorderPtr^.Visible:=False;
      MainMenuEnabled;
      PlayInitialize;

      if nextplay=1  then
      begin
        ClearPlay;
        DisplayLeadSide;
        ClickWaitingFlag:=0;
        if SocketMonitor=0  then  MsgPtr4^.Caption:='';
        MsgPtr4^.Update;

        b:=IntToStr(trkno);
        SocketSend(SideChr_OH[person1]+' ready for '+SideChr_OH[pside]+'''s card to trick '+b);
        goto EXIT;
      end else
      begin
        TimerPtr^.Enabled:=True;
        TimerPtr^.Interval:=5;
        goto EXIT;
      end;
    end;
  end;

  if (st=2) and (Copy(a,1,13)='DUMMY''S CARDS')  then  { Receive dummy's hand }
  begin
    GetDummyHand( a, dealno, hand );
    WaitingDummyHand:=2;
    if (nextplay=1) or (OneHandReplay=1)  then
    begin
      b:=IntToStr(trkno);
      SocketSend(SideChr_OH[person1]+' ready for '+SideChr_OH[pside]+'''s card to trick '+b);
      DisplayHand;
      if SocketMonitor=0  then  MsgPtr4^.Caption:='';
      goto EXIT;
    end else
    begin
      TimerPtr^.Enabled:=True;
      TimerPtr^.Interval:=5;
      if SocketMonitor=0  then  MsgPtr4^.Caption:='';
      goto EXIT;
    end;
  end;

  if st=2  then      { Play }
  begin
    if SocketMonitor=0  then  MsgPtr4^.Caption:='';
    for k:=0 to 4 do
      if Pos(SideChr_OH[k],a)>0  then
      begin
        if (((k=person1) and (dummy<>person1)) or
            ((k=dummy)   and (person1=decls))) and (OneHandReplay=0) then  { Echo back case}
        begin
          if SocketMesBuf<>'' then SocketSend(SocketMesBuf); {Send buffered message }
          SocketMesBuf:='';
          goto EXIT;
        end;
        j:=Pos('PLAYS',a);
        b:=Copy(a,j+6,2);
        for j:=0 to 3 do
          if Copy(b,1,1)=SuitChr_OH[j]  then  b:=b[2]+b[1];

        i:=0;
        j:=0;
        while b<>CardChar_OH[i,j]  do
        begin
          j:=j+1;
          if j=13  then
          begin
            j:=0;
            i:=i+1;
           if i>3  then  goto EXIT;
          end;
        end;

        if ClickWaitingFlag=1  then    { Cancel waiting for next trick }
        begin
          ClearPlay;
          DisplayLeadSide;
          ClickWaitingFlag:=0;
          TimerPtr^.Enabled:=False;
        end;

        pcard:=ShortString(CardChar[i,j]);
        if not (((pside=person1) and (dummy<>person1)) or  {Skip if Computer's replay}
               ((pside=dummy)   and (person1=decls))) then  UpdateHandHolding;
        PlayLoop;
      end;
  end;

  EXIT:
end;

{****************************************************************************
 *
 *  Table Manager / One Hand Play << Using Socket Interface >>
 *
 *  Using: ClientSocket2, Timer4
 *
 ****************************************************************************}

procedure TFormMain.ClientSocket2Connect(Sender: TObject;
  Socket: TCustomWinSocket);
var
  a:      string;
begin
  if SocketLog=1  then    { Logfile for Debug }
  begin
    AssignFile(NetFile,ExecDir+'MBSocket.Log');
    Rewrite(NetFile);
    SocketLogOpen:=1;
    writeln(NetFile,'<S>=Send to Table Manager');
    writeln(NetFile,'<R>=Receive to buffer');
    writeln(NetFile,'<G>=Get from Buffer');
    writeln(NetFile);
  end;
  a:=IntToStr(TMProtocolVersion);
  SocketSend('Connecting "'+TMProgramName+'" as '+SideChr_OH[person1]+
             ' using protocol version '+a);
  SocketMesBuf:='';
  nSockstringBuff:=0;
  if SocketMonitor=0  then  MsgPtr4^.Caption:='Connected';
  MainMenuEnabled;
  TMTimerPtr^.Interval:=TMTiming;
  TMTimerPtr^.Enabled:=True;
end;

procedure TFormMain.ClientSocket2Disconnect(Sender: TObject;
  Socket: TCustomWinSocket);
begin
  if SocketLogOpen=1  then  CloseFile(NetFile);
  SocketLogOpen:=0;
  st:=-1;
  MsgPtr4^.Caption:='Disconnected';
  MainMenuEnabled;
end;

procedure TFormMain.ClientSocket2Read(Sender: TObject;
  Socket: TCustomWinSocket);
var
  a:   string;
const
  CrLf:    string=#13+#10;

begin
  a:=String(Socket.ReceiveText);
  if SocketLogOpen=1  then   write(NetFile,'<R>'+a);
  if SocketMonitor=1  then   MsgPtr4^.Caption:='<R>'+a;

  a:=UpperCase(a);
  while Copy(a,1,1)         = ' ' do  Delete (a,1,1);         {Delete leading space}
  if a<>''  then
  begin
    while Copy(a,Length(a),1) = ' ' do  Delete (a,Length(a),1); {Delete trailing space}

    while a<>''  do
    begin
      if Pos(CrLf, a) > 0  then
      begin
        nSockStringBuff:=nSockStringBuff+1;   { Save to buffer }
        SockStringBuff[nSockStringBuff]:=Copy(a,1,Pos(CrLf, a)+1);
        Delete(a,1,Pos(CrLf, a)+1);
      end  else
      begin
        nSockStringBuff:=nSockStringBuff+1;   { Save to buffer }
        SockStringBuff[nSockStringBuff]:=a;
        a:='';
      end;
    end;
  end;
end;

function GetSockString(var Str: string): Boolean;
var
  i:   integer;
begin
 If nSockStringBuff=0 then
 begin
   GetSockString:=False;
 end else
 begin
   Str:=SockStringBuff[1];
   nSockStringBuff:=nSockStringBuff-1;
   if nSockStringBuff>0 then
       for i:=1 to nSockStringBuff do SockStringBuff[i]:=SockStringBuff[i+1];
   if SocketLogOpen=1  then   write(NetFile,'<G>'+Str);
   GetSockString:=True;
 end;
end;

procedure GetBidInfoAutomatically(a: string);

procedure GetMinMax(d: string; var imin, imax, ierr: integer);
var
  e:  string;
label
  EXIT;
begin
  if Length(d)<3  then
  begin
    ierr:=1;
    goto EXIT;
  end;

  if d[2]='-'  then
  begin
    e:=d[1];
    Val(e,imin,ierr);  if ierr<>0  then  goto EXIT;
    e:=Copy(d,3,Length(d)-2);
    Val(e,imax,ierr);  if ierr<>0  then  goto EXIT;
  end else
  if d[3]='-'  then
  begin
    e:=d[1]+d[2];
    Val(e,imin,ierr);  if ierr<>0  then  goto EXIT;
    e:=Copy(d,4,Length(d)-3);
    Val(e,imax,ierr);  if ierr<>0  then  goto EXIT;
  end else
  begin
    ierr:=1;
  end;

  if imin>imax  then  ierr:=1;

  EXIT:
end; {GetMinMax}

var
  b,c:  string;
  i,imin,imax,ierr:  integer;
label
  EXIT;
begin
  ierr:=0;
  if Pos('ALERT.',a)>0  then  i:=Pos('ALERT.',a)  else
  if Pos('INFOS.',a)>0  then  i:=Pos('INFOS.',a)  else
  goto EXIT;

  ierr:=1;
  b:=Copy(a,i+6,Length(a)-i-5);
  c:='';
  for i:=1 to Length(b)  do  { Delete space until '.' }
  begin
    if b[i]='.'   then  begin  c:=c+','; break;  end;
    if b[i]<>' '  then  c:=c+b[i];
  end;
  if c=''  then  goto EXIT;
  if c[Length(c)]<>','  then  c:=c+',';

  if Pos('HCP=',c)>0  then   { Get HCP info }
  begin
    i:=Pos('HCP=',c);
    b:=Copy(c,i+4,Length(c)-i-3);
    i:=Pos(',',b);
    GetMinMax(Copy(b,1,i-1),imin,imax,ierr);
    if ierr<>0  then  goto EXIT;
    if imin>QHCPMN_[cside]  then  QHCPMN_[cside]:=imin;
    if imax<QHCPMX_[cside]  then  QHCPMX_[cside]:=imax;
    if imin>OHCPMN_[cside]  then  OHCPMN_[cside]:=imin;
    if imax<OHCPMX_[cside]  then  OHCPMX_[cside]:=imax;
  end;

  if Pos('TOTAL=',c)>0  then   { Get Total point info }
  begin
    i:=Pos('TOTAL=',c);
    b:=Copy(c,i+6,Length(c)-i-5);
    i:=Pos(',',b);
    GetMinMax(Copy(b,1,i-1),imin,imax,ierr);
    if ierr<>0  then  goto EXIT;
    if imin>OTPMN_[cside]  then  OTPMN_[cside]:=imin;
    if imax<OTPMX_[cside]  then  OTPMX_[cside]:=imax;
  end;

  if Pos('C=',c)>0  then   { Get Club info }
  begin
    i:=Pos('C=',c);
    b:=Copy(c,i+2,Length(c)-i-1);
    i:=Pos(',',b);
    GetMinMax(Copy(b,1,i-1),imin,imax,ierr);
    if ierr<>0  then  goto EXIT;
    if imin>QSUITMN_[0,cside]  then  QSUITMN_[0,cside]:=imin;
    if imax<QSUITMX_[0,cside]  then  QSUITMX_[0,cside]:=imax;
    if imin>OSUITMN_[0,cside]  then  OSUITMN_[0,cside]:=imin;
    if imax<OSUITMX_[0,cside]  then  OSUITMX_[0,cside]:=imax;
  end;

  if Pos('D=',c)>0  then   { Get Diamond info }
  begin
    i:=Pos('D=',c);
    b:=Copy(c,i+2,Length(c)-i-1);
    i:=Pos(',',b);
    GetMinMax(Copy(b,1,i-1),imin,imax,ierr);
    if ierr<>0  then  goto EXIT;
    if imin>QSUITMN_[1,cside]  then  QSUITMN_[1,cside]:=imin;
    if imax<QSUITMX_[1,cside]  then  QSUITMX_[1,cside]:=imax;
    if imin>OSUITMN_[1,cside]  then  OSUITMN_[1,cside]:=imin;
    if imax<OSUITMX_[1,cside]  then  OSUITMX_[1,cside]:=imax;
  end;

  if Pos('H=',c)>0  then   { Get Heart info }
  begin
    i:=Pos('H=',c);
    b:=Copy(c,i+2,Length(c)-i-1);
    i:=Pos(',',b);
    GetMinMax(Copy(b,1,i-1),imin,imax,ierr);
    if ierr<>0  then  goto EXIT;
    if imin>QSUITMN_[2,cside]  then  QSUITMN_[2,cside]:=imin;
    if imax<QSUITMX_[2,cside]  then  QSUITMX_[2,cside]:=imax;
    if imin>OSUITMN_[2,cside]  then  OSUITMN_[2,cside]:=imin;
    if imax<OSUITMX_[2,cside]  then  OSUITMX_[2,cside]:=imax;
  end;

  if Pos('S=',c)>0  then   { Get Spade info }
  begin
    i:=Pos('S=',c);
    b:=Copy(c,i+2,Length(c)-i-1);
    i:=Pos(',',b);
    GetMinMax(Copy(b,1,i-1),imin,imax,ierr);
    if ierr<>0  then  goto EXIT;
    if imin>QSUITMN_[3,cside]  then  QSUITMN_[3,cside]:=imin;
    if imax<QSUITMX_[3,cside]  then  QSUITMX_[3,cside]:=imax;
    if imin>OSUITMN_[3,cside]  then  OSUITMN_[3,cside]:=imin;
    if imax<OSUITMX_[3,cside]  then  OSUITMX_[3,cside]:=imax;
  end;

  for  i := 0 to 3 do
  begin
    AUTOSET_[i]:=0;
  end;
  AUTOSET_[cside]:=1;

  EXIT:
  if (ierr<>0) and (SocketLogOpen=1)  then  writeln(NetFile,'<!> Bid information format error.');
  if (ierr<>0) and (SocketMonitor=1)  then  MsgPtr4^.Caption:='<!> Bid information format error.';
end;


procedure TFormMain.Timer4Timer(Sender: TObject);
var
  i,j,k: integer;
  a:     string;
  b:     string;
label  EXIT;
begin
  TMTimerPtr^.Enabled:=False;
  if not GetSockString(a)  then  goto EXIT;

  if Copy(a,1,10)='DISCONNECT'  then
  begin
    ClientSocket2.Close;
    goto EXIT;
  end;

  if Copy(a,1,14)='END OF SESSION'  then  goto EXIT;

  if (TMProtocolVersion>=18) and (Copy(a,1,6)='TIMING')  then  goto EXIT;

  if st<0  then  { Initialize Step }
  begin
    if Pos('SEATED',a)>0  then
    begin
      player[0]:=1;
      player[1]:=1;
      player[2]:=1;
      player[3]:=1;
      player[person1]:=0;
      if NetworkPlayerMode=0 then
      begin
        if person1<=1  then
        begin
          RegardNSasComputer:=1;
          RegardEWasComputer:=0;
        end else
        begin
          RegardNSasComputer:=0;
          RegardEWasComputer:=1;
        end;
      end else
      if NetworkPlayerMode=-1 then
      begin
        RegardNSasComputer:=1;
        RegardEWasComputer:=1;
      end;

      dummychangeflag:=0;
      DisplaySide;
      DisplayMode;
      SocketSend(SideChr_OH[person1]+' ready for teams');
      if SocketMonitor=0  then  MsgPtr4^.Caption:='Player seated '+SymSidechr[SymbolNo,person1];
    goto EXIT;
    end;

    if Copy(a,1,5)='TEAMS'  then
    begin
      if AutomaticRecording=1  then  SaveLastHandRecord;
      dealtype    :=0;
      StartNextSession1;
      ndeal    := 0;
      nTitleLine:=0;
      StartNextSession2;  { st=0 }
      BoardInfoBuf:='';
      TEAMMODE_:= PracticeStrategy; {0: Pair mode algorithm
                                     1: Team mode algorithm}
      SocketSend(SideChr_OH[person1]+' ready to start');
      if SocketMonitor=0  then  MsgPtr4^.Caption:='Ready for deal';
      goto EXIT;
    end;
  end;

  if Copy(a,1,14)='START OF BOARD'  then
  begin
    SocketSend(SideChr_OH[person1]+' ready for deal');
    goto EXIT;
  end;

  if (Copy(a,1,12)='BOARD NUMBER')  then  { New Deal - Board Information Part }
  begin
    BoardInfoBuf:=a;   { Save Board Info part and wait the Hand part }
    if TMProtocolVersion>=17  then  SocketSend(SideChr_OH[person1]+' ready for cards');
    goto EXIT;
  end;

  if Pos(SideChr_OH[person1]+'''S CARDS',a)>0  then  { New Deal - Hand Part }
  begin
    a:=BoardInfoBuf+a;
    BoardInfoBuf:='';
    st:=1;
    if dealno=0                 then  dealno:=dealno+1  else
    if (PlayedMark[dealno]<>0)  then  dealno:=dealno+1;
{***** Max 96 boards play *****}
    if dealno>32  then
    begin
      if n32BoardsBlock=0 then
      begin
        n32BoardsBlock:=n32BoardsBlock+1;
        if AutomaticRecording=1  then  SaveLastHandRecord;
        n32BoardsBlock:=n32BoardsBlock+1;
      end else
      begin
        if AutomaticRecording=1  then  SaveLastHandRecord;
        n32BoardsBlock:=n32BoardsBlock+1;
      end;

      dealno:=1;
      for i := 1 to 32 do  PlayedMark[i]:=0;
    end;
{*******************************}
    cntrct := ' N  ';

    GetOneHand( a, dealno, vul, dealer, hand );
    DisplayBoardTitle;

    for  i := 0 to 3 do
      for  j := 0 to 3 do
        handsave[i,j] := hand[i,j];

    WaitingDummyHand:=0;
    ManualContract:=0;
    ClearButton;
    BidInitialize;
    if nextbid=0 then
    begin
      TimerPtr^.Enabled:=True;
      TimerPtr^.Interval:=5;
    end else
    begin
      if BidWaitForViewingTM=1  then  Wait500mSec;
      if BidWaitForViewingTM>=2 then  WaitOneSec;
      SocketSend(SideChr_OH[person1]+' ready for '+SideChr_OH[cside]+'''s bid');
    end;
    goto EXIT;
  end;

  if st=1  then      { Bid }
  begin
    if SocketMonitor=0  then  MsgPtr4^.Caption:='';

    if (Pos(SideChr_OH[person1]+' TO LEAD',a)>0) or { <== Openig Leader or}
       (Copy(a,1,16)='LET''S START PLAY')  then     { <== Other player.   }
                                               { LET'S START PLAY is not from TM but }
    begin                                      { added at the end of BidLoop routine }
      st:=2;
      for i:=0 to 3 do  handold[person1,i]:='';  {For redraw Card Face hand to change suit sequence}
      ClearBid;
      ClearBidTitle;
      ClearAlt;
      PlayStartBtnPtr^.Visible:=False;
      ButtonBorderPtr^.Visible:=False;
      MainMenuEnabled;
      PlayInitialize;

      if nextplay=1  then
      begin
        ClearPlay;
        DisplayLeadSide;
        ClickWaitingFlag:=0;
        if SocketMonitor=0  then  MsgPtr4^.Caption:='';
        MsgPtr4^.Update;

        b:=IntToStr(trkno);
        SocketSend(SideChr_OH[person1]+' ready for '+SideChr_OH[pside]+'''s card to trick '+b);
        goto EXIT;
      end else
      begin
        TimerPtr^.Enabled:=True;
        TimerPtr^.Interval:=5;
        goto EXIT;
      end;
    end;

    for k:=0 to 4 do                          { Other player's bid }
      if Pos(SideChr_OH[k],a)>0  then
      begin
        if Pos(PassChar_OH,a)>0  then  bid:=ShortString(PassChar)  else
        if Pos(XXChar_OH,a)>0    then  bid:=ShortString(XXChar)    else { Check before XChar!! }
        if Pos(XChar_OH,a)>0     then  bid:=ShortString(XChar)     else
        begin
          i:=0;
          j:=1;
          while (Pos(BidChar_OH[i,j],a)=0)  do
          begin
            i:=i+1;
            if i=5  then  begin  i:=0; j:=j+1; end;
          end;
          bid:=ShortString(BidChar[i,j]);
        end;

        if ((RegardNSasComputer=1) and (cside>=2)) or
           ((RegardEWasComputer=1) and (cside<=1)) then
        begin
          if OlympusProject=0  then  { Show Dialog when alerted (Manual input mode) }
          begin
            if (Pos('ALERT.',a)>0) and (TMAlertIgnored=0)  then
            begin
              i:=Pos('ALERT.',a);
              TMAlertString:=LowerCase(Copy(a,i+6,Length(a)-i-5));

              if BidInfoSimpleDialog=0  then
              begin
                DilgBinf:=TDilgBinf.Create(Application);
                DilgBinf.ShowModal;
                DilgBinf.Release;
              end else
              begin
                DilgBin2:=TDilgBin2.Create(Application);
                DilgBin2.ShowModal;
                DilgBin2.Release;
              end;
            end;
          end else  { Automatically process alert and other information (OlympusProject mode) }
          begin
            GetBidInfoAutomatically(a);
          end;
        end;

        BidLoop;
        goto EXIT;
      end;

  end;

  if (st=2) and (Copy(a,1,13)='DUMMY''S CARDS')  then  { Receive dummy's hand }
  begin
    GetDummyHand( a, dealno, hand );
    WaitingDummyHand:=2;

    if (nextplay=1) then
    begin
      b:=IntToStr(trkno);
      SocketSend(SideChr_OH[person1]+' ready for '+SideChr_OH[pside]+'''s card to trick '+b);
      DisplayHand;
      if SocketMonitor=0  then  MsgPtr4^.Caption:='';
      goto EXIT;
    end else
    begin
      TimerPtr^.Enabled:=True;
      TimerPtr^.Interval:=5;
      if SocketMonitor=0  then  MsgPtr4^.Caption:='';
      goto EXIT;
    end;
  end;

  if (st=2) and (Pos(' TO LEAD',a)>0)  then  { Leader }
  begin
    TimerPtr^.Enabled:=True;
    TimerPtr^.Interval:=5;
    if SocketMonitor=0  then  MsgPtr4^.Caption:='';
    goto EXIT;
  end;

  if st=2  then      { Other player's play }
  begin
    if SocketMonitor=0  then  MsgPtr4^.Caption:='';
    for k:=0 to 4 do
      if Pos(SideChr_OH[k],a)>0  then
      begin
        j:=Pos('PLAYS',a);
        b:=Copy(a,j+6,2);
        for j:=0 to 3 do
          if Copy(b,1,1)=SuitChr_OH[j]  then  b:=b[2]+b[1];

        i:=0;
        j:=0;
        while b<>CardChar_OH[i,j]  do
        begin
          j:=j+1;
          if j=13  then
          begin
            j:=0;
            i:=i+1;
           if i>3  then  goto EXIT;
          end;
        end;

        if ClickWaitingFlag=1  then    { Cancel waiting for next trick }
        begin
          ClearPlay;
          DisplayLeadSide;
          ClickWaitingFlag:=0;
          TimerPtr^.Enabled:=False;
        end;

        pcard:=ShortString(CardChar[i,j]);
        if not (((pside=person1) and (dummy<>person1)) or  {Skip if Computer's replay}
               ((pside=dummy)   and (person1=decls))) then  UpdateHandHolding;
        PlayLoop;
      end;
  end;

  EXIT:
  TMTimerPtr^.Interval:=TMTiming;
  TMTimerPtr^.Enabled:=True;
end;

{****************************************************************************
 *
 *  Bridge Robot / OneHandPlay=3 << Using Named Pipe Interface >>
 *
 *  Using: Timer5
 *
 ****************************************************************************}

procedure TFormMain.Timer5Timer(Sender: TObject);
var
  i,j:   integer;
  a:     String;
  b:     AnsiString;    {inpu buffer}
  BytesAvailable: dword;

label  EXIT1, EXIT2, EXIT3;

begin
  PipeTimerPtr^.Enabled:=False;

{***** Read from Pipe *****}

  BrokenPipe:= false;
  try
    Pipe.Peek(BytesAvailable);
  except
    BrokenPipe:= true;
    MsgPtr4^.Caption:='Pipe is bloken';
  end;

  if BrokenPipe then
  begin
    if PipeLogOpen=1  then   writeln(NetFile,'Pipe has been closed.');
    Close;
    goto EXIT3;
  end;

  if BytesAvailable<=0 then  goto EXIT2;
  MsgPtr4^.Caption:='';

  try
    Pipe.ReadStr(b);
  except
    BrokenPipe:= true;
    MsgPtr4^.Caption:='Pipe is bloken';
  end;

  if BrokenPipe then
  begin
    if PipeLogOpen=1  then   writeln(NetFile,'Pipe has been closed.');
    Close;
    goto EXIT3;
  end;
  if PipeLogOpen=1  then   writeln(NetFile,'<R>'+b);

{***** Check input command *****}

  a:=UpperCase(String(b));

  if PipeInitialState  then   { First Command (st<0) ==> Initial Setting }
  begin
    if AutomaticRecording=1  then  SaveLastHandRecord;
    dealtype    :=0;
    StartNextSession1;
    ndeal    := 0;
    nTitleLine:=0;
    StartNextSession2;  { st=0 }
    TEAMMODE_:= PracticeStrategy; {0: Pair mode algorithm
                                   1: Team mode algorithm}

    PipeVulString   :='';
    PipeDealerString:='';
    PipeHandString  :='';

    PipeInitialState:=False;
  end;

  if Copy(a,1,3)='NEW'  then
  begin
    st:=0;
    PipeVulString   :='';
    PipeDealerString:='';
    PipeHandString  :='';
    goto EXIT1;
  end;

  if Copy(a,1,10)='SETSCORING'  then
  begin
    if Pos('IMP',a)>0  then  PracticeStrategy:= 1  else
    if Pos('MP',a)>0   then  PracticeStrategy:= 0;
    TEAMMODE_:= PracticeStrategy; {0: Pair mode algorithm
                                   1: Team mode algorithm}
    goto EXIT1;
  end;

  if Copy(a,1,11)='SETNSSYSTEM'  then
  begin
    bidsysNS:=Copy(a,13,3);
    LoadBidsys;
    DisplayMode;
    if AlreadyBrowseNS  then
    begin
      AlreadyBrowseNS:=False;
      FormBrow.Outline1.Clear;
    end;
    goto EXIT1;
  end;

  if Copy(a,1,11)='SETEWSYSTEM'  then
  begin
    bidsysEW:=Copy(a,13,3);
    LoadBidsys;
    DisplayMode;
    if AlreadyBrowseEW  then
    begin
      AlreadyBrowseEW:=False;
      FormBrow.Outline2.Clear;
    end;
    goto EXIT1;
  end;

  if Copy(a,1,8)='SETROBOT'  then
  begin
    for i:=0 to 3  do
      if Pos(SideChr_OH[i],a)>0  then  SeatNo:=i;
    ClearHand;
    person1:=SeatNo;
    player[0]:=1;
    player[1]:=1;
    player[2]:=1;
    player[3]:=1;
    player[person1]:=0;
    dummychangeflag:=0;
    DisplaySide;
    DisplayMode;
    goto EXIT1;
  end;

  if Copy(a,1,4)='QUIT'  then
  begin
    PipeSend('OK');
    Close;
    goto EXIT3;
  end;

  if Copy(a,1,7)='SETVULN'  then
  begin
    PipeVulString:=Copy(a,9,4);
    goto EXIT1;
  end;

  if Copy(a,1,9)='SETDEALER'  then
  begin
    PipeDealerString:=Copy(a,11,5);
    goto EXIT1;
  end;

  if (Copy(a,1,7)='SETHAND') and (st=0) then  { Player's hand }
  begin
    PipeHandString:=Copy(a,11,Length(a)-10);
    goto EXIT1;
  end;

  if (st=1) and ((Copy(a,1,4)='PLAY') or
     (Copy(a,1,8)='PLAYMADE') or (Copy(a,1,7)='SETHAND')) then  { Play start }
  begin
    st:=2;
    for i:=0 to 3 do  handold[person1,i]:='';  {For redraw Card Face hand to change suit sequence}
    ClearBid;
    ClearBidTitle;
    ClearAlt;
    PlayStartBtnPtr^.Visible:=False;
    ButtonBorderPtr^.Visible:=False;
    MainMenuEnabled;
    PlayInitialize;

    if nextplay=1  then
    begin
      ClearPlay;
      DisplayLeadSide;
      ClickWaitingFlag:=0;
    end;
  end;

  if (Copy(a,1,7)='SETHAND') and (st=2) then  { Dummy's hand }
  begin
    GetDummyHandRobot( Copy(a,11,Length(a)-10), dealno, hand );
    DisplayHand;
    goto EXIT1;
  end;

  if Copy(a,1,7)='BIDMADE' then    { Bid by Server }
  begin
    OneHandReplay:=1;
    a:=Copy(a+'  ',9,Length(a+'  ')-8);
    if Pos(PassChar,a)>0  then  bid:=ShortString(PassChar)  else
    if Pos(XXChar,a)>0    then  bid:=ShortString(XXChar)    else { Check before XChar!! }
    if Pos(XChar,a)>0     then  bid:=ShortString(XChar)     else
    begin
      i:=0;
      j:=1;
      while (Pos(BidChar[i,j],a)=0)  do
      begin
        i:=i+1;
        if i=5  then  begin  i:=0; j:=j+1; end;
      end;
      bid:=ShortString(BidChar[i,j]);
    end;
    BidLoop;
    OneHandReplay:=0;
    goto EXIT1;
  end;

  if (Copy(a,1,3)='BID') and (Copy(a,1,7)<>'BIDMADE') then    { Bid by computer }
  begin
    OneHandReplay:=0;
    BidLoop;
    goto EXIT2;
  end;

  if Copy(a,1,8)='PLAYMADE' then    { Play by Server }
  begin
    if turn = 1  then
    begin
      ClearPlay;
      if nextplay<>4  then  DisplayLeadSide;
    end;

    OneHandReplay:=1;
    a:=Copy(a,10,Length(a)-9);
    i:=0;
    j:=0;
    while Pos(CardChar_OH[i,j],a)=0 do
    begin
      j:=j+1;
      if j=13  then
      begin
        j:=0;
        i:=i+1;
       if i>3  then  goto EXIT2;
      end;
    end;

    pcard:=ShortString(CardChar[i,j]);
    UpdateHandHolding;
    PlayLoop;
    OneHandReplay:=0;

    if nextplay=4  then  DisplayScore;
    goto EXIT1;
  end;

  if (Copy(a,1,4)='PLAY') and (Copy(a,1,8)<>'PLAYMADE') then    { Play by computer }
  begin
    if turn = 1  then
    begin
      ClearPlay;
      if nextplay<>4  then  DisplayLeadSide;
    end;
    OneHandReplay:=0;
    PlayLoop;
    if nextplay=4  then  DisplayScore;
    goto EXIT2;
  end;


  EXIT1:
  if (st=0) and (PipeVulString<>'') and (PipeDealerString<>'')
            and (PipeHandString<>'')  then                        { New Deal ? }
  begin
    st:=1;
    if dealno=0                 then  dealno:=dealno+1  else
    if (PlayedMark[dealno]<>0)  then  dealno:=dealno+1;
    if dealno>32  then  dealno:=32;
    PlayedMark[dealno]:=0;
    cntrct := ' N  ';

    GetOneHandRobot( PipeVulString, PipeDealerString, PipeHandString, dealno,
                     vul, dealer, hand );
    PipeVulString   :='';
    PipeDealerString:='';
    PipeHandString  :='';

    DisplayBoardTitle;

    for  i := 0 to 3 do
      for  j := 0 to 3 do
        handsave[i,j] := hand[i,j];

    ManualContract:=0;
    ClearButton;
    BidInitialize;
  end;

  PipeSend('OK');

  EXIT2:
  PipeTimerPtr^.Interval:=PipeTiming;
  PipeTimerPtr^.Enabled:=True;

  EXIT3:
end;

procedure TFormMain.NEXTTRCacheOffCmdClick(Sender: TObject);
begin
  if NEXTTRCacheOffCmd.Checked then  NEXTTRCacheOffCmd.Checked:=False
                               else  NEXTTRCacheOffCmd.Checked:=True;
  if NEXTTRCacheOffCmd.Checked then  NEXTTRCACHEOFF_:=1
                               else  NEXTTRCACHEOFF_:=0;
end;

end.
