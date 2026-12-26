#!/usr/bin/env bash
# Provera za vežbu – pokreće se iz root direktorijuma projekta:
#   chmod +x checkit-knjige.sh
#   sudo ./checkit-knjige.sh pg20220043
U="$(printf '%s' "${1:-}" | tr '[:upper:]' '[:lower:]')"
if ! [[ "$U" =~ ^[a-z]{2}[0-9]{8}$ ]]; then
  echo "Upotreba: sudo $0 <username>   (dva slova i osam cifara, npr. pg20220043)"
  exit 1
fi
python3 - "$U" <<'PY'
import http.cookiejar, json, os, re, subprocess, sys, urllib.error, urllib.request, zipfile
U = sys.argv[1]
IME = "Knjige (test 24.12.)"; BAZA = "knjige"; PORT = 8080
URL = f"http://localhost:{PORT}"
APP, DB, IMG = "knjige-app", "knjige-baza", "knjige-web"
B = {i: 0.0 for i in range(1, 10)}
FALI = {i: [] for i in B}
def run(*a, t=30):
    try:
        r = subprocess.run(a, capture_output=True, text=True, timeout=t, env={**os.environ, "GIT_TERMINAL_PROMPT": "0"})
        return r.stdout.strip() if r.returncode == 0 else ""
    except Exception:
        return ""
def ok(n, poeni, uslov, opis):
    if uslov: B[n] += poeni
    else: FALI[n].append(opis)
# tekst se poredi i sa i bez naših slova (č ili c, đ ili dj ...), jer VM ima samo englesku tastaturu
def slova(t):
    for a, b in ("čc", "ćc", "žz", "šs", "đd", "ČC", "ĆC", "ŽZ", "ŠS", "ĐD"): t = t.replace(a, b)
    return t.replace("dj", "d").replace("Dj", "D")
class Tekst(str):
    def __contains__(self, x): return slova(x) in slova(str(self))
def citaj(p):
    try: return open(p, encoding="utf-8").read()
    except OSError: return ""
def sql(q): return run("docker", "exec", DB, "psql", "-U", "student", "-d", BAZA, "-tAc", q)
def klijent(): return urllib.request.build_opener(urllib.request.HTTPCookieProcessor(http.cookiejar.CookieJar()))
def zahtev(metoda, putanja, telo=None, k=None):
    r = urllib.request.Request(URL + putanja, method=metoda, data=None if telo is None else json.dumps(telo).encode(), headers={"Content-Type": "application/json"})
    try:
        with (k or klijent()).open(r, timeout=40) as o: st, t = o.status, o.read().decode("utf-8", "replace")
    except urllib.error.HTTPError as e: st, t = e.code, e.read().decode("utf-8", "replace")
    except Exception: return 0, None
    try: return st, json.loads(t)
    except ValueError: return st, t
def strana(p, k=None):
    st, t = zahtev("GET", p, k=k)
    t = t if isinstance(t, str) else ""
    # samo vidljiv tekst: bez skripti, komentara i tagova
    t = re.sub(r"(?s)<script.*?</script>|<!--.*?-->", "", t)
    return re.sub(r"\s+", " ", re.sub(r"<[^>]+>", " ", t)).replace("&quot;", '"').replace("&amp;", "&")
def greska(o, tekst): return isinstance(o[1], dict) and slova(str(o[1].get("error"))) == slova(tekst)
def ima_gresku(o): return isinstance(o[1], dict) and bool(o[1].get("error"))
def kolone(t):
    r = {}
    for l in sql(f"SELECT column_name||'|'||data_type||'|'||is_nullable||'|'||coalesce(character_maximum_length::text,'')||'|'||coalesce(column_default,'') FROM information_schema.columns WHERE table_name='{t}'").splitlines():
        p = l.split("|"); r[p[0]] = p[1:]
    return r
def fk(t): return set(sql(f"SELECT ccu.table_name FROM information_schema.table_constraints tc JOIN information_schema.constraint_column_usage ccu ON tc.constraint_name=ccu.constraint_name WHERE tc.table_name='{t}' AND tc.constraint_type='FOREIGN KEY'").split())
def klijentska(p, *delovi):
    t = citaj(p)
    return bool(re.search(r"^\s*['\"]use client['\"]", t)) and all(re.search(d, t) for d in delovi)


print(f"PROVERA – {IME} – {U}\nDirektorijum: {os.getcwd()}\n")
M = {1: 2, 2: 3, 3: 3, 4: 4, 5: 2, 6: 2, 7: 2, 8: 2, 9: 5}
def bez(t): return re.sub(r"(?s)/\*.*?\*/|(?m:^[ \t]*//[^\n]*$)", "", t)
# preduslovi: grana, commit, aplikacija radi
G = ("git", "-c", "safe.directory=*"); grana = f"{U}-resenje"
na = run(*G, "rev-parse", "--abbrev-ref", "HEAD") == grana
n = run(*G, "rev-list", "--count", f"main..{grana}"); n = int(n) if n.isdigit() else 0
radi = all(run("docker", "inspect", "-f", "{{.State.Running}}", x) == "true" for x in (APP, DB)) and zahtev("GET", "/")[0] == 200
PRE = [o for u, o in ((na, f"nisi na grani {grana}"), (n >= 1, f"nema nijednog commit-a na grani {grana}"), (radi, f"aplikacija nije pokrenuta ({APP}, {DB}, localhost:{PORT})")) if not u]
# 1 Dockerfile
d = citaj("Dockerfile")
def red(r):
    m = re.search(r"(?im)^\s*" + r, d)
    return m.start() if m else -1
p1, p2, p3 = red(r"COPY\s+.*package"), red(r"RUN\s+npm\s+(install|ci)"), red(r"COPY\s+\.\s+\.")
ok(1, 1, 0 <= p1 < p2 < p3, "RUN npm install između dva COPY")
ok(1, .5, red(r"EXPOSE\s+3000") >= 0, "EXPOSE 3000")
ok(1, .5, red(r'CMD\s*\[\s*"npm"\s*,\s*"run"\s*,\s*"dev"\s*\]') >= 0, "CMD kao niz")
# 2 compose.yaml
try: c = json.loads(run("docker", "compose", "config", "--format", "json") or "{}")
except ValueError: c = {}
s = c.get("services", {}); w = s.get("web", {}); b = s.get("database", {})
ok(2, 1, any(str(p.get("published")) == str(PORT) and str(p.get("target")) == "3000" for p in w.get("ports") or []), f"port {PORT} na 3000")
ok(2, .5, re.search(r"(?m)^\s*-?\s*(env_file:\s*)?(path:\s*)?(\./)?env/web\.env", citaj("compose.yaml")), "env fajl servisa web")
ok(2, .5, ((w.get("depends_on") or {}).get("database") or {}).get("condition") == "service_healthy", "web čeka da baza bude zdrava")
ok(2, 1, any(v.get("source") == "knjige-pgdata" and v.get("target") == "/var/lib/postgresql/data" for v in b.get("volumes") or []) and "knjige-pgdata" in (c.get("volumes") or {}), "volumen knjige-pgdata")
# 3-4 rute
if radi:
    X, NEMA = "00000000-0000-0000-0000-000000000b99", "00000000-0000-0000-0000-000000000fff"
    sql("ALTER TABLE IF EXISTS books_provera RENAME TO books")
    sql(f"DELETE FROM books WHERE id='{X}'"); sql(f"INSERT INTO books (id, title, author, year) VALUES ('{X}', 'AAA provera', 'Test', 2000)")
    st, d = zahtev("GET", "/api/books"); d = d if st == 200 and isinstance(d, list) else []
    ok(3, 1, bool(d) and {"id", "title", "author", "year"} <= set(d[0]), "GET: 200 i niz knjiga sa id, title, author, year")
    ok(3, 1, bool(d) and [i.get("id") for i in d] == sql("SELECT id FROM books ORDER BY title").split(), "GET: sve knjige, sortirane po naslovu")
    o = zahtev("DELETE", f"/api/books/{NEMA}")
    ok(4, 1, o[0] == 404 and greska(o, "Knjiga ne postoji"), "DELETE: 404 i tačna poruka")
    o = zahtev("DELETE", f"/api/books/{X}")
    ok(4, 1, o[0] == 200 and isinstance(o[1], dict) and o[1].get("message") == "Knjiga je obrisana", "DELETE: 200 i tačna poruka")
    ok(4, 1, o[0] == 200 and sql(f"SELECT count(*) FROM books WHERE id='{X}'") == "0", "DELETE: knjiga obrisana iz baze")
    sql(f"DELETE FROM books WHERE id='{X}'")
    # greška u bazi: tabela se nakratko preimenuje, pa vrati
    try:
        sql("ALTER TABLE books RENAME TO books_provera")
        o = zahtev("GET", "/api/books"); ok(3, 1, o[0] == 500 and greska(o, "Greška pri učitavanju knjiga"), "GET: 500 i tačna poruka")
        o = zahtev("DELETE", f"/api/books/{NEMA}"); ok(4, 1, o[0] == 500 and greska(o, "Greška pri brisanju knjige"), "DELETE: 500 i tačna poruka")
    finally: sql("ALTER TABLE books_provera RENAME TO books")
else:
    for i in (3, 4): FALI[i].append("aplikacija nije pokrenuta")
# 5-8 frontend, po kodu
t = bez(citaj("src/components/BooksClient.tsx")); k = bez(citaj("src/components/BookCard.tsx"))
def telo_f(ime):
    m = re.search(rf"const {ime}\b.*?\n    \}};", t, re.S)
    return m.group(0) if m else ""
L, D = telo_f("handleLoad"), telo_f("handleDelete")
ok(5, 1, re.search(r"\[\s*books\s*,\s*setBooks\s*\]\s*=\s*useState", t), "useState za books")
ok(5, 1, re.search(r"useEffect\(\s*\(\)\s*=>\s*\{[^}]*handleLoad\(\)", t), "useEffect poziva handleLoad")
ok(6, 1, re.search(r"fetch\(\s*[\"'`]/api/books[\"'`]", L) and "setBooks(" in L, "handleLoad: fetch i setBooks")
ok(6, 1, re.search(r"\.ok\b|\.status\b", L) and "setError(" in L, "handleLoad: obrada greške")
ok(7, 1, "/api/books/" in D and "DELETE" in D and re.search(r"setBooks\([\s\S]*\.filter\(", D), "handleDelete: DELETE i prev.filter")
ok(7, 1, re.search(r"\.ok\b|\.status\b", D) and "setError(" in D, "handleDelete: obrada greške")
ok(8, 1, re.search(r"onDelete\s*:", k) and re.search(r"onClick=\{[^}]*onDelete", k) and "Obriši" in Tekst(k), "BookCard: prop onDelete i dugme Obriši")
ok(8, 1, re.search(r"books\.map\(", t) and re.search(r"<BookCard[\s\S]*onDelete=\{[\s\S]*handleDelete", t), "BooksClient: BookCard za svaku knjigu, sa onDelete")
# 9 Git
ok(9, 2, na, f"trenutna grana {grana}")
ok(9, 2, n >= 1, "bar jedan commit")
ok(9, 1, na and n >= 1 and not run(*G, "status", "--porcelain", "-uno"), "sve izmene su u commit-u")
R = ["=" * 60, f"SUMARNA PROVERA – {IME} – {U}", "=" * 60]
for i in B:
    if i in (1, 3, 9): R.append({1: "Docker", 3: "Next.js", 9: "Git"}[i])
    R.append(f"  Zahtev {i}: {B[i]:.2f} / {M[i]:.2f}" + (" - OK" if not FALI[i] else " - proveriti: " + "; ".join(FALI[i])))
R += ["-" * 60, f"Docker {B[1]+B[2]:.2f} / 5   Next.js {sum(B[i] for i in range(3,9)):.2f} / 15   Git {B[9]:.2f} / 5"]
if PRE: R += ["PREDUSLOV NIJE ISPUNJEN, rad se ne ocenjuje: " + "; ".join(PRE), "UKUPNO: 0.00 / 25.00"]
else: R += [f"UKUPNO: {sum(B.values()):.2f} / 25.00"]
print("\n".join(R))
PY
