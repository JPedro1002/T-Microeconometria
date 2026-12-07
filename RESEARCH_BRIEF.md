# Research Brief -- Q5: Terceiro filho e estabilidade conjugal

## Pergunta de pesquisa
A chegada exógena de um terceiro filho estabiliza a união (efeito cola /
aumento do custo de separação) ou aumenta a dissolução da união e a chefia
domiciliar monoparental feminina?

## Literatura
- Angrist e Evans (1998, AER): sexo dos dois primeiros filhos como
  instrumento para ter o terceiro.
- Dahl e Moretti (2008, REStud): preferência por meninos afeta a
  estabilidade conjugal; por isso separamos o instrumento.
- Contribuição: evidência para o Brasil com o Censo 2010.

## Dados
Censo Demográfico 2010, amostra, pessoas (pacote censobr).
Amostra: mulheres de 21 a 35 anos, responsáveis ou cônjuges, com 2 ou mais
filhos no domicílio e filho mais velho com menos de 18 anos.
AMOSTRA PRINCIPAL (decisão do grupo, prompt 7): só mães cujos filhos
nascidos vivos moram todos no domicílio (nascidos vivos = filhos em casa,
como em Angrist e Evans), N = 609.476 (84% da amostra completa). A amostra
completa (N = 727.773) vai para a tabela de robustez.

## Estratégia empírica
IV / 2SLS com fixest.
- Endógena: tres_mais = 1{3 ou mais filhos}.
- Instrumentos: dois_meninos e duas_meninas (referência: sexo misto).
- Controles: sexo do 1º filho, idade da mãe, idade da mãe ao 1º filho,
  raça | efeito fixo de UF.
- Outcomes: sem_conjuge, separada_divorciada, nunca_uniao (nunca viveu em
  união e estado civil solteira). chefe_monoparental foi removido: na
  amostra ele é idêntico a sem_conjuge (correlação 1).
- Estimando: LATE para os compliers.
- Erros robustos a heterocedasticidade.
- Reportar: MQO, 1º estágio (F), forma reduzida e 2SLS.
- Especificação principal: só dois meninos como instrumento (MM x MF);
  duas meninas sozinho e os dois juntos lado a lado na tabela principal.
- Falsificação: balanceamento MM x MF no texto (contraste da especificação
  principal) e mesmo sexo x sexo misto no apêndice; teste de
  sobreidentificação (os efeitos de dois meninos e duas meninas são
  iguais?).
- Robustez: amostra completa; sem família recomposta; especificação
  principal sem o controle de idade ao 1º filho (única variável
  desbalanceada entre MM e MF); teste de seleção (sexo dos filhos prevê
  filho fora de casa?) na amostra completa.
- Figura: proporção de tres_mais e de sem_conjuge por composição dos dois
  primeiros filhos (MM, FF, MF, FM), com IC de 95%.

## Limitações (honestas)
- LIMITAÇÃO PRINCIPAL: só entram mães responsáveis ou cônjuges. Mães que
  moram como filhas do responsável (ex.: separadas que voltaram para a casa
  dos pais; os filhos delas aparecem como netos) ficam fora, e essa seleção
  está ligada ao próprio outcome. A robustez com essas mães (opção 1) não
  foi feita (exigiria reconstruir mãe e netos no domicílio); fica como
  limitação escrita.
- Só observamos filhos que moram com a mãe; após separação, filhos podem
  morar com o pai. A amostra principal exige todos os filhos em casa, o
  que resolve a ordem dos filhos, mas exclui mães cujos filhos moram com
  o pai (validade externa). O próprio filtro é levemente afetado pelo
  instrumento (dois meninos: -0,3 p.p. na entrada; Revisor 2).
- Poder baixo: efeito mínimo detectável ~11,5 p.p., maior que a média de
  sem_conjuge (10,9%).
- A restrição de exclusão pode falhar: preferência por meninos (Dahl e
  Moretti) ou economias de escala entre irmãos do mesmo sexo.
- O LATE vale para os compliers, não para todas as famílias.

## Seções em revisão -- TRABALHE UMA DE CADA VEZ
1. code/5_q5_mini_artigo.R -- completo (roda pelo _master.R); aguardando
   revisão do grupo
2. paper/main.tex e paper/sections/ -- rascunho completo (6 páginas +
   apêndice); trechos com [REVISAR PELO GRUPO] aguardam o grupo

## Seções FINAIS -- não mexer
- Tudo das Questões 1 a 4: code/1_ a code/4_, output/q1_ a output/q4_
