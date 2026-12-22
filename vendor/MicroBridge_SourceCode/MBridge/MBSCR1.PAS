unit MBscR1;

interface

uses
  Windows, SysUtils, Messages, Classes, Graphics, Controls,
  Forms, Dialogs, Grids, StdCtrls, Buttons, ExtCtrls,
  UnitscR1, MBglob, MButil;

procedure RankingSheet(ShowFlag: integer);

implementation

{********************************************************************
 *                                                                  *
 *        Ranking Sheet for pair match.                             *
 *                                                                  *
 ********************************************************************}

procedure totalscoreline;
var
  n1, n2, n3, n4:  string;
label
  EXIT;

begin

 if dup.board=0  then
 begin
   if LocalizationCode=2  then  FormScR1.LabelRank.Caption:='Classement ・l''origine'
                          else  FormScR1.LabelRank.Caption:='Original Ranking';
   FormScR1.LabelTotal.Visible:=False;
   FormScR1.LabelEstimate.Visible:=False;
   goto EXIT
 end;

 FormScR1.LabelTotal.Visible:=True;
 FormScR1.LabelEstimate.Visible:=True;

{*** LabelRank ***}

 n1:=IntToStr(dup.rank);
 n2:=IntToStr(npair+1);

 if LocalizationCode=2  then
 begin
   if dup.board<ndeal
      then  FormScR1.LabelRank.Caption:='Classement actuel  '+n1+' / '+n2+' paires'
      else  FormScR1.LabelRank.Caption:='Classement final '+n1+' / '+n2+' paires';
 end else
 begin
   if dup.board<ndeal
      then  FormScR1.LabelRank.Caption:='Current Ranking    '+n1+' / '+n2+' pairs'
      else  FormScR1.LabelRank.Caption:='Final Ranking    '+n1+' / '+n2+' pairs';
 end;

{*** LabelTotal ***}

 n1:=IntToStr(dup.board);
 if pairmatchtype=0  then     {Match point pair}
 begin
   if PairsScoring=0  then  { Simple MP }
   begin
     n2:=IntToStr(trunc(dup.cmp/10));
     if (dup.cmp mod 10)<>0  then  begin
                                     n2:=n2+'.';
                                     n3:=IntToStr((dup.cmp mod 10));
                                   end
                             else  n3:='';

     if LocalizationCode=2  then
     begin
       if dup.board<ndeal
          then FormScR1.LabelTotal.Caption:=
                 'Votre total actuel :   '+n2+n3+' Topage  ('+n1+' donnes)'
          else FormScR1.LabelTotal.Caption:=
                 'Votre total final :    '+n2+n3+' Topage  ('+n1+' donnes)'
     end else
     begin
       if dup.board<ndeal
          then FormScR1.LabelTotal.Caption:=
                 'Your Current Total :     '+n2+n3+' MPs  ('+n1+' boards)'
          else FormScR1.LabelTotal.Caption:=
                 'Your Final Total :  '+n2+n3+' MPs  ('+n1+' boards)'
     end;
   end else                 { Percentage }
   begin
     RealTo2DecimalStr(100*dup.cmp/(2*dup.cave),6, n2);
     if LocalizationCode=2  then
     begin
       if dup.board<ndeal
          then FormScR1.LabelTotal.Caption:=
                 'Votre score actuel :   '+n2+'%  ('+n1+' donnes)'
          else FormScR1.LabelTotal.Caption:=
                 'Votre score final :    '+n2+'%  ('+n1+' donnes)'
     end else
     begin
       if dup.board<ndeal
          then FormScR1.LabelTotal.Caption:=
                 'Your Current Score :     '+n2+'%  ('+n1+' boards)'
          else FormScR1.LabelTotal.Caption:=
                 'Your Final Score :  '+n2+'%  ('+n1+' boards)'
     end;
   end;


 end else
 if pairmatchtype=1  then     {IMP pair}
 begin
   if PairsScoring=0  then    { Simple Cross-IMPs }
   begin
     n2:=IntToStr(dup.cmp);
   end else                   { Cross-IMPs / comparison }
   begin
     RealTo2DecimalStr(dup.cmp/(ntable-1),7, n2);
     if copy(n2,1,3)='   '  then  n2:=copy(n2,4,4) else
     if copy(n2,1,2)='  '   then  n2:=copy(n2,3,5) else
     if copy(n2,1,1)=' '    then  n2:=copy(n2,2,6);
   end;

   if LocalizationCode=2  then
   begin
     if (dup.board<ndeal)  then
     begin
       if (dup.cmp>0)
         then  FormScR1.LabelTotal.Caption:=
                   'Votre total actuel :   +'+n2+' IMPs  ('+n1+' donnes)'
         else  FormScR1.LabelTotal.Caption:=
                   'Votre total actuel :   '+n2+' IMPs  ('+n1+' donnes)';
     end else
     begin
       if (dup.cmp>0)
         then  FormScR1.LabelTotal.Caption:=
                   'Votre total final :    +'+n2+' IMPs  ('+n1+' donnes)'
         else  FormScR1.LabelTotal.Caption:=
                   'Votre total final :    '+n2+' IMPs  ('+n1+' donnes)';
     end;
   end else
   begin
     if (dup.board<ndeal)  then
     begin
       if (dup.cmp>0) 
         then  FormScR1.LabelTotal.Caption:=
                   'Your Current Total :  +'+n2+' IMPs  ('+n1+' boards)'
         else  FormScR1.LabelTotal.Caption:=
                   'Your Current Total :  '+n2+' IMPs  ('+n1+' boards)';
     end else
     begin
       if (dup.cmp>0)
         then  FormScR1.LabelTotal.Caption:=
                   'Your Final Total :  +'+n2+' IMPs  ('+n1+' boards)'
         else  FormScR1.LabelTotal.Caption:=
                   'Your Final Total :  '+n2+' IMPs  ('+n1+' boards)';
     end;
   end;
 end;

{*** LabelEstimate ***}

 if (pairmatchtype=0) and (PairsScoring=0)  then  { Simple MP }
 begin
   n1:=IntToStr(trunc(dup.tave/10));
   if (dup.tave mod 10)<>0  then  begin
                                    n1:=n1+'.';
                                    n2:=IntToStr((dup.tave mod 10));
                                  end
                            else  n2:='';
 end else
 if (pairmatchtype=0) and (PairsScoring=1)  then  { Percentage }
 begin
   n1:='50';
   n2:='%';
 end else
 begin
   n1:='0';
   n2:='';
 end;

 if dup.board<ndeal  then
 begin
   if pairmatchtype=0  then
   begin
     if PairsScoring=0  then  { Simple MP }
     begin
       n3:=IntToStr(trunc(dup.tmp/10));
       if (dup.tmp mod 10)<>0  then  begin
                                       n3:=n3+'.';
                                       n4:=IntToStr(dup.tmp mod 10);
                                     end
                               else  n4:='';
       if LocalizationCode=2
         then  FormScR1.LabelEstimate.Caption:=
                  'Total final estim・:  '+n3+n4+' Topage  (Moy. '+n1+n2+')'
         else  FormScR1.LabelEstimate.Caption:=
                  'Estimated Final Total :  '+n3+n4+' MPs  (Avg. '+n1+n2+')';
     end else                 { Percentage }
     begin
       if LocalizationCode=2
          then  FormScR1.LabelEstimate.Caption:='Moyenne :  50%'
          else  FormScR1.LabelEstimate.Caption:='Average :  50%';
     end;
   end else
   if pairmatchtype=1  then
   begin
     if PairsScoring=0  then    { Simple Cross-IMPs }
     begin
       n3:=IntToStr(dup.tmp);
     end else                   { Cross-IMPs / comparison }
     begin
       RealTo2DecimalStr(dup.tmp/(ntable-1),7, n3);
       if copy(n3,1,3)='   '  then  n3:=copy(n3,4,4) else
       if copy(n3,1,2)='  '   then  n3:=copy(n3,3,5) else
       if copy(n3,1,1)=' '    then  n3:=copy(n3,2,6);
     end;

     if LocalizationCode=2  then
     begin
       if dup.tmp>0
         then  FormScR1.LabelEstimate.Caption:=
                   'Total final estim・:  +'+n3+' IMPs  (Moy. 0)'
         else  FormScR1.LabelEstimate.Caption:=
                   'Total final estim・:  '+n3+' IMPs  (Moy. 0)';
     end else
     begin
       if dup.tmp>0
         then  FormScR1.LabelEstimate.Caption:=
                   'Estimated Final Total :  +'+n3+' IMPs  (Avg. 0)'
         else  FormScR1.LabelEstimate.Caption:=
                   'Estimated Final Total :  '+n3+' IMPs  (Avg. 0)';
     end;

   end;
 end  else
 begin
   if LocalizationCode=2  then  FormScR1.LabelEstimate.Caption:='Moyenne :  '+n1+n2
                          else  FormScR1.LabelEstimate.Caption:='Average :  '+n1+n2;
 end;

 EXIT:
end; {totalscoreline}


procedure  RankingSheet(ShowFlag: integer);
var
 NullRect:  TGridRect;
 n1, n2:    string;
 i, j, k:   integer;

label  S1, S2;

begin
 getduprecord;

 if dup.board=0  then  begin  k:=npair+1;  goto S1;  end;

 for k:=1 to npair do
   if totalpoint[k]<dup.tmp  then goto S1;
 k:=npair+1;

 S1:
 YourRankX:=((k-1) mod 5) + 1;
 YourRankY:=((k-1) div 5);

 for j:=0 to (nPairMax div 5)-1  do
   for i:=1 to 5  do
   begin
     k:=j*5+i;

    {** Fill blank **}

     if (k>(npair+1)) or 
        ((dup.board=0) and (k>npair))  then
     begin
       FormScR1.ScoreGrid1.Cells[i,j]:='';
       goto S2;
     end;

    {** Your score **}

     if (j=YourRankY) and (i=YourRankX)  then
     begin
       if pairmatchtype=0  then
       begin
         if PairsScoring=0  then  { Simple MP }
         begin
           n1:=IntToStr(trunc(dup.tmp/10));
           if Length(n1)=1  then  n1:='    '+n1 else
           if Length(n1)=2  then  n1:='   ' +n1 else
           if Length(n1)=3  then  n1:='  '  +n1 else
           if Length(n1)=4  then  n1:=' '   +n1;
           if (dup.tmp mod 10)<>0  then  begin
                                           n1:=n1+'.';
                                           n2:=IntToStr(dup.tmp mod 10);
                                         end
                                   else  n2:='';
           FormScR1.ScoreGrid1.Cells[i,j]:=n1+n2;
         end else                 { Percentage }
         begin
           RealTo2DecimalStr(100*dup.cmp/(2*dup.cave),7, n1);
           FormScR1.ScoreGrid1.Cells[i,j]:=n1;
         end;
       end else
       begin
         if (pairmatchtype=1) and (PairsScoring=1)
            then  RealTo2DecimalStr(dup.tmp/(ntable-1),7, n1) { Cross-IMPs / comparison }
            else  begin
                    n1:=IntToStr(dup.tmp);        { Simple Cross-IMPs or Butler}
                    if Length(n1)=1  then  n1:='      '+n1 else
                    if Length(n1)=2  then  n1:='     ' +n1 else
                    if Length(n1)=3  then  n1:='    '  +n1 else
                    if Length(n1)=4  then  n1:='   '   +n1 else
                    if Length(n1)=5  then  n1:='  '    +n1 else
                    if Length(n1)=6  then  n1:=' '     +n1;
                  end;
         FormScR1.ScoreGrid1.Cells[i,j]:=n1;
       end;

       goto S2;
     end;

    {** Other pair **}

     if (j>YourRankY) or ((j=YourRankY) and (i>YourRankX))
        then  k:=j*5+i-1
        else  k:=j*5+i;

     if pairmatchtype=0  then
     begin
       if PairsScoring=0  then  { Simple MP }
       begin
         n1:=IntToStr(trunc(totalpoint[k]/10));
         if Length(n1)=1  then  n1:='    ' +n1 else
         if Length(n1)=2  then  n1:='   '  +n1 else
         if Length(n1)=3  then  n1:='  '   +n1 else
         if Length(n1)=4  then  n1:=' '    +n1;
         if (totalpoint[k] mod 10)<>0  then  begin
                                               n1:=n1+'.';
                                               n2:=IntToStr(totalpoint[k] mod 10);
                                             end
                                       else  n2:='';
         FormScR1.ScoreGrid1.Cells[i,j]:=n1+n2;
       end else                 { Percentage }
       begin
         RealTo2DecimalStr(100*totalpoint[k]/(2*dup.tave),7, n1);
         FormScR1.ScoreGrid1.Cells[i,j]:=n1;
       end;
     end else
     begin
       if (pairmatchtype=1) and (PairsScoring=1)
          then  RealTo2DecimalStr(totalpoint[k]/(ntable-1),7, n1) { Cross-IMPs / comparison }
          else  begin
                  n1:=IntToStr(totalpoint[k]);        { Simple Cross-IMPs or Butler}
                  if Length(n1)=1  then  n1:='      '+n1 else
                  if Length(n1)=2  then  n1:='     ' +n1 else
                  if Length(n1)=3  then  n1:='    '  +n1 else
                  if Length(n1)=4  then  n1:='   '   +n1 else
                  if Length(n1)=5  then  n1:='  '    +n1 else
                  if Length(n1)=6  then  n1:=' '     +n1;
                end;
       FormScR1.ScoreGrid1.Cells[i,j]:=n1;
     end;

     S2:
   end;

 totalscoreline;

 if dup.board<>0  then
 begin
   NullRect.Top:=YourRankY;
   NullRect.Left:=YourRankX;
   NullRect.Bottom:=YourRankY;
   NullRect.Right:=YourRankX;
   FormScR1.ScoreGrid1.Selection:=NullRect;
   if YourRankY>13  then  FormScR1.ScoreGrid1.TopRow:=YourRankY-10
                    else  FormScR1.ScoreGrid1.TopRow:=0;
 end else
 begin
   NullRect.Top:=0;
   NullRect.Left:=1;
   NullRect.Bottom:=0;
   NullRect.Right:=1;
   FormScR1.ScoreGrid1.Selection:=NullRect;
   FormScR1.ScoreGrid1.TopRow:=0;
 end;

 if pairmatchtype=0  then  FormScR1.ModeLabel.Caption:=modechar2[2] else
 if pairmatchtype=1  then  FormScR1.ModeLabel.Caption:=modechar2[3];

 if ShowFlag=1  then
 begin
   if StayBottom=1  then  FormScR1.FormStyle:=fsStayOnTop
                    else  FormScR1.FormStyle:=fsNormal;
   FormScR1.WindowState:=wsNormal;
   FormScR1.Show;
 end;
end;

end.