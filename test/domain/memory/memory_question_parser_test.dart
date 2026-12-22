// LIFE-P0-05 — soru ayrıştırıcı: TR+EN, deterministik, anlaşılmazsa null.
import 'package:flutter_test/flutter_test.dart';

import 'package:lifeos/domain/memory/memory_query.dart';
import 'package:lifeos/domain/memory/memory_question_parser.dart';

final _now = DateTime(2026, 11, 8, 10);

MemoryQuery? _p(String q) => MemoryQuestionParser.parse(q, _now);

void main() {
  group('konu', () {
    test('fatura/bill/invoice', () {
      expect(_p('faturalarım')!.topic, MemoryTopic.bill);
      expect(_p('my bills')!.topic, MemoryTopic.bill);
      expect(_p('Invoices')!.topic, MemoryTopic.bill);
    });
    test('randevu/appointment/meeting', () {
      expect(_p('randevularım')!.topic, MemoryTopic.appointment);
      expect(_p('appointments')!.topic, MemoryTopic.appointment);
      expect(_p('meetings')!.topic, MemoryTopic.appointment);
    });
    test('garanti/warranty/cihaz garantisi', () {
      expect(_p('garantilerim')!.topic, MemoryTopic.warranty);
      expect(_p('cihaz garantisi')!.topic, MemoryTopic.warranty);
      expect(_p('warranties')!.topic, MemoryTopic.warranty);
    });
    test('iki konu birden belirsiz: null', () {
      expect(_p('fatura ve randevu'), isNull);
    });
    test('finans/sağlık tanınır ama desteklenmez', () {
      expect(_p('geçen ay ne kadar harcadım')!.topic, MemoryTopic.finance);
      expect(_p('faturalara ne kadar ödedim')!.topic, MemoryTopic.finance);
      expect(_p('how many steps today')!.topic, MemoryTopic.health);
      expect(_p('bu hafta uykum nasıldı')!.topic, MemoryTopic.health);
    });
  });

  group('dönem', () {
    test('TR', () {
      expect(
        _p('geçen ay faturalarım')!.period.kind,
        MemoryPeriodKind.lastMonth,
      );
      expect(_p('bu ay faturalarım')!.period.kind, MemoryPeriodKind.thisMonth);
      expect(_p('bu hafta randevum')!.period.kind, MemoryPeriodKind.thisWeek);
      expect(
        _p('geçen hafta randevum')!.period.kind,
        MemoryPeriodKind.lastWeek,
      );
      expect(_p('yarın randevum')!.period.kind, MemoryPeriodKind.tomorrow);
      expect(_p('bugün faturam')!.period.kind, MemoryPeriodKind.today);
      expect(_p('yaklaşan garantiler')!.period.kind, MemoryPeriodKind.upcoming);
      expect(_p('gelecek randevular')!.period.kind, MemoryPeriodKind.upcoming);
      expect(
        _p('önümüzdeki 10 gün faturalar')!.period,
        const MemoryPeriod(MemoryPeriodKind.nextDays, 10),
      );
      expect(
        _p('son 7 gün faturalar')!.period,
        const MemoryPeriod(MemoryPeriodKind.lastDays, 7),
      );
    });
    test('EN', () {
      expect(_p('bills last month')!.period.kind, MemoryPeriodKind.lastMonth);
      expect(_p('bills this month')!.period.kind, MemoryPeriodKind.thisMonth);
      expect(
        _p('appointments this week')!.period.kind,
        MemoryPeriodKind.thisWeek,
      );
      expect(
        _p('appointments tomorrow')!.period.kind,
        MemoryPeriodKind.tomorrow,
      );
      expect(_p('bills today')!.period.kind, MemoryPeriodKind.today);
      expect(_p('upcoming warranties')!.period.kind, MemoryPeriodKind.upcoming);
      expect(
        _p('bills in the next 5 days')!.period,
        const MemoryPeriod(MemoryPeriodKind.nextDays, 5),
      );
      expect(
        _p('bills in the last 30 days')!.period,
        const MemoryPeriod(MemoryPeriodKind.lastDays, 30),
      );
    });
    test('dönem yoksa all', () {
      expect(_p('faturalarım')!.period, MemoryPeriod.all);
    });
    test(
      'desteklenmeyen/çelişen dönem ve aşırı N: null (yanlış aralık yok)',
      () {
        expect(_p('gelecek ay faturalarım'), isNull);
        expect(_p('next month bills'), isNull);
        expect(_p('bu yıl faturalar'), isNull);
        expect(_p('bugün ve yarın randevu'), isNull);
        expect(_p('son 0 gün faturalar'), isNull);
        expect(_p('son 9999 gün faturalar'), isNull);
      },
    );
  });

  group('niyet', () {
    test('liste / varlık / sayım', () {
      expect(_p('faturalarım')!.intent, MemoryIntent.list);
      expect(_p('faturam var mı')!.intent, MemoryIntent.exists);
      expect(_p('is there a bill')!.intent, MemoryIntent.exists);
      expect(_p('any appointments')!.intent, MemoryIntent.exists);
      expect(_p('kaç faturam var')!.intent, MemoryIntent.count);
      expect(_p('how many bills')!.intent, MemoryIntent.count);
    });
  });

  group('normalleştirme', () {
    test('İ/I, büyük harf, noktalama, çok boşluk', () {
      expect(
        _p('GEÇEN   AY,,, FATURALARIM???')!.period.kind,
        MemoryPeriodKind.lastMonth,
      );
      expect(_p('İNTERNET FATURAM VAR MI')!.intent, MemoryIntent.exists);
      expect(
        _p('gecen ay faturalarim')!.period.kind,
        MemoryPeriodKind.lastMonth,
      );
      expect(
        MemoryQuestionParser.normalize('IĞDIR İSTANBUL ışık'),
        'igdir istanbul isik',
      );
    });
  });

  group('anlaşılmayan', () {
    test('boş, alakasız, çok uzun: null', () {
      expect(_p(''), isNull);
      expect(_p('   ?? '), isNull);
      expect(_p('hava nasıl'), isNull);
      expect(_p('a' * 300), isNull);
    });
  });

  group('yanlış aralık yok (reviewer bulguları)', () {
    test('desteklenmeyen değiştirici+birim kalıpları: null', () {
      for (final q in [
        'önümüzdeki ay faturalarım',
        'sonraki hafta randevum',
        'gelecek yıl garanti',
        'next year bills',
        'next 2 weeks appointments',
        'son 2 hafta randevular',
        'son 3 ay faturalar',
        'geçen sene faturalar',
        'önceki hafta randevum',
        'previous week appointments',
        '7 gün içinde faturam var mı',
        'son faturam',
        'last bill',
        'bills in the last 2 months',
        'dün randevum vardı mı',
      ]) {
        expect(_p(q), isNull, reason: q);
      }
    });

    test('bozuk N: null', () {
      for (final q in [
        'next 10000 days bills',
        'next 5.5 days bills',
        'next 1,000 days bills',
        'next -3 days bills',
        'önümüzdeki 0 gün faturalar',
        'next 2 weeks bills',
        'son 3 ay faturalar',
      ]) {
        expect(_p(q), isNull, reason: q);
      }
      expect(
        _p('next 365 days bills')!.period,
        const MemoryPeriod(MemoryPeriodKind.nextDays, 365),
      );
      expect(_p('next 366 days bills'), isNull);
    });

    test('soon/yakında/bitecek/yaklaşan → upcoming; biten/expired → null', () {
      for (final q in [
        'garantisi yakında biten cihaz var mı'.replaceAll('biten', 'bitecek'),
        'warranty ending soon',
        'yaklaşan garantiler',
        'garantisi bitecek cihazlar',
      ]) {
        expect(_p(q)!.period.kind, MemoryPeriodKind.upcoming, reason: q);
      }
      for (final q in [
        'garantisi biten cihaz var mı',
        'bitmiş garantiler',
        'süresi dolan garantiler',
        'expired warranties',
        'warranties that expired',
      ]) {
        expect(_p(q), isNull, reason: q);
      }
    });

    test('olumsuz ve ödeme-durumu soruları: null', () {
      for (final q in [
        'ödemediğim faturalar',
        'ödenmemiş faturalar',
        'faturamı ödemedim mi',
        'unpaid bills',
        'overdue bills',
        'randevum yok mu',
        "I don't have any appointments?",
        'bills I have not paid',
      ]) {
        expect(_p(q), isNull, reason: q);
      }
      // Olumlu "ödedim/paid" sorusu hâlâ fatura kaydı sorusu olarak çözülür.
      expect(_p('geçen ay ödediğim fatura var mı')!.topic, MemoryTopic.bill);
      expect(
        _p('Have I paid any bills last month?')!.intent,
        MemoryIntent.exists,
      );
    });

    test('yanlış pozitif sözcükler eşleşmez; ekli biçimler çalışır', () {
      expect(_p('billion dollar question'), isNull);
      expect(_p('billing address'), isNull);
      expect(_p('giderim'), isNull);
      expect(_p('eve gelirken faturalar')!.topic, MemoryTopic.bill);
      expect(_p('have it today bills')!.intent, MemoryIntent.list);
      expect(_p('kaçırdığım faturalar')!.intent, MemoryIntent.list);
      expect(_p('faturalarımı göster')!.topic, MemoryTopic.bill);
      expect(_p('randevum var mı')!.topic, MemoryTopic.appointment);
      expect(_p('garantisi yaklaşan cihazım')!.topic, MemoryTopic.warranty);
      expect(_p('bills')!.topic, MemoryTopic.bill);
    });
  });

  // YENI-70c: "yakında" sözcükleri 12 dilde. tr/en ile aynı sonuç: konu
  // garanti + dönem `upcoming`. Konu sözcüğü yalnız tr/en/de/fr/pt'de tanınır;
  // bu yüzden her dilin "yakında" sözcüğü İngilizce konu sözcüğüyle denenir.
  group('yakında sözcükleri (YENI-70c)', () {
    const soon = <String, List<String>>{
      'de': ['bald', 'demnächst', 'bevorstehende', 'anstehende'],
      'fr': ['bientôt', 'prochainement', 'à venir'],
      'es': ['pronto', 'próximamente', 'por vencer'],
      'pt': ['em breve', 'brevemente', 'a vencer', 'perto de vencer'],
      'it': ['presto', 'a breve', 'prossimamente', 'in scadenza'],
      'id': ['segera', 'akan datang', 'sebentar lagi'],
      'pl': ['wkrótce', 'niedługo', 'nadchodzące', 'zbliżające się'],
      'ja': ['もうすぐ', 'まもなく', '近日', '近日中', '間近'],
      'ko': ['곧', '임박한', '머지않아', '다가오는'],
      'zh': ['即将', '即將', '快要', '临近'],
      'hi': ['जल्द', 'जल्दी ही', 'शीघ्र', 'आने वाले'],
      'ar': ['قريبا', 'قريباً', 'وشيك', 'على وشك'],
    };
    soon.forEach((lang, words) {
      test(lang, () {
        for (final w in words) {
          final q = _p('warranty $w');
          expect(q, isNotNull, reason: '$lang "$w"');
          expect(q!.topic, MemoryTopic.warranty, reason: '$lang "$w"');
          expect(
            q.period.kind,
            MemoryPeriodKind.upcoming,
            reason: '$lang "$w"',
          );
          // Cümle sonunda/başında da aynı.
          expect(_p('$w warranty')!.period.kind, MemoryPeriodKind.upcoming);
        }
      });
    });

    test('tr ve en ile aynı sonuç', () {
      final tr = _p('yaklaşan garantiler')!;
      final en = _p('warranties soon')!;
      final de = _p('Garantie bald')!;
      expect(en, tr);
      expect(de, tr);
    });

    test('açık dönem yakında sözcüğünü yener (tr/en ile aynı)', () {
      expect(
        _p('warranty bald bu ay')!.period.kind,
        MemoryPeriodKind.thisMonth,
      );
      expect(
        _p('warranty 曲 bientôt bugün')!.period.kind,
        MemoryPeriodKind.today,
      );
    });

    test('sözcük yoksa dönem `all`', () {
      expect(_p('warranty')!.period, MemoryPeriod.all);
    });

    test('Latin: alt dize tetiklemez', () {
      for (final w in [
        'baldrian',
        'abald',
        'prontosoccorso',
        'prestos',
        'segerat',
        'wkrótcex',
        'bientôtx',
        'embreve',
        'xem breve',
      ]) {
        expect(_p('warranty $w')!.period, MemoryPeriod.all, reason: w);
      }
    });

    test('CJK: Han sözcüğü başka Han harfine bitişikse tetiklemez', () {
      expect(_p('warranty 最近日本')!.period, MemoryPeriod.all);
      expect(_p('warranty 近日本')!.period, MemoryPeriod.all);
      expect(_p('warranty 時間近く')!.period, MemoryPeriod.all);
      expect(_p('warranty 即使保修')!.period, MemoryPeriod.all);
      expect(_p('warranty 곧은 선')!.period, MemoryPeriod.all);
      expect(_p('warranty 곧바로')!.period, MemoryPeriod.all);
    });

    test('Devanagari/Arapça: sözcük sınırı', () {
      expect(_p('warranty जल्दबाजी')!.period, MemoryPeriod.all);
      expect(_p('warranty क जल्द')!.period.kind, MemoryPeriodKind.upcoming);
      expect(_p('warranty قريبتي')!.period, MemoryPeriod.all);
      expect(_p('warranty مقريبا')!.period, MemoryPeriod.all);
    });

    test('tr/en davranışı değişmedi', () {
      expect(_p('garanti')!.period, MemoryPeriod.all);
      expect(_p('warranty soon')!.period.kind, MemoryPeriodKind.upcoming);
    });
  });

  // YENI-70d: "garanti" konu sözcüğü kalan dillerde. Dönem sözcüğü olarak
  // İngilizce "soon" kullanılır; konu + `upcoming` beklenir.
  group('garanti konu sözcükleri (YENI-70d)', () {
    const topic = <String, List<String>>{
      'es': ['garantía', 'garantias', 'Garantías'],
      'it': ['garanzia', 'garanzie'],
      'id': ['garansi', 'garansinya'],
      'pl': ['gwarancja', 'gwarancję', 'gwarancji'],
      'ja': ['保証', '保証期間'],
      'ko': ['보증', '품질보증', '보증이', '워런티'],
      'zh': ['保修', '保固', '质保', '質保'],
      'hi': ['वारंटी', 'गारंटी'],
      'ar': ['ضمان', 'الضمان', 'ضمانه'],
    };
    topic.forEach((lang, words) {
      test(lang, () {
        for (final w in words) {
          final q = _p('$w soon');
          expect(q, isNotNull, reason: '$lang "$w"');
          expect(q!.topic, MemoryTopic.warranty, reason: '$lang "$w"');
          expect(q.period.kind, MemoryPeriodKind.upcoming, reason: w);
        }
      });
    });

    test('yalnız konu sözcüğü (boşluksuz yazılar): dönem `all`', () {
      for (final w in ['保証', '保修', '보증', 'वारंटी', 'ضمان']) {
        final q = _p(w);
        expect(q, isNotNull, reason: w);
        expect(q!.topic, MemoryTopic.warranty, reason: w);
        expect(q.period, MemoryPeriod.all, reason: w);
      }
    });

    test('tam örnek cümleler tr ile aynı konu + dönem', () {
      final tr = _p('yaklaşan garantiler')!;
      for (final s in [
        '¿Algún dispositivo cuya garantía vence pronto?',
        "C'è qualche dispositivo con la garanzia in scadenza?",
        'Ada perangkat yang garansinya segera berakhir?',
        'Czy jakieś urządzenie ma gwarancję, która wkrótce wygasa?',
        'もうすぐ保証が切れる機器はありますか？',
        '곧 보증 기간이 끝나는 기기가 있나요?',
        '有没有保修即将到期的设备？',
        'क्या कोई डिवाइस है जिसकी वारंटी जल्द खत्म हो रही है?',
        'هل هناك جهاز ينتهي ضمانه قريباً؟',
      ]) {
        final q = _p(s);
        expect(q?.topic, tr.topic, reason: s);
        expect(q?.period, tr.period, reason: s);
      }
    });

    test('Latin: alt dize konu sayılmaz', () {
      for (final w in ['xgarantía', 'sgarantia1x', 'agaransi', 'agwarancja']) {
        expect(_p('$w soon'), isNull, reason: w);
      }
    });

    test('Han/Hangul/Devanagari/Arapça: alt dize konu sayılmaz', () {
      for (final w in [
        '連帯保証',
        '保証人',
        '보증금',
        '보증인',
        '담보증',
        'अवारंटी',
        'مضمان',
        'اضمان',
      ]) {
        expect(_p('$w soon'), isNull, reason: w);
      }
    });

    test('olumsuz ve bitmiş garanti → null (tr/en ile aynı)', () {
      const bad = <String, List<String>>{
        'es': ['sin garantía', 'garantías vencidas', 'garantía venció'],
        'it': ['senza garanzia', 'garanzia scaduta'],
        'id': ['tanpa garansi', 'garansi sudah berakhir', 'garansi habis'],
        'pl': ['bez gwarancji', 'gwarancja wygasła'],
        'ja': ['保証がない機器', '保証が切れた機器'],
        'ko': ['보증이 없는 기기', '보증이 끝난 기기'],
        'zh': ['没有保修的设备', '保修已过期的设备'],
        'hi': ['बिना वारंटी के डिवाइस', 'वारंटी खत्म हो चुकी'],
        'ar': ['أجهزة بدون ضمان', 'ضمان منتهي'],
      };
      bad.forEach((lang, qs) {
        for (final q in qs) {
          expect(_p(q), isNull, reason: '$lang "$q"');
        }
      });
    });

    test('"yakında biter" olumsuz/bitmiş sayılmaz', () {
      for (final q in [
        'もうすぐ保証が切れる機器',
        '有没有保修即将到期的设备',
        'garantía por vencer',
        'garansi akan kedaluwarsa',
        'gwarancja wkrótce wygasa',
        '곧 보증이 끝나는 기기',
        'ضمان ينتهي قريبا',
      ]) {
        final r = _p(q);
        expect(r?.topic, MemoryTopic.warranty, reason: q);
        expect(r?.period.kind, MemoryPeriodKind.upcoming, reason: q);
      }
    });

    test('olumsuz ve bitmiş garanti → null (bitişik, ekli, diğer diller)', () {
      const bad = <String, List<String>>{
        'tr': [
          'garantisiz cihazlar',
          'garantisi olmayan cihazlar',
          'garantim yok',
          'garantisi doldu',
          'garantisi sona ermiş cihazlar',
          'süresi geçmiş garantiler',
        ],
        'en': [
          'devices without warranty',
          'out of warranty devices',
          "devices that aren't under warranty",
          'lapsed warranties',
        ],
        'de': [
          'Geräte ohne Garantie',
          'keine Garantie',
          'abgelaufene Garantie',
        ],
        'fr': ['sans garantie', 'garantie expirée', 'appareils hors garantie'],
        'pt': ['sem garantia', 'garantia venceu', 'garantias expiradas'],
        'es': ['fuera de garantía', 'garantía terminada'],
        'it': ['fuori garanzia', 'garanzie finite'],
        'id': ['garansi kadaluarsa', 'di luar garansi'],
        'pl': ['gwarancja skończyła się', 'gwarancja nieważna', 'po gwarancji'],
        'ja': ['保証が切れました', '保証が終わった機器', '保証 対象外'],
        'ko': ['보증없는 기기', '보증만료된 기기'],
        'zh': ['保修到期的设备', '已经脱保 保修', '保修已经到期'],
        'hi': ['वारंटी से बाहर', 'वारंटी समाप्त हुई'],
        'ar': ['الأجهزة المنتهية الضمان', 'خارج الضمان', 'الضمان المنتهي'],
      };
      bad.forEach((lang, qs) {
        for (final q in qs) {
          expect(_p(q), isNull, reason: '$lang "$q"');
        }
      });
    });

    test('olumsuzluk sözcüğü başka sözcüğün parçasıysa sayılmaz', () {
      for (final q in [
        'gwarancja niedługo wygasa', // nie + długo = yakında
        'ضمان لابتوب ينتهي قريبا', // لا + بتوب = dizüstü
        'ضمان بلايستيشن ينتهي قريبا',
        'もうすぐ保証が切れますか',
        'garantie expire bientôt',
        'Garantie läuft bald ab',
        'garantia a vencer',
        'garantisi yakında dolacak',
        'garantisi yakında sona erecek',
      ]) {
        final r = _p(q);
        expect(r?.topic, MemoryTopic.warranty, reason: q);
        expect(r?.period.kind, MemoryPeriodKind.upcoming, reason: q);
      }
    });

    test('inceleme: garantisi olmayan / bitmiş cümleler → null', () {
      for (final q in [
        'Garanti dışı cihazlarım hangileri?',
        'Garantisi bitenler hangileri?',
        'Garantisi kalmamış cihazlar',
        'Garantisi bulunmayan cihazlar',
        'Which warranties have run out?',
        'Quels appareils ne sont plus sous garantie ?',
        "Cet appareil n'est plus sous garantie ?",
        'garantie périmée',
        '¿Qué garantías ya caducaron?',
        '¿Qué garantías ya expiraron?',
        'Quais garantias já expiraram?',
        'Quais garantias já acabaram?',
        'Aparelhos fora do prazo de garantia',
        'Geräte außerhalb der Garantie',
        'Garantie vorbei',
        'Dispositivi privi di garanzia',
        'Urządzenia, którym minął okres gwarancji',
        'Urządzenia, którym upłynął okres gwarancji',
        'Urządzenia poza gwarancją',
        'gwarancja się zakończyła',
        'garansi laptop habis',
        'garansi sudah habis',
        '哪些设备保修期过了？',
        '哪些设备过了保修期？',
        '保修已经结束的设备',
        '保修过期的设备',
        '보증 기간이 지났나요?',
        '보증 기간이 지난 기기',
        '보증이 남지 않은 기기',
        '保証期間が満了した製品は？',
        'किन डिवाइस की वारंटी एक्सपायर हो गई है?',
        'ما عندها ضمان',
        '保証期間は終了しましたか？',
        '保証期間は過ぎましたか？',
        'My warranty is over',
        'geçersiz garantiler',
        '保修期满的设备',
        'Saya mau lihat garansi yang habis',
      ]) {
        expect(_p(q), isNull, reason: q);
      }
    });

    test('inceleme: olağan garanti soruları yanıtlanır', () {
      for (final q in [
        '哪些设备的保修快到期了？',
        '我的保修什么时候过期？',
        'Kapan garansi laptop saya habis?',
        'Garansi mana yang hampir habis?',
        '보증이 얼마 남지 않은 기기가 있나요?',
        '지난달에 산 노트북 보증',
        '保証期間が残り少ない機器は？',
        '保証期限がもうすぐ切れる機器は？',
        'もうすぐ保証が切れる機器はありませんか？',
        '¿Cuáles son mis garantías?',
        'When does my warranty terminate?',
        'When does my warranty run out?',
        'Which warranties run out soon?',
        'garansi yang mau habis',
        'Is my brake warranty still valid?',
        'non-stick pan warranty',
        'मेरी वॉरंटी',
        'أجهزة بضمان',
      ]) {
        expect(_p(q)?.topic, MemoryTopic.warranty, reason: q);
      }
    });

    test('garanti + tutar sorusu finans kalır', () {
      expect(
        _p('garantisi olmayan cihazlara ne kadar harcadım')?.topic,
        MemoryTopic.finance,
      );
    });

    test('garanti dışındaki konularda yeni kural uygulanmaz', () {
      expect(_p('bills without a date')?.topic, MemoryTopic.bill);
      expect(_p('sans bills')?.topic, MemoryTopic.bill);
    });

    test('tr/en davranışı değişmedi', () {
      expect(_p('garanti')!.topic, MemoryTopic.warranty);
      expect(_p('warranty soon')!.period.kind, MemoryPeriodKind.upcoming);
      expect(_p('xyz'), isNull);
      expect(_p('これは'), isNull);
    });
  });

  test('deterministik: aynı girdi aynı sorgu', () {
    expect(_p('Geçen ay faturalarım'), _p('Geçen ay faturalarım'));
  });
}
