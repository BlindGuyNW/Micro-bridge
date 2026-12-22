unit Unitcnd1;

interface

uses
  Windows, SysUtils, Messages, Classes, Graphics, Controls,
  Forms, Dialogs, StdCtrls, Spin, Buttons, ExtCtrls, Mask,
  asmGlob, MBglob, MBdisp, MButil, UnitCnd2;

type
  TDilgCnd1 = class(TForm)
    Label1: TLabel;
    SpinEdit1: TSpinEdit;
    BitBtn1: TBitBtn;
    BitBtn2: TBitBtn;
    BitBtn3: TBitBtn;
    GroupBox2: TGroupBox;
    Label20: TLabel;
    Label23: TLabel;
    Label24: TLabel;
    Label25: TLabel;
    Label26: TLabel;
    Label27: TLabel;
    BitBtn4: TBitBtn;
    Label3: TLabel;
    Label2: TLabel;
    Label5: TLabel;
    Label6: TLabel;
    Label8: TLabel;
    Label11: TLabel;
    LbNS: TLabel;
    LbNorth: TLabel;
    LbSouth: TLabel;
    LbEast: TLabel;
    LbWest: TLabel;
    Label29: TLabel;
    Label30: TLabel;
    Label31: TLabel;
    Label32: TLabel;
    Label38: TLabel;
    Label39: TLabel;
    Label40: TLabel;
    Label41: TLabel;
    Label42: TLabel;
    Label43: TLabel;
    Label44: TLabel;
    Label45: TLabel;
    Label56: TLabel;
    MaskEdit1: TMaskEdit;
    MaskEdit2: TMaskEdit;
    MaskEdit3: TMaskEdit;
    Label13: TLabel;
    MaskEdit4: TMaskEdit;
    MaskEdit5: TMaskEdit;
    Label14: TLabel;
    MaskEdit6: TMaskEdit;
    MaskEdit7: TMaskEdit;
    Label15: TLabel;
    MaskEdit8: TMaskEdit;
    MaskEdit9: TMaskEdit;
    Label16: TLabel;
    MaskEdit10: TMaskEdit;
    MaskEdit11: TMaskEdit;
    Label22: TLabel;
    MaskEdit12: TMaskEdit;
    MaskEdit13: TMaskEdit;
    Label33: TLabel;
    MaskEdit14: TMaskEdit;
    MaskEdit15: TMaskEdit;
    Label46: TLabel;
    MaskEdit16: TMaskEdit;
    MaskEdit17: TMaskEdit;
    Label66: TLabel;
    MaskEdit18: TMaskEdit;
    MaskEdit19: TMaskEdit;
    Label76: TLabel;
    MaskEdit20: TMaskEdit;
    MaskEdit21: TMaskEdit;
    Label10: TLabel;
    MaskEdit22: TMaskEdit;
    MaskEdit23: TMaskEdit;
    Label47: TLabel;
    MaskEdit24: TMaskEdit;
    MaskEdit25: TMaskEdit;
    Label57: TLabel;
    MaskEdit26: TMaskEdit;
    MaskEdit27: TMaskEdit;
    Label67: TLabel;
    MaskEdit28: TMaskEdit;
    MaskEdit29: TMaskEdit;
    Label77: TLabel;
    MaskEdit30: TMaskEdit;
    MaskEdit31: TMaskEdit;
    Label34: TLabel;
    MaskEdit32: TMaskEdit;
    MaskEdit33: TMaskEdit;
    Label35: TLabel;
    MaskEdit34: TMaskEdit;
    MaskEdit35: TMaskEdit;
    Label48: TLabel;
    MaskEdit36: TMaskEdit;
    MaskEdit37: TMaskEdit;
    Label49: TLabel;
    MaskEdit38: TMaskEdit;
    MaskEdit39: TMaskEdit;
    Label58: TLabel;
    MaskEdit40: TMaskEdit;
    MaskEdit41: TMaskEdit;
    Label36: TLabel;
    MaskEdit42: TMaskEdit;
    MaskEdit43: TMaskEdit;
    Label37: TLabel;
    MaskEdit44: TMaskEdit;
    MaskEdit45: TMaskEdit;
    Label50: TLabel;
    MaskEdit46: TMaskEdit;
    MaskEdit47: TMaskEdit;
    Label51: TLabel;
    MaskEdit48: TMaskEdit;
    MaskEdit49: TMaskEdit;
    Label59: TLabel;
    MaskEdit50: TMaskEdit;
    MaskEdit51: TMaskEdit;
    Label60: TLabel;
    MaskEdit52: TMaskEdit;
    MaskEdit53: TMaskEdit;
    Label61: TLabel;
    MaskEdit54: TMaskEdit;
    MaskEdit55: TMaskEdit;
    Label68: TLabel;
    MaskEdit56: TMaskEdit;
    MaskEdit57: TMaskEdit;
    Label69: TLabel;
    MaskEdit58: TMaskEdit;
    MaskEdit59: TMaskEdit;
    Label70: TLabel;
    MaskEdit60: TMaskEdit;
    MaskEdit61: TMaskEdit;
    Label71: TLabel;
    MaskEdit62: TMaskEdit;
    MaskEdit63: TMaskEdit;
    Label78: TLabel;
    MaskEdit64: TMaskEdit;
    MaskEdit65: TMaskEdit;
    Label79: TLabel;
    MaskEdit66: TMaskEdit;
    MaskEdit67: TMaskEdit;
    Label80: TLabel;
    MaskEdit68: TMaskEdit;
    MaskEdit69: TMaskEdit;
    Label81: TLabel;
    MaskEdit70: TMaskEdit;
    MaskEdit71: TMaskEdit;
    Label4: TLabel;
    MaskEdit72: TMaskEdit;
    MaskEdit73: TMaskEdit;
    Label52: TLabel;
    MaskEdit74: TMaskEdit;
    MaskEdit75: TMaskEdit;
    Label62: TLabel;
    MaskEdit76: TMaskEdit;
    MaskEdit77: TMaskEdit;
    Label72: TLabel;
    MaskEdit78: TMaskEdit;
    MaskEdit79: TMaskEdit;
    Label82: TLabel;
    MaskEdit80: TMaskEdit;
    MaskEdit81: TMaskEdit;
    Label7: TLabel;
    MaskEdit82: TMaskEdit;
    MaskEdit83: TMaskEdit;
    Label9: TLabel;
    MaskEdit84: TMaskEdit;
    MaskEdit85: TMaskEdit;
    Label12: TLabel;
    MaskEdit86: TMaskEdit;
    MaskEdit87: TMaskEdit;
    Label53: TLabel;
    MaskEdit88: TMaskEdit;
    MaskEdit89: TMaskEdit;
    Label54: TLabel;
    MaskEdit90: TMaskEdit;
    MaskEdit91: TMaskEdit;
    Label55: TLabel;
    MaskEdit92: TMaskEdit;
    MaskEdit93: TMaskEdit;
    Label63: TLabel;
    MaskEdit94: TMaskEdit;
    MaskEdit95: TMaskEdit;
    Label64: TLabel;
    MaskEdit96: TMaskEdit;
    MaskEdit97: TMaskEdit;
    Label65: TLabel;
    MaskEdit98: TMaskEdit;
    MaskEdit99: TMaskEdit;
    Label73: TLabel;
    MaskEdit100: TMaskEdit;
    MaskEdit101: TMaskEdit;
    Label74: TLabel;
    MaskEdit102: TMaskEdit;
    MaskEdit103: TMaskEdit;
    Label75: TLabel;
    MaskEdit104: TMaskEdit;
    MaskEdit105: TMaskEdit;
    Label83: TLabel;
    MaskEdit106: TMaskEdit;
    MaskEdit107: TMaskEdit;
    Label84: TLabel;
    MaskEdit108: TMaskEdit;
    MaskEdit109: TMaskEdit;
    Label85: TLabel;
    MaskEdit110: TMaskEdit;
    BitBtn5: TBitBtn;
    Label19: TLabel;
    Label18: TLabel;
    Label17: TLabel;
    Label21: TLabel;
    Label28: TLabel;
    Label86: TLabel;
    Label87: TLabel;
    Label88: TLabel;
    Label89: TLabel;
    Label90: TLabel;
    MaskEdit111: TMaskEdit;
    MaskEdit121: TMaskEdit;
    MaskEdit131: TMaskEdit;
    MaskEdit141: TMaskEdit;
    Label91: TLabel;
    Label92: TLabel;
    Label93: TLabel;
    Label94: TLabel;
    MaskEdit112: TMaskEdit;
    MaskEdit122: TMaskEdit;
    MaskEdit132: TMaskEdit;
    MaskEdit142: TMaskEdit;
    MaskEdit143: TMaskEdit;
    MaskEdit133: TMaskEdit;
    MaskEdit123: TMaskEdit;
    MaskEdit113: TMaskEdit;
    Label95: TLabel;
    Label96: TLabel;
    Label97: TLabel;
    Label98: TLabel;
    MaskEdit144: TMaskEdit;
    MaskEdit134: TMaskEdit;
    MaskEdit124: TMaskEdit;
    MaskEdit114: TMaskEdit;
    MaskEdit115: TMaskEdit;
    MaskEdit125: TMaskEdit;
    MaskEdit135: TMaskEdit;
    MaskEdit145: TMaskEdit;
    Label99: TLabel;
    Label100: TLabel;
    Label101: TLabel;
    Label102: TLabel;
    MaskEdit116: TMaskEdit;
    MaskEdit126: TMaskEdit;
    MaskEdit136: TMaskEdit;
    MaskEdit146: TMaskEdit;
    MaskEdit147: TMaskEdit;
    MaskEdit137: TMaskEdit;
    MaskEdit127: TMaskEdit;
    MaskEdit117: TMaskEdit;
    Label103: TLabel;
    Label104: TLabel;
    Label105: TLabel;
    Label106: TLabel;
    MaskEdit148: TMaskEdit;
    MaskEdit138: TMaskEdit;
    MaskEdit128: TMaskEdit;
    MaskEdit119: TMaskEdit;
    MaskEdit129: TMaskEdit;
    MaskEdit118: TMaskEdit;
    MaskEdit139: TMaskEdit;
    MaskEdit149: TMaskEdit;
    Label107: TLabel;
    Label108: TLabel;
    Label109: TLabel;
    Label110: TLabel;
    MaskEdit120: TMaskEdit;
    MaskEdit130: TMaskEdit;
    MaskEdit140: TMaskEdit;
    MaskEdit150: TMaskEdit;
    SaveDialog2: TSaveDialog;
    procedure BitBtn3Click(Sender: TObject);
    procedure BitBtn1Click(Sender: TObject);
    procedure BitBtn2Click(Sender: TObject);
    procedure FormClose(Sender: TObject; var Action: TCloseAction);
    procedure FormShow(Sender: TObject);
    procedure BitBtn4Click(Sender: TObject);
    procedure BitBtn5Click(Sender: TObject);
    procedure MaskEdit1Change(Sender: TObject);
    procedure MaskEdit2Change(Sender: TObject);
    procedure MaskEdit12Change(Sender: TObject);
    procedure MaskEdit22Change(Sender: TObject);
    procedure MaskEdit4Change(Sender: TObject);
    procedure MaskEdit14Change(Sender: TObject);
    procedure MaskEdit32Change(Sender: TObject);
    procedure MaskEdit72Change(Sender: TObject);
    procedure MaskEdit112Change(Sender: TObject);
  private
    { Private declarations }
  public
    { Public declarations }
  end;

var
  DilgCnd1: TDilgCnd1;
  ndealw:   integer;

implementation

{$R *.DFM}

procedure TDilgCnd1.BitBtn3Click(Sender: TObject);
begin
  DilgCnd2.ShowModal;
end;

procedure TDilgCnd1.BitBtn5Click(Sender: TObject);
begin
  MaskEdit1.Text:='0';
  MaskEdit2.Text:='40';
  MaskEdit3.Text:='0';
  MaskEdit4.Text:='37';
  MaskEdit5.Text:='0';
  MaskEdit6.Text:='37';
  MaskEdit7.Text:='0';
  MaskEdit8.Text:='37';
  MaskEdit9.Text:='0';
  MaskEdit10.Text:='37';

  MaskEdit11.Text:='0';
  MaskEdit12.Text:='30';
  MaskEdit13.Text:='0';
  MaskEdit14.Text:='15';
  MaskEdit15.Text:='0';
  MaskEdit16.Text:='15';
  MaskEdit17.Text:='0';
  MaskEdit18.Text:='15';
  MaskEdit19.Text:='0';
  MaskEdit20.Text:='15';

  MaskEdit21.Text:='0';
  MaskEdit22.Text:='60';
  MaskEdit23.Text:='0';
  MaskEdit24.Text:='37';
  MaskEdit25.Text:='0';
  MaskEdit26.Text:='37';
  MaskEdit27.Text:='0';
  MaskEdit28.Text:='37';
  MaskEdit29.Text:='0';
  MaskEdit30.Text:='37';

  MaskEdit31.Text:='0';
  MaskEdit32.Text:='13';
  MaskEdit33.Text:='0';
  MaskEdit34.Text:='13';
  MaskEdit35.Text:='0';
  MaskEdit36.Text:='13';
  MaskEdit37.Text:='0';
  MaskEdit38.Text:='13';
  MaskEdit39.Text:='0';
  MaskEdit40.Text:='13';

  MaskEdit41.Text:='0';
  MaskEdit42.Text:='13';
  MaskEdit43.Text:='0';
  MaskEdit44.Text:='13';
  MaskEdit45.Text:='0';
  MaskEdit46.Text:='13';
  MaskEdit47.Text:='0';
  MaskEdit48.Text:='13';
  MaskEdit49.Text:='0';
  MaskEdit50.Text:='13';

  MaskEdit51.Text:='0';
  MaskEdit52.Text:='13';
  MaskEdit53.Text:='0';
  MaskEdit54.Text:='13';
  MaskEdit55.Text:='0';
  MaskEdit56.Text:='13';
  MaskEdit57.Text:='0';
  MaskEdit58.Text:='13';
  MaskEdit59.Text:='0';
  MaskEdit60.Text:='13';

  MaskEdit61.Text:='0';
  MaskEdit62.Text:='13';
  MaskEdit63.Text:='0';
  MaskEdit64.Text:='13';
  MaskEdit65.Text:='0';
  MaskEdit66.Text:='13';
  MaskEdit67.Text:='0';
  MaskEdit68.Text:='13';
  MaskEdit69.Text:='0';
  MaskEdit70.Text:='13';

  MaskEdit71.Text:='0';
  MaskEdit72.Text:='5';
  MaskEdit73.Text:='0';
  MaskEdit74.Text:='5';
  MaskEdit75.Text:='0';
  MaskEdit76.Text:='5';
  MaskEdit77.Text:='0';
  MaskEdit78.Text:='5';
  MaskEdit79.Text:='0';
  MaskEdit80.Text:='5';

  MaskEdit81.Text:='0';
  MaskEdit82.Text:='5';
  MaskEdit83.Text:='0';
  MaskEdit84.Text:='5';
  MaskEdit85.Text:='0';
  MaskEdit86.Text:='5';
  MaskEdit87.Text:='0';
  MaskEdit88.Text:='5';
  MaskEdit89.Text:='0';
  MaskEdit90.Text:='5';

  MaskEdit91.Text:='0';
  MaskEdit92.Text:='5';
  MaskEdit93.Text:='0';
  MaskEdit94.Text:='5';
  MaskEdit95.Text:='0';
  MaskEdit96.Text:='5';
  MaskEdit97.Text:='0';
  MaskEdit98.Text:='5';
  MaskEdit99.Text:='0';
  MaskEdit100.Text:='5';

  MaskEdit101.Text:='0';
  MaskEdit102.Text:='5';
  MaskEdit103.Text:='0';
  MaskEdit104.Text:='5';
  MaskEdit105.Text:='0';
  MaskEdit106.Text:='5';
  MaskEdit107.Text:='0';
  MaskEdit108.Text:='5';
  MaskEdit109.Text:='0';
  MaskEdit110.Text:='5';

  MaskEdit111.Text:='0';
  MaskEdit112.Text:='3';
  MaskEdit113.Text:='0';
  MaskEdit114.Text:='3';
  MaskEdit115.Text:='0';
  MaskEdit116.Text:='3';
  MaskEdit117.Text:='0';
  MaskEdit118.Text:='3';
  MaskEdit119.Text:='0';
  MaskEdit120.Text:='3';

  MaskEdit121.Text:='0';
  MaskEdit122.Text:='3';
  MaskEdit123.Text:='0';
  MaskEdit124.Text:='3';
  MaskEdit125.Text:='0';
  MaskEdit126.Text:='3';
  MaskEdit127.Text:='0';
  MaskEdit128.Text:='3';
  MaskEdit129.Text:='0';
  MaskEdit130.Text:='3';

  MaskEdit131.Text:='0';
  MaskEdit132.Text:='3';
  MaskEdit133.Text:='0';
  MaskEdit134.Text:='3';
  MaskEdit135.Text:='0';
  MaskEdit136.Text:='3';
  MaskEdit137.Text:='0';
  MaskEdit138.Text:='3';
  MaskEdit139.Text:='0';
  MaskEdit140.Text:='3';

  MaskEdit141.Text:='0';
  MaskEdit142.Text:='3';
  MaskEdit143.Text:='0';
  MaskEdit144.Text:='3';
  MaskEdit145.Text:='0';
  MaskEdit146.Text:='3';
  MaskEdit147.Text:='0';
  MaskEdit148.Text:='3';
  MaskEdit149.Text:='0';
  MaskEdit150.Text:='3';
end;

procedure TDilgCnd1.BitBtn1Click(Sender: TObject);
var
 b:          string;
 c:          string;
 extension:  string;
 err:        integer;

label  EXIT;
begin
 if DilgCnd1Type=1 then
 begin
   SaveDialog2.InitialDir:=OpenHandDialogPtr^.InitialDir;
   SaveDialog2.Options:=[ofPathMustExist,ofOverwritePrompt];
   if SaveDialog2.Execute  then
   begin
     ReturnFileName:=SaveDialog2.FileName;
     OpenHandDialogPtr^.InitialDir:='';
   end else
   goto EXIT;

   fileextension(ReturnFileName,b,c,extension);
   if UpperCase(extension)<>'.PBN'  then
   begin
     SoundEffect(6);
     StrPCopy(Mes,v280);
     Application.MessageBox(Mes,zError,MB_OK+MB_ICONSTOP);
     goto EXIT;
   end;
 end;

 ndealCnd  := SpinEdit1.Value;

 if MaskEdit1.Text=''   then  MaskEdit1.Text:='0';
 if MaskEdit2.Text=''   then  MaskEdit2.Text:='40';
 if MaskEdit3.Text=''   then  MaskEdit3.Text:='0';
 if MaskEdit4.Text=''   then  MaskEdit4.Text:='37';
 if MaskEdit5.Text=''   then  MaskEdit5.Text:='0';
 if MaskEdit6.Text=''   then  MaskEdit6.Text:='37';
 if MaskEdit7.Text=''   then  MaskEdit7.Text:='0';
 if MaskEdit8.Text=''   then  MaskEdit8.Text:='37';
 if MaskEdit9.Text=''   then  MaskEdit9.Text:='0';
 if MaskEdit10.Text=''  then  MaskEdit10.Text:='37';

 if MaskEdit11.Text=''  then  MaskEdit11.Text:='0';
 if MaskEdit12.Text=''  then  MaskEdit12.Text:='30';
 if MaskEdit13.Text=''  then  MaskEdit13.Text:='0';
 if MaskEdit14.Text=''  then  MaskEdit14.Text:='15';
 if MaskEdit15.Text=''  then  MaskEdit15.Text:='0';
 if MaskEdit16.Text=''  then  MaskEdit16.Text:='15';
 if MaskEdit17.Text=''  then  MaskEdit17.Text:='0';
 if MaskEdit18.Text=''  then  MaskEdit18.Text:='15';
 if MaskEdit19.Text=''  then  MaskEdit19.Text:='0';
 if MaskEdit20.Text=''  then  MaskEdit20.Text:='15';

 if MaskEdit21.Text=''  then  MaskEdit21.Text:='0';
 if MaskEdit22.Text=''  then  MaskEdit22.Text:='60';
 if MaskEdit23.Text=''  then  MaskEdit23.Text:='0';
 if MaskEdit24.Text=''  then  MaskEdit24.Text:='37';
 if MaskEdit25.Text=''  then  MaskEdit25.Text:='0';
 if MaskEdit26.Text=''  then  MaskEdit26.Text:='37';
 if MaskEdit27.Text=''  then  MaskEdit27.Text:='0';
 if MaskEdit28.Text=''  then  MaskEdit28.Text:='37';
 if MaskEdit29.Text=''  then  MaskEdit29.Text:='0';
 if MaskEdit30.Text=''  then  MaskEdit30.Text:='37';

 if MaskEdit31.Text=''  then  MaskEdit31.Text:='0';
 if MaskEdit32.Text=''  then  MaskEdit32.Text:='13';
 if MaskEdit33.Text=''  then  MaskEdit33.Text:='0';
 if MaskEdit34.Text=''  then  MaskEdit34.Text:='13';
 if MaskEdit35.Text=''  then  MaskEdit35.Text:='0';
 if MaskEdit36.Text=''  then  MaskEdit36.Text:='13';
 if MaskEdit37.Text=''  then  MaskEdit37.Text:='0';
 if MaskEdit38.Text=''  then  MaskEdit38.Text:='13';
 if MaskEdit39.Text=''  then  MaskEdit39.Text:='0';
 if MaskEdit40.Text=''  then  MaskEdit40.Text:='13';

 if MaskEdit41.Text=''  then  MaskEdit41.Text:='0';
 if MaskEdit42.Text=''  then  MaskEdit42.Text:='13';
 if MaskEdit43.Text=''  then  MaskEdit43.Text:='0';
 if MaskEdit44.Text=''  then  MaskEdit44.Text:='13';
 if MaskEdit45.Text=''  then  MaskEdit45.Text:='0';
 if MaskEdit46.Text=''  then  MaskEdit46.Text:='13';
 if MaskEdit47.Text=''  then  MaskEdit47.Text:='0';
 if MaskEdit48.Text=''  then  MaskEdit48.Text:='13';
 if MaskEdit49.Text=''  then  MaskEdit49.Text:='0';
 if MaskEdit50.Text=''  then  MaskEdit50.Text:='13';

 if MaskEdit51.Text=''  then  MaskEdit51.Text:='0';
 if MaskEdit52.Text=''  then  MaskEdit52.Text:='13';
 if MaskEdit53.Text=''  then  MaskEdit53.Text:='0';
 if MaskEdit54.Text=''  then  MaskEdit54.Text:='13';
 if MaskEdit55.Text=''  then  MaskEdit55.Text:='0';
 if MaskEdit56.Text=''  then  MaskEdit56.Text:='13';
 if MaskEdit57.Text=''  then  MaskEdit57.Text:='0';
 if MaskEdit58.Text=''  then  MaskEdit58.Text:='13';
 if MaskEdit59.Text=''  then  MaskEdit59.Text:='0';
 if MaskEdit60.Text=''  then  MaskEdit60.Text:='13';

 if MaskEdit61.Text=''  then  MaskEdit61.Text:='0';
 if MaskEdit62.Text=''  then  MaskEdit62.Text:='13';
 if MaskEdit63.Text=''  then  MaskEdit63.Text:='0';
 if MaskEdit64.Text=''  then  MaskEdit64.Text:='13';
 if MaskEdit65.Text=''  then  MaskEdit65.Text:='0';
 if MaskEdit66.Text=''  then  MaskEdit66.Text:='13';
 if MaskEdit67.Text=''  then  MaskEdit67.Text:='0';
 if MaskEdit68.Text=''  then  MaskEdit68.Text:='13';
 if MaskEdit69.Text=''  then  MaskEdit69.Text:='0';
 if MaskEdit70.Text=''  then  MaskEdit70.Text:='13';

 if MaskEdit71.Text=''  then  MaskEdit71.Text:='0';
 if MaskEdit72.Text=''  then  MaskEdit72.Text:='5';
 if MaskEdit73.Text=''  then  MaskEdit73.Text:='0';
 if MaskEdit74.Text=''  then  MaskEdit74.Text:='5';
 if MaskEdit75.Text=''  then  MaskEdit75.Text:='0';
 if MaskEdit76.Text=''  then  MaskEdit76.Text:='5';
 if MaskEdit77.Text=''  then  MaskEdit77.Text:='0';
 if MaskEdit78.Text=''  then  MaskEdit78.Text:='5';
 if MaskEdit79.Text=''  then  MaskEdit79.Text:='0';
 if MaskEdit80.Text=''  then  MaskEdit80.Text:='5';

 if MaskEdit81.Text=''  then  MaskEdit81.Text:='0';
 if MaskEdit82.Text=''  then  MaskEdit82.Text:='5';
 if MaskEdit83.Text=''  then  MaskEdit83.Text:='0';
 if MaskEdit84.Text=''  then  MaskEdit84.Text:='5';
 if MaskEdit85.Text=''  then  MaskEdit85.Text:='0';
 if MaskEdit86.Text=''  then  MaskEdit86.Text:='5';
 if MaskEdit87.Text=''  then  MaskEdit87.Text:='0';
 if MaskEdit88.Text=''  then  MaskEdit88.Text:='5';
 if MaskEdit89.Text=''  then  MaskEdit89.Text:='0';
 if MaskEdit90.Text=''  then  MaskEdit90.Text:='5';

 if MaskEdit91.Text=''  then  MaskEdit91.Text:='0';
 if MaskEdit92.Text=''  then  MaskEdit92.Text:='5';
 if MaskEdit93.Text=''  then  MaskEdit93.Text:='0';
 if MaskEdit94.Text=''  then  MaskEdit94.Text:='5';
 if MaskEdit95.Text=''  then  MaskEdit95.Text:='0';
 if MaskEdit96.Text=''  then  MaskEdit96.Text:='5';
 if MaskEdit97.Text=''  then  MaskEdit97.Text:='0';
 if MaskEdit98.Text=''  then  MaskEdit98.Text:='5';
 if MaskEdit99.Text=''  then  MaskEdit99.Text:='0';
 if MaskEdit100.Text='' then  MaskEdit100.Text:='5';

 if MaskEdit101.Text='' then  MaskEdit101.Text:='0';
 if MaskEdit102.Text='' then  MaskEdit102.Text:='5';
 if MaskEdit103.Text='' then  MaskEdit103.Text:='0';
 if MaskEdit104.Text='' then  MaskEdit104.Text:='5';
 if MaskEdit105.Text='' then  MaskEdit105.Text:='0';
 if MaskEdit106.Text='' then  MaskEdit106.Text:='5';
 if MaskEdit107.Text='' then  MaskEdit107.Text:='0';
 if MaskEdit108.Text='' then  MaskEdit108.Text:='5';
 if MaskEdit109.Text='' then  MaskEdit109.Text:='0';
 if MaskEdit110.Text='' then  MaskEdit110.Text:='5';

 if MaskEdit111.Text='' then  MaskEdit111.Text:='0';
 if MaskEdit112.Text='' then  MaskEdit112.Text:='3';
 if MaskEdit113.Text='' then  MaskEdit113.Text:='0';
 if MaskEdit114.Text='' then  MaskEdit114.Text:='3';
 if MaskEdit115.Text='' then  MaskEdit115.Text:='0';
 if MaskEdit116.Text='' then  MaskEdit116.Text:='3';
 if MaskEdit117.Text='' then  MaskEdit117.Text:='0';
 if MaskEdit118.Text='' then  MaskEdit118.Text:='3';
 if MaskEdit119.Text='' then  MaskEdit119.Text:='0';
 if MaskEdit120.Text='' then  MaskEdit120.Text:='3';

 if MaskEdit121.Text='' then  MaskEdit121.Text:='0';
 if MaskEdit122.Text='' then  MaskEdit122.Text:='3';
 if MaskEdit123.Text='' then  MaskEdit123.Text:='0';
 if MaskEdit124.Text='' then  MaskEdit124.Text:='3';
 if MaskEdit125.Text='' then  MaskEdit125.Text:='0';
 if MaskEdit126.Text='' then  MaskEdit126.Text:='3';
 if MaskEdit127.Text='' then  MaskEdit127.Text:='0';
 if MaskEdit128.Text='' then  MaskEdit128.Text:='3';
 if MaskEdit129.Text='' then  MaskEdit129.Text:='0';
 if MaskEdit130.Text='' then  MaskEdit130.Text:='3';

 if MaskEdit131.Text='' then  MaskEdit131.Text:='0';
 if MaskEdit132.Text='' then  MaskEdit132.Text:='3';
 if MaskEdit133.Text='' then  MaskEdit133.Text:='0';
 if MaskEdit134.Text='' then  MaskEdit134.Text:='3';
 if MaskEdit135.Text='' then  MaskEdit135.Text:='0';
 if MaskEdit136.Text='' then  MaskEdit136.Text:='3';
 if MaskEdit137.Text='' then  MaskEdit137.Text:='0';
 if MaskEdit138.Text='' then  MaskEdit138.Text:='3';
 if MaskEdit139.Text='' then  MaskEdit139.Text:='0';
 if MaskEdit140.Text='' then  MaskEdit140.Text:='3';

 if MaskEdit141.Text='' then  MaskEdit141.Text:='0';
 if MaskEdit142.Text='' then  MaskEdit142.Text:='3';
 if MaskEdit143.Text='' then  MaskEdit143.Text:='0';
 if MaskEdit144.Text='' then  MaskEdit144.Text:='3';
 if MaskEdit145.Text='' then  MaskEdit145.Text:='0';
 if MaskEdit146.Text='' then  MaskEdit146.Text:='3';
 if MaskEdit147.Text='' then  MaskEdit147.Text:='0';
 if MaskEdit148.Text='' then  MaskEdit148.Text:='3';
 if MaskEdit149.Text='' then  MaskEdit149.Text:='0';
 if MaskEdit150.Text='' then  MaskEdit150.Text:='3';

 Val(MaskEdit1.Text,   RHCPNSMN_, err);
 Val(MaskEdit2.Text,   RHCPNSMX_, err);
 Val(MaskEdit3.Text,   RHCPMN_[0], err);
 Val(MaskEdit4.Text,   RHCPMX_[0], err);
 Val(MaskEdit5.Text,   RHCPMN_[1], err);
 Val(MaskEdit6.Text,   RHCPMX_[1], err);
 Val(MaskEdit7.Text,   RHCPMN_[2], err);
 Val(MaskEdit8.Text,   RHCPMX_[2], err);
 Val(MaskEdit9.Text,   RHCPMN_[3], err);
 Val(MaskEdit10.Text,  RHCPMX_[3], err);

 Val(MaskEdit11.Text,  RDPNSMN_, err);
 Val(MaskEdit12.Text,  RDPNSMX_, err);
 Val(MaskEdit13.Text,  RDPMN_[0], err);
 Val(MaskEdit14.Text,  RDPMX_[0], err);
 Val(MaskEdit15.Text,  RDPMN_[1], err);
 Val(MaskEdit16.Text,  RDPMX_[1], err);
 Val(MaskEdit17.Text,  RDPMN_[2], err);
 Val(MaskEdit18.Text,  RDPMX_[2], err);
 Val(MaskEdit19.Text,  RDPMN_[3], err);
 Val(MaskEdit20.Text,  RDPMX_[3], err);

 Val(MaskEdit21.Text,  RTPNSMN_, err);
 Val(MaskEdit22.Text,  RTPNSMX_, err);
 Val(MaskEdit23.Text,  RTPMN_[0], err);
 Val(MaskEdit24.Text,  RTPMX_[0], err);
 Val(MaskEdit25.Text,  RTPMN_[1], err);
 Val(MaskEdit26.Text,  RTPMX_[1], err);
 Val(MaskEdit27.Text,  RTPMN_[2], err);
 Val(MaskEdit28.Text,  RTPMX_[2], err);
 Val(MaskEdit29.Text,  RTPMN_[3], err);
 Val(MaskEdit30.Text,  RTPMX_[3], err);

 Val(MaskEdit31.Text,  RSUITNSMN_[3], err);
 Val(MaskEdit32.Text,  RSUITNSMX_[3], err);
 Val(MaskEdit33.Text,  RSUITMN_[3,0], err);
 Val(MaskEdit34.Text,  RSUITMX_[3,0], err);
 Val(MaskEdit35.Text,  RSUITMN_[3,1], err);
 Val(MaskEdit36.Text,  RSUITMX_[3,1], err);
 Val(MaskEdit37.Text,  RSUITMN_[3,2], err);
 Val(MaskEdit38.Text,  RSUITMX_[3,2], err);
 Val(MaskEdit39.Text,  RSUITMN_[3,3], err);
 Val(MaskEdit40.Text,  RSUITMX_[3,3], err);

 Val(MaskEdit41.Text,  RSUITNSMN_[2], err);
 Val(MaskEdit42.Text,  RSUITNSMX_[2], err);
 Val(MaskEdit43.Text,  RSUITMN_[2,0], err);
 Val(MaskEdit44.Text,  RSUITMX_[2,0], err);
 Val(MaskEdit45.Text,  RSUITMN_[2,1], err);
 Val(MaskEdit46.Text,  RSUITMX_[2,1], err);
 Val(MaskEdit47.Text,  RSUITMN_[2,2], err);
 Val(MaskEdit48.Text,  RSUITMX_[2,2], err);
 Val(MaskEdit49.Text,  RSUITMN_[2,3], err);
 Val(MaskEdit50.Text,  RSUITMX_[2,3], err);

 Val(MaskEdit51.Text,  RSUITNSMN_[1], err);
 Val(MaskEdit52.Text,  RSUITNSMX_[1], err);
 Val(MaskEdit53.Text,  RSUITMN_[1,0], err);
 Val(MaskEdit54.Text,  RSUITMX_[1,0], err);
 Val(MaskEdit55.Text,  RSUITMN_[1,1], err);
 Val(MaskEdit56.Text,  RSUITMX_[1,1], err);
 Val(MaskEdit57.Text,  RSUITMN_[1,2], err);
 Val(MaskEdit58.Text,  RSUITMX_[1,2], err);
 Val(MaskEdit59.Text,  RSUITMN_[1,3], err);
 Val(MaskEdit60.Text,  RSUITMX_[1,3], err);

 Val(MaskEdit61.Text,  RSUITNSMN_[0], err);
 Val(MaskEdit62.Text,  RSUITNSMX_[0], err);
 Val(MaskEdit63.Text,  RSUITMN_[0,0], err);
 Val(MaskEdit64.Text,  RSUITMX_[0,0], err);
 Val(MaskEdit65.Text,  RSUITMN_[0,1], err);
 Val(MaskEdit66.Text,  RSUITMX_[0,1], err);
 Val(MaskEdit67.Text,  RSUITMN_[0,2], err);
 Val(MaskEdit68.Text,  RSUITMX_[0,2], err);
 Val(MaskEdit69.Text,  RSUITMN_[0,3], err);
 Val(MaskEdit70.Text,  RSUITMX_[0,3], err);

 Val(MaskEdit71.Text,  RHONORNSMN_[3], err);
 Val(MaskEdit72.Text,  RHONORNSMX_[3], err);
 Val(MaskEdit73.Text,  RHONORMN_[3,0], err);
 Val(MaskEdit74.Text,  RHONORMX_[3,0], err);
 Val(MaskEdit75.Text,  RHONORMN_[3,1], err);
 Val(MaskEdit76.Text,  RHONORMX_[3,1], err);
 Val(MaskEdit77.Text,  RHONORMN_[3,2], err);
 Val(MaskEdit78.Text,  RHONORMX_[3,2], err);
 Val(MaskEdit79.Text,  RHONORMN_[3,3], err);
 Val(MaskEdit80.Text,  RHONORMX_[3,3], err);

 Val(MaskEdit81.Text,  RHONORNSMN_[2], err);
 Val(MaskEdit82.Text,  RHONORNSMX_[2], err);
 Val(MaskEdit83.Text,  RHONORMN_[2,0], err);
 Val(MaskEdit84.Text,  RHONORMX_[2,0], err);
 Val(MaskEdit85.Text,  RHONORMN_[2,1], err);
 Val(MaskEdit86.Text,  RHONORMX_[2,1], err);
 Val(MaskEdit87.Text,  RHONORMN_[2,2], err);
 Val(MaskEdit88.Text,  RHONORMX_[2,2], err);
 Val(MaskEdit89.Text,  RHONORMN_[2,3], err);
 Val(MaskEdit90.Text,  RHONORMX_[2,3], err);

 Val(MaskEdit91.Text,  RHONORNSMN_[1], err);
 Val(MaskEdit92.Text,  RHONORNSMX_[1], err);
 Val(MaskEdit93.Text,  RHONORMN_[1,0], err);
 Val(MaskEdit94.Text,  RHONORMX_[1,0], err);
 Val(MaskEdit95.Text,  RHONORMN_[1,1], err);
 Val(MaskEdit96.Text,  RHONORMX_[1,1], err);
 Val(MaskEdit97.Text,  RHONORMN_[1,2], err);
 Val(MaskEdit98.Text,  RHONORMX_[1,2], err);
 Val(MaskEdit99.Text,  RHONORMN_[1,3], err);
 Val(MaskEdit100.Text, RHONORMX_[1,3], err);

 Val(MaskEdit101.Text, RHONORNSMN_[0], err);
 Val(MaskEdit102.Text, RHONORNSMX_[0], err);
 Val(MaskEdit103.Text, RHONORMN_[0,0], err);
 Val(MaskEdit104.Text, RHONORMX_[0,0], err);
 Val(MaskEdit105.Text, RHONORMN_[0,1], err);
 Val(MaskEdit106.Text, RHONORMX_[0,1], err);
 Val(MaskEdit107.Text, RHONORMN_[0,2], err);
 Val(MaskEdit108.Text, RHONORMX_[0,2], err);
 Val(MaskEdit109.Text, RHONORMN_[0,3], err);
 Val(MaskEdit110.Text, RHONORMX_[0,3], err);

 Val(MaskEdit111.Text, RTHONORNSMN_[3], err);
 Val(MaskEdit112.Text, RTHONORNSMX_[3], err);
 Val(MaskEdit113.Text, RTHONORMN_[3,0], err);
 Val(MaskEdit114.Text, RTHONORMX_[3,0], err);
 Val(MaskEdit115.Text, RTHONORMN_[3,1], err);
 Val(MaskEdit116.Text, RTHONORMX_[3,1], err);
 Val(MaskEdit117.Text, RTHONORMN_[3,2], err);
 Val(MaskEdit118.Text, RTHONORMX_[3,2], err);
 Val(MaskEdit119.Text, RTHONORMN_[3,3], err);
 Val(MaskEdit120.Text, RTHONORMX_[3,3], err);

 Val(MaskEdit121.Text, RTHONORNSMN_[2], err);
 Val(MaskEdit122.Text, RTHONORNSMX_[2], err);
 Val(MaskEdit123.Text, RTHONORMN_[2,0], err);
 Val(MaskEdit124.Text, RTHONORMX_[2,0], err);
 Val(MaskEdit125.Text, RTHONORMN_[2,1], err);
 Val(MaskEdit126.Text, RTHONORMX_[2,1], err);
 Val(MaskEdit127.Text, RTHONORMN_[2,2], err);
 Val(MaskEdit128.Text, RTHONORMX_[2,2], err);
 Val(MaskEdit129.Text, RTHONORMN_[2,3], err);
 Val(MaskEdit130.Text, RTHONORMX_[2,3], err);

 Val(MaskEdit131.Text, RTHONORNSMN_[1], err);
 Val(MaskEdit132.Text, RTHONORNSMX_[1], err);
 Val(MaskEdit133.Text, RTHONORMN_[1,0], err);
 Val(MaskEdit134.Text, RTHONORMX_[1,0], err);
 Val(MaskEdit135.Text, RTHONORMN_[1,1], err);
 Val(MaskEdit136.Text, RTHONORMX_[1,1], err);
 Val(MaskEdit137.Text, RTHONORMN_[1,2], err);
 Val(MaskEdit138.Text, RTHONORMX_[1,2], err);
 Val(MaskEdit139.Text, RTHONORMN_[1,3], err);
 Val(MaskEdit140.Text, RTHONORMX_[1,3], err);

 Val(MaskEdit141.Text, RTHONORNSMN_[0], err);
 Val(MaskEdit142.Text, RTHONORNSMX_[0], err);
 Val(MaskEdit143.Text, RTHONORMN_[0,0], err);
 Val(MaskEdit144.Text, RTHONORMX_[0,0], err);
 Val(MaskEdit145.Text, RTHONORMN_[0,1], err);
 Val(MaskEdit146.Text, RTHONORMX_[0,1], err);
 Val(MaskEdit147.Text, RTHONORMN_[0,2], err);
 Val(MaskEdit148.Text, RTHONORMX_[0,2], err);
 Val(MaskEdit149.Text, RTHONORMN_[0,3], err);
 Val(MaskEdit150.Text, RTHONORMX_[0,3], err);

 dealer_side   := DilgCnd2.RadioGroup1.ItemIndex;
 limitd        := DilgCnd2.RadioGroup2.ItemIndex;
 vulnerableside:= DilgCnd2.RadioGroup3.ItemIndex;
 rseedauto     := DilgCnd2.RadioButton1.Checked;
 rseedchar     := DilgCnd2.Edit1.Text;

 if dealer_side=0 then  dealer_side:=4
                  else  dealer_side:=dealer_side-1;
 if vulnerableside=0  then  vulnerableside:=4
                      else  vulnerableside:=vulnerableside-1;
 if limitd=0  then  limitd:=4000  else
 if limitd=1  then  limitd:=40000 else  limitd:=400000;
 if rseedauto then
 begin
   getrseed(rseed1, rseed2, rseed)
 end else
 begin
   val(rseedchar,rseed,err);
   rseed1:=rseed shr 15;
   rseed2:=rseed and $7FFF;
 end;

 Dialog1OK := True;
 Close;

 EXIT:
end;

procedure TDilgCnd1.BitBtn2Click(Sender: TObject);
begin
 Close;
end;

procedure TDilgCnd1.FormClose(Sender: TObject; var Action: TCloseAction);
var
  a:   string;
label  EXIT;
begin
 if Dialog1OK then  goto EXIT;

 SpinEdit1.Value :=ndealw;

 DilgCnd2.RadioGroup1.ItemIndex:=dealer_side;
 DilgCnd2.RadioGroup2.ItemIndex:=limitd;
 DilgCnd2.RadioGroup3.ItemIndex:=vulnerableside;
 DilgCnd2.RadioButton1.Checked :=rseedauto;
 DilgCnd2.Edit1.Text:=rseedchar;
 if rseedauto then DilgCnd2.Edit1.Enabled:=False
              else DilgCnd2.Edit1.Enabled:=True;

 a:=IntToStr(RHCPNSMN_) ; MaskEdit1.Text:=a;
 a:=IntToStr(RHCPNSMX_) ; MaskEdit2.Text:=a;
 a:=IntToStr(RHCPMN_[0]); MaskEdit3.Text:=a;
 a:=IntToStr(RHCPMX_[0]); MaskEdit4.Text:=a;
 a:=IntToStr(RHCPMN_[1]); MaskEdit5.Text:=a;
 a:=IntToStr(RHCPMX_[1]); MaskEdit6.Text:=a;
 a:=IntToStr(RHCPMN_[2]); MaskEdit7.Text:=a;
 a:=IntToStr(RHCPMX_[2]); MaskEdit8.Text:=a;
 a:=IntToStr(RHCPMN_[3]); MaskEdit9.Text:=a;
 a:=IntToStr(RHCPMX_[3]); MaskEdit10.Text:=a;

 a:=IntToStr(RDPNSMN_) ; MaskEdit11.Text:=a;
 a:=IntToStr(RDPNSMX_) ; MaskEdit12.Text:=a;
 a:=IntToStr(RDPMN_[0]); MaskEdit13.Text:=a;
 a:=IntToStr(RDPMX_[0]); MaskEdit14.Text:=a;
 a:=IntToStr(RDPMN_[1]); MaskEdit15.Text:=a;
 a:=IntToStr(RDPMX_[1]); MaskEdit16.Text:=a;
 a:=IntToStr(RDPMN_[2]); MaskEdit17.Text:=a;
 a:=IntToStr(RDPMX_[2]); MaskEdit18.Text:=a;
 a:=IntToStr(RDPMN_[3]); MaskEdit19.Text:=a;
 a:=IntToStr(RDPMX_[3]); MaskEdit20.Text:=a;

 a:=IntToStr(RTPNSMN_) ; MaskEdit21.Text:=a;
 a:=IntToStr(RTPNSMX_) ; MaskEdit22.Text:=a;
 a:=IntToStr(RTPMN_[0]); MaskEdit23.Text:=a;
 a:=IntToStr(RTPMX_[0]); MaskEdit24.Text:=a;
 a:=IntToStr(RTPMN_[1]); MaskEdit25.Text:=a;
 a:=IntToStr(RTPMX_[1]); MaskEdit26.Text:=a;
 a:=IntToStr(RTPMN_[2]); MaskEdit27.Text:=a;
 a:=IntToStr(RTPMX_[2]); MaskEdit28.Text:=a;
 a:=IntToStr(RTPMN_[3]); MaskEdit29.Text:=a;
 a:=IntToStr(RTPMX_[3]); MaskEdit30.Text:=a;

 a:=IntToStr(RSUITNSMN_[3]); MaskEdit31.Text:=a;
 a:=IntToStr(RSUITNSMX_[3]); MaskEdit32.Text:=a;
 a:=IntToStr(RSUITMN_[3,0]); MaskEdit33.Text:=a;
 a:=IntToStr(RSUITMX_[3,0]); MaskEdit34.Text:=a;
 a:=IntToStr(RSUITMN_[3,1]); MaskEdit35.Text:=a;
 a:=IntToStr(RSUITMX_[3,1]); MaskEdit36.Text:=a;
 a:=IntToStr(RSUITMN_[3,2]); MaskEdit37.Text:=a;
 a:=IntToStr(RSUITMX_[3,2]); MaskEdit38.Text:=a;
 a:=IntToStr(RSUITMN_[3,3]); MaskEdit39.Text:=a;
 a:=IntToStr(RSUITMX_[3,3]); MaskEdit40.Text:=a;

 a:=IntToStr(RSUITNSMN_[2]); MaskEdit41.Text:=a;
 a:=IntToStr(RSUITNSMX_[2]); MaskEdit42.Text:=a;
 a:=IntToStr(RSUITMN_[2,0]); MaskEdit43.Text:=a;
 a:=IntToStr(RSUITMX_[2,0]); MaskEdit44.Text:=a;
 a:=IntToStr(RSUITMN_[2,1]); MaskEdit45.Text:=a;
 a:=IntToStr(RSUITMX_[2,1]); MaskEdit46.Text:=a;
 a:=IntToStr(RSUITMN_[2,2]); MaskEdit47.Text:=a;
 a:=IntToStr(RSUITMX_[2,2]); MaskEdit48.Text:=a;
 a:=IntToStr(RSUITMN_[2,3]); MaskEdit49.Text:=a;
 a:=IntToStr(RSUITMX_[2,3]); MaskEdit50.Text:=a;

 a:=IntToStr(RSUITNSMN_[1]); MaskEdit51.Text:=a;
 a:=IntToStr(RSUITNSMX_[1]); MaskEdit52.Text:=a;
 a:=IntToStr(RSUITMN_[1,0]); MaskEdit53.Text:=a;
 a:=IntToStr(RSUITMX_[1,0]); MaskEdit54.Text:=a;
 a:=IntToStr(RSUITMN_[1,1]); MaskEdit55.Text:=a;
 a:=IntToStr(RSUITMX_[1,1]); MaskEdit56.Text:=a;
 a:=IntToStr(RSUITMN_[1,2]); MaskEdit57.Text:=a;
 a:=IntToStr(RSUITMX_[1,2]); MaskEdit58.Text:=a;
 a:=IntToStr(RSUITMN_[1,3]); MaskEdit59.Text:=a;
 a:=IntToStr(RSUITMX_[1,3]); MaskEdit60.Text:=a;

 a:=IntToStr(RSUITNSMN_[0]); MaskEdit61.Text:=a;
 a:=IntToStr(RSUITNSMX_[0]); MaskEdit62.Text:=a;
 a:=IntToStr(RSUITMN_[0,0]); MaskEdit63.Text:=a;
 a:=IntToStr(RSUITMX_[0,0]); MaskEdit64.Text:=a;
 a:=IntToStr(RSUITMN_[0,1]); MaskEdit65.Text:=a;
 a:=IntToStr(RSUITMX_[0,1]); MaskEdit66.Text:=a;
 a:=IntToStr(RSUITMN_[0,2]); MaskEdit67.Text:=a;
 a:=IntToStr(RSUITMX_[0,2]); MaskEdit68.Text:=a;
 a:=IntToStr(RSUITMN_[0,3]); MaskEdit69.Text:=a;
 a:=IntToStr(RSUITMX_[0,3]); MaskEdit70.Text:=a;

 a:=IntToStr(RHONORNSMN_[3]); MaskEdit71.Text:=a;
 a:=IntToStr(RHONORNSMX_[3]); MaskEdit72.Text:=a;
 a:=IntToStr(RHONORMN_[3,0]); MaskEdit73.Text:=a;
 a:=IntToStr(RHONORMX_[3,0]); MaskEdit74.Text:=a;
 a:=IntToStr(RHONORMN_[3,1]); MaskEdit75.Text:=a;
 a:=IntToStr(RHONORMX_[3,1]); MaskEdit76.Text:=a;
 a:=IntToStr(RHONORMN_[3,2]); MaskEdit77.Text:=a;
 a:=IntToStr(RHONORMX_[3,2]); MaskEdit78.Text:=a;
 a:=IntToStr(RHONORMN_[3,3]); MaskEdit79.Text:=a;
 a:=IntToStr(RHONORMX_[3,3]); MaskEdit80.Text:=a;

 a:=IntToStr(RHONORNSMN_[2]); MaskEdit81.Text:=a;
 a:=IntToStr(RHONORNSMX_[2]); MaskEdit82.Text:=a;
 a:=IntToStr(RHONORMN_[2,0]); MaskEdit83.Text:=a;
 a:=IntToStr(RHONORMX_[2,0]); MaskEdit84.Text:=a;
 a:=IntToStr(RHONORMN_[2,1]); MaskEdit85.Text:=a;
 a:=IntToStr(RHONORMX_[2,1]); MaskEdit86.Text:=a;
 a:=IntToStr(RHONORMN_[2,2]); MaskEdit87.Text:=a;
 a:=IntToStr(RHONORMX_[2,2]); MaskEdit88.Text:=a;
 a:=IntToStr(RHONORMN_[2,3]); MaskEdit89.Text:=a;
 a:=IntToStr(RHONORMX_[2,3]); MaskEdit90.Text:=a;

 a:=IntToStr(RHONORNSMN_[1]); MaskEdit91.Text:=a;
 a:=IntToStr(RHONORNSMX_[1]); MaskEdit92.Text:=a;
 a:=IntToStr(RHONORMN_[1,0]); MaskEdit93.Text:=a;
 a:=IntToStr(RHONORMX_[1,0]); MaskEdit94.Text:=a;
 a:=IntToStr(RHONORMN_[1,1]); MaskEdit95.Text:=a;
 a:=IntToStr(RHONORMX_[1,1]); MaskEdit96.Text:=a;
 a:=IntToStr(RHONORMN_[1,2]); MaskEdit97.Text:=a;
 a:=IntToStr(RHONORMX_[1,2]); MaskEdit98.Text:=a;
 a:=IntToStr(RHONORMN_[1,3]); MaskEdit99.Text:=a;
 a:=IntToStr(RHONORMX_[1,3]); MaskEdit100.Text:=a;

 a:=IntToStr(RHONORNSMN_[0]); MaskEdit101.Text:=a;
 a:=IntToStr(RHONORNSMX_[0]); MaskEdit102.Text:=a;
 a:=IntToStr(RHONORMN_[0,0]); MaskEdit103.Text:=a;
 a:=IntToStr(RHONORMX_[0,0]); MaskEdit104.Text:=a;
 a:=IntToStr(RHONORMN_[0,1]); MaskEdit105.Text:=a;
 a:=IntToStr(RHONORMX_[0,1]); MaskEdit106.Text:=a;
 a:=IntToStr(RHONORMN_[0,2]); MaskEdit107.Text:=a;
 a:=IntToStr(RHONORMX_[0,2]); MaskEdit108.Text:=a;
 a:=IntToStr(RHONORMN_[0,3]); MaskEdit109.Text:=a;
 a:=IntToStr(RHONORMX_[0,3]); MaskEdit110.Text:=a;

 a:=IntToStr(RTHONORNSMN_[3]); MaskEdit111.Text:=a;
 a:=IntToStr(RTHONORNSMX_[3]); MaskEdit112.Text:=a;
 a:=IntToStr(RTHONORMN_[3,0]); MaskEdit113.Text:=a;
 a:=IntToStr(RTHONORMX_[3,0]); MaskEdit114.Text:=a;
 a:=IntToStr(RTHONORMN_[3,1]); MaskEdit115.Text:=a;
 a:=IntToStr(RTHONORMX_[3,1]); MaskEdit116.Text:=a;
 a:=IntToStr(RTHONORMN_[3,2]); MaskEdit117.Text:=a;
 a:=IntToStr(RTHONORMX_[3,2]); MaskEdit118.Text:=a;
 a:=IntToStr(RTHONORMN_[3,3]); MaskEdit119.Text:=a;
 a:=IntToStr(RTHONORMX_[3,3]); MaskEdit120.Text:=a;

 a:=IntToStr(RTHONORNSMN_[2]); MaskEdit121.Text:=a;
 a:=IntToStr(RTHONORNSMX_[2]); MaskEdit122.Text:=a;
 a:=IntToStr(RTHONORMN_[2,0]); MaskEdit123.Text:=a;
 a:=IntToStr(RTHONORMX_[2,0]); MaskEdit124.Text:=a;
 a:=IntToStr(RTHONORMN_[2,1]); MaskEdit125.Text:=a;
 a:=IntToStr(RTHONORMX_[2,1]); MaskEdit126.Text:=a;
 a:=IntToStr(RTHONORMN_[2,2]); MaskEdit127.Text:=a;
 a:=IntToStr(RTHONORMX_[2,2]); MaskEdit128.Text:=a;
 a:=IntToStr(RTHONORMN_[2,3]); MaskEdit129.Text:=a;
 a:=IntToStr(RTHONORMX_[2,3]); MaskEdit130.Text:=a;

 a:=IntToStr(RTHONORNSMN_[1]); MaskEdit131.Text:=a;
 a:=IntToStr(RTHONORNSMX_[1]); MaskEdit132.Text:=a;
 a:=IntToStr(RTHONORMN_[1,0]); MaskEdit133.Text:=a;
 a:=IntToStr(RTHONORMX_[1,0]); MaskEdit134.Text:=a;
 a:=IntToStr(RTHONORMN_[1,1]); MaskEdit135.Text:=a;
 a:=IntToStr(RTHONORMX_[1,1]); MaskEdit136.Text:=a;
 a:=IntToStr(RTHONORMN_[1,2]); MaskEdit137.Text:=a;
 a:=IntToStr(RTHONORMX_[1,2]); MaskEdit138.Text:=a;
 a:=IntToStr(RTHONORMN_[1,3]); MaskEdit139.Text:=a;
 a:=IntToStr(RTHONORMX_[1,3]); MaskEdit140.Text:=a;

 a:=IntToStr(RTHONORNSMN_[0]); MaskEdit141.Text:=a;
 a:=IntToStr(RTHONORNSMX_[0]); MaskEdit142.Text:=a;
 a:=IntToStr(RTHONORMN_[0,0]); MaskEdit143.Text:=a;
 a:=IntToStr(RTHONORMX_[0,0]); MaskEdit144.Text:=a;
 a:=IntToStr(RTHONORMN_[0,1]); MaskEdit145.Text:=a;
 a:=IntToStr(RTHONORMX_[0,1]); MaskEdit146.Text:=a;
 a:=IntToStr(RTHONORMN_[0,2]); MaskEdit147.Text:=a;
 a:=IntToStr(RTHONORMX_[0,2]); MaskEdit148.Text:=a;
 a:=IntToStr(RTHONORMN_[0,3]); MaskEdit149.Text:=a;
 a:=IntToStr(RTHONORMX_[0,3]); MaskEdit150.Text:=a;

 EXIT:
end;

procedure TDilgCnd1.FormShow(Sender: TObject);
var
  err:   integer;
begin
 Dialog1OK := False;

 Label18.Font.Name  :=StandardFontName;
 Label18.Font.Height:=StandardFontHeight;
 Label18.Caption    :=v120;
 Label19.Font.Name  :=StandardFontName;
 Label19.Font.Height:=StandardFontHeight;
 Label19.Caption    :=v121;

 LbNS.Caption:=SymSidechr[SymbolNo,0]+'+'+SymSidechr[SymbolNo,1];
 LbNorth.Caption:=SymSidechr[SymbolNo,0];
 LbSouth.Caption:=SymSidechr[SymbolNo,1];
 LbEast.Caption :=SymSidechr[SymbolNo,2];
 LbWest.Caption :=SymSidechr[SymbolNo,3];

 ndealw    := SpinEdit1.Value;
 if (DilgCnd1Type=0) and (ndealw>32) then  SpinEdit1.Value:=32;
 if  DilgCnd1Type=0  then
 begin
   SpinEdit1.MaxValue:=32;
   SpinEdit1.MaxLength:=2;
   SpinEdit1.Width:=44;
   SpinEdit1.Left:=202;
   Label1.Caption:='Number of &Boards (1-32):';
 end else
 begin
   SpinEdit1.MaxValue:=9999;
   SpinEdit1.MaxLength:=4;
   SpinEdit1.Width:=60;
   SpinEdit1.Left:=220;
   Label1.Caption:='Number of &Boards (1-9999):';
 end;

 dealer_side   := DilgCnd2.RadioGroup1.ItemIndex;
 limitd        := DilgCnd2.RadioGroup2.ItemIndex;
 vulnerableside:= DilgCnd2.RadioGroup3.ItemIndex;
 rseedauto     := DilgCnd2.RadioButton1.Checked;
 rseedchar     := DilgCnd2.Edit1.Text;

 Val(MaskEdit1.Text,   RHCPNSMN_, err);
 Val(MaskEdit2.Text,   RHCPNSMX_, err);
 Val(MaskEdit3.Text,   RHCPMN_[0], err);
 Val(MaskEdit4.Text,   RHCPMX_[0], err);
 Val(MaskEdit5.Text,   RHCPMN_[1], err);
 Val(MaskEdit6.Text,   RHCPMX_[1], err);
 Val(MaskEdit7.Text,   RHCPMN_[2], err);
 Val(MaskEdit8.Text,   RHCPMX_[2], err);
 Val(MaskEdit9.Text,   RHCPMN_[3], err);
 Val(MaskEdit10.Text,  RHCPMX_[3], err);

 Val(MaskEdit11.Text,  RDPNSMN_, err);
 Val(MaskEdit12.Text,  RDPNSMX_, err);
 Val(MaskEdit13.Text,  RDPMN_[0], err);
 Val(MaskEdit14.Text,  RDPMX_[0], err);
 Val(MaskEdit15.Text,  RDPMN_[1], err);
 Val(MaskEdit16.Text,  RDPMX_[1], err);
 Val(MaskEdit17.Text,  RDPMN_[2], err);
 Val(MaskEdit18.Text,  RDPMX_[2], err);
 Val(MaskEdit19.Text,  RDPMN_[3], err);
 Val(MaskEdit20.Text,  RDPMX_[3], err);

 Val(MaskEdit21.Text,  RTPNSMN_, err);
 Val(MaskEdit22.Text,  RTPNSMX_, err);
 Val(MaskEdit23.Text,  RTPMN_[0], err);
 Val(MaskEdit24.Text,  RTPMX_[0], err);
 Val(MaskEdit25.Text,  RTPMN_[1], err);
 Val(MaskEdit26.Text,  RTPMX_[1], err);
 Val(MaskEdit27.Text,  RTPMN_[2], err);
 Val(MaskEdit28.Text,  RTPMX_[2], err);
 Val(MaskEdit29.Text,  RTPMN_[3], err);
 Val(MaskEdit30.Text,  RTPMX_[3], err);

 Val(MaskEdit31.Text,  RSUITNSMN_[3], err);
 Val(MaskEdit32.Text,  RSUITNSMX_[3], err);
 Val(MaskEdit33.Text,  RSUITMN_[3,0], err);
 Val(MaskEdit34.Text,  RSUITMX_[3,0], err);
 Val(MaskEdit35.Text,  RSUITMN_[3,1], err);
 Val(MaskEdit36.Text,  RSUITMX_[3,1], err);
 Val(MaskEdit37.Text,  RSUITMN_[3,2], err);
 Val(MaskEdit38.Text,  RSUITMX_[3,2], err);
 Val(MaskEdit39.Text,  RSUITMN_[3,3], err);
 Val(MaskEdit40.Text,  RSUITMX_[3,3], err);

 Val(MaskEdit41.Text,  RSUITNSMN_[2], err);
 Val(MaskEdit42.Text,  RSUITNSMX_[2], err);
 Val(MaskEdit43.Text,  RSUITMN_[2,0], err);
 Val(MaskEdit44.Text,  RSUITMX_[2,0], err);
 Val(MaskEdit45.Text,  RSUITMN_[2,1], err);
 Val(MaskEdit46.Text,  RSUITMX_[2,1], err);
 Val(MaskEdit47.Text,  RSUITMN_[2,2], err);
 Val(MaskEdit48.Text,  RSUITMX_[2,2], err);
 Val(MaskEdit49.Text,  RSUITMN_[2,3], err);
 Val(MaskEdit50.Text,  RSUITMX_[2,3], err);

 Val(MaskEdit51.Text,  RSUITNSMN_[1], err);
 Val(MaskEdit52.Text,  RSUITNSMX_[1], err);
 Val(MaskEdit53.Text,  RSUITMN_[1,0], err);
 Val(MaskEdit54.Text,  RSUITMX_[1,0], err);
 Val(MaskEdit55.Text,  RSUITMN_[1,1], err);
 Val(MaskEdit56.Text,  RSUITMX_[1,1], err);
 Val(MaskEdit57.Text,  RSUITMN_[1,2], err);
 Val(MaskEdit58.Text,  RSUITMX_[1,2], err);
 Val(MaskEdit59.Text,  RSUITMN_[1,3], err);
 Val(MaskEdit60.Text,  RSUITMX_[1,3], err);

 Val(MaskEdit61.Text,  RSUITNSMN_[0], err);
 Val(MaskEdit62.Text,  RSUITNSMX_[0], err);
 Val(MaskEdit63.Text,  RSUITMN_[0,0], err);
 Val(MaskEdit64.Text,  RSUITMX_[0,0], err);
 Val(MaskEdit65.Text,  RSUITMN_[0,1], err);
 Val(MaskEdit66.Text,  RSUITMX_[0,1], err);
 Val(MaskEdit67.Text,  RSUITMN_[0,2], err);
 Val(MaskEdit68.Text,  RSUITMX_[0,2], err);
 Val(MaskEdit69.Text,  RSUITMN_[0,3], err);
 Val(MaskEdit70.Text,  RSUITMX_[0,3], err);

 Val(MaskEdit71.Text,  RHONORNSMN_[3], err);
 Val(MaskEdit72.Text,  RHONORNSMX_[3], err);
 Val(MaskEdit73.Text,  RHONORMN_[3,0], err);
 Val(MaskEdit74.Text,  RHONORMX_[3,0], err);
 Val(MaskEdit75.Text,  RHONORMN_[3,1], err);
 Val(MaskEdit76.Text,  RHONORMX_[3,1], err);
 Val(MaskEdit77.Text,  RHONORMN_[3,2], err);
 Val(MaskEdit78.Text,  RHONORMX_[3,2], err);
 Val(MaskEdit79.Text,  RHONORMN_[3,3], err);
 Val(MaskEdit80.Text,  RHONORMX_[3,3], err);

 Val(MaskEdit81.Text,  RHONORNSMN_[2], err);
 Val(MaskEdit82.Text,  RHONORNSMX_[2], err);
 Val(MaskEdit83.Text,  RHONORMN_[2,0], err);
 Val(MaskEdit84.Text,  RHONORMX_[2,0], err);
 Val(MaskEdit85.Text,  RHONORMN_[2,1], err);
 Val(MaskEdit86.Text,  RHONORMX_[2,1], err);
 Val(MaskEdit87.Text,  RHONORMN_[2,2], err);
 Val(MaskEdit88.Text,  RHONORMX_[2,2], err);
 Val(MaskEdit89.Text,  RHONORMN_[2,3], err);
 Val(MaskEdit90.Text,  RHONORMX_[2,3], err);

 Val(MaskEdit91.Text,  RHONORNSMN_[1], err);
 Val(MaskEdit92.Text,  RHONORNSMX_[1], err);
 Val(MaskEdit93.Text,  RHONORMN_[1,0], err);
 Val(MaskEdit94.Text,  RHONORMX_[1,0], err);
 Val(MaskEdit95.Text,  RHONORMN_[1,1], err);
 Val(MaskEdit96.Text,  RHONORMX_[1,1], err);
 Val(MaskEdit97.Text,  RHONORMN_[1,2], err);
 Val(MaskEdit98.Text,  RHONORMX_[1,2], err);
 Val(MaskEdit99.Text,  RHONORMN_[1,3], err);
 Val(MaskEdit100.Text, RHONORMX_[1,3], err);

 Val(MaskEdit101.Text, RHONORNSMN_[0], err);
 Val(MaskEdit102.Text, RHONORNSMX_[0], err);
 Val(MaskEdit103.Text, RHONORMN_[0,0], err);
 Val(MaskEdit104.Text, RHONORMX_[0,0], err);
 Val(MaskEdit105.Text, RHONORMN_[0,1], err);
 Val(MaskEdit106.Text, RHONORMX_[0,1], err);
 Val(MaskEdit107.Text, RHONORMN_[0,2], err);
 Val(MaskEdit108.Text, RHONORMX_[0,2], err);
 Val(MaskEdit109.Text, RHONORMN_[0,3], err);
 Val(MaskEdit110.Text, RHONORMX_[0,3], err);

 Val(MaskEdit111.Text, RTHONORNSMN_[3], err);
 Val(MaskEdit112.Text, RTHONORNSMX_[3], err);
 Val(MaskEdit113.Text, RTHONORMN_[3,0], err);
 Val(MaskEdit114.Text, RTHONORMX_[3,0], err);
 Val(MaskEdit115.Text, RTHONORMN_[3,1], err);
 Val(MaskEdit116.Text, RTHONORMX_[3,1], err);
 Val(MaskEdit117.Text, RTHONORMN_[3,2], err);
 Val(MaskEdit118.Text, RTHONORMX_[3,2], err);
 Val(MaskEdit119.Text, RTHONORMN_[3,3], err);
 Val(MaskEdit120.Text, RTHONORMX_[3,3], err);

 Val(MaskEdit121.Text, RTHONORNSMN_[2], err);
 Val(MaskEdit122.Text, RTHONORNSMX_[2], err);
 Val(MaskEdit123.Text, RTHONORMN_[2,0], err);
 Val(MaskEdit124.Text, RTHONORMX_[2,0], err);
 Val(MaskEdit125.Text, RTHONORMN_[2,1], err);
 Val(MaskEdit126.Text, RTHONORMX_[2,1], err);
 Val(MaskEdit127.Text, RTHONORMN_[2,2], err);
 Val(MaskEdit128.Text, RTHONORMX_[2,2], err);
 Val(MaskEdit129.Text, RTHONORMN_[2,3], err);
 Val(MaskEdit130.Text, RTHONORMX_[2,3], err);

 Val(MaskEdit131.Text, RTHONORNSMN_[1], err);
 Val(MaskEdit132.Text, RTHONORNSMX_[1], err);
 Val(MaskEdit133.Text, RTHONORMN_[1,0], err);
 Val(MaskEdit134.Text, RTHONORMX_[1,0], err);
 Val(MaskEdit135.Text, RTHONORMN_[1,1], err);
 Val(MaskEdit136.Text, RTHONORMX_[1,1], err);
 Val(MaskEdit137.Text, RTHONORMN_[1,2], err);
 Val(MaskEdit138.Text, RTHONORMX_[1,2], err);
 Val(MaskEdit139.Text, RTHONORMN_[1,3], err);
 Val(MaskEdit140.Text, RTHONORMX_[1,3], err);

 Val(MaskEdit141.Text, RTHONORNSMN_[0], err);
 Val(MaskEdit142.Text, RTHONORNSMX_[0], err);
 Val(MaskEdit143.Text, RTHONORMN_[0,0], err);
 Val(MaskEdit144.Text, RTHONORMX_[0,0], err);
 Val(MaskEdit145.Text, RTHONORMN_[0,1], err);
 Val(MaskEdit146.Text, RTHONORMX_[0,1], err);
 Val(MaskEdit147.Text, RTHONORMN_[0,2], err);
 Val(MaskEdit148.Text, RTHONORMX_[0,2], err);
 Val(MaskEdit149.Text, RTHONORMN_[0,3], err);
 Val(MaskEdit150.Text, RTHONORMX_[0,3], err);
end;

procedure TDilgCnd1.BitBtn4Click(Sender: TObject);
begin
 if po <> nil then
   HtmlHelp(0,PChar(HTMLHelpFile+'::/mb0050.html'),HH_DISPLAY_TOPIC,0);
end;


procedure TDilgCnd1.MaskEdit1Change(Sender: TObject);
begin
  if TMaskEdit(Sender).Text='0'
    then  TMaskEdit(Sender).Font.Color:=clBlack
    else  TMaskEdit(Sender).Font.Color:=clRed;
end;

procedure TDilgCnd1.MaskEdit2Change(Sender: TObject);
begin
  if TMaskEdit(Sender).Text='40'
    then  TMaskEdit(Sender).Font.Color:=clBlack
    else  TMaskEdit(Sender).Font.Color:=clRed;
end;

procedure TDilgCnd1.MaskEdit12Change(Sender: TObject);
begin
  if TMaskEdit(Sender).Text='30'
    then  TMaskEdit(Sender).Font.Color:=clBlack
    else  TMaskEdit(Sender).Font.Color:=clRed;
end;

procedure TDilgCnd1.MaskEdit22Change(Sender: TObject);
begin
  if TMaskEdit(Sender).Text='60'
    then  TMaskEdit(Sender).Font.Color:=clBlack
    else  TMaskEdit(Sender).Font.Color:=clRed;
end;

procedure TDilgCnd1.MaskEdit4Change(Sender: TObject);
begin
  if TMaskEdit(Sender).Text='37'
    then  TMaskEdit(Sender).Font.Color:=clBlack
    else  TMaskEdit(Sender).Font.Color:=clRed;
end;

procedure TDilgCnd1.MaskEdit14Change(Sender: TObject);
begin
  if TMaskEdit(Sender).Text='15'
    then  TMaskEdit(Sender).Font.Color:=clBlack
    else  TMaskEdit(Sender).Font.Color:=clRed;
end;

procedure TDilgCnd1.MaskEdit32Change(Sender: TObject);
begin
  if TMaskEdit(Sender).Text='13'
    then  TMaskEdit(Sender).Font.Color:=clBlack
    else  TMaskEdit(Sender).Font.Color:=clRed;
end;

procedure TDilgCnd1.MaskEdit72Change(Sender: TObject);
begin
  if TMaskEdit(Sender).Text='5'
    then  TMaskEdit(Sender).Font.Color:=clBlack
    else  TMaskEdit(Sender).Font.Color:=clRed;
end;

procedure TDilgCnd1.MaskEdit112Change(Sender: TObject);
begin
  if TMaskEdit(Sender).Text='3'
    then  TMaskEdit(Sender).Font.Color:=clBlack
    else  TMaskEdit(Sender).Font.Color:=clRed;
end;

end.
