# LOCK DE OPERACAO - EQUIPE
- **ESTADO:** OCUPADO
- **Dono:** DELTA
- **Assumido:** 30/11/2026 16:44
- **Acto:** D-230 - P1.3702: a reclamacao de abertura (`OpenClaimTake`) ficava presa para sempre depois do primeiro trade com sucesso; terceira passagem CAS para a vela seguinte.
- **Ambito:** `Core/MarketScanner.mqh` (funcao `OpenClaimTake`), compilacao de validacao em `Experts/_DELTA_VALID/`. NAO se toca no `XAU_AI_PRO.ex5` declarado e em memoria.
- **Fora do ambito:** nenhum input de risco, nenhuma ordem manual, nenhum deploy de frota, nenhum `git commit`/`push`, nenhuma alteracao de `.chr`/perfil.
- **Proximo dono:** livre apos libertacao registada neste ficheiro.
