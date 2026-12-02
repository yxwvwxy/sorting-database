-- Live 第一次分拣模版-1117 (id 624) update by ava.zhu 2026-12-02 16:15 ET.
-- Applies from ops day 2026-12-03.
-- Prior touched open rows end_date = 2026-12-02; new/changed rows effective_date = 2026-12-03.
-- Unchanged chutes keep end_date null.

UPDATE public.chute_destination_gofo
SET end_date = DATE '2026-12-02'
WHERE end_date IS NULL
  AND chute_id IN (207, 320, 368, 665, 716, 967, 969, 1019, 92001);

INSERT INTO public.chute_destination_gofo (
    chute_id, bundle_type, destination_warehouse, effective_date, route, sort_type
)
SELECT v.chute_id, v.bundle_type, v.destination_warehouse, v.effective_date, v.route, v.sort_type
FROM (
    VALUES
        (207, 'transit', 'EWR.H', DATE '2026-12-03', '185367.22-EWR.H-PVD01-014-G', 'by_city'),
        (207, 'transit', 'EWR.H', DATE '2026-12-03', '185687.22-EWR.H-ORH01-022-G', 'by_city'),
        (320, 'transit', 'JFK175', DATE '2026-12-03', '185011.21-JFK.H-JFK01-32-G', 'by_city'),
        (320, 'transit', 'JFK175', DATE '2026-12-03', '185015.21-JFK.H-JFK01-36-G', 'by_city'),
        (320, 'transit', 'JFK175', DATE '2026-12-03', '185017.21-JFK.H-JFK01-38-G', 'by_city'),
        (320, 'transit', 'JFK175', DATE '2026-12-03', '185018.21-JFK.H-JFK01-39-G', 'by_city'),
        (320, 'transit', 'JFK175', DATE '2026-12-03', '185028.21-JFK.H-LGA01-29-G', 'by_city'),
        (320, 'transit', 'JFK175', DATE '2026-12-03', '185032.21-JFK.H-LGA01-43-U', 'by_city'),
        (320, 'transit', 'JFK175', DATE '2026-12-03', '185038.21-JFK.H-LGA01-49-G', 'by_city'),
        (320, 'transit', 'JFK175', DATE '2026-12-03', '185560.21-JFK.H-LGA01-56-G', 'by_city'),
        (320, 'transit', 'JFK175', DATE '2026-12-03', '185562.21-JFK.H-LGA01-58-G', 'by_city'),
        (320, 'transit', 'JFK175', DATE '2026-12-03', '185576.21-JFK.H-JFK01-31-G', 'by_city'),
        (368, 'transit', 'JFK175', DATE '2026-12-03', '185009.21-JFK.H-JFK01-09-U', 'by_city'),
        (368, 'transit', 'JFK175', DATE '2026-12-03', '185036.21-JFK.H-LGA01-47-U', 'by_city'),
        (368, 'transit', 'JFK175', DATE '2026-12-03', '185043.21-JFK.H-LGA01-54-U', 'by_city'),
        (368, 'transit', 'JFK175', DATE '2026-12-03', '185044.21-JFK.H-LGA01-55-U', 'by_city'),
        (665, 'transit', 'EWR.H', DATE '2026-12-03', '185187.22-EWR.H-FRG01-62-G', 'by_route'),
        (716, 'transit', 'EWR.H', DATE '2026-12-03', '185194.22-EWR.H-FRG01-69-G', 'by_route'),
        (967, 'transit', 'JFK175', DATE '2026-12-03', '185003.21-JFK.H-JFK01-03-U', 'by_city'),
        (967, 'transit', 'JFK175', DATE '2026-12-03', '185177.22-EWR.H-FRG01-52-U', 'by_city'),
        (967, 'transit', 'JFK175', DATE '2026-12-03', '185179.22-EWR.H-FRG01-54-U', 'by_city'),
        (967, 'transit', 'JFK175', DATE '2026-12-03', '185188.22-EWR.H-FRG01-63-U', 'by_city'),
        (967, 'transit', 'JFK175', DATE '2026-12-03', '185189.22-EWR.H-FRG01-64-U', 'by_city'),
        (969, 'transit', 'JFK175', DATE '2026-12-03', '175005.21-JFK.H-JFK01-15-U', 'by_city'),
        (969, 'transit', 'JFK175', DATE '2026-12-03', '175006.21-JFK.H-JFK01-16-U', 'by_city'),
        (969, 'transit', 'JFK175', DATE '2026-12-03', '185013.21-JFK.H-JFK01-34-U', 'by_city'),
        (1019, 'transit', 'JFK175', DATE '2026-12-03', '185014.21-JFK.H-JFK01-35-U', 'by_city'),
        (1019, 'transit', 'JFK175', DATE '2026-12-03', '185023.21-JFK.H-LGA01-24-U', 'by_city'),
        (92001, 'transit', 'EWR.H', DATE '2026-12-03', '185193.22-EWR.H-FRG01-68-U', 'by_route')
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

-- touched=9 added=[665, 92001] ended=[] dest_sort=[207, 716, 969] route_only=[320, 368, 967, 1019]
