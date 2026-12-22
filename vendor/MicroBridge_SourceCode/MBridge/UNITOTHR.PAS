unit Unitothr;

interface

uses
  Windows, SysUtils, Messages, Classes, Graphics, Controls,
  Forms, Dialogs, StdCtrls, Buttons, ExtCtrls,
  MBglob, MBdisp, asmGlob, MBmesJ, MBmesE, Spin;

type
  TDilgOthr = class(TForm)
    RadioGroup2: TRadioGroup;
    BitBtn1: TBitBtn;
    BitBtn2: TBitBtn;
    BitBtn3: TBitBtn;
    GroupBox1: TGroupBox;
    RadioButton1: TRadioButton;
    RadioButton2: TRadioButton;
    SpinEdit1: TSpinEdit;
    Label1: TLabel;
    GroupBox2: TGroupBox;
    Label2: TLabel;
    SpinEdit2: TSpinEdit;
    Label3: TLabel;
    Label4: TLabel;
    Label5: TLabel;
    SpinEdit3: TSpinEdit;
    GroupBox3: TGroupBox;
    RadioGroup1: TRadioGroup;
    GroupBox4: TGroupBox;
    CheckBox3: TCheckBox;
    CheckBox4: TCheckBox;
    CheckBox5: TCheckBox;
    CheckBox6: TCheckBox;
    CheckBox1: TCheckBox;
    CheckBox7: TCheckBox;
    CheckBox8: TCheckBox;
    RadioButton3: TRadioButton;
    RadioButton4: TRadioButton;
    Label6: TLabel;
    CheckBox2: TCheckBox;
    CheckBox9: TCheckBox;
    procedure BitBtn1Click(Sender: TObject);
    procedure BitBtn2Click(Sender: TObject);
    procedure FormShow(Sender: TObject);
    procedure BitBtn3Click(Sender: TObject);
  private
    { Private declarations }
  public
    { Public declarations }
  end;

var
  DilgOthr: TDilgOthr;

implementation

{$R *.DFM}

procedure TDilgOthr.BitBtn1Click(Sender: TObject);
begin

 if CheckBox3.Checked  then  claimsw:=1
                       else  claimsw:=0;
 if CheckBox4.Checked  then  concedesw:=1
                       else  concedesw:=0;
 if CheckBox5.Checked  then  dupscoresw:=1
                       else  dupscoresw:=0;
 if CheckBox2.Checked  then  ShowCardBack:=1
                       else  ShowCardBack:=0;
 if CheckBox6.Checked  then  BecomeDecls:=1
                       else  BecomeDecls:=0;
 if CheckBox1.Checked  then  TakeDeclsSeat:=1
                       else  TakeDeclsSeat:=0;
 if CheckBox7.Checked  then  KeyboardPlay:=1
                       else  KeyboardPlay:=0;
 if CheckBox8.Checked  then  StayBottom:=1
                       else  StayBottom:=0;
 if Checkbox9.Checked  then SpecifyOpeningLead:=1
                       else SpecifyOpeningLead:=0;

 if RadioButton1.Checked  then  DelayAfterTrick:=0
                          else  DelayAfterTrick:=SpinEdit1.Value;

 if RadioButton3.Checked  then  PairsScoring:=0
                          else  PairsScoring:=1;

 if RadioGroup1.ItemIndex=0  then  altsw:=0  else
 if RadioGroup1.ItemIndex=1  then  altsw:=2
                             else  altsw:=1;

 BidTiming:=SpinEdit2.Value;
 PlayTiming:=SpinEdit3.Value;
 t10sw :=2-RadioGroup2.ItemIndex;
 T10SW_:= t10sw;
 ClearHand;
 if  st > 0   then  DisplayHand;
 Close;
end;

procedure TDilgOthr.BitBtn2Click(Sender: TObject);
begin
 Close;
end;

procedure TDilgOthr.FormShow(Sender: TObject);
begin
 if claimsw=0        then  CheckBox3.Checked:=False
                     else  CheckBox3.Checked:=True;
 if concedesw=0      then  CheckBox4.Checked:=False
                     else  CheckBox4.Checked:=True;
 if dupscoresw=0     then  CheckBox5.Checked:=False
                     else  CheckBox5.Checked:=True;
 if ShowCardBack=0   then  CheckBox2.Checked:=False
                     else  CheckBox2.Checked:=True;
 if BecomeDecls=0    then  CheckBox6.Checked:=False
                     else  CheckBox6.Checked:=True;
 if TakeDeclsSeat=0  then  CheckBox1.Checked:=False
                     else  CheckBox1.Checked:=True;
 if KeyboardPlay=0   then  CheckBox7.Checked:=False
                     else  CheckBox7.Checked:=True;
 if StayBottom=0     then  CheckBox8.Checked:=False
                     else  CheckBox8.Checked:=True;
 if SpecifyOpeningLead=1  then Checkbox9.Checked:=True
                          else Checkbox9.Checked:=False;

 if DelayAfterTrick=0  then
 begin
   RadioButton1.Checked:=True;
 end else
 begin
   RadioButton2.Checked:=True;
   SpinEdit1.Value:=DelayAfterTrick;
 end;

 if PairsScoring=0  then  RadioButton3.Checked:=True
                    else  RadioButton4.Checked:=True;

 if altsw=0  then  RadioGroup1.ItemIndex:=0  else
 if altsw=2  then  RadioGroup1.ItemIndex:=1
             else  RadioGroup1.ItemIndex:=2;

 SpinEdit2.Value:=BidTiming;
 SpinEdit3.Value:=PlayTiming;

 RadioGroup2.ItemIndex:=2-t10sw;
 RadioGroup2.Items[1]:=StringReplace(RadioGroup2.Items[1],'T',String(SymCard[SymbolNo,4]),[]);
end;

procedure TDilgOthr.BitBtn3Click(Sender: TObject);
begin
 if po <> nil then
   HtmlHelp(0,PChar(HTMLHelpFile+'::/mb0110.html'),HH_DISPLAY_TOPIC,0);
end;

end.
