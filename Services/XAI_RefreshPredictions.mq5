//+------------------------------------------------------------------+
//|                                   XAI_RefreshPredictions.mq5     |
//|          Servico de refresco das previsoes do XAU_AI_PRO         |
//+------------------------------------------------------------------+
// v1.0 (11/11/2026) - substituto MQL5 do processo Python
// xai_refresca_predicoes_loop.py. Corre DENTRO do terminal, na pasta
// MQL5\Services, e sobrevive ao reinicio do terminal e do computador sem
// Tarefa Agendada, sem Python e sem sessao de utilizador aberta.
//
// O QUE FAZ, a cada ciclo (InpIntervalSec, 180 s por omissao):
//   1. le XAU_GATEWAY_PORT e XAU_GATEWAY_TOKEN de MQL5\Files\XAU_AI_PRO\.env;
//   2. pede GET /api/ai/predict?symbol=<S>&timeframe=<TF> ao gateway;
//   3. grava o corpo HTTP 200 em MQL5\Files\Data\prediction_<S>.json, e SO
//      quando o corpo muda, por substituicao quase-atomica (tmp + move), para
//      o EA nunca ler um ficheiro a meio da escrita;
//   4. publica "ciclo | escritos=N iguais=M falhas=F" no log e no journal.
//
// PORQUE ELE EXISTE: com RequireAIJSON=true o EA exige
// Data\prediction_<SIMBOLO>.json para sair do SAFE_MODE. Ele le o gateway
// PRIMEIRO e o arquivo depois; sem refresco os ficheiros envelhecem e o EA
// passa a decidir sobre dados vencidos. Com o processo Python morto (parou a
// 03/11/2026), nada os renovava.
//
// O QUE ELE NAO FAZ: nao negocia, nao abre, fecha ou altera posicao, nao muda
// risco, lote, alvo, stop, spread nem qualquer parametro do EA. Escreve
// apenas os .json de previsao dentro da sandbox MQL5\Files.
//
// O VALOR DO TOKEN NUNCA E PUBLICADO: o codigo diz apenas se ele existe e
// quantos caracteres tem, nunca o conteudo.

#property service
#property copyright "XAU_AI_PRO"
#property version   "1.00"
#property description "Refresco periodico de Data\\prediction_<SIMBOLO>.json a partir do gateway de IA."
#property description "Substituto MQL5 do processo Python; corre como servico do terminal."
#property description "Nao negocia: escreve apenas os ficheiros de previsao."

//--- resultado de cada simbolo num ciclo
#define REF_ESCRITO 0
#define REF_IGUAL   1
#define REF_FALHA   2

//--- origem
input group "Origem (gateway de IA)"
input string InpGatewayHost         = "127.0.0.1";                  // Host do gateway
input string InpGatewayPath         = "/api/ai/predict";            // Rota de previsao (GET)
input int    InpGatewayPortFallback = 9027;                         // Porta usada se o .env nao a tiver
input string InpEnvFile             = "XAU_AI_PRO\\.env";           // Fonte de XAU_GATEWAY_PORT e XAU_GATEWAY_TOKEN
input int    InpTimeoutMs           = 20000;                        // Timeout por pedido (ms)

//--- universo e cadencia
// Por omissao a lista e lida dos graficos ABERTOS (ChartFirst/ChartNext) e nao
// do input InpSymbols: um prediction_<simbolo>.json so serve para um simbolo
// que esteja a ser operado. MEDIDO em 11/11/2026 com 1 grafico aberto (XAUUSD):
// o ciclo escrevia 15/15 ficheiros dos quais 14 nao tinham consumidor.
// InpOnlyActiveCharts=false repoe o antigo (lista InpSymbols), necessario para
// o scanner operar um simbolo sem grafico aberto. O USDRUB fica fora.
input group "Universo e cadencia"
input string InpSymbols     = "XAUUSD,EURUSD,USDCLP,USDCOP,USDCZK,USDSGD,GBPUSD,USDJPY,AUDUSD,USDCAD,NZDUSD,USDCHF,USDBRL,USDSEK,USDCNH"; // Lista fixa: usada apenas quando InpOnlyActiveCharts=false ou sem graficos
input bool   InpOnlyActiveCharts = true;                             // 1 = so os simbolos dos graficos ABERTOS; 0 = usa a lista InpSymbols
input string InpTimeframe   = "M15";                                // Timeframe pedida ao gateway (23/11/2026: era H1; operacao em M15)
input int    InpIntervalSec = 180;                                  // Intervalo entre ciclos (s)

//--- destino
input group "Destino"
input string InpDataFolder        = "Data";                         // Pasta dos prediction_*.json
input bool   InpWriteOnlyOnChange = true;                           // So reescreve quando o corpo muda
input bool   InpAtomicReplace     = true;                           // Grava em .tmp e move por cima

//--- log, instancia e diagnostico
input group "Log, instancia e diagnostico"
input string InpLogFile      = "Temp\\xai_refresca_predicoes.log";  // Log do refresco (mesmo nome do refresco Python)
input string InpLockFile     = "Temp\\xai_refresca_predicoes_svc.lock"; // Batida de instancia unica
input int    InpLockStaleSec = 600;                                 // Idade a partir da qual o lock e considerado morto (s)
input int    InpLogMaxBytes  = 5242880;                             // Rotacao do log (0 = nunca)
input bool   InpVerbose      = false;                               // Publica uma linha por simbolo escrito

//+------------------------------------------------------------------+
//| Estado do ciclo corrente                                         |
//+------------------------------------------------------------------+
string g_porta    = "";
string g_origem   = "?";      // GRAFICOS = simbolos dos graficos abertos; INPSYMBOLS = lista fixa
int    g_graficos = 0;        // graficos abertos vistos no ultimo ciclo
string g_token = "";

//+------------------------------------------------------------------+
//| Data e hora local para o log                                     |
//+------------------------------------------------------------------+
string AgoraTexto()
{
   return(TimeToString(TimeLocal(), TIME_DATE | TIME_SECONDS));
}

//+------------------------------------------------------------------+
//| Escreve uma linha no log do refresco e no journal                |
//+------------------------------------------------------------------+
void Log(const string texto)
{
   Print("[REFRESC] ", texto);

   int h = FileOpen(InpLogFile,
                    FILE_READ | FILE_WRITE | FILE_TXT | FILE_ANSI | FILE_SHARE_READ | FILE_SHARE_WRITE);
   if(h == INVALID_HANDLE)
      return;

   // Rotacao de uma geracao: o log do refresco e barato mas nao e infinito.
   if(InpLogMaxBytes > 0 && FileSize(h) >= (ulong)InpLogMaxBytes)
     {
      FileClose(h);
      FileMove(InpLogFile, 0, InpLogFile + ".1", FILE_REWRITE);
      h = FileOpen(InpLogFile,
                   FILE_READ | FILE_WRITE | FILE_TXT | FILE_ANSI | FILE_SHARE_READ | FILE_SHARE_WRITE);
      if(h == INVALID_HANDLE)
         return;
     }

   FileSeek(h, 0, SEEK_END);
   FileWrite(h, AgoraTexto() + " | [SVC] " + texto);
   FileClose(h);
}

//+------------------------------------------------------------------+
//| Valor de uma chave do .env (nome exacto, antes do '=')           |
//+------------------------------------------------------------------+
string EnvValor(const string chave)
{
   int h = FileOpen(InpEnvFile,
                    FILE_READ | FILE_TXT | FILE_ANSI | FILE_SHARE_READ | FILE_SHARE_WRITE);
   if(h == INVALID_HANDLE)
      return("");

   string achado = "";
   int    tamChave = StringLen(chave);

   while(!FileIsEnding(h))
     {
      string linha = FileReadString(h);
      StringTrimLeft(linha);
      StringTrimRight(linha);
      if(StringLen(linha) == 0)
         continue;
      if(StringGetCharacter(linha, 0) == '#')
         continue;

      int eq = StringFind(linha, "=");
      // o nome da chave tem de ocupar exactamente o que esta antes do '=',
      // para que XAU_GATEWAY_PORT nao case com XAU_GATEWAY_PORT_ANTIGA
      if(eq != tamChave)
         continue;
      if(StringSubstr(linha, 0, tamChave) != chave)
         continue;

      achado = StringSubstr(linha, eq + 1);
      StringTrimLeft(achado);
      StringTrimRight(achado);
      StringReplace(achado, "\"", "");
      StringReplace(achado, "'", "");
      break;
     }

   FileClose(h);
   return(achado);
}

//+------------------------------------------------------------------+
//| Porta efectiva do gateway: .env primeiro, input como rede        |
//+------------------------------------------------------------------+
string PortaEfetiva()
{
   string v = EnvValor("XAU_GATEWAY_PORT");
   int    n = StringLen(v);

   bool soDigitos = (n > 0 && n <= 5);
   for(int i = 0; i < n && soDigitos; i++)
     {
      ushort c = StringGetCharacter(v, i);
      if(c < '0' || c > '9')
         soDigitos = false;
     }

   if(soDigitos)
      return(v);

   return(IntegerToString(InpGatewayPortFallback));
}

//+------------------------------------------------------------------+
//| URL da previsao para um simbolo                                  |
//+------------------------------------------------------------------+
string UrlDe(const string simbolo)
{
   return("http://" + InpGatewayHost + ":" + g_porta + InpGatewayPath +
          "?symbol=" + simbolo + "&timeframe=" + InpTimeframe);
}

//+------------------------------------------------------------------+
//| Traducao do erro do WebRequest para o operador                   |
//+------------------------------------------------------------------+
string MotivoErroWeb(const int err)
{
   if(err == 4014)
      return("NAO PERMITIDO (URL fora da lista, ou 'Allow WebRequest' desligado em Ferramentas > Opcoes > Expert Advisors)");
   if(err == 4060)
      return("URL nao adicionada a lista (dominio ausente)");
   if(err == 5200)
      return("URL invalida para o WebRequest");
   if(err == 5201)
      return("LIGACAO RECUSADA (ninguem a escutar nessa porta - gateway parado?)");
   if(err == 5202)
      return("TIMEOUT (o servidor nao respondeu no prazo; transitorio)");
   if(err == 5203)
      return("PEDIDO FALHOU (a ligacao caiu a meio)");
   if(err == 401)
      return("URL nao autorizada (-401)");
   if(err == 406)
      return("URL nao permitida (-406)");
   return("erro nao classificado");
}

//+------------------------------------------------------------------+
//| Lista de simbolos, sem vazios e sem repetidos                    |
//+------------------------------------------------------------------+
int ListaSimbolos(string &simbolos[])
{
   ArrayResize(simbolos, 0);

   string bruto[];
   //--- fonte da lista: graficos ABERTOS (omissao) ou a lista fixa InpSymbols
   if(InpOnlyActiveCharts)
     {
      int abertos = ListaSimbolosDosGraficos(simbolos);
      if(abertos > 0)
        {
         g_origem   = "GRAFICOS";
         g_graficos = abertos;
         return(abertos);
        }

      // sem graficos abertos: cair para a lista fixa em vez de ficar cego
      g_origem   = "INPSYMBOLS";
      g_graficos = 0;
     }
   else
     {
      g_origem   = "INPSYMBOLS";
      g_graficos = 0;
     }

   int total = StringSplit(InpSymbols, ',', bruto);

   for(int i = 0; i < total; i++)
     {
      string s = bruto[i];
      StringTrimLeft(s);
      StringTrimRight(s);
      if(s == "")
         continue;

      bool repetido = false;
      int  jaTem    = ArraySize(simbolos);
      for(int k = 0; k < jaTem && !repetido; k++)
         if(StringCompare(simbolos[k], s, false) == 0)
            repetido = true;

      if(repetido)
         continue;

      ArrayResize(simbolos, jaTem + 1);
      simbolos[jaTem] = s;
     }

   return(ArraySize(simbolos));
}

//+------------------------------------------------------------------+
//| Simbolos dos graficos ABERTOS, sem vazios e sem repetidos        |
//| Devolve o numero de simbolos distintos; 0 = nenhum grafico aberto|
//+------------------------------------------------------------------+
int ListaSimbolosDosGraficos(string &simbolos[])
{
   ArrayResize(simbolos, 0);

   long id = ChartFirst();
   while(id >= 0)
     {
      string s = ChartSymbol(id);
      StringTrimLeft(s);
      StringTrimRight(s);

      if(s != "")
        {
         bool repetido = false;
         int  jaTem    = ArraySize(simbolos);
         for(int k = 0; k < jaTem && !repetido; k++)
            if(StringCompare(simbolos[k], s, false) == 0)
               repetido = true;

         if(!repetido)
           {
            ArrayResize(simbolos, jaTem + 1);
            simbolos[jaTem] = s;
           }
        }

      id = ChartNext(id);
     }

   return(ArraySize(simbolos));
}

//+------------------------------------------------------------------+
//| Le um ficheiro inteiro em bytes. -1 = nao existe, 0 = vazio      |
//+------------------------------------------------------------------+
int LerFicheiro(const string nome, uchar &buf[])
{
   ArrayResize(buf, 0);

   int h = FileOpen(nome, FILE_READ | FILE_BIN | FILE_SHARE_READ | FILE_SHARE_WRITE);
   if(h == INVALID_HANDLE)
      return(-1);

   ulong tam = FileSize(h);
   if(tam == 0 || tam > 4194304)
     {
      FileClose(h);
      return(0);
     }

   ArrayResize(buf, (int)tam);
   int lidos = (int)FileReadArray(h, buf, 0, (int)tam);
   FileClose(h);

   return(lidos > 0 ? lidos : 0);
}

//+------------------------------------------------------------------+
//| Compara dois corpos ignorando espaco em branco no fim            |
//+------------------------------------------------------------------+
bool MesmoConteudo(const uchar &a[], const int na, const uchar &b[], const int nb)
{
   int fa = na;
   int fb = nb;

   while(fa > 0 && (a[fa - 1] == 10 || a[fa - 1] == 13 || a[fa - 1] == 32 || a[fa - 1] == 9))
      fa--;
   while(fb > 0 && (b[fb - 1] == 10 || b[fb - 1] == 13 || b[fb - 1] == 32 || b[fb - 1] == 9))
      fb--;

   if(fa != fb)
      return(false);

   for(int i = 0; i < fa; i++)
      if(a[i] != b[i])
         return(false);

   return(true);
}

//+------------------------------------------------------------------+
//| O corpo e um objecto JSON? (o gateway tambem devolve erros)      |
//+------------------------------------------------------------------+
bool CorpoJsonValido(const uchar &buf[], const int n)
{
   int i = 0;
   while(i < n && (buf[i] == 32 || buf[i] == 9 || buf[i] == 10 || buf[i] == 13 || buf[i] == 0))
      i++;

   if(i >= n || buf[i] != '{')
      return(false);
   if(n - i < 10)
      return(false);

   for(int k = n - 1; k > i; k--)
     {
      uchar c = buf[k];
      if(c == 32 || c == 9 || c == 10 || c == 13 || c == 0)
         continue;
      return(c == '}');
     }

   return(false);
}

//+------------------------------------------------------------------+
//| Grava bytes no destino: tmp + move, ou escrita directa           |
//+------------------------------------------------------------------+
bool EscreverFicheiro(const string nome, const uchar &buf[], const int n)
{
   if(InpAtomicReplace)
     {
      string tmp = nome + ".tmp";
      int h = FileOpen(tmp, FILE_WRITE | FILE_BIN | FILE_SHARE_READ | FILE_SHARE_WRITE);
      if(h != INVALID_HANDLE)
        {
         bool ok = (FileWriteArray(h, buf, 0, n) == (uint)n);
         FileClose(h);

         // o EA nunca ve um ficheiro truncado: o nome final so aparece com o
         // corpo completo, e o FileMove e um rename no mesmo volume
         if(ok && FileMove(tmp, 0, nome, FILE_REWRITE))
            return(true);
        }
      FileDelete(tmp, 0);
     }

   int h2 = FileOpen(nome, FILE_WRITE | FILE_BIN | FILE_SHARE_READ | FILE_SHARE_WRITE);
   if(h2 == INVALID_HANDLE)
      return(false);

   bool ok2 = (FileWriteArray(h2, buf, 0, n) == (uint)n);
   FileClose(h2);

   return(ok2);
}

//+------------------------------------------------------------------+
//| Instancia unica: o lock e uma batida, nao um pid                 |
//+------------------------------------------------------------------+
bool LockLivre()
{
   int h = FileOpen(InpLockFile, FILE_READ | FILE_TXT | FILE_ANSI | FILE_SHARE_READ | FILE_SHARE_WRITE);
   if(h == INVALID_HANDLE)
      return(true);

   string primeira = FileReadString(h);
   FileClose(h);

   StringTrimLeft(primeira);
   StringTrimRight(primeira);

   long batida = StringToInteger(primeira);
   if(batida <= 0)
      return(true);

   // TimeLocal e o relogio do computador: avanca mesmo sem ticks do broker
   long idade = (long)TimeLocal() - batida;
   if(idade < 0)
      return(true);          // relogio recuou: nao bloqueia para sempre

   return(idade >= InpLockStaleSec);
}

//+------------------------------------------------------------------+
//| Refresca a batida do lock                                        |
//+------------------------------------------------------------------+
void LockGravar()
{
   int h = FileOpen(InpLockFile, FILE_WRITE | FILE_TXT | FILE_ANSI | FILE_SHARE_READ | FILE_SHARE_WRITE);
   if(h == INVALID_HANDLE)
      return;

   FileWrite(h, IntegerToString((long)TimeLocal()));
   FileWrite(h, AgoraTexto() + " | servico XAI_RefreshPredictions");
   FileClose(h);
}

//+------------------------------------------------------------------+
//| Refresca um simbolo: pede, valida, compara e grava               |
//+------------------------------------------------------------------+
int ProcessarSimbolo(const string simbolo)
{
   string url = UrlDe(simbolo);

   string cabecalhos = "Content-Type: application/json\r\n";
   if(StringLen(g_token) > 0)
      cabecalhos += "Authorization: Bearer " + g_token + "\r\n";

   char   post[];
   char   resultado[];
   string cabecalhosResp = "";

   int status     = -1;
   int ultimoErro = 0;

   // v1.2.260 (02/12/2026) - P1.3685: 1001/1003 sao ligacoes perdidas, nao
   // respostas do gateway (o Render hiberna e o primeiro pedido cai). Uma
   // segunda tentativa 400 ms depois evita perder o ciclo inteiro por arranque
   // a frio.
   for(int tentativa = 1; tentativa <= 2; tentativa++)
     {
      ArrayFree(resultado);
      cabecalhosResp = "";
      ResetLastError();
      status = WebRequest("GET", url, cabecalhos, InpTimeoutMs, post, resultado, cabecalhosResp);

      if(status == -1)
         ultimoErro = GetLastError();

      // 1000..1099 = ligacao perdida a meio: repetir faz sentido. -1 (erro
      // local, ex. URL fora da lista) e http != 200 nao sao retentados.
      if(status == 200 || !(status >= 1000 && status <= 1099) || tentativa >= 2)
         break;

      Log("transporte " + IntegerToString(status) + " | " + simbolo + " | nova tentativa em 400 ms");
      Sleep(400);
     }

   if(status == -1)
     {
      int err = (ultimoErro != 0 ? ultimoErro : GetLastError());
      Log("falha | " + simbolo + " | erro=" + IntegerToString(err) + " | " + MotivoErroWeb(err));
      return(REF_FALHA);
     }

   if(status != 200)
     {
            // 1001/1003/1004 NAO sao codigos HTTP: o WebRequest devolve-os quando a
      // ligacao nao se estabeleceu ou caiu a meio. Chamar-lhes "http" foi o
      // engano que o P2.19 corrigiu no EA, e aqui seria o mesmo erro de leitura:
      // um 1003 nao e uma resposta do gateway, e uma ligacao perdida.
      string rotulo = "";
      if(status >= 1000 && status <= 1099)
         rotulo = "transporte " + IntegerToString(status) + " (ligacao nao concluida)";
      else
         rotulo = "http " + IntegerToString(status);

      Log(rotulo + " | " + simbolo + " | corpo=" + IntegerToString(ArraySize(resultado)) +
          "B | descartado (nao e previsao)");
      return(REF_FALHA);
     }

   int n = ArraySize(resultado);
   if(n <= 0)
     {
      Log("falha | " + simbolo + " | corpo vazio");
      return(REF_FALHA);
     }

   uchar corpo[];
   ArrayResize(corpo, n + 1);
   for(int i = 0; i < n; i++)
      corpo[i] = (uchar)resultado[i];
   corpo[n] = 10;                       // \n final, como o refresco Python

   if(!CorpoJsonValido(corpo, n))
     {
      Log("falha | " + simbolo + " | corpo nao e JSON (" + IntegerToString(n) + "B) | nada escrito");
      return(REF_FALHA);
     }

   string destino = InpDataFolder + "\\prediction_" + simbolo + ".json";

   if(InpWriteOnlyOnChange)
     {
      uchar anterior[];
      int   nAnt = LerFicheiro(destino, anterior);
      if(nAnt > 0 && MesmoConteudo(anterior, nAnt, corpo, n + 1))
         return(REF_IGUAL);
     }

   if(!EscreverFicheiro(destino, corpo, n + 1))
     {
      Log("falha | " + simbolo + " | escrita recusada | " + destino + " | erro=" +
          IntegerToString(GetLastError()));
      return(REF_FALHA);
     }

   if(InpVerbose)
      Log("escrito | " + simbolo + " | " + IntegerToString(n) + "B");

   return(REF_ESCRITO);
}

//+------------------------------------------------------------------+
//| Um ciclo completo sobre a lista de simbolos                      |
//+------------------------------------------------------------------+
void ExecutarCiclo()
{
   // porta e token sao relidos a cada ciclo: mudar o .env basta para o
   // servico apanhar a mudanca sem reiniciar nada
   g_porta = PortaEfetiva();
   g_token = EnvValor("XAU_GATEWAY_TOKEN");

   string simbolos[];
   int    total = ListaSimbolos(simbolos);

   ulong  inicio  = GetTickCount64();
   int    escritos = 0;
   int    iguais   = 0;
   int    falhas   = 0;

   for(int i = 0; i < total; i++)
     {
      if(IsStopped())
         break;

      int r = ProcessarSimbolo(simbolos[i]);
      if(r == REF_ESCRITO)
         escritos++;
      else if(r == REF_IGUAL)
         iguais++;
      else
         falhas++;
     }

   ulong ms = GetTickCount64() - inicio;

   Log("ciclo | escritos=" + IntegerToString(escritos) +
       " iguais=" + IntegerToString(iguais) +
       " falhas=" + IntegerToString(falhas) +
       " | simbolos=" + IntegerToString(total) +
       " | graficos=" + IntegerToString(g_graficos) +
       " | origem=" + g_origem +
       " | " + IntegerToString((int)ms) + " ms" +
       " | porta=" + g_porta +
       " | token=" + (StringLen(g_token) > 0 ? "presente (" + IntegerToString(StringLen(g_token)) + " caracteres)" : "AUSENTE no .env"));
}

//+------------------------------------------------------------------+
//| Arranque do servico                                              |
//+------------------------------------------------------------------+
void OnStart()
{
   string simbolos[];
   int    total = ListaSimbolos(simbolos);

   Log("=== refresco iniciado | simbolos=" + IntegerToString(total) + " | graficos=" + IntegerToString(g_graficos) + " | origem=" + g_origem +
       " | tf=" + InpTimeframe +
       " | intervalo=" + IntegerToString(InpIntervalSec) + "s" +
       " | .env=" + InpEnvFile +
       " | destino=" + InpDataFolder);

   if(total == 0)
     {
      Log("FATAL: nenhum simbolo para refrescar | graficos=" + IntegerToString(g_graficos) + " | origem=" + g_origem + " | sem graficos abertos e InpSymbols vazio");
      return;
     }

   g_porta = PortaEfetiva();
   if(StringLen(EnvValor("XAU_GATEWAY_TOKEN")) == 0)
      Log("ATENCAO: XAU_GATEWAY_TOKEN ausente em " + InpEnvFile + " - o gateway vai recusar com 401");

   // Instancia unica: dois escritores no mesmo .json nao corrompem (a escrita
   // e atomica), mas gastam gateway e baralham o log. Se outra instancia tem a
   // batida viva, espera-se que ela expire em vez de sair: assim o servico
   // nunca fica desligado por causa de um lock orfao de um encerramento.
   if(!LockLivre())
     {
      Log("outra instancia viva (" + InpLockFile + ") | a espera que a batida expire (max " +
          IntegerToString(InpLockStaleSec) + "s)");
      while(!IsStopped() && !LockLivre())
         Sleep(5000);
     }

   if(IsStopped())
      return;
   LockGravar();

   int intervalo = (InpIntervalSec >= 30 ? InpIntervalSec : 30);

   while(!IsStopped())
     {
      ExecutarCiclo();
      LockGravar();

      // dorme em fatias de 1 s para o servico sair depressa quando o
      // terminal o parar (reinicio, remocao, shutdown)
      for(int s = 0; s < intervalo && !IsStopped(); s++)
         Sleep(1000);
     }

   FileDelete(InpLockFile, 0);          // encerramento limpo: o proximo arranque e imediato
   Log("=== refresco parado");
}
//+------------------------------------------------------------------+
