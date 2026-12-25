//+------------------------------------------------------------------+
//|                                              MT5_Adapter_EA.mq5  |
//|  Adaptador MT5 -> gateway externo.                               |
//|                                                                  |
//|  DIRECAO 1 (saida): o EA faz POST /poll e publica o estado da     |
//|  conta, posicoes e cotacoes.                                     |
//|  DIRECAO 2 (entrada): o gateway responde com uma lista de         |
//|  comandos. Cada comando e assinado com SHA-256 usando um segredo  |
//|  partilhado que NUNCA viaja no corpo do pedido.                   |
//|                                                                  |
//|  SEGURANCA: AllowTrading=false por omissao. Com a chave de        |
//|  negociacao desligada o EA so LÊ estado; nenhuma acao daqui toca  |
//|  em posicao, SL, TP ou ordem.                                     |
//|                                                                  |
//|  NAO e um sistema de trading: nao gera sinais e nao promete       |
//|  lucro. E um adaptador.                                          |
//+------------------------------------------------------------------+
#property copyright "MetaTrader Assistant"
#property version   "1.00"
#property description "Adaptador MT5: publica estado por WebRequest e executa comandos assinados (SHA-256). Read-only por omissao."

#include <Trade\Trade.mqh>

#define ADP_VERSION      "1.00"
#define ADP_MAX_SEEN     100     // ids lembrados para idempotencia
#define ADP_MAX_LOGKEYS  24      // chaves de throttle de log

//==================================================================
// 1. GATEWAY (WebRequest de saida)
//==================================================================
input group "1. Gateway (WebRequest de saida)"
input string AdapterBaseUrl     = "http://127.0.0.1:8787"; // URL base (tem de estar na allowlist do terminal)
input string PathPoll           = "/poll";                 // rota de polling
input string PathResult         = "/result";               // rota de resultado
input int    PollSeconds        = 5;                       // intervalo de polling (minimo 2 s)
input int    HttpTimeoutMs      = 4000;                    // timeout HTTP (ms)

//==================================================================
// 2. AUTENTICACAO
//==================================================================
input group "2. Autenticacao"
input string AdapterKeyId       = "mt5-adapter-01";        // identificador da chave enviado ao gateway
input string AdapterSecret      = "";                      // segredo partilhado (>=16 caracteres; NAO vai no corpo)
input string SecretFile         = "MT5_Adapter\\secret.key"; // lido de MQL5\Files quando AdapterSecret esta vazio
input int    MaxCommandsPerPoll = 5;                       // comandos executados por ciclo

//==================================================================
// 3. IDENTIDADE
//==================================================================
input group "3. Identidade"
input long   AdapterMagic       = 2026002;                 // magic das ordens do adaptador
input string AdapterComment     = "MT5ADP";                // comentario das ordens
input int    DeviationPoints    = 20;                      // desvio maximo (pontos)

//==================================================================
// 4. LEITURA
//==================================================================
input group "4. Leitura"
input bool   SendAccount        = true;                    // publicar conta
input bool   SendPositions      = true;                    // publicar posicoes
input bool   SendQuotes         = true;                    // publicar cotacoes
input string QuoteSymbols       = "";                      // simbolos separados por virgula (vazio = simbolo do grafico)
input int    HistoryDaysMax     = 7;                       // janela maxima do comando "history"

//==================================================================
// 5. NEGOCIACAO (desligada por omissao)
//==================================================================
input group "5. Negociacao (desligada por omissao)"
input bool   AllowTrading       = false;                   // chave mestra de negociacao
input bool   AllowMarketOrders  = false;                   // permitir buy/sell a mercado
input bool   RequireStopLoss    = true;                    // recusar ordem sem SL
input double MaxLotPerOrder     = 0.10;                    // lote maximo por ordem
input int    MaxOpenPositions   = 1;                       // posicoes simultaneas do adaptador
input int    MaxTradesPerDay    = 5;                       // entradas por dia do adaptador
input double MaxDailyLossUsd    = 3.0;                     // perda diaria maxima (0 = sem limite)
input double MaxSpreadPoints    = 0.0;                      // spread maximo em pontos (0 = sem limite)
input bool   AllowCloseForeign  = false;                   // fechar posicoes de outros magics
input bool   AllowModifyForeign = false;                   // alterar SL/TP de outros magics

//==================================================================
// 6. DIAGNOSTICO
//==================================================================
input group "6. Diagnostico"
input bool   VerboseLog         = true;                    // log detalhado no journal
input int    LogThrottleSec     = 30;                      // throttle das mensagens repetidas (s)

//==================================================================
// ESTADO GLOBAL
//==================================================================
CTrade   g_trade;

bool     g_configOk        = true;
string   g_secret          = "";   // segredo efetivo (input ou ficheiro em MQL5\Files)
bool     g_tester          = false;
long     g_pollCount       = 0;
long     g_cmdCount        = 0;
long     g_httpFails       = 0;
long     g_pollFails       = 0;   // polls sem resposta (acumulado)
long     g_pollFailStreak  = 0;   // polls falhados desde o ultimo sucesso
string   g_seenIds[];
int      g_seenCount       = 0;
string   g_logKeys[];
datetime g_logWhen[];

//==================================================================
// UTILITARIOS
//==================================================================
string BoolStr(const bool v)
  {
   return (v ? "true" : "false");
  }

// Motivo legivel de uma falha de WebRequest. Valores fora de 100..599 nao sao
// codigos HTTP: 1001/1003 sao transporte, 4060 e allowlist, -1 e falha geral.
string HttpFailHint(const int code)
  {
   if(code == 4060)
      return "URL fora da allowlist do terminal (Ferramentas > Opcoes > Expert Advisors)";

   if(code < 100 || code > 599)
      return "transporte: gateway ausente, porta fechada ou allowlist em falta";

   return "o gateway respondeu com HTTP de erro";
  }

string NowTs()
  {
   return TimeToString(TimeCurrent(), TIME_DATE | TIME_SECONDS);
  }

//------------------------------------------------------------------
// Nonce: monotona o suficiente para nao colidir dentro do mesmo
// segundo (TimeLocal + tick count do processo).
//------------------------------------------------------------------
string Nonce()
  {
   return IntegerToString((long)TimeLocal()) + "-" + IntegerToString((long)GetTickCount());
  }

//------------------------------------------------------------------
// Escapa o minimo necessario para um JSON de uma linha. Tambem
// remove caracteres de controlo: o protocolo nao os admite.
//------------------------------------------------------------------
string JsonEsc(const string src)
  {
   string out = "";
   const int n = StringLen(src);

   for(int i = 0; i < n; i++)
     {
      const ushort ch = StringGetCharacter(src, i);

      if(ch == '"')
         out += "\\\"";
      else if(ch == '\\')
         out += "\\\\";
      else if(ch == '\n')
         out += "\\n";
      else if(ch == '\r')
         out += "\\r";
      else if(ch < 32)
         continue;
      else
         out += ShortToString(ch);
     }

   return out;
  }

string HexEncode(const uchar &data[])
  {
   string out = "";
   const int n = ArraySize(data);

   for(int i = 0; i < n; i++)
      out += StringFormat("%02x", (int)data[i]);

   return out;
  }

//------------------------------------------------------------------
// SHA-256 hexadecimal de um texto UTF-8.
// Usado como primitivo da assinatura partilhada com o gateway:
//   sig = SHA256(segredo + "|" + campo1 + "|" + campo2 + ...)
// NAO e HMAC (RFC 2104): o MQL5 nao expoe um primitivo HMAC
// verificavel em build de producao, portanto a construcao e explicita
// e reproduzivel em Python com hashlib.sha256.
//------------------------------------------------------------------
string Sha256Hex(const string text)
  {
   uchar data[], key[], hash[];
   int n = StringToCharArray(text, data, 0, -1, CP_UTF8);

   if(n > 0)
      n--;                       // remove o terminador nulo

   if(n > 0)
      ArrayResize(data, n);

   const int h = CryptEncode(CRYPT_HASH_SHA256, data, key, hash);

   if(h <= 0)
     {
      PrintFormat("[ADP] SHA256 falhou | erro=%d | a autenticacao fica inoperante", GetLastError());
      return "";
     }

   return HexEncode(hash);
  }

//------------------------------------------------------------------
// Log com throttle por chave (nunca inunda o journal).
//------------------------------------------------------------------
bool LogGate(const string key, const int sec)
  {
   const datetime now = TimeLocal();

   for(int i = 0; i < ArraySize(g_logKeys); i++)
     {
      if(g_logKeys[i] == key)
        {
         if(now - g_logWhen[i] < sec)
            return false;

         g_logWhen[i] = now;
         return true;
        }
     }

   if(ArraySize(g_logKeys) < ADP_MAX_LOGKEYS)
     {
      const int idx = ArraySize(g_logKeys);
      ArrayResize(g_logKeys, idx + 1);
      ArrayResize(g_logWhen, idx + 1);
      g_logKeys[idx] = key;
      g_logWhen[idx] = now;
     }

   return true;
  }

//------------------------------------------------------------------
// args = "chave=valor;chave=valor"
//------------------------------------------------------------------
string ArgGet(const string args, const string key)
  {
   if(StringLen(args) == 0)
      return "";

   string parts[];
   const int n = StringSplit(args, (ushort)';', parts);

   for(int i = 0; i < n; i++)
     {
      string kv[];

      if(StringSplit(parts[i], (ushort)'=', kv) == 2 && kv[0] == key)
         return kv[1];
     }

   return "";
  }

double ArgDouble(const string args, const string key, const double def)
  {
   const string v = ArgGet(args, key);

   if(StringLen(v) == 0)
      return def;

   return StringToDouble(v);
  }

long ArgLong(const string args, const string key, const long def)
  {
   const string v = ArgGet(args, key);

   if(StringLen(v) == 0)
      return def;

   return StringToInteger(v);
  }

//------------------------------------------------------------------
// Le um campo de um objeto JSON PLANO (sem objetos aninhados).
// O protocolo garante essa forma: {"id":"..","action":"..","args":".."}
//------------------------------------------------------------------
string JField(const string obj, const string key)
  {
   const string pat = "\"" + key + "\"";
   int p = StringFind(obj, pat);

   if(p < 0)
      return "";

   p = StringFind(obj, ":", p + StringLen(pat));

   if(p < 0)
      return "";

   p++;

   while(p < StringLen(obj))
     {
      const ushort ch = StringGetCharacter(obj, p);

      if(ch != ' ' && ch != '\t' && ch != '\n' && ch != '\r')
         break;

      p++;
     }

   if(p >= StringLen(obj))
      return "";

   if(StringGetCharacter(obj, p) == '"')
     {
      string out = "";

      for(int i = p + 1; i < StringLen(obj); i++)
        {
         const ushort ch = StringGetCharacter(obj, i);

         if(ch == '\\')
           {
            i++;

            if(i < StringLen(obj))
               out += ShortToString(StringGetCharacter(obj, i));

            continue;
           }

         if(ch == '"')
            break;

         out += ShortToString(ch);
        }

      return out;
     }

   int e = p;

   while(e < StringLen(obj))
     {
      const ushort ch = StringGetCharacter(obj, e);

      if(ch == ',' || ch == '}' || ch == ']' || ch == '\n' || ch == '\r')
         break;

      e++;
     }

   string raw = StringSubstr(obj, p, e - p);
   StringTrimLeft(raw);
   StringTrimRight(raw);

   return raw;
  }

//------------------------------------------------------------------
// Extrai os objetos de "commands":[{...},{...}]
// Conta chavetas e respeita strings: um "}" dentro de aspas nao fecha.
//------------------------------------------------------------------
int ParseCommands(const string json, string &out[])
  {
   ArrayResize(out, 0);

   const int p = StringFind(json, "\"commands\"");

   if(p < 0)
      return 0;

   const int q = StringFind(json, "[", p);

   if(q < 0)
      return 0;

   int depth = 0;
   int start = -1;
   bool inStr = false;
   bool esc = false;

   for(int i = q + 1; i < StringLen(json); i++)
     {
      const ushort ch = StringGetCharacter(json, i);

      if(inStr)
        {
         if(esc)
            esc = false;
         else if(ch == '\\')
            esc = true;
         else if(ch == '"')
            inStr = false;

         continue;
        }

      if(ch == '"')
        {
         inStr = true;
         continue;
        }

      if(ch == '{')
        {
         if(depth == 0)
            start = i;

         depth++;
         continue;
        }

      if(ch == '}')
        {
         depth--;

         if(depth <= 0)
           {
            if(start >= 0)
              {
               const int idx = ArraySize(out);
               ArrayResize(out, idx + 1);
               out[idx] = StringSubstr(json, start, i - start + 1);
               start = -1;
              }

            depth = 0;
           }

         continue;
        }

      if(ch == ']' && depth == 0)
         break;
     }

   return ArraySize(out);
  }

//==================================================================
// IDEMPOTENCIA (persistida: sobrevive a reattach/restart)
//==================================================================
string SeenFileName()
  {
   return (g_tester ? "MT5_Adapter\\seen_ids.tester.txt" : "MT5_Adapter\\seen_ids.txt");
  }

bool SeenLoad()
  {
   ArrayResize(g_seenIds, 0);
   g_seenCount = 0;

   const int h = FileOpen(SeenFileName(), FILE_READ | FILE_TXT | FILE_ANSI);

   if(h == INVALID_HANDLE)
      return false;

   while(!FileIsEnding(h))
     {
      string line = FileReadString(h);
      StringTrimLeft(line);
      StringTrimRight(line);

      if(StringLen(line) == 0 || line == "MT5_ADAPTER_SEEN_V1")
         continue;

      const int idx = ArraySize(g_seenIds);
      ArrayResize(g_seenIds, idx + 1);
      g_seenIds[idx] = line;
     }

   FileClose(h);
   g_seenCount = ArraySize(g_seenIds);

   return (g_seenCount > 0);
  }

bool SeenSave()
  {
   FolderCreate("MT5_Adapter");

   const int h = FileOpen(SeenFileName(), FILE_WRITE | FILE_TXT | FILE_ANSI);

   if(h == INVALID_HANDLE)
      return false;

   FileWriteString(h, "MT5_ADAPTER_SEEN_V1\r\n");

   const int total = ArraySize(g_seenIds);
   const int from  = (total > ADP_MAX_SEEN ? total - ADP_MAX_SEEN : 0);

   for(int i = from; i < total; i++)
      FileWriteString(h, g_seenIds[i] + "\r\n");

   FileFlush(h);
   FileClose(h);
   return true;
  }

bool SeenContains(const string id)
  {
   for(int i = 0; i < ArraySize(g_seenIds); i++)
      if(g_seenIds[i] == id)
         return true;

   return false;
  }

void SeenAdd(const string id)
  {
   if(StringLen(id) == 0)
      return;

   if(SeenContains(id))
      return;

   const int idx = ArraySize(g_seenIds);
   ArrayResize(g_seenIds, idx + 1);
   g_seenIds[idx] = id;

   if(ArraySize(g_seenIds) > ADP_MAX_SEEN * 2)
     {
      string compact[];
      ArrayResize(compact, ADP_MAX_SEEN);
      const int from = ArraySize(g_seenIds) - ADP_MAX_SEEN;

      for(int i = 0; i < ADP_MAX_SEEN; i++)
         compact[i] = g_seenIds[from + i];

      ArrayResize(g_seenIds, ADP_MAX_SEEN);

      for(int i = 0; i < ADP_MAX_SEEN; i++)
         g_seenIds[i] = compact[i];
     }

   SeenSave();
   g_seenCount = ArraySize(g_seenIds);
  }

//==================================================================
// HTTP (WebRequest de saida)
//==================================================================
bool HttpPost(const string path, const string body, string &response, int &httpCode)
  {
   response = "";
   httpCode = 0;

   if(StringLen(AdapterBaseUrl) == 0)
      return false;

   const string url = AdapterBaseUrl + path;
   const string headers = "Content-Type: application/json\r\n"
                          "X-Key-Id: " + AdapterKeyId + "\r\n"
                          "Accept: application/json\r\n";

   uchar src[];
   int n = StringToCharArray(body, src, 0, -1, CP_UTF8);

   if(n > 0)
      n--;

   char data[];

   if(n > 0)
     {
      ArrayResize(data, n);

      for(int i = 0; i < n; i++)
         data[i] = (char)src[i];
     }

   char result[];
   string resultHeaders = "";

   const int code = WebRequest("POST", url, headers, HttpTimeoutMs, data, result, resultHeaders);

   // WebRequest devolve o codigo HTTP quando o gateway responde. Valores fora
   // da faixa 100..599 (1001/1003 de transporte, 4060 de allowlist, -1 de falha
   // geral) sao falhas de ligacao: contam em g_httpFails e o codigo fica
   // preservado em httpCode para o chamador reportar o motivo real.
   if(code < 100 || code > 599)
     {
      g_httpFails++;
      httpCode = code;
      return false;
     }

   httpCode = code;

   uchar dst[];
   const int rn = ArraySize(result);

   if(rn > 0)
     {
      ArrayResize(dst, rn);

      for(int i = 0; i < rn; i++)
         dst[i] = (uchar)result[i];

      response = CharArrayToString(dst, 0, -1, CP_UTF8);
     }

   return (code >= 200 && code < 300);
  }

//------------------------------------------------------------------
// Assinatura dos pedidos do EA: SHA256(segredo|ts|nonce|payload)
//------------------------------------------------------------------
string SignPayload(const string ts, const string nonce, const string payload)
  {
   return Sha256Hex(g_secret + "|" + ts + "|" + nonce + "|" + payload);
  }

//==================================================================
// ESTADO PUBLICADO
//==================================================================
string AccountJson()
  {
   if(!SendAccount)
      return "";

   return StringFormat("\"balance\":%.2f,\"equity\":%.2f,\"margin\":%.2f,\"margin_free\":%.2f,\"profit\":%.2f,\"currency\":\"%s\",\"leverage\":%d,\"trade_allowed\":%s,\"expert_allowed\":%s,\"mql_allowed\":%s",
                       AccountInfoDouble(ACCOUNT_BALANCE),
                       AccountInfoDouble(ACCOUNT_EQUITY),
                       AccountInfoDouble(ACCOUNT_MARGIN),
                       AccountInfoDouble(ACCOUNT_MARGIN_FREE),
                       AccountInfoDouble(ACCOUNT_PROFIT),
                       JsonEsc(AccountInfoString(ACCOUNT_CURRENCY)),
                       (int)AccountInfoInteger(ACCOUNT_LEVERAGE),
                       BoolStr((bool)AccountInfoInteger(ACCOUNT_TRADE_ALLOWED)),
                       BoolStr((bool)AccountInfoInteger(ACCOUNT_TRADE_EXPERT)),
                       BoolStr((bool)MQLInfoInteger(MQL_TRADE_ALLOWED)));
  }

string TerminalJson()
  {
   return StringFormat("\"connected\":%s,\"build\":%d,\"trade_allowed\":%s,\"dll_allowed\":%s,\"tester\":%s",
                       BoolStr((bool)TerminalInfoInteger(TERMINAL_CONNECTED)),
                       (int)TerminalInfoInteger(TERMINAL_BUILD),
                       BoolStr((bool)TerminalInfoInteger(TERMINAL_TRADE_ALLOWED)),
                       BoolStr((bool)TerminalInfoInteger(TERMINAL_DLLS_ALLOWED)),
                       BoolStr(g_tester));
  }

string PositionsJson()
  {
   if(!SendPositions)
      return "";

   string out = "";
   const int total = PositionsTotal();

   for(int i = 0; i < total; i++)
     {
      const ulong ticket = PositionGetTicket(i);

      if(ticket == 0)
         continue;

      if(out != "")
         out += ",";

      const long   magic = (long)PositionGetInteger(POSITION_MAGIC);
      const double vol   = PositionGetDouble(POSITION_VOLUME);

      out += StringFormat("{\"ticket\":\"%I64u\",\"symbol\":\"%s\",\"type\":\"%s\",\"volume\":%.4f,\"price_open\":%.5f,\"price_current\":%.5f,\"sl\":%.5f,\"tp\":%.5f,\"profit\":%.2f,\"swap\":%.2f,\"magic\":%I64d,\"comment\":\"%s\",\"own\":%s}",
                          ticket,
                          JsonEsc(PositionGetString(POSITION_SYMBOL)),
                          (PositionGetInteger(POSITION_TYPE) == POSITION_TYPE_BUY ? "buy" : "sell"),
                          vol,
                          PositionGetDouble(POSITION_PRICE_OPEN),
                          PositionGetDouble(POSITION_PRICE_CURRENT),
                          PositionGetDouble(POSITION_SL),
                          PositionGetDouble(POSITION_TP),
                          PositionGetDouble(POSITION_PROFIT),
                          PositionGetDouble(POSITION_SWAP),
                          magic,
                          JsonEsc(PositionGetString(POSITION_COMMENT)),
                          BoolStr(magic == AdapterMagic));
     }

   return out;
  }

string QuoteOneJson(const string symbol)
  {
   // Garante o simbolo no Market Watch sem alternar a visibilidade a cada chamada.
   if(!SymbolInfoInteger(symbol, SYMBOL_SELECT) && !SymbolSelect(symbol, true))
      return "";

   const double point = SymbolInfoDouble(symbol, SYMBOL_POINT);

   if(point <= 0.0)
      return "";

   const double bid = SymbolInfoDouble(symbol, SYMBOL_BID);
   const double ask = SymbolInfoDouble(symbol, SYMBOL_ASK);
   double spreadPts = 0.0;

   if(ask > bid)
      spreadPts = (ask - bid) / point;

   return StringFormat("{\"symbol\":\"%s\",\"bid\":%.5f,\"ask\":%.5f,\"spread_pts\":%.0f,\"point\":%.5f,\"digits\":%d,\"volume_min\":%.4f,\"volume_step\":%.4f,\"stops_level\":%d,\"trade_mode\":%d}",
                       JsonEsc(symbol),
                       bid,
                       ask,
                       spreadPts,
                       point,
                       (int)SymbolInfoInteger(symbol, SYMBOL_DIGITS),
                       SymbolInfoDouble(symbol, SYMBOL_VOLUME_MIN),
                       SymbolInfoDouble(symbol, SYMBOL_VOLUME_STEP),
                       (int)SymbolInfoInteger(symbol, SYMBOL_TRADE_STOPS_LEVEL),
                       (int)SymbolInfoInteger(symbol, SYMBOL_TRADE_MODE));
  }

string QuotesJson()
  {
   if(!SendQuotes)
      return "";

   string list[];

   if(StringLen(QuoteSymbols) > 0)
      StringSplit(QuoteSymbols, (ushort)',', list);
   else
     {
      ArrayResize(list, 1);
      list[0] = _Symbol;
     }

   string out = "";

   for(int i = 0; i < ArraySize(list); i++)
     {
      string sym = list[i];
      StringTrimLeft(sym);
      StringTrimRight(sym);

      if(StringLen(sym) == 0)
         continue;

      const string one = QuoteOneJson(sym);

      if(StringLen(one) == 0)
         continue;

      if(out != "")
         out += ",";

      out += one;
     }

   return out;
  }

//------------------------------------------------------------------
// Contadores do dia para o magic do adaptador.
//------------------------------------------------------------------
void DailyCounters(int &tradesToday, double &netToday)
  {
   tradesToday = 0;
   netToday    = 0.0;

   MqlDateTime dt;
   TimeToStruct(TimeCurrent(), dt);
   dt.hour = 0;
   dt.min  = 0;
   dt.sec  = 0;

   const datetime start = StructToTime(dt);

   if(!HistorySelect(start, TimeCurrent()))
      return;

   const int total = HistoryDealsTotal();

   for(int i = 0; i < total; i++)
     {
      const ulong deal = HistoryDealGetTicket(i);

      if(deal == 0)
         continue;

      if((long)HistoryDealGetInteger(deal, DEAL_MAGIC) != AdapterMagic)
         continue;

      const long   entry  = (long)HistoryDealGetInteger(deal, DEAL_ENTRY);
      const double profit = HistoryDealGetDouble(deal, DEAL_PROFIT) +
                            HistoryDealGetDouble(deal, DEAL_SWAP) +
                            HistoryDealGetDouble(deal, DEAL_COMMISSION);

      if(entry == DEAL_ENTRY_IN)
         tradesToday++;

      netToday += profit;
     }
  }

int OwnPositionsCount()
  {
   int n = 0;

   for(int i = 0; i < PositionsTotal(); i++)
     {
      if(PositionGetTicket(i) == 0)
         continue;

      if((long)PositionGetInteger(POSITION_MAGIC) == AdapterMagic)
         n++;
     }

   return n;
  }

string BuildStateJson()
  {
   int    tradesToday = 0;
   double netToday    = 0.0;
   DailyCounters(tradesToday, netToday);

   string s = "{";
   s += "\"schema\":\"mt5adapter.state.v1\",";
   s += "\"ts\":\"" + NowTs() + "\",";
   s += "\"ts_epoch\":" + IntegerToString((long)TimeCurrent()) + ",";
   s += "\"key\":\"" + JsonEsc(AdapterKeyId) + "\",";
   s += "\"login\":" + IntegerToString((long)AccountInfoInteger(ACCOUNT_LOGIN)) + ",";
   s += "\"server\":\"" + JsonEsc(AccountInfoString(ACCOUNT_SERVER)) + "\",";
   s += "\"symbol\":\"" + JsonEsc(_Symbol) + "\",";
   s += "\"ea\":{\"version\":\"" + ADP_VERSION + "\",\"magic\":" + IntegerToString(AdapterMagic) +
        ",\"trading\":" + BoolStr(AllowTrading) + "},";

   const string acc = AccountJson();
   s += "\"account\":{" + acc + "},";
   s += "\"terminal\":{" + TerminalJson() + "},";
   s += "\"positions\":[" + PositionsJson() + "],";
   s += "\"quotes\":[" + QuotesJson() + "],";
   s += "\"counters\":{\"trades_today\":" + IntegerToString(tradesToday) +
        ",\"net_today\":" + DoubleToString(netToday, 2) + "}";
   s += "}";

   return s;
  }

//==================================================================
// NEGOCIACAO
//==================================================================
bool TradingReady(string &why)
  {
   if(!AllowTrading)
     {
      why = "negociacao desligada (AllowTrading=false)";
      return false;
     }

   if(g_tester)
     {
      why = "WebRequest/negociacao desativados no Strategy Tester";
      return false;
     }

   if(!(bool)TerminalInfoInteger(TERMINAL_TRADE_ALLOWED))
     {
      why = "terminal sem permissao de negociacao";
      return false;
     }

   if(!(bool)MQLInfoInteger(MQL_TRADE_ALLOWED))
     {
      why = "programa sem permissao de negociacao (F7 > Comum)";
      return false;
     }

   if(!(bool)AccountInfoInteger(ACCOUNT_TRADE_ALLOWED) || !(bool)AccountInfoInteger(ACCOUNT_TRADE_EXPERT))
     {
      why = "conta sem permissao de negociacao por EA";
      return false;
     }

   return true;
  }

double NormalizeVolume(const string symbol, const double wanted, string &why)
  {
   double vmin  = SymbolInfoDouble(symbol, SYMBOL_VOLUME_MIN);
   double vmax  = SymbolInfoDouble(symbol, SYMBOL_VOLUME_MAX);
   double vstep = SymbolInfoDouble(symbol, SYMBOL_VOLUME_STEP);

   if(vstep <= 0.0)
      vstep = vmin;

   if(vmin <= 0.0 || vstep <= 0.0)
     {
      why = "volume min/step invalidos no simbolo";
      return 0.0;
     }

   double vol = wanted;

   if(vol > MaxLotPerOrder && MaxLotPerOrder > 0.0)
      vol = MaxLotPerOrder;

   if(vmax > 0.0 && vol > vmax)
      vol = vmax;

   vol = MathFloor(vol / vstep + 1e-8) * vstep;

   if(vol < vmin - 1e-10)
     {
      why = StringFormat("lote %.4f abaixo do minimo %.4f", vol, vmin);
      return 0.0;
     }

   return vol;
  }

bool ValidateStops(const string symbol, const bool isBuy, const double price,
                   const double sl, const double tp, string &why)
  {
   const double point = SymbolInfoDouble(symbol, SYMBOL_POINT);
   const double minDist = (double)SymbolInfoInteger(symbol, SYMBOL_TRADE_STOPS_LEVEL) * point;

   if(point <= 0.0)
     {
      why = "point invalido no simbolo";
      return false;
     }

   if(sl > 0.0)
     {
      if(isBuy && (price - sl) < minDist)
        {
         why = "SL demasiado perto do preco (buy)";
         return false;
        }

      if(!isBuy && (sl - price) < minDist)
        {
         why = "SL demasiado perto do preco (sell)";
         return false;
        }
     }

   if(tp > 0.0)
     {
      if(isBuy && (tp - price) < minDist)
        {
         why = "TP demasiado perto do preco (buy)";
         return false;
        }

      if(!isBuy && (price - tp) < minDist)
        {
         why = "TP demasiado perto do preco (sell)";
         return false;
        }
     }

   return true;
  }

string OpenMarket(const bool isBuy, const string args, bool &ok)
  {
   ok = false;

   string why = "";

   if(!AllowMarketOrders)
      return "recusado: ordens a mercado desligadas (AllowMarketOrders=false)";

   if(!TradingReady(why))
      return "recusado: " + why;

   string symbol = ArgGet(args, "symbol");

   if(StringLen(symbol) == 0)
      symbol = _Symbol;

   if(!SymbolSelect(symbol, true))
      return "recusado: simbolo indisponivel";

   if((int)SymbolInfoInteger(symbol, SYMBOL_TRADE_MODE) != (int)SYMBOL_TRADE_MODE_FULL)
      return "recusado: simbolo sem negociacao total";

   const double volWanted = ArgDouble(args, "vol", 0.0);

   if(volWanted <= 0.0)
      return "recusado: vol ausente ou invalido";

   double vol = NormalizeVolume(symbol, volWanted, why);

   if(vol <= 0.0)
      return "recusado: " + why;

   if(MaxOpenPositions > 0 && OwnPositionsCount() >= MaxOpenPositions)
      return StringFormat("recusado: limite de posicoes do adaptador (%d)", MaxOpenPositions);

   int    tradesToday = 0;
   double netToday    = 0.0;
   DailyCounters(tradesToday, netToday);

   if(MaxTradesPerDay > 0 && tradesToday >= MaxTradesPerDay)
      return StringFormat("recusado: limite de entradas do dia (%d)", MaxTradesPerDay);

   if(MaxDailyLossUsd > 0.0 && netToday <= -MaxDailyLossUsd)
      return StringFormat("recusado: perda do dia %.2f USD atingiu o limite %.2f", netToday, MaxDailyLossUsd);

   const double point = SymbolInfoDouble(symbol, SYMBOL_POINT);
   const double ask   = SymbolInfoDouble(symbol, SYMBOL_ASK);
   const double bid   = SymbolInfoDouble(symbol, SYMBOL_BID);

   if(point <= 0.0 || ask <= 0.0 || bid <= 0.0)
      return "recusado: sem cotacao";

   if(MaxSpreadPoints > 0.0)
     {
      const double spreadPts = (ask - bid) / point;

      if(spreadPts > MaxSpreadPoints)
         return StringFormat("recusado: spread %.0f pts acima do limite %.0f", spreadPts, MaxSpreadPoints);
     }

   double sl = ArgDouble(args, "sl", 0.0);
   double tp = ArgDouble(args, "tp", 0.0);

   if(sl <= 0.0 && RequireStopLoss)
      return "recusado: SL obrigatorio (RequireStopLoss=true) e nao foi enviado";

   const double price = (isBuy ? ask : bid);

   if(!ValidateStops(symbol, isBuy, price, sl, tp, why))
      return "recusado: " + why;

   string comment = ArgGet(args, "comment");

   if(StringLen(comment) == 0)
      comment = AdapterComment;

   g_trade.SetExpertMagicNumber((ulong)AdapterMagic);
   g_trade.SetDeviationInPoints((ulong)DeviationPoints);
   g_trade.SetTypeFillingBySymbol(symbol);

   const bool sent = (isBuy ? g_trade.Buy(vol, symbol, 0.0, sl, tp, comment)
                            : g_trade.Sell(vol, symbol, 0.0, sl, tp, comment));

   const uint rc = g_trade.ResultRetcode();

   if(!sent || (rc != TRADE_RETCODE_DONE && rc != TRADE_RETCODE_PLACED && rc != TRADE_RETCODE_DONE_PARTIAL))
      return StringFormat("falha na ordem: retcode=%u (%s) %s", rc,
                          g_trade.ResultRetcodeDescription(), g_trade.ResultComment());

   ok = true;
   g_cmdCount++;

   return StringFormat("ordem enviada: %s %s %.4f lote | ticket=%I64u | retcode=%u | sl=%.5f tp=%.5f",
                       (isBuy ? "BUY" : "SELL"), symbol, vol,
                       (ulong)g_trade.ResultOrder(), rc, sl, tp);
  }

string ClosePosition(const string args, bool &ok)
  {
   ok = false;

   string why = "";

   if(!TradingReady(why))
      return "recusado: " + why;

   const ulong ticket = (ulong)ArgLong(args, "ticket", 0);

   if(ticket == 0)
      return "recusado: ticket ausente";

   if(!PositionSelectByTicket(ticket))
      return "recusado: posicao inexistente";

   const long magic = (long)PositionGetInteger(POSITION_MAGIC);

   if(magic != AdapterMagic && !AllowCloseForeign)
      return "recusado: posicao de outro magic (AllowCloseForeign=false)";

   const string symbol = PositionGetString(POSITION_SYMBOL);

   g_trade.SetDeviationInPoints((ulong)DeviationPoints);
   g_trade.SetTypeFillingBySymbol(symbol);

   const bool closed = g_trade.PositionClose(ticket, (ulong)DeviationPoints);
   const uint rc     = g_trade.ResultRetcode();

   if(!closed || (rc != TRADE_RETCODE_DONE && rc != TRADE_RETCODE_PLACED))
      return StringFormat("falha no fecho: retcode=%u (%s) %s", rc,
                          g_trade.ResultRetcodeDescription(), g_trade.ResultComment());

   ok = true;
   g_cmdCount++;

   return StringFormat("posicao %I64u fechada | retcode=%u", ticket, rc);
  }

string CloseAll(const string args, bool &ok)
  {
   ok = false;

   string why = "";

   if(!TradingReady(why))
      return "recusado: " + why;

   string symbol = ArgGet(args, "symbol");

   int closedCount = 0;
   string lastMsg = "";

   for(int i = PositionsTotal() - 1; i >= 0; i--)
     {
      const ulong ticket = PositionGetTicket(i);

      if(ticket == 0)
         continue;

      const long   magic  = (long)PositionGetInteger(POSITION_MAGIC);
      const string sym    = PositionGetString(POSITION_SYMBOL);

      if(magic != AdapterMagic && !AllowCloseForeign)
         continue;

      if(StringLen(symbol) > 0 && sym != symbol)
         continue;

      g_trade.SetDeviationInPoints((ulong)DeviationPoints);
      g_trade.SetTypeFillingBySymbol(sym);

      if(g_trade.PositionClose(ticket, (ulong)DeviationPoints))
         closedCount++;
      else
         lastMsg = StringFormat(" | falha em %I64u: retcode=%u", ticket, g_trade.ResultRetcode());
     }

   ok = (closedCount > 0);

   if(ok)
      g_cmdCount++;

   return StringFormat("posicoes fechadas=%d%s", closedCount, lastMsg);
  }

string ModifyStops(const string args, bool &ok)
  {
   ok = false;

   string why = "";

   if(!TradingReady(why))
      return "recusado: " + why;

   const ulong ticket = (ulong)ArgLong(args, "ticket", 0);

   if(ticket == 0)
      return "recusado: ticket ausente";

   if(!PositionSelectByTicket(ticket))
      return "recusado: posicao inexistente";

   const long magic = (long)PositionGetInteger(POSITION_MAGIC);

   if(magic != AdapterMagic && !AllowModifyForeign)
      return "recusado: posicao de outro magic (AllowModifyForeign=false)";

   const string symbol = PositionGetString(POSITION_SYMBOL);
   const bool   isBuy  = (PositionGetInteger(POSITION_TYPE) == POSITION_TYPE_BUY);
   const double price  = PositionGetDouble(POSITION_PRICE_CURRENT);
   const double slOld  = PositionGetDouble(POSITION_SL);
   const double tpOld  = PositionGetDouble(POSITION_TP);

   const double sl = ArgDouble(args, "sl", slOld);
   const double tp = ArgDouble(args, "tp", tpOld);

   if(MathAbs(sl - slOld) < 1e-10 && MathAbs(tp - tpOld) < 1e-10)
      return "recusado: SL/TP sem alteracao";

   if(!ValidateStops(symbol, isBuy, price, sl, tp, why))
      return "recusado: " + why;

   g_trade.SetDeviationInPoints((ulong)DeviationPoints);
   g_trade.SetTypeFillingBySymbol(symbol);

   const bool mod = g_trade.PositionModify(ticket, sl, tp);
   const uint rc  = g_trade.ResultRetcode();

   if(!mod || (rc != TRADE_RETCODE_DONE && rc != TRADE_RETCODE_PLACED))
      return StringFormat("falha na alteracao: retcode=%u (%s) %s", rc,
                          g_trade.ResultRetcodeDescription(), g_trade.ResultComment());

   ok = true;
   g_cmdCount++;

   return StringFormat("posicao %I64u alterada | sl=%.5f tp=%.5f | retcode=%u", ticket, sl, tp, rc);
  }

//==================================================================
// HISTORICO (resumo, janela limitada)
//==================================================================
string HistorySummary(const int days)
  {
   int janela = days;

   if(janela <= 0)
      janela = 1;

   if(janela > HistoryDaysMax)
      janela = HistoryDaysMax;

   const datetime to   = TimeCurrent();
   const datetime from = to - (datetime)(janela * 86400);

   if(!HistorySelect(from, to))
      return "{\"error\":\"HistorySelect falhou\"}";

   int    deals   = 0;
   int    wins    = 0;
   int    losses  = 0;
   double net     = 0.0;
   double best    = 0.0;
   double worst   = 0.0;

   const int total = HistoryDealsTotal();

   for(int i = 0; i < total; i++)
     {
      const ulong deal = HistoryDealGetTicket(i);

      if(deal == 0)
         continue;

      if((long)HistoryDealGetInteger(deal, DEAL_MAGIC) != AdapterMagic)
         continue;

      const long   entry  = (long)HistoryDealGetInteger(deal, DEAL_ENTRY);
      const double profit = HistoryDealGetDouble(deal, DEAL_PROFIT) +
                            HistoryDealGetDouble(deal, DEAL_SWAP) +
                            HistoryDealGetDouble(deal, DEAL_COMMISSION);

      if(entry == DEAL_ENTRY_IN)
         continue;

      deals++;
      net += profit;

      if(profit > 0.0)
         wins++;

      if(profit < 0.0)
         losses++;

      if(profit > best)
         best = profit;

      if(profit < worst)
         worst = profit;
     }

   return StringFormat("{\"days\":%d,\"deals\":%d,\"wins\":%d,\"losses\":%d,\"net\":%.2f,\"best\":%.2f,\"worst\":%.2f}",
                       janela, deals, wins, losses, net, best, worst);
  }

//==================================================================
// EXECUCAO DE COMANDOS
//==================================================================
string ExecCommand(const string action, const string args, bool &ok)
  {
   ok = true;

   if(action == "ping")
      return "pong";

   if(action == "status")
      return StringFormat("state=RUNNING version=%s magic=%I64d symbol=%s positions=%d balance=%.2f equity=%.2f trading=%s",
                          ADP_VERSION, AdapterMagic, _Symbol, PositionsTotal(),
                          AccountInfoDouble(ACCOUNT_BALANCE),
                          AccountInfoDouble(ACCOUNT_EQUITY),
                          BoolStr(AllowTrading));

   if(action == "account")
      return "{" + AccountJson() + "}";

   if(action == "terminal")
      return "{" + TerminalJson() + "}";

   if(action == "positions")
      return "[" + PositionsJson() + "]";

   if(action == "quotes")
      return "[" + QuotesJson() + "]";

   if(action == "quote")
     {
      string symbol = ArgGet(args, "symbol");

      if(StringLen(symbol) == 0)
         symbol = _Symbol;

      const string one = QuoteOneJson(symbol);

      if(StringLen(one) == 0)
        {
         ok = false;
         return "simbolo indisponivel";
        }

      return one;
     }

   if(action == "symbols")
     {
      string out = "";
      const int total = SymbolsTotal(true);

      for(int i = 0; i < total; i++)
        {
         if(out != "")
            out += ",";

         out += "\"" + JsonEsc(SymbolName(i, true)) + "\"";
        }

      return "[" + out + "]";
     }

   if(action == "history")
      return HistorySummary((int)ArgLong(args, "days", 1));

   if(action == "buy")
      return OpenMarket(true, args, ok);

   if(action == "sell")
      return OpenMarket(false, args, ok);

   if(action == "close")
      return ClosePosition(args, ok);

   if(action == "close_all")
      return CloseAll(args, ok);

   if(action == "modify")
      return ModifyStops(args, ok);

   ok = false;
   return "recusado: acao desconhecida";
  }

//------------------------------------------------------------------
// Assinatura de comando (lado EA verifica):
//   SHA256(segredo|id|action|args|exp)
//------------------------------------------------------------------
string CommandSign(const string id, const string action, const string args, const string exp)
  {
   return Sha256Hex(g_secret + "|" + id + "|" + action + "|" + args + "|" + exp);
  }

void SendResult(const string id, const string action, const bool ok, const string result)
  {
   const string ts    = NowTs();
   const string nonce = Nonce();
   const string sig   = SignPayload(ts, nonce, "result:" + id + ":" + action + ":" + (ok ? "1" : "0"));

   string body = "{\"schema\":\"mt5adapter.result.v1\"";
   body += ",\"key\":\"" + JsonEsc(AdapterKeyId) + "\"";
   body += ",\"id\":\"" + JsonEsc(id) + "\"";
   body += ",\"action\":\"" + JsonEsc(action) + "\"";
   body += ",\"ok\":" + BoolStr(ok);
   body += ",\"result\":\"" + JsonEsc(result) + "\"";
   body += ",\"ts\":\"" + ts + "\"";
   body += ",\"ts_epoch\":" + IntegerToString((long)TimeCurrent());
   body += ",\"nonce\":\"" + nonce + "\"";
   body += ",\"sig\":\"" + sig + "\"";
   body += "}";

   string resp = "";
   int    code = 0;
   bool   delivered = false;

   // Duas tentativas: quando o /result sai encostado ao /poll, a ligacao
   // anterior ainda esta a fechar e o WebRequest devolve 1003.
   for(int attempt = 1; attempt <= 2 && !delivered; attempt++)
     {
      delivered = HttpPost(PathResult, body, resp, code);

      if(!delivered && code == 1003)
         Sleep(400);
     }

   if(!delivered && VerboseLog && LogGate("result_fail", LogThrottleSec))
      PrintFormat("[ADP] resultado %s nao entregue | http=%d", id, code);
  }

void HandleCommand(const string obj)
  {
   const string id     = JField(obj, "id");
   const string action = JField(obj, "action");
   const string args   = JField(obj, "args");
   const string exp    = JField(obj, "exp");
   const string sig    = JField(obj, "sig");

   if(StringLen(id) == 0 || StringLen(action) == 0)
      return;

   if(SeenContains(id))
     {
      SendResult(id, action, false, "duplicado: ja processado");
      return;
     }

   const string expect = CommandSign(id, action, args, exp);

   if(StringLen(expect) == 0)
     {
      PrintFormat("[ADP] assinatura ausente | id=%s | action=%s", id, action);
      SendResult(id, action, false, "recusado: assinatura invalida");
      return;
     }

   // Comparacao tolerante a maiusculas/minusculas: alguns clientes JSON
   // normalizam o hex, e o digest e o mesmo.
   string sigLow = sig;
   string expLow = expect;
   StringToLower(sigLow);
   StringToLower(expLow);

   if(sigLow != expLow)
     {
      PrintFormat("[ADP] assinatura invalida | id=%s | action=%s", id, action);
      SendResult(id, action, false, "recusado: assinatura invalida");
      return;
     }

   if(StringLen(exp) > 0)
     {
      const long expEpoch = StringToInteger(exp);

      if(expEpoch > 0 && expEpoch < (long)TimeCurrent())
        {
         SendResult(id, action, false, "recusado: comando expirado");
         return;
        }
     }

   bool   ok  = false;
   string res = ExecCommand(action, args, ok);

   SeenAdd(id);
   SendResult(id, action, ok, res);

   if(VerboseLog)
      PrintFormat("[ADP] comando %s | %s | ok=%s | %s", id, action, BoolStr(ok), res);
  }

//==================================================================
// CICLO DE POLLING
//==================================================================
void AdapterPoll()
  {
   if(!g_configOk)
      return;

   const string ts    = NowTs();
   const string nonce = Nonce();
   const string sig   = SignPayload(ts, nonce, "poll");

   string body = "{\"schema\":\"mt5adapter.poll.v1\"";
   body += ",\"key\":\"" + JsonEsc(AdapterKeyId) + "\"";
   body += ",\"ts\":\"" + ts + "\"";
   body += ",\"ts_epoch\":" + IntegerToString((long)TimeCurrent()) + ",";
   body += "\"nonce\":\"" + nonce + "\"";
   body += ",\"sig\":\"" + sig + "\"";
   body += ",\"state\":" + BuildStateJson();
   body += "}";

   string resp = "";
   int    code = 0;

   if(!HttpPost(PathPoll, body, resp, code))
     {
      g_pollFails++;
      g_pollFailStreak++;

      if(VerboseLog && LogGate("poll_fail", LogThrottleSec))
         PrintFormat("[ADP] poll sem resposta | http=%d | falhas=%I64d (seguidas=%I64d) | http_fails=%I64d | %s",
                     code, g_pollFails, g_pollFailStreak, g_httpFails, HttpFailHint(code));

      return;
     }

   g_pollFailStreak = 0;

   g_pollCount++;

   string cmds[];

   if(ParseCommands(resp, cmds) <= 0)
      return;

   int limit = MaxCommandsPerPoll;

   if(limit <= 0)
      limit = 1;

   const int n = (ArraySize(cmds) < limit ? ArraySize(cmds) : limit);

   for(int i = 0; i < n; i++)
      HandleCommand(cmds[i]);
  }

//==================================================================
// CICLO DE VIDA
//==================================================================
//------------------------------------------------------------------
// Segredo partilhado: input ou ficheiro em MQL5\Files. O ficheiro
// evita deixar o segredo em texto simples no .chr do grafico.
//------------------------------------------------------------------
bool LoadSecretFromFile(const string relativePath, string &out)
  {
   out = "";

   if(StringLen(relativePath) == 0)
      return false;

   const int h = FileOpen(relativePath, FILE_READ | FILE_BIN);

   if(h == INVALID_HANDLE)
     {
      PrintFormat("[ADP] segredo ilegivel | %s | erro=%d", relativePath, GetLastError());
      return false;
     }

   const int size = (int)FileSize(h);

   if(size <= 0 || size > 512)
     {
      FileClose(h);
      PrintFormat("[ADP] segredo invalido | %s | bytes=%d (esperado 16..512)", relativePath, size);
      return false;
     }

   uchar raw[];
   ArrayResize(raw, size);
   const int n = (int)FileReadArray(h, raw, 0, size);
   FileClose(h);

   if(n <= 0)
      return false;

   uchar clean[];
   ArrayResize(clean, n);
   int kept = 0;

   for(int i = 0; i < n; i++)
     {
      // ignora CR, LF, espaco, tab e padding binario
      if(raw[i] == 13 || raw[i] == 10 || raw[i] == 32 || raw[i] == 9 || raw[i] == 0)
         continue;

      clean[kept++] = raw[i];
     }

   if(kept < 16)
      return false;

   ArrayResize(clean, kept);
   out = CharArrayToString(clean, 0, kept, CP_UTF8);

   return (StringLen(out) >= 16);
  }

int OnInit()
  {
   g_tester = (bool)MQLInfoInteger(MQL_TESTER);

   g_configOk = true;

   // O input tem prioridade; vazio => ficheiro, para o segredo nao ficar no .chr.
   if(StringLen(AdapterSecret) >= 16)
     {
      g_secret = AdapterSecret;
      Print("[ADP] segredo lido do input AdapterSecret - fica gravado no grafico/perfil. Para uso real, deixar o input vazio e usar SecretFile.");
     }
   else
     {
      const string secretPath = (StringLen(SecretFile) > 0 ? SecretFile : "MT5_Adapter\\secret.key");

      if(!LoadSecretFromFile(secretPath, g_secret))
        {
         g_configOk = false;
         Print("[ADP] ponte inativa: sem segredo valido (input AdapterSecret <16 chars e ficheiro ", secretPath, " ilegivel)");
        }
     }

   if(StringLen(AdapterBaseUrl) == 0)
     {
      g_configOk = false;
      Print("[ADP] ponte inativa: AdapterBaseUrl vazio");
     }

   if(StringLen(AdapterKeyId) == 0)
     {
      g_configOk = false;
      Print("[ADP] ponte inativa: AdapterKeyId vazio");
     }

   FolderCreate("MT5_Adapter");
   SeenLoad();

   g_trade.SetExpertMagicNumber((ulong)AdapterMagic);
   g_trade.SetDeviationInPoints((ulong)DeviationPoints);
   g_trade.LogLevel(LOG_LEVEL_ERRORS);

   const int poll = (PollSeconds < 2 ? 2 : PollSeconds);
   EventSetTimer(poll);

   PrintFormat("[ADP] MT5_Adapter_EA v%s arrancou | magic=%I64d | polling=%ds | negociacao=%s | ids lembrados=%d",
               ADP_VERSION, AdapterMagic, poll, (AllowTrading ? "LIGADA" : "desligada (leitura)"), g_seenCount);

   if(AllowTrading)
      Print("[ADP] AVISO: AllowTrading=true - o adaptador pode abrir e fechar posicoes reais. Ordens sem SL sao recusadas quando RequireStopLoss=true.");

   Print("[ADP] WebRequest exige que ", AdapterBaseUrl, " esteja na allowlist: Ferramentas > Opcoes > Expert Advisors > Permitir WebRequest para os URLs listados");

   if(g_tester)
      Print("[ADP] Strategy Tester: WebRequest desativado nesta modalidade; o adaptador fica inerte");

   return INIT_SUCCEEDED;
  }

void OnDeinit(const int reason)
  {
   EventKillTimer();
   PrintFormat("[ADP] adaptador parado | reason=%d | polls=%I64d | comandos=%I64d | http_fails=%I64d | polls_falhados=%I64d",
               reason, g_pollCount, g_cmdCount, g_httpFails, g_pollFails);
  }

void OnTimer()
  {
   AdapterPoll();
  }

// O trabalho corre no timer. Sem OnTick de proposito: um tick a meio do
// polling podia disparar dois ciclos e duplicar comandos.
void OnTick()
  {
  }
//+------------------------------------------------------------------+
