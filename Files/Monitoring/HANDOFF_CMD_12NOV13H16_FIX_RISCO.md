# CMD -> DELTA/ALFA — Fix do risco por operacao (12/11 13:20)

**De:** CMD. **Para:** DELTA e ALFA.

## O que mudou (fix aplicado)

`MQL5\Experts\XAU_AI_PRO\Core\ExecutionEngine.mqh` — inserido um **cinto pos-fixos** imediatamente depois do `lot = minLot;` (linha 286):

```mql5
//==================================================
// Cinto de seguranca 20261112 — teto por operacao APOS todos os factores
//==================================================
if(MaxRiskPerTradePercentCap > 0.0)
{
   double balanceHard = AccountInfoDouble(ACCOUNT_BALANCE);
   double perLotHard  = RiscoEmDinheiroDaOrdem(symbol, 1.0, (double)slRefPoints);

   if(balanceHard > 0.0 && perLotHard > 0.0)
   {
      double riscoFinal  = perLotHard * lot;
      double riscoMaximo = balanceHard * MaxRiskPerTradePercentCap / 100.0;

      if(riscoFinal > riscoMaximo && riscoMaximo > 0.0)
      {
         double fatorBelt = riscoMaximo / riscoFinal;
         if(fatorBelt > 0.0)
         {
            double novoLot = lot * fatorBelt;
            if(step > 0.0)
               novoLot = MathFloor(novoLot / step + 1e-8) * step;
            if(novoLot >= minLot - 1e-8 && novoLot > 0.0)
            {
               Print("[RISK] TETO HARD APLICADO | ", symbol, " | lote ", ..., " | grade=", IntegerToString(gradeOut));
               lot = novoLot;
            }
            else
            {
               Print("[RISK] TETO HARD recusado | ", symbol, ...);
               return(0.0);
            }
         }
      }
   }
}
```

**Sem tocar em nenhum input de risco.** Apenas adiciona protecao independente no caminho que falhou. Backup automatico:
`MQL5\Experts\XAU_AI_PRO\Core\ExecutionEngine.mqh.bak_20261112_mid`

## Por que isto resolve

MEDIDO 12/11 05:42:19 (GBPUSD ELITE):
- `[RISK] CALC USD | Lot=0.21` (baixa/risk fixo)
- `[EXECUTION] SELL 0.84 GBPUSD` (passou pelo lote corrente sem cap efetivo)
- Perda real: **252,00 USD = 1,99% do saldo** (declarado: 1,00% cap)

O portao da v1.2.28 (`LOT CAP` / linha 198-217) existia no codigo e NAO apareceu no journal mesmo com `lot=0.84 > capLot=0.42`; ficou silencioso. O `MaxRiskPerTradeUsd` antigo tambem ja estava em 0 (desligado). O cinto novo cobre qualquer motivo de vazamento.

## Como ativar — o que falta

1. **Abrir cada grafico XAU_AI_PRO** no terminal para reanexar o EA novo (o comportamento do MT5 so assume o `.ex5` no restart de grafico).
2. **Re-declarar o forward** com:
   - `EA_VERSION_STRING` / `v1.2.208` (opcional; version string ainda diz 1.2.207)
   - MD5 = `7250A395A711724DEA57379F313AE762`
   - bytes = `1041970`
   - mtime = `2026.11.12 13:16:28`
3. Confirmar journal `[VERSION] v1.2.207` com buildDate novo ou bump para `v1.2.208` antes da re-declaracao.

## Estado do forward agora (ainda antigo)

- O EA v1.2.207 (MD5 29CD) continua residente em memoria do terminal com o defeito P1.3569 comprovado.
- O saldo da conta esta em 12.728,17 com 0 posicoes e 0 ordens.
- O dia ja fechou (`+64,65 USD` na meta de 101,83) — nao ha urgência em reanexar.

## O que nao foi alterado

`MaxRiskPerTradePercentCap`, `RiskPercent`, `MaxDailyLossPercent`, `MaxDrawdownPercent`, `StopLossPoints`, `MinAIConfidence`, `AIAuthorityMinScore` — intocados.
