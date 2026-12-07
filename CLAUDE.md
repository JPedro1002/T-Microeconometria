# CLAUDE.md -- T-Microeconometria (João Lopes e João Guilherme Dias -- IE-UFRJ)

## Objetivo
Trabalho de Microeconometria com cinco questões (Q1 a Q4: exercícios; Q5:
mini-artigo). A Q5 pergunta se ter um terceiro filho afeta a estabilidade
conjugal das mães e responde com IV/2SLS no Censo 2010, usando o sexo dos
dois primeiros filhos (dois meninos / duas meninas) como instrumento.

## Estrutura de pastas
- `code/`: scripts numerados por questão; `_master.R` roda tudo
- `input/`: dados originais (não versionados)
- `tmp/`: bases intermediárias
- `output/`: tabelas (.tex) e figuras
- `paper/`: mini-artigo da Q5 (main.tex, sections/, references.bib)
- `quality_reports/`: pareceres adversariais da Q5
- `misc/`: material de apoio

## Regras (NÃO faça)
- Não modifique arquivos em `input/`.
- Não mexa nos códigos e saídas das Questões 1 a 4 sem pedido explícito.
- Q1 a Q4: use apenas métodos da ementa (MQO, formas funcionais,
  heterocedasticidade/autocorrelação, painel, logit/probit) e siga o que
  cada enunciado pede.
- Q5: o desenho é causal (IV/2SLS, estimando LATE dos compliers). Fale em
  efeito causal só dentro das hipóteses discutidas na estratégia empírica
  (relevância, independência, exclusão, monotonicidade).
- A interpretação econômica é revisada pelo grupo; trechos marcados
  [REVISAR PELO GRUPO] não saem sem essa revisão.
- Registre todo prompt em `prompts.md`. Commit e push são feitos pelo grupo.

## Skills disponíveis (em `.claude/skills/`)
- discover, strategize, analyze, write, review, revise
- brutal-reviewer, coherence, explain, paper-format
- checkpoint, dashboard, tools, talk, submit

## Quality gates
- nota agregada >= 95; componentes >= 80

## Estado atual do projeto <-- ATUALIZAR a cada sessão
- Feito (06/12/2026): Q5 com código rodando pelo `_master.R`; códigos do
  Censo conferidos no dicionário do IBGE (V6633, V6641, V6642, V0637,
  V0640, V0502 corretos); tabelas e figura com vírgula decimal; artigo em
  `paper/main.pdf` (6 pág. + referências + apêndice); 3 rodadas
  adversariais em `quality_reports/` (última sem FATAL); Resposta ao
  parecerista; REFLEXAO.md reescrita; prompts.md com entradas 1 a 10;
  README com os arquivos de input de todas as questões.
- Falta (grupo): revisar os três trechos [REVISAR PELO GRUPO] (strategy,
  results, conclusion); conferir os [CONFERIR] em prompts.md e a
  REFLEXAO.md; preencher e-mail e representante no README; commits dos
  dois e push.
