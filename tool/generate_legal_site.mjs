import assert from 'node:assert/strict';
import {readFileSync, writeFileSync, mkdirSync} from 'node:fs';
import {resolve, join} from 'node:path';
import {fileURLToPath} from 'node:url';

export const LOCALES = Object.freeze([
  {tag: 'tr', arb: 'tr', dir: 'ltr'},
  {tag: 'en', arb: 'en', dir: 'ltr'},
  {tag: 'es-419', arb: 'es_419', dir: 'ltr'},
  {tag: 'pt-BR', arb: 'pt_BR', dir: 'ltr'},
  {tag: 'de', arb: 'de', dir: 'ltr'},
  {tag: 'fr', arb: 'fr', dir: 'ltr'},
  {tag: 'ja', arb: 'ja', dir: 'ltr'},
  {tag: 'ar', arb: 'ar', dir: 'rtl'},
  {tag: 'it', arb: 'it', dir: 'ltr'},
  {tag: 'ko', arb: 'ko', dir: 'ltr'},
  {tag: 'id', arb: 'id', dir: 'ltr'},
  {tag: 'pl', arb: 'pl', dir: 'ltr'},
  {tag: 'hi', arb: 'hi', dir: 'ltr'},
  {tag: 'zh-Hans', arb: 'zh_Hans', dir: 'ltr'},
]);
export const DELETION_IDS = Object.freeze([
  'inapp-title', 'inapp-intro', 'inapp-path', 'confirmation', 'remote-result',
  'without-title', 'email-request', 'scope-title', 'account-data', 'cloud-data',
  'device-data', 'retention', 'billing-title', 'billing-notice', 'ios-cancel',
  'android-cancel',
]);
const LABEL_KEYS = Object.freeze([
  'legal-information', 'page-title', 'language-navigation', 'language-name',
  'legal-navigation', 'privacy-policy', 'terms-of-service', 'contact', 'home',
  'web-deletion-steps',
]);
const OFFICIAL_INLINE_HREFS = new Set([
  'mailto:support@yulalab.com',
  'mailto:support@yulalab.com?subject=Account%20Deletion%20Request',
  'mailto:support@yulalab.com?subject=Hesap%20Silme%20Talebi',
  'https://play.google.com/store/account/subscriptions',
]);
export const escapeHtml = value => String(value).replace(/&/g, '&amp;')
  .replace(/</g, '&lt;').replace(/>/g, '&gt;').replace(/"/g, '&quot;').replace(/'/g, '&#39;');
export const decodeHtml = value => String(value).replace(
  /&(?:amp|lt|gt|quot|apos|#\d+|#x[0-9a-f]+);/gi,
  entity => {
    const name = entity.slice(1, -1).toLowerCase();
    const named = {amp: '&', lt: '<', gt: '>', quot: '"', apos: "'"};
    if (Object.hasOwn(named, name)) return named[name];
    const code = name.startsWith('#x') ? parseInt(name.slice(2), 16) : parseInt(name.slice(1), 10);
    assert.ok(code > 0 && code <= 0x10ffff && !(code >= 0xd800 && code <= 0xdfff), 'invalid entity');
    return String.fromCodePoint(code);
  },
);

// Copy files are local content, but their HTML is still a deliberately tiny
// language. Text is escaped; only exact strong/a tokens and fixed hrefs pass.
// Unknown tags, attributes, entities in hrefs, and malformed nesting fail closed.
export function sanitizeCopyHtml(fragment) {
  assert.equal(typeof fragment, 'string', 'copy must be a string');
  const stack = [];
  let result = '', cursor = 0;
  for (const token of fragment.matchAll(/<[^>]*>/g)) {
    const text = fragment.slice(cursor, token.index);
    assert.ok(!text.includes('<') && !text.includes('>'), 'malformed copy text');
    result += escapeHtml(decodeHtml(text));
    const tag = token[0];
    if (tag === '<strong>') {
      assert.ok(!stack.includes('strong'), 'nested strong');
      stack.push('strong');
      result += tag;
    } else if (tag === '</strong>' || tag === '</a>') {
      assert.equal(stack.pop(), tag === '</strong>' ? 'strong' : 'a', 'unbalanced copy markup');
      result += tag;
    } else {
      const anchor = tag.match(/^<a href="([^"]+)">$/);
      assert.ok(anchor && !stack.includes('a'), 'unsupported copy tag or attribute');
      assert.ok(OFFICIAL_INLINE_HREFS.has(anchor[1]), 'unapproved copy href');
      stack.push('a');
      result += `<a href="${escapeHtml(anchor[1])}">`;
    }
    cursor = token.index + tag.length;
  }
  const remaining = fragment.slice(cursor);
  assert.ok(!remaining.includes('<') && !remaining.includes('>'), 'malformed copy tail');
  result += escapeHtml(decodeHtml(remaining));
  assert.equal(stack.length, 0, 'unclosed copy markup');
  return result;
}

export const documentId = (kind, tag) => tag === 'tr' ? kind : `${kind}-${tag}`;
export function mapDocument(runtimeSource, kind) {
  const name = kind === 'privacy' ? 'privacyDocument' : '_termsDoc';
  const body = runtimeSource.match(new RegExp(`LegalDoc ${name}\\(AppLocalizations l10n\\) => LegalDoc\\(([\\s\\S]*?)\\n\\);`))?.[1];
  assert.ok(body, `missing ${kind} LegalDoc mapping`);
  const field = name => {
    const key = body.match(new RegExp(`${name}: l10n\\.(\\w+)`))?.[1];
    assert.ok(key, `missing ${name} mapping`);
    return key;
  };
  const sections = [...body.matchAll(/LegalSection\(\s*heading: l10n\.(\w+),\s*paragraphs: \[([\s\S]*?)\],\s*\)/g)]
    .map(match => ({heading: match[1], paragraphs: [...match[2].matchAll(/l10n\.(\w+)/g)].map(p => p[1])}));
  assert.ok(sections.length > 0 && sections.every(section => section.paragraphs.length));
  const doc = {title: field('title'), date: field('lastUpdated'), contact: field('contactNote'), sections};
  const consumed = [doc.title, doc.date, doc.contact, ...sections.flatMap(section => [section.heading, ...section.paragraphs])];
  const referenced = [...body.matchAll(/l10n\.(\w+)/g)].map(match => match[1]);
  assert.deepEqual([...new Set(consumed)].sort(), [...new Set(referenced)].sort(), 'unparsed runtime legal fields');
  return doc;
}

export function buildPages({runtimeSource, arbs, copies, templates}) {
  const value = (tag, key) => {
    assert.equal(typeof arbs[tag]?.[key], 'string', `missing runtime ${tag}:${key}`);
    return arbs[tag][key];
  };
  for (const {tag, dir} of LOCALES) {
    const copy = copies[tag];
    assert.equal(copy?.locale, tag, `copy locale ${tag}`);
    assert.equal(copy?.direction, dir, `copy direction ${tag}`);
    assert.equal(copy?.schema_version, 1);
    assert.deepEqual(Object.keys(copy.deletion).sort(), [...DELETION_IDS].sort(), `${tag} deletion ID parity`);
    assert.deepEqual(Object.keys(copy.labels).sort(), [...LABEL_KEYS].sort(), `${tag} label parity`);
    for (const label of Object.values(copy.labels)) assert.ok(typeof label === 'string' && label.trim());
    for (const id of DELETION_IDS) assert.ok(sanitizeCopyHtml(copy.deletion[id]).length);
    const arrow = tag === 'ar' ? ' ← ' : ' → ';
    const path = ['settingsTopBarTitle', 'settingsSectionAccountActions', 'settingsRowDeleteAccountTitle']
      .map(key => value(tag, key)).join(arrow);
    assert.equal(decodeHtml(copy.deletion['inapp-path'].replace(/<[^>]+>/g, '')), path, `${tag} deletion route differs from app`);
  }
  const navigation = tag => {
    const copy = copies[tag];
    const links = [
      [`index.html#${documentId('privacy', tag)}`, value(tag, 'legalPrivacyTitle')],
      [`terms.html#${documentId('terms', tag)}`, value(tag, 'legalTermsTitle')],
      [`delete-account.html#${tag}`, copy.labels['page-title']],
      ['https://yulalab.com/privacy/lifeos', copy.labels.home],
    ];
    return `<nav aria-label="${escapeHtml(copy.labels['legal-navigation'])}">${links.map(([href, label]) => `<a href="${escapeHtml(href)}">${escapeHtml(label)}</a>`).join('\n')}</nav>`;
  };
  const languageNavigation = kind => `<nav aria-label="Dil / Language">${LOCALES.map(({tag, dir}) => {
    const id = kind === 'deletion' ? tag : documentId(kind, tag);
    return `<a lang="${tag}" hreflang="${tag}" dir="${dir}" href="#${id}">${escapeHtml(copies[tag].labels['language-name'])}</a>`;
  }).join('\n')}</nav>`;
  const runtimeCopy = (tag, key) => {
    let html = escapeHtml(value(tag, key)).replace(/(?:support|privacy|legal)@yulalab\.com/g,
      mail => `<a href="mailto:${mail}">${mail}</a>`);
    if (key === 'legalPrivacyS5P4') {
      const label = escapeHtml(copies[tag].labels['web-deletion-steps']);
      assert.equal(html.split(label).length, 2, `${tag} runtime web-deletion label must occur exactly once`);
      html = html.replace(label, `<a href="delete-account.html#${tag}">${label}</a>`);
    }
    return html;
  };
  const article = (kind, {tag, dir}, doc) => {
    const id = documentId(kind, tag);
    const template = value(tag, 'legalLastUpdated');
    assert.equal(template.split('{date}').length, 2);
    const updated = template.split('{date}').map(escapeHtml).join(`<time data-legal-key="${doc.date}">${escapeHtml(value(tag, doc.date))}</time>`);
    const sections = doc.sections.map(section => `<h2 data-legal-key="${section.heading}">${runtimeCopy(tag, section.heading)}</h2>\n${section.paragraphs.map(key => `<p data-legal-key="${key}">${runtimeCopy(tag, key)}</p>`).join('\n')}`).join('\n');
    return `<article id="${id}" lang="${tag}" dir="${dir}" aria-labelledby="${id}-title">\n<h1 id="${id}-title" data-legal-key="${doc.title}">${runtimeCopy(tag, doc.title)}</h1>\n<p class="updated">${updated}</p>\n${navigation(tag)}\n${sections}\n<p class="contact" data-legal-key="${doc.contact}">${runtimeCopy(tag, doc.contact)}</p>\n</article>`;
  };
  const deletionSection = ({tag, dir}) => {
    const row = (id, element) => `<${element} data-deletion-id="${id}">${sanitizeCopyHtml(copies[tag].deletion[id])}</${element}>`;
    return `<section id="${tag}" lang="${tag}" dir="${dir}" aria-labelledby="deletion-${tag}-title">\n<h1 id="deletion-${tag}-title">${escapeHtml(copies[tag].labels['page-title'])}</h1>\n${navigation(tag)}\n${[
      row('inapp-title', 'h2'), row('inapp-intro', 'p'),
      `<ul>${row('inapp-path', 'li')}${row('confirmation', 'li')}</ul>`, row('remote-result', 'p'),
      row('without-title', 'h2'), row('email-request', 'p'), row('scope-title', 'h2'),
      `<ul>${row('account-data', 'li')}${row('cloud-data', 'li')}${row('device-data', 'li')}</ul>`,
      row('retention', 'p'), row('billing-title', 'h2'), row('billing-notice', 'p'),
      `<ul>${row('ios-cancel', 'li')}${row('android-cancel', 'li')}</ul>`,
    ].join('\n')}\n<p class="contact"><strong>${escapeHtml(copies[tag].labels.contact)}</strong> <a href="mailto:support@yulalab.com">support@yulalab.com</a></p>\n</section>`;
  };
  const header = '<div class="label"><span lang="en">LifeOS</span> · <span lang="tr">Yasal Bilgiler</span> / <span lang="en">Legal Information</span></div>';
  const pages = {};
  for (const [kind, file] of [['privacy', 'index.html'], ['terms', 'terms.html'], ['deletion', 'delete-account.html']]) {
    const original = templates[file];
    assert.equal(typeof original, 'string');
    assert.equal([...original.matchAll(/<body>/g)].length, 1, 'expected one opening body');
    assert.equal([...original.matchAll(/<\/body>/g)].length, 1, 'expected one closing body');
    assert.equal([...original.matchAll(/<title>[\s\S]*?<\/title>/g)].length, 1);
    assert.doesNotMatch(original, /<script\b|\shidden(?:\s|=|>)/i, 'scripts/hidden source are not supported');
    const doc = kind === 'deletion' ? null : mapDocument(runtimeSource, kind);
    const content = LOCALES.map(locale => doc ? article(kind, locale, doc) : deletionSection(locale)).join('\n');
    const footer = original.match(/<footer>[\s\S]*?<\/footer>/)?.[0] ?? '';
    // Keep the source's existing deletion publication/developer metadata; do
    // not borrow a privacy-document date or invent a translation update date.
    const deletionMetadata = kind === 'deletion' ? original.match(/<p class="updated">[^<]*<\/p>/)?.[0] ?? '' : '';
    const body = `<body>\n${header}\n${deletionMetadata}\n${languageNavigation(kind)}\n<main>\n${content}\n</main>\n${footer}\n</body>`;
    const title = doc ? `<title>LifeOS — ${escapeHtml(value('tr', doc.title))} / ${escapeHtml(value('en', doc.title))}</title>`
      : `<title>LifeOS — ${escapeHtml(copies.tr.labels['page-title'])} / ${escapeHtml(copies.en.labels['page-title'])}</title>`;
    pages[file] = original.replace(/<title>[\s\S]*?<\/title>/, title).replace(/<body>[\s\S]*?<\/body>/, body);
    assert.doesNotMatch(pages[file], /<script\b|\shidden(?:\s|=|>)/i);
  }
  return pages;
}

export function loadInputs(root, {copyRoot = join(root, 'docs/legal/copy')} = {}) {
  const read = path => readFileSync(join(root, path), 'utf8');
  return {
    runtimeSource: read('lib/features/legal/legal_screen.dart'),
    arbs: Object.fromEntries(LOCALES.map(({tag, arb}) => [tag, JSON.parse(read(`lib/l10n/app_${arb}.arb`))])),
    copies: Object.fromEntries(LOCALES.map(({tag}) => [tag, JSON.parse(readFileSync(join(copyRoot, `${tag}.json`), 'utf8'))])),
    templates: Object.fromEntries(['index.html', 'terms.html', 'delete-account.html'].map(file => [file, read(`docs/legal/${file}`)])),
  };
}

export function runCli(args = process.argv.slice(2)) {
  let mode, root = fileURLToPath(new URL('../', import.meta.url)), outputDirectory, copyRoot;
  for (let index = 0; index < args.length; index++) {
    const argument = args[index];
    if (argument === '--write' || argument === '--check') {
      assert.ok(!mode, 'choose exactly one mode');
      mode = argument;
    } else if (['--root', '--output-dir', '--copy-dir'].includes(argument)) {
      assert.ok(args[index + 1] && !args[index + 1].startsWith('--'), `missing ${argument}`);
      const path = resolve(args[++index]);
      if (argument === '--root') root = path;
      else if (argument === '--output-dir') outputDirectory = path;
      else copyRoot = path;
    } else assert.fail('use --check or --write, optionally --root, --output-dir, --copy-dir');
  }
  assert.ok(mode, 'choose --check or --write');
  const pages = buildPages(loadInputs(root, {copyRoot}));
  const destination = outputDirectory ?? join(root, 'docs/legal');
  if (mode === '--write') mkdirSync(destination, {recursive: true});
  let drift = false;
  for (const [file, expected] of Object.entries(pages)) {
    const path = join(destination, file);
    let actual;
    try { actual = readFileSync(path, 'utf8'); } catch (error) {
      if (error.code !== 'ENOENT') throw error;
    }
    if (actual === expected) continue;
    if (mode === '--check') { console.error(`DRIFT ${path}`); drift = true; }
    else writeFileSync(path, expected);
  }
  if (drift) process.exitCode = 1;
  else console.log(mode === '--check' ? 'LEGAL_SITE_PARITY_OK' : 'LEGAL_SITE_GENERATED');
}

if (process.argv[1] && resolve(process.argv[1]) === fileURLToPath(import.meta.url)) runCli();
