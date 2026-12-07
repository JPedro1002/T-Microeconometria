# MEMORY.md -- Q5: Terceiro filho e estabilidade conjugal

Trilha de decisões da Questão 5, em ordem. Uma linha por decisão, com data.

## Sessão 1 -- 06/12/2026
- [LEARN] Tema 11.4 do enunciado: IV com sexo dos dois primeiros filhos
  (Angrist e Evans 1998), instrumento separado em dois meninos / duas
  meninas (Dahl e Moretti 2008).
- [LEARN] Base: Censo 2010, amostra de pessoas, via censobr.
- [LEARN] Estrutura criada: RESEARCH_BRIEF.md, MEMORY.md, quality_reports/,
  paper/.
- [LEARN] Prompts marcados com "SALVAR" vão para prompts.md.
- [LEARN] Skills do clo-author (Hugo Sant'Anna, MIT, commit 142c9f7) instaladas
  em .claude/ (skills, agents, rules, references). Sem hooks/settings.json:
  dependem de python3, ausente nesta máquina. /brutal-reviewer criada à parte
  com o prompt do Manual (p. 31 e 33), pois o clo-author atual não a tem.
- [LEARN] Base montada (prompt 2): censobr 1.0.0, cache em input/censobr/,
  base em tmp/q5_base.rds. Domicílio = (code_state, V0300). N final 727.773
  mães. Filtros extras ao brief: idade ao 1º filho >= 15; exclui gêmeos no
  2º parto; exclui casais do mesmo sexo. Estimação com peso V0010.
- [LEARN] Primeiro estágio preliminar: dois_meninos 0,030 e duas_meninas
  0,033 (EP ~0,002); F conjunto = 324.
- [LEARN] sem_conjuge e chefe_monoparental eram idênticas (correlação 1).
  Decisão do grupo (opção 2): manter a amostra, remover chefe_monoparental e
  usar nunca_uniao (V0637 == 3 "nunca viveu" e V0640 == 5 "solteira").
- [LEARN] Limitação principal registrada no brief: exclusão das mães que
  moram como filhas do responsável (seleção ligada ao outcome). Incluí-las
  (opção 1) fica como robustez para a Resposta ao parecerista.
- [LEARN] Seção 3 pronta: output/q5_primeiro_estagio.tex e
  output/q5_resultados.tex. 2SLS (EP robusto, peso V0010): sem_conjuge
  0,088 (0,029); separada_divorciada 0,069 (0,027); nunca_uniao 0,007
  (0,010). MQO perto de zero. F robusto 1º estágio = 324.
- [LEARN] Sargan do fixest quebra com peso (estatística negativa, p = 1).
  Trocado por teste robusto: 2SLS com dois_meninos como instrumento e
  duas_meninas como controle. p = 0,017 / 0,010 / 0,196: rejeita igualdade
  dos efeitos para os dois outcomes de dissolução (ponto Dahl e Moretti).
- [LEARN] Seção 4 pronta (prompt 3): output/q5_balanceamento.tex e
  output/q5_composicao.pdf. Balanceamento mesmo sexo x misto: só idade ao
  1º filho difere (0,023 ano, p = 0,012); F conjunto 1,71 (p = 0,129).
- [LEARN] Figura: sem_conjuge é igual em MF e MM (11,3%) e maior com 1ª
  filha (FM 11,9%; FF 12,4%). O efeito de "mesmo sexo" vem só de FF: o
  sexo do 1º filho parece afetar a união diretamente (Dahl e Moretti).
  Discutir na estratégia e na Resposta ao parecerista.
- [LEARN] Tabela principal refeita (booktabs, painel por outcome): MQO e
  três 2SLS. (a) só dois_meninos (duas_meninas como controle: compara MM x
  MF) = ESPECIFICAÇÃO PRINCIPAL, pois duas_meninas pode violar a exclusão
  (Dahl e Moretti). (b) só duas_meninas (compara FF x FM). (c) ambos.
- [LEARN] Resultados: sem_conjuge (a) 0,013 (0,042), (b) 0,151 (0,041),
  (c) 0,088 (0,029); separada_divorciada (a) -0,006 (0,039), (b) 0,134
  (0,038), (c) 0,069 (0,027); nunca_uniao todos ~0. F robusto: (a) 301,
  (b) 347, (c) 324. Na principal o efeito é nulo e impreciso (IC 95% de
  sem_conjuge ~ [-0,07; 0,10] para média 0,117).
- [LEARN] "Sargan/Hansen" do rodapé = teste robusto (coeficiente de
  duas_meninas em (a)); o fixest não tem Hansen J e o Sargan quebra com peso.
- [LEARN] Rascunho de paper/sections/strategy.tex escrito; trechos de
  interpretação econômica marcados [CONFERIR] para o grupo revisar.
- [LEARN] Grupo revisou os [CONFERIR] (prompt 4) e as marcações saíram:
  testes múltiplos no balanceamento (como na Q1); aborto seletivo ilegal e
  raro, proporção de meninos 0,511 (1º filho) e 0,508 (2º); ameaças à
  exclusão estabilizam a união -> beta viesado para baixo -> efeito perto
  de zero = limite inferior; exemplo de defier corrigido; compliers ~3%;
  rejeição da sobreidentificação tem 3 leituras (Dahl e Moretti, compliers
  diferentes, seleção por guarda de meninos com o pai), inseparáveis com
  nossos dados -> especificação dois meninos é a mais conservadora.
- [LEARN] /brutal-reviewer rodada 1 em strategy.tex:
  quality_reports/2026-12-06_brutal-reviewer_strategy.md. 1 FATAL (seleção
  pela guarda dos filhos atinge MM x MF), 6 MAJOR, 5 MINOR. Top 3: seleção;
  medida da endógena e cronologia (filhos de outros parceiros); escolha da
  especificação/outcome depois de ver os dados + balanceamento no contraste
  errado. Grupo ainda não decidiu o que corrigir.
- [LEARN] Testes da Resposta ao parecerista (seção 5 do script;
  output/q5_robustez.tex e output/q5_selecao.tex). Variáveis de
  fecundidade: V6633 nascidos vivos; V6641/V6642 filhos vivos H/M (códigos
  inferidos pelas identidades, conferir no dicionário).
  * Crítica 1 (seleção): sexo dos filhos prevê filho fora de casa.
    MM: menino fora -0,7 p.p., menina fora +1,3 p.p.; FF: menino fora
    +2,1 p.p., menina fora -0,6 p.p. (todos p<0,01). Mães sem cônjuge têm
    mais filho fora (menino 11,2% x 6,9%; menina 10,2% x 6,6%).
    Na amostra "todos os filhos em casa" (84%, N=609.476): (a) MM 0,038
    (0,041), (b) FF 0,102 (0,042), sobreidentificação NÃO rejeita mais
    (p=0,27 e 0,24). Divergência MM x FF cai muito com o filtro.
  * Crítica 2 (família recomposta): sem recompostas (N=603.268), (a) 0,038
    (0,045), (b) 0,192 (0,044), sobreidentificação ainda rejeita (0,014).
    Código 4 puro não serve: mãe sem cônjuge não tem filho código 4.
  * Crítica 3: Holm na especificação principal: p = 1,00 / 1,00 / 0,42.
    Balanceamento MM x MF REJEITA (F=3,25, p=0,006), por idade ao 1º filho
    (+0,046 ano ~17 dias, p<0,001); persiste na amostra todos-em-casa
    (p=0,009), não é mecânico. FF x FM balanceado (p=0,91). Idade ao 1º
    filho já é controle em todas as regressões.
- [LEARN] DECISÃO (prompt 7): amostra principal = todos os filhos nascidos
  vivos em casa (N=609.476). Amostra completa (727.773) só na robustez.
  Especificação principal continua (a) só dois meninos. Script: base_full
  = amostra completa; base = principal. Números novos da principal:
  (a) sem_conjuge 0,038 (0,041), separada 0,026 (0,038), nunca 0,014
  (0,014); (b) 0,102 (0,042), 0,090 (0,039), -0,009; (c) 0,071, 0,059,
  0,002. Sobreidentificação p = 0,275 / 0,240 / 0,246 (não rejeita).
  F robusto 308 / 313 / 310. Média sem_conjuge 0,109; IC 95% (a)
  ~[-0,04; 0,12]. Holm: 0,99 nos três.
  Balanceamento MM x MF (texto, q5_balanceamento.tex): F=3,05, p=0,009,
  idade ao 1º filho +0,049 ano (~18 dias). Mesmo sexo x misto (apêndice,
  q5_balanceamento_apendice.tex): F=2,39, p=0,035. FF x FM p=0,625.
  Sem controle de idade ao 1º filho: (a) 0,030 (0,044), F=238 -> muda
  ~1/5 do EP. Sem recomposta (dentro da principal, N=515.997): (a) 0,059
  (0,045), (b) 0,135, overid p=0,225.
  Figura: tres_mais MF 33,0%, FM 33,2%, MM 36,0%, FF 36,5%; sem_conjuge
  MF 10,5%, MM 10,6%, FM 11,1%, FF 11,4%. Meninos: 1º 0,514, 2º 0,509
  (sem peso). strategy.tex atualizado; parágrafo da sobreidentificação
  reescrito (rejeição só na amostra completa -> seleção explica parte) e
  marcado [REVISAR PELO GRUPO].
- [LEARN] Sessao de fechamento (prompt 9, "faca tudo menos subir os
  commits"). Codigo: primeiro estagio reescrito em booktabs (era float do
  modelsummary); setFixest_notes(FALSE); code_muni na base; robustez
  Painel E com EP por municipio ((a) 0,038 (0,039)); teste de selecao ganhou
  a coluna "todos em casa" (dois meninos -0,30 p.p., duas meninas -0,42
  p.p. na entrada da amostra principal). _master.R roda a Q5 do zero (testado
  sem re-rodar Q1-Q4, para nao regenerar as saidas finais).
  Artigo: paper/main.tex + sections/ (introduction, data, strategy,
  results, response, conclusion) + references.bib -> paper/main.pdf, 6
  paginas de corpo (TinyTeX instalado via R para compilar). Tabelas e
  figura principais no corpo (enunciado conta 6 paginas sem referencias e
  apendice); A1-A3 no apendice. strategy.tex enxugado sem mudar conteudo;
  equacao estrutural agora mostra FF como controle.
  Revisao adversarial: quality_reports/2026-12-06_revisor2_artigo.md
  (4 MAJOR: selecao na entrada, poder, sobreidentificacao sem poder,
  balanceamento nos dois contrastes) e
  2026-12-06_brutal-reviewer_artigo-final.md (sem FATAL). Correcoes: efeito
  minimo detectavel 11,5 p.p. (> media 10,9%); "efeitos moderados" trocado
  por numeros; argumento de selecao apoiado na queda da diferenca MM x FF
  (0,14 -> 0,06), nao no p-valor.
  Opcao 1 (maes que moram como filhas) NAO feita: fica como limitacao.
  REFLEXAO.md e rascunho: o grupo deve reescrever.
- [LEARN] Revisao final (prompt 10). Codigos do Censo conferidos no
  dicionario de microdados do IBGE (2010, pessoas): V6633 total de nascidos
  vivos; V6641/V6642 filhos/filhas vivos; V6631/V6632 nascidos vivos H/M;
  V0637 vive com conjuge (1 sim, 2 nao mas viveu, 3 nunca); V0640 estado
  civil (5 solteira); V0502 parentesco. Todos corretos; amostra inalterada.
  Tabelas e figura com virgula decimal e ponto de milhar (funcao virgula()
  no script, aplicada ao gravar os .tex); fontes da figura maiores. Frase
  do 1o filho menino (-0,56 p.p., p<0,01) na secao 3.1. Corpo do artigo
  continua com 6 paginas (conclusao e "Outras" enxugadas). CLAUDE.md
  reescrito; prompts.md com entradas 1-10 e "O que fizemos" marcados
  [CONFERIR]; REFLEXAO.md reescrita; README com os nomes dos arquivos de
  input das Q1-Q4 (tirados dos scripts; nesta maquina input/ so tem
  censobr/).
