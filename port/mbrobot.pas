{ mbrobot -- Micro Bridge's robot mode without Windows.

  Micro Bridge (MBridge.exe) has a "robot mode" in which a server sends it one command
  at a time over a Windows named pipe and it answers each one (Robot/RobotInterface.txt
  in the Micro Bridge source). This program is that robot mode on stdin and stdout:
  one command per input line, one answer per output line.

      mbrobot stdio < commands.txt

  It runs Micro Bridge's own units unchanged (the engine in asm/, and MBbid, MBplay,
  MBinit, MBoneHnd, MButil, MBdisp from MBridge/). The windows and dialogs those units
  touch are headless stand-ins (mbvclstub and the generated stub units).

  The command loop below follows TFormMain.Timer5Timer in MBridge/UNITMAIN.PAS, which
  serves the pipe in the Windows program, step for step. What differs:
    - a command is a line read from stdin, not a pipe message;
    - nothing is drawn, and the browse window (FormBrow) does not exist;
    - "Close" (QUIT, or a lost pipe) ends the program;
    - one added command, BIDINFO, answers what the robot's last call shows
      (HCP, total points, suit lengths) in the words Micro Bridge sends to an
      Olympus Table Manager.

  MB.INI must be in the same folder as this program and have, in
  [OneHand/Table Manager], RobotMode=1. The bidding systems are read from ../bidsys/.

  Licence: MIT, as Micro Bridge. }
program mbrobot;

{$mode delphi}

uses
  {$ifdef unix} cthreads, {$endif}
  SysUtils, Classes,
  mbvclstub, mbptrinit,
  MBglob, asmGlob, asmModul,
  MBinit, MBdisp, MButil, MBoneHnd, MBbid, MBplay, MBsc;

{ One command, as Timer5Timer handles one pipe message. Returns False after QUIT. }
function HandleCommand(const b: string): Boolean;
var
  i, j: integer;
  a:    String;
label  EXIT1, EXIT2;
begin
  Result := True;
  if PipeLogOpen=1  then   writeln(NetFile,'<R>'+b);

{***** Check input command *****}

  a:=UpperCase(b);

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
    AlreadyBrowseNS:=False;   { the Windows program also clears its browse window }
    goto EXIT1;
  end;

  if Copy(a,1,11)='SETEWSYSTEM'  then
  begin
    bidsysEW:=Copy(a,13,3);
    LoadBidsys;
    DisplayMode;
    AlreadyBrowseEW:=False;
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
    Result := False;
    goto EXIT2;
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
        if j>7  then  begin  PipeSend('ILLEGAL BID'); goto EXIT2; end;  { headless: no such call }
      end;
      bid:=ShortString(BidChar[i,j]);
    end;
    BidLoop;
    OneHandReplay:=0;
    goto EXIT1;
  end;

  { Linux-build extension, not in RobotInterface.txt: what the robot's last call shows, as
    BidLoop words it for the Table Manager's Olympus protocol (MBbid.pas, OlympusProject=1). }
  if Copy(a,1,7)='BIDINFO' then
  begin
    PipeSend('HCP='   +IntToStr(PHCPMN_[person1])  +'-'+IntToStr(BHCPMX_[person1])+
             ',Total='+IntToStr(PTPMN_[person1])   +'-'+IntToStr(BTPMX_[person1])+
             ',C='    +IntToStr(PSUITMN_[0,person1])+'-'+IntToStr(PSUITMX_[0,person1])+
             ',D='    +IntToStr(PSUITMN_[1,person1])+'-'+IntToStr(PSUITMX_[1,person1])+
             ',H='    +IntToStr(PSUITMN_[2,person1])+'-'+IntToStr(PSUITMX_[2,person1])+
             ',S='    +IntToStr(PSUITMN_[3,person1])+'-'+IntToStr(PSUITMX_[3,person1])+'.');
    goto EXIT2;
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
  if PipeLogOpen=1  then  Flush(NetFile);
end;

var
  line: string;
begin
  { Reset opens a file read-write by default (FileMode 2), so the bidding tables (bidload in
    MButil) would fail to open for a user who may not write them, as in the container. A robot
    only reads them. Text files and Rewrite are not affected. }
  FileMode := fmOpenRead;

  { MBridge.dpr, without its forms: the control pointers get stand-ins first. }
  InitComponentPointers;
  StartUp;
  AllocateBidsysArea;
  LoadBidsys;
  { TFormMain.FormCreate: stop on a start-up error }
  if err<>0  then
  begin
    WriteLn(StdErr, 'mbrobot: ', errMessage);
    Halt(8);
  end;
  InitVariable;

  if OneHandPlay<>3  then
  begin
    WriteLn(StdErr, 'mbrobot: not in robot mode. MB.INI needs RobotMode=1 in ',
            '[OneHand/Table Manager], and mbrobot one argument (e.g. "mbrobot stdio").');
    Halt(2);
  end;

  while not EOF(Input) do
  begin
    ReadLn(Input, line);
    line := TrimRight(line);       { CR of a Windows line end, trailing blanks }
    if line = '' then continue;
    if not HandleCommand(line) then break;
  end;
  if PipeLogOpen=1  then  CloseFile(NetFile);
end.
