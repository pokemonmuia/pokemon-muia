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

Stesso progetto. La voce "Supporta" del sito (`docs/sito/sito.js`) manda qui quello che scrivono i giocatori. Dal sito si può solo scrivere: le richieste si leggono in **Table Editor → richieste**. Finché la tabella non c'è, il sito dice che la richiesta non è partita.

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
