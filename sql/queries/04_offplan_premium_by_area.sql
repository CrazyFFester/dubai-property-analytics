-- Off-plan premium within area: flats, median price per sqm, Oct 2026

WITH by_area AS (
  SELECT initcap(area_name) AS area_name, COUNT(*) FILTER (WHERE NOT is_offplan) AS deals_ready,
    COUNT(*) FILTER (WHERE is_offplan) AS deals_offplan,
    ROUND(percentile_cont(0.5) WITHIN GROUP
      (ORDER BY value_aed / NULLIF(actual_area_sqm, 0))
        FILTER (WHERE NOT is_offplan)) AS median_ready,
    ROUND(percentile_cont(0.5) WITHIN GROUP
      (ORDER BY value_aed / NULLIF(actual_area_sqm, 0))
        FILTER (WHERE is_offplan)) AS median_offplan
  FROM transactions
  WHERE procedure in ('Sale', 'Sell - Pre registration', 'Delayed Sell')
    AND instance_date >= '2026-10-01' AND instance_date < '2026-11-01'
    AND property_subtype = 'Flat'
  GROUP BY 1
  HAVING COUNT(*) FILTER (WHERE NOT is_offplan) >= 30
    AND COUNT(*) FILTER (WHERE is_offplan) >= 30
)
SELECT *, ROUND((median_offplan / median_ready)::numeric, 2) AS ratio
FROM by_area
ORDER BY ratio DESC;
