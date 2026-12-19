--
-- PostgreSQL database dump
--

\restrict Xgp2AXWHGdXrkWjZQdx6wSgqZQX3fD7XYZMfciQPibPAhSNftHnyuCWfsltJ3sT

-- Dumped from database version 17.12
-- Dumped by pg_dump version 17.12 (Ubuntu 17.12-1.pgdg26.04+1)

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
-- Name: biz; Type: SCHEMA; Schema: -; Owner: -
--

CREATE SCHEMA biz;


--
-- Name: ops; Type: SCHEMA; Schema: -; Owner: -
--

CREATE SCHEMA ops;


SET default_tablespace = '';

SET default_table_access_method = heap;

--
-- Name: bids; Type: TABLE; Schema: biz; Owner: -
--

CREATE TABLE biz.bids (
    id uuid DEFAULT gen_random_uuid() NOT NULL,
    job_id uuid,
    pro_id uuid,
    price numeric(10,2),
    available_at timestamp with time zone,
    note text,
    lead_fee numeric(10,2),
    status text DEFAULT 'submitted'::text,
    created_at timestamp with time zone DEFAULT now(),
    CONSTRAINT bids_status_check CHECK ((status = ANY (ARRAY['submitted'::text, 'won'::text, 'lost'::text, 'withdrawn'::text])))
);


--
-- Name: customers; Type: TABLE; Schema: biz; Owner: -
--

CREATE TABLE biz.customers (
    id uuid DEFAULT gen_random_uuid() NOT NULL,
    full_name text,
    phone text NOT NULL,
    email text,
    city text,
    address text,
    source_id integer,
    created_at timestamp with time zone DEFAULT now()
);


--
-- Name: jobs; Type: TABLE; Schema: biz; Owner: -
--

CREATE TABLE biz.jobs (
    id uuid DEFAULT gen_random_uuid() NOT NULL,
    customer_id uuid,
    trade_id integer,
    description text NOT NULL,
    photos text[],
    city text,
    urgency text DEFAULT 'normal'::text,
    status text DEFAULT 'open'::text,
    awarded_bid_id uuid,
    created_at timestamp with time zone DEFAULT now(),
    closes_at timestamp with time zone,
    CONSTRAINT jobs_status_check CHECK ((status = ANY (ARRAY['open'::text, 'bidding'::text, 'awarded'::text, 'done'::text, 'cancelled'::text]))),
    CONSTRAINT jobs_urgency_check CHECK ((urgency = ANY (ARRAY['urgent'::text, 'normal'::text, 'flexible'::text])))
);


--
-- Name: lead_sources; Type: TABLE; Schema: biz; Owner: -
--

CREATE TABLE biz.lead_sources (
    id integer NOT NULL,
    channel text NOT NULL,
    name text NOT NULL,
    cost numeric(10,2) DEFAULT 0,
    started_at date,
    CONSTRAINT lead_sources_channel_check CHECK ((channel = ANY (ARRAY['elevator'::text, 'campaign'::text, 'ai_referral'::text, 'organic'::text, 'other'::text])))
);


--
-- Name: lead_sources_id_seq; Type: SEQUENCE; Schema: biz; Owner: -
--

CREATE SEQUENCE biz.lead_sources_id_seq
    AS integer
    START WITH 1
    INCREMENT BY 1
    NO MINVALUE
    NO MAXVALUE
    CACHE 1;


--
-- Name: lead_sources_id_seq; Type: SEQUENCE OWNED BY; Schema: biz; Owner: -
--

ALTER SEQUENCE biz.lead_sources_id_seq OWNED BY biz.lead_sources.id;


--
-- Name: pros; Type: TABLE; Schema: biz; Owner: -
--

CREATE TABLE biz.pros (
    id uuid DEFAULT gen_random_uuid() NOT NULL,
    trade_id integer,
    full_name text NOT NULL,
    phone text NOT NULL,
    email text,
    areas text[],
    tier smallint DEFAULT 3,
    rating numeric(3,2),
    status text DEFAULT 'candidate'::text,
    created_at timestamp with time zone DEFAULT now(),
    CONSTRAINT pros_status_check CHECK ((status = ANY (ARRAY['candidate'::text, 'active'::text, 'blocked'::text]))),
    CONSTRAINT pros_tier_check CHECK (((tier >= 1) AND (tier <= 5)))
);


--
-- Name: trades; Type: TABLE; Schema: biz; Owner: -
--

CREATE TABLE biz.trades (
    id integer NOT NULL,
    name text NOT NULL,
    version text DEFAULT 'V1'::text NOT NULL,
    status text DEFAULT 'setup'::text NOT NULL,
    created_at timestamp with time zone DEFAULT now(),
    CONSTRAINT trades_status_check CHECK ((status = ANY (ARRAY['setup'::text, 'active'::text, 'paused'::text])))
);


--
-- Name: trades_id_seq; Type: SEQUENCE; Schema: biz; Owner: -
--

CREATE SEQUENCE biz.trades_id_seq
    AS integer
    START WITH 1
    INCREMENT BY 1
    NO MINVALUE
    NO MAXVALUE
    CACHE 1;


--
-- Name: trades_id_seq; Type: SEQUENCE OWNED BY; Schema: biz; Owner: -
--

ALTER SEQUENCE biz.trades_id_seq OWNED BY biz.trades.id;


--
-- Name: methodology_notes; Type: TABLE; Schema: ops; Owner: -
--

CREATE TABLE ops.methodology_notes (
    id bigint NOT NULL,
    created_at timestamp with time zone DEFAULT now(),
    source_project text NOT NULL,
    stage text,
    insight text NOT NULL,
    evidence text,
    used_in_lecture boolean DEFAULT false
);


--
-- Name: methodology_notes_id_seq; Type: SEQUENCE; Schema: ops; Owner: -
--

CREATE SEQUENCE ops.methodology_notes_id_seq
    START WITH 1
    INCREMENT BY 1
    NO MINVALUE
    NO MAXVALUE
    CACHE 1;


--
-- Name: methodology_notes_id_seq; Type: SEQUENCE OWNED BY; Schema: ops; Owner: -
--

ALTER SEQUENCE ops.methodology_notes_id_seq OWNED BY ops.methodology_notes.id;


--
-- Name: skill_runs; Type: TABLE; Schema: ops; Owner: -
--

CREATE TABLE ops.skill_runs (
    id bigint NOT NULL,
    skill_id integer,
    started_at timestamp with time zone DEFAULT now(),
    duration_ms integer,
    input_summary text,
    output_summary text,
    success boolean,
    score smallint,
    error text,
    note text,
    CONSTRAINT skill_runs_score_check CHECK (((score >= 1) AND (score <= 5)))
);


--
-- Name: skills; Type: TABLE; Schema: ops; Owner: -
--

CREATE TABLE ops.skills (
    id integer NOT NULL,
    name text NOT NULL,
    version text NOT NULL,
    project text NOT NULL,
    repo_path text
);


--
-- Name: skill_health; Type: VIEW; Schema: ops; Owner: -
--

CREATE VIEW ops.skill_health WITH (security_invoker='true') AS
 SELECT s.name,
    s.version,
    count(r.id) AS runs,
    round((avg(
        CASE
            WHEN r.success THEN 1
            ELSE 0
        END) * (100)::numeric), 1) AS success_pct,
    round(avg(r.score), 2) AS avg_score,
    round(avg(r.duration_ms)) AS avg_ms
   FROM (ops.skills s
     LEFT JOIN ops.skill_runs r ON ((r.skill_id = s.id)))
  GROUP BY s.name, s.version;


--
-- Name: skill_runs_id_seq; Type: SEQUENCE; Schema: ops; Owner: -
--

CREATE SEQUENCE ops.skill_runs_id_seq
    START WITH 1
    INCREMENT BY 1
    NO MINVALUE
    NO MAXVALUE
    CACHE 1;


--
-- Name: skill_runs_id_seq; Type: SEQUENCE OWNED BY; Schema: ops; Owner: -
--

ALTER SEQUENCE ops.skill_runs_id_seq OWNED BY ops.skill_runs.id;


--
-- Name: skills_id_seq; Type: SEQUENCE; Schema: ops; Owner: -
--

CREATE SEQUENCE ops.skills_id_seq
    AS integer
    START WITH 1
    INCREMENT BY 1
    NO MINVALUE
    NO MAXVALUE
    CACHE 1;


--
-- Name: skills_id_seq; Type: SEQUENCE OWNED BY; Schema: ops; Owner: -
--

ALTER SEQUENCE ops.skills_id_seq OWNED BY ops.skills.id;


--
-- Name: lead_sources id; Type: DEFAULT; Schema: biz; Owner: -
--

ALTER TABLE ONLY biz.lead_sources ALTER COLUMN id SET DEFAULT nextval('biz.lead_sources_id_seq'::regclass);


--
-- Name: trades id; Type: DEFAULT; Schema: biz; Owner: -
--

ALTER TABLE ONLY biz.trades ALTER COLUMN id SET DEFAULT nextval('biz.trades_id_seq'::regclass);


--
-- Name: methodology_notes id; Type: DEFAULT; Schema: ops; Owner: -
--

ALTER TABLE ONLY ops.methodology_notes ALTER COLUMN id SET DEFAULT nextval('ops.methodology_notes_id_seq'::regclass);


--
-- Name: skill_runs id; Type: DEFAULT; Schema: ops; Owner: -
--

ALTER TABLE ONLY ops.skill_runs ALTER COLUMN id SET DEFAULT nextval('ops.skill_runs_id_seq'::regclass);


--
-- Name: skills id; Type: DEFAULT; Schema: ops; Owner: -
--

ALTER TABLE ONLY ops.skills ALTER COLUMN id SET DEFAULT nextval('ops.skills_id_seq'::regclass);


--
-- Name: bids bids_job_id_pro_id_key; Type: CONSTRAINT; Schema: biz; Owner: -
--

ALTER TABLE ONLY biz.bids
    ADD CONSTRAINT bids_job_id_pro_id_key UNIQUE (job_id, pro_id);


--
-- Name: bids bids_pkey; Type: CONSTRAINT; Schema: biz; Owner: -
--

ALTER TABLE ONLY biz.bids
    ADD CONSTRAINT bids_pkey PRIMARY KEY (id);


--
-- Name: customers customers_pkey; Type: CONSTRAINT; Schema: biz; Owner: -
--

ALTER TABLE ONLY biz.customers
    ADD CONSTRAINT customers_pkey PRIMARY KEY (id);


--
-- Name: jobs jobs_pkey; Type: CONSTRAINT; Schema: biz; Owner: -
--

ALTER TABLE ONLY biz.jobs
    ADD CONSTRAINT jobs_pkey PRIMARY KEY (id);


--
-- Name: lead_sources lead_sources_pkey; Type: CONSTRAINT; Schema: biz; Owner: -
--

ALTER TABLE ONLY biz.lead_sources
    ADD CONSTRAINT lead_sources_pkey PRIMARY KEY (id);


--
-- Name: pros pros_pkey; Type: CONSTRAINT; Schema: biz; Owner: -
--

ALTER TABLE ONLY biz.pros
    ADD CONSTRAINT pros_pkey PRIMARY KEY (id);


--
-- Name: trades trades_name_key; Type: CONSTRAINT; Schema: biz; Owner: -
--

ALTER TABLE ONLY biz.trades
    ADD CONSTRAINT trades_name_key UNIQUE (name);


--
-- Name: trades trades_pkey; Type: CONSTRAINT; Schema: biz; Owner: -
--

ALTER TABLE ONLY biz.trades
    ADD CONSTRAINT trades_pkey PRIMARY KEY (id);


--
-- Name: methodology_notes methodology_notes_pkey; Type: CONSTRAINT; Schema: ops; Owner: -
--

ALTER TABLE ONLY ops.methodology_notes
    ADD CONSTRAINT methodology_notes_pkey PRIMARY KEY (id);


--
-- Name: skill_runs skill_runs_pkey; Type: CONSTRAINT; Schema: ops; Owner: -
--

ALTER TABLE ONLY ops.skill_runs
    ADD CONSTRAINT skill_runs_pkey PRIMARY KEY (id);


--
-- Name: skills skills_name_version_key; Type: CONSTRAINT; Schema: ops; Owner: -
--

ALTER TABLE ONLY ops.skills
    ADD CONSTRAINT skills_name_version_key UNIQUE (name, version);


--
-- Name: skills skills_pkey; Type: CONSTRAINT; Schema: ops; Owner: -
--

ALTER TABLE ONLY ops.skills
    ADD CONSTRAINT skills_pkey PRIMARY KEY (id);


--
-- Name: bids_job_id_idx; Type: INDEX; Schema: biz; Owner: -
--

CREATE INDEX bids_job_id_idx ON biz.bids USING btree (job_id);


--
-- Name: jobs_trade_id_status_idx; Type: INDEX; Schema: biz; Owner: -
--

CREATE INDEX jobs_trade_id_status_idx ON biz.jobs USING btree (trade_id, status);


--
-- Name: pros_trade_id_status_idx; Type: INDEX; Schema: biz; Owner: -
--

CREATE INDEX pros_trade_id_status_idx ON biz.pros USING btree (trade_id, status);


--
-- Name: skill_runs_skill_id_started_at_idx; Type: INDEX; Schema: ops; Owner: -
--

CREATE INDEX skill_runs_skill_id_started_at_idx ON ops.skill_runs USING btree (skill_id, started_at DESC);


--
-- Name: bids bids_job_id_fkey; Type: FK CONSTRAINT; Schema: biz; Owner: -
--

ALTER TABLE ONLY biz.bids
    ADD CONSTRAINT bids_job_id_fkey FOREIGN KEY (job_id) REFERENCES biz.jobs(id) ON DELETE CASCADE;


--
-- Name: bids bids_pro_id_fkey; Type: FK CONSTRAINT; Schema: biz; Owner: -
--

ALTER TABLE ONLY biz.bids
    ADD CONSTRAINT bids_pro_id_fkey FOREIGN KEY (pro_id) REFERENCES biz.pros(id);


--
-- Name: customers customers_source_id_fkey; Type: FK CONSTRAINT; Schema: biz; Owner: -
--

ALTER TABLE ONLY biz.customers
    ADD CONSTRAINT customers_source_id_fkey FOREIGN KEY (source_id) REFERENCES biz.lead_sources(id);


--
-- Name: jobs jobs_awarded_bid_fk; Type: FK CONSTRAINT; Schema: biz; Owner: -
--

ALTER TABLE ONLY biz.jobs
    ADD CONSTRAINT jobs_awarded_bid_fk FOREIGN KEY (awarded_bid_id) REFERENCES biz.bids(id);


--
-- Name: jobs jobs_customer_id_fkey; Type: FK CONSTRAINT; Schema: biz; Owner: -
--

ALTER TABLE ONLY biz.jobs
    ADD CONSTRAINT jobs_customer_id_fkey FOREIGN KEY (customer_id) REFERENCES biz.customers(id);


--
-- Name: jobs jobs_trade_id_fkey; Type: FK CONSTRAINT; Schema: biz; Owner: -
--

ALTER TABLE ONLY biz.jobs
    ADD CONSTRAINT jobs_trade_id_fkey FOREIGN KEY (trade_id) REFERENCES biz.trades(id);


--
-- Name: pros pros_trade_id_fkey; Type: FK CONSTRAINT; Schema: biz; Owner: -
--

ALTER TABLE ONLY biz.pros
    ADD CONSTRAINT pros_trade_id_fkey FOREIGN KEY (trade_id) REFERENCES biz.trades(id);


--
-- Name: skill_runs skill_runs_skill_id_fkey; Type: FK CONSTRAINT; Schema: ops; Owner: -
--

ALTER TABLE ONLY ops.skill_runs
    ADD CONSTRAINT skill_runs_skill_id_fkey FOREIGN KEY (skill_id) REFERENCES ops.skills(id);


--
-- Name: bids; Type: ROW SECURITY; Schema: biz; Owner: -
--

ALTER TABLE biz.bids ENABLE ROW LEVEL SECURITY;

--
-- Name: customers; Type: ROW SECURITY; Schema: biz; Owner: -
--

ALTER TABLE biz.customers ENABLE ROW LEVEL SECURITY;

--
-- Name: jobs; Type: ROW SECURITY; Schema: biz; Owner: -
--

ALTER TABLE biz.jobs ENABLE ROW LEVEL SECURITY;

--
-- Name: lead_sources; Type: ROW SECURITY; Schema: biz; Owner: -
--

ALTER TABLE biz.lead_sources ENABLE ROW LEVEL SECURITY;

--
-- Name: pros; Type: ROW SECURITY; Schema: biz; Owner: -
--

ALTER TABLE biz.pros ENABLE ROW LEVEL SECURITY;

--
-- Name: trades; Type: ROW SECURITY; Schema: biz; Owner: -
--

ALTER TABLE biz.trades ENABLE ROW LEVEL SECURITY;

--
-- Name: methodology_notes; Type: ROW SECURITY; Schema: ops; Owner: -
--

ALTER TABLE ops.methodology_notes ENABLE ROW LEVEL SECURITY;

--
-- Name: skill_runs; Type: ROW SECURITY; Schema: ops; Owner: -
--

ALTER TABLE ops.skill_runs ENABLE ROW LEVEL SECURITY;

--
-- Name: skills; Type: ROW SECURITY; Schema: ops; Owner: -
--

ALTER TABLE ops.skills ENABLE ROW LEVEL SECURITY;

--
-- PostgreSQL database dump complete
--

\unrestrict Xgp2AXWHGdXrkWjZQdx6wSgqZQX3fD7XYZMfciQPibPAhSNftHnyuCWfsltJ3sT

