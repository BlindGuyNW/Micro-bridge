unit MBscO1;

interface

uses
  Windows, SysUtils, Messages, Classes, Graphics, Controls,
  Forms, Dialogs, Grids, StdCtrls, Buttons, ExtCtrls,
  UnitscO1,
  MBglob, MButil;

procedure OriginalScore1(ShowFlag: integer);

implementation

{********************************************************************
 *                                                                  *
 *        Original Score for 3-team match.  Team A vs. Team B       *
 *                                                                  *
 ********************************************************************}

procedure sclist(ii:integer; var totimpA, totimpB: integer);
var
 n1:         string;
 signpts,
 totpts,
 jj, i:      integer;
 contractw:  char5;

label EXIT;

begin

 if  sbyold[ii]=4  then
 begin
   for i:=0 to 15  do  FormScO1.ScoreGrid1.Cells[i,ii-1]:='';
   goto EXIT;
 end;

{***** Your table (current score) *****}

 if  sbyold[ii]=5
 then  begin
   n1:=IntToStr(BoardNo[ii]);
   if Length(n1)=1  then  n1:=' '+n1;
   FormScO1.ScoreGrid1.Cells[0,ii-1]:=SymVchr[SymbolNo,svul[ii]];
   FormScO1.ScoreGrid1.Cells[1,ii-1]:=n1;
   ConvContractSTtoLocal(scntold[ii],contractw);
   if copy(contractw,5,1)=' '  then  contractw:=' '+copy(contractw,1,4);
   FormScO1.ScoreGrid1.Cells[3,ii-1]:=contractw;
   FormScO1.ScoreGrid1.Cells[4,ii-1]:=' ';
   FormScO1.ScoreGrid1.Cells[5,ii-1]:='  ';
   FormScO1.ScoreGrid1.Cells[6,ii-1]:='  ';
   FormScO1.ScoreGrid1.Cells[7,ii-1]:='    0';
 end else
 begin
   n1:=IntToStr(BoardNo[ii]);
   if Length(n1)=1  then  n1:=' '+n1;
   FormScO1.ScoreGrid1.Cells[0,ii-1]:=SymVchr[SymbolNo,svul[ii]];
   FormScO1.ScoreGrid1.Cells[1,ii-1]:=n1;
   ConvContractSTtoLocal(scntold[ii],contractw);
   if copy(contractw,5,1)=' '  then  contractw:=' '+copy(contractw,1,4);
   FormScO1.ScoreGrid1.Cells[3,ii-1]:=contractw;
   FormScO1.ScoreGrid1.Cells[4,ii-1]:=SymSide[SymbolNo,sbyold[ii]];

   if smdold[ii]>0  then
   begin
     n1:=IntToStr(smdold[ii]);
     if Length(n1)=1  then  n1:=' '+n1;
     FormScO1.ScoreGrid1.Cells[5,ii-1]:=n1;
     FormScO1.ScoreGrid1.Cells[6,ii-1]:='  ';
   end  else
   begin
     n1:=IntToStr(-smdold[ii]);
     if Length(n1)=1  then  n1:=' '+n1;
     FormScO1.ScoreGrid1.Cells[5,ii-1]:='  ';
     FormScO1.ScoreGrid1.Cells[6,ii-1]:=n1;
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
   FormScO1.ScoreGrid1.Cells[7,ii-1]:=n1;
 end;

{***** Home table of Team A *****}

 if  sbyoldc[ii]=5
 then  begin
   ConvContractSTtoLocal(scntoldc[ii],contractw);
   if copy(contractw,5,1)=' '  then  contractw:=' '+copy(contractw,1,4);
   FormScO1.ScoreGrid1.Cells[ 9,ii-1]:=contractw;
   FormScO1.ScoreGrid1.Cells[10,ii-1]:=' ';
   FormScO1.ScoreGrid1.Cells[11,ii-1]:='  ';
   FormScO1.ScoreGrid1.Cells[12,ii-1]:='  ';
   FormScO1.ScoreGrid1.Cells[13,ii-1]:='    0';
 end else
 begin
   ConvContractSTtoLocal(scntoldc[ii],contractw);
   if copy(contractw,5,1)=' '  then  contractw:=' '+copy(contractw,1,4);
   FormScO1.ScoreGrid1.Cells[ 9,ii-1]:=contractw;
   FormScO1.ScoreGrid1.Cells[10,ii-1]:=SymSide[SymbolNo,sbyoldc[ii]];

   if smdoldc[ii]>0  then
   begin
     n1:=IntToStr(smdoldc[ii]);
     if Length(n1)=1  then  n1:=' '+n1;
     FormScO1.ScoreGrid1.Cells[11,ii-1]:=n1;
     FormScO1.ScoreGrid1.Cells[12,ii-1]:='  ';
   end  else
   begin
     n1:=IntToStr(-smdoldc[ii]);
     if Length(n1)=1  then  n1:=' '+n1;
     FormScO1.ScoreGrid1.Cells[11,ii-1]:='  ';
     FormScO1.ScoreGrid1.Cells[12,ii-1]:=n1;
   end;

   if (person1 div 2) = 0  then  begin
                                   n1:=IntToStr(sptsoldc[ii]);
                                   if Length(n1)=1  then  n1:='    '+n1 else
                                   if Length(n1)=2  then  n1:='   ' +n1 else
                                   if Length(n1)=3  then  n1:='  '  +n1 else
                                   if Length(n1)=4  then  n1:=' '   +n1;
                                 end
                           else  begin
                                   n1:=IntToStr(-sptsoldc[ii]);
                                   if Length(n1)=1  then  n1:='    '+n1 else
                                   if Length(n1)=2  then  n1:='   ' +n1 else
                                   if Length(n1)=3  then  n1:='  '  +n1 else
                                   if Length(n1)=4  then  n1:=' '   +n1;
                                 end;
   FormScO1.ScoreGrid1.Cells[13,ii-1]:=n1;
 end;

{***** IMP score *****}

 getimp(sptsold[ii], sptsoldc[ii], signpts, totpts, jj);
 if  signpts=1  then  totimpA   := totimpA + jj
                else  totimpB   := totimpB + jj;

 if (person1 div 2) = 0  then  begin
                                 n1:=IntToStr(signpts*jj);
                                 if Length(n1)=1  then  n1:='  '+n1 else
                                 if Length(n1)=2  then  n1:=' ' +n1;
                               end
                         else  begin
                                 n1:=IntToStr(-signpts*jj);
                                 if Length(n1)=1  then  n1:='  '+n1 else
                                 if Length(n1)=2  then  n1:=' ' +n1;
                               end;
 FormScO1.ScoreGrid1.Cells[15,ii-1]:=n1;

 EXIT:
end; {sclist}


procedure OriginalScore1(ShowFlag: integer);

var
 NullRect:  TGridRect;
 n1, n2:  string;
 totimpA, totimpB, ii:  integer;

begin

 totimpA :=0;
 totimpB :=0;
 for  ii := 1 to 32 do  sclist(ii, totimpA, totimpB);

 if (person1 div 2) = 0 then
 begin
   FormScO1.SideLabel1.Caption  :='  '+SymNS[SymbolNo,1]+'-'+SymNS[SymbolNo,2];
   FormScO1.SideLabel2.Caption  :='  '+SymNS[SymbolNo,1]+'-'+SymNS[SymbolNo,2];
 end else
 begin
   FormScO1.SideLabel1.Caption  :='  '+SymEW[SymbolNo,1]+'-'+SymEW[SymbolNo,2];
   FormScO1.SideLabel2.Caption  :='  '+SymEW[SymbolNo,1]+'-'+SymEW[SymbolNo,2];
 end;

 n1:=IntToStr(totimpA);
 if Length(n1)=1  then  n1:='  '+n1 else
 if Length(n1)=2  then  n1:=' ' +n1;
 n2:=IntToStr(totimpB);
 if Length(n2)=1  then  n2:='  '+n2 else
 if Length(n2)=2  then  n2:=' ' +n2;
 FormScO1.LabelTotalIMP.Caption:=n1+' - '+n2;

 if ShowFlag=1  then
 begin
   NullRect.Top:=0;
   NullRect.Left:=0;
   NullRect.Bottom:=0;
   NullRect.Right:=0;
   FormScO1.ScoreGrid1.Selection:=NullRect;
   FormScO1.ScoreGrid1.TopRow:=0;
   if StayBottom=1  then  FormScO1.FormStyle:=fsStayOnTop
                    else  FormScO1.FormStyle:=fsNormal;
   FormScO1.WindowState:=wsNormal;
   FormScO1.Show;
 end;
end;

end.