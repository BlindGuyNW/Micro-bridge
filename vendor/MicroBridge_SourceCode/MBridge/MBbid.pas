unit MBbid;

interface

uses
  Windows, SysUtils, Messages, Classes, Graphics, Controls,
  Forms, Dialogs, Math,
  MBglob, MBdisp, MButil, MBsc, MBnet, MBdebug, MBoneHnd,
  asmGlob, asmModul;

procedure BidInitialize;
procedure BidLoop;

implementation

procedure CopyBidTblNS(nbidseg: integer);
var
 i:  integer;
begin
  for i:=0 to 40959 do
    segbidtblNS_WK^[i]:=segbidtblNS[nbidseg]^[i];
end;

procedure CopyBidTblEW(nbidseg: integer);
var
 i:  integer;
begin
  for i:=0 to 40959 do
    segbidtblEW_WK^[i]:=segbidtblEW[nbidseg]^[i];
end;

procedure BidInitialize;
var
  i,j,ii,jj, illg:  integer;
  w:       string;


 {*****************************************************************
  *
  *       Bidding Initialize
  *
  *       Input:
  *         ManualContract    0=Normal
  *                           1=Set Manually by Contract Menu
  *         decls, cntrct     Only if ManualContract=1
  *
  *****************************************************************}
begin

{========== Load position dependent system.  **** Tournament only ***** }

{           bidsysXX:   1st/3rd seat bidding system                     }
{           bidsysXX24: 2nd/4th seat bidding system                     }
{           Assume 2nd/4th alert message equals 1st/3rd alert message.  }

  if bidsysNS24<>''  then
  begin
    if (dealer=0) or (dealer=1)  then  {NS: dealer}
    begin
      for i:=1 to nbidtblNS do
      begin
        w:=IntToStr(i-1);
        if (i-1)<10  then  w:='0'+w;
        bidload(bidpath+'BIDTBL'+w+'.'+bidsysNS, segbidtblNS[i-1]^);
      end;
    end else                           {EW: dealer}
    begin
      for i:=1 to nbidtblNS24 do
      begin
        w:=IntToStr(i-1);
        if (i-1)<10  then  w:='0'+w;
        bidload(bidpath+'BIDTBL'+w+'.'+bidsysNS24, segbidtblNS[i-1]^);
      end;
    end;
  end;

  if bidsysEW24<>''  then
  begin
    if (dealer=2) or (dealer=3)  then  {EW: dealer}
    begin
      for i:=1 to nbidtblEW do
      begin
        w:=IntToStr(i-1);
        if (i-1)<10  then  w:='0'+w;
        bidload(bidpath+'BIDTBL'+w+'.'+bidsysEW, segbidtblEW[i-1]^);
      end;
    end else                           {NS: dealer}
    begin
      for i:=1 to nbidtblEW24 do
      begin
        w:=IntToStr(i-1);
        if (i-1)<10  then  w:='0'+w;
        bidload(bidpath+'BIDTBL'+w+'.'+bidsysEW24, segbidtblEW[i-1]^);
      end;
    end;
  end;

{========== End of loading. }

 CopyBidTblNS(0);
 CopyBidTblEW(0);
 currentbidtbl:=0;
 opsidesave:=2;

 if retract=0  then
 begin
   NextBidInfo(0);
   debuginfo(0);
 end;

 if  dummychangeflag=1 then
 begin
  dummychange;
  dummychangeflag:=0;
 end;

 for  i := 0 to 3 do
   for  j := 0 to 3 do
     hand[i,j] := handsave[i,j];

{ svul[dealno] := vul; }

 if ManualContract=0  then   decls := 4;

 nbid   := 1;
 nbidp  := 0;
 LastPos:=-1;
 cside  := dealer;
 if pmode=4  then  nextbid:=0
             else  nextbid:=player[cside];

 if retract=0  then  ClearHand;
 if retract<>2  then
 begin
   ClearHandInfo;
   ClearBid;
   ClearBidTitle;
   ClearAlt;
   ClearContract;
   ClearTrick;
   ClearPlay;
   MsgPtr4^.Caption:='';

   DisplayHand;
   DisplayBidTitle;
   DisplayDealerSide;
 end;

 if GuideFlag<>0  then GuideBtnPtr^.Visible:=True;

 if (teammatch<>0) or (teamfilemode<>0) or
    (PBNmode>=2) or (pairfilemode<>0)  then
 begin
  if (sby[dealno]<>4) and (retract=0)  then
  begin
    SoundEffect(5);
    StrPCopy(Mes,v398+Char(13)+v398a);
    Application.MessageBox(Mes,zWarn,MB_OK+MB_ICONEXCLAMATION);
  end;
 end;

 if retract=0  then
 begin
   for i := 0 to 14 do
     for j := 0 to 3 do
       bidsavew[i,j] := '   ';
 end else
 begin
   ii := ( dpos[1, dealer] + retracttrk  )  div  4;
   jj := ( dpos[1, dealer] + retracttrk  )  mod  4;
   for j := jj to 3 do
     bidsavew[ii,j] := '   ';
   for i := ii+1 to 14 do
     for j := 0 to 3 do
       bidsavew[i,j] := '   ';
 end;

 AltMesSaveNow:=0;
 for i := 1 to 16 do
 begin
   AltMesSavew[0,i]:='';
   AltMesSavew[1,i]:='';
 end;

 for  i := 0 to 3 do
 begin
   StopAutoSetting[i]:=0;
   AUTOSET_[i]:=0;
   AUTOSETONCE_[i]:=0;
 end;
 AUTOSETB_:=0;

 if retract=0  then
 begin
   for  i := 1 to 40 do
     BidInfoSave[0,i,dealno]:='';
 end;

 { Initialize Bidding Rule History Table }
 if retract=0  then
 begin
   for  i := 0 to 15 do  HT_NBID_[i]:=$7F;
   HT_ADDR_[0]:=0;
 end else
 begin
   for  i := 0 to 15 do
     IF HT_NBID_[i]>=(retracttrk-1)  then  HT_NBID_[i]:=$7F;
 end;

 if ManualContract=1  then  {*** Set Contract Manuall ***}
 begin
   if  decls<>5  then    { Not pass out }
      initb ( ManualContract, decls, cntrct, illg );
 end else
                            {*** Noramal Initialize Procedure ***}
 begin
   initb ( ManualContract, decls, cntrct, illg );
   if retract=0 then  NextBidInfo(1); { Update 1st seat bids information }
 end;
end;


procedure BidLoop;

 {*****************************************************************
  *
  *       Bidding Loop
  *
  *       Input:   nbid:     Bid Seq. No. (Starting bid = 1, max 52)
  *                cside:    Current side to bid
  *                ManualContract: 0=Normal
  *                                1=Set Manually by Contract Menu
  *
  *       Output:  nbid      Next Bid Seq. No.
  *                cside     Next side to bid.
  *                nextbid   =0  Computer
  *                          =1  Person
  *                          =2  Network (Person)
  *                          =3  Network (Computer)
  *                          =4  Auction ended
  *                cmerr     =0  No error,   =1  Bid error
  *
  *****************************************************************}

var

 bfunc, pos,
 i, j, k, illg:       integer;
 a,c: string;
 b: string;
 contractw:           char5;

label  BD1, BD10, BD12, BD15, EXIT;

begin
 BD1:
 cmerr:=0;
 if ManualContract=1  then  goto BD15;

 bfunc := 0;
 if (player[cside] = 1) and (pmode = 1)  then  bfunc := 1;
 if (player[cside]>= 1) and (pmode = 2)  then  bfunc := 1;
 if (player[cside] = 1) and (pmode = 3)  then  bfunc := 1;
 if (reviewmode1=1) or
   ((reviewmode2=1) and not FreeBid)     then  bfunc := 1;
 if ((OneHandPlay=1) or (OneHandPlay=3)) and (OneHandReplay=1)
                                         then  bfunc := 1;

 if  bfunc = 0   then  goto BD10;

{*** person player's bidding ***}

 if  retract=0  then
 begin
   for i := 0 to 3 do
   begin
     if ((player[i]=0) or (player[i]=3))  then  PERSON_[i]:=0
                                          else  PERSON_[i]:=1;
     if (RegardNSasComputer=1) and (i<=1) then  PERSON_[i]:=0;
     if (RegardEWasComputer=1) and (i>=2) then  PERSON_[i]:=0;
   end;
 end;

 if (cside=0) or (cside=1)  then
 begin
   BWTYPE_:=BWtypeNS;
   RKCBTYPE_:=RKCBtypeNS;
 end else
 begin
   BWTYPE_:=BWtypeEW;
   RKCBTYPE_:=RKCBtypeEW;
 end;

 HINT_:=0;
 bidpr ( bfunc , bid, illg, decls, cntrct, alt, eot,
         nxtsgn, opside );

                              { opside=0 or 1  just opened by NS or EW }
                              { opside=2       not opened }
                              { opside=3       already opened }

 if alt>1000  then  alt:=alt-1000+AltNoMax;  { Convert non-table alert no. }

 if  illg  = 1   then
 begin
   cmerr := 1;
   if (OneHandPlay=1) or (OneHandPlay=2)  then  SocketSend('ILLEGAL BID');
   if (OneHandPlay=3)                     then  PipeSend('ILLEGAL BID');
   goto EXIT;
 end;

 if opside<=1  then  opsidesave:=opside;

 if (opside<>2) and (eot<=1)  then
 begin
   if (nxtsgn<>currentbidtbl) and (opsidesave=0)  then
   begin
     CopyBidTblNS(nxtsgn);
     currentbidtbl:=nxtsgn;
   end;

   if (nxtsgn<>currentbidtbl) and (opsidesave=1)  then
   begin
     CopyBidTblEW(nxtsgn);
     currentbidtbl:=nxtsgn;
   end;
 end;

 nbidp:=0;
 DisplayBid;
 UpdateHandInfo;

 NetSendBidAndPlay;

 if (alt<>0) and (not NetConnected) and
    (player[cside xor 1]<>1) and (player[cside xor 1]<>2) then
 begin
   DisplayAlt;
   if (pmode=2) and NetPlayOpened then
   begin
     a:=IntToStr(cside);
     NetSendCommand('Alert'+a);
   end;
 end;

 goto BD12;

{*** computer player's bidding ***}

 BD10:
 if  retract=0  then
 begin
   thinkingon;
   for i := 0 to 3 do
   begin
     if ((player[i]=0) or (player[i]=3))  then  PERSON_[i]:=0
                                          else  PERSON_[i]:=1;
     if (RegardNSasComputer=1) and (i<=1) then  PERSON_[i]:=0;
     if (RegardEWasComputer=1) and (i>=2) then  PERSON_[i]:=0;
   end;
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

 if (cside=0) or (cside=1)  then
 begin
   BWTYPE_:=BWtypeNS;
   RKCBTYPE_:=RKCBtypeNS;
 end else
 begin
   BWTYPE_:=BWtypeEW;
   RKCBTYPE_:=RKCBtypeEW;
 end;

 MainMenuDisabled;

 HINT_:=0;
 bidpr ( bfunc, bid, illg, decls, cntrct, alt, eot,
         nxtsgn, opside );

 if alt>1000  then  alt:=alt-1000+AltNoMax;  { Convert non-table alert no. }

 MainMenuEnabled;
 if  retract=0  then  debuginfo(1);

                                       { opside=0 or 1  just opened by NS or EW }
                                       { opside=2       not opened }
                                       { opside=3       already opened }

 if opside<=1  then  opsidesave:=opside;

 if (opside<>2) and (eot<=1)  then
 begin
   if (nxtsgn<>currentbidtbl) and (opsidesave=0)  then
   begin
     CopyBidTblNS(nxtsgn);
     currentbidtbl:=nxtsgn;
   end;

   if (nxtsgn<>currentbidtbl) and (opsidesave=1)  then
   begin
     CopyBidTblEW(nxtsgn);
     currentbidtbl:=nxtsgn;
   end;
 end;

 if retract=0  then thinkingoff;

 nbidp:=nbidp+1;
 DisplayBid;
 UpdateHandInfo;

 NetSendBidAndPlay;

 if OneHandPlay<>0  then
 begin
   if String(bid)=PassChar  then  b:=PassChar_OH  else
   if String(bid)=XChar     then  b:=XChar_OH     else
   if String(bid)=XXChar    then  b:=XXChar_OH    else
   for i:=0 to 4 do
     for j:=1 to 7  do
       if  String(bid)=BidChar[i,j]  then  b:=BidChar_OH[i,j];

   if (OneHandPlay=2) and (OlympusProject=0)  then
   begin
     if (alt<>0)  and (TMAlertIgnored=0) then   b:=b+' Alert.';
   end else
   if (OneHandPlay=2) and (OlympusProject=1)  then
   begin
     if (alt<>0) then   b:=b+' Alert.'
                 else   b:=b+' Infos.';

     a:=IntTostr(PHCPMN_[cside]);    {HCP}
     c:=IntTostr(BHCPMX_[cside]);
     b:=b+' HCP='+a+'-'+c;

     a:=IntTostr(PTPMN_[cside]);     {Total point}
     c:=IntTostr(BTPMX_[cside]);
     b:=b+',Total='+a+'-'+c;

     a:=IntTostr(PSUITMN_[0,cside]); {Club}
     c:=IntTostr(PSUITMX_[0,cside]);
     b:=b+',C='+a+'-'+c;

     a:=IntTostr(PSUITMN_[1,cside]); {Diamond}
     c:=IntTostr(PSUITMX_[1,cside]);
     b:=b+',D='+a+'-'+c;

     a:=IntTostr(PSUITMN_[2,cside]); {Heart}
     c:=IntTostr(PSUITMX_[2,cside]);
     b:=b+',H='+a+'-'+c;

     a:=IntTostr(PSUITMN_[3,cside]); {Spade}
     c:=IntTostr(PSUITMX_[3,cside]);
     b:=b+',S='+a+'-'+c+'.';
   end;

   if (OneHandPlay=1) or (OneHandPlay=2)
     then  SocketSend(SideChr_OH[person1]+' '+b);

   if OneHandPlay=3  then
   begin
     if alt<>0  then
     begin
       b:='';
       pos:= ( dpos[person1, dealer] + nbid - 1 )  mod  4;
       for j:= 0 to 3  do
       begin
         k:=25;
         while (k>0) and (altmes[j,pos,k]=' ')  do  k:=k-1;
         b:=b+copy(altmes[j,pos],1,k)+' ';
       end;
       PipeSend(String(bid)+' ALERT:'+b);
     end  else
       PipeSend(String(bid));
   end;
 end;

 if  alt<>0   then
 begin
   DisplayAlt;
   if (pmode=2) and NetPlayOpened then
   begin
     a:=IntToStr(cside);
     NetSendCommand('Alert'+a);
   end;
 end;

 { **  Preparation for next bidding  ** }

 BD12:
 for  i := 0 to 3 do    { Reset Manual Setting Flags }
 begin
   AUTOSET_[i]:=0;
   StopAutoSetting[i]:=0;
 end;
 AUTOSETB_:=0;

 if  decls = 4   then
 begin
   cside  := nextside[cside];
   nbid   := nbid + 1;
   if retract=0  then  NextBidInfo(1); { Update Next Bid Information }

   if pmode=4  then  nextbid:=0
               else  nextbid:=player[cside];

   if retract<>0  then
   begin
     if nbid=retracttrk  then
     begin
      retract:=0;
      pmode := pmodesave;
      for i:=0 to 3 do player[i]:= playersave[i];
      nextbid:=player[cside];
      if nbid>3  then  nbidp:=3
                 else  nbidp:=nbid;
     end else
     begin
       i := ( dpos[1, dealer] + nbid - 1 )  div  4;
       j := ( dpos[1, dealer] + nbid - 1 )  mod  4;
       bid:= ShortString(bidsavew[i, j]);
       goto BD1;  {Undo, HINT Loop}
     end;
   end;

   if reviewmode1=1  then
   begin
     if (nbid mod 4)=1 then
     begin
       ContinueBtnPtr^.Visible:=True;
       ButtonBorderPtr^.Visible:=True;
     end else
     begin
       TimerPtr^.Enabled:=True;
       TimerPtr^.Interval:=Max(BidTiming,10);
     end;
   end else

   if (reviewmode2=1) and not FreeBid  then
   begin
     if nextbid=0  then
     begin
       TimerPtr^.Enabled:=True;
       TimerPtr^.Interval:=Max(BidTiming,10);
     end;
   end else

   if (((OneHandPlay=1) or (OneHandPlay=2)) and (nextbid=1)) or
      ((OneHandPlay=1) and (OneHandReplay=1)) then
   begin
     SocketMesBuf:=SideChr_OH[person1]+' ready for '+SideChr_OH[cside]+'''s bid';
   { If bfunc=0 and OneHandPlay=1, wait echo and then send SocketMesBuf }
     if (bfunc=1) or (OneHandPlay=2) then
     begin
       if BidWaitForViewingTM=1  then  Wait500mSec;
       if BidWaitForViewingTM>=2 then  WaitOneSec;
       SocketSend(SocketMesBuf);
     end;
     if (OneHandPlay=1) and (OneHandReplay=1) then TimerPtr^.Enabled:=False;
   end else

   if (OneHandPlay=3) then
   begin
     TimerPtr^.Enabled:=False;
   end else

   if nextbid=0  then
   begin
     if ((nbid mod 4)=1) and ((pmode=0) or (pmode=4))  then
     begin
       ContinueBtnPtr^.Visible:=True;
       ButtonBorderPtr^.Visible:=True;
     end else
     begin
       TimerPtr^.Enabled:=True;
       if pmode=2
          then  TimerPtr^.Interval:=Max(Min(BidTiming, (3*NetTiming) div 4), 10)
          else  TimerPtr^.Interval:=Max(BidTiming,10);
     end;
   end;

   goto EXIT;
 end;

 { **  Set Contract ** }

 BD15:
 if decls=5  then  cntrct:='P.O.';

 if (reviewmode2=1) and FreeBid  then
 begin
   if (scnt[dealno]<>String(cntrct)) or (sby[dealno]<>decls)  then
   begin
     SoundEffect(5);
     if scnt[dealno]='P.O.'  then
     begin
       ConvContractSTtoLocal(scnt[dealno],contractw);
       StrPCopy(Mes,v322 +contractw+char(13)+v323);
     end else
     begin
       ConvContractSTtoLocal(scnt[dealno],contractw);
       StrPCopy(Mes,v322 +contractw+' by '+SymSidechr[SymbolNo,sby[dealno]]+char(13)+v323);
     end;

     if Application.MessageBox(Mes,zConf,
                               MB_YESNO+MB_ICONQUESTION) = IDYES  then
     begin
       cntrct:=ShortString(scnt[dealno]);
       decls :=sby[dealno];
       for j:=0 to 3 do
         for i:=0 to 14 do
           bidsavew[i,j]:=bidsave[i,j,dealno];

       DisplayRecordedBidSeq;
       FreeBid:=False;
       if  decls<>5  then    { Not pass out }
       begin
          i:=1;              { Set Manual Contract }
          initb ( i, decls, cntrct, illg );
       end;
     end;
   end  else
   begin
     FreeBid:=False;
   end;
   FreePlayLabelPtr^.Visible:=False;
 end;

 DisplayContract;
 if decls=5  then
 begin
   ClearBidTitle;
   if OneHandPlay=0  then  HandExpose;
   StartNextBoard;
   DisplayScore;
   if OneHandPlay<>0  then
   begin
     if OneHandPlay=1  then
     begin
     { If bfunc=0 and OneHandPlay=1, wait echo and then send SocketMesBuf }
       SocketMesBuf:=SideChr_OH[person1]+' ready for deal';
       if bfunc=1  then SocketSend(SocketMesBuf);
     end;
     SaveCompleteHand;
     MsgPtr4^.Caption:='Ready for deal';
   end;
 end else
 begin
   ClearBidBtnPanel;
   PlayStartBtnPtr^.Visible:=True;
   ButtonBorderPtr^.Visible:=True;
   if OneHandPlay=1  then
   begin
     SocketMesBuf:='Contract '+String(cntrct)+' by '+SideChr_OH[decls];
   { If bfunc=0 and OneHandPlay=1, wait echo and then send SocketMesBuf }
     if bfunc=1 then SocketSend(SocketMesBuf);
   end;
   if (OneHandPlay=2) then
     if ( ((decls=0) and (person1=2)) or
          ((decls=1) and (person1=3)) or
          ((decls=2) and (person1=1)) or
          ((decls=3) and (person1=0)) )   then
     begin  { If opening leader, send "PLAYER ready to lead" message }
      { SocketSend(SideChr_OH[person1]+' ready to lead'); }{**Protocol v14 only?**}
     end else
     begin  { If not opening leader, add "LET'S START PLAY" message to SockStringBuff }
       nSockStringBuff:=nSockStringBuff+1;
       SockStringBuff[nSockStringBuff]:='LET''S START PLAY'+#13+#10;
     end;
 end;
 nextbid := 4;
 if  decls = 0   then  dummy := 1;
 if  decls = 1   then  dummy := 0;
 if  decls = 2   then  dummy := 3;
 if  decls = 3   then  dummy := 2;

 EXIT:
 if cmerr<>0  then
 begin
   MsgPtr4^.Caption:=v250;
   SoundEffect(4);
 end;

 if nbid>52  then
 begin
   MsgPtr4^.Caption:='Caution:  Bidding sequence overflowed!';
   SoundEffect(4);
 end;

 MainMenuEnabled;
end;

end.
