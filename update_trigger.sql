CREATE OR REPLACE FUNCTION fn_otomatisasi_penjurnalan()
RETURNS TRIGGER AS $$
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
$$ LANGUAGE plpgsql;
