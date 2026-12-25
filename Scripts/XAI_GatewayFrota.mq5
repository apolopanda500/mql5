//+------------------------------------------------------------------+
//| XAI_GatewayFrota.mq5  -  SONDA READ-ONLY                        |
//|                                                                  |
//| Le a porta e o token do .env do projecto (o MESMO ficheiro que o |
//| AIConnector le), pede /api/ai/predict para os 15 simbolos da      |
//| frota em H1 e imprime codigo HTTP + bytes + disponivel.           |
//|                                                                  |
//| NUNCA imprime o token: so o comprimento. Nao escreve ficheiros,   |
//| nao envia ordens, nao altera nada no terminal.                    |
//+------------------------------------------------------------------+
#property copyright "XAU AI PRO - diagnostico"
#property version   "1.00"
#property script_show_inputs
#property strict

input string TimeframeAlvo = "H1";   // timeframe a sondar
input int    TimeoutMs     = 30000;  // timeout do WebRequest

// Os 15 simbolos dos 16 graficos (XAUUSD + 14 pares)
string FROTA[15] =
  {
   "XAUUSD", "USDCLP", "USDCOP", "USDCZK", "USDRUB",
   "USDSGD", "GBPUSD", "USDJPY", "AUDUSD", "USDCAD",
   "NZDUSD", "USDCHF", "USDBRL", "USDSEK", "USDCNH"
  };

//+------------------------------------------------------------------+
//| Le uma chave do .env (mesmo caminho e modo que o AIConnector)      |
//+------------------------------------------------------------------+
string EnvValor(const string chave)
  {
   int h = FileOpen("XAU_AI_PRO\\.env",
                    FILE_READ | FILE_TXT | FILE_ANSI | FILE_SHARE_READ | FILE_SHARE_WRITE);
   if(h == INVALID_HANDLE)
     {
      Print("[FROTA] .env ilegivel | erro=", GetLastError());
      return "";
     }

   string achado = "";
   while(!FileIsEnding(h))
     {
      string linha = FileReadString(h);
      StringTrimLeft(linha);
      StringTrimRight(linha);
      if(StringLen(linha) == 0 || StringGetCharacter(linha, 0) == '#')
         continue;
      int eq = StringFind(linha, "=");
      if(eq <= 0)
         continue;

      string k = StringSubstr(linha, 0, eq);
      string v = StringSubstr(linha, eq + 1);
      StringTrimLeft(k);
      StringTrimRight(k);
      StringTrimLeft(v);
      StringTrimRight(v);

      // remove aspas, se houver
      if(StringLen(v) >= 2)
        {
         ushort prim = StringGetCharacter(v, 0);
         ushort ulti = StringGetCharacter(v, StringLen(v) - 1);
         if((prim == '"' && ulti == '"') || (prim == '\'' && ulti == '\''))
            v = StringSubstr(v, 1, StringLen(v) - 2);
        }

      if(k == chave)
         achado = v;
     }
   FileClose(h);
   return achado;
  }

//+------------------------------------------------------------------+
void OnStart()
  {
   string porta = EnvValor("XAU_GATEWAY_PORT");
   string token = EnvValor("XAU_GATEWAY_TOKEN");

   if(StringLen(porta) == 0)
      porta = "9027";

   Print("[FROTA] inicio | porta=", porta,
         " | token_no_env=", StringLen(token), " chars (valor omitido)",
         " | timeframe=", TimeframeAlvo);

   if(StringLen(token) == 0)
     {
      Print("[FROTA] FIM | ABORTADO: sem token no .env");
      return;
     }

   int disp = 0;
   int falhas = 0;

   for(int i = 0; i < 15; i++)
     {
      string simbolo = FROTA[i];
      string url = "http://127.0.0.1:" + porta + "/api/ai/predict?symbol=" + simbolo +
                   "&timeframe=" + TimeframeAlvo;
      string headers = "Content-Type: application/json\r\n";
      headers = headers + "Authorization: Bearer " + token + "\r\n";

      char post[];
      char result[];
      string result_headers = "";

      ResetLastError();
      int status = WebRequest("GET", url, headers, TimeoutMs, post, result, result_headers);

      if(status == -1)
        {
         int err = GetLastError();
         falhas++;
         Print("[FROTA] ", simbolo, " | WebRequest FALHOU | erro=", err,
               " | (4014 = URL fora da lista / Allow WebRequest desligado)");
         continue;
        }

      string corpo = CharArrayToString(result, 0, WHOLE_ARRAY, CP_UTF8);
      int tamanho = ArraySize(result);

      bool ok = (StringFind(corpo, "\"available\":true") >= 0);
      string motivo = "";
      int rp = StringFind(corpo, "\"reason\":\"");
      if(rp >= 0)
        {
         int ini = rp + 10;
         int fim = StringFind(corpo, "\"", ini);
         if(fim > ini)
            motivo = StringSubstr(corpo, ini, MathMin(fim - ini, 70));
        }

      if(ok)
         disp++;
      else
         falhas++;

      Print("[FROTA] ", simbolo, " | HTTP ", status, " | ", tamanho, "B | disponivel=",
            (ok ? "true" : "false"), " | ", motivo);
     }

   Print("[FROTA] FIM | disponiveis=", disp, " de 15 | falhas=", falhas);
  }
//+------------------------------------------------------------------+
