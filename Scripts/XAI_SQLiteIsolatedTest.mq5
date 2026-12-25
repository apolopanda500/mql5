//+------------------------------------------------------------------+
//| XAI_SQLiteIsolatedTest.mq5                                       |
//| P1.3825-A - SONDA ISOLADA do SQLite NATIVO do MQL5.              |
//|                                                                  |
//| NAO negocia, NAO usa posicoes, NAO toca no .db do forward.       |
//| Cria e apaga um ficheiro PROPRIO (nome diferente do XAU_AI_PRO.db)|
//| dentro de MQL5\Files e mede, com codigos de erro em vez de       |
//| suposicoes:                                                      |
//|   1. DatabaseOpen com nome RELATIVO (sandbox MQL5\Files)         |
//|   2. DatabaseOpen com caminho ABSOLUTO (esperado falhar)          |
//|   3. Duas instancias abertas no MESMO ficheiro em simultaneo     |
//|   4. INSERT das duas instancias com os dois handles abertos      |
//|   5. Escrita com a outra instancia a segurar um lock de escrita  |
//|      (o cenario real BTCUSD + ETHUSD no mesmo .db)               |
//|   6. Se PRAGMA busy_timeout e' aceite e quanto tempo espera      |
//|                                                                  |
//| Cada linha impressa tem o prefixo [SQLTEST] para ser lida no      |
//| journal sem ruido.                                               |
//+------------------------------------------------------------------+
#property copyright "XAU_AI_PRO - equipe ALFA-DELTA"
#property link      ""
#property version   "1.00"
#property script_show_inputs
#property strict

input string InpDbName = "XAI_SQLITE_ISOLADO.db"; // nome relativo a MQL5\Files
input bool   InpApagarNoFim = true;               // apagar o ficheiro de teste no fim

#define TAG "[SQLTEST]"

//--- contadores de veredicto
int g_ok   = 0;
int g_fail = 0;

//+------------------------------------------------------------------+
//| Regista um veredicto e devolve o proprio ok                      |
//+------------------------------------------------------------------+
bool Verdict(const string nome, const bool ok, const string detalhe)
{
   if(ok)
      g_ok++;
   else
      g_fail++;

   Print(TAG, " ", (ok ? "PASS" : "FAIL"), " | ", nome, " | ", detalhe);
   return(ok);
}

//+------------------------------------------------------------------+
//| Conta as linhas da tabela t por um handle                        |
//+------------------------------------------------------------------+
long CountRows(const int h, const string etiqueta)
{
   long n = -1;
   ResetLastError();
   int req = DatabasePrepare(h, "SELECT COUNT(*) FROM t");
   if(req == INVALID_HANDLE)
   {
      Print(TAG, " CONTAGEM indisponivel | ", etiqueta, " | erro=", GetLastError());
      return(-1);
   }
   if(DatabaseRead(req))
      { int v = -1; if(DatabaseColumnInteger(req, 0, v)) n = v; }
   else
      Print(TAG, " CONTAGEM sem linha | ", etiqueta, " | erro=", GetLastError());

   DatabaseFinalize(req);
   return(n);
}

//+------------------------------------------------------------------+
//| Le a ultima linha por id e devolve-a em texto                    |
//+------------------------------------------------------------------+
string LastRow(const int h, const string etiqueta)
{
   string out = "(sem leitura)";
   ResetLastError();
   int req = DatabasePrepare(h, "SELECT sym, px FROM t ORDER BY id DESC LIMIT 1");
   if(req == INVALID_HANDLE)
   {
      Print(TAG, " LEITURA indisponivel | ", etiqueta, " | erro=", GetLastError());
      return(out);
   }
   if(DatabaseRead(req))
   {
      string sym = "";
      DatabaseColumnText(req, 0, sym);
      double px = 0.0; DatabaseColumnDouble(req, 1, px);
      out = sym + " @ " + DoubleToString(px, 2);
   }
   else
      Print(TAG, " LEITURA sem linha | ", etiqueta, " | erro=", GetLastError());

   DatabaseFinalize(req);
   return(out);
}

//+------------------------------------------------------------------+
//| OnStart - toda a sonda corre aqui e nada fica pendurado           |
//+------------------------------------------------------------------+
void OnStart()
{
   Print(TAG, " ===== INICIO | terminal build=", (string)TerminalInfoInteger(TERMINAL_BUILD),
         " | ficheiro=", InpDbName, " =====");

   //--- 0. limpeza de resto de execucao anterior
   if(FileIsExist(InpDbName, false))
   {
      ResetLastError();
      bool apagado = FileDelete(InpDbName, false);
      Print(TAG, " limpeza | resto anterior=SIM | apagado=", (apagado ? "SIM" : "NAO"),
            " | erro=", GetLastError());
   }
   else
      Print(TAG, " limpeza | resto anterior=NAO");

   //------------------------------------------------------------------
   // 1. DatabaseOpen com nome RELATIVO
   //------------------------------------------------------------------
   ResetLastError();
   int hA = DatabaseOpen(InpDbName, DATABASE_OPEN_READWRITE | DATABASE_OPEN_CREATE);
   int errA = GetLastError();
   Verdict("1. abrir A (nome relativo, READWRITE|CREATE)",
           (hA != INVALID_HANDLE),
           "handle=" + (string)hA + " | erro=" + (string)errA);

   if(hA == INVALID_HANDLE)
   {
      Print(TAG, " ABORTA | sem handle A nao ha sonda possivel");
      Print(TAG, " ===== RESUMO | ok=", g_ok, " | fail=", g_fail, " =====");
      return;
   }

   //------------------------------------------------------------------
   // 2. Tabela minima com uma coluna de TEMPO (o campo do P1.3825)
   //------------------------------------------------------------------
   ResetLastError();
   bool criou = DatabaseExecute(hA,
      "CREATE TABLE IF NOT EXISTS t (id INTEGER PRIMARY KEY AUTOINCREMENT, "
      "ts INTEGER, sym TEXT, px REAL)");
   Verdict("2. CREATE TABLE (coluna ts INTEGER para o tempo do negocio)",
           criou, "erro=" + (string)GetLastError());

   //------------------------------------------------------------------
   // 3. Caminho ABSOLUTO - a crenca a testar e' "falha com 5002"
   //------------------------------------------------------------------
   string absoluto = TerminalInfoString(TERMINAL_DATA_PATH) + "\\MQL5\\Files\\XAI_SQLITE_ABSOLUTO.db";
   ResetLastError();
   int hAbs = DatabaseOpen(absoluto, DATABASE_OPEN_READWRITE | DATABASE_OPEN_CREATE);
   int errAbs = GetLastError();
   Print(TAG, " 3. abrir com caminho ABSOLUTO | handle=", (string)hAbs,
         " | erro=", errAbs, " | caminho=", absoluto);
   Verdict("3. caminho absoluto RECUSADO (confirma que o nome tem de ser relativo a MQL5\\Files)",
           (hAbs == INVALID_HANDLE),
           "handle=" + (string)hAbs + " | erro=" + (string)errAbs);
   if(hAbs != INVALID_HANDLE)
      DatabaseClose(hAbs);

   //------------------------------------------------------------------
   // 4. Segunda instancia no MESMO ficheiro (o caso BTCUSD + ETHUSD)
   //------------------------------------------------------------------
   ResetLastError();
   int hB = DatabaseOpen(InpDbName, DATABASE_OPEN_READWRITE | DATABASE_OPEN_CREATE);
   int errB = GetLastError();
   Verdict("4. abrir B no MESMO ficheiro com A ja aberto (2 instancias)",
           (hB != INVALID_HANDLE),
           "handle=" + (string)hB + " | erro=" + (string)errB);

   if(hB == INVALID_HANDLE)
   {
      Print(TAG, " AVISO | a segunda instancia NAO consegue abrir - o cenario de contencao nem chega a existir");
      DatabaseClose(hA);
      if(InpApagarNoFim && FileIsExist(InpDbName, false))
         FileDelete(InpDbName, false);
      Print(TAG, " ===== RESUMO | ok=", g_ok, " | fail=", g_fail, " =====");
      return;
   }

   //------------------------------------------------------------------
   // 5. INSERT das duas instancias, as duas abertas
   //------------------------------------------------------------------
   ResetLastError();
   bool insA = DatabaseExecute(hA,
      "INSERT INTO t (ts, sym, px) VALUES (" + (string)(long)TimeCurrent() + ", 'A', 1.50)");
   Verdict("5a. INSERT por A", insA, "erro=" + (string)GetLastError());

   ResetLastError();
   bool insB = DatabaseExecute(hB,
      "INSERT INTO t (ts, sym, px) VALUES (" + (string)(long)TimeCurrent() + ", 'B', 2.50)");
   Verdict("5b. INSERT por B com A aberto (escritas alternadas)",
           insB, "erro=" + (string)GetLastError());

   long cntA = CountRows(hA, "A");
   long cntB = CountRows(hB, "B");
   Print(TAG, " 5c. contagem | por A=", (string)cntA, " | por B=", (string)cntB);
   Verdict("5c. as duas instancias veem o mesmo ficheiro",
           (cntA == cntB && cntA >= 2),
           "A=" + (string)cntA + " | B=" + (string)cntB);

   //------------------------------------------------------------------
   // 6. CONTENCAO: A segura um lock de escrita, B tenta escrever
   //------------------------------------------------------------------
   ResetLastError();
   bool beginOk = DatabaseExecute(hA, "BEGIN IMMEDIATE");
   Print(TAG, " 6. A tomou lock de escrita | BEGIN IMMEDIATE ok=", (beginOk ? "SIM" : "NAO"),
         " | erro=", GetLastError());
   DatabaseExecute(hA, "INSERT INTO t (ts, sym, px) VALUES (" +
                   (string)(long)TimeCurrent() + ", 'LOCK', 9.99)");

   ulong t0 = GetTickCount();
   ResetLastError();
   bool insBLock = DatabaseExecute(hB,
      "INSERT INTO t (ts, sym, px) VALUES (" + (string)(long)TimeCurrent() + ", 'B_BUSY', 3.50)");
   int errBLock = GetLastError();
   ulong msBLock = GetTickCount() - t0;

   Print(TAG, " 6a. B tentou escrever com A a segurar lock | ok=", (insBLock ? "SIM" : "NAO"),
         " | erro=", errBLock, " | espera_ms=", (string)msBLock);

   DatabaseExecute(hA, "ROLLBACK");

   //--- 6b. escrever depois de o lock ser libertado
   ResetLastError();
   bool insBDepois = DatabaseExecute(hB,
      "INSERT INTO t (ts, sym, px) VALUES (" + (string)(long)TimeCurrent() + ", 'B_LIVRE', 4.50)");
   Verdict("6b. B escreve depois de A libertar o lock",
           insBDepois, "erro=" + (string)GetLastError());

   Print(TAG, " 6c. MEDICAO da contencao | espera_ms=", (string)msBLock,
         " | veredicto=", (msBLock < 50 ? "SEM ESPERA (falha instantanea, sem busy timeout)"
                                        : "HOUVE ESPERA (algo ja tem timeout)"));

   //------------------------------------------------------------------
   // 7. PRAGMA busy_timeout - e' aceite? espera mesmo?
   //------------------------------------------------------------------
   ResetLastError();
   bool pragmaOk = DatabaseExecute(hB, "PRAGMA busy_timeout=1500");
   Verdict("7a. PRAGMA busy_timeout=1500 aceite", pragmaOk,
           "erro=" + (string)GetLastError());

   DatabaseExecute(hA, "BEGIN IMMEDIATE");
   t0 = GetTickCount();
   ResetLastError();
   bool insBPragma = DatabaseExecute(hB,
      "INSERT INTO t (ts, sym, px) VALUES (" + (string)(long)TimeCurrent() + ", 'B_PRAGMA', 5.50)");
   int errBPragma = GetLastError();
   ulong msPragma = GetTickCount() - t0;
   DatabaseExecute(hA, "ROLLBACK");

   Print(TAG, " 7b. B escreve com lock de A e busy_timeout=1500 | ok=", (insBPragma ? "SIM" : "NAO"),
         " | erro=", errBPragma, " | espera_ms=", (string)msPragma);
   Verdict("7b. o PRAGMA muda o tempo de espera (prova de que o timeout e' configuravel)",
           (msPragma > msBLock),
           "sem_pragma_ms=" + (string)msBLock + " | com_pragma_ms=" + (string)msPragma);

   //------------------------------------------------------------------
   // 8. Leitura final coerente pelas duas instancias
   //------------------------------------------------------------------
   long cntFinalA = CountRows(hA, "A");
   long cntFinalB = CountRows(hB, "B");
   string lastA = LastRow(hA, "A");
   string lastB = LastRow(hB, "B");
   Print(TAG, " 8. final | linhas por A=", (string)cntFinalA, " | por B=", (string)cntFinalB);
   Print(TAG, " 8. ultima linha | por A=", lastA, " | por B=", lastB);
   Verdict("8. leitura final identica pelas duas instancias",
           (cntFinalA == cntFinalB && lastA == lastB),
           "A=" + (string)cntFinalA + "/" + lastA + " | B=" + (string)cntFinalB + "/" + lastB);

   //------------------------------------------------------------------
   // 9. Fecho e limpeza
   //------------------------------------------------------------------
   ResetLastError();
   DatabaseClose(hA);
   int errCloseA = GetLastError();
   DatabaseClose(hB);
   int errCloseB = GetLastError();
   Verdict("9. os dois handles fecham",
           (errCloseA == 0 && errCloseB == 0),
           "A_erro=" + (string)errCloseA + " | B_erro=" + (string)errCloseB);

   if(InpApagarNoFim)
   {
      ResetLastError();
      bool apagado = FileDelete(InpDbName, false);
      Print(TAG, " limpeza final | apagado=", (apagado ? "SIM" : "NAO"),
            " | erro=", GetLastError());
   }

   Print(TAG, " ===== RESUMO | ok=", g_ok, " | fail=", g_fail,
         " | veredicto=", (g_fail == 0 ? "TODAS AS PROVAS PASSARAM" : "HA PROVAS QUE FALHARAM"), " =====");
}
//+------------------------------------------------------------------+
