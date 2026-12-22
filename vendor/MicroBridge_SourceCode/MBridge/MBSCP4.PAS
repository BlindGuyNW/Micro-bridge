unit MBscP4;

interface

uses
  Windows, SysUtils, Messages, Classes, Graphics, Controls,
  Forms, Dialogs, Grids, StdCtrls, Buttons, ExtCtrls,
  UnitscP4,
  MBglob, MButil;

procedure PrivateScore4(ShowFlag: integer);

implementation

{********************************************************************
 *                                                                  *
 *     If teamfilemode=1 or PBNmode=3                               *
 *        Private Score for 3-team match.  You vs. Team A and B     *
 *                                                                  *
 ********************************************************************}

procedure sclist(ii:integer; var totimpYouA, totimpA, 
                                 totimpYouB, totimpB: integer);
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
     FormScP4.ScoreGrid1.Cells[0,ii-1]:=SymVchr[SymbolNo,svul[ii]];
     FormScP4.ScoreGrid1.Cells[1,ii-1]:=n1;
   end else
   begin
     FormScP4.ScoreGrid1.Cells[0,ii-1]:='';
     FormScP4.ScoreGrid1.Cells[1,ii-1]:='';
   end;

   for i:=2 to 23  do  FormScP4.ScoreGrid1.Cells[i,ii-1]:='';
   goto EXIT;
 end;

{***** Your table (current score) *****}

 if  sby[ii]=5
 then  begin
   n1:=IntToStr(BoardNo[ii]);
   if Length(n1)=1  then  n1:=' '+n1;
   FormScP4.ScoreGrid1.Cells[0,ii-1]:=SymVchr[SymbolNo,svul[ii]];
   FormScP4.ScoreGrid1.Cells[1,ii-1]:=n1;
   ConvContractSTtoLocal(scnt[ii],contractw);
   if copy(contractw,5,1)=' '  then  contractw:=' '+copy(contractw,1,4);
   FormScP4.ScoreGrid1.Cells[3,ii-1]:=contractw;
   FormScP4.ScoreGrid1.Cells[4,ii-1]:=' ';
   FormScP4.ScoreGrid1.Cells[5,ii-1]:='  ';
   FormScP4.ScoreGrid1.Cells[6,ii-1]:='  ';
   FormScP4.ScoreGrid1.Cells[7,ii-1]:='    0';
 end else
 begin
   n1:=IntToStr(BoardNo[ii]);
   if Length(n1)=1  then  n1:=' '+n1;
   FormScP4.ScoreGrid1.Cells[0,ii-1]:=SymVchr[SymbolNo,svul[ii]];
   FormScP4.ScoreGrid1.Cells[1,ii-1]:=n1;
   ConvContractSTtoLocal(scnt[ii],contractw);
   if copy(contractw,5,1)=' '  then  contractw:=' '+copy(contractw,1,4);
   FormScP4.ScoreGrid1.Cells[3,ii-1]:=contractw;
   FormScP4.ScoreGrid1.Cells[4,ii-1]:=SymSide[SymbolNo,sby[ii]];

   if smd[ii]>0  then
   begin
     n1:=IntToStr(smd[ii]);
     if Length(n1)=1  then  n1:=' '+n1;
     FormScP4.ScoreGrid1.Cells[5,ii-1]:=n1;
     FormScP4.ScoreGrid1.Cells[6,ii-1]:='  ';
   end  else
   begin
     n1:=IntToStr(-smd[ii]);
     if Length(n1)=1  then  n1:=' '+n1;
     FormScP4.ScoreGrid1.Cells[5,ii-1]:='  ';
     FormScP4.ScoreGrid1.Cells[6,ii-1]:=n1;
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
   FormScP4.ScoreGrid1.Cells[7,ii-1]:=n1;
 end;

{***** Home table of Team A *****}

 if  sbyold[ii]=5  then
 begin
   ConvContractSTtoLocal(scntold[ii],contractw);
   if copy(contractw,5,1)=' '  then  contractw:=' '+copy(contractw,1,4);
   FormScP4.ScoreGrid1.Cells[ 9,ii-1]:=contractw;
   FormScP4.ScoreGrid1.Cells[10,ii-1]:=' ';
   FormScP4.ScoreGrid1.Cells[11,ii-1]:='  ';
   FormScP4.ScoreGrid1.Cells[12,ii-1]:='  ';
   FormScP4.ScoreGrid1.Cells[13,ii-1]:='    0';
 end else
 begin
   ConvContractSTtoLocal(scntold[ii],contractw);
   if copy(contractw,5,1)=' '  then  contractw:=' '+copy(contractw,1,4);
   FormScP4.ScoreGrid1.Cells[ 9,ii-1]:=contractw;
   FormScP4.ScoreGrid1.Cells[10,ii-1]:=SymSide[SymbolNo,sbyold[ii]];

   if smdold[ii]>0  then
   begin
     n1:=IntToStr(smdold[ii]);
     if Length(n1)=1  then  n1:=' '+n1;
     FormScP4.ScoreGrid1.Cells[11,ii-1]:=n1;
     FormScP4.ScoreGrid1.Cells[12,ii-1]:='  ';
   end  else
   begin
     n1:=IntToStr(-smdold[ii]);
     if Length(n1)=1  then  n1:=' '+n1;
     FormScP4.ScoreGrid1.Cells[11,ii-1]:='  ';
     FormScP4.ScoreGrid1.Cells[12,ii-1]:=n1;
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
   FormScP4.ScoreGrid1.Cells[13,ii-1]:=n1;
 end;

{***** IMP score A *****}

 getimp(spts[ii], sptsold[ii], signpts, totpts, jj);
 if (person1 div 2) = 0  then
 begin
   if  signpts=1  then  totimpYouA := totimpYouA + jj
                  else  totimpA    := totimpA    + jj;
   n1:=IntToStr(signpts*jj);
   if Length(n1)=1  then  n1:='  '+n1 else
   if Length(n1)=2  then  n1:=' ' +n1;
 end else
 begin
   if  signpts=1  then  totimpA    := totimpA    + jj
                  else  totimpYouA := totimpYouA + jj;
   n1:=IntToStr(-signpts*jj);
   if Length(n1)=1  then  n1:='  '+n1 else
   if Length(n1)=2  then  n1:=' ' +n1;
 end;
 FormScP4.ScoreGrid1.Cells[15,ii-1]:=n1;

{***** Home table of Team B *****}

 if  sbyoldc[ii]=5
 then  begin
   ConvContractSTtoLocal(scntoldc[ii],contractw);
   if copy(contractw,5,1)=' '  then  contractw:=' '+copy(contractw,1,4);
   FormScP4.ScoreGrid1.Cells[17,ii-1]:=contractw;
   FormScP4.ScoreGrid1.Cells[18,ii-1]:=' ';
   FormScP4.ScoreGrid1.Cells[19,ii-1]:='  ';
   FormScP4.ScoreGrid1.Cells[20,ii-1]:='  ';
   FormScP4.ScoreGrid1.Cells[21,ii-1]:='    0';
 end else
 begin
   ConvContractSTtoLocal(scntoldc[ii],contractw);
   if copy(contractw,5,1)=' '  then  contractw:=' '+copy(contractw,1,4);
   FormScP4.ScoreGrid1.Cells[17,ii-1]:=contractw;
   FormScP4.ScoreGrid1.Cells[18,ii-1]:=SymSide[SymbolNo,sbyoldc[ii]];

   if smdoldc[ii]>0  then
   begin
     n1:=IntToStr(smdoldc[ii]);
     if Length(n1)=1  then  n1:=' '+n1;
     FormScP4.ScoreGrid1.Cells[19,ii-1]:=n1;
     FormScP4.ScoreGrid1.Cells[20,ii-1]:='  ';
   end  else
   begin
     n1:=IntToStr(-smdoldc[ii]);
     if Length(n1)=1  then  n1:=' '+n1;
     FormScP4.ScoreGrid1.Cells[19,ii-1]:='  ';
     FormScP4.ScoreGrid1.Cells[20,ii-1]:=n1;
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
   FormScP4.ScoreGrid1.Cells[21,ii-1]:=n1;
 end;

{***** IMP score B *****}

 getimp(spts[ii], sptsoldc[ii], signpts, totpts, jj);
 if (person1 div 2) = 0  then
 begin
   if  signpts=1  then  totimpYouB := totimpYouB + jj
                  else  totimpB    := totimpB    + jj;
   n1:=IntToStr(signpts*jj);
   if Length(n1)=1  then  n1:='  '+n1 else
   if Length(n1)=2  then  n1:=' ' +n1;
 end else
 begin
   if  signpts=1  then  totimpB    := totimpB    + jj
                  else  totimpYouB := totimpYouB + jj;
   n1:=IntToStr(-signpts*jj);
   if Length(n1)=1  then  n1:='  '+n1 else
   if Length(n1)=2  then  n1:=' ' +n1;
 end;
 FormScP4.ScoreGrid1.Cells[23,ii-1]:=n1;

 EXIT:
end; {sclist}


procedure PrivateScore4(ShowFlag: integer);

var
 n1, n2:  string;
 totimpYouA, totimpA,
 totimpYouB, totimpB, ii:  integer;
 NullRect:  TGridRect;

begin

 totimpYouA:=0;
 totimpA  :=0;
 totimpYouB:=0;
 totimpB  :=0;
 for  ii := 1 to 32 do  sclist(ii, totimpYouA, totimpA, totimpYouB, totimpB);

 if (person1 div 2) = 0 then
 begin
   FormScP4.SideLabel1.Caption  :='  '+SymNS[SymbolNo,1]+'-'+SymNS[SymbolNo,2];
   FormScP4.SideLabel2.Caption  :='  '+SymNS[SymbolNo,1]+'-'+SymNS[SymbolNo,2];
   FormScP4.SideLabel3.Caption  :='  '+SymNS[SymbolNo,1]+'-'+SymNS[SymbolNo,2];
 end else
 begin
   FormScP4.SideLabel1.Caption  :='  '+SymEW[SymbolNo,1]+'-'+SymEW[SymbolNo,2];
   FormScP4.SideLabel2.Caption  :='  '+SymEW[SymbolNo,1]+'-'+SymEW[SymbolNo,2];
   FormScP4.SideLabel3.Caption  :='  '+SymEW[SymbolNo,1]+'-'+SymEW[SymbolNo,2];
 end;

 n1:=IntToStr(totimpYouA);
 if Length(n1)=1  then  n1:='  '+n1 else
 if Length(n1)=2  then  n1:=' ' +n1;
 n2:=IntToStr(totimpA);
 if Length(n2)=1  then  n2:='  '+n2 else
 if Length(n2)=2  then  n2:=' ' +n2;
 FormScP4.LabelTotalIMPA.Caption:=n1+' -'+n2;

 n1:=IntToStr(totimpYouB);
 if Length(n1)=1  then  n1:='  '+n1 else
 if Length(n1)=2  then  n1:=' ' +n1;
 n2:=IntToStr(totimpB);
 if Length(n2)=1  then  n2:='  '+n2 else
 if Length(n2)=2  then  n2:=' ' +n2;
 FormScP4.LabelTotalIMPB.Caption:=n1+' -'+n2;

 if ShowFlag=1  then
 begin
   NullRect.Top:=0;
   NullRect.Left:=0;
   NullRect.Bottom:=0;
   NullRect.Right:=0;
   FormScP4.ScoreGrid1.Selection:=NullRect;
   FormScP4.ScoreGrid1.TopRow:=0;
   if StayBottom=1  then  FormScP4.FormStyle:=fsStayOnTop
                    else  FormScP4.FormStyle:=fsNormal;
   FormScP4.WindowState:=wsNormal;
   FormScP4.Show;
 end;
end;

end.