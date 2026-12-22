unit UnitIPad;

interface

uses
  Windows, Messages, SysUtils, Classes, Graphics, Controls, Forms, Dialogs,
  StdCtrls, Buttons, Mask, Inifiles, MBglob;

type
  TDilgIPad = class(TForm)
    BitBtn1: TBitBtn;
    BitBtn2: TBitBtn;
    Label1: TLabel;
    Label2: TLabel;
    Edit1: TEdit;
    MaskEdit1: TMaskEdit;
    procedure FormShow(Sender: TObject);
    procedure BitBtn1Click(Sender: TObject);
    procedure BitBtn2Click(Sender: TObject);
  private
    { Private declarations }
  public
    { Public declarations }
  end;

var
  DilgIPad: TDilgIPad;

implementation

{$R *.DFM}

procedure TDilgIPad.FormShow(Sender: TObject);
var
  a:  string;
begin
 Left:=FormMainPtr^.Left+265;
 Top:=FormMainPtr^.Top+45;
 Dialog1OK:=False;

 Edit1.Text:=ServerIPAddress;
 a:=IntToStr(SocketPortNo);
 MaskEdit1.Text:=a;
end;

procedure TDilgIPad.BitBtn1Click(Sender: TObject);
var
  err:     integer;
  IniFile: TIniFile;
begin
 ServerIPAddress:=Edit1.Text;
 Val(MaskEdit1.Text, SocketPortNo, err);

 IniFile:=TIniFile.Create(ExecDir+'MB.INI');
 with IniFile do
 begin
   WriteInteger('OneHand/Table Manager','SocketPortNo',SocketPortNo);
   WriteString ('OneHand/Table Manager','ServerIPAddress',ServerIPAddress);
 end;
 IniFile.Free;

 Dialog1OK:=True;
 Close;
end;

procedure TDilgIPad.BitBtn2Click(Sender: TObject);
begin
  Close;
end;

end.
