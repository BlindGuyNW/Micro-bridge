unit Unitbrow;

interface
{$WARN UNIT_DEPRECATED OFF}
uses
  Windows, SysUtils,  Messages, Classes, Graphics, Controls,
  Forms, Dialogs, StdCtrls, Buttons, Grids, ExtCtrls, Outline,
  MBglob;

type
  TFormBrow = class(TForm)
    Grid1: TStringGrid;
    CloseBtn: TBitBtn;
    Outline2: TOutline;
    SeqPanel: TPanel;
    AboutBtn: TBitBtn;
    Outline1: TOutline;
    Label1: TLabel;
    Label2: TLabel;
    NsBtn: TSpeedButton;
    EwBtn: TSpeedButton;
    procedure FormCreate(Sender: TObject);
    procedure CloseBtnClick(Sender: TObject);
    procedure FormResize(Sender: TObject);
    procedure Outline1Click(Sender: TObject);
    procedure Outline2Click(Sender: TObject);
    procedure Grid1TopLeftChanged(Sender: TObject);
    procedure AboutBtnClick(Sender: TObject);
    procedure FormShow(Sender: TObject);
    procedure NsBtnClick(Sender: TObject);
    procedure EwBtnClick(Sender: TObject);
    procedure Grid1DrawCell(Sender: TObject; Col, Row: Longint;
      Rect: TRect; State: TGridDrawState);
  private
    { Private declarations }
  public
    { Public declarations }
  end;

var
  FormBrow: TFormBrow;
  SelectedItemNS,
  SelectedItemEW    :  integer;

implementation

{$R *.DFM}

procedure TFormBrow.FormResize(Sender: TObject);
var
 Margin, h,w:       integer;
begin
 Margin:=SeqPanel.Left;

 h:=ClientHeight;
 w:=ClientWidth;

 if h<360  then
 begin
   h:=360;
   ClientHeight:=360;
 end;

 OutLine1.Width :=w-CloseBtn.Width-4*Margin;
 OutLine1.Height:=(h div 2)-Margin-OutLine1.Top;
 OutLine1.Left  :=Margin;
 OutLine2.Width :=w-CloseBtn.Width-4*Margin;
 OutLine2.Height:=(h div 2)-Margin-OutLine1.Top;
 OutLine2.Left  :=Margin;
 SeqPanel.Top   :=(h div 2);
 SeqPanel.Left  :=Margin;
 SeqPanel.Width :=w-2*Margin;
 Grid1.Left     :=Margin;
 Grid1.Width    :=w-2*Margin;
 Grid1.Height   :=(h div 2)-SeqPanel.Height-2*Margin;
 Grid1.Top      :=(h div 2)+SeqPanel.Height+Margin;
 Label1.Left    :=w-CloseBtn.Width-Margin;
 Label2.Left    :=w-CloseBtn.Width-Margin;
 NsBtn.Left     :=w-CloseBtn.Width-Margin;
 EwBtn.Left     :=w-EwBtn.Width -Margin;
 CloseBtn.Left  :=w-CloseBtn.Width-Margin;
 AboutBtn.Left  :=w-CloseBtn.Width-Margin;
end;

procedure TFormBrow.FormCreate(Sender: TObject);
var
 NullRect:  TGridRect;
 ScaleFact: real;
begin
 FormResize(Sender);

 ScaleFact:=0.85; {0.85=17/20; 20-pixel is height of 10 points font}

{Cell Width = 10.4*n+6,   n:characters}

 Grid1.DefaultRowHeight:=Round(20*ScaleFact);

 Grid1.ColWidths[ 0]:=Round( 37*ScaleFact); {3}
 Grid1.ColWidths[ 1]:=Round( 48*ScaleFact); {4}

 Grid1.ColWidths[ 2]:=Round( 68*ScaleFact); {6}
 Grid1.ColWidths[ 3]:=Round( 37*ScaleFact); {3}
 Grid1.ColWidths[ 4]:=Round( 58*ScaleFact); {5}

 Grid1.ColWidths[ 5]:=Round( 68*ScaleFact); {6}
 Grid1.ColWidths[ 6]:=Round( 58*ScaleFact); {5}

 Grid1.ColWidths[ 7]:=Round( 89*ScaleFact); {8}
 Grid1.ColWidths[ 8]:=Round( 89*ScaleFact); {8}
 Grid1.ColWidths[ 9]:=Round( 89*ScaleFact); {8}
 Grid1.ColWidths[10]:=Round( 89*ScaleFact); {8}

 Grid1.ColWidths[11]:=Round( 68*ScaleFact); {6}
 Grid1.ColWidths[12]:=Round( 68*ScaleFact); {6}
 Grid1.ColWidths[13]:=Round(1077*ScaleFact); {103}

 if LocalizationCode=2  then
 begin
   Grid1.Cells[ 0,0]:='';
   Grid1.Cells[ 1,0]:='P,V';
   Grid1.Cells[ 2,0]:='H';
   Grid1.Cells[ 3,0]:='D';
   Grid1.Cells[ 4,0]:='Total';
   Grid1.Cells[ 5,0]:='LJ';
   Grid1.Cells[ 6,0]:='A & R';
   Grid1.Cells[ 7,0]:='Trèfle';
   Grid1.Cells[ 8,0]:='Carreau';
   Grid1.Cells[ 9,0]:='Coeur';
   Grid1.Cells[10,0]:='Pique';
   Grid1.Cells[11,0]:='Etat';
   Grid1.Cells[12,0]:='Appliquer';
   Grid1.Cells[13,0]:='Alerte';
 end else
 begin
   Grid1.Cells[ 0,0]:='';
   Grid1.Cells[ 1,0]:='P,V';
   Grid1.Cells[ 2,0]:='HCP';
   Grid1.Cells[ 3,0]:='DP';
   Grid1.Cells[ 4,0]:='Total';
   Grid1.Cells[ 5,0]:='PT';
   Grid1.Cells[ 6,0]:='A & K';
   Grid1.Cells[ 7,0]:='Club';
   Grid1.Cells[ 8,0]:='Diamond';
   Grid1.Cells[ 9,0]:='Heart';
   Grid1.Cells[10,0]:='Spade';
   Grid1.Cells[11,0]:='Status';
   Grid1.Cells[12,0]:='Apply';
   Grid1.Cells[13,0]:='Alert';
 end;

 NullRect.Top:=1;
 NullRect.Left:=2;
 NullRect.Bottom:=1;
 NullRect.Right:=2;
 Grid1.Selection:=NullRect;

 if ScreenSize=3 then
 begin
   Height:=840;
   Width:= 1070;
 end else
 if ScreenSize=2 then
 begin
   Height:=600;
   Width:= 830;
 end else
 if ScreenSize=1 then
 begin
   Height:=480;
   Width:= 720;
 end;

 NsBtn.Caption:=StringReplace(NsBtn.Caption,'NS',SymNS[SymbolNo],[]);
 EwBtn.Caption:=StringReplace(EwBtn.Caption,'EW',SymEW[SymbolNo],[]);

{
 Grid1.Cells[ 0,1]:='1H';
 Grid1.Cells[ 1,1]:='5,VL';
 Grid1.Cells[ 2,1]:='15-17';
 Grid1.Cells[ 3,1]:=' -5';
 Grid1.Cells[ 4,1]:='19-21';
 Grid1.Cells[ 5,1]:=' 5-10';
 Grid1.Cells[ 6,1]:=' 5-10';
 Grid1.Cells[ 7,1]:='5-8 Jxx';
 Grid1.Cells[ 8,1]:='5-8 KQT';
 Grid1.Cells[ 9,1]:=' -C KQT';
 Grid1.Cells[10,1]:='H-  KQT';
 Grid1.Cells[11,1]:='FG, GS';
 Grid1.Cells[12,1]:='S-ST';
 Grid1.Cells[13,1]:='Splinter Bids';

 Grid1.Cells[7,2]:='6-7 QTx';
 Grid1.Cells[7,3]:='6-7 QJx';
 Grid1.Cells[7,4]:='6-7 KQT';
 Grid1.Cells[7,5]:='6-7 AQJ';
 Grid1.Cells[7,6]:='6-7 AKQ';
 Grid1.Cells[7,7]:='6-7 Ace';
 Grid1.Cells[11,2]:='F, R-NS';
 Grid1.Cells[11,3]:='MP,S-ST';
 Grid1.Cells[11,4]:='NF,S-ST';
}
end;

{
procedure TFormBrow.Grid1DrawCell(Sender: TObject; Col, Row: Longint;
  Rect: TRect; State: TGridDrawState);

var
 s: array[0..50] of Char;
begin
 Grid1.Canvas.FillRect(Rect);
 StrPCopy(s, Grid1.Cells[Col, Row]);
 Rect.left:=Rect.left+2;
 DrawText(Grid1.Canvas.Handle, s, -1, Rect, DT_WORDBREAK);
end;
}
procedure CreateBiddingTree(side: integer);
var
 j, i1, i2,
 curbidtbl,
 depth, Eotw, Bid,
 Index, PassCount:      integer;
{%%%%%%%%%%%
 wf:  Text;
%%%%%%%%%%%}

 bidseg:                BidTableTypePtr;
 bidadr:                word;

 bidm:                  string;
 NodePass,
 NodePassCount,
 NodeSegment:           array[0..80] of byte;    {80: max tree depth}
 NodeAddress:           array[0..80] of word;    {80: max tree depth}
 NodeIndex:             array[0..80] of integer; {80: max tree depth}

{Delphi 1.0 TOutline object cause general protection error
                      when tring to open the 25th subtree !!!!!!!!!!
 Delphi 5.0 has no such restrictions                      !!!!!!!!!! }

label
  BT2, BT4;

begin
 Screen.Cursor:=crHourglass;

{*** Build Bidding Tree ***}

{ Set root of tree }

 bidadr := 0;
 curbidtbl:=0;

 if side=0 then Index:=FormBrow.Outline1.Add(0,Root)
           else Index:=FormBrow.Outline2.Add(0,Root);
 depth:=0;
 PassCount:=0;              {PassCount: Count of continuase pass}
 NodePassCount[depth]:=0;
 NodeIndex[depth+1]:=Index; {NodeIndex[depth]:   Index}
 NodeAddress[depth]:=$FFFF; {NodeAddress[depth]: Next Address of same depth node}
 NodePass[depth+1]:=0;      {NodePass[depth]:    0=Normal, 1=Pass must be insearted}

                            {AddressNS[Index]: Top address of next depth of Index}
 if side=0  then  begin  AddressNS[Index]:=bidadr;
                         SegmentNS[Index]:=curbidtbl;  end
            else  begin  AddressEW[Index]:=bidadr;
                         SegmentEW[Index]:=curbidtbl;  end;

                            {EotNS[Index]: Eot flag of next depth of Index}
 if side=0  then  EotNS[Index]:=0
            else  EotEW[Index]:=0;

 depth:=1;

{%%%%%%%%%%%%
 AssignFile(wf,ExecDir+'BROWSE.LOG');
 Rewrite(wf);
%%%%%%%%%%%%}

 while Index<BidSeqMax  do
 begin

 { Add bid to level 'depth' of tree }

   if side=0  then  bidseg := segbidtblNS[curbidtbl]
              else  bidseg := segbidtblEW[curbidtbl];

   Bid := bidseg^[bidadr+1] shr 2;                 {SUIT,LEVEL}
   Eotw := (bidseg^[bidadr+5] shr 2) and 3;        {EOT}
   if Eotw<>2  then
   begin
     i1 := Bid shr 3;
     i2 := Bid and 7;
     if i1<=4 then  bidm := BidChar[i1,i2];
     if i1=5  then  bidm := XChar;
     if i1=6  then  bidm := XXChar;
     if i1=7  then  bidm := PassChar;

     for j:=0 to 4 do
       if copy(bidm,2,2)=SymSuit[0,j]  then
       begin
         bidm:=copy(bidm,1,1)+SymSuit[SymbolNo,j];
         Break;
       end;
     if copy(bidm,3,1)=' '  then  bidm:=copy(bidm,1,2)
                            else  bidm:=copy(bidm,1,3);
     if NodePass[depth]=1   then  bidm:='P -'+bidm;

     if side=0 then Index:=FormBrow.Outline1.AddChild(NodeIndex[depth],bidm)
               else Index:=FormBrow.Outline2.AddChild(NodeIndex[depth],bidm);

     if i1=7 then  if  NodePass[depth]=1  then  PassCount:=PassCount+2
                                          else  PassCount:=PassCount+1
             else  PassCount:=0;

     NodeIndex[depth+1]:=Index;
   end;

 { Search same level node of tree }

   j:=0;
   repeat
     if (bidseg^[bidadr+j+6] and 1)=1  then       {E0B}
     begin
       NodeAddress[depth]:=$FFFF;             {Set Null if not found}
       goto BT2;
     end;
     j:=j+20;
   until Bid<>(bidseg^[bidadr+j+1] shr 2);

   NodeAddress[depth]:=bidadr+j;
   NodeSegment[depth]:=curbidtbl;  {Save address if exist}

   BT2:
   if (Eotw=2) or (PassCount>=4) then
   begin
     while (depth>0) and (NodeAddress[depth]=$FFFF)  do  depth:=depth-1;
     if depth<=0  then  goto BT4;
     bidadr   := NodeAddress[depth];
     curbidtbl:= NodeSegment[depth];
     PassCount:= NodePassCount[depth];
   end else
   begin
     NodePass[depth+1]:=Eotw;       {Next bid must be Pass if Eot=1}
     NodePassCount[depth]:=PassCount;

{%%%%%%%%%%%%
    writeln(wf, depth:2, ' ', NodeIndex[depth+1]:5, ' ',
               NodePassCount[depth],
               NodeAddress[depth]:6, NodeSegment[depth]:6, ' ',bidm);
%%%%%%%%%%%%}

     depth:=depth+1;
     curbidtbl:=bidseg^[bidadr+17] shr 2;  {Change curbidtbl before changing bidadr !!!}
     bidadr := 20*(bidseg^[bidadr+18]+((bidseg^[bidadr+19] and 7) shl 8));
     if side=0  then  begin AddressNS[Index]:=bidadr;
                            SegmentNS[Index]:=curbidtbl; end
                else  begin AddressEW[Index]:=bidadr;
                            SegmentEW[Index]:=curbidtbl; end;
     if side=0  then  EotNS[Index]:=Eotw
                else  EotEW[Index]:=Eotw;
   end;
 end;

 BT4:
{%%%%%%%%%%%
 CloseFile(wf);
%%%%%%%%%%%}

 if side=0  then  FormBrow.Outline1.Items[1].Expand
            else  FormBrow.Outline2.Items[1].Expand;
 if side=0  then  SelectedItemNS:=FormBrow.Outline1.SelectedItem
            else  SelectedItemEW:=FormBrow.Outline2.SelectedItem;
 Screen.Cursor:=crDefault;
end;



procedure  bidinformation(bidadr: word; bidseg: BidTableTypePtr);

var
  l, l1, l2, p1, p2:       word;
  j, k, i1, i2, alt,
  row, rowmax:             integer;
  bidm, bidp, bidw,
  pmin, pmax:              string;
  a1:                      string;
  altmes:                  array[0..3] of string;

label  CL1, EXIT;

begin
 rowmax:=FormBrow.Grid1.RowCount-1; { rowmax should be greater than 255 }
 bidp:='**';   {Previous Call}

 for row:=1 to rowmax do
 begin

   l := bidadr + (row-1)*20;

 { Call }
   l1 := bidseg^[l+1] shr 2;                   {SUIT,LEVEL}
   i1 := l1 shr 3;
   i2 := l1 and 7;
   if i1<=4 then  bidm := BidChar[i1,i2];
   if i1=5  then  bidm := XChar;
   if i1=6  then  bidm := XXChar;
   if i1=7  then  bidm := PassChar;
   if bidm=bidp  then
   begin
     FormBrow.Grid1.Cells[ 0,row]:='  ';
   end else
   begin
     bidw:=bidm;
     for j:=0 to 4 do
       if copy(bidw,2,2)=SymSuit[0,j]  then
       begin
         bidw:=copy(bidw,1,1)+SymSuit[SymbolNo,j];
         Break;
       end;
     FormBrow.Grid1.Cells[ 0,row]:=bidw;
     bidp:=bidm;
   end;

 { Priority and Vulnerability}
   a1:=IntToStr(bidseg^[l+5] shr 5);  {Priority}
   l1 := bidseg^[l+5];
   p1 := l1 and 3;                  {Vul}
   if  p1 = 1   then  a1 := a1+',N';
   if  p1 = 2   then  a1 := a1+',V';
   if  p1 = 3   then
   begin
     p1 := (bidseg^[l+6] shr 5) and 3;   {EVL}
     if  p1 = 0 then  a1 := a1+',NN';
     if  p1 = 1 then  a1 := a1+',NV';
     if  p1 = 2 then  a1 := a1+',VN';
     if  p1 = 3 then  a1 := a1+',VV';
   end;
   FormBrow.Grid1.Cells[ 1,row]:=a1;

 { HCP }
   l1 := bidseg^[l+2];
   l2 := bidseg^[l+3];
   p1 := (l1 and $1f);
   p2 := (l2 and 3)*8 + (l1 shr 5);
   pmin:=IntToStr(p1);
   if Length(pmin)=1  then  pmin:=' '+pmin;
   if  (p1=0) and (p2=31)  then  pmin := '  ';
   if   p2=31              then  pmax := '  '
                           else  begin
                                   pmax:=IntToStr(p2);
                                   if Length(pmax)=1  then  pmax:=' '+pmax;
                                 end;
                                                      {HCPPLUS, HCPMINUS}
   if ((bidseg^[l+3] and 8)=0)  and ((bidseg^[l+3] and 4)=0)  then
       FormBrow.Grid1.Cells[ 2,row]:=pmin+'-'+pmax                  else
   if ((bidseg^[l+3] and 8)<>0) and ((bidseg^[l+3] and 4)=0)  then
       FormBrow.Grid1.Cells[ 2,row]:=pmin+'-'+pmax+'-'              else
   if ((bidseg^[l+3] and 8)=0)  and ((bidseg^[l+3] and 4)<>0) then
       FormBrow.Grid1.Cells[ 2,row]:=pmin+'+'+pmax                  else
   if ((bidseg^[l+3] and 8)<>0) and ((bidseg^[l+3] and 4)<>0) then
       FormBrow.Grid1.Cells[ 2,row]:=pmin+'+'+pmax+'-';

 { DP }
   p1 := bidseg^[l+17] and 1;  {PLY}
   if p1=0  then
   begin
     l1 := bidseg^[l+16] and $F;
     l2 := bidseg^[l+16] shr 4;
     pmin:=IntToStr(l1);
     if  (l1=0) and (l2=15)  then  pmin := ' ';
     if  l2 = 15             then  pmax := ' '
                             else  pmax:=IntToStr(l2);
   end else
   begin
     pmin := ' ';
     pmax := ' ';
   end;
   FormBrow.Grid1.Cells[ 3,row]:=pmin+'-'+pmax;

 { Total Points }
   l1 := bidseg^[l];
   l2 := bidseg^[l+1];
   p1 := (l1 and $1f);
   p2 := (l2 and 3)*8 + (l1 shr 5);
   pmin:=IntToStr(p1);
   if Length(pmin)=1  then  pmin:=' '+pmin;
   if  (p1=0) and (p2=31)  then  pmin := '  ';
   if   p2=31              then  pmax := '  '
                           else  begin
                                   pmax:=IntToStr(p2);
                                   if Length(pmax)=1  then  pmax:=' '+pmax;
                                 end;
   FormBrow.Grid1.Cells[ 4,row]:=pmin+'-'+pmax;

 { Playing Trick }
   p1 := bidseg^[l+17] and 1;  {PLY}
   if p1<>0  then
   begin
     l1 := bidseg^[l+16] and $F;
     l2 := bidseg^[l+16] shr 4;
     pmin:=IntToStr(l1);
     if Length(pmin)=1  then  pmin:=' '+pmin;
     if  (l1=0) and (l2=15) then  pmin := '  ';
     if   l2=15             then  pmax := '  '
                            else  begin
                                    pmax:=IntToStr(l2);
                                    if Length(pmax)=1  then  pmax:=' '+pmax;
                                  end;
                                                      {PLYPLUS, PLYMINUS}
   if ((bidseg^[l+3] and $20)=0)  and ((bidseg^[l+3] and $10)=0)  then
       FormBrow.Grid1.Cells[ 5,row]:=pmin+'-'+pmax                      else
   if ((bidseg^[l+3] and $20)<>0) and ((bidseg^[l+3] and $10)=0)  then
       FormBrow.Grid1.Cells[ 5,row]:=pmin+'-'+pmax+'-'                  else
   if ((bidseg^[l+3] and $20)=0)  and ((bidseg^[l+3] and $10)<>0) then
       FormBrow.Grid1.Cells[ 5,row]:=pmin+'+'+pmax                      else
   if ((bidseg^[l+3] and $20)<>0) and ((bidseg^[l+3] and $10)<>0) then
       FormBrow.Grid1.Cells[ 5,row]:=pmin+'+'+pmax+'-';
   end else
   begin
     pmin := '  ';
     pmax := '  ';
     FormBrow.Grid1.Cells[ 5,row]:=pmin+'-'+pmax;
   end;

 { Control }
   l1 := bidseg^[l+4];
   p1 := (l1 and $f);
   p2 := (l1 div 16);
   pmin:=IntToStr(p1);
   if Length(pmin)=1  then  pmin:=' '+pmin;
   if  (p1=0) and (p2=15)  then  pmin := '  ';
   if   p2=15              then  pmax := '  '
                           else  begin
                                   pmax:=IntToStr(p2);
                                   if Length(pmax)=1  then  pmax:=' '+pmax;
                                 end;
   FormBrow.Grid1.Cells[ 6,row]:=pmin+'-'+pmax;

 { Suit Length and Strength }
   for j:=0 to 3 do
   begin
     p1 := bidseg^[l+2*j+8] and $1F;
     p2 :=(bidseg^[l+2*j+8] shr 5) + ((bidseg^[l+2*j+9] and 3) shl 3);
     if  p1<16   then  pmin:=IntToStr(p1)
                 else  begin
                         i1   := (p1 and 3);
                         i2   := (p1 and $c) shr 2;
                         pmin := SymBidmes2[SymbolNo,i1,i2];
                       end;
     if  (p1=0) and (p2=13)  then  pmin := ' ';
     if  p2<13   then  pmax:=IntToStr(p2)
                 else  if  p2=13   then  pmax := ' '
                                   else  begin
                                           i1 := (p2 and 3);
                                           i2 := (p2 and $c) shr 2;
                                           pmax := SymBidmes2[SymbolNo,i1,i2];
                                         end;

     p1:=bidseg^[l+2*j+9] shr 2;
     a1:='';
     for k:=1 to 32 do
     begin
       if QualityCode[k]=p1  then  a1:= SymSuitQuality[SymbolNo,k];
     end;

     FormBrow.Grid1.Cells[j+7,row]:=pmin+'-'+pmax+a1;
   end;

 { Forcing / Guarantee Stopper}

   p1 := (bidseg^[l+6] shr 3) and 3;
   a1 := bidmes4[p1];

   p1 := (bidseg^[l+6] shr 1) and 1;
   if  p1 = 1   then  a1:=a1+',GS';
   FormBrow.Grid1.Cells[11,row]:=a1;

 { Apply / Standard }
   p1 := (bidseg^[l+5] shr 4) and 1;
   if  p1 = 0   then  a1 := 'A,'
                else  a1 := 'S,';

   p1 := (bidseg^[l+6] shr 2) and 1;
   if p1=0  then  a1 := a1+'ST'
            else  a1 := a1+'NS';

   p1 := (bidseg^[l+3] shr 6);
   if p1=1  then  a1 := a1+',M';
   if p1=2  then  a1 := a1+',I';
   FormBrow.Grid1.Cells[12,row]:=a1;

 { Alert }
   alt := bidseg^[l+7];
   FormBrow.Grid1.Cells[13,row]:='';

   if alt<>0  then
   begin
     for j:= 0 to 3  do
     begin
       if  FormBrow.Outline1.Visible
         then  a1 := altmesNS[j,alt]
         else  a1 := altmesEW[j,alt];

       k:=25;
       while (k>0) and (a1[k]=' ')  do  k:=k-1;
       altmes[j]:=copy(a1,1,k);
     end;

     FormBrow.Grid1.Cells[13,row]:=altmes[0]+' '+altmes[1]+' '+altmes[2]+' '+altmes[3];
   end;

   i1 := (bidseg^[l+6] and 1);       {E0B}
   if i1=1 then goto CL1;
 end;
{ row:=rowmax; }
 goto EXIT;

 CL1:
 for j:=row+1 to rowmax do
 begin
   if FormBrow.Grid1.Cells[0,j]<>'' then
   begin
     for k:=0 to 13 do  FormBrow.Grid1.Cells[k,j]:='';
   end;
 end;

 EXIT:
{ if row<(FormBrow.Grid1.TopRow+4) then
    if row>=5 then  FormBrow.Grid1.TopRow:=row-4
              else  FormBrow.Grid1.TopRow:=1;
}
 FormBrow.Grid1.TopRow:=1;
end;

procedure BrowsNS;
var
 bidadr:    word;
 curbidtbl: integer;
begin
 FormBrow.Caption:=bidsysNS+' - '+TitleNS;
 if SelectedItemNS=0  then  FormBrow.SeqPanel.Caption:=''    else
 begin
   if SelectedItemNS=1 then
        FormBrow.SeqPanel.Caption:=Root else
   if EotNS[SelectedItemNS]=0  then
        FormBrow.SeqPanel.Caption:=
              copy(FormBrow.Outline1.Items[SelectedItemNS].FullPath,LenRoot+2,200)+'-?'
   else FormBrow.SeqPanel.Caption:=
              copy(FormBrow.Outline1.Items[SelectedItemNS].FullPath,LenRoot+2,200)+'-P -?';
   bidadr   :=AddressNS[SelectedItemNS];
   curbidtbl:=SegmentNS[SelectedItemNS];
   bidinformation(bidadr, segbidtblNS[curbidtbl]);
   FormBrow.Grid1TopLeftChanged(nil);
 end;
end;

procedure BrowsEW;
var
 bidadr:    word;
 curbidtbl: integer;
begin
 FormBrow.Caption:=bidsysEW+' - '+TitleEW;
 if SelectedItemEW=0  then  FormBrow.SeqPanel.Caption:=''    else
 begin
   if SelectedItemEW=1  then
        FormBrow.SeqPanel.Caption:=Root  else
   if EotEW[SelectedItemEW]=0  then
        FormBrow.SeqPanel.Caption:=
              copy(FormBrow.Outline2.Items[SelectedItemEW].FullPath,LenRoot+2,200)+'-?'
   else FormBrow.SeqPanel.Caption:=
              copy(FormBrow.Outline2.Items[SelectedItemEW].FullPath,LenRoot+2,200)+'-P -?';
   bidadr   :=AddressEW[SelectedItemEW];
   curbidtbl:=SegmentEW[SelectedItemEW];
   bidinformation(bidadr, segbidtblEW[curbidtbl]);
   FormBrow.Grid1TopLeftChanged(nil);
 end;
end;

procedure TFormBrow.Outline1Click(Sender: TObject);
begin
 SelectedItemNS:=Outline1.SelectedItem;
 BrowsNS;
end;

procedure TFormBrow.Outline2Click(Sender: TObject);
begin
 SelectedItemEW:=Outline2.SelectedItem;
 BrowsEW;
end;

procedure TFormBrow.CloseBtnClick(Sender: TObject);
begin
 Close;
end;

procedure TFormBrow.Grid1TopLeftChanged(Sender: TObject);
var
 top, i:    integer;
label
 EXIT;

begin
 top:=Grid1.TopRow;
 if Grid1.Cells[0,top]='  '  then
 begin
   for i:=1 to top-1 do
     if  Grid1.Cells[0,top-i]<>'  '  then
     begin
       Grid1.Cells[0,0]:=Grid1.Cells[0,top-i];
       goto EXIT;
     end;
 end else
 begin
   Grid1.Cells[0,0]:='';
 end;
 EXIT:
end;

procedure TFormBrow.AboutBtnClick(Sender: TObject);
begin
 if po <> nil then
   HtmlHelp(0,PChar(HTMLHelpFile+'::/mb0100.html'),HH_DISPLAY_TOPIC,0);
end;

procedure TFormBrow.FormShow(Sender: TObject);
begin
 Grid1.Font.Name :=FixedPitchFontName;
 Grid1.Font.Style:=FixedPitchFontStyle;
 Grid1.Font.Height:=FixedPitchFontHeight;

 if not AlreadyBrowseNS  then  CreateBiddingTree(0);
 AlreadyBrowseNS:=True;

 NsBtn.Down:=True;
 EwBtn.Down:=False;
 Outline2.Visible:=False;
 Outline1.Visible:=True;
 BrowsNS;
end;

procedure TFormBrow.NsBtnClick(Sender: TObject);
begin
 NsBtn.Down:=True;
 EwBtn.Down:=False;
 EwBtn.Update;
 NsBtn.Update;

 Outline2.Visible:=False;
 Outline1.Visible:=True;
 BrowsNS;
end;

procedure TFormBrow.EwBtnClick(Sender: TObject);
begin
 EwBtn.Down:=True;
 NsBtn.Down:=False;
 EwBtn.Update;
 NsBtn.Update;

 if not AlreadyBrowseEW  then  CreateBiddingTree(1);
 AlreadyBrowseEW:=True;

 Outline2.Visible:=True;
 Outline1.Visible:=False;
 BrowsEW;
end;

procedure TFormBrow.Grid1DrawCell(Sender: TObject; Col, Row: Longint;
  Rect: TRect; State: TGridDrawState);
begin
  with Grid1.Canvas do
  begin
    if gdSelected in State  then
    begin
      Brush.Color:=clWindow;
      Font.Color :=clTeal;
      TextRect(Rect, Rect.Left+2, Rect.Top+2, Grid1.Cells[Col,Row]);
    end;
  end;
end;

end.
