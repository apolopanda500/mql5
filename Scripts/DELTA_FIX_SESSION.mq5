//+------------------------------------------------------------------+
//| DELTA_FIX_SESSION.mq5                                            |
//| Correcao de MEDICAO do pico diario gravado pelo SessionState.    |
//|                                                                  |
//| DEFEITO MEDIDO em 11/11/2026 00:46:                              |
//|   Data\XAU_AI_PRO_session.csv                                    |
//|     113568614;2026.11.11;0;0;0;15160.94;1794375992               |
//|   conta 113568614, dia 2026.11.11, ZERO trades, e pico=15160.94  |
//|   com equity=12610.68 -> [RISCO] Drawdown atual: 16.82%          |
//|   contra MaxDrawdownPercent=6.0 e com 0 posicoes e 0 ordens.     |
//|                                                                  |
//| O que foi provado nesta sessao:                                  |
//|   - a GlobalVariable do RiskHub JA esta limpa:                   |
//|       XAI_PRO_RH_PEAK_2026314 = 12610.68 (= equity)              |
//|       XAI_PRO_RH_STARTBAL_2026314 = 12610.68                     |
//|       XAI_PRO_RH_TRADES_2026314 = 0.00                           |
//|   - o 15160.94 sobrevive em MEMORIA, por instancia do EA, e e    |
//|     reescrito no CSV a cada ~10 min ([SESSION] estado salvo).    |
//|   - duas instancias (GBPUSD, AUDUSD) falharam a restauracao      |
//|     ("[SESSION] nada a restaurar | motivo=sem linha valida") e   |
//|     arrancaram limpas -> o mesmo dia tem 16 picos diferentes.    |
//|                                                                  |
//| Logo: nenhum script limpa a memoria das instancias vivas. Este   |
//| script limpa o ARMAZENAMENTO, para que o proximo arranque do EA  |
//| (build 6316 pendente) restaure o pico CORRETO.                   |
//|                                                                  |
//| USO: correr IMEDIATAMENTE ANTES do reinicio do terminal/EA.      |
//|      Se for corrido agora, o EA reescreve 15160.94 em ~10 min.   |
//|                                                                  |
//| NAO toca em risco, margem, lote, SL/TP, posicoes nem ordens;     |
//| nao altera o binario do EA. Direcao conservadora: baixar o pico  |
//| deixa o freio de drawdown mais apertado, nunca mais frouxo.      |
//+------------------------------------------------------------------+
#property version   "1.00"
#property description "Repoe o pico diario no CSV de sessao ao equity atual (correr antes do reinicio)"

#define SESSION_FILE "Data\\XAU_AI_PRO_session.csv"

input bool OnlyIfPeakAboveEquity = true;   // So corrige quando o pico gravado estiver acima do equity

string DiaServidor()
{
   MqlDateTime dt;
   TimeToStruct(TimeCurrent(), dt);
   return(StringFormat("%04d.%02d.%02d", dt.year, dt.mon, dt.day));
}

void OnStart()
{
   double eq = AccountInfoDouble(ACCOUNT_EQUITY);
   long   login = (long)AccountInfoInteger(ACCOUNT_LOGIN);
   string hoje = DiaServidor();

   Print("[FIXSESSION] conta=", login,
         " | tipo=", (AccountInfoInteger(ACCOUNT_TRADE_MODE) == ACCOUNT_TRADE_MODE_DEMO ? "demo" : "NAO-demo"),
         " | equity=", DoubleToString(eq, 2),
         " | dia_servidor=", hoje);

   int h = FileOpen(SESSION_FILE, FILE_READ | FILE_TXT | FILE_ANSI | FILE_SHARE_READ | FILE_SHARE_WRITE);

   if(h == INVALID_HANDLE)
     {
      Print("[FIXSESSION] ABRIR FALHOU | erro=", GetLastError(), " | ficheiro=", SESSION_FILE);
      return;
     }

   string linhas[];
   int n = 0;
   ArrayResize(linhas, 64);

   while(!FileIsEnding(h))
     {
      string linha = FileReadString(h);

      if(StringLen(linha) == 0)
         continue;

      if(n >= ArraySize(linhas))
         ArrayResize(linhas, n + 64);

      linhas[n++] = linha;
     }

   FileClose(h);

   Print("[FIXSESSION] lidas=", n, " linhas");

   bool alterou = false;
   int  mudadas = 0;

   for(int i = 0; i < n; i++)
     {
      string part[];
      int k = StringSplit(linhas[i], ';', part);

      if(k < 6)
        {
         Print("[FIXSESSION] linha ignorada (", k, " campos): ", linhas[i]);
         continue;
        }

      Print("[FIXSESSION] linha ", i, " | conta=", part[0], " | dia=", part[1],
            " | pico=", part[5]);

      if((long)StringToInteger(part[0]) != login)
        {
         Print("[FIXSESSION]   -> outra conta, mantida");
         continue;
        }

      if(part[1] != hoje)
        {
         Print("[FIXSESSION]   -> outro dia, mantida");
         continue;
        }

      double pico = StringToDouble(part[5]);

      if(pico <= 0.0)
         pico = eq;

      if(OnlyIfPeakAboveEquity && pico <= eq)
        {
         Print("[FIXSESSION]   -> pico ja correto, nada a fazer");
         continue;
        }

      Print("[FIXSESSION]   -> CORRIGIR pico ", DoubleToString(pico, 2),
            " -> ", DoubleToString(eq, 2));

      part[5] = DoubleToString(eq, 2);

      string nova = "";
      int total = ArraySize(part);

      for(int j = 0; j < total; j++)
        {
         nova += part[j];

         if(j < total - 1)
            nova += ";";
        }

      linhas[i] = nova;
      alterou = true;
      mudadas++;
     }

   if(!alterou)
     {
      Print("[FIXSESSION] nada a corrigir");
      return;
     }

   h = FileOpen(SESSION_FILE, FILE_WRITE | FILE_TXT | FILE_ANSI | FILE_SHARE_READ | FILE_SHARE_WRITE);

   if(h == INVALID_HANDLE)
     {
      Print("[FIXSESSION] GRAVAR FALHOU | erro=", GetLastError());
      return;
     }

   for(int i = 0; i < n; i++)
      FileWrite(h, linhas[i]);

   FileClose(h);

   Print("[FIXSESSION] FIM | linhas_corrigidas=", mudadas,
         " | proximo arranque do EA restaura pico=", DoubleToString(eq, 2));
}
//+------------------------------------------------------------------+
