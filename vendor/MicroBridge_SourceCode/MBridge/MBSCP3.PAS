unit MBscP3;

interface

uses
  Windows, SysUtils, Messages, Classes, Graphics, Controls,
  Forms, Dialogs, Grids, StdCtrls, Buttons, ExtCtrls,
  UnitscP3,
  MBglob, MButil;

procedure PrivateScore3(ShowFlag: integer);

implementation

{********************************************************************
 *                                                                  *
 *        Private Score for 3-team match.  You vs. Team B           *
 *                                                                  *
 ********************************************************************}

procedure sclist(ii:integer; var totimpYou, totimpB: integer);
var
 n1:        string;
 signpts,
 totpts,
 jj, i:     integer;
 contractw: char5;

label EXIT;

begin

 if  sby[ii]=4  then
 begin
   if ii<=ndeal  then
   begin
     n1:=IntToStr(BoardNo[ii]);
     if Length(n1)=1  then  n1:=' '+n1;
     FormScP3.ScoreGrid1.Cells[0,ii-1]:=SymVchr[SymbolNo,svul[ii]];
     FormScP3.ScoreGrid1.Cells[1,ii-1]:=n1;
   end else
   begin
     FormScP3.ScoreGrid1.Cells[0,ii-1]:='';
     FormScP3.ScoreGrid1.Cells[1,ii-1]:='';
   end;

   for i:=2 to 15  do  FormScP3.ScoreGrid1.Cells[i,ii-1]:='';
   goto EXIT;
 end;

{***** Your table (current score) *****}

 if  sby[ii]=5
 then  begin
   n1:=IntToStr(BoardNo[ii]);
   if Length(n1)=1  then  n1:=' '+n1;
   FormScP3.ScoreGrid1.Cells[0,ii-1]:=SymVchr[SymbolNo,svul[ii]];
   FormScP3.ScoreGrid1.Cells[1,ii-1]:=n1;
   ConvContractSTtoLocal(scnt[ii],contractw);
   if copy(contractw,5,1)=' '  then  contractw:=' '+copy(contractw,1,4);
   FormScP3.ScoreGrid1.Cells[3,ii-1]:=contractw;
   FormScP3.ScoreGrid1.Cells[4,ii-1]:=' ';
   FormScP3.ScoreGrid1.Cells[5,ii-1]:='  ';
   FormScP3.ScoreGrid1.Cells[6,ii-1]:='  ';
   FormScP3.ScoreGrid1.Cells[7,ii-1]:='    0';
 end else
 begin
   n1:=IntToStr(BoardNo[ii]);
   if Length(n1)=1  then  n1:=' '+n1;
   FormScP3.ScoreGrid1.Cells[0,ii-1]:=SymVchr[SymbolNo,svul[ii]];
   FormScP3.ScoreGrid1.Cells[1,ii-1]:=n1;
   ConvContractSTtoLocal(scnt[ii],contractw);
   if copy(contractw,5,1)=' '  then  contractw:=' '+copy(contractw,1,4);
   FormScP3.ScoreGrid1.Cells[3,ii-1]:=contractw;
   FormScP3.ScoreGrid1.Cells[4,ii-1]:=SymSide[SymbolNo,sby[ii]];

   if smd[ii]>0  then
   begin
     n1:=IntToStr(smd[ii]);
     if Length(n1)=1  then  n1:=' '+n1;
     FormScP3.ScoreGrid1.Cells[5,ii-1]:=n1;
     FormScP3.ScoreGrid1.Cells[6,ii-1]:='  ';
   end  else
   begin
     n1:=IntToStr(-smd[ii]);
     if Length(n1)=1  then  n1:=' '+n1;
     FormScP3.ScoreGrid1.Cells[5,ii-1]:='  ';
     FormScP3.ScoreGrid1.Cells[6,ii-1]:=n1;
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
   FormScP3.ScoreGrid1.Cells[7,ii-1]:=n1;
 end;

{***** Home table of Team B *****}

 if  sbyoldc[ii]=5
 then  begin
   ConvContractSTtoLocal(scntoldc[ii],contractw);
   if copy(contractw,5,1)=' '  then  contractw:=' '+copy(contractw,1,4);
   FormScP3.ScoreGrid1.Cells[ 9,ii-1]:=contractw;
   FormScP3.ScoreGrid1.Cells[10,ii-1]:=' ';
   FormScP3.ScoreGrid1.Cells[11,ii-1]:='  ';
   FormScP3.ScoreGrid1.Cells[12,ii-1]:='  ';
   FormScP3.ScoreGrid1.Cells[13,ii-1]:='    0';
 end else
 begin
   ConvContractSTtoLocal(scntoldc[ii],contractw);
   if copy(contractw,5,1)=' '  then  contractw:=' '+copy(contractw,1,4);
   FormScP3.ScoreGrid1.Cells[ 9,ii-1]:=contractw;
   FormScP3.ScoreGrid1.Cells[10,ii-1]:=SymSide[SymbolNo,sbyoldc[ii]];

   if smdoldc[ii]>0  then
   begin
     n1:=IntToStr(smdoldc[ii]);
     if Length(n1)=1  then  n1:=' '+n1;
     FormScP3.ScoreGrid1.Cells[11,ii-1]:=n1;
     FormScP3.ScoreGrid1.Cells[12,ii-1]:='  ';
   end  else
   begin
     n1:=IntToStr(-smdoldc[ii]);
     if Length(n1)=1  then  n1:=' '+n1;
     FormScP3.ScoreGrid1.Cells[11,ii-1]:='  ';
     FormScP3.ScoreGrid1.Cells[12,ii-1]:=n1;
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
   FormScP3.ScoreGrid1.Cells[13,ii-1]:=n1;
 end;

{***** IMP score *****}

 getimp(spts[ii], sptsoldc[ii], signpts, totpts, jj);
 if (person1 div 2) = 0  then
 begin
   if  signpts=1  then  totimpYou := totimpYou + jj
                  else  totimpB   := totimpB   + jj;
   n1:=IntToStr(signpts*jj);
   if Length(n1)=1  then  n1:='  '+n1 else
   if Length(n1)=2  then  n1:=' ' +n1;
 end else
 begin
   if  signpts=1  then  totimpB   := totimpB   + jj
                  else  totimpYou := totimpYou + jj;
   n1:=IntToStr(-signpts*jj);
   if Length(n1)=1  then  n1:='  '+n1 else
   if Length(n1)=2  then  n1:=' ' +n1;
 end;
 FormScP3.ScoreGrid1.Cells[15,ii-1]:=n1;

 EXIT:
end; {sclist}


procedure PrivateScore3(ShowFlag: integer);

var
 n1, n2:  string;
 totimpYou, totimpB, ii:  integer;
 NullRect:  TGridRect;

begin

 totimpYou:=0;
 totimpB  :=0;
 for  ii := 1 to 32 do  sclist(ii, totimpYou, totimpB);

 if (person1 div 2) = 0 then
 begin
   FormScP3.SideLabel1.Caption  :='  '+SymNS[SymbolNo,1]+'-'+SymNS[SymbolNo,2];
   FormScP3.SideLabel2.Caption  :='  '+SymNS[SymbolNo,1]+'-'+SymNS[SymbolNo,2];
 end else
 begin
   FormScP3.SideLabel1.Caption  :='  '+SymEW[SymbolNo,1]+'-'+SymEW[SymbolNo,2];
   FormScP3.SideLabel2.Caption  :='  '+SymEW[SymbolNo,1]+'-'+SymEW[SymbolNo,2];
 end;  

 n1:=IntToStr(totimpYou);
 if Length(n1)=1  then  n1:='  '+n1 else
 if Length(n1)=2  then  n1:=' ' +n1;
 n2:=IntToStr(totimpB);
 if Length(n2)=1  then  n2:='  '+n2 else
 if Length(n2)=2  then  n2:=' ' +n2;
 FormScP3.LabelTotalIMP.Caption:=n1+' - '+n2;

 if ShowFlag=1  then
 begin
   NullRect.Top:=0;
   NullRect.Left:=0;
   NullRect.Bottom:=0;
   NullRect.Right:=0;
   FormScP3.ScoreGrid1.Selection:=NullRect;
   FormScP3.ScoreGrid1.TopRow:=0;
   if StayBottom=1  then  FormScP3.FormStyle:=fsStayOnTop
                    else  FormScP3.FormStyle:=fsNormal;
   FormScP3.WindowState:=wsNormal;
   FormScP3.Show;
 end;
end;

end.