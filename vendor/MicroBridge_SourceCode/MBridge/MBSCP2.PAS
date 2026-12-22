unit MBscP2;

interface

uses
  Windows, SysUtils, Messages, Classes, Graphics, Controls,
  Forms, Dialogs, Grids, StdCtrls, Buttons, ExtCtrls,
  UnitscP2,
  MBglob, MButil;

procedure PrivateScore2(ShowFlag: integer);

implementation

{********************************************************************
 *                                                                  *
 *     If teammatch=1 or PBNmode=2                                  *
 *        Private Score for 2-team match.                           *
 *     If teamfilemode=1 or PBNmode=3                               *
 *        Private Score for 3-team match.  You vs. Team A           *
 *                                                                  *
 ********************************************************************}

procedure sclist(ii:integer; var totimpYou, totimpA: integer);
var
 n1:         string;
 signpts,
 totpts,
 jj, i:      integer;
 contractw:  char5;

label EXIT;

begin

 if  sby[ii]=4  then
 begin
   if ii<=ndeal  then
   begin
     n1:=IntToStr(BoardNo[ii]);
     if Length(n1)=1  then  n1:=' '+n1;
     FormScP2.ScoreGrid1.Cells[0,ii-1]:=SymVchr[SymbolNo,svul[ii]];
     FormScP2.ScoreGrid1.Cells[1,ii-1]:=n1;
   end else
   begin
     FormScP2.ScoreGrid1.Cells[0,ii-1]:='';
     FormScP2.ScoreGrid1.Cells[1,ii-1]:='';
   end;

   for i:=2 to 15  do  FormScP2.ScoreGrid1.Cells[i,ii-1]:='';
   goto EXIT;
 end;

{***** Your table (current score) *****}

 if  sby[ii]=5
 then  begin
   n1:=IntToStr(BoardNo[ii]);
   if Length(n1)=1  then  n1:=' '+n1;
   FormScP2.ScoreGrid1.Cells[0,ii-1]:=SymVchr[SymbolNo,svul[ii]];
   FormScP2.ScoreGrid1.Cells[1,ii-1]:=n1;
   ConvContractSTtoLocal(scnt[ii],contractw);
   if copy(contractw,5,1)=' '  then  contractw:=' '+copy(contractw,1,4);
   FormScP2.ScoreGrid1.Cells[3,ii-1]:=contractw;
   FormScP2.ScoreGrid1.Cells[4,ii-1]:=' ';
   FormScP2.ScoreGrid1.Cells[5,ii-1]:='  ';
   FormScP2.ScoreGrid1.Cells[6,ii-1]:='  ';
   FormScP2.ScoreGrid1.Cells[7,ii-1]:='    0';
 end else
 begin
   n1:=IntToStr(BoardNo[ii]);
   if Length(n1)=1  then  n1:=' '+n1;
   FormScP2.ScoreGrid1.Cells[0,ii-1]:=SymVchr[SymbolNo,svul[ii]];
   FormScP2.ScoreGrid1.Cells[1,ii-1]:=n1;
   ConvContractSTtoLocal(scnt[ii],contractw);
   if copy(contractw,5,1)=' '  then  contractw:=' '+copy(contractw,1,4);
   FormScP2.ScoreGrid1.Cells[3,ii-1]:=contractw;
   FormScP2.ScoreGrid1.Cells[4,ii-1]:=SymSide[SymbolNo,sby[ii]];

   if smd[ii]>0  then
   begin
     n1:=IntToStr(smd[ii]);
     if Length(n1)=1  then  n1:=' '+n1;
     FormScP2.ScoreGrid1.Cells[5,ii-1]:=n1;
     FormScP2.ScoreGrid1.Cells[6,ii-1]:='  ';
   end  else
   begin
     n1:=IntToStr(-smd[ii]);
     if Length(n1)=1  then  n1:=' '+n1;
     FormScP2.ScoreGrid1.Cells[5,ii-1]:='  ';
     FormScP2.ScoreGrid1.Cells[6,ii-1]:=n1;
   end;

   if (person1 div 2) = 0  then  begin
                                   n1:=IntToStr(spts[ii]);
                                   if Length(n1)=1  then  n1:='    '+n1 else
                                   if Length(n1)=2  then  n1:='   ' +n1 else
                                   if Length(n1)=3  then  n1:='  '  +n1 else
                                   if Length(n1)=4  then  n1:=' '   +n1;
                                 end
                           else  begin
                                   n1:=IntToStr(-spts[ii]);
                                   if Length(n1)=1  then  n1:='    '+n1 else
                                   if Length(n1)=2  then  n1:='   ' +n1 else
                                   if Length(n1)=3  then  n1:='  '  +n1 else
                                   if Length(n1)=4  then  n1:=' '   +n1;
                                 end;
   FormScP2.ScoreGrid1.Cells[7,ii-1]:=n1;
 end;

{***** Home table of Team A *****}

 if  sbyold[ii]=4  then
 begin
   FormScP2.ScoreGrid1.Cells[ 9,ii-1]:='     ';
   FormScP2.ScoreGrid1.Cells[10,ii-1]:=' ';
   FormScP2.ScoreGrid1.Cells[11,ii-1]:='  ';
   FormScP2.ScoreGrid1.Cells[12,ii-1]:='  ';
   FormScP2.ScoreGrid1.Cells[13,ii-1]:='     ';
 end else
 if  sbyold[ii]=5  then
 begin
   ConvContractSTtoLocal(scntold[ii],contractw);
   if copy(contractw,5,1)=' '  then  contractw:=' '+copy(contractw,1,4);
   FormScP2.ScoreGrid1.Cells[ 9,ii-1]:=contractw;
   FormScP2.ScoreGrid1.Cells[10,ii-1]:=' ';
   FormScP2.ScoreGrid1.Cells[11,ii-1]:='  ';
   FormScP2.ScoreGrid1.Cells[12,ii-1]:='  ';
   FormScP2.ScoreGrid1.Cells[13,ii-1]:='    0';
 end else
 begin
   ConvContractSTtoLocal(scntold[ii],contractw);
   if copy(contractw,5,1)=' '  then  contractw:=' '+copy(contractw,1,4);
   FormScP2.ScoreGrid1.Cells[ 9,ii-1]:=contractw;
   FormScP2.ScoreGrid1.Cells[10,ii-1]:=SymSide[SymbolNo,sbyold[ii]];

   if smdold[ii]>0  then
   begin
     n1:=IntToStr(smdold[ii]);
     if Length(n1)=1  then  n1:=' '+n1;
     FormScP2.ScoreGrid1.Cells[11,ii-1]:=n1;
     FormScP2.ScoreGrid1.Cells[12,ii-1]:='  ';
   end  else
   begin
     n1:=IntToStr(-smdold[ii]);
     if Length(n1)=1  then  n1:=' '+n1;
     FormScP2.ScoreGrid1.Cells[11,ii-1]:='  ';
     FormScP2.ScoreGrid1.Cells[12,ii-1]:=n1;
   end;

   if (person1 div 2) = 0  then  begin
                                   n1:=IntToStr(sptsold[ii]);
                                   if Length(n1)=1  then  n1:='    '+n1 else
                                   if Length(n1)=2  then  n1:='   ' +n1 else
                                   if Length(n1)=3  then  n1:='  '  +n1 else
                                   if Length(n1)=4  then  n1:=' '   +n1;
                                 end
                           else  begin
                                   n1:=IntToStr(-sptsold[ii]);
                                   if Length(n1)=1  then  n1:='    '+n1 else
                                   if Length(n1)=2  then  n1:='   ' +n1 else
                                   if Length(n1)=3  then  n1:='  '  +n1 else
                                   if Length(n1)=4  then  n1:=' '   +n1;
                                 end;
   FormScP2.ScoreGrid1.Cells[13,ii-1]:=n1;
 end;

{***** IMP score or Board-a-Match score*****}

 if  sbyold[ii]=4  then
 begin
   FormScP2.ScoreGrid1.Cells[15,ii-1]:='   ';
 end else
 begin
   if ((teammatch=1) or (PBNmode=2)) and (teammatchscore=1)  then
   begin {Board-a-Match 1,1/2,0}
     if (person1 div 2) = 0  then
     begin
       if spts[ii]>sptsold[ii]  then  begin
                                        n1:='1  ';
                                        totimpYou:=totimpYou+2;
                                      end else
       if spts[ii]<sptsold[ii]  then  begin
                                        n1:='0  ';
                                        totimpA  :=totimpA  +2;
                                      end else
                                      begin
                                        n1:='1/2';
                                        totimpYou:=totimpYou+1;
                                        totimpA  :=totimpA  +1;
                                      end;
     end else
     begin
       if spts[ii]<sptsold[ii]  then  begin
                                        n1:='1  ';
                                        totimpYou:=totimpYou+2;
                                      end else
       if spts[ii]>sptsold[ii]  then  begin
                                        n1:='0  ';
                                        totimpA  :=totimpA  +2;
                                      end else
                                      begin
                                        n1:='1/2';
                                        totimpYou:=totimpYou+1;
                                        totimpA  :=totimpA  +1;
                                      end;
     end;
   end else
   if ((teammatch=1) or (PBNmode=2)) and (teammatchscore=2)  then
   begin  {Board-a-Match 2,1,0}
     if (person1 div 2) = 0  then
     begin
       if spts[ii]>sptsold[ii]  then  begin
                                        n1:='2  ';
                                        totimpYou:=totimpYou+2;
                                      end else
       if spts[ii]<sptsold[ii]  then  begin
                                        n1:='0  ';
                                        totimpA  :=totimpA  +2;
                                      end else
                                      begin
                                        n1:='1  ';
                                        totimpYou:=totimpYou+1;
                                        totimpA  :=totimpA  +1;
                                      end;
     end else
     begin
       if spts[ii]<sptsold[ii]  then  begin
                                        n1:='2  ';
                                        totimpYou:=totimpYou+2;
                                      end else
       if spts[ii]>sptsold[ii]  then  begin
                                        n1:='0  ';
                                        totimpA  :=totimpA  +2;
                                      end else
                                      begin
                                        n1:='1  ';
                                        totimpYou:=totimpYou+1;
                                        totimpA  :=totimpA  +1;
                                      end;
     end;
   end else
   begin  {IMPs}
     getimp(spts[ii], sptsold[ii], signpts, totpts, jj);
     if (person1 div 2) = 0  then
     begin
       if  signpts=1  then  totimpYou := totimpYou + jj
                      else  totimpA   := totimpA   + jj;
       n1:=IntToStr(signpts*jj);
       if Length(n1)=1  then  n1:='  '+n1  else
       if Length(n1)=2  then  n1:=' ' +n1;
     end else
     begin
       if  signpts=1  then  totimpA   := totimpA   + jj
                      else  totimpYou := totimpYou + jj;
       n1:=IntToStr(-signpts*jj);
       if Length(n1)=1  then  n1:='  '+n1  else
       if Length(n1)=2  then  n1:=' ' +n1;
     end;
   end;

   FormScP2.ScoreGrid1.Cells[15,ii-1]:=n1;
 end;

 EXIT:
end; {sclist}


procedure PrivateScore2(ShowFlag: integer);

var
 n1, n2:  string;
 totimpYou, totimpA, ii:  integer;
 NullRect:  TGridRect;

begin
 if teammatch<>0  then  UpdateClosedRoomResults;

 totimpYou:=0;
 totimpA  :=0;
 for  ii := 1 to 32 do  sclist(ii, totimpYou, totimpA);

 if LocalizationCode=2  then {========== French ==============================}
 begin
   if (teammatch=1) and (reviewmode3=0)  then
   begin
     FormScP2.Caption          :='Score Personnel';
     if teammatchscore=0  then  FormScP2.ModeLabel.Caption:=modechar2[0]+'(IMPs)'
                          else  FormScP2.ModeLabel.Caption:=modechar2[0]+'(Match-Ela-donne)';
     FormScP2.LabelYou.Caption :='  Salle ouverte';
     FormScP2.LabelA.Caption   :='  Salle fermée (par ordinateurs)';
   end else
   if (teammatch=1) and (reviewmode3=1)  then
   begin
     FormScP2.Caption          :='Score Personnel';
     if teammatchscore=0  then  FormScP2.ModeLabel.Caption:=modechar2[8]+'(IMPs)'
                          else  FormScP2.ModeLabel.Caption:=modechar2[8]+'(Match-Ela-donne)';
     FormScP2.LabelYou.Caption :='  Salle ouverte';
     FormScP2.LabelA.Caption   :='  Salle fermée (Enregistrement)';
   end else
   if PBNmode=2  then
   begin
     FormScP2.Caption          :='Score Personnel';
     if teammatchscore=0  then  FormScP2.ModeLabel.Caption:=modechar2[0]+'(IMPs)'
                          else  FormScP2.ModeLabel.Caption:=modechar2[0]+'(Match-Ela-donne)';
     FormScP2.LabelYou.Caption :='  Salle ouverte';
     FormScP2.LabelA.Caption   :='  Salle fermée (Enregistrement)';
   end else
   if (teamfilemode=1) or (PBNmode=3)  then
   begin
     FormScP2.Caption          :='Score Personnel A';
     FormScP2.ModeLabel.Caption:=modechar2[1];
     FormScP2.LabelYou.Caption :='  Table de votre équipe';
     FormScP2.LabelA.Caption   :='   Table de l''équipe A';
   end;
 end else                    {========== English/Japanese ====================}
 begin
   if (teammatch=1) and (reviewmode3=0)  then
   begin
     FormScP2.Caption          :='Private Score';
     if teammatchscore=0  then  FormScP2.ModeLabel.Caption:=modechar2[0]+'(IMPs)'
                          else  FormScP2.ModeLabel.Caption:=modechar2[0]+'(Board-a-Match)';
     FormScP2.LabelYou.Caption :='  Open Room';
     FormScP2.LabelA.Caption   :='  Closed Room (All Computers)';
   end else
   if (teammatch=1) and (reviewmode3=1)  then
   begin
     FormScP2.Caption          :='Private Score';
     if teammatchscore=0  then  FormScP2.ModeLabel.Caption:=modechar2[8]+'(IMPs)'
                          else  FormScP2.ModeLabel.Caption:=modechar2[8]+'(Board-a-Match)';
     FormScP2.LabelYou.Caption :='  Open Room';
     FormScP2.LabelA.Caption   :='  Closed Room (Hand Records)';
   end else
   if PBNmode=2  then
   begin
     FormScP2.Caption          :='Private Score';
     if teammatchscore=0  then  FormScP2.ModeLabel.Caption:=modechar2[0]+'(IMPs)'
                          else  FormScP2.ModeLabel.Caption:=modechar2[0]+'(Board-a-Match)';
     FormScP2.LabelYou.Caption :='  Open Room';
     FormScP2.LabelA.Caption   :='  Closed Room (Hand Records)';
   end else
   if (teamfilemode=1) or (PBNmode=3)  then
   begin
     FormScP2.Caption          :='Private Score A';
     FormScP2.ModeLabel.Caption:=modechar2[1];
     FormScP2.LabelYou.Caption :='  Your home table';
     FormScP2.LabelA.Caption   :='  Home table of team A';
   end;
 end;

 if (person1 div 2) = 0 then
 begin
   FormScP2.SideLabel1.Caption  :='  '+SymNS[SymbolNo,1]+'-'+SymNS[SymbolNo,2];
   FormScP2.SideLabel2.Caption  :='  '+SymNS[SymbolNo,1]+'-'+SymNS[SymbolNo,2];
 end else
 begin
   FormScP2.SideLabel1.Caption  :='  '+SymEW[SymbolNo,1]+'-'+SymEW[SymbolNo,2];
   FormScP2.SideLabel2.Caption  :='  '+SymEW[SymbolNo,1]+'-'+SymEW[SymbolNo,2];
 end;

 if ((teammatch=1) or (PBNmode=2)) and (teammatchscore=0) then
 begin
   FormScP2.LabelIMP.Caption:='IMPs';
   if LocalizationCode=2
     then  FormScP2.LabelTotal.Caption:='Total en IMPs : Votre équipe contre adversaires'
     else  FormScP2.LabelTotal.Caption:='Total IMPs :     Your Team  vs.  Opponents';
 end else
 if ((teammatch=1) or (PBNmode=2)) and (teammatchscore>=1) then
 begin
   FormScP2.LabelIMP.Caption:='Points';
   if LocalizationCode=2
     then  FormScP2.LabelTotal.Caption:='Totaux du match : Votre équipe contre adversaires'
     else  FormScP2.LabelTotal.Caption:='Match Totals :     Your Team  vs.  Opponents';
 end else
 if (teamfilemode=1) or (PBNmode=3)  then
 begin
   FormScP2.LabelIMP.Caption:='IMPs';
   if LocalizationCode=2
     then  FormScP2.LabelTotal.Caption:='Total en IMPs : Votre équipe contre  Equipe A'
     else  FormScP2.LabelTotal.Caption:='Total IMPs :     Your Team  vs.  Team A';
 end;

 if ((teammatch=1) or (PBNmode=2)) and (teammatchscore=1) then
 begin
   n1:=IntToStr((totimpYou div 2));
   if Length(n1)=1  then  n1:=' '+n1;
   if (totimpYou mod 2)=1  then  n1:=n1+' 1/2';
   if totimpYou=1          then  n1:='1/2';
   n2:=IntToStr((totimpA div 2));
   if Length(n2)=1  then  n2:=' '+n2;
   if (totimpA mod 2)=1  then  n2:=n2+' 1/2';
   if totimpA=1          then  n2:='1/2';
   FormScP2.LabelTotalIMP.Caption:='  '+n1+' - '+n2;
 end else
 if ((teammatch=1) or (PBNmode=2)) and (teammatchscore=2) then
 begin
   n1:=IntToStr(totimpYou);
   if Length(n1)=1  then  n1:=' '+n1;
   n2:=IntToStr(totimpA);
   if Length(n2)=1  then  n2:=' '+n2;
   FormScP2.LabelTotalIMP.Caption:='  '+n1+' - '+n2;
 end else
 begin
   n1:=IntToStr(totimpYou);
   if Length(n1)=1  then  n1:='  '+n1 else
   if Length(n1)=2  then  n1:=' ' +n1;
   n2:=IntToStr(totimpA);
   if Length(n2)=1  then  n2:='  '+n2 else
   if Length(n2)=2  then  n2:=' ' +n2;
   FormScP2.LabelTotalIMP.Caption:=n1+' - '+n2;
 end;

 if ShowFlag=1  then
 begin
   NullRect.Top:=0;
   NullRect.Left:=0;
   NullRect.Bottom:=0;
   NullRect.Right:=0;
   FormScP2.ScoreGrid1.Selection:=NullRect;
   FormScP2.ScoreGrid1.TopRow:=0;
   if StayBottom=1  then  FormScP2.FormStyle:=fsStayOnTop
                    else  FormScP2.FormStyle:=fsNormal;
   FormScP2.WindowState:=wsNormal;
   FormScP2.Show;
 end;
end;

end.