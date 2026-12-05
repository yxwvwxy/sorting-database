-- Live 第一次分拣模版-1117 (id 624) update by m_Wendy.Li 2026-12-05 16:06 ET.
-- Applies from ops day 2026-12-06 (opens 2026-12-05 16:30 ET).
-- Prior touched open rows end_date = 2026-12-05; new/changed rows effective_date = 2026-12-06.
-- Unchanged chutes keep end_date null.

UPDATE public.chute_destination_gofo
SET end_date = DATE '2026-12-05'
WHERE end_date IS NULL
  AND chute_id IN (567, 959, 92001, 97001, 106001);

INSERT INTO public.chute_destination_gofo (
    chute_id, bundle_type, destination_warehouse, effective_date, route, sort_type
)
SELECT v.chute_id, v.bundle_type, v.destination_warehouse, v.effective_date, v.route, v.sort_type
FROM (
    VALUES
        (567, 'transit', 'JFK175', DATE '2026-12-06', '185001.21-JFK.H-JFK01-01-U', 'by_city'),
        (567, 'transit', 'JFK175', DATE '2026-12-06', '185002.21-JFK.H-JFK01-02-U', 'by_city'),
        (567, 'transit', 'JFK175', DATE '2026-12-06', '185004.21-JFK.H-JFK01-04-U', 'by_city'),
        (567, 'transit', 'JFK175', DATE '2026-12-06', '185006.21-JFK.H-JFK01-06-U', 'by_city'),
        (92001, 'transit', 'EWR.H', DATE '2026-12-06', '185178.22-EWR.H-FRG01-53-G', 'by_route'),
        (97001, 'transit', 'EWR.H', DATE '2026-12-06', '185190.22-EWR.H-FRG01-65-G', 'by_route'),
        (106001, 'transit', 'EWR.H', DATE '2026-12-06', '185092.22-EWR.H-BDL01-41-G', 'by_route')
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

-- touched=5 added=[92001, 97001, 106001] ended=[959] route_only=[567]
