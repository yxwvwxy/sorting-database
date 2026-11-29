-- Live 第一次分拣模版-1117 (id 624) update by ava.zhu 2026-11-28 19:51 ET.
-- Applies from ops day 2026-11-29 (opens 2026-11-28 16:30 ET).
-- Prior touched open rows end_date = 2026-11-28; new/changed rows effective_date = 2026-11-29.
-- Unchanged chutes keep end_date null.
-- CLT exclusive uni_hub moves to 718/719/870; clear hub_city on former 918/919.

UPDATE public.chute_destination_gofo
SET end_date = DATE '2026-11-28'
WHERE end_date IS NULL
  AND chute_id IN (207,319,320,367,368,567,665,716,718,719,918,919,959,967,87001,106001);

INSERT INTO public.chute_destination_gofo (
    chute_id, bundle_type, destination_warehouse, effective_date, route, sort_type
)
SELECT v.chute_id, v.bundle_type, v.destination_warehouse, v.effective_date, v.route, v.sort_type
FROM (
    VALUES
        (207, 'transit', 'EWR.H', DATE '2026-11-29', '185687.22-EWR.H-ORH01-022-G', 'by_route'),
        (319, 'transit', 'JFK175', DATE '2026-11-29', '170989.AE Blind scanned', 'by_city'),
        (319, 'transit', 'JFK175', DATE '2026-11-29', '170990.USPS', 'by_city'),
        (319, 'transit', 'JFK175', DATE '2026-11-29', '170991.Out of Range', 'by_city'),
        (319, 'transit', 'JFK175', DATE '2026-11-29', '170992.Driver Parcel Unscanned', 'by_city'),
        (319, 'transit', 'JFK175', DATE '2026-11-29', '170993.Orders need to be addressed', 'by_city'),
        (319, 'transit', 'JFK175', DATE '2026-11-29', '170994.Second Delivery', 'by_city'),
        (319, 'transit', 'JFK175', DATE '2026-11-29', '170995.Shortage', 'by_city'),
        (319, 'transit', 'JFK175', DATE '2026-11-29', '170996.Customer reject', 'by_city'),
        (319, 'transit', 'JFK175', DATE '2026-11-29', '170997.Wrong City', 'by_city'),
        (319, 'transit', 'JFK175', DATE '2026-11-29', '170998.Reserved 01', 'by_city'),
        (319, 'transit', 'JFK175', DATE '2026-11-29', '170999.Reserved 02', 'by_city'),
        (319, 'transit', 'JFK175', DATE '2026-11-29', '171777.TikTok USPS dangerous goods', 'by_city'),
        (319, 'transit', 'JFK175', DATE '2026-11-29', '171888.TikTok CBT Carrier SwiftX', 'by_city'),
        (319, 'transit', 'JFK175', DATE '2026-11-29', '171889.TikTok CBT Carrier SpeedX', 'by_city'),
        (319, 'transit', 'JFK175', DATE '2026-11-29', '171890.RTS Collector', 'by_city'),
        (319, 'transit', 'JFK175', DATE '2026-11-29', '171891.TT UPS Collector', 'by_city'),
        (319, 'transit', 'JFK175', DATE '2026-11-29', '171893.Uni Air', 'by_city'),
        (319, 'transit', 'JFK175', DATE '2026-11-29', 'BR_JFK_01', 'by_city'),
        (320, 'transit', 'JFK175', DATE '2026-11-29', '185011.21-JFK.H-JFK01-32-G', 'by_city'),
        (320, 'transit', 'JFK175', DATE '2026-11-29', '185015.21-JFK.H-JFK01-36-G', 'by_city'),
        (320, 'transit', 'JFK175', DATE '2026-11-29', '185017.21-JFK.H-JFK01-38-G', 'by_city'),
        (320, 'transit', 'JFK175', DATE '2026-11-29', '185018.21-JFK.H-JFK01-39-G', 'by_city'),
        (320, 'transit', 'JFK175', DATE '2026-11-29', '185028.21-JFK.H-LGA01-29-G', 'by_city'),
        (320, 'transit', 'JFK175', DATE '2026-11-29', '185560.21-JFK.H-LGA01-56-G', 'by_city'),
        (320, 'transit', 'JFK175', DATE '2026-11-29', '185576.21-JFK.H-JFK01-31-G', 'by_city'),
        (367, 'transit', 'JFK175', DATE '2026-11-29', '175002.21-JFK.H-JFK01-12-U', 'by_city'),
        (367, 'transit', 'JFK175', DATE '2026-11-29', '185034.21-JFK.H-LGA01-45-U', 'by_city'),
        (367, 'transit', 'JFK175', DATE '2026-11-29', '185176.22-EWR.H-FRG01-51-U', 'by_city'),
        (368, 'transit', 'JFK175', DATE '2026-11-29', '185009.21-JFK.H-JFK01-09-U', 'by_city'),
        (368, 'transit', 'JFK175', DATE '2026-11-29', '185014.21-JFK.H-JFK01-35-U', 'by_city'),
        (368, 'transit', 'JFK175', DATE '2026-11-29', '185023.21-JFK.H-LGA01-24-U', 'by_city'),
        (368, 'transit', 'JFK175', DATE '2026-11-29', '185036.21-JFK.H-LGA01-47-U', 'by_city'),
        (368, 'transit', 'JFK175', DATE '2026-11-29', '185044.21-JFK.H-LGA01-55-U', 'by_city'),
        (368, 'transit', 'JFK175', DATE '2026-11-29', '185193.22-EWR.H-FRG01-68-U', 'by_city'),
        (368, 'transit', 'JFK175', DATE '2026-11-29', '185562.21-JFK.H-LGA01-58-U', 'by_city'),
        (567, 'transit', 'JFK175', DATE '2026-11-29', '185001.21-JFK.H-JFK01-01-U', 'by_city'),
        (567, 'transit', 'JFK175', DATE '2026-11-29', '185002.21-JFK.H-JFK01-02-U', 'by_city'),
        (567, 'transit', 'JFK175', DATE '2026-11-29', '185004.21-JFK.H-JFK01-04-U', 'by_city'),
        (567, 'transit', 'JFK175', DATE '2026-11-29', '185006.21-JFK.H-JFK01-06-U', 'by_city'),
        (567, 'transit', 'JFK175', DATE '2026-11-29', '185178.22-EWR.H-FRG01-53-U', 'by_city'),
        (567, 'transit', 'JFK175', DATE '2026-11-29', '185190.22-EWR.H-FRG01-65-U', 'by_city'),
        (716, 'transit', 'JFK175', DATE '2026-11-29', '185187.22-EWR.H-FRG01-62-U', 'by_city'),
        (716, 'transit', 'JFK175', DATE '2026-11-29', '185194.22-EWR.H-FRG01-69-U', 'by_city'),
        (718, 'transit', 'ATL441', DATE '2026-11-29', NULL, 'uni_hub'),
        (719, 'transit', 'ATL441', DATE '2026-11-29', NULL, 'uni_hub'),
        (918, 'transit', 'EWR.H', DATE '2026-11-29', '185266.22-EWR.H-MHT01-001-H', 'by_city'),
        (918, 'transit', 'EWR.H', DATE '2026-11-29', '185267.22-EWR.H-MHT01-002-H', 'by_city'),
        (918, 'transit', 'EWR.H', DATE '2026-11-29', '185268.22-EWR.H-MHT01-003-H', 'by_city'),
        (918, 'transit', 'EWR.H', DATE '2026-11-29', '185269.22-EWR.H-MHT01-004-H', 'by_city'),
        (918, 'transit', 'EWR.H', DATE '2026-11-29', '185270.22-EWR.H-MHT01-005-H', 'by_city'),
        (918, 'transit', 'EWR.H', DATE '2026-11-29', '185271.22-EWR.H-MHT01-006-H', 'by_city'),
        (918, 'transit', 'EWR.H', DATE '2026-11-29', '185272.22-EWR.H-MHT01-007-H', 'by_city'),
        (918, 'transit', 'EWR.H', DATE '2026-11-29', '185273.22-EWR.H-MHT01-008-H', 'by_city'),
        (918, 'transit', 'EWR.H', DATE '2026-11-29', '185274.22-EWR.H-MHT01-009-H', 'by_city'),
        (918, 'transit', 'EWR.H', DATE '2026-11-29', '185275.22-EWR.H-MHT01-010-H', 'by_city'),
        (918, 'transit', 'EWR.H', DATE '2026-11-29', '185632.22-EWR.H-MHT01-012-H', 'by_city'),
        (918, 'transit', 'EWR.H', DATE '2026-11-29', '185633.22-EWR.H-MHT01-013-H', 'by_city'),
        (919, 'transit', 'EWR.H', DATE '2026-11-29', '185195.22-EWR.H-GED01-001-H', 'by_city'),
        (919, 'transit', 'EWR.H', DATE '2026-11-29', '185196.22-EWR.H-GED01-004-H', 'by_city'),
        (919, 'transit', 'EWR.H', DATE '2026-11-29', '185197.22-EWR.H-GED01-006-H', 'by_city'),
        (919, 'transit', 'EWR.H', DATE '2026-11-29', '185198.22-EWR.H-GED01-007-H', 'by_city'),
        (919, 'transit', 'EWR.H', DATE '2026-11-29', '185199.22-EWR.H-GED01-008-H', 'by_city'),
        (919, 'transit', 'EWR.H', DATE '2026-11-29', '185200.22-EWR.H-GED01-071-H', 'by_city'),
        (919, 'transit', 'EWR.H', DATE '2026-11-29', '185201.22-EWR.H-GED01-072-H', 'by_city'),
        (919, 'transit', 'EWR.H', DATE '2026-11-29', '185202.22-EWR.H-GED01-073-H', 'by_city'),
        (919, 'transit', 'EWR.H', DATE '2026-11-29', '185203.22-EWR.H-GED01-074-H', 'by_city'),
        (919, 'transit', 'EWR.H', DATE '2026-11-29', '185204.22-EWR.H-GED01-075-H', 'by_city'),
        (919, 'transit', 'EWR.H', DATE '2026-11-29', '185591.22-EWR.H-GED01-002-H', 'by_city'),
        (919, 'transit', 'EWR.H', DATE '2026-11-29', '185592.22-EWR.H-GED01-003-H', 'by_city'),
        (919, 'transit', 'EWR.H', DATE '2026-11-29', '185593.22-EWR.H-GED01-005-H', 'by_city'),
        (919, 'transit', 'EWR.H', DATE '2026-11-29', '185594.22-EWR.H-GED01-009-H', 'by_city'),
        (919, 'transit', 'EWR.H', DATE '2026-11-29', '185595.22-EWR.H-GED01-010-H', 'by_city'),
        (919, 'transit', 'EWR.H', DATE '2026-11-29', '185596.22-EWR.H-GED01-076-H', 'by_city'),
        (959, 'transit', 'EWR.H', DATE '2026-11-29', '185092.22-EWR.H-BDL01-41-G', 'by_route'),
        (967, 'transit', 'JFK175', DATE '2026-11-29', '175005.21-JFK.H-JFK01-15-U', 'by_city'),
        (967, 'transit', 'JFK175', DATE '2026-11-29', '175006.21-JFK.H-JFK01-16-U', 'by_city'),
        (967, 'transit', 'JFK175', DATE '2026-11-29', '185003.21-JFK.H-JFK01-03-U', 'by_city'),
        (967, 'transit', 'JFK175', DATE '2026-11-29', '185013.21-JFK.H-JFK01-34-U', 'by_city'),
        (967, 'transit', 'JFK175', DATE '2026-11-29', '185177.22-EWR.H-FRG01-52-U', 'by_city'),
        (967, 'transit', 'JFK175', DATE '2026-11-29', '185179.22-EWR.H-FRG01-54-U', 'by_city'),
        (967, 'transit', 'JFK175', DATE '2026-11-29', '185188.22-EWR.H-FRG01-63-U', 'by_city'),
        (967, 'transit', 'JFK175', DATE '2026-11-29', '185189.22-EWR.H-FRG01-64-U', 'by_city'),
        (87001, 'transit', 'EWR.H', DATE '2026-11-29', '185186.22-EWR.H-FRG01-61-G', 'by_route')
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

UPDATE public.chute_destination_gofo
SET hub_city = 'CLT'
WHERE end_date IS NULL
  AND sort_type = 'uni_hub'
  AND chute_id IN (718, 719, 870)
  AND (hub_city IS DISTINCT FROM 'CLT');

UPDATE public.chute_destination_gofo
SET hub_city = NULL
WHERE end_date IS NULL
  AND hub_city = 'CLT'
  AND chute_id NOT IN (718, 719, 870);

-- touched=16 added=[87001] ended=[665, 106001] dest_sort=[716, 718, 719, 918, 919, 959] route_only=[207, 319, 320, 367, 368, 567, 967]
-- plan id=624 name=第一次分拣模版-1117
