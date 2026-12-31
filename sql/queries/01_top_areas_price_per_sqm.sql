-- Top-10 Dubai areas by median flat price per sqm, Oct 2026

SELECT area_name, COUNT(*) AS deals,
  ROUND(percentile_cont(0.5) WITHIN GROUP
    (ORDER BY ppsqm)) AS median_aed_per_sqm
FROM sales
WHERE property_subtype = 'Flat' AND instance_date >= '2026-10-01'
  AND instance_date < '2026-11-01'
GROUP BY 1
HAVING COUNT(*) >= 30
ORDER BY median_aed_per_sqm DESC
LIMIT 10;
