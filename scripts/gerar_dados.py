"""
Gera as fontes de dados do relatório Power BI:

- data/vendas_2024_2025.csv ..... fato de vendas (com sujeira proposital
  para demonstrar o tratamento no Power Query)
- data/dim_produtos.csv ......... dimensão de produtos
- data/dim_clientes.csv ......... dimensão de clientes
- data/metas_mensais.xlsx ....... metas de receita por mês/categoria (XLSX)

Requer: pandas, openpyxl
"""

import random
from datetime import date, timedelta
from pathlib import Path

import pandas as pd

random.seed(42)

DATA_DIR = Path(__file__).resolve().parents[1] / "data"
DATA_DIR.mkdir(parents=True, exist_ok=True)

PRODUTOS = [
    (1, "Capacete de Segurança Classe B", "Proteção da Cabeça", 28.90),
    (2, "Luva de Vaqueta Petroleira", "Proteção das Mãos", 15.50),
    (3, "Óculos de Proteção Incolor", "Proteção dos Olhos", 9.90),
    (4, "Protetor Auricular Plug Silicone", "Proteção Auditiva", 3.20),
    (5, "Botina de Segurança Bico PVC", "Proteção dos Pés", 89.90),
    (6, "Respirador PFF2 com Válvula", "Proteção Respiratória", 4.75),
    (7, "Cinto de Segurança Paraquedista", "Proteção contra Quedas", 189.00),
    (8, "Avental de Raspa de Couro", "Proteção do Tronco", 32.40),
    (9, "Máscara de Solda Automática", "Proteção Facial", 145.00),
    (10, "Creme Protetor para Pele Grupo 2", "Proteção da Pele", 18.60),
]

CLIENTES = [
    (101, "Construtora Horizonte Ltda", "Construção Civil", "SP", "Sudeste"),
    (102, "Metalúrgica Vale do Aço S/A", "Indústria", "MG", "Sudeste"),
    (103, "Agropecuária Campo Verde", "Agronegócio", "GO", "Centro-Oeste"),
    (104, "Transportadora Rota Sul", "Logística", "RS", "Sul"),
    (105, "Frigorífico Boi Bravo", "Alimentício", "MT", "Centro-Oeste"),
    (106, "Mineradora Serra Alta", "Mineração", "PA", "Norte"),
    (107, "Química Industrial Nordeste", "Indústria", "BA", "Nordeste"),
    (108, "Usina Cana Doce", "Agronegócio", "SP", "Sudeste"),
    (109, "Estaleiro Porto Seguro", "Naval", "RJ", "Sudeste"),
    (110, "Energia Eólica dos Ventos", "Energia", "CE", "Nordeste"),
    (111, "Serralheria Ferro Forte", "Indústria", "PR", "Sul"),
    (112, "Hospital Santa Clara", "Saúde", "SP", "Sudeste"),
]

VENDEDORES = ["Carlos Silva", "Ana Souza", "Roberto Lima", "Fernanda Costa", "Paulo Mendes"]
CANAIS = ["Televendas", "E-commerce", "Representante"]


def gerar_fato_vendas() -> None:
    inicio = date(2024, 1, 1)
    linhas = []
    for id_venda in range(1, 2501):
        dia = random.randint(0, 729)
        # sazonalidade: reforço no fim de cada ano
        if random.random() < 0.20:
            dia = random.choice([random.randint(300, 364), random.randint(665, 729)])
        data_venda = inicio + timedelta(days=dia)
        produto = random.choice(PRODUTOS)
        cliente = random.choice(CLIENTES)
        quantidade = random.randint(1, 120)
        desconto = random.choice([0, 0, 0, 5, 10, 15])

        # sujeira proposital tratada no Power Query:
        vendedor = random.choice(VENDEDORES)
        if random.random() < 0.10:
            vendedor = "  " + vendedor.upper() + "  "   # espaços + caixa alta
        canal = random.choice(CANAIS)
        if random.random() < 0.08:
            canal = canal.lower()                        # caixa inconsistente

        linhas.append({
            "ID Venda": id_venda,
            "Data": data_venda.strftime("%d/%m/%Y"),     # data em texto pt-BR
            "Cód. Produto": produto[0],
            "Cód. Cliente": cliente[0],
            "Quantidade": quantidade,
            "Preço Unitário": f"{produto[3]:.2f}".replace(".", ","),  # vírgula decimal
            "Desconto %": desconto,
            "Vendedor": vendedor,
            "Canal": canal,
        })

    df = pd.DataFrame(linhas)
    df.to_csv(DATA_DIR / "vendas_2024_2025.csv", index=False, sep=";", encoding="utf-8-sig")


def gerar_dimensoes() -> None:
    pd.DataFrame(
        PRODUTOS, columns=["Cód. Produto", "Produto", "Categoria", "Preço Tabela"]
    ).to_csv(DATA_DIR / "dim_produtos.csv", index=False, sep=";", encoding="utf-8-sig")

    pd.DataFrame(
        CLIENTES, columns=["Cód. Cliente", "Cliente", "Segmento", "UF", "Região"]
    ).to_csv(DATA_DIR / "dim_clientes.csv", index=False, sep=";", encoding="utf-8-sig")


def gerar_metas_xlsx() -> None:
    """Metas mensais por categoria em formato 'largo' (colunas = meses),
    como planilhas de negócio costumam chegar — o Power Query faz o unpivot."""
    categorias = sorted({p[2] for p in PRODUTOS})
    meses = pd.date_range("2024-01-01", "2025-12-01", freq="MS")

    linhas = []
    for categoria in categorias:
        base = random.randint(8000, 40000)
        linha = {"Categoria": categoria}
        for mes in meses:
            fator = 1 + 0.25 * (mes.month >= 10)  # meta maior no fim do ano
            linha[mes.strftime("%m/%Y")] = round(base * fator * random.uniform(0.9, 1.15), 2)
        linhas.append(linha)

    df = pd.DataFrame(linhas)
    with pd.ExcelWriter(DATA_DIR / "metas_mensais.xlsx", engine="openpyxl") as writer:
        df.to_excel(writer, sheet_name="Metas", index=False)


if __name__ == "__main__":
    gerar_fato_vendas()
    gerar_dimensoes()
    gerar_metas_xlsx()
    print(f"Arquivos gerados em: {DATA_DIR}")
