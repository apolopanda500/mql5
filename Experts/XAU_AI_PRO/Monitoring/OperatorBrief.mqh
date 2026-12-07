// XAU_AI_PRO v1.2.19
#ifndef OPERATORBRIEF_MQH
#define OPERATORBRIEF_MQH

#include "../Core/Config.mqh"
#include "../Core/TradePipeline.mqh"
#include "../AI/AIConnector.mqh"

//==================================================
// RESUMO PARA O OPERADOR (29/10/2026)
//==================================================
// PEDIDO DO DONO: "quero entender o que o EA esta fazendo".
//
// O journal do EA provava tudo o que ele decidia, mas espalhado em dezenas de
// linhas tecnicas por minuto. Aqui a informacao e CONDENSADA em duas partes:
//
//   1) uma linha de estado: quem manda no pipeline, quantas posicoes sao do
//      EA e quantas sao manuais, quanto o dia ja rendeu (FECHADO, a mesma
//      medida que a meta usa) contra a meta efetiva, o flutuante da conta e
//      se a IA esta respondendo;
//   2) uma linha por posicao do EA: em que degrau da escada em dinheiro ela
//      esta e quanto vale o alvo em USD.
//
// Este modulo NAO decide nada, NAO envia ordem e NAO modifica SL/TP. Ele so
// le estado. Se a leitura falhar, o resumo sai incompleto e nada mais muda.

// Distancia em dinheiro entre dois precos para o volume informado.
// Mesma matematica de MoneyToPriceDistance (Management/MoneyLadder.mqh), mas
// usada aqui apenas para EXPLICAR o alvo, nunca para decidir.
double BriefUsdBetween(string symbol, double volume, double from, double to)
{
   if(symbol == "" || volume <= 0.0)
      return 0.0;

   double tickValue = SymbolInfoDouble(symbol, SYMBOL_TRADE_TICK_VALUE_PROFIT);

   if(tickValue <= 0.0)
      tickValue = SymbolInfoDouble(symbol, SYMBOL_TRADE_TICK_VALUE);

   double tickSize = SymbolInfoDouble(symbol, SYMBOL_TRADE_TICK_SIZE);

   if(tickSize <= 0.0)
      tickSize = SymbolInfoDouble(symbol, SYMBOL_POINT);

   if(tickValue <= 0.0 || tickSize <= 0.0)
      return 0.0;

   double ticks = MathAbs(to - from) / tickSize;

   return ticks * tickValue * volume;
}

// Meta do dia em dinheiro: UMA unica fonte de verdade, a mesma que o
// ExecutionEngine (freio de entradas) e o PositionManager (trava das posicoes)
// consomem. Duplicar a conta aqui faria o resumo mentir sobre a meta.
double OperatorBriefDailyTarget()
{
   return DailyTargetEffectiveUsd();
}

//------------------------------------------------------------------
// ACERTIVIDADE DOS TRADES FECHADOS DO EA (DECISAO DO DONO 23/11)
// Conta apenas DEAL_ENTRY_OUT com o MagicNumber do EA. Lucro > 0 e'
// acerto; lucro <= 0 e' erro. Nao decide nada: so' le o historico e
// imprime no [RESUMO] para a meta de >90% ser MEDIDA, nao prometida.
//------------------------------------------------------------------
//------------------------------------------------------------------
// MAGIC DO FECHO HERDADO DA ENTRADA (AGENTE DELTA 25/11/2026)
// MEDIDO: nesta conta (XMGlobal-MT5 17) o deal de FECHO chega com
// DEAL_MAGIC=0. Dos 6 fechos com o magic do EA nos ultimos 180 dias,
// so o USDSGD (deal 103833466) trazia 2026001; os 5 fechos ETHUSD
// (103817180, 103817754, 103817755, 103817756, 103824013) ficavam fora
// e o [RESUMO] lia "acerto=0.0% (0W/1L)" com 1 fecho em vez de 6. O
// magic do fecho passa a vir do deal de ENTRADA da MESMA posicao
// (DEAL_POSITION_ID) quando o proprio fecho nao o traz - o mesmo
// fallback que o TradeLogger ja usa (P1.45/P1.52).
// Nao decide nada e nao toca em risco: e leitura de historico.
//------------------------------------------------------------------
long OperatorBriefDealMagic(ulong dealTicket)
{
   long magic = (long)HistoryDealGetInteger(dealTicket, DEAL_MAGIC);
   if(magic != 0)
      return magic;

   ulong posId = (ulong)HistoryDealGetInteger(dealTicket, DEAL_POSITION_ID);
   if(posId == 0)
      return 0;

   int total = HistoryDealsTotal();

   for(int i = 0; i < total; i++)
   {
      ulong other = HistoryDealGetTicket(i);
      if(other == 0)
         continue;
      if((ulong)HistoryDealGetInteger(other, DEAL_POSITION_ID) != posId)
         continue;
      if((int)HistoryDealGetInteger(other, DEAL_ENTRY) != DEAL_ENTRY_IN)
         continue;

      long entryMagic = (long)HistoryDealGetInteger(other, DEAL_MAGIC);
      if(entryMagic != 0)
         return entryMagic;
   }

   return 0;
}

bool OperatorBriefDealIsOut(ulong dealTicket)
{
   int entry = (int)HistoryDealGetInteger(dealTicket, DEAL_ENTRY);
   return (entry == DEAL_ENTRY_OUT || entry == DEAL_ENTRY_OUT_BY);
}

void OperatorBriefWinRate(int &wins, int &losses, double &pct)
{
   wins = 0;
   losses = 0;
   pct = 0.0;

   if(!HistorySelect(0, TimeCurrent()))
      return;

   int total = HistoryDealsTotal();

   for(int i = 0; i < total; i++)
   {
      ulong ticket = HistoryDealGetTicket(i);
      if(ticket == 0)
         continue;
      if(OperatorBriefDealMagic(ticket) != (long)MagicNumber)
         continue;
      if(OperatorBriefDealIsOut(ticket) == false)
         continue;
      // Exclui depósito/saque/crédito/bônus (nao tem simbolo operavel).
      string sym = HistoryDealGetString(ticket, DEAL_SYMBOL);
      if(sym == "")
         continue;

      double profit = HistoryDealGetDouble(ticket, DEAL_PROFIT)
                    + HistoryDealGetDouble(ticket, DEAL_SWAP)
                    + HistoryDealGetDouble(ticket, DEAL_COMMISSION);
      if(profit > 0.0)
         wins++;
      else
         losses++;
   }

   int fechados = wins + losses;
   if(fechados > 0)
      pct = (double)wins / (double)fechados * 100.0;
}

void OperatorBriefTick(int tradesToday)
{
   if(!EnableOperatorBrief || OperatorBriefSeconds <= 0)
      return;

   static datetime lastBrief = 0;

   // P1.3731 (v1.2.265+): mesma causa medida no [RESUMO] e no system_status.
   // O intervalo era medido em TimeCurrent(), que congela em 23:59:59 com o
   // mercado fechado: depois de um resumo sair faltando 3 s para a meia-noite
   // do servidor, a diferenca ficava presa em 3 s e o [RESUMO] (com a coluna
   // master=SIM) parava ate ao reinicio. O relogio do throttle passa a ser
   // TimeLocal(). So decide QUANDO a linha sai: nao muda nenhum numero,
   // nenhuma contagem, nenhuma regra de entrada, risco, lote, alvo ou stop.
   datetime agoraLocal = TimeLocal();

   // O primeiro resumo sai assim que o EA inicia; depois, respeita o intervalo.
   if(lastBrief != 0 && (agoraLocal - lastBrief) < (datetime)OperatorBriefSeconds)
      return;

   lastBrief = agoraLocal;

   //---------------- CONTAGEM DE POSICOES ----------------
   int    eaPositions     = 0;
   int    manualPositions = 0;
   double eaFloating      = 0.0;

   for(int i = PositionsTotal() - 1; i >= 0; i--)
   {
      ulong ticket = PositionGetTicket(i);

      if(ticket == 0)
         continue;

      if(!PositionSelectByTicket(ticket))
         continue;

      if(PositionGetInteger(POSITION_MAGIC) == MagicNumber)
      {
         eaPositions++;

         eaFloating += PositionGetDouble(POSITION_PROFIT) + PositionGetDouble(POSITION_SWAP);
      }
      else
         manualPositions++;
   }

   //---------------- LINHA 1: ESTADO ----------------
   double meta      = OperatorBriefDailyTarget();
   double realizado = LucroRealizadoHojeUSD();      // FECHADO do EA (a meta usa este numero)
   double flutuante = AccountInfoDouble(ACCOUNT_PROFIT);
   double pctMeta   = (meta > 0.0) ? (realizado / meta * 100.0) : 0.0;

   // P1.3591 (v1.2.194) - MEDIDO: a primeira linha do [RESUMO] dizia
   //   dia fechado: -61.80 de 40.00 USD (-154%)
   // e o numero 40.00 lia-se como limite de PERDA, contradizendo o limite
   // efetivo do dia (MIN(MaxDailyLossUsd, saldo*MaxDailyLossPercent/100)).
   // Nao ha contradicao: 40.00 e' a META diaria (DailyTargetEffectiveUsd,
   // limitada por DailyProfitTargetMaxUsd=40.0) e o -154% e' a distancia a
   // essa meta, nao a violacao de um limite. Nenhum numero muda e nenhuma
   // regra de risco e' tocada: o rotulo passa a dizer de que numero fala.
   string diaTxt = StringFormat("%+.2f de %.2f USD (%.0f%% da meta diaria)",
                                realizado, meta, pctMeta);

   // v1.2.239 (24/11/2026) - P1.3670: IMPRIMIR O RESUMO NAO ELEGE DONO.
   // MEDIDO em 24/11/2026 23:12:24: dois graficos publicaram master=SIM no
   // MESMO segundo (BTCUSD 23:12:24.302 e Nvidia 23:12:24.837). Esta linha
   // chamava PipelineIsMaster(), que ESCREVE as GlobalVariables do bastao e
   // renova o batimento - ou seja, imprimir o [RESUMO] tambem elegia dono.
   // O [RESUMO] e LEITURA: passa a ler o dono publicado e nao toca no bastao.
   ulong donoPipeline = PipelineMasterChart();
   string master = (!EnablePipelineMasterGuard) ? "SIM (guarda OFF)" : ((donoPipeline == (ulong)ChartID()) ? "SIM" : "STANDBY");

   // P1.102: AI_Symbol/AI_Signal sao um slot unico e o pipeline do master
   // percorre 11 simbolos por volta; o [RESUMO] mostrava o estado do ULTIMO
   // visitado, nao do par dono do grafico. MEDIDO a 21:27:55: XAUUSD SELL
   // 76.80% escrito e, 5 s depois, "IA=UNAVAILABLE 0.0%" no resumo.
   string aiSignal="";
   double aiConf=0.0;
   datetime aiWhen=0;
   string ai;

   if(AIStateForSymbol(_Symbol, aiSignal, aiConf, aiWhen))
   {
      ai = aiSignal + " " + DoubleToString(aiConf, 1) + "%";

      // v1.2.167 (P1.131): a idade tem de ser medida com o MESMO relogio que a
      // gravou. AIConnector grava g_aiStateWhen com AIClockRelogio (TimeLocal em
      // producao); comparar aqui com TimeCurrent, que e tempo do servidor e fica
      // parado com o broker em baixo, dava idade errada por +/- 18000 s.
      if(aiWhen > 0 && AIClockRelogio() >= aiWhen)
         ai += " (ha " + IntegerToString((int)(AIClockRelogio() - aiWhen)) + "s)";
   }
   else if(AI_Signal != "")
      ai = AI_Signal + " " + DoubleToString(AI_Confidence, 1) + "%"
           + (AI_Symbol != "" ? " (ultimo " + AI_Symbol + ")" : "");
   else
      ai = "SEM PRECO";

   string ladder = "OFF";

   if(EnableMoneyLadder)
      ladder = "ON" +
               (GrowthStopGoverned() && !GrowthProtectStopEnabled()
                ? " | banca " + GrowthTierName(GrowthTier()) + " = CRESCIMENTO: sem stop a subir" +
                  (GrowthLockProfitActive()
                   ? " ate " + DoubleToString(GrowthLockProfitTriggerUsd, 2) + " USD"
                   : " (protecao so acima de " + DoubleToString(GrowthStopMinBancaUsd, 0) + " USD)")
                : (GrowthStopGoverned()
                   ? " | banca " + GrowthTierName(GrowthTier()) + " = arma " + DoubleToString(GrowthTierArmUsd(), 2) + " / garante " + DoubleToString(GrowthTierLockUsd(), 2) + " USD ACIMA da entrada"
                   : "")) +
               (GrowthLockProfitActive()
                ? " | trava de lucro: arma em " + DoubleToString(GrowthLockProfitTriggerUsd, 2) +
                  " USD, garante " + DoubleToString(GrowthLockProfitGuaranteeUsd, 2) +
                  " USD ACIMA da entrada, alvo sobe para " + DoubleToString(GrowthLockProfitExtendUsd, 2) + " USD"
                : "") +
               " | inputs: arma " + DoubleToString(LadderArmUsd, 2) +
               " / trava " + DoubleToString(LadderLockUsd, 2) +
               " em " + DoubleToString(LadderLockTriggerUsd, 2) +
               " / piso " + DoubleToString(LadderTpUsd, 2) + " USD" +
               " (o fecho em dinheiro vale MAX(piso, TP da entrada))";

   int wrWins=0, wrLosses=0;
   double wrPct=0.0;
   OperatorBriefWinRate(wrWins, wrLosses, wrPct);
   // 25/11/2026 (agente delta) - os dois numeros da mesma linha mediam janelas
   // diferentes e por isso se contradiziam: trades= conta o DIA, acerto= conta
   // TODO o historico do magic. O rotulo passa a dizer de que janela fala.
   string acerto=StringFormat("%.1f%% (%dW/%dL hist)", wrPct, wrWins, wrLosses);

   PrintFormat(
      "[RESUMO] master=%s | posicoes: %d EA (%+.2f USD) + %d manual | dia fechado: %s | flutuante conta: %+.2f | trades=%d | acerto=%s | IA(" + _Symbol + ")=%s | escada=%s",
      master,
      eaPositions,
      eaFloating,
      manualPositions,
      diaTxt,
      flutuante,
      tradesToday,
      acerto,
      ai,
      ladder
   );

   //---------------- LINHA 2+: UMA POR POSICAO DO EA ----------------
   for(int i = PositionsTotal() - 1; i >= 0; i--)
   {
      ulong ticket = PositionGetTicket(i);

      if(ticket == 0)
         continue;

      if(!PositionSelectByTicket(ticket))
         continue;

      if(PositionGetInteger(POSITION_MAGIC) != MagicNumber)
         continue;

      string symbol = PositionGetString(POSITION_SYMBOL);
      long   type   = PositionGetInteger(POSITION_TYPE);

      double openPrice = PositionGetDouble(POSITION_PRICE_OPEN);
      double volume    = PositionGetDouble(POSITION_VOLUME);
      double sl        = PositionGetDouble(POSITION_SL);
      double tp        = PositionGetDouble(POSITION_TP);
      double floating  = PositionGetDouble(POSITION_PROFIT) + PositionGetDouble(POSITION_SWAP);

      // Em que degrau da escada esta esta posicao AGORA.
      //
      // P1.3589 (v1.2.210) - MEDIDO em 12/11/2026 16:36 na posicao que o
      // proprio forward 4 abriu:
      //   [RESUMO] #11377642274 AUDUSD SELL 0.13 | flutuante +1.30 USD |
      //            SEM STOP: arma em 5.00 USD | stop=0.68523 | alvo=162.24 USD
      // A posicao TINHA stop loss a 480 pts (0.68523, impresso na MESMA linha)
      // e o rotulo "SEM STOP" era o nome do PRIMEIRO DEGRAU da escada de
      // dinheiro, nao a ausencia de stop. Numa linha que o operador le como
      // retrato da posicao, isso e uma frase que se contradiz a si mesma - e
      // sugeria um risco que nao existe. O degrau passa a dizer o que e.
      // Nao decide nada e nao toca em stop, alvo, lote, spread, preco nem em
      // qualquer regra de entrada ou de saida: muda texto de journal.
      string step = "escada OFF (break-even em R)";

      if(EnableMoneyLadder)
      {
         // v1.2.222 (23/11/2026) - D-224: abaixo de GrowthStopMinBancaUsd nenhum stop sobe.
         // 06/12/2026: a trava de lucro do dono (arma em 2.00, garante 0.50,
         // alvo sobe para 4.00) vale tambem na banca pequena e passa a ser o
         // texto do retrato quando esta activa.
         if(GrowthStopGoverned() && !GrowthProtectStopEnabled())
         {
            if(GrowthLockProfitActive())
            {
               if(floating >= GrowthLockProfitTriggerUsd)
                  step = "TRAVADO a " + DoubleToString(GrowthLockProfitGuaranteeUsd, 2) +
                         " USD acima da entrada | alvo " + DoubleToString(GrowthLockProfitExtendUsd, 2) + " USD";
               else
                  step = "crescimento: sem stop ate " + DoubleToString(GrowthLockProfitTriggerUsd, 2) +
                         " USD | trava garante " + DoubleToString(GrowthLockProfitGuaranteeUsd, 2) + " USD";
            }
            else
               step = "banca " + GrowthTierName(GrowthTier()) + " (< " + DoubleToString(GrowthStopMinBancaUsd, 0) + " USD): crescimento, sem stop a subir";
         }
         else if(floating >= LadderLockTriggerUsd)
            step = "TRAVADO: " + DoubleToString(LadderLockUsd, 2) + " USD garantidos";
         else
            if(floating >= (GrowthStopGoverned() ? GrowthTierArmUsd() : LadderArmUsd))
               step = (GrowthStopGoverned() && GrowthProtectStopEnabled())
                      ? "STOP acima da entrada: " + DoubleToString(GrowthTierLockUsd(), 2) + " USD garantidos"
                      : "STOP na entrada (risco zero)";
            else
               step = "escada por armar: aguarda " + DoubleToString((GrowthStopGoverned() ? GrowthTierArmUsd() : LadderArmUsd), 2) + " USD";
      }

      string stopText = (sl > 0.0) ? DoubleToString(sl, (int)SymbolInfoInteger(symbol, SYMBOL_DIGITS))
                                   : "sem stop";

      // P1.3591 (v1.2.210) - MEDIDO em 12/11/2026 16:36: a linha por posicao
      // imprimia "alvo=162.24 USD" (o valor em DINHEIRO do TP de 1248 pts a
      // 0.13 lote) enquanto a linha master imprimia "alvo 10.00 USD" (o INPUT
      // LadderTpUsd). Com o PISO do P1.3570 o fecho em dinheiro usa
      // alvoUsd = MAX(LadderTpUsd, valor do TP), ou seja dispara aos 162.24 e
      // nao aos 10.00. Eram dois numeros com o nome "alvo" e so um decide a
      // saida. O campo passa a imprimir os dois: o valor do TP e o gatilho
      // EFETIVO do fecho em dinheiro. Isto e leitura de estado - nao decide
      // nada e nao altera alvo, stop, lote, spread nem regra de saida.
      string tpUsd = "-";

      if(tp > 0.0)
      {
         double tpDeclUsd = BriefUsdBetween(symbol, volume, openPrice, tp);

         tpUsd = DoubleToString(tpDeclUsd, 2) + " USD (TP)";

         if(EnableMoneyLadder)
         {
            double alvoEfetivo = (LadderTpUsd > tpDeclUsd) ? LadderTpUsd : tpDeclUsd;

            tpUsd += " | escada fecha a " + DoubleToString(alvoEfetivo, 2) + " USD";
         }
      }

      PrintFormat(
         "[RESUMO] #%I64u %s %s %.2f | flutuante %+.2f USD | %s | stop=%s | alvo=%s",
         ticket,
         symbol,
         (type == POSITION_TYPE_BUY ? "BUY" : "SELL"),
         volume,
         floating,
         step,
         stopText,
         tpUsd
      );
   }
}

#endif
