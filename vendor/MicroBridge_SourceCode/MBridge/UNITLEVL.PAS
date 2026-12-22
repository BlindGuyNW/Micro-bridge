unit Unitlevl;

interface

uses
  Windows, SysUtils, Messages, Classes, Graphics, Controls,
  Forms, Dialogs, StdCtrls, Buttons, ExtCtrls,
  MBglob, asmGlob, MButil, MBdisp;

type
  TDilgLevl = class(TForm)
    RadioGroup1: TRadioGroup;
    FixRandomCheckBox: TCheckBox;
    OkBtn: TBitBtn;
    CancelBtn: TBitBtn;
    BitBtn3: TBitBtn;
    RadioGroup2: TRadioGroup;
    GroupBox1: TGroupBox;
    DoubleDummyDefenseCheckBox: TCheckBox;
    DoubleDummyPartnerCheckBox: TCheckBox;
    Label2: TLabel;
    Label1: TLabel;
    Label3: TLabel;
    Label4: TLabel;
    RadioGroup3: TRadioGroup;
    Label5: TLabel;
    procedure OkBtnClick(Sender: TObject);
    procedure CancelBtnClick(Sender: TObject);
    procedure FormShow(Sender: TObject);
    procedure RadioGroup1Click(Sender: TObject);
    procedure BitBtn3Click(Sender: TObject);
  private
    { Private declarations }
  public
    { Public declarations }
  end;

var
  DilgLevl: TDilgLevl;

implementation

{$R *.DFM}

procedure TDilgLevl.OkBtnClick(Sender: TObject);
var
  rseedo:                     longint;
  r1seedo, r2seedo:           integer;
begin
  plevel:=RadioGroup1.ItemIndex;
  PracticeStrategy:=RadioGroup2.ItemIndex;

 if (RadioGroup3.ItemIndex=0) and (ThreadNumberSetting<>1)
                              then  ThreadNumberSetting:=-1;
 if  RadioGroup3.ItemIndex=1  then  ThreadNumberSetting:=0;
 if  RadioGroup3.ItemIndex=2  then  ThreadNumberSetting:=2;
 if  RadioGroup3.ItemIndex=3  then  ThreadNumberSetting:=4;
 if  RadioGroup3.ItemIndex=4  then  ThreadNumberSetting:=6;
 if  RadioGroup3.ItemIndex=5  then  ThreadNumberSetting:=8;
 if  RadioGroup3.ItemIndex=6  then  ThreadNumberSetting:=12;
 if  RadioGroup3.ItemIndex=7  then  ThreadNumberSetting:=16;

 ThreadNumber:=ThreadNumberSetting;
 if ThreadNumberSetting=-1 then
 begin
   ThreadNumber:=0;
   if System.CpuCount>=2  then  ThreadNumber:=2;
   if System.CpuCount>=4  then  ThreadNumber:=4;
   if System.CpuCount>=6  then  ThreadNumber:=6;
   if System.CpuCount>=8  then  ThreadNumber:=8;
   if System.CpuCount>=12 then  ThreadNumber:=12;
   if System.CpuCount>=16 then  ThreadNumber:=16;
  end;

  SetPlevel(plevel,0);
  if (pairfilemode=0) and (teamfilemode=0) and
     (teammatch=0) and (PBNmode<=1)  then
     TEAMMODE_:= PracticeStrategy; {0: Pair mode algorithm
                                    1: Team mode algorithm}

  if FixRandomCheckBox.Checked and (fixedmode=0) then
  begin
    fixedmode := 1;
    R1SEEDO_:= 12345;  {Do not change 12345. This means FixedMode}
    R2SEEDO_:= 43517;
  end else
  if not FixRandomCheckBox.Checked and (fixedmode=1) then
  begin
    fixedmode := 0;
    getrseed(r1seedO, r2seedO, rseedO);
    R1SEEDO_:= r1seedO;
    R2SEEDO_:= r2seedO;
  end;

  DoubleDummyDefense:=0;
  DoubleDummyPartner:=0;
  if DoubleDummyDefenseCheckBox.Checked then  DoubleDummyDefense:=1;
  if DoubleDummyPartnerCheckBox.Checked then  DoubleDummyPartner:=1;

  DisplayMode;
  Close;
end;

procedure TDilgLevl.CancelBtnClick(Sender: TObject);
begin
  Close;
end;

procedure TDilgLevl.FormShow(Sender: TObject);
begin
 Left:=FormMainPtr^.Left;
 Top:=FormMainPtr^.Top+30;
 RadioGroup1.ItemIndex:=plevel;
 RadioGroup2.ItemIndex:=PracticeStrategy;
 if ThreadNumberSetting=-1 then  RadioGroup3.ItemIndex:=0;
 if ThreadNumberSetting=0  then  RadioGroup3.ItemIndex:=1;
 if ThreadNumberSetting=1  then  RadioGroup3.ItemIndex:=0; {for debug}
 if ThreadNumberSetting=2  then  RadioGroup3.ItemIndex:=2;
 if ThreadNumberSetting=4  then  RadioGroup3.ItemIndex:=3;
 if ThreadNumberSetting=6  then  RadioGroup3.ItemIndex:=4;
 if ThreadNumberSetting=8  then  RadioGroup3.ItemIndex:=5;
 if ThreadNumberSetting=12 then  RadioGroup3.ItemIndex:=6;
 if ThreadNumberSetting=16 then  RadioGroup3.ItemIndex:=7;
 if ThreadNumberSetting=1  then  RadioGroup3.Items[0]:='1 Thread (for debug)' else
 begin
   if System.CpuCount=1   then  RadioGroup3.Items[0]:='Auto (No Multi-Threading)';
   if System.CpuCount>=2  then  RadioGroup3.Items[0]:='Auto (2 Threads)';
   if System.CpuCount>=4  then  RadioGroup3.Items[0]:='Auto (4 Threads)';
   if System.CpuCount>=6  then  RadioGroup3.Items[0]:='Auto (6 Threads)';
   if System.CpuCount>=8  then  RadioGroup3.Items[0]:='Auto (8 Threads)';
   if System.CpuCount>=12 then  RadioGroup3.Items[0]:='Auto (12 Threads)';
   if System.CpuCount>=16 then  RadioGroup3.Items[0]:='Auto (16 Threads)';
 end;

 if fixedmode=0 then FixRandomCheckBox.Checked:=False
                else FixRandomCheckBox.Checked:=True;
 if DoubleDummyDefense=0 then DoubleDummyDefenseCheckBox.Checked:=False
                         else DoubleDummyDefenseCheckBox.Checked:=True;
 if DoubleDummyPartner=0 then DoubleDummyPartnerCheckBox.Checked:=False
                         else DoubleDummyPartnerCheckBox.Checked:=True;

 if plevel=0 then
    begin  DoubleDummyDefenseCheckBox.Enabled:=False;
           DoubleDummyPartnerCheckBox.Enabled:=False; end else
    begin  DoubleDummyDefenseCheckBox.Enabled:=True;
           DoubleDummyPartnerCheckBox.Enabled:=True; end;

 Label5.Caption := 'This PC has '+IntToStr(System.CpuCount)+' logical cores.';
end;

procedure TDilgLevl.RadioGroup1Click(Sender: TObject);
begin
 if RadioGroup1.ItemIndex=0  then
    begin  DoubleDummyDefenseCheckBox.Enabled:=False;
           DoubleDummyPartnerCheckBox.Enabled:=False; end else
    begin  DoubleDummyDefenseCheckBox.Enabled:=True;
           DoubleDummyPartnerCheckBox.Enabled:=True; end;
end;

procedure TDilgLevl.BitBtn3Click(Sender: TObject);
begin
 if po <> nil then
   HtmlHelp(0,PChar(HTMLHelpFile+'::/mb0110.html'),HH_DISPLAY_TOPIC,0);
end;

end.
