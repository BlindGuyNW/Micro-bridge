unit Unit2sig;

interface

uses
  Windows, SysUtils, Messages, Classes, Graphics, Controls,
  Forms, Dialogs, StdCtrls, Buttons, ExtCtrls, MBGlob, ComCtrls;

type
  TDilg2sig = class(TForm)
    OkBtn: TBitBtn;
    CancelBtn: TBitBtn;
    BitBtn3: TBitBtn;
    PageControl1: TPageControl;
    TabSheet1: TTabSheet;
    Shape1: TShape;
    Label1: TLabel;
    Shape2: TShape;
    Label5: TLabel;
    Label6: TLabel;
    GroupBox1: TGroupBox;
    RadioButton1: TRadioButton;
    RadioButton2: TRadioButton;
    GroupBox2: TGroupBox;
    RadioButton3: TRadioButton;
    RadioButton4: TRadioButton;
    RadioButton43: TRadioButton;
    GroupBox3: TGroupBox;
    RadioButton5: TRadioButton;
    RadioButton6: TRadioButton;
    RadioButton44: TRadioButton;
    GroupBox4: TGroupBox;
    RadioButton7: TRadioButton;
    RadioButton8: TRadioButton;
    GroupBox5: TGroupBox;
    RadioButton9: TRadioButton;
    RadioButton10: TRadioButton;
    RadioButton11: TRadioButton;
    GroupBox11: TGroupBox;
    RadioButton31: TRadioButton;
    RadioButton32: TRadioButton;
    RadioButton33: TRadioButton;
    GroupBox12: TGroupBox;
    RadioButton34: TRadioButton;
    RadioButton35: TRadioButton;
    RadioButton36: TRadioButton;
    GroupBox13: TGroupBox;
    RadioButton37: TRadioButton;
    RadioButton38: TRadioButton;
    RadioButton39: TRadioButton;
    GroupBox14: TGroupBox;
    RadioButton40: TRadioButton;
    RadioButton41: TRadioButton;
    RadioButton42: TRadioButton;
    TabSheet2: TTabSheet;
    Shape5: TShape;
    Label12: TLabel;
    Shape6: TShape;
    Label13: TLabel;
    Label9: TLabel;
    GroupBox6: TGroupBox;
    RadioButton12: TRadioButton;
    RadioButton13: TRadioButton;
    GroupBox7: TGroupBox;
    RadioButton14: TRadioButton;
    RadioButton15: TRadioButton;
    RadioButton63: TRadioButton;
    GroupBox8: TGroupBox;
    RadioButton16: TRadioButton;
    RadioButton17: TRadioButton;
    RadioButton64: TRadioButton;
    GroupBox9: TGroupBox;
    RadioButton18: TRadioButton;
    RadioButton19: TRadioButton;
    GroupBox10: TGroupBox;
    RadioButton20: TRadioButton;
    RadioButton21: TRadioButton;
    RadioButton22: TRadioButton;
    GroupBox15: TGroupBox;
    RadioButton51: TRadioButton;
    RadioButton52: TRadioButton;
    RadioButton53: TRadioButton;
    GroupBox16: TGroupBox;
    RadioButton54: TRadioButton;
    RadioButton55: TRadioButton;
    RadioButton56: TRadioButton;
    GroupBox17: TGroupBox;
    RadioButton57: TRadioButton;
    RadioButton58: TRadioButton;
    RadioButton59: TRadioButton;
    GroupBox18: TGroupBox;
    RadioButton60: TRadioButton;
    RadioButton61: TRadioButton;
    RadioButton62: TRadioButton;
    TabSheet3: TTabSheet;
    Shape3: TShape;
    Label4: TLabel;
    CheckBox1: TCheckBox;
    CheckBox2: TCheckBox;
    CheckBox3: TCheckBox;
    CheckBox4: TCheckBox;
    Label10: TLabel;
    Label11: TLabel;
    GroupBox19: TGroupBox;
    RadioButton23: TRadioButton;
    RadioButton24: TRadioButton;
    GroupBox20: TGroupBox;
    RadioButton25: TRadioButton;
    RadioButton26: TRadioButton;
    Shape4: TShape;
    Label2: TLabel;
    Shape7: TShape;
    Label3: TLabel;
    GroupBox21: TGroupBox;
    RadioButton27: TRadioButton;
    RadioButton28: TRadioButton;
    RadioButton29: TRadioButton;
    GroupBox22: TGroupBox;
    RadioButton45: TRadioButton;
    RadioButton46: TRadioButton;
    RadioButton47: TRadioButton;
    GroupBox23: TGroupBox;
    RadioButton48: TRadioButton;
    RadioButton49: TRadioButton;
    RadioButton50: TRadioButton;
    GroupBox24: TGroupBox;
    RadioButton65: TRadioButton;
    RadioButton66: TRadioButton;
    RadioButton67: TRadioButton;
    Bevel1: TBevel;
    Bevel2: TBevel;
    CheckBox5: TCheckBox;
    CheckBox7: TCheckBox;
    CheckBox6: TCheckBox;
    CheckBox8: TCheckBox;
    CheckBox9: TCheckBox;
    Label7: TLabel;
    Label8: TLabel;
    CheckBox10: TCheckBox;
    Label14: TLabel;
    Label15: TLabel;
    procedure FormCreate(Sender: TObject);
    procedure CancelBtnClick(Sender: TObject);
    procedure OkBtnClick(Sender: TObject);
    procedure BitBtn3Click(Sender: TObject);
  private
    { Private declarations }
  public
    { Public declarations }
  end;

var
  Dilg2sig: TDilg2sig;

implementation

{$R *.DFM}

procedure TDilg2sig.FormCreate(Sender: TObject);
begin
  {NS side}
  if LeadFromAKSuitNS2=1     then  RadioButton1.Checked:=True
                             else  RadioButton2.Checked:=True;
  if LeadFromAKNtNS2=1       then  RadioButton23.Checked:=True
                             else  RadioButton24.Checked:=True;
  if LengthLeadSuitNS2=0     then  RadioButton3.Checked:=True  else
  if LengthLeadSuitNS2=1     then  RadioButton4.Checked:=True
                             else  RadioButton43.Checked:=True;
  if LengthLeadNtNS2=0       then  RadioButton5.Checked:=True  else
  if LengthLeadNtNS2=1       then  RadioButton6.Checked:=True
                             else  RadioButton44.Checked:=True;
  if UpsideDownAttitudeNS2=0 then  RadioButton7.Checked:=True
                             else  RadioButton8.Checked:=True;

  if CountSignalNS2=0        then  RadioButton11.Checked:=True  else
  if UpsideDownCountNS2=0    then  RadioButton9.Checked:=True
                             else  RadioButton10.Checked:=True;

  if LeadFromxxxSuitNS2=0    then  RadioButton31.Checked:=True  else
  if LeadFromxxxSuitNS2=1    then  RadioButton32.Checked:=True  else
                                   RadioButton33.Checked:=True;
  if LeadFromxxxNtNS2=0      then  RadioButton34.Checked:=True  else
  if LeadFromxxxNtNS2=1      then  RadioButton35.Checked:=True  else
                                   RadioButton36.Checked:=True;
  if LeadFromxxxxSuitNS2=0   then  RadioButton37.Checked:=True  else
  if LeadFromxxxxSuitNS2=1   then  RadioButton38.Checked:=True  else
                                   RadioButton39.Checked:=True;
  if LeadFromxxxxNtNS2=0     then  RadioButton40.Checked:=True  else
  if LeadFromxxxxNtNS2=1     then  RadioButton41.Checked:=True  else
                                   RadioButton42.Checked:=True;
  if LeadFromxxxxxSuitNS2=0  then  RadioButton27.Checked:=True  else
  if LeadFromxxxxxSuitNS2=1  then  RadioButton28.Checked:=True  else
                                   RadioButton29.Checked:=True;
  if LeadFromxxxxxNtNS2=0    then  RadioButton45.Checked:=True  else
  if LeadFromxxxxxNtNS2=1    then  RadioButton46.Checked:=True  else
                                   RadioButton47.Checked:=True;
  if ZeroTwoLeadSuitNS2=1    then  CheckBox5.Checked:=True
                             else  CheckBox5.Checked:=False;
  if ZeroTwoLeadNtNS2=1      then  CheckBox7.Checked:=True
                             else  CheckBox7.Checked:=False;
  if LeadFrom9xxxNS2=1       then  CheckBox10.Checked:=True
                             else  CheckBox10.Checked:=False;

  {EW side}
  if LeadFromAKSuitEW2=1     then  RadioButton12.Checked:=True
                             else  RadioButton13.Checked:=True;
  if LeadFromAKNtEW2=1       then  RadioButton25.Checked:=True
                             else  RadioButton26.Checked:=True;
  if LengthLeadSuitEW2=0     then  RadioButton14.Checked:=True  else
  if LengthLeadSuitEW2=1     then  RadioButton15.Checked:=True
                             else  RadioButton63.Checked:=True;
  if LengthLeadNtEW2=0       then  RadioButton16.Checked:=True  else
  if LengthLeadNtEW2=1       then  RadioButton17.Checked:=True
                             else  RadioButton64.Checked:=True;
  if UpsideDownAttitudeEW2=0 then  RadioButton18.Checked:=True
                             else  RadioButton19.Checked:=True;

  if CountSignalEW2=0        then  RadioButton22.Checked:=True  else
  if UpsideDownCountEW2=0    then  RadioButton20.Checked:=True
                             else  RadioButton21.Checked:=True;

  if LeadFromxxxSuitEW2=0    then  RadioButton51.Checked:=True  else
  if LeadFromxxxSuitEW2=1    then  RadioButton52.Checked:=True  else
                                   RadioButton53.Checked:=True;
  if LeadFromxxxNtEW2=0      then  RadioButton54.Checked:=True  else
  if LeadFromxxxNtEW2=1      then  RadioButton55.Checked:=True  else
                                   RadioButton56.Checked:=True;
  if LeadFromxxxxSuitEW2=0   then  RadioButton57.Checked:=True  else
  if LeadFromxxxxSuitEW2=1   then  RadioButton58.Checked:=True  else
                                   RadioButton59.Checked:=True;
  if LeadFromxxxxNtEW2=0     then  RadioButton60.Checked:=True  else
  if LeadFromxxxxNtEW2=1     then  RadioButton61.Checked:=True  else
                                   RadioButton62.Checked:=True;
  if LeadFromxxxxxSuitEW2=0  then  RadioButton48.Checked:=True  else
  if LeadFromxxxxxSuitEW2=1  then  RadioButton49.Checked:=True  else
                                   RadioButton50.Checked:=True;
  if LeadFromxxxxxNtEW2=0    then  RadioButton65.Checked:=True  else
  if LeadFromxxxxxNtEW2=1    then  RadioButton66.Checked:=True  else
                                   RadioButton67.Checked:=True;
  if ZeroTwoLeadSuitEW2=1    then  CheckBox6.Checked:=True
                             else  CheckBox6.Checked:=False;
  if ZeroTwoLeadNtEW2=1      then  CheckBox8.Checked:=True
                             else  CheckBox8.Checked:=False;
  if LeadFrom9xxxEW2=1       then  CheckBox9.Checked:=True
                             else  CheckBox9.Checked:=False;

  {Declarer}
  if TrustHonorLead2=1   then  CheckBox1.Checked:=True
                         else  CheckBox1.Checked:=False;
  if TrustLengthLead2=1  then  CheckBox2.Checked:=True
                         else  CheckBox2.Checked:=False;
  if TrustAttitude2=1    then  CheckBox3.Checked:=True
                         else  CheckBox3.Checked:=False;
  if TrustCount2=1       then  CheckBox4.Checked:=True
                         else  CheckBox4.Checked:=False;

  TabSheet1.Caption:=SymNS[SymbolNo];
  TabSheet2.Caption:=SymEW[SymbolNo];
  Label10.Caption:=SymNS[SymbolNo];
  Label11.Caption:=SymEW[SymbolNo];
end;

procedure TDilg2sig.CancelBtnClick(Sender: TObject);
begin
  Close;
end;

procedure TDilg2sig.OkBtnClick(Sender: TObject);
begin
  {NS side}
  if RadioButton1.Checked  then LeadFromAKSuitNS2:=1
                           else LeadFromAKSuitNS2:=0;
  if RadioButton23.Checked then LeadFromAKNtNS2:=1
                           else LeadFromAKNtNS2:=0;
  if RadioButton3.Checked  then LengthLeadSuitNS2:=0  else
  if RadioButton4.Checked  then LengthLeadSuitNS2:=1
                           else LengthLeadSuitNS2:=2;
  if RadioButton5.Checked  then LengthLeadNtNS2:=0  else
  if RadioButton6.Checked  then LengthLeadNtNS2:=1
                           else LengthLeadNtNS2:=2;
  if RadioButton7.Checked  then UpsideDownAttitudeNS2:=0
                           else UpsideDownAttitudeNS2:=1;

  if RadioButton9.Checked  then
                          begin CountSignalNS2:=1;
                                UpsideDownCountNS2:=0; end else
  if RadioButton10.Checked then
                          begin CountSignalNS2:=1;
                                UpsideDownCountNS2:=1; end else
                          begin CountSignalNS2:=0;
                                UpsideDownCountNS2:=0; end;

  if RadioButton31.Checked   then LeadFromxxxSuitNS2:=0;
  if RadioButton32.Checked   then LeadFromxxxSuitNS2:=1;
  if RadioButton33.Checked   then LeadFromxxxSuitNS2:=2;

  if RadioButton34.Checked   then LeadFromxxxNtNS2:=0;
  if RadioButton35.Checked   then LeadFromxxxNtNS2:=1;
  if RadioButton36.Checked   then LeadFromxxxNtNS2:=2;

  if RadioButton37.Checked   then LeadFromxxxxSuitNS2:=0;
  if RadioButton38.Checked   then LeadFromxxxxSuitNS2:=1;
  if RadioButton39.Checked   then LeadFromxxxxSuitNS2:=2;

  if RadioButton40.Checked   then LeadFromxxxxNtNS2:=0;
  if RadioButton41.Checked   then LeadFromxxxxNtNS2:=1;
  if RadioButton42.Checked   then LeadFromxxxxNtNS2:=2;

  if RadioButton27.Checked   then LeadFromxxxxxSuitNS2:=0;
  if RadioButton28.Checked   then LeadFromxxxxxSuitNS2:=1;
  if RadioButton29.Checked   then LeadFromxxxxxSuitNS2:=2;

  if RadioButton45.Checked   then LeadFromxxxxxNtNS2:=0;
  if RadioButton46.Checked   then LeadFromxxxxxNtNS2:=1;
  if RadioButton47.Checked   then LeadFromxxxxxNtNS2:=2;

  if CheckBox5.Checked       then ZeroTwoLeadSuitNS2:=1
                             else ZeroTwoLeadSuitNS2:=0;
  if CheckBox7.Checked       then ZeroTwoLeadNtNS2:=1
                             else ZeroTwoLeadNtNS2:=0;
  if CheckBox10.Checked      then LeadFrom9xxxNS2:=1
                             else LeadFrom9xxxNS2:=0;

  {EW side}
  if RadioButton12.Checked then LeadFromAKSuitEW2:=1
                           else LeadFromAKSuitEW2:=0;
  if RadioButton25.Checked then LeadFromAKNtEW2:=1
                           else LeadFromAKNtEW2:=0;
  if RadioButton14.Checked then LengthLeadSuitEW2:=0  else
  if RadioButton15.Checked then LengthLeadSuitEW2:=1
                           else LengthLeadSuitEW2:=2;
  if RadioButton16.Checked then LengthLeadNtEW2:=0  else
  if RadioButton17.Checked then LengthLeadNtEW2:=1
                           else LengthLeadNtEW2:=2;
  if RadioButton18.Checked then UpsideDownAttitudeEW2:=0
                           else UpsideDownAttitudeEW2:=1;

  if RadioButton20.Checked then
                          begin CountSignalEW2:=1;
                                UpsideDownCountEW2:=0; end else
  if RadioButton21.Checked then
                          begin CountSignalEW2:=1;
                                UpsideDownCountEW2:=1; end else
                          begin CountSignalEW2:=0;
                                UpsideDownCountEW2:=0; end;

  if RadioButton51.Checked  then LeadFromxxxSuitEW2:=0;
  if RadioButton52.Checked  then LeadFromxxxSuitEW2:=1;
  if RadioButton53.Checked  then LeadFromxxxSuitEW2:=2;

  if RadioButton54.Checked  then LeadFromxxxNtEW2:=0;
  if RadioButton55.Checked  then LeadFromxxxNtEW2:=1;
  if RadioButton56.Checked  then LeadFromxxxNtEW2:=2;

  if RadioButton57.Checked  then LeadFromxxxxSuitEW2:=0;
  if RadioButton58.Checked  then LeadFromxxxxSuitEW2:=1;
  if RadioButton59.Checked  then LeadFromxxxxSuitEW2:=2;

  if RadioButton60.Checked  then LeadFromxxxxNtEW2:=0;
  if RadioButton61.Checked  then LeadFromxxxxNtEW2:=1;
  if RadioButton62.Checked  then LeadFromxxxxNtEW2:=2;

  if RadioButton48.Checked  then LeadFromxxxxxSuitEW2:=0;
  if RadioButton49.Checked  then LeadFromxxxxxSuitEW2:=1;
  if RadioButton50.Checked  then LeadFromxxxxxSuitEW2:=2;

  if RadioButton65.Checked  then LeadFromxxxxxNtEW2:=0;
  if RadioButton66.Checked  then LeadFromxxxxxNtEW2:=1;
  if RadioButton67.Checked  then LeadFromxxxxxNtEW2:=2;

  if CheckBox6.Checked      then ZeroTwoLeadSuitEW2:=1
                            else ZeroTwoLeadSuitEW2:=0;
  if CheckBox8.Checked      then ZeroTwoLeadNtEW2:=1
                            else ZeroTwoLeadNtEW2:=0;
  if CheckBox9.Checked      then LeadFrom9xxxEW2:=1
                            else LeadFrom9xxxEW2:=0;

  {Declarer}
  if CheckBox1.Checked then TrustHonorLead2:=1
                       else TrustHonorLead2:=0;
  if CheckBox2.Checked then TrustLengthLead2:=1
                       else TrustLengthLead2:=0;
  if CheckBox3.Checked then TrustAttitude2:=1
                       else TrustAttitude2:=0;
  if CheckBox4.Checked then TrustCount2:=1
                       else TrustCount2:=0;

  Close;
end;

procedure TDilg2sig.BitBtn3Click(Sender: TObject);
begin
 if po <> nil then
   HtmlHelp(0,PChar(HTMLHelpFile+'::/mb0110.html'),HH_DISPLAY_TOPIC,0);
end;

end.
