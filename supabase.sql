-- =====================================================================
-- SINAL FANTASMA: contas, patentes, relatos, denúncias, TV e rádio
-- Cole tudo no Supabase em SQL Editor > New query e aperte Run.
-- Pode rodar de novo sem problema: ele não duplica nada.
-- =====================================================================

-- ---------- PERFIS (um por conta) ----------
create table if not exists public.perfis (
  id          uuid primary key references auth.users on delete cascade,
  apelido     text unique check (apelido ~ '^[A-Za-z0-9_.]{3,24}$'),
  avatar_url  text,
  patente     text not null default 'membro'
              check (patente in ('membro', 'veterano', 'adm', 'dev')),
  banido      boolean not null default false,
  criado_em   timestamptz not null default now()
);
alter table public.perfis enable row level security;
alter table public.perfis add column if not exists banido boolean not null default false;

-- Todo mundo pode ver apelido, foto e patente
drop policy if exists "perfis: todos veem" on public.perfis;
create policy "perfis: todos veem" on public.perfis
  for select using (true);

-- Cada um só edita o próprio perfil, e só o apelido e a foto.
-- A patente NÃO pode ser mudada pelo próprio usuário.
drop policy if exists "perfis: dono edita" on public.perfis;
create policy "perfis: dono edita" on public.perfis
  for update to authenticated
  using (auth.uid() = id) with check (auth.uid() = id);
revoke update on public.perfis from anon, authenticated;
grant  update (apelido, avatar_url) on public.perfis to authenticated;

-- Cria o perfil sozinho quando alguém cria conta (e-mail ou Google)
create or replace function public.novo_perfil()
returns trigger language plpgsql security definer set search_path = '' as $$
begin
  insert into public.perfis (id, avatar_url)
  values (new.id, coalesce(new.raw_user_meta_data->>'avatar_url', new.raw_user_meta_data->>'picture'))
  on conflict (id) do nothing;
  return new;
end; $$;
drop trigger if exists ao_criar_usuario on auth.users;
create trigger ao_criar_usuario
  after insert on auth.users
  for each row execute function public.novo_perfil();

-- ---------- PATENTES ----------
create or replace function public.minha_patente()
returns text language sql stable security definer set search_path = '' as $$
  select coalesce((select patente from public.perfis where id = auth.uid()), 'nenhuma');
$$;
create or replace function public.sou_adm()
returns boolean language sql stable security definer set search_path = '' as $$
  select public.minha_patente() in ('adm', 'dev');
$$;
create or replace function public.sou_dev()
returns boolean language sql stable security definer set search_path = '' as $$
  select public.minha_patente() = 'dev';
$$;

create or replace function public.estou_banido()
returns boolean language sql stable security definer set search_path = '' as $$
  select coalesce((select banido from public.perfis where id = auth.uid()), true);
$$;

-- Promover ou rebaixar alguém.
--   Desenvolvedor: pode dar membro, veterano ou ADM para qualquer um (menos outro dev).
--   ADM: pode dar membro ou veterano para quem é membro ou veterano.
--   Ninguém vira dev por aqui. Isso só pelo SQL, lá no fim do arquivo.
create or replace function public.mudar_patente(alvo uuid, nova text)
returns void language plpgsql security definer set search_path = '' as $$
declare
  eu    text := public.minha_patente();
  atual text;
begin
  select patente into atual from public.perfis where id = alvo;
  if atual is null then raise exception 'Perfil não encontrado'; end if;
  if alvo = auth.uid() then raise exception 'Você não pode mudar a própria patente'; end if;
  if nova not in ('membro', 'veterano', 'adm') then raise exception 'Patente inválida'; end if;
  if atual = 'dev' then raise exception 'Não dá para mudar a patente de um desenvolvedor'; end if;

  if eu = 'dev' then
    null; -- pode tudo acima
  elsif eu = 'adm' then
    if nova = 'adm' or atual = 'adm' then
      raise exception 'Só o desenvolvedor mexe na patente de ADM';
    end if;
  else
    raise exception 'Sem permissão';
  end if;

  update public.perfis set patente = nova where id = alvo;
end; $$;
revoke all on function public.mudar_patente(uuid, text) from public, anon;
grant execute on function public.mudar_patente(uuid, text) to authenticated;

-- ---------- RELATOS DA COMUNIDADE ----------
create table if not exists public.relatos (
  id          bigint generated always as identity primary key,
  autor       uuid not null default auth.uid() references public.perfis(id) on delete cascade,
  categoria   text not null check (categoria in ('Creepypasta', 'Analog horror', 'Teoria / outro')),
  titulo      text not null check (char_length(titulo) between 2 and 80),
  texto       text not null check (char_length(texto) between 10 and 6000),
  imagem_url  text,
  status      text not null default 'pendente' check (status in ('pendente', 'aprovado', 'recusado')),
  criado_em   timestamptz not null default now()
);
alter table public.relatos enable row level security;

-- Todo mundo vê os aprovados. O autor vê os próprios. ADM e dev veem tudo.
drop policy if exists "relatos: ver" on public.relatos;
create policy "relatos: ver" on public.relatos
  for select using (status = 'aprovado' or autor = auth.uid() or public.sou_adm());

-- Quem tem conta manda relato, mas ele sempre entra como pendente
drop policy if exists "relatos: enviar" on public.relatos;
create policy "relatos: enviar" on public.relatos
  for insert to authenticated
  with check (autor = auth.uid() and status = 'pendente' and not public.estou_banido());

-- Só ADM e dev aprovam ou recusam
drop policy if exists "relatos: moderar" on public.relatos;
create policy "relatos: moderar" on public.relatos
  for update to authenticated
  using (public.sou_adm()) with check (public.sou_adm());

-- ADM e dev apagam qualquer um. O autor apaga o próprio enquanto está pendente.
drop policy if exists "relatos: apagar" on public.relatos;
create policy "relatos: apagar" on public.relatos
  for delete to authenticated
  using (public.sou_adm() or (autor = auth.uid() and status = 'pendente'));

-- ---------- BANIMENTO ----------
--   ADM: bane ou desbane membros e veteranos.
--   Desenvolvedor: bane ou desbane qualquer um, menos outro desenvolvedor.
create or replace function public.banir(alvo uuid, banir boolean)
returns void language plpgsql security definer set search_path = '' as $$
declare
  eu    text := public.minha_patente();
  atual text;
begin
  select patente into atual from public.perfis where id = alvo;
  if atual is null then raise exception 'Perfil não encontrado'; end if;
  if alvo = auth.uid() then raise exception 'Você não pode banir a si mesmo'; end if;
  if atual = 'dev' then raise exception 'Não dá para banir um desenvolvedor'; end if;
  if eu = 'dev' then
    null;
  elsif eu = 'adm' then
    if atual = 'adm' then raise exception 'Só o desenvolvedor pode banir um ADM'; end if;
  else
    raise exception 'Sem permissão';
  end if;
  update public.perfis set banido = banir where id = alvo;
end; $$;
revoke all on function public.banir(uuid, boolean) from public, anon;
grant execute on function public.banir(uuid, boolean) to authenticated;

-- ---------- DENÚNCIAS ----------
create table if not exists public.denuncias (
  id         bigint generated always as identity primary key,
  autor      uuid not null default auth.uid() references public.perfis(id) on delete cascade,
  relato_id  bigint not null references public.relatos(id) on delete cascade,
  regra      int not null check (regra between 1 and 6),
  detalhe    text check (char_length(detalhe) <= 500),
  status     text not null default 'aberta' check (status in ('aberta', 'resolvida', 'descartada')),
  criado_em  timestamptz not null default now()
);
-- Cada pessoa só pode denunciar o mesmo relato uma vez
create unique index if not exists denuncias_uma_por_pessoa on public.denuncias (autor, relato_id);
alter table public.denuncias enable row level security;

drop policy if exists "denuncias: ver" on public.denuncias;
create policy "denuncias: ver" on public.denuncias
  for select to authenticated using (autor = auth.uid() or public.sou_adm());
drop policy if exists "denuncias: enviar" on public.denuncias;
create policy "denuncias: enviar" on public.denuncias
  for insert to authenticated
  with check (autor = auth.uid() and status = 'aberta' and not public.estou_banido());
drop policy if exists "denuncias: resolver" on public.denuncias;
create policy "denuncias: resolver" on public.denuncias
  for update to authenticated using (public.sou_adm()) with check (public.sou_adm());
drop policy if exists "denuncias: apagar" on public.denuncias;
create policy "denuncias: apagar" on public.denuncias
  for delete to authenticated using (public.sou_adm());

-- ---------- TV DO SINTONIZADOR (só ADM e desenvolvedor mexem) ----------
create table if not exists public.tv_canais (
  canal      int primary key check (canal between 0 and 99),
  titulo     text not null default '' check (char_length(titulo) <= 80),
  tipo       text not null check (tipo in ('youtube', 'arquivo')),
  url        text not null,
  criado_em  timestamptz not null default now()
);
alter table public.tv_canais enable row level security;

drop policy if exists "tv: todos veem" on public.tv_canais;
create policy "tv: todos veem" on public.tv_canais for select using (true);
drop policy if exists "tv: dev coloca" on public.tv_canais;
drop policy if exists "tv: dev troca" on public.tv_canais;
drop policy if exists "tv: dev tira" on public.tv_canais;
drop policy if exists "tv: adm coloca" on public.tv_canais;
create policy "tv: adm coloca" on public.tv_canais
  for insert to authenticated with check (public.sou_adm() and not public.estou_banido());
drop policy if exists "tv: adm troca" on public.tv_canais;
create policy "tv: adm troca" on public.tv_canais
  for update to authenticated using (public.sou_adm() and not public.estou_banido()) with check (public.sou_adm() and not public.estou_banido());
drop policy if exists "tv: adm tira" on public.tv_canais;
create policy "tv: adm tira" on public.tv_canais
  for delete to authenticated using (public.sou_adm() and not public.estou_banido());

-- ---------- RÁDIO (músicas: ADM e desenvolvedor adicionam) ----------
create table if not exists public.musicas (
  id         bigint generated always as identity primary key,
  titulo     text not null check (char_length(titulo) between 1 and 80),
  artista    text not null default '' check (char_length(artista) <= 80),
  url        text not null,
  enviada_por uuid default auth.uid() references public.perfis(id) on delete set null,
  criado_em  timestamptz not null default now()
);
alter table public.musicas enable row level security;
drop policy if exists "musicas: todos ouvem" on public.musicas;
create policy "musicas: todos ouvem" on public.musicas for select using (true);
drop policy if exists "musicas: adm adiciona" on public.musicas;
create policy "musicas: adm adiciona" on public.musicas
  for insert to authenticated with check (public.sou_adm());
drop policy if exists "musicas: adm edita" on public.musicas;
create policy "musicas: adm edita" on public.musicas
  for update to authenticated using (public.sou_adm()) with check (public.sou_adm());
drop policy if exists "musicas: adm tira" on public.musicas;
create policy "musicas: adm tira" on public.musicas
  for delete to authenticated using (public.sou_adm());

-- ---------- ARQUIVOS (fotos, vídeos e músicas) ----------
-- "sinal": fotos de perfil e imagens dos relatos (até 2 MB)
-- "tv": vídeos da TV (até 50 MB, só ADM e desenvolvedor enviam)
-- "musica": músicas da rádio (até 20 MB, ADM e desenvolvedor enviam)
insert into storage.buckets (id, name, public, file_size_limit, allowed_mime_types)
values ('sinal', 'sinal', true, 2097152, array['image/jpeg', 'image/png', 'image/webp'])
on conflict (id) do nothing;
insert into storage.buckets (id, name, public, file_size_limit, allowed_mime_types)
values ('tv', 'tv', true, 52428800, array['video/mp4', 'video/webm'])
on conflict (id) do nothing;
insert into storage.buckets (id, name, public, file_size_limit, allowed_mime_types)
values ('musica', 'musica', true, 20971520, array['audio/mpeg', 'audio/mp3', 'audio/ogg', 'audio/wav', 'audio/x-wav', 'audio/mp4', 'audio/aac', 'audio/webm'])
on conflict (id) do nothing;

-- Cada um envia imagens só na própria pasta (pasta = id da conta)
drop policy if exists "sinal: enviar na propria pasta" on storage.objects;
create policy "sinal: enviar na propria pasta" on storage.objects
  for insert to authenticated
  with check (bucket_id = 'sinal' and (storage.foldername(name))[1] = auth.uid()::text);
drop policy if exists "sinal: apagar" on storage.objects;
create policy "sinal: apagar" on storage.objects
  for delete to authenticated
  using (bucket_id = 'sinal' and ((storage.foldername(name))[1] = auth.uid()::text or public.sou_adm()));

drop policy if exists "tv: dev envia video" on storage.objects;
drop policy if exists "tv: dev apaga video" on storage.objects;
drop policy if exists "tv: adm envia video" on storage.objects;
create policy "tv: adm envia video" on storage.objects
  for insert to authenticated with check (bucket_id = 'tv' and public.sou_adm() and not public.estou_banido());
drop policy if exists "tv: adm apaga video" on storage.objects;
create policy "tv: adm apaga video" on storage.objects
  for delete to authenticated using (bucket_id = 'tv' and public.sou_adm() and not public.estou_banido());

drop policy if exists "musica: adm envia" on storage.objects;
create policy "musica: adm envia" on storage.objects
  for insert to authenticated with check (bucket_id = 'musica' and public.sou_adm());
drop policy if exists "musica: adm apaga" on storage.objects;
create policy "musica: adm apaga" on storage.objects
  for delete to authenticated using (bucket_id = 'musica' and public.sou_adm());

-- =====================================================================
-- VIRAR DESENVOLVEDOR (faça só uma vez, DEPOIS de criar a sua conta no site)
-- Tire os dois traços do começo da linha abaixo, troque o e-mail pelo seu
-- e aperte Run de novo:
--
-- update public.perfis set patente = 'dev' where id = (select id from auth.users where email = 'SEU-EMAIL@exemplo.com');
-- =====================================================================
