//+------------------------------------------------------------------+
//|                                                XAI_PipeProbe.mq5 |
//|  Sonda READ-ONLY do estado do pipeline do XAU_AI_PRO             |
//|                                                                  |
//|  O QUE FAZ                                                       |
//|   - le as GlobalVariable do bastao do pipeline e do marcador do  |
//|     [DIAGSCAN] e publica dono, batimento e idade em segundos;    |
//|   - publica os bits de permissao e a contagem de posicoes/ordens;|
//|   - faz um censo das chaves XAI_PRO_* com valor e idade.         |
//|                                                                  |
//|  O QUE NAO FAZ                                                   |
//|   - nao cria nem altera GlobalVariable (so GlobalVariableCheck/  |
//|     GlobalVariableGet);                                          |
//|   - nao escreve ficheiros, nao abre ordens, nao toca em SL/TP;   |
//|   - nao chama nenhum metodo de negociacao.                       |
//|                                                                  |
//|  USO: arrastar no grafico do EA (o mestre) e ler o journal.      |
//|  NOTA P1.3590: num SCRIPT o bit MQL_TRADE_ALLOWED responde pela  |
//|  permissao do TERMINAL; o bit por GRAFICO so e legivel dentro do |
//|  EA. Por isso a linha [PROBE] BITS avisa qual esta a ser lida.   |
//+------------------------------------------------------------------+
#property copyright   "XAU_AI_PRO"
#property version     "1.00"
#property description "Sonda read-only: bastao do pipeline, batimento e censo de GlobalVariables"
#property script_show_inputs

input int  MaxKeys    = 40;     // Maximo de chaves listadas no censo
input bool ListarTodas = false; // true = lista todas as chaves, nao so as XAI_PRO_*

//+------------------------------------------------------------------+
void OnStart()
{
   long     login    = (long)AccountInfoInteger(ACCOUNT_LOGIN);
   datetime agoraLoc = (datetime)TimeLocal();
   datetime agoraSer = (datetime)TimeCurrent();

   Print("[PROBE] INICIO | conta=", login,
         " | grafico=", ChartID(),
         " | simbolo=", _Symbol,
         " | TimeLocal=", TimeToString(agoraLoc, TIME_DATE | TIME_SECONDS),
         " | TimeCurrent=", TimeToString(agoraSer, TIME_DATE | TIME_SECONDS),
         " | READ-ONLY (nada e escrito nem alterado)");

   //---------------------------------------------------------------
   // 1) Bastao do pipeline (Core/TradePipeline.mqh, PipelineIsMaster)
   //---------------------------------------------------------------
   string kMaster = "XAI_PRO_PIPE_MASTER_" + IntegerToString(login);
   string kBeat   = kMaster + "_T";

   bool temMaster = GlobalVariableCheck(kMaster);
   bool temBeat   = GlobalVariableCheck(kBeat);

   if(temMaster || temBeat)
     {
      long     dono = (long)GlobalVariableGet(kMaster);
      datetime beat = (datetime)GlobalVariableGet(kBeat);
      long     idade = (long)(agoraLoc - beat);

      Print("[PROBE] PIPELINE | chave=", kMaster,
            " | existe=", (temMaster ? "sim" : "nao"),
            " | dono_chartid=", dono,
            " | este_grafico=", ChartID(),
            " | sou_dono=", ((long)ChartID() == dono ? "sim" : "nao"),
            " | batimento=", TimeToString(beat, TIME_DATE | TIME_SECONDS),
            " | idade_s=", idade,
            " | TTL_s=", 180,
            " | bastao_fresco=", (idade < 180 ? "sim" : "nao"));
     }
   else
     {
      Print("[PROBE] PIPELINE | chaves ausentes | dono nunca publicado nesta sessao",
            " | (PipelineIsMaster grava na 1a chamada de RunTradePipeline)");
     }

   //---------------------------------------------------------------
   // 2) Marcador do [DIAGSCAN] (Core/MarketScanner.mqh, ReadOnlyScanTick)
   //---------------------------------------------------------------
   string kDiag = "XAI_PRO_DIAGSCAN_" + IntegerToString(login);

   if(GlobalVariableCheck(kDiag))
     {
      datetime marca = (datetime)GlobalVariableGet(kDiag);
      long     idade = (long)(agoraLoc - marca);

      Print("[PROBE] DIAGSCAN | chave=", kDiag,
            " | ultima_varredura=", TimeToString(marca, TIME_DATE | TIME_SECONDS),
            " | idade_s=", idade,
            " | janela_s=", 300,
            " | (so avanca quando o portao do grafico esta FECHADO)");
     }
   else
     {
      Print("[PROBE] DIAGSCAN | chave ausente | a varredura SO LEITURA nunca correu nesta sessao",
            " | leitura: o portao do grafico esteve aberto desde o arranque");
     }

   //---------------------------------------------------------------
   // 3) Bits de permissao, conta e exposicao
   //---------------------------------------------------------------
   Print("[PROBE] BITS | MQL_TRADE_ALLOWED(script=TERMINAL)=", MQLInfoInteger(MQL_TRADE_ALLOWED),
         " | TERMINAL_TRADE_ALLOWED=", TerminalInfoInteger(TERMINAL_TRADE_ALLOWED),
         " | ACCOUNT_TRADE_ALLOWED=", AccountInfoInteger(ACCOUNT_TRADE_ALLOWED),
         " | ACCOUNT_TRADE_EXPERT=", AccountInfoInteger(ACCOUNT_TRADE_EXPERT),
         " | ACCOUNT_TRADE_MODE=", AccountInfoInteger(ACCOUNT_TRADE_MODE),
         " | TERMINAL_CONNECTED=", TerminalInfoInteger(TERMINAL_CONNECTED));

   Print("[PROBE] CONTA | saldo=", DoubleToString(AccountInfoDouble(ACCOUNT_BALANCE), 2),
         " | equity=", DoubleToString(AccountInfoDouble(ACCOUNT_EQUITY), 2),
         " | margem=", DoubleToString(AccountInfoDouble(ACCOUNT_MARGIN), 2),
         " | margem_livre=", DoubleToString(AccountInfoDouble(ACCOUNT_MARGIN_FREE), 2),
         " | posicoes=", PositionsTotal(),
         " | ordens=", OrdersTotal(),
         " | moeda=", AccountInfoString(ACCOUNT_CURRENCY));

   //---------------------------------------------------------------
   // 4) Censo das chaves (XAI_PRO_* por omissao)
   //---------------------------------------------------------------
   int total     = GlobalVariablesTotal();
   int mostrados = 0;
   int xai       = 0;
   int outros    = 0;

   Print("[PROBE] GLOBALVARS | total=", total,
         " | filtro=", (ListarTodas ? "TODAS" : "prefixo XAI_PRO_"),
         " | maximo_listado=", MaxKeys);

   for(int i = 0; i < total; i++)
     {
      string nome = GlobalVariableName(i);

      if(nome == "")
         continue;

      bool daCasa = (StringFind(nome, "XAI_PRO_") == 0);

      if(daCasa)
         xai++;
      else
         outros++;

      if(!ListarTodas && !daCasa)
         continue;

      if(mostrados >= MaxKeys)
         continue;

      double valor = GlobalVariableGet(nome);
      string idadeTxt = "";

      // Chaves terminadas em _T guardam um relogio (TimeLocal ou TimeCurrent)
      if(StringSubstr(nome, StringLen(nome) - 2, 2) == "_T" && valor > 0.0)
        {
         datetime quando = (datetime)valor;
         idadeTxt = " | quando=" + TimeToString(quando, TIME_DATE | TIME_SECONDS) +
                    " | idade_s=" + IntegerToString((long)(agoraLoc - quando));
        }

      Print("[PROBE] GV | ", nome, " = ", DoubleToString(valor, 0), idadeTxt);

      mostrados++;
     }

   Print("[PROBE] CENSO | xai_pro=", xai,
         " | outros=", outros,
         " | listados=", mostrados,
         " | truncado=", (mostrados >= MaxKeys ? "sim" : "nao"));

   //---------------------------------------------------------------
   // 5) Estado do simbolo deste grafico (leitura de mercado)
   //---------------------------------------------------------------
   double bid = SymbolInfoDouble(_Symbol, SYMBOL_BID);
   double ask = SymbolInfoDouble(_Symbol, SYMBOL_ASK);
   long   tickTime = (long)SymbolInfoInteger(_Symbol, SYMBOL_TIME);
   long   idadeTick = (tickTime > 0 ? (long)(TimeCurrent() - (datetime)tickTime) : -1);

   Print("[PROBE] SIMBOLO | ", _Symbol,
         " | bid=", DoubleToString(bid, _Digits),
         " | ask=", DoubleToString(ask, _Digits),
         " | spread_pontos=", DoubleToString((ask - bid) / _Point, 0),
         " | ultimo_tick_servidor=", TimeToString((datetime)tickTime, TIME_DATE | TIME_SECONDS),
         " | idade_tick_s=", idadeTick,
         " | digits=", _Digits,
         " | point=", DoubleToString(_Point, 8));

   Print("[PROBE] FIM | sonda concluida | nenhuma escrita, nenhuma ordem");
  }
//+------------------------------------------------------------------+
