import assert from 'node:assert/strict';
import {readFileSync, writeFileSync} from 'node:fs';
const root = new URL('../', import.meta.url);
const read = p => readFileSync(new URL(p, root), 'utf8');
const source = read('lib/features/legal/legal_screen.dart');
const arbs = Object.fromEntries(['tr','en'].map(l => [l, JSON.parse(read(`lib/l10n/app_${l}.arb`))]));
const esc = s => String(s).replace(/&/g,'&amp;').replace(/</g,'&lt;').replace(/>/g,'&gt;').replace(/"/g,'&quot;').replace(/'/g,'&#39;');
const value = (locale, key) => {
  assert.equal(typeof arbs[locale][key], 'string', `missing ${locale}:${key}`);
  return arbs[locale][key];
};
const mapDoc = kind => {
  const body = source.match(new RegExp(`LegalDoc ${kind === 'privacy' ? 'privacyDocument' : '_termsDoc'}\\(AppLocalizations l10n\\) => LegalDoc\\(([\\s\\S]*?)\\n\\);`))?.[1];
  assert.ok(body, `missing ${kind} LegalDoc mapping`);
  const field = name => {
    const key = body.match(new RegExp(`${name}: l10n\\.(\\w+)`))?.[1];
    assert.ok(key, `missing ${name} mapping`); return key;
  };
  const sections = [...body.matchAll(/LegalSection\(\s*heading: l10n\.(\w+),\s*paragraphs: \[([\s\S]*?)\],\s*\)/g)].map(m => ({heading:m[1], paragraphs:[...m[2].matchAll(/l10n\.(\w+)/g)].map(p => p[1])}));
  assert.ok(sections.length > 0 && sections.every(s => s.paragraphs.length));
  const doc = {title:field('title'), date:field('lastUpdated'), contact:field('contactNote'), sections};
  const consumed = [doc.title,doc.date,doc.contact,...sections.flatMap(s => [s.heading,...s.paragraphs])];
  const referenced = [...body.matchAll(/l10n\.(\w+)/g)].map(m => m[1]);
  assert.deepEqual([...new Set(consumed)].sort(), [...new Set(referenced)].sort(), 'unparsed runtime legal fields');
  return doc;
};
const nav = (locale, kind) => {
  const en = locale === 'en';
  const links = [
    [`index.html#privacy${en ? '-en' : ''}`, value(locale,'legalPrivacyTitle')],
    [`terms.html#terms${en ? '-en' : ''}`, value(locale,'legalTermsTitle')],
    [`delete-account.html#${locale}`, en ? 'Account & Data Deletion' : 'Hesap ve Veri Silme'],
    ['https://lifeos-legal.vercel.app', en ? 'Home' : 'Ana sayfa'],
  ];
  return `<nav aria-label="${en ? 'Legal documents' : 'Yasal belgeler'}">${links.map(([href,label]) => `<a href="${esc(href)}">${esc(label)}</a>`).join('\n')}</nav>`;
};
const copy = (locale,key) => {
  let html = esc(value(locale,key)).replace(/(?:support|privacy|legal)@yulalab\.com/g, mail => `<a href="mailto:${mail}">${mail}</a>`);
  if (key === 'legalPrivacyS5P4') {
    const label = locale === 'en' ? 'web deletion steps' : 'web silme adımları';
    assert.ok(html.includes(label));
    html = html.replace(label, `<a href="delete-account.html#${locale}">${label}</a>`);
  }
  return html;
};
const article = (kind,locale,doc) => {
  const id = kind + (locale === 'en' ? '-en' : '');
  const template = value(locale,'legalLastUpdated');
  assert.equal(template.split('{date}').length, 2);
  const updated = template.split('{date}').map(esc).join(`<time data-legal-key="${doc.date}">${esc(value(locale,doc.date))}</time>`);
  const sections = doc.sections.map(s => `<h2 data-legal-key="${s.heading}">${copy(locale,s.heading)}</h2>\n${s.paragraphs.map(k => `<p data-legal-key="${k}">${copy(locale,k)}</p>`).join('\n')}`).join('\n');
  return `<article id="${id}" lang="${locale}" aria-labelledby="${id}-title">\n<h1 id="${id}-title" data-legal-key="${doc.title}">${copy(locale,doc.title)}</h1>\n<p class="updated">${updated}</p>\n${nav(locale,kind)}\n${sections}\n<p class="contact" data-legal-key="${doc.contact}">${copy(locale,doc.contact)}</p>\n</article>`;
};
assert.ok(process.argv.slice(2).every(a => a === '--check' || a === '--write'), 'use --check or --write');
assert.equal(process.argv.length, 3, 'choose exactly one mode');
const checking = process.argv[2] === '--check';
let drift = false;
for (const [kind,file] of [['privacy','index.html'],['terms','terms.html']]) {
  const doc = mapDoc(kind);
  const path = `docs/legal/${file}`;
  const original = read(path);
  assert.equal([...original.matchAll(/<body>/g)].length,1, 'expected one opening body tag');
  assert.equal([...original.matchAll(/<\/body>/g)].length,1, 'expected one closing body tag');
  assert.equal([...original.matchAll(/<title>[\s\S]*?<\/title>/g)].length,1);
  const body = `<body>\n<div class="label"><span lang="en">LifeOS</span> · <span lang="tr">Yasal Bilgiler</span> / <span lang="en">Legal Information</span></div>\n<nav aria-label="Dil / Language"><a lang="tr" hreflang="tr" href="#${kind}">Türkçe</a><a lang="en" hreflang="en" href="#${kind}-en">English</a></nav>\n<main>\n${['tr','en'].map(l => article(kind,l,doc)).join('\n')}\n</main>\n<footer>LifeOS · © 2026 YULAlab. <span lang="tr">Offline-first kişisel yaşam işletim sistemi.</span> <span lang="en">Offline-first personal life operating system.</span></footer>\n</body>`;
  const title = `<title>LifeOS — ${esc(value('tr',doc.title))} / ${esc(value('en',doc.title))}</title>`;
  const expected = original.replace(/<title>[\s\S]*?<\/title>/,title).replace(/<body>[\s\S]*?<\/body>/,body);
  if (checking && expected !== original) { console.error(`DRIFT ${path}`); drift = true; }
  if (!checking && expected !== original) writeFileSync(new URL(path,root), expected);
}
if (drift) process.exitCode = 1;
else console.log(checking ? 'LEGAL_SITE_PARITY_OK' : 'LEGAL_SITE_GENERATED');
