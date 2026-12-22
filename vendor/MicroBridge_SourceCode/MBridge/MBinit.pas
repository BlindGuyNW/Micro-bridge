unit MBinit;

interface

uses
  Windows, SysUtils, Messages, Classes, Graphics, Controls,
  Forms, Dialogs, Inifiles, Registry, Math, UnitOpen, UnitLang,
  MBglob, asmGlob, MBmesE, MBmesJ, MBmes3, MButil, MBdisp, PipeObjs;

procedure StartUp;
procedure InitVariable;
procedure AllocateBidsysArea;
procedure LoadBidsys;

implementation

procedure StartUp;
var
  IniFile:        TIniFile;
  ChkDigit:       longint;
  k1, k2, k3:     longint;
  i:              integer;

label
  CHK_CD;

begin
  FormOpen:=TFormOpen.Create(Application);
  FormOpen.Show;
  FormOpen.Update;

  EndprocessFlag := 1;  {Endprocess Off until initilization completed}
  ScreenSize:=-1;       {Unknown}
  NetConnected      :=False;
  NetPlayOpened     :=False;
  AppProcessMessages:=False;
  Mes:=StrAlloc(400);   {Error Message}
  zError:=StrAlloc(16); {Message Title}
  zInfo :=StrAlloc(16); {Message Title}
  zConf :=StrAlloc(16); {Message Title}
  zWarn :=StrAlloc(16); {Message Title}

  ExecDir:=ExtractFilePath(Application.ExeName);

  for i:=1 to  Length(ExecDir)-1 do
     if ExecDir[i]='\'  then  InstallDir:=Copy(ExecDir,1,i);

  bidpath:=InstallDir+'bidsys\';
  CardPath:=InstallDir+'card\';
  SoundPath:=InstallDir+'wave\';
  HelpPath:=InstallDir+'bin\';

  {Read default option values from MB.INI file}

  IniFile:=TIniFile.Create(ExecDir+'MB.INI');
  with IniFile do
  begin
   if LocalizationCode=2  then
   begin
    SymbolNo           :=ReadInteger(Section1,'SymbolNo',1);   {Default French}
    bidsysNS           :=ReadString (Section1,'BiddingSystemNS','FRE');
    bidsysEW           :=ReadString (Section1,'BiddingSystemEW','FRE');
   end else
   begin
    SymbolNo           :=ReadInteger(Section1,'SymbolNo',0);   {Default English}
    bidsysNS           :=ReadString (Section1,'BiddingSystemNS','SAY');
    bidsysEW           :=ReadString (Section1,'BiddingSystemEW','SAY');
   end;
   COMPDBL_            :=ReadInteger(Section1,'CompetitiveDouble',1);
   language            :=ReadInteger(Section1,'Language',-1);
   person1             :=ReadInteger(Section1,'YourSeat',1);
   pmode               :=ReadInteger(Section1,'PlayerMode',1);
   if pmode=2  then  pmode:=1;
   player[0]           :=ReadInteger(Section1,'ControlNorth',0);
   player[1]           :=ReadInteger(Section1,'ControlSouth',0);
   player[2]           :=ReadInteger(Section1,'ControlEast',0);
   player[3]           :=ReadInteger(Section1,'ControlWest',0);
   dmode               :=ReadInteger(Section1,'HandDisplayMode',0);
   ShowCardBack        :=ReadInteger(Section1,'ShowCardBack',1);
   plevel              :=ReadInteger(Section1,'PlayLevel',5);
   ThreadNumberSetting :=ReadInteger(Section1,'ThreadNumberSetting',-1);

   if (ThreadNumberSetting<>0)  and (ThreadNumberSetting<>1)  and
      (ThreadNumberSetting<>2)  and (ThreadNumberSetting<>4)  and
      (ThreadNumberSetting<>6)  and (ThreadNumberSetting<>8)  and
      (ThreadNumberSetting<>12) and (ThreadNumberSetting<>16)
      then  ThreadNumberSetting:=-1;

   ThreadNumber:=ThreadNumberSetting;
   if ThreadNumberSetting=-1 then
   begin
     ThreadNumber:=0;
     if System.CpuCount>=2  then  ThreadNumber:=2;
     if System.CpuCount>=4  then  ThreadNumber:=4;
     if System.CpuCount>=6  then  ThreadNumber:=6;
     if System.CpuCount>=8  then  ThreadNumber:=8;
     if System.CpuCount>=12 then  ThreadNumber:=12;
     if System.CpuCount>=16 then  ThreadNumber:=16;
   end;
   fixedmode           :=ReadInteger(Section1,'FixRandom',1);
   DoubleDummyDefense  :=ReadInteger(Section1,'DoubleDummyDefense',0);
   DoubleDummyPartner  :=ReadInteger(Section1,'DoubleDummyPartner',0);
   PracticeStrategy    :=ReadInteger(Section1,'PracticeStrategy',1);

   SpecifyOpeningLead  :=ReadInteger(Section1,'SpecifyOpeningLead',0);
   ShowActionButtons   :=ReadInteger(Section1,'ShowActionButtons',0);

   blevelns            :=ReadInteger(Section1,'BiddingAggressivenessNS',2);
   blevelew            :=ReadInteger(Section1,'BiddingAggressivenessEW',2);
   LightPenaltyDouble  :=ReadInteger(Section1,'LightPenaltyDouble',0);
   TableTopColor       :=IniFile.ReadInteger(Section1,'TableTopColor',1);
   TableTopUserColor   :=IniFile.ReadInteger(Section1,'TableTopUserColor',clGreen);

   CL_options          :=ReadInteger(Section1,'ClosedRoomOptions',0);
   CL_plevel           :=ReadInteger(Section1,'ClosedRoomPlayLevel',5);
   CL_blevelns         :=ReadInteger(Section1,'ClosedRoomBiddingAggressivenessNS',2);
   CL_blevelew         :=ReadInteger(Section1,'ClosedRoomBiddingAggressivenessEW',2);
   if LocalizationCode=2  then
   begin
    CL_bidsysNS        :=ReadString (Section1,'ClosedRoomBiddingSystemNS','FRE');
    CL_bidsysEW        :=ReadString (Section1,'ClosedRoomBiddingSystemEW','FRE');
   end else
   begin
    CL_bidsysNS        :=ReadString (Section1,'ClosedRoomBiddingSystemNS','SAY');
    CL_bidsysEW        :=ReadString (Section1,'ClosedRoomBiddingSystemEW','SAY');
   end;

   CL_ThreadNumberSetting :=ReadInteger(Section1,'ClosedRoomThreadNumberSetting',-1);

   if (CL_ThreadNumberSetting<>0)  and (CL_ThreadNumberSetting<>1)  and
      (CL_ThreadNumberSetting<>2)  and (CL_ThreadNumberSetting<>4)  and
      (CL_ThreadNumberSetting<>6)  and (CL_ThreadNumberSetting<>8)  and
      (CL_ThreadNumberSetting<>12) and (CL_ThreadNumberSetting<>16) 
      then  CL_ThreadNumberSetting:=-1;

   CL_ThreadNumber:=CL_ThreadNumberSetting;
   if CL_ThreadNumberSetting=-1 then
   begin
     CL_ThreadNumber:=0;
     if System.CpuCount>=2  then  CL_ThreadNumber:=2;
     if System.CpuCount>=4  then  CL_ThreadNumber:=4;
     if System.CpuCount>=6  then  CL_ThreadNumber:=6;
     if System.CpuCount>=8  then  CL_ThreadNumber:=8;
     if System.CpuCount>=12 then  CL_ThreadNumber:=12;
     if System.CpuCount>=16 then  CL_ThreadNumber:=16;
   end;

   claimsw             :=ReadInteger(Section1,'Claim',1);
   concedesw           :=ReadInteger(Section1,'Concede',1);
   t10sw               :=ReadInteger(Section1,'T-10',1);  {'T'}
   altsw               :=ReadInteger(Section1,'Alert',1);
   soundsw             :=ReadInteger(Section1,'Sound',1);
   dupscoresw          :=ReadInteger(Section1,'DisplayDuplicateScore',1);
   BecomeDecls         :=ReadInteger(Section1,'BecomeDeclarer',0);
   TakeDeclsSeat       :=ReadInteger(Section1,'TakeDeclarersSeat',1);
   KeyboardPlay        :=ReadInteger(Section1,'KeyboardPlay',1);
   StayBottom          :=ReadInteger(Section1,'StayAtBottom',0);
   DelayAfterTrick     :=ReadInteger(Section1,'DelayAfterTrick',1000);
   if DelayAfterTrick<0    then  DelayAfterTrick:=0;
   if DelayAfterTrick>9999 then  DelayAfterTrick:=9999;
   if language=1
     then PairsScoring :=ReadInteger(Section1,'PairsScoring',0)  {Japanese}
     else PairsScoring :=ReadInteger(Section1,'PairsScoring',1); {Others}

   BitmapBidBtn        :=ReadInteger(Section1,'BitmapBidBtn',1);
   CardFaceType        :=ReadString (Section1,'CardFaceType','');
   CardBackType        :=ReadString (Section1,'CardBackType','1');
   CardDisplayType     :=ReadInteger(Section1,'CardDisplayType',0);
   ScreenSizeMax       :=ReadInteger(Section1,'ScreenSizeMax',3);
   ShowOpeningInfo     :=ReadInteger(Section1,'ShowInfoMB',1);

   BidTiming           :=ReadInteger(Section1,'BidTiming',250); {msec}
   PlayTiming          :=ReadInteger(Section1,'PlayTiming',50); {msec}
   NetPlayerType       :=ReadInteger(Section2,'PlayerType',0);
   NetDir              :=ReadString (Section2,'NetworkDirectory','');

   NetTiming           :=ReadInteger(Section2,'NetTiming',250);  {msec}
   NetDelay            :=ReadInteger(Section2,'NetDelay',80);    {msec, should be greater than 60}
   IODelay             :=ReadInteger(Section2,'IODelay',50);     {msec, Delay between AssignFile and}
                                                                 {Rewrite function through network}

   LeadFromAKSuitNS    :=ReadInteger(Section3,'LeadFromAKSuitNS',1);
   LeadFromAKSuitEW    :=ReadInteger(Section3,'LeadFromAKSuitEW',1);
   LeadFromAKNtNS      :=ReadInteger(Section3,'LeadFromAKNtNS',1);
   LeadFromAKNtEW      :=ReadInteger(Section3,'LeadFromAKNtEW',1);
   LengthLeadSuitNS    :=ReadInteger(Section3,'LengthLeadSuitNS',0);
   LengthLeadSuitEW    :=ReadInteger(Section3,'LengthLeadSuitEW',0);
   LengthLeadNtNS      :=ReadInteger(Section3,'LengthLeadNtNS',0);
   LengthLeadNtEW      :=ReadInteger(Section3,'LengthLeadNtEW',0);
   LeadFromxxxSuitNS   :=ReadInteger(Section3,'LeadFromxxxSuitNS',0);
   LeadFromxxxSuitEW   :=ReadInteger(Section3,'LeadFromxxxSuitEW',0);
   LeadFromxxxNtNS     :=ReadInteger(Section3,'LeadFromxxxNtNS',0);
   LeadFromxxxNtEW     :=ReadInteger(Section3,'LeadFromxxxNtEW',0);
   LeadFromxxxxSuitNS  :=ReadInteger(Section3,'LeadFromxxxxSuitNS',0);
   LeadFromxxxxSuitEW  :=ReadInteger(Section3,'LeadFromxxxxSuitEW',0);
   LeadFromxxxxNtNS    :=ReadInteger(Section3,'LeadFromxxxxNtNS',0);
   LeadFromxxxxNtEW    :=ReadInteger(Section3,'LeadFromxxxxNtEW',0);
   CountSignalNS       :=ReadInteger(Section3,'CountSignalNS',0);
   CountSignalEW       :=ReadInteger(Section3,'CountSignalEW',0);
   UpsideDownAttitudeNS:=ReadInteger(Section3,'UpsideDownAttitudeNS',0);
   UpsideDownAttitudeEW:=ReadInteger(Section3,'UpsideDownAttitudeEW',0);
   UpsideDownCountNS   :=ReadInteger(Section3,'UpsideDownCountNS',0);
   UpsideDownCountEW   :=ReadInteger(Section3,'UpsideDownCountEW',0);
   TrustHonorLead      :=ReadInteger(Section3,'TrustHonorLead',1);
   TrustLengthLead     :=ReadInteger(Section3,'TrustLengthLead',1);
   TrustAttitude       :=ReadInteger(Section3,'TrustAttitude',0);
   TrustCount          :=ReadInteger(Section3,'TrustCount',0);
   TrustLengthLeadNTonly:=ReadInteger(Section3,'TrustLengthLeadNTonly',0);
   TrustSignals        :=ReadInteger(Section3,'TrustSignals',1);

   LeadFromxxxxxSuitNS :=ReadInteger(Section3,'LeadFromxxxxxSuitNS',0);
   LeadFromxxxxxSuitEW :=ReadInteger(Section3,'LeadFromxxxxxSuitEW',0);
   LeadFromxxxxxNtNS   :=ReadInteger(Section3,'LeadFromxxxxxNtNS',2);
   LeadFromxxxxxNtEW   :=ReadInteger(Section3,'LeadFromxxxxxNtEW',2);
   ZeroTwoLeadSuitNS   :=ReadInteger(Section3,'ZeroTwoLeadSuitNS',0);
   ZeroTwoLeadSuitEW   :=ReadInteger(Section3,'ZeroTwoLeadSuitEW',0);
   ZeroTwoLeadNtNS     :=ReadInteger(Section3,'ZeroTwoLeadNtNS',0);
   ZeroTwoLeadNtEW     :=ReadInteger(Section3,'ZeroTwoLeadNtEW',0);

   RusinowLeadSuitNS   :=ReadInteger(Section3,'RusinowLeadSuitNS',0);
   RusinowLeadSuitEW   :=ReadInteger(Section3,'RusinowLeadSuitEW',0);
   RusinowLeadNtNS     :=ReadInteger(Section3,'RusinowLeadNtNS',0);
   RusinowLeadNtEW     :=ReadInteger(Section3,'RusinowLeadNtEW',0);
   Lead10SuitNS        :=ReadInteger(Section3,'Lead10SuitNS',0);
   Lead10SuitEW        :=ReadInteger(Section3,'Lead10SuitEW',0);
   Lead10NtNS          :=ReadInteger(Section3,'Lead10NtNS',0);
   Lead10NtEW          :=ReadInteger(Section3,'Lead10NtEW',0);
   LeadFromHxxNS       :=ReadInteger(Section3,'LeadFromHxxNS',0);
   LeadFromHxxEW       :=ReadInteger(Section3,'LeadFromHxxEW',0);
   LeadFrom9xxxNS      :=ReadInteger(Section3,'LeadFrom9xxxNS',1);
   LeadFrom9xxxEW      :=ReadInteger(Section3,'LeadFrom9xxxEW',1);
   LenLeadLowestSuitNS :=ReadInteger(Section3,'LenLeadLowestSuitNS',0);
   LenLeadLowestSuitEW :=ReadInteger(Section3,'LenLeadLowestSuitEW',0);
   Treat10AsSmallNS    :=ReadInteger(Section3,'Treat10AsSmallNS',0);
   Treat10AsSmallEW    :=ReadInteger(Section3,'Treat10AsSmallEW',0);
   Lead2ndIf109NS      :=ReadInteger(Section3,'Lead2ndIf109NS',0);
   Lead2ndIf109EW      :=ReadInteger(Section3,'Lead2ndIf109EW',0);
   CountSig4RoundNS    :=ReadInteger(Section3,'CountSig4RoundNS',0);
   CountSig4RoundEW    :=ReadInteger(Section3,'CountSig4RoundEW',0);
   KfromAKvs5LevelNS   :=ReadInteger(Section3,'KfromAKvs5LevelNS',0);
   KfromAKvs5LevelEW   :=ReadInteger(Section3,'KfromAKvs5LevelEW',0);
   TrustNewLeadJackNS  :=ReadInteger(Section3,'TrustNewLeadJackNS',0);
   TrustNewLeadJackEW  :=ReadInteger(Section3,'TrustNewLeadJackEW',0);
   LowFromxxNS         :=ReadInteger(Section3,'LowFromxxNS',0);
   LowFromxxEW         :=ReadInteger(Section3,'LowFromxxEW',0);

   LeadFromAKSuitNS2   :=ReadInteger(Section3,'LeadFromAKSuitNS2',1);
   LeadFromAKSuitEW2   :=ReadInteger(Section3,'LeadFromAKSuitEW2',1);
   LeadFromAKNtNS2     :=ReadInteger(Section3,'LeadFromAKNtNS2',1);
   LeadFromAKNtEW2     :=ReadInteger(Section3,'LeadFromAKNtEW2',1);
   LengthLeadSuitNS2   :=ReadInteger(Section3,'LengthLeadSuitNS2',0);
   LengthLeadSuitEW2   :=ReadInteger(Section3,'LengthLeadSuitEW2',0);
   LengthLeadNtNS2     :=ReadInteger(Section3,'LengthLeadNtNS2',0);
   LengthLeadNtEW2     :=ReadInteger(Section3,'LengthLeadNtEW2',0);
   LeadFromxxxSuitNS2  :=ReadInteger(Section3,'LeadFromxxxSuitNS2',0);
   LeadFromxxxSuitEW2  :=ReadInteger(Section3,'LeadFromxxxSuitEW2',0);
   LeadFromxxxNtNS2    :=ReadInteger(Section3,'LeadFromxxxNtNS2',0);
   LeadFromxxxNtEW2    :=ReadInteger(Section3,'LeadFromxxxNtEW2',0);
   LeadFromxxxxSuitNS2 :=ReadInteger(Section3,'LeadFromxxxxSuitNS2',0);
   LeadFromxxxxSuitEW2 :=ReadInteger(Section3,'LeadFromxxxxSuitEW2',0);
   LeadFromxxxxNtNS2   :=ReadInteger(Section3,'LeadFromxxxxNtNS2',0);
   LeadFromxxxxNtEW2   :=ReadInteger(Section3,'LeadFromxxxxNtEW2',0);
   CountSignalNS2      :=ReadInteger(Section3,'CountSignalNS2',0);
   CountSignalEW2      :=ReadInteger(Section3,'CountSignalEW2',0);
   UpsideDownAttitudeNS2:=ReadInteger(Section3,'UpsideDownAttitudeNS2',0);
   UpsideDownAttitudeEW2:=ReadInteger(Section3,'UpsideDownAttitudeEW2',0);
   UpsideDownCountNS2  :=ReadInteger(Section3,'UpsideDownCountNS2',0);
   UpsideDownCountEW2  :=ReadInteger(Section3,'UpsideDownCountEW2',0);
   TrustHonorLead2     :=ReadInteger(Section3,'TrustHonorLead2',1);
   TrustLengthLead2    :=ReadInteger(Section3,'TrustLengthLead2',1);
   TrustAttitude2      :=ReadInteger(Section3,'TrustAttitude2',0);
   TrustCount2         :=ReadInteger(Section3,'TrustCount2',0);

   LeadFromxxxxxSuitNS2:=ReadInteger(Section3,'LeadFromxxxxxSuitNS2',0);
   LeadFromxxxxxSuitEW2:=ReadInteger(Section3,'LeadFromxxxxxSuitEW2',0);
   LeadFromxxxxxNtNS2  :=ReadInteger(Section3,'LeadFromxxxxxNtNS2',2);
   LeadFromxxxxxNtEW2  :=ReadInteger(Section3,'LeadFromxxxxxNtEW2',2);
   ZeroTwoLeadSuitNS2  :=ReadInteger(Section3,'ZeroTwoLeadSuitNS2',0);
   ZeroTwoLeadSuitEW2  :=ReadInteger(Section3,'ZeroTwoLeadSuitEW2',0);
   ZeroTwoLeadNtNS2    :=ReadInteger(Section3,'ZeroTwoLeadNtNS2',0);
   ZeroTwoLeadNtEW2    :=ReadInteger(Section3,'ZeroTwoLeadNtEW2',0);
   LeadFrom9xxxNS2     :=ReadInteger(Section3,'LeadFrom9xxxNS2',1);
   LeadFrom9xxxEW2     :=ReadInteger(Section3,'LeadFrom9xxxEW2',1);

   DebugMenu           :=ReadInteger('Development Options','DebugMenu',0);
   x2samplesMenu       :=ReadInteger('Development Options','x2samplesMenu',0);
   CacheOffMenu        :=ReadInteger('Development Options','CacheOffMenu',0);
   BidInfoManualSetting:=ReadInteger('Development Options','BidInfoManualSetting',0);
   ExtendedSignals     :=ReadInteger('Development Options','ExtendedSignals',0);
   EnableReclaim       :=ReadInteger('Development Options','EnableReclaim',0);
   CardSelectMark      :=ReadInteger('Development Options','CardSelectMark',0);
   AutomaticRecording  :=ReadInteger('Development Options','AutomaticRecording',0);
   RegardNSasComputer  :=ReadInteger('Development Options','RegardNSasComputer',0);
   RegardEWasComputer  :=ReadInteger('Development Options','RegardEWasComputer',0);
   TrustOppSuitBids    :=ReadInteger('Development Options','TrustOppSuitBids',1);
   MonotoneColor       :=ReadInteger('Development Options','MonotoneColor',0);
   ThinkContinuously   :=ReadInteger('Development Options','ThinkContinuously',0);

   bidsysNS24          :=ReadString ('Development Options','BiddingSystemNS24','');
   bidsysEW24          :=ReadString ('Development Options','BiddingSystemEW24','');
   if (bidsysNS24=' ') or (bidsysNS24='  ') or (bidsysNS24='   ')  then  bidsysNS24:='';
   if (bidsysEW24=' ') or (bidsysEW24='  ') or (bidsysEW24='   ')  then  bidsysEW24:='';

   OneHandPlay         :=ReadInteger('OneHand/Table Manager','OneHandPlay',0);

   NetworkPlayerMode   :=ReadInteger('OneHand/Table Manager','NetworkPlayerMode',0);
   SocketPortNo        :=ReadInteger('OneHand/Table Manager','SocketPortNo',1000);
   SocketLog           :=ReadInteger('OneHand/Table Manager','SocketLog',0);
   SocketMonitor       :=ReadInteger('OneHand/Table Manager','SocketMonitor',0);
   ServerIPAddress     :=ReadString ('OneHand/Table Manager','ServerIPAddress','169.254.1.1');

   TMProgramName       :=ReadString ('OneHand/Table Manager','TMProgramName','Micro Bridge');
   TMProtocolVersion   :=ReadInteger('OneHand/Table Manager','TMProtocolVersion',18);
   TMTiming            :=ReadInteger('OneHand/Table Manager','TMTiming',100);   {msec}
   if TMTiming <10  then  TMTiming:=10;

   TMAlertIgnored      :=ReadInteger('OneHand/Table Manager','TMAlertIgnored',0);
   OlympusProject      :=ReadInteger('OneHand/Table Manager','OlympusProject',0);
   BidWaitForViewingTM :=ReadInteger('OneHand/Table Manager','BidWaitForViewingTM',0);
   PlayWaitForViewingTM:=ReadInteger('OneHand/Table Manager','PlayWaitForViewingTM',0);
   HideAllHands        :=ReadInteger('OneHand/Table Manager','HideAllHands',0);
   BidInfoSimpleDialog :=ReadInteger('OneHand/Table Manager','BidInfoSimpleDialog',0);

   RobotMode           :=ReadInteger('OneHand/Table Manager','RobotMode',0);
   if (RobotMode=1) and (ParamCount=1) then
   begin
     OneHandPlay:=3;
     PipeName:=ParamStr(1);
   end;

   if RobotMode=2 then
   begin
     OneHandPlay:=3;
     PipeName:=ReadString ('OneHand/Table Manager','PipeName','\\.\pipe\TestServer');
   end;

   PipeLog             :=ReadInteger('OneHand/Table Manager','PipeLog',0);
   PipeTiming          :=ReadInteger('OneHand/Table Manager','PipeTiming',250);   {msec}
   if PipeTiming <10  then  PipeTiming:=10;
  end;
  IniFile.Free;

  TRSTSUIT_:=TrustOppSuitBids;
  LIGHTDBL_:=LightPenaltyDouble;  {** Computer Tournament Only **}

  if OneHandPlay<>0  then
  begin
    pmode:=3;
    player[0]:=1;
    player[1]:=1;
    player[2]:=1;
    player[3]:=1;
    player[person1]:=0;
    dmode:=0;
    claimsw:=0;
    concedesw:=0;
    t10sw:=1;
    altsw:=1;
    WaitingDummyHand:=0;
  end;

  if MonotoneColor=1  then
  begin
    ScreenSizeMax:=0;
    CardDisplayType:=1;
  end;

  if CardDisplayType=1  then  CardSelectMark:=1;

{===== Initial language and play level setting screen =====}

  if language=-1  then
  begin
    DilgLang:=TDilgLang.Create(Application);
    DilgLang.ShowModal;
    DilgLang.Release;
    if System.CpuCount<12  then  plevel:=5
                           else  plevel:=8;

    IniFile:=TIniFile.Create(ExecDir+'MB.INI');
    with IniFile do
    begin
      WriteInteger(Section1,'Language', language);
      WriteInteger(Section1,'PlayLevel', plevel);
    end;
  end;
{============================================}

  if language=1  then
  begin
    setmessageJPN;
    HTMLHelpFile:=HelpPath+'mbj.chm';
    FixedPitchFontName:='‚l‚r ƒSƒVƒbƒN'; {MS Gothic}
    FixedPitchFontStyle:=[fsBold];
    FixedPitchFontHeight:=15;

    StatusLineFontName:='‚l‚r ‚oƒSƒVƒbƒN'; {MS P-Gothic}
    StatusLineFontStyle:=[];
    StatusLineFontHeight:=12;
    StandardFontName:='‚l‚r ‚oƒSƒVƒbƒN'; {MS P-Gothic}
    StandardFontStyle:=[];
    StandardFontHeight:=14;
    StartLabelFontName:='‚l‚r ‚oƒSƒVƒbƒN'; {MS P-Minchou}
    StartLabelFontStyle:=[fsBold];
    StartLabelFontHeight:=15;
    for i:=0 to Screen.Fonts.Count-1 do
      if Screen.Fonts[i]='ƒƒCƒŠƒI'  then
      begin
        StatusLineFontName:='ƒƒCƒŠƒI';
        StatusLineFontStyle:=[];
        StatusLineFontHeight:=17;
        StandardFontName:='ƒƒCƒŠƒI';
        StandardFontStyle:=[];
        StandardFontHeight:=21;
        StartLabelFontName:='ƒƒCƒŠƒI';
        StartLabelFontStyle:=[];
        StartLabelFontHeight:=24;
      end;

  end else    {language=0,2}
  begin
    setmessageENG;
    HTMLHelpFile:=HelpPath+'mbe.chm';
    FixedPitchFontName:='Courier New';
    FixedPitchFontStyle:=[fsBold];
    FixedPitchFontHeight:=17;
    StatusLineFontName:='Verdana';
    StatusLineFontStyle:=[];
    StatusLineFontHeight:=13;
    StandardFontName:='Verdana';
    StandardFontStyle:=[];
    StandardFontHeight:=17;
    StartLabelFontName:='Verdana';
    StartLabelFontStyle:=[];
    if LocalizationCode=2  then  StartLabelFontHeight:=15
                           else  StartLabelFontHeight:=18;
  end;

                     {setmessageENG MUST be called before setmessageLANG3}
  if language=2  then
  begin
   setmessageLANG3;
   HTMLHelpFile:=HelpPath+'lang3.chm';

   AssignFile(tfile,HelpPath+'lang3.def');
  {$I-}
   Reset(tfile);
   if ioresult=0  then
   begin
    readln(tfile, tbuff);

    readln(tfile, StandardFontName);
    readln(tfile, StandardFontHeight);
    readln(tfile, tbuff);
    if tbuff='R'  then  StandardFontStyle:=[]       else
    if tbuff='B'  then  StandardFontStyle:=[fsBold];

    readln(tfile, FixedPitchFontName);
    readln(tfile, FixedPitchFontHeight);
    readln(tfile, tbuff);
    if tbuff='R'  then  FixedPitchFontStyle:=[]       else
    if tbuff='B'  then  FixedPitchFontStyle:=[fsBold];

    readln(tfile, StatusLineFontName);
    readln(tfile, StatusLineFontHeight);
    readln(tfile, tbuff);
    if tbuff='R'  then  StatusLineFontStyle:=[]       else
    if tbuff='B'  then  StatusLineFontStyle:=[fsBold];

    readln(tfile, StartLabelFontName);
    readln(tfile, StartLabelFontHeight);
    readln(tfile, tbuff);
    if tbuff='R'  then  StartLabelFontStyle:=[]       else
    if tbuff='B'  then  StartLabelFontStyle:=[fsBold];
    CloseFile (tfile);
    if ioresult=0  then  begin end; {Clear ioresult flag.}
   end;
  {$I+}
  end;

end;

procedure AllocateBidsysArea;

var
  i:       integer;
  flag:    char1;

label   ALLOC_ERROR, EXIT;

begin
  FormOpen.Gauge1.Progress:=10;
  FormOpen.Update;

  err:=0;

  { *** Allocate Bidding System Area (1) *** }

 {NS Bidding System area passing to ASM}
  NsBidtblHandle_WK:=GlobalAlloc(gmem_Moveable, 40960);
  if NsBidtblHandle_WK=0  then  goto ALLOC_ERROR;
  segbidtblNS_WK   :=GlobalLock(NsBidtblHandle_WK);


 {EW Bidding System area passing to ASM}
  EwBidtblHandle_WK:=GlobalAlloc(gmem_Moveable, 40960);
  if EwBidtblHandle_WK=0  then  goto ALLOC_ERROR;
  segbidtblEW_WK   :=GlobalLock(EwBidtblHandle_WK);

  SEGBIDNS_:= longword(segbidtblNS_WK);
  SEGBIDEW_:= longword(segbidtblEW_WK);


 { *** Get nbidtblNS size *** }

  AssignFile(tfile,bidpath+'ALERT.'+bidsysNS);
  {$I-}
  Reset(tfile);
  {$I+}
  if ioresult<>0
  then begin
         err := 1;
         errMessage:=v2+bidpath+'ALERT.'+bidsysNS+v4;
         goto EXIT;
       end;
  readtextfile(flag, tbuff, tfile);
  if flag    =' '  then flag    :='0';
  if tbuff[1]=' '  then val(flag,nbidtblNS,err)
                   else val(flag+copy(tbuff,1,1),nbidtblNS,err);
  if err<>0  then begin
                    err := 1;
                    errMessage:=v2+bidpath+'ALERT.'+bidsysNS+v6;
                    goto EXIT;
                  end;
  CloseFile(tfile);


 { *** Get nbidtblEW size *** }

  AssignFile(tfile,bidpath+'ALERT.'+bidsysEW);
  {$I-}
  Reset(tfile);
  {$I+}
  if ioresult<>0
  then begin
         err := 1;
         errMessage:=v2+bidpath+'ALERT.'+bidsysEW+v4;
         goto EXIT;
       end;
  readtextfile(flag, tbuff, tfile);
  if flag    =' '  then flag    :='0';
  if tbuff[1]=' '  then val(flag,nbidtblEW,err)
                   else val(flag+copy(tbuff,1,1),nbidtblEW,err);
  if err<>0  then begin
                    err := 1;
                    errMessage:=v2+bidpath+'ALERT.'+bidsysEW+v6;
                    goto EXIT;
                  end;
  CloseFile(tfile);

 { *** Get nbidtblNS24: NS side 2nd/4th seat system size *** }

  nbidtblNS24:=0;
  if bidsysNS24<>''  then
  begin
    AssignFile(tfile,bidpath+'ALERT.'+bidsysNS24);
    {$I-}
    Reset(tfile);
    {$I+}
    if ioresult<>0
    then begin
           err := 1;
           errMessage:=v2+bidpath+'ALERT.'+bidsysNS24+v4;
           goto EXIT;
         end;
    readtextfile(flag, tbuff, tfile);
    if flag    =' '  then flag    :='0';
    if tbuff[1]=' '  then val(flag,nbidtblNS24,err)
                     else val(flag+copy(tbuff,1,1),nbidtblNS24,err);
    if err<>0  then begin
                      err := 1;
                      errMessage:=v2+bidpath+'ALERT.'+bidsysNS24+v6;
                      goto EXIT;
                    end;
    CloseFile(tfile);
  end;

 { *** Get nbidtblEW24: EW side 2nd/4th seat system size *** }

  nbidtblEW24:=0;
  if bidsysEW24<>''  then
  begin
    AssignFile(tfile,bidpath+'ALERT.'+bidsysEW24);
    {$I-}
    Reset(tfile);
    {$I+}
    if ioresult<>0
    then begin
           err := 1;
           errMessage:=v2+bidpath+'ALERT.'+bidsysEW24+v4;
           goto EXIT;
         end;
    readtextfile(flag, tbuff, tfile);
    if flag    =' '  then flag    :='0';
    if tbuff[1]=' '  then val(flag,nbidtblEW24,err)
                     else val(flag+copy(tbuff,1,1),nbidtblEW24,err);
    if err<>0  then begin
                      err := 1;
                      errMessage:=v2+bidpath+'ALERT.'+bidsysEW24+v6;
                      goto EXIT;
                    end;
    CloseFile(tfile);
  end;

  { *** Allocate Bidding System Area (2) *** }

  nbidtbl:=Max(Max(nbidtblNS,nbidtblNS24), Max(nbidtblEW,nbidtblEW24));
  if RobotMode<>0  then  nbidtbl:=64; { Any Bidding Table can be loaded }

  for i:=0 to nbidtbl-1 do
  begin
    NsBidtblHandle[i]:=GlobalAlloc(gmem_Moveable, 40960); {NS Bidding System area}
    if NsBidtblHandle[i]=0  then  goto ALLOC_ERROR;
    segbidtblNS[i]   :=GlobalLock(NsBidtblHandle[i]);
  end;

  for i:=0 to nbidtbl-1 do
  begin
    EwBidtblHandle[i]:=GlobalAlloc(gmem_Moveable, 40960); {EW Bidding System area}
    if EwBidtblHandle[i]=0  then  goto ALLOC_ERROR;
    segbidtblEW[i]   :=GlobalLock(EwBidtblHandle[i]);
  end;

  FormOpen.Gauge1.Progress:=20;
  FormOpen.Update;
  goto EXIT;

  ALLOC_ERROR:
  err := 1;
  errMessage:=v3;

  EXIT:
end;

procedure LoadBidsys;

var
  i, j:	   integer;
  flag:    char1;
  w:       string;

label   EXIT;

begin

  err:=0;

 { *** Load NS side alert message file and Blackwood option *** }

  for i:=0 to AltNoMax  do
    for j:=0 to 3 do
      altmesNS[j,i]:=z382;

  AssignFile(tfile,bidpath+'ALERT.'+bidsysNS);
  {$I-}
  Reset(tfile);
  {$I+}
  if ioresult<>0
  then begin
         err := 1;
         errMessage:=v2+bidpath+'ALERT.'+bidsysNS+v4;
         goto EXIT;
       end;

  readtextfile(flag, tbuff, tfile);
  if flag    =' '  then flag    :='0';
  if tbuff[1]=' '  then val(flag,nbidtblNS,err)
                   else val(flag+copy(tbuff,1,1),nbidtblNS,err);
  if err<>0  then begin
                    err := 1;
                    errMessage:=v2+bidpath+'ALERT.'+bidsysNS+v6;
                    goto EXIT;
                  end;

  tbuff:=tbuff+'      ';
  if tbuff[4]=' '  then BWtypeNS:=0
                   else val(copy(tbuff,4,1),BWtypeNS,err);
  if err<>0  then begin
                    err := -1;
                    errMessage:=v2+bidpath+'ALERT.'+bidsysNS+v6;
                    goto EXIT;
                  end;
  if tbuff[6]=' '  then RKCBtypeNS:=0
                   else val(copy(tbuff,6,1),RKCBtypeNS,err);
  if err<>0  then begin
                    err := -1;
                    errMessage:=v2+bidpath+'ALERT.'+bidsysNS+v6;
                    goto EXIT;
                  end;


  while not eof(tfile)  do
  begin
    readtextfile(flag, tbuff, tfile);
    if tbuff<>'' then
    begin
      if flag    =' '  then flag    :='0';
      if tbuff[1]=' '  then tbuff[1]:='0';
      val(flag+copy(tbuff,1,2),i,err);
      if err<>0  then begin
                        err := -1;
                        errMessage:=v2+bidpath+'ALERT.'+bidsysNS+v6;
                        goto EXIT;
                      end;
      if copy(tbuff,4,1)=' '  then  tbuff[4]:='0';
      val(copy(tbuff,4,1),j,err);
      if err<>0  then begin
                        err := -1;
                        errMessage:=v2+bidpath+'ALERT.'+bidsysNS+v6;
                        goto EXIT;
                      end;

      if (j<=3)  and (i<=255)  then
        altmesNS[j,i]:=copy(tbuff+z382,6,25);
    end;
  end;
  CloseFile(tfile);


  { *** Load EW side alert message file and Blackwood option *** }

  for i:=0 to AltNoMax  do
    for j:=0 to 3 do
      altmesEW[j,i]:=z382;

  AssignFile(tfile,bidpath+'ALERT.'+bidsysEW);
  {$I-}
  Reset(tfile);
  {$I+}
  if ioresult<>0
  then begin
         err := 1;
         errMessage:=v2+bidpath+'ALERT.'+bidsysEW+v4;
         goto EXIT;
       end;

  readtextfile(flag, tbuff, tfile);
  if flag    =' '  then flag    :='0';
  if tbuff[1]=' '  then val(flag,nbidtblEW,err)
                   else val(flag+copy(tbuff,1,1),nbidtblEW,err);
  if err<>0  then begin
                    err := 1;
                    errMessage:=v2+bidpath+'ALERT.'+bidsysEW+v6;
                    goto EXIT;
                  end;

  tbuff:=tbuff+'      ';
  if tbuff[4]=' '  then BWtypeEW:=0
                   else val(copy(tbuff,4,1),BWtypeEW,err);
  if err<>0  then begin
                    err := -1;
                    errMessage:=v2+bidpath+'ALERT.'+bidsysEW+v6;
                    goto EXIT;
                  end;
  if tbuff[6]=' '  then RKCBtypeEW:=0
                   else val(copy(tbuff,6,1),RKCBtypeEW,err);
  if err<>0  then begin
                    err := -1;
                    errMessage:=v2+bidpath+'ALERT.'+bidsysEW+v6;
                    goto EXIT;
                  end;

  while not eof(tfile)  do
  begin
    readtextfile(flag, tbuff, tfile);
    if tbuff<>'' then
    begin
      if flag    =' '  then flag    :='0';
      if tbuff[1]=' '  then tbuff[1]:='0';
      val(flag+copy(tbuff,1,2),i,err);
      if err<>0  then begin
                        err := -1;
                        errMessage:=v2+bidpath+'ALERT.'+bidsysEW+v6;
                        goto EXIT;
                      end;
      if copy(tbuff,4,1)=' '  then  tbuff[4]:='0';
      val(copy(tbuff,4,1),j,err);
      if err<>0  then begin
                        err := -1;
                        errMessage:=v2+bidpath+'ALERT.'+bidsysEW+v6;
                        goto EXIT;
                      end;

      if (j<=3)  and (i<=255)  then
        altmesEW[j,i]:=copy(tbuff+z382,6,25);
    end;
  end;
  CloseFile(tfile);


  { *** Load NS side bidding system title *** }

  AssignFile(tfile,bidpath+'CONVEN.'+bidsysNS);
  {$I-}
  Reset(tfile);
  {$I+}
  if ioresult<>0
  then begin
         SoundEffect(6);
         StrPCopy(Mes,v2+bidpath+'CONVEN.'+bidsysNS+v4);
         Application.MessageBox(Mes,zError,MB_OK+MB_ICONSTOP);
         goto EXIT;
       end;

  readln(tfile);
  readln(tfile);
  readln(tfile);
  readln(tfile);
  readln(tfile, tbuff);
  tabcon(tbuff);
  TitleNS:=copy(tbuff+' ',21,255-21);
  CloseFile(tfile);

  { *** Load EW side bidding system title *** }

  AssignFile(tfile,bidpath+'CONVEN.'+bidsysEW);
  {$I-}
  Reset(tfile);
  {$I+}
  if ioresult<>0
  then begin
         SoundEffect(6);
         StrPCopy(Mes,v2+bidpath+'CONVEN.'+bidsysEW+v4);
         Application.MessageBox(Mes,zError,MB_OK+MB_ICONSTOP);
         goto EXIT;
       end;

  readln(tfile);
  readln(tfile);
  readln(tfile);
  readln(tfile);
  readln(tfile, tbuff);
  tabcon(tbuff);
  TitleEW:=copy(tbuff+' ',21,255-21);
  CloseFile(tfile);

  { *** Load Bidding Table Data *** }

  for i:=1 to nbidtblNS do
  begin
    w:=IntToStr(i-1);
    if (i-1)<10  then  w:='0'+w;
    bidload(bidpath+'BIDTBL'+w+'.'+bidsysNS, segbidtblNS[i-1]^);
  end;

  for i:=1 to nbidtblEW do
  begin
    w:=IntToStr(i-1);
    if (i-1)<10  then  w:='0'+w;
    bidload(bidpath+'BIDTBL'+w+'.'+bidsysEW, segbidtblEW[i-1]^);
  end;

  EXIT:
end;

procedure InitVariable;

var
 i, j: integer;

begin

  { Initialize }

  for  i := 0 to 3 do
    for  j := 0 to 3 do
      hand[i,j] := '              ';
  for  i := 0 to 3 do
    for  j := 0 to 3 do
      handold[i,j] := '';

  cntrct         := '    ';
  bid            := '   ';
  pcard          := '   ';

  ListFileName   :='';
  HandFileName   :='';
  HandRecordsFileName:='';

  AlreadyBrowseNS:=False;
  AlreadyBrowseEW:=False;

  st              :=-1;
  dealtype        :=-1;
  ndeal           := 0;
  trkwin          := 0;
  BlockClaim      := 0;
  teammatch       := 0;
  teammatchscore  := 0;
  pairfilemode    := 0;
  pairmatchtype   := 0;
  teamfilemode    := 0;
  PBNmode         := 0;
  dummychangeflag := 0;
  retract         := 0;
  retracttrk      := 0;
  alt             := 0;
  CroomStat       := 0;
  EndprocessFlag  := 0;
  claimsw2        := 1;
  DebugMode       := 0;
  SocketLogOpen   := 0;
  LastBoardCmdFlag:= 0;
  PipeLogOpen     := 0;
  ShowClosedInfo  := 1;
  n32BoardsBlock  := 0;

  { Set initial play level of computer players. }

  SetPlevel(plevel,0);

  T10SW_    := t10sw;
  TRSTHONO_ := TrustHonorLead;
  TRSTLENG_ := TrustLengthLead;
  TRSTATTI_ := TrustAttitude;
  TRSTCOUN_ := TrustCount;

  setplayer;
  DisplayMode;
  ClearBoardTitle;
  ClearHand;
  ClearTrick;
  DisplaySide;
  MainMenuEnabled;

  if FileExists(bidpath+'LASTSESS.2LG')
     then  ContinuationOfTheLastSessionCmdPtr^.Enabled:=True
     else  ContinuationOfTheLastSessionCmdPtr^.Enabled:=False;

  SessionStartLabelPtr^.Visible:=True;
  if dmode=1  then  ShowAllHandsCmdPtr^.Checked:=True;
  FormOpen.Release;

  if OneHandPlay=3  then  { Initialize Robot Play }
  begin
    OneHandReplay:=0;

    if PipeLog=1  then    { Logfile for Debug }
    begin
      AssignFile(NetFile,ExecDir+'MBPipe.Log');
      Rewrite(NetFile);
      PipeLogOpen:=1;
      writeln(NetFile,'<S>=Send to Server');
      writeln(NetFile,'<R>=Receive from Server');
      writeln(NetFile);
    end;

    try
      Pipe:= TPipeClient.Create(PipeName);
      MsgPtr4^.Caption:='Pipe is connected';
      PipeTimerPtr^.Interval:=PipeTiming;
      PipeTimerPtr^.Enabled:=True;
      PipeInitialState:=True;
    except
      on E: Exception do begin
        MsgPtr4^.Caption:=E.Message;
      end;
    end;
  end;

end;

end.
