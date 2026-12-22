unit MBdebug;

interface

uses
  Windows, SysUtils, Messages, Classes, Graphics, Controls,
  Forms, Dialogs,
  MBglob, asmGlob, UnitDebg, UnitNbid;

procedure  NextBidInfo(mode: integer);
procedure  debuginfo(mode: integer);

implementation

{****** Display next bids information ******

        mode:  0=Clear
               1=Update
}

procedure  NextBidInfo(mode: integer);
var
 i, l, l1, alt,
 i1, i2, j, k:  integer;
 BidSuit:       integer;
 AllILL:        integer;

 HCPMin, HCPMin_ILL, HCPMax,
 TPMin,  TPMin_ILL,  TPMax:  integer;
 NsuitMin, NsuitMin_ILL,
 NsuitMax, NsuitMax_ILL:     array[0..3] of integer;

 bidm, bidp:     string;
 status:         string;
 a1, a2, b1, b2: string;
 altmes:         array[0..3] of string;
 bidtbl:         BidTableTypePtr;

label   BD1, BD2, BD4, BD6, BD8, EXIT;

procedure WriteCallInfo;
label   EXIT;
begin
   if AllILL=1 then  goto EXIT;

   a1:=copy(bidp+'  ',1,3)+status;

   b1:=IntToStr(HCPMin_ILL);
   if (b1='0') or (b1='31') or (HCPMin_ILL=HCPMin) then  b1:='    '
             else  if Length(b1)=1  then  b1:=' ('+b1+')'
                                    else  b1:= '('+b1+')';
   a1:=a1+' '+b1;

   b1:=IntToStr(HCPMin);
   if (b1='0') or (b1='31') then  b1:='  '
             else  if Length(b1)=1  then  b1:=' '+b1;
   b2:=IntToStr(HCPMax);
   if b2='31' then  b2:='  '
             else  if Length(b2)=1  then  b2:=' '+b2;
   a1:=a1+b1+'-'+b2;

   b1:=IntToStr(TPMin_ILL);
   if (b1='0') or (b1='31') or (TPMin_ILL=TPMin) then  b1:='    '
             else  if Length(b1)=1  then  b1:=' ('+b1+')'
                                    else  b1:= '('+b1+')';
   a1:=a1+' '+b1;

   b1:=IntToStr(TPMin);
   if (b1='0') or (b1='31') then  b1:='  '
             else  if Length(b1)=1  then  b1:=' '+b1;
   b2:=IntToStr(TPMax);
   if b2='31' then  b2:='  '
             else  if Length(b2)=1  then  b2:=' '+b2;
   a1:=a1+b1+'-'+b2;

   b1:=IntToStr(NsuitMin[0]);
   if b1='0' then  b1:=' ';
   b2:=IntToStr(NsuitMax[0]);
   if b2='13' then  b2:=' ';
   a1:=a1+'  '+b1+'-'+b2;

   if (NsuitMin_ILL[0]=NsuitMin[0]) and (NsuitMax_ILL[0]=NsuitMax[0])
   then  a2:='     '
   else  begin
           b1:=IntToStr(NsuitMin_ILL[0]);
           if b1='0' then  b1:=' ';
           b2:=IntToStr(NsuitMax_ILL[0]);
           if b2='13' then  b2:=' ';
           a2:='('+b1+'-'+b2+')';
         end;
   a1:=a1+a2;

   b1:=IntToStr(NsuitMin[1]);
   if b1='0' then  b1:=' ';
   b2:=IntToStr(NsuitMax[1]);
   if b2='13' then  b2:=' ';
   a1:=a1+'  '+b1+'-'+b2;

   if (NsuitMin_ILL[1]=NsuitMin[1]) and (NsuitMax_ILL[1]=NsuitMax[1])
   then  a2:='     '
   else  begin
           b1:=IntToStr(NsuitMin_ILL[1]);
           if b1='0' then  b1:=' ';
           b2:=IntToStr(NsuitMax_ILL[1]);
           if b2='13' then  b2:=' ';
           a2:='('+b1+'-'+b2+')';
         end;
   a1:=a1+a2;

   b1:=IntToStr(NsuitMin[2]);
   if b1='0' then  b1:=' ';
   b2:=IntToStr(NsuitMax[2]);
   if b2='13' then  b2:=' ';
   a1:=a1+'  '+b1+'-'+b2;

   if (NsuitMin_ILL[2]=NsuitMin[2]) and (NsuitMax_ILL[2]=NsuitMax[2])
   then  a2:='     '
   else  begin
           b1:=IntToStr(NsuitMin_ILL[2]);
           if b1='0' then  b1:=' ';
           b2:=IntToStr(NsuitMax_ILL[2]);
           if b2='13' then  b2:=' ';
           a2:='('+b1+'-'+b2+')';
         end;
   a1:=a1+a2;

   b1:=IntToStr(NsuitMin[3]);
   if b1='0' then  b1:=' ';
   b2:=IntToStr(NsuitMax[3]);
   if b2='13' then  b2:=' ';
   a1:=a1+'  '+b1+'-'+b2;

   if (NsuitMin_ILL[3]=NsuitMin[3]) and (NsuitMax_ILL[3]=NsuitMax[3])
   then  a2:='     '
   else  begin
           b1:=IntToStr(NsuitMin_ILL[3]);
           if b1='0' then  b1:=' ';
           b2:=IntToStr(NsuitMax_ILL[3]);
           if b2='13' then  b2:=' ';
           a2:='('+b1+'-'+b2+')';
         end;
   a1:=a1+a2;

   FormNbid.Memo1.Lines.Add(a1+copy('  '+altmes[0]+' '+altmes[1]+' '+altmes[2]+' '+altmes[3],1,50));

   EXIT:
end; {WriteCallInfo}

procedure GetNextPassAdrress(bidtbl: BidTableTypePtr;  var l: integer);
var
  i, j:    integer;

label  REP;

begin
 REP:
 if (bidtbl^[l+1] and $E0) = $E0  {pass ?}
   then l:=(((bidtbl^[l+19] and 7) shl 8)+bidtbl^[l+18])*20
   else  begin  l:=l+20;  goto REP;  end;
end;  {GetNextPassAdrress}

begin
 if  mode=0  then
 begin
   FormNbid.Memo1.Lines.Clear;
   goto EXIT;
 end;

 FormNbid.Memo1.Lines.Add('--'+SymSidechr[SymbolNo,cside]+'--------------------------------------------------------------------');

 if (opsidesave<=1) and (eot<>0)  then
 begin
   FormNbid.Memo1.Lines.Add('No Bidding Rule Table.');
   goto EXIT;
 end;
 FormNbid.Memo1.Lines.Add('Call      HCP       TP     Club      Diamond   Heart     Spade     Alert');

 if opsidesave=0  then  bidtbl:=segbidtblNS_WK  else
 if opsidesave=1  then  bidtbl:=segbidtblEW_WK  else
 if cside<=1      then  bidtbl:=segbidtblNS_WK
                  else  bidtbl:=segbidtblEW_WK;

 if opsidesave<=1 then  l:=NXTADR_  else
   begin
     l:=0;
     if  nbid>1 then
     begin
       GetNextPassAdrress(bidtbl, l);
       if  nbid>2 then
       begin
         GetNextPassAdrress(bidtbl, l);
         if  nbid>3 then
           GetNextPassAdrress(bidtbl, l);
       end;
     end;
   end;

 bidp:='**';   {Previous Call}

 BD1:
 { Call }
 l1 := bidtbl^[l+1] shr 2;                   {SUIT,LEVEL}
 i1 := l1 shr 3;
 i2 := l1 and 7;
 if i1<=4 then  bidm := BidChar[i1,i2];
 if i1=5  then  bidm := XChar;
 if i1=6  then  bidm := XXChar;
 if i1=7  then  bidm := PassChar;

 if bidm=bidp  then  goto  BD2;

 if bidp<>'**' then  WriteCallInfo;

 { Initialize }
 bidp:=bidm;
 BidSuit:=i1;
 AllILL:=1;

 HCPMin:=31;
 HCPMin_ILL:=31;
 HCPMax:=0;
 TPMin:=31;
 TPMin_ILL:=31;
 TPMax:=0;
 for i:=0 to 3 do NsuitMin[i]:=13;
 for i:=0 to 3 do NsuitMax[i]:=0;
 for i:=0 to 3 do NsuitMin_ILL[i]:=13;
 for i:=0 to 3 do NsuitMax_ILL[i]:=0;

 { Alert }
 alt := bidtbl^[l+7];
 if alt<>0  then
 begin
   for j:= 0 to 3  do
   begin
     if opsidesave=0  then  a1 := altmesNS[j,alt]
                      else  a1 := altmesEW[j,alt];
     k:=25;
     while (k>0) and (a1[k]=' ')  do  k:=k-1;
     altmes[j]:=copy(a1,1,k);
   end;
 end else
 begin
   altmes[0]:='';
   altmes[1]:='';
   altmes[2]:='';
   altmes[3]:='';
 end;

 BD2:
 { Check ILL }
 if (bidtbl^[l+6] and 4)=0 then AllILL:=0;

 { Check vulnerability }
 i1:=bidtbl^[l+5] and 3; { i1: 1=Non-vul, 2=Vul }
 if i1=0 then goto BD6;
 if i1=3 then goto BD4;  { EXTENDED VULNERABILITY CONDITION? }

 if (i1=1) and (vul=0)  then  goto BD6;
 if (i1=1) and (vul=1) and (cside>=2)  then  goto BD6;
 if (i1=1) and (vul=2) and (cside<=1)  then  goto BD6;
 if (i1=2) and (vul=3)  then  goto BD6;
 if (i1=2) and (vul=1) and (cside<=1)  then  goto BD6;
 if (i1=2) and (vul=2) and (cside>=2)  then  goto BD6;
 goto BD8; { Ignore }

BD4:
 i1:= (bidtbl^[l+6] shr 5) and 3; { 0=–¡•ûFnon-vul  “GFnon-vul }
                                  { 1=–¡•ûFnon-vul  “GFvul     }
                                  { 2=–¡•ûFvul      “GFnon-vul }
                                  { 3=–¡•ûFvul      “GFvul     }

 if (i1=0) and (vul=0)  then  goto BD6;
 if (i1=1) and (vul=1) and (cside>=2)  then  goto BD6;
 if (i1=1) and (vul=2) and (cside<=1)  then  goto BD6;
 if (i1=2) and (vul=1) and (cside<=1)  then  goto BD6;
 if (i1=2) and (vul=2) and (cside>=2)  then  goto BD6;
 if (i1=3) and (vul=3)  then  goto BD6;
 goto BD8; { Ignore }

 BD6:
 l1:=(bidtbl^[l+6] shr 3) and 3;             {STATUS}
 if l1=0 then  status:='  ';
 if l1=1 then  status:='F ';
 if l1=2 then  status:='FG';
 if l1=3 then  status:='MP';

 if (bidtbl^[l+6] and 4)=0 then  { ILL=0 }
 begin
   { Update Normal HCP and TP minimum condition }
   i1 := bidtbl^[l] and $1F;
   if i1=0 then  i1:=bidtbl^[l+2] and $1F;
   if not (((bidtbl^[l+17] and 1)=1) and (i1=0))  then  {Ignore when PLY=1 and TPMin=0 }
     if i1<TPMin then TPMin:=i1;

   i1 := bidtbl^[l+2] and $1F;
   i2 := ((bidtbl^[l+3] and 3) shl 3) + bidtbl^[l+2] shr 5;
   if not (((bidtbl^[l+17] and 1)=1) and ((bidtbl^[l] and $1F)=0) and (i1=0))  then  {Ignore when PLY=1 and HCPMin=TPMin=0 }
     if i1<HCPMin then HCPMin:=i1;

   { Update Normal suit length condition }
   for i := 0 to 3 do  {i:suit no.}
   begin
     i1 := bidtbl^[l+2*i+8] and $1F;
     i2 := ((bidtbl^[l+2*i+9] and 3) shl 3) + bidtbl^[l+2*i+8] shr 5;
     if (i1 and $10)=0 then
     begin
       if (i1 and $F)<NsuitMin[i] then NsuitMin[i]:=(i1 and $F);
     end else  NsuitMin[i]:=0;

     if (i2 and $10)=0 then
     begin
       if (i2 and $F)>NsuitMax[i] then NsuitMax[i]:=(i2 and $F);
     end else  NsuitMax[i]:=13;
   end;
 end;

 { Update Full HCP and TP condition }
 i1 := bidtbl^[l] and $1F;
 if i1=0 then  i1:=bidtbl^[l+2] and $1F;
 i2 := ((bidtbl^[l+1] and 3) shl 3) + bidtbl^[l] shr 5;
 if not (((bidtbl^[l+17] and 1)=1) and (i1=0))  then  {Ignore when PLY=1 and TPMin=0 }
   if i1<TPMin_ILL then TPMin_ILL:=i1;
 if i2>TPMax then TPMax:=i2;

 i1 := bidtbl^[l+2] and $1F;
 i2 := ((bidtbl^[l+3] and 3) shl 3) + bidtbl^[l+2] shr 5;
 if not (((bidtbl^[l+17] and 1)=1) and ((bidtbl^[l] and $1F)=0) and (i1=0))  then  {Ignore when PLY=1 and HCPMin=TPMin=0 }
   if i1<HCPMin_ILL then HCPMin_ILL:=i1;

 if i2=31 then  i2 := ((bidtbl^[l+1] and 3) shl 3) + bidtbl^[l] shr 5;
 if i2>HCPMax then HCPMax:=i2;

 { Update Full suit length condition }
 for i := 0 to 3 do  {i:suit no.}
 begin
   i1 := bidtbl^[l+2*i+8] and $1F;
   i2 := ((bidtbl^[l+2*i+9] and 3) shl 3) + bidtbl^[l+2*i+8] shr 5;
   if (i1 and $10)=0 then
   begin
     if (i1 and $F)<NsuitMin_ILL[i] then NsuitMin_ILL[i]:=(i1 and $F);
   end else  NsuitMin_ILL[i]:=0;

   if (i2 and $10)=0 then
   begin
     if (i2 and $F)>NsuitMax_ILL[i] then NsuitMax_ILL[i]:=(i2 and $F);
   end else  NsuitMax_ILL[i]:=13;
 end;

 BD8:
 { EOB }
 i1 := (bidtbl^[l+6] and 1);
 if i1=0  then  begin l:=l+20;  goto BD1;  end;
 WriteCallInfo;

 EXIT:
end;

{****** Display debug information about bid or play ******

        mode:  0=Clear
               1=Bid
               2=Play
}

procedure  debuginfo(mode: integer);

var
 i:           integer;
 caw1, caw2,
 cah1, cah2,
 cas1, cas2:  integer;
 a:           string;

label  REP, EXIT;

{ ********** convert integer to 4 HEX characters }

function  hex4(n: word):  char4;
const
  suji:              string = '0123456789ABCDEF';

var
  m1, m2, m3, m4:   word;

begin
  m1 := (n and $f000) shr 12;
  m2 := (n and $f00 ) shr  8;
  m3 := (n and $f0  ) shr  4;
  m4 := (n and $f   )       ;
  hex4 := suji[m1+1]+suji[m2+1]+suji[m3+1]+suji[m4+1];
end;  {hex4}

begin
 if  DebugMode=0   then  goto EXIT;

 if  mode=0  then
 begin
   FormDebg.Memo1.Lines.Clear;
   goto EXIT;
 end;

{$I-}
 AssignFile(tfile,ExecDir+'debuginf.txt');
 Rewrite(tfile);
{$I+}
 ioresultw:=ioresult;     {Do not delete thist line !! ioresult must be called}

 if mode=1 then
 begin
  writeln(tfile,'                  NORTH');
  writeln(tfile,z384, '      S ', hand[0,3]);
  writeln(tfile,z384, '      H ', hand[0,2]);
  writeln(tfile,z384, '      D ', hand[0,1]);
  writeln(tfile,z384, '      C ', hand[0,0]);
  writeln(tfile,'       WEST                    EAST');
  writeln(tfile,'     S ', hand[3,3], '        ', 'S ', hand[2,3]);
  writeln(tfile,'     H ', hand[3,2], '        ', 'H ', hand[2,2]);
  writeln(tfile,'     D ', hand[3,1], '        ', 'D ', hand[2,1]);
  writeln(tfile,'     C ', hand[3,0], '        ', 'C ', hand[2,0]);
  writeln(tfile,z384,'        SOUTH');
  writeln(tfile,z384,'      S ', hand[1,3]);
  writeln(tfile,z384,'      H ', hand[1,2]);
  writeln(tfile,z384,'      D ', hand[1,1]);
  writeln(tfile,z384,'      C ', hand[1,0]);
  writeln(tfile);

  writeln(tfile,'Bid = ',bid,' ===============================================================');
  writeln(tfile,'              North South East  West               North South East  West');
  writeln(tfile,'HCP min-max ',BHCPMN_[0]:3,'-',BHCPMX_[0]:2,
                               BHCPMN_[1]:3,'-',BHCPMX_[1]:2,
                               BHCPMN_[2]:3,'-',BHCPMX_[2]:2,
                               BHCPMN_[3]:3,'-',BHCPMX_[3]:2,
               '         Ace ',BNACE_[0]:6,     BNACE_[1]:6,
                               BNACE_[2]:6,     BNACE_[3]:6);

  writeln(tfile,' TP min-max ',BTPMN_[0]:3,'-', BTPMX_[0]:2,
                               BTPMN_[1]:3,'-', BTPMX_[1]:2,
                               BTPMN_[2]:3,'-', BTPMX_[2]:2,
                               BTPMN_[3]:3,'-', BTPMX_[3]:2,
               '  DP min-max ',BDPMN_[0]:3,'-', BDPMX_[0]:2,
                               BDPMN_[1]:3,'-', BDPMX_[1]:2,
                               BDPMN_[2]:3,'-', BDPMX_[2]:2,
                               BDPMN_[3]:3,'-', BDPMX_[3]:2);

  writeln(tfile);
  writeln(tfile,'  C min-max ',BSUITMN_[0,0]:3,'-',BSUITMX_[0,0]:2,
                               BSUITMN_[0,1]:3,'-',BSUITMX_[0,1]:2,
                               BSUITMN_[0,2]:3,'-',BSUITMX_[0,2]:2,
                               BSUITMN_[0,3]:3,'-',BSUITMX_[0,3]:2,
               '   D min-max ',BSUITMN_[1,0]:3,'-',BSUITMX_[1,0]:2,
                               BSUITMN_[1,1]:3,'-',BSUITMX_[1,1]:2,
                               BSUITMN_[1,2]:3,'-',BSUITMX_[1,2]:2,
                               BSUITMN_[1,3]:3,'-',BSUITMX_[1,3]:2);

  writeln(tfile,'  H min-max ',BSUITMN_[2,0]:3,'-',BSUITMX_[2,0]:2,
                               BSUITMN_[2,1]:3,'-',BSUITMX_[2,1]:2,
                               BSUITMN_[2,2]:3,'-',BSUITMX_[2,2]:2,
                               BSUITMN_[2,3]:3,'-',BSUITMX_[2,3]:2,
               '   S min-max ',BSUITMN_[3,0]:3,'-',BSUITMX_[3,0]:2,
                               BSUITMN_[3,1]:3,'-',BSUITMX_[3,1]:2,
                               BSUITMN_[3,2]:3,'-',BSUITMX_[3,2]:2,
                               BSUITMN_[3,3]:3,'-',BSUITMX_[3,3]:2);
  writeln(tfile);
 end else
 begin
  playsavew[trkno-1, dpos[1,cside]]:=String(pcard);
  writeln(tfile,'                  NORTH');
  writeln(tfile,z384, '      S ', hand[0,3]);
  writeln(tfile,z384, '      H ', hand[0,2]);
  writeln(tfile,z384, '      D ', hand[0,1]);
  writeln(tfile,z384, '      C ', hand[0,0]);
  writeln(tfile,'       WEST                    EAST');
  writeln(tfile,'     S ', hand[3,3], '  ',copy(playsavew[trkno-1, 2]+'   ',1,3),
                  '   S ', hand[2,3]);
  writeln(tfile,'     H ', hand[3,2], copy(playsavew[trkno-1, 1]+'   ',1,3),

                                   ' ',copy(playsavew[trkno-1, 3]+'   ',1,3),
                    ' H ', hand[2,2]);
  writeln(tfile,'     D ', hand[3,1], '  ',copy(playsavew[trkno-1, 0]+'   ',1,3),
                  '   D ', hand[2,1]);
  writeln(tfile,'     C ', hand[3,0], '        ', 'C ', hand[2,0]);
  writeln(tfile,z384,'        SOUTH');
  writeln(tfile,z384,'      S ', hand[1,3]);
  writeln(tfile,z384,'      H ', hand[1,2]);
  writeln(tfile,z384,'      D ', hand[1,1]);
  writeln(tfile,z384,'      C ', hand[1,0]);
  writeln(tfile);

  writeln(tfile,'Play = ',pcard,' (Thread:',ThreadNumber:2,') ==================================================');
  writeln(tfile,'              North South East  West               North South East  West');
  writeln(tfile,'HCP min-max ',PHCPMN_[0]:3,'-',BHCPMX_[0]:2,
                               PHCPMN_[1]:3,'-',BHCPMX_[1]:2,
                               PHCPMN_[2]:3,'-',BHCPMX_[2]:2,
                               PHCPMN_[3]:3,'-',BHCPMX_[3]:2,
               '         Ace ',BNACE_[0]:6,     BNACE_[1]:6,
                               BNACE_[2]:6,     BNACE_[3]:6);

  writeln(tfile,'    certain (',QHCPMN_[0]:2,'-',QHCPMX_[0]:2,
                                QHCPMN_[1]:3,'-',QHCPMX_[1]:2,
                                QHCPMN_[2]:3,'-',QHCPMX_[2]:2,
                                QHCPMN_[3]:3,'-',QHCPMX_[3]:2,')');

  writeln(tfile,' TP min-max ',PTPMN_[0]:3,'-', BTPMX_[0]:2,
                               PTPMN_[1]:3,'-', BTPMX_[1]:2,
                               PTPMN_[2]:3,'-', BTPMX_[2]:2,
                               PTPMN_[3]:3,'-', BTPMX_[3]:2,
               '  DP min-max ',BDPMN_[0]:3,'-', BDPMX_[0]:2,
                               BDPMN_[1]:3,'-', BDPMX_[1]:2,
                               BDPMN_[2]:3,'-', BDPMX_[2]:2,
                               BDPMN_[3]:3,'-', BDPMX_[3]:2);

  writeln(tfile);
  writeln(tfile,'  C min-max ',PSUITMN_[0,0]:3,'-',PSUITMX_[0,0]:2,
                               PSUITMN_[0,1]:3,'-',PSUITMX_[0,1]:2,
                               PSUITMN_[0,2]:3,'-',PSUITMX_[0,2]:2,
                               PSUITMN_[0,3]:3,'-',PSUITMX_[0,3]:2,
               '   D min-max ',PSUITMN_[1,0]:3,'-',PSUITMX_[1,0]:2,
                               PSUITMN_[1,1]:3,'-',PSUITMX_[1,1]:2,
                               PSUITMN_[1,2]:3,'-',PSUITMX_[1,2]:2,
                               PSUITMN_[1,3]:3,'-',PSUITMX_[1,3]:2);
  writeln(tfile,'    certain (',QSUITMN_[0,0]:2,'-',QSUITMX_[0,0]:2,
                                QSUITMN_[0,1]:3,'-',QSUITMX_[0,1]:2,
                                QSUITMN_[0,2]:3,'-',QSUITMX_[0,2]:2,
                                QSUITMN_[0,3]:3,'-',QSUITMX_[0,3]:2,
               ')    certain (',QSUITMN_[1,0]:2,'-',QSUITMX_[1,0]:2,
                                QSUITMN_[1,1]:3,'-',QSUITMX_[1,1]:2,
                                QSUITMN_[1,2]:3,'-',QSUITMX_[1,2]:2,
                                QSUITMN_[1,3]:3,'-',QSUITMX_[1,3]:2,')');

  writeln(tfile,'  H min-max ',PSUITMN_[2,0]:3,'-',PSUITMX_[2,0]:2,
                               PSUITMN_[2,1]:3,'-',PSUITMX_[2,1]:2,
                               PSUITMN_[2,2]:3,'-',PSUITMX_[2,2]:2,
                               PSUITMN_[2,3]:3,'-',PSUITMX_[2,3]:2,
               '   S min-max ',PSUITMN_[3,0]:3,'-',PSUITMX_[3,0]:2,
                               PSUITMN_[3,1]:3,'-',PSUITMX_[3,1]:2,
                               PSUITMN_[3,2]:3,'-',PSUITMX_[3,2]:2,
                               PSUITMN_[3,3]:3,'-',PSUITMX_[3,3]:2);
  writeln(tfile,'    certain (',QSUITMN_[2,0]:2,'-',QSUITMX_[2,0]:2,
                                QSUITMN_[2,1]:3,'-',QSUITMX_[2,1]:2,
                                QSUITMN_[2,2]:3,'-',QSUITMX_[2,2]:2,
                                QSUITMN_[2,3]:3,'-',QSUITMX_[2,3]:2,
               ')    certain (',QSUITMN_[3,0]:2,'-',QSUITMX_[3,0]:2,
                                QSUITMN_[3,1]:3,'-',QSUITMX_[3,1]:2,
                                QSUITMN_[3,2]:3,'-',QSUITMX_[3,2]:2,
                                QSUITMN_[3,3]:3,'-',QSUITMX_[3,3]:2,')');
  writeln(tfile);
 end;

 if (mode=1) and ((CURLEN_=0) or ((CURLEN_>0) and (FIND_=1)))  then
 begin
  writeln(tfile,'             C        D        H        S       NT         X       XX     Pass');
  write  (tfile,'Lev 1 ',FREQ_[0,0]:4,'(',FREQ_ORG_[0,0]:3,')',FREQ_[0,1]:4,'(',FREQ_ORG_[0,1]:3,')',
                         FREQ_[0,2]:4,'(',FREQ_ORG_[0,2]:3,')',FREQ_[0,3]:4,'(',FREQ_ORG_[0,3]:3,')',
                         FREQ_[0,4]:4,'(',FREQ_ORG_[0,4]:3,')');
  writeln(tfile,' ',     FREQ_[0,5]:4,'(',FREQ_ORG_[0,5]:3,')',FREQ_[0,6]:4,'(',FREQ_ORG_[0,6]:3,')',
                         FREQ_[0,7]:4,'(',FREQ_ORG_[0,7]:3,')');
  writeln(tfile,'Lev 2 ',FREQ_[1,0]:4,'(',FREQ_ORG_[1,0]:3,')',FREQ_[1,1]:4,'(',FREQ_ORG_[1,1]:3,')',
                         FREQ_[1,2]:4,'(',FREQ_ORG_[1,2]:3,')',FREQ_[1,3]:4,'(',FREQ_ORG_[1,3]:3,')',
                         FREQ_[1,4]:4,'(',FREQ_ORG_[1,4]:3,')');
  writeln(tfile,'Lev 3 ',FREQ_[2,0]:4,'(',FREQ_ORG_[2,0]:3,')',FREQ_[2,1]:4,'(',FREQ_ORG_[2,1]:3,')',
                         FREQ_[2,2]:4,'(',FREQ_ORG_[2,2]:3,')',FREQ_[2,3]:4,'(',FREQ_ORG_[2,3]:3,')',
                         FREQ_[2,4]:4,'(',FREQ_ORG_[2,4]:3,')');
  writeln(tfile,'Lev 4 ',FREQ_[3,0]:4,'(',FREQ_ORG_[3,0]:3,')',FREQ_[3,1]:4,'(',FREQ_ORG_[3,1]:3,')',
                         FREQ_[3,2]:4,'(',FREQ_ORG_[3,2]:3,')',FREQ_[3,3]:4,'(',FREQ_ORG_[3,3]:3,')',
                         FREQ_[3,4]:4,'(',FREQ_ORG_[3,4]:3,')');
  writeln(tfile,'Lev 5 ',FREQ_[4,0]:4,'(',FREQ_ORG_[4,0]:3,')',FREQ_[4,1]:4,'(',FREQ_ORG_[4,1]:3,')',
                         FREQ_[4,2]:4,'(',FREQ_ORG_[4,2]:3,')',FREQ_[4,3]:4,'(',FREQ_ORG_[4,3]:3,')',
                         FREQ_[4,4]:4,'(',FREQ_ORG_[4,4]:3,')');
  writeln(tfile,'Lev 6 ',FREQ_[5,0]:4,'(',FREQ_ORG_[5,0]:3,')',FREQ_[5,1]:4,'(',FREQ_ORG_[5,1]:3,')',
                         FREQ_[5,2]:4,'(',FREQ_ORG_[5,2]:3,')',FREQ_[5,3]:4,'(',FREQ_ORG_[5,3]:3,')',
                         FREQ_[5,4]:4,'(',FREQ_ORG_[5,4]:3,')');
  writeln(tfile,'Lev 7 ',FREQ_[6,0]:4,'(',FREQ_ORG_[6,0]:3,')',FREQ_[6,1]:4,'(',FREQ_ORG_[6,1]:3,')',
                         FREQ_[6,2]:4,'(',FREQ_ORG_[6,2]:3,')',FREQ_[6,3]:4,'(',FREQ_ORG_[6,3]:3,')',
                         FREQ_[6,4]:4,'(',FREQ_ORG_[6,4]:3,')');
  writeln(tfile);
 end;

 if mode=2  then
 begin
  writeln(tfile,'FREQ  R0    R1    R2    R3    R4    R5    R6    R7    R8    R9   R10   R11   R12');
  write  (tfile,' C'); for i:= 0 to 12 do write(tfile,FREQP_[0,i]:6); writeln(tfile);
  write  (tfile,' D'); for i:= 0 to 12 do write(tfile,FREQP_[1,i]:6); writeln(tfile);
  write  (tfile,' H'); for i:= 0 to 12 do write(tfile,FREQP_[2,i]:6); writeln(tfile);
  write  (tfile,' S'); for i:= 0 to 12 do write(tfile,FREQP_[3,i]:6); writeln(tfile);
  writeln(tfile,'WIN');
  write  (tfile,' C'); for i:= 0 to 12 do write(tfile,FWIN_[0,i]:6); writeln(tfile);
  write  (tfile,' D'); for i:= 0 to 12 do write(tfile,FWIN_[1,i]:6); writeln(tfile);
  write  (tfile,' H'); for i:= 0 to 12 do write(tfile,FWIN_[2,i]:6); writeln(tfile);
  write  (tfile,' S'); for i:= 0 to 12 do write(tfile,FWIN_[3,i]:6); writeln(tfile);
  writeln(tfile,'LOSE');
  write  (tfile,' C'); for i:= 0 to 12 do write(tfile,FLOSE_[0,i]:6); writeln(tfile);
  write  (tfile,' D'); for i:= 0 to 12 do write(tfile,FLOSE_[1,i]:6); writeln(tfile);
  write  (tfile,' H'); for i:= 0 to 12 do write(tfile,FLOSE_[2,i]:6); writeln(tfile);
  write  (tfile,' S'); for i:= 0 to 12 do write(tfile,FLOSE_[3,i]:6); writeln(tfile);
  writeln(tfile,'PFACT1');
  write  (tfile,' C'); for i:= 0 to 12 do write(tfile,smallint(PFACT1_[0,i]):6); writeln(tfile);
  write  (tfile,' D'); for i:= 0 to 12 do write(tfile,smallint(PFACT1_[1,i]):6); writeln(tfile);
  write  (tfile,' H'); for i:= 0 to 12 do write(tfile,smallint(PFACT1_[2,i]):6); writeln(tfile);
  write  (tfile,' S'); for i:= 0 to 12 do write(tfile,smallint(PFACT1_[3,i]):6); writeln(tfile);
  writeln(tfile);

  writeln(tfile,'SAMPLE=',NSAMPLE_:3,'  BRANCH=',NBRANCH_:8,'  EXPECT=',NEXPECT_:8,
                '         RSEED1=',hex4(R1SEED_),'  RSEED2=',hex4(R2SEED_));

  if SPLAY_NOHIT_<>0  then
  begin
    cas1:=0;
    cas2:=0;
    cah1:=0;
    cah2:=0;
    caw1:=0;
    caw2:=0;
    for i:=0 to 65535 do
    begin
      if  BUFWLTAB1_[i,0]<>$ff  then  caw1:=caw1+1;
      if  BUFHPTAB1_[i,0]<>$ff  then  cah1:=cah1+1;
      if (BUFFAREA1_[i,6]<>$ff) or (BUFFAREA1_[i,7]<>$ff)  then  cas1:=cas1+1;
    end;
    caw1:=(caw1*100) div 65536;
    cah1:=(cah1*100) div 65536;
    cas1:=(cas1*100) div 65536;

    for i:=0 to 65535 do
    begin
      if  BUFWLTAB2_[i,0]<>$ff  then  caw2:=caw2+1;
      if  BUFHPTAB2_[i,0]<>$ff  then  cah2:=cah2+1;
      if (BUFFAREA2_[i,6]<>$ff) or (BUFFAREA2_[i,7]<>$ff)  then  cas2:=cas2+1;
    end;
    caw2:=(caw2*100) div 65536;
    cah2:=(cah2*100) div 65536;
    cas2:=(cas2*100) div 65536;

    writeln(tfile,'Cache Hit 1: Depth2=',BUF7_HIT1_:6, '  Depth3=',BUF6_HIT1_:7,
                             '  Depth4=',BUF5_HIT1_:7, '  Depth5=',BUF4_HIT1_:8);
    writeln(tfile,'Cache Hit 2: Depth2=',BUF7_HIT2_:6, '  Depth3=',BUF6_HIT2_:7,
                             '  Depth4=',BUF5_HIT2_:7, '  Depth5=',BUF4_HIT2_:8);
    writeln(tfile,'Miss Hit   : Depth2=',BUF7_NOHIT_:6,'  Depth3=',BUF6_NOHIT_:7,
                             '  Depth4=',BUF5_NOHIT_:7,'  Depth5=',BUF4_NOHIT_:8);

    writeln(tfile,'Cache Hit 1: WLTABLE=',WLTAB_HIT1_:9,  '  HPLAY=',HPLAY_HIT1_:9,
                  '  SPLAY=',SPLAY_HIT1_:9);
    writeln(tfile,'Cache Hit 2: WLTABLE=',WLTAB_HIT2_:9,  '  HPLAY=',HPLAY_HIT2_:9,
                  '  SPLAY=',SPLAY_HIT2_:9);
    writeln(tfile,'Miss Hit   : WLTABLE=',WLTAB_NOHIT_:9, '  HPLAY=',HPLAY_NOHIT_:9,
                  '  SPLAY=',SPLAY_NOHIT_:9);
    writeln(tfile,'Cache Filled:WLTABLE=',caw1:3,'%,',caw2:3,'%',
                  '  HPLAY=',cah1:3,'%,',cah2:3,'%','  SPLAY=',cas1:3,'%,',cas2:3,'%',
                  '  Search Depth=',NSERCH_);
  end else
  begin
    writeln(tfile,'CacheHit1:T7=',BUF7_HIT1_:6, ' T8=',BUF6_HIT1_:7, ' T9=',BUF5_HIT1_:7,
                      ' T10=',BUF4_HIT1_:8,' T11=',BUF3_HIT1_:8,' T12=',BUF2_HIT1_:8);
    writeln(tfile,'CacheHit2:T7=',BUF7_HIT2_:6, ' T8=',BUF6_HIT2_:7, ' T9=',BUF5_HIT2_:7,
                      ' T10=',BUF4_HIT2_:8,' T11=',BUF3_HIT2_:8,' T12=',BUF2_HIT2_:8);
    writeln(tfile,'Miss Hit :T7=',BUF7_NOHIT_:6, ' T8=',BUF6_NOHIT_:7, ' T9=',BUF5_NOHIT_:7,
                      ' T10=',BUF4_NOHIT_:8,' T11=',BUF3_NOHIT_:8,' T12=',BUF2_NOHIT_:8);
  end;
  writeln(tfile);
 end;
 CloseFile(tfile);


 {$I-}
 AssignFile(tfile,ExecDir+'debuginf.txt');
 Reset(tfile);
 {$I+}
 ioresultw:=ioresult;     {Do not delete thist line !! ioresult must be called}

 while not eof(tfile)  do
 begin
   readln(tfile, a);
   FormDebg.Memo1.Lines.Add(a);
 end;
 CloseFile(tfile);

 if not FormDebg.Visible  then  FormDebg.Show;

 EXIT:
end;

end.