unit Unitsumm;

interface

uses
  Windows, SysUtils, Messages, Classes, Graphics, Controls,
  Forms, Dialogs, StdCtrls, Printers, MBglob, MButil, Buttons, MBdisp, ExtCtrls;

type
  TFormSumm = class(TForm)
    ComboBox1: TComboBox;
    Memo1: TMemo;
    BitBtn3: TBitBtn;
    ComboBox2: TComboBox;
    Label1: TLabel;
    NsBtn: TSpeedButton;
    EwBtn: TSpeedButton;
    SmallBtn: TSpeedButton;
    MediumBtn: TSpeedButton;
    LargeBtn: TSpeedButton;
    BitBtn1: TBitBtn;
    PrintDialog1: TPrintDialog;
    procedure FormShow(Sender: TObject);
    procedure BitBtn3Click(Sender: TObject);
    procedure ComboBox1Change(Sender: TObject);
    procedure ComboBox2Change(Sender: TObject);
    procedure FormCreate(Sender: TObject);
    procedure FormResize(Sender: TObject);
    procedure SmallBtnClick(Sender: TObject);
    procedure MediumBtnClick(Sender: TObject);
    procedure LargeBtnClick(Sender: TObject);
    procedure NsBtnClick(Sender: TObject);
    procedure EwBtnClick(Sender: TObject);
    procedure BitBtn1Click(Sender: TObject);
  private
    { Private declarations }
  public
    { Public declarations }
  end;

var
  FormSumm: TFormSumm;

implementation

{$R *.DFM}

procedure DisplaySummary(Chapter:integer; bidsys:string);
var
  a:             string;
  flag:          char1;
label  EXIT;

begin

 a:=IntToStr(Chapter+1);
 if length(a)=1  then  a:='0'+a;
 AssignFile(tfile,bidpath+'SUMM'+a+'.'+bidsys);
 {$I-}
 Reset(tfile);
 {$I+}
 if ioresult<>0
 then begin
        SoundEffect(6);
        StrPCopy(Mes,v2+bidpath+'SUMM'+a+'.'+bidsys+v4);
        Application.MessageBox(Mes,zError,MB_OK+MB_ICONSTOP);
        goto EXIT;
      end;

 FormSumm.Memo1.Lines.BeginUpdate;    {Hide text updating process}
 FormSumm.Memo1.Lines.Clear;
 while not eof(tfile)  do
 begin
   readtextfile(flag, tbuff, tfile);
   FormSumm.Memo1.Lines.Add(tbuff);
 end;

 FormSumm.Memo1.SelStart:=0;
 FormSumm.Memo1.Lines.EndUpdate;
 CloseFile(tfile);

 EXIT:
end;

procedure TFormSumm.FormShow(Sender: TObject);
var
  a:             string;
  flag:          char1;
  i:             integer;
label  EXIT;

begin
 ComboBox1.Font.Name :=FixedPitchFontName;
 ComboBox1.Font.Style:=FixedPitchFontStyle;

 ComboBox2.Font.Name :=FixedPitchFontName;
 ComboBox2.Font.Style:=FixedPitchFontStyle;

 Memo1.Font.Name :=FixedPitchFontName;
 Memo1.Font.Style:=[];

{*** NS ***}

 AssignFile(tfile,bidpath+'SUMMINDX.'+bidsysNS);
 {$I-}
 Reset(tfile);
 {$I+}
 if ioresult<>0
 then begin
        SoundEffect(6);
        StrPCopy(Mes,v2+bidpath+'SUMMINDX.'+bidsysNS+v4);
        Application.MessageBox(Mes,zError,MB_OK+MB_ICONSTOP);
        goto EXIT;
      end;

 ComboBox1.Items.Clear;
 i:=0;
 while not eof(tfile)  do
 begin
   readtextfile(flag, tbuff, tfile);
   i:=i+1;
   a:=IntToStr(i);
   if Length(a)=1  then  a:=' '+a;
   ComboBox1.Items.Add(a+'. '+tbuff);
 end;
 ComboBox1.ItemIndex:=0;
 CloseFile(tfile);

{*** EW ***}

 AssignFile(tfile,bidpath+'SUMMINDX.'+bidsysEW);
 {$I-}
 Reset(tfile);
 {$I+}
 if ioresult<>0
 then begin
        SoundEffect(6);
        StrPCopy(Mes,v2+bidpath+'SUMMINDX.'+bidsysEW+v4);
        Application.MessageBox(Mes,zError,MB_OK+MB_ICONSTOP);
        goto EXIT;
      end;

 ComboBox2.Items.Clear;
 i:=0;
 while not eof(tfile)  do
 begin
   readtextfile(flag, tbuff, tfile);
   i:=i+1;
   a:=IntToStr(i);
   if Length(a)=1  then  a:=' '+a;
   ComboBox2.Items.Add(a+'. '+tbuff);
 end;
 ComboBox2.ItemIndex:=0;
 CloseFile(tfile);

 EwBtn.Down:=False;
 NsBtn.Down:=True;
 ComboBox2.Visible:=False;
 ComboBox1.Visible:=True;

 FormSumm.Caption:=bidsysNS+' - '+TitleNS;
 DisplaySummary(ComboBox1.ItemIndex, bidsysNS);

 EXIT:
 NsBtn.Caption:=StringReplace(NsBtn.Caption,'NS',SymNS[SymbolNo],[]);
 EwBtn.Caption:=StringReplace(EwBtn.Caption,'EW',SymEW[SymbolNo],[]);
end;

procedure TFormSumm.ComboBox1Change(Sender: TObject);
begin
 FormSumm.Caption:=bidsysNS+' - '+TitleNS;
 DisplaySummary(ComboBox1.ItemIndex, bidsysNS);
end;

procedure TFormSumm.ComboBox2Change(Sender: TObject);
begin
 FormSumm.Caption:=bidsysEW+' - '+TitleEW;
 DisplaySummary(ComboBox2.ItemIndex, bidsysEW);
end;

procedure TFormSumm.BitBtn3Click(Sender: TObject);
begin
 Close;
end;

procedure TFormSumm.FormResize(Sender: TObject);
var
 margin:  integer;
begin
 margin:=Memo1.Left;
 BitBtn3.Left   :=ClientWidth-BitBtn3.Width-margin;
 BitBtn1.Left   :=BitBtn3.Left-BitBtn1.Width-margin;
 LargeBtn.Left  :=BitBtn1.Left-LargeBtn.Width-3*margin;
 MediumBtn.Left :=LargeBtn.Left-MediumBtn.Width;
 SmallBtn.Left  :=MediumBtn.Left-SmallBtn.Width;
 EwBtn.Left     :=SmallBtn.Left-EwBtn.Width-3*margin;
 NsBtn.Left     :=EwBtn.Left-NsBtn.Width;

 ComboBox1.left :=Memo1.Left;
 ComboBox2.left :=Memo1.Left;
 ComboBox1.Width:=ClientWidth-2*margin;
 ComboBox2.Width:=ClientWidth-2*margin;
 Memo1.Width    :=ClientWidth-2*margin;
 Memo1.Top      :=ComboBox1.Top+ComboBox1.Height+margin;
 Memo1.Height   :=ClientHeight-Memo1.Top-margin;
end;

procedure TFormSumm.FormCreate(Sender: TObject);
begin
 ComboBox1.Height:=27;
 ComboBox2.Height:=27;

 if ScreenSize=0 then
 begin
  Height:=400;
  Width :=636;
  SmallBtn.Down :=True;
  ComboBox1.Font.Height:=14; {Small font size}
  ComboBox2.Font.Height:=14;
  Memo1.Font.Height    :=14;
 end else
 if ScreenSize=1 then
 begin
  Height:=500;
  Width :=710;
  MediumBtn.Down:=True;
  ComboBox1.Font.Height:=17; {Medium font size}
  ComboBox2.Font.Height:=17;
  Memo1.Font.Height    :=16;
 end else
 begin
  Height:=630;
  Width :=710;
  MediumBtn.Down:=True;
  ComboBox1.Font.Height:=17; {Medium font size}
  ComboBox2.Font.Height:=17;
  Memo1.Font.Height    :=16;
 end;

 FormResize(Sender);
end;

procedure TFormSumm.SmallBtnClick(Sender: TObject);
begin                   {Small font size}
 ComboBox1.Font.Height:=14;
 ComboBox2.Font.Height:=14;
 Memo1.Font.Height    :=14;
 SmallBtn.Down :=True;
 ComboBox1.SelLength:=0;
 ComboBox2.SelLength:=0;
end;

procedure TFormSumm.MediumBtnClick(Sender: TObject);
begin                   {Medium font size}
 ComboBox1.Font.Height:=17;
 ComboBox2.Font.Height:=17;
 Memo1.Font.Height    :=16;
 MediumBtn.Down:=True;
 ComboBox1.SelLength:=0;
 ComboBox2.SelLength:=0;
end;

procedure TFormSumm.LargeBtnClick(Sender: TObject);
begin                  {Large font size}
 ComboBox1.Font.Height:=18;
 ComboBox2.Font.Height:=18;
 Memo1.Font.Height    :=18;
 LargeBtn.Down :=True;
 ComboBox1.SelLength:=0;
 ComboBox2.SelLength:=0;
end;

procedure TFormSumm.NsBtnClick(Sender: TObject);
begin
 EwBtn.Down:=False;
 NsBtn.Down:=True;
 ComboBox2.Visible:=False;
 ComboBox1.SelLength:=0;
 ComboBox1.Visible:=True;
 FormSumm.Caption:=bidsysNS+' - '+TitleNS;
 DisplaySummary(ComboBox1.ItemIndex, bidsysNS);
end;

procedure TFormSumm.EwBtnClick(Sender: TObject);
begin
 NsBtn.Down:=False;
 EwBtn.Down:=True;
 ComboBox1.Visible:=False;
 ComboBox2.SelLength:=0;
 ComboBox2.Visible:=True;
 FormSumm.Caption:=bidsysEW+' - '+TitleEW;
 DisplaySummary(ComboBox2.ItemIndex, bidsysEW);
end;


procedure PrintSummary(bidsys, bidtitle:string);
var
  PrintText: TextFile;
  indent:    string;
  i:         integer;
  a:             string;
  flag:          char1;
label  EXIT;

begin
 Screen.Cursor:=crHourglass;
 AssignPrn(PrintText);
 Rewrite(PrintText);

 indent:='         ';

 if LocalizationCode=2
   then  Printer.Title:=PGname + '  RÈsumÅE'
   else  Printer.Title:=PGname+'  Summary';
 Printer.Canvas.Font.PixelsPerInch:=GetDeviceCaps(Printer.Handle,LOGPIXELSY);
 Printer.Canvas.Font.Charset:=DEFAULT_CHARSET;

 Printer.Canvas.Font.Name:=FixedPitchFontName;
 Printer.Canvas.Font.Size:=10;
 Printer.Canvas.Font.Style:=[];
 writeln(PrintText,indent);
 write  (PrintText,indent);

 Printer.Canvas.Font.Name:='Times New Roman';
 Printer.Canvas.Font.Size:=15;
 Printer.Canvas.Font.Style:=[fsBold];
 if LocalizationCode=2
   then  writeln(PrintText,'RÈsumÅE')
   else  writeln(PrintText,'Summary');

 Printer.Canvas.Font.Name:=FixedPitchFontName;
 Printer.Canvas.Font.Size:=10;
 Printer.Canvas.Font.Style:=[];
 write  (PrintText,indent);
 Printer.Canvas.Font.Size:=11;
 Printer.Canvas.Font.Style:=FixedPitchFontStyle;
 writeln(PrintText,'- '+bidsys+' -');

 Printer.Canvas.Font.Size:=10;
 Printer.Canvas.Font.Style:=[];
 write  (PrintText,indent);

 Printer.Canvas.Font.Style:=FixedPitchFontStyle;
 writeln(PrintText,bidtitle);

 Printer.Canvas.Font.Style:=[];

 write  (PrintText,indent);
 Printer.Canvas.Font.Style:=[fsStrikeOut];
 writeln(PrintText,z379);

 AssignFile(tfile,bidpath+'SUMMINDX.'+bidsys);
 Reset(tfile);

 i:=0;
 while not eof(tfile)  do
 begin
   readtextfile(flag, tbuff, tfile);
   i:=i+1;
   a:=IntToStr(i);
   if Length(a)=1  then  a:=' '+a;
   Printer.Canvas.Font.Size:=10;
   Printer.Canvas.Font.Style:=[];
   writeln(PrintText,indent);
   write  (PrintText,indent);
   Printer.Canvas.Font.Size:=10;
   Printer.Canvas.Font.Style:=FixedPitchFontStyle;
   writeln(PrintText,a+'. '+tbuff);
   writeln(PrintText,indent);

   Printer.Canvas.Font.Size:=10;
   Printer.Canvas.Font.Style:=[];
   a:=IntToStr(i);
   if length(a)=1  then  a:='0'+a;
   AssignFile(wfile,bidpath+'SUMM'+a+'.'+bidsys);
   {$I-}
   Reset(wfile);
   {$I+}
   if ioresult<>0
   then begin
          SoundEffect(6);
          StrPCopy(Mes,v2+bidpath+'SUMM'+a+'.'+bidsys+v4);
          Application.MessageBox(Mes,zError,MB_OK+MB_ICONSTOP);
          goto EXIT;
        end;

   while not eof(wfile)  do
   begin
     readtextfile(flag, tbuff, wfile);
     writeln(PrintText,indent,tbuff);
   end;

   CloseFile(wfile);

 end;
 CloseFile(tfile);


 CloseFile(PrintText);
 Screen.Cursor:=crDefault;
 EXIT:
end;

procedure TFormSumm.BitBtn1Click(Sender: TObject);
begin
 if PrintDialog1.Execute  then
 begin
   if  NsBtn.Down  then  PrintSummary(bidsysNS, TitleNS);
   if  EwBtn.Down  then  PrintSummary(bidsysEW, TitleEW);
 end;
end;

end.
