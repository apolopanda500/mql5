//+------------------------------------------------------------------+
//| RiskAlertManager.mqh                                             |
//| Alerta de risco dinamico para MetaTrader 5.                      |
//|                                                                  |
//| Nao negocia. Nao envia ordens. Nao altera nada no terminal.       |
//| Le posicoes e conta, recalcula limiares a cada ciclo e avisa      |
//| quando o risco muda de patamar.                                   |
//|                                                                  |
//| Porque nao usa precos fixos: um nivel em USD deixa de significar  |
//| risco quando a volatilidade (ATR) ou a exposicao mudam. Todos os  |
//| limiares aqui sao relativos: multiplos de ATR, percentagem do     |
//| balance e nivel de margem.                                        |
//|                                                                  |
//| Uso:                                                              |
//|    CRiskAlertManager risco;                                       |
//|    risco.Init(...);  // OnInit                                    |
//|    risco.Evaluate(); // OnTick / OnTimer                          |
//|    risco.Deinit();   // OnDeinit                                  |
//+------------------------------------------------------------------+
#ifndef __RISK_ALERT_MANAGER_MQH__
#define __RISK_ALERT_MANAGER_MQH__

#define RW_PREFIX        "RW_"
#define RW_MAX_KEYS      64
#define RW_MAX_SYMBOLS   32

enum ENUM_RW_LEVEL
  {
   RW_INFO     = 0,
   RW_WARN     = 1,
   RW_CRITICAL = 2
  };

struct RWSymbolState
  {
   string          symbol;
   int             atrHandle;
   double          atr;
   datetime        atrTime;
  };

//--- nivel de preco vigiado: dispara quando o preco o toca
struct RWLevel
  {
   string          key;        // chave unica (cooldown)
   string          symbol;
   string          label;      // descricao mostrada no alerta
   double          price;      // nivel vigiado (centro, quando e uma faixa)
   double          lo;         // limite inferior da faixa (0 = nao e faixa)
   double          hi;         // limite superior da faixa
   bool            band;       // true = faixa entre duas linhas com a mesma descricao
   double          last;       // ultimo preco observado (deteccao de cruzamento)
   bool            armed;      // false = ja tocou e ainda nao se afastou o suficiente
   bool            seen;       // visto na ultima sincronizacao com o grafico
   bool            fromChart;  // true = linha desenhada pelo utilizador
   string          objName;    // nome do objecto no grafico, se fromChart
  };

class CRiskAlertManager
  {
private:
   //--- configuracao
   string          m_symbolFilter;      // "" = todos os simbolos com posicao
   long            m_magicFilter;       // 0 = qualquer magic
   bool            m_onlyManual;        // true = so posicoes sem magic (magic 0)
   ENUM_TIMEFRAMES m_atrTF;
   int             m_atrPeriod;
   double          m_warnATR;
   double          m_critATR;
   double          m_lossWarnPct;
   double          m_lossCritPct;
   double          m_marginWarn;
   double          m_marginCrit;
   double          m_stopOutLevel;
   double          m_stopoutWarnATR;
   double          m_stopoutCritATR;
   bool            m_warnNoSL;
   int             m_cooldownSec;
   bool            m_push;
   bool            m_sound;
   bool            m_popup;             // janela Alert(); som e log sao independentes
   string          m_soundFile;
   bool            m_soundWarned;       // ja avisou que o ficheiro de som falhou
   bool            m_draw;
   bool            m_verbose;
   bool            m_infoAlerts;
   bool            m_touchAlerts;
   double          m_touchRearmATR;     // distancia (x ATR) para o alarme voltar a estar disponivel
   bool            m_watchLines;
   string          m_chartLinePrefix;
   bool            m_riskAlerts;
   bool            m_closeAlerts;
   //--- exposicao estrutural (posicoes + pendentes): independente de ATR e de % do balance
   bool            m_exposureAlerts;
   double          m_exposureWarnPct;
   double          m_exposureCritPct;

   //--- estado
   RWSymbolState   m_sym[];
   RWLevel         m_lvl[];
   string          m_key[RW_MAX_KEYS];
   datetime        m_keyWhen[RW_MAX_KEYS];
   int             m_keyCount;
   bool            m_ready;
   long            m_evalCount;

   //--- utilitarios
   int             FindSymbol(const string sym)
     {
      const int n = ArraySize(m_sym);

      for(int i = 0; i < n; i++)
         if(m_sym[i].symbol == sym)
            return i;

      return -1;
     }

   void            AddSymbol(const string sym)
     {
      const int n = ArraySize(m_sym);
      ArrayResize(m_sym, n + 1);
      m_sym[n].symbol    = sym;
      m_sym[n].atrHandle = iATR(sym, m_atrTF, m_atrPeriod);
      m_sym[n].atr       = 0.0;
      m_sym[n].atrTime   = 0;

      if(m_sym[n].atrHandle == INVALID_HANDLE)
         PrintFormat("[RW] ATR indisponivel para %s | iATR devolveu INVALID_HANDLE | erro=%d",
                     sym, GetLastError());

      if(m_verbose)
         PrintFormat("[RW] simbolo registado | %s | handle=%d", sym, m_sym[n].atrHandle);
     }

   double          ATR(const string sym)
     {
      int idx = FindSymbol(sym);

      if(idx < 0)
        {
         AddSymbol(sym);
         idx = FindSymbol(sym);
        }

      if(idx < 0 || m_sym[idx].atrHandle == INVALID_HANDLE)
         return 0.0;

      // Recalcula no maximo uma vez por barra do timeframe do ATR.
      const datetime now = iTime(sym, m_atrTF, 0);

      if(m_sym[idx].atrTime == now && m_sym[idx].atr > 0.0)
         return m_sym[idx].atr;

      double buf[];

      if(CopyBuffer(m_sym[idx].atrHandle, 0, 0, 1, buf) != 1)
         return m_sym[idx].atr;

      if(buf[0] > 0.0)
        {
         m_sym[idx].atr     = buf[0];
         m_sym[idx].atrTime = now;
        }

      return m_sym[idx].atr;
     }

   bool            SymbolAllowed(const string sym)
     {
      if(StringLen(m_symbolFilter) == 0)
         return true;

      string parts[];

      if(StringSplit(m_symbolFilter, ',', parts) <= 0)
         return true;

      const string needle = sym;
      const int n = ArraySize(parts);

      for(int i = 0; i < n; i++)
        {
         string p = parts[i];
         StringTrimLeft(p);
         StringTrimRight(p);

         if(StringLen(p) > 0 && StringFind(needle, p) >= 0)
            return true;
        }

      return false;
     }

   //--- cooldown: memoria (autoritaria) + persistencia entre reinicios
   int             FindKey(const string key)
     {
      for(int i = 0; i < m_keyCount; i++)
         if(m_key[i] == key)
            return i;

      return -1;
     }

   bool            Cooling(const string key)
     {
      const datetime now = TimeLocal();
      const int idx = FindKey(key);

      if(idx >= 0 && (now - m_keyWhen[idx]) < (datetime)m_cooldownSec)
         return true;

      // Reforco: sobrevive a reinicio do terminal / recompilacao.
      const string gv = RW_PREFIX + "cd_" + key;

      if(GlobalVariableCheck(gv))
        {
         const datetime last = (datetime)(long)GlobalVariableGet(gv);

         if((now - last) < (datetime)m_cooldownSec)
           {
            if(idx < 0 && m_keyCount < RW_MAX_KEYS)
              {
               m_key[m_keyCount]     = key;
               m_keyWhen[m_keyCount] = last;
               m_keyCount++;
              }

            return true;
           }
        }

      return false;
     }

   void            MarkFired(const string key)
     {
      const datetime now = TimeLocal();
      int idx = FindKey(key);

      if(idx < 0)
        {
         if(m_keyCount < RW_MAX_KEYS)
           {
            idx = m_keyCount;
            m_keyCount++;
           }
         else
            idx = m_keyCount - 1;   // tabela cheia: recicla a ultima entrada
        }

      m_key[idx]     = key;
      m_keyWhen[idx] = now;

      GlobalVariableSet(RW_PREFIX + "cd_" + key, (double)(long)now);
     }

   //--- niveis vigiados: o preco a tocar o nivel dispara alerta com som
   int             FindLevel(const string key)
     {
      const int n = ArraySize(m_lvl);

      for(int i = 0; i < n; i++)
         if(m_lvl[i].key == key)
            return i;

      return -1;
     }

   void            RemoveLevel(const int idx)
     {
      const int n = ArraySize(m_lvl);

      if(idx < 0 || idx >= n)
         return;

      for(int i = idx; i < n - 1; i++)
         m_lvl[i] = m_lvl[i + 1];

      ArrayResize(m_lvl, n - 1);
     }

   void            TrackLevel(const string key, const string symbol, const double price,
                              const string label, const bool fromChart = false,
                              const string objName = "")
     {
      if(!m_touchAlerts || price <= 0.0 || StringLen(symbol) == 0)
         return;

      const double bid = SymbolInfoDouble(symbol, SYMBOL_BID);
      const int idx = FindLevel(key);

      if(idx < 0)
        {
         const int n = ArraySize(m_lvl);
         ArrayResize(m_lvl, n + 1);
         m_lvl[n].key       = key;
         m_lvl[n].symbol    = symbol;
         m_lvl[n].label     = label;
         m_lvl[n].price     = price;
         m_lvl[n].lo        = 0.0;
         m_lvl[n].hi        = 0.0;
         m_lvl[n].band      = false;
         m_lvl[n].last      = bid;
         m_lvl[n].armed     = true;
         m_lvl[n].seen      = true;
         m_lvl[n].fromChart = fromChart;
         m_lvl[n].objName   = objName;

         // Confirmacao no journal: o operador desenha a linha e ve aqui que o
         // alarme ficou armado (nome = descricao da linha, preco = nivel).
         // O texto diz os canais CONFIGURADOS: nao promete som se Sound=false.
         if(fromChart)
           {
            string canal = "journal";

            if(m_sound)
               canal = canal + "+som";

            if(m_popup)
               canal = canal + "+janela";

            if(m_push)
               canal = canal + "+push";

            PrintFormat("[RW] alarme armado | %s | nivel %.*f | %s | canais=%s",
                        label,
                        (int)SymbolInfoInteger(symbol, SYMBOL_DIGITS), price,
                        symbol, canal);
           }

         return;
        }

      // Nivel recalculado (ex.: ATR mudou): rearma no preco actual para nao
      // inventar um "toque" que nunca existiu.
      if(MathAbs(m_lvl[idx].price - price) > 0.0)
        {
         m_lvl[idx].price = price;
         m_lvl[idx].last  = bid;
         m_lvl[idx].armed = true;   // nivel mudou: alarme novo
        }

      m_lvl[idx].label     = label;
      m_lvl[idx].seen      = true;
      m_lvl[idx].fromChart = fromChart;
      m_lvl[idx].objName   = objName;
     }

   //--- faixa: duas ou mais linhas com a MESMA descricao formam uma zona.
   //    Um unico aviso quando o preco entra, em vez de um aviso por linha.
   void            TrackBand(const string key, const string symbol, const double lo,
                             const double hi, const string label)
     {
      if(!m_touchAlerts || hi <= lo || StringLen(symbol) == 0)
         return;

      const double bid = SymbolInfoDouble(symbol, SYMBOL_BID);
      const int idx = FindLevel(key);

      if(idx < 0)
        {
         const int n = ArraySize(m_lvl);
         ArrayResize(m_lvl, n + 1);
         m_lvl[n].key       = key;
         m_lvl[n].symbol    = symbol;
         m_lvl[n].label     = label;
         m_lvl[n].price     = (lo + hi) * 0.5;
         m_lvl[n].lo        = lo;
         m_lvl[n].hi        = hi;
         m_lvl[n].band      = true;
         m_lvl[n].last      = bid;
         m_lvl[n].armed     = true;
         m_lvl[n].seen      = true;
         m_lvl[n].fromChart = true;
         m_lvl[n].objName   = "";

         PrintFormat("[RW] faixa armada | %s | %.2f a %.2f | %s | um aviso ao entrar",
                     label, lo, hi, symbol);

         return;
        }

      // Limites mudaram (o operador moveu uma das linhas): rearma no preco
      // actual, para nao inventar uma entrada que nunca existiu.
      if(m_lvl[idx].lo != lo || m_lvl[idx].hi != hi)
        {
         m_lvl[idx].lo    = lo;
         m_lvl[idx].hi    = hi;
         m_lvl[idx].last  = bid;
         m_lvl[idx].armed = true;
        }

      m_lvl[idx].price   = (lo + hi) * 0.5;
      m_lvl[idx].label   = label;
      m_lvl[idx].seen    = true;
     }

   //--- chave de agrupamento a partir do nome: parte antes do ULTIMO '_'
   //    FAIXA1_TOPO -> "FAIXA1" | FAIXA1_FUNDO -> "FAIXA1"
   bool            NameGroup(const string name, string &key)
     {
      int last = -1;
      int pos  = StringFind(name, "_", 0);

      while(pos >= 0)
        {
         last = pos;
         pos  = StringFind(name, "_", pos + 1);
        }

      if(last <= 0)
         return false;

      key = StringSubstr(name, 0, last);
      return (StringLen(key) > 0);
     }

   //--- agrupa as linhas por chave e cria a faixa quando a chave tem 2+ linhas
   void            BandByKey(const string &keys[], const string &labels[],
                             const double &prices[], bool &banded[],
                             const string prefix)
     {
      const int total = ArraySize(keys);

      for(int i = 0; i < total; i++)
        {
         if(banded[i] || StringLen(keys[i]) == 0)
            continue;

         double lo = prices[i];
         double hi = prices[i];
         int    count = 0;

         for(int j = i; j < total; j++)
           {
            if(banded[j] || keys[j] != keys[i])
               continue;

            count++;

            if(prices[j] < lo)
               lo = prices[j];

            if(prices[j] > hi)
               hi = prices[j];
           }

         if(count < 2 || hi <= lo)
            continue;   // chave unica: fica como alarme de linha normal

         for(int j = i; j < total; j++)
            if(!banded[j] && keys[j] == keys[i])
               banded[j] = true;

         const string label = (StringLen(labels[i]) > 0 ? labels[i] : keys[i]);

         TrackBand(prefix + keys[i], _Symbol, lo, hi, label);
        }
     }

   //--- linhas horizontais do utilizador no grafico actual
   void            SyncChartLines()
     {
      if(!m_touchAlerts || !m_watchLines)
         return;

      //--- 1) nada do grafico e considerado visto ate ser reencontrado
      const int n = ArraySize(m_lvl);

      for(int i = 0; i < n; i++)
         if(m_lvl[i].fromChart)
            m_lvl[i].seen = false;

      //--- 2) recolher as linhas horizontais do utilizador
      string names[];
      string descs[];
      double prices[];
      int    total = 0;

      const int objects = ObjectsTotal(0, 0, OBJ_HLINE);

      for(int k = 0; k < objects; k++)
        {
         const string name = ObjectName(0, k, 0, OBJ_HLINE);

         if(StringLen(name) == 0 || StringFind(name, RW_PREFIX) == 0)
            continue;

         if(StringLen(m_chartLinePrefix) > 0 && StringFind(name, m_chartLinePrefix) != 0)
            continue;

         const double price = ObjectGetDouble(0, name, OBJPROP_PRICE, 0);

         if(price <= 0.0)
            continue;

         // O texto da linha (duplo clique -> descricao) e o "nome do alarme" e,
         // quando repetido, o nome da faixa.
         ArrayResize(names, total + 1);
         ArrayResize(descs, total + 1);
         ArrayResize(prices, total + 1);

         names[total]  = name;
         descs[total]  = ObjectGetString(0, name, OBJPROP_TEXT);
         prices[total] = price;
         total++;
        }

      //--- 3) faixa: duas ou mais linhas que partilham a mesma chave.
      //    A chave e o nome sem o ultimo segmento (FAIXA1_TOPO -> "FAIXA1")
      //    ou, quando o nome nao agrupa, a descricao igual nas duas linhas.
      bool banded[];
      ArrayResize(banded, total);
      ArrayInitialize(banded, false);

      string nkeys[];
      ArrayResize(nkeys, total);

      for(int i = 0; i < total; i++)
        {
         string gk = "";
         nkeys[i] = (NameGroup(names[i], gk) ? gk : "");
        }

      // 3a) pelo nome: FAIXA1_TOPO + FAIXA1_FUNDO = faixa "FAIXA1"
      BandByKey(nkeys, descs, prices, banded, "bandn:");

      // 3b) o que sobrou: pela descricao igual nas duas linhas
      BandByKey(descs, descs, prices, banded, "bandd:");

      //--- 4) as restantes sao alarmes de toque individuais
      for(int i = 0; i < total; i++)
        {
         if(banded[i])
            continue;

         const string label = (StringLen(descs[i]) > 0 ? descs[i] : ("linha '" + names[i] + "'"));

         TrackLevel("user:" + names[i], _Symbol, prices[i], label, true, names[i]);
        }

      //--- 5) alarme que deixou de ser vigiado
      for(int i = ArraySize(m_lvl) - 1; i >= 0; i--)
        {
         if(!m_lvl[i].fromChart || m_lvl[i].seen)
            continue;

         // O motivo e VERIFICADO no grafico. Uma linha pode continuar la e ter
         // apenas deixado de ser alarme individual (passou a fazer parte de uma
         // faixa); escrever "ja nao existe" nesse caso seria uma mentira.
         const bool alive = (StringLen(m_lvl[i].objName) > 0 &&
                             ObjectFind(0, m_lvl[i].objName) >= 0);

         string why = "";

         if(m_lvl[i].band)
            why = "a faixa deixou de ter duas linhas com a mesma chave";
         else if(alive)
            why = "a linha continua no grafico | alarme individual retirado (agrupada numa faixa ou fora do filtro)";
         else
            why = "a linha ja nao existe no grafico";

         PrintFormat("[RW] alarme removido | %s | %s",
                     (StringLen(m_lvl[i].label) > 0 ? m_lvl[i].label : m_lvl[i].key),
                     why);
         RemoveLevel(i);
        }
     }

   //--- varredura de toque: compara o preco actual com o nivel vigiado
   void            TouchScan()
     {
      if(!m_ready || !m_touchAlerts)
         return;

      const int n = ArraySize(m_lvl);

      for(int i = 0; i < n; i++)
        {
         const double bid = SymbolInfoDouble(m_lvl[i].symbol, SYMBOL_BID);

         if(bid <= 0.0)
            continue;

         const double lvl  = m_lvl[i].price;
         const double prev = m_lvl[i].last;
         const double atr  = ATR(m_lvl[i].symbol);
         const double need = (m_touchRearmATR > 0.0 && atr > 0.0 ? m_touchRearmATR * atr : 0.0);

         //--- faixa (duas linhas com a mesma descricao): um aviso quando o
         //    preco ENTRA na zona, nao um por cada linha cruzada.
         if(m_lvl[i].band)
           {
            const double lo = m_lvl[i].lo;
            const double hi = m_lvl[i].hi;

            const bool inside     = (bid  >= lo && bid  <= hi);
            const bool prevInside = (prev >= lo && prev <= hi);

            // Rearme: so depois de o preco sair da faixa com margem.
            if(!m_lvl[i].armed && (bid < lo - need || bid > hi + need))
               m_lvl[i].armed = true;

            if(m_lvl[i].armed && inside && !prevInside)
              {
               Fire("band_" + m_lvl[i].key, RW_WARN,
                    StringFormat("%s ENTROU na faixa %s | %.2f a %.2f | preco %.2f",
                                 m_lvl[i].symbol, m_lvl[i].label, lo, hi, bid), false);
               m_lvl[i].armed = false;
              }

            m_lvl[i].last = bid;
            continue;
           }

         //--- rearme por distancia, nunca por tempo: depois de tocar, o nivel
         //    fica silencioso ate o preco se afastar TouchRearmATR x ATR.
         if(!m_lvl[i].armed)
           {
            if(lvl <= 0.0 || MathAbs(bid - lvl) >= need)
               m_lvl[i].armed = true;
           }

         if(prev > 0.0 && lvl > 0.0 && m_lvl[i].armed)
           {
            const bool crossedUp   = (prev < lvl && bid >= lvl);
            const bool crossedDown = (prev > lvl && bid <= lvl);

            if(crossedUp || crossedDown)
              {
               Fire("touch_" + m_lvl[i].key, RW_WARN,
                    StringFormat("%s TOCOU %s | nivel %.2f | preco %.2f | veio %s",
                                 m_lvl[i].symbol, m_lvl[i].label, lvl, bid,
                                 (crossedUp ? "por baixo" : "por cima")), false);
               m_lvl[i].armed = false;
              }
           }

         m_lvl[i].last = bid;
        }
     }

   void            Fire(const string key, const ENUM_RW_LEVEL level, const string text,
                        const bool useCooldown = true)
     {
      // O toque na linha e um acontecimento (o preco cruzou o nivel), nao um
      // lembrete programado: nao passa pelo cronometro de cooldown.
      if(useCooldown && Cooling(key))
         return;

      MarkFired(key);

      const string tag = (level == RW_CRITICAL ? "CRITICO" : (level == RW_WARN ? "AVISO" : "INFO"));
      const string msg = "[RW][" + tag + "] " + text;

      const double eq = AccountInfoDouble(ACCOUNT_EQUITY);
      const double mg = AccountInfoDouble(ACCOUNT_MARGIN);

      // Sem margem usada nao existe nivel de margem: imprimir 0.0% seria um
      // valor falso (parece falencia quando nao ha posicoes).
      if(mg > 0.0)
         PrintFormat("%s | equity=%.2f | margin_level=%.1f%%",
                     msg, eq, AccountInfoDouble(ACCOUNT_MARGIN_LEVEL));
      else
         PrintFormat("%s | equity=%.2f | margin_level=n/a (sem margem usada)",
                     msg, eq);

      // Alertas informativos (break-even do cluster, preco de liquidez) sao
      // contexto: ficam no log e no grafico, mas nao interrompem o operador
      // nem tocam som, a menos que InfoAlerts esteja ligado.
      if(level == RW_INFO && !m_infoAlerts)
         return;

      // A janela Alert() e opcional: por omissao fica desligada e o aviso
      // chega pelo som e pelo journal, sem interromper o trabalho.
      if(m_popup)
         Alert(msg);

      // PlaySound devolve false quando o ficheiro nao existe: sem esta
      // verificacao o journal diria "som" e o operador ouvia silencio.
      if(m_sound && StringLen(m_soundFile) > 0)
        {
         if(!PlaySound(m_soundFile) && !m_soundWarned)
           {
            m_soundWarned = true;
            PrintFormat("[RW] som indisponivel | ficheiro=%s | o alerta segue no journal sem som",
                        m_soundFile);
           }
        }

      if(m_push)
         SendNotification(msg);
     }

   //--- desenho: so no simbolo do grafico, porque linhas sao do grafico actual
   void            DrawLine(const string name, const double price, const color clr, const ENUM_LINE_STYLE style, const string text)
     {
      if(!m_draw || price <= 0.0)
         return;

      const string obj = RW_PREFIX + name;

      if(ObjectFind(0, obj) < 0)
        {
         if(!ObjectCreate(0, obj, OBJ_HLINE, 0, 0, price))
            return;
        }
      else
         ObjectSetDouble(0, obj, OBJPROP_PRICE, price);

      ObjectSetInteger(0, obj, OBJPROP_COLOR, clr);
      ObjectSetInteger(0, obj, OBJPROP_STYLE, style);
      ObjectSetInteger(0, obj, OBJPROP_WIDTH, 1);
      ObjectSetInteger(0, obj, OBJPROP_BACK, true);
      ObjectSetInteger(0, obj, OBJPROP_SELECTABLE, false);
      ObjectSetString(0, obj, OBJPROP_TEXT, text);
     }

   void            CleanDraw()
     {
      const int total = ObjectsTotal(0, 0, -1);

      for(int i = total - 1; i >= 0; i--)
        {
         const string name = ObjectName(0, i, 0, -1);

         if(StringFind(name, RW_PREFIX) == 0)
            ObjectDelete(0, name);
        }
     }

public:
                   CRiskAlertManager() : m_ready(false), m_evalCount(0), m_keyCount(0) {}

   bool            Init(const string symbolFilter,
                        const long magicFilter,
                        const bool onlyManual,
                        const ENUM_TIMEFRAMES atrTF,
                        const int atrPeriod,
                        const double warnATR,
                        const double critATR,
                        const double lossWarnPct,
                        const double lossCritPct,
                        const double marginWarn,
                        const double marginCrit,
                        const double stopOutLevel,
                        const bool warnNoSL,
                        const int cooldownSec,
                        const bool push,
                        const bool sound,
                        const string soundFile,
                        const bool draw,
                        const bool verbose,
                        const bool infoAlerts = false,
                        const double stopoutWarnATR = 6.0,
                        const double stopoutCritATR = 3.0,
                        const bool touchAlerts = true,
                        const bool watchChartLines = true,
                        const string chartLinePrefix = "",
                        const bool riskAlerts = true,
                        const bool closeAlerts = true)
     {
      m_symbolFilter = symbolFilter;
      m_magicFilter  = magicFilter;
      m_onlyManual   = onlyManual;
      m_atrTF        = atrTF;
      m_atrPeriod    = (atrPeriod < 2 ? 14 : atrPeriod);
      m_warnATR      = (warnATR   <= 0.0 ? 1.0 : warnATR);
      m_critATR      = (critATR  <= m_warnATR ? m_warnATR * 2.0 : critATR);
      m_lossWarnPct  = (lossWarnPct <= 0.0 ? 3.0 : lossWarnPct);
      m_lossCritPct  = (lossCritPct <= m_lossWarnPct ? m_lossWarnPct * 2.0 : lossCritPct);
      m_marginWarn   = (marginWarn <= 0.0 ? 300.0 : marginWarn);
      m_marginCrit   = (marginCrit <= 0.0 || marginCrit >= m_marginWarn ? m_marginWarn * 0.5 : marginCrit);
      m_stopOutLevel = (stopOutLevel <= 0.0 ? 20.0 : stopOutLevel);
      m_stopoutWarnATR = (stopoutWarnATR <= 0.0 ? 6.0 : stopoutWarnATR);
      m_stopoutCritATR = (stopoutCritATR <= 0.0 || stopoutCritATR >= m_stopoutWarnATR
                          ? m_stopoutWarnATR * 0.5 : stopoutCritATR);
      m_warnNoSL     = warnNoSL;
      m_cooldownSec  = (cooldownSec < 10 ? 10 : cooldownSec);
      m_push         = push;
      m_sound        = sound;
      // A janela Alert() fica desligada ate o runner dizer o contrario
      // (SetPopupAlerts): o journal nunca deve prometer uma janela que nao abre.
      m_popup        = false;
      m_soundFile    = soundFile;
      m_soundWarned  = false;
      m_draw         = draw;
      m_verbose      = verbose;
      m_infoAlerts   = infoAlerts;
      m_touchAlerts   = touchAlerts;
      m_touchRearmATR = 0.20;   // rearme por distancia; SetTouchRearm() ajusta
      m_watchLines    = watchChartLines;
      m_chartLinePrefix = chartLinePrefix;
      m_riskAlerts    = riskAlerts;
      m_closeAlerts   = closeAlerts;
      // Exposicao estrutural desligada por omissao; o runner liga-a (ou nao)
      // com SetExposureAlerts() depois do Init.
      m_exposureAlerts  = false;
      m_exposureWarnPct = 15.0;
      m_exposureCritPct = 40.0;

      m_ready = true;

      PrintFormat("[RW] RiskAlertManager iniciado | TF=%d | ATR=%d | aviso=%.2fx | critico=%.2fx | perda %.1f%%/%.1f%% | margem %.0f%%/%.0f%% | cooldown=%ds | push=%s | toque=%s | linhas=%s | risco=%s | fecho=%s | rearme=%.2fx",
                  (int)m_atrTF, m_atrPeriod, m_warnATR, m_critATR,
                  m_lossWarnPct, m_lossCritPct, m_marginWarn, m_marginCrit,
                  m_cooldownSec, (m_push ? "sim" : "nao"),
                  (m_touchAlerts ? "sim" : "nao"),
                  (m_watchLines ? "sim" : "nao"),
                  (m_riskAlerts ? "sim" : "nao"),
                  (m_closeAlerts ? "sim" : "nao"), m_touchRearmATR);

      // O banner acima diz o que foi PEDIDO. Se o terminal nao puder cumprir
      // (notificacoes push desligadas), diz-se aqui, para o journal nao mentir.
      if(m_push && !TerminalInfoInteger(TERMINAL_NOTIFICATIONS_ENABLED))
         Print("[RW] push pedido mas as notificacoes do terminal estao DESLIGADAS | o push nao sai");

      return true;
     }

   //------------------------------------------------------------------
   // Exposicao estrutural: responde "se todas as ordens pendentes
   // executarem, quanta margem fica comprometida?". Nao usa ATR nem
   // percentagem do balance, por isso pode ficar ligada mesmo com os
   // alertas calculados desligados (RiskAlerts=false).
   //------------------------------------------------------------------
   void            SetExposureAlerts(const bool on, const double warnPct = 20.0,
                                     const double critPct = 50.0)
     {
      m_exposureAlerts  = on;
      m_exposureWarnPct = (warnPct <= 0.0 ? 20.0 : warnPct);
      m_exposureCritPct = (critPct <= m_exposureWarnPct ? m_exposureWarnPct * 2.0 : critPct);

      if(m_verbose)
         PrintFormat("[RW] exposicao estrutural %s | aviso %.0f%% | critico %.0f%% do equity",
                     (on ? "ligada" : "desligada"), m_exposureWarnPct, m_exposureCritPct);
     }

   //------------------------------------------------------------------
   // Janela Alert() ligada/desligada. O som, o journal e o push nao
   // dependem disto: servem para reduzir interrupcoes no ecra sem
   // perder o aviso sonoro.
   //------------------------------------------------------------------
   void            SetPopupAlerts(const bool on) { m_popup = on; }

   //------------------------------------------------------------------
   // Rearme do alarme de toque. Nao ha cronometro: depois de tocar, o
   // nivel fica silencioso ate o preco se afastar TouchRearmATR x ATR.
   // 0 desliga o rearme (alerta em cada cruzamento).
   //------------------------------------------------------------------
   void            SetTouchRearm(const double atrMult) { m_touchRearmATR = (atrMult < 0.0 ? 0.0 : atrMult); }

   void            Deinit()
     {
      const int n = ArraySize(m_sym);

      for(int i = 0; i < n; i++)
         if(m_sym[i].atrHandle != INVALID_HANDLE)
            IndicatorRelease(m_sym[i].atrHandle);

      ArrayResize(m_sym, 0);
      ArrayResize(m_lvl, 0);
      CleanDraw();
      m_ready = false;

      PrintFormat("[RW] parado | avaliacoes=%I64d", m_evalCount);
     }

   //--- chamar em cada tick: dispara som no instante em que o preco toca o nivel
   void            TouchCheck()
     {
      TouchScan();
     }

   //--- chamar no OnTradeTransaction do programa: avisa quando algo fecha
   void            DealClosed(const ulong dealTicket)
     {
      if(!m_ready || !m_closeAlerts || dealTicket == 0)
         return;

      if(!HistoryDealSelect(dealTicket))
         return;

      const long entry = HistoryDealGetInteger(dealTicket, DEAL_ENTRY);

      if(entry != DEAL_ENTRY_OUT && entry != DEAL_ENTRY_OUT_BY)
         return;   // so fechos (parciais incluidas)

      const string sym   = HistoryDealGetString(dealTicket, DEAL_SYMBOL);
      const double vol   = HistoryDealGetDouble(dealTicket, DEAL_VOLUME);
      const double gross = HistoryDealGetDouble(dealTicket, DEAL_PROFIT);
      const double swap  = HistoryDealGetDouble(dealTicket, DEAL_SWAP);
      const double comm  = HistoryDealGetDouble(dealTicket, DEAL_COMMISSION);
      const double fee   = HistoryDealGetDouble(dealTicket, DEAL_FEE);
      const long   magic = HistoryDealGetInteger(dealTicket, DEAL_MAGIC);

      if(m_magicFilter != 0 && magic != m_magicFilter)
         return;

      if(m_onlyManual && magic != 0)
         return;

      if(!SymbolAllowed(sym))
         return;

      // A taxa (DEAL_FEE) tambem entra no resultado: sem ela o "resultado"
      // anunciado era maior do que o dinheiro que realmente ficou na conta.
      const double net = gross + swap + comm + fee;

      Fire("closed_" + IntegerToString((int)dealTicket), RW_WARN,
           StringFormat("%s FECHOU %.2f lotes | resultado %.2f (bruto %.2f, swap %.2f, comissao %.2f, taxa %.2f) | equity %.2f",
                        sym, vol, net, gross, swap, comm, fee, AccountInfoDouble(ACCOUNT_EQUITY)));
     }

   //--- exposicao estrutural: margem necessaria se as pendentes executarem
   void            CheckPotentialExposure()
     {
      if(!m_exposureAlerts || !m_ready)
         return;

      const double equity = AccountInfoDouble(ACCOUNT_EQUITY);

      if(equity <= 0.0)
         return;

      const int totalOrders = OrdersTotal();

      if(totalOrders <= 0)
         return;

      string syms[];
      double pendLots[];
      int    pendCount[];

      for(int i = 0; i < totalOrders; i++)
        {
         const ulong oticket = OrderGetTicket(i);

         if(oticket == 0)
            continue;

         const string osym = OrderGetString(ORDER_SYMBOL);

         if(!SymbolAllowed(osym))
            continue;

         const long omagic = OrderGetInteger(ORDER_MAGIC);

         if(m_magicFilter != 0 && omagic != m_magicFilter)
            continue;

         if(m_onlyManual && omagic != 0)
            continue;

         const ENUM_ORDER_TYPE otype = (ENUM_ORDER_TYPE)OrderGetInteger(ORDER_TYPE);

         if(otype != ORDER_TYPE_BUY_LIMIT && otype != ORDER_TYPE_SELL_LIMIT &&
            otype != ORDER_TYPE_BUY_STOP && otype != ORDER_TYPE_SELL_STOP &&
            otype != ORDER_TYPE_BUY_STOP_LIMIT && otype != ORDER_TYPE_SELL_STOP_LIMIT)
            continue;

         const double ovol = OrderGetDouble(ORDER_VOLUME_CURRENT);

         if(ovol <= 0.0)
            continue;

         int idx = -1;
         const int n = ArraySize(syms);

         for(int k = 0; k < n; k++)
            if(syms[k] == osym)
              {
               idx = k;
               break;
              }

         if(idx < 0)
           {
            idx = n;
            ArrayResize(syms, idx + 1);
            ArrayResize(pendLots, idx + 1);
            ArrayResize(pendCount, idx + 1);
            syms[idx]      = osym;
            pendLots[idx]  = 0.0;
            pendCount[idx] = 0;
           }

         pendLots[idx]  += ovol;
         pendCount[idx] += 1;
        }

      const int nSyms = ArraySize(syms);

      for(int s = 0; s < nSyms; s++)
        {
         const string sym = syms[s];
         const double ask = SymbolInfoDouble(sym, SYMBOL_ASK);

         if(ask <= 0.0)
            continue;

         double openLots = 0.0;

         for(int p = 0; p < PositionsTotal(); p++)
           {
            if(PositionGetTicket(p) == 0)
               continue;

            if(PositionGetString(POSITION_SYMBOL) != sym)
               continue;

            const long pmagic = PositionGetInteger(POSITION_MAGIC);

            if(m_magicFilter != 0 && pmagic != m_magicFilter)
               continue;

            if(m_onlyManual && pmagic != 0)
               continue;

            openLots += PositionGetDouble(POSITION_VOLUME);
           }

         const double gross = openLots + pendLots[s];

         // Metrica util nesta conta: com alavancagem alta a margem e sempre
         // minuscula, por isso o risco real nao e a margem e sim o valor de
         // face. Mede-se quanto custa um movimento adverso de 1%.
         const double contract = SymbolInfoDouble(sym, SYMBOL_TRADE_CONTRACT_SIZE);

         if(contract <= 0.0)
            continue;

         const double notional  = gross * contract * ask;
         const double lossPer1  = notional * 0.01;
         const double pct       = lossPer1 / equity * 100.0;
         const double leverage  = notional / equity;
         const string txt = StringFormat("%s: %.2f lotes pendentes em %d ordem(ns) | total %.2f lotes | exposicao %.0f (%.1fx o equity) | movimento adverso de 1%% custa %.2f (%.1f%% do equity)",
                                         sym, pendLots[s], pendCount[s], gross, notional,
                                         leverage, lossPer1, pct);

         if(pct >= m_exposureCritPct)
            Fire("pexp_" + sym, RW_CRITICAL, txt);
         else if(pct >= m_exposureWarnPct)
            Fire("pexp_" + sym, RW_WARN, txt);
         else if(m_verbose)
            PrintFormat("[RW] %s: %.2f lotes pendentes | exposicao %.1fx equity | 1%% adverso = %.1f%% do equity",
                        sym, pendLots[s], leverage, pct);
        }
     }

   //------------------------------------------------------------------
   // Uma passagem completa: conta, cluster por simbolo, posicao a posicao.
   //------------------------------------------------------------------
   void            Evaluate()
     {
      if(!m_ready)
         return;

      m_evalCount++;

      // Modo "so linhas": os limiares calculados (ATR, % do balance, margem,
      // break-even, posicao) ficam desligados. Continuam activos os niveis
      // desenhados, o aviso de fecho de posicao e, se ligada, a exposicao
      // estrutural (ordens pendentes), que nao depende de ATR nem de %.
      if(!m_riskAlerts)
        {
         SyncChartLines();
         TouchScan();
         CheckPotentialExposure();
         return;
        }

      const double balance = AccountInfoDouble(ACCOUNT_BALANCE);
      const double equity  = AccountInfoDouble(ACCOUNT_EQUITY);
      const double margin  = AccountInfoDouble(ACCOUNT_MARGIN);
      const double freeM   = AccountInfoDouble(ACCOUNT_MARGIN_FREE);
      const double mlvl    = AccountInfoDouble(ACCOUNT_MARGIN_LEVEL);
      const double profit  = AccountInfoDouble(ACCOUNT_PROFIT);
      const double lossPct = (balance > 0.0 ? (-profit / balance) * 100.0 : 0.0);

      //--- 1. nivel da conta
      if(lossPct >= m_lossCritPct)
         Fire("acc_loss", RW_CRITICAL,
              StringFormat("perda flutuante %.2f USD = %.2f%% do balance (limite %.2f%%), equity %.2f",
                           -profit, lossPct, m_lossCritPct, equity));
      else if(lossPct >= m_lossWarnPct)
         Fire("acc_loss", RW_WARN,
              StringFormat("perda flutuante %.2f USD = %.2f%% do balance (aviso %.2f%%)",
                           -profit, lossPct, m_lossWarnPct));

      if(margin > 0.0 && mlvl > 0.0)
        {
         if(mlvl <= m_marginCrit)
            Fire("acc_margin", RW_CRITICAL,
                 StringFormat("margin level %.0f%% abaixo do critico %.0f%% | margem livre %.2f | liquidez a %.0f%%",
                              mlvl, m_marginCrit, freeM, m_stopOutLevel));
         else if(mlvl <= m_marginWarn)
            Fire("acc_margin", RW_WARN,
                 StringFormat("margin level %.0f%% abaixo do aviso %.0f%% | margem livre %.2f",
                              mlvl, m_marginWarn, freeM));
        }
      else if(margin <= 0.0 && PositionsTotal() > 0)
        {
         // Sem margem consumida com posicoes abertas: conta em hedge total ou isenta.
         if(m_verbose)
            PrintFormat("[RW] margem zero com %d posicoes abertas", PositionsTotal());
        }

      //--- 2. agregado por simbolo: exposicao, break-even e preco de liquidez
      const int total = PositionsTotal();
      string symbols[];
      double totalLots[];
      double sumLotsPrice[];
      double netDirection[];

      for(int i = 0; i < total; i++)
        {
         const ulong ticket = PositionGetTicket(i);

         if(ticket == 0)
            continue;

         const string sym = PositionGetString(POSITION_SYMBOL);

         if(!SymbolAllowed(sym))
            continue;

         const long magic = PositionGetInteger(POSITION_MAGIC);

         if(m_magicFilter != 0 && magic != m_magicFilter)
            continue;

         if(m_onlyManual && magic != 0)
            continue;

         int idx = -1;
         const int nSym = ArraySize(symbols);

         for(int k = 0; k < nSym; k++)
            if(symbols[k] == sym)
              {
               idx = k;
               break;
              }

         if(idx < 0)
           {
            idx = nSym;
            ArrayResize(symbols, idx + 1);
            ArrayResize(totalLots, idx + 1);
            ArrayResize(sumLotsPrice, idx + 1);
            ArrayResize(netDirection, idx + 1);
            symbols[idx]     = sym;
            totalLots[idx]   = 0.0;
            sumLotsPrice[idx] = 0.0;
            netDirection[idx] = 0.0;
           }

         const double lots = PositionGetDouble(POSITION_VOLUME);
         const double open = PositionGetDouble(POSITION_PRICE_OPEN);
         const long   type = PositionGetInteger(POSITION_TYPE);

         totalLots[idx]    += lots;
         sumLotsPrice[idx] += lots * open;
         netDirection[idx] += (type == POSITION_TYPE_BUY ? lots : -lots);
        }

      const int nSym = ArraySize(symbols);

      for(int s = 0; s < nSym; s++)
        {
         const string sym = symbols[s];
         const double lots = totalLots[s];

         if(lots <= 0.0)
            continue;

         const double atr = ATR(sym);
         const double be  = sumLotsPrice[s] / lots;
         const double bid = SymbolInfoDouble(sym, SYMBOL_BID);
         const double ask = SymbolInfoDouble(sym, SYMBOL_ASK);
         const double mid = (bid + ask) / 2.0;
         const bool   netLong = (netDirection[s] > 0.0);

         // break-even do cluster: linha de referencia + nivel vigiado
         if(atr > 0.0)
           {
            const double beATR = MathAbs(mid - be) / atr;

            if(m_draw && sym == _Symbol)
               DrawLine("BE_" + sym, be, clrGold, STYLE_SOLID,
                        StringFormat("break-even %.2f", be));

            TrackLevel("be_" + sym, sym, be, "break-even do cluster");

            // Cluster com compras e vendas iguais nao e "vendido": diz-se o que e.
            const string dirTag = (netDirection[s] > 0.0 ? "comprado" :
                                   (netDirection[s] < 0.0 ? "vendido" : "neutro (compras = vendas)"));

            Fire("be_" + sym, RW_INFO,
                 StringFormat("%s: break-even do cluster %.2f, preco %.2f | %.2f ATR de distancia | %s",
                              sym, be, mid, beATR, dirTag));
           }

         // preco estimado de liquidez para este simbolo
         const double tickVal  = SymbolInfoDouble(sym, SYMBOL_TRADE_TICK_VALUE);
         const double tickSize = SymbolInfoDouble(sym, SYMBOL_TRADE_TICK_SIZE);
         const double valuePerUnit = (tickSize > 0.0 ? lots * tickVal / tickSize : 0.0);

         if(valuePerUnit > 0.0 && margin > 0.0)
           {
            const double budget = equity - (m_stopOutLevel / 100.0) * margin;
            const double move   = budget / valuePerUnit;

            // Um cluster equilibrado nao tem lado de liquidez: estimar um preco
            // seria inventar uma direccao que o livro nao tem.
            if(move > 0.0 && netDirection[s] != 0.0)
              {
               const double stopPrice = (netLong ? mid - move : mid + move);
               const double distATR   = (atr > 0.0 ? move / atr : 0.0);

               // Exposicao minuscula face a margem gera distancias absurdas
               // (milhares de ATR). Nesse caso o preco nao tem utilidade e o
               // alerta passa a ser apenas informativo em ATR.
               if(distATR > 100.0)
                 {
                  if(m_verbose)
                     PrintFormat("[RW] %s: liquidez a %.0f ATR de distancia | preco omitido (longe demais para ser util)",
                                 sym, distATR);
                 }
               else
                 {
                  if(m_draw && sym == _Symbol)
                     DrawLine("STOPOUT_" + sym, stopPrice, clrRed, STYLE_DOT,
                              StringFormat("liquidez %.0f%% | %.1f ATR", m_stopOutLevel, distATR));

                  TrackLevel("so_" + sym, sym, stopPrice, "preco de liquidez (stop out)");

                  Fire("stopout_" + sym, RW_INFO,
                       StringFormat("%s: liquidez estimada a %.2f (%.1f ATR de distancia, stop out %.0f%%)",
                                    sym, stopPrice, distATR, m_stopOutLevel));
                 }
              }
            else if(m_verbose && move > 0.0)
               PrintFormat("[RW] %s: cluster equilibrado (compras = vendas) | liquidez nao estimada", sym);
           }
        }

      //--- 2b. exposicao potencial: posicoes + ordens pendentes
      // Uma pendente ainda nao e risco realizado, mas passa a ser no instante
      // em que executa. Aqui a liquidez e recalculada como se todas as
      // pendentes do simbolo fossem preenchidas ao preco actual, usando a
      // margem estimada por OrderCalcMargin (e nao a margem corrente, que
      // subestima o risco futuro).
      const int ordersTotal = OrdersTotal();

      if(ordersTotal > 0 && equity > 0.0)
        {
         string pSym[];
         double pLots[];

         for(int i = 0; i < ordersTotal; i++)
           {
            const ulong oticket = OrderGetTicket(i);

            if(oticket == 0)
               continue;

            const string osym = OrderGetString(ORDER_SYMBOL);

            if(!SymbolAllowed(osym))
               continue;

            const long omagic = OrderGetInteger(ORDER_MAGIC);

            if(m_magicFilter != 0 && omagic != m_magicFilter)
               continue;

            if(m_onlyManual && omagic != 0)
               continue;

            const ENUM_ORDER_TYPE otype = (ENUM_ORDER_TYPE)OrderGetInteger(ORDER_TYPE);

            if(otype != ORDER_TYPE_BUY_LIMIT && otype != ORDER_TYPE_SELL_LIMIT &&
               otype != ORDER_TYPE_BUY_STOP && otype != ORDER_TYPE_SELL_STOP &&
               otype != ORDER_TYPE_BUY_STOP_LIMIT && otype != ORDER_TYPE_SELL_STOP_LIMIT)
               continue;

            const double ovol = OrderGetDouble(ORDER_VOLUME_CURRENT);

            if(ovol <= 0.0)
               continue;

            int idx = -1;
            const int np = ArraySize(pSym);

            for(int k = 0; k < np; k++)
               if(pSym[k] == osym)
                 {
                  idx = k;
                  break;
                 }

            if(idx < 0)
              {
               idx = np;
               ArrayResize(pSym, idx + 1);
               ArrayResize(pLots, idx + 1);
               pSym[idx]  = osym;
               pLots[idx] = 0.0;
              }

            pLots[idx] += ovol;
           }

         const int nPend = ArraySize(pSym);
         const int nPos  = ArraySize(symbols);

         for(int s = 0; s < nPend; s++)
           {
            const string psym = pSym[s];

            if(pLots[s] <= 0.0)
               continue;

            double existing = 0.0;

            for(int k = 0; k < nPos; k++)
               if(symbols[k] == psym)
                 {
                  existing = totalLots[k];
                  break;
                 }

            const double gross = existing + pLots[s];

            if(gross <= 0.0)
               continue;

            const double atr = ATR(psym);
            const double ask = SymbolInfoDouble(psym, SYMBOL_ASK);

            if(atr <= 0.0 || ask <= 0.0)
               continue;

            double potMargin = 0.0;

            if(!OrderCalcMargin(ORDER_TYPE_BUY, psym, gross, ask, potMargin) || potMargin <= 0.0)
               potMargin = margin;   // estimativa de recurso

            const double budget = equity - (m_stopOutLevel / 100.0) * potMargin;

            if(budget <= 0.0)
              {
               Fire("exp_" + psym, RW_CRITICAL,
                    StringFormat("%s: exposicao potencial %.2f lotes (%.2f posicoes + %.2f pendentes) ja consome a margem disponivel",
                                 psym, gross, existing, pLots[s]));
               continue;
              }

            const double tickVal  = SymbolInfoDouble(psym, SYMBOL_TRADE_TICK_VALUE);
            const double tickSize = SymbolInfoDouble(psym, SYMBOL_TRADE_TICK_SIZE);

            if(tickVal <= 0.0 || tickSize <= 0.0)
               continue;

            const double perUnit   = gross * tickVal / tickSize;
            const double move      = budget / perUnit;
            const double distATR   = move / atr;
            const string expoTxt   = StringFormat("%s: exposicao potencial %.2f lotes (%.2f em posicoes + %.2f pendentes) | liquidez a %.1f ATR (movimento %.2f) | equity %.2f",
                                                  psym, gross, existing, pLots[s], distATR, move, equity);

            if(distATR <= m_stopoutCritATR)
               Fire("exp_" + psym, RW_CRITICAL, expoTxt);
            else if(distATR <= m_stopoutWarnATR)
               Fire("exp_" + psym, RW_WARN, expoTxt);
            else if(m_verbose)
               PrintFormat("[RW] %s: exposicao potencial %.2f lotes | liquidez a %.1f ATR",
                           psym, gross, distATR);
           }
        }

      //--- 3. posicao a posicao
      for(int i = 0; i < total; i++)
        {
         const ulong ticket = PositionGetTicket(i);

         if(ticket == 0)
            continue;

         const string sym = PositionGetString(POSITION_SYMBOL);

         if(!SymbolAllowed(sym))
            continue;

         const long magic = PositionGetInteger(POSITION_MAGIC);

         if(m_magicFilter != 0 && magic != m_magicFilter)
            continue;

         if(m_onlyManual && magic != 0)
            continue;

         const long   type  = PositionGetInteger(POSITION_TYPE);
         const double lots  = PositionGetDouble(POSITION_VOLUME);
         const double open  = PositionGetDouble(POSITION_PRICE_OPEN);
         const double sl    = PositionGetDouble(POSITION_SL);
         const double bid   = SymbolInfoDouble(sym, SYMBOL_BID);
         const double ask   = SymbolInfoDouble(sym, SYMBOL_ASK);
         const double atr   = ATR(sym);
         const double pnl   = PositionGetDouble(POSITION_PROFIT);

         if(atr <= 0.0)
            continue;

         const bool   isBuy = (type == POSITION_TYPE_BUY);
         const double adverse = (isBuy ? (open - bid) : (ask - open));
         const double mult    = adverse / atr;
         const string key     = StringFormat("pos_%I64u", ticket);

         // Um unico alerta por posicao e por patamar: a ausencia de SL entra
         // como informacao no proprio texto, para nao duplicar o aviso.
         const string slTag = (m_warnNoSL && sl <= 0.0 ? " SEM SL" : "");

         if(mult >= m_critATR)
           {
            Fire(key + "_crit", RW_CRITICAL,
                 StringFormat("%s #%I64u %s %.2f lotes%s | %.2f ATR contra (critico %.2f) | P/L %.2f",
                              sym, ticket, (isBuy ? "BUY" : "SELL"), lots, slTag, mult, m_critATR, pnl));

            // Histerese: ao entrar em critico, o patamar de aviso fica marcado
            // para nao alternar aviso/critico a cada oscilacao na fronteira.
            MarkFired(key + "_warn");
           }
         else if(mult >= m_warnATR)
            Fire(key + "_warn", RW_WARN,
                 StringFormat("%s #%I64u %s %.2f lotes%s | %.2f ATR contra (aviso %.2f) | P/L %.2f",
                              sym, ticket, (isBuy ? "BUY" : "SELL"), lots, slTag, mult, m_warnATR, pnl));
         else if(m_verbose && m_warnNoSL && sl <= 0.0)
            PrintFormat("[RW] %s #%I64u sem SL | %.2f ATR contra | P/L %.2f",
                        sym, ticket, mult, pnl);

         const double linePrice = (isBuy ? open - m_warnATR * atr : open + m_warnATR * atr);

         if(m_draw && sym == _Symbol)
            DrawLine("ATR_" + IntegerToString((int)ticket), linePrice, clrOrange, STYLE_DASH,
                     StringFormat("%.1f ATR contra #%I64u", m_warnATR, ticket));

         TrackLevel("atr_" + IntegerToString((int)ticket), sym, linePrice,
                    StringFormat("%.1f ATR contra #%I64u", m_warnATR, ticket));
        }

      // Linhas horizontais do utilizador + verificacao de toque nesta passagem.
      SyncChartLines();
      TouchScan();
     }

   //--- estado para o Comment() do grafico
   string          Summary()
     {
      const double balance = AccountInfoDouble(ACCOUNT_BALANCE);
      const double equity  = AccountInfoDouble(ACCOUNT_EQUITY);
      const double profit  = AccountInfoDouble(ACCOUNT_PROFIT);
      const double margin  = AccountInfoDouble(ACCOUNT_MARGIN);
      const double mlvl    = AccountInfoDouble(ACCOUNT_MARGIN_LEVEL);

      // Percentagem do balance com o sinal do proprio resultado: um lucro nao
      // pode aparecer como percentagem negativa (era o que a formula antiga
      // fazia, ao inverter o sinal).
      const double profitPct = (balance > 0.0 ? (profit / balance) * 100.0 : 0.0);

      // Sem margem usada nao ha nivel de margem: dizer 0% seria falso.
      const string mlvlTxt = (margin > 0.0 ? StringFormat("%.0f%%", mlvl) : "n/a");

      return StringFormat("RiskWatch | posicoes=%d | equity=%.2f | flutuante=%.2f (%.2f%% do balance) | margin=%s | avaliacoes=%I64d",
                          PositionsTotal(), equity, profit, profitPct, mlvlTxt, m_evalCount);
     }
  };

#endif // __RISK_ALERT_MANAGER_MQH__
//+------------------------------------------------------------------+
