unit MBscT1;

interface

uses
  Windows, SysUtils, Messages, Classes, Graphics, Controls,
  Forms, Dialogs, Grids, StdCtrls, Buttons, ExtCtrls,
  UnitscT1,
  MBglob, MButil;

procedure TravelingScore(ShowFlag: integer);

implementation

{********************************************************************
 *                                                                  *
 *        Traveling Score for pair match.                           *
 *                                                                  *
 ********************************************************************}

procedure sclist1(ii:integer);
var
  n1, n2:    string;
  impw:      integer;
  contractw: char5;

begin
 if  sby[dealno]=5
 then  begin
   ConvContractSTtoLocal(scnt[dealno],contractw);
   if copy(contractw,5,1)=' '  then  contractw:=' '+copy(contractw,1,4);
   FormScT1.ScoreGrid1.Cells[0,ii-1]:=contractw;
   FormScT1.ScoreGrid1.Cells[1,ii-1]:=' ';
   FormScT1.ScoreGrid1.Cells[2,ii-1]:='  ';
   FormScT1.ScoreGrid1.Cells[3,ii-1]:='  ';
   FormScT1.ScoreGrid1.Cells[4,ii-1]:='    0';
 end else
 begin
   ConvContractSTtoLocal(scnt[dealno],contractw);
   if copy(contractw,5,1)=' '  then  contractw:=' '+copy(contractw,1,4);
   FormScT1.ScoreGrid1.Cells[0,ii-1]:=contractw;
   FormScT1.ScoreGrid1.Cells[1,ii-1]:=SymSide[SymbolNo,sby[dealno]];

   if smd[dealno]>0  then
   begin
     n1:=IntToStr(smd[dealno]);
     if Length(n1)=1  then  n1:=' '+n1;
     FormScT1.ScoreGrid1.Cells[2,ii-1]:=n1;
     FormScT1.ScoreGrid1.Cells[3,ii-1]:='  ';
   end  else
   begin
     n1:=IntToStr(-smd[dealno]);
     if Length(n1)=1  then  n1:=' '+n1;
     FormScT1.ScoreGrid1.Cells[2,ii-1]:='  ';
     FormScT1.ScoreGrid1.Cells[3,ii-1]:=n1;
   end;

   if (person1 div 2) = 0  then  begin
                                   n1:=IntToStr(spts[dealno]);
                                   if Length(n1)=1  then  n1:='    '+n1 else
                                   if Length(n1)=2  then  n1:='   ' +n1 else
                                   if Length(n1)=3  then  n1:='  '  +n1 else
                                   if Length(n1)=4  then  n1:=' '   +n1;
                                 end
                           else  begin
                                   n1:=IntToStr(-spts[dealno]);
                                   if Length(n1)=1  then  n1:='    '+n1 else
                                   if Length(n1)=2  then  n1:='   ' +n1 else
                                   if Length(n1)=3  then  n1:='  '  +n1 else
                                   if Length(n1)=4  then  n1:=' '   +n1;
                                 end;
   FormScT1.ScoreGrid1.Cells[4,ii-1]:=n1;
 end;

 if pairmatchtype=0  then
 begin
   if (person1 div 2)=0  then  impw:=simpscore[dealno]
                         else  impw:=10*(ntable-1)-simpscore[dealno];
   n1:=IntToStr(trunc(impw/10));
   if Length(n1)=1  then  n1:='   '+n1 else
   if Length(n1)=2  then  n1:='  ' +n1 else
   if Length(n1)=3  then  n1:=' '  +n1;
   if (impw mod 10)<>0  then  begin n2:=IntToStr(impw mod 10); n2:='.'+n2; end
                        else  n2:='  ';
   FormScT1.ScoreGrid1.Cells[6,ii-1]:=n1+n2;
 end else
 begin
   if (person1 div 2)=0  then  impw:= simpscore[dealno]
                         else  impw:=-simpscore[dealno];
   if (pairmatchtype=1) and (PairsScoring=1)
      then  RealTo2DecimalStr(impw/(ntable-1),6, n1) { Cross-IMPs / comparison }
      else  begin
              n1:=IntToStr(impw);        { Simple Cross-IMPs or Butler}
              if Length(n1)=1  then  n1:='     '+n1 else
              if Length(n1)=2  then  n1:='    ' +n1 else
              if Length(n1)=3  then  n1:='   '  +n1 else
              if Length(n1)=4  then  n1:='  '   +n1 else
              if Length(n1)=5  then  n1:=' '    +n1;
            end;
   FormScT1.ScoreGrid1.Cells[6,ii-1]:=n1;
 end;

 if LocalizationCode=2  then  FormScT1.ScoreGrid1.Cells[7,ii-1]:='Vous'
                        else  FormScT1.ScoreGrid1.Cells[7,ii-1]:=' You';

end; {sclist1}


procedure sclist2(ii, iscor: integer);
var
  n1, n2:    string;
  impw:      integer;
  contractw: char5;

begin
 if  pscore[iscor].rdecls=5
 then  begin
   ConvContractSTtoLocal(pscore[iscor].rcnt,contractw);
   if copy(contractw,5,1)=' '  then  contractw:=' '+copy(contractw,1,4);
   FormScT1.ScoreGrid1.Cells[0,ii-1]:=contractw;
   FormScT1.ScoreGrid1.Cells[1,ii-1]:=' ';
   FormScT1.ScoreGrid1.Cells[2,ii-1]:='  ';
   FormScT1.ScoreGrid1.Cells[3,ii-1]:='  ';
   FormScT1.ScoreGrid1.Cells[4,ii-1]:='    0';
 end else
 begin
   ConvContractSTtoLocal(pscore[iscor].rcnt,contractw);
   if copy(contractw,5,1)=' '  then  contractw:=' '+copy(contractw,1,4);
   FormScT1.ScoreGrid1.Cells[0,ii-1]:=contractw;
   FormScT1.ScoreGrid1.Cells[1,ii-1]:=SymSide[SymbolNo, pscore[iscor].rdecls];

   if pscore[iscor].rmd>0  then
   begin
     n1:=IntToStr(pscore[iscor].rmd);
     if Length(n1)=1  then  n1:=' '+n1;
     FormScT1.ScoreGrid1.Cells[2,ii-1]:=n1;
     FormScT1.ScoreGrid1.Cells[3,ii-1]:='  ';
   end  else
   begin
     n1:=IntToStr(-pscore[iscor].rmd);
     if Length(n1)=1  then  n1:=' '+n1;
     FormScT1.ScoreGrid1.Cells[2,ii-1]:='  ';
     FormScT1.ScoreGrid1.Cells[3,ii-1]:=n1;
   end;

   if (person1 div 2) = 0  then  begin
                                   n1:=IntToStr(pscore[iscor].rpts);
                                   if Length(n1)=1  then  n1:='    '+n1 else
                                   if Length(n1)=2  then  n1:='   ' +n1 else
                                   if Length(n1)=3  then  n1:='  '  +n1 else
                                   if Length(n1)=4  then  n1:=' '   +n1;
                                 end
                           else  begin
                                   n1:=IntToStr(-pscore[iscor].rpts);
                                   if Length(n1)=1  then  n1:='    '+n1 else
                                   if Length(n1)=2  then  n1:='   ' +n1 else
                                   if Length(n1)=3  then  n1:='  '  +n1 else
                                   if Length(n1)=4  then  n1:=' '   +n1;
                                 end;
   FormScT1.ScoreGrid1.Cells[4,ii-1]:=n1;
 end;

 if pairmatchtype=0  then
 begin
   if (person1 div 2)=0  then  impw:=pscore[iscor].rmpts
                         else  impw:=10*(ntable-1)-pscore[iscor].rmpts;
   n1:=IntToStr(trunc(impw/10));
   if Length(n1)=1  then  n1:='   '+n1 else
   if Length(n1)=2  then  n1:='  ' +n1 else
   if Length(n1)=3  then  n1:=' '  +n1;
   if (impw mod 10)<>0  then  begin n2:=IntToStr(impw mod 10); n2:='.'+n2; end
                        else  n2:='  ';
   FormScT1.ScoreGrid1.Cells[6,ii-1]:=n1+n2;
 end else
 begin
   if (person1 div 2)=0  then  impw:= pscore[iscor].rmpts
                         else  impw:=-pscore[iscor].rmpts;
   if (pairmatchtype=1) and (PairsScoring=1)
      then  RealTo2DecimalStr(impw/(ntable-1),6, n1) { Cross-IMPs / comparison }
      else  begin
              n1:=IntToStr(impw);        { Simple Cross-IMPs or Butler}
              if Length(n1)=1  then  n1:='     '+n1 else
              if Length(n1)=2  then  n1:='    ' +n1 else
              if Length(n1)=3  then  n1:='   '  +n1 else
              if Length(n1)=4  then  n1:='  '   +n1 else
              if Length(n1)=5  then  n1:=' '    +n1;
            end;
   FormScT1.ScoreGrid1.Cells[6,ii-1]:=n1;
 end;

 n1:=IntToStr(pscore[iscor].rtie);
 if Length(n1)=1  then  n1:='   '+n1 else
 if Length(n1)=2  then  n1:='  ' +n1 else
 if Length(n1)=3  then  n1:=' '  +n1;
 FormScT1.ScoreGrid1.Cells[7,ii-1]:=n1;

end; {sclist2}


procedure TravelingScore(ShowFlag: integer);

var
i, j, iscor,
averagepts:    integer;
n1:            string;
NullRect:      TGridRect;

label  S1;

begin
 getduprecord;

 n1:=IntToStr(BoardNo[dealno]);
 if Length(n1)=1  then  n1:=' '+n1;
 if LocalizationCode=2
   then  FormScT1.Label3.Caption:='Etui n° '+n1+'    '+SymVulchr[SymbolNo,svul[dealno]]
   else  FormScT1.Label3.Caption:='Board No. '+n1+'    '+SymVulchr[SymbolNo,svul[dealno]];

 n1:=IntToStr(npair+1);
 if Length(n1)=1  then  n1:=' '+n1;
 if LocalizationCode=2  then  FormScT1.LabelTotal.Caption:=n1+' paires'
                        else  FormScT1.LabelTotal.Caption:=n1+' pairs';

 if (person1 div 2) = 0 then FormScT1.SideLabel.Caption  :='  '+SymNS[SymbolNo,1]+'-'+SymNS[SymbolNo,2]
                        else FormScT1.SideLabel.Caption  :='  '+SymEW[SymbolNo,1]+'-'+SymEW[SymbolNo,2];

 if pairmatchtype=0  then
 begin
   FormScT1.LabelIMP.Visible:=False;
   FormScT1.LabelMP1.Visible:=True;
   FormScT1.LabelMP2.Visible:=True;
 end else
 begin
   FormScT1.LabelIMP.Visible:=True;
   FormScT1.LabelMP1.Visible:=False;
   FormScT1.LabelMP2.Visible:=False;
 end;

{ ** Set PairYourScore ** }

 for i:=1 to nscor do
 begin
   PairYourScore:=i;
   if  pscore[PairYourScore].rpts<spts[dealno]   then goto S1;
   if (pscore[PairYourScore].rpts=spts[dealno]) and
      (pscore[PairYourScore].rcnt=scnt[dealno])
      then begin  PairYourScore:=PairYourScore+1;  goto S1;  end;
 end;
 PairYourScore:=nscor+1;

 S1:
 if (person1 div 2)<>0  then  PairYourScore:=nscor+2-PairYourScore;

 for i:=1 to PairYourScore-1 do
 begin
   iscor:=i;
   if (person1 div 2)<>0  then  iscor:=nscor+1-iscor;
   sclist2(i, iscor);
 end;

 sclist1(PairYourScore);
 
 for i:=PairYourScore to nscor do
 begin
   iscor:=i;
   if (person1 div 2)<>0  then  iscor:=nscor+1-iscor;
   sclist2(i+1, iscor);
 end;

 for i:=nscor+1 to nScoreMax-1 do
 begin
   for j:=0 to 7  do  FormScT1.ScoreGrid1.Cells[j,i]:='';
 end;

 NullRect.Top:=PairYourScore-1;
 NullRect.Left:=0;
 NullRect.Bottom:=PairYourScore-1;
 NullRect.Right:=7;
 FormScT1.ScoreGrid1.Selection:=NullRect;
 if PairYourScore>14  then  FormScT1.ScoreGrid1.TopRow:=PairYourScore-10
                      else  FormScT1.ScoreGrid1.TopRow:=0;

 if pairmatchtype=0  then  FormScT1.ModeLabel.Caption:=modechar2[2] else
 if pairmatchtype=1  then  FormScT1.ModeLabel.Caption:=modechar2[3] else
 if pairmatchtype=2  then  FormScT1.ModeLabel.Caption:=modechar2[4];

{** Datump line **}

 if pairmatchtype=2  then    {Butler Scoring}
 begin
   FormScT1.DatumLabel.Visible:=True;
   averagepts:=totalpoint[dealno];
   if (person1 div 2)=0  then  begin
                                 n1:=IntToStr(averagepts);
                                 if Length(n1)=1  then  n1:='     '+n1 else
                                 if Length(n1)=2  then  n1:='    ' +n1 else
                                 if Length(n1)=3  then  n1:='   '  +n1 else
                                 if Length(n1)=4  then  n1:='  '   +n1 else
                                 if Length(n1)=5  then  n1:=' '    +n1;
                               end
                         else  begin
                                 n1:=IntToStr(-averagepts);
                                 if Length(n1)=1  then  n1:='     '+n1 else
                                 if Length(n1)=2  then  n1:='    ' +n1 else
                                 if Length(n1)=3  then  n1:='   '  +n1 else
                                 if Length(n1)=4  then  n1:='  '   +n1 else
                                 if Length(n1)=5  then  n1:=' '    +n1;
                               end;
   if LocalizationCode=2  then
   begin
     if (person1 div 2)=0  then  FormScT1.DatumLabel.Caption:='Multiduplicate   '+SymNS[SymbolNo]+':'+n1
                           else  FormScT1.DatumLabel.Caption:='Multiduplicate   '+SymEW[SymbolNo]+':'+n1;
   end else
   begin
     if (person1 div 2)=0  then  FormScT1.DatumLabel.Caption:='Datum   '+SymNS[SymbolNo]+':'+n1
                           else  FormScT1.DatumLabel.Caption:='Datum   '+SymEW[SymbolNo]+':'+n1;
   end;
 end else
 begin
   FormScT1.DatumLabel.Visible:=False;
 end;

 if ShowFlag=1  then
 begin
   if StayBottom=1  then  FormScT1.FormStyle:=fsStayOnTop
                    else  FormScT1.FormStyle:=fsNormal;
   FormScT1.WindowState:=wsNormal;
   FormScT1.Show;
 end;
end;

end.
