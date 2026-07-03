from datetime import date
from decimal import Decimal

from flask import Flask, flash, redirect, render_template, request, url_for

from database import execute_query, execute_returning, fetch_all, fetch_one

app = Flask(__name__)
app.secret_key = "ganti-dengan-secret-key-anda"

JENIS_TRANSAKSI = [
    "Setoran Modal",
    "Pembelian Mesin Cuci Tunai",
    "Pembelian Perlengkapan Kredit",
    "Pendapatan Jasa Laundry",
    "Beban Gaji",
    "Beban Sewa",
    "Beban Listrik dan Air",
    "Beban Transport",
    "Prive",
]

KATEGORI_AKUN = ["Aset", "Kewajiban", "Ekuitas", "Pendapatan", "Beban"]
SALDO_NORMAL = ["Debit", "Kredit"]


def format_rupiah(value):
    if value is None:
        return "Rp 0"
    amount = Decimal(value)
    return f"Rp {amount:,.0f}".replace(",", ".")


app.jinja_env.filters["rupiah"] = format_rupiah
app.jinja_env.filters["abs"] = abs


def get_saldo_akun():
    """Hitung saldo setiap akun dari jurnal detail."""
    return fetch_all(
        """
        SELECT
            a.kode_akun,
            a.nama_akun,
            a.kategori,
            a.saldo_normal,
            COALESCE(SUM(d.debit), 0) AS total_debit,
            COALESCE(SUM(d.kredit), 0) AS total_kredit,
            CASE
                WHEN a.saldo_normal = 'Debit'
                    THEN COALESCE(SUM(d.debit), 0) - COALESCE(SUM(d.kredit), 0)
                ELSE COALESCE(SUM(d.kredit), 0) - COALESCE(SUM(d.debit), 0)
            END AS saldo
        FROM m_akun a
        LEFT JOIN t_jurnal_detail d ON a.kode_akun = d.kode_akun
        GROUP BY a.kode_akun, a.nama_akun, a.kategori, a.saldo_normal
        ORDER BY a.kode_akun
        """
    )


def get_ringkasan_keuangan():
    saldo_akun = get_saldo_akun()
    total_pendapatan = sum(
        row["saldo"] for row in saldo_akun if row["kategori"] == "Pendapatan"
    )
    total_beban = sum(row["saldo"] for row in saldo_akun if row["kategori"] == "Beban")
    total_aset = sum(row["saldo"] for row in saldo_akun if row["kategori"] == "Aset")
    total_kewajiban = sum(
        row["saldo"] for row in saldo_akun if row["kategori"] == "Kewajiban"
    )
    total_ekuitas = sum(
        row["saldo"] for row in saldo_akun if row["kategori"] == "Ekuitas"
    )
    laba_bersih = total_pendapatan - total_beban

    return {
        "total_pendapatan": total_pendapatan,
        "total_beban": total_beban,
        "laba_bersih": laba_bersih,
        "total_aset": total_aset,
        "total_kewajiban": total_kewajiban,
        "total_ekuitas": total_ekuitas,
    }


@app.route("/")
def dashboard():
    ringkasan = get_ringkasan_keuangan()
    transaksi_terbaru = fetch_all(
        """
        SELECT id_transaksi, tanggal, jenis_transaksi, nominal, keterangan
        FROM t_transaksi_operasional
        ORDER BY tanggal DESC, id_transaksi DESC
        LIMIT 5
        """
    )
    jurnal_terbaru = fetch_all(
        """
        SELECT id_jurnal, tanggal, keterangan, no_referensi
        FROM t_jurnal
        ORDER BY tanggal DESC, id_jurnal DESC
        LIMIT 5
        """
    )
    total_akun = fetch_one("SELECT COUNT(*) AS jumlah FROM m_akun")
    total_transaksi = fetch_one("SELECT COUNT(*) AS jumlah FROM t_transaksi_operasional")

    return render_template(
        "dashboard.html",
        ringkasan=ringkasan,
        transaksi_terbaru=transaksi_terbaru,
        jurnal_terbaru=jurnal_terbaru,
        total_akun=total_akun["jumlah"],
        total_transaksi=total_transaksi["jumlah"],
    )


@app.route("/akun", methods=["GET", "POST"])
def akun():
    if request.method == "POST":
        kode_akun = request.form.get("kode_akun", "").strip()
        nama_akun = request.form.get("nama_akun", "").strip()
        kategori = request.form.get("kategori", "").strip()
        saldo_normal = request.form.get("saldo_normal", "").strip()

        if not all([kode_akun, nama_akun, kategori, saldo_normal]):
            flash("Semua field wajib diisi.", "error")
            return redirect(url_for("akun"))

        if kategori not in KATEGORI_AKUN or saldo_normal not in SALDO_NORMAL:
            flash("Kategori atau saldo normal tidak valid.", "error")
            return redirect(url_for("akun"))

        existing = fetch_one(
            "SELECT kode_akun FROM m_akun WHERE kode_akun = %s", (kode_akun,)
        )
        if existing:
            flash(f"Akun dengan kode {kode_akun} sudah ada.", "error")
            return redirect(url_for("akun"))

        execute_query(
            """
            INSERT INTO m_akun (kode_akun, nama_akun, kategori, saldo_normal)
            VALUES (%s, %s, %s, %s)
            """,
            (kode_akun, nama_akun, kategori, saldo_normal),
        )
        flash("Akun berhasil ditambahkan.", "success")
        return redirect(url_for("akun"))

    daftar_akun = fetch_all(
        """
        SELECT kode_akun, nama_akun, kategori, saldo_normal
        FROM m_akun
        ORDER BY kode_akun
        """
    )
    return render_template(
        "akun.html",
        daftar_akun=daftar_akun,
        kategori_akun=KATEGORI_AKUN,
        saldo_normal=SALDO_NORMAL,
    )


@app.route("/akun/<kode_akun>/edit", methods=["GET", "POST"])
def edit_akun(kode_akun):
    akun_data = fetch_one(
        """
        SELECT kode_akun, nama_akun, kategori, saldo_normal
        FROM m_akun WHERE kode_akun = %s
        """,
        (kode_akun,),
    )
    if not akun_data:
        flash("Akun tidak ditemukan.", "error")
        return redirect(url_for("akun"))

    if request.method == "POST":
        nama_akun = request.form.get("nama_akun", "").strip()
        kategori = request.form.get("kategori", "").strip()
        saldo_normal = request.form.get("saldo_normal", "").strip()

        if not all([nama_akun, kategori, saldo_normal]):
            flash("Semua field wajib diisi.", "error")
            return redirect(url_for("edit_akun", kode_akun=kode_akun))

        if kategori not in KATEGORI_AKUN or saldo_normal not in SALDO_NORMAL:
            flash("Kategori atau saldo normal tidak valid.", "error")
            return redirect(url_for("edit_akun", kode_akun=kode_akun))

        execute_query(
            """
            UPDATE m_akun
            SET nama_akun = %s, kategori = %s, saldo_normal = %s
            WHERE kode_akun = %s
            """,
            (nama_akun, kategori, saldo_normal, kode_akun),
        )
        flash("Akun berhasil diperbarui.", "success")
        return redirect(url_for("akun"))

    return render_template(
        "akun_edit.html",
        akun=akun_data,
        kategori_akun=KATEGORI_AKUN,
        saldo_normal=SALDO_NORMAL,
    )


@app.route("/akun/<kode_akun>/delete", methods=["POST"])
def delete_akun(kode_akun):
    used = fetch_one(
        "SELECT 1 FROM t_jurnal_detail WHERE kode_akun = %s LIMIT 1", (kode_akun,)
    )
    if used:
        flash("Akun tidak dapat dihapus karena sudah memiliki jurnal.", "error")
        return redirect(url_for("akun"))

    execute_query("DELETE FROM m_akun WHERE kode_akun = %s", (kode_akun,))
    flash("Akun berhasil dihapus.", "success")
    return redirect(url_for("akun"))


@app.route("/transaksi", methods=["GET", "POST"])
def transaksi():
    if request.method == "POST":
        tanggal = request.form.get("tanggal", "").strip()
        jenis_transaksi = request.form.get("jenis_transaksi", "").strip()
        nominal = request.form.get("nominal", "").strip()
        keterangan = request.form.get("keterangan", "").strip()

        if not all([tanggal, jenis_transaksi, nominal]):
            flash("Tanggal, jenis transaksi, dan nominal wajib diisi.", "error")
            return redirect(url_for("transaksi"))

        if jenis_transaksi not in JENIS_TRANSAKSI:
            flash("Jenis transaksi tidak valid.", "error")
            return redirect(url_for("transaksi"))

        try:
            nominal_value = Decimal(nominal)
            if nominal_value <= 0:
                raise ValueError
        except (ValueError, ArithmeticError):
            flash("Nominal harus berupa angka positif.", "error")
            return redirect(url_for("transaksi"))

        execute_returning(
            """
            INSERT INTO t_transaksi_operasional
                (tanggal, jenis_transaksi, nominal, keterangan)
            VALUES (%s, %s, %s, %s)
            RETURNING id_transaksi
            """,
            (tanggal, jenis_transaksi, nominal_value, keterangan or None),
        )
        flash(
            "Transaksi berhasil dicatat. Jurnal otomatis dibuat oleh trigger database.",
            "success",
        )
        return redirect(url_for("transaksi"))

    daftar_transaksi = fetch_all(
        """
        SELECT id_transaksi, tanggal, jenis_transaksi, nominal, keterangan
        FROM t_transaksi_operasional
        ORDER BY tanggal DESC, id_transaksi DESC
        """
    )

    jurnal_umum = fetch_all(
        """
        SELECT
            j.id_jurnal,
            j.tanggal,
            j.keterangan AS keterangan_jurnal,
            j.no_referensi,
            d.kode_akun,
            a.nama_akun,
            d.debit,
            d.kredit
        FROM t_jurnal j
        INNER JOIN t_jurnal_detail d ON j.id_jurnal = d.id_jurnal
        INNER JOIN m_akun a ON d.kode_akun = a.kode_akun
        ORDER BY j.tanggal DESC, j.id_jurnal DESC, d.id_detail ASC
        """
    )

    return render_template(
        "transaksi.html",
        daftar_transaksi=daftar_transaksi,
        jurnal_umum=jurnal_umum,
        jenis_transaksi=JENIS_TRANSAKSI,
        today=date.today().isoformat(),
    )


@app.route("/transaksi/<int:id_transaksi>/delete", methods=["POST"])
def delete_transaksi(id_transaksi):
    # Cari no_referensi jurnal terkait
    jurnal = fetch_one(
        "SELECT id_jurnal FROM t_jurnal WHERE no_referensi = %s",
        (f"TRX-{id_transaksi}",),
    )

    if jurnal:
        # Hapus detail jurnal dulu, lalu header jurnal
        execute_query(
            "DELETE FROM t_jurnal_detail WHERE id_jurnal = %s",
            (jurnal["id_jurnal"],),
        )
        execute_query(
            "DELETE FROM t_jurnal WHERE id_jurnal = %s",
            (jurnal["id_jurnal"],),
        )

    # Hapus transaksi
    execute_query(
        "DELETE FROM t_transaksi_operasional WHERE id_transaksi = %s",
        (id_transaksi,),
    )
    flash("Transaksi dan jurnal terkait berhasil dihapus.", "success")
    return redirect(url_for("transaksi"))


@app.route("/laporan")
def laporan():
    saldo_akun = get_saldo_akun()
    ringkasan = get_ringkasan_keuangan()

    pendapatan = [a for a in saldo_akun if a["kategori"] == "Pendapatan"]
    beban = [a for a in saldo_akun if a["kategori"] == "Beban"]
    aset = [a for a in saldo_akun if a["kategori"] == "Aset"]
    kewajiban = [a for a in saldo_akun if a["kategori"] == "Kewajiban"]
    ekuitas = [a for a in saldo_akun if a["kategori"] == "Ekuitas"]

    return render_template(
        "laporan.html",
        pendapatan=pendapatan,
        beban=beban,
        aset=aset,
        kewajiban=kewajiban,
        ekuitas=ekuitas,
        ringkasan=ringkasan,
    )


if __name__ == "__main__":
    app.run(debug=True, host="0.0.0.0", port=5000)
