//+------------------------------------------------------------------+
//|                                                XAI_PIPE_FORCE.mq5|
//|  P1.3608 - entrega do bastao do pipeline do XAU_AI_PRO            |
//+------------------------------------------------------------------+
//  PORQUE ESTE SCRIPT EXISTE
//
//  PipelineIsMaster() (Core/TradePipeline.mqh:27) elege dono do pipeline
//  lendo duas GlobalVariables por conta:
//     XAI_PRO_PIPE_MASTER_<login>    = ChartID do dono
//     XAI_PRO_PIPE_MASTER_<login>_T  = TimeLocal() do ultimo batimento
//  A renovacao do arrendamento (180 s) acontece em dois sitios:
//     OnTick  (o dono varre o mercado)
//     OnTimer (30 s, independente de ticks)
//  O guarda REJEITA um dono apenas por MQL_TRADE_ALLOWED=0. Nao olha para
//  a cotacao. Resultado MEDIDO em 10/11/2026: o dono era o grafico USDRUB,
//  cuja cotacao morreu as 16:57:25; o OnTick dele nunca mais chegou ao
//  pipeline, mas o OnTimer renovava o batimento para sempre. Os outros 14
//  graficos ficaram em STANDBY e o scanner calou-se das 17:10:12 as 18:26.
//
//  MQL5 permite escrever estas chaves de fora: as GlobalVariables sao do
//  TERMINAL, nao do programa. E PipelineIsMaster() deixa passar a instancia
//  cujo ChartID ja esta na chave (`if(dono != me && ...) return(false)`),
//  logo basta escrever o ChartID escolhido + TimeLocal() para o bastao
//  mudar de maos no ciclo seguinte. Sem recompilar o EA, sem tocar em .chr,
//  regras, risco ou execucao - muda apenas QUEM corre o pipeline, que e
//  exactamente o que o guarda ja decide por permissao.
//
//  MODO PADRAO (InpAuto=true): so age se o dono actual estiver MORTO
//  (sem grafico, grafico sem o EA, ou tick mais velho que InpFreshSec).
//  E idempotente: correr isto varias vezes no dia nao faz nada enquanto o
//  dono tiver cotacao viva.
//
//  Nao envia ordens. Nao le nem altera posicoes. Nao escreve ficheiros.
//+------------------------------------------------------------------+
#property description "Entrega o bastao do pipeline do XAU_AI_PRO a uma instancia com cotacao viva (P1.3608)."
#property version   "1.01"

input bool InpAuto          = true;   // true = eleger sozinho um grafico com cotacao viva
input long InpMasterChartID = 0;      // dono forcado a mao (0 = nao usar)
input bool InpClear         = false;  // true = apagar as chaves (devolve o bastao a corrida)
input int  InpFreshSec      = 900;    // idade maxima do tick para poder ser dono

//--- idade do ultimo tick do simbolo, em segundos; -1 = sem leitura
long IdadeTick(const string simbolo)
  {
   MqlTick tk;
   if(!SymbolInfoTick(simbolo, tk))
      return(-1);
   if(tk.time <= 0)
      return(-1);
   return((long)TimeCurrent() - (long)tk.time);
  }

void OnStart()
  {
   if(MQLInfoInteger(MQL_TESTER))
     {
      Print("[PIPE] RECUSADO | a correr no Strategy Tester - o estado live nao e este");
      return;
     }

   long   login   = (long)AccountInfoInteger(ACCOUNT_LOGIN);
   string key     = "XAI_PRO_PIPE_MASTER_" + IntegerToString(login);
   string keyBeat = key + "_T";
   long   agora   = (long)TimeLocal();   // o EA compara com TimeLocal(): o batimento tem de estar na mesma escala

   Print("[PIPE] START | conta=", login, " | esta_instancia=", ChartID(),
         " | guarda_activo=", (GlobalVariableCheck(key) ? "sim" : "nao"),
         " | auto=", (InpAuto ? "sim" : "nao"));

//--- 1) estado ANTES
   bool temDono = GlobalVariableCheck(key);
   bool temBeat = GlobalVariableCheck(keyBeat);
   long dono    = (temDono ? (long)GlobalVariableGet(key)     : 0);
   long ultimo  = (temBeat ? (long)GlobalVariableGet(keyBeat) : 0);
   long idade   = (ultimo > 0 ? agora - ultimo : -1);
   Print("[PIPE] ANTES | dono=", dono, " | batimento=", ultimo, " | idade=", idade,
         "s | ttl=180s | estado=",
         (!temDono || !temBeat ? "SEM DONO PUBLICADO" : (idade < 180 ? "DONO VIVO (arrendamento)" : "DONO EXPIRADO")));

//--- 2) censo da frota: quem tem o EA e quem tem cotacao viva
   long   melhorChart = 0;
   string melhorSim   = "";
   long   melhorIdade = 0;
   long   idadeDono   = -1;
   string simDono     = "";
   int    comEA       = 0;

   for(long ch = ChartFirst(); ch >= 0; ch = ChartNext(ch))
     {
      string sim = ChartSymbol(ch);
      string exp = ChartGetString(ch, CHART_EXPERT_NAME);
      bool   temEA = (StringFind(exp, "XAU_AI_PRO") >= 0);
      long   id = IdadeTick(sim);

      if(temEA)
         comEA++;

      if(ch == dono)
        {
         simDono   = sim;
         idadeDono = id;
        }

      Print("[PIPE] CENSO | chart=", ch, " | ", sim, " ", EnumToString((ENUM_TIMEFRAMES)ChartPeriod(ch)),
            " | EA=", (temEA ? exp : "NAO"), " | idade_tick=", id, "s",
            " | dono=", (ch == dono ? "SIM" : "nao"));

      //--- candidato: tem o EA, nao e o dono actual, cotacao dentro do limite
      if(temEA && ch != dono && id >= 0 && id <= InpFreshSec)
        {
         if(melhorChart == 0 || id < melhorIdade)
           {
            melhorChart = ch;
            melhorSim   = sim;
            melhorIdade = id;
           }
        }
     }

   Print("[PIPE] FROTA | graficos_com_EA=", comEA, " | dono_symbol=", simDono,
         " | dono_idade_tick=", idadeDono, "s | melhor_candidato=", melhorChart,
         " (", melhorSim, ", ", melhorIdade, "s)");

//--- 3) acao
   if(InpClear)
     {
      if(temDono)
         GlobalVariableDel(key);
      if(temBeat)
         GlobalVariableDel(keyBeat);
      Print("[PIPE] ACAO | chaves apagadas | o bastao fica livre: a proxima instancia que chamar PipelineIsMaster() assume (corrida de 15)");
     }
   else
     {
      long alvo     = InpMasterChartID;
      bool decidido = false;

      if(alvo <= 0 && InpAuto)
        {
         bool donoVivoNaCotacao = (dono > 0 && idadeDono >= 0 && idadeDono <= InpFreshSec);
         if(donoVivoNaCotacao)
           {
            decidido = true;
            Print("[PIPE] ACAO | nenhuma | o dono ", dono, " (", simDono, ") tem cotacao viva ha ",
                  idadeDono, "s - nada a corrigir");
           }
         else
            alvo = melhorChart;
        }

      if(!decidido)
        {
         if(alvo <= 0)
            Print("[PIPE] ACAO | nenhuma | sem candidato com cotacao viva (InpFreshSec=", InpFreshSec, ")");
         else
           {
            if(alvo == dono)
               Print("[PIPE] ACAO | renovar | o dono ja e ", alvo, " - so o batimento e refrescado");
            GlobalVariableSet(key,     (double)alvo);
            GlobalVariableSet(keyBeat, (double)agora);
            Print("[PIPE] ACAO | bastao entregue | dono_anterior=", dono, " | dono_novo=", alvo,
                  " (", (alvo == melhorChart ? melhorSim : "forcado"), ") | batimento=", agora);
           }
        }
     }

//--- 4) estado DEPOIS
   long donoDepois   = (GlobalVariableCheck(key)     ? (long)GlobalVariableGet(key)     : 0);
   long ultimoDepois = (GlobalVariableCheck(keyBeat) ? (long)GlobalVariableGet(keyBeat) : 0);
   Print("[PIPE] DEPOIS | dono=", donoDepois, " | batimento=", ultimoDepois,
         " | idade=", (ultimoDepois > 0 ? agora - ultimoDepois : -1), "s");
   Print("[PIPE] DONE | prova em flight: [PIPELINE] INICIO/FINALIZADO do novo dono e o regresso de [SCANNER]/[DIAGSCAN] ao journal");
  }
//+------------------------------------------------------------------+
