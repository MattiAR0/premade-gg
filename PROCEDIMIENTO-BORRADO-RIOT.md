---
tags: [premadegg, riot, privacidad, procedimiento]
actualizado: 2026-12-26
---

# Procedimiento: solicitudes de borrado que reenvía Riot

> **Desde la migración `20261226000001_riot_id_declarado.sql`** PremadeGG no recibe datos de la API de Riot ni guarda PUUID: solo el Riot ID que escribe el propio jugador. Este procedimiento queda para atender una solicitud que traiga un Riot ID. Cuando haya clave de producción o RSO, hay que revisarlo.

Documento interno. Vuelta al [[INDICE]]. Lo cita [[RIOT-REGISTRO]] en "Data protection".

## Cuándo se aplica

1. **Riot reenvía una solicitud de borrado** de un jugador (derecho de supresión, art. 17 RGPD). Según los términos de la API de Riot (apartado sobre el RGPD), Riot pasa a los desarrolladores activos "una lista de identificadores" por sus canales; el ejemplo que dan es el `accountId`.
2. **Se pierde el acceso a la API de Riot** (fin de la clave o del registro del producto). Los términos obligan a borrar toda la información del juego. Ver el último apartado.

Un jugador que escribe directamente a PremadeGG no entra aquí: puede quitar su Riot ID o borrar su cuenta desde Ajustes de cuenta, y si no puede, se atiende como cualquier petición de derechos de la política de privacidad.

## Alguien usa el Riot ID o el nombre de otra persona

La política de privacidad promete retirarlo. El botón de moderación solo vacía la biografía y la foto, así que el nombre se quita a mano con el bloque del paso 2, sustituyendo la consulta de `v_users` por el identificador de la cuenta (el final de la dirección de su perfil): `v_users uuid[] := array['ID-DE-LA-CUENTA']::uuid[];`. Antes, comprobar la denuncia y avisar al usuario con el motivo.

## Quién y en qué plazo

- **Responsable:** el titular (Matti Johannes Ahola Rivas).
- **Dónde llegan:** al email de contacto del portal de desarrolladores de Riot y a `premagegg.app@gmail.com`. Revisar los dos al menos una vez por semana.
- **Plazo:** sin dilación y como máximo **un mes** desde que llega la lista (art. 12.3 RGPD). Los términos de Riot no fijan un plazo propio. Si Riot pide uno más corto, se cumple ese.

## Qué identificador llega

PremadeGG guarda el nombre de juego (`profiles.riot_id`) y el tag (`riot_identities.riot_tag`, tabla privada). No guarda ni el PUUID ni el `accountId`.

- Si la lista trae **Riot ID** (`Nombre#TAG`): seguir los pasos. Como nadie comprueba los Riot ID, puede haber más de una cuenta con el mismo.
- Si trae **PUUID, accountId** u otro identificador: no guardamos nada con lo que buscarlo. Responder a Riot pidiendo el Riot ID.

## Qué se borra

- `riot_identities`: el tag.
- `profiles`: nombre de juego y rango. La cuenta vuelve al onboarding y sus grupos LFG abiertos se cierran.

No se borra la cuenta de PremadeGG en sí (email, perfil, karma, valoraciones, mensajes). Si el jugador quiere borrarla, puede hacerlo desde Ajustes de cuenta. Si Riot pide expresamente borrar la cuenta entera, usar el borrado de cuenta (Edge Function `delete-account` o el panel de Supabase, Authentication → Users) después de este procedimiento.

## Pasos

### 1. Buscar al jugador

En el editor SQL de Supabase (proyecto de producción). Sustituye el valor de ejemplo:

```sql
select p.id as user_id, p.riot_id, i.riot_tag, p.onboarded
from public.profiles p
join public.riot_identities i on i.user_id = p.id
where lower(p.riot_id) = lower('Nombre') and lower(i.riot_tag) = lower('TAG');
```

### 2. Borrar

Todo va en una transacción: o se borra todo o nada.

```sql
do $$
declare
  v_name text := 'Nombre';
  v_tag text := 'TAG';
  v_users uuid[];
begin
  select coalesce(array_agg(p.id), '{}') into v_users
  from public.profiles p
  join public.riot_identities i on i.user_id = p.id
  where lower(p.riot_id) = lower(v_name) and lower(i.riot_tag) = lower(v_tag);

  delete from public.riot_identities where user_id = any (v_users);
  update public.profiles
  set riot_id = null, onboarded = false, looking_for_team = false, rank = null
  where id = any (v_users);
  update public.lfg_posts set status = 'closed'
  where author_id = any (v_users) and status in ('open', 'full');

  raise notice 'Cuentas afectadas: %', cardinality(v_users);
end $$;
```

### 3. Comprobar

Repetir la consulta del paso 1: no tiene que salir ninguna fila.

### 4. Texto libre que puede contener el Riot ID

El Riot ID puede aparecer escrito en avisos (`notifications.message`) y en la copia del contenido de las denuncias (`reports.snapshot`). Buscarlo:

```sql
select id, created_at from public.notifications where message ilike '%Nombre%';
select id, created_at from public.reports where snapshot::text ilike '%Nombre%';
```

- Los avisos caducan solos (30 días; los de moderación, 7 meses). Si hay alguno, borrarlo.
- Las denuncias se conservan 12 meses para atender reclamaciones (política de privacidad). Si una contiene el Riot ID, se mantiene hasta su plazo salvo que el jugador o Riot pidan expresamente su supresión y no haya una reclamación abierta. Anota la decisión.

### 5. Avisar al usuario

Si había una cuenta afectada, escribe al email de esa cuenta (Authentication → Users en Supabase). Plantilla:

> Hola. Riot Games nos ha trasladado una solicitud de supresión de los datos de tu cuenta de Riot. Hemos borrado tu Riot ID y tu rango de PremadeGG. Tu cuenta de PremadeGG sigue activa; si quieres borrarla también, puedes hacerlo desde Ajustes de cuenta. Si no pediste esto, responde a este correo.

### 6. Registro

Anota cada solicitud (fecha de llegada, fecha de borrado, cuántos identificadores, si había cuenta afectada y el paso 4) **fuera del repositorio**, que es público: por ejemplo, en una hoja privada o respondiendo al propio email de Riot. No apuntes el Riot ID en claro en ese registro: basta con la fecha y el número de identificadores.

### 7. Copias de seguridad

Comprobado el 2026-11-13: la organización de Supabase está en el plan **Free**, y según la documentación de Supabase (Database Backups) solo los planes Pro, Team y Enterprise tienen copias diarias automáticas (7, 14 y 30 días). Hoy no hay copias de la base de datos que restaurar, así que lo borrado en el paso 2 no sobrevive en ninguna copia. Las imágenes de Storage tampoco entran en las copias de Supabase en ningún plan.

- **No guardar volcados propios** (`supabase db dump`, `pg_dump`) de producción. Si se hace uno para una migración, borrarlo al terminar y no subirlo al repositorio.
- **Si se pasa a un plan de pago:** las copias diarias se guardan 7 días (Pro). Antes del cambio hay que actualizar la política de privacidad (apartado 7) y este paso. Con copias, lo borrado desaparece de ellas en ese plazo; si alguna vez se restaura una, repetir este procedimiento con las solicitudes atendidas desde la fecha de la copia.

## Si se pierde el acceso a la API de Riot

No hay nada que borrar: desde la migración `20261226000001_riot_id_declarado.sql` no se guardan datos obtenidos de la API de Riot ni de HenrikDev, y las Edge Functions que las llamaban ya no existen.
