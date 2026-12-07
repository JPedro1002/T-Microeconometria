# Revisor 2 do inferno: artigo completo (rodada 2)

**Data:** 06/12/2026
**Alvo:** `paper/main.tex` (versão de 6 páginas, compilada em 06/12/2026, antes das correções desta rodada)
**Prompt usado (Manual de IA, "Revisor 2 do inferno"):**

> Aja como o parecerista mais rigoroso e implacavel de uma boa revista de economia. Sem elogios. Ataque sem do, no nivel de um curso introdutorio de econometria: especificacao e forma funcional; vies de variavel omitida; qualidade e adequacao dos dados; interpretacao dos coeficientes; inferencia (hetero, autocorrelacao, erros-padrao); p-hacking; generalizacao e robustez. Classifique cada falha como FATAL, MAJOR ou MINOR. Explique por que compromete o artigo e diga EXATAMENTE o que seria preciso para corrigi-la.

**Veredito:** revisão maior. Nenhuma FATAL nova; 4 MAJOR; 6 MINOR. A FATAL da rodada 1 (seleção pela guarda) foi tratada, mas a solução cria um problema novo (MAJOR 1).

---

## MAJOR

### 1. [MAJOR] A amostra principal condiciona em uma variável que pode ser afetada pelo instrumento

**Por que compromete.** A amostra principal exige que todos os filhos nascidos vivos morem com a mãe. Mas o próprio artigo mostra (Tabela A3) que o sexo dos filhos prevê ter filho fora de casa, e ter filho fora de casa depende da separação, que é o resultado. Condicionar em "todos em casa" é condicionar em uma variável pós-tratamento: se MM e MF entram na amostra com probabilidades diferentes, e essa diferença depende da situação conjugal, a comparação MM contra MF na amostra principal deixa de ser um sorteio. O texto apresenta o filtro como solução ("resolve a ordem dos filhos") sem discutir que ele pode trocar um viés por outro.

**O que fazer.** (a) Regredir o critério de entrada (todos os filhos em casa) em dois meninos e duas meninas na amostra completa e reportar o tamanho do efeito. (b) Se o efeito for pequeno em relação à fração excluída, dizer isso e mostrar que a especificação principal dá a mesma resposta nas duas amostras (já está no Painel B). (c) Escrever a limitação no texto: o filtro troca a seleção pela guarda por uma seleção na entrada, menor, mas não nula.

### 2. [MAJOR] O intervalo de confiança é largo demais para "efeitos moderados"

**Por que compromete.** O intervalo de 95% da estimativa principal vai de −0,042 a 0,119, para uma média de 0,109. O limite superior é um aumento de 109% na probabilidade de viver sem cônjuge, ou seja, mais que o dobro. Chamar isso de "efeito moderado" (resumo, Introdução, Conclusão) subestima o quanto o desenho é pouco informativo. Com erro-padrão de 0,041, o efeito mínimo detectável (80% de poder, 5% de significância) é de cerca de 2,8 × 0,041 ≈ 0,115, isto é, o estudo só detectaria efeitos maiores que a própria média do resultado.

**O que fazer.** Trocar "moderados" por uma descrição numérica (o intervalo não descarta nem efeito nulo nem um aumento de mais que o dobro da média), reportar o efeito mínimo detectável e reescrever a conclusão como "o desenho não tem poder para detectar efeitos plausíveis", e não como "não encontramos efeito".

### 3. [MAJOR] O teste de sobreidentificação tem pouco poder e é usado como evidência

**Por que compromete.** O argumento central da Subseção 3.1 é que a rejeição "desaparece" na amostra principal, o que indicaria seleção. Mas, com erros-padrão de 0,04 em cada estimativa, o teste não distingue 0,038 de 0,102: não rejeitar não é aceitar. Parte da mudança do p-valor vem de a diferença entre as estimativas ter caído (0,151 − 0,013 = 0,138 na amostra completa contra 0,102 − 0,038 = 0,064 na principal), e parte de o teste ter pouco poder.

**O que fazer.** Dizer explicitamente que a não rejeição não prova que os instrumentos implicam o mesmo efeito, e apoiar o argumento de seleção na queda da diferença entre as estimativas, e não só no p-valor.

### 4. [MAJOR] O balanceamento falha nos dois contrastes e a explicação é só "a diferença é pequena"

**Por que compromete.** A idade ao primeiro filho difere entre MM e MF (p < 0,001) e também entre mesmo sexo e sexo misto (p = 0,005, Tabela A1). Com 600 mil observações, diferenças pequenas viram significativas, mas o artigo não diz por que essa variável, e só ela, difere. Se a idade da mãe ao primeiro filho afeta a razão de sexo ao nascer, ou se há erro na ligação mãe-filho correlacionado com o sexo, o instrumento não é um sorteio puro.

**O que fazer.** Reportar que a falha aparece nos dois contrastes, manter a estimativa sem o controle (já no Painel D) e acrescentar uma frase com as explicações possíveis (variação biológica da razão de sexo com a idade da mãe; erro de declaração da idade). Não há como resolver com os dados; a resposta honesta é a robustez mais a transparência.

---

## MINOR

5. **[MINOR] Forma funcional dos controles.** Idade da mãe e idade ao primeiro filho entram de forma linear em um modelo de probabilidade linear. *Correção:* robustez com dummies de idade, ou justificar a forma linear (o instrumento é ortogonal aos controles, então a forma funcional afeta pouco o coeficiente 2SLS).
6. **[MINOR] Nível do agrupamento.** O Censo sorteia domicílios dentro de áreas de ponderação, não de municípios. *Correção:* mencionar que o agrupamento por município é mais conservador que o desenho (municípios contêm áreas de ponderação), ou agrupar pela área de ponderação.
7. **[MINOR] Caminho dos garfos.** A amostra principal foi trocada depois do parecer da rodada 1, quando já se sabia que a troca elimina a rejeição da sobreidentificação. *Correção:* dizer na Resposta ao parecerista que a troca foi feita depois do parecer e que a amostra antiga está no Painel B (já está implícito; tornar explícito).
8. **[MINOR] Cronologia do resultado.** "Sem cônjuge" mistura mães que se separaram depois do terceiro filho com mães que nunca tiveram união estável com o pai dele. *Correção:* uma frase de limitação; o resultado "separada ou divorciada" ajuda, mas não data a separação.
9. **[MINOR] Separador decimal.** O texto usa vírgula decimal e as tabelas, ponto. *Correção:* uniformizar ou avisar nas notas.
10. **[MINOR] Validade externa.** Mães de 21 a 35 anos em 2010, responsáveis ou cônjuges, com todos os filhos em casa, e compliers que são ~3% das famílias com primeiro filho menino. *Correção:* uma frase na conclusão.

---

## As 3 críticas mais importantes desta rodada
1. Seleção na entrada da amostra principal (MAJOR 1).
2. Poder: o intervalo não descarta efeitos maiores que a média (MAJOR 2).
3. Uso do teste de sobreidentificação sem poder como evidência (MAJOR 3).
