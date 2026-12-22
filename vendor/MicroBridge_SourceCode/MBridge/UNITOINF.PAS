unit Unitoinf;

interface

uses
  Windows, SysUtils, Messages, Classes, Graphics, Controls,
  Forms, Dialogs, StdCtrls, Buttons, Inifiles, MBglob, ExtCtrls;

type
  TDilgOInf = class(TForm)
    CheckBox1: TCheckBox;
    BitBtn1: TBitBtn;
    Label0: TLabel;
    Panel1: TPanel;
    Label1: TLabel;
    Label2: TLabel;
    Label3: TLabel;
    Label4: TLabel;
    Label5: TLabel;
    Label6: TLabel;
    Label7: TLabel;
    Label8: TLabel;
    Label9: TLabel;
    Label10: TLabel;
    Label11: TLabel;
    Label12: TLabel;
    Label13: TLabel;
    Shape1: TShape;
    Shape2: TShape;
    Shape3: TShape;
    Shape4: TShape;
    Shape5: TShape;
    Label14: TLabel;
    Image1: TImage;
    Label15: TLabel;
    Shape6: TShape;
    Shape7: TShape;
    procedure BitBtn1Click(Sender: TObject);
    procedure FormShow(Sender: TObject);
    procedure FormCreate(Sender: TObject);
  private
    { Private declarations }
  public
    { Public declarations }
  end;

var
  DilgOInf: TDilgOInf;

implementation

{$R *.DFM}

procedure TDilgOInf.BitBtn1Click(Sender: TObject);
var
 IniFile:   TIniFile;
begin
 if not CheckBox1.Checked then
 begin
  ShowOpeningInfo:=0;
  IniFile:=TIniFile.Create(ExecDir+'MB.INI');
  IniFile.WriteInteger('Options','ShowInfoMB',ShowOpeningInfo);
  IniFile.Free;
 end;
 ShowOpeningInfo:=1; {1=Opening Message Window is closed}
 Close;
end;

procedure TDilgOInf.FormShow(Sender: TObject);
begin
 Label15.Caption:=v799;
 Label15.Font.Name  :=StandardFontName;
 Label15.Font.Style :=[fsBold];
 Label15.Font.Height:=StandardFontHeight;
 Label1.Caption:=v800;
 Label1.Font.Name  :=StandardFontName;
 Label1.Font.Style :=StandardFontStyle;
 Label1.Font.Height:=StandardFontHeight;
 Label2.Caption:=v801;
 Label2.Font.Name  :=StandardFontName;
 Label2.Font.Style :=StandardFontStyle;
 Label2.Font.Height:=StandardFontHeight;
 Label3.Caption:=v802;
 Label3.Font.Name  :=StandardFontName;
 Label3.Font.Style :=StandardFontStyle;
 Label3.Font.Height:=StandardFontHeight;
 Label4.Caption:=v803;
 Label4.Font.Name  :=StandardFontName;
 Label4.Font.Style :=StandardFontStyle;
 Label4.Font.Height:=StandardFontHeight;
 Label5.Caption:=v804;
 Label5.Font.Name  :=StandardFontName;
 Label5.Font.Style :=StandardFontStyle;
 Label5.Font.Height:=StandardFontHeight;
 Label6.Caption:=v805;
 Label6.Font.Name  :=StandardFontName;
 Label6.Font.Style :=StandardFontStyle;
 Label6.Font.Height:=StandardFontHeight;
 Label7.Caption:=v806;
 Label7.Font.Name  :=StandardFontName;
 Label7.Font.Style :=StandardFontStyle;
 Label7.Font.Height:=StandardFontHeight;
 Label8.Caption:=v807;
 Label8.Font.Name  :=StandardFontName;
 Label8.Font.Style :=StandardFontStyle;
 Label8.Font.Height:=StandardFontHeight;
 Label9.Caption:=v808;
 Label9.Font.Name  :=StandardFontName;
 Label9.Font.Style :=StandardFontStyle;
 Label9.Font.Height:=StandardFontHeight;
 Label10.Caption:=v809;
 Label10.Font.Name  :=StandardFontName;
 Label10.Font.Style :=StandardFontStyle;
 Label10.Font.Height:=StandardFontHeight;
 Label11.Caption:=v810;
 Label11.Font.Name  :=StandardFontName;
 Label11.Font.Style :=StandardFontStyle;
 Label11.Font.Height:=StandardFontHeight;
 Label12.Caption:=v811;
 Label12.Font.Name  :=StandardFontName;
 Label12.Font.Style :=StandardFontStyle;
 Label12.Font.Height:=StandardFontHeight;
 Label13.Caption:=v812;
 Label13.Font.Name  :=StandardFontName;
 Label13.Font.Style :=StandardFontStyle;
 Label13.Font.Height:=StandardFontHeight;
 Label14.Caption:=v813;
 Label14.Font.Name  :=StandardFontName;
 Label14.Font.Style :=StandardFontStyle;
 Label14.Font.Height:=StandardFontHeight;

 CheckBox1.Caption:=v814;
 CheckBox1.Font.Name  :=StandardFontName;
 CheckBox1.Font.Style :=StandardFontStyle;
 CheckBox1.Font.Height:=StandardFontHeight;

end;

procedure TDilgOInf.FormCreate(Sender: TObject);
begin
  if (ShowOpeningInfo=1) and (RobotMode=0) then
  begin
    Visible:=True;
    ShowOpeningInfo:=2;  {2=Opening Message Window is displayed}
  end;
end;

end.
