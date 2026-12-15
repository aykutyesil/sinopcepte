--
-- PostgreSQL database dump
--


-- Dumped from database version 18.1
-- Dumped by pg_dump version 18.1

SET statement_timeout = 0;
SET lock_timeout = 0;
SET idle_in_transaction_session_timeout = 0;
SET client_encoding = 'UTF8';
SET standard_conforming_strings = on;
SELECT pg_catalog.set_config('search_path', '', false);
SET check_function_bodies = false;
SET xmloption = content;
SET client_min_messages = warning;
SET row_security = off;

SET default_tablespace = '';

SET default_table_access_method = heap;

--
-- Name: app_notification; Type: TABLE; Schema: public; Owner: -
--

CREATE TABLE public.app_notification (
    id character varying(64) NOT NULL,
    recipient_handle character varying(64),
    type character varying(32) NOT NULL,
    title character varying(200) NOT NULL,
    body text NOT NULL,
    time_label character varying(64) NOT NULL,
    read boolean DEFAULT false NOT NULL,
    href character varying(200),
    action_label character varying(100),
    created_at timestamp with time zone DEFAULT now() NOT NULL
);


--
-- Name: app_user; Type: TABLE; Schema: public; Owner: -
--

CREATE TABLE public.app_user (
    id bigint NOT NULL,
    username character varying(64) NOT NULL,
    password_hash character varying(100) NOT NULL,
    role character varying(16) NOT NULL,
    created_at timestamp with time zone DEFAULT now() NOT NULL,
    email character varying(254),
    avatar character varying(16) DEFAULT 'marti'::character varying NOT NULL,
    bio character varying(160),
    instagram character varying(30),
    checkin_visibility character varying(8) DEFAULT 'PUBLIC'::character varying NOT NULL,
    anonymous_mode boolean DEFAULT false NOT NULL,
    kvkk_accepted_at timestamp with time zone,
    kvkk_version character varying(32),
    phone character varying(32),
    badges_json text DEFAULT '["📍 Sinoplu"]'::text NOT NULL,
    school character varying(80),
    department character varying(80),
    hobbies character varying(400),
    interests character varying(400),
    likes character varying(400),
    CONSTRAINT app_user_checkin_visibility_chk CHECK (((checkin_visibility)::text = ANY ((ARRAY['PUBLIC'::character varying, 'HIDDEN'::character varying])::text[]))),
    CONSTRAINT app_user_email_lowercase_chk CHECK (((email IS NULL) OR ((email)::text = lower((email)::text)))),
    CONSTRAINT app_user_role_chk CHECK (((role)::text = ANY ((ARRAY['ADMIN'::character varying, 'USER'::character varying])::text[]))),
    CONSTRAINT app_user_username_lowercase_chk CHECK (((username)::text = lower((username)::text)))
);


--
-- Name: app_user_id_seq; Type: SEQUENCE; Schema: public; Owner: -
--

CREATE SEQUENCE public.app_user_id_seq
    START WITH 1
    INCREMENT BY 1
    NO MINVALUE
    NO MAXVALUE
    CACHE 1;


--
-- Name: app_user_id_seq; Type: SEQUENCE OWNED BY; Schema: public; Owner: -
--

ALTER SEQUENCE public.app_user_id_seq OWNED BY public.app_user.id;


--
-- Name: business_lead; Type: TABLE; Schema: public; Owner: -
--

CREATE TABLE public.business_lead (
    id character varying(16) NOT NULL,
    venue_name character varying(120) NOT NULL,
    contact_name character varying(80) NOT NULL,
    phone character varying(20) NOT NULL,
    service character varying(16) NOT NULL,
    item_id character varying(64),
    note character varying(500) DEFAULT ''::character varying NOT NULL,
    status character varying(16) DEFAULT 'NEW'::character varying NOT NULL,
    created_at timestamp with time zone DEFAULT now() NOT NULL,
    CONSTRAINT business_lead_service_check CHECK (((service)::text = ANY ((ARRAY['sinopcepte'::character varying, 'google'::character varying, 'paket'::character varying, 'diger'::character varying])::text[]))),
    CONSTRAINT business_lead_status_check CHECK (((status)::text = ANY ((ARRAY['NEW'::character varying, 'CONTACTED'::character varying, 'DONE'::character varying, 'REJECTED'::character varying])::text[])))
);


--
-- Name: campus_note; Type: TABLE; Schema: public; Owner: -
--

CREATE TABLE public.campus_note (
    id character varying(64) NOT NULL,
    author_handle character varying(64) NOT NULL,
    author_name character varying(100) NOT NULL,
    author_avatar character varying(32) DEFAULT 'student'::character varying NOT NULL,
    faculty character varying(150) NOT NULL,
    department character varying(150) NOT NULL,
    course_code character varying(32) NOT NULL,
    course_name character varying(150) NOT NULL,
    term character varying(32) DEFAULT 'Güz'::character varying NOT NULL,
    exam_type character varying(32) DEFAULT 'Vize'::character varying NOT NULL,
    title character varying(250) NOT NULL,
    description text,
    file_url character varying(500) NOT NULL,
    file_name character varying(250) NOT NULL,
    file_size character varying(32) DEFAULT '1.5 MB'::character varying NOT NULL,
    like_count integer DEFAULT 0 NOT NULL,
    download_count integer DEFAULT 0 NOT NULL,
    created_at timestamp with time zone DEFAULT now() NOT NULL
);


--
-- Name: campus_note_like; Type: TABLE; Schema: public; Owner: -
--

CREATE TABLE public.campus_note_like (
    id bigint NOT NULL,
    note_id character varying(64) NOT NULL,
    user_handle character varying(64) NOT NULL,
    created_at timestamp with time zone DEFAULT now() NOT NULL
);


--
-- Name: campus_note_like_id_seq; Type: SEQUENCE; Schema: public; Owner: -
--

CREATE SEQUENCE public.campus_note_like_id_seq
    START WITH 1
    INCREMENT BY 1
    NO MINVALUE
    NO MAXVALUE
    CACHE 1;


--
-- Name: campus_note_like_id_seq; Type: SEQUENCE OWNED BY; Schema: public; Owner: -
--

ALTER SEQUENCE public.campus_note_like_id_seq OWNED BY public.campus_note_like.id;


--
-- Name: confession; Type: TABLE; Schema: public; Owner: -
--

CREATE TABLE public.confession (
    id character varying(64) NOT NULL,
    author_handle character varying(64) NOT NULL,
    alias_name character varying(100) NOT NULL,
    alias_avatar character varying(32) DEFAULT 'marti'::character varying NOT NULL,
    venue_id character varying(64),
    venue_title character varying(200),
    category character varying(32) DEFAULT 'gece'::character varying NOT NULL,
    body text NOT NULL,
    fire_count integer DEFAULT 0 NOT NULL,
    laugh_count integer DEFAULT 0 NOT NULL,
    shock_count integer DEFAULT 0 NOT NULL,
    heart_count integer DEFAULT 0 NOT NULL,
    report_count integer DEFAULT 0 NOT NULL,
    hidden boolean DEFAULT false NOT NULL,
    created_at timestamp with time zone DEFAULT now() NOT NULL
);


--
-- Name: confession_comment; Type: TABLE; Schema: public; Owner: -
--

CREATE TABLE public.confession_comment (
    id character varying(64) NOT NULL,
    confession_id character varying(64) NOT NULL,
    author_handle character varying(64) NOT NULL,
    alias_name character varying(100) NOT NULL,
    alias_avatar character varying(32) DEFAULT 'marti'::character varying NOT NULL,
    is_anonymous boolean DEFAULT true NOT NULL,
    body character varying(300) NOT NULL,
    created_at timestamp with time zone DEFAULT now() NOT NULL
);


--
-- Name: confession_reaction; Type: TABLE; Schema: public; Owner: -
--

CREATE TABLE public.confession_reaction (
    id bigint NOT NULL,
    confession_id character varying(64) NOT NULL,
    user_handle character varying(64) NOT NULL,
    reaction_type character varying(16) NOT NULL
);


--
-- Name: confession_reaction_id_seq; Type: SEQUENCE; Schema: public; Owner: -
--

CREATE SEQUENCE public.confession_reaction_id_seq
    START WITH 1
    INCREMENT BY 1
    NO MINVALUE
    NO MAXVALUE
    CACHE 1;


--
-- Name: confession_reaction_id_seq; Type: SEQUENCE OWNED BY; Schema: public; Owner: -
--

ALTER SEQUENCE public.confession_reaction_id_seq OWNED BY public.confession_reaction.id;


--
-- Name: feature_flag; Type: TABLE; Schema: public; Owner: -
--

CREATE TABLE public.feature_flag (
    flag_key character varying(32) NOT NULL,
    enabled boolean DEFAULT false NOT NULL,
    updated_by character varying(64),
    updated_at timestamp with time zone DEFAULT now() NOT NULL
);


--
-- Name: flyway_schema_history; Type: TABLE; Schema: public; Owner: -
--

CREATE TABLE public.flyway_schema_history (
    installed_rank integer NOT NULL,
    version character varying(50),
    description character varying(200) NOT NULL,
    type character varying(20) NOT NULL,
    script character varying(1000) NOT NULL,
    checksum integer,
    installed_by character varying(100) NOT NULL,
    installed_on timestamp without time zone DEFAULT now() NOT NULL,
    execution_time integer NOT NULL,
    success boolean NOT NULL
);


--
-- Name: item; Type: TABLE; Schema: public; Owner: -
--

CREATE TABLE public.item (
    id character varying(64) NOT NULL,
    category character varying(16) NOT NULL,
    title character varying(200) NOT NULL,
    badge character varying(200),
    location character varying(300),
    description text,
    phone character varying(32),
    wa character varying(32),
    rating character varying(8),
    map_url character varying(1000),
    sort_order integer NOT NULL,
    owner_handle character varying(64),
    photos_json text DEFAULT '[]'::text NOT NULL,
    menu_json text DEFAULT '[]'::text NOT NULL,
    lat double precision,
    lng double precision,
    CONSTRAINT item_category_chk CHECK (((category)::text = ANY ((ARRAY['mekan'::character varying, 'tekel'::character varying, 'taksi'::character varying, 'eczane'::character varying, 'cicek'::character varying, 'yemek'::character varying, 'kahvalti'::character varying, 'kahve'::character varying, 'cocuk'::character varying, 'plaj'::character varying, 'gezi'::character varying])::text[])))
);


--
-- Name: job_listing; Type: TABLE; Schema: public; Owner: -
--

CREATE TABLE public.job_listing (
    id character varying(64) NOT NULL,
    kind character varying(16) NOT NULL,
    category character varying(32) NOT NULL,
    title character varying(150) NOT NULL,
    description text,
    location character varying(120) DEFAULT 'Sinop Merkez'::character varying NOT NULL,
    budget character varying(60),
    contact_phone character varying(32),
    author_handle character varying(64) NOT NULL,
    author_avatar character varying(32) DEFAULT 'default'::character varying NOT NULL,
    status character varying(16) DEFAULT 'open'::character varying NOT NULL,
    created_at timestamp with time zone DEFAULT now() NOT NULL
);


--
-- Name: live_event; Type: TABLE; Schema: public; Owner: -
--

CREATE TABLE public.live_event (
    id character varying(64) NOT NULL,
    title character varying(200) NOT NULL,
    venue character varying(200),
    location character varying(300),
    date_label character varying(100),
    badge character varying(200),
    description text,
    wa character varying(32),
    sort_order integer NOT NULL
);


--
-- Name: notification_user_state; Type: TABLE; Schema: public; Owner: -
--

CREATE TABLE public.notification_user_state (
    notification_id character varying(64) NOT NULL,
    user_handle character varying(64) NOT NULL,
    read boolean DEFAULT false NOT NULL,
    hidden boolean DEFAULT false NOT NULL
);


--
-- Name: okeye4_join_request; Type: TABLE; Schema: public; Owner: -
--

CREATE TABLE public.okeye4_join_request (
    id character varying(64) NOT NULL,
    lobby_id character varying(64) NOT NULL,
    applicant_handle character varying(64) NOT NULL,
    applicant_name character varying(100) NOT NULL,
    applicant_avatar character varying(32) NOT NULL,
    applicant_trust_score integer DEFAULT 95 NOT NULL,
    applicant_phone character varying(32),
    note character varying(300),
    status character varying(20) DEFAULT 'PENDING'::character varying NOT NULL,
    created_at timestamp with time zone DEFAULT now() NOT NULL
);


--
-- Name: okeye4_lobby; Type: TABLE; Schema: public; Owner: -
--

CREATE TABLE public.okeye4_lobby (
    id character varying(64) NOT NULL,
    category character varying(32) NOT NULL,
    title character varying(200) NOT NULL,
    venue character varying(200) NOT NULL,
    district character varying(100) NOT NULL,
    current_players integer NOT NULL,
    max_players integer NOT NULL,
    start_time character varying(64) NOT NULL,
    expires_in character varying(64) NOT NULL,
    host_handle character varying(64) NOT NULL,
    host_name character varying(100) NOT NULL,
    host_avatar character varying(32) NOT NULL,
    host_trust_score integer DEFAULT 95 NOT NULL,
    host_badge character varying(100) DEFAULT 'Sinoplu Üye'::character varying NOT NULL,
    host_phone character varying(32),
    host_wa character varying(32),
    note text,
    status character varying(20) DEFAULT 'OPEN'::character varying NOT NULL,
    created_at timestamp with time zone DEFAULT now() NOT NULL
);


--
-- Name: password_reset_token; Type: TABLE; Schema: public; Owner: -
--

CREATE TABLE public.password_reset_token (
    id bigint NOT NULL,
    token character varying(100) NOT NULL,
    user_id bigint NOT NULL,
    email character varying(150) NOT NULL,
    expires_at timestamp with time zone NOT NULL,
    used boolean DEFAULT false NOT NULL,
    created_at timestamp with time zone DEFAULT now() NOT NULL
);


--
-- Name: password_reset_token_id_seq; Type: SEQUENCE; Schema: public; Owner: -
--

CREATE SEQUENCE public.password_reset_token_id_seq
    START WITH 1
    INCREMENT BY 1
    NO MINVALUE
    NO MAXVALUE
    CACHE 1;


--
-- Name: password_reset_token_id_seq; Type: SEQUENCE OWNED BY; Schema: public; Owner: -
--

ALTER SEQUENCE public.password_reset_token_id_seq OWNED BY public.password_reset_token.id;


--
-- Name: pharmacy_duty; Type: TABLE; Schema: public; Owner: -
--

CREATE TABLE public.pharmacy_duty (
    id bigint NOT NULL,
    duty_date date NOT NULL,
    name character varying(200) NOT NULL,
    address character varying(500),
    phone character varying(40),
    phone_formatted character varying(20),
    map_url character varying(1000),
    lat double precision,
    lng double precision,
    updated_at timestamp with time zone NOT NULL
);


--
-- Name: pharmacy_duty_id_seq; Type: SEQUENCE; Schema: public; Owner: -
--

CREATE SEQUENCE public.pharmacy_duty_id_seq
    START WITH 1
    INCREMENT BY 1
    NO MINVALUE
    NO MAXVALUE
    CACHE 1;


--
-- Name: pharmacy_duty_id_seq; Type: SEQUENCE OWNED BY; Schema: public; Owner: -
--

ALTER SEQUENCE public.pharmacy_duty_id_seq OWNED BY public.pharmacy_duty.id;


--
-- Name: post; Type: TABLE; Schema: public; Owner: -
--

CREATE TABLE public.post (
    id character varying(40) NOT NULL,
    author_handle character varying(64) NOT NULL,
    author_avatar character varying(40) DEFAULT 'default'::character varying NOT NULL,
    body character varying(280) NOT NULL,
    created_at timestamp with time zone DEFAULT now() NOT NULL,
    parent_id character varying(40)
);


--
-- Name: post_reaction; Type: TABLE; Schema: public; Owner: -
--

CREATE TABLE public.post_reaction (
    id bigint NOT NULL,
    post_id character varying(40) NOT NULL,
    handle character varying(64) NOT NULL,
    kind character varying(8) NOT NULL,
    created_at timestamp with time zone DEFAULT now() NOT NULL,
    CONSTRAINT post_reaction_kind_check CHECK (((kind)::text = ANY ((ARRAY['like'::character varying, 'repost'::character varying])::text[])))
);


--
-- Name: post_reaction_id_seq; Type: SEQUENCE; Schema: public; Owner: -
--

CREATE SEQUENCE public.post_reaction_id_seq
    START WITH 1
    INCREMENT BY 1
    NO MINVALUE
    NO MAXVALUE
    CACHE 1;


--
-- Name: post_reaction_id_seq; Type: SEQUENCE OWNED BY; Schema: public; Owner: -
--

ALTER SEQUENCE public.post_reaction_id_seq OWNED BY public.post_reaction.id;


--
-- Name: spring_session; Type: TABLE; Schema: public; Owner: -
--

CREATE TABLE public.spring_session (
    primary_id character(36) NOT NULL,
    session_id character(36) NOT NULL,
    creation_time bigint NOT NULL,
    last_access_time bigint NOT NULL,
    max_inactive_interval integer NOT NULL,
    expiry_time bigint NOT NULL,
    principal_name character varying(100)
);


--
-- Name: spring_session_attributes; Type: TABLE; Schema: public; Owner: -
--

CREATE TABLE public.spring_session_attributes (
    session_primary_id character(36) NOT NULL,
    attribute_name character varying(200) NOT NULL,
    attribute_bytes bytea NOT NULL
);


--
-- Name: taxi_lobby; Type: TABLE; Schema: public; Owner: -
--

CREATE TABLE public.taxi_lobby (
    id character varying(64) NOT NULL,
    host_handle character varying(64) NOT NULL,
    host_name character varying(100) NOT NULL,
    host_avatar character varying(32) DEFAULT 'student'::character varying NOT NULL,
    host_phone character varying(32),
    destination character varying(150) NOT NULL,
    departure_point character varying(150) NOT NULL,
    departure_time character varying(64) NOT NULL,
    total_seats integer DEFAULT 4 NOT NULL,
    occupied_seats integer DEFAULT 1 NOT NULL,
    estimated_fare character varying(64),
    note text,
    status character varying(32) DEFAULT 'OPEN'::character varying NOT NULL,
    created_at timestamp with time zone DEFAULT now() NOT NULL
);


--
-- Name: taxi_lobby_member; Type: TABLE; Schema: public; Owner: -
--

CREATE TABLE public.taxi_lobby_member (
    id bigint NOT NULL,
    lobby_id character varying(64) NOT NULL,
    user_handle character varying(64) NOT NULL,
    user_name character varying(100) NOT NULL,
    user_avatar character varying(32) DEFAULT 'student'::character varying NOT NULL,
    user_phone character varying(32),
    joined_at timestamp with time zone DEFAULT now() NOT NULL
);


--
-- Name: taxi_lobby_member_id_seq; Type: SEQUENCE; Schema: public; Owner: -
--

CREATE SEQUENCE public.taxi_lobby_member_id_seq
    START WITH 1
    INCREMENT BY 1
    NO MINVALUE
    NO MAXVALUE
    CACHE 1;


--
-- Name: taxi_lobby_member_id_seq; Type: SEQUENCE OWNED BY; Schema: public; Owner: -
--

ALTER SEQUENCE public.taxi_lobby_member_id_seq OWNED BY public.taxi_lobby_member.id;


--
-- Name: uploaded_image; Type: TABLE; Schema: public; Owner: -
--

CREATE TABLE public.uploaded_image (
    id character varying(40) NOT NULL,
    owner_handle character varying(64) NOT NULL,
    content_type character varying(20) NOT NULL,
    data bytea NOT NULL,
    created_at timestamp with time zone DEFAULT now() NOT NULL
);


--
-- Name: user_follow; Type: TABLE; Schema: public; Owner: -
--

CREATE TABLE public.user_follow (
    follower_id bigint NOT NULL,
    followee_id bigint NOT NULL,
    created_at timestamp with time zone DEFAULT now() NOT NULL,
    CONSTRAINT user_follow_self_chk CHECK ((follower_id <> followee_id))
);


--
-- Name: venue_checkin; Type: TABLE; Schema: public; Owner: -
--

CREATE TABLE public.venue_checkin (
    id character varying(64) NOT NULL,
    item_id character varying(64) NOT NULL,
    handle character varying(64) NOT NULL,
    display_name character varying(100) NOT NULL,
    avatar character varying(32) NOT NULL,
    note character varying(200),
    mood character varying(64),
    checked_in_at timestamp with time zone DEFAULT now() NOT NULL
);


--
-- Name: venue_claim_request; Type: TABLE; Schema: public; Owner: -
--

CREATE TABLE public.venue_claim_request (
    id character varying(64) NOT NULL,
    item_id character varying(64) NOT NULL,
    venue_title character varying(200) NOT NULL,
    user_handle character varying(64) NOT NULL,
    phone character varying(32),
    note text,
    status character varying(20) DEFAULT 'PENDING'::character varying NOT NULL,
    created_at timestamp with time zone DEFAULT now() NOT NULL,
    phone_matches_venue boolean DEFAULT false NOT NULL
);


--
-- Name: app_user id; Type: DEFAULT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.app_user ALTER COLUMN id SET DEFAULT nextval('public.app_user_id_seq'::regclass);


--
-- Name: campus_note_like id; Type: DEFAULT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.campus_note_like ALTER COLUMN id SET DEFAULT nextval('public.campus_note_like_id_seq'::regclass);


--
-- Name: confession_reaction id; Type: DEFAULT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.confession_reaction ALTER COLUMN id SET DEFAULT nextval('public.confession_reaction_id_seq'::regclass);


--
-- Name: password_reset_token id; Type: DEFAULT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.password_reset_token ALTER COLUMN id SET DEFAULT nextval('public.password_reset_token_id_seq'::regclass);


--
-- Name: pharmacy_duty id; Type: DEFAULT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.pharmacy_duty ALTER COLUMN id SET DEFAULT nextval('public.pharmacy_duty_id_seq'::regclass);


--
-- Name: post_reaction id; Type: DEFAULT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.post_reaction ALTER COLUMN id SET DEFAULT nextval('public.post_reaction_id_seq'::regclass);


--
-- Name: taxi_lobby_member id; Type: DEFAULT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.taxi_lobby_member ALTER COLUMN id SET DEFAULT nextval('public.taxi_lobby_member_id_seq'::regclass);


--
-- Data for Name: app_notification; Type: TABLE DATA; Schema: public; Owner: -
--

COPY public.app_notification (id, recipient_handle, type, title, body, time_label, read, href, action_label, created_at) FROM stdin;
n-1	deniz	claim	Mekan Sahipliğiniz Onaylandı! 👑	"Nihavent Restaurant Pub" mekanının onaylı patronu oldunuz. Menü ve etkinlikleri güncelleyebilirsiniz.	1 saat önce	f	/mekan/m-2	Mekanı Yönet	2026-12-14 21:09:42.328696+03
n-2	bugra	okeye4_request	Yeni Masa Başvurusu Geldi!	@mert "Akşam Cezaevi Çay Bahçesinde Düz Okey" masanıza katılmak istiyor.	15 dk önce	f	/okeye4	Başvuruyu Gör	2026-12-14 21:54:42.328696+03
n-3	gokce	checkin	Arkadaşın Mathiday's Social'da! 📍	@selin az önce Mathiday's Social mekanına check-in yaptı.	35 dk önce	t	/mekan/m-1	Kimler Orada?	2026-12-14 21:34:42.328696+03
n-4	\N	live_event	Canlı Maç Yayını Bu Akşam! ⚽	Galatasaray - Amed SK karşılaşması dev ekranda Nihavent Pub'da canlı yayında.	Bugün	f	/mekan/m-2	Detayları Gör	2026-12-14 19:09:42.328696+03
\.


--
-- Data for Name: app_user; Type: TABLE DATA; Schema: public; Owner: -
--

COPY public.app_user (id, username, password_hash, role, created_at, email, avatar, bio, instagram, checkin_visibility, anonymous_mode, kvkk_accepted_at, kvkk_version, phone, badges_json, school, department, hobbies, interests, likes) FROM stdin;
1	admin	$2a$10$BIC1iops9eaiNEE9GRhw/OeRAP02Am56Z7O6.376Zq3gQQWLd/C66	ADMIN	2026-12-14 22:09:42.322139+03	admin@ornek.test	marti	\N	\N	PUBLIC	f	\N	\N	\N	[]	\N	\N	\N	\N	\N
2	aykut	$2a$10$BIC1iops9eaiNEE9GRhw/OeRAP02Am56Z7O6.376Zq3gQQWLd/C66	ADMIN	2026-12-14 22:09:42.328696+03	aykut@ornek.test	fener	SinopCepte Kurucusu & Sistem Yöneticisi.	\N	PUBLIC	f	\N	\N	\N	["🛡️ Sistem Yöneticisi (Admin)", "⚡ Kurucu"]	\N	\N	\N	\N	\N
3	deniz	$2a$10$BIC1iops9eaiNEE9GRhw/OeRAP02Am56Z7O6.376Zq3gQQWLd/C66	USER	2026-12-14 22:09:42.328696+03	deniz@ornek.test	marti	Karadeniz aşığı, Sinop sokak lezzetleri ve deniz tutkunu.	\N	PUBLIC	f	\N	\N	\N	["📍 Sinoplu", "👑 Mekan Sahibi (Patron)"]	\N	\N	\N	\N	\N
4	berk	$2a$10$BIC1iops9eaiNEE9GRhw/OeRAP02Am56Z7O6.376Zq3gQQWLd/C66	USER	2026-12-14 22:09:42.328696+03	berk@ornek.test	hamsi	Mathiday's Social İşletmecisi. Hafta sonu DJ ve kokteyl geceleri.	\N	PUBLIC	f	\N	\N	\N	["👑 Mekan Sahibi (Patron)", "📍 Sinoplu"]	\N	\N	\N	\N	\N
5	burkay	$2a$10$BIC1iops9eaiNEE9GRhw/OeRAP02Am56Z7O6.376Zq3gQQWLd/C66	USER	2026-12-14 22:09:42.328696+03	burkay@ornek.test	marti	🎧 DJ & Müzik Direktörü @ Mathiday's Social. Sinop sahillerinde elektronik & chill ritimler.	\N	PUBLIC	f	\N	\N	\N	["👑 Mathiday's Mayor'ı", "🎵 DJ & Sahne"]	\N	\N	\N	\N	\N
6	can	$2a$10$BIC1iops9eaiNEE9GRhw/OeRAP02Am56Z7O6.376Zq3gQQWLd/C66	USER	2026-12-14 22:09:42.328696+03	can@ornek.test	kale	Cem's Burger Kurucusu & Gurme Burger Şefi.	\N	PUBLIC	f	\N	\N	\N	["👑 Mekan Sahibi (Patron)", "🍔 Burger Üstadı"]	\N	\N	\N	\N	\N
7	gokce	$2a$10$BIC1iops9eaiNEE9GRhw/OeRAP02Am56Z7O6.376Zq3gQQWLd/C66	USER	2026-12-14 22:09:42.328696+03	gokce@ornek.test	yunus	Karakum sahilinde gün batımı ve kahve aşığı.	\N	PUBLIC	f	\N	\N	\N	["🌊 Karakum Sakini", "☕ Kahve Müdavimi"]	\N	\N	\N	\N	\N
8	selin	$2a$10$BIC1iops9eaiNEE9GRhw/OeRAP02Am56Z7O6.376Zq3gQQWLd/C66	USER	2026-12-14 22:09:42.328696+03	selin@ornek.test	denizkabugu	Sinop Üniversitesi öğrencisi. Kampüs ve Karakum arası mekik dokur.	\N	PUBLIC	f	\N	\N	\N	["🎓 Sinop Üni", "☕ Kahve Aşığı"]	\N	\N	\N	\N	\N
9	emre	$2a$10$BIC1iops9eaiNEE9GRhw/OeRAP02Am56Z7O6.376Zq3gQQWLd/C66	USER	2026-12-14 22:09:42.328696+03	emre@ornek.test	fener	Sinop Merkez Gece Nöbetçi Taksi. Güvenli ve hızlı ulaşım.	\N	PUBLIC	f	\N	\N	\N	["🚕 Merkez Taksi", "🌙 Gece Vardiyası"]	\N	\N	\N	\N	\N
10	zeynep	$2a$10$BIC1iops9eaiNEE9GRhw/OeRAP02Am56Z7O6.376Zq3gQQWLd/C66	USER	2026-12-14 22:09:42.328696+03	zeynep@ornek.test	yelkenli	Tarihi Cezaevi ve kale surları fotoğrafçısı.	\N	PUBLIC	f	\N	\N	\N	["📸 Şehir Fotoğrafçısı", "📍 Sinoplu"]	\N	\N	\N	\N	\N
11	mert	$2a$10$BIC1iops9eaiNEE9GRhw/OeRAP02Am56Z7O6.376Zq3gQQWLd/C66	USER	2026-12-14 22:09:42.328696+03	mert@ornek.test	marti	Akşamları okey ve masa tenisi turnuvaları.	\N	PUBLIC	f	\N	\N	\N	["🎲 Okey Üstadı", "☕ Çay Tiryakisi"]	\N	\N	\N	\N	\N
12	melis	$2a$10$BIC1iops9eaiNEE9GRhw/OeRAP02Am56Z7O6.376Zq3gQQWLd/C66	USER	2026-12-14 22:09:42.328696+03	melis@ornek.test	hamsi	Sinop yarımadasında bisiklet turları ve doğa yürüyüşleri.	\N	PUBLIC	f	\N	\N	\N	["🚴 Yarımada Gezgini", "🌿 Doğa Dostu"]	\N	\N	\N	\N	\N
13	bugra	$2a$10$BIC1iops9eaiNEE9GRhw/OeRAP02Am56Z7O6.376Zq3gQQWLd/C66	USER	2026-12-14 22:09:42.328696+03	bugra@ornek.test	kale	Tarihi Cezaevi Çay Bahçesi müdavimi. 101 ve Düz Okey aranır.	\N	PUBLIC	f	\N	\N	\N	["🏆 101 Şampiyonu", "📍 Sinoplu"]	\N	\N	\N	\N	\N
14	ozlem	$2a$10$BIC1iops9eaiNEE9GRhw/OeRAP02Am56Z7O6.376Zq3gQQWLd/C66	USER	2026-12-14 22:09:42.328696+03	ozlem@ornek.test	yunus	Kitap, kahve ve Sinop kütüphanesi sessizliği.	\N	PUBLIC	f	\N	\N	\N	["📚 Kitap Kurdu", "☕ Tarihi Kahve Müdavimi"]	\N	\N	\N	\N	\N
15	baris	$2a$10$BIC1iops9eaiNEE9GRhw/OeRAP02Am56Z7O6.376Zq3gQQWLd/C66	USER	2026-12-14 22:09:42.328696+03	baris@ornek.test	denizkabugu	Sinop Tarihi Cezaevi rehberi ve yerel tarih araştırmacısı.	\N	PUBLIC	f	\N	\N	\N	["🏛 Tarih Rehberi", "📍 Sinoplu"]	\N	\N	\N	\N	\N
16	ceren	$2a$10$BIC1iops9eaiNEE9GRhw/OeRAP02Am56Z7O6.376Zq3gQQWLd/C66	USER	2026-12-14 22:09:42.328696+03	ceren@ornek.test	yelkenli	Yelken sporu ve rüzgar sörfü tutkunu. Sinop Karadeniz Yelken Kulübü.	\N	PUBLIC	f	\N	\N	\N	["⛵ Lisanslı Yelkenci", "🌊 Rüzgar Tutkunu"]	\N	\N	\N	\N	\N
17	tolga	$2a$10$BIC1iops9eaiNEE9GRhw/OeRAP02Am56Z7O6.376Zq3gQQWLd/C66	USER	2026-12-14 22:09:42.328696+03	tolga@ornek.test	fener	7/24 Sinop Otogar - Havalimanı - Merkez Taksi.	\N	PUBLIC	f	\N	\N	\N	["🚕 Hızlı Taksi", "📍 Otogar"]	\N	\N	\N	\N	\N
18	yasemin	$2a$10$BIC1iops9eaiNEE9GRhw/OeRAP02Am56Z7O6.376Zq3gQQWLd/C66	USER	2026-12-14 22:09:42.328696+03	yasemin@ornek.test	marti	Sinop Sanat Atölyesi eğitmeni, seramik ve resim meraklısı.	\N	PUBLIC	f	\N	\N	\N	["🎨 Sanatçı", "📍 Sinoplu"]	\N	\N	\N	\N	\N
19	serkan	$2a$10$BIC1iops9eaiNEE9GRhw/OeRAP02Am56Z7O6.376Zq3gQQWLd/C66	USER	2026-12-14 22:09:42.328696+03	serkan@ornek.test	kale	Sinop İskele Gece Tekel & Şarküteri.	\N	PUBLIC	f	\N	\N	\N	["🍺 Gece Açık", "🛵 Hızlı Paket"]	\N	\N	\N	\N	\N
20	gamze	$2a$10$BIC1iops9eaiNEE9GRhw/OeRAP02Am56Z7O6.376Zq3gQQWLd/C66	USER	2026-12-14 22:09:42.328696+03	gamze@ornek.test	hamsi	Sinop mantısı, nokul ve yerel lezzet avcısı.	\N	PUBLIC	f	\N	\N	\N	["🥟 Mantı Gurmesi", "📍 Sinoplu"]	\N	\N	\N	\N	\N
21	koray	$2a$10$BIC1iops9eaiNEE9GRhw/OeRAP02Am56Z7O6.376Zq3gQQWLd/C66	USER	2026-12-14 22:09:42.328696+03	koray@ornek.test	yunus	Akustik gitarist, Sinop sahil canlı müzik geceleri.	\N	PUBLIC	f	\N	\N	\N	["🎸 Canlı Müzik", "🎙 Akustik"]	\N	\N	\N	\N	\N
22	didem	$2a$10$BIC1iops9eaiNEE9GRhw/OeRAP02Am56Z7O6.376Zq3gQQWLd/C66	USER	2026-12-14 22:09:42.328696+03	didem@ornek.test	denizkabugu	Sinop sokak canları gönüllüsü ve veteriner teknikeri.	\N	PUBLIC	f	\N	\N	\N	["🐾 Hayvansever", "📍 Sinoplu"]	\N	\N	\N	\N	\N
23	onur	$2a$10$BIC1iops9eaiNEE9GRhw/OeRAP02Am56Z7O6.376Zq3gQQWLd/C66	USER	2026-12-14 22:09:42.328696+03	onur@ornek.test	yelkenli	Sinop Balıkçı Barınağı oltacısı. Palamut, çinekop, levrek takibi.	\N	PUBLIC	f	\N	\N	\N	["🎣 Kıyı Balıkçısı", "🐟 Taze Balık"]	\N	\N	\N	\N	\N
24	tugce	$2a$10$BIC1iops9eaiNEE9GRhw/OeRAP02Am56Z7O6.376Zq3gQQWLd/C66	USER	2026-12-14 22:09:42.328696+03	tugce@ornek.test	fener	Akliman ve Hamsilos doğa yogası eğitmeni.	\N	PUBLIC	f	\N	\N	\N	["🧘 Doğa Yogası", "🌲 Hamsilos Dostu"]	\N	\N	\N	\N	\N
25	ali	$2a$10$BIC1iops9eaiNEE9GRhw/OeRAP02Am56Z7O6.376Zq3gQQWLd/C66	USER	2026-12-14 22:09:42.328696+03	ali@ornek.test	marti	Hafta sonu halı saha ve tavla arkadaşı arayan esnaf.	\N	PUBLIC	f	\N	\N	\N	["⚽ Halı Saha Kaptanı", "🎲 Tavla Ustası"]	\N	\N	\N	\N	\N
26	serhat_snk	$2a$10$BIC1iops9eaiNEE9GRhw/OeRAP02Am56Z7O6.376Zq3gQQWLd/C66	USER	2026-12-14 22:09:42.328696+03	serhat_snk@ornek.test	balik	Sinop Üniversitesi • 101 Okey & Tavla Sever.	\N	PUBLIC	f	\N	\N	\N	["🀄 Okey Ustası", "🎓 SNÜ Öğrenci"]	\N	\N	\N	\N	\N
27	deniz_57	$2a$10$BIC1iops9eaiNEE9GRhw/OeRAP02Am56Z7O6.376Zq3gQQWLd/C66	USER	2026-12-14 22:09:42.328696+03	deniz_57@ornek.test	fener	Kordon sevdalısı, canlı maç & rock müzik tutkunu.	\N	PUBLIC	f	\N	\N	\N	["⚽ Maç Müdavimi", "🍺 Nihavent Müdavimi"]	\N	\N	\N	\N	\N
28	kaan_rock	$2a$10$BIC1iops9eaiNEE9GRhw/OeRAP02Am56Z7O6.376Zq3gQQWLd/C66	USER	2026-12-14 22:09:42.328696+03	kaan_rock@ornek.test	fener	Gitarist & Akustik Müzik Tutkunu. Canlı sahne gecelerinde masadayız.	\N	PUBLIC	f	\N	\N	\N	["🎸 Sahne Arkadaşı", "🍔 Cem's Burger Mayor'ı"]	\N	\N	\N	\N	\N
29	zeynep_snu	$2a$10$BIC1iops9eaiNEE9GRhw/OeRAP02Am56Z7O6.376Zq3gQQWLd/C66	USER	2026-12-14 22:09:42.328696+03	zeynep_snu@ornek.test	marti	SNÜ Eğitim Fakültesi • Kitap, deniz havası ve kahve sohbetleri.	\N	PUBLIC	f	\N	\N	\N	["☕ Kahve Yoldaşı", "🌊 Deniz Aşığı"]	\N	\N	\N	\N	\N
30	melis_57	$2a$10$BIC1iops9eaiNEE9GRhw/OeRAP02Am56Z7O6.376Zq3gQQWLd/C66	USER	2026-12-14 22:09:42.328696+03	melis_57@ornek.test	hamsi	Yarımada bisiklet turu ve Hamsilos kamp aşığı.	\N	PUBLIC	f	\N	\N	\N	["🚴 Yarımada Gezgini", "🌲 Kampçı"]	\N	\N	\N	\N	\N
31	emre_kordon	$2a$10$BIC1iops9eaiNEE9GRhw/OeRAP02Am56Z7O6.376Zq3gQQWLd/C66	USER	2026-12-14 22:09:42.328696+03	emre_kordon@ornek.test	marti	Kordon boyu yürüyüşleri ve akşam kahveleri.	\N	PUBLIC	f	\N	\N	\N	["🌊 Kordon Sakini", "📍 Sinoplu"]	\N	\N	\N	\N	\N
32	ece_akustik	$2a$10$BIC1iops9eaiNEE9GRhw/OeRAP02Am56Z7O6.376Zq3gQQWLd/C66	USER	2026-12-14 22:09:42.328696+03	ece_akustik@ornek.test	yunus	Vokal & Yan Flüt • Sinop sahnelerinde canlı performans.	\N	PUBLIC	f	\N	\N	\N	["🎵 Müzisyen", "🎙 Vokal"]	\N	\N	\N	\N	\N
33	mert_57	$2a$10$BIC1iops9eaiNEE9GRhw/OeRAP02Am56Z7O6.376Zq3gQQWLd/C66	USER	2026-12-14 22:09:42.328696+03	mert_57@ornek.test	kale	Tavla ve satranç tutkunu esnaf.	\N	PUBLIC	f	\N	\N	\N	["🎲 Tavla Ustası", "📍 Sinoplu"]	\N	\N	\N	\N	\N
34	selin_snu	$2a$10$BIC1iops9eaiNEE9GRhw/OeRAP02Am56Z7O6.376Zq3gQQWLd/C66	USER	2026-12-14 22:09:42.328696+03	selin_snu@ornek.test	denizkabugu	SNÜ Mühendislik • Karakum sahilinde ders çalışma seansları.	\N	PUBLIC	f	\N	\N	\N	["🎓 SNÜ Öğrenci", "☕ Kahve Sever"]	\N	\N	\N	\N	\N
35	caner_57	$2a$10$BIC1iops9eaiNEE9GRhw/OeRAP02Am56Z7O6.376Zq3gQQWLd/C66	USER	2026-12-14 22:09:42.328696+03	caner_57@ornek.test	fener	Sinop basketbol ve spor kulübü taraftarı.	\N	PUBLIC	f	\N	\N	\N	["🏀 Basketbolcu", "📍 Sinoplu"]	\N	\N	\N	\N	\N
36	buse_sinop	$2a$10$BIC1iops9eaiNEE9GRhw/OeRAP02Am56Z7O6.376Zq3gQQWLd/C66	USER	2026-12-14 22:09:42.328696+03	buse_sinop@ornek.test	marti	Fotoğrafçılık, Sinop gün batımları ve kedi sever.	\N	PUBLIC	f	\N	\N	\N	["📸 Fotoğrafçı", "🐱 Hayvansever"]	\N	\N	\N	\N	\N
37	ali_57	$2a$10$BIC1iops9eaiNEE9GRhw/OeRAP02Am56Z7O6.376Zq3gQQWLd/C66	USER	2026-12-14 22:09:42.328696+03	ali_57@ornek.test	hamsi	Sinop mantısı ustası, aile işletmecisi.	\N	PUBLIC	f	\N	\N	\N	["🥟 Mantı Ustası", "📍 Sinoplu"]	\N	\N	\N	\N	\N
38	tugce_k	$2a$10$BIC1iops9eaiNEE9GRhw/OeRAP02Am56Z7O6.376Zq3gQQWLd/C66	USER	2026-12-14 22:09:42.328696+03	tugce_k@ornek.test	denizkabugu	Pilates ve doğa yürüyüşü eğitmeni.	\N	PUBLIC	f	\N	\N	\N	["🧘 Doğa Yogası", "🌿 Doğa Dostu"]	\N	\N	\N	\N	\N
39	hakan_57	$2a$10$BIC1iops9eaiNEE9GRhw/OeRAP02Am56Z7O6.376Zq3gQQWLd/C66	USER	2026-12-14 22:09:42.328696+03	hakan_57@ornek.test	fener	Sinop balık hali müdavimi ve amatör kaptan.	\N	PUBLIC	f	\N	\N	\N	["⛵ Amatör Kaptan", "🐟 Balıkçı"]	\N	\N	\N	\N	\N
40	eren_snu	$2a$10$BIC1iops9eaiNEE9GRhw/OeRAP02Am56Z7O6.376Zq3gQQWLd/C66	USER	2026-12-14 22:09:42.328696+03	eren_snu@ornek.test	kale	SNÜ Fen Edebiyat • Kampüs okey turnuvaları kaptanı.	\N	PUBLIC	f	\N	\N	\N	["🏆 Okey Kaptanı", "🎓 SNÜ"]	\N	\N	\N	\N	\N
41	pelin_57	$2a$10$BIC1iops9eaiNEE9GRhw/OeRAP02Am56Z7O6.376Zq3gQQWLd/C66	USER	2026-12-14 22:09:42.328696+03	pelin_57@ornek.test	yelkenli	Karadeniz sörf ve yelken gönüllüsü.	\N	PUBLIC	f	\N	\N	\N	["⛵ Lisanslı Yelkenci", "🌊 Deniz Tutkunu"]	\N	\N	\N	\N	\N
42	gokhan_57	$2a$10$BIC1iops9eaiNEE9GRhw/OeRAP02Am56Z7O6.376Zq3gQQWLd/C66	USER	2026-12-14 22:09:42.328696+03	gokhan_57@ornek.test	marti	Gece sürüşleri ve Sinop yarımadası manzaraları.	\N	PUBLIC	f	\N	\N	\N	["🏎️ Gece Sürüşü", "📍 Sinoplu"]	\N	\N	\N	\N	\N
43	onur_57	$2a$10$BIC1iops9eaiNEE9GRhw/OeRAP02Am56Z7O6.376Zq3gQQWLd/C66	USER	2026-12-14 22:09:42.328696+03	onur_57@ornek.test	hamsi	Sinop lakerdası ve tütsülenmiş balık meraklısı.	\N	PUBLIC	f	\N	\N	\N	["🐟 Balık Gurmesi", "📍 Sinoplu"]	\N	\N	\N	\N	\N
44	eda_57	$2a$10$BIC1iops9eaiNEE9GRhw/OeRAP02Am56Z7O6.376Zq3gQQWLd/C66	USER	2026-12-14 22:09:42.328696+03	eda_57@ornek.test	yunus	Deniz kıyısında suluboya ve manzara resimleri.	\N	PUBLIC	f	\N	\N	\N	["🎨 Ressam", "📍 Sinoplu"]	\N	\N	\N	\N	\N
45	tolga_57	$2a$10$BIC1iops9eaiNEE9GRhw/OeRAP02Am56Z7O6.376Zq3gQQWLd/C66	USER	2026-12-14 22:09:42.328696+03	tolga_57@ornek.test	fener	Sinop kalesi ve surlar tarihi araştırmacısı.	\N	PUBLIC	f	\N	\N	\N	["🏛 Tarih Meraklısı", "📍 Sinoplu"]	\N	\N	\N	\N	\N
46	oskibash	$2a$10$BIC1iops9eaiNEE9GRhw/OeRAP02Am56Z7O6.376Zq3gQQWLd/C66	ADMIN	2026-12-14 22:09:42.328696+03	oskibash@ornek.test	marti	SinopCepte Baş Mimarı & Sistem Yöneticisi.	\N	PUBLIC	f	\N	\N	\N	["🛡️ Sistem Yöneticisi (Admin)", "⚡ Kurucu"]	Sinop Üniversitesi	Bilgisayar Programcılığı	Balık tutmak\nMasa oyunları	Yazılım\nFutbol	Karainci\nBelize\nAkliman\nİskele
49	qatest5148	$2a$10$BIC1iops9eaiNEE9GRhw/OeRAP02Am56Z7O6.376Zq3gQQWLd/C66	USER	2026-12-15 00:51:49.049038+03	qatest5148@ornek.test	marti	\N	\N	PUBLIC	f	2026-12-15 00:51:49.049038+03	taslak-1	\N	[]	\N	\N	\N	\N	\N
48	sekmetest59756	$2a$10$BIC1iops9eaiNEE9GRhw/OeRAP02Am56Z7O6.376Zq3gQQWLd/C66	USER	2026-12-15 00:40:56.25782+03	sekmetest59756@ornek.test	marti	\N	\N	PUBLIC	f	2026-12-15 00:40:56.25782+03	taslak-1	\N	[]	Sinop Üniversitesi	\N	Balık tutmak	\N	\N
\.


--
-- Data for Name: business_lead; Type: TABLE DATA; Schema: public; Owner: -
--

COPY public.business_lead (id, venue_name, contact_name, phone, service, item_id, note, status, created_at) FROM stdin;
\.


--
-- Data for Name: campus_note; Type: TABLE DATA; Schema: public; Owner: -
--

COPY public.campus_note (id, author_handle, author_name, author_avatar, faculty, department, course_code, course_name, term, exam_type, title, description, file_url, file_name, file_size, like_count, download_count, created_at) FROM stdin;
cn-seed-1	berk	Berk Çetin	laptop	Mühendislik ve Mimarlık Fakültesi	Bilgisayar Mühendisliği	BLM101	Algoritmalar ve Programlama I	Güz	Vize	2023-2024 Vize Çıkmış Soruları & Çözümleri	C dili döngüler, pointerlar ve matris sorularının el yazısı detaylı çözümleri. Final için de çok faydalı.	https://drive.google.com/file/d/example1/view	BLM101_2024_Vize_Cozumleri.pdf	3.4 MB	14	68	2026-12-14 22:09:39.97717+03
cn-seed-2	deniz	Deniz Yılmaz	marti	Mühendislik ve Mimarlık Fakültesi	Bilgisayar Mühendisliği	BLM203	Veri Yapıları	Bahar	Final	Ağaçlar, AVL & Graf Algoritmaları Özet Notu	Ders slaytlarından ve hocanın tahtaya yazdığı kritik konulardan derlenmiş vize-final tam özet.	https://drive.google.com/file/d/example2/view	Veri_Yapilari_Final_Ozet.pdf	5.1 MB	21	112	2026-12-14 22:09:39.97717+03
cn-seed-3	zeynep	Zeynep Kaya	flower	Eğitim Fakültesi	Sınıf Öğretmenliği	EGT105	Gelişim Psikolojisi	Güz	Ders Notu	Piaget, Vygotsky & Erikson Kuramları Tablosu	Vizede çıkan 4 büyük sorunun karşılaştırmalı gelişim kuramları tablosu ve pratik hap bilgiler.	https://drive.google.com/file/d/example3/view	Gelisim_Psikolojisi_Hap_Bilgiler.pdf	1.8 MB	9	45	2026-12-14 22:09:39.97717+03
cn-seed-4	aykut	Aykut Şen	crown	Mühendislik ve Mimarlık Fakültesi	Nükleer Enerji Mühendisliği	NUK301	Radyasyon Fiziği	Güz	Vize	Son 3 Yılın Vize ve Çözümlü Problem Seti	Nükleer reaktör kinetiği ve radyasyon koruma vize çıkmış sorularının adım adım çözümleri.	https://drive.google.com/file/d/example4/view	Nukleer_Fizik_Cikmis_Problemler.pdf	4.7 MB	18	87	2026-12-14 22:09:39.97717+03
cn-seed-5	mehmet	Mehmet Demir	guitar	Fen-Edebiyat Fakültesi	Tarih	TAR201	Osmanlı Müesseseleri ve Medeniyeti Tarihi	Güz	Final	Klasik Dönem Osmanlı Teşkilatı Ders Özeti	Divan-ı Hümayun, timar sistemi ve eyalet yönetimi üzerine kapsamlı final hazırlık notları.	https://drive.google.com/file/d/example5/view	Osmanli_Tarihi_Final_Notu.pdf	2.9 MB	6	32	2026-12-14 22:09:39.97717+03
cn-seed-6	elif	Elif Demir	sparkles	Sağlık Bilimleri Fakültesi	Hemşirelik	HEM201	Dahiliye Hemşireliği	Güz	Büt	Kardiyovasküler & Solunum Sistemi Vaka Çalışmaları	Bütünleme sınavına girenler için vaka analizleri ve kritik soru tipleri.	https://drive.google.com/file/d/example6/view	Dahiliye_Hemsireligi_Vaka_Notlari.pdf	3.8 MB	11	54	2026-12-14 22:09:39.97717+03
\.


--
-- Data for Name: campus_note_like; Type: TABLE DATA; Schema: public; Owner: -
--

COPY public.campus_note_like (id, note_id, user_handle, created_at) FROM stdin;
\.


--
-- Data for Name: confession; Type: TABLE DATA; Schema: public; Owner: -
--

COPY public.confession (id, author_handle, alias_name, alias_avatar, venue_id, venue_title, category, body, fire_count, laugh_count, shock_count, heart_count, report_count, hidden, created_at) FROM stdin;
cnf-1	selin	Gizli Martı #104	marti	m-1	Mathiday's Social	gece	Dün gece Mathiday's terasında DJ kabininin hemen arkasındaki masada oturan ve sürekli göz göze geldiğimiz kahve gözlü çocuk... Yanına gelecektim ama arkadaş grubun çok kalabalıktı. Bir dahaki sefere lütfen sen gel!	18	5	2	34	0	f	2026-12-14 20:09:42.328696+03
cnf-2	deniz	Kordon Gölgesi #57	fener	m-2	Nihavent Restaurant Pub	mekan	Nihavent'te dev ekranda maç izlerken gol sevinciyle hiç tanımadığım yan masadaki amcaya sarılıp 20 saniye zıpladım. Ayrılırken bana bir duble bira ısmarladı. Sinop insanının samimiyeti şaka mı?	42	68	1	29	0	f	2026-12-14 18:09:42.328696+03
cnf-3	mert	Cezaevi Firarisi #73	kale	1	Tarihi Cezaevi Çay Bahçesi	gece	Cezaevi çay bahçesinde okey oynarken solumdaki çocuğun taş çaldığını gördüm ama çayına oynadığımız için ses etmedim. Sonuç: 3 el sonra ben de çaldım ve hesabı onlara kilitledik. Pişman değilim.	25	89	12	8	0	f	2026-12-14 16:09:42.328696+03
cnf-4	zeynep	Karakum Rüzgarı #19	denizkabugu	\N	SNÜ Kampüs	kampus	Eğitim Fakültesi kütüphanesinde 3 aydır aynı masada sessizce tez yazan beyefendi; her kahve almaya kalktığında not defterime gizlice resmini karalıyorum. Çizim defterim senin portrelerinle doldu haberin yok.	14	12	21	76	0	f	2026-12-14 14:09:42.328696+03
cnf-5	can	Ada Boğazı Gezgini #61	yunus	m-3	Cem's Burger	mekan	Cem's Burger'de diyette olduğumu söyleyip sadece sade salata söyleyen sevgilim, tuvalete gittiğim sırada dev hamburgerimin yarısını ve trüflü patateslerimin tamamını yemiş. Masaya döndüğümde ağzında barbekü sosuyla suçsuz suçsuz bakıyordu.	11	112	8	45	0	f	2026-12-14 10:09:42.328696+03
cnf-6	gokce	Hamsilos Fısıltısı #33	yelkenli	\N	Karakum & Sahil Yolu	ask	Dün gece 02:00 sularında Karakum sahilinde arabada son ses Duman dinleyip ağlayan arkadaş... Plakandan kim olduğunu biliyorum ama aramızda sır. Bazen Sinop'un rüzgarı bile insanın içindeki yangını söndürmüyor, geçecek merak etme.	31	4	9	93	0	f	2026-12-14 06:09:42.328696+03
\.


--
-- Data for Name: confession_comment; Type: TABLE DATA; Schema: public; Owner: -
--

COPY public.confession_comment (id, confession_id, author_handle, alias_name, alias_avatar, is_anonymous, body, created_at) FROM stdin;
cmt-1	cnf-1	mert	Hamsi Dedektifi #28	hamsi	t	Dün akşam DJ arkasındaki masa bendim ama sevgilimleydim umarım ben değilimdir 😂	2026-12-14 20:39:42.328696+03
cmt-2	cnf-1	aykut	Aykut Yeşil	fener	f	Sinop küçük yer, akşama kokusu çıkar 👀	2026-12-14 21:09:42.328696+03
cmt-3	cnf-2	bugra	İskele Bekçisi #42	yelkenli	t	O amca muhtemelen Mithat amcadır, her gole aynı tarifeyi uygular kral adamdır!	2026-12-14 19:09:42.328696+03
cmt-4	cnf-4	gokce	Gökçe	yunus	f	Lütfen defteri bitirmeden bir kahve ısmarla artık, aşk cesaret ister!	2026-12-14 17:09:42.328696+03
\.


--
-- Data for Name: confession_reaction; Type: TABLE DATA; Schema: public; Owner: -
--

COPY public.confession_reaction (id, confession_id, user_handle, reaction_type) FROM stdin;
\.


--
-- Data for Name: feature_flag; Type: TABLE DATA; Schema: public; Owner: -
--

COPY public.feature_flag (flag_key, enabled, updated_by, updated_at) FROM stdin;
campus	t	oskibash	2026-12-15 10:56:59.256621+03
checkin	t	oskibash	2026-12-15 10:56:59.68094+03
confession	t	oskibash	2026-12-15 10:57:00.256381+03
jobs	t	oskibash	2026-12-15 10:57:00.786964+03
marketplace	t	oskibash	2026-12-15 10:57:01.359489+03
okeye4	t	oskibash	2026-12-15 10:57:01.764608+03
taxi	t	oskibash	2026-12-15 10:57:02.170812+03
business	f	\N	2026-12-15 11:43:15.586573+03
\.


--
-- Data for Name: flyway_schema_history; Type: TABLE DATA; Schema: public; Owner: -
--

COPY public.flyway_schema_history (installed_rank, version, description, type, script, checksum, installed_by, installed_on, execution_time, success) FROM stdin;
1	1	core schema	SQL	V1__core_schema.sql	-1202529617	sinopcepte	2026-12-14 22:09:36.287814	17	t
2	2	load seed	JDBC	db.migration.V2__load_seed	\N	sinopcepte	2026-12-14 22:09:36.321219	13	t
3	10	user profile	SQL	V10__user_profile.sql	418633845	sinopcepte	2026-12-14 22:09:36.339986	6	t
4	20	full database migration	SQL	V20__full_database_migration.sql	-1246942179	sinopcepte	2026-12-14 22:09:36.350587	20	t
5	30	confessions	SQL	V30__confessions.sql	-1715337696	sinopcepte	2026-12-14 22:09:36.377207	11	t
6	40	campus notes	SQL	V40__campus_notes.sql	1588763638	sinopcepte	2026-12-14 22:09:36.393103	8	t
7	50	shared taxi lobby	SQL	V50__shared_taxi_lobby.sql	-153663805	sinopcepte	2026-12-14 22:09:36.405106	8	t
8	60	password reset	SQL	V60__password_reset.sql	1986440663	sinopcepte	2026-12-14 22:09:36.417128	5	t
9	70	job listings	SQL	V70__job_listings.sql	51913885	sinopcepte	2026-12-14 22:09:36.425535	4	t
10	80	spring session	SQL	V80__spring_session.sql	192550115	sinopcepte	2026-12-14 22:09:36.433518	5	t
11	90	posts	SQL	V90__posts.sql	-1943769527	sinopcepte	2026-12-14 22:09:36.442629	3	t
12	91	post reactions replies	SQL	V91__post_reactions_replies.sql	-1381884372	sinopcepte	2026-12-14 22:09:36.448286	5	t
13	92	feature flags	SQL	V92__feature_flags.sql	1151936288	sinopcepte	2026-12-14 22:09:36.455995	3	t
14	93	item location categories	SQL	V93__item_location_categories.sql	1740898975	sinopcepte	2026-12-14 22:09:36.462364	2	t
15	94	osm places	SQL	V94__osm_places.sql	-308877354	sinopcepte	2026-12-14 22:09:36.4678	4	t
16	95	osm places empty strings	SQL	V95__osm_places_empty_strings.sql	1878753654	sinopcepte	2026-12-14 22:09:36.476591	2	t
17	96	osm places cleanup	SQL	V96__osm_places_cleanup.sql	1373888907	sinopcepte	2026-12-14 22:09:36.48107	1	t
18	97	remove erdal bar	SQL	V97__remove_erdal_bar.sql	2008665135	sinopcepte	2026-12-15 11:43:15.561738	8	t
19	98	business leads	SQL	V98__business_leads.sql	-345357744	sinopcepte	2026-12-15 11:43:15.583133	35	t
20	99	claim phone matches venue	SQL	V99__claim_phone_matches_venue.sql	1113975477	sinopcepte	2026-12-15 11:43:15.624211	1	t
21	100	notification user state	SQL	V100__notification_user_state.sql	1197763337	sinopcepte	2026-12-15 11:43:15.629175	5	t
22	101	profile details	SQL	V101__profile_details.sql	-1933005479	sinopcepte	2026-12-15 11:43:15.637375	2	t
23	102	user follow	SQL	V102__user_follow.sql	-1352986066	sinopcepte	2026-12-15 12:56:49.580475	22	t
24	103	uploaded image	SQL	V103__uploaded_image.sql	401255207	sinopcepte	2026-12-15 14:13:16.718042	41	t
\.


--
-- Data for Name: item; Type: TABLE DATA; Schema: public; Owner: -
--

COPY public.item (id, category, title, badge, location, description, phone, wa, rating, map_url, sort_order, owner_handle, photos_json, menu_json, lat, lng) FROM stdin;
m-5	mekan	Joker Pub	🎸 Canlı Müzik & Pub	📍 Barlar Sokağı	Barlar Sokağı'nda samimi pub ortamı ve haftalık canlı akustik performanslar.	05555754457	905555754457	4.7	\N	4	\N	[]	[]	\N	\N
m-6	mekan	Kale Burç Cafe Bar	🏰 Kale Manzaralı Kafe & Pub	📍 Tarihi Sinop Kalesi	Tarihi surlarda gündüz kale manzaralı kahve, akşamları canlı müzik ve pub.	05435766657	905435766657	4.8	\N	5	\N	[]	[]	\N	\N
t-1	tekel	Deniz Tekel & Şarküteri	🟢 Gece 03:00'e Kadar Açık	📍 İskele Caddesi	Soğuk meze, kuruyemiş, yerli/ithal içecekler ve gece hızlı motorlu eve teslimat.	05445551001	905445551001	4.9	\N	6	\N	[]	[]	\N	\N
t-2	tekel	Karakum Sahil Tekel & Market	🟢 7/24 Açık Market	📍 Karakum Yolu	Karakum sahil şeridine ve konaklama yerlerine kesintisiz gece paket servis.	05445551002	905445551002	4.8	\N	7	\N	[]	[]	\N	\N
t-3	tekel	Meydan Tekel & Büfe	🟢 Gece Açık Büfe	📍 Hükümet Meydanı	Merkezde soğuk içecekler, atıştırmalıklar ve hızlı kurye servisi.	05445551003	905445551003	4.7	\N	8	\N	[]	[]	\N	\N
tx-1	taksi	Sinop Meydan Taksi Durağı	🚖 7/24 Nöbetçi Taksi	📍 Hükümet Konağı Meydanı	Şehir içi ve dışı güvenilir ulaşım, Sinop Havalimanı ve Otogar transferleri.	03682611010	905445553001	4.9	\N	9	\N	[]	[]	\N	\N
tx-2	taksi	İskele Sahil Taksi	🚖 7/24 Anında Kapıda	📍 İskele Meydanı	İskele, Aşıklar Caddesi, Karakum ve Üniversite kampüslerine hızlı ulaşım.	03682612020	905445553002	4.8	\N	10	\N	[]	[]	\N	\N
tx-3	taksi	Otogar Birlik Taksi	🚖 Otogar Çıkışı 7/24	📍 Sinop Otobüs Terminali	Gece otobüsle gelen yolcular için terminalde 7/24 hazır taksiler.	03682613030	905445553003	4.7	\N	11	\N	[]	[]	\N	\N
e-1	eczane	Elif Eczanesi (Sinop Merkez Nöbetçi)	💊 Bugün Nöbetçi • Sabaha Kadar Açık	📍 Kaleyazısı Mahallesi, Sakarya Caddesi, No:77/B Merkez / Sinop	Bugün Sinop Merkez nöbetçi eczanesidir. Acil reçeteler ve ilaç temini için sabaha kadar açıktır. Haritada konum ve yol tarifi alabilirsiniz.	03682617236	903682617236	5.0	https://www.google.com/maps?daddr=42.0257925,35.1457768	12	\N	[]	[]	\N	\N
c-1	cicek	Sinop Gül Çiçekçilik	💐 WhatsApp Canlı Fotoğraflı Sipariş	📍 Sakarya Caddesi	Taze kesme güller, doğum günü buketleri ve Sinop içi aynı gün adrese teslimat.	05445552001	905445552001	5.0	\N	13	\N	[]	[]	\N	\N
c-2	cicek	Ada Çiçek & Botanik	🌸 Saksı Çiçekleri & Teraryum	📍 Tersane Mevkii	Orkide, sukulent, özel tasarım kutu çiçekler ve hediyelik aranjmanlar.	05445552002	905445552002	4.9	\N	14	\N	[]	[]	\N	\N
m-2	mekan	Nihavent Restaurant Pub	⚽ Dev Maç Yayını & 🍺 Pub	📍 İskele Caddesi	Galatasaray - Amed SK maçı dev ekranda! Zengin fıçı biralar, sıcak pub tabakları ve canlı maç keyfi.	05445721905	905445721905	4.8	https://maps.google.com/?q=Sinop%20Nihavent%20Restaurant%20Pub%20%C4%B0skele%20Caddesi	1	deniz	["https://images.unsplash.com/photo-1543007630-9710e4a00a20?auto=format&fit=crop&w=800&q=80","https://images.unsplash.com/photo-1517248135467-4c7edcad34c4?auto=format&fit=crop&w=800&q=80"]	[{"category":"Fıçı Bira","name":"Efes Pilsen Özel Seri (50cl)","price":"110 ₺","desc":"Taze soğuk fıçı bira","image":"/api/images/img-8abebc175ffb48c0a079"},{"category":"Fıçı Bira","name":"Tuborg Gold Fıçı (50cl)","price":"110 ₺","desc":"%100 malt arpa lezzeti","image":null},{"category":"Pub Tabakları","name":"Dev Karışık Pub Sepeti","price":"260 ₺","desc":"Sosis, nugget, çıtır soğan halkası, patates","image":null},{"category":"Ana Yemek","name":"Nihavent Gurme Köfte","price":"240 ₺","desc":"Özel baharatlı ızgara köfte, pilav ve köz biber","image":null}]	\N	\N
m-1	mekan	Mathiday's Social	🍸 Kokteyl & DJ	📍 Liman Mevkii	Burkay Bahadır DJ performansları, liman manzaralı imza kokteyller ve sahil lounge atmosferi.	05325713457	905325713457	4.9	\N	0	berk	["https://images.unsplash.com/photo-1514933651103-005eec06c04b?auto=format&fit=crop&w=800&q=80", "https://images.unsplash.com/photo-1572116469696-31de0f17cc34?auto=format&fit=crop&w=800&q=80"]	[{"category":"Kokteyl","name":"Sinop Sunset Signature","price":"220 ₺","desc":"Nar ekşisi, votka, nane ve taze limon ferahlığı"},{"category":"Kokteyl","name":"Black Sea Mule","price":"210 ₺","desc":"Zencefil gazozu, rom ve taze böğürtlen"},{"category":"Atıştırmalık","name":"Truffle Parmigiano Fries","price":"130 ₺","desc":"Trüf yağı ve parmesanlı çıtır patates sepeti"},{"category":"Atıştırmalık","name":"Mini Burger Trio","price":"240 ₺","desc":"3 adet gurme mini burger ve trüflü dip sos"}]	\N	\N
m-3	mekan	Cem's Burger	🍔 Gurme Burger & Bira	📍 Sinop Merkez	El yapımı gurme burgerler, çıtır patates sepetleri, dev ekranda maç ve soğuk fıçı bira.	05335738857	905335738857	4.9	\N	2	can	["https://images.unsplash.com/photo-1568901346375-23c9450c58cd?auto=format&fit=crop&w=800&q=80", "https://images.unsplash.com/photo-1550547660-d9450f859349?auto=format&fit=crop&w=800&q=80"]	[{"category":"Burger","name":"Cem's Smoked Bacon Burger","price":"240 ₺","desc":"180g dana köfte, füme et, eritilmiş cheddar ve barbekü sos"},{"category":"Burger","name":"Sinop Mantı Burger","price":"220 ₺","desc":"Özel yoğurtlu sos ve sumaklı tereyağ sosu ile çıtır gurme burger"},{"category":"Patates & Yan Ürün","name":"Cheddar Jalapeno Fries","price":"120 ₺","desc":"Sıcak cheddar sos ve acı jalapeno dilimleri"}]	\N	\N
m-4	mekan	Porta Marina	🍽️ Gastropub & Kokteyl	📍 Liman Marina	Marina kıyısında seçkin lezzetler, miksoloji kokteylleri ve sahil keyfi.	05425742257	905425742257	4.8		3	\N	[]	[]	\N	\N
osm-n10776287807	eczane	Yasemin Eczanesi	Eczane	📍 Sinop		+903682618709		\N	\N	1024	\N	[]	[]	42.022915	35.137824
osm-n10776287810	eczane	Gökçe Eczanesi	Eczane	📍 Sinop		+903682611536		\N	\N	1017	\N	[]	[]	42.026351	35.151888
osm-n10776287812	eczane	Başak Eczanesi	Eczane	📍 Sinop		+903682615711		\N	\N	1012	\N	[]	[]	42.026705	35.152289
osm-n10776287813	eczane	Ada Eczanesi	Eczane	📍 Sinop		+903682600805		\N	\N	1010	\N	[]	[]	42.029073	35.156552
osm-n10776287814	eczane	Buket Eczanesi	Eczane	📍 Sinop		+903682714483		\N	\N	1014	\N	[]	[]	42.00295	35.078158
osm-n10776288407	eczane	Serkan Eczanesi	Eczane	📍 Sinop		+903682619988		\N	\N	1023	\N	[]	[]	42.023036	35.13796
osm-n10776288409	eczane	Şimşek Eczanesi	Eczane	📍 Sinop		+903682601490		\N	\N	1028	\N	[]	[]	42.003547	35.079423
osm-n10776288410	eczane	İnci Eczanesi	Eczane	📍 Sinop		+903682715656		\N	\N	1026	\N	[]	[]	42.003273	35.07882
osm-n10776288411	eczane	Kaya Eczanesi	Eczane	📍 Sinop		+903682614540		\N	\N	1020	\N	[]	[]	42.003136	35.078559
osm-n10776288412	eczane	Demir Eczanesi	Eczane	📍 Sinop		+903682618596		\N	\N	1016	\N	[]	[]	42.003059	35.078357
osm-n10776289107	eczane	Bilge Eczanesi	Eczane	📍 Sinop		+903682616348		\N	\N	1013	\N	[]	[]	42.020145	35.13029
osm-n10776289108	eczane	Karadeniz Eczanesi	Eczane	📍 Sinop		+903682600018		\N	\N	1019	\N	[]	[]	42.022453	35.136944
osm-n10776289110	eczane	Sağlık Eczanesi	Eczane	📍 Sinop		+903682612529		\N	\N	1022	\N	[]	[]	42.023187	35.156088
osm-n10776289410	eczane	Nihal Eczanesi	Eczane	📍 Sinop		+903685021011		\N	\N	1021	\N	[]	[]	42.027764	35.156557
osm-n10776296105	eczane	Anıl Eczanesi	Eczane	📍 Sinop		+903682610857		\N	\N	1011	\N	[]	[]	42.026801	35.150424
osm-n10776296106	eczane	Şifa Eczanesi	Eczane	📍 Sinop		+903682715732		\N	\N	1027	\N	[]	[]	42.003369	35.079094
osm-n10846160923	yemek	Adıyörem Çiğ Köfte	Yemek	📍 Sinop	turkish			\N	\N	1052	\N	[]	[]	42.026652	35.152339
osm-n12552020124	kahvalti	Yakamoz Ekmek Fırını	Fırın ve kahvaltı	📍 Sinop				\N	\N	1045	\N	[]	[]	42.027261	35.157237
osm-n12552020125	kahvalti	Sinope Butik Fırın	Fırın ve kahvaltı	📍 Sinop				\N	\N	1044	\N	[]	[]	42.027551	35.156565
osm-n12552020131	yemek	Gıt Gıt Döner	Yemek	📍 Sinop				\N	\N	1054	\N	[]	[]	42.027356	35.152075
osm-n12889464157	cocuk	Barış Manço Parkı	Park ve oyun alanı	📍 Sinop				\N	\N	1004	\N	[]	[]	42.022332	35.155049
osm-n13075608802	eczane	Zeytinlik Eczanesi	Eczane	📍 Sinop		+903682602000		\N	\N	1025	\N	[]	[]	42.021119	35.162566
osm-n13075608803	eczane	Cemre Eczanesi	Eczane	📍 Okulak Sk.		+903682615705		\N	\N	1015	\N	[]	[]	42.023476	35.157061
osm-n13075629403	eczane	Hayat Eczanesi	Eczane	📍 Sinop		+903682614931		\N	\N	1018	\N	[]	[]	42.023293	35.156191
osm-n1885202326	kahve	Kara İnci	Kahve ve tatlı	📍 Sinop				\N	\N	1046	\N	[]	[]	42.022685	35.15502
osm-n1885534194	cocuk	Akliman Dinlenme Alanı	Park ve oyun alanı	📍 Sinop				\N	\N	1001	\N	[]	[]	42.049595	35.04232
osm-n1887005305	yemek	Teyze'nin Yeri mantıcı	Yemek	📍 Sinop				\N	\N	1058	\N	[]	[]	42.022069	35.156173
osm-n2179955797	gezi	Sinop Müzesi	Gezilecek yer	📍 Sinop				\N	\N	1040	\N	[]	[]	42.027682	35.151487
osm-n2383029487	gezi	Paşa Tabyası	Gezilecek yer	📍 Sinop				\N	\N	1033	\N	[]	[]	42.016764	35.179018
osm-n4461607390	yemek	Diyarbakır Sofrası	Yemek	📍 Sinop		+903682600833		\N	\N	1053	\N	[]	[]	42.026184	35.150113
osm-n5367319703	cocuk	Çocuk oyun alanı	Park ve oyun alanı	📍 Sinop				\N	\N	1009	\N	[]	[]	42.006204	35.085937
osm-n7068181766	gezi	Seyir noktası	Gezilecek yer	📍 Sinop				\N	\N	1037	\N	[]	[]	42.032653	35.192861
osm-n8269238225	gezi	Serapis Tapınağı	Gezilecek yer	📍 Sinop				\N	\N	1036	\N	[]	[]	42.02758	35.151088
osm-n8299289407	yemek	Kır Lokantası	Yemek	📍 Sinop				\N	\N	1056	\N	[]	[]	42.049879	35.043425
osm-r11763662	gezi	Tarihî Sinop Cezaevi	Gezilecek yer	📍 Sinop				\N	\N	1041	\N	[]	[]	42.024631	35.143004
osm-w1022676282	cocuk	Aşiyan Çocuk Parkı	Park ve oyun alanı	📍 Sinop				\N	\N	1003	\N	[]	[]	42.021804	35.16781
osm-w114833839	plaj	Kumkapı Plajı	Plaj	📍 Sinop				\N	\N	1049	\N	[]	[]	42.02517	35.135476
osm-w114844459	plaj	Orman Kampı Plajı	Plaj	📍 Sinop				\N	\N	1050	\N	[]	[]	42.016952	35.133381
osm-w115143221	plaj	Stad Altı Plajı	Plaj	📍 Sinop				\N	\N	1051	\N	[]	[]	42.02315	35.118388
osm-w1230793022	gezi	Sabahattin Ali Kültür Merkezi	Gezilecek yer	📍 Sinop				\N	\N	1035	\N	[]	[]	42.024299	35.1468
osm-w205728007	plaj	Akliman Kumsalı	Plaj	📍 Sinop				\N	\N	1048	\N	[]	[]	42.038724	35.051335
osm-w229763876	gezi	Sinop Arkeoloji Müzesi	Gezilecek yer	📍 Sinop				\N	\N	1038	\N	[]	[]	42.027515	35.151092
osm-w229855105	gezi	Sinop Kalesi	Gezilecek yer	📍 Sinop				\N	\N	1039	\N	[]	[]	42.02458	35.15075
osm-w229872044	cocuk	Sabahattin Ali Parkı	Park ve oyun alanı	📍 Sinop				\N	\N	1006	\N	[]	[]	42.023987	35.144764
osm-w236822088	gezi	Etnografya Müzesi	Gezilecek yer	📍 Sinop				\N	\N	1031	\N	[]	[]	42.026433	35.152814
osm-w244779535	gezi	Hamsilos	Gezilecek yer	📍 Sinop				\N	\N	1032	\N	[]	[]	42.061637	35.041279
osm-w115131751	gezi	Uğur Mumcu Meydanı	Gezilecek yer	📍 Sinop				\N	\N	1007	\N	[]	[]	42.024363	35.152038
osm-n8273814298	gezi	Tarihi hamam	Gezilecek yer	📍 Sinop				\N	\N	1042	\N	[]	[]	42.023312	35.155617
osm-w756779723	gezi	Yukarı hamam	Gezilecek yer	📍 Sinop				\N	\N	1043	\N	[]	[]	42.02622	35.147701
osm-n9053488817	yemek	Irmak Restaurant	Yemek	📍 Sinop				\N	\N	1055	\N	[]	[]	41.99375	35.109166
osm-w890041602	yemek	Sky Garden Cafe	Yemek	📍 Sinop				\N	\N	1057	\N	[]	[]	42.02181	35.156117
osm-w891388146	gezi	Balatlar Kilisesi	Gezilecek yer	📍 Sinop				\N	\N	1029	\N	[]	[]	42.026078	35.157494
osm-w891388149	gezi	Roma Sarnıcı	Gezilecek yer	📍 Sinop				\N	\N	1034	\N	[]	[]	42.026223	35.159371
osm-w891391780	cocuk	Aşiyan Parkı	Park ve oyun alanı	📍 Sinop				\N	\N	1002	\N	[]	[]	42.02172	35.168158
osm-w919098757	cocuk	Parkyıldız Tesisleri - Bektaşağa Göleti	Park ve oyun alanı	📍 Sinop				\N	\N	1005	\N	[]	[]	41.938497	34.984606
\.


--
-- Data for Name: job_listing; Type: TABLE DATA; Schema: public; Owner: -
--

COPY public.job_listing (id, kind, category, title, description, location, budget, contact_phone, author_handle, author_avatar, status, created_at) FROM stdin;
\.


--
-- Data for Name: live_event; Type: TABLE DATA; Schema: public; Owner: -
--

COPY public.live_event (id, title, venue, location, date_label, badge, description, wa, sort_order) FROM stdin;
ev-1	Galatasaray - Amed SK Canlı Maç Yayını	Nihavent Restaurant Pub	İskele Caddesi	Bugün Canlı • 20:00	⚽ CANLI MAÇ YAYINI	Dev projeksiyon ve yüksek ses sistemiyle maç coşkusu! Zengin fıçı bira çeşitleri ve sıcak pub lezzetleri. Maç için önceden masa rezervasyonu önerilir.	905445721905	0
ev-2	Burkay Bahadır ile DJ Performans	Mathiday's Social	Liman Sahil	Bu Gece • 22:30	🎧 BURKAY BAHADIR DJ	Burkay Bahadır kabinde! Liman manzarası eşliğinde ritmik deep house/nu-disco setleri, şık lounge atmosferi ve imza miksoloji kokteylleri.	905325713457	1
ev-3	Akustik Canlı Rock Gecesi	Joker Pub	Barlar Sokağı	Bu Akşam • 21:30	🎸 CANLI ROCK SAHNESİ	Sinop Barlar Sokağı'nda sevilen 90'lar Türkçe rock ve akustik parçalarla canlı performans gecesi. Giriş ücretsizdir.	905555754457	2
ev-4	Tarihi Kalede Akustik Ezgiler & Türkü	Kale Burç Cafe Bar	Tarihi Sinop Kalesi	Bu Akşam • 20:30	🏰 KALEDE CANLI MÜZİK	Sinop Kalesi surlarında eşsiz deniz manzarası eşliğinde bağlama ve akustik gitar dinletisi. Sıcak kahve ve pub içecekleri.	905435766657	3
\.


--
-- Data for Name: notification_user_state; Type: TABLE DATA; Schema: public; Owner: -
--

COPY public.notification_user_state (notification_id, user_handle, read, hidden) FROM stdin;
n-4	oskibash	t	f
n-4	sekmetest59756	t	f
n-4	burkay	t	f
\.


--
-- Data for Name: okeye4_join_request; Type: TABLE DATA; Schema: public; Owner: -
--

COPY public.okeye4_join_request (id, lobby_id, applicant_handle, applicant_name, applicant_avatar, applicant_trust_score, applicant_phone, note, status, created_at) FROM stdin;
req-1	l-1	mert	Mert	marti	96	05451239876	Düz okeyde iddialıyım, 10 dakikaya cezaevi önündeyim!	PENDING	2026-12-14 21:54:42.328696+03
req-2	l-3	gokce	Gökçe	yunus	94	05331234567	Arkadaşımla 2 kişiyiz, masayı 4'leyebiliriz!	PENDING	2026-12-14 22:04:42.328696+03
\.


--
-- Data for Name: okeye4_lobby; Type: TABLE DATA; Schema: public; Owner: -
--

COPY public.okeye4_lobby (id, category, title, venue, district, current_players, max_players, start_time, expires_in, host_handle, host_name, host_avatar, host_trust_score, host_badge, host_phone, host_wa, note, status, created_at) FROM stdin;
l-1	okey	Akşam Cezaevi Çay Bahçesinde Düz Okey	Tarihi Cezaevi Çay Bahçesi	Merkez	3	4	20:00	2 saat sonra	bugra	Buğra	kale	98	🏆 101 Şampiyonu	05417894561	905417894561	Taş çalmayan, seriye hızlı basan bir dost arıyoruz. Çaylar kaybedenden!	OPEN	2026-12-14 21:29:42.328696+03
l-2	tavla	İskele Meydanında Tavla Kapışması	İskele Meydanı Çay Evi	Merkez	1	2	19:30	1 saat sonra	ali	Ali	marti	92	🎲 Tavla Ustası	05439517532	905439517532	Mars etmek serbest, kapı almak şart. İddiasına çayına maç!	OPEN	2026-12-14 21:44:42.328696+03
l-3	101	Öğrenci Evi Konsepti 101 Yüzbir Masası	Kampüs Kafe	Merkez	2	4	21:00	3 saat sonra	selin	Selin	denizkabugu	95	🎓 Sinop Üni	05353456789	905353456789	Ceza puanı düşük, neşeli oyun arkadaşlarını bekliyoruz :)	OPEN	2026-12-14 21:59:42.328696+03
\.


--
-- Data for Name: pharmacy_duty; Type: TABLE DATA; Schema: public; Owner: -
--

COPY public.pharmacy_duty (id, duty_date, name, address, phone, phone_formatted, map_url, lat, lng, updated_at) FROM stdin;
\.


--
-- Data for Name: post; Type: TABLE DATA; Schema: public; Owner: -
--

COPY public.post (id, author_handle, author_avatar, body, created_at, parent_id) FROM stdin;
post-seed-00	deniz	marti	Sabah Hamsilos'ta gün doğumu izledim, deniz cam gibiydi. Sinop'ta yaşamak böyle bir şey işte #Hamsilos	2026-12-13 15:29:54.573992+03	\N
post-seed-01	berk	hamsi	Bu akşam Mathiday's'te DJ var, gelen var mı? #SinopGece	2026-12-13 16:08:18.573992+03	\N
post-seed-02	selin	denizkabugu	Kütüphane yine full. Final haftası başladı mı resmen? #SNÜ #final	2026-12-13 17:47:54.573992+03	\N
post-seed-03	mert	marti	İskele'de çay 15 lira olmuş arkadaş, kale manzarası parası mı bu	2026-12-13 18:44:18.573992+03	\N
post-seed-04	gokce	yunus	Bugün kalede yürüyüş yaptık, rüzgar resmen insanı uçuruyordu #SinopKale	2026-12-13 19:23:54.573992+03	\N
post-seed-05	bugra	kale	Akşam Cezaevi çay bahçesinde okey, 4. kişi lazım. Yazın gelin #okey	2026-12-13 20:46:42.573992+03	\N
post-seed-06	zeynep	yelkenli	Akliman'da kumsal bomboş, kış denizinin de ayrı bir güzelliği var #Akliman	2026-12-13 22:28:42.573992+03	\N
post-seed-07	emre	fener	Merkez-kampüs dolmuşu 08:10'da hep tıklım tıklım. Bir sefer daha koysunlar artık #dolmuş	2026-12-13 23:14:18.573992+03	\N
post-seed-08	melis	hamsi	Sinop mantısı mı nokta mantısı mı? Tartışmaya açıyorum #SinopMantısı	2026-12-14 00:17:18.573992+03	\N
post-seed-09	can	kale	Yeni burger menüsünü deneyen var mı? Fikirlerinizi bekliyorum @deniz sen bi gel tadına bak	2026-12-14 01:22:06.573992+03	\N
post-seed-10	ozlem	yunus	Tarihi cezaevi müzesine gidin, rehberli tur gerçekten çok iyiydi #SinopCezaevi	2026-12-14 02:41:18.573992+03	\N
post-seed-11	baris	denizkabugu	Sinop'un 2. Diyojen'iyim, fıçım hazır sadece güneş lazım #Diyojen	2026-12-14 04:42:30.573992+03	\N
post-seed-12	ceren	yelkenli	Yelken kulübüne kayıt açılmış, ilkbaharda denize açılıyoruz #yelken	2026-12-14 05:04:42.573992+03	\N
post-seed-13	tolga	fener	Yarın 07:00 Samsun'a gidecek var mı, taksiyi bölüşelim #ortaktaksi	2026-12-14 06:52:42.573992+03	\N
post-seed-14	yasemin	marti	Kale burcundaki akustik gece efsaneydi. Türküler hâlâ kulağımda #SinopGece	2026-12-14 07:35:54.573992+03	\N
post-seed-15	serkan	kale	Gece 2'de açık tekel bulmak Sinop'ta macera gibi	2026-12-14 08:52:42.573992+03	\N
post-seed-16	gamze	hamsi	Nokta mantısı tarifimi paylaşıyorum, isteyen yazsın #SinopMantısı	2026-12-14 10:02:18.573992+03	\N
post-seed-17	koray	yunus	Bu hafta sonu sahilde gitar çalacağız, gelen gelsin #SinopGece	2026-12-14 11:32:54.573992+03	\N
post-seed-18	deniz	marti	Martılar simidimi çaldı. Üçüncü kez. Artık kişisel bir mesele bu	2026-12-14 12:49:42.573992+03	\N
post-seed-19	selin	denizkabugu	@gokce yarın kütüphaneye 9'da mı geliyoruz?	2026-12-14 14:12:30.573992+03	\N
post-seed-20	gokce	yunus	@selin geliyorum ama kahveler senden #SNÜ	2026-12-14 15:13:06.573992+03	\N
post-seed-21	mert	marti	Galatasaray maçı Nihavent'te dev ekranda, yer ayıran var mı?	2026-12-14 16:16:42.573992+03	\N
post-seed-22	zeynep	yelkenli	Hamsilos'ta fotoğraf çekerken telefonumu az kalsın denize düşürüyordum #Hamsilos	2026-12-14 17:35:54.573992+03	\N
post-seed-23	bugra	kale	Dün akşamki okey masası 3 saat sürdü, kimse kalkmak istemedi #okey	2026-12-14 18:54:30.573992+03	\N
post-seed-24	emre	fener	Kampüs yolundaki çukurları kim kapatacak acaba? Dolmuş zıplıyor resmen #dolmuş	2026-12-14 19:22:06.573992+03	\N
post-seed-25	melis	hamsi	Sinop'ta en iyi kahvaltı nerede? Önerilerinizi bekliyorum	2026-12-14 20:50:54.573992+03	\N
post-seed-26	can	kale	@melis bizim mekana gel, serpme kahvaltı hafta sonu var	2026-12-14 22:24:30.573992+03	\N
post-seed-27	ozlem	yunus	Boyabat'tan gelen kestaneler pazarda, kaçırmayın	2026-12-14 23:18:30.573992+03	\N
post-seed-28	baris	denizkabugu	Sinop Kalesi'nin taşlarına bakınca 2700 yıl insanı düşündürüyor #SinopKale	2026-12-15 01:05:54.573992+03	\N
post-seed-29	ceren	yelkenli	Deniz bu sabah turkuaz gibiydi, fotoğraf koyamıyorum ama inanın	2026-12-15 02:16:06.573992+03	\N
post-seed-30	tolga	fener	Ortak taksi sistemi süper çalışıyor, dün Samsun'a 3 kişi bölüştük #ortaktaksi	2026-12-15 02:48:30.573992+03	\N
post-seed-31	yasemin	marti	Sanat atölyesinde seramik kursu başlıyor, kontenjan az #sanat	2026-12-15 04:35:18.573992+03	\N
post-seed-32	koray	yunus	Gitar teli bitti, Sinop'ta müzik mağazası öneren?	2026-12-15 05:04:06.573992+03	\N
post-seed-33	gamze	hamsi	Bugün balık pazarında istavrit kilosu 120, hamsi yok maalesef	2026-12-15 06:13:42.573992+03	\N
post-seed-34	serkan	kale	Kar yağacak diyorlar Sinop'a, inanmıyorum ama görelim	2026-12-15 08:01:06.573992+03	\N
post-seed-35	selin	denizkabugu	Final haftasında kantinde çay ücretsiz olsa ne güzel olurdu #SNÜ #final	2026-12-15 08:48:30.573992+03	\N
post-seed-36	deniz	marti	Bu şehrin gün batımları başka hiçbir yerde yok #Hamsilos	2026-12-15 10:34:06.573992+03	\N
post-seed-37	berk	hamsi	Cuma gecesi için plan yapan var mı? #SinopGece	2026-12-15 11:46:42.573992+03	\N
post-seed-02-r	mert	marti	Ben de geliyorum	2026-12-13 18:05:54.573992+03	post-seed-02
post-seed-06-r	tolga	fener	Ben varım	2026-12-13 22:46:42.573992+03	post-seed-06
post-seed-07-r	zeynep	yelkenli	Kesinlikle katılıyorum!	2026-12-13 23:32:18.573992+03	post-seed-07
post-seed-10-r	zeynep	yelkenli	Kesinlikle katılıyorum!	2026-12-14 02:59:18.573992+03	post-seed-10
post-seed-14-r	berk	hamsi	bugün de boş değil, aynen öyle	2026-12-14 07:53:54.573992+03	post-seed-14
post-seed-15-r	berk	hamsi	bugün de boş değil, aynen öyle	2026-12-14 09:10:42.573992+03	post-seed-15
post-seed-16-r	zeynep	yelkenli	Kesinlikle katılıyorum!	2026-12-14 10:20:18.573992+03	post-seed-16
post-seed-17-r	zeynep	yelkenli	Kesinlikle katılıyorum!	2026-12-14 11:50:54.573992+03	post-seed-17
post-seed-20-r	zeynep	yelkenli	Kesinlikle katılıyorum!	2026-12-14 15:31:06.573992+03	post-seed-20
post-seed-33-r	tolga	fener	Ben varım	2026-12-15 06:31:42.573992+03	post-seed-33
post-seed-35-r	zeynep	yelkenli	Kesinlikle katılıyorum!	2026-12-15 09:06:30.573992+03	post-seed-35
post-seed-37-r	mert	marti	Ben de geliyorum	2026-12-15 12:04:42.573992+03	post-seed-37
\.


--
-- Data for Name: post_reaction; Type: TABLE DATA; Schema: public; Owner: -
--

COPY public.post_reaction (id, post_id, handle, kind, created_at) FROM stdin;
1	post-seed-00	zeynep	like	2026-12-15 13:08:18.573992+03
2	post-seed-00	serkan	like	2026-12-15 13:08:18.573992+03
3	post-seed-00	bugra	like	2026-12-15 13:08:18.573992+03
4	post-seed-00	gamze	like	2026-12-15 13:08:18.573992+03
5	post-seed-00	gokce	like	2026-12-15 13:08:18.573992+03
6	post-seed-00	emre	like	2026-12-15 13:08:18.573992+03
7	post-seed-00	yasemin	like	2026-12-15 13:08:18.573992+03
8	post-seed-00	baris	like	2026-12-15 13:08:18.573992+03
9	post-seed-00	emre	repost	2026-12-15 13:08:18.573992+03
10	post-seed-01	baris	like	2026-12-15 13:08:18.573992+03
11	post-seed-01	can	like	2026-12-15 13:08:18.573992+03
12	post-seed-01	yasemin	like	2026-12-15 13:08:18.573992+03
13	post-seed-01	mert	like	2026-12-15 13:08:18.573992+03
14	post-seed-01	ceren	like	2026-12-15 13:08:18.573992+03
15	post-seed-01	bugra	like	2026-12-15 13:08:18.573992+03
16	post-seed-02	gokce	like	2026-12-15 13:08:18.573992+03
17	post-seed-02	ceren	like	2026-12-15 13:08:18.573992+03
18	post-seed-02	serkan	like	2026-12-15 13:08:18.573992+03
19	post-seed-02	melis	like	2026-12-15 13:08:18.573992+03
20	post-seed-02	emre	like	2026-12-15 13:08:18.573992+03
21	post-seed-02	yasemin	like	2026-12-15 13:08:18.573992+03
22	post-seed-02	tolga	like	2026-12-15 13:08:18.573992+03
23	post-seed-03	ceren	like	2026-12-15 13:08:18.573992+03
24	post-seed-03	tolga	like	2026-12-15 13:08:18.573992+03
25	post-seed-03	deniz	like	2026-12-15 13:08:18.573992+03
26	post-seed-05	gamze	like	2026-12-15 13:08:18.573992+03
27	post-seed-05	deniz	like	2026-12-15 13:08:18.573992+03
28	post-seed-05	melis	like	2026-12-15 13:08:18.573992+03
29	post-seed-05	koray	like	2026-12-15 13:08:18.573992+03
30	post-seed-05	gokce	like	2026-12-15 13:08:18.573992+03
31	post-seed-05	selin	like	2026-12-15 13:08:18.573992+03
32	post-seed-05	ceren	like	2026-12-15 13:08:18.573992+03
33	post-seed-06	selin	like	2026-12-15 13:08:18.573992+03
34	post-seed-06	gokce	like	2026-12-15 13:08:18.573992+03
35	post-seed-06	berk	like	2026-12-15 13:08:18.573992+03
36	post-seed-06	ceren	like	2026-12-15 13:08:18.573992+03
37	post-seed-06	gamze	like	2026-12-15 13:08:18.573992+03
38	post-seed-06	ozlem	like	2026-12-15 13:08:18.573992+03
39	post-seed-06	burkay	like	2026-12-15 13:08:18.573992+03
40	post-seed-06	tolga	repost	2026-12-15 13:08:18.573992+03
41	post-seed-07	berk	like	2026-12-15 13:08:18.573992+03
42	post-seed-08	berk	like	2026-12-15 13:08:18.573992+03
43	post-seed-08	gamze	like	2026-12-15 13:08:18.573992+03
44	post-seed-08	selin	like	2026-12-15 13:08:18.573992+03
45	post-seed-08	selin	repost	2026-12-15 13:08:18.573992+03
46	post-seed-09	selin	like	2026-12-15 13:08:18.573992+03
47	post-seed-09	burkay	like	2026-12-15 13:08:18.573992+03
48	post-seed-09	tolga	like	2026-12-15 13:08:18.573992+03
49	post-seed-09	koray	like	2026-12-15 13:08:18.573992+03
50	post-seed-09	mert	like	2026-12-15 13:08:18.573992+03
51	post-seed-09	serkan	like	2026-12-15 13:08:18.573992+03
52	post-seed-09	emre	like	2026-12-15 13:08:18.573992+03
53	post-seed-09	gamze	like	2026-12-15 13:08:18.573992+03
54	post-seed-10	baris	like	2026-12-15 13:08:18.573992+03
55	post-seed-10	gokce	like	2026-12-15 13:08:18.573992+03
56	post-seed-10	can	like	2026-12-15 13:08:18.573992+03
57	post-seed-12	deniz	like	2026-12-15 13:08:18.573992+03
58	post-seed-13	emre	like	2026-12-15 13:08:18.573992+03
59	post-seed-13	ozlem	like	2026-12-15 13:08:18.573992+03
60	post-seed-13	bugra	like	2026-12-15 13:08:18.573992+03
61	post-seed-13	yasemin	like	2026-12-15 13:08:18.573992+03
62	post-seed-13	koray	like	2026-12-15 13:08:18.573992+03
63	post-seed-13	mert	like	2026-12-15 13:08:18.573992+03
64	post-seed-13	ceren	like	2026-12-15 13:08:18.573992+03
65	post-seed-13	burkay	like	2026-12-15 13:08:18.573992+03
66	post-seed-14	ceren	like	2026-12-15 13:08:18.573992+03
67	post-seed-14	deniz	like	2026-12-15 13:08:18.573992+03
68	post-seed-15	deniz	like	2026-12-15 13:08:18.573992+03
69	post-seed-15	burkay	like	2026-12-15 13:08:18.573992+03
70	post-seed-15	mert	like	2026-12-15 13:08:18.573992+03
71	post-seed-15	berk	like	2026-12-15 13:08:18.573992+03
72	post-seed-15	koray	like	2026-12-15 13:08:18.573992+03
73	post-seed-15	bugra	like	2026-12-15 13:08:18.573992+03
74	post-seed-16	emre	like	2026-12-15 13:08:18.573992+03
75	post-seed-16	deniz	like	2026-12-15 13:08:18.573992+03
76	post-seed-16	selin	like	2026-12-15 13:08:18.573992+03
77	post-seed-16	berk	like	2026-12-15 13:08:18.573992+03
78	post-seed-16	baris	like	2026-12-15 13:08:18.573992+03
79	post-seed-16	serkan	like	2026-12-15 13:08:18.573992+03
80	post-seed-16	tolga	like	2026-12-15 13:08:18.573992+03
81	post-seed-18	serkan	like	2026-12-15 13:08:18.573992+03
82	post-seed-18	yasemin	like	2026-12-15 13:08:18.573992+03
83	post-seed-18	selin	like	2026-12-15 13:08:18.573992+03
84	post-seed-18	mert	like	2026-12-15 13:08:18.573992+03
85	post-seed-18	tolga	like	2026-12-15 13:08:18.573992+03
86	post-seed-18	zeynep	like	2026-12-15 13:08:18.573992+03
87	post-seed-18	can	like	2026-12-15 13:08:18.573992+03
88	post-seed-18	burkay	like	2026-12-15 13:08:18.573992+03
89	post-seed-19	gamze	like	2026-12-15 13:08:18.573992+03
90	post-seed-19	can	like	2026-12-15 13:08:18.573992+03
91	post-seed-19	melis	like	2026-12-15 13:08:18.573992+03
92	post-seed-19	mert	like	2026-12-15 13:08:18.573992+03
93	post-seed-19	ozlem	like	2026-12-15 13:08:18.573992+03
94	post-seed-19	tolga	like	2026-12-15 13:08:18.573992+03
95	post-seed-19	bugra	like	2026-12-15 13:08:18.573992+03
96	post-seed-19	zeynep	like	2026-12-15 13:08:18.573992+03
97	post-seed-20	can	like	2026-12-15 13:08:18.573992+03
98	post-seed-20	ozlem	like	2026-12-15 13:08:18.573992+03
99	post-seed-21	berk	like	2026-12-15 13:08:18.573992+03
100	post-seed-21	gokce	like	2026-12-15 13:08:18.573992+03
101	post-seed-22	melis	like	2026-12-15 13:08:18.573992+03
102	post-seed-22	serkan	like	2026-12-15 13:08:18.573992+03
103	post-seed-22	selin	like	2026-12-15 13:08:18.573992+03
104	post-seed-22	ceren	like	2026-12-15 13:08:18.573992+03
105	post-seed-22	yasemin	like	2026-12-15 13:08:18.573992+03
106	post-seed-22	gamze	like	2026-12-15 13:08:18.573992+03
107	post-seed-22	can	like	2026-12-15 13:08:18.573992+03
108	post-seed-23	melis	like	2026-12-15 13:08:18.573992+03
109	post-seed-23	emre	like	2026-12-15 13:08:18.573992+03
110	post-seed-23	serkan	like	2026-12-15 13:08:18.573992+03
111	post-seed-23	ceren	repost	2026-12-15 13:08:18.573992+03
112	post-seed-24	deniz	like	2026-12-15 13:08:18.573992+03
113	post-seed-24	baris	like	2026-12-15 13:08:18.573992+03
114	post-seed-24	gamze	like	2026-12-15 13:08:18.573992+03
115	post-seed-24	mert	like	2026-12-15 13:08:18.573992+03
116	post-seed-24	bugra	like	2026-12-15 13:08:18.573992+03
117	post-seed-24	ozlem	repost	2026-12-15 13:08:18.573992+03
118	post-seed-25	tolga	like	2026-12-15 13:08:18.573992+03
119	post-seed-25	can	like	2026-12-15 13:08:18.573992+03
120	post-seed-26	ozlem	like	2026-12-15 13:08:18.573992+03
121	post-seed-26	burkay	like	2026-12-15 13:08:18.573992+03
122	post-seed-26	melis	like	2026-12-15 13:08:18.573992+03
123	post-seed-26	bugra	like	2026-12-15 13:08:18.573992+03
124	post-seed-26	burkay	repost	2026-12-15 13:08:18.573992+03
125	post-seed-27	ceren	like	2026-12-15 13:08:18.573992+03
126	post-seed-27	gokce	like	2026-12-15 13:08:18.573992+03
127	post-seed-27	zeynep	like	2026-12-15 13:08:18.573992+03
128	post-seed-27	serkan	like	2026-12-15 13:08:18.573992+03
129	post-seed-27	bugra	like	2026-12-15 13:08:18.573992+03
130	post-seed-27	can	like	2026-12-15 13:08:18.573992+03
131	post-seed-27	tolga	like	2026-12-15 13:08:18.573992+03
132	post-seed-28	mert	like	2026-12-15 13:08:18.573992+03
133	post-seed-28	selin	like	2026-12-15 13:08:18.573992+03
134	post-seed-28	serkan	like	2026-12-15 13:08:18.573992+03
135	post-seed-28	koray	like	2026-12-15 13:08:18.573992+03
136	post-seed-28	melis	like	2026-12-15 13:08:18.573992+03
137	post-seed-28	emre	like	2026-12-15 13:08:18.573992+03
138	post-seed-28	deniz	like	2026-12-15 13:08:18.573992+03
139	post-seed-28	tolga	like	2026-12-15 13:08:18.573992+03
140	post-seed-28	yasemin	like	2026-12-15 13:08:18.573992+03
141	post-seed-29	can	like	2026-12-15 13:08:18.573992+03
142	post-seed-29	zeynep	like	2026-12-15 13:08:18.573992+03
143	post-seed-29	emre	like	2026-12-15 13:08:18.573992+03
144	post-seed-29	yasemin	like	2026-12-15 13:08:18.573992+03
145	post-seed-29	burkay	like	2026-12-15 13:08:18.573992+03
146	post-seed-30	baris	like	2026-12-15 13:08:18.573992+03
147	post-seed-30	berk	like	2026-12-15 13:08:18.573992+03
148	post-seed-30	selin	like	2026-12-15 13:08:18.573992+03
149	post-seed-30	zeynep	like	2026-12-15 13:08:18.573992+03
150	post-seed-30	emre	like	2026-12-15 13:08:18.573992+03
151	post-seed-30	gokce	like	2026-12-15 13:08:18.573992+03
152	post-seed-30	ozlem	like	2026-12-15 13:08:18.573992+03
153	post-seed-30	burkay	like	2026-12-15 13:08:18.573992+03
154	post-seed-30	zeynep	repost	2026-12-15 13:08:18.573992+03
155	post-seed-31	selin	like	2026-12-15 13:08:18.573992+03
156	post-seed-31	bugra	like	2026-12-15 13:08:18.573992+03
157	post-seed-31	ozlem	like	2026-12-15 13:08:18.573992+03
158	post-seed-32	baris	like	2026-12-15 13:08:18.573992+03
159	post-seed-32	melis	like	2026-12-15 13:08:18.573992+03
160	post-seed-32	ozlem	like	2026-12-15 13:08:18.573992+03
161	post-seed-32	mert	like	2026-12-15 13:08:18.573992+03
162	post-seed-33	deniz	like	2026-12-15 13:08:18.573992+03
163	post-seed-33	baris	like	2026-12-15 13:08:18.573992+03
164	post-seed-33	burkay	like	2026-12-15 13:08:18.573992+03
165	post-seed-33	gokce	like	2026-12-15 13:08:18.573992+03
166	post-seed-34	bugra	like	2026-12-15 13:08:18.573992+03
167	post-seed-34	koray	like	2026-12-15 13:08:18.573992+03
168	post-seed-34	melis	like	2026-12-15 13:08:18.573992+03
169	post-seed-34	ozlem	like	2026-12-15 13:08:18.573992+03
170	post-seed-34	tolga	like	2026-12-15 13:08:18.573992+03
171	post-seed-34	berk	like	2026-12-15 13:08:18.573992+03
172	post-seed-34	emre	like	2026-12-15 13:08:18.573992+03
173	post-seed-34	mert	like	2026-12-15 13:08:18.573992+03
174	post-seed-36	serkan	like	2026-12-15 13:08:18.573992+03
175	post-seed-36	gokce	like	2026-12-15 13:08:18.573992+03
176	post-seed-36	gamze	like	2026-12-15 13:08:18.573992+03
177	post-seed-36	selin	like	2026-12-15 13:08:18.573992+03
178	post-seed-36	berk	like	2026-12-15 13:08:18.573992+03
179	post-seed-36	ozlem	like	2026-12-15 13:08:18.573992+03
180	post-seed-36	burkay	like	2026-12-15 13:08:18.573992+03
181	post-seed-37	baris	like	2026-12-15 13:08:18.573992+03
182	post-seed-37	can	like	2026-12-15 13:08:18.573992+03
183	post-seed-37	serkan	like	2026-12-15 13:08:18.573992+03
184	post-seed-37	bugra	like	2026-12-15 13:08:18.573992+03
\.


--
-- Data for Name: taxi_lobby; Type: TABLE DATA; Schema: public; Owner: -
--

COPY public.taxi_lobby (id, host_handle, host_name, host_avatar, host_phone, destination, departure_point, departure_time, total_seats, occupied_seats, estimated_fare, note, status, created_at) FROM stdin;
tl-seed-1	aykut	Aykut Şen	crown	0542 555 11 22	Sinop Havalimanı (SNU)	Sinop Valilik Önü / Meydan	Bugün 18:15	4	2	420 ₺ (Kişi başı ~105 ₺)	19:40 İstanbul THY uçağına gidiyoruz. Bagaj yeri var, masrafı 4'e bölüyoruz.	OPEN	2026-12-14 21:24:41.078507+03
tl-seed-2	deniz_kaya	Deniz Kaya	student	0555 444 33 22	Sinop Otogarı	SNÜ Merkez Kampüs (KYK Önü)	Cuma 16:30	4	3	280 ₺ (Kişi başı ~70 ₺)	Hafta sonu memlekete dönüş için otogara gidiyoruz. Son 1 kişi arıyoruz!	OPEN	2026-12-14 20:09:41.078507+03
tl-seed-3	caner99	Caner Öztürk	camera	0505 123 45 67	Hamsilos Tabiat Parkı & Akliman	İskele Meydanı Taksi Durağı	Yarın 11:00	4	1	500 ₺ (Kişi başı ~125 ₺)	Fotoğraf çekimi ve doğa yürüyüşü için gidiyoruz. Masrafı 4'e bölmek isteyen doğaseverler gelsin.	OPEN	2026-12-14 19:09:41.078507+03
tl-seed-4	zeynep_snu	Zeynep Demir	guitar	0530 777 66 55	SNÜ Kampüs / Seyyid Bilal KYK	Sinop Otogarı (Geliş Peronu)	Pazar 22:30	4	3	320 ₺ (Kişi başı ~80 ₺)	Gece otobüsünden inip doğrudan yurda geçeceğiz. Gece tarifesinde tek binmeyelim, birleşelim.	OPEN	2026-12-14 17:09:41.078507+03
\.


--
-- Data for Name: taxi_lobby_member; Type: TABLE DATA; Schema: public; Owner: -
--

COPY public.taxi_lobby_member (id, lobby_id, user_handle, user_name, user_avatar, user_phone, joined_at) FROM stdin;
1	tl-seed-1	aykut	Aykut Şen	crown	0542 555 11 22	2026-12-14 21:24:41.078507+03
2	tl-seed-1	sinem	Sinem Kaya	marti	0533 111 22 33	2026-12-14 21:49:41.078507+03
3	tl-seed-2	deniz_kaya	Deniz Kaya	student	0555 444 33 22	2026-12-14 20:09:41.078507+03
4	tl-seed-2	berk	Berk Yılmaz	coffee	0532 999 88 77	2026-12-14 20:44:41.078507+03
5	tl-seed-2	melis	Melis Çelik	sparkles	0544 333 22 11	2026-12-14 21:39:41.078507+03
6	tl-seed-3	caner99	Caner Öztürk	camera	0505 123 45 67	2026-12-14 19:09:41.078507+03
7	tl-seed-4	zeynep_snu	Zeynep Demir	guitar	0530 777 66 55	2026-12-14 17:09:41.078507+03
8	tl-seed-4	mert	Mert Koç	student	0541 222 33 44	2026-12-14 18:09:41.078507+03
9	tl-seed-4	elif	Elif Demir	sparkles	0535 666 55 44	2026-12-14 20:09:41.078507+03
\.


--
-- Data for Name: uploaded_image; Type: TABLE DATA; Schema: public; Owner: -
--

COPY public.uploaded_image (id, owner_handle, content_type, data, created_at) FROM stdin;
img-641b23ca6f164bedbb69	deniz	image/webp	\\x524946469608000057454250565038580a000000200000002b01002b010049434350c8010000000001c800000000043000006d6e74725247422058595a2007e00001000100000000000061637370000000000000000000000000000000000000000000000000000000010000f6d6000100000000d32d0000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000964657363000000f0000000247258595a00000114000000146758595a00000128000000146258595a0000013c00000014777470740000015000000014725452430000016400000028675452430000016400000028625452430000016400000028637072740000018c0000003c6d6c756300000000000000010000000c656e5553000000080000001c007300520047004258595a200000000000006fa2000038f50000039058595a2000000000000062990000b785000018da58595a2000000000000024a000000f840000b6cf58595a20000000000000f6d6000100000000d32d706172610000000000040000000266660000f2a700000d59000013d000000a5b00000000000000006d6c756300000000000000010000000c656e5553000000200000001c0047006f006f0067006c006500200049006e0063002e0020003200300031003656503820a80600005033009d012a2c012c013e6d3699492422a2a121d1a890800d89656efc7c99abe8c8fdfb67e5debb3f40fc86fcaae7dcd14ec3708f1c8f42fda4fd6ff6dfca8ed01fa0ffc07b807f03fe63fef3fb77580f301fb11fb5def55e83bfb7fa807f5aff5de801ec15e813fb77e99ffbc5f073fb79fb73ed55ffff59b3cdbd96e3b7b40d9286d77776646ab19e4fc00be19cff27b581a38c5cd5a7646b034718b9ab4d74f90f5034718b9ab4d74f9090a8d8c1de362beb4ea2afc468e316884d7b3ae4167fc91856a40a37ae52575937194cc81a38ac01b0c1563ba6716695ffe54d7116881a38c35cb453500cc0d1c54a78104c64d90f90f45887c12f1053a077930a4914b1407a2582df6ba880ef5b0c4e39a640cb6c898421ea068ca3d10503bcaacb6219bcd1c62cf4d6f7b2dfcd1f97abef104baf1685cd0306bdff3f0e0f501edf6d72c92c4f10f4f3b923cfc5bba0a38c5cd0387438b1b1943bd6be1772897c0f2f46ad35d3e2d2dbc4dd0f9aba89bba3faa878783d8a19ed0c97e234718b9b766095163c9ed6068e3173569ae9f21ea068e3173569ae9f21ea068e3173569ae9e90000fd35c91e9109bd2eee9555ae91ecc37e03b320000024a6ec821b7fe0dbf275735d85559543cba3e0c6b5104078e83df89519162462c4670c0652bf5e02e58c7fd7c15a198362bfddf375752932a633d5e6d0e880e30f606c414f5f55ae6844de04450ed1f6f2660dce101f729fd55846cf9031e9abe896b57c222eecc80d8210fd1bd97d956bce4995e60d12126a77c84aa062630b98c6ea393b3a2aa832e3e9e45ceda1b4a5048cbba4a958f8671af216669935714323c728a50a95fa4efcadff90bb8ba8bd83f124527ffb44e721d86885019e6809855a54a59cd4945e87a0726353cd794404d940f477496ff2429a084bacfa4d55d350ac9c9e370c38bc7278b0a45d09041086a8033877504870ee9f28cbfd47dd0a7955b0dab0e4e4a02c5bca8c6e3a256ef8ed587686af8e8f13c87f010acc59f639dab3f3fe067854a9db76d1fd7cc3165364f429220f628d2ec18d2fe459da6eaca1a1e65e0630848a05d0007c5525741e234d6c38feaa40cf47cbed17ad4310c3661e2080261656fbb3584baed6833137d8ec005a1e15fe53ce7ff13a9a2deb222a0c9b5dd66f60c9c1e5c9d210d38619ac7f0f59d36ed7fb69b5af5fddb42d11f5aef427743b353744599b39c3affdba0099d596e99d62b4e86828b216ffe63fdca19741d9dd6ea1b5bcb4de6c9444da30244341b53c479409b937e445529bf48cd189cfc509dda4d4105a51c96f5065bd1d406371b6e7f41b396db6777a0c42cb363b5f9fd28271aa24f78cd1823d294b12a7e3b84484305feb6949f3c2a8b3a2187649fb1bfe728207aae3512a04695db9f23ec65dd78bf58a277f3cc9f2f898aecd116f4dabb35d44f9e854b4ff2c3aa6e3e14f572134cc866fd5a3e2d9d40373d2425509c44cfd5bdfdf352ce5929a4a5ce5cdc582e31488854f9645e219839ee44bca31bd640a1620695e5686362c13171c2c8cbc7245ab7ed8a69deb5dff0cfb73f64db2980e7288ab2997646503db3ddc27ec02c51828333be05a717c63277ebfb3225de08373308372243e14772ce48592dd49bd49bea68235516e54f5d10b9e29c21de29abd025b385f9fb20dc9f1db6e3d084322ad7c1a65b2ac4f41de726b207536fbdd1b363048bd4f5d3740a651e47c900b64622f1be14b44d04677adef87f4948ae7751d607260be8f2c96baaf087168c67e44c136bb463dfcbe94a5ef2ce863d92adc55b2eead91fa1dea00d1226f4141c841a3757b95a8fd59dde0c756f7ee62f27caf9cb16c3c0c2f5fc85fdb074df46018f7632f3a0eae8d99cfa697e056f37c61c8297e972fa1f8c03c0dc7e5e1062c88fd543bcfdaee6459b00125669a6dc931bca6445fe557d2498fb4bf70c05f31dc325a3563656b7411eb52423e3335cbf41af7bd88864bbc2739177fc7d39c7511a453b49d762a9dffc62c7770fdcb18102a3bbc07a0faeb7a2e73faa126aec2e8977f4a0c5e86b1ff30b13e62613c15d979a973bf72a49002f9bdc2e4b9d9739061247740c1d5bcba8ae52fa00701c08857e5e9ff466a815adbc7c354ff503a1a869b3af6626bcf0cad1b2965a5440f6d24e8774abf69e5c5871b91bad6260a3d2d8a43f75736fbd88e2de043a24d6deb798c2ca22d5c07f7f9f03daf5022bf522aeb7e410e3d88c6db2ac97d56b53286b1eb2705e20b7ef5bf90702e9e943e23e4c1f2854c73839b410448816d2d2e8fed37d3e00b715610bbf42ef38d7c81b48631bc68bb3f8964227a819d9fc4a6005571793dcf706589e17af7421e1cc22775170e5cc550c4b270a00000000000000000	2026-12-15 14:13:51.357151+03
img-8abebc175ffb48c0a079	oskibash	image/webp	\\x52494646a07a010057454250565038580a0000002000000083030057020049434350c8010000000001c800000000043000006d6e74725247422058595a2007e00001000100000000000061637370000000000000000000000000000000000000000000000000000000010000f6d6000100000000d32d0000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000964657363000000f0000000247258595a00000114000000146758595a00000128000000146258595a0000013c00000014777470740000015000000014725452430000016400000028675452430000016400000028625452430000016400000028637072740000018c0000003c6d6c756300000000000000010000000c656e5553000000080000001c007300520047004258595a200000000000006fa2000038f50000039058595a2000000000000062990000b785000018da58595a2000000000000024a000000f840000b6cf58595a20000000000000f6d6000100000000d32d706172610000000000040000000266660000f2a700000d59000013d000000a5b00000000000000006d6c756300000000000000010000000c656e5553000000200000001c0047006f006f0067006c006500200049006e0063002e0020003200300031003656503820b2780100b0e4049d012a840358023e61289045a422a1a42bb6ec88800c09626ee1748e33ca30b2d4efb63eb77951f7fcd1794fb75fa17e07fce7bb57f37a63f78ffa1e55dec7df1ffe47ee07ba7fe93feb3efffffffd857f40ff19fb3dfe9be0ffff1fde1f7affe43ff77aa2fdd6fdd4f797fcdcf7dffe33d493fbe7fe7ffffd8e3ff57d517a60ffb47fe8fdf0f6caffffff63dc03ffffb7b70567fc3f3e5e627f23fc478b7e52fe5bfbc7fa4fd93f74bc81f6a9a8efcebf3b7a67d2dffddfebfc87fcf3f90ffe1feafd83bf2ffea3ff47d29ff53be1778ffabe85ff0e658ffafe82fee3ea19fb59ea77fedf18ef62f60af274ff7bfff79adfd93fe67ee87c05fdd87b7affffffd7f0bff7a3fffffe6f87cfdd8fffe9401a87aa9c48d43d54e246a1eaa712350f553891a87aa9c48d43d54e246a1eaa712350f553891a87aa9c48d43d54e246a1ea91605fffd53b252cf2c828f7dbc2fd13933d3b5cd8bb9fc6b1bfe83c2680f7079c7de210034e5648992264c2721706c447b366f5574e3ef10e10406a1eaa712350f553891a85c3efce8947b2a5f9ffe060424a5c41fd8a65850acc10e6a3fc0760b18ce48f743dcc6a1912454b2bd37bdbd494f04dda1979e970112279d1d36dfd4d9559289ab676b558b43741f3bec16f9d77be0169326b3eefe10bb7bfbf2605b6dfe05ab5d25f6a83c3cd3eb65d941f28882020ec439588123b50d4a724fe060bdc48d43d54e246a1eaa712350f553891a85cbf8d27fea944ff04d570ffb983adbeb8cf02e0b7d90760b40988986f0027d9709ab28d7642de4f29c6a3200a9fe6a2960983895af13d55a1704a774a570a7d40d82126315733887e1deda12af9de938fe6650da0875c59d8314ceeac7a8b43182d666f46f3f2bcee595b03ee5813e1ae0fa49311a3bd848e0017e8736ddca3e0f09f23c58cfe0f965f5585feca5f84bde19fcff8668699fc7f9cbbf1ad73d2cf9ed95945f371be9717faa379ea2bf00109d55b2ef10e10406a1eaa712350f55355c35b9f5c31703944197498650ddd9f09de93fe9ffa585f9f6671fc6abae708063b7ff4be6a8d19269cebe4648da186c17d2f22028c2c936dabbc6fdba1234effcb7fd184f622933fedfacf50b2434a6ff368628d22816591e3641c4cc0069a02bad5907da12684f6516a3927a1ae74e91b734d8233d7742870ce91904b78e388c945d06f377cd8d32f90b22e6d5c9365ad35268cefc4025e4d4c38caf64e823775ba889ef9274b1b855aeff6445606bf24175a4a355b32c543c58df34241938d1774a96c86b6d25983404b0aaf60e34de21c2080d43d54e246a16a470dd7ff3e5e1ba478e21c0e45fe9a6010356df6d47fa65c2fa83f335b92dcc9bb7afd4f18f6627316c450a31bfdfc39200b663c19ee57cd0a49965fd1d1e63b60ea531445cb29a108234f4f15b994d2b656e43d003624389080098e4e2581b47a1644bd270a32f6b8582911b9460d8f8b6405d269fe18e1867d070b0489e7bb1e557075b0e3a5db19b4774a3eb06b69da3c8dd8745a44a55a3a1a4cefa632379b0c2250b68f0c02f35b9c7e934f7417b0603c6e75848fcdc0d1d3926f9ee601d6408a8656b15ce36575e165c46f8dea675d6c2e9e1d30fe9c6726876b3bc9a4c49fba349d8a116aa1609a61357a0bd55d38fbc4384100fddfeaa5bbf6d56f499639e2beca6f80ced4bd3f48b33da7cc35fd8e6840eb70e8b9fe50d5c119648fe163ce3ddf2285e02dd2158372ef96f1d6d457dee9a665602eb6fc897c9698fd6e7c5cf3ac62fd5a6020c4a49c2242eaa4b4a7118d14c8345ce0031ad1e5fe23b8d923422d8aa78e6da1e40c306857f20c2aa722dbbedb8c063e5fd4dcc2025f2966f447d676290dc0c11c18a2dd33b877d1eb231a7cb8a2024d86f0ec198aa4c1b1ba34caa92764a75c2a7f9a7d430649a718cd3322e5caa39d2ee1cf3d55167af0cb3c0e160e762d42e4bbd425c779c2e0c98890af4a34d985827c48dd920fc8773d64354388061c0bd55d38fbc4383c967a7cddbc71d7f9b60920b904e5c8446ac8dc1bfc4746f8d18c4e081b9bd0405a78bd95cb089d0bf87ce34d711402850fecec283d0b4a7ebb44bfad854fcb69d4640bab3b66c701bc8f283f5a3faf6e5c7923db0b437f08f7f6716d8376af57bee03426f26de3be910127741ae6b07d268c8c4cce361c6fc1fd94feb8d68b7f3785c10a2b6e8ade7e627c5072f247d98a1d880e426cbb4b27dba605e05c271f15c4e1843764037db6e12940c831e6e9d16fe8cba581e29dcde88dd575b1119e5f0fa902140b0b65e06a7005ffe8ee4321e68484e3e7770b11c83f6905618843df68f9595664ca7a918aebffb45c01c635f6dc08ddb91cbdb1db2cf76004f693fa476053ae50fedf12028e82f5574d6d6fe3feb1710cc1f6f1dc2432c7f93c8044599c53f0c1ce0af0787f415c2604fcbcb11a8410c1c976ab4a210c90334721544492c0227dd718ed6e7030a0ff6f559d1b8a6899572ce89cdef5d9d22db94876ac0d95148405246890deb2945b8b8bbce2a084bce328f5801476eea6ab0004fb1a1baa837d30dbb27c5d747d262bf235b5b2e8eb6eb47de373735f9cb1a50f9055a6a3eea7ff8f85024a51969e89fb3e35bb3c927b5d5f0db0c62bf55eecaa1b0ead371fcdd17df52cd67b94baa3666ee8c052bcdfac15e20fc363247cf8b138a62d56d927a2d8bbd14d3b2d44bed5320abee8bf9ed9ca92722ff20225d2ea86d7364e3d2165efd5952dcd2439c37ec13b23caaee1ab104f03e189677a134e6c2c07458cb81f2b9c6d7c487aa9c487a4cb558580c7cc246ccd5b4f7eed4c9a570bde307432308c07aa925b9f639aa88ddb798db4bd62dc80e3d316fe9a2efaa090352120d18a084c3e59014b983978db7a81c411c5f717c0dea923758399beae4dae2b8394be293a1c1c628a3ea609b0270a177bb4ec2f6df76453fb94870c3e0036b03e2b8fd6023b2096e5d2e5ab7dcfab72f3422ac8f3b49bac30e80c2635518951e0ba6f234b36850862b79056a94c92b9ee798d1e956e45e8e7ded49785e8eacb591241ca2b2bd8b85e6c1d92af338d08eac5f0f6adfc0d33db23c6fd535f05d6ab70d8758856745a3f834619a2529a857143b3d3ce4d315d717d1eed453f24e78492ea989cb8947943a40e33c25ea795a569b4ab3bb7c916368ae1f7da546887b04f8bf2af69ebabd3559d5ca7dc4d411ebc180aa8eb16f8f492bba0e2d819d268d2169f17d9fe41e6a9b10be12c1ed87e83c7fa37c3634ed6818548229a856b9ba302a55c04284d246ea8f6f92be656253dc38149ebf374e9d2a657ddace4ffb287eebb021bd8fb65d45a495c31b3f8b1c200addfedc56af3012cc0ca2386d7d52fb35141ff895dbf1c1e452e74c2795322aa9c0e03a4b7ae16748cd11b7215767681ec330546ffae490cba7745558774f03785ceacf3db7ef7669c0fbceb095cf8182afef618a2f41ec855f28ec592dccd56227c13a8c1c2b7ea34ae914a936906b1332409b1188233257ba88a73615d798c7dd66d8f8303a8601d8ab7796dc7cd7c48df63a1f593c5d98999b57a9c76708a0e04b567880eb9fffe88b4dd1ebb21a2a5ffe4824338cff6358f76b08a37474f0317a2e904ee7336f3ddd0dae8bacbad5640a4eda9570936c0509b230eeb45ca734da58e4146b2a18810579f3798a3faf0593af56f13176eb1563732abfb31f7089f9f0d862e79ff5e58dd00b48e128b2392af08472d842131a246f019aca3dc39196b4469ec646732da997c96e13578bf09061bfeea8ae24cb8fa84121b78ccd9eeb4f9fb3bb7619ba6ec745be3b7a6a84b399718f39b428f5b85ade28e494d4d150ffe9be9c39872c33e758807f0f5641c81f504f2dfae74517d1c4e39090ba86452685a4423f92d2a5febfa7b263bb1e2d68d024dd946056a04b4f5cc1f266414aa07fb83f1c1e8b293ba6f97cb4deae96492463bb9e016de8012751708a277c4f18bedea7a362802320ab0e9a8cd925bb775644beeb753cdb34f0397bc1e37ef6138660362df3d74fc7e6fa5219472e457593fa077384e075667c2dfbf05d0b4d5f2c96006ce2ae5c8bff425848d8331cdc5b2cf011c9e4a302e23a0971c7414c47a90ea5884469efe95c164f9baa6fe764020f1e3e6ea92f4e2d51685ff25f264de4d60b717005ffc36840fcebc1a24cce42535063b5ddf041f831fd095a8b7d8437db6f82a351af6fc030f34d8da0bf2e459226750ebd6b7d4de03d386665b14fdada3f8079a8a245ae0e411d6ee035155fedd31e796fa83c5d09f9bfeffcf5aab796a1e9264df84fabdda8853e4e24bba80ccffc26af6bfda068db11ba8d8feeeec0f415b058e40145003d9205f5d8d3f8b7c2204ebf466f3f81f3ce34f7e098c5d91ff58fda327175b8dab25cd538855a39776626fd6f2ec72b1712b4e084c993b322d3248af40fac6a29e246b83356a686ecbe47bb76e10d5b3a1805725bbe9c95fa2432e308251a27f724cc0871e006efabce7472b62e2d3fc715e9f681074362e632e2182b94782de74b7e471d8d3a387426250e8e1f3dd031ece2879c74c95176082142240a33ceca5cd452cba069848a68e1fa7c03c2baec45dfff2dff1701565fa869162f6c23f765e1ea02ad2621ec04e375587b4af3d2cff7f406b5b5a2f644846d43da641dce85e07cb5113c8a4c92fad5851fe1099b751f21c3bef9946796c734c4f46a1f46878b7665e566b7f710a8f38fafc7534b5561bdbc094309a9fe996d8e3bce2f006913a3bd2e0cb4f8cc70e8d5f4ee16a1ea3e4d275b98520950d74e9853c6c9aff6924ef779a113dc03588ca09261a68613e19d6baffdc1ca430905265c384f47d4319fa4ff25aebcf37e27babee8bedfe8930ca4b7d3f512840ee23c8f71941a8b97bf90270f370b89596db8ba608d60a3f8a9e4ce63433ffe8bf4f7ff37160216727932384fd0cbd6d4f36ec87f1759c3fd44877b4bf799eec15b693cbd23c1ea23857957efaeb8a2b7e95fad6204d3d3ff212148e7851fb6ec8c093274e5ada558e199b0198a0cc8863e4ac90dbfcbffb76795e9a82a8cc92d95547af41369abcc36ef53c7ccf39109e8e0e2167e93ba2a8e14ee90278eeab56f111aff9a95602d9389599e9e77b52af6dbcc6668c47bb87c88bb98a5373ee6e317ea456be7d896fb5bcb3241ba168c2d653dd53f04217e8ecaa2c254dc64558f23c77cf99920b1b3c62ff2f8a04ea2fb11cfb53db71357921c9dadeab8c94d756fb6bd0a2dfb0410a1242820538f4f9fb50676d2a098ef26c84fbba6167199ddf9ea081bca083bc3c6ea57b95efa464c4f2376a0fccaa53aa6d05077ccb6c578b6b52985e74a69d8a579ab742e40bf1d7ddc5ac48343e6a562e7f54ac65b4eb7576d5f80422e709cb67478e3b1c7724d26c71473ecab30f017517a1530937b21102b83b159fac20291513e937ea1c95b0377473e3645e8a9a8c244c2e61da5c6f9829d3c8cfa3cb5ed5d039bf60df974b69e3e4deeb369d0989824ffd6adc89f993435175e687f2a3e4a9e0617dd1c2af45f54ab2f821d9f563b2be73ad9e6181bff7b187367284f0d52ad3e7d85991d8fa91eeb6b51927b58dfd89cfc13fab896b9e2cf9db2872520feb142cf243694b160d50a7a4b8e7e7d6f4f0c9a4ac6e08ff3db7d1b42c007a5a785b3b3c8a04695fe0bf5356b89ecc79ca909444be6c87661d3de1be9853c4fa0a5f0abf5d5320168b2ad44dcb38e907cd9834cfffde343ec954699c0987ea5672a377d6cec9f8763626280bfca3d077ad5c651e31da0ac9b80a28f320c85a76cf08f47c81459274766af6d771f730a4bba079c28ef8ef6799fac0b7503e3fd04ffd5c9148bb72d1a8226e807770ec8b52d689f8a3aed784452fe41f20b611ef78a46a119713afde629dc6a5fe3bd42ebb192e9bec22eae204180793a7b6b778650d07e509e82dca9936e3cb0f9405e77e814b0860813a04a95d8bf706de35f5ed7020320f8f793a5d2142a420f45890fc27222c82af3f24b4f1884e00619956c5942ccd86df36a2ac84330090552309500f1ba436e578ad2b6a11c5c4aad2457d49f523fc0f3bb94689edf14cddd908a9a38d03f05be5c883b86df0c66b6cd2e516ae881ec50cc21228aec01853cc55afcbe3a3ee0ef43ee7ffbc52a5a58a7826b5cacabe50ccbaded9618c5a4bdd38adbcbf19b88e092eeeba1c45b29e5f3e32c4bfd272f47edaba723a5aaaac5706b6be69f11040e71340ed8bce533b9197f050b3ad8347b23a9add09ed17ddf47aaea60ee9ad872cd7655768e677333712eedb7949c308d6e8b5c3ea8a71ccfb56f51a1ba9d3393af3eb253d97a9423eb2e755bb1a81c4ea00e5eafc1bf10790e2fc55d16277c62be1b1a48fcb49f14ad56801193c59c075bd1347efc45972824aeaa8be6cf93a4b4366401c8bdce26fd9223f2a5c676a9c818b524a9abaf7b6d354f407563f6195c763345909d6239bde701c561386156b3433b9127443fdc9b8c4dd341bad8f311311bfae296dfa496f88cadf72de02419e5a48e6d6e173364ae3bd15106dd8be3409123f5b032131d7130e61f34d578996f6eff2ca104a5f7c27f411275f18ac4016b0db3ecc02f334ef62a688f5f1a4d3a2129a7ad97a75d75c8fd1ce734ead6bbdef44ee7b0a9db7f9d3f2a8a82e07bff7934ee78486646f473b8672772b90bb658912ed7082e3e8ba9464e0caefca4e69c6e67cf12d08f43299ed3ea8eabb1cdf61cc4f1e3844e2e2d1ba6746aedef3e5d5d234064fbed3ffeb4f1110c28de678e5b6d693059ad23f815136b6e6f230fe5f868269b017682a0b3658408e20a152be59bbedc136a3751fefd7d5f27001b800679b3bc37d0e23ed67355d350c4868bca9d0b6edb5f85afcc867c76d9df90ebad0949b935cab0dec9b4dd7d7480905066010cf9e1fd3533b5e3e7f0d604c9657291b950cea70f9820fae256afbe3048d5401016676763d276a6102b34cf4cea1a84ad9c9caf1f31df41a526e7708a17b13fcc0cd36582566e149bc38a0d1e26efb7c12b70c113775e6d20aa84656cace8b175abc0065eb41e0fb033dedd6c090ab5af76041b7eca9c6e1acd167be95b4cacdd16c87f5f76fad0396c49dd6e7113ea6c586a4f76fefd01422dcd6b507f1c673f27c5db52c42d0a9482e9a91bbf12e99668b93dffda28f1de16ee5504cb353a1b38b504fefe45c34f9b96888a554ac06b01ff317cc007749c909a07cea8ee7068be8feabf665885a85735d66e59483f888828a10aceecfc3f260ea8748af7f5a881fad3daedc93054655f00a640c2457ad8aeb734e735003726593d97a8d700f2dbd04b6aba56f7b46fff1734b06c2ed3bddacadd1ef796cca5a0e5b1cf08854d2c8a504daca1e38e16f74b8c4da264d9bed405ff23d88a1da40cbcbec0e54cdbbe01a8228a6a22dbfdf08f01013f9d9d5880782afc8af0dc59dfe4ec8c456ef7e14d9de1129db56f5f1edab29f07759e42edad19bb393402be1d379a7253a818679fee5492db111c027a2dbb5398bac655fc11ec04b3e3756bc95a23008771e16cfb493d65dd22eff02fd5cedb321195d277dee20bd840197b43d7e8c636088424a3753bb1740b15d1a7370230aecccbd847366acfb91a99b179516707a76354f2cf7a84531645e2f9b9aed9db156383f36bdd862a0ccdb21fc064e4807f24ee8680c4ab043a3d0cf7c62cca8378506b5d7a63555798a4996077ba2a5004ac4776faeffdd2f69c3a47a5efc61db60910e211a0e96dd99212129e422cacb32bbc936871da5ac9a6dda36792c86323a5a0e875adf58075f5d4cec2a2c262d634ddced30af73e2795bef58d78d4c41fe0774317153d77fbb4996b1a7c041bba3dac4ec8cbdcc13a38f8957516079a107219e3277a4db13858df8bd1e93411fa6d9f91b3ecc0a30b493944486984ae998a8888fc935652ce03f81eb2d72be1ee87b94d38c49555d1fabd0c3d2ba0ddfcb8ef9e44a5b1ffa6799ebbf7bd99d80970b68496feb19cf8486cec24cd8d747b68c2e6e62f3e537ae1a8cf934523fcecd238e5c3318a8c8f389356a8f7db43ca9bbacbb9942c3ac66c444914ba54500605a5fc50752c54def38743e05dc0c8e3ee7c087ce3d9012bca1abf7477dcc438eeaf22ed6e782df7d890b9f76698c8474c1475a5d520bd90944805150d571c123001147fb13a46ae716fe0b6a0500699c4b598da896f3c5faf97a00b2eaed9b2da0a754db44c942d390417477a00ba800128ec77c9171f1a18ce4f025826d6aae4e0d68c2f4fab339597e7f4110fa2e6dd0053e65b2c7b6b0dfd1dac07741971240470f7454fdd2d8e1d990bf784cd1bab43be9e24ba881e4006d5104b7b27303813eb87cc7cff4993ce91581258a59d28a299c3816d9bd04b6e7b58715ab3206379bf129fff59b9677ae6d605864632b1393581f28ca427e019d786a78e33254c7f38da350443db43b3bbd2eee63e59a2aeb3fd7871b650592281ae326b84905940e104f7c7c5cc664d3ce621f6572079acd3a2ecd5f4d95de5c37b59108d5afebf0b63e6fe6f9a8eb1a9b028dc1faa15d4038a63a7f52e3eaf5df70234f1cae14cb7efc3de30b3833575f7430423e82027a573a051ee6ac49d3d450236594aee28d555a812d54a3a95dafdacffd7a89e30730fa36b2835f1c17ca2b334dfd4df92845443687728bf9f6e52a5ed00dc130b340d5a65c4b878b14decad3e64e4cd48a6f2ece35193a5e80dc25a5a7ca6791b690c53d624f14921bc918613ce586b6ea9eabfeda1ce450e83d638b1343993da83a1cb3b80ef266def541b8a935332a0fdb3ba972f684def2889b629e651295c70b9e451caa23029e23e3c3010552e9d36960e03a4473e1d507788131433369ff46a8deb405f2030c2d3e8514c0b6605b14e2c9c7bd2ccb779f6431ec80bfdcae7f3a2028fb48c8935402c251f7b32feb56e3f5d27c5c11c05eda15ad2243bf6604c9fea69ad074b39bf754bf8aecf2eab679fbcf96fb3c4f7f019119dcf17bb37857a9419d977d55d711f0c5dc1ee3a8b5140d6ec3c0f357a9a53359bee490bd66c62e2ebf895e8f86ca7e7b484e4539594c95a35c2e089f6ef105c055b9c1dbbda04cea81920cfcad69fd5f38d5c385ae77f62466a927a02b79d931f27bd7676df474f5ac5f05d20bdda58c0e0f4c7d11a3e2695ac87ec16ae518233e52b26abee9d1841153a836cef68094149c15322af4201b356933c7645dd1349e2c3bff317aba0e35d6e593ccd6774f13faa2ca6e62675440d61afa5aa60ef8fd2ca44224d7fbcc4fa8f13fd6ea15186dfcea73f6bf85fc0275c6c70fede9c960600b458f6cafc234dd1f12549c91d1893dabef19110343b6c527aaed792391d5909a9b32927233162b7ce5ff881b52cc708daab164a1501a4064ff6e35c7081e0415b267b2eedb50d07108fc9f18542a6793ece45968c66edddf7040f998d6c768eb4ef94f35d9c29e1876b67b843a078ce0b6a88fd75fd62e5f3043acf7ddfb6aa3bf7052d3db93b71461c66cb36f4e80ad116499ecac45191a6e6bda6c7924b8f7377dcdc9815dffce29bf26ee2ba1615a5bd2e3fc75276aa2a92e6a96600dc81cfa69aae46d140bf10609da055c80d97ccaf981c7819ad34f95cf23ca9a9fc14502e5d3fb1afcf6d9c9a3c881bc3913aac5e55f8f43b164d330328b1ea11c8c1baba10b6d914c46cea0dbc3f4e7b38478f2f945f8bc1becd877b32f1554ee683c7276847b6b3f930bdf4c1415328c86c6a185488afb4e3b97f78667db44dac106860222a7cd42323489f7e8fe21bd1b04ed99f72438746870899d745ae45fa516b2ddc87edb0d528360592be593688ff59472ae715bcee5bfebc7f223df09696c81c0b8b17ca8811a53c3658eac08024b2e2c08af1e5e8ed59f64b283753a1a8b7ab4e86f83f7529ee7f1b273b1301213e17157b58c07d84a73b33d3b352aef8c9857384905245b396a82539474fd59cd4d7a2b14ad8dadb1cbd03bb22fa4961937728535612f0db81ffec4190769fa9eb6c2fbce625b3582975c51f7c7b39365ca13416444eacec6f0eb27c63869fe558a03eca1fe4d35921a1b161e346e4726d62b8fb17f7c54304f8b6354d153c00efdf1c4dc5639c09fc682a98f54a79dcbf48576c506def8b46ab5cd2f0dbba14dea65046e4bea0b48e9c336f4c931576d1f3779a7bda92c2fa4c39d5d2c8bbba87c02450806de8b84134d6713248491be0a610fcf36a635087307c0564a4d01f1538a34e2d937297e750033dfa79b383ed4456090109942f12ad24d2668d1a9099105cd141a949ee1f8375cfe1808ea15be9492e5f4deee529d37be6bfffb2b77a3002e3e867f3031f585d9fb98d06f1a862c3fb24a44c0c1ce1101b92123748e1eb3ba132fe5bfd1c39a5f2c340af9933634d9eaecc413b919eb6b8334f842ca8d307d801fbb5df4a2526dc6860d536ad3cef76fa2f5572e4f4591f2b25acc37747db1538835eed2975a086c17a2714d6bf0c1c04f62d9dd3ca8c184edcc8fab5fce7dd8a8d933d014d997dfae08654f9992545ea6bc6d8960df9ea82232b6071a11e5cc15055f759bf07d700e25d7d31cf292b60eaa1fd085f331f530c6dafad5f1ab65d6c1487aeb5e24aa32b92fcb7da986c8b58da5cc806023a37a5086639cdf7ac393c789c5392da84ae5c042e0e872b1c7d904ddb37b1ee1bf04654cfe19820e96a30b37457d18af6bb06248500e18e53aa7e6d3b4a91c09419340a3843e5f3602d6832cac9d453c356a5bf5b20e0b1e615b23de2e5bc56c037d523fec88de8b81309949550bdd5c42a99ae0b45d974b9facde26cca342043a5f9748d6041a840dcc4213db1b51808fd719115c2c6b67aac4a780652dedeca2d7fff261cd5bfcea8852871ef9a57fc760dc24e0d5cc34cf07e5d9486235374a19832b2d1a87aa4ed850661d93494dcbb77f79da1fc4b3ae3cd25680d51e54a66f4362848bc2d1de52236c4d1a2747b143c2f3c888db42f71acbfaff5ed791968cc08b126f70512f49ff103bda01e9d1ee9df14d70e71cbdc69e827f07d3538be0808f1d55b050d4a267aab7b34eb840b9e951cafdb6d04d87803b1a298599b3ec3c280e7fe264c36646f71c020234e12b1f49d9f3e6a75624044908a41c9ef2c584fc886bc19a3e53903a80624217d18aac81c636800bfb5fc8ccc697bc2b08d79b0cc2302df56bf2a5d52c0cf8f3e3cfbb7a660e7fc05355485275e3cb0cef5c65d9539948242ee4a4ec0ea70cc83e6eb1c7f30d3a8c273c451cb0f4fb79c9d43707025197d5e1bfddb45cc8a94b0fac98f8e94234f2e9637b8e03127b8ca7a51b8caca6468e56c0cb4bd54e246f246cc35955c32d08b1bf518e9d883c69d5bee194965109aab08a7d903ae079d76478401da0ca8d029cfbd402ece37e86e8c9d47a3b7f024c21804e74d16e702727c522ec33a3e33fb3a3d6e908f7f042e2e65615f260952ce2539e7ca64a0c49f701265f4527cb4d9f547c9173144fc04c2dff705ac073e67366ccfe06aec5f5b54a98a0a9ec7c379f90bbca50901ac9cb1e16916a85dbf5a83faec87c37c2aa797f6e1b63f2cece630170d49ff4c3fff087032cdb4fbb26dd75927fb0c9cc07bd805fdd815dd622f842b442cefdea652c2248f8885e04cc1c586d03dcd0700fecea473b2b4aabfa45f9304520aa79ead8133dddc2855764eae6312d35bf6e87d6d17709189ba31b94cbfd51d01f82b3ef9957b66b1f7015282f403ce3ef10e0f878c63de97df7ee0f4046914f95a85a6bbc995a50945eeff6c893f91fec3afe173840f2a610fd13cd808957b9c7101f05bd59505a4b92c783823678d972402f7100765c970f42e6ac801951c15307419e5824eab825728960ae675f72411ca03e8a4dd9438d00c9214ec6f97be31c0a807da2cd2295da7a076e6bee1c30f85ea6ce3dc1ec523cea61296bf201e0255876e5b478b8e19126f143c32da9383e1475ca0f1ad468205cb83ab5aa8fb08062e1c12e2b59ee45464e5f4aa64f049d5477750aca4a7014da1396aae6b7b20a262d7b3a81ae032ee1362910972622d8be583d79d0ae674b4d2a84c87cbe46dc3c32a6b1ee4976a33d99267dff43bc73fbb0da6eaf7d4bff6dceb015f566cfd3f094e246a1eaa71220414cf7ea9eb1dc6ac81e991328e08fe35b907e5940838afb428447b63720048878a415fd8ce404c9e997651c66db84877e28691bae006d5eb54f0a13d178ea9a9ac3b57b56fc0686923057422624069e07d6c68ff346087913c93fae36fe84121a8a7ef379094f5fa28478658c8d93d3f423c85a37fdfb549b04591a47747b3cfd1967657b7c7fdd1dcb946bbcf39f2d948129d190198034bca20088828facae374fd03f3a9f8ddac2a4f505f162c50fdef885f8424bf14049bf9fc827f759b4d630df03a363c25dffbd239601c33d05beae0d2ee3fea226891904ac783d908c90aa315c1bff2f4abe7ffc5037979539e2e36b94266e0fd2133292884f3b3d756aa712350f553894b9ed1adba11bccae083995ce4d3d9921ba8ec7cfa3e4ad799420d68a5c9a8b83de4f3997e79f6c9db689c3014e43a392a5261eb954dcbae28efda9f145eb373e8f8a8b538dcc75c2d5c7d0f7836926bcfacdfce22eceb7618fc7f7b8abfd87c03ad7b17692c3accbe08430d52c79290feb243bd91407c97523d25dcfafba0fc4d04208bf3ae8b16e601e6b2e5445369fb9071fe230205cf7bfd08783fae8e73243a407fac5370807b4bf8f4682a18a1672b5a2cd47198847e0775db425dd1aa74f2d08e24bd0d9349ab39de3aad2f4cca48f899277d07e1b39a605b9032231b17c8fd76c5d5a5a20d17ced61401e71f78870820350e5e6dd306646093a3447f9418c0a4fd43ca5f58c93866044ece84e4861a9e496fbe8ad98a9c9695f255fac3412108892d3fc9c0a2259da634874bef41e4c972b12d715f17249bfac8df034ba7fad8bfe75a331fb06731dfb6f627cfd8dcc26556d0f8f45c8fb236d1641f60b47a8c2fb168e385babce4dd46c2fd7dd9b825faa3c753eb027625fa1d1a5262b716933003b5931f52f6d14260e6026f6e4835d46c164d95f928957fdc449ef900a1dff3ccbc3be95f5ecd9c3a31fff6adbe05efffbf10d55fdb1da2e5204cf7a130e73e42080d43d54e246a1eaa7b1b7703b7faca8388c089034ec9169c7d83ae485fbbbfeb68da428df6f3388e2be4d01917905dc47bce6b28c4ac13c45ef327533a17bc33e67e8d2544d49f3bdf059d3a2fb4953ae88de9ba018f44c12bf29b257470d2f121ccbc4f7fb9b2d3c0d2179aba69fc762e5be51e31edc7614037eec9c44815ad37f124e7951d7e26799f8ee264b3d44e5cc4f62706082632cebec05c8fd8048cdc5e73ece832e76ee25f520c2feaff1139f9d199e3bfbccff66a6d7ffa574b909ce4affeb31bb2fbe42080d43d54e246a1eaa7123513d0929adb9b4aef697e3b4367b2bef325e40f651e61370a3b5a67b0579fd5672a6982e185202a9697084ba8d491e55c3f26f59175098f3b47e1e646c9f7f5e27fa9986596cce8686b946704224dee9136d1a842fbe6ac62cb351678467a732166a83680dae0767ca976b76609aa97c8c85557e6f06f33a1cfabd140ee5e2774c519e487fcbce30746c8a52a2e06895fdccfe87ee3b052b8fa0ee3f684526f10e10406a1eaa712350f553891bf72a06349d558bc5f4098997fbaf93d8ee3017363344f4b6308141e8f660a8e783e8c3b03b2f497dc0efda8f92fd91f7ebf67c8fa88014712d16366d970f73867c665473c03eab53671c2c3b9a394e2bc30ed2f6cdad4f959aa5571f80795bdcc9132e9a4e13b4bbfd8a9bf07b8f9166c1149bc4384101a87aa9c48d43d54e246a1eaa71256af9d8c4884acf55857299109e5a21e79ba96b6003e257ec3249bd51f49652a1cd5395e05fb88328f762e1a8ec4eb36f9d951cd88fd5606df3bded4b56a7a185aec8c69637bebfa0f2d6aa712350f553891a87aa9c48d43d54e246a1eaa712350f553ed5c5071637a514a7c65a2aad98dca323749056f07711b313e03d0bc50f553891a87aa9c48d43ca0000fefd385000000000000000dd317feb7e80faa3e0a51d5ec488bcfe557532f3cd69e1eb6e58d930a3ef12f5ad6de3cd27f55f8203387b44eb25d719c02fad4eab3f8279f3371fb2fff4c44f116acac7347874a4b8bb53e87bdd4d6a2c99736eb7b47f1ab07d2c25b58bff2fed3f785734bb7df75c7b28279a807aebe5375a5bdf0771572a62ca9bdad2f6f88c734bace4933bc9d0b2d3d02238b6fd1ab3ce2d3574a30c7db4375c63679d2ed5a3447c1312c48a45ad0115222edc14090fa5bfd7a3cbeb0bebdd94cba9d4a408247a2211936ca367ee08ec37a82f359df3cdd7e1ecfd5357f7fa259ba5fff9e108f541dea35570e91c76856db2e2f03f7a4dcd896013adba4e58cd353922b21c29502f5908679513fbaaf596bd426a0eb9be5819f22f8bad67de736413431f2719ecd368b9bb7bdfc6dac7498ea1df57e0985b5dedcd03eda92f878d19acc9dfc2c3eb410a26f9a57a708730d7a58ccd524b122daa980f7bc6fc24f6c3171f7cb30372b6ee0eb0adb1abec67e7324b9d3462ae8a0be65d36f9a5fb5f707c3b139705742db97cd4f78a9f22ac5e59960000015f5a11710dedc86f2bcb09bdd10e7081eddba96d891f5a8eb4bf11bbfa71b795a116aa3f82528f14cd0c7b0a1ba7fba89b5ad73fae926be4d7332474d8c28214e40cabd4fe2dc7ff390e144da4f84f2bf199f3c76b7a5b455110956b9d32ecc36b1bf1e7a670970f1cfe218f2619b4fbefd3cc17135a2c61de48065e58e007c8d6f709f15f6a539f86e68598b1e49b97b6dea1f44db0d1a495799bda60bae503a8ac7136017fbfd953db9256468893a9c804d69c86efa965f8044d5099750daa03c241d84e4af697e22d9b33376d530af7a0a3a5e058a2c4e9800747db8a3954e3ed1e471a14f36541c7f380e1e8f2e68591fb9761d28074cc41e69cf3c0398d47b46dad3a041308de814a51dec257cffaee00c0a3adfbc078f1946eceebc32cbb0b1bf3ff202dc5f72e927aeeb7d844f1d162042733bfdb43f1d2360c71873cedc3b13db00ed2d07cad1df2b430426ba7fe20b725fdda0b486da63345460d0fb4f09040dcb4713461b033a006f12618a3f33b401d218f493687613744300f618fa3c74e3604a5f5db811a4dfcc8d52412405f71a37e1250564392a9f9b6b69e3e1bd49e5c52d682ef00a8a52629b92fa85aefe381fcc4778116452d0bb828c7d364dcd0a792dfaa2336c0f0a19735462fa998ad446920d7fdd71df25d2cfb6c34ed1d4795e30515a9e6825663ebbe40e9de9296840bf4162982dcbfe652aacd1500f49d0619b62c058284acfed3eabe340609e1ea331c020231d88c7782cb4849d5f6de1c6ae0121e8db23908af34193eef32b9a644f585198236afd22a96f9a288bae94732b3c841bdface420f92e4bc3eb753bace0e955859daeff17f897a9be3d53762f51ae4e2dbfcb2d4e5d9a584d4d6e8677aa9df234c83217baf983822ebdf9379b6c4a0f712084312c5e4da0c6fb5a7856c50429ede9116129943fac3779ff333c05dabf37e4b9bad8815315c29185076898b35ee59d087d5ed4af3d7b556054e464fcccd352f3d6295a94a80af042ba18b6cf25fc21508d90a8c02edd1e9da3674ecb7863e09348c50d7305ed3b56aae13be1e3f3fc063fb345ad215be3a1bfe7c5769d582686f7fa637c1a5a42323d49042679d2f643ca433f2b4dc6e1be9ae421271021235ae2a1e339d0837ad7d8a6dbd0f7b458a02860f06e034866c3352955abfa522d2780afd4a5797d4eec64297b0c1525d35919092cb9332affcb77b8d35bd7d5abcf3f6f71008d0ee48d928abe0b808f5e5b44933e9ca01e9afc311000000181061949a72beda089f13a6ba2861f5b0e1b8d130e290dafa9b1ef177d6539fa8727ce9a3c8f021783e65be515ec181ba209750008933e11429fee6b3d7194ebbb2fefdfe775bb29c80fd9459b9354ff713a5e21543f38b46aef6d2ba706edbf9573e8617d1bdf14da87fce3c15f6250379326f065d5032da3dfe254a1c675a8f3d70d39b6aafd4dd49358fc857802e8d44ff8bf0fd6c828882762d67be7d200cde61e499c9e476a943dbc27b50332a1e48dcf6919dd7ff3a385a4d8d363fda095d4bf5a52db026efa7fa8b6fedf1e9f8e494e334b41f4deb8bb9427099384c3ab28562da99b27ac6c1ec004d764fa764b7636eeabc3c32ffe695d82d5c9e94bd905ec7e66e00add510c3381e377a2055fe7998463461aa244f08f21f0141ce5aeeea7eb4a94b9f5bb22911ea9fa985eb856a7f12858f1d95ab087b3fd4e176dda383ed499554cf460e440c788cb9ed853bf4f318b610bb998da576fc06de1e8c248d31a502a3c603f2b18ad8bf49b29f9e5f40e5546491f42588d98559a2ae73a0384af2ee024b5f8c0cab807467fb4e5707de827f0b5973cda6d50f23111ab99834133f5fd8c727e0c74520f70159b247ff7df5814f2c6b6f31ac3d84a3c0bd558ab84392c48c31e00d52841748348d2b974f9dda0fc7b840d41c3433e8d9a91186511556670fc840a329ae42fb3c0e44332dbb1315d2478de800e02400d7cdb19ddfc619dab6fedbce4af06a40d831ea562ab80e80d032efbf1500e379924236b7e902557d1080992b5c32c4387331742234b8a20e2fe52b522468f91ff89ea95e2a43727850b56b7315ac28d4913ad3569e79e461059c653a75fa710256051190929ec6ab783d020b75bba51e13f3026d80dd5df54b9f650a7993ee5681d1d52bb4a08bc04ede03688134aec56fdd7518bf830a66cc12e82ad2632648dbb8da8f4cbe6177c26d1c5d895d1b67d31771223a884a9a57d926038d10b26042a6eda251a0d048d73ff9e24c3708b8eeb698fa36bae4a1d8331ec268464661bb9d50dcbf89f9ff5af3cb391e9e3c75f0cc1c5c7c2a72f0edce67a6b8376361662453bc028e6d5853c6f819dab162ea513d9f197f9febad2a58c4eb8a561a4dbbcfa459ac61cdb8335e5d619e9a9dd3b5ca04605985ad76ef47b7c19cc86294257796b170fa62dcb4fc1d4dfcf70f637cb75cb5177e6e29d25474ebfce403a303ebb69dd318fb0e15a0174bb86062712a2bda5a6b2b0b42606a6b6743c82a690c62812e35565f51599ad4e32a433c05dae2f4b2b9019c821885b087712c610a646beeadf1dca6b97840bce5311e2a1cc38b3c6bff31a797951e72e6f100556d65f2697b124227a2b83724b39fc82dfdc9b1c1c3985ac9b6f8b314106f949c1e4659dbcfe26b139d779730c90320905736c67ee531409440a636ce00cc6b9c51f78565767c27e71dea49616e216b4abb39e80e8d75097783169e7b2f862cba34cf09439ddf22bbe2195b7f7b389df9cd9f6d8c3e245487a771048432108b16e6a2eca473d44103e6ce3fac23ab6c1842feefefe267381eaa6a5f7cab6b2613c2000166c7c21c22fc557ed33f62163cb4f7f752b8c7176423ef683cb06f144c29d078d39f42a342c855b883e2c25c13a3d78d3341be2e81edf1a869fceae2842c5d21fbcb912449ddd973bf4da22bbd83788ce7785d38cf82274738dcdd0e0307d47ea0d4edf8474b8ae6c93abc88d679c4b5c44248e5c0c09b43a753cc2a164324062512060a9f0afdbc072aea9308131234f8dd5b50a7532514db6984b547353347f0df356c5d5108b86a7354550bff16855616d11996b60d197fa6408249d41b3c46f4cc86f7fa1a0efa6a643d1d66e2fa89aac427fe7cd1d8174432d2916879c49ccd82b8e48df44aa9d75bce82e99a1f336622f3f72bba4cdc1e27c157cbf694c7bd08781d401ddecf4ab3b2cdbebfe8ff4e6799e3478e58ce1b0a9028de62b94f507d6dae80bcf874de69efbf03d8e61899aea8d8d0deec1a5aae28160e58d5bf243276603610d8849ee77f210a48e2a4b47bf1ff92a59225c62b8aba56ba3a4aec05a23071734404ccc021a636e2ccd554484370c7d8c02b20188348fd9755d49ecb6bcff857557c478368a5e4aede60322018ebb3f63883e40b6fd52c5c59fe2fd1de05edfd53086f5056e7faf71ce0f6c0429c69ddd5e2ffaa57b619d7e2784ace96b1e01d643b97d6ce21adf2b6302ad060ab29a7d3d4183ced9bc00cbec03363e8f5f39bf76bb32c791a23a51fffe3e9da7907535a3668ce8d5354e11680d2aeb905023ac90412915847d791a3c82b71dcdb29d8a8ca2b4d0fb484bd02c6588a0bcdaa1fe1a61753054b1995b4aa51e6f3713554f1ef58772b7450bd60c26bc5efd32f1b76cd631b3748d6e5ea91e05483660230521a6603d52929de95d243b1af77788729217d8ea3174d3cf8ef6c2d729991493e1a7ec74401f9d89a56b6bebe82f5be4ddd92eb4cda8a4b8b6660d5cb75b2ec4c13d7d063f9ebd3591978be2b17fd65090d8a4ecedc0402d7bbfe254f02e2c5f4a1a6173a389f924546eb95b419a3bfa3665cb670a50876c69a1dde2291461afc8cc3ca37601dac00d2af0ca36326b180915a62fc8e11654478c6b2c2d500c9c3ed05f2f7f501166cfc055b2a3b6fc67588a359ae7e3bb377d087831ab16d64ca787874295cfe04a791ded5849d7d4b0e55e5a0e541d88e475eb832597d5bda85b4b49950214b1893c9dc6145553cc48dbacc9d007330f8cd5570ce9430f82046659a214d22dae81643db842d8c9cfa86f9349a1fce185c08dc7d43383f137c90cfa5d975a2433fbeec04144a77dcf68114df39d23fd0fe00ff6d4b850ef5e15bb14978d87ec1fc03465e20867d1d43f57150c27212d2c1eb2187b8c32e79b40e35f8bf80fdeb8b516a7a232b6e3aecf2aa30615ebd3551e847262f6b87a29fcccf18771a761633c61fe02d40d1d9b1808a8a3e985ccf866e4ce7c17b0da4880d651de6f41512e2ecdff825f6d793f56dd3165d36f181bb6eb67ead8029223c20b07cb35924e3457cfeb568ea9a42c518aa4406e076b7969f6b455b188c050ccbe030f58cc0db8bb563e87070d902fd3974e29d5d6778048e940928a838998aed8f98e165c1f8a712476f702bf7f440e2459c4cd39acecdb2fab1ca56812dd2e5a1b5cbd48a08fcaac2b263630caf493c659ca377e5fbab17407a75e2834db4805af804bf3d526e4e0e414932b410021a431ed1cf10114b7ca379fcb5ca2b95a21eb1f6685999b3231e940429398b1e35370764e305a9fa4780c4ad5d0c3062e811a307e852a1d06ca8984df40555663964fb93b61d5c2f2506a3cb821fdc08ae2c6603aa074e9fe0ae9f03794ae130400070cdfaeec5a26e836b7d99eb7d1e9c30cda8532db84a4fb4ecb75bae8d79f48156f18c7c3a5b96db9556cd32c56e7196578723c71b791d0b7b73d1a926efd063a93518b5181f870959d433ed2909629e6e6d793a1778e35c02d29183a8f0835fd23e98f3a69b3393080204320ff6f1dad01b7f9b5298a6e1796abbb5d8cf2170b6792a04367eb9ee355b5eebc0c4d63453b3838efccd6798c931084a937670e3d0bcee1bb52faf21615a7a995d385b31ad17fbd5f9d689f5c28a9166891661d65d2113a3f73144eda4eec321cf216aee47f87184c9eee26e8fb76b402b39c82232a5c9bde197f930368ef77be4a68405d2cdae8f77c26db3d86f5835c814cea2571cf02586906ca5bddf57d58862a0cc676c50ad2396ed57390829963422f550bfa7197530b3ece76f039602a84ce817ee64cbdc74f0d26e05274be3204f53ae5cc2f89704c00e257c3281c836ca7ffd24a7217be8d204d5febbf1462e77a94e87cb13fecd0baa51a25bee274fcba12da7a0fd739191db1631af44b367295cb10ada44920f8f2a6ddd3fc1bf6661ab016cbe7fc066b2b5a3219995b50e46e23ed47434e2fce8e4cdb93a3d1ae3d908d18f8e98bfb93ca28ba87c3509475556a92245e9b917c053ac88cdffcfd1f3df2685a3682b60d7d2a087ab56490f40616cd73c4b59b6a9c0f75bb230b176a6f8c592339858e69e5aab608687e10057d25a455e5fd4c0b7c674b33c109ce7cf527f54c49baff103590d75aab2eecd27fcd7fd80ac3427a40425de8b12f953efd584d3d21de5f6a841b8221bb67d25ce2dcb88133b52223226709c8015effc5fa810b52922359362ce31ae4dfbac48c9f4f03e99340045d493a581d73c4a9f098193ad03d68e4ee4190de8145da2a8637d9228c70873152c9b40e651185c8371a5add3a91d8edef97bf98c2b4dc061fb7244e4585110986cefe029817cc89d303c375e34a73f51fdc2bb783ae766da9dfdfcf60754ffdf2f2fc3d8a84313b647646ed27d3b0d7a8dfbe308e2c6ddf9b3842e13f3c1393d04b6b900631db01f72a82d1a9176b9106fa01eb6a9ce8bb9a7ec199b3d04b92de7ba493b0cdad23e03f245fa4ef001500b76995054fd59296020d2bcd6524eb203a2e223235f87b92e188619caca8c7b0d368bf356bfd5970c23bbe32c559122f83bf0e3703f8fd03774e818873488cf83a0c93c735c47b04ab7487d1a8b917444e348cf9de2cf125e0359a0eeb2416c8b4e44d0aa1b9e1e5774a2eea820e06b36470272d572286dd5b9bd2c7dcf126580dffd8b42921ebb1cd93720961c338df0c7a5c36c71a32f2adc20a1d47976694c79f2480b1e7ea055ac39ff5725cbb85dc24214f1308b15473bb82a65884a8b700ca93b02a7e40c810aa2fbd6f337d93f98583104874741ddce6d945654ef0c284590bc186135762cf47577d45992e99efd22b29b5d25e87c43a19d3ed1f7c291028536349d5086349549a9eeed0ce6e8a62565ef0484b131af83940bf874eae8f5451bc810b757c721fc73369a68e24492d0b8c8dc9d6a9101ebb93a4af5bcd0887b450ea883a83d89a8f08fa723a309ab043e49312beed36793b43563fef98c05c6e778473e5f3d07576459e7daf124872745aad5377da7130283e2db317921bb3d98bd62af38eb909a6715ed96c54ded0eae82c244adc6879cc3e6504d210e3f1a8f43d2a7db4cf4ae87846ede75a12fd5e5d97e42ad0f11ac63fa41228a4cd9b7c92f95f2f17c2f1a22b11e0ee93dd7ae5fd8e9a3807f1cb82619daaf0ba363349e894423027349aafa5c2a38b0c73929f31836ab7616caed172f0bfb7b9d08812cdfd5436e2e7d6764e2309da7e70952812a69fd4e5261503c7eae332c35f78961a551440ca1aea990b91362302b066ff4b50e9f22ae851f1a4e0652354a1ce23a174bc943b31ca0c6039b4c12af479595a313beb41a9ed388b51dd3f1db4ca38812c67766b1c61ec03c2a5ef13adfa7e93d22ebbd423f3676157cb5da8cd7ca427881c06348ac20c13757bd43b786c1c18169c944fa76079eae9263d7787d97189482cdb578cc1fb129414fb71b1d7ce114d9f4c1831c65c55ee4077442d6c460b40bab05ab4fa4246145c1809780b098fdf62f8fcb35f5dfa7caefbf06e613c8508f93efab122575659afc4d4c26902ca22947c8010b5403a05c70a19d911dedb2dfbbe309d506309c7834fa5dff094efff8b0a1a31e8882c97b2d86edff2a23cc6388a946a0cfbb7ced362ffd420538a7880017dc3e1269306ad33b02b71acbb5b74687abeb66dd985bf05e7caac8bbde1e7fb26855b77f64469ff8033a2759ba5fe3bf850ad440539a3329091867a3d78ca13333b95ef7430338b3b2149fa8d6f23ca01385953d694decbeb130ea52018db59e1cd6dca2ff9877eaf6f8ddc5d151f4df1c23384cf784ebc49d8b676a094c6e801369b2e0d6140422e5913b4f0724b649d8df8997fa8992a84eb4143954915203f2ea0fd2427448a8a284142728289c51b8b910e39601081c1f7b2a320d1e1463f2554a34013502cab9bdce93f0372f96c714a4cc60cf2c101534d40ac46cc7fbecb24f57e89ac5c47ee466e3aa93200a490d8137479903a09d8698855a53d0926eaf84d36678263b38f4479933c8d5389490840b8860fcd6fe15349f461cb2832fddf863d3f25753d1cd0c4959da1699641b7e45dc159bbc407fe0520a32f69dec8615dfab40338684c14d6d733e2553a18da5b1623fcc3435376735269a84df8d1b73ea0487dbb7040108b48233c3ea6f2801be2e1c6abee36e49107a8b12b2107344576f19781f732c593b7a0e7381be64e73bb4ffbc868b525bb12294124e2ddaac82483a0ffeee3bef3cee4e686c44a28d1fd387b3aad38081e95f1d38f37adacc8f3a1d8e883ad50300a903e91f89d96c39fbce561a2b42461244024e39f78d7c0f9986502eff3741c7fbb24600986e327423d840dd777446211d496c95827169c7699019bf5e762d6760b54057d051530b57885386df81475b0baa5cb5a7031eb94bea9e134da994bd5197cadf9714f97e3d83f7ab279d84d0edcbd88f327340b9c6ab21553c2ce67daf9610f7428bf381e50cec695d8ddfae6340ef2725da8e7900ab3fd499d7cb4257bf09dea7a2d5d9a58ac9785b6504040680ecc77fc99c637d83cc88fdead7b814a272af35ff00a758b63d038cf7f93f75e6ee99d7ac83c14193388e7eec2bafa53e5101ad85a66b603ec1d9a0b7a8613c958d0fa2ad2e7ce3fce6754f4a7f1cb0cf94f9551956980cbc2cca9d046306c36d2293b61e47f8dc8747a6c189170f1386d57db80868b5acf02b2c22709d80e1c8a4fd1fc1a99b1b7de4326f33e1f51ea0c58c220148baf40afd75724580fe7f88594f4eff16c853b69bb9e1e61dc0f2b7ca7f3eb0fe211df491fcc69bf66f1d8e268c187fd64ac5d51860ca62e73fb98143b2911b1ad675c81ab945585af66ef2ab7d8431604103bc0492a8fb1dfc6e31080c57c78f9d53017c52d0eafea78e33fdd06e82ce22aed828d4b5189d404a1a562d6a11ca2821a78d8d22df7b4c705c5c93352433dab0380436f12e02c88263f5cf3704920bd60c58504861bbafe2d31f819810fdfb99f880269dd21245b6ed26bcd615c7630cfdfc3af6ddebba6e0dbbec535490bce4f4c55c69301e47349fb70ce2c950344c35c73eef74f56c7807e4c66ed3c7f0296f29bfd809d2f54e71fedfc2e2104df3e7571bef3d8664563958fea83474bee183a877d7182805a40ee5483e0af4bef38f2efda0c1c9ae93bac77a9d6bdb26e42ba39cf0783c96bf738d9988c55fe1740e2ee469c55ea250ade649f418a40eae3d7aadef87d6bb8855cf13b0647e064b7c6e33493dff339a51fcd885f26b4dbd92ee5875fd9af84225f9e4ba605a9602b5f0b24f03e71ddb1dd29b38a17e11705f91d76ec4c314a3805f956b8b20ee4dfa97c59b318fc344ccbd47241e06cbb0df87de853af963e0a672e360c23b5da4d2a1185387aaa3f50f4e806d392cfe4bedad165c63f7f78613d9d729b18d30a243f800c24390471e435b8a662b41d7975cdb3c12f68d62e1929b8ec2d7aa29638c9918c447de10a0a11b9f79dfb010fa43788a8763317be8923b7e2d736e99a252cc9433ed018bf0f3e8a5c5b8b1872442958abd48f52d44d0448b58f9cba631f31c763a1d139d7d06f747b3baaa44b698ef24f00779cce335ddaeef0aad85fdcc0f831de268bb3312167360153b5c7167e9fb5a4adcff742e26f41a5b3e6c81e61d7d8a606a0d97e166c741f526f34b667f36bfe32b7608c66bdc51db3cb0bb36f9920c0fab04844108627eabe3e15f0c68a12e0562489d70521904115544afb922fab597c90a7a206fff7a51b3849d4da440405a496af961a16b23c4718acde95fb937d41d586d7fe24891a6125cce1bf95294beb16fc7aa424f7a0a406ebf86f9c98ba10b3cfde401526d9816cf34627afb6eb2f2a8782f78313db10bef97f2e0dddda70fed3c27a6b9f9b0c9d6130bb49ba0ba6a803e01024b0386f98e5882cf479bcb481716a2a838e21400038616bdb3f4eff5a1ea204c3b5578daf78e7b74ee3960330d07855ffeac7d7a588ea0edf2d0900cf77c85feadd8d55b0e06ab70585817040a35431478659bf3e5983a301d5e81b36d166d323531e1c8210e7b6d0e9f4f106cae746da72159b5c35c430d946f56a153e1cf91df2a878ac175e449a5b6a66566c64d9f32c02284ddb3000092d71a49cb3de18f905bdb73462aec5b09732d447af1dc6861fc5a28d3426d157ddc7e5b34f2deedc66ac90a4b9ed216c8a83a2956cfcd4d18481a630a810cae1a752cc6cae491fec701464c6a6b9ad94044b790ea8064266c9b4f42946992798bef78d0ac1b209e277e3b40431ad403a6b052855b51583ae437f1ff24a7860aac21703709b2ed5c4dac4c543b2a19d4677df5e5983b0568a7c490d2ea59e4c0ddef7bf260a65d0811f7862fe8079dd0b38ad874d861b3d029c2f830cdeb4e5e2dcda3a35744f39ce6c7f2374a7c63f0126fcf254ffdf4f711fe64ed1f6224e5dfd35f98cac7b9569fc28446b5a0becdc15256577fa63347e3ca5988b6774b9d9d11ad3fc8d06fcc9b942f1cb04cc9132eab4c250fe66cb7f99555b4fae040333ea7c905982f2bc8960211f53f0d63960b67c50fe5ff439ac8022dc32d37f55e1a36be5e745345f258c7bce6f56d366da3964bdc1aa17c7810de81cd06df3f763da2bee887bccc6904c510372dce1ca26d064b941ba27a73231341bbdb9f08b9172a4f127047a7198db6e8b2d55b8982f4cc0268b4ad0dd61bb08202cef1cf21e057d492acba30999477902126cee1f0cef52d6caabb8b2f90c4fca54bdfb19901b3a21e881bcdd95b53ae29f181ec0767b83fe49081e83c1e12d91fff55d662921f5fe10e8f74f3f9333aaa238c6df8290d905ff5881b9d541b837e8ee3acb734016596289c94de1fde717515879c370574bc03e08fea0361aad525a2c25f6f289a859f855f05aed022b83701be318f6bcab39f67a1dd5c56a22c25c809257edd5c59697fe65b663479d926db997deb537fabfeebb6e9dd383d083534bc06494395aef16f29b522f021195ad50d1b0227c1235dc20fa9b38537c4a821074d70d61cc6979a582b8c3fa2e899f47f96c951e577d6bf1eebfb977407523aa98205c736d18822fb6c5841c96513154f8d042d3a8717c25e9b63d27cec5d37e8a303b16c515d2fd192cd4364ae056f0dfc6903c3f3718858ec6756233492824232fb08972272f8a15dca5859940079f0efe6fa8a41f96ca48b09e5f92be6315bc19228734b55fc56d4b256e8f48fe18cbbd7d1187faf9fbfe3ab9be915233b43b89e6f6406b47f43bd34e2a8c8e9f37588aa5ad9c2c32c67293a54ec39dfa69d6e82aa68e9256a7b852435ef9eea90f35e41db86fc1eb07b1b7c8900843a42c49eb32ee59c3b69a4944418d6bb0d7dd658e44da887be5222c51bab6265217089449617cd8c7bf0e1fde6e295660e959b3b3003aa87e40991535bfb288c57dc9fcda17d000bb48a841c7bc35560e1e3553bf50a716d64cee189da1f6ad15156416def34bfab03e21a7c9b29441efe731a2e0b599b4c6035d5e6888c4e6d0f9040f45a25f86b86d77908e9cef211b6d3f97f96cebb2b4cc553b1856a7ab30311f356651dd290d18257ad09b4aad93af1a074abf9c8cb162abcdaec2f8de7dcbafe43e1e0c154c1af24116e681c5a072ddef28f1c471b417c372cb62fcb06118fe65150cdb58425b71e3fab651b3d73b757c6caab4597e85d912a6543e905d31ccc057afb906faf21b2897bcebd349e2dc909ea835ae86512f21e2c510bdcf374de7fccb5a7d86b992fac71a12a4d7b95b0ec23ea7b4e1c51e5a1c006c7688b9849d04c03d46420087b62a64c39e94b82a3a8c0e6d1016ecb33a2c15c5ad8083f797a2ec4b2490031cd16208e1311f944493c440c1dc012072f1ab0031f36cbdf6a5ccc21a7644a1de8e66b547b0ec9990d974655fa1fe4db69680a8dbb6a07f6a1e9543087be2923b3610583ecdfd1364d561df32dde29e26bfc7a13cd0b0d3603d6beb764690893aa01606f1b410264f5902f45310f7a2fda7ccf645456ba5c51e9f9b96c9e244f0f380b0d3a44947c9090a23f70430b35fcd15333bde103b7976701daffcaf6c6952997acf67cb676b5aa65e965894cc1d99c14d280383ebcf9a4caf557549e989276ba2b2d8bcd6a1d95a0e7a160262f5501158dc777883e051efbac78fdd685b56cdd129ebdbb4bc864e815449c707ec9c3f736325db27a7db4bb403fd13886e32ca2b0cd0e4c0b64a64c454ae89da3c93550df05d404f4a986d2aec89a5670bec01e4f2c7ed71fb8fa2b80bd73d1996b3a9e3ffd003ac6b79c41ac49948763cbff964c92909159fc042dc279bfdb9e2e6f332dec7f3aa36d2cb5f77cec41044ea6f7aacb265b10013db4159e3abe3320b7fc065bba838b1df36e9df0a8fe094bb8bf348460f610c57b305e0f1f4340b0358684e797c1f52d02a484677111469484f73e722091ec9634e90ff32d7c944d26c8985eef2733b5a6828e9d60c38003e37a80980ab94d608e5e727b19ffb0724eec4aa55f3ca81bdcd7ff5ee37fe670d5b99e70d5ff17baf24e44d2e4657759d00972a2383a6f20917a3b4366317de2aa819409b1c0dd7721cf040a8783a4ab4b2ce87120e35164e6b13596b7958e5b86a56671448ecfa3053e6894649aabf211cabe84061c46c81372e1725c949398ff33204b65f9fb5859ed0768342d7db1dd27a2615fd4ac1e16dfa5cb04a624f54b810cfede6e1fd01cea438f06ed22c3a0a28748c67988c9f4dc0a935958449fdb3b9a2cfd63c916aae4751ba095190f1c4b8b14d07a613f99f030fafe614c997f7634302f32c4def618f95aa6ae8811bb2d0a37fb5e4f5741cdc1a402cc69a113c436cc562839b27bf45c2ad3444515c92ea4ced916fa3baf8caf02c9c5261bf17ee723292620da66e4aa0dfd3d67c5b88375c2ecf9122feaf9acdde9ab9fa93a142d87b96026bc03afa8fc052b1203690ef61a7ffd8e603f4d7fecd1e7eec41651c1d28b28298676c818a44e3096bd901dcf20424683102cce50960b2dbe2baa35625a5a1c9f05bef3cd27931e0eacbb49b142a52e69670ed759b3f48eb4a902608f2c694c2d16e5fa88b969ff3ea83ba47666646c2745768487785dd733aada775e3c229d12b9420d89e1820841c4b9fa0e98af812607ef5aad7167fbd5f578ad3761b1cf6d9d8fc2f13a4f5ec4cca1135249a7f572d5208a0832dd62ad54ee58dc8cef4e4ec511260c758fa17f86344ffae198565a70f2d2b7789800aa03de610d15bd1c833d202e20fefa33ad5efeb1599a1efc872a56726d3a2353696698b2fb9607b439c9360a6f0ced723296b8a615f81df53ee04e20402442fee4d1e24f00d6bfb5c839b29aef4b144a0c5339802e33099f541e11d8524e48361b38a6ed3362a66549cd6833c7b4dbb6501e7b18c0bc9907f38da597ee222fc3e65f9f6393102c09da97cb0684ce135528ecb9b696684f8578f6ecbf904785ced81153c3ac764173db8a97824eada9431b7a2f0c55976a4e5cafe91dcdd5c67b47002abee29dda5e3d37872e0f399afe0329f6694ff491b9b1b9f1e8f492c449dd6ac407067b76ef5b8e5879934915d5ef3c2fb91c215297d93291523477beabc6c62bfc731a8a0e88f7eab6402e00393d27d4e8843e742148e716941ae70f491c6e28225f9698f63f167992cb883bc357d7bc11a2e2535491d415c6db7264ce482b9a1efbc38435253ed8471918e8f1b3428088b68ce52c5a24d9eb8b3ef7317ee6a9658bdb996e76454170886c6b581fb246674cb2a3dc65e42d21ae1002211b3f9039846ee928bfdd7e5c7b79d6e8c88990b0a4bdfe8ed745605341c8465131abeaa21d7b93cd804f6e4452005de924923ea7bc350c2fea2c3e109b94fb5d4298bd3fc1c42d10ceb75c08881057c69fbe705c5b309a943e2106c2fcf75633b64796079aeab26cac9c6b1d93777e5f04c31a5523905b24458bdbf6c43dbd79280b8804aa4898d4e90c0662c512fe5593460253447ec617149af51292038b00a8b2b1a19ef11423f144a55a92043f071592167667dd8d119650ee18872b9b95bcc882f25c454e7214a63f82cdcd16b07894cc97510750afa169b8f533ae10d2b8c639c1f53186485502f59a6720d82e7a95e172a752d853ce4a56a6710446a5c9d9437ce94da188b020bf0a339166bcbd749c20fe687e0da4d65a87efa16ca5b3c680d1af4974ed0253bcd1cd3511a42168db10205027426f76121e6b94a6d2f8fdf31c54b0b767ecb6a9969f63442c04acb6645418cd45e1f7d9026860e7ac21c2a0cdc6dc740856c3ba2f31c32b5ef1344c6c6b2a9dd7ebd92091da5820778a845e63ef57d19109eedb06a2cbaadb20084c3826b21e7933cf754c14a79440dbdb861d54bed9574192d00b9663282fe198cb026311a4d73fe3af8ef256d1fef40a762abe3765fcc2c0d792cae0d43fc33e1eb9342377c4f38f2361c363eec642dfd27fae892326416f6b45ee0a7ab9bb874a72ceba0bebaa16551422224996a70868c5266bc67e9c7626189cd5305683c7410e38e10a960a22b57cc1a876cb4c518403e0265e601c5bb5e2313715bdb834ca023616682dd0a09ef1c63c3b55ac5407088330c69672f03b3de9b92bc609747878cf6984fbf97b31d36dda3e3b036b82bef12276205d3a30c88126d9b6e714934236c5c339087d7b5b3b38251a966d0c81856701eb2f370818ef8a794a1414de116cd35751a6342cc214a07d6a0e63938de96059add522248ea8b3427580878f65e0bb735772b14d325656176dde060a80aeeeb5b41c39da9309290560e79ec21803aae36c2272a0367fd887fc2471fd25a39c9c0c881d675d29699f07f559eda2117ad82f90ca5d81685f786d187a8eb1bb6b5d2be4db5c9c527988845cb65c05eb81b0e8e9d13e8380f0d569e0d940cc9f7f9daa1dadc10eabc0c797f24de8327b0e31ea16ccddd445926fb23e4696ea43137709bc0ba9546f18f05f2a29c41e4b93c3aee026bfcb75b23f2ff40013639e7c89f00e7308e99419b425b7a4fe1610f0e7ed76a6c0675d1831fe71fcdc58fcb86e280de8cf3ff14307975d5050494299663b85270418815169acb3493b708245f278ac190b7fadcae4b9e15588f0983351d5c03c5d36a0adda0661c2ac50e64563010fc37b7e575bacd003bdc4d27b1dbf39a898cb226ac99b24e857dc3d639a04f236e7e9e176ced067fcffd104dbdfe926c69a4ab5b36c38e3cfc05cb5b70cd1ecc80562df8fd08f47796e2db9938b11ac06523b6f724b34d34f9a750001a76dfcd78c37bae9b8a6619ed828def3afa4ca64d750c8f314bc8b0108c8919a9481dc1639126cfd7d59608a039821f7e487b1076deb83086c978891084361bd77a4643e8854a2e2ec2c9e3003627d09a957b9c4c4e0923ccf85bffd7206c5ca5bd45ad4fefa6cfe1db31ada95685347cf307473ee7164986422881f510043eae73e036499d4bd3ccbd325baa4d7b99b5f5b1e055179bf9b8fdaa910ec23056918c7dba9acc5be3ee68734a3fc2f426846469e72a8665cf8a18d16258db7fa95114751758f52a00a8312bad2e95db7fb6a3c82b32a7fce5500b90750f7f7fd1ff91d7e5d3571829cd6e903cd15f4154daada0cc57a55a4f98a060dfc25a2ddbfacd2fa3f849a234dd61d5ee899490b1e3db8ca1ce5edf418d38b513b7fac77071e99c77b752f6537adae2750e19b61fea5140d1e40b64ddd81cf19a0771b5a2f3c1921d0acdd578a79456eb98d23aaecef4a4754bddabbf73ee4b20cc825d25e3c90afac5e87b2201807a6b8e9a36047a311d017a65da4a1e6274db736690da22837dc20eb1a2b6b4ef45af528f93c2494fce021876015a7b6bb4fe1eb777de4f8ceb38a30508eb6fe8be207c96ed68822f46006824340f238fb7d467772a0624dfbca415fa43dfcbe12986f6d18e9f6b08cb1a980226956f76106a045089894b7f9834cdfb52395e39f8c36ed9777d5a397aff4ea4807ecc339e5c0e0b2973049e7480083c127277940e9fcc1e472a5692ae16c1164059e69e7343c6c36f42f88c4c26c21a4bacece26a66d43aad3f0a932bbca88b35a51992626bcf8f35ebe2d257d377f6e3c9d6115c2f695284d8ab48781b7810ce231a4fdd90e72759d1a0cd01d6d7a0763e6f50e776707375ddb851412daf633d618db4836bcc6514f452d40d49dfaa6a133e7610aaab2566e2118e4cb811f49315d8fb088144b199fd7a289b210eaab96696e6fbc19a7ca01c78559a214c4786479b1216cab487b18ed16a72eeaa73e733281131d2d68b941f9b8709a187cd1759d11ad827e54edda30795e7892145a63b06aa3c8f525e2f3b821b5c4baab57cd766fc52437d4ec6afb3128e9bd045231d1aff9994c02de5425921c9df68dddbc541f3fd26c0fa539546884773bc126ce657753ca1e67ebd8bf3799b2e70cd7d5218f67b0eda788d0a6fa3e56e2beb025c07a561e096425b8e22baf3b7a8c960ed6b878852f959c635162d0e5a0334a4cb70968fa6cf4ea909e93d0a1cf8ece3522fbe063e9b970b7f08e5e2cf5392ba7da732a0012839a7f9b04dad9d46927b9d45ac56574fcc96f563e6daf1481273243f72816b1ac2ec710725258a76c953927abc01a3c354d05d09eb967a79b06c9d354be76ef66558527baf0992b1747995750baf0ecc55c24dcec585c10f0c28d7466f646673fab0192b2dc6d7b65a586b85e5451996b7f64b4bf07436452442b13837e3ab2a91c7823ed0fc832180188a60ce04f2a734abb3ab8aa9ba5562d7c112ac267794e7ecd3d7738d3077b819e989c4c29fbd07e5ff142462f1704fb434eed91a0af767fdd1911d14bbf9465a3491bfe3a885e9ccb7d702adee2ac23ad090f73eb9711c6393703798fe38d5e9ce9b4031562e635ddbfbfa1b28e200c8039fc58a6752c7addf3d987f2fc9939c743320ca33cccda298b167bb31b466d2eec8c50f959be8f7d4723b2f312a8ab66be40223c9fb3975f865c9eddbd042d0dc60a6cf435f95f1909e7464d686efa3cdafdbf6bb0f61b610d4dad8de9e982fb847e67b9139bb037a7837ca3e5f164fc72c13c232f72fdda1336feb13f33d2a7cea5cc92031f811ddba09532d91e6ba928a47ef1273471ee689f4eb26dcabc0e0fe7daab7684e09075b934619ccf6087f1ab17a6974b12fd8cb9d9eb45debc76cb47626f285824680741941e996ced84d5978c0c3a5b6a9e78151d89101f444722ccc92f2822338ead82978355347245dfffe1709d35a8caf5b94bb8871620418eb72e7fc228da5a57503968d74cdfa1eaee7ee9164ae63560ab09795f31e1e8495463b70991c386214a9546102239b6d6224a048c447ee8e0d395079bff9e41a386c36f08352430ecbb3af66ae6b2ac9e29a21f345bc4f10959757bdc8327607d526f90a4f4f32010fee2b46004a6f740efb15acbe53c294fd29eec38a875903c7e550202d825d5b41cce6368dfeaf26858540a0d914448f2b24e417be413b0230e29d4b9d6e4afba3066cd09e68b971a5a51fc234ff112d0700175a8e2bc2de496875431c69e76c7ff5ce9805fa873f98bbd427ee2741fad796aa9f6720050034e3673e2256fb1958e4034e9fe110b25cfc9fbffac93f9fec79383e238a7ee1f64e3cc6a167f4c3dc943c5fb5c6d38ad2b9b3516ff85d73f4996f4c81cd2f3c68e74da530e2fe8ab48f784fab22e25b87ecdc0903e3cc65978e99ab97d88df71ec98369c1a344e79241f722f45a62e970e563aa70eff5321c0582f048d9bc9f6208e4be318bbc6b1ce2154e4082fe33c998d30b1e317a8b9b37494794533481927e43541930668465c6bdb2c467614513644c5b36f2315d6b4c39bba4504bb160618d5768d4f411b5c8f544e0b13d43b1d0e280db0dfe73f87c2108ad75630e26bce0fc07ac6241a91f232c8f0151038f15f5c1c3b2e45acbb1db4bc89dce85010bf8dfcf59604132a9e0dcf1801c7b1637afc33d89793022b4bdfeef3ffae7d7ad726a071a6821b49b4f4f3b9b43527ed2e6b297b0bb0df484a0fe100a5301bc23598d36ee52f5ada9deecc2bf4fb78a8110a1a4fd76d5cd8ed9aec0f9065107dfff186e65ec8caf61dc0664c655b98f223ec6f841378523104e4a3fa2153eb9abf2c99dbbc8eb53a1c1c716b32bd5cfc9b1cdc2f79ac8345fdb627a1e750789eb28c86f84325bb52d00a8eacc81cdbe8bce1ec14657fc3d416db0177994743276954a61a8490b5a8ffad7b8e81d713db4e40d5b5722087599257f30ad4ad47ec29c760c9e7050bbfeccfa42fb6bbdda008fbff6520ceb6c33ff23c5be59835946c0a1c0e7ff38c07b73dd77bba61037961062750a00fb425bc9d97b6cebd472947f49506ce60cc88e92fde44ec936a74dd8f5fd02eedb0bf3e285b3509245e998b7f218ffbfd1dce9116aadf9f372d0c6dadc57df0df65111d61fa3693458fae24281585bfbb65851dc8946a28383c57da53e8c1083b5582ec891401ccba1442eee3b2725ed081df1a7b19d62b6600f407b84d203bb6ba7ec5fb4ea62710466ec46df238bf9f9086e4c0d1876a55d1caad67d25018d941e17ad99d929720767a5b301bac300886b6c6f2e6e96e58119df5d0cc57b718d818d7f41a8f238c5f10d99774d189ec93209025f52f18b233da5b3f3d006fb037c4f7a60f5e57e18e289260df34373e369560af582da200353e94b0e3f1a732712b710f31a69d108c5457f7871eb6dcc2e639ed68c0186215c439a34eb77f2642e6bb858543896c4cae2e1e6cbd1f9dc1c0c8e1c18001c5f30754398dda524ab7378b5c0a99e1aaa282db2a803ea360036dd41c583ab92ff967fa64e57b5d344d7b07c0023ebcbf5be3d7de541afe9c7bcd0a2c21c66e04e7291a24abfb6ed29e8ae5bc69f1128957436da0fb60451ca500f1e7675c76d2845df48e6d09d8752663c8889ed7703a0ae01d18d35443794116fefd61a6c0aee5d7f6b4b999690d749fe34a06eab7cee34c3d73bf95ff2ffd300d44a1cd5e84ebe5116436378d510f440fd3af4c40e40e6d76efd8e402bbbdbb48ec64a2fb996fc1c0052dd6efa3430857f1b650c59f80a90c0a37f7d5ced17bd976426d37fa0187c5cd8aa77d31d8dd9b0656700e92dce1396373ce526cbf112f626cc177b45468d0fed00f0d5706e13a62ba3cba5de699583c96d0a6f61d7dfb990be5059dd21bea0f9927ce74e1247d4b7fa1fb54bfedccc948ce2f614cd6cc5025f6bf579e4bc883cebccf3dcb458cd0e80abe19478173304e1f27bf08c65184c1c95f7f5485ab24ae599f54543bcb15d794f81c5a55ec4721ccce3619faf244728cef853a7b98629d8a78ebfe1f90f3d3a627c6eeb2dabb1f7bf4760132ea9d38ba18f791da287377cce0caac6352a7ba2baab58237cb86d811c488d14418097da00b17a4fdbbde834cf627ddd13762245b55d3b0393fb9962b384fd80abb8a5ac3f517c547e8e6f2aabe32ee181e4edc914bd0548e16d653cb5979710acbafe89975bc03d117cad730c40703b11141098138fc725f07b1775eb0e58ba741585753146638ad19fdcca5a911c39134c6a7748d681cf662713953fe9831802c28112355bfa9b20fa4ef201a4b99b5e46da90a4964358385a20d003a188f024a6626d4aebc7f2f3264ffabc8231d4c33fc29b438c45662bf33a39a6f0ad4f3bf05ccff3beb1327ac66b5749091e3741d09ff86516f5e84efca074117ea84e31eb8f10c499cb8d8c8865c2d0955c0a186064fb527b115b41df0ee2a59c2e8a3a6c63010f57ec9a4124bba569c8a86b41097387ce911e604aa53dcd04a40e5b1f5a4862b309ed586adea9d44bfdc49305abfdeac4db37395c7f4f2f52b01cbdcfed4188c4d134767c736c879b31e23402199c1f80b7924ceac06a56dde5f124d696088ac3effbdd8e7a915da1c5ec18c8b185b871c574f427d4f05403a5980428eb50146f760b8bff20bd28e4c46402f0d475b33a8ee87c3cc58890fd8df2c30385af380bb16609370d1a62e4884fd122f5661f39bd06835bf8d9f36a70b178b3672b7655863c45b498447f6884dca7b715555a86259101aef12fad077a4de89edaa65adec6ec43c4a31b5cb51e3d0b0f50ac7431c50f1d29a3fe770320bccaa9a22e426806410b1641fbba0da0424b02ba89f5ba69398c9718d4d88e2377922be6c98d69da91ac4fcbd06e3c6dc86344c129e32bbc38a740ff206dca655c3f3c779b4574ea13c16652033769d599630a890730855b6d6171109c476215f29974afbcb5be3b673ae9d227433257ae802ba287da0c3f584cc0fd79682f6072f50321e409084e2a462895d2429a078c011192de6075ad5106eea5bed01c3e1bdb7ea5cf449865362d3cb30a150e8075389ce79be972d6977e3d5ab14e62bb0189f5c07bb0eb7bee68a5236368ffe957f0afc5f246f8ef86c7dd26a2495daabf767736722bb58e0e7f337b1cca3cbdcb480117f0a50302aab927b7a0ff21b529b284e8d92f208cdd6d7fa63ce63175cc5d37a9fdc0367674927a2b11f2682d319b66a74a1bb27bbd799d541e77cbd8f3f9a1b88adc60b1524798e88fc0becf529da77bf9d57de49b2a15f1bb8ad9362be512b7df183a8a014a9deade97d76ff94b3af84b088638ce025afb564c3d35073cc8903c296f5cb7f311267e7ed0e50352add05590456ecf6996cd7a92c1aa14c6274cdf83f4175e59d410a0487181294c244b56c81222ffa0dcc8ab37fe7a495d0546a5cf68674d8e1a58138fb57d88f502b9d0a22fbd0fd2efbe84f24c5aa08e479264ad81c52b313bd15b37244d9be0347c13625401f6a82ecb7744fc3b1ba2a5c448ab3f35e35337656cde1d6bc25290360e1b7ecd357be748def5f36b8dc23482476eac8cf47794348254af47aa0295444ea847fbbd1025b2a644e7e0901286d3382f254daf6abad2324debcaf48335e8d527fa7e9208e0a95fc8cfd9b16f7ec36634a2d936befd483709a399b330e95518f5e146c7ae25eb20650e317086b8a8963f53070016603d5e1dbce69e4a4cb1a8c7b4943d5240a4b22b7513b83e06289461f5235ab66d38df6ac25ac8dbbbd36f66f45be895fcc84e80831b1acc58daaa60311e6a3959b482ad9652fc7099dc7119740a3ec66f3b3b018bfb798b4dc40e11220d0aaa0f6ff9ba40a31efc0ce0479a289b13a0de219bae370d1fa7b1b948e38bdcfedaf708d7b4bc45b7475e597ab97c5e714e7992eaedc1435a23a818ae569a83a9531feda97fc476c2e36afed162f8b8522efb3a3261c7bc6d49dc7a46cbfcb509d2c51bb0af5b7655c204ce642c90fa36ac53cf6fc276d253c172df9cfe72e5e63fa8380bc57efea45058b2845d02c79b35750ad7507b28f73f64abe83c1346e86da49bd3f5da3688fa3af8ce354d4e26bd700585abb5ed7dc92003c20d54b6ae9f782a400b55e83d1aa2af7c85fdbae1c0d4745c8f045f5978654e36e8d85a3b8eb431874d9e349398ef1f4943f6c6bc1446080f493ac218ba0d35e199073bbbcd071b76e500b0736bd6b877d6b3ad4739f76ea767116e943d1ff1f580a1c5bc22d2a23a8fe719070416946403a74a200b11c5cd2124a36f651d85078150cea169e2a92c6de6b10a51e2e82a4718ffb1abd7386a2d2ef3796f06092405a6e9e20dea79463122ab62e66a8ec63184df45927e7632705736bc50fdfffb6ae67e456130288d87e8294857a17cbab7f8453d4341ce3605e559246da8c6df1997a9a4ff0493904419a58319dbff382f520252f197b98d7fa296eeb28b941d83590d9ea329cc38660f404c5e2bac5b4ff987c9e263fa049977019d0a182aa446d01ccf863c796f5bf4d9cb8396a73176a9a48df2f3c387642f303e0c4e100f45aa545431512182f27c2945602c67b20f4b59552d1f063e1485d11c7ef45fa27e8c01b756939d7f2a4addc779602be62611bee58559289c5f0823fd24199c611c2419c9cd1d160a58d6eb30c052abe580e95c7340ebd66d8b8a94f17412b3affa0e0c6c47a70985bf0e489ecdd410b3f71e0394ae259bd0799b2af267922cb2939411f8cd16074a5f2221676ecf5d23d8f951005ffce3fb24ac822295d8f607f4ff0b7344b3d0e7b0ef7b12d14a78c5b8deec00a01261f2d248f87066fb61905b421211fd4844720470ae877ddfaccef3e64999c9fb9637fe687dbb15abdbf28ce988901389c7ba9f28c6048f5925227588d73e915051158fd0cbbc437efdf6f712aca07038d6f7b4c9ef3cdea6488c679a324b64436ffd8b336addc41fc4dc4d454801bf51ff1a319c4f61669ab52613f567aa87dd9bb5d95a97843980edca613ac93db08e2069a5f21d173e1c62796f7405cf6d1028e7ff4c1b54dcd2cffd312ac51a2a29cb13ece4dd0921c60605317d8288ee489e5d99acbd28499ae943036b799ab35ae9f91dfb53ca18ad8ac5ee63a88250ed37d1b9461dc553313ad0fe7848f282e8efb62eb577ab4b87b9e9cdc4b76c2f5083e743d65f8e7ef52a5128a89cb038fbabb0043056da9df15d55b93d25a0762c541e9120713769a1496c318e1b65dbfd177ec4b84cd0f7a91964443945af2f7e71efc7831523ee38d99b6c00714eb4466bd837f693d5ee883d54a278456264217f41c1d1e342ea7446883e4df9d3aa0cba063d8b56c4843d7d1803ae33dd96917731d0d85abf88af1a98e0f6e4f290b30098553d45ed6feb80c793a44052e6645b70f000eb3e501e6584379616291a59915611591fd5508326584665d759fbb2e2868d0f995649cae3c30dc88f87bb04e6c4fe5ff991ea4d32dd2efb54e9fef29273c960c77eafbd78ab7d13769149642ac233f6b424d60b058d3b16df32f5767ed055866fb6d6167157c767d8e07af42c8f9db23dd8d86e5eba7a5bac101574e5baf3415ae2e834c90c83b759394795f855c09cd2d74a27f8134b8779db222101a34bc649ef787ee84d31fd01bbaa4833a3c3a05515b483111189e8ef58b478af7db860becb9f7fb8624c43f747580f1c2e3508552dd7ac9222649b06db4c902bdf12759af87506803fe7e13353f46af87e586a35401ff1d9da8d305a9efdea8d69ad6c8a2e218a82067e1ae6bdc4f3e2ee9b8e8e3712c4e278751fda2b80bcaadbc06b390c483d46e4c5f8a3a99e3ad1e46534967c21924cb6462a43fb0093164153a73c32bd73663e4edfea8f4a6cbf02d3657369a7dcba7b370e28c506d649a93838a9a9272180b37e05efa9be9cb417e1a33b2d9e01372ea5e007859e7e3a8bd35812f0a1d73c8fa5b6e3bda48443ecea4a267901e9fe8fb6e689d89613dc93fa31be9b367cedfd9ee9f5cbd3a0db3cd7b0df1b2e48cdc60f4f77737ab3d180511811e3b32e5e1f0a21dc3fe010e62564c15599e024ebb50944bff554e41271f30ce64f77752df427f6ca1e761b07a4a3c9d1a0269e19fb39d5222abb36c3b3cd09a44f752e7db5a656dde209feeaeed5bc64ed78ad62a2e94506f8c75ba8c8b70e3ca71ea3de9e2db6b8ac6110e729b1d2cf8f59dc94e986464e5091170a3b815ce13784c26ded259795c7dd2e4c414f76e3b45a9f2f35ab8ccd86136baa1998ed8dd58e3c774f85544db835b29dc6ab9ae58a39a1f14dd38adb7ef148e6944060dae42d6a257b2c0b85619aea116bc479fdb6fe6716375a2ff0c2c8bee72299e4eac334b935f5d392d625b00bdc121e00ae8df3ffc317b0c0f90962522593e475ae70d6ea62b98efff5b03e0f490133f69fc018b13d58c17c094d99721ed90efbd28a36030d11a11e74210e6c93bf2e4a23e8605bb1a020a3661c2924a7721338cf78852341c7108ad552e21c41f5a845551990872e85a8cc27318b800e7361591089ca2fe3eb71f4d3b05a5d96e2bc1c53eda75ff542d937bdafaee039ab9798113bbbc5da7bc4fc86a292f85aa9da0aca7d3928172d0cbedbb3b700ac056ba93f8e47492a5c08f9e0437a70b5d852e809662978126f72724c549f2c189e2db6c9536174991c19019b4893b3593b83ee094bbe261a1d001d9a5cd4ef4928cc42a8596d5fdcb742efdf2db536ae42c333d9a3e79c38c89702c21280736cdcb75f411859f039b06b81e8e9b88e80ccea9e0a71ec70439a7695e302cb017261b7cdecced0b2c4fb0ec954a24784e4088431cf6d87d18c041044dfe59415dc3563d2f9524a56109fa90c6a695ab549c73935060b5c542881f90eb539dae9d551467b1dbda9d0a58ce01648b20ce7662f912a1b2e981385806530cb7669172759f123abd77782813c821ab9c1d4b7a2fc8d05b6131f4cc06238f9ac21dbd92b9484d75462a22185cff7dc50b25c202bda47d20bdbb57eec54a9f2fc1c2cf81c64b0c98781a83c709debad580b8b91e372a08d9c1e4bb4c80f6d3ce544935a3717e68fcf87148e1fc52606833e34602d80af227c2e5d29b7b7deac514ec05c40c6667dd0042c435ecc0c806b78efebc60277526ae83193683d2d1eb2519435b49e01849196b2b0ee6f8150b690a14d111b186b5e957bba07be1cb7d2eac6da1274ff4854e9f61ea35072612dde3084faf3e3c6f3bc9b3936fe51230de6e0a52186f2dbc585a575711eab87326583db9771e49f176e48353e49906cab224b4e6cbc644bcd073684f84e5bd439af9d5fbe0365e90c8e467c902ee516a54c79b30fab7c3d0b5a8b953c19f649977eee3dfb4bacf7433c87f2ea26e67213d632de403e7316e177964d7906150dc49014953db8716ef079ac92329f6c51974e801e692ae5e05727602219246d63a6ce9a04a18b80301c3dc5b434fce624f3ac2822424a8de8bc1d660de298cb851533220a95b2268acc5c05059fdeefb43dd5cea7878cf54361c9584d37fb2529ee8ce46d8ef1ddd231b2dc633026281e14dbc3bbccf7b999e6cb28908f3c87c1ac823ca7a8285a5127f98e45f68b095cfe7623090d62841ca95fcaf88f03e76b99c6afabc78557eed801971901bf38ed8b1ccd5e49c557416dec46ebdceb6b451cbfc49a2422a1d87c20a22c267e67a2d72f7e14221149187870b849991da1c7dc0f513e5155a9dee0e04f4cf7fd75a97817d3d087f224e8b5ccbfc06965cf5f4ea8e337817f7643e63937e06b06288e946d73bb068f3c7c53ec552da2197155d8e299410db9ae22ff7b7ab596392186956cd0fa6c0091d52ade031c2c105ffd9fea40379194ef13bac8f6228042f2b9984f58d80388d31a8808d66ff260dd67bd2e5d15d77eefb911e7ce459063fdff006f07d5a3f763679639e94701bb539733ac884a84afabfd4b832149c1ccfc8fc2555453c5e7e939742c9d50c20715acf6d2ceb8239d8d8538d0c98676103c3218dcf3164282fd81d6dfd7ccba36bdb5338043d21b52f483c0b475473c3ab81327892dc50111d368770e5f679ef45d53bf0e335139ce18f5487dd90457a9c36fe4f44cb88f1e2ec98fd5c7ea7cba555e8f84de4bf72e208b933d661a2331d8a37bf4fa07bd2eb400f4f9c51c8098ee0389cff925aaa0bcbc1eba6194c29c44dd44ea1e59e4522090f338f24614fd9ff4661c9b79ac8057230216bfb6a2c0a64943e50d0c8e4e10de990976720431e8038f3fc2c04e01aa59ec43442ed527821fc55589f7834ff4f19503a2d203607c9e7e3fabfb31e722c60ab0607b0bad5c9dfa160a2ea1ebb0080c7b0476b3dd656b653007cdcfc3adac25450f62082a1bbb4242c42986670478b4c6918bca1b0b2053c2d17aaaf77d1152982a1dddda79da617d48eaaa58332f68ee460f9502d8423c0212cbfd0ad87ca81e66f9db0d757f34e3c9955d1d02572f6f40f2650f3ebe7c31f508bed295711b8ba92d13e9be051f63fdc59adff7950c517472ebd0ba66cecd17c15112abe3d552203abb2967fb75f5509c6a070eb3e1281e1ef15b7c0d26ff7d712dbdae9deda4a26141414ddab72ef83597753ce6e945682332167a742e2234501cf9277206e7e3583c7f53cea07988bebdc43d5721599b23f47c55884875f304965b233ea1ca55d6f8522e7c1945d46186e7c8ff11efb1479144c7b0ba7893aca2ab4642cdc7026c717b0eeeb6cabf2059562cee3fe16f52a9d7e1ec4802f28391048b20c9254575ba0f6fdfab6e4859771310cb0e7881146249e0c08df31ae4537c29bff58875bd94037e2d3e02802ba8ab99190dfd1b880aceaca9cb235d6c28ef5adc4aeb3916c3ebeb4f72cfef9589fed5919ffa62db929f193e00a7a5654f89c60d8fb7248856297a6aac93726945c9ebe357f18a260657b8c66f226c0086d872068f12c5aedbbe3fb71e2d943cc63b1bdbd84b7312d4f62b1b642885b5a2acd6856de7789f14f469a920a394a979a6288f3f5299b78103ba68631522497966ca35fdc995c999aa84281dbb166b44389686f3f1f386b10e283dc587813202dacfbaeb5c58f2ba8970c6c7a82ceb45f7b8f902c63e560f7b471e47e38415bcc89a697fe5191c577adbbc330d11ebad8c19a9d8f2c171695dfffc5e868ea56db5b5ddc8612bccaf561d99b57d6d8c1c060333845b21c03e8a6575920f7666c542c4e500cb698e3ef7473cc3dfd44366d044e944378475e347e236643c0b4639f7f9d6310e87eefde6f51c38f67c264b06356d0094420d593e7670e5a69c332817de2ac75ddc041b8a8c4e7ea102834e1a965f2aa194a97fcfa4cdb6c2bb0427d95c9b5bd956d89ae8232b9710b0e42bb78057692569c4b41381d892777299c3f3f8be1f8f773e3fd164c8e483c29e496ccad7e5cf2ce54efa6b30e183b67a9b359ff2fa3669ad15ce192c13c61c8afe8c0a3310540a810f69d7471eed6f2d0f5c6fbe17f60b1d9c2a9c8703763bc619f10b6d391bae7cfe23b5f69b70aa7b7c8a2360c861998bd9f731037932b8a761139fab5bdba626262accdc74fae1d87cfc509d426cb6f8ef61bbb15f65f6c19d9e61b043b0fb95669f4f9db47999d53828d87cdfccde753cabc2f088dad245f9f356ff4eb860e8067fcd189aea668c311e9468452df9666b7ee5d06c41664a7008dfd9c63f0d564cadbe443869bf8efa9e0c6fef51cf9c30865fd1f3622a89843cfced8b3780877472b9969d7e7d2ebb019d5546c68421e08896852d1d73afadd6d1a6914e088ec69731f6790464be20e0edcaecb1fefff80544014bbbc82ef446e8ff201cbccc014b35f36f032bb7e543345d1a52a667f9fd2430b16c863316a02e64018c5aacaca31bbb4f9713ec00345001ae81c45aa477ab6a2eea0c8d570f05169230570b7026fa16046f7de96349187723d3337f3f227ca288a0db1bf2a0ae8847de1c5c4ff2d8003c4da336175c2b5be7cf8bc84d35adea7a34c073748f51f26137697dcae9ece5d5082b4aebf4fde6cdc57cbffee910a3c5bbf6fa45da2cb8943240f848db2c7cef0f1f9177b515b55bed9ab4c54a550746a30866f7336bb4f87ae306ff643f5e770a637dbfdb4aea307938d82d6b94ecd96ebbaf3d25c4d9cf9b33232efc4798e660b7675f056b5c7cd34e5ac53a7729ce7ee4d2c7284b38e3df6cdc26c208977a8f12823db73f7a3db12b795cf1f13f5ba7528a1dbf1b730338c67be98e2efee3264746900db67aa5ea9cc7c527162a033912f7caa797d555de6476d80f2c0e7df252dda229c5bfe7a284c437e3da9de16089f98f775fdf8b439ad8d3ddac26a33aad4344d5844f5d321713842362d9f5fdae43c75fb52b97c19876fbaf8d7158dfc3be26751ac5a73b8a5892f36eb800ec0b83852a439f92e14d00d9fc1360a38e74bd87a9159471d39ee0c1f472feeeaa343ce921ee0fec278294a7a0c84336f1f71743cb78ccebad28f30c726a2cb128d7265094d987a6a24c1acc04b51e801efec1cc651c33458c6467bbfec183a07578a34ee9735ba37f1ebcf9bc3ae14d0ea6f8565afc6c3dee11dc5dd71fafe1f606f29c41cfa0702e8601edea21972f41be7a255a80e4b5893bff382d64d563d85cdaf11d8708bf8b046dba159ab48143e5998e693ec2c2e7bba59da566043bf1cd533bef7be26a3ee050ca09b1827ed32a47f581be2645e656a91df4d7d2ebf41afb0be549a708236e9949c4233eb166a8049f191eec723fdf813c91ff7bc2596238d178fc273b00a62f050310831f2f3462b183225406f7fe0162ee21c3e0965a19b7c0124b0a6bcecc69ee160d2fbe187ffb1b49357af1e4247309a3d4a1f141cbf98c9a8eb8d49a8b8856251e39fdb2c13c8c5b5dbb197aada21476fd96a333a1725f6aba3a2118a80d25172a654789f38403ff304c36670f1bf243947214c0325916f8cd80b458c5d249b89f7f8459b9768cd7e1cd9954b6d58ef665c2e534aacd978a95d683b83cf5cd60b379bc2a27a1a2b831aaefa45a8743231c7406fc0df469748c567cdb9a2d6d8c65ca731421506cf04eac56f426e587318fccd86ce19c72ebb99bc9a62a6156db76f994099e1f18ab126204e86fe452572ca8d59ffafc08b70a5aeffe67f72951be2dd7a4cdbb2532a1e5bb453afb71caa671cac4d2667c0e06f3589aaaefb21cdfc21b2ffc35587e68fbf9d1603fccd8ecc303858ed7addcbbd4d484f0d7144b6d9631b948faf81dcda15a27927417dba55e8369a19dfa7bd883c935ca02458d026cc28c658dc0850f4c2dddef368f3a43943116105b2663676dc9b97977c9e8bcdaa090d90fc24cc15488d2b611ba3da07a84890e51f0009ed1b81854f5252e05efd3536b4a46b8b69d107452aeebc462ad566e23904c5175f386a7769b72cd3b89006f4a23fe473900f25a1fba182a592e26fca206dff24923b190864368ae793d05b7c586b1d079659ac6e9baff46a0390de65c0d82e97c8655cd39620c6b7be86c74b87258c028e7252bb36531bb7ecb91d343edc2732e404a84d60f8cf66f1ea1677494f15114fbf3914aa39268cf14ef61cd261aa2ee33235c48f4ed99a0d67ef0f765b459b30a5089286b8f3cc0b6c43f88ab541c2cbcba81638bbc379d29e44624fe2719cf7e66bbc62b13a80c3f7952d37d0b1e47b99935b18a48f413e1513f2719911161ba80021a9b2ac9426967995361eefc0bdf2cf6b12b9307367fc96e238d6514cbf067e16324c1d0d3e0520275406ca4b2e7f35b52f4797d2fd77b6d8369daa6e0f8c20001394cb78d7ea1526b117161bab3fe25f07a9ce35f77b7e0e4bcb3fb0b3483aa9009fc473d221d1ed142e5523935f2b905c6b41ea37c4dd67ca952c98a0c0be8d48532758bd1327b7918f8f6d67d9221c1efeda3ad29bf79af24b35d5a477929234ff8330cdc653e3e08716d6a761ed18067816207c4195f4272f3dab3864c6d5a0bb8e6c1c2862cd58f0b850c637561eba33845352130c7121f6e139290ada8cbc481b6d891ff9587968657cd52665520a2f4bb22da476498952998301f357ddaa1c71b4519b0496a914af6323e94c9998db8f96a1043c5a88c45b32a5ae8891393b64274e140abefd136914dd03688a704f6f6c862c104a8051a6d30b313d015344d07702ca66ef3911ab0f8fa858a35c6806e1ee2989a5f5635c89e821aba100bde87eccfdb6854af947711d16e7d379ca82ac42d749c0ac119844440d87240788eab573a88de35618756313dac12e6bba3018f16b9e3401ced78fefa850bf7ea249940354d8205e34229cde5bc059e5a2e261a91185eee6b3350117ee0b884d5595a81b83be6ba1501594ebfda3fd2536b7e3f49a3676aa502d150476a70bc8f0520aae5470489bb46cdfc4a69294c747acbf21234a2861bef3e4d0bdf0f982ba4fd5212b3413fcb2a0c4dbc15c81f8ba161602654efbaf9e436fcf5789bc13b4774271fe080b2e43bb4d97bac0668fce47a7b93a8461b353061b3dbbca7f61d3bc0f5ebe9886674608a09b12aa8455a9dfd76179b2a6b3cc05705b5ee887c490b6796d149bffab8129f0880099898d301143648cc4bd85e1652805dd60acf24958f54be2a5915592cffa703cd383bf5ccf4beb59162aeb61cec4ae22f65e9f23d11fd6db33f178437c9cb0740bdb55043e2ffc37cd203f1ace333abfb6b6c54400ae237a3813534cbd331ef32f4289c22b1b4bae57093a874536fe29b835e285a7305b59153edef791979567f0b89993791ae129ba5ca2aa7fc6a8106453c7f6868fbf1512beb1c027fb20f4f3ebceae586a9358b1b210e52f2f025c567ba21f4ce3312d91126abc5bb00a859a92445dd3bd7d8caf4ccc84724ea62f919d1de6c0db04d908681597d0ba4ac12c378da5eb80a194fafc24bd5d07aa2a98bec273307054fc9160d708dd53202b315549be0cb129fdb31cdb7351926289817f75e82336464a36e39b6661811e34018aceb402933bba2c2f763b65f7dfda72f53d28cc914bc71443e418416d9297cc589e47178a61d682fa274958482cea42e2cc7c4014993534fc27c2b5011269f58dcd6f3384667eab9419c198e21f2432eb23af66fa4e99a77d411ff70e9053ab3869bb25f30bff79130252a63b6251f05e9ec2398ac0b5ee9520c29800a976b39f2458f5df940f7ea44dc003c7e7fe37c02d77604ad6ad9bac6268503e7c4bfbec8a2c2258041a1cc034b6961078ba06e8a3f10c723f02733918f2acd2098d2a0d742bd2e1a356b867d4e6bdb475c35d71d76bcefd81ffec733ec96ffad68057fec173417bec398c01c9a15aa38145c9bf15d239b369048ca579806b6967d1a6208b01ec7c26b28dc39d0e00023e6f2d2fd98ce2547e1d26c6e880f6fa0ced3939664bda780f601578f32240cff8e742b3645bfbcc85ba202355f302dcbac1a0ee2417fdd16e4f8aa38dfe986573be30de23e0190cc9349a395e7ced594fa0abf759b05d352b202364c435bbfb58603d46d63446ea1a8cf231758348458088b38b0352d9ad812c50bbc90fa944826582c679961a7d6f9c68289ad1320aeddaf0cc5d0b772c06887b376b150b306020626cc0edf0321ac3a9dfe6924703f72e1d87903c64cb6cdabfa12a704f8c0dceb5ce5a08f8475754b3c9d71db8122922df7f2394eeb345f4d5afb10563d4be7cdc3054f60bb407c8733d22ad8fa7a7d04c5b30cec2e2e45a70aaaa48e30cf9559977c2785081f5d4c7e3b789c63a8bb810f993b34087f0a3b5ec1bbab27a3d053752fedeb9cef59928ffc82bfe1b93d1b7f8fd00b3622d27d1c2f6422073da37e3eb6d588944ab0c2349d697577cc709fd3a81076914f57877f34ba42cea00efccd5ba9223d5a127ca9c6642f3c25da9d1c5d937a820bb5a48338fc3cf94d5e248e7da80ce6b1d981410e018daeeaa3b33143889dc65991fa520cb59406ba088729ead16ffff78ff0362dd72add6be60e4685727a3157a48e273beabd526f259dd07a72440d0945c5ec372cbdfb6a9b32f1ce59c6bcc4f296794c7de92116ff033e8e9796df12f2b0a5f563caebc02c9618eed3809e4346a0939e1cfabcee865820dc0a6e3afe957c0abd6c4d5b2a1b6b92784bda4fe8d9e72f6345f3499bb1c633cc4cb59f51eeff99d08c57f5c3deb2d66a9821ef18c4e072ec23df0d2cc440863ca15f099e358593203fff223637c8ec1ec1374055ffe205b18453f5bd92853cf9b26e1854f21b1c4e2f301f46ad528bd59bed147787b87126d50a2efdd66801c47464ea993d694af4fc9c565b4490aa8d211f5d94471ae4a32cb6c3e8ed7c3c2cfbd169233c5d9571d52413b1ddcea3c967c67b9b5a4ac8c0c78fc4614b8d16669db6b505ebca49823fc0a80c34276c6cae89465d689f65063356cb53c758d98c7af99321661a4cff23f3586ec74330e9b6e4d01961679de151721e4e39c1b4a31265698aa9e4b03493524cfd7f69b25b211d785d877bdfa84d9ec9f238a72a2916c91e951010e68bc8f824f38da495ee9120e94b646f4e5d5cba091a990ffdad456e53a19017102d5ae5f818e7c304ab6ece295b2a267c912ba1438b2697965ec0a798d29aa8951ed98e69426ec7e92cdfd49ec0992568d40df43248a9d8e9408ba4eaa0db3175b0bfb24cb5e24b652fcf8d4ad0d9f64c65ef4b4143e09ba62bf345d4556d18762038fb05b159630ae051b9e7dc4f60e6a44aeee5f7a8aa83ceff90953180d080c835a534820701d280d3fc793205dec011a2c0f8b0018f3400c6cde818b29e5b8b04a605760a0b2ae3699bfbaaf17621bcc3da57368c8bab101aff33958f2a21aedf11b80c7f971a39ef3e1cc1d00aa9b40815998c4e1437724291f000b9ac9d2ae0c4eada26e9d55acf3da1cbcd103e1e4514420451027ed5d6609ccb0635dd083fe0fbf208f029f345fea46561431f27ca7b42a8c86a202ac3efe9417c35954cbd8d3b94c5427404873a3efab3a41c569abd1124a1d587edcf3b222e6d1478092bff18e41b14401f799c10531a197d5b9842b321a980bfc6527c3e818caffeb7156428a9e709e9e7bd1f79dee0511ec663f9638df65ca8a3396b17e7fde6d9bdca35b6d6bac9fb447540ff2baa9ff028b0538d1407d65bc0ab0e3e47680eebe5cd9b93b86e151208ac22bc803a1b141c74f0b4c56c06e3d2326825b53c39ba69734da69deea42dded515b998e37fda3aa4f7b805e7e6638db15037729a70f4109dbce2cc4e99c4cb3001f66497bbca9ce6ea086f1172132856abe59503e3ad50741bd4a2b45599d1b354f06327d7551b01e1e46e1a6af258797669af348d28b694b039ba77869082e65209c608f5fbb3e67ed5783a0a345d4385a758284e51202cba8b80f71cc9efb0c377bf9932431421067a08b6cb84e66214b7752331db4efb3cbcf83560c0bf2b326b6f8005f3c805c48f55c7899850cc69f26319ff3247b9fc855a050ae4eb99c87d02b774d948869078f40ff0d5d91dc2d3a0cd9fbf1fc32b5874620853075a37519537ee12ec3b529ce2a997546be7e3de7583bc63af9e29c0065ef0bec446c6eb529b915595492994f25d9bfd4a67c2aba39ae6b77bd6430331c63dfa79c30ee34185d009bb33cece16854ce1573fc08c61174693a6dafbb0eeea6777f46c0adade6cd5acf5597f0c5965d6183dbe3d1f2fda1ed6a391f7412be247548f365ad4b51394a71f38455d2de5c4ba1f78b38d2284dbf5f35604bd17e7579a433fda58828437ba564d1dcc6785990af1d75ef0511beea49f05e9658234604af3d445f3e67300e8f50adeaca33817f8581ca765376f33990e108b412f91fed7ce37bf7ac5c70e02e3c44d1ea7f4a2160cee011b998e3f898c286840c9c59f0a5b605aa18dbd0c9971ef04d024721e0da237a48e65a1a1da00c390fa6d67340ef6d50de7fb239467fdf4ea3c51c84a711aae2993dd658d84fd71ebf7a6964bf990589b5c2582c061fca8fe14a79fc071e74a10a57513856739055327e86511d17bbd93cc2ee254648a9edb3d508cef50b5d06c661f88baabf2502b927f235c02d9e721def2ca277604baee77923b359623bce6090a389936c173d221da57ba10fe760e275963e3c7393018bef3d7e9f5c2f8f0696eda0d27b6dc8d833cf603b71726e66e25f94957306f0890172ed6ca633af31b42e529f6c86783a6173b5eea475c9fc243fb05f573e8cce6ba13205b862ccb5ed71593f7bbfc879c0f62f98ddd48bbd95b12429402de4e1ef93a253f0dd3cca7d39e72f74394f09d87ae777ea0bc7d67022f0fe4b9b6e1d9f3af968e58c614466bf2578f36252247f81e13e16cdc8a81a60ae40fe7a7de34b339e85a50fb0d4625440023adf1672e4f14fa790d5f16c9052ed1e3ecf30b896ee699a56d1386b6861bbc4f41334b70b9214b43f346588ef86cc82748e30938a16efe60c725e5b58a4b9037659d96d098c21aa5a473e8bf9f978ca463af06778d4023447954b7ff49948e6857c74c2c5607e55b45c59e61f14e92e281313ecfbaeca9155bfdfa1ccbbdd09833211c1e7c7653897fdc96666acf5fee755ec733e3e56286eb8b2772ab6af20461d435bb85bbf8255939cbca9e0116c5f641b4f8d7840483445fe1b4493a0f8dc82f822c9ba5e883c0f3c3c985cc4fdf6c4140c32ea4f6205ec9844c121c6f1dee8663499235b80acf8088b8c94b5fd2a8f20ba7f06e104147cabde6765f289b6f06fe1fd87d5201b0632443e7c405dfc50677f498c31ba189633777adb4c8071c0f792ead08e8ec795f417521fab1ae089a0f6ed9a6e6856ccdbd4487a8110c20ac88e998c120f7ebb3263de51e51e7197cce87aac97a8d5bdd3f0a3418c0a4b1c30784e841e52839cf378dcbfa8ef98409397cdfb6f913774691a44d098742ac2c3f9e14b35504e65bdbd0a10fab64cbb75fe7471f02220128c67629611a879dfce31f459f37b09adec9d1f4f34d726dbd6b6fb28485ef45ccd170ef24619d66a35aa3536c8667740c65ae33effd168b26e649c373a478fdbaa0c7875fdbe4cfed6ccb590f5949971f6f1ad7edc7945484a8675d9b39b7679bf7568a053fe4e245cc248d6e14c0e39602770b85aef4f45d6850ceeab63474a39c5d392835610d27b948b96fe4c67619084814ac09afa860fee2254f33f39f4714a8a3e48475f4b06771755babe312982b1c1ec8282fb0426923f9486be6e223f8d3268eb6311b43f815dfa2d3cd48497d81e1273eafd51336b5d0d665a8826aa3a00e7451498f1d9637037f997de3aed05c09674134136f11f20cb7e1d0b2217f7da95393cd22d597e5aed9df0a8274269cbaef04211da054036d360bdc4fc3bcfe6dd7b06c42b49eeeb02c3036d287aae11f7c34a3a90a6e9806ab48a296209d9a6a35d3243a24733f610a30be70b96357e923cf61c35a9fbdd8e14373a7908d5943f30369063e3dacfd102ecd4cc466e90889444f6f57f9edd7dde3c0fc30ca9b4a1e7fce15e05c03261c6e1a087fbb757d51a0c9575188b577ee0b577acbc721e3312f48311158f7c101b4486467decabedbf497f33418a9badb76ed379704335b9395dee506ff41eb3279a3aac6c25982917639b8fccd03d7824bfcbcc3f3af856d826f91c6f3c7b04bf360ec0044d06b76f958b0fe27150c1f305be9ce41d0ae11a85f23a0afc7d0a37d34aa008817e94c97b73e755975d96a5fad796aa9e331dd3b1c4b3590a17b4cc5778d01b08d807dc12c43679dadfee70ea5e192d5168ce71a3d40d5cfd90c9f2a5d5b89f8df2fb1969ee265a45d8252485a5536b64b7406c0982fcad4119d42834c58b9d442a6714de3627cc1818751ab21afd87e8e3dbf34f1c35f4e0b4d87edcb0922e8027b5704acdd1948e81e40ef15250f66eb345a9a579e2319cb0b99d6403f4b048d4bef47596365490ea6a7914133688a042af71f1b551586ffc11f3c8235097303eadbe032e0bd5c5b362b3a9115fcc48b47b564a1ed33a06a2ed6ee15a05152857ab5330478b3572ee56f319e46deb1639e091eb585f0ab0fd9fb22018f481d456ba4476aa42c29a313e9aca409015b1a28efc738097ed7d12662f427487cb708034b4de5542440fd0366787b682528587b73712f61253c44fd2df7d4a1e3b40dcc1f6af75b55d9b75f8f85d68f7cc5c40a417ca3156a97d50359e5f95df0fc049a1177974bd06d2a20dac7ceb09ecfd4e003c0ee5955d36d6a5fda4532573a00404a8dbdcdb1c83aed750be7b65903294f93256f6ada9c761de5fcec6d4e05cba9b5d5f54d37bca870fb1687857885d9f4f5cfdef4589bd12dcd57d5fdfa8b0673cb3b667a8ffe6c56e678169ea218b1d29331cf15d98506765364d657a4c8591190e8deb205183862a368ba0da1bdbf94ed016822c8cf16f5e9fd4ddcb00d061c06c7efd572aaf04c947747b72f114e43b756eefee63d62c42e7646df588eaa60b82f2b034f0975eaafd67e5f71fc6336124672f8140581acff138e7e0ff2cfb8c5e9f22d20eb1f8f18f85b25ba07e2d999ee58f7ce05f899ac5635524344ecc725baf8d83d6cb60e8849e6c893eedff5ff2e7f0055fec352e6fb041627201c2805003551e9e76400a4b9beeca39ae72c3f8636447ea8591a0011a32b92fc6ae4223a52b1b7081beec73b369d01df7623eaa585a1e49a1c5c609c6537345eb7398c1db986ab69f0507204dc6718c6beb5161944433b492cea59c9650e6194f3f6827eb3ce9eafd5045205ac7f80efd3941fe33c0acc2ce2c8b3fb339b61ca45fc0ddb574d14e44430314c8aa1cf8d7232340d5e34fe3caffdab14dca0ecfbe4a91397a6bfa0b478f39a3606d563b352e8b5e586c6c8069c67889c208bdf48e9b32489bd0025b6071f24f6132011d9a001a5b204a1475f03865e019528e7ee0478bc489f5da546003130353ef25580d4e4922556b251051906022b8a675c694d5792465ce505fc8e9cc1ac8dd6ff0947ba2e2e6bd9a1a14d392856ee1f17e84e886dd66ecac10daf04c7e6edf2693613c49d681fe7ef3f83527a5b6dfb591dc3f87a12478b9d8b4b2339ac6bed80b264e5824778e3c7278486c96c7db55f9d060b8bc171cb6b28cbaaf76b7c5ad404ba6c0d3124a4f0387378b76b8d1f3dff2ed97f2d104517e65882069b23dc7f8f34dec23b792b3c32c96d679c92d9b781122c6bbbfa972e3c533b461a54216c93664becf0cb4735d324ffe1d923c51e8f393deed991754aedbe8d2897996cc6839b79f2216c8459eb79ab8f4ee75e06304cc7e308c2087cf6fef7a08a74f4d6660de3b43fe5224f38a4e207b343a75e2b1a30557b695c5a1f032580609d304956bbe40f1510aa0b617a29dc3e38ccbb1c0d3735066536f39d2bfae699da109025e68ce66fc891e2dc3e880f821b05ee5e2f4c76176d4387d6426b243a1aad8fb67f5096f4b58d1813adc157a880b1f3d0dc61b1e443e6e793ccd5b8928f2a99d841b242a4e8f0d5fc3ce07045452908aa406fd57cce54122d5896f8676e9c63d46a29cc24610662f9cfb11092bb4698e88bb6fa3f20c41240669f9167f1d611593570bb9465b185b206f3b919c43a8d9c28281bdc3142472e72539ac617f5f0e4f559ceb53c05fec96bb6582be0638df2ed9480dac0f97958c4b09d17160de42cded3415767cede7e82eb047558085008e425924d244dbc8f14716336fb318e7cd5f3d47dde8721bda0e9865b378658501902760171480aadc7ff8cfd90c6ac0320a7c915cecc0e79dcc3c46febbf1c1a1dabf67ffad10f03d98853fa3c4711e2e6c312f8bbc750df3fc8d75ed5d22a30fbc51148ffd8d228f8073784ea892aed997fb9a4739e0ab2e45d26b9524362257e94fa7a7b831a708a7f1f9581924b3f7ac9d65a2e9ef01c0ff805522a74dc89bde8a2bd2d17fa573c0303b964c2c78ae2305bb9c0aff950f5766e728a7735d127cd1bc6a28ebc1cf5e5471bb52134f9514279541ce2d38194f623c820536bc0de964a152d3248c1363a87a414d9af40bc68b5ba293801d3302c0b135db0d31351e2785cd2cb71279b11f40a73f33ab8a4b217e37ea291a2fec6f1368de7633d4b757beac298422b9c0df7d5141c88f41aa951780fd4a688579211f1b644d3b7c567c0c82771c2bf784d1b73f931cf3e807633c93fe6facf1d21c0a37be947744e0878afcd79490385d847d5b261b52b71fa2e46a837022e68e713374a3efcea7de4b196b5f320a0a5e078b7d45e0ba91f01f6312518988b0608f7da77b465961f578ad51c574a27c43867d9474062355f55505bf90d615d18b124509649cb6f97b68b664625c4e42afb0369c1ea93c278c6c4f7f3c5ab579a6a936a9eca1786250d99e5c9a8cffd8075a65bed1b67493c953b71b61d34fa2d68b64e38ee408b232207592eb4f13cd2f937099f6d546ac12d67bc4e6183e663fb268fb88b41815f3f6ff4c05ac1872b647414d6b558c76af9e667f877e662d07c894ba409ff33d1992900fc3b6dfb7e1008f9811679fd80017286db755976a120e8b38db0b1e225fc584080b234334a0279f82b3b554e2c98ed68b010904323b2be02167c8a7fefa9065ceb1e506c82dc883428d2238b58adbe1e2facd73efbb3a2291c09d6358a3dc61b6168f142e1566572a469b92436691b4a89287c16ae091f86630ca1135420725480853259467c6e8a824e20442885afca51191347e2318d2c56b513ad8f998098a90632216f7e1f6a35c0d3a917d0eb9aae9f3c0e5a9a1809e109f5032253b96ba4c32c385c5767115ce35cc488f396d89234ff8cc19d71313029b6ed55064085b68f2ccc1e169bf7be8bd55cf3c457927a62a668da0ea25532b4534bfdfc2f20e30af01e87594f5093d09fa6a6549b1f557c09bbec2528c83479c6bf7ee99685c27cb21ccd262f0e870846b711526efc87a2a8b36b254adb554b17a53bff029c7c85b8d93a0c2b8536adc84d86a6c91417c166e559bdf9241711cc12f884f51b8e81a0a263401c9654feff36712052bbd4130cbc7af08501e590be4a8febb06e288b5ef7b260e8a52f1badca9313f34a066cf75ab54eed9a4dd8feecfae525fdfd34d93ccee75f6c88ef409b67571dc032c42261a0bbae1d9441109926e048f758580d3c1bf74bbd5ef670770914af1c5c528c1022f8aa59260c814107ba8cbc75d1756a8a68cff8be416ca1da1d64ec0b78e18694fa130aa5d22de4e4d33e5ab8798726c68d16cfcf449c7e02e39b8c6f64abcdf1e25237453d2d664ab0b6939711cffaad7e673761438cd08bb204edf51de8a93c7ad4b6997fd46c77ebb625f6da8a5d976d02d8ead0cd6b75eb224deb51736727d5a64c4248796085ad6cf7ee96d9a4468a054b43afff0ea1d62528159b2bca6935133f776cff799fa2c0d778affe7257a017cfc290a0aa4e149679bfb466625e969afa44d957e32ee38a8dd5ee97a34ca05a639fb95fb6597ac444780cace9db6a400454ba5cbec37e15e1cf58ca5527b95a89d5d1b76380a7c1f524c934e3f0a9fcd35d48fcc6015d54d1b4c20c7e3abff338954ff76c775b6a3a440eaa4048d34052330d1b742530a6d7b7d30d9557c90d7f7b3516804454d2d4f49553af4f87c8a6d4f3b3a4d5cb74bac259be541686a53f8668306ef3bdb662484cef50cdde23c89cf2dbcbcfe55fb2e8db88c88216cbca81882943c205569ac555785848e556d61a3566ab215b90f60bc28d0b0406ee55816ac5b89ec34fa02bd6c0108319875d00d7feedada6a1bba05760f17ccd2452f27de43dfbf68f57d1ab8a7109b25408448b51d24cd091226e5255903447e7ce8b18f340c59af5da4a199e6153e4755a774a91875cb1a5b297f4282a44ebf9123112ce1e4cc39304533a9485a88d1ace1922c615df9f7ec809c0a214d09729882057fd195039e091b5518fc39df9348f0526c158f420464ac2c1c0fb45aa0af36187a1e6ee8defbb403c99a0c24b5bd6d3d492b2631eff87ef491ca293931a20c19d9ca993c0ce54760b6f9618ff450924231596c40bf34df7f28ee4e0aeff0e37b3daeae138a594f5d3bbb2543b9ed67b1276673c3abcdb67c7de2e27a97443b201dc393f9858e0009098eab1b7a2da34273ed731a8c1362dbe42d98745a2747d0d08595b40e0751c92ba32e8a680a7d26288dca12acecfb3710a619f9ac047d8e2015129c9428a542a61099de1366e2792f7f25cf5236b13906d0f12d5485b43c8faeba9fb6e921d108f3daeaeac012f62b291805f31f94911a9a4112059afc7e8fa02e5f3a653b24fc6e79e59482f4d41f6a795e68028942bab06d48380b9ab34d125dbb78b17dbc6af7f2460ce766cc21e3f807916fd026529e53f4ad51420cdd512d8bbbe69e813794feab4862114b198ca08daa7c173030bf6a363bf1589510858a9645e0f18b970c34926d4c9a2da26a2ebf6efe653ece8af1527e3c4e818191165f20e4998bc6baac967453be5b9a868238197fd2b2b2943570022f68e5b438c89d0e6c31a8feaa9775da8d1a72e7c169fe23fce22f8d7ad8af8b73c8fca78cc535561eb315b64e26ed92397085742b9e908b06f4ba9f07907e6243371b4461b402323d592e6d229f08e8b3bbbcd487cb64733336a1c3fc00804d55531c229c55077df92cf2c7e2f7af621a5c08195f3d6765ba68f2f404e478f4096f06304646acb48a8a2e121f49f724ffc365a3e8f1ed7c0c5483d67a9f1b4623761932bef91790075489d1feea29e3b5a5da3032c4ebf660bb420b1e6d10c55af5d1f667a92cce219d2f9435deccceb22b666d67be0c1ed1877f33880c127a84d7402b9eb7b75eb660cf00559669bde163ef5a5da5579633bc606606d5d74933d9763749b8784e25c06220bfa19513ed8d394d6d159c35f33a77c0dd4e2921577059a35cc05446ee8dcc4d74b7189867729d8b6217cfe5959408529e2ef2174291fe5c41b3a33ebcdc90f882f1668a7856bba7df97415247e6bf7d51a5e9fa842b104784357557a7b03efec8b0f81d5f05e3e5c5fb33c7a37df356d271f7320bb0203fddb84c6fce631b93e58fcdb753c076f361bf082db09a80c52b39f23db36ee73f0e863d73fdc296104f47e62b42cf50df7d33e9d168f150cd0cb5682addc5f5aab92e6c7833b6ccadad28a998ceb0b5b93d4057eb1021e93fce6b1334fdc6883a68e7c028faf54626e0d51644ac0eb48edcf5771b05d65f566c51a334652d25db5dc9bdd7aa475c106c5923b193889efea97d3f270dcf811acb0175386b8704dd61b5f8ddb479d9b70e0c958ddfbb548ab1c80efe315f819a160dabc291cde44e5a1cb71df4008bc2746ce318824847e0464f03786a2ba9b3bcc90a7a1c71be12df96483e126d0ea5823c7f750fea83de2fee43b397a551bd8fab525895f7afbb3d189d92ffd1b0cbc1cdb76628ea582b9576ce9be0c5bd6508c6e8355cb51301fe0a2c789ef3abad0d3dcd39fe14f89112a085ce4fe686b164d5d34786149a2a7d4486e0d76202feba9764a0ed983e596012eb0bfb81735cef8ad555ba1ec9c33b9b10ed5fcba15fc90e0b75736afa2ddd5880122a2e87db9da1d95c5b5906c9db91c7898c82089e0c320e615d979e7aba3b589fb5f519cf10a91187771423453a80d0fdc1f968f296f51af7fca5570b47022235e7ac50b97a80ff173a083ca86c4d7870734263a8ecdd9b4ffc35b5446e469e239028eb1a8fcb69821a256bdef76b85ef003a489fe4350971821549586b60393f949ce06f96669161ae438c8b4fcc7bc2fb259da6b6461888f861ccf6f17a52c642419dec7e9dffc413ce9e3d1da2e33d466bcd564d5aaafcf7d7ac3d994d9b7bfe8742c02a89742a34c26e13da0e069ece5fbad976087075b261075535fff2342e1db22160d4734cb58480a9fee4dc7c98ec56b99db76788f6d13eca938dd03439ec156d54d8c464984073021ebf52f9423fb367d2690a14d3af2ec337eeb94d6d91f8ac39636eb99034c1db472e038c2af9f72332be26b78df546ec417bb4c340b54126dc87ce2c4c5d654369f6d3d150eb240783d042250c95e3b6563fed8d435c9914aa901dc4345aa4dd1534b67d7ef6dbfdd0914d6e66e0a2f812cc100c6eb9a927ba5e2856df12b68114a6a40431eca5b7e1954d6081dba013c7c8a9a77505842353116f8fdde523eb03ff6dae2a9a951b730ad44ea26e9d3137fd3ad22d26597c26698b0079793fe9fe7d9db99befe1a8fef7e423380eb0299d5a882193a6e0627322d0261995cf996c89829c21ca12ce464c619f991ede39547b90fdb32e1aaee7959c965545bb655f44397f4164f13af075c1f6751461f60ce050ae72594c45b8d8e54b826c928fe1284cca602905aeeee8fb9737b621e0a34662d18028a2aa2e4a96c5a0267e881b6b2578845216c12232449ae016c66b6a033310d076d8d43e9bd9c6f12dd5254ce9f75e7fe47d7ccce943121c15d81854b99069af16751f7912f75e8757e63de6f8d8d07a4579c4cadc1ff09c20db472156b4280880f5d1c9dc7cd122d9f57b802bd336e3c4f1ecf03b9364c1a2c3c088c5cc4983abe770bcf5c7530f8d8f5625a370a7da66a37b6ed9c4d4f40a87c28baa47dbdb98733f17f960e0e4b9a59dfa6ccdc8067fca01a301717a4876ee56beda7723ea6da0654c683d1b032febd7dc31e597290cc2197e194fc2996b4e7dc5d18b2544b20fe0403f495b0569a20c8f8d8fe6abdb71a237380c1960457d167d5266a45b3e41d8370c9aa3c8feea35322fdf7abe608ad9cd332e3256b57e2b168b1d5f218b8a789edd3b13fb38d28b193d13ff752286931507b98dcdb7b5319ee5295b2e9c2c81254d6a79e308ee96d604a28fcc5c97b168c9ef191f7e295584353d1c4a3731cb9cefea60efdaa7d739424316be256a1af04b58c9a810adf6b59eb2cb6621241d263f3c152ede5cc352ae041bc1fd4f56949f0e85e6aa31e6865f627fd107fee1b723d6fac7f1fb11412bd27558a49fe5f757803ee4ef24eb0803e00b19eb1ce40444752a69b86ed201a8acb5d730157f659ee29ab147de4c0fb32f1c9b7a1a0e2a9edfac5db1244502b4ab1d0c340e7ca7cd97b760435dec89d9e5faf1085480079b37c3899bcc2e429fdce49e0161a99cf0db6d2230f40b9b7bea3dae823ec1ce61f391fe80a60c04643cb99131455054c0c171e17229a34fc975d57e89947b15ea46285274305a67298a17715bcf117c7b6d61fc7031332449531e52aed9823d00136898a7f96fb93f856f61d3647cbd9837fdfdbc67dabb19a8e0139d6d65d1ce95b3f1708b2a710af7c5d5d67ee739d8e945bb357ef1db557612c9fb42d6d7d1a287118f441cb9d1ed1b4050ff3b534d29be3619e67bef3f7ee90479a727581c535a44287c0330c0ba0f61635fa085359b09ba8b8023b6cc93ef27fc2fe58cc03f27efae4cf48d32c283618be4c9896cc5c6496d610170df814d3f00e10a6f4428294546612cd2d17007a167aef0ef23315953bc0e13829cc754a3c30002dc346d4ecde8f54896c069e267565e10e1a1f911877de486a0fde5dc60b1751c415b628ecb76af5e8a8127065f590cea733afe0f0198405002ea953f7cc1ed27ae7742f7bd066bc23a20816a3a23ef3db956b063835ffb5ea7a1d1256c30e248ae30424b82314a3a02a2d076e356f37952460abcafcd1a84e376be1e2df077d0be6f566541098e5b3c38c6cd5cf5eabe999def8013d39af57aa2dfa6ce1e65cc94669db437741e88f5cc38a7066d5bcbcd6523403dfb7dcc9f657909eb31979f0de82e25c95a26b88d02dbba76188c3b6e3810e6ee62ae489ae63243e075f3324af519000afe1abfb709c8f7035edb8938c064e687562a64f326038b7931fb379615b16433c77212aa0523f47245eb15dc117fbdc070687aa8cf46f2d211e44a97d0dfd8b623d60d9ad330f35e3773242193409ab0102714a892485a5e7b9a80c320f8937a7a6b465edfe70b10aa2986be039c2498ce5683bc2d13f53ae3c3b96e6b1520b9f859d37389c7dcdc3d0f06b9b8731891a070930fe3ab777648289b424bf9a3056376364faf54fae5d8b474d87118d57fad5229ddb9ef06e75e2816b133b3a37f22c3347acebe97a1bf16e97313fe22cc525ed77f3b27f58ac71c21ecdc99553f5ff1f4ec85e2897b7f3e39ba9be5c16bde1f40691ba1ec2f919a20ad96089db9798bea63393900345424c58ef3c7f12489ae95f80f1561b364839116a6adeb3e5c846bb32303e6412bffb0c35fd3020b8458a6165c896d8d6ac9b7347a4cbe7bd50c0004e7739612ba37c090ced216beba242ce9f18b096ed0271cd96c45ced0e0298b8cb25d2df4f2c24d8c04c6d518aefa9457c80f835b77f0c29089689d7fe9b181b76877cfec4c0ebe9eaedc9b4a8ee5c61ff39e39390d083b5551204f3a337503171c297ea93908b8c5ec44bcbcdd8b311e09de9b86c6cef5e549daf49fa1f04e1dbbdb9f5396de2ba973ae27e06c0e52f0981c09f1ab46f52179a0454c62246e14f8d7546346cf8a6383d0155e95f839f1fbe3aa01f2fbd2118687b91c50b6560ce9bfa1e8f0dbdf146e72bb07c10b6a4aa3a25ac60dc6c4b827e7b1e56ebaa755334a8f4394726095c73e03d85051be4de353d293eb9740152e021e03bb3a86ff0fed7b31029521543c503d75265f4ea3163c72ea83c2688a919ec57a098da517e0fb44fc1b28c7a40ac76351388d24cc982ec23e87758b0b4ef9f62c5a7bd3c89b369b212a53ca05a859eb6d470371c2af4d962500e4de79052078d093a2e07dcb1f436003e4e1830e999738a5e0f72670a7683664d9ef1c889d084fbd011da0c9a6b30d034da94b39448ba411e55c673e7958284b69eac75b128268e853b59300a1d42cd933552ccc16385812868ed085ce11f34fe170378691a8d1679cdd705a3ed2a9dfe3be81d360a22939717f685736d4e7a26d0d95c9afbfc3509ba6a4b0c5a6c3bf5b7a440596edeb0b335da1c3df3c9095fee2fb5ba1541338415e6b70e0021419aba064191c582f12656e22834ffc7af35f7ea62be867b1bd84428f1308a8d4d81e4978b22f59e864c1a6e7a38955534f4e122cf6b0853475ca134ea72a9326091d24c5000c7a74eb46e3d583ea42623c9f9fd86fb464496b0227329c76ce8867556d6b48caa49acec03f54c02f5e456e604bec2abfad05523c36c123c78aec4957f1686398b0c2538d024fbf0757be004e523c3bbf53e85adad18b4dc8d987b63e4661fe5f141f8003189053bfbe0e8eb3f55e8a77e4224529f590e4c8f6407b44a86f46d20f59aeab063a312eed5b9ea725886dfb7d2212b828dfc11f97059f729cb14a5fe920ead220c6e2384f4531992d23a4c6231c92042535a8e52270cd4dee49b36b51f2edd241fa4248a3f813a7e67091cca3b3e7faf8fd06ac4b96b75b85ed677dc8e1e6568d3392e5f28aab1c2546b434017af2df35f0c91b0eedb83a93656a516556b8b70288f56a10f7f4a4732d068585032089be2323265eea9882103086a7259f2434e67f3395827e3624c88d9399b337432390687ebcc062ae7b1d49a5ad56962eed0640e57613ceb8fb42c1991cdb41bb3b4bd904038b7848a32d85adaf591901022c517bda73db238c5a9c0026f723819adda596a0a1ecc193d0328ebbf9e3918f0da86568e56843a13b45b037960bccf6a6b69d3b45f9b427c6ad78aa278137128bf04c85d0ba9802a340d826e4296a3559475e0b49fc9ea9a4927a284aeb775661d8aabacd45d000776dffd4b997a2391c605d6a71d233b3c0cb35fab159c22eb19cbf9d6f6214bb14bb222f1fb108edd9630d923aa9c8cbd85fda2556ca142e99d0e52323116a73a5c428b219dfe02ba37fb1a864a1c708511805cdca5fc5b89e190a1a8d01f5850a25c0704f1aa55de4cc3b2f91eb656c73c28cd0f3170bf939117f3b01cbcaa6f75e61c3815d229fcafa29346d1495e7f3d20650164a610a91ce7b84fcd85d6fa37c7366520b7c0290a41a128058b001ac603ce601a4bb3016618dc9c67d00e6af124ccb69c8cc9c8cb64126cb4f5b2e38a1d502fb867abbab2f0571bf55ff7aca24ee084ba098d1ff18b4ff59c87dbf6213d1d9009341048cc1050987a5f10f744976d4e39a2ff6790eb1f56fe51ddbb3de6629e7398305562d515cfebed4e5db83850b3379a2f84d72bf15b1b7d9d240d23aa265a9e24ddb1fe3fbdfcafd026e92c1e70e5af4992077291694726cbb4a921bb7995c2a82fe0b8da7014c437331f2c6e29807e13e3938f12ce5c9dd5d92605f1bf974df39360a19028ef3948587056ca9aef2ef6b34a9b6240aaa76a1e807bbd08708cb40f0eca5c1750c996544b5e901488738106c80ae6a7785dfdd95e8d8f757b2fe5a34502424700cb6464c1063b14025c254332f4ca70f28f4a70ec4ddfe2c9789fbc4bcf7908d88c3c26d845c3194abe4d497db38be3650cedc5bb66b5c0b5b4fb1202cca9106dfd44ef010779ee18ca5b6038809cc5c44510a951b459304eb3761b497d1993958990e1a40f47d7012810399cbe18fe7287ce329f997e06510dc36f40989d05813ef863b157b1ae40d1455b69a7e319bbbbae79a0a51e378c0a78db6a667aacaaf64f397e71de8ba2c788f68b7c07786980848e4ff1a693413cee9218eadfafd4b0e75d4fa3b5db6afa715698ce976a5afcee70778d1537c332e692c604165b25fe9e973b1024b7d3dfcb87640a1021dc763288eff62e6adb9c81397cb985addeb3068182f6eac943683466a1b8fe97c7f29c02e460c3447f5575a316c1b91417128bbd253772964053edbf3cdf2a753a9ad01655082dc3135a1a4b84ed68d16ee14ca2d011651c5f982bb8197ae96890954e34d64585e37c04b864c3ddace75bca81fb26fedf37358f63ba50ffb92d606532495ed7966c019d3eddb8f643a9cc1587e24123c3439a5ab9a531e046bf9065c9731855bcb5e1d978a8f78230c1d0d4ec09891973b62d40d0b1ad510b419b5f29633b2c60a742fc2d1fffb075d5fb54f40f7d861a252175c589b497b13badfe3099f0ebac70eac6bbe9def5bd31a383919e414807c71704a355f3669c4018183ef855011a174265c3b5fce8db302e88f39887975b1182be66ea8d28de50dc16ff6fce44885f7042c6fac97ade442044bebdd1bc7479f4efca4a1d82c02535c17c4da610ee38bbfcf1f928579ed91d1a946dfe5d4d2f8bf148c64949008d8952f04e57a62f03830786e6b46609d293c82639144fda38a43a31eaf964e4597ba5b42c7a2ac18c0b40569a80702b31e9035b3a92a1615cdb43a95bf105985f4ece06e09ac8fbc69cddf486ac1bcf623c531d989dd4abc7f2293ebc8b8605b6652ac4b69d333b82c71614a8d4560c893c8ec2ee4d0fea4196f439a95582b8408fdfab2c7e67d6366114bed213f9bb3f3ce29b9f569cb7e6906125e6d443bf258d3c5459fe572efa8041ddd1abdb93f593885b4324676d8da004486f7770f54ceab096abed1118d776aaa700ef46452c60df70440e23d577bfc0bb58bed45d0501c4c1c00d2d392157fa2903b3d669435a04050766535e24c2371dd920f94c7052a548c1a77457b187ea46acf1869dd274c0f03e7716f9e83a82a35cdac8f812ecb332d3429d4e3c7f55046f853f72956ccfd65a8db11e01679729af8496c05a528b9aa63c9e9e04e64aad9c26d76825ffe7936e52a1a43e860ecaebb892baa327add70689486347542dfc7d6ceeb11c99899a9688df8bd4f1352854b48b92aaed4c7341c5740baa6c5b048b6320456606d99ea0fd87b7e3c8777adbff3118936d91d1db2318bf88d0211c83f800becdb731217ff3ad70a80fc7b6dcaaf788ff05d55adc9740a0c06f5aa08ac449d72390246ecc7b771990b1d5437ceffe84d6dae431b479888c79254994bc4e7bc27490d3a0f893937c139b4d61bebedf7eb786f69f19b562be8c47ed72bf5faac743c6f4ad0fb2c4a0bd5657ac8e9e41557a5b138fbf79a7f284a4e87964c3695f18f44ef95b18ea87c4f25cd7dfda5e875b6e2e965b274d25d2005f4e62d026229ce58c2772db353a2dae8ff995ad734c68de4f85b29d6adedf579c6ec16c7429313ec41d1b609e39ce9db326a95a8ff415ee8eb049c1e0d43493adc53ac1808a69682457e8689d10ada48db7f5f6ebca79558cc480608ac989b777abcffeb6b62c355f578108672fcd41ef78d15fa5a2017ac6a3ea9ade037adc5021ab63a4cf85671db42a504607a715201587e1c3a110df8354b94c0ee8b886f9288d7b67e5130043780b465cf63009b906034019df720c39e32c8c111e7a7002485b2eb18faaad0614c3131fe3d619553630c191b49abfa58e9aa6229404edeb8ab876ade24ff108098895bb584ddb6c741f69e03c21a2b32525db1690eb8993849870acdce8b712017c1026638f639a4ecee2a4f1b6c55099796a92823ecfbe2afd0489e6613a96aab21fb8f0aee5c740251bafdcfd4e9a1ebb2efa962764d12c2544d07b619e151b3192f3cced7a1e5b133b9e547084152cdf5dc7ef2a913481787972ae56ac522b19b7e43b46f33e76e43d8bbff547ec09c26cbedfda62550bb6e0b9dc0ece582c128436b739330d10fdbb3ec1070d59be2955027be1a73a44971d172253f32a0192483c21212072d358f1fed9b2e9893e81d65d70e79b761d19bea11f08e81462ac231747894d14f119330e3cb375879825d23e325f1bd6f6f4fe05ac4c7913c181b9564b0368407a5725bdf0b4d01a5adee6d7b568714aed59ba4cad6b57c71ecc985eb20a19d2c8c46d74b71d851e8ed14e6541403260d952b714a64b349c13c8705538cbd1cd6f4acfb6663c6378060f2b5b2472ddd720899e00174e0e5e69344f9705d73ebc8ddba572781d7aefb6f29dda5450e98703af67fb67c15e433a69ab572d30bfd6fc1a2a104f53fc3577e13fdc37a151f60851b64f0bfb10150404553807ee95dca564c9706c358aedc5014d05d744aaf42dbed60a22e6aed7794b0dd358bd20275302676fdff169216a5352837f5d232588cd9f499aca5551f092e51a86949397905d9ad4e89d2f0adbadfffd296ac8e26fd4017e9d435146ba59726bdd3e0f70c5fcaf471d3e7179e497accae6b555bdeb9015a8e6ad1547c9920fa75427c4f099a28f91b03a9174ace3c1e513af5121c54889a24efcb754d2313a03389b8677c72a1f408869c1d5305de64a01dc54ab887b1df55b477985907adc85a26c245852a77006619279ae32ef3ca2c3caa094124d0e5ea850c05691a017b95886b76b41e7dfe5576f8c0c4567611cc4e26f86577371f3e91b643b0b8e518466be93b38c4fe06eb35df67a794d2985bcbec7475c96e45fc4be9fbd8abd4925314590faf4d6a42d98d0006c05cc855557c5b4749e18faaae7239933fe64e28b448a970d27c11c70c558386536200755ab1bff3241a03ed2686bdb8dcaa916e15ebeda02e723dccf5024154fb430e009ae0b7c49bb95df2fd1f54d81452044205cc8d108bb0fde93d79a2e16c8ae4dc518b9bce3a649e4d4d2ec541cc82f88c2ea4aae84595662c8a7fa15c1dbeee9c1b60b61fa96e41dbaa68b4ee08aabdf9bad2dfd06dd2934648b117ddb6ecb4f7656b52528923cdbed2289b0869c163c7689d9b773afe271003ff639d54a4e846e9c06a78d51a68c093ae754272f42e9fbfa83dfdd126d59e77a592667fa8ff0e04e06059747430c9c4a0d9ccdbfbac793b1c3d76aff6b2856c2c5197cf1e542ece3982044ee2526a19c741fcf0a8bc3d45b0c1fa497c0a2595a6e0b21eb63d69b243cbc848373d32864b519149dba5698adc80cbf41c39c143fa418f4032b423213125e0d9af82ac7884ecd1c88608cd4eae3c16a3113902bca04b18c3c2b14c0862d09c354fb0782f0af85d9cbe1bfd462943f533e6f073d75175522dd8a37ad534423084aa281ac36d67268a2c93f3de74018ed5d80ed78abeaf7f13d96d7235f35d056acbc17a4c797884794e0a9d04f26a8d50ef85a6b4d0fda98984ca24dd1731f24fd26662b29697051c68bcb44855385d10c4322392603a8545bea5e8a188033a754b75c58e8cb62c6315efb490f1cf584f579342b569aa0268b27cc2a6e6ab203e8d4f61f413cc5eabcf465a0c6d954ca97d83889c1bb7c5f538fdb8b464170394f4095e994ae7723efae5e4baace8176ea4249b82cf28b040beb8362389daaa6ca6078d10a9de5acb31c7e2e726fc0c4d5389e79081a57fffef085cdb056bc3fadd1f97dada1bc49f87b45c92d340eaf98a94f16d646e7cd4a738e6b7f73c93ebcd11ee5fb04a816bbb56ce91706371b8d4fdcdd83040af6d60399f11b043f343280f2f549275934a4c722366291317f57ae91576e6758576603a7f91c2e8e127acb5658663ece378f418f4cc4729d0b0189f4670cebd254f1833fc0fe22151c3ec31cd71c7f4e5d11e33d274ee2e2e57ecc0056adf5f599512fd09e80c42b42dc33c5340c2d7c3b22e0b643dc6dc6ed1a839b023f40f3f4d101ed3b01f1d788cebeb2a9b0e2e3897c321acfd531bdec3d9f02f536d5270e45329001d4476a708cac82690b95c20ba94a42b8c91dc2797e3f9cc95b5114bac54cd9fbd1a2f720f6f120032848873703f386c108a8defd98e85504e6a026ff5d525bea83b072516d811ba31624d818dde7c83b1beeac24b9a463ee3e5b78430a70fc8cb5ac52fc69692dfded6c11f1f9e307b34bf2bb262567f25329654c4ce9c2275892acb3953481c1b1c78fb3c707161a9e7a8797cc729159646d125e3bc3677eb5510b5f2e5fe295dae6d502299a016e4835f79c2a37d353de18ccbb70b756d33d9bc0f9ad67635440bfad8810fdbe41cf788a34aa221f443f889008be4ec9cf5dd98190a4399aa66d7c3001a99dc675f5758817250507a4c59165a4d35f609f7bac7aff7c2c7ef3480d7606eff089d23f6a93379ca6b36f09dbff1331cab1970ecdf4357f8ffcecd1a55c9f3d7ca08854656db53cb1680a64f85fa40bcdbe1e6dc6b97bd8719382aaa30a4792f707b02ed6d8c8b600306d358ae80ffd47a5b911cbd4602bd65739db6b052c3a42f57351b05bb68e56281c6beea857057a30b51080b75c015d3f02c3f9d6967c79522355f3c146d8e29949a1373cd7274d1fb0cf27a561f3851f882e45cc795eb989e5345c4190853724e36054da79479e5fe49ef400f9a8f6cde747381d394ac23d80af435cba751ee2b964926dc2241966bd4edae150e0ab5b82935fc98d2d9817de2839313df2e4f01dbcc0cc44e1c7f20cbae0fc2616050407a41bdf77f9502bff3f2f322a6113684cd171506dded210239c3d9cec0cb9c04375858caa52d4b3062321b5e385c3b2e108c3d98196db68015e2fdb69bdc0493d2572805821fd0dc4af24db7e9f6de8671885877a23fdf3663d7c6f2f88f9bbdcb2f736fa145ef2c508b2f26133207da6eafe388bf97c36b45b4fc738c497760358129fb16e6cb7348159dc35197fc8fdc6339601bfe10a69ca6628ff235df6018641c35cd3351a558c70283b618e724545f8c22f4064348a43a67547633323fb28fe404e79c6ea86a6f777336d97ca058c50d6ac4dcf0dd2071874445ae109766b4072a66b67427cfee996bbae30d2ec1fc2b646d15cd5170db89ce2a8cf6075e8b9f394ed0d2e75d3634542f30a18103db29bac5445a9b8230b10655cd236ece125190fa7357fd3acc8e6a55c5a62d98b05e78d21039e30187aec18d70259dce7264ae8d7cd61dcbbbb05275435fb9dc2ada47b07a6c3dc1e92fedb8b86443e7a94ce5c096316b4059147ced0d1a412bc34d1c7b5e498f97255a115b3d92827dcff4017b7b8cd2d77ed90137c8e4f511c35a53676ba4a58323e909d6ad3d6b36a202c279e7dc7f218a931d574bf048ca2e9a0be8f863c3326a6ce1151595b8003363da98b3f5718f47c2ab2ad28f42027be5e46318c734a2e5c9687c12c8253205050081106c878fe9620b86d7e7029fcb514a9fa082a837991049236f020efd681067a0cecb41a6cb23df0df2ac82266a1e5fd3d9239cf2eab3f5c792d1b1c27e727747593fb8c98f1e41637d0b8e6877a2aa85f4f170fa4f3874f830ef59ff344b3db3427bceff1cb61531234120a46783137f9154dd7d83a2e6a1aecf50cbf786cac75f81e15f2f3e7e103e6165269a7db57efe8ae46099e8da296b043273c9a574c5201b8706a9ffd16184217245ba8d3314d1f11ce4479e58d677dbfa151b4e4bfb07fa1bf10a296ed870546eb53f9e4d752ced988ab18842894c4db07f529fcfa2c62bc24b389de9692b5564914496fe42e41688c09f96901915cd5689f2bf006624d444a3e8349b3190739c8dafac4d5780d1f35298407608f910c95afb5143e433e488003cc295c5bf7a01d4d0f9e7973133c560c0c959fb0cc9b0ae8633ad812e7c35c149a0c8ea0f7066392b822eb56cf89aaf5dc99809e77baf99d9b8d5f4ee32e2ebb92c356d2c29e973f214e1c6e33c55af7184cd80e33f6207b271f30a9f063fd416472419de80248bc177cecf3fb39c597e1a0a5f6c33422c0afa3ff0471609bfcbf0ad04b7ad6a405a60fe657d964d25c5860d8fd96e987d5f1f15d93bf02553f1473088044ea69d7841f005fff2724b752b543cbf5dad4d7d64a2b10033b7c79be75f36b38e8c2abd974a60a375a21f48c6eb87a6bd059cdd4b335e6e961b38bcdacab5f1d830fc1c5a54861c429ab16f31ac1eb44fb7914fe47811e08c9f9f4118930a30f63a21865a57c047856e834b101b57d66cd65294badf91fa5d4495ce9ddf0e9cc901862df151a00851eb3a2755dea30c6c6468f5befe35bde773bddb6785f6e574ac6b52f49a17777f8b7f70f894878aa4f9b2844000cd99f46fce4ec132a7b244b25f008796ba34fce7736ef9a90aeea86e33e0fbd4fa0a481712a71c478b31803324fe1626fd1d46c1d6c37a1f4a3d6b3b8fc2bd61e41147f77458a06876deb53796c4d3c5e4912ea8cc9a7582b183b8cda1c4b0a445cb22afd0153ac6155446db0e897cdc1252535b82ffb69ac52931128b89137887afa09e97bd71564e22206c6269c0b5a7b6e21b737e8c9544bdb607eb26bc8769de1821a60ca7e55c656ff51d1a93eb8e55e62b4d8505c02808d482e9398df936474edec48cb9752f9c8b51f8f6f5998122d0a97b0db49b1b7ebd9f81c3dc4ab05b6617645a55c75363842585599ac1eee01d141bd4a12a3750e0d7019df5cb3f2025b41135bda01b062b88c3976cdfc272dc3df2038a518e30636d439cbb28f68bed90a4180b58315989ff801b5eb87e26fa678cdaf4b7f9049feaef34dd6bd611c56cebbe13899ec604f1cca3685ca93fa0a33f8dd2a1cce2da9083fa01f5a4b7b0813fc304ed7f8efc397d547ab04c5a20354ce44982eb926140d14a230de933904d2a26f0ec6d76bf23c2a916d03fd3a7239ea4dc9517a76cf1224154974a90fe5417854320f918d16c587f68a8d87c8b817d68b640b4c90c707f5b32a380f936a7ebbc879db8681946cbafebe2411b89fb9ab30146b12ca675dfb605cb6a2adbbc002e5911e245f7fbcc6ef89219e85b4a26f800cf00279a72d246dd710013ae3c8b1994484a90f3ff640a9facf983f1085ef161b1c8f6f997fffa8676d7d266882d2887ae4bf9f7e48eadc93994ff8d96b7caae528cbabecea72f615c4762e271625767d72f343e0662559b5d936ea5397caf88b77dc8606be76a81aa32731a0d8911b6f36ca68e3bd47260f1b4497d81713e12fd1e99e4f4ba532343d29e59f0031529ff3dad75c15a52ebae43896d008e40fdd45b47d5aa19296d1879fb1029af32f3fa81ee51dffac9563bb7ab0c118c2e34c783ddcdd429e1ead33a09ac29f92f4c2cea1504e3c9a8fba21e0c196c8da07b0de512920f84f08acf1a3329d9462e24185e4c5b09d2fa2a9019c2cb67a557f00c2408c1a2df430361f3e8805c24a678b0e2dde4f7642c468a25bb96fa904a628d644781f08f8e655b72dd485a877b040e700b84150b78d2d8256790750d53deea7529dd1c21c50fe4903e8c0aec6030579bfaff5eded5615b64493f64bf9ed908a4d241f9b636e91b33fefbdadcc74ac4dc545ff7b91d5c4e133169e2e0b811b5744a92f95390f12e7dfe89e70912a4ef95884af60a5a9e5d3a9263bc65bb5d9998ed2348a9fb8e27a0a8169730f61d934edaab1713e9dde03aa42103d81f1c65b8d51dab322a5a0c4aec94bb5450cc796561bf1f92b5af30a3fbc05a17292274e1c593517ad82ea8b7f8a30f3b122ad36482b74b7bafc7ef84ddfa703940f6293196445ebb6c5c2475eadf642863e5f0adc8a2ebe86c545f02a1c97c0f4918b38352e0703e30e341ec3b64f6f8c6172d24939dc209d2517cf9542dd70e641b95f4a325467db943080a7471bac5cf3bb6d9cccc8aa96f75952cd58e7f0e3ff18cc9800c4142500d70aeb63641d0feda1fa864911c0a51d3c8b7c8ad7910c505e75e10834a79aba2f7bc2720f0b253d08939b68e5635a1414c0f3154ea209caee7a6348bfede4444218e5a86066b5723a25f59dacb40de3c328484a2854b1b35b3a8bf687dd90f50e507f1afb6b23919772f4c63824dfa7c9aa4a98ceea23ae39832647c9c14532178b30e17315a8b3ace15522882a35d2bf98ba991779a30c4583a98c01645ed4c3451ed86a6439138a4f5a3bbfcfd2307de24b60ae5ceb53833dca9924edd2e4ed3a9bb4c3d5c0e1dd58b325f365b8371e9234afc0b211374cf17777c701fe97e61ebf570c9fc295580c3a3f5cc894d288bf4b83a0d330d3c4d82ecddc346515d8362b80a89b58248d80f0a30a5938e907a5863aaf51151a66497609072bd22bdcc396d14a77182bb8a30490f719d3ef37cef2d7322ef8cdc109b48c68812bf9c806fcbf05cc877a80ec03c335b347c275bd2874d8b37b7b1f17d3fe9b2e1a3bb0e2135cad667a5f2230be925e9f01548f4c71177b48b1019a5ba60438df5289af91122b3f293122d586c394061167dc0d42eaf3efaa8848379a6bb68a3d69a992fa18628eec66a57c7563685a9b7583d6d859e49e58c9b93c8b589e30440887dfc987753ecfacdb226b98a759ed682d166edc4ee783fde3eb18b762715cba01b62c773c9860503608fb7e373c1d19149e3e051761460d72375c661187a547713806250e5fca2c5445553974bc0e739c0a7c14352e7aeaa37c252b26817be12d2a5662cb32317f8d021a8bebbc321d7b8298dc063122937eeb1121c075f1a8667ef388ec7c58d8e81528aa57d77abf7f0899b859ef9fb15d06e5d5ed9c5e15ab2f100b4fe69abba2c87783c14becc82b3f7b587fc6c90f776796ffcc727174b1a3c42a2546ae1893c7d707f95b7c1a33055b6987a643785f047cc02750fa90efa6406cbfd28aa010f326831c5e60fbaf91ead3247ccbcf1dcd1ffaf263a6b9e927e3e968d305c76858ea1a39bdf594b8562a19cc8eadab32462bdb3e9b700546455b80ca67cae666bc2349991c238ba669e368027955fca04ffe6c7242a09bf2e678dcc41af249093aad44fe3624046525d73d31ae634d6305b04acb8a34742e32d55d6d7d02fcafb8ad532b988b593084237a88d93912c8048288995ef75b8c342835055b0ff6f715f7f9cd502a7dcd8760b2adc1bf7121ee12befab5eed0e8b0e50b12c6416b1cf0096b63758885a063a61b64fab99fcba5058f2131482851e77d8406718fa0d64fd85cc5910734ee9aadd2aa77c24e0b62fbbab27d11ec68502bcd4193e5f194a6956811746e91f8f4b41431989a1b14d4e6e179c13f7f2cc525b840048ea019625763b2fd8610c02e97c35fb0364064deb3fc210fd04020fe6f33d83daa6d4c09c092dda0acd0ef0a486f0770924c556247b0f63dc04455138f90ddf230bd3b0e16bdcdf95cf4885833de6f2eb21b99b1b4945d87d446a932f5f17a80ac1519356fe24573cac49fad3bed413699f76cc8728d30a264e1f5de4f278d9add9431c26f6ce037b9e91140c96b9dc2896a12ee65cd20e005e973c2d52f7e30feb34dde523062bbbb522f683b77d85ad2f5d579a2ac1976fa649d9e19da74244885ace9b6fb93096f5979d3c9bdf6e113c54ea087d146fca5570d40314bb8679e5e13911467350aa98b45482d469e9e7e487b79c0e659a8748f14bfbf0f7edbb9961a2ae1e9b2b3fec057666d14fc711f275a010bd294c4e0259b79dbaa68be3beedd70f2be2f613df9e8541ba611656f842ac08d980980135cea3afd5261eb5af072b55b69b8f2a38c32149d0c022e610f22f229e4dcf2c7a02096fe1e7f953590c89e7d19fc415bb1df2a1e5619d40f61e829c68fca606598836b630998ed8917e6b239c14fa03bbd0cda8c40a786a1cdab649d6a5e285fe5bd19092911693a81dbdae540491e15eafe008522f30d5103ada1e4d0a07dd5567544288759a68ab3f43ff2fa383baa1de5ef56cb5b4ad72e6a6468aa32e629a66ad40127f72ea8dfcbb36e0ab8d5419205c8a8c138874063335cec95ff64ebc7d12fe07d864c5f42c69814f58831104b4568237a7dd19b990c21f5a89a8ed9d5b531d6b05b9f6339149ca26fc3397975f6e4e81e3c9efec48e71bf21203a7b2b38c5060a076b3cc9c56514261637ca455f6e9d8a1df3727c0ec147b87164d75aa41873a79112be70372774d79b3e57c7943659e9f0bb890ab8426fd24b48bfbb7ce6b05cc1634a3cfaaf43ad36b0381a172b6a0d78ceede298dcba7339efe3b809ee3d2055976c797a8677caa92df5f7897a6a46d4319a754d9cc487d9ee7f4c9ebfab9a1fb1991af292dc6e711fd0cee6986de9fc23e294e3d7d96da1c1abe0ec2256510cf83b92c192d5a65f0b602b13d3e762d8abc2a13cd6418c42af62bbaa49604913f8aa686779b4f6f140ce662c3d0e089a94e8bba11e77f0f0c4696090e319b68f8402db0b873f4c77086925a393052be8ede23ed7505a72e971698a12488717aab5d8a7999ca040f3b7b9a347a78b758e719e9f12ce2c2b9be7ddbd17b8a4c2a8e2b0dc574123e0638f8bd0002c367b90c74fcbc84d30a98216074dd53502586db63148586c0650581236e306e2af49dd1b270fe1d77cfd503a83d3b82ceb102c2324b98a8bc30786a78338901cd2db9bfe60dfcf42bbb93c54a1107f7b2de9f4ba9e89c608633ec2a72bc1bdc198b73e764edb65237b76dc2f5ce0d3c4c9257da4a0b139b63f3232856e0bb7b3a18f6a675220e879afa57a859760b42ae87a05ecc873a7ef86be3db77a6b1371ca6b1598ce753a7e79c4131724dbbc9d119c19588ff48791b9f5e2ef1adef5475d6f3209a18c97e2bf91fa4919fde8e48537c237b12f33263416730661a0189056a02410b0a8ca411ef9f42f3ce8655af9122a151f58aa7e04fb8b45fd198ca9bc6de5539bb87b3f753bd22597184edc3142a88915801c1562581b2422564b09170f14287a0f5854c6ef6577e9b4f80b4c55ea553bc61d3c1b000fd539930337aeb9d4c649cd8810081627a581a931f9a1f2244966ce568a73c3e96246abebb32a72140a784ae1a157fd454e7aeea5c4ee9fc5316d01fa211b30ae7055b3ab597fb13114b8fac2c4637dc5d5403fab72dd44e5df13131282866f12c528de9caf8ef512ac8276e575aa54595254829971ef785fb56bf608bc3bd35aefc56aaa2f7edfafd0c378bcafc003d8f5c2e6eb1882dc8aa0b1ec15d962376a3d68f34d48d0226a76501b4eb510f3b9ac16b0e9edbdf3a76a002a2151875d708ee13b226a81f55e789a2ce47c87d8ce16707a837a0afe3e220016a519d6dd3216411cb887c81886aab8a56805aba091eaab0a9fc7f04cc736b5b0a8fcf128cc6da65c3ab922dbf95a139ca5e318478a4c6fa32db5fe492305e0af19f7a61278dadfe555a6a4c1cb20d7c366caee296c1cb57a53734bac83a75fe1a757d990148b109eee57b96d1c54cd35c70b4af56eae0408e23605e2bef9963c3c13810b4c26c2b808f8f507b6ea3a447281e529cb1d3470215b5b76a43a12c143b1aef40c384a6e95328c7397fe3eaa06591cd57aa206a2a474c0d7cbcd2e1b9d292735ab9c4d94b4f5853f5f96096c322f7406305b1d7c36e79c7ce195699625ec5b44c0b9215a8c8d9e2bdffc66a2638e9789fd7ef84fae0bf40b13bbbcd89a1b0056295297ebe6785c6c1f65f3dfcb61ecd9c21a65974aeb028923c59243beed01f7e9b63b88b9620abc71920a9dd074323d80b66528173f2b7fbc3901f15692422c249f0828568f41df5b3546891178c6f11bea9d777dfa12a9cc4f1dc586cf30d77c0da472dd511d4ecdc4a6815eb8ff96c742cd4be0be14a0220b17fed152b6a8d907a788b48b1dd7ea667506cc34a425bd59380be3f313b5549f1baf26cb4ad797a1ecb6b3f0b216965e4a421762fc3534d3873f18ea9917c1c90d0aec50bddba971cf0028d53b1f585352a834e4864b30d66c51edf2ebe94a0991f90447359a56bcf21f806a90f832bc2f6cc0b315fd3089e419ef8a94b7399b3b5e8dd5e0e24d4ebfadd7a5e51d593d832c14d4c935c613944794b23b296e5c6db3525a3f742b97df0cb386d079ef27ed22698167d4dfaa9acdb04bc0012ae3e3f8309bc1f6f7a3ecd5c6c067f60af9a19090563c0b7a931dd92181fe5039bf435779d34c4326402ba2c6b0130fdb2a0a7c292a84d7d15b05ce7302bed73784f1cada111dc97e2ddd7f81f66893ba4506251d6dd12e53d2edfb30290ff1741339fbf4b24c771250400a3298616fd0833eafad56e5c24a014c4f8eeaf902822eb2991b56c9aab474ad7363cc140a604dd20a9c9ea6c06c9e6ec7697fd1a9d6f53a10fb1ab2cbc74c11a1ecc2e921d3b9c86709b8fc5f2b744da8cacef5d49971a5760755480199e1a95ca45cf75665c09bea8a80d4a47649477a28a62b0466802cdf3018aec642b882d54737136d3b83a40d12751845826b5d8e1482d57b3e280d9220beae591e98e6a28068a2800e89a276ad6dcc5b613680101f07452dd883fb552669916b33942a7b37a62bd82e832e11d443206344d35c5a8aa6d7cfd9a62a719044ea249749ef594623a9f44949f42d09832863c06dbb09c5c881a73d21930abc6e7e0a17c1c19cdd05b5ba1cb1c0a53577713ecf461a54d6469990e5397134c3b8486e185e1b6b22b282ed2c6871e4d7bae6741dc4a0e5a33114c50c2a019d5bd5483df808621f30bfc5bbec4e72d5c3e4f32fd8a35c738fb0bf5ac262bcf361a97b9453c193c39ce4168794f1068e80040cb6a93f906f42a484ad6d3de1bd7ab256cdd966b738734b37fcf65a9ca15f14c564811d531cd1ab76f6e33eff85ed3b60462232c7ae71c3bdd6c38175417d0b4e9afecd00b4178165671fad58096cc1fab4a46a478153cd0457065711101cc63641164eb3382c496cca37c89545a3ef34acb0473b314f3fd8f100104f556f24023e156cd5eec04c01b760cfdceddc35d942c3d6a6eb4f09d2752050d60933e7d53d213f7304e19ca3f81a09059688b92f589de73714d5a918162458ff81b404b7b8465d29989d6731c54b832a49aa1601e0032747814bf4dad9dfe6378ef4bfe11330b973acb3b2e84fb6a6b5af462fcc6b820831d407df26710966e638c69ed05b8a733efa35676d0d6846902257c318ce525568cd69a645d88d50fd06948a5125a30ba356b1e8c1b000b018d7edc5af0f662780ad9d1321cb0faeb9071f990310ef5b4a470170cd98c47d1ff49a47b5e1f1543ed283fc293c2e2804a10c34e5b181654ab85f69d6d6a2cba7e15a1206d5d8919a7de1e68ac767b5467c402f605ff93140dbfbdec21d17db2b4eb5171f583a72533dabda1694ace31540512b8cb19570f2eae39db19465b91f65ce87da962256c20400b097e04281c22e6270b11b5a4a2b824ec458603c42e20702df6c29c6ad8ea0d19fd9f0ac9006752ff715a66076cd5920b03d9cf0a92130ecb283ea5e61aa2f08edb94401dc0fd160f9cb6bd7c03e4166de445a235e9f624cd9ff67d2507e0a3a066841b3905b8e569a8bef6d1e9a481491e981719e2a841c76262f3f6699ea11357bad9f5830bc9eba099769bd9b7c603222c3be91271b49831f3bdba0104ad0a492d5830a348b376d5b9d61f7d742a4b8781a07aa98fb60d13a984734c54fd6e3133f7fcdd47f35760f39d9411aa1cb5821495526da7f6348b864af19f7c654fffb0199cc78cf5c7d9367033bb71665fdd957fbe7a9f48578521a121b76b2995cf54f8ad939d301905c1bc579a08e700166fcf6c764ab16213019645608ed30fa6c7484097d67cc227883a18af91d1876b9a749a39751a459f5f24d1462cece12b76a292fd21c2af89ca1f3407029e86af3658a6a9f28710caf9bef9e746843c65e77225a1f214fcded6af3f3c6d2c59ee34a65160a0a2db7835f17cffe5098b6912975108fdbfeab01ab52e7fe84d7a230b145716b3df4e6ee13b0a078e2de6db2a7508b04bf3312a3276de3eefe97cf993b1b73d2055a773eef1ddc468a4c1a651f6361b8eed3c9b17940ddd434cbf48fddcc1167a322727f6dcba2d2a3ec5147b0766e4b6432512eecce7f0cdd506b0ae51d46b65e016d634fabbf45eb4b089c6624b1c4321bc675d559ad863733c9c1c673a0391d6bccd0d101ddb06915510f03aa0cc9224189fbf55ffed1e02ea871b9b39817b10cf75e51c1f002fb999461a86f352b568cef7b69069900659b94d6276d20ebc8956b174e158bb6deb2617a12c3027d846ba0363338e94325d5b158004802ee3b106c778519115db33288e97613cff7dc176182fa60b1b3715ef8270d2e3c271c629df80b2bd4dd2fb7ed93d25ff47a3cc85592debd1e66b713aa74e3774091d0d1f83b45577f5a8e02f345932cfef63dda555a23a533171e571525680826af80d684dd86f3e022e315a1843470cb51a6e256771992a32eac9a31bb31c5166bd76040d50ad8516fbc597840d3ab10fb44a786c38508de1dfee31e8fb970c2f231fdc526a0a3f07b114ba98454911043fac7c275ef9de3ee3aeafddcfa8afde3502b8216fb7896e58b16d82b44ee117f4a7b11fad86b30b36f88c1bce68bdd01e3383bacaee6812d5870fe14b513e49bcd82bf65b64eaa763e9102fa961bb3e487be10ec254c1f6639b7ff78e3dbb623a7bab9258f241267ddbe21a32cbe4bda0ca2c9b9567ea403ee0f840636f8e07616a9a73d0bb70d5cbea2f17f5e9913a13044e3e45b0d6d29c919956a21e82b38599bbef22c98954b1deab1326e0bdb585f27d583cd13931db7f76a849c793364bca1a0a46aa457f6ef23e0b42aaeaadefc2e4f75e919096eb0679ded3f62cac46178724f82cb3701f98a754f787f34823e6cf6171a54de39c5928f84f0273132297801c0ebe32aca47ec3e198b8f4c24dee92cf15b3aab7a58c9bedb1c407e9cb5a45ec6d8b8496209753a772fb7873f41b4219d61037dc36a90ad7c382b34f720b9f2131db89b4970c6a800d5cde1c340ed6e23493972f30e6660ee9d2bc3ab4418aa88d7985014aedf5e8f56723debd7291f3f4ff5d63e5d15b95ba373347343d19529c77b567e77585e519cdcb039205b613770df144cd367897f7997bc330f87c33313945233b7e6b22bb80ec69b1d582d24fff34399a2574664cc920ee7d2463f2d5bc5af9e5f155bb817eb8337034fcb483c5cef414b7c94ee9851f6196ebce98dbb27baaa23174ed6fec7cb42f35c1bc5d8dc8a21d066d85454e889385fb6f5da72001e0486da4f3c15781ae773f1d52956cbf3f01585ed59e6eca3fe2a80573653bf67595ff5b74b70c0ff3c84b22e095df9844ca628b41e281a02e45fe6401ee1664d30f7a59039c09e63441e400273167f361d8a96067ee46e39df3408e2c3c64752b23d4d941ec1889f979482f46059288bdaca55c59f7c298378a84c9d155220077554e07d7f7f7fc26d756a20ed56b3897d1426a26620884e23664a69c070865706e0c98e410f7a9df7a5a3630cc69ff40264cd242bd8b3b9e8ff5327a9f4f207fdce86d4d4082c8a1328ceb97e5d369da9225234054514c833e09b297a5df84526607c91689386c9bc435f2ca48b7122bef082fdc4e6842e5140e60fb2b5883be4d5c3e3cc26bb59b1505eaccbf2c5d8ca29c6e6450696cbd2ad9e58df6e4ef0cd4228f35cbff8ccdceca279422bc4567e8fe5aa3343941baef50194cd2b3fa59b1efdab42e246bddced84be5634195859c9fd736073708f01175d5b253f8f7a0e90286144a9c6d312789b1afda51522c912aa1c6f8c8396bc1f992109263058d5a94c888e9cc5f5ba64b731eb8abbc6f7bf99203f9f9e42281fd660f723883ded632d0737f5b531202781c0793b7a59188f57f75b501bdac35362f4dd4d3949260120b9dddbcd1e646ee6e4c3e34d699fd2a0b09f46dda235c0f635d76e6f6c6b5bb0a3cac959d0025cfe7468dfa314e5dc3ed77d0d0d0076d8bff9e203452637826e17f28c8ac6809a7d1d3fb8b75546b07d4d5e9909eb1ea63f0fdba2376cfa0128ae1fd2b00285af537ad17e3ef90454506a2150807d786c569ed8a75004c62d3b45dbf7114004a7a86b7534d1e163566f4aef33057edaeb8c0c87c233b0e72a4a304d573adfd0f4421e7a84a949fe89a026574bbb480b1f11c53c6eced864beaa88d456f40ef48bb9b3d1a754c0fb1910bbca842df32128e491e80f1541e08918352085f0257e32ccbc83bb8d7ce2ba0055ba2b143c5a0777109fa52e86bfdce9f9a51de6b2a557564ec7778a2b0001779c8e304606a7e134fad0fba734574993de02baaca807f418508cf2659e491b2e42dda1e601f936ec40b98271364dfab3892aceeecda5ab8914b35e4ca3726820a837e409684c4cfdb6aa8851eb904b324b174bb0002fc862b2bfecdbca9ae308022947938c9c6db65c3eb1d952c194f1d3726da58e490d495665d0694f7540a5dbb21842e9bb18a0b7b8a78686b32edb588aed0458e407f7cb2965fa554117312f8f05eda3f5a0607702aa847d69661c8e4c0d762e0b6559d3c7c3c1dfa880241c1718a46f480d12155f3225faa98fc03ea225a1d89d3484bb1d3fa8e95647c874facf246bc4b2042cb1c8ba16a0dea33893d827109fbec7a9de9f4288d9f8a75cbc15ae8443a04dfe23163f60786287927fd3b09a6a970ff5a6ecb8bb7bb12780caaff34955fbe3c05998151319ca9bdc88c3bdcfd62d081c48e5be2d86a56358fe98ab62cb7f177ed61b5222a8fb8ab0f2c17950d25c9225084132fdc4818574eb4400e18e52c885b2f97fdecd5bcb399209f409d398a8acfb2bdc86c086bf1ca5c64df09df99ea6430e450caae9499ef20174309c5603c21248971c6528311dbf78a9795f66f150ff4cb40df9f8f8a40fa129ebadf316d5d1f4b77c7415168da73a4f4ed49d36c1a4757e89e13cff4d7e3ebaa0cdd6f4902fbba91a34391cb8e51849a31b318bc2c40c900a30f1285523db4b10b36d19f05435b6e09d64ac5bea4ed4a3f3f3f4d184e277958f86580d65357191969e95050f3cce46f00fc7ae410af600a40c5699bbb28370d4bd88b97b27867040c9f2fa621ade654460ed0e51e7a5713fd4160d451bf0ff34614af26fc86d0dfb35b35cdf5a4102cdf6d3c27dfeda86aadbaf0e5028bf48d31f639e9fdcee2ca4ab2f67e706af13f125991f9e1354d45ee30ad7ace1070f49b7b72b0e3a4b4679aa8c21dda5c28b65f4a5a4ceae81297800c0eaf99c56e90262150ffe038497b314dd91b45c97b9857e862283259271a4084f5a3d38593076547fa4dd6ccff51fa1b5ef3da970eac1ada6f065c4a60626a636a69b39babbb9ab6ad74b1c061ed94dc87b71193fab8f18f198af2afbf42a0055a5328469e9115b600ee725775d2fbec77e25b140b55cebe773dbcae07af5e3238a674bd4960620ef18ec4168b02f63590fb97b44da78b2f7193082dc802bce35eb7d5674b39e394a6a841ce834ce681fef839a69a54de907c93854cff2fa968f1ec60b604e9c31cd862b2139af2408740d3dcf754006b2a3a2eaf3a567b8acf55d4fdab8c7fd21647919659e47c51525b432c23640d0fbe243496793b83720629aeba033ed19d42f208871c2acaf42db60c5d9992517a0089f5e48c20da6e2d5aadcf1a1a08b053b696921e1f7d9290b2d0304b65d78169f9b5bd788bb97d3aad3143a0a537655fcea061dfcf6d1fecd936c9993ffa97afcb5d360e672c6f3a5080ab7ced2d1876ad3f7114a2205717cd9d05849811a2c94153f7ac492572d18a32852671965d0a41ab2349ee2f8630d1eed7ffb6b8c7ebdc57594d6a83e8e896e4520ec7d8edda853057107a551c0b93ebbe7372e141983078a2fca83c3dedecb3ca3ee8d0b89f483c54d9a9ccce225388695cc8100cc71d40a55f385151e1428a026b766e48e40bec9186b066db7825d2fb011538dc3c6475c20678d43898e8f5cf7ef0119e9897f942befbf1864f4fef52cb860a2acc0dfb95eb2c58b0c65b691d6a1969aadcb6def4a036bd14aa52e4ca1f17adda0638d41b3176b47d921674a650fe1a4374df437f48ad43c081492429cff49c2ca28f574511c5b6520c90679a7855d877ac2edff59d487aeedbf45592f0f2728b1aad6969854a9f94bd867486535fc73a3bef20556749e21c691bd03b00b9594a13db82b176d95d290e437e1d6cae073872b8332a4f3de569f3a0a000d075bcc5f72caefb25e022b6ce288890dbf920f5927e380e3d4cde5d5f194c3c5597f7ada24377d3e98e5f2596bbccd894ca0901cd825693b549b9db3980bb07286e4969ce697ecedb2af22cd437db2be7af0ea57a49b903c6fc6ebe6f8d5728405c843af747062ad3c9d8b151ff65da87bde5ef0bc6ebf188372f74d65327e99340d7057c92e63c4bd1abb6f128c6e048a33c69b728f8a5b75fe308f831e20a8567a3dc9a868acd115dee4809e78ec45c936318578eac7d07032606ee085d14c0c5fc4fd0e81b63cdecf8ff28871da37e45aad7405ad74a00edf7794ce97b2e2536d19948c3b6f1fc758971bed2910f72327dc9f4f701b62e9b25c53d2f9ed510008aee8074868e0da083dded207133351dc4f1039a5263c1d37c72ed4bec02d18c4454fbf003b31435392de957c73b73cac020e285b1db06306a64bba7ee7c3c1f37989c79a45d1da9eca565d47357a9ebd752d397a59b2d2e01e9c6217a5ea2eac46c0afc161d3d946159ba7ea2eeab9f6880b63efb66afdd90ac7bcbf0143d68ac79467cd7a46dddcf564f7b12653b3cd078c594ceb45a7183057ef71a6d422a8094152b4435cee85ff5f6ba6cae96f79dc3619a8478f78cc144d5679e6d0e20e2aed9d819a544a297aa22cc363f30a93cecc6c83b15c12e3d588d313391fa1ff831b57cbdc2782cb7a0d94ddda78b3f9614cda87e1fbde1e8169abde3a07dffc8c01004f3c14d03c9f6de3849b8aac09b95dc560d53a58e1d2283cd117bd0038241b19902060217ed404e46a8c8cc2af2f2ff7191108543b76c23c86d57e4e47c18cd87502f6c368bc96b18a070db6a46a223669093e623c268715b6dfecad2da72551e74b70fc75755036f6e9e3bc02c9136258c7b82341fae77c64121f5db5509e0942492441ea8234f28918316eac91c189069008bdec0269493056c9f3790f36b6aefb623c21cd7d3815f07eb7f2bfe694a7fdf7cb581dd8bf9670d347a2611e0efff1cee8fb7122717e41563daade3f229c528dbc1917b2e8c93f53a4c439f9661f83b14efa01b4528ca6bef90d78ae8d4a8becea9dc96b2ee236b33d501fe087cd2dfeb3ce1db843ac73f45a968ec2f9b4523d2439a78a6c1e15b18265da96a22841a4d56a5c024b893f8ba02eb3ea48384a341f10dbfe4ec18ec1be977cdf3827534d6dec4fcc08b0a46dcc6da9b8b7c883b5ff10b5fed9667eb97d72a4074635a0787d9da6c9f65e8a8513ed2f863b648799ee6d34b4beb1a33e402133e060375b270cd350076758303bbe02e4815ec62bc574dc4972858be82e236736e36c039918e8e924fea4c18408e74e58a1a4b39d59efc28a6505d6c47481b478fe162ae10eec87bab1c03ce01a6b164cb1e2f23b053f98108144af43a7ad0a036fafa5aa0c3da5feccbfc0cfb66878857f7b4e337cdc6ee5e5571d94dbd8d699f7e26ff86175dcfa8e1f7e208507d539582acadbce36b5ff4def3c4edc1a67c204a3049bf7099daee9c8d703f1ad9d0071234c700acbb234cd40f8ef4a84085a5e13621c10b097bab1ce35ebaf98df02586500d6583839b2d80f8e8576d32efb7af51dd0565cf8c8859a232ddd4fc247c0c52e5a15b931aa09ed018b49d68f63210838be02b9abc30ab0dcf6918066123e7a2b94ace85dc00eb0e306812223f53573eae9e99c7cea0648b43710cc618c10420a74e067deb60b1ff9d021dd038610ec9ede405e812205063825341b84a3104b25ae5c70dfeb240b7a48722f3077a5d6a470b1a6ca5e9da0b7e0d214784b2915fd6ec6323b6b9e448fc29be40a03cf14ab809e814be1cb49d437599358506610d77b0f84929438faee3ad46f2c833aaaf151fc0d0d287209e01749cf5b22ace5d138b310c30f764290fd51efeb487995a23821f24667cf7d91f5f9b9862873784cbb3a5331e070260611357d8f88200dbc04d9afee458df7438135ac6ce55e99f9f2f140d69407579c62f100523bec27f1fc7464f64a6fe58b5d6977b1a868dcf1ce2c24d04d9ede7e2da45a63f76897196389d926095a97354827b60060e2248d292be1953a84124b01f0c6d0c64bea3d54e5e358092287466e4d4f075e6b78a521f380d47406d7614099d91240d284470e4a0ede5a87029be7c141565a86f948fe5a9adb75487d07cc19ef268a144a13dfa617fec094cf0db69b4fe39e313c6e3b96d1403ef6833ecf130f3d0f81ed28732ec0c59b1134c0f1ac91af310a5bb30c28705415e5198a1f665ce69264dd0437cfedcaf2bddd971337a687e5f46790bcd36502968a55f76819655f8832cb9124392f3f972c50919dd8ade248f2af3bb690426c39d5a8c4d3ccee870de5e4e238e48c97d8208d3c25b777ae1c56b79b3738ca30e28ef7f28e5458c3629a35cd0b50a63e97957a01b0f48f29049aac328f833e82f1b10c7182575396a362bddd9ff57899b3a850cf88e59bae79986b8477a22e3e3d9fe14bf9d489058222524614d48714e2edbdc83acb73dffaf98622e424caaabc9a2b4a01dcebd725bdb97b7dce5eacb7a1fa09f199144e30e7a5abbcecb07ada48e0b8b4e9f4ee9861cb1ae65b019cbdf674eaadcc4741bedbf6d31136da5c582aec015cf9371a17466b92751e82dc60d64411855167033518bace5544566a303d833eaee53e494571be2f9f2dfa8a1709a157d3a4e685db02d186dd0ce0116673e1792b92ecc01e4707f1b7fd12bf931c0c794bc2d8df088d66ae2d6ff3611b4b2fbc37eeaaf2283aa24e3e543fe3579988654b61335f1a27fe9f4c55caf1d94a53807e012c057ca4fa98b3780c8d67062ffc15980a5bdbbb570b79ecf1efc78c8cc13fbfbc411825d14f7b3c4ebef581810aed4bfcfb9307fa13774684caba053b0afd79f246ca3ec4712271707cdeee0cf4fa4335c0e83e2d865ff6944cc8dddd9796c94bed072858c3240c4528fd66ce6b2fe3a205314bd36ebfc0f62b1c81d3ce4ac2adf845f032609f506c720b213c9160dbeb6de08618e62d59b54220904e5e047cf1cfa9ba4749bbab9084f274a966f9201a748bfe97b8cc085cff897533e78c4306809c6523cb8e99d717045e23a4e85a98c74f1253e321a512677766a1f6a343da16c1fa2d5212c2488dbd0114946ebe7009a36167964ea7cab363bd1926626d70bf764e11c7a8cc35ddf9b718a9be7b8b3bc950701447f2f6c225cfef62934fe513985aa3439ed49d8c62b41170889d88e046b948bbda1315f8a2c0b34fde83ab5dc1d49203899420954125af2f270c3bcd1904c6112a292d9852e44cbf63d2605289ec6253d7156bd1315b4b9eb5928fe356eff3da2f336d594b150a5ef611f7d851b0eda41d270a285e5edb010a39de8327628e18a4d4154ea409d9346174d5e0f42ee8f6b561cd7d4cd993cd7f350894499a24686aaef1459b875d0cec5bfada01e1fc36bbf31c236efa47d45496a019c37537f5a0fce14850b4dc872c68b0b8894e96441d841938dea1ccb2300e20f5b462ce784141dd701d3c2ead0dc7c0cd15bcda24603f1dd4f6ec833008b6c964b752f88b81e8e6f6e5813db00b73f6ac9bd9f6633884464ccfc445aba38a7fc8ed158ec97a4ecffab215d2445ec37e2026b97082c11537c720fc9c3044d42d98ed9c491cf816d2751672d1e1e708cb61e9c639938f401dcd2c9d23134d798c176af07a75778ad6dc286ac9de03f93b6d4d6fa4344b31170e5eab85d615a961086b11485ca720463d3c5ce8670dde69194a68bb414123e73d3b8f5b514e2b3567191440bc7fe1d474966cc514753e20c598cee9156460d69ea317cc15612f8bbf697125693cd836ec98e42ad9d41c84dc4040e2e033307d5532117c61435270b5e659de66e9d9e5fe8b94b0528be621d63d836f773635fa9e4c9b51402b82e0d8cf445eb8051f2e35dd4f20f9be5936aa9dc13c490d6893ae24067300c3bbac7caee786a00d83f2b4e97b93f265ac962a5244450e27c8b8369566a3634c099bb9631cd91da558a1c64e6d05f6f2dfc2538bb7b68d5b66ae0e02ed833148c497bb595573ee126bc66927cbcccfa6bffc09a35d0ae202f212820d48946717f5a832e786b1d6251585cffd206f6a094054d1f31df7d618d648f949174875fd153d2ae65e595c9e452c0061a6f3ff5f8d6b66c26e52a3ba280e2b87b04b350c5289c00295c59337db8b1a96f36c56470c8594373485b2701efe8fdb8976dbd911b1ae9c3e1dada92775c5e03c612a07428023f063cc85d37e2ec9b40756810db88160740b83cdeed84aa3cbee9dcffbe481c927cfde7f47c8e13e6f266e868dddaf188c890497f086f3f7cc52af6f64cb2d583e1498583bf10d0d79fd53ea303f346ee6bcccb4ad5ca0f1dbe457a557b13ab67eef6f146a5c05697cedf0d194881c6e97ca3293187bbfadd6f533435cd0b0da6ac775c739dd0169e8c6f36b14fcff813484df607a4d4bd07b3f9d462895585c978ff3b0a5106624946760202cb570c6db74306df089f75fb27c17637aad394654acb40a027268bd522c73dbc7bdaa89ca8103d7dd67c64c6ba0de791a2a7ea7c8c5ed4508f17ab957dbb4b7c358d104565c4aaae27ce5e01cb3084be852ad7e53beafe8a8f711abb4a4bba9f8a1a1ccb1c587589aa9ca496ab16a6400dc4653ed6d370a81afe769fe73b846bfa814988088a029b6d9e63388640ba970758ab776070fc0fd695fe21153cf2e649ed7f1334945e7dd875e4281438fdb712dd34d50b2716ba76e65d3e205a20ae242108a6de5cdf9885e6292946dc239697e9196d19ef98ca4f13c854bcca3e5da6659b26a5b448544c50c6348d3c52df484c4d00c80a11f2a84718aab9d8f03d09a442c794fc3a4e36166140305c57b83e1534ed11cce256d67e5ce4bb5e33920d7fcf2dc10b856ce04d15705fce39a48f21a7a46b9942b872aceb1c9f9c6d69db1db502c2b84f4e270ba7189af52456ad0f0019773998ee8079dbc3c508ca8b6d1781e24dacc4feda7c06d12864748c4289404b7979672623d049da7af70e58da70e4026afc9b293b7ac66399ba123e9a87fdbec5de5b1a76451a161a55c93d23f274b2002bf25c5aeb54780756642c6085ddf8cba48a12368c59183b1a7a5e79f4bce3fa561795448cf43c22634f7b24ee9aeb2c090365165798cbe6d077291bbbd797d12a34d87451093db6359869f19c8f1efe90873a70378a8513bea8f03dad187fadb5fbd67d6059e4e2943654b0fe00adac9a4f16070c5c5e5d3ac696c1ba8401e12edc6907778f184076b069e76da3ec6204af626f8d6baaff69306a9b3fda6e36697570b4f813a51c20cc135d0f1c6edc468432d5ab9c1b2cc0914dc1b75bf128f7fc76934c1933076611ea51d6fd7e241f5ed85eb88c0ee970e3b3b8ad3ee32354c0ec9bfc8b4de2f2acfd42a044a4a8212e6cd36e8f6fe2850192e152328641bdf25524714b1bdfe683b0fc5ac7d42665ebea9962de586f0c0a4900e719184c8205ac011b28553a218681e8afa62037abbd63e5e6550ff18f964942b330ff04eb8aa11d438590946d2500b5678bb97a343c0f58eb4848fd8158a50bf46461265d2fadef96bdba34eb6d26a3c3fbc6c3bdf65407c5999250ba4b19727467eedc37860bda0802cbfae77aa36cbd59c8c1ce1fcc1a03ef05f820dae3e457b1ccc664b88c5cb032241abdd366adad2f1368ff8673c9e0ed0c56e67aaeb1dd5e4440b7277eb31a3476c6cadb4853dac3a6d132cf1d6ebb05bbb16a41b68f6d98e29dd5780d8d193e93da6b66d4d5910e20c89fc9aa3c0cc643382240367a13c84487b758ce7f34a4b242425025f2019ba54268f2296361b6168a11a9d5d5623fde18719128737ff8c4356e62d4bf2fc209fd806dddcd3c54ded69bd066b30e2fbf8f43dd4e654a21617e4fa130be32db3911b69f6f72d41b485dd8e26da648515b79056eb63816c2ba8ef55eac59e781abeb31bf05bf5315a99870f02aef4b3927695de64015dafaa072abb39e45827537bf5736987077c6bae317499aadf83b1704936b231c78ec20f7e04e5393daa8b3326c88730c82cb712557858de5ad41c25901a12388963b50e8e313d4f6884b2658d98af678979da68149e1d958c338fc9c4a5ccba5e5b3b20f500cfb86d59bde967d72826ac06236aaf97d0e4a87da0b6b04fa924e41505b1a003df2c72c9e6d542560b41d70234e07a1bcaef146a238f8dcfd92cb92bcc97c8bd3930d5df01ab740f47a0722162fbbb49a7b3cfb46790981f11f6643a9ed60cfff5294e9115c7d39b2159d1575b0155ae458b925a5320b8963e40815db05e2a8698f0401a0e01d7847967e220dc7120d4fa6642a714ff8b2ac734103820621de12b08060ecd6387200db36fffa6897823a2896247794ba9c6dc6dc5690ada1f10a141a9aaaf4520b50a5c4c34fc6596e002b93424e6dd709046db6a090519684c5d7faeb00f3d2f6ea81de377fd01c3bd7f6de5c5a35b85e3ad45a1f08dc5265f8e97446b0d13607fc0324bdb11b047f2cb429839a4e386278bdd3482930fdf6769432e7739b2817c8eb0dcbba59c7edfb2edc529d066f03b5775fdf3a1b4b4bd2242655e9e7f6f350801f5c699a508617eee1da8b8065fbacd44eb5b5369c2ce46ac0c8afc32a3b7bbc2cc0408175b5b23e5aa01b333bc563e256ed429cbdf35342d8c7139e2c033ad5362fa95a4fd12667ec4218a0aa7e502c0981a5b5fbc4b6f0e37544aa477e9e48a3058c63f6f105d3ef59d8d46f4bc6189e5dc5240e51a37d210ef0e7fe19f1ea1568afa5328cc03726123fb148b14bcc5c8dfa6f52090a933db5c6c62781f2d0a4353fab27c09289e458b0f14c861d6bd0507db755d873428ce24885840621f7d3e1fbdcb45d52666ca5193e5f9e7813ccac6878fb55d3e28a597e181dadce54ba9e57a55002e38bcb875fe6fe23cd074945b43cd8d4abe496e2c98dd5d71cf3c0b224eb0021a04a18b84aa2e0c626f9bc4a9d6eee25974a038a1e845d38b1fcd364e1f5cb32063b558201443cc57974930e831283607fb5111d3b6a1781ae52b92df3d711b1e7db5011afb28b16f38bd04f45709db8786565dc10bb9687b169bb1140175dd8664aa78e27c17a48e8ecf37a20555a9623c5232f0a4c046252886de7f4e124fe952426b5c218f38e25a46e1c1e97d7f11a9c26084da1da511d266c485610378c88454d449abd109aad88169a17a347e25214991bf02589b10544a578e01fd0c4b16bb70ce4f51c16ec1b463ded13fe8d1bb3d65dd11a851483d50f06cd655ea5b9c031673a01428bd7961a27c107592b6d946d6aa55b1e54254277e4c4569accc0b71dc48750fff160b8688fb32a134b7fc31ef73c28c57d75894cc8baa784c2514e4762e8a9e838001ec937ae24c5046a1615127548a1d1bd2f76b672f26c1a6d53af2f88f054b02a9edcc38e1d6d7115f4ea9f705d882a633e8b946fe9ed2260dc60377759c22d928214f593cbf5950ddae224265839f1c9fa453931bd19095f71e78cf3898b00c5acb745e153ccb1314bf473ce0f3b7da17205b3910a5068362e9e4be69785a7c5fa81c69dee8af7488c0ab0667d28b25aaeff4ccd51fa16946286ac9ba9bc0e9ab017a9f98806e78703da76553b7fa630e9788a5751a5271d0c5b5f7a50318f0858ac131fae951049fbdeb6a5df1625833f3d5cedb8c8d53dd8179fafdeff5da0d13acb4a8b196d6ed9ae162bf21e0bd7cc35d902db3690023b7f34c03c79dc1a6e0936727bb0d2c85ea063a528f0e6e9b594dee15bc46a27122ee5012faadab3c1675d8c58383e0f68a15d765ac8697e276ce2fb45cb3e12eb90cf363d8308c5ffd72514f10ada64bd6955fb0bc857e0067f2fe921479d11c177cd6f4f47a9926173fb25e53f8d1c87880e9c6e0558beafb9e2b094582b2389dbab4dea799d11800c8eef8202809ceb056b3e4e64984ed4d2795bcafe4a3206402f3a09a4a58f5e9f7b2ee9dbea915a2e9b35f027e1604093d9f9d2ce91a2fa957678576cbff5ebae14c9f2801084cfd79e7fa943a429290104f2a89b6a90164a83468ee00a5deb2b8bfeff53f66b9e43b6c0fd5ca803e788ff3b68dcfb45ba03ba6745e55cfbf6941554f43d2ca07d914ddae44aa02c431de24c70837ff09a6f492c61b45382002d0235ec91830c0c1e2c72ec30695076ee6aa381e9ad19df013960bf6ce0ce15c34445d62c632e1c7ef5992cef5f5924d541d9a829d4bfc29b87c684dcac8997efc96c1ca90005437d0c19fe91eb68203b39abd1921463df392b29d629f69f7fa22700c167c0e616ac14ea90199ca0d6b080571a5384e544782e6725b82008e6e9f65c24e5df5800251016f474d83df9d7027a853bece61a00bc063c334d11664fa748183c2bead8b429a8eee8d44c9d9388be20e5a5173196bfb4d20e9831652b252f1bbd622f56a1d1b6d17b14f3af7293231cfffa4d71703f9deffc0733c8d480937f91a9fc5115aaa7ac48f73b7d2b212dee620ee37e1c2f26a0e17dd08e399404d71541450c71fa3a0a0e53f888bd3ab73200fa64339415e24b7c1f685c991ac4bc6c4024bbb8d1493a66581a5afb82fc5c4cc5f4aaa5e9d13d32b21689ca9d4251b4d31a3419248505dff2fa3055ba7070128f4db4c06cab481fa7318e3addf26f864cd5be9ccf89c97eb274c5e49466f4f8d541beaabfcf052640c043cd38cb053f921b4585c1d5711778e22fd9b2b91f1e4ab550e44b740fb2e1712f7e62cba8a2a201e5d03ec2d1bc14253d6ef5b306b13a187f176d0fbd8d23d69e3f1cfef19af98299e97aa3a136e8b869fe4c6f79b262e8901ac9b25c10d7d7b562642f9c6147cc3ae4f6812e5b6bf01e7408538f71785d90c9baadbefc790f2512ab2828f7209877f51b1c840912886a1b53cb4411306f495641efc300110bdb2e0648d5c1612dabc67380d51037e53806026ea0019dcb48e561c28fcfb720a53c322614333cd90b9fae996bc90ed109bf5c7c71c77877442e7234db143152210070c1c32352ef4ad14fee161031ea980ab546718adb3e7563f5a66ffb96daec05030bf42389b9ec1b1adb8a89a68859825b9532cda3a3b89468ed355092daec61f74a857d0edfa96e92bd7ce166ac7d3159af8818a4649cd0a3fd5f1a9c3566d04e162f6ee6937777809d6289fff03663cd06d5294985717926c96795b0ed8473934c88aec913c503b6bfa0667e873e6501f9692747b419a5eea92bfc8c8b39743717cbed578d6fcf8f645ddcbbcb2656afd6516a39f04e6dcbb83c240c4485ab072f478dcdb1f15f4b7e9057d66f63e2e161175d4940f99fa27529e9899feccfcdf7af9d56a97de3af313087f6aab7ba6d447837ffb7f83eb9311cc719a327d8af73f35b946f5d6754ea4b05ed84a3c50b424debbe75ed92dbe6e18210eb8896565267233995b8be553aff520db08a614a01971a75a2320c3f1c949f29488474237c3a2e09ce5dbd905f350d6a601d8c3859f69e4ec6092c578425c7593dd7021d8ebd404c1f1a8888de89b1e03eeeaf6158b4fd16b8436d106676bb4d9a3baf6202461a5db5ed59c0f348712024e18a1683f1413b53c4cbaaf97795c3876985db6d9e6ba60883363a7efc0b8cd54e1469a06b9cbe80b71e4c2cbc5cc50c5016f5cc2ee022590f14eb6eaa9f80df2f1409f44efb9af2173d28f07fec0169f4025e8176bd71331f818840ff5bbaddb23cc98ea0f70a1571a335b8c690d89c68caa3dc0cca61d26bd41ec0d017f9e38fa4d33601b82a2c78eb5decf885dcad80127e7bbf12a53cfccb19b854c9edbec7e905bea1545763192409959f4bf3e6c31b3f7418f560d18ae50c9601b02207e1940c3046b53973affc39da1c958231d7d63d1e709b2bc042b94c8cda50d2f9f44d940e1331191b2961882ca8e5ecfa9615a6321d4dc2bde76e537965de02bfcd02efec248114ef7177923ef5e93678a29c798d9aae741a178696cf4755856f185d5608472bf1c5ac863ec72cb9ed743835fde9e302595465ed9e8ea1bd6c6c8d04e826f0bc1cccd5e60300ac63ab1516bfcf9658cba12c1388591ab4316a7377caf8efd8445c3de545c5d940a8d22eb109a3d496d4a1463ee16c77d3a71c7a29fc4dd3cfb3507dff2731c9d5aeefd7fbc59e780a78731029e9e7be423aaf52001de1dc09a97bfa1003df656d0ccb5f26d5a58367927506771a05cbb405661eacac252a724cfe02413c8ce7d1636517ac61f4ccd5738029e9f2319c0bd182605a385c5d90686379ebdcbb6689ed2521f0884d5b935854fd09d84ddf20d8d8c960594cae779166f80cb4c6173bff4396cf87fe1452300dc1acd2bf82989b019a0381bf0433d49f573ff631b918cd7fea960e0d34f6b6468ca553a0b96c543177119a580f3c0e28c885284007696121af8423c6b8731c07b8d709226fefe9186d103bcb762bf224c217b41f94b57ea02711f480fee7a06ccbbf0633c1a7b98a3c73dafe2541ff568f155aa17a0376e8021d9704b344c7d136a32a6a77090482fc416131047c14d6b7826334d6482660f753c13e4eadd547bcfb55ff8791f87a4e588b4b6eca9e92c781d422d936575bb720bb76b3475f325a2f2f4b04ab6d2192a953bd1324a0052d9f5d9b8e80bba628020c29658e94182e1a2dc511f19a417adb1d990247b9986c5b7d4e11a0f337d4797c015711c199fa7245cf867ec5d9453ac33b658f71701106f1dc2d5a3db6c9848cac41f6ae97c455c7eb9c9948798026b3a59ddaa29d7c8527babc0f59f8d28232987a95ac00341e2b8991a358d46acce96a10cca006a3a1f0738940864497d9d572d319b10444284d3814535f7f0c8128ec14f2381cee57ec75b92eab03e3505b58bcd21159b25953691935e0dbd4db0504f05ac54ab3ed40279b6cc91721ea65fa6fb3dae288f3db7be70bafc1e69bc91eb5c6a40e7b9d5198ce12aab9b062b939f76fc18fc7ee5c72c7b177e7e20ff4908782660716b6aa6bb8a8a59faf874d8f8ab04db10c7b71192e9cc4b8beffcc9c84d7640a471b9be107a29059c6793bb5f4028fd4fc0634734122ce2d8d4a22c195d6f4ab80eeb816a427d203b54a56ef800dd2c156d0178ccd7b4594f7f366cd6877aaa6b88b899bacc9b09cfe712225164d444011e93294b45138ded230a7d48e4f713de6835b36eb8993c2e3e3b1db5d5136409ba699e21cc0b25383ca694d77e750dd2e460539cf81ab0a1f574e44672f5d54178395fa6c555957bad489a1028d1923c389737d1333473610a2a1bacaff6f479ccc4665860459d8e40e6a59275047af109ffc7f10d4a9ed30081e3941ced2b2234cf66311963ddab6602ec6d357fb9b4e3a8683970f706650932026301c48e6c5ed54fbe64453be91584bfbe1a6beaa0eb197959d1bd5b4fd06581c85c96126084edd844a4ab9c2fcdc7c746d9563e65158b0ad42487a828334d677fe02126f88fd70b5b0a71678ede08c879a0ca282e902ee4ec783774b516d372c2b78c3eaf6c7f4c28d26f9744938b58c3cddb6e1ae8860ed61f85ad09b316e593ca9bafa408262e0024b4605ccbf80cf616285b504267af6e6c48344d41ad30f43b8ab6c80d3a1446025358b93884b53c7a7f09b5d15b271449ce5922b714fbabb40cfafdec68eacf287ec34d7533f28c7e737472319a4361d216ddf03b160e49f35a7cd7da2a7da6d8e2a61d8a24bb4e3e983cc1276f4e64f733cb71cf810dd75d3cdd2eb389c0849bf68025b5a4a0fcbf0ccd5bf05525e574c3fe4b5c6b079f44c809ff020dc03c192b85bab1debed9c9c1a572a801c31ec526246b2474b7d113e49c756343d75527d07bcec7d2fa50868484b15a4ed095bd173bfbc308ff5f18a2b8e3f2e45951af28621d0e189efe9bd7c413fb6a557389cfccc4fce35ab9574343c2d87b23eab849b628b75c7f6c731407482e3363fbf924a4faafd1cec0de9f33a895a9b3447d08b3d381e2a4762acdecb11b0cb7a1a79e936aff69802a29ab241137410a6781681eabe59e09642f29f40e5a3cbb14083480bbbc6ebe7a26e0486ea71b47900e43ca92fad6384cce3b4dd28f470c28725de0977039ca8f98d857eba64d5761eddcbecbee31b970a907c9c374efc22b33e09497bcdca558ca32f46beb14d2fd6af578204b8b34f54fb8d8dceb4ea141d7320930d33e00f1bd117f90307aec0fffc9459fc92b3fd6045541a4ee3d0282817a015e2c31641f77d1e6d2f8fc00bef8f5ee49d25d81f01d29487172c9a86c340013eec8b91da28e398c79408d4713d733056e595fbde7da88f83c03ddf746a678c1f35a5a62194575147eece52a852dee343d4e5ff804c5b9ccc57d010aca90b4f13eddb782ee3d62978f041ae647f17c05afb220fde0237204b059002327865a34e17ec00dec312951282b2fcf77f800e09be2b4bc006e305eed28537fb7b355898e02c27fb18968cded879698a062a3440937ec873dbec6aab0afdab01ceeeb329c78ee573c991fa14b4da96a3f0d246d11a25a091d7c3f7532259dec3c1c0ee034aaecb35ee8d80228a00df71c814c45c0e077a037f3c66fc53e36aedd11f0e25b1b28562627e7fba6cc684c134d34c6d98a3ecaec05b8aff55127191defa0670a6c6b60d97fb99aab3ebf0cede6f214df614efc4a89c74bc796bacae420624eb03f81331f6591c56fa3ec6d9e91e22588dd7965b45db24fa505baea7d87a963e22571a572784f6b62ffae0c46146132e383cfd06647a1df845c99d3823295c95fe682c6c1e0bcfd9c657ad77dadf3bcd6a89c6942e8e0c089432a25ed89e3f2c87a9577484058e6f1fb8cc6b673f5a0f6390e7edf3b57e7683e9e6597bdd9755d5590d0320e13fbb7fe03d4488aaab04ad115d64474d1d01681df53411eb3c25b660bca1a094576595b8aa349790489427f7bb0fdf722d98a6743c9bccc6d7cb6f461f70ef9d7230ad594f483d81a12ba0bbb28b6d88cd2b592a9a39409b8bf5fd6a1aa5cbda583843b5123b7a6957ee73f42193143b01256d426b5bb0883dae2311689c48cbe4d731b33f783b9f60f81bb86c9a4db9d52782df8f95a7e581987aba2585d189094ad9c6c1921399da3e13d1db59873c5e4d6a9af98796a7f8d8b3c67f8c1cdf0fad036171781cb45dd53ca7fb674c02f3dee9785ac92268abd55f3c4a7f238e479bcccb7cf2e160626ae641e3c249aec9daa3761b9e24d7180d14024d44a0f60550a1ef8e72a452c716329d848041667e6ca1a529499da910d76e7aeac8eaf01ead7e3d4432a41fcf32a3b556562658e5679d24feb6152af16973ae702ed867c1acb38f16954833605ae117bbfbdc7ad5d9ddfc344b1e180eb20d1e5dc4090368ae8eb8a554549b9f56e2d0f6cc702ca79e8700ccb813270e45732e65f1f2935baa483f98955e27622b6b48d3c31f73f156402c9e0a2090b5ee8daca0c5ad2c10862caae573d6acee22e76f4ff54fbbd4ef0e84da3ac115109c67281e65964a783ab173ae7c2e1136fcdb873b8b7e0eb18aa4c7f9a3ec6d6a2b33982463556582bf690748814be2c0a9ae7a8b23d502a00dfd0265865217810513915355299ff786844312cf716460f445b405333a210e53b505a262b1735c73a7d762e765fe3cded4caaa1b56d1e9cb6fff5d78035acae24741f56d326736b1228f855fa8943da99bf2cff2048c5fe71e904fa8215d691aa231c23bb755399b24116627f223039aa70290dce9035e996f54b8458ceee0d22604ef1dca6b2df146224a4f2262d90371c1fbb6c36d90e02a9ffa7473a5ef8594f938dc6717b7432ba00bcd1bc8acdd41419c6db0540a019ca74e54e691846105b9e3f2149e5901fe7327d0b01b36a08ada8a17c1e02180142c4931ac0407f1a07b4007a13ae129198c1ddf7caa950e139792314a37cf49cdf579e3264eacd1295f3de95b1752874d5a5557c0aa8629c4a6ef584db278b5ceb27c2df4daf2a204a5c5628a990534c90016eeafc43a02a3790e2bc2e46299207142dd0b105146f3a88c31d5d0a8d81c11bbf4e549ae860065b27c52b1b7229542f13a0d8726d80e69f69a6983c8ed9b2d56bde7a7819795c6ca53d896044accb8cd34f5ae8b57c3e756d0e8f32af851e4e4eebc24a54af0154f77f4bdb70b50bc7d9e7bcd5feeaafecd5181ed9db17a63fbba37eb6dc25420526fe5cd25a68703e8c3aa3cce54dcc27cc5cbeefc161d2e1586587c313b05ee9b3a9e769fd7b5ff690dac37e031ae702038432df8c5a6379969aa556a8f214f981f8eeaa5690e6c21d04f9cb17756dbe7cb5038a16662e388597ea881382374ca4a8b9681b075bd45e9c10caf6daff9fdf5b1090ebe41a40ffad81bb9ea18471a48c6fe18dfbc620c388ccd5c89f24c4e9da372e6b8a67b50d0abe3dbd6f6815e70ab9822f66daa4b7c0bb590c0326a4eee93bc7ccbff0ea3e7563256e5e149db7bfd109918ce075018678ed9956898165f90aabdbc26ba75dc72dd6971874b2177ae8e10c816f606011438e868b0c42212310ed7bff8db06b0a94601c2af8a6a7a35859e74f9cf1f803d7453ab546cb842d46775edaefe076f0e19165a03190dcb390163cec362229ed20fbf83048684b17358fc50df8c15c6b0d0d6d40f65e60f594833c2f94fd46af9acde41e4eddd84b2fc71b09f5a67e878109d8afe39a1db2e6ff39c5b6d298d9d1c78ad65272e701078b9cb130ed271b0a998cd9929e20ccb262970cafa0f2cc44d33cf554497a4a44a5e4516e12a41b142d7d327c1e67e2d3a627c789ba45c2e3d05b9b96a1fb542bfb78a2bb225db271a0c68a256e4085f253b57e79bc4afd567b8afcad749fd5be5ec691881b14bbdc67c0e8d5ee312b8091be7f7a30463c5e929d315601a2c922904da7da21874f62133c592ea04c2fab08637cdde41425c87196f91c588c5d3694a27a35f99dfb605b3798f982eb6d5fab092be0aa2e33f31b451623ae913fc5df2d85df06745e333d7936062e4cc3761289b9753b4bd07c9887a5d90f9a9bb8a4427b2e734862f7d3c9eb0ed9950ec41cf84748e69ae37b2188cc27cd4f72e420f63d2dcde4cf1468e7f4768fe9a463dcaf35c1ffe1b2a25490c95c8a82b62f77277c7c966850a3dfa3ac02a43d04311e40e32c30b9e3c76fe3c7550b4b77cf134b91f4c724de5aa04e6910672b66c814977650bf16d383012018b2c4157f2da58c764b3393d136f54db807c359b6b1781c2d444f10d0f930793942cbbb7d513f33dead3be2fc3da11ef18d9a402a7b7d26a647d585e719e588285fdbc3d3c28a65a4d3461bb176a2842bed20cb0b6377de64b16ece3887b1d29a64a33f6b47ee059ac348f3f3420a7aa0ed59b8742a4bddc194e498b72c5520a1e0fd6dd2a871de1b4c132d5f8eca926448074b13fa0d22870de4be5c8785a2b705e5a2dabc68a06d875525b39ae8f892257bc9f4a35ed721ca4657f26efdd534e6574ae5a375d7259be4ec938e1c3b63e31197e834e770808a7dbac247d202c8fc198a27ca5d22eb408067e697ddd3d32eb95c8c611a30eae71de6f4634f32ed5d186ad1ea79d944f258527d33a308393741c462bce3daf3106d0750f5b567f90acfb6346344919c01fb4b7e33b1f8b5c17eb0f17c877106fa1f82853a151e728b3bc827ba7c528526b57196591e3798566c5ee57276190dc7266f143a59d3a6d557c39346ee96f0e9febe2273eaaa38857adac6b560b32c16a34a2c728159ca9b3e431b91255f9d5e856f300fc5831dc9414370a55f6cadc95dc6138a3369b6b59d23e0dd9e553df5f45c8e2e690d5b8fcb8211d45bbf00dbc2ab4b2e6d7d7b977b075b5f249701ddf64067fd8fc91a2e39965d0a9f479630f33fe6301604bcf1027c8d58226d45d7ec46eee79e21a798410031c6e9e6827610e3eaa37e0e0e07ee9c495e8c6160c3fc2b59901e1404cdbe0c77eccefd0dd78a697855d167a0be87bd999d0e720d975b1076a5aed85f65d854ecdf204a4731557066e5404749765df0e15b9cddf94b31e8692ef9aeb8b7a23824d22670d3237a0cadd4003b0d67edfae026f643714363c9df5cfea18f3dfc363c69b9feb4aa7adf311407607f33d50b39e4bc23cd4af1d5efc98b5ac4f0ce19d4c5ed72cc5d388275a3742764be1774cb8cc6ba0984bcf9b38622029033b2f8c1aabc916ed0063344393be47c0cfa798326cebbbc3ad24b22e691ff021f63f2d5c6440da3b03a2f5d32918314df57c52c7ecd4a4011d32aa09dce64f54440c2159615fd7c13f3af5e405ec3bf0cda3acdfb48efd22d2c2d9c0bb6d0c339f222252f82cf6794b8e91f6b49c812ba954ab7a69ce553f803867174cd465046fc020a791ac75a1e0952a576904c7e4833d98452bf99b8875f600d7e5f9e72d1b54e9136116345fdf345411c13a8d265a94f4ae241b81d385f29fcd181b67e13c8f356209ac1f27a177138161f69ac8a4a09444245ff00a4cd7463be4e14370d06b8c9f439cac130799ea6b050714eab03a6e0262478e1b0887779fcca87b15ec67ce0efaf6b4989a040cf53c7e2419c53def330958a9168f2831795911386a31b6ccdb9a67a472262fe168f33f5de8191146a02dbddadacc9f58cf46bda169190cde44909d48d78f7345d10697d738e8c5cc8f35979e7a25d60ad8069d2e434950107cccf010f53af886f7dcd4b12431cd66adb6ba97d8ad9f383944414c89689abcb6bdace401adb9f209254aa3ab24abfc153845bd9d73deee108444f79cb853fe4e4c981b046da8e779db9f1b3fd4685d7bc1ab1e134323c71329ed3aca3eb0e7a07fbc975b4375e769de81a8aa4cfe79c04f531f9657a61f23d6a53837a25407e56fabda0c480be22914a29ec690cc136d93ca1edd66558329aee6f8a403605d3848ad97b6445ae047f7172862920b66de2fa11ab0554b26a8fb2c10aa4993f7a6abb852701b35e280132150c7e6d12d6ba41fd883639dbcb9dd7db7d880dc3ae23acaa130bb4ad6cde7769a6ef8da291898a5a62a6a23e3ebb64aee8fc7b58890ea85ba028b6ac8da0c643f800e3a20e026627435c96f425b0ca4c9698b6ff8639f489df8a510647399813db8aa1fd45941b47ae79072c0a9416224498acd52e089334ecc4acd472a1aebf58e016c355c1fa7279b15e6f64967c415d68d9db001ece8d2c4519141507d9d3d254cfe23404aaa600216991f9fca2a2f10292d8ba8d44bf7da9b065340fe45bdbf2cb09dde24df06ad31061d59f406b3136a4bf4aa8d92ae0cd08ecc5fcf0b6de5702165678ac1e42c412975f8038f4ac390f54d7267ec7dee578e0bca171a5e668c72e1d253c432626ee6b25835076311ef2e107f6a77b99d71d7cead692324ecde1241ae1fb8ec9f3aad452e8db1d27e05134d97aad091d2d802db941fe01a49622904f5a88b49222d8fda5bcbd9ec061bedfc2dfa013e84a0d00fe30ad797ac245cf1a45685f169e53c16df91005b842f1ac26c6c48ecffba19a197c16d5fb60ef8e86a190f8bedf6abbc983890becffdfb6d43fea705a8a688a013b117ab8411a9903bb34c457dfe5aa0f7662cbb89c7bfe46f73501ec180f91f5013d1f5767e0e90c1357be8537ecfb8394fdf76b8d7937c17ac0fff0722caa7453eb669398154f1357bd940b7a288a717763f7393db1168503b6a7bc1259f276e0390b7ca78e9e0d137ff228ac237882dc654f082172f81c4ec668da273c0db5046739964eb077b85ddf699fc8f2c520d221e8afaff53fc2f32a68bd642b82b80c9aa90c444ee94303e4ef26a79a1ad2672e5f22f1139ab3b0223345f96495ee34f6de591924674b02cdd5a3c56d8b1c0242717da2b56e23379a5ceabd84e2116cd95e3c954e07ac4128b5e05062d39333d9a5eb0161546329a4a3e6f9f9205466c87b1ef5e651a47793fc2b6a1c90b8faf1998000cc365af981f4cee82e290dd64214b98658606b678f5882b4a5b1850a6b19c72ffb2cf5de348f0167b9527ec388ac41ea24aea10aca68fb3257212eb781053ae9cd445b5606d0106fa9ccc0d5fc1bbb4d48904309123e124a74c8f3bde28a8671ef3f9559882f57cc5077c241c63d5cf0ed69763c1c5c317904075eaea78b5679ce566d107d8c2e5959ffe4002299378fbcf36a05c1c93664247c0c1d3d46f50dadaa18dd8bbf5636b8940504d50ffcb22b151667ceb9e55db5bd7885f64abe7f98ddfa7df6f24434e13bb92b3edd01d4dac205bf8754249e780cee8785674e339b530b4ef31d7c449813a4288e21be213210794f25584a599b0af73ac80973fa138d47a8cd1ed1990a7bc7d989512c24250bca3f228d2bcb579abf56039879ffd025695c2d9533f7a497075d8af49c039dd52dec3c89a24f852717665ae9dfbbc9aab24be8b19efada68959a484e51074def600711ab28616b8cfe71e2d1e2bde393a9e245fc5329ebcf66f38b5a978bfd8b660b719f9cd24c76c6e8f473473ba2c8786d513f5c0cc79989ac05b0d1840114d4868edb64d63c228b84c007d77a9e59f25368564ef4c8fbabd5fedaa02a35259ecc2149088a8680c90938e9609f543a93cb594a352d70cf2c18da1c0661553fe096915f8bce143c9c39c1c2e0214857ac39866a07506379346b0c15499c843f937173596ccd571effe47f2e5cd1622c22de53ce1e4159f0c14f04cb9cdfef3a7273e7717c2f9c1e83f587dca1b69adaebe6926e78413d7780850c8d62834227ec36a0f9851fdb75f33abdb73d151a3f7b5705169376d599dea90fb425f5d7fecf00cb7e2d7f56aa75fdc0d0292fe6bcbf682012984f112503d36219e089fae2410334e5560a6ad4e304c9b2269cb27271df211c76ca4e454986c81ad33b4b115c654c09eccf861b0b2c113bc7a5f1a3e7dbb48373948c4ef859cd26e3e08b8095b0f72f38603e2307e92a5aacf2300e4ce5f54bbdab6b66867ba3335655ae089f4063176743d0c2b6669b3732309ecf277a6a3c239b0810ef1d941efb86b4ec2511cdee894adae2ff1ad2e6d2ecc18bb0dd178d3066061bc5d8930249729abf0711a6345fd90797464870ce1cae8b3fc581bcd598e22975f72ccd3b02eb355303d5d5026454f326b6926d7c6afe86bf0e4c2cef2712976d7ee9a825e1210d02f049805d0f688859b22b78fc85754fefbeb44ada04bcda4de660a933450fa32a1d0af5bdd038ae510ec3bbd3056daea7f1fa91e6175379ff660c9c8adaf6026241af2cc439bc681cd2ef21399862212c016f5a24a6bc42b5e2de9828a0152f57b2a09ef30ef061f42ad128a1252077933dc863ff3398727a6d7887ffc5c578dbcac21df8b76a5418ae39d97c30741c47fdc1f05eccbc350fc78a4bf7826eb5fab0ab908f9435ecfd9e5af14745f841f1b1852a8a818dff4b3a778c3a36ec4c90e0c22cf88eb0e932dcd350df521a338635efcf081e3fde66957e6c86516f8db32972a22ea2a192a7e5c509b5668341829d27efe17f5c054bfcc2211c6b293bd6eb810364023187834eb2103329c1f60a821e32fc601d0baf916578e58757cff52a1b1011a5628e32fb10090619e10bb562b93633aabc2ef02b019b8e947adcde579301ef5edccf0b46a2d8f5f28c996b57293125652f626e168e601272789ee27f052f500eb567abf7e6e72cd651546e910cce5f6426ac55aa79c5a3872c20512c0bd7e8c2b0366d815457cea18dad41ad009f55d791e3715ad0cf4e239bfecf5bed32a8b4f0544f18f4fe7ec07f17aab227d965008f531835d90892a7218f12476443d31e44a9ac222db531164bd966500f2ee92cc65f5dbb00f74e9104186ca3cfc3b06ad947d373d0654df7f4febc6dac940aa4b306b70d23591ccc26bd052e8bcd70e0516ae1606f5c0779f3fb510c6704adec31de664d4db9f2a49323304a2b9ae212f1efed8a3825d07de5b05e55c626ff4d5a50160f26e96f1ab3564160c57a25b5413c12a98392c35fd2807990a9762821d099a01da39a5818630c15dfcdabb855159801966a88d3f4149a087a7be63e84695f9a7657f64d940dc3d23d06c9ccaed883d257fd77f9054ae11c8cda7c98ac3988ba1d10ef6c363a9ff2c21ab72c78bc56850ec2b0f5048f64c350f28416d34153bcb7f6c12029e0f073c90a9eed2d7cc466bd5e3e6393d00ced3b313f013f00f8d7ff129e6360ac340163091344e40c7cb99d65910290ad8c384b9e4b00686afb049fa26e7c70fd55c2e067d3aba5a5e3f3c380eef905eae619c1868ffaf0b115ae9e59bf2041528c044aea7c3ee7f8d946a2e894f5e9767c468bdbd57aaceed893384ce684ded38820a36fcac9a0aa1051f46f140cbc9bef89096c9846aa0863b40631e78da202acdbc93f59a38187f17b3031acb86b9afe89547a8ea8123c1a29f5323bf87f479c06882b70b1a37cbec7d3ed4c6d51af1380fb6b2ed21932faca3df37ba638a7dbb3e6001bc6472bb72120a92cd04dc75a08a697518a4112b0ae2becc8f6112c852338bae55870f0ec57fd0738164de038a415911bf25baea71d2eda377757f08058a77a436c74ea9023bd1d986a673c8ca3ed1b2adc16e6bdaf4cec097aae933f71f326c79a3c5d9a3b9b91005a95c079bd1ea63176ab1a612ed14af13f8e2586ebd81b53015e25d2cc6d2f34172f82493cbec53202d8dbe0797e05bd30759b3aead8bf53c7d9863200bfe9d2657069f67827b1a798d2e4685bf245275e3265fe70e80bd31769d8bd4091bf453616fe99cf0193e50dc7920a3c6cad426a25e511257fc6397ad599e5e865521a4703f64c4417ef3cbcad1965f73765be8dc1bf315ffdfc59e1b6b1679a2a42b8ecdce096d6be1a1182014d3f8c863d5865a6b0421bca0ff2bbbe8897a591901f3d0a766f2b6265e6597f371dbd3167ba36f596ca68e3a15a517545e329a67b795467b2ccedfd20c4606c74ca93641606d7fc15e6f0c0ee4a5e14714f85b2f46dc0ae6adcead53e0469c069320fc916a012f70e0216da3ebdcf502498ae33799a3736c26e67e54aa64ca6cf3fbb9175e32677552a1bb55d804bede57089960cf27bde5bc91a336fe8cdcf445dac16b9296e799b29dedc8c455b32a99809a03084478e953de4f5d2d84167b8738882b78d39eb1e4f8f5e248635e3b35544e4341a857277d6b49ec36d770ac140c9a3921f3853c5a6253291f277cff49daa242a5ca3842f91e0601858ef89f05a07906cee52a8c0f0c3dac9b1b91f4cd71eb0ac067a59227eaf4c7582a5dc707859cc2a0c779bd6440453d6b881d35f051f684801bf7bc1613a41749a6a626b9e9f90fbab6615d0fbb651acff2e3766758080befcab7369011c1f34a13916c0d7393c6225454c723b37cf7a14d7a55c48b0141a4d6eb20be73e8436933278d73914bd0abd323a6defd9512107c4550aeee7235f8f561843fc0cca37836852c59842a68ac580d8dfec96d35469629f7015472c237870976d3246fe3a157cc6dfb02ceb8202e43ae1b2020ebe021004c07e3bf0ebf263974b8fb88849d8050b221c0c773c00934dcf8dd59d8a0d811055a2ab718cc3e878485eec175af874379f42ce3122d2603244cb821533e765fb2af0d89d4029ad8f88e68987e98cd4dfdae901e3470d063bee3fd588535d0db32364dd04b6a92e9e68de87db53dc65316be8b752dae77e43c555c0aab1fe30da29d867b75a50144cd84bf0faf76663ca2dcf5b07b185b768c0ef0eef1e9172bda7e3e96c40ce3d2bc37cb6f522a23ca9c410d891218ee2713114ba1f036dfc7ce2c52156b8398af9a6f5b951361199fe28d8e986cbd2e9bfaf678378dcecbfea56a0a1fcd8968d542a2e4f8029aa4e7d630f262082ed7bd1afc84bab6edb5135d81b74dadb094ab09b0460d2edd1944fda6a680751f257119e15e802d246821e22c0451f7ef04f350269516e93db8ef865d425d9f0ea6f41f0b0697cdb34e12022431cf2974c044e7dcc8d9932f7b191de2a88e3c8fd33828764d23110b24302d40c91546eff7c0aebe3f43cc511b3cc3a595201c6464b2312db155101250a2bbbfa04b5e40f764b9e89869063bf536941b47de81f31f5c98af286b3162a97a3e1c3117e95feddfdbee70bc1246e13235ac9602617ad5791e80b4a7411a45035cefe4bd358c0ecaaedc5d1138dbbb947a1707739bec210766555d2bac9b3cb02c9d7245bca6c74dc6cbc0b44f6f83e03f4fa618ad2a8a36dab051856ad809f8ea16960973513c67d6470aa1d95fb29085f341c77aec78a5141bc72733ca7b52f1f0be78a977b7d5d4ee8d6263e19b794696e976d8ec92a33d1ce3ea56ba5accc5ad2f2389f65b76e0c29257643cf05bc7d1e8c61ebb1f53bcff96b47a061b4ff61bde763cdf2d69387bff823b8b42287a8dca8738866bb7bafa9e417ae123522b92666f83b837500d81cafd030370c327d9b4b2cd418c68fe87636d1607dceca6181b88e8b9a2599b09ecf6a6cd18a33a83d9fd49895d5daa78586574b66f412c31d495ff335d71729465897f70012eb994c6b2d7aa495a1ba00eb55c6478da3b3257b5b404afbcb95d721bcd9bea5a8c348d37cc4d45a4bfeab16fa529486241d5d25ebb913d01d6a5c432fcfce06b4f21bcf0e4182579cc29109ea563973d109f88c786bee6cd997c04241565c82360df29ca214bfd6954d50604f01fd4a7827d5585aeaface61f6b65786eaabc2a27f1b6e544e521e15b90a5c326e3472884193d415ac667ae827a63150b576057157d3785cf02f8054c74c46e0f746f705827f63bea68e64020c931a01645b088e4e8899876061c83a7a7107f9507a0edbe3c3896fb87d56b54a3d580dd59df0f1dfb52259191ef9f199c6e1a57bb51c461af70dbbedea6d5c1f5a921789603625f49e7d8da267d55ef2f4cfe6e8dae89c2f59ed819184ca4c77ca22e898af5ce45b0a8a6d15a0f2989d598ca4c52f8cef677dad4877f8cd3a2afb10659ee51187d49ea4b43587176dd4fecd837db677cbaf7490561648be9757dd5b6e92d28de6acd2a2fff8b1997489602f8d0d94406da91cf4dcec72246ab436fe1c44e72cce841d110e07cab168ff6157d4dc3fd01089fa7692db6a52c30e3e1df4a679fc52a835f82f2312da458f893c0085d8f5239ced43782a46a1f1e1682b19c0214f40fa839782305f86df30f9aeb8daa81230f342551729814e4a24be5a5fe4357380a3b9814c083bb4c4f4c32b84e66bdad9b28525b17a706e9eba271b300a8f6f42fa56891ef994616e2004c16f89950867d9434eab21a06c482395c54b43ed1136fe4492760b9439f9959298a450441f8243640768cd8c878240818e881046ed570c337968819504589a956c7e442c2656f9167103652ff617eff009877ed9ab79cc3deca709e6d03dea0b4ab7cddf0e3d113c5bd263bef48a969a3328b704c87598fc4e6cda001d192c1bcc708318775259109711d0bb4bedd2716436617a09f256baa87d84927aa24579e188d3bfb428574122208506dfb02ae71029dad947a91a0a2ce34aeb71bc32b7fd9cb65008a4c202ca20800385bc5f9a5fb1e061405c88875a7a8007741edf707b999506399276d6e59afd0dc79b75755cd2abbc9d7c27e63b2a4ebed6e213b061bd33666d1625550be5e0f13b8a12ad50c0dbfb9909cc4a337de4b9a36b1edb560fe2908ae6431e0a5dd64c4dcbe4829479645efad66480bb6a8c9a5378d381bf8afb345d2ef7d5014e96a3f2cd6bdad1e31fddad5c77e323fa6a63af742ed007330640726399f142fc994f4494680aa594ed2d54f1cf893cbbb694340f5b9b267a0aba1930116e2df8e6ffea620f8c33ff7e08435481ea08fdd83f599b772298e7c75109b12344767603b9fdb79572896c171affd9c5868cc32d61b6cb54343dea57101bd7e49df39d2de5cb12b6ae4fa6662b4bdc1e2adcfa23014db50d06b92671093eea7d7dcc0a63c29761fe0ee3095df358461a5ec3d226d3a6ca573db4b89f544c79c19013c09bcd9269b19d87ba11d77a890d624b53fd8c0f4bdc7a60a37302d9b8a83fb2a688f17411f9371884b865ba587a72bd94f427f1b43eb60984c3dba6e29f1874aee926ce62bd88730de303be9e33324fb637eb6542dc95adaaaa127c6b811204d5ab94a0eda0dab9d616b3f1cd8ed4ab4fca371f2ecac9b0335f8cb92bd69ccb77ce8bdda633e294d3a21988fe89aabd9a41fa30deaaa9437c5f9094577d2570501dc46eafa839dc54e564f4f5b1a6862a0c5f0de2913c8a3989cf8085cf0eab07b3d8a2723517ac16b921b27c0843739aecc42e6c8ec6642d746aa1a0e5e1ceee5659454e89440a0eecf28a6836a1ee9fce297e6f9b282efd62b4394961f132acdfd10f98c419cd0261676fb159a9ffaced2ca7ce2547c67b766800ac0bd4df3ae7493000b4a381f842e98ab97da7d47cd6f8a1e484581ae723043e06e80cf390666784c7198c04f81966eb80d7c399df06700d2ef68cabfbcdbc90f8a3a712843e3cda65f61f8d42160421d27297444b198f3a55f6327179f54558d8a35e1f272630a7f7af18762be681cca58b95fa56a3087543de6117f87d97edbd4b8bfa3d0f23c5b123ea1f8cec4a66202f4bf267e44aad05c45aca630cea7c525cd54e3b64a78152d7e72ff548fc953143100afb12ff88b566c3a51d7d543c5fd868cfd35caeeaf587448154d0e92efc25e6a7e9afe204f164f99fa4889a0c5f3f58801385ee75e536f676ad3ea9b93a70398e927cde2c4ca42c8bb870c05e375daa54b34226d24a8343c2163d50b47bdd0a73493e64d810dd805c0785c0a5a95e45b0ad0fb2290bfecf67d13ba39eef50a5224b3ece660122c04c659cee9962b23b9658d24dcda4a9c070ad1ba79a04b1a2e054138224eeb9fa90954ad1c1f4b4179b3ee840df32cc14d0936de1a38153b646f0027ebd5ba10575fd848d5de1f9d88b9e1c0395523b79e0d24ee8884c98cb35608ade2963aa1416571a697e346d04ce14daaf426bb4ae773acf6fc749341722772d93bebfec09bb2571f6e648de156834626123cacf1b6a37936cce7dd9947756b4136f5b3b7d2e213cba9f6dbac2e25f59f0c27c50dc441046e88cf437528f282af34e4b877571c12cdfe1c43a43c2b1daaceb6ef49bbd6bb81b5b44f7d8c36b60b087f14837ebb2d049cfbf875423048958194a1cadcdc16f7be1e2bf75e578cbfae11e9f6d0b079019a84ac9db877b29b955fa57a9b35ed609ca0a44383310121eba606cea9b9fd0bda60a586c657bb33c4f64c103c4b6bf47bc73a2fa9807d9c9298f1c735ed19206854fb5007bc64b594472f79fe11063a6a45ef98b9970d74d71fa28165f2c46a74b0eb65f029aa148863b4e085ad35feac880cbadeb889db4fbd20a597c863076da16628edbbdafb81025be76a1fa367c22cb6c8034ce4a0353af2469d3b2ec649a267ba375ba4540ee7981734b20d4b0e35bbc092094134c6801ae09e9e24edd2e347120a7fb53a7a536f662a02a765120ad18016ae6f6d7f33b9feac4308fe75ed8c464a4516837593edbe1d7021c12477c2e47bba964cc531feed8cd10abe1a148a602f716a8159e666c01b155c28cadad9c6cf5a59d0d763ee6506e289b28b48239b263ce9ff39a0beb92fac35a3b9f9a92d3f3b2a4a5f8ae83f06e5942d3a4740aa6c80663197f01d7fffb6dd76088f50688aea074f27b99003d4ae58c9ab8975dff0ad8da9c7bea6c9767c8715e7cf4aac108cc1c0b874c77fed224b77ef2ff074d3de2e79f4c87905ac09aa0a1822bb72ad146cf70dda54224c759447ef82d8123376239985c19aeffd40192936e6b70a0a1b1771f74146fc29a622ddf9691c56fdd28bc9dc6ea8992b99833ef477fb833eb9e82aaac73f10de9d6830c5589d29a0f8560be787628c90973ca80b008065d9ef88bce2523b8b26657e4c511bb4b11023379f7406a4ca3214083147eba8a5f337b0dbdce58a72ab727729a5e8c6a0af279e94e93fd541fc9b00d4acb2046ae7eb4324e92fc622d2ed7f549cd8bd06e38d64638888d4387b69da91dfb570ff96667479a10394d69b97fac055fc4c8a2b1b8f1889c7c539a9da15551a9a6515f176851d0cc7a641bd9e86722480e60926270dfdb41a67a2c50d526155a9cdeba696ae9b902deee32eeb05e5eb12f6d414e0719afbdeb69db6579deb0342de5fc93fdef219cc11f6b5dc0a4450e1500395050c1510839b73bb2693b286a6f4811e30f52fdbfec47486ed6892d99b7902559d598846da6ee588aead86c14506fdf156ec97a58eebcc5d5d1c0055c7ccda4afc426ce0593942f71aa73e397a2867fdf869cdb847e018c91edc94e500fccee28d81fb92e445660472ce420a430a0ff283e4ab0859e6b52e9c03b614d24168fe9d983def8e46d9785fbcd431db5ba2c4645fac4505e90b44f8ec259f383a6cb1a40e0fffcb6e92b85d0524a127f56860992d4dc9b4e9386c9d8337a28fca2cdfa123f82f78ffd4c3c2eebb01c06c0d50ac31fc141799960020d25dacc2800b447729378f63579ca271109dbd3f8265c74525e97148922a4181dc158c1ddb7829eec8149becd0032df80d3f7ed0a12c91a22e57ddca64357d9a80e8c3a0da99eea9c78f701a2484bc70669a3d38894251231d8a4ea2fdda388ec631615b35ada9f896ccf55865e7e13b257c30c4c6d5a0039e4e1b0ffec310be957109720192ec68159169963ca9d8fd7389362d4904add2953758d31e442b3b8a75746b8bb8b87fa9e9d0e59ccb5d885066448cd29f6504bd3dd008d368fd87210d1a8d86dd4eb3b498948413239dcaf10fe78a385c456131546a3bb4d93d65bbbccd08cef1119e23421298af5191b7dd639e737439faf15f5dfb07167245af5216c6bbf6bce9b640879d86e074375a2972712335154c2e09d04ab7fd0ec8f6fd0a1e25f8f1ec13908ebe9fb0dfd7b3960355c7b5d73f67e6ac20b40563fbf63ae65a1b53b62663496d5d8b499c0e29553fd087d804f9b222db8edf047419b79b6bc13193a13019aa3bfb33b4076eb64e72ba68778c68103703c651b13d2240ff163de821532c7b492decb6789501a1c780ce38dc6dbf1725b7cdbbe3ce41a4632a45d1f0dfbbfe80dc35434deebba518edc3597f47a1fc17f307860c0f629a8952d39277fff99551b77140beb348f6d27d8efa0d1ee0d44d7cfeee82dd92e6e1c32b8a44d63048965c9fc5d14a40bc29f5e9e5e754608ae6c926ee03813eac98b950c4182eeefee86c9da5bcb41db74a5d924cb7add20519e10f8ab45c4762f07c7fe39dcdb4be6eb0bf2bffbe184742675e7577fe0a65dd37e4ff5739af1b5fc38bda0ab3989d91ae8eb0e2a6ca45679143cf312036e577af210362b5346a2fd03ec761a50a41a88a31f9b40a514d5e0f0c83b1834983790af8a219c82a101846126fb47934f261f5bca395d219fdfec45f9e54e272c3ac08c809b657c1aa940194fe9fbe0323977e3c8ee5b314086742481fc80adba820c5dbbc5410a4c3da4b9970bb7e1cf1ddb2a5f78528eaa3b8e87a4047ffd67242d4ef925044676bea1f1af008d7f89b5463bddf00a3ab175b0096552c957257b6f49ee6cdcaf975abbb06eb3a3c4126a9e25002aa5e24b577b67f9e3447d983a54713bbafca0f99b1b172297b10cfd6111e2286b192aa37e9ccb10dcf8f524eb2b505de7a3a52f6a2632de4bbfa227b2d25c11b43fc91ea192545ad30637144460c9d34052f3eb07548c1df2258f66727c952267f8df8827f44ebbf0baf153a9579bf3f76b2c45470a4dd801d0b8ff04b38b85a4fe40320382b96718fc6447ae408a1f5b0c6576b1240e395c7d38502fa38f0c5a4c8b3e9ab715fbf10276d12be3c6e7e205dc97a9ec9e2d29107cf955ffb9f2fff9878ba807c2b30f172da99a30e2b75514394a3f2b49d39fb1dc44857d1936298d0010c48d2df4fec395a83ebce17c7012a7e791920f3803c9af4f97bcfd3f91112241f1d97fa7673448ae4e3758c0d8ea32b5622d6db14c89bcd1d345ea8e66ae2b65f9b3649c8ed617c662dbf6a8f34ffbfdac1dfec58df9eb55c4ed992699d5c307a985304b4fc5deedb5bf580c5b1c807701e6f2de00df0f02007f87d899a5b3c49c9f09939134bd01cd069d3f0bde61ae8fa06cb321aa36cde6402d4c1ff35bfa7c7337b80d91082f52e930c79adfe14a27533bd63a91abcddcdaf52dca288d88d817df3b9dd433432aa6ce52ab12a0c2f351aee452d95e5c0ad9121423db4727cf7141c1e59a8d01c6f051dcdc34b30d0d741eea0c960e05744aaa1f4e6d033844bde399dbb5da85daa4559ea49b10de028be7b24827fd8130ae0e0844a1adfe52b0dc76efce3cbf19b506d1f373902de0e6f2d061bcb938f543c7f37b1de7b8bfaa75014af8d87859a2799adf806576ba4d7c768c9fea0e4058ef950ef2cd3590946944a76a3faa8a20dd94d9a7e07c494003e79adb11dfaf639b060399e20a0aa226ea8e2b3aef1f177b27f5b5c41361c0ce463919943022ecd60335c4dee8d267049a317123348aa9da2c9e5294129ca3701000e5051345e1a1eaf54ef071fc98297990fab0e163de24f52a2bbe3bcb3936d66e9d9d77ebb6301dd8a997a7a3f07fde1549159a8b58321ae604eb946414059b8f3cc41702f8fa6ac06dd9bdc5892ede83df483cca0f5cc5aa0b4a8634901ce220dfb81fa0444b778a6abf73d9123eb55fe6e3d0d419d3d1a3a48d116ec35b1275047b303818cbe47f75303975351e4473a9f2eba57f1ed9a9a87b82a95f40d04d19f087013e1f8abcd68d8d57f68d7f1a316d27a4746ff8bb3a8fdb8f4fecc52a7a4bca835c6ca7335bc6f50ee8538d37360e23ee5c6624a9ddae534f1e731c8430c9e3862406d6eb5858243a8c7c636784d30961995af80c513e59c13eb581be113b52d8c0f81634d6ff4974520cc3a0f31b6f3d7447507c57b3b44e119cfd8c7735ea2ae88b02fd65ba9e7714f2311320a68a8a719f48c2f6b2dcb1ee23d85e4fa2b652212cf0e1a428d8506b755e7c6d568ebebbec6d2d02299d16f25231f77256063a1a5c88984f35d659ba492ab75f640692a2436e9b15968b392a496b71efb2c81ecf947f56b41088cd491ca3262792ca927506263ad10d3b2e17afea488fa5e8bf7b59002d6f6b2f63dc2a10bc30a48529dc2fd5882b7fad0324f71a682fb6b871e2e0468becbb2c5c5b803ec8b43640f327cb438bf2e2c3f19ca1111ffb6632c88b73c91db6ebe4a6b0d9fc4c45773df9ee65bb2e1335e89cade95de18fc26426b1a5cbdee217e2f00785a7e580a3dbc7451d0091abad73afba473c5ad9e670d3caf0451586974c47ec03ed227c2330cc66946b38a18ef96a6c7b86e5d9651a2c818e4b880ac37896b5a0bb02d10865dcd87bf2b13a102c24c3c3e742e7f7fd71ad0978c800aac932c509ccdf2cbb2e3303995bdd56ad2fd5a1eb65e900d68807b84e0a861177e5bb04f05e1af0baf7a4878dafb2bb9d1c8f24fa9d8ae0d542609b8bcb3cae48b08c06010dbe69e58a29b0aa95cfd70bf35bb93437626bc823c4358da92c5bf3e9580b9b96435252bd9600b0d81d0c0a5f31886564b54381170409940403f8dbd03a44161930c93e489b4a090136bf3453b51205a511fbc5d3699953b6c1c5be4e6d1216d4e023f96021c3348690b8b421110085beb7b10d7863ed46d07ac59163b73501ab1c39e859f50c5b06ebf2a17f2d991cb3b5a837d866909331da4e559cf6cd91cba8a4a3ea22dfb3b7c501fb8832209cad80e17440a968317abeaecdfe4e87a2b4cf6a47bddef8872e781fbd82d2b3a027a362230dd20aad44a869335958f14c6eb1740608bc4bec048dd31bc91bd30ef2adb5ce197b7fc1fa1f5affb3180cf0765e10f054f6fc07b4fd9f073fae8bf63e4064ab06ee24e93f1efe4d87343e9abaca04c9f96206a1e2fbda230f92f356c16847fbd3581badca71b9d0fea93ccd755f6c65490c4618c27a41ce40f78deb8e261e5ff8bdc1d27b0fa3efdbc01443957e997857fddc44911c133fae3efbb72cd6097c09a8e0ec3f6eb9357b2747f78010b7430903ce11c995001c68255241c14af6aa9dfce0e0246c4ce3ecc9ff2bc24eedcf283556495d27b0743511a6c688a04f47080851444d58bdf57ac5fd731757af8f040b53ed759b87b228148a25a0549f3661bc4e6429f72c59a8220679070de58c9ef3b9314729ed477283a0e20a30eb93ee1cee5a936f33e9e9f5cffa781bf36e73a3122aec3ecdb607ca7ee1fcd5c8c9a856cdf18a0c8e767613fb4b86a91a3e8d66554a4f786607c4f9ae0ff0698df1a6a06162847d7226c3889c952e4831ad56bf448bb8dd0014b31191de9da1a4305504b79f5fc17c49f6354818ad75597c3ae7cb93c5c1f47aa58e1f2c3a8e53a79671f25b37ed3550b05bdb4de6b335a77bf28e65cb66a4f1ccc80d20ba8d2b4f75366211cc21b8f2bc7f94f80ecf1fd2964a8d96b2ccd9c881f3b31a2b36b271b1ee25bf26c5c0553d5f09bccdb403413b33eb778c64c99ec0673496b661e0aadbd303b0ee19430dfa3367ce2c23c8f9e8ee4dae43444d7b7b665f9a8c83716af64111d7135c37e929dae39d5a4e3a05e4239f9ab7c91504b011798976f138c7aedd3ebc69830bf15dea0f00ff497f1df7112734d8991cd544848e017dfd6cf3d0cfb84363e4a65b98a72b83f5192a5e9193992f243ed7fcbc333f88531f44f25a2fab8e56ec1600e86891537d3ac2672f84ff837a35ad3a25044c69fbf22349fd58241abec17e2eae53ec7ddc8cc09f6a70de8c4fdc38b13acac1a7b85cb105f64f7339b2449e203cc25f547aef23dc5139b0cbe36fb07aeee073e5502feb6e16431326f24196ca40a5eb739e4f45ae33c8a808cbc2669b373baa3cbd21ec1bd8e835d0792d68e614ed56205f135b621e24dd25ecac42c01b5855a00597611d154e6a1e2e080d42fa1df0ca9cc86cab85fba57cae4e8f9e037422e0dc6fd9a2c5cdb7133566b0c0db8a48096adfc3da54d510f74631b824ab126e5125261e460c51591e1667323fb1009df9e088eebe91d9af4cffff352568217fab5c480e33468474a5dec435a9f587ea5d1107c50c380fd616137f8f686fbd2993962cc2903eecfe5fdddd66cab93879a386a57ed2d2c45cf0927a567aac71339c968128a9aa1da2a3193d28c7f3c8422d487d2b34c0915628501346d0a137f474ce33b77d5f1c5bfe053439267458674956d4ce17fcbfa66385d007fc8a0cf034ce97dc45ad29662e1ec1a77289075657cc1ccc16590884bad6e864f1acbff8eed865eb8471ec05cb299161459dd4df012366e95c0820108f0f922d06c9620076ce2e8319382327cdaa2d4355150be03d344ad96de711f873f48265b2bbdd5ecc2daddd1c35dd225af1fe0d5d60dd47f2a59b277b5e1c08222bb10df682caff97527fbceb854e03f39c1d8dbcde18ea3993482964247adf65c06fc149f7871ff94f76751ca434281c3d107da1908eab3fb0af7b82f91003d19c25fd36ca650b8f9695361a9a71c17881209bf16a7ea20b48ff1ab21887e8c9527c1d6b0332ef2fa3d6a1ffdfff7422bf4e10c07f25090676237b40aa5c9780c69ee3f09e8b09e4f6fe534ca85a1e3be3638bcf3e2ef7879b041ee1ffea775d3cda3ba53de3ce9a55012880cd1700babdeac4d434162c933dbb2bad551e9abcf44daa3c79433e36e74356a533c5e457ce1203abd5cf6a5a94c732528aeb584916263953367e0363cca3764cfb1e85042534d8582c26dac0541708dde9df328ec86a1d909080ebd4b0467778a5e49e59138ad87c3d79185aeab43d675281049f416fcce5c6a65daa5e989411572b5e1a32fb14e6e3ee175b469a96c9842bed023cc6df01a6127174d5a7d2bfda54084447d993784bf7f904adb8079e86ab1e5964e6adeffb548175bcae8ddd9c1178838a2be53e9a27fa2e48535626f38db0f858988b9765efcda7f1043f9827c8f5d3c3080e7cf54defa1c487952911f8203676782a2c7edd55aaf86c9c3702e7fe9e65d96d043e7f25230349eddd168d2818c58d41740fe838f1a3cf1b4a26b8ed8e0791bc9c3d959d038999e0c240d2c03218cb163e3c36a87a1e3cefa9a80719103ff0bd1b2e2a2a92869d2cd3d52dabff078648c613eaf8d0aa227c15d9d9e95ad089f5f96a4e99519903751a9b775ef54ba7b06df9fc2e7061a02e7c1c9aa43de1825339a181ce75af0540eca6b3761d9068efee8780e4fe5b2c729aee6ebe0791452adee151e44faf0e19d761ba6c489d0d5f8431cb2f264e9d82e65424fc623afb7c4e88e78b82428d59c8a70e32f2fea59fcd464393ddf66a7d7d89560f31d391b946a002611415e6c74e9ebe7b0e17168a5789778b2b753ae5204c86fbf32ad580654464edf9b4f8a56570c51ddc3f7f3c97cf7b9c5300746234d37625494b52014cb2679fde977f5aca84095c50995a5bb3c5d7202ba8878591062ad70b96546ae3b0bce260619807557560c4ff34f7f38aa8290153b335918f02cea199a51f509f2e2acb26c1dde22f812b9360f273a26c6a9358635932e9b997d8eb69ff255a94cbaaf6ee0bc764ad9a1d35e594a00bca91023c8cacaa8913812e15750e047a1353cb906fe50333509bd3e1ecbbc2c34c31ecc7f16e8c37c7a143c5e6808b445aa9c8c19164039177184039eacfbfdf711cd26a2734be9f93942a4463624d3afe5331d88659878b3e40da8fde26fe5c81718ced80fc91f9df480db9cd9aa59c5c7113638c6592a0d21b46aec230caaf4310b1cb3a97dacbbf58142ec0ab7cfa659078f2a53611042a760436479c180efd669c8ada4651e87e6795b9d10a06353c7811ed89a737c510c0b28c6709dbcb7ae38974560826138cf0a72d3997ff044d6244aef1d24bbe95cce738a8203fe0751597062605354e31c2443f4a1bf9795ae30dbf09b0dec8337a5d1277549e79a1417878d0fe3e13e19054b0a6c10a75c51bfb23ef6a0da8206f39eaf80cc5ab92deb10217e42e015ffb212f970232ab5cbc3de6c45005f8d2e92020a985579f1e18e654e01e7c0ac89b4f125c42e93e8d7a10e17f647f6801b2d79cbe86c2881c32fbc6a7ec6762978f09b6b2c578c3a4d3194f9a14acedb59d38a3d7ca0e6df51404c882252a8a5cea0908e0228b0481edb620ea683aacde4d8fa2f0ab35c24554ff790bbe366105d8ca57571b27eb499f21cce8286273b7544d223d53e9ddcff1fc519b4f77c33b45815fbd862d652f08a170690257d0b7aaf50d221caca34b6b766ebde2b3a3d41518167ea689049cfb9a62708fec5726142e093edc5555c7e8b1dd6dc9472d5fcfb93a41be764012d1ae0c36b5d2cb9c387b85e7c3c8697c2cd89de04d3b986c816bc5b62d72d8ff3bebc977722467a7ac35291a230dcf0a1168840e47e2570b28239dc1d5c8022e898f73082ef89bdf7027fafc666418e779606ad1b4e29abc98dd0705e3e51a3c8efff8cd114a1a03bd13612d09505e0fd1709d858b39ae8ddfa99ddc7adeb7f83485eb3765581f19ccb91f884938a1b96e508be17bf46d15828c008e4b9b6e2a3881ba1b03e49120a62e9055804a21afb492aabec532a234e760db9d29615c61a2b7b37e62668665cb801acc660c4c94e20faaedec0677c85519975f5583f081327c494dd93957c5b957d83115944ef2f72b92fea11a9802f72b73f1759990e316330641d7f45ae5f4d2de27dc301099cdaf46b2a02998797627cba24813cd85cd3eaee2365cebd618c16ad5742ca82dc927e5c70574297f4665f65f32e712e3b1c0ffb402cbbc37fb247bcf10b7d092075041d22d77d337d8d410f3015c142385ec01cdb28609864abeda4c35fee454a990c113cdad47630eaab81e2cc7c69634703ae59bf53cbccb54bb2ed2ce673929381c68c147e06e3322d845149d52ae729a5e252d75d863363067d1fcd284e1eb86463e36fafbc072843d360b9c0f67b43db2f091732b329da10518e11dc4756efd74c892102f84fd8514501996afb91ae41de3442834f0c5ef8ed3a972dc488454e6a4a94ef64a14361d8965f97a55e4d65a72519c06ff34bba065615ce5a852a5f927d5df934edbc6c3e70cd57c5957c1dfd6606e5ef5a4e7ee427aa8fbfc1d0e387f29c7127d2d7edbdd21ba4dc04951214875fe40507a90220ff7f7cf6fb25da913977b2d4e45531d05ff02dee468b93478a7646473952bbfdd098206330415fcb0b9c1c465bce2e5d614796d2b335d89e52bf62111a24b1e45c7ffb695b130c3c952be82ca1ab9957449387df8590c46e3edb6229f1d626278be1da0e45e2ea6c3cc77859ea39dca709d1b54282dfe5533c4f31a2504e3b4a14c53303cc6bc403681f42b91568e2b57504e38428bdf5814a86b578cdf0d8ea7934bf1d9f0847e9e8b415cb7462fa247dcf8c501a1652ae1b134be101643bc44978cf5029458f64a279b51ca6e51d6003f47121877d091cbd58038fc4932c92c0bd5e9572c71f2de6c81684f71ec45d380e32d879af04888546b8c5b4aa3dfc1f6cacda964a4cd6dd738d3b57582c3700eac629ea2738ca09abef1dc76342dd5f6a928267d9c434b16a5bf3d3d25c1b71ffce97961b1a5913841668918b5a66199ae772b2a14316432bb3e013c0b2cf1f09275f3b16367560fdcaa4507794a65e9a1e473b7483fa074e9dcf570d2846b2f6bce5eddb8988301cbf0bcc142c82a2d73a7e123253d07675458fd1e5c934f51fa32fbce3d2e1c0fb4813eb0dfefbde2d2fdad5c2ae62b292e5f3549d784b75e2bb87110276f7a84afcef92fded1a14ae3a121d5fb86989325b89041a50706dcc138eca0ad80fc5b6e46549fae6be43965d48af6f336acb8bbbdfbc4076465d910a9deaf04263ed488b98e80004feb46276b3b1b531d44121dc847377d38b6f919af2f9b62b449612a12bcc02673bca9bbaf13ded3cb900ce9c67b43f2268903095a65bd0d8b2914e4738ddf5aab319299d5a986536e158740c3c23ce81a9fe35274d5b36fe5020875768e258436c7cba693a5abfb0ee2509f9bf9ed806e4ec6f30eaef84b6578b3d394eca7a4cf5ec47f6f88cca897165c9e9f103011964dafb21aef365eedb8990475c1f0cc206e71b855b2575abd8bf2f9376a6ab465fe67ed86dd2e5c34ecdd7e77889ce66327386a210ead11041febbf04846f0770462d65328a1a8c001f9aef91bafcf352118446104216dc48ef8382682d9794cda8183689f9568f0696da6b2ed59f733ffd2a342c08a0091ed47a4fab9735dbc2bc2cbc2e17df5ec6d1e87f2eb3eb0a8061bc9f48f34ce1925578acae256ea41711219efb6d80c30af7afc2f31851bd4f72213200d405469474e6f12e29c592a1f530ac61630d9e523ea469f742a5401ab125c41c78fd079b27949b52a06ceb2eee25f529dc83c4dc7898da23ebbff24943865686d509747270a2c54150be1378a8abdf5423ff90826cd734a4bf42255f4b721ebfe6bc778e3513634e6c575a910eb127b7f81fd2562fbe944dc1c2ca92b61aabb472d520c5ba07d36371ce8a507be986f466c63b86a8056e6075ea67e8dbc939d4a9253fbd979e58b17938caae6f87e05f8387f8f93ffff00cba735b0ac7d27da33ae26d7783e457b5fc2abdfd7b8830e12673634fd3db6f673fa9e73c971659dcc6d529936c3cd2bb2ee3c4905889b4ec1523504f1bef14246bd5ed9c1bf1c12e6bd3c8819ddb812470b1fd0e83693c9bd7a26fb553498f19c33f23b72714ac1f505f5a53fca3d9254cb941501ab58054063e997f433951cac3dffcbfcec7e50828fba6eb389970af93d9a9ebd63b0066066dfb8166a979473b5534092e85c70dc17c5c2d76c0f42f327485072d8fe997ef3bd7983dce8821fb6c9ac2e6255da4a6739df3c11d5285192ca018db2b0517016ef38c721f5799f9828c7690f4aa3fb44b5089ecf0c4b79feae6564ad4fb229610e3f1f2bf2b0f45ee90f2f9020b3d4eac2c7a261b571ad70c5e033ff8c22464ffed7d8150408bf3edd3f86af4210064a60abde67b2e11629395644510a4e2f9f0032373219fc8af379b14be7f2888166c98031543f0d5c3f39fa4e78dba10a639773f94672efba65431ffbd7e96768823bcc8e0c70c48828b046c63163d09f47534e00628d711fc1abb253b7a735876d6174d7e56bcbeea5a4c3957c1824c5e51a992363553b990208c2d4172c65bff523be29a705e51be277b688856960f77807a50bc111069dce17398be54a6abad137baa12a8dcfe0a95e2798c32b09faf6dd8ad755c28a9c1ec6384a8488445b352492f417fb5fbc3d7f9adea0fe9b51a306f1c9b6b5b0e7c2c6b651db062c37cd4bdcc2aed324428112aa79eef16fc0262c37481b64b111ef025c9f6f2c2aecf958be66e965d68c154918572003a735dcee555cf378204c4882a509c45e38e7114e10d93101844785d7af9d800a1322c4a8de9afcd8aa7fdeb9702277912bb3dc12f6fbd0a22727af0628583bd144e986f76c4c59beadf3c271e847dc212ffba91f57bcda31860b31f985f0045ba221ff410870d2a8415081b4e97b9fe739c4515bd5a1bb772b8fecc22495a841634a8f9b8e8e539eb3a9220762c4abd6d99c33d216a9344c1729230e530857f7788b4c83d339e9b052792fefbd6c11612c746715c1d793ebea1b239d61674d525628ae30ff4e2e74594a1a6dc9a69292fbf6c597ecaf1cde0f84ca8a4efb821f510c0a577135dc0426c15df3d408101fdf077e2ed5197fbe06f7048814d4f0847f4ec5f25812a5bda44b9fb085b83ff246301bff29ba5b53cf9e7b043469174a821a96cdadabf023d1d88ad4db5a5bdae228d7fd65454b59fdf626408a94747afb65ac750fa96e3c32e0c8acd243e70f08ddf298776fcdc4cb9c22dffcebf68d7029499382d880db9169a43ab2dd3845b849d48bd8fb61bd7189ea5e63c1d89fda83e2bbfd6688ca4d6e3352b8e4c46e965b7203f36c83926bf2715574eb7aca402fbbc6d0cc1c5cd07b8a6a5408725321c9345c2f0ab38b9fd0385a8cf5a3ba38d75a6a2402d9e2d1fae083b46710da0dfee7feed25427640f85142649e521a37db9118208e65181b7fbfd71c237caebdef8642f5df0926e98822aa8c5e4175aab07c9bcf39ce63256dd6936316c9beaf5a866939a387786b29b332036a3bb9455e2cb7717b51b51d43217eaf166f5e02343c487be359894d36e100c6a1cb4d9feb30a0b059ad561bce8e29a7c3d742e210f6defea0bf5f76cec41df4421eb1f763b2d6ef220eeec37cf8f39b9adf21b9e6f60d6765a7f2eb7ef73969a86cc3ca4b646993035f2b2283b5286923abf302e83c291860c0862b10c9a7775df4bce1468e223ef12d9b9a5c8d0e3ca3803ff38ba984576d8d76c67cea127c5c9694843f0cd151fc3334b990ae52752d0a8a16e778679ea2fe9992d6ba372dc94a3ca56c3269168b2af53e14e8ddbe3facea71d1ddae2a1ac0c6c18ee24d7f07d0031c21852b72dec03792e1317fbf6e5ce47674cd9e11ca9690760edcdbf0cfd3cfb7b57fcc432a7f69e78fe7e8b2d19be56a879a5a48155e403e24bfd0d0c1cfe38f5ac5405033eb6eb4fe4fde4e9efa23f2800f5202753d10a51b187b77da8520a0a328b050be8f0e6ce823b6758009b5c02f188ad9648102b4d5aa79504713a2200822f952009bfa0e526afc89afa0a19997f88c4d2663b49e9fbeaf663479e4834a63caf9b008c3393767b6acf254091e3413ccfe09b861cacf31599ffad18ad8d564e359a712b3c3012e306c56f31cb0238c82aa20a12a4787dae0374b826d68512061c15f417a0c0e602f6a97511f33ccd712fabc4f41d96ddd480ee950eb33d602566475e65c80dab28baeb5ead944c36363bc5d19c0499406da9a5d2e98bd09cfec37fea718b2895415cccd9b816ce680f118ae332325f53eb0be824c4a71c1883b4725b50d131b1563ffad07cc92e2d8b373dc82c07d0528fbd815adb84c9ca13876be560d289602203a3eec689a0979b9d98e71ff70b01aa29c5a5f05584727b656fa2b3921bc4fb8c17591bf921e44ecd2af7665dc616d71addba48d96245cd4d41a2cec0f4a5c7df25ae80312a32b28a5fe899d5bc8887c0cf1f08c246678cc3537481e4c8243f70cdcc9f9ba3b8f69f1d31b691f35c0c6799320bc444317702ff6b0fb4b36e3e9d508f87658f134cce96c67ca8086614a6bb335b405750b4d6203bd4dc2d0d8879b246375c76934754b463b6f6433a835514d270fae10239e9c0f275609a18d7dbfacd0924f50c62fa84d6e3ed4b18936ef8880409d46bc3bcb48de359a2e7c5559236d7b53a87dd9cf26d274a155def5ac179a0f3ba8d9a9f70545523e8b0e7d7f6a9569287c4fbcd0f3582fbea9d4d6e734506090aab16852067bd47236a9d193552d3f522da44fc027657ccaf5d7a44e693dbaea3779da32ace82bf95795d0b41bf0285600f861ecc3209dbb988fa6a2f342ff677dbe5a60d259fd39bf36b986a04f340bcc77006549d1d4e69aaa52f011812616f53d77b55d3ab7d73e9afb7383c9b961a9668b1a27ee6aa94fb6345d8ecb39f28d1d2228ee8d9be028fb553af9d0a1953d1aff7c97aaafdcca8eabb7175091a95a862f951c3aba96eb652f2705044d0564b9349fb11761bbc77bd168aa46ffb5ebffee4a5f42fedc550bd76857061c1fbd03ae51e78be6884d109ad89e6fedb45b1cc7d0fc685c787dc0c0a165391abb165539d4bbd4684d4780b13a80bfe30f2008bca62cd0a562caf134ead6b9ee77d53d5952b0f42b17ec604ec0e4e1dadb2ebe3f7a0b7ec01584fffcaae3525fc0c398415e15d4518f625ea46f55917c42ad2179f1391b21b56d08fa5afe45759bd4326f99fee96e597d490514ee97f8a7019faf0e2c99ae047463164f56902b78498b5aebaa000bf9061c876e76d9481f02f1585f138c08876aab93bda732b75fa0b9d5aea86d89bf6750113c2635edebaf5f5fb2259e5dcaec19491653d96e22e190ea0e1092a3bfc3c0654650e8a8d0c0c123d116e477995109570db13b3657230d306d4e089ecba7fc54cf00d3179574438d544d50c83f814bbd7d90a7e8aff8580fc5e9e602906a6b274baf234c7613f9695540ee6419b57681de3b0ff4b8681710f712496742498b557c3e97d52faadccbe228e05cdfd40dc4de2bafbda1d279563a229321565a72432d930f7f61f1f5f5a8cdbf754c9e9167c15a79d56f93c3e66685b6187f7524b88bde7d8240d9c357f7ffdb365697023a764bf7cdbfa3845bee0d4ecb06c5d6756e34be223de9e3db048f8a06fbe5ec14e508ac6b350fbbfd094aa3ee2ca7e56414d63ca5be7307abbd87dd84ac54039540902033c93e5229534a1e36134d2a9590354a7d5e54bb2a2cc9f3870398b4d893752521f92766ca0001e67f85e9f5072f4b9fe3486c0eeb835a543234a68168c35eb790286f62c15632d6074c610bd6c948943843524fcd3c6f240cd129335026381a6d3d5fd20844bf7e18776cbc7a1f7a73a406cacd788390d31d91a50bcc409374d71279326dd8fcb00f7759357bd0dd3453e65047316e88f8094a7fc147a79cacf7d237422b07e1f52d19a4cc7aa444438b7f6f342ca77cd7b4e192ec67ec82147cb175d5c96a28b8f9d3683c8583faeef7e15d6ab4c7736760835910c7115ee4a6e0d28a38076f7f9662bbfe01196057cb27064a14831b3cd529b42e07ac9b3f1c8c24bfd2a5d2e6bd4fc6ddaca7be18b44c0f517c2df73f28a6261a6b1442f4e42024dddecfa61235666688f33d1fcbb7535ed9789386c9f9d9f937216b9048c911d3717f66db35abc8399c10d3ce3fefa0b7d7be8151ae9eb2f2e5f0f5edbdf7ee7928c50d4f3b195e87984d4cae47aa61474e51450e8862cdeb08f5c5a19e16429caa2611e57ed8bca236d153edf1ee33eb08c96b3b643bd1976ba9c02ec07729371eaa665016516714f38fd47cb1c06c0e233d8c7ec265fc29bea988c5c761b4b2d2259de5328d109f5c3870a87d2e7a2efce959aca12e718296590617c0e1df53bde7003efc3ee4a0df3f11428410d2ad17f6019f418481f9309d7082e07e6a29b9eb113f1ed3be94d01e431609a13b158a2b80946726807ae6922c4b374ed79c2cc8f32b1a3fd64af9d394938020646d129d58846afd3b88225d9d3a06170593f57b37b577dd41087b281723d152f88c5be8610cd241c909840d15b354da86066313ac13a4560e8bdd31eb65a970ba13ae2b500cf710c555db7c821891c2ac0ee541efc087aa374a18bacd46f297d5ed42a598b7a2eb2b76260b4873406328b6fb096b84b9282ab1f2ba9518472c8472a4cb032020febe7a051dc07c9d5d662dce5c6691e572d28c82e0956e84bf24c06e2e14f76a4aae66ce5501ac057f5fbdefe9da56e4e795c5e99b8624bdad286ba03c42880e6d2712c4362f47b12103ef18815a491128d903decf90ab7fb4be25670765120a2cb3b2ba5c928711ea80b53d6c63e74d19eda57155714c20814c82af1178ad44d407bb7ed8feb62cbbea8d198b40086ec2d41716364eafda449d731e7d456f57528e01eb3ca423fbda9937df28bec28749d297234071f28ea9175b793962a4c586f1939c10ff32caf23809a273ca27f86d9f1cf1cfc5c00c9344dcbe01ebbf6825d6f764f84fb4c0d5ac45b684e89e126af852802c0a81862ab895d4ad2bf408283e5f61fcacd1e7eeb85c57fdf96bf20c8893330fb94cd6de7635762b80c7e29eea8f4ba8bdc0c5eb3b07206e64b51577889e6de4fa6b4b41830818872119ffd63d5bd0e6a53cff74d72770ff01bff3495542d6a84e44cfbed5bdf6a4206a4485ef923e2af84f2d62243a60dbd4f57b0ba00a98c5f31c731e6467a84815cf377f2430ffbba6eeea85424507b30d31b2a44178f3953bc923871a3a2b27dcc267cbe176af4b5e3637f4130133cdb2c900a87067fdadd06ee41ce34ca923111da952c103a72ad1abfa294d1337dbcc82f858a32be32d604867706283666dd8f7f83789283194dffd78161780b62c50401f76a1cdb56a88f3677ad60eda9914dae87bd56c13c19916be93e59275a74e3d245d924e12d826dc6e2379c5fb60cdd65f124299e1a392f865d40093e1647c6d0cfbbff22f13c3c4fdf17790677086d69e5a469c2ae569d66f4b86501ccc626ec7a65e08f8b86b8aa35516701e72f0353690b231c9b9e990f74f2fcc6ff450b45062d4fbf313fe39f5f8e1f5837f4c86fcf1512d0f109cad954b5d294da0a24f276b522a2f48528c8625a950efdd7798dcb6dd90a1e15da70ca5c8cea9b96626a78f10d01c2175539048c3ebe7ec45e2808dedc5d90db5341dd941d8836f869132ca8d5f93f32ecba170b666ed9a758c75d60ca77439bb5dd5593d602b7e1b28abf76f62d77962cdc1a38934d9e81b5ee8eabe3b5e348c05725ea4a3c22cbb6e3f7cea4b90173acf5357a530e2f847cfe355fffd5028906024a01f26c6bea65dfe05756022f4c549bfade46b151d93a3df73660efbe7c0536fbe232189eec0b665a860231143f234b7fef0581c07f5f83b0840177ccff844dafb93b8a7fcb133b20bf78b7e575bb6a0c5d37b7fd3f3141ec452bf280d7ef40dab6ac4f5561d6aa1c33b127e900604e766f70a3bdc372651b71a96d3b7309fdb4d7f205ba69a27ed56b0fa25a18c6247ac8f930a7ece279f854feecb3ca9fde8139a4c8d32bf7c7e98bb6fff68983f658c3839ccd2157c478fac600074b686ef393d9559c3ee670ac5e91bb3e98ce15567848d656ec01471e020fa58599164232bcb65b3c8d52bd1fcb6493b6e2d8e949d344f4e63a0318ae56f86a53b7e0d173a54e655d7dddb5890c492c201eda46ff25b89f46d232edc4ebfa06973c292d0c314cac450e8c361cb3e9e8ea934ab2086bd8b0c3ed898cc046e5774fc5a01f73955c0d12a99621e93efa419a543eab219be7e72edce907c6ae0e226d4560469daa145f9da246c30a5afdd1592eec843dfc2bf68543912f2e04bf10a4fcb036772cddfb332e96f57b9966e112652581aeb26d4b32152baeae23ffee1e87028eac7744770e988e508803863ac4072cf6193fafcb7c33e651b2bff00cf169a3f583f3a51277d2e192507be4a2f191b5dd39e2e1424ebd6d1e4955d3ec219fd0729716acdfff6b1c3fc3bcc288192fd474ed3392718c2241ddfaf265e7ccda20d4a2c07c7089b6e6283ad660242dbba05dd9441350af170f69d4b8e298313e7adb97f5843459fc183ab4a1dab2831a6d6e39474d8ab886c610d1c5f8a164c4f59ea515cff8c3f6bd907d60a814d8b147d8d17d0f43ddc5fd5d339118525876af3e07eb75f757a5ecd570c35020dd810786de08c2679ebbb642ef42693569076fbf2b6ff459d0c4c88e8fb1379827bdff11ae95d20a1da5cb64c1eae265b9bb9b132123caa715c2101ae09771a5717943db5c88ab329326fdd7d15a1ef2d22c9f84d9cc4d0548b16b6a4a9d324c775b17a24975e18362cf36c8659056c36842f667e2014e06d6d1a81fa73f31289a89f0e4098d497735121ff5cfb79d7e81d84186766112d6c0218fcf56fa06ddd3aef40fcd95fdf7998e67bc0f4f36a4b79587b9c027207e4f27cedc4d9ef7192bd603a7a3dbecf608575e1d8934f6e20a07f4bf9801cede43a5b9568bb0c14eacf6d00ec6603c24538b6223361e4fedc04e866371cd145efb9e420db7d026afbfb07de03b8bd6e169cf3060936fbd0639cd70c30d1e74b2e075c16168fc898d1ee18c1ff1845f5fe51b00affdf38df273265b04b441f2954bfa78f5e1870fcb0c073e127ef4f8a00440c5ee58088d5506624970ce41e418ce8f9957298dd38417866eac9efd45fa670a1b2c413778f7a21c7e6e45b9ece128130112febbc5f0f18c94d1fa45ec740db17976a5212cfd827eba187a2be395c45b499aa111dde03470360f073a3ea8c8127cb421e58e94a178cfd55f18203d181a656c253be609c236c9ccddb66d417b18b6f9a68ec79a961fb1fc2f1dd7c777d77ed4e5fa1fe30950a3cea834b366045f4970978033fa6f6c99456b8986814e6ec707f3f0fa52d78ef52200b199a3b88d1074f9f0b30b7cd36bd681d0e5b743109a021388f0aff1a04ade5d7f9db68256684ca544379953fc6055f5b3ef728d7e66087c3d7f1a894a3ddb649e6e3c8961e0d815cedb702b32888954ca98db2c8bcbffd214ce1c3e86b1f8569b3b76d41b4ca9d6060fc0f410200f7f76492e0e2d3eca580d82c9010a7932a64218b12e06b7b83921d13e6945eaa80926c4bd8244b8737b85e351d5b816c1f16fe84000d9a05bd0c3f28954f839bc4cd887addc35ecb9d67397ccc6d73a44de448787256f7565994f330171a6f1892e3bec515c9922c506e097fc61ad20ae06ff07a165b37b47befd934bad693448fbe62f223f42ba520b8b42d229f578b9b9d65e9e2f394590a26f9d539148e59b9de44bbf8d7791240376c187f0626abf02dd4661f3c37303a2e909e810bd4385f36d5434469f2742833ad7aa95f37640fd5820ca72cf3e96ea8d4aba87ec1248d98c58f0c8a1f9f7a2a6f29d4bac2625860cd37c9336ac0f1ecdec6ba92458b6a4db1ef6d07948ffebc7d84659022ffdb3d46ef45108bab3567789cf29a45d99f6e252ab11e3d38fa9f8f078c8f0f197985b5b70a228f5f2ffcfce1a21b2050e9cf3049a9d127aae7ab5ceb138270072e332d4830bca943bb4705561a05a426654fcfa580d87dd4e95d72edb4678eb2249ab59a73ba9aaa1786d7b3a3d10c81fe066a9a163825ca3cc1c2c462c975f197f8363f3d53b9fc1c8913c845a2774b7ee989dcf3156b8bcf081445e988f6b884ebb79bcfb6d7954744d9d36a820799f7cd92f86d2b075e1490a2b4857755e64f596dd3610ff80af0956f23385accf7791db92ba8124cc4ae79a3ab58c9de05bced953301ee1143c18eae5810d3c8736057763a3cc43269704923aa7584003caa3a6aeb38a1f0704ff29297fe7411d4e53065e98da01c9d0406287489233cc2d6ef95140d623b06ac12a6be59a82d7c934f94480cc61a968df03d3bbac3aa64405c9ed28656595ade383bec516950c07ff2e577c1407d8826277d4715eea9a9b6ad027e6921c22121d0354a49ceff70cb98277988e12ab1972df347354e38053ff2ba8f2c2919b8ca0706ee538d02c8cd5be9c0fb41f7f4780a2ec3b2bcfc21932367c34271af2ac1f7c4ab35e29edfa26fcbd5d07517e29969d6e22c554a8fb4540907a6e3b9bf4107aabf70092d743a397d9217fc15259e823ebbc62da04f9a40be7fb8cb5eee9dda8e4f564c043976790992dda22524434d5abe3df42772eceb119ba6444f21b9fc7c18e7ce8424a054320ae2ab0f00c2b8ff75f2efbc157fa8ccb10b2bb6f72068ca51de26e21dff71f72c849fccd593a567e3af75a77963e3e1a4155d96e1c33e3e8c0f07e5132b4262c85365cd0fd0b1d900724896045ca9f6da85077a36bc5410f53a23b2f2930d1d14fbb6e03d01ed9fadcb409f0567538b1b9c4f38f56338c4109ffb7656c6804e9f0045af5bbde7e77141f1723be756f84851a467415345db1c89247a8f7cf17d4cd2259f6f55008a681937e3fde45bfc1ad8435e7d2eee6e129b7366f4b737acf153e479e97df007a7f77535a400a70300733ab04ea87def03b4143150e4e9f74573cfe4a2df253ce4f5cf8e3c55a4c4ba9a8bfb3fbe25219be8948153177c5363f20331cc3ac554b6c563f178605a284da1c8401f1ecbc6627dd96dc884d5c393eadef4482b9a2f37be77ab5c62b5f82158f3c869f39c2f93552ecf393af674d1288dd236f751c0543d244b9884130614f01b2746690635ff10e4b585a91a46945fe9705ae6a50232b659b07b60a755774e6329db9276055ec6561291ac5f6a8962baeee7d489d4046c65f07a02e66c7d5496feea1c9fdb453a6060d08b5ac853069cd37573f37d2f9f9b652bab4c86d4fabd603419719fc4465c072fb872359d8b30cd526bfceb1b02b221acea272a5f793b254ee76f40a07775d3b8c0b5b46cec366c052d8734ed2f8246d891ba7cba8cc74a0f7099696bfac1647bd57f3093f079983830ef77f357785c7756fa3fba83624e12f49f84fe1bd98ceab8a9841c74f8c71aa8f0c713f29912691808aa859aa87c36c988c80001066ff5d030200e8788837f6e15312f9c73bca4bc42f59de472c8a1ccc2fd71ee20aa05c9f75145587663fbdff37f0fffbcde77dff110efe095706d12b30a6db7ed2221031de5115c2f3a1087b88ccb30f8521bcc92ef2b9d5c1d12d0f480007deb181f1b256ac10510fe92cba3975e71bb1529081184024a62d6a919a4ee9807d8eb28c6d5f79da05736fc9ce5ed48b0779083f6ea5433aae5f72df192a786290eb40c392808dffea3a554dba66039bfa3177d8ab469a215d487761159f368b1bb9134f764225585b14f557b908f7014db832fc37ffee3afe76f3cfddb7afa8c057cb65676a72a48a5296598f306a66522586d1c531703dd3d2049b29999f7193b005ce64c44f34f8937b7ae21e1a28600a395b77dced784713be0f454cc4aa2f0baa4bb25b84b92064444d390c274e15be6f9fffa56e3363da59da14ec64f678ca0033d07d9e14f090c00571be2b22864c826e70a2a87d30922e2fe518584132d6654db6ede2e46378ae31189c0066268795197721944172142d26329858f72fb7672b620717753d7b45e5abb0bfb81da828fdbefa372cae1316516e0c384e3bcc7d7d99cb5109d76f226848efe7586ae67e887f82a057e9998eb86f19dc1d4e35d61553569cdf2449fb79df04c1ae02e66fbe89a0151c8bae76a6e3a4ea869b5b1f2301359d861fcf764e835ca979af6dff20173172a88249c5802961344f81849b66cd4a754ea3693e98c654811268bddedeb2b74c1000b813f395b40192d332937c5a6b47c5130cc882990dc088ee815cf1f74d8c3f4119c3a58880c00c88200a5fd7a20e0a855dcd790e1820f984861223a3a835c9261a1e2a548b23132a6157330465e0cf165ebccf383c2c83cf64dbe447b58f55d57fa0c4c5f463fb6c4369c7bce95cafb2b3f666518f678c7bad9c3073f8a40796dcb9106660433d6de1eb1678d674c5065a9e17f59053ede863ad51b5fb4e6578938b31e734a0ae45fde3219a94a4cd45d848b732d22e95ee71ab32fc27250e8f2d6ed115c4543c68a21fad584052672b8e7b4e7e8715a88e1e44f29d430ff055328043fa85ee2def20455662ad0586383756c74461dc48a0317302dd7fa849b5be8cf62ea9be9e615055f37ba6f9a2d5f4b5c1cee78b2cf487b0c94d29d02832f95c703612db11d006b4309fc3b6440c2e54413577398d7084564593e7436a4917be72c9d698977dbd97b9d52a6cc78dccfa7eaeb79e66d6b7008b96f95e8f2cadb8450541e32ae5acfe33e9d78ee70c946e71ef4d449fc909e234e83178575870e085d36bb76172f0e6b284dd08843189e14d35db7aa3e8ab675b97cf258c4386e970d008f06aa14c86d07f44c1af723d8e7c1772b81ee98b9f35571d8853aec6924ca736f4a512e2cf5098803dfbffcded8f5249a12adcc75fedc22b6dac4d0ba5753438c33449d229ea3726f7f4f1da9dad5c853b246be11fc4b96c5243fbf0a5e9bd043d8d15fd9d84c6d4b1594918a0b28845c41d34990a9c478d0ec2cbbf12104ff5e648f5ab9d972fdbcc40137f75accfb721970f99d819feb685e74bc9b7c53f05f566f167005c8cb902c490ad16f55ecb1f69721c02b6edf48aad0b1d10843d02b93b70bed9b7b9e51819d459b5ca82e3a73d976170121f0deb17b2e119d8a07e330d057c442a59c7e2516c4a70777b3f9eecbe6a4bf5860a38ec93ecef2ba3ac0f44989ebc8d6659737545ce5b2b604e3e65854c8aeb55e014f11443c87b102c29ad6dd3a92e6e600426a1fdef9547b2c78b02c5a558d3bdbc0b20ea41603221b42a6e68c09811b8e0f468fd5bd23f66f228ba79902b081368892962b552c1d611b5141cd13f85faf0cdc2b75efd48221ac84f60f96b9490e2cc8b461cd11352e2b8d52d8eaebf4437f7c5d4b0e8bb74be150685e8e0552f22cede3bb1a7d9ff372c2eb3ea1e97b2f7648fb56cea646a444a1ddcdf950a85741976e4486cf9f2c34ba2cbcf1c829a17d07708e24adb48b77e5641b65e6523249879f28a9740c1ec8f53aa111637af7182c7241bace08c61e80339875797bd39a614711b7439b19626202fffc13528781c6e02244222dc9fa5f7be09c6c6d232f1333e9ab773807715e902dcc9269e902070723dde0786f681fb7ee9212c5bf73df59b213f511450f0b868828f459fa836b170cb1e765b5ecf03ab7f917a0cc7f89c380361094f297a8e5169fa645b91a0ed72348d8620f453600a3bfbacd79d55a7b52353b32f7c45456ec068881408096d13f06309a6c06552d6e9d6c38e8951a834e833cb99c32553c509632d6c9d14d0868f0cf138ae3a4d71b9d1e36c2c7b93baf7b753894e4891a9dae4f01a9d9e4a0bb0ef0a55ecd469c4dc1523cafb6cc03589d28a767326e3d8b806428915c7f68a2b49377997ec5e070728c721a34c899c4c93dd20229bf697a3f7bf0095d9fc5befd530ef2713148c67585ec66c39dea85ad83b17c76a23b9c4bffa0b668db0a98831a4f4692b91c3acf878756c3a1a6c35725ac2ce5b5779a9671f61765f3c84380daca001f2237f080a34e51ac46ef7bc2951c48ff0d819dcb4a5908d8d51fdac01a840bf00fac13f10104fd97545c282fe1d9ce1b2cc8aefff827c04ecf2d8bb75b43c7ed208dd8f5b454acf2e5584df8a2719afa7cd886500ea1631180a8ffcd1d9f8695ce708d7c6f5f47716cc0c506df6fbc6778ebcf45c5abe9424342ee96d20e347f1c732e11ec123efb39b224c5cab98bfed6101519b7b6512d52817f3938c15e4d794c4ba33ab12d1ef30c17b1bd7e89bcf7dba5f3461a3b8db6123a1712b31a78fc2c092f195d1f2418c560eaccf7d012715a3e2b91366622b13477c3ed545f1d90c479f7704030756615d8929e070647adbf202342abd822dc88091c5b44d975240272a17e3b25baf382a4e0d07551bef49023dac2463b746679b7c8295b5067f2610ecb56d9e0884c571adc1d1168a59cad2dacf4380443dc44eed52f18a676f2e971732d287a7e680aeac8aa092619008764dfb0b0b070c93a7dffa4a379a6ef8abdf78c8f13d6c0bd53a84f334f19e61135e2ef57b6f060ca0a561b463cc617500a84724e8f4394b6b56efd9d0b9479b55126c0c7049ba7b8641ca0426f8e251edb7483cd0cf076bb2d8e3583a819665253a8eaca5009d573d929e20a8406036aa84843726be72f03d4335773df9071a6f52207a5f080000d7b138f17acf4b9173429418cf8781ebbf1af1311c2b4a4b4702af850f83f9572c74a1020802704f64ac4071e19d1e4ff83ea343e14546c5aa32ecd2e7c95f82b38421584bfa0929c02d799fbe3cc0664702615df2366968caa8ca1238cbbb767bafe909fde6daefd9234f2fa0278eca033f9b6b8749897b6b51646433a1df78b2fcaa13e6fc214d49c6178dc0cc1d3409745601989f8e3411c9c756b996888930f189fcbe27b6efae39913540276a61c72fd3dfaa4b1bc9bea4876d0ce8a547a48f1f1e15e8de482f60a046b7441bd51d038ccde897418dab0ef4187b9b5456ffcaf295cc88ad89d641706d8419e205c424286d52b0687db5c97c2ee7c292ee8696fff4ea98d150e03228a26a1594313f72e3889e7c68ed5f131cbb8697ce3395b2a2ca6772b24df6d5d95c230de328e536b1e5f96781d233db51b5ba87422e69940d87f93bffabfbff05dbd5ddb00168dc259f2c038bbd7727a3f36c2edf45256cbe4aac37df504083f74025d1580df57e7873fb0c9c98b30c1add55f349c9925f835ff2cfc1e0287387a4e94182d0992d71837be9b3e38ae2d478b02aa2319b787d6dea0592295417e080e7c376c0c1b5e11335e209cb3e086551ff4a0766795d4447e8bd70abae3b733cab226eb75c36b39279bf19c5b0df4c4e871574a85cbd6a588a2381a1cf9162527761ea3f9afd685433c5618407fa2ec5ee1a7c568880b3d504128eeae4bfb6e308583cf538f3249ffd4b5dd300590179e78506489e867f8fb845ef374b967e90e8f16c595448d2ccb6233116bedbd44e0ee82da22cb5fe9adc7c061e006b0a035bcb21d153394fc9bd278c2c3cf9de8bdb4d253ed200a6bd7db2e896a67cf3359cee7c30377227306e5dc9364702107665b44d46894cea976c3aceb47ff4d115833e45435e9bc37762fe7544fd1400cec8430787eb9b38a2d457ee2a7054e6269d813b5aa5a3d3f4e61f0ca1eb42efcc45453e6ab3a1871e4e3ba9a6d11369e155aaaa1d1182ffe1dfd3f4171c3d63a072b17eeb77f950c7adad1a66c2a202052bac5a9fa661c5379b1e4c1e7edf944e307590ad8975665d89377fff2b4f4edf632732f80ba0170ac40c6ee704fb3d50c05c9f50ed86dd001bacb3cb67152b05e298b88487c118dc36ba2ee01dff535224acdf50c6cdea73f9b0fc088172cdd9dbf5f00af045e2242cd253465ccc5b61b1ceac95d8cf1cc150882ad15b53a1b79dabde81a302d2ea9be18976fad4b4ea73d630a1b52153f689b0f2136ff2310ec08d1e4b0cf44f5fad22367d29c847dcb10bd85fbebe7a84c7f8b7af05bb942e487ea237f820198b4d7443922aad957e939c478dd26679139a0fd35c8b083856bb1f52cd3fc350da2b2bdd25b94f91d33bffe22bb391c0db14a696a4cabacfe6d977a3b3054a145e6d43c4336340938a530cd9b895135ac104f8a8479cdb7b87064ccf2c9105685b7daafc5a7cc0803ae95ac2080cf0d70ce2a0d970b029176843c081cc2743cce774f562274bff1a1c6928e2c36ab6cd7a97164fd2818e1f2671ff42833749561b1334a5bd56d897fffd5690ee684cb873c70919ca2c400ab72c29de50c8ad97b9150d4fa22afd12e18aba302d0780e53f5de168393c30c483311b78a91a047baed0c3ac1c6ca0952306f7fb42cd915cf4abfdac3b5499746909919d24f0d794db783afca57b111c300bf6c44564aff5252dfededf72ea4a07b0dcad407ff37f73d2ba1c73d617d11005d5dc297ccffed363bcb168469576bc6fcb835e8f285ff369ecc7d67c482f79e9218a25d320b99dcd3a353193c207f8c66998b87fb35c329a1e0005511cfba17bc9f37a76b6915a0125522fb5e26ddb7eb683212650b5bbe21c0795e4bee2d7eeb686d3ec4eee5d78ebca325813a049d9f767d773f0a88e023252ea1118bda1e1995f21ad84d2c43134a1710cda3c21885566834bec5b84e1f6fcd535a19c8098a3a5a092918f207e56a32d1f4c252276f4770f2f73a17ee9a0eadcace94649a19280a7230c03890e1dd950ef5748570dc6f3f72133c2a5765831b2d78e94d414ffa19e04cfdbe2daa78d158573d1e428c790e78dbb0d2288dbd57782db5ff49713cf372bbed24c149f14a9a9980ff88cd33488e88e38bbdb20431110b4380fb00f6d61a8afc91581a3a8ed7c3b4cd8b7a8e16bd34dcd0e28aae6facfb2452c526141632d3fdbd43a1620a48363d2c1e2f72f3bb18c3e16be61981aba9750d7dc36a703e3692732d6cda2edb7123ab9d386f80274fee91c657a414703fc1f2a257d46e2037fea874202037bd3fba8db486863ad463848edb179534562c328eada342a78232fc426a73e389881d37c9000cfe6d4023d7ec004d834fcc9f70514e279432873c1463157862a02401180f685475a7a076714767eecff5f29ec70c7573f677877ab215f9fa00d91f5096b998568886ebf74839303734c300554657208d7f5c54b10d16c9ec6d2a94694ec022aa457eb7289c400a0dee0927502245d1c57cc19669f69d32314960aae7f06e08381c58738d5596d50bed3a3fb0a2a867b5293f49022d7694a333edea060e28beef3f3ddcc25368381c596b80bbb42eb5c6ae9fe2ceeaac97b9934bc8b64e01737820e00000007375f52084a3c23143f418e683888db66dcef8df3499178e9cf3b86b020cf834fe03f58806a068244d01ea00d5e9aeaf991534443bec00b5ac16e6a114a5b268a61abb012cc5f9ac583c82649896176ed2afcbd560d4c003f0b04f80ed0c636c693391490bc52cecd518fdb904405c8664678d83e1e1da868bc590d383629e7d9d9a5cff8c506396d59bc239b804ae398aa015d409efe3a856a5a6c71932f85f5816963c163d42c60dc6b5971e58c0c2df426c0868ef7b65281b0d950df98ebe39b79a8dc722cc8b28a5e1755d826883c9b45b753f0625ba9c2709d4a3a2dd8acd9140255b69e939ab69bd4e2064ae2d56c03ba387f0ea2baa3d403befc8b533ee4061e48607da8c4ab9bb6274852b4a33854132d026c6df06e3e5697638e988c439018d4750cd078312afba22770e39f168d15aef332272613c0ac0fd9acdb201a3eb4040a207ca1105e4c5a9b0ecaa83deec74e30d3f16727a798e74fc44ad3f678f794344c6735e1f564f20d62ea91833b5dba3242c1118552b8e035c82bbc688f757efc87e460b6e6d828206c40a2da6c59beb4df2e74ad9db472a1838271d1ec6a4a523d9eee73840c98dafa9fecb4a18748ec53a71800d5ab8da85333b0113463da80b7e7efaab886e658b52e0ca0c149e669a076e8826e71c8446cb8333ed6eb160811d4ccdf4cbe431f013cd89f38c4ae6cc6143e5ebb94e99b0d23cfb267da5bbeaee1014b9fee1d744f6c3b2846ca63974fbf1ad6d9bf5dc8c00621dc0c053715eeed1b1af77ad9b6fb689674d515a8e1b48a5727a0afceb978c5493a6a48e6c838470206503901af1504e08773bde92e47f52998df88251be47408d4052708bcdaf376b894ae3defdea1957700e585df23fc5a9f30288bebba8de762448cab93f34e140298116342bcfd6053961a8ba42fb8f3c465418cde4c971a1edea8ee4953702f141d9421220438a3c94275e16013072b17b25c89f543cd557f32f82fdaa784e090472a5196e66a562c9e4128f256650ef1e4ae8b46b68157ce86aa7311a5f4fbe8bbca7ab223b6dd3103f4ba48f32cf9f7f156ac4ca4ef5a5fab41c1bb955017bb9f7baf96b430adb76ca3fc71199f9ca33a935a81a11251d51b9ca8a9f7beafebff8e8045b8d3e554f4d2b4cdef390ad7101ab978e14a48d25d7d7306f4315b6630fee5acdb1b340b32220c31962c6fcbbc70c5bf13d0d8266623e640616a12e4ca172cd665fe250cc0cbe03d974a48564327872e5ebc6494d51108506ecce49a7aea6cc4534fbef1949515c931b5ce8ba47fe31048abaadc6a1d25510e40baf3ef462d7df248a523f921735d04cd5d71c69cd02f7117c4432eee873eaed80e8690c497ed1ce0ba7cfc163a9e8a05ac7e0beab4da93333bba70b0c92f4c29adb9ea38e92aa32236d2af3449b123aaa016b547f9b629ad55167b6731e50e0c082b335dff42ca898f1a4a6ac9312ca465043d3bd5832a072f00ba80af53dc783433b72aae4741236bff8ae47f6bb93cb2dc1b231176bc10b88a58bbe463e713cef1a36b609bf200bf8c0a392495ef7d922aad4a40789bb315fa0e06c982d1ea8fb4b643e0661f2d62d178693dc0aa1d138588238323ddc078b0cb99ef59be8dc353556b5bd5a3b03ccf2c5e3e2104cc73ce10f48aa2cde9bb58910d85741c8496342f7de925e52a0b59aedd3317d242aa203330c6c2d3e474509a8741712774e8d9ec9a0bf2edfe1f4ec63b780d86625cda6dc40b1cea76b8c50c3a510032cf185d15aeeba9f94de122c19c96df41b9d208110c350d1b29bb77bdd3689b17a3dedab02c96ac175290b12b4716071da2c89f9fc2f3a662f9d0600f4cd44ff0f29842a74fcb8b4bab3951917e8858f80f237282d43d3f6031000a659da48101dd5f268ba97b6c3f367a1cc3a1ea0ebf3560577f6a40fd49c09eb573d74b62c16adf5583426fb7c1fe7985de6666ccf87f56f306ef806c818ef3e6cfdde1a3d7a8ea9c0f476d868eac98f7ac3e2d9d4c59aa8e61cfa5f53e54c4fc58bdff062294fc8fd170928806a14ec0895b06b9990800001200c9de6a0041d220414416129e8da7e8b28e19a515f92009e4bd6d88bc8259430fb2c097656ec856dda0226abedc33dfa19cc18555cc7ba4c5d3484cfdba5424e2b541fe4a17980fb15b16af7b4ab95ff896327d097110b32fe36ffacad3962bc29588332f1bae9a4081aad1b7a3c2eab9d1fc074ded2315dbcc484b354f61b208d6d0e3e4bf6f61c9d6ecae49177d48674e7983a14910aa0d0e044f9274ac9af5fd8a70fa14a12a9c85c58eae45124fc942311ca9190b7751cb9a832f17078a60a27d0a9ad7bac8727f4419dc06118a588bad75beb4176528d74df4beb8a5bea83c8ada6e12b9ff988a36a8c6cf8be3f1031273a4b8a9504d7212b705bfe13011494342967e207b2233d6a19a82a8e2569b4179f1a9371e73146fe4123ebf9f182393f460355249f12224506a35e62af906a10df52c2ce38928a3a1fc54596fdd793c37996c30f0f16dbdbe1558587de18c1fe745bd881ac33ac1d8afe9039b1daf0b0aa776674798c8393389fefea262ba2ee15c4719e7e2cde384f94e5ae5d4a97479354a5ca6e9848fff9037f2b51745ea4dd1e60dfab6142d02ffa09e9e49aa147cd59ef6c50f612ee76fbc9193eecd8f2a521c6cb7d841e0cc154a93bf14be37c95bfbadae283564e969205d88c030625f3aad0c45bc5ee3fa734e8b07bd3f3dc36117227b338f2e69ace1569c3a51c0d46d5b418a76519c4739627467a95a7019a3582e659ccfc8126b21e0d874d9e7c0ce7c3908a481e7068c7806f6dce10b703902c283d187078748d2e6b2e3eb4905975742214b3c6a5114529a5c7438d6afa617a34bc4fc58c386173732a8c6999e8848828f9103ebd9b04e51e429a8a120ec48ed2f035f61dd172be0b9157163571ad952e1ad6f4ed07da2e16987783bcf2ef5557631a5f819d64d0d2a3b8af7dabc7debdccc6eca90a2817439254618437e67f74775fbda6d87b8cf6f271b144fc52710b663c36a9161b088951b1754b5bb7a838497f2359a32d9a7f1ad3accaa4137bdfdda067a6615db4bcd6b44b550349c1b5171c8b23d5a7ce3a34ad40c30163fa1294cf828efe0d85ace8bfccf78697bec8549143e659ed7ab586b26b5f439c91ec193f451ad6c40306f3fb584a72f834bde31f376efa24b7fa0cb92878c5a6594e5c544bbdf011ad35227f24489ab0d8184f29fff232c6aa10e0067b64347f9e352cd2b10b6f65f42cfce1c726750612d7eacc59bbf04927eb6c78e65e064a9cf11db7696b500c2ddb7bad34839c64a12791638459007afc736f43bc8e1a2080d0f50eb9f24d6ea9d94063c60a1327f01a717d5d201e3087d3dff5354729818f183c07e6f19e858369e3a24e06301e222042451055f79d9d08e3e903b0f25c8f17e983e9d72bfb3a6a3b03480391471e7d126ff2ceaca3ad95f848bd98f6bc4d18e244bf2cdd2c9c6484b5a300f747b1eefcb9444bf538b193cdf07d6a1f5a6c6488fd8a2a132672983d30a7f0f60f316b97f19a54a5ed8a8e0a15e8a0f9021e1d33c8231472d7dad588b059eed404402572af0702e35d2332149068bb72acc001d1519119467765e690704e8d41527d11551cc903105d60154814145c41a26f361c5c8ecf24819494ad1ce25b06dfaea2fad7aa3a06d7cd6ac807b4432f3b8c06a14a3cf5ce878997b042789361bcc4220cbb46fdd59df4bba5de47a0e998552d8efd0a97398c7328c919771442a434900fed58a5ea194a7400001ab845d2000000011c91fdd32c00d331e6d5bd3398f86ecf4d0935209a901c6ff15a9ce809179df3166a7ee5ba12fd26f3594c09bb669fe254e1c3bcf406e4ada3aafdc2b903d53238529bac39f49f558844c86d721b078ea5851a21d6a061e47520b37ba1e8a39258277d107ace40f29540accdce1bc731743257721d4bb5b4c6ef29b7974e9b1e0f7e363de2ccb9b0b45f508b4fabb7482984881b913ce8adad31398570ac8e28ea81f34dc7b062dee145e1a27496a3cb4da44b6c20bd1e543accbe9af38facaeae3052eafb71c4aa39ca5776e95e9f327a4f8056c666411b872587fe29642ff3d9bdd2f8a633c153442c86dff32d1fb4610c6112a40567b4280e12d3b3b4f56a30793ea91e8843b7591df311915372d1ad8bff0e6b3254292944fbcf08c72aae45d8a31b515240469107b96feb86ea6717c825dde411aadc6f0a4f6c04c9c20c5c77edd331185ea35cdc43a886e325d3a5bc0cc808c11d87097fad527fa52d6fbf99579395c8115149e40fa0db2c7f2ca143981859f55b3f435b0f6a3885141fd3ffc4ac23e3bdf6acac11aa8a2263e32fa464c3716e76dd9b25783f97967a7d9c6fe879f7cc1bac086592bda6691ae385203f7ddce08212102d264745e31a4527f47c14da57683eff894d8155264d59c16d49d7fd023957ddb97083bbea440f5944e4efff85045abcc33b3423680a96d2c822058d53e4b1c8ab8b5978d99405ff36416142382b5d2146217eb8c69f2eea41197832e88cef38eba6875c1fdca1059c9cd038d49bcf5b0670263b8a066ff1a596e38f037b5c8072842201266e3a781f5418ddfc87f57080396177d2d46470c4dc170c9efdc1e9fff408d18feef7570f523246bac590f973d6f05eb245776265b23e180c32a93ed69cf4de2a8ae8038cc928c58730d2275b7439492ecc11667f20a9d950cd3f5b0b3b0726e83bcb0857ac2592c2433c4151701ea1138bfae9ea98b85a69a0dec7e7db0b68f40d299fe522ec7f02e496133ed3c69d1fe947a4ebafe9af84eb87bc7b5ccae6505243ff1a42bd618bd2d286d64500050f600adcde7ba6e06c6bd6a07958bde8e1bb720247cda4afc0843063cb7e7aac2e0a9f5dbb9d9a43fe74218a607340ac2e13f3e886899a75f5d23d899a5fd5b28f3dcf859451b6c5702201b56745ec22b320721b06f710b36c8d60e267a775f78479500b5da0f8368684c05725c30a8b66a5cd34ba532b4bfbcc071c35796a50f4ef93c65ad7165ceb294d1d3081313b1c38f63479c8070b8baae64763a13ddb791f30a0428f456e024a4bc54aaf0c3c88f8307a1e6b82173e1c208f3ed5de932ba07535f8b132f6930c95fb415fe6afdd1e6edb88f411b5ce391821456880b86d8834bc8ba9dd228ca8243523e54f8f6847408d611decee4ce900d53eccbdaaf5e460fa07e3aaf65ed39f405ca7e64a731760044fe85189a2dcfa9dc4a7b000238441b0b64f00000000585d2fe6ce9aae486908bfc4ae27b3ceacb875ad443b0cb5a477b45f426b5090acb3b59911a84fa60718b05885577289cd176df8f52ee69797ae9c1ce03374661358e21de02de02fabfbc245c496efeb80c945e31f350f23391719ba79d048e2353089cb86b26d17834c8ebfcf2552ce0abf90b2f2352b599c056c26f7c8d25d5e09b83630010aee5fd3fe39bba5597efd381ade138f3679db5e6246c08886bcd105fa8c7ee7aff9f07801a6a92ba3c4f96f7b6a21843d5c4ca3b6653b804dd757a4630ea75c042b7550c2eaa60d5629fe701fe4e9d31d851eff6ded0b02746412c404a7f8820adc52e024a7b096442336f3e81c955ede8995083510ceeb1b4f31ed54d9d8956cc4f909ea05d39e26a12355847e028da49c822301ff04dd90fbfdc3bd92cb93a25b6fccafd2de5a9c060ddec353e8cf466871209bb9c9d113ac864463489c19eb963ccbaa627011acc30054b1f04fdf3359c9bdbcf806537875ffef5d15350b6dc3f9ac0e76ff9013c8565ec1d1848cfc93c9ff0441ebc1ae1e6804bebf94c7686eefa439033765e48c0dcacd0ad41c5b4469b3d00fbdf6233f084312ea63e18a7f322986ef0c28717020a588300e39c83398bc4b1138c7c10d5ea4b6ae5316a122509f0934caebdda0e01efe1a29591e9b5c8cc3b04a7983a222a99de9f941e2add93f22111383f1ba8b299fb8ce64fdbe017fd0178815814b147695c6dc84783c76e16ed8188fb4ac6c7b4f127670a75f33ab78db8c6e2466d552e8b4366f34175d32fe76616492501368682752ff3f1dc095dcab44da6a91188a2886398912b746f2c2f8b34a23e50c7d408e26cddf7aea89bb8f7fcc16b0d26540c81b9d34c4728d3664c88ad46cf655529b67691e9b6237b48745e74001907c043c479ba8898f56ec3cf2b4a2d73a4d0c7d4b89900cba7d30aa1000000000000664846a2b667b87940007069ea84dfd810a0d08949eefe4186613378c7c02981b738dbb43c8e380c6a4eb169d15a43e0e854ecf8cbc34087cc7272cd437871d40725931491a37062bee5afe81531245db4a05b41c913a89b6841b83a99d832221e1bbe0debb1665cac8ce8711480c2c2792df0acda1f0eb1ce431e1629b051f6ce11218ef4210f5d04d865ab9c42d49a7c124a75e6b05d8813c0667897f1bbdbd1591ee60e017f81b10a6d67bbc41a4aa350479e21416b32f745336ed46704be603a5a3c19651d36167f65b1df1381a15ac79bd1fcfef1417f15b252045cae1c94533c27044faf0fc292cf6a272b7f3bf1bd0f3efafa38558a5446a831b0f230af0bc094103b5485707992b9dc784100fba1d3c494095e4ffc502f060c96b6dc6ab8011f6cce0b993a2b0969e1ba3476c33a825c1d0fce2487ec35689feca048360226e636ef68989922f22adac685233fca3c14b6e80541df458ba98fd285c373cb772ad1ccc1d6791be9a7dfa3c803ad7da8d56a848c7ee448da007a57e75d6c4490000000000000009f41129803f553e94022e75db2967e06aeb1907e67e0bc721eb1ac1ed3c4a34967b0558418b5f23cc83be9b440172c6e06338aa0544cfc04147a1a8088c00001320105013a000000085d90800	2026-12-15 14:28:36.760364+03
\.


--
-- Data for Name: user_follow; Type: TABLE DATA; Schema: public; Owner: -
--

COPY public.user_follow (follower_id, followee_id, created_at) FROM stdin;
\.


--
-- Data for Name: venue_checkin; Type: TABLE DATA; Schema: public; Owner: -
--

COPY public.venue_checkin (id, item_id, handle, display_name, avatar, note, mood, checked_in_at) FROM stdin;
c-1	m-1	gokce	Gökçe	yunus	Kokteyller harika, müzik tam kıvamında 🍸	keyifli	2026-12-14 21:54:42.328696+03
c-2	m-1	selin	Selin	denizkabugu	Hafta sonu yorgunluğunu atmaya geldik ✨	harika	2026-12-14 21:34:42.328696+03
c-3	m-2	mert	Mert	marti	Dev ekranda maç başladı, atmosfer bomba! ⚽	heyecanlı	2026-12-14 21:49:42.328696+03
c-4	m-2	bugra	Buğra	kale	Fıçı biralar buz gibi 🍻	mutlu	2026-12-14 21:19:42.328696+03
c-5	m-3	zeynep	Zeynep	yelkenli	Bacon burger efsane ötesi 🍔	aç	2026-12-14 21:59:42.328696+03
c-6	m-3	ali	Ali	marti	Patates sepeti sıcacık geldi 👍	keyifli	2026-12-14 21:09:42.328696+03
\.


--
-- Data for Name: venue_claim_request; Type: TABLE DATA; Schema: public; Owner: -
--

COPY public.venue_claim_request (id, item_id, venue_title, user_handle, phone, note, status, created_at, phone_matches_venue) FROM stdin;
clm-34da4a5f	m-3	Cem's Burger	mobtest17614	\N	[mobil test] işletme sahibiyim	PENDING	2026-12-14 22:10:27.280236+03	f
\.


--
-- Name: app_user_id_seq; Type: SEQUENCE SET; Schema: public; Owner: -
--

SELECT pg_catalog.setval('public.app_user_id_seq', 49, true);


--
-- Name: campus_note_like_id_seq; Type: SEQUENCE SET; Schema: public; Owner: -
--

SELECT pg_catalog.setval('public.campus_note_like_id_seq', 1, false);


--
-- Name: confession_reaction_id_seq; Type: SEQUENCE SET; Schema: public; Owner: -
--

SELECT pg_catalog.setval('public.confession_reaction_id_seq', 1, false);


--
-- Name: password_reset_token_id_seq; Type: SEQUENCE SET; Schema: public; Owner: -
--

SELECT pg_catalog.setval('public.password_reset_token_id_seq', 2, true);


--
-- Name: pharmacy_duty_id_seq; Type: SEQUENCE SET; Schema: public; Owner: -
--

SELECT pg_catalog.setval('public.pharmacy_duty_id_seq', 1, false);


--
-- Name: post_reaction_id_seq; Type: SEQUENCE SET; Schema: public; Owner: -
--

SELECT pg_catalog.setval('public.post_reaction_id_seq', 186, true);


--
-- Name: taxi_lobby_member_id_seq; Type: SEQUENCE SET; Schema: public; Owner: -
--

SELECT pg_catalog.setval('public.taxi_lobby_member_id_seq', 9, true);


--
-- Name: app_notification app_notification_pkey; Type: CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.app_notification
    ADD CONSTRAINT app_notification_pkey PRIMARY KEY (id);


--
-- Name: app_user app_user_pkey; Type: CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.app_user
    ADD CONSTRAINT app_user_pkey PRIMARY KEY (id);


--
-- Name: app_user app_user_username_key; Type: CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.app_user
    ADD CONSTRAINT app_user_username_key UNIQUE (username);


--
-- Name: business_lead business_lead_pkey; Type: CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.business_lead
    ADD CONSTRAINT business_lead_pkey PRIMARY KEY (id);


--
-- Name: campus_note_like campus_note_like_note_id_user_handle_key; Type: CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.campus_note_like
    ADD CONSTRAINT campus_note_like_note_id_user_handle_key UNIQUE (note_id, user_handle);


--
-- Name: campus_note_like campus_note_like_pkey; Type: CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.campus_note_like
    ADD CONSTRAINT campus_note_like_pkey PRIMARY KEY (id);


--
-- Name: campus_note campus_note_pkey; Type: CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.campus_note
    ADD CONSTRAINT campus_note_pkey PRIMARY KEY (id);


--
-- Name: confession_comment confession_comment_pkey; Type: CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.confession_comment
    ADD CONSTRAINT confession_comment_pkey PRIMARY KEY (id);


--
-- Name: confession confession_pkey; Type: CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.confession
    ADD CONSTRAINT confession_pkey PRIMARY KEY (id);


--
-- Name: confession_reaction confession_reaction_confession_id_user_handle_reaction_type_key; Type: CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.confession_reaction
    ADD CONSTRAINT confession_reaction_confession_id_user_handle_reaction_type_key UNIQUE (confession_id, user_handle, reaction_type);


--
-- Name: confession_reaction confession_reaction_pkey; Type: CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.confession_reaction
    ADD CONSTRAINT confession_reaction_pkey PRIMARY KEY (id);


--
-- Name: feature_flag feature_flag_pkey; Type: CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.feature_flag
    ADD CONSTRAINT feature_flag_pkey PRIMARY KEY (flag_key);


--
-- Name: flyway_schema_history flyway_schema_history_pk; Type: CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.flyway_schema_history
    ADD CONSTRAINT flyway_schema_history_pk PRIMARY KEY (installed_rank);


--
-- Name: item item_pkey; Type: CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.item
    ADD CONSTRAINT item_pkey PRIMARY KEY (id);


--
-- Name: job_listing job_listing_pkey; Type: CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.job_listing
    ADD CONSTRAINT job_listing_pkey PRIMARY KEY (id);


--
-- Name: live_event live_event_pkey; Type: CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.live_event
    ADD CONSTRAINT live_event_pkey PRIMARY KEY (id);


--
-- Name: notification_user_state notification_user_state_pkey; Type: CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.notification_user_state
    ADD CONSTRAINT notification_user_state_pkey PRIMARY KEY (notification_id, user_handle);


--
-- Name: okeye4_join_request okeye4_join_request_pkey; Type: CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.okeye4_join_request
    ADD CONSTRAINT okeye4_join_request_pkey PRIMARY KEY (id);


--
-- Name: okeye4_lobby okeye4_lobby_pkey; Type: CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.okeye4_lobby
    ADD CONSTRAINT okeye4_lobby_pkey PRIMARY KEY (id);


--
-- Name: password_reset_token password_reset_token_pkey; Type: CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.password_reset_token
    ADD CONSTRAINT password_reset_token_pkey PRIMARY KEY (id);


--
-- Name: password_reset_token password_reset_token_token_key; Type: CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.password_reset_token
    ADD CONSTRAINT password_reset_token_token_key UNIQUE (token);


--
-- Name: pharmacy_duty pharmacy_duty_duty_date_key; Type: CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.pharmacy_duty
    ADD CONSTRAINT pharmacy_duty_duty_date_key UNIQUE (duty_date);


--
-- Name: pharmacy_duty pharmacy_duty_pkey; Type: CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.pharmacy_duty
    ADD CONSTRAINT pharmacy_duty_pkey PRIMARY KEY (id);


--
-- Name: post post_pkey; Type: CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.post
    ADD CONSTRAINT post_pkey PRIMARY KEY (id);


--
-- Name: post_reaction post_reaction_pkey; Type: CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.post_reaction
    ADD CONSTRAINT post_reaction_pkey PRIMARY KEY (id);


--
-- Name: post_reaction post_reaction_post_id_handle_kind_key; Type: CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.post_reaction
    ADD CONSTRAINT post_reaction_post_id_handle_kind_key UNIQUE (post_id, handle, kind);


--
-- Name: spring_session_attributes spring_session_attributes_pk; Type: CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.spring_session_attributes
    ADD CONSTRAINT spring_session_attributes_pk PRIMARY KEY (session_primary_id, attribute_name);


--
-- Name: spring_session spring_session_pk; Type: CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.spring_session
    ADD CONSTRAINT spring_session_pk PRIMARY KEY (primary_id);


--
-- Name: taxi_lobby_member taxi_lobby_member_lobby_id_user_handle_key; Type: CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.taxi_lobby_member
    ADD CONSTRAINT taxi_lobby_member_lobby_id_user_handle_key UNIQUE (lobby_id, user_handle);


--
-- Name: taxi_lobby_member taxi_lobby_member_pkey; Type: CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.taxi_lobby_member
    ADD CONSTRAINT taxi_lobby_member_pkey PRIMARY KEY (id);


--
-- Name: taxi_lobby taxi_lobby_pkey; Type: CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.taxi_lobby
    ADD CONSTRAINT taxi_lobby_pkey PRIMARY KEY (id);


--
-- Name: uploaded_image uploaded_image_pkey; Type: CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.uploaded_image
    ADD CONSTRAINT uploaded_image_pkey PRIMARY KEY (id);


--
-- Name: user_follow user_follow_pkey; Type: CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.user_follow
    ADD CONSTRAINT user_follow_pkey PRIMARY KEY (follower_id, followee_id);


--
-- Name: venue_checkin venue_checkin_pkey; Type: CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.venue_checkin
    ADD CONSTRAINT venue_checkin_pkey PRIMARY KEY (id);


--
-- Name: venue_claim_request venue_claim_request_pkey; Type: CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.venue_claim_request
    ADD CONSTRAINT venue_claim_request_pkey PRIMARY KEY (id);


--
-- Name: app_notif_recipient_idx; Type: INDEX; Schema: public; Owner: -
--

CREATE INDEX app_notif_recipient_idx ON public.app_notification USING btree (recipient_handle, created_at DESC);


--
-- Name: app_user_email_lower_uq; Type: INDEX; Schema: public; Owner: -
--

CREATE UNIQUE INDEX app_user_email_lower_uq ON public.app_user USING btree (lower((email)::text)) WHERE (email IS NOT NULL);


--
-- Name: app_user_username_lower_uq; Type: INDEX; Schema: public; Owner: -
--

CREATE UNIQUE INDEX app_user_username_lower_uq ON public.app_user USING btree (lower((username)::text));


--
-- Name: campus_note_created_idx; Type: INDEX; Schema: public; Owner: -
--

CREATE INDEX campus_note_created_idx ON public.campus_note USING btree (created_at DESC);


--
-- Name: campus_note_faculty_idx; Type: INDEX; Schema: public; Owner: -
--

CREATE INDEX campus_note_faculty_idx ON public.campus_note USING btree (faculty, department, created_at DESC);


--
-- Name: campus_note_like_user_idx; Type: INDEX; Schema: public; Owner: -
--

CREATE INDEX campus_note_like_user_idx ON public.campus_note_like USING btree (user_handle);


--
-- Name: campus_note_type_idx; Type: INDEX; Schema: public; Owner: -
--

CREATE INDEX campus_note_type_idx ON public.campus_note USING btree (exam_type, created_at DESC);


--
-- Name: confession_category_idx; Type: INDEX; Schema: public; Owner: -
--

CREATE INDEX confession_category_idx ON public.confession USING btree (hidden, category, created_at DESC);


--
-- Name: confession_comment_idx; Type: INDEX; Schema: public; Owner: -
--

CREATE INDEX confession_comment_idx ON public.confession_comment USING btree (confession_id, created_at);


--
-- Name: confession_created_idx; Type: INDEX; Schema: public; Owner: -
--

CREATE INDEX confession_created_idx ON public.confession USING btree (hidden, created_at DESC);


--
-- Name: confession_react_user_idx; Type: INDEX; Schema: public; Owner: -
--

CREATE INDEX confession_react_user_idx ON public.confession_reaction USING btree (user_handle);


--
-- Name: confession_venue_idx; Type: INDEX; Schema: public; Owner: -
--

CREATE INDEX confession_venue_idx ON public.confession USING btree (hidden, venue_id, created_at DESC);


--
-- Name: flyway_schema_history_s_idx; Type: INDEX; Schema: public; Owner: -
--

CREATE INDEX flyway_schema_history_s_idx ON public.flyway_schema_history USING btree (success);


--
-- Name: idx_business_lead_created; Type: INDEX; Schema: public; Owner: -
--

CREATE INDEX idx_business_lead_created ON public.business_lead USING btree (created_at DESC);


--
-- Name: item_sort_idx; Type: INDEX; Schema: public; Owner: -
--

CREATE INDEX item_sort_idx ON public.item USING btree (sort_order);


--
-- Name: job_listing_author_idx; Type: INDEX; Schema: public; Owner: -
--

CREATE INDEX job_listing_author_idx ON public.job_listing USING btree (author_handle);


--
-- Name: job_listing_kind_idx; Type: INDEX; Schema: public; Owner: -
--

CREATE INDEX job_listing_kind_idx ON public.job_listing USING btree (kind, status, created_at DESC);


--
-- Name: live_event_sort_idx; Type: INDEX; Schema: public; Owner: -
--

CREATE INDEX live_event_sort_idx ON public.live_event USING btree (sort_order);


--
-- Name: okeye4_join_req_lobby_idx; Type: INDEX; Schema: public; Owner: -
--

CREATE INDEX okeye4_join_req_lobby_idx ON public.okeye4_join_request USING btree (lobby_id);


--
-- Name: okeye4_lobby_status_idx; Type: INDEX; Schema: public; Owner: -
--

CREATE INDEX okeye4_lobby_status_idx ON public.okeye4_lobby USING btree (status, created_at DESC);


--
-- Name: post_author_idx; Type: INDEX; Schema: public; Owner: -
--

CREATE INDEX post_author_idx ON public.post USING btree (author_handle);


--
-- Name: post_created_idx; Type: INDEX; Schema: public; Owner: -
--

CREATE INDEX post_created_idx ON public.post USING btree (created_at DESC);


--
-- Name: post_parent_idx; Type: INDEX; Schema: public; Owner: -
--

CREATE INDEX post_parent_idx ON public.post USING btree (parent_id, created_at);


--
-- Name: post_reaction_handle_idx; Type: INDEX; Schema: public; Owner: -
--

CREATE INDEX post_reaction_handle_idx ON public.post_reaction USING btree (handle);


--
-- Name: pwd_reset_token_idx; Type: INDEX; Schema: public; Owner: -
--

CREATE INDEX pwd_reset_token_idx ON public.password_reset_token USING btree (token, used);


--
-- Name: pwd_reset_user_idx; Type: INDEX; Schema: public; Owner: -
--

CREATE INDEX pwd_reset_user_idx ON public.password_reset_token USING btree (user_id);


--
-- Name: spring_session_ix1; Type: INDEX; Schema: public; Owner: -
--

CREATE UNIQUE INDEX spring_session_ix1 ON public.spring_session USING btree (session_id);


--
-- Name: spring_session_ix2; Type: INDEX; Schema: public; Owner: -
--

CREATE INDEX spring_session_ix2 ON public.spring_session USING btree (expiry_time);


--
-- Name: spring_session_ix3; Type: INDEX; Schema: public; Owner: -
--

CREATE INDEX spring_session_ix3 ON public.spring_session USING btree (principal_name);


--
-- Name: taxi_lobby_created_idx; Type: INDEX; Schema: public; Owner: -
--

CREATE INDEX taxi_lobby_created_idx ON public.taxi_lobby USING btree (created_at DESC);


--
-- Name: taxi_lobby_dest_idx; Type: INDEX; Schema: public; Owner: -
--

CREATE INDEX taxi_lobby_dest_idx ON public.taxi_lobby USING btree (destination, created_at DESC);


--
-- Name: taxi_lobby_member_lobby_idx; Type: INDEX; Schema: public; Owner: -
--

CREATE INDEX taxi_lobby_member_lobby_idx ON public.taxi_lobby_member USING btree (lobby_id);


--
-- Name: taxi_lobby_member_user_idx; Type: INDEX; Schema: public; Owner: -
--

CREATE INDEX taxi_lobby_member_user_idx ON public.taxi_lobby_member USING btree (user_handle);


--
-- Name: taxi_lobby_status_idx; Type: INDEX; Schema: public; Owner: -
--

CREATE INDEX taxi_lobby_status_idx ON public.taxi_lobby USING btree (status, created_at DESC);


--
-- Name: uploaded_image_owner_idx; Type: INDEX; Schema: public; Owner: -
--

CREATE INDEX uploaded_image_owner_idx ON public.uploaded_image USING btree (owner_handle, created_at);


--
-- Name: user_follow_followee_idx; Type: INDEX; Schema: public; Owner: -
--

CREATE INDEX user_follow_followee_idx ON public.user_follow USING btree (followee_id);


--
-- Name: venue_checkin_handle_idx; Type: INDEX; Schema: public; Owner: -
--

CREATE INDEX venue_checkin_handle_idx ON public.venue_checkin USING btree (handle);


--
-- Name: venue_checkin_item_idx; Type: INDEX; Schema: public; Owner: -
--

CREATE INDEX venue_checkin_item_idx ON public.venue_checkin USING btree (item_id, checked_in_at DESC);


--
-- Name: venue_claim_item_idx; Type: INDEX; Schema: public; Owner: -
--

CREATE INDEX venue_claim_item_idx ON public.venue_claim_request USING btree (item_id);


--
-- Name: venue_claim_status_idx; Type: INDEX; Schema: public; Owner: -
--

CREATE INDEX venue_claim_status_idx ON public.venue_claim_request USING btree (status);


--
-- Name: venue_claim_user_idx; Type: INDEX; Schema: public; Owner: -
--

CREATE INDEX venue_claim_user_idx ON public.venue_claim_request USING btree (user_handle);


--
-- Name: campus_note_like campus_note_like_note_id_fkey; Type: FK CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.campus_note_like
    ADD CONSTRAINT campus_note_like_note_id_fkey FOREIGN KEY (note_id) REFERENCES public.campus_note(id) ON DELETE CASCADE;


--
-- Name: confession_comment confession_comment_confession_id_fkey; Type: FK CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.confession_comment
    ADD CONSTRAINT confession_comment_confession_id_fkey FOREIGN KEY (confession_id) REFERENCES public.confession(id) ON DELETE CASCADE;


--
-- Name: confession_reaction confession_reaction_confession_id_fkey; Type: FK CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.confession_reaction
    ADD CONSTRAINT confession_reaction_confession_id_fkey FOREIGN KEY (confession_id) REFERENCES public.confession(id) ON DELETE CASCADE;


--
-- Name: notification_user_state notification_user_state_notification_id_fkey; Type: FK CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.notification_user_state
    ADD CONSTRAINT notification_user_state_notification_id_fkey FOREIGN KEY (notification_id) REFERENCES public.app_notification(id) ON DELETE CASCADE;


--
-- Name: okeye4_join_request okeye4_join_request_lobby_id_fkey; Type: FK CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.okeye4_join_request
    ADD CONSTRAINT okeye4_join_request_lobby_id_fkey FOREIGN KEY (lobby_id) REFERENCES public.okeye4_lobby(id) ON DELETE CASCADE;


--
-- Name: password_reset_token password_reset_token_user_id_fkey; Type: FK CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.password_reset_token
    ADD CONSTRAINT password_reset_token_user_id_fkey FOREIGN KEY (user_id) REFERENCES public.app_user(id) ON DELETE CASCADE;


--
-- Name: post post_parent_id_fkey; Type: FK CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.post
    ADD CONSTRAINT post_parent_id_fkey FOREIGN KEY (parent_id) REFERENCES public.post(id) ON DELETE CASCADE;


--
-- Name: post_reaction post_reaction_post_id_fkey; Type: FK CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.post_reaction
    ADD CONSTRAINT post_reaction_post_id_fkey FOREIGN KEY (post_id) REFERENCES public.post(id) ON DELETE CASCADE;


--
-- Name: spring_session_attributes spring_session_attributes_fk; Type: FK CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.spring_session_attributes
    ADD CONSTRAINT spring_session_attributes_fk FOREIGN KEY (session_primary_id) REFERENCES public.spring_session(primary_id) ON DELETE CASCADE;


--
-- Name: taxi_lobby_member taxi_lobby_member_lobby_id_fkey; Type: FK CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.taxi_lobby_member
    ADD CONSTRAINT taxi_lobby_member_lobby_id_fkey FOREIGN KEY (lobby_id) REFERENCES public.taxi_lobby(id) ON DELETE CASCADE;


--
-- Name: user_follow user_follow_followee_id_fkey; Type: FK CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.user_follow
    ADD CONSTRAINT user_follow_followee_id_fkey FOREIGN KEY (followee_id) REFERENCES public.app_user(id) ON DELETE CASCADE;


--
-- Name: user_follow user_follow_follower_id_fkey; Type: FK CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.user_follow
    ADD CONSTRAINT user_follow_follower_id_fkey FOREIGN KEY (follower_id) REFERENCES public.app_user(id) ON DELETE CASCADE;


--
-- PostgreSQL database dump complete
--


