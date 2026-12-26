#!/usr/bin/env python3
"""Prepara i script del zogo za compilai per la versione web (avvio più svelto).

    python3 Strumenti/precompila_script.py <cartela del sito /gioca/ za fata>

La cartela xe quela che vien publicada (index.html, mkxp-z_libretro.wasm,
pokemon-muia.mkxpz...): xe el artefato "gioca" del workflow, o una copia del sito.
Vol python3 con playwright e un Chrome. El motore vero parti in Chrome, compila i
script de Data/Scripts.rxdata e Data/PluginScripts.rxdata e el risultato finissi in
web/motore/script_essentials.dat e web/motore/script_plugin.dat (da committar).

Quando rifarlo: dopo Strumenti/aggiorna_motore.sh (obligatorio, se no no i serve
più) e ogni tanto, quando i plugin xe cambiai tanto. Se no se lo rifà no se rompi
gnente: i script cambiai vien compilai all'avvio come sempre. Come che vien
doprai: web/gioca/script_pronti.rb.
"""
import base64, functools, http.server, os, re, shutil, subprocess, sys, tempfile, threading, time, zipfile

REPO = os.path.dirname(os.path.dirname(os.path.abspath(__file__)))

PREPARA = r'''
require "zlib"
require "digest"
data, fora = ARGV
lista = Marshal.load(File.binread(data + "/Scripts.rxdata"))
abort "Data/Scripts.rxdata no xe quel de Essentials" if lista.length < 10
da_far = [[], []]
lista.each_with_index do |s, i|
  da_far[0] << [format("%03d:%s", i, s[1].dup.force_encoding("UTF-8")), Zlib::Inflate.inflate(s[2])]
end
Marshal.load(File.binread(data + "/PluginScripts.rxdata")).each do |pl|
  pl[2].each do |scr|
    da_far[1] << ["[#{pl[0]}] #{scr[0].gsub("\\", '/').split('/')[-1]}",
                  Zlib::Inflate.inflate(scr[1]).force_encoding("UTF-8").gsub("\t", "  ")]
  end
end
da_far.each { |g| g.map! { |n, c| [Digest::SHA256.hexdigest(n.b + "\0".b + c.b), n, c.b] } }
File.binwrite(fora + "/DaCompilar.dat", Marshal.dump(da_far))
codice = <<'RUBY'
begin
  gruppi = load_data("Data/DaCompilar.dat")
  gruppi.each_with_index do |g, n|
    fati = {}
    g.each do |sha, nome, codice|
      codice = codice.dup.force_encoding(Encoding::UTF_8)
      fati[sha] = RubyVM::InstructionSequence.compile(codice, nome, nome, 1).to_binary
    end
    dati = [Marshal.dump([RUBY_VERSION + " " + RUBY_PLATFORM, fati])].pack("m0")
    dati = [Zlib::Deflate.deflate(dati.unpack1("m0"), 9)].pack("m0")
    tochi = dati.scan(/.{1,1500}/)
    tochi.each_with_index { |t, i| System.puts("PRONTO #{n} #{i} #{tochi.length} #{t} FIN") }
  end
  System.puts("PRONTO TUTO")
rescue Exception
  System.puts("PRONTO EROR #{$!.class} #{$!.message}")
end
loop { Graphics.update }
RUBY
File.binwrite(fora + "/Scripts.rxdata", Marshal.dump([[1, "Compila", Zlib::Deflate.deflate(codice)]]))
'''

SALVA = r'''
require "zlib"
grezo, motore, uscita = ARGV
ruby, fati = Marshal.load(Zlib::Inflate.inflate(File.binread(grezo)))
File.binwrite(uscita, Zlib::Deflate.deflate(Marshal.dump({ motore: motore, ruby: ruby, script: fati }), 9))
puts "#{uscita}: #{fati.length} script, #{File.size(uscita) / 1024} KB (Ruby #{ruby})"
'''


def main():
    if len(sys.argv) != 2:
        sys.exit(__doc__)
    from playwright.sync_api import sync_playwright
    sito = os.path.abspath(sys.argv[1])
    tmp = tempfile.mkdtemp()
    prova = os.path.join(tmp, "gioca")
    shutil.copytree(sito, prova)
    # El motore ga de esser propio quel che se publica
    subprocess.check_call(["sha256sum", "--quiet", "-c", os.path.join(REPO, "web/motore/SHA256SUMS")], cwd=prova)
    motore = re.search(r"([0-9a-f]{64})\s+\S*\.wasm", open(os.path.join(REPO, "web/motore/SHA256SUMS")).read())[1]
    subprocess.check_call(["ruby", "-e", PREPARA, os.path.join(REPO, "Data"), tmp])
    pac = os.path.join(prova, "pokemon-muia.mkxpz")
    with zipfile.ZipFile(pac) as s, zipfile.ZipFile(pac + ".n", "w", zipfile.ZIP_DEFLATED) as o:
        for i in s.infolist():
            if i.filename.endswith("Data/Scripts.rxdata"):
                o.write(os.path.join(tmp, "Scripts.rxdata"), i.filename)
                o.write(os.path.join(tmp, "DaCompilar.dat"), i.filename.replace("Scripts.rxdata", "DaCompilar.dat"))
            else:
                o.writestr(i, s.read(i))
    os.replace(pac + ".n", pac)

    class H(http.server.SimpleHTTPRequestHandler):
        def log_message(self, *a):
            pass

    srv = http.server.ThreadingHTTPServer(("127.0.0.1", 0), functools.partial(H, directory=prova))
    threading.Thread(target=srv.serve_forever, daemon=True).start()
    tochi, stato = [{}, {}], {}

    def riga(m):
        t = m.text
        if "PRONTO" not in t:
            return
        r = re.search(r"PRONTO (\d+) (\d+) (\d+) (\S+) FIN", t)
        if r:
            tochi[int(r[1])][int(r[2])] = r[4]
            stato[int(r[1])] = int(r[3])
        elif "PRONTO TUTO" in t:
            stato["fin"] = True
        elif "PRONTO EROR" in t:
            stato["eror"] = t

    with sync_playwright() as p:
        chrome = next((c for c in ("/opt/pw-browsers/chromium", "/usr/bin/google-chrome") if os.path.exists(c)), None)
        b = p.chromium.launch(executable_path=chrome, args=["--use-gl=angle", "--use-angle=swiftshader", "--enable-unsafe-swiftshader", "--no-proxy-server"])
        g = b.new_page(viewport=dict(width=512, height=384))
        g.on("console", riga)
        g.goto(f"http://localhost:{srv.server_address[1]}/index.html")
        g.wait_for_function("getComputedStyle(document.getElementById('start-button')).display=='flex'", timeout=60000)
        g.click("#start-button .play")
        t = time.time()
        while time.time() - t < 180 and not (stato.get("fin") or stato.get("eror")):
            g.wait_for_timeout(500)
        b.close()
    if not stato.get("fin"):
        sys.exit("No xe riussì: " + str(stato.get("eror", "el motore no ga risposto")))
    for n, nome in enumerate(("script_essentials.dat", "script_plugin.dat")):
        if len(tochi[n]) != stato[n]:
            sys.exit(f"Manca tochi de {nome}: {len(tochi[n])} su {stato[n]}")
        grezo = os.path.join(tmp, nome)
        open(grezo, "wb").write(base64.b64decode("".join(tochi[n][i] for i in range(stato[n]))))
        subprocess.check_call(["ruby", "-e", SALVA, grezo, motore, os.path.join(REPO, "web/motore", nome)])
    shutil.rmtree(tmp)


main()
