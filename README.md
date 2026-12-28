# Eficiência Comercial e Proteção de Receita

Uma loja on-line vende mais, mas a diretoria acha que a margem não está vindo junto. Neste projeto eu procuro onde ela fica pelo caminho, com SQL Server e Power BI.

**Resposta:** a margem acompanhou as vendas em 2025 e começou a cair em 2026. O que mais tira margem é o desconto.

**[Abrir o dashboard interativo](https://app.powerbi.com/view?r=eyJrIjoiY2M5MDQ5OTgtNTRjZS00NWQ5LTgzMjAtMTA2YmVhNDYzN2EyIiwidCI6IjY1OWNlMmI4LTA3MTQtNDE5OC04YzM4LWRjOWI2MGFhYmI1NyJ9)**

[![Capa do dashboard](docs/img/capa.png)](https://app.powerbi.com/view?r=eyJrIjoiY2M5MDQ5OTgtNTRjZS00NWQ5LTgzMjAtMTA2YmVhNDYzN2EyIiwidCI6IjY1OWNlMmI4LTA3MTQtNDE5OC04YzM4LWRjOWI2MGFhYmI1NyJ9)

## O pedido

É um cenário de treino, com pedidos de 2024 a junho de 2026. A diretoria pergunta:

> A margem não acompanhou as vendas. É o desconto ou a devolução? Quanto custa?

## A margem ficou mesmo para trás?

Só em parte. Em 2025 as vendas cresceram 65,3% e a margem ficou no lugar: 16,4% em 2024 e 16,5% em 2025.

O problema aparece em 2026. De janeiro a junho, contra os mesmos meses de 2025, as vendas caíram 1,4% e a margem desceu de 16,5% para 15,9%. O desconto médio subiu de 7,49% para 7,82% no mesmo período.

Em dinheiro essa queda ainda é pequena, cerca de R$ 3 mil no semestre. O que pesa é o desconto somado em todo o período.

## O desconto pesa mais que a devolução

Quanto maior o desconto, menor a margem. Com 30%, a venda dá prejuízo.

| Desconto | sem | 5% | 10% | 15% | 20% | 30% |
|---|---|---|---|---|---|---|
| Margem | 22,2% | 18,6% | 14,2% | 9,4% | 4,8% | -8,8% |

![Página de descontos](docs/img/p2_png.png)

Em dinheiro, o desconto tirou até R$ 133,1 mil de margem. As devoluções tiraram R$ 41,5 mil, ou seja, o desconto pesa 3,2 vezes mais.

Os cancelamentos somam R$ 130,7 mil, mas isso é venda que não chegou a acontecer. Por isso não coloquei na mesma conta.

Entre os produtos, Desk Lamp (6,8%) e Tablet (8,9%) ficam bem abaixo da margem média de 16,3%. O Monitor fecha no vermelho, mas por pouco: R$ 195.

## O que eu levaria para a reunião

| Ação | Quanto vale | Como saber se deu certo |
|---|---|---|
| 1. Parar o desconto de 30% | R$ 6,4 mil de prejuízo evitado | Nenhuma faixa de desconto com margem negativa |
| 2. Testar um limite para 15% e 20% em parte das vendas | Cerca de R$ 25 mil, se rendessem como o desconto de 10% sem perder volume | A margem sobe sem o volume cair no grupo testado |
| 3. Registrar o motivo de cancelamentos e devoluções | É o caminho para atacar os R$ 41,5 mil das devoluções | Todo caso com motivo preenchido |
| 4. Rever preço e custo de Desk Lamp e Tablet | Cerca de R$ 21 mil, se chegassem à margem média | Margem dos dois perto de 16,3% |

Os valores são estimativas sobre todo o período, de 2024 a junho de 2026. O desconto de 30% vem primeiro por ser o único que dá prejuízo e o mais simples de desligar, mesmo não sendo o que mais vale.

## Até onde dá para confiar

- Custos, taxas, fretes e reembolsos são simulados. A margem serve para comparar cenários, não é o lucro da loja.
- O valor do desconto é um teto, porque supõe que as mesmas vendas aconteceriam sem ele.
- Deixei de fora 13.767 dos 49.198 pedidos (28%) porque a data da compra é anterior ao cadastro do cliente. É muita coisa. Numa empresa de verdade, eu levaria isso a quem cuida do cadastro antes de fechar qualquer número.

## O dashboard

| Página | O que responde |
|---|---|
| 1. Vazamento de Receita | Quanto se perde entre a venda e o resultado? |
| 2. Eficiência dos Descontos | Quanto o desconto reduz a margem? |
| 3. Produtos e Categorias | Quais produtos contribuem pouco? |
| 4. Clientes e Segmentos | Quem compra muito e deixa pouca margem? |
| 5. Resposta Final | Onde a diretoria deve agir? |

Da página 1 à 4, o botão **Resumo executivo** abre a leitura da página em frases curtas. Elas são escritas por regras em DAX e mudam junto com os filtros.

<details>
<summary><b>Ver as cinco páginas</b></summary>
<br>

![Vazamento de Receita](docs/img/p1_png.png)
![Eficiência dos Descontos](docs/img/p2_png.png)
![Produtos e Categorias](docs/img/p3_png.png)
![Clientes e Segmentos](docs/img/p4_png.png)
![Resposta Final](docs/img/p5_png.png)

</details>

## Como fiz

No SQL Server, o caminho teve quatro passos:

1. Conferi quantidades e valores zerados ou negativos, compras anteriores ao cadastro e idades fora do normal.
2. Criei a tabela tratada `dbo.Vendas_Tratadas`, sem os registros inválidos e com uma coluna que marca as datas incompatíveis.
3. Criei as views de clientes, produtos e vendas para o Power BI.
4. Calculei custos, despesas e margem por pedido numa camada simulada.

<details>
<summary><b>Validação e tratamento</b></summary>

```sql
-- quantidade de vendas com quantity negativa ou zero
SELECT 
    COUNT(*) AS Qtd_Quantidade_Invalida 
FROM dbo.Import_Vendas 
WHERE Quantity <= 0;

-- quantidade de vendas com valor financeiro negativo ou zero
SELECT 
    COUNT(*) AS Qtd_Valores_Invalidos 
FROM dbo.Import_Vendas 
WHERE Sales <= 0 OR OrderValue <= 0;

-- pedidos feitos antes da data de cadastro do cliente
SELECT 
    COUNT(*) AS Qtd_Data_Incompativel 
FROM dbo.Import_Vendas 
WHERE OrderDate < SignupDate;

-- idades fora do alcance normal (< 12 ou > 100)
SELECT 
    COUNT(*) AS Qtd_Idade_Anormal 
FROM dbo.Import_Vendas 
WHERE Age < 12 OR Age > 100;

-- tabela limpa e tratada para visualização
SELECT 
    OrderID,
    CustomerID,
    OrderDate,
    ProductID,
    Quantity,
    Discount,
    PaymentMethod,
    Status,
    Age,
    City,
    SignupDate,
    CustomerSegment,
    ProductName,
    Category,
    UnitPrice,
    Sales,
    OrderValue,
    -- coluna auxiliar para sinalizar inconsistência de data
    CASE 
        WHEN OrderDate < SignupDate THEN 'Compra antes de Cadastro'
        ELSE 'Normal'
    END AS Flag_Data_Incompativel
INTO dbo.Vendas_Tratadas
FROM dbo.Import_Vendas
WHERE Quantity > 0 
  AND Sales > 0 
  AND OrderValue > 0;
```
</details>

<details>
<summary><b>Views para o Power BI</b></summary>

```sql
CREATE VIEW dbo.vw_dim_Clientes AS
SELECT DISTINCT
    CustomerID AS Id_Cliente,
    Age AS Idade,
    City AS Cidade,
    SignupDate AS Data_Cadastro,
    CustomerSegment AS Segmento_Cliente
FROM dbo.Vendas_Tratadas;

CREATE VIEW dbo.vw_dim_Produtos AS
SELECT DISTINCT
    ProductID AS Id_Produto,
    ProductName AS Nome_Produto,
    Category AS Categoria_Produto,
    ROUND(UnitPrice, 2) AS Preco_Unitario
FROM dbo.Vendas_Tratadas;

CREATE VIEW dbo.vw_fato_Vendas AS
SELECT 
    OrderID AS Id_Pedido,
    CustomerID AS Id_Cliente,
    ProductID AS Id_Produto,
    OrderDate AS Data_Pedido,
    Quantity AS Quantidade,
    ROUND(Discount, 2) AS Desconto,
    ROUND(UnitPrice, 2) AS Preco_Unitario,
    ROUND(Sales, 2) AS Valor_Venda,
    ROUND(OrderValue, 2) AS Valor_Pedido,
    PaymentMethod AS Metodo_Pagamento,
    Status AS Status_Pedido,
    Flag_Data_Incompativel
FROM dbo.Vendas_Tratadas;

CREATE VIEW dbo.vw_fato_Financeiro_Simulado AS
SELECT
    Id_Pedido,
    Custo_Total_Produtos_Simulado,
    Custo_Produto_Nao_Recuperado,
    Valor_Taxa_Pagamento,
    Valor_Comissao,
    Valor_Frete_Absorvido_Empresa,
    Valor_Embalagem,
    Valor_Logistica_Reversa,
    Total_Despesas_Variaveis_Simuladas,
    Margem_Contribuicao_Simulada
FROM dbo.vw_Rentabilidade_Pedido_Simulada;
```
</details>

<details>
<summary><b>Custos, despesas e margem simulados</b></summary>

```sql
CREATE VIEW dbo.vw_Rentabilidade_Pedido_Simulada AS

WITH Base AS (
    SELECT
        f.OrderID,
        f.CustomerID,
        f.ProductID,
        f.OrderDate,
        f.Quantity,
        CAST(f.Discount AS DECIMAL(9,4)) AS Percentual_Desconto,
        CAST(f.Sales AS DECIMAL(18,2)) AS Valor_Pedido_Registrado,
        f.Status,
        f.Flag_Data_Incompativel,

        CAST(ROUND(
            CAST(f.Quantity AS DECIMAL(18,4))
            * CAST(p.UnitPrice AS DECIMAL(18,4)), 2
        ) AS DECIMAL(18,2)) AS Valor_Total_Preco_Tabela,

        CAST(ROUND(
            CAST(f.Quantity AS DECIMAL(18,4))
            * CAST(p.UnitPrice AS DECIMAL(18,4))
            * CAST(f.Discount AS DECIMAL(9,4)) / 100, 2
        ) AS DECIMAL(18,2)) AS Valor_Desconto_Teorico,

        c.Custo_Unitario AS Custo_Unitario_Simulado,

        CAST(ROUND(
            CAST(f.Quantity AS DECIMAL(18,4))
            * c.Custo_Unitario, 2
        ) AS DECIMAL(18,2)) AS Custo_Total_Produtos_Simulado,

        e.Percentual_Taxa_Pagamento,
        e.Valor_Taxa_Pagamento,
        e.Percentual_Comissao,
        e.Valor_Comissao,

        e.Valor_Frete_Total_Estimado,
        e.Valor_Frete_Cobrado_Cliente,
        e.Valor_Frete_Envio AS Valor_Frete_Absorvido_Empresa,

        e.Valor_Embalagem,
        e.Valor_Logistica_Reversa,

        r.Data_Reembolso,
        r.Valor_Reembolsado AS Valor_Reembolso_Simulado,
        r.Produto_Reintegrado AS Produto_Reintegrado_Ao_Estoque,

        COALESCE(
            r.Percentual_Recuperacao_Custo, 0
        ) AS Percentual_Recuperacao_Custo

    FROM dbo.fato_Vendas AS f

    INNER JOIN dbo.dim_Produtos AS p
        ON f.ProductID = p.ProductID

    LEFT JOIN dbo.Despesas_Pedido_Simuladas AS e
        ON f.OrderID = e.Id_Pedido

    LEFT JOIN dbo.Reembolsos_Simulados AS r
        ON f.OrderID = r.Id_Pedido

    OUTER APPLY (
        SELECT TOP (1)
            cp.Custo_Unitario
        FROM dbo.Custo_Produtos_Simulado AS cp
        WHERE cp.Id_Produto = f.ProductID
          AND CAST(f.OrderDate AS DATE) >= cp.Data_Inicio
          AND (
              cp.Data_Fim IS NULL
              OR CAST(f.OrderDate AS DATE) <= cp.Data_Fim
          )
        ORDER BY cp.Data_Inicio DESC
    ) AS c
),

Calculos AS (
    SELECT
        *,

        CASE
            WHEN Status = 'Completed'
                THEN Valor_Total_Preco_Tabela
                     - Valor_Pedido_Registrado
            ELSE 0
        END AS Valor_Reducao_Registrada,

        CAST(
            CASE
                WHEN Status = 'Completed'
                    THEN (Valor_Total_Preco_Tabela
                          - Valor_Pedido_Registrado)
                         - Valor_Desconto_Teorico
                ELSE 0
            END
            AS DECIMAL(18,2)
        ) AS Diferenca_Desconto_Registrado_vs_Teorico,

        CASE
            WHEN Status = 'Cancelled'
                THEN Valor_Pedido_Registrado
            ELSE 0
        END AS Valor_Pedido_Cancelado,

        CASE
            WHEN Status = 'Returned'
                THEN Valor_Pedido_Registrado
            ELSE 0
        END AS Valor_Produtos_Devolvidos,

        CASE
            WHEN Status IN ('Completed', 'Returned')
                THEN Valor_Pedido_Registrado
                     - COALESCE(Valor_Reembolso_Simulado, 0)
            ELSE 0
        END AS Valor_Venda_Apos_Reembolso,

        CAST(
            CASE
                WHEN Status = 'Cancelled' THEN 0
                WHEN Custo_Unitario_Simulado IS NULL THEN NULL
                WHEN Status = 'Completed'
                    THEN Custo_Total_Produtos_Simulado
                WHEN Status = 'Returned'
                    THEN ROUND(
                        Custo_Total_Produtos_Simulado
                        * (1 - Percentual_Recuperacao_Custo / 100.0),
                        2
                    )
                ELSE 0
            END
            AS DECIMAL(18,2)
        ) AS Custo_Produto_Nao_Recuperado,

        COALESCE(Valor_Taxa_Pagamento, 0)
        + COALESCE(Valor_Comissao, 0)
        + COALESCE(Valor_Frete_Absorvido_Empresa, 0)
        + COALESCE(Valor_Embalagem, 0)
        + COALESCE(Valor_Logistica_Reversa, 0)
        AS Total_Despesas_Variaveis_Simuladas

    FROM Base
)

SELECT
    OrderID AS Id_Pedido,
    CustomerID AS Id_Cliente,
    ProductID AS Id_Produto,
    OrderDate AS Data_Pedido,
    Quantity AS Quantidade,
    Percentual_Desconto,
    Status AS Status_Pedido,
    Flag_Data_Incompativel,

    Valor_Total_Preco_Tabela,
    Valor_Desconto_Teorico,
    Valor_Reducao_Registrada,
    Diferenca_Desconto_Registrado_vs_Teorico,
    Valor_Pedido_Registrado,
    Valor_Venda_Apos_Reembolso,
    Valor_Pedido_Cancelado,
    Valor_Produtos_Devolvidos,
    Valor_Reembolso_Simulado,

    Custo_Unitario_Simulado,
    Custo_Total_Produtos_Simulado,
    Custo_Produto_Nao_Recuperado,

    Data_Reembolso,
    Produto_Reintegrado_Ao_Estoque,
    Percentual_Recuperacao_Custo,

    Percentual_Taxa_Pagamento,
    Valor_Taxa_Pagamento,
    Percentual_Comissao,
    Valor_Comissao,

    Valor_Frete_Total_Estimado,
    Valor_Frete_Cobrado_Cliente,
    Valor_Frete_Absorvido_Empresa,
    Valor_Embalagem,
    Valor_Logistica_Reversa,

    Total_Despesas_Variaveis_Simuladas,

    CAST(
        CASE
            WHEN Status = 'Cancelled' THEN 0
            WHEN Custo_Unitario_Simulado IS NULL THEN NULL
            ELSE ROUND(
                Valor_Venda_Apos_Reembolso
                - Custo_Produto_Nao_Recuperado
                - Total_Despesas_Variaveis_Simuladas,
                2
            )
        END
        AS DECIMAL(18,2)
    ) AS Margem_Contribuicao_Simulada,

    CASE
        WHEN Custo_Unitario_Simulado IS NULL
            THEN 'Custo simulado ausente'
        ELSE 'Custo simulado disponível'
    END AS Status_Custo_Simulado

FROM Calculos;
```
</details>

### Modelo

```mermaid
flowchart LR
    A[(Base original)] --> B[dbo.Vendas_Tratadas<br/>limpeza e padronização]
    B --> C[vw_dim_Clientes]
    B --> D[vw_dim_Produtos]
    B --> E[vw_fato_Vendas]
    F[vw_Rentabilidade_Pedido_Simulada<br/>custos e despesas simulados] --> J[vw_fato_Financeiro_Simulado]
    J --> E
    C & D & E --> G[Modelo semântico<br/>Power BI · esquema estrela]
    H[dCalendario] --> G
    G --> I[Dashboard executivo]
```

É um esquema estrela, com a tabela de vendas no centro e clientes, produtos e calendário em volta. O projeto está em PBIP/TMDL, então modelo e relatório ficam em texto no Git. As contas principais estão explicadas em **[medidas-dax](medidas-dax/README.md)**.

![Modelo de dados](docs/img/modelo.png)

### Premissas da margem

> ℹ️ **Uso de IA:** os dados financeiros simulados (custos, despesas, reembolsos e margem) e os scripts SQL que os geram e calculam foram criados com apoio de IA. A base comercial original não foi alterada por esse processo.

A base não tem custos reais nem valores reembolsados. Para estimar a margem, foram usadas estas premissas:

| Item | Premissa |
|---|---|
| Custo dos produtos | 50% a 75% do preço de tabela, por produto |
| Taxa de pagamento | 2,5% (Completed e Returned) |
| Comissão | 4% (Completed) |
| Frete | 75% cobrado do cliente · 25% absorvido pela empresa |
| Devolução | Reembolso de 100% · 70% volta ao estoque, recuperando 85% do custo |
| Logística reversa | 125% do frete estimado |
| Cancelamento | Antes do envio: despesas e margem zeradas |

**Margem de Contribuição Simulada** = receita após reembolso − custo não recuperado − despesas variáveis.

Outras decisões:

- `Valor_Venda` e `Valor_Pedido` eram iguais na origem e viraram uma receita só.
- Cancelamento é receita que não aconteceu. Devolução é venda reembolsada, com custo para a loja.

---

**Autor:** Thompson

**Contato:** [tmlimawork@gmail.com](mailto:tmlimawork@gmail.com)
