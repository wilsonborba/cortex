#!/usr/bin/env python3
"""Real anonymous public UI audit; no network fixtures or account credentials."""
import argparse
import hashlib
import json
from pathlib import Path
from urllib.parse import urlsplit
from playwright.sync_api import sync_playwright


def visible(page, locator, width):
    page.bring_to_front()
    for _ in range(30):
        box=locator.bounding_box()
        if box and 90<=box['y'] and box['y']+box['height']<=920:return
        step=600 if box is None else max(-800,min(800,box['y']-350))
        page.mouse.move(width//2,600);page.mouse.wheel(0,step);page.wait_for_timeout(200)
    raise AssertionError('Control is not reachable on actual Flutter scroll surface')


def main():
    p=argparse.ArgumentParser(description=__doc__);p.add_argument('--output',required=True,type=Path);args=p.parse_args();args.output.mkdir(parents=True,exist_ok=True)
    source=Path(__file__).resolve().parents[1];rows=[];binary=[]
    with sync_playwright() as tool:
        browser=tool.chromium.launch(headless=True,executable_path='/usr/bin/google-chrome',args=['--no-sandbox'])
        try:
            for locale in ['en','pt_BR','th']:
                strings=json.loads((source/'lib/l10n'/f'app_{"pt" if locale=="pt_BR" else locale}.arb').read_text())
                for width in [390,1440]:
                    context=browser.new_context(viewport={'width':width,'height':1000},device_scale_factor=1,accept_downloads=True)
                    context.add_init_script("localStorage.setItem('cortex.ui.locale',"+json.dumps(locale)+");localStorage.setItem('cortex.ui.theme','light');")
                    page=context.new_page();opened=[];responses=[]
                    context.on('response',lambda r:responses.append({'url':r.url,'status':r.status}) if '/downloads/' in r.url else None)
                    page.goto('https://cortex.asodya.com/',wait_until='networkidle');page.wait_for_timeout(1500)
                    page.evaluate("document.querySelector('flt-semantics-placeholder')?.click()");page.wait_for_timeout(200)
                    if width<1000:page.get_by_role('button',name=strings['menu'],exact=True).click()
                    page.get_by_text(strings['downloads'],exact=True).click();page.wait_for_url('**/v1/home/downloads');page.wait_for_timeout(800)
                    page.go_back();page.wait_for_timeout(500);page.go_forward();page.wait_for_timeout(500)
                    page.reload(wait_until='networkidle');page.wait_for_timeout(1200);page.evaluate("document.querySelector('flt-semantics-placeholder')?.click()")
                    if urlsplit(page.url).path!='/v1/home/downloads':raise AssertionError('Canonical route did not persist')
                    page.evaluate("window.__auditOpen=[];window.__realOpen=window.open;window.open=function(...args){window.__auditOpen.push(String(args[0]));return window.__realOpen.apply(window,args);}")
                    if locale=='en' and width==1440:
                        # Actual clicks and real anonymous network navigation.
                        # Download bytes remain ephemeral; no owner data exists.
                        for platform in ['Linux','macOS','Android / Termux']:
                            chip=page.get_by_role('button',name=platform,exact=True)
                            if not chip.count():chip=page.get_by_role('checkbox',name=platform,exact=True)
                            if not chip.count():chip=page.get_by_text(platform,exact=True).first
                            visible(page,chip,width);chip.click();page.wait_for_timeout(150)
                            for architecture in ['ARM64 (.tar.gz)','x86_64 (.tar.gz)']:
                                control=page.get_by_role('button',name=architecture,exact=True);visible(page,control,width);control.click();page.wait_for_timeout(300)
                        for title in [strings['appleMacDevelopmentDownload'],strings['appleManualIpa']]:
                            controls=page.get_by_role('button',name=title,exact=True)
                            indexes=[0] if title==strings['appleMacDevelopmentDownload'] else [0,1]
                            for index in indexes:
                                control=controls.nth(index);visible(page,control,width);control.click();page.wait_for_timeout(400)
                        opened=page.evaluate('window.__auditOpen')
                        for url in opened:
                            if '/downloads/' in url and not url.startswith('https://api.asodya.com/apps/cortex/v1/downloads/'):
                                raise AssertionError('Binary action left the app-scoped API')
                        expected={f'https://api.asodya.com/apps/cortex/v1/downloads/cli/{system}-{arch}/tar.gz' for system in ['linux','macos','android'] for arch in ['arm64','x64']}
                        expected|={'https://api.asodya.com/apps/cortex/v1/downloads/ios/manual.ipa','https://api.asodya.com/apps/cortex/v1/downloads/macos/development.zip'}
                        if not expected.issubset(set(opened)):raise AssertionError('An actual download control did not open its expected API URL: '+json.dumps(opened))
                        binary=opened
                    (args.output/f'{locale}-{width}-binary-actions.json').write_text(json.dumps({'opened_urls':opened,'responses':responses},indent=2)+'\n')
                    candidates=page.get_by_role('button',name=strings['androidInstallHelp'],exact=True)
                    heading=page.get_by_text(strings['androidInstallTitle'],exact=True).bounding_box()
                    if not heading:raise AssertionError('Android section heading missing')
                    scoped=[(candidate.bounding_box(),index) for index,candidate in enumerate(candidates.all())]
                    scoped=[(box['y']-heading['y'],index) for box,index in scoped if box and box['y']>=heading['y']]
                    distance,index=min(scoped)
                    if distance>600:raise AssertionError('Help control is outside Android section')
                    help_button=candidates.nth(index);visible(page,help_button,width);help_button.click();page.wait_for_timeout(400)
                    page.screenshot(path=str(args.output/f'{locale}-{width}-android-help.png'))
                    body=page.locator('body').inner_text()+' '+str(page.locator('[aria-label]').evaluate_all("e=>e.map(n=>n.getAttribute('aria-label'))"))
                    if ' '.join(strings['androidHelpDetail'].split()) not in ' '.join(body.split()):raise AssertionError('Released Android help text missing from actual public UI')
                    (args.output/f'{locale}-{width}-copy-check.json').write_text(json.dumps({'android_copy_checked':True,'url':page.url},indent=2)+'\n')
                    page.get_by_role('button',name=strings['close'],exact=True).click()
                    page.mouse.move(width//2,600);page.mouse.wheel(0,30000);page.wait_for_timeout(300)
                    page.screenshot(path=str(args.output/f'{locale}-{width}-apple-options.png'))
                    visible_text=page.locator('body').inner_text()+' '+str(page.locator('[aria-label]').evaluate_all("e=>e.map(n=>n.getAttribute('aria-label'))"))
                    if 'iPhone / iOS' not in visible_text or 'iPad / iPadOS' not in visible_text:raise AssertionError('Independent iOS options missing')
                    rows.append({'locale':locale,'width':width,'url':page.url,'real_public_site':True,'anonymous':True,'fixture':False,'nav_back_forward_refresh':True,'android_copy_checked':True,'opened_binary_urls':opened,'download_responses':responses})
                    (args.output/'receipt.json').write_text(json.dumps({'source':'e554d447599378f922ea7a64c3ea7863098a245f','cases':rows,'real_clicked_binary_urls':binary},indent=2)+'\n')
                    context.close()
        finally:browser.close()
    (args.output/'receipt.json').write_text(json.dumps({'source':'e554d447599378f922ea7a64c3ea7863098a245f','cases':rows,'real_clicked_binary_urls':binary},indent=2)+'\n')


if __name__=='__main__':main()
