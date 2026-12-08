-- Live 第一次分拣模版-1117 (id 624) update by Zhangbo_Cheng 2026-12-08 13:03 ET.
-- Applies from ops day 2026-12-09 (opens 2026-12-08 16:30 ET).
-- Prior touched open rows end_date = 2026-12-08; new/changed rows effective_date = 2026-12-09.
-- Unchanged chutes keep end_date null. 959 had no open row (ended 2026-12-05).

UPDATE public.chute_destination_gofo
SET end_date = DATE '2026-12-08'
WHERE end_date IS NULL
  AND chute_id IN (955)
  AND (effective_date IS NULL OR effective_date < DATE '2026-12-09');

INSERT INTO public.chute_destination_gofo (
    chute_id, bundle_type, destination_warehouse, effective_date, route, sort_type
)
SELECT v.chute_id, v.bundle_type, v.destination_warehouse, v.effective_date, v.route, v.sort_type
FROM (
    VALUES
        (955, 'transit', 'JFK175', DATE '2026-12-09', '185042.21-JFK.H-LGA01-53-U', 'by_route'),
        (959, 'transit', 'JFK175', DATE '2026-12-09', '185027.21-JFK.H-LGA01-28-U', 'by_route')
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

-- touched=2 added=[959] ended=[] dest_sort=[955] route_only=[]
-- 955 JFK175 by_city (28-U, 53-U) -> by_route 53-U; 28-U reopens 959 as JFK175 by_route.
