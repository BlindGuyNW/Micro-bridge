unit MBdisp;

interface

uses
  Windows, SysUtils, Messages, Classes, Graphics, Controls,
  Forms, Dialogs, UnitWav, UnitInfo,
  MBglob, asmGlob;

procedure DisplayMode;

procedure ClearBoardTitle;
procedure DisplayBoardTitle;
procedure ClearBidTitle;
procedure DisplayBidTitle;

procedure DisplayLeadSide;
procedure DisplayCardSelectionMark;
procedure DisplayDealerSide;
procedure DisplaySide;

procedure ClearBidBtnPanel;
procedure DisplayBidBtnPanel;
procedure ClearBid;
procedure DisplayBid;
procedure DisplayRecordedBidSeq;
procedure ClearAlt;
procedure DisplayAlt;
procedure ClearContract;
procedure DisplayContract;
procedure ClearHandInfo;
procedure UpdateHandInfo;

procedure ClearHand;
procedure DisplayHand;
procedure ShowHand;
procedure ClearPlay;
procedure DisplayPlay;

procedure ClearTrick;
procedure DisplayTrick;
procedure DisplayInitTrick;
procedure DisplayNetCircle(a: string);
procedure ClearNetCircle;
procedure SoundEffect(SoundType: integer);

implementation

{ ***** Display Mode Infomation ***** }

procedure DisplayMode;

var
 i:     integer;
 n1,n2: string;

label  EXIT;

begin
 if retract<>0  then  goto EXIT;

 if  reviewmode1<>0   then  MsgPtr0^.Caption:=modechar[6] else
 if  reviewmode2<>0   then  MsgPtr0^.Caption:=modechar[7] else
 if ((teammatch<>0) and (reviewmode3=0)) or
    (PBNmode=2)       then  MsgPtr0^.Caption:=modechar[0] else
 if (teammatch<>0)    and
    (reviewmode3=1)   then  MsgPtr0^.Caption:=modechar[8] else
 if (teamfilemode<>0) or
    (PBNmode=3)       then  MsgPtr0^.Caption:=modechar[1] else
 if (pairfilemode<>0) and
    (pairmatchtype=0) then  MsgPtr0^.Caption:=modechar[2] else
 if (pairfilemode<>0) and
    (pairmatchtype=1) then  MsgPtr0^.Caption:=modechar[3] else
 if (pairfilemode<>0) and
    (pairmatchtype=2) then  MsgPtr0^.Caption:=modechar[4] else
                            MsgPtr0^.Caption:=modechar[5];

 if OneHandPlay=1    then  MsgPtr0^.Caption:='One Hand';
 if OneHandPlay=2    then  MsgPtr0^.Caption:='TableManager';
 if OneHandPlay=3    then  MsgPtr0^.Caption:='Robot';

 n1:=IntToStr(ndeal);
 if LocalizationCode=2  then
 begin
   if ndeal=0  then  MsgPtr1^.Caption:=''         else
   if ndeal=1  then  MsgPtr1^.Caption:='1 donne'  else
                     MsgPtr1^.Caption:=n1+' donnes';
 end else
 begin
   if ndeal=0  then  MsgPtr1^.Caption:=''         else
   if ndeal=1  then  MsgPtr1^.Caption:='1 board'  else
                     MsgPtr1^.Caption:=n1+' boards';
 end;

 if plevel=10  then  n1:='X'
               else  n1:=IntToStr(plevel);
 if ThreadNumber<10 then  n2:='0'+IntToStr(ThreadNumber)
                    else  n2:=IntToStr(ThreadNumber);

 if LocalizationCode=2  then
 begin
   MsgPtr2^.Caption:='Niveau '+blevelnschar[blevelns]+
                     blevelewchar[blevelew]+n1+' (T'+n2+')'+
                     doubledummychar[DoubleDummyDefense,DoubleDummyPartner]+
                     fixmodechar[fixedmode];
 end else
 begin
   MsgPtr2^.Caption:='Level '+blevelnschar[blevelns]+
                     blevelewchar[blevelew]+n1+' (T'+n2+')'+
                     doubledummychar[DoubleDummyDefense,DoubleDummyPartner]+
                     fixmodechar[fixedmode];
 end;

 MsgPtr3^.Caption:=SymNS[SymbolNo]+': '+copy(bidsysNS+'   ',1,3)+'  '+
                   SymEW[SymbolNo]+': '+copy(bidsysEW+'   ',1,3);

 if pmode=2 then
 begin
   for i:=0 to 3 do
   begin
     if  player[i]=0  then  PlayerTypePtr[dpos[person1,i]]^.Picture:=ComputerTypePtr^.Picture;
     if  player[i]=1  then  PlayerTypePtr[dpos[person1,i]]^.Picture:=YouTypePtr^.Picture;
     if  player[i]=2  then  PlayerTypePtr[dpos[person1,i]]^.Picture:=NetPersonTypePtr^.Picture;
     if  player[i]=3  then  PlayerTypePtr[dpos[person1,i]]^.Picture:=NetComputerTypePtr^.Picture;
   end;
 end else
 begin
   if (pmode=0) or ((pmode=4) and (st=1)) then
   begin
     PlayerTypePtr[0]^.Picture:=ComputerTypePtr^.Picture;
     PlayerTypePtr[1]^.Picture:=ComputerTypePtr^.Picture;
     PlayerTypePtr[2]^.Picture:=ComputerTypePtr^.Picture;
     PlayerTypePtr[3]^.Picture:=ComputerTypePtr^.Picture;
   end else
   if (pmode=1) or ((pmode=4) and (st=2)) then
   begin
     PlayerTypePtr[0]^.Picture:=YouTypePtr^.Picture;
     PlayerTypePtr[1]^.Picture:=ComputerTypePtr^.Picture;
     PlayerTypePtr[2]^.Picture:=ComputerTypePtr^.Picture;
     PlayerTypePtr[3]^.Picture:=ComputerTypePtr^.Picture;
   end else
   begin
     if  player[0]=1  then  PlayerTypePtr[dpos[person1,0]]^.Picture:=YouTypePtr^.Picture
                      else  PlayerTypePtr[dpos[person1,0]]^.Picture:=ComputerTypePtr^.Picture;
     if  player[1]=1  then  PlayerTypePtr[dpos[person1,1]]^.Picture:=YouTypePtr^.Picture
                      else  PlayerTypePtr[dpos[person1,1]]^.Picture:=ComputerTypePtr^.Picture;
     if  player[2]=1  then  PlayerTypePtr[dpos[person1,2]]^.Picture:=YouTypePtr^.Picture
                      else  PlayerTypePtr[dpos[person1,2]]^.Picture:=ComputerTypePtr^.Picture;
     if  player[3]=1  then  PlayerTypePtr[dpos[person1,3]]^.Picture:=YouTypePtr^.Picture
                      else  PlayerTypePtr[dpos[person1,3]]^.Picture:=ComputerTypePtr^.Picture;
   end;
 end;

 if NetPlayOpened then    {Check waiting person}
 begin
   for i:=0 to 3 do
     if (NetConnectedPlayer[i]=1) and (player[i]=0) and (i<>NetYourSide)  then
         PlayerTypePtr[dpos[NetYourSide,i]]^.Picture:=NetWaitTypePtr^.Picture;
 end;

 for i:=0 to 3 do PlayerTypePtr[i]^.Visible:=True;

 EXIT:
end;


{ ***** Clear Board Infomation ***** }

procedure ClearBoardTitle;
begin
  InfoPanelPtr^.Visible:=False;
end;

{ ***** Display Board Information ***** }

procedure DisplayBoardTitle;
var
 n1, n2:   string;

label  DB1, EXIT;

begin
 if retract<>0  then  goto EXIT;
 if MonotoneColor=1 then  goto DB1;

 if (st=0) or (vul=0)  then
 begin
   SideLabelPtr[0]^.Font.Color:=clBlack;
   SideLabelPtr[1]^.Font.Color:=clBlack;
   SideLabelPtr[2]^.Font.Color:=clBlack;
   SideLabelPtr[3]^.Font.Color:=clBlack;
 end  else

 if  vul = 3  then
 begin
   SideLabelPtr[0]^.Font.Color:=clRed;
   SideLabelPtr[1]^.Font.Color:=clRed;
   SideLabelPtr[2]^.Font.Color:=clRed;
   SideLabelPtr[3]^.Font.Color:=clRed;
 end  else

 if ((vul = 1) and ((person1=0) or (person1=1))) or
    ((vul = 2) and ((person1=2) or (person1=3)))  then
 begin
   SideLabelPtr[0]^.Font.Color:=clRed;
   SideLabelPtr[1]^.Font.Color:=clBlack;
   SideLabelPtr[2]^.Font.Color:=clRed;
   SideLabelPtr[3]^.Font.Color:=clBlack;
 end else

 if ((vul = 1) and ((person1=2) or (person1=3))) or
    ((vul = 2) and ((person1=0) or (person1=1)))  then
 begin
   SideLabelPtr[0]^.Font.Color:=clBlack;
   SideLabelPtr[1]^.Font.Color:=clRed;
   SideLabelPtr[2]^.Font.Color:=clBlack;
   SideLabelPtr[3]^.Font.Color:=clRed;
 end;

 DB1:
 if  st=0  then
 begin
   n2:=IntToStr(ndeal);
   if LocalizationCode=2  then
   begin
     BoardNoLabelPtr^.Caption:='Nouvelle partie';
     if ndeal=1  then VulLabelPtr^.Caption:=n2+'  donne'
                 else VulLabelPtr^.Caption:=n2+'  donnes';
   end else
   begin
     BoardNoLabelPtr^.Caption:='New Session';
     if ndeal=1  then VulLabelPtr^.Caption:=n2+'  Board'
                 else VulLabelPtr^.Caption:=n2+'  Boards';
   end;

   DealerLabelPtr^.Caption :='';
 end else
 begin
   VulLabelPtr^.Caption    := SymVulchr[SymbolNo,vul];
   n1:=IntToStr(BoardNo[dealno]);
   if LocalizationCode=2  then
   begin
     BoardNoLabelPtr^.Caption:='Etui n° '+n1;
     DealerLabelPtr^.Caption :='Donneur: '+SymSidechr[SymbolNo,dealer];
   end else
   begin
     BoardNoLabelPtr^.Caption:='Board No. '+n1;
     DealerLabelPtr^.Caption :='Dealer:    '+SymSidechr[SymbolNo,dealer];
   end;
 end;

 InfoPanelPtr^.Visible:=True;

 EXIT:
end;

{ ***** Clear auction panel, bidding button panel, bidding panel ***** }

procedure  ClearBidTitle;

var
 i:    integer;

begin

 for i:=0 to 3 do
 begin
   BiddingPtr[i]^.Visible:=False;
   AltBtnPtr[i]^.Visible:=False;
   BidPanelPtr[i]^.Visible:=False;
 end;

 ClearBidBtnPanel;
 if not((st=1) and (decls=5)) then
           AuctionPanelPtr^.Visible:=False;
end;


{ ***** Initialize auction panel, bidding button panel, bidding panel ***** }

procedure  DisplayBidTitle;

var
 i, j:    integer;

label   EXIT;

begin
 if (st=2) or (decls=5)  then  goto EXIT;

 for i:=0 to 3 do
 begin
   BiddingPtr[i]^.Visible:=False;
   AltBtnPtr[i]^.Visible:=False;
   BidPanelPtr[i]^.Visible:=True;
 end;

 for j:=0 to 3 do
   for i:=0 to 14 do
     BidSeqPtr[i,j]^.Visible:=False;

 AuctionPanelPtr^.Visible:=True;

 for i:=0 to 4 do
   for j:=1 to 7 do
     BidBtnPtr[i,j]^.Enabled:=True;

 XBtnPtr^.Enabled :=False;
 XXBtnPtr^.Enabled:=False;

 if retract=0  then
 begin
   if (st=0) or (pmode=0) or (pmode=4) or (reviewmode1=1)
          then  ClearBidBtnPanel
          else  DisplayBidBtnPanel;
 end else
 begin
   if (st=0) or (pmodesave=0) or (pmodesave=4) or (reviewmode1=1)
          then  ClearBidBtnPanel
          else  DisplayBidBtnPanel;
 end;

 EXIT:
end;


{ ***** Display Lead Side ***** }

procedure  DisplayLeadSide;

begin
 if retract=0  then
 begin
  if st=2  then
  begin
    DealerSidePtr^.Top :=DealerSideTop[dpos[person1,pside]];
    DealerSidePtr^.Left:=DealerSideLeft[dpos[person1,pside]];
    DealerSidePtr^.Visible:=True;
    DealerSidePtr^.Update;

    if nextplay=1 then DisplayCardSelectionMark;
  end;
 end;
end;

{ ***** Display Card Selection Mark and set Range ***** }

procedure  DisplayCardSelectionMark;
var
  i, jd:   integer;
  center:  Boolean;
label  EXIT;

begin
 if st<>2  then  goto EXIT;
 if OneHandPlay<>0  then  goto EXIT;
 if (KeyboardPlay=0) or (reviewmode1=1) then
 begin
   CardSelectMarkPtr^.Visible:=False;
   goto EXIT;
 end;

 jd:=dpos[person1,pside];   {jd: position}
 If turn=1  then
 begin
   center:=True;
   SelectStart:=1;
   for i:=1 to 13 do  if SelectPosSuit[i,jd]<>4  then  SelectEnd:=i;
 end else
 begin
   center:=False;
   SelectStart:=0;
   for i:=1 to 13 do
     if SelectPosSuit[i,jd]=LeadSuitMark  then
        if SelectStart=0  then  begin  SelectStart:=i; SelectEnd:=i; end
                          else  SelectEnd:=i;
   if SelectStart=0  then
   begin
     center:=True;
     SelectStart:=1;
     for i:=1 to 13 do  if SelectPosSuit[i,jd]<>4  then  SelectEnd:=i;
   end;
 end;

 if center  then
 begin
   SelectCurrent:=(SelectStart+SelectEnd) div 2;
   CardSelectMarkPtr^.Left:=SelectPosX[SelectCurrent,jd];
   CardSelectMarkPtr^.Top :=SelectPosY[SelectCurrent,jd];
 end else
 begin
   SelectCurrent:=SelectEnd;
   CardSelectMarkPtr^.Left:=SelectPosX[SelectCurrent,jd];
   CardSelectMarkPtr^.Top :=SelectPosY[SelectCurrent,jd];
 end;

 CardSelectMarkPtr^.Visible:=True;
 CardSelectMarkPtr^.BringToFront;
 CardSelectMarkPtr^.Update;

 EXIT:
end;

{ ***** Display Dealer Side ***** }

procedure  DisplayDealerSide;
begin
 if retract=0  then
 begin
   DealerSidePtr^.Visible:=False;
   if st>0 then
   begin
     DealerSidePtr^.Top :=DealerSideTop[dpos[person1,dealer]];
     DealerSidePtr^.Left:=DealerSideLeft[dpos[person1,dealer]];
     DealerSidePtr^.Visible:=True;
   end;
 end;
end;

{ ***** Display Side Label ***** }

procedure  DisplaySide;
var
 j:        integer;

begin
 for j:=0 to 3  do
 begin
  SideLabelPtr[dpos[person1,j]]^.Caption:=SymSide[SymbolNo,j];
 end;
end;

{ ***** Clear BidBtnPanel ***** }

procedure ClearBidBtnPanel;
begin
 BidBtnPanelPtr^.Visible:=False;
end;

{ ***** Display BidBtnPanel ***** }

procedure DisplayBidBtnPanel;
begin
 if ((player[0]=1) or (player[0]=2)) and
    ((player[1]=1) or (player[1]=2)) and
    ((player[2]=1) or (player[2]=2)) and
    ((player[3]=1) or (player[3]=2)) and
    ((player[0]+player[1]+player[2]+player[3])=7)
 then  NetStopBtnPtr^.Enabled:=True
 else  NetStopBtnPtr^.Enabled:=False;

 if OneHandPlay=0  then
 begin
   NetAltBtnPtr^.Enabled:=False;
   BidBtnPanelPtr^.Visible:=True;
   PassBtnPtr^.SetFocus;
 end;  
end;

{ ***** Clear bidding ***** }

procedure  ClearBid;
var
 i:  integer;
begin
 for i:=0 to 3 do
   BiddingPtr[i]^.Visible:=False;
end;


{ ***** Display bidding ***** }

procedure  DisplayBid;
var
 a:             string;
 b0,b1:         string;
 i, j, k,
 pos, nextpos:  integer;

label  BID0, BIDA, BIDB;

begin

 if (String(bid)<>PassChar) and (String(bid)<>XChar) and (String(bid)<>XXChar) then
 begin
   for j:=1 to 7  do
     for i:=0 to 4  do
     begin
       BidBtnPtr[i,j]^.Enabled:=False;
       if  String(bid)=BidChar[i,j]  then  goto BID0;
     end;
 end;

 BID0:
 pos    := ( dpos[person1, dealer] + nbid - 1 )  mod  4;
 if pos=3  then  nextpos:=0
           else  nextpos:=pos+1;

 if  (alt<>0) and ((opsidesave=0) or
     ((opsidesave=2) and (cside<=1)))  then
 begin
   for j:= 0 to 3  do
     altmes[j,pos]:=altmesNS[j,alt];
 end else
 if  (alt<>0) and ((opsidesave=1) or
     ((opsidesave=2) and (cside>=2))) then
 begin
   for j:= 0 to 3  do
     altmes[j,pos]:=altmesEW[j,alt];
 end;

 a:=String(bid);
 for k:=0 to 4 do
   if copy(a,2,2)=SymSuit[0,k]  then
   begin
     a:=copy(a,1,1)+SymSuit[SymbolNo,k];
     Break;
   end;

 if alt<>0  then
 begin
   b0:=altmes[0,pos];
   k:=Length(b0);
   while (k>0) and (b0[k]=' ')  do  k:=k-1;
   b0:=copy(b0,1,k)+' '+altmes[1,pos];
   k:=Length(b0);
   while (k>0) and (b0[k]=' ')  do  k:=k-1;
   b0:=copy(b0,1,k);
   b1:=altmes[2,pos];
   k:=Length(b1);
   while (k>0) and (b1[k]=' ')  do  k:=k-1;
   b1:=copy(b1,1,k)+' '+altmes[3,pos];
   k:=Length(b1);
   while (k>0) and (b1[k]=' ')  do  k:=k-1;
   b1:=copy(b1,1,k);

   if (b0<>'') or (b1<>'')  then
   begin
     AltMesSaveNow:=AltMesSaveNow+1;
     AltMesSavew[0,AltMesSaveNow]:=copy(a+':  ',1,5)+b0;
     if b1=''  then  AltMesSavew[1,AltMesSaveNow]:=''
               else  AltMesSavew[1,AltMesSaveNow]:='     '+b1;
   end;
 end;


 if (retract<>0)  then
   if (nbid+3)<retracttrk  then  goto BIDB;

 if (String(bid)=PassChar) and (LastPos>=0) then
 begin
   if ((pos+1) mod 2)=(LastPos mod 2)  then  {Partner's bid}
   begin
     XBtnPtr^.Enabled :=False;
     XXBtnPtr^.Enabled:=False;
   end else                                  {Opponent's bid}
   begin
     if LastCall=XChar  then
     begin
       XBtnPtr^.Enabled :=False;
       XXBtnPtr^.Enabled:=True;
     end else
     if LastCall=XXChar  then
     begin
       XBtnPtr^.Enabled :=False;
       XXBtnPtr^.Enabled:=False;
     end else
     begin
       XBtnPtr^.Enabled :=True;
       XXBtnPtr^.Enabled:=False;
     end;
   end;
 end else
 if (String(bid)<>PassChar) then
 begin
   LastCall:=String(bid);
   LastPos:=pos;
   if String(bid)=XChar  then
   begin
     XBtnPtr^.Enabled :=False;
     XXBtnPtr^.Enabled:=True;
   end else
   if String(bid)=XXChar  then
   begin
     XBtnPtr^.Enabled :=False;
     XXBtnPtr^.Enabled:=False;
   end else
   begin
     XBtnPtr^.Enabled :=True;
     XXBtnPtr^.Enabled:=False;
   end;
 end;


 BiddingPtr[pos]^.Visible:=False; {Need this setting before GetBitmap}
 if STring(bid)=PassChar  then
 begin
   BidImageListPtr^.GetBitmap(35,BiddingPtr[pos]^.Picture.Bitmap);
 end else
 if String(bid)=XChar  then
 begin
   BidImageListPtr^.GetBitmap(36,BiddingPtr[pos]^.Picture.Bitmap);
 end else
 if String(bid)=XXChar  then
 begin
   BidImageListPtr^.GetBitmap(37,BiddingPtr[pos]^.Picture.Bitmap);
 end else
 begin
   for j:=1 to 7  do
     for i:=0 to 4  do
     begin
       if  String(bid)=BidChar[i,j]  then
       begin
         BidImageListPtr^.GetBitmap(5*(j-1)+i,BiddingPtr[pos]^.Picture.Bitmap);
         goto BIDA;
       end;
     end;
 end;

 BIDA:
 BiddingPtr[pos]^.Visible:=True;

 if (pmode<>0) and (pmode<>4) and (reviewmode1=0) then
 begin
  AppProcessMessages:=True;
  Application.ProcessMessages;  {Show alert message box if AltBtn was pushed}
  AppProcessMessages:=False;

  AltBtnPtr[nextpos]^.Visible:=False;
  BiddingPtr[nextpos]^.Visible:=False;
 end;

 { In the case of LAN play, enable Alert Button when partner's bid is shown.}

 if ((player[person1]=1) and (player[person1 xor 1]=2) and
     (BiddingPtr[2]^.Visible))
 then  NetAltBtnPtr^.Enabled:=True
 else  NetAltBtnPtr^.Enabled:=False;

 if  BidBtnPanelPtr^.Visible  then  PassBtnPtr^.SetFocus;

 BIDB:
 i := ( dpos[1, dealer] + nbid - 1 )  div  4;
 j := ( dpos[1, dealer] + nbid - 1 )  mod  4;
 if retract=0  then  BidSeqPtr[i,j]^.Picture:=BiddingPtr[pos]^.Picture;
 BidSeqPtr[i,j]^.Visible:=True;
 BidScrollBoxPtr^.ScrollInView(BidSeqPtr[i,j]^);

 i := ( dpos[1, dealer] + nbid - 1 )  div  4;
 j := ( dpos[1, dealer] + nbid - 1 )  mod  4;
 bidsavew[i, j] := String(bid);

 if retract=0  then  SoundEffect(1);
end;


{ ***** Display Sequence in Hand Record File ***** }

procedure  DisplayRecordedBidSeq;
var
 i, j,
 ii,jj:  integer;
label
 BIDA;
begin
 for j:=0 to 3 do
   for i:=0 to 14 do
   begin
     if bidsavew[i,j]='   '  then
     begin
       BidSeqPtr[i,j]^.Visible:=False;
     end else
     begin
       BidSeqPtr[i,j]^.Visible:=False;  {Need this setting before GetBitmap}
       BidScrollBoxPtr^.ScrollInView(BidSeqPtr[i,j]^);

       if bidsavew[i,j]=PassChar  then
       begin
         BidImageListPtr^.GetBitmap(35,BidSeqPtr[i,j]^.Picture.Bitmap);
       end else
       if bidsavew[i,j]=XChar  then
       begin
         BidImageListPtr^.GetBitmap(36,BidSeqPtr[i,j]^.Picture.Bitmap);
       end else
       if bidsavew[i,j]=XXChar  then
       begin
         BidImageListPtr^.GetBitmap(37,BidSeqPtr[i,j]^.Picture.Bitmap);
       end else
       begin
         for jj:=1 to 7  do
           for ii:=0 to 4  do
           begin
             if  bidsavew[i,j]=BidChar[ii,jj]  then
             begin
               BidImageListPtr^.GetBitmap(5*(jj-1)+ii,
                                          BidSeqPtr[i,j]^.Picture.Bitmap);
               goto BIDA;
             end;
           end;
       end;
       BIDA:
       BidSeqPtr[i,j]^.Visible:=True;
     end;
   end;

end;

{ ***** Clear alert message ***** }

procedure  ClearAlt;

label  EXIT;

begin

 AltBtnPtr[0]^.Visible:=False;
 AltBtnPtr[1]^.Visible:=False;
 AltBtnPtr[2]^.Visible:=False;
 AltBtnPtr[3]^.Visible:=False;
 alt := 0;

 EXIT:
end;

{ ***** Display alert message ***** }

procedure  DisplayAlt;
label  EXIT;

begin
 if (altsw=0) or (alt=0) or
    (retract<>0) or (reviewmode1=1) or (reviewmode2=1) then  goto EXIT;

 if  (altsw=1) or
    ((altsw=2) and ((copy(bid,1,1)='1') or
     (copy(bid,1,1)='2') or (copy(bid,1,1)='3'))) then
 begin
   AltBtnPtr[dpos[person1, cside]]^.Glyph.Assign(AltImagePtr^.Picture);
   AltBtnType[dpos[person1, cside]]:=0;
   AltBtnPtr[dpos[person1, cside]]^.Visible:=True;
   SoundEffect(3);
   alt := 0;
 end;

 EXIT:
end;


{ ***** Clear contract title ***** }

procedure  ClearContract;
begin
  ContractLabelPtr^.Visible:=False;
  DeclarerLabelPtr^.Visible:=False;
  ContractPanelPtr^.Visible:=False;
  ContractImage1Ptr^.Visible:=False;
  ContractImage2Ptr^.Visible:=False;
end;


{ ***** Display contract title ***** }

procedure  DisplayContract;
var
  i, j:  integer;

label  EXIT;

begin
 if  decls=5 then
 begin
   if LocalizationCode=2  then  ContractLabelPtr^.Caption:='Passe général'
                          else  ContractLabelPtr^.Caption:='Pass out';
   ContractLabelPtr^.Visible:=True;
   DeclarerLabelPtr^.Visible:=False;
   ContractPanelPtr^.Visible:=False;
   ContractImage1Ptr^.Visible:=False;
   ContractImage2Ptr^.Visible:=False;
   goto EXIT;
 end;

 for i:=0 to 4  do
   for j:=1 to 7  do
     if  copy(String(cntrct),1,2)=copy(BidChar[i,j],1,2)  then
     begin
       BidImageListPtr^.GetBitmap(5*(j-1)+i,ContractImage1Ptr^.Picture.Bitmap);
     end;

 if LocalizationCode=2  then
 begin
   ContractLabelPtr^.Caption:='Contrat:';
   DeclarerLabelPtr^.Caption:='Déclarant: '+SymSidechr[SymbolNo,decls];
 end else
 begin
   ContractLabelPtr^.Caption:='Contract:';
   DeclarerLabelPtr^.Caption:='Declarer: '+SymSidechr[SymbolNo,decls];
 end;

 ContractLabelPtr^.Visible:=True;
 DeclarerLabelPtr^.Visible:=True;
 ContractPanelPtr^.Visible:=True;
 ContractImage1Ptr^.Visible:=True;

 if copy(String(cntrct),3,2)=copy(XChar,1,2) then
 begin
  BidImageListPtr^.GetBitmap(36,ContractImage2Ptr^.Picture.Bitmap);
  ContractImage2Ptr^.Visible:=True;
 end else
 if copy(String(cntrct),3,2)=copy(XXChar,1,2) then
 begin
  BidImageListPtr^.GetBitmap(37,ContractImage2Ptr^.Picture.Bitmap);
  ContractImage2Ptr^.Visible:=True;
 end else
 begin
  ContractImage2Ptr^.Visible:=False;
 end;

 EXIT:
end;

{ ***** Clear Hand Information Box ***** }

procedure ClearHandInfo;
var
i:     integer;

begin
 for  i := 1 to 96 do
   begin
     FormInfo.Grid1.Cells[0,i]:='';
     FormInfo.Grid1.Cells[1,i]:='';
     FormInfo.Grid1.Cells[2,i]:='';
     FormInfo.Grid1.Cells[3,i]:='';
     FormInfo.Grid1.Cells[4,i]:='';
     FormInfo.Grid1.Cells[5,i]:='';
     FormInfo.Grid1.Cells[6,i]:='';
     FormInfo.Grid1.Cells[7,i]:='';
     FormInfo.Grid1.Cells[8,i]:='';
     FormInfo.Grid1.Cells[9,i]:='';
     FormInfo.Grid1.Cells[10,i]:='';

     FormInfo.Grid1.TopRow:=1;
   end;
   FormInfo.Memo1.Lines.Clear;
end;

{ ***** Update Hand Information Box ***** }

procedure UpdateHandInfo;
var
  a,b,c,d:     string;
  mes1,mes2:   string;
  k, n, pos:   integer;
begin
 FormInfo.Grid1.Cells[0,nbid]:=SymSide[SymbolNo,cside];

 a:=String(bid);
 for k:=0 to 4 do
   if copy(a,2,2)=SymSuit[0,k]  then
   begin
     a:=copy(a,1,1)+SymSuit[SymbolNo,k];
     Break;
   end;

 if AUTOSET_[cside]=1
   then  FormInfo.Grid1.Cells[1,nbid]:=copy(a+'   ',1,3)+'*'  else
 if (CURLEN_=0) or (AUTOSETONCE_[cside]=1) or (AUTOSETONCE_[cside xor 1]=1)
   then  FormInfo.Grid1.Cells[1,nbid]:=copy(a+'   ',1,3)+'.'
   else  FormInfo.Grid1.Cells[1,nbid]:=a;

 if alt=0
 then  a:=' '
 else begin
        pos:= ( dpos[person1, dealer] + nbid - 1 )  mod  4;
        k:=Length(altmes[0,pos]);
        while (k>0) and (altmes[0,pos,k]=' ')  do  k:=k-1;
        mes1:=copy(a+':  ',1,5)+copy(altmes[0,pos],1,k)+' '+altmes[1,pos];
        FormInfo.Memo1.Lines.Add(mes1);
        k:=Length(altmes[2,pos]);
        while (k>0) and (altmes[2,pos,k]=' ')  do  k:=k-1;
        mes2:='     '+copy(altmes[2,pos],1,k)+' '+altmes[3,pos];
        k:=Length(mes2);
        while (k>0) and (mes2[k]=' ')  do  k:=k-1;
        if k>0  then  FormInfo.Memo1.Lines.Add(mes2);

        a:='!';
      end;

 k:=cside div 2;
 if (CURLEN_=0)  and (ST2_[k]<>1)
   then  b:='  '  else
 if (CURLEN_=0)  and (ST2_[k]=1)
   then  b:='F '  else
 if (CURLEN_<>0) and (ST_=1)
   then  b:='F '  else
 if (CURLEN_<>0) and (ST_=2)
   then  b:='FG'
   else  b:='  ';

 FormInfo.Grid1.Cells[2,nbid]:=a+b;           {A/F}


 if BHCPMN_[cside]=0                {HCP}
    then  a:='  '
    else  begin
            a:=IntToStr(BHCPMN_[cside]);
            if Length(a)=1  then  a:=' '+a;
          end;
 if BHCPMX_[cside]>=31
    then  b:='  '
    else  begin
            b:=IntToStr(BHCPMX_[cside]);
            if Length(b)=1  then  b:=' '+b;
          end;

 if PHCPMN_[cside]=BHCPMN_[cside]        {Not normal ?}
    then  c:='    '
    else  begin
            c:=IntToStr(PHCPMN_[cside]);
            if Length(c)=1  then  c:=' '+c;
            c:='('+c+')';
          end;

 FormInfo.Grid1.Cells[3,nbid]:=c+a+'-'+b;


 if BDPMN_[cside]=0                {DP}
    then  a:=' '
    else  a:=IntToStr(BDPMN_[cside]);
 if BDPMX_[cside]>=7
    then  b:=' '
    else  b:=IntToStr(BDPMX_[cside]);
 FormInfo.Grid1.Cells[4,nbid]:=a+'-'+b;


 if BTPMN_[cside]=0                {TP}
    then  a:='  '
    else  begin
            a:=IntToStr(BTPMN_[cside]);
            if Length(a)=1  then  a:=' '+a;
          end;
 if BTPMX_[cside]>=31
    then  b:='  '
    else  begin
            b:=IntToStr(BTPMX_[cside]);
            if Length(b)=1  then  b:=' '+b;
          end;
 if PTPMN_[cside]=BTPMN_[cside]        {Not normal ?}
    then  c:='    '
    else  begin
            c:=IntToStr(PTPMN_[cside]);
            if Length(c)=1  then  c:=' '+c;
            c:='('+c+')';
          end;

 FormInfo.Grid1.Cells[5,nbid]:=c+a+'-'+b;


 if BSUITMN_[0,cside]=0                {Club}
    then  a:=' '
    else  a:=IntToStr(BSUITMN_[0,cside]);
 if BSUITMX_[0,cside]>=13
    then  b:=' '
    else  b:=IntToStr(BSUITMX_[0,cside]);

 if (PSUITMN_[0,cside]=BSUITMN_[0,cside]) and  {Not normal}
    (PSUITMX_[0,cside]=BSUITMX_[0,cside]) then
 begin
   FormInfo.Grid1.Cells[6,nbid]:=a+'-'+b;
 end else
 begin
   if PSUITMN_[0,cside]=0
      then  c:=' '
      else  c:=IntToStr(PSUITMN_[0,cside]);
   if PSUITMX_[0,cside]>=13
      then  d:=' '
      else  d:=IntToStr(PSUITMX_[0,cside]);
   FormInfo.Grid1.Cells[6,nbid]:=a+'-'+b+'('+c+'-'+d+')';
 end;


 if BSUITMN_[1,cside]=0                {Diamond}
    then  a:=' '
    else  a:=IntToStr(BSUITMN_[1,cside]);
 if BSUITMX_[1,cside]>=13
    then  b:=' '
    else  b:=IntToStr(BSUITMX_[1,cside]);

 if (PSUITMN_[1,cside]=BSUITMN_[1,cside]) and  {Not normal}
    (PSUITMX_[1,cside]=BSUITMX_[1,cside]) then
 begin
   FormInfo.Grid1.Cells[7,nbid]:=a+'-'+b;
 end else
 begin
   if PSUITMN_[1,cside]=0
      then  c:=' '
      else  c:=IntToStr(PSUITMN_[1,cside]);
   if PSUITMX_[1,cside]>=13
      then  d:=' '
      else  d:=IntToStr(PSUITMX_[1,cside]);
   FormInfo.Grid1.Cells[7,nbid]:=a+'-'+b+'('+c+'-'+d+')';
 end;


 if BSUITMN_[2,cside]=0                {Heart}
    then  a:=' '
    else  a:=IntToStr(BSUITMN_[2,cside]);
 if BSUITMX_[2,cside]>=13
    then  b:=' '
    else  b:=IntToStr(BSUITMX_[2,cside]);

 if (PSUITMN_[2,cside]=BSUITMN_[2,cside]) and  {Not normal}
    (PSUITMX_[2,cside]=BSUITMX_[2,cside]) then
 begin
   FormInfo.Grid1.Cells[8,nbid]:=a+'-'+b;
 end else
 begin
   if PSUITMN_[2,cside]=0
      then  c:=' '
      else  c:=IntToStr(PSUITMN_[2,cside]);
   if PSUITMX_[2,cside]>=13
      then  d:=' '
      else  d:=IntToStr(PSUITMX_[2,cside]);
   FormInfo.Grid1.Cells[8,nbid]:=a+'-'+b+'('+c+'-'+d+')';
 end;


 if BSUITMN_[3,cside]=0                {Spade}
    then  a:=' '
    else  a:=IntToStr(BSUITMN_[3,cside]);
 if BSUITMX_[3,cside]>=13
    then  b:=' '
    else  b:=IntToStr(BSUITMX_[3,cside]);

 if (PSUITMN_[3,cside]=BSUITMN_[3,cside]) and  {Not normal}
    (PSUITMX_[3,cside]=BSUITMX_[3,cside]) then
 begin
   FormInfo.Grid1.Cells[9,nbid]:=a+'-'+b;
 end else
 begin
   if PSUITMN_[3,cside]=0
      then  c:=' '
      else  c:=IntToStr(PSUITMN_[3,cside]);
   if PSUITMX_[3,cside]>=13
      then  d:=' '
      else  d:=IntToStr(PSUITMX_[3,cside]);
   FormInfo.Grid1.Cells[9,nbid]:=a+'-'+b+'('+c+'-'+d+')';
 end;


 if BNACE_[cside]<>$FF  then            {Ace}
 begin
   a:=IntToStr(BNACE_[cside])
 end else
 if NKEYCRD1_[cside]<>$FF  then
 begin
   a:=IntToStr(NKEYCRD1_[cside]);
   b:=IntToStr(NKEYCRD2_[cside]);
   a:=a+','+b;
 end else
 begin
   a:=' ';
 end;

 FormInfo.Grid1.Cells[10,nbid]:=a;

 n:=FormInfo.Grid1.Height div (FormInfo.Grid1.DefaultRowHeight+1) - 1;
 if nbid>n  then
    FormInfo.Grid1.TopRow:=nbid-n+1;

end;

{ ***** Clear Hand ***** }

procedure  ClearHand;

var
 j, isuit: integer;

begin
  DummyShapePtr^.Visible:=False;  { Hide dummy mark }
  DummyLabelPtr^.Visible:=False;

  for isuit:=0 to 3 do
    for j:=0 to 12 do
      CardPtr[isuit,j]^.Visible:=False;

  if (st<=1) and (pmode=4) and (CardDisplayType=1) then
    for j:=0 to 3 do CardPanelPtr[j]^.Visible:=False;

  for isuit:=0 to 3 do  for j:=0 to 3 do  handold[j,isuit]:='';
end;

{ ***** Display Hand *****

     dmode=0  Normal.
          =1  Display full hand.
}

procedure  DisplayHand;

var
 id:     integer;     {Side No.}
 jd:     integer;     {Position No.}
 cdtype: integer;     {Card Type: 0=Show card face, 1=Show card back }

label  HANDBID1, HANDPLAY, HIDDEN, HANDPLAY1, HANDC, EXIT;

procedure  handset;

label  FIND, NEXT, LINE4, FIND2, NEXT2, CHAR1, CFIND2, CNEXT2, EXIT1, EXIT;

var
 i, j, k, it, dcx, dcy, d1, d2, split,
 ncard, posx, posy, dir, trump, ch, cw,
 dist, MaxSuitLen:	integer;

 CardSeq:     array[0..3] of integer;

begin

 if (st=2) and (jd=dpos[person1, dummy]) and (cdtype=0)  then  {Show dummy mark }
 begin
   DummyShapePtr^.Visible:=True;
   DummyLabelPtr^.Visible:=True;
   DummyShapePtr^.Top :=DummySideTop[jd];
   DummyShapePtr^.Left:=DummySideLeft[jd];
   DummyLabelPtr^.Top :=DummySideTop[jd]+1;
   DummyLabelPtr^.Left:=DummySideLeft[jd]+4;
 end;

 if (OneHandPlay=0) and
    (hand[id,0]=handold[id,0])  and
    (hand[id,1]=handold[id,1])  and
    (hand[id,2]=handold[id,2])  and
    (hand[id,3]=handold[id,3])  then  goto EXIT;

 if (cdtype=0) and (CardDisplayType=1) then  goto  CHAR1;

 if (cdtype=1) and (CardDisplayType=1) then
 begin
   CardPanelPtr[jd]^.Visible:=False;
   CardCursorPtr^.Visible:=False;
 end;

 if (cdtype=0) and (OppHandLayout=0) and
   ((jd=1) or (jd=3)) and (ScreenSize>=1)  then  goto LINE4;

 ncard:=0;
 for i:=0 to 3  do
   for j:=1 to length(hand[id,i])  do
     if (hand[id,i,j]<>' ') and
        (hand[id,i,j]<>'-') and
        (hand[id,i,j]<>'0') then ncard:=ncard+1;

 if ScreenSize=3 then
 begin
   d1:=3;
   d2:=5;
   ch:=145;
   cw:=95;
   dist:=14;
   if cdtype=0  then
   begin
     dcx:=39;
     dcy:=34;
     split:=32;
   end else
   begin
     dcx:=47;
     dcy:=42;
     split:=0;
   end;
 end else
 if ScreenSize=2 then
 begin
   d1:=3;
   d2:=3;
   ch:=103;
   cw:=71;
   dist:=10;
   if cdtype=0  then
   begin
     dcx:=30;
     dcy:=25;
     split:=20;
   end else
   begin
     dcx:=35;
     dcy:=30;
     split:=0;
   end;
 end else
 if ScreenSize=1 then
 begin
   d1:=3;
   d2:=3;
   ch:=85;
   cw:=59;
   dist:=7;
   if cdtype=0  then
   begin
     dcx:=26;
     dcy:=19;
     split:=16;
   end else
   begin
     dcx:=30;
     dcy:=23;
     split:=0;
   end;
 end else
 begin
   d1:=2;
   d2:=2;
   ch:=85;
   cw:=59;
   dist:=4;
   if cdtype=0  then
   begin
     dcx:=16;
     dcy:=12;
     split:=8;
   end else
   begin
     dcx:=18;
     dcy:=14;
     split:=0;
   end;
 end;

 dir  := jd mod 2;

 if jd=0  then  begin posx:=d1+ch+d2;
                      posy:=d1+ch+d2+cw+12*dcy+3*split+d2; end else
 if jd=1  then  begin posx:=d1;
                      posy:=d1+ch+d2; end else
 if jd=2  then  begin posx:=d1+ch+d2;
                      posy:=d1; end else
                begin posx:=d1+ch+d2+cw+12*dcx+3*split+d2;
                      posy:=d1+ch+d2; end;

 if (st=2) and (dir=0) then  begin  posx:=posx+((13-ncard)*dcx-(13-ncard)*ncard) div 2; end;
 if (st=2) and (dir=1) then  begin  posy:=posy+((13-ncard)*dcy-(13-ncard)*ncard) div 2; end;

 CardSeq[0]:=3;
 CardSeq[1]:=2;
 CardSeq[2]:=0;
 CardSeq[3]:=1;
 if (st=2) and (cdtype=0)  then
 begin
   if copy(cntrct,2,1)='C'  then  trump:=0  else
   if copy(cntrct,2,1)='D'  then  trump:=1  else
   if copy(cntrct,2,1)='H'  then  trump:=2  else
   if copy(cntrct,2,1)='S'  then  trump:=3  else
   if copy(cntrct,2,1)='N'  then  trump:=3; {if Notrump, treat spade as trump}

   if ((id=dummy) and ((jd=2) or (jd=3)))  or
      ((id=decls) and ((jd=0) or (jd=1)))  then  {Draw trump suit first}
   begin
     while CardSeq[0]<>trump do   {Rotate}
     begin
       j         :=CardSeq[0];
       CardSeq[0]:=CardSeq[1];
       CardSeq[1]:=CardSeq[2];
       CardSeq[2]:=CardSeq[3];
       CardSeq[3]:=j;
     end;
   end else                                      {Draw trump suit last}
   begin
     while CardSeq[3]<>trump do   {Rotate}
     begin
       j         :=CardSeq[0];
       CardSeq[0]:=CardSeq[1];
       CardSeq[1]:=CardSeq[2];
       CardSeq[2]:=CardSeq[3];
       CardSeq[3]:=j;
     end;
   end;
 end;

 for it:=1 to 13  do  SelectPosSuit[it,jd]:=4;
 it:=0;

 for  k := 0 to 3  do
 begin
   i :=1;
   while (i<=14) and (hand[id,CardSeq[k],i]<>' ') do
   begin
     j:=4;
     if hand[id,CardSeq[k],i]='1' then  goto FIND;
     for j:=0 to 12 do
       if char(hand[id,CardSeq[k],i])=RankChar[j]  then  goto FIND;

     goto NEXT; { '0' (10) or '-' (Void mark)}

     FIND:
     CardPtr[CardSeq[k],j]^.Left:=posx;
     CardPtr[CardSeq[k],j]^.Top:=posy;

     if cdtype=0  then
     begin
       CardPtr[CardSeq[k],j]^.Visible:=False; {Need this setting before GetBitmap}
       CardPtr[CardSeq[k],j]^.Picture.Bitmap.PixelFormat:=pf8bit;
                                            {Need this setting after 256 color card back was set}
       CardImageListVPtr^.GetBitmap(13*CardSeq[k]+j, CardPtr[CardSeq[k],j]^.Picture.Bitmap);

       CardPtr[CardSeq[k],j]^.Visible:=True;
       CardPtr[CardSeq[k],j]^.BringToFront;
     end else
     begin
       if ShowCardBack=1  then
       begin
         CardPtr[CardSeq[k],j]^.Visible:=False; {Need this setting before GetBitmap}
         CardPtr[CardSeq[k],j]^.Picture.Bitmap:=CardBackBmp[((dealno-1) mod 4),dir];
         CardPtr[CardSeq[k],j]^.Visible:=True;
         CardPtr[CardSeq[k],j]^.BringToFront;
       end else
       begin
         CardPtr[CardSeq[k],j]^.Visible:=False;
       end;
     end;

     if cdtype=0  then  {** Update Card Select Mark Position for key-board operation **}
     begin
       it:=it+1;
       SelectPosSuit[it,jd]:=CardSeq[k];
       SelectPosCard[it,jd]:=CardChar[CardSeq[k],j];

       if jd=0 then begin SelectPosX[it,jd]:=posx+dist-6*CardSelectMark;
                          SelectPosY[it,jd]:=posy-10+2*CardSelectMark; end;
       if jd=1 then begin SelectPosX[it,jd]:=posx+ch+1;
                          SelectPosY[it,jd]:=posy+dist; end;
       if jd=2 then begin SelectPosX[it,jd]:=posx+dist-6*CardSelectMark;
                          SelectPosY[it,jd]:=posy+ch+1; end;
       if jd=3 then begin SelectPosX[it,jd]:=posx-10;
                          SelectPosY[it,jd]:=posy+dist; end;
     end;

     if st=2  then
     begin
       if dir=0  then  posx:=posx+dcx+(13-ncard)
                 else  posy:=posy+dcy+(13-ncard);
     end else
     begin
       if dir=0  then  posx:=posx+dcx
                 else  posy:=posy+dcy;
     end;

     NEXT:
     i:=i+1;
   end;
   if dir=0  then  posx:=posx+split
             else  posy:=posy+split;
 end;
 goto EXIT1;

{*******  Dummy is shown as four lines of each suit  ************************}

 LINE4:
 {** Search maximum suit length **}

 MaxSuitLen:=0;
 it:=0; {Each suit length}

 for  k := 0 to 3  do
 begin
   i :=1;
   while (i<=14) and (hand[id,k,i]<>' ') do
   begin
     if hand[id,k,i]='1' then  it:=it+1;
     for j:=0 to 12 do
       if Char(hand[id,k,i])=RankChar[j]  then  it:=it+1;
     i:=i+1;
   end;
   if it>MaxSuitLen  then MaxSuitLen:=it;
   it:=0;
 end;

 if ScreenSize=3 then
 begin
   if jd=3  then  d1:=649
            else  d1:=3;
   if MaxSuitLen>6  then  dcx:=231 div MaxSuitLen
                    else  dcx:=38;
   d2:=160;
   split:=147;
   dist:=1;
 end else
 if ScreenSize=2 then
 begin
   if jd=3  then  d1:=493
            else  d1:=3;
   if MaxSuitLen>4  then  dcx:=156 div MaxSuitLen
                    else  dcx:=31;
   d2:=117;
   split:=104;
   dist:=1;
 end else   {ScreenSize=1}
 begin
   if jd=3  then  d1:=422
            else  d1:=3;
   if MaxSuitLen>4  then  dcx:=130 div MaxSuitLen
                    else  dcx:=26;
   d2:=99;
   split:=78;
   dist:=1;
 end;

 CardSeq[0]:=3;
 CardSeq[1]:=2;
 CardSeq[2]:=0;
 CardSeq[3]:=1;

 if st<>2  then  trump:=3  else
 begin
   if copy(cntrct,2,1)='C'  then  trump:=0  else
   if copy(cntrct,2,1)='D'  then  trump:=1  else
   if copy(cntrct,2,1)='H'  then  trump:=2  else
   if copy(cntrct,2,1)='S'  then  trump:=3  else
   if copy(cntrct,2,1)='N'  then  trump:=3; {if Notrump, treat spade as trump}
 end;
            {Draw trump suit at the left side from the declarer's view}
 if (jd=3) then
 begin
   while CardSeq[0]<>trump do   {Rotate}
   begin
     j         :=CardSeq[0];
     CardSeq[0]:=CardSeq[1];
     CardSeq[1]:=CardSeq[2];
     CardSeq[2]:=CardSeq[3];
     CardSeq[3]:=j;
   end;
 end else
 begin
   while CardSeq[3]<>trump do   {Rotate}
   begin
     j         :=CardSeq[0];
     CardSeq[0]:=CardSeq[1];
     CardSeq[1]:=CardSeq[2];
     CardSeq[2]:=CardSeq[3];
     CardSeq[3]:=j;
   end;
 end;

 for it:=1 to 13  do  SelectPosSuit[it,jd]:=4;
 it:=0;

 dir:=0;
 posx:=d1;
 posy:=d2;
 for  k := 0 to 3  do
 begin
   i :=1;
   while (i<=14) and (hand[id,CardSeq[k],i]<>' ') do
   begin
     j:=4;
     if hand[id,CardSeq[k],i]='1' then  goto FIND2;
     for j:=0 to 12 do
       if Char(hand[id,CardSeq[k],i])=RankChar[j]  then  goto FIND2;

     goto NEXT2; { '0' (10) or '-' (Void mark)}

     FIND2:
     CardPtr[CardSeq[k],j]^.Left:=posx;
     CardPtr[CardSeq[k],j]^.Top:=posy;

     CardPtr[CardSeq[k],j]^.Visible:=False; {Need this setting before GetBitmap}
     CardPtr[CardSeq[k],j]^.Picture.Bitmap.PixelFormat:=pf8bit;
                                            {Need this setting after 256 color card back was set}
     CardImageListVPtr^.GetBitmap(13*CardSeq[k]+j, CardPtr[CardSeq[k],j]^.Picture.Bitmap);
     CardPtr[CardSeq[k],j]^.Visible:=True;
     CardPtr[CardSeq[k],j]^.BringToFront;

     {** Update Card Select Mark Position for key-board operation **}
     it:=it+1;
     SelectPosSuit[it,jd]:=CardSeq[k];
     SelectPosCard[it,jd]:=CardChar[CardSeq[k],j];
     SelectPosX[it,jd]:=posx+dist;
     SelectPosY[it,jd]:=posy+1;
     posx:=posx+dcx;

     NEXT2:
     i:=i+1;
   end;
   posx:=d1;
   posy:=posy+split;
 end;
 goto EXIT1;

{*******  Hand is shown by characters  ***************************************}

 CHAR1:

 {** Search maximum suit length **}

 CardPanelPtr[jd]^.Visible:=True;
 MaxSuitLen:=0;
 it:=0; {Each suit length}

 for  k := 0 to 3  do
 begin
   i :=1;
   while (i<=14) and (hand[id,k,i]<>' ') do
   begin
     if hand[id,k,i]='1' then  it:=it+1;
     for j:=0 to 12 do
       if Char(hand[id,k,i])=RankChar[j]  then  it:=it+1;
     i:=i+1;
   end;
   if it>MaxSuitLen  then MaxSuitLen:=it;
   it:=0;
 end;

 if ScreenSize=3  then
 begin
   if MaxSuitLen>=13  then
   begin
     d1:=CardPanelPtr[jd]^.Left+33;
     d2:=CardPanelPtr[jd]^.Top+14;
     dcx:=23;
     split:=38;
   end else
   if MaxSuitLen=12  then
   begin
     d1:=CardPanelPtr[jd]^.Left+33;
     d2:=CardPanelPtr[jd]^.Top+14;
     dcx:=25;
     split:=38;
   end else
   begin
     d1:=CardPanelPtr[jd]^.Left+33;
     d2:=CardPanelPtr[jd]^.Top+14;
     dcx:=27;
     split:=38;
   end;
 end else

 if ScreenSize=2  then
 begin
   if MaxSuitLen>=13  then
   begin
     d1:=CardPanelPtr[jd]^.Left+19;
     d2:=CardPanelPtr[jd]^.Top+11;
     dcx:=17;
     split:=31;
   end else
   if MaxSuitLen=12  then
   begin
     d1:=CardPanelPtr[jd]^.Left+22;
     d2:=CardPanelPtr[jd]^.Top+11;
     dcx:=18;
     split:=31;
   end else
   if MaxSuitLen=11  then
   begin
     d1:=CardPanelPtr[jd]^.Left+23;
     d2:=CardPanelPtr[jd]^.Top+11;
     dcx:=19;
     split:=31;
   end else
   if MaxSuitLen=10  then
   begin
     d1:=CardPanelPtr[jd]^.Left+25;
     d2:=CardPanelPtr[jd]^.Top+11;
     dcx:=21;
     split:=31;
   end else
   begin
     d1:=CardPanelPtr[jd]^.Left+25;
     d2:=CardPanelPtr[jd]^.Top+11;
     dcx:=23;
     split:=31;
   end;
 end else

 if ScreenSize=1  then
 begin
   if MaxSuitLen>=13  then
   begin
     d1:=CardPanelPtr[jd]^.Left+17;
     d2:=CardPanelPtr[jd]^.Top+10;
     dcx:=14;
     split:=27;
   end else
   if MaxSuitLen=12  then
   begin
     d1:=CardPanelPtr[jd]^.Left+20;
     d2:=CardPanelPtr[jd]^.Top+10;
     dcx:=15;
     split:=27;
   end else
   if MaxSuitLen=11  then
   begin
     d1:=CardPanelPtr[jd]^.Left+21;
     d2:=CardPanelPtr[jd]^.Top+10;
     dcx:=16;
     split:=27;
   end else
   if MaxSuitLen=10  then
   begin
     d1:=CardPanelPtr[jd]^.Left+22;
     d2:=CardPanelPtr[jd]^.Top+10;
     dcx:=18;
     split:=27;
   end else
   begin
     d1:=CardPanelPtr[jd]^.Left+22;
     d2:=CardPanelPtr[jd]^.Top+10;
     dcx:=20;
     split:=27;
   end;
 end else    {ScreenSize=0}

 begin
   if MaxSuitLen>=13  then
   begin
     d1:=CardPanelPtr[jd]^.Left+13;
     d2:=CardPanelPtr[jd]^.Top+9;
     dcx:=11;
     split:=24;
   end else
   if MaxSuitLen=12  then
   begin
     d1:=CardPanelPtr[jd]^.Left+13;
     d2:=CardPanelPtr[jd]^.Top+9;
     dcx:=12;
     split:=24;
   end else
   if MaxSuitLen=11  then
   begin
     d1:=CardPanelPtr[jd]^.Left+15;
     d2:=CardPanelPtr[jd]^.Top+9;
     dcx:=13;
     split:=24;
   end else
   if MaxSuitLen=10  then
   begin
     d1:=CardPanelPtr[jd]^.Left+17;
     d2:=CardPanelPtr[jd]^.Top+9;
     dcx:=14;
     split:=24;
   end else
   begin
     d1:=CardPanelPtr[jd]^.Left+17;
     d2:=CardPanelPtr[jd]^.Top+9;
     dcx:=16;
     split:=24;
   end;
 end;

 for it:=1 to 13  do  SelectPosSuit[it,jd]:=4;
 it:=0;

 posx:=d1;
 posy:=d2;
 for  k := 3 downto 0  do
 begin
   i :=1;
   while (i<=14) and (hand[id,k,i]<>' ') do
   begin
     j:=4;
     if hand[id,k,i]='1' then  goto CFIND2;
     for j:=0 to 12 do
       if Char(hand[id,k,i])=RankChar[j]  then  goto CFIND2;

     goto CNEXT2; { '0' (10) or '-' (Void mark)}

     CFIND2:
     CardPtr[k,j]^.Left:=posx;
     CardPtr[k,j]^.Top:=posy;

     CardPtr[k,j]^.Visible:=False;          {Need this setting before GetBitmap}
     CardPtr[k,j]^.Picture.Bitmap.PixelFormat:=pf8bit;
                                            {Need this setting after 256 color card back was set}
     CardImageListVPtr^.GetBitmap(13*k+j, CardPtr[k,j]^.Picture.Bitmap);
     CardPtr[k,j]^.Visible:=True;
     CardPtr[k,j]^.BringToFront;

     {** Update Card Select Mark Position for key-board operation **}
     it:=it+1;
     SelectPosSuit[it,jd]:=k;
     SelectPosCard[it,jd]:=CardChar[k,j];
     SelectPosX[it,jd]:=posx;
     if ScreenSize=0  then  SelectPosY[it,jd]:=posy+17  else
     if ScreenSize=1  then  SelectPosY[it,jd]:=posy+19  else
     if ScreenSize=2  then  SelectPosY[it,jd]:=posy+22
                      else  SelectPosY[it,jd]:=posy+26;
     posx:=posx+dcx;

     CNEXT2:
     i:=i+1;
   end;
   posx:=d1;
   posy:=posy+split;
 end;


 EXIT1:
 handold[id,0]:=hand[id,0];
 handold[id,1]:=hand[id,1];
 handold[id,2]:=hand[id,2];
 handold[id,3]:=hand[id,3];

 EXIT:
end;

begin { DisplayHand }

 if HideAllHands=1  then  goto EXIT;

 if retract<>0   then  goto EXIT;
 if  st = 2      then  goto HANDPLAY;

 { *** Bidding *** }

 DummyShapePtr^.Visible:=False;  { Hide dummy mark }
 DummyLabelPtr^.Visible:=False;

 if  dmode = 1  then  goto HANDBID1;
 if  pmode = 4  then  goto EXIT;

 for id := 0 to 3 do
 begin
   if (player[id]=1) or ((pmode<>3) and (id=person1))  then
   begin
     if OneHandPlay=0  then  cdtype:=0  { Card Face }
                       else  cdtype:=1;
     jd := dpos[person1, id];
     handset;
   end else
   begin
     if OneHandPlay=0  then  cdtype:=1  { Card Back }
                       else  cdtype:=0;
     jd := dpos[person1, id];
     handset;
   end;
 end;
 goto EXIT;

 HANDBID1:
 cdtype:=0;
 for id := 0 to 3 do  begin  jd := dpos[person1, id]; handset;  end;
 goto EXIT;

 { *** Play *** }

 HANDPLAY:
 if dmode = 1  then  goto HANDPLAY1;
 if OneHandPlay=0  then  cdtype:=0  { Card Face }
                   else  cdtype:=1;
 for id := 0 to 3 do
 begin
   if (player[id]=1) or ((pmode<>3) and (id=person1))  then
   begin
     jd := dpos[person1, id];
     handset;
   end;
 end;

 if  (trkno=0) or ((trkno=1) and (turn=1))    then
 begin
   for id := 0 to 3 do
   begin
     if not((player[id]=1) or ((pmode<>3) and (id=person1)))  then
     begin
       jd := dpos[person1, id];
       cdtype:=1;
       if (OneHandPlay<>0) and (person1=dummy) then  cdtype:=0;
       {** Show dummy hand after opening lead **}

       if ((trkno=1) and (turn=1) and
           (pmode<>3) and (id=decls) and (person1=dummy)) or
          ((trkno=1) and (turn=1) and (id=dummy))  then
       begin
         cdtype:=0;
         handold[id,0]:='';
       end;
       handset;
     end;
   end;
   if OneHandPlay=0  then  goto EXIT
                     else  goto HIDDEN;
 end;

 if pmode<>3  then
 begin
  if person1<>dummy  then
  begin
   id := dummy;
   jd := dpos[person1, id];
   handset;
  end else
  begin
   id := decls;
   jd := dpos[person1, id];
   handset;
  end;
 end else   { pmode=3 }
 begin
  if ((OneHandPlay=0)  and (player[dummy]=0)) or
     ((OneHandPlay<>0) and (player[dummy]=1) or (person1=dummy))  then
  begin
   if OneHandPlay<>0 then cdtype:=0; { Card Face / Show dummy throughout the play }
   id := dummy;
   jd := dpos[person1, id];
   handset;
  end;
 end;


 {*** Display card-back of the hidden hand ***}
 HIDDEN:
 for id := 0 to 3 do
 begin
   if not((player[id]=1) or
          ((pmode<>3) and (id=person1)) or
          ((pmode<>3) and (id=decls) and (person1=dummy)) or
          ((pmode<>3) and (id=dummy)) or
          ((pmode= 3) and (id=dummy) and (player[id]=0)) ) then
   begin
     jd := dpos[person1, id];
     if OneHandPlay=0  then  cdtype:=1  { Card Back }
                       else  cdtype:=0;
     handset;
   end;
 end;
 
 goto EXIT;

 HANDPLAY1:
 cdtype:=0;
 for id := 0 to 3 do
 begin
   jd := dpos[person1, id];
   handset;
 end;
 goto EXIT;

 EXIT:
end;

procedure ShowHand;
var
i, j, dmodesave:  integer;
begin
 for  i := 0 to 3 do
   for  j := 0 to 3 do
     handold[i,j] := '-';

 dmodesave:= dmode;
 dmode    := 1;
 DisplayHand;
 dmode    := dmodesave;
end;

{ ***** Clear PlayCard ***** }

procedure  ClearPlay;

label  EXIT;
begin
 if  (retract<>0) and (trkno<retracttrk)  then  goto EXIT;

 if CardDisplayType=0  then
 begin
   PlayCardPtr[0]^.Visible:=False;
   PlayCardPtr[1]^.Visible:=False;
   PlayCardPtr[2]^.Visible:=False;
   PlayCardPtr[3]^.Visible:=False;
   PlayCardPtr[0]^.Update;
   PlayCardPtr[1]^.Update;
   PlayCardPtr[2]^.Update;
   PlayCardPtr[3]^.Update;
 end;

 if CardDisplayType=1  then   { BiddingPtr : Suit mark }
 begin
   PlayCardRankPtr[0]^.Visible:=False;
   PlayCardRankPtr[1]^.Visible:=False;
   PlayCardRankPtr[2]^.Visible:=False;
   PlayCardRankPtr[3]^.Visible:=False;
   PlayCardRankPtr[0]^.Update;
   PlayCardRankPtr[1]^.Update;
   PlayCardRankPtr[2]^.Update;
   PlayCardRankPtr[3]^.Update;
   BiddingPtr[0]^.Visible:=False;
   BiddingPtr[1]^.Visible:=False;
   BiddingPtr[2]^.Visible:=False;
   BiddingPtr[3]^.Visible:=False;
   BiddingPtr[0]^.Update;
   BiddingPtr[1]^.Update;
   BiddingPtr[2]^.Update;
   BiddingPtr[3]^.Update;
 end;

 CardSelectMarkPtr^.Visible:=False;
 CardSelectMarkPtr^.Update;

 EXIT:
end;


{ ***** Display PlayCard ***** }

procedure  DisplayPlay;

var
 i, j, pos:     integer;

label  AUTO2;

begin
 if  (retract<>0) and (trkno<retracttrk)  then goto AUTO2;

 pos := dpos[person1, cside];

 i:=0;
 j:=0;
 while (CardChar[i,j]<>String(pcard))  do
 begin
    j:=j+1;
    if j=14  then  begin  j:=0; i:=i+1; end;
 end;
 if j=13  then  j:=4;  {T->10}

 if CardDisplayType=0  then
 begin
   PlayCardPtr[pos]^.Visible:=False; {Need this setting before GetBitmap}

   CardImageListVPtr^.GetBitmap(13*i+j,PlayCardPtr[pos]^.Picture.Bitmap);

   PlayCardPtr[pos]^.Visible:=True;
   CardPtr[i,j]^.Visible :=False;
 end;

 if CardDisplayType=1  then   { BiddingPtr : Suit mark }
 begin
   PlayCardRankPtr[pos]^.Visible:=False; {Need this setting before GetBitmap}
   CardImageListVPtr^.GetBitmap(13*i+j,PlayCardRankPtr[pos]^.Picture.Bitmap);
   PlayCardRankPtr[pos]^.Visible:=True;
   CardPtr[i,j]^.Visible :=False;

   BiddingPtr[pos]^.Visible:=False; {Need this setting before GetBitmap}
   CardImageListVPtr^.GetBitmap(52+i,BiddingPtr[pos]^.Picture.Bitmap);
   BiddingPtr[pos]^.Visible:=True;
   PlayCardRankPtr[pos]^.BringToFront;
 end;

 AUTO2:
 playsavew[trkno-1, dpos[1,cside]] := String(pcard);
 if retract=0  then  SoundEffect(2);

 if turn=1  then
   if  copy(pcard,1,1)='C'  then  LeadSuitMark:=0  else
   if  copy(pcard,1,1)='D'  then  LeadSuitMark:=1  else
   if  copy(pcard,1,1)='H'  then  LeadSuitMark:=2  else
   if  copy(pcard,1,1)='S'  then  LeadSuitMark:=3;
end;


{ ***** Clear winning or losing trick *****}

procedure  ClearTrick;
var
 i:  integer;
begin

 if retract=0  then
 begin
   PlayPanelPtr^.Visible:=False;

   for i:=1 to 13 do
     CardTrickPtr[i]^.Visible:=False;
 end;

end;

{ ***** Display winning or losing trick save winning side *****}

procedure  DisplayTrick;
var
  s:  string;
  i, posx, posy, dir:  integer;

label  DT1, EXIT;
begin
 if retract<>0      then  goto EXIT;

 s:=IntToStr(nswin);
 TrickNsLabelPtr^.Caption:=s;
 s:=IntToStr(ewwin);
 TrickEwLabelPtr^.Caption:=s;
 PlayPanelPtr^.Visible:=True;

 if (MonotoneColor=1) or (OneHandPlay=2) or (OneHandPlay=3) then  goto DT1;

 if ScreenSize=3  then
 begin
   posx:=800+18+(trkno-1)*15;
   posy:=757;
 end else
 if ScreenSize=2  then
 begin
   posx:=600+18+(trkno-1)*14;
   posy:=543;
 end else
 if ScreenSize=1  then
 begin
   posx:=508+18+(trkno-1)*13;
   posy:=429;
 end else
 begin
   posx:=359+18+(trkno-1)*13;
   posy:=318;
 end;

 if ((wside > 1) and (person1 > 1)) or((wside < 2) and (person1 < 2))  then
 begin
   dir:=0;
 end else
 begin
   dir:=1;
   posy:=posy+20;
 end;

 CardTrickPtr[trkno]^.Left:=posx;
 CardTrickPtr[trkno]^.Top:=posy;
 CardTrickPtr[trkno]^.Picture.Bitmap:=CardBackBmp[((dealno-1) mod 4),dir];
 CardTrickPtr[trkno]^.Visible:=True;
 CardTrickPtr[trkno]^.BringToFront;

 DT1:
 for i:=0 to 3  do
   if  wside = i   then  playsavew[trkno-1,4] := ' '+schr[i];

 EXIT:
end;

{ ***** Initial Display winning or losing trick *****}

procedure  DisplayInitTrick;
label  EXIT;

begin
 TrickNsLabelPtr^.Caption:='0';
 TrickEwLabelPtr^.Caption:='0';
 PlayPanelPtr^.Visible:=True;

 if CardDisplayType=1  then
 begin
   BidPanelPtr[0]^.Visible:=True;
   BidPanelPtr[1]^.Visible:=True;
   BidPanelPtr[2]^.Visible:=True;
   BidPanelPtr[3]^.Visible:=True;
 end;

 EXIT:
end;

procedure DisplayNetCircle(a: string);
begin
 if a='Host'  then  NetPlayerTypePtr^.Picture:=HostImagePtr^.Picture
              else  NetPlayerTypePtr^.Picture:=GuestImagePtr^.Picture;
 NetPlayerTypePtr^.Visible:=True;
 NetCirclePtr[0]^.Visible:=True;
 NetCirclePtr[1]^.Visible:=True;
 NetCirclePtr[2]^.Visible:=True;
 NetCirclePtr[3]^.Visible:=True;
end;

procedure ClearNetCircle;
begin
 NetPlayerTypePtr^.Visible:=False;
 NetCirclePtr[0]^.Visible:=False;
 NetCirclePtr[1]^.Visible:=False;
 NetCirclePtr[2]^.Visible:=False;
 NetCirclePtr[3]^.Visible:=False;
end;

{***** Sound Effect *****

 SoundType  1=Bid
            2=Play
            3=Alert
            4=Illegal Bid/Play
            5=Confirm
            6=Error
            7=Good result
            8=Bad result
}
procedure SoundEffect(SoundType: integer);
begin
 if soundsw=1  then  PlaySoundEffect(SoundType);
end;

end.
