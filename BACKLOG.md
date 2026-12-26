---
tags: [premadegg, backlog]
actualizado: 2026-12-26
---

# Backlog de PremadeGG

Lista de mejoras acordada con la usuaria el 2026-10-25. El orden de los pendientes es el acordado; antes de publicar cada punto hay que confirmarlo con ella. Historial detallado en [[CAMBIOS]]. Vuelta al [[INDICE]].

## Hechas y publicadas

- [x] 1 · Rango con emblema del juego (solo icono, junto al karma en el perfil).
- [x] 2 · Disponibilidad por franjas en vez de horas.
- [x] 3/4 · Agentes desde valorant-api para avatares y favoritos, con filtros.
- [x] 10 · Editar, cerrar y eliminar grupos LFG (incluido cambiar Dúo/Trío/5-Stack).
- [x] 11 · Varios roles por jugador.
- [x] Perfil sin nivel de cuenta.
- [x] Emblema de rango más grande (32px en tarjetas, 52px en perfil).
- [x] 5 · "Agregar en el juego": botón **Copiar Riot ID** en perfil, tarjeta de jugador y miembros del detalle LFG. Publicado el 2026-11-05.
- [x] 12 · Palabras malsonantes: censura con asteriscos en general; en biografía y comentarios de valoraciones se bloquea el guardado. Migración `20261103000001_profanity_filter.sql`. Publicado el 2026-11-05.
- [x] 6 · Ajustes de cuenta: cambiar email y contraseña, borrar cuenta (`/settings/account`). Publicado el 2026-11-05.
- [x] Verificación provisional del Riot ID con la tarjeta de jugador (paso 5 del orden de trabajo de [[AUDITORIA-2026-11-05]], mientras no haya RSO). Publicado el 2026-11-09. Migraciones `20261109000001_verificacion_tipos.sql`, `20261109000002_verificacion_riot_id.sql` y `20261109000003_terminos_version.sql`, Edge Function `riot-verify`, sección "Riot ID" en ajustes y "Recupera tu Riot ID" en el onboarding. Detalle en [[CAMBIOS]].
- [x] Borrado de cuenta como vía de evasión del karma (P0 punto 4 de [[AUDITORIA-2026-11-05]]): al borrar una cuenta con valoraciones o suspensión se guardan 90 días un hash del PUUID con el karma y la suspensión, y se heredan al volver a vincular el mismo Riot ID. Publicado el 2026-11-09. Migración `20261109000002_verificacion_riot_id.sql`.
- [x] PUUID privado (tabla `riot_identities`) y desvincular el Riot ID sin borrar la cuenta (P1 16 y P0 3c de [[AUDITORIA-2026-11-05]]). Migración `20261109000004_riot_identities.sql`. Publicado el 2026-11-09.

## Hechas en local, sin publicar

- [ ] Registro sin Riot ni HenrikDev (2026-12-26): Riot ID y rango declarados, tag visible solo para compañeros. Migración `20261226000001_riot_id_declarado.sql`. **Al publicar se borran en producción** 3 PUUID, 2 tarjetas y 2 niveles, y hay que quitar las Edge Functions `riot-link`, `riot-validate`, `riot-refresh` y `riot-verify`, y los secretos `RIOT_API_KEY`, `HENRIK_API_KEY` y `RATE_LIMIT_SECRET`. Detalle en [[CAMBIOS]].

## Pendientes (en orden)

- [ ] Avisar a Riot en el portal de que PremadeGG ya no usa HenrikDev ni la clave de desarrollo: la solicitud enviada el 2026-11-19 describe lo contrario ([[RIOT-REGISTRO]]).
- [ ] Demo en inglés (`/demo`) para la revisión de Riot.
- [ ] Moderación: poder quitar un nombre de juego ofensivo o suplantado (hoy se retira la biografía y la foto, no el nombre).

- [ ] 13 · Moderación de imágenes con un servicio externo (Sightengine o Google Vision). Necesita una cuenta de la usuaria.
- [ ] 7 · Búsqueda de equipo más automática. Falta definir qué es "automático".
- [ ] 8 · Modo claro / oscuro.
- [ ] 9 · Idiomas inglés / español.
- [ ] RSO (login con Riot): necesita clave de producción aprobada por Riot (en diciembre de 2026 Riot habla de esperas de más de 12 meses). Hasta entonces el Riot ID y el rango son declarados.

## Pendientes de la verificación del Riot ID (retirada el 2026-12-26)

Los puntos tachados ya no aplican: la verificación con la tarjeta se quitó junto con HenrikDev.

Estos puntos salen de la entrada de [[CAMBIOS]] del 2026-11-09. Antes de publicar hay que confirmarlo con la usuaria.

- [x] Versión nueva de los términos `2026-11-09` sin los 15 días de aviso (decisión del titular: los usuarios son amigos). Todas las cuentas vuelven a aceptar.
- [ ] ~~Probar con una cuenta real de Valorant cuánto tarda HenrikDev en mostrar una partida, si `started_at` es el inicio real y si incluye todos los modos (combate a muerte).~~
- [ ] Ponderación del interés legítimo por escrito (documento interno; borrador en el informe de `auditor-legal`).
- [ ] ~~Revisar si la respuesta de `start` debe decir si el jugador lleva la tarjeta por defecto. Es un dato menor sobre terceros, necesario para dar las instrucciones.~~
- [ ] ~~Riot ID verificado con un nombre antiguo: hoy hay que resolverlo a mano (`riot_id_stale`).~~
- [x] `riot-link` no era una sola transacción. Resuelto con la RPC `link_riot_account` (migración `20261109000004_riot_identities.sql`, publicada el 2026-11-09).
- [ ] ~~Preguntar a Riot por HenrikDev como datos de la verificación (paso 5 del orden de [[AUDITORIA-2026-11-05]], todavía sin hacer).~~
- [x] Publicar (2026-11-09): migraciones, `riot-verify` y las funciones que usan `_shared`, y push.

## Otros pendientes técnicos

- [ ] "Subir imagen" en editar perfil no se puede usar con el teclado (`profile-edit.component.html`, el `input` está con `hidden`). Previo al 2026-12-26.
- [ ] Contraste por debajo de 4,5:1 en el detalle de equipo: "Roles buscados" (4,19) y la etiqueta de rol (4,45). `team-detail.component.scss`.
- [ ] Exigir el perfil completo para crear equipos, entrar en ellos y usar los chats (hoy solo se exige en la web, no en las RPC).
- [ ] OAuth de Google y Discord en Supabase cloud. Mientras no esté, los botones están ocultos (`oauthEnabled: false` en `client/src/environments/`); al activarlo, poner `true` y actualizar antes la política de privacidad.
- [ ] Anular `HENRIK_API_KEY` en HenrikDev: ya no se usa.
- [ ] ~~Pedir una Personal API key de Riot~~: ya no aplica. La página de VALORANT del Developer Portal dice que no admite solicitudes de clave personal; hay que pedir directamente la clave de producción registrando el producto (texto en [[RIOT-REGISTRO]]). Mientras tanto, la clave de desarrollo caduca cada 24 h.
- [ ] Registrar el producto en el Riot Developer Portal y pedir la clave de producción con el texto de [[RIOT-REGISTRO]] (lo envía la titular).
- [x] Traducir los errores de base de datos al editar el perfil (`client/src/app/services/db-errors.ts`). Publicado el 2026-11-05 con el punto 12.
- [ ] Capturas del README: rehechas en producción el 2026-11-13 las de inicio, grupos LFG, jugadores y perfil público. Faltan mensajes, notificaciones, editar perfil y equipos (necesitan sesión).
- [ ] Apagar Render y MongoDB Atlas.

## Legal y Riot

- [x] Documentos internos del RGPD: [[REGISTRO-ACTIVIDADES]] (art. 30) y [[PROCEDIMIENTO-BRECHAS]] (arts. 33 y 34), 2026-11-13. Quedan sus `[PENDIENTE]` (DPA aceptados, SMTP, verificación en dos pasos, plazos de los registros técnicos). El buzón y el login con Google y Discord ya están en la política (2026-11-13).
- [ ] Revisión de los textos legales sin abogado: clínica jurídica de una universidad, guías de la AEPD o primera consulta en el colegio de abogados; antes, pasar `auditor-legal`.
- [ ] Anuncios, cuando Riot apruebe el producto (decisión de la titular, 2026-11-13). Antes de activarlos: leer la política vigente de Riot y pedir su aprobación, pasar Vercel al plan Pro (el gratuito, Hobby, es solo para uso no comercial y no tiene DPA), banner de cookies con CMP certificada, NIF y domicilio en el aviso legal (LSSI), privacidad y términos nuevos con aviso previo, anuncios no personalizados (menores, DSA) y consultar en Hacienda o una gestoría cómo declarar los ingresos. [[RIOT-REGISTRO]] ya dice que puede haber anuncios.

## Flujo de publicación

1. Commit solo con los archivos de la tarea (ver [[CLAUDE]]).
2. Si hay migración: `npx supabase db push --linked --yes` antes del push.
3. Push a `migrate-supabase` y `migrate-supabase:main` (Vercel despliega `main`). Detalles en [[DEPLOY]].
