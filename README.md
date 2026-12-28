# Eficiência Comercial e Proteção de Receita

Uma loja on-line vende mais, mas a diretoria acha que a margem não está vindo junto. Neste projeto eu procuro onde ela fica pelo caminho, com SQL Server e Power BI.

**Resposta:** a margem acompanhou as vendas em 2025 e começou a cair em 2026. O que mais tira margem é o desconto.

**[Abrir o dashboard interativo](https://app.powerbi.com/view?r=eyJrIjoiY2M5MDQ5OTgtNTRjZS00NWQ5LTgzMjAtMTA2YmVhNDYzN2EyIiwidCI6IjY1OWNlMmI4LTA3MTQtNDE5OC04YzM4LWRjOWI2MGFhYmI1NyJ9)**

<details>
<summary><h3>Ver as cinco páginas (clique para abrir)</h3></summary>
<br>

![Vazamento de Receita](docs/img/p1_png.png)
![Eficiência dos Descontos](docs/img/p2_png.png)
![Produtos e Categorias](docs/img/p3_png.png)
![Clientes e Segmentos](docs/img/p4_png.png)
![Resposta Final](docs/img/p5_png.png)

</details>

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

## Como fiz

No SQL Server, o caminho teve quatro passos:

1. Conferi quantidades e valores zerados ou negativos, compras anteriores ao cadastro e idades fora do normal.
2. Criei a tabela tratada `dbo.Vendas_Tratadas`, sem os registros inválidos e com uma coluna que marca as datas incompatíveis.
3. Calculei custos, despesas e margem por pedido numa camada simulada.
4. Criei as views de clientes, produtos e vendas para o Power BI.

O código está na pasta **[sql](sql)**, na ordem em que roda:

| Arquivo | O que faz |
|---|---|
| [01_validacao_e_tratamento.sql](sql/01_validacao_e_tratamento.sql) | Confere a base e cria a tabela tratada |
| [02_margem_simulada.sql](sql/02_margem_simulada.sql) | Calcula custos, despesas e margem por pedido |
| [03_views.sql](sql/03_views.sql) | Views que o Power BI lê |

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

É um esquema estrela, com a tabela de vendas no centro e clientes, produtos e calendário em volta. As contas principais estão explicadas em **[medidas-dax](medidas-dax/README.md)**.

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
