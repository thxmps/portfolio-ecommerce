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
