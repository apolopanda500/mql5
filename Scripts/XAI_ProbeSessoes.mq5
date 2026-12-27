//+------------------------------------------------------------------+
//| XAI_ProbeSessoes.mq5                                             |
//| Sonda de DIAGNOSTICO: publica as sessoes de negociacao que a      |
//| corretora informa para o simbolo do grafico, o estado do modo de  |
//| negociacao e a idade do ultimo tick.                             |
//|                                                                  |
//| Nao negocia, nao altera configuracao, nao toca em ordem.         |
//| Existe para responder a uma pergunta medida: por que            |
//| CStalenessGuard::MercadoAberto() diz ABERTO num sabado com       |
//| cotacao de dois dias? (journal de 26/12/2026, GOLD,             |
//| "[FEED] REANIMACAO FALHOU (timer) | idade=179787s")             |
//+------------------------------------------------------------------+
#property script_show_inputs
#property strict

input bool InpProbeTodasSessoes = true; // publicar as 8 sessoes de cada dia

void OnStart()
{
   string simbolo = _Symbol;
   Print("[PROBE] INICIO | simbolo=", simbolo,
         " | TimeTradeServer=", TimeToString(TimeTradeServer(), TIME_DATE|TIME_SECONDS),
         " | TimeLocal=", TimeToString(TimeLocal(), TIME_DATE|TIME_SECONDS),
         " | TimeCurrent=", TimeToString(TimeCurrent(), TIME_DATE|TIME_SECONDS));

   MqlDateTime relogio;
   TimeToStruct(TimeTradeServer(), relogio);
   Print("[PROBE] dia_da_semana_servidor=", (int)relogio.day_of_week,
         " (0=domingo,1=segunda,...,6=sabado)");

   bool seleccionado = SymbolSelect(simbolo, true);
   Print("[PROBE] SymbolSelect=", seleccionado,
         " | visible=", (SymbolInfoInteger(simbolo, SYMBOL_SELECT) ? "sim" : "nao"),
         " | trade_mode=", (long)SymbolInfoInteger(simbolo, SYMBOL_TRADE_MODE),
         " | sector=", SymbolInfoString(simbolo, SYMBOL_SECTOR_NAME),
         " | industry=", SymbolInfoString(simbolo, SYMBOL_INDUSTRY_NAME),
         " | path=", SymbolInfoString(simbolo, SYMBOL_PATH));

   MqlTick tick;
   if(SymbolInfoTick(simbolo, tick))
     {
      int idade = (int)(TimeTradeServer() - tick.time);
      Print("[PROBE] TICK | time=", TimeToString(tick.time, TIME_DATE|TIME_SECONDS),
            " | bid=", DoubleToString(tick.bid, _Digits),
            " | idade_s=", idade);
     }
   else
      Print("[PROBE] TICK | SymbolInfoTick FALHOU");

   int totalSessoes = 0;
   int diasComSessao = 0;

   for(int dia = 0; dia < 7; dia++)
     {
      int nesteDia = 0;
      string linha = "";

      for(uint indice = 0; indice < 8; indice++)
        {
         datetime inicio = 0;
         datetime fim    = 0;

         if(!SymbolInfoSessionTrade(simbolo, (ENUM_DAY_OF_WEEK)dia, indice, inicio, fim))
            break;

         nesteDia++;
         totalSessoes++;

         long de  = (long)inicio % 86400;
         long ate = (long)fim    % 86400;

         if(de  < 0) de  += 86400;
         if(ate < 0) ate += 86400;

         linha += StringFormat(" [%u] %02d:%02d-%02d:%02d",
                               indice,
                               (int)(de / 3600), (int)((de % 3600) / 60),
                               (int)(ate / 3600), (int)((ate % 3600) / 60));
        }

      if(nesteDia > 0)
         diasComSessao++;

      if(InpProbeTodasSessoes)
         Print("[PROBE] SESSAO dia=", dia, " | sessoes=", nesteDia, linha);
     }

   Print("[PROBE] RESUMO | dias_com_sessao=", diasComSessao,
         " | total_sessoes=", totalSessoes,
         " | se_zero_entao_MercadoAberto_devolve_TRUE (fail-safe)");

   Print("[PROBE] FIM");
}
