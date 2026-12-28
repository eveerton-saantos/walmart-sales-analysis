USE walmart_sales;

-- Concentração e ranking de lojas (share % no faturamento)
WITH receita_loja AS (
	SELECT
		Store,
        SUM(Weekly_Sales) AS total_vendas
	FROM walmart_sales_tratado
    GROUP BY Store
)
SELECT
	Store,
    ROUND(total_vendas, 2) AS total_vendas,
    ROUND(100.0 * total_vendas / SUM(total_vendas) OVER (), 2) AS share_pct,
    RANK() OVER (ORDER BY total_vendas DESC) AS ranking_receita
FROM receita_loja
ORDER BY ranking_receita;

-- Lift de feriado vs. semana normal (média e % de diferença)
WITH resumo_tipo AS (
	SELECT
		Type_Weekly,
        COUNT(*) AS semanas,
        AVG(Weekly_Sales) AS media_semanal
	FROM walmart_sales_tratado
    GROUP BY Type_Weekly
)
SELECT
	Type_Weekly,
    semanas,
    ROUND(media_semanal, 2) AS media_semanal,
    ROUND(
		100.0 * (media_semanal - LAG(media_semanal) OVER (ORDER BY Type_Weekly))
        / LAG(media_semanal) OVER (ORDER BY Type_Weekly), 2
    ) AS variacao_pct
FROM resumo_tipo;

-- Evolução mensal e variação MoM
WITH mensal AS (
	SELECT
		Year,
        Month,
        SUM(Weekly_Sales) AS receita_mes
	FROM walmart_sales_tratado
    GROUP BY Year, Month
)
SELECT
	Year,
    Month,
    ROUND(receita_mes, 2) AS receita_mes,
    ROUND(
		100.0 * (receita_mes - LAG(receita_mes) OVER (ORDER BY Year, Month))
        / LAG(receita_mes) OVER (ORDER BY Year, Month), 2
    ) AS mom_pct
FROM mensal
ORDER BY Year, Month;

-- Quartis de receita e contexto macroeconomico
SELECT
	NTILE(4) OVER (ORDER BY SUM(Weekly_Sales) DESC) AS quartil_loja,
    Store,
    ROUND(SUM(Weekly_Sales), 2) AS receita_total,
    ROUND(AVG(Unemployment), 2) AS desemprego_medio,
    ROUND(AVG(Fuel_Price), 2) AS fuel_medio
FROM walmart_sales_tratado
GROUP BY Store;
