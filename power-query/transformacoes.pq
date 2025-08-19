// ============================================================
// Transformações Power Query (linguagem M)
// Cole cada bloco no Editor Avançado da consulta correspondente.
// ============================================================


// ------------------------------------------------------------
// Consulta: fVendas
// Fonte: data/vendas_2024_2025.csv
// Tratamentos: tipos, data pt-BR, vírgula decimal, TRIM/caixa
// em Vendedor e Canal, coluna calculada de receita.
// ------------------------------------------------------------
let
    Fonte = Csv.Document(
        File.Contents("C:\Projetos\relatorios-powerbi\data\vendas_2024_2025.csv"),
        [Delimiter = ";", Encoding = 65001]
    ),
    Cabecalho = Table.PromoteHeaders(Fonte, [PromoteAllScalars = true]),

    // data em texto dd/mm/aaaa -> tipo Date usando cultura pt-BR
    DataTipada = Table.TransformColumnTypes(
        Cabecalho,
        {{"Data", type date}},
        "pt-BR"
    ),

    // preço com vírgula decimal -> tipo número (cultura pt-BR)
    PrecoTipado = Table.TransformColumnTypes(
        DataTipada,
        {{"Preço Unitário", type number}},
        "pt-BR"
    ),

    TiposRestantes = Table.TransformColumnTypes(
        PrecoTipado,
        {
            {"ID Venda", Int64.Type},
            {"Cód. Produto", Int64.Type},
            {"Cód. Cliente", Int64.Type},
            {"Quantidade", Int64.Type},
            {"Desconto %", Int64.Type}
        }
    ),

    // normalização de texto: remove espaços e padroniza capitalização
    VendedorLimpo = Table.TransformColumns(
        TiposRestantes,
        {{"Vendedor", each Text.Proper(Text.Trim(_)), type text}}
    ),
    CanalLimpo = Table.TransformColumns(
        VendedorLimpo,
        {{"Canal", each Text.Proper(Text.Trim(_)), type text}}
    ),

    // regra de negócio: receita líquida da linha
    ReceitaLiquida = Table.AddColumn(
        CanalLimpo,
        "Receita Líquida",
        each [Quantidade] * [#"Preço Unitário"] * (1 - [#"Desconto %"] / 100),
        Currency.Type
    ),

    // qualidade: descarta linhas sem chave ou com quantidade inválida
    Validas = Table.SelectRows(
        ReceitaLiquida,
        each [#"Cód. Produto"] <> null and [#"Cód. Cliente"] <> null and [Quantidade] > 0
    )
in
    Validas


// ------------------------------------------------------------
// Consulta: dProdutos
// ------------------------------------------------------------
let
    Fonte = Csv.Document(
        File.Contents("C:\Projetos\relatorios-powerbi\data\dim_produtos.csv"),
        [Delimiter = ";", Encoding = 65001]
    ),
    Cabecalho = Table.PromoteHeaders(Fonte, [PromoteAllScalars = true]),
    Tipos = Table.TransformColumnTypes(
        Cabecalho,
        {{"Cód. Produto", Int64.Type}, {"Produto", type text}, {"Categoria", type text}},
        "pt-BR"
    ),
    PrecoTabela = Table.TransformColumnTypes(Tipos, {{"Preço Tabela", type number}}, "pt-BR")
in
    PrecoTabela


// ------------------------------------------------------------
// Consulta: dClientes
// ------------------------------------------------------------
let
    Fonte = Csv.Document(
        File.Contents("C:\Projetos\relatorios-powerbi\data\dim_clientes.csv"),
        [Delimiter = ";", Encoding = 65001]
    ),
    Cabecalho = Table.PromoteHeaders(Fonte, [PromoteAllScalars = true]),
    Tipos = Table.TransformColumnTypes(
        Cabecalho,
        {
            {"Cód. Cliente", Int64.Type}, {"Cliente", type text},
            {"Segmento", type text}, {"UF", type text}, {"Região", type text}
        }
    )
in
    Tipos


// ------------------------------------------------------------
// Consulta: fMetas
// Fonte: data/metas_mensais.xlsx (formato largo: 1 coluna por mês)
// Tratamento principal: UNPIVOT das colunas de mês -> formato longo
// ------------------------------------------------------------
let
    Fonte = Excel.Workbook(
        File.Contents("C:\Projetos\relatorios-powerbi\data\metas_mensais.xlsx"),
        null, true
    ),
    Planilha = Fonte{[Item = "Metas", Kind = "Sheet"]}[Data],
    Cabecalho = Table.PromoteHeaders(Planilha, [PromoteAllScalars = true]),

    // transforma as colunas 01/2024, 02/2024, ... em linhas (Mês, Meta)
    Unpivot = Table.UnpivotOtherColumns(
        Cabecalho, {"Categoria"}, "Mês", "Meta"
    ),

    // "01/2024" -> data 01/01/2024 (primeiro dia do mês)
    MesData = Table.TransformColumns(
        Unpivot,
        {{"Mês", each Date.FromText("01/" & _, [Culture = "pt-BR"]), type date}}
    ),
    MetaTipada = Table.TransformColumnTypes(MesData, {{"Meta", Currency.Type}})
in
    MetaTipada


// ------------------------------------------------------------
// Consulta: dCalendario
// Tabela de datas gerada em M (alternativa ao CALENDARAUTO do DAX)
// ------------------------------------------------------------
let
    DataInicial = #date(2024, 1, 1),
    DataFinal = #date(2025, 12, 31),
    Dias = Duration.Days(DataFinal - DataInicial) + 1,
    Lista = List.Dates(DataInicial, Dias, #duration(1, 0, 0, 0)),
    Tabela = Table.FromList(Lista, Splitter.SplitByNothing(), {"Data"}),
    Tipada = Table.TransformColumnTypes(Tabela, {{"Data", type date}}),
    Ano = Table.AddColumn(Tipada, "Ano", each Date.Year([Data]), Int64.Type),
    MesNum = Table.AddColumn(Ano, "Mês Nº", each Date.Month([Data]), Int64.Type),
    MesNome = Table.AddColumn(
        MesNum, "Mês",
        each Text.Proper(Date.MonthName([Data], "pt-BR")), type text
    ),
    AnoMes = Table.AddColumn(
        MesNome, "Ano-Mês",
        each Date.ToText([Data], [Format = "yyyy-MM"]), type text
    ),
    Trimestre = Table.AddColumn(
        AnoMes, "Trimestre",
        each "T" & Text.From(Date.QuarterOfYear([Data])), type text
    ),
    InicioMes = Table.AddColumn(
        Trimestre, "Início do Mês",
        each Date.StartOfMonth([Data]), type date
    )
in
    InicioMes
