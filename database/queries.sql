-- ============================================================
-- GMT 352 - 5 Spatial SQL Queries (PostGIS / EPSG:32636)
-- Generalizable Earthquake Assembly Area Analysis
-- ============================================================

-- QUERY 1: Critical Buildings Beyond 500m Walking Distance
SELECT 
    b.building_id,
    b.building_type,
    b.floor_count,
    b.estimated_residents
FROM building b
WHERE NOT EXISTS (
    SELECT 1 
    FROM assembly_area a
    WHERE a.status = 'Active'
      AND ST_DWithin(
          b.geom, 
          a.geom, 
          (SELECT param_value FROM system_parameters WHERE param_key = 'max_walking_distance')
      )
)
ORDER BY b.estimated_residents DESC
LIMIT 20;

-- QUERY 2: Nearest Active Assembly Area and Distance Analysis
SELECT DISTINCT ON (b.building_id)
    b.building_id,
    b.estimated_residents,
    a.eaa_id,
    a.name AS nearest_assembly_area,
    ROUND(ST_Distance(b.geom, a.geom)::numeric, 2) AS distance_meters,
    (a.max_capacity - a.current_occupancy) AS remaining_capacity
FROM building b
CROSS JOIN LATERAL (
    SELECT eaa_id, name, max_capacity, current_occupancy, geom
    FROM assembly_area
    WHERE status = 'Active'
    ORDER BY b.geom <-> geom
    LIMIT 1
) a
ORDER BY b.building_id, distance_meters ASC
LIMIT 20;

-- QUERY 3: Neighborhood Capacity Balance & Deficit Analysis
SELECT 
    n.neighborhood_id,
    n.name AS neighborhood_name,
    n.total_population,
    COUNT(a.eaa_id) AS assembly_area_count,
    COALESCE(SUM(a.max_capacity), 0) AS total_max_capacity,
    (COALESCE(SUM(a.max_capacity), 0) - n.total_population) AS capacity_balance
FROM neighborhood n
LEFT JOIN assembly_area a 
    ON ST_Intersects(n.geom, a.geom) AND a.status = 'Active'
GROUP BY n.neighborhood_id, n.name, n.total_population
ORDER BY capacity_balance ASC
LIMIT 20;

-- QUERY 4: Priority Intervention List Based on Inspection Logs
SELECT 
    a.eaa_id,
    a.name AS assembly_area_name,
    a.status,
    l.damage_level,
    t.team_code,
    t.agency_name,
    l.inspection_time,
    ST_AsText(ST_Centroid(a.geom)) AS center_coords_utm
FROM assembly_area a
JOIN inspection_log l ON a.eaa_id = l.eaa_id
JOIN response_team t ON l.team_id = t.team_id
WHERE l.damage_level IN ('Moderate', 'Severe')
ORDER BY l.inspection_time DESC
LIMIT 20;

-- QUERY 5: Accessible Assembly Areas & 500m Connected Road Network Length
SELECT 
    a.eaa_id,
    a.name AS assembly_area_name,
    ROUND(a.net_area_sqm::numeric, 2) AS net_area_sqm,
    a.max_capacity,
    COUNT(r.road_id) AS connected_road_segments,
    ROUND(COALESCE(SUM(r.length_m), 0)::numeric, 2) AS total_accessible_road_length_m
FROM assembly_area a
LEFT JOIN road_segment r 
    ON ST_DWithin(a.geom, r.geom, 500) AND r.is_accessible = TRUE
WHERE a.status = 'Active' 
  AND a.has_water = TRUE 
  AND a.has_electricity = TRUE 
  AND a.disability_access = TRUE
GROUP BY a.eaa_id, a.name, a.net_area_sqm, a.max_capacity
ORDER BY total_accessible_road_length_m DESC
LIMIT 20;