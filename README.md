# Análise de vendas Walmart | Excel, SQL e Power BI

Projeto de portfólio de Business Intelligence voltado à análise de receita, sazonalidade, feriados, desempenho por loja e associação com fatores externos.

## 1. Contexto de negócio

Como identificar padrões de faturamento e apoiar o planejamento comercial a partir de dados históricos de vendas? O projeto analisa 45 lojas, com 6.435 registros de loja/semana, entre fevereiro de 2010 e outubro de 2012. O último ano é parcial.

## 2. Principais indicadores e achados

| Indicador | Resultado |
| --- | ---: |
| Receita total | US$ 6,74 bilhões |
| Lojas ativas na base | 45 |
| Média semanal por loja | US$ 1,05 milhão |
| Lift de feriado | +7,84% |
| Média semanal em feriados | US$ 1,12 milhão |
| Média semanal em semanas regulares | US$ 1,04 milhão |

- **Sazonalidade:** dezembro apresenta picos recorrentes nos dois anos em que o mês está disponível (2010 e 2011), sugerindo atenção especial ao planejamento de fim de ano.
- **Feriados:** semanas classificadas como feriado apresentam receita média superior à das semanas regulares. O lift é uma comparação descritiva, não uma estimativa causal.
- **Lojas:** o ranking evidencia diferenças de faturamento entre unidades, úteis para investigar concentração e desempenho comercial. Receita não equivale a rentabilidade.
- **Fatores externos:** temperatura, desemprego e preço do combustível apresentam associações isoladas fracas na análise exploratória reportada. Diferenças entre lojas e padrões sazonais são hipóteses relevantes para aprofundamento; sua importância relativa não foi demonstrada por um modelo multivariado.

## 3. Arquitetura e pipeline

```mermaid
flowchart LR
    A[Walmart_Sales.csv] --> B[Excel: auditoria e conciliação]
    B --> C[SQL: agregações e camada analítica]
    C --> D[vw_walmart_dashboard]
    D --> E[Power BI: modelo e medidas]
    E --> F[Resumo executivo]
    E --> G[Análise exploratória]
```

| Camada | Responsabilidade |
| --- | --- |
| Excel | Auditoria inicial, tratamento de localidade e separadores decimais, conciliação de totais. |
| SQL | Agregações e disponibilização da camada analítica `vw_walmart_dashboard`. |
| Power BI | Indicadores, filtros, ordenação temporal e visualizações de negócio. |

A granularidade de referência é loja/semana. O tratamento de localidade evita erros de escala em `Fuel_Price`, `CPI` e `Unemployment`. A interface é em português, preservando os nomes técnicos do dataset quando aplicável.

## 4. Dashboard

### Página 1 — Resumo executivo

![Resumo Executivo](https://raw.githubusercontent.com/everton-saantos/walmart-sales-analysis/main/docs/images/01-resumo-executivo.webp)

Visão de receita total, lojas, média semanal e lift de feriado, com filtros de ano, tipo de semana e loja. Inclui evolução mensal da receita, ranking das dez lojas com maior faturamento e comparação entre semanas de feriado e regulares.

### Página 2 — Análise exploratória: fatores externos e macro

![Análise Exploratória](https://raw.githubusercontent.com/everton-saantos/walmart-sales-analysis/main/docs/images/02-analise-macro.webp)

Dispersões de temperatura versus vendas semanais e desemprego versus receita acumulada por loja, além de gráfico combinado de receita mensal e preço médio do combustível. As visualizações permitem explorar associações em granularidades distintas, sem estabelecer causalidade.

> Nota de revisão: o print original apresenta R² negativo no gráfico de desemprego. Em regressão linear ordinária com intercepto, o R² calculado na própria amostra não é negativo. É necessário verificar se o valor exibido corresponde ao coeficiente de correlação r ou a outra definição de R² antes de publicar a versão definitiva. A afirmação sobre maior importância do porte da loja também deve ser tratada como hipótese, pois não há medida direta de porte nem modelo comparativo apresentado.

## 5. Decisões técnicas

- **Ordenação temporal:** `Mes_Ano` (`mmm/yy`) é um rótulo textual. A coluna `Ordem_Mes_Ano`, com chave cronológica, garante a sequência correta dos meses. Uma implementação possível é `YEAR(Data) * 100 + MONTH(Data)`.
- **Receita total:** soma das vendas semanais na granularidade original, evitando duplicações por agregações ou junções.
- **Média semanal:** média dos registros loja/semana, não a média da receita semanal consolidada da rede.
- **Lift de feriado:** `(média semanal em feriados / média semanal regular - 1) × 100`. O cálculo deve usar valores sem arredondamento e preservar o contexto de loja e período, comparando os dois tipos de semana. O comportamento diante do filtro Tipo de Semana deve ser explicitamente testado.
- **Comparabilidade:** 2012 termina em outubro; comparações anuais devem usar janelas equivalentes, como fevereiro a outubro nos três anos, verificando também a cobertura de semanas.
- **Design:** azul Walmart, amarelo âmbar para destaque de feriados e cinzas neutros; interface em português e valores monetários em dólares americanos.

## 6. Limitações

A base não contém custos, margens contábeis ou descontos por item. Portanto, não permite calcular lucro, margem ou retorno de promoções. Não há medida direta de porte físico da loja. Correlações bivariadas não demonstram causalidade e podem ocultar efeitos locais, defasagens e relações não lineares. As análises em diferentes granularidades não devem ser comparadas como se fossem equivalentes. Os resultados são históricos e não representam a operação atual do Walmart.

## 7. Estrutura sugerida do repositório

```text
walmart-sales-analysis/
├── README.md
├── data/
│   └── Walmart_Sales.csv
├── excel/
│   └── auditoria_walmart.xlsx
├── sql/
│   └── vw_walmart_dashboard.sql
├── powerbi/
│   └── walmart_dashboard.pbix
└── docs/
    └── images/
        ├── 01-resumo-executivo
        └── 02-analise-macro
```

Os nomes dos arquivos Excel, SQL e Power BI são sugestões. Ajuste-os aos arquivos reais. Inclua a fonte original do dataset e verifique suas condições de redistribuição antes de disponibilizar o CSV.

## 8. Como reproduzir

1. Obtenha o `Walmart_Sales.csv` na fonte original do projeto.
2. Importe o CSV no Excel com a localidade compatível com os dados originais; confira tipos, escala decimal, datas, granularidade e totais de controle.
3. Carregue os dados auditados no banco SQL utilizado no projeto e execute o script real que cria `vw_walmart_dashboard`.
4. Abra o arquivo `.pbix` no Power BI Desktop, ajuste a conexão com o banco e atualize o modelo.
5. Valide os indicadores sem filtros contra os valores da seção 2; teste filtros, ordenação de meses, lift e cobertura temporal.

A reprodução integral depende da publicação dos arquivos originais e da documentação do SGBD, da configuração de conexão e da fonte do CSV. Esses materiais não acompanham esta versão do README.

---

Projeto educacional de portfólio, sem vínculo oficial com o Walmart.
