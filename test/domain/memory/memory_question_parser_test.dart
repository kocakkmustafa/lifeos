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

  test('deterministik: aynı girdi aynı sorgu', () {
    expect(_p('Geçen ay faturalarım'), _p('Geçen ay faturalarım'));
  });
}
