unit Unitesig;

interface

uses
  Windows, SysUtils, Messages, Classes, Graphics, Controls,
  Forms, Dialogs, StdCtrls, Buttons, ExtCtrls, MBglob, ComCtrls;

type
  TDilgESig = class(TForm)
    Shape1: TShape;
    Label1: TLabel;
    OkBtn: TBitBtn;
    CancelBtn: TBitBtn;
    PageControl1: TPageControl;
    TabSheet1: TTabSheet;
    TabSheet2: TTabSheet;
    Label17: TLabel;
    Label4: TLabel;
    GroupBox3: TGroupBox;
    RadioButton5: TRadioButton;
    RadioButton6: TRadioButton;
    RadioButton7: TRadioButton;
    GroupBox4: TGroupBox;
    RadioButton8: TRadioButton;
    RadioButton9: TRadioButton;
    RadioButton10: TRadioButton;
    GroupBox5: TGroupBox;
    RadioButton13: TRadioButton;
    RadioButton14: TRadioButton;
    GroupBox6: TGroupBox;
    RadioButton15: TRadioButton;
    RadioButton16: TRadioButton;
    GroupBox9: TGroupBox;
    RadioButton25: TRadioButton;
    RadioButton26: TRadioButton;
    RadioButton27: TRadioButton;
    GroupBox10: TGroupBox;
    RadioButton28: TRadioButton;
    RadioButton29: TRadioButton;
    RadioButton30: TRadioButton;
    GroupBox11: TGroupBox;
    RadioButton33: TRadioButton;
    RadioButton34: TRadioButton;
    GroupBox12: TGroupBox;
    RadioButton35: TRadioButton;
    RadioButton36: TRadioButton;
    CheckBox1: TCheckBox;
    CheckBox2: TCheckBox;
    TabSheet3: TTabSheet;
    Shape3: TShape;
    Label5: TLabel;
    CheckBox3: TCheckBox;
    Label6: TLabel;
    Label7: TLabel;
    Shape2: TShape;
    Label8: TLabel;
    Label3: TLabel;
    Shape5: TShape;
    Label2: TLabel;
    Label10: TLabel;
    CheckBox6: TCheckBox;
    CheckBox7: TCheckBox;
    Label12: TLabel;
    Label13: TLabel;
    Label14: TLabel;
    Label15: TLabel;
    CheckBox8: TCheckBox;
    CheckBox9: TCheckBox;
    CheckBox10: TCheckBox;
    CheckBox11: TCheckBox;
    CheckBox13: TCheckBox;
    CheckBox12: TCheckBox;
    CheckBox14: TCheckBox;
    CheckBox15: TCheckBox;
    CheckBox16: TCheckBox;
    CheckBox17: TCheckBox;
    CheckBox18: TCheckBox;
    CheckBox19: TCheckBox;
    CheckBox20: TCheckBox;
    Label16: TLabel;
    Label18: TLabel;
    Label19: TLabel;
    Label20: TLabel;
    procedure FormCreate(Sender: TObject);
    procedure CancelBtnClick(Sender: TObject);
    procedure OkBtnClick(Sender: TObject);
  private
    { Private declarations }
  public
    { Public declarations }
  end;

var
  DilgESig: TDilgESig;

implementation

{$R *.DFM}

procedure TDilgESig.FormCreate(Sender: TObject);
begin
  {NS side}
  if RusinowLeadSuitNS=0    then  RadioButton5.Checked:=True  else
  if RusinowLeadSuitNS=1    then  RadioButton6.Checked:=True
                            else  RadioButton7.Checked:=True;
  if RusinowLeadNtNS=0      then  RadioButton8.Checked:=True  else
  if RusinowLeadNtNS=1      then  RadioButton9.Checked:=True
                            else  RadioButton10.Checked:=True;
  if Lead10SuitNS=0         then  RadioButton13.Checked:=True
                            else  RadioButton14.Checked:=True;
  if Lead10NtNS=0           then  RadioButton15.Checked:=True
                            else  RadioButton16.Checked:=True;

  if LeadFromHxxNS=0        then  CheckBox1.Checked:=False
                            else  CheckBox1.Checked:=True;
  if CountSig4RoundNS=0     then  CheckBox6.Checked:=False
                            else  CheckBox6.Checked:=True;
  if LenLeadLowestSuitNS=0  then  CheckBox8.Checked:=False
                            else  CheckBox8.Checked:=True;
  if Treat10AsSmallNS=0     then  CheckBox9.Checked:=False
                            else  CheckBox9.Checked:=True;
  if Lead2ndIf109NS=0       then  CheckBox12.Checked:=False
                            else  CheckBox12.Checked:=True;
  if KfromAKvs5LevelNS=0    then  CheckBox14.Checked:=False
                            else  CheckBox14.Checked:=True;
  if TrustNewLeadJackNS=0   then  CheckBox16.Checked:=False
                            else  CheckBox16.Checked:=True;
  if LowFromxxNS=0          then  CheckBox18.Checked:=False
                            else  CheckBox18.Checked:=True;

  {EW side}
  if RusinowLeadSuitEW=0    then  RadioButton25.Checked:=True  else
  if RusinowLeadSuitEW=1    then  RadioButton26.Checked:=True
                            else  RadioButton27.Checked:=True;
  if RusinowLeadNtEW=0      then  RadioButton28.Checked:=True  else
  if RusinowLeadNtEW=1      then  RadioButton29.Checked:=True
                            else  RadioButton30.Checked:=True;
  if Lead10SuitEW=0         then  RadioButton33.Checked:=True
                            else  RadioButton34.Checked:=True;
  if Lead10NtEW=0           then  RadioButton35.Checked:=True
                            else  RadioButton36.Checked:=True;

  if LeadFromHxxEW=0        then  CheckBox2.Checked:=False
                            else  CheckBox2.Checked:=True;
  if CountSig4RoundEW=0     then  CheckBox7.Checked:=False
                            else  CheckBox7.Checked:=True;
  if LenLeadLowestSuitEW=0  then  CheckBox10.Checked:=False
                            else  CheckBox10.Checked:=True;
  if Treat10AsSmallEW=0     then  CheckBox11.Checked:=False
                            else  CheckBox11.Checked:=True;
  if Lead2ndIf109EW=0       then  CheckBox13.Checked:=False
                            else  CheckBox13.Checked:=True;
  if KfromAKvs5LevelEW=0    then  CheckBox15.Checked:=False
                            else  CheckBox15.Checked:=True;
  if TrustNewLeadJackEW=0   then  CheckBox17.Checked:=False
                            else  CheckBox17.Checked:=True;
  if LowFromxxEW=0          then  CheckBox19.Checked:=False
                            else  CheckBox19.Checked:=True;

  {Computer}
  if TrustLengthLeadNTonly=0 then  CheckBox3.Checked:=False
                             else  CheckBox3.Checked:=True;
  if TrustSignals=0          then  CheckBox20.Checked:=True
                             else  CheckBox20.Checked:=False;

end;

procedure TDilgESig.CancelBtnClick(Sender: TObject);
begin
 Close;
end;

procedure TDilgESig.OkBtnClick(Sender: TObject);
begin
  {NS side}
  if RadioButton5.Checked   then RusinowLeadSuitNS:=0;
  if RadioButton6.Checked   then RusinowLeadSuitNS:=1;
  if RadioButton7.Checked   then RusinowLeadSuitNS:=2;
  if RadioButton8.Checked   then RusinowLeadNtNS:=0;
  if RadioButton9.Checked   then RusinowLeadNtNS:=1;
  if RadioButton10.Checked  then RusinowLeadNtNS:=2;
  if RadioButton13.Checked  then Lead10SuitNS:=0;
  if RadioButton14.Checked  then Lead10SuitNS:=1;
  if RadioButton15.Checked  then Lead10NtNS:=0;
  if RadioButton16.Checked  then Lead10NtNS:=1;

  if CheckBox1.Checked      then LeadFromHxxNS:=1
                            else LeadFromHxxNS:=0;
  if CheckBox6.Checked      then CountSig4RoundNS:=1
                            else CountSig4RoundNS:=0;
  if CheckBox8.Checked      then LenLeadLowestSuitNS:=1
                            else LenLeadLowestSuitNS:=0;
  if CheckBox9.Checked      then Treat10AsSmallNS:=1
                            else Treat10AsSmallNS:=0;
  if CheckBox12.Checked     then Lead2ndIf109NS:=1
                            else Lead2ndIf109NS:=0;
  if CheckBox14.Checked     then KfromAKvs5LevelNS:=1
                            else KfromAKvs5LevelNS:=0;
  if CheckBox16.Checked     then TrustNewLeadJackNS:=1
                            else TrustNewLeadJackNS:=0;
  if CheckBox18.Checked     then LowFromxxNS:=1
                            else LowFromxxNS:=0;

  {EW side}
  if RadioButton25.Checked  then RusinowLeadSuitEW:=0;
  if RadioButton26.Checked  then RusinowLeadSuitEW:=1;
  if RadioButton27.Checked  then RusinowLeadSuitEW:=2;
  if RadioButton28.Checked  then RusinowLeadNtEW:=0;
  if RadioButton29.Checked  then RusinowLeadNtEW:=1;
  if RadioButton30.Checked  then RusinowLeadNtEW:=2;
  if RadioButton33.Checked  then Lead10SuitEW:=0;
  if RadioButton34.Checked  then Lead10SuitEW:=1;
  if RadioButton35.Checked  then Lead10NtEW:=0;
  if RadioButton36.Checked  then Lead10NtEW:=1;

  if CheckBox2.Checked      then LeadFromHxxEW:=1
                            else LeadFromHxxEW:=0;
  if CheckBox7.Checked      then CountSig4RoundEW:=1
                            else CountSig4RoundEW:=0;
  if CheckBox10.Checked     then LenLeadLowestSuitEW:=1
                            else LenLeadLowestSuitEW:=0;
  if CheckBox11.Checked     then Treat10AsSmallEW:=1
                            else Treat10AsSmallEW:=0;
  if CheckBox13.Checked     then Lead2ndIf109EW:=1
                            else Lead2ndIf109EW:=0;
  if CheckBox15.Checked     then KfromAKvs5LevelEW:=1
                            else KfromAKvs5LevelEW:=0;
  if CheckBox17.Checked     then TrustNewLeadJackEW:=1
                            else TrustNewLeadJackEW:=0;
  if CheckBox19.Checked     then LowFromxxEW:=1
                            else LowFromxxEW:=0;

  {Computer}
  if CheckBox3.Checked      then TrustLengthLeadNTonly:=1
                            else TrustLengthLeadNTonly:=0;
  if CheckBox20.Checked     then TrustSignals:=0
                            else TrustSignals:=1;

  Close;
end;

end.
