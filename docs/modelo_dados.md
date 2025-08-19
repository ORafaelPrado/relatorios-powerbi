# Modelo de dados — Star Schema

## Diagrama

```
                    ┌──────────────┐
                    │  dCalendario │
                    │  Data (PK)   │
                    └──────┬───────┘
                           │ 1:N (Data / Início do Mês)
        ┌──────────────┐   │   ┌──────────────┐
        │  dProdutos   │   │   │  dClientes   │
        │ Cód. Produto ├─┐ │ ┌─┤ Cód. Cliente │
        └──────┬───────┘ │ │ │ └──────────────┘
               │ 1:N     ▼ ▼ ▼ 1:N
               │      ┌────────────┐
               │      │  fVendas   │  fato no grão: 1 linha = 1 item vendido
               │      └────────────┘
               │ (via Categoria)
               ▼      ┌────────────┐
                      │   fMetas   │  fato no grão: mês x categoria
                      └────────────┘
```

## Tabelas

| Tabela | Tipo | Grão | Origem |
|---|---|---|---|
| `fVendas` | Fato | 1 linha por item vendido | `vendas_2024_2025.csv` |
| `fMetas` | Fato | 1 linha por mês × categoria | `metas_mensais.xlsx` (unpivot no PQ) |
| `dProdutos` | Dimensão | 1 linha por produto | `dim_produtos.csv` |
| `dClientes` | Dimensão | 1 linha por cliente | `dim_clientes.csv` |
| `dCalendario` | Dimensão | 1 linha por dia | gerada em M |

## Relações

| De | Para | Cardinalidade | Observação |
|---|---|---|---|
| `fVendas[Cód. Produto]` | `dProdutos[Cód. Produto]` | N:1 | filtro único sentido |
| `fVendas[Cód. Cliente]` | `dClientes[Cód. Cliente]` | N:1 | |
| `fVendas[Data]` | `dCalendario[Data]` | N:1 | `dCalendario` marcada como tabela de datas |
| `fMetas[Mês]` | `dCalendario[Data]` | N:1 | meta lançada no 1º dia do mês |
| `fMetas[Categoria]` | `dProdutos[Categoria]` | N:N | usada apenas para comparar meta × realizado por categoria |

## Decisões de modelagem

1. **Star schema** em vez de tabela única: dimensões reutilizadas pelos dois fatos (vendas e metas) e medidas mais simples.
2. **Tabela calendário dedicada** (gerada em M): habilita inteligência de tempo (`TOTALYTD`, `SAMEPERIODLASTYEAR`) e permite análises por mês sem depender da hierarquia automática.
3. **Metas em formato longo** (unpivot no Power Query): a planilha chega "larga" (uma coluna por mês); no modelo, formato longo permite relação limpa com o calendário.
4. **Coluna calculada de receita criada no Power Query**, não em DAX: valor materializado na carga, sem custo em tempo de consulta.
5. **Nomenclatura `f`/`d`** (fato/dimensão): facilita leitura do modelo e das medidas.
