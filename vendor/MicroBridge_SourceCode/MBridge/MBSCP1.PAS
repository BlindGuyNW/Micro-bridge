unit MBscP1;

interface

uses
  Windows, SysUtils, Messages, Classes, Graphics, Controls,
  Forms, Dialogs, Grids, StdCtrls, Buttons, ExtCtrls,
  UnitscP1,
  MBglob, MButil;

procedure PrivateScore1(ShowFlag: integer);

implementation

{********************************************************************
 *                                                                  *
 *        Private Score for practice mode, pair match.              *
 *                                                                  *
 ********************************************************************}

procedure sclist(ii:integer);
var
  n1, n2:      string;
  impw, i:     integer;
  contractw:   char5;

label  EXIT;
begin

 if  sby[ii]=4  then
 begin
   if ii<=ndeal  then
   begin
     n1:=IntToStr(BoardNo[ii]);
     if Length(n1)=1  then  n1:=' '+n1;
     FormScP1.ScoreGrid1.Cells[0,ii-1]:=SymVchr[SymbolNo,svul[ii]];
     FormScP1.ScoreGrid1.Cells[1,ii-1]:=n1;
   end else
   begin
     FormScP1.ScoreGrid1.Cells[0,ii-1]:='';
     FormScP1.ScoreGrid1.Cells[1,ii-1]:='';
   end;

   for i:=2 to 9  do  FormScP1.ScoreGrid1.Cells[i,ii-1]:='';
   goto EXIT;
 end;

 if  sby[ii]=5
 then  begin
   n1:=IntToStr(BoardNo[ii]);
   if Length(n1)=1  then  n1:=' '+n1;
   FormScP1.ScoreGrid1.Cells[0,ii-1]:=SymVchr[SymbolNo,svul[ii]];
   FormScP1.ScoreGrid1.Cells[1,ii-1]:=n1;
   ConvContractSTtoLocal(scnt[ii],contractw);
   if copy(contractw,5,1)=' '  then  contractw:=' '+copy(contractw,1,4);
   FormScP1.ScoreGrid1.Cells[3,ii-1]:=contractw;
   FormScP1.ScoreGrid1.Cells[4,ii-1]:=' ';
   FormScP1.ScoreGrid1.Cells[5,ii-1]:='  ';
   FormScP1.ScoreGrid1.Cells[6,ii-1]:='  ';
   FormScP1.ScoreGrid1.Cells[7,ii-1]:='    0';
 end else
 begin
   n1:=IntToStr(BoardNo[ii]);
   if Length(n1)=1  then  n1:=' '+n1;
   FormScP1.ScoreGrid1.Cells[0,ii-1]:=SymVchr[SymbolNo,svul[ii]];
   FormScP1.ScoreGrid1.Cells[1,ii-1]:=n1;
   ConvContractSTtoLocal(scnt[ii],contractw);
   if copy(contractw,5,1)=' '  then  contractw:=' '+copy(contractw,1,4);
   FormScP1.ScoreGrid1.Cells[3,ii-1]:=contractw;
   FormScP1.ScoreGrid1.Cells[4,ii-1]:=SymSide[SymbolNo,sby[ii]];

   if smd[ii]>0  then
   begin
     n1:=IntToStr(smd[ii]);
     if Length(n1)=1  then  n1:=' '+n1;
     FormScP1.ScoreGrid1.Cells[5,ii-1]:=n1;
     FormScP1.ScoreGrid1.Cells[6,ii-1]:='  ';
   end  else
   begin
     n1:=IntToStr(-smd[ii]);
     if Length(n1)=1  then  n1:=' '+n1;
     FormScP1.ScoreGrid1.Cells[5,ii-1]:='  ';
     FormScP1.ScoreGrid1.Cells[6,ii-1]:=n1;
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
   FormScP1.ScoreGrid1.Cells[7,ii-1]:=n1;
 end;

 if pairfilemode=0  then
 begin
   FormScP1.ScoreGrid1.Cells[9,ii-1]:='';
 end else
 begin
   if pairmatchtype=0  then
   begin
     if (person1 div 2)=0  then  impw:=simpscore[ii]
                           else  impw:=10*(ntable-1)-simpscore[ii];
     n1:=IntToStr(trunc(impw/10));
     if Length(n1)=1  then  n1:='   '+n1 else
     if Length(n1)=2  then  n1:='  ' +n1 else
     if Length(n1)=3  then  n1:=' '  +n1;
     if (impw mod 10)<>0  then  begin n2:=IntToStr(impw mod 10); n2:='.'+n2; end
                          else  n2:='  ';
     FormScP1.ScoreGrid1.Cells[9,ii-1]:=n1+n2;
   end else
   begin
     if (person1 div 2)=0  then  impw:= simpscore[ii]
                           else  impw:=-simpscore[ii];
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
     FormScP1.ScoreGrid1.Cells[9,ii-1]:=n1;
   end;
 end;

 EXIT:
end; {sclist}



procedure totalscoreline;
var
  n1, n2, n3, n4, n5, n6, n7, n8:  string;

label    EXIT;

begin
 if (pairfilemode=0) or (dup.board<=1)  then
 begin
   FormScP1.LabelTotal.Visible:=False;
   FormScP1.LabelRank.Visible:=False;
   goto EXIT;
 end;

{** Total **}

 FormScP1.LabelTotal.Visible:=True;

 if pairmatchtype=0  then     {Match point pair}
 begin
   n1:=IntToStr(trunc(dup.cmp/10));
   if (dup.cmp mod 10)<>0  then
   begin
     n2:=IntToStr(dup.cmp mod 10);
     n2:='.'+n2;
   end else
   begin
     n2:='';
   end;

   n3:=IntToStr(trunc(dup.cave/10));
   if (dup.cave mod 10)<>0  then
   begin
     n4:=IntToStr(dup.cave mod 10);
     n4:='.'+n4;
   end else
   begin
     n4:='';
   end;

   n5:=IntToStr(trunc(dup.ctop/10));
   if (dup.ctop mod 10)<>0  then
   begin
     n6:=IntToStr(dup.ctop mod 10);
     n6:='.'+n6;
   end else
   begin
     n6:='';
   end;

   RealTo2DecimalStr(100*dup.cmp/(2*dup.cave),6, n7);
   RealTo2DecimalStr(100*totalpoint[1]/(2*dup.tave),6, n8);

   if PairsScoring=0  then  { Simple MP }
   begin
     if LocalizationCode=2
       then  FormScP1.LabelTotal.Caption:='Total  '+n1+n2+' Topage (Moy. '
                                         +n3+n4+'  Top '+n5+n6+')'
       else  FormScP1.LabelTotal.Caption:='Total  '+n1+n2+' MPs  (Avg. '
                                         +n3+n4+'  Top '+n5+n6+')';
   end else                 { Percentage }
   begin
     if LocalizationCode=2
       then  FormScP1.LabelTotal.Caption:='Total '+n7+'%  (Moy. 50%'+'  Top'+n8+'%)'
       else  FormScP1.LabelTotal.Caption:='Total '+n7+'%  (Avg. 50%'+'  Top'+n8+'%)';
   end;
 end else
 if pairmatchtype=1  then     { IMP pair }
 begin
   if PairsScoring=0  then    { Simple Cross-IMPs }
   begin
     if dup.cmp>0  then  begin n1:=IntToStr(dup.cmp); n1:='+'+n1; end
                   else  n1:=IntToStr(dup.cmp);
     if dup.ctop>0 then  begin n2:=IntToStr(dup.ctop); n2:='+'+n2; end
                   else  n2:=IntToStr(dup.ctop);
   end else                   { Cross-IMPs / comparison }
   begin
     RealTo2DecimalStr(dup.cmp/(ntable-1),7, n1);
     if copy(n1,1,3)='   '  then  n1:=copy(n1,4,4) else
     if copy(n1,1,2)='  '   then  n1:=copy(n1,3,5) else
     if copy(n1,1,1)=' '    then  n1:=copy(n1,2,6);
     if dup.cmp>0 then  n1:='+'+n1;

     RealTo2DecimalStr(dup.ctop/(ntable-1),7, n2);
     if copy(n2,1,3)='   '  then  n2:=copy(n2,4,4) else
     if copy(n2,1,2)='  '   then  n2:=copy(n2,3,5) else
     if copy(n2,1,1)=' '    then  n2:=copy(n2,2,6);
     if dup.ctop>0 then  n2:='+'+n2;
   end;

   if LocalizationCode=2
     then  FormScP1.LabelTotal.Caption:='Total  '+n1+' IMPs  (Moy. 0'
                                            +'  Top '+n2+')'
     else  FormScP1.LabelTotal.Caption:='Total  '+n1+' IMPs  (Avg. 0'
                                            +'  Top '+n2+')';
 end else
 if pairmatchtype=2  then     {Butler Scoring}
 begin
   if dup.cmp>0  then  begin n1:=IntToStr(dup.cmp); n1:='+'+n1; end
                 else  n1:=IntToStr(dup.cmp);
   FormScP1.LabelTotal.Caption:='Total  '+n1+' IMPs'
 end;

{** Ranking **}

 if (pairmatchtype<>2) and (npair>0)  then
 begin
   FormScP1.LabelRank.Visible:=True;
   n1:=IntToStr(dup.rank);
   n2:=IntToStr(npair+1);
   if LocalizationCode=2  then
   begin
     if dup.board<ndeal
        then  FormScP1.LabelRank.Caption:='Classement actuel '+n1+' / '+n2+' paires'
        else  FormScP1.LabelRank.Caption:='Classement final '+n1+' / '+n2+' paires';
   end else
   begin
     if dup.board<ndeal
        then  FormScP1.LabelRank.Caption:='Current Ranking  '+n1+' / '+n2+' pairs'
        else  FormScP1.LabelRank.Caption:='Final Ranking  '+n1+' / '+n2+' pairs';
   end;
 end else
 begin
   FormScP1.LabelRank.Visible:=False;
 end;

 EXIT:
end; {totalscoreline}



procedure PrivateScore1(ShowFlag: integer);

var
 ii:  integer;
 NullRect:  TGridRect;

begin
 getduprecord;
 for  ii := 1 to 32 do  sclist(ii);
 totalscoreline;

 if (person1 div 2) = 0 then FormScP1.SideLabel.Caption  :='  '+SymNS[SymbolNo,1]+'-'+SymNS[SymbolNo,2]
                        else FormScP1.SideLabel.Caption  :='  '+SymEW[SymbolNo,1]+'-'+SymEW[SymbolNo,2];

 if LocalizationCode=2  then  FormScP1.Caption       :='Score Personnel'
                        else  FormScP1.Caption       :='Private Score';
 if LocalizationCode=2  then  FormScP1.Label1.Caption:='SCORE PERSONNEL'
                        else  FormScP1.Label1.Caption:='PRIVATE SCORE';
 if (reviewmode1=1) or (reviewmode2=1)  then
 begin
   if LocalizationCode=2  then  FormScP1.Caption       :='Score enregistrE'
                          else  FormScP1.Caption       :='Recorded Score';
   if LocalizationCode=2  then  FormScP1.Label1.Caption:='SCORE ENREGISTRE'
                          else  FormScP1.Label1.Caption:='RECORDED SCORE';
 end;

 if reviewmode1=1  then
 begin
   FormScP1.ModeLabel.Caption:=modechar2[6];
   FormScP1.LabelIMP.Visible:=False;
   FormScP1.LabelMP1.Visible:=False;
   FormScP1.LabelMP2.Visible:=False;
 end else
 if reviewmode2=1  then
 begin
   FormScP1.ModeLabel.Caption:=modechar2[7];
   FormScP1.LabelIMP.Visible:=False;
   FormScP1.LabelMP1.Visible:=False;
   FormScP1.LabelMP2.Visible:=False;
 end else
 if pairfilemode=0  then
 begin
   FormScP1.ModeLabel.Caption:=modechar2[5];
   FormScP1.LabelIMP.Visible:=False;
   FormScP1.LabelMP1.Visible:=False;
   FormScP1.LabelMP2.Visible:=False;
 end else
 if pairmatchtype=0  then
 begin
   FormScP1.ModeLabel.Caption:=modechar2[2];
   FormScP1.LabelIMP.Visible:=False;
   FormScP1.LabelMP1.Visible:=True;
   FormScP1.LabelMP2.Visible:=True;
 end else
 if pairmatchtype=1  then
 begin
   FormScP1.ModeLabel.Caption:=modechar2[3];
   FormScP1.LabelIMP.Visible:=True;
   FormScP1.LabelMP1.Visible:=False;
   FormScP1.LabelMP2.Visible:=False;
 end else
 if pairmatchtype=2  then
 begin
   FormScP1.ModeLabel.Caption:=modechar2[4];
   FormScP1.LabelIMP.Visible:=True;
   FormScP1.LabelMP1.Visible:=False;
   FormScP1.LabelMP2.Visible:=False;
 end;

 if ShowFlag=1  then
 begin
   NullRect.Top:=0;
   NullRect.Left:=0;
   NullRect.Bottom:=0;
   NullRect.Right:=0;
   FormScP1.ScoreGrid1.Selection:=NullRect;
   FormScP1.ScoreGrid1.TopRow:=0;
   if StayBottom=1  then  FormScP1.FormStyle:=fsStayOnTop
                    else  FormScP1.FormStyle:=fsNormal;
   FormScP1.WindowState:=wsNormal;
   FormScP1.Show;
 end;
end;

end.
