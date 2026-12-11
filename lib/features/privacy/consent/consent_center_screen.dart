import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';

import 'package:lifeos/features/privacy/consent/consent_center.dart';
import 'package:lifeos/features/privacy/consent/consent_copy.dart';

/// Rıza merkezinin ekran kabuğu (`/settings/consent`). YENİ-56 afişi izinleri
/// yeniden açmak isteyen kullanıcıyı buraya getirir; ekran hiçbir izni kendi
/// başına AÇMAZ, kararı kullanıcı satır satır verir.
///
/// Not: metinler şimdilik [ConsentCopy.provisionalTr] (hukuk metni değildir);
/// ARB'ye bağlanması ayrı iştir.
class ConsentCenterScreen extends StatelessWidget {
  const ConsentCenterScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final copy = ConsentCopy.provisionalTr();
    return Scaffold(
      appBar: AppBar(title: Text(copy.title)),
      body: SafeArea(
        child: SingleChildScrollView(
          child: ConsentCenter(
            copy: copy,
            onNotNow: () {
              if (context.canPop()) context.pop();
            },
          ),
        ),
      ),
    );
  }
}
