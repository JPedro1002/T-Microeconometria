# Reflexão sobre o uso de IA (Questão 5)

## Onde a IA errou

- Usou o teste de Sargan do `fixest`, que com peso amostral deu estatística negativa e p-valor 1. Trocamos por um teste robusto (coeficiente de duas meninas na especificação com dois meninos). O R² de 0,89 do 2SLS também era coisa do pacote e saiu das tabelas.
- Deu um exemplo errado de *defier* (a família que desiste de tentar menina é *never-taker*) e não disse para que lado as ameaças à exclusão viesam o beta. Corrigimos no prompt 4.
- Sugeriu usar só filhos "do casal" (código 4), mas mãe sem cônjuge não tem filho com esse código. Usamos a exclusão das famílias recompostas.
- Escreveu que o intervalo "não descarta efeitos moderados", quando o limite superior passa do dobro da média.
- Colocou filtros que não estavam no brief: idade ao 1º filho de pelo menos 15 anos e exclusão de gêmeos no 2º parto. Tivemos que entender e justificar cada um (com gêmeos no 2º parto o terceiro filho não depende do sexo dos dois primeiros; idade abaixo de 15 indica uma ligação mãe-filho implausível no domicílio).
- Na parte prática, quebrou barras invertidas do LaTeX e errou o formato do prompts.md duas vezes.

## O que os críticos pegaram

- **/brutal-reviewer (estratégia):** a FATAL foi a seleção pela guarda dos filhos, e o teste confirmou que o sexo dos filhos prevê filho fora de casa. Também apontou o balanceamento no contraste errado e a especificação escolhida depois de ver os dados.
- **Revisor 2 (artigo):** a nova amostra condiciona numa variável afetada pelo instrumento, o desenho não tem poder para efeitos menores que a média e o teste de sobreidentificação estava sendo usado como prova.
- **/brutal-reviewer (final):** nenhuma FATAL aberta.

## Como escolhemos entre sugestões conflitantes

- **Amostra:** um crítico pedia para tirar as mães com filho fora de casa e o outro avisou que isso também seleciona. Ficamos com todos os filhos em casa, como Angrist e Evans, porque o efeito do instrumento na entrada é pequeno, e pusemos a amostra antiga na robustez. As duas dão a mesma conclusão.
- **Especificação:** dois meninos continua como principal porque não depende de duas meninas valer a exclusão; as três aparecem lado a lado.
- **Idade ao 1º filho desbalanceada:** reportamos com e sem esse controle.
- **Mães que moram como filhas:** ficaram como limitação, porque reconstruir o domicílio não cabia no prazo.
