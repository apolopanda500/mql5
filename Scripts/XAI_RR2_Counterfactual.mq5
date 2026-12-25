//+------------------------------------------------------------------+
//| XAI_RR2_Counterfactual.mq5                                       |
//| Contrafactual do alvo: o que teria acontecido com TP=7000 pts    |
//| (2,00R) e SL=3500 pts nas entradas reais do dia 2026.12.15.      |
//| Le SOMENTE cotacoes (CopyRates) e imprime no journal. Nao        |
//| negocia, nao altera ordem, nao grava ficheiro.                   |
//+------------------------------------------------------------------+
#property script_show_inputs
#property version   "1.00"

input int    InpTPPoints   = 7000;   // alvo em pontos (2R sobre o stop)
input int    InpSLPoints   = 3500;   // stop em pontos
input int    InpJanelaDias = 3;      // quantos dias de barras olhar a frente

//--- entradas medidas em 15/12/2026 (hora do servidor, do historico de posicoes)
//    simbolo | lado (1=venda, -1=compra) | preco de entrada | hora do servidor
string   g_sym[9] = {"ETHUSD","ETHUSD","ETHUSD","ETHUSD","ETHUSD","ETHUSD","ETHUSD","ETHUSD","BTCUSD"};
int      g_side[9] = {1,1,1,1,1,1,1,1,1};
double   g_px[9]  = {1399.74, 1389.31, 1391.66, 1383.06, 1388.71, 1390.41, 1361.25, 1419.58, 46401.25};
datetime g_t[9];

void OnStart()
{
   g_t[0] = D'2026.12.15 00:33:40';
   g_t[1] = D'2026.12.15 00:35:00';
   g_t[2] = D'2026.12.15 00:40:00';
   g_t[3] = D'2026.12.15 02:00:00';
   g_t[4] = D'2026.12.15 03:00:00';
   g_t[5] = D'2026.12.15 03:14:37';
   g_t[6] = D'2026.12.15 09:02:02';
   g_t[7] = D'2026.12.15 20:07:56';
   g_t[8] = D'2026.12.15 00:01:01';

   int    nTP = 0, nSL = 0, nOpen = 0, nErro = 0;
   double somaR = 0.0;

   Print("=== CONTRAFACTUAL RR2 | TP=", InpTPPoints, " pts | SL=", InpSLPoints, " pts ===");

   for(int k = 0; k < 9; k++)
   {
      string sym  = g_sym[k];
      int    side = g_side[k];
      double px   = g_px[k];
      datetime t0 = g_t[k];

      if(!SymbolSelect(sym, true))
      {
         Print("SIM #", k+1, " | ", sym, " | ERRO: simbolo indisponivel");
         nErro++;
         continue;
      }

      double point = SymbolInfoDouble(sym, SYMBOL_POINT);
      if(point <= 0.0)
      {
         Print("SIM #", k+1, " | ", sym, " | ERRO: point invalido");
         nErro++;
         continue;
      }

      double distTP = InpTPPoints * point;
      double distSL = InpSLPoints * point;
      double tp = (side == 1) ? px - distTP : px + distTP;
      double sl = (side == 1) ? px + distSL : px - distSL;

      datetime fim = t0 + (datetime)(InpJanelaDias * 86400);
      MqlRates r[];
      int n = CopyRates(sym, PERIOD_M15, t0, fim, r);
      if(n <= 0)
      {
         Print("SIM #", k+1, " | ", sym, " | ERRO: sem barras M15 (", GetLastError(), ")");
         nErro++;
         continue;
      }

      string desfecho = "ABERTO";
      datetime tOut   = 0;
      for(int i = 0; i < n; i++)
      {
         bool tocouSL = (side == 1) ? (r[i].high >= sl) : (r[i].low  <= sl);
         bool tocouTP = (side == 1) ? (r[i].low  <= tp) : (r[i].high >= tp);

         // conservador: se SL e TP caem na mesma vela, conta o STOP primeiro
         if(tocouSL) { desfecho = "SL"; tOut = r[i].time; break; }
         if(tocouTP) { desfecho = "TP"; tOut = r[i].time; break; }
      }

      double R = 0.0;
      if(desfecho == "TP") { nTP++; R = 2.0; }
      else if(desfecho == "SL") { nSL++; R = -1.0; }
      else nOpen++;
      somaR += R;

      string quando = (tOut > 0) ? TimeToString(tOut, TIME_DATE|TIME_MINUTES) : "-";
      Print("SIM #", k+1, " | ", sym, " ", (side == 1 ? "SELL" : "BUY"),
            " @", DoubleToString(px, 2),
            " | TP=", DoubleToString(tp, 2), " SL=", DoubleToString(sl, 2),
            " | desfecho=", desfecho, " | em=", quando,
            " | R=", DoubleToString(R, 2),
            " | barras=", n);
   }

   Print("=== RESUMO RR2 | TP=", nTP, " SL=", nSL, " ABERTO=", nOpen, " ERRO=", nErro,
         " | somaR=", DoubleToString(somaR, 2),
         " | R medio=", DoubleToString(somaR / (double)MathMax(1, nTP + nSL + nOpen), 3), " ===");
}
