--
-- PostgreSQL database dump
--

\restrict 0Ddl4WSsz4hT8Mg7juB2TBPDm1z4UC8ocgokcicVbAvrToxue7xuLHaikOljtG8

-- Dumped from database version 17.12
-- Dumped by pg_dump version 17.12

-- Started on 2026-12-23 15:48:43

SET statement_timeout = 0;
SET lock_timeout = 0;
SET idle_in_transaction_session_timeout = 0;
SET transaction_timeout = 0;
SET client_encoding = 'UTF8';
SET standard_conforming_strings = on;
SELECT pg_catalog.set_config('search_path', '', false);
SET check_function_bodies = false;
SET xmloption = content;
SET client_min_messages = warning;
SET row_security = off;

--
-- TOC entry 2 (class 3079 OID 31474)
-- Name: postgis; Type: EXTENSION; Schema: -; Owner: -
--

CREATE EXTENSION IF NOT EXISTS postgis WITH SCHEMA public;


--
-- TOC entry 5920 (class 0 OID 0)
-- Dependencies: 2
-- Name: EXTENSION postgis; Type: COMMENT; Schema: -; Owner: 
--

COMMENT ON EXTENSION postgis IS 'PostGIS geometry and geography spatial types and functions';


SET default_tablespace = '';

SET default_table_access_method = heap;

--
-- TOC entry 232 (class 1259 OID 32637)
-- Name: assembly_area; Type: TABLE; Schema: public; Owner: postgres
--

CREATE TABLE public.assembly_area (
    eaa_id integer NOT NULL,
    neighborhood_id integer,
    name character varying(150),
    net_area_sqm double precision,
    max_capacity integer,
    current_occupancy integer DEFAULT 0,
    status character varying(30) DEFAULT 'Active'::character varying,
    has_water boolean DEFAULT true,
    has_electricity boolean DEFAULT true,
    disability_access boolean DEFAULT true,
    geom public.geometry(Polygon,32636),
    CONSTRAINT assembly_area_status_check CHECK (((status)::text = ANY ((ARRAY['Planned'::character varying, 'Active'::character varying, 'Full'::character varying, 'Damaged_Closed'::character varying])::text[])))
);


ALTER TABLE public.assembly_area OWNER TO postgres;

--
-- TOC entry 231 (class 1259 OID 32636)
-- Name: assembly_area_eaa_id_seq; Type: SEQUENCE; Schema: public; Owner: postgres
--

CREATE SEQUENCE public.assembly_area_eaa_id_seq
    AS integer
    START WITH 1
    INCREMENT BY 1
    NO MINVALUE
    NO MAXVALUE
    CACHE 1;


ALTER SEQUENCE public.assembly_area_eaa_id_seq OWNER TO postgres;

--
-- TOC entry 5921 (class 0 OID 0)
-- Dependencies: 231
-- Name: assembly_area_eaa_id_seq; Type: SEQUENCE OWNED BY; Schema: public; Owner: postgres
--

ALTER SEQUENCE public.assembly_area_eaa_id_seq OWNED BY public.assembly_area.eaa_id;


--
-- TOC entry 228 (class 1259 OID 32611)
-- Name: building; Type: TABLE; Schema: public; Owner: postgres
--

CREATE TABLE public.building (
    building_id integer NOT NULL,
    neighborhood_id integer,
    building_type character varying(50),
    floor_count integer DEFAULT 1,
    estimated_residents integer DEFAULT 0,
    geom public.geometry(Polygon,32636)
);


ALTER TABLE public.building OWNER TO postgres;

--
-- TOC entry 227 (class 1259 OID 32610)
-- Name: building_building_id_seq; Type: SEQUENCE; Schema: public; Owner: postgres
--

CREATE SEQUENCE public.building_building_id_seq
    AS integer
    START WITH 1
    INCREMENT BY 1
    NO MINVALUE
    NO MAXVALUE
    CACHE 1;


ALTER SEQUENCE public.building_building_id_seq OWNER TO postgres;

--
-- TOC entry 5922 (class 0 OID 0)
-- Dependencies: 227
-- Name: building_building_id_seq; Type: SEQUENCE OWNED BY; Schema: public; Owner: postgres
--

ALTER SEQUENCE public.building_building_id_seq OWNED BY public.building.building_id;


--
-- TOC entry 236 (class 1259 OID 32666)
-- Name: inspection_log; Type: TABLE; Schema: public; Owner: postgres
--

CREATE TABLE public.inspection_log (
    log_id integer NOT NULL,
    eaa_id integer,
    team_id integer,
    inspection_time timestamp without time zone DEFAULT CURRENT_TIMESTAMP,
    reported_status character varying(30),
    damage_level character varying(20),
    notes text,
    CONSTRAINT inspection_log_damage_level_check CHECK (((damage_level)::text = ANY ((ARRAY['None'::character varying, 'Low'::character varying, 'Moderate'::character varying, 'Severe'::character varying])::text[])))
);


ALTER TABLE public.inspection_log OWNER TO postgres;

--
-- TOC entry 235 (class 1259 OID 32665)
-- Name: inspection_log_log_id_seq; Type: SEQUENCE; Schema: public; Owner: postgres
--

CREATE SEQUENCE public.inspection_log_log_id_seq
    AS integer
    START WITH 1
    INCREMENT BY 1
    NO MINVALUE
    NO MAXVALUE
    CACHE 1;


ALTER SEQUENCE public.inspection_log_log_id_seq OWNER TO postgres;

--
-- TOC entry 5923 (class 0 OID 0)
-- Dependencies: 235
-- Name: inspection_log_log_id_seq; Type: SEQUENCE OWNED BY; Schema: public; Owner: postgres
--

ALTER SEQUENCE public.inspection_log_log_id_seq OWNED BY public.inspection_log.log_id;


--
-- TOC entry 226 (class 1259 OID 32601)
-- Name: neighborhood; Type: TABLE; Schema: public; Owner: postgres
--

CREATE TABLE public.neighborhood (
    neighborhood_id integer NOT NULL,
    name character varying(100) NOT NULL,
    total_population integer DEFAULT 0,
    area_sqm double precision,
    geom public.geometry(MultiPolygon,32636)
);


ALTER TABLE public.neighborhood OWNER TO postgres;

--
-- TOC entry 225 (class 1259 OID 32600)
-- Name: neighborhood_neighborhood_id_seq; Type: SEQUENCE; Schema: public; Owner: postgres
--

CREATE SEQUENCE public.neighborhood_neighborhood_id_seq
    AS integer
    START WITH 1
    INCREMENT BY 1
    NO MINVALUE
    NO MAXVALUE
    CACHE 1;


ALTER SEQUENCE public.neighborhood_neighborhood_id_seq OWNER TO postgres;

--
-- TOC entry 5924 (class 0 OID 0)
-- Dependencies: 225
-- Name: neighborhood_neighborhood_id_seq; Type: SEQUENCE OWNED BY; Schema: public; Owner: postgres
--

ALTER SEQUENCE public.neighborhood_neighborhood_id_seq OWNED BY public.neighborhood.neighborhood_id;


--
-- TOC entry 234 (class 1259 OID 32657)
-- Name: response_team; Type: TABLE; Schema: public; Owner: postgres
--

CREATE TABLE public.response_team (
    team_id integer NOT NULL,
    team_code character varying(30) NOT NULL,
    agency_name character varying(100) NOT NULL,
    leader_name character varying(100),
    contact_phone character varying(30),
    assigned_zone character varying(100)
);


ALTER TABLE public.response_team OWNER TO postgres;

--
-- TOC entry 233 (class 1259 OID 32656)
-- Name: response_team_team_id_seq; Type: SEQUENCE; Schema: public; Owner: postgres
--

CREATE SEQUENCE public.response_team_team_id_seq
    AS integer
    START WITH 1
    INCREMENT BY 1
    NO MINVALUE
    NO MAXVALUE
    CACHE 1;


ALTER SEQUENCE public.response_team_team_id_seq OWNER TO postgres;

--
-- TOC entry 5925 (class 0 OID 0)
-- Dependencies: 233
-- Name: response_team_team_id_seq; Type: SEQUENCE OWNED BY; Schema: public; Owner: postgres
--

ALTER SEQUENCE public.response_team_team_id_seq OWNED BY public.response_team.team_id;


--
-- TOC entry 230 (class 1259 OID 32627)
-- Name: road_segment; Type: TABLE; Schema: public; Owner: postgres
--

CREATE TABLE public.road_segment (
    road_id integer NOT NULL,
    road_name character varying(150),
    road_type character varying(50),
    length_m double precision,
    is_accessible boolean DEFAULT true,
    geom public.geometry(LineString,32636)
);


ALTER TABLE public.road_segment OWNER TO postgres;

--
-- TOC entry 229 (class 1259 OID 32626)
-- Name: road_segment_road_id_seq; Type: SEQUENCE; Schema: public; Owner: postgres
--

CREATE SEQUENCE public.road_segment_road_id_seq
    AS integer
    START WITH 1
    INCREMENT BY 1
    NO MINVALUE
    NO MAXVALUE
    CACHE 1;


ALTER SEQUENCE public.road_segment_road_id_seq OWNER TO postgres;

--
-- TOC entry 5926 (class 0 OID 0)
-- Dependencies: 229
-- Name: road_segment_road_id_seq; Type: SEQUENCE OWNED BY; Schema: public; Owner: postgres
--

ALTER SEQUENCE public.road_segment_road_id_seq OWNED BY public.road_segment.road_id;


--
-- TOC entry 224 (class 1259 OID 32593)
-- Name: system_parameters; Type: TABLE; Schema: public; Owner: postgres
--

CREATE TABLE public.system_parameters (
    param_key character varying(50) NOT NULL,
    param_value numeric NOT NULL,
    unit character varying(20),
    description text
);


ALTER TABLE public.system_parameters OWNER TO postgres;

--
-- TOC entry 5727 (class 2604 OID 32640)
-- Name: assembly_area eaa_id; Type: DEFAULT; Schema: public; Owner: postgres
--

ALTER TABLE ONLY public.assembly_area ALTER COLUMN eaa_id SET DEFAULT nextval('public.assembly_area_eaa_id_seq'::regclass);


--
-- TOC entry 5722 (class 2604 OID 32614)
-- Name: building building_id; Type: DEFAULT; Schema: public; Owner: postgres
--

ALTER TABLE ONLY public.building ALTER COLUMN building_id SET DEFAULT nextval('public.building_building_id_seq'::regclass);


--
-- TOC entry 5734 (class 2604 OID 32669)
-- Name: inspection_log log_id; Type: DEFAULT; Schema: public; Owner: postgres
--

ALTER TABLE ONLY public.inspection_log ALTER COLUMN log_id SET DEFAULT nextval('public.inspection_log_log_id_seq'::regclass);


--
-- TOC entry 5720 (class 2604 OID 32604)
-- Name: neighborhood neighborhood_id; Type: DEFAULT; Schema: public; Owner: postgres
--

ALTER TABLE ONLY public.neighborhood ALTER COLUMN neighborhood_id SET DEFAULT nextval('public.neighborhood_neighborhood_id_seq'::regclass);


--
-- TOC entry 5733 (class 2604 OID 32660)
-- Name: response_team team_id; Type: DEFAULT; Schema: public; Owner: postgres
--

ALTER TABLE ONLY public.response_team ALTER COLUMN team_id SET DEFAULT nextval('public.response_team_team_id_seq'::regclass);


--
-- TOC entry 5725 (class 2604 OID 32630)
-- Name: road_segment road_id; Type: DEFAULT; Schema: public; Owner: postgres
--

ALTER TABLE ONLY public.road_segment ALTER COLUMN road_id SET DEFAULT nextval('public.road_segment_road_id_seq'::regclass);


--
-- TOC entry 5753 (class 2606 OID 32650)
-- Name: assembly_area assembly_area_pkey; Type: CONSTRAINT; Schema: public; Owner: postgres
--

ALTER TABLE ONLY public.assembly_area
    ADD CONSTRAINT assembly_area_pkey PRIMARY KEY (eaa_id);


--
-- TOC entry 5747 (class 2606 OID 32620)
-- Name: building building_pkey; Type: CONSTRAINT; Schema: public; Owner: postgres
--

ALTER TABLE ONLY public.building
    ADD CONSTRAINT building_pkey PRIMARY KEY (building_id);


--
-- TOC entry 5760 (class 2606 OID 32675)
-- Name: inspection_log inspection_log_pkey; Type: CONSTRAINT; Schema: public; Owner: postgres
--

ALTER TABLE ONLY public.inspection_log
    ADD CONSTRAINT inspection_log_pkey PRIMARY KEY (log_id);


--
-- TOC entry 5745 (class 2606 OID 32609)
-- Name: neighborhood neighborhood_pkey; Type: CONSTRAINT; Schema: public; Owner: postgres
--

ALTER TABLE ONLY public.neighborhood
    ADD CONSTRAINT neighborhood_pkey PRIMARY KEY (neighborhood_id);


--
-- TOC entry 5756 (class 2606 OID 32662)
-- Name: response_team response_team_pkey; Type: CONSTRAINT; Schema: public; Owner: postgres
--

ALTER TABLE ONLY public.response_team
    ADD CONSTRAINT response_team_pkey PRIMARY KEY (team_id);


--
-- TOC entry 5758 (class 2606 OID 32664)
-- Name: response_team response_team_team_code_key; Type: CONSTRAINT; Schema: public; Owner: postgres
--

ALTER TABLE ONLY public.response_team
    ADD CONSTRAINT response_team_team_code_key UNIQUE (team_code);


--
-- TOC entry 5751 (class 2606 OID 32635)
-- Name: road_segment road_segment_pkey; Type: CONSTRAINT; Schema: public; Owner: postgres
--

ALTER TABLE ONLY public.road_segment
    ADD CONSTRAINT road_segment_pkey PRIMARY KEY (road_id);


--
-- TOC entry 5742 (class 2606 OID 32599)
-- Name: system_parameters system_parameters_pkey; Type: CONSTRAINT; Schema: public; Owner: postgres
--

ALTER TABLE ONLY public.system_parameters
    ADD CONSTRAINT system_parameters_pkey PRIMARY KEY (param_key);


--
-- TOC entry 5754 (class 1259 OID 32689)
-- Name: idx_assembly_area_geom; Type: INDEX; Schema: public; Owner: postgres
--

CREATE INDEX idx_assembly_area_geom ON public.assembly_area USING gist (geom);


--
-- TOC entry 5748 (class 1259 OID 32687)
-- Name: idx_building_geom; Type: INDEX; Schema: public; Owner: postgres
--

CREATE INDEX idx_building_geom ON public.building USING gist (geom);


--
-- TOC entry 5743 (class 1259 OID 32686)
-- Name: idx_neighborhood_geom; Type: INDEX; Schema: public; Owner: postgres
--

CREATE INDEX idx_neighborhood_geom ON public.neighborhood USING gist (geom);


--
-- TOC entry 5749 (class 1259 OID 32688)
-- Name: idx_road_segment_geom; Type: INDEX; Schema: public; Owner: postgres
--

CREATE INDEX idx_road_segment_geom ON public.road_segment USING gist (geom);


--
-- TOC entry 5762 (class 2606 OID 32651)
-- Name: assembly_area assembly_area_neighborhood_id_fkey; Type: FK CONSTRAINT; Schema: public; Owner: postgres
--

ALTER TABLE ONLY public.assembly_area
    ADD CONSTRAINT assembly_area_neighborhood_id_fkey FOREIGN KEY (neighborhood_id) REFERENCES public.neighborhood(neighborhood_id) ON DELETE SET NULL;


--
-- TOC entry 5761 (class 2606 OID 32621)
-- Name: building building_neighborhood_id_fkey; Type: FK CONSTRAINT; Schema: public; Owner: postgres
--

ALTER TABLE ONLY public.building
    ADD CONSTRAINT building_neighborhood_id_fkey FOREIGN KEY (neighborhood_id) REFERENCES public.neighborhood(neighborhood_id) ON DELETE SET NULL;


--
-- TOC entry 5763 (class 2606 OID 32676)
-- Name: inspection_log inspection_log_eaa_id_fkey; Type: FK CONSTRAINT; Schema: public; Owner: postgres
--

ALTER TABLE ONLY public.inspection_log
    ADD CONSTRAINT inspection_log_eaa_id_fkey FOREIGN KEY (eaa_id) REFERENCES public.assembly_area(eaa_id) ON DELETE CASCADE;


--
-- TOC entry 5764 (class 2606 OID 32681)
-- Name: inspection_log inspection_log_team_id_fkey; Type: FK CONSTRAINT; Schema: public; Owner: postgres
--

ALTER TABLE ONLY public.inspection_log
    ADD CONSTRAINT inspection_log_team_id_fkey FOREIGN KEY (team_id) REFERENCES public.response_team(team_id) ON DELETE SET NULL;


-- Completed on 2026-12-23 15:48:43

--
-- PostgreSQL database dump complete
--

\unrestrict 0Ddl4WSsz4hT8Mg7juB2TBPDm1z4UC8ocgokcicVbAvrToxue7xuLHaikOljtG8

