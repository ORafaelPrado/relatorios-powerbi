# Guia de construção do dashboard

Passo a passo para montar o relatório no Power BI Desktop a partir dos arquivos deste repositório.

## 1. Importar e transformar os dados

1. Gere os arquivos de dados: `python scripts/gerar_dados.py`
2. No Power BI Desktop: **Obter dados → Texto/CSV** para os 3 CSVs e **Pasta de Trabalho do Excel** para `metas_mensais.xlsx`.
3. Em cada consulta, abra **Editor Avançado** e substitua o código pelo bloco correspondente de [`power-query/transformacoes.pq`](../power-query/transformacoes.pq) (ajuste os caminhos dos arquivos).
4. Crie uma consulta em branco para `dCalendario` com o último bloco do mesmo arquivo.
5. **Fechar e Aplicar**.

## 2. Modelo

1. Na exibição de modelo, crie as relações descritas em [`docs/modelo_dados.md`](modelo_dados.md).
2. Marque `dCalendario` como **tabela de datas** (coluna `Data`).
3. Crie as medidas de [`dax/medidas.dax`](../dax/medidas.dax) (uma a uma, ou via Tabular Editor).
4. Oculte dos relatórios as colunas-chave (`Cód. *`) e as colunas numéricas brutas da fato — o consumo deve ser via medidas.

## 3. Páginas do relatório

### Página 1 — Visão Executiva
| Visual | Campos |
|---|---|
| 4 cartões (linha superior) | `Receita Líquida`, `Pedidos`, `Ticket Médio`, `Atingimento Meta %` |
| Gráfico de colunas + linha | Eixo: `dCalendario[Ano-Mês]` · Colunas: `Receita Líquida` · Linha: `Meta Receita` |
| Gráfico de barras | `Receita Líquida` por `dProdutos[Categoria]` |
| Mapa ou barras | `Receita Líquida` por `dClientes[UF]` |
| Segmentações | `Ano`, `Região`, `Canal` |

### Página 2 — Produtos
- Matriz: `Categoria` → `Produto` nas linhas; `Receita Líquida`, `Quantidade Vendida`, `Receita YoY %` nos valores (formatação condicional no YoY).
- Treemap: receita por produto.
- Gráfico de linha: `Receita Média Móvel 3M` por mês.

### Página 3 — Clientes
- Tabela com `Rank Cliente`, `Cliente`, `Segmento`, `Receita Líquida`, `Pedidos`, `Ticket Médio`.
- Cartão: `Receita Top 5 Clientes %` (concentração de carteira).
- Barras empilhadas: receita por `Segmento` e `Canal`.

### Página 4 — Metas
- Matriz `Categoria` × mês com `Atingimento Meta %` e formatação condicional (ou a medida `Farol Meta`).
- Gráfico de linha: `Receita YTD` vs meta acumulada.

## 4. Boas práticas aplicadas

- Interações entre visuais revisadas (Formato → Editar interações).
- Tooltips com `Receita YoY %` para dar contexto sem poluir os visuais.
- Tema de cores consistente e títulos descritivos em todos os visuais.
- Segmentações sincronizadas entre as páginas 1–4.
