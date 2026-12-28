-- o que o power bi lê
CREATE VIEW dbo.vw_dim_Clientes AS
SELECT DISTINCT
    CustomerID AS Id_Cliente,
    Age AS Idade,
    City AS Cidade,
    SignupDate AS Data_Cadastro,
    CustomerSegment AS Segmento_Cliente
FROM dbo.Vendas_Tratadas;
GO

CREATE VIEW dbo.vw_dim_Produtos AS
SELECT DISTINCT
    ProductID AS Id_Produto,
    ProductName AS Nome_Produto,
    Category AS Categoria_Produto,
    ROUND(UnitPrice, 2) AS Preco_Unitario
FROM dbo.Vendas_Tratadas;
GO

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
GO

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
GO
