-- Torneo de fútbol: configuración de Supabase
-- Pegar todo en SQL Editor > New query > Run. Se puede correr una sola vez.

-- 1) Tabla con el estado del torneo (un solo registro)
create table if not exists public.torneo (
  id text primary key,
  estado jsonb not null,
  updated_at timestamptz not null default now()
);

-- 2) Lista de organizadores (los mails que pueden editar)
create table if not exists public.organizadores (
  email text primary key
);
insert into public.organizadores (email) values
  ('fhzentrenamientos@gmail.com')   -- Hernán
  -- , ('MAIL_DE_DIEGO')            -- Diego: sacá los guiones del principio y poné su mail
on conflict do nothing;

create or replace function public.es_organizador()
returns boolean language sql stable security definer set search_path = public as $$
  select exists (select 1 from public.organizadores where lower(email) = lower(auth.jwt() ->> 'email'));
$$;

-- 3) Seguridad: todos leen, solo organizadores editan
alter table public.torneo enable row level security;
alter table public.organizadores enable row level security;
drop policy if exists "todos leen" on public.torneo;
drop policy if exists "organizadores editan" on public.torneo;
create policy "todos leen" on public.torneo for select using (true);
create policy "organizadores editan" on public.torneo for all to authenticated
  using (public.es_organizador()) with check (public.es_organizador());

-- 3b) Permisos de la API (por si el proyecto no los da automáticamente)
grant usage on schema public to anon, authenticated;
grant select on public.torneo to anon, authenticated;
grant insert, update on public.torneo to authenticated;
grant execute on function public.es_organizador() to anon, authenticated;

-- 4) Tiempo real (marcador en vivo en todos los celulares)
do $$ begin
  alter publication supabase_realtime add table public.torneo;
exception when duplicate_object then null; end $$;

-- 5) Datos actuales del torneo (equipos, jugadores, fixture, reglas)
insert into public.torneo (id, estado) values ('actual', '{"config": {"cancha": "Cancha 8", "direccion": "Av. Crámer 3249, C1429AJG Cdad. Autónoma de Buenos Aires", "duracion": 120, "fecha": "2026-12-19", "hora": "16:00", "maps": "https://maps.app.goo.gl/D7cZdiDSpUCAiiRx6", "nombre": "Copa de Fin de Año", "pin": "1234"}, "equipos": [{"capitan": "0wqmymb", "color": "#2b2b2b", "id": "b2d5ilp", "jugadores": ["wwqtotp", "0wqmymb", "6aa6iix", "dttij87", "8q509vf"], "nombre": "Camicases"}, {"capitan": "f2rje9u", "color": "#2f7cf6", "id": "cv8m888", "jugadores": ["f2rje9u", "j7s1bt2", "700wygd", "3c1zfa8"], "nombre": "Equipo 2"}, {"capitan": "b8rt9ql", "color": "#ffd23f", "id": "5coutjx", "jugadores": ["b8rt9ql", "m066g24", "7e3rjwy", "v80yiiv"], "nombre": "Equipo 3"}, {"capitan": "kxmfh6i", "color": "#f4f4f4", "id": "b6tu6we", "jugadores": ["kxmfh6i", "7rasrjx", "oiv8q1s", "732ol03"], "nombre": "Equipo 4"}, {"capitan": "ee6s9t2", "color": "#e63946", "id": "0ahzmyk", "jugadores": ["ee6s9t2", "3z1yy5w", "6pa55lb", "wiwb3lt", "l3x99y9"], "nombre": "Equipo 5"}, {"capitan": "", "color": "#2ec27e", "id": "eq6xk2p", "jugadores": [], "nombre": "Equipo 6"}], "fixture": [{"a": "b2d5ilp", "b": "cv8m888", "id": "fx01"}, {"a": "5coutjx", "b": "b6tu6we", "id": "fx02"}, {"a": "0ahzmyk", "b": "eq6xk2p", "id": "fx03"}, {"a": "b2d5ilp", "b": "5coutjx", "id": "fx04"}, {"a": "cv8m888", "b": "0ahzmyk", "id": "fx05"}, {"a": "b6tu6we", "b": "eq6xk2p", "id": "fx06"}, {"a": "b2d5ilp", "b": "b6tu6we", "id": "fx07"}, {"a": "cv8m888", "b": "eq6xk2p", "id": "fx08"}, {"a": "5coutjx", "b": "0ahzmyk", "id": "fx09"}, {"a": "b2d5ilp", "b": "0ahzmyk", "id": "fx10"}, {"a": "cv8m888", "b": "b6tu6we", "id": "fx11"}, {"a": "5coutjx", "b": "eq6xk2p", "id": "fx12"}, {"a": "b2d5ilp", "b": "eq6xk2p", "id": "fx13"}, {"a": "cv8m888", "b": "5coutjx", "id": "fx14"}, {"a": "b6tu6we", "b": "0ahzmyk", "id": "fx15"}], "historial": [], "jugadores": [{"id": "wwqtotp", "nombre": "Diego"}, {"id": "0wqmymb", "nombre": "Angel"}, {"id": "6aa6iix", "nombre": "Belen"}, {"id": "dttij87", "nombre": "Agus Correa"}, {"id": "8q509vf", "nombre": "Valeria"}, {"id": "f2rje9u", "nombre": "Andi"}, {"id": "j7s1bt2", "nombre": "Colo"}, {"id": "700wygd", "nombre": "Carlos"}, {"id": "3c1zfa8", "nombre": "Franco"}, {"id": "b8rt9ql", "nombre": "Maira"}, {"id": "m066g24", "nombre": "Hernan"}, {"id": "7e3rjwy", "nombre": "Valen Cacopardo"}, {"id": "v80yiiv", "nombre": "Juan"}, {"id": "kxmfh6i", "nombre": "Santiago"}, {"id": "7rasrjx", "nombre": "Nico Fernandez"}, {"id": "oiv8q1s", "nombre": "Juan González"}, {"id": "732ol03", "nombre": "Agus Sansone"}, {"id": "ee6s9t2", "nombre": "Nico Femenia"}, {"id": "3z1yy5w", "nombre": "Rodrigo"}, {"id": "6pa55lb", "nombre": "Juana"}, {"id": "wiwb3lt", "nombre": "Victoria"}, {"id": "l3x99y9", "nombre": "Enzo"}], "partido": null, "reglas": {"goles": 0, "minutos": 7, "ptsE": 1, "ptsG": 3, "ptsP": 0, "texto": "• 6 equipos participantes.\n• Todos juegan contra todos.\n• Cada equipo disputa 5 partidos.\n• Cada partido dura 7 minutos.\n• Todos los partidos duran los 7 minutos completos: gana el equipo que tenga más goles.\n• Si hay empate al finalizar los 7 minutos, cada equipo suma 1 punto.\n\nTabla de posiciones: victoria 3 puntos, empate 1 punto, derrota 0 puntos."}, "v": 2}'::jsonb)
on conflict (id) do nothing;
