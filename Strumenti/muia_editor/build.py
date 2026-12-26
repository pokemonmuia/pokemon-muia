# Unisce i sorgenti in una pagina sola: "Muia Editor.html" (da aprire da file) e, se c'è, la versione da installare in docs/editor/
import os, re, shutil, sys
os.chdir(os.path.dirname(os.path.abspath(__file__)))
r = lambda f: open('src/' + f, encoding='utf-8').read()
js = '\n'.join(r(f) for f in ('marshal.js', 'model.js', 'tileset.js', 'app.js', 'world.js'))
js = re.sub(r"if \(typeof module !== 'undefined'\).*\n?", '', js); assert '</script' not in js
page = r('index.html').replace('/*CSS*/', r('style.css')).replace('/*JS*/', js)
if len(sys.argv) > 1: open(sys.argv[1], 'w', encoding='utf-8').write(page)
web = '../../docs/editor'
if os.path.isdir('../../docs'):
    os.makedirs(web, exist_ok=True)
    head = '<link rel="manifest" href="manifest.webmanifest"><link rel="icon" href="icona-192.png"><meta name="robots" content="noindex"><meta name="theme-color" content="#2b2c31" media="(prefers-color-scheme:dark)"><meta name="theme-color" content="#f6f6f8">'
    open(web + '/index.html', 'w', encoding='utf-8').write(page.replace('</title>', '</title>' + head, 1))
    for f in os.listdir('web'): shutil.copy('web/' + f, web)
