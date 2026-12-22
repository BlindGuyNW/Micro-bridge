unit asmModul;

interface

uses
  Windows, SysUtils, Messages, Classes, Graphics, Controls, Forms,
  MBglob, asmGlob, UnitDeal,
  UnitThread01, UnitThread02, UnitThread03, UnitThread04,
  UnitThread05, UnitThread06, UnitThread07, UnitThread08,
  UnitThread09, UnitThread10, UnitThread11, UnitThread12,
  UnitThread13, UnitThread14, UnitThread15, UnitThread16;

procedure InvokeProcessMessage;

procedure deal( var ndeal, rseed1, rseed2, limitd: integer );
procedure gethand( var dealno, vul, dealer: integer;
                   var hand: HandType );
procedure initb( var manual, decls: integer;  var cntrct: ContractType;
                 var illg: integer );
procedure bidpr( var bfunc: integer;  var bid: BidCardType;
                 var illg, decls: integer;  var cntrct: ContractType;
                 var alt, eot, nxtsgn, opside: integer );
procedure initp( var pside: integer );
procedure play ( var hand: HandType;  var pcard: BidCardType;
                 var pfunc, pside, wside, win0, lose0, clmflg, illg: integer );

procedure asm_BIDLEV;
procedure asm_BSIMULAT;
procedure asm_BSEQINFO;
procedure asm_CALBID;
procedure asm_CARDPLAY;
procedure asm_CHKHIS;
procedure asm_CLAIM;
procedure asm_CLHDP;
procedure asm_CMP2;
procedure asm_HANDI;
procedure asm_HANDO;
procedure asm_HEVAL;
procedure asm_HGENB;
procedure asm_HGENP;
procedure asm_MCLOOP_NO_THREAD;
procedure asm_MCLOOP_MULTI_THREAD;
procedure asm_NTWLCL;
procedure asm_PLYTRK;
procedure asm_RCALBID;
procedure asm_RNDHND;
procedure asm_SAVTBL;
procedure asm_SERBID;
procedure asm_SERTBL;
procedure asm_SETHND;
procedure asm_SHEVAL;
procedure asm_STRAT;
procedure asm_TPOST;

implementation

procedure InvokeProcessMessage;
begin
 if ThinkContinuously=0  then
 begin
  AppProcessMessages:=True;
  Application.ProcessMessages;
  AppProcessMessages:=False;
 end;
end;

procedure UpdateSatisfyLabel;
var
  i:     integer;
  a:     string;
begin
 a:='';
 for i:=1 to 32  do
   if  FITCOND_[i]=0  then  a:=a+'O' else
   if  FITCOND_[i]=1  then  a:=a+'X';

 DilgDeal.LbSatisfy1.Caption:=copy(a,1,16);
 DilgDeal.LbSatisfy2.Caption:=copy(a,17,16);
 DilgDeal.Update;
end;

{$I asmBid}
{$I asmBidlev}
{$I asmBsimulat}
{$I asmBseqinfo}
{$I asmCalbid}
{$I asmCardplay}
{$I asmChkhis}
{$I asmClaim}
{$I asmClhdp}
{$I asmCmp2}
{$I asmDeal}
{$I asmGethnd}
{$I asmHandi}
{$I asmHando}
{$I asmHeval}
{$I asmHgenb}
{$I asmHgenp}
{$I asmInitb}
{$I asmInitp}
{$I asmMCloopNoThread}
{$I asmMCloopMultiThread}
{$I asmNtwlcl}
{$I asmPlay}
{$I asmPlytrk}
{$I asmRcalbid}
{$I asmRndhnd}
{$I asmSavtbl}
{$I asmSerbid}
{$I asmSertbl}
{$I asmSethnd}
{$I asmSheval}
{$I asmStrat}
{$I asmTpost}

end.

