-- Live 第一次分拣模版-1117 (id 624) update by ava.zhu 2026-12-03 16:14 ET.
-- Applies from ops day 2026-12-04.
-- Prior touched open rows end_date = 2026-12-03; new/changed rows effective_date = 2026-12-04.
-- Unchanged chutes keep end_date null.

UPDATE public.chute_destination_gofo
SET end_date = DATE '2026-12-03'
WHERE end_date IS NULL
  AND chute_id IN (320, 768, 769, 867, 868, 92001, 102001);

INSERT INTO public.chute_destination_gofo (
    chute_id, bundle_type, destination_warehouse, effective_date, route, sort_type
)
SELECT v.chute_id, v.bundle_type, v.destination_warehouse, v.effective_date, v.route, v.sort_type
FROM (
    VALUES
        (320, 'transit', 'JFK175', DATE '2026-12-04', '185011.21-JFK.H-JFK01-32-G', 'by_city'),
        (320, 'transit', 'JFK175', DATE '2026-12-04', '185015.21-JFK.H-JFK01-36-G', 'by_city'),
        (320, 'transit', 'JFK175', DATE '2026-12-04', '185017.21-JFK.H-JFK01-38-G', 'by_city'),
        (320, 'transit', 'JFK175', DATE '2026-12-04', '185018.21-JFK.H-JFK01-39-G', 'by_city'),
        (320, 'transit', 'JFK175', DATE '2026-12-04', '185028.21-JFK.H-LGA01-29-G', 'by_city'),
        (320, 'transit', 'JFK175', DATE '2026-12-04', '185032.21-JFK.H-LGA01-43-G', 'by_city'),
        (320, 'transit', 'JFK175', DATE '2026-12-04', '185038.21-JFK.H-LGA01-49-G', 'by_city'),
        (320, 'transit', 'JFK175', DATE '2026-12-04', '185560.21-JFK.H-LGA01-56-G', 'by_city'),
        (320, 'transit', 'JFK175', DATE '2026-12-04', '185562.21-JFK.H-LGA01-58-G', 'by_city'),
        (320, 'transit', 'JFK175', DATE '2026-12-04', '185576.21-JFK.H-JFK01-31-G', 'by_city'),
        (768, 'transit', 'EWR.H', DATE '2026-12-04', '185296.22-EWR.H-PIT01-001-H', 'by_city'),
        (768, 'transit', 'EWR.H', DATE '2026-12-04', '185297.22-EWR.H-PIT01-002-H', 'by_city'),
        (768, 'transit', 'EWR.H', DATE '2026-12-04', '185298.22-EWR.H-PIT01-003-H', 'by_city'),
        (768, 'transit', 'EWR.H', DATE '2026-12-04', '185299.22-EWR.H-PIT01-004-H', 'by_city'),
        (768, 'transit', 'EWR.H', DATE '2026-12-04', '185300.22-EWR.H-PIT01-006-H', 'by_city'),
        (768, 'transit', 'EWR.H', DATE '2026-12-04', '185312.22-EWR.H-PIT01-25-H', 'by_city'),
        (768, 'transit', 'EWR.H', DATE '2026-12-04', '185313.22-EWR.H-PIT01-26-H', 'by_city'),
        (768, 'transit', 'EWR.H', DATE '2026-12-04', '185314.22-EWR.H-PIT01-28-H', 'by_city'),
        (768, 'transit', 'EWR.H', DATE '2026-12-04', '185570.22-EWR.H-PIT01-007-H', 'by_city'),
        (768, 'transit', 'EWR.H', DATE '2026-12-04', '185571.22-EWR.H-PIT01-008-H', 'by_city'),
        (768, 'transit', 'EWR.H', DATE '2026-12-04', '185637.22-EWR.H-PIT01-27-H', 'by_city'),
        (769, 'transit', 'EWR.H', DATE '2026-12-04', '185301.22-EWR.H-PIT01-009-H', 'by_city'),
        (769, 'transit', 'EWR.H', DATE '2026-12-04', '185302.22-EWR.H-PIT01-010-H', 'by_city'),
        (769, 'transit', 'EWR.H', DATE '2026-12-04', '185303.22-EWR.H-PIT01-011-H', 'by_city'),
        (769, 'transit', 'EWR.H', DATE '2026-12-04', '185304.22-EWR.H-PIT01-012-H', 'by_city'),
        (769, 'transit', 'EWR.H', DATE '2026-12-04', '185305.22-EWR.H-PIT01-014-H', 'by_city'),
        (769, 'transit', 'EWR.H', DATE '2026-12-04', '185306.22-EWR.H-PIT01-015-H', 'by_city'),
        (769, 'transit', 'EWR.H', DATE '2026-12-04', '185307.22-EWR.H-PIT01-020-H', 'by_city'),
        (769, 'transit', 'EWR.H', DATE '2026-12-04', '185308.22-EWR.H-PIT01-021-H', 'by_city'),
        (769, 'transit', 'EWR.H', DATE '2026-12-04', '185309.22-EWR.H-PIT01-022-H', 'by_city'),
        (769, 'transit', 'EWR.H', DATE '2026-12-04', '185310.22-EWR.H-PIT01-023-H', 'by_city'),
        (769, 'transit', 'EWR.H', DATE '2026-12-04', '185311.22-EWR.H-PIT01-24-H', 'by_city'),
        (867, 'transit', 'EWR.H', DATE '2026-12-04', '185206.22-EWR.H-HYA01-002-H', 'by_route'),
        (868, 'transit', 'EWR.H', DATE '2026-12-04', '185205.22-EWR.H-HYA01-001-H', 'by_route'),
        (102001, 'transit', 'EWR.H', DATE '2026-12-04', '185193.22-EWR.H-FRG01-68-G', 'by_route')
) AS v(chute_id, bundle_type, destination_warehouse, effective_date, route, sort_type)
WHERE NOT EXISTS (
    SELECT 1
    FROM public.chute_destination_gofo existing
    WHERE existing.chute_id = v.chute_id
      AND existing.destination_warehouse IS NOT DISTINCT FROM v.destination_warehouse
      AND existing.effective_date IS NOT DISTINCT FROM v.effective_date
      AND existing.route IS NOT DISTINCT FROM v.route
      AND existing.sort_type IS NOT DISTINCT FROM v.sort_type
      AND existing.end_date IS NULL
);

-- touched=7 added=[] ended=[92001] dest_sort=[768, 769, 867, 868, 102001] route_only=[320]
