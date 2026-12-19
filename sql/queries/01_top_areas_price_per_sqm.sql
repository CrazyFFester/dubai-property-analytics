-- Top-10 Dubai areas by median sale price per sqm, Oct 2026

SELECT initcap(area_name) AS area_name, COUNT(*) AS deals, 
  ROUND(percentile_cont(0.5) WITHIN GROUP 
    (ORDER BY value_aed / NULLIF(actual_area_sqm, 0))) AS median_aed_per_sqm
FROM transactions
WHERE procedure in ('Sale', 'Sell - Pre registration', 'Delayed Sell') 
  AND instance_date >= '2026-10-01' AND instance_date < '2026-11-01'
GROUP BY 1
HAVING COUNT(*) >= 30
ORDER BY median_aed_per_sqm DESC
LIMIT 10;
