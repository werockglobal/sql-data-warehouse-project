/*
===============================================================================
DDL Script: Create Gold Views
===============================================================================
Script Purpose:
    This script is essential for generating views in the Gold layer of the 
    data warehouse. The Gold layer showcases the final dimension and fact tables, 
    structured in an efficient Star Schema.
    
    With each view, we seamlessly transform and integrate data from the 
    Silver layer, 
    delivering a polished, enriched dataset that's ready to meet business needs.

Usage:
    - These views can be queried directly for analytics and reporting.
===============================================================================
*/


-- =============================================================================
-- Create Fact Table: gold.dim_customers
-- =============================================================================
USE DataWarehouse;
IF OBJECT_ID('gold.dim_customers', 'V') IS NOT NULL
    DROP VIEW gold.dim_customers;
GO
CREATE VIEW gold.dim_customers AS
SELECT
    ROW_NUMBER() OVER (ORDER BY cst_id) AS customer_key,
    ci.cst_id AS customer_id,
    ci.cst_key AS customer_number,
    ci.cst_firstname AS first_name,
    ci.cst_lastname AS last_name,
    la.loc_cntry AS country,
    ci.cst_marital_status AS marital_status,
CASE WHEN ci.cst_gndr != 'n/a' THEN ci.cst_gndr
    ELSE COALESCE(ca.cust_gen, 'n/a')
END AS gender,
    ca.cust_bdate AS birthdate,
    ci.cst_create_date AS create_date
FROM silver.crm_cust_info ci
LEFT JOIN  silver.erp_cust_az12 ca
ON         ci.cst_key = ca.cust_cid
LEFT JOIN  silver.erp_loc_a101 la
ON         ci.cst_key = la.loc_cid
GO

-- =============================================================================
-- Create Fact Table: gold.dim_products
-- =============================================================================

IF OBJECT_ID('gold.dim_products', 'V') IS NOT NULL
    DROP VIEW gold.dim_products; 
GO
CREATE VIEW gold.dim_products AS
SELECT
    ROW_NUMBER() OVER (ORDER BY pn.prd_start_dt, pn.prd_key) as product_key,
   pn.prd_id AS product_id,
   pn.prd_key AS product_number,
   pn.prd_nm AS product_name,
   pn.cat_id AS category_id,
   pc.px_cat AS category,
   pc.px_subcat AS subcategory,
   pc.px_maintenance AS maintenance,
   pn.prd_cost  AS cost,
   pn.prd_line AS product_line,
   pn.prd_start_dt AS start_date
FROM silver.crm_prd_info pn
LEFT JOIN silver.erp_px_cat_g1v2 pc
ON pn.cat_id = pc.px_id
WHERE prd_end_dt IS NULL
GO

-- =============================================================================
-- Create Fact Table: gold.fact_sales
-- =============================================================================

IF OBJECT_ID('gold.fact_sales', 'V') IS NOT NULL
    DROP VIEW gold.fact_sales;
GO
CREATE VIEW gold.fact_sales AS
SELECT
sd.sls_ord_num AS order_number,
pr.product_key AS product_key,
cu.customer_key AS customer_key,
sd.sls_order_dt as order_date,
sd.sls_ship_dt AS shipping_date,
sd.sls_due_dt AS due_date,
sd.sls_sales AS sales_amount,
sd.sls_quantity AS quantity,
sd.sls_price AS price
FROM silver.crm_sales_details sd
LEFT JOIN gold.dim_products pr
ON sd.sls_prd_key = pr.product_number
LEFT JOIN gold.dim_customers cu
ON sd.sls_cust_id = cu.customer_id
GO
