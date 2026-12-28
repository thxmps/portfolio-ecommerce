# Medidas DAX

O modelo tem 164 medidas, muitas só para desenhar os visuais em HTML. Separei as que fazem as contas. Todas deixam de fora os pedidos com data incompatível.

[Voltar ao projeto](../README.md)

## Vendas

Preço de tabela vezes quantidade, só dos pedidos concluídos.

```dax
Receita Bruta =
CALCULATE (
    SUMX (
        vw_fato_Vendas,
        vw_fato_Vendas[Quantidade]
            * vw_fato_Vendas[Preco_Unitario]
    ),
    vw_fato_Vendas[Status_Pedido] = "Completed",
    vw_fato_Vendas[Flag_Data_Incompativel] = "Normal"
)
```

A coluna `Desconto` vem como número inteiro (10 é 10%), por isso divido por 100.

```dax
Total Desconto =
CALCULATE (
    SUMX (
        vw_fato_Vendas,
        vw_fato_Vendas[Quantidade]
            * vw_fato_Vendas[Preco_Unitario]
            * DIVIDE ( vw_fato_Vendas[Desconto], 100, 0 )
    ),
    vw_fato_Vendas[Status_Pedido] = "Completed",
    vw_fato_Vendas[Flag_Data_Incompativel] = "Normal"
)
```

Valor gravado no pedido. É a base das porcentagens de margem.

```dax
Valor Venda Realizado =
CALCULATE (
    SUM ( vw_fato_Vendas[Valor_Venda] ),
    vw_fato_Vendas[Status_Pedido] = "Completed",
    vw_fato_Vendas[Flag_Data_Incompativel] = "Normal"
)
```

## Margem

A margem de cada pedido é calculada no SQL. As devoluções entram e puxam o total para baixo.

```dax
Margem de Contribuição =
CALCULATE (
    SUM ( vw_fato_Vendas[Margem_Contribuicao_Simulada] ),
    vw_fato_Vendas[Flag_Data_Incompativel] = "Normal"
)
```

```dax
Margem de Contribuição % sobre Venda Realizada =
DIVIDE (
    [Margem de Contribuição],
    [Valor Venda Realizado]
)
```

## Desconto

```dax
Margem % com Desconto =
CALCULATE (
    [Margem de Contribuição % sobre Venda Realizada],
    vw_fato_Vendas[Desconto] > 0
)
```

```dax
Margem % sem Desconto =
CALCULATE (
    [Margem de Contribuição % sobre Venda Realizada],
    vw_fato_Vendas[Desconto] = 0
)
```

Os R$ 133,1 mil saem deste trecho da medida `HTML P5 Resposta`. É um teto: supõe as mesmas vendas sem desconto.

```dax
VAR _vd = [Venda com Desconto]
VAR _ms = [Margem % sem Desconto]
VAR _mc = [Margem % com Desconto]
VAR _est = _vd * ( _ms - _mc )
```

## Devoluções e cancelamentos

```dax
Perda Econômica de Devoluções =
-CALCULATE (
    [Margem de Contribuição],
    vw_fato_Vendas[Status_Pedido] = "Returned"
)
```

```dax
Taxa Cancelamento % =
DIVIDE ( [Total Pedidos Cancelados], [_Pedidos Validos] )
```

## Clientes

Calculo a margem cliente a cliente e conto quem ficou abaixo de zero.

```dax
Clientes com Margem Negativa =
COUNTROWS (
    FILTER (
        CALCULATETABLE (
            VALUES ( vw_fato_Vendas[Id_Cliente] ),
            vw_fato_Vendas[Flag_Data_Incompativel] = "Normal"
        ),
        [Margem de Contribuição] < 0
    )
)
```
