-- Off-plan vs ready: median price and price per sqm by property type and subtype, Oct 2026

SELECT property_type, property_subtype, is_offplan, COUNT(*) as deals,
  ROUND(percentile_cont(0.5) WITHIN GROUP
    (ORDER BY value_aed)) AS median_value_aed,
  ROUND(percentile_cont(0.5) WITHIN GROUP
    (ORDER BY actual_area_sqm)) AS median_area_sqm,
  ROUND(percentile_cont(0.5) WITHIN GROUP
    (ORDER BY value_aed / NULLIF(actual_area_sqm, 0))) AS median_aed_per_sqm
FROM transactions
WHERE procedure in ('Sale', 'Sell - Pre registration', 'Delayed Sell') 
  AND instance_date >= '2026-10-01' AND instance_date < '2026-11-01'
GROUP BY property_type, property_subtype, is_offplan
HAVING COUNT(*) >= 30
ORDER BY property_type, property_subtype, is_offplan;
