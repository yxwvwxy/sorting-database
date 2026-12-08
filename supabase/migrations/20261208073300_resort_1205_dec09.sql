-- Live 二次分拣模版1205 (UniMap id 636, name has a trailing space).
-- Created by m_Wendy.Li, updated by Zhangbo_Cheng 2026-12-08 07:33 ET.
-- Applies to segment B from ops day 2026-12-09.
-- Prior touched open resort rows end_date = 2026-12-08; new rows effective_date = 2026-12-09.
-- Same EWR.H by_route routes move off the split chute ids onto 3-digit chutes.

UPDATE public.chute_destination_resort
SET end_date = DATE '2026-12-08'
WHERE end_date IS NULL
  AND chute_id IN (510, 511, 512, 513, 514, 515, 10101, 10201, 10301, 10401, 10501, 10601, 10701, 10801, 10901, 11001, 11101, 11201, 11301, 11401, 11501, 11601, 11701, 11801, 105201, 105301, 105401, 105501, 105601, 105701, 105801, 105901, 106001, 106101, 106201, 106301, 106401, 106501, 106601, 106701, 106801)
  AND (effective_date IS NULL OR effective_date < DATE '2026-12-09');

INSERT INTO public.chute_destination_resort (
    chute_id, bundle_type, destination_warehouse, effective_date, route, sort_type
)
SELECT v.chute_id, v.bundle_type, v.destination_warehouse, v.effective_date, v.route, v.sort_type
FROM (
    VALUES
        (251, 'transit', 'EWR.H', DATE '2026-12-09', '185597.22-EWR.H-LGA02-M01-H', 'by_route'),
        (252, 'transit', 'EWR.H', DATE '2026-12-09', '185599.22-EWR.H-LGA02-M03-H', 'by_route'),
        (253, 'transit', 'EWR.H', DATE '2026-12-09', '185601.22-EWR.H-LGA02-M05-H', 'by_route'),
        (254, 'transit', 'EWR.H', DATE '2026-12-09', '185603.22-EWR.H-LGA02-M07-H', 'by_route'),
        (255, 'transit', 'EWR.H', DATE '2026-12-09', '185605.22-EWR.H-LGA02-M09-H', 'by_route'),
        (256, 'transit', 'EWR.H', DATE '2026-12-09', '185607.22-EWR.H-LGA02-M11-H', 'by_route'),
        (257, 'transit', 'EWR.H', DATE '2026-12-09', '185609.22-EWR.H-LGA02-M13-H', 'by_route'),
        (258, 'transit', 'EWR.H', DATE '2026-12-09', '185611.22-EWR.H-LGA02-M15-H', 'by_route'),
        (259, 'transit', 'EWR.H', DATE '2026-12-09', '185613.22-EWR.H-LGA02-M17-H', 'by_route'),
        (260, 'transit', 'EWR.H', DATE '2026-12-09', '185615.22-EWR.H-LGA02-M19-H', 'by_route'),
        (261, 'transit', 'EWR.H', DATE '2026-12-09', '185617.22-EWR.H-LGA02-M30-H', 'by_route'),
        (262, 'transit', 'EWR.H', DATE '2026-12-09', '185619.22-EWR.H-LGA02-M32-H', 'by_route'),
        (263, 'transit', 'EWR.H', DATE '2026-12-09', '185621.22-EWR.H-LGA02-M34-H', 'by_route'),
        (264, 'transit', 'EWR.H', DATE '2026-12-09', '185623.22-EWR.H-LGA02-M36-H', 'by_route'),
        (265, 'transit', 'EWR.H', DATE '2026-12-09', '185625.22-EWR.H-LGA02-M38-H', 'by_route'),
        (266, 'transit', 'EWR.H', DATE '2026-12-09', '185627.22-EWR.H-LGA02-M40-H', 'by_route'),
        (267, 'transit', 'EWR.H', DATE '2026-12-09', '185629.22-EWR.H-LGA02-M42-H', 'by_route'),
        (268, 'transit', 'EWR.H', DATE '2026-12-09', '185631.22-EWR.H-LGA02-M44-H', 'by_route'),
        (351, 'transit', 'EWR.H', DATE '2026-12-09', '185219.22-EWR.H-LDJ01-021-G', 'by_route'),
        (353, 'transit', 'EWR.H', DATE '2026-12-09', '185221.22-EWR.H-LDJ01-023-G', 'by_route'),
        (354, 'transit', 'EWR.H', DATE '2026-12-09', '185223.22-EWR.H-LDJ01-025-G', 'by_route'),
        (355, 'transit', 'EWR.H', DATE '2026-12-09', '185225.22-EWR.H-LDJ01-057-G', 'by_route'),
        (356, 'transit', 'EWR.H', DATE '2026-12-09', '185227.22-EWR.H-LDJ01-067-G', 'by_route'),
        (357, 'transit', 'EWR.H', DATE '2026-12-09', '185229.22-EWR.H-LDJ01-42-G', 'by_route'),
        (358, 'transit', 'EWR.H', DATE '2026-12-09', '185231.22-EWR.H-LDJ01-44-G', 'by_route'),
        (359, 'transit', 'EWR.H', DATE '2026-12-09', '185233.22-EWR.H-LDJ01-46-G', 'by_route'),
        (360, 'transit', 'EWR.H', DATE '2026-12-09', '185235.22-EWR.H-LDJ01-48-G', 'by_route'),
        (361, 'transit', 'EWR.H', DATE '2026-12-09', '185237.22-EWR.H-LDJ01-50-G', 'by_route'),
        (362, 'transit', 'EWR.H', DATE '2026-12-09', '185239.22-EWR.H-LDJ01-52-G', 'by_route'),
        (363, 'transit', 'EWR.H', DATE '2026-12-09', '185241.22-EWR.H-LDJ01-55-G', 'by_route'),
        (364, 'transit', 'EWR.H', DATE '2026-12-09', '185243.22-EWR.H-LDJ01-60-G', 'by_route'),
        (365, 'transit', 'EWR.H', DATE '2026-12-09', '185245.22-EWR.H-LDJ01-63-G', 'by_route'),
        (366, 'transit', 'EWR.H', DATE '2026-12-09', '185247.22-EWR.H-LDJ01-65-G', 'by_route'),
        (367, 'transit', 'EWR.H', DATE '2026-12-09', '185248.22-EWR.H-LDJ01-66-G', 'by_route'),
        (368, 'transit', 'EWR.H', DATE '2026-12-09', '185685.22-EWR.H-LDJ01-030-G', 'by_route'),
        (664, 'transit', 'EWR.H', DATE '2026-12-09', '185296.22-EWR.H-PIT01-001-H', 'by_route'),
        (665, 'transit', 'EWR.H', DATE '2026-12-09', '185297.22-EWR.H-PIT01-002-H', 'by_route'),
        (666, 'transit', 'EWR.H', DATE '2026-12-09', '185298.22-EWR.H-PIT01-003-H', 'by_route'),
        (667, 'transit', 'EWR.H', DATE '2026-12-09', '185299.22-EWR.H-PIT01-004-H', 'by_route'),
        (668, 'transit', 'EWR.H', DATE '2026-12-09', '185300.22-EWR.H-PIT01-006-H', 'by_route'),
        (669, 'transit', 'EWR.H', DATE '2026-12-09', '185570.22-EWR.H-PIT01-007-H', 'by_route')
) AS v(chute_id, bundle_type, destination_warehouse, effective_date, route, sort_type)
WHERE NOT EXISTS (
    SELECT 1
    FROM public.chute_destination_resort existing
    WHERE existing.chute_id = v.chute_id
      AND existing.destination_warehouse IS NOT DISTINCT FROM v.destination_warehouse
      AND existing.effective_date IS NOT DISTINCT FROM v.effective_date
      AND existing.route IS NOT DISTINCT FROM v.route
      AND existing.sort_type IS NOT DISTINCT FROM v.sort_type
      AND existing.end_date IS NULL
);

INSERT INTO public.gofo_resort_plan (plan_name, uni_map_id, starts_at, note)
VALUES (
    '二次分拣模版1205',
    636,
    TIMESTAMPTZ '2026-12-08 16:30:00-05',
    'Zhangbo_Cheng saved 2026-12-08 07:33 ET. Segment B from ops day 2026-12-09. Replaces 二次分拣模版1105 (id 560).'
)
ON CONFLICT (plan_name) DO UPDATE
SET uni_map_id = EXCLUDED.uni_map_id,
    starts_at = EXCLUDED.starts_at,
    note = EXCLUDED.note;

-- added=[251, 252, 253, 254, 255, 256, 257, 258, 259, 260, 261, 262, 263, 264, 265, 266, 267, 268, 351, 353, 354, 355, 356, 357, 358, 359, 360, 361, 362, 363, 364, 365, 366, 367, 368, 664, 665, 666, 667, 668, 669] ended=[510, 511, 512, 513, 514, 515, 10101, 10201, 10301, 10401, 10501, 10601, 10701, 10801, 10901, 11001, 11101, 11201, 11301, 11401, 11501, 11601, 11701, 11801, 105201, 105301, 105401, 105501, 105601, 105701, 105801, 105901, 106001, 106101, 106201, 106301, 106401, 106501, 106601, 106701, 106801]
