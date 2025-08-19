# Relatórios no Power BI — Vendas de EPIs

Desenvolvimento de dashboard interativo no Power BI a partir de arquivos **CSV** e **XLSX**, cobrindo tratamento, normalização, modelagem e visualização de dados.

## O que o projeto demonstra

| Etapa | Onde está |
|---|---|
| Fontes CSV + XLSX com problemas reais (datas pt-BR em texto, vírgula decimal, espaços/caixa inconsistente, planilha "larga" de metas) | [data/](data/) — gerados por [scripts/gerar_dados.py](scripts/gerar_dados.py) |
| Tratamento e normalização no **Power Query (M)**: tipagem com cultura pt-BR, `Text.Proper`/`Text.Trim`, filtro de linhas inválidas, **unpivot** das metas, tabela calendário em M | [power-query/transformacoes.pq](power-query/transformacoes.pq) |
| Modelagem em **star schema** (2 fatos, 3 dimensões) | [docs/modelo_dados.md](docs/modelo_dados.md) |
| 15+ medidas **DAX**: receita, ticket médio, YTD, YoY, média móvel, atingimento de meta com farol, ranking e concentração de clientes | [dax/medidas.dax](dax/medidas.dax) |
| Layout do dashboard (4 páginas: Executiva, Produtos, Clientes, Metas) | [docs/instrucoes_dashboard.md](docs/instrucoes_dashboard.md) |

## Como reproduzir

```bash
pip install pandas openpyxl
python scripts/gerar_dados.py    # gera os CSVs e o XLSX em data/
```

Depois siga o passo a passo de [docs/instrucoes_dashboard.md](docs/instrucoes_dashboard.md) no Power BI Desktop.

> O arquivo `.pbix` não é versionado neste repositório; todo o conteúdo dele (consultas M, modelo e medidas DAX) está versionado em texto, que é a parte revisável do trabalho.

## Estrutura

```
├── data/                     # fontes CSV/XLSX (geradas)
├── scripts/gerar_dados.py    # gerador das fontes
├── power-query/              # transformações M (uma consulta por bloco)
├── dax/medidas.dax           # medidas do modelo
└── docs/
    ├── modelo_dados.md       # star schema e decisões de modelagem
    └── instrucoes_dashboard.md
```
