-- Off-plan premium within area: flats, median price per sqm, Oct 2026

WITH by_area AS (
  SELECT area_name, COUNT(*) FILTER (WHERE NOT is_offplan) AS deals_ready,
    COUNT(*) FILTER (WHERE is_offplan) AS deals_offplan,
    ROUND(percentile_cont(0.5) WITHIN GROUP
      (ORDER BY ppsqm)
        FILTER (WHERE NOT is_offplan)) AS median_ready,
    ROUND(percentile_cont(0.5) WITHIN GROUP
      (ORDER BY ppsqm)
        FILTER (WHERE is_offplan)) AS median_offplan
  FROM sales
  WHERE instance_date >= '2026-10-01' AND instance_date < '2026-11-01'
    AND property_subtype = 'Flat'
  GROUP BY 1
  HAVING COUNT(*) FILTER (WHERE NOT is_offplan) >= 30
    AND COUNT(*) FILTER (WHERE is_offplan) >= 30
)
SELECT *, ROUND((median_offplan / median_ready)::numeric, 2) AS ratio
FROM by_area
ORDER BY ratio DESC;
