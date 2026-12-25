//+------------------------------------------------------------------+
//|                                            XAI_RefreshGuard.mq5 |
//|  Guarda de frescor das predicoes: Data\prediction_<SIMBOLO>.json |
//|  e Temp\xai_refresca_predicoes.log.                              |
//|                                                                  |
//|  Por que existe (MEDIDO 02/12/2026): entre 05:50:13 e 13:09:11 o |
//|  servico XAI_RefreshPredictions ficou parado 7h18m58s sem que    |
//|  ninguem fosse avisado. OnStart esta correto — o estado          |
//|  "disabled" gravado no encerramento e reaplicado DEPOIS de o     |
//|  servico subir, e nao sobra linha no journal. Faltava supervisao.|
//|  Este script e a supervisao: mede idade, e nao confia em estado. |
//|                                                                  |
//|  ATENCAO: no MT5 so existe UM programa por grafico. Anexar este  |
//|  script num grafico da frota SUBSTITUI o XAU_AI_PRO que corre la.|
//|  Use um grafico vazio e dedicado ao guarda.                      |
//|                                                                  |
//|  Nao envia ordem, nao move dinheiro, nao escreve ficheiro algum  |
//|  do projeto: so le mtime e dispara Alert/notificacao.            |
//+------------------------------------------------------------------+
#property copyright "XAU_AI_PRO"
#property version   "1.00"
#property script_show_inputs

// 180 s e o InpIntervalSec do servico; 600 s = dois ciclos perdidos + folga.
// Nao baixar de 400 s: o proprio ciclo leva ~2,4 s e o ficheiro e escrito
// em tmp+move, pelo que uma leitura a meio nao deve virar alarme.
input int  InpLimiteSeg    = 600;   // Idade maxima aceitavel (segundos)
input int  InpMinFicheiros = 12;    // Minimo de prediction_*.json frescos
input int  InpLoopSeg      = 0;     // 0 = verifica uma vez; >0 = a cada N segundos
input bool InpNotificar    = true;  // Alem do Alert, envia notificacao push

#define PASTA_DADOS  "Data\\"
#define PREFIXO_PRED "prediction_"
#define CAMINHO_LOG  "Temp\\xai_refresca_predicoes.log"

//+------------------------------------------------------------------+
//| Idade de um ficheiro do sandbox, em segundos.                     |
//| Devolve false quando o ficheiro nao existe ou nao tem mtime.      |
//+------------------------------------------------------------------+
bool IdadeFicheiro(const string nome, long &idade)
{
   const long mtime = FileGetInteger(nome, FILE_MODIFY_DATE);
   if(mtime <= 0)
      return false;
   idade = (long)TimeLocal() - mtime;
   if(idade < 0)
      idade = 0;
   return true;
}

//+------------------------------------------------------------------+
//| Ultima linha de marcador ("===") do log do servico.               |
//| Diz se o refresco terminou por stop limpo ou se apenas parou.      |
//+------------------------------------------------------------------+
string UltimoMarcador(const string nome)
{
   string ultimo = "";
   const int h = FileOpen(nome, FILE_READ | FILE_TXT | FILE_ANSI | FILE_SHARE_READ);
   if(h == INVALID_HANDLE)
      return "";
   const ulong tamanho = FileSize(h);
   if(tamanho > 800)
      FileSeek(h, (long)(tamanho - 800), SEEK_SET);
   while(!FileIsEnding(h))
   {
      const string linha = FileReadString(h);
      if(StringFind(linha, "===") >= 0)
         ultimo = linha;
   }
   FileClose(h);
   return ultimo;
}

//+------------------------------------------------------------------+
//| Uma medicao completa. Devolve true quando tudo esta fresco.        |
//+------------------------------------------------------------------+
bool Verificar(void)
{
   const long agora = TimeLocal();
   int    frescos = 0;
   int    total   = 0;
   long   pior    = -1;
   string pior_nome = "";
   long   mais_novo = 0;

   string nome = "";
   const long h = FileFindFirst(PASTA_DADOS + PREFIXO_PRED + "*.json", nome);
   if(h == INVALID_HANDLE)
   {
      Print("GUARDA: nenhum ", PREFIXO_PRED, "*.json em ", PASTA_DADOS,
            " (erro ", GetLastError(), ") — isso ja e alarme.");
   }
   else
   {
      do
      {
         // FileFindFirst devolve o nome SEM a pasta. Sem recompor o caminho,
         // FileGetInteger falha e a contagem fica cegamente em zero — foi o
         // que aconteceu na 1a versao (MEDIDO 02/12/2026 13:28: 0 de 12).
         long idade = 0;
         if(!IdadeFicheiro(PASTA_DADOS + nome, idade))
            continue;
         total++;
         if(idade > mais_novo)
            mais_novo = idade;
         if(idade <= InpLimiteSeg)
            frescos++;
         else if(idade > pior)
         {
            pior = idade;
            pior_nome = nome;
         }
      }
      while(FileFindNext(h, nome));
      FileFindClose(h);
   }

   long idade_log = -1;
   const bool tem_log = IdadeFicheiro(CAMINHO_LOG, idade_log);
   const string marcador = tem_log ? UltimoMarcador(CAMINHO_LOG) : "";

   Print("GUARDA | agora=", TimeToString((datetime)agora, TIME_DATE | TIME_SECONDS),
         " | limite=", InpLimiteSeg, " s | ficheiros=", total,
         " frescos=", frescos, " | mais antigo=", (pior_fs(pior)),
         (pior_nome == "" ? "" : " (" + pior_nome + ")"),
         " | log=", (tem_log ? (IntegerToString(idade_log) + " s") : string("AUSENTE")));

   if(tem_log && marcador != "")
      Print("GUARDA | ultimo marcador do servico: ", marcador);

   // Dois motivos independentes de alarme: ficheiros velhos/ausentes e log
   // velho/ausente. O buraco de 7h19m aparecia nos dois ao mesmo tempo.
   const bool ficheiros_ok = (frescos >= InpMinFicheiros);
   const bool log_ok       = (tem_log && idade_log <= InpLimiteSeg);

   if(ficheiros_ok && log_ok)
   {
      Print("GUARDA | FRESCO — servico de refresco vivo.");
      return true;
   }

   string motivo = "";
   if(!ficheiros_ok)
      motivo += StringFormat("predicoes frescas %d/%d (minimo %d); ",
                             frescos, total, InpMinFicheiros);
   if(!log_ok)
      motivo += (tem_log
                 ? StringFormat("log sem escrita ha %d s (limite %d); ", idade_log, InpLimiteSeg)
                 : string("log AUSENTE; "));
   if(marcador != "" && StringFind(marcador, "parado") >= 0)
      motivo += "o proprio servico registou 'parado' — ver servicos do terminal; ";

   const string texto = "XAI REFRESCO PARADO: " + motivo +
                        "ver MQL5\\Files\\Temp\\xai_refresca_predicoes.log";
   Print("GUARDA | ALARME — ", texto);
   Alert(texto);
   if(InpNotificar)
      SendNotification(texto);
   return false;
}

//+------------------------------------------------------------------+
//| Formata segundos em texto curto; -1 vira "n/a".                   |
//+------------------------------------------------------------------+
string pior_fs(const long segundos)
{
   if(segundos < 0)
      return "n/a";
   if(segundos < 120)
      return IntegerToString((int)segundos) + " s";
   return IntegerToString((int)(segundos / 60)) + " min";
}

//+------------------------------------------------------------------+
void OnStart(void)
{
   PrintFormat("GUARDA inicio | limite=%d s | minimo=%d ficheiros | loop=%d s",
               InpLimiteSeg, InpMinFicheiros, InpLoopSeg);

   if(InpLoopSeg <= 0)
   {
      Verificar();
      return;
   }

   int alarmes = 0;
   while(!IsStopped())
   {
      if(!Verificar())
         alarmes++;
      Sleep(InpLoopSeg * 1000);
   }
   Print("GUARDA fim | alarmes nesta sessao=", alarmes);
}
//+------------------------------------------------------------------+
