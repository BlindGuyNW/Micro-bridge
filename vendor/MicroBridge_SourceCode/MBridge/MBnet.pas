unit MBnet;

interface

uses
  Windows, SysUtils, Messages, Classes, Graphics, Controls,
  Forms, Dialogs, Math,
  MBglob, MButil, MBdisp, UnitCnct, UnitSeat, PipeObjs;

function  NetWriteFile(fname, s: string): Boolean;
procedure WaitOneSec;
procedure Wait500mSec;
procedure StartNetSession;
procedure NetSendBidAndPlay;
procedure NetSendCommand(cmd: string);
procedure OpenNetworkPlay;
function  CloseNetworkPlay: Boolean;
procedure ConnectNetwork;
function  DisconnectNetwork: Boolean;
procedure ContinueToPlay;
function  endprocess: Boolean;

implementation

function  NetWriteFile(fname, s: string): Boolean;
var
 i, err:   integer;
begin
 AssignFile(NetFile,NetDir+fname);
 WaitNmsec(IODelay);
 {$I-} Rewrite(NetFile); {$I+}
 if ioresult<>0  then
 begin
   SoundEffect(6);
   StrPCopy(Mes,v703);
   Application.MessageBox(Mes,zError,MB_OK+MB_ICONSTOP);
   NetWriteFile:=False;
 end else
 begin
   writeln(NetFile,s);
   if copy(s,1,5)='Alert' then
   begin
     Val(copy(s,6,1),i,err);  {i: Side No.}
     writeln(NetFile,altmes[0,dpos[person1,i]]);
     writeln(NetFile,altmes[1,dpos[person1,i]]);
     writeln(NetFile,altmes[2,dpos[person1,i]]);
     writeln(NetFile,altmes[3,dpos[person1,i]]);
   end else
   if (s='NewSession2') or (s='NewSession3') then
   begin
     writeln(NetFile,GroupName);
     writeln(NetFile,TournamentName);
   end;
   {$I-} CloseFile(NetFile); {$I+}
   NetWriteFile:=True;
 end;
end;

procedure WaitOneSec;
var
 Start, Present:  TDateTime;
begin
 Start  :=Now;
 Present:=Now;
 while Present-Start<0.0000116 do  Present:=Now;
end;

procedure Wait500mSec;
var
 Start, Present:  TDateTime;
begin
 Start  :=Now;
 Present:=Now;
 while Present-Start<0.0000058 do  Present:=Now;
end;


procedure StartNetSession;
var
 i, j:    integer;
label
 EXIT;
begin

 if not (NetPlayOpened or NetConnected) then  goto EXIT;;

 { ** Set player ** }

 if NetPlayOpened then  for i:=0 to 3 do player[i]:=0;
 if NetConnected  then  for i:=0 to 3 do player[i]:=3;

 for i:=0 to 3 do
 begin
   if FileExists(NetDir+'DBP_HOST.'+schr[i])
         then  player[i]:=2;
   if FileExists(NetDir+'DBP_GUES.'+schr[i])
         then  player[i]:=2;
 end;

 player[NetYourSide]:=1;
 person1:=NetYourSide;
 if (player[0]+player[1]+player[2]+player[3]=1) then pmode:=1
                                                else pmode:=2;
 DisplaySide;

 if not NetPlayOpened  then  goto EXIT;

 { ** Host Player Only ** }

 for i:=0 to 3 do
   for j:=0 to 3 do
   begin
     DeleteFile(NetDir+'DBP_BID'+schr[i]+'.'+schr[j]);
     DeleteFile(NetDir+'DBP_PLY'+schr[i]+'.'+schr[j]);
   end;

 DeleteFile(NetDir+'DBP_CLM.REQ');
 DeleteFile(NetDir+'DBP_CLM.ASK');
 DeleteFile(NetDir+'DBP_CLM.OK');
 DeleteFile(NetDir+'DBP_CLM.NG');
 DeleteFile(NetDir+'DBP_CON.REQ');
 DeleteFile(NetDir+'DBP_CON.ASK');
 DeleteFile(NetDir+'DBP_CON.OK');
 DeleteFile(NetDir+'DBP_CON.NG');
 DeleteFile(NetDir+'DBP_ALT.0');
 DeleteFile(NetDir+'DBP_ALT.1');
 DeleteFile(NetDir+'DBP_ALT.2');
 DeleteFile(NetDir+'DBP_ALT.3');
 DeleteFile(NetDir+'DBP_STOP.0');
 DeleteFile(NetDir+'DBP_STOP.1');
 DeleteFile(NetDir+'DBP_STOP.2');
 DeleteFile(NetDir+'DBP_STOP.3');

 if teamfilemode=1  then  { 3-team match }
 begin
   for i:=1 to ndeal do markboard[i]:=1;
   for i:=0 to 3 do if player[i]=2 then
   begin
     savehand(NetDir+'DBP_'+schr[i]+'.HND', markboard, BoardNo, BoardNoBase, 0, 0);
     CopyFile(duplicatefile, NetDir+'DBP_'+schr[i]+'.TRS');
     DeleteFile(NetDir+'DBP_'+schr[i]+'.TLG');
     CopyFile(ExtractFileBody(duplicatefile)+'.TLG', NetDir+'DBP_'+schr[i]+'.TLG');
   end;

   NetSendCommand('NewSession2');
 end else
 if pairfilemode=1  then  { pair match }
 begin
   for i:=1 to ndeal do markboard[i]:=1;
   for i:=0 to 3 do if player[i]=2 then
   begin
     savehand(NetDir+'DBP_'+schr[i]+'.HND', markboard, BoardNo, BoardNoBase, 0, 0);
     CopyFile(duplicatefile, NetDir+'DBP_'+schr[i]+'.PRS');
     DeleteFile(NetDir+'DBP_'+schr[i]+'.PLG');
     CopyFile(ExtractFileBody(duplicatefile)+'.PLG', NetDir+'DBP_'+schr[i]+'.PLG');
   end;

   NetSendCommand('NewSession3');
 end else

 if PBNmode<>0  then  { PBN file }
 begin
   for i:=0 to 3 do if player[i]=2 then
   begin
     CopyFile(duplicatefile, NetDir+'DBP_'+schr[i]+'.PBN');
     DeleteFile(NetDir+'DBP_'+schr[i]+'.TLG');
     CopyFile(ExtractFileBody(duplicatefile)+'.TLG', NetDir+'DBP_'+schr[i]+'.TLG');
   end;

   NetSendCommand('NewSession7');
 end else

 if reviewmode3=1  then  { Play Hand Records }
 begin
   for i:=0 to 3 do if player[i]=2 then
   begin
     CopyFile(handfile, NetDir+'DBP_'+schr[i]+'.REC');
   end;

   if teammatchscore=0  then  NetSendCommand('NewSession4') else
   if teammatchscore=1  then  NetSendCommand('NewSession5')
                        else  NetSendCommand('NewSession6');
 end else                 { practice mode }
 begin
   for i:=1 to ndeal do markboard[i]:=1;
   for i:=0 to 3 do if player[i]=2 then
   begin
     savehand(NetDir+'DBP_'+schr[i]+'.HND', markboard, BoardNo, BoardNoBase, 0, 0);
   end;

   NetSendCommand('NewSession1');
 end;

 EXIT:
end;

procedure NetSendBidAndPlay;
var
 nfname:    string;
 i, retry:  integer;
label
 LAN1, LAN2, EXIT;
begin
 if (pmode<>2) then  goto EXIT;
 if (st=2) and (trkno=13)  then  goto EXIT;
 if (st=1) and (nextbid>=2)  then  goto EXIT;
 if (st=2) and (nextplay>=2) then  goto EXIT;

 for i:=0 to 3 do if player[i]=2 then
 begin
   if st=1  then  nfname:='DBP_BID'+schr[cside]+'.'+schr[i]
            else  nfname:='DBP_PLY'+schr[cside]+'.'+schr[i];
   LAN1:
   retry:=0;

   LAN2:
   if FileExists(NetDir+nfname)  then
   begin
     if retry=0  then
     begin
       MsgPtr4^.Caption:=v730;
       MsgPtr4^.Update;
     end;
     if retry<=20  then
     begin

       if retry=10  then
       begin
         AssignFile(NetFile,NetDir+'DBP_MES'+schr[NetYourSide]+'.'+schr[i]);
         WaitNmsec(IODelay);
         {$I-} Rewrite(NetFile); {$I+}
         if ioresult=0  then
         begin
          if LocalizationCode=2
             then  writeln(NetFile,'Pressons !')
             else  writeln(NetFile,'Hurry up !');
           {$I-} CloseFile(NetFile); {$I+}
         end;
       end;

       retry:=retry+1;
       WaitNmsec(1000);
       goto LAN2;
     end else
     begin
       SoundEffect(6);
       if i<>HostPlayerSide  then
       begin
         StrPCopy(Mes,SymSidechr[SymbolNo,i]+v700+chr(13)+v701+chr(13)+v702);
         if Application.MessageBox(Mes,zError,MB_RETRYCANCEL+MB_ICONSTOP)
            = IDRETRY  then  goto  LAN1;

       { *** Disconnect the guest node ***  }

         DeleteFile(NetDir+'DBP_GUES.'+schr[i]);
         MsgPtr4^.Caption:='';
         goto EXIT;
       end else
       begin
         StrPCopy(Mes,v700a+chr(13)+v701a+chr(13)+v702a);
         if Application.MessageBox(Mes,zError,MB_RETRYCANCEL+MB_ICONSTOP)
            = IDRETRY  then  goto  LAN1;

       { *** Disconnect yourself ***  }

         DeleteFile(NetDir+'DBP_GUES.'+schr[NetYourSide]);
         MsgPtr4^.Caption:='';
         goto EXIT;
       end;
     end;
   end;

   MsgPtr4^.Caption:='';
   if st=1  then  NetWriteFile(nfname, String(bid))
            else  NetWriteFile(nfname, String(pcard));
 end;

 EXIT:
end;

{** Send Command **

    Host player only:  Claim, Concede,
                       Rebid, Replay, NextBoard,
                       CancelAndExpose, SelectBoardxx
}

procedure NetSendCommand(cmd: string);
var
 i, retry:  integer;
label
 LAN1, LAN2, EXIT;
begin
 if (cmd='Replay') or (cmd='NextBoard') or (cmd='CancelAndExpose') or
    (copy(cmd,1,11)='SelectBoard')  then
 begin
   if FileExists(NetDir+'DBP_BIDN.'+schr[NetYourSide])  then
   begin  WaitNmsec(NetDelay); DeleteFile(NetDir+'DBP_BIDN.'+schr[NetYourSide]); end;
   if FileExists(NetDir+'DBP_BIDS.'+schr[NetYourSide])  then
   begin  WaitNmsec(NetDelay); DeleteFile(NetDir+'DBP_BIDS.'+schr[NetYourSide]); end;
   if FileExists(NetDir+'DBP_BIDE.'+schr[NetYourSide])  then
   begin  WaitNmsec(NetDelay); DeleteFile(NetDir+'DBP_BIDE.'+schr[NetYourSide]); end;
   if FileExists(NetDir+'DBP_BIDW.'+schr[NetYourSide])  then
   begin  WaitNmsec(NetDelay); DeleteFile(NetDir+'DBP_BIDW.'+schr[NetYourSide]); end;

   if FileExists(NetDir+'DBP_PLYN.'+schr[NetYourSide])  then
   begin  WaitNmsec(NetDelay); DeleteFile(NetDir+'DBP_PLYN.'+schr[NetYourSide]); end;
   if FileExists(NetDir+'DBP_PLYS.'+schr[NetYourSide])  then
   begin  WaitNmsec(NetDelay); DeleteFile(NetDir+'DBP_PLYS.'+schr[NetYourSide]); end;
   if FileExists(NetDir+'DBP_PLYE.'+schr[NetYourSide])  then
   begin  WaitNmsec(NetDelay); DeleteFile(NetDir+'DBP_PLYE.'+schr[NetYourSide]); end;
   if FileExists(NetDir+'DBP_PLYW.'+schr[NetYourSide])  then
   begin  WaitNmsec(NetDelay); DeleteFile(NetDir+'DBP_PLYW.'+schr[NetYourSide]); end;
 end;

 for i:=0 to 3 do if player[i]=2 then
 begin
   LAN1:
   retry:=0;

   LAN2:
   if FileExists(NetDir+'DBP_CMD.'+schr[i])  or
      FileExists(NetDir+'DBP_BIDN.'+schr[i]) or
      FileExists(NetDir+'DBP_BIDS.'+schr[i]) or
      FileExists(NetDir+'DBP_BIDE.'+schr[i]) or
      FileExists(NetDir+'DBP_BIDW.'+schr[i]) or
      FileExists(NetDir+'DBP_PLYN.'+schr[i]) or
      FileExists(NetDir+'DBP_PLYS.'+schr[i]) or
      FileExists(NetDir+'DBP_PLYE.'+schr[i]) or
      FileExists(NetDir+'DBP_PLYW.'+schr[i]) then
   begin
     if retry=0  then
     begin
       MsgPtr4^.Caption:=v730;
       MsgPtr4^.Update;
     end;
     if retry<=20  then
     begin

       if retry=10  then
       begin
         AssignFile(NetFile,NetDir+'DBP_MES'+schr[NetYourSide]+'.'+schr[i]);
         WaitNmsec(IODelay);
         {$I-} Rewrite(NetFile); {$I+}
         if ioresult=0  then
         begin
          if LocalizationCode=2
             then  writeln(NetFile,'Pressons !')
             else  writeln(NetFile,'Hurry up !');
           {$I-} CloseFile(NetFile); {$I+}
         end;
       end;

       retry:=retry+1;
       WaitNmsec(1000);
       goto LAN2;
     end else
     begin
       SoundEffect(6);
       StrPCopy(Mes,SymSidechr[SymbolNo,i]+v700+chr(13)+v701+chr(13)+v702);
       if Application.MessageBox(Mes,zError,MB_RETRYCANCEL+MB_ICONSTOP)
          = IDRETRY  then  goto  LAN1;

     { *** Disconnect the node *** }

       DeleteFile(NetDir+'DBP_GUES.'+schr[i]);
       MsgPtr4^.Caption:='';
       goto EXIT;
     end;
   end;

   MsgPtr4^.Caption:='';
   NetWriteFile('DBP_CMD.'+schr[i], cmd);
 end;

 EXIT:
end;

procedure OpenNetworkPlay;

{*************************************************************

 LAN:
   Create 'DBP_HOST.x'
   Delete 'DBP_GUES.N', 'DBP_GUES.S', 'DBP_GUES.E', 'DBP_GUES.W'

 *************************************************************}

var
 a:     string;
 i, j:  integer;
label
 EXIT;

begin
 if NetPlayOpened then  goto EXIT;
 if NetConnected  then  goto EXIT;
 for i:=0 to 3 do
 begin
   if FileExists(NetDir+'DBP_HOST.'+schr[i])  then
   begin
     AssignFile(NetFile,NetDir+'DBP_HOST.'+schr[i]);
     Reset(NetFile);
     read(NetFile,a);
     CloseFile(NetFile);

     SoundEffect(5);
     StrPCopy(Mes,v705+char(13)+v706+a+char(13)+v707);
     if Application.MessageBox(Mes,zConf,
        MB_YESNO+MB_ICONQUESTION) = IDNO  then  goto EXIT;
     DeleteFile(NetDir+'DBP_HOST.'+schr[i]);
   end;
 end;

 DilgCnct:=TDilgCnct.Create(Application);
 DilgCnct.RadioButton1.Caption:=SymSidechr[SymbolNo,0];
 DilgCnct.RadioButton1.Enabled:=True;
 DilgCnct.RadioButton2.Caption:=SymSidechr[SymbolNo,1];
 DilgCnct.RadioButton2.Enabled:=True;
 DilgCnct.RadioButton3.Caption:=SymSidechr[SymbolNo,2];
 DilgCnct.RadioButton3.Enabled:=True;
 DilgCnct.RadioButton4.Caption:=SymSidechr[SymbolNo,3];
 DilgCnct.RadioButton4.Enabled:=True;

 DilgCnct.RadioButton2.Checked:=True;

 DilgCnct.ShowModal;
 DilgCnct.Release;
 if not Dialog1OK  then  goto EXIT;
 NetYourSide:=SeatNo;
 HostPlayerSide:=SeatNo;

 if not NetWriteFile('DBP_HOST.'+schr[NetYourSide], DateTimeToStr(Now))
    then goto EXIT;

 DeleteFile(NetDir+'DBP_GUES.N');
 DeleteFile(NetDir+'DBP_GUES.S');
 DeleteFile(NetDir+'DBP_GUES.E');
 DeleteFile(NetDir+'DBP_GUES.W');

 for i:=0 to 3 do
   for j:=0 to 3 do
   begin
     DeleteFile(NetDir+'DBP_MES'+schr[i]+'.'+schr[j]);
   end;

 NetConnectedPlayer[0]:=0;
 NetConnectedPlayer[1]:=0;
 NetConnectedPlayer[2]:=0;
 NetConnectedPlayer[3]:=0;
 NetConnectedPlayer[NetYourSide]:=1;

 DisplayNetCircle('Host');

 NetPlayOpened:=True;
 NetConnected :=False;
 NetTimerPtr^.Enabled:=True;
 NetTimerPtr^.Interval:=Max(NetTiming,10);
 MainMenuEnabled;
 EXIT:
end;

function CloseNetworkPlay: Boolean;

{*************************************************************

   Called by Host Player.
   Delete 'DBP_HOST.x'

 *************************************************************}
var
 i:  integer;
label
 EXIT;

begin
 CloseNetworkPlay:=True;
 for i:=0 to 3 do  if FileExists(NetDir+'DBP_GUES.'+schr[i])  then
 begin
   SoundEffect(5);
   StrPCopy(Mes,SymSidechr[SymbolNo,i]+v710+char(13)+v711);
   if Application.MessageBox(Mes,zConf,
      MB_YESNO+MB_ICONQUESTION) = IDNO  then
   begin
     CloseNetworkPlay:=False;
     goto EXIT;
   end;
 end;

 DeleteFile(NetDir+'DBP_HOST.'+schr[NetYourSide]);
 EXIT:
end;

procedure ConnectNetwork;

{*************************************************************

 LAN:
   Create 'DBP_GUES.N' or 'DBP_GUES.S' or 'DBP_GUES.E' or 'DBP_GUES.W'

 *************************************************************}

var
 a:       string;
label
 EXIT;

begin
 if NetConnected  then  goto EXIT;
 if NetPlayOpened then  goto EXIT;
 HostPlayerSide:=-1;

 if FileExists(NetDir+'DBP_HOST.N')  then
 begin
   AssignFile(NetFile,NetDir+'DBP_HOST.N');
   HostPlayerSide:=0;
 end else
 begin
   AssignFile(NetFile,NetDir+'DBP_GUES.N');
 end;
 {$I-} Reset(NetFile); {$I+}

 DilgCnct:=TDilgCnct.Create(Application);
 if ioresult=0  then
 begin
   read(NetFile,a);
   CloseFile(NetFile);
   if LocalizationCode=2
     then  DilgCnct.RadioButton1.Caption:=SymSidechr[SymbolNo,0]+'  a démarrEen '+a
     else  DilgCnct.RadioButton1.Caption:=SymSidechr[SymbolNo,0]+'   started at '+a;
   DilgCnct.RadioButton1.Checked:=False;
   DilgCnct.RadioButton1.Enabled:=False;
 end else
 begin
   DilgCnct.RadioButton1.Caption:=SymSidechr[SymbolNo,0];
   DilgCnct.RadioButton1.Enabled:=True;
 end;

 if FileExists(NetDir+'DBP_HOST.S')  then
 begin
   AssignFile(NetFile,NetDir+'DBP_HOST.S');
   HostPlayerSide:=1;
 end else
 begin
   AssignFile(NetFile,NetDir+'DBP_GUES.S');
 end;
 {$I-} Reset(NetFile);{$I+}
 if ioresult=0  then
 begin
   read(NetFile,a);
   CloseFile(NetFile);
   if LocalizationCode=2
     then  DilgCnct.RadioButton2.Caption:=SymSidechr[SymbolNo,1]+'  a démarrEen '+a
     else  DilgCnct.RadioButton2.Caption:=SymSidechr[SymbolNo,1]+'   started at '+a;
   DilgCnct.RadioButton2.Checked:=False;
   DilgCnct.RadioButton2.Enabled:=False;
 end else
 begin
   DilgCnct.RadioButton2.Caption:=SymSidechr[SymbolNo,1];
   DilgCnct.RadioButton2.Enabled:=True;
 end;

 if FileExists(NetDir+'DBP_HOST.E')  then
 begin
   AssignFile(NetFile,NetDir+'DBP_HOST.E');
   HostPlayerSide:=2;
 end else
 begin
   AssignFile(NetFile,NetDir+'DBP_GUES.E');
 end;
 {$I-} Reset(NetFile); {$I+}
 if ioresult=0  then
 begin
   read(NetFile,a);
   CloseFile(NetFile);
   if LocalizationCode=2
     then  DilgCnct.RadioButton3.Caption:=SymSidechr[SymbolNo,2]+'  a démarrEen '+a
     else  DilgCnct.RadioButton3.Caption:=SymSidechr[SymbolNo,2]+'   started at '+a;
   DilgCnct.RadioButton3.Checked:=False;
   DilgCnct.RadioButton3.Enabled:=False;
 end else
 begin
   DilgCnct.RadioButton3.Caption:=SymSidechr[SymbolNo,2];
   DilgCnct.RadioButton3.Enabled:=True;
 end;

 if FileExists(NetDir+'DBP_HOST.W')  then
 begin
   AssignFile(NetFile,NetDir+'DBP_HOST.W');
   HostPlayerSide:=3;
 end else
 begin
   AssignFile(NetFile,NetDir+'DBP_GUES.W');
 end;
 {$I-} Reset(NetFile); {$I+}
 if ioresult=0  then
 begin
   read(NetFile,a);
   CloseFile(NetFile);
   if LocalizationCode=2
     then  DilgCnct.RadioButton4.Caption:=SymSidechr[SymbolNo,3]+'  a démarrEen '+a
     else  DilgCnct.RadioButton4.Caption:=SymSidechr[SymbolNo,3]+'   started at '+a;
   DilgCnct.RadioButton4.Checked:=False;
   DilgCnct.RadioButton4.Enabled:=False;
 end else
 begin
   DilgCnct.RadioButton4.Caption:=SymSidechr[SymbolNo,3];
   DilgCnct.RadioButton4.Enabled:=True;
 end;


 if HostPlayerSide=-1  then
 begin
   SoundEffect(6);
   StrPCopy(Mes,v715);
   Application.MessageBox(Mes,zError,MB_OK+MB_ICONSTOP);
   goto EXIT;
 end;


 if DilgCnct.RadioButton1.Enabled
    then DilgCnct.RadioButton1.Checked:=True else
 if DilgCnct.RadioButton2.Enabled
    then DilgCnct.RadioButton2.Checked:=True else
 if DilgCnct.RadioButton3.Enabled
    then DilgCnct.RadioButton3.Checked:=True else
 if DilgCnct.RadioButton4.Enabled
    then DilgCnct.RadioButton4.Checked:=True else
 begin
   SoundEffect(6);
   StrPCopy(Mes,v716);
   Application.MessageBox(Mes,zError,MB_OK+MB_ICONSTOP);
   goto EXIT;
 end;

 DilgCnct.ShowModal;
 DilgCnct.Release;
 if not Dialog1OK  then  goto EXIT;
 NetYourSide:=SeatNo;

 if not NetWriteFile('DBP_GUES.'+schr[NetYourSide], DateTimeToStr(Now))
    then  goto EXIT;

 NetConnected:=True;
 NetPlayOpened:=False;
 DisplayNetCircle('Guest');

{** Initialize screen **}

 StartNextSession1;     {Only for initialize}
 ndeal:=0;
 ClearHand;
 ClearPlay;
 ClearTrick;
 ClearContract;
 DisplayMode;
 ClearBoardTitle;
 ClearBidTitle;
 SessionStartLabelPtr^.Caption:=v11a+chr(13)+v11b+chr(13)+v11c;
 SessionStartLabelPtr^.Visible:=True;
 PlayStartBtnPtr^.Visible:=False;
 ContinueBtnPtr^.Visible:=False;
 AuctionStartBtnPtr^.Visible:=False;
 ButtonBorderPtr^.Visible:=False;
 MainMenuEnabled;

 NetTimerPtr^.Enabled:=True;
 NetTimerPtr^.Interval:=Max(NetTiming,10);

 EXIT:
end;

function DisconnectNetwork: Boolean;

{*************************************************************

 LAN:
   Delete 'DBP_GUSE.N' or 'DBP_GUSE.S' or 'DBP_GUES.E' or 'DBP_GUES.W'

 *************************************************************}

var
 i:     integer;
label
 EXIT;

begin
 DisconnectNetwork:=True;
 for i:=0 to 3 do
 begin
   if FileExists(NetDir+'DBP_HOST.'+schr[i])  then
   begin
     SoundEffect(5);
     StrPCopy(Mes,v712);
     if Application.MessageBox(Mes,zConf,
        MB_YESNO+MB_ICONQUESTION) = IDNO  then
     begin
       DisconnectNetwork:=False;
       goto EXIT;
     end;
   end;
 end;

 DeleteFile(NetDir+'DBP_GUES.'+schr[NetYourSide]);
 EXIT:
end;

{***** Continue to play *****}

procedure ContinueToPlay;
label
  EXIT;
begin
 DisplayMode;
 MainMenuEnabled;
 if st<=0  then  goto EXIT;
 DisplayHand;

 if PlayStartBtnPtr^.Visible then goto EXIT;
 if AuctionStartBtnPtr^.Visible then goto EXIT;
  if BidBtnPanelPtr^.Visible  then  DisplayBidBtnPanel; {Update Alert and Stop Button}
  if (st=1) and (nextbid<>4)   then
 begin
   ContinueBtnPtr^.Visible:=False;
   ButtonBorderPtr^.Visible:=False;
   if cplayer[cside]=1  then
   begin
     nextbid:=player[cside];
     if nextbid=0  then
     begin
       TimerPtr^.Enabled:=True;
       TimerPtr^.Interval:=5;
     end;
   end;
 end else
 if (st=2) and (nextplay<>4)  then
 begin
   ContinueBtnPtr^.Visible:=False;
   ButtonBorderPtr^.Visible:=False;
   if (pside<>dummy) and (cplayer[pside]=1) and (trkno<13)  then
   begin
     nextplay:=player[pside];
     TimerPtr^.Enabled:=True;
     TimerPtr^.Interval:=5;
     if nextplay=1 then DisplayCardSelectionMark
                   else CardSelectMarkPtr^.Visible:=False;
   end else
   if (pside=dummy)  and (cplayer[decls]=1) and (trkno<13)  then
   begin
     nextplay:=player[decls];
     TimerPtr^.Enabled:=True;
     TimerPtr^.Interval:=5;
     if nextplay=1 then DisplayCardSelectionMark
                   else CardSelectMarkPtr^.Visible:=False;
   end;
 end;

 EXIT:
end;

{***** End of Micro Bridge *****}

function endprocess: Boolean;
var
 i, k:   integer;
 f:      TextFile;

label  EXIT;

begin
 endprocess:=True;
 if EndprocessFlag=1  then  goto EXIT;

{ Network close checking }

 if NetConnected then
   if not DisconnectNetwork then
   begin
     endprocess:=False;
     goto EXIT;
   end;
 if NetPlayOpened then
   if not CloseNetworkPlay  then
   begin
     endprocess:=False;
     goto EXIT;
   end;

{ Check Closed Room Play and
  Send STOP flag to the Closed Room Play application }

 if (teammatch=1) and (reviewmode3=0) then
 begin
   if CroomStat<>0  then  UpdateClosedRoomResults;
   if CroomStat<>0  then
   begin
     SoundEffect(5);
     StrPCopy(Mes,v363+#13+v363a);
     if Application.MessageBox
           (Mes,zWarn, MB_YESNO+MB_ICONEXCLAMATION) = IDNO
        then  begin
                endprocess:=False;
                goto EXIT;
              end;
   end;
 end;


 if OneHandPlay=0  then
 begin
   {$I-}
   AssignFile(f,bidpath+'AUTOSTOP.FLG');
   rewrite(f);
   err:=ioresult;
   writeln(f,'STOP');
   CloseFile(f);
   {$I+}
 end;

{ Robot Play closing }

 if OneHandPlay=3  then
 begin
   if PipeLogOpen=1  then  CloseFile(NetFile);
   Pipe.Free;
 end;

{ save score }

 if AutomaticRecording=1                  then  SaveLastHandRecord;
 if (teamfilemode=1) or (PBNmode>=2) or
    (pairfilemode=1)                      then  savescore;
 if (teammatch=1) and (reviewmode3=0)     then  savescore2team;

 for i:=0 to 3 do
   for k:=0 to 1 do
     CardBackBmp[i,k].Free;

 for i:=0 to nbidtbl-1 do
 begin   
   GlobalUnlock(NsBidtblHandle[i]);
   GlobalUnlock(EwBidtblHandle[i]);
   GlobalFree(NsBidtblHandle[i]);
   GlobalFree(EwBidtblHandle[i]);
 end;

 GlobalUnlock(NsBidtblHandle_WK);
 GlobalUnlock(EwBidtblHandle_WK);

 GlobalFree(NsBidtblHandle_WK);
 GlobalFree(EwBidtblHandle_WK);

 StrDispose(Mes);
 StrDispose(zError);
 StrDispose(zInfo);
 StrDispose(zConf);
 StrDispose(zWarn);

 EndprocessFlag:=1;

 EXIT:
end;

end.