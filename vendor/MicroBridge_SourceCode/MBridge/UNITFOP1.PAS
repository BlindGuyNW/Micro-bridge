unit Unitfop1;

interface

uses
  Windows, SysUtils, Messages, Classes, Graphics, Controls,
  Forms, Dialogs, StdCtrls, Buttons, ExtCtrls, MBglob;

type
  TDilgFop1 = class(TForm)
    BitBtn1: TBitBtn;
    BitBtn2: TBitBtn;
    GroupBox1: TGroupBox;
    CurrentBtn: TRadioButton;
    NewBtn: TRadioButton;
    SaveDialog1: TSaveDialog;
    GroupBox2: TGroupBox;
    CurrentFile: TMemo;
    AppendBtn: TRadioButton;
    Label1: TLabel;
    procedure BitBtn2Click(Sender: TObject);
    procedure BitBtn1Click(Sender: TObject);
    procedure FormClose(Sender: TObject; var Action: TCloseAction);
    procedure CurrentBtnClick(Sender: TObject);
    procedure NewBtnClick(Sender: TObject);
    procedure AppendBtnClick(Sender: TObject);
    procedure FormShow(Sender: TObject);
  private
    { Private declarations }
  public
    { Public declarations }
  end;

var
  DilgFop1: TDilgFop1;

implementation

{$R *.DFM}

procedure TDilgFop1.FormShow(Sender: TObject);
begin
 Label1.Font.Name  :=StandardFontName;
 Label1.Font.Style :=StandardFontStyle;
 Label1.Font.Height:=StandardFontHeight;
 Label1.Caption:=v271;
 CurrentFile.Font.Name  :=StandardFontName;
 CurrentFile.Font.Style :=StandardFontStyle;
 CurrentFile.Font.Height:=StandardFontHeight;
end;

procedure TDilgFop1.BitBtn2Click(Sender: TObject);
begin
  ReturnFileFlag:=0;
  Close;
end;

procedure TDilgFop1.BitBtn1Click(Sender: TObject);
begin
  SaveDialog1.InitialDir:=OpenHandDialogPtr^.InitialDir;
  if NewBtn.Checked  then
  begin
    ReturnFileFlag:=2;
    SaveDialog1.Options:=[ofPathMustExist,ofOverwritePrompt];
    if SaveDialog1.Execute  then
    begin
      ReturnFileName:=SaveDialog1.FileName;
      OpenHandDialogPtr^.InitialDir:='';
      Close;
    end else
    begin
      ReturnFileFlag:=0;
    end;
  end  else
  if AppendBtn.Checked  then
  begin
    ReturnFileFlag:=3;
    SaveDialog1.Options:=[ofPathMustExist,ofFileMustExist];
    if SaveDialog1.Execute  then
    begin
      ReturnFileName:=SaveDialog1.FileName;
      OpenHandDialogPtr^.InitialDir:='';
      Close;
    end else
    begin
      ReturnFileFlag:=0;
    end;
  end else
  begin
    ReturnFileFlag:=1;
    Close;
  end;
end;

procedure TDilgFop1.FormClose(Sender: TObject; var Action: TCloseAction);
begin
  if ReturnFileFlag=-1  then
  begin
    ReturnFileFlag:=0;
  end
end;

procedure TDilgFop1.CurrentBtnClick(Sender: TObject);
begin
  CurrentFile.Font.Color:=clBlack;
  Label1.Font.Color:=clPurple;
end;

procedure TDilgFop1.NewBtnClick(Sender: TObject);
begin
  CurrentFile.Font.Color:=clBtnShadow;
  Label1.Font.Color:=clBtnFace;
end;

procedure TDilgFop1.AppendBtnClick(Sender: TObject);
begin
  CurrentFile.Font.Color:=clBtnShadow;
  Label1.Font.Color:=clPurple;
end;

end.
