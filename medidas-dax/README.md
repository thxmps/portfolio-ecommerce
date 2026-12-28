# Principais medidas DAX

O modelo tem 164 medidas. Muitas só montam o visual em HTML, então separei aqui as que fazem as contas do projeto. Todas ignoram os pedidos marcados com data incompatível (`Flag_Data_Incompativel`).

[Voltar ao projeto](../README.md)

## Quanto a loja vendeu?

**Receita Bruta** é o preço de tabela vezes a quantidade, só dos pedidos concluídos.

```dax
Receita Bruta =
CALCULATE(
    SUMX(
        vw_fato_Vendas,
        vw_fato_Vendas[Quantidade] *
        vw_fato_Vendas[Preco_Unitario]
    ),
    vw_fato_Vendas[Status_Pedido] = "Completed",
    vw_fato_Vendas[Flag_Data_Incompativel] = "Normal"
)
```

**Total Desconto** é a parte dessa receita que virou desconto. A coluna `Desconto` vem em número inteiro (10 significa 10%), por isso a divisão por 100.

```dax
Total Desconto =
CALCULATE(
    SUMX(
        vw_fato_Vendas,
        vw_fato_Vendas[Quantidade] *
        vw_fato_Vendas[Preco_Unitario] *
        DIVIDE(vw_fato_Vendas[Desconto], 100, 0)
    ),
    vw_fato_Vendas[Status_Pedido] = "Completed",
    vw_fato_Vendas[Flag_Data_Incompativel] = "Normal"
)
```

**Valor Venda Realizado** usa o valor gravado no pedido. É a base das porcentagens de margem.

```dax
Valor Venda Realizado =
CALCULATE(
    SUM(vw_fato_Vendas[Valor_Venda]),
    vw_fato_Vendas[Status_Pedido] = "Completed",
    vw_fato_Vendas[Flag_Data_Incompativel] = "Normal"
)
```

## Quanto sobrou?

**Margem de Contribuição** soma a margem simulada de cada pedido, calculada no SQL. Entram também as devoluções, que puxam o total para baixo.

```dax
Margem de Contribuição =
CALCULATE(
    SUM(vw_fato_Vendas[Margem_Contribuicao_Simulada]),
    vw_fato_Vendas[Flag_Data_Incompativel] = "Normal"
)
```

```dax
Margem de Contribuição % sobre Venda Realizada =
DIVIDE(
    [Margem de Contribuição],
    [Valor Venda Realizado]
)
```

## O desconto está custando quanto?

Duas medidas separam a margem das vendas com e sem desconto.

```dax
Margem % com Desconto =
CALCULATE([Margem de Contribuição % sobre Venda Realizada], vw_fato_Vendas[Desconto] > 0)
```

```dax
Margem % sem Desconto =
CALCULATE([Margem de Contribuição % sobre Venda Realizada], vw_fato_Vendas[Desconto] = 0)
```

A estimativa de R$ 133,1 mil nasce da diferença entre as duas, aplicada ao que foi vendido com desconto. Este trecho fica dentro da medida `HTML P5 Resposta`:

```dax
VAR _vd = [Venda com Desconto]
VAR _ms = [Margem % sem Desconto]
VAR _mc = [Margem % com Desconto]
VAR _est = _vd * (_ms - _mc)
```

É um teto: supõe que as mesmas vendas aconteceriam sem desconto.

## E as devoluções e os cancelamentos?

**Perda Econômica de Devoluções** é a margem negativa dos pedidos devolvidos, com o sinal trocado.

```dax
Perda Econômica de Devoluções =
-CALCULATE(
    [Margem de Contribuição],
    vw_fato_Vendas[Status_Pedido] = "Returned"
)
```

**Taxa Cancelamento %** divide os pedidos cancelados por todos os pedidos válidos.

```dax
Taxa Cancelamento % =
DIVIDE([Total Pedidos Cancelados], [_Pedidos Validos])
```

## Quantos clientes dão prejuízo?

A conta é feita cliente a cliente: primeiro calcula a margem de cada um, depois conta os que ficaram abaixo de zero.

```dax
Clientes com Margem Negativa =
COUNTROWS(
    FILTER(
        CALCULATETABLE(
            VALUES(vw_fato_Vendas[Id_Cliente]),
            vw_fato_Vendas[Flag_Data_Incompativel] = "Normal"
        ),
        [Margem de Contribuição] < 0
    )
)
```

## Onde cada uma aparece

| Medida | Páginas |
|---|---|
| Receita Bruta, Total Desconto, Perda Econômica de Devoluções | 1, 2, 3 e 5 |
| Valor Venda Realizado, Margem de Contribuição | 1 a 5 |
| Margem % com e sem Desconto | 2, 3 e 5 |
| Taxa Cancelamento % | 1, 3 e 5 |
| Clientes com Margem Negativa | 4 |

As páginas são desenhadas por medidas que começam com `HTML`: elas pegam os números acima e devolvem o código do visual.
