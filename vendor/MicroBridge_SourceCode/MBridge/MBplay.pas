unit MBplay;

interface

uses
  Windows, SysUtils, Messages, Classes, Graphics, Controls,
  Forms, Dialogs, Math,
  MBglob, MBdisp, MButil, MBnet, MBoneHnd, UnitDcls, UnitInfo, UnitOpld,
  MBdebug, PipeObjs, asmGlob, asmModul;

procedure PlayInitialize;
procedure PlayLoop;

implementation

procedure PlayInitialize;
var
  i,j:  integer;


 {*****************************************************************
  *
  *       Play Initialize
  *
  *****************************************************************}
begin
 for  i := 0 to 3 do
   for  j := 0 to 3 do
     hand[i,j] := handsave[i,j];

 if retract=0  then
 begin
   debuginfo(0);
   for i := 0 to 3 do
   begin
     if ((player[i]=0) or (player[i]=3))  then  PERSON_[i]:=0
                                          else  PERSON_[i]:=1;
     if (RegardNSasComputer=1) and (i<=1) then  PERSON_[i]:=0;
     if (RegardEWasComputer=1) and (i>=2) then  PERSON_[i]:=0;
   end;
   for  i := 0 to 3 do
     for  j := 0 to 3 do
     begin
       qsuitmn[i,j,dealno]:=QSUITMN_[j,i];
       qsuitmx[i,j,dealno]:=QSUITMX_[j,i];
       psuitmn[i,j,dealno]:=PSUITMN_[j,i];
       psuitmx[i,j,dealno]:=PSUITMX_[j,i];
     end;
   for  i := 0 to 3 do
   begin
     qhcpmn[i,dealno]:=QHCPMN_[i];
     qhcpmx[i,dealno]:=QHCPMX_[i];
     phcpmn[i,dealno]:=PHCPMN_[i];
     phcpmx[i,dealno]:=BHCPMX_[i];
     ptpmn[i,dealno] :=PTPMN_[i];
     ptpmx[i,dealno] :=BTPMX_[i];
     bnace[i,dealno] :=BNACE_[i];
     nkeycrd1[i,dealno] :=NKEYCRD1_[i];
     nkeycrd2[i,dealno] :=NKEYCRD2_[i];
   end;

   i:=1;
   While (FormInfo.Grid1.Cells[0,i]<>'') and (i<=40) do
   begin
     BidInfoSave[0,i,dealno]:=FormInfo.Grid1.Cells[0,i];
     BidInfoSave[1,i,dealno]:=Copy(FormInfo.Grid1.Cells[1,i]+'    ',1,4);
     BidInfoSave[2,i,dealno]:=Copy(FormInfo.Grid1.Cells[2,i]+'   ',1,3);
     BidInfoSave[3,i,dealno]:=Copy(FormInfo.Grid1.Cells[3,i]+'         ',1,9);
     BidInfoSave[4,i,dealno]:=Copy(FormInfo.Grid1.Cells[4,i]+'   ',1,3);
     BidInfoSave[5,i,dealno]:=Copy(FormInfo.Grid1.Cells[5,i]+'         ',1,9);
     BidInfoSave[6,i,dealno]:=Copy(FormInfo.Grid1.Cells[6,i]+'        ',1,8);
     BidInfoSave[7,i,dealno]:=Copy(FormInfo.Grid1.Cells[7,i]+'        ',1,8);
     BidInfoSave[8,i,dealno]:=Copy(FormInfo.Grid1.Cells[8,i]+'        ',1,8);
     BidInfoSave[9,i,dealno]:=Copy(FormInfo.Grid1.Cells[9,i]+'        ',1,8);
     BidInfoSave[10,i,dealno]:=FormInfo.Grid1.Cells[10,i];
     i:=i+1;
   end;
 end;

 if retract=0  then
   for  i := 0 to 12 do
   begin
     for  j := 0 to 3 do
       playsavew[i,j] := '   ';
     playsavew[i,4] := '  ';
   end
 else
 begin
   for  i := retracttrk to 12 do
   begin
     for  j := 0 to 3 do
       playsavew[i,j] := '   ';
     playsavew[i,4] := '  ';
   end;
 end;

 if pmode=4  then
 begin
   person1:=decls;
   setplayer;
   DisplaySide;
 end;

 trkno := 0;   { Use this setting in DisplayHand module }

 DisplayMode;
 DisplayBoardTitle;
 ClearTrick;
 DisplayInitTrick;
 DisplayHand;
 MsgPtr4^.Caption:='';

 initp ( pside );
 wside := pside;
 nextplay:=player[pside];

 trkno:=1;
 turn :=1;
 trkwin:= 0;
 BlockClaim:= 0;
 nswin := 0;
 ewwin := 0;
 win0  := 0;
 lose0 := 0;
 clmflg:= 0;
 compclmflg:=0;
 personplay:=0;
 if retract=0 then  claimsw2 := 1;
 if retract=0 then MainMenuEnabled;
end;


procedure PlayLoop;

 {*****************************************************************
  *
  *       Play Loop
  *
  *       Input:   trkno:     Trick No. (Starting = 1)
  *                turn:      1=1st player,  2=2nd player, .., 4=last player
  *                pside:     Next player side
  *                clmflg:    1=Person player's claim, 2=Person player's concede
  *
  *       Output:  trkno:     Next trick No.
  *                turn:      Next player turn
  *                cside:     Last player side
  *                pside:     Next player side
  *                nextplay:  =0  Computer
  *                           =1  Person
  *                           =2  Network (Person)
  *                           =3  Network (Computer)
  *                           =4  Play ended
  *                cmerr:     =0  No error,   =1  Play error
  *
  *****************************************************************}

var

 pfunc, illg,
 i, j, k:       integer;
 b: string;

label
 PL1, PL3A, PL5, CL2, CL2A, CL2B, CL3, PL8, PL9A, PL9B, PL10, PL11,
 EXIT, EXIT1;

begin
 PL1:
 cmerr := 0;
 ClickWaitingFlag:=0;
 if (turn=1) and (retract=0) then debuginfo(0);

 if compclmflg=2  then  goto CL2A; {Net player reject computer's claim or concede}
 if compclmflg=1  then  goto CL2B; {Net player accept computer's claim or concede}

 if clmflg<>0  then  goto CL2; {Person player's claim or concede}

 if ((reviewmode1=1) or ((reviewmode2=1) and not FreePlay)) and
    ( ((pcard=' - ') and (playsave[trkno, 0, dealno]='C l')) or
      (playsave[trkno-1, 0, dealno]='C l') )  then
 begin  clmflg:=1; goto CL2; end;   {Review mode claim}
 if ((reviewmode1=1) or ((reviewmode2=1) and not FreePlay)) and
    ( ((pcard=' - ') and (playsave[trkno, 0, dealno]='C o')) or
      (playsave[trkno-1, 0, dealno]='C o') )  then
 begin  clmflg:=2; goto CL2; end;   {Review mode concession}

 cside := pside;

 if TrustLengthLeadNTonly=1  then  {** Computer Tournament Only **}
   if (copy(cntrct,2,1)='N') then  TRSTLENG_ := 1
                             else  TRSTLENG_ := 0;

 if TrustSignals=1  then
 begin
   TRSTSIGN_:=1;
 end else                          {** Computer Tournament Only **}
 begin
   if ((decls<=1) and (PERSON_[2]=0) and (PERSON_[3]=0)) or
      ((decls>=2) and (PERSON_[0]=0) and (PERSON_[1]=0))
      then  TRSTSIGN_:=1   {Both defender are computer}
      else  TRSTSIGN_:=0;  {One of defender is human  }
 end;

 if (decls=2) or (decls=3)  then   {NS:  Defender}
 begin
   if copy(cntrct,2,1)<>'N'  then  LEADAK_ := LeadFromAKSuitNS
                             else  LEADAK_ := LeadFromAKNtNS;
   if (KfromAKvs5LevelNS=1) and (copy(cntrct,2,1)<>'N') and
     ((copy(cntrct,1,1)='5') or (copy(cntrct,1,1)='6') or
      (copy(cntrct,1,1)='7')) then LEADAK_ := 0;

   COUNTSG_ := CountSignalNS;
   UPDWNA_  := UpsideDownAttitudeNS;
   UPDWNC_  := UpsideDownCountNS;
   LENLEADN_:= LengthLeadNtNS;
   if (LenLeadLowestSuitNS=1) and (TrustNewLeadJackNS=0)
                             then  LENLEADN_:=3; {** Computer Tournament Only (Robo Bridge mode)**}
   LENLEADT_:= LengthLeadSuitNS;
   if LenLeadLowestSuitNS=1  then  LENLEADT_:=3; {** Computer Tournament Only **}
   S3LEADN_ := LeadFromxxxNtNS;
   S3LEADT_ := LeadFromxxxSuitNS;
   S4LEADN_ := LeadFromxxxxNtNS;
   S4LEADT_ := LeadFromxxxxSuitNS;

   S5LEADN_ := LeadFromxxxxxNtNS;
   S5LEADT_ := LeadFromxxxxxSuitNS;
   ZEROTWON_:= ZeroTwoLeadNtNS;
   ZEROTWOT_:= ZeroTwoLeadSuitNS;
   EXLEADXXXX_:= LeadFrom9xxxNS;

   RUSINOWN_:= RusinowLeadNtNS;           {** Computer Tournament Only **}
   RUSINOWT_:= RusinowLeadSuitNS;         {** Computer Tournament Only **}
   L10CONVN_:= Lead10NtNS;                {** Computer Tournament Only **}
   L10CONVT_:= Lead10SuitNS;              {** Computer Tournament Only **}
   LEADHXX_ := LeadFromHxxNS;             {** Computer Tournament Only **}
   L10ASX_  := Treat10AsSmallNS;          {** Computer Tournament Only **}
   L2ND109_ := Lead2ndIf109NS;            {** Computer Tournament Only **}
   WBRIDGE5_:= CountSig4RoundNS;          {** Computer Tournament Only **}
   if (CountSig4RoundNS=1)  then          {** Computer Tournament Only **}
     if (trkno<=7)  then   COUNTSG_ := 1
                    else   COUNTSG_ := 0;
   JACKNEW_ := TrustNewLeadJackNS;        {** Computer Tournament Only **}
   LFROMXX_ := LowFromxxNS;               {** Computer Tournament Only **}
 end else
 begin                              {EW:  Defender}
   if copy(cntrct,2,1)<>'N'  then  LEADAK_ := LeadFromAKSuitEW
                             else  LEADAK_ := LeadFromAKNtEW;
   if (KfromAKvs5LevelEW=1) and (copy(cntrct,2,1)<>'N') and
     ((copy(cntrct,1,1)='5') or (copy(cntrct,1,1)='6') or
      (copy(cntrct,1,1)='7')) then LEADAK_ := 0;

   COUNTSG_ := CountSignalEW;
   UPDWNA_  := UpsideDownAttitudeEW;
   UPDWNC_  := UpsideDownCountEW;
   LENLEADN_:= LengthLeadNtEW;
   if (LenLeadLowestSuitEW=1) and (TrustNewLeadJackEW=0)
                             then  LENLEADN_:=3; {** Computer Tournament Only (Robo Bridge mode)**}
   LENLEADT_:= LengthLeadSuitEW;
   if LenLeadLowestSuitEW=1  then  LENLEADT_:=3; {** Computer Tournament Only **}
   S3LEADN_ := LeadFromxxxNtEW;
   S3LEADT_ := LeadFromxxxSuitEW;
   S4LEADN_ := LeadFromxxxxNtEW;
   S4LEADT_ := LeadFromxxxxSuitEW;

   S5LEADN_ := LeadFromxxxxxNtEW;
   S5LEADT_ := LeadFromxxxxxSuitEW;
   ZEROTWON_:= ZeroTwoLeadNtEW;
   ZEROTWOT_:= ZeroTwoLeadSuitEW;
   EXLEADXXXX_:= LeadFrom9xxxEW;

   RUSINOWN_:= RusinowLeadNtEW;           {** Computer Tournament Only **}
   RUSINOWT_:= RusinowLeadSuitEW;         {** Computer Tournament Only **}
   L10CONVN_:= Lead10NtEW;                {** Computer Tournament Only **}
   L10CONVT_:= Lead10SuitEW;              {** Computer Tournament Only **}
   LEADHXX_ := LeadFromHxxEW;             {** Computer Tournament Only **}
   L10ASX_  := Treat10AsSmallEW;          {** Computer Tournament Only **}
   L2ND109_ := Lead2ndIf109EW;            {** Computer Tournament Only **}
   WBRIDGE5_:= CountSig4RoundEW;          {** Computer Tournament Only **}
   if (CountSig4RoundEW=1)  then          {** Computer Tournament Only **}
     if (trkno<=7)  then   COUNTSG_ := 1
                    else   COUNTSG_ := 0;
   JACKNEW_ := TrustNewLeadJackEW;        {** Computer Tournament Only **}
   LFROMXX_ := LowFromxxEW;               {** Computer Tournament Only **}
 end;

 if (reviewmode1=1) or
   ((reviewmode2=1) and not FreePlay) then  begin pfunc:=2;  goto PL3A; end;
 if ((OneHandPlay=1) or (OneHandPlay=3)) and (OneHandReplay=1)
                                      then  begin pfunc:=2;  goto PL3A; end;

 if (SpecifyOpeningLead=1) and (retract=0) and
    (trkno=1) and (turn=1) and ((pmode=0) or (player[cside]=0)) then
 begin
   DilgOpld:=TDilgOpld.Create(Application);
   DilgOpld.ShowModal;
   DilgOpld.Release;
   if pcard='   ' then begin pfunc:=1; goto PL5; end;
   pfunc:=2;
   goto PL3A;
 end;

 if (pmode=0) or
   ((OneHandPlay=0) and (trkno=13))   then  begin pfunc:=1;  goto PL5;  end;
 if  cside<>dummy            then
       if  player[cside]=0   then  begin pfunc:=1;  goto PL5;  end
                             else  begin pfunc:=2;  goto PL3A; end;
 if  player[decls]=0         then  begin pfunc:=1;  goto PL5;  end
                             else  begin pfunc:=2;  goto PL3A; end;

 PL3A:                    {*** person player's play ***}

 play ( hand, pcard, pfunc, pside, wside, win0, lose0, clmflg, illg );

 if  illg  = 1   then
 begin
   if nextplay=1 then  DisplayCardSelectionMark;
   cmerr := 1;
   if (OneHandPlay=1) or (OneHandPlay=2)  then  SocketSend('ILLEGAL PLAY');
   if (OneHandPlay=3)                     then  PipeSend('ILLEGAL PLAY');
   goto EXIT;
 end;
 personplay:=1;
 goto PL8;


 PL5:                     {*** computer player's play ***}
 if  retract=0  then thinkingon;
 for  i := 0 to 3 do    handw[i] := String(hand[cside,i]);

 if  (cside<>decls) and (cside<>dummy) and
   (((player[(cside xor 1)]=0) and (DoubleDummyDefense=1)) or    {Computer pair defense}
    ((player[(cside xor 1)]=1) and (DoubleDummyPartner=1))) then {Computer partner defense}
 begin
   SetPlevel(0,0);
 end else
 if  (cside<>decls) and (cside<>dummy)  then
 begin
   SetPlevel(plevel,0);
 end else
 begin
   SetPlevel(plevel,1);
 end;

 MainMenuDisabled;

 play ( hand, pcard, pfunc, pside, wside, win0, lose0, clmflg, illg );

 MainMenuEnabled;

 if  retract=0  then debuginfo(2);
 if  retract=0  then thinkingoff;

 if OneHandPlay<>0  then
 begin
   for i:=0 to 3 do
     for j:=0 to 13  do
       if  String(pcard)=CardChar[i,j]  then
       begin
         if j=13  then  b:=CardChar_OH[i,4]
                  else  b:=CardChar_OH[i,j];
         if (OneHandPlay=1) or (OneHandPlay=2)
           then  SocketSend(SideChr_OH[cside]+' plays '+b)
           else  PipeSend(b);
       end;
 end;

 { ** Check claim or concede ** }

 if  retract<>0                        then  goto PL8;
 if  claimsw2=0                        then  goto PL8;
 if (clmflg=0  ) or (trkno=13)         then  goto PL8;
 if (cside<>decls) and (cside<>dummy)  then  goto PL8;
 if (clmflg=1) and (claimsw=0)         then  goto PL8;
 if (clmflg=2) and (concedesw=0)       then  goto PL8;
 if (clmflg=1) and (win0<>(14-trkno))  then  goto PL8;
 if (clmflg=2) and (lose0<>(14-trkno)) then  goto PL8;

 for  i := 0 to 3 do
 begin
   cm            := String(hand[cside,i]);
   hand[cside,i] := ShortString(handw[i]);
   handw[i]      := cm;
 end;


 CL2:                 { ** Person player's claim or concede also jump here ** }
 ShowHand;
 if (reviewmode1=0) and ((reviewmode2=0) or FreePlay) and (player[decls]<>0)
                                                               then  goto CL2B;

 if (reviewmode1=0) and ((reviewmode2=0) or FreePlay)  then
 begin
   if clmflg=1  then
   begin
     if NetPlayOpened then    {*** LAN Play ***}
     begin
       if not NetWriteFile('DBP_CLM.REQ', '')  then  goto CL2B;
       compclmflg:=1;
       goto EXIT1;
     end;

     SoundEffect(5);

     DilgDcls:=TDilgDcls.Create(Application);
     DilgDcls.Label1.Caption:=v155;
     DilgDcls.Label2.Caption:=v156;
     DilgDcls.Label3.Caption:=v157;
     DilgDcls.ShowModal;
     DilgDcls.Release;
     if Dialog1OK  then  goto CL2B;
   end else
   begin
     if NetPlayOpened then
     begin
       if not NetWriteFile('DBP_CON.REQ', '')  then  goto CL2B;
       compclmflg:=1;
       goto EXIT1;
     end;

     SoundEffect(5);
     DilgDcls:=TDilgDcls.Create(Application);
     DilgDcls.Label1.Caption:=v155a;
     DilgDcls.Label2.Caption:=v156a;
     DilgDcls.Label3.Caption:=v157a;
     DilgDcls.ShowModal;
     DilgDcls.Release;

     if Dialog1OK  then  goto CL2B;
   end;
 end else
 begin
   if clmflg=1  then
   begin
     SoundEffect(5);
     StrPCopy(Mes,v155+char(13)+v156);
     Application.MessageBox(Mes,zInfo,MB_OK+MB_ICONINFORMATION);
   end else
   begin
     SoundEffect(5);
     StrPCopy(Mes,v155a+char(13)+v156a);
     Application.MessageBox(Mes,zInfo,MB_OK+MB_ICONINFORMATION);
   end;
   goto CL2B;
 end;

{** Reject the claim or concession **}

 CL2A:
 compclmflg:=0;
 for  i := 0 to 3 do  hand[cside,i] := ShortString(handw[i]);
 for  i := 0 to 3 do
   for  j := 0 to 3 do
     handold[i,j] := '-';
 DisplayHand;
 claimsw2 := 0;
 BlockClaim:= 0;
 goto PL8;

{** Accept the claim or concession **}

 CL2B:
 compclmflg:=0;
 if clmflg=1  then  trkwin:= trkwin + 14 - trkno;

 if (reviewmode1<>0) or (reviewmode2<>0)  then  goto CL3;

 if turn=1
   then  j := trkno
   else  begin
           j := trkno+1;
           for k:=0 to 3  do
           if playsavew[trkno-1,k]='   '  then  playsavew[trkno-1,k]:=' - ';
           if playsavew[trkno-1,4]='  '   then  playsavew[trkno-1,4]:=' -';
         end;

 for  i := j to 13 do
 begin
   for k:=0 to 3  do  playsavew[i-1,k] := ' - ';
   playsavew[i-1,4] := ' -';
 end;

 if clmflg=1  then
 begin
   playsavew[j-1,0] := 'C l';
   playsavew[j-1,1] := 'a i';
   playsavew[j-1,2] := 'm  ';
 end else
 begin
   playsavew[j-1,0] := 'C o';
   playsavew[j-1,1] := 'n c';
   playsavew[j-1,2] := 'e d';
   playsavew[j-1,3] := 'e  ';
 end;

 CL3:
 nextplay:=4;
 TimerPtr^.Enabled:=True;
 TimerPtr^.Interval:=5;
 goto EXIT;


 PL8:

 DisplayPlay;
 DisplayHand;

 { **  Preparation for next play  ** }

 NetSendBidAndPlay;
 turn:=turn+1;

 if retract=2  then   {HINT command}
 begin
   if ((turn<=4) and (trkno=retracttrk) and (turn=retractturn)) or
      ((turn> 4) and (trkno=(retracttrk-1)) and (retractturn=1)) then
   begin
     retract:=0;
     pmode := pmodesave;
     for i:=0 to 3 do player[i]:= playersave[i];
     DisplayHand;
     win0  := 0; {Claim & Concede OFF until computer plays a card}
     lose0 := 0;
     if turn=5  then  goto PL10;
   end;
 end;


 if turn<=4  then
 begin
  TimerPtr^.Enabled:=True;
  if pmode=2
          then  TimerPtr^.Interval:=Max(Min(PlayTiming, (3*NetTiming) div 4), 10)
  else if (reviewmode1=0) and ((reviewmode2=0) or FreePlay)
          then  TimerPtr^.Interval:=Max(PlayTiming,10)
          else  TimerPtr^.Interval:=PlayTiming+200;
  goto PL11;
 end;

 if  reviewmode1=1  then  goto PL9A;
 if ((pmode=1) or (pmode=2) or (pmode=4)) and (person1=dummy)  then  goto PL9A;
 if  pmode <> 0                    then  goto PL9B;

 {  < Continue button type >  }

 PL9A:
 if DelayAfterTrick<>0  then
 begin
   TimerPtr^.Enabled:=True;
   TimerPtr^.Interval:=Max(DelayAfterTrick,10);
   ClickWaitingFlag:=1;
   MsgPtr4^.Caption:=v241;
   MsgPtr4^.Update;
   goto  PL10;
 end;
 ContinueBtnPtr^.Visible:=True;
 ButtonBorderPtr^.Visible:=True;
 goto  PL10;

 PL9B:

 {  < Waiting for click >  }

 if retract=1  then
 begin
   if (trkno+1)=retracttrk  then
   begin
     retract:=0;
     pmode := pmodesave;
     for i:=0 to 3 do player[i]:= playersave[i];
     DisplayHand;
     win0  := 0; {Claim & Concede OFF until computer plays a card}
     lose0 := 0;
   end;
   goto PL10;
 end;

 if retract=2  then  goto PL10;  {HINT command}

 if DelayAfterTrick<>0  then
 begin
   TimerPtr^.Enabled:=True;
   TimerPtr^.Interval:=Max(DelayAfterTrick,10);
 end;
 ClickWaitingFlag:=1;
 MsgPtr4^.Caption:=v241;
 MsgPtr4^.Update;

 PL10:
 if  ( wside div 2 ) = ( decls div 2 )   then  trkwin := trkwin + 1;
 if  wside > 1  then  ewwin:=ewwin+1
                else  nswin:=nswin+1;
 DisplayTrick;
 turn:=1;
 trkno:=trkno+1;
 personplay:=0;

 PL11:
 if  trkno>13                      then  nextplay:=4  else
 if (OneHandPlay=0) and (trkno=13) then  nextplay:=0  else
 if  pside<>dummy                  then  nextplay:=player[pside]
                                   else  nextplay:=player[decls];

 if (nextplay=1) and (turn<>1) and (retract=0)
   then DisplayCardSelectionMark;
    {DisplayCardSelectionMark in DisplayLeadSide when turn=1}

 if (OneHandPlay=1) or (OneHandPlay=2)  then
 begin
   if nextplay=4  then
   begin
     if OneHandPlay=1  then
     begin
     { If pfunc=1 and OneHandPlay=1, wait echo and then send SocketMesBuf }
       SocketMesBuf:=SideChr_OH[person1]+' ready for deal';
       if pfunc=2 then SocketSend(SocketMesBuf);
     end;
     SaveCompleteHand;
     MsgPtr4^.Caption:='Ready for deal';
   end else
   if (trkno=1) and (turn=2) and (person1<>dummy)  then
   begin
     SocketMesBuf:=SideChr_OH[person1]+' ready for dummy';
   { If pfunc=1 and OneHandPlay=1, wait echo and then send SocketMesBuf }
     if (pfunc=2) or (OneHandPlay=2) then SocketSend(SocketMesBuf);
     WaitingDummyHand:=1;
     MsgPtr4^.Caption:='Ready for dummy';
   end else
   if (nextplay=1) or
      ((OneHandPlay=1) and (OneHandReplay=1)) then
   begin
     b:=IntToStr(trkno);
     SocketMesBuf:=SideChr_OH[person1]+' ready for '+SideChr_OH[pside]+'''s card to trick '+b;
   { If pfunc=1 and OneHandPlay=1, wait echo and then send SocketMesBuf }
     if (pfunc=2) or (OneHandPlay=2) then
     begin
       if (turn=4) and (PlayWaitForViewingTM=1)  then  Wait500mSec;
       if (turn=4) and (PlayWaitForViewingTM>=2) then  WaitOneSec;
       SocketSend(SocketMesBuf);
     end;
     if (OneHandPlay=1) and (OneHandReplay=1) then
     begin
       TimerPtr^.Enabled:=False;
       if turn = 1  then
       begin
         ClearPlay;
         DisplayLeadSide;
         ClickWaitingFlag:=0;
       end;
     end;
   end else
   if (turn=1) and (nextplay=0) and (OneHandPlay=2)  then { Wait 'PLAYER TO LEAD' }
   begin
    { SocketSend(SideChr_OH[person1]+' ready to lead');}{**Protocol v14 only?**}
     TimerPtr^.Enabled:=False;
     ClickWaitingFlag:=0;
   end;
 end;

 if (OneHandPlay=3) then
 begin
   TimerPtr^.Enabled:=False;
   ClickWaitingFlag:=0;
   if nextplay=4  then
   begin
     SaveCompleteHand;
     MsgPtr4^.Caption:='Ready for deal';
   end;
 end;


 EXIT:
 if retract<>0 then
 begin
   pcard:=ShortString(playsavew[trkno-1, dpos[1,pside]]);
   goto PL1;   {Undo, HINT Loop}
 end;

 if cmerr<>0  then
 begin
   MsgPtr4^.Caption:=v252;
   SoundEffect(4);
 end;
 clmflg:=0;

 EXIT1:    {Jump here when LAN Play / claim or concede to keep clmflg}
 MainMenuEnabled;
end;

end.
