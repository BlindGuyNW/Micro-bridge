unit MBpbn;

interface

uses
  Windows, SysUtils, Messages, Classes, Graphics, Controls,
  Forms, Dialogs, MBglob, MBdisp, MButil, MBnet, MBsc, asmGlob;

procedure  PBNhandload(inname: char255; var BoardNo: int32;
                       memoflag, destflag: integer);
procedure  PBNsavehand(outname: char255; markboard, BoardNo, BoardNoBase: int32;
                       base, renum: integer);
procedure  PBNSaveHandRecords(var lst: text; ii: integer);

implementation

{********** PBN (Portable Bridge Notation) Hand data loader **********

       Evenif error occurs,  hand and result data is safe.
}

procedure  PBNhandload(inname: char255; var BoardNo: int32;
                       memoflag, destflag: integer);

var
 infile:              text;

 vultx :              array[1..33] of byte;           { Buffer area to load hand }
 dealertx :           array[1..33] of byte;           { 33th is a buffer to load }
 handtx :             array[1..33,0..3,0..3] of word; { 2nd result of 32th board }

 BoardNoW:            array[1..33] of integer;

 sbyoldw,  smdoldw,
 sptsoldw,
 sbyoldcw, smdoldcw,
 sptsoldcw:           array[1..33] of integer;
 scntoldw, scntoldcw: array[1..33] of char4;

 a, b:                char255;
 hand:                array[0..3,0..3] of integer;  { [i,j] i=suit, j=side}
 ncard:               array[0..3] of integer;

 ndealw, err, vul, dealer,
 suit, side,
 side1, side2,
 total, bit13,
 NullLine,
 i, j, first, CharPos,
 position:            integer;

 sctrick, scover, scdbl, scgame,
 scpart, scslam, sctotal, trkmake:  integer;


const
 SideNo:              array[0..3,0..3] of integer =  { [i,j] i=first, j=position}
                      ((0,2,1,3),(1,3,0,2),(2,1,3,0),(3,0,2,1));
 cardchr:             array[0..15] of string =
                      ( 'A', 'K', 'Q', 'J', 'T', '9', '8', '7', '6', '5',
                        '4', '3', '2', ' ', '-', '' );

label
 HCNV1, HCNV2, HCNV3, HCNV4, EVENT1, SITE1, DATE1, BOARD1, VUL1, DEALER1,
 NORTH1, SOUTH1, EAST1, WEST1,
 DEAL1, DEAL2, DEAL3, DEAL5, DEAL7, DEAL8,
 DECLARER1, CONTRACT1, RESULT1, SCORE1, SCORETABLE1,
 EXIT0, EXIT, EXIT1, EXIT2;


procedure GetStringToken(a: char255; var b: char255);
var
 i,StartToken:   integer;
label
 LOOP;
begin
 b:='';
 StartToken:=0;
 for i:=1 to Length(a) do
 begin
  if copy(a,i,1)='"'  then
  begin
    StartToken:=StartToken+1;
    goto LOOP;
  end;
  if StartToken=1  then  b:=b+copy(a,i,1);
  LOOP:
 end;
end; {GetStringToken}

{***** Hand conversion *****}

begin
 cmerr:=0;
 ScoreTableTagFlag:=0;
 Pbn2ndResultFlag:=0;
 PbnOver32Flag:=0;

 {$I-}
 if inname=''  then  begin  cmerr:=9; goto EXIT; end;
 AssignFile(infile, inname);
 Reset(infile);
 err:=ioresult;
 if err<>0  then  begin  cmerr:=9; goto EXIT; end;
 {$I+}

 ndealw    :=0;
 NullLine  :=0;                        { titlebuf[1..nHeaderPBN]: Header comment   }
 nHeaderPBN:=0;                        { titlebuf[nHeaderPBN+1..                   }
 if memoflag=1  then  nTitleLine:=0;   {          nHeaderPBN+13]: Event, Site, etc.}

 for i:=1 to 32  do  {Clear results}
 begin
   sbyoldw [i] :=4;
   sbyoldcw[i] :=4;
   scntoldw [i]:='';
   scntoldcw[i]:='';
   smdoldw[i]  :=-99;
   smdoldcw[i] :=-99;
   sptsoldw[i] :=-99;
   sptsoldcw[i]:=-99;
 end;

 HCNV1:                                  {*** Header comment loop ***}
 if  eof(infile)    then  goto EXIT0;
 readln(infile, a);
 if copy(a,1, 5)='% PBN'      then  goto HCNV1;
 if copy(a,1, 8)='% EXPORT'   then  goto HCNV1;
 if (NullLine=0) and ((a=';') or (a='; ') or (a='%') or (a='% '))
    then  goto HCNV1;  { Ignore leading null line }

 if memoflag=0  then
 begin
   goto HCNV4;
 end else
 begin
   nHeaderPBN:=nHeaderPBN+1;
   if (copy(a,1,1)<>';') or ((nHeaderPBN+13)>TbufMax)  then
   begin
     nHeaderPBN:=nHeaderPBN-1;
     nTitleLine:=nHeaderPBN+13;
     for i:=1 to 13  do  titlebuf[nHeaderPBN+i]:='';
     goto HCNV4;
   end;
   titlebuf[nHeaderPBN]:=copy(a,2,length(a)-1);
   NullLine:=1;
   goto HCNV1;
 end;

 HCNV3:                                  {*** PBN tag loop ***}
 if  eof(infile)    then  goto EXIT0;
 readln(infile, a);

 HCNV4:
 if copy(a,1, 7)='[Event '      then  goto EVENT1;
 if copy(a,1, 6)='[Site '       then  goto SITE1;
 if copy(a,1, 6)='[Date '       then  goto DATE1;

 if copy(a,1, 7)='[North '      then  goto NORTH1;
 if copy(a,1, 7)='[South '      then  goto SOUTH1;
 if copy(a,1, 6)='[East '       then  goto EAST1;
 if copy(a,1, 6)='[West '       then  goto WEST1;

 if copy(a,1, 7)='[Board '      then  goto BOARD1;
 if copy(a,1,12)='[Vulnerable ' then  goto VUL1;
 if copy(a,1, 8)='[Dealer '     then  goto DEALER1;
 if copy(a,1, 6)='[Deal '       then  goto DEAL1;

 if copy(a,1,10)='[Declarer '   then  goto DECLARER1;
 if copy(a,1,10)='[Contract '   then  goto CONTRACT1;
 if copy(a,1, 8)='[Result '     then  goto RESULT1;
 if copy(a,1, 7)='[Score '      then  goto SCORE1;
 if copy(a,1,12)='[ScoreTable ' then  goto SCORETABLE1;

 goto HCNV3;

{***** Event Tag *****}

 EVENT1:
 GetStringToken(a, b);
 if copy(b,1,2)='##'  then  b:=copy(b,3,length(b)-2);
 if (b='') or (b='#') or (b='?')  then  goto HCNV3;
 if (memoflag=1) and (titlebuf[nHeaderPBN+1]='')
    then  titlebuf[nHeaderPBN+1]:=' Event: '+b;
 goto HCNV3;

{***** Site Tag *****}

 SITE1:
 GetStringToken(a, b);
 if copy(b,1,2)='##'  then  b:=copy(b,3,length(b)-2);
 if (b='') or (b='#') or (b='?')  then  goto HCNV3;
 if (memoflag=1) and (titlebuf[nHeaderPBN+2]='')
    then  titlebuf[nHeaderPBN+2]:=' Site:  '+b;
 goto HCNV3;

{***** Date Tag *****}

 DATE1:
 GetStringToken(a, b);
 if copy(b,1,2)='##'  then  b:=copy(b,3,length(b)-2);
 if (b='') or (b='#') or (b='?')  then  goto HCNV3;
 if (memoflag=1) and (titlebuf[nHeaderPBN+3]='')
    then  titlebuf[nHeaderPBN+3]:=' Date:  '+b;
 goto HCNV3;

{***** North Tag *****}

 NORTH1:
 GetStringToken(a, b);
 if copy(b,1,2)='##'  then  b:=copy(b,3,length(b)-2);
 if (b='') or (b='#') or (b='?')  then  goto HCNV3;
 if (memoflag=1) and (titlebuf[nHeaderPBN+ 5]='')
    then  titlebuf[nHeaderPBN+ 5]:=' North: '+b  else   {Team A}
 if (memoflag=1) and (titlebuf[nHeaderPBN+10]='')
    then  titlebuf[nHeaderPBN+10]:=' North: '+b;        {Team B}
 goto HCNV3;

{***** South Tag *****}

 SOUTH1:
 GetStringToken(a, b);
 if copy(b,1,2)='##'  then  b:=copy(b,3,length(b)-2);
 if (b='') or (b='#') or (b='?')  then  goto HCNV3;
 if (memoflag=1) and (titlebuf[nHeaderPBN+ 6]='')
    then  titlebuf[nHeaderPBN+ 6]:=' South: '+b  else   {Team A}
 if (memoflag=1) and (titlebuf[nHeaderPBN+11]='')
    then  titlebuf[nHeaderPBN+11]:=' South: '+b;        {Team B}
 goto HCNV3;

{***** East Tag *****}

 EAST1:
 GetStringToken(a, b);
 if copy(b,1,2)='##'  then  b:=copy(b,3,length(b)-2);
 if (b='') or (b='#') or (b='?')  then  goto HCNV3;
 if (memoflag=1) and (titlebuf[nHeaderPBN+ 7]='')
    then  titlebuf[nHeaderPBN+ 7]:=' East:  '+b  else   {Team A}
 if (memoflag=1) and (titlebuf[nHeaderPBN+12]='')
    then  titlebuf[nHeaderPBN+12]:=' East:  '+b;        {Team B}
 goto HCNV3;

{***** West Tag *****}

 WEST1:
 GetStringToken(a, b);
 if copy(b,1,2)='##'  then  b:=copy(b,3,length(b)-2);
 if (b='') or (b='#') or (b='?')  then  goto HCNV3;
 if (memoflag=1) and (titlebuf[nHeaderPBN+ 8]='')
    then  titlebuf[nHeaderPBN+ 8]:=' West:  '+b  else   {Team A}
 if (memoflag=1) and (titlebuf[nHeaderPBN+13]='')
    then  titlebuf[nHeaderPBN+13]:=' West:  '+b;        {Team B}
 goto HCNV3;

{***** Board Tag *****}

 BOARD1:
 GetStringToken(a, b);
 for side := 0 to 3  do  ncard[side]:=0;
 ndealw := ndealw + 1;
 if  ndealw>33  then  begin  ndealw:=33;  goto EXIT0;  end;
 err:=0;
 if b='#'  then  i:=BoardNoW[ndealw-1]  else
 if b='?'  then  i:=ndealw
           else  val(b, i, err);
 if (i>99) or (0>i) or (err<>0)  then
 begin
   cmerr:=7;
   errMessage:='['+a+']'+char(13)+v454;
   goto EXIT;
 end;
 BoardNoW[ndealw]:=i;
 goto HCNV3;

{***** Vulnerable Tag *****}

 VUL1:
 GetStringToken(a, b);
 if (b='None') or (b='Love') or
    (b='-') or (b='Neither')    then  vultx[ndealw]:=0  else
 if (b='NS')                    then  vultx[ndealw]:=1  else
 if (b='EW')                    then  vultx[ndealw]:=2  else
 if (b='Both') or (b='All')     then  vultx[ndealw]:=3  else
 if (b='#')    then  vultx[ndealw]:=vultx[ndealw-1]  else   {Same as previous deal.}
 begin
   cmerr:=7;
   errMessage:='['+a+']'+char(13)+v456;
   goto EXIT;
 end;
 goto HCNV3;

{***** Dealer Tag *****}

 DEALER1:
 GetStringToken(a, b);
 if (b='N')  then  dealertx[ndealw]:=0  else
 if (b='S')  then  dealertx[ndealw]:=1  else
 if (b='E')  then  dealertx[ndealw]:=2  else
 if (b='W')  then  dealertx[ndealw]:=3  else
 if (b='#')  then  dealertx[ndealw]:=dealertx[ndealw-1]  else  {Same as previous deal.}
 begin
   cmerr:=7;
   errMessage:='['+a+']'+char(13)+v458;
   goto EXIT;
 end;
 goto HCNV3;

{***** Deal Tag *****}

 DEAL1:
 GetStringToken(a, b);
 if (b='#')  then   {Same as previous deal. Maybe Closed Room play. Neglect.}
 begin
   BoardNoW[ndealw]:=0;
   ndealw:=ndealw-1;
   goto HCNV3;
 end;

 if copy(b,1,1)='N'  then  first:=0;
 if copy(b,1,1)='S'  then  first:=1;
 if copy(b,1,1)='E'  then  first:=2;
 if copy(b,1,1)='W'  then  first:=3;

 CharPos:=2;

 for position:=0 to 3 do
 begin
  side:=SideNo[first,position];
  hand[3,side] := 0;

  for  suit := 3 downto 0  do
  begin
    DEAL2:
    CharPos:=CharPos+1;
    if CharPos>Length(b)  then  goto DEAL7;
    if (copy(b,CharPos,1)=' ') then  goto DEAL5;

    if (copy(b,CharPos,1)='.') then
    begin
      hand[suit-1,side] := 0;
      goto DEAL5;
    end;

    for  j := 0 to 12 do if copy(b,CharPos,1)=cardchr[j] then  goto DEAL3;
    cmerr:=7;
    errMessage:='['+a+']'+char(13)+v462;
    goto EXIT;

    DEAL3:
    hand [suit,side] := hand[suit,side] + (1 shl j);
    ncard[side]     := ncard[side] + 1;
    goto DEAL2;

    DEAL5:
  end;

  DEAL7:
 end;

 if ndealw>1  then
 begin
   for  suit:=0 to 3 do
     for  side := 0 to 3 do
       if handtx[ndealw-1,side,suit]<>hand[suit,side]  then  goto DEAL8;

   if BoardNoW[ndealw-1]<>BoardNoW[ndealw] then  goto DEAL8;

   BoardNoW[ndealw]:=0;
   ndealw:=ndealw-1;  {Same as previous deal. Maybe Closed Room play. Neglect.}
   goto HCNV3;
 end;

 DEAL8:
 for  suit:=0 to 3 do
 begin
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

 goto HCNV3;

{***** Declarer Tag *****}

 DECLARER1:
 GetStringToken(a, b);
 if b='?'  then  goto HCNV3;
 if copy(b,1,1)='^'  then  b:=copy(b,2,length(b)-1);
 if sbyoldw[ndealw]=4  then
 begin
   if (b='N')  then  sbyoldw[ndealw]:=0  else
   if (b='S')  then  sbyoldw[ndealw]:=1  else
   if (b='E')  then  sbyoldw[ndealw]:=2  else
   if (b='W')  then  sbyoldw[ndealw]:=3  else
   if (b='')   then  sbyoldw[ndealw]:=5  else  {Pass Out}
   begin
     cmerr:=7;
     errMessage:='['+a+']'+char(13)+v462;
     goto EXIT;
   end;
 end else
 begin
   if (b='N')  then  sbyoldcw[ndealw]:=0  else
   if (b='S')  then  sbyoldcw[ndealw]:=1  else
   if (b='E')  then  sbyoldcw[ndealw]:=2  else
   if (b='W')  then  sbyoldcw[ndealw]:=3  else
   if (b='')   then  sbyoldcw[ndealw]:=5  else  {Pass Out}
   begin
     cmerr:=7;
     errMessage:='['+a+']'+char(13)+v462;
     goto EXIT;
   end;
 end;

 goto HCNV3;

{***** Contract Tag *****}

 CONTRACT1:
 GetStringToken(a, b);
 if b='?'  then  goto HCNV3;
 b:=StringReplace(b,'T','',[]); { Convert NT -> N}
 b:=copy(b+'   ',1,4);
 if scntoldw[ndealw]=''  then
 begin
   scntoldw[ndealw]:=b;
   if b='Pass'  then  sbyoldw[ndealw]:=5;
 end else
 begin
   scntoldcw[ndealw]:=b;
   if b='Pass'  then  sbyoldcw[ndealw]:=5;
 end;
 goto HCNV3;

{***** Result Tag *****}

 RESULT1:
 GetStringToken(a, b);
 if (b='?') or (b='')  then  goto HCNV3;  { Pass Out if b='' }
 if copy(b,1,1)='^'  then  b:=copy(b,2,length(b)-1);
 Val(b,i,err);
 if err=0  then
 begin
   if smdoldw[ndealw]=-99  then  smdoldw[ndealw]:=i
                          else  smdoldcw[ndealw]:=i;
 end else
 begin
   cmerr:=7;
   errMessage:='['+a+']'+char(13)+v462;
   goto EXIT;
 end;

 goto HCNV3;

{***** Score Tag *****}

 SCORE1:
 GetStringToken(a, b);
 if b='?'  then  goto HCNV3;
 if (copy(b,1,3)='NS ') or (copy(b,1,3)='EW ')  then  b:=copy(b,4,length(b)-3);
 CharPos:=Pos(' ',b);
 if CharPos<>0  then  b:=copy(b,1,CharPos-1);
 Val(b,i,err);
 if err=0  then
 begin
   if sptsoldw[ndealw]=-99  then  sptsoldw[ndealw]:=i
                           else  sptsoldcw[ndealw]:=i;
 end else
 begin
   cmerr:=7;
   errMessage:='['+a+']'+char(13)+v462;
   goto EXIT;
 end;

 goto HCNV3;

{***** ScoreTable Tag *****}

 SCORETABLE1:
 ScoreTableTagFlag:=1;
 goto HCNV3;

{***** End of conversion, Save to memory *****}

 EXIT0:
 if ndealw=0    then  begin  cmerr:=5;  goto EXIT;  end;
 if  ndealw>32  then
 begin
   ndealw:=32;
   PbnOver32Flag:=1;
 end;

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

{ Arrange results and set game type }

 for i:=1 to 32  do  {Clear results}
 begin
   sbyold [i] :=4;
   sbyoldc[i] :=4;
 end;

 PBNmode:=3;    {PBNmode: 1=No result, 2=1 result/board, 3=2 results/board}
 for i:=1 to ndealw do
 begin
   if sbyoldcw[i]<>4  then  Pbn2ndResultFlag:=1;
   if sbyoldw[i]=4                     then   PBNmode:=1  else
   if (sbyoldcw[i]=4) and (PBNmode=3)  then   PBNmode:=2;
 end;

 if (memoflag=1) and (PBNmode=1)  then
 begin
   nTitleLine:=nHeaderPBN+3;
   goto EXIT;
 end;

 for i:=1 to ndealw do
 begin
   sbyold[i] :=sbyoldw[i];
   scntold[i]:=scntoldw[i];
   if sbyold[i]=5  then
   begin
     scntold[i]:='P.O.';
     smdold[i] :=0;
     sptsold[i]:=0;
   end else
   begin
     if sptsoldw[i]=-99  then      { No score data }
     begin
       GetScore(scntold[i], sbyold[i], vultx[i], smdoldw[i],
                sctotal, sctrick, scover, scdbl, scgame, scpart, scslam, trkmake);
       sptsoldw[i]:=sctotal;
     end;

     Val(copy(scntoldw[i],1,1),j,err);
     if (smdoldw[i]-j-6)>=0  then  smdold[i]:=smdoldw[i]-6
                             else  smdold[i]:=smdoldw[i]-j-6;
     if (sbyold[i]<=1) and (smdold[i]>0)  then  sptsold[i]:= Abs(sptsoldw[i]) else
     if (sbyold[i]<=1) and (smdold[i]<0)  then  sptsold[i]:=-Abs(sptsoldw[i]) else
     if (sbyold[i]>=2) and (smdold[i]>0)  then  sptsold[i]:=-Abs(sptsoldw[i])
                                          else  sptsold[i]:= Abs(sptsoldw[i]);
   end;
 end;

 if (memoflag=1) and (PBNmode=2)  then
 begin
   nTitleLine:=nHeaderPBN+8;
   goto EXIT;
 end;

 for i:=1 to ndealw do
 begin
   sbyoldc[i] :=sbyoldcw[i];
   scntoldc[i]:=scntoldcw[i];
   if sbyoldc[i]=5  then
   begin
     scntoldc[i]:='P.O.';
     smdoldc[i] :=0;
     sptsoldc[i]:=0;
   end else
   begin
     if sptsoldcw[i]=-99  then      { No score data }
     begin
       GetScore(scntoldc[i], sbyoldc[i], vultx[i], smdoldcw[i],
                sctotal, sctrick, scover, scdbl, scgame, scpart, scslam, trkmake);
       sptsoldcw[i]:=sctotal;
     end;

     Val(copy(scntoldcw[i],1,1),j,err);
     if (smdoldcw[i]-j-6)>=0  then  smdoldc[i]:=smdoldcw[i]-6
                              else  smdoldc[i]:=smdoldcw[i]-j-6;
     if (sbyoldc[i]<=1) and (smdoldc[i]>0)  then  sptsoldc[i]:= Abs(sptsoldcw[i]) else
     if (sbyoldc[i]<=1) and (smdoldc[i]<0)  then  sptsoldc[i]:=-Abs(sptsoldcw[i]) else
     if (sbyoldc[i]>=2) and (smdoldc[i]>0)  then  sptsoldc[i]:=-Abs(sptsoldcw[i])
                                            else  sptsoldc[i]:= Abs(sptsoldcw[i]);
   end;
 end;

 if memoflag=1  then  titlebuf[nHeaderPBN+4]:=' [Team A]';
 if memoflag=1  then  titlebuf[nHeaderPBN+9]:=' [Team B]';


 EXIT:
 if cmerr=9  then
 begin
   StrPCopy(Mes,v270);
   Application.MessageBox(Mes,zError,MB_OK+MB_ICONSTOP);
 end else
 if cmerr=7  then
 begin
   CloseFile(infile);
   StrPCopy(Mes,v145+char(13)+errMessage);
   Application.MessageBox(Mes,zError,MB_OK+MB_ICONSTOP);
 end else
 if memoflag=1  then  {** No error **}
 begin
   for i:=nTitleLine downto 1 do
     if titlebuf[i]<>''  then  goto EXIT1;
   nTitleLine:=0;
   goto EXIT2;
 
   EXIT1:
   if i=nTitleLine  then  goto EXIT2;
   nTitleLine:=i+1;

   EXIT2:
 end;
end;

{********** Save hand data as PBN (Portable Bridge Notation) **********}
{
           vultw[1..base], dealertw[1..base], handtw[1..base,*,*] are filled.
           Usually base=0, base>0 when saving as append mode.
}
procedure  PBNsavehand(outname: char255; markboard, BoardNo, BoardNoBase: int32;
                       base, renum: integer);

var
 hand:               HandType;
 handBin:            handBintype;
 pbnhand:            array[0..3,0..3] of string;

 dealno, suit, side,
 i, k:               integer;

const
 sidechr:            array[0..4] of char = ( 'N', 'S', 'E', 'W', ' ' );
 vulchrPBN:          array[0..3] of string =
                     ( 'None', 'NS', 'EW', 'All' );

label
  PB1, EXIT;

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
 if outname=''   then  begin  cmerr:=12;  goto EXIT;  end;
 AssignFile(tfile,outname);
 WaitNmsec(IODelay);
 rewrite(tfile);
 err:=ioresult;
 if err<>0 then  begin  cmerr:=12;  goto EXIT;  end;
 {$I+}

 writeln(tfile, '% PBN 1.0');
 writeln(tfile, '% EXPORT');
 writeln(tfile, '%');

 for i:=1 to nTitleLine do
 begin
   if (nTitleLine>1) or (titlebuf[1]<>'')  then
    writeln(tfile, ';',titlebuf[i]);
 end;
 if nTitleLine>0  then
   if (titlebuf[nTitleLine]<>'')  then  writeln(tfile, ';');


 for dealno:= 1 to ndealtw do
 begin
   writeln(tfile, '[Event "?"]');
   writeln(tfile, '[Site "?"]');
   writeln(tfile, '[Date "?"]');
   if renum=0  then  writeln(tfile, '[Board "',BoardNoBase[dealno],'"]')
               else  writeln(tfile, '[Board "',dealno,'"]');
   writeln(tfile, '[West "?"]');
   writeln(tfile, '[North "?"]');
   writeln(tfile, '[East "?"]');
   writeln(tfile, '[South "?"]');
   writeln(tfile, '[Dealer "',sidechr[dealertw[dealno]],'"]');
   writeln(tfile, '[Vulnerable "',vulchrPBN[vultw[dealno]],'"]');

   for  side := 0 to 3 do
     for  suit := 0 to 3 do
        handBin[side,suit]:=handtw[dealno,side,suit];
   t10swSave:=t10sw;
   t10sw:=1;
   ConvertHand(handBin, hand);
   t10sw:=t10swSave;

   for suit:=0 to 3 do
     for side:=0 to 3 do
     begin
       pbnhand[suit,side]:=String(hand[side,suit]); {** swap suit and side index **}
       for k:=14 downto 1 do
         if  (Copy(pbnhand[suit,side],k,1)<>' ') and
             (Copy(pbnhand[suit,side],k,1)<>'-') and
             (Copy(pbnhand[suit,side],k,1)<>'')  then
         begin
           pbnhand[suit,side]:=Copy(pbnhand[suit,side],1,k);
           goto PB1;
         end;
       pbnhand[suit,side]:='';

       PB1:
     end;

   writeln(tfile, '[Deal "N:',
           pbnhand[3,0],'.',pbnhand[2,0],'.',pbnhand[1,0],'.',pbnhand[0,0],' ',
           pbnhand[3,2],'.',pbnhand[2,2],'.',pbnhand[1,2],'.',pbnhand[0,2],' ',
           pbnhand[3,1],'.',pbnhand[2,1],'.',pbnhand[1,1],'.',pbnhand[0,1],' ',
           pbnhand[3,3],'.',pbnhand[2,3],'.',pbnhand[1,3],'.',pbnhand[0,3],'"]');

   writeln(tfile, '[Declarer "?"]');
   writeln(tfile, '[Contract "?"]');
   writeln(tfile, '[Result "?"]');
   writeln(tfile);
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
   StrPCopy(Mes,v270+char(13)+outname);
   Application.MessageBox(Mes,zError,MB_OK+MB_ICONSTOP);
 end;

end;

{***** Save Hand Records as PBN (Portable Bridge Notation)
       ii: board no.                                         *****}

procedure  PBNSaveHandRecords(var lst: text; ii: integer);

var
 hand:               HandType;
 handBin:            handBintype;
 pbnhand:            array[0..3,0..3] of string;
 pbncontract:        string;
 pbnbid:             string;
 pbncard:            string;

 vul, dealer,
 suit, side,
 trkno, column,
 i, j, k:            integer;

 reloc:              array[0..3] of integer;

const
 sidechr:             array[0..4] of char = ( 'N', 'S', 'E', 'W', ' ' );
 vulchrPBN:           array[0..3] of string =
                      ( 'None', 'NS', 'EW', 'All' );

label
  PB1, PB2;

begin
 cmerr:=0;

 vul:=VULT_[ii];
 dealer:=DEALERT_[ii];
 for  i := 0 to 3 do
   for  j := 0 to 3 do
     handBin[i,j]:=HANDT_[ii,i,j];
 t10swSave:=t10sw;
 t10sw:=1;
 ConvertHand(handBin, hand);
 t10sw:=t10swSave;

 writeln(lst, '[Event "?"]');
 writeln(lst, '[Site "?"]');
 writeln(lst, '[Date "?"]');
 writeln(lst, '[Board "',BoardNo[ii],'"]');
 writeln(lst, '[West "?"]');
 writeln(lst, '[North "?"]');
 writeln(lst, '[East "?"]');
 writeln(lst, '[South "?"]');
 writeln(lst, '[Dealer "',sidechr[dealer],'"]');
 writeln(lst, '[Vulnerable "',vulchrPBN[vul],'"]');

 for suit:=0 to 3 do
   for side:=0 to 3 do
   begin
     pbnhand[suit,side]:=String(hand[side,suit]); {** swap suit and side index **}
     for k:=14 downto 1 do
       if  (Copy(pbnhand[suit,side],k,1)<>' ') and
           (Copy(pbnhand[suit,side],k,1)<>'-') and
           (Copy(pbnhand[suit,side],k,1)<>'')  then
       begin
         pbnhand[suit,side]:=Copy(pbnhand[suit,side],1,k);
         goto PB1;
       end;
     pbnhand[suit,side]:='';

     PB1:
   end;

 writeln(lst, '[Deal "N:',
         pbnhand[3,0],'.',pbnhand[2,0],'.',pbnhand[1,0],'.',pbnhand[0,0],' ',
         pbnhand[3,2],'.',pbnhand[2,2],'.',pbnhand[1,2],'.',pbnhand[0,2],' ',
         pbnhand[3,1],'.',pbnhand[2,1],'.',pbnhand[1,1],'.',pbnhand[0,1],' ',
         pbnhand[3,3],'.',pbnhand[2,3],'.',pbnhand[1,3],'.',pbnhand[0,3],'"]');

 if sby[ii]=5  then  writeln(lst, '[Declarer ""]')
               else  writeln(lst, '[Declarer "',sidechr[sby[ii]],'"]');

 if scnt[ii]='P.O.' then  pbncontract:='Pass'  else
 begin
   pbncontract:='';
   for i:=1 to 4 do
   begin
     if (copy(scnt[ii],i,1)<>'') and (copy(scnt[ii],i,1)<>' ')
        then  pbncontract:=pbncontract+copy(scnt[ii],i,1);
     if  copy(scnt[ii],i,1)='N'  {1N, 2NX etc. ==> 1NT, 2NTX }
        then  pbncontract:=pbncontract+'T';
   end;
 end;
 writeln(lst, '[Contract "',pbncontract,'"]');

 if scnt[ii]='P.O.' then
 begin
   writeln(lst, '[Result ""]');
 end else
 begin
   Val(copy(scnt[ii],1,1),j,cmerr);
   if smd[ii]>0  then  trkno:=smd[ii]+6
                 else  trkno:=smd[ii]+j+6;
   writeln(lst, '[Result "',trkno,'"]');
 end;

{*** Auction section ***}

 writeln(lst, '[Auction "',sidechr[dealer],'"]');

 column:=0;
 for i:=0 to 13 do
   for j:=0 to 3 do
   begin
     if bidsave[i,j,ii]<>'   '  then
     begin
       pbnbid:='';
       for k:=1 to 3 do
       begin
         if (copy(bidsave[i,j,ii],k,1)<>'') and (copy(bidsave[i,j,ii],k,1)<>' ')
            then  pbnbid:=pbnbid+copy(bidsave[i,j,ii],k,1);
         if  copy(bidsave[i,j,ii],k,1)='N'  {1N, 2NX etc. ==> 1NT, 2NTX }
            then  pbnbid:=pbnbid+'T';
         if  copy(bidsave[i,j,ii],k,1)='P'  {P ==> Pass }
            then  pbnbid:=pbnbid+'ass';
       end;

       write(lst, pbnbid, ' ');
       column:=column+1;
       if column=4  then
       begin
         column:=0;
         writeln(lst);
       end;
     end;
   end;

 if column<>0  then  writeln(lst);

 for i:=1 to AltMesSaveNo[ii] do
 begin
   writeln(lst,'; ', AltMesSave[0,i,ii]);
   if  AltMesSave[1,i,ii]<>''  then  writeln(lst,'; ', AltMesSave[1,i,ii]);
 end;

 if scnt[ii]='P.O.' then   goto PB2;

{*** Play section ***}

 if sby[ii]=0  then   { declarer N: relocate ==> E S W N }
 begin
   reloc[0]:=3; reloc[1]:=0; reloc[2]:=1; reloc[3]:=2;
 end else
 if sby[ii]=1  then   { declarer S: relocate ==> W N E S }
 begin
   reloc[0]:=1; reloc[1]:=2; reloc[2]:=3; reloc[3]:=0;
 end else
 if sby[ii]=2  then   { declarer E: relocate ==> S W N E }
 begin
   reloc[0]:=0; reloc[1]:=1; reloc[2]:=2; reloc[3]:=3;
 end else
                      { declarer w: relocate ==> N E S W }
 begin
   reloc[0]:=2; reloc[1]:=3; reloc[2]:=0; reloc[3]:=1;
 end;
  
 writeln(lst, '[Play "',sidechr[nextside[sby[ii]]],'"]');

 for i:=0 to 12 do
 begin
   if (playsave[i,0,ii]='C l') or (playsave[i,0,ii]='C o') then
   begin
     writeln(lst, '*');
     goto PB2;
   end;

  for j:=0 to 3 do
  begin
    pbncard:=playsave[i,reloc[j],ii];
    if pbncard=' - '  then  pbncard:='- ';
    if copy(pbncard,2,1)='1'  then  pbncard:=copy(pbncard,1,1)+'T ';
    write(lst, pbncard);
  end;
  writeln(lst);
 end;

 PB2:
 writeln(lst);
end;

end.
