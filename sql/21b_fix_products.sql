-- 1) Ensure Unknown Product exists (run once safely)
INSERT INTO dwh.dim_products (sku, design_no, category, size, color, stock, is_current)
VALUES ('__UNKNOWN__', NULL, 'Unknown', NULL, NULL, NULL, TRUE)
ON CONFLICT DO NOTHING;

-- 2) Backfill from INVENTORY for SKUs missing in dim_products
INSERT INTO dwh.dim_products (sku, design_no, category, size, color, stock, is_current)
SELECT i.sku, i.design_no, i.category, i.size, i.color, i.stock, TRUE
FROM staging.stg_inventory i
LEFT JOIN dwh.dim_products p ON p.sku = i.sku AND p.is_current
WHERE p.product_key IS NULL
GROUP BY i.sku, i.design_no, i.category, i.size, i.color, i.stock;

-- 3) Backfill from SALES (for SKUs that still aren’t in dim_products)
INSERT INTO dwh.dim_products (sku, category, is_current)
SELECT s.sku, MAX(s.category) AS category, TRUE
FROM staging.stg_sales s
LEFT JOIN dwh.dim_products p ON p.sku = s.sku AND p.is_current
WHERE p.product_key IS NULL
GROUP BY s.sku;

INSERT INTO dwh.dim_products (sku, category, is_current)
VALUES ('__UNKNOWN__', 'Unknown', TRUE)
ON CONFLICT DO NOTHING;

-- (Optional) If you want to be aggressive about SKU formatting differences,
-- you can also insert using a normalized match. Uncomment if needed:

-- WITH sales_norm AS (
--   SELECT s.*,
--          regexp_replace(trim(lower(sku)),'[-_\s]','','g') AS sku_norm
--   FROM staging.stg_sales s
-- ), inv_norm AS (
--   SELECT i.*,
--          regexp_replace(trim(lower(sku)),'[-_\s]','','g') AS sku_norm
--   FROM staging.stg_inventory i
-- )
-- INSERT INTO dwh.dim_products (sku, design_no, category, size, color, stock, is_current)
-- SELECT COALESCE(i.sku, s.sku) AS sku,
--        i.design_no, COALESCE(i.category, s.category) AS category, i.size, i.color, i.stock, TRUE
-- FROM sales_norm s
-- LEFT JOIN inv_norm i ON s.sku_norm = i.sku_norm
-- LEFT JOIN dwh.dim_products p ON p.sku = COALESCE(i.sku, s.sku) AND p.is_current
-- WHERE p.product_key IS NULL
-- GROUP BY COALESCE(i.sku, s.sku), i.design_no, COALESCE(i.category, s.category), i.size, i.color, i.stock;