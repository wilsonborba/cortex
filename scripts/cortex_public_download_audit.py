#!/usr/bin/env python3
"""Anonymous Chrome checks for direct app downloads, CLI choices and public navigation."""
import argparse
import functools
import http.server
import json
import threading
from pathlib import Path
from urllib.parse import urlsplit
from playwright.sync_api import sync_playwright


def visible(page, locator, width):
    page.bring_to_front()
    for _ in range(30):
        box = locator.bounding_box()
        if box and 90 <= box['y'] and box['y'] + box['height'] <= 920:
            return
        step = 600 if box is None else max(-800, min(800, box['y'] - 350))
        page.mouse.move(width // 2, 600)
        page.mouse.wheel(0, step)
        page.wait_for_timeout(200)
    raise AssertionError('Control is not reachable on actual Flutter scroll surface')


def main():
    parser = argparse.ArgumentParser(description=__doc__)
    parser.add_argument('--root', type=Path)
    parser.add_argument('--output', required=True, type=Path)
    args = parser.parse_args()
    args.output.mkdir(parents=True, exist_ok=True)
    source = Path(__file__).resolve().parents[1]
    origin = 'https://cortex.asodya.com'
    server = None
    if args.root:
        class SpaHandler(http.server.SimpleHTTPRequestHandler):
            def do_GET(self):
                if urlsplit(self.path).path.startswith('/v1/'):
                    self.path = '/index.html'
                super().do_GET()
        server = http.server.ThreadingHTTPServer(('127.0.0.1', 0), functools.partial(SpaHandler, directory=str(args.root)))
        threading.Thread(target=server.serve_forever, daemon=True).start()
        origin = f'http://127.0.0.1:{server.server_port}'
    rows = []
    with sync_playwright() as tool:
        browser = tool.chromium.launch(headless=True, executable_path='/usr/bin/google-chrome', args=['--no-sandbox'])
        try:
            for locale in ['en', 'pt_BR', 'th']:
                strings = json.loads((source / 'lib/l10n' / f'app_{"pt" if locale == "pt_BR" else locale}.arb').read_text())
                for theme in ['light', 'dark']:
                    for width in [390, 834, 1440]:
                        context = browser.new_context(viewport={'width': width, 'height': 1000}, device_scale_factor=1, accept_downloads=True)
                        context.grant_permissions(['clipboard-read', 'clipboard-write'], origin=origin)
                        context.add_init_script("localStorage.setItem('cortex.ui.locale'," + json.dumps(locale) + ");localStorage.setItem('cortex.ui.theme'," + json.dumps(theme) + ");")
                        page = context.new_page()
                        responses = []
                        context.on('response', lambda r: responses.append({'url': r.url, 'status': r.status}) if '/downloads/' in r.url else None)
                        page.goto(origin, wait_until='networkidle')
                        page.wait_for_timeout(1200)
                        page.evaluate("document.querySelector('flt-semantics-placeholder')?.click()")
                        # Exercise the actual generic Home CTA, independent of APK readiness.
                        hero = page.get_by_role('button', name=strings['downloadApp'], exact=True)
                        visible(page, hero, width); hero.click()
                        page.wait_for_url('**/v1/home/downloads')
                        page.go_back(); page.wait_for_timeout(200)
                        page.go_forward(); page.wait_for_timeout(200)
                        page.reload(wait_until='networkidle'); page.wait_for_timeout(1200)
                        page.evaluate("document.querySelector('flt-semantics-placeholder')?.click()")
                        if urlsplit(page.url).path != '/v1/home/downloads':
                            raise AssertionError('Canonical route did not persist')
                        page.evaluate("window.__auditOpen=[];window.__realOpen=window.open;window.open=function(...args){window.__auditOpen.push(String(args[0]));return window.__realOpen.apply(window,args);}")
                        # Flutter does not expose offscreen painted semantics until
                        # the actual download cards enter the scroll viewport.
                        page.mouse.move(width // 2, 600); page.mouse.wheel(0, 30000); page.wait_for_timeout(500)
                        direct = [strings['appleDownloadMac'], strings['appleDownloadIphone'], strings['appleDownloadIpad']]
                        page.screenshot(path=str(args.output / f'{locale}-{theme}-{width}-before-controls.png'))
                        (args.output / f'{locale}-{theme}-{width}-semantics.json').write_text(json.dumps(page.locator('[role], [aria-label]').evaluate_all("e=>e.map(n=>({tag:n.tagName,role:n.getAttribute('role'),label:n.getAttribute('aria-label'),text:n.textContent}))"),ensure_ascii=False,indent=2)+'\n')
                        for label in direct:
                            control = page.get_by_role('button', name=label, exact=True)
                            if control.count() != 1 or not control.is_enabled():
                                raise AssertionError('Expected exactly one enabled direct app action: ' + label + '; count=' + str(control.count()))
                        for rejected in ['appleManualIpa', 'appleMacDevelopmentDownload', 'appleOfficialChannel', 'appleOfficialUnavailable', 'appleAppStore', 'appleTestflight', 'appleMacDevelopmentStatus', 'appleManualIosStatus']:
                            label = strings[rejected]
                            if page.get_by_text(label, exact=True).count() or page.get_by_role('button', name=label, exact=True).count():
                                raise AssertionError('Rejected channel/label is still visible: ' + label)
                        if locale == 'en' and theme == 'light' and width == 1440:
                            copy_control = page.get_by_role('button', name=strings['cliCopy'], exact=True)
                            visible(page, copy_control, width); copy_control.click(); page.wait_for_timeout(200)
                            clipboard = page.evaluate('navigator.clipboard.readText()')
                            if clipboard != 'curl -fsSL https://cortex.asodya.com/install.sh | bash':
                                raise AssertionError('CLI copy did not place the actual installer on the clipboard')
                            (args.output / 'clipboard.json').write_text(json.dumps({'actual_clipboard': clipboard, 'real_pointer_copy': True}, indent=2) + '\n')
                            for platform in ['Linux', 'macOS', 'Android / Termux']:
                                chip = page.get_by_role('button', name=platform, exact=True)
                                if not chip.count(): chip = page.get_by_role('checkbox', name=platform, exact=True)
                                if not chip.count(): chip = page.get_by_text(platform, exact=True).first
                                visible(page, chip, width); chip.click(); page.wait_for_timeout(100)
                                for arch in ['ARM64 (.tar.gz)', 'x86_64 (.tar.gz)']:
                                    control = page.get_by_role('button', name=arch, exact=True)
                                    visible(page, control, width); control.click(); page.wait_for_timeout(250)
                            for label in direct:
                                control = page.get_by_role('button', name=label, exact=True)
                                visible(page, control, width); control.click(); page.wait_for_timeout(250)
                            opened = page.evaluate('window.__auditOpen')
                            expected = {f'https://api.asodya.com/apps/cortex/v1/downloads/cli/{system}-{arch}/tar.gz' for system in ['linux', 'macos', 'android'] for arch in ['arm64', 'x64']}
                            expected |= {'https://api.asodya.com/apps/cortex/v1/downloads/ios/manual.ipa', 'https://api.asodya.com/apps/cortex/v1/downloads/macos/development.zip'}
                            if not expected.issubset(set(opened)):
                                raise AssertionError('Actual app/CLI actions missed their API routes: ' + json.dumps(opened))
                            (args.output / 'binary-actions.json').write_text(json.dumps({'opened_urls': opened, 'responses': responses}, indent=2) + '\n')
                        android = page.get_by_role('button', name=strings['androidDownload'], exact=True)
                        visible(page, android, width)
                        if not args.root:
                            for _ in range(40):
                                if android.is_enabled(): break
                                page.wait_for_timeout(250)
                            else: raise AssertionError('Actual public Android APK did not enable after metadata')
                        android.locator('..').get_by_role('button', name=strings['androidInstallHelp'], exact=True).click()
                        page.wait_for_timeout(200)
                        page.screenshot(path=str(args.output / f'{locale}-{theme}-{width}-android-help.png'))
                        actual = page.locator('body').inner_text() + ' ' + str(page.locator('[aria-label]').evaluate_all("e=>e.map(n=>n.getAttribute('aria-label'))"))
                        if ' '.join(strings['androidHelpDetail'].split()) not in ' '.join(actual.split()):
                            raise AssertionError('Android installation copy missing')
                        page.get_by_role('button', name=strings['close'], exact=True).click()
                        page.mouse.move(width // 2, 600); page.mouse.wheel(0, 30000); page.wait_for_timeout(400)
                        page.screenshot(path=str(args.output / f'{locale}-{theme}-{width}-apple-options.png'))
                        if page.evaluate('document.documentElement.scrollWidth>window.innerWidth'):
                            raise AssertionError('Horizontal page overflow')
                        rows.append({'locale': locale, 'theme': theme, 'width': width, 'url': page.url, 'anonymous': True, 'served_exact_bundle': bool(args.root), 'real_public_site': not bool(args.root), 'nav_back_forward_refresh': True, 'direct_app_controls': direct, 'download_responses': responses})
                        (args.output / 'receipt.json').write_text(json.dumps({'cases': rows}, indent=2, ensure_ascii=False) + '\n')
                        context.close()
        finally:
            browser.close()
            if server: server.shutdown()


if __name__ == '__main__':
    main()
