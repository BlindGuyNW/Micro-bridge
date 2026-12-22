unit MButil;

interface

uses
  Windows, SysUtils, Messages, Classes, Graphics, Controls,
  Forms, Dialogs, Printers,
  MBglob, MBdisp, UnitFop1, asmGlob;

procedure WaitNmsec(N: integer);
procedure bidload(a: char255;  var iseg: BidTableType);
procedure tabcon(var a: char255);
procedure geteffchar(a: char255; var b: char255);
procedure getrseed(var rseed1, rseed2:  integer; var rseed:  longint);
procedure SetPlevel(plevel, declsflag: integer);

function  ExtractFileBody( var fname: char255 ): string;
procedure fileextension(a: char255;  var filename, dirpath: char255;
                        var extension: char4);
procedure readtextfile(var flag:  char1; var tbuff:  char255;
                        var readfile: text);
function  CopyFile(inName, outName: string): Boolean;
procedure setplayer;
procedure dummychange;
procedure getimp(spts, sptsold: integer;  var signpts, totpts, imp: integer);
procedure getduprecord;
procedure UpdateClosedRoomResults;

procedure thinkingon;
procedure thinkingoff;
procedure HeaderOfPrint(var lst: text; indent, stitle: string);
procedure HeaderOfHandPrint(var lst: text; indent, stitle: string);
procedure HeaderOfList(var lst: text; indent: string);
function  Open3File(var lst: text; var fname: char255; ftype: integer): integer;
procedure SaveLastHandRecord;
procedure savescore;
procedure savescore2team;
procedure RealTo2DecimalStr(r: real; width: integer; var OutStr: string);

procedure StartNextBoard;
procedure HandExpose;
procedure StartNextSession1;
procedure StartNextSession2;
procedure MainMenuDisabled;
procedure MainMenuEnabled;
procedure ClearButton;

procedure  handload(inname: char255; var BoardNo: int32;
                    memoflag, destflag: integer);
procedure  ConvertHand(handBin: handBintype; var hand: HandType);
procedure  savehand(a: char255; markboard, BoardNo, BoardNoBase: int32;
                    base, renum: integer);

procedure  ConvContractSTtoLocal(contractST: char4; var contractL: char5);

procedure  SaveHandRecords(var lst: text; indent: string; ii: integer);
procedure  PrintHands(var lst: text; indent: string; j1, j2, j3: integer);
procedure  LoadHandRecords(inname: char255);

implementation

procedure WaitNmsec(N: integer);     {*** Interrupted Mode ***}
var
 t:   real;
 Start, Present:  TDateTime;
begin
 t:=0.0000000115741*N;          {Timer Accuracy: 60msec on Win 95/98/Me}
                                {                10msec on Win NT/2000/XP}
 Start  :=Now;
 AppProcessMessages:=True;
 Application.ProcessMessages;
 AppProcessMessages:=False;
 Present:=Now;
 while Present-Start<t do
 begin
   AppProcessMessages:=True;
   Application.ProcessMessages;
   AppProcessMessages:=False;
   Present:=Now;
 end;
end;

{********** Bidding table data loader **********}

procedure  bidload(a: char255;  var iseg: BidTableType);

var
  nrec:                   integer;
  bfile:                  file;

label  EXIT;

begin
  AssignFile(bfile,a);
  {$I-}
  Reset(bfile);
  {$I+}
  if  ioresult<>0
  then begin
         err:=1;
         errMessage:=v2+a+v4;
         goto EXIT;
       end;

  nrec := filesize(bfile);
  blockread(bfile, iseg, nrec);
  CloseFile(bfile);

  EXIT:
end;


{ ********** convert tab code ******** }

procedure  tabcon(var a: char255);
const
 space:  array[1..8] of string = (' ', '  ', '   ', '    ', '     ',
                                  '      ', '       ', '        ' );
var
 b:  string;
 c:  string;
 i, j:  integer;

begin
 b := '';
 j := 1;
 i := 0;

 while  not ((i=255) or (copy(a,i+1,1)='')) do
 begin
   i := i + 1;
   c := copy(a,i,1);
   if  c<>chr(9)  then  begin b := b + c;  j := j + 1  end
                  else  begin b := b + space[ 8 - ((j-1) mod 8) ];
                              j := j +        8 - ((j-1) mod 8);
                        end;
 end;
 a := b;
end;

{***** get non blank string ****}

procedure geteffchar(a: char255; var b: char255);
var
 i,j:     integer;

label  G1, G2, EXIT;

begin
 for i:=1 to length(a) do
   if a[i]<>' '  then  goto G1;
 b:='';
 goto EXIT;

 G1:
 for j:=length(a) downto 1 do
   if a[j]<>' '  then  goto G2;
 b:='';
 goto EXIT;

 G2:
 b:=copy(a,i,j-i+1);

 EXIT:
end;

{********** Get random seed number **********}

procedure  getrseed(var rseed1, rseed2:  integer; var rseed:  longint);

var
  Present:  TDateTime;

  Year, Day, Month,
  Hour, Min, Sec, MSec:      word;

  YearL, DayL, MonthL,
  HourL, MinL, SecL, MSecL:  longint;

begin

  Present:=Now;
  DecodeDate(Present, Year, Month, Day);
  DecodeTime(Present, Hour, Min, Sec, MSec);

  YearL :=Year;
  DayL  :=Day;
  MonthL:=Month;
  HourL :=Hour;
  MinL  :=Min;
  SecL  :=Sec;
  MSecL :=MSec;

  rseed  := MinL*3*60*24*12*10*32 + (YearL mod 3)*60*24*12*10*32 + SecL*24*12*10*32
            + HourL*12*10*32 + (MonthL-1)*10*32 + (MSecL mod 10)*32 + DayL;

  rseed1 := rseed shr 15;
  rseed2 := rseed and $7FFF;
  if (rseed1=0)  then  rseed1:=4321;
  if (rseed2=0)  then  rseed1:=8765;
end; {getrseed}

{********** Set plevel data to machine code **********}

procedure SetPlevel(plevel, declsflag: integer);
var
 i:  integer;
begin
  if declsflag=1  then  { Search Depth for Declarer's Play }
  begin
    for i := 0 to 12 do
    begin
      NSRT_[i,0]:= depthtbl[depthtypeTDeclarer[plevel],2*i  ] and $FF;
      NSRT_[i,1]:= depthtbl[depthtypeTDeclarer[plevel],2*i  ] shr 8;
      NSRT_[i,2]:= depthtbl[depthtypeTDeclarer[plevel],2*i+1] and $FF;
      NSRT_[i,3]:= depthtbl[depthtypeTDeclarer[plevel],2*i+1] shr 8;
    end;

    for i := 0 to 12 do
    begin
      NSRN_[i,0]:= depthtbl[depthtypeNDeclarer[plevel],2*i  ] and $FF;
      NSRN_[i,1]:= depthtbl[depthtypeNDeclarer[plevel],2*i  ] shr 8;
      NSRN_[i,2]:= depthtbl[depthtypeNDeclarer[plevel],2*i+1] and $FF;
      NSRN_[i,3]:= depthtbl[depthtypeNDeclarer[plevel],2*i+1] shr 8;
    end;
    SRCHBOTM_ := lastdepthDeclarer[plevel]-1;
  end else
  begin
    for i := 0 to 12 do  { Search Depth for Defender's Play }
    begin
      NSRT_[i,0]:= depthtbl[depthtypeTDefense[plevel],2*i  ] and $FF;
      NSRT_[i,1]:= depthtbl[depthtypeTDefense[plevel],2*i  ] shr 8;
      NSRT_[i,2]:= depthtbl[depthtypeTDefense[plevel],2*i+1] and $FF;
      NSRT_[i,3]:= depthtbl[depthtypeTDefense[plevel],2*i+1] shr 8;
    end;

    for i := 0 to 12 do
    begin
      NSRN_[i,0]:= depthtbl[depthtypeNDefense[plevel],2*i  ] and $FF;
      NSRN_[i,1]:= depthtbl[depthtypeNDefense[plevel],2*i  ] shr 8;
      NSRN_[i,2]:= depthtbl[depthtypeNDefense[plevel],2*i+1] and $FF;
      NSRN_[i,3]:= depthtbl[depthtypeNDefense[plevel],2*i+1] shr 8;
    end;
    SRCHBOTM_ := lastdepthDefense[plevel]-1;
  end;

  PLEVELS_  := plevel;
  NSAMPLEB_ := nsampleb[plevel];
  BIDDEPTH_ := biddepth[plevel];
  LIMITB_   := limitb[plevel];
  LIMITP_   := limitp[plevel];

  NSAMPLEP_ := Nsamplep[plevel];
  NSAMPLE1_ := Nsample1[plevel];
  NSAMPLE2_ := Nsample2[plevel];
  NSAMPLE3_ := Nsample3[plevel];
  NSAMPLE4_ := Nsample4[plevel];
  NSAMPLE5_ := Nsample5[plevel];
  NSAMPLE6_ := Nsample6[plevel];
  NSAMPLEL_ := sampleL [plevel];
  TSAMPLEP_ := Tsamplep[plevel];
  TSAMPLE1_ := Tsample1[plevel];
  TSAMPLE2_ := Tsample2[plevel];
  TSAMPLE3_ := Tsample3[plevel];
  TSAMPLE4_ := Tsample4[plevel];
  TSAMPLE5_ := Tsample5[plevel];
  TSAMPLE6_ := Tsample6[plevel];
  TSAMPLEL_ := sampleL [plevel];
  DSD4_     := DynamicSearchDepth4[plevel];

  NMEXPECT_ := Nmexpect[plevel];
  NMBRANCH_ := mbranch [plevel];
  TMEXPECT_ := Tmexpect[plevel];
  TMBRANCH_ := mbranch [plevel];
end; {SetPlevel}

{********** Extract File Name Body **********}

function ExtractFileBody( var fname: char255 ): string;
var
 i:  integer;
label
 EXIT;
begin
 for i:=length(fname) downto 1 do
   if fname[i]='.'  then
   begin
    ExtractFileBody:=copy(fname,1,i-1);
    goto EXIT;
   end; 
 EXIT:
end;

{***** Get filename, dirpath and extension of a  *****}

procedure  fileextension(a: char255;  var filename, dirpath: char255;
                         var extension: char4);

var
  i, j, la:           integer;

label
  F1, F2, EXIT;

begin
 for i := 1 to length(a) do
  if copy(a,length(a)-i+1,1)<>' '  then
  begin
   la:=length(a)-i+1;
   goto F1;
  end;
 la:=0;

 F1:
 for i := 1 to la do
  if (copy(a,la-i+1,1)=':') or (copy(a,la-i+1,1)='\')  then
  begin
   dirpath:=copy(a,1,la-i+1);
   goto F2;
  end;
 dirpath:='';
 i := la + 1;

 F2:
 for j := la-i+2 to la do
  if copy(a,j,1)='.'    then
  begin
   filename :=copy(a,1,j-1);
   extension:=copy(a,j,la);
   goto EXIT;
  end;

 filename :=copy(a,1,la);
 extension:='';
 EXIT:
end;

{***** Read text file and convert tab code *****}

procedure readtextfile(var flag:  char1; var tbuff:  char255;
                       var readfile: text);

label REP;
 
begin
 REP:
 readln(readfile, tbuff);
 tabcon(tbuff);
 flag :=copy(tbuff+z384,8,1);
 tbuff:=copy(tbuff,9,119);
 if (flag='*') and (not eof(readfile))  then  goto REP;
end;

{********** Copy infile to outfile **********}

function  CopyFile(inName, outName: string): Boolean;
var
 infile, outfile:  TextFile;
label
 EXIT;
begin
 {$I-}
 AssignFile(infile,inName);
 Reset(infile);
 {$I+}
 if ioresult<>0 then
 begin
  CopyFile:=False;
  goto EXIT;
 end;

 {$I-}
 AssignFile(outfile,outName);
 WaitNmsec(IODelay);
 Rewrite(outfile);
 {$I+}
 if ioresult<>0 then
 begin
   CopyFile:=False;
   CloseFile(infile);
   goto EXIT;
 end;

 while not eof(infile)  do
 begin
   readln(infile, tbuff);
   writeln(outfile, tbuff);
 end;
 CloseFile(infile);
 CloseFile(outfile);
 CopyFile:=True;

 EXIT:
end;

{********** setplayer **********}

procedure  setplayer;
begin
 if (pmode = 1) or (pmode = 4)  then
 begin
   player[0] := 0;  player[1] := 0;
   player[2] := 0;  player[3] := 0;
   player[person1] := 1;
 end;
end;

procedure dummychange;
begin
  ClearHand;
  if TakeDeclsSeat=1  then
  begin
    if person1=0  then  person1:=1  else
    if person1=1  then  person1:=0  else
    if person1=2  then  person1:=3  else
    if person1=3  then  person1:=2;
    setplayer;
    DisplaySide;
  end else
  begin
    if  dummychangeflag=0  then
    begin
      if person1=0  then  player[1]:=1  else
      if person1=1  then  player[0]:=1  else
      if person1=2  then  player[3]:=1  else
      if person1=3  then  player[2]:=1;
      pmode:=3;
    end else
    begin
      if person1=0  then  player[1]:=0  else
      if person1=1  then  player[0]:=0  else
      if person1=2  then  player[3]:=0  else
      if person1=3  then  player[2]:=0;
      pmode:=1;
      DisplayMode;
    end;
  end;
end; {dummychange}

procedure getimp(spts, sptsold: integer;  var signpts, totpts, imp: integer);
var
i:     integer;
label EXIT;

begin
 totpts := spts - sptsold;
 if  totpts >= 0   then  signpts := 1
                   else  begin signpts := -1;  totpts := -totpts; end;
 for  i := 0 to 24 do
   if  totpts < imps[i]   then  goto EXIT;
 i:=24;

 EXIT:
 imp:=i;
end;

procedure getduprecord;

var
 ntablew:   longint;
 i:         integer;

label EXIT;

begin
  if pairfilemode=1  then
  begin
   dup.board:=0;
   dup.cmp  :=0;
   for i:=1 to ndeal do
    if sby[i]<>4  then  begin
                         dup.board:=dup.board+1;
                         dup.cmp  :=dup.cmp+simpscore[i];
                        end;
   if pairmatchtype=0 then begin
                            ntablew :=ntable;
                            dup.cave:=(ntablew-1)*5*dup.board;
                            dup.tave:=(ntablew-1)*5*ndeal;
                           end
                      else begin
                            dup.cave:=0;
                            dup.tave:=0;
                           end;
   if (person1 div 2)<>0
      then  dup.cmp:=2*dup.cave-dup.cmp;

   if (npair=0) or (pairmatchtype=2)  then
   begin
    dup.ctop:=0;  dup.tmp:=0;  dup.rank:=0;
   end else
   begin
    if dup.board=0  then  dup.tmp:=0
                    else  dup.tmp:=round(dup.cmp*(ndeal/dup.board));
{    if pairmatchtype=0  then
       dup.tmp:=round(dup.tmp/5)*5;    @@@@@@@@@@ }
    dup.ctop:=round(totalpoint[1]*(dup.board/ndeal));
{    if pairmatchtype=0  then
       dup.ctop:=round(dup.ctop/5)*5;  @@@@@@@@@@ }
    for i:=1 to npair do
    begin
      dup.rank:=i;
      if dup.tmp>=totalpoint[dup.rank]  then  goto EXIT;
    end;
    dup.rank:=npair+1;
   end;
  end;
EXIT:
end;

procedure  UpdateClosedRoomResults;
var
 f:          TextFile;
 a:          string;
 n1:         char255;
 i, err:     integer;
 ErrMode:    word;

label  EXIT;

begin
  ErrMode:=SetErrorMode(1); {1=SEM_FAILCRITICALERRORS
                               Thsi function force Windows not to display
                               critical error dialog.}
  for i:=1 to ndeal do
  begin
    if  sbyold[i]=4  then
    begin
      {$I-}
      n1:=IntToStr(i);
      AssignFile(f,bidpath+'autorslt.b'+n1);
      Reset(f);
      {$I+}
      err:=ioresult;
      if err=0  then
      begin
        readln(f,a);
        if a<>''  then      {1st line is error message.}
        begin
           SoundEffect(6);
           StrPCopy(Mes,a);
           Application.MessageBox(Mes,zError,MB_OK+MB_ICONSTOP);
           CloseFile(f);
           goto EXIT;
        end;
        if not eof(f) then
        begin
          readln(f,a);
          if a<>''  then
          begin
            scntold[i]:=copy(a,1,4);
            Val(copy(a,6,1),sbyold[i],err);
            geteffchar(copy(a,8,2),n1);
            Val(n1,smdold[i],err);
            geteffchar(copy(a,11,5),n1);
            Val(n1,sptsold[i],err);
          end;
        end;
        CloseFile(f);
      end
    end;
  end;
  EXIT:
  SetErrorMode(ErrMode); { Reset to original error mode }

  if sbyold[ndeal]<>4
     then  CroomStat:=0; { Closed room play has benn finished. }
end;

procedure thinkingon;
begin
 {Screen.Cursor:=crHourglass;}
  MsgPtr4^.Caption:=v240;
  MsgPtr4^.Update;
end;

procedure thinkingoff;
begin
 {Screen.Cursor:=crDefault;}
  MsgPtr4^.Caption:='';
  MsgPtr4^.Update;
end;

procedure HeaderOfPrint(var lst: text; indent, stitle: string);
begin
 Printer.Title:=PGname+'  '+stitle;

 Printer.Canvas.Font.PixelsPerInch:=GetDeviceCaps(Printer.Handle,LOGPIXELSY);
 Printer.Canvas.Font.Charset:=DEFAULT_CHARSET;
 Printer.Canvas.Font.Name:=FixedPitchFontName;
 Printer.Canvas.Font.Size:=10;
 Printer.Canvas.Font.Style:=[];

 writeln(lst);
 writeln(lst);
 writeln(lst);
 write  (lst,indent);

 Printer.Canvas.Font.Name:='Times New Roman';
 Printer.Canvas.Font.Size:=15;
 Printer.Canvas.Font.Style:=[fsBold];
 writeln(lst,stitle);

 Printer.Canvas.Font.Name:=FixedPitchFontName;
 Printer.Canvas.Font.Size:=10;
 Printer.Canvas.Font.Style:=[];

 write  (lst,indent);
 Printer.Canvas.Font.Style:=[fsStrikeOut];
 writeln(lst,z379);
 Printer.Canvas.Font.Style:=[];
end;

procedure HeaderOfHandPrint(var lst: text; indent, stitle: string);
begin
 Printer.Title:=PGname+'  '+stitle;

 Printer.Canvas.Font.PixelsPerInch:=GetDeviceCaps(Printer.Handle,LOGPIXELSY);
 Printer.Canvas.Font.Charset:=DEFAULT_CHARSET;
 Printer.Canvas.Font.Name:=FixedPitchFontName;
 Printer.Canvas.Font.Size:=8;
 Printer.Canvas.Font.Style:=[fsBold];

 writeln(lst);
 writeln(lst);
 write  (lst,indent);

 Printer.Canvas.Font.Name:='Times New Roman';
 Printer.Canvas.Font.Size:=11;
 Printer.Canvas.Font.Style:=[fsBold];
 writeln(lst,stitle);

 Printer.Canvas.Font.Name:=FixedPitchFontName;
 Printer.Canvas.Font.Size:=8;
 Printer.Canvas.Font.Style:=[fsBold];

 write  (lst,indent);
 Printer.Canvas.Font.Style:=[fsBold,fsStrikeOut];
 writeln(lst,z379+'                      ');
 Printer.Canvas.Font.Style:=[fsBold];
end;

procedure  HeaderOfList(var lst: text; indent: string);
var
 DateTime:   string;
 i       :   integer;
 n1,n2   :   string;
begin

 write(lst, indent, ' ', copy(PGname+'                    ',1,16),
                    'V', version, '          ');
 if  reviewmode1<>0   then  write(lst,modechar2[6])  else
 if  reviewmode2<>0   then  write(lst,modechar2[7])  else
 if ((teammatch<>0) and (reviewmode3=0)) or
    (PBNmode=2)       then  write(lst,modechar2[0])  else
 if (teammatch<>0) and
    (reviewmode3=1)   then  write(lst,modechar2[8])  else
 if (teamfilemode<>0) or
    (PBNmode=3)       then  write(lst,modechar2[1])  else
 if (pairfilemode<>0) and
    (pairmatchtype=0) then  write(lst,modechar2[2])  else
 if (pairfilemode<>0) and
    (pairmatchtype=1) then  write(lst,modechar2[3])  else
 if (pairfilemode<>0) and
    (pairmatchtype=2) then  write(lst,modechar2[4])  else
                            write(lst,modechar2[5]);

 DateTime:=DateTimeToStr(Now);
 i:=26-Length(DateTime);
 writeln(lst,copy(z378,1,i), DateTime);

 if plevel=10  then  n1:='X'
               else  n1:=IntToStr(plevel);
 if ThreadNumber<10 then  n2:='0'+IntToStr(ThreadNumber)
                    else  n2:=IntToStr(ThreadNumber);

 if LocalizationCode=2  then
 begin
   write(lst, indent,'[systèmes d''enchères] '+
              SymNS[SymbolNo]+':',copy(bidsysNS+'  ',1,3),' '+
              SymEW[SymbolNo]+':',copy(bidsysEW+'  ',1,3),
              '    [Niveau] ',blevelnschar[blevelns],blevelewchar[blevelew],n1,
              ' (T',n2,')',doubledummychar[DoubleDummyDefense,DoubleDummyPartner],
              fixmodechar[fixedmode]);
   if SymbolNo=0  then  writeln(lst)
                  else  writeln(lst,'        Symbol:',SymbolNo:2);
 end else
 begin
   write(lst, indent,'[Bidding System] '+
              SymNS[SymbolNo]+':',copy(bidsysNS+'  ',1,3),' '+
              SymEW[SymbolNo]+':',copy(bidsysEW+'  ',1,3),
              '   [Level] ',blevelnschar[blevelns],blevelewchar[blevelew],n1,
              ' (T',n2,')',doubledummychar[DoubleDummyDefense,DoubleDummyPartner],
              fixmodechar[fixedmode]);
   if SymbolNo=0  then  writeln(lst)
                  else  writeln(lst,'               Symbol:',SymbolNo:2);
 end;

 if (reviewmode1=1) or (reviewmode2=1) or (reviewmode3=1)  then
 begin
   write(lst, indent);
   if LocalizationCode=2  then  writeln(lst, '[Enregistrement de donne] ', handfile)
                          else  writeln(lst, '[Hand Record] ', handfile);
 end  else
 if (pairfilemode=1) or (teamfilemode=1)  then
 begin
   write(lst, indent);
   if LocalizationCode=2  then  writeln(lst, '[Tournoi]    ',copy(GroupName,1,67))
                          else  writeln(lst, '[Tournament] ',copy(GroupName,1,67));
   write(lst, indent);
   writeln(lst, '             ',copy(TournamentName,1,67));
 end else
 if dealtype=1     then
 begin
   write(lst, indent);
   if LocalizationCode=2  then  writeln(lst, '[Fichier] ', handfile)
                          else  writeln(lst, '[File] ', handfile);
 end;

end;

{***** Get file name to save *****

 fname   (I) Current file name
         (O) New file name to save
 ftype   (I) File type
             1=List file
             2=Hand file
             3=Hand record file (Closed Room)
             4=Hand record file (Open Room, supports PBN)
 return  (O) 0=Fail to open
             1=Append
             2=New or Overwrite
             File has been opened if return is 1 or 2
}

function Open3File(var lst: text; var fname: char255; ftype: integer): integer;
var
 b:          string;
 c:          string;
 extension:  string;

label REP;

begin
  REP:
  DilgFop1:=TDilgFop1.Create(Application);

  DilgFop1.CurrentFile.Lines[0]:='';
  DilgFop1.CurrentFile.Lines[1]:='';
  DilgFop1.CurrentFile.Lines[2]:='';
  DilgFop1.CurrentFile.Lines[0]:=fname;

  DilgFop1.SaveDialog1.FileName:='';

  if LocalizationCode=2  then
  begin
    if ftype=1  then
    begin
      DilgFop1.NewBtn.Caption    :='Créer un &nouveau fichier de listes';
      DilgFop1.AppendBtn.Caption :='&Ajouter Eun fichier de listes existant';
      DilgFop1.CurrentBtn.Caption:='Ajouter au &dernier fichier de listes';
      DilgFop1.SaveDialog1.FilterIndex:=1;
      DilgFop1.SaveDialog1.Filter:='Fichiers de listes(*.txt)|*.txt';
      DilgFop1.Label1.Visible:=False;
    end else
    if ftype=2  then
    begin
      DilgFop1.NewBtn.Caption    :='Créer un &nouveau fichier de donnes';
      DilgFop1.AppendBtn.Caption :='&Ajouter Eun fichier de donnes existant';
      DilgFop1.CurrentBtn.Caption:='Ajouter au dernier fichier de donnes';
      DilgFop1.SaveDialog1.FilterIndex:=1;
      DilgFop1.SaveDialog1.Filter:='Fichier de donnes(*.hnd)|*.hnd|Fichier PBN(*.pbn)|*.pbn';
      DilgFop1.Label1.Visible:=True;
    end else
    if ftype=3  then
    begin
      DilgFop1.NewBtn.Caption    :='Créer un &nouveau fichier de donnes jouées';
      DilgFop1.AppendBtn.Caption :='&Ajouter Eun fichier de donnes jouées existant';
      DilgFop1.CurrentBtn.Caption:='Ajouter au &dernier fichier de donnes jouées';
      DilgFop1.SaveDialog1.FilterIndex:=1;
      DilgFop1.SaveDialog1.Filter:='Fichiers de donnes jouées(*.rec)|*.rec';
      DilgFop1.Label1.Visible:=True;
    end else
    if ftype=4  then
    begin
      DilgFop1.NewBtn.Caption    :='Créer un &nouveau fichier de donnes jouées';
      DilgFop1.AppendBtn.Caption :='&Ajouter Eun fichier de donnes jouées existant';
      DilgFop1.CurrentBtn.Caption:='Ajouter au &dernier fichier de donnes jouées';
      DilgFop1.SaveDialog1.FilterIndex:=1;
      DilgFop1.SaveDialog1.Filter:='Fichiers de donnes jouées(*.rec)|*.rec|Fichier PBN(*.pbn)|*.pbn';
      DilgFop1.Label1.Visible:=True;
    end;
  end else
  begin
    if ftype=1  then
    begin
      DilgFop1.NewBtn.Caption    :='Create a &New List File';
      DilgFop1.AppendBtn.Caption :='&Append to an Existing List File';
      DilgFop1.CurrentBtn.Caption:='Append to the &Last List File';
      DilgFop1.SaveDialog1.FilterIndex:=1;
      DilgFop1.SaveDialog1.Filter:='List files(*.txt)|*.txt';
      DilgFop1.Label1.Visible:=False;
    end else
    if ftype=2  then
    begin
      DilgFop1.NewBtn.Caption    :='Create a &New Hand File';
      DilgFop1.AppendBtn.Caption :='&Append to an Existing Hand File';
      DilgFop1.CurrentBtn.Caption:='Append to the &Last Hand File';
      DilgFop1.SaveDialog1.FilterIndex:=1;
      DilgFop1.SaveDialog1.Filter:='Hand files(*.hnd)|*.hnd|PBN files(*.pbn)|*.pbn';
      DilgFop1.Label1.Visible:=True;
    end else
    if ftype=3  then
    begin
      DilgFop1.NewBtn.Caption    :='Create a &New Hand Record File';
      DilgFop1.AppendBtn.Caption :='&Append to an Existing Hand Record File';
      DilgFop1.CurrentBtn.Caption:='Append to the &Last Hand Record File';
      DilgFop1.SaveDialog1.FilterIndex:=1;
      DilgFop1.SaveDialog1.Filter:='Hand record files(*.rec)|*.rec';
      DilgFop1.Label1.Visible:=True;
    end else
    if ftype=4  then
    begin
      DilgFop1.NewBtn.Caption    :='Create a &New Hand Record File';
      DilgFop1.AppendBtn.Caption :='&Append to an Existing Hand Record File';
      DilgFop1.CurrentBtn.Caption:='Append to the &Last Hand Record File';
      DilgFop1.SaveDialog1.FilterIndex:=1;
      DilgFop1.SaveDialog1.Filter:='Hand record files(*.rec)|*.rec|PBN files(*.pbn)|*.pbn';
      DilgFop1.Label1.Visible:=True;
    end;
  end;

  if fname=''  then
  begin
    DilgFop1.CurrentBtn.Enabled:=False;
    DilgFop1.CurrentFile.Font.Color:=clBtnShadow;
    DilgFop1.NewBtn.Checked:=True;
  end else
  begin
    DilgFop1.CurrentBtn.Enabled:=True;
    DilgFop1.CurrentFile.Font.Color:=clBlack;
    DilgFop1.CurrentBtn.Checked:=True;
  end;

  if ftype<>1  then
  begin
    DilgFop1.NewBtn.Checked:=True;
    DilgFop1.CurrentFile.Font.Color:=clBtnShadow;
  end;

  ReturnFileFlag:=-1;
  DilgFop1.ShowModal;
  DilgFop1.Release;

  if ReturnFileFlag=0 then
  begin
    Open3File:=0;
  end else
  if ReturnFileFlag=1 then
  begin
    fileextension(fname,b,c,extension);
    if (ftype=3) and (UpperCase(extension)='.PBN')  then
    begin
      SoundEffect(6);
      StrPCopy(Mes,v282);
      Application.MessageBox(Mes,zError,MB_OK+MB_ICONSTOP);
      goto REP;
    end;
    if (ftype=4) and (DilgFop1.SaveDialog1.FilterIndex=2) and
       (extension<>'') and (UpperCase(extension)<>'.PBN')  then
    begin
      SoundEffect(6);
      StrPCopy(Mes,v280);
      Application.MessageBox(Mes,zError,MB_OK+MB_ICONSTOP);
      goto REP;
    end;
    AssignFile(lst,fname);
    Append(lst);
    Open3File:=1;
  end else
  begin
    fileextension(ReturnFileName,b,c,extension);
    if (ftype=3) and (UpperCase(extension)='.PBN')  then
    begin
      SoundEffect(6);
      StrPCopy(Mes,v282);
      Application.MessageBox(Mes,zError,MB_OK+MB_ICONSTOP);
      goto REP;
    end;
    if (ftype=4) and (DilgFop1.SaveDialog1.FilterIndex=2) and 
       (extension<>'') and (UpperCase(extension)<>'.PBN')  then
    begin
      SoundEffect(6);
      StrPCopy(Mes,v280);
      Application.MessageBox(Mes,zError,MB_OK+MB_ICONSTOP);
      goto REP;
    end;

    if extension=''  then
    begin
      if ftype=1  then  ReturnFileName:=ReturnFileName+'.txt';
      if ftype=2  then
        if DilgFop1.SaveDialog1.FilterIndex=1
          then  ReturnFileName:=ReturnFileName+'.hnd'
          else  ReturnFileName:=ReturnFileName+'.pbn';
      if ftype=3  then  ReturnFileName:=ReturnFileName+'.rec';
      if ftype=4  then
        if DilgFop1.SaveDialog1.FilterIndex=1
          then  ReturnFileName:=ReturnFileName+'.rec'
          else  ReturnFileName:=ReturnFileName+'.pbn';
    end;

    {$I-}
    AssignFile(lst,ReturnFileName);
    if ReturnFileFlag=2
       then begin WaitNmsec(IODelay); Rewrite(lst); Open3File:=2 end
       else begin Append(lst);  Open3File:=1 end;
    {$I+}

    if  ioresult<>0  then
    begin
      SoundEffect(6);
      StrPCopy(Mes,v270);
      Application.MessageBox(Mes,zError,MB_OK+MB_ICONSTOP);
      Open3File:=0;
    end else
    begin
      fname:=ReturnFileName;
    end;
  end;
end;

{***** Save Hand Record of Last Session *****}

procedure SaveLastHandRecord;

var
 i:       integer;
label SAVE, EXIT;

begin

 if n32BoardsBlock>3 then  goto EXIT;

 for i:=1 to ndeal do
   if (PlayedMark[i]=1) and
     (                {After Set Contract, can not save hand records}
      (bidsave[0,0,i]<>'   ') or (bidsave[0,1,i]<>'   ') or
      (bidsave[0,2,i]<>'   ') or (bidsave[0,3,i]<>'   ')) then  goto SAVE;
 goto EXIT;

 SAVE:
 {$I-}
 if n32BoardsBlock=0 then
 begin
   if OneHandPlay<>2 then  assign(tfile,ExecDir+'LASTSESS.REC')  else
   begin
     if not FileExists(ExecDir+'LASTSESS.REC') then assign(tfile,ExecDir+'LASTSESS.REC') else
     if not FileExists(ExecDir+'LASTSESS(1).REC')  then assign(tfile,ExecDir+'LASTSESS(1).REC') else
     if not FileExists(ExecDir+'LASTSESS(2).REC')  then assign(tfile,ExecDir+'LASTSESS(2).REC') else
     if not FileExists(ExecDir+'LASTSESS(3).REC')  then assign(tfile,ExecDir+'LASTSESS(3).REC') else
     if not FileExists(ExecDir+'LASTSESS(4).REC')  then assign(tfile,ExecDir+'LASTSESS(4).REC') else
     if not FileExists(ExecDir+'LASTSESS(5).REC')  then assign(tfile,ExecDir+'LASTSESS(5).REC') else
     if not FileExists(ExecDir+'LASTSESS(6).REC')  then assign(tfile,ExecDir+'LASTSESS(6).REC') else
     if not FileExists(ExecDir+'LASTSESS(7).REC')  then assign(tfile,ExecDir+'LASTSESS(7).REC') else
     if not FileExists(ExecDir+'LASTSESS(8).REC')  then assign(tfile,ExecDir+'LASTSESS(8).REC') else
     if not FileExists(ExecDir+'LASTSESS(9).REC')  then assign(tfile,ExecDir+'LASTSESS(9).REC') else
     if not FileExists(ExecDir+'LASTSESS(10).REC') then assign(tfile,ExecDir+'LASTSESS(10).REC') else
     if not FileExists(ExecDir+'LASTSESS(11).REC') then assign(tfile,ExecDir+'LASTSESS(11).REC') else
     if not FileExists(ExecDir+'LASTSESS(12).REC') then assign(tfile,ExecDir+'LASTSESS(12).REC') else
     if not FileExists(ExecDir+'LASTSESS(13).REC') then assign(tfile,ExecDir+'LASTSESS(13).REC') else
     if not FileExists(ExecDir+'LASTSESS(14).REC') then assign(tfile,ExecDir+'LASTSESS(14).REC') else
     if not FileExists(ExecDir+'LASTSESS(15).REC') then assign(tfile,ExecDir+'LASTSESS(15).REC') else
     if not FileExists(ExecDir+'LASTSESS(16).REC') then assign(tfile,ExecDir+'LASTSESS(16).REC') else
     if not FileExists(ExecDir+'LASTSESS(17).REC') then assign(tfile,ExecDir+'LASTSESS(17).REC') else
     if not FileExists(ExecDir+'LASTSESS(18).REC') then assign(tfile,ExecDir+'LASTSESS(18).REC') else
     if not FileExists(ExecDir+'LASTSESS(19).REC') then assign(tfile,ExecDir+'LASTSESS(19).REC') else
                                                        assign(tfile,ExecDir+'LASTSESS(20).REC');
   end;
 end else
 if n32BoardsBlock=1 then  assign(tfile,ExecDir+'LASTSESSa.REC') else
 if n32BoardsBlock=2 then  assign(tfile,ExecDir+'LASTSESSb.REC') else
 if n32BoardsBlock=3 then  assign(tfile,ExecDir+'LASTSESSc.REC');
 rewrite(tfile);
 {$I+}

 if ioresult<>0  then goto EXIT;

 for i:=1 to ndeal do
   if (PlayedMark[i]=1) and
     (                {After Set Contract, can not save hand records}
      (bidsave[0,0,i]<>'   ') or (bidsave[0,1,i]<>'   ') or
      (bidsave[0,2,i]<>'   ') or (bidsave[0,3,i]<>'   ')) then
   begin
     if LocalizationCode=2  then  writeln(tfile,'<Enregistrement de donne>')
                            else  writeln(tfile,'<Hand Record>');
     headeroflist(tfile,'');
     writeln(tfile);
     SaveHandRecords(tfile,'',i);
   end;

 CloseFile(tfile);

 EXIT:
end;

{***** Save result to teamfile or pairfile *****}

procedure savescore;

var
 fname, dirpath:           char255;
 exname:                   char4;
 n1, n2:                   string;

 signpts, totpts,
 totimpABa, totimpABb,
 totimpACa, totimpACc,
 i,ii,jj:                  integer;

label  SS1, EXIT;

begin
 if savescoresw=0  then  goto EXIT;

 fileextension(duplicatefile, fname, dirpath, exname);
 if (teamfilemode=1) or (PBNmode>=2)  then  fname:=fname+'.TLG'
                                      else  fname:=fname+'.PLG';

 SS1:
 {$I-}
 assign(tfile,fname);
 rewrite(tfile);
 {$I+}

 if ioresult<>0  then
 begin
  SoundEffect(6);
  StrPCopy(Mes,v400);
  if Application.MessageBox(Mes,zError,
                            MB_RETRYCANCEL+MB_ICONSTOP)=IDRETRY  then  goto SS1;
  savescoresw:=0;
  goto EXIT;
 end;

 i:=0;
 for ii:=1 to ndeal  do
  if sby[ii]<>4  then  i:=i+1;

{*** write header record. ***}

 if i<>ndeal  then
 begin
   if LocalizationCode=2
     then  writeln(tfile, chr(9),i,' donnes / total ', ndeal,' donnes')
     else  writeln(tfile, chr(9),i,' boards / total ', ndeal,' boards');
 end  else
 begin

  write(tfile, '       !');
  if (teamfilemode=1) or (PBNmode=3)  then
  begin
   totimpABa:=0;
   totimpABb:=0;
   totimpACa:=0;
   totimpACc:=0;
   for ii:=1 to ndeal do
   begin
    getimp(spts[ii], sptsold[ii], signpts, totpts, jj);
    if  signpts=1  then  totimpABa := totimpABa + jj
                   else  totimpABb := totimpABb + jj;
    getimp(spts[ii], sptsoldc[ii], signpts, totpts, jj);
    if  signpts=1  then  totimpACa := totimpACa + jj
                   else  totimpACc := totimpACc + jj;
   end;
   if LocalizationCode=2  then  write(tfile, '[Vous / A] ')
                          else  write(tfile, '[You vs. A] ');
   if (person1 div 2) = 0  then  write(tfile,totimpABa,'-',totimpABb)
                           else  write(tfile,totimpABb,'-',totimpABa);
   if LocalizationCode=2  then  write(tfile, '  [Vous / B] ')
                          else  write(tfile, '  [You vs. B] ');
   if (person1 div 2) = 0  then  write(tfile,totimpACa,'-',totimpACc)
                           else  write(tfile,totimpACc,'-',totimpACa);
  end;

  if PBNmode=2  then
  begin
   totimpABa:=0;
   totimpABb:=0;
   for ii:=1 to ndeal do
   begin
    getimp(spts[ii], sptsold[ii], signpts, totpts, jj);
    if  signpts=1  then  totimpABa := totimpABa + jj
                   else  totimpABb := totimpABb + jj;
   end;
   if LocalizationCode=2  then  write(tfile, '[Vous / Adversaires] ')
                          else  write(tfile, '[You vs. Opponents] ');
   if (person1 div 2) = 0  then  write(tfile,totimpABa,'-',totimpABb)
                           else  write(tfile,totimpABb,'-',totimpABa);
  end;

  if pairfilemode=1 then
  begin
   getduprecord;
   if pairmatchtype=2  then
   begin
    if dup.cmp>0  then  write(tfile,'+');
    write(tfile,dup.cmp);
    write(tfile,' IMPs ');
   end;

   if pairmatchtype=0  then
   begin
     if PairsScoring=0  then  { Simple MP }
     begin
       write(tfile,trunc(dup.cmp/10));
       n2:=IntToStr(dup.cmp mod 10);
       if (dup.cmp mod 10)<>0  then  write(tfile,'.'+n2+' ')
{       if (dup.cmp mod 10)<>0  then  write(tfile,'.5 ')   @@@@@@@@@@ }
                               else  write(tfile,' ');
       if LocalizationCode=2  then  write(tfile,'Topage        ')
                              else  write(tfile,'Match Points  ');
     end else
     begin
       RealTo2DecimalStr(100*dup.cmp/(2*dup.cave),6, n1);
       write(tfile,n1,'%  Total=',trunc(dup.cmp/10));
       n2:=IntToStr(dup.cmp mod 10);
       if (dup.cmp mod 10)<>0  then  write(tfile,'.'+n2+' ')
{       if (dup.cmp mod 10)<>0  then  write(tfile,'.5 ')    @@@@@@@@@@ }
                               else  write(tfile,' ');
     end;
     if LocalizationCode=2  then  write(tfile,'Moy.=',trunc(dup.cave/10))
                            else  write(tfile,'Avg.=',trunc(dup.cave/10));
     n2:=IntToStr(dup.cave mod 10);
     if (dup.cave mod 10)<>0  then  write(tfile,'.'+n2+' ')
{     if (dup.cave mod 10)<>0  then  write(tfile,'.5 ')     @@@@@@@@@@ }
                              else  write(tfile,' ');
   end;

   if pairmatchtype=1  then
   begin
     if PairsScoring=0  then    { Simple Cross-IMPs }
     begin
       n1:=IntToStr(dup.cmp);
       if dup.cmp>0  then  n1:='+'+n1;
     end else                   { Cross-IMPs / comparison }
     begin
       RealTo2DecimalStr(dup.cmp/(ntable-1),7, n1);
       if copy(n1,1,3)='   '  then  n1:=copy(n1,4,4) else
       if copy(n1,1,2)='  '   then  n1:=copy(n1,3,5) else
       if copy(n1,1,1)=' '    then  n1:=copy(n1,2,6);
       if dup.cmp>0 then  n1:='+'+n1;
     end;
     write(tfile,n1,' IMPs ');
   end;

   if (pairmatchtype<>2) and (npair>0)  then
   begin
     if LocalizationCode=2  then  write(tfile,' Classement=',dup.rank,'/',(npair+1))
                            else  write(tfile,' Rank=',dup.rank,'/',(npair+1));
   end;

  end;
  writeln(tfile);
 end;

{*** save result of each board. ***}

 for ii:=1 to ndeal  do
 begin
  write(tfile,'       #',ii);
  if  sby[ii]=4  then  writeln(tfile, chr(9),'****')  else
  if  sby[ii]=5  then
      write(tfile, chr(9),'P.O.',chr(9),chr(9),chr(9),chr(9))  else
  begin
   write(tfile, chr(9),scnt[ii], chr(9),schr[sby[ii]]);
   write(tfile, chr(9),smd[ii]);
   if  spts[ii]>0    then  write(tfile, chr(9),spts[ii],chr(9))
                     else  write(tfile, chr(9),chr(9),-spts[ii]);
  end;
  if  sby[ii]<>4  then
  begin
{   if pairmatchtype=0  then     @@@@@@@@@@ Bug fix }
   if (pairfilemode=1) and (pairmatchtype=0)  then
   begin
    write(tfile, chr(9),trunc(simpscore[ii]/10));
    n2:=IntToStr(simpscore[ii] mod 10);
    if (simpscore[ii] mod 10)<>0  then  write(tfile,'.'+n2);
{    if (simpscore[ii] mod 10)<>0  then  write(tfile,'.5');    @@@@@@@@@@ }
   end else  write(tfile, chr(9), simpscore[ii]);
   writeln(tfile);
  end;
 end;

 close(tfile);
 savescoresw:=0;

 EXIT:
end;

{***** Save 2-team match result to the file *****}

procedure savescore2team;
var
 i:    integer;
label  SS1, EXIT;

begin
 if CroomStat<>0  then  UpdateClosedRoomResults;
 if CroomStat<>0  then  goto EXIT;

 SS1:
 {$I-}
 assign(tfile,bidpath+'LASTSESS.2LG');
 rewrite(tfile);
 {$I+}

 if ioresult<>0  then
 begin
  SoundEffect(6);
  StrPCopy(Mes,v400);
  if Application.MessageBox(Mes,zError,
                            MB_RETRYCANCEL+MB_ICONSTOP)=IDRETRY  then  goto SS1;
  goto EXIT;
 end;

 if teammatchscore=0  then  writeln(tfile,ndeal:2,' IMPs          ') else
 if teammatchscore=1  then  writeln(tfile,ndeal:2,' Board-a-Match1')
                      else  writeln(tfile,ndeal:2,' Board-a-Match2');
 for i:=1 to ndeal do
    writeln(tfile,scnt[i],   ' ',sby[i],   smd[i]:3,   spts[i]:6,'     ',
                  scntold[i],' ',sbyold[i],smdold[i]:3,sptsold[i]:6);

 Close(tfile);
 ContinuationOfTheLastSessionCmdPtr^.Enabled:=True;

 EXIT:
end;

{ Convert real to string with two decimals
  width: Width of output string.
         6    =xxx.xx
         7    =xxxx.xx
         other=No leading blank
}
procedure RealTo2DecimalStr(r: real; width: integer; var OutStr: string);
var
 i:            integer;
 w:            real;
 a:            string;
 DecimalPart:  string;

begin
 if r>=0.0 then w:=r+0.0000000001
           else w:=r-0.0000000001;

 i:=Abs(Trunc(100*w))+100;
 a:=IntToStr(i);
 DecimalPart:=Copy(a,Length(a)-1,2);

 i:=Abs(Trunc(w));
 a:=IntToStr(i);
 if Trunc(100*w)<0 then a:='-'+a;

 if width=6  then
 begin
   if Length(a)=1  then  a:='  '+a  else
   if Length(a)=2  then  a:=' ' +a;
 end else
 if width=7  then
 begin
   if Length(a)=1  then  a:='   '+a  else
   if Length(a)=2  then  a:='  ' +a  else
   if Length(a)=3  then  a:=' '  +a;
 end;

 OutStr:=a+'.'+DecimalPart;
end;

procedure StartNextBoard;
begin
  if  dealno<ndeal  then
  begin
    AuctionStartBtnPtr^.Caption:=z101;       {Next Board}
    AuctionStartBtnPtr^.Visible:=True;
    ButtonBorderPtr^.Visible:=True;
    PlayStartBtnPtr^.Visible:=False;
    ContinueBtnPtr^.Visible :=False;
  end else
  begin
    if OneHandPlay=0  then  SessionStartLabelPtr^.Visible:=True
                      else  MsgPtr4^.Caption:='Ready for deal';
    PlayStartBtnPtr^.Visible:=False;
    ContinueBtnPtr^.Visible:=False;
    AuctionStartBtnPtr^.Visible:=False;
    ButtonBorderPtr^.Visible:=False;
  end;
  MsgPtr4^.Caption:='';
  MainMenuEnabled;
end;

procedure  HandExpose;
var
 i, j, stsave, dmodesave:       integer;
begin
 for  i := 0 to 3 do
   for  j := 0 to 3 do
   begin
     hand[i,j] := handsave[i,j];
     handold[i,j] := '-';
   end;

 if  st=2   then  ClearPlay;
 dmodesave:= dmode;
 stsave   := st;
 dmode    := 1;
 st       := 1;
 DisplayHand;
 dmode    := dmodesave;
 st       := stsave;

 ClearBidTitle;
 AuctionPanelPtr^.Visible:=True;
 PlayPanelPtr^.Visible   :=False;
 StartNextBoard;
end;

procedure StartNextSession1;

var
 rseedo:               longint;
 r1seedo, r2seedo, i:  integer;

label SM2A, EXIT;

begin
 st := -1;
 dealno:=0;

 FreePlayLabelPtr^.Visible:=False;
 FreePlayLabelPtr^.Update;
 MsgPtr4^.Caption:='';
 MsgPtr4^.Update;

 {Do not chang the value 12345. This value is a flag of Fix Random number mode }

 if fixedmode=1  then
 begin
   R1SEEDO_:= 12345;
   R2SEEDO_:= 43517;
 end else
 begin
   getrseed(r1seedO, r2seedO, rseedO);
   R1SEEDO_:= r1seedO;
   R2SEEDO_:= r2seedO;
 end;

 if (not NetConnected) and
   ((teamfilemode=1) or (pairfilemode=1) or (PBNmode>=2))
                                      then  savescore;
 if (teammatch=1) and (reviewmode3=0) then  savescore2team;

 if pairfilemode=1  then
 begin
   pairfilemode:=0;
 end;
 teamfilemode    :=0;
 pairfilemode    :=0;
 PBNmode         :=0;
 teammatch       :=0;
 reviewmode1     :=0;
 reviewmode2     :=0;
 reviewmode3     :=0;
 savescoresw     :=0;
 GuideFlag       :=0;
 LastBoardCmdFlag:=0;

 if  dummychangeflag=1  then
 begin
   dummychange;
   dummychangeflag:=0;
 end;

 for  i := 1 to 32 do
 begin
   sby[i]       := 4;
   spts[i]      := 0;
   smd[i]       := 0;
   scnt[i]      := '    ';
   svul[i]      := 0;
   simpscore[i] := 0;
   PlayedMark[i]:= 0;
 end;

EXIT:
end;

procedure StartNextSession2;
var
 i:   integer;
begin
 st := 0;
 ClearHand;
 for i:=0 to 3 do CardPanelPtr[i]^.Visible:=False;
 CardCursorPtr^.Visible:=False;
 ClearPlay;
 ClearTrick;
 ClearContract;
 DisplayMode;
 DisplayBoardTitle;
 DisplayBidTitle;
 for i:=0 to 3 do BidPanelPtr[i]^.Visible:=False;
 SessionStartLabelPtr^.Visible:=False;
 PlayStartBtnPtr^.Visible:=False;
 ContinueBtnPtr^.Visible:=False;
 GuideBtnPtr^.Visible:=False;
 if OneHandPlay=0  then
 begin
   ButtonBorderPtr^.Visible:=True;
   AuctionStartBtnPtr^.Caption:=z100;   {Start Auction}
   AuctionStartBtnPtr^.Visible:=True;
   AuctionStartBtnPtr^.Default:=True;
 end else
 begin
   AuctionStartBtnPtr^.Visible:=False;
   ButtonBorderPtr^.Visible:=False;
 end;

 for i:=1 to ndeal do
   svul[i]:=VULT_[i];

 if (reviewmode1=0) and (reviewmode2=0)
    then PrivateScoreCmdPtr^.Caption:=v33b   {&Private Score}
    else PrivateScoreCmdPtr^.Caption:=v33c;  {&Recorded Score}
 MainMenuEnabled;
end;

{***** Control Enabled On/Off of Main Menu *****}

procedure MainMenuDisabled;
begin
{** NewSession **}
  PracticeCmdPtr^.Enabled:=False;
  TeamMatch2CmdPtr^.Enabled:=False;
  N3TeamMatchCmdPtr^.Enabled:=False;
  PairsGameCmdPtr^.Enabled:=False;
  LoadPbnFileCmdPtr^.Enabled:=False;
  ReviewHandRecordsCmdPtr^.Enabled:=False;
  FollowHandRecordsCmdPtr^.Enabled:=False;
  PlayHandRecordsCmdPtr^.Enabled:=False;
  ExitCmdPtr^.Enabled:=False;

{** Record **}
  AboutThisSessionCmdPtr^.Enabled:=False;
  SaveHandsCmdPtr^.Enabled:=False;
  SaveHandRecordsCmdPtr^.Enabled:=False;
  ViewHandRecordsCmdPtr^.Enabled:=False;
  PrintHandsCmdPtr^.Enabled:=False;
  PrintHandRecordsCmdPtr^.Enabled:=False;
  PrinterSetupCmdPtr^.Enabled:=False;

{** Actions **}
  HintCmdPtr^.Enabled:=False;
  UndoCmdPtr^.Enabled:=False;
  ReviewAuctionCmdPtr^.Enabled:=False;
  ReviewPlayCmdPtr^.Enabled:=False;
  ClaimCmdPtr^.Enabled:=False;
  ConcedeCmdPtr^.Enabled:=False;
  StartFreePlayCmdPtr^.Enabled:=False;
  EnableReclaimCmdPtr^.Enabled:=False;
  RebidCmdPtr^.Enabled:=False;
  ReplayCmdPtr^.Enabled:=False;
  NextBoardCmdPtr^.Enabled:=False;
  SelectBoardCmdPtr^.Enabled:=False;
  CancelAndExposeCmdPtr^.Enabled:=False;
  SetContractCmdPtr^.Enabled:=False;

  HintBtnPtr^.Font.Color:=clGray;
  UndoBtnPtr^.Font.Color:=clGray;
  ReviewAuctionBtnPtr^.Font.Color:=clGray;
  ReviewPlayBtnPtr^.Font.Color:=clGray;
  ClaimBtnPtr^.Font.Color:=clGray;
  ConcedeBtnPtr^.Font.Color:=clGray;
  StartFreePlayBtnPtr^.Font.Color:=clGray;
  RebidBtnPtr^.Font.Color:=clGray;
  ReplayBtnPtr^.Font.Color:=clGray;
  NextBoardBtnPtr^.Font.Color:=clGray;
  SelectBoardBtnPtr^.Font.Color:=clGray;
  CancelAndExposeBtnPtr^.Font.Color:=clGray;

{** Score **}
  LastBoardCmdPtr^.Enabled:=False;
  PrivateScoreCmdPtr^.Enabled:=False;
  TravelingScoreCmdPtr^.Enabled:=False;
  RankingSheetCmdPtr^.Enabled:=False;
  ViewClosedRoomPlayCmdPtr^.Enabled:=False;
  OriginalScoreCmdPtr^.Enabled:=False;

{** Bidding **}
  ConventionCardCmdPtr^.Enabled:=False;
  SummaryCmdPtr^.Enabled:=False;
  BiddingInformationBoxCmdPtr^.Enabled:=False;
  BiddingSystemBrowserCmdPtr^.Enabled:=False;

{** Options **}
  PlayerModeCmdPtr^.Enabled:=False;
  ChangeSeatCmdPtr^.Enabled:=False;
  ShowAllHandsCmdPtr^.Enabled:=False;
  LevelCmdPtr^.Enabled:=False;
  BiddingAggressivenessCmdPtr^.Enabled:=False;
  SignalsCmdPtr^.Enabled:=False;
  ExtendedSignalsCmdPtr^.Enabled:=False;
  N2TeamMatchCmdPtr^.Enabled:=False;
  OthersCmdPtr^.Enabled:=False;
  SaveOptionSettingCmdPtr^.Enabled:=False;

{** Network **}

  NetworkSettingsCmdPtr^.Enabled:=False;
  SaveNetworkSettingsCmdPtr^.Enabled:=False;
  ConnectCmdPtr^.Enabled:=False;
  DisconnectCmdPtr^.Enabled:=False;
  OpenNetworkPlayCmdPtr^.Enabled:=False;
  CloseNetworkPlayCmdPtr^.Enabled:=False;
  MessageBoxCmdPtr^.Enabled:=False;

{** Tool **}
end;

procedure MainMenuEnabled;
begin
  ExitCmdPtr^.Enabled:=True;
  PrinterSetupCmdPtr^.Enabled:=True;
  ConventionCardCmdPtr^.Enabled:=True;
  SummaryCmdPtr^.Enabled:=True;
  BiddingInformationBoxCmdPtr^.Enabled:=True;
  BiddingSystemBrowserCmdPtr^.Enabled:=True;
  ShowAllHandsCmdPtr^.Enabled:=True;
  ExtendedSignalsCmdPtr^.Enabled:=True;
  N2TeamMatchCmdPtr^.Enabled:=True;
  OthersCmdPtr^.Enabled:=True;
  SaveOptionSettingCmdPtr^.Enabled:=True;
  NetworkSettingsCmdPtr^.Enabled:=True;
  SaveNetworkSettingsCmdPtr^.Enabled:=True;


 if ExtendedSignals=1 then  ExtendedSignalsCmdPtr^.Visible:=True;
 if DebugMenu=1       then  DebugModeCmdPtr^.Visible:=True;
 if x2samplesMenu=1   then  x2samplesCmdPtr^.Visible:=True;
 if CacheOffMenu=1    then  SearchCacheOffCmdPtr^.Visible:=True;

 if EnableReclaim=1   then
 begin
   EnableReclaimCmdPtr^.Visible:=True;
   if claimsw2=0  then  EnableReclaimCmdPtr^.Enabled:=True
                  else  EnableReclaimCmdPtr^.Enabled:=False;
 end;

 if LastBoardCmdFlag=1 then  LastBoardCmdPtr^.Enabled:=True
                       else  LastBoardCmdPtr^.Enabled:=False;

 if st=-1 then
 begin
   SaveHandsCmdPtr^.Enabled:=False;
   SaveHandRecordsCmdPtr^.Enabled:=False;
   ViewHandRecordsCmdPtr^.Enabled:=False;
   PrintHandsCmdPtr^.Enabled:=False;
   PrintHandRecordsCmdPtr^.Enabled:=False;
   AboutThisSessionCmdPtr^.Enabled:=False;
 end else
 begin
   SaveHandsCmdPtr^.Enabled:=True;
   SaveHandRecordsCmdPtr^.Enabled:=True;
   ViewHandRecordsCmdPtr^.Enabled:=True;
   PrintHandsCmdPtr^.Enabled:=True;
   PrintHandRecordsCmdPtr^.Enabled:=True;
   AboutThisSessionCmdPtr^.Enabled:=True;
 end;

 if st<=0  then
 begin
   ReviewAuctionCmdPtr^.Enabled:=False;
   ReviewPlayCmdPtr^.Enabled:=False;
   ReviewAuctionBtnPtr^.Font.Color:=clGray;
   ReviewPlayBtnPtr^.Font.Color:=clGray;
 end else
 if st=1  then
 begin
   ReviewAuctionCmdPtr^.Enabled:=True;
   ReviewPlayCmdPtr^.Enabled:=False;
   ReviewAuctionBtnPtr^.Font.Color:=clBlack;
   ReviewPlayBtnPtr^.Font.Color:=clGray;
 end else
 if st=2  then
 begin
   ReviewAuctionCmdPtr^.Enabled:=True;
   ReviewPlayCmdPtr^.Enabled:=True;
   ReviewAuctionBtnPtr^.Font.Color:=clBlack;
   ReviewPlayBtnPtr^.Font.Color:=clBlack;
 end;

 if NetConnected  then
 begin
   PracticeCmdPtr^.Enabled:=False;
   N3TeamMatchCmdPtr^.Enabled:=False;
   PairsGameCmdPtr^.Enabled:=False;
   LoadPbnFileCmdPtr^.Enabled:=False;
   PlayHandRecordsCmdPtr^.Enabled:=False;
   TeamMatch2CmdPtr^.Enabled:=False;
   ReviewHandRecordsCmdPtr^.Enabled:=False;
   FollowHandRecordsCmdPtr^.Enabled:=False;
 end else
 if NetPlayOpened then
 begin
   PracticeCmdPtr^.Enabled:=True;
   N3TeamMatchCmdPtr^.Enabled:=True;
   PairsGameCmdPtr^.Enabled:=True;
   LoadPbnFileCmdPtr^.Enabled:=True;
   PlayHandRecordsCmdPtr^.Enabled:=True;
   TeamMatch2CmdPtr^.Enabled:=False;
   ReviewHandRecordsCmdPtr^.Enabled:=False;
   FollowHandRecordsCmdPtr^.Enabled:=False;
 end else
 begin
   PracticeCmdPtr^.Enabled:=True;
   N3TeamMatchCmdPtr^.Enabled:=True;
   PairsGameCmdPtr^.Enabled:=True;
   LoadPbnFileCmdPtr^.Enabled:=True;
   PlayHandRecordsCmdPtr^.Enabled:=True;
   TeamMatch2CmdPtr^.Enabled:=True;
   ReviewHandRecordsCmdPtr^.Enabled:=True;
   FollowHandRecordsCmdPtr^.Enabled:=True;
 end;

 if (st<=0) or (reviewmode1=1) or (reviewmode2=1) or
    ((st=2) and (ClickWaitingFlag=1)) or
    AuctionStartBtnPtr^.Visible or
    PlayStartBtnPtr^.Visible or
    ContinueBtnPtr^.Visible or
    SessionStartLabelPtr^.Visible or
    ((pmode=2) and (NetConnected or NetPlayOpened))
    then begin HintCmdPtr^.Enabled:=False; HintBtnPtr^.Font.Color:=clGray end
    else begin HintCmdPtr^.Enabled:=True;  HintBtnPtr^.Font.Color:=clBlack  end;

 if (st<=0) or (reviewmode1=1) or (reviewmode2=1) or
    AuctionStartBtnPtr^.Visible or
    PlayStartBtnPtr^.Visible or
    SessionStartLabelPtr^.Visible or
    ((pmode=2) and (NetConnected or NetPlayOpened))
    then begin UndoCmdPtr^.Enabled:=False;  UndoBtnPtr^.Font.Color:=clGray end
    else begin UndoCmdPtr^.Enabled:=True;   UndoBtnPtr^.Font.Color:=clBlack end;

 if (st=2) and (reviewmode1=0) and ((reviewmode2=0) or FreePlay) and
    (pmode<>0) and (player[decls]=1) and
    ((pside=decls) or (pside=dummy)) and
    (AuctionStartBtnPtr^.Visible=False) and
    (PlayStartBtnPtr^.Visible=False) and
    (SessionStartLabelPtr^.Visible=False)
    then begin ClaimCmdPtr^.Enabled:=True;       ConcedeCmdPtr^.Enabled:=True;
               ClaimBtnPtr^.Font.Color:=clBlack; ConcedeBtnPtr^.Font.Color:=clBlack end
    else begin ClaimCmdPtr^.Enabled:=False;     ConcedeCmdPtr^.Enabled:=False;
               ClaimBtnPtr^.Font.Color:=clGray; ConcedeBtnPtr^.Font.Color:=clGray end;

 if (st=2) and (reviewmode2=1) and not FreePlay
    then begin StartFreePlayCmdPtr^.Enabled:=True;  StartFreePlayBtnPtr^.Font.Color:=clBlack end
    else begin StartFreePlayCmdPtr^.Enabled:=False; StartFreePlayBtnPtr^.Font.Color:=clGray  end;

 if (st<=0) or ((pmode=2) and NetConnected)
    then begin RebidCmdPtr^.Enabled:=False; RebidBtnPtr^.Font.Color:=clGray  end
    else begin RebidCmdPtr^.Enabled:=True;  RebidBtnPtr^.Font.Color:=clBlack end;

 if (st<=0) or (st=1) or ((pmode=2) and (NetConnected or NetPlayOpened))
    then begin ReplayCmdPtr^.Enabled:=False; ReplayBtnPtr^.Font.Color:=clGray  end
    else begin ReplayCmdPtr^.Enabled:=True;  ReplayBtnPtr^.Font.Color:=clBlack end;

 if (st=-1) or (dealno=ndeal) or ((pmode=2) and NetConnected)
    then begin NextBoardCmdPtr^.Enabled:=False; NextBoardBtnPtr^.Font.Color:=clGray  end
    else begin NextBoardCmdPtr^.Enabled:=True;  NextBoardBtnPtr^.Font.Color:=clBlack end;

 if (st=-1) or ((pmode=2) and NetConnected)
    then begin SelectBoardCmdPtr^.Enabled:=False; SelectBoardBtnPtr^.Font.Color:=clGray end
    else begin SelectBoardCmdPtr^.Enabled:=True;  SelectBoardBtnPtr^.Font.Color:=clBlack  end;

 if (st<=0) or ((pmode=2) and (NetConnected or NetPlayOpened))
    then begin CancelAndExposeCmdPtr^.Enabled:=False; CancelAndExposeBtnPtr^.Font.Color:=clGray  end
    else begin CancelAndExposeCmdPtr^.Enabled:=True;  CancelAndExposeBtnPtr^.Font.Color:=clBlack end;

 if (st<>1) or (reviewmode1=1) or (reviewmode2=1) or
    ((pmode=2) and (NetConnected or NetPlayOpened))
    then  SetContractCmdPtr^.Enabled:=False
    else  SetContractCmdPtr^.Enabled:=True;

 if st=-1
    then  PrivateScoreCmdPtr^.Enabled:=False
    else  PrivateScoreCmdPtr^.Enabled:=True;

 if (st>0) and (pairfilemode=1)
    then  TravelingScoreCmdPtr^.Enabled:=True
    else  TravelingScoreCmdPtr^.Enabled:=False;

 if (st>=0) and (pairfilemode=1) and (pairmatchtype<>2)
    then  RankingSheetCmdPtr^.Enabled:=True
    else  RankingSheetCmdPtr^.Enabled:=False;

 if (teammatch=1) or (PBNmode>=2)
    then  ViewClosedRoomPlayCmdPtr^.Enabled:=True
    else  ViewClosedRoomPlayCmdPtr^.Enabled:=False;

 if ((st>=0) and (teamfilemode=1)) or ((st>=0) and (PBNmode=3)) or
    ((st>0) and (pairfilemode=1))
    then  OriginalScoreCmdPtr^.Enabled:=True
    else  OriginalScoreCmdPtr^.Enabled:=False;

 if (reviewmode1=1) or (reviewmode2=1) or
    (NetConnected or NetPlayOpened) or (dummychangeflag=1)
    then  PlayerModeCmdPtr^.Enabled:=False
    else  PlayerModeCmdPtr^.Enabled:=True;

 if (pmode=4) or (NetConnected or NetPlayOpened) or (dummychangeflag=1)
    then  ChangeSeatCmdPtr^.Enabled:=False
    else  ChangeSeatCmdPtr^.Enabled:=True;

 if (reviewmode1=1) or ((pmode=2) and NetConnected)  then
 begin
   LevelCmdPtr^.Enabled:=False;
   BiddingAggressivenessCmdPtr^.Enabled:=False;
   SignalsCmdPtr^.Enabled:=False;
 end else
 begin
   LevelCmdPtr^.Enabled:=True;
   BiddingAggressivenessCmdPtr^.Enabled:=True;
   SignalsCmdPtr^.Enabled:=True;
 end;

 if NetConnected  then DisconnectCmdPtr^.Enabled:=True
                  else DisconnectCmdPtr^.Enabled:=False;
 if NetPlayOpened then CloseNetworkPlayCmdPtr^.Enabled:=True
                  else CloseNetworkPlayCmdPtr^.Enabled:=False;

 if (NetPlayerType=1) and (not NetConnected)
                  then ConnectCmdPtr^.Enabled:=True
                  else ConnectCmdPtr^.Enabled:=False;
 if (NetPlayerType=0) and (not NetPlayOpened)
                  then OpenNetworkPlayCmdPtr^.Enabled:=True
                  else OpenNetworkPlayCmdPtr^.Enabled:=False;
 if NetPlayOpened or NetConnected
                  then MessageBoxCmdPtr^.Enabled:=True
                  else MessageBoxCmdPtr^.Enabled:=False;

 if RobotMode<>0 then
 begin
   TeamMatch2CmdPtr^.Visible:=False;
   N3TeamMatchCmdPtr^.Visible:=False;
   PairsGameCmdPtr^.Visible:=False;
   LoadPbnFileCmdPtr^.Visible:=False;
   ReviewHandRecordsCmdPtr^.Visible:=False;
   FollowHandRecordsCmdPtr^.Visible:=False;
   PlayHandRecordsCmdPtr^.Visible:=False;
   NewSessLine1Ptr^.Visible:=False;
   NewSessLine2Ptr^.Visible:=False;
   NewSessLine3Ptr^.Visible:=False;
   NewSessLine4Ptr^.Visible:=False;
 end;

 if OneHandPlay<>0  then
 begin
   PracticeCmdPtr^.Enabled:=False;
   N3TeamMatchCmdPtr^.Enabled:=False;
   PairsGameCmdPtr^.Enabled:=False;
   LoadPbnFileCmdPtr^.Enabled:=False;
   PlayHandRecordsCmdPtr^.Enabled:=False;
   TeamMatch2CmdPtr^.Enabled:=False;
   ReviewHandRecordsCmdPtr^.Enabled:=False;
   FollowHandRecordsCmdPtr^.Enabled:=False;

   HintCmdPtr^.Enabled:=False;
   UndoCmdPtr^.Enabled:=False;
   ClaimCmdPtr^.Enabled:=False;
   ConcedeCmdPtr^.Enabled:=False;
   StartFreePlayCmdPtr^.Enabled:=False;
   EnableReclaimCmdPtr^.Enabled:=False;
   RebidCmdPtr^.Enabled:=False;
   ReplayCmdPtr^.Enabled:=False;
   NextBoardCmdPtr^.Enabled:=False;
   SelectBoardCmdPtr^.Enabled:=False;
   CancelAndExposeCmdPtr^.Enabled:=False;
   SetContractCmdPtr^.Enabled:=False;
   PlayerModeCmdPtr^.Enabled:=False;
   ChangeSeatCmdPtr^.Enabled:=False;

   HintBtnPtr^.Font.Color:=clGray;
   UndoBtnPtr^.Font.Color:=clGray;
   ClaimBtnPtr^.Font.Color:=clGray;
   ConcedeBtnPtr^.Font.Color:=clGray;
   StartFreePlayBtnPtr^.Font.Color:=clGray;
   RebidBtnPtr^.Font.Color:=clGray;
   ReplayBtnPtr^.Font.Color:=clGray;
   NextBoardBtnPtr^.Font.Color:=clGray;
   SelectBoardBtnPtr^.Font.Color:=clGray;
   CancelAndExposeBtnPtr^.Font.Color:=clGray;

   SaveHandsCmdPtr^.Enabled:=True;
   SaveHandRecordsCmdPtr^.Enabled:=True;
   ViewHandRecordsCmdPtr^.Enabled:=True;
   PrintHandsCmdPtr^.Enabled:=True;
   PrintHandRecordsCmdPtr^.Enabled:=True;
   AboutThisSessionCmdPtr^.Enabled:=True;

   if (OneHandPlay=1) or
      ((OneHandPlay=2) and (ClientSocket2Ptr^.Active)) then
   begin
     ChangeSeatCmdPtr^.Enabled:=False;
   end else
   begin
     ChangeSeatCmdPtr^.Enabled:=True;
   end;

   if ((OneHandPlay=1) and (ClientSocket1Ptr^.Active)) or
      ((OneHandPlay=2) and (ClientSocket2Ptr^.Active)) then
   begin
     ConnectCmdPtr^.Enabled:=False;
     DisconnectCmdPtr^.Enabled:=True;
   end else
   begin
     ConnectCmdPtr^.Enabled:=True;
     DisconnectCmdPtr^.Enabled:=False;
   end;
 end;

end;

procedure ClearButton;
begin
 AuctionStartBtnPtr^.Visible:=False;
 PlayStartBtnPtr^.Visible:=False;
 ContinueBtnPtr^.Visible:=False;
 ButtonBorderPtr^.Visible:=False;
 SessionStartLabelPtr^.Visible:=False;
 MainMenuEnabled;
end;

{********** Hand data loader **********

       Evenif error occurs,  hand data is safe.
}

procedure  handload(inname: char255; var BoardNo: int32;
                    memoflag, destflag: integer);

var
 infile:              text;
 vultx :    array[1..32] of byte;            { Buffer area to load hand }
 dealertx : array[1..32] of byte;            { Buffer area to load hand }
 handtx :   array[1..32,0..3,0..3] of word;  { Buffer area to load hand }

 a, b:                char255;
 hand:                array[0..3,0..3] of integer;  { [i,j] i=suit, j=side}
 ncard:               array[0..3] of integer;

 ndealw, err,
 vul, dealer,
 suit, side, nbase,
 side1, side2,
 total, bit13,
 i, j:                integer;

 BoardNoW:            int32;

const
 defdealer:           array[0..31] of integer =
                      ( 0, 2, 1, 3, 0, 2, 1, 3, 0, 2, 1, 3, 0, 2, 1, 3,
                        0, 2, 1, 3, 0, 2, 1, 3, 0, 2, 1, 3, 0, 2, 1, 3 );

 defvul:              array[0..31] of integer =
                      ( 0, 1, 2, 3, 1, 2, 3, 0, 2, 3, 0, 1, 3, 0, 1, 2,
                        0, 1, 2, 3, 1, 2, 3, 0, 2, 3, 0, 1, 3, 0, 1, 2 );

 cardchr:             array[0..15] of string =
                      ( 'A', 'K', 'Q', 'J', '1', '9', '8', '7', '6', '5',
                        '4', '3', '2', ' ', '-', '' );

 dealerchr:           array[0..4] of char = ( 'N', 'S', 'E', 'W', ' ' );
 vulchr:              array[0..4] of string =
                      ( 'NONE', 'NS  ', 'EW  ', 'BOTH', '    ' );
 sp40:                string = '                                        ';

label
 HCNV1, HCNV3, HCNV4, HCNV5, HCNV7, HCNV9, SAVE1, EXIT;

{***** Hand conversion *****}

begin
 cmerr:=0;
 {$I-}
 if inname=''  then  begin  cmerr:=9; goto EXIT; end;
 AssignFile(infile, inname);
 Reset(infile);
 err:=ioresult;
 if err<>0  then  begin  cmerr:=9; goto EXIT; end;
 {$I+}
 ndealw  := 0;
 if memoflag=1  then  nTitleLine:=0;

 HCNV1:
 if  eof(infile)    then  goto SAVE1;
 readln(infile, a);
 tabcon(a);
 b:=a;
 a:=copy(a+sp40+sp40,1,80);
 if a=(sp40+sp40)  then  goto HCNV1;
 if  copy(a,8,1)='*'   then
 begin
   if (ndealw=0) and (memoflag=1) and (nTitleLine<TbufMax) then
   begin
     nTitleLine:=nTitleLine+1;
     titlebuf[nTitleLine]:=copy(b,9,80);
   end;
   goto HCNV1;
 end;

 for side := 0 to 3  do  ncard[side]:=0;
 if  ndealw>=32  then  goto SAVE1;
 ndealw := ndealw + 1;
 if a[9]=' '  then  a[9]:='0';
 if a[10]=' ' then  begin  a[10]:=a[9]; a[9]:='0'; end;
 val(copy(a,9,2), i, err);
 if (i>99) or (0>i) or (err<>0)  then
 begin
   cmerr:=7;
   errMessage:='['+a+']'+char(13)+v454;
   goto EXIT;
 end;
 BoardNoW[ndealw]:=i;

 b := UpperCase(copy(a,17,4));
 for vul := 0 to 4 do
   if  b = vulchr[vul]   then  goto HCNV3;

 cmerr:=7;
 errMessage:='['+a+']'+char(13)+v456;
 goto EXIT;

 HCNV3:
 if  vul = 4   then  vul := defvul[ndealw-1];
 b := UpperCase(copy(a,25,1));
 for dealer := 0 to 4 do
   if  b = dealerchr[dealer]   then  goto HCNV4;

 cmerr:=7;
 errMessage:='['+a+']'+char(13)+v458;
 goto EXIT;
 
 HCNV4:
 vultx[ndealw] := vul;
 dealertx[ndealw] := dealer;
 
 for  suit := 3 downto 0  do
 begin

   HCNV5:
   if  eof(infile)  then
   begin
     cmerr:=7;
     errMessage:=v460;
     goto EXIT;
   end;
   readln(infile,a);
   tabcon(a);
   a:=UpperCase(a);
   if  copy(a,8,1) = '*'   then  goto HCNV5;

   for  side := 0 to 3 do
     begin
     if side=0  then  nbase := 41 else
     if side=1  then  nbase := 9  else
     if side=2  then  nbase := 57 else
      { side=3 }      nbase := 25;
     hand[suit,side] := 0;

     for  i := 0 to 13 do
       begin
       b := copy(a,nbase+i,1);
 
       for  j := 0 to 15 do
         if  b=cardchr[j]   then  goto HCNV7;
         if  b='T'          then  begin  j:=4;  goto HCNV7  end;

       cmerr:=7;
       errMessage:='['+a+']'+char(13)+v462;
       goto EXIT;

       HCNV7:
       if  j >= 13  then  goto HCNV9;
       if  b='1'  then
       begin
         nbase := nbase + 1;
         if  copy(a,nbase+i,1)<>'0'  then
         begin
           cmerr:=7;
           errMessage:='['+a+']'+char(13)+v462;
           goto EXIT;
         end;
       end;
       if  (hand[suit,side] and (1 shl j)) <> 0  then
       begin
         cmerr:=7;
         errMessage:='['+a+']'+char(13)+v464;
         goto EXIT;
       end;
       hand[suit,side] := hand[suit,side] + (1 shl j);
       ncard[side]     := ncard[side] + 1;
     end;
     cmerr:=7;
     errMessage:='['+a+']'+char(13)+v466;
     goto EXIT;
 
   HCNV9:
   end;

   for  side1 := 0 to 2 do
     for  side2 := side1+1 to 3 do
       if  (hand[suit,side1] and hand[suit,side2]) <> 0  then
       begin
         cmerr:=7;
         errMessage:='['+a+']'+char(13)+v464;
         goto EXIT;
       end;
 
   total := hand[suit,0] or hand[suit,1] or hand[suit,2] or hand[suit,3];
   bit13 := $2000 - 1;
   if  total <> bit13  then
   begin
     cmerr:=7;
     errMessage:='['+a+']'+char(13)+v470;
     goto EXIT;
   end;

   for  side := 0 to 3 do
     handtx[ndealw,side,suit]:=hand[suit,side];  {** Change subscripts order **}

 end;
 for  side := 0 to 3 do
   if ncard[side]<>13  then
   begin
     cmerr:=7;
     errMessage:='['+a+']'+char(13)+v472;
     goto EXIT;
   end;
 
 goto HCNV1;

{***** save to memory *****}

 SAVE1:
 if ndealw=0  then  begin  cmerr:=5;  goto EXIT;  end;

 if destflag=0  then  { Save to the data area }
 begin
   NDEALT_ := ndealw;
   for i:=1 to ndealw do
   begin
     VULT_[i]:=vultx[i];
     DEALERT_[i]:=dealertx[i];
     for  side := 0 to 3 do
       for  suit := 0 to 3 do
         HANDT_[i,side,suit]:=handtx[i,side,suit];
   end;
 end else             { Save to the work area }
 begin
   ndealtw := ndealw;
   for i:=1 to ndealw do
   begin
     vultw[i]:=vultx[i];
     dealertw[i]:=dealertx[i];
     for  side := 0 to 3 do
       for  suit := 0 to 3 do
         handtw[i,side,suit]:=handtx[i,side,suit];
   end;
 end;

 CloseFile(infile);

 for i:=1 to 32 do BoardNo[i]:=BoardNoW[i];

 EXIT:
 if cmerr=9  then
 begin
   SoundEffect(6);
  StrPCopy(Mes,v270);
   Application.MessageBox(Mes,zError,MB_OK+MB_ICONSTOP);
 end;
 if cmerr=7  then
 begin
   CloseFile(infile);
   SoundEffect(6);
  StrPCopy(Mes,v145+char(13)+errMessage);
   Application.MessageBox(Mes,zError,MB_OK+MB_ICONSTOP);
 end;
 if cmerr=5  then
 begin
   CloseFile(infile);
   SoundEffect(6);
   StrPCopy(Mes,v265);
   Application.MessageBox(Mes,zError,MB_OK+MB_ICONSTOP);
 end;

end;

{********** Convert binary hand data to character hand data **********}

procedure  ConvertHand(handBin: handBintype; var hand: HandType);
var
 side, suit,
 i:           integer;
 cards:       string;

begin
 for side:=0 to 3 do
   for suit:=0 to 3 do
   begin
     cards:='';
     for i:=0 to 12 do  { Card }
     begin
       if (handBin[side,suit] and ($1 shl i))<>0  then
       begin
         if (i=4) and (t10sw=2)  then  cards:=cards+'10'
                                 else  cards:=cards+RankChar[i];
       end;
     end;
     if cards=''  then  cards:='-';
     hand[side,suit]:=ShortString(copy(cards+'              ',1,14));
   end;
end;

{********** Save hand data **********}
{
           vultw[1..base], dealertw[1..base], handtw[1..base,*,*] are filled.
           Usually base=0, base>0 when saving as append mode.
}
procedure  savehand(a: char255; markboard, BoardNo, BoardNoBase: int32;
                    base, renum: integer);

var
 hand:                HandType;
 handBin:             handBintype;

 dealno, suit, side,
 i, k:                integer;

const
 dealerchr:           array[0..3] of char = ( 'N', 'S', 'E', 'W' );
 vulchr:              array[0..3] of string =
                      ( 'NONE', 'NS  ', 'EW  ', 'BOTH' );

label
  EXIT;

begin
 cmerr:=0;
 k:=base;
 for i := 0 to ndeal-1  do
   if markboard[i+1]<>0  then
     begin
       if k>=32  then  begin  cmerr :=  11;  goto EXIT;  end;
       vultw[k+1]    := VULT_[i+1];
       dealertw[k+1] := DEALERT_[i+1];
       for  side := 0 to 3 do
         for  suit := 0 to 3 do
           handtw[k+1,side,suit]:=HANDT_[i+1,side,suit];
       k := k + 1;
       BoardNoBase[k]:=BoardNo[i+1];
     end;
 ndealtw := k;
 if k=0  then  goto EXIT;


 {$I-}
 if a=''   then  begin  cmerr:=12;  goto EXIT;  end;
 AssignFile(tfile,a);
 WaitNmsec(IODelay);
 rewrite(tfile);
 err:=ioresult;
 if err<>0 then  begin  cmerr:=12;  goto EXIT;  end;
 {$I+}

 for i:=1 to nTitleLine do
 begin
  writeln(tfile, '       *',titlebuf[i]);
 end;

 for dealno:= 1 to ndealtw do
 begin
   if (dealno=1) and (nTitleLine>0)  then
      if  titlebuf[nTitleLine]<>''  then  writeln(tfile, '       *');
   if  dealno>1  then  writeln(tfile, '       *');
   if renum=0  then  writeln(tfile, '        ',BoardNoBase[dealno]:2,'      ',
                             vulchr[vultw[dealno]],'    ',dealerchr[dealertw[dealno]])
               else  writeln(tfile, '        ',dealno:2,'      ',
                             vulchr[vultw[dealno]],'    ',dealerchr[dealertw[dealno]]);

   writeln(tfile, '       *');
   if LocalizationCode=2
     then  writeln(tfile,'       *Sud             Ouest           Nord            Est')
     else  writeln(tfile,'       *South           West            North           East');

   for  side := 0 to 3 do
     for  suit := 0 to 3 do
        handBin[side,suit]:=handtw[dealno,side,suit];
   ConvertHand(handBin, hand);

   for i:=3 downto 0 do
     writeln(tfile, '        ', hand[1,i],'  ',
                    hand[3,i],'  ',hand[0,i],'  ',hand[2,i],'  ');
 end;

 CloseFile(tfile);

 EXIT:
 if cmerr=11  then
 begin
   SoundEffect(6);
   StrPCopy(Mes,v268);
   Application.MessageBox(Mes,zError,MB_OK+MB_ICONSTOP);
 end;
 if cmerr=12  then
 begin
   SoundEffect(6);
   StrPCopy(Mes,v270+char(13)+a);
   Application.MessageBox(Mes,zError,MB_OK+MB_ICONSTOP);
 end;

end;

{***** Convert Contract from Standard (English) to Local notation *****}

procedure  ConvContractSTtoLocal(contractST: char4; var contractL: char5);
var
  i:    integer;
begin
 if (SymbolNo=0)  and (contractST='P.O.')  then  contractL:='P.O. '  else
 if (SymbolNo<>0) and (contractST='P.O.')  then  contractL:=SymPass[SymbolNo]  else
 begin
   for i:=0 to 4 do
     if copy(contractST,2,1)=copy(SymSuit[0,i],1,1)  then
     begin
       if  copy(SymSuit[SymbolNo,i],2,1)=' '
         then  contractL:=copy(contractST,1,1)+copy(SymSuit[SymbolNo,i],1,1)+copy(contractST,3,2)+' '
         else  contractL:=copy(contractST,1,1)+SymSuit[SymbolNo,i]+copy(contractST,3,2);
     end;
 end;
end;

{***** Save Hand Records to File lst.
       ii: board no.                     *****}

procedure  SaveHandRecords(var lst: text; indent: string; ii: integer);
var
 hand:                HandType;
 handBin:             handBintype;
 contractw:           char5;
 vul, dealer,
 side, suit, i, j,
 k, kk:               integer;

label  NEXT, EXIT;

procedure  BidAndPlay(i: integer);
var
  j, k:   integer;
  pw:     array[0..4] of char3;
const
  SWNE:   array[0..3] of string = ( ' S', ' W', ' N', ' E' ); { Standard Symbol }

label  NEXT1, NEXT2, NEXT3, EXIT;

begin
 if (i>12) and (bidsave[i,0,ii]='   ') and  (bidsave[i,1,ii]='   ')
           and (bidsave[i,2,ii]='   ') and  (bidsave[i,3,ii]='   ')
 then  goto  EXIT;

 if (i>12)  then  write(lst, indent,z384,z384,z384,z384,'   ');
 for  j := 0 to 3 do
 begin
   pw[j]:=bidsave[i,j,ii];
   if SymbolNo<>0  then
     for k:=0 to 4 do
       if copy(pw[j],2,2)=SymSuit[0,k]  then
       begin
         pw[j]:=copy(pw[j],1,1)+SymSuit[SymbolNo,k];
         goto NEXT1;
       end;
   NEXT1:
 end;
 for  j := 0 to 3 do
   write(lst, pw[j], ' ');

 if (i>12) or (sby[ii]=5)  then
 begin
   writeln(lst);
 end else
 begin
   for  j := 0 to 3 do
   begin
     pw[j]:=playsave[i,j,ii];
     if t10sw=1 then  {T}
        for k:=0 to 3 do
           if  playsave[i,j,ii]=CardChar[k,4]  then  pw[j]:=CardChar[k,13];
     if t10sw=2 then  {10}
        for k:=0 to 3 do
           if  playsave[i,j,ii]=CardChar[k,13] then  pw[j]:=CardChar[k,4];
     if (SymbolNo<>0) and (playsave[i,0,ii]<>'C l') and (playsave[i,0,ii]<>'C o') then
       for k:=0 to 3 do
         if copy(pw[j],1,1)=copy(SymSuit[0,k],1,1)  then
         begin
           pw[j]:=copy(SymSuit[SymbolNo,k],1,1)+copy(pw[j],2,2);
           goto NEXT2;
         end;
     NEXT2:
     if (SymbolNo<>0) and (playsave[i,0,ii]<>'C l') and (playsave[i,0,ii]<>'C o') then
       for k:=0 to 4 do
         if copy(pw[j],2,1)=String(SymCard[0,k])  then
         begin
           pw[j]:=copy(pw[j],1,1)+String(SymCard[SymbolNo,k])+copy(pw[j],3,1);
           goto NEXT3;
         end;
     NEXT3:
   end;
   write(lst, '  ');

   for  j := 0 to 3 do
     if SWNE[j]=playsave[i,4,ii]  then  write(lst, '*', pw[j])
                                  else  write(lst, ' ', pw[j]);

   pw[4]:=' -';
   for  j := 0 to 3 do
     if (' '+schr[j])=playsave[i,4,ii]  then  pw[4]:=' '+SymSide[SymbolNo,j];
   writeln(lst, ' ', pw[4]);

 end;
 EXIT:
end; {BidAndPlay}


begin  {SaveHandRecords}

 vul:=VULT_[ii];
 dealer:=DEALERT_[ii];
 for  i := 0 to 3 do
   for  j := 0 to 3 do
     handBin[i,j]:=HANDT_[ii,i,j];

 ConvertHand(handBin, hand);

 for  i := 0 to 3 do
   for  j := 0 to 3 do
     for  k := 1 to 14 do
     begin
       for  kk := 0 to 4 do
         if hand[i,j,k] = SymCard[0,kk]  then
         begin
           hand[i,j,k] := SymCard[SymbolNo,kk,1];
           goto NEXT;
         end;
       NEXT:
     end;


 if LocalizationCode=2
   then  write(lst,indent,' Etui  n° ', BoardNo[ii]:2,z384,z384,z384)
   else  write(lst,indent,' Board No.', BoardNo[ii]:2,z384,z384,z384);
 if sby[ii]=5  then
 begin
   ConvContractSTtoLocal(scnt[ii], contractw);
   if LocalizationCode=2  then  write(lst,' Contrat   ', contractw)
                          else  write(lst,' Contract  ', contractw);
 end  else
 begin
   ConvContractSTtoLocal(scnt[ii], contractw);
   if LocalizationCode=2  then
   begin
     write(lst,' Contrat   ', contractw);
     if smd[ii]>0  then  write(lst,'    Fait   ',  smd[ii]:2)
                   else  write(lst,'    ChutE ', -smd[ii]:2);
   end else
   begin
     write(lst,' Contract  ', contractw);
     if smd[ii]>0  then  write(lst,'    Made   ',  smd[ii]:2)
                   else  write(lst,'    Down   ', -smd[ii]:2);
   end;
 end;
 writeln(lst);

 if LocalizationCode=2
   then   write(lst,indent,' Donneur ', SymSidechr[SymbolNo,dealer],
                    '         ',z384,z384)
   else   write(lst,indent,' Dealer ', SymSidechr[SymbolNo,dealer],
                    z384,z384,z384);

 if sby[ii]<>5  then
 begin
   if LocalizationCode=2
     then  write(lst,'Déclarant ', SymSidechr[SymbolNo,sby[ii]])
     else  write(lst,'Declarer  ', SymSidechr[SymbolNo,sby[ii]]);
   write(lst,'    '+SymNS[SymbolNo]+'  ',spts[ii]:5);
 end;
 writeln(lst);

 write(lst,indent,' ', SymVulchr[SymbolNo,vul],'  '+SymSidechr[SymbolNo,0]+'          ');
 if LocalizationCode=2
   then  write(lst,z384,'--- Enchère ---    ----- Jouer ------')
   else  write(lst,z384,'--- Auction ---    ------ Play ------');
 writeln(lst);

 write(lst, indent,z384, '      ',SymSuit[SymbolNo,3], hand[0,3], z384,' ');
 write(lst, SymSide[SymbolNo,1]+'   '+SymSide[SymbolNo,3]+'   '+
            SymSide[SymbolNo,0]+'   '+SymSide[SymbolNo,2]+'      '+
            SymSide[SymbolNo,1]+'   '+SymSide[SymbolNo,3]+'   '+
            SymSide[SymbolNo,0]+'   '+SymSide[SymbolNo,2]+'  Win');
 writeln(lst);

 write(lst, indent,z384, '      ',SymSuit[SymbolNo,2], hand[0,2], z384,' ');
 BidAndPlay(0);
 write(lst, indent,z384, '      ',SymSuit[SymbolNo,1], hand[0,1], z384,' ');
 BidAndPlay(1);
 write(lst, indent,z384, '      ',SymSuit[SymbolNo,0], hand[0,0], z384,' ');
 BidAndPlay(2);
 write(lst, indent,'       '+SymSidechr[SymbolNo,3]+'                 '
                            +SymSidechr[SymbolNo,2]+'         ');
 BidAndPlay(3);

 write(lst, indent,'     ',SymSuit[SymbolNo,3], hand[3,3], '      ',
                           SymSuit[SymbolNo,3], hand[2,3]);
 BidAndPlay(4);
 write(lst, indent,'     ',SymSuit[SymbolNo,2], hand[3,2], '      ',
                           SymSuit[SymbolNo,2], hand[2,2]);
 BidAndPlay(5);
 write(lst, indent,'     ',SymSuit[SymbolNo,1], hand[3,1], '      ',
                           SymSuit[SymbolNo,1], hand[2,1]);
 BidAndPlay(6);
 write(lst, indent,'     ',SymSuit[SymbolNo,0], hand[3,0], '      ',
                           SymSuit[SymbolNo,0], hand[2,0]);
 BidAndPlay(7);
 write(lst, indent,z384,'        '+SymSidechr[SymbolNo,1]+'          ',z384);
 BidAndPlay(8);

 write(lst, indent,z384,'      ',SymSuit[SymbolNo,3], hand[1,3], z384,' ');
 BidAndPlay(9);
 write(lst, indent,z384,'      ',SymSuit[SymbolNo,2], hand[1,2], z384,' ');
 BidAndPlay(10);
 write(lst, indent,z384,'      ',SymSuit[SymbolNo,1], hand[1,1], z384,' ');
 BidAndPlay(11);
 write(lst, indent,z384,'      ',SymSuit[SymbolNo,0], hand[1,0], z384,' ');
 BidAndPlay(12);

 for i :=13 to 14  do
 begin
   BidAndPlay(i);
 end;
 writeln(lst);

 for i:=1 to AltMesSaveNo[ii] do
 begin
   writeln(lst,indent,'* ', AltMesSave[0,i,ii]);
   if  AltMesSave[1,i,ii]<>''  then  writeln(lst,indent,'* ', AltMesSave[1,i,ii]);
 end;
 if AltMesSaveNo[ii]<>0  then  writeln(lst);

 if AutomaticRecording=0  then  goto EXIT;

{***** Write bidding information *****}

 writeln(lst,indent,'*    Call A/F     HCP    DP      TP     Club     Diamond  Heart    Spade    Ace');
 i:=1;
 While (BidInfoSave[0,i,ii]<>'') and (i<=40) do
 begin
   writeln(lst,indent,'* ',BidInfoSave[0,i,ii],
                      '  ',BidInfoSave[1,i,ii],
                       ' ',BidInfoSave[2,i,ii],
                       ' ',BidInfoSave[3,i,ii],
                      '  ',BidInfoSave[4,i,ii],
                       ' ',BidInfoSave[5,i,ii],
                      '  ',BidInfoSave[6,i,ii],
                       ' ',BidInfoSave[7,i,ii],
                       ' ',BidInfoSave[8,i,ii],
                       ' ',BidInfoSave[9,i,ii],
                       ' ',BidInfoSave[10,i,ii]);
   i:=i+1;
 end;


 writeln(lst,indent,'*');
 writeln(lst,indent,'* Play Stage:   Certain Conditions         Probable Conditions');
 writeln(lst,indent,'*               North South East  West     North South East  West');
 writeln(lst,indent,'* HCP min-max ',qhcpmn[0,ii]:3,'-',qhcpmx[0,ii]:2,
                                     qhcpmn[1,ii]:3,'-',qhcpmx[1,ii]:2,
                                     qhcpmn[2,ii]:3,'-',qhcpmx[2,ii]:2,
                                     qhcpmn[3,ii]:3,'-',qhcpmx[3,ii]:2,
                               '   ',phcpmn[0,ii]:3,'-',phcpmx[0,ii]:2,
                                     phcpmn[1,ii]:3,'-',phcpmx[1,ii]:2,
                                     phcpmn[2,ii]:3,'-',phcpmx[2,ii]:2,
                                     phcpmn[3,ii]:3,'-',phcpmx[3,ii]:2);
 writeln(lst,indent,'*  TP min-max                            ',
                                     ptpmn[0,ii]:3,'-', ptpmx[0,ii]:2,
                                     ptpmn[1,ii]:3,'-', ptpmx[1,ii]:2,
                                     ptpmn[2,ii]:3,'-', ptpmx[2,ii]:2,
                                     ptpmn[3,ii]:3,'-', ptpmx[3,ii]:2);
 writeln(lst,indent,'*   S min-max ',qsuitmn[0,3,ii]:3,'-',qsuitmx[0,3,ii]:2,
                                     qsuitmn[1,3,ii]:3,'-',qsuitmx[1,3,ii]:2,
                                     qsuitmn[2,3,ii]:3,'-',qsuitmx[2,3,ii]:2,
                                     qsuitmn[3,3,ii]:3,'-',qsuitmx[3,3,ii]:2,
                               '   ',psuitmn[0,3,ii]:3,'-',psuitmx[0,3,ii]:2,
                                     psuitmn[1,3,ii]:3,'-',psuitmx[1,3,ii]:2,
                                     psuitmn[2,3,ii]:3,'-',psuitmx[2,3,ii]:2,
                                     psuitmn[3,3,ii]:3,'-',psuitmx[3,3,ii]:2);
 writeln(lst,indent,'*   H min-max ',qsuitmn[0,2,ii]:3,'-',qsuitmx[0,2,ii]:2,
                                     qsuitmn[1,2,ii]:3,'-',qsuitmx[1,2,ii]:2,
                                     qsuitmn[2,2,ii]:3,'-',qsuitmx[2,2,ii]:2,
                                     qsuitmn[3,2,ii]:3,'-',qsuitmx[3,2,ii]:2,
                               '   ',psuitmn[0,2,ii]:3,'-',psuitmx[0,2,ii]:2,
                                     psuitmn[1,2,ii]:3,'-',psuitmx[1,2,ii]:2,
                                     psuitmn[2,2,ii]:3,'-',psuitmx[2,2,ii]:2,
                                     psuitmn[3,2,ii]:3,'-',psuitmx[3,2,ii]:2);
 writeln(lst,indent,'*   D min-max ',qsuitmn[0,1,ii]:3,'-',qsuitmx[0,1,ii]:2,
                                     qsuitmn[1,1,ii]:3,'-',qsuitmx[1,1,ii]:2,
                                     qsuitmn[2,1,ii]:3,'-',qsuitmx[2,1,ii]:2,
                                     qsuitmn[3,1,ii]:3,'-',qsuitmx[3,1,ii]:2,
                               '   ',psuitmn[0,1,ii]:3,'-',psuitmx[0,1,ii]:2,
                                     psuitmn[1,1,ii]:3,'-',psuitmx[1,1,ii]:2,
                                     psuitmn[2,1,ii]:3,'-',psuitmx[2,1,ii]:2,
                                     psuitmn[3,1,ii]:3,'-',psuitmx[3,1,ii]:2);
 writeln(lst,indent,'*   C min-max ',qsuitmn[0,0,ii]:3,'-',qsuitmx[0,0,ii]:2,
                                     qsuitmn[1,0,ii]:3,'-',qsuitmx[1,0,ii]:2,
                                     qsuitmn[2,0,ii]:3,'-',qsuitmx[2,0,ii]:2,
                                     qsuitmn[3,0,ii]:3,'-',qsuitmx[3,0,ii]:2,
                               '   ',psuitmn[0,0,ii]:3,'-',psuitmx[0,0,ii]:2,
                                     psuitmn[1,0,ii]:3,'-',psuitmx[1,0,ii]:2,
                                     psuitmn[2,0,ii]:3,'-',psuitmx[2,0,ii]:2,
                                     psuitmn[3,0,ii]:3,'-',psuitmx[3,0,ii]:2);

 writeln(lst,indent,'*         Ace ',bnace[0,ii]:6,bnace[1,ii]:6,
                                     bnace[2,ii]:6,bnace[3,ii]:6);
 writeln(lst,indent,'*    Key Card  ',nkeycrd1[0,ii]:3,',',nkeycrd2[0,ii]:1,' ',
                                      nkeycrd1[1,ii]:3,',',nkeycrd2[1,ii]:1,' ',
                                      nkeycrd1[2,ii]:3,',',nkeycrd2[2,ii]:1,' ',
                                      nkeycrd1[3,ii]:3,',',nkeycrd2[3,ii]:1);

 writeln(lst);

 EXIT:
end;

{***** Print Hands
       j1: board no to print on left
       j2: board no to print on right  *****}

procedure  PrintHands(var lst: text; indent: string; j1, j2, j3: integer);
var
 hand1, hand2, hand3:        HandType;
 handBin:                    handBintype;
 vul1, vul2, vul3,
 dealer1, dealer2, dealer3,
 side, suit,
 i, j, k, kk:                integer;

label  NEXT1, NEXT2, NEXT3;

begin

 vul1:=VULT_[j1];
 dealer1:=DEALERT_[j1];
 for  i := 0 to 3 do
   for  j := 0 to 3 do
     handBin[i,j]:=HANDT_[j1,i,j];
 ConvertHand(handBin, hand1);

 for  i := 0 to 3 do
   for  j := 0 to 3 do
     for  k := 1 to 14 do
     begin
       for  kk := 0 to 4 do
         if hand1[i,j,k] = SymCard[0,kk]  then
         begin
           hand1[i,j,k] := SymCard[SymbolNo,kk,1];
           goto NEXT1;
         end;
       NEXT1:
     end;

 if j2<>0  then
 begin
   vul2:=VULT_[j2];
   dealer2:=DEALERT_[j2];
   for  i := 0 to 3 do
     for  j := 0 to 3 do
       handBin[i,j]:=HANDT_[j2,i,j];
   ConvertHand(handBin, hand2);

   for  i := 0 to 3 do
     for  j := 0 to 3 do
       for  k := 1 to 14 do
       begin
         for  kk := 0 to 4 do
           if hand2[i,j,k] = SymCard[0,kk]  then
           begin
             hand2[i,j,k] := SymCard[SymbolNo,kk,1];
             goto NEXT2;
           end;
         NEXT2:
       end;
 end;

 if j3<>0  then
 begin
   vul3:=VULT_[j3];
   dealer3:=DEALERT_[j3];
   for  i := 0 to 3 do
     for  j := 0 to 3 do
       handBin[i,j]:=HANDT_[j3,i,j];
   ConvertHand(handBin, hand3);

   for  i := 0 to 3 do
     for  j := 0 to 3 do
       for  k := 1 to 14 do
       begin
         for  kk := 0 to 4 do
           if hand3[i,j,k] = SymCard[0,kk]  then
           begin
             hand3[i,j,k] := SymCard[SymbolNo,kk,1];
             goto NEXT3;
           end;
         NEXT3:
       end;
 end;

 if LocalizationCode=2  then
 begin
                 write(lst,indent,'Etui  n° ', BoardNo[j1]:2,'       Donneur ', SymSidechr[SymbolNo,dealer1],'   |');
   if j2<>0 then write(lst,       'Etui  n° ', BoardNo[j2]:2,'       Donneur ', SymSidechr[SymbolNo,dealer2],'   |');
   if j3<>0 then write(lst,       'Etui  n° ', BoardNo[j3]:2,'       Donneur ', SymSidechr[SymbolNo,dealer3]);
                 writeln(lst);
 end else
 begin
                 write(lst,indent,'Board No.', BoardNo[j1]:2,'       Dealer ', SymSidechr[SymbolNo,dealer1],'    |');
   if j2<>0 then write(lst,       'Board No.', BoardNo[j2]:2,'       Dealer ', SymSidechr[SymbolNo,dealer2],'    |');
   if j3<>0 then write(lst,       'Board No.', BoardNo[j3]:2,'       Dealer ', SymSidechr[SymbolNo,dealer3]);
                 writeln(lst);
 end;
                 write(lst,indent,'                  ', SymVulchr[SymbolNo,vul1],' |');
   if j2<>0 then write(lst,       '                  ', SymVulchr[SymbolNo,vul2],' |');
   if j3<>0 then write(lst,       '                  ', SymVulchr[SymbolNo,vul3]);
                 writeln(lst);


               write(lst,indent, '           ',SymSidechr[SymbolNo,0],'                  |');
 if j2<>0 then write(lst,        '           ',SymSidechr[SymbolNo,0],'                  |');
 if j3<>0 then write(lst,        '           ',SymSidechr[SymbolNo,0]);
               writeln(lst);

               write(lst, indent,'         ',SymSuit[SymbolNo,3], hand1[0,3],'         |');
 if j2<>0 then write(lst,        '         ',SymSuit[SymbolNo,3], hand2[0,3],'         |');
 if j3<>0 then write(lst,        '         ',SymSuit[SymbolNo,3], hand3[0,3]);
               writeln(lst);
               write(lst, indent,'         ',SymSuit[SymbolNo,2], hand1[0,2],'         |');
 if j2<>0 then write(lst,        '         ',SymSuit[SymbolNo,2], hand2[0,2],'         |');
 if j3<>0 then write(lst,        '         ',SymSuit[SymbolNo,2], hand3[0,2]);
               writeln(lst);
               write(lst, indent,'         ',SymSuit[SymbolNo,1], hand1[0,1],'         |');
 if j2<>0 then write(lst,        '         ',SymSuit[SymbolNo,1], hand2[0,1],'         |');
 if j3<>0 then write(lst,        '         ',SymSuit[SymbolNo,1], hand3[0,1]);
               writeln(lst);
               write(lst, indent,'         ',SymSuit[SymbolNo,0], hand1[0,0],'         |');
 if j2<>0 then write(lst,        '         ',SymSuit[SymbolNo,0], hand2[0,0],'         |');
 if j3<>0 then write(lst,        '         ',SymSuit[SymbolNo,0], hand3[0,0]);
               writeln(lst);


               write(lst, indent,'  ',SymSidechr[SymbolNo,3],'             ',
                                      SymSidechr[SymbolNo,2],'         |');
 if j2<>0 then write(lst,        '  ',SymSidechr[SymbolNo,3],'             ',
                                      SymSidechr[SymbolNo,2],'         |');
 if j3<>0 then write(lst,        '  ',SymSidechr[SymbolNo,3],'             ',
                                      SymSidechr[SymbolNo,2]);
               writeln(lst);

               write(lst, indent,SymSuit[SymbolNo,3], hand1[3,3], '  ',SymSuit[SymbolNo,3], hand1[2,3],'|');
 if j2<>0 then write(lst,        SymSuit[SymbolNo,3], hand2[3,3], '  ',SymSuit[SymbolNo,3], hand2[2,3],'|');
 if j3<>0 then write(lst,        SymSuit[SymbolNo,3], hand3[3,3], '  ',SymSuit[SymbolNo,3], hand3[2,3]);
               writeln(lst);
               write(lst, indent,SymSuit[SymbolNo,2], hand1[3,2], '  ',SymSuit[SymbolNo,2], hand1[2,2],'|');
 if j2<>0 then write(lst,        SymSuit[SymbolNo,2], hand2[3,2], '  ',SymSuit[SymbolNo,2], hand2[2,2],'|');
 if j3<>0 then write(lst,        SymSuit[SymbolNo,2], hand3[3,2], '  ',SymSuit[SymbolNo,2], hand3[2,2]);
               writeln(lst);
               write(lst, indent,SymSuit[SymbolNo,1], hand1[3,1], '  ',SymSuit[SymbolNo,1], hand1[2,1],'|');
 if j2<>0 then write(lst,        SymSuit[SymbolNo,1], hand2[3,1], '  ',SymSuit[SymbolNo,1], hand2[2,1],'|');
 if j3<>0 then write(lst,        SymSuit[SymbolNo,1], hand3[3,1], '  ',SymSuit[SymbolNo,1], hand3[2,1]);
               writeln(lst);
               write(lst, indent,SymSuit[SymbolNo,0], hand1[3,0], '  ',SymSuit[SymbolNo,0], hand1[2,0],'|');
 if j2<>0 then write(lst,        SymSuit[SymbolNo,0], hand2[3,0], '  ',SymSuit[SymbolNo,0], hand2[2,0],'|');
 if j3<>0 then write(lst,        SymSuit[SymbolNo,0], hand3[3,0], '  ',SymSuit[SymbolNo,0], hand3[2,0]);
               writeln(lst);


               write(lst, indent,'           ',SymSidechr[SymbolNo,1],'                  |');
 if j2<>0 then write(lst,        '           ',SymSidechr[SymbolNo,1],'                  |');
 if j3<>0 then write(lst,        '           ',SymSidechr[SymbolNo,1]);
               writeln(lst);

               write(lst, indent,'         ',SymSuit[SymbolNo,3], hand1[1,3],'         |');
 if j2<>0 then write(lst,        '         ',SymSuit[SymbolNo,3], hand2[1,3],'         |');
 if j3<>0 then write(lst,        '         ',SymSuit[SymbolNo,3], hand3[1,3]);
               writeln(lst);
               write(lst, indent,'         ',SymSuit[SymbolNo,2], hand1[1,2],'         |');
 if j2<>0 then write(lst,        '         ',SymSuit[SymbolNo,2], hand2[1,2],'         |');
 if j3<>0 then write(lst,        '         ',SymSuit[SymbolNo,2], hand3[1,2]);
               writeln(lst);
               write(lst, indent,'         ',SymSuit[SymbolNo,1], hand1[1,1],'         |');
 if j2<>0 then write(lst,        '         ',SymSuit[SymbolNo,1], hand2[1,1],'         |');
 if j3<>0 then write(lst,        '         ',SymSuit[SymbolNo,1], hand3[1,1]);
               writeln(lst);
               write(lst, indent,'         ',SymSuit[SymbolNo,0], hand1[1,0],'         |');
 if j2<>0 then write(lst,        '         ',SymSuit[SymbolNo,0], hand2[1,0],'         |');
 if j3<>0 then write(lst,        '         ',SymSuit[SymbolNo,0], hand3[1,0]);
               writeln(lst);


 write  (lst,indent);
 Printer.Canvas.Font.Style:=[fsBold,fsStrikeOut];
 writeln(lst,z379+'                      ');
 Printer.Canvas.Font.Style:=[fsBold];

end;

{***** Load Hand Records File *****

       If error occurs,
          bidsave, playsave, scnt, sby, smd, spts may be broken.
          hand data is safe.
}

procedure  LoadHandRecords(inname: char255);

var
 infile:              text;
 handc:               HandType;

 a, b:                char255;
 w:                   char255;
 hand:                array[0..3,0..3] of integer;  { [i,j] i=suit, j=side}
 ncard:               array[0..3] of integer;
 contractw:           char5;

 ndealw, err,
 vul, dealer,
 suit, side, nbase,
 side1, side2,
 total, bit13,
 i, j, k, kk:         integer;
 SymbolNoW:           integer;
 BoardNoW:            int32;

const
 cardchr:             array[0..15] of string =
                      ( 'A', 'K', 'Q', 'J', '1', '9', '8', '7', '6', '5',
                        '4', '3', '2', ' ', '-', '' );

label
 HCNV1, HCNV2, HCNV3, HCNV4, HCNV5, HCNV6, HCNV7,
 HCNV7A, HCNV7B, HCNV7C, HCNV7D, HCNV8, HCNV9, SAVE1, EXIT;

{***** Convert Contract from Local notation to Standard (English) *****}

procedure  ConvContractLocaltoST(contractL: char5; var contractST: char4);
var
  i:    integer;
begin
 if contractL='P.O. '  then  contractST:='P.O.'  else
 if contractL='P    '  then  contractST:='P.O.'  else  { V10.00 used this notation when SymbolNo<>0 }
 if contractL=SymPass[SymbolNoW]  then  contractST:='P.O.'  else
 begin
   for i:=0 to 4 do
     if  copy(SymSuit[SymbolNoW,i],2,1)=' '  then
     begin
       if copy(contractL,2,1)=copy(SymSuit[SymbolNoW,i],1,1)  then
          contractST:=copy(contractL,1,1)+copy(SymSuit[0,i],1,1)+copy(contractL,3,2);
     end else
     begin
       if copy(contractL,2,2)=SymSuit[SymbolNoW,i]  then
          contractST:=copy(contractL,1,1)+copy(SymSuit[0,i],1,1)+copy(contractL,4,2);
     end;
 end;
end; {ConvContractLocaltoST}

begin {LoadHandRecords}
 cmerr:=0;
 SymbolNoW:=0;
 {$I-}
 if inname=''  then  begin  cmerr:=9; goto EXIT; end;
 AssignFile(infile, inname);
 Reset(infile);
 err:=ioresult;
 if err<>0  then  begin  cmerr:=9; goto EXIT; end;
 {$I+}
 ndealw  := 0;
 nTitleLine:=0;

 HCNV1:
 if  eof(infile)    then  goto SAVE1;
 readln(infile, a);
 tabcon(a);

 if copy(a,1,1)='*'  then
 begin
   if (ndealw=0) and (nTitleLine<TbufMax)  then
   begin
     nTitleLine:=nTitleLine+1;
     titlebuf[nTitleLine]:=copy(a,2,80);
   end;
   goto HCNV1;
 end;

 if (copy(a,1,13)<>'<Hand Record>') and
    (copy(a,1,25)<>'<Enregistrement de donne>')  then  goto HCNV1;

 HCNV2:
 if  eof(infile)  then
 begin
   cmerr:=7;
   errMessage:=v460;
   goto EXIT;
 end;
 readln(infile, a);
 tabcon(a);
 if (copy(a,72,7)='Symbol:')  then  Val(copy(a,80,1),SymbolNoW,err);
 if (copy(a,1,10)<>' Board No.') and (copy(a,1,10)<>' Etui  n° ')
    then  goto HCNV2;              { ' Etui  n° ': French version }

 if  eof(infile)  then
 begin
   cmerr:=7;
   errMessage:=v460;
   goto EXIT;
 end;
 readln(infile, b);
 tabcon(b);

 for side := 0 to 3  do  ncard[side]:=0;
 ndealw := ndealw + 1;

{** Board No. **}

 if a[11]=' '  then  a[11]:='0';
 val(copy(a,11,2), i, err);
 if (i>99) or (0>i) or (err<>0)  then
 begin
   cmerr:=7;
   errMessage:='['+a+']'+char(13)+v454;
   goto EXIT;
 end;
 BoardNoW[ndealw]:=i;

{** Contract, By, Made/Down, Score **}

 contractw:=copy(a+'    ',54,5);
 ConvContractLocaltoST(contractw,scnt[ndealw]);

 if scnt[ndealw]='P.O.'  then
 begin
   sby[ndealw]:=5;
 end else
 begin
   if a[70]=' '  then  a[70]:='0';
   val(copy(a,70,2), i, err);
   if (copy(a,63,4)='Made')  or (copy(a,63,4)='Fait')
                           then  smd[ndealw]:=i
                           else  smd[ndealw]:=-i;

   for j:=0 to 3 do
     if SymSidechr[SymbolNoW,j]=copy(b,54,5)  then  sby[ndealw]:=j;

   geteffchar(copy(b,67,5),w);
   val(w, i, err);
   spts[ndealw]:=i
 end;

{** Dealer, Vul **}

 w:='';  { w: 2nd word (dealer) of b }
 for i:=2 to 16 do
   if  copy(b,i,1)=' '  then  break;
 for j:=i+1 to 16 do
   if  copy(b,j,1)<>' '  then  break;
 for i:=j to 16 do
   if  copy(b,i,1)<>' '  then  w:=w+copy(b,i,1)
                         else  break;
 w:=copy(w+'    ',1,5);

 for dealer:=0 to 3 do
   if SymSidechr[SymbolNoW,dealer]=w  then  goto HCNV3;
 cmerr:=7;
 errMessage:='['+b+']'+char(13)+v458;
 goto EXIT;

 HCNV3:
 if  eof(infile)  then
 begin
   cmerr:=7;
   errMessage:=v460;
   goto EXIT;
 end;
 readln(infile, a);
 tabcon(a);
 for vul := 0 to 3 do
   if  copy(a,2,15) = SymVulchr[SymbolNoW,vul]  then  goto HCNV4;
 cmerr:=7;
 errMessage:='['+a+']'+char(13)+v456;
 goto EXIT;

 HCNV4:
 vultw[ndealw] := vul;
 dealertw[ndealw] := dealer;

 for k:=1 to 14  do
 begin
   HCNV5:
   if  eof(infile)  then
   begin
     cmerr:=7;
     errMessage:=v460;
     goto EXIT;
   end;
   readln(infile,a);
   tabcon(a);

   if (k=1) or (k=2) or (k=3) or (k=4)  then
   begin
     handc[0,4-k]:=ShortString(copy(a,19,14));     {North}
   end;

   if (k=6) or (k=7) or (k=8) or (k=9)  then
   begin
     handc[3,9-k]:=ShortString(copy(a, 8,14));      {West}
     handc[2,9-k]:=ShortString(copy(a,30,14));      {East}
   end;

   if (k=11) or (k=12) or (k=13) or (k=14)  then
   begin
     handc[1,14-k]:=ShortString(copy(a,19,14));      {West}
   end;

   if k>1  then
   begin
     bidsave[k-2,0,ndealw]:=copy(a,44,3);
     bidsave[k-2,1,ndealw]:=copy(a,48,3);
     bidsave[k-2,2,ndealw]:=copy(a,52,3);
     bidsave[k-2,3,ndealw]:=copy(a,56,3);

     playsave[k-2,0,ndealw]:=copy(a,63,3);
     playsave[k-2,1,ndealw]:=copy(a,67,3);
     playsave[k-2,2,ndealw]:=copy(a,71,3);
     playsave[k-2,3,ndealw]:=copy(a,75,3);
     playsave[k-2,4,ndealw]:=copy(a,79,2);

     for i:=0 to 3 do
       if playsave[k-2,4,ndealw]=' '+SymSide[SymbolNoW,i]  then
       begin
         playsave[k-2,4,ndealw]:=' '+schr[i];
         break;
       end;
   end;
 end;

 for k:=13 to 14  do                     {When k=14, length(a)<=57}
 begin
   if  eof(infile)  then  goto HCNV6;
   readln(infile,a);
   tabcon(a);
   if length(a)<=57  then  goto HCNV6;   {NULL line must be needed as separater}

   bidsave[k,0,ndealw]:=copy(a,44,3);
   bidsave[k,1,ndealw]:=copy(a,48,3);
   bidsave[k,2,ndealw]:=copy(a,52,3);
   bidsave[k,3,ndealw]:=copy(a,56,3);
 end;
 goto HCNV7;

 HCNV6:
 for i:=k to 14 do
 begin
   bidsave[i,0,ndealw]:='   ';
   bidsave[i,1,ndealw]:='   ';
   bidsave[i,2,ndealw]:='   ';
   bidsave[i,3,ndealw]:='   ';
 end;

 HCNV7:
 for i:=0 to 14 do
 begin
   for j:=0 to 3 do
   begin
     for k:=0 to 4 do
       if copy(bidsave[i,j,ndealw],2,2)=SymSuit[SymbolNoW,k]  then
       begin
         bidsave[i,j,ndealw]:=copy(bidsave[i,j,ndealw],1,1)+SymSuit[0,k];
         goto HCNV7A;
       end;
     HCNV7A:
   end;
 end;

 for i:=0 to 12 do
 begin
   for j:=0 to 3 do
   begin
     for k:=0 to 3 do
       if (playsave[i,0,ndealw]<>'C l') and (playsave[i,0,ndealw]<>'C o')  and
          (copy(playsave[i,j,ndealw],1,1)=copy(SymSuit[SymbolNoW,k],1,1)) then
       begin
         playsave[i,j,ndealw]:=copy(SymSuit[0,k],1,1)+copy(playsave[i,j,ndealw],2,2);
         goto HCNV7B;
       end;
     HCNV7B:
     for k:=0 to 4 do
       if (playsave[i,0,ndealw]<>'C l') and (playsave[i,0,ndealw]<>'C o')  and
          (copy(playsave[i,j,ndealw],2,1)=String(SymCard[SymbolNoW,k])) then
       begin
         playsave[i,j,ndealw]:=copy(playsave[i,j,ndealw],1,1)+String(SymCard[0,k])+
                               copy(playsave[i,j,ndealw],3,1);
         goto HCNV7C;
       end;
     HCNV7C:
   end;
 end;

 for  i := 0 to 3 do
   for  j := 0 to 3 do
     for  k := 1 to 14 do
     begin
       for  kk := 0 to 4 do
         if handc[i,j,k] = SymCard[SymbolNoW,kk]  then
         begin
           handc[i,j,k] := SymCard[0,kk,1];
           goto HCNV7D;
         end;
       HCNV7D:
     end;

{** Convert to binary **}

 for  suit := 3 downto 0  do
 begin
   for  side := 0 to 3 do
   begin
     hand[suit,side] := 0;
     a:=String(handc[side,suit]);
     nbase:=1;

     for  i := 0 to 13 do
       begin
       b := copy(a,nbase+i,1);

       for  j := 0 to 15 do
         if  b=cardchr[j]   then  goto HCNV8;
         if  b='T'          then  begin  j:=4;  goto HCNV8  end;

       cmerr:=7;
       errMessage:='['+a+']'+char(13)+v462;
       goto EXIT;

       HCNV8:
       if  j >= 13  then  goto HCNV9;
       if  b='1'  then
       begin
         nbase := nbase + 1;
         if  copy(a,nbase+i,1)<>'0'  then
         begin
           cmerr:=7;
           errMessage:='['+a+']'+char(13)+v462;
           goto EXIT;
         end;
       end;
       if  (hand[suit,side] and (1 shl j)) <> 0  then
       begin
         cmerr:=7;
         errMessage:='['+a+']'+char(13)+v464;
         goto EXIT;
       end;
       hand[suit,side] := hand[suit,side] + (1 shl j);
       ncard[side]     := ncard[side] + 1;
     end;
     cmerr:=7;
     errMessage:='['+a+']'+char(13)+v466;
     goto EXIT;
 
   HCNV9:
   end;
 
   for  side1 := 0 to 2 do
     for  side2 := side1+1 to 3 do
       if  (hand[suit,side1] and hand[suit,side2]) <> 0  then
       begin
         cmerr:=7;
         errMessage:='['+a+']'+char(13)+v464;
         goto EXIT;
       end;

   total := hand[suit,0] or hand[suit,1] or hand[suit,2] or hand[suit,3];
   bit13 := $2000 - 1;
   if  total <> bit13  then
   begin
     cmerr:=7;
     errMessage:='['+a+']'+char(13)+v470;
     goto EXIT;
   end;
 
   for  side := 0 to 3 do
     handtw[ndealw,side,suit]:=hand[suit,side];  {** Change subscripts order **}
 end;

 for  side := 0 to 3 do
   if ncard[side]<>13  then
   begin
     cmerr:=7;
     errMessage:='['+a+']'+char(13)+v472;
     goto EXIT;
   end;

 goto HCNV1;

{***** save to memory *****}

 SAVE1:
 if ndealw=0  then  begin  cmerr:=5;  goto EXIT;  end;
 NDEALT_ := ndealw;
 for i:=1 to ndealw do
 begin
   VULT_[i]:=vultw[i];
   DEALERT_[i]:=dealertw[i];
   for  side := 0 to 3 do
     for  suit := 0 to 3 do
       HANDT_[i,side,suit]:=handtw[i,side,suit];
 end;
 CloseFile(infile);

 for i:=1 to ndealw do BoardNo[i]:=BoardNoW[i];
 for i:=1 to ndealw do PlayedMark[i]:=1;

 EXIT:
 if cmerr=9  then
 begin
   SoundEffect(6);
   StrPCopy(Mes,v270);
   Application.MessageBox(Mes,zError,MB_OK+MB_ICONSTOP);
 end;
 if cmerr=7  then
 begin
   CloseFile(infile);
   SoundEffect(6);
   StrPCopy(Mes,v144+char(13)+errMessage);
   Application.MessageBox(Mes,zError,MB_OK+MB_ICONSTOP);
 end;
 if cmerr=5  then
 begin
   CloseFile(infile);
   SoundEffect(6);
   StrPCopy(Mes,v264);
   Application.MessageBox(Mes,zError,MB_OK+MB_ICONSTOP);
 end;

end;

end.
