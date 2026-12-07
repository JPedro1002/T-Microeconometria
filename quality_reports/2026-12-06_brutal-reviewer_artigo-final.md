# /brutal-reviewer: artigo completo, rodada 3 (verificação final)

**Data:** 06/12/2026
**Alvo:** `paper/main.tex` e `paper/sections/*.tex`, depois das correções das rodadas 1 (brutal-reviewer, estratégia) e 2 (Revisor 2, artigo)
**Objetivo da rodada (Manual, "Depois da correção final"):** confirmar que nenhuma FATAL continua aberta e listar o que restou.

**Veredito:** nenhuma FATAL aberta. Uma MAJOR tratada só em parte (limitação reconhecida). Cinco MINOR restantes.

---

## Situação das críticas anteriores

| Rodada | Crítica | Situação |
|---|---|---|
| 1 | FATAL: seleção pela guarda dos filhos | **Tratada.** Amostra principal com todos os filhos em casa; teste de seleção (Tab. A3); amostra completa no Painel B dá a mesma conclusão. |
| 1 | MAJOR: medida da endógena e cronologia | **Tratada em parte.** O filtro resolve a ordem dos filhos; sem famílias recompostas (Painel C). A cronologia da separação continua sem data (limitação na conclusão). |
| 1 | MAJOR: especificação escolhida depois e testes múltiplos | **Tratada.** Três especificações lado a lado; Holm = 0,99; troca de amostra declarada como feita depois do parecer. |
| 1 | MAJOR: balanceamento no contraste errado | **Tratada.** MM × MF no texto (Tab. 3), mesmo sexo × misto no apêndice (Tab. A1), sem o controle desbalanceado (Painel D). |
| 1 | MAJOR: nulo lido como informativo | **Tratada.** Efeito mínimo detectável (11,5 p.p.) e intervalo relativo à média; o "limite inferior" fica restrito às ameaças à exclusão. |
| 1 | MAJOR: "conservadora" mistura validade com heterogeneidade | **Tratada.** A leitura (2), de compliers diferentes, aparece explícita; o LATE é definido para as famílias com primeiro filho menino. |
| 1 | MAJOR: desenho amostral do Censo | **Tratada.** Erros agrupados por município (Painel E). |
| 2 | MAJOR: amostra principal condiciona em variável afetada pelo instrumento | **Tratada em parte.** Quantificada (dois meninos reduzem a entrada em 0,3 p.p., com 84% incluídos; Tab. A3, col. 4) e declarada; não há limites formais (ex.: limites de Lee). |
| 2 | MAJOR: poder | **Tratada.** "Moderados" substituído por números e efeito mínimo detectável. |
| 2 | MAJOR: teste de sobreidentificação sem poder | **Tratada.** O argumento passa a se apoiar na queda da diferença entre as estimativas (0,14 para 0,06). |
| 2 | MAJOR: balanceamento falha nos dois contrastes | **Tratada.** Declarado, com explicações possíveis e robustez. |

## O que restou

### 1. [MAJOR, tratada em parte] Seleção na entrada da amostra principal
O efeito do instrumento sobre a entrada é pequeno, mas não é zero, e o artigo não o limita formalmente. **Para fechar:** limites de Lee (2009) aparando a amostra MM pela diferença de 0,3 p.p. na entrada. Fica fora do escopo dos métodos do curso; a conclusão não depende disso, porque as duas amostras dão o mesmo resultado.

### 2. [MINOR] Forma funcional dos controles de idade
Idade e idade ao primeiro filho entram de forma linear. **Para fechar:** robustez com dummies de idade.

### 3. [MINOR] Agrupamento por área de ponderação
O município é mais agregado que a área de ponderação (unidade do desenho) e por isso é conservador, mas a escolha não está justificada em detalhe.

### 4. [MINOR] Separador decimal
Texto com vírgula, tabelas com ponto.

### 5. [MINOR] Mães que moram como filhas do responsável
Continuam fora da amostra e aparecem só como limitação (RESEARCH_BRIEF.md); a robustez prevista (opção 1) não foi feita.

### 6. [MINOR, processo] Interpretação econômica ainda marcada para revisão
`results.tex`, `conclusion.tex` e a subseção "O problema de duas meninas" têm a marca `[REVISAR PELO GRUPO]`: o texto foi rascunhado pela IA e precisa ser conferido pelo grupo antes da entrega (regra do Manual).

## Consistência texto–tabelas (checagem tipo /deep-audit)
Conferimos todos os números citados no texto (Introdução, Dados, Estratégia, Resultados, Resposta e Resumo) contra `output/q5_*.tex` e o log do `_master.R`: nenhuma divergência. Todas as citações resolvem em `references.bib`, e todas as referências cruzadas compilam sem aviso.
