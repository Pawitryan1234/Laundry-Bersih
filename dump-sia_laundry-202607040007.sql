--
-- PostgreSQL database dump
--

\restrict YkDewYUC8P2kGuyIole6Q9h6kV3rAC13TqDUQjs8gzcJA44568w7bxgswEgdjtI

-- Dumped from database version 18.4
-- Dumped by pg_dump version 18.4

-- Started on 2026-07-04 00:07:33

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
-- TOC entry 226 (class 1255 OID 24640)
-- Name: fn_hapus_jurnal_otomatis(); Type: FUNCTION; Schema: public; Owner: postgres
--

CREATE FUNCTION public.fn_hapus_jurnal_otomatis() RETURNS trigger
    LANGUAGE plpgsql
    AS $$
BEGIN
    DELETE FROM t_jurnal WHERE no_referensi = 'TRX-' || OLD.id_transaksi;
    RETURN OLD;
END;
$$;


ALTER FUNCTION public.fn_hapus_jurnal_otomatis() OWNER TO postgres;

--
-- TOC entry 231 (class 1255 OID 24638)
-- Name: fn_otomatisasi_penjurnalan(); Type: FUNCTION; Schema: public; Owner: postgres
--

CREATE FUNCTION public.fn_otomatisasi_penjurnalan() RETURNS trigger
    LANGUAGE plpgsql
    AS $$
DECLARE
    v_id_jurnal INT;
BEGIN
    -- Langkah A: Buat Header Jurnal otomatis
    INSERT INTO t_jurnal (tanggal, keterangan, no_referensi)
    VALUES (NEW.tanggal, NEW.keterangan, 'TRX-' || NEW.id_transaksi)
    RETURNING id_jurnal INTO v_id_jurnal;

    -- Langkah B: Logika Penjurnalan Berdasarkan Jenis Transaksi
    IF NEW.jenis_transaksi = 'Setoran Modal' THEN
        -- Kas bertambah (Debit: 101), Modal bertambah (Kredit: 301)
        INSERT INTO t_jurnal_detail (id_jurnal, kode_akun, debit, kredit) VALUES (v_id_jurnal, 101, NEW.nominal, 0);
        INSERT INTO t_jurnal_detail (id_jurnal, kode_akun, debit, kredit) VALUES (v_id_jurnal, 301, 0, NEW.nominal);

    ELSIF NEW.jenis_transaksi = 'Pembelian Mesin Cuci Tunai' THEN
        -- Mesin Cuci bertambah (Debit: 104), Kas berkurang (Kredit: 101)
        INSERT INTO t_jurnal_detail (id_jurnal, kode_akun, debit, kredit) VALUES (v_id_jurnal, 104, NEW.nominal, 0);
        INSERT INTO t_jurnal_detail (id_jurnal, kode_akun, debit, kredit) VALUES (v_id_jurnal, 101, 0, NEW.nominal);

    ELSIF NEW.jenis_transaksi = 'Pembelian Perlengkapan Kredit' THEN
        -- Perlengkapan bertambah (Debit: 103), Utang bertambah (Kredit: 201)
        INSERT INTO t_jurnal_detail (id_jurnal, kode_akun, debit, kredit) VALUES (v_id_jurnal, 103, NEW.nominal, 0);
        INSERT INTO t_jurnal_detail (id_jurnal, kode_akun, debit, kredit) VALUES (v_id_jurnal, 201, 0, NEW.nominal);

    ELSIF NEW.jenis_transaksi = 'Pendapatan Jasa Laundry' THEN
        -- Kas bertambah (Debit: 101), Pendapatan bertambah (Kredit: 401)
        INSERT INTO t_jurnal_detail (id_jurnal, kode_akun, debit, kredit) VALUES (v_id_jurnal, 101, NEW.nominal, 0);
        INSERT INTO t_jurnal_detail (id_jurnal, kode_akun, debit, kredit) VALUES (v_id_jurnal, 401, 0, NEW.nominal);

    ELSIF NEW.jenis_transaksi = 'Beban Gaji' THEN
        -- Beban Gaji bertambah (Debit: 503), Kas berkurang (Kredit: 101)
        INSERT INTO t_jurnal_detail (id_jurnal, kode_akun, debit, kredit) VALUES (v_id_jurnal, 503, NEW.nominal, 0);
        INSERT INTO t_jurnal_detail (id_jurnal, kode_akun, debit, kredit) VALUES (v_id_jurnal, 101, 0, NEW.nominal);

    ELSIF NEW.jenis_transaksi = 'Beban Sewa' THEN
        -- Beban Sewa bertambah (Debit: 501), Kas berkurang (Kredit: 101)
        INSERT INTO t_jurnal_detail (id_jurnal, kode_akun, debit, kredit) VALUES (v_id_jurnal, 501, NEW.nominal, 0);
        INSERT INTO t_jurnal_detail (id_jurnal, kode_akun, debit, kredit) VALUES (v_id_jurnal, 101, 0, NEW.nominal);

    ELSIF NEW.jenis_transaksi = 'Beban Listrik dan Air' THEN
        -- Beban Listrik & Air bertambah (Debit: 502), Kas berkurang (Kredit: 101)
        INSERT INTO t_jurnal_detail (id_jurnal, kode_akun, debit, kredit) VALUES (v_id_jurnal, 502, NEW.nominal, 0);
        INSERT INTO t_jurnal_detail (id_jurnal, kode_akun, debit, kredit) VALUES (v_id_jurnal, 101, 0, NEW.nominal);

    ELSIF NEW.jenis_transaksi = 'Beban Transport' THEN
        -- Beban Transport bertambah (Debit: 504), Kas berkurang (Kredit: 101)
        INSERT INTO t_jurnal_detail (id_jurnal, kode_akun, debit, kredit) VALUES (v_id_jurnal, 504, NEW.nominal, 0);
        INSERT INTO t_jurnal_detail (id_jurnal, kode_akun, debit, kredit) VALUES (v_id_jurnal, 101, 0, NEW.nominal);

    ELSIF NEW.jenis_transaksi = 'Prive' THEN
        -- Prive bertambah (Debit: 302), Kas berkurang (Kredit: 101)
        INSERT INTO t_jurnal_detail (id_jurnal, kode_akun, debit, kredit) VALUES (v_id_jurnal, 302, NEW.nominal, 0);
        INSERT INTO t_jurnal_detail (id_jurnal, kode_akun, debit, kredit) VALUES (v_id_jurnal, 101, 0, NEW.nominal);

    ELSE
        RAISE EXCEPTION 'Jenis transaksi "%" tidak valid atau belum dikonfigurasi dalam sistem database!', NEW.jenis_transaksi;
    END IF;

    RETURN NEW;
END;
$$;


ALTER FUNCTION public.fn_otomatisasi_penjurnalan() OWNER TO postgres;

SET default_tablespace = '';

SET default_table_access_method = heap;

--
-- TOC entry 219 (class 1259 OID 24577)
-- Name: m_akun; Type: TABLE; Schema: public; Owner: postgres
--

CREATE TABLE public.m_akun (
    kode_akun integer NOT NULL,
    nama_akun character varying(100) NOT NULL,
    kategori character varying(50) NOT NULL,
    saldo_normal character varying(10) NOT NULL,
    CONSTRAINT m_akun_kategori_check CHECK (((kategori)::text = ANY ((ARRAY['Aset'::character varying, 'Liabilitas'::character varying, 'Ekuitas'::character varying, 'Pendapatan'::character varying, 'Beban'::character varying])::text[]))),
    CONSTRAINT m_akun_saldo_normal_check CHECK (((saldo_normal)::text = ANY ((ARRAY['Debit'::character varying, 'Kredit'::character varying])::text[])))
);


ALTER TABLE public.m_akun OWNER TO postgres;

--
-- TOC entry 223 (class 1259 OID 24604)
-- Name: t_jurnal; Type: TABLE; Schema: public; Owner: postgres
--

CREATE TABLE public.t_jurnal (
    id_jurnal integer NOT NULL,
    tanggal date NOT NULL,
    keterangan text,
    no_referensi character varying(50)
);


ALTER TABLE public.t_jurnal OWNER TO postgres;

--
-- TOC entry 225 (class 1259 OID 24615)
-- Name: t_jurnal_detail; Type: TABLE; Schema: public; Owner: postgres
--

CREATE TABLE public.t_jurnal_detail (
    id_detail integer NOT NULL,
    id_jurnal integer,
    kode_akun integer,
    debit numeric(15,2) DEFAULT 0,
    kredit numeric(15,2) DEFAULT 0,
    CONSTRAINT t_jurnal_detail_debit_check CHECK ((debit >= (0)::numeric)),
    CONSTRAINT t_jurnal_detail_kredit_check CHECK ((kredit >= (0)::numeric))
);


ALTER TABLE public.t_jurnal_detail OWNER TO postgres;

--
-- TOC entry 224 (class 1259 OID 24614)
-- Name: t_jurnal_detail_id_detail_seq; Type: SEQUENCE; Schema: public; Owner: postgres
--

CREATE SEQUENCE public.t_jurnal_detail_id_detail_seq
    AS integer
    START WITH 1
    INCREMENT BY 1
    NO MINVALUE
    NO MAXVALUE
    CACHE 1;


ALTER SEQUENCE public.t_jurnal_detail_id_detail_seq OWNER TO postgres;

--
-- TOC entry 4955 (class 0 OID 0)
-- Dependencies: 224
-- Name: t_jurnal_detail_id_detail_seq; Type: SEQUENCE OWNED BY; Schema: public; Owner: postgres
--

ALTER SEQUENCE public.t_jurnal_detail_id_detail_seq OWNED BY public.t_jurnal_detail.id_detail;


--
-- TOC entry 222 (class 1259 OID 24603)
-- Name: t_jurnal_id_jurnal_seq; Type: SEQUENCE; Schema: public; Owner: postgres
--

CREATE SEQUENCE public.t_jurnal_id_jurnal_seq
    AS integer
    START WITH 1
    INCREMENT BY 1
    NO MINVALUE
    NO MAXVALUE
    CACHE 1;


ALTER SEQUENCE public.t_jurnal_id_jurnal_seq OWNER TO postgres;

--
-- TOC entry 4956 (class 0 OID 0)
-- Dependencies: 222
-- Name: t_jurnal_id_jurnal_seq; Type: SEQUENCE OWNED BY; Schema: public; Owner: postgres
--

ALTER SEQUENCE public.t_jurnal_id_jurnal_seq OWNED BY public.t_jurnal.id_jurnal;


--
-- TOC entry 221 (class 1259 OID 24589)
-- Name: t_transaksi_operasional; Type: TABLE; Schema: public; Owner: postgres
--

CREATE TABLE public.t_transaksi_operasional (
    id_transaksi integer NOT NULL,
    tanggal date DEFAULT CURRENT_DATE NOT NULL,
    jenis_transaksi character varying(100) NOT NULL,
    nominal numeric(15,2) NOT NULL,
    keterangan text,
    CONSTRAINT t_transaksi_operasional_nominal_check CHECK ((nominal > (0)::numeric))
);


ALTER TABLE public.t_transaksi_operasional OWNER TO postgres;

--
-- TOC entry 220 (class 1259 OID 24588)
-- Name: t_transaksi_operasional_id_transaksi_seq; Type: SEQUENCE; Schema: public; Owner: postgres
--

CREATE SEQUENCE public.t_transaksi_operasional_id_transaksi_seq
    AS integer
    START WITH 1
    INCREMENT BY 1
    NO MINVALUE
    NO MAXVALUE
    CACHE 1;


ALTER SEQUENCE public.t_transaksi_operasional_id_transaksi_seq OWNER TO postgres;

--
-- TOC entry 4957 (class 0 OID 0)
-- Dependencies: 220
-- Name: t_transaksi_operasional_id_transaksi_seq; Type: SEQUENCE OWNED BY; Schema: public; Owner: postgres
--

ALTER SEQUENCE public.t_transaksi_operasional_id_transaksi_seq OWNED BY public.t_transaksi_operasional.id_transaksi;


--
-- TOC entry 4773 (class 2604 OID 24607)
-- Name: t_jurnal id_jurnal; Type: DEFAULT; Schema: public; Owner: postgres
--

ALTER TABLE ONLY public.t_jurnal ALTER COLUMN id_jurnal SET DEFAULT nextval('public.t_jurnal_id_jurnal_seq'::regclass);


--
-- TOC entry 4774 (class 2604 OID 24618)
-- Name: t_jurnal_detail id_detail; Type: DEFAULT; Schema: public; Owner: postgres
--

ALTER TABLE ONLY public.t_jurnal_detail ALTER COLUMN id_detail SET DEFAULT nextval('public.t_jurnal_detail_id_detail_seq'::regclass);


--
-- TOC entry 4771 (class 2604 OID 24592)
-- Name: t_transaksi_operasional id_transaksi; Type: DEFAULT; Schema: public; Owner: postgres
--

ALTER TABLE ONLY public.t_transaksi_operasional ALTER COLUMN id_transaksi SET DEFAULT nextval('public.t_transaksi_operasional_id_transaksi_seq'::regclass);


--
-- TOC entry 4943 (class 0 OID 24577)
-- Dependencies: 219
-- Data for Name: m_akun; Type: TABLE DATA; Schema: public; Owner: postgres
--

INSERT INTO public.m_akun VALUES (102, 'Piutang Usaha', 'Aset', 'Debit');
INSERT INTO public.m_akun VALUES (103, 'Perlengkapan Laundry', 'Aset', 'Debit');
INSERT INTO public.m_akun VALUES (104, 'Mesin Cuci', 'Aset', 'Debit');
INSERT INTO public.m_akun VALUES (201, 'Utang Usaha', 'Liabilitas', 'Kredit');
INSERT INTO public.m_akun VALUES (301, 'Modal Pemilik', 'Ekuitas', 'Kredit');
INSERT INTO public.m_akun VALUES (302, 'Prive', 'Ekuitas', 'Debit');
INSERT INTO public.m_akun VALUES (401, 'Pendapatan Jasa Laundry', 'Pendapatan', 'Kredit');
INSERT INTO public.m_akun VALUES (501, 'Beban Sewa', 'Beban', 'Debit');
INSERT INTO public.m_akun VALUES (502, 'Beban Listrik dan Air', 'Beban', 'Debit');
INSERT INTO public.m_akun VALUES (504, 'Beban Transport', 'Beban', 'Debit');
INSERT INTO public.m_akun VALUES (101, 'Kas', 'Ekuitas', 'Kredit');
INSERT INTO public.m_akun VALUES (503, 'Beban Gaji', 'Beban', 'Debit');


--
-- TOC entry 4947 (class 0 OID 24604)
-- Dependencies: 223
-- Data for Name: t_jurnal; Type: TABLE DATA; Schema: public; Owner: postgres
--

INSERT INTO public.t_jurnal VALUES (1, '2026-04-01', 'Modal awal usaha Laundry Bersih Cepat', 'TRX-1');
INSERT INTO public.t_jurnal VALUES (2, '2026-04-02', 'Beli mesin cuci merk LG 2 unit', 'TRX-2');
INSERT INTO public.t_jurnal VALUES (3, '2026-04-05', 'Pendapatan operasional minggu pertama', 'TRX-3');
INSERT INTO public.t_jurnal VALUES (4, '2026-04-10', 'Gaji staff operasional laundry', 'TRX-4');
INSERT INTO public.t_jurnal VALUES (6, '2026-04-01', 'Modal awal usaha Laundry Bersih Cepat', 'TRX-6');


--
-- TOC entry 4949 (class 0 OID 24615)
-- Dependencies: 225
-- Data for Name: t_jurnal_detail; Type: TABLE DATA; Schema: public; Owner: postgres
--

INSERT INTO public.t_jurnal_detail VALUES (1, 1, 101, 50000000.00, 0.00);
INSERT INTO public.t_jurnal_detail VALUES (2, 1, 301, 0.00, 50000000.00);
INSERT INTO public.t_jurnal_detail VALUES (3, 2, 104, 20000000.00, 0.00);
INSERT INTO public.t_jurnal_detail VALUES (4, 2, 101, 0.00, 20000000.00);
INSERT INTO public.t_jurnal_detail VALUES (5, 3, 101, 13200000.00, 0.00);
INSERT INTO public.t_jurnal_detail VALUES (6, 3, 401, 0.00, 13200000.00);
INSERT INTO public.t_jurnal_detail VALUES (7, 4, 503, 2500000.00, 0.00);
INSERT INTO public.t_jurnal_detail VALUES (8, 4, 101, 0.00, 2500000.00);
INSERT INTO public.t_jurnal_detail VALUES (9, 6, 101, 4000000.00, 0.00);
INSERT INTO public.t_jurnal_detail VALUES (10, 6, 301, 0.00, 4000000.00);


--
-- TOC entry 4945 (class 0 OID 24589)
-- Dependencies: 221
-- Data for Name: t_transaksi_operasional; Type: TABLE DATA; Schema: public; Owner: postgres
--

INSERT INTO public.t_transaksi_operasional VALUES (1, '2026-04-01', 'Setoran Modal', 50000000.00, 'Modal awal usaha Laundry Bersih Cepat');
INSERT INTO public.t_transaksi_operasional VALUES (2, '2026-04-02', 'Pembelian Mesin Cuci Tunai', 20000000.00, 'Beli mesin cuci merk LG 2 unit');
INSERT INTO public.t_transaksi_operasional VALUES (3, '2026-04-05', 'Pendapatan Jasa Laundry', 13200000.00, 'Pendapatan operasional minggu pertama');
INSERT INTO public.t_transaksi_operasional VALUES (4, '2026-04-10', 'Beban Gaji', 2500000.00, 'Gaji staff operasional laundry');
INSERT INTO public.t_transaksi_operasional VALUES (6, '2026-04-01', 'Setoran Modal', 4000000.00, 'Modal awal usaha Laundry Bersih Cepat');


--
-- TOC entry 4958 (class 0 OID 0)
-- Dependencies: 224
-- Name: t_jurnal_detail_id_detail_seq; Type: SEQUENCE SET; Schema: public; Owner: postgres
--

SELECT pg_catalog.setval('public.t_jurnal_detail_id_detail_seq', 16, true);


--
-- TOC entry 4959 (class 0 OID 0)
-- Dependencies: 222
-- Name: t_jurnal_id_jurnal_seq; Type: SEQUENCE SET; Schema: public; Owner: postgres
--

SELECT pg_catalog.setval('public.t_jurnal_id_jurnal_seq', 9, true);


--
-- TOC entry 4960 (class 0 OID 0)
-- Dependencies: 220
-- Name: t_transaksi_operasional_id_transaksi_seq; Type: SEQUENCE SET; Schema: public; Owner: postgres
--

SELECT pg_catalog.setval('public.t_transaksi_operasional_id_transaksi_seq', 9, true);


--
-- TOC entry 4783 (class 2606 OID 24587)
-- Name: m_akun m_akun_pkey; Type: CONSTRAINT; Schema: public; Owner: postgres
--

ALTER TABLE ONLY public.m_akun
    ADD CONSTRAINT m_akun_pkey PRIMARY KEY (kode_akun);


--
-- TOC entry 4791 (class 2606 OID 24625)
-- Name: t_jurnal_detail t_jurnal_detail_pkey; Type: CONSTRAINT; Schema: public; Owner: postgres
--

ALTER TABLE ONLY public.t_jurnal_detail
    ADD CONSTRAINT t_jurnal_detail_pkey PRIMARY KEY (id_detail);


--
-- TOC entry 4787 (class 2606 OID 24613)
-- Name: t_jurnal t_jurnal_pkey; Type: CONSTRAINT; Schema: public; Owner: postgres
--

ALTER TABLE ONLY public.t_jurnal
    ADD CONSTRAINT t_jurnal_pkey PRIMARY KEY (id_jurnal);


--
-- TOC entry 4785 (class 2606 OID 24602)
-- Name: t_transaksi_operasional t_transaksi_operasional_pkey; Type: CONSTRAINT; Schema: public; Owner: postgres
--

ALTER TABLE ONLY public.t_transaksi_operasional
    ADD CONSTRAINT t_transaksi_operasional_pkey PRIMARY KEY (id_transaksi);


--
-- TOC entry 4788 (class 1259 OID 24637)
-- Name: idx_jurnal_detail_akun; Type: INDEX; Schema: public; Owner: postgres
--

CREATE INDEX idx_jurnal_detail_akun ON public.t_jurnal_detail USING btree (kode_akun);


--
-- TOC entry 4789 (class 1259 OID 24636)
-- Name: idx_jurnal_detail_id; Type: INDEX; Schema: public; Owner: postgres
--

CREATE INDEX idx_jurnal_detail_id ON public.t_jurnal_detail USING btree (id_jurnal);


--
-- TOC entry 4794 (class 2620 OID 24641)
-- Name: t_transaksi_operasional trg_after_delete_transaksi; Type: TRIGGER; Schema: public; Owner: postgres
--

CREATE TRIGGER trg_after_delete_transaksi AFTER DELETE ON public.t_transaksi_operasional FOR EACH ROW EXECUTE FUNCTION public.fn_hapus_jurnal_otomatis();


--
-- TOC entry 4795 (class 2620 OID 24639)
-- Name: t_transaksi_operasional trg_after_insert_transaksi; Type: TRIGGER; Schema: public; Owner: postgres
--

CREATE TRIGGER trg_after_insert_transaksi AFTER INSERT ON public.t_transaksi_operasional FOR EACH ROW EXECUTE FUNCTION public.fn_otomatisasi_penjurnalan();


--
-- TOC entry 4792 (class 2606 OID 24626)
-- Name: t_jurnal_detail t_jurnal_detail_id_jurnal_fkey; Type: FK CONSTRAINT; Schema: public; Owner: postgres
--

ALTER TABLE ONLY public.t_jurnal_detail
    ADD CONSTRAINT t_jurnal_detail_id_jurnal_fkey FOREIGN KEY (id_jurnal) REFERENCES public.t_jurnal(id_jurnal) ON DELETE CASCADE;


--
-- TOC entry 4793 (class 2606 OID 24631)
-- Name: t_jurnal_detail t_jurnal_detail_kode_akun_fkey; Type: FK CONSTRAINT; Schema: public; Owner: postgres
--

ALTER TABLE ONLY public.t_jurnal_detail
    ADD CONSTRAINT t_jurnal_detail_kode_akun_fkey FOREIGN KEY (kode_akun) REFERENCES public.m_akun(kode_akun) ON UPDATE CASCADE;


-- Completed on 2026-07-04 00:07:33

--
-- PostgreSQL database dump complete
--

\unrestrict YkDewYUC8P2kGuyIole6Q9h6kV3rAC13TqDUQjs8gzcJA44568w7bxgswEgdjtI

