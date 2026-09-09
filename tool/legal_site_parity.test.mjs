import test from 'node:test';
import assert from 'node:assert/strict';
import {readFileSync} from 'node:fs';
const read = p => readFileSync(new URL('../' + p, import.meta.url), 'utf8');
const arbs = Object.fromEntries(['tr', 'en'].map(l => [l, JSON.parse(read(`lib/l10n/app_${l}.arb`))]));
const text = s => s.replace(/<[^>]+>/g, '').replace(/&lt;/g, '<').replace(/&gt;/g, '>').replace(/&quot;/g, '"').replace(/&#39;/g, "'").replace(/&amp;/g, '&').trim();
const deletionIds = ['inapp-title','inapp-intro','inapp-path','confirmation','remote-result','without-title','email-request','scope-title','account-data','cloud-data','device-data','retention','billing-title','billing-notice','ios-cancel','android-cancel'];

for (const [kind, file] of [['Privacy','index.html'],['Terms','terms.html']]) {
  for (const locale of ['tr', 'en']) {
    test(`${file}: complete visible ${locale} content equals runtime ARB`, () => {
      const html = read(`docs/legal/${file}`);
      const id = kind.toLowerCase() + (locale === 'en' ? '-en' : '');
      const region = html.match(new RegExp(`<article id="${id}" lang="${locale}"[^>]*>([\\s\\S]*?)</article>`));
      assert.ok(region, `missing visible ${locale} document`);
      const entries = [...region[1].matchAll(/<(h1|h2|p|time)\b[^>]*data-legal-key="([^"]+)"[^>]*>([\s\S]*?)<\/\1>/g)].map(m => [m[2], text(m[3])]);
      const expected = Object.keys(arbs[locale]).filter(k => k.startsWith(`legal${kind}`)).sort();
      assert.deepEqual(entries.map(([k]) => k).sort(), expected);
      for (const [key, value] of entries) assert.equal(value, arbs[locale][key], key);
      assert.match(html, new RegExp(`href="#${id}"`));
      assert.doesNotMatch(html, /<script\b|\shidden(?:\s|=|>)/i);
    });
  }
}

test('deletion includes every instruction and limitation in both languages', () => {
  const html = read('docs/legal/delete-account.html');
  for (const locale of ['tr','en']) {
    const region = html.match(new RegExp(`<section id="${locale}" lang="${locale}"[^>]*>([\\s\\S]*?)</section>`));
    assert.ok(region, `missing language section ${locale}`);
    const ids = [...region[1].matchAll(/data-deletion-id="([^"]+)"/g)].map(m => m[1]);
    assert.deepEqual(ids.sort(), [...deletionIds].sort());
    const path = ['settingsTopBarTitle','settingsSectionAccountActions','settingsRowDeleteAccountTitle'].map(k => arbs[locale][k]).join(' → ');
    assert.ok(text(region[1]).includes(path));
    assert.match(region[1], /mailto:privacy@yulalab\.com\?subject=/);
    assert.match(region[1], /https:\/\/play\.google\.com\/store\/account\/subscriptions/);
  }
  assert.match(html, /automatic retries are not guaranteed/);
  assert.match(html, /fixed deletion period is not promised/);
  assert.match(html, /does not automatically cancel/);
  assert.doesNotMatch(html, /uygulamayı kaldırman cihazdaki tüm yerel veriyi siler|uninstalling[^<.]*all (?:your )?local data/i);
});

test('existing local aliases, anchors and origin constants are retained', () => {
  const config = JSON.parse(read('docs/legal/vercel.json'));
  for (const [source,destination] of [['/privacy','/index.html'],['/terms','/terms.html'],['/delete-account','/delete-account.html']]) {
    assert.ok(config.rewrites.some(r => r.source === source && r.destination === destination));
  }
  assert.match(read('docs/legal/index.html'), /id="privacy"/);
  assert.match(read('docs/legal/terms.html'), /id="terms"/);
  const urls = read('lib/core/config/legal_urls.dart');
  assert.ok(urls.includes("'https://lifeos-legal.vercel.app'"));
  assert.ok(urls.includes("'$_base/#privacy'"));
  assert.ok(urls.includes("'$_base/terms'"));
});

test('legal pages use existing approved typography and readable anchor states', () => {
  for (const file of ['index.html','terms.html','delete-account.html']) {
    const html = read(`docs/legal/${file}`);
    assert.match(html, /font-family:\s*-apple-system,\s*BlinkMacSystemFont,\s*system-ui,\s*sans-serif/);
    assert.match(html, /:focus-visible/);
    assert.doesNotMatch(html, /font-family:[^;}]*Inter|font-family:[^;}]*Fraunces|fonts\.googleapis\.com/);
    const labelStyle = html.match(/\.label\s*\{([^}]*)\}/)?.[1];
    assert.ok(labelStyle, 'label style is present');
    assert.doesNotMatch(labelStyle, /text-transform\s*:\s*uppercase/i);
    assert.ok(html.includes('<div class="label"><span lang="en">LifeOS</span> · <span lang="tr">Yasal Bilgiler</span> / <span lang="en">Legal Information</span></div>'));
  }
});
