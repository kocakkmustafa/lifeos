import test from 'node:test';
import assert from 'node:assert/strict';
import {readFileSync, writeFileSync, existsSync, mkdirSync, mkdtempSync, rmSync} from 'node:fs';
import {join, dirname, resolve} from 'node:path';
import {tmpdir} from 'node:os';
import {fileURLToPath} from 'node:url';
import {spawnSync} from 'node:child_process';
import {LOCALES, DELETION_IDS, buildPages, sanitizeCopyHtml, decodeHtml, documentId} from './generate_legal_site.mjs';

const here = dirname(fileURLToPath(import.meta.url));
// Same tests can run before integration against draft catalogs, or from the
// canonical app/tool location after root installs the files. No network/SDK.
const draftMode = existsSync(join(here, 'en-source.json'));
const projectRoot = process.env.LIFEOS_LEGAL_ROOT ?? (draftMode ? resolve(here, '../../../app') : resolve(here, '..'));
const copyRoot = process.env.LIFEOS_LEGAL_COPY_ROOT ?? (draftMode ? here : join(projectRoot, 'docs/legal/copy'));
const read = path => readFileSync(join(projectRoot, path), 'utf8');
const draftFolders = {'es-419': 'locale-es-419', 'pt-BR': 'locale-pt-BR', de: 'locale-de', fr: 'locale-fr', ja: 'locale-ja', ar: 'locale-ar'};
const arbs = Object.fromEntries(LOCALES.map(({tag, arb}) => {
  const path = draftMode && draftFolders[tag] ? resolve(here, '..', draftFolders[tag], `app_${arb}.arb`)
    : join(projectRoot, `lib/l10n/app_${arb}.arb`);
  return [tag, JSON.parse(readFileSync(path, 'utf8'))];
}));
const inputs = {
  runtimeSource: read('lib/features/legal/legal_screen.dart'), arbs,
  copies: Object.fromEntries(LOCALES.map(({tag}) => [tag, JSON.parse(readFileSync(join(copyRoot, `${tag}.json`), 'utf8'))])),
  templates: Object.fromEntries(['index.html', 'terms.html', 'delete-account.html'].map(file => [file, read(`docs/legal/${file}`)])),
};
const pages = buildPages(inputs);
const visibleText = html => decodeHtml(html.replace(/<[^>]+>/g, '')).trim();
const region = (html, element, id, tag) => {
  const escaped = id.replace(/[.*+?^${}()|[\]\\]/g, '\\$&');
  const found = html.match(new RegExp(`<${element} id="${escaped}" lang="${tag}"[^>]*>([\\s\\S]*?)</${element}>`));
  assert.ok(found, `missing visible ${tag} ${id}`);
  return found[1];
};

for (const [kind, file] of [['Privacy', 'index.html'], ['Terms', 'terms.html']]) {
  for (const {tag, dir} of LOCALES) {
    test(`${file}: complete visible ${tag} legal content equals runtime ARB`, () => {
      const html = pages[file];
      const id = documentId(kind.toLowerCase(), tag);
      const body = region(html, 'article', id, tag);
      const entries = [...body.matchAll(/<(h1|h2|p|time)\b[^>]*data-legal-id="([^"]+)"[^>]*>([\s\S]*?)<\/\1>/g)]
        .map(match => [match[2], visibleText(match[3])]);
      const expected = Object.keys(arbs[tag]).filter(key => key.startsWith(`legal${kind}`)).sort();
      assert.deepEqual(entries.map(([key]) => key).sort(), expected, 'all mapped legal fields visible exactly once');
      for (const [key, text] of entries) assert.equal(text, arbs[tag][key], `${tag}:${key}`);
      assert.ok(html.includes(`<article id="${id}" lang="${tag}" dir="${dir}"`));
      assert.ok(html.includes(`href="#${id}"`));
      assert.ok(body.includes(`href="delete-account.html#${tag}"`));
      assert.doesNotMatch(html, /<script\b|\shidden(?:\s|=|>)/i);
    });
  }
}

for (const {tag, dir} of LOCALES) {
  test(`deletion ${tag}: all16 exact IDs, visible copy, app route and limitations retained`, () => {
    const html = pages['delete-account.html'];
    const body = region(html, 'section', tag, tag);
    const entries = [...body.matchAll(/<(h2|p|li)\b[^>]*data-deletion-id="([^"]+)"[^>]*>([\s\S]*?)<\/\1>/g)]
      .map(match => [match[2], visibleText(match[3])]);
    assert.deepEqual(entries.map(([id]) => id).sort(), [...DELETION_IDS].sort());
    for (const [id, text] of entries) assert.equal(text, visibleText(inputs.copies[tag].deletion[id]), `${tag}:${id}`);
    const arrow = tag === 'ar' ? ' ← ' : ' → ';
    const path = ['settingsTopBarTitle', 'settingsGroupAccount', 'settingsRowDeleteAccountTitle']
      .map(key => arbs[tag][key]).join(arrow);
    assert.equal(entries.find(([id]) => id === 'inapp-path')[1], path);
    assert.ok(html.includes(`<section id="${tag}" lang="${tag}" dir="${dir}"`));
    assert.match(body, /mailto:support@yulalab\.com\?subject=/);
    assert.match(body, /https:\/\/play\.google\.com\/store\/account\/subscriptions/);
    for (const id of ['confirmation', 'remote-result', 'email-request', 'retention', 'billing-notice']) {
      assert.ok(entries.find(([candidate]) => candidate === id)[1].length > 30, `${id} limitation not omitted`);
    }
    assert.doesNotMatch(body, /uygulamayı kaldırman cihazdaki tüm yerel veriyi siler|uninstalling[^<.]*all (?:your )?local data/i);
  });
}

for (const [kind, file] of [['privacy', 'index.html'], ['terms', 'terms.html'], ['deletion', 'delete-account.html']]) {
  test(`${file}: every locale switch and local document link has the matching visible destination`, () => {
    const html = pages[file];
    for (const {tag} of LOCALES) {
      const id = kind === 'deletion' ? tag : documentId(kind, tag);
      assert.ok(html.includes(`href="#${id}"`));
      const body = region(html, kind === 'deletion' ? 'section' : 'article', id, tag);
      for (const href of [`index.html#${documentId('privacy', tag)}`, `terms.html#${documentId('terms', tag)}`, `delete-account.html#${tag}`]) {
        assert.ok(body.includes(`href="${href}"`), `${tag}:${href}`);
      }
    }
    const ids = [...html.matchAll(/\sid="([^"]+)"/g)].map(match => match[1]);
    assert.equal(new Set(ids).size, ids.length, 'duplicate document ID');
  });
  test(`${file}: source CSS, typography, footer and no-script visibility are preserved`, () => {
    const html = pages[file], before = inputs.templates[file];
    assert.equal(html.match(/<style>[\s\S]*?<\/style>/)?.[0], before.match(/<style>[\s\S]*?<\/style>/)?.[0]);
    assert.equal(html.match(/<footer>[\s\S]*?<\/footer>/)?.[0], before.match(/<footer>[\s\S]*?<\/footer>/)?.[0]);
    assert.match(html, /font-family:\s*-apple-system,\s*BlinkMacSystemFont,\s*system-ui,\s*sans-serif/);
    assert.match(html, /:focus-visible/);
    assert.doesNotMatch(html, /font-family:[^;}]*Inter|font-family:[^;}]*Fraunces|fonts\.googleapis\.com/);
    assert.doesNotMatch(html, /<script\b|\shidden(?:\s|=|>)|display\s*:\s*none|visibility\s*:\s*hidden/i);
    assert.ok(html.includes('<div class="label"><span lang="en">LifeOS</span> · <span lang="tr">Yasal Bilgiler</span> / <span lang="en">Legal Information</span></div>'));
  });
}

test('legacy anchors/alias config and external YULA runtime URLs are unchanged', () => {
  const config = JSON.parse(read('docs/legal/vercel.json'));
  for (const [source, destination] of [['/privacy', '/index.html'], ['/terms', '/terms.html'], ['/delete-account', '/delete-account.html']]) {
    assert.ok(config.rewrites.some(rewrite => rewrite.source === source && rewrite.destination === destination));
  }
  for (const id of ['privacy', 'privacy-en']) assert.ok(pages['index.html'].includes(`id="${id}"`));
  for (const id of ['terms', 'terms-en']) assert.ok(pages['terms.html'].includes(`id="${id}"`));
  for (const id of ['tr', 'en']) assert.ok(pages['delete-account.html'].includes(`id="${id}"`));
  const urls = read('lib/core/config/legal_urls.dart');
  for (const value of ["'https://yulalab.com'", "'$_base/privacy/lifeos'", "'$_base/terms'"]) assert.ok(urls.includes(value));
  for (const html of Object.values(pages)) assert.match(html, /href="https:\/\/yulalab\.com\/privacy\/lifeos"/);
});

test('generated pages and store claims never name the retired legal address', () => {
  // `urls` is a dated record of what the 1.6.0 listing showed; it is not rewritten.
  const claims = JSON.parse(read('tool/store_claims.json'));
  claims.urls = claims.urls.filter((url) => url !== 'https://lifeos-legal.vercel.app/#privacy');
  const sources = {'tool/store_claims.json without the 1.6.0 record': JSON.stringify(claims)};
  for (const file of Object.keys(pages)) {
    sources[`generated ${file}`] = pages[file];
    sources[`docs/legal/${file}`] = inputs.templates[file];
  }
  for (const [name, text] of Object.entries(sources)) {
    assert.doesNotMatch(text, /lifeos-legal\.vercel\.app/i, name);
  }
});

test('all fixed official support/store URLs and both deletion mail subjects survive', () => {
  const html = pages['delete-account.html'];
  for (const href of ['mailto:support@yulalab.com', 'mailto:support@yulalab.com?subject=Account%20Deletion%20Request',
    'mailto:support@yulalab.com?subject=Hesap%20Silme%20Talebi', 'https://play.google.com/store/account/subscriptions']) {
    assert.ok(html.includes(`href="${href}"`));
  }
  assert.match(html, /no record on this device is erased/);
  assert.match(html, /A failed deletion is not retried automatically/);
  assert.match(html, /as long as you are still signed in to this account/);
  assert.doesNotMatch(html, /local wipe still continues|regardless of the network result/);
  assert.match(html, /fixed deletion period is not promised/);
  assert.match(html, /does not automatically cancel/);
});

test('copy sanitizer rejects script, hidden/style/event attrs, foreign hrefs and broken nesting', () => {
  for (const value of [
    '<script>alert(1)</script>', '<img src=x onerror=alert(1)>', '<strong hidden>x</strong>', '<strong style="display:none">x</strong>',
    '<a href="javascript:alert(1)">x</a>', '<a href="https://evil.example">x</a>',
    '<a href="mailto:support@yulalab.com" onclick="alert(1)">x</a>',
    '<a href="mailto:support@yulalab.com" target="_blank">x</a>',
    '<a href="mailto:support@yulalab.com&#x22; onclick=alert(1)">x</a>',
    '<a href="https://play.google.com/store/account/subscriptions?next=javascript:x">x</a>',
    '<strong>x</a>', '<strong>x', '<a href="mailto:support@yulalab.com"><a href="mailto:support@yulalab.com">x</a></a>',
    'x<', 'x>', '<!-- hidden -->', '<STRONG>x</STRONG>',
  ]) assert.throws(() => sanitizeCopyHtml(value), undefined, value);
});

test('copy sanitizer escapes text and preserves only exact approved inline markup', () => {
  assert.equal(sanitizeCopyHtml('A & B <strong>important</strong>'), 'A &amp; B <strong>important</strong>');
  assert.equal(sanitizeCopyHtml('&#60;script&#62;literal&#60;/script&#62;'), '&lt;script&gt;literal&lt;/script&gt;');
  assert.equal(sanitizeCopyHtml('<a href="mailto:support@yulalab.com">support@yulalab.com</a>'), '<a href="mailto:support@yulalab.com">support@yulalab.com</a>');
});

const createFixture = () => {
  const parent = process.env.LIFEOS_LEGAL_TEST_TMPDIR ?? tmpdir();
  mkdirSync(parent, {recursive: true});
  const fixture = mkdtempSync(join(parent, 'lifeos-legal-'));
  const write = (path, value) => {
    const target = join(fixture, path);
    mkdirSync(dirname(target), {recursive: true});
    writeFileSync(target, value);
  };
  write('lib/features/legal/legal_screen.dart', inputs.runtimeSource);
  write('docs/legal/vercel.json', read('docs/legal/vercel.json'));
  write('lib/core/config/legal_urls.dart', read('lib/core/config/legal_urls.dart'));
  for (const {tag, arb} of LOCALES) {
    // A narrow legal/route fixture; no full product checkout or full UI copy.
    const relevant = Object.fromEntries(Object.entries(arbs[tag]).filter(([key]) => key.startsWith('legal')
      || ['settingsTopBarTitle', 'settingsGroupAccount', 'settingsRowDeleteAccountTitle'].includes(key)));
    write(`lib/l10n/app_${arb}.arb`, JSON.stringify(relevant));
    write(`docs/legal/copy/${tag}.json`, JSON.stringify(inputs.copies[tag]));
  }
  for (const [file, template] of Object.entries(inputs.templates)) write(`docs/legal/${file}`, template);
  return fixture;
};
const cli = (fixture, mode) => spawnSync(process.execPath, [join(here, 'generate_legal_site.mjs'), mode, '--root', fixture], {encoding: 'utf8'});

test('actual Node CLI write/check/idempotency and drift detection use only a temporary legal fixture', () => {
  const fixture = createFixture();
  try {
    const aliasBefore = readFileSync(join(fixture, 'docs/legal/vercel.json'), 'utf8');
    let result = cli(fixture, '--write');
    assert.equal(result.status, 0, result.stderr);
    const first = Object.fromEntries(Object.keys(pages).map(file => [file, readFileSync(join(fixture, 'docs/legal', file), 'utf8')]));
    assert.deepEqual(first, pages);
    result = cli(fixture, '--check');
    assert.equal(result.status, 0, result.stderr);
    assert.match(result.stdout, /LEGAL_SITE_PARITY_OK/);
    result = cli(fixture, '--write');
    assert.equal(result.status, 0, result.stderr);
    for (const [file, value] of Object.entries(first)) assert.equal(readFileSync(join(fixture, 'docs/legal', file), 'utf8'), value);
    assert.equal(readFileSync(join(fixture, 'docs/legal/vercel.json'), 'utf8'), aliasBefore);
    writeFileSync(join(fixture, 'docs/legal/index.html'), first['index.html'].replace('LifeOS', 'DRIFT-MARKER'));
    result = cli(fixture, '--check');
    assert.equal(result.status, 1, result.stderr);
    assert.match(result.stderr, /DRIFT/);
  } finally { rmSync(fixture, {recursive: true, force: true}); }
});

test('invalid copy fails before any output file is written', () => {
  const fixture = createFixture();
  try {
    const originals = Object.fromEntries(Object.keys(pages).map(file => [file, readFileSync(join(fixture, 'docs/legal', file), 'utf8')]));
    const path = join(fixture, 'docs/legal/copy/ar.json');
    const copy = JSON.parse(readFileSync(path, 'utf8'));
    copy.deletion.retention += '<script>bad</script>';
    writeFileSync(path, JSON.stringify(copy));
    const result = cli(fixture, '--write');
    assert.notEqual(result.status, 0);
    for (const [file, original] of Object.entries(originals)) assert.equal(readFileSync(join(fixture, 'docs/legal', file), 'utf8'), original);
  } finally { rmSync(fixture, {recursive: true, force: true}); }
});

test('all3 generated pages are deterministic when their own output is used as templates', () => {
  assert.deepEqual(buildPages({...inputs, templates: pages}), pages);
});

test('a deletion the app cannot confirm reads the same on the page, in the draft and in the app', () => {
  // The app does not know then whether the account is gone: the page and the
  // draft quote the app's own message in every language, never "not deleted".
  for (const {tag} of LOCALES) {
    const message = arbs[tag].settingsDeleteUnconfirmedSnack;
    assert.ok(message, `${tag}: app message`);
    assert.ok(inputs.copies[tag].deletion['remote-result'].includes(message), `${tag}: deletion page`);
    const draft = JSON.parse(read(`docs/legal-drafts/privacy/${tag}.json`));
    assert.ok(draft.privacy['delete-failed'].includes(message), `${tag}: privacy draft`);
  }
  assert.ok(visibleText(pages['delete-account.html']).includes(arbs.en.settingsDeleteUnconfirmedSnack));
});

test('the deletion page and the draft say what stays after a deletion that used the free trial', () => {
  for (const {tag} of LOCALES) {
    const draft = JSON.parse(read(`docs/legal-drafts/privacy/${tag}.json`)).privacy;
    assert.match(draft['delete-trial'], /12/, `${tag}: draft`);
    assert.ok(inputs.copies[tag].deletion.retention.includes(draft['delete-trial']), `${tag}: deletion page`);
  }
});
