unit Unit2tea;

interface

uses
  Windows, SysUtils, Messages, Classes, Graphics, Controls,
  Forms, Dialogs, StdCtrls, ExtCtrls, Buttons,
  MBglob, Unit2sig, Menus;

type
  TDilg2tea = class(TForm)
    OkBtn: TBitBtn;
    CancelBtn: TBitBtn;
    DefaultCheckBox: TCheckBox;
    GroupBox1: TGroupBox;
    RadioGroup2: TRadioGroup;
    RadioGroup3: TRadioGroup;
    RadioGroup4: TRadioGroup;
    ComboBox1: TComboBox;
    ComboBox2: TComboBox;
    Label3: TLabel;
    Label4: TLabel;
    BitBtn1: TBitBtn;
    RadioGroup1: TRadioGroup;
    procedure FormShow(Sender: TObject);
    procedure CancelBtnClick(Sender: TObject);
    procedure OkBtnClick(Sender: TObject);
    procedure DefaultCheckBoxClick(Sender: TObject);
    procedure BitBtn1Click(Sender: TObject);
  private
    { Private declarations }
  public
    { Public declarations }
  end;

var
  Dilg2tea: TDilg2tea;

implementation

{$WARN SYMBOL_PLATFORM OFF}

{$R *.DFM}

procedure TDilg2tea.FormShow(Sender: TObject);
var
 a:             char255;
 fext:	        string;
 finfo:	        TSearchRec;
 i, DosError:   integer;
 bfile:         TextFile;
 nItem,
 ItemIndexNS,
 ItemIndexEW:   integer;

label  GETNEXT;

begin
 if CL_options=0  then  DefaultCheckBox.Checked:=True
                  else  DefaultCheckBox.Checked:=False;
 RadioGroup2.ItemIndex:=CL_plevel;
 RadioGroup3.ItemIndex:=CL_blevelns-1;
 RadioGroup4.ItemIndex:=CL_blevelew-1;

 if CL_ThreadNumberSetting=-1 then  RadioGroup1.ItemIndex:=0;
 if CL_ThreadNumberSetting=0  then  RadioGroup1.ItemIndex:=1;
 if CL_ThreadNumberSetting=1  then  RadioGroup1.ItemIndex:=0; {for debug}
 if CL_ThreadNumberSetting=2  then  RadioGroup1.ItemIndex:=2;
 if CL_ThreadNumberSetting=4  then  RadioGroup1.ItemIndex:=3;
 if CL_ThreadNumberSetting=6  then  RadioGroup1.ItemIndex:=4;
 if CL_ThreadNumberSetting=8  then  RadioGroup1.ItemIndex:=5;
 if CL_ThreadNumberSetting=12  then  RadioGroup1.ItemIndex:=6;
 if CL_ThreadNumberSetting=16  then  RadioGroup1.ItemIndex:=7;

 if CL_ThreadNumberSetting=1 then  RadioGroup1.Items[0]:='1 Thread (for debug)' else
 begin
   if System.CpuCount=1   then  RadioGroup1.Items[0]:='Auto (No Multi-Threading)';
   if System.CpuCount>=2  then  RadioGroup1.Items[0]:='Auto (2 Threads)';
   if System.CpuCount>=4  then  RadioGroup1.Items[0]:='Auto (4 Threads)';
   if System.CpuCount>=6  then  RadioGroup1.Items[0]:='Auto (6 Threads)';
   if System.CpuCount>=8  then  RadioGroup1.Items[0]:='Auto (8 Threads)';
   if System.CpuCount>=12 then  RadioGroup1.Items[0]:='Auto (12 Threads)';
   if System.CpuCount>=16 then  RadioGroup1.Items[0]:='Auto (16 Threads)';
 end;

 ComboBox1.Font.Name  :=StandardFontName;
 ComboBox1.Font.Style :=StandardFontStyle;
 ComboBox1.Font.Height:=StandardFontHeight;
 ComboBox2.Font.Name  :=StandardFontName;
 ComboBox2.Font.Style :=StandardFontStyle;
 ComboBox2.Font.Height:=StandardFontHeight;

{*** Get Bidding System Name ***}

 ComboBox1.Items.Clear;
 ComboBox2.Items.Clear;
 ItemIndexNS:=-1;
 ItemIndexEW:=-1;
 nItem:=0;

 DosError:=FindFirst(BidPath+'conven.*', faReadOnly, finfo);
 while (DosError = 0) do
 begin
   AssignFile(bfile, BidPath+finfo.Name);
  {$I-}
   Reset(bfile);
   if ioresult<>0  then
   begin
     if LocalizationCode=2  then  a:='                     *** Erreur ***'
                            else  a:='                     *** Error ***';
     goto GETNEXT;
   end;
   for i:=1 to 5 do
   begin
     readln(bfile, a);
     if ioresult<>0  then
       if LocalizationCode=2  then  a:='                     *** Erreur ***'
                              else  a:='                     *** Error ***';
   end;
  {$I+}
   CloseFile (bfile);

   GETNEXT:
   fext:=ExtractFileExt(finfo.Name);
   if FileExists(BidPath+'bidtbl00'+fext)  then
   begin
     ComboBox1.Items.Add(copy(UpperCase(fext)+'    ', 2, 4)+': '+copy(a,21,80));
     ComboBox2.Items.Add(copy(UpperCase(fext)+'    ', 2, 4)+': '+copy(a,21,80));
     nItem:=nItem+1;
   end;
   DosError:=FindNext(finfo);
 end;
 FindClose(finfo);
 ComboBox1.Update;
 ComboBox2.Update;

 for i:=0 to nItem-1 do
 begin
   if copy(UpperCase(CL_bidsysNS)+'  ',1,3)=copy(ComboBox1.Items[i],1,3) then
      ItemIndexNS:=i;
   if copy(UpperCase(CL_bidsysEW)+'  ',1,3)=copy(ComboBox2.Items[i],1,3) then
      ItemIndexEW:=i;
 end;

 if ItemIndexNS=-1  then  {If not found, use open room bidding system}
   for i:=0 to nItem-1 do
     if copy(UpperCase(bidsysNS)+'  ',1,3)=copy(ComboBox1.Items[i],1,3) then
        ItemIndexNS:=i;

 if ItemIndexEW=-1  then
   for i:=0 to nItem-1 do
     if copy(UpperCase(bidsysEW)+'  ',1,3)=copy(ComboBox2.Items[i],1,3) then
        ItemIndexEW:=i;

 ComboBox1.ItemIndex:=ItemIndexNS;
 ComboBox1.SelLength:=0;
 ComboBox2.ItemIndex:=ItemIndexEW;
 ComboBox2.SelLength:=0;

 if CL_options=0  then
 begin
  RadioGroup2.Enabled:=False;
  RadioGroup3.Enabled:=False;
  RadioGroup4.Enabled:=False;
  ComboBox1.Enabled  :=False;
  ComboBox2.Enabled  :=False;
  ComboBox1.Font.Color:=clBtnShadow;
  ComboBox2.Font.Color:=clBtnShadow;
 end else
 begin
  RadioGroup2.Enabled:=True;
  RadioGroup3.Enabled:=True;
  RadioGroup4.Enabled:=True;
  ComboBox1.Enabled  :=True;
  ComboBox2.Enabled  :=True;
  ComboBox1.Font.Color:=clBlack;
  ComboBox2.Font.Color:=clBlack;
 end;

 Label3.Caption:=StringReplace(Label3.Caption,'NS',SymNS[SymbolNo],[]);
 Label4.Caption:=StringReplace(Label4.Caption,'EW',SymEW[SymbolNo],[]);
 RadioGroup3.Caption:=StringReplace(RadioGroup3.Caption,'NS',SymNS[SymbolNo],[]);
 RadioGroup4.Caption:=StringReplace(RadioGroup4.Caption,'EW',SymEW[SymbolNo],[]);
end;

procedure TDilg2tea.CancelBtnClick(Sender: TObject);
begin
 Close;
end;

procedure TDilg2tea.OkBtnClick(Sender: TObject);
begin
 if  DefaultCheckBox.Checked  then  CL_options:=0
                              else  CL_options:=1;
 CL_plevel  :=RadioGroup2.ItemIndex;
 CL_blevelns:=RadioGroup3.ItemIndex+1;
 CL_blevelew:=RadioGroup4.ItemIndex+1;

 if ComboBox1.ItemIndex>=0  then
   CL_bidsysNS:=Copy(ComboBox1.Items[ComboBox1.ItemIndex],1,3);
 if ComboBox2.ItemIndex>=0  then
   CL_bidsysEW:=Copy(ComboBox2.Items[ComboBox2.ItemIndex],1,3);

 if (RadioGroup1.ItemIndex=0) and (CL_ThreadNumberSetting<>1)
                              then  CL_ThreadNumberSetting:=-1;
 if  RadioGroup1.ItemIndex=1  then  CL_ThreadNumberSetting:=0;
 if  RadioGroup1.ItemIndex=2  then  CL_ThreadNumberSetting:=2;
 if  RadioGroup1.ItemIndex=3  then  CL_ThreadNumberSetting:=4;
 if  RadioGroup1.ItemIndex=4  then  CL_ThreadNumberSetting:=6;
 if  RadioGroup1.ItemIndex=5  then  CL_ThreadNumberSetting:=8;
 if  RadioGroup1.ItemIndex=6  then  CL_ThreadNumberSetting:=12;
 if  RadioGroup1.ItemIndex=7  then  CL_ThreadNumberSetting:=16;

 CL_ThreadNumber:=CL_ThreadNumberSetting;
 if CL_ThreadNumberSetting=-1 then
 begin
   CL_ThreadNumber:=0;
   if System.CpuCount>=2  then  CL_ThreadNumber:=2;
   if System.CpuCount>=4  then  CL_ThreadNumber:=4;
   if System.CpuCount>=6  then  CL_ThreadNumber:=6;
   if System.CpuCount>=8  then  CL_ThreadNumber:=8;
   if System.CpuCount>=12 then  CL_ThreadNumber:=12;
   if System.CpuCount>=16 then  CL_ThreadNumber:=16;
 end;

 Close;
end;

procedure TDilg2tea.DefaultCheckBoxClick(Sender: TObject);
begin
 if DefaultCheckBox.Checked then
 begin
  BitBtn1.Enabled:=False;
  RadioGroup1.Enabled:=False;
  RadioGroup2.Enabled:=False;
  RadioGroup3.Enabled:=False;
  RadioGroup4.Enabled:=False;
  ComboBox1.Enabled  :=False;
  ComboBox2.Enabled  :=False;
  ComboBox1.Font.Color:=clBtnShadow;
  ComboBox2.Font.Color:=clBtnShadow;
 end else
 begin
  BitBtn1.Enabled:=True;
  RadioGroup1.Enabled:=True;
  RadioGroup2.Enabled:=True;
  RadioGroup3.Enabled:=True;
  RadioGroup4.Enabled:=True;
  ComboBox1.Enabled  :=True;
  ComboBox2.Enabled  :=True;
  ComboBox1.Font.Color:=clBlack;
  ComboBox2.Font.Color:=clBlack;
 end;

end;

procedure TDilg2tea.BitBtn1Click(Sender: TObject);
begin
  Dilg2Sig:=TDilg2Sig.Create(Application);
  Dilg2Sig.ShowModal;
  Dilg2Sig.Release;
end;

end.
