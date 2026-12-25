//+------------------------------------------------------------------+
//| XAI_PermProbe.mq5                                   DELTA 10/11 |
//| Sonda de LEITURA da permissao de negociacao do grafico.           |
//|                                                                  |
//| Porque existe: MQL_TRADE_ALLOWED e' estado de SESSAO por grafico. |
//| Nao vive no .chr nem no .tpl, cai a cada arranque do EA, e o      |
//| [PERM] do EA so' sai ~1x/hora por grafico - logo o journal nao    |
//| permite ler o estado dos 15. Este script le o bit no grafico onde |
//| e' executado e escreve uma linha num CSV do proprio simbolo.      |
//|                                                                  |
//| v1.01 (10/11/2026, P1.3588): o CSV partilhado perdia linhas       |
//| quando os 15 graficos corriam a sonda no mesmo segundo (medido as |
//| 10:50:27: 15 linhas no journal, 7 no ficheiro, sem erro). Passa a |
//| escrever um ficheiro por simbolo, e uma falha de escrita passa a  |
//| ser publicada em vez de silenciosa.                               |
//|                                                                  |
//| Nao abre ordens, nao altera nada, nao chama a API.                |
//+------------------------------------------------------------------+
#property strict
#property version   "1.01"
#property description "Sonda de leitura: MQL_TRADE_ALLOWED por grafico"
#property script_show_inputs

input string CsvFolder = "Data";             // pasta de saida (MQL5\Files)
input string CsvPrefix = "permission_probe"; // prefixo; o nome leva _SIMBOLO

void OnStart()
{
   const int mql      = (int)MQLInfoInteger(MQL_TRADE_ALLOWED);
   const int terminal = (int)TerminalInfoInteger(TERMINAL_TRADE_ALLOWED);
   const int account  = (int)AccountInfoInteger(ACCOUNT_TRADE_ALLOWED);
   const int expert   = (int)AccountInfoInteger(ACCOUNT_TRADE_EXPERT);
   const int connected= (int)TerminalInfoInteger(TERMINAL_CONNECTED);

   // codigo do portao, mesma escala de Core/TradeGate.mqh
   int code = 0;                                   // TG_OK
   if(!connected)      code = 5;                   // TG_DISCONNECTED
   else if(!terminal)  code = 1;                   // TG_TERMINAL_OFF
   else if(!account)   code = 2;                   // TG_ACCOUNT_OFF
   else if(!mql)       code = 3;                   // TG_MQL_OFF (o EA sem bit)
   else if(!expert)    code = 4;                   // TG_EXPERT_OFF / broker

   // a linha de journal e' a fonte autoritativa: sai sempre, antes do ficheiro
   PrintFormat("[PERMPROBE] %s | MQL_TRADE_ALLOWED=%d TERMINAL=%d ACCOUNT=%d EXPERT=%d CONNECTED=%d | codigo=%d",
               _Symbol, mql, terminal, account, expert, connected, code);

   const string line = StringFormat("%s;%s;%s;%s;%d;%d;%d;%d;%d;%d;%I64d",
                                    TimeToString(TimeCurrent(), TIME_DATE|TIME_SECONDS),
                                    TimeToString(TimeLocal(),   TIME_DATE|TIME_SECONDS),
                                    _Symbol,
                                    EnumToString(_Period),
                                    mql, terminal, account, expert, connected, code,
                                    AccountInfoInteger(ACCOUNT_LOGIN));

   // um ficheiro por simbolo: 15 scripts em paralelo nunca disputam o mesmo handle
   const string path = CsvFolder + "\\" + CsvPrefix + "_" + _Symbol + ".csv";

   int h = FileOpen(path, FILE_READ|FILE_WRITE|FILE_TXT|FILE_ANSI|FILE_SHARE_READ|FILE_SHARE_WRITE);
   if(h == INVALID_HANDLE)
   {
      PrintFormat("[PERMPROBE] FALHA ao abrir %s | erro=%d | leitura valida no journal", path, GetLastError());
      return;
   }
   FileSeek(h, 0, SEEK_END);
   if(FileTell(h) == 0)
      FileWriteString(h, "server_time;local_time;symbol;period;mql;terminal;account;expert;connected;code;login\r\n");
   const bool wrote = (FileWriteString(h, line + "\r\n") > 0);
   FileFlush(h);
   FileClose(h);

   if(!wrote)
      PrintFormat("[PERMPROBE] FALHA ao escrever %s | erro=%d | leitura valida no journal", path, GetLastError());
}
//+------------------------------------------------------------------+
