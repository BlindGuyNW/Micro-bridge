unit MBclos;

interface

uses
  Windows, SysUtils, Messages, Classes, Graphics, Controls,
  Forms, Dialogs, Printers, UnitHrec, UnitAnim,
  MBglob, MBdisp, MButil;

procedure ViewClosedRoomPlay;

implementation

{********************************************************************
 *                                                                  *
 *        Show the Hand Record of the Closed Room                   *
 *                                                                  *
 ********************************************************************}

procedure ViewClosedRoomPlay;
var
  a:           char255;
  b:           string;
  i:           integer;
label
  EXIT;
begin

 {*** Create FormHrec.Memo1 ***}

  if (reviewmode3=0) and (PBNmode=0)  then      {2-Team Match}
  begin
    b:=IntToStr(ViewDealNo);
    {$I-}
    AssignFile(tfile,bidpath+'autorslt.b'+b);
    Reset(tfile);
    {$I+}
    err:=ioresult;

    if err<>0     then  goto EXIT;
    readln(tfile,a);
    if eof(tfile) then  goto EXIT;
    readln(tfile,a);

    FormHrec.Memo1.Lines.Clear;
    while not eof(tfile)  do
    begin
      readln(tfile, a);
      FormHrec.Memo1.Lines.Add(a);
    end;
    CloseFile(tfile);
  end else
  if PBNmode=0  then          {Play Hand Record}
  begin
    AssignFile(tfile,handfile);
    Reset(tfile);
    FormHrec.Memo1.Lines.Clear;
    i:=0;

    while (i<>ViewDealNo) and (not eof(tfile)) do
    begin
      readln(tfile,a);
      tabcon(a);
      if (copy(a,1,13)='<Hand Record>') or
         (copy(a,1,25)='<Enregistrement de donne>')  then  i:=i+1;
    end;

    Repeat
      FormHrec.Memo1.Lines.Add(a);
      readln(tfile,a);
      tabcon(a);
    until  (copy(a,1,13)='<Hand Record>') or
           (copy(a,1,25)='<Enregistrement de donne>') or eof(tfile);

    if eof(tfile)  then  FormHrec.Memo1.Lines.Add(a);

    CloseFile(tfile);
  end;

  if StayBottom=1  then  FormAnim.FormStyle:=fsStayOnTop
                   else  FormAnim.FormStyle:=fsNormal;
  if LocalizationCode=2  then FormAnim.TitleLabel.Caption:='Salle fermée'
                         else FormAnim.TitleLabel.Caption:='Closed Room';
  FormAnim.WindowState:=wsNormal;
  if  FormAnim.Visible  then  FormAnim.Hide;
  FormAnim.Show;

  if  ShowAnimError  then  FormAnim.Hide;

  EXIT:
end;

end.

