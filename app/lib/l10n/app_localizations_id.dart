// ignore: unused_import
import 'package:intl/intl.dart' as intl;

import 'app_localizations.dart';

// ignore_for_file: type=lint

/// The translations for Indonesian (`id`).
class AppLocalizationsId extends AppLocalizations {
  AppLocalizationsId([String locale = 'id']) : super(locale);

  @override
  String get appTitle => 'Abscondix';

  @override
  String get navLedger => 'Catatan';

  @override
  String get navItems => 'Barang';

  @override
  String get vltEmpty => 'Belum ada kredensial tersimpan';

  @override
  String get vltSharedBadge => 'Dibagikan keluarga';

  @override
  String get vltSharedReadonly =>
      'Entri yang dibagikan keluarga hanya-baca dan bisa disalin; suntingan dilakukan pemiliknya (kelola di Berbagi Keluarga)';

  @override
  String sharedBadgeN(Object n, Object name) {
    return '$name +$n';
  }

  @override
  String get sharedBadgeOwner => 'oleh ';

  @override
  String get loadingCategories => 'Memuat kategori…';

  @override
  String get shareTreeMemberHint =>
      'Tanda «Dibagikan pemilik» = cakupan milik pemilik grup (berlaku segrup); centang konten Anda sendiri di bawah untuk berbagi';

  @override
  String get shareTreeReadOnlyHint =>
      'Anggota hanya-baca: dapat melihat cakupan berbagi tetapi tidak mengubahnya';

  @override
  String shareScopeBulkOnTitle(Object name) {
    return 'Bagikan «$name»';
  }

  @override
  String get shareScopeBulkOnConfirm =>
      'Semua konten yang ada dan akan datang dalam cakupan ini akan dibagikan ke grup dan keluarga. Bagikan?';

  @override
  String shareScopeBulkOffTitle(Object name) {
    return 'Batalkan berbagi «$name»';
  }

  @override
  String get shareScopeBulkOffConfirm =>
      'Semua konten cakupan ini akan dikeluarkan dari grup dan keluarga tidak lagi melihatnya. Batalkan?';

  @override
  String get vltAdd => 'Tambah';

  @override
  String get vltEdit => 'Sunting kredensial';

  @override
  String get vltSite => 'Situs (mis. toko daring)';

  @override
  String get vltUsername => 'Nama pengguna';

  @override
  String get vltPassword => 'Kata sandi';

  @override
  String get vltTypePassword => 'Kata sandi';

  @override
  String get vltTypeIdCard => 'Dokumen';

  @override
  String get vltTypeTotp => '2FA';

  @override
  String get vltTypeBankCard => 'Kartu bank';

  @override
  String get vltTypeSshKey => 'Kunci SSH';

  @override
  String get vltSiteIdCard => 'Nama dokumen (mis. paspor)';

  @override
  String get vltSiteTotp => 'Layanan';

  @override
  String get vltSiteBankCard => 'Bank';

  @override
  String get vltSiteSshKey => 'Tujuan/host';

  @override
  String get vltUserHolder => 'Nama/pemegang';

  @override
  String get vltUserSsh => 'Nama pengguna';

  @override
  String get vltFieldNumber => 'Nomor dokumen';

  @override
  String get vltFieldTotpSecret => 'Rahasia TOTP (Base32)';

  @override
  String get vltFieldCardNo => 'Nomor kartu';

  @override
  String get vltFieldPrivateKey => 'Kunci privat';

  @override
  String get vltValidUntil => 'Berlaku hingga';

  @override
  String get vltIssuer => 'Penerbit';

  @override
  String get vltCardType => 'Jenis kartu (debit/kredit)';

  @override
  String get vltUrl => 'URL (opsional)';

  @override
  String get vltNote => 'Catatan (opsional)';

  @override
  String get vltGenerate => 'Buat';

  @override
  String get vltCheckOne => 'Periksa kebocoran';

  @override
  String get vltCheckAll => 'Periksa semua';

  @override
  String get vltCheckNone => 'Tidak ada entri kata sandi untuk diperiksa';

  @override
  String get vltSafe => 'Tidak ditemukan dalam kebocoran yang diketahui';

  @override
  String get vltCopy => 'Salin kata sandi';

  @override
  String get vltSaved => 'Tersimpan';

  @override
  String get vltUpdated => 'Diperbarui';

  @override
  String get vltLockedHint => 'Brankas terkunci — masukkan kata sandi utama';

  @override
  String get vltPlainWarning =>
      'E2EE nonaktif: kata sandi tersimpan sebagai teks biasa di perangkat ini. Aktifkan E2EE di Kelola.';

  @override
  String vltPwnedCount(Object n) {
    return '$n kata sandi ditemukan dalam kebocoran!';
  }

  @override
  String vltPwned(Object n) {
    return 'Bocor ($n kemunculan)';
  }

  @override
  String vltCopied(Object s) {
    return 'Tersalin — papan klip terhapus dalam $s dtk';
  }

  @override
  String get vltTotpWaitSecret =>
      'Masukkan rahasia yang valid untuk menampilkan kode langsung';

  @override
  String get vltTotpCopied => 'Tersalin';

  @override
  String get vltHealthEntry => 'Pemeriksaan kesehatan brankas';

  @override
  String vltHealthProgress(Object n, Object m) {
    return 'Memeriksa $n/$m …';
  }

  @override
  String vltCheckNetFail(Object n) {
    return '$n pemeriksaan gagal (jaringan)';
  }

  @override
  String get schEmpty => 'Belum ada agenda atau tugas';

  @override
  String get schAdd => 'Tambah';

  @override
  String get schEdit => 'Sunting agenda';

  @override
  String get schTitle => 'Judul';

  @override
  String get schTitleRequired => 'Judul tidak boleh kosong';

  @override
  String get schNote => 'Catatan (opsional)';

  @override
  String get schKind => 'Jenis';

  @override
  String get schKindTodo => 'Tugas';

  @override
  String get schKindEvent => 'Acara';

  @override
  String get schKindAnniversary => 'Ulang tahun';

  @override
  String get schRepeat => 'Ulangi';

  @override
  String get schRepeatLabel => 'Berulang';

  @override
  String get schRepNone => 'Tidak pernah';

  @override
  String get schRepDaily => 'Harian';

  @override
  String get schRepWeekly => 'Mingguan';

  @override
  String get schRepMonthly => 'Bulanan';

  @override
  String get schRepYearly => 'Tahunan';

  @override
  String get schRemind => 'Pengingat (dalam aplikasi)';

  @override
  String get schRemindOff => 'Mati';

  @override
  String schRemindAt(Object m) {
    return '$m mnt sebelum';
  }

  @override
  String get schOverdue => 'Terlambat';

  @override
  String get schToday => 'Hari ini';

  @override
  String get schUpcoming => 'Mendatang';

  @override
  String get schDone => 'Selesai';

  @override
  String get schAllDay => 'Sehari penuh';

  @override
  String schDatePick(Object d) {
    return 'Tanggal $d';
  }

  @override
  String schCountdown(Object d, Object h, Object m) {
    return 'dalam ${d}h ${h}j ${m}m';
  }

  @override
  String schCountdownHm(Object h, Object m) {
    return 'dalam ${h}j ${m}m';
  }

  @override
  String schCountdownM(Object m) {
    return 'dalam ${m}m';
  }

  @override
  String schRemindTooClose(Object m) {
    return 'Waktu pengingat sudah lewat atau terlalu dekat (tunggukan $m mnt) — pengingat tidak dipasang';
  }

  @override
  String get schNotifyFail =>
      'Gagal menjadwalkan pengingat (periksa izin notifikasi/alarm)';

  @override
  String monthShort(Object m) {
    return '$m';
  }

  @override
  String schStartsAt(Object time) {
    return 'mulai $time';
  }

  @override
  String schStartsAtDay(Object date) {
    return '$date (sehari penuh)';
  }

  @override
  String get navSchedule => 'Agenda';

  @override
  String get navVault => 'Brankas';

  @override
  String get privacyFirstAsk =>
      'Coba periksa privasi satu menit? (Kelola → Pertahanan privasi)';

  @override
  String get privacyFirstAskGo => 'Mulai';

  @override
  String get privacyFirstAskLater => 'Nanti';

  @override
  String get navManage => 'Kelola';

  @override
  String get navHealth => 'Kesehatan';

  @override
  String get navDashboard => 'Ikhtisar';

  @override
  String get navToday => 'Hari ini';

  @override
  String get cmdPaletteHint => 'Cari catatan… (Ctrl+K)';

  @override
  String get cmdActionsHeader => 'Perintah';

  @override
  String get cmdRecordsHeader => 'Catatan';

  @override
  String get cmdNoResult => 'Tidak ada hasil';

  @override
  String get cmdGoPrivacy => 'Data & keamanan';

  @override
  String get cmdGoSovereignty =>
      'Kedaulatan data (ekspor/transfer/tong sampah)';

  @override
  String get cmdGoCategory => 'Pusat kategori';

  @override
  String get paletteJumpGroup => 'Buka';

  @override
  String get paletteDomainSub => 'domain';

  @override
  String get paletteSettingsSub => 'pengaturan';

  @override
  String get insightEnable => 'Kartu wawasan';

  @override
  String get insightEnableDesc =>
      'Mesin aturan lokal (data tidak keluar dari perangkat); default nonaktif — saat aktif, temuan tampil di ikhtisar';

  @override
  String get insightParamDeficit => 'Bulan defisit beruntun';

  @override
  String get insightParamShare => 'Porsi satu kategori %';

  @override
  String get insightParamPile => 'Tumpukan agenda terlambat';

  @override
  String get insightParamMeds => 'Obat berakhir dalam hari';

  @override
  String get insightSaved => 'Parameter tersimpan dan diterapkan';

  @override
  String get insightParamsTitle => 'Parameter wawasan';

  @override
  String insRuleDeficit(Object n, Object cur) {
    return '$cur defisit $n bulan beruntun — periksa struktur pengeluaran';
  }

  @override
  String insRuleShare(Object cat, Object share) {
    return '「$cat」mengambil $share% pengeluaran bulan ini — cukup terpusat';
  }

  @override
  String insRuleWarranty(Object n) {
    return '$n barang dengan garansi segera berakhir — rencanakan';
  }

  @override
  String insRuleBorrow(Object n) {
    return '$n barang dipinjamkan telah/sudah jatuh tempo pengembalian';
  }

  @override
  String insRulePile(Object n) {
    return '$n agenda terlambat — bersihkan atau jadwalkan ulang';
  }

  @override
  String insRuleMeds(Object n, Object days) {
    return '$n rencana obat berakhir dalam $days hari';
  }

  @override
  String get accountsSectionTitle => 'Akun catatan';

  @override
  String get sectionBooks => 'Buku';

  @override
  String get newBook => 'Buku baru';

  @override
  String get newBookHint => 'mis. reimbursement, perjalanan';

  @override
  String get sectionCategories => 'Kategori';

  @override
  String get kindExpense => 'Pengeluaran';

  @override
  String get kindIncome => 'Pemasukan';

  @override
  String categoryWithKind(Object name, Object kind) {
    return '$name ($kind)';
  }

  @override
  String addSubOf(Object name) {
    return 'Tambah subkategori «$name»';
  }

  @override
  String newSubUnder(Object name) {
    return 'Subkategori baru di bawah «$name»';
  }

  @override
  String get newTopCategory => 'Kategori tingkat atas baru';

  @override
  String get categoryNameHint => 'Nama kategori';

  @override
  String get nameHint => 'Nama';

  @override
  String get renameCategory => 'Ganti nama kategori';

  @override
  String get rename => 'Ganti nama';

  @override
  String get bookDeleteEntry => 'Hapus buku';

  @override
  String get bookDeleteConfirm =>
      'Hapus buku ini? Transaksinya tetap ada (tetap terlihat di «Semua»); buku bisa dipulihkan dari tong sampah.';

  @override
  String get disableKeepHistory => 'Nonaktifkan (riwayat dipertahankan)';

  @override
  String get cancel => 'Batal';

  @override
  String get confirm => 'OK';

  @override
  String get done => 'Selesai';

  @override
  String get next => 'Berikutnya';

  @override
  String get retry => 'Coba lagi';

  @override
  String get exportTitle => 'Ekspor data';

  @override
  String get exportEntry => 'Ekspor data';

  @override
  String get exportEntrySub =>
      'Cadangan penuh JSON / CSV catatan, sepenuhnya luring';

  @override
  String get exportAuditEntry => 'Audit ekspor';

  @override
  String get exportAuditEntrySub =>
      'Jejak data keluar dari perangkat ini: bisa dilihat dan dihapus';

  @override
  String get exportStepRange => '1. Cakupan';

  @override
  String get exportDomainLedger => 'Catatan';

  @override
  String get exportDomainLedgerSub =>
      'Buku, kategori, akun, semua transaksi (termasuk transfer/penyesuaian)';

  @override
  String get exportDomainItems => 'Barang';

  @override
  String get exportDomainItemsSub => 'Barang, peristiwa, kategori barang';

  @override
  String get exportDomainAccounts => 'Akun';

  @override
  String get exportDomainSchedule => 'Agenda';

  @override
  String get exportDomainHealth => 'Kesehatan';

  @override
  String get exportDomainVault => 'Brankas';

  @override
  String get exportDomainVaultSub =>
      'Kredensial sensitif: diekspor sebagai teks biasa, amankan berkasnya';

  @override
  String get exportDomainChecklists => 'Daftar tugas';

  @override
  String get exportDomainPlaceFavs => 'Tempat favorit';

  @override
  String get exportDomainNotes => 'Catatan cepat';

  @override
  String get exportDomainAlbum => 'Album';

  @override
  String get exportPackModeTitle => 'Isi paket';

  @override
  String get exportPackModeFull => 'Paket lengkap (disarankan)';

  @override
  String get exportPackModeFullSub =>
      'Data + berkas foto/lampiran, dengan laporan yang bisa dibaca luring di dalam zip';

  @override
  String get exportPackModeDataOnly => 'Hanya data';

  @override
  String get exportPackModeDataOnlySub =>
      'Hanya baris data, tanpa berkas foto/lampiran (lebih kecil)';

  @override
  String get exportVaultConfirmTitle => 'Ekspor brankas?';

  @override
  String get exportVaultConfirmBody =>
      'Kredensial brankas dalam ekspor berupa teks biasa — siapa pun yang punya berkas bisa membacanya. Sertakan?';

  @override
  String get exportXlsxDomainNote =>
      'Excel hanya mendukung domain catatan dan barang; domain lain dilewati';

  @override
  String get exportXlsxNoDomain =>
      'Excel hanya untuk catatan dan barang — pilih minimal satu';

  @override
  String get exportTimeRange => 'Rentang waktu';

  @override
  String get exportAllTime => 'Semua waktu';

  @override
  String get exportCustomRange => 'Rentang kustom';

  @override
  String get exportRangeLedgerOnly =>
      'Filter waktu hanya berlaku pada transaksi catatan';

  @override
  String get exportRangeRequired => 'Pilih tanggal mulai dan akhir dulu';

  @override
  String get exportFrom => 'Dari tanggal';

  @override
  String get exportTo => 'Sampai tanggal';

  @override
  String get exportStepFormat => '2. Format';

  @override
  String get exportFormatJson => 'Paket data (cadangan penuh zip)';

  @override
  String get exportFormatJsonSub =>
      'Data + berkas foto/lampiran dan laporan terbaca; dapat dipulihkan penuh di halaman Impor';

  @override
  String get exportFormatCsv => 'CSV (catatan portabel)';

  @override
  String get exportFormatCsvSub =>
      'Baris pemasukan/pengeluaran; bisa dibaca ulang oleh pengimpor tagihan';

  @override
  String get exportCsvLedgerOnly =>
      'CSV hanya mengekspor domain catatan (transfer/penyesuaian sebagai baris non-hitung)';

  @override
  String get exportFormatXlsx => 'Excel penuh (.xlsx)';

  @override
  String get exportFormatXlsxSub =>
      'Satu berkas, banyak lembar: catatan/buku/kategori/akun/barang — terbaca & bisa diimpor ulang';

  @override
  String get exportXlsxRangeNote =>
      'Rentang waktu hanya berlaku untuk lembar catatan; lembar lain selalu penuh.';

  @override
  String exportRangePrecisionNote(Object tz) {
    return 'Presisi hingga detik, ditafsirkan zona waktu lokal Anda ($tz)';
  }

  @override
  String get exportDeleteOne => 'Hapus catatan ini';

  @override
  String get backupFileLabel => 'Berkas cadangan Abscondix (json/xlsx)';

  @override
  String get importBackupTab => 'Impor cadangan Abscondix';

  @override
  String get importExternalTab => 'Impor tagihan eksternal';

  @override
  String get importZipTitle => 'Paket data Abscondix (zip)';

  @override
  String get importZipModeFull => 'Paket lengkap';

  @override
  String get importZipModeDataOnly => 'Hanya data';

  @override
  String importZipDomainsN(int n) {
    return '$n domain';
  }

  @override
  String importZipFilesN(int n) {
    return '$n lampiran';
  }

  @override
  String get importZipAllNote =>
      'Memulihkan semua domain dalam paket (semantik gabung: hanya sisip atau perbarui, tidak menghapus data lokal).';

  @override
  String get pickBackupFile => 'Pilih berkas cadangan (.zip / .json / .xlsx)';

  @override
  String get pickBackupHint =>
      'Paket data (zip) / JSON / Excel dari Kelola → Ekspor data. Pilih berkas dulu, lalu pilih yang akan dipulihkan.';

  @override
  String get importPickDomains => 'Pilih yang akan diimpor';

  @override
  String get domainLedgerSubJ =>
      'Buku, kategori, semua transaksi (termasuk transfer/penyesuaian)';

  @override
  String get domainLedgerSubX =>
      'Buku, kategori + lembar catatan (transaksi lewat pratinjau)';

  @override
  String get importApply => 'Mulai pulihkan';

  @override
  String get importBackupNote =>
      'Semantik gabung: baris bernama sama, yang terbaru menang; tidak ada data yang dihapus.';

  @override
  String get externalOnlyLedger =>
      'Sumber eksternal saat ini hanya mendukung tagihan catatan (gunakan cadangan Abscondix untuk barang/akun)';

  @override
  String get xlsxLedgerSheetBad =>
      'Lembar catatan tidak dikenali (header tidak lengkap)';

  @override
  String xlsxMergedSummary(Object merged, Object skipped) {
    return 'Barang/akun/buku/kategori digabungkan: $merged ditulis, $skipped dipertahankan';
  }

  @override
  String get fbTitle => 'Laporkan bug / masukan';

  @override
  String get helpDocs => 'Panduan pengguna';

  @override
  String get apkDlTitle => 'Unduh penginstal (APK)';

  @override
  String get apkDlQrHint =>
      'Pindai dengan perangkat lain untuk mengunduh langsung';

  @override
  String get helpCheckUpdate => 'Pembaruan / unduh penginstal';

  @override
  String get helpFeedback => 'Laporkan bug / masukan';

  @override
  String get helpAbout => 'Tentang';

  @override
  String get helpPrivacy => 'Kebijakan privasi';

  @override
  String get termsTitle => 'Ketentuan Layanan';

  @override
  String get termsSec1Title => '1. Sifat layanan';

  @override
  String get termsSec1Body =>
      'Abscondix menyediakan alat pencatatan pribadi dan keluarga untuk pembukuan, inventaris, kesehatan, dan lainnya. Data Anda secara bawaan tersimpan di perangkat; saat Anda mengaktifkan sinkronisasi, data diunggah ke server yang Anda hubungkan dalam bentuk terenkripsi ujung-ke-ujung yang tidak dapat didekripsi server.';

  @override
  String get termsSec2Title => '2. Akun dan keamanan';

  @override
  String get termsSec2Body =>
      'Akun didaftarkan dengan email. Frasa sandi utama adalah satu-satunya kunci data Anda: tidak pernah keluar dari perangkat dan tidak dapat kami pulihkan. Jika hilang tanpa kode pemulihan yang dapat digunakan, data terenkripsi tidak dapat dipulihkan — ini adalah konsekuensi enkripsi ujung-ke-ujung. Simpan frasa sandi dan kode pemulihan dengan aman.';

  @override
  String get termsSec3Title => '3. Perilaku Anda';

  @override
  String get termsSec3Body =>
      'Anda berjanji menggunakan layanan secara sah dan tidak menyimpan atau menyebarkan informasi melanggar hukum. Anda bertanggung jawab atas konten yang disimpan dan legalitasnya; aplikasi ini adalah alat pencatatan.';

  @override
  String get termsSec4Title => '4. Kekayaan intelektual';

  @override
  String get termsSec4Body =>
      'Perangkat lunak dan hak terkait dimiliki pengembang. Bagian open source mengikuti lisensi masing-masing. Konten yang Anda simpan milik Anda; kami tidak mengklaim hak apa pun atasnya.';

  @override
  String get termsSec5Title => '5. Data dan cadangan';

  @override
  String get termsSec5Body =>
      'Data Anda milik Anda dan dapat diekspor dari aplikasi kapan saja. Cadangan berkala disarankan. Sejauh diizinkan hukum, kami tidak bertanggung jawab atas kehilangan data akibat kehilangan perangkat, kegagalan sistem, atau frasa sandi yang hilang.';

  @override
  String get termsSec6Title => '6. Penafian';

  @override
  String get termsSec6Body =>
      'Layanan disediakan \"sebagaimana adanya\". Catatan dan pengingat domain kesehatan hanya untuk pengorganisasian informasi dan bukan merupakan nasihat atau diagnosis medis — konsultasikan keputusan kesehatan dengan dokter. Sejauh diizinkan hukum, kami tidak bertanggung jawab atas kerugian tidak langsung.';

  @override
  String get termsSec7Title => '7. Perubahan dan penghentian layanan';

  @override
  String get termsSec7Body =>
      'Layanan dapat berubah atau berhenti seiring perkembangan. Jika layanan hosting dihentikan, kami akan memberi tahu lebih awal dan menyediakan jalur ekspor; Anda juga dapat bermigrasi ke server yang di-hosting sendiri kapan saja.';

  @override
  String get termsSec8Title => '8. Hukum yang berlaku dan kontak';

  @override
  String get termsSec8Body =>
      'Ketentuan ini diatur oleh hukum yang berlaku di yurisdiksi Anda. Untuk pertanyaan, hubungi support@abscondix.com.';

  @override
  String get helpLicenses => 'Lisensi sumber terbuka';

  @override
  String get helpChecking => 'Memeriksa pembaruan…';

  @override
  String get iosUpdateHint =>
      'Pembaruan dalam aplikasi belum tersedia di iOS. Selama pengembangan, pasang ulang dari Mac Anda. Setelah dirilis di App Store, pembaruan datang melalui toko.';

  @override
  String get iosUpdateGoStore => 'Buka di App Store';

  @override
  String get updStart => 'Mulai unduh';

  @override
  String get updBrowserDownload => 'Unduh di peramban';

  @override
  String get updLater => 'Nanti';

  @override
  String get updCancelDl => 'Batal';

  @override
  String get updDownloading => 'Mengunduh';

  @override
  String get updVerifying => 'Memverifikasi… (SHA256)';

  @override
  String get updReady => 'Unduhan selesai & terverifikasi, siap dipasang';

  @override
  String get updInstall => 'Pasang';

  @override
  String get updNeedGrant =>
      'Izinkan pemasangan dari aplikasi ini dulu (pengaturan sistem, sekali saja), lalu kembali dan ketuk Pasang';

  @override
  String get updGoSettings => 'Buka pengaturan';

  @override
  String get updVerifyFail =>
      'Checksum paket gagal (SHA256 tidak cocok); berkas dihapus, coba lagi nanti';

  @override
  String get updNoSha =>
      'Server tidak menyediakan checksum paket (SHA256); pemasangan ditolak';

  @override
  String updDownloadFail(Object reason) {
    return 'Unduhan gagal: $reason';
  }

  @override
  String get updWebHint =>
      'Peramban dibuka untuk mengunduh; pasang sendiri setelahnya';

  @override
  String helpUpdateAvailable(Object version) {
    return 'Versi baru $version tersedia';
  }

  @override
  String helpUpdateUpToDate(Object version) {
    return 'Anda di versi terbaru ($version)';
  }

  @override
  String get helpUpdateNotes => 'Catatan rilis';

  @override
  String get helpUpdateNoInfo =>
      'Info pembaruan belum bisa didapat, coba lagi nanti';

  @override
  String get helpUpdateNoServer =>
      'Server belum dikonfigurasi (Kelola → Akun dulu)';

  @override
  String helpUpdateFetchFail(Object base) {
    return 'Info versi tidak bisa diambil dari $base, coba lagi nanti';
  }

  @override
  String helpCurrentVersion(Object version) {
    return 'Versi saat ini: $version';
  }

  @override
  String helpLatestVersion(Object version) {
    return 'Versi terbaru: $version (penginstal)';
  }

  @override
  String helpApkVersion(Object version) {
    return 'Versi penginstal: $version';
  }

  @override
  String get helpLocalNewer =>
      'Versi saat ini lebih baru dari penginstal (build lokal/beta — tidak perlu unduh)';

  @override
  String get aboutTitle => 'Tentang';

  @override
  String get aboutAppName => 'Abscondix';

  @override
  String get aboutVersion => 'Versi';

  @override
  String get aboutBuild => 'Build';

  @override
  String get aboutServer => 'Server';

  @override
  String get aboutE2ee => 'Enkripsi ujung-ke-ujung';

  @override
  String get aboutE2eeOn => 'aktif';

  @override
  String get aboutE2eeOff => 'nonaktif';

  @override
  String get helpDocIntroTitle => 'Mulai cepat';

  @override
  String get helpDocIntroBody =>
      'Langsung bisa dipakai; data secara default hanya di perangkat ini. Tab bawah: Catatan / Barang / Kesehatan / Agenda / Kelola; tombol «＋» kanan bawah mencatat transaksi; lambangnya menambah barang, data kesehatan, dan agenda.';

  @override
  String get helpDocLedgerTitle => 'Catatan';

  @override
  String get helpDocLedgerBody =>
      'Buku berganda, kategori dua tingkat, pemasukan/pengeluaran/transfer/saldo-awal/penyesuaian; impor CSV dari Alipay/WeChat/Qianji/Suishouji/JD; pindai struk lewat OCR. Jumlah presisi hingga satuan terkecil dan riwayat bersifat tambah-saja.';

  @override
  String get helpDocItemsTitle => 'Barang';

  @override
  String get helpDocItemsBody =>
      'Catat barang fisik dan virtual: pohon kategori, kamus lokasi, pengingat garansi & polis, deteksi langganan; foto tersinkron terenkripsi ujung-ke-ujung.';

  @override
  String get helpDocHealthTitle => 'Rekam medis';

  @override
  String get helpDocHealthBody =>
      'Kunjungan, pemeriksaan, obat, indikator; foto dokumen identitas dan tautan jadwal kontrol. Persetujuan diperlukan saat penggunaan pertama.';

  @override
  String get helpDocScheduleTitle => 'Agenda & pengingat';

  @override
  String get helpDocScheduleBody =>
      'Tampilan daftar (terlambat/hari ini/mendatang/selesai), aturan pengulangan, centang selesai, dan notifikasi dorongan (suara opsional).';

  @override
  String get helpDocVaultTitle => 'Brankas';

  @override
  String get helpDocVaultBody =>
      'Simpan kata sandi, dokumen, kode TOTP, kartu bank, kunci SSH; TOTP dihitung sepenuhnya di perangkat dan rahasia tidak pernah keluar.';

  @override
  String get helpDocAccountsTitle => 'Akun & mata uang';

  @override
  String get helpDocAccountsBody =>
      'Kelola banyak akun dan mata uang: transfer, snapshot saldo, konversi kurs; jumlah disimpan dalam satuan mata uang terkecil.';

  @override
  String get helpDocSyncTitle => 'Sinkron & enkripsi ujung-ke-ujung';

  @override
  String get helpDocSyncBody =>
      'Secara default bekerja luring. Dengan E2EE aktif, semua yang diunggah ke server tetap terenkripsi (server tidak melihat teks asli). Simpan kata sandi utama dan kode pemulihan 12 kata dengan aman; kode itu bisa mengatur ulang kata sandi yang hilang.';

  @override
  String get helpDocFamilyTitle => 'Berbagi keluarga & kedaulatan data';

  @override
  String get helpDocFamilyBody =>
      'Buat grup keluarga dan bagikan buku, barang, agenda, serta foto per domain/kategori/entri. Ekspor, impor, tong sampah, dan audit ada di Kelola → Data.';

  @override
  String get helpPrivIntroTitle => 'Prinsip';

  @override
  String get helpPrivIntroBody =>
      'Abscondix mengikuti minimisasi data dan privasi-dahulu: jangan kumpulkan yang tak perlu, proses di perangkat bila memungkinkan.';

  @override
  String get helpPrivCollectTitle => 'Apa yang kami kumpulkan';

  @override
  String get helpPrivCollectBody =>
      'Hanya saat Anda mendaftar dan mengaktifkan sinkronisasi, ciphertext terenkripsi ujung-ke-ujung diunggah ke server resmi; server tidak bisa mendekripsinya. Aplikasi ini tanpa SDK analitik atau iklan pihak ketiga.';

  @override
  String get helpPrivLocalTitle => 'Data lokal';

  @override
  String get helpPrivLocalBody =>
      'Data tersimpan di basis data lokal; ditulis terenkripsi saat enkripsi basis data penuh aktif. Anda bisa ekspor atau hapus kapan pun di Data.';

  @override
  String get helpPrivCloudTitle => 'Cloud & akun';

  @override
  String get helpPrivCloudBody =>
      'Token akun dan kata sandi utama mengidentifikasi akun dan mendekripsi data; kata sandi utama tidak pernah keluar dari perangkat (kunci diturunkan secara lokal). Umpan balik dalam aplikasi (teks + tangkapan layar) dikirim ke administrator server Anda hanya saat Anda mengirimkannya — tanpa melibatkan surel pihak ketiga. Email umpan balik hanya diterima kotak dukungan saat Anda mengirimkannya sendiri — tidak melalui server sinkronisasi.';

  @override
  String get helpPrivThirdTitle => 'Pihak ketiga & berbagi';

  @override
  String get helpPrivThirdBody =>
      'Kami tidak pernah menjual atau membagikan data Anda ke pihak ketiga; berbagi keluarga hanya terlihat oleh anggota grup yang Anda ikuti.';

  @override
  String get helpPrivOcrTitle => 'Umpan balik kualitas pengenalan';

  @override
  String get helpPrivOcrBody =>
      'Pengenalan foto berjalan di perangkat Anda; konten hasil pengenalan tidak pernah diunggah otomatis. Jika Anda secara aktif mengirim email umpan balik melalui \"Tidak akurat? Bantu kami memperbaiki\", isi email (termasuk foto dokumen yang dilampirkan) dibaca hanya untuk memperbaiki algoritma pengenalan. Anda dapat meninjau atau menghapus lampiran sebelum mengirim.';

  @override
  String get helpPrivRightsTitle => 'Hak Anda';

  @override
  String get helpPrivRightsBody =>
      'Anda kapan pun bisa mengekspor, mengubah, atau menghapus data, atau menghapus akun (data server juga dihapus).';

  @override
  String get helpPrivContactTitle => 'Hubungi kami';

  @override
  String get helpPrivContactBody =>
      'Untuk pertanyaan privasi, hubungi kami lewat menu Umpan Balik.';

  @override
  String get exportRun => 'Ekspor';

  @override
  String get exportReadyHint => 'Klik Ekspor untuk membuat berkas lokal';

  @override
  String get exportDone => 'Ekspor selesai';

  @override
  String get exportFileName => 'Nama berkas';

  @override
  String get exportFileSize => 'Ukuran';

  @override
  String get exportRowCount => 'Baris';

  @override
  String get exportSavedTo => 'Tersimpan di';

  @override
  String get exportJsonNote =>
      'Paket data adalah cadangan penuh: semua field dan catatan terhapus-lembut; bisa dilihat setelah diekstrak atau dipulihkan kapan pun lewat halaman Impor.';

  @override
  String get exportCsvNote =>
      'CSV portabel: hanya baris pemasukan/pengeluaran yang bisa dibaca ulang; baris transfer/penyesuaian hanya untuk tinjauan. Untuk cadangan penuh gunakan JSON.';

  @override
  String get exportAuditNote =>
      'Ekspor ini tercatat di log audit lokal (Kelola → Audit ekspor).';

  @override
  String get exportAuditTitle => 'Audit ekspor';

  @override
  String get exportAuditEmpty => 'Belum ada catatan outlet data';

  @override
  String get exportClearAudit => 'Hapus semua catatan';

  @override
  String get exportClearConfirm => 'Hapus semua catatan audit ekspor?';

  @override
  String get e2eeOn => 'aktif';

  @override
  String get e2eeEnableBtn => 'Atur kata sandi utama & aktifkan';

  @override
  String get e2eeChangePassBtn => 'Ganti kata sandi';

  @override
  String get accRecoveryEntry => 'Kode pemulihan';

  @override
  String get accNewDeviceLogin => 'Masuk di perangkat baru';

  @override
  String get accRecoveryStatus => 'Kode pemulihan';

  @override
  String get accRecoveryOn => 'sudah dibuat';

  @override
  String get accRecoveryOnHint =>
      'Sudah dibuat, tidak bisa dilihat; ketuk untuk buat ulang';

  @override
  String get accRecoveryCannotView =>
      'Kode pemulihan hanya ditampilkan sekali saat dibuat. Server hanya menyimpan amplop terenkripsi, jadi tidak ada perangkat — termasuk yang membuatnya — bisa menampilkan kata-kata itu lagi.';

  @override
  String get accRecoveryOff => 'belum dibuat';

  @override
  String get accRecoveryOffHint =>
      'Belum ada kode pemulihan. Kata sandi utama yang hilang tidak bisa dipulihkan — buat sekarang.';

  @override
  String get accRecoveryGenerate => 'Buat kode pemulihan';

  @override
  String get accRecoveryRegenerate => 'Buat ulang kode pemulihan';

  @override
  String get accRecoveryRegenConfirm =>
      'Membuat ulang langsung membatalkan kode lama. Lanjut?';

  @override
  String get accRecoveryTitle => 'Kode pemulihan (catat)';

  @override
  String get accRecoveryHint =>
      'Kode hanya ditampilkan sekali — catat dan simpan dengan aman; bisa memulihkan data jika kata sandi utama hilang.';

  @override
  String get accRecoveryCopy => 'Salin';

  @override
  String get accRecoveryCopied => 'Tersalin';

  @override
  String get accRecoveryDone => 'Sudah saya catat';

  @override
  String get accRecoveryVerify => 'Verifikasi catatan';

  @override
  String get accRecoveryVerifyTitle => 'Verifikasi kode pemulihan';

  @override
  String get accRecoveryVerifyHint =>
      'Masukkan ulang 12 kata berurutan; opsional, hanya untuk memastikan catatan benar.';

  @override
  String get accRecoveryVerifyOk => 'Kode pemulihan terverifikasi';

  @override
  String get accRecoveryVerifyFail =>
      'Kode tidak cocok — periksa dan coba lagi';

  @override
  String get accRecoveryUse => 'Pulihkan dengan kode';

  @override
  String get accRecoveryUseHint =>
      'Masukkan 12 kata, lalu atur kata sandi utama baru.';

  @override
  String get accRecoveryCodeLabel => 'Kode pemulihan (12 kata)';

  @override
  String get accRecoveryNewPass => 'Kata sandi utama baru (min 8 karakter)';

  @override
  String get accRecoveryNewPassConfirm => 'Konfirmasi kata sandi utama baru';

  @override
  String get accRecoveryPassMismatch => 'Dua kata sandi tidak sama';

  @override
  String get accRecoveryRestored =>
      'Berhasil dipulihkan — kata sandi utama baru terpasang';

  @override
  String get accRecoveryNeedPass =>
      'Masukkan kata sandi utama saat ini untuk membuat kode pemulihan';

  @override
  String get accRecoveryUploadWarn =>
      'Kode pemulihan gagal diunggah ke server; coba lagi dari halaman Akun.';

  @override
  String get e2eePassLabel => 'Kata sandi utama (min 8 karakter)';

  @override
  String get e2eeNewPassLabel => 'Kata sandi baru (min 8 karakter)';

  @override
  String get e2eeOldPassLabel => 'Kata sandi saat ini';

  @override
  String get e2eePassConfirmLabel => 'Ulangi untuk konfirmasi';

  @override
  String get e2eeEnableDesc =>
      'Setelah aktif, server hanya menyimpan ciphertext dan metadata sinkronisasi (waktu/tanda hapus) — tanpa konten. Kode pemulihan 12 kata dibuat saat diaktifkan; catatlah. Kata sandi yang hilang dapat diatur ulang dengan kode pemulihan.';

  @override
  String get e2eePassChanged =>
      'Kata sandi diubah (data tidak dienkripsi ulang; amplop dibungkus ulang)';

  @override
  String get syncE2eeKeyMissing => 'Kunci E2EE belum tersedia — pulihkan dulu';

  @override
  String get syncPlaintextDisabled =>
      'Sinkronisasi teks biasa dinonaktifkan: aktifkan E2EE di bawah dulu, lalu sinkronkan (data akan terenkripsi ujung-ke-ujung)';

  @override
  String get bkNeedKeyTitle => 'Pulihkan enkripsi';

  @override
  String get bkNeedKeyBody =>
      'Mendekripsi cadangan awan memerlukan kata sandi utama (dipakai hanya di perangkat ini, tidak diunggah).';

  @override
  String get manageGroupLedger => 'Catatan';

  @override
  String get dataImportTitle => 'Impor';

  @override
  String get dataImportTile => 'Impor data';

  @override
  String get dataImportSub =>
      'Basis data Abscondix (JSON/ZIP/XLSX) — pemulihan cadangan & migrasi';

  @override
  String get dataExportTitle => 'Ekspor';

  @override
  String get accQuotaManage => 'Paket & kuota';

  @override
  String get accStatusServer => 'Server';

  @override
  String get accStatusUser => 'Pengguna';

  @override
  String get accStatusSync => 'Sinkronisasi';

  @override
  String get accStatusE2ee => 'Enkripsi';

  @override
  String get accE2eeMismatch =>
      'Sebagian data terenkripsi tidak bisa didekripsi';

  @override
  String accE2eeMismatchHint(Object n) {
    return '$n baris di server tidak bisa didekripsi dengan kunci perangkat ini. Dua kemungkinan: ① perangkat baru, atau kata sandi utama diganti di perangkat lain — ketuk «Buka dengan kata sandi utama» di bawah; ② baris lama terenkripsi dengan kata sandi utama sebelumnya — tidak ada kata sandi yang bisa membukanya (data lain tidak terpengaruh); ketuk «Abaikan baris lama».';
  }

  @override
  String get accE2eeRecoverBtn => 'Buka dengan kata sandi utama';

  @override
  String get accE2eeRecoverTitle => 'Masukkan kata sandi utama';

  @override
  String get accE2eeRecoverHint =>
      'Masukkan kata sandi utama akun ini (yang disaat enkripsi pertama kali diaktifkan). Perangkat akan membuat ulang kunci dekripsi; jika kunci lokal tak bisa dipakai, amplop kunci di server otomatis digunakan.';

  @override
  String get accE2eeRecoverDone => 'Terbuka, menyinkronkan…';

  @override
  String get accStatusTier => 'Paket';

  @override
  String get accStatusUsage => 'Total pemakaian';

  @override
  String get accStatusQuota => 'Kuota';

  @override
  String get entQuotaUnlimited => 'Tak terbatas';

  @override
  String entQuotaGb(Object gb) {
    return '$gb GB';
  }

  @override
  String get e2eeEnabledToast => 'Enkripsi ujung-ke-ujung aktif';

  @override
  String get entSection => 'Keanggotaan & kuota';

  @override
  String get entTierFree => 'Gratis';

  @override
  String get entTierPro => 'Pro';

  @override
  String get entTierFounder => 'Anggota pendiri';

  @override
  String entQuotaLabel(Object gb) {
    return 'Kapasitas penyimpanan: $gb GB';
  }

  @override
  String get entRestore => 'Pulihkan pembelian';

  @override
  String get entReceiptLabel => 'Tanda terima web (tiket base64)';

  @override
  String get entRestored => 'Dipulihkan';

  @override
  String get entEditQuota => 'Sesuaikan kuota';

  @override
  String get entEditQuotaHint =>
      'Atur batas kapasitas penyimpanan sendiri (GB bulat; kosong untuk batal). Catatan terenkripsi, foto, dan cadangan dihitung gabungan.';

  @override
  String get entQuotaGbLabel => 'Kuota (GB)';

  @override
  String get entQuotaReset => 'Kembali ke default';

  @override
  String get entPrivacyPromise =>
      'Ekspor, enkripsi, dan penghapusan selalu gratis — esensi privasi tidak pernah dipagar bayaran.';

  @override
  String get bkSection => 'Cadangan awan (E2EE)';

  @override
  String get bkAuto => 'Cadangan otomatis (harian, dicek saat peluncuran)';

  @override
  String get bkNever => 'Belum pernah dibackup';

  @override
  String bkLast(Object time) {
    return 'Backup terakhir: $time';
  }

  @override
  String get bkBackupNow => 'Backup sekarang';

  @override
  String get bkRestore => 'Pulihkan dari cadangan…';

  @override
  String get bkPrivacyNote =>
      'Cadangan diunggah terenkripsi ujung-ke-ujung; server hanya melihat ciphertext. Pemulihan tidak pernah dibatasi kuota.';

  @override
  String bkDone(Object kb, Object pruned) {
    return 'Backup selesai: $kb KB ($pruned versi lama dipangkas)';
  }

  @override
  String get bkQuotaTitle => 'Kapasitas penyimpanan penuh';

  @override
  String bkQuotaBody(Object quota, Object used) {
    return 'Kuota $quota GB, terpakai $used GB (catatan/foto/cadangan digabung). Tingkatkan paket atau sesuaikan batas pribadi di Keanggotaan.';
  }

  @override
  String get bkQuotaGoEnt => 'Ke Keanggotaan';

  @override
  String get bkNoVersions => 'Belum ada versi cadangan di server';

  @override
  String get bkPickVersion => 'Pilih versi untuk dipulihkan';

  @override
  String get bkRestoreConfirmTitle => 'Pulihkan cadangan?';

  @override
  String get bkRestoreConfirmBody =>
      'Konten cadangan akan digabungkan ke basis data lokal (tidak ada yang dihapus; baris bernama sama, yang updated_at lebih baru menang).';

  @override
  String bkRestored(Object n) {
    return 'Pemulihan selesai: $n baris disisipkan/diperbarui';
  }

  @override
  String get pvSection => 'Pertahanan privasi';

  @override
  String get pvBreachTitle => 'Cek kebocoran email (HIBP)';

  @override
  String get pvBreachDesc =>
      'Pemeriksaan kebocoran langsung ke haveibeenpwned.com (BYOK: API key milik sendiri) — server Abscondix tidak terlibat. Hanya dipicu manual, tanpa pemindaian latar.';

  @override
  String get pvKeyOn => 'API key terpasang (kueri langsung ke HIBP)';

  @override
  String get pvKeyOff => 'Tanpa API key HIBP — cek kebocoran tidak tersedia';

  @override
  String get pvKeyLabel => 'API key HIBP';

  @override
  String get pvKeySave => 'Simpan';

  @override
  String get pvKeyClear => 'Hapus';

  @override
  String get pvKeyHint =>
      'Dapatkan key di haveibeenpwned.com/API/Key (langganan mulai \$3,95/bulan); hanya tersimpan di penyimpanan aman perangkat, permintaan dikirim langsung dari perangkat ke HIBP.';

  @override
  String get pvNoKey =>
      'API key HIBP belum dikonfigurasi — isi key Anda di atas dulu (lihat panduan)';

  @override
  String get pvBreachMissingNoKey =>
      'Skor mengecualikan dimensi kebocoran (tanpa key HIBP) — pasang key dan periksa untuk memasukkannya.';

  @override
  String get pvNotChecked => 'Belum diperiksa — ketuk barisnya';

  @override
  String pvBreachCount(Object n) {
    return 'Ditemukan dalam $n kebocoran data';
  }

  @override
  String get pvAddEmailLabel => 'Tambah email';

  @override
  String get pvAdd => 'Tambah';

  @override
  String get pvCheckAll => 'Periksa semua email';

  @override
  String pvCheckFailed(Object msg) {
    return 'Pemeriksaan gagal: $msg';
  }

  @override
  String get pvQuizTitle => 'Penilaian mandiri';

  @override
  String get pvQAuthCount =>
      'Jumlah otorisasi pihak ketiga aktif (aplikasi/situs/perangkat)';

  @override
  String get pvQDeviceLevel => 'Kebiasaan memeriksa izin perangkat';

  @override
  String get pvDevLevel0 => 'Tidak pernah';

  @override
  String get pvDevLevel1 => 'Kadang-kadang';

  @override
  String get pvDevLevel2 => 'Hanya saat bermasalah';

  @override
  String get pvDevLevel3 => 'Memeriksa secara rutin';

  @override
  String get pvQEmail2fa => 'Email utama memakai 2FA';

  @override
  String get pvQPasswordManager => 'Memakai pengelola kata sandi';

  @override
  String get pvQAutolock => 'Kunci otomatis aktif di perangkat';

  @override
  String get pvQBackupHabit => 'Kebiasaan backup rutin';

  @override
  String get pvQPublicWifi =>
      'Berhati-hati dengan operasi sensitif di Wi-Fi publik';

  @override
  String get pvQBonus => 'Memiliki cadangan data di luar aplikasi (+5)';

  @override
  String get pvCompute => 'Hitung skor privasi';

  @override
  String get pvGradeExcellent => 'Sangat baik';

  @override
  String get pvGradeGood => 'Baik';

  @override
  String get pvGradePass => 'Lulus';

  @override
  String get pvGradeRisk => 'Berisiko';

  @override
  String pvCompare(Object last, Object now) {
    return 'Sebelumnya $last → sekarang $now';
  }

  @override
  String pvMissing(Object dims) {
    return 'Tidak diukur: $dims (dimensi lain dinormalisasi)';
  }

  @override
  String get pvDimBreach => 'Kebocoran';

  @override
  String get pvDimAuth => 'Otorisasi';

  @override
  String get pvDimDevice => 'Perangkat';

  @override
  String get pvDimBehavior => 'Perilaku';

  @override
  String get pvRBreaches => 'Email muncul dalam korpus kebocoran';

  @override
  String get pvRHighRisk => 'Ada kebocoran platform berisiko tinggi';

  @override
  String get pvRAuth => 'Terlalu banyak otorisasi aktif';

  @override
  String get pvRDevice => 'Kebiasaan memeriksa izin kurang';

  @override
  String get pvShareHint => 'Cuplik layar & bagikan skor privasi Anda';

  @override
  String get importBill => 'Impor tagihan (Alipay/WeChat CSV)';

  @override
  String get language => 'Bahasa';

  @override
  String get layoutLockedItem => 'Wajib';

  @override
  String get bellPreview => 'Pratinjau';

  @override
  String get signOutTitle => 'Keluar';

  @override
  String get signOutConfirm =>
      'Keluar dulu mengonfirmasi status sinkronisasi dengan server: jika tersinkron, semua data lokal dihapus (salinan server dipertahankan); jika belum, Anda bisa mengunci atau tetap keluar (kehilangan data yang belum tersinkron).';

  @override
  String get signOutSyncChecking =>
      'Mengonfirmasi status sinkronisasi dengan server…';

  @override
  String get signOutWipeConfirm =>
      'Data Anda tersinkron ke server. Keluar akan menghapus SEMUA data lokal di perangkat ini (salinan server dipertahankan). Untuk memakai perangkat ini lagi, masuk dan sinkronkan. Keluar?';

  @override
  String get signOutUnsyncedBody =>
      'Ada data yang belum tersinkron ke server (sinkronisasi gagal atau foto belum selesai diunggah). Keluar sekarang akan kehilangan data itu secara permanen. Anda bisa mengunci dulu dan keluar setelah sinkron selesai.';

  @override
  String get signOutNoServerBody =>
      'Server sinkronisasi belum dikonfigurasi; data lokal tanpa salinan awan. Keluar sekarang akan kehilangan SEMUA data secara permanen. Anda bisa mengunci dulu, mengatur sinkronisasi, lalu keluar nanti.';

  @override
  String get signOutLockBtn => 'Kunci saja (pertahankan data)';

  @override
  String get signOutLockedToast =>
      'Terkunci; data dipertahankan. Keluar lagi setelah sinkron berhasil';

  @override
  String get signOutExitAnywayBtn =>
      'Tetap keluar (kehilangan data belum sinkron)';

  @override
  String get signOutLoseConfirm =>
      'Data yang belum tersinkron akan hilang permanen dan tidak bisa dipulihkan. Tetap keluar?';

  @override
  String get gateRecoverWithCode =>
      'Pulihkan dengan kode pemulihan (lupa kata sandi)';

  @override
  String get accRecoveryVerifyFailRetryTitle => 'Verifikasi gagal';

  @override
  String get accRecoveryVerifyFailRetry =>
      'Kode tidak cocok — mungkin salah salin. Tampilkan lagi untuk dicek?';

  @override
  String get accRecoveryVerifyReshow => 'Tampilkan lagi';

  @override
  String get screenshotAllowTitle => 'Izinkan tangkapan layar';

  @override
  String get screenshotAllowSub =>
      'Default mati: Android memblokir tangkapan layar/perekaman; iOS menampilkan masker saat merekam. Saat aktif, konten bisa ditangkap (brankas tetap memaksa proteksi saat teks aslinya terlihat).';

  @override
  String get accSwitchUseRecovery => 'Lupa kata sandi? Pulihkan dengan kode';

  @override
  String get accSwitchNeedUrlToken =>
      'Jalur pemulihan butuh alamat server dan token akun dulu';

  @override
  String get accSwitchRecovered =>
      'Dipulihkan dengan kode; kata sandi utama baru terpasang';

  @override
  String get screenCaptureMask =>
      'Perekaman layar terdeteksi — konten disembunyikan sampai perekaman berhenti';

  @override
  String get wipeLocalTitle => 'Reset pabrik';

  @override
  String get wipeLocalDone => 'Kembali ke kondisi pemasangan baru';

  @override
  String get wipeInProgress => 'Membersihkan data lokal, mohon tunggu…';

  @override
  String wipeFailed(Object e) {
    return 'Pembersihan gagal: $e\nSilakan coba lagi (tidak ada keadaan parsial)';
  }

  @override
  String wipeLocalFailed(Object err) {
    return 'Reset pabrik gagal: $err';
  }

  @override
  String get regPartialTitle => 'Akun dibuat, enkripsi belum aktif';

  @override
  String regPartialBody(Object err) {
    return 'Pendaftaran belum lengkap: $err\n\nAkun Anda sudah dibuat (token tersimpan), tetapi kunci enkripsi belum aktif. Ketuk «Atur kata sandi & aktifkan» di manajemen akun; kode QR migrasi perangkat belum tersedia sampai selesai.';
  }

  @override
  String get cfgQrNeedE2ee =>
      'QR migrasi belum tersedia sampai enkripsi aktif — gunakan «Atur kata sandi & aktifkan» dulu';

  @override
  String get layoutUseDefault => 'Tata letak default';

  @override
  String get catTabExamKinds => 'Jenis pemeriksaan';

  @override
  String get catTabMetricKinds => 'Jenis indikator';

  @override
  String get kindListAdd => 'Tambah jenis';

  @override
  String get kindRemoveTitle => 'Hapus jenis';

  @override
  String get kindDeleteAction => 'Hapus';

  @override
  String get kindRemoveConfirm =>
      'Jenis yang dihapus tak muncul lagi di dropdown; riwayat tetap menampilkan nilai lama. Hapus?';

  @override
  String get kindListHint =>
      'Kamus jenis (tersinkron): jenis yang ditambahkan muncul di dropdown formulir terkait.';

  @override
  String kindIdSubtitle(Object id) {
    return 'id $id (mengganti nama tidak memengaruhi catatan tersimpan)';
  }

  @override
  String get kindNewNameLabel => 'Nama baru';

  @override
  String get catTabLocations => 'Lokasi';

  @override
  String get locAddRoom => 'Ruangan baru';

  @override
  String get locAddSpot => 'Tambah saran penyimpanan';

  @override
  String locAddSpotOf(Object room) {
    return 'Tambah saran di bawah «$room»';
  }

  @override
  String get locRemoveRoom => 'Hapus ruangan';

  @override
  String locRemoveRoomConfirm(Object room) {
    return 'Menghapus ruangan «$room» juga menghapus saran penyimpanannya (nilai lokasi barang tersimpan tidak terpengaruh). Hapus?';
  }

  @override
  String get locRemoveSpot => 'Hapus saran penyimpanan';

  @override
  String locRemoveSpotConfirm(Object spot) {
    return 'Hapus saran penyimpanan «$spot»? (nilai lokasi barang tersimpan tidak terpengaruh)';
  }

  @override
  String get locDictHint =>
      'Kamus lokasi (saran dua tingkat): hanya untuk saran formulir; menghapus tidak memengaruhi barang tersimpan.';

  @override
  String get appLockedHint =>
      'Terkunci — masukkan kata sandi utama untuk membuka semua data';

  @override
  String get appUnlock => 'Buka';

  @override
  String get newCategoryInline => 'Kategori baru';

  @override
  String get themeTitle => 'Tema';

  @override
  String get themeAuto => 'Ikuti sistem';

  @override
  String get themeClassic => 'Gelap klasik';

  @override
  String get themeLight => 'Terang';

  @override
  String get themeInk => 'Tinta';

  @override
  String get themeCeladon => 'Seladon';

  @override
  String get bellSwitchTitle => 'Bel pengingat';

  @override
  String get bellSwitchSubtitle =>
      'Berbunyi saat waktu pengingat; ketuk notifikasi atau buka aplikasi untuk berhenti (aliran audio alarm sistem)';

  @override
  String get followSystem => 'Ikuti sistem';

  @override
  String get notTranslated => 'Belum diterjemahkan';

  @override
  String get sectionAccounts => 'Akun';

  @override
  String get accountNew => 'Akun baru';

  @override
  String get accountEdit => 'Sunting akun';

  @override
  String get accountName => 'Nama akun';

  @override
  String get kindSavings => 'Tabungan';

  @override
  String get kindCredit => 'Kartu kredit';

  @override
  String get kindVirtualWallet => 'Dompet virtual';

  @override
  String get accountCurrency => 'Mata uang';

  @override
  String get accountInstitution => 'Institusi (opsional)';

  @override
  String get initialBalance => 'Saldo awal (CNY, boleh negatif)';

  @override
  String get targetBalance =>
      'Saldo target (selisih dicatat sebagai penyesuaian)';

  @override
  String get accBalanceInvalid =>
      'Format saldo tidak valid (negatif boleh, maks 2 desimal)';

  @override
  String get accountDeleteTitle => 'Hapus akun';

  @override
  String accountDeleteConfirm(Object name) {
    return 'Hapus «$name»?\nTransaksinya tetap ada (kolom akun dikosongkan); baris saldo-awal juga dihapus.';
  }

  @override
  String get toastAccountNameRequired => 'Nama akun wajib diisi';

  @override
  String get setInitialBalance => 'Saldo awal';

  @override
  String get accountPicker => 'Akun';

  @override
  String get uncategorizedFunds => 'Tanpa kategori';

  @override
  String get transferTab => 'Transfer';

  @override
  String transferFromAmount(Object symbol) {
    return 'Jumlah ($symbol) *';
  }

  @override
  String get initialBalanceRow => 'Saldo awal';

  @override
  String get balanceAdjustRow => 'Penyesuaian saldo';

  @override
  String balanceInline(Object amount) {
    return 'Saldo $amount';
  }

  @override
  String transferToLine(Object name) {
    return 'Transfer ke $name';
  }

  @override
  String get rateInvalid => 'Kurs tidak valid (harus positif)';

  @override
  String transferRateLabel(Object from, Object to) {
    return 'Kurs (1 $from = $to)';
  }

  @override
  String get transferRateHint =>
      'Terisi otomatis dengan kurs hari ini bila tersedia; bisa disesuaikan';

  @override
  String transferReceiveEstimate(Object symbol, Object amount) {
    return 'Diterima ≈ $symbol$amount';
  }

  @override
  String get transferFrom => 'Dari akun';

  @override
  String get transferTo => 'Ke akun';

  @override
  String get transferSameAccount => 'Akun asal dan tujuan tidak boleh sama';

  @override
  String transferDone(Object filename) {
    return 'Paket terenkripsi dibuat: $filename';
  }

  @override
  String get emptyMonth =>
      'Belum ada catatan bulan ini. Ketuk + untuk menambah';

  @override
  String get amountInvalid => 'Jumlah tidak valid (maks 2 desimal)';

  @override
  String get pickCategoryFirst => 'Pilih kategori dulu';

  @override
  String get amountLabel => 'Jumlah (CNY)';

  @override
  String get noteOptional => 'Catatan (opsional)';

  @override
  String get today => 'Hari ini';

  @override
  String get save => 'Simpan';

  @override
  String yearLabel(Object year) {
    return '$year';
  }

  @override
  String get balance => 'Saldo';

  @override
  String get ledgerSummaryIncome => 'Pemasukan';

  @override
  String get ledgerSummaryExpense => 'Pengeluaran';

  @override
  String ledgerHeroSub(Object month, Object book, Object count) {
    return '$month · $book · $count buku';
  }

  @override
  String get ledgerDomainSettings => 'Pengaturan catatan';

  @override
  String get ledgerBookAll => 'Semua';

  @override
  String get ledgerDomainBooks => 'Buku · akun · kategori';

  @override
  String get ledgerDomainBooksSub => 'Kelola buku, akun, dan kategori';

  @override
  String itemsSegVault(Object n) {
    return 'Brankas $n';
  }

  @override
  String get itemsDomainSettings => 'Pengaturan barang';

  @override
  String get itemsDomainCats => 'Kategori & tempat barang';

  @override
  String get itemsDomainCatsSub => 'Kelola kategori barang dan kamus tempat';

  @override
  String get todayHeroTitle => 'Hari ini';

  @override
  String todayHeroSub(Object date, Object n, Object m) {
    return '$date · $n tugas · $m tindak lanjut';
  }

  @override
  String todayDigestExpense(Object amount) {
    return 'Pengeluaran bulan ini: $amount';
  }

  @override
  String todayTodoSummary(num n, num m) {
    return '$n tugas hari ini ($m terlambat)';
  }

  @override
  String get todayViewAll => 'Lihat semua (Agenda)';

  @override
  String todayDigestRemind(Object n) {
    return '$n pengingat barang';
  }

  @override
  String get segChecklist => 'Daftar';

  @override
  String get segForget => 'Catatan';

  @override
  String get paletteSearchBtn => 'Cari';

  @override
  String get paletteRecordGroup => 'Data';

  @override
  String get paletteRecordSub => 'catatan';

  @override
  String get setGroupAccountData => 'Akun & data';

  @override
  String get setGroupMe => 'Akun';

  @override
  String get setGroupMyData => 'Data';

  @override
  String get accDangerZone => 'Zona berbahaya';

  @override
  String get autoLockTitle => 'Kunci otomatis';

  @override
  String get autoLockEnable => 'Kunci otomatis';

  @override
  String get autoLockOnPause => 'Kunci saat keluar aplikasi';

  @override
  String get autoLockOnSystemLock => 'Kunci saat layar terkunci';

  @override
  String get autoLockIdleLabel =>
      'Kunci saat idle (aplikasi di depan tapi lama tak dipakai)';

  @override
  String get autoLockIdleNever => 'Tidak pernah';

  @override
  String autoLockIdleMinutes(String n) {
    return '$n mnt';
  }

  @override
  String get autoLockIdleCustom => 'Kustom';

  @override
  String get autoLockIdleMinUnit => 'mnt';

  @override
  String get bioUnlockTitle => 'Buka cepat biometrik';

  @override
  String get bioUnlockSub =>
      'Pakai sidik jari/wajah alih-alih kata sandi utama (hanya kunci pembuka yang disimpan, bukan kata sandinya)';

  @override
  String get bioUnlockNoLockHint =>
      'Tidak ada kunci otomatis aktif (tidak pernah terkunci), pembukaan cepat tidak diperlukan';

  @override
  String get bioUnlockEnableTitle => 'Aktifkan buka biometrik';

  @override
  String get categoryPickerTitle => 'Pilih kategori';

  @override
  String get memberPicker => 'Anggota';

  @override
  String get memberPickerNone => 'Tidak ditentukan';

  @override
  String get memberNameLabel => 'Nama anggota';

  @override
  String get bioUnlockEnableBody =>
      'Untuk mengaktifkan, masukkan kata sandi utama untuk verifikasi — penyimpanan aman hanya menyimpan kunci pembuka (bukan kata sandinya), dipakai untuk buka cepat setelah cek biometrik.';

  @override
  String get seedResetTitle => 'Bangun ulang data preset';

  @override
  String get seedResetSub =>
      'Bangun ulang buku/kategori/anggota preset dalam bahasa saat ini (data sendiri tidak terpengaruh)';

  @override
  String get seedResetConfirm =>
      'Preset akan direset ke nama bahasa saat ini (preset yang diganti nama dan data sendiri tetap). Lanjut?';

  @override
  String seedResetDone(Object n) {
    return '$n baris preset dibangun ulang';
  }

  @override
  String get bioUnlockAuthReason =>
      'Verifikasi biometrik untuk mengaktifkan buka cepat';

  @override
  String get bioUnlockOn => 'Buka biometrik aktif';

  @override
  String get bioUnlockBtn => 'Buka dengan biometrik';

  @override
  String get bioUnlockNotAvail => 'Biometrik tidak tersedia di perangkat ini';

  @override
  String get itemsSegVaultPlain => 'Brankas';

  @override
  String get setGroupSafety => 'Keamanan';

  @override
  String get setGroupLook => 'Personalisasi';

  @override
  String get setGroupAbout => 'Pusat bantuan';

  @override
  String get setGroupSecurity => 'Keamanan & Perilaku';

  @override
  String get setGroupSmart => 'Pintar';

  @override
  String get setGroupSub => 'Langganan';

  @override
  String get setFabPos => 'Posisi tombol tambah';

  @override
  String get setFabLeft => 'Kiri bawah';

  @override
  String get setFabLeftHint =>
      'Pindahkan tombol «Tambah» ke kiri bawah (untuk kidal)';

  @override
  String get privacySectionName => 'Privasi';

  @override
  String get healthDomainCats => 'Jenis kesehatan';

  @override
  String get itemStatusInPlace => 'Tersedia';

  @override
  String get itemStatusField => 'Status';

  @override
  String get itemStatusLentOut => 'Dipinjamkan';

  @override
  String get itemStatusTransferred => 'Dialihkan';

  @override
  String get itemStatusConfiscated => 'Disita';

  @override
  String get itemStatusLost => 'Hilang';

  @override
  String get itemStatusDiscarded => 'Dibuang';

  @override
  String get itemStatusConsumed => 'Terpakai';

  @override
  String get itemStatusSold => 'Terjual';

  @override
  String get itemEventLend => 'Pinjamkan';

  @override
  String get itemEventReturn => 'Kembalikan';

  @override
  String get itemEventTransfer => 'Alihkan';

  @override
  String get itemEventConfiscate => 'Penyitaan';

  @override
  String get itemEventLose => 'Kehilangan';

  @override
  String get itemEventDiscard => 'Pembuangan';

  @override
  String get itemEventConsume => 'Pemakaian';

  @override
  String get itemEventSell => 'Penjualan';

  @override
  String get itemEventNote => 'Catatan';

  @override
  String get reminderWarranty => 'Garansi';

  @override
  String get reminderValid => 'Masa berlaku';

  @override
  String get reminderReturnDue => 'Jatuh tempo pengembalian';

  @override
  String get reminderTrial => 'Akhir masa uji';

  @override
  String get reminderPremium => 'Perpanjangan otomatis';

  @override
  String get reminderGrace => 'Kedaluwarsa — konfirmasi pembayaran';

  @override
  String get reminderClaim => 'Batas klaim asuransi';

  @override
  String get warrantyFilterLabel => 'Garansi';

  @override
  String get warrantyAll => 'Semua barang';

  @override
  String get warrantyIn => 'Dalam garansi';

  @override
  String get warrantyExpiring => 'Segera berakhir';

  @override
  String get warrantyExpired => 'Garansi habis';

  @override
  String warrantyLeft(Object n) {
    return 'Sisa $n hari';
  }

  @override
  String warrantyExpiredAgo(Object n) {
    return 'Berakhir $n hari lalu';
  }

  @override
  String get subTitle => 'Langganan';

  @override
  String get subMonthlyTotal => 'Total bulanan';

  @override
  String get subYearlyTotal => 'Total tahunan';

  @override
  String get subCycleMonthly => 'Bulanan';

  @override
  String get subCycleQuarterly => 'Kuartalan';

  @override
  String get subCycleYearly => 'Tahunan';

  @override
  String subLastCharge(Object date) {
    return 'Terakhir $date';
  }

  @override
  String subNextExpected(Object date) {
    return 'Berikutnya ~$date';
  }

  @override
  String subChargeCount(Object n) {
    return '$n tagihan';
  }

  @override
  String get subEmpty => 'Belum ada tagihan berulang terdeteksi';

  @override
  String get subEmptyHint =>
      'Terdeteksi bila catatan + jumlah sama muncul minimal 2 kali dengan interval stabil. Tulis merchant di catatan (mis. \'langganan video\') agar lebih akurat.';

  @override
  String get subToItem => 'Buat sebagai barang';

  @override
  String get subIgnore => 'Abaikan';

  @override
  String get subCreated =>
      'Barang langganan dibuat (pengingat perpanjangan aktif)';

  @override
  String get subEntryTooltip => 'Langganan';

  @override
  String get kindPhysical => 'Fisik';

  @override
  String get kindVirtual => 'Virtual';

  @override
  String get itemsTitle => 'Barang';

  @override
  String get filterAll => 'Semua';

  @override
  String get showTerminal => 'Tampilkan teralihkan (dialihkan/dibuang dll.)';

  @override
  String get hideTerminal => 'Sembunyikan teralihkan';

  @override
  String get itemsEmpty => 'Belum ada barang. Ketuk + untuk menambah';

  @override
  String get filterCategory => 'Kategori';

  @override
  String get filterAllCategories => 'Semua kategori';

  @override
  String get filterStatus => 'Status';

  @override
  String get filterAllStatuses => 'Semua status';

  @override
  String get menuReturn => 'Kembalikan';

  @override
  String get menuGiveAway => 'Hadiahkan';

  @override
  String get menuReportLost => 'Laporkan hilang';

  @override
  String get menuDiscard => 'Buang';

  @override
  String get menuRestore => 'Pulihkan ke daftar';

  @override
  String get menuAddNote => 'Tambah catatan';

  @override
  String get menuHistory => 'Riwayat peristiwa';

  @override
  String restoreConfirm(Object name, Object status) {
    return '«$name» saat ini $status. Pulihkan ke daftar utama? Riwayat asli dipertahankan dan catatan pemulihan otomatis ditambahkan.';
  }

  @override
  String get restoreDone => 'Dipulihkan';

  @override
  String daysOverdue(Object n) {
    return 'Terlambat $n hari';
  }

  @override
  String get dueToday => 'Jatuh tempo hari ini';

  @override
  String daysLeft(Object n) {
    return 'Sisa $n hari';
  }

  @override
  String get itemNew => 'Barang baru';

  @override
  String get itemEdit => 'Sunting barang';

  @override
  String get kindHint => 'Buat jenis baru dulu di Kelola → Kategori Barang';

  @override
  String get fieldName => 'Nama';

  @override
  String get fieldCategory => 'Kategori';

  @override
  String get fieldQuantity => 'Jumlah';

  @override
  String get fieldPrice => 'Harga (CNY)';

  @override
  String get fieldReturnDays => 'Uji coba (hari)';

  @override
  String get fieldAcquiredDate => 'Tanggal perolehan';

  @override
  String get fieldLocationRoom => 'Lokasi · Di mana';

  @override
  String get fieldLocationSpot => 'Lokasi · Detail';

  @override
  String get suggestionsHint => 'Ketuk untuk isi · tekan lama untuk hapus';

  @override
  String get noMatchHint =>
      'Tidak ada preset yang cocok. Tulis bebas (diingat saat disimpan)';

  @override
  String removeRoomConfirm(Object name) {
    return 'Hapus saran «$name»?';
  }

  @override
  String get removeRoomImpact =>
      'Saran «detail» terkait juga dihapus. Hanya memengaruhi saran, bukan barang tersimpan.';

  @override
  String removeSpotConfirm(Object name) {
    return 'Hapus saran «$name»?';
  }

  @override
  String removeSpotImpact(Object room) {
    return 'Hanya memengaruhi saran di bawah «$room», bukan barang tersimpan.';
  }

  @override
  String get pickRoomFirst =>
      'Pilih «Di mana» di kiri dulu; «Detail» mengikutinya';

  @override
  String get fieldWarranty => 'Garansi hingga';

  @override
  String get photoSectionTitle => 'Foto';

  @override
  String get photoAdd => 'Tambah';

  @override
  String get photoMissing => 'Foto tidak di perangkat ini';

  @override
  String get photoMissingHint =>
      'Foto tersinkron terenkripsi ujung-ke-ujung; yang ini belum tiba — sinkronkan di perangkat penambahnya lalu coba lagi';

  @override
  String get photoPreviewTitle => 'Foto';

  @override
  String get photoDelete => 'Hapus foto';

  @override
  String get photoDeleteTitle => 'Hapus foto';

  @override
  String get photoDeleteConfirm =>
      'Hapus foto ini? Thumbnail entri ikut hilang.';

  @override
  String get photoFileMissing =>
      'Foto tidak di perangkat dan tidak ditemukan di kanal awan terenkripsi (penarikan sudah dicoba; sinkronkan perangkat penambahnya lalu coba lagi)';

  @override
  String get fieldIssuer => 'Penerbit';

  @override
  String get fieldValidUntil => 'Berlaku hingga';

  @override
  String get unlimited => 'Tanpa batas';

  @override
  String get unlimitedLabel => 'Tanpa kedaluwarsa (jangka panjang)';

  @override
  String get unset => 'Belum diatur';

  @override
  String get fieldWebsite => 'Situs';

  @override
  String get websiteHint => 'mis. www.iqiyi.com';

  @override
  String get fieldAccountRef => 'Akun terkait';

  @override
  String get accountRefHint =>
      'Nama pengguna/telepon/email (jangan simpan kata sandi; pakai pengelola kata sandi)';

  @override
  String get fieldBalance => 'Nominal/saldo (CNY)';

  @override
  String get autoRenew => 'Perpanjangan otomatis';

  @override
  String get toastNameRequired => 'Nama wajib diisi';

  @override
  String get toastCategoryRequired => 'Pilih kategori';

  @override
  String get toastPriceInvalid => 'Harga tidak valid (maks 2 desimal)';

  @override
  String get toastBalanceInvalid => 'Saldo tidak valid';

  @override
  String get btnUpdate => 'Perbarui';

  @override
  String get deleteItem => 'Hapus';

  @override
  String get deleteItemTitle => 'Hapus barang';

  @override
  String deleteItemConfirm(Object name) {
    return 'Hapus «$name»?\nHilang dari daftar (riwayat peristiwa tetap di basis data).';
  }

  @override
  String recordEventTitle(Object name) {
    return '$name · Catat Peristiwa';
  }

  @override
  String get eventTypeLabel => 'Jenis peristiwa';

  @override
  String get eventOther => 'Lainnya (kustom)';

  @override
  String get customTypeLabel => 'Jenis kustom';

  @override
  String get customTypeHint => 'mis. Perbaikan / Laundry';

  @override
  String get eventDateLabel => 'Tanggal peristiwa';

  @override
  String get counterpartyLabel => 'Pihak terkait';

  @override
  String get counterpartyRequired => 'Pihak terkait';

  @override
  String get counterpartyHint => 'kepada siapa / dari siapa / disita siapa';

  @override
  String get expectedReturnLabel => 'Tanggal pengembalian';

  @override
  String get toastTypeRequired => 'Pilih atau tulis jenis peristiwa';

  @override
  String get toastCounterpartyRequired =>
      'Isi pihak terkait (kepada/dari/disita siapa)';

  @override
  String get toastReturnDateRequired => 'Pilih tanggal pengembalian';

  @override
  String get btnRecord => 'Catat';

  @override
  String get noteLabel => 'Catatan';

  @override
  String get itemCategoriesTitle => 'Kategori barang';

  @override
  String get newKind => 'Jenis baru';

  @override
  String categoryWithCount(Object name, Object n) {
    return '$name ($n)';
  }

  @override
  String newTopCategoryKind(Object kind) {
    return 'Kategori tingkat atas baru ($kind)';
  }

  @override
  String get newKindTitle => 'Nama jenis baru';

  @override
  String get disableKeepHistoryItems => 'Nonaktifkan (barang dipertahankan)';

  @override
  String get defaultCategoryName => 'Lainnya';

  @override
  String eventsHistoryTitle(Object name) {
    return 'Riwayat peristiwa · $name';
  }

  @override
  String get noEvents => 'Belum ada peristiwa';

  @override
  String loadFailed(Object e) {
    return 'Gagal memuat: $e';
  }

  @override
  String expectedReturnOn(Object date) {
    return 'Kembalikan $date';
  }

  @override
  String get cfgShowQr => 'QR migrasi perangkat';

  @override
  String get cfgQrNeedSaved => 'Isi URL server & token dulu';

  @override
  String get cfgQrHint =>
      'Pindai kode (atau ketik kode pemasangan 8 digit di bawah), lalu masukkan kata sandi utama di perangkat baru. Kode sekali pakai dan berlaku 10 menit.';

  @override
  String get cfgQrInvalid => 'Bukan kode konfigurasi yang valid';

  @override
  String cfgQrExpiry(Object t) {
    return 'Berlaku hingga $t (sekali pakai; buat ulang setelah lewat)';
  }

  @override
  String get cfgQrLegacyHint =>
      'Kode konfigurasi lama (berisi kredensial) telah diimpor — lebih baik pakai kode pemasangan baru untuk migrasi (perangkat tetap teridentifikasi terpisah).';

  @override
  String get cfgQrImported => 'Terisi — periksa lalu ketuk Simpan';

  @override
  String get cfgQrScanHint =>
      'Arahkan ke QR konfigurasi yang tampil di perangkat lain';

  @override
  String scanCameraFailed(Object detail) {
    return 'Inisialisasi kamera gagal: $detail';
  }

  @override
  String get syncSaved => 'Tersimpan';

  @override
  String get syncUnsaved => 'Belum tersimpan';

  @override
  String get syncNow => 'Sinkronkan sekarang';

  @override
  String get syncNever => 'Belum pernah tersinkron';

  @override
  String get syncSyncing => 'Menyinkronkan…';

  @override
  String get syncNotConfigured => 'Server belum dikonfigurasi';

  @override
  String syncOk(Object pushed, Object pulled) {
    return 'OK: dorong $pushed / tarik $pulled';
  }

  @override
  String syncFailed(Object error) {
    return 'Gagal: $error';
  }

  @override
  String get importTitle => 'Impor tagihan';

  @override
  String get csvFileLabel => 'Tagihan CSV';

  @override
  String get pickCsv => 'Pilih berkas tagihan CSV';

  @override
  String get repick => 'Pilih ulang berkas';

  @override
  String get importHint =>
      'Mendukung CSV dari Alipay / WeChat / Qianji / SuiShouJi / JD Finance (GBK & UTF-8).\nRefund, tertunda, transfer, dan baris dikecualikan otomatis dilewati; impor ulang berkas yang sama melaporkan 0 baru.';

  @override
  String get importUnrecognized =>
      'Format tagihan tidak dikenali: header sumber yang didukung tidak ditemukan.\nYang didukung: Alipay / WeChat / Qianji / SuiShouJi / JD Finance.\nPastikan Anda mengekspor CSV asli (bukan disimpan ulang lewat Excel).';

  @override
  String readFileFailed(Object e) {
    return 'Gagal membaca berkas: $e';
  }

  @override
  String get noBook => 'Belum ada buku. Buat dulu di halaman Kelola';

  @override
  String missingCategory(Object n) {
    return '$n baris tanpa kategori (pemetaan default meleset). Pilih satu per satu atau pakai kategori lain.';
  }

  @override
  String get confirmImport => 'Impor';

  @override
  String importDone(Object added, Object dup, Object invalid) {
    return 'Selesai: ditambah $added, duplikat dilewati $dup, tak valid dilewati $invalid';
  }

  @override
  String summarySource(Object src) {
    return 'Sumber: $src';
  }

  @override
  String summaryImportable(Object n) {
    return '$n bisa diimpor';
  }

  @override
  String summaryDup(Object n) {
    return '$n duplikat';
  }

  @override
  String summaryNoMap(Object n) {
    return '$n perlu kategori';
  }

  @override
  String summarySkipped(Object n) {
    return '$n otomatis dilewati (refund/tertunda/dikecualikan dll.)';
  }

  @override
  String get noCategoryLabel => 'Tanpa kategori';

  @override
  String skipPrefix(Object reason) {
    return 'Lewati: $reason';
  }

  @override
  String get dupRow => 'Duplikat (catatan dengan sidik jari sama sudah ada)';

  @override
  String get suspectedDup =>
      'Duplikat terindikasi: waktu & jumlah sama dengan catatan yang ada (catatan beda) — batalkan impor bila itu sama';

  @override
  String get txnDetailTitle => 'Detail transaksi';

  @override
  String get detailKind => 'Jenis';

  @override
  String get detailCategory => 'Kategori';

  @override
  String get detailAmount => 'Jumlah';

  @override
  String get detailAccount => 'Akun';

  @override
  String get detailBalanceAfter => 'Saldo setelahnya';

  @override
  String get detailTransferTo => 'Ke akun';

  @override
  String get detailReceived => 'Diterima';

  @override
  String get detailRate => 'Kurs';

  @override
  String rateOneTo(Object from, Object rate, Object to) {
    return '1 $from = $rate $to';
  }

  @override
  String get detailCurrency => 'Mata uang';

  @override
  String get detailNote => 'Catatan';

  @override
  String get detailTags => 'Tag';

  @override
  String get detailOccurredAt => 'Waktu kejadian';

  @override
  String get detailCreatedAt => 'Waktu dicatat';

  @override
  String get detailUuid => 'ID';

  @override
  String get noNote => 'Tanpa catatan';

  @override
  String get kindTransferRow => 'Transfer';

  @override
  String get detailDelete => 'Hapus transaksi ini';

  @override
  String get currentBalanceLabel => 'Saldo saat ini';

  @override
  String get accountTxns => 'Transaksi';

  @override
  String get accountTxnsEmpty => 'Belum ada transaksi';

  @override
  String fromAccountLine(Object name) {
    return 'Dari $name';
  }

  @override
  String get trashTitle => 'Tong sampah';

  @override
  String get trashScopeLedger => 'Tong sampah catatan';

  @override
  String get trashScopeItems => 'Tong sampah barang';

  @override
  String get trashScopeHealth => 'Tong sampah kesehatan';

  @override
  String get trashScopeToday => 'Tong sampah agenda';

  @override
  String get trashEmpty => 'Tong sampah kosong';

  @override
  String get addFirstTxn => 'Catat entri pertama';

  @override
  String trashCount(Object n) {
    return '$n catatan terhapus';
  }

  @override
  String get trashSub =>
      'Catatan terhapus tersimpan di sini dan bisa dipulihkan kapan saja';

  @override
  String get restore => 'Pulihkan';

  @override
  String get movedToTrash => 'Dipindahkan ke tong sampah';

  @override
  String selectionCount(num n) {
    return '$n dipilih';
  }

  @override
  String get selectionAll => 'Pilih semua';

  @override
  String deletedAtLine(Object time) {
    return 'Dihapus $time';
  }

  @override
  String get trashTabDeleted => 'Terhapus';

  @override
  String get trashTabConflicts => 'Riwayat konflik';

  @override
  String get conflictEmpty => 'Belum ada snapshot konflik';

  @override
  String get conflictSub =>
      'Versi yang ditimpa konflik sinkronisasi disimpan 30 hari dan bisa dipulihkan';

  @override
  String conflictLine(Object loser, Object winner) {
    return 'Versi $loser · ditimpa $winner';
  }

  @override
  String get healthEmpty => 'Belum ada catatan kunjungan';

  @override
  String get healthAdd => 'Tambah kunjungan';

  @override
  String get healthEdit => 'Sunting kunjungan';

  @override
  String healthDatePick(Object date) {
    return 'Tanggal kunjungan $date';
  }

  @override
  String get healthOrg => 'Fasilitas';

  @override
  String get healthDepartment => 'Departemen';

  @override
  String get healthDoctor => 'Dokter';

  @override
  String get healthChiefComplaint => 'Keluhan utama';

  @override
  String get healthDiagnosis => 'Diagnosis (sesuai dokter, diinput manual)';

  @override
  String get healthTreatment => 'Penanganan & resep';

  @override
  String get healthFollowupPick => 'Tanggal kontrol (opsional)';

  @override
  String healthFollowupOn(Object date) {
    return 'Kontrol $date';
  }

  @override
  String get healthFollowupClear => 'Hapus tanggal kontrol';

  @override
  String get healthNote => 'Catatan';

  @override
  String get healthVisitFallback => 'Kunjungan';

  @override
  String get healthFollowupGen => 'Buat jadwal kontrol';

  @override
  String get healthFollowupDone => 'Jadwal kontrol dibuat';

  @override
  String healthFollowupSchTitle(Object where) {
    return 'Kontrol: $where';
  }

  @override
  String healthYearLabel(Object y) {
    return '$y';
  }

  @override
  String get healthConsentTitle => 'Aktifkan rekam medis';

  @override
  String get healthConsentAgree => 'Setuju & aktifkan';

  @override
  String get healthConsentLater => 'Jangan sekarang';

  @override
  String get healthConsentP1 =>
      'Yang disimpan: catatan kunjungan, rencana obat, dan indikator kesehatan, semua diinput manual oleh Anda.';

  @override
  String get healthConsentP2 =>
      'Tempat penyimpanan: hanya di perangkat ini (terenkripsi lokal); sinkronisasi awan data kesehatan selalu wajib enkripsi ujung-ke-ujung.';

  @override
  String get healthConsentP3 =>
      'Masa simpan: sepenuhnya kendali Anda — hapus catatan satu per satu atau bersihkan semua data kesehatan kapan pun.';

  @override
  String get healthConsentP4 =>
      'Abscondix tidak memberi saran, diagnosis, atau perawatan medis — fitur ini hanya untuk pencatatan dan pengingat.';

  @override
  String get healthTabVisits => 'Kunjungan';

  @override
  String get healthTabMetrics => 'Indikator';

  @override
  String get metricEmpty =>
      'Belum ada indikator — tambahkan untuk menyaring per jenis';

  @override
  String get metricAdd => 'Tambah indikator';

  @override
  String get metricTrendTitle => 'Ringkasan tren';

  @override
  String get metricEdit => 'Sunting indikator';

  @override
  String metricDatePick(Object date) {
    return 'Diukur $date';
  }

  @override
  String get metricTypeLabel => 'Jenis indikator';

  @override
  String get metricTypeBp => 'Tekanan darah';

  @override
  String get metricTypeGlucose => 'Gula darah';

  @override
  String get metricTypeWeight => 'Berat badan';

  @override
  String get metricTypeHeight => 'Tinggi badan';

  @override
  String get metricTypeHr => 'Denyut jantung';

  @override
  String get metricTypeTemp => 'Suhu';

  @override
  String get metricUnitBp => 'mmHg';

  @override
  String get metricUnitGlucose => 'mmol/L';

  @override
  String get metricUnitWeight => 'kg';

  @override
  String get metricUnitHeight => 'cm';

  @override
  String get metricUnitHr => 'bpm';

  @override
  String get metricUnitTemp => '°C';

  @override
  String get metricValueLabel => 'Nilai';

  @override
  String get metricValueRequired => 'Nilai wajib diisi';

  @override
  String get metricValueHint => 'mis. 120/80 atau 65.5';

  @override
  String get metricAll => 'Semua';

  @override
  String get metricLatest => 'Terbaru';

  @override
  String get metricEarliest => 'Terlama';

  @override
  String get metricCount => 'Jumlah';

  @override
  String metricCountN(Object n) {
    return '$n entri';
  }

  @override
  String syncWarnBadCipherSkip(Object n) {
    return '$n baris dilewati karena dienkripsi kunci lama (data sebelum pergantian kunci di server; tak terbaca kunci perangkat ini, diabaikan)';
  }

  @override
  String get syncWarnGatedStalePush =>
      'Rute baru (agenda/brankas/kesehatan) gagal didorong — pulih otomatis setelah server ditingkatkan, tanpa tindakan';

  @override
  String get syncWarnGatedStalePull =>
      'Rute baru (agenda/brankas/kesehatan) gagal ditarik — pulih otomatis setelah server ditingkatkan, tanpa tindakan';

  @override
  String syncWarnPhotoBlobFailed(Object detail) {
    return 'Kanal foto gagal: $detail';
  }

  @override
  String syncWarnPhotoBlobDropped(Object n) {
    return 'Kanal foto membuang $n blob yang gagal verifikasi hash';
  }

  @override
  String get healthTabMeds => 'Obat';

  @override
  String get medEmpty => 'Belum ada rencana obat';

  @override
  String get medAdd => 'Tambah obat';

  @override
  String get medEdit => 'Sunting obat';

  @override
  String get medName => 'Nama obat';

  @override
  String get medDosage => 'Dosis (mis. 1 tablet 250mg)';

  @override
  String get medTimes => 'Waktu harian';

  @override
  String get medAddTime => 'Tambah waktu';

  @override
  String medStartPick(Object date) {
    return 'Mulai $date';
  }

  @override
  String get medEndPick => 'Tanggal akhir (kosong = berlanjut)';

  @override
  String medEndsOn(Object date) {
    return 'hingga $date';
  }

  @override
  String get medEndClear => 'Hapus tanggal akhir';

  @override
  String get medOngoing => 'Berlanjut';

  @override
  String get medRemind => 'Ingatkan saat waktunya';

  @override
  String get medRemindOn => 'Pengingat aktif';

  @override
  String get healthTabExams => 'Pemeriksaan';

  @override
  String get examEmpty => 'Belum ada catatan pemeriksaan';

  @override
  String get examAdd => 'Tambah pemeriksaan';

  @override
  String get examEdit => 'Sunting pemeriksaan';

  @override
  String examDatePick(Object date) {
    return 'Tanggal pemeriksaan $date';
  }

  @override
  String get examKind => 'Jenis pemeriksaan';

  @override
  String get examKindExam => 'Checkup';

  @override
  String get examKindBlood => 'Tes darah';

  @override
  String get examKindImaging => 'Pencitraan';

  @override
  String get examKindOther => 'Lainnya';

  @override
  String get examOrg => 'Fasilitas';

  @override
  String get examItems =>
      'Item & hasil (satu per baris, mis: darah lengkap normal)';

  @override
  String get examConclusion => 'Kesimpulan';

  @override
  String examPhotoN(Object n) {
    return '$n foto';
  }

  @override
  String exportRowsN(Object n) {
    return '$n baris';
  }

  @override
  String get photoImageFilter => 'Gambar';

  @override
  String get photoSourceTakeCamera => 'Ambil foto';

  @override
  String get photoSourceFromGallery => 'Pilih dari galeri';

  @override
  String get photoSourceTitle => 'Tambah foto';

  @override
  String get kitTitle => 'Paket darurat';

  @override
  String get kitIntro =>
      'Paketkan data penting terlebih dahulu untuk kontak tepercaya, bila suatu kecelakaan membuat Anda tak bisa mengakses akun. Permintaan memicu masa tunggu; Anda bisa memveto kapan saja, dan pemakaian normal otomatis menunda penyerahan. Paket terenkripsi ujung-ke-ujung — server tidak bisa membacanya.';

  @override
  String get kitWaitDays => 'Masa tunggu';

  @override
  String get kitWaitDaysCustom => 'Hari kustom';

  @override
  String kitWaitDaysInvalid(Object min, Object max) {
    return 'Masa tunggu kustom harus $min-$max hari';
  }

  @override
  String kitMaterialBody(Object url, Object code) {
    return 'Materi pengambilan Paket Darurat Abscondix\nTautan: $url\nKode: $code\nBuka tautan dan masukkan kodenya (setelah masa tunggu).';
  }

  @override
  String get kitWaitDaysHint =>
      'Kontak harus menunggu N hari setelah meminta; setiap kali Anda membuka aplikasi menundanya.';

  @override
  String get kitDaysUnit => 'hari';

  @override
  String get kitDomains => 'Cakupan paket';

  @override
  String get kitVaultPick =>
      'Entri brankas (default tidak; kontak akan memegang kredensial itu sebagai teks biasa secara permanen)';

  @override
  String get kitVaultEmpty => 'Belum ada entri brankas';

  @override
  String get kitNote => 'Pesan';

  @override
  String get kitNoteHint => 'Catatan untuk kontak Anda (opsional)';

  @override
  String get kitContacts => 'Kontak (1-3, masing-masing dengan tingkatnya)';

  @override
  String get kitAddContact => 'Tambah kontak';

  @override
  String get kitClaimCode => 'Kode pengambilan';

  @override
  String get kitRegenerate => 'Buat ulang';

  @override
  String get kitSave => 'Paketkan & simpan';

  @override
  String get kitSavedTitle => 'Terpaket — serahkan materi pengambilan sekarang';

  @override
  String get kitClaimMaterialHint =>
      'Serahkan materi (tautan + kode) secara带外 ke kontak; cukup buka tautan dan masukkan kode (setelah masa tunggu). Kode bisa dibuat ulang saat menyunting kontak — simpan materi terbaru dengan aman.';

  @override
  String get kitSlotLabel => 'Slot';

  @override
  String get kitMaterialCopied => 'Terserahikan, tutup';

  @override
  String get kitErrNoContact => 'Tambahkan minimal satu kontak';

  @override
  String get kitErrNoContent => 'Pilih minimal satu cakupan atau entri brankas';

  @override
  String get kitStatusTitle => 'Status paket';

  @override
  String get kitBlobSize => 'Ukuran paket';

  @override
  String get kitUpdatedAt => 'Diperbarui';

  @override
  String get kitRequests => 'Permintaan akses';

  @override
  String get kitNoRequests => 'Tidak ada permintaan berjalan';

  @override
  String get kitRequestedAt => 'Diminta';

  @override
  String get kitReadyAt => 'Dirilis';

  @override
  String get kitVeto => 'Veto';

  @override
  String get kitVetoDone => 'Permintaan diveto';

  @override
  String get kitVetoFail => 'Veto gagal, coba lagi';

  @override
  String get kitClaimMaterialTitle => 'Materi pengambilan';

  @override
  String get kitMaterialsLocked => 'Brankas terkunci — materi tidak tersedia';

  @override
  String get kitLoadFail =>
      'Gagal memuat data paket darurat (jaringan/server tak tersedia)';

  @override
  String get kitRepack => 'Paketkan ulang';

  @override
  String get kitDelete => 'Hapus paket';

  @override
  String get kitConfirmDelete =>
      'Kontak tak lagi bisa mengambil (konten yang sudah diklaim tak bisa ditarik). Hapus?';

  @override
  String get kitDeleted => 'Paket dihapus';

  @override
  String get kitDeleteFail => 'Penghapusan gagal, coba lagi';

  @override
  String get kitShareButton => 'Bagikan / simpan gambar';

  @override
  String get kitCopyButton => 'Salin teks';

  @override
  String get kitCopiedDone => 'Materi tersalin';

  @override
  String get kitShareUnsupported =>
      'Berbagi sistem tak tersedia di sini — pakai Salin teks';

  @override
  String get kitContentTitle => 'Isi paket';

  @override
  String get kitRowsUnit => 'baris';

  @override
  String get kitVaultPickShort => 'Brankas';

  @override
  String get kitFilesSection => 'Berkas paket (dipakai bersama semua paket)';

  @override
  String get kitFilesEmpty =>
      'Lampirkan berkas apa pun seperti wasiat atau kontrak — tersimpan terenkripsi; penerima mendapat aslinya di files/ setelah membuka paket';

  @override
  String get kitFilesAdd => 'Tambah berkas';

  @override
  String get kitContentHint =>
      'Statistik pustaka Anda secara langsung; repack otomatis menjaga paket tetap sinkron (ganti nama/tambah/hapus/foto semuanya memicu).';

  @override
  String get kitAddNew => 'Paket darurat baru';

  @override
  String get visitEmptyLight =>
      'Belum ada kunjungan (catatan pemeriksaan di bawah)';

  @override
  String get kitEmptyHint =>
      'Belum ada paket darurat — ketuk + di kanan bawah untuk membuat pertama';

  @override
  String get kitLimitHint => 'Batas jumlah paket darurat tercapai';

  @override
  String get kitContactsUnit => 'kontak';

  @override
  String kitPendingN(Object n, Object date) {
    return '$n permintaan berjalan (paling awal $date)';
  }

  @override
  String get kitConfigure => 'Atur paket darurat';

  @override
  String get kitEdit => 'Sunting';

  @override
  String get kitRepacked => 'Terpaketkan ulang';

  @override
  String get kitUnlockToView => 'Buka untuk lihat';

  @override
  String get kitUnlockPassphraseLabel => 'Kata sandi utama';

  @override
  String get kitUnlocked => 'Terbuka';

  @override
  String get kitUnlockFail => 'Kata sandi salah atau buka gagal';

  @override
  String get kitClaimedOn => 'diklaim pada';

  @override
  String get kitVetoedOn => 'diveto pada';

  @override
  String get receiptScanTooltip => 'Pindai struk untuk catat transaksi';

  @override
  String get receiptScanBtn => 'Pindai struk';

  @override
  String get regNickLabel => 'Nama panggilan';

  @override
  String get regAvatarLabel => 'Avatar';

  @override
  String get accProfileEntry => 'Nama panggilan & avatar';

  @override
  String get accProfileRefreshServer => 'Muat ulang profil dari server';

  @override
  String get accProfileRefreshConfirm =>
      'Hanya menghapus cache profil lokal dan menarik ulang nama/avatar dari server. Data lain tidak tersentuh. Lanjut?';

  @override
  String get accProfileRefreshDone => 'Profil dimuat ulang dari server';

  @override
  String get accProfileRefreshMissing =>
      'Belum ada profil di server; simpan dulu di perangkat lain';

  @override
  String get accProfileSaved => 'Profil diperbarui';

  @override
  String get accProfileNeedName => 'Nama panggilan wajib diisi';

  @override
  String get layoutEditEntry => 'Sunting tata letak';

  @override
  String get avatarNotImage => 'Bukan gambar yang valid, pilih ulang';

  @override
  String get storageUsageTitle => 'Penyimpanan (perangkat / cloud)';

  @override
  String get storageLabelRecords => 'Catatan terenkripsi';

  @override
  String get storageLabelFiles => 'Berkas';

  @override
  String get storageLabelBackup => 'Cadangan';

  @override
  String get storageLabelSpace => 'Terpakai';

  @override
  String get storagePieTitle => 'Rincian penyimpanan cloud';

  @override
  String get storageCountHint =>
      'Hitungan termasuk tong sampah; total cloud se-level akun (semua perangkat)';

  @override
  String get noteTitle => 'Catatan cepat';

  @override
  String get noteFieldTitle => 'Judul (opsional)';

  @override
  String get noteFieldContent => 'Isi';

  @override
  String get noteEmpty => 'Belum ada catatan — ketuk + di kanan bawah';

  @override
  String get dataAddMedia => 'Foto / video / audio / berkas';

  @override
  String get dataAddVault => 'Kata sandi / dokumen / kartu bank…';

  @override
  String get dataAddPlace => 'Tempat';

  @override
  String get dataCatPhoto => 'Foto';

  @override
  String get dataCatVideo => 'Video';

  @override
  String get dataCatAudio => 'Audio';

  @override
  String get dataCatFile => 'Berkas';

  @override
  String get dataCatPlace => 'Tempat';

  @override
  String get dataCatAdd => 'Tambah';

  @override
  String get dataCatOrderEdit => 'Urutan kategori pustaka';

  @override
  String get vaultBoxEmpty =>
      'Penyimpanan brankas kosong — pilih entri dari tab untuk memindahkannya ke sini';

  @override
  String get vaultBoxMoveOut => 'Keluarkan dari brankas';

  @override
  String get vaultBoxPickTitle => 'Pilih entri untuk dipindahkan ke brankas';

  @override
  String get dataEmptyTitle => 'Pustaka Anda masih kosong';

  @override
  String get dataEmptyHint =>
      'Foto, kata sandi, dokumen, kartu, tempat, catatan… simpan di sini; pindahkan ke brankas untuk perlindungan ekstra.';

  @override
  String get singleTabTitle => 'Sudah terbuka di tab lain';

  @override
  String get singleTabBody =>
      'Demi keamanan data, hanya satu tab per peramban. Kembali ke tab yang terbuka; setelah menutupnya, muat ulang halaman ini.';

  @override
  String get storageTotalUsed => 'Total terpakai';

  @override
  String get storageUnlimited => 'tak terbatas';

  @override
  String get storageCloudUnavailable =>
      'Pemakaian cloud perlu akun masuk (server lama tidak didukung)';

  @override
  String get receiptScanEmpty => 'Teks struk tidak dikenali';

  @override
  String get receiptScanNoAmount => 'Jumlah tidak dikenali, isi manual';

  @override
  String get bellStyleTitle => 'Gaya bel';

  @override
  String get bellStyleMarimba => 'Marimba (default)';

  @override
  String get bellStyleAlarm => 'Alarm crescendo';

  @override
  String get bellStyleAscending => 'Naik ceria';

  @override
  String get bellStyleBouncy => 'Staccato riang';

  @override
  String get bellStyleDuet => 'Duet marimba';

  @override
  String get bellStyleLullaby => 'Kalimba lembut';

  @override
  String get ocrTurnToText => 'Jadikan teks';

  @override
  String get ocrResultTitle => 'Teks terkenali';

  @override
  String get ocrWriteIn => 'Tulis ke catatan';

  @override
  String get ocrCopy => 'Salin';

  @override
  String get ocrEmpty => 'Tidak ada teks terkenali';

  @override
  String get ocrFailed => 'Pengenalan gagal; coba lagi atau ketik manual';

  @override
  String get ocrNotSupported =>
      'Pengenalan teks tidak didukung di perangkat ini';

  @override
  String get ocrFbLink => 'Tidak akurat? Bantu kami memperbaiki';

  @override
  String get ocrFbDialogTitle => 'Bantu perbaiki pengenalan';

  @override
  String get ocrFbDialogBody =>
      'Email umpan balik dibaca oleh tim dukungan kami; foto struk terlampir hanya digunakan untuk memperbaiki algoritma pengenalan. Anda dapat meninjau atau menghapus lampiran di aplikasi email sebelum mengirim. Konten hasil pengenalan tidak pernah diunggah otomatis — hanya email yang Anda kirim sendiri yang keluar dari perangkat.';

  @override
  String get ocrFbGo => 'Lanjut';

  @override
  String get ocrFbMailSubject => '[OCR] Umpan balik kualitas pengenalan';

  @override
  String ocrFbMailBody(Object platform, Object version) {
    return 'Jelaskan masalah pengenalan (jenis dokumen, apa yang salah):\n\n\nLampirkan foto dokumen asli (tambahkan di aplikasi email Anda) — hanya untuk memperbaiki algoritma pengenalan.\n\n—\nVersi aplikasi: $version\nPlatform: $platform';
  }

  @override
  String get groupSectionTitle => 'Berbagi keluarga';

  @override
  String get groupPageTitle => 'Berbagi keluarga';

  @override
  String get groupEmpty => 'Belum ada grup keluarga';

  @override
  String get groupCreate => 'Buat grup keluarga';

  @override
  String get groupCreateHint => 'Nama grup (mis. Rumah kami)';

  @override
  String get groupJoin => 'Gabung grup keluarga';

  @override
  String get groupJoinHint => 'Masukkan kode undangan';

  @override
  String get groupRoleReadwrite => 'Baca & tulis';

  @override
  String get groupRoleReadonly => 'Hanya baca';

  @override
  String get groupMembersTitle => 'Anggota';

  @override
  String get groupInvite => 'Undang anggota';

  @override
  String get groupInviteTitle => 'Undang anggota';

  @override
  String get groupInviteHint =>
      'Kirim kode atau QR ini ke keluarga. Sekali pakai, berlaku 7 hari.';

  @override
  String get groupInviteRoleLabel => 'Izin anggota baru';

  @override
  String get groupCopyCode => 'Salin kode';

  @override
  String get groupCopied => 'Tersalin';

  @override
  String get groupCreated => 'Grup keluarga dibuat';

  @override
  String get groupJoined => 'Berhasil bergabung';

  @override
  String get groupLeave => 'Keluar grup';

  @override
  String get groupLeaveConfirm =>
      'Anda tak lagi melihat data bersama grup ini.';

  @override
  String get groupDissolve => 'Bubarkan grup';

  @override
  String get groupDissolveConfirm =>
      'Semua anggota kehilangan akses data bersama, permanen.';

  @override
  String get groupRemoveMember => 'Keluarkan anggota';

  @override
  String get groupRemoveConfirm => 'Anggota tak lagi melihat data bersama.';

  @override
  String get groupMakeReadwrite => 'Jadikan baca & tulis';

  @override
  String get groupMakeReadonly => 'Jadikan hanya baca';

  @override
  String get groupMeSuffix => ' (saya)';

  @override
  String get groupOwnerBadge => 'Pembuat';

  @override
  String get bookShare => 'Bagikan ke grup keluarga';

  @override
  String get bookSharedTooltip => 'Sedang dibagikan keluarga';

  @override
  String get ledgerPickBook => 'Pilih buku';

  @override
  String get ledgerMyBooks => 'Buku saya';

  @override
  String get ledgerFamilyBooks => 'Buku keluarga';

  @override
  String get groupInvitesManage => 'Kelola undangan';

  @override
  String get groupInviteRevoke => 'Cabut';

  @override
  String get groupInviteRevokeConfirm => 'Kode undangan langsung tidak valid.';

  @override
  String get groupInviteNone => 'Tidak ada undangan aktif';

  @override
  String groupInviteUsed(Object used, Object max) {
    return 'Terpakai $used/$max';
  }

  @override
  String get groupRotating => 'Memutar kunci bersama…';

  @override
  String get groupRotatedDone => 'Kunci bersama diputar';

  @override
  String groupRotateFailed(Object error) {
    return 'Rotasi kunci gagal: $error';
  }

  @override
  String get groupShareScope => 'Cakupan berbagi';

  @override
  String get shareTreeEmpty => 'Belum ada konten';

  @override
  String get shareRowInheritedTooltip =>
      'Ditutupi cakupan induk (domain/kategori) — batalkan induknya dulu untuk mengatur entri ini';

  @override
  String get shareTreeRecentLimit => 'Hanya menampilkan 50 entri terbaru';

  @override
  String get groupJoinOpenTitle => 'Izinkan anggota baru bergabung';

  @override
  String get groupJoinOpenSub =>
      'Saat mati, semua kode undangan ditangguhkan; anggota yang sudah masuk tidak terpengaruh';

  @override
  String get inviteStatusActive => 'Aktif';

  @override
  String get inviteStatusUsed => 'Terpakai habis';

  @override
  String get inviteStatusExpired => 'Kedaluwarsa';

  @override
  String get inviteStatusRevoked => 'Dicabut';

  @override
  String get groupRoleReadwriteSub =>
      'Bisa mencatat, menyunting, dan berbagi kontennya sendiri';

  @override
  String get groupRoleReadonlySub => 'Hanya melihat konten bersama';

  @override
  String get groupScanJoin => 'Pindai untuk gabung';

  @override
  String get inviteShowQr => 'Tampilkan kode QR';

  @override
  String get groupMembersLoadError =>
      'Gagal memuat anggota — bila Anda dikeluarkan, salinan lokal hanya sebagai referensi (bersihkan di manajemen data)';

  @override
  String get regModeInvite => 'Kode undangan';

  @override
  String get regEmail => 'Email';

  @override
  String get regSendCode => 'Kirim kode';

  @override
  String get regModeOpen => 'Pendaftaran terbuka';

  @override
  String get regVCodeLabel => 'Kode email';

  @override
  String get regOpenModeHint =>
      'Kode terkirim. Isi kode yang Anda terima di halaman pendaftaran; kegagalan menampilkan alasan server (jendela tertutup/kuota penuh).';

  @override
  String get accRegisterBody =>
      'Tiga langkah: URL server + kode undangan (sekali pakai dari admin) + kata sandi utama. Sinkron dan enkripsi otomatis terkonfigurasi.';

  @override
  String get regSubmit => 'Daftar';

  @override
  String get regDoneTitle => 'Terdaftar — sinkron terkonfigurasi';

  @override
  String regDoneUser(Object id) {
    return 'ID pengguna: $id';
  }

  @override
  String get regDoneNext =>
      'Token tersimpan otomatis. Enkripsi aktif, sinkronisasi pertama selesai — tak ada lagi yang perlu dilakukan.';

  @override
  String get regDoneNextV2 =>
      'Kata sandi terpasang, enkripsi aktif, sinkronisasi pertama selesai.\n\nUntuk masuk di perangkat lain, buat kode pemasangan di «Perangkat Saya».';

  @override
  String get regSwitchTitle => 'Ganti akun? Ada data lokal';

  @override
  String get regSwitchBody =>
      'Perangkat masih menyimpan data dan kunci akun saat ini. Berganti sekarang akan mendorong data itu ke akun baru saat sinkron berikutnya. Disarankan «Bersihkan & ganti»: data lokal dibersihkan (salinan server akun lama tak tersentuh), lalu atur kata sandi baru dan sinkronkan.';

  @override
  String get regSwitchWipe => 'Bersihkan & ganti';

  @override
  String get accRegister => 'Daftar akun baru';

  @override
  String get accCodeHint =>
      'Kode undangan sekali pakai dari admin di konsol — dipakai membuat akun baru';

  @override
  String get accNewPassHint =>
      'Minimal 8 karakter; mengenkripsi data Anda — atur ulang dengan kode pemulihan bila hilang';

  @override
  String get accFieldUrl => 'URL server';

  @override
  String get accFieldInviteCode => 'Kode undangan';

  @override
  String get accFieldToken => 'Token akun';

  @override
  String get accFieldMasterPass => 'Kata sandi utama';

  @override
  String get accScanLogin => 'Masuk dengan pindai';

  @override
  String get accPairGenerate => 'Masuk di Web (kode pemasangan)';

  @override
  String get accPairLoginWeb => 'Masuk dengan kode';

  @override
  String get accPairCodeLogin => 'Masuk';

  @override
  String get accPairCodeLabel => 'Kode pemasangan';

  @override
  String get accPairCodeHint =>
      'Buat kode 8 digit di ponsel yang sudah masuk. Berlaku 10 menit, sekali pakai.';

  @override
  String get accPairLoginBody =>
      'Masukkan kode dari ponsel dan kata sandi utama. Kode hanya ditukar token; data tetap butuh kata sandi utama. Data lokal akun lama dibersihkan (server tak tersentuh), lalu akun dipulihkan.';

  @override
  String get accPairCodeTitle => 'Kode pemasangan Web';

  @override
  String accPairCodeExpires(Object time) {
    return 'Berlaku hingga $time';
  }

  @override
  String get accPairCodeCopy => 'Salin';

  @override
  String get accPairCodeCopied => 'Kode tersalin';

  @override
  String get accPairCodeRefresh => 'Segarkan kode';

  @override
  String get accPairCodeInvalid => 'Kode tidak valid; buat ulang';

  @override
  String get accPairCodeExpired => 'Kode kedaluwarsa; segarkan lalu coba lagi';

  @override
  String get accPairLocked =>
      'Terlalu banyak percobaan. Coba lagi dalam 15 menit.';

  @override
  String get accNeedFields => 'Lengkapi semua kolom (kata sandi ≥ 8 karakter)';

  @override
  String get accLoginTitle => 'Masuk';

  @override
  String get accLoginNeedFields => 'Lengkapi semua kolom';

  @override
  String get accLoginBody =>
      'Masukkan kata sandi utama untuk masuk (kredensial dari QR)';

  @override
  String accResendIn(Object s) {
    return 'Kirim ulang dalam $s dtk';
  }

  @override
  String accCodeSent(Object delivery) {
    return 'Kode terkirim ($delivery)';
  }

  @override
  String get accSwitch => 'Ganti akun';

  @override
  String get devicesPairCodeExpires => 'Berlaku hingga';

  @override
  String get accAddDevice => 'Tambah perangkat';

  @override
  String get devicesTitle => 'Perangkat saya';

  @override
  String get devicesEmpty =>
      'Belum ada perangkat terpasangkan (perangkat ini belum masuk via kode, atau server lama)';

  @override
  String devicesLoadFail(Object e) {
    return 'Gagal memuat: $e';
  }

  @override
  String get devicesUnsupported =>
      'Versi server terlalu lama; manajemen perangkat tidak didukung';

  @override
  String get deviceCurrent => 'Saat ini';

  @override
  String deviceLastUsed(Object t) {
    return 'Terakhir aktif: $t';
  }

  @override
  String get deviceRevoke => 'Cabut';

  @override
  String get deviceRevokeTitle => 'Cabut sesi perangkat';

  @override
  String get deviceRevokeBody =>
      'Setelah dicabut, sinkron perangkat berhenti langsung; data lokalnya (foto dan kunci termasuk) otomatis terhapus saat berikutnya daring, permanen. Perangkat harus daring agar penghapusan berjalan.';

  @override
  String get deviceRevokeCurrentBody =>
      'Ini perangkat SAAT INI! Setelah dicabut, sinkron berhenti dan SEMUA data lokal (foto dan kunci termasuk) otomatis terhapus saat berikutnya daring, permanen. Pastikan tidak ada data lokal yang masih diperlukan.';

  @override
  String get deviceRevoked => 'Perangkat dicabut';

  @override
  String get deviceRevokeCurrentDone =>
      'Perangkat ini dicabut — data lokal akan dibersihkan saat berikutnya daring; pasangkan ulang untuk memakainya';

  @override
  String get syncLocked =>
      'Terkunci — masukkan kata sandi utama untuk membuka dan sinkron otomatis';

  @override
  String get syncSessionRevoked =>
      'Sesi perangkat ini dicabut dari jauh — data lokal telah dibersihkan; pasangkan ulang atau masuk';

  @override
  String get accRecoverTitle => 'Pulihkan token sinkronisasi';

  @override
  String get accRecoverBody =>
      'Dapatkan kode pemasangan lewat email terikat, lalu masukkan kode itu dan kata sandi utama (token lama hangus; data tetap butuh kata sandi utama, tak terpengaruh)';

  @override
  String get accRecoverSendCode => 'Kirim kode';

  @override
  String get accRecoverCodeHint => 'Masukkan kode 6 digit dari email Anda';

  @override
  String get accRecoverCodeSent => 'Kode terkirim (jika email itu punya akun)';

  @override
  String get accRecoverSubmit => 'Verifikasi & terbitkan ulang';

  @override
  String get accRecoverDone =>
      'Token baru terbit — masukkan kata sandi utama di langkah berikutnya';

  @override
  String get accEmailLoginWrongPass => 'Kata sandi salah, coba lagi';

  @override
  String get accEmailLoginTitle => 'Masuk via email';

  @override
  String get accEmailLoginSend => 'Kirim kode pemasangan';

  @override
  String get accEmailLoginBody =>
      'Masukkan email terikat; kode pemasangan akan dikirim (berlaku 10 menit)';

  @override
  String get accEmailLoginCodeSent =>
      'Kode terkirim ke email; periksa kotak masuk';

  @override
  String get accEmailLoginCodeHint => 'Kode dari email (berlaku 10 menit)';

  @override
  String get accEmailLoginStep2Body =>
      'Masukkan kode dari email dan kata sandi utama';

  @override
  String get accLoginDone => 'Berhasil masuk';

  @override
  String get accRecoverEntry => 'Pulihkan token';

  @override
  String get accSwitchBody =>
      'Data lokal akun saat ini akan dibersihkan (server tak tersentuh); lalu akun baru dikonfigurasi, kuncinya dipulihkan dengan kata sandi utama, dan data ditarik lewat sinkronisasi.';

  @override
  String get accSwitchTokenHint =>
      'Token akun: ditampilkan sekali saat pendaftaran, dapat disalin lewat «Pengaturan kode pemasangan» di perangkat lama, atau dibawa lewat QR migrasinya';

  @override
  String get accSwitchPassHint => 'Kata sandi utama akun tersebut';

  @override
  String get accSwitchDone => 'Akun diganti dan enkripsi dipulihkan';

  @override
  String get accDelete => 'Hapus akun';

  @override
  String get accDeletePassHint =>
      'Masukkan kata sandi utama akun saat ini untuk verifikasi';

  @override
  String get accDeleteWrongPass => 'Kata sandi utama salah';

  @override
  String get accDeleteWarning =>
      'PERINGATAN: ① SEMUA data akun di server (sinkron/foto/cadangan/grup) dihapus permanen; ② hak yang dibeli (paket, masa) di-nol-kan tanpa pemulihan; ③ data & konfigurasi lokal juga dibersihkan. Hapus?';

  @override
  String get accDeleteNoConfig =>
      'Tidak ada akun terkonfigurasi di perangkat ini';

  @override
  String get accDeleteDone => 'Akun dihapus; perangkat kembali ke kondisi awal';

  @override
  String get accLock => 'Kunci';

  @override
  String get accSignOutDone =>
      'Anda keluar: data lokal perangkat ini telah dibersihkan';

  @override
  String get wipeLocalConfirmNew =>
      'Membersihkan SEMUA data dan konfigurasi lokal, kembali ke kondisi pemasangan baru. Data server tidak tersentuh. Lanjut?';

  @override
  String get gateSwitchRecover => 'Pulihkan dengan token akun (ganti akun)';

  @override
  String get gateSwitchRecoverHint =>
      'Punya token akun & kata sandi utama? Pulihkan perangkat ini langsung dari server — tanpa reset.';

  @override
  String get gateNoRecoveryHint =>
      'Tidak ada kunci yang bisa dipulihkan di perangkat ini (amplop lokal dan konfigurasi server keduanya hilang); kata sandi tidak bisa membuka.';

  @override
  String get gateResetTitle => 'Reset perangkat';

  @override
  String get gateResetBody =>
      'Membersihkan semua data & konfigurasi lokal ke kondisi pemasangan baru (server tak tersentuh). Ini satu-satunya jalan keluar. Reset?';

  @override
  String get subCloudBackup => 'Cadangan Awan';

  @override
  String get accBadToken =>
      'Token tidak valid atau server tak terjangkau; periksa URL server dan token akun';

  @override
  String get accAdminTokenRejected =>
      'Itu token admin (SYNC_TOKEN) dan tidak bisa dipakai masuk sebagai akun — gunakan token pengguna (dari konsol/pendaftaran)';

  @override
  String get quickCaptureTxn => 'Catat';

  @override
  String get quickCaptureItem => 'Barang';

  @override
  String get quickCaptureVault => 'Entri brankas';

  @override
  String get placeFavAdd => 'Tambah tempat';

  @override
  String get clNew => 'Daftar baru';

  @override
  String get shareTreeOwnerScoped => 'Dibagikan pemilik';

  @override
  String get quickCaptureSchedule => 'Agenda';

  @override
  String get quickCaptureHealthVisit => 'Kunjungan';

  @override
  String get quickCaptureHealthMetric => 'Indikator';

  @override
  String get quickCaptureHealthMed => 'Obat';

  @override
  String get quickCaptureHealthExam => 'Pemeriksaan';

  @override
  String get segBasic => 'Dasar';

  @override
  String get segDetail => 'Detail';

  @override
  String get segExtra => 'Tambahan';

  @override
  String get segLink => 'Terkait & pengingat';

  @override
  String get emptyTasksHint =>
      'Kart tugas ini hilang setelah catatan pertama Anda';

  @override
  String get importBillTask => 'Impor tagihan';

  @override
  String get accStatusTitle => 'Status akun';

  @override
  String get accAccountManage => 'Manajemen akun';

  @override
  String get errAccNameEmpty => 'Nama akun wajib diisi';

  @override
  String get errAccKindUnknown => 'Jenis akun tidak dikenal';

  @override
  String get errAccCurrencyUnknown => 'Mata uang tidak dikenal (set umum)';

  @override
  String get errAccNotFound => 'Akun tidak ditemukan atau terhapus';

  @override
  String get errAccTransferSame => 'Akun transfer harus berbeda';

  @override
  String get errAccAmountPositive => 'Jumlah harus positif';

  @override
  String get errAccToAmountPositive => 'Jumlah diterima harus positif';

  @override
  String get errTxnKindInvalid => 'Jenis harus expense|income';

  @override
  String get errTxnAmountPositiveInt =>
      'Jumlah harus bilangan bulat positif (sen)';

  @override
  String get errTxnRefMissing => 'Buku/kategori wajib';

  @override
  String get errBookNameEmpty => 'Nama buku wajib diisi';

  @override
  String get errCatNameEmpty => 'Nama kategori wajib diisi';

  @override
  String get errCatKindInvalid => 'Jenis kategori harus expense|income';

  @override
  String get errShareConflictAncestor =>
      'Item ditutupi cakupan berbagi tingkat atas (domain/kategori) — hapus dulu cakupan atasnya';

  @override
  String get errHibpKeyInvalid =>
      'API key HIBP tidak valid (cek langganan dan key)';

  @override
  String get errHibpRateLimited => 'HIBP dibatasi — coba lagi nanti';

  @override
  String errHibpQueryFailed(Object status) {
    return 'Pencarian kebocoran gagal (HTTP $status)';
  }

  @override
  String errHibpPasswordCheckFailed(Object status) {
    return 'Pemeriksaan kata sandi gagal (HTTP $status)';
  }

  @override
  String get errHibpEmailInvalid => 'Format email tidak valid';

  @override
  String errKitContactsRange(Object max) {
    return 'Kontak harus antara 1 dan $max';
  }

  @override
  String get errKitSlotDuplicate =>
      'Slot kontak duplikat — sesuaikan dan coba lagi';

  @override
  String get errKitConfigUnavailable =>
      'Konfigurasi lokal tidak tersedia (kunci terkunci atau belum diatur)';

  @override
  String get errFcDirectionUnknown => 'Arah harus expense|income';

  @override
  String get errFcAmountPositive => 'Jumlah harus bilangan bulat positif (sen)';

  @override
  String get errFcDateFormat => 'Tanggal harus yyyy-MM-dd';

  @override
  String get errFcRepeatUnknown => 'Pengulangan tidak dikenal';

  @override
  String get errFcUntilFormat => 'Sampai pengulangan harus yyyy-MM-dd';

  @override
  String get errFcUntilBeforeDate =>
      'Sampai pengulangan tak boleh lebih awal dari tanggal';

  @override
  String get errFcCertaintyUnknown => 'Tingkat kepastian tidak dikenal';

  @override
  String get trashDomainForecast => 'Anggaran';

  @override
  String get ledgerSegBudget => 'Anggaran';

  @override
  String get quickCaptureForecast => 'Anggaran';

  @override
  String get fcHint =>
      'Anggaran hanya estimasi dan bisa berbeda dari hasil aktual; tidak pernah otomatis dicatat sebagai transaksi.';

  @override
  String get fcPeriodTitle => 'Diharapkan periode ini';

  @override
  String get fcExpectedNet => 'Arus bersih harapan';

  @override
  String get fcProjectionTitle => 'Proyeksi saldo';

  @override
  String get fcScenarioConservative => 'Konservatif';

  @override
  String get fcScenarioNeutral => 'Netral';

  @override
  String get fcScenarioOptimistic => 'Optimis';

  @override
  String fcLowestAt(Object date, Object amount) {
    return 'Terendah $date · $amount';
  }

  @override
  String fcShortfall(Object date, Object amount) {
    return 'Proyeksi defisit $amount pada $date — arus keluar tetap bisa melampaui saldo, atur lebih awal';
  }

  @override
  String fcHorizonDays(Object n) {
    return '$n hari ke depan';
  }

  @override
  String get fcGroupExpired => 'Lewat';

  @override
  String fcGroupSoonDays(Object n) {
    return '$n hari ke depan';
  }

  @override
  String get fcGroupPeriod => 'Periode ini';

  @override
  String get fcGroupLater => 'Lebih jauh';

  @override
  String get fcCertaintyCommitted => 'Tetap';

  @override
  String get fcCertaintyLikely => 'Kemungkinan besar';

  @override
  String get fcCertaintyPossible => 'Mungkin';

  @override
  String get fcRepeatNone => 'Sekali';

  @override
  String get fcRepeatWeekly => 'Mingguan';

  @override
  String get fcRepeatMonthly => 'Bulanan';

  @override
  String get fcRepeatQuarterly => 'Kuartalan';

  @override
  String get fcRepeatYearly => 'Tahunan';

  @override
  String get fcFormNew => 'Anggaran baru';

  @override
  String get fcFormEdit => 'Sunting anggaran';

  @override
  String get fcFieldAmount => 'Jumlah (yuan)';

  @override
  String get fcFieldCategory => 'Kategori';

  @override
  String get fcCategoryUnset => 'Tanpa kategori';

  @override
  String get fcFieldExpectedDate => 'Tanggal harapan';

  @override
  String get fcFieldRepeat => 'Ulangi';

  @override
  String get fcFieldRepeatUntil => 'Ulangi hingga';

  @override
  String get fcRepeatUntilUnset => 'Tanpa akhir';

  @override
  String get fcFieldCertainty => 'Kepastian';

  @override
  String get fcFieldAccount => 'Akun';

  @override
  String get fcAccountUnset => 'Tak ditentukan';

  @override
  String get fcFieldNote => 'Catatan';

  @override
  String get fcAmountInvalid => 'Jumlah harus positif';

  @override
  String get fcFixedHint =>
      'Pengeluaran tetap biasanya bulanan — ulangi bulanan paling cocok';

  @override
  String get fcDeleteTitle => 'Hapus anggaran';

  @override
  String get fcDeleteConfirm =>
      'Dipindahkan ke tong sampah dan bisa dipulihkan kapan saja.';

  @override
  String get fcDetailTitle => 'Detail anggaran';

  @override
  String get fcNextOccurrence => 'Kejadian berikutnya';

  @override
  String get fcRecordNow => 'Catat sekarang';

  @override
  String get fcRecordHint =>
      'Mengisi formulir transaksi — tidak ada yang dicatat sampai Anda konfirmasi.';

  @override
  String get fcEmpty =>
      'Belum ada anggaran. Ketuk + untuk menambah sewa, gaji, bonus, dan lainnya.';

  @override
  String get fcPurge => 'Bersihkan yang lewat';

  @override
  String fcPurgeDone(Object n) {
    return '$n dibersihkan';
  }

  @override
  String get fcPurgeNone => 'Tidak ada yang lewat';

  @override
  String get fcExpiredTag => 'Lewat (belum dicatat)';

  @override
  String get errVisitDateFormat => 'Tanggal kunjungan harus yyyy-MM-dd';

  @override
  String get errVisitFollowupDateFormat => 'Tanggal kontrol harus yyyy-MM-dd';

  @override
  String get errMetricDateFormat => 'Tanggal ukur harus yyyy-MM-dd';

  @override
  String get errMetricTypeEmpty => 'Jenis indikator wajib';

  @override
  String get errMetricValueEmpty => 'Nilai wajib diisi';

  @override
  String errMedTimesCount(Object max) {
    return 'Waktu harian harus 1~$max';
  }

  @override
  String get errMedTimeFormat => 'Waktu harus HH:mm';

  @override
  String get errMedStartDateFormat => 'Tanggal mulai harus yyyy-MM-dd';

  @override
  String get errMedEndDateFormat => 'Tanggal akhir harus yyyy-MM-dd';

  @override
  String get errMedEndBeforeStart => 'Tanggal akhir tak boleh sebelum mulai';

  @override
  String get errExamDateFormat => 'Tanggal pemeriksaan harus yyyy-MM-dd';

  @override
  String get errExamKindEmpty => 'Jenis pemeriksaan wajib';

  @override
  String get errItemKindEmpty => 'Jenis wajib';

  @override
  String get errItemRefEmpty => 'Barang wajib';

  @override
  String get errItemNameEmpty => 'Nama barang wajib';

  @override
  String get errItemCategoryEmpty => 'Kategori wajib';

  @override
  String get errItemQuantityMin => 'Jumlah harus ≥ 1';

  @override
  String get errItemReturnDaysMin => 'Hari uji harus ≥ 1';

  @override
  String get errItemStatusEmpty => 'Status wajib';

  @override
  String get errItemNotFound => 'Barang tidak ditemukan atau terhapus';

  @override
  String get errEventTypeEmpty => 'Jenis peristiwa wajib';

  @override
  String get errEventDateFormat => 'Tanggal harus yyyy-MM-dd';

  @override
  String get errEventReturnDateFormat =>
      'Tanggal pengembalian harus yyyy-MM-dd';

  @override
  String get errIcatNameEmpty => 'Nama kategori wajib';

  @override
  String get errIcatKindEmpty => 'Jenis wajib';

  @override
  String get errSchTitleEmpty => 'Judul wajib';

  @override
  String get errSchDateFormat => 'Tanggal harus yyyy-MM-dd';

  @override
  String get errSchTimeFormat => 'Waktu harus HH:mm';

  @override
  String get errSchKindUnknown => 'Jenis tidak dikenal';

  @override
  String get errSchRepeatUnknown => 'Pengulangan tidak dikenal';

  @override
  String get errVltSiteEmpty => 'Nama wajib';

  @override
  String get errVltUserEmpty => 'Akun wajib';

  @override
  String get errVltSecretEmpty => 'Rahasia/nomor wajib';

  @override
  String get errVltTypeUnknown => 'Jenis entri tidak dikenal';

  @override
  String get errVltTotpBase32 => 'Rahasia TOTP harus Base32';

  @override
  String get errMkPassSet =>
      'Kata sandi utama sudah diatur (gunakan Ganti kata sandi)';

  @override
  String get errMkPassUnset => 'Kata sandi utama belum diatur';

  @override
  String get errMkUnavailable =>
      'Enkripsi belum siap — pulihkan dengan kata sandi utama';

  @override
  String get errGkInviteBad => 'Kode undangan salah atau amplop rusak';

  @override
  String get errGkEnvelopeBad =>
      'Amplop grup gagal dibuka (kunci tak cocok atau bukan penerima)';

  @override
  String get errGkContentBad => 'Isi amplop grup tidak sah';

  @override
  String get errCbKeyUnavailable =>
      'Enkripsi belum siap (pulihkan dengan kata sandi dulu)';

  @override
  String get errCbFormatBad => 'Format konten cadangan tidak cocok';

  @override
  String get errNetUnreachable =>
      'Tidak dapat menghubungi server. Periksa koneksi jaringan dan alamat server. Jika tetap gagal baru saja setelah memasang aplikasi, izinkan akses jaringan di pengaturan sistem (Data nirkabel / Jaringan lokal) lalu coba lagi.';

  @override
  String get errMedNameEmpty => 'Nama obat wajib';

  @override
  String get errMemberNameEmpty => 'Nama anggota tidak boleh kosong';

  @override
  String get errGkPhotoFekFail =>
      'Kunci foto gagal dibongkar (kunci tak cocok) — pulihkan kunci dulu sebelum berbagi';

  @override
  String get errSyncNotConfigured =>
      'Konfigurasikan dulu alamat server dan token';

  @override
  String get errE2eeAlreadyEnabled =>
      'E2EE sudah aktif di server — ketuk \"Buka dengan frasa utama\" dan masukkan frasa asli. Mengaktifkan ulang akan membuat kunci baru dan data lama tak terbaca';

  @override
  String get errE2eeLocalDataNoEnvelope =>
      'Perangkat ini memuat data terenkripsi dengan kunci lama, tetapi server tidak punya amplop kunci terkait. Mengaktifkan ulang membuat data itu permanen tak terbaca. Sambungkan ke server asal (ganti akun + frasa asli) atau pilih \"Hapus data lokal\"';

  @override
  String get errE2eeOtherDeviceEnabled =>
      'Perangkat lain mengaktifkan E2EE lebih dulu. Ketuk \"Buka dengan frasa utama\" dan gunakan frasa asli — mengaktifkan ulang membuat data lama tak terbaca';

  @override
  String get errE2eeEnvelopeMissing =>
      'Tidak ada amplop kunci di server (aktifkan dulu di perangkat asli)';

  @override
  String get errE2eeEnvelopeIncomplete =>
      'Amplop kunci server tidak lengkap (wrapped_dek hilang)';

  @override
  String get errE2eeRecoveryUnsupported =>
      'Versi server tidak mendukung kode pemulihan — perbarui server dulu';

  @override
  String get errE2eeRecoveryEnvelopeMissing =>
      'Tidak ada amplop kode pemulihan di server (buat dulu di perangkat asli)';

  @override
  String get errE2eeRecoveryEnvelopeIncomplete =>
      'Amplop pemulihan server tidak lengkap (wrapped_dek hilang)';

  @override
  String get errE2eeNoLocalRecoveryEnvelope =>
      'Tidak ada amplop pemulihan di perangkat ini';

  @override
  String get errE2eeKeyMismatchServer =>
      'Kunci lokal tidak cocok dengan amplop server dan frasa tidak dapat mendekripsinya. Kunci lokal lama dinonaktifkan; buka dengan frasa utama server saat ini atau gunakan kode pemulihan';

  @override
  String get errE2eePassWrong =>
      'Frasa salah (amplop server juga dicoba). Jika baru mengubahnya di perangkat lain, masukkan yang terbaru; jika gagal, periksa jaringan dan coba lagi';

  @override
  String get errE2eeLockedHint =>
      'Terkunci — masukkan frasa utama untuk membuka dan sinkron otomatis';

  @override
  String get errE2eeDecryptMismatch =>
      'Dekripsi gagal: kunci lokal tidak cocok dengan ciphertext server — di perangkat baru/setelah instal ulang, gunakan \"Buka dengan frasa utama\"';

  @override
  String get errGroupKeyEnvelopeMissing =>
      'Perangkat ini kehilangan amplop kunci grup — gabung ulang dengan kode undangan';

  @override
  String errGroupMemberKeysMissing(String count) {
    return 'Kunci publik identitas anggota hilang ($count) — rotasi dibatalkan';
  }

  @override
  String get errGroupMemberKeysUnavailable =>
      'Tidak dapat mengambil kunci publik anggota — rotasi tidak tersedia';

  @override
  String get errGroupInviteEnvelopeMissing =>
      'Undangan kehilangan amplop kuncinya';

  @override
  String get errGroupKeyNotReady =>
      'Sudah bergabung, tetapi kunci grup belum siap';

  @override
  String get errGroupKeyUnavailable =>
      'Kunci grup tidak tersedia — masuk ulang ke grup';

  @override
  String get errSubCategoryCreateFailed => 'Gagal membuat kategori';

  @override
  String get errGkInviteNoEnvelope =>
      'Undangan tanpa amplop kunci — minta pemilik grup membuat kode baru';

  @override
  String get errGkJoinKeysPending =>
      'Sudah bergabung, tetapi kunci grup belum siap — coba sinkron ulang, atau minta pemilik memutar dan mengundang ulang';

  @override
  String get errGkRotateMembersMissing =>
      'Sebagian anggota tanpa kunci publik identitas; rotasi dibatalkan — minta mereka menyelesaikan setup kunci dulu';

  @override
  String get forgetTitle => 'Catatan kilat';

  @override
  String get forgetLocalOnly => 'Hanya perangkat ini';

  @override
  String get forgetHint => 'Tulis sebaris — terbakar saat waktunya…';

  @override
  String get forgetAdd => 'Catat (TTL default)';

  @override
  String get forgetOptions => 'Opsi catatan';

  @override
  String get forgetDirectionLabel => 'Arah';

  @override
  String get forgetDirNone => 'Tidak ada';

  @override
  String get forgetDirOut => 'Dipinjamkan';

  @override
  String get forgetDirIn => 'Dipinjam';

  @override
  String get forgetAmountLabel => 'Jumlah (opsional)';

  @override
  String get forgetAmountInvalid => 'Format jumlah tidak valid';

  @override
  String get forgetNeedContent => 'Tulis sesuatu dulu';

  @override
  String get forgetSave => 'Simpan';

  @override
  String get forgetTtlLabel => 'Simpan selama';

  @override
  String forgetTtlDays(Object days) {
    return '$days hr';
  }

  @override
  String get forgetTtlCustom => 'Kustom';

  @override
  String forgetTtlCustomLabel(Object max) {
    return 'Hari (1-$max)';
  }

  @override
  String forgetTtlInvalid(Object max) {
    return 'Hari harus dalam 1-$max';
  }

  @override
  String get forgetSaveOptions => 'Opsi simpan';

  @override
  String get forgetEmpty => 'Belum ada — tulis sebaris; terbakar saat waktunya';

  @override
  String get forgetBurnToday => 'Terbakar hari ini';

  @override
  String get forgetBurnTomorrow => 'Terbakar besok';

  @override
  String forgetBurnInDays(Object days) {
    return 'Sisa $days hr';
  }

  @override
  String get forgetBurnNow => 'Terbakar';

  @override
  String get forgetSettleTooltip => 'Selesaikan (bakar sekarang)';

  @override
  String get forgetBurned => 'Terbakar';

  @override
  String forgetAdded(Object days) {
    return 'Tercatat — terbakar dalam $days hr';
  }

  @override
  String get vltTypePasskey => 'Passkey';

  @override
  String get vltSitePasskey => 'Situs atau layanan';

  @override
  String get vltFieldRecovery => 'Kode pemulihan (opsional)';

  @override
  String get vltAuthenticator => 'Kunci tersimpan di';

  @override
  String get vltAuthIcloud => 'Keychain iCloud';

  @override
  String get vltAuthBrowser => 'Peramban atau ponsel';

  @override
  String get vltAuthHardware => 'Kunci keamanan perangkat';

  @override
  String get vltAuthManager => 'Pengelola kata sandi';

  @override
  String get vltAuthOther => 'Lainnya';

  @override
  String get accE2eeIgnoreBtn => 'Abaikan baris lama (jangan tampilkan lagi)';

  @override
  String get placeKindName => 'Tempat';

  @override
  String get placeAddAction => 'Tambah tempat';

  @override
  String get placeEmpty =>
      'Belum ada tempat favorit — restoran, tempat rahasia, langanan rutin, kumpulkan';

  @override
  String get placeGroupUngrouped => 'Tanpa grup';

  @override
  String get placeFormAdd => 'Tambah tempat';

  @override
  String get placeFormEdit => 'Sunting tempat';

  @override
  String get placeFieldName => 'Nama tempat';

  @override
  String get placeFieldNote => 'Catatan (opsional)';

  @override
  String get placeFieldGroup => 'Grup (opsional)';

  @override
  String get placeAdded => 'Tersimpan sebagai favorit';

  @override
  String get placeUpdated => 'Diperbarui';

  @override
  String get placeDeleted => 'Dihapus';

  @override
  String placeDeleteConfirm(Object name) {
    return 'Hapus favorit «$name»?';
  }

  @override
  String get placeDeleteImpact =>
      'Hanya menghapus bookmark ini, data lain tidak terpengaruh.';

  @override
  String get clPageTitle => 'Daftar tugas';

  @override
  String get clCreate => 'Buat daftar';

  @override
  String get clPresetSection => 'Daftar preset';

  @override
  String get clMySection => 'Daftar saya';

  @override
  String get clMyEmpty =>
      'Belum ada daftar buatan sendiri — persiapan perjalanan, ceklis proyek… ketuk + di kanan bawah';

  @override
  String clSubtitle(Object n) {
    return '$n item';
  }

  @override
  String clSubtitleRich(Object n) {
    return '$n item · dengan instruksi';
  }

  @override
  String get clCreateTitle => 'Buat daftar baru';

  @override
  String clEditTitle(Object t) {
    return 'Sunting «$t»';
  }

  @override
  String get clFieldTitle => 'Judul daftar';

  @override
  String get clFieldItem => 'Item';

  @override
  String get clFieldDetail => 'Instruksi (opsional — cara/narakati)';

  @override
  String get clAddItem => 'Tambah item';

  @override
  String get clEdit => 'Sunting daftar';

  @override
  String get clResetChecks => 'Reset centang';

  @override
  String get clResetDone => 'Direset — bisa dicek ulang';

  @override
  String get clCreated => 'Daftar dibuat';

  @override
  String get clSaved => 'Daftar tersimpan';

  @override
  String get clGone => 'Daftar tidak ada (mungkin dihapus)';

  @override
  String get clErrTitleEmpty => 'Judul daftar wajib';

  @override
  String get clErrNoItems => 'Minimal satu item';

  @override
  String get placeFieldAddress => 'Alamat (opsional)';

  @override
  String get placeFieldAddressHint =>
      'mis. Jalan Zhongshan 88 (klik untuk navigasi)';

  @override
  String get placeFieldCoord => 'Koordinat (opsional)';

  @override
  String get placeFieldCoordHint =>
      'Tempel tautan bagikan peta atau koordinat, mis. -6.2, 106.8';

  @override
  String get albumTitle => 'Materi';

  @override
  String get albumEmpty =>
      'Belum ada konten — ketuk + di kanan bawah (foto/video/audio/berkas, terenkripsi ujung-ke-ujung)';

  @override
  String get albumAddPhoto => 'Tambah ke koleksi';

  @override
  String get albumRecStart => 'Mulai merekam';

  @override
  String get albumRecRunning => 'Merekam… ketuk «Berhenti» untuk menyimpan';

  @override
  String get albumRecHint =>
      'Rekaman disimpan terenkripsi di koleksi (hanya terlihat di perangkat ini dan yang tersinkron)';

  @override
  String get albumFormatsHint =>
      'Berkas: PDF/Word/Excel/PPT/TXT/Markdown/CSV/JSON/ZIP; media: MP3/M4A/WAV/MP4/MOV dll.; batas 128MB per berkas, terenkripsi ujung-ke-ujung';

  @override
  String get attachSectionTitle => 'Lampiran (enkripsi ujung-ke-ujung)';

  @override
  String get attachOcrHint =>
      'Ketuk foto untuk pratinjau — pengenalan teks tersedia di pratinjau';

  @override
  String get attachAddPhoto => 'Foto';

  @override
  String get attachAddVideo => 'Video';

  @override
  String get attachAddRec => 'Rekaman suara';

  @override
  String get attachAddFile => 'Berkas';

  @override
  String get attachAdd => 'Tambah lampiran';

  @override
  String get attachOpen => 'Buka';

  @override
  String attachBadType(Object ext) {
    return 'Tipe .$ext tidak didukung (PDF/Office/TXT/ZIP dll.)';
  }

  @override
  String get attachRec => 'Rekam';

  @override
  String get attachRecStop => 'Berhenti';

  @override
  String get attachMicDenied =>
      'Izin mikrofon ditolak (izinkan di pengaturan sistem lalu coba lagi)';

  @override
  String get attachVideo => 'Video';

  @override
  String get attachTooLarge =>
      'Berkas melebihi batas 128MB (pilih potongan lebih pendek atau kompres)';

  @override
  String get videoSourceTitle => 'Sumber video';

  @override
  String get videoSourceRecord => 'Rekam';

  @override
  String get videoSourceFromGallery => 'Dari galeri';

  @override
  String get videoSourceFilter => 'Berkas video';

  @override
  String mapOpenIn(Object a) {
    return 'Buka «$a» di peta';
  }

  @override
  String get mapOpenFailed =>
      'Gagal membuka peta (aplikasi peta belum terpasang?)';

  @override
  String get mapAmap => 'Amap';

  @override
  String get mapBaidu => 'Baidu Maps';

  @override
  String get mapApple => 'Apple Maps';

  @override
  String get mapGoogle => 'Google Maps';

  @override
  String get notifyTapStopBell => 'Ketuk notifikasi ini untuk menghentikan bel';

  @override
  String get rebootHintTitle =>
      'Tentang pengingat setelah ponsel dinyalakan ulang';

  @override
  String get rebootHintBody =>
      'Beberapa sistem (mis. Xiaomi/Redmi) membatasi aplikasi berjalan otomatis saat boot — setelah ponsel restart, pengingat mungkin tanpa notifikasi/bunyi. Izinkan jalur otomatis di pengaturan untuk memulihkannya. Tanpa itu pun tetap normal selama ponsel tidak direstart. Keputusan di tangan Anda.';

  @override
  String get clCopy => 'Salin daftar';

  @override
  String get clCopied => 'Tersalin ke «Daftar saya» — bisa diganti nama';

  @override
  String get clCopySuffix => '(salinan)';

  @override
  String get clExpandAll => 'Buka semua';

  @override
  String get clCollapseAll => 'Tutup semua';

  @override
  String get clResetPreset => 'Reset ke preset';

  @override
  String get clResetPresetConfirm =>
      'Hanya me-reset daftar ini: judul dan item kembali ke preset, centangan dan suntingan Anda dibuang.';

  @override
  String get overviewIncomeStructure => 'Struktur pemasukan';

  @override
  String get overviewExpenseLayers => 'Lapisan pengeluaran';

  @override
  String get overviewFixedExpense => 'Pengeluaran tetap';

  @override
  String get overviewVariableExpense => 'Pengeluaran variabel';

  @override
  String get overviewFixedTag => 'tetap';

  @override
  String get overviewTrend => 'Tren';

  @override
  String get overviewCashFlow => 'Arus kas';

  @override
  String get overviewNetWorth => 'Kekayaan bersih';

  @override
  String get accountsAssets => 'Aset';

  @override
  String get accountsLiabilities => 'Liabilitas';

  @override
  String get kindCounterparty => 'Lawan';

  @override
  String get ledgerSegOverview => 'Ringkasan';

  @override
  String get ledgerSegDetail => 'Detail';

  @override
  String get ledgerSegAccounts => 'Akun';

  @override
  String get filterBooks => 'Buku';

  @override
  String get filterAccounts => 'Akun';

  @override
  String get filterPeriodWeek => 'Minggu';

  @override
  String get filterPeriodMonth => 'Bulan';

  @override
  String get filterPeriodQuarter => 'Kuartal';

  @override
  String get filterPeriodYear => 'Tahun';

  @override
  String get bookHidden => 'disembunyikan';

  @override
  String get bookShow => 'Tampilkan';

  @override
  String get bookHide => 'Sembunyikan';

  @override
  String get accHidden => 'disembunyikan';

  @override
  String get accShow => 'Tampilkan';

  @override
  String get accHide => 'Sembunyikan';

  @override
  String get bookClosed => 'ditutup';

  @override
  String get prefWeekStart => 'Awal pekan';

  @override
  String get prefWeekStartMon => 'Senin';

  @override
  String get prefWeekStartSun => 'Minggu';

  @override
  String get admCancel => 'Batal';

  @override
  String get admCopy => 'Salin';

  @override
  String get admOk => 'OK';

  @override
  String get admUserEmail => 'Email';

  @override
  String get formDiscardChangesHint =>
      'Isi formulir belum disimpan; menutup akan kehilangan perubahan. Buang perubahan ini?';

  @override
  String get formDiscardChangesConfirm => 'Buang perubahan';

  @override
  String get categoryTier1 => 'Kategori';

  @override
  String get hierarchyCardTitle => 'Distribusi kebutuhan';

  @override
  String get categoryTier2 => 'Subkategori (opsional)';

  @override
  String get categoryTier2None => 'Hanya tingkat 1';

  @override
  String get regConfiguring => 'Mengonfigurasi enkripsi ujung-ke-ujung…';

  @override
  String get accStatusTierExpiry => 'Masa berlaku';

  @override
  String get entTierNoExpiry => 'Tanpa masa berlaku';

  @override
  String get loginProgress => 'Masuk…';

  @override
  String syncProgressBanner(Object count) {
    return 'Menyinkronkan data… (menarik $count baris)';
  }

  @override
  String get helpDataCollectionTitle => 'Daftar informasi yang dikumpulkan';

  @override
  String get helpDataSharingTitle => 'Daftar berbagi ke pihak ketiga';

  @override
  String get helpPermissionsTitle => 'Izin sistem';

  @override
  String get helpDisclaimerTitle => 'Penafian';

  @override
  String get helpDcCollectGroup => 'Informasi yang kami kumpulkan';

  @override
  String get helpDcNotCollectGroup => 'Yang tidak kami kumpulkan';

  @override
  String get helpDcLogsGroup => 'Log (disimpan 30 hari)';

  @override
  String get helpDcRowEmail => 'Alamat email';

  @override
  String get helpDcRowEmailP =>
      'Pendaftaran, verifikasi masuk, pemulihan akun, notifikasi';

  @override
  String get helpDcRowUsage => 'Pemakaian (byte/baris)';

  @override
  String get helpDcRowUsageP => 'Manajemen kuota dan tampilan pemakaian';

  @override
  String get helpDcRowActive => 'Waktu aktif terakhir';

  @override
  String get helpDcRowActiveP => 'Operasi layanan, perhitungan masa tunggu';

  @override
  String get helpDcRowDevice => 'Platform dan nama perangkat';

  @override
  String get helpDcRowDeviceP =>
      'Manajemen perangkat (daftar «Perangkat Saya»)';

  @override
  String get helpDcRowProfile => 'Nama panggilan & avatar';

  @override
  String get helpDcRowProfileP =>
      'Saling mengenali di berbagi keluarga (tersimpan terenkripsi)';

  @override
  String get helpDcRowOcr => 'Umpan balik kualitas pengenalan';

  @override
  String get helpDcRowOcrP =>
      'Hanya saat Anda mengirim email umpan balik secara aktif — dokumen terlampir hanya untuk memperbaiki pengenalan';

  @override
  String get helpDcNoContent => 'Isi data';

  @override
  String get helpDcNoContentP =>
      'Enkripsi ujung-ke-ujung — server secara teknis tak bisa membaca';

  @override
  String get helpDcNoContacts => 'Kontak / lokasi / info foto';

  @override
  String get helpDcNoContactsP => 'Tidak dikumpulkan, tidak diunggah';

  @override
  String get helpDcNoTrackers => 'ID iklan / ID perangkat';

  @override
  String get helpDcNoTrackersP => 'Tidak dikumpulkan';

  @override
  String get helpDcNoBehavior => 'Perilaku / aliran klik';

  @override
  String get helpDcNoBehaviorP =>
      'Tidak dikumpulkan; tanpa analitik pihak ketiga';

  @override
  String get helpDcRowLog => 'Alamat IP & jalur permintaan';

  @override
  String get helpDcRowLogP =>
      'Hanya untuk keamanan/pemecahan masalah; terhapus otomatis setelah 30 hari';

  @override
  String get helpDcRequired => 'diperlukan';

  @override
  String get helpDcOptional => 'opsional';

  @override
  String get helpDcFooter =>
      'Daftar ini disusun sesuai Pasal 17 PIPL Tiongkok; detailnya lihat «Kebijakan Privasi».';

  @override
  String get helpDsIntro =>
      'Kecuali kasus berikut, kami tidak memberikan informasi pribadi Anda ke pihak ketiga mana pun.';

  @override
  String get helpDsMail => 'Layanan surel (Alibaba Cloud)';

  @override
  String get helpDsMailP =>
      'Mengirim kode verifikasi dan notifikasi; yang dibagikan hanya alamat penerima. Kami memakai Alibaba Cloud DirectMail.';

  @override
  String get helpDsPay => 'Penyedia pembayaran (Apple / Google / Paddle)';

  @override
  String get helpDsPayP =>
      'Memproses pembayaran langganan; yang dibagikan info pesanan (tanpa isi data). Pembayaran diproses langsung penyedia; kami tidak menyimpan kredensial pembayaran.';

  @override
  String get helpDsNoSell => 'Tidak dijual ke pihak ketiga';

  @override
  String get helpDsNoSellP =>
      'Kami tidak menjual atau memperdagangkan informasi pribadi Anda.';

  @override
  String get helpDsNoAds => 'Bukan untuk iklan';

  @override
  String get helpDsNoAdsP =>
      'Tanpa iklan, analitik pihak ketiga, atau pelacakan perilaku.';

  @override
  String get helpDsNoTrain => 'Bukan untuk pelatihan AI';

  @override
  String get helpDsNoTrainP =>
      'Isi data terenkripsi — secara teknis tak bisa kami akses, apalagi dipakai melatih model.';

  @override
  String get helpPermCamera => 'Kamera (foto)';

  @override
  String get helpPermCameraP =>
      'Untuk mengambil lampiran foto saat Anda meminta; tidak diakses di latar belakang.';

  @override
  String get helpPermPhotos => 'Galeri foto (memilih)';

  @override
  String get helpPermPhotosP =>
      'Dipakai saat menambah lampiran foto — hanya foto yang Anda pilih, tanpa pemindaian menyeluruh.';

  @override
  String get helpPermNotif => 'Notifikasi (agenda/pengingat obat)';

  @override
  String get helpPermNotifP =>
      'Pengingat lokal yang dipicu di perangkat — tanpa komunikasi jaringan.';

  @override
  String get helpPermNetwork => 'Jaringan (sinkronisasi data)';

  @override
  String get helpPermNetworkP =>
      'Berkomunikasi dengan server sinkronisasi cloud — untuk sinkronisasi dan cadangan terenkripsi ujung-ke-ujung.';

  @override
  String get helpPermBiometric => 'Biometrik (Face ID / sidik jari)';

  @override
  String get helpPermBiometricP =>
      'Hanya memanggil prompt biometrik sistem — aplikasi tidak pernah mengumpulkan atau menyimpan data sidik jari/wajah dan hanya menerima hasil lolos/tidak; kredensial pembuka tersimpan di penyimpanan aman sistem.';

  @override
  String get helpPermFooter =>
      'Itu seluruh izin sistem yang diminta aplikasi ini. Kami tidak pernah meminta: kontak, lokasi latar belakang, atau akses papan klip di latar belakang.';

  @override
  String get helpDiscHealth => 'Catatan kesehatan';

  @override
  String get helpDiscHealthP =>
      'Fitur kesehatan hanya mencatat, mengingatkan, dan mengarsipkan kunjungan, obat, dan hasil pemeriksaan Anda. Tidak memberi saran, diagnosis, atau perawatan medis. Konsultasikan ke dokter berlisensi untuk masalah kesehatan.';

  @override
  String get helpDiscSecurity => 'Keamanan data';

  @override
  String get helpDiscSecurityP =>
      'Data Anda dilindungi enkripsi ujung-ke-ujung. Simpan kata sandi utama dan kode pemulihan dengan aman — bila hilang, data sisi server tak bisa dipulihkan. Ekspor cadangan rutin ke penyimpanan lokal aman.';

  @override
  String get helpDiscAvail => 'Ketersediaan layanan';

  @override
  String get helpDiscAvailP =>
      'Data secara default ada di perangkat Anda; gangguan cloud tidak memengaruhi pencatatan dan penampilan di perangkat ini. Tanggung jawab atas downtime dibatasi biaya yang Anda bayar dalam 12 bulan sebelumnya.';

  @override
  String get helpDiscUser => 'Tanggung jawab pengguna';

  @override
  String get helpDiscUserP =>
      'Anda bertanggung jawab atas akurasi data yang dimasukkan. Jangan memakai aplikasi ini untuk menyimpan konten ilegal.';

  @override
  String get helpDiscScope => 'Cakupan penafian';

  @override
  String get helpDiscScopeP =>
      'Sejauh diizinkan hukum, kami tidak bertanggung jawab atas kerugian tidak langsung atau kehilangan keuntungan. Kehilangan data akibat kata sandi yang hilang adalah sifat desain enkripsi ujung-ke-ujung dan tidak dapat diganti.';

  @override
  String get helpDocBackupTitle => 'Cadangan & ekspor';

  @override
  String get helpDocBackupBody =>
      'Semua data bisa diekspor kapan pun sebagai JSON/CSV di perangkat Anda. Data cloud terenkripsi ujung-ke-ujung dan tak terbaca server; berkas ekspor tidak terenkripsi — simpan di tempat aman.';

  @override
  String get helpDocSubTitle => 'Langganan & kuota';

  @override
  String get helpDocSubBody =>
      'Semua data secara default di perangkat — aplikasi langsung bisa dipakai; sinkronisasi dan cadangan cloud hadir dengan langganan hosting, dengan tingkat penyimpanan berbeda. Cek paket dan pemakaian di Kelola → Langganan.';

  @override
  String storageRowsCountN(Object n) {
    return '$n catatan';
  }

  @override
  String get consentGateTitle => 'Selamat datang di Abscondix';

  @override
  String get consentGatePrivacy => 'Poin Kebijakan Privasi';

  @override
  String get consentGateP1 =>
      'Kami hanya mengumpulkan email (untuk pendaftaran) dan metadata penggunaan — konten data Anda terenkripsi di perangkat, tak terbaca server';

  @override
  String get consentGateP2 =>
      'Tanpa iklan, tanpa pelacakan, tanpa analitik pihak ketiga, tanpa menjual data';

  @override
  String get consentGateP3 =>
      'Aplikasi ini memuat catatan kesehatan (data pribadi sensitif, persetujuan terpisah saat penggunaan pertama)';

  @override
  String get consentGateWarn => 'Pemberitahuan penting';

  @override
  String get consentGateWarnBody =>
      'Kata sandi utama dan kode pemulihan 12 kata hanya ada di perangkat Anda — bila hilang, data cloud tak bisa dipulihkan (sifat enkripsi ujung-ke-ujung). Pastikan mencadangkan kode pemulihannya.';

  @override
  String get consentGatePrivacyLink => 'Kebijakan Privasi lengkap';

  @override
  String get consentGateTermsLink => 'Ketentuan Layanan';

  @override
  String get consentGateAgree => 'Setuju & lanjutkan';

  @override
  String get consentGateDisagree => 'Tidak setuju';

  @override
  String get consentGateDisagreeTitle => 'Persetujuan diperlukan';

  @override
  String get consentGateDisagreeBody =>
      'Abscondix memerlukan pemahaman dan persetujuan Anda atas Kebijakan Privasi dan Ketentuan Layanan. Anda bisa meninjaunya kapan pun di Pusat Bantuan.';

  @override
  String get consentGateDisagreeRetry => 'Tinjau lagi';

  @override
  String get consentGateExit => 'Keluar aplikasi';

  @override
  String get regConsentLabel =>
      'Saya telah membaca dan menyetujui Ketentuan Layanan dan Kebijakan Privasi, serta memahami bahwa enkripsi ujung-ke-ujung berarti kata sandi hilang = data cloud tak bisa dipulihkan';

  @override
  String get healthConsentBarHint =>
      'Data kesehatan adalah informasi pribadi sensitif, terenkripsi ujung-ke-ujung hanya di perangkat dan cloud terenkripsi Anda. Anda bisa menghapus semua catatan kesehatan kapan pun.';

  @override
  String get healthConsentBarExpand => 'Lihat penjelasan lengkap';

  @override
  String get regConsentRequired =>
      'Centang kotak persetujuan untuk melanjutkan';

  @override
  String get fbEmailIntro =>
      'Ada masalah atau saran? Kirimi kami email. Email tidak bergantung pada server kami dan tetap terkirim saat gangguan.';

  @override
  String get fbOpenMail => 'Buka aplikasi surel';

  @override
  String get fbCopyAddress => 'Salin alamat email';

  @override
  String get fbCopied => 'Tersalin — tempel di aplikasi surel Anda';

  @override
  String get fbEmailNote =>
      'Surel Anda tidak melewati server kami. Lampirkan tangkapan layar langsung di aplikasi surel bila perlu.';

  @override
  String get fbMailSubject => 'Umpan balik Abscondix';

  @override
  String get diagLogTile => 'Ekspor log diagnostik';

  @override
  String get diagLogIntro =>
      'Log diagnostik hanya berisi info teknis (kesalahan, stack trace, nama modul, dan stempel waktu) — bukan data Anda. Disimpan lokal selama 30 hari. Lampirkan file yang diekspor ke email umpan balik untuk membantu mendiagnosis masalah.';

  @override
  String get diagLogConfirm => 'Ekspor';

  @override
  String get diagLogEmpty => 'Belum ada log untuk diekspor';

  @override
  String diagLogDone(String where) {
    return 'Log diagnostik diekspor: $where';
  }

  @override
  String get diagLogWhereShared =>
      'panel bagikan (lokasi yang Anda pilih saat menyimpan ke File di iOS)';

  @override
  String get diagLogWhereDownload => 'unduhan peramban (folder Unduhan bawaan)';

  @override
  String diagLogFailed(String error) {
    return 'Ekspor gagal: $error';
  }

  @override
  String fbMailBody(String version, String platform, String language) {
    return 'Jelaskan masalah atau saran Anda:\n\n\n—\nVersi aplikasi: $version\nPlatform: $platform\nBahasa: $language';
  }

  @override
  String entValidityLabel(String value) {
    return 'Masa berlaku: $value';
  }

  @override
  String get entValidityPermanent => 'Permanen';

  @override
  String entValidityUntil(String date) {
    return 'Hingga $date';
  }
}
