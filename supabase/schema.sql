-- ============================================================
--  Schema de la base de signatures (a executer dans Supabase :
--  SQL Editor > New query > coller > Run)
-- ============================================================
create extension if not exists pgcrypto;

create table if not exists public.signatures (
  id               uuid primary key default gen_random_uuid(),
  software_name    text not null,
  version          text not null default '',
  cve_id           text not null default '',
  severity         text not null default 'medium'
                   check (severity in ('low','medium','high','critical')),
  description      text not null default '',
  -- chemins relatifs (fichiers ou dossiers) attendus dans le dossier
  -- d'installation, au format JSON : ["bin/app.exe","conf/app.conf"]
  paths            jsonb not null check (jsonb_typeof(paths) = 'array'),
  -- pourcentage minimal de chemins retrouves pour declarer une detection
  match_threshold  int  not null default 100
                   check (match_threshold between 1 and 100),
  -- suppression logique : permet aux clients de retirer la signature
  -- de leur copie locale lors de la synchronisation
  is_active        boolean not null default true,
  created_at       timestamptz not null default now(),
  updated_at       timestamptz not null default now()
);

create index if not exists signatures_updated_at_idx
  on public.signatures (updated_at);

-- updated_at est mis a jour automatiquement a chaque modification :
-- c'est la base de la synchronisation incrementale.
create or replace function public.touch_updated_at()
returns trigger language plpgsql as $$
begin
  new.updated_at = now();
  return new;
end $$;

drop trigger if exists trg_touch_signatures on public.signatures;
create trigger trg_touch_signatures
  before update on public.signatures
  for each row execute function public.touch_updated_at();

-- Securite : l'application (cle anon) peut seulement LIRE.
-- L'edition se fait depuis l'interface Supabase (role service).
alter table public.signatures enable row level security;

drop policy if exists "lecture publique des signatures" on public.signatures;
create policy "lecture publique des signatures"
  on public.signatures for select
  to anon, authenticated
  using (true);

-- ============================================================
--  Donnees de test (correspondent aux dossiers de test_samples/)
-- ============================================================
insert into public.signatures
  (software_name, version, cve_id, severity, description, paths, match_threshold)
values
('Apache HTTP Server', '2.4.49', 'CVE-2021-41773', 'critical',
 'Traversee de chemin et execution de code a distance.',
 '["bin/httpd.exe","conf/httpd.conf","modules/mod_proxy.so","modules/mod_cgi.so","htdocs/index.html","docs/CHANGES_2.4.49"]'::jsonb,
 100),
('OpenSSL', '1.0.1f', 'CVE-2014-0160', 'high',
 'Heartbleed : lecture de la memoire du serveur.',
 '["bin/openssl.exe","lib/libssl.so.1.0.0","include/openssl/ssl.h","include/openssl/tls1.h"]'::jsonb,
 100),
('Apache Log4j', '2.14.1', 'CVE-2021-44228', 'critical',
 'Log4Shell : execution de code a distance via JNDI.',
 '["lib/log4j-core-2.14.1.jar","lib/log4j-api-2.14.1.jar","conf/log4j2.xml"]'::jsonb,
 66);
