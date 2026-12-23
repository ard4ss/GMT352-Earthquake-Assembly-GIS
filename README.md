# Geospatial Analysis of Emergency Assembly Area Accessibility and Capacity in Çankaya, Ankara
**Course:** GMT 352 – Geographical Information Systems (Hacettepe University)  
**Instructor:** Dr. Berk Anbaroğlu  
**Student:** Arda Samed ÖZKILIÇ (2230674019)  

---

## 1. Project Schedule & Milestones
- [x] **Week 1 (8 Dec):** GitHub repository setup, UN SDG investigation, Problem Definition, Legal/Ethical aspects, and Requirements – I.
- [x] **Week 2 (15 Dec):** Requirements – II, Mini-world & Actors, ER Diagram (min. 5 entities), and 3 UML Diagrams.
- [x] **Week 3 (22 Dec):** PostgreSQL/PostGIS database realization (200+ records per table), real-life dataset integration, and spatial SQL queries.
- [ ] **Final (27 Dec):** Final report (max 10 pages) submission via `hadi`.

---

## 2. Investigation of UN Sustainable Development Goals (UN SDGs)
This project directly aligns with **UN SDG 11: Sustainable Cities and Communities** (*Make cities and human settlements inclusive, safe, resilient and sustainable*):

* **Target 11.5:** *By 2030, significantly reduce the number of deaths and the number of people affected by disasters.*  
  * **System Contribution:** Identifies neighborhoods with insufficient emergency assembly capacity and high seismic vulnerability to prevent overcrowding and secondary casualties after an earthquake.
* **Target 11.7:** *By 2030, provide universal access to safe, inclusive and accessible, green and public spaces, in particular for women and children, older persons and persons with disabilities.*  
  * **System Contribution:** Evaluates network-based walking distances (e.g., 500-meter threshold) from residential buildings to open public assembly areas, highlighting spatial gaps for vulnerable populations.
* **Target 11.b:** *Substantially increase the number of cities and human settlements adopting and implementing integrated policies and plans towards inclusion, resource efficiency, and resilience to disasters.*  
  * **Measurable Indicators:** Proportion of urban population living within a 500m walking distance of a designated assembly area; per capita usable area ($\text{m}^2/\text{person}$) compared against national disaster management standards.

---

## 3. Problem Definition
Rapid urbanization and high building density in central districts of Ankara (specifically **Çankaya**) create critical challenges for post-earthquake evacuation. While municipal authorities designate parks, schoolyards, and open spaces as Emergency Assembly Areas (EAAs), two major spatial problems persist:
1. **Capacity Mismatch:** High-density residential neighborhoods often exceed the physical carrying capacity of nearby assembly zones.
2. **Accessibility Barriers:** Straight-line (Euclidean) distance calculations fail to reflect real pedestrian travel times due to road network topology, slopes, and blocked corridors.

**Objective:** Design and implement a spatial database and GIS workflow that integrates real-world road networks, building footprints, and assembly polygons to evaluate service coverage, detect underserved populations, and support disaster response teams.

---

## 4. Legal and Ethical Aspects
* **Regulatory Compliance (AFAD Standards):** According to the Disaster and Emergency Management Presidency of Türkiye (AFAD) guidelines, emergency assembly areas must provide a minimum net usable area of **$1.5\text{ to }2.5\text{ m}^2$ per person**, maintain safe distance from collapse-prone structures, and connect to primary transportation arteries.
* **Data Privacy & KVKK (Law No. 6698):** When modeling citizen locations, household densities, or vulnerable individuals requiring evacuation assistance, personal identifiable information (PII) must be anonymized and aggregated at the building or neighborhood level to comply with Turkish Personal Data Protection Law (KVKK).
* **Open Data Licensing:** Real-world spatial layers retrieved from OpenStreetMap (OSM) are used under the **Open Database License (ODbL)** with proper attribution.
* **Social Equity & Accessibility Ethics:** Spatial optimization algorithms must not prioritize only high-income or central zones. The system explicitly incorporates accessibility attributes (e.g., wheelchair access, slope constraints, basic utility availability) to ensure equitable protection for elderly, disabled, and socio-economically vulnerable citizens.

---

## 5. System Requirements – I (Initial Functional & Data Requirements)
1. **Spatial Data Storage:** The system shall store vector geometries (points, polylines, polygons) using a spatial database (PostgreSQL/PostGIS) in a unified coordinate reference system (e.g., WGS 84 / UTM Zone 36N - EPSG:32636).
2. **Capacity Evaluation:** The system shall calculate the maximum population capacity of each assembly area based on its net usable area ($\text{m}^2$) and standard per-capita space thresholds.
3. **Network Accessibility Analysis:** The system shall compute pedestrian travel distances along the road network between residential buildings and the nearest available assembly area.
4. **Deficit Identification:** The system shall identify buildings and neighborhoods located outside the 500-meter safe walking threshold or assigned to over-capacity assembly zones.
5. **Status & Infrastructure Tracking:** The system shall record real-time operational status (e.g., *Active, Full, Damaged/Closed*) and essential facilities (water, electricity, sanitation, disability access) for each assembly area.

---

## 6. Literature Review (Scopus-Indexed Reference)
* **Reference:** Gerdan, S., & Özdemir, E. (2022). *Evaluation of emergency assembly areas in terms of accessibility and capacity using GIS: A case study of Kocaeli, Türkiye.* International Journal of Disaster Risk Reduction, 77, 103064. (Indexed in Scopus).
* **Key Findings & Utilization in System Design:**
  1. **Network-Based Walking Threshold:** The study demonstrates that Euclidean buffer zones overestimate accessibility in dense urban fabrics; instead, a **500-meter pedestrian road-network distance** provides a realistic evacuation benchmark. This finding directly defines our spatial accessibility query threshold and road-network entity modeling.
  2. **Per-Capita Area & Infrastructure Attributes:** The authors establish a minimum net area requirement of **$1.5\text{ m}^2/\text{person}$** alongside essential facility criteria (water, electricity, sanitation, and barrier-free access). These parameters are directly integrated as core attributes and capacity constraints in our `AssemblyArea` database entity.

---

## 7. Mini-World Description & Stakeholders (Actors)
The mini-world represents the post-earthquake emergency evacuation and assembly infrastructure of **Çankaya District, Ankara**. It models the spatial and operational relationships between administrative neighborhoods, residential buildings, pedestrian road segments, designated Emergency Assembly Areas (EAAs), municipal inspection teams, and citizens. After a seismic event, citizens evacuate residential buildings via the pedestrian road network toward the nearest suitable EAA. Each EAA has a physical polygon boundary, a maximum capacity calculated at **$1.5\text{ m}^2/\text{person}$**, basic utility infrastructure, and a dynamic operational status updated by field response teams.

### Stakeholders & System Usage
1. **Citizens (Evacuees):** Query the system to locate the nearest active assembly area within a 500-meter walking distance, check real-time occupancy status, and verify barrier-free (wheelchair/elderly) accessibility.
2. **AFAD & Municipal Disaster Response Teams (Field Inspectors):** Conduct on-site assessments after an earthquake, update operational statuses (*Active, Full, Damaged/Closed*), and report infrastructure outages (water, electricity, sanitation).
3. **Urban Planners & GIS Analysts (Decision Makers):** Analyze spatial coverage gaps, identify neighborhoods with per-capita area deficits, and propose new assembly zones in underserved areas.
4. **System / Database Administrator:** Maintains spatial data integrity (EPSG:32636), updates OpenStreetMap road/building layers, and manages role-based access control.

---

## 8. System Requirements – II (Detailed Functional & Spatial Requirements)
6. **Spatial Relationship Modeling:** The database shall maintain topological and spatial relationships between `Neighborhood` (Polygon), `Building` (Polygon), `RoadSegment` (LineString), and `AssemblyArea` (Polygon) entities.
7. **Dynamic Occupancy Tracking:** The system shall track current evacuee counts against maximum capacity and automatically flag an assembly area as `Full` when occupancy reaches 100%.
8. **Inspection & Audit Logging:** Every status or infrastructure change made by a `ResponseTeam` shall be logged in an `InspectionLog` entity with a timestamp and damage severity rating.
9. **Multi-Criteria Filtering:** Users shall be able to filter assembly areas by operational status, remaining capacity, disability access, and utility availability.
10. **Deficit Reporting:** The system shall aggregate building populations per neighborhood to compute neighborhood-level assembly capacity surplus or deficit.

---

## 9. Entity–Relationship (ER) Design (6 Entities)
Our conceptual and logical database schema consists of **6 core entities** (exceeding the minimum 5-entity requirement):
1. **`NEIGHBORHOOD`** (`neighborhood_id` PK, `name`, `total_population`, `area_sqm`, `geom` Polygon)
2. **`BUILDING`** (`building_id` PK, `neighborhood_id` FK, `building_type`, `floor_count`, `estimated_residents`, `geom` Polygon)
3. **`ROAD_SEGMENT`** (`road_id` PK, `road_name`, `road_type`, `length_m`, `is_accessible`, `geom` LineString)
4. **`ASSEMBLY_AREA`** (`eaa_id` PK, `neighborhood_id` FK, `name`, `net_area_sqm`, `max_capacity`, `current_occupancy`, `status`, `has_water`, `has_electricity`, `disability_access`, `geom` Polygon)
5. **`RESPONSE_TEAM`** (`team_id` PK, `team_code`, `agency_name`, `leader_name`, `contact_phone`, `assigned_zone`)
6. **`INSPECTION_LOG`** (`log_id` PK, `eaa_id` FK, `team_id` FK, `inspection_time`, `reported_status`, `damage_level`, `notes`)

```mermaid
erDiagram
    NEIGHBORHOOD ||--o{ BUILDING : contains
    NEIGHBORHOOD ||--o{ ASSEMBLY_AREA : hosts
    BUILDING }o--o{ ROAD_SEGMENT : connects_via
    ASSEMBLY_AREA }o--o{ ROAD_SEGMENT : accessible_by
    ASSEMBLY_AREA ||--o{ INSPECTION_LOG : evaluated_in
    RESPONSE_TEAM ||--o{ INSPECTION_LOG : submits

    NEIGHBORHOOD {
        int neighborhood_id PK
        string name
        int total_population
        float area_sqm
        geometry geom
    }
    BUILDING {
        int building_id PK
        int neighborhood_id FK
        string building_type
        int floor_count
        int estimated_residents
        geometry geom
    }
    ROAD_SEGMENT {
        int road_id PK
        string road_name
        string road_type
        float length_m
        boolean is_accessible
        geometry geom
    }
    ASSEMBLY_AREA {
        int eaa_id PK
        int neighborhood_id FK
        string name
        float net_area_sqm
        int max_capacity
        int current_occupancy
        string status
        boolean has_water
        boolean has_electricity
        boolean disability_access
        geometry geom
    }
    RESPONSE_TEAM {
        int team_id PK
        string team_code
        string agency_name
        string leader_name
        string contact_phone
        string assigned_zone
    }
    INSPECTION_LOG {
        int log_id PK
        int eaa_id FK
        int team_id FK
        timestamp inspection_time
        string reported_status
        string damage_level
        string notes
    }
```
---

## 10. System Design Diagrams (UML)
All high-resolution diagram files (`.png`) are stored in the [`diagrams/`](./diagrams) directory.

### 10.1 Class Diagram
![Class Diagram](./diagrams/class_diagram.png)

### 10.2 State Machine Diagram (Assembly Area Lifecycle)
![State Machine Diagram](./diagrams/state_machine_diagram.png)

### 10.3 Use-Case Diagram
![Use-Case Diagram](./diagrams/use_case_diagram.png)

## Database Design & Spatial Analysis (PostgreSQL / PostGIS)

This project uses **PostgreSQL 17** with **PostGIS** (`EPSG:32636` - WGS 84 / UTM Zone 36N) to manage and analyze Emergency Assembly Areas (EAA) in Çankaya, Ankara.

### Database Schema (`database/schema.sql`)
The database consists of 7 tables with GiST spatial indexes:
- `neighborhood` (200 records)
- `building` (500 real OSM records)
- `road_segment` (400 real OSM records)
- `assembly_area` (250 real OSM park/open area records)
- `response_team` (210 synthetic records)
- `inspection_log` (250 synthetic records)
- `system_parameters` (stores dynamic thresholds such as 500m walking distance)

### Data Loading (`database/load_data.py`)
Real-world OpenStreetMap (OSM) data for Çankaya, Ankara is automatically fetched and loaded using Python (`osmnx`, `geopandas`, `sqlalchemy`, `geoalchemy2`).

### Spatial SQL Queries (`database/queries.sql`)
Five spatial queries were implemented and tested in pgAdmin 4:
1. Critical buildings located beyond the 500m walking distance (`ST_DWithin`).
2. Nearest active assembly area and distance calculation (`ST_Distance`, `<->` KNN operator).
3. Neighborhood-level capacity adequacy and deficit analysis (`ST_Intersects`).
4. Priority intervention list based on inspection logs and damage levels (`ST_Centroid`, `ST_AsText`).
5. Accessible assembly areas (water, electricity, disability access) and their 500m connected road network length.

Query output screenshots are available in `database/screenshots/`.
