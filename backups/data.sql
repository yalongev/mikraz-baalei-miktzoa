--
-- PostgreSQL database dump
--

\restrict fbYuzfpFKKup6bcbZrkQP2Ch7IrwtE7JmkmWZAUOccgvEWMSNrVmXSBHirldLkg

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
-- Data for Name: lead_sources; Type: TABLE DATA; Schema: biz; Owner: -
--

COPY biz.lead_sources (id, channel, name, cost, started_at) FROM stdin;
1	elevator	פרסום במעליות	0.00	\N
2	campaign	קמפיין אינטרנטי	0.00	\N
3	ai_referral	הפניה ממנוע AI	0.00	\N
4	organic	אורגני	0.00	\N
\.


--
-- Data for Name: customers; Type: TABLE DATA; Schema: biz; Owner: -
--

COPY biz.customers (id, full_name, phone, email, city, address, source_id, created_at) FROM stdin;
\.


--
-- Data for Name: trades; Type: TABLE DATA; Schema: biz; Owner: -
--

COPY biz.trades (id, name, version, status, created_at) FROM stdin;
1	הנדימן	V1	setup	2026-12-12 23:03:40.403186+00
2	אינסטלציה	V1	setup	2026-12-12 23:03:40.403186+00
3	חשמל	V1	setup	2026-12-12 23:03:40.403186+00
4	צבע	V1	setup	2026-12-12 23:03:40.403186+00
5	וילונות	V1	setup	2026-12-12 23:03:40.403186+00
\.


--
-- Data for Name: jobs; Type: TABLE DATA; Schema: biz; Owner: -
--

COPY biz.jobs (id, customer_id, trade_id, description, photos, city, urgency, status, awarded_bid_id, created_at, closes_at) FROM stdin;
\.


--
-- Data for Name: pros; Type: TABLE DATA; Schema: biz; Owner: -
--

COPY biz.pros (id, trade_id, full_name, phone, email, areas, tier, rating, status, created_at) FROM stdin;
\.


--
-- Data for Name: bids; Type: TABLE DATA; Schema: biz; Owner: -
--

COPY biz.bids (id, job_id, pro_id, price, available_at, note, lead_fee, status, created_at) FROM stdin;
\.


--
-- Data for Name: methodology_notes; Type: TABLE DATA; Schema: ops; Owner: -
--

COPY ops.methodology_notes (id, created_at, source_project, stage, insight, evidence, used_in_lecture) FROM stdin;
1	2026-12-12 23:43:40.843191+00	יזמות - מכרז לבעלי מקצוע	שלד ניהול	הגדרת סוד וגיבוי לילי לקחה כ-30 דקות ו-5 ניסיונות (כתובת לא תקינה, סיסמה בפרויקט הלא נכון, אי-התאמת גרסה). לבעל עסק לא טכני זה חסם; בתבנית ההטמעה צריך מדריך מצולם צעד-צעד או שהשלב יבוצע על ידי המטמיע.	journal/2026-12.md, 2026-12-13	f
\.


--
-- Data for Name: skills; Type: TABLE DATA; Schema: ops; Owner: -
--

COPY ops.skills (id, name, version, project, repo_path) FROM stdin;
\.


--
-- Data for Name: skill_runs; Type: TABLE DATA; Schema: ops; Owner: -
--

COPY ops.skill_runs (id, skill_id, started_at, duration_ms, input_summary, output_summary, success, score, error, note) FROM stdin;
\.


--
-- Name: lead_sources_id_seq; Type: SEQUENCE SET; Schema: biz; Owner: -
--

SELECT pg_catalog.setval('biz.lead_sources_id_seq', 4, true);


--
-- Name: trades_id_seq; Type: SEQUENCE SET; Schema: biz; Owner: -
--

SELECT pg_catalog.setval('biz.trades_id_seq', 5, true);


--
-- Name: methodology_notes_id_seq; Type: SEQUENCE SET; Schema: ops; Owner: -
--

SELECT pg_catalog.setval('ops.methodology_notes_id_seq', 1, true);


--
-- Name: skill_runs_id_seq; Type: SEQUENCE SET; Schema: ops; Owner: -
--

SELECT pg_catalog.setval('ops.skill_runs_id_seq', 1, false);


--
-- Name: skills_id_seq; Type: SEQUENCE SET; Schema: ops; Owner: -
--

SELECT pg_catalog.setval('ops.skills_id_seq', 1, false);


--
-- PostgreSQL database dump complete
--

\unrestrict fbYuzfpFKKup6bcbZrkQP2Ch7IrwtE7JmkmWZAUOccgvEWMSNrVmXSBHirldLkg

