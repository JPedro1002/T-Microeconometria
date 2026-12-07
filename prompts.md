# Prompts usados na Questão 5

Registro, em ordem, dos prompts usados no mini-artigo. Copiar cada prompt
literalmente, com data e ferramenta.

## 1. [06/12/26] — Claude Code (VS Code)

**Desenhe o research brief com base no tema:**

```diff

+ # Research Brief -- Q5: Terceiro filho e estabilidade conjugal
+
+ ## Pergunta de pesquisa
+ A chegada exógena de um terceiro filho estabiliza a união (efeito cola /
+ aumento do custo de separação) ou aumenta a dissolução da união e a chefia
+ domiciliar monoparental feminina?
+
+ ## Literatura
+ - Angrist e Evans (1998, AER): sexo dos dois primeiros filhos como
+   instrumento para ter o terceiro.
+ - Dahl e Moretti (2008, REStud): preferência por meninos afeta a
+   estabilidade conjugal; por isso separamos o instrumento.
+ - Contribuição: evidência para o Brasil com o Censo 2010.
+
+ ## Dados
+ Censo Demográfico 2010, amostra, pessoas (pacote censobr).
+ Amostra: mulheres de 21 a 35 anos, responsáveis ou cônjuges, com 2 ou mais
+ filhos no domicílio e filho mais velho com menos de 18 anos.
+
+ ## Estratégia empírica
+ IV / 2SLS com fixest.
+ - Endógena: tres_mais = 1{3 ou mais filhos}.
+ - Instrumentos: dois_meninos e duas_meninas (referência: sexo misto).
+ - Controles: sexo do 1º filho, idade da mãe, idade da mãe ao 1º filho,
+   raça | efeito fixo de UF.
+ - Outcomes: sem_conjuge, separada_divorciada, chefe_monoparental.
+ - Estimando: LATE para os compliers.
+ - Erros robustos a heterocedasticidade.
+ - Reportar: MQO, 1º estágio (F), forma reduzida e 2SLS.
+ - Falsificação: balanceamento das características predeterminadas por
+   mesmo sexo vs. sexo misto, e teste de sobreidentificação (os efeitos de
+   dois meninos e duas meninas são iguais?).
+ - Figura: proporção de tres_mais e de sem_conjuge por composição dos dois
+   primeiros filhos (MM, FF, MF, FM), com IC de 95%.
+
+ ## Limitações (honestas)
+ - Só observamos filhos que moram com a mãe; após separação, filhos podem
+   morar com o pai (seleção da amostra).
+ - A restrição de exclusão pode falhar: preferência por meninos (Dahl e
+   Moretti) ou economias de escala entre irmãos do mesmo sexo.
+ - O LATE vale para os compliers, não para todas as famílias.
+
+ ## Seções em revisão -- TRABALHE UMA DE CADA VEZ
+ 1. code/5_q5_mini_artigo.R -- aguardando minhas instruções
+ 2. paper/main.tex -- aguardando minhas instruções
+
+ ## Seções FINAIS -- não mexer
+ - Tudo das Questões 1 a 4: code/1_ a code/4_, output/q1_ a output/q4_
```

**O que fizemos com a resposta:**

Partimos para a revisão da estratégia empírica. Aceitamos o brief como
ponto de partida e deixamos o código e o artigo esperando nossas
instruções, uma seção de cada vez. 

## 2. [06/12/26] — Claude Code (VS Code)

**Implemente as seções 1 e 2 de code/5_q5_mini_artigo.R conforme o RESEARCH_BRIEF: leia o Censo 2010 (pessoas) via censobr com cache em input/, construa a amostra de mães e as variáveis tres_mais, dois_meninos, duas_meninas, sem_conjuge, separada_divorciada e chefe_monoparental. Explique cada filtro e mostre N e um primeiro estágio preliminar.**

```diff
+ Base montada. Censo 2010 (20,6 milhões de pessoas) baixado via censobr para
+ input/censobr/; base final salva em tmp/q5_base.rds. Domicílio identificado
+ por (code_state, V0300). censobr e arrow adicionados ao _master.R.
+
+ Amostra a cada filtro:
+   mulheres 21-35, responsáveis ou cônjuges ........ 1.675.507
+   com filho < 18 no domicílio ...................... 1.317.563
+   com 2 ou mais filhos ............................... 757.011
+   idade ao 1º filho >= 15 ............................ 737.836
+   sem gêmeos no 2º parto ............................. 727.773
+ Filtros extras ao brief: idade ao 1º filho >= 15, exclusão de gêmeos no
+ 2º parto e de casais do mesmo sexo. Estimação com peso amostral (V0010).
+
+ Primeiro estágio preliminar (EF de UF, erro robusto): dois_meninos 0,030
+ (0,0017), duas_meninas 0,033 (0,0018); F conjunto = 324.
+
+ Problema: sem_conjuge e chefe_monoparental são idênticas na amostra
+ (correlação 1), porque só entram mães responsáveis ou cônjuges. Mães
+ separadas que voltaram para a casa dos pais ficam fora (seleção ligada ao
+ outcome). Opções: (1) incluir mães que moram como filhas; (2) manter a
+ amostra e trocar o 3º outcome; (3) manter e só discutir.
```

**O que fizemos com a resposta:**

Escolhemos a opção 2 e trocamos chefe_monoparental por nunca_uniao
(nunca viveu em união e solteira). A exclusão das mães que moram como
filhas ficou registrada como limitação no brief. 

## 3. [06/12/26] — Claude Code (VS Code)

**Siga com a sessão 4 e registre em prompts**

```diff
+ Seção 4 pronta. Saídas: output/q5_balanceamento.tex (falsificação) e
+ output/q5_composicao.pdf (figura MM/FF/MF/FM com IC de 95%).
+
+ Balanceamento, mesmo sexo x sexo misto: idade da mãe e raça sem
+ diferença; idade ao 1º filho difere 0,023 ano (~8 dias, p = 0,012);
+ F conjunto = 1,71 (p = 0,129), não rejeita o balanceamento.
+
+ Figura: MM e FF bem acima de MF e FM em tres_mais (1º estágio). Em
+ sem_conjuge: MF 11,3%, MM 11,3%, FM 11,9%, FF 12,4%. Ter dois meninos não
+ muda nada em relação a MF; a diferença aparece quando o 1º filho é menina.
+ O efeito 2SLS vem quase todo de duas meninas: ponto de Dahl e Moretti,
+ deve ir para o centro do strategy.tex.
```

**O que fizemos com a resposta:**

Aceitamos levar o problema de duas meninas para o centro da estratégia e
pedimos o rascunho do strategy.tex, com a interpretação marcada para nós
revisarmos. 

## 4. [06/12/26] — Claude Code (VS Code)

**1- Independencia: a explicação da idade ao 1º filho ta ok mas falta dizer que com varios testes ao mesmo tempo é esperado que algum de significativo, igual a gente fez na Q1. Sobre aborto seletivo coloca que é ilegal e raro no Brasil e que a proporção de meninos na nossa amostra fica perto de 0,51, que é o padrão natural, isso ajuda a sustentar.**

**2- Exclusão: as duas ameaças tão certas mas ficou faltando dizer a direção do viés. Tanto economia de escala quanto o segundo menino "prendendo" o pai vão no sentido de estabilizar a união, então se existirem o beta ta viesado pra baixo. Quero que o texto diga que um efeito perto de zero deve ser lido como limite inferior.**

**3- Monotonicidade: o exemplo ta errado. Familia que desiste de tentar uma menina depois de dois meninos não é defier. Defier seria a familia que teria o terceiro filho se tivesse um casal mas desiste justamente porque teve dois meninos, tipo com medo de vir outro menino. Corrige e diz que não vemos motivo pra isso ser comum.**

**4- LATE: acrescenta que pelo tamanho do primeiro estagio as compliers são só uns 3% da amostra, então o resultado vale pra quem tava na duvida entre o segundo e o terceiro filho e não pra um terceiro filho não planejado.**

**5- Duas meninas: aqui é o mais importante. A rejeição do teste de sobreidentificação não prova sozinha que a exclusão falha. Tem pelo menos tres leituras: (a) Dahl e Moretti, filha afeta a união direto; (b) as compliers de MM e FF são familias diferentes com efeitos diferentes; (c) seleção da nossa amostra, depois da separação menino vai mais morar com o pai, então as mães sem conjuge que a gente observa ficam mais com filha. Coloca as tres, diz que não da pra separar com nossos dados e que por isso a especificação com dois meninos é a mais conservadora.**

**No final fecha com algo tipo: não achamos evidencia de que o terceiro filho mude a estabilidade conjugal das compliers, mas o IC não descarta efeitos moderados.**

```diff
+ 1. Independência: com vários testes ao mesmo tempo é esperado que algum
+    saia significativo (como na Q1); o F conjunto não rejeita. Aborto
+    seletivo é ilegal e raro; conferido na base: proporção de meninos
+    0,511 (1º filho) e 0,508 (2º), perto da razão natural de ~0,51.
+ 2. Exclusão: as duas ameaças estabilizam a união nas famílias MM, então o
+    beta fica viesado para baixo; efeito perto de zero = limite inferior.
+ 3. Monotonicidade: defier = família que teria o 3º filho com um casal mas
+    desiste por ter tido dois meninos; quem desiste de tentar menina é
+    never-taker; não vemos motivo para defiers serem comuns.
+ 4. LATE: compliers ~3% da amostra; vale para quem estava em dúvida entre
+    o 2º e o 3º filho, não para um 3º filho não planejado.
+ 5. Duas meninas: a rejeição não prova sozinha que a exclusão falha; três
+    leituras (Dahl e Moretti; compliers diferentes; meninos morando com o
+    pai após a separação), inseparáveis com nossos dados; por isso a
+    especificação com dois meninos é a mais conservadora.
+ Fechamento: "não encontramos evidência de que o terceiro filho altere a
+ estabilidade conjugal das compliers, mas o intervalo de confiança não
+ descarta efeitos moderados em nenhuma das duas direções."
```

**O que fizemos com a resposta:**

Conferimos o texto ajustado e mandamos a estratégia para o
/brutal-reviewer antes de seguir para o artigo. 

## 5. [06/12/26] — Claude Code (VS Code)

**/brutal-reviewer paper/sections/strategy.tex**

```diff
+ Parecer salvo em quality_reports/2026-12-06_brutal-reviewer_strategy.md.
+ Veredito: revisão maior. 1 FATAL, 6 MAJOR, 5 MINOR.
+
+ FATAL
+ 1. Seleção pela guarda dos filhos: instrumento, endógena e entrada na
+    amostra dependem dos filhos que moram com a mãe, o que depende do sexo
+    dos filhos e da separação ao mesmo tempo. Atinge a especificação
+    principal (MM x MF): mãe MM separada que perde a guarda de um menino
+    sai da amostra, o que reduz sem_conjuge entre as MM e pode gerar
+    sozinho o efeito nulo. O balanceamento não detecta.
+    Correção: filtro filhos nascidos vivos = filhos no domicílio (Angrist
+    e Evans), teste se o sexo dos filhos prevê filho fora de casa, e
+    robustez com mães que moram como filhas (opção 1).
+
+ MAJOR
+ 2. Endógena mal medida: "primeiros filhos" = mais velhos presentes;
+    filhos de outros parceiros (códigos 5 e 6), a separação pode preceder
+    o 3º filho. Correção: robustez só com filhos do casal (código 4).
+ 3. Especificação principal e nunca_uniao escolhidos depois de ver os
+    dados; sem correção para testes múltiplos. Correção: transparência
+    sobre a cronologia; Holm/BH ou outcome primário declarado.
+ 4. Balanceamento testa mesmo sexo x misto, mas a principal usa MM x MF.
+    Correção: balanceamento MM x MF e FF x FM.
+ 5. Nulo lido como informativo: IC de -60% a +85% da média; "limite
+    inferior" ignora a seleção. Correção: efeito mínimo detectável, IC em
+    % da média, reescrever a conclusão.
+ 6. "Mais conservadora" mistura validade com heterogeneidade (leitura b).
+    Correção: dizer a qual população o LATE se refere.
+ 7. Inferência ignora o desenho amostral do Censo. Correção: robustez com
+    cluster por município.
+
+ MINOR: equações não mostram a especificação principal; faltam fontes
+ (aborto ilegal e raro, razão de sexo 0,51, guarda com o pai); nunca_uniao
+ sem justificativa; "3% da amostra" -> "3% das famílias com 1º filho
+ menino"; teste de sobreidentificação chamado de "equivalente" ao Sargan.
+
+ 3 críticas para a Resposta ao parecerista: (1) seleção pela guarda dos
+ filhos; (2) medida da endógena e cronologia; (3) escolha da
+ especificação depois de ver os dados + balanceamento no contraste errado.
```

**O que fizemos com a resposta:**

Escolhemos as 3 críticas principais para a Resposta ao parecerista e
pedimos os testes de cada uma antes de mudar o texto. 

## 6. [06/12/26] — Claude Code (VS Code)

**Ta, agora rode os dois testes para lidar com as 3 principais críticas**

```diff
+ Testes na seção 5 do script (output/q5_robustez.tex e q5_selecao.tex).
+
+ Crítica 1 (seleção pela guarda): o sexo dos filhos prevê filho vivo fora
+ de casa. MM: menino fora -0,7 p.p., menina fora +1,3 p.p.; FF: menino
+ fora +2,1 p.p., menina fora -0,6 p.p. (todos p<0,01). Mães sem cônjuge
+ têm mais filho fora (menino 11,2% x 6,9%; menina 10,2% x 6,6%). A
+ seleção existe.
+ Filtro de Angrist e Evans (nascidos vivos = filhos em casa; 84% da
+ amostra, N=609.476): (a) dois meninos 0,038 (0,041); (b) duas meninas
+ 0,102 (0,042). O teste de sobreidentificação deixa de rejeitar
+ (p=0,27 e 0,24): a divergência MM x FF cai muito com o filtro.
+
+ Crítica 2 (família recomposta): "só filhos código 4" não é possível
+ (mãe sem cônjuge não tem filho código 4). Excluindo famílias recompostas
+ (N=603.268): (a) 0,038 (0,045), (b) 0,192, sobreidentificação ainda
+ rejeita (p=0,014).
+
+ Crítica 3: Holm na especificação principal: p = 1,00 / 1,00 / 0,42.
+ Balanceamento no contraste certo (MM x MF) REJEITA: F=3,25, p=0,006, por
+ causa da idade ao 1º filho (+0,046 ano, ~17 dias, p<0,001). Persiste na
+ amostra todos-em-casa (p=0,009), então não é mecânico. FF x FM é
+ balanceado (p=0,91). A idade ao 1º filho já é controle em tudo.
+
+ Decisões para o grupo: (i) trocar a amostra principal para "todos os
+ filhos em casa"? (ii) como tratar o desbalanceamento da idade ao 1º
+ filho no texto?
```

**O que fizemos com a resposta:**

Decidimos: a amostra principal passa a ser "todos os filhos nascidos vivos em casa". A especificação principal continua sendo só dois meninos, com duas meninas e os dois juntos lado a lado. Refaz a tabela principal, o primeiro estagio, o balanceamento (MM x MF no texto e mesmo sexo x misto no apendice) e a figura nessa amostra. A amostra antiga vai pra tabela de robustez. Sobre o desbalanceamento da idade ao 1º filho, roda a especificação principal com e sem esse controle e coloca as duas na robustez, pra mostrar que o coeficiente quase não muda. Vamos reportar no texto e rebater na Resposta ao parecerista. Atualiza o RESEARCH_BRIEF.md, o MEMORY.md e o strategy.tex com a amostra nova. Registra esse prompt e o anterior no prompts.md, o trabalho exige todos.

## 7. [06/12/26] — Claude Code (VS Code)

**Decidimos: a amostra principal passa a ser "todos os filhos nascidos vivos em casa". A especificação principal continua sendo só dois meninos, com duas meninas e os dois juntos lado a lado. Refaz a tabela principal, o primeiro estagio, o balanceamento (MM x MF no texto e mesmo sexo x misto no apendice) e a figura nessa amostra. A amostra antiga vai pra tabela de robustez. Sobre o desbalanceamento da idade ao 1º filho, roda a especificação principal com e sem esse controle e coloca as duas na robustez, pra mostrar que o coeficiente quase não muda. Vamos reportar no texto e rebater na Resposta ao parecerista. Atualiza o RESEARCH_BRIEF.md, o MEMORY.md e o strategy.tex com a amostra nova. Registra esse prompt e o anterior no prompts.md, o trabalho exige todos.**

```diff
+ Script refeito: amostra principal = todos os filhos em casa (N=609.476);
+ amostra completa (N=727.773) guardada para robustez e teste de seleção.
+
+ Tabela principal (q5_resultados.tex), sem cônjuge / separada / nunca:
+   (a) dois meninos  0,038 (0,041) | 0,026 (0,038) | 0,014 (0,014)
+   (b) duas meninas  0,102 (0,042) | 0,090 (0,039) | -0,009 (0,014)
+   (c) ambos         0,071 (0,029) | 0,059 (0,027) | 0,002 (0,010)
+   Sobreidentificação p = 0,275 / 0,240 / 0,246. F = 308 / 313 / 310.
+   IC 95% de (a) para sem cônjuge ~[-0,04; 0,12], média 0,109.
+   Holm na principal: 0,99 nos três outcomes.
+
+ Balanceamento MM x MF (q5_balanceamento.tex, texto): só a idade ao 1º
+ filho difere (+0,049 ano, ~18 dias, p<0,001); F conjunto 3,05 (p=0,009).
+ Mesmo sexo x misto (q5_balanceamento_apendice.tex, apêndice): F=2,39
+ (p=0,035), também pela idade ao 1º filho.
+
+ Robustez (q5_robustez.tex, especificações (a) e (b)):
+   A. Principal: 0,038 (0,041)
+   B. Amostra completa: 0,013 (0,042); overid rejeita (p=0,017)
+   C. Sem família recomposta: 0,059 (0,045)
+   D. Principal sem controle de idade ao 1º filho: 0,030 (0,044), F=238.
+      Muda ~1/5 do erro-padrão: o coeficiente quase não muda.
+ Teste de seleção (q5_selecao.tex) rodado na amostra completa.
+ Figura: 3+ filhos ~33% (mistos) x 36-37% (MM, FF); sem cônjuge MF 10,5%,
+ MM 10,6%, FM 11,1%, FF 11,4%.
+
+ strategy.tex: novo parágrafo da amostra principal; balanceamento MM x MF
+ com o desbalanceamento reportado e o Painel D; F=308; IC e média novos.
+ Mudança de interpretação: a sobreidentificação só rejeita na amostra
+ completa, o que indica que a seleção pela guarda explica parte da
+ divergência MM x FF (parágrafo marcado [REVISAR PELO GRUPO]).
+ RESEARCH_BRIEF.md e MEMORY.md atualizados.
```

**O que fizemos com a resposta:**

Ficamos com a nova amostra principal e com a nova leitura da
sobreidentificação (parte da diferença vem da seleção), que ainda vamos
revisar no texto. 



...
