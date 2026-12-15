#!/usr/bin/env python3
"""Render exact optimized web bytes with labelled local channel fixtures only."""
import argparse
import functools
import http.server
import json
from pathlib import Path
import threading
from urllib.parse import urlsplit
from playwright.sync_api import sync_playwright


def main():
    parser=argparse.ArgumentParser(description=__doc__)
    parser.add_argument('--root',required=True,type=Path)
    parser.add_argument('--output',type=Path,default=Path.home()/'.cache/cortex-apple-web-proof')
    args=parser.parse_args();args.output.mkdir(parents=True,exist_ok=True)
    class SpaHandler(http.server.SimpleHTTPRequestHandler):
        def do_GET(self):
            if urlsplit(self.path).path.startswith('/v1/'):
                self.path='/index.html'
            super().do_GET()
    handler=functools.partial(SpaHandler,directory=str(args.root))
    server=http.server.ThreadingHTTPServer(('127.0.0.1',0),handler)
    threading.Thread(target=server.serve_forever,daemon=True).start()
    origin=f'http://127.0.0.1:{server.server_port}'
    rows=[]
    with sync_playwright() as p:
        browser=p.chromium.launch(headless=True,executable_path='/usr/bin/google-chrome',args=['--no-sandbox'])
        try:
            for locale in ['en','pt_BR','th']:
                for theme in ['light']:
                    for width in [390,1440]:
                        for state in ['disabled']:
                            context=browser.new_context(viewport={'width':width,'height':1000},device_scale_factor=1)
                            context.add_init_script(f"localStorage.setItem('cortex.ui.locale',{json.dumps(locale)});localStorage.setItem('cortex.ui.theme',{json.dumps(theme)});")
                            requests=[]
                            def reply(route):
                                url=route.request.url;requests.append({'method':route.request.method,'path':url.split('api.asodya.com')[-1]})
                                headers={'access-control-allow-origin':origin,'access-control-allow-credentials':'true','content-type':'application/json'}
                                if route.request.method=='OPTIONS':
                                    route.fulfill(status=204,headers={**headers,'access-control-allow-methods':'GET,HEAD,OPTIONS','access-control-allow-headers':'*'});return
                                platform=url.rsplit('/',1)[-1]
                                if '/downloads/' in url and platform in ['macos-arm64','macos-x64','ios']:
                                    if state=='error':route.fulfill(status=503,headers=headers,body=json.dumps({'error':'apple_release_unavailable'}));return
                                    data={'platform':platform,'available':state=='verified-fixture'}
                                    if state=='verified-fixture':
                                        data.update(version='2.9.2',build_number=24)
                                        if platform=='ios':data.update(distribution='testflight',install_url='https://testflight.apple.com/join/1234ABCD')
                                        else:data.update(distribution='developer_id_notarized',size_bytes=100,sha256='a'*64,download_path=f'/apps/cortex/v1/downloads/{platform}/zip',filename='cortex-macos-universal.zip')
                                    route.fulfill(status=200,headers=headers,body=json.dumps({'message':'','data':data}));return
                                if '/downloads/android' in url:route.fulfill(status=200,headers=headers,body=json.dumps({'data':{'available':False}}));return
                                if '/user/info/' in url:route.fulfill(status=403,headers=headers,body=json.dumps({'detail':'Missing Authentications Parameters...'}));return
                                route.fulfill(status=200,headers=headers,body=json.dumps({'data':{}}))
                            context.route('https://api.asodya.com/**',reply)
                            page=context.new_page();page.goto(origin,wait_until='networkidle');page.wait_for_timeout(2000)
                            placeholder=page.locator('flt-semantics-placeholder')
                            if placeholder.count():page.evaluate("document.querySelector('flt-semantics-placeholder')?.click()")
                            downloads={'en':'Downloads','pt_BR':'Downloads','th':'ดาวน์โหลด'}[locale]
                            if width<1000:
                                menu={'en':'Menu','pt_BR':'Menu','th':'เมนู'}[locale]
                                page.get_by_role('button',name=menu,exact=True).click()
                            page.get_by_text(downloads,exact=True).click()
                            page.wait_for_url('**/v1/home/downloads')
                            page.wait_for_timeout(1000)
                            requests.clear()
                            page.reload(wait_until='networkidle')
                            page.wait_for_timeout(1200)
                            page.evaluate("document.querySelector('flt-semantics-placeholder')?.click()")
                            language='pt' if locale=='pt_BR' else locale
                            copy=json.loads((Path(__file__).resolve().parents[1]/'lib/l10n'/f'app_{language}.arb').read_text())
                            candidates=page.get_by_role('button',name=copy['androidInstallHelp'],exact=True)
                            heading=page.get_by_text(copy['androidInstallTitle'],exact=True).bounding_box()
                            if not heading:raise AssertionError('Android section heading missing')
                            scoped=[(candidate.bounding_box(),index) for index,candidate in enumerate(candidates.all())]
                            scoped=[(box['y']-heading['y'],index) for box,index in scoped if box and box['y']>=heading['y']]
                            distance,index=min(scoped)
                            if distance>600:raise AssertionError('Help control is outside Android section')
                            help_button=candidates.nth(index)
                            for attempt in range(20):
                                box=help_button.bounding_box()
                                if box and 90<=box['y'] and box['y']+box['height']<=920:break
                                delta=600 if box is None else max(-800,min(800,box['y']-350))
                                page.mouse.move(width//2,600);page.mouse.wheel(0,delta);page.wait_for_timeout(250)
                            else:raise AssertionError('Android help not reachable on actual Flutter scroll surface')
                            help_button.click();page.wait_for_timeout(400)
                            # Flutter may expose AlertDialog with alertdialog
                            # semantics. Verify the actual visible copy, not one role.
                            page.screenshot(path=str(args.output/f'{locale}-{width}-help-open.png'))
                            actual=page.locator('body').inner_text()+' '+str(page.locator('[aria-label]').evaluate_all("elements=>elements.map(e=>e.getAttribute('aria-label'))"))
                            if ' '.join(copy['androidHelpDetail'].split()) not in ' '.join(actual.split()):raise AssertionError('Final Android installation copy not rendered')
                            page.screenshot(path=str(args.output/f'{locale}-{width}-final-android-help.png'))
                            page.get_by_role('button',name=copy['close'],exact=True).click();page.wait_for_timeout(200)
                            if state=='disabled':
                                page.screenshot(path=str(args.output/f'{locale}-{theme}-{width}-downloads-cli.png'))
                            page.mouse.move(width//2,600);page.mouse.wheel(0,30000);page.wait_for_timeout(1000)
                            if width<600:page.mouse.wheel(0,-300);page.wait_for_timeout(500)
                            # This label is deliberately outside the product UI.
                            page.evaluate("""() => {const e=document.createElement('div');e.textContent='ISOLATED CHANNEL FIXTURE - NO PRODUCTION RELEASE';Object.assign(e.style,{position:'fixed',top:'0',left:'0',right:'0',zIndex:'2147483647',background:'#ffeb3b',color:'#111',font:'bold 12px sans-serif',padding:'5px',pointerEvents:'none'});document.body.append(e);} """)
                            name=f'{locale}-{theme}-{width}-{state}'
                            page.screenshot(path=str(args.output/(name+'.png')))
                            semantic=page.locator('body').inner_text()+' '+str(page.locator('[aria-label]').evaluate_all("elements=>elements.map(e=>e.getAttribute('aria-label'))"))
                            expected_label={'en':'Download for Mac','pt_BR':'Baixar para Mac','th':'ดาวน์โหลดสำหรับ Mac'}[locale]
                            buttons=page.get_by_role('button',name=expected_label,exact=True)
                            if buttons.count()!=2: raise AssertionError(f'Actual Apple controls missing: {name}')
                            for button in buttons.all():
                                if button.is_enabled()!=(state=='verified-fixture'): raise AssertionError(f'Incorrect actual button readiness: {name}')
                            apple_requests=[r for r in requests if r['path'].rsplit('/',1)[-1] in ['macos-arm64','macos-x64','ios']]
                            for title in ['iPhone / iOS','iPad / iPadOS']:
                                if title not in semantic: raise AssertionError(f'Missing independent system card: {title}')
                            if len(apple_requests)!=3: raise AssertionError(f'Expected three actual availability reads: {name}')
                            if state=='error':
                                retry={'en':'Retry','pt_BR':'Tentar de novo','th':'ลองอีกครั้ง'}[locale]
                                # Move the Flutter scroll surface, not just the
                                # off-screen HTML semantics proxy used by locators.
                                page.mouse.move(width//2,600)
                                page.mouse.wheel(0,30000)
                                page.wait_for_timeout(500)
                                retry_button=page.get_by_role('button',name=retry,exact=True)
                                bounds=retry_button.bounding_box()
                                if not bounds or bounds['y']<0 or bounds['y']+bounds['height']>1000:
                                    raise AssertionError('Retry is not inside the actual viewport: '+str(bounds))
                                retry_button.click()
                                page.wait_for_timeout(1000)
                                if len([r for r in requests if r['path'].rsplit('/',1)[-1] in ['macos-arm64','macos-x64','ios']])!=6: raise AssertionError('Retry did not repeat each availability read: '+json.dumps(requests))

                            rows.append({'name':name,'locale':locale,'theme':theme,'viewport':width,'state':state,'fixture':True,'real_optimized_bundle':True,'requests':requests,'semantic_labels':semantic[-4000:]})
                            context.close()
        finally:browser.close();server.shutdown()
    (args.output/'receipt.json').write_text(json.dumps(rows,indent=2,ensure_ascii=False)+'\n')

if __name__=='__main__':main()
