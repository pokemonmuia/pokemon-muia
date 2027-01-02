# Diario della pagina nascosta (Supabase)

1. Crea un progetto gratuito su https://supabase.com (qualsiasi nome e regione).
2. Vai in **SQL Editor** ed esegui lo script qui sotto.
3. In **Project Settings → API** copia **Project URL** e la chiave **anon / public** in `docs/_data/guestbook.yml`.

```sql
create table public.guestbook (
  id bigint generated always as identity primary key,
  name text not null check (char_length(name) between 1 and 40),
  message text not null check (char_length(message) between 1 and 500),
  created_at timestamptz not null default now()
);

alter table public.guestbook enable row level security;

-- Tutti possono leggere e scrivere. Nessuno può modificare o cancellare dal sito.
create policy "leggi" on public.guestbook for select to anon using (true);
create policy "scrivi" on public.guestbook for insert to anon with check (true);

grant select, insert on public.guestbook to anon;
```

Per cancellare un messaggio sconveniente: **Table Editor → guestbook** nella dashboard di Supabase.

# Classifica dei tempi

Stesso progetto. Il gioco (`Plugins/Muia Storia/043_Classifica.rb`) manda il tempo con la funzione `manda_tempo`, la pagina `classifica` del sito legge la tabella. Per togliere un tempo falso: **Table Editor → classifica**.

```sql
-- Pokémon Muia: classifica dei tempi. Si incolla una volta sola nel SQL Editor.
-- Non tocca il diario (tabella guestbook). Si può rilanciare senza danni.
create table if not exists public.classifica (
  id bigint generated always as identity primary key,
  partita text not null unique check (partita ~ '^[a-z0-9]{16,40}$'),
  nome text not null check (char_length(nome) between 1 and 12),
  secondi integer not null check (secondi between 1800 and 3600000),
  squadra text not null default '' check (squadra in ('', 'cinghio', 'henry')),
  versione text not null check (versione ~ '^[0-9]{1,3}\.[0-9]{2}$'),
  creato timestamptz not null default now()
);
create index if not exists classifica_secondi on public.classifica (secondi, creato);

alter table public.classifica enable row level security;
drop policy if exists "leggi" on public.classifica;
create policy "leggi" on public.classifica for select to anon using (true);

-- Dal sito si legge tutto tranne il codice della partita, e non si scrive
revoke all on public.classifica from anon, authenticated;
grant select (id, nome, secondi, squadra, versione, creato) on public.classifica to anon;

-- Il gioco manda il tempo solo da qui: una riga per partita, la prima vale.
-- Torna il posto in classifica.
create or replace function public.manda_tempo(
  p_partita text, p_nome text, p_secondi integer, p_squadra text, p_versione text
) returns integer language plpgsql security definer set search_path = '' as $$
declare
  v_nome text := left(btrim(regexp_replace(p_nome, '[[:cntrl:]<>]', '', 'g')), 12);
  v_secondi integer;
begin
  if (select count(*) from public.classifica where creato > now() - interval '1 hour') >= 60 then
    raise exception 'troppi tempi in un''ora, riprova dopo';
  end if;
  insert into public.classifica (partita, nome, secondi, squadra, versione)
  values (p_partita, v_nome, p_secondi, coalesce(p_squadra, ''), p_versione)
  on conflict (partita) do nothing;
  select secondi into v_secondi from public.classifica where partita = p_partita;
  return (select count(*) + 1 from public.classifica where secondi < v_secondi);
end $$;
revoke all on function public.manda_tempo(text, text, integer, text, text) from public;
grant execute on function public.manda_tempo(text, text, integer, text, text) to anon;
```

# Richieste dal sito

Stesso progetto. La voce "Supporta" del sito (durante la beta "Segnalazioni") (`docs/sito/sito.js`) manda qui quello che scrivono i giocatori. Dal sito si può solo scrivere: le richieste si leggono in **Table Editor → richieste**.

Per ora la voce è segnata come non disponibile (`RICHIESTE = false` in `docs/sito/sito.js`): si riaccende mettendo `true`, quando le email qui sotto funzionano.

```sql
-- Pokémon Muia: richieste mandate dal sito. Si incolla una volta sola nel SQL Editor.
-- Non tocca diario e classifica. Si può rilanciare senza danni.
create table if not exists public.richieste (
  id bigint generated always as identity primary key,
  nome text not null default '' check (char_length(nome) <= 40),
  testo text not null check (char_length(btrim(testo)) between 1 and 600),
  creato timestamptz not null default now()
);

alter table public.richieste enable row level security;
drop policy if exists "scrivi" on public.richieste;
create policy "scrivi" on public.richieste for insert to anon with check (true);

-- Dal sito si scrivono solo nome e testo, e non si legge niente
revoke all on public.richieste from anon, authenticated;
grant insert (nome, testo) on public.richieste to anon;

-- Al massimo 60 richieste all'ora, contro chi ne manda a raffica
create or replace function public.limite_richieste() returns trigger
language plpgsql security definer set search_path = '' as $$
begin
  if (select count(*) from public.richieste where creato > now() - interval '1 hour') >= 60 then
    raise exception 'troppe richieste in un''ora, riprova dopo';
  end if;
  return new;
end $$;
revoke all on function public.limite_richieste() from public;
drop trigger if exists limite_richieste on public.richieste;
create trigger limite_richieste before insert on public.richieste
  for each row execute function public.limite_richieste();
```

# Segnalazioni dei beta tester

Stesso progetto. Tabella creata il 31 dicembre 2026. Finché `SEGNALAZIONI = true` in `docs/sito/sito.js`, la voce "Segnalazioni" apre il modulo delle segnalazioni, che scrive nella tabella `segnalazioni`. Si leggono in **Table Editor → segnalazioni**; la colonna `stato` è per noi, si cambia a mano. Finché la tabella non c'è, il sito ripiega su `richieste`: ogni segnalazione comincia con `[BETA codice 1/2]` e, se è lunga, è divisa in più righe con lo stesso codice.

```sql
-- Pokémon Muia: segnalazioni dei beta tester. Si incolla una volta sola nel SQL Editor.
-- Non tocca diario, classifica e richieste. Si può rilanciare senza danni.
create table if not exists public.segnalazioni (
  id bigint generated always as identity primary key,
  creato timestamptz not null default now(),
  stato text not null default 'da vedere',   -- per noi: da vedere, in corso, sistemato...
  tipo text not null default '' check (char_length(tipo) <= 80),
  gravita text not null default '' check (char_length(gravita) <= 80),
  cosa text not null check (char_length(btrim(cosa)) between 1 and 2000),
  prima text not null default '' check (char_length(prima) <= 1000),
  momento text not null default '' check (char_length(momento) <= 80),
  dopo text not null default '' check (char_length(dopo) <= 200),
  dove text not null default '' check (char_length(dove) <= 200),
  frequenza text not null default '' check (char_length(frequenza) <= 80),
  atteso text not null default '' check (char_length(atteso) <= 1000),
  nome text not null default '' check (char_length(nome) <= 40),
  versione text not null default '' check (char_length(versione) <= 12),
  lingua text not null default '' check (char_length(lingua) <= 5),
  apparecchio text not null default '' check (char_length(apparecchio) <= 400)
);

alter table public.segnalazioni enable row level security;
drop policy if exists "scrivi" on public.segnalazioni;
create policy "scrivi" on public.segnalazioni for insert to anon with check (true);

-- Dal sito si scrive soltanto, e non si legge niente
revoke all on public.segnalazioni from anon, authenticated;
grant insert (tipo, gravita, cosa, prima, momento, dopo, dove, frequenza, atteso, nome, versione, lingua, apparecchio)
  on public.segnalazioni to anon;

-- Al massimo 60 segnalazioni all'ora, contro chi ne manda a raffica
create or replace function public.limite_segnalazioni() returns trigger
language plpgsql security definer set search_path = '' as $$
begin
  if (select count(*) from public.segnalazioni where creato > now() - interval '1 hour') >= 60 then
    raise exception 'troppe segnalazioni in un''ora, riprova dopo';
  end if;
  return new;
end $$;
revoke all on function public.limite_segnalazioni() from public, anon, authenticated;
drop trigger if exists limite_segnalazioni on public.segnalazioni;
create trigger limite_segnalazioni before insert on public.segnalazioni
  for each row execute function public.limite_segnalazioni();

notify pgrst, 'reload schema';
```

## Richieste e segnalazioni anche per email (da fare)

Prima va creata la tabella `segnalazioni` (qui sopra). Il database manda ogni richiesta o segnalazione nuova a [Resend](https://resend.com), che la spedisce. Gratis fino a 100 email al giorno; senza un dominio proprio Resend spedisce solo all'indirizzo con cui ci si iscrive. Indirizzo e chiave restano in Supabase (Vault): **non vanno mai scritti qui**, il repo è pubblico.

1. Iscriversi su https://resend.com/signup con l'indirizzo che deve ricevere le richieste.
2. Su https://resend.com/api-keys premere **Create API Key**, permesso **Sending access**, e copiare la chiave (`re_...`): si vede una volta sola.
3. Nel SQL Editor del progetto incollare il codice qui sotto con l'indirizzo e la chiave nelle due righe in alto, poi **Run**.
4. Mandare una segnalazione di prova. Se non arriva (guardare anche lo spam), la risposta di Resend si legge entro 6 ore con `select status_code, content, error_msg from net._http_response order by created desc limit 5;`
5. Finita la beta: mettere `BETA = false`, `SEGNALAZIONI = false` e `RICHIESTE = true` in `docs/sito/sito.js` e pubblicare, così Supporta torna il modulo semplice.

```sql
-- Pokémon Muia: ogni richiesta e ogni segnalazione del sito arriva anche per email.
-- Cambia solo le due righe qui sotto. Si può rilanciare senza danni.
create extension if not exists pg_net with schema extensions;
do $$
declare
  indirizzo text := 'INDIRIZZO';
  chiave    text := 'INCOLLA_QUI_LA_CHIAVE';
  v record;
begin
  if btrim(chiave) not like 're\_%' then
    raise exception 'Manca la chiave di Resend: comincia con re_';
  end if;
  for v in select * from (values ('richieste_indirizzo', btrim(indirizzo)), ('richieste_chiave', btrim(chiave))) x(nome, valore) loop
    if exists (select 1 from vault.secrets where name = v.nome) then
      perform vault.update_secret((select id from vault.secrets where name = v.nome), v.valore);
    else
      perform vault.create_secret(v.valore, v.nome);
    end if;
  end loop;
end $$;

create or replace function public.email_richieste() returns trigger
language plpgsql security definer set search_path = '' as $$
declare
  chi text := coalesce(nullif(btrim(regexp_replace(new.nome, '\s+', ' ', 'g')), ''), 'senza nome');
  r jsonb := to_jsonb(new);
  cosa text := 'Richiesta';
  corpo text;
begin
  if tg_table_name = 'segnalazioni' then   -- una riga per ogni campo riempito
    cosa := 'Segnalazione beta';
    select string_agg(upper(k) || ': ' || (r ->> k), E'\n' order by n) into corpo
    from unnest(array['tipo','gravita','cosa','prima','momento','dopo','dove','frequenza','atteso','versione','apparecchio']) with ordinality x(k, n)
    where r ->> k <> '';
  else
    corpo := r ->> 'testo';
  end if;
  perform net.http_post(
    url := 'https://api.resend.com/emails',
    headers := jsonb_build_object('Content-Type', 'application/json', 'Authorization',
      'Bearer ' || (select decrypted_secret from vault.decrypted_secrets where name = 'richieste_chiave')),
    body := jsonb_build_object(
      'from', 'Pokemon Muia <onboarding@resend.dev>',
      'to', jsonb_build_array((select decrypted_secret from vault.decrypted_secrets where name = 'richieste_indirizzo')),
      'subject', cosa || ' dal sito: ' || chi,
      'text', corpo || E'\n\nDa: ' || chi || E'\nRicevuta: ' || to_char(new.creato at time zone 'Europe/Rome', 'DD/MM/YYYY HH24:MI')),
    timeout_milliseconds := 10000);
  return null;
exception when others then
  raise warning 'email non partita: %', sqlerrm;  -- la richiesta resta comunque in archivio
  return null;
end $$;
revoke all on function public.email_richieste() from public, anon, authenticated;
drop trigger if exists email_richieste on public.richieste;
create trigger email_richieste after insert on public.richieste
  for each row execute function public.email_richieste();
drop trigger if exists email_segnalazioni on public.segnalazioni;
create trigger email_segnalazioni after insert on public.segnalazioni
  for each row execute function public.email_richieste();
```

# Account, partita online e numeri dei giocatori

Stesso progetto. Codice: `docs/sito/account.js` (usato dalla pagina principale e da `/gioca/`). Acceso dal 2 gennaio 2027 (2.70): con `ATTIVO = false` in quel file non si vede e non parte niente, nemmeno il conteggio. Per rifarlo da capo:

1. **SQL Editor**: incollare il codice qui sotto e premere **Run**.
2. **Authentication → Sign In / Providers → Email**: spegnere **Confirm email** e salvare. Gli account hanno un nome e non un'email: dietro c'è un indirizzo finto (`nome@giocatori.pokemonmuia.github.io`) a cui non arriva niente.
3. Provare un account vero, poi mettere `ATTIVO = true` e pubblicare, con la riga nel README.

Come funziona:

- Nome e password li tiene Supabase. Chi dimentica la password usa il codice di recupero di 16 segni, che si vede solo all'iscrizione (qui ne resta solo l'impronta).
- La partita è `Game.rxdata` compresso, nello spazio file privato `salvataggi`. La tabella `giocatori` dice qual è il file buono, con un numero che cresce: se due dispositivi hanno partite diverse, il sito chiede quale tenere e mette da parte l'altra (`riserva`, e sul dispositivo `Game.rxdata.prima.bak`).
- Colori, lingua, tasti spostati, joystick e tastiera seguono l'account. Suono, luminosità e forma della console restano del dispositivo.
- Limiti: 512 KB per file, 4 file a testa, ci si ferma a 950 MB in tutto. Il salvataggio più pesante misurato è circa 230 KB.

Quanti giocano: **Table Editor → numeri** (chi gioca adesso, oggi, nel mese, da sempre, account, spazio usato) e **numeri_per_giorno**. Dal sito non si leggono. È una stima: conta i dispositivi, non le persone, e non manda nomi o codici.

Se un giocatore ha perso sia la password sia il codice, e si è sicuri che l'account è suo, questo gli dà un codice nuovo da usare in "Ho dimenticato la password":

```sql
with c as materialized (select public.muia_codice() as k)
update public.giocatori g set codice = public.muia_impronta(c.k) from c where lower(g.nome) = lower('NOME') returning g.nome, c.k;
```

```sql
-- Pokémon Muia: account, salvataggi online e numeri dei giocatori.
-- Si incolla tutto nel SQL Editor e si preme Run. Non tocca diario, classifica,
-- richieste e segnalazioni. Si può rilanciare senza danni.
create extension if not exists pgcrypto with schema extensions;

-- ---------- account ----------
-- Nome e password li tiene Supabase (auth.users, con un indirizzo finto fatto
-- col nome). Qui ci sono l'impronta del codice di recupero, le impostazioni del
-- sito e quale file dello spazio "salvataggi" è la partita buona.
create table if not exists public.giocatori (
  id uuid primary key references auth.users (id) on delete cascade,
  nome text not null check (nome ~ '^[A-Za-z0-9_]{3,16}$'),
  creato timestamptz not null default now(),
  codice text not null,
  impostazioni jsonb,
  impostazioni_n integer not null default 0,
  partita text,
  partita_n integer not null default 0,
  impronta text,
  dettagli jsonb,
  salvata timestamptz,
  riserva text                     -- la partita scartata quando due dispositivi ne avevano due diverse
);
alter table public.giocatori enable row level security;
drop policy if exists "la mia riga" on public.giocatori;
create policy "la mia riga" on public.giocatori for select to authenticated using (id = (select auth.uid()));
-- Ognuno legge solo la sua riga, senza il codice. Si scrive solo con le funzioni qui sotto.
revoke all on public.giocatori from anon, authenticated;
grant select (id, nome, creato, impostazioni, impostazioni_n, partita, partita_n, impronta, dettagli, salvata, riserva)
  on public.giocatori to authenticated;

-- Codice di recupero: 16 segni senza quelli che si confondono (0 O 1 I L)
create or replace function public.muia_codice() returns text
language sql volatile set search_path = '' as $$
  select string_agg(substr('ABCDEFGHJKMNPQRSTUVWXYZ23456789', 1 + get_byte(b, i) % 31, 1)
    || case when i in (3, 7, 11) then '-' else '' end, '' order by i)
  from (select extensions.gen_random_bytes(16) b) x, generate_series(0, 15) i
$$;
create or replace function public.muia_impronta(p text) returns text
language sql immutable set search_path = '' as $$
  select encode(extensions.digest(regexp_replace(upper(coalesce(p, '')), '[^A-Z0-9]', '', 'g'), 'sha256'), 'hex')
$$;
create or replace function public.muia_password(p_id uuid, p_password text) returns boolean
language sql stable security definer set search_path = '' as $$
  select exists (select 1 from auth.users where id = p_id and encrypted_password <> ''
    and encrypted_password = extensions.crypt(p_password, encrypted_password))
$$;

-- Dopo l'iscrizione, o quando si vuole un codice nuovo: torna il codice, che si vede solo adesso
create or replace function public.nuovo_codice(p_password text) returns text
language plpgsql security definer set search_path = '' as $$
declare
  io uuid := auth.uid();
  v_codice text := public.muia_codice();
  v_nome text;
begin
  select coalesce(raw_user_meta_data ->> 'nome', '') into v_nome from auth.users
    where id = io and email like '%@giocatori.pokemonmuia.github.io';
  if not found or not public.muia_password(io, p_password) then
    raise exception 'password sbagliata' using errcode = 'PT403';
  end if;
  -- il nome mostrato deve essere quello con cui si entra
  if lower(v_nome) is distinct from (select split_part(email, '@', 1) from auth.users where id = io) then
    select split_part(email, '@', 1) into v_nome from auth.users where id = io;
  end if;
  insert into public.giocatori (id, nome, codice) values (io, v_nome, public.muia_impronta(v_codice))
  on conflict (id) do update set codice = excluded.codice;
  return v_codice;
end $$;

-- Password dimenticata: nome + codice. Chiude tutti i dispositivi e torna un codice nuovo.
create or replace function public.recupera_account(p_nome text, p_codice text, p_password text) returns text
language plpgsql security definer set search_path = '' as $$
declare
  chi uuid;
  v_codice text := public.muia_codice();
begin
  if char_length(coalesce(p_password, '')) < 8 or octet_length(p_password) > 72 then
    raise exception 'password troppo corta' using errcode = 'PT400';
  end if;
  select g.id into chi from public.giocatori g join auth.users u on u.id = g.id
    where u.email = lower(btrim(p_nome)) || '@giocatori.pokemonmuia.github.io' and g.codice = public.muia_impronta(p_codice)
    for update of g;
  if chi is null then
    raise exception 'nome o codice sbagliati' using errcode = 'PT403';
  end if;
  update auth.users set encrypted_password = extensions.crypt(p_password, extensions.gen_salt('bf', 10)), updated_at = now() where id = chi;
  delete from auth.sessions where user_id = chi;
  update public.giocatori set codice = public.muia_impronta(v_codice) where id = chi;
  return v_codice;
end $$;

-- Cancella l'account. I file li toglie prima il sito.
create or replace function public.cancella_account(p_password text) returns void
language plpgsql security definer set search_path = '' as $$
begin
  if auth.uid() is null or not public.muia_password(auth.uid(), p_password) then
    raise exception 'password sbagliata' using errcode = 'PT403';
  end if;
  delete from auth.users where id = auth.uid();
end $$;

-- ---------- salvataggi ----------
-- Spazio file privato: ogni giocatore vede solo la sua cartella
insert into storage.buckets (id, name, public, file_size_limit, allowed_mime_types)
values ('salvataggi', 'salvataggi', false, 524288, array['application/gzip'])
on conflict (id) do update set public = false, file_size_limit = excluded.file_size_limit, allowed_mime_types = excluded.allowed_mime_types;

-- Al massimo 4 file a testa, e ci si ferma a 950 MB (il piano gratuito ne dà 1000)
create or replace function public.muia_posto() returns boolean
language sql stable security definer set search_path = '' as $$
  select exists (select 1 from public.giocatori where id = auth.uid())
    and (select count(*) from storage.objects where bucket_id = 'salvataggi' and name like auth.uid()::text || '/%') < 4
    and (select coalesce(sum((metadata ->> 'size')::bigint), 0) from storage.objects where bucket_id = 'salvataggi') < 950000000
$$;
drop policy if exists "muia leggi" on storage.objects;
create policy "muia leggi" on storage.objects for select to authenticated
  using (bucket_id = 'salvataggi' and (storage.foldername(name))[1] = (select auth.uid())::text);
drop policy if exists "muia togli" on storage.objects;
create policy "muia togli" on storage.objects for delete to authenticated
  using (bucket_id = 'salvataggi' and (storage.foldername(name))[1] = (select auth.uid())::text);
drop policy if exists "muia scrivi" on storage.objects;
create policy "muia scrivi" on storage.objects for insert to authenticated
  with check (bucket_id = 'salvataggi' and name ~ ('^' || (select auth.uid())::text || '/[a-z0-9]{8,40}\.gz$') and public.muia_posto());

-- Il file appena caricato diventa la partita buona, solo se nel frattempo non ne è
-- arrivata un'altra da un altro dispositivo (p_base = il numero che conosceva chi salva).
-- Torna il numero nuovo, o niente se bisogna scegliere.
create or replace function public.salva_partita(p_base integer, p_file text, p_impronta text, p_dettagli jsonb, p_scelta boolean default false)
returns integer language plpgsql security definer set search_path = '' as $$
declare n integer;
begin
  if p_file !~ '^[a-z0-9]{8,40}\.gz$' or p_impronta !~ '^[a-f0-9]{64}$' or pg_column_size(p_dettagli) > 2000
    or not exists (select 1 from storage.objects where bucket_id = 'salvataggi' and name = auth.uid()::text || '/' || p_file) then
    raise exception 'salvataggio non valido' using errcode = 'PT400';
  end if;
  update public.giocatori set partita_n = partita_n + 1, riserva = case when p_scelta then partita else riserva end,
    partita = p_file, impronta = p_impronta, dettagli = p_dettagli, salvata = now()
    where id = auth.uid() and partita_n = p_base returning partita_n into n;
  return n;
end $$;

create or replace function public.salva_impostazioni(p jsonb) returns integer
language plpgsql security definer set search_path = '' as $$
declare n integer;
begin
  if jsonb_typeof(p) is distinct from 'object' or char_length(p::text) > 20000 then
    raise exception 'impostazioni non valide' using errcode = 'PT400';
  end if;
  update public.giocatori set impostazioni = p, impostazioni_n = impostazioni_n + 1 where id = auth.uid() returning impostazioni_n into n;
  return n;
end $$;

-- ---------- quanti giocano ----------
-- Solo conteggi: nessun nome, codice o indirizzo. Il dispositivo si ricorda da solo
-- se oggi, questo mese o da sempre è già stato contato.
create table if not exists public.presenze (
  giorno date primary key,
  giocatori integer not null default 0,
  nuovi integer not null default 0,
  primi_del_mese integer not null default 0,
  battiti integer not null default 0          -- uno ogni 5 minuti di gioco
);
create table if not exists public.adesso (fascia timestamptz primary key, quanti integer not null default 0);
alter table public.presenze enable row level security;
alter table public.adesso enable row level security;
revoke all on public.presenze, public.adesso from anon, authenticated;

create or replace function public.conta(p_giorno boolean, p_mese boolean, p_nuovo boolean) returns void
language plpgsql security definer set search_path = '' as $$
declare
  oggi date := (now() at time zone 'Europe/Rome')::date;
begin
  insert into public.presenze as p (giorno, giocatori, nuovi, primi_del_mese, battiti)
  values (oggi, coalesce(p_giorno, false)::int, coalesce(p_nuovo, false)::int, coalesce(p_mese, false)::int, 1)
  on conflict (giorno) do update set giocatori = p.giocatori + excluded.giocatori, nuovi = p.nuovi + excluded.nuovi,
    primi_del_mese = p.primi_del_mese + excluded.primi_del_mese, battiti = p.battiti + 1;
  insert into public.adesso as a values (to_timestamp(floor(extract(epoch from now()) / 300) * 300), 1)
  on conflict (fascia) do update set quanti = a.quanti + 1;
end $$;

-- Da guardare in Table Editor: "numeri" (adesso) e "numeri_per_giorno"
create or replace view public.numeri with (security_invoker = on) as
select
  coalesce((select max(quanti) from public.adesso where fascia > now() - interval '10 minutes'), 0) as stanno_giocando,
  coalesce((select giocatori from public.presenze where giorno = (now() at time zone 'Europe/Rome')::date), 0) as giocatori_oggi,
  coalesce((select sum(primi_del_mese) from public.presenze where giorno >= date_trunc('month', now() at time zone 'Europe/Rome')), 0) as giocatori_questo_mese,
  coalesce((select sum(nuovi) from public.presenze), 0) as giocatori_da_sempre,
  (select count(*) from public.giocatori) as account,
  (select count(*) from public.giocatori where partita is not null) as account_con_partita,
  (select round(coalesce(sum((metadata ->> 'size')::bigint), 0) / 1000000.0, 1) from storage.objects where bucket_id = 'salvataggi') as mb_usati_su_1000;
create or replace view public.numeri_per_giorno with (security_invoker = on) as
select p.giorno, p.giocatori, p.nuovi, round(p.battiti / 12.0, 1) as ore_giocate,
  coalesce((select max(quanti) from public.adesso a where (a.fascia at time zone 'Europe/Rome')::date = p.giorno), 0) as massimo_insieme,
  (select count(*) from public.giocatori g where (g.creato at time zone 'Europe/Rome')::date = p.giorno) as account_nuovi
from public.presenze p order by p.giorno desc;
revoke all on public.numeri, public.numeri_per_giorno from anon, authenticated;

-- ---------- chi può chiamare che cosa ----------
revoke all on function public.muia_codice(), public.muia_impronta(text), public.muia_password(uuid, text), public.muia_posto(),
  public.nuovo_codice(text), public.recupera_account(text, text, text), public.cancella_account(text),
  public.salva_partita(integer, text, text, jsonb, boolean), public.salva_impostazioni(jsonb), public.conta(boolean, boolean, boolean)
  from public, anon, authenticated;
grant execute on function public.muia_posto(), public.nuovo_codice(text), public.cancella_account(text),
  public.salva_partita(integer, text, text, jsonb, boolean), public.salva_impostazioni(jsonb) to authenticated;
grant execute on function public.recupera_account(text, text, text), public.conta(boolean, boolean, boolean) to anon, authenticated;

notify pgrst, 'reload schema';
```
