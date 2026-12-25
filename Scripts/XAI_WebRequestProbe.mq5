//+------------------------------------------------------------------+
//| XAI_WebRequestProbe.mq5                                          |
//| Diagnostico: descobre quais portas locais estao na allowlist de  |
//| WebRequest do terminal. Nao envia credenciais, nao opera, nao    |
//| altera nada. Uma porta Nao listada devolve sempre 4014.          |
//+------------------------------------------------------------------+
#property script_show_inputs
#property version   "1.00"

input string ProbeHost   = "127.0.0.1";
input int    PortStart   = 9000;
input int    PortEnd     = 9030;
input string ProbePath   = "/api/ai/predict?symbol=XAUUSD&timeframe=H1";
input int    TimeoutMs   = 3000;

void OnStart()
{
   string cabecalhos = "Accept: application/json\r\n";
   uchar  dados[];
   uchar  corpo[];
   string respHdr = "";
   int    listadas = 0;

   PrintFormat("[PROBE] inicio | host=%s | portas %d..%d | caminho=%s",
               ProbeHost, PortStart, PortEnd, ProbePath);

   for(int p = PortStart; p <= PortEnd; p++)
     {
      string url = StringFormat("http://%s:%d%s", ProbeHost, p, ProbePath);
      ResetLastError();
      ArrayResize(corpo, 0);
      respHdr = "";
      int res = WebRequest("GET", url, cabecalhos, TimeoutMs, dados, corpo, respHdr);
      int err = GetLastError();

      if(res == -1)
        {
         // 4014 = URL fora da lista (ou checkbox 'Allow WebRequest' desligado).
         if(err == 4014)
            continue;
         // Qualquer outro erro significa que a URL PASSOU pela allowlist.
         listadas++;
         PrintFormat("[PROBE] porta=%d | LISTADA | sem servidor (erro=%d)", p, err);
         continue;
        }

      listadas++;
      int n = ArraySize(corpo);
      PrintFormat("[PROBE] porta=%d | LISTADA | HTTP %d | corpo=%dB", p, res, n);
     }

   PrintFormat("[PROBE] FIM | portas listadas=%d (as omitidas deram 4014)", listadas);
  }
//+------------------------------------------------------------------+
