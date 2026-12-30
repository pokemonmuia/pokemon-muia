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

Stesso progetto. La voce "Supporta" del sito (`docs/sito/sito.js`) manda qui quello che scrivono i giocatori. Dal sito si può solo scrivere: le richieste si leggono in **Table Editor → richieste**.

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

Stesso progetto. Per ora il modulo è spento: si accende con `SEGNALAZIONI = true`, dopo aver creato la tabella. Quando `SEGNALAZIONI = true` in `docs/sito/sito.js`, la voce "Supporta" apre il modulo delle segnalazioni, che scrive nella tabella `segnalazioni`. Si leggono in **Table Editor → segnalazioni**; la colonna `stato` è per noi, si cambia a mano. Finché la tabella non c'è, il sito ripiega su `richieste`: ogni segnalazione comincia con `[BETA codice 1/2]` e, se è lunga, è divisa in più righe con lo stesso codice.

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
