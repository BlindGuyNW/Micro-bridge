program MBridge;

uses
  Windows,
  SysUtils,
  Messages,
  Classes,
  Graphics,
  Controls,
  Forms,
  MBglob,
  UNITMAIN in 'UNITMAIN.PAS' {FormMain},
  MBlayout,
  MBinit,
  UNITSC in 'UNITSC.PAS' {FormSc},
  UNITSCP1 in 'UNITSCP1.PAS' {FormScP1},
  UNITFOP1 in 'UNITFOP1.PAS' {DilgFop1},
  UNITSBRD in 'UNITSBRD.PAS' {DilgSbrd},
  UNITCND1 in 'UNITCND1.PAS' {DilgCnd1},
  UNITCND2 in 'UNITCND2.PAS' {DilgCnd2},
  UNITPMOD in 'UNITPMOD.PAS' {DilgPmod},
  UNITSEAT in 'UNITSEAT.PAS' {DilgSeat},
  UNITMENU in 'UNITMENU.PAS' {DilgMenu},
  UNITSCP2 in 'UNITSCP2.PAS' {FormScP2},
  UNITSCP3 in 'UNITSCP3.PAS' {FormScP3},
  UNITSCO1 in 'UNITSCO1.PAS' {FormScO1},
  UNITCONT in 'UNITCONT.PAS' {DilgCont},
  UNITLEVL in 'UNITLEVL.PAS' {DilgLevl},
  UNITAGRS in 'UNITAGRS.PAS' {DilgAgrs},
  UNITSCT1 in 'UNITSCT1.PAS' {FormScT1},
  UNITWAV in 'UNITWAV.PAS' {FormWav},
  UNITOPEN in 'UNITOPEN.PAS' {FormOpen},
  UNITSCR1 in 'UNITSCR1.PAS' {FormScR1},
  UNITSVHN in 'UNITSVHN.PAS' {DilgSvHn},
  UNITSVPR in 'UNITSVPR.PAS' {DilgSvPr},
  UNITALT in 'UNITALT.PAS' {DilgAlt},
  UNITABOU in 'UNITABOU.PAS' {DilgAbou},
  UNITSESS in 'UNITSESS.PAS' {DilgSess},
  UNITOTHR in 'UNITOTHR.PAS' {DilgOthr},
  UNITSCO2 in 'UNITSCO2.PAS' {FormScO2},
  UNITBROW in 'UNITBROW.PAS' {FormBrow},
  UNITCONV in 'UNITCONV.PAS' {FormConv},
  UNITSUMM in 'UNITSUMM.PAS' {FormSumm},
  UNITNETS in 'UNITNETS.PAS' {DilgNets},
  UNITCNCT in 'UNITCNCT.PAS' {DilgCnct},
  UNITMSG in 'UNITMSG.PAS' {FormMsg},
  UNITHREC in 'UNITHREC.PAS' {FormHrec},
  UNITINFO in 'UNITINFO.PAS' {FormInfo},
  UNIT2TEA in 'UNIT2TEA.PAS' {Dilg2tea},
  UNITDCLS in 'UNITDCLS.PAS' {DilgDcls},
  UNITINTR in 'UNITINTR.PAS' {DilgIntr},
  UNITDEAL in 'UNITDEAL.PAS' {DilgDeal},
  UNITSIGN in 'UNITSIGN.PAS' {DilgSign},
  UNITBINF in 'UNITBINF.PAS' {DilgBinf},
  UNITVAUC in 'UNITVAUC.PAS' {DilgVauc},
  UNITVPLA in 'UNITVPLA.PAS' {DilgVpla},
  UNITTSCR in 'UNITTSCR.PAS' {DilgTscr},
  UNITOINF in 'UNITOINF.PAS' {DilgOInf},
  UNIT2SIG in 'UNIT2SIG.PAS' {Dilg2sig},
  UNITSCRM in 'UNITSCRM.PAS' {DilgScrm},
  UNITESIG in 'UNITESIG.PAS' {DilgESig},
  Unitpbni in 'Unitpbni.pas' {DilgPBNI},
  UnitScp4 in 'UnitScp4.pas' {FormScP4},
  UnitAinf in 'UnitAinf.pas' {DilgAinf},
  Unitdebg in 'Unitdebg.pas' {Formdebg},
  UnitAnim in 'UnitAnim.pas' {FormAnim},
  UnitCinf in 'UnitCinf.pas' {DilgCinf},
  UnitIPad in 'UnitIPad.pas' {DilgIPad},
  UnitBin2 in 'UnitBin2.pas' {DilgBin2},
  UnitNbid in 'UnitNbid.pas' {FormNbid},
  UnitOpld in 'UnitOpld.pas' {DilgOpld},
  UnitThread01 in 'UnitThread01.pas',
  UnitThread02 in 'UnitThread02.pas',
  UnitThread03 in 'UnitThread03.pas',
  UnitThread04 in 'UnitThread04.pas',
  UnitThread05 in 'UnitThread05.pas',
  UnitThread06 in 'UnitThread06.pas',
  UnitThread07 in 'UnitThread07.pas',
  UnitThread08 in 'UnitThread08.pas',
  UnitLang in 'UnitLang.pas' {DilgLang},
  UnitHErr in 'UnitHErr.pas' {DilgHErr};

{$R *.RES}

begin
  StartUp;
  AllocateBidsysArea;
  LoadBidsys;
  FormOpen.Gauge1.Progress:=30;
  FormOpen.Update;

  Application.Title := 'Micro Bridge';
  Application.CreateForm(TFormMain, FormMain);
  Application.CreateForm(TFormAnim, FormAnim);
  Application.CreateForm(TDilgOpld, DilgOpld);
  Application.CreateForm(TDilgLang, DilgLang);
  Application.CreateForm(TDilgHErr, DilgHErr);
  FormOpen.Gauge1.Progress:=40;
  FormOpen.Update;

  Application.CreateForm(TFormWav, FormWav);
  Application.CreateForm(TFormInfo, FormInfo);
  Application.CreateForm(TFormSumm, FormSumm);
  FormOpen.Gauge1.Progress:=50;
  FormOpen.Update;
  Application.CreateForm(TDilgVauc, DilgVauc);
  Application.CreateForm(TDilgVpla, DilgVpla);
  Application.CreateForm(TDilgCnd1, DilgCnd1);
  Application.CreateForm(TDilgCnd2, DilgCnd2);
  Application.CreateForm(TFormMsg, FormMsg);
  Application.CreateForm(TFormHrec, FormHrec);
  Application.CreateForm(TFormScO2, FormScO2);
  Application.CreateForm(TFormBrow, FormBrow);
  Application.CreateForm(TFormdebg, Formdebg);
  Application.CreateForm(TFormNbid, FormNbid);
  FormOpen.Gauge1.Progress:=60;
  FormOpen.Update;
  Application.CreateForm(TFormConv, FormConv);
  Application.CreateForm(TFormSc, FormSc);
  Application.CreateForm(TFormScP1, FormScP1);
  Application.CreateForm(TFormScP2, FormScP2);
  FormOpen.Gauge1.Progress:=70;
  FormOpen.Update;
  Application.CreateForm(TFormScP3, FormScP3);
  Application.CreateForm(TFormScP4, FormScP4);
  Application.CreateForm(TFormScO1, FormScO1);
  Application.CreateForm(TFormScT1, FormScT1);
  Application.CreateForm(TFormScR1, FormScR1);
  LoadCardImage;
  FormOpen.Gauge1.Progress:=90;
  FormOpen.Update;
  InitComponentPtr;
  LoadBidButtonImage;
  FormOpen.Gauge1.Progress:=100;
  FormOpen.Update;
  InitComponentLayout;
  InitVariable;
  Application.CreateForm(TDilgOInf, DilgOInf);
  Application.CreateForm(TDilgTscr, DilgTscr);

  Application.Run;
end.
