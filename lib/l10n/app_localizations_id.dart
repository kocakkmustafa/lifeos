// ignore: unused_import
import 'package:intl/intl.dart' as intl;
import 'app_localizations.dart';

// ignore_for_file: type=lint

/// The translations for Indonesian (`id`).
class AppLocalizationsId extends AppLocalizations {
  AppLocalizationsId([String locale = 'id']) : super(locale);

  @override
  String get pendingWithdrawalBannerLabel => 'Pemberitahuan privasi';

  @override
  String get pendingWithdrawalBannerClosed =>
      'Beberapa izin dimatikan demi keamanan Anda.';

  @override
  String get pendingWithdrawalBannerLoopStopped =>
      'Kami tidak dapat menyelesaikan pematian beberapa izin, jadi percobaan ulang dihentikan.';

  @override
  String get pendingWithdrawalBannerOk => 'Oke';

  @override
  String get pendingWithdrawalBannerReopen => 'Aktifkan izin kembali';

  @override
  String get bloodCatalogRangeTitle => 'Tentang rentang ini';

  @override
  String get bloodCatalogRangeBody =>
      'Ini adalah rentang dari katalog, bukan dari hasil laboratorium Anda. Periksa satuan dan rentang rujukan pada hasil Anda sendiri.';

  @override
  String get bloodCatalogReviewTitle => 'Tinjau hasil Anda';

  @override
  String get bloodCatalogReviewBody =>
      'Nilai di dalam atau di luar rentang ini tidak dapat digunakan sendirian untuk mendiagnosis atau menyingkirkan suatu kondisi. Diskusikan hasil Anda dengan tenaga medis yang berkualifikasi.';

  @override
  String get bloodCatalogUrgentNotice =>
      'Layar ini tidak menilai keadaan darurat. Jika ada gejala mendesak, segera cari pertolongan medis.';

  @override
  String get lifeGratitudeGuidance =>
      'Anda boleh membiarkan baris kosong. Simpan saat Anda siap.';

  @override
  String get lifeBreathingGuidance =>
      'Pilih irama dan ikuti pengatur waktu. Anda dapat menjeda kapan saja.';

  @override
  String get settingsMentorSampleLabel => 'CONTOH GAYA';

  @override
  String get settingsMentorCalmSample1 =>
      'Pilih satu langkah kecil yang terasa sanggup Anda lakukan hari ini.';

  @override
  String get settingsMentorCalmSample2 =>
      'Anda dapat menyesuaikan rencana tanpa meninggalkannya.';

  @override
  String get settingsMentorToughSample1 =>
      'Pilih tindakan berikutnya dan tentukan kapan Anda akan melakukannya.';

  @override
  String get settingsMentorToughSample2 =>
      'Buat rencana yang spesifik: apa, kapan, dan di mana?';

  @override
  String get settingsMentorStoicSample1 =>
      'Fokuslah pada hal yang dapat Anda pengaruhi hari ini.';

  @override
  String get settingsMentorStoicSample2 =>
      'Kembali ke langkah berikutnya yang berada dalam kendali Anda.';

  @override
  String get settingsMemoryCategoryEmpty =>
      'Belum ada catatan tersimpan dalam kategori ini.';

  @override
  String get settingsMemoryEmpty =>
      'Belum ada catatan tersimpan. Tambahkan catatan di atas untuk mengingat preferensi atau detail.';

  @override
  String get settingsMemoryExamples =>
      'Contoh: “Saya lebih suka berolahraga pagi” atau “Saya belajar paling baik di ruangan yang tenang”.';

  @override
  String settingsMemoryAddedOn(String date) {
    return 'Ditambahkan $date';
  }

  @override
  String todaySleepComputationExplanation(
    String wakeTime,
    String bedTime,
    String tibMinutes,
    String tibHours,
    String solMinutes,
    String wasoMinutes,
    String tstMinutes,
    String tstHours,
    String efficiencyPercent,
  ) {
    return 'METRIK TIDUR — CARA PERHITUNGAN\n\n1) Waktu di Tempat Tidur (TIB)\n   = Waktu Bangun − Waktu Tidur\n   = $wakeTime − $bedTime\n   = $tibMinutes menit  (${tibHours}j)\n\n2) Total Waktu Tidur (TST)\n   = TIB − SOL − WASO\n   = $tibMinutes − $solMinutes − $wasoMinutes\n   = $tstMinutes menit  (${tstHours}j)\n\n3) Efisiensi Tidur (SE%)\n   = (TST / TIB) × 100\n   = ($tstMinutes / $tibMinutes) × 100\n   = $efficiencyPercent%\n\nDefinisi\n  SOL  = Latensi Mulai Tidur (waktu hingga tertidur)\n  WASO = Terjaga Setelah Mulai Tidur (waktu terjaga pada malam hari)\n\nRujukan: Buysse et al. PSQI 1989; AASM Standards\n';
  }

  @override
  String get routinesSuggestMindHeadline => '07:00 — coba pada awal hari';

  @override
  String get routinesSuggestMindRationale =>
      'Cobalah waktu tenang yang cocok dengan pagi Anda.';

  @override
  String get routinesSuggestSleepHeadline => '22:00 — satu jam sebelum tidur';

  @override
  String get routinesSuggestSleepRationale =>
      'Pilih waktu tetap sebelum tidur yang sesuai untuk Anda.';

  @override
  String get routinesSuggestMovementHeadline => '17:30 — sore hari';

  @override
  String get routinesSuggestMovementRationale =>
      'Coba waktu ini dan sesuaikan dengan jadwal Anda.';

  @override
  String get routinesSuggestNutritionHeadline =>
      '08:00 — padukan dengan sarapan';

  @override
  String get routinesSuggestNutritionRationale =>
      'Gunakan sarapan sebagai pengingat rutinitas Anda.';

  @override
  String get routinesSuggestFocusHeadline => '09:30 — sesi fokus pagi';

  @override
  String get routinesSuggestFocusRationale =>
      'Sisihkan sesi fokus yang sesuai dengan kegiatan Anda.';

  @override
  String get rutinStringsRoutinesTitle => 'Rutinitas saya';

  @override
  String get rutinStringsRoutineScreenTitle => 'Rutinitas';

  @override
  String get rutinStringsRoutinesTodayLabel => 'Hari ini';

  @override
  String get rutinStringsRoutinesTodayCaption => 'rutinitas selesai';

  @override
  String get rutinStringsRoutinesTodayNoRoutine =>
      'Tidak ada rutinitas untuk hari ini';

  @override
  String get rutinStringsRoutineDoneToday => 'Selesai hari ini';

  @override
  String get rutinStringsRoutineWaitingToday => 'Menunggu hari ini';

  @override
  String rutinStringsRoutineLast7(String pct) {
    return '7 hari terakhir $pct';
  }

  @override
  String get rutinStringsRoutineMarkDone => 'Selesaikan hari ini';

  @override
  String rutinStringsRoutineMarkDoneFor(String name) {
    return 'Selesaikan $name hari ini';
  }

  @override
  String get rutinStringsRoutineMarkedDone => 'Selesai';

  @override
  String get rutinStringsRoutinesInsightsLink => 'Wawasan rutinitas';

  @override
  String get rutinStringsRoutinesEmptyTitle => 'Belum ada rutinitas';

  @override
  String get rutinStringsRoutinesEmptyBody =>
      'Anda belum punya rutinitas tersimpan. Rutinitas akan tampil di sini setelah dibuat.';

  @override
  String get rutinStringsRoutinesCountSuffix => 'rutinitas';

  @override
  String get rutinStringsInsightsTitle => 'Wawasan rutinitas';

  @override
  String get rutinStringsInsightsConsistency => 'Konsistensi';

  @override
  String get rutinStringsInsightsConsistencyCaption =>
      '30 hari terakhir, rata-rata per rutinitas';

  @override
  String get rutinStringsInsightsStatActive => 'Rutinitas aktif';

  @override
  String get rutinStringsInsightsStatLast30 => '30 hari terakhir';

  @override
  String get rutinStringsInsightsStatTotal => 'Total';

  @override
  String rutinStringsInsightTop(String name, int n) {
    String _temp0 = intl.Intl.pluralLogic(
      n,
      locale: localeName,
      other: '$n',
      one: '$n',
    );
    return 'Rutinitas yang paling sering Anda selesaikan dalam 30 hari terakhir: $name ($_temp0 hari).';
  }

  @override
  String rutinStringsInsightWeekday(String day) {
    return 'Hari terkuat Anda dalam seminggu: $day.';
  }

  @override
  String get rutinStringsInsightsModulesTitle => 'Menurut bidang';

  @override
  String rutinStringsInsightsModuleValue(int count, String pct) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count',
      one: '$count',
    );
    return '$_temp0 penyelesaian · $pct';
  }

  @override
  String get rutinStringsInsightsHealthTitle => 'Data kesehatan';

  @override
  String get rutinStringsRoutineStreakCaption => 'hari beruntun';

  @override
  String get rutinStringsRoutineLongest => 'Terpanjang';

  @override
  String get rutinStringsRoutineStrength => 'Kekuatan kebiasaan';

  @override
  String get rutinStringsRoutineLast30 => '30 hari terakhir';

  @override
  String rutinStringsRoutineDaysShort(int n) {
    return '$n hr';
  }

  @override
  String get rutinStringsRoutineFreezeNote =>
      'Satu hari kelonggaran dipakai; rentetan berlanjut.';

  @override
  String get rutinStringsRoutineTodayTitle => 'Hari ini';

  @override
  String get rutinStringsRoutineDetailsTitle => 'Detail';

  @override
  String get rutinStringsRoutineKvArea => 'Bidang';

  @override
  String get rutinStringsRoutineKvFrequency => 'Frekuensi';

  @override
  String get rutinStringsRoutineKvStreakType => 'Jenis rentetan';

  @override
  String get rutinStringsRoutineKvCritical => 'Penting';

  @override
  String get rutinStringsRoutineKvReminder => 'Pengingat';

  @override
  String get rutinStringsRoutineKvTracking => 'Pelacakan';

  @override
  String get rutinStringsRoutineKvIdentity => 'Kalimat identitas';

  @override
  String get rutinStringsRoutineKvTemplate => 'Sumber templat';

  @override
  String get rutinStringsRoutineYes => 'Ya';

  @override
  String get rutinStringsHeatmapTitle => '12 minggu terakhir';

  @override
  String get rutinStringsHeatmapLegendDone => 'Selesai';

  @override
  String get rutinStringsHeatmapLegendSkipped => 'Dilewati';

  @override
  String get rutinStringsHeatmapLegendNone => 'Tidak ada catatan';

  @override
  String rutinStringsHeatmapSummary(int done, int skipped) {
    String _temp0 = intl.Intl.pluralLogic(
      done,
      locale: localeName,
      other: '$done',
      one: '$done',
    );
    String _temp1 = intl.Intl.pluralLogic(
      skipped,
      locale: localeName,
      other: '$skipped',
      one: '$skipped',
    );
    return 'Dalam 12 minggu terakhir: $_temp0 hari selesai, $_temp1 dilewati.';
  }

  @override
  String get rutinStringsHeatmapStateDone => 'selesai';

  @override
  String get rutinStringsHeatmapStateSkipped => 'dilewati';

  @override
  String get rutinStringsHeatmapStateNone => 'tidak ada catatan';

  @override
  String get rutinStringsWeeklyTitle => 'Penyelesaian mingguan';

  @override
  String rutinStringsWeeklyChartLabel(String list) {
    return 'Hari selesai per minggu: $list';
  }

  @override
  String rutinStringsWeeklySummary(int total, int best) {
    String _temp0 = intl.Intl.pluralLogic(
      total,
      locale: localeName,
      other: '$total',
      one: '$total',
    );
    String _temp1 = intl.Intl.pluralLogic(
      best,
      locale: localeName,
      other: '$best',
      one: '$best',
    );
    return '$_temp0 hari selesai dalam 12 minggu. Minggu terbaik: $_temp1 hari.';
  }

  @override
  String get rutinStringsWeeklyEmpty =>
      'Tidak ada hari yang selesai pada periode ini.';

  @override
  String get rutinStringsRoutineNotesTitle => 'Catatan';

  @override
  String get routinesSuggestFinanceWeeklyHeadline =>
      'Minggu 20:00 — tinjauan mingguan';

  @override
  String get routinesSuggestFinanceWeeklyRationale =>
      'Sisihkan waktu setiap minggu untuk meninjau keuangan Anda.';

  @override
  String get routinesSuggestHealthFallbackHeadline => 'Coba pukul 07:30';

  @override
  String get routinesSuggestHealthFallbackRationale =>
      'Pilih waktu tetap yang sesuai dengan kegiatan Anda.';

  @override
  String get routinesSuggestFinanceFallbackHeadline =>
      'Pertimbangkan tinjauan mingguan';

  @override
  String get routinesSuggestFinanceFallbackRationale =>
      'Coba jadwal mingguan dan sesuaikan sesuai kebutuhan.';

  @override
  String get routinesSuggestEducationFallbackHeadline =>
      '09:00 — waktu fokus pagi';

  @override
  String get routinesSuggestEducationFallbackRationale =>
      'Pilih waktu belajar yang sesuai dengan jadwal Anda.';

  @override
  String get financeMerchantLabel => 'Penjual';

  @override
  String get lifeJournalTemplatesSub => 'Syukur, Stoa, Morning Pages';

  @override
  String get brainInsightsRecordedData => 'DATA TERCATAT';

  @override
  String get nightThemeSystem => 'Sistem';

  @override
  String get nightThemeLight => 'Terang';

  @override
  String get nightThemeDark => 'Gelap';

  @override
  String get nightThemeHelp => 'Sistem mengikuti tampilan perangkat Anda.';

  @override
  String get ageGateTitle => 'Sebelum mulai';

  @override
  String get ageGateIntro =>
      'Beri tahu kami tahun dan bulan lahir Anda. Kami hanya menyimpan hasil pemeriksaan ini, tidak pernah tanggal lahir Anda.';

  @override
  String get ageGateYearLabel => 'Tahun lahir';

  @override
  String get ageGateMonthLabel => 'Bulan lahir';

  @override
  String get ageGateContinue => 'Lanjut';

  @override
  String get ageGateLockedTitle => 'LifeOS tidak tersedia untuk Anda';

  @override
  String get ageGateLockedBody =>
      'Terima kasih telah jujur. LifeOS dibuat untuk orang dewasa, jadi kami tidak dapat membuka aplikasi untuk Anda. Tidak ada yang dihapus dari perangkat ini, dan Anda dapat mengekspor data kapan saja.';

  @override
  String get ageGateExportData => 'Ekspor data saya';

  @override
  String get health => 'Kesehatan';

  @override
  String get finance => 'Keuangan';

  @override
  String get education => 'Pendidikan';

  @override
  String get life => 'Kehidupan';

  @override
  String get profile => 'Profil';

  @override
  String get steps => 'Langkah';

  @override
  String get sleep => 'Tidur';

  @override
  String get heartRate => 'Detak Jantung';

  @override
  String get weight => 'Berat Badan';

  @override
  String get budget => 'Anggaran';

  @override
  String get goals => 'Target';

  @override
  String get journal => 'Jurnal';

  @override
  String get vehicle => 'Kendaraan';

  @override
  String get today => 'Hari Ini';

  @override
  String get save => 'Simpan';

  @override
  String get cancel => 'Batal';

  @override
  String get delete => 'Hapus';

  @override
  String get edit => 'Edit';

  @override
  String get add => 'Tambah';

  @override
  String get search => 'Cari';

  @override
  String get loading => 'Memuat...';

  @override
  String get error => 'Kesalahan';

  @override
  String get success => 'Berhasil';

  @override
  String get retry => 'Coba Lagi';

  @override
  String get version => 'Versi';

  @override
  String get calories => 'Kalori';

  @override
  String get protein => 'Protein';

  @override
  String get carbs => 'Karbohidrat';

  @override
  String get fat => 'Lemak';

  @override
  String get fiber => 'Serat';

  @override
  String get water => 'Air';

  @override
  String get medicalDisclaimerTitle => 'Penafian Medis';

  @override
  String get medicalDisclaimerBody =>
      'LifeOS adalah alat yang dirancang untuk membantu Anda mencatat metrik kesehatan pribadi. Aplikasi ini tidak dimaksudkan untuk mendiagnosis, mengobati, atau memberikan saran medis. Data dan wawasan dalam aplikasi tidak menggantikan tenaga kesehatan yang berkualifikasi.\n\nJangan membuat keputusan kesehatan hanya berdasarkan data LifeOS. Konsultasikan dengan tenaga kesehatan berlisensi sebelum mengubah obat, perawatan, atau memulai program baru.\n\nDalam keadaan darurat, segera hubungi nomor darurat setempat.\n\nDengan menggunakan LifeOS, Anda menerima penafian ini.';

  @override
  String get medicalDisclaimerAcceptCheckbox =>
      'Saya telah membaca dan menerima penafian ini';

  @override
  String get medicalDisclaimerAcceptButton => 'Lanjutkan';

  @override
  String get medicalDisclaimerCloseButton => 'Tutup';

  @override
  String get close => 'Tutup';

  @override
  String get restorePurchases => 'Pulihkan';

  @override
  String get restoreCompleted =>
      'Pemulihan diminta. Akses akan muncul setelah pembelian diverifikasi. Jika tidak ada perubahan, periksa akun yang digunakan di toko aplikasi Anda.';

  @override
  String get subscriptionActivated => 'Langganan Anda kini aktif.';

  @override
  String get addVehicle => 'Tambah Kendaraan';

  @override
  String get invalidNumber => 'Masukkan angka yang valid';

  @override
  String get biologicalAge => 'Usia Biologis';

  @override
  String get brainTopBarLabel => 'Otak';

  @override
  String get brainCrossPatternsHero => 'Pola lintas data.';

  @override
  String get appFailureDetailsLabel => 'Detail';

  @override
  String get brainAskSectionLabel => 'TANYA OTAK';

  @override
  String get brainAskHelper =>
      'Ajukan pertanyaan berdasarkan data kehidupan Anda sendiri — misalnya, \"apa yang saya lakukan pada hari-hari ketika tidur saya paling baik?\"';

  @override
  String get brainAskThinking => 'Otak sedang berpikir…';

  @override
  String get brainAskButton => 'Tanya otak';

  @override
  String get brainDisclaimerShort =>
      'Saran hanya untuk informasi; bukan saran diagnosis atau investasi.';

  @override
  String get brainInsightsEmpty =>
      'Belum ada pola. Analisis memerlukan setidaknya 14 hari dengan data yang beririsan, misalnya suasana hati dan tidur pada hari yang sama. Pola tidak dijamin akan ditemukan, meskipun datanya cukup.';

  @override
  String get brainInsightsEmptyCta => 'Mulai dengan templat';

  @override
  String get brainInsightActionCta => 'Jadikan ini rutinitas';

  @override
  String brainInsightsSummary(int total, int strong) {
    String _temp0 = intl.Intl.pluralLogic(
      total,
      locale: localeName,
      other: '$total',
      one: '$total',
    );
    String _temp1 = intl.Intl.pluralLogic(
      strong,
      locale: localeName,
      other: '$strong',
      one: '$strong',
    );
    return 'Saya menemukan $_temp0 hubungan — $_temp1 sinyal kuat. Mana yang ingin Anda lihat?';
  }

  @override
  String brainFilterAll(Object count) {
    return 'Semua · $count';
  }

  @override
  String brainFilterStrong(Object count) {
    return 'Kuat · $count';
  }

  @override
  String get brainNoStrongInFilter => 'Tidak ada pola kuat dalam filter ini.';

  @override
  String get brainCorrelationFootnote =>
      'Pola adalah korelasi. Kekuatan ≥ 0,85 kuat · 0,60–0,85 mungkin · minimal 14 hari yang sama. Ini tidak menyiratkan sebab akibat — hanya sinyal yang bergerak bersama.';

  @override
  String brainInsightSentencePositive(Object a, Object b) {
    return 'Saat \"$a\" meningkat, \"$b\" cenderung ikut meningkat.';
  }

  @override
  String brainInsightSentenceNegative(Object a, Object b) {
    return 'Saat \"$a\" meningkat, \"$b\" cenderung menurun.';
  }

  @override
  String get brainVerdictStrong => 'kuat';

  @override
  String get brainVerdictCandidate => 'mungkin';

  @override
  String brainInsightDetailStats(int n, Object r) {
    String _temp0 = intl.Intl.pluralLogic(
      n,
      locale: localeName,
      other: '$n',
      one: '$n',
    );
    return 'Diukur selama $_temp0 hari yang sama (r = $r).';
  }

  @override
  String brainInsightDetailRange(Object start, Object end) {
    return 'Rentang: $start – $end';
  }

  @override
  String get brainInsightNotCausation =>
      'Korelasi, bukan sebab akibat — sinyal yang layak diamati, bukan diagnosis.';

  @override
  String get brainInsightConfHigh => 'Keyakinan tinggi';

  @override
  String get brainInsightConfMedium => 'Keyakinan sedang';

  @override
  String get brainInsightConfLow => 'Keyakinan rendah';

  @override
  String get brainInsightConfUncertain => 'Belum pasti';

  @override
  String get periodSummaryTitle => 'Ringkasan periode';

  @override
  String get periodSummaryComputedNote =>
      'Dihitung di perangkat ini dari catatan Anda.';

  @override
  String get periodSummaryWeek => 'Minggu ini';

  @override
  String get periodSummaryMonth => 'Bulan ini';

  @override
  String get periodSummaryWeekSoFar =>
      'Minggu ini sejauh ini, dibandingkan dengan bagian yang sama dari minggu lalu.';

  @override
  String get periodSummaryMonthSoFar =>
      'Bulan ini sejauh ini, dibandingkan dengan bagian yang sama dari bulan lalu.';

  @override
  String get periodSummaryEmpty =>
      'Belum ada catatan di bidang ini untuk periode ini.';

  @override
  String periodSummaryRecords(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count catatan',
      one: '1 catatan',
    );
    return '$_temp0';
  }

  @override
  String periodSummaryDays(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'dalam $count hari',
      one: 'dalam 1 hari',
    );
    return '$_temp0';
  }

  @override
  String periodSummaryMean(String mean, String min, String max) {
    return 'Rata-rata $mean (terendah $min, tertinggi $max)';
  }

  @override
  String periodSummarySingleValue(String value) {
    return 'Satu nilai: $value';
  }

  @override
  String periodSummaryAbsent(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count entri ditandai tidak terjadi, dihitung 0',
      one: '1 entri ditandai tidak terjadi, dihitung 0',
    );
    return '$_temp0';
  }

  @override
  String get periodSummaryNoneThisPeriod =>
      'Tidak ada catatan pada periode ini';

  @override
  String periodSummaryPrevious(String records) {
    return 'Periode sebelumnya: $records';
  }

  @override
  String get periodSummaryNoPrevious =>
      'Tidak ada catatan pada periode sebelumnya, jadi tidak ada perbandingan.';

  @override
  String periodSummaryMeanChange(String delta) {
    return 'Perubahan rata-rata: $delta';
  }

  @override
  String get periodSummaryMeanSame => 'Rata-rata tidak berubah';

  @override
  String get periodSummaryMeanTooLittle =>
      'Nilai terlalu sedikit untuk membandingkan rata-rata.';

  @override
  String get periodSummaryMeanNotComparable =>
      'Rata-rata tidak dapat dibandingkan.';

  @override
  String periodSummarySources(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count catatan',
      one: '1 catatan',
    );
    return 'Sumber: $_temp0';
  }

  @override
  String periodSummarySourcesMore(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count catatan lagi tidak ditampilkan',
      one: '1 catatan lagi tidak ditampilkan',
    );
    return '$_temp0';
  }

  @override
  String get periodSummarySourceAbsent => 'tidak terjadi';

  @override
  String get periodSummaryHiddenNote =>
      'Bidang yang kategorinya dimatikan di pengaturan memori tidak ditampilkan di sini.';

  @override
  String get periodSummaryNearZero => 'hampir 0';

  @override
  String brainInsightConfDays(int n) {
    String _temp0 = intl.Intl.pluralLogic(
      n,
      locale: localeName,
      other: '$n',
      one: '$n',
    );
    return '$_temp0 hari data';
  }

  @override
  String brainInsightConfInsufficient(int n) {
    String _temp0 = intl.Intl.pluralLogic(
      n,
      locale: localeName,
      other: '$n',
      one: '$n',
    );
    return 'Data belum cukup ($_temp0 hari) — tidak ada hubungan yang diklaim';
  }

  @override
  String get brainInsightConfNotCausationShort => 'Hubungan, bukan sebab';

  @override
  String brainInsightSentenceLaggedPositive(Object a, Object b) {
    return 'Setelah hari dengan \"$a\" lebih tinggi, \"$b\" cenderung lebih tinggi keesokan harinya.';
  }

  @override
  String brainInsightSentenceLaggedNegative(Object a, Object b) {
    return 'Setelah hari dengan \"$a\" lebih tinggi, \"$b\" cenderung lebih rendah keesokan harinya.';
  }

  @override
  String brainInsightDetailInterval(Object low, Object high) {
    return 'Rentang 95% untuk r: $low hingga $high.';
  }

  @override
  String brainInsightDetailSplit(
    Object a,
    Object b,
    Object highDays,
    Object highMean,
    Object lowDays,
    Object lowMean,
  ) {
    return 'Hari dengan \"$a\" lebih tinggi (n=$highDays): rata-rata \"$b\" $highMean · hari lebih rendah (n=$lowDays): $lowMean.';
  }

  @override
  String brainInsightDetailSplitLagged(
    Object a,
    Object b,
    Object highDays,
    Object highMean,
    Object lowDays,
    Object lowMean,
  ) {
    return 'Setelah hari dengan \"$a\" lebih tinggi (n=$highDays): rata-rata \"$b\" keesokan harinya $highMean · setelah hari lebih rendah (n=$lowDays): $lowMean.';
  }

  @override
  String brainInsightSentenceLaterPositive(Object a, Object b, int days) {
    String _temp0 = intl.Intl.pluralLogic(
      days,
      locale: localeName,
      other: '$days',
      one: '$days',
    );
    return 'Setelah hari dengan \"$a\" lebih tinggi, \"$b\" cenderung lebih tinggi $_temp0 hari kemudian.';
  }

  @override
  String brainInsightSentenceLaterNegative(Object a, Object b, int days) {
    String _temp0 = intl.Intl.pluralLogic(
      days,
      locale: localeName,
      other: '$days',
      one: '$days',
    );
    return 'Setelah hari dengan \"$a\" lebih tinggi, \"$b\" cenderung lebih rendah $_temp0 hari kemudian.';
  }

  @override
  String brainInsightDetailSplitLater(
    Object a,
    Object b,
    int days,
    Object highDays,
    Object highMean,
    Object lowDays,
    Object lowMean,
  ) {
    String _temp0 = intl.Intl.pluralLogic(
      days,
      locale: localeName,
      other: '$days',
      one: '$days',
    );
    return 'Setelah hari dengan \"$a\" lebih tinggi (n=$highDays): rata-rata \"$b\" $_temp0 hari kemudian $highMean · setelah hari lebih rendah (n=$lowDays): $lowMean.';
  }

  @override
  String brainInsightPendingNote(Object a, Object b, Object days) {
    return '\"$a\" × \"$b\": belum cukup hari bersama — masih dibutuhkan: $days.';
  }

  @override
  String get appLockTitle => 'LifeOS terkunci';

  @override
  String get appLockSubtitle => 'Buka kunci untuk melanjutkan.';

  @override
  String get appLockUnlock => 'Buka kunci';

  @override
  String get appLockReason => 'Buka kunci LifeOS untuk melihat data Anda';

  @override
  String get appLockUnavailable =>
      'Atur Face ID, Touch ID, sidik jari, atau kode sandi perangkat untuk memakai kunci aplikasi.';

  @override
  String get appLockSettingTitle => 'Kunci aplikasi';

  @override
  String get appLockSettingSub =>
      'Minta Face ID, sidik jari, atau kode sandi perangkat saat LifeOS dibuka.';

  @override
  String get brainStreakForgivenessNote =>
      'Melewatkan satu hari tidak memutus kebiasaan — penelitian menunjukkan bahwa satu kali terlewat tidak membuat Anda mundur. Lanjutkan dari tempat Anda berhenti.';

  @override
  String get reengageChannelName => 'Pengingat ringan';

  @override
  String get reengageChannelDesc =>
      'Ajakan sesekali yang ramah untuk melihat kembali apa yang dipelajari kembaran digital Anda — tanpa mendesak.';

  @override
  String get earlyWindowTitle => 'Minggu kedua — bagian tersulit';

  @override
  String get earlyWindowBody =>
      'Kebiasaan terbentuk rata-rata dalam sekitar 66 hari, dan minggu ke-2–3 adalah saat kebanyakan orang mulai melewatkannya. Melewatkan satu hari tidak membatalkan apa pun — melanjutkan sedikit demi sedikit sudah cukup.';

  @override
  String get reengageTitle => 'Minggu yang tenang — tidak apa-apa';

  @override
  String get reengageBody =>
      'Dua menit cukup untuk melihat apa yang dipelajari kembaran digital tentang Anda. Tidak perlu mencatat.';

  @override
  String get routinesTodayCompleteAction => 'Selesai';

  @override
  String get routinesSkipToday => 'Sengaja lewati hari ini';

  @override
  String get routinesSkipTodaySub =>
      'Tidak mengurangi rentetan atau kekuatan kebiasaan — ini pilihan, bukan kelalaian.';

  @override
  String routinesTodaySkippedSnack(Object name) {
    return '$name dilewati hari ini — rentetan Anda tetap aman.';
  }

  @override
  String get todayFreshStartKicker => 'AWAL BARU';

  @override
  String get todayFreshStartWeek =>
      'Minggu baru — saat yang tepat untuk memulai sesuatu yang kecil.';

  @override
  String get todayFreshStartMonth =>
      'Bulan baru — saat yang tepat untuk memulai sesuatu yang kecil.';

  @override
  String get todayFreshStartCta => 'Jelajahi program';

  @override
  String get todayFreshStartDismiss => 'Tidak hari ini';

  @override
  String get routinesStrengthLabel => 'KEKUATAN KEBIASAAN';

  @override
  String get routinesStrengthHint =>
      'Hari-hari terbaru berbobot lebih besar — satu kali terlewat menguranginya, tetapi tidak pernah mengulangnya dari nol.';

  @override
  String get settingsRowYourDataTitle => 'Tentang data Anda';

  @override
  String get settingsRowYourDataSub =>
      'Tempat penyimpanan, apa yang dilihat AI, dan apa yang disinkronkan';

  @override
  String get yourDataTitle => 'Data Anda';

  @override
  String get yourDataHero =>
      'Pencatatan lokal. Entri manual berfungsi secara offline.';

  @override
  String get yourDataWhereTitle => 'TEMPAT PENYIMPANAN';

  @override
  String get yourDataWhereBody =>
      'LifeOS menyimpan catatan di perangkat ini. Jika Anda mengaktifkan sinkronisasi cloud, catatan pengukuran yang didukung juga dikirim ke akun Anda. Perlindungan penyimpanan bergantung pada platform dan jenis penyimpanannya.';

  @override
  String get yourDataAiTitle => 'APA YANG DILIHAT AI';

  @override
  String get yourDataAiBody =>
      'AI daring hanya menerima teks yang ditampilkan dalam persetujuan terpisah untuk setiap permintaan, termasuk tanggal rujukan lokal bila diperlukan. Persetujuan tersebut menyebutkan penyedia dan modelnya. Riwayat tersimpan, foto, dan audio Anda tidak dilampirkan secara otomatis. Pencatatan manual dapat dilakukan secara luring tanpa AI.';

  @override
  String get yourDataSyncTitle =>
      'YANG DISINKRONKAN — HANYA JIKA ANDA MENGAKTIFKANNYA';

  @override
  String get yourDataSyncBody =>
      'Sinkronisasi cloud tidak aktif sampai Anda mengaktifkannya untuk akun yang sudah masuk. Sinkronisasi mencakup pengukuran dan entri yang didukung; ini bukan cadangan lengkap untuk setiap bagian. Tinjau rincian privasi sebelum mengaktifkan sinkronisasi atau sumber data eksternal.';

  @override
  String get yourDataProofTitle => 'LIHAT SENDIRI';

  @override
  String get yourDataProofBody =>
      'Pencatatan manual dan wawasan lokal yang tersedia dapat digunakan secara luring. AI daring opsional memerlukan koneksi, layanan yang tersedia, dan persetujuan Anda atas teks persis untuk setiap permintaan. Sinkronisasi cloud adalah pilihan terpisah; entri manual tetap tersedia saat AI tidak tersedia.';

  @override
  String get yourDataYoursTitle => 'DATA INI MILIK ANDA UNTUK DIBAWA';

  @override
  String get yourDataBackupCta => 'Cadangkan data Anda';

  @override
  String get yourDataPolicyCta => 'Kebijakan privasi';

  @override
  String get todayCaptureHint => 'Ketik: \"kopi 45, air 500, tidur 8 jam\"';

  @override
  String get todayCaptureVoiceStart => 'Ceritakan hari Anda';

  @override
  String get todayCaptureVoiceStop => 'Berhenti dan sisipkan teks';

  @override
  String get todayCaptureVoiceUnavailable =>
      'Input suara tidak tersedia di perangkat atau bahasa ini. Anda dapat mengetik sebagai gantinya.';

  @override
  String todayCaptureSaved(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count',
      one: '$count',
    );
    return '$_temp0 entri disimpan';
  }

  @override
  String get captureSheetTitle => 'INI YANG SAYA PAHAMI';

  @override
  String get captureSheetUnknown => 'tidak dipahami — tidak akan disimpan';

  @override
  String get captureSheetUnknownLabel => 'Tidak dipahami';

  @override
  String get captureSheetLowConfidence => 'periksa ini';

  @override
  String get captureSheetEdit => 'Perbaiki nilai';

  @override
  String get captureSheetEditInvalid =>
      'Nilai ini tidak sesuai untuk jenis entri ini.';

  @override
  String captureSheetApply(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count',
      one: '$count',
    );
    return 'Tambah $_temp0 entri';
  }

  @override
  String get captureSheetCancel => 'Batal';

  @override
  String get captureTypeExpense => 'Pengeluaran';

  @override
  String get captureTypeIncome => 'Pemasukan';

  @override
  String get captureTypeWater => 'Air';

  @override
  String get captureTypeSleep => 'Tidur';

  @override
  String get captureTypeCaffeine => 'Kafein';

  @override
  String get captureTypeWorkout => 'Olahraga';

  @override
  String get captureTypeSteps => 'Langkah';

  @override
  String get captureTypeMood => 'Suasana Hati';

  @override
  String get captureTypeBill => 'Tagihan';

  @override
  String get captureTypeAppointment => 'Janji temu';

  @override
  String get captureTypeWarranty => 'Garansi';

  @override
  String get captureTypeReceipt => 'Struk';

  @override
  String get captureSheetDateNeeded => 'tanggal diperlukan';

  @override
  String get captureTwinTitle => 'Sepertinya duplikat';

  @override
  String get captureTwinBody =>
      'Anda sudah menyimpan yang sangat mirip. Tetap tambahkan?';

  @override
  String get captureTwinAdd => 'Tetap tambahkan';

  @override
  String todayCaptureDuplicatesSkipped(Object count) {
    return '$count sudah tersimpan — dilewati';
  }

  @override
  String get financeDueTitle => 'JATUH TEMPO SEKARANG';

  @override
  String get financeDueConfirm => 'Catat';

  @override
  String get financeDueSkip => 'Lewati';

  @override
  String financeDueLoggedSnack(Object title) {
    return '$title dicatat';
  }

  @override
  String financeSubsYearlyTotal(Object amount) {
    return '≈ $amount / tahun';
  }

  @override
  String get financeSubsDueBadge => 'jatuh tempo sekarang';

  @override
  String get financeSubKindSubscription => 'Langganan';

  @override
  String get financeSubKindBill => 'Tagihan';

  @override
  String get financeSubKindRent => 'Sewa';

  @override
  String get financeSubKindSalary => 'Gaji';

  @override
  String get financeSubsFieldNextCharge =>
      'Tanggal jatuh tempo berikutnya (opsional)';

  @override
  String get financeBudgetMethodFlat => 'Bebas';

  @override
  String get financeBudgetMethod503020 => '50/30/20';

  @override
  String get financeBudgetMethodZeroBased => 'Berbasis nol';

  @override
  String financeBudgetUnassigned(Object amount) {
    return 'Belum dialokasikan: $amount';
  }

  @override
  String financeBudgetOverAssigned(Object amount) {
    return 'Alokasi berlebih: $amount';
  }

  @override
  String get financeBudgetAllAssigned => 'Setiap satuan uang memiliki tujuan.';

  @override
  String get financeBudgetNoIncomeNote =>
      'Belum ada pemasukan tercatat bulan ini — target tidak dapat dihitung, dan kami tidak mengarangnya.';

  @override
  String get financeBudgetApply503020 => 'Terapkan dari pemasukan nyata';

  @override
  String get financeBudget503020Applied =>
      '3 amplop ditetapkan dari pemasukan nyata bulan ini';

  @override
  String get financeBudgetCatNeeds => 'Kebutuhan';

  @override
  String get financeBudgetCatWants => 'Keinginan';

  @override
  String get financeBudgetCatSavings => 'Tabungan';

  @override
  String get financeReflectTitle => 'REFLEKSI MINGGUAN';

  @override
  String financeReflectObservation(Object amount, Object category) {
    return 'Minggu ini Anda membelanjakan $amount — paling banyak untuk $category.';
  }

  @override
  String get financeReflectQuestion =>
      'Mana yang terasa tepat, mana yang sekadar kebiasaan? Tanpa menghakimi — cukup mengamati.';

  @override
  String get financeReflectCta => 'Tulis catatan singkat';

  @override
  String get financeReflectJournalTitle => 'Refleksi keuangan mingguan';

  @override
  String get financeReflectSaved => 'Disimpan ke jurnal Anda';

  @override
  String get financeDueNotifTitle => 'Ada item berulang yang jatuh tempo';

  @override
  String get financeDueNotifBody =>
      'Konfirmasikan atau lewati di layar Keuangan — tidak ada yang dicatat tanpa tindakan Anda.';

  @override
  String get financeReflectNotifTitle => 'Refleksi keuangan 2 menit';

  @override
  String get financeReflectNotifBody =>
      'Minggu akan berakhir — lihat sekilas ke mana uang Anda digunakan.';

  @override
  String get brainInsightHideWrong => 'Salah · sembunyikan';

  @override
  String get brainMiniChartInsufficient => 'data tidak cukup';

  @override
  String get brainAskFieldHint => 'Ajukan pertanyaan kepada otak Anda…';

  @override
  String get brainAnswerNeedsModel =>
      'AI tidak tersedia. Data tersimpan dan pola lokal Anda tetap tersedia.';

  @override
  String get brainAnswerRoleTag => 'OTAK';

  @override
  String brainAnswerGroundedCells(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count',
      one: '$count',
    );
    return 'Berdasarkan $_temp0 sel — hanya data Anda.';
  }

  @override
  String get brainSettingsTopBar => 'Pengaturan Otak';

  @override
  String get brainSettingsSubtitle =>
      'Kelola ketersediaan Otak, penyimpanan lokal, dan pilihan privasi.';

  @override
  String get brainSettingsPrivacySection => '🔒 PRIVASI';

  @override
  String get brainSettingsPreparing => 'Menyiapkan…';

  @override
  String get brainSettingsCycleSection => '🩸 PELACAKAN MENSTRUASI / SIKLUS';

  @override
  String get brainSettingsCycleDesc =>
      'Seluruhnya tetap di perangkat Anda. Jika diaktifkan, kartu siklus muncul di layar Hari Ini; informasi fase melengkapi wawasan Anda bersama suasana hati/tidur.';

  @override
  String get brainSettingsOpenCycleTracking => 'Aktifkan pelacakan siklus';

  @override
  String get brainSettingsCycleCardOpened =>
      'Kartu siklus diaktifkan di layar Hari Ini.';

  @override
  String get brainSettingsStatsSection => '📊 STATISTIK OTAK';

  @override
  String get brainSettingsReportDesc =>
      'Ada respons AI yang salah atau tidak pantas? Tandai — laporan Anda tetap privat di perangkat ini.';

  @override
  String get aiReportTitle => 'Laporkan respons AI';

  @override
  String get aiReportSubtitle =>
      'Tandai jawaban AI yang tidak akurat atau tidak pantas. Laporan Anda disimpan di perangkat ini; Anda juga dapat mengirimnya sendiri ke dukungan lewat email.';

  @override
  String get aiReportReasonInaccurate => 'Tidak akurat';

  @override
  String get aiReportReasonInappropriate => 'Tidak pantas';

  @override
  String get aiReportReasonUnhelpful => 'Tidak membantu';

  @override
  String get aiReportReasonOther => 'Lainnya';

  @override
  String get aiReportNoteHint => 'Tambahkan detail (opsional)';

  @override
  String get aiReportSubmit => 'Simpan laporan';

  @override
  String get aiReportSaved =>
      'Terima kasih — laporan Anda disimpan di perangkat ini.';

  @override
  String get brainSettingsResetSection => '🗑 RESET OTAK';

  @override
  String get brainSettingsResetDesc =>
      'Menghapus secara permanen semua sel pengetahuan di otak Anda. Tindakan ini tidak dapat dibatalkan — berhati-hatilah.';

  @override
  String get brainSettingsResetting => 'Mereset…';

  @override
  String get brainSettingsResetButton => 'Reset otak';

  @override
  String get brainSettingsDisclaimerPlain =>
      'Otak Anda tetap di perangkat ini; AI daring hanya menerima teks yang Anda setujui untuk setiap permintaan. Saran bersifat informatif; bukan saran medis atau investasi.';

  @override
  String get brainSettingsDisclaimer =>
      'Saran Otak menggunakan informasi yang tersedia di aplikasi. Saran ini hanya untuk informasi, bukan saran diagnosis atau investasi.';

  @override
  String get brainSettingsPrivacyCard =>
      'Catatan Otak disimpan di perangkat ini. Status penyimpanan ditampilkan di sini, termasuk peringatan jika catatan bersifat sementara. AI daring opsional hanya mengirim teks yang Anda setujui untuk setiap permintaan; sinkronisasi cloud dan sumber data eksternal adalah pilihan terpisah.';

  @override
  String get brainStorageFallbackWarning =>
      'Database Otak terenkripsi tidak dapat dibuka di perangkat ini, sehingga Otak berjalan di memori sementara: apa pun yang ditulis dalam sesi ini TIDAK disimpan dan akan hilang saat Anda menutup aplikasi. Memulai ulang aplikasi biasanya mengatasinya.';

  @override
  String get brainSettingsModelLabel => 'Model';

  @override
  String get brainSettingsTierLabel => 'Tingkat';

  @override
  String get brainSettingsStatusLabel => 'Status';

  @override
  String get brainSettingsStatusLoaded => 'Dimuat';

  @override
  String get brainSettingsCapabilitiesLabel => 'Kemampuan';

  @override
  String get brainTierBasic => 'Dasar (hanya teks)';

  @override
  String get brainTierStandard => 'Standar (teks + RAG)';

  @override
  String get brainTierFull => 'Lengkap (multimodal)';

  @override
  String get brainTierNone => 'Tidak ada';

  @override
  String get brainCapabilityGenerate => 'Pembuatan teks';

  @override
  String get brainCapabilityEmbed => 'Pencarian semantik';

  @override
  String get brainCapabilityFunctionCall => 'Ekstraksi terstruktur';

  @override
  String get brainCapabilityTranscribe => 'Ucapan ke teks';

  @override
  String get brainCapabilityVision => 'Pemahaman visual';

  @override
  String get brainSettingsCellCountEmpty =>
      'Otak Anda belum memiliki sel pengetahuan. Isi awal melalui \"Penyiapan Otak\" atau proses hari Anda dengan \"Laporan Z\".';

  @override
  String brainSettingsCellCount(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count',
      one: '$count',
    );
    return 'Otak Anda memiliki $_temp0 sel pengetahuan.';
  }

  @override
  String get brainSettingsDownloadFailed =>
      'Tidak dapat memuat model. Periksa memori perangkat yang tersedia. Unduhan baru memerlukan koneksi jaringan, persetujuan pengunduhan, dan kredensial Hugging Face yang terverifikasi. Anda dapat mencoba lagi.';

  @override
  String get brainSettingsResetDone => 'Otak Anda telah direset.';

  @override
  String get brainSettingsResetDialogBody =>
      'SEMUA sel pengetahuan di otak Anda (profil kesehatan, target, hari yang diproses, pola yang diekstrak) akan dihapus secara permanen.';

  @override
  String get brainSettingsResetIrreversible =>
      'Tindakan ini tidak dapat dibatalkan.';

  @override
  String get brainSettingsCancel => 'Batal';

  @override
  String get brainSetupTopBar => 'Penyiapan Otak';

  @override
  String get brainSetupTitle => 'Isi awal otak Anda';

  @override
  String get brainSetupSubtitle =>
      'Informasi yang Anda berikan tetap DI PERANGKAT ANDA dan membangun otak pribadi Anda. Informasi ini tidak dilampirkan secara otomatis ke permintaan AI daring — AI opsional hanya mengirim teks yang Anda setujui setiap kali. Bagikan sebanyak yang Anda inginkan, semuanya opsional.';

  @override
  String get privacyHook3 =>
      'AI daring opsional memerlukan koneksi dan persetujuan Anda atas teks persis untuk setiap permintaan. Persetujuan menyebutkan penyedia dan modelnya. Entri manual dapat dilakukan tanpa AI.';

  @override
  String get brainSetupHealthSection => '🩺 PROFIL KESEHATAN';

  @override
  String get brainSetupHealthDesc =>
      'Agar Otak menjaga keamanan sarannya — informasi yang Anda tambahkan bukan diagnosis, hanya konteks.';

  @override
  String get brainSetupDiseasesLabel => 'Kondisi';

  @override
  String get brainSetupDiseasesHint => 'mis. Diabetes tipe 2';

  @override
  String get brainSetupAllergiesLabel => 'Alergi';

  @override
  String get brainSetupAllergiesHint => 'mis. Kacang tanah, serbuk sari';

  @override
  String get brainSetupMedicationsLabel => 'Obat';

  @override
  String get brainSetupMedicationsHint => 'mis. Metformin';

  @override
  String get brainSetupSupplementsLabel => 'Suplemen';

  @override
  String get brainSetupSupplementsHint => 'mis. Vitamin D, omega-3';

  @override
  String get brainSetupCurrentSelfSection => '🪞 DIRI SAYA SAAT INI';

  @override
  String get brainSetupCurrentSelfHint =>
      'Bagaimana Anda menggambarkan diri Anda saat ini?';

  @override
  String get brainSetupDreamSelfSection => '✨ DIRI IMPIAN SAYA';

  @override
  String get brainSetupDreamSelfHint => 'Anda ingin menjadi seperti apa?';

  @override
  String get brainSetupGoalsSection => '🎯 TARGET';

  @override
  String get brainSetupGoalsDesc => 'Bisa konkret atau abstrak.';

  @override
  String get brainSetupGoalsLabel => 'Target Anda';

  @override
  String get brainSetupGoalsHint => 'Lari maraton / Kurangi waktu layar…';

  @override
  String get brainSetupSeeding => 'Membangun otak…';

  @override
  String get brainSetupBuildButton => 'Bangun otak saya';

  @override
  String get brainSetupSkipButton => 'Lewati untuk sekarang';

  @override
  String get brainSetupNeedAtLeastOne =>
      'Tambahkan setidaknya satu informasi untuk membangun otak Anda (kondisi, target, atau \"diri saya saat ini\").';

  @override
  String brainSetupBuiltSnack(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count',
      one: '$count',
    );
    return 'Otak Anda dibangun dengan $_temp0 informasi.';
  }

  @override
  String brainSetupResultSuccess(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count',
      one: '$count',
    );
    return 'Otak Anda dibangun dengan $_temp0 informasi. Kini siap membaca hari-hari Anda hanya dari data Anda sendiri.';
  }

  @override
  String get brainSetupResultEmpty =>
      'Tidak ditemukan informasi untuk ditambahkan ke Otak. Isi kolom dan coba lagi jika Anda mau.';

  @override
  String get brainSetupResultRoleTag => 'OTAK · DIBANGUN';

  @override
  String get brainSetupDisclaimer =>
      'Informasi yang Anda berikan tetap di perangkat Anda. Saran hanya untuk informasi; bukan saran diagnosis atau investasi.';

  @override
  String get brainSetupAddButton => 'Tambah';

  @override
  String get brainZReportMicFailed =>
      'Mikrofon tidak dapat dimulai — perekaman tidak dimulai dan tidak ada yang direkam. Periksa izin mikrofon, atau ketik cerita hari Anda di bawah.';

  @override
  String get brainZReportMicDenied =>
      'Akses mikrofon ditolak, jadi perekaman tidak dimulai. Untuk mengizinkannya, buka Pengaturan, masuk ke izin aplikasi ini dan aktifkan Mikrofon — atau ketik cerita hari Anda di bawah.';

  @override
  String get brainZReportMicOpenSettings => 'Buka pengaturan';

  @override
  String get brainZReportPhotoPrompt =>
      'Jelaskan makanan dan minuman yang Anda lihat di foto ini, beserta perkiraan porsinya. Jawab dalam satu kalimat pendek. Jika tidak yakin, katakan demikian daripada menebak.';

  @override
  String get brainZReportPhotosPartlyAnalyzed =>
      'Beberapa foto tidak dapat dianalisis dan tidak disertakan. Periksa teks di atas sebelum memproses.';

  @override
  String get brainZReportPhotosNotAnalyzed =>
      'Foto Anda tidak dianalisis: analisis foto belum tersedia saat ini. Foto tidak ditambahkan ke laporan hari ini.';

  @override
  String get brainZReportAbsentValue => 'tidak terjadi';

  @override
  String get brainZReportTopBar => 'Laporan Z';

  @override
  String get brainZReportTitle => 'Proses hari Anda ke dalam Otak';

  @override
  String get brainZReportSubtitle =>
      'Pada malam hari, ceritakan hari Anda dalam beberapa kalimat — Otak belajar hanya dari data ANDA, yang tetap ada di perangkat Anda. Jika Anda memakai AI daring untuk memprosesnya, hanya teks yang Anda setujui yang dikirim.';

  @override
  String get brainZReportVoiceSection => '🎙 LAPORAN SUARA';

  @override
  String get brainZReportVoiceDesc =>
      'Mulai merekam, ceritakan hari Anda, lalu hentikan. Setelah ditranskripsikan, Anda dapat mengedit teks di bawah — atau mengetiknya sendiri.';

  @override
  String get brainZReportFoodSection => '🍽 FOTO MAKANAN';

  @override
  String get brainZReportFoodDesc =>
      'Foto makanan Anda — setelah AI siap, setiap foto dianalisis secara otomatis (jenis makanan + porsi).';

  @override
  String get brainZReportTakePhoto => 'Ambil foto';

  @override
  String get brainZReportPickGallery => 'Pilih dari galeri';

  @override
  String get brainZReportAutoAnalyzed =>
      'Dianalisis secara otomatis setelah AI siap.';

  @override
  String get brainZReportProcessSection => '📝 PROSES HARI INI';

  @override
  String get brainZReportProcessing => 'Otak sedang memproses…';

  @override
  String get brainZReportEmptyNote =>
      'Untuk memproses, ceritakan hari Anda dalam beberapa kalimat atau tambahkan foto makanan terlebih dahulu.';

  @override
  String get brainZReportNoMetrics =>
      'Belum ada hal terukur yang dapat diekstrak dari laporan ini.';

  @override
  String brainZReportResultProcessed(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count',
      one: '$count',
    );
    return '$_temp0 pengukuran diproses ke dalam Otak. Hari Anda kini menjadi bagian dari pola lintas bidang Anda.';
  }

  @override
  String get brainZReportResultRoleTag => 'OTAK · DIPROSES';

  @override
  String brainZReportNeedsConfirmation(Object metrics) {
    return 'Metrik ini menunggu konfirmasi (kemungkinan hitung ganda): $metrics.';
  }

  @override
  String get brainZReportTranscriptHint =>
      'Apa yang Anda lakukan hari ini? mis. \"Saya minum 2 liter air, berjalan 8.000 langkah, berjalan kaki 30 menit pada sore hari…\"';

  @override
  String get brainZReportTranscribing => 'Mentranskripsikan…';

  @override
  String get brainZReportStopRecording => 'Hentikan perekaman';

  @override
  String get brainZReportStartRecording => 'Mulai merekam';

  @override
  String get brainZReportRecordingPulse => 'Merekam';

  @override
  String get brainZReportDisclaimer =>
      'Saran hanya untuk informasi; bukan saran diagnosis atau investasi.';

  @override
  String get brainCycleOptInQuestion =>
      'Ingin melacak menstruasi / siklus Anda?';

  @override
  String get brainCycleOptInPrivacy =>
      'Seluruhnya tetap di perangkat Anda dan tidak pernah keluar. Anda dapat menonaktifkannya dan menghapus semua data kapan saja.';

  @override
  String get brainCycleOptInYes => 'Ya, atur';

  @override
  String get brainCycleOptInNo => 'Tidak';

  @override
  String get brainCycleOptInSkip => 'Lewati untuk sekarang';

  @override
  String get brainCycleSetupTitle => 'PENGATURAN SIKLUS';

  @override
  String get brainCycleAvgLength => 'Panjang siklus rata-rata';

  @override
  String get brainCycleLastPeriodStart => 'Awal menstruasi terakhir';

  @override
  String get brainCycleRegularityLabel => 'Keteraturan';

  @override
  String get brainCycleStatusOptional => 'Status (opsional)';

  @override
  String get brainCycleClear => 'hapus';

  @override
  String get brainCycleSaving => 'Menyimpan…';

  @override
  String get brainCycleSave => 'Simpan';

  @override
  String brainCycleStepperDays(int value) {
    String _temp0 = intl.Intl.pluralLogic(
      value,
      locale: localeName,
      other: '$value',
      one: '$value',
    );
    return '$_temp0 hari';
  }

  @override
  String get brainCycleChange => 'ubah';

  @override
  String get brainCycleTodaysPhase => 'FASE HARI INI';

  @override
  String saglikDetayStringsBloodLastTest(String date) {
    return 'Tes terakhir · $date';
  }

  @override
  String get saglikDetayStringsBloodValuesWord => 'nilai';

  @override
  String saglikDetayStringsBloodReference(
    String low,
    String high,
    String unit,
  ) {
    return 'rujukan $low–$high $unit';
  }

  @override
  String get saglikDetayStringsThisValue => 'Nilai ini';

  @override
  String get saglikDetayStringsConsultTag => 'Bicara dengan dokter';

  @override
  String get saglikDetayStringsRecoveryToday => 'Pemulihan · hari ini';

  @override
  String get saglikDetayStringsFactors => 'Faktor';

  @override
  String get saglikDetayStringsRecoveryEmptyBody =>
      'Pemulihan akan tampil di sini setelah data tidur, HRV, atau detak jantung tersedia.';

  @override
  String get saglikDetayStringsStressDailyEmpty => 'Belum ada catatan stres.';

  @override
  String get saglikDetayStringsAnalysisHeroLabel => 'Analisis · terbaru';

  @override
  String saglikDetayStringsAnalysisHeroCaption(int perf, int def) {
    return '$perf performa · $def nutrisi dan metabolik';
  }

  @override
  String get saglikDetayStringsAnalysisCountWord => 'wawasan';

  @override
  String get saglikDetayStringsSeverityAlert => 'Peringatan';

  @override
  String get saglikDetayStringsSeverityWarning => 'Perhatian';

  @override
  String get saglikDetayStringsSeverityNudge => 'Saran';

  @override
  String get saglikDetayStringsSeverityInfo => 'Info';

  @override
  String get saglikDetayStringsProgramTrainingTab => 'Latihan';

  @override
  String get saglikDetayStringsProgramNutritionTab => 'Nutrisi';

  @override
  String get saglikDetayStringsProgramMedsTab => 'Obat';

  @override
  String get saglikDetayStringsProgramRoutineTab => 'Rutinitas';

  @override
  String get saglikDetayStringsProgramReadOnlyNote =>
      'Layar ini menampilkan program Anda yang tersimpan. Mengubahnya lewat obrolan segera hadir.';

  @override
  String get saglikDetayStringsProgramActive => 'Aktif';

  @override
  String get saglikDetayStringsProgramPaused => 'Dijeda';

  @override
  String get brainCycleEdit => 'Edit';

  @override
  String get brainCycleLengthRow => 'Panjang siklus';

  @override
  String brainCycleLengthDaysValue(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count',
      one: '$count',
    );
    return '$_temp0 hari';
  }

  @override
  String get brainCycleStatusRow => 'Status';

  @override
  String get brainCycleRegularityRegular => 'Teratur';

  @override
  String get brainCycleRegularityIrregular => 'Tidak teratur';

  @override
  String get brainCycleStatusPregnancy => 'Kehamilan';

  @override
  String get brainCycleStatusBreastfeeding => 'Menyusui';

  @override
  String get brainCycleStatusBirthControl => 'Kontrasepsi';

  @override
  String get brainCycleStatusPerimenopause => 'Perimenopause';

  @override
  String get brainCycleSyncAction => 'Perbarui dari data kesehatan';

  @override
  String get brainCycleSyncDialogTitle => 'Perbarui tanggal acuan siklus?';

  @override
  String brainCycleSyncDialogBody(String date) {
    return 'Data kesehatan Anda menunjukkan awal menstruasi terakhir pada $date. Perbarui tanggal acuan siklus ke tanggal ini?';
  }

  @override
  String get brainCycleSyncDialogConfirm => 'Perbarui';

  @override
  String get brainCycleSyncDialogCancel => 'Batal';

  @override
  String get brainCycleSyncNoData =>
      'Tidak ditemukan catatan menstruasi dalam data kesehatan Anda.';

  @override
  String get brainCycleSyncDenied =>
      'Izin ditolak. Aktifkan akses di pengaturan Kesehatan untuk menyinkronkan.';

  @override
  String get brainCycleSyncPrivacyNote =>
      'Membaca langsung dari Apple Health / Health Connect. Tidak ada yang meninggalkan perangkat Anda.';

  @override
  String get brainMoodErrorRead =>
      'Tidak dapat membaca saat ini. Data Anda aman di perangkat Anda.';

  @override
  String get brainMoodRetry => 'Coba lagi';

  @override
  String get brainMoodTodayLabel => 'HARI INI';

  @override
  String get brainMoodEditLink => 'edit';

  @override
  String get brainMoodRow => 'Suasana hati Anda';

  @override
  String get brainEnergyRow => 'Energi';

  @override
  String get brainMoodFormTitle => 'BAGAIMANA PERASAAN ANDA HARI INI?';

  @override
  String get brainMoodLabel => 'Suasana Hati';

  @override
  String get brainMoodFactorsLabel => 'Faktor yang berkontribusi';

  @override
  String get brainMoodFactorsHide => 'sembunyikan';

  @override
  String get brainMoodFactorsAdd => 'tambah';

  @override
  String get brainMoodSaving => 'Menyimpan…';

  @override
  String get brainMoodSave => 'Simpan';

  @override
  String get brainMoodHistoryDisconnected =>
      'Tidak dapat terhubung. Data Anda aman di perangkat Anda.';

  @override
  String get brainMoodHistoryEmpty =>
      'Anda belum memiliki entri suasana hati. Buat entri pertama Anda.';

  @override
  String get brainMoodHistoryLast30 => '30 hari terakhir';

  @override
  String get brainMoodHistorySubtitle =>
      'Suasana hati Anda dari hari ke hari. Lebih tinggi = lebih baik.';

  @override
  String get brainMoodHistoryRecentEntries => 'ENTRI TERBARU';

  @override
  String brainMoodHistoryEntryValue(Object mood, Object energy) {
    return '$mood · energi $energy/5';
  }

  @override
  String get brainStreakCurrent => 'Rentetan saat ini';

  @override
  String get brainStreakLongest => 'Terpanjang';

  @override
  String brainStreakRestart(int days) {
    String _temp0 = intl.Intl.pluralLogic(
      days,
      locale: localeName,
      other: '$days',
      one: '$days',
    );
    return 'Mulai lagi — rekor Anda $_temp0 hari 💪';
  }

  @override
  String get brainStreakOneDay => '1 hari';

  @override
  String brainStreakDays(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count',
      one: '$count',
    );
    return '$_temp0 hari';
  }

  @override
  String get brainStreakFreezeActive =>
      'Pembekuan aktif — rentetan Anda terlindungi';

  @override
  String get brainStreakHeatmapEmpty =>
      'Belum ada data. Selesaikan hari pertama Anda.';

  @override
  String get brainStreakLegendCompleted => 'selesai';

  @override
  String get brainStreakLegendSkipped => 'dilewati';

  @override
  String get brainStreakLegendMissed => 'terlewat';

  @override
  String get brainStreakBadgeDay => 'hari';

  @override
  String get brainDomainAddAction => '+ Tambah';

  @override
  String get brainDomainTodayLabel => 'HARI INI';

  @override
  String get brainDomainDailySummaryEmpty =>
      'Belum ada ringkasan untuk hari ini. Ringkasan akan terisi seiring berjalannya hari.';

  @override
  String get educationAreaTitle => 'Bidang · Pendidikan';

  @override
  String get educationPillToday => 'Hari Ini';

  @override
  String get educationPillCourses => 'Mata Pelajaran';

  @override
  String get educationPillBooks => 'Buku';

  @override
  String get educationCoursesEmpty => 'Anda belum menambahkan mata pelajaran.';

  @override
  String get educationBooksEmpty => 'Anda belum menambahkan buku.';

  @override
  String get lifeDailySummaryTitle => 'Ringkasan Harian';

  @override
  String get domainContentEmptyDefault =>
      'Belum ada data. Buat entri pertama Anda.';

  @override
  String get healthRoleCoach => 'PELATIH';

  @override
  String get brainMetricWater => 'Air';

  @override
  String get brainMetricSleep => 'Tidur';

  @override
  String get brainMetricSteps => 'Langkah';

  @override
  String get brainMetricMood => 'Suasana Hati';

  @override
  String get brainMetricWorkout => 'Latihan Fisik';

  @override
  String get brainMetricWeight => 'Berat Badan';

  @override
  String get brainMetricCaffeine => 'Kafein';

  @override
  String get brainMetricScreenTime => 'Waktu layar';

  @override
  String get brainMetricMeditation => 'Meditasi';

  @override
  String get brainMetricReading => 'Membaca';

  @override
  String get brainMetricGratitude => 'Syukur';

  @override
  String get brainMetricEnergy => 'Energi';

  @override
  String get brainMetricCyclePhase => 'Fase siklus';

  @override
  String get brainMetricCalories => 'Kalori';

  @override
  String get brainMetricAnxiety => 'Kecemasan';

  @override
  String get brainMetricHeight => 'Tinggi badan';

  @override
  String get brainMetricSpending => 'Pengeluaran';

  @override
  String get mcpApproveUnnamed =>
      'Beberapa catatan tidak dibagikan: tidak pasti Anda sendiri yang memasukkannya, atau aplikasi tidak punya nama untuknya dalam bahasa Anda.';

  @override
  String get educationPillPomodoro => 'Pomodoro';

  @override
  String get educationPillPlan => 'Rencana';

  @override
  String get educationPillReview => 'Tinjau';

  @override
  String get educationAddTaskTemplateChip => 'Tambah tugas / templat';

  @override
  String get educationHubSheetTitle => 'Pendidikan · Tambah tugas / templat';

  @override
  String get educationHubSheetSubtitle =>
      'Tugas cepat, templat siap pakai, atau alat lanjutan.';

  @override
  String get educationSectionQuickAdd => 'TAMBAH CEPAT';

  @override
  String get educationHubNewTaskTitle => 'Tugas baru';

  @override
  String get educationHubNewTaskSub => 'Tambah mata pelajaran, buku, tugas';

  @override
  String get educationHubNewBookTitle => 'Buku baru';

  @override
  String get educationHubNewBookSub => 'Tambah ke daftar bacaan';

  @override
  String get educationSectionStudyTemplates => 'TEMPLAT BELAJAR';

  @override
  String get educationHubPomodoroVariantsTitle => 'Variasi Pomodoro';

  @override
  String get educationHubPomodoroVariantsSub =>
      'Klasik 25/5, 52/17, 90 menit · 5 variasi';

  @override
  String get educationHubStudyTechniquesTitle => 'Teknik belajar';

  @override
  String get educationHubStudyTechniquesSub =>
      'Pengulangan berjarak, Mengingat aktif, Feynman';

  @override
  String get educationSectionAdvancedTools => 'ALAT LANJUTAN';

  @override
  String get educationHubWeeklyPlanningTitle => 'Perencanaan mingguan';

  @override
  String get educationHubWeeklyPlanningSub =>
      'Target belajar mingguan per mata pelajaran';

  @override
  String get educationHubWeeklyReviewTitle => 'Tinjauan mingguan';

  @override
  String get educationHubWeeklyReviewSub =>
      'Bandingkan waktu belajar yang tercatat dengan rencana mingguan Anda';

  @override
  String get educationHubRoutineTemplatesTitle => 'Templat rutinitas';

  @override
  String get educationHubRoutineTemplatesSub => 'Sesi belajar pagi';

  @override
  String get educationHubHistoryTitle => 'Riwayat';

  @override
  String get educationHubHistorySub => 'Riwayat belajar tercatat';

  @override
  String get educationHeroThisWeek => 'MINGGU INI';

  @override
  String get educationHeroStudyLabel => 'belajar';

  @override
  String get educationPomodoroAppBar => 'Pendidikan · Pomodoro';

  @override
  String educationPomodoroSessionHeadline(Object session, int minutes) {
    String _temp0 = intl.Intl.pluralLogic(
      minutes,
      locale: localeName,
      other: '$minutes',
      one: '$minutes',
    );
    return 'Sesi $session · tersisa $_temp0 menit.';
  }

  @override
  String get educationPomodoroFocusMode => 'mode fokus';

  @override
  String get educationPomodoroShortBreak => 'istirahat singkat';

  @override
  String get educationPomodoroLongBreak => 'istirahat panjang';

  @override
  String get educationPomodoroPause => 'Jeda';

  @override
  String get educationPomodoroResume => 'Lanjutkan';

  @override
  String get educationPomodoroBreak => 'Istirahat';

  @override
  String get educationPomodoroReset => 'Reset';

  @override
  String get educationPomodoroTodaySessions => 'Catatan belajar hari ini';

  @override
  String get educationPomodoroTodayTotalFocus => 'Waktu belajar hari ini';

  @override
  String get educationHistoryAppBar => 'Pendidikan · Riwayat';

  @override
  String get educationHistoryStudyHistory => 'RIWAYAT BELAJAR';

  @override
  String get educationHistorySubtitle =>
      'Konsistensi dan beberapa minggu terakhir.';

  @override
  String get educationHistoryEmpty =>
      'Belum ada waktu belajar tercatat. Sesi Pomodoro yang selesai (dan catatan belajar yang Anda masukkan) akan membentuk riwayat di sini.';

  @override
  String get educationHistoryRecentWeeks => 'MINGGU-MINGGU TERAKHIR';

  @override
  String get educationHistoryThisWeek => 'Minggu Ini';

  @override
  String get educationHistoryLastWeek => 'Minggu Lalu';

  @override
  String get educationHistoryTwoWeeksAgo => '2 Minggu Lalu';

  @override
  String get educationHistoryThreeWeeksAgo => '3 Minggu Lalu';

  @override
  String get educationHistoryConsistencyHeatmap => 'Peta Panas Konsistensi';

  @override
  String get educationHistoryLast90Days => '90 hari terakhir';

  @override
  String get educationRoutineEditorAppBar => 'Pendidikan · Edit Jadwal';

  @override
  String get educationRoutineEditorNoBlocks =>
      'Tidak ada sesi untuk hari tersebut';

  @override
  String get educationRoutineEditorAddBlock => 'Tambah Sesi';

  @override
  String get educationRoutineEditorNewBlock => 'SESI BARU';

  @override
  String get educationRoutineEditorAddStudyBlock => 'Tambah sesi belajar';

  @override
  String get educationRoutineEditorTitleHint => 'Judul (mis. Belajar Pagi)';

  @override
  String educationRoutineEditorStartTime(Object time) {
    return 'Mulai: $time';
  }

  @override
  String educationRoutineEditorEndTime(Object time) {
    return 'Selesai: $time';
  }

  @override
  String get educationRoutineEditorSubjectOptional => 'Subjek (Opsional)';

  @override
  String get educationTaskDetailTitleFallback => 'Tugas';

  @override
  String get educationTaskDetailNotFound => 'Tugas tidak ditemukan.';

  @override
  String get educationTaskDetailNoEstimate => 'Tidak ada estimasi';

  @override
  String get educationTaskDetailCompleted => 'Selesai';

  @override
  String get educationTaskDetailInProgress => 'Sedang berlangsung';

  @override
  String educationTaskDetailMinutesWorkedToday(Object minutes) {
    return 'Belajar $minutes menit hari ini';
  }

  @override
  String get educationTaskDetailProgress => 'KEMAJUAN';

  @override
  String get educationTaskDetailAddSession => 'TAMBAH SESI BELAJAR';

  @override
  String get educationTaskDetailMinutesHint => 'Menit';

  @override
  String get educationTaskDetailAddSessionButton => 'Tambah sesi';

  @override
  String get educationTaskDetailMarkCompleted => 'Tandai selesai';

  @override
  String get educationTaskDetailTaskCompleted => 'Tugas selesai';

  @override
  String get educationTaskDetailTodayActivity => 'AKTIVITAS HARI INI';

  @override
  String get saglikStringsSleepDetail => 'Detail tidur';

  @override
  String get saglikStringsWeek => 'Minggu';

  @override
  String get saglikStringsMonth => 'Bulan';

  @override
  String saglikStringsSleepAvgLabel(int days) {
    String _temp0 = intl.Intl.pluralLogic(
      days,
      locale: localeName,
      other: '$days',
      one: '$days',
    );
    return '$_temp0 malam terakhir · rata-rata';
  }

  @override
  String get saglikStringsSleepBest => 'Terbaik';

  @override
  String get saglikStringsSleepShortest => 'Terpendek';

  @override
  String saglikStringsSleepChartTitle(int days) {
    String _temp0 = intl.Intl.pluralLogic(
      days,
      locale: localeName,
      other: '$days',
      one: '$days',
    );
    return '$_temp0 malam terakhir';
  }

  @override
  String get saglikStringsSleepTarget7 => 'target 7 jam';

  @override
  String get saglikStringsLastNight => 'Semalam';

  @override
  String get saglikStringsSleepTotal => 'Waktu tidur';

  @override
  String get saglikStringsSleepInBed => 'Di tempat tidur';

  @override
  String get saglikStringsSleepScore => 'Skor tidur';

  @override
  String get saglikStringsSleepScoreHow =>
      'Berapa lama Anda tidur dan, jika diketahui, berapa bagian waktu di tempat tidur yang benar-benar tidur. Setiap malam dihitung sendiri.';

  @override
  String get saglikStringsSleepAwake => 'Terjaga';

  @override
  String saglikStringsLastRecordOf(int day, int month) {
    return 'Catatan terakhir · $day/$month';
  }

  @override
  String get saglikStringsSleepEfficiency => 'Efisiensi';

  @override
  String get saglikStringsSleepEmpty =>
      'Belum ada catatan tidur. Anda dapat memberi tahu obrolan.';

  @override
  String saglikStringsSleepInsightBelow(int pct) {
    return 'Rata-rata tidur Anda pada periode ini $pct% di bawah target Anda.';
  }

  @override
  String saglikStringsSleepInsightMeets(int nights) {
    String _temp0 = intl.Intl.pluralLogic(
      nights,
      locale: localeName,
      other: '$nights',
      one: '$nights',
    );
    return 'Rata-rata dari $_temp0 malam yang tercatat sama dengan atau di atas target Anda.';
  }

  @override
  String get saglikStringsHourUnit => 'jam';

  @override
  String get saglikStringsMinUnit => 'mnt';

  @override
  String get saglikStringsNoData => 'Belum ada data.';

  @override
  String get saglikStringsStressFactors => 'Faktor';

  @override
  String get saglikStringsStressNoInputsNote =>
      'Skor hanya memakai data dari perangkat dan catatan Anda; faktor yang tidak ada dihitung dengan nilai bawaan.';

  @override
  String get saglikStringsMedsTaken => 'Sudah diminum';

  @override
  String get saglikStringsMedsPending => 'Menunggu';

  @override
  String get saglikStringsMedsEmpty =>
      'Tidak ada rencana obat atau suplemen untuk hari ini.';

  @override
  String get saglikStringsMealsEmpty =>
      'Tidak ada rencana makan untuk hari ini.';

  @override
  String get saglikStringsWaterToday => 'Air · hari ini';

  @override
  String get saglikStringsWaterEmpty => 'Belum ada catatan air untuk hari ini.';

  @override
  String get saglikStringsWaterLogs => 'Catatan hari ini';

  @override
  String saglikStringsWaterGoal(int ml) {
    return 'Target $ml ml';
  }

  @override
  String get saglikStringsWorkoutRest => 'Hari ini hari istirahat.';

  @override
  String get saglikStringsProgramToday => 'Program hari ini';

  @override
  String get saglikStringsCardioEmpty =>
      'Tidak ada rencana kardio untuk hari ini.';

  @override
  String get saglikStringsStretchEmpty =>
      'Tidak ada rencana peregangan untuk hari ini.';

  @override
  String get saglikStringsDone => 'Selesai';

  @override
  String educationTaskDetailHistoryProgress(Object percent, Object minutes) {
    return '$percent% · belajar $minutes menit';
  }

  @override
  String educationTaskDetailSnackSaved(Object minutes, Object percent) {
    return '$minutes menit · $percent% tersimpan';
  }

  @override
  String get educationTrackerDetailAppBarFallback => 'Pendidikan · Pengukuran';

  @override
  String get educationTrackerDetailNotFound => 'Pengukuran tidak ditemukan.';

  @override
  String get educationTrackerDetailCurrentProgress => 'KEMAJUAN SAAT INI';

  @override
  String get educationTrackerDetailThisWeek => 'Minggu ini';

  @override
  String educationTrackerDetailBehindByMinutes(int minutes) {
    String _temp0 = intl.Intl.pluralLogic(
      minutes,
      locale: localeName,
      other: '$minutes',
      one: '$minutes',
    );
    return 'Kurang $_temp0 menit dari target';
  }

  @override
  String get educationTrackerDetailOnPlan => 'Sesuai rencana';

  @override
  String get educationTrackerDetailGoals => 'TARGET';

  @override
  String get educationTrackerDetailWeeklyGoal => 'Target mingguan';

  @override
  String get educationTrackerDetailMonthlyGoal => 'Target bulanan';

  @override
  String get educationTrackerDetailDeadline => 'Tenggat';

  @override
  String get educationTrackerDetailHealthScore => 'SKOR KESEHATAN PENGUKURAN';

  @override
  String educationTrackerDetailScore(Object score) {
    return 'Skor: $score/100';
  }

  @override
  String get educationTrackerDetailHealthAllGreat => '• Semuanya tampak bagus!';

  @override
  String get educationTrackerDetailHealthLockedScore => 'Skor: 85/100';

  @override
  String get educationTrackerDetailHealthLockedReason =>
      '• Pencatatan konsisten...';

  @override
  String get educationTrackerDetailForecast => 'PROYEKSI JANGKA PANJANG';

  @override
  String get educationTrackerDetailForecastLocked =>
      'Dengan laju saat ini (rata-rata 140 menit/minggu), Anda akan mencapai ~78% target tahunan.';

  @override
  String get educationTrackerDetailAdaptiveSuggestion => 'Saran target adaptif';

  @override
  String educationTrackerDetailCrushingGoal(Object percent) {
    return 'Anda jauh melampaui target mingguan ($percent%)! Naikkan sebesar 10%?';
  }

  @override
  String get educationTrackerDetailApply => 'Terapkan';

  @override
  String get educationTrackerDetailAddToTomorrow =>
      'Tambah ke rencana besok (+30 menit)';

  @override
  String get educationTrackerDetailAddToWeeklyPackage =>
      'Tambah ke paket mingguan';

  @override
  String get educationWeeklyReviewAppBar => 'Pendidikan · Tinjauan Mingguan';

  @override
  String get educationWeeklyReviewExporting => 'Mengekspor laporan...';

  @override
  String get educationWeeklyReviewThisWeek => 'MINGGU INI';

  @override
  String get educationWeeklyReviewSubtitle => 'Kinerja mingguan Anda.';

  @override
  String get educationWeeklyReviewWeeklyPerformance => 'KINERJA MINGGUAN';

  @override
  String educationWeeklyReviewStudyTotal(Object hours) {
    return 'Belajar $hours';
  }

  @override
  String educationWeeklyReviewGoalsCompleted(Object score) {
    return 'Anda menyelesaikan $score% target minggu ini.';
  }

  @override
  String get educationWeeklyReviewBySubject => 'PER SUBJEK';

  @override
  String get educationWeeklyReviewAiCoachTag => 'PELATIH AI · MINGGU DEPAN';

  @override
  String get educationWeeklyReviewAutoAdjustGoals =>
      'Sesuaikan Target Otomatis';

  @override
  String get educationAnalyticsAppBar => 'Pendidikan · Analitik';

  @override
  String get educationAnalyticsSubtitle => 'Peta 30 hari Anda.';

  @override
  String get educationAnalyticsKpiTotalHours => 'Total jam';

  @override
  String get educationAnalyticsKpiActiveDays => 'Hari aktif';

  @override
  String get educationAnalyticsKpiStreak => 'Rentetan';

  @override
  String get educationAnalyticsKpiFocusPercent => 'Fokus %';

  @override
  String get educationAnalyticsDailyHours => '30 HARI TERAKHIR · JAM HARIAN';

  @override
  String get educationAnalyticsLegendLow => 'rendah';

  @override
  String get educationAnalyticsLegendHigh => 'tinggi';

  @override
  String get educationAnalyticsLegendToday => 'hari ini';

  @override
  String get educationAnalyticsFocusByHour => 'INTENSITAS FOKUS PER JAM';

  @override
  String get educationAnalyticsSubjectDistribution => 'DISTRIBUSI SUBJEK';

  @override
  String get educationAnalyticsFootnote =>
      'Fokus % memperhitungkan gangguan saat Pomodoro dan penggunaan ponsel. Intensitas per jam menggunakan 90 hari berjalan.';

  @override
  String get educationWeeklyPlanAppBar => 'Pendidikan · Rencana Mingguan';

  @override
  String get educationWeeklyPlanGoalLabel => 'TARGET MINGGUAN';

  @override
  String get educationWeeklyPlanSetGoal => 'Tetapkan target Anda.';

  @override
  String get educationWeeklyPlanTotalHours => 'Total jam mingguan';

  @override
  String get educationWeeklyPlanAllocate => 'ALOKASIKAN WAKTU';

  @override
  String get educationWeeklyPlanDistribute =>
      'Bagikan jam target Anda ke mata pelajaran aktif.';

  @override
  String get educationWeeklyPlanNoCourses =>
      'Tidak ada mata pelajaran untuk direncanakan.';

  @override
  String get educationWeeklyPlanSave => 'Simpan Rencana Mingguan';

  @override
  String get educationWeeklyPlanSaved => 'Rencana disimpan!';

  @override
  String get financePillToday => 'Hari Ini';

  @override
  String get financePillPortfolio => 'Portofolio';

  @override
  String get financePillBudget => 'Anggaran';

  @override
  String get financePillGoals => 'Target';

  @override
  String get financePillSubscriptions => 'Langganan';

  @override
  String get financePillNews => 'Berita';

  @override
  String get financeTopBarHome => 'Bidang · Keuangan';

  @override
  String get financeTopBarPortfolio => 'Keuangan · Portofolio';

  @override
  String get financeTopBarBudget => 'Keuangan · Anggaran';

  @override
  String get financeTopBarGoals => 'Keuangan · Target';

  @override
  String get financeTopBarNews => 'Keuangan · Berita';

  @override
  String get financeTopBarNewEntry => 'Keuangan · Transaksi baru';

  @override
  String get financeRoleTagFinance => 'KEUANGAN';

  @override
  String get financeRoleTagPlanner => 'PERENCANA';

  @override
  String get financeRoleTagGuide => 'PANDUAN';

  @override
  String get financeRoleTagCommentator => 'ANALIS';

  @override
  String get financeAddTransactionTemplateChip => 'Tambah transaksi / templat';

  @override
  String get financeHubSheetTitle => 'Keuangan · Tambah transaksi / templat';

  @override
  String get financeHubSheetSubtitle =>
      'Transaksi cepat, templat keuangan siap pakai, atau pengelolaan.';

  @override
  String get financeSectionQuickTransaction => 'TRANSAKSI CEPAT';

  @override
  String get financeHubQuickEntryTitle => 'Entri transaksi cepat';

  @override
  String get financeHubQuickEntrySub =>
      'Pemasukan, pengeluaran, transfer · dalam satu formulir';

  @override
  String get financeSectionFinanceTemplates => 'TEMPLAT KEUANGAN';

  @override
  String get financeHubBudgetSystemsTitle => 'Sistem anggaran';

  @override
  String get financeHubBudgetSystemsSub =>
      '50/30/20, Berbasis nol, Amplop · 4 sistem';

  @override
  String get financeHubInvestmentStrategiesTitle => 'Strategi investasi';

  @override
  String get financeHubInvestmentStrategiesSub =>
      'DCA, 3-Fund, 60/40, All Weather, FIRE';

  @override
  String get financeHubDebtPlansTitle => 'Rencana pelunasan utang';

  @override
  String get financeHubDebtPlansSub => 'Bola salju, Longsoran, Konsolidasi';

  @override
  String get financeSectionManagement => 'PENGELOLAAN';

  @override
  String get financeHubPortfolioMgmtTitle => 'Pengelolaan portofolio';

  @override
  String get financeHubPortfolioMgmtSub => 'Alokasi aset';

  @override
  String get financeHubBudgetSub => 'Batas kategori';

  @override
  String get financeHubGoalsSub => 'Dana darurat, rumah, liburan';

  @override
  String get financeHubSubscriptionsSub => 'Lihat aktif + tidak digunakan';

  @override
  String get financeHubNewsSub => 'Pasar + portofolio';

  @override
  String get financeHubRulesTitle => 'Aturan kategori otomatis';

  @override
  String get financeHubRulesSub => 'Penjual → kategori';

  @override
  String get financeHeroNetWorthLabel => 'KEKAYAAN BERSIH';

  @override
  String get financeEntryAddIncomeTitle => 'Tambah Pemasukan';

  @override
  String get financeEntryAddExpenseTitle => 'Tambah Pengeluaran';

  @override
  String get financeEntryAddSavingsTitle => 'Tambah Tabungan';

  @override
  String get financeEntryDefaultTitle => 'Keuangan';

  @override
  String get financeEntryNounIncome => 'Pemasukan';

  @override
  String get financeEntryNounExpense => 'Pengeluaran';

  @override
  String get financeEntryNounSavings => 'Tabungan';

  @override
  String get financeEntryNounRecord => 'Transaksi';

  @override
  String get financeEntryTodaysTotal => 'Total hari ini';

  @override
  String get financeEntryAmountLabel => 'JUMLAH';

  @override
  String get financeEntryCategoryLabel => 'KATEGORI';

  @override
  String get financeEntryTargetInvestmentLabel => 'INVESTASI SASARAN';

  @override
  String get financeEntryNoteHint => 'Catatan (opsional)';

  @override
  String financeEntrySaveButton(Object noun) {
    return 'Simpan $noun';
  }

  @override
  String financeEntryTodaysRecords(Object noun) {
    return 'CATATAN $noun HARI INI';
  }

  @override
  String get financeEntryInvalidAmountSnack => 'Masukkan jumlah yang valid';

  @override
  String get financeQuickSaveButton => 'Simpan transaksi';

  @override
  String get financeQuickSegmentExpense => 'Pengeluaran';

  @override
  String get financeQuickSegmentIncome => 'Pemasukan';

  @override
  String get financeQuickSegmentTransfer => 'Transfer';

  @override
  String get financeQuickFieldDescription => 'Deskripsi';

  @override
  String get financeQuickFieldDate => 'Tanggal';

  @override
  String get financeQuickFieldAccount => 'Akun';

  @override
  String get financeQuickFieldTag => 'Tag';

  @override
  String get financeQuickAddTagPlaceholder => '+ tambah tag';

  @override
  String get financeQuickCategoryLabel => 'KATEGORI';

  @override
  String get financeCategoryGroceries => 'Belanja Harian';

  @override
  String get financeCategoryFood => 'Makanan';

  @override
  String get financeCategoryTransport => 'Transportasi';

  @override
  String get financeCategoryBills => 'Tagihan';

  @override
  String get financeCategoryHealth => 'Kesehatan';

  @override
  String get financeCategoryEntertainment => 'Hiburan';

  @override
  String get financeCategoryEducation => 'Pendidikan';

  @override
  String get financeCategoryOther => 'Lainnya';

  @override
  String get financeQuickAiCategorized =>
      'Saya menandainya sebagai kategori \"Belanja Harian\".';

  @override
  String get financeQuickAiCategorizedDetail =>
      'Lokasi + jumlah + waktu → cocok dengan pola belanja Migros. Jika salah, ubah di bawah.';

  @override
  String get financeBudgetSectionCategories => 'KATEGORI';

  @override
  String get financeBudgetSectionFixedExpenses =>
      'PENGELUARAN TETAP (otomatis)';

  @override
  String get financeRulesBackLabel => 'Keuangan';

  @override
  String get financeRulesNewRuleLink => '+ Aturan baru';

  @override
  String get financeRulesHeroTitle => 'Aturan kategori\notomatis.';

  @override
  String financeRulesActiveCountLabel(Object count) {
    return 'ATURAN KATEGORI OTOMATIS · $count AKTIF';
  }

  @override
  String get financeRulesHeroSubtitle =>
      '\"Saat transaksi masuk, aturan ini diperiksa berurutan; kategori pertama yang cocok akan ditetapkan.\"';

  @override
  String get financeRulesStatActive => 'aturan aktif';

  @override
  String get financeRulesStatTotal => 'total aturan';

  @override
  String get financeRulesStatAccuracy => 'tingkat akurasi';

  @override
  String financeRulesDeletedSnack(Object name) {
    return 'Aturan \"$name\" dihapus';
  }

  @override
  String get financeRulesFooterNote =>
      'Aturan dijalankan berurutan — kecocokan pertama yang digunakan. Transaksi baru dikategorikan secara otomatis; Anda selalu dapat mengubah kategorinya secara manual.';

  @override
  String get financeRulesDismissDelete => 'Hapus';

  @override
  String financeRulesPriorityLabel(Object priority) {
    return 'prioritas $priority';
  }

  @override
  String get financeRulesEmptyState =>
      '\"Belum ada aturan. Tambahkan aturan agar transaksi mendatang dikategorikan secara otomatis.\"';

  @override
  String get financeRulesCreateFirstButton => '+ Buat aturan pertama';

  @override
  String get financeRulesEditorTitle => 'Aturan baru.';

  @override
  String get financeRulesEditorSubtitle =>
      '\"Tulis kondisi, pilih kategori sasaran. Saya akan mengujinya pada transaksi pertama.\"';

  @override
  String get financeRulesEditorIfLabel => 'JIKA';

  @override
  String get financeRulesFieldDescription => 'deskripsi';

  @override
  String get financeRulesFieldAmount => 'jumlah';

  @override
  String get financeRulesFieldAccount => 'akun';

  @override
  String get financeRulesContainsLabel => 'MENGANDUNG';

  @override
  String get financeRulesValueHint => 'starbucks, kedai kopi';

  @override
  String get financeRulesAssignCategoryLabel => 'TETAPKAN KATEGORI';

  @override
  String get financeRulesCategoryHint => 'kafe';

  @override
  String get financeRulesApplyNote =>
      '\"Mulai sekarang, transaksi yang cocok dengan aturan ini akan dikategorikan secara otomatis saat Anda menambahkannya. Transaksi lama tetap menggunakan kategorinya.\"';

  @override
  String get financeRulesCancelButton => 'Batal';

  @override
  String get financeRulesSaveButton => 'Simpan aturan';

  @override
  String get financeGoalsSectionActive => 'TARGET AKTIF';

  @override
  String get financeGoalsSectionCompleted => 'SELESAI';

  @override
  String get financeGoalsHeaderLabel => 'TOTAL KEMAJUAN TARGET';

  @override
  String get financeNewsSectionMarketSummary => 'RINGKASAN PASAR';

  @override
  String get financeNewsHeroTitle => 'Berita utama hari ini.';

  @override
  String get financeNewsEmptyState => 'Tidak ada berita.';

  @override
  String get financeNewsSentimentPositive => 'Bullish';

  @override
  String get financeNewsSentimentNegative => 'Bearish';

  @override
  String get financeNewsSentimentNeutral => 'Netral';

  @override
  String get financePortfolioSectionAllocation => 'ALOKASI';

  @override
  String get financePortfolioSectionHoldings => 'ASET YANG DIMILIKI';

  @override
  String get financePortfolioSectionMonthlySummary => 'RINGKASAN BULANAN';

  @override
  String get financePortfolioNetWorthLabel => 'KEKAYAAN BERSIH';

  @override
  String get financePortfolioLast30Days => '30 hari terakhir';

  @override
  String get financeSubsBackLabel => 'Keuangan';

  @override
  String get financeSubsAddButton => '+ Tambah langganan';

  @override
  String get financeSubsCancelBothLink => 'Batalkan keduanya →';

  @override
  String get financeSubsFooterNote =>
      'Data penggunaan dihitung dari laporan bank tersimpan Anda + seberapa sering Anda membuka aplikasi.';

  @override
  String get financeSubsUnusedBadge => 'Tidak digunakan';

  @override
  String get healthTopBarLabel => 'Bidang · Kesehatan';

  @override
  String get healthPillToday => 'Hari Ini';

  @override
  String get healthPillTraining => 'Latihan';

  @override
  String get healthPillNutrition => 'Nutrisi';

  @override
  String get healthPillSleep => 'Tidur';

  @override
  String get healthPillStress => 'Stres';

  @override
  String get healthPillMedication => 'Obat';

  @override
  String get healthPillMeasurement => 'Pengukuran';

  @override
  String get healthPillBloodwork => 'Tes Darah';

  @override
  String get healthAddRoutineLog => 'Tambah rutinitas / catatan';

  @override
  String get healthStressNowLevel => 'TINGKAT STRES SAAT INI';

  @override
  String get healthStressCalm => 'Tenang';

  @override
  String get healthStressVeryHigh => 'Sangat tinggi';

  @override
  String get healthStressSaveNow => 'Catat sekarang';

  @override
  String get healthLast24Hours => '24 JAM TERAKHIR';

  @override
  String get healthStressLevelLabel => 'Tingkat stres';

  @override
  String healthStressSavedSnack(Object level) {
    return 'Stres $level/10 disimpan';
  }

  @override
  String get healthNewMeasurement => 'PENGUKURAN BARU';

  @override
  String get healthMeasurementType => 'Jenis pengukuran';

  @override
  String get healthMeasureWeight => 'Berat badan (kg)';

  @override
  String get healthMeasureBodyFat => 'Lemak tubuh (%)';

  @override
  String get healthMeasureWaist => 'Pinggang (cm)';

  @override
  String get healthMeasureHip => 'Pinggul (cm)';

  @override
  String get healthMeasureChest => 'Dada (cm)';

  @override
  String get healthMeasureArm => 'Lengan (cm)';

  @override
  String get healthValueLabel => 'Nilai';

  @override
  String get healthValueHintExample => 'mis. 75,5';

  @override
  String get healthSaveButton => 'Simpan';

  @override
  String get healthRecentMeasurements => 'PENGUKURAN TERBARU';

  @override
  String healthMeasurementSavedSnack(Object type, Object value) {
    return '$type: $value disimpan';
  }

  @override
  String get healthHubSheetTitle => 'Kesehatan · Tambah rutinitas / catatan';

  @override
  String get healthHubSheetSubtitle =>
      'Pilih pencatatan cepat, templat siap pakai, atau pusat pengelolaan.';

  @override
  String get healthQuickLog => 'CATAT CEPAT';

  @override
  String get healthAddActivity => 'Tambah aktivitas';

  @override
  String get healthAddActivitySub =>
      'Latihan, makanan, pengukuran — dalam satu formulir';

  @override
  String get healthReadyTemplates => 'TEMPLAT SIAP PAKAI';

  @override
  String get healthWorkoutPrograms => 'Program latihan';

  @override
  String get healthWorkoutProgramsSub =>
      'StrongLifts, PPL, Couch to 5K · 8 program';

  @override
  String get healthNutritionPlans => 'Rencana nutrisi';

  @override
  String get healthNutritionPlansSub =>
      'Mediterania, Keto, IF, Cut/Bulk · 9 rencana';

  @override
  String get healthHubMedsTitle => 'Obat';

  @override
  String get healthHubMedsSub => 'Catat apa yang Anda konsumsi dan kapan';

  @override
  String get healthHubStretchTitle => 'Program peregangan';

  @override
  String get healthHubStretchSub => 'Rutinitas mobilitas, langkah demi langkah';

  @override
  String get healthSupplementStacks => 'Kombinasi suplemen';

  @override
  String get healthSupplementStacksSub =>
      'Pagi, malam, sebelum latihan · 8 kombinasi';

  @override
  String get healthManagement => 'PENGELOLAAN';

  @override
  String get healthTrainingManagementMenu => 'Pengelolaan latihan';

  @override
  String get healthTrainingManagementMenuSub => 'Rencana, set, kemajuan';

  @override
  String get healthNutritionManagementMenu => 'Pengelolaan nutrisi';

  @override
  String get healthNutritionManagementMenuSub =>
      'Target makro, templat makanan';

  @override
  String get healthMedsSupplementMenu => 'Obat & suplemen';

  @override
  String get healthMedsSupplementMenuSub => 'Regimen aktif';

  @override
  String get healthRoutinesMenu => 'Rutinitas';

  @override
  String get healthRoutinesMenuSub => 'Protokol pagi/malam';

  @override
  String get healthTimelineMenu => 'Linimasa kesehatan';

  @override
  String get healthTimelineMenuSub => 'Peristiwa, tonggak';

  @override
  String get healthRecoveryMenu => 'Analisis pemulihan';

  @override
  String get healthRecoveryMenuSub => 'HRV, tidur, beban stres';

  @override
  String get healthStressAnalyticsMenu => 'Analitik stres';

  @override
  String get healthStressAnalyticsMenuSub => 'NASA-TLX, frekuensi';

  @override
  String get healthIntegrationsMenu => 'Integrasi kesehatan';

  @override
  String get healthIntegrationsMenuSub => 'Apple Health / Watch / Fit';

  @override
  String get healthAnalyticsMenuSub => 'Korelasi, wawasan kinerja & kekurangan';

  @override
  String get healthBiologyMenu => 'Biologi & tanda vital';

  @override
  String get healthBiologyMenuSub => 'Tren tanda vital, panel darah & nutrisi';

  @override
  String get healthBodyMenu => 'Ukuran tubuh';

  @override
  String get healthBodyMenuSub => 'Pinggang, pinggul, dada & lengan';

  @override
  String get healthBloodworkMenu => 'Tes Darah';

  @override
  String get healthBloodworkMenuSub => 'Penanda, rentang rujukan & tren';

  @override
  String get healthWellnessScoreMenu => 'Skor kebugaran menyeluruh';

  @override
  String get healthWellnessScoreMenuSub =>
      'Kesiapan harian & rincian per bidang';

  @override
  String get healthReadinessLabel => 'KESIAPAN';

  @override
  String get healthStringsHealthTitle => 'Kesehatan';

  @override
  String get healthStringsHealthReadiness => 'Kesiapan · hari ini';

  @override
  String get healthStringsHealthOutOf100 => '/ 100';

  @override
  String healthStringsHealthConfidence(int pct) {
    return 'Keyakinan $pct%';
  }

  @override
  String get healthStringsHealthNoScore =>
      'Belum ada skor. Skor dihitung seiring data bertambah.';

  @override
  String get healthStringsAreaTraining => 'Latihan';

  @override
  String get healthStringsAreaTrainingSub => 'Sesi dan komposisi tubuh';

  @override
  String get healthStringsAreaNutrition => 'Nutrisi';

  @override
  String get healthStringsAreaNutritionSub => 'Makanan dan makro';

  @override
  String get healthStringsAreaHydration => 'Hidrasi';

  @override
  String get healthStringsAreaHydrationSub => 'Air hari ini dan target';

  @override
  String get healthStringsAreaSleep => 'Tidur';

  @override
  String get healthStringsAreaSleepSub => 'Durasi dan keteraturan';

  @override
  String get healthStringsAreaMeds => 'Obat';

  @override
  String get healthStringsAreaMedsSub => 'Jadwal hari ini';

  @override
  String get healthStringsAreaBiology => 'Biologi dan tanda vital';

  @override
  String get healthStringsAreaBiologySub =>
      'Detak jantung, tekanan darah, oksigen';

  @override
  String get healthStringsAreaBloodwork => 'Tes darah';

  @override
  String get healthStringsAreaBloodworkSub => 'Penanda dan panel';

  @override
  String get healthStringsAreaBody => 'Ukuran tubuh';

  @override
  String get healthStringsAreaBodySub => 'Berat, lemak, lingkar tubuh';

  @override
  String get healthStringsAreaStress => 'Stres dan pikiran';

  @override
  String get healthStringsAreaStressSub => 'Tingkat stres dan napas';

  @override
  String get healthStringsAreaChronic => 'Perawatan kronis';

  @override
  String get healthStringsAreaChronicSub =>
      'Obat, pengukuran, dan tes lab di satu tempat';

  @override
  String get healthStringsAreaTimeline => 'Linimasa';

  @override
  String get healthStringsAreaTimelineSub => 'Alur peristiwa kesehatan';

  @override
  String get healthStringsAreaHealthAnalytics => 'Analitik kesehatan';

  @override
  String get healthStringsAreaHealthAnalyticsSub =>
      'Tren dan analisis terperinci';

  @override
  String healthStringsSessionsValue(int n) {
    String _temp0 = intl.Intl.pluralLogic(
      n,
      locale: localeName,
      other: '$n',
      one: '$n',
    );
    return '$_temp0 sesi';
  }

  @override
  String healthStringsActiveMedsValue(int n) {
    return '$n aktif';
  }

  @override
  String get healthStringsLoading => 'Memuat';

  @override
  String get healthStringsLoadError => 'Data tidak dapat dimuat.';

  @override
  String get healthStringsSeeAll => 'Semua pengukuran';

  @override
  String get healthStringsBloodworkLink => 'Tes darah';

  @override
  String get healthMetricMovement => 'Gerak';

  @override
  String get healthBiologyVitalsHeader => 'BIOLOGI & TANDA VITAL';

  @override
  String get healthVitalTrendsTitle => 'Tren dan panel tanda vital.';

  @override
  String get healthVitalTrendsHeader => 'TREN TANDA VITAL';

  @override
  String get healthBloodPanelHeader => 'PANEL DARAH';

  @override
  String get healthLastBloodPanel => 'Panel darah terbaru';

  @override
  String get healthNutrientPanelHeader => 'PANEL NUTRISI';

  @override
  String get healthRecordsHeader => 'CATATAN KESEHATAN';

  @override
  String get healthAllergies => 'Alergi';

  @override
  String get healthNotRecorded => 'Belum dicatat';

  @override
  String get healthVitalHeartRate => 'Detak jantung';

  @override
  String get healthVitalBloodOxygen => 'Oksigen darah';

  @override
  String get healthVitalBodyTemp => 'Suhu tubuh';

  @override
  String get healthVitalBloodGlucose => 'Glukosa darah';

  @override
  String get healthBodyTopBarLabel => 'Kesehatan · Tubuh';

  @override
  String get healthBodyTrackingTitle => 'Pelacakan tubuh.';

  @override
  String get healthWeightTrend90d => 'TREN BERAT BADAN · 90 HARI';

  @override
  String get healthLast5Measurements => '5 PENGUKURAN TERAKHIR';

  @override
  String get healthNewMeasurementButton => '+ Pengukuran baru';

  @override
  String get healthFromSmartScale => 'Ambil dari timbangan pintar';

  @override
  String get healthNutritionTopBarLabel => 'Kesehatan · Nutrisi';

  @override
  String get healthDailyNutritionHeader => 'NUTRISI HARIAN';

  @override
  String get healthTodaysBalanceTitle => 'Keseimbangan hari ini.';

  @override
  String get healthMealTimelineHeader => 'LINIMASA MAKANAN';

  @override
  String get healthLowProteinWarning =>
      'Asupan protein rendah — Anda dapat mempertimbangkan minuman protein.';

  @override
  String get healthMacroCalories => 'Kalori';

  @override
  String get healthMacroProtein => 'Protein';

  @override
  String get healthMacroCarbs => 'Karbohidrat';

  @override
  String get healthMacroFat => 'Lemak';

  @override
  String get healthTrainingTopBarLabel => 'Kesehatan · Latihan';

  @override
  String get healthFitnessBodyHeader => 'KEBUGARAN & TUBUH';

  @override
  String get healthTrainingFormTitle => 'Latihan dan kebugaran.';

  @override
  String get healthWeeklyProgressHeader => 'KEMAJUAN MINGGUAN';

  @override
  String get healthSparklineSoon => 'Grafik mini (segera)';

  @override
  String get healthTrainingProgramHeader => 'PROGRAM LATIHAN';

  @override
  String get healthNoPlan => 'Tidak ada rencana';

  @override
  String healthActiveMinutes(int minutes) {
    String _temp0 = intl.Intl.pluralLogic(
      minutes,
      locale: localeName,
      other: '$minutes',
      one: '$minutes',
    );
    return '$_temp0 menit aktif';
  }

  @override
  String get healthBodyCompositionHeader => 'KOMPOSISI TUBUH';

  @override
  String get healthNoDataYet => 'Belum ada data.';

  @override
  String get healthStatWeight => 'Berat Badan';

  @override
  String get healthStatFat => 'Lemak';

  @override
  String get healthStatMuscle => 'Otot';

  @override
  String get healthWellnessTopBarLabel =>
      'Kesehatan · Skor Kebugaran Menyeluruh';

  @override
  String get healthWellnessScoreTitle => 'Skor Kebugaran Menyeluruh';

  @override
  String get healthDailyReadinessSubtitle => 'Kesiapan harian';

  @override
  String get healthTotalWellness => 'Kebugaran Menyeluruh Total';

  @override
  String healthLowConfidenceWarning(Object percent) {
    return 'Keyakinan rendah ($percent%). Beberapa data tidak tersedia (Tidur, HRV, atau Aktivitas).';
  }

  @override
  String get healthDomainDistribution => 'RINCIAN PER BIDANG';

  @override
  String healthScoreWindow(Object start, Object end) {
    return '7 hari terakhir · $start – $end';
  }

  @override
  String healthScoreConfidencePct(Object percent) {
    return 'KEYAKINAN $percent%';
  }

  @override
  String get healthScoreLoadError => 'Skor tidak dapat dihitung saat ini.';

  @override
  String get healthDimFitness => 'Kebugaran';

  @override
  String get healthDimStrength => 'Kekuatan';

  @override
  String get healthDimSleep => 'Tidur';

  @override
  String get healthDimNutrition => 'Nutrisi';

  @override
  String get healthDimStress => 'Stres';

  @override
  String get healthDimCardio => 'Kardiometabolik';

  @override
  String get healthHowTitle => 'CARA SKOR INI DIHITUNG';

  @override
  String get healthHowShrinkage =>
      'Setiap bidang mendapat tingkat keyakinan berdasarkan banyaknya data yang Anda catat. Bidang berkeyakinan rendah ditarik mendekati nilai netral 70 dan diberi bobot lebih kecil — data yang sedikit tidak dapat menghasilkan skor kuat semu.';

  @override
  String healthHowWeightConf(Object weight, Object confidence) {
    return 'Bobot $weight% · keyakinan $confidence%';
  }

  @override
  String healthHowExcludedNoData(Object dim) {
    return '$dim: tidak disertakan — data belum cukup';
  }

  @override
  String healthHowStrain(Object delta) {
    return 'Penyesuaian beban sistem: $delta';
  }

  @override
  String healthHowAutonomic(Object delta) {
    return 'Penyesuaian keseimbangan pemulihan: $delta';
  }

  @override
  String healthHowDataQuality(Object active, int total, Object percent) {
    String _temp0 = intl.Intl.pluralLogic(
      total,
      locale: localeName,
      other: '$total',
      one: '$total',
    );
    return '$active dari $_temp0 bidang memiliki cukup data · keyakinan rata-rata $percent%';
  }

  @override
  String get healthFactors => 'Faktor';

  @override
  String get healthSuggestion => 'Saran';

  @override
  String get healthMedicalDisclaimer => 'Untuk informasi; bukan saran medis.';

  @override
  String get healthMedTopBarLabel => 'Kesehatan · Obat';

  @override
  String get healthMedSupplementHeader => 'OBAT & SUPLEMEN';

  @override
  String get healthTodaysScheduleTitle => 'Jadwal hari ini.';

  @override
  String get healthTodaysScheduleHeader => 'JADWAL HARI INI';

  @override
  String get healthNoMedsToday => 'Tidak ada obat terjadwal hari ini.';

  @override
  String get healthInteractionWarning => 'Peringatan interaksi';

  @override
  String get healthInteractionWarningBody =>
      'Magnesium dan antibiotik dapat berinteraksi jika diminum dalam selang waktu 2 jam.';

  @override
  String get healthSupplementStackHeader => 'KOMBINASI SUPLEMEN';

  @override
  String get healthVitalsTopBarLabel => 'Kesehatan · Tanda Vital';

  @override
  String get healthVitalSignalsTitle => 'Sinyal vital.';

  @override
  String get healthBloodworkTopBarLabel => 'Kesehatan · Biologi · Tes Darah';

  @override
  String get healthAllMarkersTitle => 'Semua penanda.';

  @override
  String get healthAddPanelButton => '+ Tambah panel';

  @override
  String get healthDownloadPdf => 'Unduh sebagai PDF';

  @override
  String get healthShareWithDoctor => 'Bagikan dengan dokter';

  @override
  String get healthBloodworkFooterHelp =>
      'Seret dan lepas PDF panel atau ambil foto — AI mengekstrak penanda secara otomatis. Rentang rujukan dinormalisasi per laboratorium.';

  @override
  String get healthMarkerLabel => 'Penanda';

  @override
  String get healthNoteOptionalHint => 'Catatan (opsional)';

  @override
  String healthMarkerSavedSnack(Object marker) {
    return '$marker disimpan';
  }

  @override
  String get healthMarkerSearchHint => 'Cari penanda…';

  @override
  String get healthMarkerNotFound => 'Penanda tidak ditemukan';

  @override
  String get healthEnterNewValue => 'Masukkan nilai baru';

  @override
  String get healthReferenceRange => 'Rentang rujukan';

  @override
  String get bloodTrendTitle => 'Tren';

  @override
  String get bloodTrendSingle =>
      'Anda memerlukan setidaknya dua tes untuk melihat tren — kurva Anda akan muncul di sini setelah tes berikutnya.';

  @override
  String get bloodTrendLatest => 'Terbaru';

  @override
  String get bloodTrendPrevious => 'Sebelumnya';

  @override
  String get bloodTrendRising => 'Meningkat';

  @override
  String get bloodTrendFalling => 'Menurun';

  @override
  String get bloodTrendStable => 'Stabil';

  @override
  String get bloodConsultPersistent =>
      'Nilai ini berada di luar rentang rujukan pada dua tes terakhir Anda. Pertimbangkan untuk berbicara dengan tenaga kesehatan.';

  @override
  String get bloodConsultSevere =>
      'Nilai ini jauh di luar rentang rujukan. Pertimbangkan untuk berbicara dengan tenaga kesehatan.';

  @override
  String get bloodConsultDisclaimer =>
      'LifeOS tidak mendiagnosis; ini hanya ringkasan data Anda sendiri. Bicarakan keputusan dengan dokter Anda.';

  @override
  String get healthTrainingManagementTitle => 'Pengelolaan Latihan';

  @override
  String get healthAddProgram => 'Tambah program';

  @override
  String get healthMedsManagementTitle => 'Obat & Suplemen';

  @override
  String get healthNutritionLabTitle => 'Lab Nutrisi';

  @override
  String get healthRoutinesManagementTitle => 'Rutinitas Harian & Mingguan';

  @override
  String get healthPss10ScreenTitle => 'Kuesioner PSS-10';

  @override
  String get healthTimelineScreenTitle => 'Linimasa Kesehatan';

  @override
  String get healthConnectScreenTitle => 'Integrasi Kesehatan';

  @override
  String get healthAnalyticsScreenTitle => 'Analitik Kesehatan';

  @override
  String homeTopBarAreas(Object date) {
    return '5 bidang · $date';
  }

  @override
  String get homeDomainHealth => 'Kesehatan';

  @override
  String get homeDomainFinance => 'Keuangan';

  @override
  String get homeDomainEducation => 'Pendidikan';

  @override
  String get homeDomainLife => 'Kehidupan';

  @override
  String get homeDomainVehicle => 'Kendaraan';

  @override
  String homeVehicleWithName(Object name) {
    return 'Kendaraan · $name';
  }

  @override
  String get homeVehicleNoneAdded => 'belum ada kendaraan';

  @override
  String homeVehicleService(Object date) {
    return 'servis $date';
  }

  @override
  String homeMetricSleep(Object hours) {
    return 'tidur ${hours}j';
  }

  @override
  String homeMetricStreak(int days) {
    String _temp0 = intl.Intl.pluralLogic(
      days,
      locale: localeName,
      other: '$days',
      one: '$days',
    );
    return 'Rentetan $_temp0 hari';
  }

  @override
  String get healthStringsTrainingSessions => 'Sesi terbaru';

  @override
  String get healthStringsTrainingEmpty => 'Belum ada latihan.';

  @override
  String get healthStringsBodyComposition => 'Komposisi tubuh';

  @override
  String get healthStringsBodyEmpty => 'Belum ada data tubuh.';

  @override
  String get healthStringsNutritionToday => 'Keseimbangan hari ini';

  @override
  String get healthStringsNutritionEmpty => 'Belum ada catatan makan hari ini.';

  @override
  String get healthStringsMeals => 'Makanan';

  @override
  String get healthStringsCalories => 'Kalori';

  @override
  String get healthStringsProtein => 'Protein';

  @override
  String get healthStringsCarbs => 'Karbohidrat';

  @override
  String get healthStringsFat => 'Lemak';

  @override
  String healthStringsCaloriesOfTarget(int target) {
    return 'Target $target kcal';
  }

  @override
  String get healthStringsVitals => 'Tanda vital';

  @override
  String get healthStringsVitalsEmpty => 'Belum ada catatan tanda vital.';

  @override
  String get healthStringsMedsToday => 'Jadwal hari ini';

  @override
  String get healthStringsMedsEmpty => 'Tidak ada obat hari ini.';

  @override
  String get healthStringsTaken => 'Sudah diminum';

  @override
  String get healthStringsPending => 'Menunggu';

  @override
  String get healthStringsSupplementStack => 'Daftar suplemen';

  @override
  String get healthStringsChronicTitle => 'Perawatan kronis';

  @override
  String get healthStringsChronicIntro =>
      'Pelacakan obat, pengukuran, dan tes lab rutin Anda dalam satu layar.';

  @override
  String get healthStringsBodyTitle => 'Ukuran tubuh';

  @override
  String get healthStringsBodyRecords => 'Catatan';

  @override
  String get healthStringsBodyNone => 'Belum ada pengukuran.';

  @override
  String get healthStringsScoreTitle => 'Skor kesehatan';

  @override
  String get healthStringsComponents => 'Komponen';

  @override
  String get healthStringsHowTitle => 'Cara skor dihitung';

  @override
  String get healthStringsLowConfidence =>
      'Keyakinan rendah; skor didasarkan pada data yang belum lengkap.';

  @override
  String get healthStringsPssBody =>
      'Anda menjawab PSS-10 di obrolan: saya menanyakan 10 pertanyaan satu per satu dan menampilkan totalnya untuk Anda setujui di akhir. Untuk memulai, tulis “ayo isi PSS-10” di obrolan. Ini bukan diagnosis atau penafsiran medis.';

  @override
  String get healthStringsPssSafety =>
      'Jika Anda merasa kewalahan atau tidak aman, tulis di obrolan dan kami akan menampilkan pilihan dukungan. Dalam keadaan darurat, hubungi nomor darurat setempat.';

  @override
  String homeMetricMinutesToday(Object minutes) {
    return '$minutes menit hari ini';
  }

  @override
  String homeMetricTasks(Object completed, int total) {
    String _temp0 = intl.Intl.pluralLogic(
      total,
      locale: localeName,
      other: '$total',
      one: '$total',
    );
    return '$completed/$_temp0 tugas';
  }

  @override
  String homeMetricAlignment(Object score) {
    return 'Keselarasan $score/10';
  }

  @override
  String homeMetricHabits(num count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count kebiasaan',
      one: '1 kebiasaan',
    );
    return '$_temp0';
  }

  @override
  String get lifeTopBarHome => 'Bidang · Kehidupan';

  @override
  String get lifeTopBarHabits => 'Kehidupan · Kebiasaan';

  @override
  String get lifeTopBarQuarterlyPlan => 'Kehidupan · Rencana Triwulanan';

  @override
  String get lifeTopBarGoals => 'Kehidupan · Target';

  @override
  String get lifeTopBarCharacter => 'Kehidupan · Karakter';

  @override
  String get lifeTopBarMeditation => 'Kehidupan · Meditasi';

  @override
  String get lifeTopBarBreathing => 'Kehidupan · Pernapasan';

  @override
  String get lifeTopBarVision => 'Kehidupan · Visi';

  @override
  String get lifeTopBarLifestyle => 'Kehidupan · Gaya Hidup';

  @override
  String get lifeTopBarFreedom => 'Kehidupan · Simulator kebebasan';

  @override
  String get lifeTopBarGratitude => 'Kehidupan · Syukur';

  @override
  String get lifeCenterScreenTitle => 'Pusat Kehidupan';

  @override
  String get lifePillToday => 'Hari Ini';

  @override
  String get lifePillGoals => 'Target';

  @override
  String get lifePillAlignment => 'Keselarasan';

  @override
  String get lifePillCharacter => 'Karakter';

  @override
  String get lifePillVision => 'Visi';

  @override
  String get lifeRoleTagPsychologist => 'PSIKOLOG';

  @override
  String get lifeAddLife => 'Tambah kehidupan';

  @override
  String get lifeHeroAlignmentThisMonth => 'KESELARASAN BULAN INI';

  @override
  String get lifeTodayAlignmentQuestion =>
      'SEBERAPA SELARAS ANDA DENGAN NILAI-NILAI ANDA HARI INI?';

  @override
  String get lifeTodayHabits => 'KEBIASAAN HARI INI';

  @override
  String get lifeTodayJournal => 'JURNAL HARI INI';

  @override
  String get lifeHabitsLoading => 'Memuat kebiasaan…';

  @override
  String get lifeNoHabitsYet => 'Belum ada kebiasaan.';

  @override
  String get lifeAddHabit => 'Tambah kebiasaan';

  @override
  String get lifeGoalsLoading => 'Memuat target…';

  @override
  String get lifeNoActiveQuarterlyPlan => 'Tidak ada rencana triwulanan aktif.';

  @override
  String get lifeCreateQuarterlyPlanCta => 'Buat rencana triwulanan';

  @override
  String get lifeGoalTotal => 'TOTAL';

  @override
  String lifeGoalsSummary(int goalCount, String average, int week) {
    String _temp0 = intl.Intl.pluralLogic(
      goalCount,
      locale: localeName,
      other: '$goalCount target · rata-rata $average · minggu $week/12',
      one: '1 target · rata-rata $average · minggu $week/12',
    );
    return '$_temp0';
  }

  @override
  String get lifeThisQuarter => 'Triwulan ini';

  @override
  String get lifeMonthlyAlignmentTrend => 'TREN KESELARASAN BULANAN';

  @override
  String get lifeTrendThisWeek => 'Minggu ini';

  @override
  String get lifeTrendAverage => 'Rata-rata';

  @override
  String get lifeTrendLastWeek => 'Minggu lalu';

  @override
  String get lifeTrendTwoWeeksAgo => '2 minggu lalu';

  @override
  String get lifeTrendThreeWeeksAgo => '3 minggu lalu';

  @override
  String get lifeTrendMonthly => 'Bulanan';

  @override
  String get lifeTrendRising => 'meningkat';

  @override
  String get lifeTrendFalling => 'menurun';

  @override
  String get lifeTrendNotEnoughData => 'Data belum cukup';

  @override
  String get lifeCharacterEmptyMessage =>
      'Sifat karakter Anda akan muncul di sini setelah data jurnal dan kebiasaan Anda cukup.';

  @override
  String get lifeOpenCharacterFarm => 'Buka kebun karakter';

  @override
  String get lifeVisionEmptyMessage =>
      'Anda belum menulis visi 10 tahun. Gambarkan masa depan yang Anda inginkan untuk setiap bidang kehidupan di sini.';

  @override
  String get lifeOpenVisionNotebook => 'Buka buku visi';

  @override
  String get lifeJournalHint => 'Apa yang Anda pikirkan hari ini?';

  @override
  String get lifeSaveArrow => 'Simpan →';

  @override
  String get lifeJournalDefaultTitle => 'Jurnal';

  @override
  String get lifeJournalSaved => 'Jurnal disimpan';

  @override
  String get lifeHubTitle => 'Kehidupan · Tambah';

  @override
  String get lifeHubSubtitle =>
      'Target, templat, alat — semuanya dalam satu menu.';

  @override
  String get lifeHubSectionGoalMgmt => 'TARGET & PENGELOLAAN';

  @override
  String get lifeHubNewGoal => 'Target baru';

  @override
  String get lifeHubNewGoalSub => 'Buat target SMART';

  @override
  String get lifeHubQuarterlyPlan => 'Rencana triwulanan';

  @override
  String get lifeHubQuarterlyPlanSub => '12 minggu · visi → tugas';

  @override
  String get lifeHubHabits => 'Kebiasaan';

  @override
  String get lifeHubHabitsSub => 'Pelacakan + kemajuan';

  @override
  String get lifeHubLifeCenter => 'Pusat kehidupan';

  @override
  String get lifeHubLifeCenterSub =>
      'Catat hal yang bermakna hari ini — ini membantu menghitung skor keselarasan Anda';

  @override
  String get todayQuickChipLifeCenter => '+ pusat kehidupan';

  @override
  String get lifeHubLifestyle => 'Gaya hidup';

  @override
  String get lifeHubLifestyleSub =>
      'Film, serial, buku, dan game yang diambil dari jurnal Anda';

  @override
  String get lifeHubTemplates => 'Penjelajah templat';

  @override
  String get lifeHubTemplatesSub => 'Program siap pakai untuk setiap bidang';

  @override
  String get lifeHubSectionTemplates => 'TEMPLAT KEHIDUPAN';

  @override
  String get lifeHubHabitFrameworks => 'Kerangka kebiasaan';

  @override
  String get lifeHubMeditationPrograms => 'Program meditasi';

  @override
  String get lifeHubBreathingExercises => 'Latihan pernapasan';

  @override
  String get lifeHubGratitudeJournalTemplate => 'Syukur & jurnal';

  @override
  String get lifeHubGoalFrameworks => 'Kerangka target';

  @override
  String get lifeHubSectionTools => 'ALAT KEHIDUPAN';

  @override
  String get lifeHubProjects => 'Proyek';

  @override
  String get lifeHubProjectsSub => 'Proyek triwulan aktif';

  @override
  String get lifeHubCharacterFarm => 'Kebun karakter';

  @override
  String get lifeHubCharacterFarmSub => '6 sifat · kebiasaan jangka panjang';

  @override
  String get lifeHubVisionNotebook => 'Buku visi';

  @override
  String get lifeHubVisionNotebookSub => 'Impian 1/3/5/10 tahun';

  @override
  String get lifeHubFreedomSimulator => 'Simulator kebebasan';

  @override
  String get lifeHubFreedomSimulatorSub =>
      'Pendapatan pasif vs ketahanan biaya hidup';

  @override
  String get lifeHubLifeJournal => 'Jurnal kehidupan';

  @override
  String get lifeHubLifeJournalSub => 'Perasaan saat ini + refleksi harian';

  @override
  String get lifeHubBreathingSub => 'Layar latihan';

  @override
  String get lifeHubGratitudeJournal => 'Jurnal syukur';

  @override
  String get lifeHubGratitudeJournalSub => '3 hal · ritual malam';

  @override
  String get lifeHubMeditationProgramsSub => '6 program · 7–30 hari';

  @override
  String get lifeHabitsTitle => 'Kebiasaan';

  @override
  String get lifeHabitsEmptyTitle => 'Belum ada kebiasaan ditambahkan';

  @override
  String get lifeHabitsEmptyHint => 'Ketuk tombol + di bawah untuk memulai';

  @override
  String get lifeHabitsAllDone => 'Hebat! Semua kebiasaan selesai!';

  @override
  String get lifeHabitsKeepGoing => 'Teruskan, sebentar lagi selesai!';

  @override
  String get lifeHabitChained => 'Berantai';

  @override
  String get lifeNewHabit => 'Kebiasaan Baru';

  @override
  String get lifeHabitNameHint => 'Nama kebiasaan...';

  @override
  String get lifeChooseIcon => 'Pilih ikon';

  @override
  String get lifeFrequency => 'Frekuensi';

  @override
  String get lifeFreqDaily => 'Setiap hari';

  @override
  String get lifeFreqWeekdays => 'Hari kerja';

  @override
  String get lifeFreqWeekends => 'Akhir pekan';

  @override
  String get lifeFreqCustom => 'Khusus';

  @override
  String get lifeFreqFlexible => 'Fleksibel';

  @override
  String get lifeWeeklyTargetLabel => 'Hari per minggu';

  @override
  String get lifeWeeklyTargetHint =>
      'Melewatkan satu hari tidak memutus apa pun — hanya jumlah mingguan yang dihitung.';

  @override
  String lifeWeeklyProgress(Object done, Object target) {
    return '$done/$target minggu ini';
  }

  @override
  String get lifeAddHabitButton => 'Tambah Kebiasaan';

  @override
  String get lifeQpEmptyTitle => 'Tidak ada rencana triwulanan aktif';

  @override
  String get lifeQpEmptyBody =>
      'Buat rencana 12 minggu dan\narahkan energi Anda pada hal yang penting.';

  @override
  String get lifeQpCreateButton => 'Buat Rencana Triwulanan';

  @override
  String get lifeQpNotStarted => 'Rencana belum dimulai';

  @override
  String get lifeQpCompleted => 'Rencana selesai';

  @override
  String get lifeQpVision => 'Visi';

  @override
  String get lifeQpVisionPlaceholder =>
      'Ketuk untuk menulis visi triwulan Anda...';

  @override
  String get lifeQpAddFirstGoal =>
      'Ketuk tombol + untuk menambahkan target pertama Anda (maksimal 4)';

  @override
  String get lifeQpTimelineTitle => 'Linimasa 12 Minggu';

  @override
  String get lifeQpVisionStatementTitle => 'Pernyataan Visi';

  @override
  String get lifeQpVisionHint =>
      'Apa yang ingin Anda utamakan dalam triwulan ini?';

  @override
  String get lifeSave => 'Simpan';

  @override
  String get lifeNewGoalTitle => 'Target Baru';

  @override
  String get lifeEditGoalTitle => 'Edit Target';

  @override
  String get lifeGoalName => 'Nama Target';

  @override
  String get lifeDescriptionOptional => 'Deskripsi (opsional)';

  @override
  String get lifeModule => 'Modul';

  @override
  String get lifeTargetValue => 'Nilai Target';

  @override
  String get lifeUnit => 'Satuan';

  @override
  String get lifeCurrentValue => 'Nilai Saat Ini';

  @override
  String get lifePriorityRange => 'Prioritas (1-4)';

  @override
  String get lifeAdd => 'Tambah';

  @override
  String get lifeUpdate => 'Perbarui';

  @override
  String get lifeModuleHealth => 'Kesehatan';

  @override
  String get lifeModuleEducation => 'Pendidikan';

  @override
  String get lifeModuleFinance => 'Keuangan';

  @override
  String get lifeModuleLife => 'Kehidupan';

  @override
  String get lifeDeleteGoalTitle => 'Hapus Target';

  @override
  String get lifeCancel => 'Batal';

  @override
  String get lifeDelete => 'Hapus';

  @override
  String get lifeDeletePlanTitle => 'Hapus Rencana';

  @override
  String get lifeDeletePlanConfirm =>
      'Yakin ingin menghapus rencana triwulanan ini?';

  @override
  String get lifeCenterDailyAlignment => 'KESELARASAN HARIAN';

  @override
  String get lifeCenterScoreEducation => 'Pendidikan';

  @override
  String get lifeCenterScoreHealth => 'Kesehatan';

  @override
  String get lifeCenterScoreFinance => 'Keuangan';

  @override
  String get lifeCenterScoreLifeCenter => 'Pusat Kehidupan';

  @override
  String get lifeCenterScoreSleep => 'Tidur';

  @override
  String get lifeCenterLongTermQuestion =>
      'APA YANG ANDA LAKUKAN HARI INI UNTUK TARGET JANGKA PANJANG ANDA?';

  @override
  String get lifeCenterEntryHint =>
      'Mis. belajar 2 jam untuk ujian, mengirim 3 lamaran kerja...';

  @override
  String get lifeCenterCategory => 'KATEGORI';

  @override
  String get lifeCenterAddEntry => 'Tambah entri';

  @override
  String get lifeCenterNoEntries => 'Belum ada entri. Renungkan kemajuan Anda.';

  @override
  String get lifeCenterEmptyEntryWarning =>
      'Tulis sesuatu tentang kemajuan Anda';

  @override
  String get lifeGoalCreateTitle => 'Buat Target';

  @override
  String get lifeGoalCreateSubtitle => 'Tentukan target SMART';

  @override
  String get lifeGoalInfoSection => 'Detail Target';

  @override
  String get lifeGoalFieldTitle => 'Judul';

  @override
  String get lifeGoalTitleHint => 'Nama target Anda';

  @override
  String get lifeGoalFieldDescription => 'Deskripsi';

  @override
  String get lifeGoalDescriptionHint => 'Jelaskan target Anda secara rinci';

  @override
  String get lifeGoalCategory => 'Kategori';

  @override
  String get lifeGoalCatHealth => 'Kesehatan';

  @override
  String get lifeGoalCatFinance => 'Keuangan';

  @override
  String get lifeGoalCatEducation => 'Pendidikan';

  @override
  String get lifeGoalCatCareer => 'Karier';

  @override
  String get lifeGoalCatRelationships => 'Hubungan';

  @override
  String get lifeGoalCatPersonalGrowth => 'Pengembangan Diri';

  @override
  String get lifeGoalTermType => 'Jenis Jangka Waktu';

  @override
  String get lifeGoalTermShort => 'Jangka Pendek';

  @override
  String get lifeGoalTermShortRange => '1-3 bulan';

  @override
  String get lifeGoalTermMedium => 'Jangka Menengah';

  @override
  String get lifeGoalTermMediumRange => '3-12 bulan';

  @override
  String get lifeGoalTermLong => 'Jangka Panjang';

  @override
  String get lifeGoalTermLongRange => '1-5 tahun';

  @override
  String get lifeGoalMeasurable => 'Target Terukur';

  @override
  String get lifeGoalTargetValue => 'Nilai Target';

  @override
  String get lifeGoalUnit => 'Satuan';

  @override
  String get lifeGoalUnitHint => 'km, \$, buku...';

  @override
  String get lifeGoalDeadline => 'Tenggat';

  @override
  String get lifeGoalPickDate => 'Pilih tanggal...';

  @override
  String get lifeGoalMilestones => 'Tonggak';

  @override
  String get lifeGoalAddMilestone => 'Tambah Tonggak';

  @override
  String get lifeGoalPriority => 'Prioritas';

  @override
  String get lifeGoalPriorityLow => 'Rendah';

  @override
  String get lifeGoalPriorityMedium => 'Sedang';

  @override
  String get lifeGoalPriorityHigh => 'Tinggi';

  @override
  String get lifeGoalPriorityCritical => 'Kritis';

  @override
  String get lifeGoalCreateButton => 'Buat Target';

  @override
  String get lifeGoalActiveGoals => 'Target Aktif';

  @override
  String get lifeMilestoneDialogTitle => 'Tonggak';

  @override
  String get lifeMilestoneNameHint => 'Nama subtarget';

  @override
  String get lifeMilestoneDateOptional => 'Pilih tanggal (opsional)';

  @override
  String get lifeGoalEmptyTitleWarning => 'Masukkan judul target';

  @override
  String get lifeGoalCreated => 'Target dibuat';

  @override
  String get lifeLifestyleHubTitle => 'Pusat Gaya Hidup';

  @override
  String get lifeLifestyleTabWatch => 'Menonton';

  @override
  String get lifeLifestyleTabLibrary => 'Pustaka';

  @override
  String get lifeLifestyleTabPlay => 'Game';

  @override
  String get lifeLifestyleAddComingSoon => 'Segera hadir: Tambah aktivitas';

  @override
  String get lifeLifestyleEmptyWatch => 'Belum ada film atau serial';

  @override
  String get lifeLifestyleEmptyRead => 'Belum ada buku';

  @override
  String get lifeLifestyleEmptyPlay => 'Belum ada game atau hobi';

  @override
  String get lifeMeditationTitle => 'Program Meditasi';

  @override
  String get lifeMeditationSubtitle =>
      'Latihan terpandu dari pemula hingga mahir';

  @override
  String get lifeMeditationSessions => 'SESI';

  @override
  String get lifeMeditationStart => 'MULAI PROGRAM';

  @override
  String get lifeBreathingTitle => 'Pengatur waktu pernapasan.';

  @override
  String get lifeBreathingPhaseInhale => 'tarik napas';

  @override
  String get lifeBreathingPhaseHold => 'tahan';

  @override
  String get lifeBreathingPhaseExhale => 'embuskan napas';

  @override
  String get lifeBreathingRhythm => 'IRAMA';

  @override
  String get lifeBreathingPatternBox => 'kotak';

  @override
  String get lifeBreathingPatternCalm => 'tenang';

  @override
  String get lifeBreathingPatternBalance => 'seimbang';

  @override
  String get lifeBreathingPatternLong => 'panjang';

  @override
  String get lifeBreathingPause => 'Jeda';

  @override
  String get lifeBreathingResume => 'Lanjutkan';

  @override
  String get lifeCharacterTitle => 'Kebun karakter.';

  @override
  String get lifeCharacterAvgLast30d => 'RATA-RATA · 30 HARI TERAKHIR';

  @override
  String get lifeCharacterFooter =>
      'Skor sifat dihitung secara otomatis dari korelasi data jurnal, kebiasaan, keuangan, dan suasana hati. Skor tidak dapat diedit secara manual — skor berubah melalui cara Anda menjalani hidup.';

  @override
  String get lifeFreedomTitle => 'Seberapa jauh menuju kebebasan?';

  @override
  String get lifeFreedomNetWorth => 'Kekayaan bersih';

  @override
  String get lifeFreedomPassiveIncome => 'Pendapatan pasif';

  @override
  String get lifeFreedomPassiveIncomeDelta => '/ bln · dividen + bunga';

  @override
  String get lifeFreedomMonthlySpendLabel =>
      'Pengeluaran yang Anda inginkan per bulan';

  @override
  String get lifeFreedomAssumptions => 'ASUMSI';

  @override
  String get lifeFreedomAssumptionMonthlyDca => 'DCA bulanan';

  @override
  String get lifeFreedomAssumptionExpectedReturn =>
      'Imbal hasil tahunan yang diharapkan';

  @override
  String get lifeFreedomAssumptionInflation => 'Inflasi';

  @override
  String get lifeFreedomAssumptionSafeWithdrawal => 'Penarikan aman';

  @override
  String get lifeFreedomAssumptionTargetCapital => 'Modal sasaran';

  @override
  String get lifeFreedomDisclaimer =>
      'Ini perkiraan, bukan saran investasi. Anda dapat menyesuaikan model melalui asumsi.';

  @override
  String get lifeGratitudeTitle => 'Syukur hari ini.';

  @override
  String get lifeGratitudePrompt => '\"3 hal untuk hari ini...\"';

  @override
  String get lifeGratitudeHint1 => 'Hal pertama...';

  @override
  String get lifeGratitudeHint2 => 'Hal kedua...';

  @override
  String get lifeGratitudeHint3 => 'Hal ketiga...';

  @override
  String get lifeGratitudeSkip => 'Lewati';

  @override
  String get lifeGratitudeSaved => 'Syukur hari ini disimpan.';

  @override
  String get lifeGratitudeLast7DaysPattern => 'POLA 7 HARI TERAKHIR';

  @override
  String get lifeVisionYear1 => '1 tahun dari sekarang.';

  @override
  String get lifeVisionYear3 => '3 tahun dari sekarang.';

  @override
  String get lifeVisionYear5 => '5 tahun dari sekarang.';

  @override
  String get lifeVisionYear10 => '10 tahun dari sekarang.';

  @override
  String get lifeVisionEdit => 'Edit';

  @override
  String get lifeVisionChipFamily => '+ keluarga';

  @override
  String get lifeVisionChipPlace => '+ tempat';

  @override
  String get lifeVisionChipWork => '+ pekerjaan';

  @override
  String get lifeVisionChipHabit => '+ kebiasaan';

  @override
  String get lifeVisionChipRelationship => '+ hubungan';

  @override
  String get lifeVisionFooter =>
      'Visi Anda membantu membentuk target dan panel keselarasan. Lihat keselarasan target →';

  @override
  String get lifeProjectDetailHeader => 'DETAIL PROYEK';

  @override
  String get lifeProjectStatus => 'STATUS';

  @override
  String get lifeProjectCompleted => 'Selesai';

  @override
  String get lifeProjectInProgress => 'Sedang berlangsung';

  @override
  String get lifeProjectMilestones => 'TONGGAK';

  @override
  String get lifeProjectRequiredResources => 'SUMBER DAYA YANG DIPERLUKAN';

  @override
  String get miscVehicleTopBarLabel => 'Bidang · Kendaraan';

  @override
  String get miscVehicleHubChip => '+ Bahan Bakar / Servis / Templat';

  @override
  String get miscVehiclePillToday => 'Hari Ini';

  @override
  String get miscVehiclePillService => 'Servis';

  @override
  String get miscVehiclePillInsurance => 'Asuransi';

  @override
  String get miscVehiclePillFuel => 'Bahan Bakar';

  @override
  String get miscVehiclePillCost => 'Biaya';

  @override
  String get miscVehiclePillVehicles => 'Kendaraan';

  @override
  String get miscVehicleHubSheetTitle => 'Kendaraan · Tambah';

  @override
  String get miscVehicleHubSheetSubtitle =>
      'Tambah pengisian bahan bakar, servis, pengeluaran, atau templat perawatan.';

  @override
  String get miscVehicleSectionQuickAdd => 'TAMBAH CEPAT';

  @override
  String get miscVehicleQuickFuelTitle => 'Isi bahan bakar';

  @override
  String get miscVehicleQuickFuelSub => 'Liter, harga, SPBU';

  @override
  String get miscVehicleQuickServiceTitle => 'Catatan servis';

  @override
  String get miscVehicleQuickServiceSub => 'Oli, filter, suku cadang';

  @override
  String get miscVehicleQuickExpenseTitle => 'Pengeluaran';

  @override
  String get miscVehicleQuickExpenseSub => 'Parkir, tol, asuransi';

  @override
  String get miscVehicleSectionTemplates => 'TEMPLAT PERAWATAN';

  @override
  String get miscVehicleTplScheduleTitle => 'Jadwal servis';

  @override
  String get miscVehicleTplScheduleSub => '10K/20K/40K/60K km · standar';

  @override
  String get miscVehicleTplByFuelTitle => 'Menurut jenis bahan bakar';

  @override
  String get miscVehicleTplByFuelSub => 'Khusus bensin, diesel, hibrida/EV';

  @override
  String get miscVehicleTplSeasonalTitle => 'Persiapan musim';

  @override
  String get miscVehicleTplSeasonalSub => 'Dingin (Oktober) · Panas (Maret)';

  @override
  String get miscVehicleKpiConsumption => 'KONSUMSI';

  @override
  String get miscVehicleKpiConsumptionSub => 'rata-rata 30 hari terakhir';

  @override
  String get miscVehicleKpiThisMonth => 'BULAN INI';

  @override
  String get miscVehicleKpiMonthly => 'BULANAN';

  @override
  String get miscVehicleKpiMonthlySub => 'bahan bakar + servis';

  @override
  String get miscProgramsTopBarLabel => 'Program';

  @override
  String get miscProgramsHeroSubtitle =>
      'Struktur beberapa hari, perubahan bertahap. Perubahan yang jauh lebih mendalam daripada satu kebiasaan.';

  @override
  String get miscSectionActive => 'AKTIF';

  @override
  String get miscProgramUnknown => 'Tidak diketahui';

  @override
  String get miscProgramsSectionLibrary => 'PUSTAKA';

  @override
  String miscProgramDayCounter(Object currentDay, Object total) {
    return 'Hari $currentDay / $total';
  }

  @override
  String miscProgramDurationDays(int days) {
    String _temp0 = intl.Intl.pluralLogic(
      days,
      locale: localeName,
      other: '$days',
      one: '$days',
    );
    return '$_temp0 hari';
  }

  @override
  String get miscProgramCtaActive => 'Aktif';

  @override
  String get miscProgramStart => 'Mulai Program';

  @override
  String miscProgramStartedSnack(Object name) {
    return '✓ Anda memulai program \"$name\"';
  }

  @override
  String get miscProgramDetailTopBarLabel => 'Program';

  @override
  String miscProgramDayProgressPill(
    Object currentDay,
    Object completed,
    Object total,
  ) {
    return 'Hari $currentDay · $completed/$total';
  }

  @override
  String miscProgramResumedSnack(Object name) {
    return '\"$name\" dilanjutkan';
  }

  @override
  String miscProgramDayDoneWithRoutines(Object day, int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count',
      one: '$count',
    );
    return '✓ Hari $day selesai · $_temp0 rutinitas baru ditambahkan';
  }

  @override
  String miscProgramDayDone(Object day) {
    return '✓ Hari $day selesai';
  }

  @override
  String miscProgramRestartedSnack(Object name) {
    return '\"$name\" dimulai ulang';
  }

  @override
  String miscProgramStartedSnackDetail(Object name) {
    return '✓ Anda memulai program \"$name\"';
  }

  @override
  String get miscProgramStartButton => 'Mulai Program';

  @override
  String get miscProgramSectionDays => 'HARI';

  @override
  String get miscProgramPauseButton => 'Jeda program';

  @override
  String miscProgramPausedSnack(Object name) {
    return '\"$name\" dijeda — lanjutkan kapan pun Anda mau';
  }

  @override
  String get miscProgramAbandonTitle => 'Keluar dari program?';

  @override
  String miscProgramAbandonBody(Object name) {
    return '\"$name\" akan dihentikan. Kemajuan Anda disimpan dan Anda dapat memulai ulang kapan saja.';
  }

  @override
  String get miscCancel => 'Batal';

  @override
  String get miscProgramAbandonConfirm => 'Keluar';

  @override
  String miscProgramStoppedSnack(Object name) {
    return '\"$name\" dihentikan';
  }

  @override
  String get miscProgramAbandonFooter => 'Keluar dari program';

  @override
  String miscProgramDayLabel(Object day) {
    return 'Hari $day';
  }

  @override
  String get miscProgramPausedBadge => 'DIJEDA';

  @override
  String miscProgramPausedBannerBody(Object name) {
    return '\"$name\" sedang dijeda. Lanjutkan kapan pun Anda mau — Anda melanjutkan dari hari terakhir, tanpa kehilangan hari.';
  }

  @override
  String get miscProgramResumeButton => 'Lanjutkan';

  @override
  String miscProgramTodayDayBadge(Object day) {
    return 'HARI INI — HARI $day';
  }

  @override
  String get miscProgramTodayDone => 'Selesai hari ini ✓';

  @override
  String get miscProgramCompleteToday => 'Selesaikan hari ini';

  @override
  String get miscProgramFinishedBadge => 'SELESAI';

  @override
  String miscProgramDaysCompleted(int days) {
    String _temp0 = intl.Intl.pluralLogic(
      days,
      locale: localeName,
      other: '$days',
      one: '$days',
    );
    return '$_temp0 hari selesai 🎉';
  }

  @override
  String get miscProgramCreateOwnRoutine =>
      'Bangun rutinitas Anda sendiri di Smart Builder';

  @override
  String get miscProgramRestartButton => 'Mulai ulang program';

  @override
  String miscProgramWeeklyLetterBadge(Object week) {
    return 'MINGGU $week · SURAT ANDA';
  }

  @override
  String get miscProgramLetterPreparing => 'Menyiapkan surat Anda…';

  @override
  String get miscZRaporuTopBarLabel => 'Kehidupan · Laporan Z';

  @override
  String miscZRaporuReportCount(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count',
      one: '$count',
    );
    return '$_temp0 laporan';
  }

  @override
  String get miscZRaporuTitle => 'Laporan Z Harian';

  @override
  String get miscZRaporuSubtitle => 'Rangkum hari Anda dalam 5 menit';

  @override
  String get miscZRaporuMicroTip =>
      'Tingkatkan konsistensi Laporan Z harian Anda! Anda telah mengirim 4 laporan dalam 7 hari terakhir.';

  @override
  String get miscZRaporuRecording => 'Merekam...';

  @override
  String get miscZRaporuTapToSpeak => 'Ketuk untuk berbicara';

  @override
  String get miscZRaporuTextHint => 'Atau ketik di sini...';

  @override
  String get miscZRaporuExtractFields => 'Kolom yang diekstrak';

  @override
  String get miscZRaporuModuleHealth => 'Kesehatan';

  @override
  String get miscZRaporuModuleFinance => 'Keuangan';

  @override
  String get miscZRaporuModuleEducation => 'Pendidikan';

  @override
  String get miscZRaporuModuleLife => 'Kehidupan';

  @override
  String get miscZRaporuSubmit => 'Kirim Laporan Saya';

  @override
  String get miscZRaporuExtractedData => 'Data yang Diekstrak';

  @override
  String get miscZRaporuPreviousReports => 'Laporan Sebelumnya';

  @override
  String miscZRaporuDataExtractedCount(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count',
      one: '$count',
    );
    return '$_temp0 titik data diekstrak';
  }

  @override
  String get miscZRaporuEnterTextOrRecord => 'Masukkan teks atau rekam';

  @override
  String get miscZRaporuProcessing => 'Memproses laporan...';

  @override
  String get miscPaywallDisclaimerHeader => 'PENGUNGKAPAN';

  @override
  String get miscPaywallDisclaimerBody =>
      'Langganan diperpanjang otomatis pada akhir setiap periode; Anda dapat membatalkannya kapan saja. Pembayaran ditagih melalui App Store / Google Play. ';

  @override
  String get miscPaywallRightOfWithdrawal => 'Hak penarikan diri';

  @override
  String get miscPaywallTermsOfUse => 'Ketentuan penggunaan';

  @override
  String get miscPaywallPrivacyNotice => 'Pemberitahuan privasi';

  @override
  String get miscPaywallFree => 'Gratis';

  @override
  String get miscPaywallProductUnavailable =>
      'Produk yang dipilih tidak dapat diambil dari toko aplikasi saat ini. Coba lagi beberapa detik kemudian.';

  @override
  String get miscPaywallPurchasePending =>
      'Pembelian Anda menunggu persetujuan. Anda akan diberi tahu setelah dikonfirmasi.';

  @override
  String miscPaywallRestoreFailed(Object error) {
    return 'Pemulihan gagal: $error';
  }

  @override
  String miscPaywallLockedTitle(Object domain) {
    return '$domain adalah fitur Premium';
  }

  @override
  String get miscPaywallLockedBody =>
      'Mulai langganan Anda untuk membuka semua bidang dan mengakses analitik lanjutan.';

  @override
  String get miscPaywallUpgrade => 'Tingkatkan';

  @override
  String get miscWeeklyTopBarLabel => 'Kehidupan · Refleksi';

  @override
  String get miscWeeklyTitle => 'Laporan Z';

  @override
  String get miscWeeklySectionEssence => 'INTISARI MINGGU INI';

  @override
  String get miscWeeklyAiRoleTag => 'REFLEKSI · AI';

  @override
  String get miscWeeklySectionRetreat => 'REFLEKSI MINGGUAN';

  @override
  String get miscErrorStateTitle => 'Terjadi kesalahan';

  @override
  String get onboardingConsentDialogTitle => 'Konfirmasi akhir';

  @override
  String get onboardingConsentIntro =>
      'Sebelum mulai menggunakan LifeOS, kami memerlukan konfirmasi berikut:';

  @override
  String get onboardingConsentPrivacyTitle =>
      'Saya telah membaca dan menerima kebijakan privasi';

  @override
  String get onboardingConsentPrivacyLink => 'Baca kebijakan privasi';

  @override
  String get onboardingConsentTermsTitle =>
      'Saya menerima ketentuan penggunaan';

  @override
  String get onboardingConsentTermsLink => 'Baca ketentuan';

  @override
  String get onboardingConsentAiTitle =>
      'Aktifkan fitur AI (kueri Anda diproses oleh layanan AI)';

  @override
  String get onboardingConsentAiHint =>
      'Data lama Anda TIDAK digunakan untuk melatih AI. Anda dapat menonaktifkannya nanti dari Saya → Privasi.';

  @override
  String get onboardingConsentSyncTitle => 'Sinkronisasi cloud (opsional)';

  @override
  String get onboardingConsentSyncHint =>
      'Untuk menyinkronkan antarperangkat. Biarkan nonaktif jika Anda lebih suka.';

  @override
  String get onboardingConsentCancelButton => 'Batal';

  @override
  String get onboardingConsentConfirmButton => 'Konfirmasi & Mulai';

  @override
  String get onboardingRecoTopBar => 'Disarankan untuk Anda';

  @override
  String get onboardingRecoTitle => 'Dari mana kita mulai?';

  @override
  String get onboardingRecoSubtitle =>
      'Pilih bidang — saya akan menyarankan paket awal berbasis sains.';

  @override
  String get onboardingRecoFocusSleep => 'Tidur lebih baik';

  @override
  String get onboardingRecoFocusFitness => 'Gerak';

  @override
  String get onboardingRecoFocusMind => 'Pikiran / stres';

  @override
  String get onboardingRecoFocusLearning => 'Belajar / fokus';

  @override
  String get onboardingRecoFocusNutrition => 'Nutrisi';

  @override
  String get onboardingRecoFocusNewHabit => 'Kebiasaan baru';

  @override
  String get onboardingRecoSeededNote =>
      'Dipilih dari jawaban orientasi Anda — ubah jika Anda mau.';

  @override
  String get onboardingRecoDailyTimeLabel => 'WAKTU HARIAN';

  @override
  String get onboardingRecoTimeLow => 'Ringan · 5 menit';

  @override
  String get onboardingRecoTimeMedium => 'Sedang · 15 menit';

  @override
  String get onboardingRecoTimeHigh => 'Banyak · 45 menit';

  @override
  String get onboardingRecoStructureTitle => 'Saya ingin program terpandu';

  @override
  String get onboardingRecoStructureSubtitle =>
      'Menambahkan perjalanan bertahap selama beberapa hari.';

  @override
  String get onboardingRecoForYouLabel => 'UNTUK ANDA';

  @override
  String get onboardingRecoProgramLabel => 'PROGRAM';

  @override
  String get onboardingRecoProgramSubtitle => 'Perjalanan terpandu';

  @override
  String get onboardingRecoRoutinesLabel => 'RUTINITAS';

  @override
  String get onboardingRecoAddAllButton => 'Tambah semua';

  @override
  String get onboardingRecoSkip => 'Lewati untuk sekarang';

  @override
  String get onboardingPersonaHeaderLabel => 'PEMILIHAN IDENTITAS';

  @override
  String get onboardingPersonaTitle => 'Siapa Anda?';

  @override
  String get onboardingPersonaSubtitle =>
      'Pilihan Anda membentuk LifeOS sesuai diri Anda — dasbor, target default, dan saran AI disesuaikan dengannya.';

  @override
  String get onboardingPersonaConfirmEmpty => 'PILIH IDENTITAS';

  @override
  String get onboardingPersonaConfirmSelected =>
      'KONFIRMASIKAN IDENTITAS SAYA →';

  @override
  String get onboardingPersonaAthleteTitle => 'Atlet';

  @override
  String get onboardingPersonaAthleteTagline => 'Kinerja, pemulihan, latihan';

  @override
  String get onboardingPersonaProfessionalTitle => 'Profesional';

  @override
  String get onboardingPersonaProfessionalTagline =>
      'Produktivitas, keuangan, keseimbangan';

  @override
  String get onboardingPersonaStudentTitle => 'Pelajar';

  @override
  String get onboardingPersonaStudentTagline => 'Belajar, kartu belajar, fokus';

  @override
  String get onboardingPersonaParentTitle => 'Orang Tua';

  @override
  String get onboardingPersonaParentTagline =>
      'Keluarga, rutinitas, perencanaan';

  @override
  String get onboardingPersonaRetireeTitle => 'Pensiunan';

  @override
  String get onboardingPersonaRetireeTagline => 'Kesehatan, sosial, hobi';

  @override
  String get onboardingPersonaEntrepreneurTitle => 'Wirausaha';

  @override
  String get onboardingPersonaEntrepreneurTagline => 'OKR, metrik, pertumbuhan';

  @override
  String get onboardingPersonaCustomTitle => 'Khusus';

  @override
  String get onboardingPersonaCustomTagline =>
      'Semua dasbor aktif, atur sendiri';

  @override
  String get onboardingHealthAppBarTitle => 'Profil Kesehatan';

  @override
  String get onboardingHealthStep1Title => 'Informasi Dasar';

  @override
  String get onboardingHealthStep1Desc =>
      'Kami memerlukan ini untuk menghitung BMR dan TDEE Anda secara akurat.';

  @override
  String get onboardingHealthFillAllError => 'Isi semua kolom';

  @override
  String get onboardingHealthGenderMale => 'Laki-laki';

  @override
  String get onboardingHealthGenderFemale => 'Perempuan';

  @override
  String get onboardingHealthFieldAge => 'Usia';

  @override
  String get onboardingHealthFieldHeight => 'Tinggi Badan';

  @override
  String get onboardingHealthFieldWeight => 'Berat Badan';

  @override
  String get onboardingHealthStep2Title => 'Riwayat Medis';

  @override
  String get onboardingHealthStep2Desc =>
      'Ada kondisi aktif, alergi, atau obat yang dikonsumsi?';

  @override
  String get onboardingHealthAddMedicalItem => 'Tambah Item Medis (Opsional)';

  @override
  String get onboardingHealthStep3Title => 'Target Utama';

  @override
  String get onboardingHealthStep3Desc => 'Apa yang ingin Anda capai?';

  @override
  String get onboardingHealthGoalCut => 'Penurunan Lemak';

  @override
  String get onboardingHealthGoalBulk => 'Penambahan Massa';

  @override
  String get onboardingHealthGoalMaintain => 'Pertahankan';

  @override
  String get onboardingHealthGoalRecomp => 'Rekomposisi';

  @override
  String get onboardingHealthStep4Title => 'Tingkat Aktivitas';

  @override
  String get onboardingHealthStep4Desc => 'Seberapa aktif Anda rata-rata?';

  @override
  String get onboardingHealthActivitySedentary => 'Sedenter (1,2)';

  @override
  String get onboardingHealthActivityLight => 'Ringan (1,375)';

  @override
  String get onboardingHealthActivityModerate => 'Sedang (1,55)';

  @override
  String get onboardingHealthActivityActive => 'Aktif (1,725)';

  @override
  String get onboardingHealthStep5Title => 'Preferensi Pola Makan';

  @override
  String get onboardingHealthStep5Desc =>
      'Bagaimana Anda ingin membagi makronutrien?';

  @override
  String get onboardingHealthDietBalanced => 'Seimbang';

  @override
  String get onboardingHealthDietHighProtein => 'Tinggi Protein';

  @override
  String get onboardingHealthDietLowCarb => 'Rendah Karbohidrat';

  @override
  String get onboardingHealthStep6Title => 'Struktur Latihan';

  @override
  String get onboardingHealthStep6Desc =>
      'Tentukan pembagian latihan mingguan Anda.';

  @override
  String get onboardingHealthStep6Placeholder =>
      'Draf struktur pembagian... Untuk saat ini, ketuk Berikutnya.';

  @override
  String get onboardingHealthStep7Title => 'Penyusun Latihan';

  @override
  String get onboardingHealthStep7Desc => 'Pilih latihan untuk setiap hari.';

  @override
  String get onboardingHealthStep7Placeholder =>
      'Susun rutinitas Anda... Ketuk Berikutnya untuk lanjut ke kardio';

  @override
  String get onboardingHealthStep8Title => 'Target Kardio';

  @override
  String get onboardingHealthStep8Desc => 'Target menit mingguan.';

  @override
  String get onboardingHealthFieldMinPerWeek => 'Menit / Minggu';

  @override
  String get onboardingHealthStep9Title => 'Target Air';

  @override
  String get onboardingHealthStep9Desc =>
      'Kami menyarankan 35 ml per kg berat badan.';

  @override
  String get onboardingHealthFieldMlPerDay => 'ml / Hari';

  @override
  String get onboardingHealthStep10Title => 'Target Tidur';

  @override
  String get onboardingHealthStep10Desc => 'Upayakan 7–9 jam per malam.';

  @override
  String get onboardingHealthFieldHours => 'Jam';

  @override
  String get onboardingHealthStep11Title => 'Tinjau & Bangun Mesin';

  @override
  String get onboardingHealthStep11Desc =>
      'Berikut nilai dasar Anda yang telah dihitung.';

  @override
  String get onboardingHealthSummaryGoal => 'Target';

  @override
  String get onboardingHealthSummaryTargetCalories => 'Target Kalori';

  @override
  String get onboardingHealthSummaryProtein => 'Protein';

  @override
  String get onboardingHealthSummaryFat => 'Lemak';

  @override
  String get onboardingHealthSummaryCarbs => 'Karbohidrat';

  @override
  String get onboardingHealthSubmitBuilding => 'Membangun...';

  @override
  String get onboardingHealthSubmitButton => 'Selesaikan Pengaturan';

  @override
  String get onboardingWizardBack => 'Kembali';

  @override
  String get onboardingFinanceAppBarTitle => 'Pengaturan Keuangan';

  @override
  String get onboardingFinanceSkip => 'Lewati';

  @override
  String get onboardingFinanceStep1Title => 'Jenis Pemasukan';

  @override
  String get onboardingFinanceStep1Subtitle =>
      'Bagaimana Anda memperoleh pemasukan utama?';

  @override
  String get onboardingFinanceIncomeSalary => 'Gaji';

  @override
  String get onboardingFinanceIncomeSelfEmployed => 'Wiraswasta';

  @override
  String get onboardingFinanceIncomeMixed => 'Campuran';

  @override
  String get onboardingFinancePayFreqLabel => 'FREKUENSI GAJI';

  @override
  String get onboardingFinancePayWeekly => 'Mingguan';

  @override
  String get onboardingFinancePayBiweekly => 'Dua mingguan';

  @override
  String get onboardingFinancePayMonthly => 'Bulanan';

  @override
  String get onboardingFinanceStep2Title => 'Angka Bulanan';

  @override
  String get onboardingFinanceStep2Subtitle =>
      'Masukkan perkiraan jumlah bulanan Anda.';

  @override
  String get onboardingFinanceFieldMonthlyIncome => 'Pemasukan Bulanan';

  @override
  String get onboardingFinanceFieldMonthlyFixedExpense =>
      'Pengeluaran Tetap Bulanan';

  @override
  String get onboardingFinanceDailyNetBudget => 'Anggaran Bersih Harian';

  @override
  String get onboardingFinanceStep3Title => 'Kewajiban';

  @override
  String get onboardingFinanceStep3Subtitle =>
      'Apakah Anda memiliki utang aktif atau kewajiban berjalan?';

  @override
  String get onboardingFinanceDebtNo => 'Tanpa Utang';

  @override
  String get onboardingFinanceDebtYes => 'Memiliki Utang';

  @override
  String get onboardingFinanceObligationLabel => 'TINGKAT KEWAJIBAN';

  @override
  String get onboardingFinanceLevelLow => 'Rendah';

  @override
  String get onboardingFinanceLevelMedium => 'Sedang';

  @override
  String get onboardingFinanceLevelHigh => 'Tinggi';

  @override
  String get onboardingFinanceStep4Title => 'Profil Risiko';

  @override
  String get onboardingFinanceStep4Subtitle =>
      'Seberapa nyaman Anda dengan risiko investasi?';

  @override
  String get onboardingFinanceRiskConservative => 'Konservatif';

  @override
  String get onboardingFinanceRiskBalanced => 'Seimbang';

  @override
  String get onboardingFinanceRiskAggressive => 'Agresif';

  @override
  String get onboardingFinanceHorizonLabel => 'JANGKA WAKTU INVESTASI';

  @override
  String get onboardingFinanceHorizonShort => 'Pendek (< 2 tahun)';

  @override
  String get onboardingFinanceHorizonMedium => 'Menengah (2–5 tahun)';

  @override
  String get onboardingFinanceHorizonLong => 'Panjang (5+ tahun)';

  @override
  String get onboardingFinanceStep5Title => 'Portofolio';

  @override
  String get onboardingFinanceStep5Subtitle =>
      'Tambahkan aset yang sudah Anda miliki jika mau. Anda dapat melewati langkah ini.';

  @override
  String get onboardingFinanceAddAsset => 'Tambah Aset';

  @override
  String get onboardingFinanceStep6Title => 'Target Tabungan';

  @override
  String get onboardingFinanceStep6Subtitle => 'Tetapkan target keuangan Anda.';

  @override
  String get onboardingFinanceSavingsRate => 'Tingkat Tabungan';

  @override
  String get onboardingFinanceEmergencyFund => 'Dana Darurat';

  @override
  String get onboardingFinanceMonthlySavings => 'Tabungan Bulanan';

  @override
  String get onboardingFinanceEmergencyFundTarget => 'Target Dana Darurat';

  @override
  String get onboardingFinanceStep7Title => 'Tinjau & Buat';

  @override
  String get onboardingFinanceStep7Subtitle => 'Lingkungan keuangan Anda siap.';

  @override
  String get onboardingFinanceSubmitButton => 'Selesaikan Pengaturan';

  @override
  String get onboardingFinanceSummaryIncomeType => 'Jenis Pemasukan';

  @override
  String get onboardingFinanceSummaryPayFreq => 'Frekuensi Gaji';

  @override
  String get onboardingFinanceSummaryFixedExpense => 'Pengeluaran Tetap';

  @override
  String get onboardingFinanceSummaryRiskProfile => 'Profil Risiko';

  @override
  String get onboardingFinanceSummaryHorizon => 'Jangka Waktu';

  @override
  String get onboardingFinanceSummaryAssets => 'Aset';

  @override
  String get onboardingFinanceSummaryTargetSavings => 'Target Tabungan';

  @override
  String get onboardingFinanceAddAssetDialogTitle => 'Tambah Aset';

  @override
  String get onboardingFinanceAssetFieldType => 'Jenis';

  @override
  String get onboardingFinanceAssetFieldName => 'Nama (opsional)';

  @override
  String get onboardingFinanceDialogCancel => 'Batal';

  @override
  String get onboardingFinanceDialogAdd => 'Tambah';

  @override
  String get routinesTopBarTitle => 'Rutinitas Saya';

  @override
  String get routinesNewFab => 'Rutinitas baru';

  @override
  String get routinesModuleAll => 'Semua';

  @override
  String get routinesModuleHealth => 'Kesehatan';

  @override
  String get routinesModuleLife => 'Kehidupan';

  @override
  String get routinesModuleEducation => 'Pendidikan';

  @override
  String get routinesModuleFinance => 'Keuangan';

  @override
  String get routinesActiveHeading => 'Rutinitas aktif';

  @override
  String get routinesSearchHint => 'Cari rutinitas…';

  @override
  String get routinesNoFilterMatch =>
      'Tidak ada rutinitas yang cocok dengan filter';

  @override
  String get routinesEmptyTitle => 'Anda belum memiliki rutinitas';

  @override
  String get routinesEmptySubtitle =>
      'Pilih dari pustaka templat atau buat sendiri dari awal.';

  @override
  String get routinesBrowseTemplates => 'Jelajahi templat';

  @override
  String get routinesDeleteDialogTitle => 'Hapus rutinitas?';

  @override
  String get routinesCancel => 'Batal';

  @override
  String get routinesDelete => 'Hapus';

  @override
  String get routinesGentleStreakTooltip =>
      'Rentetan fleksibel: boleh lewati 1 kali';

  @override
  String get routinesCompleteTodayTooltip => 'Selesaikan hari ini';

  @override
  String get routinesDetailTopBarTitle => 'Rutinitas';

  @override
  String get routinesPillCritical => 'Penting';

  @override
  String get routinesPillGentleStreak => 'Rentetan fleksibel';

  @override
  String get routinesPillStrictStreak => 'Rentetan ketat';

  @override
  String get routinesHeatmapSectionLabel => '12 MINGGU TERAKHIR';

  @override
  String get routinesConsistencySectionLabel =>
      'KONSISTENSI · RATA-RATA 7 HARI';

  @override
  String get routinesEditButton => 'Edit';

  @override
  String get routinesCompleteTodayButton => 'Selesaikan hari ini';

  @override
  String get routinesDeleteRoutineButton => 'Hapus rutinitas';

  @override
  String get routinesTemplateSourceLabel => 'SUMBER TEMPLAT';

  @override
  String get routinesIdentityLabel => 'IDENTITAS · ALASAN';

  @override
  String get routinesNotesLabel => 'CATATAN';

  @override
  String get routinesConsistencyChartEmpty =>
      'Kurva konsistensi Anda akan muncul di sini setelah Anda menyelesaikan beberapa hari.';

  @override
  String get routinesBuilderEditTopBar => 'Edit';

  @override
  String get routinesBuilderNewTopBar => 'Rutinitas Baru';

  @override
  String get routinesBuilderEditHeading => 'Edit rutinitas';

  @override
  String get routinesBuilderNewHeading => 'Rutinitas dari awal';

  @override
  String get routinesBuilderEditSubtitle =>
      'Perbarui kolom rutinitas ini. Penyelesaian sebelumnya tetap disimpan.';

  @override
  String get routinesBuilderNewSubtitle =>
      'Tambahkan milik Anda sendiri alih-alih templat. Semuanya dalam satu layar.';

  @override
  String get routinesBuilderNameLabel => 'Nama';

  @override
  String get routinesBuilderNameHint => 'mis. meditasi pagi 10 menit';

  @override
  String get routinesBuilderIdentityLabel => 'Identitas · Alasan (opsional)';

  @override
  String get routinesBuilderIdentityHelp =>
      'Rutinitas ini membentuk Anda menjadi siapa? Kebiasaan berbasis identitas bertahan lebih lama.';

  @override
  String get routinesBuilderIdentityHint =>
      'mis. Saya ingin menjadi orang yang sehat dan disiplin';

  @override
  String get routinesBuilderTrackTypeLabel => 'Bagaimana cara Anda melacaknya?';

  @override
  String get routinesKindCheckbox => 'Centang';

  @override
  String get routinesKindQuantity => 'Hitungan';

  @override
  String get routinesKindDuration => 'Durasi (menit)';

  @override
  String get routinesKindTargetByDate => 'Menurut tanggal';

  @override
  String get routinesKindAvoid => 'Berhenti';

  @override
  String get routinesHealthSourceSteps => 'Langkah';

  @override
  String get routinesHealthSourceSleep => 'Tidur';

  @override
  String get routinesHealthSourceWorkout => 'Latihan Fisik';

  @override
  String get routinesModuleLifeChip => 'Kehidupan';

  @override
  String get routinesWeekdayMon => 'Sen';

  @override
  String get routinesWeekdayTue => 'Sel';

  @override
  String get routinesWeekdayWed => 'Rab';

  @override
  String get routinesWeekdayThu => 'Kam';

  @override
  String get routinesWeekdayFri => 'Jum';

  @override
  String get routinesWeekdaySat => 'Sab';

  @override
  String get routinesWeekdaySun => 'Min';

  @override
  String get routinesBuilderNotFoundSnack => 'Rutinitas tidak ditemukan';

  @override
  String get routinesBuilderNameRequiredSnack => 'Rutinitas memerlukan nama';

  @override
  String get routinesBuilderPickDaySnack => 'Pilih setidaknya satu hari';

  @override
  String get routinesAvoidExplainer =>
      'Rutinitas berhenti: Anda menghindari hal yang tidak ingin dilakukan (alkohol, layar, merokok…). Tandai setiap hari bebas dari hal itu — rentetan Anda menghitung \"hari bersih\".';

  @override
  String get routinesTargetHint3 => 'Target (mis. 3)';

  @override
  String get routinesUnitHintGlass => 'Satuan (mis. gelas)';

  @override
  String get routinesDurationHint20 => 'Durasi dalam menit (mis. 20)';

  @override
  String get routinesTargetHint5 => 'Target (mis. 5)';

  @override
  String get routinesUnitHintKg => 'Satuan (mis. kg)';

  @override
  String get routinesPickEndDate => 'Pilih tanggal akhir';

  @override
  String get routinesHealthAutoLabel =>
      'Selesaikan otomatis dari Kesehatan (opsional)';

  @override
  String get routinesHealthStepsExplainer =>
      'Apple Health / Health Connect menandai rutinitas ini secara otomatis setelah langkah harian Anda melewati 7.000. Izin diminta di perangkat.';

  @override
  String get routinesHealthSleepExplainer =>
      'Rutinitas ini selesai secara otomatis setelah tidur malam Anda melewati 6 jam (360 menit). Izin diminta di perangkat.';

  @override
  String get routinesHealthWorkoutExplainer =>
      'Rutinitas ini selesai secara otomatis ketika ada latihan yang dicatat pada hari itu. Izin diminta di perangkat.';

  @override
  String get routinesAreaLabel => 'Bidang mana?';

  @override
  String get routinesFrequencyLabel => 'Frekuensi';

  @override
  String get routinesFreqDailySegment => 'Setiap hari';

  @override
  String get routinesFreqSpecificDaysSegment => 'Hari tertentu';

  @override
  String get routinesDescriptionLabel => 'Deskripsi (opsional)';

  @override
  String get routinesDescriptionHint => 'mis. Setiap hari tepat setelah bangun';

  @override
  String get routinesReminderLabel => 'Pengingat';

  @override
  String get routinesReminderNone => 'Tanpa pengingat (tambahkan)';

  @override
  String routinesReminderSuggestion(Object time) {
    return 'Anda biasanya mencatat sekitar $time';
  }

  @override
  String get routinesReminderUseSuggestion => 'Gunakan';

  @override
  String get routinesCriticalLabel => 'Rutinitas penting';

  @override
  String get routinesCriticalSub =>
      'Melewatkan rutinitas ini memberi hari tersebut skor \"setengah selesai\"';

  @override
  String get routinesGentleStreakLabel => 'Rentetan fleksibel';

  @override
  String get routinesGentleStreakSub =>
      'Aktif: boleh lewati 1 kali. Nonaktif: ketat — sekali terlewat akan mereset rentetan.';

  @override
  String get routinesSaveChangesButton => 'Simpan Perubahan';

  @override
  String get routinesSaveRoutineButton => 'Simpan Rutinitas';

  @override
  String get routinesInsightsTopBar => 'Wawasan';

  @override
  String get routinesInsightsEmpty =>
      'Belum ada rutinitas. Wawasan Anda akan muncul di sini setelah Anda menambah dan menyelesaikan beberapa rutinitas.';

  @override
  String get routinesInsightsHeading => 'Wawasan Rutinitas';

  @override
  String get routinesStatActive => 'Rutinitas aktif';

  @override
  String get routinesStatTotalCompletions => 'Total penyelesaian';

  @override
  String get routinesStatLast30 => '30 hari terakhir';

  @override
  String get routinesStatConsistency => 'Konsistensi';

  @override
  String get routinesInsightMostConsistent => 'Paling konsisten';

  @override
  String get routinesInsightStrongestWeekday => 'Hari terkuat Anda';

  @override
  String get routinesModuleBreakdownLabel => 'RINCIAN MODUL';

  @override
  String get routinesHealthSectionLabel => 'KESEHATAN';

  @override
  String get routinesHealthSyncDescription =>
      'Membaca data langkah, tidur, dan latihan dari Apple Health / Health Connect serta menyelesaikan rutinitas yang cocok secara otomatis. Izin diminta di perangkat.';

  @override
  String get routinesHealthSyncFailed =>
      'Tidak dapat membaca data kesehatan — izin diperlukan di perangkat.';

  @override
  String get routinesHealthSyncNoMatch =>
      'Tidak ditemukan data kesehatan yang cocok untuk menyelesaikan rutinitas.';

  @override
  String get routinesHealthSyncBusy => 'Menyinkronkan…';

  @override
  String get routinesHealthSyncButton => 'Sinkronkan dengan data kesehatan';

  @override
  String get routinesValueCheckInEnterValue => 'Masukkan nilai hari ini';

  @override
  String get routinesValueCheckInValueHint => 'Nilai';

  @override
  String get routinesValueCheckInNoteHint => 'Catatan (opsional)';

  @override
  String get routinesValueCheckInInvalidNumber => 'Masukkan angka yang valid';

  @override
  String get routinesValueCheckInCancel => 'Batal';

  @override
  String get routinesSaveButton => 'Simpan';

  @override
  String get routinesTodaySectionLabel => 'RUTINITAS SAYA';

  @override
  String get routinesTodaySeeAll => 'Lihat semua';

  @override
  String get routinesTodayEmptyTitle => 'Anda belum memiliki rutinitas';

  @override
  String get routinesTodayEmptySubtitle =>
      'Pilih dari pustaka templat atau buat rutinitas sendiri';

  @override
  String get routinesTodayGentleStreakTooltip => 'Rentetan fleksibel';

  @override
  String get routinesTodayCompleteTooltip => 'Selesai';

  @override
  String get routinesMonthJan => 'Jan';

  @override
  String get routinesMonthFeb => 'Feb';

  @override
  String get routinesMonthMar => 'Mar';

  @override
  String get routinesMonthApr => 'Apr';

  @override
  String get routinesMonthMay => 'Mei';

  @override
  String get routinesMonthJun => 'Jun';

  @override
  String get routinesMonthJul => 'Jul';

  @override
  String get routinesMonthAug => 'Agu';

  @override
  String get routinesMonthSep => 'Sep';

  @override
  String get routinesMonthOct => 'Okt';

  @override
  String get routinesMonthNov => 'Nov';

  @override
  String get routinesMonthDec => 'Des';

  @override
  String get settingsTopBarTitle => 'Pengaturan';

  @override
  String get settingsHeroTitle => 'Saya.';

  @override
  String get settingsSectionProfile => 'PROFIL';

  @override
  String get settingsRowIdentityTitle => 'Identitas Anda';

  @override
  String get settingsRowIdentitySub => 'Biometrik, target, waktu tidur';

  @override
  String get settingsRowArchivedCategoriesTitle => 'Kategori diarsipkan';

  @override
  String get settingsRowArchivedCategoriesSub =>
      'Lihat dan pulihkan yang Anda arsipkan';

  @override
  String get settingsRowMentorPersonaTitle => 'Persona Mentor';

  @override
  String get settingsRowMentorPersonaSub => 'Pilih nada bimbingan AI';

  @override
  String get settingsRowAiMemoryTitle => 'Memori AI';

  @override
  String get settingsRowAiMemorySub => 'Fakta tentang Anda yang diingat AI';

  @override
  String get settingsRowRoutinesTitle => 'Rutinitas saya';

  @override
  String get settingsRowRoutinesSub =>
      'Lihat, selesaikan, dan edit rutinitas aktif';

  @override
  String get settingsRowInsightsTitle => 'Wawasan';

  @override
  String get settingsRowInsightsSub =>
      'Konsistensi, rutinitas paling stabil, rincian modul';

  @override
  String get settingsRowBrainSetupTitle => 'Penyiapan Otak';

  @override
  String get settingsRowBrainSetupSub =>
      'Isi awal Otak dengan profil kesehatan + diri saat ini/impian + target';

  @override
  String get settingsRowBrainInsightsTitle => 'Wawasan Otak';

  @override
  String get settingsRowBrainInsightsSub =>
      'Pola lintas bidang + ajukan pertanyaan pribadi kepada Otak';

  @override
  String get settingsRowZReportTitle => 'Laporan Z (Harian)';

  @override
  String get settingsRowZReportSub =>
      'Catat hari Anda ke dalam Otak setiap malam melalui suara atau teks';

  @override
  String get settingsRowBrainSettingsTitle => 'Pengaturan Otak';

  @override
  String get settingsRowBrainSettingsSub => 'Privasi + reset Otak';

  @override
  String get settingsRowProgramsTitle => 'Program';

  @override
  String get settingsRowProgramsSub =>
      'Program beberapa hari — reset pagi 21 hari, dan lainnya.';

  @override
  String get settingsSectionFinance => 'KEUANGAN';

  @override
  String get settingsRowCategoryRulesTitle => 'Aturan kategori otomatis';

  @override
  String get settingsRowCategoryRulesSub => 'Penjual → penetapan kategori';

  @override
  String get settingsRowSubscriptionsTitle => 'Langganan';

  @override
  String get settingsRowSubscriptionsSub =>
      'Lacak langganan aktif + tidak digunakan';

  @override
  String get settingsSectionAccount => 'AKUN';

  @override
  String get settingsRowSignInTitle => 'Masuk / Daftar';

  @override
  String get settingsRowSignInSub => 'Untuk sinkronisasi cloud';

  @override
  String get settingsRowSignOutTitle => 'Keluar';

  @override
  String get settingsRowSignOutSub =>
      'Sinkronisasi cloud berhenti di perangkat ini';

  @override
  String get settingsSignOutDialogTitle => 'Keluar?';

  @override
  String get settingsSignOutDialogBody =>
      'Data lokal Anda tetap di perangkat ini. Sinkronisasi cloud dijeda sampai Anda masuk lagi.';

  @override
  String get settingsSignedOutSnack => 'Berhasil keluar.';

  @override
  String get settingsSignedOutRemoteUnconfirmedSnack =>
      'Berhasil keluar di perangkat ini. Kami tidak dapat memastikan pencabutan sesi server.';

  @override
  String get settingsSignOutProviderBlockedSnack =>
      'Kredensial penyedia tidak dapat dihapus. Coba keluar lagi.';

  @override
  String get settingsRowPlansTitle => 'Paket / Tingkatkan';

  @override
  String get settingsRowPlansSub => 'Gratis / Premium — pilihan toko aplikasi';

  @override
  String get settingsSectionData => 'DATA';

  @override
  String get settingsRowCategoriesTitle => 'Kategori';

  @override
  String get settingsRowCategoriesSub =>
      'Kategori pelacakan aktif + diarsipkan';

  @override
  String get settingsRowTrackersTitle => 'Pengukuran khusus';

  @override
  String get settingsRowTrackersSub =>
      'Lacak apa saja dengan metrik harian Anda sendiri';

  @override
  String get settingsRowTemplateLibraryTitle => 'Pustaka templat';

  @override
  String get settingsRowTemplateLibrarySub =>
      '60+ rencana siap pakai · latihan, nutrisi, keuangan, kebiasaan';

  @override
  String get settingsRowSyncNowTitle => 'Sinkronkan sekarang';

  @override
  String get settingsRowSyncNowSub => 'Sinkronisasi manual dengan cloud';

  @override
  String get settingsSyncStartedSnack => 'Sinkronisasi dimulai.';

  @override
  String get settingsSyncDoneSnack =>
      'Sinkronisasi selesai — data Anda sudah terbaru.';

  @override
  String get settingsSyncHeldSub =>
      'Beberapa data ditahan — ketuk untuk meninjau';

  @override
  String get settingsSyncHeldDialogTitle => 'Data yang ditahan';

  @override
  String get settingsSyncHeldDialogBody =>
      'Perangkat ini offline lebih dari 30 hari, sehingga beberapa data yang sudah tidak ada di server tidak diunggah — mungkin perangkat lain menghapusnya. Sinkron ulang menyimpan cadangan di perangkat ini terlebih dahulu, lalu memuat kondisi lengkap dari server (server yang berlaku, data yang dihapus tetap terhapus), dan mengirim ulang perubahan Anda yang belum terkirim. Perubahan pada data yang dihapus di tempat lain dibuang.';

  @override
  String get settingsSyncResyncAction => 'Sinkron ulang';

  @override
  String settingsSyncResyncDone(int requeued, int discarded) {
    String _temp0 = intl.Intl.pluralLogic(
      requeued,
      locale: localeName,
      other: '$requeued',
      one: '$requeued',
    );
    String _temp1 = intl.Intl.pluralLogic(
      discarded,
      locale: localeName,
      other: '$discarded',
      one: '$discarded',
    );
    return 'Sinkron ulang selesai: $_temp0 perubahan dikirim ulang, $_temp1 dibuang karena datanya dihapus di tempat lain. Cadangan tetap ada di perangkat ini.';
  }

  @override
  String get syncBackupsTitle => 'Cadangan sinkronisasi';

  @override
  String get syncBackupsIntro =>
      'Sebelum setiap sinkronisasi ulang, perubahan yang belum terkirim dan catatan yang ditahan disimpan di perangkat ini. Pemulihan menulisnya kembali dan mengirimnya lagi; cadangan tetap ada.';

  @override
  String get syncBackupsEmpty =>
      'Belum ada cadangan. Satu akan muncul di sini saat pertama kali sinkronisasi ulang.';

  @override
  String syncBackupsRunTitle(String when, int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count',
      one: '$count',
    );
    return '$when · $_temp0 catatan';
  }

  @override
  String syncBackupsMore(Object count) {
    return '+$count lagi';
  }

  @override
  String get syncBackupsRestoreAction => 'Pulihkan';

  @override
  String syncBackupsRestored(int restored, int skipped) {
    String _temp0 = intl.Intl.pluralLogic(
      restored,
      locale: localeName,
      other: '$restored',
      one: '$restored',
    );
    String _temp1 = intl.Intl.pluralLogic(
      skipped,
      locale: localeName,
      other: '$skipped',
      one: '$skipped',
    );
    return '$_temp0 catatan dipulihkan, $_temp1 dilewati (dihapus permanen atau pengukurannya tidak ada).';
  }

  @override
  String get syncBackupsConfirmBody =>
      'Pemulihan menimpa versi saat ini dari catatan ini di perangkat ini dan, setelah sinkronisasi, di perangkat Anda yang lain. Lanjutkan?';

  @override
  String get settingsSyncBackupsRowTitle => 'Cadangan sinkronisasi';

  @override
  String get settingsSyncBackupsRowSub =>
      'Catatan yang disimpan sebelum sinkronisasi ulang';

  @override
  String get settingsSyncQuotaSnack =>
      'Penyimpanan cloud penuh. Catatan baru dan perubahan yang lebih panjang hanya tersimpan di perangkat ini. Untuk memberi ruang, hapus kategori secara permanen di Pusat Arsip. Perubahan dari perangkat Anda yang lain tetap masuk.';

  @override
  String get settingsSyncTooLargeSnack =>
      'Satu catatan terlalu besar untuk disinkronkan. Catatan itu tetap di perangkat ini dan tidak menghambat yang lain.';

  @override
  String get settingsSyncQuotaRowSub =>
      'Penyimpanan cloud penuh: catatan baru tetap di perangkat ini';

  @override
  String get settingsSyncPausedSub =>
      'Sinkronisasi sedang dijeda dari pihak kami. Data Anda aman di perangkat ini';

  @override
  String get settingsSyncPausedSnack =>
      'Sinkronisasi sedang dijeda dari pihak kami untuk sementara. Data Anda aman di perangkat ini dan tidak ada yang hilang. Nanti akan berlanjut dengan sendirinya.';

  @override
  String get syncReviewTitle => 'Diubah di dua perangkat';

  @override
  String syncReviewRowSub(int count) {
    return 'Perlu dilihat: $count';
  }

  @override
  String get syncReviewIntro =>
      'Dua perangkat Anda mengubah catatan yang sama, atau perangkat ini tidak dapat membaca versinya sendiri. Versi yang berlaku ada di urutan pertama. Versi lainnya tetap di sini dan dihapus 30 hari setelah Anda melihatnya.';

  @override
  String get syncReviewClock =>
      'Jam perangkat menentukan mana yang lebih baru. Jika salah satunya keliru, versi yang salah bisa berlaku.';

  @override
  String get syncReviewSeenBefore => 'Sudah dilihat';

  @override
  String get syncReviewMore =>
      'Kedua versi juga berbeda dalam hal yang tidak ditampilkan di sini, misalnya ikon, warna, atau frekuensi.';

  @override
  String get syncReviewEmpty => 'Tidak ada yang perlu dilihat.';

  @override
  String get syncReviewCounts => 'Versi ini berlaku';

  @override
  String get syncReviewOther => 'Versi ini tidak berlaku';

  @override
  String get syncReviewThisDevice => 'Perangkat ini';

  @override
  String get syncReviewOtherDevice => 'Perangkat lain';

  @override
  String get syncReviewDeleted => 'Dihapus';

  @override
  String get syncReviewSeen => 'Sudah saya lihat';

  @override
  String syncReviewDropped(int count) {
    return 'Versi lama yang hilang karena daftar penuh: $count';
  }

  @override
  String syncRefusedUpdateApp(int count) {
    return 'Disimpan oleh versi LifeOS yang lebih baru: $count. Perbarui aplikasi untuk melihatnya.';
  }

  @override
  String syncRefusedTryAgain(int count) {
    return 'Tidak dapat dibaca: $count. Tetap ada di server; kami akan mencoba lagi.';
  }

  @override
  String get syncRefusedNotYours => 'Catatan dari akun lain tidak ditampilkan.';

  @override
  String get syncUpdateAppSnack =>
      'Sinkronisasi selesai. Beberapa catatan memerlukan versi LifeOS yang lebih baru: perbarui aplikasi.';

  @override
  String get settingsRowExportTitle => 'Ekspor';

  @override
  String get settingsRowExportSub => 'Unduh JSON / CSV';

  @override
  String get settingsRowDoctorReportTitle => 'Laporan dokter (PDF)';

  @override
  String get settingsRowDoctorReportSub =>
      'Bagikan ringkasan data kesehatan Anda yang jelas';

  @override
  String get doctorReportPeriodTitle => 'Periode laporan';

  @override
  String get doctorReportPeriod7 => '7 hari terakhir';

  @override
  String get doctorReportPeriod30 => '30 hari terakhir';

  @override
  String get doctorReportPeriod90 => '90 hari terakhir';

  @override
  String get doctorReportNote =>
      'PDF dibuat dalam bahasa Inggris agar mudah dibagikan dengan tenaga medis. Tidak ada yang meninggalkan perangkat kecuali Anda memilih untuk membagikannya.';

  @override
  String get doctorReportGenerate => 'Buat & bagikan';

  @override
  String get settingsRowBackupTitle => 'Cadangan';

  @override
  String get settingsRowBackupSub => 'Cadangan lokal sebagian';

  @override
  String get settingsRowArchiveTitle => 'Arsip';

  @override
  String get settingsRowArchiveSub => 'Semua laporan bulanan';

  @override
  String get settingsSectionDiagnostics => 'DIAGNOSTIK';

  @override
  String get settingsRowDiagnosticsTitle => 'Diagnostik';

  @override
  String get settingsRowDiagnosticsSub => 'Log aplikasi, laporan kerusakan';

  @override
  String get settingsRowHealthLogsTitle => 'Log aplikasi';

  @override
  String get settingsRowHealthLogsSub => 'Log teknis aplikasi terperinci';

  @override
  String get settingsRowPrivacyTitle => 'Privasi';

  @override
  String get settingsRowPrivacySub =>
      'Kontrol data dan laporan kerusakan opsional';

  @override
  String get settingsRowPrivacyPolicyTitle => 'Kebijakan privasi';

  @override
  String get settingsRowPrivacyPolicySub => 'Penggunaan data, GDPR, KVKK';

  @override
  String get settingsRowTermsTitle => 'Ketentuan penggunaan';

  @override
  String get settingsRowTermsSub => 'Ketentuan layanan, aturan langganan';

  @override
  String get settingsSectionAccountActions => 'TINDAKAN AKUN';

  @override
  String get settingsRowDeleteAccountTitle => 'Hapus akun saya secara permanen';

  @override
  String get settingsRowDeleteAccountSub =>
      'Meminta penghapusan daring dan menghapus data akun ini di perangkat ini.';

  @override
  String get settingsAppFooter =>
      'LifeOS · Sistem operasi kehidupan pribadi yang mengutamakan penggunaan luring.';

  @override
  String get settingsDeleteDialogTitle => 'Hapus akun';

  @override
  String get settingsDeleteConfirmWord => 'DELETE';

  @override
  String get settingsDeleteDialogIntro =>
      'Jika Anda menghapus akun, berikut yang terjadi:';

  @override
  String get settingsDeleteDialogBulletData =>
      '• Aplikasi meminta server kami menghapus akun online dan catatan yang disinkronkan. Hanya setelah server mengonfirmasi penghapusan, aplikasi menghapus data akun ini di perangkat ini; area tamu dan akun lain di ponsel ini tetap ada. Jika tidak ada orang lain yang punya data di ponsel, semua isinya dihapus dan aplikasi mulai lagi dari penyiapan. Jika aplikasi tidak dapat memeriksanya, aplikasi hanya menghapus data akun ini. File dari versi aplikasi lama yang bukan milik akun mana pun tetap ada selama orang lain masih memakai ponsel. Jika penghapusan gagal atau tidak dapat dikonfirmasi, tidak ada catatan di perangkat ini yang dihapus (kunci yang Anda masukkan sendiri untuk layanan data luar dihapus lebih dulu); Anda akan melihat apa yang masih ada dan dapat mencoba lagi.';

  @override
  String get settingsDeleteDialogBulletSubscription =>
      '• Jika Anda memiliki langganan aktif, Anda juga harus membatalkannya secara terpisah di App Store/Play.';

  @override
  String get settingsDeleteDialogBulletIrreversible =>
      '• Tindakan ini tidak dapat dibatalkan.';

  @override
  String get settingsDeleteConfirmPrompt =>
      'Untuk mengonfirmasi, ketik \"DELETE\" di bawah:';

  @override
  String get settingsCancelButton => 'Batal';

  @override
  String get settingsDeleteAccountButton => 'Hapus akun saya';

  @override
  String get settingsRemoteDeletionUnconfirmedTitle =>
      'Penghapusan akun daring belum dikonfirmasi';

  @override
  String get settingsRemoteDeletionUnconfirmedBody =>
      'Data di perangkat ini telah dihapus. Kami tidak dapat memastikan penghapusan akun daring dan data cloud Anda; data itu mungkin masih ada. Masuk lagi untuk meminta penghapusan, atau hubungi dukungan melalui rincian di kebijakan privasi.';

  @override
  String get settingsAccountDeletedSnack =>
      'Akun Anda telah dihapus. Sedang keluar...';

  @override
  String settingsAccountDeleteFailedSnack(Object error) {
    return 'Tidak dapat menghapus akun: $error';
  }

  @override
  String get settingsDialogDismissButton => 'Tutup';

  @override
  String get settingsDialogConfirmButton => 'OK';

  @override
  String get settingsDomainFinance => 'Keuangan';

  @override
  String get settingsDomainLife => 'Kehidupan';

  @override
  String get settingsDomainHealth => 'Kesehatan';

  @override
  String get settingsDomainVehicle => 'Kendaraan';

  @override
  String get settingsDomainCalendar => 'Kalender';

  @override
  String get settingsDomainEducation => 'Pendidikan';

  @override
  String get settingsMemoryHero => 'Yang diingat AI.';

  @override
  String settingsMemoryFactsCount(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count',
      one: '$count',
    );
    return '$_temp0 FAKTA DISIMPAN';
  }

  @override
  String get settingsMemoryComposerHint => 'Tambahkan fakta baru...';

  @override
  String get settingsMemorySaveUnconfirmed =>
      'Kami tidak dapat memastikan penyimpanan. Masukan Anda belum kami hapus.';

  @override
  String get settingsMemoryDeleteUnconfirmed =>
      'Kami tidak dapat memastikan penghapusan.';

  @override
  String get settingsMemoryAddPreviewNoAi =>
      'Saya akan menyimpannya sesuai tulisan Anda, tanpa kategori.';

  @override
  String settingsMemoryFilterAll(Object count) {
    return 'Semua · $count';
  }

  @override
  String settingsMemoryFilterHealth(Object count) {
    return 'Kesehatan · $count';
  }

  @override
  String settingsMemoryFilterFinance(Object count) {
    return 'Keuangan · $count';
  }

  @override
  String settingsMemoryFilterEducation(Object count) {
    return 'Pendidikan · $count';
  }

  @override
  String settingsMemoryFilterLife(Object count) {
    return 'Kehidupan · $count';
  }

  @override
  String settingsMemoryFilterVehicle(Object count) {
    return 'Kendaraan · $count';
  }

  @override
  String get settingsMemoryFooter =>
      'Ini adalah catatan tersimpan Anda. Anda dapat menambah atau menghapusnya di sini.';

  @override
  String get settingsMemoryCategoriesTitle => 'Yang boleh dipelajari memori';

  @override
  String get settingsMemoryCategoriesSub =>
      'Dipelajari dari catatan yang Anda konfirmasi. Mematikan kategori menghapus yang dipelajari darinya.';

  @override
  String get settingsMemoryCategoryRelationships => 'Hubungan';

  @override
  String get settingsMemoryLearning => 'Belajar dari catatan saya';

  @override
  String get settingsMemoryCategoryUnanswered =>
      'Belum dijawab: tidak ada yang dipelajari dari sini sampai Anda menyalakannya.';

  @override
  String get settingsMemoryReset => 'Atur ulang memori';

  @override
  String get settingsMemoryResetConfirm =>
      'Lupakan semua isi memori? Pola yang dipelajari tidak akan kembali sendiri.';

  @override
  String get settingsMemoryDerivedMeta =>
      'Dipelajari dari catatan Anda · dihapus jika catatan itu dihapus';

  @override
  String get mentorNoticeTitle => 'Mentor Anda';

  @override
  String get mentorNoticeBody =>
      'Ada pengamatan dari catatan Anda. Buka aplikasi dan lihat di “Wawasan”.';

  @override
  String get settingsMentorNoticeTitle => 'Pemberitahuan mentor';

  @override
  String get settingsMentorNoticeSub =>
      'Catatan singkat saat ada pengamatan dari catatan yang Anda konfirmasi. Pengamatan dan sumbernya Anda baca di aplikasi. Tidak dikirim jika tidak ada dasarnya. Jika Anda memilih “Harian” dan punya pengingat rutinitas, catatan ini ikut di dalamnya, bukan terpisah.';

  @override
  String get settingsMentorNoticeDaily => 'Harian';

  @override
  String get settingsMentorNoticeWeekly => 'Mingguan';

  @override
  String get settingsMentorNoticeOff => 'Mati';

  @override
  String get mentorAskSectionLabel => 'TANYA CATATAN ANDA';

  @override
  String get mentorAskHelper =>
      'Jawaban hanya dari catatan yang Anda konfirmasi, dengan sumber di bawahnya. Berfungsi offline.';

  @override
  String get mentorAskHint => 'mis. bagaimana tidur saya?';

  @override
  String get mentorAskButton => 'Tanya';

  @override
  String mentorAnswerMetric(
    String label,
    String recent,
    int recentDays,
    String baseline,
    int baselineDays,
  ) {
    String _temp0 = intl.Intl.pluralLogic(
      recentDays,
      locale: localeName,
      other: '$recentDays',
      one: '$recentDays',
    );
    String _temp1 = intl.Intl.pluralLogic(
      baselineDays,
      locale: localeName,
      other: '$baselineDays',
      one: '$baselineDays',
    );
    return '$label: rata-rata $recent dalam 7 hari terakhir ($_temp0 hari), $baseline dalam 30 hari sebelumnya ($_temp1 hari).';
  }

  @override
  String mentorAnswerMetricRecentOnly(
    String label,
    String recent,
    int recentDays,
  ) {
    String _temp0 = intl.Intl.pluralLogic(
      recentDays,
      locale: localeName,
      other: '$recentDays',
      one: '$recentDays',
    );
    return '$label: rata-rata $recent dalam 7 hari terakhir ($_temp0 hari); tidak ada data sebelumnya untuk dibandingkan.';
  }

  @override
  String mentorAnswerMetricBaselineOnly(
    String label,
    String baseline,
    int baselineDays,
  ) {
    String _temp0 = intl.Intl.pluralLogic(
      baselineDays,
      locale: localeName,
      other: '$baselineDays',
      one: '$baselineDays',
    );
    return '$label: tidak ada catatan dalam 7 hari terakhir; rata-rata $baseline dalam 30 hari sebelumnya ($_temp0 hari).';
  }

  @override
  String mentorAnswerMetricStale(String label) {
    return '$label: tidak ada catatan dalam 37 hari terakhir.';
  }

  @override
  String mentorAnswerSource(int days) {
    String _temp0 = intl.Intl.pluralLogic(
      days,
      locale: localeName,
      other: '$days',
      one: '$days',
    );
    return 'Sumber: $_temp0 hari catatan Anda. Pola bukan sebab.';
  }

  @override
  String mentorAnswerNotUnderstood(String list) {
    return 'Pertanyaan ini tidak dapat saya hubungkan dengan catatan Anda. Anda punya catatan untuk: $list.';
  }

  @override
  String get mentorAnswerNoRecords => 'Belum ada catatan untuk menjawab.';

  @override
  String get peopleSuggestLabel => 'Tautkan ke kartu orang (opsional)';

  @override
  String get peopleTitle => 'Orang';

  @override
  String get peopleSettingsSub => 'Kartu orang, hanya di perangkat ini';

  @override
  String get peopleIntro =>
      'Saat Anda menulis tentang seseorang, Anda dapat menautkannya ke kartu di layar konfirmasi. Kartu tetap di perangkat ini dan tidak pernah dikirim.';

  @override
  String get peopleEmpty => 'Belum ada kartu orang.';

  @override
  String get peopleOff =>
      'Hubungan dimatikan di pengaturan memori, jadi kartu orang disembunyikan dan tidak ada nama yang disarankan.';

  @override
  String peopleMentionCount(int count) {
    return 'Disebut: $count';
  }

  @override
  String peopleLastSeen(String date) {
    return 'Terakhir: $date';
  }

  @override
  String get peopleDeleteTitle => 'Hapus kartu ini?';

  @override
  String get peopleDeleteBody =>
      'Kartu dan tautannya dihapus. Catatan Anda tetap ada.';

  @override
  String get relatedRecordsTitle => 'Catatan terkait';

  @override
  String onThisDayTitle(String date) {
    return 'SETAHUN LALU HARI INI · $date';
  }

  @override
  String get onThisDaySource => 'Sumber: catatan terkonfirmasi dari hari itu.';

  @override
  String get onThisDayShowFeelings => 'Tampilkan perasaan saya hari itu';

  @override
  String memoryAddedLine(String sentence) {
    return 'Ditambahkan ke memori: $sentence';
  }

  @override
  String get memoryAddedUndo => 'Urungkan';

  @override
  String memoryProposalLine(String sentence) {
    return 'Simpan di memori? $sentence';
  }

  @override
  String get memoryProposalKeep => 'Simpan';

  @override
  String get memoryProposalNo => 'Tidak';

  @override
  String get memoryFactPending =>
      'Diusulkan, belum di memori sampai Anda menyimpannya';

  @override
  String get memoryFactUnsupported =>
      'Angka tidak lagi mendukung ini · tidak dipakai';

  @override
  String get memoryFactKept =>
      'Dipelajari dari catatan Anda · ada di memori, bisa dihapus di sini';

  @override
  String get memoryChatKnowsNothing =>
      'Saya belum mempelajari apa pun tentang Anda.';

  @override
  String get memoryChatKnows => 'Ini yang saya ketahui tentang Anda:';

  @override
  String memoryChatForgetAsk(String fact) {
    return 'Lupakan ini? “$fact”';
  }

  @override
  String memoryChatCorrectAsk(String fact, String words) {
    return 'Ubah “$fact” menjadi “$words”?';
  }

  @override
  String get memoryChatChoose => 'Beberapa hal cocok. Yang mana maksud Anda?';

  @override
  String get memoryChatDone => 'Selesai. Perubahannya tampil di layar memori.';

  @override
  String get memoryChatNotFound =>
      'Tidak ada yang saya ketahui yang cocok dengan kata-kata ini. Tidak ada yang berubah.';

  @override
  String get memoryChatFailed =>
      'Tidak dapat disimpan. Tidak ada yang berubah.';

  @override
  String get memoryChatUnchanged => 'Baik, tidak ada yang berubah.';

  @override
  String get memoryChatForget => 'Lupakan';

  @override
  String get memoryChatChange => 'Ubah';

  @override
  String get settingsMentorSaveButton => 'Pilih gaya';

  @override
  String get settingsMentorSectionLabel => 'PERSONA MENTOR';

  @override
  String get settingsMentorIntroQuote =>
      'Pilih nada. Contoh di bawah menunjukkan setiap gaya.';

  @override
  String get settingsMentorPersonaCalmName => 'Pelatih Tenang';

  @override
  String get settingsMentorPersonaToughName => 'Pelatih Tegas';

  @override
  String get settingsMentorPersonaStoicName => 'Bijak Stoa';

  @override
  String get settingsMentorFooter =>
      'Ketuk gaya untuk memilihnya. Anda dapat mengubah pilihan di sini.';

  @override
  String get settingsProfileAppBarTitle => 'Profil';

  @override
  String get settingsProfileSectionPersonal => 'Informasi Pribadi';

  @override
  String get settingsProfileFieldFullName => 'Nama Lengkap';

  @override
  String get settingsProfileFieldEmail => 'Email';

  @override
  String get settingsProfileFieldBirthDate => 'Tanggal Lahir';

  @override
  String get settingsProfileFieldGender => 'Jenis Kelamin';

  @override
  String get settingsProfileFieldHeight => 'Tinggi Badan (cm)';

  @override
  String get settingsProfileFieldWeight => 'Berat badan (kg)';

  @override
  String get settingsProfileGenderMale => 'Laki-laki';

  @override
  String get settingsProfileGenderFemale => 'Perempuan';

  @override
  String get settingsProfileGenderOther => 'Lainnya';

  @override
  String get settingsProfileFieldBloodType => 'Golongan Darah';

  @override
  String get settingsProfileFieldChronicDiseases => 'Kondisi Kronis';

  @override
  String get settingsProfileFieldAllergies => 'Alergi';

  @override
  String get settingsProfileAllergiesHint => 'Pisahkan dengan koma';

  @override
  String get settingsProfileSectionGoals => 'Target';

  @override
  String get settingsProfileGoalDailyCalories => 'Kalori Harian';

  @override
  String get settingsProfileGoalDailyWater => 'Air Harian';

  @override
  String get settingsProfileGoalSleep => 'Target Tidur';

  @override
  String get settingsProfileGoalWeeklyExercise => 'Olahraga Mingguan';

  @override
  String get settingsProfileGoalMonthlySavings => 'Tabungan Bulanan';

  @override
  String get settingsProfileGoalYearlyReading => 'Bacaan Tahunan';

  @override
  String get settingsProfileUnitHours => 'jam';

  @override
  String get settingsProfileUnitDays => 'hari';

  @override
  String get settingsProfileUnitBooks => 'buku';

  @override
  String get settingsProfileSectionPreferences => 'Preferensi';

  @override
  String get settingsProfileFieldLanguage => 'Bahasa';

  @override
  String get settingsProfileFieldTheme => 'Tema';

  @override
  String get settingsProfileUpdateButton => 'Perbarui Profil';

  @override
  String get settingsProfileUpdatedSnack => 'Profil diperbarui';

  @override
  String get todayDomainFinance => 'Keuangan';

  @override
  String get todayDomainEducation => 'Pendidikan';

  @override
  String get todayDomainLife => 'Kehidupan';

  @override
  String get todayDomainVehicle => 'Kendaraan';

  @override
  String get todayGreetingMorning => 'Selamat pagi';

  @override
  String get todayGreetingAfternoon => 'Selamat siang';

  @override
  String get todayGreetingEvening => 'Selamat sore';

  @override
  String get todayGreetingNight => 'Selamat malam';

  @override
  String todayStreakDays(int days) {
    String _temp0 = intl.Intl.pluralLogic(
      days,
      locale: localeName,
      other: '$days',
      one: '$days',
    );
    return '$_temp0 hari';
  }

  @override
  String get todaySectionQuickAdd => 'TAMBAH CEPAT';

  @override
  String get todayQuickChipWeight => '+ berat badan';

  @override
  String get todayQuickChipMeal => '+ makanan';

  @override
  String get todayQuickChipTransaction => '+ transaksi';

  @override
  String get todayQuickChipPomodoro => '+ pomodoro';

  @override
  String get todayQuickChipMood => '+ suasana hati';

  @override
  String get todayQuickChipKm => '+ km';

  @override
  String get todaySectionJournal => 'JURNAL';

  @override
  String get todayJournalHint => 'Apa yang Anda pikirkan hari ini?';

  @override
  String get todayJournalSave => 'Simpan →';

  @override
  String get todayJournalDefaultTitle => 'Jurnal';

  @override
  String get todayMonthJanuary => 'Januari';

  @override
  String get todayMonthFebruary => 'Februari';

  @override
  String get todayMonthMarch => 'Maret';

  @override
  String get todayMonthApril => 'April';

  @override
  String get todayMonthMay => 'Mei';

  @override
  String get todayMonthJune => 'Juni';

  @override
  String get todayMonthJuly => 'Juli';

  @override
  String get todayMonthAugust => 'Agustus';

  @override
  String get todayMonthSeptember => 'September';

  @override
  String get todayMonthOctober => 'Oktober';

  @override
  String get todayMonthNovember => 'November';

  @override
  String get todayMonthDecember => 'Desember';

  @override
  String get todayWeekdayMonday => 'Senin';

  @override
  String get todayWeekdayTuesday => 'Selasa';

  @override
  String get todayWeekdayWednesday => 'Rabu';

  @override
  String get todayWeekdayThursday => 'Kamis';

  @override
  String get todayWeekdayFriday => 'Jumat';

  @override
  String get todayWeekdaySaturday => 'Sabtu';

  @override
  String get todayWeekdaySunday => 'Minggu';

  @override
  String get todayWeekdayShortMon => 'Sen';

  @override
  String get todayWeekdayShortTue => 'Sel';

  @override
  String get todayWeekdayShortWed => 'Rab';

  @override
  String get todayWeekdayShortThu => 'Kam';

  @override
  String get todayWeekdayShortFri => 'Jum';

  @override
  String get todayWeekdayShortSat => 'Sab';

  @override
  String get todayWeekdayShortSun => 'Min';

  @override
  String get todayTabToday => 'Hari Ini';

  @override
  String get todayTabAreas => 'Jelajahi';

  @override
  String discoverAreaCount(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count',
      one: '$count',
    );
    return '$_temp0 bidang';
  }

  @override
  String get discoverAskInChat => 'Tanya di obrolan';

  @override
  String get discoverNotMedical => 'Ini bukan saran medis.';

  @override
  String get discoverNotInvestment => 'Bukan saran investasi.';

  @override
  String get discoverLensesTitle => 'Lensa Jelajahi';

  @override
  String get discoverLensEducationWorkTitle => 'Pendidikan & Kerja';

  @override
  String get discoverLensLifeQuestion => 'Target, rutinitas, tanggal penting';

  @override
  String get discoverLensFinanceQuestion =>
      'Ke mana uang Anda pergi dalam 30 hari ke depan?';

  @override
  String get discoverLensHealthQuestion =>
      'Hanya sinyal kesehatan yang Anda aktifkan';

  @override
  String get discoverLensEducationWorkQuestion =>
      'Rencana fokus dan belajar Anda';

  @override
  String get discoverLensAssetsQuestion => 'Garansi, polis, dan perawatan';

  @override
  String get todayTabInsights => 'Wawasan';

  @override
  String get todayTabMe => 'Saya';

  @override
  String get todayHowComputedHeader => 'CARA PERHITUNGAN';

  @override
  String get todaySleepTitle => 'Tidur';

  @override
  String get todaySleepManualEntryHeader => 'ENTRI TIDUR MANUAL';

  @override
  String get todaySleepBedtime => 'Waktu tidur';

  @override
  String get todaySleepWaketime => 'Waktu bangun';

  @override
  String get todaySleepSol => 'Waktu hingga tertidur (SOL)';

  @override
  String get todaySleepWaso => 'Terjaga malam hari (WASO)';

  @override
  String todayMinutesShort(Object count) {
    return '$count menit';
  }

  @override
  String get todaySleepSave => 'Simpan data tidur';

  @override
  String get todaySaved => 'Disimpan';

  @override
  String get todaySectionLast7Days => '7 HARI TERAKHIR';

  @override
  String get todayStressTitle => 'Stres';

  @override
  String get todayStressFactorBreakdownHeader => 'RINCIAN FAKTOR';

  @override
  String get todayStressManualInputsHeader => 'MASUKAN MANUAL (OPSIONAL)';

  @override
  String get todayStressInputRmssd => 'HRV RMSSD (ms)';

  @override
  String get todayStressInputRestingHr => 'Detak jantung istirahat (bpm)';

  @override
  String get todayStressInputNasaTlx => 'NASA-TLX (0-100)';

  @override
  String get todayStressSave => 'Simpan skor stres';

  @override
  String get todayStressFactorDefaultSuffix => ' (default)';

  @override
  String get todayDietTitle => 'Nutrisi';

  @override
  String todayDietRemainingKcal(Object kcal) {
    return 'Sisa $kcal kkal';
  }

  @override
  String get todayDietCustomFoodHeader => 'TAMBAH MAKANAN KHUSUS';

  @override
  String get todayDietFoodNameHint => 'Nama makanan';

  @override
  String get todayAddButton => 'Tambah';

  @override
  String get todayHydrationGoalTitle => 'Target air harian';

  @override
  String get todayHydrationTitle => 'Hidrasi';

  @override
  String get todaySectionQuickAddShort => 'TAMBAH CEPAT';

  @override
  String get todayHydrationCustomMlHint => 'ml khusus';

  @override
  String get todayHydrationTodaysLogHeader => 'CATATAN HARI INI';

  @override
  String todayHydrationRecordCount(num count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count catatan',
      one: '1 catatan',
    );
    return '$_temp0';
  }

  @override
  String get todayHydrationEmpty => 'Belum ada catatan.';

  @override
  String get todayMedsTitle => 'Obat & Suplemen';

  @override
  String todayMedsTakenCount(Object taken, Object total) {
    return '$taken / $total Dikonsumsi';
  }

  @override
  String todayMedsRemainingCount(Object count) {
    return 'Sisa $count';
  }

  @override
  String get todayMedsGroupMeds => 'OBAT';

  @override
  String get todayMedsGroupSupplements => 'SUPLEMEN';

  @override
  String todayMedsMissingHeader(Object count) {
    return 'TERLEWAT HARI INI ($count)';
  }

  @override
  String get todayMedsTaken => 'Dikonsumsi';

  @override
  String get todayMedsTapToTake => 'Ketuk untuk mengonsumsi';

  @override
  String get todayMoodTitle => 'Pelacakan suasana hati';

  @override
  String get todayMoodEnergyLevel => 'Tingkat energi';

  @override
  String get todayMoodAnxietyLevel => 'Tingkat kecemasan';

  @override
  String get todayMoodEmotionsHeader => 'EMOSI';

  @override
  String get todayMoodStressTriggersHeader => 'PEMICU STRES';

  @override
  String get todayMoodGratitudeHeader => 'APA YANG ANDA SYUKURI HARI INI?';

  @override
  String get todayMoodGratitudeHint => 'Catatan syukur Anda...';

  @override
  String get todayMoodJournalNoteHeader => 'CATATAN JURNAL';

  @override
  String get todayMoodJournalNoteHint => 'Bagaimana hari Anda...';

  @override
  String get todayMoodSelectorHeader => 'BAGAIMANA PERASAAN ANDA HARI INI?';

  @override
  String get todayMoodLabelVeryBad => 'Sangat Buruk';

  @override
  String get todayMoodLabelBad => 'Buruk';

  @override
  String get todayMoodLabelNormal => 'Normal';

  @override
  String get todayMoodLabelGood => 'Baik';

  @override
  String get todayMoodLabelVeryGood => 'Sangat Baik';

  @override
  String get todayMoodSavedSnack => 'Suasana hati Anda disimpan';

  @override
  String get todaySaveButton => 'Simpan';

  @override
  String get todayCardioTitle => 'Kardio';

  @override
  String get todayCardioCustomMinutesHint => 'Menit khusus';

  @override
  String get todaySaveButtonAlt => 'Simpan';

  @override
  String get todayWorkoutTitle => 'Latihan Fisik';

  @override
  String get todayWorkoutRestDay => 'Hari istirahat — tanpa latihan.';

  @override
  String todayWorkoutSetsCompleted(Object done, int total) {
    String _temp0 = intl.Intl.pluralLogic(
      total,
      locale: localeName,
      other: '$total',
      one: '$total',
    );
    return '$done/$_temp0 set selesai';
  }

  @override
  String todayWorkoutSetLabel(Object number) {
    return 'Set $number';
  }

  @override
  String todayWorkoutRepsLabel(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count',
      one: '$count',
    );
    return '$_temp0 repetisi';
  }

  @override
  String get todayStretchTitle => 'Peregangan & Mobilitas';

  @override
  String get todayLifestyleTitle => 'Jurnal Gaya Hidup';

  @override
  String get todayLifestyleCaffeine => 'Kafein';

  @override
  String get todayLifestyleCaffeineSub => 'cangkir hari ini';

  @override
  String get todayLifestyleAlcohol => 'Alkohol';

  @override
  String get todayLifestyleAlcoholSub => 'unit hari ini';

  @override
  String get todayLifestyleScreenTime => 'Waktu Layar';

  @override
  String get todayLifestyleOutdoorTime => 'Waktu di Luar Ruangan';

  @override
  String get todayLifestyleSocial => 'Interaksi Sosial';

  @override
  String get todayLifestyleSocialSub => 'hubungan bermakna';

  @override
  String get todayLifestyleStressLevel => 'Tingkat Stres';

  @override
  String get todayLifestyleStressCalm => 'Tenang';

  @override
  String get todayLifestyleStressMax => 'Maks';

  @override
  String get todayLifestyleNotes => 'Catatan';

  @override
  String get todayLifestyleNotesHint => 'Hal penting hari ini...';

  @override
  String get todayLifestyleSave => 'Simpan jurnal';

  @override
  String get todayLifestyleSavedSnack => 'Jurnal gaya hidup disimpan';

  @override
  String authResetLinkSent(Object email) {
    return 'Jika ada akun yang memakai $email, tautan reset sedang dikirim.';
  }

  @override
  String categoriesValueWithUnit(Object unit) {
    return 'Nilai ($unit)';
  }

  @override
  String educationTrackerTitle(Object title) {
    return 'Pendidikan · $title';
  }

  @override
  String financeBudgetOverLimit(Object percent) {
    return '$percent% · batas terlampaui';
  }

  @override
  String lifeDashboardGoalsStreak(num habitCount, Object streak) {
    String _temp0 = intl.Intl.pluralLogic(
      habitCount,
      locale: localeName,
      other:
          '$habitCount kebiasaan aktif · rentetan $streak hari dengan catatan',
      one: '1 kebiasaan aktif · rentetan $streak hari dengan catatan',
    );
    return '$_temp0';
  }

  @override
  String lifeHabitsTodayCompleted(Object completed, Object total) {
    return '$completed/$total selesai hari ini';
  }

  @override
  String lifeQpWeeksLeft(int weeks) {
    String _temp0 = intl.Intl.pluralLogic(
      weeks,
      locale: localeName,
      other: '$weeks',
      one: '$weeks',
    );
    return 'Sisa $_temp0 minggu';
  }

  @override
  String lifeQpPriority(Object priority) {
    return 'Prioritas $priority';
  }

  @override
  String lifeQpDeleteGoalConfirm(Object title) {
    return 'Yakin ingin menghapus target \"$title\"?';
  }

  @override
  String lifeBreathingRhythmCycle(Object rhythm, Object cycle, Object total) {
    return '$rhythm · siklus $cycle/$total';
  }

  @override
  String lifeBreathingCyclesHeartbeat(Object cycle, Object total) {
    return 'Siklus $cycle/$total';
  }

  @override
  String lifeFreedomAgeQuote(Object age) {
    return '\"Dengan laju saat ini — yaitu DCA triwulanan, tabungan 38% — Anda bebas pada usia $age.\"';
  }

  @override
  String lifeFreedomYearsSwr(int years) {
    String _temp0 = intl.Intl.pluralLogic(
      years,
      locale: localeName,
      other: '$years',
      one: '$years',
    );
    return 'dalam $_temp0 tahun · tingkat penarikan aman 4%';
  }

  @override
  String lifeMeditationProgramStarted(Object title) {
    return 'Program $title dimulai';
  }

  @override
  String lifeProjectTitle(Object title) {
    return 'Kehidupan · $title';
  }

  @override
  String lifeVisionReadQuote(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count',
      one: '$count',
    );
    return '\"Anda menulisnya pada Desember 2025 dan membacanya 3 kali dalam 4 bulan terakhir. $_temp0 paragraf masih belum berubah.\"';
  }

  @override
  String lifeCenterTodayEntries(Object count) {
    return 'ENTRI HARI INI ($count)';
  }

  @override
  String logEditValueUnitRecords(Object value, Object unit, int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count',
      one: '$count',
    );
    return '$value $unit • $_temp0 catatan';
  }

  @override
  String logEditRecordsCount(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count',
      one: '$count',
    );
    return '$_temp0 catatan';
  }

  @override
  String logEditValueLabel(Object value, Object unit) {
    return 'Nilai: $value $unit';
  }

  @override
  String onboardingItemsCount(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count',
      one: '$count',
    );
    return '$_temp0 item';
  }

  @override
  String programsDurationDays(int days) {
    String _temp0 = intl.Intl.pluralLogic(
      days,
      locale: localeName,
      other: '$days',
      one: '$days',
    );
    return '$_temp0 hari';
  }

  @override
  String programsGraduationSummary(
    Object programName,
    Object completed,
    int total,
    Object consistency,
    Object missedSuffix,
  ) {
    String _temp0 = intl.Intl.pluralLogic(
      total,
      locale: localeName,
      other: '$total',
      one: '$total',
    );
    return 'Perjalanan \"$programName\" Anda selesai. Anda menandai $completed/$_temp0 hari (konsistensi $consistency%)$missedSuffix.';
  }

  @override
  String programsGraduationMissedSuffix(int missedDays) {
    String _temp0 = intl.Intl.pluralLogic(
      missedDays,
      locale: localeName,
      other: '$missedDays',
      one: '$missedDays',
    );
    return ' · Anda melewatkan $_temp0 hari';
  }

  @override
  String programsWeeklyLetterHigh(Object week, Object days, Object program) {
    return 'Minggu $week selesai dan Anda menandai hampir setiap hari ($days/7). Anda mulai terbiasa dengan irama \"$program\" — jangan lupakan betapa sulitnya ini dulu terasa. Minggu lalu mungkin tampak jauh; kini mulai menjadi kebiasaan. Laju ini luar biasa.';
  }

  @override
  String programsWeeklyLetterMid(Object week, Object days) {
    return 'Anda mengambil langkah pada $days/7 hari di minggu $week. Tubuh dan pikiran sedang beradaptasi — Anda melewati separuhnya dan itu laju yang dapat dipertahankan. Apa kesamaan hari-hari ketika Anda tidak melewatkannya? Coba pertahankan lingkungan itu minggu depan.';
  }

  @override
  String programsWeeklyLetterLow(Object week, Object days) {
    return '$days/7 untuk minggu $week. Itu tidak sedikit — lebih baik daripada nol. Jangan menyalahkan diri atas hari yang terlewat; alasannya bukan kemalasan, tetapi pemicu yang belum ada atau tingkat kesulitan yang terlalu tinggi. Perkecil satu langkah: misalnya, coba 3 menit alih-alih 10. Mulai minggu depan.';
  }

  @override
  String programsWeeklyLetterZero(Object week) {
    return 'Minggu $week berakhir. Kebiasaan belum melekat, dan tidak apa-apa. Kebanyakan orang jatuh, bangkit, dan mencoba lagi di awal. Program ini tidak memburu Anda — Anda dapat mulai dari hari 1 kapan pun mau. Apa yang kurang minggu ini? Perbaiki itu dan kembali ke program.';
  }

  @override
  String routinesEveryDayAt(Object time) {
    return 'Setiap hari pukul $time';
  }

  @override
  String routinesInsightTopRoutine(Object name, int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count',
      one: '$count',
    );
    return '$name · $_temp0 kali dalam 30 hari terakhir';
  }

  @override
  String routinesHealthSyncCompleted(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count',
      one: '$count',
    );
    return '✓ $_temp0 rutinitas diselesaikan dari data kesehatan.';
  }

  @override
  String routinesCompletedToday(Object name) {
    return '✓ \"$name\" selesai untuk hari ini';
  }

  @override
  String routinesCountRegistered(int total) {
    String _temp0 = intl.Intl.pluralLogic(
      total,
      locale: localeName,
      other: '$total',
      one: '$total',
    );
    return '$_temp0 rutinitas disimpan';
  }

  @override
  String routinesCountFromTemplate(Object base) {
    return '$base · dari templat atau dari awal';
  }

  @override
  String routinesCountShown(Object base, Object shown) {
    return '$base · $shown ditampilkan';
  }

  @override
  String routinesDeleteConfirm(Object name) {
    return '\"$name\" akan dihapus. Tindakan ini tidak dapat dibatalkan.';
  }

  @override
  String routinesReminderAt(Object time) {
    return 'Pengingat $time';
  }

  @override
  String routinesUpdatedSnack(Object name) {
    return '✓ \"$name\" diperbarui';
  }

  @override
  String routinesCreatedSnack(Object name) {
    return '✓ Rutinitas \"$name\" dibuat';
  }

  @override
  String routinesEndDate(Object day, Object month, Object year) {
    return 'Berakhir: $day.$month.$year';
  }

  @override
  String routinesValueCheckInTarget(Object target) {
    return 'Target: $target · apa yang Anda lakukan hari ini?';
  }

  @override
  String templatesExpertDesignsTagline(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count',
      one: '$count',
    );
    return '$_temp0 rancangan ahli · pilih → sesuaikan → gunakan';
  }

  @override
  String templatesCount(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count',
      one: '$count',
    );
    return '$_temp0 templat';
  }

  @override
  String templatesStepsCount(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count',
      one: '$count',
    );
    return '$_temp0 langkah';
  }

  @override
  String templatesDomainTitle(Object domain) {
    return '$domain · Templat';
  }

  @override
  String templatesItemsCount(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count',
      one: '$count',
    );
    return '$_temp0 item';
  }

  @override
  String templatesCustomizeSoon(Object title) {
    return 'Penyesuaian \"$title\" segera hadir';
  }

  @override
  String templatesNoResults(Object query) {
    return 'Tidak ada hasil untuk \"$query\"';
  }

  @override
  String get authErrorEmailPasswordRequired =>
      '\"Email dan kata sandi wajib diisi.\"';

  @override
  String get authErrorPasswordPolicy =>
      '\"Kata sandi tidak memenuhi persyaratan keamanan.\"';

  @override
  String get authConfirmEmailNotice =>
      '\"Periksa email Anda — konfirmasikan akun Anda.\"';

  @override
  String get authErrorCredentialsMismatch =>
      '\"Email atau kata sandi tidak cocok. Ingin mencoba lagi?\"';

  @override
  String get authForgotPasswordTitle => 'Reset kata sandi';

  @override
  String get authForgotPasswordBody =>
      'Tautan reset akan dikirim ke alamat email Anda.';

  @override
  String get authEmailHint => 'Email';

  @override
  String get authCancel => 'Batal';

  @override
  String get authSend => 'Kirim';

  @override
  String get authErrorValidEmailRequired => '\"Email yang valid diperlukan.\"';

  @override
  String get authWelcomeTitle => 'Selamat datang di\nLifeOS.';

  @override
  String get authWelcomeSubtitle => '\"Data Anda adalah milik Anda.\"';

  @override
  String get authEmailLabel => 'EMAIL';

  @override
  String get authEmailSampleHint => 'name@example.com';

  @override
  String get authPasswordLabel => 'KATA SANDI';

  @override
  String get authForgotPasswordLink => 'Lupa kata sandi';

  @override
  String get authPasswordMinHint => 'minimal 8 karakter';

  @override
  String get authPasswordRuleMinLength => 'Minimal 8 karakter';

  @override
  String get authPasswordRuleUppercase => 'Minimal 1 huruf kapital';

  @override
  String get authPasswordRuleLowercase => 'Minimal 1 huruf kecil';

  @override
  String get authPasswordRuleDigit => 'Minimal 1 angka';

  @override
  String get authPasswordRuleSpecial =>
      'Minimal 1 karakter khusus (!@#\$%^&*...)';

  @override
  String get authErrorEmailAlreadyRegistered =>
      'Mungkin sudah ada akun dengan email ini. Coba masuk atau atur ulang kata sandi Anda.';

  @override
  String get authErrorLabel => 'KESALAHAN';

  @override
  String get authCreateAccount => 'Buat akun';

  @override
  String get authSignIn => 'Masuk';

  @override
  String get authLegalPrefix => 'Dengan melanjutkan, Anda menerima ';

  @override
  String get authTermsOfUse => 'Ketentuan Penggunaan';

  @override
  String get authLegalAnd => ' dan ';

  @override
  String get authPrivacyPolicy => 'Kebijakan Privasi';

  @override
  String get authLegalSuffix => '.';

  @override
  String get authSignInTab => 'Masuk';

  @override
  String get authSignUpTab => 'Daftar';

  @override
  String get routinesDeleteConfirmTitle => 'Hapus rutinitas?';

  @override
  String get routinesDeleteCancel => 'Batal';

  @override
  String get routinesDeleteConfirmButton => 'Hapus';

  @override
  String routinesCompletedSnack(Object name) {
    return '✓ \"$name\" selesai hari ini';
  }

  @override
  String routinesDeletedSnack(Object name) {
    return '\"$name\" dihapus';
  }

  @override
  String routinesTodayCompletedSnack(Object name) {
    return '✓ \"$name\" selesai';
  }

  @override
  String get routineReminderChannelName => 'Pengingat rutinitas';

  @override
  String get routineReminderChannelDesc =>
      'Pengingat harian untuk rutinitas Anda';

  @override
  String get routineReminderTitle => 'Waktunya rutinitas';

  @override
  String get routineReminderBodyCalm =>
      'Pengingat ringan: rutinitas Anda menunggu — kapan pun Anda siap.';

  @override
  String get routineReminderBodyTough =>
      'Tanpa alasan. Selesaikan rutinitas hari ini — sekarang.';

  @override
  String get routineReminderBodyStoic =>
      'Yang ada dalam kendali Anda: rutinitas ini. Rawatlah.';

  @override
  String get routineReminderActionDone => 'Selesai';

  @override
  String get logEditTopBarLabel => 'Catat · Edit';

  @override
  String get logEditTitle => 'Lapor Harian';

  @override
  String get logEditSearchHint => 'Cari kategori';

  @override
  String get logEditNoValueYet => 'Belum ada nilai';

  @override
  String get logEditNoRecordsYet => 'Belum ada catatan';

  @override
  String get logEditSaveButton => 'Simpan';

  @override
  String get logEditCancelButton => 'Batal';

  @override
  String get logEditTextLabel => 'Teks';

  @override
  String get lifeMilestoneCancelButton => 'Batal';

  @override
  String get lifeMilestoneAddButton => 'Tambah';

  @override
  String get healthBodyLastMeasurementMeta =>
      'PENGUKURAN TERAKHIR · PAGI INI 07:14';

  @override
  String get healthVitalsLastUpdatedMeta =>
      'PEMBARUAN TERAKHIR · 04:18 · APPLE WATCH';

  @override
  String get healthBloodworkValueLabel => 'Nilai';

  @override
  String get healthBloodworkSaveButton => 'Simpan';

  @override
  String get financeBudgetMonthHeader => 'BULAN INI · APRIL';

  @override
  String get financeSubsRoleTagFinance => 'KEUANGAN';

  @override
  String get financeSubsSectionActive => 'AKTIF · 5';

  @override
  String get financeSubsSectionUnused => 'TIDAK DIGUNAKAN · 2';

  @override
  String get onboardingFlowLifeAppBarTitle => 'Pengaturan Kehidupan';

  @override
  String get onboardingFlowSkip => 'Lewati';

  @override
  String get onboardingFlowNext => 'Berikutnya';

  @override
  String get onboardingFlowBuilding => 'Membangun...';

  @override
  String get onboardingFlowLifeIdentityTitle => 'Anda Ingin Menjadi Siapa?';

  @override
  String get onboardingFlowLifeIdentitySubtitle =>
      'Gambarkan sosok yang ingin Anda capai.';

  @override
  String get onboardingFlowLifeIdentityHint =>
      'mis. Kreator disiplin yang mandiri secara finansial dan hidup dengan caranya sendiri.';

  @override
  String get onboardingFlowLifeIdentityTagsLabel => 'TAG IDENTITAS';

  @override
  String get onboardingFlowLifeDomainTitle => 'Prioritas Kehidupan';

  @override
  String get onboardingFlowLifeDomainSubtitle =>
      'Nilai seberapa penting setiap bidang dalam hidup Anda (1–5).';

  @override
  String get onboardingFlowLifeDomainHealth => 'Kesehatan';

  @override
  String get onboardingFlowLifeDomainFinance => 'Keuangan';

  @override
  String get onboardingFlowLifeDomainEducation => 'Pendidikan';

  @override
  String get onboardingFlowLifeDomainRelationships => 'Hubungan';

  @override
  String get onboardingFlowLifeDomainMindset => 'Pola Pikir';

  @override
  String get onboardingFlowLifeDomainFreedom => 'Kebebasan';

  @override
  String get onboardingFlowLifeVisionTitle => 'Visi Jangka Panjang';

  @override
  String get onboardingFlowLifeVisionSubtitle =>
      'Tambahkan target untuk berbagai jangka waktu.';

  @override
  String get onboardingFlowLifeAddGoal => 'Tambah Target';

  @override
  String get onboardingFlowLifeGoalHorizonLabel => 'Jangka Waktu';

  @override
  String get onboardingFlowLifeGoalTitleLabel => 'Judul';

  @override
  String get onboardingFlowLifeGoalTargetLabel => 'Target Terukur';

  @override
  String get onboardingFlowLifeGoalTargetHint => 'mis. kekayaan bersih \$100k';

  @override
  String get onboardingFlowCancel => 'Batal';

  @override
  String get onboardingFlowAdd => 'Tambah';

  @override
  String get onboardingFlowLifeDirectionTitle => 'Arah Strategis';

  @override
  String get onboardingFlowLifeDirectionSubtitle =>
      'Apa yang memandu keputusan Anda tahun ini?';

  @override
  String get onboardingFlowLifePrimaryFocusLabel => 'FOKUS UTAMA TAHUN INI';

  @override
  String get onboardingFlowLifePrimaryFocusHint =>
      'mis. Membangun kemandirian finansial melalui startup saya';

  @override
  String get onboardingFlowLifeChangeLabel => 'YANG HARUS BERUBAH';

  @override
  String get onboardingFlowLifeChangeHint =>
      'mis. Berhenti menunda sesi kerja mendalam';

  @override
  String get onboardingFlowLifeAlignmentTitle => 'Aturan Keselarasan';

  @override
  String get onboardingFlowLifeAlignmentSubtitle =>
      'Kapan suatu hari dianggap selaras dengan target Anda?';

  @override
  String get onboardingFlowLifeAlignmentMinTask =>
      'Selesaikan minimal 1 tugas penting';

  @override
  String get onboardingFlowLifeAlignmentProductiveHours =>
      'Catat minimal 3 jam produktif';

  @override
  String get onboardingFlowLifeAlignmentFollowRoutine =>
      'Ikuti rutinitas harian saya';

  @override
  String get onboardingFlowLifeAlignmentCustom => 'Aturan khusus';

  @override
  String get onboardingFlowLifeFinishButton =>
      'Selesaikan Pengaturan Kehidupan';

  @override
  String get onboardingFlowEducationAppBarTitle => 'Pengaturan Pendidikan';

  @override
  String get onboardingFlowEducationFocusTitle => 'Fokus Saat Ini';

  @override
  String get onboardingFlowEducationFocusSubtitle =>
      'Apa target pendidikan atau karier utama Anda saat ini?';

  @override
  String get onboardingFlowEducationFocusUniversity => 'UNIVERSITAS';

  @override
  String get onboardingFlowEducationFocusExam => 'UJIAN';

  @override
  String get onboardingFlowEducationFocusCareerSwitch => 'PINDAH KARIER';

  @override
  String get onboardingFlowEducationFocusSkillBuilding =>
      'PENGEMBANGAN KETERAMPILAN';

  @override
  String get onboardingFlowEducationInterestTagsLabel => 'Tag Minat';

  @override
  String get onboardingFlowEducationWeeklyTarget => 'Target Mingguan';

  @override
  String get onboardingFlowEducationItemsTitle => 'Topik Belajar';

  @override
  String get onboardingFlowEducationItemsSubtitle =>
      'Tambahkan mata pelajaran, buku, atau proyek yang sedang Anda kerjakan.';

  @override
  String get onboardingFlowEducationAddItem => 'Tambah Topik';

  @override
  String get onboardingFlowEducationAddItemHint =>
      'mis. Kalkulus 101, Bootcamp Python';

  @override
  String get onboardingFlowEducationAvailabilityTitle =>
      'Waktu Belajar Mingguan';

  @override
  String get onboardingFlowEducationAvailabilitySubtitle =>
      'Hari apa saja Anda dapat belajar?';

  @override
  String get onboardingFlowDayMonday => 'Senin';

  @override
  String get onboardingFlowDayTuesday => 'Selasa';

  @override
  String get onboardingFlowDayWednesday => 'Rabu';

  @override
  String get onboardingFlowDayThursday => 'Kamis';

  @override
  String get onboardingFlowDayFriday => 'Jumat';

  @override
  String get onboardingFlowDaySaturday => 'Sabtu';

  @override
  String get onboardingFlowDaySunday => 'Minggu';

  @override
  String get onboardingFlowEducationScheduleTitle => 'Penyusun Jadwal';

  @override
  String get onboardingFlowEducationScheduleSubtitle =>
      'Kami membagi menit mingguan Anda secara merata. Sesuaikan jika diperlukan.';

  @override
  String get onboardingFlowEducationScheduleEmpty => 'Belum ada jadwal dibuat.';

  @override
  String get onboardingFlowEducationReviewTitle => 'Tinjau & Buat';

  @override
  String get onboardingFlowEducationReviewSubtitle =>
      'Lingkungan belajar Anda siap.';

  @override
  String get onboardingFlowEducationReviewFocusLabel => 'Fokus';

  @override
  String get onboardingFlowEducationReviewActiveItems => 'Topik Aktif';

  @override
  String get onboardingFlowEducationFinishButton => 'Selesaikan Pengaturan';

  @override
  String get onboardingFlowFinanceAssetValueLabel => 'Nilai Saat Ini (\$)';

  @override
  String get templatesLibraryTitle => 'Pustaka Templat';

  @override
  String templatesLibraryDomainHeader(Object domain) {
    return 'Templat · $domain';
  }

  @override
  String get templatesScratchRoutine => 'Rutinitas dari awal';

  @override
  String get templatesReadyHeading => 'Templat Siap Pakai';

  @override
  String get templatesRecommendCta =>
      'Belum tahu harus mulai dari mana? Izinkan saya menyarankan titik awal berbasis sains.';

  @override
  String get templatesSearchHint => 'Cari templat...';

  @override
  String get templatesDomainAll => 'Semua';

  @override
  String get templatesNoMatch => 'Tidak ada templat yang cocok';

  @override
  String get templatesNotFoundTitle => 'Templat tidak ditemukan';

  @override
  String get templatesNotFoundHeading => 'Templat ini tidak ada';

  @override
  String templatesIdLabel(Object id) {
    return 'ID: $id';
  }

  @override
  String get templatesSectionDescription => 'DESKRIPSI';

  @override
  String get templatesSectionWhy => 'MENGAPA INI?';

  @override
  String get templatesSectionContents => 'ISI';

  @override
  String get templatesSectionEvidence => 'DASAR ILMIAH';

  @override
  String get templatesUseCta => 'Gunakan Templat Ini';

  @override
  String get templatesCustomizeFirst => 'Sesuaikan dahulu';

  @override
  String get templatesStartStepByStep => 'Mulai langkah demi langkah';

  @override
  String templatesAddedToList(Object title) {
    return '✓ \"$title\" ditambahkan ke daftar rutinitas Anda';
  }

  @override
  String get templatesPlayerTitle => 'Langkah demi langkah';

  @override
  String get templatesNoSteps => 'Templat ini tidak memiliki langkah';

  @override
  String templatesPlayerProgress(Object title, Object current, Object total) {
    return '$title · $current/$total';
  }

  @override
  String templatesStepNumber(Object number) {
    return 'LANGKAH $number';
  }

  @override
  String get templatesBack => 'Kembali';

  @override
  String get templatesFinishAddRoutine => 'Selesaikan dan tambah ke rutinitas';

  @override
  String get templatesNextStep => 'Langkah berikutnya';

  @override
  String get templatesUniversalTitle => 'Pustaka';

  @override
  String get templatesUniversalSearchHint => 'Cari templat, panel, protokol…';

  @override
  String get templatesUniversalEmptyCategory =>
      'Tidak ada konten dalam kategori ini';

  @override
  String get categoriesTitle => 'Kategori';

  @override
  String get categoriesArchive => 'Arsip';

  @override
  String get categoriesEmptyTitle => 'Belum ada kategori';

  @override
  String get categoriesEmptyMessage =>
      'Tambahkan kategori pertama Anda untuk memulai.';

  @override
  String get categoriesSearchHint => 'Cari kategori';

  @override
  String get categoriesNoMatchTitle => 'Tidak ada kecocokan';

  @override
  String get categoriesNoMatchMessage => 'Coba pencarian lain.';

  @override
  String get categoriesInactive => 'Tidak aktif';

  @override
  String get categoriesBuiltIn => 'Bawaan';

  @override
  String get categoriesUnarchived => 'Kategori dipulihkan dari arsip';

  @override
  String get categoriesArchived => 'Kategori diarsipkan';

  @override
  String get categoriesActionFailed => 'Tindakan gagal';

  @override
  String get categoriesLoadFailedTitle => 'Tidak dapat memuat kategori';

  @override
  String get categoriesTryAgain => 'Silakan coba lagi.';

  @override
  String get categoriesNewCategory => 'Kategori Baru';

  @override
  String get categoriesFieldTitle => 'Judul';

  @override
  String get categoriesFieldType => 'Jenis';

  @override
  String get categoriesTypeBoolean => 'Ya/Tidak (selesai / belum selesai)';

  @override
  String get categoriesTypeNumeric => 'Numerik (kg, menit, ₺, jumlah)';

  @override
  String get categoriesTypeText => 'Teks';

  @override
  String get categoriesTypeScale => 'Skala (1-10, 0-5)';

  @override
  String get categoriesFieldUnit => 'Satuan';

  @override
  String get categoriesFieldMin => 'Min';

  @override
  String get categoriesFieldMax => 'Maks';

  @override
  String get categoriesFieldColor => 'Warna';

  @override
  String get categoriesFieldIcon => 'Ikon';

  @override
  String get categoriesCancel => 'Batal';

  @override
  String get categoriesCreate => 'Buat';

  @override
  String get categoriesNameRequired => 'Nama wajib diisi';

  @override
  String get categoriesNameTaken => 'Nama sudah digunakan';

  @override
  String get categoriesCreated => 'Kategori dibuat';

  @override
  String get categoriesCreateFailed => 'Tidak dapat membuat kategori';

  @override
  String get categoriesTypeShortBoolean => 'Ya/Tidak';

  @override
  String get categoriesTypeShortScale => 'Skala';

  @override
  String get categoriesTypeShortNumeric => 'Numerik';

  @override
  String get categoriesDetailFallback => 'Kategori';

  @override
  String get categoriesNotFound => 'Kategori tidak ditemukan';

  @override
  String categoriesDetailHeader(Object title) {
    return 'Kategori · $title';
  }

  @override
  String get categoriesSectionDetails => 'Detail';

  @override
  String get categoriesActive => 'Aktif';

  @override
  String get categoriesSave => 'Simpan';

  @override
  String get categoriesSectionLogs => 'Entri Catatan';

  @override
  String get categoriesNoEntries => 'Belum ada entri.';

  @override
  String get categoriesSectionPlans => 'Rencana';

  @override
  String get categoriesAddPlan => 'Tambah rencana';

  @override
  String get categoriesNoPlans => 'Belum ada rencana.';

  @override
  String get categoriesYes => 'Ya';

  @override
  String get categoriesNo => 'Tidak';

  @override
  String categoriesSourceLabel(Object source) {
    return 'Sumber: $source';
  }

  @override
  String get categoriesFilterAll => 'Semua';

  @override
  String get categoriesCadenceDaily => 'Harian';

  @override
  String get categoriesCadenceWeekly => 'Mingguan';

  @override
  String get categoriesCadenceMonthly => 'Bulanan';

  @override
  String get categoriesCadenceYearly => 'Tahunan';

  @override
  String get categoriesFilterWithNotes => 'Dengan catatan';

  @override
  String get categoriesFilterRecent => 'Terbaru';

  @override
  String get categoriesFilter7d => '7h';

  @override
  String get categoriesFilter30d => '30h';

  @override
  String get categoriesFilter90d => '90h';

  @override
  String get categoriesSummaryCount => 'Entri';

  @override
  String get categoriesSummaryTotal => 'Total';

  @override
  String get categoriesSummaryAvg => 'Rata-rata';

  @override
  String get categoriesNewEntry => 'Entri Baru';

  @override
  String get categoriesEditEntry => 'Edit Entri';

  @override
  String get categoriesPickDate => 'Pilih tanggal';

  @override
  String get categoriesCompleted => 'Selesai';

  @override
  String get categoriesFieldNote => 'Catatan';

  @override
  String get categoriesFieldSource => 'Sumber';

  @override
  String get categoriesDeleteConfirmTitle => 'Hapus kategori?';

  @override
  String get categoriesDeleteConfirmBody =>
      'Semua entri dalam kategori ini akan dihapus.';

  @override
  String get categoriesDelete => 'Hapus';

  @override
  String get categoriesNewPlan => 'Rencana Baru';

  @override
  String get categoriesEditPlan => 'Edit Rencana';

  @override
  String get categoriesFieldCadence => 'Frekuensi';

  @override
  String get categoriesFieldDetailOptional => 'Detail (opsional)';

  @override
  String get categoriesDeletePlanTitle => 'Hapus rencana?';

  @override
  String get categoriesDeletePlanBody =>
      'Rencana ini akan dihapus secara permanen.';

  @override
  String onboardingStepOf(Object step, Object total) {
    return 'LANGKAH $step DARI $total';
  }

  @override
  String get onboardingBack => 'Kembali';

  @override
  String get onboardingContinue => 'Lanjutkan';

  @override
  String get onboardingInitialize => 'Inisialisasi LifeOS';

  @override
  String get onboardingOptionalSuffix => '(opsional)';

  @override
  String get onboardingStepActorTitle => 'Sang Pelaku';

  @override
  String get onboardingStepActorSubtitle =>
      'Biometrik Anda menjadi dasar setiap metrik yang dihitung LifeOS.';

  @override
  String get onboardingGenderLabel => 'JENIS KELAMIN';

  @override
  String get onboardingGenderMale => 'Laki-laki';

  @override
  String get onboardingGenderFemale => 'Perempuan';

  @override
  String get onboardingAgeLabel => 'Usia';

  @override
  String get onboardingUnitYears => 'tahun';

  @override
  String get onboardingHeightLabel => 'Tinggi Badan';

  @override
  String get onboardingUnitCm => 'cm';

  @override
  String get onboardingUnitFt => 'ft';

  @override
  String get onboardingWeightLabel => 'Berat Badan';

  @override
  String get onboardingUnitKg => 'kg';

  @override
  String get onboardingUnitLb => 'lb';

  @override
  String get onboardingStepEngineTitle => 'Sang Mesin';

  @override
  String get onboardingStepEngineSubtitle =>
      'Kondisi aktif, obat, dan suplemen — digunakan untuk menjaga saran AI tetap aman dan sesuai diri Anda.';

  @override
  String get onboardingConditionsLabel => 'Kondisi medis';

  @override
  String get onboardingConditionsHint => 'mis. asma, hipertensi';

  @override
  String get onboardingMedicationsLabel => 'Obat yang sedang dikonsumsi';

  @override
  String get onboardingMedicationNamePlaceholder => 'Nama obat';

  @override
  String get onboardingMedicationDosePlaceholder => 'Dosis (mis. 10 mg)';

  @override
  String get onboardingMedicationFreqPlaceholder => 'Frekuensi (mis. 1×/hari)';

  @override
  String get onboardingSupplementsLabel => 'Suplemen';

  @override
  String get onboardingSupplementNamePlaceholder => 'Nama suplemen';

  @override
  String get onboardingSupplementFreqPlaceholder =>
      'Frekuensi (mis. setiap hari)';

  @override
  String get onboardingAllergiesLabel => 'Alergi';

  @override
  String get onboardingAllergiesHint => 'mis. kacang tanah, penisilin';

  @override
  String get onboardingStepMotionTitle => 'Sang Gerak';

  @override
  String get onboardingStepMotionSubtitle =>
      'Tetapkan dasar aktivitas dan hari-hari ketika Anda dapat rutin berlatih.';

  @override
  String get onboardingActivityLevelLabel => 'TINGKAT AKTIVITAS';

  @override
  String get onboardingActivitySedentary => 'Sedenter';

  @override
  String get onboardingActivitySedentaryDesc => 'Kerja meja, kebanyakan duduk.';

  @override
  String get onboardingActivityLight => 'Aktif ringan';

  @override
  String get onboardingActivityLightDesc => '1–3 sesi ringan/minggu.';

  @override
  String get onboardingActivityModerate => 'Aktif sedang';

  @override
  String get onboardingActivityModerateDesc => '3–5 sesi sedang/minggu.';

  @override
  String get onboardingActivityVery => 'Sangat aktif';

  @override
  String get onboardingActivityVeryDesc => 'Minimal 6 sesi intens/minggu.';

  @override
  String get onboardingActivitySuper => 'Luar biasa aktif';

  @override
  String get onboardingActivitySuperDesc => 'Atlet / pekerjaan fisik.';

  @override
  String get onboardingWorkoutDaysLabel => 'HARI LATIHAN';

  @override
  String get onboardingDayMon => 'S';

  @override
  String get onboardingDayTue => 'S';

  @override
  String get onboardingDayWed => 'R';

  @override
  String get onboardingDayThu => 'K';

  @override
  String get onboardingDayFri => 'J';

  @override
  String get onboardingDaySat => 'S';

  @override
  String get onboardingDaySun => 'M';

  @override
  String get onboardingStepRechargeTitle => 'Sang Pengisi Daya';

  @override
  String get onboardingStepRechargeSubtitle =>
      'Tidur berkualitas menjadi dasar setiap metrik lainnya.';

  @override
  String get onboardingSleepTargetLabel => 'Target durasi tidur';

  @override
  String get onboardingUnitHours => 'jam';

  @override
  String get onboardingScheduleLabel => 'JADWAL';

  @override
  String get onboardingBedtimeLabel => 'Waktu tidur';

  @override
  String get onboardingWakeUpLabel => 'Bangun';

  @override
  String get onboardingStepNorthStarTitle => 'Bintang Penuntun';

  @override
  String get onboardingStepNorthStarSubtitle =>
      'Pilih arah Anda. Sisanya akan kami hitung.';

  @override
  String get onboardingGoalLose => 'Turunkan';

  @override
  String get onboardingGoalLoseDesc =>
      'Defisit kalori berkelanjutan sambil mempertahankan massa tanpa lemak.';

  @override
  String get onboardingGoalMaintain => 'Pertahankan';

  @override
  String get onboardingGoalMaintainDesc =>
      'Berat badan tetap, fokus pada kinerja dan pemulihan.';

  @override
  String get onboardingGoalGain => 'Naikkan';

  @override
  String get onboardingGoalGainDesc => 'Surplus untuk hipertrofi otot.';

  @override
  String get onboardingDailyFuelLabel => 'BAHAN BAKAR HARIAN ANDA';

  @override
  String onboardingDailyCalories(Object calories) {
    return '$calories kkal';
  }

  @override
  String get onboardingBmrLabel => 'BMR';

  @override
  String get onboardingTdeeLabel => 'TDEE';

  @override
  String get onboardingProteinLabel => 'PROTEIN';

  @override
  String onboardingProteinGrams(Object grams) {
    return '$grams g';
  }

  @override
  String get resetPasswordTitle => 'Tetapkan kata sandi baru';

  @override
  String get resetPasswordBody => 'Masukkan kata sandi baru untuk akun Anda.';

  @override
  String get resetPasswordSubmit => 'Perbarui kata sandi';

  @override
  String get resetPasswordSuccess => 'Kata sandi Anda telah diperbarui.';

  @override
  String get resetPasswordFailed =>
      'Tidak dapat memperbarui kata sandi. Silakan coba lagi.';

  @override
  String get authErrorOffline =>
      'Anda sedang luring. Periksa koneksi dan coba lagi.';

  @override
  String get authErrorRateLimited =>
      'Terlalu banyak percobaan dalam waktu singkat. Untuk melindungi akun, kami menjeda percobaan baru selama beberapa menit. Periksa alamat dan kata sandi, lalu coba lagi; email yang diminta bisa butuh hingga satu jam.';

  @override
  String get authErrorRateLimitedMail =>
      'Terlalu banyak email diminta dalam waktu singkat. Untuk melindungi akun, kami menjeda permintaan baru sebentar. Periksa kotak masuk dan folder spam; Anda bisa meminta email baru nanti, paling lambat dalam satu jam.';

  @override
  String get authErrorEmailUnconfirmed =>
      'Konfirmasikan email Anda sebelum masuk.';

  @override
  String get authErrorRecoveryExpired =>
      'Tautan reset ini kedaluwarsa atau sudah digunakan. Minta tautan baru.';

  @override
  String get authErrorSessionExpired => 'Sesi Anda kedaluwarsa. Masuk lagi.';

  @override
  String get authErrorSessionEnded =>
      'Anda telah dikeluarkan. Catatan Anda masih ada di ponsel ini. Masuk ke akun yang sama untuk melihatnya.';

  @override
  String get authErrorSessionChanged =>
      'Sesi Anda berubah. Buka tautan reset baru untuk melanjutkan.';

  @override
  String get authErrorUnavailable =>
      'Kami tidak dapat menyelesaikan permintaan ini. Coba lagi.';

  @override
  String get authErrorCaptchaFailed => 'Pemeriksaan keamanan gagal. Coba lagi.';

  @override
  String get authCaptchaLabel => 'Pemeriksaan keamanan';

  @override
  String get authCheckEmailTitle => 'Periksa email Anda';

  @override
  String authCheckEmailBody(Object email) {
    return 'Jika $email bisa dipakai untuk akun baru, tautan konfirmasi sedang dikirim. Buka tautan itu untuk menyelesaikan pembuatan akun Anda. Sudah punya akun dengan alamat ini? Masuk atau atur ulang kata sandi Anda.';
  }

  @override
  String get authCheckEmailResend => 'Kirim ulang email';

  @override
  String authCheckEmailResendIn(int seconds) {
    return 'Kirim ulang dalam $seconds dtk';
  }

  @override
  String get authCheckEmailResent =>
      'Jika alamat ini bisa menerima tautan, tautannya sedang dikirim.';

  @override
  String authCheckEmailUnconfirmedBody(Object email) {
    return 'Konfirmasi $email dulu: buka tautan di email yang kami kirim. Jika belum datang atau sudah kedaluwarsa, minta yang baru di bawah.';
  }

  @override
  String get authCheckEmailChange => 'Gunakan alamat lain';

  @override
  String get authLinkWorking => 'Membuka tautan Anda…';

  @override
  String get authLinkSwitchTitle => 'Ganti akun?';

  @override
  String authLinkSwitchBody(Object email) {
    return 'Anda masuk sebagai $email. Tautan ini membuka akun tujuan pengirimannya dan mengeluarkan Anda di ponsel ini. Buka hanya jika Anda yang meminta email ini.';
  }

  @override
  String get authLinkSwitchConfirm => 'Buka tautan';

  @override
  String get authLinkConfirmedTitle => 'Email dikonfirmasi';

  @override
  String authLinkConfirmedBody(Object email) {
    return 'Anda masuk sebagai $email.';
  }

  @override
  String get authLinkFailedTitle => 'Tautan ini tidak berfungsi';

  @override
  String get authLinkExpired =>
      'Tautan sudah kedaluwarsa atau sudah digunakan. Jika email Anda sudah dikonfirmasi, cukup masuk. Jika belum, kirim email baru untuk Anda.';

  @override
  String get authLinkDamaged =>
      'Tautan tidak lengkap, rusak, atau bukan dari LifeOS. Buka langsung dari email kami, atau kirim email baru untuk Anda.';

  @override
  String get authLinkSendConfirmation => 'Kirim email konfirmasi baru';

  @override
  String get authLinkSendReset => 'Kirim email reset baru';

  @override
  String authLinkSent(Object email) {
    return 'Jika ada akun yang menunggu untuk $email, email baru sedang dikirim.';
  }

  @override
  String get authErrorNotInThisVersion =>
      'Masuk dengan akun tidak tersedia di versi ini. Data Anda tetap berada di ponsel ini.';

  @override
  String get onb2HeroTitle => 'AI yang melihat seluruh kehidupan Anda.';

  @override
  String get onb2HeroTitleNoAi => 'Seluruh hidup Anda, di satu tempat.';

  @override
  String get onb2HeroQuote =>
      'Pencatatan lokal. Entri manual berfungsi secara offline.';

  @override
  String get onb2Proof1T => 'Catatan lokal';

  @override
  String get onb2Proof1D =>
      'Simpan catatan harian di perangkat Anda. Sinkronisasi cloud opsional.';

  @override
  String get onb2Proof2T => 'Tanpa akun';

  @override
  String get onb2Proof2D =>
      'Tanpa email. Penggunaan penuh sejak detik pertama.';

  @override
  String get onb2Proof3T => 'AI dengan persetujuan Anda';

  @override
  String get onb2Proof3D =>
      'Saat AI daring tersedia, tinjau teks persis dan nama penyedianya sebelum mengirim.';

  @override
  String get onb2Disclaimer =>
      'LifeOS bukan aplikasi medis; aplikasi ini tidak mendiagnosis atau mengobati. Pola yang ditampilkan adalah korelasi, bukan sebab akibat.';

  @override
  String get onb2DisclaimerAck => 'Mengerti';

  @override
  String get onb2Start => 'Mulai';

  @override
  String get onboardingPhoneEnough =>
      'Jam tangan pintar tidak diperlukan — LifeOS berfungsi penuh dengan data ponsel dan catatan manual Anda.';

  @override
  String get onboardingAhaExampleTag => 'CONTOH WAWASAN';

  @override
  String get onboardingAhaExampleInsight =>
      'Pada minggu ketika tidur Anda kurang dari 6 jam, pengeluaran Anda naik 23%.';

  @override
  String get onboardingAhaExampleSubtitle =>
      'LifeOS mencari hubungan dalam data yang Anda pilih untuk dicatat. Ini contoh ilustratif, bukan prediksi; penemuan pola bergantung pada data beririsan yang cukup dan tidak dijamin.';

  @override
  String get onb2IntentTitle => 'Apa yang paling ingin Anda perbaiki saat ini?';

  @override
  String get onb2IntentSub =>
      'Pilih satu — kembaran digital Anda mulai di sini. Anda selalu dapat mengubahnya nanti.';

  @override
  String get onb2IntentSleep => 'Tidur lebih baik';

  @override
  String get onb2IntentSleepD => 'Irama + istirahat';

  @override
  String get onb2IntentEnergy => 'Lebih berenergi';

  @override
  String get onb2IntentEnergyD => 'Gerak + nutrisi';

  @override
  String get onb2IntentMoney => 'Kendali keuangan';

  @override
  String get onb2IntentMoneyD => 'Anggaran + tabungan';

  @override
  String get onb2IntentFocus => 'Fokus & belajar';

  @override
  String get onb2IntentFocusD => 'Kerja mendalam';

  @override
  String get onb2IntentHabit => 'Konsistensi kebiasaan';

  @override
  String get onb2IntentHabitD => 'Rutinitas + rentetan';

  @override
  String get onb2IntentBalance => 'Keseimbangan menyeluruh';

  @override
  String get onb2IntentBalanceD => 'Sedikit dari semuanya';

  @override
  String get onb2SkipForNow => 'Lewati untuk sekarang';

  @override
  String get onb2Continue => 'Lanjutkan';

  @override
  String get onb2ContextTitle => 'Beberapa pertanyaan ringan.';

  @override
  String get onb2ContextSub =>
      'Hal yang lebih berat (obat, biometrik) menyusul — saat Anda pertama menggunakan fitur itu.';

  @override
  String get onb2BedtimeQ => 'Pukul berapa Anda biasanya tidur?';

  @override
  String get onb2BedBefore22 => 'Sebelum 22:00';

  @override
  String get onb2BedAfter01 => 'Setelah 01:00';

  @override
  String get onb2WakeQ => 'Target waktu bangun?';

  @override
  String get onb2WakeVariable => 'bervariasi';

  @override
  String get onb2SleepTargetLabel => 'Target tidur';

  @override
  String get onb2SkipStep => 'Lewati';

  @override
  String get onb2TwinForming => 'Kembaran digital Anda sedang terbentuk.';

  @override
  String get onb2TwinFormingSub =>
      'Merangkai awal yang nyata dari pilihan Anda.';

  @override
  String get onb2SeedRoutineSub => '3 langkah · setiap hari';

  @override
  String get onb2SeedTrackingT => 'Pelacakan siap';

  @override
  String get onb2SeedTrackingD => 'Tambah cepat dan entri manual';

  @override
  String get onb2SeedInsightT => 'Target wawasan pertama';

  @override
  String get onb2SeedInsightD => 'Pola pertama Anda dengan data 14 hari';

  @override
  String get onb2Ready => 'Siap';

  @override
  String get onb2RoutineSleep => 'Rutinitas tenang menjelang tidur';

  @override
  String get onb2RoutineEnergy => 'Rutinitas energi pagi';

  @override
  String get onb2RoutineMoney => 'Catatan pengeluaran malam';

  @override
  String get onb2RoutineFocus => 'Sesi fokus mendalam';

  @override
  String get onb2RoutineHabit => 'Rutinitas jangkar harian';

  @override
  String get onb2RoutineBalance => 'Rutinitas keseimbangan malam';

  @override
  String get onb2FirstTouchTitle => 'Satu ketukan untuk hari ini.';

  @override
  String get onb2FirstTouchSub =>
      'Catat air Anda — di sinilah kembaran digital mulai belajar.';

  @override
  String get onb2WaterCup => 'Segelas air';

  @override
  String get onb2WaterHint => 'Isi saat Anda minum · target 2,5 L';

  @override
  String get onb2FirstLogCelebrate =>
      'Jumlah yang Anda pilih disimpan saat mengetuk Lanjutkan.';

  @override
  String get onb2WaterRecorded =>
      'Jumlah ini sudah dicatat. Melanjutkan tidak akan menambahkannya lagi.';

  @override
  String get onb2DoLater => 'Saya lakukan nanti';

  @override
  String get onb2NotifTitle => 'Ingin pengingat untuk rutinitas malam?';

  @override
  String get onb2NotifSub =>
      'Dengan suara mentor Anda, paling banyak 1 sehari. Nonaktifkan kapan saja.';

  @override
  String get onb2NotifPreviewApp => 'LifeOS · Mentor';

  @override
  String get onb2NotifFootnote =>
      'Tanpa spam. Satu pengingat ringan, hanya pada waktu rutinitas Anda.';

  @override
  String get privacyHookPermissionMicro =>
      'Pengingat dijadwalkan di perangkat Anda — tidak ada informasi tentangnya yang keluar.';

  @override
  String get onb2NotifDecline => 'Tidak sekarang';

  @override
  String get onb2NotifAccept => 'Ingatkan saya';

  @override
  String get onb2PaywallTitle => 'Satu aplikasi untuk ketiganya?';

  @override
  String get onb2PaywallSub =>
      'Kesehatan, keuangan, dan pembelajaran di satu tempat. Mulai dengan Gratis dan jelajahi pilihan Premium.';

  @override
  String get onb2FreeFeatures =>
      '5 bidang · tambah cepat · ringkasan mingguan · 5 rutinitas aktif';

  @override
  String get onb2ProFeatures =>
      'Lebih banyak rutinitas · AI daring opsional saat tersedia, dengan persetujuan teks per permintaan · pola lintas bidang · ringkasan bulanan';

  @override
  String get onb2ProFeaturesNoAi =>
      'Lebih banyak rutinitas · pola lintas bidang · ringkasan bulanan';

  @override
  String get onb2ContinueFree => 'Lanjutkan dengan Gratis';

  @override
  String get onb2TryPro => 'Jelajahi Premium';

  @override
  String get todayNowKickerRoutine => 'SEKARANG · RUTINITAS';

  @override
  String get todayNowKickerBreak => 'SEKARANG · TARIK NAPAS';

  @override
  String get todayNowKickerEvening => 'SEKARANG · AKHIR HARI';

  @override
  String get todayNowMoodSub => 'lapor siang · 10 detik';

  @override
  String get todayNowEveningTitle => 'Ceritakan hari Anda dalam 5 menit.';

  @override
  String get todayNowEveningSub => 'Laporan Z · suara atau teks';

  @override
  String get todayNowStartZ => 'Mulai Laporan Z';

  @override
  String get todayNowTomorrow => 'Besok';

  @override
  String get todayNowComplete => 'Selesai';

  @override
  String get todayNowSnooze => 'Nanti';

  @override
  String get todayNowAllDone =>
      'Semuanya selesai hari ini — cukup amati denyutnya.';

  @override
  String get todayNowTodayTag => 'hari ini';

  @override
  String get todaySectionPulse => 'Denyut bidang';

  @override
  String get todayArchiveRow => 'Arsip — hari-hari sebelumnya';

  @override
  String get pw2Hero =>
      'Kesehatan, keuangan, dan pembelajaran — satu kembaran digital.';

  @override
  String get pw2HeroSub =>
      'Paket gratis tetap tersedia. Premium menambahkan fitur analisis dan koneksi.';

  @override
  String get pw2TableTitle => 'Perbandingan jujur';

  @override
  String get pw2RowDomains => 'Pelacakan dasar 5 bidang';

  @override
  String get pw2RowQuickAdd => 'Tambah cepat';

  @override
  String get pw2RowWeekly => 'Ringkasan mingguan';

  @override
  String get pw2RowRoutines => 'Rutinitas aktif';

  @override
  String get pw2RowTrackers => 'Pengukuran khusus';

  @override
  String get pw2RowAiJournal =>
      'Analisis jurnal AI daring opsional, saat tersedia';

  @override
  String get pw2RowCross => 'Korelasi lintas bidang';

  @override
  String get pw2RowHealth => 'HealthKit / Health Connect';

  @override
  String get pw2RowMonthly => 'Ringkasan bulanan';

  @override
  String get pw2RowVoiceZ => 'Laporan Z Suara';

  @override
  String get pw2RowAnalytics => 'Analitik lanjutan';

  @override
  String get pw2RowExport => 'Ekspor data';

  @override
  String get pw2TrialTitle => 'Uji coba 14 hari · apa yang terjadi dan kapan';

  @override
  String get pw2TrialNoSurprise => 'Tanpa kejutan. Tanggalnya jelas.';

  @override
  String get pw2TrialN1T => 'Hari ini · akses penuh';

  @override
  String pw2TrialN1D(Object date) {
    return '$date · semua fitur Pro';
  }

  @override
  String get pw2TrialN2T => 'Hari 12 · masih gratis';

  @override
  String pw2TrialN2D(Object date) {
    return '$date · tersisa 2 hari — batalkan kapan saja di toko aplikasi';
  }

  @override
  String get pw2TrialN3T => 'Hari 14 · penagihan dimulai';

  @override
  String pw2TrialN3D(Object date) {
    return '$date · toko aplikasi menagih kecuali Anda membatalkan';
  }

  @override
  String get pw2TrialCta => 'Coba gratis 14 hari';

  @override
  String get pw2OfferConfirmationNote =>
      'Sebelum Anda mengonfirmasi, toko aplikasi menampilkan harga, ketentuan penagihan, dan penawaran yang tersedia bagi Anda.';

  @override
  String get pw2GoPro => 'Beralih ke Premium';

  @override
  String get pw2AlreadyPremium => 'Anda sudah Premium';

  @override
  String get pw2CheckingAccount => 'Memeriksa pembelian akun ini…';

  @override
  String get pw2CheckFailed =>
      'Pembelian akun ini tidak dapat diperiksa, jadi hak yang Anda miliki mungkin belum tampil di sini. Periksa koneksi Anda dan coba lagi.';

  @override
  String get restoreRefusedOtherAccount =>
      'Pembelian ini milik akun LifeOS lain. Masuk ke akun itu untuk memakainya.';

  @override
  String get restoreRefusedSignIn =>
      'Masuk ke akun LifeOS Anda, lalu pulihkan lagi.';

  @override
  String get restoreRefusedNotConfirmed =>
      'Toko tidak mengonfirmasi pembelian aktif untuk akun ini.';

  @override
  String get restoreRefusedUnreachable =>
      'Kami belum bisa memeriksa pembelian saat ini. Tidak ada yang berubah. Coba lagi nanti.';

  @override
  String get onb2PlusActive => 'Paket Plus Anda aktif';

  @override
  String get paywallPlusTitle => 'Anda punya paket Plus. Isinya:';

  @override
  String get paywallPlusOther =>
      'Fungsi lainnya termasuk dalam Premium. Untuk beralih, batalkan Plus di toko aplikasi Anda. Setelah masa Plus habis, Anda dapat memulai Premium di sini.';

  @override
  String get paywallManageSubscription => 'Kelola langganan';

  @override
  String get pw2GoPlus => 'Beralih ke Plus';

  @override
  String pw2PriceCaption(Object price) {
    return '$price/bln · diperpanjang otomatis · batalkan kapan saja';
  }

  @override
  String pw2PriceCaptionYearly(Object price) {
    return '$price/thn · diperpanjang otomatis · batalkan kapan saja';
  }

  @override
  String get pw2PeriodMonthly => 'Bulanan';

  @override
  String get pw2PeriodYearly => 'Tahunan';

  @override
  String pw2YearlySavings(Object percent) {
    return 'Hemat $percent%';
  }

  @override
  String get pw2YearlyTrialNote =>
      'Uji coba gratis berlaku untuk paket bulanan — paket tahunan langsung dimulai.';

  @override
  String get pw2NoTrialNote =>
      'Tanpa uji coba untuk produk ini — tetapi Gratis selalu lengkap dan tanpa batas. Cobalah dahulu jika Anda mau.';

  @override
  String get pw2StoreFailMsg =>
      'Tidak dapat menghubungi toko aplikasi. Harga tidak dimuat — periksa koneksi Anda.';

  @override
  String get pw2CtaWaitsPrice => 'aktif setelah harga dimuat';

  @override
  String get pw2FreeWorks =>
      'Gratis selalu berfungsi penuh, selamanya — meskipun harga gagal dimuat.';

  @override
  String get pw2FreePrice => '₺0';

  @override
  String get privacyHook5 =>
      'Paket Anda tidak mengaktifkan sinkronisasi cloud. Koneksi opsional dikelola secara terpisah di pengaturan.';

  @override
  String get paywallFreeTierPromise =>
      'Paket gratis tidak akan dicabut begitu saja — yang gratis hari ini tetap gratis.';

  @override
  String get twinStateEmpty =>
      'Kita baru berkenalan. Saya akan makin paham saat Anda memberi data.';

  @override
  String get twinStateSparse => 'Saya mulai terbentuk — beberapa hari lagi.';

  @override
  String get twinStateRich =>
      'Kini saya mengenal Anda dengan baik. Ada yang ingin ditanyakan?';

  @override
  String get twinStateDormant =>
      'Saya di sini, saya akan menunggu. Kembalilah saat Anda siap.';

  @override
  String get twinLabel => 'KEMBARAN DIGITAL ANDA';

  @override
  String get healthConnectTitle => 'Hubungkan data kesehatan Anda';

  @override
  String healthConnectBody(String source) {
    return 'Baca langkah, tidur, dan latihan yang Anda izinkan dari $source. Anda mengendalikan akses di pengaturan kesehatan perangkat.';
  }

  @override
  String get healthConnectCta => 'Hubungkan';

  @override
  String get healthConnectConnected => 'Terhubung';

  @override
  String get healthConnectAppleRequestCompleted => 'Permintaan akses selesai';

  @override
  String get healthConnectAppleReadAccessHint =>
      'Kelola akses baca di Apple Health. LifeOS tidak dapat memeriksa jenis data mana yang Anda izinkan.';

  @override
  String get healthConnectSyncNow => 'Sinkronkan sekarang';

  @override
  String get healthConnectSyncing => 'Menyinkronkan…';

  @override
  String healthConnectStepsToday(int steps) {
    String _temp0 = intl.Intl.pluralLogic(
      steps,
      locale: localeName,
      other: '$steps',
      one: '$steps',
    );
    return '$_temp0 langkah hari ini';
  }

  @override
  String get healthConnectDenied =>
      'Izin diperlukan — aktifkan akses kesehatan di Pengaturan.';

  @override
  String get healthPhoneEnough =>
      'Tidak memakai wearable? LifeOS berfungsi penuh hanya dengan ponsel Anda.';

  @override
  String get privacyHook2 =>
      'Lacak kesehatan, kebiasaan, dan rutinitas di satu tempat. Akses kesehatan dan sinkronisasi cloud bersifat opsional; fitur yang tersedia bergantung pada perangkat dan izin Anda.';

  @override
  String get healthSourceApple => 'Apple Health';

  @override
  String get healthSourceAndroid => 'Health Connect';

  @override
  String get routinesTodayHealthTrackedTooltip =>
      'Diselesaikan otomatis dari data kesehatan Anda';

  @override
  String get healthCoachEmpty =>
      'Pelatih Anda mulai berbicara di sini saat Anda mencatat data.';

  @override
  String get healthReadinessEmptyHint =>
      'Hubungkan Apple Health atau tambahkan catatan — skor kesiapan dan metrik Anda terbentuk di sini dari data nyata Anda.';

  @override
  String get healthEmptyToday =>
      'Belum ada entri hari ini. Catatan hari Anda akan muncul di sini saat ditambahkan.';

  @override
  String get healthEmptyWorkout => 'Belum ada latihan tercatat.';

  @override
  String get healthEmptyNutrition => 'Belum ada makanan tercatat.';

  @override
  String get healthEmptySleep => 'Belum ada tidur tercatat.';

  @override
  String get healthEmptyMedication => 'Belum ada obat atau suplemen tercatat.';

  @override
  String get healthEmptyBloodwork => 'Belum ada tes darah tercatat.';

  @override
  String healthPillMinutesKcal(Object kcal, Object minutes) {
    return '$minutes menit · $kcal kkal';
  }

  @override
  String healthPillMacros(Object c, Object f, Object p) {
    return 'P $p · K $c · L $f';
  }

  @override
  String healthPillSleepDuration(Object hours, Object minutes) {
    return 'Tidur ${hours}j ${minutes}m';
  }

  @override
  String get healthHubWorkoutLogTitle => 'Catat latihan';

  @override
  String get healthHubWorkoutLogSub =>
      'Sesi kekuatan atau kardio dengan durasi dan kalori';

  @override
  String get healthHubNutritionLogTitle => 'Catat makanan';

  @override
  String get healthHubNutritionLogSub =>
      'Makanan dengan kalori dan makro — tidak ada perkiraan';

  @override
  String get healthEmptyMeasurementHistory => 'Belum ada pengukuran tercatat.';

  @override
  String get healthEmptyLogCta => 'Tambah catatan';

  @override
  String get chronicTitle => 'Pelacakan kondisi kronis';

  @override
  String get chronicIntro =>
      'Untuk siapa pun yang rutin mencatat obat, pengukuran, atau tes darah — semuanya di satu tempat.';

  @override
  String chronicMedsCount(String count) {
    return 'Obat aktif: $count';
  }

  @override
  String get chronicEmptyMeds =>
      'Belum ada obat aktif. Ketuk untuk menambahkan.';

  @override
  String chronicMeasurementsLast(String date) {
    return 'Pengukuran terakhir: $date';
  }

  @override
  String get chronicEmptyMeasurements =>
      'Belum ada pengukuran tercatat. Ketuk untuk menambahkan.';

  @override
  String chronicBloodworkSummary(int count, String date) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count',
      one: '$count',
    );
    return '$_temp0 panel tercatat · terakhir: $date';
  }

  @override
  String get chronicEmptyBloodwork =>
      'Belum ada tes darah tercatat. Ketuk untuk menambah panel pertama Anda.';

  @override
  String get healthChronicRowTitle => 'Pelacakan kondisi kronis';

  @override
  String get healthChronicRowSub =>
      'Lacak obat, pengukuran, dan tes darah Anda di satu tempat';

  @override
  String get educationMentorEmpty =>
      'Mentor Anda mulai berbicara di sini saat Anda mencatat belajar.';

  @override
  String get educationMentorRoleTag => 'MENTOR';

  @override
  String get educationHeroEmptyHint =>
      'Total mingguan dan rincian harian Anda terbentuk di sini saat Anda mencatat waktu belajar.';

  @override
  String get educationEmptyToday => 'Belum ada sesi belajar tercatat hari ini.';

  @override
  String get educationEmptyCourses => 'Anda belum menambahkan mata pelajaran.';

  @override
  String get educationEmptyBooks => 'Anda belum menambahkan buku.';

  @override
  String get educationEmptyPomodoro => 'Belum ada sesi Pomodoro.';

  @override
  String get educationEmptyPlan => 'Belum ada rencana mingguan.';

  @override
  String get educationEmptyReview =>
      'Tinjauan memerlukan setidaknya beberapa hari data belajar.';

  @override
  String get educationEmptyAddCta => 'Tambah tugas / templat';

  @override
  String get miscVehicleEmpty =>
      'Anda belum menambahkan kendaraan. Tambahkan untuk melacak bahan bakar, servis, dan biaya di satu tempat.';

  @override
  String get miscVehicleEmptyCta => 'Tambah kendaraan';

  @override
  String get healthBloodworkEmpty =>
      'Belum ada tes darah ditambahkan. Saat Anda memasukkan hasil panel, penanda, rentang rujukan, dan tren akan muncul di sini.';

  @override
  String get healthVitalsEmptyMessage =>
      'Tanda vital Anda akan muncul di sini setelah Apple Health atau Health Connect terhubung, atau saat Anda mencatat data.';

  @override
  String get healthBodyMeasurementsEmpty =>
      'Belum ada ukuran tubuh. Setelah pengukuran pertama dicatat, tren berat badan, pinggang, lemak tubuh, dan otot Anda akan muncul di sini.';

  @override
  String get weeklyEssenceEmpty =>
      'Data belum cukup untuk ringkasan mingguan Anda. Saat Anda melacak suasana hati, fokus, dan kebiasaan, intisari minggu ini akan muncul di sini.';

  @override
  String get weeklyReflectionEmpty =>
      'Belum ada refleksi. Setelah cukup banyak entri jurnal terkumpul, ringkasan mingguan muncul di sini.';

  @override
  String get mealBreakfast => 'Sarapan';

  @override
  String get mealLunch => 'Makan Siang';

  @override
  String get mealDinner => 'Makan Malam';

  @override
  String get mealSnack => 'Camilan';

  @override
  String get mealPreWorkout => 'Sebelum latihan';

  @override
  String get mealPostWorkout => 'Setelah latihan';

  @override
  String get healthLogWorkoutTitle => 'Catat latihan';

  @override
  String get healthLogCardioTitle => 'Catat kardio';

  @override
  String get healthLogMealTitle => 'Catat makanan';

  @override
  String get healthLogVitalTitle => 'Catat pengukuran';

  @override
  String get healthLogSheetSubtitle =>
      'Hanya yang Anda masukkan yang disimpan — tidak ada perkiraan.';

  @override
  String get healthFieldName => 'Nama (opsional)';

  @override
  String get healthFieldDurationMin => 'Durasi (menit)';

  @override
  String get healthFieldCaloriesKcal => 'Kalori (kkal)';

  @override
  String get healthFieldActivityName => 'Aktivitas';

  @override
  String get healthFieldDistanceKm => 'Jarak (km, opsional)';

  @override
  String get healthFieldProteinG => 'Protein (g)';

  @override
  String get healthFieldCarbsG => 'Karbohidrat (g)';

  @override
  String get healthFieldFatG => 'Lemak (g)';

  @override
  String get healthFieldValue => 'Nilai';

  @override
  String get healthLogSave => 'Simpan';

  @override
  String get healthLogPositiveNumber => 'Masukkan angka lebih besar dari 0';

  @override
  String get healthLogSavedSnack => 'Disimpan';

  @override
  String get healthLogFailedSnack =>
      'Tidak dapat menyimpan — tidak ada yang ditulis, coba lagi.';

  @override
  String get commonNotSavedSnack =>
      'Tidak dapat menerapkan — tidak ada perubahan. Coba lagi.';

  @override
  String get healthVitalRestingHr => 'Detak jantung istirahat';

  @override
  String get healthVitalSystolic => 'Sistolik';

  @override
  String get healthVitalDiastolic => 'Diastolik';

  @override
  String get healthTrainingTypeHiit => 'HIIT';

  @override
  String get healthTrainingTypeMobility => 'Mobilitas';

  @override
  String get healthTrainingTypeOther => 'Lainnya';

  @override
  String healthTrainingSessionsCount(int count, int minutes) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count',
      one: '$count',
    );
    return '$_temp0 sesi · $minutes menit';
  }

  @override
  String get healthBodyCompAllMeasurements => 'Semua pengukuran';

  @override
  String healthBodyCompLatest(String date) {
    return 'Terbaru: $date';
  }

  @override
  String get healthStatWaist => 'Pinggang';

  @override
  String healthMealsCount(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count kali makan',
      one: '1 kali makan',
    );
    return '$_temp0';
  }

  @override
  String weeklyRangeLabel(String start, String end) {
    return '$start – $end';
  }

  @override
  String get weeklyPrevWeek => 'Minggu sebelumnya';

  @override
  String get weeklyNextWeek => 'Minggu berikutnya';

  @override
  String get weeklyMetricSleep => 'Rata-rata tidur';

  @override
  String get weeklyMetricWater => 'Air';

  @override
  String get weeklyMetricFocus => 'Waktu fokus';

  @override
  String get monthlySummarySection => 'RINGKASAN BULAN';

  @override
  String get weeklyMetricHabits => 'Kebiasaan';

  @override
  String weeklyValueCompletions(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count',
      one: '$count',
    );
    return '$_temp0 penyelesaian';
  }

  @override
  String get weeklyMetricRoutines => 'Penyelesaian rutinitas';

  @override
  String get weeklyMetricAlignment => 'Keselarasan';

  @override
  String get weeklyMetricJournal => 'Entri jurnal';

  @override
  String weeklyValueHours(String hours) {
    return '$hours j';
  }

  @override
  String weeklyValueLiters(String liters) {
    return '$liters L';
  }

  @override
  String weeklyValuePercent(int pct) {
    return '$pct%';
  }

  @override
  String weeklyValueScore(int score) {
    return '$score/100';
  }

  @override
  String weeklyInsightRange(String start, String end) {
    return 'Dari catatan antara $start – $end';
  }

  @override
  String get lifeFreedomEmptyMessage =>
      'Simulator kebebasan menggunakan data kekayaan bersih dan tabungan nyata Anda. Tambahkan aset dan tabungan bulanan di Keuangan, dan Anda akan melihat di sini kapan Anda mencapai kebebasan finansial.';

  @override
  String get lifeProjectMilestonesEmpty =>
      'Belum ada tonggak. Edit proyek ini untuk menambahkan target Anda.';

  @override
  String get lifeProjectResourcesEmpty =>
      'Belum ada sumber daya. Tambahkan sumber daya seperti anggaran dan waktu untuk proyek ini.';

  @override
  String lifeProjectDeadline(String date) {
    return 'Tenggat: $date';
  }

  @override
  String get alignSuggestPushTask => 'Majukan satu tugas penting.';

  @override
  String get alignSuggestFixPhysical => 'Perbaiki rutinitas fisik Anda.';

  @override
  String get alignSuggestControlSpending => 'Kendalikan pengeluaran Anda.';

  @override
  String get alignSuggestLogGoals =>
      'Catat sesuatu untuk target jangka panjang Anda.';

  @override
  String get alignSuggestImproveSleep => 'Tingkatkan kualitas tidur Anda.';

  @override
  String get alignSuggestSolidDiscipline => 'Disiplin yang kuat hari ini.';

  @override
  String get alignSuggestStartLogging =>
      'Catat satu hal hari ini — skor Anda dimulai dari apa yang benar-benar Anda catat.';

  @override
  String get alignNoDataYet => 'belum ada data';

  @override
  String lifeAlignmentScaleCaption(String score) {
    return '1 — menyimpang · 10 — sepenuhnya selaras · hari ini $score';
  }

  @override
  String get profileChronicDiabetes => 'Diabetes';

  @override
  String get profileChronicHypertension => 'Hipertensi';

  @override
  String get profileChronicAsthma => 'Asma';

  @override
  String get profileChronicHeart => 'Kondisi jantung';

  @override
  String get profileChronicThyroid => 'Tiroid';

  @override
  String get profileChronicOther => 'Lainnya';

  @override
  String get profileFieldSelectPlaceholder => 'Pilih...';

  @override
  String get backupTitle => 'Cadangkan & Pulihkan';

  @override
  String get backupLoadingTitle => 'Memuat';

  @override
  String get backupLoadingMessage => 'Menyiapkan alat pencadangan...';

  @override
  String get backupToolsUnavailable => 'Alat pencadangan tidak tersedia';

  @override
  String get backupSectionBackup => 'Cadangan';

  @override
  String get backupPartialScopeNotice =>
      'Hanya mencakup kategori pengukuran, entri pengukuran, rencana pengukuran, entri jurnal, dan catatan penghapusan. Database modul dan data aplikasi lainnya tidak disertakan. Ini bukan cadangan LifeOS lengkap.';

  @override
  String get backupLocalFileNotice =>
      'File JSON yang diekspor tidak terenkripsi. File disimpan di dalam LifeOS pada perangkat ini; layar ini tidak membagikan file atau memindahkannya ke iCloud atau Google Drive. Menghapus aplikasi atau kehilangan perangkat dapat menghapus salinan ini.';

  @override
  String get backupExportToFile => 'Ekspor cadangan ke file';

  @override
  String backupExportedTo(String path) {
    return 'Diekspor ke $path';
  }

  @override
  String backupLastExport(String path) {
    return 'Ekspor terakhir: $path';
  }

  @override
  String backupExportedAt(String dateTime) {
    return 'Waktu ekspor: $dateTime';
  }

  @override
  String get backupSectionRestore => 'Pulihkan';

  @override
  String get backupRestoreMode => 'Mode pemulihan';

  @override
  String get backupModeReplace => 'Ganti';

  @override
  String get backupFilePickerUnsupported => 'Pemilih file belum didukung';

  @override
  String get backupChooseFile => 'Pilih file cadangan';

  @override
  String get backupPasteFilePath => 'Tempel jalur file';

  @override
  String get backupLoadPreview => 'Muat pratinjau';

  @override
  String get backupReplaceWarning => 'Mengganti akan menimpa data lokal.';

  @override
  String get backupRestoreButton => 'Pulihkan cadangan';

  @override
  String get backupPreviewTitle => 'Pratinjau';

  @override
  String backupPreviewSchema(String version) {
    return 'Skema: $version';
  }

  @override
  String backupPreviewExportedAt(String date) {
    return 'Diekspor pada: $date';
  }

  @override
  String backupPreviewCategories(int count) {
    return 'Kategori: $count';
  }

  @override
  String backupPreviewEntries(int count) {
    return 'Entri: $count';
  }

  @override
  String backupPreviewPlans(int count) {
    return 'Rencana: $count';
  }

  @override
  String backupPreviewNotes(int count) {
    return 'Entri jurnal: $count';
  }

  @override
  String backupPreviewSkippedInvalid(int count) {
    return 'Data tidak valid dilewati: $count';
  }

  @override
  String get backupRestoreDialogTitle => 'Pulihkan cadangan?';

  @override
  String get backupRestoreDialogBody =>
      'Ini akan mengganti data lokal. Pastikan Anda memiliki cadangan yang aman.';

  @override
  String get backupCancel => 'Batal';

  @override
  String get backupRestoreConfirm => 'Pulihkan';

  @override
  String get backupRestoreCompleted => 'Pemulihan selesai';

  @override
  String get privacyTitle => 'Privasi & Data';

  @override
  String get privacyYourDataTitle => 'Data Anda';

  @override
  String get privacyYourDataBody1 =>
      'LifeOS terutama menyimpan data Anda di perangkat Anda.';

  @override
  String get privacyYourDataBody2 =>
      'Entri, kategori, rencana, dan catatan disimpan secara lokal menggunakan penyimpanan aplikasi.';

  @override
  String get privacyYourDataBody3 =>
      'Sinkronisasi opsional, AI daring, sumber data eksternal, dan pelaporan kerusakan dapat mengirim data ke penyedianya sesuai pengaturan atau persetujuan masing-masing.';

  @override
  String get privacySyncTitle => 'Sinkronisasi (Opsional)';

  @override
  String get privacySyncBody1 =>
      'Jika Anda mengaktifkan sinkronisasi cloud untuk akun yang sudah masuk, pengukuran dan entri yang didukung disalin ke akun tersebut.';

  @override
  String get privacySyncBody2 =>
      'Sinkronisasi bukan cadangan lengkap. Pembaruan atau penghapusan dapat mengganti catatan di seluruh perangkat.';

  @override
  String get privacySyncBody3 =>
      'Anda dapat menggunakan LifeOS tanpa mengaktifkan sinkronisasi.';

  @override
  String get privacyBackupTitle => 'Cadangan & Ekspor';

  @override
  String get privacyBackupBody1 =>
      'Alat pencadangan mengekspor data yang didukung sebagaimana ditampilkan di layar cadangan.';

  @override
  String get privacyBackupBody2 =>
      'Layar cadangan menampilkan cakupan dan lokasi file tersimpan. File yang diekspor terpisah dari sinkronisasi cloud.';

  @override
  String get privacyBackupBody3 =>
      'File yang diekspor dapat memuat informasi sensitif.';

  @override
  String get privacyLogsTitle => 'Log & Diagnostik';

  @override
  String get privacyLogsBody1 =>
      'LifeOS menyimpan log teknis di perangkat Anda untuk membantu mendiagnosis masalah.';

  @override
  String get privacyLogsBody2 =>
      'Detail log lokal dan pengiriman laporan kerusakan adalah pengaturan terpisah.';

  @override
  String get privacyDiagnosticsLogsLabel => 'Log diagnostik';

  @override
  String get privacyVerbosityQuiet => 'Ringkas';

  @override
  String get privacyVerbosityNormal => 'Normal';

  @override
  String get privacyVerbosityVerbose => 'Terperinci';

  @override
  String get privacyVerbosityHelp =>
      'Log ringkas hanya mencatat peringatan dan kesalahan. Log terperinci menambahkan detail untuk dukungan.';

  @override
  String get privacyCrashReportsTitle => 'Laporan kerusakan';

  @override
  String get privacyCrashReportsBody =>
      'Pelaporan kerusakan nonaktif sampai Anda mengaktifkannya secara eksplisit. Kolom pengguna dan email dihapus sebelum pengiriman; konteks kesalahan teknis mungkin tetap ada. Anda dapat menonaktifkannya lagi.';

  @override
  String get privacyCrashReportsToggle => 'Kirim laporan kerusakan opsional';

  @override
  String get privacyControlTitle => 'Kendali Anda';

  @override
  String get privacyControlBody1 => 'Hapus atau arsipkan data kapan saja';

  @override
  String get privacyControlBody2 => 'Ekspor atau pulihkan data Anda';

  @override
  String get privacyControlBody3 => 'Nonaktifkan sinkronisasi';

  @override
  String get privacyControlBody4 => 'Hapus log';

  @override
  String get privacyPolicyTitle => 'Kebijakan Privasi';

  @override
  String get privacyPolicyButton => 'Lihat Kebijakan Privasi';

  @override
  String get healthConnectAppleHealthDescription =>
      'Hubungkan ke Apple Health untuk sinkronisasi data otomatis';

  @override
  String get healthConnectHealthConnectDescription =>
      'Hubungkan ke Google Health Connect untuk sinkronisasi data otomatis';

  @override
  String healthConnectLastSync(String time) {
    return 'Sinkronisasi terakhir: $time';
  }

  @override
  String get healthConnectDataPermissions => 'Izin Data';

  @override
  String healthConnectPermissionDenied(String metric) {
    return 'Izin ditolak untuk $metric';
  }

  @override
  String get healthConnectConflictResolutionTitle =>
      'Penyelesaian Konflik Data';

  @override
  String get healthConnectConflictResolutionDescription =>
      'Ketika data manual dan otomatis tersedia untuk metrik yang sama:';

  @override
  String get healthConnectPreferAutomaticLabel => 'Utamakan otomatis (default)';

  @override
  String get healthConnectPreferAutomaticDescription =>
      'Menggunakan data wearable/API. Entri manual disimpan sebagai rujukan.';

  @override
  String get healthConnectPreferManualLabel => 'Utamakan manual';

  @override
  String get healthConnectPreferManualDescription =>
      'Entri manual mengesampingkan data otomatis ketika keduanya tersedia.';

  @override
  String get healthConnectMetricSteps => 'Langkah';

  @override
  String get healthConnectMetricWorkouts => 'Latihan';

  @override
  String get healthConnectMetricActiveMinutes => 'Menit Aktif';

  @override
  String get healthConnectMetricSleepDuration => 'Durasi Tidur';

  @override
  String get healthConnectMetricSleepStages => 'Tahap Tidur';

  @override
  String get healthConnectMetricRestingHeartRate => 'Detak Jantung Istirahat';

  @override
  String get healthConnectMetricHrv => 'HRV (RMSSD)';

  @override
  String get healthConnectMetricSpo2 => 'SpO2';

  @override
  String get healthConnectMetricBloodPressure => 'Tekanan Darah';

  @override
  String get quickAddTitle => 'Tambah Cepat';

  @override
  String quickAddDateLabel(String date) {
    return 'Tanggal: $date';
  }

  @override
  String get quickAddEmptyTitle => 'Tidak ada kategori disematkan';

  @override
  String get quickAddEmptyMessage =>
      'Sematkan kategori untuk menggunakan Tambah Cepat.';

  @override
  String get quickAddAddAllFilled => 'Tambah Semua yang Terisi';

  @override
  String get quickAddNothingToAdd => 'Tidak ada yang ditambahkan';

  @override
  String quickAddAddedEntries(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count',
      one: '$count',
    );
    return '$_temp0 entri ditambahkan';
  }

  @override
  String get quickAddInvalidNumber => 'Angka tidak valid';

  @override
  String get quickAddNoteTooltip => 'Catatan';

  @override
  String get quickAddDone => 'Selesai';

  @override
  String get quickAddTextLabel => 'Teks';

  @override
  String get quickAddValueLabel => 'Nilai';

  @override
  String get quickAddNoteLabel => 'Catatan';

  @override
  String quickAddAddedSingle(String title) {
    return 'Ditambahkan: $title';
  }

  @override
  String get quickAddAddButton => 'Tambah';

  @override
  String get quickAddUndo => 'URUNGKAN';

  @override
  String get quickAddUndone => 'Diurungkan';

  @override
  String get educationWeeklyReviewCoachEmpty =>
      'Saat Anda mencatat lebih banyak waktu belajar, mentor akan mulai memberikan saran pribadi berdasarkan data ini.';

  @override
  String get healthScoreEmptyMessage =>
      'Skor kesiapan Anda dihitung dari data kesehatan nyata Anda. Hubungkan Apple Health atau catat tidur/aktivitas/HRV — skor Anda akan muncul di sini.';

  @override
  String get healthScoreEmptyCta => 'Hubungkan data kesehatan';

  @override
  String get financeDeleteConfirmTitle => 'Hapus?';

  @override
  String get financeDeleteConfirmBody =>
      'Yakin ingin menghapus item ini? Tindakan ini tidak dapat dibatalkan.';

  @override
  String get financeDeleteCancel => 'Batal';

  @override
  String get financeDeleteConfirm => 'Hapus';

  @override
  String get healthStressHistoryEmpty => 'Belum ada entri stres';

  @override
  String get healthTrainingEmpty =>
      'Belum ada program latihan. Tambahkan yang pertama untuk memulai.';

  @override
  String get healthTrainingNewProgram => 'Program baru';

  @override
  String get healthTrainingEditProgram => 'Edit program';

  @override
  String get healthTrainingProgramName => 'Nama program';

  @override
  String get healthTrainingTypeStrength => 'Kekuatan';

  @override
  String get healthTrainingTypeCardio => 'Kardio';

  @override
  String get healthTrainingTypeStretch => 'Peregangan';

  @override
  String get healthTrainingTypeSport => 'Olahraga';

  @override
  String get healthTrainingWeeklyFrequency => 'Frekuensi mingguan';

  @override
  String get healthTrainingDurationMin => 'Durasi (menit)';

  @override
  String get healthTrainingIntensityLow => 'Rendah';

  @override
  String get healthTrainingIntensityModerate => 'Sedang';

  @override
  String get healthTrainingIntensityHigh => 'Tinggi';

  @override
  String get healthTrainingNotes => 'Catatan';

  @override
  String get healthTrainingActive => 'Aktif';

  @override
  String get healthTrainingCancel => 'Batal';

  @override
  String get healthTrainingSave => 'Simpan';

  @override
  String get healthTrainingUnnamed => 'Tanpa nama';

  @override
  String get healthTrainingPerWeekShort => 'x/minggu';

  @override
  String get healthTrainingMinutesShort => 'menit';

  @override
  String get healthNutritionEmpty =>
      'Belum ada rencana nutrisi. Tambahkan yang pertama untuk memulai.';

  @override
  String get healthNutritionAddPlan => 'Tambah rencana';

  @override
  String get healthNutritionNewPlan => 'Rencana baru';

  @override
  String get healthNutritionEditPlan => 'Edit rencana';

  @override
  String get healthNutritionPlanName => 'Nama rencana';

  @override
  String get healthNutritionTypeDaily => 'Harian';

  @override
  String get healthNutritionTypeWeekly => 'Mingguan';

  @override
  String get healthNutritionTargetCalories => 'Target kalori';

  @override
  String get healthNutritionProteinG => 'Protein (g)';

  @override
  String get healthNutritionCarbsG => 'Karbohidrat (g)';

  @override
  String get healthNutritionFatsG => 'Lemak (g)';

  @override
  String get healthNutritionMealsPerDay => 'Kali makan per hari';

  @override
  String healthNutritionMealsCount(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count',
      one: '$count',
    );
    return '$_temp0 kali makan';
  }

  @override
  String get healthNutritionNotes => 'Catatan';

  @override
  String get healthNutritionActive => 'Aktif';

  @override
  String get healthNutritionCancel => 'Batal';

  @override
  String get healthNutritionSave => 'Simpan';

  @override
  String get healthNutritionUnnamed => 'Tanpa nama';

  @override
  String get healthNutritionKcalShort => 'kkal';

  @override
  String get healthMedsEmpty =>
      'Belum ada obat atau suplemen. Tambahkan yang pertama untuk memulai.';

  @override
  String get healthMedsAddItem => 'Tambah obat / suplemen';

  @override
  String get healthMedsNewItem => 'Item baru';

  @override
  String get healthMedsEditItem => 'Edit item';

  @override
  String get healthMedsName => 'Nama';

  @override
  String get healthMedsTypeMedication => 'Obat';

  @override
  String get healthMedsTypeSupplement => 'Suplemen';

  @override
  String get healthMedsDose => 'Dosis';

  @override
  String get healthMedsFrequencyDaily => 'Harian';

  @override
  String get healthMedsFrequencyWeekly => 'Mingguan';

  @override
  String get healthMedsNotes => 'Catatan';

  @override
  String get healthMedsActive => 'Aktif';

  @override
  String get healthMedsCancel => 'Batal';

  @override
  String get healthMedsSave => 'Simpan';

  @override
  String get healthMedsUnnamed => 'Tanpa nama';

  @override
  String get healthRoutineEmpty =>
      'Belum ada rutinitas. Tambahkan yang pertama untuk memulai.';

  @override
  String get healthRoutineAddRoutine => 'Tambah rutinitas';

  @override
  String get healthRoutineNewRoutine => 'Rutinitas baru';

  @override
  String get healthRoutineEditRoutine => 'Edit rutinitas';

  @override
  String get healthRoutineName => 'Nama rutinitas';

  @override
  String get healthRoutineTypeDaily => 'Harian';

  @override
  String get healthRoutineTypeWeekly => 'Mingguan';

  @override
  String get healthRoutineCategoryHealth => 'Kesehatan';

  @override
  String get healthRoutineCategoryMindset => 'Pola Pikir';

  @override
  String get healthRoutineCategoryMobility => 'Mobilitas';

  @override
  String get healthRoutineCategoryRecovery => 'Pemulihan';

  @override
  String get healthRoutineNotes => 'Catatan';

  @override
  String get healthRoutineReminder => 'Pengingat';

  @override
  String get healthRoutineActive => 'Aktif';

  @override
  String get healthRoutineCancel => 'Batal';

  @override
  String get healthRoutineSave => 'Simpan';

  @override
  String get healthRoutineUnnamed => 'Tanpa nama';

  @override
  String get healthRecoveryScreenTitle => 'Pusat Pemulihan';

  @override
  String get healthRecoveryLogTooltip => 'Catat data tidur';

  @override
  String get healthRecoveryAasmDisclaimer =>
      'Penilaian tidur berdasarkan rekomendasi AASM. HRV dan detak jantung istirahat menggunakan tren dasar pribadi, bukan ambang universal.';

  @override
  String get healthRecoveryEmpty =>
      'Belum ada data pemulihan. Catat tidur, HRV, atau data detak jantung untuk melihat wawasan pemulihan Anda.';

  @override
  String get healthRecoveryEmptyCta => 'Catat data tidur';

  @override
  String get healthRecoverySleepError => 'Kesalahan memuat data tidur';

  @override
  String get healthRecoverySleepDurationTitle => 'Durasi Tidur';

  @override
  String healthRecoverySevenDayAvg(String hours) {
    return 'Rata-rata 7 hari: ${hours}j';
  }

  @override
  String get healthRecoveryMeetsAasm => 'Memenuhi AASM';

  @override
  String get healthRecoveryBelowAasm => 'Di bawah AASM (minimal 7j)';

  @override
  String get healthRecoverySleepDebtTitle => 'Utang Tidur (7 hari)';

  @override
  String healthRecoverySleepDebtValue(String hours) {
    return '$hours jam di bawah target AASM';
  }

  @override
  String get healthRecoveryHrvTitle => 'Nilai Dasar HRV (RMSSD)';

  @override
  String get healthRecoveryHrvNote =>
      'Nilai dasar pribadi 21 hari. Tidak menggunakan ambang universal.';

  @override
  String get healthRecoveryRhrTitle => 'Nilai Dasar Detak Jantung Istirahat';

  @override
  String get healthRecoveryRhrNote =>
      'Detak jantung istirahat yang meningkat di atas nilai dasar pribadi dapat menandakan pemulihan yang belum lengkap.';

  @override
  String get healthRecoveryUnitMs => 'ms';

  @override
  String get healthRecoveryUnitBpm => 'bpm';

  @override
  String healthRecoveryCurrentValue(String value, String unit) {
    return 'Saat ini: $value $unit';
  }

  @override
  String healthRecoveryBaselineValue(String value, String unit) {
    return 'Nilai dasar: $value $unit';
  }

  @override
  String get healthRecoveryReadinessTitle => 'Skor Kesiapan';

  @override
  String get healthStressScreenTitle => 'Stres & Pikiran';

  @override
  String get healthStressLogTooltip => 'Catat data stres';

  @override
  String get healthStressPss10Title => 'Kuesioner stres yang dirasakan PSS-10';

  @override
  String healthStressPss10LatestScore(int score) {
    return 'Skor Terbaru: $score/40';
  }

  @override
  String healthStressPss10Completed(String date) {
    return 'Diselesaikan: $date';
  }

  @override
  String get healthStressPss10Citation =>
      'PSS-10 mengukur stres yang dirasakan berdasarkan laporan diri. Ini tidak memberikan diagnosis atau batas skor.';

  @override
  String get healthStressDailyLogTitle => 'Catatan Stres Harian';

  @override
  String healthStressDailySummary(int count, String average) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count',
      one: '$count',
    );
    return 'Minggu ini: $_temp0 entri, $average';
  }

  @override
  String get healthStressDailyHint =>
      'Masukan harian cepat (0-10). Digunakan saat PSS-10 tidak tersedia.';

  @override
  String get healthStressLogToday => 'Catat Stres Hari Ini';

  @override
  String get healthStressBreathworkTitle => 'Latihan Napas & Meditasi';

  @override
  String healthStressBreathworkSessions(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count',
      one: '$count',
    );
    return '$_temp0 sesi minggu ini';
  }

  @override
  String get healthStressBreathworkNote =>
      'Penyesuaian perilaku: menambah hingga +5 pada skor stres (batas)';

  @override
  String get healthStressMoodTitle => 'Suasana Hati & Kognitif';

  @override
  String get healthStressMoodEmpty =>
      'Tidak ada entri suasana hati pada periode ini. Catat suasana hati dari layar Hari Ini.';

  @override
  String get healthStressMoodSummaryTitle => 'Ringkasan Suasana Hati';

  @override
  String healthStressMoodCount(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count',
      one: '$count',
    );
    return '$_temp0 entri suasana hati pada periode ini';
  }

  @override
  String get healthStressCorrelationTitle => 'Wawasan Korelasi';

  @override
  String get healthStressCorrelationEmpty =>
      'Korelasi Stres vs Tidur vs HRV akan muncul di sini saat data cukup tersedia.';

  @override
  String get healthStressCorrelationNote =>
      'Korelasi tidak menyiratkan sebab akibat. Ini hanya pola pengamatan.';

  @override
  String get healthPss10ResultDisclaimer =>
      'Skor ini mencerminkan stres yang Anda rasakan selama sebulan terakhir. Ini bukan diagnosis klinis. Jika Anda mengalami stres yang berat, pertimbangkan untuk berbicara dengan tenaga kesehatan.';

  @override
  String get healthPss10Reference =>
      'Rujukan: Cohen, S., Kamarck, T., & Mermelstein, R. (1983). A global measure of perceived stress. Journal of Health and Social Behavior, 24(4), 385-396.';

  @override
  String get healthPss10OptionNever => 'Tidak Pernah';

  @override
  String get healthPss10OptionAlmostNever => 'Hampir Tidak Pernah';

  @override
  String get healthPss10OptionSometimes => 'Kadang-kadang';

  @override
  String get healthPss10OptionFairlyOften => 'Cukup Sering';

  @override
  String get healthPss10OptionVeryOften => 'Sangat Sering';

  @override
  String get healthPss10Question1 =>
      'Dalam sebulan terakhir, seberapa sering Anda merasa kesal karena sesuatu yang terjadi secara tak terduga?';

  @override
  String get healthPss10Question2 =>
      'Dalam sebulan terakhir, seberapa sering Anda merasa tidak mampu mengendalikan hal-hal penting dalam hidup Anda?';

  @override
  String get healthPss10Question3 =>
      'Dalam sebulan terakhir, seberapa sering Anda merasa gugup dan stres?';

  @override
  String get healthPss10Question4 =>
      'Dalam sebulan terakhir, seberapa sering Anda merasa yakin akan kemampuan Anda menangani masalah pribadi?';

  @override
  String get healthPss10Question5 =>
      'Dalam sebulan terakhir, seberapa sering Anda merasa segala sesuatunya berjalan sesuai keinginan Anda?';

  @override
  String get healthPss10Question6 =>
      'Dalam sebulan terakhir, seberapa sering Anda merasa tidak mampu menangani semua hal yang harus Anda lakukan?';

  @override
  String get healthPss10Question7 =>
      'Dalam sebulan terakhir, seberapa sering Anda mampu mengendalikan hal-hal yang mengganggu dalam hidup Anda?';

  @override
  String get healthPss10Question8 =>
      'Dalam sebulan terakhir, seberapa sering Anda merasa menguasai keadaan?';

  @override
  String get healthPss10Question9 =>
      'Dalam sebulan terakhir, seberapa sering Anda merasa marah karena hal-hal di luar kendali Anda?';

  @override
  String get healthPss10Question10 =>
      'Dalam sebulan terakhir, seberapa sering Anda merasa kesulitan menumpuk begitu banyak hingga tidak mampu mengatasinya?';

  @override
  String get healthTimelinePreventiveTitle => 'Skrining Pencegahan';

  @override
  String get healthTimelineDueOverdue => 'Jatuh Tempo / Terlambat';

  @override
  String get healthTimelineUpcoming => 'Mendatang';

  @override
  String get healthTimelineHistory => 'Riwayat';

  @override
  String get healthTimelinePreventiveDisclaimer =>
      'Pengingat kesadaran kesehatan umum. Konsultasikan dengan tenaga kesehatan untuk rekomendasi pribadi.';

  @override
  String get healthAnalyticsCorrelationTitle => 'Matriks Korelasi';

  @override
  String get healthAnalyticsNeedsMoreData =>
      'Analisis memerlukan setidaknya beberapa minggu data';

  @override
  String get healthAnalyticsPerformanceTitle => 'Analisis Kinerja';

  @override
  String get healthAnalyticsNoPerformanceIssues =>
      'Tidak terdeteksi masalah kinerja';

  @override
  String get healthAnalyticsDeficiencyTitle => 'Deteksi Kekurangan';

  @override
  String get healthAnalyticsNoDeficiencies => 'Tidak terdeteksi kekurangan';

  @override
  String get healthAnalyticsInjuryTitle => 'Prediksi Cedera';

  @override
  String get healthAnalyticsLoadError => 'Tidak dapat memuat data';

  @override
  String get healthFitnessLoadError => 'Tidak dapat memuat data';

  @override
  String get educationAnalyticsEmpty =>
      'Belum ada aktivitas belajar. Analitik Anda muncul di sini setelah Anda menambah subjek dan mencatat sesi.';

  @override
  String get educationAnalyticsNoSubjects =>
      'Tidak ada sesi belajar tercatat dalam rentang ini.';

  @override
  String get educationAnalyticsError => 'Tidak dapat memuat analitik.';

  @override
  String get educationAnalyticsUnitHours => 'j';

  @override
  String get educationAnalyticsUnitDays => 'hari';

  @override
  String get trackersTitle => 'Pengukuran';

  @override
  String get trackersAddTooltip => 'Tambah pengukuran';

  @override
  String get trackersSegmentActive => 'Aktif';

  @override
  String get trackersSegmentArchived => 'Diarsipkan';

  @override
  String get trackersEmptyActive => 'Belum ada pengukuran.';

  @override
  String get trackersEmptyArchived => 'Tidak ada pengukuran diarsipkan.';

  @override
  String get trackersMenuEdit => 'Edit';

  @override
  String get trackersMenuPin => 'Sematkan';

  @override
  String get trackersMenuUnpin => 'Lepas sematan';

  @override
  String get trackersMenuMoveUp => 'Pindahkan sematan ke atas';

  @override
  String get trackersMenuMoveDown => 'Pindahkan sematan ke bawah';

  @override
  String get trackersMenuArchive => 'Arsipkan';

  @override
  String get trackersMenuUnarchive => 'Pulihkan dari arsip';

  @override
  String get trackersMaxPinned => 'Maksimal 6 sematan';

  @override
  String get trackersInvalidTarget => 'Nilai target tidak valid';

  @override
  String get trackersSheetNewTitle => 'Pengukuran Baru';

  @override
  String get trackersSheetEditTitle => 'Edit Pengukuran';

  @override
  String get trackersFieldTitle => 'Judul';

  @override
  String get trackersFieldValueType => 'Jenis nilai';

  @override
  String get trackersFieldUnit => 'Satuan (opsional)';

  @override
  String get trackersFieldEnableTarget => 'Aktifkan target';

  @override
  String get trackersFieldTargetValue => 'Nilai target';

  @override
  String get trackersFieldTargetDirection => 'Arah target';

  @override
  String get trackersFieldAggregation => 'Agregasi';

  @override
  String get trackersFieldScaleMin => 'Skala minimum';

  @override
  String get trackersFieldScaleMax => 'Skala maksimum';

  @override
  String get trackersFieldIcon => 'Ikon';

  @override
  String get trackersFieldColor => 'Warna';

  @override
  String get trackersDirectionAtLeast => 'Minimal';

  @override
  String get trackersDirectionAtMost => 'Maksimal';

  @override
  String get trackersDirectionExact => 'Persis';

  @override
  String get trackersAggregationSum => 'Jumlah';

  @override
  String get trackersAggregationAverage => 'Rata-rata';

  @override
  String get trackersAggregationLast => 'Terakhir';

  @override
  String get trackersButtonCancel => 'Batal';

  @override
  String get trackersButtonSave => 'Simpan';

  @override
  String get trackersTypeBoolean => 'Ya/Tidak';

  @override
  String get trackersTypeText => 'Teks';

  @override
  String get trackersTypeScale => 'Skala';

  @override
  String get trackersTypeNumeric => 'Numerik';

  @override
  String trackersTypeNumericWithUnit(String unit) {
    return 'Numerik ($unit)';
  }

  @override
  String get trackersIconFitness => 'Kebugaran';

  @override
  String get trackersIconFood => 'Makanan';

  @override
  String get trackersIconMoney => 'Uang';

  @override
  String get trackersIconRead => 'Baca';

  @override
  String get trackersIconMood => 'Suasana Hati';

  @override
  String get trackersIconWater => 'Air';

  @override
  String get trackersIconSleep => 'Tidur';

  @override
  String get trackersIconCheck => 'Centang';

  @override
  String get trackersIconStar => 'Bintang';

  @override
  String get trackersColorDefault => 'Default';

  @override
  String get trackersColorBlue => 'Biru';

  @override
  String get trackersColorGreen => 'Hijau';

  @override
  String get trackersColorOrange => 'Oranye';

  @override
  String get trackersColorPurple => 'Ungu';

  @override
  String get trackersColorPink => 'Merah Muda';

  @override
  String get trackersColorRed => 'Merah';

  @override
  String get trackersColorTeal => 'Hijau Kebiruan';

  @override
  String get trackerDetailDeletedEntriesTitle => 'Entri dihapus';

  @override
  String get trackerDetailDeletedEntriesEmpty =>
      'Tidak ada entri terhapus untuk dipulihkan.';

  @override
  String get trackerDetailRestoreEntry => 'Pulihkan';

  @override
  String get trackerDetailRestoreExplanation =>
      'Pemulihan menambahkan kembali nilai, tanggal, dan catatan yang sama ke pengukuran ini.';

  @override
  String get trackerDetailTitle => 'Pengukuran';

  @override
  String get trackerDetailNotFound => 'Pengukuran tidak ditemukan';

  @override
  String get trackerDetailAddEntryTooltip => 'Tambah entri';

  @override
  String get trackerDetailEmptyEntries => 'Belum ada entri.';

  @override
  String get trackerDetailMenuEdit => 'Edit';

  @override
  String get trackerDetailMenuDelete => 'Hapus';

  @override
  String get trackerDetailDeleteDialogTitle => 'Hapus entri?';

  @override
  String get trackerDetailDeleteDialogBody =>
      'Ini akan menghapus entri dari pengukuran Anda.';

  @override
  String get trackerDetailButtonCancel => 'Batal';

  @override
  String get trackerDetailButtonDelete => 'Hapus';

  @override
  String get trackerDetailButtonSave => 'Simpan';

  @override
  String get trackerDetailEntrySheetNewTitle => 'Entri Baru';

  @override
  String get trackerDetailEntrySheetEditTitle => 'Edit Entri';

  @override
  String get trackerDetailPickDate => 'Pilih tanggal';

  @override
  String get trackerDetailPickTime => 'Pilih waktu';

  @override
  String get trackerDetailEntryDone => 'Selesai';

  @override
  String trackerDetailEntryValueWithUnit(String unit) {
    return 'Nilai ($unit)';
  }

  @override
  String get trackerDetailEntryFieldText => 'Teks';

  @override
  String get trackerDetailEntryFieldValue => 'Nilai';

  @override
  String trackerDetailEntryFieldValueWithUnit(String unit) {
    return 'Nilai ($unit)';
  }

  @override
  String get trackerDetailEntryFieldNote => 'Catatan (opsional)';

  @override
  String get trackerDetailValueDone => 'Selesai';

  @override
  String get trackerDetailValueNotDone => 'Belum selesai';

  @override
  String get trackerDetailValueText => 'Teks';

  @override
  String get trackerDetailTypeBoolean => 'Ya/Tidak';

  @override
  String get trackerDetailTypeText => 'Teks';

  @override
  String get trackerDetailTypeScale => 'Skala';

  @override
  String get trackerDetailTypeNumeric => 'Numerik';

  @override
  String trackerDetailTypeNumericWithUnit(String unit) {
    return 'Numerik ($unit)';
  }

  @override
  String get archiveTitle => 'Pusat Arsip';

  @override
  String get archiveActionCancel => 'Batal';

  @override
  String get archiveActionSelect => 'Pilih';

  @override
  String get archiveSearchLabel => 'Cari kategori diarsipkan';

  @override
  String get archiveEmptyTitle => 'Tidak ada kategori diarsipkan';

  @override
  String get archiveEmptyMessage =>
      'Kategori yang diarsipkan akan muncul di sini.';

  @override
  String archiveArchivedOn(String date) {
    return 'Diarsipkan $date';
  }

  @override
  String get archiveMenuUnarchive => 'Pulihkan dari arsip';

  @override
  String get archiveMenuDeletePermanently => 'Hapus Permanen';

  @override
  String archiveSelectedCount(int count) {
    return 'Dipilih: $count';
  }

  @override
  String get archiveBulkDelete => 'Hapus';

  @override
  String archiveBulkUnarchive(int count) {
    return 'Pulihkan dari arsip ($count)';
  }

  @override
  String archiveUnarchiveOneTitle(String title) {
    return 'Pulihkan \"$title\" dari arsip?';
  }

  @override
  String get archiveUnarchiveManyTitle =>
      'Pulihkan kategori terpilih dari arsip?';

  @override
  String get archiveDialogCancel => 'Batal';

  @override
  String get archiveDialogUnarchive => 'Pulihkan dari arsip';

  @override
  String get archiveDialogDeletePermanently => 'Hapus Permanen';

  @override
  String archiveDeleteOneTitle(String title) {
    return 'Hapus \"$title\" secara permanen?';
  }

  @override
  String get archiveDeleteOneBody =>
      'Tindakan ini tidak dapat dibatalkan. Pengukuran ini, beserta entri dan rencananya, akan dihapus. Penghapusan cloud memerlukan koneksi dan tetap tertunda sampai dikonfirmasi.';

  @override
  String archiveDeleteManyTitle(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count',
      one: '$count',
    );
    return 'Hapus $_temp0 kategori secara permanen?';
  }

  @override
  String get archiveDeleteManyBody =>
      'Tindakan ini tidak dapat dibatalkan. Pengukuran-pengukuran ini, beserta entri dan rencananya, akan dihapus. Penghapusan cloud memerlukan koneksi dan tetap tertunda sampai dikonfirmasi.';

  @override
  String get archiveRemotePending =>
      'Penghapusan cloud belum dikonfirmasi. Hubungkan ke internet dan coba lagi.';

  @override
  String get archiveDeletedLocally =>
      'Dihapus dari perangkat ini. Penghapusan cloud tertunda.';

  @override
  String get archiveRemoteConfirmed => 'Penghapusan cloud dikonfirmasi.';

  @override
  String get archiveSelectionChanged =>
      'Arsip telah berubah. Tinjau pilihan Anda dan coba lagi.';

  @override
  String get archiveSnackRestored => 'Dipulihkan';

  @override
  String get archiveSnackDeleted => 'Dihapus secara permanen';

  @override
  String archiveSnackDeletedMany(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count',
      one: '$count',
    );
    return '$_temp0 kategori dihapus secara permanen';
  }

  @override
  String get archiveDateToday => 'hari ini';

  @override
  String get archiveDateYesterday => 'kemarin';

  @override
  String archiveDateDaysAgo(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count',
      one: '$count',
    );
    return '$_temp0 hari lalu';
  }

  @override
  String archiveDateOn(int year, int month, int day) {
    return 'pada $day/$month/$year';
  }

  @override
  String get exportTitle => 'Ekspor';

  @override
  String get exportSectionFormat => 'Format';

  @override
  String get exportSectionCategory => 'Kategori';

  @override
  String get exportSectionDateRange => 'Rentang tanggal';

  @override
  String get exportSectionPreview => 'Pratinjau';

  @override
  String get exportAllCategories => 'Semua kategori';

  @override
  String exportCategoryArchivedSuffix(String title) {
    return '$title (diarsipkan)';
  }

  @override
  String get exportFieldCategory => 'Kategori';

  @override
  String get exportIncludeArchived => 'Sertakan kategori diarsipkan';

  @override
  String get exportRangeCustom => 'Khusus';

  @override
  String exportPreviewWillExport(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count',
      one: '$count',
    );
    return 'Akan diekspor: $_temp0 entri';
  }

  @override
  String exportPreviewSkipped(int count) {
    return 'Data tidak valid dilewati: $count';
  }

  @override
  String exportPreviewRange(String start, String end) {
    return 'Rentang: $start → $end';
  }

  @override
  String exportPreviewCategory(String label) {
    return 'Kategori: $label';
  }

  @override
  String get exportButtonExport => 'Ekspor ke file';

  @override
  String get exportButtonExporting => 'Mengekspor...';

  @override
  String get exportLastPathTitle => 'Jalur ekspor terakhir';

  @override
  String get exportCopyPath => 'Salin jalur';

  @override
  String get exportSnackPathCopied => 'Jalur disalin';

  @override
  String get exportErrorTitle => 'Ekspor gagal';

  @override
  String get exportSnackFailed => 'Ekspor gagal';

  @override
  String get exportSnackDone => 'Diekspor';

  @override
  String get searchTitle => 'Cari';

  @override
  String searchTabEntries(int count) {
    return 'Entri ($count)';
  }

  @override
  String searchTabCategories(int count) {
    return 'Kategori ($count)';
  }

  @override
  String get searchLoadingTitle => 'Memuat';

  @override
  String get searchLoadingMessage => 'Menyiapkan pencarian…';

  @override
  String get searchTypeToSearchTitle => 'Ketik untuk mencari';

  @override
  String get searchEntriesHint =>
      'Cari entri berdasarkan catatan, nilai, atau kategori.';

  @override
  String get searchCategoriesHint => 'Cari kategori berdasarkan judul.';

  @override
  String get searchNoResultsTitle => 'Tidak ada hasil';

  @override
  String get searchNoResultsMessage => 'Coba pencarian lain.';

  @override
  String get searchAreasOffNote =>
      'Catatan dalam kategori memori yang nonaktif tidak ikut dicari.';

  @override
  String get searchAreasOffOpen => 'Buka setelan memori';

  @override
  String searchShowingLatest(int count) {
    return 'Menampilkan $count terbaru (persempit pencarian untuk melihat lebih banyak)';
  }

  @override
  String get searchFieldLabel => 'Cari';

  @override
  String get searchFilterAll => 'Semua';

  @override
  String get searchFilterCustom => 'Khusus';

  @override
  String get searchIncludeArchived => 'Sertakan yang diarsipkan';

  @override
  String get searchFieldCategory => 'Kategori';

  @override
  String get searchAllCategories => 'Semua kategori';

  @override
  String get searchCategoryArchived => 'Diarsipkan';

  @override
  String get searchCategoryActive => 'Aktif';

  @override
  String get searchErrorTitle => 'Gagal memuat pencarian';

  @override
  String get healthLogsTitle => 'Log aplikasi';

  @override
  String get healthLogsLoadingTitle => 'Memuat log';

  @override
  String get healthLogsLoadingMessage => 'Mengambil log aplikasi terbaru...';

  @override
  String get healthLogsErrorTitle => 'Gagal memuat log';

  @override
  String get healthLogsRetry => 'Coba Lagi';

  @override
  String get healthLogsFilterAll => 'Semua';

  @override
  String get healthLogsFilterError => 'Kesalahan';

  @override
  String get healthLogsFilterWarn => 'Peringatan';

  @override
  String get healthLogsFilterInfo => 'Info';

  @override
  String get healthLogsCopy => 'Salin';

  @override
  String get healthLogsExport => 'Ekspor';

  @override
  String get healthLogsClear => 'Hapus';

  @override
  String healthLogsShowingLatest(int count) {
    return 'Menampilkan $count terbaru';
  }

  @override
  String get healthLogsEmptyTitle => 'Belum ada log';

  @override
  String get healthLogsEmptyMessage => 'Log aplikasi akan muncul di sini.';

  @override
  String get healthLogsEmptyFilterTitle => 'Tidak ada log untuk filter ini';

  @override
  String get healthLogsEmptyFilterMessage => 'Coba filter lain.';

  @override
  String get healthLogsSnackCopied => 'Disalin';

  @override
  String get healthLogsExportUnsupported => 'Ekspor belum didukung';

  @override
  String healthLogsExportedTo(String path) {
    return 'Diekspor ke $path';
  }

  @override
  String get healthLogsExportFailed => 'Ekspor gagal';

  @override
  String get healthLogsClearDialogTitle => 'Hapus semua log aplikasi?';

  @override
  String get healthLogsClearDialogBody =>
      'Ini akan menghapus semua log aplikasi secara permanen.';

  @override
  String get healthLogsDialogCancel => 'Batal';

  @override
  String get healthLogsDialogClear => 'Hapus';

  @override
  String get healthLogsSnackCleared => 'Log dihapus';

  @override
  String get calendarTitle => 'Arsip';

  @override
  String get calendarEmptyDay => 'Tidak ada entri untuk hari tersebut.';

  @override
  String get calendarUnknownLabel => 'Tidak diketahui';

  @override
  String calendarKcal(int calories) {
    return '$calories kkal';
  }

  @override
  String monthlyTitle(int year, String month) {
    return 'Bulanan • $year-$month';
  }

  @override
  String get monthlyPrevTooltip => 'Sblm';

  @override
  String get monthlyNextTooltip => 'Berikutnya';

  @override
  String monthlyBestStreak(int count) {
    return 'Rentetan terbaik: $count';
  }

  @override
  String get monthlyWeekdayMon => 'Sen';

  @override
  String get monthlyWeekdayTue => 'Sel';

  @override
  String get monthlyWeekdayWed => 'Rab';

  @override
  String get monthlyWeekdayThu => 'Kam';

  @override
  String get monthlyWeekdayFri => 'Jum';

  @override
  String get monthlyWeekdaySat => 'Sab';

  @override
  String get monthlyWeekdaySun => 'Min';

  @override
  String monthlyDayDone(int done, int total) {
    return 'Selesai: $done/$total';
  }

  @override
  String templatesMetaMarkerCount(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count',
      one: '$count',
    );
    return '$_temp0 penanda';
  }

  @override
  String templatesMetaMinutes(int minutes) {
    return '$minutes menit';
  }

  @override
  String templatesMetaHours(int hours) {
    String _temp0 = intl.Intl.pluralLogic(
      hours,
      locale: localeName,
      other: '$hours',
      one: '$hours',
    );
    return '$_temp0 jam';
  }

  @override
  String templatesMetaWeeks(int weeks) {
    String _temp0 = intl.Intl.pluralLogic(
      weeks,
      locale: localeName,
      other: '$weeks',
      one: '$weeks',
    );
    return '$_temp0 minggu';
  }

  @override
  String templatesMetaDaysPerWeek(int days) {
    String _temp0 = intl.Intl.pluralLogic(
      days,
      locale: localeName,
      other: '$days',
      one: '$days',
    );
    return '$_temp0 hari / minggu';
  }

  @override
  String get templatesMetaFastCycle => 'Siklus cepat';

  @override
  String get templatesMetaSustainable => 'Berkelanjutan';

  @override
  String get templatesMetaLowCarbGrams => '< 100 g karbohidrat';

  @override
  String get templatesMetaMinuteRange => '45-60 menit';

  @override
  String get templatesMetaDaily => 'Harian';

  @override
  String get templatesDomainBloodwork => 'Darah';

  @override
  String get templatesDomainBreathing => 'Pernapasan';

  @override
  String get templatesDomainRoutine => 'Rutinitas';

  @override
  String get templatesDomainDiet => 'Pola Makan';

  @override
  String get templatesDomainWorkout => 'Latihan Fisik';

  @override
  String get templatesDomainSleep => 'Tidur';

  @override
  String get templatesBreathingBoxTitle => 'Pernapasan kotak';

  @override
  String get templatesBreathingBoxTagline => 'Keseimbangan dan fokus';

  @override
  String get templatesBreathing478Title => 'Teknik 4-7-8';

  @override
  String get templatesBreathing478Tagline => 'Tenang sebelum tidur';

  @override
  String get templatesBreathingCoherentTitle => 'Pernapasan koheren';

  @override
  String get templatesBreathingCoherentTagline => 'Variabilitas detak jantung';

  @override
  String get templatesBreathingTriangleTitle => 'Pernapasan segitiga';

  @override
  String get templatesBreathingTriangleTagline => 'Awal yang sederhana';

  @override
  String get templatesBreathingExtendedTitle => 'Embusan napas panjang';

  @override
  String get templatesBreathingExtendedTagline => 'Aktivasi parasimpatis';

  @override
  String get templatesBreathingWimHofTitle => 'Wim Hof';

  @override
  String get templatesBreathingWimHofTagline => 'Energi dan ketahanan';

  @override
  String get templatesRoutineMorningTitle => 'Rutinitas pagi';

  @override
  String get templatesRoutineMorningTagline => 'Awal hari yang ideal';

  @override
  String get templatesRoutineEveningTitle => 'Rutinitas malam';

  @override
  String get templatesRoutineEveningTagline => 'Beristirahat dan bersiap';

  @override
  String get templatesRoutineDeepWorkTitle => 'Sesi kerja mendalam';

  @override
  String get templatesRoutineDeepWorkTagline => 'Sesi fokus 90 menit';

  @override
  String get templatesDietMediterraneanTitle => 'Pola makan Mediterania';

  @override
  String get templatesDietMediterraneanTagline =>
      'Seimbang untuk jangka panjang';

  @override
  String get templatesDietLowCarbTitle => 'Rendah karbohidrat';

  @override
  String get templatesDietLowCarbTagline => 'Kendali gula darah';

  @override
  String get templatesDietFasting168Title => 'Puasa intermiten 16/8';

  @override
  String get templatesDietFasting168Tagline => 'Fleksibilitas metabolik';

  @override
  String get templatesWorkoutPplTitle => 'Push / Pull / Legs';

  @override
  String get templatesWorkoutPplTagline => 'Hipertrofi klasik';

  @override
  String get templatesWorkoutFullBodyTitle => 'Seluruh tubuh';

  @override
  String get templatesWorkoutFullBodyTagline => 'Tingkat pemula';

  @override
  String get templatesWorkoutZone2Title => 'Kardio Zona 2';

  @override
  String get templatesWorkoutZone2Tagline => 'Kapasitas mitokondria';

  @override
  String get templatesSleepHygieneTitle => 'Protokol kebiasaan tidur sehat';

  @override
  String get templatesSleepHygieneTagline => 'Reset sirkadian';

  @override
  String get templatesSleepBlueLightTitle => 'Pembatasan cahaya biru';

  @override
  String get templatesSleepBlueLightTagline => 'Perlindungan melatonin';

  @override
  String get todayMoodTrendEmpty =>
      'Belum ada entri suasana hati. Mulai dengan mencatat hari ini.';

  @override
  String get todayMoodSaveError => 'Tidak dapat menyimpan. Silakan coba lagi.';

  @override
  String get todayMoodEmotionHappy => 'Bahagia';

  @override
  String get todayMoodEmotionPeaceful => 'Damai';

  @override
  String get todayMoodEmotionMotivated => 'Termotivasi';

  @override
  String get todayMoodEmotionWorried => 'Khawatir';

  @override
  String get todayMoodEmotionStressed => 'Stres';

  @override
  String get todayMoodEmotionTired => 'Lelah';

  @override
  String get todayMoodEmotionSad => 'Sedih';

  @override
  String get todayMoodEmotionAngry => 'Marah';

  @override
  String get todayMoodEmotionFocused => 'Fokus';

  @override
  String get todayMoodEmotionJoyful => 'Gembira';

  @override
  String get todayMoodEmotionGrateful => 'Bersyukur';

  @override
  String get todayMoodEmotionAnxious => 'Cemas';

  @override
  String get todayMoodTriggerWork => 'Pekerjaan';

  @override
  String get todayMoodTriggerFamily => 'Keluarga';

  @override
  String get todayMoodTriggerHealth => 'Kesehatan';

  @override
  String get todayMoodTriggerMoney => 'Uang';

  @override
  String get todayMoodTriggerRelationship => 'Hubungan';

  @override
  String get todayMoodTriggerSleep => 'Tidur';

  @override
  String get todayMoodTriggerOther => 'Lainnya';

  @override
  String get lifeMeditationOutlineNote =>
      'Ini kerangka program — jalani langkah-langkah di atas sesuai laju Anda sendiri.';

  @override
  String get financePortfolioEmptyTitle => 'Anda belum menambahkan aset.';

  @override
  String get financePortfolioEmptyBody =>
      'Masukkan nilai terkini aset yang Anda miliki; kekayaan bersih dan alokasi Anda akan muncul di sini.';

  @override
  String get financePortfolioAddAssetButton => 'Tambah aset';

  @override
  String get financePortfolioFormAddTitle => 'Tambah aset';

  @override
  String get financePortfolioFormEditTitle => 'Edit aset';

  @override
  String get financePortfolioFieldName => 'Nama aset';

  @override
  String get financePortfolioFieldType =>
      'Jenis (mis. uang tunai, emas, reksa dana)';

  @override
  String get financePortfolioFieldValue => 'Nilai terkini';

  @override
  String get financeFormSaveButton => 'Simpan';

  @override
  String get financeFormDeleteButton => 'Hapus';

  @override
  String get financeAssetTypeOther => 'lainnya';

  @override
  String get financeBudgetEmptyTitle => 'Anda belum menambahkan anggaran.';

  @override
  String get financeBudgetEmptyBody =>
      'Tetapkan batas bulanan per kategori; pengeluaran Anda dihitung secara otomatis dari transaksi nyata.';

  @override
  String get financeBudgetAddButton => 'Tambah anggaran';

  @override
  String financeBudgetOfTotal(String total) {
    return '/ $total anggaran';
  }

  @override
  String financeBudgetConsumedPct(int percent) {
    return '$percent% digunakan';
  }

  @override
  String get financeBudgetFormAddTitle => 'Tambah anggaran';

  @override
  String get financeBudgetFormEditTitle => 'Edit anggaran';

  @override
  String get financeBudgetFieldCategory => 'Kategori';

  @override
  String get financeBudgetFieldLimit => 'Batas bulanan';

  @override
  String get financeGoalsEmptyTitle => 'Anda belum menambahkan target.';

  @override
  String get financeGoalsEmptyBody =>
      'Tetapkan target tabungan; kami akan melacak kemajuan dan perkiraan waktu selesainya.';

  @override
  String get financeGoalsAddButton => 'Tambah target';

  @override
  String financeGoalsActiveAverage(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count',
      one: '$count',
    );
    return '$_temp0 target aktif · rata-rata';
  }

  @override
  String get financeGoalsEtaCompleted => 'selesai';

  @override
  String financeGoalsEtaMonths(int months, String amount) {
    String _temp0 = intl.Intl.pluralLogic(
      months,
      locale: localeName,
      other: '$months',
      one: '$months',
    );
    return '~$_temp0 bulan · $amount/bulan';
  }

  @override
  String get financeGoalsEtaNoContribution =>
      'kontribusi bulanan belum ditetapkan';

  @override
  String get financeGoalsFormAddTitle => 'Tambah target';

  @override
  String get financeGoalsFormEditTitle => 'Edit target';

  @override
  String get financeGoalsFieldName => 'Nama target';

  @override
  String get financeGoalsFieldTarget => 'Jumlah target';

  @override
  String get financeGoalsFieldCurrent => 'Jumlah saat ini';

  @override
  String get financeGoalsFieldMonthly => 'Kontribusi bulanan';

  @override
  String get financeSubsEmptyTitle => 'Anda belum menambahkan langganan.';

  @override
  String get financeSubsEmptyBody =>
      'Tambahkan langganan aktif Anda; lihat total biaya bulanan di satu tempat.';

  @override
  String get financeSubsAddSubscriptionButton => 'Tambah langganan';

  @override
  String financeSubsActiveCount(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count',
      one: '$count',
    );
    return '$_temp0 langganan aktif';
  }

  @override
  String get financeSubsPerMonth => '/ bln';

  @override
  String get financeSubsPerYear => '/ thn';

  @override
  String get financeSubsFormAddTitle => 'Tambah langganan';

  @override
  String get financeSubsFormEditTitle => 'Edit langganan';

  @override
  String get financeSubsFieldName => 'Nama';

  @override
  String get financeSubsFieldAmount => 'Jumlah';

  @override
  String get financeSubsFieldCategory => 'Kategori (mis. hiburan)';

  @override
  String get financeSubsPeriodMonthly => 'Bulanan';

  @override
  String get financeSubsPeriodYearly => 'Tahunan';

  @override
  String get diagnosticsTopBarLabel => 'Pengaturan · Diagnostik';

  @override
  String get diagnosticsTitle => 'Diagnostik';

  @override
  String get diagnosticsIntro =>
      'File ini berisi informasi teknis dan log terbaru; digunakan untuk pemecahan masalah.';

  @override
  String get diagnosticsGenerating => 'Membuat...';

  @override
  String get diagnosticsGenerateExport => 'Buat & Ekspor';

  @override
  String get diagnosticsExportFailed => 'Ekspor gagal';

  @override
  String get diagnosticsExportSuccess => 'Diagnostik diekspor';

  @override
  String get diagnosticsLastGenerated => 'Terakhir dibuat';

  @override
  String get diagnosticsCopyPath => 'Salin jalur';

  @override
  String get diagnosticsPathCopied => 'Jalur disalin';

  @override
  String get aiJournalTitle => 'Entri Cepat';

  @override
  String get aiJournalInstruction =>
      'Ceritakan apa yang Anda lakukan hari ini dan saya akan mencatatnya.';

  @override
  String get aiJournalHint =>
      'mis. \"Latihan selama 45 menit, makan salad ayam ~500 kalori, minum 2L air, belajar matematika selama 30 menit\"';

  @override
  String get aiJournalSubmitButton => 'Analisis & Catat';

  @override
  String get aiJournalStatusAnalyzing => 'Menganalisis…';

  @override
  String get aiJournalStatusApplying => 'Menerapkan…';

  @override
  String get aiJournalStatusCancelled => 'Dibatalkan.';

  @override
  String get aiJournalNothingApplied =>
      'Tidak ada yang dapat disimpan — teks Anda masih di sini. Coba lagi atau catat secara manual.';

  @override
  String aiJournalStatusApplied(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count',
      one: '$count',
    );
    return '$_temp0 tindakan diterapkan';
  }

  @override
  String get aiJournalCloudDisabled =>
      'AI belum diaktifkan. Teks Anda dipertahankan; entri manual tetap tersedia.';

  @override
  String get healthNoTrainingYet =>
      'Belum ada latihan tercatat. Gunakan tombol tambah untuk mencatat sesi pertama Anda.';

  @override
  String get healthNoBodyDataYet => 'Belum ada data komposisi tubuh.';

  @override
  String get healthNoNutritionYet =>
      'Belum ada nutrisi tercatat. Gunakan tombol tambah untuk mencatat makanan pertama Anda.';

  @override
  String get healthNoMealsLogged => 'Belum ada makanan tercatat hari ini.';

  @override
  String get healthBiologyTopBarLabel => 'Kesehatan · Biologi';

  @override
  String get healthNoVitalsYet =>
      'Belum ada pengukuran tanda vital. Gunakan tombol tambah untuk mencatat pengukuran pertama Anda.';

  @override
  String get healthNoBloodPanelYet => 'Belum ada panel darah tercatat.';

  @override
  String get healthNoNutrientPanelYet => 'Belum ada panel nutrisi tercatat.';

  @override
  String get healthSupplementStackTitle => 'Suplemen hari ini';

  @override
  String get archivedCatsTitle => 'Kategori Diarsipkan';

  @override
  String get archivedCatsEmptyTitle => 'Tidak ada judul diarsipkan';

  @override
  String get archivedCatsEmptyMessage =>
      'Arsipkan kategori untuk melihatnya di sini.';

  @override
  String get archivedCatsErrorTitle => 'Gagal memuat kategori diarsipkan';

  @override
  String get archivedCatsErrorMessage => 'Silakan coba lagi.';

  @override
  String archivedCatsUnitLabel(String unit) {
    return 'Satuan: $unit';
  }

  @override
  String get archivedCatsUnarchiveTooltip => 'Pulihkan dari arsip';

  @override
  String get archivedCatsUnarchivedSnack => 'Kategori dipulihkan dari arsip';

  @override
  String get archivedCatsActionFailedSnack => 'Tindakan gagal';

  @override
  String get archivedCatsTypeBoolean => 'Ya/Tidak';

  @override
  String get archivedCatsTypeText => 'Teks';

  @override
  String get archivedCatsTypeScale => 'Skala';

  @override
  String get archivedCatsTypeNumeric => 'Numerik';

  @override
  String get sysRecoverySecurityWarning => 'PERINGATAN KEAMANAN';

  @override
  String get sysRecoveryDbFailed => 'Database tidak dapat dibuka.';

  @override
  String get sysRecoveryKeyAccessUnavailable =>
      'Aplikasi tidak dapat mengakses kunci keamanan data Anda saat ini. Coba lagi saat penyimpanan aman tersedia, atau hubungi dukungan. Mereset data lokal tidak akan memulihkan akses kunci.';

  @override
  String get sysRecoveryTemporaryFault =>
      'Data Anda masih ada di ponsel ini. Kosongkan ruang penyimpanan atau tunggu sebentar, lalu coba lagi. Jika masalah berlanjut, hubungi dukungan.';

  @override
  String get sysRecoveryResetUnfinished =>
      'Reset belum selesai. Sebagian data mungkin sudah terhapus. Jika dilanjutkan, sisanya akan dihapus.';

  @override
  String get sysRecoveryFaultPersists =>
      'Aplikasi tidak dapat membuka data Anda pada beberapa kali mulai. Data masih ada di ponsel ini. Mulai ulang ponsel terlebih dahulu, perbarui aplikasi, lalu coba lagi. Jika tidak membantu, hubungi dukungan, atau reset dan mulai dari awal.';

  @override
  String sysRecoveryKeyMissingBody(String feature) {
    return 'Data Anda masih ada di ponsel ini, tetapi kunci keamanannya tidak ikut terbawa saat ponsel dicadangkan atau diganti.\n\nDi ponsel lama Anda, perbarui aplikasi lalu buat file pemindahan dengan “$feature” di Pengaturan. Atau siapkan ulang ponsel ini dari cadangan komputer yang terenkripsi.\n\nJika Anda tidak lagi memiliki ponsel lama, data ini tidak dapat dibuka. Anda dapat mengatur ulang dan memulai dari awal.';
  }

  @override
  String sysRecoveryKeyMissingBodyAndroid(String feature) {
    return 'Data Anda masih ada di ponsel ini, tetapi kunci keamanannya tidak ikut terbawa saat ponsel dicadangkan atau diganti.\n\nDi ponsel lama Anda, perbarui aplikasi lalu buat file pemindahan dengan “$feature” di Pengaturan.\n\nJika Anda tidak lagi memiliki ponsel lama, data ini tidak dapat dibuka. Anda dapat mengatur ulang dan memulai dari awal.';
  }

  @override
  String get sysRecoveryKeyMissingResetNote =>
      'Mereset akan menghapus permanen data di ponsel ini. Tindakan ini tidak dapat dibatalkan.';

  @override
  String get sysRecoveryRetry => 'Coba lagi';

  @override
  String get sysRecoveryResetLocalDestructive =>
      'Reset data lokal (menghapus data)';

  @override
  String get sysRecoveryResetTitle => 'Reset Semua Data Lokal?';

  @override
  String get sysRecoveryResetWarning =>
      'Ini akan menghapus secara PERMANEN semua data kesehatan, keuangan, dan pribadi lokal Anda.';

  @override
  String get sysRecoveryResetIrreversible =>
      'Tindakan ini tidak dapat dibatalkan.';

  @override
  String get sysRecoveryCancel => 'Batal';

  @override
  String get sysRecoveryResetEverything => 'RESET SEMUANYA';

  @override
  String get sysRecoveryConfirmTitle => 'Konfirmasi Reset';

  @override
  String sysRecoveryTypeToConfirm(String token) {
    return 'Ketik \"$token\" untuk mengonfirmasi:';
  }

  @override
  String get sysRecoveryConfirm => 'Konfirmasi';

  @override
  String get safeRecoveryCriticalError => 'KESALAHAN KRITIS';

  @override
  String get safeRecoveryHeadline => 'Terjadi kesalahan.';

  @override
  String get safeRecoveryQuote =>
      '\"LifeOS tidak dapat melanjutkan dengan aman. Coba mulai ulang aplikasi.\"';

  @override
  String get safeRecoveryRestart => 'Mulai ulang aplikasi';

  @override
  String get safeRecoveryResetLocal => 'Reset data lokal';

  @override
  String get safeRecoveryResetDialogTitle => 'Atur ulang data?';

  @override
  String get safeRecoveryResetDialogBody =>
      'Semua data lokal akan dihapus. Tindakan ini tidak dapat dibatalkan.';

  @override
  String get safeRecoveryResetDialogCancel => 'Batal';

  @override
  String get safeRecoveryResetDialogConfirm => 'Reset';

  @override
  String get backFabLabel => 'Kembali';

  @override
  String get dosedTagAdd => 'Tambah';

  @override
  String get aiConfirmReviewTitle => 'Tinjau Hasil AI';

  @override
  String get aiConfirmActionsTitle => 'Konfirmasi Tindakan';

  @override
  String aiConfirmConfidence(int percent) {
    return 'Keyakinan: $percent%';
  }

  @override
  String get aiConfirmCancel => 'Batal';

  @override
  String aiConfirmApplyActions(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'Terapkan $count tindakan',
      one: 'Terapkan $count tindakan',
      zero: 'Terapkan tindakan',
    );
    return '$_temp0';
  }

  @override
  String get lifeGoalActiveGoalsEmpty =>
      'Belum ada target aktif. Buat target pertama Anda di atas.';

  @override
  String get educationPomodoroFocusTip =>
      'Lindungi waktu fokus Anda — kerjakan tugas tersulit dalam sesi ini dan tunda gangguan untuk nanti.';

  @override
  String get educationPomodoroFocusLabel => 'Sesi fokus';

  @override
  String get educationPomodoroBreakLabel => 'Istirahat';

  @override
  String get educationPomodoroSessionsEmpty =>
      'Belum ada catatan belajar hari ini.';

  @override
  String get educationPomodoroCourseLabel => 'SUBJEK';

  @override
  String get educationPomodoroCoursePick => 'Pilih subjek';

  @override
  String get educationPomodoroNoCourses =>
      'Tambahkan subjek terlebih dahulu agar waktu fokus Anda tersimpan dan muncul dalam analitik.';

  @override
  String get educationPomodoroAddCourse => 'Tambah subjek';

  @override
  String educationPomodoroUnsavedBlocks(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count sesi fokus yang selesai tidak dapat disimpan.',
      one: '1 sesi fokus yang selesai tidak dapat disimpan.',
    );
    return '$_temp0';
  }

  @override
  String get educationPomodoroSavedToday => 'Disimpan hari ini';

  @override
  String get educationPomodoroStatusDone => 'selesai';

  @override
  String educationPomodoroDurationMinutes(int minutes) {
    return '$minutes menit';
  }

  @override
  String educationPomodoroDurationHoursMinutes(int hours, int minutes) {
    return '${hours}j ${minutes}mnt';
  }

  @override
  String get stressLevelOptimal => 'Optimal – Siap';

  @override
  String get stressLevelLow => 'Stres Rendah';

  @override
  String get stressLevelModerate => 'Beban Sedang';

  @override
  String get stressLevelHigh => 'Beban Tinggi';

  @override
  String get stressLevelOverreached => 'Melebihi Kapasitas';

  @override
  String get stressFactorHrv => 'HRV (RMSSD)';

  @override
  String get stressFactorRestingHr => 'Detak Jantung Istirahat';

  @override
  String get stressFactorSleepDebt => 'Utang Tidur';

  @override
  String get stressFactorTrainingLoad => 'Beban Latihan';

  @override
  String get stressFactorNasaTlx => 'Subjektif (NASA-TLX)';

  @override
  String get recoveryLevelReady => 'Siap';

  @override
  String get recoveryLevelModerate => 'Sedang';

  @override
  String get recoveryLevelFatigued => 'Kelelahan';

  @override
  String get recoveryLevelRest => 'Istirahat';

  @override
  String get recoveryRecHrvBelowBaseline =>
      'HRV di bawah nilai dasar, pertimbangkan hari yang ringan';

  @override
  String get recoveryRecHrvSuppressed => 'HRV jauh menurun, utamakan istirahat';

  @override
  String recoveryRecRestingHrElevated(int bpm) {
    return 'Detak jantung istirahat naik $bpm bpm';
  }

  @override
  String recoveryRecLowSleep(String hours) {
    return 'Tidur hanya ${hours}j tadi malam';
  }

  @override
  String recoveryRecSleepDebt(String hours) {
    return 'Utang tidur terakumulasi ${hours}j';
  }

  @override
  String get recoveryRecHighTrainingLoad =>
      'Beban latihan tinggi belakangan ini, pantau pemulihan';

  @override
  String get recoveryRecGood => 'Pemulihan tampak baik, siap berlatih';

  @override
  String get financeTodayNoTransactions => 'Tidak ada transaksi hari ini.';

  @override
  String get categoriesHeading => 'Kategori';

  @override
  String get brainMoodSaveFailed => 'Tidak dapat menyimpan. Silakan coba lagi.';

  @override
  String get brainMoodScaleVeryBad => 'sangat buruk';

  @override
  String get brainMoodScaleBad => 'buruk';

  @override
  String get brainMoodScaleOkay => 'cukup';

  @override
  String get brainMoodScaleGood => 'baik';

  @override
  String get brainMoodScaleVeryGood => 'sangat baik';

  @override
  String get brainEnergyScaleVeryLow => 'sangat rendah';

  @override
  String get brainEnergyScaleLow => 'rendah';

  @override
  String get brainEnergyScaleMedium => 'sedang';

  @override
  String get brainEnergyScaleHigh => 'tinggi';

  @override
  String get brainEnergyScaleVeryHigh => 'sangat tinggi';

  @override
  String get brainCycleSaveFailed =>
      'Tidak dapat menyimpan. Silakan coba lagi.';

  @override
  String get brainCyclePhaseBlurbMenstrual =>
      'Awal siklus. Beri ruang untuk diri Anda.';

  @override
  String get brainCyclePhaseBlurbFollicular =>
      'Energi meningkat. Saat yang baik untuk hal baru.';

  @override
  String get brainCyclePhaseBlurbOvulation => 'Masa energi puncak.';

  @override
  String get brainCyclePhaseBlurbLuteal => 'Fase melambat. Utamakan istirahat.';

  @override
  String get brainCyclePhaseMenstrual => 'Menstruasi';

  @override
  String get brainCyclePhaseFollicular => 'Folikular';

  @override
  String get brainCyclePhaseOvulation => 'Ovulasi';

  @override
  String get brainCyclePhaseLuteal => 'Luteal';

  @override
  String get onboardingRecoAddFailed =>
      'Tidak dapat menambahkan. Silakan coba lagi.';

  @override
  String onboardingRecoAddedWithProgram(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count',
      one: '$count',
    );
    return '✓ $_temp0 rutinitas + 1 program ditambahkan';
  }

  @override
  String onboardingRecoAddedRoutinesOnly(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count',
      one: '$count',
    );
    return '✓ $_temp0 rutinitas ditambahkan';
  }

  @override
  String get onboardingRecoProgramSleepReset7 => 'Reset Tidur 7 Hari';

  @override
  String get onboardingRecoProgramMorningReset21 => 'Reset Pagi 21 Hari';

  @override
  String get onboardingRecoProgramHabit66 => 'Kebiasaan Baru 66 Hari';

  @override
  String get todayHydrationAddButton => 'Tambah';

  @override
  String get healthInsightSleepDebtTitle => 'Utang Tidur Terakumulasi';

  @override
  String healthInsightSleepDebtReason(String hours) {
    return 'Utang tidur $hours jam terdeteksi selama seminggu terakhir. AASM menyarankan minimal 7 jam/malam.';
  }

  @override
  String get healthInsightSleepDebtStep1 =>
      'Upayakan tambahan tidur 30-60 menit selama beberapa malam berikutnya';

  @override
  String get healthInsightSleepDebtStep2 =>
      'Pertahankan jadwal tidur yang konsisten';

  @override
  String get healthInsightSleepDebtStep3 =>
      'Batasi waktu layar 1 jam sebelum tidur';

  @override
  String get healthInsightLoadSpikeTitle => 'Lonjakan Beban Latihan';

  @override
  String healthInsightLoadSpikeReason(int percent) {
    return 'Beban latihan mingguan meningkat $percent% dibanding minggu lalu. Kenaikan beban yang cepat dapat meningkatkan risiko cedera.';
  }

  @override
  String get healthInsightLoadSpikeStep1 =>
      'Pertimbangkan sesi yang lebih ringan atau hari pemulihan aktif';

  @override
  String get healthInsightLoadSpikeStep2 =>
      'Pantau kelelahan yang tidak biasa atau rasa tidak nyaman pada sendi';

  @override
  String get healthInsightLoadSpikeStep3 =>
      'Naikkan beban latihan secara bertahap sebesar 10-15% per minggu';

  @override
  String get healthInsightStressHighTitle => 'Stres Tinggi Terdeteksi';

  @override
  String healthInsightStressHighReason(int score) {
    return 'Skor stres Anda $score/100.';
  }

  @override
  String get healthInsightStressHighStep1 =>
      'Coba latihan pernapasan selama 5 menit';

  @override
  String get healthInsightStressHighStep2 =>
      'Berjalan singkat di luar ruangan jika memungkinkan';

  @override
  String get healthInsightStressHighStep3 =>
      'Pertimbangkan mencatat penyebab stres untuk meningkatkan kesadaran';

  @override
  String get healthInsightNutritionTitle => 'Nutrisi Tidak Sesuai Target';

  @override
  String healthInsightNutritionReason(int score) {
    return 'Skor kepatuhan nutrisi Anda $score/100.';
  }

  @override
  String get healthInsightNutritionStep1 =>
      'Tinjau target kalori dan makro Anda';

  @override
  String get healthInsightNutritionStep2 =>
      'Rencanakan makanan untuk 2-3 hari ke depan';

  @override
  String get healthInsightNutritionStep3 =>
      'Fokus pada asupan protein terlebih dahulu jika pencatatan terasa sulit';

  @override
  String get healthInsightCardioTitle => 'Metrik Kardiometabolik';

  @override
  String get healthInsightCardioReason =>
      'Beberapa indikator kardiometabolik berada di luar rentang normal.';

  @override
  String healthInsightCardioReasonBloodPressure(
    String systolic,
    String diastolic,
  ) {
    return 'Rata-rata tekanan darah Anda $systolic/$diastolic mmHg berada di luar rentang normal.';
  }

  @override
  String healthInsightCardioReasonHba1c(String value) {
    return 'HbA1c Anda $value berada di luar rentang normal.';
  }

  @override
  String healthInsightCardioReasonBoth(
    String systolic,
    String diastolic,
    String hba1c,
  ) {
    return 'Rata-rata tekanan darah Anda $systolic/$diastolic mmHg dan HbA1c Anda $hba1c berada di luar rentang normal.';
  }

  @override
  String get healthInsightCardioStep1 =>
      'Diskusikan tren ini dengan tenaga kesehatan Anda';

  @override
  String get healthInsightCardioStep2 => 'Lanjutkan pemantauan rutin';

  @override
  String get healthInsightCardioDisclaimer =>
      'Ini bukan diagnosis medis. Konsultasikan dengan tenaga kesehatan untuk penafsiran klinis.';

  @override
  String get healthInsightSystemStrainTitleHigh => 'Beban Sistem Tinggi';

  @override
  String get healthInsightSystemStrainTitleElevated => 'Beban Sistem Meningkat';

  @override
  String healthInsightSystemStrainReason(int score, String factor) {
    return 'Skor beban gabungan: $score/100. $factor';
  }

  @override
  String get healthInsightSystemStrainFallbackFactor =>
      'Beberapa sinyal stres terdeteksi.';

  @override
  String get healthInsightSystemStrainStep1 =>
      'Utamakan tidur minimal 8 jam malam ini';

  @override
  String get healthInsightSystemStrainStep2 =>
      'Pertimbangkan hari istirahat atau pemulihan aktif';

  @override
  String get healthInsightSystemStrainStep3 =>
      'Kurangi asupan kafein dan stimulan';

  @override
  String get healthInsightAutonomicTitle => 'Aktivitas Simpatis Meningkat';

  @override
  String get healthInsightAutonomicStep1 =>
      'Latih napas dalam atau pernapasan kotak (pola 4-7-8)';

  @override
  String get healthInsightAutonomicStep2 =>
      'Batasi latihan intensitas tinggi untuk sementara';

  @override
  String get healthInsightAutonomicStep3 =>
      'Fokus pada aktivasi parasimpatis: berjalan di alam, meditasi';

  @override
  String get healthInsightCardioRiskTitle => 'Risiko Kardiometabolik Meningkat';

  @override
  String healthInsightCardioRiskReason(int score, String factor) {
    return 'Skor risiko: $score/100. $factor';
  }

  @override
  String get healthInsightCardioRiskFallbackFactor =>
      'Beberapa faktor risiko teridentifikasi.';

  @override
  String get healthInsightCardioRiskStep1 =>
      'Diskusikan profil risiko dengan tenaga kesehatan Anda';

  @override
  String get healthInsightCardioRiskStep2 =>
      'Fokus pada faktor yang dapat diubah: olahraga, pola makan, pengelolaan stres';

  @override
  String get healthInsightCrpSpikeTitle => 'Lonjakan Peradangan Terdeteksi';

  @override
  String get healthInsightCrpSpikeStep1 =>
      'Pantau gejala dan catat penyakit yang dialami';

  @override
  String get healthInsightCrpSpikeStep2 =>
      'Pastikan istirahat dan pemulihan cukup';

  @override
  String get healthInsightCrpSpikeStep3 =>
      'Pertimbangkan tes CRP lanjutan dalam 2-4 minggu';

  @override
  String healthInsightScreeningOverdueTitle(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count Skrining Jatuh Tempo',
      one: '1 Skrining Jatuh Tempo',
    );
    return '$_temp0';
  }

  @override
  String healthInsightScreeningOverdueReason(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other:
          'Anda memiliki $count skrining pencegahan yang mungkin sudah perlu dijadwalkan.',
      one:
          'Anda memiliki 1 skrining pencegahan yang mungkin sudah perlu dijadwalkan.',
    );
    return '$_temp0';
  }

  @override
  String get healthInsightScreeningOverdueStep1 =>
      'Tinjau jadwal skrining di Linimasa Kesehatan';

  @override
  String get healthInsightScreeningOverdueStep2 =>
      'Jadwalkan pemeriksaan yang terlambat dengan tenaga kesehatan Anda';

  @override
  String get healthInsightScreeningOverdueDisclaimer =>
      'Pengingat kesadaran umum. Tenaga kesehatan Anda menentukan jadwal skrining yang sebenarnya.';

  @override
  String healthInsightDimensionScoreReason(int score) {
    return 'Skor: $score/100.';
  }

  @override
  String get healthInsightFitnessLowTitle => 'Kebugaran Perlu Perhatian';

  @override
  String get healthInsightFitnessModerateTitle =>
      'Kebugaran Dapat Ditingkatkan';

  @override
  String get healthInsightStrengthLowTitle => 'Kekuatan Perlu Perhatian';

  @override
  String get healthInsightStrengthModerateTitle =>
      'Kekuatan Dapat Ditingkatkan';

  @override
  String get healthInsightSleepLowTitle => 'Tidur Perlu Perhatian';

  @override
  String get healthInsightSleepModerateTitle => 'Tidur Dapat Ditingkatkan';

  @override
  String get healthInsightNutritionLowTitle => 'Nutrisi Perlu Perhatian';

  @override
  String get healthInsightNutritionModerateTitle =>
      'Nutrisi Dapat Ditingkatkan';

  @override
  String get healthInsightStressLowTitle => 'Stres Perlu Perhatian';

  @override
  String get healthInsightStressModerateTitle => 'Stres Dapat Dikurangi';

  @override
  String get healthInsightCardiometabolicLowTitle =>
      'Kardiometabolik Perlu Perhatian';

  @override
  String get healthInsightCardiometabolicModerateTitle =>
      'Kardiometabolik Dapat Ditingkatkan';

  @override
  String get healthInsightFitnessActionStep1 =>
      'Upayakan minimal 150 menit aktivitas sedang per minggu (WHO)';

  @override
  String get healthInsightFitnessActionStep2 =>
      'Mulai dengan sesi berjalan 10 menit dan tingkatkan bertahap';

  @override
  String get healthInsightStrengthActionStep1 =>
      'Targetkan minimal 2 hari latihan kekuatan per minggu (WHO)';

  @override
  String get healthInsightStrengthActionStep2 =>
      'Fokus pada gerakan majemuk untuk kelompok otot utama';

  @override
  String get healthInsightSleepActionStep1 =>
      'Upayakan minimal 7 jam per malam (AASM)';

  @override
  String get healthInsightSleepActionStep2 =>
      'Jaga jadwal tidur yang konsisten';

  @override
  String get healthInsightNutritionActionStep1 =>
      'Catat makanan secara konsisten agar pelacakan lebih baik';

  @override
  String get healthInsightNutritionActionStep2 =>
      'Fokus mencapai target protein terlebih dahulu';

  @override
  String get healthInsightStressActionStep1 =>
      'Tinjau catatan stres terbaru Anda';

  @override
  String get healthInsightStressActionStep2 =>
      'Coba latihan napas atau meditasi 5 menit setiap hari';

  @override
  String get healthInsightCardiometabolicActionStep1 =>
      'Lanjutkan pemantauan rutin';

  @override
  String get healthInsightCardiometabolicActionStep2 =>
      'Konsultasikan penafsiran dengan tenaga kesehatan';

  @override
  String get screeningAnnualCheckupTitle => 'Pemeriksaan Kesehatan Tahunan';

  @override
  String get screeningAnnualCheckupRationale =>
      'Disarankan setiap tahun untuk semua orang dewasa.';

  @override
  String get screeningBloodPanelTitle => 'Panel Darah Tahunan';

  @override
  String get screeningBloodPanelRationale =>
      'Tes darah menyeluruh tahunan untuk pelacakan nilai dasar.';

  @override
  String get screeningDentalTitle => 'Pemeriksaan Gigi';

  @override
  String get screeningDentalRationale =>
      'Disarankan setiap 6 bulan untuk kesehatan mulut.';

  @override
  String get screeningEyeExamTitle => 'Pemeriksaan Mata';

  @override
  String get screeningEyeExamRationale =>
      'Pemeriksaan mata disarankan setiap 1-2 tahun.';

  @override
  String get screeningEyeExamRationaleSenior =>
      'Pemeriksaan mata tahunan disarankan untuk orang dewasa berusia minimal 60 tahun.';

  @override
  String get screeningBloodPressureTitle => 'Pemeriksaan Tekanan Darah';

  @override
  String get screeningBloodPressureRationale =>
      'Pemantauan tekanan darah rutin disarankan untuk semua orang dewasa.';

  @override
  String get screeningLipidPanelTitle => 'Panel Lipid';

  @override
  String get screeningLipidPanelRationale =>
      'Skrining lipid setiap 4-6 tahun untuk orang dewasa di bawah 40 tahun.';

  @override
  String get screeningLipidPanelRationaleSenior =>
      'Tes lipid tahunan disarankan untuk orang dewasa berusia minimal 40 tahun.';

  @override
  String get screeningDiabetesTitle =>
      'Skrining Diabetes (HbA1c/Glukosa Puasa)';

  @override
  String get screeningDiabetesRationale =>
      'Skrining diabetes disarankan setiap 3 tahun untuk orang dewasa berusia minimal 35 tahun.';

  @override
  String get screeningColonTitle => 'Skrining Kanker Kolorektal';

  @override
  String get screeningColonRationale =>
      'Skrining kolorektal disarankan mulai usia 45 tahun.';

  @override
  String get screeningSkinTitle => 'Skrining Kanker Kulit';

  @override
  String get screeningSkinRationale => 'Pemeriksaan kulit tahunan disarankan.';

  @override
  String get healthAnalyticsEmpty =>
      'Data kesehatan belum cukup untuk analitik. Saat Anda mulai mencatat aktivitas, tidur, dan nutrisi, wawasan pribadi akan muncul di sini.';

  @override
  String get genericError => 'Terjadi kesalahan. Silakan coba lagi.';

  @override
  String get paywallUpgradeCta => 'Tingkatkan';

  @override
  String paywallFeaturePremiumLabel(String label) {
    return '$label · Premium';
  }

  @override
  String get paywallLabelMonthlySummary => 'Ringkasan Bulanan';

  @override
  String get paywallLabelHealthAnalytics => 'Analitik Kesehatan';

  @override
  String get paywallLabelEducationAnalytics => 'Analitik Pendidikan';

  @override
  String get appShellOfflineBanner =>
      'Luring — perubahan Anda sedang disimpan secara lokal';

  @override
  String get paywallLabelAiJournal => 'Jurnal AI';

  @override
  String get lifeJournalSaveFailed =>
      'Tidak dapat menyimpan — teks Anda masih di kotak, coba lagi.';

  @override
  String get paywallLabelTrackers => 'Pengukuran';

  @override
  String get paywallLabelCrossDomain => 'Wawasan Lintas Bidang';

  @override
  String get paywallLabelZReport => 'Laporan Z';

  @override
  String unitMinutesShort(String value) {
    return '$value menit';
  }

  @override
  String get unitHourShort => 'j';

  @override
  String unitMinutesRange(String logged, String target) {
    return '$logged / $target menit';
  }

  @override
  String unitDaysShort(String value) {
    return '$value hari';
  }

  @override
  String unitHoursMinutesShort(String hours, String minutes) {
    return '${hours}j ${minutes}m';
  }

  @override
  String get routineTypeAvoidLabel => 'Berhenti';

  @override
  String get bloodCategoryHematology => 'Hematologi';

  @override
  String get bloodCategoryMetabolic => 'Metabolik';

  @override
  String get bloodCategoryLipid => 'Lipid';

  @override
  String get bloodCategoryLiver => 'Hati';

  @override
  String get bloodCategoryKidney => 'Ginjal';

  @override
  String get bloodCategoryThyroid => 'Tiroid';

  @override
  String get bloodCategoryHormone => 'Hormon';

  @override
  String get bloodCategoryVitamin => 'Vitamin';

  @override
  String get bloodCategoryMineral => 'Mineral';

  @override
  String get bloodCategoryInflammation => 'Peradangan';

  @override
  String get bloodCategoryCardiac => 'Jantung';

  @override
  String get meditationLevelBeginner => 'Pemula';

  @override
  String get meditationLevelIntermediate => 'Menengah';

  @override
  String get meditationLevelAdvanced => 'Mahir';

  @override
  String get meditationProg1Title => 'Kesadaran Penuh 7 Hari';

  @override
  String get meditationProg1Style => 'Kesadaran Penuh';

  @override
  String get meditationProg1Duration => '7 hari × 10 menit';

  @override
  String get meditationProg1Desc =>
      'Kembali ke napas, pemindaian tubuh, menyadari momen kini.';

  @override
  String get meditationProg1S1 => 'Hari 1 — Hanya bernapas (10 menit)';

  @override
  String get meditationProg1S2 => 'Hari 2 — Pemindaian tubuh (10 menit)';

  @override
  String get meditationProg1S3 => 'Hari 3 — Mengamati pikiran (12 menit)';

  @override
  String get meditationProg1S4 => 'Hari 4 — Kesadaran suara (10 menit)';

  @override
  String get meditationProg1S5 => 'Hari 5 — Meditasi berjalan (15 menit)';

  @override
  String get meditationProg1S6 => 'Hari 6 — Kesadaran terbuka (15 menit)';

  @override
  String get meditationProg1S7 => 'Hari 7 — Syukur + niat (12 menit)';

  @override
  String get meditationProg2Title => 'Metta (Cinta Kasih)';

  @override
  String get meditationProg2Style => 'Cinta Kasih';

  @override
  String get meditationProg2Duration => '14 hari × 12 menit';

  @override
  String get meditationProg2Desc =>
      'Mengirimkan kasih sayang terlebih dahulu kepada diri sendiri, lalu orang tercinta, kemudian semua orang.';

  @override
  String get meditationProg2S1 => 'Minggu 1 — Kasih untuk diri sendiri';

  @override
  String get meditationProg2S2 =>
      'Minggu 2 — Untuk orang tercinta, orang asing, dan semua orang';

  @override
  String get meditationProg3Title => 'Program Latihan Napas';

  @override
  String get meditationProg3Style => 'Pranayama';

  @override
  String get meditationProg3Duration => '21 hari × 15 menit';

  @override
  String get meditationProg3Desc =>
      'Teknik 4-7-8, pernapasan kotak, dan napas bergantian lubang hidung.';

  @override
  String get meditationProg3S1 => 'Minggu 1 — Pernapasan 4-7-8';

  @override
  String get meditationProg3S2 => 'Minggu 2 — Pernapasan kotak (4-4-4-4)';

  @override
  String get meditationProg3S3 =>
      'Minggu 3 — Nadi Shodhana (bergantian lubang hidung)';

  @override
  String get meditationProg4Title => 'Meditasi Tidur';

  @override
  String get meditationProg4Style => 'Yoga Nidra';

  @override
  String get meditationProg4Duration => 'Fleksibel × 20 menit';

  @override
  String get meditationProg4Desc =>
      'Relaksasi seluruh tubuh di tempat tidur, beralih perlahan ke tidur.';

  @override
  String get meditationProg4S1 => 'Pemindaian tubuh (20 menit)';

  @override
  String get meditationProg4S2 => 'Rotasi Yoga Nidra (20 menit)';

  @override
  String get meditationProg4S3 => 'Menghitung + napas (15 menit)';

  @override
  String get meditationProg5Title => 'Membangun Fokus';

  @override
  String get meditationProg5Style => 'Konsentrasi';

  @override
  String get meditationProg5Duration => '30 hari × 12 menit';

  @override
  String get meditationProg5Desc =>
      'Fokus pada satu titik dan perhatian berkelanjutan.';

  @override
  String get meditationProg5S1 => 'Minggu 1 — Menatap nyala lilin';

  @override
  String get meditationProg5S2 => 'Minggu 2 — Pengulangan mantra';

  @override
  String get meditationProg5S3 => 'Minggu 3 — Menghitung (1-10)';

  @override
  String get meditationProg5S4 => 'Minggu 4 — Perhatian terbuka';

  @override
  String get meditationProg6Title => 'Vipassana (Wawasan)';

  @override
  String get meditationProg6Style => 'Wawasan';

  @override
  String get meditationProg6Duration => '60 hari × 30 menit';

  @override
  String get meditationProg6Desc =>
      'Mengamati sifat pikiran dan perasaan yang selalu berubah.';

  @override
  String get meditationProg6S1 => 'Bulan 1 — Anapana (kesadaran napas)';

  @override
  String get meditationProg6S2 => 'Bulan 2 — Vipassana (sensasi tubuh)';

  @override
  String legalLastUpdated(String date) {
    return 'Terakhir diperbarui: $date';
  }

  @override
  String get legalPrivacyTitle => 'Kebijakan Privasi';

  @override
  String get legalPrivacyUpdatedDate => '30 Desember 2026';

  @override
  String get legalPrivacyContact =>
      'Untuk permintaan penghapusan, portabilitas data, atau keberatan: support@yulalab.com — dijawab dalam 30 hari berdasarkan GDPR/KVKK.';

  @override
  String get legalPrivacyS1Heading => '1. Data yang kami kumpulkan';

  @override
  String get legalPrivacyS1P1 =>
      'LifeOS terutama memproses data kesehatan, keuangan, pendidikan, dan kehidupan Anda di perangkat Anda. Jika Anda membuat akun, alamat email dan catatan autentikasi Anda disimpan di Supabase. Aplikasi menggunakan pengenal perangkat yang dibuat secara acak untuk membedakan instalasi dan konflik sinkronisasi.';

  @override
  String get legalPrivacyS1P2 => 'Data yang dapat dikumpulkan:';

  @override
  String get legalPrivacyS1P3 => '• Akun: email, kata sandi yang di-hash';

  @override
  String get legalPrivacyS1P4 =>
      '• Kesehatan: catatan tidur, latihan, nutrisi, obat, dan tanda vital yang Anda masukkan sendiri. Dengan izin Anda, LifeOS hanya membaca langkah, tidur, dan latihan dari Apple Health / Health Connect; hari menstruasi hanya dibaca jika Anda mengizinkannya secara terpisah di pelacakan siklus. LifeOS tidak menulis apa pun ke aplikasi tersebut.';

  @override
  String get legalPrivacyS1P5 =>
      '• Keuangan: catatan transaksi, anggaran, target, dan langganan';

  @override
  String get legalPrivacyS1P6 => '• Kehidupan: kebiasaan, jurnal, syukur, visi';

  @override
  String get legalPrivacyS1P7 =>
      '• Diagnostik: laporan kesalahan Sentry hanya dikirim jika Anda mengaktifkan pelaporan kerusakan secara eksplisit. Kolom pengguna dan email dihapus sebelum pengiriman; konteks teknis perangkat, sistem operasi, dan kesalahan mungkin tetap ada.';

  @override
  String get legalPrivacyS1P8 =>
      '• AI: pemrosesan teks daring memerlukan persetujuan terpisah untuk setiap permintaan. Persetujuan menampilkan teks terpilih, tanggal rujukan lokal bila ada, penyedia, dan model. Persetujuan sinkronisasi cloud tidak mengizinkan berbagi dengan AI.';

  @override
  String get legalPrivacyS1P9 =>
      '• Pengenal teknis: pengenal perangkat yang dibuat secara acak, versi aplikasi, dan informasi status sinkronisasi';

  @override
  String get legalPrivacyS2Heading => '2. Penyimpanan data';

  @override
  String get legalPrivacyS2P1 =>
      'LifeOS menyimpan catatan di penyimpanan aplikasi lokal. Perlindungan bergantung pada platform dan jenis penyimpanan; Pengaturan Otak menampilkan status penyimpanan saat ini. Sinkronisasi cloud opsional nonaktif sampai Anda mengaktifkannya.';

  @override
  String get legalPrivacyS2P2 =>
      'Jika Anda mengaktifkan sinkronisasi cloud secara eksplisit, konten pelacak yang didukung, pengenal perangkat, dan stempel waktu dikirim ke Supabase. Akses dibatasi oleh identitas akun dan Row Level Security; tidak ada jaminan mutlak atas akses atau ketersediaan sistem daring.';

  @override
  String get legalPrivacyS3Heading => '3. Layanan pihak ketiga';

  @override
  String get legalPrivacyS3P1 =>
      '• Supabase (akun + sinkronisasi opsional): memproses email dan catatan autentikasi, serta konten pelacak yang didukung dan kolom sinkronisasi teknis saat sinkronisasi diaktifkan.';

  @override
  String get legalPrivacyS3P2 =>
      '• AI daring opsional dan memerlukan persetujuan terpisah atas teks persis untuk setiap permintaan. Pencatatan manual berfungsi tanpa AI.';

  @override
  String get legalPrivacyS3P3 =>
      '• Sentry (diagnostik opsional): dapat mengirim peristiwa kesalahan dan kinerja hanya jika Anda mengaktifkan pelaporan kerusakan secara eksplisit. Pelacakan sesi otomatis nonaktif; kolom pengguna dan email dihapus, sedangkan konteks teknis mungkin tetap ada.';

  @override
  String get legalPrivacyS3P4 =>
      '• Apple App Store / Google Play Billing: pengelolaan langganan.';

  @override
  String get legalPrivacyS3P5 =>
      '• Apple Health / Health Connect: hanya membaca dengan izin Anda.';

  @override
  String get legalPrivacyS4Heading => '4. Penggunaan data AI';

  @override
  String get legalPrivacyS4P1 =>
      'Saat AI daring tersedia, teks yang disetujui melewati gateway LifeOS terautentikasi ke penyedia yang disebutkan dalam persetujuan. Hanya teks terpilih dan tanggal rujukan yang diperlukan yang dikirim; catatan tersimpan, audio, dan foto tidak dilampirkan secara otomatis. Pengenal permintaan, pengenal akun/sesi, stempel waktu kuota, dan penghitung token/biaya disimpan oleh gateway untuk kontrol akses dan penggunaan; prompt mentah dan balasan model tidak disimpan dalam buku kuotanya. Pemrosesan oleh penyedia tunduk pada ketentuan penyedia yang berlaku. Pencatatan manual lokal tidak memerlukan AI atau sinkronisasi cloud.';

  @override
  String get legalPrivacyS5Heading => '5. Hak GDPR / KVKK Anda';

  @override
  String get legalPrivacyS5P1 =>
      'Berdasarkan GDPR dan KVKK, Anda memiliki hak berikut:';

  @override
  String get legalPrivacyS5P2 =>
      '• Mengakses data Anda dan meminta salinan (Saya → Ekspor)';

  @override
  String get legalPrivacyS5P3 => '• Memperbaiki data Anda';

  @override
  String get legalPrivacyS5P4 =>
      '• Meminta penghapusan akun dan data Anda (Pengaturan → Akun → Hapus akun saya secara permanen atau langkah penghapusan web). Hasil lokal tidak membuktikan penghapusan jarak jauh; tunggu konfirmasi terpisah. Tanda terima penghapusan, log kesalahan layanan, catatan keamanan atau audit, serta riwayat penagihan toko aplikasi dapat disimpan jika diperlukan secara operasional atau hukum.';

  @override
  String get legalPrivacyS5P5 => '• Menolak pemrosesan';

  @override
  String get legalPrivacyS5P6 =>
      '• Memindahkan data Anda ke layanan lain (ekspor JSON)';

  @override
  String get legalPrivacyS6Heading => '6. Privasi anak';

  @override
  String get legalPrivacyS6P1 =>
      'LifeOS hanya untuk orang dewasa. Anda harus berusia 18 tahun atau lebih untuk menggunakannya.';

  @override
  String get legalPrivacyS7Heading => '7. Perubahan';

  @override
  String get legalPrivacyS7P1 =>
      'Saat kebijakan ini berubah, kami akan mengirim notifikasi dalam aplikasi. Untuk perubahan signifikan, kami akan meminta persetujuan Anda lagi.';

  @override
  String get legalTermsTitle => 'Ketentuan Layanan';

  @override
  String get legalTermsUpdatedDate => '20 Oktober 2026';

  @override
  String get legalTermsContact =>
      'Untuk pertanyaan hukum dan keluhan: support@yulalab.com';

  @override
  String get legalTermsS1Heading => '1. Deskripsi layanan';

  @override
  String get legalTermsS1P1 =>
      'LifeOS adalah sistem operasi kehidupan pribadi yang membantu Anda melacak data kesehatan, keuangan, pendidikan, kehidupan, dan kendaraan dalam satu aplikasi. Aplikasi ini hanya untuk informasi — BUKAN saran medis, keuangan, atau hukum.';

  @override
  String get legalTermsS2Heading => '2. Tanggung jawab akun';

  @override
  String get legalTermsS2P1 =>
      'Keamanan akun adalah tanggung jawab Anda. Jaga kerahasiaan kata sandi Anda. Beri tahu kami sesegera mungkin jika akun Anda digunakan tanpa izin.';

  @override
  String get legalTermsS3Heading => '3. Langganan dan biaya';

  @override
  String get legalTermsS3P1 =>
      'Fitur inti LifeOS gratis. Nama paket, periode penagihan, harga, dan ketersediaan penjualan yang tersedia persis seperti yang ditampilkan oleh antarmuka pembelian resmi App Store atau Google Play saat pembelian. Pembelian lama juga dapat dikenali untuk pemulihan atau migrasi; dokumen ini bukan penawaran paket tertentu.';

  @override
  String get legalTermsS3P2 =>
      'Langganan diperpanjang otomatis sesuai harga, periode penagihan, dan ketentuan perpanjangan yang ditampilkan oleh toko aplikasi Anda. Kelola atau batalkan perpanjangan sebelum tanggal penagihan berikutnya sesuai ketentuan toko tersebut. Menghapus LifeOS atau akun LifeOS Anda tidak otomatis membatalkan langganan toko aplikasi.';

  @override
  String get legalTermsS3P3 =>
      'Gunakan toko aplikasi tempat Anda membeli untuk mengelola langganan atau meminta pengembalian dana. Apple: https://support.apple.com/118428 dan https://support.apple.com/118223. Google Play: https://support.google.com/googleplay/answer/7018481 dan https://support.google.com/googleplay/answer/2479637. Kelayakan pengembalian dana dan aturan pembatalan berbeda menurut negara atau wilayah. Hak wajib Anda berdasarkan hukum tetap tidak terpengaruh.';

  @override
  String get legalTermsS4Heading => '4. Penggunaan yang dilarang';

  @override
  String get legalTermsS4P1 => 'Menggunakan LifeOS untuk hal berikut dilarang:';

  @override
  String get legalTermsS4P2 => '• Aktivitas ilegal';

  @override
  String get legalTermsS4P3 => '• Akses tanpa izin ke data pengguna lain';

  @override
  String get legalTermsS4P4 => '• Rekayasa balik layanan';

  @override
  String get legalTermsS4P5 =>
      '• Spam, pembuatan akun palsu, pengambilan data otomatis';

  @override
  String get legalTermsS5Heading => '5. Penafian medis / keuangan';

  @override
  String get legalTermsS5P1 =>
      'Saran kesehatan dan wawasan AI LifeOS hanya untuk informasi. Konsultasikan kondisi medis dengan dokter dan keputusan keuangan dengan penasihat keuangan.';

  @override
  String get legalTermsS6Heading => '6. Batasan tanggung jawab';

  @override
  String get legalTermsS6P1 =>
      'LifeOS disediakan \"sebagaimana adanya\". Tidak ada jaminan layanan berjalan tanpa gangguan atau kesalahan. Kami tidak bertanggung jawab atas kehilangan data atau kerugian langsung maupun tidak langsung — pencadangan rutin disarankan.';

  @override
  String get legalTermsS7Heading => '7. Pengakhiran';

  @override
  String get legalTermsS7P1 =>
      'Jika Anda melanggar ketentuan ini, kami berhak menangguhkan atau menutup akun Anda. Anda juga dapat menghapus akun kapan saja (Pengaturan → Akun → Hapus akun saya secara permanen).';

  @override
  String get legalTermsS8Heading => '8. Hukum yang berlaku';

  @override
  String get legalTermsS8P1 =>
      'Ketentuan ini diatur oleh hukum Republik Türkiye. Sengketa berada di bawah yurisdiksi pengadilan Istanbul.';

  @override
  String get routerMissingDateParam => 'Parameter tanggal tidak ada';

  @override
  String get routerMissingTrackerId => 'ID pengukuran tidak ada';

  @override
  String get routerMissingTaskId => 'ID tugas tidak ada';

  @override
  String get routerNotFoundTitle => 'Halaman tidak ditemukan';

  @override
  String routerNotFoundMessage(String location) {
    return 'Kami tidak menemukan yang Anda cari.\n$location';
  }

  @override
  String get routerNotFoundGoHomeButton => 'Ke beranda';

  @override
  String get homeDomainAssets => 'Aset';

  @override
  String assetsHomeCount(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count aset',
      one: '1 aset',
    );
    return '$_temp0';
  }

  @override
  String assetsHomeDue(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count jatuh tempo',
      one: '1 jatuh tempo',
    );
    return '$_temp0';
  }

  @override
  String get assetsTitle => 'Aset';

  @override
  String get assetsEmpty =>
      'Belum ada aset. Tambahkan yang pertama — kendaraan, peralatan rumah, atau apa pun yang ingin Anda lacak.';

  @override
  String get assetsEmptyCta => 'Tambah aset';

  @override
  String get assetsKindVehicle => 'Kendaraan';

  @override
  String get assetsKindAppliance => 'Peralatan Rumah';

  @override
  String get assetsKindElectronics => 'Elektronik';

  @override
  String get assetsKindOther => 'Lainnya';

  @override
  String get assetsFuelGasoline => 'Bensin';

  @override
  String get assetsFuelDiesel => 'Diesel';

  @override
  String get assetsFuelHybrid => 'Hibrida';

  @override
  String get assetsFuelEv => 'Listrik (EV)';

  @override
  String get assetsFuelLpg => 'LPG';

  @override
  String get assetsFuelOther => 'Lainnya';

  @override
  String get assetsFieldName => 'Nama';

  @override
  String get assetsFieldPurchaseDate => 'Tanggal pembelian (opsional)';

  @override
  String get assetsFieldPurchaseCost => 'Biaya pembelian (opsional)';

  @override
  String get assetsFieldWarrantyUntil => 'Garansi hingga (opsional)';

  @override
  String get assetsFieldInsuranceRenewal => 'Perpanjangan asuransi (opsional)';

  @override
  String get assetsFieldSerialNo => 'Nomor seri (opsional)';

  @override
  String get assetsFieldMake => 'Merek';

  @override
  String get assetsFieldModel => 'Model';

  @override
  String get assetsFieldModelYear => 'Tahun model';

  @override
  String get assetsFieldMileage => 'Jarak tempuh (km)';

  @override
  String get assetsSectionVehicleDetails => 'Detail kendaraan';

  @override
  String get assetsSave => 'Simpan';

  @override
  String get assetsFormAddTitle => 'Tambah aset';

  @override
  String get assetsFormEditTitle => 'Edit aset';

  @override
  String get assetsValidationNameRequired => 'Nama wajib diisi';

  @override
  String get assetsEditButton => 'Edit';

  @override
  String get assetsSectionReminders => 'PENGINGAT';

  @override
  String get assetsSectionRecords => 'CATATAN';

  @override
  String get assetsReminderKindOilChange => 'Ganti oli';

  @override
  String get assetsReminderKindInspection => 'Inspeksi';

  @override
  String get assetsReminderKindTireSeasonal => 'Ban musiman';

  @override
  String get assetsReminderKindBattery12v => 'Aki 12V';

  @override
  String get assetsReminderKindBrakeFluid => 'Minyak rem';

  @override
  String get assetsReminderKindService => 'Servis';

  @override
  String get assetsReminderKindCustom => 'Pengingat';

  @override
  String get assetsReminderWarranty => 'Garansi akan berakhir';

  @override
  String get assetsReminderInsurance => 'Perpanjangan asuransi';

  @override
  String get assetsDueBadge => 'jatuh tempo sekarang';

  @override
  String assetsDueInDays(int days) {
    String _temp0 = intl.Intl.pluralLogic(
      days,
      locale: localeName,
      other: 'dalam $days hari',
      one: 'dalam 1 hari',
    );
    return '$_temp0';
  }

  @override
  String assetsKmRemaining(int km) {
    String _temp0 = intl.Intl.pluralLogic(
      km,
      locale: localeName,
      other: 'sisa $km km',
      one: 'sisa 1 km',
    );
    return '$_temp0';
  }

  @override
  String get assetsApplyTemplates => 'Atur jadwal perawatan';

  @override
  String get assetsApplyTemplatesSub =>
      'Menambahkan pengingat standar (ganti oli, ban, inspeksi…) berdasarkan jenis bahan bakar kendaraan ini.';

  @override
  String get assetsApplyTemplatesDone =>
      'Pengingat perawatan dijadwalkan — akan muncul di sini saat tanggalnya mendekat.';

  @override
  String get assetsRemindersEmpty => 'Belum ada pengingat.';

  @override
  String get assetsRecordsEmpty => 'Belum ada catatan.';

  @override
  String get assetsRecordAdd => 'Tambah catatan';

  @override
  String get assetsRecordTypeService => 'Servis';

  @override
  String get assetsRecordTypeFuel => 'Bahan Bakar';

  @override
  String get assetsRecordTypeCharge => 'Pengisian Daya';

  @override
  String get assetsRecordTypeInsurance => 'Asuransi';

  @override
  String get assetsRecordTypeTax => 'Pajak';

  @override
  String get assetsRecordTypeRepair => 'Perbaikan';

  @override
  String get assetsRecordTypeInspection => 'Inspeksi';

  @override
  String get assetsRecordTypeOther => 'Lainnya';

  @override
  String get assetsRecordFieldAmount => 'Jumlah (opsional)';

  @override
  String get assetsRecordFieldDate => 'Tanggal';

  @override
  String get assetsRecordFieldOdometer => 'Odometer (km, opsional)';

  @override
  String get assetsRecordFieldEnergy => 'Energi (kWh, opsional)';

  @override
  String get assetsRecordFieldNote => 'Catatan (opsional)';

  @override
  String get assetsDeleteConfirmTitle => 'Hapus aset?';

  @override
  String get assetsDeleteConfirmBody =>
      'Ini juga akan menghapus catatan dan pengingatnya. Tindakan ini tidak dapat dibatalkan.';

  @override
  String get assetsDeleteConfirmConfirm => 'Hapus';

  @override
  String get assetsDeleteConfirmCancel => 'Batal';

  @override
  String get assetsRecordDeleteConfirmTitle => 'Hapus catatan?';

  @override
  String get assetsRecordDeleteConfirmBody =>
      'Tindakan ini tidak dapat dibatalkan.';

  @override
  String get assetsMileageUpdate => 'Perbarui jarak tempuh';

  @override
  String get assetsMileageUpdateField => 'Jarak tempuh saat ini (km)';

  @override
  String get assetsRecordFinanceToggle =>
      'Catat juga sebagai pengeluaran di Keuangan';

  @override
  String get assetsRecordFinanceSnack =>
      'Catatan ditambahkan · Dicatat di Keuangan';

  @override
  String get assetsRecordBridgedTag => 'Di Keuangan';

  @override
  String get assetsDueNotifTitle =>
      'Ada tanggal mendatang untuk salah satu aset Anda';

  @override
  String get assetsDueNotifBody =>
      'Periksa pengingatnya — tidak ada yang dicatat tanpa tindakan Anda.';

  @override
  String get importTitle => 'Impor data';

  @override
  String get importIntro =>
      'Data Anda milik Anda. Bawa file yang diekspor dari aplikasi lain — Anda akan melihat dan menyetujui setiap baris sebelum apa pun masuk ke LifeOS.';

  @override
  String get importSupportedFormats =>
      'Format yang didukung: Fuelio · Drivvo · Daylio · Loop Habit Tracker · CSV Umum';

  @override
  String get importPickFile => 'Pilih file';

  @override
  String get importDrivvoUnsupported =>
      'Kami tidak dapat memverifikasi varian file Drivvo ini — bagikan dengan kami dan kami akan menambahkan dukungannya.';

  @override
  String get importGenericPreviewTitle => '5 baris pertama';

  @override
  String get importHasHeader => 'Baris pertama adalah header';

  @override
  String get importColumnDate => 'Tanggal *';

  @override
  String get importColumnAmount => 'Jumlah *';

  @override
  String get importColumnType => 'Jenis';

  @override
  String get importColumnCategory => 'Kategori';

  @override
  String get importColumnNote => 'Catatan';

  @override
  String get importColumnNone => 'Tidak ada';

  @override
  String importColumnGeneric(int index) {
    return 'Kolom $index';
  }

  @override
  String get importPreviewButton => 'Pratinjau';

  @override
  String importPreviewCounts(int read, int errors) {
    String _temp0 = intl.Intl.pluralLogic(
      read,
      locale: localeName,
      other: '$read',
      one: '$read',
    );
    String _temp1 = intl.Intl.pluralLogic(
      errors,
      locale: localeName,
      other: '$errors',
      one: '$errors',
    );
    return '$_temp0 baris dibaca · $_temp1 kesalahan';
  }

  @override
  String importErrorLine(int line, String reason) {
    return 'Baris $line: $reason';
  }

  @override
  String get importReasonBadDate => 'Tidak dapat membaca tanggal';

  @override
  String get importReasonBadNumber => 'Tidak dapat membaca angka';

  @override
  String get importReasonMissingField => 'Kolom wajib tidak diisi';

  @override
  String get importReasonUnknownMood => 'Label suasana hati tidak dikenal';

  @override
  String get importReasonEmptyRow => 'Baris kosong';

  @override
  String get importReasonTooFewColumns => 'Kolom tidak cukup';

  @override
  String get importWarnMultiVehicle =>
      'File ini memiliki lebih dari satu kendaraan — hanya catatan kendaraan pertama yang dibaca.';

  @override
  String importFormatDetected(String format) {
    return 'Format: $format';
  }

  @override
  String get importFormatFuelio => 'Fuelio';

  @override
  String get importFormatDaylio => 'Daylio';

  @override
  String get importFormatLoopHabits => 'Loop Habit Tracker';

  @override
  String get importFormatGenericFinance => 'CSV Umum';

  @override
  String get importFormatDrivvo => 'Drivvo';

  @override
  String get importTargetVehicleLabel => 'Kendaraan sasaran';

  @override
  String get importTargetVehicleMissing =>
      'Tambahkan kendaraan di Aset terlebih dahulu — baris bahan bakar dan biaya memerlukan sasaran.';

  @override
  String get importTargetVehicleMissingCta => 'Ke Aset';

  @override
  String get importTargetHabitsTitle => 'Pemetaan kebiasaan';

  @override
  String get importSkipHabit => 'Lewati';

  @override
  String get importIncludeDuplicates => 'Tambahkan juga duplikat';

  @override
  String get importIncludeDuplicatesWarn =>
      'Baris duplikat juga akan ditulis — total harian dapat membengkak.';

  @override
  String importPlanSummary(int apply, int duplicate, int noTarget) {
    return '$apply untuk ditulis · $duplicate duplikat · $noTarget tanpa sasaran';
  }

  @override
  String get importDecisionApply => 'Terapkan';

  @override
  String get importDecisionDuplicate => 'Duplikat';

  @override
  String get importDecisionNoTarget => 'Tanpa sasaran';

  @override
  String get importApplyCta => 'Impor';

  @override
  String get importResultTitle => 'Impor selesai';

  @override
  String importResultSummary(int written, int duplicates, int noTarget) {
    String _temp0 = intl.Intl.pluralLogic(
      written,
      locale: localeName,
      other: '$written',
      one: '$written',
    );
    String _temp1 = intl.Intl.pluralLogic(
      duplicates,
      locale: localeName,
      other: '$duplicates',
      one: '$duplicates',
    );
    String _temp2 = intl.Intl.pluralLogic(
      noTarget,
      locale: localeName,
      other: '$noTarget',
      one: '$noTarget',
    );
    return '$_temp0 ditulis · $_temp1 duplikat dilewati · $_temp2 baris tanpa sasaran dilewati';
  }

  @override
  String importResultByKind(String parts) {
    return '$parts ditulis';
  }

  @override
  String get importKindFinanceExpense => 'pengeluaran';

  @override
  String get importKindFinanceIncome => 'entri pemasukan';

  @override
  String get importKindMood => 'entri suasana hati';

  @override
  String get importKindFuelRecord => 'catatan bahan bakar';

  @override
  String get importKindCostRecord => 'catatan pengeluaran';

  @override
  String get importKindHabitCheck => 'centang kebiasaan';

  @override
  String get importDoneCta => 'Selesai';

  @override
  String get importRestartCta => 'Impor file lain';

  @override
  String get settingsRowImportTitle => 'Impor data';

  @override
  String get settingsRowImportSub =>
      'Masukkan data dari Fuelio, Daylio, Loop, atau file CSV';

  @override
  String get yourDataNoLockIn =>
      'Data Anda milik Anda: ekspor kapan saja, atau masukkan dari aplikasi lain.';

  @override
  String get exportNoLockInIntro =>
      'Tanpa keterikatan: semua yang Anda ekspor di sini milik Anda untuk disimpan.';

  @override
  String get importMoodMapTitle => 'Cocokkan label suasana hati Anda';

  @override
  String get importMoodMapSub =>
      'File ini menggunakan label suasana hati khusus yang tidak kami kenali secara default. Cocokkan masing-masing ke suatu tingkat, atau lewati.';

  @override
  String get importMoodMapSkip => 'Lewati';

  @override
  String get importMoodLevel1 => '1 Sangat Buruk';

  @override
  String get importMoodLevel2 => '2 Buruk';

  @override
  String get importMoodLevel3 => '3 Biasa Saja';

  @override
  String get importMoodLevel4 => '4 Baik';

  @override
  String get importMoodLevel5 => '5 Sangat Baik';

  @override
  String get importMoodMapContinue => 'Lanjutkan';

  @override
  String get importDecimalSep => 'Pemisah desimal';

  @override
  String get importDecimalSepAuto => 'Otomatis';

  @override
  String get importDecimalSepDot => 'Titik (1234.56)';

  @override
  String get importDecimalSepComma => 'Koma (1234,56)';

  @override
  String get importReasonAmbiguousNumber =>
      'Angka ambigu — pilih pemisah desimal';

  @override
  String get importWarnMultiMood =>
      'Beberapa hari memiliki lebih dari satu entri suasana hati — hanya yang terakhir dalam file yang dipertahankan.';

  @override
  String get coursesTitle => 'Mata Pelajaran';

  @override
  String get coursesEmpty =>
      'Belum ada mata pelajaran. Tambahkan yang pertama — sekolah, kursus daring, atau buku yang Anda pelajari.';

  @override
  String get coursesEmptyCta => 'Tambah mata pelajaran';

  @override
  String get booksAddCta => 'Tambah buku';

  @override
  String get booksEditTitle => 'Edit buku';

  @override
  String get courseFormAddTitle => 'Tambah mata pelajaran';

  @override
  String get courseFormEditTitle => 'Edit mata pelajaran';

  @override
  String get courseFormFieldName => 'Nama';

  @override
  String get courseFormFieldPlatform => 'Platform (opsional)';

  @override
  String get courseFormFieldStartDate => 'Tanggal mulai';

  @override
  String get courseFormFieldEndDate => 'Tanggal akhir (opsional)';

  @override
  String get courseFormFieldProgress => 'Kemajuan (%)';

  @override
  String get courseFormFieldCertificateUrl => 'URL sertifikat (opsional)';

  @override
  String get courseFormSave => 'Simpan';

  @override
  String get courseFormValidationNameRequired => 'Nama wajib diisi';

  @override
  String get courseFormValidationCertificateUrl =>
      'Masukkan tautan yang valid (dimulai dengan http:// atau https://)';

  @override
  String get courseFormValidationEndDate =>
      'Tanggal akhir tidak boleh sebelum tanggal mulai';

  @override
  String get courseTypeSchool => 'Sekolah';

  @override
  String get courseTypeOnline => 'Daring';

  @override
  String get courseTypeSelfStudy => 'Belajar Mandiri';

  @override
  String get courseTypeBook => 'Buku';

  @override
  String coursesProgressPct(int pct) {
    return '$pct%';
  }

  @override
  String get coursesCertificateOpen => 'Buka sertifikat';

  @override
  String get coursesDeleteConfirmTitle => 'Hapus mata pelajaran?';

  @override
  String get coursesDeleteAlso =>
      'Ini juga menghapus catatan belajar dan target mingguan.';

  @override
  String get coursesDeleteConfirmBody => 'Tindakan ini tidak dapat dibatalkan.';

  @override
  String get coursesDeleteConfirmConfirm => 'Hapus';

  @override
  String get coursesDeleteConfirmCancel => 'Batal';

  @override
  String get daySummaryPrefix => 'Hari ini:';

  @override
  String daySummaryLessons(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count pelajaran',
      one: '1 pelajaran',
    );
    return '$_temp0';
  }

  @override
  String daySummaryRoutines(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count rutinitas',
      one: '1 rutinitas',
    );
    return '$_temp0';
  }

  @override
  String daySummaryWorkouts(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count latihan',
      one: '1 latihan',
    );
    return '$_temp0';
  }

  @override
  String get entitlementRepairTitle =>
      'Kami tidak dapat mengonfirmasi langganan Anda';

  @override
  String get entitlementRepairBody =>
      'Kami tidak dapat memverifikasi langganan ini untuk akun Anda. Masuk ke akun LifeOS yang Anda gunakan untuk pembelian, lalu coba lagi. Jika masalah berlanjut, hubungi dukungan.';

  @override
  String get entitlementRepairAction => 'Coba verifikasi lagi';

  @override
  String get entitlementRepairBusy => 'Memverifikasi…';

  @override
  String get providerKeysTitle => 'Kunci penyedia';

  @override
  String get providerKeysSubtitle =>
      'Kelola akses penyedia melalui penyimpanan aman perangkat';

  @override
  String get providerStateNotConfigured => 'Belum dikonfigurasi';

  @override
  String get providerStateStoredUnverified => 'Disimpan, belum diverifikasi';

  @override
  String get providerStateActiveVerified => 'Aktif dan terverifikasi';

  @override
  String get providerStateAccessDisabled => 'Akses dinonaktifkan';

  @override
  String get providerStateStorageUnavailable => 'Penyimpanan tidak tersedia';

  @override
  String get providerKeyFieldLabel => 'Kunci penyedia';

  @override
  String get providerSaveUnverified => 'Simpan tanpa verifikasi';

  @override
  String get providerVerify => 'Verifikasi';

  @override
  String get providerRemoveKey => 'Hapus kunci';

  @override
  String get providerKeyRemoved => 'Kunci dihapus';

  @override
  String get providerKeyRemovalIncomplete =>
      'Akses penyedia dinonaktifkan; penghapusan aman belum lengkap';

  @override
  String get v6AppearanceTitle => 'Tampilan';

  @override
  String get v6ReduceGlass => 'Kurangi efek kaca';

  @override
  String get v6ReduceGlassHelp =>
      'Gunakan permukaan buram agar lebih mudah dibaca.';

  @override
  String get v6ReduceMotion => 'Kurangi gerakan';

  @override
  String get v6AppearanceSaveFailed =>
      'Preferensi tidak dapat disimpan. Coba lagi.';

  @override
  String get v6DailyFlow => 'Alur harian';

  @override
  String get v6Mood => 'Suasana Hati';

  @override
  String v6OpenArea(String area) {
    return 'Alat $area';
  }

  @override
  String v6AddRecord(String area) {
    return 'Tambah catatan di $area';
  }

  @override
  String get v6RecordsUnavailable => 'Catatan tidak dapat dimuat';

  @override
  String get v6TodayRecords => 'Catatan hari ini';

  @override
  String get v6Pending => 'Pengingat jatuh tempo';

  @override
  String get v6JournalFocus => 'Tambah catatan';

  @override
  String get v6Tasks => 'Tugas';

  @override
  String get v6Inventory => 'Inventaris';

  @override
  String get v6Study => 'Belajar';

  @override
  String get v6NoRecords => 'Belum ada catatan';

  @override
  String get nightBootPreparing => 'Menyiapkan ruang kerja Anda…';

  @override
  String get nightBootMigrating => 'Memperbarui data lokal…';

  @override
  String get nightBootMigrationHint => 'Ini mungkin memerlukan beberapa detik.';

  @override
  String get nightBootSecurity => 'Menyiapkan penyimpanan aman…';

  @override
  String get nightBootKeepOpen => 'Biarkan LifeOS tetap terbuka.';

  @override
  String get todayCaptureUncertain =>
      'Beberapa entri mungkin telah disimpan. Periksa catatan Anda sebelum memasukkan hasil tangkapan yang diperbaiki. Draf ini tidak akan dikirim lagi.';

  @override
  String get todayCaptureBeforeWriteError =>
      'Konfirmasi tidak dapat dibuka. Tidak ada yang disimpan; draf Anda siap dicoba lagi.';

  @override
  String get brainZReportPreviewTitle => 'Tinjau sebelum menyimpan';

  @override
  String get brainZReportPreviewBody =>
      'Belum ada yang disimpan. Periksa jumlahnya dan pilih pengukuran baru untuk disimpan. Pengukuran yang sudah ada dan entri Hari Ini tetap tidak berubah.';

  @override
  String get brainZReportAlreadyRecorded =>
      'Pengukuran sudah dicatat untuk hari tersebut. Pengukuran itu dipertahankan dan tidak akan ditambahkan lagi.';

  @override
  String get brainZReportRejected =>
      'Beberapa pengukuran memiliki satuan yang tidak didukung atau data yang bertentangan dan tidak disertakan. Periksa pada entri aslinya.';

  @override
  String get brainZReportConfirmSelected => 'Simpan pengukuran terpilih';

  @override
  String get brainZReportDiscardPreview => 'Buang pratinjau';

  @override
  String get brainZReportUndoSaved => 'Urungkan penyimpanan ini';

  @override
  String get brainZReportUndoScope =>
      'Anda dapat mengurungkan penyimpanan ini selama layar ini masih terbuka, asalkan catatan belum berubah.';

  @override
  String get brainZReportReviewFailed =>
      'Penyimpanan atau pembatalan penyimpanan tidak dapat diselesaikan. Data yang sudah ada dipertahankan. Tinjau lagi; jika catatan berubah, periksa pada entri aslinya.';

  @override
  String get brainZReportSaveUndone =>
      'Penyimpanan ini diurungkan. Catatan Anda sebelumnya tidak berubah.';

  @override
  String get aiGatewayTitle => 'AI DARING';

  @override
  String get aiGatewayDescription =>
      'AI daring menggunakan persetujuan terpisah untuk setiap teks. Hanya teks yang Anda setujui yang dikirim ke penyedia AI; jika Anda tidak menggunakan AI, tidak ada yang dibagikan. Server mengendalikan batas harian dan ketersediaan. Pencatatan manual berfungsi tanpa AI.';

  @override
  String get aiGatewayStatusAvailable => 'AI daring tersedia.';

  @override
  String get aiGatewayStatusUnavailable => 'AI daring saat ini tidak tersedia.';

  @override
  String get aiGatewayUnavailable =>
      'AI tidak tersedia atau sesi Anda perlu diperiksa. Teks Anda dipertahankan. Anda dapat menggunakan entri manual.';

  @override
  String get aiGatewayPaused =>
      'AI sedang dijeda dari pihak kami untuk sementara. Teks Anda dipertahankan dan tidak ada yang dihitung. Anda dapat menggunakan entri manual.';

  @override
  String get aiGatewayLimit =>
      'Batas penggunaan AI tercapai. Teks Anda dipertahankan. Entri manual tetap tersedia.';

  @override
  String get aiShareTitle => 'Bagikan teks ini dengan AI?';

  @override
  String aiShareBody(String provider, String model, int limit) {
    return 'Teks ini akan dikirim melalui server LifeOS ke $provider, model $model, untuk diubah menjadi catatan yang dapat Anda tinjau atau untuk menjawab pertanyaan Anda. Teks ini dapat berisi informasi kesehatan atau informasi pribadi sensitif lain yang Anda tulis, dan akan ditransfer ke serta diproses di Amerika Serikat. Tidak ada catatan lain, audio, atau foto yang ditambahkan. LifeOS tidak menyimpan teks maupun balasan AI di servernya; Anthropic menyimpannya sesuai ketentuan komersialnya. Menurut ketentuan komersial Anthropic, keduanya tidak digunakan untuk melatih model. Setelah dikirim, teks tidak dapat ditarik kembali. Batas harian: $limit permintaan AI. Tinjau teks di bawah.';
  }

  @override
  String get aiShareSend => 'Saya setuju, kirim';

  @override
  String get aiShareConsentLabel =>
      'Saya secara tegas menyetujui teks ini, termasuk informasi kesehatan apa pun di dalamnya, diproses oleh Anthropic di AS untuk permintaan ini.';

  @override
  String get aiSharePrivacyLink => 'Kebijakan privasi';

  @override
  String get aiShareProviderAnthropic => 'Anthropic, PBC (AS)';

  @override
  String get aiAnswerQuestionOnly =>
      'Hanya berdasarkan pertanyaan Anda. Riwayat tersimpan Anda tidak dibagikan.';

  @override
  String get aiAnswerUnsourcedAmountsNote =>
      'Jumlah uang dalam jawaban ini tidak berasal dari catatan Anda dan bisa saja salah. Gunakan “Tanya catatan saya” untuk data Anda sendiri.';

  @override
  String get aiGatewayReviewRequired =>
      'Hasil AI sebelumnya tidak diketahui. Teks Anda dipertahankan. Anda dapat mengirim permintaan AI baru dalam sekitar sepuluh menit. Anda tetap dapat menambahkan catatan secara manual.';

  @override
  String get aiGatewayNotRetryable =>
      'Hasil sebelumnya untuk teks ini tidak diketahui, sehingga belum dapat dikirim lagi. Teks Anda dipertahankan. Coba lagi dalam sekitar sepuluh menit atau tambahkan catatan secara manual.';

  @override
  String get aiGatewayModelRefused =>
      'AI tidak menjawab permintaan ini. Teks Anda dipertahankan.';

  @override
  String get aiGatewayModelOutputInvalid =>
      'Jawaban AI tidak dapat digunakan. Teks Anda dipertahankan; Anda dapat mencoba lagi nanti.';

  @override
  String get supportSummaryTitle => 'Ringkasan dukungan';

  @override
  String get supportSummaryDescription =>
      'Tinjau ringkasan sebelum menyalin. Ringkasan memuat versi aplikasi dan build, sistem operasi, waktu pembuatan UTC, versi skema data, dan kode status sinkronisasi tersimpan. Nilai yang tidak ada tetap tidak diketahui. Log dan konten pribadi tidak disertakan. Tidak ada yang dikirim otomatis.';

  @override
  String get supportSummaryGenerate => 'Buat ringkasan';

  @override
  String get supportSummaryRefresh => 'Perbarui ringkasan';

  @override
  String get supportSummaryCopy => 'Salin ringkasan';

  @override
  String get supportSummaryCopied => 'Ringkasan disalin';

  @override
  String get supportSummaryCopyFailed =>
      'Tidak dapat menyalin ringkasan. Coba lagi.';

  @override
  String get supportSummaryGenerateFailed =>
      'Tidak dapat membuat ringkasan. Coba lagi.';

  @override
  String get legalPrivacyS4P2 =>
      'Jurnal suara dan Z-Report dapat menggunakan pengenalan ucapan sistem. Bergantung pada perangkat, sistem operasi, dan pengaturan Anda, penyedia layanan ucapan dapat memproses audio melalui jaringan. Ketersediaan dan pemrosesan sepenuhnya di perangkat Anda tidak dijamin. Anda dapat memilih untuk mengetik sebagai gantinya.';

  @override
  String get healthPss10CollectionPaused =>
      'Kuesioner PSS-10 baru untuk sementara tidak tersedia selama izin penggunaan kuesioner dan versi bahasanya ditinjau. Catatan yang sudah ada tidak berubah. Pelacakan stres lainnya tetap tersedia.';

  @override
  String get financeManualPendingNotice =>
      'Catatan sebelumnya mungkin belum selesai. Lanjutkan catatan itu atau pilih “Keuangan · Transaksi baru” untuk memulai catatan terpisah.';

  @override
  String get financeManualResumeButton => 'Lanjutkan catatan';

  @override
  String get settingsReauthTitle => 'Masuk lagi demi keamanan Anda';

  @override
  String get settingsReauthBody =>
      'Untuk menghapus akun, Anda harus sudah masuk dalam 10 menit terakhir. Masuk lagi dengan akun ini. Akun Anda belum dihapus.';

  @override
  String get settingsReauthButton => 'Masuk lagi';

  @override
  String get settingsReauthButtonSemantics =>
      'Masuk lagi untuk melanjutkan penghapusan akun Anda';

  @override
  String get settingsReauthCancelled =>
      'Proses masuk tidak selesai. Akun Anda belum dihapus.';

  @override
  String get settingsReauthOtherAccount =>
      'Anda masuk dengan akun lain, jadi penghapusan tidak dilanjutkan. Tidak ada akun yang dihapus.';

  @override
  String get settingsReauthStillRequired =>
      'Tidak dapat memastikan bahwa Anda baru saja masuk. Akun Anda belum dihapus. Silakan coba lagi.';

  @override
  String get settingsAccountOwnerDeletionUnavailable =>
      'Penghapusan aman yang khusus untuk akun ini belum dapat diverifikasi saat ini. Akun dan catatan lokal belum dihapus.';

  @override
  String get todayStressComputationHeader =>
      'INDEKS STRES — CARA PERHITUNGAN\n\nSkor = Σ (bobot × nilai ternormalisasi) × 100';

  @override
  String todayStressComputationFactor(
    String name,
    String suffix,
    String raw,
    String formula,
    String normalized,
    String weight,
    String contribution,
  ) {
    return '▸ $name$suffix\n   Nilai mentah: $raw\n   $formula\n   Ternormalisasi: $normalized\n   Bobot: $weight\n   Kontribusi: $contribution';
  }

  @override
  String todayStressComputationFooter(
    String total,
    String score,
    String level,
  ) {
    return 'Total = $total\nSkor = $score/100 ($level)\n\nReferensi\n  HRV RMSSD — Task Force, Circulation 1996\n  TRIMP — Banister 1991\n  NASA-TLX — Hart & Staveland 1988';
  }

  @override
  String aiSummaryHealth(String details) {
    return '🏥 Kesehatan: $details';
  }

  @override
  String aiSummaryCalories(String value) {
    return '$value kkal';
  }

  @override
  String aiSummaryProtein(String value) {
    return '$value g protein';
  }

  @override
  String aiSummaryWater(String value) {
    return '$value ml air';
  }

  @override
  String aiSummarySleep(String value) {
    return '$value jam tidur';
  }

  @override
  String aiSummaryCardio(String value) {
    return '$value menit kardio';
  }

  @override
  String get aiSummaryWorkoutDone => 'latihan ✓';

  @override
  String aiSummaryFinance(String type, String amount) {
    return '💰 $type: $amount';
  }

  @override
  String get aiSummaryTxInvest => 'Investasi';

  @override
  String get aiSummaryTxWithdraw => 'Penarikan';

  @override
  String aiSummaryStudy(String minutes) {
    return '📚 Belajar: $minutes menit';
  }

  @override
  String aiSummaryAlignment(String score) {
    return '🎯 Keselarasan: $score/100';
  }

  @override
  String aiSummaryUnknown(String reason) {
    return '❓ Tidak dipahami: $reason';
  }

  @override
  String healthStressAverage(String value) {
    return 'rata-rata: $value/10';
  }

  @override
  String healthCardioFactorValue(String label, String value) {
    return '$label: $value';
  }

  @override
  String get healthCardioFactorAge => 'Usia';

  @override
  String get healthCardioFactorSystolic => 'Tekanan darah sistolik';

  @override
  String get healthCardioFactorTotalCholesterol => 'Kolesterol total';

  @override
  String get healthCardioFactorMaleSex => 'Jenis kelamin laki-laki';

  @override
  String get healthCardioFactorSmoking => 'Merokok saat ini';

  @override
  String get receiptScanAction => 'Pindai struk';

  @override
  String get receiptScanRationaleTitle => 'Pindai struk';

  @override
  String get receiptScanRationaleBody =>
      'Kamera hanya terbuka untuk pemindaian ini. Struk dibaca di perangkat Anda; gambarnya tidak disimpan dan tidak dikirim ke mana pun. Jumlah, tanggal, dan nama toko yang ditemukan ditampilkan untuk Anda konfirmasi.';

  @override
  String get receiptScanContinue => 'Lanjut';

  @override
  String get receiptScanCancel => 'Batal';

  @override
  String get receiptScanUnavailable =>
      'Pemindaian struk sedang tidak tersedia. Anda bisa mengetik jumlahnya.';

  @override
  String get receiptScanNoTotal =>
      'Total tidak ditemukan pada struk ini. Coba lagi dengan seluruh struk terlihat, atau ketik jumlahnya.';

  @override
  String get receiptScanFallbackLabel => 'Struk';

  @override
  String receiptScanSheetDated(String date) {
    return 'Tanggal struk: $date. Gambar dibaca di perangkat Anda dan tidak disimpan.';
  }

  @override
  String receiptScanSheetUndated(String date) {
    return 'Tanggal pada struk tidak jelas, jadi catatan akan disimpan ke $date. Gambar dibaca di perangkat Anda dan tidak disimpan.';
  }

  @override
  String get mcpSettingsTitle => 'Hubungkan klien AI Anda';

  @override
  String get mcpSettingsSub => 'Akses hanya-baca untuk aplikasi AI milik Anda';

  @override
  String get mcpIntro =>
      'Beri aplikasi AI milik Anda (Claude, ChatGPT, dan lainnya) akses hanya-baca ke ringkasan kategori yang Anda pilih.';

  @override
  String get mcpConsent =>
      'Dengan koneksi ini, ringkasan kategori yang Anda pilih disimpan terenkripsi di server. Saat klien AI Anda meminta, server membukanya hanya saat itu dan tidak menyimpannya. Siapa pun yang punya token dapat membaca ringkasan ini; jangan bagikan.';

  @override
  String get mcpLabelField => 'Nama koneksi';

  @override
  String get mcpCategoriesLabel => 'Kategori';

  @override
  String get mcpCategoryOffHint => 'Dimatikan di memori mentor';

  @override
  String get mcpDurationLabel => 'Durasi';

  @override
  String mcpDurationDays(int days) {
    String _temp0 = intl.Intl.pluralLogic(
      days,
      locale: localeName,
      other: '$days',
      one: '$days',
    );
    return '$_temp0 hari';
  }

  @override
  String get mcpCreate => 'Buat koneksi';

  @override
  String get mcpNoCategory => 'Pilih setidaknya satu kategori.';

  @override
  String get mcpTokenOnceTitle => 'Salin token Anda sekarang';

  @override
  String get mcpTokenOnceBody =>
      'Token ini tidak akan ditampilkan lagi. Siapa pun yang memilikinya dapat membaca ringkasan; jangan bagikan.';

  @override
  String get mcpCopy => 'Salin';

  @override
  String get mcpCopied => 'Disalin';

  @override
  String get mcpDone => 'Selesai';

  @override
  String get mcpConnections => 'Koneksi Anda';

  @override
  String mcpExpires(String date) {
    return 'Berakhir $date';
  }

  @override
  String get mcpRevoked => 'Dicabut';

  @override
  String get mcpRevokeWaiting =>
      'Dihentikan di ponsel ini. Server akan diberi tahu begitu bisa dihubungi.';

  @override
  String get mcpRevoke => 'Cabut';

  @override
  String get mcpAccessLog => 'Log akses';

  @override
  String get mcpAccessLogEmpty => 'Belum ada akses.';

  @override
  String mcpAccessEntry(String tool, String category, int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count',
      one: '$count',
    );
    return '$tool · $category · $_temp0 item';
  }

  @override
  String get mcpUnavailable => 'Server koneksi belum siap.';

  @override
  String get mcpApproveTitle => 'Permintaan akses';

  @override
  String mcpApproveWho(String client, String host) {
    return '$client meminta membaca ringkasan catatan Anda. Jawabannya dikirim ke $host.';
  }

  @override
  String get mcpPeriodLabel => 'Data dari rentang terakhir';

  @override
  String get mcpApproveSample => 'Contoh yang akan diterimanya';

  @override
  String get mcpApproveSampleEmpty =>
      'Tidak ada apa pun di bidang ini untuk periode ini.';

  @override
  String mcpApproveKinds(String kinds) {
    return 'Yang dibagikan, hari demi hari: $kinds.';
  }

  @override
  String get mcpApprovePatterns =>
      'Juga pola yang ditemukan di antaranya pada periode ini.';

  @override
  String get mcpApproveSampleFailed =>
      'Ringkasan tidak dapat dibuat, jadi saat ini tidak ada yang bisa dibagikan.';

  @override
  String mcpApproveEnds(String client) {
    return 'Akses berakhir 15 menit setelah $client mengambilnya, dan langsung jika Anda mencabutnya.';
  }

  @override
  String mcpApproveHealthClosed(String client) {
    return '$client meminta bidang kesehatan. Catatan kesehatan tidak dibagikan ke aplikasi luar.';
  }

  @override
  String get mcpApproveHealthNote =>
      'Data dari Apple Health atau Health Connect tidak pernah dibagikan.';

  @override
  String get mcpApproveIrreversible =>
      'Apa yang sudah dibaca aplikasi tidak bisa ditarik kembali.';

  @override
  String mcpApproveCountry(String client, String country) {
    return '$client berada di negara ini: $country. Yang Anda izinkan akan keluar dari aplikasi dan dikirim ke sana.';
  }

  @override
  String mcpApproveOwnTerms(String client) {
    return 'Yang diterima $client mengikuti ketentuannya sendiri, bukan ketentuan LifeOS.';
  }

  @override
  String mcpApproveTrainingNo(String client) {
    return 'Menurut ketentuannya, $client tidak melatih model AI dengan data ini.';
  }

  @override
  String mcpApproveTrainingYes(String client) {
    return 'Menurut ketentuannya, $client dapat melatih model AI dengan data ini.';
  }

  @override
  String mcpApproveTrainingChoice(String client) {
    return 'Menurut ketentuannya, Anda yang memilih di pengaturan $client apakah model AI boleh dilatih dengan data ini.';
  }

  @override
  String get mcpApproveTermsLink => 'Baca ketentuannya';

  @override
  String get mcpApproveAllow => 'Izinkan';

  @override
  String get mcpApproveDeny => 'Tolak';

  @override
  String mcpApproveDone(String client) {
    return 'Akses diberikan. Anda bisa kembali ke $client.';
  }

  @override
  String get mcpApproveRefused =>
      'Permintaan ini tidak bisa dijawab: aplikasi pengirimnya tidak dikenal atau tautannya tidak lengkap.';

  @override
  String get mcpApproveConsent =>
      'Izinkan dulu akses untuk aplikasi luar di pengaturan privasi Anda.';

  @override
  String get mcpServerAddress => 'Alamat untuk aplikasi AI Anda';

  @override
  String get mcpServerAddressHint =>
      'Tambahkan alamat ini di aplikasi AI Anda. Aplikasi itu lalu meminta persetujuan Anda di sini setiap kali.';

  @override
  String get aiReportEmailAction => 'Kirim ke dukungan lewat email';

  @override
  String get aiReportIncludeAnswer => 'Sertakan teks jawaban';

  @override
  String get aiReportEmailSubject => 'Laporan jawaban AI LifeOS';

  @override
  String aiReportNoMail(String email) {
    return 'Aplikasi email tidak ditemukan. Tulis ke $email.';
  }

  @override
  String get crisisTitle => 'Anda tidak sendirian';

  @override
  String get crisisBody =>
      'Terima kasih sudah menulis ini. LifeOS tidak bisa membantu dalam keadaan darurat, dan teks ini tidak dikirim ke AI. Jika Anda dalam bahaya langsung, hubungi nomor darurat setempat. Di bawah ini Anda bisa menemukan layanan bantuan gratis dan rahasia di negara Anda.';

  @override
  String get crisisFindHelpline => 'Cari layanan bantuan';

  @override
  String get crisisClose => 'Tutup';

  @override
  String get settingsRowCoachingTitle => 'Pendampingan';

  @override
  String get settingsRowCoachingSub => 'Pilih nada pendampingan';

  @override
  String get settingsRowMemoryTitle => 'Memori';

  @override
  String get settingsRowMemorySub =>
      'Yang diingat LifeOS dari catatan yang Anda konfirmasi';

  @override
  String get settingsMemoryHeroNoAi => 'Yang diingat LifeOS.';

  @override
  String mentorAnswerNoLink(String a, String b) {
    return 'Belum ada hubungan yang konsisten antara $a dan $b di catatan Anda.';
  }

  @override
  String get aiShareTemporaryNote =>
      'Obrolan sementara: server LifeOS tidak menyimpan teks ini maupun sidik jarinya. Untuk batas AI harian Anda, server hanya menyimpan akun, ID, sesi masuk, waktu, jenis, paket, daftar harga, panjang dalam token, biaya, dan status selesai permintaan ini.';

  @override
  String dataGoesTo(String places) {
    return 'Ke mana perginya: $places.';
  }

  @override
  String get dataPlaceThisPhone => 'ponsel ini';

  @override
  String get dataPlaceLifeosServer => 'server LifeOS (Supabase)';

  @override
  String dataPlaceAiProvider(String provider) {
    return '$provider, penyedia AI online';
  }

  @override
  String get dataPlaceApprovedAiText =>
      'melalui server LifeOS ke AI online, hanya dalam teks yang Anda setujui setiap kali';

  @override
  String get dataPlaceCrashService => 'Sentry, layanan laporan error';

  @override
  String get dataPlaceExternalTool => 'alat AI eksternal yang Anda hubungkan';

  @override
  String get aiMadeTag => 'Dibuat oleh AI';

  @override
  String get dataPlaceSpeechService =>
      'layanan pengenalan suara ponsel, yang bisa memproses suara Anda secara online';

  @override
  String get dataPlaceAiProviderUnnamed =>
      'penyedia AI online, disebutkan sebelum setiap pengiriman';

  @override
  String get mcpConsentNeeded =>
      'Akses AI eksternal mati, jadi tidak ada yang dikirim. Nyalakan dulu di Izin.';

  @override
  String aiShareHistoryNote(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count',
      one: '$count',
    );
    return '$_temp0 pesan terakhir dalam obrolan ini (pertanyaan Anda dan balasan AI) juga dikirim sebagai konteks. LifeOS tidak menyimpannya di servernya.';
  }

  @override
  String get aiAnswerConversationOnly =>
      'Hanya berdasarkan obrolan ini. Catatan tersimpan Anda tidak dibagikan.';

  @override
  String get brainChatNew => 'Obrolan baru';

  @override
  String get brainChatDeviceOnly =>
      'Obrolan ini hanya ada di memori perangkat ini. Tidak disimpan atau disinkronkan.';

  @override
  String get xferFeatureName => 'Saya ganti ponsel';

  @override
  String get xferNewPhoneEntry => 'Saya punya cadangan dari ponsel lama';

  @override
  String get xferSettingsSub =>
      'Pindahkan data Anda ke ponsel baru dengan file terenkripsi';

  @override
  String get xferExportIntro =>
      'Ini membuat file terenkripsi berisi data Anda dan sebuah kode. Letakkan file di ponsel baru Anda, lalu masukkan kodenya di sana. Tidak ada yang keluar dari ponsel ini kecuali Anda membagikan filenya.';

  @override
  String get xferExportCreate => 'Buat file pemindahan';

  @override
  String get xferExportWorking => 'Menyiapkan file Anda…';

  @override
  String get xferExportCodeTitle => 'Kode pemindahan Anda';

  @override
  String get xferExportCodeNote =>
      'Tulis kode ini atau simpan di tempat yang aman. File tidak dapat dibuka tanpa kode ini, dan aplikasi tidak menyimpannya. Jangan kirim kode bersama file.';

  @override
  String get xferExportShare => 'Bagikan file';

  @override
  String xferExportErrKeys(String contact) {
    return 'Kunci keamanan di ponsel ini tidak dapat dibaca, sehingga tidak ada yang dikemas. Tidak ada yang diubah. Coba lagi; jika terus terjadi, hubungi $contact.';
  }

  @override
  String xferExportErrDatabase(String contact) {
    return 'Data Anda tidak dapat dibuka untuk dikemas. Tidak ada yang diubah. Coba lagi; jika terus terjadi, hubungi $contact.';
  }

  @override
  String get xferExportErrConsistency =>
      'Salinan data Anda yang konsisten tidak dapat dibuat saat ini. Tidak ada yang diubah. Tutup aplikasi lain lalu coba lagi.';

  @override
  String get xferExportErrVerify =>
      'Salinan tidak dapat diverifikasi, sehingga tidak ada file yang dibuat. Tidak ada yang diubah. Coba lagi.';

  @override
  String xferExportErrUnsupported(String contact) {
    return 'Ponsel ini menyimpan file data yang tidak dapat dikemas dengan aman oleh versi ini, sehingga file pemindahan tidak dibuat: file yang datanya tidak lengkap akan lebih buruk daripada tidak ada file sama sekali. Data Anda di ponsel ini tidak tersentuh. Silakan hubungi $contact dan kami akan membantu Anda memindahkannya.';
  }

  @override
  String xferExportErrOther(String contact) {
    return 'File pemindahan tidak dapat dibuat. Tidak ada yang diubah. Coba lagi; jika terus terjadi, hubungi $contact.';
  }

  @override
  String get xferContactSupport => 'Hubungi dukungan';

  @override
  String get xferRestoreIntro =>
      'Pilih file pemindahan yang Anda buat di ponsel lama, lalu masukkan kodenya. Ini hanya berfungsi di ponsel yang belum memiliki data LifeOS.';

  @override
  String get xferRestorePickFile => 'Pilih file pemindahan';

  @override
  String xferRestoreFileChosen(String name) {
    return 'File: $name';
  }

  @override
  String get xferRestoreCodeLabel => 'Kode pemindahan';

  @override
  String get xferRestoreStart => 'Pindahkan data saya ke ponsel ini';

  @override
  String get xferRestoreWorking => 'Memeriksa file dan memindahkan data Anda…';

  @override
  String get xferRestoreErrCodeFormat =>
      'Itu tidak terlihat seperti kode pemindahan. Periksa lalu coba lagi.';

  @override
  String get xferRestoreErrWrong =>
      'Kode salah atau file rusak. Tidak ada yang diubah di ponsel ini. Periksa kode dan file.';

  @override
  String get xferRestoreErrNotPackage =>
      'Ini bukan file pemindahan LifeOS. Tidak ada yang diubah.';

  @override
  String get xferRestoreErrNewer =>
      'File ini dibuat oleh versi LifeOS yang lebih baru. Perbarui aplikasi di ponsel ini lalu coba lagi. Tidak ada yang diubah.';

  @override
  String get xferRestoreErrDamaged =>
      'File tidak lengkap atau rusak. Salin ulang dari ponsel lama. Tidak ada yang diubah.';

  @override
  String get xferRestoreErrHasData =>
      'Ponsel ini sudah memiliki data LifeOS, sehingga tidak ada yang diganti. Pemindahan data hanya berfungsi ke ponsel tanpa data.';

  @override
  String get xferRestoreErrStorage =>
      'Penyimpanan aman di ponsel tidak dapat dibaca saat ini. Tidak ada yang diubah. Coba lagi sebentar lagi.';

  @override
  String get xferRestoreErrPlacement =>
      'Pemindahan data Anda terhenti. File Anda tetap aman. Tutup LifeOS sepenuhnya lalu buka lagi; proses akan dilanjutkan.';

  @override
  String get xferRestoreErrPending =>
      'Pemindahan sedang berlangsung. Tutup LifeOS sepenuhnya lalu buka lagi untuk melanjutkannya.';

  @override
  String xferRestoreErrOther(String contact) {
    return 'Data Anda tidak dapat dipindahkan. Tidak ada yang dihapus. Coba lagi; jika terus terjadi, hubungi $contact.';
  }

  @override
  String get xferRestoreDoneTitle => 'Data Anda sudah ada di ponsel ini';

  @override
  String get xferRestoreDoneBody =>
      'Tutup LifeOS sepenuhnya lalu buka lagi untuk melanjutkan.';

  @override
  String get xferRestoreAsideNote =>
      'File di ponsel ini yang tidak dapat dibaca disisihkan, tidak dihapus.';

  @override
  String get xferResumeFailedTitle => 'Pemindahan terhenti';

  @override
  String get xferResumeFailedBody =>
      'LifeOS tidak dapat menyelesaikan pemindahan data Anda. Tidak ada yang dihapus. Anda dapat mencoba lagi, atau membatalkan pemindahan ini dan membuka aplikasi seperti biasa.';

  @override
  String get xferResumeAbandon => 'Batalkan pemindahan ini';

  @override
  String get xferLegacyTitle => 'Cadangan lama yang tidak terenkripsi';

  @override
  String xferLegacyBody(int count) {
    return 'File cadangan lama dari versi sebelumnya: $count. File ini disimpan di ponsel ini tanpa enkripsi dan berisi entri sebagai teks biasa.';
  }

  @override
  String get todayPriorityTitle => 'Perlu perhatian';

  @override
  String get todayPriorityWhyNow => 'Mengapa sekarang';

  @override
  String todayPriorityReasonOverdue(String kind, int days) {
    String _temp0 = intl.Intl.pluralLogic(
      days,
      locale: localeName,
      other: '$days hari',
      one: '1 hari',
    );
    return '$kind: terlambat $_temp0';
  }

  @override
  String todayPriorityReasonToday(String kind) {
    return '$kind: hari ini';
  }

  @override
  String todayPriorityReasonTomorrow(String kind) {
    return '$kind: besok';
  }

  @override
  String todayPriorityReasonInDays(String kind, int days) {
    String _temp0 = intl.Intl.pluralLogic(
      days,
      locale: localeName,
      other: '$days hari',
      one: '1 hari',
    );
    return '$kind: $_temp0 lagi';
  }

  @override
  String get todayPriorityWarrantyToday => 'Garansi berakhir hari ini';

  @override
  String get todayPriorityWarrantyTomorrow => 'Garansi berakhir besok';

  @override
  String todayPriorityWarrantyInDays(int days) {
    String _temp0 = intl.Intl.pluralLogic(
      days,
      locale: localeName,
      other: '$days hari',
      one: '1 hari',
    );
    return 'Garansi berakhir dalam $_temp0';
  }

  @override
  String get todayPrioritySheetRaw => 'Yang Anda tulis';

  @override
  String get todayPrioritySheetType => 'Jenis';

  @override
  String get todayPrioritySheetDate => 'Tanggal';

  @override
  String get todayPrioritySheetSource => 'Sumber';

  @override
  String get todayPrioritySheetConfirmed => 'Dikonfirmasi pada';

  @override
  String get todayPrioritySourceUserManual => 'Anda ketik sendiri';

  @override
  String get todayPrioritySourceImportCsv => 'Impor CSV';

  @override
  String get todayPrioritySourceHealthkit => 'Data kesehatan';

  @override
  String get todayPrioritySourceCalendar => 'Kalender';

  @override
  String get todayPrioritySourcePhotoOcr => 'Pindai foto';

  @override
  String get todayPrioritySourceParsedAi => 'Dibaca dari teks Anda';

  @override
  String xferLegacyHint(String feature) {
    return 'Ingin menyimpan salinan? Buat dulu file terenkripsi dengan “$feature”.';
  }

  @override
  String get xferLegacyDelete => 'Hapus';

  @override
  String get xferLegacyKeep => 'Simpan dulu';

  @override
  String get xferLegacyConfirmTitle => 'Hapus file cadangan lama?';

  @override
  String get xferLegacyConfirmBody =>
      'File akan dihapus dari ponsel ini dan tidak dapat dikembalikan.';

  @override
  String get xferLegacyDeleted => 'File cadangan lama dihapus.';

  @override
  String get xferLegacyShared =>
      'File ini mungkin juga berisi entri orang lain yang pernah memakai aplikasi di ponsel ini.';

  @override
  String get xferLegacyOnlyCopy =>
      'Salah satu file ini mungkin berisi entri yang tidak ada di aplikasi. Jika Anda menghapusnya, entri itu hilang selamanya.';

  @override
  String get xferLegacyReview => 'Tinjau';

  @override
  String get xferLegacyDeleteFailed =>
      'File cadangan lama tidak dapat dihapus. Silakan coba lagi.';

  @override
  String get xferDeviceBackupNotice =>
      'Cadangan bawaan ponsel Anda (iCloud atau Google) tidak mencakup data LifeOS Anda. Sebelum berganti ponsel, buat file pemindahan di sini. Baris jurnal syukur belum ada di file itu.';

  @override
  String xferBackupNotice(String feature) {
    return 'Cadangan teks biasa yang baru tidak lagi dibuat. Untuk mencadangkan atau memindahkan data Anda, gunakan “$feature” di Pengaturan.';
  }

  @override
  String get memoryAskEntry => 'Tanya catatan saya';

  @override
  String get memoryAskHint => 'mis. Tagihan apa yang jatuh tempo bulan lalu?';

  @override
  String get memoryAskSend => 'Tanya';

  @override
  String get memoryNotUnderstood =>
      'Saya tidak mengerti. Anda bisa bertanya seperti:';

  @override
  String get memoryExampleBill => 'Tagihan apa yang jatuh tempo bulan lalu?';

  @override
  String get memoryExampleWarranty =>
      'Apakah ada garansi yang segera berakhir?';

  @override
  String get memoryExampleAppointment => 'Ada janji temu minggu ini?';

  @override
  String get memoryUnreadable =>
      'Saya tidak bisa membaca catatan Anda sekarang, jadi tidak bisa menjawab. Coba lagi nanti.';

  @override
  String get memoryUnsupported =>
      'Saya belum bisa menjawabnya dari catatan Anda. Pengeluaran, pemasukan, total, dan data kesehatan tidak termasuk.';

  @override
  String get memoryTopicBill => 'tagihan';

  @override
  String get memoryTopicAppointment => 'janji temu';

  @override
  String get memoryTopicWarranty => 'garansi';

  @override
  String get memoryPeriodAll => 'Semua tanggal';

  @override
  String get memoryPeriodToday => 'Hari ini';

  @override
  String get memoryPeriodTomorrow => 'Besok';

  @override
  String get memoryPeriodThisWeek => 'Minggu ini';

  @override
  String get memoryPeriodLastWeek => 'Minggu lalu';

  @override
  String get memoryPeriodThisMonth => 'Bulan ini';

  @override
  String get memoryPeriodLastMonth => 'Bulan lalu';

  @override
  String get memoryPeriodUpcoming =>
      'Mendatang (hari ini hingga 30 hari ke depan)';

  @override
  String memoryPeriodNextDays(int days) {
    String _temp0 = intl.Intl.pluralLogic(
      days,
      locale: localeName,
      other: '$days hari',
      one: '1 hari',
    );
    return '$_temp0 ke depan';
  }

  @override
  String memoryPeriodLastDays(int days) {
    String _temp0 = intl.Intl.pluralLogic(
      days,
      locale: localeName,
      other: '$days hari',
      one: '1 hari',
    );
    return '$_temp0 terakhir';
  }

  @override
  String memoryPeriodLine(String period) {
    return 'Periode: $period';
  }

  @override
  String memoryHeadlineFound(int n, String topic) {
    String _temp0 = intl.Intl.pluralLogic(
      n,
      locale: localeName,
      other: '$n catatan $topic',
      one: '1 catatan $topic',
    );
    return '$_temp0';
  }

  @override
  String get memoryAnswerYes => 'Ya';

  @override
  String memoryNoneInRange(String topic) {
    return 'Anda tidak punya catatan $topic yang dikonfirmasi pada periode ini.';
  }

  @override
  String memoryNoRecords(String topic) {
    return 'Anda belum mengonfirmasi catatan $topic apa pun, jadi saya tidak tahu.';
  }

  @override
  String get memoryLimitsTitle => 'Batasan';

  @override
  String get memoryLimitOnlyConfirmed =>
      'Hanya catatan yang Anda konfirmasi yang dihitung.';

  @override
  String get memoryLimitBillNoPayment =>
      'Tagihan tidak menyimpan status pembayaran, jadi saya tidak bisa bilang mana yang sudah dibayar.';

  @override
  String get memoryLimitWarrantyEnd =>
      'Tanggal garansi yang tersimpan dianggap sebagai tanggal berakhirnya.';

  @override
  String get memorySourcesTitle => 'Catatan sumber';

  @override
  String get memoryItemAmount => 'Jumlah';

  @override
  String get settingsStreakShowTitle => 'Tampilkan rentetan';

  @override
  String get settingsStreakShowSub =>
      'Nonaktif secara default. Satu hari terlewat tidak memutus rentetan.';

  @override
  String get settingsStreakPauseTitle => 'Jeda rentetan';

  @override
  String get settingsStreakPauseSub =>
      'Hari yang dijeda tidak memutus dan tidak dihitung dalam rentetan. Matikan untuk melanjutkan.';

  @override
  String get todayFocusTitle => 'Fokus Hari Ini';

  @override
  String get todayFocusSub => 'Pilih apa yang tampil lebih dulu';

  @override
  String get todayFocusIntro =>
      'Pilih apa yang ingin ditampilkan lebih dulu di Hari Ini. Jika kosong, urutan umum dipakai.';

  @override
  String get todayFocusAreaBills => 'Tagihan';

  @override
  String get todayFocusAreaAppointments => 'Janji temu';

  @override
  String get todayFocusAreaWarranties => 'Garansi';

  @override
  String get todayFocusGeneralHint =>
      'Tidak ada pilihan: Hari Ini memakai urutan umum.';

  @override
  String get todayFocusSave => 'Simpan';

  @override
  String get todayFocusSaved => 'Fokus disimpan';

  @override
  String get todayFocusOnbTitle =>
      'Apa yang perlu diutamakan Hari Ini? (opsional)';

  @override
  String get nehirSensitiveShow => 'Tampilkan catatan sensitif';

  @override
  String get nehirSensitiveShowSub =>
      'Kesehatan, uang, dan catatan pribadi di alur hari ini. Nonaktif sampai kamu mengaktifkannya.';

  @override
  String get nehirSensitiveJournalHidden =>
      'Catatan jurnal lama tetap tersembunyi selama catatan sensitif nonaktif.';

  @override
  String get nehirAxisPast => 'Sudah lewat';

  @override
  String get nehirAxisNow => 'Sekarang';

  @override
  String get nehirAxisFuture => 'Akan datang';

  @override
  String get nehirAxisDayEnd => 'Akhir hari';

  @override
  String get nehirAxisTimed => 'Dengan jam';

  @override
  String nehirTomorrowRows(int n) {
    String _temp0 = intl.Intl.pluralLogic(
      n,
      locale: localeName,
      other: '$n',
      one: '$n',
    );
    return 'Besok · $_temp0 item';
  }

  @override
  String get nehirTomorrowNone => 'Besok · tidak ada rencana';

  @override
  String get nehirEmptyPlan => 'Tidak ada rencana hari ini.';

  @override
  String get nehirSaySomething => 'Anda bisa bilang:';

  @override
  String get nehirExample1 => 'I have a doctor appointment tomorrow';

  @override
  String get nehirExample2 => 'My bills in the next 14 days?';

  @override
  String get nehirExample3 => 'Ada perangkat yang garansinya segera berakhir?';

  @override
  String get nehirMood => 'Suasana hati';

  @override
  String get nehirJournalHint => 'Jurnal… apa yang sedang Anda pikirkan?';

  @override
  String get nehirJournalSave => 'Simpan';

  @override
  String get nehirJournalSaved => 'Jurnal disimpan';

  @override
  String get nehirJournalReadOnly =>
      'Jurnal hanya bisa ditulis pada hari ini; hari yang dipilih hanya bisa dilihat.';

  @override
  String get nehirJournalNone => 'Tidak ada jurnal untuk hari tersebut.';

  @override
  String get nehirMore => 'Lainnya';

  @override
  String get nehirArchive => 'Arsip — hari-hari lalu';

  @override
  String get nehirPrograms => 'Program';

  @override
  String get nehirAiJournal => 'Jurnal AI';

  @override
  String get nehirZReport => 'Laporan Z';

  @override
  String get nehirQuickTooltip => 'Entri cepat';

  @override
  String get nehirQuickTitle => 'Entri cepat';

  @override
  String get nehirQuickNote =>
      'Entri manual. Cara utama: Ceritakan atau tanyakan.';

  @override
  String get nehirSummaryTitle => 'Ringkasan hari';

  @override
  String get nehirSummaryNone => 'Tidak ada yang tercatat untuk hari tersebut.';

  @override
  String nehirSummaryRoutines(int done, int total) {
    return 'Rutinitas: $done dari $total selesai';
  }

  @override
  String nehirSummaryRecords(int n) {
    return 'Catatan terkonfirmasi: $n';
  }

  @override
  String nehirSummaryWater(int ml) {
    return 'Air: $ml ml';
  }

  @override
  String get nehirWaterTitle => 'Air';

  @override
  String get nehirWaterAdd250 => '+250 ml';

  @override
  String get nehirWaterAdd500 => '+500 ml';

  @override
  String get nehirWaterTodayOnly => 'Air hanya bisa ditambahkan hari ini.';

  @override
  String get nehirJumpTomorrow => 'Besok';

  @override
  String get nehirJumpNextWeek => 'Minggu depan';

  @override
  String get nehirJumpNextMonth => 'Bulan depan';

  @override
  String get nehirJumpClose => 'Tutup';

  @override
  String get nehirPrevMonth => 'Bulan sebelumnya';

  @override
  String get nehirNextMonth => 'Bulan berikutnya';

  @override
  String get nehirPrevWeek => 'Minggu sebelumnya';

  @override
  String get nehirNextWeek => 'Minggu berikutnya';

  @override
  String get nehirWeeklySummary => 'Ringkasan mingguan';

  @override
  String get nehirMonthlyDigest => 'Ringkasan bulanan';

  @override
  String get nehirCellToday => 'hari ini';

  @override
  String get nehirAmendKeepsOld => 'Nilai lama tetap ada di riwayat perubahan.';

  @override
  String get nehirAmendSaved => 'Koreksi disimpan; nilai lama ada di riwayat.';

  @override
  String get nehirAmendFailed =>
      'Koreksi tidak dapat disimpan; catatan tidak berubah.';

  @override
  String get nehirAmendNotForKind =>
      'Catatan pengukuran dan keuangan juga ditulis ke layar lain, sehingga tidak bisa dikoreksi di sini; ubah di layar yang sesuai.';

  @override
  String get nehirAmendFuture =>
      'Catatan yang sudah selesai (struk) tidak dapat dipindahkan ke tanggal mendatang.';

  @override
  String nehirAreaFinanceToday(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count transaksi hari ini',
      one: '1 transaksi hari ini',
    );
    return '$_temp0';
  }

  @override
  String nehirAreaHealthToday(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count catatan kesehatan hari ini',
      one: '1 catatan kesehatan hari ini',
    );
    return '$_temp0';
  }

  @override
  String nehirAreaLifeRoutines(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count rutinitas aktif',
      one: '1 rutinitas aktif',
    );
    return '$_temp0';
  }

  @override
  String get nehirAreasNote =>
      'Membuka layar bidang yang sudah ada; catatan Anda tetap di tempatnya.';

  @override
  String get importPdfFormatNote =>
      'Rekening koran PDF dengan teks yang dapat dipilih juga dibaca di perangkat Anda; PDF hasil pindai tidak didukung.';

  @override
  String get importPdfNoText =>
      'Tidak ada teks yang ditemukan di PDF ini. Mungkin berupa hasil pindai, dan LifeOS tidak melakukan OCR.';

  @override
  String get importPdfNoRows =>
      'Tidak ditemukan baris yang berisi tanggal dan jumlah di PDF ini.';

  @override
  String get importPdfEncrypted =>
      'PDF ini dilindungi kata sandi atau dienkripsi; hapus perlindungannya lalu coba lagi.';

  @override
  String get importPdfUnreadable =>
      'PDF ini tidak dapat dibaca; file mungkin rusak.';

  @override
  String importPdfTooManyPages(int max) {
    return 'PDF ini memiliki lebih dari $max halaman; pisahkan lalu coba lagi.';
  }

  @override
  String get nehirChangesTitle => 'Perubahan';

  @override
  String get nehirChangesPeriodLabel => 'Rentang waktu';

  @override
  String get nehirChangesPeriodWeek => 'Minggu lalu';

  @override
  String get nehirChangesPeriodMonth => 'Bulan ini';

  @override
  String nehirChangesRecordDays(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count hari dengan catatan dalam rentang ini',
      one: '1 hari dengan catatan dalam rentang ini',
    );
    return '$_temp0';
  }

  @override
  String get nehirChangesSourceRecords => 'Sumber: catatan pengukuran';

  @override
  String nehirChangesSourcePairDays(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'Sumber: $count hari bersama',
      one: 'Sumber: 1 hari bersama',
    );
    return '$_temp0';
  }

  @override
  String get nehirChangesConfCounted => 'Keyakinan: dihitung dari catatan';

  @override
  String get nehirChangesConfStrong => 'Keyakinan: tinggi';

  @override
  String get nehirChangesConfCandidate => 'Keyakinan: kandidat';

  @override
  String get nehirChangesRelationLabel =>
      'Kemungkinan hubungan (bukan sebab-akibat)';

  @override
  String get nehirChangesNoDiff =>
      'Perbandingan dengan rentang sebelumnya belum tersedia; di sini hanya ditampilkan yang dapat dihitung dari catatan.';

  @override
  String get nehirChangesEmpty =>
      'Tidak ada catatan untuk ditampilkan dalam rentang ini. Catatan akan muncul di sini saat Anda menambahkannya.';

  @override
  String get nehirChangesMismatchLabel => 'Ketidakkonsistenan';

  @override
  String get lifeStringsChatAdd => 'Tambah di obrolan';

  @override
  String get lifeStringsChatReply => 'Balas di obrolan';

  @override
  String get lifeStringsChatFix => 'Perbaiki di obrolan';

  @override
  String get lifeStringsChatAsk => 'Tanya di obrolan';

  @override
  String get lifeStringsNotMedical => 'Ini bukan saran medis.';

  @override
  String get lifeStringsNotInvestment => 'Ini bukan saran investasi.';

  @override
  String get lifeStringsCorrelationNote =>
      'Pola adalah korelasi, bukan sebab. Bukan diagnosis atau saran, hanya sinyal yang layak dipantau.';

  @override
  String get lifeStringsToday => 'Hari Ini';

  @override
  String get lifeStringsGoalsLabel => 'Target hari ini';

  @override
  String get lifeStringsSearch => 'Cari';

  @override
  String lifeStringsTasksProgress(int pct) {
    return 'Tugas selesai $pct%';
  }

  @override
  String get lifeStringsTasksName => 'Tugas harian';

  @override
  String get lifeStringsWaterName => 'Air';

  @override
  String get lifeStringsCaloriesIn => 'Kalori masuk';

  @override
  String lifeStringsTasksValue(int done, int total) {
    String _temp0 = intl.Intl.pluralLogic(
      total,
      locale: localeName,
      other: '$total',
      one: '$total',
    );
    return '$done / $_temp0 tugas';
  }

  @override
  String get lifeStringsRoutines => 'Rutinitas';

  @override
  String lifeStringsRoutinesDone(int done, int total) {
    return '$done / $total selesai';
  }

  @override
  String get lifeStringsRoutinesEmpty => 'Belum ada rutinitas.';

  @override
  String get lifeStringsTasksTitle => 'Tugas hari ini';

  @override
  String get lifeStringsDiscover => 'Jelajahi';

  @override
  String lifeStringsAreaCount(int n) {
    String _temp0 = intl.Intl.pluralLogic(
      n,
      locale: localeName,
      other: '$n',
      one: '$n',
    );
    return '$_temp0 bidang';
  }

  @override
  String get lifeStringsInsights => 'Wawasan';

  @override
  String get lifeStringsPatternsTag => 'Pola';

  @override
  String get lifeStringsInsightTag => 'Wawasan';

  @override
  String get lifeStringsSuggestionTag => 'Saran';

  @override
  String get yasamStringsSections => 'Bagian';

  @override
  String get yasamStringsAlignmentBarLabel => 'Keselarasan hari ini';

  @override
  String get yasamStringsGoalIntroTitle =>
      'Menyusun target tidak lagi di layar ini';

  @override
  String get yasamStringsGoalIntroBody =>
      'Menyusun target lewat obrolan segera hadir. Untuk sementara layar ini menampilkan target Anda yang tersimpan.';

  @override
  String get yasamStringsGoalSafetyNote =>
      'Menyusun target bukanlah penilaian medis atau psikologis. Jika Anda berpikir untuk menyakiti diri Anda sendiri, obrolan akan mengarahkan Anda ke layanan bantuan; dalam keadaan darurat, hubungi nomor darurat setempat.';

  @override
  String get yasamStringsGoalsSaved => 'Target tersimpan';

  @override
  String get yasamStringsGoalsNoneSaved => 'Belum ada target tersimpan.';

  @override
  String get yasamStringsHabitsTitle => 'Kebiasaan Anda';

  @override
  String get yasamStringsHabitsEmpty => 'Belum ada kebiasaan.';

  @override
  String yasamStringsStreakDays(int n) {
    return '$n hr';
  }

  @override
  String get yasamStringsHabitDoneToday => 'Selesai hari ini';

  @override
  String get yasamStringsHabitNotYet => 'Belum hari ini';

  @override
  String yasamStringsWeekOf(int w) {
    return 'Minggu $w / 12';
  }

  @override
  String get yasamStringsQpGoals => 'Target';

  @override
  String get yasamStringsQpEmptyBody => 'Tidak ada rencana untuk kuartal ini.';

  @override
  String get yasamStringsQpTimeline => 'Tonggak';

  @override
  String get yasamStringsQpNoMilestones => 'Belum ada tonggak.';

  @override
  String get benStringsSettingsTitle => 'Saya';

  @override
  String get benStringsForget => 'Lupakan';

  @override
  String get benStringsAddFact => 'Tambah';

  @override
  String get benStringsSelected => 'Dipilih';

  @override
  String get benStringsProfileSummaryLabel => 'Ringkasan profil';

  @override
  String get benStringsSaving => 'Menyimpan';

  @override
  String get benStringsPlanSelected => 'dipilih';

  @override
  String get benStringsPlanNotSelected => 'tidak dipilih';

  @override
  String get benStringsLastBackup => 'Cadangan terakhir';

  @override
  String get benStringsNoBackupYet => 'Belum ada cadangan';

  @override
  String get benStringsOnThisDevice => 'Di perangkat ini';

  @override
  String get benStringsDays7 => '7 hari';

  @override
  String get benStringsDays30 => '30 hari';

  @override
  String get benStringsArchivedSection => 'Diarsipkan';

  @override
  String get benStringsSupportSection => 'Dukungan';

  @override
  String get benStringsExportSection => 'Ekspor';

  @override
  String get benStringsLogsLevelSection => 'Level';

  @override
  String get benStringsLogsActionsSection => 'Tindakan';

  @override
  String get benStringsLogsEntriesSection => 'Entri';

  @override
  String get yasamStringsGratitudeScreenTitle => 'Jurnal syukur';

  @override
  String get yasamStringsGratitudeWeekLabel => '7 hari terakhir';

  @override
  String yasamStringsGratitudeNoteCount(int n) {
    String _temp0 = intl.Intl.pluralLogic(
      n,
      locale: localeName,
      other: '$n',
      one: '$n',
    );
    return '$_temp0 catatan';
  }

  @override
  String get yasamStringsGratitudeYesterday => 'Kemarin';

  @override
  String get yasamStringsGratitudeEmpty => 'Belum ada catatan syukur.';

  @override
  String get yasamStringsMeditationScreenTitle => 'Meditasi';

  @override
  String get yasamStringsBreathingScreenTitle => 'Napas';

  @override
  String get yasamStringsLifestyleActivitiesTitle => 'Aktivitas gaya hidup';

  @override
  String get yasamStringsStatusTodo => 'Akan dikerjakan';

  @override
  String get yasamStringsStatusInProgress => 'Berlangsung';

  @override
  String get yasamStringsStatusCompleted => 'Selesai';

  @override
  String get yasamStringsStatusDropped => 'Dihentikan';

  @override
  String get yasamStringsJournalNoEntry => 'Tidak ada entri untuk hari ini.';

  @override
  String get yasamStringsJournalRecent => 'Entri terbaru';

  @override
  String get yasamStringsJournalCaffeine => 'Kafein (cangkir)';

  @override
  String get yasamStringsJournalAlcohol => 'Alkohol (unit)';

  @override
  String get yasamStringsJournalScreen => 'Waktu layar';

  @override
  String get yasamStringsJournalOutdoor => 'Waktu di luar ruangan';

  @override
  String get yasamStringsJournalSocial => 'Kontak sosial';

  @override
  String get yasamStringsJournalStress => 'Tingkat stres';

  @override
  String get yasamStringsJournalNotes => 'Catatan';

  @override
  String yasamStringsMinutesShort(int m) {
    return '$m mnt';
  }

  @override
  String yasamStringsHoursMinutesShort(int h, int r) {
    return '$h jam $r mnt';
  }

  @override
  String yasamStringsHoursShort(int h) {
    return '$h jam';
  }

  @override
  String get yasamStringsCharacterScreenTitle => 'Karakter';

  @override
  String get yasamStringsVisionScreenTitle => 'Visi';

  @override
  String get yasamStringsVisionEmpty => 'Belum ada visi yang ditulis.';

  @override
  String get yasamStringsAreaHealth => 'Kesehatan';

  @override
  String get yasamStringsAreaWealth => 'Uang';

  @override
  String get yasamStringsAreaRelationships => 'Hubungan';

  @override
  String get yasamStringsAreaGrowth => 'Pertumbuhan';

  @override
  String get yasamStringsAreaContribution => 'Kontribusi';

  @override
  String get yasamStringsAreaLifestyle => 'Gaya hidup';

  @override
  String get yasamStringsProjectScreenTitle => 'Proyek';

  @override
  String get yasamStringsProjectNoSteps => 'Belum ada langkah.';

  @override
  String get yasamStringsProjectSteps => 'Langkah';

  @override
  String get yasamStringsFreedomScreenTitle => 'Kalkulator kebebasan';

  @override
  String get yasamStringsTemplatesChatHint =>
      'Menerapkan templat lewat obrolan segera hadir.';

  @override
  String get financeForecastTitle => '30/90 hari ke depan';

  @override
  String get financeForecastRowSub => 'Perkiraan dari catatan Anda';

  @override
  String get financeForecastRange30 => '30 hari';

  @override
  String get financeForecastRange90 => '90 hari';

  @override
  String get financeForecastLoad => 'Langganan dan tagihan';

  @override
  String get financeForecastIncome => 'Pemasukan yang diharapkan';

  @override
  String get financeForecastVar => 'Perkiraan pengeluaran harian';

  @override
  String get financeForecastNet => 'Bersih';

  @override
  String financeForecastSkipped(int count) {
    return 'Tidak masuk perkiraan: $count (tanggal atau periode tidak dapat dipakai)';
  }

  @override
  String get financeForecastEmptyTitle => 'Belum ada yang bisa diperkirakan';

  @override
  String get financeForecastEmptyBody =>
      'Tambahkan langganan atau pemasukan dengan tanggal jatuh tempo, serta pengeluaran beberapa hari, lalu perkiraan akan muncul di sini.';

  @override
  String get financeForecastDisclaimer =>
      'Ini perkiraan, bukan kepastian. Dasarnya catatan yang Anda simpan dan pengeluaran sebelumnya.';

  @override
  String get financeForecastError => 'Perkiraan tidak dapat dimuat.';

  @override
  String financeForecastRangeLine(String low, String high) {
    return 'Kisaran kemungkinan: $low sampai $high';
  }

  @override
  String get financeForecastRangeNote =>
      'Kisaran berdasarkan pengeluaran harian Anda selama 90 hari terakhir. Ini perkiraan, kenyataannya bisa berbeda.';

  @override
  String get chatClose => 'Tutup obrolan';

  @override
  String get chatGuide =>
      'Tulis, ucapkan, atau foto apa yang Anda lakukan hari ini; LifeOS mencatatnya. Anda juga bisa bertanya tentang catatan Anda di sini.';

  @override
  String get chatHint => 'Pesan';

  @override
  String get chatHintAiOff => 'Tulis sekarang; diproses nanti';

  @override
  String get chatAiOffTitle => 'AI sedang nonaktif';

  @override
  String get chatAiOffBody =>
      'Saya menyimpan tulisan Anda sebagai catatan. Saat AI aktif, saya akan mengubahnya menjadi catatan data dan meminta persetujuan Anda.';

  @override
  String chatPending(int n) {
    String _temp0 = intl.Intl.pluralLogic(
      n,
      locale: localeName,
      other: '$n',
      one: '$n',
    );
    return '$_temp0 catatan menunggu';
  }

  @override
  String chatPendingReady(int n) {
    String _temp0 = intl.Intl.pluralLogic(
      n,
      locale: localeName,
      other: '$n',
      one: '$n',
    );
    return 'AI aktif. Mau saya ubah $_temp0 catatan yang menunggu menjadi catatan data?';
  }

  @override
  String get chatProcessNow => 'Proses sekarang';

  @override
  String get chatAdd => 'Tambah';

  @override
  String get chatPhoto => 'Foto';

  @override
  String get chatReceipt => 'Struk';

  @override
  String get chatGallery => 'Galeri';

  @override
  String get chatPhotoReceived =>
      'Foto Anda sudah saya terima. Membaca catatan dari gambar belum tersambung; tulis apa isinya dan saya akan mencatatnya.';

  @override
  String get chatPhotoLost =>
      'Foto yang Anda pilih sebelum aplikasi tertutup tidak dapat disimpan. Pilih lagi jika masih diperlukan.';

  @override
  String get chatTemporaryStart => 'Mulai obrolan sementara';

  @override
  String get chatTemporaryEnd => 'Akhiri obrolan sementara';

  @override
  String get chatTemporaryBanner =>
      'Obrolan sementara: saat Anda keluar, tidak ada yang tersisa di ponsel ini. Yang Anda simpan sendiri tetap ada, tanpa kata-kata ini.';

  @override
  String get chatTemporaryToPhone =>
      'Kata-kata Anda tidak dikirim ke siapa pun: hanya dibaca di ponsel ini.';

  @override
  String get chatTemporaryToAi =>
      'Kata-kata Anda dikirim ke AI online hanya jika Anda setuju untuk setiap pesan. Server LifeOS tidak menyimpan teks maupun sidik jarinya; untuk batas harian Anda, server hanya menyimpan akun, ID, sesi masuk, waktu, jenis, paket, daftar harga, panjang dalam token, biaya, dan status selesai setiap permintaan.';

  @override
  String get chatTemporaryNotKept =>
      'Tidak disimpan: obrolan sementara tidak menyimpan apa pun untuk nanti. Ucapkan lagi di obrolan biasa jika ingin menyimpannya.';

  @override
  String get chatVoiceStart => 'Dikte';

  @override
  String get chatVoiceStop => 'Berhenti mendengarkan';

  @override
  String get chatSend => 'Kirim';

  @override
  String chatCandidates(int n) {
    String _temp0 = intl.Intl.pluralLogic(
      n,
      locale: localeName,
      other: '$n',
      one: '$n',
    );
    return 'Saya menemukan $_temp0 catatan. Akan saya simpan setelah Anda setuju:';
  }

  @override
  String get chatApprove => 'Setujui';

  @override
  String get chatFix => 'Ubah';

  @override
  String chatApplied(int n) {
    String _temp0 = intl.Intl.pluralLogic(
      n,
      locale: localeName,
      other: '$n',
      one: '$n',
    );
    return '$_temp0 catatan disimpan.';
  }

  @override
  String get chatNothingApplied =>
      'Tidak ada yang bisa disimpan. Tulisan Anda tetap ada; coba lagi.';

  @override
  String get chatFixHint => 'Ubah pesannya lalu kirim lagi.';

  @override
  String get chatFixKeptPending =>
      'Kolom sudah berisi teks; catatan Anda yang menunggu tetap disimpan.';

  @override
  String get chatDeleteNote => 'Hapus catatan';

  @override
  String get chatNoRecords =>
      'Saya tidak bisa mengubahnya menjadi catatan. Bisa tambahkan sedikit detail?';

  @override
  String get chatThinking => 'Sedang berpikir…';

  @override
  String get chatUnknownRow => 'Tidak dipahami';

  @override
  String get chatSaveFailed =>
      'Saya tidak bisa menyimpan catatan. Tulisan Anda tetap ada; coba lagi.';

  @override
  String get chatTwinSkipped =>
      'Catatan serupa sudah ada; tidak ditambahkan lagi.';

  @override
  String get chatFailedBeforeWrite =>
      'Tidak dapat diproses. Tidak ada yang disimpan.';

  @override
  String get chatKindWater => 'air';

  @override
  String get chatKindSleep => 'tidur';

  @override
  String get chatKindExpense => 'pengeluaran';

  @override
  String get chatKindIncome => 'pemasukan';

  @override
  String get chatKindMood => 'suasana hati';

  @override
  String get chatKindRecord => 'catatan';

  @override
  String get chatExampleWater => 'drank 500 ml water';

  @override
  String get chatExampleSleep => 'slept 7 hours';

  @override
  String get chatExampleExpense => 'Rp 120 belanja';

  @override
  String get chatExampleIncome => 'Rp 3000 salary';

  @override
  String get chatExampleMood => 'mood 4';

  @override
  String chatAskAmount(String names, String example) {
    return 'Saya butuh jumlah yang tepat untuk mencatatnya ($names). Belum ada catatan yang disimpan; bisa tulis ulang dengan jumlahnya? Contoh: $example';
  }

  @override
  String chatRawLine(String raw) {
    return 'Yang Anda tulis: “$raw”';
  }

  @override
  String get chatHedgeNote =>
      'Kalimatnya tampak kurang pasti (negatif, lampau, atau akan datang?). Periksa teks aslinya dan setujui hanya jika benar.';

  @override
  String chatLabUnitNote(String unit) {
    return ' (satuan tidak ditulis; disimpan sebagai $unit)';
  }

  @override
  String chatLabRow(String marker, String value, String unit, String unitNote) {
    return 'Nilai lab: $marker = $value $unit$unitNote';
  }

  @override
  String chatLabAskNoValue(String marker) {
    return '$marker: nilai tidak ditulis';
  }

  @override
  String chatLabAskAmbiguous(String marker) {
    return '$marker: angkanya tidak jelas (pemisah desimal?)';
  }

  @override
  String chatLabAskUnit(String marker, String unit) {
    return '$marker: satuannya bukan $unit; saya tidak mengonversi satuan';
  }

  @override
  String chatAskLab(String parts) {
    return 'Catatan lab memerlukan nilai dan satuan yang jelas. Tidak ada yang disimpan. $parts. Contoh: hemoglobin 13.5 g/dL';
  }

  @override
  String get chatTimingMorning => 'pagi';

  @override
  String get chatTimingNoon => 'siang';

  @override
  String get chatTimingEvening => 'malam';

  @override
  String get chatMedKindSupplement => 'Suplemen';

  @override
  String get chatMedKindMedication => 'Obat';

  @override
  String get chatFreqWeekly => 'mingguan';

  @override
  String get chatFreqDaily => 'harian';

  @override
  String chatMedRow(
    String kind,
    String name,
    String dose,
    String freq,
    String timing,
  ) {
    return 'Rencana $kind: $name · $dose · $freq$timing · mulai: hari ini';
  }

  @override
  String chatMedExists(String name) {
    return '$name sudah ada di rencana Anda; tidak ditambahkan lagi.';
  }

  @override
  String get chatHabitFreqDaily => 'setiap hari';

  @override
  String chatHabitFreqWeekly(int n) {
    String _temp0 = intl.Intl.pluralLogic(
      n,
      locale: localeName,
      other: '$n',
      one: '$n',
    );
    return '$_temp0 hari seminggu';
  }

  @override
  String chatHabitAddRow(String name, String freq) {
    return 'Kebiasaan baru: $name · $freq';
  }

  @override
  String chatHabitExists(String name) {
    return 'Kebiasaan $name sudah ada; tidak ditambahkan lagi.';
  }

  @override
  String chatHabitDoneRow(String name) {
    return 'Kebiasaan selesai: $name';
  }

  @override
  String chatHabitAlreadyDone(String name) {
    return '$name sudah ditandai hari ini; saya tidak menulis apa pun.';
  }

  @override
  String chatGoalRow(String title, String target) {
    return 'Target baru: $title · nilai target: $target · bidang: kehidupan';
  }

  @override
  String chatGoalExists(String title) {
    return 'Target $title sudah ada di rencana; tidak ditambahkan lagi.';
  }

  @override
  String get chatGoalNoPlan =>
      'Belum ada rencana kuartal yang aktif; buat dulu (mis. create 2026 Q4 plan). Saya tidak menulis apa pun.';

  @override
  String get chatGoalPlanFull =>
      'Rencana aktif sudah punya 4 target; saya tidak menambah lagi.';

  @override
  String chatPlanRow(String title, String range) {
    return 'Rencana kuartal: $title · $range';
  }

  @override
  String chatQuarterRange1(int year) {
    return 'Jan–Mar $year';
  }

  @override
  String chatQuarterRange2(int year) {
    return 'Apr–Jun $year';
  }

  @override
  String chatQuarterRange3(int year) {
    return 'Jul–Sep $year';
  }

  @override
  String chatQuarterRange4(int year) {
    return 'Okt–Des $year';
  }

  @override
  String chatPlanExists(String title) {
    return 'Rencana untuk $title (atau yang tumpang tindih) sudah ada; tidak ditambahkan lagi.';
  }

  @override
  String chatGratitudeRow(int line, String text) {
    return 'Jurnal syukur (hari ini, baris $line): $text';
  }

  @override
  String get chatGratitudeFull =>
      'Jurnal syukur hari ini sudah punya 3 baris; saya tidak menimpanya.';

  @override
  String get chatGratitudeExists =>
      'Baris itu sudah ada di jurnal syukur hari ini; tidak ditambahkan lagi.';

  @override
  String chatMixedLife(String parts) {
    return 'Ada lebih dari satu entri dalam satu pesan; tidak ada yang saya tulis. Kirim secara terpisah: $parts';
  }

  @override
  String chatAskMedNoDose(String name) {
    return '$name: dosis tidak ditulis';
  }

  @override
  String get chatAskMedNoName => 'nama tidak ditulis';

  @override
  String chatAskMedNoFrequency(String name) {
    return '$name: frekuensi tidak ditulis (harian / mingguan)';
  }

  @override
  String get chatAskHabitNoName => 'nama kebiasaan tidak ditulis';

  @override
  String chatAskHabitNoWeeklyCount(String name) {
    return '$name: berapa hari seminggu (1-7)?';
  }

  @override
  String get chatAskHabitNotFound =>
      'saya tidak menemukan kebiasaan dengan nama itu';

  @override
  String get chatAskGoalNoName => 'nama target tidak ditulis';

  @override
  String chatAskGoalNoTarget(String name) {
    return '$name: nilai target tidak ditulis sebagai satu angka (mis. 12 buku)';
  }

  @override
  String get chatAskPlanNoQuarter =>
      'kuartal yang mana? (mis. create 2026 Q4 plan)';

  @override
  String get chatAskGratitudeNoText =>
      'teks syukur tidak ditulis (mis. gratitude: my family is well)';

  @override
  String chatAskLife(String parts) {
    return 'Ada detail yang kurang. Tidak ada yang disimpan. $parts. Contoh: add metformin 500 mg every day · add habit: walking';
  }

  @override
  String chatPssIntro(String scale) {
    return 'PSS-10: pikirkan sebulan terakhir. Saya akan mengajukan 10 pertanyaan; jawab tiap pertanyaan dengan angka 0–4 atau dengan kata-kata ($scale). Tulis \"cancel\" untuk berhenti. Ini bukan diagnosis atau interpretasi medis.';
  }

  @override
  String chatPssQuestion(int n, String text) {
    return 'Pertanyaan $n/10: $text';
  }

  @override
  String get chatPssInvalid =>
      'Saya tidak bisa membaca itu sebagai jawaban; tidak ada yang disimpan. Tulis angka 0–4 atau salah satu pilihan. Saya tanyakan pertanyaan yang sama lagi.';

  @override
  String get chatPssCancelled => 'PSS-10 dibatalkan. Tidak ada yang disimpan.';

  @override
  String chatPssCardTitle(int total) {
    return 'PSS-10 selesai. Total: $total/40. Akan saya simpan setelah Anda setuju:';
  }

  @override
  String chatPssRow(int n, int answer, String label) {
    return 'Butir $n: $answer ($label)';
  }

  @override
  String chatPssTotalRow(int total) {
    return 'Total: $total/40 (butir 4, 5, 7, dan 8 diberi skor terbalik)';
  }

  @override
  String get chatEditKindMed => 'rencana obat/suplemen';

  @override
  String get chatEditKindHabit => 'kebiasaan';

  @override
  String get chatEditKindGoal => 'target';

  @override
  String get chatEditKindGratitude => 'baris syukur';

  @override
  String get chatEditKindWater => 'catatan air';

  @override
  String get chatEditKindSleep => 'catatan tidur';

  @override
  String get chatEditKindExpense => 'catatan pengeluaran';

  @override
  String get chatEditKindIncome => 'catatan pemasukan';

  @override
  String get chatEditKindMood => 'catatan suasana hati';

  @override
  String get chatEditKindLab => 'catatan lab';

  @override
  String get chatEditKindPlan => 'rencana kuartal';

  @override
  String get chatEditAnyKind => 'catatan yang dapat diubah';

  @override
  String get chatEditBulk =>
      'Saya tidak menghapus secara massal. Sebutkan satu catatan (mis. “delete the last medication”) atau hapus semua data di Pengaturan. Saya tidak menghapus apa pun.';

  @override
  String get chatEditLastUntracked =>
      'Catatan terakhir yang saya tulis berjenis yang tidak bisa dihapus lewat obrolan (air, tidur, pengeluaran, suasana hati, lab…); saya tidak menghapus catatan lain. Hapus di layarnya. Saya tidak mengubah apa pun.';

  @override
  String get chatEditMulti =>
      'Anda menyebut lebih dari satu jenis; yang mana? Sebutkan satu jenis saja. Saya tidak mengubah apa pun.';

  @override
  String get chatEditNeedKind =>
      'Apa yang harus saya perbaiki? Sebutkan jenisnya (mis. “make the goal 12”, “make the dose 10 mg”). Saya tidak mengubah apa pun.';

  @override
  String chatEditUnsupportedDelete(String kind) {
    return 'Saya tidak bisa menghapus $kind lewat obrolan: data ini ditulis ke beberapa tempat dan tidak bisa dibatalkan dengan aman. Hapus di layarnya. Saya tidak mengubah apa pun.';
  }

  @override
  String chatEditUnsupportedFix(String kind) {
    return 'Saya tidak bisa memperbaiki $kind lewat obrolan: data ini ditulis ke beberapa tempat dan tidak bisa dibatalkan dengan aman. Perbaiki di layarnya. Saya tidak mengubah apa pun.';
  }

  @override
  String chatEditNone(String kind) {
    return 'Saya tidak menemukan $kind yang saya tulis lewat obrolan di sesi ini. Saya tidak mengubah apa pun.';
  }

  @override
  String chatEditChooseDelete(String list) {
    return 'Ada lebih dari satu catatan; yang mana yang harus saya hapus? Balas dengan nomor atau nama (atau “cancel”):\n$list';
  }

  @override
  String chatEditChooseFix(String list) {
    return 'Ada lebih dari satu catatan; yang mana yang harus saya perbaiki? Balas dengan nomor atau nama (atau “cancel”):\n$list';
  }

  @override
  String get chatEditChoiceDropped =>
      'Saya tidak memahami pilihannya; saya tidak mengubah apa pun. Sebutkan lagi jika mau.';

  @override
  String get chatEditCancelled =>
      'Oke, dibatalkan; saya tidak mengubah apa pun.';

  @override
  String get chatEditChanged =>
      'Catatan itu sudah tidak ada atau berubah sejak itu; saya tidak menyentuhnya.';

  @override
  String get chatEditHabitHasLogs =>
      'Kebiasaan ini punya hari yang sudah ditandai; menghapusnya akan menghapus semuanya secara permanen. Hapus dari layar Kebiasaan. Saya tidak menyentuhnya.';

  @override
  String get chatEditGoalProgress =>
      'Target ini punya kemajuan; menghapusnya akan menghapus kemajuan itu. Hapus dari layar Target. Saya tidak menyentuhnya.';

  @override
  String get chatEditNeedDose =>
      'Tulis dosis baru beserta satuannya (mis. “make the dose 10 mg”). Saya tidak mengubah apa pun.';

  @override
  String get chatEditNeedNumber =>
      'Tulis nilai baru sebagai satu angka (mis. “make the goal 12”). Saya tidak mengubah apa pun.';

  @override
  String get chatEditDeleteTitle =>
      'Apakah Anda yakin menghapus catatan ini? Tidak bisa dibatalkan:';

  @override
  String get chatEditFixTitle => 'Apakah Anda yakin dengan perubahan ini?';

  @override
  String get chatConfirmDelete => 'Hapus';

  @override
  String get chatConfirmFix => 'Ubah';

  @override
  String get chatCancelEdit => 'Batal';

  @override
  String get chatDeletedOk => 'Dihapus.';

  @override
  String get chatFixedOk => 'Diubah.';

  @override
  String get chatEditNotDone =>
      'Tidak ada yang berubah: catatan sudah tidak ada atau berubah sejak itu.';

  @override
  String chatDelRow(String item) {
    return 'Akan dihapus: $item';
  }

  @override
  String get chatHealthDeleteNote =>
      'Data kesehatan: dihapus permanen dari rencana obat Anda. Ini bukan saran medis; bicarakan dengan dokter sebelum menghentikan obat.';

  @override
  String get chatDelTracesRow =>
      'Semua turunannya (total harian, catatan terkait) dihapus bersamaan. Tidak bisa dibatalkan.';

  @override
  String get chatEditBlocked =>
      'Saya tidak menghapus apa pun: catatan atau faktor milik Anda ada pada entri yang sama. Hapus lewat layarnya.';

  @override
  String get chatEraseUnfinished =>
      'Penghapusan sudah dimulai tetapi belum selesai. Sisanya dilanjutkan saat aplikasi dibuka lagi.';

  @override
  String get chatEraseNotStarted =>
      'Penghapusan tidak dapat dimulai, tidak ada yang dihapus. Anda bisa mencoba lagi.';

  @override
  String get chatEraseGone =>
      'Entri ini sudah tidak ada atau telah berubah sejak itu.';

  @override
  String chatFixRow(String item, String to) {
    return 'Akan diubah: $item → $to';
  }

  @override
  String get chatLifestyleCatWatch => 'Film / serial';

  @override
  String get chatLifestyleCatRead => 'Buku';

  @override
  String get chatLifestyleCatPlay => 'Game';

  @override
  String get chatLifestyleCatHobby => 'Hobi';

  @override
  String get chatLifestyleStatusDone => 'selesai';

  @override
  String get chatLifestyleStatusProgress => 'berjalan';

  @override
  String chatLifestyleRow(String category, String title, String status) {
    return 'Daftar gaya hidup: $category · $title · $status';
  }

  @override
  String chatLifestyleExists(String title) {
    return '“$title” sudah ada di daftar gaya hidup Anda; tidak ditambahkan lagi.';
  }

  @override
  String get chatAskLifestyleTitle =>
      'Saya tidak menangkap judulnya, jadi tidak ada yang disimpan. Contoh: saya menonton Severance · saya mulai membaca Dune · hobi: catur';

  @override
  String get chatEditKindLifestyle => 'catatan gaya hidup';

  @override
  String get chatEditFixLifestyleUnsupported =>
      'Saya tidak bisa mengubah catatan gaya hidup dari obrolan. Hapus lalu tambahkan lagi dengan data yang benar. Saya tidak mengubah apa pun.';

  @override
  String get backupFileUnusable =>
      'File cadangan ini tidak dapat digunakan. Silakan periksa file tersebut dan coba lagi.';

  @override
  String get fullExportRowTitle => 'Unduh semua data saya (dapat dibaca)';

  @override
  String get fullExportIntro =>
      'Dapatkan satu file ZIP berisi semua data Anda dalam file yang sederhana dan dapat dibaca. File ini untuk membaca data Anda dan membawanya ke tempat lain; tidak dapat dipulihkan ke dalam aplikasi.';

  @override
  String get fullExportWarning =>
      'File ini tidak terenkripsi. Isinya mencakup data kesehatan dan keuangan Anda. Berhati-hatilah di mana Anda menyimpannya dan kepada siapa Anda mengirimkannya.';

  @override
  String get fullExportButton => 'Buat dan bagikan file';

  @override
  String get fullExportWorking => 'Menyiapkan file Anda…';

  @override
  String get fullExportError =>
      'File tidak dapat dibuat. Tidak ada yang diubah. Silakan coba lagi.';

  @override
  String get fullExportReadme =>
      'LifeOS - ekspor semua data Anda yang dapat dibaca\n=================================================\nZIP ini adalah salinan data Anda yang sederhana dan TIDAK TERENKRIPSI, dibuat agar Anda dapat membacanya dan membawanya ke tempat lain. Isinya mencakup informasi kesehatan dan keuangan: simpan dengan hati-hati.\n- manifest.json mencantumkan setiap file, jumlah barisnya, serta apa yang dikecualikan dan alasannya.\n- db/<tabel>.json: satu array JSON untuk setiap tabel basis data.\n- boxes/<kotak>.json: satu array JSON berisi pasangan kunci dan nilai untuk setiap kotak penyimpanan aplikasi.\n- Rahasia, kunci, cache, dan catatan sistem TIDAK disertakan (lihat manifest).\n- File ini tidak dapat dipulihkan ke dalam aplikasi. Untuk itu, gunakan file pemindahan terenkripsi.\n';

  @override
  String get consentTitle => 'Izin';

  @override
  String get consentRequiredBadge => 'Diperlukan untuk permintaan ini';

  @override
  String get consentAiTitle => 'Mengirim ke AI';

  @override
  String get consentAiBody =>
      'Teks yang Anda tulis dikirim melalui server LifeOS ke penyedia AI untuk menjawab Anda atau mengubahnya menjadi catatan. Teks itu bisa berisi data kesehatan atau informasi sensitif lain yang Anda tulis, dan diproses di Amerika Serikat. Setelah terkirim, teks tidak dapat ditarik kembali.';

  @override
  String get consentAiGrant => 'Izinkan pengiriman ke AI';

  @override
  String get consentAiWithdraw => 'Cabut izin AI';

  @override
  String get consentAiReconsent => 'Konfirmasi ulang izin AI';

  @override
  String get consentHealthTitle => 'Data kesehatan';

  @override
  String get consentHealthBody =>
      'Anda mengizinkan data di platform kesehatan Anda diproses di aplikasi.';

  @override
  String get consentHealthGrant => 'Izinkan data kesehatan';

  @override
  String get consentHealthWithdraw => 'Cabut izin kesehatan';

  @override
  String get consentHealthReconsent => 'Konfirmasi ulang izin kesehatan';

  @override
  String get consentCrashTitle => 'Laporan kerusakan';

  @override
  String get consentCrashBody =>
      'Saat aplikasi mogok, laporan teknis tanpa isi pribadi dikirim.';

  @override
  String get consentCrashGrant => 'Izinkan laporan kerusakan';

  @override
  String get consentCrashWithdraw => 'Cabut izin laporan kerusakan';

  @override
  String get consentCrashReconsent => 'Konfirmasi ulang izin laporan kerusakan';

  @override
  String get consentExternalTitle => 'Akses AI eksternal';

  @override
  String get consentExternalBody =>
      'Anda mengizinkan alat AI eksternal mengakses ringkasan yang Anda pilih.';

  @override
  String get consentExternalGrant => 'Izinkan akses eksternal';

  @override
  String get consentExternalWithdraw => 'Cabut izin akses eksternal';

  @override
  String get consentExternalReconsent =>
      'Konfirmasi ulang izin akses eksternal';

  @override
  String get consentUsageTitle => 'Penghitungan bulan pertama';

  @override
  String get consentUsageBody =>
      'Membantu kami melihat apakah LifeOS berguna di bulan pertama. Hanya empat tanda yang dikirim ke server kami: entri pertama yang Anda simpan, dan apakah Anda membuka aplikasi lagi keesokan harinya, pada hari ke-7 sampai 13, dan pada hari ke-30 sampai 36, masing-masing dengan minggu Anda mulai dan hari tanda itu sampai ke kami. Tanda itu terkait dengan akun Anda dan disimpan paling lama 90 hari. Anda dihitung hanya jika mengizinkannya paling lambat pada hari entri pertama Anda. Tanpa isi, tanpa jumlah uang, tanpa data kesehatan. Jika Anda mematikannya, yang sudah dikirim dihapus saat aplikasi berikutnya mencapai server kami ketika Anda sedang masuk, dan akun ini tidak dihitung lagi. Aplikasi berfungsi sama, baik diaktifkan maupun tidak.';

  @override
  String get consentUsageGrant => 'Izinkan penghitungan';

  @override
  String get consentUsageWithdraw => 'Hentikan penghitungan';

  @override
  String get consentUsageReconsent => 'Konfirmasi penghitungan lagi';

  @override
  String get consentNotNow => 'Nanti saja';

  @override
  String get consentStatusNotAsked => 'Mati';

  @override
  String get consentStatusGranted => 'Aktif';

  @override
  String get consentStatusWithdrawn => 'Dicabut';

  @override
  String get consentStatusNeedsReconsent => 'Teks berubah, konfirmasi ulang';

  @override
  String get consentStatusOtherAccount => 'Mati untuk akun ini';

  @override
  String get consentScopeFinance => 'Teks keuangan';

  @override
  String get consentScopeRelationships => 'Catatan hubungan';

  @override
  String get consentAiTasksTitle => 'Fitur AI';

  @override
  String get consentTaskAsk => 'Obrolan';

  @override
  String get consentTaskJournalExtract => 'Catatan dari jurnal';

  @override
  String get consentTaskMetricsExtract => 'Catatan dari pengukuran';

  @override
  String get consentTaskOpen => 'Aktif';

  @override
  String get consentTaskClosed => 'Mati';

  @override
  String get consentExtractionNeedsBoth =>
      'Fitur ini membutuhkan izin kesehatan dan keuangan sekaligus; jika salah satu kurang, fitur tetap mati.';

  @override
  String get consentGrantFinance => 'Izinkan teks keuangan';

  @override
  String get consentGrantRelationships => 'Izinkan catatan hubungan';

  @override
  String get consentOutcomeSignedOut => 'Masuk dulu untuk memakai izin ini.';

  @override
  String get consentOutcomeStorageFailed =>
      'Keputusan tidak bisa disimpan; izin tidak diaktifkan.';

  @override
  String get consentOutcomeServerPending =>
      'Tersimpan, tetapi belum sampai ke server; akan dicoba lagi saat aplikasi dibuka ulang, saat Anda masuk lagi, atau saat layar ini dibuka.';

  @override
  String get consentOutcomeWithdrawnUnsaved =>
      'Izin dimatikan tetapi catatannya tidak bisa disimpan; periksa lagi saat aplikasi dibuka ulang.';

  @override
  String get privacyConsentCardTitle => 'Izin';

  @override
  String get privacyConsentCardBody =>
      'Lihat dan ubah apa yang boleh dilakukan LifeOS dengan AI, data kesehatan, laporan kerusakan, dan akses eksternal. Setiap izin terpisah dan tetap mati sampai Anda menyalakannya.';

  @override
  String get privacyConsentCardButton => 'Kelola izin';

  @override
  String get appFailureNetworkWhat =>
      'Anda sedang offline, jadi internet tidak terjangkau.';

  @override
  String get appFailureNetworkSafe => 'Data Anda aman di perangkat ini.';

  @override
  String get appFailureNetworkAction => 'Periksa koneksi Anda lalu coba lagi.';

  @override
  String get appFailureSessionWhat => 'Sesi Anda sudah berakhir.';

  @override
  String get appFailureSessionSafe =>
      'Tidak ada yang Anda simpan di sini yang hilang.';

  @override
  String get appFailureSessionAction => 'Masuk lagi untuk melanjutkan.';

  @override
  String get appFailureRateLimitedWhat =>
      'Terlalu banyak permintaan dalam waktu singkat.';

  @override
  String get appFailureRateLimitedSafe => 'Data Anda aman di perangkat ini.';

  @override
  String get appFailureRateLimitedAction => 'Tunggu sebentar, lalu coba lagi.';

  @override
  String get appFailureConflictWhat =>
      'Ini berubah di tempat lain pada saat yang sama.';

  @override
  String get appFailureConflictSafe =>
      'Kedua versi bentrok; versi di perangkat ini masih ada.';

  @override
  String get appFailureConflictAction =>
      'Muat ulang untuk melihat versi terbaru, lalu ulangi perubahan Anda jika perlu.';

  @override
  String get appFailureOutcomeUnknownWhat =>
      'Kami tidak bisa memastikan apakah ini berhasil.';

  @override
  String get appFailureOutcomeUnknownSafe =>
      'Entri Anda masih ada di perangkat ini.';

  @override
  String get appFailureOutcomeUnknownAction =>
      'Periksa daftar Anda sebelum mengulang; mungkin sudah tersimpan.';

  @override
  String get appFailureStorageWhat =>
      'Perangkat ini tidak bisa membaca atau menulis penyimpanan terlindungnya.';

  @override
  String get appFailureStorageSafe => 'Kami tidak menghapus apa pun.';

  @override
  String get appFailureStorageAction =>
      'Kosongkan ruang atau mulai ulang aplikasi, lalu coba lagi.';

  @override
  String get appFailureValidationWhat => 'Beberapa data tidak valid.';

  @override
  String get appFailureValidationSafe =>
      'Belum ada yang tersimpan, dan tidak ada yang hilang.';

  @override
  String get appFailureValidationAction => 'Perbaiki datanya lalu coba lagi.';

  @override
  String get appFailureUnknownWhat => 'Terjadi masalah yang tidak terduga.';

  @override
  String get appFailureUnknownSafe =>
      'Tidak ada yang dihapus; perubahan terakhir Anda mungkin belum tersimpan.';

  @override
  String get appFailureUnknownAction =>
      'Mulai ulang aplikasi. Jika berlanjut, hubungi dukungan.';

  @override
  String get consentCardTitle => 'Izin diperlukan';

  @override
  String consentCardBody(String classes) {
    return 'Permintaan ini memuat data dari bidang berikut: $classes. Izinkan dulu sebelum dikirim.';
  }

  @override
  String get consentCardOpen => 'Buka izin';

  @override
  String get consentCardClassNormal => 'umum';

  @override
  String get consentCardClassHealth => 'kesehatan';

  @override
  String get consentCardClassFinance => 'keuangan';

  @override
  String get consentCardClassRelationships => 'hubungan';

  @override
  String get settingsGroupAccount => 'Akun';

  @override
  String get settingsGroupMyData => 'Data saya';

  @override
  String get settingsGroupPrivacyConsent => 'Privasi dan persetujuan';

  @override
  String get settingsGroupAppearanceLanguage => 'Tampilan dan bahasa';

  @override
  String get settingsGroupSubscription => 'Langganan';

  @override
  String get nehirTabToday => 'Hari Ini';

  @override
  String get nehirTabDiscover => 'Jelajahi';

  @override
  String get nehirTabInsights => 'Wawasan';

  @override
  String get nehirTabMe => 'Saya';

  @override
  String get nehirZoomLabel => 'Tampilan';

  @override
  String get nehirZoomDay => 'Hari';

  @override
  String get nehirZoomWeek => 'Minggu';

  @override
  String get nehirZoomMonth => 'Bulan';

  @override
  String get nehirTodayButton => 'Hari ini';

  @override
  String get nehirGoToDate => 'Buka tanggal';

  @override
  String get nehirPastInfo =>
      'Hari yang lalu: hanya lihat. Selesaikan/Lewati hanya tersedia untuk hari ini.';

  @override
  String get nehirFutureInfo =>
      'Hari mendatang: hanya lihat. Selesaikan/Lewati hanya tersedia untuk hari ini.';

  @override
  String get nehirStatusPlanned => 'Direncanakan';

  @override
  String get nehirStatusDetected => 'Terdeteksi · menunggu konfirmasi';

  @override
  String get nehirStatusConfirmed => 'Dikonfirmasi';

  @override
  String get nehirStatusDone => 'Selesai';

  @override
  String get nehirStatusDevice => 'Dari perangkat';

  @override
  String get nehirStatusSkipped => 'Dilewati';

  @override
  String get nehirStatusPrefix => 'Status';

  @override
  String get nehirComplete => 'Selesaikan';

  @override
  String get nehirSkip => 'Lewati';

  @override
  String get nehirGroupUntimed => 'Kapan saja';

  @override
  String get nehirEmptyDay => 'Belum ada catatan untuk hari tersebut';

  @override
  String get nehirEmptyDayHint =>
      'Akan muncul di sini saat Anda menambahkan rutinitas atau mengonfirmasi catatan.';

  @override
  String get nehirEmptyWeek => 'Belum ada catatan minggu ini';

  @override
  String get nehirLoadError => 'Catatan tidak dapat dibaca';

  @override
  String get nehirSourceManual => 'Anda masukkan sendiri';

  @override
  String get nehirSourceImport => 'Diimpor';

  @override
  String get nehirSourceHealth => 'Data kesehatan';

  @override
  String get nehirSourceCalendar => 'Kalender';

  @override
  String get nehirSourcePhoto => 'Foto';

  @override
  String get nehirSourceAi => 'Diurai dari teks';

  @override
  String get nehirSourcePrefix => 'Sumber';

  @override
  String get nehirRoutineSource => 'Rutinitas';

  @override
  String get nehirAreasTitle => 'Bidang';

  @override
  String get nehirAreaFinance => 'Keuangan';

  @override
  String get nehirAreaHealth => 'Kesehatan';

  @override
  String get nehirAreaEducation => 'Pendidikan dan pekerjaan';

  @override
  String get nehirAreaLife => 'Kehidupan';

  @override
  String get nehirAreaAssets => 'Aset';

  @override
  String get nehirKindExpense => 'Pengeluaran';

  @override
  String get nehirKindIncome => 'Pemasukan';

  @override
  String get nehirKindWater => 'Air';

  @override
  String get nehirKindSleep => 'Tidur';

  @override
  String get nehirKindCaffeine => 'Kafein';

  @override
  String get nehirKindWorkout => 'Olahraga';

  @override
  String get nehirKindSteps => 'Langkah';

  @override
  String get nehirKindMood => 'Suasana hati';

  @override
  String get nehirKindBill => 'Tagihan';

  @override
  String get nehirKindAppointment => 'Janji temu';

  @override
  String get nehirKindWarranty => 'Garansi';

  @override
  String get nehirKindReceipt => 'Bukti pembayaran';

  @override
  String get nehirKindUnknown => 'Tidak dikenali';

  @override
  String get nehirInputHint => 'Ceritakan atau tanyakan…';

  @override
  String get nehirSend => 'Kirim';

  @override
  String get nehirNotUnderstood =>
      'Saya tidak mengerti. Tulis catatan (mis. \"450 TL at the market today\") atau pertanyaan (mis. \"my bills in the next 14 days?\").';

  @override
  String get nehirOutOfScope =>
      'Saya tidak bisa menjawab itu dari catatan lokal Anda. Anda hanya bisa menanyakan tagihan, janji temu, dan garansi yang sudah dikonfirmasi.';

  @override
  String get nehirClose => 'Tutup';

  @override
  String get nehirAnswerSources => 'Catatan sumber';

  @override
  String get nehirAskedLabel => 'Pertanyaan Anda';

  @override
  String get nehirNoWriteNote => 'Pertanyaan tidak disimpan.';

  @override
  String nehirPendingTitle(int n) {
    return '$n menunggu konfirmasi';
  }

  @override
  String get nehirPendingNote =>
      'Draf bukan catatan: sebelum Anda konfirmasi, draf tidak masuk ke ringkasan mana pun. Draf tetap ada saat aplikasi ditutup.';

  @override
  String get nehirUnderstood => 'Yang saya pahami';

  @override
  String get nehirFieldKind => 'Jenis';

  @override
  String get nehirFieldAmount => 'Jumlah';

  @override
  String get nehirFieldDate => 'Tanggal';

  @override
  String get nehirDateMissing => 'Tanggal? (belum dipilih)';

  @override
  String get nehirDateAskHint =>
      'Jenis ini butuh tanggal; pilih lewat Perbaiki.';

  @override
  String get nehirDateIsSelectedDay => 'hari yang dipilih';

  @override
  String get nehirTimeNote =>
      'Jam tidak disimpan terpisah; tetap ada di teks asli.';

  @override
  String get nehirConfirm => 'Konfirmasi';

  @override
  String get nehirFix => 'Perbaiki';

  @override
  String get nehirDiscard => 'Buang';

  @override
  String get nehirCheckedLabel => 'Sudah saya periksa, sudah benar';

  @override
  String get nehirLowConfidence =>
      'Keyakinan rendah: periksa jumlah dan tanggal.';

  @override
  String get nehirDetectedNotDone =>
      'Baru terdeteksi; bukan catatan sampai Anda konfirmasi.';

  @override
  String get nehirTwinTitle => 'Catatan serupa sudah ada.';

  @override
  String get nehirTwinAdd => 'Tetap tambahkan';

  @override
  String get nehirSavedDuplicate =>
      'Catatan ini sudah ada; tidak ditulis ulang.';

  @override
  String get nehirRejectedWrite =>
      'Tidak dapat menyimpan (nilai tidak valid). Tidak ada yang disimpan.';

  @override
  String get nehirCurrencyMismatch =>
      'Mata uang tidak cocok dengan profil Anda; tidak ada yang disimpan.';

  @override
  String nehirCurrencyUnclear(String button) {
    return 'Mata uang tidak dikenali (didukung: TRY, USD, EUR); tidak akan disimpan. Ubah teks lewat $button.';
  }

  @override
  String nehirCurrencyMismatchDetail(
    String textCode,
    String button,
    String profileCode,
  ) {
    return 'Teks Anda menyebut $textCode, profil Anda $profileCode; tidak disimpan kecuali satuannya diubah. Ubah jumlah atau teks lewat $button.';
  }

  @override
  String get nehirWriteError => 'Terjadi kesalahan; catatan dibatalkan.';

  @override
  String get nehirSavedOk => 'Tersimpan.';

  @override
  String get nehirFutureMeasureNote =>
      'Tidak ada catatan di hari mendatang, hanya rencana: pengeluaran atau pengukuran nyata tidak disimpan di hari mendatang. Pilih hari ini atau hari yang lalu.';

  @override
  String nehirWillBeSavedOn(String target) {
    return 'Akan disimpan pada $target.';
  }

  @override
  String get nehirFixTitle => 'Perbaiki catatan';

  @override
  String get nehirAmountField => 'Jumlah / nilai';

  @override
  String get nehirPickDate => 'Pilih tanggal';

  @override
  String get nehirSave => 'Simpan';

  @override
  String get nehirInvalidAmount => 'Masukkan angka yang valid.';

  @override
  String get nehirDetailTitle => 'Detail catatan';

  @override
  String get nehirDetailRaw => 'Teks asli';

  @override
  String get nehirDetailConfirmedAt => 'Dikonfirmasi pada';

  @override
  String get nehirDetailConfidence => 'Keyakinan';

  @override
  String get nehirDetailEdits => 'Riwayat perbaikan';

  @override
  String get nehirDetailNoEdits => 'Tidak ada perbaikan';

  @override
  String nehirCellRecords(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count catatan',
      one: '1 catatan',
      zero: 'tidak ada catatan',
    );
    return '$_temp0';
  }

  @override
  String appFailureRateLimitedActionAfter(int seconds) {
    String _temp0 = intl.Intl.pluralLogic(
      seconds,
      locale: localeName,
      other: 'Coba lagi sekitar $seconds detik lagi.',
      one: 'Coba lagi sekitar $seconds detik lagi.',
    );
    return '$_temp0';
  }

  @override
  String appFailureRateLimitedActionAfterMinutes(int minutes) {
    String _temp0 = intl.Intl.pluralLogic(
      minutes,
      locale: localeName,
      other: 'Coba lagi sekitar $minutes menit lagi.',
      one: 'Coba lagi sekitar $minutes menit lagi.',
    );
    return '$_temp0';
  }

  @override
  String onb2WaterCupSemantics(String water, String amount) {
    return '$water, $amount ml';
  }

  @override
  String get smartQuestionTitle => 'Satu pertanyaan';

  @override
  String smartQuestionShift(String metric) {
    return '\"$metric\" hari ini tampak berbeda dari biasanya. Catatan bisa ditambahkan di obrolan.';
  }

  @override
  String smartQuestionGap(String metric) {
    return 'Hari ini belum ada catatan \"$metric\", padahal biasanya dicatat hampir setiap hari. Bisa ditambahkan di obrolan.';
  }

  @override
  String get smartQuestionAnswer => 'Buka obrolan';

  @override
  String get smartQuestionDismiss => 'Nanti saja';

  @override
  String smartQuestionDraft(String metric) {
    return '$metric hari ini';
  }

  @override
  String get guestMemoryTitle => 'Pindahkan memori area tamu ke akun Anda?';

  @override
  String get guestMemoryWhat =>
      'Saat Anda memakai ponsel ini tanpa masuk, LifeOS membuat memori di area tamu: catatan dari entri Anda, hubungan di antaranya, serta fakta dan wawasan tentang Anda.';

  @override
  String guestMemoryCount(int count) {
    return 'Entri yang dapat dipindahkan: $count';
  }

  @override
  String guestMemoryStaying(int count) {
    return 'Entri yang tetap di area tamu karena akun Anda sudah punya entri sendiri untuk hal yang sama atau memorinya penuh: $count.';
  }

  @override
  String get guestMemoryToThisAccount => 'Tujuan: akun ini';

  @override
  String guestMemoryToAccount(String account) {
    return 'Tujuan: $account';
  }

  @override
  String get guestMemoryYesMeans =>
      'Jika dipindahkan, semuanya hanya menjadi milik akun ini dan keluar dari area tamu. Tindakan ini tidak dapat dibatalkan.';

  @override
  String guestMemoryNoMeans(String screen) {
    return 'Jika tetap dipisahkan, tidak ada yang berubah. Anda dapat memindahkannya nanti di Pengaturan, pada “$screen”.';
  }

  @override
  String get guestMemoryMoneyStays =>
      'Catatan uang tetap berada di area tamu, apa pun pilihan Anda. Fakta tentang uang di dalam memori ikut dipindahkan.';

  @override
  String get guestMemoryRecordsHere =>
      'Jika area tamu memiliki profil, jurnal, atau entri kesehatan, semuanya sudah menjadi milik akun ini.';

  @override
  String get guestMemoryRecordsStay =>
      'Profil, jurnal, dan entri kesehatan area tamu tetap berada di area tamu.';

  @override
  String get guestMemoryKeep => 'Biarkan terpisah';

  @override
  String get guestMemoryMove => 'Pindahkan ke akun saya';

  @override
  String get guestMemoryMoved => 'Memori area tamu kini ada di akun Anda.';

  @override
  String get guestMemoryUnfinished =>
      'Pemindahan belum selesai. LifeOS akan menyelesaikannya sendiri.';

  @override
  String get guestMemoryNotMoved =>
      'Tidak ada yang dipindahkan. Anda dapat mencoba lagi di Pengaturan.';

  @override
  String get guestMemoryCardTitle => 'Memori di area tamu';

  @override
  String pw2TermsPricePeriod(String price) {
    return '$price per bulan';
  }

  @override
  String get pw2TermsRenewal =>
      'Diperpanjang otomatis setiap bulan sampai Anda membatalkannya.';

  @override
  String get pw2TermsTrialEnd =>
      'Jika toko aplikasi menawarkan uji coba gratis, saat berakhir uji coba menjadi langganan bulanan berbayar kecuali Anda membatalkan tepat waktu: paling lambat 24 jam sebelum berakhir di App Store, sebelum berakhir di Google Play.';

  @override
  String get pw2TermsCancel =>
      'Anda dapat membatalkan kapan saja di bagian Langganan di App Store atau Google Play. Menghapus aplikasi tidak membatalkan langganan.';

  @override
  String get pw2TermsImmediateStart =>
      'Dengan membeli, Anda meminta Premium segera dimulai. Dalam hal yang diatur undang-undang, setelah itu hak penarikan diri mungkin tidak dapat digunakan lagi. Hak wajib Anda tetap berlaku.';

  @override
  String aiDailyLimitNote(int count) {
    return 'Hingga $count permintaan AI per hari.';
  }

  @override
  String get rk1Title => 'Kode pemulihan Anda';

  @override
  String get rk1Why =>
      'Dengan kode ini Anda dapat membuka data yang disinkronkan di ponsel baru, meskipun ponsel lama sudah tidak ada.';

  @override
  String get rk1Keep =>
      'Tulis kode di kertas dan simpan di tempat yang terpisah dari ponsel Anda. Pengelola kata sandi yang juga bisa dibuka tanpa ponsel ini juga boleh.';

  @override
  String get rk1Avoid =>
      'Jangan ambil tangkapan layar, jangan simpan kode dalam catatan di ponsel ini, dan jangan kirim kepada siapa pun. Tidak seorang pun dari tim kami akan pernah memintanya.';

  @override
  String get rk1Lost =>
      'Jika kode hilang tetapi data Anda masih terbuka di salah satu ponsel Anda, buat kode baru di sana. Jika ponsel seperti itu juga tidak ada, tidak seorang pun dapat membuka data Anda yang disinkronkan, termasuk kami.';

  @override
  String get rk1Seen =>
      'Seseorang mungkin telah melihat kode lama Anda. Kode baru ini menggantikannya: apa yang Anda sinkronkan mulai sekarang tertutup bagi kode lama. Setidaknya selama seminggu, kode lama bersama login akun Anda masih membuka apa yang disinkronkan sebelum hari ini, jadi jaga keamanan login Anda. Ponsel Anda yang lain dikeluarkan dari akun dan berhenti menyinkronkan sampai Anda menyetujuinya lagi. Data yang sudah disalin seseorang tidak dapat ditarik kembali.';

  @override
  String get rk1Confirm =>
      'Masukkan kode sekali lagi agar kami dapat memeriksa apakah Anda mencatatnya dengan benar.';

  @override
  String get rk1Invalid =>
      'Itu tidak terlihat seperti kode pemulihan. Periksa lalu coba lagi.';

  @override
  String get rk1Newer =>
      'Kode ini dibuat oleh versi LifeOS yang lebih baru. Perbarui aplikasi di ponsel ini lalu coba lagi.';

  @override
  String get syncNeedsPairing =>
      'Akun Anda sudah memiliki data terenkripsi. Untuk membukanya di ponsel ini, setujui ponsel ini dari ponsel yang sudah menyinkronkan, atau masukkan kode pemulihan Anda. Tidak ada yang diubah atau dikirim.';

  @override
  String get syncRootConflict =>
      'Ponsel ini menyimpan kunci yang berbeda dari akun Anda. Sinkronisasi dihentikan agar tidak ada yang tertimpa. Data Anda di ponsel ini tetap ada.';

  @override
  String get pairingCompareTitle => 'Tambahkan ponsel baru?';

  @override
  String pairingCompareBody(Object code, Object device) {
    return '“$device” meminta untuk membuka data Anda yang tersinkron. Jawab ya hanya jika ponsel itu menampilkan kode yang sama: $code';
  }

  @override
  String get pairingRefusedUsed =>
      'Permintaan ini sudah digunakan. Mulai lagi di ponsel baru.';

  @override
  String get pairingRefusedExpired =>
      'Permintaan ini sudah kedaluwarsa. Mulai lagi di ponsel baru.';

  @override
  String get pairingRefusedChanged =>
      'Ada yang berubah pada permintaan ini, jadi tidak ada yang dibagikan. Mulai lagi di ponsel baru.';

  @override
  String get pairingRefusedForeign => 'Permintaan ini milik akun lain.';

  @override
  String get pairingRefusedRepeated =>
      'Ponsel ini sudah memiliki akses ke data Anda yang tersinkron.';

  @override
  String get pairingRefusedNotConfirmed =>
      'Tidak ada yang dibagikan karena kodenya tidak dikonfirmasi.';

  @override
  String get aiSourceFieldAmount => 'Jumlah';

  @override
  String get aiSourceFieldCurrency => 'Mata uang';

  @override
  String get aiSourceFieldUnit => 'Satuan';

  @override
  String get aiSourceFieldType => 'Jenis';

  @override
  String get aiSourceFieldPerson => 'Orang';

  @override
  String get aiSourceFieldDay => 'Hari';

  @override
  String get aiSourceFieldTime => 'Waktu';

  @override
  String aiSourceNotInText(String field) {
    return '$field: tidak ada di tulisan Anda';
  }

  @override
  String aiSourceConfirm(String field, String value) {
    return 'Konfirmasi $field: $value';
  }

  @override
  String get aiSourceRefused =>
      'Tidak disimpan: bagian ini memberi perintah kepada asisten';

  @override
  String get routePlanNotSaved =>
      'Ini terdengar seperti rencana, jadi tidak ada yang disimpan. Tulis lagi setelah terjadi.';

  @override
  String get routeNegationNotSaved =>
      'Anda bilang itu tidak terjadi, jadi tidak ada yang disimpan.';

  @override
  String get routeChangeAsk =>
      'Untuk mengubah catatan sebelumnya, buka catatan itu lalu perbaiki atau hapus di sana. Tidak ada yang baru disimpan.';

  @override
  String get routeQuestionOffline =>
      'Saya tidak bisa menjawab pertanyaan saat AI mati. Tidak ada yang disimpan dari pertanyaan itu.';

  @override
  String get storyWorkoutCardio => 'Kardio';

  @override
  String get storyWorkoutStretch => 'Peregangan';

  @override
  String get storyWorkoutStrength => 'Kekuatan';

  @override
  String get storyWorkoutOther => 'Latihan lain';

  @override
  String get storyMealBreakfast => 'Sarapan';

  @override
  String get storyMealLunch => 'Makan siang';

  @override
  String get storyMealDinner => 'Makan malam';

  @override
  String get storyMealSnack => 'Camilan';

  @override
  String get storyBodyWeight => 'Berat badan';

  @override
  String get storyBodyFat => 'Lemak tubuh';

  @override
  String get storyBodyWaist => 'Pinggang';

  @override
  String get storyBodyHips => 'Pinggul';

  @override
  String get storyBodyChest => 'Dada';

  @override
  String get storyBodyNeck => 'Leher';

  @override
  String get storyVitalsPulse => 'Denyut nadi';

  @override
  String get storyVitalsRestingPulse => 'Denyut nadi istirahat';

  @override
  String get storyVitalsPressure => 'Tekanan darah';

  @override
  String get srcStateNotConnected => 'Tidak terhubung';

  @override
  String get srcStateReading => 'Membaca…';

  @override
  String get srcStateOk => 'Sudah dibaca';

  @override
  String get srcStatePartial =>
      'Dibaca sebagian: beberapa jenis tidak diizinkan';

  @override
  String get srcStateRefused => 'Akses ditolak';

  @override
  String get srcStateRevoked => 'Akses dicabut';

  @override
  String get srcStateCancelled => 'Dibatalkan';

  @override
  String get srcStateError => 'Tidak dapat dibaca';

  @override
  String get srcStatePaused => 'Dijeda';

  @override
  String get srcNeverRead => 'Belum dibaca';

  @override
  String srcLastRead(String time) {
    return 'Terakhir dibaca: $time';
  }

  @override
  String srcCounts(int newCount, int known, int conflicts, int rejects) {
    return 'Baru $newCount · Sudah disimpan $known · Perlu dicek $conflicts · Tidak terbaca $rejects';
  }

  @override
  String srcUndone(int count) {
    return 'Anda urungkan: $count';
  }

  @override
  String get srcReadNow => 'Baca sekarang';

  @override
  String get srcPause => 'Jeda';

  @override
  String get srcForget => 'Lupakan';

  @override
  String get storyTrackerExists =>
      'Anda sudah punya pengukuran dengan nama ini. Tidak ada yang baru ditambahkan.';

  @override
  String get storyTrackerUnitDiffers =>
      'Pengukuran Anda dengan nama ini memakai satuan lain. Periksa satuannya.';

  @override
  String get storyTrackerUnchecked =>
      'Pengukuran Anda tidak dapat dibaca saat ini, jadi yang ini belum bisa ditambahkan.';

  @override
  String get storyTrackerLimit =>
      'Anda sudah mencapai jumlah pengukuran aktif. Arsipkan satu untuk menambah yang lain.';

  @override
  String storyBubbleExample(String text) {
    return 'Contoh, tidak ada yang disimpan: $text';
  }

  @override
  String get storyBubbleClose => 'Tutup saran';

  @override
  String get storyOriginTitle => 'Dari kata-kata Anda';

  @override
  String get storyOriginSaid => 'Dengan kata-kata Anda';

  @override
  String get storyOriginFromSource => 'Dari sumber yang terhubung';

  @override
  String get storyOriginInferred => 'Beberapa nilai diisi oleh aplikasi';

  @override
  String get storyOriginComputed => 'Dibuat aplikasi dari catatan lain';

  @override
  String get storyOriginUnconfirmed => 'Disimpan tanpa bertanya';

  @override
  String get storyRoutineStateDone => 'Selesai';

  @override
  String get storyRoutineStateSkipped => 'Dilewati';

  @override
  String get storyRoutineFreqDaily => 'Setiap hari';

  @override
  String get storyRoutineFreqWeekdays => 'Hari kerja';

  @override
  String get storyRoutineFreqDays => 'Hari tertentu';

  @override
  String get storyRoutineMinutesRange =>
      'Menit harus berupa bilangan bulat dari 1 sampai 1440.';

  @override
  String get storyRoutineTimeNotATime => 'Itu bukan waktu dalam sehari.';

  @override
  String get storyRoutineDaysAsked => 'Hari apa saja?';

  @override
  String get storyRoutineWhich =>
      'Rutinitas yang mana? Tidak ada rutinitas Anda yang cocok dengan kata-kata ini.';

  @override
  String get stripSave => 'Simpan';

  @override
  String get stripDrop => 'Buang';

  @override
  String get stripFix => 'Perbaiki';

  @override
  String get stripUndo => 'Urungkan';

  @override
  String get stripSaveAgain => 'Simpan lagi';

  @override
  String get stripSaved => 'Tersimpan';

  @override
  String get stripSavedWithoutAsking => 'Disimpan tanpa bertanya';

  @override
  String get stripDropped => 'Dibuang, tidak ada yang disimpan';

  @override
  String get stripUndone => 'Diurungkan';

  @override
  String get stripRefused =>
      'Tidak disimpan: nilai ini berasal dari instruksi, bukan dari ucapan Anda.';

  @override
  String get stripFailed =>
      'Belum tersimpan. Coba lagi; tidak bisa tersimpan dua kali.';

  @override
  String get stripAsked => 'tidak disebut';

  @override
  String stripCheckField(String field) {
    return 'Periksa $field';
  }

  @override
  String stripOtherReading(int n, int m) {
    return 'Pembacaan lain ($n dari $m)';
  }

  @override
  String stripAlreadySaved(String summary) {
    return 'Sudah tersimpan: $summary';
  }

  @override
  String get stripKeepExisting => 'Simpan yang lama';

  @override
  String get stripKeepBoth => 'Simpan keduanya';

  @override
  String get stripReplace => 'Ganti';

  @override
  String get stripCurrencyUnclear =>
      'Mata uangnya tidak jelas, jadi tidak disimpan.';

  @override
  String stripFromSource(String source) {
    return 'Dari $source';
  }

  @override
  String get stripNoteDuplicate =>
      'Sudah pernah disimpan; tidak ada yang baru disimpan.';

  @override
  String get stripNoteForeignOwner =>
      'Akun lain sedang terbuka; tidak ada yang diubah.';

  @override
  String get stripNoteNoGate =>
      'Menyimpan di sini belum siap di ponsel ini; tidak ada yang disimpan.';

  @override
  String get stripNoteInterfered =>
      'Catatan ini berubah setelah disimpan; tidak ada yang diurungkan.';

  @override
  String get stripNoteExpired => 'Sudah terlambat untuk mengurungkan di sini.';

  @override
  String get stripNoteRejected =>
      'Ada nilai yang tidak valid; tidak ada yang disimpan.';

  @override
  String get stripNoteNotUnderstood =>
      'Tidak dipahami; tidak ada yang disimpan darinya.';

  @override
  String get stripKindExpense => 'Pengeluaran';

  @override
  String get stripKindMeasure => 'Pengukuran';

  @override
  String get stripKindPerson => 'Orang';

  @override
  String get stripFieldPersonName => 'Nama';

  @override
  String get stripFieldPersonCard => 'Orang yang mana?';

  @override
  String get stripPersonNew => 'Orang baru';

  @override
  String get stripFieldAmount => 'Jumlah';

  @override
  String get stripFieldDay => 'Hari';

  @override
  String get stripFieldTime => 'Waktu';

  @override
  String get stripFieldValue => 'Nilai';

  @override
  String get stripFieldNote => 'Catatan';

  @override
  String get stripCurrency => 'Mata uang';

  @override
  String get stripInvalid => 'Itu bukan nilai yang valid.';

  @override
  String get stripFixCancel => 'Batal';

  @override
  String get stripFixDone => 'Selesai';

  @override
  String chatUndone(int n) {
    String _temp0 = intl.Intl.pluralLogic(
      n,
      locale: localeName,
      other: 'Diurungkan: $n catatan dihapus.',
      one: 'Diurungkan: 1 catatan dihapus.',
    );
    return '$_temp0';
  }

  @override
  String get chatSendNoteAgain => 'Kirim lagi';

  @override
  String chatPendingMaybeSaved(String text) {
    return 'Catatan ini mungkin sudah tersimpan (aplikasi tertutup saat menyimpannya): \"$text\". Periksa dulu, lalu kirim lagi atau hapus.';
  }

  @override
  String get stripKeepSeparately => 'Simpan terpisah';

  @override
  String storyFinanceRuleTitle(String pattern, String category) {
    return 'Aturan: $pattern → $category';
  }

  @override
  String storyFinanceRulePreview(int matching, int already) {
    return 'Transaksi tersimpan dengan kata ini: $matching. Sudah di kategori ini: $already.';
  }

  @override
  String storyFinanceRuleReview(int count) {
    return 'Di kategori lain, dibiarkan apa adanya untuk Anda tinjau: $count';
  }

  @override
  String get storyFinanceRuleNewOnly =>
      'Hanya transaksi baru yang mendapat kategori ini; yang tersimpan tidak berubah.';

  @override
  String get storyFinanceRuleNoPreview =>
      'Belum disimpan: lihat dulu pratinjau aturan ini.';

  @override
  String get storyFinanceRuleConflict =>
      'Kata ini sudah masuk ke kategori lain. Sisakan satu aturan dulu.';

  @override
  String get storyFinanceRuleTooGeneral =>
      'Sebut toko atau kata dari catatan; aturan untuk semua transaksi tidak dibuat.';

  @override
  String storyBudgetTitle(String category, String amount) {
    return 'Anggaran: $category · $amount per bulan';
  }

  @override
  String get storyBudgetLimitOnly =>
      'Hanya batasnya yang disimpan; pengeluaran Anda dihitung dari transaksi Anda.';

  @override
  String get storyBudgetMonthOnly =>
      'Anggaran disimpan per bulan. Tulis jumlah bulanan; tidak ada yang dikonversi untuk Anda.';

  @override
  String storyBudgetExists(String category) {
    return '$category sudah punya anggaran. Ganti atau simpan yang lama; anggaran kedua tidak dibuat.';
  }

  @override
  String storyFinanceGoalTitle(String name, String amount) {
    return 'Target tabungan: $name · $amount';
  }

  @override
  String get storyFinanceGoalApart =>
      'Disimpan di target uang Anda, bukan di target hidup Anda.';

  @override
  String storyFinanceGoalCurrencyKept(String currency) {
    return 'Target ini disimpan dalam $currency. Perubahan dalam mata uang lain tidak dibuat dan tidak ada yang dikonversi.';
  }

  @override
  String storyFinanceGoalExists(String name) {
    return '$name sudah punya target tabungan. Ganti atau simpan yang lama; target kedua tidak dibuat.';
  }

  @override
  String get storyCategoryExists =>
      'Anda sudah punya kategori dengan nama ini. Tidak ada yang baru ditambahkan.';

  @override
  String get storyCategoryUnchecked =>
      'Kategori Anda tidak dapat dibaca saat ini, jadi yang ini belum bisa ditambahkan.';

  @override
  String get storyCategoryLimit =>
      'Anda sudah mencapai jumlah kategori aktif. Arsipkan satu untuk menambah yang lain.';

  @override
  String get storyPlanCategoryNotFound =>
      'Anda tidak punya kategori dengan nama ini. Rencana hanya ditambahkan ke kategori yang sudah ada.';

  @override
  String get storyPlanUnchecked =>
      'Kategori dan rencana Anda tidak dapat dibaca saat ini, jadi rencana ini belum bisa ditambahkan.';

  @override
  String get storyPlanExists =>
      'Anda sudah punya rencana ini. Tidak ada yang baru ditambahkan.';

  @override
  String get settingsDeleteNotDoneTitle =>
      'Penghapusan akun belum dikonfirmasi';

  @override
  String get settingsDeleteNotDoneBody =>
      'Penghapusan di server kami gagal atau tidak dapat dikonfirmasi. Catatan Anda di ponsel ini tidak dihapus; hanya kunci yang Anda masukkan sendiri untuk layanan data luar yang dihapus, jadi tambahkan lagi jika Anda memakainya. Akun Anda dan datanya di server kami kemungkinan besar juga masih ada, kecuali server sudah menghapus semuanya atau sebagian sebelum koneksi terputus atau jawabannya tiba. Coba lagi nanti. Jika tetap gagal, tulis ke dukungan.';

  @override
  String get settingsDeleteUnconfirmedSnack =>
      'Penghapusan tidak dapat dipastikan. Datamu di ponsel ini tetap ada: tidak ada yang dihapus sampai server kami mengonfirmasi penghapusan, dan aplikasi menanyakannya lagi saat dibuka berikutnya, selama kamu masih masuk ke akun ini. Coba lagi. Kunci yang kamu masukkan sendiri untuk layanan data luar mungkin sudah dihapus.';

  @override
  String get ageGateEraseGuestData => 'Hapus data saya di ponsel ini';

  @override
  String get guestEraseDialogTitle => 'Hapus data di ponsel ini';

  @override
  String get guestEraseDialogIntro =>
      'Anda belum masuk. Jika Anda memiliki akun, akun itu tetap ada. Untuk menghapusnya, masuk dulu. Catatan Anda hanya ada di ponsel ini. Jika Anda menghapus catatan itu:';

  @override
  String get guestEraseDialogBulletRecords =>
      '• Catatan Anda di aplikasi pada ponsel ini dihapus, begitu juga kunci yang Anda masukkan sendiri untuk layanan data luar.';

  @override
  String get guestEraseDialogBulletBackups =>
      '• Cadangan milik aplikasi di ponsel ini juga bisa terhapus.';

  @override
  String get guestEraseButton => 'Hapus';

  @override
  String get guestErasedSnack => 'Catatan Anda di ponsel ini sudah dihapus.';

  @override
  String get guestEraseFailedSnack =>
      'Penghapusan tidak selesai. Sebagian data mungkin sudah hilang. Coba lagi.';

  @override
  String get settingsDeleteOtherAccountNow =>
      'Sekarang akun lain yang masuk, jadi penghapusan tidak dilanjutkan.';

  @override
  String get settingsDeleteStoppedBody =>
      'Akun Anda sudah dihapus dari server kami. Penghapusan catatan Anda di ponsel ini belum selesai; mungkin salah satunya tidak dapat dibaca. Coba lagi dulu. Jika terhenti lagi, Anda dapat menghapus semua yang disimpan aplikasi di ponsel ini.';

  @override
  String get settingsEraseEverythingButton => 'Hapus semuanya di ponsel ini';

  @override
  String get settingsEraseEverythingIntro =>
      'Semua yang disimpan aplikasi di ponsel ini dihapus dan aplikasi mulai lagi dari penyiapan. Hal lain di ponsel tidak disentuh.';

  @override
  String get settingsEraseEverythingOthers =>
      '• Ini termasuk area tamu dan catatan akun lain yang dipakai di ponsel ini, jika ada. Catatan yang hanya ada di ponsel ini tidak dapat dikembalikan.';

  @override
  String storySubscriptionTitle(String name, String amount, String period) {
    return 'Langganan: $name · $amount / $period';
  }

  @override
  String get storySubscriptionRenewal =>
      'Perpanjangan yang diperkirakan, bukan pembayaran: tidak dihitung sebagai pengeluaran.';

  @override
  String storySubscriptionExists(String name) {
    return '$name sudah tersimpan. Ganti jumlah dan harinya atau simpan yang lama; yang kedua tidak dibuat.';
  }

  @override
  String get storySubscriptionNoDay =>
      'Hari penagihan tidak disebut; tetap kosong sampai Anda mengisinya.';

  @override
  String storyPortfolioTitle(String name, String quantity) {
    return 'Investasi: $name · $quantity';
  }

  @override
  String get storyPortfolioToldValue =>
      'Ini jumlah yang Anda sebutkan. LifeOS tidak mencari harga pasar apa pun.';

  @override
  String storyPortfolioOtherCurrency(String currency) {
    return 'Portofolio Anda disimpan dalam $currency. Berikan jumlahnya dalam $currency; tidak ada yang dikonversi.';
  }

  @override
  String storyPortfolioExists(String name) {
    return '$name sudah ada di portofolio Anda. Ganti dengan yang Anda sebutkan atau simpan yang lama; yang kedua tidak dibuat.';
  }

  @override
  String storyAssetThingTitle(String name) {
    return 'Barang baru: $name';
  }

  @override
  String storyAssetWarrantyTitle(String name, String date) {
    return 'Garansi $name sampai $date';
  }

  @override
  String storyAssetReminderTitle(String name, String due) {
    return 'Pengingat untuk $name: $due';
  }

  @override
  String get storyAssetChooseThing =>
      'Barang Anda yang mana? Tidak ada yang disimpan sampai Anda memilih satu.';

  @override
  String get storyAssetNoThing =>
      'Tidak ada barang Anda yang cocok. Tambahkan barangnya dulu; tidak ada yang disimpan.';

  @override
  String storyAssetOneReminder(String name) {
    return '$name sudah punya pengingat ini. Ganti tanggalnya atau simpan yang lama; yang kedua tidak dibuat.';
  }

  @override
  String get storyStudyTypeCourse => 'Mata pelajaran';

  @override
  String get storyStudyTypeBook => 'Buku';

  @override
  String get storyStudyNameTooLong =>
      'Nama ini terlalu panjang. Gunakan paling banyak 80 karakter.';

  @override
  String get srcErrSignRule =>
      'Pilih cara laporan ini menunjukkan uang keluar: dengan minus atau dengan plus.';

  @override
  String get srcErrCurrency => 'Pilih mata uang laporan ini.';

  @override
  String get srcErrEncrypted =>
      'File ini dilindungi kata sandi. Tidak ada yang dibaca.';

  @override
  String get srcErrNotStatement =>
      'File ini tidak dapat dibaca sebagai laporan rekening. Tidak ada yang berubah.';

  @override
  String get srcErrNoTextPdf =>
      'PDF ini tidak berisi teks, tampaknya hasil pindaian. Tidak ada yang dibaca.';

  @override
  String get srcErrTooLarge => 'File ini terlalu besar. Tidak ada yang dibaca.';

  @override
  String get srcErrAccount => 'Pilih rekening untuk laporan ini.';

  @override
  String get srcErrDateOrder =>
      'Pilih cara tanggal di laporan ini ditulis: hari dulu atau bulan dulu.';

  @override
  String get storyTaskStateOpen => 'Akan dikerjakan';

  @override
  String get storyTaskStateDone => 'Selesai';

  @override
  String get storyTaskDayPast =>
      'Hari yang dipilih lebih awal dari hari Anda menulisnya. Pilih hari penulisannya atau hari sesudahnya.';

  @override
  String get storyTaskDayWeek =>
      'Hari yang dipilih tidak ada di minggu yang Anda sebut. Pilih hari dalam minggu itu.';

  @override
  String get storyTaskCloseOnly =>
      'Ini hanya disimpan jika menyelesaikan salah satu tugas Anda yang masih terbuka.';

  @override
  String get recordsPdfButton => 'Buat PDF yang mudah dibaca';

  @override
  String get recordsPdfHint =>
      'Atau dapatkan semua catatan Anda dalam satu PDF untuk dibaca atau dicetak: dikelompokkan menurut jenis dan hari, gratis dan tidak dienkripsi.';

  @override
  String get recordsPdfExportRow =>
      'PDF semua catatan saya yang mudah dibaca (gratis)';

  @override
  String get recordsPdfTitle => 'Catatan saya';

  @override
  String get recordsPdfFileIntro =>
      'File ini berisi catatan Anda sendiri dari LifeOS. File ini tidak dienkripsi: simpan di tempat yang aman.';

  @override
  String recordsPdfCreatedOn(String date) {
    return 'Dibuat $date';
  }

  @override
  String get recordsPdfContents => 'Daftar isi';

  @override
  String recordsPdfRecordCount(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count catatan',
      one: '$count catatan',
    );
    return '$_temp0';
  }

  @override
  String get recordsPdfGroupProfile => 'Profil';

  @override
  String get recordsPdfGroupToday => 'Hari, catatan, dan ringkasan';

  @override
  String get recordsPdfGroupRoutines => 'Rutinitas dan kebiasaan';

  @override
  String get recordsPdfGroupGoals => 'Target';

  @override
  String get recordsPdfGroupHealth => 'Kesehatan';

  @override
  String get recordsPdfGroupNutrition => 'Nutrisi';

  @override
  String get recordsPdfGroupEducation => 'Belajar';

  @override
  String get recordsPdfGroupFinance => 'Uang';

  @override
  String get recordsPdfGroupBelongings => 'Barang dan kendaraan';

  @override
  String get recordsPdfGroupMemory => 'Memori';

  @override
  String get recordsPdfGroupRecords => 'Catatan';

  @override
  String get recordsPdfGroupSettings => 'Pengaturan';

  @override
  String get recordsPdfGroupHistory => 'Riwayat dan salinan tersimpan';

  @override
  String get recordsPdfGroupOther => 'Catatan lain';

  @override
  String get recordsPdfNoDate => 'Tanpa tanggal';

  @override
  String get recordsPdfDeleted => 'Dihapus';

  @override
  String get recordsPdfNotInFile => 'tidak ada di file ini';

  @override
  String get recordsPdfBinary => 'isi file (di ekspor ZIP)';

  @override
  String get recordsPdfUnreadableValue => 'tidak dapat dibaca (di ekspor ZIP)';

  @override
  String get recordsPdfUnmapped =>
      'Jenis ini belum punya tempat; catatannya ada di \"Catatan lain\":';

  @override
  String get recordsPdfIncomplete =>
      'Jenis ini tidak dapat dibaca dan tidak ada di file ini:';

  @override
  String get recordsPdfYes => 'ya';

  @override
  String get recordsPdfNo => 'tidak';

  @override
  String get recordsPdfScriptNote =>
      'Sebagian teks memakai aksara yang tidak dapat digambar PDF ini. Ekspor ZIP yang mudah dibaca memuatnya dengan tepat.';

  @override
  String searchTabRecords(int count) {
    return 'Riwayat ($count)';
  }

  @override
  String get searchReadyTitle => 'Tampilan siap pakai';

  @override
  String get searchReadyWeek => '7 hari terakhir';

  @override
  String get searchReadyMoney => 'Keuangan, 30 hari terakhir';

  @override
  String get searchReadyHealth => 'Kesehatan, 7 hari terakhir';

  @override
  String get searchRecordGone => 'Catatan ini tidak dapat ditampilkan lagi.';

  @override
  String get searchRecordRelated => 'Catatan terkait';

  @override
  String get searchRecordOpenPlace => 'Buka di tempat tersimpan';

  @override
  String searchAnswerTotal(String amount) {
    return 'Total catatan ini: $amount';
  }

  @override
  String get storyHistoryOpen => 'Disimpan dari kata-kata Anda';

  @override
  String get storyHistoryTitle => 'Disimpan dari kata-kata Anda';

  @override
  String get storyHistoryEmpty =>
      'Belum ada yang disimpan dari kata-kata Anda.';

  @override
  String get storyHistorySaved => 'Disimpan';

  @override
  String get storyHistoryChanged => 'Dikoreksi';

  @override
  String get storyHistoryDeleted => 'Dihapus';

  @override
  String get storyHistoryCorrect => 'Koreksi';

  @override
  String get storyHistoryDeleteAsk =>
      'Hapus catatan ini? Anda bisa membatalkannya tepat setelahnya.';

  @override
  String get storyHistoryDone => 'Selesai';

  @override
  String get storyHistoryNotDone =>
      'Ini tidak dapat diubah. Tidak ada yang disimpan.';

  @override
  String get storyHistoryUndoLate =>
      'Sudah diubah lagi sejak itu. Tidak ada yang dibatalkan.';

  @override
  String get storyHistoryAmount => 'Jumlah';

  @override
  String get storyHistoryNote => 'Catatan';

  @override
  String get storyHistoryWords => 'Atau tulis koreksinya';

  @override
  String get storyHistoryValueOther => 'Ada satu detail lain yang tersimpan';

  @override
  String get sickDayMark => 'Saya sakit hari ini';

  @override
  String get sickDayMarked => 'Anda menandai hari ini sebagai hari sakit.';

  @override
  String get sickDayUnmark => 'Hapus tanda';

  @override
  String get sickDayAsk =>
      'Ada yang ingin Anda tunda? Tidak ada yang dipindahkan tanpa jawaban Anda.';

  @override
  String get sickDayHow =>
      'Tugas dan program pindah ke besok. Rutinitas hanya dilewati hari ini.';

  @override
  String get sickDayPutOff => 'Tunda yang dicentang';

  @override
  String get sickDayKeep => 'Biarkan semuanya';

  @override
  String sickDayCount(int count) {
    return 'Ditunda hari ini: $count';
  }

  @override
  String get sickDayNotAll =>
      'Tidak semuanya bisa ditunda. Sisanya masih ada di sini.';

  @override
  String get storyTasksOpen => 'Akan dikerjakan';

  @override
  String get storyTasksDone => 'Selesai hari ini';

  @override
  String get storyTasksLater => 'Nanti';

  @override
  String get assistantSaveSettingTitle => 'Siri boleh menyimpan';

  @override
  String get assistantSaveSettingSub =>
      'Kata-kata yang Anda ucapkan ke Siri masuk ke kotak obrolan. Tidak ada yang disimpan tanpa persetujuan Anda.';

  @override
  String get assistantMemorySettingTitle =>
      'Siri boleh bertanya ke memori Anda';

  @override
  String get assistantMemorySettingSub =>
      'Membuka aplikasi dengan pertanyaan Anda. Jawaban hanya dari catatan Anda sendiri, dengan sumbernya, dan tidak pernah saat ponsel terkunci.';

  @override
  String get periodAiAsk => 'Biarkan AI memilih sorotan';

  @override
  String get periodAiLabel =>
      'Dipilih AI · setiap angka dihitung dari catatan Anda';

  @override
  String get periodAiNothing =>
      'Tidak ada yang bisa ditampilkan dengan buktinya.';

  @override
  String periodAiCount(String label, String value) {
    return '$label, jumlah catatan: $value';
  }

  @override
  String periodAiSum(String label, String value) {
    return '$label: total $value';
  }

  @override
  String periodAiAverage(String label, String value) {
    return '$label: rata-rata $value';
  }

  @override
  String periodAiMin(String label, String value) {
    return '$label: terendah $value';
  }

  @override
  String periodAiMax(String label, String value) {
    return '$label: tertinggi $value';
  }

  @override
  String periodAiSources(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count catatan',
      one: '1 catatan',
    );
    return 'Sumber: $_temp0';
  }

  @override
  String get lifeTextFinTransactions => 'Transaksi';

  @override
  String get lifeTextFinUpcomingTitle => 'Pembayaran mendatang';

  @override
  String get lifeTextFinTxDetailTitle => 'Transaksi';

  @override
  String get lifeTextFinLoadError => 'Tidak dapat dimuat.';

  @override
  String get lifeTextFinSectionsLabel => 'Bagian';

  @override
  String get lifeTextFinRulesRow => 'Aturan kategori';

  @override
  String get lifeTextFinCashflowRow => 'Arus kas';

  @override
  String get lifeTextFinRemaining => 'Sisa';

  @override
  String get lifeTextFinOver => 'Lebih';

  @override
  String lifeTextFinMonthRemaining(String month) {
    return '$month · sisa';
  }

  @override
  String get lifeTextFinLastMonthSameDay => 'Bulan lalu, hari yang sama';

  @override
  String lifeTextFinLessThanLast(String amount) {
    return '↓ $amount lebih sedikit dari bulan lalu sejauh ini';
  }

  @override
  String lifeTextFinMoreThanLast(String amount) {
    return '↑ $amount lebih banyak dari bulan lalu sejauh ini';
  }

  @override
  String get lifeTextFinNoMonthActivity => 'Belum ada aktivitas bulan ini.';

  @override
  String get lifeTextFinDueTitle => 'Jatuh tempo sekarang';

  @override
  String lifeTextFinDueLogged(String title) {
    return '$title telah dicatat.';
  }

  @override
  String get lifeTextFinGoalsSection => 'Target tabungan dan investasi';

  @override
  String get lifeTextFinNoGoals => 'Belum ada target.';

  @override
  String lifeTextFinLastMonthHeader(String month, String total) {
    return 'Bulan lalu · $month · $total';
  }

  @override
  String get lifeTextFinReflectTag => 'Refleksi akhir pekan';

  @override
  String lifeTextFinReflectText(String total, String top) {
    return 'Minggu ini Anda menghabiskan $total; porsi terbesar untuk $top.';
  }

  @override
  String get lifeTextFinYesterday => 'Kemarin';

  @override
  String get lifeTextFinNoTxToday => 'Belum ada transaksi hari ini.';

  @override
  String lifeTextFinUpcomingHeader(String total) {
    return 'Pembayaran mendatang · $total';
  }

  @override
  String get lifeTextFinNoUpcoming =>
      'Tidak ada pembayaran mendatang bulan ini.';

  @override
  String lifeTextFinRemainingPayments(String month) {
    return '$month · pembayaran tersisa';
  }

  @override
  String lifeTextFinPaymentsCount(int n) {
    String _temp0 = intl.Intl.pluralLogic(
      n,
      locale: localeName,
      other: '$n pembayaran',
      one: '1 pembayaran',
    );
    return '$_temp0';
  }

  @override
  String get lifeTextFinDueGroup => 'Jatuh tempo';

  @override
  String get lifeTextFinNoPayments => 'Belum ada pembayaran.';

  @override
  String lifeTextFinMonthRange(String month, int from, int to) {
    return '$month · $from–$to';
  }

  @override
  String lifeTextFinNetLine(String income, String rest) {
    return 'Pemasukan $income · sisa $rest';
  }

  @override
  String get lifeTextFinNoTxMonth => 'Belum ada transaksi bulan ini.';

  @override
  String get lifeTextFinBudgetImpact => 'Dampak ke anggaran';

  @override
  String lifeTextFinBudgetLeft(String amount) {
    return 'Sisa $amount bulan ini';
  }

  @override
  String lifeTextFinBudgetOverBy(String amount) {
    return 'Lebih $amount';
  }

  @override
  String lifeTextFinBudgetMonth(String month) {
    return 'Anggaran $month';
  }

  @override
  String lifeTextFinBudgetOfLimit(String limit) {
    return 'dari $limit';
  }

  @override
  String lifeTextFinBudgetSpentPct(int pct, int day, int dayPct) {
    return '$pct% terpakai · hari ke-$day dalam bulan ($dayPct%)';
  }

  @override
  String lifeTextFinBudgetOverText(String cat, String amount) {
    return '$cat melebihi anggaran sebesar $amount.';
  }

  @override
  String get lifeTextFinNoBudgets => 'Belum ada anggaran.';

  @override
  String get lifeTextFinMethodFlat => 'Batas tetap';

  @override
  String get lifeTextFinMethod503020 => '50/30/20';

  @override
  String get lifeTextFinMethodLabel => 'Metode anggaran';

  @override
  String get lifeTextFinNoIncomeNote =>
      'Belum ada pemasukan tercatat bulan ini; target tidak dapat dihitung.';

  @override
  String get lifeTextFinAllAssigned => 'Seluruh pemasukan sudah dialokasikan.';

  @override
  String lifeTextFinUnassigned(String amount) {
    return 'Belum dialokasikan: $amount';
  }

  @override
  String lifeTextFinOverAssigned(String amount) {
    return 'Alokasi berlebih $amount';
  }

  @override
  String lifeTextFinOverPctLine(int pct, String amount) {
    return '↑ $pct% · lebih $amount';
  }

  @override
  String lifeTextFinPctLine(int pct) {
    return '$pct%';
  }

  @override
  String lifeTextFinWeekShort(int n) {
    return 'mg$n';
  }

  @override
  String get lifeTextFinTopMerchants => 'Terbanyak';

  @override
  String lifeTextFinPurchases(int n) {
    String _temp0 = intl.Intl.pluralLogic(
      n,
      locale: localeName,
      other: '$n pembelian',
      one: '1 pembelian',
    );
    return '$_temp0';
  }

  @override
  String lifeTextFinWeeklyChart(String cat) {
    return 'Grafik pengeluaran mingguan $cat';
  }

  @override
  String get lifeTextFinNoCategoryTx =>
      'Tidak ada transaksi di kategori ini bulan ini.';

  @override
  String get lifeTextFinTotalGoalProgress => 'Total kemajuan target';

  @override
  String lifeTextFinGoalsAvg(int n) {
    String _temp0 = intl.Intl.pluralLogic(
      n,
      locale: localeName,
      other: 'Rata-rata $n target',
      one: 'Rata-rata 1 target',
    );
    return '$_temp0';
  }

  @override
  String get lifeTextFinEtaDone => 'Target tercapai.';

  @override
  String lifeTextFinEtaAt(String when) {
    return 'Dengan laju ini, selesai sekitar $when';
  }

  @override
  String get lifeTextFinEtaNone =>
      'Tidak ada setoran bulanan; tidak ada perkiraan.';

  @override
  String get lifeTextFinEstimatedEnd => 'Perkiraan selesai';

  @override
  String get lifeTextFinTargetDate => 'Tanggal target';

  @override
  String get lifeTextFinNeededPerMonth =>
      'Dibutuhkan per bulan untuk mencapai tanggal';

  @override
  String lifeTextFinAssetsCount(int n) {
    String _temp0 = intl.Intl.pluralLogic(
      n,
      locale: localeName,
      other: '$n aset',
      one: '1 aset',
    );
    return '$_temp0';
  }

  @override
  String get lifeTextFinAllocation => 'Alokasi';

  @override
  String get lifeTextFinHoldings => 'Kepemilikan';

  @override
  String get lifeTextFinNoAssets => 'Belum ada aset.';

  @override
  String get lifeTextFinShare => 'Porsi dari portofolio';

  @override
  String get lifeTextFinQuantity => 'Jumlah';

  @override
  String get lifeTextFinAvgCost => 'Biaya rata-rata';

  @override
  String get lifeTextFinTotalCost => 'Total biaya';

  @override
  String get lifeTextFinVsCost => 'Dibanding biaya';

  @override
  String get lifeTextFinPricesDelayed => 'Harga mungkin tertunda.';

  @override
  String get lifeTextFinValuesUserEntered =>
      'Nilai didasarkan pada yang Anda masukkan.';

  @override
  String get lifeTextFinMonthlyTotal => 'Total bulanan (perkiraan)';

  @override
  String lifeTextFinSubsSummary(int n, String yearly) {
    String _temp0 = intl.Intl.pluralLogic(
      n,
      locale: localeName,
      other: '$n langganan · ≈ $yearly per tahun',
      one: '1 langganan · ≈ $yearly per tahun',
    );
    return '$_temp0';
  }

  @override
  String get lifeTextFinNoSubs => 'Belum ada langganan.';

  @override
  String get lifeTextFinDueBadge => 'Jatuh tempo';

  @override
  String lifeTextFinNextCharge(String date) {
    return 'berikutnya: $date';
  }

  @override
  String get lifeTextFinPerMonth => '/bln';

  @override
  String get lifeTextFinPerYear => '/thn';

  @override
  String get lifeTextFinanceRecordTitle => 'Catatan keuangan';

  @override
  String get lifeTextFinanceRecordTag => 'Cara menambahkan';

  @override
  String get lifeTextFinanceRecordHow =>
      'Tulis pengeluaran atau pemasukan Anda di obrolan, misalnya “Belanja 640 untuk bahan makanan”. Anda bisa menambahkan foto struk dengan tombol + di obrolan.';

  @override
  String get lifeTextFinanceRecordPendingTitle => 'Catatan belum selesai';

  @override
  String get lifeTextFinanceRecordPendingNote =>
      'Catatan sebelumnya mungkin belum selesai. Lanjutkan untuk menyelesaikannya.';

  @override
  String get lifeTextFinanceRecordResume => 'Selesaikan catatan';

  @override
  String get lifeTextFinanceRulesScreenTitle => 'Aturan kategori';

  @override
  String get lifeTextFinanceRulesIntro =>
      'Jika transaksi cocok dengan aturan, transaksi itu otomatis masuk ke kategori tersebut. Aturan diperiksa berurutan; yang pertama cocok menang.';

  @override
  String lifeTextFinanceRulesActiveCount(int active, int total) {
    String _temp0 = intl.Intl.pluralLogic(
      total,
      locale: localeName,
      other: '$active dari $total aturan aktif',
      one: '$active dari 1 aturan aktif',
    );
    return '$_temp0';
  }

  @override
  String get lifeTextFinanceRulesEmpty => 'Belum ada aturan.';

  @override
  String get lifeTextFinanceRulesOpContains => 'mengandung';

  @override
  String get lifeTextFinanceRulesOpEquals => 'sama dengan';

  @override
  String get lifeTextFinanceRulesOpStartsWith => 'diawali dengan';

  @override
  String get lifeTextFinanceRulesClearsCategory => 'menghapus kategori';

  @override
  String lifeTextFinanceRulesPriority(int p) {
    return 'prioritas $p';
  }

  @override
  String get lifeTextCashflowScreenTitle => 'Arus kas';

  @override
  String get lifeTextCashflowBeta => 'Uji coba';

  @override
  String get lifeTextCashflowWeeklyOutTitle => 'Pengeluaran mingguan';

  @override
  String lifeTextCashflowWeekLabel(int n) {
    return 'mg $n';
  }

  @override
  String lifeTextCashflowChartSemantics(String summary) {
    return 'Grafik batang perkiraan pengeluaran mingguan. $summary';
  }

  @override
  String lifeTextCashflowInsightPeak(int week, String amount) {
    return 'Perkiraan pengeluaran tertinggi ada di minggu ke-$week: $amount.';
  }

  @override
  String get lifeTextAssetsHeroLabel => 'Aset Anda';

  @override
  String lifeTextAssetsUpcomingJobs(int n) {
    String _temp0 = intl.Intl.pluralLogic(
      n,
      locale: localeName,
      other: '$n tugas mendatang',
      one: '1 tugas mendatang',
    );
    return '$_temp0';
  }

  @override
  String get lifeTextAssetsNoUpcoming => 'Tidak ada tugas mendatang';

  @override
  String get lifeTextAssetsEmptyNeutral => 'Belum ada aset.';

  @override
  String lifeTextAssetsDueCount(int n) {
    String _temp0 = intl.Intl.pluralLogic(
      n,
      locale: localeName,
      other: '$n tugas',
      one: '1 tugas',
    );
    return '$_temp0';
  }

  @override
  String get lifeTextAssetsKvPurchaseDate => 'Dibeli';

  @override
  String get lifeTextAssetsKvPurchaseCost => 'Biaya pembelian';

  @override
  String get lifeTextAssetsKvWarranty => 'Garansi berakhir';

  @override
  String get lifeTextAssetsKvSerial => 'No. seri';

  @override
  String get lifeTextAssetsKvMileage => 'Jarak tempuh';

  @override
  String get lifeTextAssetsInFinance => 'Dicatat di Keuangan';

  @override
  String get lifeTextAssetsNotFound => 'Aset tidak ditemukan.';

  @override
  String get lifeTextAssetsGateTitle => 'Menambah dan mengubah aset';

  @override
  String get lifeTextAssetsGateBody =>
      'Aset tidak ditambah atau diubah di layar ini. Anda hanya melihatnya di sini; jika ada pertanyaan, tanyakan di obrolan.';

  @override
  String get lifeTextLifeCenterHeroLabel => 'Keselarasan harian · hari ini';

  @override
  String get lifeTextLifeCenterEntriesTitle => 'Catatan hari ini';

  @override
  String get lifeTextLifeCenterEntriesEmpty =>
      'Tidak ada catatan untuk hari ini.';

  @override
  String lifeTextLifeCenterEntryCount(int n) {
    String _temp0 = intl.Intl.pluralLogic(
      n,
      locale: localeName,
      other: '$n catatan',
      one: '1 catatan',
    );
    return '$_temp0';
  }

  @override
  String lifeTextSearchResultCount(int n) {
    String _temp0 = intl.Intl.pluralLogic(
      n,
      locale: localeName,
      other: '$n hasil',
      one: '1 hasil',
    );
    return '$_temp0';
  }

  @override
  String get lifeTextCatIntro => 'Cara catatan Anda disimpan.';

  @override
  String get lifeTextCatEmpty => 'Belum ada kategori.';

  @override
  String get lifeTextCatNoMatch => 'Tidak ada kategori yang cocok.';

  @override
  String get lifeTextCatLoadFailed => 'Tidak dapat memuat kategori.';

  @override
  String lifeTextCatArchivedCount(int n) {
    String _temp0 = intl.Intl.pluralLogic(
      n,
      locale: localeName,
      other: '$n kategori',
      one: '1 kategori',
    );
    return '$_temp0';
  }

  @override
  String get lifeTextCatNotFound => 'Kategori tidak ditemukan.';

  @override
  String get lifeTextCatDelete => 'Hapus kategori';

  @override
  String lifeTextCatRangeDays(int d) {
    return '$d hari';
  }

  @override
  String get lifeTextArchivedIntro =>
      'Kategori yang diarsipkan disembunyikan; catatan lamanya tetap ada.';

  @override
  String get lifeTextArchivedEmpty => 'Tidak ada kategori yang diarsipkan.';

  @override
  String get lifeTextTrkIntro => 'Yang Anda lacak dan target Anda.';

  @override
  String lifeTextTrkPinned(int n, int max) {
    return 'Disematkan · $n / $max';
  }

  @override
  String get lifeTextTrkMenu => 'Opsi';

  @override
  String get lifeTextTrkDeletedTitle => 'Catatan yang dihapus';

  @override
  String get lifeTextTrkDeletedEmpty => 'Tidak ada catatan yang dihapus.';

  @override
  String get lifeTextTrkTarget => 'Target';

  @override
  String get lifeTextTrkLoadFailed => 'Tidak dapat memuat catatan.';

  @override
  String get lifeTextEduWeekLabel => 'Minggu ini · belajar';

  @override
  String get lifeTextEduWeekChartLabel =>
      '7 hari terakhir · menit belajar per hari';

  @override
  String get lifeTextEduWeekHint =>
      'Total mingguan dan pembagian hariannya terbentuk di sini saat Anda mencatat belajar.';

  @override
  String get lifeTextEduTodayTitle => 'Belajar hari ini';

  @override
  String get lifeTextEduTodayEmpty =>
      'Belum ada sesi belajar tercatat hari ini.';

  @override
  String lifeTextEduTodayTotal(String duration) {
    return 'Total hari ini $duration';
  }

  @override
  String get lifeTextEduMoreTitle => 'Alat belajar';

  @override
  String get lifeTextEduNavPlan => 'Rencana mingguan';

  @override
  String get lifeTextEduNavAnalytics => 'Analitik';

  @override
  String get lifeTextEduLoadError => 'Tidak dapat memuat data.';

  @override
  String get lifeTextEduCoursesEmpty => 'Belum ada mata pelajaran.';

  @override
  String get lifeTextEduBooksEmpty => 'Belum ada buku.';

  @override
  String lifeTextEduCoursesSummary(int n) {
    String _temp0 = intl.Intl.pluralLogic(
      n,
      locale: localeName,
      other: 'Berjalan · $n mata pelajaran',
      one: 'Berjalan · 1 mata pelajaran',
    );
    return '$_temp0';
  }

  @override
  String lifeTextEduBooksSummary(int n) {
    String _temp0 = intl.Intl.pluralLogic(
      n,
      locale: localeName,
      other: 'Dibaca · $n buku',
      one: 'Dibaca · 1 buku',
    );
    return '$_temp0';
  }

  @override
  String get lifeTextEduTypeOnline => 'Kursus online';

  @override
  String get lifeTextEduTypeSelfStudy => 'Belajar mandiri';

  @override
  String get lifeTextEduFocusNoCourses =>
      'Belum ada mata pelajaran untuk mencatat waktu fokus. Tambahkan catatan belajar dengan nama mata pelajaran di obrolan, lalu Anda bisa memilihnya di sini.';

  @override
  String lifeTextEduFocusSessionDots(int done, int total) {
    return '$done dari $total ronde selesai';
  }

  @override
  String lifeTextEduDays(int n) {
    String _temp0 = intl.Intl.pluralLogic(
      n,
      locale: localeName,
      other: '$n hari',
      one: '1 hari',
    );
    return '$_temp0';
  }

  @override
  String get lifeTextEduPlanTitle => 'Rencana mingguan';

  @override
  String lifeTextEduPlanCourseCount(int n) {
    String _temp0 = intl.Intl.pluralLogic(
      n,
      locale: localeName,
      other: 'Belajar terencana di $n mata pelajaran',
      one: 'Belajar terencana di 1 mata pelajaran',
    );
    return '$_temp0';
  }

  @override
  String get lifeTextEduPlanEmpty =>
      'Tidak ada rencana mingguan yang tersimpan.';

  @override
  String lifeTextEduReviewVsPlan(String done, String planned) {
    return '$done dipelajari dari $planned yang direncanakan';
  }

  @override
  String lifeTextEduReviewNoPlan(String done) {
    return '$done dipelajari · tanpa rencana minggu ini';
  }

  @override
  String get lifeTextEduReviewStudied => 'Dipelajari';

  @override
  String get lifeTextEduReviewSubjects => 'Menurut mata pelajaran';

  @override
  String get lifeTextEduReviewEmpty =>
      'Belum ada sesi belajar tercatat minggu ini.';

  @override
  String lifeTextEduSubjectOf(String done, String planned) {
    return '$done / $planned';
  }

  @override
  String get lifeTextEduSubjectReached => '↑ Target tercapai';

  @override
  String get lifeTextEduSubjectLow => '↓ Di bawah separuh target';

  @override
  String get lifeTextEduSubjectOnTrack => '→ Sesuai jalur';

  @override
  String get lifeTextEduAnalyticsTitle => 'Analitik belajar';

  @override
  String get lifeTextEduPremiumTag => 'Premium';

  @override
  String get lifeTextEduAnalyticsHeroLabel => '30 hari terakhir · belajar';

  @override
  String get lifeTextEduAnalyticsByWeekday =>
      'Rata-rata per hari dalam seminggu (menit)';

  @override
  String lifeTextEduAnalyticsChartSummary(String detail) {
    return 'Rata-rata menit belajar per hari dalam seminggu. $detail';
  }

  @override
  String lifeTextEduAnalyticsBestDay(String day, int minutes) {
    return 'Anda paling banyak belajar pada hari $day, sekitar $minutes menit per hari.';
  }

  @override
  String get lifeTextEduAnalyticsSubjects => 'Pembagian mata pelajaran';

  @override
  String get lifeTextEduAnalyticsEmpty =>
      'Tidak ada sesi belajar tercatat dalam 30 hari terakhir.';

  @override
  String get lifeTextEduHistoryHeatmap => 'Peta konsistensi';

  @override
  String lifeTextEduHistoryHeatSummary(int days, String top) {
    return 'Belajar pada $days dari 90 hari terakhir; hari tersibuk: $top.';
  }

  @override
  String get lifeTextEduHistoryRecentWeeks => 'Minggu terakhir';

  @override
  String get lifeTextEduHistoryRecentDays => 'Hari belajar terakhir';

  @override
  String get lifeTextEduHistoryYesterday => 'Kemarin';

  @override
  String get lifeTextEduHistoryEmpty => 'Belum ada sesi belajar tercatat.';

  @override
  String get lifeTextEduRoutineTitle => 'Rutinitas mingguan';

  @override
  String get lifeTextEduRoutineNone =>
      'Tidak ada rutinitas mingguan yang tersimpan.';

  @override
  String get lifeTextEduRoutineDayEmpty =>
      'Tidak ada sesi untuk hari tersebut.';

  @override
  String get lifeTextStudyChatAdd => 'Tambah catatan belajar di obrolan';

  @override
  String get lifeTextProgramDaysSection => 'Hari';

  @override
  String get lifeTextProgramLoadFailed => 'Tidak dapat memuat program.';

  @override
  String get lifeTextProgramNoneTitle => 'Belum ada program';

  @override
  String get lifeTextProgramNoneNote => 'Tidak ada program yang tersedia.';

  @override
  String get lifeTextProgramChatNote =>
      'Anda bisa bertanya tentang program di obrolan.';

  @override
  String lifeTextProgramDuration(int days) {
    String _temp0 = intl.Intl.pluralLogic(
      days,
      locale: localeName,
      other: '$days hari',
      one: '1 hari',
    );
    return '$_temp0';
  }

  @override
  String lifeTextProgramDayOf(int day, int total) {
    return 'Hari $day / $total';
  }

  @override
  String lifeTextProgramDoneOf(int done, int total) {
    String _temp0 = intl.Intl.pluralLogic(
      total,
      locale: localeName,
      other: '$done/$total hari selesai',
      one: '$done/1 hari selesai',
    );
    return '$_temp0';
  }

  @override
  String lifeTextProgramDayLabel(int day) {
    return 'Hari $day';
  }

  @override
  String lifeTextProgramWeekLetter(int week) {
    return 'Minggu $week · Surat Anda';
  }

  @override
  String get lifeTextProgramStart => 'Mulai program';

  @override
  String get lifeTextProgramStartedTag => 'Dimulai';

  @override
  String get lifeTextProgramAbandon => 'Tinggalkan program';

  @override
  String get lifeTextProgramTodayDone => 'Hari ini selesai';

  @override
  String get lifeTextProgramFinishedTag => 'Selesai';

  @override
  String get lifeTextProgramStatusPending => 'menunggu';

  @override
  String lifeTextProgramStartedSnack(String name) {
    return '“$name” dimulai.';
  }

  @override
  String lifeTextProgramResumedSnack(String name) {
    return '“$name” dilanjutkan.';
  }

  @override
  String lifeTextProgramPausedSnack(String name) {
    return '“$name” dijeda. Anda bisa melanjutkan kapan saja.';
  }

  @override
  String lifeTextProgramRestartedSnack(String name) {
    return '“$name” dimulai ulang.';
  }

  @override
  String lifeTextProgramStoppedSnack(String name) {
    return '“$name” dihentikan.';
  }

  @override
  String lifeTextProgramDayDoneSnack(int day) {
    return 'Hari $day selesai.';
  }

  @override
  String lifeTextProgramDayDoneRoutinesSnack(int day, int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'Hari $day selesai · $count rutinitas ditambahkan.',
      one: 'Hari $day selesai · 1 rutinitas ditambahkan.',
    );
    return '$_temp0';
  }

  @override
  String get lifeTextProgramAbandonTitle => 'Tinggalkan program?';

  @override
  String lifeTextProgramAbandonBody(String name) {
    return '“$name” akan berhenti. Kemajuan Anda tetap tersimpan dan Anda bisa memulai lagi.';
  }

  @override
  String get lifeTextProgramAbandonConfirm => 'Tinggalkan';

  @override
  String lifeTextProgramPausedNote(String name) {
    return '“$name” sedang dijeda. Saat dilanjutkan, program berlanjut dari tempat Anda berhenti.';
  }

  @override
  String get lifeTextProgramRoutineAsk =>
      'Program selesai. Anda bisa bertanya di obrolan.';

  @override
  String lifeTextProgramSkippedDays(int missed) {
    String _temp0 = intl.Intl.pluralLogic(
      missed,
      locale: localeName,
      other: '$missed hari terlewat',
      one: '1 hari terlewat',
    );
    return '$_temp0';
  }

  @override
  String lifeTextFinGoalsCount(int n) {
    String _temp0 = intl.Intl.pluralLogic(
      n,
      locale: localeName,
      other: '$n target',
      one: '1 target',
    );
    return '$_temp0';
  }

  @override
  String lifeTextFinGoalsMonthly(String monthly) {
    return '$monthly per bulan';
  }

  @override
  String get lifeTextAssetsNearestToday => 'Terdekat hari ini';

  @override
  String lifeTextAssetsNearestInDays(int days) {
    String _temp0 = intl.Intl.pluralLogic(
      days,
      locale: localeName,
      other: 'Terdekat dalam $days hari',
      one: 'Terdekat dalam 1 hari',
    );
    return '$_temp0';
  }

  @override
  String get lifeTextFinSeeAll => 'Lihat semua';

  @override
  String get lifeTextFinTypeTransfer => 'Transfer';

  @override
  String get lifeTextFinMethodZero => 'Berbasis nol';

  @override
  String get lifeTextFinanceRecordRetry => 'Coba lagi';

  @override
  String get lifeTextFinanceRulesOn => 'Aktif';

  @override
  String get lifeTextAssetsDetailInfo => 'Detail';

  @override
  String get lifeTextCatStateArchived => 'Diarsipkan';

  @override
  String get lifeTextCatEntryCount => 'Jumlah catatan';

  @override
  String get lifeTextTrkArchived => 'Diarsipkan';

  @override
  String get lifeTextTrkEmptyArchived =>
      'Tidak ada pengukuran yang diarsipkan.';

  @override
  String get lifeTextTrkNoTarget => 'Tanpa target';

  @override
  String get lifeTextEduRetry => 'Coba lagi';

  @override
  String get lifeTextEduOngoing => 'Berjalan';

  @override
  String get lifeTextEduFinished => 'Selesai';

  @override
  String get lifeTextEduPlanCoursesLabel => 'Mata pelajaran';

  @override
  String get lifeTextEduReviewPlanned => 'Direncanakan';

  @override
  String get lifeTextEduAnalyticsStreak => 'Rentetan';

  @override
  String get lifeTextProgramActiveSection => 'Berjalan';

  @override
  String get crisisBodyOfficial =>
      'Terima kasih sudah menulis ini. LifeOS tidak dapat membantu dalam keadaan darurat, dan teks ini tidak dikirim ke AI. Jika Anda dalam bahaya langsung, hubungi nomor darurat setempat.';

  @override
  String get crisisNoCheckedLine =>
      'Di sini kami belum punya layanan bantuan yang sudah diperiksa untuk negara Anda. Nomor darurat setempat dapat membantu kapan saja.';

  @override
  String crisisCallLine(String name, String number) {
    return 'Hubungi $name: $number';
  }

  @override
  String crisisLineSource(String host, String date) {
    return 'Sumber: $host, dibaca pada $date';
  }

  @override
  String crisisEmergencyNumber(String number) {
    return 'Nomor darurat: $number';
  }

  @override
  String searchHealthAverage(String value, int count) {
    return 'Rata-rata: $value · catatan: $count';
  }

  @override
  String searchHealthRange(String low, String high) {
    return 'Terendah: $low · tertinggi: $high';
  }

  @override
  String searchHealthTotal(String value) {
    return 'Total: $value';
  }

  @override
  String get searchHealthNote =>
      'Hanya catatan Anda sendiri, dijumlahkan. Ini bukan penilaian medis.';

  @override
  String crisisLinesCountry(String country) {
    return 'Nomor-nomor ini untuk negara tempat ponsel ini tampaknya berada ($country), menurut jaringan seluler atau zona waktunya. Jika Anda berada di tempat lain, hubungi nomor darurat setempat.';
  }

  @override
  String get imageTextEntry => 'Baca teks dari foto';

  @override
  String get imageTextTitle => 'Teks dari foto';

  @override
  String get imageTextIntro =>
      'Foto dibaca di ponsel ini. Foto tidak dikirim ke mana pun dan dihapus saat Anda meninggalkan layar ini. Tidak ada yang disimpan sampai Anda sendiri mengirim teksnya.';

  @override
  String get imageTextUnavailable =>
      'Ponsel ini belum bisa membaca teks dari foto. Anda bisa mengetik teksnya.';

  @override
  String get imageTextLatinOnly =>
      'Di ponsel ini hanya huruf Latin (A, B, C) yang dibaca. Tulisan lain bisa muncul sebagai huruf yang salah.';

  @override
  String get imageTextOtherLetters =>
      'Di ponsel ini hanya huruf Latin (A, B, C) yang bisa dibaca dari foto, bukan huruf bahasa Anda. Anda bisa mengetik teksnya.';

  @override
  String get imageTextFromGallery => 'Pilih foto';

  @override
  String get imageTextFromCamera => 'Ambil foto';

  @override
  String get imageTextCropHint =>
      'Seret di atas foto untuk membaca satu bagian saja.';

  @override
  String get imageTextReadPart => 'Baca bagian ini';

  @override
  String get imageTextWholePhoto => 'Seluruh foto';

  @override
  String get imageTextNothingFound =>
      'Tidak ada teks yang ditemukan di sini. Coba bagian lain atau foto lain.';

  @override
  String get imageTextFailed => 'Foto ini tidak bisa dibaca. Coba foto lain.';

  @override
  String get imageTextCheckFigures =>
      'Periksa baris yang ditandai: kesalahan baca paling sering ada pada angka. Anda bisa memperbaiki setiap baris.';

  @override
  String get imageTextUse => 'Gunakan teks ini';

  @override
  String get srcImportTitle => 'Impor dari aplikasi lain';

  @override
  String get srcImportAsk => 'File ini dari aplikasi apa?';

  @override
  String get srcImportAskOther => 'Bukan salah satunya';

  @override
  String get srcImportHabits =>
      'Setiap kebiasaan termasuk rutinitas Anda yang mana? Kebiasaan tanpa rutinitas tidak diimpor.';

  @override
  String get srcImportMoods =>
      'Suasana hati apa untuk setiap label ini? Label tanpa suasana hati tidak diimpor.';

  @override
  String get srcImportSkip => 'Jangan impor';

  @override
  String get srcImportShowPreview => 'Tampilkan pratinjau';

  @override
  String get srcImportPreviewNote =>
      'Tidak ada yang disimpan sampai Anda bilang ya.';

  @override
  String srcImportToAdd(int count) {
    return 'Akan ditambahkan: $count';
  }

  @override
  String srcImportKnown(int count) {
    return 'Sudah ada: $count';
  }

  @override
  String srcImportMaybe(int count) {
    return 'Mungkin sudah ada, dibiarkan apa adanya: $count';
  }

  @override
  String srcImportAttachments(int count) {
    return 'Lampiran dihitung, tidak diimpor: $count';
  }

  @override
  String srcImportRefused(int count) {
    return 'Tidak diambil: $count';
  }

  @override
  String srcImportSave(int count) {
    return 'Ya, simpan ($count)';
  }

  @override
  String get srcImportNothingNew => 'Tidak ada yang baru untuk ditambahkan.';

  @override
  String srcImportSaved(int count) {
    return 'Disimpan: $count';
  }

  @override
  String get srcImportUndo => 'Batalkan seluruh impor ini';

  @override
  String srcImportUndone(int count) {
    return 'Ditarik kembali: $count';
  }

  @override
  String srcImportKeptChanged(int count) {
    return 'Diubah setelah impor, jadi dipertahankan: $count';
  }

  @override
  String get srcImportOtherOwner => 'Akun berganti. Tidak ada yang disimpan.';

  @override
  String get srcImportFileError =>
      'File ini tidak dapat dibaca. Tidak ada yang disimpan.';

  @override
  String get srcImportTooLarge =>
      'File ini terlalu besar untuk diimpor. Tidak ada yang disimpan.';

  @override
  String get srcImportReasonDate => 'tanggal tidak terbaca';

  @override
  String get srcImportReasonMood => 'suasana hati tidak dikenal';

  @override
  String get srcImportReasonValue => 'nilai tidak dikenal';

  @override
  String get srcImportReasonPeriod =>
      'tanggal di luar rentang yang bisa diimpor';

  @override
  String get srcImportReasonNoTarget =>
      'tidak ada tempat menyimpannya (rutinitas tidak dipilih, atau tanpa teks)';

  @override
  String get srcImportReasonEarlierMood =>
      'suasana hati sebelumnya di hari yang sama';

  @override
  String get srcImportReasonNotMarked => 'diisi oleh aplikasi, bukan oleh Anda';

  @override
  String get srcImportReasonMissed => 'ditandai terlewat';

  @override
  String get srcImportReasonOther => 'tidak dalam bentuk yang terbaca';

  @override
  String get srcImportReasonSameDay => 'tanda lain di hari yang sama';

  @override
  String srcImportNotSaved(int count) {
    return 'Tidak disimpan: $count';
  }

  @override
  String get srcImportSaveStopped =>
      'Penyimpanan berhenti karena kesalahan. Yang sudah tersimpan tetap ada; buka file lagi untuk melihatnya.';

  @override
  String get srcImportUndoStopped =>
      'Pembatalan berhenti karena kesalahan. Coba lagi.';

  @override
  String get srcImportUndoOtherOwner =>
      'Akun berganti. Tidak ada yang ditarik kembali.';

  @override
  String get srcImportNothingUndone => 'Tidak ada yang perlu ditarik kembali.';

  @override
  String srcImportUndoOpen(int count) {
    return 'Belum ditarik kembali: $count. Coba batalkan lagi.';
  }

  @override
  String get srcStatementName => 'Laporan bank atau kartu';

  @override
  String get srcStatementAccount => 'Nama rekening';

  @override
  String get srcStatementAccountHint =>
      'Selalu gunakan nama yang sama untuk rekening ini, agar transaksinya dikenali di setiap file.';

  @override
  String get srcStatementSignMinus => 'Uang keluar memakai tanda minus';

  @override
  String get srcStatementSignPlus =>
      'Uang keluar memakai tanda plus atau tanpa tanda';

  @override
  String get srcStatementSignAllIn =>
      'Tidak ada uang keluar, semuanya uang masuk';

  @override
  String get srcStatementDayFirst => 'Hari dulu';

  @override
  String get srcStatementMonthFirst => 'Bulan dulu';

  @override
  String get srcStatementDecimal => 'Bagaimana file ini menulis angka desimal?';

  @override
  String srcStatementTotals(String income, String expense) {
    return 'Uang masuk: $income · Uang keluar: $expense';
  }

  @override
  String get srcStatementCheck =>
      'Periksa jumlah dan tandanya sebelum menjawab ya.';

  @override
  String get srcStatementMaybe =>
      'Transaksi ini mungkin sudah ada di catatanmu. Yang tersimpan tetap ada; pilih “Simpan keduanya” hanya jika ini transaksi lain.';

  @override
  String get srcImportReasonCurrency =>
      'dalam mata uang yang berbeda dari profil keuanganmu';

  @override
  String get srcImportReasonTransfer => 'pemindahan antar rekeningmu sendiri';

  @override
  String get srcMonarchNote =>
      'Pemindahan antar rekeningmu sendiri dilewati jika memakai nama kategori bahasa Inggris dari Monarch.';

  @override
  String get affordTitle => 'Apakah saya mampu membelinya?';

  @override
  String get affordIntro =>
      'Catatan uang Anda sendiri dari tiga bulan penuh terakhir, di samping harga yang Anda ketik. Ini bukan nasihat keuangan; Anda yang memutuskan.';

  @override
  String get affordPriceLabel => 'Harga';

  @override
  String affordPriceLine(String price) {
    return 'Harga yang Anda ketik: $price';
  }

  @override
  String get affordPriceInvalid => 'Ketik jumlah, misalnya 120 atau 120,50.';

  @override
  String get affordMoneyIn => 'Uang masuk';

  @override
  String get affordMoneyOut => 'Uang keluar';

  @override
  String get affordNoRecords => 'tidak ada catatan';

  @override
  String get affordNothing =>
      'Catatan Anda tidak memiliki entri uang dari tiga bulan penuh terakhir yang bisa ditampilkan, atau bidang keuangan dimatikan.';

  @override
  String get weeklySupportTitle => 'Yang Anda pantau, minggu demi minggu';

  @override
  String get weeklySupportIntro =>
      'Untuk setiap hal yang Anda pilih, catatan Anda sendiri dari dua minggu penuh terakhir berdampingan. Tanpa target, tanpa saran; Anda yang memutuskan.';

  @override
  String get weeklySupportNoneChosen =>
      'Pilih apa yang ingin Anda pantau setiap minggu.';

  @override
  String get weeklySupportNothing =>
      'Tidak ada catatan untuk ditampilkan minggu ini.';

  @override
  String get weeklySupportChoose => 'Pilih yang dipantau';

  @override
  String get experimentTitle => 'Eksperimen pribadi Anda';

  @override
  String get experimentIntro =>
      'Pilih sesuatu yang Anda catat dan sesuatu yang Anda ukur. Aplikasi menaruh hari-hari dengan yang pertama di samping hari lainnya, hanya dari catatan Anda, di ponsel ini.';

  @override
  String get experimentStart => 'Mulai eksperimen';

  @override
  String get experimentConditionLabel => 'Hari dengan';

  @override
  String get experimentOutcomeLabel => 'Lihat';

  @override
  String get experimentConsent =>
      'Mulai hari ini aplikasi membaca catatan kesehatan Anda di ponsel ini untuk menaruh keduanya berdampingan. Tidak ada yang keluar dari ponsel. Ini tidak menunjukkan sebab dan bukan nasihat medis. Anda bisa berhenti kapan saja; setelah itu tidak ada bagian eksperimen yang disimpan.';

  @override
  String get experimentAgree => 'Saya setuju';

  @override
  String experimentDaysWith(String thing) {
    return 'Hari dengan $thing';
  }

  @override
  String experimentDaysWithout(String thing) {
    return 'Hari tanpa $thing';
  }

  @override
  String get experimentNoCause =>
      'Ini tidak menunjukkan sebab: hanya catatan Anda yang berdampingan.';

  @override
  String get experimentStop => 'Hentikan eksperimen';

  @override
  String get experimentTooEarly => 'Belum ada satu hari penuh sejak dimulai.';

  @override
  String get experimentNothing =>
      'Tidak ada catatan untuk ditampilkan pada hari-hari ini.';

  @override
  String get decisionNotWhole =>
      'Tidak ditampilkan di sini: catatan ini dimatikan atau tidak bisa dibaca utuh.';

  @override
  String get stripKindAsset => 'Barang Anda';

  @override
  String get stripKindTracker => 'Pengukuran baru';

  @override
  String get stripKindCategory => 'Kategori baru';

  @override
  String get stripKindPlan => 'Rencana';

  @override
  String get stripKindFinanceRule => 'Aturan kategori';

  @override
  String get stripKindBudget => 'Anggaran';

  @override
  String get stripKindFinanceGoal => 'Target tabungan';

  @override
  String get stripKindSubscription => 'Langganan';

  @override
  String get stripKindPortfolio => 'Investasi';

  @override
  String get stripKindStudy => 'Belajar';

  @override
  String get stripKindWorkout => 'Olahraga';

  @override
  String get stripKindMeal => 'Makan';

  @override
  String get stripKindBody => 'Ukuran tubuh';

  @override
  String get stripKindVitals => 'Denyut nadi dan tekanan darah';

  @override
  String get stripKindTask => 'Tugas';

  @override
  String get stripKindRoutine => 'Rutinitas';

  @override
  String get stripKindLifePlan => 'Rencana hidup';

  @override
  String get stripKindLifePlanProgress => 'Kemajuan rencana';

  @override
  String get stripKindHabitCheck => 'Kebiasaan';

  @override
  String get stripKindJournal => 'Jurnal';

  @override
  String get stripKindOther => 'Catatan';

  @override
  String get stripFieldEntity => 'Terkait dengan';

  @override
  String get stripFieldName => 'Nama';

  @override
  String get stripFieldTitle => 'Judul';

  @override
  String get stripFieldCategory => 'Kategori';

  @override
  String get stripFieldPeriod => 'Periode';

  @override
  String get stripFieldNextCharge => 'Tagihan berikutnya';

  @override
  String get stripFieldPattern => 'Kata di catatan';

  @override
  String get stripFieldType => 'Jenis';

  @override
  String get stripFieldQuantity => 'Kuantitas';

  @override
  String get stripFieldAmountTold => 'Jumlah yang Anda sebut';

  @override
  String get stripFieldRole => 'Jumlahnya adalah';

  @override
  String get stripFieldThing => 'Barang';

  @override
  String get stripFieldThingKind => 'Jenis barang';

  @override
  String get stripFieldBoughtOn => 'Dibeli pada';

  @override
  String get stripFieldWarranty => 'Garansi sampai';

  @override
  String get stripFieldReminder => 'Pengingat';

  @override
  String get stripFieldDue => 'Jatuh tempo';

  @override
  String get stripFieldKm => 'Pada kilometer';

  @override
  String get stripFieldCadence => 'Seberapa sering';

  @override
  String get stripFieldTarget => 'Target';

  @override
  String get stripFieldUnit => 'Satuan';

  @override
  String get stripFieldMinutes => 'Menit';

  @override
  String get stripFieldFoods => 'Makanan';

  @override
  String get stripFieldCalories => 'Kalori';

  @override
  String get stripFieldGrams => 'Gram';

  @override
  String get stripFieldMeal => 'Waktu makan';

  @override
  String get stripFieldMetric => 'Pengukuran';

  @override
  String get stripFieldLower => 'Nilai bawah';

  @override
  String get stripFieldUpper => 'Nilai atas';

  @override
  String get stripFieldActivity => 'Aktivitas';

  @override
  String get stripFieldState => 'Status';

  @override
  String get stripFieldCloses => 'Menyelesaikan tugas';

  @override
  String get stripFieldRoutine => 'Rutinitas';

  @override
  String get stripFieldDays => 'Hari';

  @override
  String get stripFieldHorizon => 'Jangka waktu';

  @override
  String get stripFieldPlan => 'Rencana';

  @override
  String get stripFieldPercent => 'Kemajuan';

  @override
  String get stripFieldText => 'Teks';

  @override
  String get stripFieldPreview => 'Pratinjau';

  @override
  String get stripFieldCourse => 'Mata pelajaran atau buku';

  @override
  String get stripFieldOther => 'Detail';

  @override
  String get stripEntityNone => 'Bukan salah satunya';

  @override
  String get stripEntityChoose =>
      'Beberapa catatan Anda punya nama ini. Pilih satu, atau tidak satu pun.';

  @override
  String get stripValueUnreadable => 'tidak jelas';

  @override
  String get stripPeriodQuarterly => 'Setiap tiga bulan';

  @override
  String get stripPortfolioTypeStock => 'Saham';

  @override
  String get stripPortfolioTypeCrypto => 'Kripto';

  @override
  String get stripPortfolioTypeGold => 'Emas';

  @override
  String get stripPortfolioRoleUnit => 'Harga satuan';

  @override
  String get stripPortfolioRoleTotal => 'Total dibayar';

  @override
  String get stripPortfolioRoleValue => 'Nilai saat ini menurut Anda';

  @override
  String stripProblemAsked(String field) {
    return '$field belum disebut. Ketuk untuk mengisinya.';
  }

  @override
  String stripProblemNotADay(String field) {
    return '$field bukan tanggal. Pilih tanggal.';
  }

  @override
  String stripProblemFuture(String field) {
    return '$field setelah hari ini. Pilih hari ini atau hari sebelumnya.';
  }

  @override
  String stripProblemPast(String field) {
    return '$field harus setelah hari ini.';
  }

  @override
  String stripProblemTooLong(String field) {
    return '$field terlalu panjang. Persingkat.';
  }

  @override
  String stripProblemNotPositive(String field) {
    return '$field harus lebih dari nol.';
  }

  @override
  String stripProblemRange(String field) {
    return '$field di luar nilai yang bisa disimpan. Periksa.';
  }

  @override
  String get stripProblemMoodRange =>
      'Suasana hati adalah bilangan bulat 1 sampai 5.';

  @override
  String stripProblemUnit(String field) {
    return 'Satuan $field tidak cocok. Periksa.';
  }

  @override
  String stripProblemChoose(String field) {
    return 'Pilih $field.';
  }

  @override
  String stripProblemNoSource(String field) {
    return '$field tidak ada dalam kata-kata Anda. Periksa.';
  }

  @override
  String get stripProblemPressureOrder =>
      'Nilai bawah harus lebih kecil dari nilai atas.';

  @override
  String get stripAlreadySavedThatDay =>
      'Anda sudah menyimpan yang seperti ini hari itu.';

  @override
  String get storyFinanceRuleExists =>
      'Anda sudah punya aturan ini. Tidak ada yang baru ditambahkan.';

  @override
  String storyAssetThingExists(String name) {
    return '$name sudah ada di antara barang Anda. Barang itu dibiarkan apa adanya; yang kedua tidak dibuat.';
  }

  @override
  String stripHorizonYears(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count tahun',
      one: '1 tahun',
    );
    return '$_temp0';
  }

  @override
  String stripUnitMinutes(String value) {
    return '$value menit';
  }

  @override
  String stripUnitHours(String value) {
    return '$value jam';
  }

  @override
  String stripUnitSteps(num count) {
    final intl.NumberFormat countNumberFormat =
        intl.NumberFormat.decimalPattern(localeName);
    final String countString = countNumberFormat.format(count);

    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$countString langkah',
      one: '1 langkah',
    );
    return '$_temp0';
  }

  @override
  String stripUnitCups(num count) {
    final intl.NumberFormat countNumberFormat =
        intl.NumberFormat.decimalPattern(localeName);
    final String countString = countNumberFormat.format(count);

    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$countString cangkir',
      one: '1 cangkir',
    );
    return '$_temp0';
  }

  @override
  String stripUnitMood(String value) {
    return '$value dari 5';
  }

  @override
  String stripUnitBpm(String value) {
    return '$value bpm';
  }

  @override
  String stripUnitPercent(String value) {
    return '$value%';
  }

  @override
  String stripUnitShares(num count) {
    final intl.NumberFormat countNumberFormat =
        intl.NumberFormat.decimalPattern(localeName);
    final String countString = countNumberFormat.format(count);

    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$countString unit',
      one: '1 unit',
    );
    return '$_temp0';
  }

  @override
  String get stripEntityKindPerson => 'Orang';

  @override
  String get stripEntityKindAccount => 'Rekening';

  @override
  String get stripEntityKindPlace => 'Tempat';

  @override
  String get stripEntityKindThing => 'Barang';

  @override
  String storySubscriptionCurrencyKept(String currency) {
    return 'Langganan ini disimpan dalam $currency. Perubahan dalam mata uang lain tidak dibuat dan tidak ada yang dikonversi.';
  }

  @override
  String storyPortfolioTypeKept(String name) {
    return '$name tersimpan sebagai jenis investasi lain. Jenisnya tidak diubah; tidak ada yang disimpan.';
  }

  @override
  String get stripCurrencyKept =>
      'Ini disimpan dalam mata uang lain. Perubahan dalam mata uang lain tidak dibuat dan tidak ada yang dikonversi.';

  @override
  String get storyFinanceRuleNoMovements =>
      'Transaksi Anda tidak dapat dibaca di sini, jadi aturan ini tidak punya pratinjau. Tidak ada yang disimpan.';

  @override
  String get stripSourceBank => 'rekening koran Anda';

  @override
  String get stripSourceFile => 'file yang Anda impor';

  @override
  String get searchWordOther => 'Lainnya';

  @override
  String get searchWordAssetStock => 'Saham';

  @override
  String get searchWordAssetCrypto => 'Kripto';

  @override
  String get searchWordAssetGold => 'Emas';

  @override
  String get searchWordAssetCash => 'Tunai';

  @override
  String get searchWordBiweekly => 'Setiap dua minggu';

  @override
  String get searchWordQuarterly => 'Setiap tiga bulan';

  @override
  String searchWordYears(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count tahun',
      one: '1 tahun',
    );
    return '$_temp0';
  }

  @override
  String get searchWordPaused => 'Dijeda';

  @override
  String get searchWordStopped => 'Dihentikan';

  @override
  String get searchWordCompleted => 'Selesai';

  @override
  String get searchWordStudy => 'Belajar';

  @override
  String get meaningConsentTitle =>
      'Pencarian berdasarkan makna dengan layanan luar';

  @override
  String meaningConsentBody(String recipient, String country) {
    return 'Agar catatan bisa ditemukan berdasarkan maknanya, bukan hanya kata-katanya, LifeOS mengirim ke $recipient (negara pemrosesan: $country): teks catatan dan fakta yang tersimpan di memori yang boleh dibaca pencarian (hanya bidang yang Anda aktifkan), kata yang Anda cari, dan sebuah kode untuk akun Anda (bukan nama atau email Anda). Layanan itu mengubah teks menjadi angka lalu mengirimnya kembali. Tidak ada yang dikirim sebelum Anda setuju di sini.';
  }

  @override
  String get meaningConsentHealth =>
      'Teks ini bisa berisi informasi kesehatan. Dengan setuju, Anda memberi persetujuan tegas untuk pengiriman ini. Izin ini terpisah dari semua izin lain, dan menolak tidak mengubah apa pun selain ini.';

  @override
  String meaningConsentRetention(String recipient) {
    return '$recipient memakai teks hanya untuk membuat angka-angka ini, tidak untuk hal lain. Layanan itu tidak menyimpannya lebih lama dari yang dibutuhkan untuk menjawab dan menghapus semua yang disimpannya untuk akun Anda paling lambat 30 hari setelah Anda menarik izin. Di ponsel ini angka hanya disimpan selama aplikasi berjalan.';
  }

  @override
  String meaningConsentWithdrawNote(String recipient) {
    return 'Anda bisa menarik izin kapan saja. Pencarian lalu hanya memakai kata, angka di ponsel ini dihapus, dan $recipient diminta menghapus apa yang disimpannya untuk akun Anda.';
  }

  @override
  String get meaningConsentOn => 'Diizinkan';

  @override
  String get meaningConsentOff => 'Tidak diizinkan';

  @override
  String get meaningConsentGrant => 'Saya setuju';

  @override
  String get meaningConsentWithdraw => 'Tarik izin';

  @override
  String get meaningConsentFailed =>
      'Tidak bisa menyimpan. Pilihan Anda tetap seperti sebelumnya.';

  @override
  String meaningConsentForgetPending(String recipient) {
    return 'Izin ditarik. $recipient belum mengonfirmasi penghapusan; LifeOS meminta lagi setiap kali Anda membuka halaman ini.';
  }

  @override
  String correctionLearnAsk(String words, String value) {
    return 'Beri $value juga ke catatan lain dengan kata “$words”?';
  }

  @override
  String get correctionLearnOnce => 'Hanya kali ini';

  @override
  String get correctionLearnAlways => 'Selalu';

  @override
  String get correctionLearnPreviewTitle => 'Sebelum ada yang berubah';

  @override
  String get correctionLearnPreviewSub =>
      'Catatan tersimpan ini memiliki kata yang sama. Hapus centang pada yang ingin dibiarkan apa adanya. Setiap perubahan bisa dibatalkan satu per satu di riwayat.';

  @override
  String get correctionLearnPreviewNone =>
      'Tidak ada catatan tersimpan lain yang akan berubah. Aturan ini berlaku untuk yang Anda ceritakan mulai sekarang.';

  @override
  String correctionLearnNowNew(String from, String to) {
    return 'Sekarang: $from · baru: $to';
  }

  @override
  String correctionLearnConflict(String value) {
    return 'Aturan untuk kata yang sama sudah memberi $value. Tarik dulu aturan itu.';
  }

  @override
  String get correctionLearnTakeBackOld => 'Tarik aturan itu';

  @override
  String get correctionLearnApply => 'Simpan aturan';

  @override
  String correctionLearnKept(int changed, int left) {
    return 'Aturan disimpan. Diubah: $changed · dibiarkan apa adanya: $left';
  }

  @override
  String get correctionLearnNotKept =>
      'Aturan tidak disimpan. Tidak ada yang diubah.';

  @override
  String get correctionRulesTitle => 'Dipelajari dari koreksi Anda';

  @override
  String get correctionRulesEmpty =>
      'Belum ada aturan. Setelah koreksi, Anda bisa memilih “Selalu”.';

  @override
  String correctionRulesRule(String words, String value) {
    return '“$words”: $value';
  }

  @override
  String get correctionRulesWithdrawn => 'Ditarik kembali';

  @override
  String get correctionRulesWithdraw => 'Tarik kembali';

  @override
  String get correctionRulesWithdrawAsk =>
      'Tarik aturan ini? Mulai sekarang aturan ini tidak mengubah apa pun.';

  @override
  String get correctionRulesWithdrawUndo => 'Tarik dan batalkan perubahannya';

  @override
  String get correctionRulesWithdrawKeep => 'Tarik, biarkan perubahannya';

  @override
  String get correctionRulesErase => 'Hapus';

  @override
  String get correctionRulesEraseAsk =>
      'Hapus aturan ini dari ponsel? Yang sudah diubahnya tetap apa adanya.';

  @override
  String correctionRulesLeft(int count) {
    return 'Diubah lagi sejak itu, dibiarkan apa adanya: $count';
  }

  @override
  String get correctionLearnWords =>
      'Aturan berlaku untuk catatan dengan semua kata ini (ketuk satu untuk mengecualikannya):';

  @override
  String get countryNameAT => 'Austria';

  @override
  String get countryNameBE => 'Belgia';

  @override
  String get countryNameBG => 'Bulgaria';

  @override
  String get countryNameHR => 'Kroasia';

  @override
  String get countryNameCY => 'Siprus';

  @override
  String get countryNameCZ => 'Ceko';

  @override
  String get countryNameDK => 'Denmark';

  @override
  String get countryNameEE => 'Estonia';

  @override
  String get countryNameFI => 'Finlandia';

  @override
  String get countryNameFR => 'Prancis';

  @override
  String get countryNameDE => 'Jerman';

  @override
  String get countryNameGR => 'Yunani';

  @override
  String get countryNameHU => 'Hungaria';

  @override
  String get countryNameIE => 'Irlandia';

  @override
  String get countryNameIT => 'Italia';

  @override
  String get countryNameLV => 'Latvia';

  @override
  String get countryNameLT => 'Lituania';

  @override
  String get countryNameLU => 'Luksemburg';

  @override
  String get countryNameMT => 'Malta';

  @override
  String get countryNameNL => 'Belanda';

  @override
  String get countryNamePL => 'Polandia';

  @override
  String get countryNamePT => 'Portugal';

  @override
  String get countryNameRO => 'Rumania';

  @override
  String get countryNameSK => 'Slovakia';

  @override
  String get countryNameSI => 'Slovenia';

  @override
  String get countryNameES => 'Spanyol';

  @override
  String get countryNameSE => 'Swedia';

  @override
  String get countryNameUS => 'Amerika Serikat';

  @override
  String get countryNameGB => 'Inggris Raya';

  @override
  String get countryNameBR => 'Brasil';

  @override
  String get countryNameJP => 'Jepang';

  @override
  String get countryNameKR => 'Korea Selatan';

  @override
  String get countryNameTR => 'Turki';

  @override
  String get healthReadTypes => 'Yang dibaca';

  @override
  String get healthTypeSleep => 'Tidur';

  @override
  String get healthTypeWorkout => 'Latihan';

  @override
  String get healthTypeSteps => 'Langkah';

  @override
  String healthReadPeriod(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count hari terakhir',
      one: '$count hari terakhir',
    );
    return '$_temp0';
  }

  @override
  String healthReadSummary(String what, String period) {
    return 'Akan dibaca: $what, $period.';
  }

  @override
  String get healthReadNothing => 'Pilih setidaknya satu jenis.';

  @override
  String get healthPausedNote =>
      'Dijeda: tidak ada yang dibaca sampai Anda memilih Baca sekarang.';

  @override
  String get healthReadCancelled =>
      'Pembacaan dibatalkan. Tidak ada yang disimpan darinya.';

  @override
  String get healthForgetTitle => 'Lupakan sumber ini?';

  @override
  String get healthForgetStays => 'Tetap: catatan yang sudah Anda simpan.';

  @override
  String get healthForgetGoes =>
      'Hilang: koneksi, tandanya, pilihan jenis dan periode, serta yang dibaca layar ini tetapi belum disimpan.';

  @override
  String get healthForgetSystem =>
      'Akses yang Anda berikan di sistem hanya bisa dicabut di pengaturan sistem.';

  @override
  String chatEntryFrom(String area) {
    return 'Dari $area';
  }

  @override
  String get chatEntryHide => 'Sembunyikan';

  @override
  String get chatEntryExampleHealth =>
      'Misalnya: tidur 7 jam, minum 2 liter air';

  @override
  String get chatEntryExampleFinance => 'Misalnya: habis 40 untuk makan siang';

  @override
  String get chatEntryExampleEducation =>
      'Misalnya: belajar bahasa Inggris 30 menit';

  @override
  String get chatEntryExampleLife =>
      'Misalnya: lari pagi, telepon ibu hari Jumat';

  @override
  String get chatEntryExampleVehicle =>
      'Misalnya: servis mobil hari ini di 45.000 km';

  @override
  String get rk1WroteDown => 'Saya sudah mencatatnya';

  @override
  String get rk1Field => 'Kode pemulihan';

  @override
  String get rk1Check => 'Periksa kode';

  @override
  String get rk1ShowAgain => 'Tampilkan kode lagi';

  @override
  String get rk1Hidden =>
      'Kode disembunyikan selama LifeOS berjalan di latar belakang.';

  @override
  String get rk1NotWritten =>
      'Kode baru tidak tersimpan. Coba lagi; sampai kode itu tersimpan, simpan kode apa pun yang Anda miliki sebelumnya.';

  @override
  String get syncKeysRowTitle => 'Kunci sinkronisasi terenkripsi';

  @override
  String get syncKeysRowSub => 'Kode pemulihan, ponsel Anda, jalan kembali';

  @override
  String get syncKeysTitle => 'Sinkronisasi terenkripsi';

  @override
  String get syncKeysSignedOut =>
      'Sinkronisasi terenkripsi belum aktif untuk akun ini di ponsel ini.';

  @override
  String get syncKeysStartRowSub =>
      'Belum aktif di ponsel ini. Anda memulainya di sini';

  @override
  String get syncKeysStartsWithCode =>
      'Sinkronisasi terenkripsi belum aktif di ponsel ini. Sinkronisasi dimulai sendiri di sini segera setelah Anda membuat kode pemulihan. Data yang disinkronkan keluar dari ponsel ini dalam keadaan terenkripsi.';

  @override
  String get syncKeysStartsWithPairing =>
      'Sinkronisasi terenkripsi belum aktif di ponsel ini. Sinkronisasi dimulai sendiri di sini segera setelah ponsel ini disetujui atau kode pemulihan Anda membuka data Anda.';

  @override
  String get syncKeysSignInAgain =>
      'Demi keamanan Anda, masuk lagi ke akun Anda, lalu coba sekali lagi.';

  @override
  String get syncKeysFailed =>
      'Itu tidak berhasil. Periksa koneksi Anda lalu coba lagi.';

  @override
  String get syncKeysTryAgain => 'Coba lagi';

  @override
  String get syncKeysCancel => 'Batal';

  @override
  String get syncKeysCodeNoMatch =>
      'Kode ini tidak membuka data tersinkron akun ini. Periksa lalu coba lagi.';

  @override
  String get syncKeysSignInNeeded =>
      'Di ponsel baru, Anda masuk dulu ke akun ini, lalu memasukkan kode. Kode saja tidak cukup.';

  @override
  String get syncKeysSignInApple =>
      'Akun ini tidak punya kata sandi: akun ini masuk dengan Apple. Di ponsel baru, Anda masuk dulu dengan akun Apple yang sama, lalu memasukkan kode.';

  @override
  String get syncKeysSignInGoogle =>
      'Akun ini tidak punya kata sandi: akun ini masuk dengan Google. Di ponsel baru, Anda masuk dulu dengan akun Google yang sama, lalu memasukkan kode.';

  @override
  String syncKeysStartedOver(String date) {
    return 'Sinkronisasi terenkripsi Anda dimulai dari awal pada $date. Apa yang disinkronkan sebelum itu tidak terbuka di ponsel yang disiapkan sejak saat itu.';
  }

  @override
  String get syncKeysOwed =>
      'Kunci Anda berubah. Buat kode pemulihan baru sekarang, agar Anda selalu bisa kembali ke data Anda.';

  @override
  String get syncKeysNoCode =>
      'Anda belum punya kode pemulihan. Buat sekarang, agar Anda bisa membuka data Anda di ponsel baru.';

  @override
  String get syncKeysReady =>
      'Ponsel ini menyinkronkan secara terenkripsi. Hanya ponsel Anda, atau kode pemulihan Anda bersama akun Anda, yang dapat membuka data Anda.';

  @override
  String get syncKeysNewCode => 'Buat kode pemulihan baru';

  @override
  String get syncKeysAddPhone => 'Tambahkan ponsel';

  @override
  String get syncKeysCodeSeen => 'Seseorang mungkin telah melihat kode saya';

  @override
  String get syncKeysRemoveOthers => 'Keluarkan semua ponsel lain';

  @override
  String get syncKeysRemoveOthersBody =>
      'Semua ponsel Anda yang lain berhenti menyinkronkan dan tidak dapat membaca apa yang Anda tambahkan mulai sekarang. Apa yang sudah ada di ponsel itu tetap di sana. Anda mungkin diminta masuk lagi, dan setelah itu Anda membuat kode pemulihan baru.';

  @override
  String get syncKeysRemoveOthersYes => 'Keluarkan';

  @override
  String get syncKeysOlderStays =>
      'Apa yang disinkronkan sebelum langkah ini masih terbuka di ponsel Anda yang memilikinya, dan dengan kode pemulihan baru Anda.';

  @override
  String get syncKeysPairThis => 'Setujui ponsel ini di ponsel saya yang lain';

  @override
  String get syncKeysEnterCode => 'Masukkan kode pemulihan';

  @override
  String get syncKeysEnterCodeBody =>
      'Ketik kode pemulihan yang Anda catat. Kode diperiksa sebelum apa pun disimpan di ponsel ini.';

  @override
  String get syncKeysOpen => 'Buka data saya';

  @override
  String get syncKeysOpened =>
      'Data tersinkron Anda terbuka lagi di ponsel ini.';

  @override
  String get syncKeysOpenedOlder =>
      'Kode Anda membuka sebagian data Anda: apa yang disinkronkan sebelum kunci Anda berubah setelah kode ini dibuat. Untuk sisanya, setujui ponsel ini di ponsel Anda yang lain. Jika tidak ada, kembali untuk cara lainnya.';

  @override
  String get syncKeysTakeBack => 'Ambil kembali akun saya';

  @override
  String get syncKeysTakeBackBody =>
      'Ponsel ini menyimpan kunci Anda dari sebelum dimulai dari awal. Mengambil kembali akun menjadikannya kunci akun Anda lagi. Semua ponsel Anda yang lain berhenti menyinkronkan sampai Anda menyetujuinya lagi, dan apa yang disinkronkan sejak itu oleh ponsel yang disiapkan setelah dimulai dari awal tidak terbuka di sini. Anda mungkin diminta masuk lagi, dan setelah itu Anda membuat kode pemulihan baru.';

  @override
  String get syncKeysTakeBackNo =>
      'Ponsel ini tidak dapat mengambil kembali akun Anda. Gunakan ponsel Anda yang lain yang sebelumnya menyinkronkan, atau kode pemulihan Anda.';

  @override
  String get syncKeysStartOver => 'Mulai dari awal';

  @override
  String get syncKeysStartOverFirst =>
      'Apakah Anda masih punya kode pemulihan, atau ponsel lain dengan data Anda? Coba itu dulu; mungkin itu dapat membuka data Anda tanpa memulai dari awal.';

  @override
  String get syncKeysStartOverBody =>
      'Jika Anda memulai dari awal, semua yang sudah disinkronkan tetap terkunci: tidak dapat dibuka di ponsel ini, dan tidak seorang pun dapat membukanya untuk Anda, termasuk kami. Data di ponsel ini tetap ada. Ponsel Anda yang lain berhenti menyinkronkan sampai Anda menyetujuinya lagi.';

  @override
  String get syncKeysStartOverAgree =>
      'Saya mengerti bahwa data tersinkron saya dari sebelumnya tidak dapat dibuka di sini.';

  @override
  String get syncKeysStartedOverDone =>
      'Sinkronisasi dimulai dari awal. Buat kode pemulihan baru sekarang.';

  @override
  String get syncKeysSetAside => 'Gunakan kunci akun saya';

  @override
  String get syncKeysSetAsideBody =>
      'Kunci ponsel ini disisihkan, tidak dihapus. Lalu setujui ponsel ini di ponsel Anda yang lain, atau masukkan kode pemulihan Anda.';

  @override
  String get syncKeysPairWaiting =>
      'Di ponsel yang sudah menyinkronkan, buka Pengaturan, Kunci sinkronisasi terenkripsi, Tambahkan ponsel. Biarkan layar ini tetap terbuka.';

  @override
  String get syncKeysPairCompare =>
      'Ponsel Anda yang lain sekarang menampilkan kode. Jawab ya di sana hanya jika kodenya sama dengan yang ini:';

  @override
  String get syncKeysPaired =>
      'Ponsel ini sekarang membuka data tersinkron Anda.';

  @override
  String get syncKeysAddWaiting =>
      'Menunggu ponsel baru. Biarkan layar ini tetap terbuka.';

  @override
  String get syncKeysAddNone =>
      'Saat ini tidak ada ponsel yang meminta. Di ponsel baru, masuk lalu pilih “Setujui ponsel ini di ponsel saya yang lain”.';

  @override
  String get syncKeysAddWho =>
      'Ponsel-ponsel ini meminta untuk membuka data tersinkron Anda. Pilih salah satu hanya jika Anda sendiri yang memintanya barusan, di ponsel yang sedang Anda pegang:';

  @override
  String get syncKeysLookAgain => 'Periksa lagi';

  @override
  String get syncKeysSameCode => 'Kode sama, tambahkan ponsel ini';

  @override
  String get syncKeysNotSame => 'Kodenya berbeda';

  @override
  String get syncKeysAdded =>
      'Ponsel baru telah ditambahkan. Ponsel itu menyinkronkan mulai sekarang.';

  @override
  String syncKeysCompareBody(String code, String device) {
    return '“$device” meminta untuk membuka data tersinkron Anda. Jawab ya hanya jika Anda sendiri yang memintanya barusan, di ponsel yang sedang Anda pegang, dan ponsel itu menampilkan kode yang sama: $code';
  }

  @override
  String get syncKeysNotYouPassword =>
      'Jika itu bukan Anda, ubah kata sandi Anda dan jangan setujui ponsel yang tidak Anda kenal.';

  @override
  String get syncKeysNotYouApple =>
      'Jika itu bukan Anda, amankan akun Apple Anda, misalnya dengan kata sandi baru di sana, dan jangan setujui ponsel yang tidak Anda kenal.';

  @override
  String get syncKeysNotYouGoogle =>
      'Jika itu bukan Anda, amankan akun Google Anda, misalnya dengan kata sandi baru di sana, dan jangan setujui ponsel yang tidak Anda kenal.';

  @override
  String get syncKeysNotYouOther =>
      'Jika itu bukan Anda, amankan cara Anda masuk dan jangan setujui ponsel yang tidak Anda kenal.';

  @override
  String get syncKeysStartOverNotNeeded =>
      'Ponsel ini sudah membuka data tersinkron Anda. Tidak ada yang perlu dimulai dari awal.';

  @override
  String get syncKeysStartOverNothing =>
      'Belum ada sinkronisasi terenkripsi yang bisa dimulai dari awal.';

  @override
  String get syncKeysStartOverRaced =>
      'Ponsel lain mengubah kunci Anda pada saat yang sama. Tidak ada yang diubah di sini. Kembali lalu periksa lagi.';

  @override
  String get syncKeysStartOverOlderBody =>
      'Ponsel ini masih membuka apa yang disinkronkan selama ponsel ini digunakan. Jika Anda memulai dari awal, apa yang disinkronkan ponsel Anda yang lain setelah ponsel ini berhenti menyinkronkan tetap terkunci: tidak dapat dibuka di ponsel ini, dan tidak seorang pun dapat membukanya untuk Anda, termasuk kami. Ponsel Anda yang lain berhenti menyinkronkan sampai Anda menyetujuinya lagi.';

  @override
  String get syncKeysStartOverOlderAgree =>
      'Saya mengerti bahwa data yang disinkronkan kemudian oleh ponsel saya yang lain tidak dapat dibuka di sini.';

  @override
  String get syncKeysPairDiffer =>
      'Jika kodenya tidak sama, jangan setujui apa pun di ponsel lain dan mulai lagi di sini.';

  @override
  String get syncKeysStartAgain => 'Mulai lagi';

  @override
  String get syncKeysNotSameNext =>
      'Di ponsel baru, ketuk “Mulai lagi”, lalu pilih ponsel itu di sini sekali lagi.';

  @override
  String get syncKeysChanged =>
      'Akun Anda atau ponsel ini berubah sementara itu. Periksa lagi sebelum mencoba sekali lagi.';

  @override
  String get searchClearTooltip => 'Hapus pencarian';

  @override
  String get zReportPhotoRemove => 'Hapus foto';

  @override
  String get healthReadNoneHere =>
      'Ponsel ini tidak dapat memberikan satu pun jenis kesehatan ini.';

  @override
  String get startSimpleIntro =>
      'Mulailah dengan menceritakan hari Anda di obrolan. Lebih banyak akan muncul di sini seiring Anda memakai aplikasi.';

  @override
  String startHiddenAreas(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count bidang lagi akan muncul di sini saat Anda memakainya',
      one: '1 bidang lagi akan muncul di sini saat Anda memakainya',
    );
    return '$_temp0';
  }

  @override
  String get startShowFormer => 'Tampilkan layar awal lengkap';

  @override
  String get startShowSimple => 'Gunakan layar awal yang lebih sederhana';

  @override
  String get correctionValueGone => 'catatan yang sudah tidak ada';

  @override
  String get ritualTitleMorning => 'Pagi Anda';

  @override
  String get ritualTitleEvening => 'Malam Anda';

  @override
  String get ritualCardStart =>
      'Beberapa pertanyaan singkat, satu untuk tiap bidang yang Anda pakai.';

  @override
  String get ritualCardContinue => 'Lanjutkan dari tempat terakhir.';

  @override
  String get ritualQuestionSleep => 'Bagaimana tidur Anda?';

  @override
  String get ritualQuestionIntention =>
      'Apa yang paling penting bagi Anda hari ini?';

  @override
  String get ritualQuestionMood => 'Bagaimana perasaan Anda malam ini?';

  @override
  String get ritualQuestionSpend => 'Ada pengeluaran atau pembayaran?';

  @override
  String get ritualQuestionLearn =>
      'Ada yang Anda pelajari atau ingin Anda pelajari?';

  @override
  String get ritualQuestionDone => 'Apa yang Anda selesaikan hari ini?';

  @override
  String get ritualQuestionVehicle =>
      'Ada sesuatu tentang kendaraan Anda, seperti bahan bakar atau servis?';

  @override
  String get ritualQuestionOpen => 'Ada yang ingin dicatat?';

  @override
  String ritualStep(int current, int total) {
    return 'Pertanyaan $current dari $total';
  }

  @override
  String get ritualAnswerHint => 'Jawaban Anda';

  @override
  String get ritualSend => 'Kirim';

  @override
  String get ritualSkip => 'Lewati';

  @override
  String get ritualNotToday => 'Tidak hari ini';

  @override
  String get ritualDoneMorning => 'Itu saja untuk pagi ini.';

  @override
  String get ritualDoneEvening => 'Itu saja untuk malam ini.';

  @override
  String get ritualNothingTaken =>
      'Tidak ada yang perlu disimpan di sini. Anda bisa menceritakannya di obrolan kapan saja.';

  @override
  String get ritualSettled => 'Untuk sekarang tidak ada lagi yang ditanyakan.';

  @override
  String get ritualSkipped => 'Baik. Sampai lain kali.';

  @override
  String get ritualIsOff => 'Pertanyaan pagi dan malam dimatikan.';

  @override
  String get ritualEnded =>
      'Ritual ini dibuka beberapa waktu lalu, jadi tidak menerima jawaban lagi.';

  @override
  String get ritualOtherAccount =>
      'Sekarang akun lain yang masuk, jadi tidak ada yang disimpan di sini.';

  @override
  String ritualDayNote(String day) {
    return 'Jawaban ini masuk ke $day.';
  }

  @override
  String get ritualTurnOff => 'Matikan';

  @override
  String get ritualTurnOn => 'Nyalakan';

  @override
  String get ritualOffSaid =>
      'Pertanyaan pagi dan malam dimatikan. Anda bisa menyalakannya di Pengaturan.';

  @override
  String get ritualChoiceNotKept =>
      'Pilihan itu tidak dapat disimpan. Silakan coba lagi.';

  @override
  String get ritualBackToToday => 'Kembali ke Hari ini';

  @override
  String get ritualSettingsTitle => 'Pertanyaan pagi dan malam';

  @override
  String get ritualSettingsSub =>
      'Beberapa pertanyaan singkat di Hari ini, pagi dan malam. Melewatinya selalu boleh.';

  @override
  String get settingsNoticesTitle => 'Notifikasi';

  @override
  String get settingsNoticesSub =>
      'Pengingat yang Anda atur datang pada waktunya. Atas inisiatif sendiri, LifeOS menulis paling banyak tiga kali seminggu dan tidak pada malam hari. Nonaktif: tidak ada yang datang.';

  @override
  String get settingsNoticesBlocked =>
      'Ponsel Anda tidak mengizinkan notifikasi dari LifeOS. Anda bisa mengubahnya di pengaturan ponsel.';

  @override
  String get startShowRiver => 'Tampilkan alur hari';

  @override
  String get healthNeedsSignIn =>
      'Masuk dulu. Izin untuk data kesehatan terikat pada akun Anda; tanpa akun, tidak ada yang diminta atau dibaca.';

  @override
  String healthNeedsPermission(String source) {
    return 'Izinkan dulu data kesehatan di LifeOS. Setelah itu $source menanyakan apa yang boleh dibaca.';
  }

  @override
  String healthStoreNotHere(String source) {
    return '$source tidak berfungsi di ponsel ini. Anda tetap bisa menceritakan tidur dan latihan Anda kepada LifeOS.';
  }

  @override
  String healthStoreNeedsUpdate(String source) {
    return '$source belum terpasang atau perlu diperbarui. Lakukan itu dulu, lalu coba lagi.';
  }

  @override
  String get healthStoreGet => 'Buka toko aplikasi';

  @override
  String healthSheetFailed(String source) {
    return 'Layar izin $source tidak terbuka. Tidak ada yang dibaca.';
  }

  @override
  String get importPickerFailed =>
      'Jendela file atau filenya tidak dapat dibuka. Tidak ada yang diubah. Coba lagi atau pilih file lain.';

  @override
  String get confirmSwitchTitle => 'Tanya sebelum menyimpan';

  @override
  String get confirmSwitchSub =>
      'Jika mati, pengeluaran baru yang jelas yang kamu tulis di chat langsung disimpan, ditandai “Disimpan tanpa bertanya”, dan bisa diurungkan. Hal lainnya tetap ditanyakan.';

  @override
  String get confirmSwitchCardOff =>
      'Simpan pengeluaran yang jelas tanpa bertanya';

  @override
  String get confirmSwitchCardOn => 'Tanya lagi sebelum menyimpan';

  @override
  String get confirmSwitchSaidOff =>
      'Mulai sekarang aku menyimpan pengeluaran baru yang jelas tanpa bertanya. Kamu bisa mengurungkannya, dan hal lainnya tetap kutanyakan. Untuk mengembalikannya, tulis “tanya sebelum menyimpan”.';

  @override
  String get confirmSwitchSaidOn => 'Aku bertanya sebelum menyimpan.';

  @override
  String get openChoiceTitle => 'Ada pilihan yang menunggu';

  @override
  String openChoiceLastCommon(String value) {
    return 'Nilai bersama terakhir: $value';
  }

  @override
  String get openChoiceNoCommon => 'Belum ada nilai bersama';

  @override
  String get openChoiceKeepBoth => 'Simpan keduanya';

  @override
  String openChoiceTotalUses(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count',
      one: '$count',
    );
    return 'Pilihan menunggu pada $_temp0 catatan; total memakai nilai bersama terakhir';
  }

  @override
  String openChoiceTotalWithout(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count',
      one: '$count',
    );
    return '$_temp0 catatan tidak masuk total: tidak ada nilai bersama';
  }

  @override
  String get recordFieldDirection => 'Arah';

  @override
  String get recordFieldTxType => 'Jenis transaksi';

  @override
  String get recordFieldAvgPrice => 'Harga rata-rata';

  @override
  String get recordFieldOdometerKm => 'Odometer (km)';

  @override
  String get recordFieldEnergyKwh => 'Energi (kWh)';

  @override
  String get recordFieldSets => 'Set';

  @override
  String get recordFieldReps => 'Repetisi';

  @override
  String get recordFieldAvgHeartRate => 'Detak jantung rata-rata';

  @override
  String get recordFieldMaxHeartRate => 'Detak jantung tertinggi';

  @override
  String get recordFieldHrZoneMinutes => 'Menit per zona detak jantung';

  @override
  String get recordFieldDistanceKm => 'Jarak (km)';

  @override
  String get recordFieldZoneMinutes => 'Menit per zona';

  @override
  String get recordFieldSodiumMg => 'Natrium (mg)';

  @override
  String get recordFieldPotassiumMg => 'Kalium (mg)';

  @override
  String get recordFieldMagnesiumMg => 'Magnesium (mg)';

  @override
  String get recordFieldOmega3G => 'Omega-3 (g)';

  @override
  String get recordFieldIronMg => 'Zat besi (mg)';

  @override
  String get recordFieldVitB12Mcg => 'Vitamin B12 (µg)';

  @override
  String get recordFieldVitDIu => 'Vitamin D (IU)';

  @override
  String get recordFieldZincMg => 'Seng (mg)';

  @override
  String get recordFieldGlycemicLoad => 'Beban glikemik';

  @override
  String get recordFieldPortionGrams => 'Porsi (g)';

  @override
  String get recordFieldLeftArmCm => 'Lengan kiri (cm)';

  @override
  String get recordFieldRightArmCm => 'Lengan kanan (cm)';

  @override
  String get recordFieldLeftThighCm => 'Paha kiri (cm)';

  @override
  String get recordFieldRightThighCm => 'Paha kanan (cm)';

  @override
  String get recordFieldLeftCalfCm => 'Betis kiri (cm)';

  @override
  String get recordFieldRightCalfCm => 'Betis kanan (cm)';

  @override
  String get recordFieldShouldersCm => 'Bahu (cm)';

  @override
  String get recordFieldLabName => 'Laboratorium';

  @override
  String get recordFieldBurnoutScore => 'Skor burnout';

  @override
  String get recordFieldMentalClarity => 'Kejernihan pikiran';

  @override
  String get recordFieldDeepWorkHours => 'Kerja mendalam (jam)';

  @override
  String get recordFieldBreathworkMinutes => 'Latihan napas (mnt)';

  @override
  String get recordFieldIntakeTiming => 'Waktu minum';

  @override
  String get recordFieldScheduledTimes => 'Jam terjadwal';

  @override
  String get recordFieldIsCyclic => 'Diminum bersiklus';

  @override
  String get recordFieldCycleDaysOn => 'Hari minum';

  @override
  String get recordFieldCycleDaysOff => 'Hari jeda';

  @override
  String get recordFieldScheduledTime => 'Waktu terjadwal';

  @override
  String get recordFieldIsTaken => 'Sudah diminum';

  @override
  String get recordFieldCompletedDaysJson => 'Hari selesai';

  @override
  String get recordFieldScore => 'Skor';
}
