-- ════════════════════════════════════════════════════════════
-- Tests del Riot ID declarado, el tag privado y el historial de cuentas borradas (pgTAP)
-- Ejecutar: npm run db:test
-- ════════════════════════════════════════════════════════════
begin;
create extension if not exists pgtap with schema extensions;
select plan(58);

-- A y B: compañeros · C: desconocido · D: valora · E: sin email confirmado · M: moderador
insert into auth.users (id, email, aud, role, email_confirmed_at) values
  ('a2000000-0000-0000-0000-00000000000a', 'Ana@test.gg', 'authenticated', 'authenticated', now()),
  ('b2000000-0000-0000-0000-00000000000b', 'bea@test.gg', 'authenticated', 'authenticated', now()),
  ('c2000000-0000-0000-0000-00000000000c', 'carla@test.gg', 'authenticated', 'authenticated', now()),
  ('d2000000-0000-0000-0000-00000000000d', 'dario@test.gg', 'authenticated', 'authenticated', now()),
  ('e2000000-0000-0000-0000-00000000000e', 'sinconfirmar@test.gg', 'authenticated', 'authenticated', null),
  ('f2000000-0000-0000-0000-00000000000f', 'mod@test.gg', 'authenticated', 'authenticated', now());

create function pg_temp.login(p_id uuid) returns void language sql as $$
  select set_config('request.jwt.claims', json_build_object('sub', p_id, 'role', 'authenticated')::text, true);
$$;
grant execute on function pg_temp.login(uuid) to authenticated;

-- ── Declarar el Riot ID ──
select pg_temp.login('a2000000-0000-0000-0000-00000000000a');
set local role authenticated;

select throws_ok(
  $$ select public.declare_riot_account('Ana#EUW', 'eu', 'Gold', 'Duelist', 'Evenings', false) $$,
  'P0001', 'Para usar PremadeGG tienes que aceptar los términos de uso y tener 16 años o más.', 'hay que aceptar los términos'
);
select throws_ok(
  $$ select public.declare_riot_account('Ana#EUW', 'eu', 'Gold', 'Duelist', 'Evenings', null) $$,
  'P0001', null, 'null no cuenta como aceptar'
);
select throws_ok($$ select public.declare_riot_account('AnaSinTag', 'eu', 'Gold', 'Duelist', 'Evenings', true) $$, 'P0001', null, 'falta el tag');
select throws_ok($$ select public.declare_riot_account('Ana#E W', 'eu', 'Gold', 'Duelist', 'Evenings', true) $$, 'P0001', null, 'tag con espacios');
select throws_ok($$ select public.declare_riot_account('Ana#123456', 'eu', 'Gold', 'Duelist', 'Evenings', true) $$, 'P0001', null, 'tag demasiado largo');
select throws_ok($$ select public.declare_riot_account('Al#EUW', 'eu', 'Gold', 'Duelist', 'Evenings', true) $$, 'P0001', null, 'nombre demasiado corto');
select throws_ok($$ select public.declare_riot_account('Ana#Dos#EUW', 'eu', 'Gold', 'Duelist', 'Evenings', true) $$, 'P0001', null, 'nombre con almohadilla');
select throws_ok(
  format('select public.declare_riot_account(%L, ''eu'', ''Gold'', ''Duelist'', ''Evenings'', true)', 'An' || chr(8203) || 'a#EUW'),
  'P0001', null, 'nombre con caracteres invisibles'
);
select throws_ok(
  format('select public.declare_riot_account(%L, ''eu'', ''Gold'', ''Duelist'', ''Evenings'', true)', repeat(chr(12644), 4) || '#EUW'),
  'P0001', null, 'nombre hecho de rellenos en blanco'
);
select throws_ok(
  format('select public.declare_riot_account(%L, ''eu'', ''Gold'', ''Duelist'', ''Evenings'', true)', 'Ana#' || repeat(chr(12644), 3)),
  'P0001', null, 'tag hecho de rellenos en blanco'
);
select throws_ok($$ select public.declare_riot_account('...#EUW', 'eu', 'Gold', 'Duelist', 'Evenings', true) $$, 'P0001', null, 'nombre sin letras ni números');
select throws_ok($$ select public.declare_riot_account('Ana#EUW', 'eu', '', 'Duelist', 'Evenings', true) $$, 'P0001', 'Elige tu rango actual.', 'falta el rango');
select throws_ok($$ select public.declare_riot_account('Ana#EUW', 'eu', 'Challenger', 'Duelist', 'Evenings', true) $$, '22P02', null, 'rango que no existe');
reset role;
select ok(
  (select riot_id is null and not onboarded from public.profiles where id = 'a2000000-0000-0000-0000-00000000000a')
  and not exists (select 1 from public.consents where user_id = 'a2000000-0000-0000-0000-00000000000a'),
  'un intento fallido no guarda nada'
);

-- Los intentos fallidos no gastan límite (se deshacen con la transacción), los buenos sí
set local role authenticated;
select is(
  public.declare_riot_account('  Ana   Ñu #EUW ', 'eu', 'Gold', 'Duelist', 'Evenings', true) - array['createdAt', 'socialLinks', 'availability']
    @> '{"riotId": "Ana Ñu", "rank": "Gold", "region": "eu", "role": "Duelist", "onboarded": true}'::jsonb,
  true, 'declara el Riot ID y devuelve el perfil con el nombre sin el tag'
);
select is(public.get_me() ->> 'termsVersion', '2026-12-26', 'queda guardada la aceptación de los términos');
select ok(public.get_me()::text not like '%EUW%', 'el perfil no lleva el tag');
reset role;
select is(
  (select riot_tag from public.riot_identities where user_id = 'a2000000-0000-0000-0000-00000000000a'),
  'EUW', 'el tag se guarda en la tabla privada'
);

-- Un Riot ID repetido no se rechaza ni delata que ya está registrado
select pg_temp.login('c2000000-0000-0000-0000-00000000000c');
set local role authenticated;
select lives_ok(
  $$ select public.declare_riot_account('Ana Ñu#EUW', 'eu', 'Iron', 'Flex', 'Evenings', true) $$,
  'otra cuenta puede declarar el mismo Riot ID'
);
select throws_ok(
  $$ select public.declare_riot_account('Puta#EUW', 'eu', 'Iron', 'Flex', 'Evenings', true) $$,
  '23514', null, 'el nombre de juego pasa el filtro de palabras'
);
select lives_ok(
  $$ select public.declare_riot_account('Carla#ESP', 'eu', 'Iron', 'Flex', 'Evenings', true) $$,
  'y puede corregirlo'
);
reset role;

select pg_temp.login('b2000000-0000-0000-0000-00000000000b');
set local role authenticated;
select lives_ok($$ select public.declare_riot_account('ผู้เล่น#1234', 'ap', 'Gold', 'Sentinel', 'Evenings', true) $$, 'valen nombres en otros alfabetos');
select lives_ok($$ select public.declare_riot_account('Bea#1234', 'eu', 'Gold', 'Sentinel', 'Evenings', true) $$, 'B declara el suyo');
reset role;
select pg_temp.login('d2000000-0000-0000-0000-00000000000d');
set local role authenticated;
select lives_ok($$ select public.declare_riot_account('Dario#1234', 'eu', 'Gold', 'Sentinel', 'Evenings', true) $$, 'D declara el suyo');
reset role;

-- ── Quién ve el Riot ID completo ──
select set_config('request.jwt.claims', '', true);
insert into public.lfg_posts (id, author_id, title, team_size)
values ('99000000-0000-0000-0000-000000000009', 'a2000000-0000-0000-0000-00000000000a', 'Grupo de prueba', 3);
insert into public.lfg_members (post_id, user_id, status) values
  ('99000000-0000-0000-0000-000000000009', 'a2000000-0000-0000-0000-00000000000a', 'accepted'),
  ('99000000-0000-0000-0000-000000000009', 'b2000000-0000-0000-0000-00000000000b', 'accepted'),
  ('99000000-0000-0000-0000-000000000009', 'c2000000-0000-0000-0000-00000000000c', 'pending');

create function pg_temp.visible() returns jsonb language sql as $$
  select public.get_riot_ids(array[
    'a2000000-0000-0000-0000-00000000000a', 'b2000000-0000-0000-0000-00000000000b',
    'c2000000-0000-0000-0000-00000000000c', 'd2000000-0000-0000-0000-00000000000d']::uuid[]);
$$;
grant execute on function pg_temp.visible() to authenticated;

select pg_temp.login('a2000000-0000-0000-0000-00000000000a');
set local role authenticated;
select is(
  pg_temp.visible(),
  '{"a2000000-0000-0000-0000-00000000000a": "Ana Ñu#EUW", "b2000000-0000-0000-0000-00000000000b": "Bea#1234"}'::jsonb,
  'se ve el propio y el del compañero aceptado, no el de quien está pendiente ni el de un desconocido'
);
select pg_temp.login('c2000000-0000-0000-0000-00000000000c');
select is(
  pg_temp.visible(), '{"c2000000-0000-0000-0000-00000000000c": "Carla#ESP"}'::jsonb,
  'con la solicitud pendiente no se ve el de los miembros'
);
reset role;

-- El staff de un equipo se asigna sin que acepte: no cuenta
select set_config('request.jwt.claims', '', true);
insert into public.teams (id, name, tag, owner_id)
values ('88000000-0000-0000-0000-000000000008', 'Equipo del test', 'TST', 'c2000000-0000-0000-0000-00000000000c');
insert into public.team_players (team_id, user_id) values ('88000000-0000-0000-0000-000000000008', 'c2000000-0000-0000-0000-00000000000c');
insert into public.team_staff (team_id, user_id, role) values ('88000000-0000-0000-0000-000000000008', 'd2000000-0000-0000-0000-00000000000d', 'manager');
select pg_temp.login('c2000000-0000-0000-0000-00000000000c');
set local role authenticated;
select ok(not pg_temp.visible() ? 'd2000000-0000-0000-0000-00000000000d', 'poner a alguien de staff no enseña su Riot ID');
reset role;
insert into public.team_players (team_id, user_id) values ('88000000-0000-0000-0000-000000000008', 'b2000000-0000-0000-0000-00000000000b');
set local role authenticated;
select ok(pg_temp.visible() ? 'b2000000-0000-0000-0000-00000000000b', 'los jugadores del mismo equipo sí se ven');
reset role;

-- Quien no ha dado su Riot ID no ve el de los demás
select set_config('request.jwt.claims', '', true);
insert into public.team_players (team_id, user_id) values ('88000000-0000-0000-0000-000000000008', 'f2000000-0000-0000-0000-00000000000f');
select pg_temp.login('f2000000-0000-0000-0000-00000000000f');
set local role authenticated;
select is(pg_temp.visible(), '{}'::jsonb, 'sin Riot ID propio no se ve el de los compañeros');
reset role;

-- Bloqueo: ninguno de los dos ve nada del otro
insert into public.blocks (blocker_id, blocked_id) values ('b2000000-0000-0000-0000-00000000000b', 'a2000000-0000-0000-0000-00000000000a');
select pg_temp.login('a2000000-0000-0000-0000-00000000000a');
set local role authenticated;
select ok(not pg_temp.visible() ? 'b2000000-0000-0000-0000-00000000000b', 'un bloqueo oculta el Riot ID');

-- ── Desde la API ──
select throws_ok($$ select * from public.riot_identities $$, '42501', null, 'los tags no se leen desde la API');
select throws_ok($$ select * from public.deleted_account_history $$, '42501', null, 'el historial no se lee desde la API');
select throws_ok($$ select * from public.app_secrets $$, '42501', null, 'la clave del hash no se lee desde la API');
select throws_ok($$ select public.restore_deleted_account('a2000000-0000-0000-0000-00000000000a') $$, '42501', null, 'restaurar solo lo hace el servidor');
select throws_ok($$ select public.identity_hash('email:x') $$, '42501', null, 'el hash no se calcula desde la API');
select is(jsonb_array_length(public.search_users('Ana Ñu#ZZZ')), 1, 'buscar un Riot ID entero busca el nombre, sin confirmar el tag');
select is(jsonb_array_length(public.search_users('#EUW')), 0, 'no se puede buscar por tag');
reset role;
select set_config('request.jwt.claims', '', true);
set local role anon;
select throws_ok($$ select public.get_riot_ids(array['a2000000-0000-0000-0000-00000000000a']::uuid[]) $$, '42501', null, 'sin sesión no se piden Riot ID');
select throws_ok(
  $$ select public.declare_riot_account('Anon#EUW', 'eu', 'Gold', 'Duelist', 'Evenings', true) $$,
  '42501', null, 'sin sesión no se declara un Riot ID'
);
select ok(
  (select string_agg(to_jsonb(p)::text, '') from public.profiles p) not like '%EUW%',
  'el select directo a profiles tampoco da el tag'
);
reset role;

-- ── Editar el rango ──
select pg_temp.login('a2000000-0000-0000-0000-00000000000a');
set local role authenticated;
select is(public.update_my_profile('{"rank": "Diamond"}') ->> 'rank', 'Diamond', 'el jugador cambia su rango');
select is(public.update_my_profile('{"bio": "Hola"}') ->> 'rank', 'Diamond', 'guardar otra cosa no toca el rango');

-- ── Desvincular ──
select lives_ok($$ select public.unlink_my_riot_account() $$, 'el jugador borra su Riot ID');
select throws_ok($$ select public.unlink_my_riot_account() $$, 'P0002', null, 'sin Riot ID no hay nada que borrar');
reset role;
select ok(
  (select riot_id is null and rank is null and not onboarded from public.profiles where id = 'a2000000-0000-0000-0000-00000000000a')
  and not exists (select 1 from public.riot_identities where user_id = 'a2000000-0000-0000-0000-00000000000a')
  and not exists (select 1 from public.lfg_posts where author_id = 'a2000000-0000-0000-0000-00000000000a' and status <> 'closed'),
  'se borran nombre, tag y rango y se cierran sus grupos'
);

select is(
  public.user_json_by_id('a2000000-0000-0000-0000-00000000000a') ->> 'riotId', 'Sin nombre',
  'los demás ven a quien ha quitado su Riot ID como "Sin nombre"'
);

-- ── Karma de una cuenta borrada ──
select set_config('request.jwt.claims', '', true);
insert into public.reputations (author_id, target_id, rating) values
  ('d2000000-0000-0000-0000-00000000000d', 'a2000000-0000-0000-0000-00000000000a', 1),
  ('b2000000-0000-0000-0000-00000000000b', 'a2000000-0000-0000-0000-00000000000a', 2),
  ('d2000000-0000-0000-0000-00000000000d', 'e2000000-0000-0000-0000-00000000000e', 1);
insert into public.suspensions (user_id, until) values ('a2000000-0000-0000-0000-00000000000a', now() + interval '10 days');
delete from auth.users where id = 'a2000000-0000-0000-0000-00000000000a';
select ok(
  exists (
    select 1 from public.deleted_account_history
    where identity_hash = public.identity_hash('email:ana@test.gg') and rating_sum = 3 and rating_count = 2
      and suspended_until > now() and expires_at > now() + interval '89 days'
  ),
  'al borrar la cuenta se guardan 90 días las valoraciones y la suspensión'
);
delete from auth.users where id in ('e2000000-0000-0000-0000-00000000000e', 'c2000000-0000-0000-0000-00000000000c');
select is((select count(*)::int from public.deleted_account_history), 1, 'sin email confirmado o sin nada que conservar no se guarda nada');

-- Vuelve con el mismo email (da igual el Riot ID que declare)
insert into auth.users (id, email, aud, role, email_confirmed_at)
values ('a3000000-0000-0000-0000-00000000000a', 'ana@test.gg', 'authenticated', 'authenticated', null);
select ok(
  not exists (select 1 from public.suspensions where user_id = 'a3000000-0000-0000-0000-00000000000a')
  and exists (select 1 from public.deleted_account_history),
  'sin confirmar el email no se recupera ni se consume el historial'
);
update auth.users set email_confirmed_at = now() where id = 'a3000000-0000-0000-0000-00000000000a';
select ok(
  exists (select 1 from public.suspensions where user_id = 'a3000000-0000-0000-0000-00000000000a' and until > now()),
  'al confirmar el email vuelve la suspensión, aunque no haya completado el perfil'
);
select pg_temp.login('a3000000-0000-0000-0000-00000000000a');
set local role authenticated;
select ok(
  (public.declare_riot_account('OtraAna#EUW', 'eu', 'Gold', 'Duelist', 'Evenings', true) ->> 'suspendedUntil') is not null,
  'quien vuelve con el mismo email recupera la suspensión'
);
reset role;
select ok(
  (select karma = 1.5 and review_count = 2 from public.profiles where id = 'a3000000-0000-0000-0000-00000000000a')
  and (select count(*) = 1 from public.notifications where recipient_id = 'a3000000-0000-0000-0000-00000000000a' and type = 'riot_history_restored')
  and not exists (select 1 from public.deleted_account_history),
  'y el karma, con un aviso; el historial se consume'
);
select set_config('request.jwt.claims', '', true);
insert into public.reputations (author_id, target_id, rating)
values ('d2000000-0000-0000-0000-00000000000d', 'a3000000-0000-0000-0000-00000000000a', 5);
select ok(
  (select karma = 2.7 and review_count = 3 from public.profiles where id = 'a3000000-0000-0000-0000-00000000000a'),
  'las valoraciones nuevas cuentan junto a las heredadas'
);

-- Suspendido: no edita el perfil, pero sí puede quitar su Riot ID
select pg_temp.login('a3000000-0000-0000-0000-00000000000a');
set local role authenticated;
select throws_ok($$ select public.update_my_profile('{"bio": "hola"}') $$, null, null, 'un suspendido no edita su perfil');
select lives_ok($$ select public.unlink_my_riot_account() $$, 'pero puede quitar su Riot ID');
reset role;
select set_config('request.jwt.claims', '', true);

-- Revocar un recurso no borra la suspensión heredada
insert into public.moderators (user_id) values ('f2000000-0000-0000-0000-00000000000f');
insert into public.reports (id, reporter_id, target_type, target_id, target_user_id, reason, status, suspended_until, appeal_status, resolved_at)
values ('77000000-0000-0000-0000-000000000007', 'd2000000-0000-0000-0000-00000000000d', 'profile', 'a3000000-0000-0000-0000-00000000000a',
  'a3000000-0000-0000-0000-00000000000a', 'harassment', 'actioned', now() + interval '20 days', 'pending', now());
update public.suspensions set until = now() + interval '20 days' where user_id = 'a3000000-0000-0000-0000-00000000000a';
select pg_temp.login('f2000000-0000-0000-0000-00000000000f');
select lives_ok(
  $$ select public.resolve_appeal('77000000-0000-0000-0000-000000000007', true, 'Revocada en el test') $$,
  'el moderador revoca la decisión'
);
select ok(
  (select until = carried_until and until between now() + interval '9 days' and now() + interval '11 days'
   from public.suspensions where user_id = 'a3000000-0000-0000-0000-00000000000a'),
  'al revocar un recurso se mantiene la suspensión heredada'
);

-- Historial caducado: no se restaura
select set_config('request.jwt.claims', '', true);
insert into public.deleted_account_history (identity_hash, rating_sum, rating_count, expires_at)
values (public.identity_hash('email:bea@test.gg'), 1, 1, now() - interval '1 day');
select is(public.restore_deleted_account('b2000000-0000-0000-0000-00000000000b'), false, 'pasados 90 días no se restaura');

select * from finish();
rollback;
