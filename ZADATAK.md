# Test 24.12. – Knjige (rekonstrukcija)

Prema prepričavanju studenta sa prvog testa. Projekat, tekst i raspodela poena su naši. · Vreme za izradu: 60 minuta

## Preduslovi

1. `username` je u formatu xyaaaabbbb (x – prvo slovo imena, y – prvo slovo prezimena, aaaa – godina upisa, bbbb – broj indeksa). Primer: **pg20220043**. Gde god u tekstu piše **username**, uneti svoj.
2. Podesiti ime i email za Git, pa klonirati strukturu projekta:

   ```bash
   git config --global user.name "Ime Prezime"
   git config --global user.email "email@student.fon.bg.ac.rs"
   git clone https://github.com/aleksawashere/p3-zadatak15-knjige.git
   ```

3. **Rad se ocenjuje samo ako:**
   1. postoji grana **username-resenje** i na njoj **bar jedan commit**
   2. aplikacija je dokerizovana i pokrenuta u trenutku provere
4. Potrebne informacije:
   1. Port kontejnera aplikacije: 3000
   2. Port na lokalnoj mašini: 8080
   3. Port baze u kontejneru: 5432 (ne otvara se na lokalnoj mašini)
   4. Tabela books i migracija već postoje. Tip BookDto (id, title, author, year) je u `src/shared/types.ts`.
5. **NAPOMENE:** Kod se **samo dopisuje** ispod komentara ZAHTEV n. Postojeći kod, imena i komentari se **ne menjaju i ne brišu**.
6. **Uspešno urađen zadatak će imati: 1 imidž, 2 kontejnera, 1 imenovani volumen i 1 mrežu**
7. **Nakon završenog zadatka:**
   1. Pokrenuti skriptu checkit-knjige.sh komandom

      ```bash
      chmod +x checkit-knjige.sh
      sudo ./checkit-knjige.sh username
      ```

   2. Primer: **sudo ./checkit-knjige.sh pg20220043**

## Zahtevi

### Docker (5 poena)

**Zahtev 1** (2 p.) Dopuniti **Dockerfile**: instalirati pakete, dokumentovati port aplikacije i pokrenuti **npm run dev** (oblik niza).

**Zahtev 2** (3 p.) Dopuniti **compose.yaml** i pokrenuti aplikaciju.

1. Servis **web**: env fajl `./env/web.env` i port iz preduslova. Pokreće se tek kada je baza **zdrava**.
2. Servis **database**: volumen **knjige-pgdata** na `/var/lib/postgresql/data`. Deklarisati ga na dnu fajla.
3. Pokrenuti u **detached** modu, pa u kontejneru web izvršiti npm skripte **db:migrate** i **db:seed**.

### Next.js (15 poena)

**Zahtev 3** (3 p.) Dopuniti **GET /api/books** (`src/app/api/books/route.ts`).

1. Uspeh: **200** i niz svih knjiga sortiran po naslovu, sa poljima id, title, author i year.
2. Greška: **500** i { error: "Greška pri učitavanju knjiga" }.

**Zahtev 4** (4 p.) Dopuniti **DELETE /api/books/[id]** (`src/app/api/books/[id]/route.ts`).

1. Uspeh: **200** i { message: "Knjiga je obrisana" }.
2. Knjiga ne postoji: **404** i { error: "Knjiga ne postoji" }.
3. Greška: **500** i { error: "Greška pri brisanju knjige" }.

**Zahtev 5** (2 p.) U `src/components/BooksClient.tsx` dodati stanje **books** (niz BookDto, na početku prazan) i dopuniti **useEffect** tako da poziva handleLoad.

**Zahtev 6** (2 p.) Dopuniti funkciju **handleLoad**: poziva GET /api/books i upisuje knjige u stanje. Ako odgovor nije uspešan, u stanje **error** upisuje poruku iz odgovora.

**Zahtev 7** (2 p.) Dopuniti funkciju **handleDelete**: poziva DELETE /api/books/[id].

1. Uspeh: knjiga se izbacuje iz stanja pomoću **prev.filter(...)**, bez ponovnog učitavanja liste.
2. Ako odgovor nije uspešan, u stanje **error** upisuje poruku iz odgovora.

**Zahtev 8** (2 p.) Komponenti **BookCard** dodati prop **onDelete** i dugme **Obriši**, koje ga poziva. U BooksClient prikazati svaku knjigu ovom komponentom i povezati onDelete sa handleDelete.

### Git (5 poena)

**Zahtev 9** (5 p.) Sav rad sačuvati na grani **username-resenje**, u bar jednom commit-u.

