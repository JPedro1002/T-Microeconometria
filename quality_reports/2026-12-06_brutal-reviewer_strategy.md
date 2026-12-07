# Parecer — /brutal-reviewer (Revisor 2 do inferno)

- **Alvo:** `paper/sections/strategy.tex` (estratégia de identificação)
- **Data:** 06/12/2026 — rodada 1 de 3
- **Contexto lido:** `RESEARCH_BRIEF.md`, `output/q5_resultados.tex`,
  `output/q5_balanceamento.tex`, `code/5_q5_mini_artigo.R` (seções 1–2)
- **Papel:** crítico independente. Pontua e ataca, não edita.
- **Veredito:** revisão maior (major revision). 1 FATAL, 6 MAJOR, 5 MINOR.

---

## FATAL

### 1. [FATAL] A amostra é selecionada por uma variável afetada ao mesmo tempo pelo instrumento e pelo outcome

**Por que compromete o artigo.** O instrumento, a endógena e a própria
entrada na amostra são definidos a partir dos filhos que *moram com a mãe*
na data do Censo. O texto admite (leitura (c) da Subseção "O problema de
duas meninas") que, depois da separação, meninos vão morar com o pai com
mais frequência. Então a probabilidade de uma mãe aparecer na amostra com
dois ou mais filhos depende *conjuntamente* do sexo dos filhos e da
dissolução da união: uma mãe MM que se separou e perdeu a guarda de um
menino sai da amostra ou é reclassificada (por exemplo, de MM com 3 filhos
para MF com 2). Isso é condicionar num *collider*: dentro da amostra
selecionada, $MM_i$ deixa de ser independente de $\varepsilon_i$, mesmo que
o sexo ao nascer seja aleatório. O problema atinge exatamente a
especificação principal (MM contra MF), e não só a de duas meninas, como o
texto sugere. A Tabela de balanceamento não detecta isso: ela compara
características da mãe (idade, raça), não quem foi selecionado pela guarda
dos filhos. Pior: a mesma seleção reduz `sem_conjuge` entre as MM, o que
empurra a forma reduzida para baixo e pode, sozinha, produzir o efeito nulo
da especificação principal.

**O que seria preciso para corrigir.**
1. Usar as perguntas de fecundidade do questionário da amostra (filhos
   nascidos vivos e filhos vivos; conferir os códigos no dicionário, p. ex.
   V6633) e restringir às mães cujo número de filhos nascidos vivos é igual
   ao número de filhos no domicílio — o filtro de Angrist e Evans (1998).
   Reportar o 2SLS principal nessa subamostra.
2. Testar diretamente a seleção: regredir um indicador de "algum filho
   nascido vivo fora do domicílio" em $MM_i$ e $FF_i$ (com os controles).
   Se o sexo dos filhos prevê a ausência de filhos, a seleção existe.
3. Rodar a robustez já prevista (opção 1): incluir mães que moram como
   filhas do responsável.
4. Discutir explicitamente a direção do viés de seleção para MM contra MF,
   não só para FF.

---

## MAJOR

### 2. [MAJOR] A endógena e a ordem dos filhos estão mal medidas, e a cronologia separação → terceiro filho não é controlada

**Por que compromete o artigo.** (i) "Primeiro" e "segundo" filho são os
dois mais velhos *presentes*, não os dois primeiros nascidos: um filho mais
velho que morreu, saiu de casa ou mora com o pai troca o instrumento e a
contagem de filhos. Os filtros de idade (mãe ≤ 35, filhos < 18) reduzem o
problema, mas o texto não mostra quanto. (ii) O código inclui filhos "só do
responsável" (código 5) e enteados (código 6), ou seja, filhos de parceiros
diferentes. Uma mulher que se separou, formou nova união e teve o terceiro
filho com o novo parceiro entra como "três filhos e com cônjuge". Nesse
caso a dissolução *precede* o terceiro filho, e o efeito do terceiro filho
sobre a estabilidade "da união" não está bem definido: de qual união?
(iii) O outcome é o status no dia do Censo, sem informação de quando a
união terminou.

**O que seria preciso para corrigir.** Robustez restrita a mães cujos
filhos são todos do casal atual (código 4) e, separadamente, a mães sem
cônjuge (onde a pergunta é se a união com o pai dos filhos acabou). Reportar
a fração da amostra com filhos de códigos 5 e 6. Combinar com o filtro de
filhos nascidos vivos = filhos no domicílio (item 1). Dizer no texto que o
outcome é estoque, não fluxo.

### 3. [MAJOR] A especificação principal e um outcome foram escolhidos depois de ver os resultados

**Por que compromete o artigo.** O `RESEARCH_BRIEF.md` previa os dois
instrumentos e não designava "só dois meninos" como principal; também
previa `chefe_monoparental` como outcome. A especificação principal passou
a ser MM *depois* de se ver que FF dá 0,151 e MM dá 0,013, e `nunca_uniao`
entrou depois de `chefe_monoparental` se mostrar idêntico a `sem_conjuge`.
Para um leitor externo, isso é um caminho de escolhas condicionado aos
dados (*garden of forking paths*). O texto apresenta a escolha como se
fosse a priori ("adotamos a especificação com dois meninos como
principal"). Além disso, há três outcomes e três especificações sem nenhuma
correção para testes múltiplos — justamente o que o curso cobrou na Q1.

**O que seria preciso para corrigir.** Dizer com transparência a
cronologia (o `MEMORY.md` documenta) e justificar a escolha por Dahl e
Moretti, citando que o brief já previa separar os instrumentos. Reportar
as três especificações com o mesmo destaque. Aplicar Holm ou
Benjamini–Hochberg aos p-valores dos três outcomes na especificação
principal, ou declarar `sem_conjuge` como outcome primário e os outros como
secundários. Justificar a troca de outcome numa nota.

### 4. [MAJOR] O teste de falsificação não testa o instrumento da especificação principal

**Por que compromete o artigo.** A Tabela de balanceamento compara "mesmo
sexo" contra "sexo misto". Mas a especificação principal usa MM contra MF,
dentro das famílias com o primeiro filho menino. O balanceamento relevante
é desse contraste. O teste apresentado mistura FF — o instrumento que o
próprio texto considera suspeito — com MM, e compara contra MF e FM juntos.

**O que seria preciso para corrigir.** Refazer a tabela comparando MM
contra MF (subamostra com primeiro filho menino) e, como contraste, FF
contra FM. Manter o F conjunto em cada uma.

### 5. [MAJOR] O resultado nulo é lido como se fosse informativo, e "limite inferior" não se sustenta como está

**Por que compromete o artigo.** O IC de 95% para `sem_conjuge` vai de
cerca de −0,07 a +0,10, para uma média de 0,117. Isso é compatível com o
terceiro filho reduzir a chance de viver sem cônjuge em 60% ou aumentá-la
em 85%. Chamar isso de "não descarta efeitos moderados" subestima a
imprecisão: o intervalo não descarta efeitos *enormes*. O argumento do
"limite inferior" usa só as duas ameaças à exclusão que puxam para baixo,
mas a especificação principal tem pelo menos uma fonte de viés de direção
não discutida (a seleção do item 1, cujo sinal para MM o texto não analisa)
e possíveis compliers diferentes das de FF. Um limite inferior de um
intervalo tão largo diz muito pouco.

**O que seria preciso para corrigir.** Reportar o IC também como
percentual da média e o efeito mínimo detectável (com 80% de poder) da
especificação principal. Trocar a frase final por algo como "a estimativa
principal é imprecisa e não permite distinguir efeitos grandes de nulos".
Restringir o argumento do limite inferior às ameaças analisadas e dizer
que a seleção pode ir em qualquer direção até que o item 1 seja tratado.

### 6. [MAJOR] "A mais conservadora" mistura validade e heterogeneidade

**Por que compromete o artigo.** A leitura (b) do próprio texto
(compliers diferentes) implica que MM e FF identificam LATEs diferentes,
ambos válidos. Nesse caso a especificação com dois meninos não é "mais
conservadora", ela estima *outro parâmetro*: o efeito para famílias cujo
primeiro filho é menino e que respondem a ter dois meninos. O texto trata
a escolha como robustez, quando ela também restringe a população.

**O que seria preciso para corrigir.** Separar as duas coisas: (i) sob a
leitura (a) ou (c), MM é preferível por validade; (ii) sob a leitura (b),
MM e FF são parâmetros diferentes, e o artigo deve dizer a qual população
o LATE principal se refere (famílias com primeiro filho menino). Se
possível, caracterizar as compliers de cada instrumento (média de
escolaridade, idade, raça entre compliers, pelo método de Abadie/Angrist e
Pischke).

### 7. [MAJOR] A inferência ignora o desenho amostral do Censo

**Por que compromete o artigo.** A amostra do Censo 2010 é estratificada
e conglomerada por área de ponderação, e o artigo usa o peso amostral, mas
os erros-padrão são só robustos à heterocedasticidade. Como o instrumento
varia no nível da mãe, o efeito sobre os erros-padrão do 2SLS deve ser
pequeno, mas o artigo não mostra isso.

**O que seria preciso para corrigir.** Reportar a especificação principal
com erros clusterizados por município (ou por área de ponderação, se
disponível) e dizer no texto que o resultado não muda. Uma linha na
tabela ou uma nota basta.

---

## MINOR

### 8. [MINOR] As equações não descrevem a especificação principal

As equações (1)–(2) têm $MM_i$ e $FF_i$ como instrumentos e não incluem
$FF_i$ na equação estrutural. A especificação principal inclui $FF_i$ como
controle nas duas equações e só $MM_i$ como instrumento. Escrever as
equações efetivamente estimadas.

### 9. [MINOR] Afirmações sem fonte

"Ilegal e rara no Brasil", "razão natural de cerca de 0,51" e "meninos
vão morar com o pai com mais frequência" precisam de citação (legislação,
literatura demográfica sobre razão de sexo, dados de guarda). A terceira
é crucial: sustenta uma das três leituras.

### 10. [MINOR] `nunca_uniao` não tem justificativa

Uma mãe que "nunca viveu em união" tem esse status em parte determinado
antes do segundo filho. O terceiro filho afetaria a chance de *vir a*
formar uma união, o que é outra pergunta. O texto não diz por que esse é um
outcome de estabilidade conjugal. Justificar ou reapresentar como teste
placebo (se for placebo, dizer isso antes de ver o resultado).

### 11. [MINOR] Compliers "3% da amostra"

O primeiro estágio de 3 pontos percentuais da especificação principal
vale para as famílias com primeiro filho menino; dizer "3% da amostra"
generaliza para todas. Escrever "cerca de 3% das famílias com primeiro
filho menino".

### 12. [MINOR] "Versão robusta equivalente" do teste de sobreidentificação

O teste usado (coeficiente de FF como controle no IV com MM) é um teste de
exclusão de FF *condicional à validade de MM*, não um Hansen J. A palavra
"equivalente" é forte demais: dizer "versão robusta, análoga ao teste de
Sargan no caso com uma endógena e dois instrumentos" e explicar que ela
pressupõe que MM é válido.

---

## As 3 críticas mais importantes (para a Resposta ao parecerista)

1. **[FATAL] Seleção pela guarda dos filhos (item 1).** Instrumento,
   endógena e entrada na amostra dependem dos filhos que moram com a mãe, e
   isso depende do sexo dos filhos e da separação. Pode produzir sozinho o
   nulo da especificação principal. Correção: filtro filhos nascidos vivos
   = filhos no domicílio, teste de seleção e robustez com mães que moram
   como filhas.
2. **[MAJOR] Medida da endógena e cronologia (item 2).** "Primeiros
   filhos" são os mais velhos presentes e há filhos de parceiros
   diferentes; a dissolução pode preceder o terceiro filho. Correção:
   robustez só com filhos do casal (código 4) e o filtro do item 1.
3. **[MAJOR] Escolha da especificação principal e do outcome depois de ver
   os dados (item 3), com o balanceamento testando o contraste errado
   (item 4).** Correção: transparência sobre a cronologia, correção para
   testes múltiplos e balanceamento MM × MF.
