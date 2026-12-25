//+------------------------------------------------------------------+
//| XAI_EdgeGateDiag.mq5 - diagnostico do contador do EdgeGate       |
//| Mede HistorySelect/HistoryDealsTotal no arranque (T0) e T+Ns,    |
//| e conta os fechos do simbolo em que corre, com e sem filtro magic |
//| Nao negocia. Nao altera nada. So leitura.                        |
//+------------------------------------------------------------------+
#property strict
#property version   "1.000"
#property description "Diagnostico: historico disponivel no arranque vs depois"

input int    EsperaSeg = 10;   // segundos ate a segunda medicao
input int    Dias       = 90;  // janela do EdgeGate (EdgeGateHistoryDays)
input long   MagicAlvo  = 2026001; // MagicNumber em vigor nos graficos

void Contar(const string etiqueta)
  {
   datetime agora = TimeCurrent();
   datetime desde = agora - (datetime)(Dias * 86400);
   bool ok = HistorySelect(desde, agora);
   int  total = HistoryDealsTotal();

   int out = 0, buySell = 0, porSimbolo = 0, semMagic = 0, zeroP = 0;
   int w = 0, l = 0;
   double gw = 0.0, gl = 0.0;
   string linhas = "";

   for(int i = 0; i < total; i++)
     {
      ulong d = HistoryDealGetTicket(i);
      if(d == 0)
         continue;

      long en = HistoryDealGetInteger(d, DEAL_ENTRY);
      if(en != DEAL_ENTRY_OUT && en != DEAL_ENTRY_OUT_BY)
         continue;
      out++;

      long tp = HistoryDealGetInteger(d, DEAL_TYPE);
      if(tp != DEAL_TYPE_BUY && tp != DEAL_TYPE_SELL)
         continue;
      buySell++;

      if(HistoryDealGetString(d, DEAL_SYMBOL) != _Symbol)
         continue;
      porSimbolo++;

      long mg = HistoryDealGetInteger(d, DEAL_MAGIC);
      if(mg == 0 || mg != MagicAlvo)
        {
         semMagic++;
         continue;
        }

      double p = HistoryDealGetDouble(d, DEAL_PROFIT)
               + HistoryDealGetDouble(d, DEAL_SWAP)
               + HistoryDealGetDouble(d, DEAL_COMMISSION);

      if(MathAbs(p) < 0.0000001)
        {
         zeroP++;
         continue;
        }

      if(p > 0.0) { gw += p; w++; }
      else        { gl -= p; l++; }

      linhas += StringFormat("   ticket=%I64u magic=%I64d p=%.2f\n", d, mg, p);
     }

   double pf = (gl > 0.0 ? gw / gl : (gw > 0.0 ? 99.0 : 0.0));

   PrintFormat("[EDGEDIAG] %s | simbolo=%s | ok=%d | janela=%dd | deals=%d | OUT=%d | BUYSELL=%d | doSimbolo=%d | semMagic=%d | zeroP=%d",
               etiqueta, _Symbol, (int)ok, Dias, total, out, buySell, porSimbolo, semMagic, zeroP);
   PrintFormat("[EDGEDIAG] %s | AMOSTRA T=%d W=%d L=%d | PF=%.3f | gw=%.2f gl=%.2f",
               etiqueta, w + l, w, l, pf, gw, gl);

   if(StringLen(linhas) > 0)
      Print("[EDGEDIAG] fechos usaveis:\n", linhas);
  }

void OnStart()
  {
   PrintFormat("[EDGEDIAG] ARRANQUE | simbolo=%s | MagicAlvo=%I64d | TimeCurrent=%s | TimeLocal=%s",
               _Symbol, MagicAlvo, TimeToString(TimeCurrent()), TimeToString(TimeLocal()));

   Contar("T0");

   int passo = 0;
   while(passo < EsperaSeg)
     {
      Sleep(1000);
      passo++;
     }

   Contar(StringFormat("T+%ds", EsperaSeg));

   Comment("");
   Print("[EDGEDIAG] FIM");
  }
//+------------------------------------------------------------------+
