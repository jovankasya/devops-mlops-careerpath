#!/usr/bin/env bash
# Menguji alur utama CareerPath pada aplikasi yang sedang berjalan.
# Test ini menambah akun, lamaran, dan lowongan contoh ke database.
# Jalankan hanya pada database uji.
# Pemakaian: BASE_URL=http://127.0.0.1:8080 bash tests/smoke-test.sh
set -u

BASE_URL="${BASE_URL:-http://127.0.0.1:8080}"
id="$(date +%s)$RANDOM"
password="uji-$id"
work=$(mktemp -d)
trap 'rm -rf "$work"' EXIT
failed=0

# check <nama> <status> <redirect atau teks halaman> <argumen curl...>
check() {
    local name=$1 want_status=$2 want_text=$3
    shift 3
    local result status redirect
    result=$(curl -s --max-time 20 -o "$work/body" -w '%{http_code} %{redirect_url}' "$@")
    status=${result%% *}
    redirect=${result#* }
    if [ "$status" = "$want_status" ] &&
        { [[ "$redirect" == *"$want_text"* ]] || grep -qF -- "$want_text" "$work/body"; } &&
        ! grep -qE '<b>(Warning|Notice|Deprecated|Fatal error)</b>' "$work/body"; then
        echo "PASS $name"
    else
        echo "FAIL $name (status $status, redirect '$redirect')"
        failed=$((failed + 1))
    fi
}

student="$work/student.cookie"
hrd="$work/hrd.cookie"

check "Dashboard menolak pengguna tanpa login" 302 "/login.php" "$BASE_URL/dashboard.php"
check "Registrasi mahasiswa" 302 "/dashboard.php" \
    -d "full_name=Mahasiswa Uji" -d "nim=$id" -d "email=mhs$id@example.com" \
    -d "university=Unisbank" -d "major=Sistem Informasi" -d "password=$password" \
    "$BASE_URL/register.php"
check "Login mahasiswa dengan password salah ditolak" 200 "tidak sesuai" \
    -d "login=1" -d "username=$id" -d "password=salah" "$BASE_URL/login.php"
check "Login mahasiswa dengan NIM" 302 "/dashboard.php" -c "$student" \
    -d "login=1" -d "username=$id" -d "password=$password" "$BASE_URL/login.php"
check "Dashboard mahasiswa" 200 "Mahasiswa Uji" -b "$student" "$BASE_URL/dashboard.php"
check "Daftar lowongan dari database" 200 "UI/UX Intern" -b "$student" "$BASE_URL/jobs.php"
check "Kirim lamaran" 302 "/application-progress.php" -b "$student" \
    -d "job_id=1" -d "cover_letter=Uji otomatis" "$BASE_URL/apply-process.php"
check "Lamaran ganda ditolak" 409 "sudah mengirim" -b "$student" \
    -d "job_id=1" "$BASE_URL/apply-process.php"
check "Logout mahasiswa" 302 "/login.php" -b "$student" "$BASE_URL/logout.php"
check "Dashboard tertutup setelah logout" 302 "/login.php" -b "$student" "$BASE_URL/dashboard.php"

check "Registrasi HRD" 302 "/hrd-dashboard.php" \
    -d "full_name=HRD Uji" -d "email=hrd$id@example.com" \
    -d "company_name=Perusahaan Uji $id" -d "sector=Teknologi" -d "password=$password" \
    "$BASE_URL/register-company.php"
check "Login HRD" 302 "/hrd-dashboard.php" -c "$hrd" \
    -d "email=hrd$id@example.com" -d "password=$password" "$BASE_URL/hrd-login.php"
check "Tambah lowongan" 302 "/hrd-jobs.php" -b "$hrd" \
    -d "posisi=QA Uji $id" -d "departemen=tech" -d "kuota=2" \
    -d "deskripsi=Uji" -d "kualifikasi=Uji" "$BASE_URL/process-add-job.php"
check "Lowongan baru tampil di portal HRD" 200 "QA Uji $id" -b "$hrd" "$BASE_URL/hrd-jobs.php"

echo "Test gagal: $failed"
[ "$failed" -eq 0 ]
