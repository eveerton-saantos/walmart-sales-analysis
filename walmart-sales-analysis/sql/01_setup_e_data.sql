CREATE DATABASE IF NOT EXISTS walmart_sales;
USE walmart_sales;

-- Auditoria pós-importação
SELECT
    COUNT(*) AS total_linhas,
    COUNT(DISTINCT Store) AS total_lojas,
    MIN(sale_date) AS data_min,
    MAX(sale_date) AS data_max,
    ROUND(SUM(Weekly_Sales), 2) AS receita_total
FROM walmart_sales_tratado;

-- Conversão segura de Date (TEXT) -> sale_date (DATE)
-- ALTER TABLE walmart_sales_tratado ADD COLUMN sale_date DATE;

-- Deve retornar 0 para liberar a camada analítica
SELECT COUNT(*) AS data_invalidas
FROM walmart_sales_tratado
WHERE sale_date IS NULL;