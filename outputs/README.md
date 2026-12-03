# La mia ludoteca

Sito statico per Cloudflare Pages, con configurazione pronta per collegare Supabase. Il file `index.html` funziona anche in locale e conserva le modifiche nel browser.

## Pubblicazione con GitHub e Cloudflare Pages

1. Crea un repository GitHub e carica il contenuto di questa cartella nella sua radice (`index.html`, `functions/`, `supabase/` e gli altri file).
2. In Cloudflare apri **Workers & Pages → Create application → Pages → Connect to Git** e collega il repository.
3. Lascia vuoto il build command e imposta la cartella di output su `.`. Pages pubblica il sito statico e rileva `functions/api/config.js`.
4. In **Settings → Variables and Secrets** aggiungi `SUPABASE_URL`, `SUPABASE_ANON_KEY` e `SUPABASE_OWNER_ID` per Production (e Preview se serve). Il file di configurazione espone URL, chiave anonima e ID proprietario al browser; non inserire mai la `service_role` key.

## Preparazione Supabase

1. Crea un progetto Supabase e un utente proprietario in **Authentication → Users**. Copia il suo User UID.
2. In **SQL Editor**, apri `supabase/schema.sql`, sostituisci ogni occorrenza di `OWNER_UUID` con quel UID (mantenendo gli apici) ed esegui lo script.
3. Nelle impostazioni Authentication abilita l'accesso tramite link email. Crea solo l'utente proprietario e disabilita le registrazioni pubbliche.
4. Copia Project URL, publishable/anon key e User UID nei tre valori Cloudflare sopra.

Le policy SQL consentono la lettura pubblica delle schede, ma limitano le modifiche all'UID proprietario. Note personali e preferiti sono salvati in una tabella separata leggibile solo dal proprietario. Al primo accesso del proprietario, il sito carica i titoli di esempio su Supabase; dopo, le modifiche vengono sincronizzate con il database.

## Modifiche e dati

`Esporta dati` crea un backup JSON e `Importa dati` permette di ripristinarlo (da proprietario autenticato quando Supabase è configurato). In locale, senza la configurazione Cloudflare, i dati restano nel browser. Le descrizioni e i tag iniziali sono esempi da rivedere.
