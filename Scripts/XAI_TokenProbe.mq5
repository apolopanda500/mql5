//+------------------------------------------------------------------+
//| XAI_TokenProbe.mq5                                               |
//| Diagnostico: le o .env com as MESMAS flags do AIConnector e faz   |
//| o GET real ao gateway. Publica tamanho e impressao digital do     |
//| token, nunca o valor. Nao opera, nao altera nada.                 |
//+------------------------------------------------------------------+
#property script_show_inputs
#property version   "1.00"

input string ProbeUrl  = "http://127.0.0.1:9027/api/ai/predict?symbol=XAUUSD&timeframe=H1";
input int    TimeoutMs = 8000;

ulong Digital(const string s)
{
   ulong h = 1469598103934665603;
   for(int i = 0; i < StringLen(s); i++)
     {
      h = h ^ (ulong)StringGetCharacter(s, i);
      h = h * 1099511628211;
     }
   return(h);
}

string ValorDaChave(const string chave, bool &achou)
{
   achou = false;
   int h = FileOpen("XAU_AI_PRO\\.env",
                    FILE_READ | FILE_TXT | FILE_ANSI | FILE_SHARE_READ | FILE_SHARE_WRITE);
   if(h == INVALID_HANDLE)
     {
      PrintFormat("[TOKENPROBE] .env ILEGIVEL | erro=%d", GetLastError());
      return("");
     }

   string achado = "";
   while(!FileIsEnding(h))
     {
      string linha = FileReadString(h);
      if(StringFind(linha, chave) != 0)
         continue;
      int eq = StringFind(linha, "=");
      if(eq < 0)
         continue;
      achado = StringSubstr(linha, eq + 1);
      StringTrimLeft(achado);
      StringTrimRight(achado);
      StringReplace(achado, "\"", "");
      achou = true;
      break;
     }
   FileClose(h);
   return(achado);
}

void OnStart()
{
   bool temPorta = false, temToken = false;
   string porta = ValorDaChave("XAU_GATEWAY_PORT", temPorta);
   string token = ValorDaChave("XAU_GATEWAY_TOKEN", temToken);

   PrintFormat("[TOKENPROBE] .env | PORT achada=%s valor=%s | TOKEN achada=%s len=%d fp=%I64u",
               (temPorta ? "SIM" : "NAO"), porta,
               (temToken ? "SIM" : "NAO"), StringLen(token), Digital(token));

   if(token == "")
     {
      Print("[TOKENPROBE] VEREDITO | o EA enviaria SEM cabecalho Authorization");
      return;
     }

   // Duas tentativas: com e sem o cabecalho, para provar que o 401 e do token
   // e nao da allowlist nem da rota.
   string hdrs = "Accept: application/json\r\n";
   hdrs = hdrs + "Authorization: Bearer " + token + "\r\n";
   uchar dados[];
   uchar res[];

   for(int tentativa = 1; tentativa <= 2; tentativa++)
     {
      string cabe   = (tentativa == 1 ? hdrs : "Accept: application/json\r\n");
      string corpo  = "";
      string resHdr = "";
      ArrayResize(res, 0);
      ResetLastError();
      int st = WebRequest("GET", ProbeUrl, cabe, TimeoutMs, dados, res, resHdr);
      int err = GetLastError();
      corpo = CharArrayToString(res, 0, WHOLE_ARRAY, CP_UTF8);
      PrintFormat("[TOKENPROBE] tentativa=%d (%s) | HTTP=%d | erro=%d | corpo=%dB | inicio=%s",
                  tentativa, (tentativa == 1 ? "COM Bearer" : "SEM Bearer"),
                  st, err, ArraySize(res), StringSubstr(corpo, 0, 60));
     }
  }
//+------------------------------------------------------------------+
