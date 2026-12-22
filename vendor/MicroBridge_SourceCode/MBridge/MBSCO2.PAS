unit MBscO2;

interface

uses
  Windows, SysUtils, Messages, Classes, Graphics, Controls,
  Forms, Dialogs, Grids, StdCtrls, Buttons, ExtCtrls,
  UnitscO2,
  MBglob, MButil;

procedure OriginalScore2(ShowFlag: integer);

implementation

{********************************************************************
 *                                                                  *
 *        Original Score for pair match.                            *
 *                                                                  *
 ********************************************************************}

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
   FormScO2.ScoreGrid1.Cells[0,ii-1]:=contractw;
   FormScO2.ScoreGrid1.Cells[1,ii-1]:=' ';
   FormScO2.ScoreGrid1.Cells[2,ii-1]:='  ';
   FormScO2.ScoreGrid1.Cells[3,ii-1]:='  ';
   FormScO2.ScoreGrid1.Cells[4,ii-1]:='    0';
 end else
 begin
   ConvContractSTtoLocal(pscore[iscor].rcnt,contractw);
   if copy(contractw,5,1)=' '  then  contractw:=' '+copy(contractw,1,4);
   FormScO2.ScoreGrid1.Cells[0,ii-1]:=contractw;
   FormScO2.ScoreGrid1.Cells[1,ii-1]:=SymSide[SymbolNo, pscore[iscor].rdecls];

   if pscore[iscor].rmd>0  then
   begin
     n1:=IntToStr(pscore[iscor].rmd);
     if Length(n1)=1  then  n1:=' '+n1;
     FormScO2.ScoreGrid1.Cells[2,ii-1]:=n1;
     FormScO2.ScoreGrid1.Cells[3,ii-1]:='  ';
   end  else
   begin
     n1:=IntToStr(-pscore[iscor].rmd);
     if Length(n1)=1  then  n1:=' '+n1;
     FormScO2.ScoreGrid1.Cells[2,ii-1]:='  ';
     FormScO2.ScoreGrid1.Cells[3,ii-1]:=n1;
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
   FormScO2.ScoreGrid1.Cells[4,ii-1]:=n1;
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
   FormScO2.ScoreGrid1.Cells[6,ii-1]:=n1+n2;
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
   FormScO2.ScoreGrid1.Cells[6,ii-1]:=n1;
 end;

 n1:=IntToStr(pscore[iscor].rtie);
 if Length(n1)=1  then  n1:='   '  +n1 else
 if Length(n1)=2  then  n1:='  '   +n1 else
 if Length(n1)=3  then  n1:=' '    +n1;
 FormScO2.ScoreGrid1.Cells[7,ii-1]:=n1;

end; {sclist2}


procedure OriginalScore2(ShowFlag: integer);

var
i, j, iscor,
averagepts:    integer;
n1:            string;
NullRect:      TGridRect;

begin
 getduprecord;

 n1:=IntToStr(BoardNo[dealno]);
 if Length(n1)=1  then  n1:=' '+n1;
 if LocalizationCode=2
   then  FormScO2.Label3.Caption:='Etui n° '+n1+'    '+SymVulchr[SymbolNo,svul[dealno]]
   else  FormScO2.Label3.Caption:='Board No. '+n1+'    '+SymVulchr[SymbolNo,svul[dealno]];

 n1:=IntToStr(npair);
 if LocalizationCode=2  then  FormScO2.LabelTotal.Caption:=n1+' paires'
                        else  FormScO2.LabelTotal.Caption:=n1+' pairs';

 if (person1 div 2) = 0 then FormScO2.SideLabel.Caption  :='  '+SymNS[SymbolNo,1]+'-'+SymNS[SymbolNo,2]
                        else FormScO2.SideLabel.Caption  :='  '+SymEW[SymbolNo,1]+'-'+SymEW[SymbolNo,2];

 if pairmatchtype=0  then
 begin
   FormScO2.LabelIMP.Visible:=False;
   FormScO2.LabelMP1.Visible:=True;
   FormScO2.LabelMP2.Visible:=True;
 end else
 begin
   FormScO2.LabelIMP.Visible:=True;
   FormScO2.LabelMP1.Visible:=False;
   FormScO2.LabelMP2.Visible:=False;
 end;

{ ** Set PairScore ** }

 for i:=1 to nscor do
 begin
   iscor:=i;
   if (person1 div 2)<>0  then  iscor:=nscor+1-iscor;
   sclist2(i, iscor);
 end;

 for i:=nscor to nScoreMax-1 do
 begin
   for j:=0 to 7  do  FormScO2.ScoreGrid1.Cells[j,i]:='';
 end;

 NullRect.Top:=0;
 NullRect.Left:=0;
 NullRect.Bottom:=0;
 NullRect.Right:=0;
 FormScO2.ScoreGrid1.Selection:=NullRect;
 FormScO2.ScoreGrid1.TopRow:=0;

 if pairmatchtype=0  then  FormScO2.ModeLabel.Caption:=modechar2[2] else
 if pairmatchtype=1  then  FormScO2.ModeLabel.Caption:=modechar2[3] else
 if pairmatchtype=2  then  FormScO2.ModeLabel.Caption:=modechar2[4];

{** Datump line **}

 if pairmatchtype=2  then    {Butler Scoring}
 begin
   FormScO2.DatumLabel.Visible:=True;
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
     if (person1 div 2)=0  then  FormScO2.DatumLabel.Caption:='Multiduplicate   '+SymNS[SymbolNo]+':'+n1
                           else  FormScO2.DatumLabel.Caption:='Multiduplicate   '+SymEW[SymbolNo]+':'+n1;
   end else
   begin
     if (person1 div 2)=0  then  FormScO2.DatumLabel.Caption:='Datum   '+SymNS[SymbolNo]+':'+n1
                           else  FormScO2.DatumLabel.Caption:='Datum   '+SymEW[SymbolNo]+':'+n1;
   end;
 end else
 begin
   FormScO2.DatumLabel.Visible:=False;
 end;


 if ShowFlag=1  then
 begin
   if StayBottom=1  then  FormScO2.FormStyle:=fsStayOnTop
                    else  FormScO2.FormStyle:=fsNormal;
   FormScO2.WindowState:=wsNormal;
   FormScO2.Show;
 end;
end;

end.
