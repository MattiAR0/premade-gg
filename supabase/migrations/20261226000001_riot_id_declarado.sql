-- ════════════════════════════════════════════════════════════
-- Riot ID y rango declarados por el jugador, sin llamar a Riot ni a HenrikDev.
--
-- Por qué: la clave de desarrollo de Riot caduca cada 24 h y no se puede usar en un producto
-- público, y HenrikDev no es un servicio soportado por Riot. Con la clave caducada nadie podía
-- registrarse. Mientras no haya clave de producción ni RSO, PremadeGG no pide nada a esas API.
--
-- 1. El Riot ID se parte en dos. profiles.riot_id guarda solo el nombre de juego (público) y
--    riot_identities.riot_tag, privada, el tag. Sin el tag no se puede agregar a nadie en el
--    juego ni saber qué cuenta es. Solo lo ven sus compañeros aceptados (get_riot_ids).
-- 2. declare_riot_account sustituye a riot-link: el jugador escribe Riot ID, región y rango. Nadie
--    comprueba que sean suyos, así que un Riot ID repetido no se rechaza: rechazarlo dejaría que
--    quien lo escribiera antes bloquease a su dueño, y diría a cualquiera quién está registrado.
-- 3. Se borran los datos que venían de Riot y HenrikDev: PUUID, nivel, tarjeta y verificación.
-- 4. El karma que se conserva 90 días al borrar la cuenta se reconoce por el email confirmado, no
--    por el PUUID. Con un Riot ID sin comprobar, alguien podría escribir el de otro, ganarse una
--    suspensión, borrar la cuenta y dejársela a su dueño.
--
-- Despliegue: aplicar esta migración, publicar la web y borrar riot-link, riot-validate,
-- riot-refresh y riot-verify (leen columnas que ya no existen).
-- ════════════════════════════════════════════════════════════


-- ── 1. Nombre público y tag privado ──────────────────────────
alter table public.riot_identities
  drop column puuid,
  add column riot_tag text;

insert into public.riot_identities (user_id, riot_tag)
select id, substring(riot_id from '#([^#]*)$')
from public.profiles
where riot_id like '%#%'
on conflict (user_id) do update set riot_tag = excluded.riot_tag;

delete from public.riot_identities where riot_tag is null;

alter table public.riot_identities
  alter column riot_tag set not null,
  add constraint riot_identities_riot_tag_check check (riot_tag ~ '^[[:alnum:]]{3,5}$');

-- Los avisos ya enviados llevan el Riot ID entero en el texto: se quita el tag
update public.notifications n
set message = replace(n.message, p.riot_id, regexp_replace(p.riot_id, '#[^#]*$', ''))
from public.profiles p
where p.riot_id like '%#%' and position(p.riot_id in n.message) > 0;

-- Dos jugadores pueden llamarse igual con distinto tag
alter table public.profiles drop constraint profiles_riot_id_key;

update public.profiles
set riot_id = regexp_replace(riot_id, '#[^#]*$', '')
where riot_id like '%#%';

comment on column public.profiles.riot_id is
  'Nombre de juego declarado por el jugador, sin el tag (público). El tag va en riot_identities.';
comment on table public.riot_identities is
  'Tag del Riot ID declarado. Privada: solo se lee con get_riot_ids.';

-- Antes el nombre venía de Riot; ahora es texto libre
drop trigger profiles_block_profanity on public.profiles;
create trigger profiles_block_profanity
  before insert or update of bio, riot_id on public.profiles
  for each row execute function public.block_profanity_columns(
    'bio', 'Tu biografía contiene palabras malsonantes. Cámbiala para poder guardar el perfil.',
    'riot_id', 'Tu nombre de juego contiene palabras malsonantes y aquí es público. Escríbenos desde el enlace de contacto del pie si es el que usas en Valorant.'
  );


-- ── 2. Fuera la verificación y los datos de HenrikDev ────────
select cron.unschedule('premadegg-riot-verification-cleanup');
select cron.unschedule('premadegg-riot-identities-cleanup');

drop trigger on_profile_deleted_remember_riot on public.profiles;
drop function public.remember_deleted_riot_account();
drop function public.link_riot_account(uuid, text, text, text, text, text, text, integer, text);
drop function public.release_unverified_riot_id(uuid, text, text);
drop function public.restore_riot_account(uuid, text, boolean);
drop function public.remember_riot_identity_hash(uuid, text);
drop table public.riot_challenges;
drop table public.riot_identity_hashes;

create or replace function public.user_json(p public.profiles)
returns jsonb
language sql
stable
set search_path = ''
as $$
  select jsonb_build_object(
    '_id', p.id,
    'riotId', coalesce(p.riot_id, 'Sin nombre'),
    'region', p.region,
    'rank', p.rank,
    'role', p.role,
    'roles', to_jsonb(p.roles),
    'schedule', p.schedule,
    'karma', p.karma,
    'reviewCount', p.review_count,
    'trustKarma', p.trust_karma,
    'bio', p.bio,
    'profileImage', p.profile_image,
    'profileImageType', p.profile_image_type,
    'favoriteAgents', to_jsonb(p.favorite_agents),
    'favoriteRole', p.favorite_role,
    'socialLinks', p.social_links,
    'availability', p.availability,
    'lookingForTeam', p.looking_for_team,
    'lftDetails', p.lft_details,
    'isCoach', p.is_coach,
    'coachDetails', p.coach_details,
    'onboarded', p.onboarded,
    'createdAt', p.created_at
  );
$$;

-- Quien quita su Riot ID sigue en sus equipos y chats: los demás lo ven como "Sin nombre" (con un
-- null la página del equipo no se podía abrir). Él mismo recibe null hasta que escribe otro.
create or replace function public.get_me()
returns jsonb
language sql
stable
set search_path = ''
as $$
  select public.user_json(p) || jsonb_build_object(
    'riotId', p.riot_id,
    'email', auth.jwt() ->> 'email',
    'isModerator', public.is_moderator(),
    'suspendedUntil', public.my_suspended_until(),
    'termsVersion', public.my_terms_version()
  )
  from public.profiles p
  where p.id = auth.uid();
$$;

create or replace function public.conversation_json(c conversations, p_viewer uuid)
 RETURNS jsonb
 LANGUAGE sql
 STABLE
 SET search_path TO ''
AS $function$
  select jsonb_build_object(
    '_id', c.id,
    'participants', coalesce((
      select jsonb_agg(public.user_json(p) order by cp.joined_at)
      from public.conversation_participants cp
      join public.profiles p on p.id = cp.user_id
      where cp.conversation_id = c.id
    ), '[]'::jsonb),
    'type', c.type,
    'name', c.name,
    'groupImage', c.group_image,
    'admin', (
      select jsonb_build_object('_id', p.id, 'riotId', coalesce(p.riot_id, 'Sin nombre'))
      from public.profiles p
      where p.id = c.admin_id
    ),
    'teamId', c.team_id,
    'lastMessage', case when c.last_message_at is null then null else jsonb_build_object(
      'content', c.last_message_content,
      'sender', c.last_message_sender,
      'createdAt', c.last_message_at
    ) end,
    'unreadCount', (
      select count(*)
      from public.messages m
      join public.conversation_participants cp
        on cp.conversation_id = m.conversation_id and cp.user_id = p_viewer
      where m.conversation_id = c.id
        and m.sender_id <> p_viewer
        and m.created_at > cp.last_read_at
    ),
    'createdAt', c.created_at,
    'updatedAt', c.updated_at
  );
$function$;

alter table public.profiles
  drop column riot_verified_at,
  drop column card_image,
  drop column account_level,
  drop column last_rank_update;

-- 'riot_card' se queda en el enum (Postgres no permite quitar valores), pero ya no se usa
alter table public.profiles alter column profile_image_type set default 'avatar';
update public.profiles set profile_image_type = 'avatar' where profile_image_type = 'riot_card';


-- ── 3. Karma de una cuenta borrada, por email confirmado ─────
-- Las huellas anteriores son de PUUID: ya no podrían coincidir con nada, así que se borran
delete from public.riot_account_history;
alter table public.riot_account_history rename to deleted_account_history;
alter table public.deleted_account_history rename column puuid_hash to identity_hash;
alter function public.puuid_hash(text) rename to identity_hash;

-- BEFORE DELETE en auth.users: el email, las valoraciones y la suspensión todavía existen.
-- Sin email confirmado no se guarda nada: alguien podría registrarse con el de otra persona.
create function public.remember_deleted_account()
returns trigger
language plpgsql
security definer
set search_path = ''
as $$
declare
  v_sum integer;
  v_count integer;
  v_until timestamptz;
begin
  if old.email is null or old.email_confirmed_at is null then
    return old;
  end if;

  select coalesce(sum(r.rating), 0)::integer, count(*)::integer
  into v_sum, v_count
  from public.reputations r
  where r.target_id = old.id;

  select v_sum + p.karma_carry_sum, v_count + p.karma_carry_count
  into v_sum, v_count
  from public.profiles p
  where p.id = old.id;

  select s.until into v_until from public.suspensions s where s.user_id = old.id and s.until > now();

  -- Sin valoraciones ni suspensión no hay nada que conservar
  if coalesce(v_count, 0) = 0 and v_until is null then
    return old;
  end if;

  insert into public.deleted_account_history (identity_hash, rating_sum, rating_count, suspended_until)
  values (public.identity_hash('email:' || lower(old.email)), coalesce(v_sum, 0), coalesce(v_count, 0), v_until)
  on conflict (identity_hash) do update
  set rating_sum = excluded.rating_sum,
      rating_count = excluded.rating_count,
      suspended_until = excluded.suspended_until,
      deleted_at = now(),
      expires_at = now() + interval '90 days';

  return old;
end;
$$;
revoke execute on function public.remember_deleted_account() from public, anon, authenticated;

create trigger on_auth_user_deleted_remember
  before delete on auth.users
  for each row execute function public.remember_deleted_account();

-- Se llama al confirmar el email y, por si acaso, al declarar el Riot ID. Como el email está confirmado, es la misma persona: recupera
-- todo, lo bueno y lo malo.
create function public.restore_deleted_account(p_user uuid)
returns boolean
language plpgsql
security definer
set search_path = ''
as $$
declare
  h public.deleted_account_history%rowtype;
  v_email text;
  v_suspended boolean;
begin
  select u.email into v_email from auth.users u where u.id = p_user and u.email_confirmed_at is not null;
  if v_email is null then
    return false;
  end if;

  delete from public.deleted_account_history
  where identity_hash = public.identity_hash('email:' || lower(v_email)) and expires_at > now()
  returning * into h;
  if h.identity_hash is null then
    return false;
  end if;

  update public.profiles
  set karma_carry_sum = karma_carry_sum + h.rating_sum,
      karma_carry_count = karma_carry_count + h.rating_count
  where id = p_user;
  perform public.refresh_karma(p_user);

  v_suspended := coalesce(h.suspended_until > now(), false);
  if v_suspended then
    insert into public.suspensions (user_id, until, carried_until)
    values (p_user, h.suspended_until, h.suspended_until)
    on conflict (user_id) do update
    set until = greatest(public.suspensions.until, excluded.until),
        carried_until = greatest(public.suspensions.carried_until, excluded.carried_until);
  end if;

  insert into public.notifications (recipient_id, sender_id, type, message)
  values (
    p_user, null, 'riot_history_restored',
    left(
      'Hemos recuperado el karma'
      || case when v_suspended
           then ' y la suspensión (hasta el ' || to_char(h.suspended_until at time zone 'Europe/Madrid', 'DD/MM/YYYY HH24:MI') || ')'
           else '' end
      || ' de una cuenta anterior con este email que se borró hace menos de 90 días. Si crees que es un error, escríbenos desde el enlace de contacto del pie y lo revisará una persona.',
      300
    )
  );

  return true;
end;
$$;
revoke execute on function public.restore_deleted_account(uuid) from public, anon, authenticated;

-- Al confirmar el email (o al cambiarlo por otro), sin esperar a que complete el perfil: si no, un
-- suspendido volvería con el mismo email y usaría chats y equipos sin su suspensión.
-- Si algo falla, el alta sigue adelante y se vuelve a intentar en declare_riot_account.
create function public.restore_on_email_confirmed()
returns trigger
language plpgsql
security definer
set search_path = ''
as $$
begin
  begin
    perform public.restore_deleted_account(new.id);
  exception when others then
    raise warning 'No se pudo restaurar el historial de la cuenta %: %', new.id, sqlerrm;
  end;
  return null;
end;
$$;
revoke execute on function public.restore_on_email_confirmed() from public, anon, authenticated;

-- Los triggers van por orden alfabético: estos, después de on_auth_user_created, que crea el perfil
create trigger on_auth_user_restore_insert
  after insert on auth.users
  for each row when (new.email_confirmed_at is not null)
  execute function public.restore_on_email_confirmed();
create trigger on_auth_user_restore_update
  after update of email, email_confirmed_at on auth.users
  for each row when (
    new.email_confirmed_at is not null
    and (old.email_confirmed_at is null or old.email is distinct from new.email)
  )
  execute function public.restore_on_email_confirmed();

select cron.schedule(
  'premadegg-deleted-accounts-cleanup',
  '17 * * * *',
  $$ delete from public.deleted_account_history where expires_at < now(); $$
);


-- ── 4. Declarar el Riot ID (registro y onboarding) ───────────
create function public.declare_riot_account(
  p_riot_id text,
  p_region text,
  p_rank text,
  p_role text,
  p_schedule text,
  p_accept_terms boolean
)
returns jsonb
language plpgsql
security definer
set search_path = ''
as $$
declare
  v_uid uuid := public.require_uid();
  v_riot_id text := normalize(btrim(coalesce(p_riot_id, '')), nfc);
  v_name text := btrim(regexp_replace(regexp_replace(v_riot_id, '#[^#]*$', ''), '\s+', ' ', 'g'));
  v_tag text := btrim(coalesce(substring(v_riot_id from '#([^#]*)$'), ''));
begin
  perform public.rl_check(v_uid::text, 'riot_link', 10, 3600);

  if p_accept_terms is not true then
    raise exception 'Para usar PremadeGG tienes que aceptar los términos de uso y tener 16 años o más.';
  end if;
  -- Como en Riot: nombre de 3 a 16 caracteres y tag de 3 a 5 letras o números. En el nombre solo
  -- letras y números de cualquier alfabeto (con las marcas del tailandés), espacio y . _ ' -
  -- Nada invisible: ni caracteres de control ni los rellenos hangul, que cuentan como letras.
  if char_length(v_name) not between 3 and 16
     or v_name !~ '^[[:alnum:]\u0E31\u0E34-\u0E3A\u0E47-\u0E4E ._''-]+$'
     or v_name !~ '[[:alnum:]]'
     or v_riot_id ~ '[\u115F\u1160\u3164\uFFA0]' then
    raise exception 'Escribe tu nombre de juego tal como sale en Valorant, sin el tag (de 3 a 16 caracteres).';
  end if;
  if v_tag !~ '^[[:alnum:]]{3,5}$' then
    raise exception 'El tag tiene de 3 a 5 letras o números, sin la almohadilla (por ejemplo, EUW).';
  end if;
  if nullif(p_region, '') is null then
    raise exception 'Elige tu región.';
  end if;
  if nullif(p_rank, '') is null then
    raise exception 'Elige tu rango actual.';
  end if;
  if nullif(p_role, '') is null then
    raise exception 'Elige tu rol principal.';
  end if;
  if char_length(btrim(coalesce(p_schedule, ''))) not between 1 and 40 then
    raise exception 'Elige cuándo sueles jugar.';
  end if;

  insert into public.consents (user_id, document, version)
  values (v_uid, 'terms_privacy', public.current_terms_version())
  on conflict do nothing;

  insert into public.riot_identities (user_id, riot_tag)
  values (v_uid, v_tag)
  on conflict (user_id) do update set riot_tag = excluded.riot_tag;

  update public.profiles
  set riot_id = v_name,
      region = p_region::public.region,
      rank = p_rank::public.valorant_rank,
      role = p_role::public.valorant_role,
      schedule = btrim(p_schedule),
      onboarded = true
  where id = v_uid;

  perform public.restore_deleted_account(v_uid);

  return public.get_me();
end;
$$;
revoke execute on function public.declare_riot_account(text, text, text, text, text, boolean) from public, anon;
grant execute on function public.declare_riot_account(text, text, text, text, text, boolean) to authenticated;


-- Una cuenta suspendida no edita su perfil, pero sí puede quitar su Riot ID y completar el alta: si
-- no, quien vuelve con una suspensión pendiente se quedaría en el onboarding, sin llegar a Ajustes
-- de cuenta para ver la decisión y recurrirla. Igual que en 20261107000002 salvo esa condición.
create or replace function public.enforce_rate_limits()
returns trigger
language plpgsql
security definer
set search_path = ''
as $$
declare
  v_uid uuid := auth.uid();
  v_key text;
begin
  if v_uid is null then
    return new;
  end if;
  v_key := v_uid::text;

  -- Suspensión: todo menos denunciar (y recurrir, que es un update de reports).
  -- En profiles solo cuenta la edición del propio perfil: el recálculo de karma
  -- de otro jugador también actualiza profiles.
  -- (if anidado: PL/pgSQL no corta el "or" y new.id no existe en todas las tablas)
  if tg_table_name <> 'reports' then
    if tg_table_name <> 'profiles' then
      perform public.assert_not_suspended();
    elsif new.id = v_uid and old.onboarded and new.onboarded then
      perform public.assert_not_suspended();
    end if;
  end if;

  case tg_table_name
    when 'reputations' then
      perform public.rl_check(v_key, 'review', 10, 86400);
    when 'lfg_posts' then
      perform public.rl_check(v_key, 'lfg_post_hour', 5, 3600);
      perform public.rl_check(v_key, 'lfg_post_day', 15, 86400);
      if (
        select count(*) from public.lfg_posts
        where author_id = new.author_id and status = 'open' and expires_at > now()
      ) >= 3 then
        raise exception 'Ya tienes 3 grupos abiertos: cierra alguno antes de crear otro.';
      end if;
    when 'lfg_members' then
      if new.status = 'pending' then
        perform public.rl_check(v_key, 'lfg_join', 20, 3600);
      elsif new.status = 'invited' then
        perform public.rl_check(v_key, 'invite', 30, 86400);
      end if;
    when 'team_invites' then
      perform public.rl_check(v_key, 'invite', 30, 86400);
    when 'teams' then
      perform public.rl_check(v_key, 'team', 2, 86400);
    when 'team_join_requests' then
      perform public.rl_check(v_key, 'team_join', 20, 86400);
    when 'conversations' then
      if new.type = 'group' then
        perform public.rl_check(v_key, 'group_chat', 5, 3600);
      else
        perform public.rl_check(v_key, 'direct_chat', 20, 3600);
      end if;
    when 'messages' then
      perform public.rl_check(v_key, 'message_minute', 20, 60);
      perform public.rl_check(v_key, 'message_hour', 300, 3600);
    when 'profiles' then
      if new.id = v_uid then
        perform public.rl_check(v_key, 'profile_update', 30, 3600);
      end if;
    when 'reports' then
      perform public.rl_check(v_key, 'report', 10, 86400);
    else
      null;
  end case;

  return new;
end;
$$;


-- ── 5. Quién ve el Riot ID completo ──────────────────────────
-- { "<id de usuario>": "Nombre#TAG" } de quienes el usuario actual puede ver: él mismo y los
-- jugadores que comparten con él un grupo LFG (aceptados los dos) o un equipo. El coach y el
-- staff no cuentan: se asignan sin que acepten. Con un bloqueo de por medio, nadie ve nada.
-- Va aparte de user_json a propósito: ese JSON también se manda por Realtime a otras personas.
create function public.get_riot_ids(p_users uuid[])
returns jsonb
language sql
stable
security definer
set search_path = ''
as $$
  select coalesce(jsonb_object_agg(p.id, p.riot_id || '#' || i.riot_tag), '{}'::jsonb)
  from public.profiles p
  join public.riot_identities i on i.user_id = p.id
  where p.id = any (p_users[1:50])
    and p.riot_id is not null
    and (
      p.id = (select auth.uid())
      or (
        not public.is_blocked_between((select auth.uid()), p.id)
        -- Para ver el de los demás hay que haber dado el propio
        and exists (select 1 from public.riot_identities mine where mine.user_id = (select auth.uid()))
        and (
          exists (
            select 1
            from public.lfg_members me
            join public.lfg_members other on other.post_id = me.post_id
            where me.user_id = (select auth.uid()) and me.status = 'accepted'
              and other.user_id = p.id and other.status = 'accepted'
          )
          or exists (
            select 1
            from public.team_players me
            join public.team_players other on other.team_id = me.team_id
            where me.user_id = (select auth.uid()) and other.user_id = p.id
          )
        )
      )
    );
$$;
revoke execute on function public.get_riot_ids(uuid[]) from public, anon;
grant execute on function public.get_riot_ids(uuid[]) to authenticated;


-- ── 6. Desvincular ───────────────────────────────────────────
create or replace function public.unlink_my_riot_account()
returns jsonb
language plpgsql
security definer
set search_path = ''
as $$
declare
  v_uid uuid := public.require_uid();
begin
  update public.profiles
  set riot_id = null, onboarded = false, looking_for_team = false, rank = null
  where id = v_uid and riot_id is not null;
  if not found then
    raise exception 'No tienes ningún Riot ID guardado.' using errcode = 'P0002';
  end if;

  delete from public.riot_identities where user_id = v_uid;

  update public.lfg_posts set status = 'closed'
  where author_id = v_uid and status in ('open', 'full');

  return jsonb_build_object('message', 'Riot ID borrado');
end;
$$;


-- ── 7. Buscar por nombre ─────────────────────────────────────
-- Si se pega un Riot ID entero se busca solo el nombre: el tag no es público y no hay que
-- confirmar si es correcto.
create or replace function public.search_users(p_q text)
returns jsonb
language sql
stable
set search_path = ''
as $$
  with q as (select btrim(split_part(coalesce(p_q, ''), '#', 1)) as name)
  select coalesce(jsonb_agg(public.user_json(x.prof)), '[]'::jsonb)
  from (
    select p as prof
    from public.profiles p, q
    where char_length(q.name) >= 2
      and p.onboarded
      and p.riot_id ilike '%' || replace(replace(replace(q.name, '\', '\\'), '%', '\%'), '_', '\_') || '%'
    order by p.riot_id, p.id
    limit 10
  ) x;
$$;


-- ── 8. El rango se edita en el perfil ────────────────────────
-- Igual que en 20261025000007_multi_roles.sql, con el rango y sin la tarjeta de Riot.
create or replace function public.update_my_profile(p_data jsonb)
returns jsonb
language plpgsql
security definer
set search_path = ''
as $$
declare
  v_uid uuid := public.require_uid();
  v_profile public.profiles;
  v_roles public.valorant_role[];
begin
  -- Roles: sin repetir, en el orden del enum; al menos uno. El trigger deja role = roles[1].
  if p_data ? 'roles' then
    select coalesce(array_agg(distinct r order by r), '{}')
    into v_roles
    from jsonb_array_elements_text(coalesce(p_data -> 'roles', '[]'::jsonb)) as e(v)
    cross join lateral (select e.v::public.valorant_role as r) x;
    if cardinality(v_roles) = 0 then
      raise exception 'Elige al menos un rol';
    end if;
  end if;

  update public.profiles p set
    bio = case when p_data ? 'bio' then coalesce(p_data ->> 'bio', '') else p.bio end,
    profile_image = case when p_data ? 'profileImage' then p_data ->> 'profileImage' else p.profile_image end,
    profile_image_type = case when p_data ? 'profileImageType'
      then coalesce(nullif(nullif(p_data ->> 'profileImageType', ''), 'riot_card'), 'avatar')::public.profile_image_type
      else p.profile_image_type end,
    favorite_agents = case when p_data ? 'favoriteAgents'
      then array(select jsonb_array_elements_text(coalesce(p_data -> 'favoriteAgents', '[]'::jsonb)))
      else p.favorite_agents end,
    rank = coalesce(nullif(p_data ->> 'rank', '')::public.valorant_rank, p.rank),
    roles = case when p_data ? 'roles' then v_roles else p.roles end,
    favorite_role = case when p_data ? 'favoriteRole'
      then nullif(p_data ->> 'favoriteRole', '')::public.valorant_role else p.favorite_role end,
    social_links = case when p_data ? 'socialLinks'
      then p.social_links || coalesce(p_data -> 'socialLinks', '{}'::jsonb) else p.social_links end,
    availability = case when p_data ? 'availability'
      then coalesce(p_data -> 'availability', '{}'::jsonb) else p.availability end,
    schedule = case when p_data ? 'schedule' then p_data ->> 'schedule' else p.schedule end,
    looking_for_team = case when p_data ? 'lookingForTeam'
      then coalesce((p_data ->> 'lookingForTeam')::boolean, false) else p.looking_for_team end,
    lft_details = case when p_data ? 'lftDetails' then coalesce(p_data ->> 'lftDetails', '') else p.lft_details end,
    is_coach = case when p_data ? 'isCoach'
      then coalesce((p_data ->> 'isCoach')::boolean, false) else p.is_coach end,
    coach_details = case when p_data ? 'coachDetails' then coalesce(p_data ->> 'coachDetails', '') else p.coach_details end
  where p.id = v_uid
  returning * into v_profile;

  if v_profile.id is null then
    raise exception 'Usuario no encontrado' using errcode = 'P0002';
  end if;

  return public.user_json(v_profile) || jsonb_build_object('email', auth.jwt() ->> 'email');
end;
$$;


-- ── 9. Versión nueva de los términos y la privacidad ─────────
-- Debe coincidir con LEGAL.termsVersion (client/src/app/legal/legal-info.ts).
create or replace function public.current_terms_version()
returns text
language sql
immutable
set search_path = ''
as $$ select '2026-12-26'::text; $$;
