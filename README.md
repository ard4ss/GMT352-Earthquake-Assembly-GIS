# Geospatial Analysis of Emergency Assembly Area Accessibility and Capacity in Çankaya, Ankara
**Course:** GMT 352 – Geographical Information Systems (Hacettepe University)  
**Instructor:** Dr. Berk Anbaroğlu  
**Student:** Arda Samed ÖZKILIÇ (2230674019)  

---

## 1. Project Schedule & Milestones
- [x] **Week 1 (8 Dec):** GitHub repository setup, UN SDG investigation, Problem Definition, Legal/Ethical aspects, and Requirements – I.
- [ ] **Week 2 (15 Dec):** Requirements – II, Mini-world & Actors, ER Diagram (min. 5 entities), and 3 UML Diagrams.
- [ ] **Week 3 (22 Dec):** PostgreSQL/PostGIS database realization (200+ records per table), real-life dataset integration, and spatial SQL queries.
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
