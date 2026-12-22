unit UnitAnim;

interface

uses
  Windows, Messages, SysUtils, Classes, Graphics, Controls,
  Printers, Forms, Dialogs, ExtCtrls, StdCtrls, Buttons,
  MbGlob, MbUtil, MBdisp, UnitHrec, ComCtrls, asmGlob, asmModul;

type
  TFormAnim = class(TForm)
    Panel1: TPanel;
    Shape1: TShape;
    Shape2: TShape;
    Label1: TLabel;
    Label51: TLabel;
    Label52: TLabel;
    Label2: TLabel;
    Label53: TLabel;
    Label3: TLabel;
    Label54: TLabel;
    Label4: TLabel;
    North1Lbl: TLabel;
    Shape3: TShape;
    West1Lbl: TLabel;
    Shape4: TShape;
    Label13: TLabel;
    Label14: TLabel;
    Label15: TLabel;
    Label16: TLabel;
    Label66: TLabel;
    Label65: TLabel;
    Label64: TLabel;
    Label63: TLabel;
    Shape5: TShape;
    East1Lbl: TLabel;
    Shape6: TShape;
    Label9: TLabel;
    Label10: TLabel;
    Label11: TLabel;
    Label12: TLabel;
    Label62: TLabel;
    Label61: TLabel;
    Label60: TLabel;
    Label59: TLabel;
    Shape7: TShape;
    South1Lbl: TLabel;
    Shape8: TShape;
    Label5: TLabel;
    Label6: TLabel;
    Label7: TLabel;
    Label8: TLabel;
    Label58: TLabel;
    Label57: TLabel;
    Label56: TLabel;
    Label55: TLabel;
    AuctionScrollBox: TScrollBox;
    Image209: TImage;
    Image210: TImage;
    Image211: TImage;
    Image212: TImage;
    Image213: TImage;
    Image214: TImage;
    Image215: TImage;
    Image216: TImage;
    Image217: TImage;
    Image218: TImage;
    Image219: TImage;
    Image220: TImage;
    Image221: TImage;
    Image222: TImage;
    Image223: TImage;
    Image224: TImage;
    Image225: TImage;
    Image226: TImage;
    Image227: TImage;
    Image228: TImage;
    Image229: TImage;
    Image230: TImage;
    Image231: TImage;
    Image232: TImage;
    Image233: TImage;
    Image234: TImage;
    Image235: TImage;
    Image236: TImage;
    Image237: TImage;
    Image238: TImage;
    Image239: TImage;
    Image240: TImage;
    Image241: TImage;
    Image242: TImage;
    Image243: TImage;
    Image244: TImage;
    Image245: TImage;
    Image246: TImage;
    Image247: TImage;
    Image248: TImage;
    Image249: TImage;
    Image250: TImage;
    Image251: TImage;
    Image252: TImage;
    Image253: TImage;
    Image254: TImage;
    Image255: TImage;
    Image256: TImage;
    Image257: TImage;
    Image258: TImage;
    Image259: TImage;
    Image260: TImage;
    Image261: TImage;
    Image262: TImage;
    Image263: TImage;
    Image264: TImage;
    Image265: TImage;
    Image266: TImage;
    Image267: TImage;
    Image268: TImage;
    Shape9: TShape;
    PrintDialog1: TPrintDialog;
    FileButton: TBitBtn;
    PrintButton: TBitBtn;
    CloseButton: TBitBtn;
    TitleLabel: TLabel;
    LabelHrec: TLabel;
    Memo1: TMemo;
    ListButton: TBitBtn;
    Shape10: TShape;
    North2Lbl: TLabel;
    South2Lbl: TLabel;
    West2Lbl: TLabel;
    East2Lbl: TLabel;
    VulLbl: TLabel;
    Shape11: TShape;
    BoradNoLbl: TLabel;
    DealerLbl: TLabel;
    ContractLbl: TLabel;
    DeclarerLbl: TLabel;
    Shape12: TShape;
    MakeDownLbl: TLabel;
    ScoreLbl: TLabel;
    ContractImage1: TImage;
    ContractImage2: TImage;
    Card1NLbl: TLabel;
    Card1ELbl: TLabel;
    Card1SLbl: TLabel;
    Card1WLbl: TLabel;
    Card2NLbl: TLabel;
    Card2ELbl: TLabel;
    Card2SLbl: TLabel;
    Card2WLbl: TLabel;
    NextCardButton: TBitBtn;
    AutomateButton: TBitBtn;
    StopButton: TBitBtn;
    PrevCardButton: TBitBtn;
    StartPosButton: TBitBtn;
    Label17: TLabel;
    Label18: TLabel;
    Label19: TLabel;
    Shape13: TShape;
    TrickNsLabel: TLabel;
    TrickEwLabel: TLabel;
    WonNShape: TShape;
    WonWShape: TShape;
    WonEShape: TShape;
    WonSShape: TShape;
    ClaimLbl: TLabel;
    TrackBar1: TTrackBar;
    Label20: TLabel;
    Label21: TLabel;
    TableABtn: TSpeedButton;
    TableBBtn: TSpeedButton;
    TableLbl: TLabel;
    procedure FormResize(Sender: TObject);
    procedure FormShow(Sender: TObject);
    procedure FileButtonClick(Sender: TObject);
    procedure PrintButtonClick(Sender: TObject);
    procedure CloseButtonClick(Sender: TObject);
    procedure ListButtonClick(Sender: TObject);
    procedure FormCreate(Sender: TObject);
    procedure StartPosButtonClick(Sender: TObject);
    procedure PrevCardButtonClick(Sender: TObject);
    procedure StopButtonClick(Sender: TObject);
    procedure NextCardButtonClick(Sender: TObject);
    procedure AutomateButtonClick(Sender: TObject);
    procedure FormClose(Sender: TObject; var Action: TCloseAction);
    procedure TrackBar1Change(Sender: TObject);
    procedure TableABtnClick(Sender: TObject);
    procedure TableBBtnClick(Sender: TObject);
  private
    { Private declarations }
  public
    { Public declarations }
  end;

var
  FormAnim:      TFormAnim;
  BidSeqPtrW:    array[0..14,0..3] of ^TImage;   {0..14: 14th are overflow buffer}
  HandPtrW:      array[0..3,0..3] of ^TLabel;
  SideMarkPtr:   array[0..3] of ^TLabel;
  Pcard1Ptr:     array[0..3] of ^TLabel;
  Pcard2Ptr:     array[0..3] of ^TLabel;
  WinMarkPtr:    array[0..3] of ^TShape;

  bidw:          array[0..14,0..3] of string; {0..14: 14th are overflow buffer}
  playw:         array[0..12,0..4] of string;
  hando:         HandType;  { Full hand:  hando[side,suit] }
  hands:         HandType;  { Shown hand: hands[side,suit] }
  SymbolNoW:     integer;
  ctrk, cturn,              { cside: current play side no. }
  cside:         integer;   { ctrk:  current trick 0-12 }
                            { cturn: current turn  0-3  }
  AnimSpeed,
  trkwonNS,
  trkwonEW,
  declsw:        integer;
  AutomaticPlay: Boolean;

  Smark:         array[0..3] of string =
                         ( #$2663, #$2666, #$2665, #$2660 );  {C, D, H, S mark}

implementation

{$R *.DFM}

procedure TFormAnim.FormResize(Sender: TObject);
var
 margin:  integer;
begin
 ClientWidth:=611;
 if ClientHeight<410  then  ClientHeight:=410;
 margin:=Memo1.Left;

 if (teammatch=1) and (reviewmode3=0) then
 begin
   Memo1.Height:=ClientHeight-Memo1.Top-margin-LabelHrec.Height-3;
   LabelHrec.Top   :=ClientHeight-LabelHrec.Height-margin;
 end else
 begin
   Memo1.Height :=ClientHeight-Memo1.Top-margin;
 end;
end;

procedure TFormAnim.FormCreate(Sender: TObject);
var
  i, j:    integer;
begin

  HandPtrW[2,3]:=@Label1;
  HandPtrW[2,2]:=@Label2;
  HandPtrW[2,1]:=@Label3;
  HandPtrW[2,0]:=@Label4;
  HandPtrW[0,3]:=@Label5;
  HandPtrW[0,2]:=@Label6;
  HandPtrW[0,1]:=@Label7;
  HandPtrW[0,0]:=@Label8;
  HandPtrW[3,3]:=@Label9;
  HandPtrW[3,2]:=@Label10;
  HandPtrW[3,1]:=@Label11;
  HandPtrW[3,0]:=@Label12;
  HandPtrW[1,3]:=@Label13;
  HandPtrW[1,2]:=@Label14;
  HandPtrW[1,1]:=@Label15;
  HandPtrW[1,0]:=@Label16;

  Pcard1Ptr[2]:=@Card1NLbl;
  Pcard1Ptr[0]:=@Card1SLbl;
  Pcard1Ptr[3]:=@Card1ELbl;
  Pcard1Ptr[1]:=@Card1WLbl;
  Pcard2Ptr[2]:=@Card2NLbl;
  Pcard2Ptr[0]:=@Card2SLbl;
  Pcard2Ptr[3]:=@Card2ELbl;
  Pcard2Ptr[1]:=@Card2WLbl;

  SideMarkPtr[2]:=@North1Lbl;
  SideMarkPtr[0]:=@South1Lbl;
  SideMarkPtr[3]:=@East1Lbl;
  SideMarkPtr[1]:=@West1Lbl;

  WinMarkPtr[2]:=@WonNShape;
  WinMarkPtr[0]:=@WonSShape;
  WinMarkPtr[3]:=@WonEShape;
  WinMarkPtr[1]:=@WonWShape;

  BidSeqPtrW[0,0]:=@Image209;
  BidSeqPtrW[0,1]:=@Image210;
  BidSeqPtrW[0,2]:=@Image211;
  BidSeqPtrW[0,3]:=@Image212;
  BidSeqPtrW[1,0]:=@Image213;
  BidSeqPtrW[1,1]:=@Image214;
  BidSeqPtrW[1,2]:=@Image215;
  BidSeqPtrW[1,3]:=@Image216;
  BidSeqPtrW[2,0]:=@Image217;
  BidSeqPtrW[2,1]:=@Image218;
  BidSeqPtrW[2,2]:=@Image219;
  BidSeqPtrW[2,3]:=@Image220;
  BidSeqPtrW[3,0]:=@Image221;
  BidSeqPtrW[3,1]:=@Image222;
  BidSeqPtrW[3,2]:=@Image223;
  BidSeqPtrW[3,3]:=@Image224;
  BidSeqPtrW[4,0]:=@Image225;
  BidSeqPtrW[4,1]:=@Image226;
  BidSeqPtrW[4,2]:=@Image227;
  BidSeqPtrW[4,3]:=@Image228;
  BidSeqPtrW[5,0]:=@Image229;
  BidSeqPtrW[5,1]:=@Image230;
  BidSeqPtrW[5,2]:=@Image231;
  BidSeqPtrW[5,3]:=@Image232;
  BidSeqPtrW[6,0]:=@Image233;
  BidSeqPtrW[6,1]:=@Image234;
  BidSeqPtrW[6,2]:=@Image235;
  BidSeqPtrW[6,3]:=@Image236;
  BidSeqPtrW[7,0]:=@Image237;
  BidSeqPtrW[7,1]:=@Image238;
  BidSeqPtrW[7,2]:=@Image239;
  BidSeqPtrW[7,3]:=@Image240;
  BidSeqPtrW[8,0]:=@Image241;
  BidSeqPtrW[8,1]:=@Image242;
  BidSeqPtrW[8,2]:=@Image243;
  BidSeqPtrW[8,3]:=@Image244;
  BidSeqPtrW[9,0]:=@Image245;
  BidSeqPtrW[9,1]:=@Image246;
  BidSeqPtrW[9,2]:=@Image247;
  BidSeqPtrW[9,3]:=@Image248;
  BidSeqPtrW[10,0]:=@Image249;
  BidSeqPtrW[10,1]:=@Image250;
  BidSeqPtrW[10,2]:=@Image251;
  BidSeqPtrW[10,3]:=@Image252;
  BidSeqPtrW[11,0]:=@Image253;
  BidSeqPtrW[11,1]:=@Image254;
  BidSeqPtrW[11,2]:=@Image255;
  BidSeqPtrW[11,3]:=@Image256;
  BidSeqPtrW[12,0]:=@Image257;
  BidSeqPtrW[12,1]:=@Image258;
  BidSeqPtrW[12,2]:=@Image259;
  BidSeqPtrW[12,3]:=@Image260;
  BidSeqPtrW[13,0]:=@Image261;
  BidSeqPtrW[13,1]:=@Image262;
  BidSeqPtrW[13,2]:=@Image263;
  BidSeqPtrW[13,3]:=@Image264;
  BidSeqPtrW[14,0]:=@Image265;
  BidSeqPtrW[14,1]:=@Image266;
  BidSeqPtrW[14,2]:=@Image267;
  BidSeqPtrW[14,3]:=@Image268;

  if ScreenSize<=1 then  ContractImage1.Left:=ContractImage1.Left+3;
  for i:=0 to 14  do
  for j:=0 to 3  do
    begin
      BidSeqPtrW[i,j]^.Top:=23*i+6;
      BidSeqPtrW[i,j]^.Left:=38*j+4;
    end;

  North2Lbl.Caption:=SymSidechr[SymbolNo,0];
  South2Lbl.Caption:=SymSidechr[SymbolNo,1];
  East2Lbl.Caption :=SymSidechr[SymbolNo,2];
  West2Lbl.Caption :=SymSidechr[SymbolNo,3];

  Label18.Caption:=SymNS[SymbolNo,1]+'-'+SymNS[SymbolNo,2];
  Label19.Caption:=SymEW[SymbolNo,1]+'-'+SymEW[SymbolNo,2];

  AnimSpeed:=0;

  if TableTopColor=0  then  {Windows color}
  begin
    if ColorToRGB(clBtnHighlight)<>ColorToRGB(clWhite) then
    begin
      Panel1.Color:=clBtnHighlight;
    end; {else clSilver: designed color}
  end else
  if TableTopColor=1  then
  begin
    Panel1.Color:=clGreen;
  end else
  if TableTopColor=2  then
  begin
    Panel1.Color:=clOlive;
  end else
  if TableTopColor=3  then
  begin
    Panel1.Color:=clTeal;
  end else
  if TableTopColor=4  then
  begin
    Panel1.Color:=TableTopUserColor;
  end;


  if MonotoneColor=1 then
  begin
    for i:=0 to 3 do
      for j:=0 to 3 do
      begin
        HandPtrW[i,j]^.Font.Color:=clGray;
      end;

    for i:=0 to 3 do
    begin
      Pcard1Ptr[i]^.Font.Color:=clGray;
      Pcard2Ptr[i]^.Font.Color:=clGray;
      Pcard1Ptr[i]^.Color:=clWhite;
      Pcard2Ptr[i]^.Color:=clWhite;
    end;

    TitleLabel.Font.Color:=clGray;
    AuctionScrollBox.Color:=clSilver;
    Label51.Font.Color:=clGray;
    Label52.Font.Color:=clGray;
    Label53.Font.Color:=clGray;
    Label54.Font.Color:=clGray;
    Label55.Font.Color:=clGray;
    Label56.Font.Color:=clGray;
    Label57.Font.Color:=clGray;
    Label58.Font.Color:=clGray;
    Label59.Font.Color:=clGray;
    Label60.Font.Color:=clGray;
    Label61.Font.Color:=clGray;
    Label62.Font.Color:=clGray;
    Label63.Font.Color:=clGray;
    Label64.Font.Color:=clGray;
    Label65.Font.Color:=clGray;
    Label66.Font.Color:=clGray;

    North1Lbl.Font.Color:=clGray;
    South1Lbl.Font.Color:=clGray;
    East1Lbl.Font.Color :=clGray;
    West1Lbl.Font.Color :=clGray;
    North1Lbl.Color:=clSilver;
    South1Lbl.Color:=clSilver;
    East1Lbl.Color :=clSilver;
    West1Lbl.Color :=clSilver;
    Shape1.Brush.Color:=clSilver;
    Shape3.Brush.Color:=clSilver;
    Shape5.Brush.Color:=clSilver;
    Shape7.Brush.Color:=clSilver;
    Shape9.Brush.Color:=clWhite;

    North2Lbl.Font.Color:=clGray;
    South2Lbl.Font.Color:=clGray;
    East2Lbl.Font.Color :=clGray;
    West2Lbl.Font.Color :=clGray;
    North2Lbl.Color:=clSilver;
    South2Lbl.Color:=clSilver;
    East2Lbl.Color :=clSilver;
    West2Lbl.Color :=clSilver;
    Shape10.Brush.Color:=clSilver;
  end;
end;

procedure LoadRECresults(var ErrFound: boolean); forward;
procedure LoadPBNresults(ResultType: integer; var ErrFound: boolean); forward;
procedure InitHand; forward;

procedure TFormAnim.FormShow(Sender: TObject);
var
 ErrFound:       boolean;

label
 EXIT;

begin
 Panel1.Visible:=True;
 Memo1.Font.Name  :=FixedPitchFontName;
 Memo1.Font.Style :=[];
 Memo1.Font.Height:=FixedPitchFontHeight-2;
 Memo1.Lines.Clear;

 if (PBNmode=0) and (teammatch=1) and (reviewmode3=0) then  { 2-team match }
 begin
   LabelHrec.Font.Name  :=StandardFontName;
   LabelHrec.Font.Style :=[];
   LabelHrec.Font.Height:=StandardFontHeight-3;
   LabelHrec.Caption    :=z110+bidpath+'closed.rec';
   LabelHrec.Visible:=True;
 end else                                   { Play hand record / Load PBN files }
 begin
   LabelHrec.Visible:=False;
 end;

 if PBNmode=0  then
 begin
   TableLbl.Visible:=False;
   TableABtn.Visible:=False;
   TableBBtn.Visible:=False;
   LoadRECresults(ErrFound);
 end else
 if PBNmode=2  then
 begin
   ListButton.Visible:=False;
   PrintButton.Visible:=False;
   FileButton.Visible:=False;

   TableLbl.Visible:=False;
   TableABtn.Visible:=False;
   TableBBtn.Visible:=False;
   LoadPBNresults(1, ErrFound);
 end else
 if PBNmode=3  then
 begin
   ListButton.Visible:=False;
   PrintButton.Visible:=False;
   FileButton.Visible:=False;

   TableLbl.Visible:=True;
   TableABtn.Visible:=True;
   TableBBtn.Visible:=True;
   TableABtn.Down:=True;
   TableBBtn.Down:=False;
   LoadPBNresults(1, ErrFound);
 end;

 ShowAnimError:=ErrFound;

 if ErrFound  then
 begin
   StrPCopy(Mes,v8);
   Application.MessageBox(Mes,zError,MB_OK+MB_ICONSTOP);
   Panel1.Visible:=False;
   goto EXIT;
 end;

 InitHand;
 FormResize(Sender);

 EXIT:
end;

procedure TFormAnim.TableABtnClick(Sender: TObject);
var
 ErrFound:       boolean;
label
 EXIT;
begin
 TableABtn.Down:=True;
 TableBBtn.Down:=False;
 LoadPBNresults(1, ErrFound);

 if ErrFound  then
 begin
   StrPCopy(Mes,v8);
   Application.MessageBox(Mes,zError,MB_OK+MB_ICONSTOP);
   Close;
   goto EXIT;
 end;

 InitHand;
 FormResize(Sender);

 EXIT:
end;

procedure TFormAnim.TableBBtnClick(Sender: TObject);
var
 ErrFound:       boolean;
label
 EXIT;
begin
 TableABtn.Down:=False;
 TableBBtn.Down:=True;
 LoadPBNresults(2, ErrFound);

 if ErrFound  then
 begin
   StrPCopy(Mes,v8);
   Application.MessageBox(Mes,zError,MB_OK+MB_ICONSTOP);
   Close;
   goto EXIT;
 end;

 InitHand;
 FormResize(Sender);

 EXIT:
end;

{ LoadRECresults:   Load bid and play from .Rec file. =================

  ErrFound:    True =Can not load the result
               False=Successfully loaded
}
procedure LoadRECresults(var ErrFound: boolean);
var
 a:                char255;
 contractST:       char4;
 i, j, k, ii, jj,
 nLine, err:       integer;

label
 HCNV2, HCNV5, HCNV6, HCNV7, HCNV8, BIDA, EXIT1, EXIT;

begin {LoadRECresults}

 ErrFound:=True;
 SymbolNoW:=0;

{** Move the file position to top of the hand record **}

 if reviewmode3=0  then  {2-Team Match}
 begin
   a:=IntToStr(ViewDealNo);
   {$I-}
   AssignFile(tfile,bidpath+'autorslt.b'+a);
   Reset(tfile);
   {$I+}
   err:=ioresult;

   if err<>0     then  goto EXIT1;
   readln(tfile,a);
   if eof(tfile) then  goto EXIT;
   readln(tfile,a);
   if eof(tfile) then  goto EXIT;
   readln(tfile,a);
 end else                 {Play Hand Record}
 begin
   AssignFile(tfile,handfile);
   Reset(tfile);
   i:=0;

   while (i<>ViewDealNo) and (not eof(tfile)) do
   begin
     readln(tfile,a);
     tabcon(a);
     if (copy(a,1,13)='<Hand Record>') or
        (copy(a,1,25)='<Enregistrement de donne>')  then  i:=i+1;
   end;
 end;

{** SymbolNo **}

 HCNV2:
 if eof(tfile) then  goto EXIT;
 readln(tfile, a);
 tabcon(a);
 if (copy(a,72,7)='Symbol:')  then Val(copy(a,80,1),SymbolNoW,err);
 if (copy(a,1,10)<>' Board No.') and (copy(a,1,10)<>' Etui  n∞ ')
    then  goto HCNV2;              { ' Etui  n∞ ': French version }

{** Board No., Contract, Made/Down **}

 FormAnim.BoradNoLbl.Caption:=copy(a,2,11);
 FormAnim.ContractLbl.Caption:=copy(a,44,8);
 FormAnim.MakeDownLbl.Caption:=copy(a,63,9);

 a:=copy(a+'    ',54,5);

 if (a='P.O. ') or (a='P    ') or (a=SymPass[SymbolNoW])  then
 begin
   FormAnim.ContractImage1.Visible:=False;
   FormAnim.ContractImage2.Visible:=False;
   FormAnim.ContractLbl.Caption:=FormAnim.ContractLbl.Caption+' '+SymPass[SymbolNoW];
   goto HCNV5;
 end else
 begin
   for i:=0 to 4 do
     if  copy(SymSuit[SymbolNoW,i],2,1)=' '  then
     begin
       if copy(a,2,1)=copy(SymSuit[SymbolNoW,i],1,1)  then
          contractST:=copy(a,1,1)+copy(SymSuit[0,i],1,1)+copy(a,3,2);
     end else
     begin
       if copy(a,2,2)=SymSuit[SymbolNoW,i]  then
          contractST:=copy(a,1,1)+copy(SymSuit[0,i],1,1)+copy(a,4,2);
     end;
 end;

 FormAnim.ContractImage1.Visible:=False; {Need this setting before GetBitmap}
 FormAnim.ContractImage2.Visible:=False;
 for i:=0 to 4  do
   for j:=1 to 7  do
     if  copy(contractST,1,2)=copy(BidChar[i,j],1,2)  then
     begin
       BidImageListPtr^.GetBitmap(5*(j-1)+i,FormAnim.ContractImage1.Picture.Bitmap);
     end;
 FormAnim.ContractImage1.Visible:=True;

 if copy(contractST,3,2)=copy(XChar,1,2) then
 begin
   BidImageListPtr^.GetBitmap(36,FormAnim.ContractImage2.Picture.Bitmap);
   FormAnim.ContractImage2.Visible:=True;
 end else
 if copy(contractST,3,2)=copy(XXChar,1,2) then
 begin
   BidImageListPtr^.GetBitmap(37,FormAnim.ContractImage2.Picture.Bitmap);
   FormAnim.ContractImage2.Visible:=True;
 end else
 begin
   FormAnim.ContractImage2.Visible:=False;
 end;

{** Dealer, Declarer, Score **}
 HCNV5:
 if eof(tfile) then  goto EXIT;
 readln(tfile, a);
 tabcon(a);
 FormAnim.DealerLbl.Caption:=copy(a,2,13);
 FormAnim.DeclarerLbl.Caption:=copy(a,44,15);
 FormAnim.ScoreLbl.Caption:=copy(a,63,9);

 declsw:=-1;  {Pass out case}
 for i:=0 to 3 do
   if SymSidechr[SymbolNoW,i]=copy(a,54,5)  then  declsw:=i;

{** Vulnerability **}

 if eof(tfile) then  goto EXIT;
 readln(tfile, a);
 tabcon(a);
 FormAnim.VulLbl.Caption:=copy(a,2,15);

{** hand, bid, play **}

 for k:=1 to 14  do
 begin
   if eof(tfile) then  goto EXIT;
   readln(tfile, a);
   tabcon(a);

   if (k=1) or (k=2) or (k=3) or (k=4)  then
   begin
     hando[0,4-k]:=ShortString(copy(a,19,14));     {North}
   end;

   if (k=6) or (k=7) or (k=8) or (k=9)  then
   begin
     hando[3,9-k]:=ShortString(copy(a, 8,14));      {West}
     hando[2,9-k]:=ShortString(copy(a,30,14));      {East}
   end;

   if (k=11) or (k=12) or (k=13) or (k=14)  then
   begin
     hando[1,14-k]:=ShortString(copy(a,19,14));      {West}
   end;

   if k>1  then
   begin
     bidw[k-2,0]:=copy(a,44,3);
     bidw[k-2,1]:=copy(a,48,3);
     bidw[k-2,2]:=copy(a,52,3);
     bidw[k-2,3]:=copy(a,56,3);

     playw[k-2,1]:=copy(a,63,3);  {S}
     playw[k-2,3]:=copy(a,67,3);  {W}
     playw[k-2,0]:=copy(a,71,3);  {N}
     playw[k-2,2]:=copy(a,75,3);  {E}
     playw[k-2,4]:=copy(a,80,1);  {Win}
   end;
 end;

 for k:=13 to 14  do                     {When k=16, length(a)<=57}
 begin
   if eof(tfile) then  goto HCNV6;
   readln(tfile, a);
   tabcon(a);
   if length(a)<=57  then  goto HCNV6;   {NULL line must be needed as separater}

   bidw[k,0]:=copy(a,44,3);
   bidw[k,1]:=copy(a,48,3);
   bidw[k,2]:=copy(a,52,3);
   bidw[k,3]:=copy(a,56,3);
 end;
 goto HCNV7;

 HCNV6:
 for i:=k to 14 do
 begin
   bidw[i,0]:='   ';
   bidw[i,1]:='   ';
   bidw[i,2]:='   ';
   bidw[i,3]:='   ';
 end;

{** Comments **}

 HCNV7:
 while not (eof(tfile) or (copy(a,1,13)='<Hand Record>') or
                          (copy(a,1,25)='<Enregistrement de donne>')) do
 begin
   readln(tfile,a);
   tabcon(a);
   if  copy(a,1,1)='*'  then
   begin
     a:=copy(a,2,Length(a)-1);
     FormAnim.Memo1.Lines.Add(a);
   end;
 end;

{***** Show bid sequence *****}

 for i:=0 to 14 do
 begin
   for j:=0 to 3 do
   begin
     for k:=0 to 4 do
       if copy(bidw[i,j],2,2)=SymSuit[SymbolNoW,k]  then
       begin
         bidw[i,j]:=copy(bidw[i,j],1,1)+SymSuit[0,k];
         goto HCNV8;
       end;
     HCNV8:
   end;
 end;

 for j:=0 to 3 do
   for i:=0 to 14 do
   begin
     if bidw[i,j]='   '  then
     begin
       BidSeqPtrW[i,j]^.Visible:=False;
     end else
     begin
       BidSeqPtrW[i,j]^.Visible:=False;   {Need this setting before GetBitmap}

       if bidw[i,j]=PassChar  then
       begin
         BidImageListPtr^.GetBitmap(35,BidSeqPtrW[i,j]^.Picture.Bitmap);
       end else
       if bidw[i,j]=XChar  then
       begin
         BidImageListPtr^.GetBitmap(36,BidSeqPtrW[i,j]^.Picture.Bitmap);
       end else
       if bidw[i,j]=XXChar  then
       begin
         BidImageListPtr^.GetBitmap(37,BidSeqPtrW[i,j]^.Picture.Bitmap);
       end else
       begin
         for jj:=1 to 7  do
           for ii:=0 to 4  do
           begin
             if  bidw[i,j]=BidChar[ii,jj]  then
             begin
               BidImageListPtr^.GetBitmap(5*(jj-1)+ii,
                                          BidSeqPtrW[i,j]^.Picture.Bitmap);
               goto BIDA;
             end;
           end;
       end;
       BIDA:
       BidSeqPtrW[i,j]^.Visible:=True;
     end;
   end;

{***** Show or hide control button *****}

 for i:=0 to 3  do
   for j:=0 to 3  do
   begin
     k:=pos(' ',String(hando[i,j]));
     if k<>0  then  hando[i,j]:=copy(hando[i,j],1,k-1);
   end;

 if declsw=-1  then
 begin
   FormAnim.StartPosButton.Enabled:=False;
   FormAnim.PrevCardButton.Enabled:=False;
   FormAnim.StopButton.Enabled    :=False;
   FormAnim.NextCardButton.Enabled:=False;
   FormAnim.AutomateButton.Enabled:=False;
 end else
 begin
   FormAnim.StartPosButton.Enabled:=True;
   FormAnim.PrevCardButton.Enabled:=True;
   FormAnim.StopButton.Enabled    :=True;
   FormAnim.NextCardButton.Enabled:=True;
   FormAnim.AutomateButton.Enabled:=True;
 end;

 ErrFound:=False;

 EXIT:
 CloseFile(tfile);

 EXIT1:
end; {LoadRECresults}

{ LoadPBNresults:   Load bid and play from PBN file. ==================

  ResultType:  1=Load 1st result
               2=Load 2nd result
  ErrFound:    True =Can not load the result
               False=Successfully loaded
}
procedure LoadPBNresults(ResultType: integer; var ErrFound: boolean);
var
 i,j,k,ii, jj, kk, err,
 vulw, dealerw,
 row, column,
 PassCount,
 PreviousBoardNo, 
 FoundFirstResult,
 LeadSide, NextLeadSide,
 HighestSuit, HighestRank,
 TrumpSuit:                integer;

 a,b :                     char255;
 c:                        string;
 contractw:                char5;

 ConvSide,
 Rank, Suit:               array[0..3] of integer;

label
 NEXT, PBN2, PBN3, PBN4, PBN5, PBN7, PBN8, PBN9, PBN10, PBN11, PBN12,
 SETTING1, BIDA, EXIT;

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

procedure GetStringWord(a: char255; pos: integer; var b: char255);
{ a:   input string
  pos: position of th word to extract (BLANK is delimiter)
  b:   pos-th word. Null string is returned if there is no pos-th word
}
var
 i, StartWord:  integer;
 TraceWord:     boolean;
label
 LOOP;
begin
 b:='';
 StartWord:=0;
 TraceWord:=False;
 for i:=1 to Length(a) do
 begin
  if (not TraceWord) and (copy(a,i,1)<>' ')  then
  begin
    StartWord:=StartWord+1;
    TraceWord:=True;
  end else
  if (not TraceWord) and (copy(a,i,1)=' ')  then
  begin
    goto LOOP;
  end else
  if (TraceWord) and (copy(a,i,1)=' ')  then
  begin
    TraceWord:=False;
    goto LOOP;
  end;

  if StartWord=pos  then  b:=b+copy(a,i,1);
  LOOP:
 end;
end; {GetStringWord}

begin  {LoadPBNresults}
                                        {*** Get hand info ***}
 ErrFound:=True;

 for i:=0 to 3 do
   for  j:=0 to 3 do
     hando[i,j]:='              ';

 T10SW_ := 1;
 gethand ( ViewDealNo, vulw, dealerw, hando );
 T10SW_ := t10sw;

 for  i := 0 to 3 do
   for  j := 0 to 3 do
     for  k := 1 to 14 do
     begin
       for  kk := 0 to 4 do
         if hando[i,j,k] = SymCard[0,kk]  then
         begin
           hando[i,j,k] := SymCard[SymbolNo,kk,1];
           goto NEXT;
         end;
       NEXT:
     end;

 AssignFile(tfile,handfile);
 Reset(tfile);

 if ((ResultType=1) and (sbyold[ViewDealNo]=5)) or
    ((ResultType=2) and (sbyoldc[ViewDealNo]=5))  then
 begin                                  {*** Pass Out ***}
   ErrFound:=False;
   declsw:=-1;

   for i:=0 to 14 do
   begin
     bidw[i,0]:='   ';
     bidw[i,1]:='   ';
     bidw[i,2]:='   ';
     bidw[i,3]:='   ';
   end;
   if dealerw=0  then
      begin  bidw[0,2]:='P  '; bidw[0,3]:='P  '; bidw[1,0]:='P  '; bidw[1,1]:='P  '; end else
   if dealerw=1  then
      begin  bidw[0,0]:='P  '; bidw[0,1]:='P  '; bidw[0,2]:='P  '; bidw[0,3]:='P  '; end else
   if dealerw=2  then
      begin  bidw[0,3]:='P  '; bidw[1,0]:='P  '; bidw[1,1]:='P  '; bidw[1,2]:='P  '; end else
   if dealerw=3  then
      begin  bidw[0,1]:='P  '; bidw[0,2]:='P  '; bidw[0,3]:='P  '; bidw[1,0]:='P  '; end;

   goto SETTING1;
 end;

 PreviousBoardNo:=0;
 FoundFirstResult:=0;

 PBN2:                                  {*** Search Board Tag ***}
 if  eof(tfile)    then  goto EXIT;
 readln(tfile, a);
 if copy(a,1, 7)<>'[Board '      then  goto PBN2;

 GetStringToken(a, b);
 if b='?'  then  i:=PreviousBoardNo+1 else
 if b='#'  then  i:=PreviousBoardNo
           else  val(b, i, err);
 PreviousBoardNo:=i;
 if BoardNo[ViewDealNo]<>i  then goto PBN2;
 if ResultType=1  then  goto PBN3;
 if FoundFirstResult=0  then
 begin
   FoundFirstResult:=1;
   goto PBN2;
 end;

 PBN3:                                  {*** Search Auction Tag ***}
 if  eof(tfile)    then  goto EXIT;
 readln(tfile, a);
 if copy(a,1, 8)<>'[Auction'      then  goto PBN3;

 for i:=0 to 14 do
 begin
   bidw[i,0]:='   ';
   bidw[i,1]:='   ';
   bidw[i,2]:='   ';
   bidw[i,3]:='   ';
 end;
 PassCount:=-1;
 row:=0;
 if dealerw=0  then  column:=2  else
 if dealerw=1  then  column:=0  else
 if dealerw=2  then  column:=3  else
 if dealerw=3  then  column:=1;

 PBN4:                                  {*** Load Auction ***}
 if  eof(tfile)    then  goto EXIT;
 readln(tfile, a);
 if  copy(a,1,1)='['  then  goto EXIT;
 i:=1;

 PBN5:
 GetStringWord(a,i,b);
 if b=''  then  goto PBN4;
 c:=UpperCase(b);
 if c='PASS'  then
 begin
   bidw[row,column]:='P  ';
   PassCount:=PassCount+1;
   if PassCount=3  then  goto PBN7;
   if column=3  then  begin  column:=0; row:=row+1;  end
                else  column:=column+1;
 end else
 if c='AP'  then
 begin
   for k:=PassCount+1 to 3 do
   begin
     bidw[row,column]:='P  ';
     if column=3  then  begin  column:=0; row:=row+1;  end
                  else  column:=column+1;
   end;
   goto PBN7;
 end else
 if (c='X') or (c='XX') or
    ( ((c[1]='1') or (c[1]='2') or (c[1]='3') or (c[1]='4') or
                    (c[1]='5') or (c[1]='6') or (c[1]='7')) and
      ((Copy(c,2,1)='C') or (Copy(c,2,1)='D') or (Copy(c,2,1)='H') or
                    (Copy(c,2,1)='S') or (Copy(c,2,1)='N')) )  then
 begin
   bidw[row,column]:=copy(c+' ',1,2)+' ';
   PassCount:=0;
   if column=3  then  begin  column:=0; row:=row+1;  end
                else  column:=column+1;
 end;
 i:=i+1;
 goto PBN5;


 PBN7:                                  {*** Search Play Tag ***}
 if  eof(tfile)    then  goto EXIT;
 readln(tfile, a);
 if copy(a,1, 5)<>'[Play'      then  goto PBN7;

 for i:=0 to 12 do
 begin
   playw[i,0]:=' - '; {S}
   playw[i,1]:=' - '; {W}
   playw[i,2]:=' - '; {N}
   playw[i,3]:=' - '; {E}
   playw[i,4]:=' ';   {Win}
 end;

 if ResultType=1 then  i:=sbyold[ViewDealNo]
                 else  i:=sbyoldc[ViewDealNo];
 if i=0  then LeadSide:=2  else
 if i=1  then LeadSide:=3  else
 if i=2  then LeadSide:=1  else
  { i=3 }     LeadSide:=0;

 declsw:=i;

 if ResultType=1 then  c:=scntold[ViewDealNo]
                 else  c:=scntoldc[ViewDealNo];
 TrumpSuit:=4;
 for i:=0 to 3 do
   if  c[2]=SuitChr_OH[i]  then  TrumpSuit:=i;

                {ConvSide[k]: side no. of k-th play in PBN file }
 if LeadSide=0  then begin
    ConvSide[0]:=0; ConvSide[1]:=2; ConvSide[2]:=1; ConvSide[3]:=3 end else
 if LeadSide=1  then begin
    ConvSide[0]:=1; ConvSide[1]:=3; ConvSide[2]:=0; ConvSide[3]:=2 end else
 if LeadSide=2  then begin
    ConvSide[0]:=2; ConvSide[1]:=1; ConvSide[2]:=3; ConvSide[3]:=0 end else
 if LeadSide=3  then begin
    ConvSide[0]:=3; ConvSide[1]:=0; ConvSide[2]:=2; ConvSide[3]:=1 end;

                                        {*** Load Play ***}
 for i:=0 to 12 do
 begin
   PBN8:
   if  eof(tfile)    then
   begin
     playw[i,1]:='C l';
     playw[i,3]:='a i';
     playw[i,0]:='m  ';
     ErrFound:=False;
     goto SETTING1;
   end;

   readln(tfile, a);
   if (copy(a,1,1)='*') or (copy(a,1,1)='[') then
   begin
     playw[i,1]:='C l';
     playw[i,3]:='a i';
     playw[i,0]:='m  ';
     ErrFound:=False;
     goto SETTING1;
   end;
   j:=1;  {j: word count}
   k:=0;  {k: play card order in PBN }

   PBN9:
   GetStringWord(a,j,b);
   if b=''  then  goto PBN8;
   Rank[ConvSide[k]]:=-1;
   Suit[ConvSide[k]]:=-1;
   c:=UpperCase(b);
   if (c[1]='-')  then  k:=k+1  else
   begin
     for ii:=0 to 3 do
       if  c[1]=SuitChr_OH[ii]  then  Suit[ConvSide[k]]:=ii;
     for ii:=0 to 12 do
       if  c[2]=RankChar[ii]  then  Rank[ConvSide[k]]:=ii;

     if (Rank[ConvSide[k]]<>-1) and (Suit[ConvSide[k]]<>-1)  then
     begin
       if (SymbolNo<>0) then
       begin
         for ii:=0 to 3 do
           if copy(c,1,1)=copy(SymSuit[0,ii],1,1)  then
           begin
             c:=copy(SymSuit[SymbolNo,ii],1,1)+copy(c,2,1);
             goto PBN10;
           end;

         PBN10:
         for ii:=0 to 4 do
           if copy(c,2,1)=String(SymCard[0,ii])  then
           begin
             c:=copy(c,1,1)+String(SymCard[SymbolNo,ii]);
             goto PBN11;
           end;

         PBN11:
       end;

       playw[i,ConvSide[k]]:=copy(c+' ',1,3);
       k:=k+1;
     end;
   end;

   if  k<4  then
   begin
     j:=j+1;
     goto PBN9;
   end;

   {k=4: Set winning side}
   NextLeadSide:=LeadSide;
   HighestRank:=Rank[LeadSide];
   HighestSuit:=Suit[LeadSide];
   for  ii:=0 to 3  do
   begin
     if Suit[ii]=-1  then  goto PBN12;
     if Suit[ii]=TrumpSuit  then
     begin
       if (Suit[ii]<>HighestSuit) or
         ((Suit[ii]=HighestSuit) and (Rank[ii]<HighestRank))  then
       begin
         NextLeadSide:=ii;
         HighestSuit:=Suit[ii];
         HighestRank:=Rank[ii];
       end;
     end else
     if HighestSuit<>TrumpSuit  then
     begin
       if (Suit[ii]=HighestSuit) and (Rank[ii]<HighestRank)  then
       begin
         NextLeadSide:=ii;
         HighestRank:=Rank[ii];
       end;
     end;
   end;

   playw[i,4]:=SymSide[SymbolNoW,NextLeadSide];
   LeadSide:=NextLeadSide;

   PBN12:
 end;

 ErrFound:=False;

 SETTING1:

{** SymbolNo **}

 SymbolNoW:=SymbolNo;

{** Board No., Contract, Made/Down **}

 c:=IntToStr(BoardNo[ViewDealNo]);
 if Length(c)=1  then  c:=' '+c;
 if LocalizationCode=2
   then  FormAnim.BoradNoLbl.Caption:='Etui  n∞ '+c
   else  FormAnim.BoradNoLbl.Caption:='Board No.'+c;

 if declsw=-1  then
 begin
   FormAnim.MakeDownLbl.Caption:='';
 end else
 begin
   if ResultType=1  then  i:=smdold[ViewDealNo]
                    else  i:=smdoldc[ViewDealNo];
   if i>0  then
   begin
     c:=IntToStr(i);
     if Length(c)=1  then  c:=' '+c;
     if LocalizationCode=2
       then  FormAnim.MakeDownLbl.Caption:='Fait   '+c
       else  FormAnim.MakeDownLbl.Caption:='Made   '+c;
   end else
   begin
     c:=IntToStr(-i);
     if Length(c)=1  then  c:=' '+c;
     if LocalizationCode=2
       then  FormAnim.MakeDownLbl.Caption:='ChutÅE '+c
       else  FormAnim.MakeDownLbl.Caption:='Down   '+c;
   end;
 end;

 if declsw=-1  then
 begin
   FormAnim.ContractImage1.Visible:=False;
   FormAnim.ContractImage2.Visible:=False;
   if ResultType=1 then  ConvContractSTtoLocal(scntold[ViewDealNo], contractw)
                   else  ConvContractSTtoLocal(scntoldc[ViewDealNo], contractw);
   if LocalizationCode=2
     then  FormAnim.ContractLbl.Caption:='Contrat  '+contractw
     else  FormAnim.ContractLbl.Caption:='Contract '+contractw;
 end else
 begin
   if LocalizationCode=2
     then  FormAnim.ContractLbl.Caption:='Contrat '
     else  FormAnim.ContractLbl.Caption:='Contract';

   FormAnim.ContractImage1.Visible:=False; {Need this setting before GetBitmap}
   FormAnim.ContractImage2.Visible:=False;
   if ResultType=1  then  contractw:=scntold[ViewDealNo]
                    else  contractw:=scntoldc[ViewDealNo];

   for i:=0 to 4  do
     for j:=1 to 7  do
       if  copy(contractw,1,2)=copy(BidChar[i,j],1,2)  then
       begin
         BidImageListPtr^.GetBitmap(5*(j-1)+i,FormAnim.ContractImage1.Picture.Bitmap);
       end;
   FormAnim.ContractImage1.Visible:=True;

   if copy(contractw,3,2)=copy(XChar,1,2) then
   begin
     BidImageListPtr^.GetBitmap(36,FormAnim.ContractImage2.Picture.Bitmap);
     FormAnim.ContractImage2.Visible:=True;
   end else
   if copy(contractw,3,2)=copy(XXChar,1,2) then
   begin
     BidImageListPtr^.GetBitmap(37,FormAnim.ContractImage2.Picture.Bitmap);
     FormAnim.ContractImage2.Visible:=True;
   end else
   begin
     FormAnim.ContractImage2.Visible:=False;
   end;
 end;

{** Dealer, Vulnerability, Declarer, Score **}

 if LocalizationCode=2
   then  FormAnim.DealerLbl.Caption:='Donneur '+SymSidechr[SymbolNo,dealerw]
   else  FormAnim.DealerLbl.Caption:='Dealer '+SymSidechr[SymbolNo,dealerw];

 FormAnim.VulLbl.Caption:=SymVulchr[SymbolNo,vulw];

 if declsw=-1  then
 begin
   FormAnim.DeclarerLbl.Caption:='';
   FormAnim.ScoreLbl.Caption:='';
 end else
 begin
   if ResultType=1  then  i:=sbyold[ViewDealNo]
                    else  i:=sbyoldc[ViewDealNo];
   if LocalizationCode=2
     then  FormAnim.DeclarerLbl.Caption:='DÈclarant '+SymSidechr[SymbolNo,i]
     else  FormAnim.DeclarerLbl.Caption:='Declarer  '+SymSidechr[SymbolNo,i];

   if ResultType=1  then  begin
                            c:=IntToStr(sptsold[ViewDealNo]);
                            if Length(c)=1  then  c:='    '+c else
                            if Length(c)=2  then  c:='   ' +c else
                            if Length(c)=3  then  c:='  '  +c else
                            if Length(c)=4  then  c:=' '   +c;
                          end
                    else  begin
                            c:=IntToStr(sptsoldc[ViewDealNo]);
                            if Length(c)=1  then  c:='    '+c else
                            if Length(c)=2  then  c:='   ' +c else
                            if Length(c)=3  then  c:='  '  +c else
                            if Length(c)=4  then  c:=' '   +c;
                          end;
   FormAnim.ScoreLbl.Caption:=SymNS[SymbolNo]+'  '+c;
 end;

{***** Show bid sequence *****}

 for j:=0 to 3 do
   for i:=0 to 14 do
   begin
     if bidw[i,j]='   '  then
     begin
       BidSeqPtrW[i,j]^.Visible:=False;
     end else
     begin
       BidSeqPtrW[i,j]^.Visible:=False;   {Need this setting before GetBitmap}

       if bidw[i,j]=PassChar  then
       begin
         BidImageListPtr^.GetBitmap(35,BidSeqPtrW[i,j]^.Picture.Bitmap);
       end else
       if bidw[i,j]=XChar  then
       begin
         BidImageListPtr^.GetBitmap(36,BidSeqPtrW[i,j]^.Picture.Bitmap);
       end else
       if bidw[i,j]=XXChar  then
       begin
         BidImageListPtr^.GetBitmap(37,BidSeqPtrW[i,j]^.Picture.Bitmap);
       end else
       begin
         for jj:=1 to 7  do
           for ii:=0 to 4  do
           begin
             if  bidw[i,j]=BidChar[ii,jj]  then
             begin
               BidImageListPtr^.GetBitmap(5*(jj-1)+ii,
                                          BidSeqPtrW[i,j]^.Picture.Bitmap);
               goto BIDA;
             end;
           end;
       end;
       BIDA:
       BidSeqPtrW[i,j]^.Visible:=True;
     end;
   end;

{***** Show or hide control button *****}

 for i:=0 to 3  do
   for j:=0 to 3  do
   begin
     k:=pos(' ',String(hando[i,j]));
     if k<>0  then  hando[i,j]:=copy(hando[i,j],1,k-1);
   end;

 if declsw=-1  then
 begin
   FormAnim.StartPosButton.Enabled:=False;
   FormAnim.PrevCardButton.Enabled:=False;
   FormAnim.StopButton.Enabled    :=False;
   FormAnim.NextCardButton.Enabled:=False;
   FormAnim.AutomateButton.Enabled:=False;
 end else
 begin
   FormAnim.StartPosButton.Enabled:=True;
   FormAnim.PrevCardButton.Enabled:=True;
   FormAnim.StopButton.Enabled    :=True;
   FormAnim.NextCardButton.Enabled:=True;
   FormAnim.AutomateButton.Enabled:=True;
 end;

 EXIT:
 CloseFile(tfile);
end; {LoadPBNresults}


procedure InitHand;
var
 i, j:  integer;
begin
 FormAnim.ClaimLbl.Visible:=False;

 for i:=0 to 3 do  Pcard1Ptr[i]^.Visible:=False;
 for i:=0 to 3 do  Pcard2Ptr[i]^.Visible:=False;
 for i:=0 to 3 do  WinMarkPtr[i]^.Visible:=False;

 for i:=0 to 3 do  SideMarkPtr[dpos[person1,i]]^.Caption:=SymSidechr[SymbolNo,i];


 if declsw=0  then  SideMarkPtr[dpos[person1,1]]^.Caption:=SymSidechr[SymbolNo,1]+' ('+DummyChar+')';
 if declsw=1  then  SideMarkPtr[dpos[person1,0]]^.Caption:=SymSidechr[SymbolNo,0]+' ('+DummyChar+')';
 if declsw=2  then  SideMarkPtr[dpos[person1,3]]^.Caption:=SymSidechr[SymbolNo,3]+' ('+DummyChar+')';
 if declsw=3  then  SideMarkPtr[dpos[person1,2]]^.Caption:=SymSidechr[SymbolNo,2]+' ('+DummyChar+')';

 AutomaticPlay:=False;

 for i:=0 to 3  do
   for j:=0 to 3  do
   begin
     hands[i,j]:=hando[i,j];
     HandPtrW[dpos[person1,i],j]^.Caption:=String(hands[i,j]);
   end;
 ctrk:=0;
 cturn:=0;
 if declsw<>-1  then
 begin
   cside:=nextside[declsw];
   WinMarkPtr[dpos[person1,cside]]^.Visible:=True;
 end;
 trkwonNS:=0;
 trkwonEW:=0;
 FormAnim.TrickNsLabel.Caption:='0';
 FormAnim.TrickEwLabel.Caption:='0';
end;

procedure UpdateHand;
var
  b:         string;
  i, isuit:  integer;
begin
 if cturn=3  then
 begin
   for i:=0 to 3 do  WinMarkPtr[i]^.Visible:=False;
   for i:=0 to 3 do
     if playw[ctrk,4]=SymSide[SymbolNoW,i]  then
     begin
       if i<=1  then  trkwonNS:=trkwonNS+1
                else  trkwonEW:=trkwonEW+1;
       WinMarkPtr[dpos[person1,i]]^.Visible:=True;
     end;
 end;

 if cturn=4  then
 begin
   for i:=0 to 3 do
     if playw[ctrk,4]=SymSide[SymbolNoW,i]  then  cside:=i;
   ctrk:=ctrk+1;
   cturn:=0;
 end;

 isuit:=0;
 for i:=0 to 3 do
   if copy(playw[ctrk,cside],1,1)+' '=SymSuit[SymbolNoW,i]  then  isuit:=i;

 if copy(playw[ctrk,cside],3,1)=' ' then b:=copy(playw[ctrk,cside],2,1)
                                    else b:=copy(playw[ctrk,cside],2,2);

 i:=Pos(b,String(hands[cside,isuit]));
 Delete(hands[cside,isuit],i,Length(b));
 if  hands[cside,isuit]=''  then  hands[cside,isuit]:='-';
end;


procedure TFormAnim.StartPosButtonClick(Sender: TObject);
begin
 InitHand;
end;

procedure TFormAnim.PrevCardButtonClick(Sender: TObject);
var
 a:            string;
 pturn, ptrk,
 i, j:         integer;
label
 EXIT;
begin
 if (ctrk=0) and (cturn=0)  then  goto EXIT;
 if cturn=1  then
 begin
   pturn:=4;
   ptrk:=ctrk-1;
 end else
 begin
   pturn:=cturn-1;
   ptrk:=ctrk;
 end;
 InitHand;
 if ptrk<0  then  goto EXIT;

 for i:=0 to ptrk-1  do
   for j:=0 to 3 do
   begin
     UpdateHand;
     cturn:=cturn+1;
     cside:=nextside[cside];
   end;

 for j:=1 to pturn  do
 begin
   UpdateHand;
   for i:=0 to 3 do
     if copy(playw[ctrk,cside],1,1)+' '=SymSuit[SymbolNoW,i]  then
     begin
       Pcard1Ptr[dpos[person1,cside]]^.Caption:=Smark[i];
       if (i=0) or (i=3)  then
       begin
         if MonotoneColor=0 then
         begin
           Pcard1Ptr[dpos[person1,cside]]^.Font.Color:=clBlack;
           Pcard2Ptr[dpos[person1,cside]]^.Font.Color:=clBlack;
         end else
         begin
           Pcard1Ptr[dpos[person1,cside]]^.Font.Color:=clGray;
           Pcard2Ptr[dpos[person1,cside]]^.Font.Color:=clGray;
         end;
       end else
       begin
         if MonotoneColor=0 then
         begin
           Pcard1Ptr[dpos[person1,cside]]^.Font.Color:=clRed;
           Pcard2Ptr[dpos[person1,cside]]^.Font.Color:=clRed;
         end else
         begin
           Pcard1Ptr[dpos[person1,cside]]^.Font.Color:=clGray;
           Pcard2Ptr[dpos[person1,cside]]^.Font.Color:=clGray;
         end;
       end;
     end;
   Pcard2Ptr[dpos[person1,cside]]^.Caption:=copy(playw[ctrk,cside],2,2);

   Pcard1Ptr[dpos[person1,cside]]^.Visible:=True;
   Pcard2Ptr[dpos[person1,cside]]^.Visible:=True;
   cturn:=cturn+1;
   cside:=nextside[cside];
 end;

 for i:=0 to 3 do
   for j:=0 to 3 do
     HandPtrW[dpos[person1,i],j]^.Caption:=String(hands[i,j]);

 a:=IntToStr(trkwonNS);
 TrickNsLabel.Caption:=a;
 a:=IntToStr(trkwonEW);
 TrickEwLabel.Caption:=a;

 EXIT:
end;

procedure TFormAnim.StopButtonClick(Sender: TObject);
begin
 AutomaticPlay:=False;
end;

procedure TFormAnim.NextCardButtonClick(Sender: TObject);
var
 a:           string;
 i:           integer;
label
 EXIT;
begin
 if (ctrk=12) and (cturn=4)  then
 begin
  AutomaticPlay:=False;
  goto EXIT;
 end;

 if (cturn=4) or (playw[ctrk,cside]=' - ')  then
 begin
   if  playw[ctrk+1,1]='C l'  then
   begin
     if LocalizationCode=2  then  ClaimLbl.Caption:='Revendication'
                            else  ClaimLbl.Caption:='Claim';
     ClaimLbl.Visible:=True;
     AutomaticPlay:=False;
     goto EXIT;
   end else
   if  playw[ctrk+1,1]='C o'  then
   begin
     if LocalizationCode=2  then  ClaimLbl.Caption:='Concession'
                            else  ClaimLbl.Caption:='Concede';
     ClaimLbl.Visible:=True;
     AutomaticPlay:=False;
     goto EXIT;
   end;
 end;

 if cturn=4  then
 begin
   for i:=0 to 3 do  Pcard1Ptr[i]^.Visible:=False;
   for i:=0 to 3 do  Pcard2Ptr[i]^.Visible:=False;
   Update;
   WaitNmsec(200*(5+AnimSpeed) div 5);
 end;

 UpdateHand;
 for i:=0 to 3 do
   HandPtrW[dpos[person1,cside],i]^.Caption:=String(hands[cside,i]);

 for i:=0 to 3 do
   if copy(playw[ctrk,cside],1,1)+' '=SymSuit[SymbolNoW,i]  then
   begin
     Pcard1Ptr[dpos[person1,cside]]^.Caption:=Smark[i];
     if (i=0) or (i=3)  then
     begin
       if MonotoneColor=0 then
       begin
         Pcard1Ptr[dpos[person1,cside]]^.Font.Color:=clBlack;
         Pcard2Ptr[dpos[person1,cside]]^.Font.Color:=clBlack;
       end else
       begin
         Pcard1Ptr[dpos[person1,cside]]^.Font.Color:=clGray;
         Pcard2Ptr[dpos[person1,cside]]^.Font.Color:=clGray;
       end;
     end else
     begin
       if MonotoneColor=0 then
       begin
         Pcard1Ptr[dpos[person1,cside]]^.Font.Color:=clRed;
         Pcard2Ptr[dpos[person1,cside]]^.Font.Color:=clRed;
       end else
       begin
         Pcard1Ptr[dpos[person1,cside]]^.Font.Color:=clGray;
         Pcard2Ptr[dpos[person1,cside]]^.Font.Color:=clGray;
       end;
     end;
   end;
 Pcard2Ptr[dpos[person1,cside]]^.Caption:=copy(playw[ctrk,cside],2,2);

 Pcard1Ptr[dpos[person1,cside]]^.Visible:=True;
 Pcard2Ptr[dpos[person1,cside]]^.Visible:=True;

 a:=IntToStr(trkwonNS);
 TrickNsLabel.Caption:=a;
 a:=IntToStr(trkwonEW);
 TrickEwLabel.Caption:=a;

 cturn:=cturn+1;
 cside:=nextside[cside];

 EXIT:
end;

procedure TFormAnim.AutomateButtonClick(Sender: TObject);
begin
 AutomaticPlay:=True;
 StartPosButton.Enabled:=False;
 PrevCardButton.Enabled:=False;
 NextCardButton.Enabled:=False;
 AutomateButton.Enabled:=False;

 TableABtn.Enabled:=False;
 TableBBtn.Enabled:=False;
 CloseButton.Enabled:=False;

 repeat
   NextCardButtonClick(Sender);
   if AutomaticPlay  then
     if cturn=4  then  WaitNmsec(1500*(5+AnimSpeed) div 5)
                 else  WaitNmsec(700*(5+AnimSpeed) div 5);
 until not AutomaticPlay;

 StartPosButton.Enabled:=True;
 PrevCardButton.Enabled:=True;
 NextCardButton.Enabled:=True;
 AutomateButton.Enabled:=True;

 TableABtn.Enabled:=True;
 TableBBtn.Enabled:=True;
 CloseButton.Enabled:=True;
end;

procedure TFormAnim.CloseButtonClick(Sender: TObject);
begin
 Close;
end;

procedure TFormAnim.FormClose(Sender: TObject; var Action: TCloseAction);
begin
 if AutomaticPlay  then  Action:=caNone;
end;

procedure TFormAnim.ListButtonClick(Sender: TObject);
begin
  if StayBottom=1  then  FormHrec.FormStyle:=fsStayOnTop
                   else  FormHrec.FormStyle:=fsNormal;
  if LocalizationCode=2  then FormHrec.Label1.Caption:='Enregistrement de donne (Salle fermÈe)'
                         else FormHrec.Label1.Caption:='Hand Record (Closed Room)';
  FormHrec.WindowState:=wsNormal;
  FormHrec.Position:=poDesigned;
  FormHrec.Top:=Top+20;
  FormHrec.Left:=Left+30;
  FormHrec.Show;
end;

{** Same as TFormHrec.FileButtonClick **}
procedure TFormAnim.FileButtonClick(Sender: TObject);
var
  line:                 string;
  i, j, err, OpenType:  integer;
  b:                    string;

label EXIT;

begin
  OpenType:=Open3File(tfile, HandRecordsFileName, 3);
  if OpenType=0  then  goto EXIT
                 else  CloseFile(tfile);

  if OpenType=1  then   {Append}
  begin  { Copy and Count boards in the specified file }
    AssignFile(tfile, HandRecordsFileName);
    Reset(tfile);
    AssignFile(wfile, ExecDir+'SAVEHREC.BAK');
    Rewrite(wfile);

    j:=0;
    while not eof(tfile) do
    begin
      readln(tfile,line);
      writeln(wfile,line);
      if (line='<Hand Record>') or (line='<Enregistrement de donne>') then
      begin
        j:=j+1;
      end;
    end;
    CloseFile(tfile);
    CloseFile(wfile);
    if j>=32  then
    begin
      SoundEffect(6);
      StrPCopy(Mes,v269);
      Application.MessageBox(Mes,zError,MB_OK+MB_ICONSTOP);
      goto EXIT;
    end;
  end;

  AssignFile(tfile, HandRecordsFileName);
  WaitNmsec(IODelay);
  Rewrite(tfile);
  if OpenType=1  then   {Append}
  begin
    AssignFile(wfile, ExecDir+'SAVEHREC.BAK');
    Reset(wfile);
    while not eof(wfile) do
    begin
      readln(wfile,line);
      writeln(tfile,line);
    end;
    CloseFile(wfile);
  end;

  if reviewmode3=0  then  {2-Team Match}
  begin
    b:=IntToStr(ViewDealNo);
    {$I-}
    AssignFile(wfile,bidpath+'autorslt.b'+b);
    Reset(wfile);
    {$I+}
    err:=ioresult;
    if err<>0     then  goto EXIT;
    readln(wfile, line);
    if eof(wfile) then  goto EXIT;
    readln(wfile, line);

    while not eof(wfile)  do
    begin
      readln(wfile, line);
      writeln(tfile, line);
    end;
  end else                 {Play Hand Record}
  begin
    AssignFile(wfile,handfile);
    Reset(wfile);
    i:=0;

    while (i<>ViewDealNo) and (not eof(wfile)) do
    begin
      readln(wfile,line);
      if (copy(line,1,13)='<Hand Record>') or
         (copy(line,1,25)='<Enregistrement de donne>')  then  i:=i+1;
    end;

    Repeat
      writeln(tfile,line);
      readln(wfile,line);
    until  (copy(line,1,13)='<Hand Record>') or
           (copy(line,1,25)='<Enregistrement de donne>') or eof(wfile);
    if eof(wfile)  then  writeln(tfile,line);
  end;

  CloseFile(tfile);
  CloseFile(wfile);

  EXIT:
end;

{** Same as TFormHrec.PrintButtonClick **}
procedure TFormAnim.PrintButtonClick(Sender: TObject);
var
  PrintText:   TextFile;
  indent:      string;
  i, err:      integer;
  line:        string;
  b:           string;
label  EXIT1, EXIT;

begin
  if not PrintDialog1.Execute  then  goto EXIT;

  Screen.Cursor:=crHourglass;
  AssignPrn(PrintText);
  Rewrite(PrintText);

  indent:='          ';
  if LocalizationCode=2
    then  HeaderOfPrint(PrintText,indent,'Enregistrement de donne (Salle fermÈe)')
    else  HeaderOfPrint(PrintText,indent,'Hand Record (Closed Room)');
  Printer.Canvas.Font.Style:=[];

  if reviewmode3=0  then  {2-Team Match}
  begin
    b:=IntToStr(ViewDealNo);
    {$I-}
    AssignFile(wfile,bidpath+'autorslt.b'+b);
    Reset(wfile);
    {$I+}
    err:=ioresult;

    if err<>0     then  goto EXIT;
    if eof(wfile) then  goto EXIT;

    Repeat
      readln(wfile, line);
    until (copy(line,1,13)='<Hand Record>') or (copy(line,1,25)='<Enregistrement de donne>');

    while not eof(wfile)  do
    begin
      readln(wfile, line);
      writeln(PrintText,indent,line);
    end;
  end else                 {Play Hand Record}
  begin
    AssignFile(wfile,handfile);
    Reset(wfile);
    i:=0;

    while (i<>ViewDealNo) and (not eof(wfile)) do
    begin
      readln(wfile,line);
      if (copy(line,1,13)='<Hand Record>') or
         (copy(line,1,25)='<Enregistrement de donne>')  then  i:=i+1;
    end;

    while not eof(wfile) do
    begin
      readln(wfile, line);
      if (copy(line,1,13)='<Hand Record>') or
         (copy(line,1,25)='<Enregistrement de donne>')  then  goto  EXIT1;
      writeln(PrintText,indent,line);
    end;
  end;

  EXIT1:
  CloseFile(wfile);
  CloseFile(PrintText);
  Screen.Cursor:=crDefault;

 EXIT:
end;

procedure TFormAnim.TrackBar1Change(Sender: TObject);
begin
  AnimSpeed:=TrackBar1.Position;   {-3 to 6}
end;

end.
