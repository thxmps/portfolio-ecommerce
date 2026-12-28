# Eficiência Comercial e Proteção de Receita — E-commerce

Dashboard executivo em **SQL Server + Power BI** que mostra onde descontos, cancelamentos e devoluções corroem a receita e a margem de contribuição estimada, e quais produtos e clientes concentram o problema.

![SQL Server](https://img.shields.io/badge/SQL%20Server-CC2927?logo=microsoftsqlserver&logoColor=white)
![Power BI](https://img.shields.io/badge/Power%20BI-F2C811?logo=powerbi&logoColor=black)
![DAX](https://img.shields.io/badge/DAX-164%20medidas-0F2A43)
![PBIP](https://img.shields.io/badge/formato-PBIP%20%2F%20TMDL-1F7A8C)

<div align="center">

[![Ver dashboard interativo](https://img.shields.io/badge/%E2%96%B6%20VER%20DASHBOARD%20INTERATIVO-0F2A43?style=for-the-badge&logo=powerbi&logoColor=F2C811)](https://app.powerbi.com/view?r=eyJrIjoiY2M5MDQ5OTgtNTRjZS00NWQ5LTgzMjAtMTA2YmVhNDYzN2EyIiwidCI6IjY1OWNlMmI4LTA3MTQtNDE5OC04YzM4LWRjOWI2MGFhYmI1NyJ9)

</div>

[![Capa do dashboard](docs/img/capa.png)](https://app.powerbi.com/view?r=eyJrIjoiY2M5MDQ5OTgtNTRjZS00NWQ5LTgzMjAtMTA2YmVhNDYzN2EyIiwidCI6IjY1OWNlMmI4LTA3MTQtNDE5OC04YzM4LWRjOWI2MGFhYmI1NyJ9)

---

## Sumário
- [Pergunta de negócio](#pergunta-de-negócio)
- [Resposta em 30 segundos](#resposta-em-30-segundos)
- [Onde a margem se perde](#onde-a-margem-se-perde)
- [O que eu faria](#o-que-eu-faria)
- [O que os dados não permitem afirmar](#o-que-os-dados-não-permitem-afirmar)
- [O dashboard](#o-dashboard)
- [Camada SQL](#camada-sql)
- [Arquitetura e modelagem](#arquitetura-e-modelagem)
- [Premissas financeiras (dados simulados)](#premissas-financeiras-dados-simulados)
- [Decisões técnicas](#decisões-técnicas)
- [Limitações](#limitações)

---

## Pergunta de negócio

> "O faturamento subiu, mas a margem não acompanhou. Acho que estamos dando desconto demais, e o financeiro reclamou de devolução também. Consegue ver quanto isso está custando e onde está o problema? Quero levar na reunião de diretoria."

Cenário de treino. Período: 2024 a junho de 2026.

## Resposta em 30 segundos

**Em 2025 a margem acompanhou o faturamento. Em 2026 ela começou a cair.**

**Total do período:** venda realizada de R$ 2,28 mi e margem de contribuição estimada de R$ 372,3 mil (16,3%).

| Comparação | Venda realizada | Margem de contribuição | Desconto |
|---|---|---|---|
| 2025 x 2024 | +65,3% (R$ 673 mil → R$ 1,11 mi) | 16,4% → 16,5% | 7,50% → 7,55% |
| jan–jun 2026 x jan–jun 2025 | −1,4% (R$ 500 mil → R$ 493 mil) | 16,5% → 15,9% | 7,49% → 7,82% |

## Onde a margem se perde

**O desconto é o principal ponto.** Quanto maior o desconto, menor a margem:

| Desconto | 0% | 5% | 10% | 15% | 20% | 30% |
|---|---|---|---|---|---|---|
| Margem | 22,2% | 18,6% | 14,2% | 9,4% | 4,8% | **−8,8%** |

Depois vêm os cancelamentos (R$ 130,7 mil de receita que não aconteceu) e as devoluções (R$ 41,5 mil de margem).

## O que eu faria

1. **Suspender o desconto de 30%**, que vende com prejuízo.
2. **Testar um limite para 15% e 20%** em uma categoria, acompanhando volume e margem em reais. Essas faixas ainda dão margem positiva: cortar sem testar pode custar vendas.
3. **Passar a registrar o motivo** de cancelamentos e devoluções. Hoje a base não informa.
4. **Rever preço e custo** de Desk Lamp e Tablet. O Monitor é o único com margem negativa, mas o valor é pequeno (−R$ 195).

## O que os dados não permitem afirmar

- Os R$ 133,1 mil de margem perdida com desconto supõem que as mesmas vendas aconteceriam sem desconto. É um teto, não um ganho garantido.
- Custos e despesas são **simulados**: a margem é uma estimativa, não lucro.
- Só entram pedidos com `Flag_Data_Incompativel = "Normal"`.

## O dashboard

Cinco páginas com visuais em **HTML Content** gerados por DAX, menu de navegação, filtros e comparação com o período anterior.

<br>

<div align="center">

![Página 01](https://img.shields.io/badge/P%C3%81GINA-01-0F2A43?style=for-the-badge)

### Vazamento de Receita

**Quanto da receita se perde entre a venda e o resultado?**

`Impacto das devoluções` · `Cancelados e devolvidos por mês` · `Categorias e segmentos`

</div>

![Vazamento de Receita](docs/img/p1_png.png)

<br>

---

<br>

<div align="center">

![Página 02](https://img.shields.io/badge/P%C3%81GINA-02-0F2A43?style=for-the-badge)

### Eficiência dos Descontos

**Quanto o desconto reduz a margem?**

`Margem por desconto` · `Com e sem desconto por categoria` · `Margem por trimestre`

</div>

![Eficiência dos Descontos](docs/img/p2_png.png)

<br>

---

<br>

<div align="center">

![Página 03](https://img.shields.io/badge/P%C3%81GINA-03-0F2A43?style=for-the-badge)

### Produtos e Categorias

**Quais produtos e categorias contribuem pouco?**

`Margem por produto` · `Rendimento por categoria` · `Perdas com devoluções`

</div>

![Produtos e Categorias](docs/img/p3_png.png)

<br>

---

<br>

<div align="center">

![Página 04](https://img.shields.io/badge/P%C3%81GINA-04-0F2A43?style=for-the-badge)

### Clientes e Segmentos

**Quais clientes faturam muito e contribuem pouco?**

`Margem por comportamento de compra` · `Margem por segmento` · `Quem sustenta e quem drena a margem`

</div>

![Clientes e Segmentos](docs/img/p4_png.png)

<br>

---

<br>

<div align="center">

![Página 05](https://img.shields.io/badge/P%C3%81GINA-05-0F2A43?style=for-the-badge)

### Resposta Final

**Onde a diretoria deve agir?**

`Resposta direta` · `Onde o dinheiro fica na mesa` · `Prioridades para decisão`

</div>

![Resposta Final](docs/img/p5_png.png)

<br>

---

### Resumo executivo
Da P1 à P4, o botão **Resumo executivo ›** abre um painel com a leitura da página em 30 segundos:

- **A resposta desta página:** uma frase que responde à pergunta da página.
- **O que os gráficos mostram:** três achados com o número principal.
- **Pontos para decisão:** duas ações sugeridas.

O texto não é fixo nem gerado por IA: são regras em DAX que seguem os filtros da página, então números e conclusões mudam com o filtro.

## Camada SQL

Antes do Power BI, os dados passaram por quatro etapas no SQL Server:

1. **Validação:** contagem de quantidades e valores zerados ou negativos, pedidos anteriores ao cadastro do cliente e idades fora do normal.
2. **Tratamento:** criação de `dbo.Vendas_Tratadas`, sem registros inválidos e com a coluna `Flag_Data_Incompativel`.
3. **Views para o Power BI:** dimensões de clientes e produtos e fato de vendas, com nomes de colunas em português.
4. **Camada financeira simulada:** `vw_Rentabilidade_Pedido_Simulada` calcula custos, despesas e margem por pedido; `vw_fato_Financeiro_Simulado` entrega esses campos ao Power BI, que os junta à fato pelo `Id_Pedido`.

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

## Arquitetura e modelagem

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

- **Esquema estrela:** fato `vw_fato_Vendas` + dimensões de clientes, produtos e calendário.
- **Tabela `_Medidas`** organizada em pastas por tema e por página.
- **PBIP/TMDL:** modelo e relatório em texto, versionáveis no Git.

![Modelo de dados](docs/img/modelo.png)

## Premissas financeiras (dados simulados)

> ℹ️ **Uso de IA:** os dados financeiros simulados (custos, despesas, reembolsos e margem) e os scripts SQL que os geram e calculam foram criados com apoio de IA. A base comercial original não foi alterada por esse processo.

A base não tem custos reais nem valores reembolsados. Para estimar a margem, foram simulados:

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

## Decisões técnicas

- `Valor_Venda` e `Valor_Pedido` eram idênticos na origem: tratados como **uma** receita.
- Pedidos com data incompatível com o cadastro ficam fora das taxas.
- Cancelamento é receita não realizada; devolução é venda reembolsada com custo econômico.
- Eficiência do desconto = aumento de volume obtido ÷ aumento necessário para compensar o desconto.

## Limitações

- Custos e despesas são **simulados com apoio de IA**: a margem é uma estimativa, não lucro.
- Não inclui despesas fixas, tributos e outros custos operacionais.
- `Cidade` é a cidade do cliente, não o local de entrega.

---

**Autor:** Thompson
