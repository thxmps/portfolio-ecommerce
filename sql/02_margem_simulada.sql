-- custos, despesas e margem simulados, por pedido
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
