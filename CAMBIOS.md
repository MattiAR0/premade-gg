# Registro de cambios

Cambios del proyecto, del más reciente al más antiguo. Las normas para mantener este archivo están en [`CLAUDE.md`](CLAUDE.md). Los registros anteriores están en `REDISENO-VALORANT.md` y `MIGRACION-SUPABASE.md`.

---

## 2026-12-27 · Claves de Riot y HenrikDev fuera de Supabase

**Commit:** este commit

**Qué y por qué:** ninguna función usa ya esas claves desde que el registro no depende de Riot ni de HenrikDev. Guardarlas solo añadía riesgo.

**Cambios:**
- Supabase cloud: borrados los secretos `RIOT_API_KEY` y `HENRIK_API_KEY`.
- `BACKLOG.md`: punto cerrado.

**Verificación:** antes de borrarlas, ninguna función del repositorio las leía y en la nube solo quedaba `delete-account`. Después, la lista de secretos solo tiene los propios de Supabase y `delete-account` sigue respondiendo (401 sin sesión).

**Pendiente:** anular la clave en HenrikDev y quitar las dos del `.env` local, que no está en git.

---

## 2026-12-26 · Mensaje para Riot con el cambio del registro

**Commit:** este commit

**Qué y por qué:** la solicitud enviada a Riot el 2026-11-19 describe HenrikDev, la clave de desarrollo y la verificación con la tarjeta, que ya no existen. Riot pide que los cambios del producto se revisen a través de su ficha en el portal.

**Cambios:**
- `RIOT-REGISTRO.md`: sección nueva "Mensaje de actualización", en inglés, para la pestaña MESSAGES. Dice qué cambió, los límites conocidos y tres preguntas. El "Mensaje complementario" queda marcado como sustituido.
- `BACKLOG.md`: el aviso a Riot, escrito y pendiente de enviar.

**Verificación:** `redactor-riot` contrastó el texto con el código y con las políticas general y de VALORANT vigentes. Se corrigieron la retirada de nombres suplantados, la huella de 90 días, el rango de las 3 cuentas anteriores y la petición de revisar el cambio.

**Pendiente:** que la persona titular lo envíe y anote la fecha. El mensaje ofrece cerrar el registro si Riot no acepta los datos declarados.

---

## 2026-12-26 · Publicado el registro sin Riot ni HenrikDev

**Commit:** `7f59242` (el cambio, descrito en la entrada siguiente); esta entrada va en un commit de documentación aparte

**Qué y por qué:** publicar en producción el registro con Riot ID y rango declarados. La persona titular decidió no esperar los 15 días de aviso.

**Cambios:**
- Migración `20261226000001_riot_id_declarado.sql` aplicada en Supabase cloud. Se borraron los PUUID, las tarjetas y los niveles de las 3 cuentas.
- Edge Function `delete-account` publicada de nuevo. Borradas `riot-link`, `riot-validate`, `riot-refresh` y `riot-verify`, después de comprobar que lo desplegado era igual a lo guardado en git (`4106868`).
- Web publicada en Vercel desde `main`. En el mismo push subieron `edc69ac` y `3f9f3cd`, que estaban sin subir.
- `BACKLOG.md`, `INDICE.md` y `RIOT-REGISTRO.md`: marcado como publicado.

**Verificación:**
- Base de datos de producción: 3 perfiles, ninguno con el tag en el nombre público, 3 tags guardados y 2 valoraciones intactas. Sin sesión no se puede llamar a `get_riot_ids`.
- Las cuatro funciones de Riot responden 404. `delete-account` responde 401 sin sesión.
- Navegador, en producción y sin sesión: el registro pide tag y rango; la lista de jugadores y un perfil no muestran ningún tag, el perfil dice "sin verificar", no hay llamadas a Riot y la consola está limpia. La política lleva la fecha del 26 de diciembre.

**Pendiente:**
- Hacer un registro real en producción, con el email de confirmación. No se creó ninguna cuenta de prueba allí.
- Quitar de Supabase cloud los secretos `RIOT_API_KEY` y `HENRIK_API_KEY`. `RATE_LIMIT_SECRET` no estaba puesto.
- Contar a Riot el cambio con un mensaje en el portal.

---

## 2026-12-26 · Registro sin Riot ni HenrikDev: Riot ID y rango declarados

**Commit:** sin commitear

**Qué y por qué:** Riot no ha respondido a la solicitud del 2026-11-19 y habla de esperas de más de 12 meses. En producción nadie puede registrarse: `riot-validate` responde 502, casi seguro porque la clave de desarrollo caduca cada 24 h. Además, esa clave no se puede usar en un producto público y HenrikDev no es oficial. Mientras no haya clave de producción ni RSO, cada jugador escribe su Riot ID y su rango, y PremadeGG no pide nada a esas API.

**Cambios:**
- Migración `20261226000001_riot_id_declarado.sql`:
  - `profiles.riot_id` guarda solo el nombre (público) y `riot_identities.riot_tag` el tag (privado). Se quita el tag de los avisos ya enviados.
  - `declare_riot_account` sustituye a `riot-link`. Valida el formato, rechaza nombres con caracteres invisibles y aplica el filtro de palabras. Un Riot ID repetido no se rechaza: nadie comprueba de quién es.
  - `get_riot_ids` da el Riot ID entero solo a uno mismo, a los aceptados en el mismo grupo y a los jugadores del mismo equipo, sin bloqueo y habiendo dado el propio. El coach y el staff no cuentan, porque se asignan sin que acepten.
  - Se borran PUUID, nivel, tarjeta, fecha del rango y verificación, con sus tablas, funciones y tareas programadas.
  - El historial de karma y suspensión de 90 días se reconoce por el email confirmado y se recupera al confirmarlo, no por el PUUID.
  - `update_my_profile` acepta el rango. `search_users` ignora el tag.
  - Quien quita su Riot ID aparece como "Sin nombre". Antes, su nombre nulo impedía abrir la página de su equipo.
  - Una cuenta suspendida puede completar el alta y quitar su Riot ID, para poder llegar a Ajustes y recurrir.
  - Versión `2026-12-26` de los términos y la privacidad.
- Edge Functions: borradas `riot-link`, `riot-refresh`, `riot-validate`, `riot-verify`, `_shared/riot.ts` y `_shared/legal.ts`. Queda `delete-account`.
- Web:
  - registro y onboarding con rango; el formato del Riot ID se comprueba antes de crear la cuenta (`shared/riot-id.ts`) y los errores se ponen a la vista;
  - campos del registro a todo el ancho en móvil;
  - perfil con "Rango indicado por el jugador, sin verificar" y botón de copiar solo entre compañeros; Riot ID entero en los miembros del grupo y del equipo;
  - editar perfil con rango y "Quitar foto"; ajustes con "Quitar Riot ID" en vez de "Desvincular";
  - fuera el sello de verificado, el nivel y la tarjeta.
- Textos legales y aviso de la portada actualizados. La cláusula de los 15 días de aviso admite cambios por seguridad o para corregir un fallo que impida usar el servicio (solo para cambios futuros).
- Documentación: `README.md`, `DEPLOY.md`, `INDICE.md`, `BACKLOG.md`, `REGISTRO-ACTIVIDADES.md`, `PROCEDIMIENTO-BORRADO-RIOT.md`, `PROCEDIMIENTO-BRECHAS.md`, `RIOT-REGISTRO.md`, `client/README.md`. `scripts/migrate-mongo-to-supabase.mjs`, marcado como obsoleto.
- Tests: `riot_declared.test.sql` (58) sustituye a `riot_verification.test.sql`; adaptados `security`, `terms` y el seed.

**Verificación:**
- `supabase test db`: 161 tests correctos (147 antes del cambio). `supabase db diff --local` sin diferencias: la migración también se aplica desde cero.
- `ng build` sin errores. Sigue el aviso de presupuesto del bundle inicial (584,87 kB de 500 kB).
- Navegador, en local: registro, tag erróneo, onboarding, grupo y equipo con compañero, perfil de un desconocido sin tag, cambio de rango, quitar y volver a escribir el Riot ID, borrar la cuenta y volver con el mismo email (recupera el karma 1,5 y avisa). Escritorio y 375 px.
- Revisado con `revisor-supabase`, `auditor-seguridad`, `auditor-legal` y `verificador-ui`. Corregidos los hallazgos del cambio; lo previo, en BACKLOG.
- Producción (solo lectura): 3 cuentas con el email confirmado; ningún nombre choca con las validaciones nuevas; ningún aviso contiene un tag; el historial de cuentas borradas está vacío.

**Pendiente:**
- Publicar, con el visto bueno de la titular y en este orden: migración, `delete-account`, web, borrar las cuatro funciones `riot-*` de la nube y quitar los secretos `RIOT_API_KEY`, `HENRIK_API_KEY` y `RATE_LIMIT_SECRET`. En producción se borran sin vuelta atrás 3 PUUID, 2 tarjetas y 2 niveles.
- Los términos vigentes prometen 15 días de aviso. Pedir antes la aceptación expresa a las otras 2 personas, o esperar.
- Los textos legales dan por hecho que se publica el 2026-12-26. Si es otro día, cambiar la fecha en la política, `legal-info.ts`, la migración y los tests.
- Contar a Riot el cambio con un mensaje en el portal.
- Límites conocidos: nadie comprueba el rango ni de quién es el Riot ID, y con otro email se evita el historial de karma.

---

## 2026-11-19 · Skill security-audit de Cloudflare

**Commit:** este commit

**Qué y por qué:** la titular pidió instalar la skill de auditoría de seguridad de Cloudflare para buscar fallos en PremadeGG.

**Cambios:**
- `.claude/skills/security-audit/` (nueva): copia sin cambios de `skills/security-audit` de [cloudflare/security-audit-skill](https://github.com/cloudflare/security-audit-skill), commit `c1c8a8c`, licencia MIT (`LICENSE.txt`). Son 20 archivos (unos 315 KB): guías en Markdown, `report-schema.json` y cuatro scripts de Node para validar hallazgos.
- `.claude/skills/README.md`: sección 7 con el origen, la revisión y cómo actualizarla.

**Verificación:**
- Descargada con `git clone --depth 1` en una carpeta aparte, no con `npx skills add`.
- `diff -rq` contra la descarga: idéntica, salvo el `LICENSE.txt` añadido.
- Los validadores solo leen archivos; `child_process` solo está en los tests.
- Sin secretos. Frontmatter con `name: security-audit`.
- Claude Code la cargó en la misma sesión: aparece como skill disponible.

**Pendiente:** pasarla sobre el proyecto.

---

## 2026-11-19 · Producto verificado en Riot y mensaje complementario

**Commit:** este commit

**Qué y por qué:** Riot aceptó la verificación con `riot.txt` y la solicitud está pendiente de revisión. En la ficha del producto solo aparece la descripción detallada, así que se prepara un mensaje con lo demás. Así la clave de desarrollo en un producto público, HenrikDev, el plan de RSO, la seguridad y los datos no quedan sin decir.

**Cambios:**
- `RIOT-REGISTRO.md`:
  - estado de la solicitud: App ID 910019, Pending Review, verificación aceptada y propietario en el portal Matt1AR#004;
  - sección nueva "Mensaje complementario": unos 3.500 caracteres en inglés y texto plano, para pegarlo en la pestaña MESSAGES. Resume las secciones ya revisadas e incluye las preguntas sobre HenrikDev y el identificador de borrado.

**Verificación:**
- Captura del portal enviada por la titular: "Verification code found and validated!" y estado Pending Review.
- `riot.txt` en producción: 200, `text/plain` y solo el código. También con la doble barra que muestra el portal (308 hacia `/riot.txt`).
- La obligación de escribir un motivo de moderación está en `20261107000002`: al menos 10 caracteres.

**Pendiente:** que la titular mande el mensaje, si el formulario no tenía sitio para el resto, y esperar la respuesta de Riot.

---

## 2026-11-19 · Solicitud enviada a Riot y verificación con riot.txt

**Commit:** este commit

**Qué y por qué:** la titular envió la solicitud de clave de producción en el Riot Developer Portal. Para revisarla, Riot pide verificar el producto con un archivo `riot.txt` que contenga solo el código que da el portal, accesible en https://premade-gg.vercel.app/riot.txt.

**Cambios:**
- `client/public/riot.txt` (nuevo): solo el código de verificación, sin salto de línea. El código no es secreto: Riot lo lee de la web pública. `vercel.json` no reescribe los `.txt` a `index.html`, igual que `robots.txt`.

**Verificación:** `npm --prefix client run build -- --configuration=production` sin errores y `dist/premadegg/browser/riot.txt` con el código exacto (comprobado con `od -c`).

**Pendiente:**
- Comprobar el archivo en producción después del despliegue.
- Que la titular pulse "Verify URL" en el portal.
- Esperar la revisión de Riot, que responde por mensajes del portal.
- No borrar `riot.txt` mientras dure la revisión, y probablemente tampoco después.

---

## 2026-11-19 · Repaso final del registro en Riot antes de enviarlo

**Commit:** este commit

**Qué y por qué:** repasar `RIOT-REGISTRO.md` antes de que la titular envíe la solicitud de clave de producción, con datos comprobados hoy y una revisión de `redactor-riot`.

**Cambios en `RIOT-REGISTRO.md`:**
- Notas internas: lo que ya está hecho; cómo es hoy el registro según el portal (Register Product, formulario, verificar el producto y revisión por mensajes); y la regla "You may not maintain a public product with a development API key", que PremadeGG incumple hoy.
- Texto en inglés:
  - "Current status" reconoce que el registro está abierto con una clave de desarrollo y ofrece cerrarlo hasta la aprobación;
  - "consent" en vez de "opt-in", y se dice que hoy se puede vincular un Riot ID ajeno y que la verificación es opcional;
  - HenrikDev cita la política de Riot sobre servicios de datos y pregunta si se acepta mientras tanto;
  - karma ajustado con la fórmula y números reales (una valoración de 1 deja una cuenta nueva en 2,88, por debajo de 3) en vez de "a single rating cannot make or break a player", que era falso;
  - valorar: 15 minutos en el mismo grupo o equipo, sin comprobar partidas;
  - 10 valoraciones por usuario y día;
  - moderación hecha por una persona (hoy, la titular);
  - excepción del hash del PUUID en los datos de Riot, y el borrado total la incluye;
  - monetización solo en "Current status" y con estado Approved o Acknowledged;
  - traducción al inglés del aviso del onboarding;
  - nota de que las capturas 5 a 9 son de una versión local con cuentas de prueba;
  - "Data protection" sin las copias de seguridad, el art. 30 ni las brechas, y sin repetir el refresco de 1 hora.
- "Sin verificar": quedan resueltos el límite de valoraciones, el motivo de trampas, el aviso a quien denuncia, el pie en producción y los textos de Ajustes de cuenta.

**Verificación:**
- Producción: 3 cuentas vinculadas (MattZ#Hana, Valar Morghulis#NyX y OTP Trebor#EUW) y 1 moderadora; `/`, `/privacidad`, `/terminos`, `/aviso-legal`, `/cookies`, `robots.txt` y `sitemap.xml` responden 200.
- Código: `trust_karma` en `20261025000003` (C = 3, m = 3,5); `rl_check(v_key, 'review', 10, 86400)`; aviso "Hemos revisado tu denuncia" en `20261107000002`; aviso del onboarding en `onboarding.component.html`.
- Leídas hoy https://developer.riotgames.com/docs/portal (y, por `redactor-riot`, /docs/valorant y /policies/general).

**Pendiente:**
- La titular envía la solicitud.
- Decidir si se ofrece a Riot dejar HenrikDev hasta tener la clave (sin rango, nivel ni tarjeta mientras tanto).
- Cómo es la verificación del producto: se sabrá al enviar.

---

## 2026-11-19 · Cuenta de prueba borrada y clave de Riot renovada en producción

**Commit:** este commit

**Qué y por qué:** cerrar dos pendientes del día. Borrar la cuenta creada para probar el email de confirmación, y comprobar la clave de desarrollo de Riot, que la titular cambió en el panel de Supabase (Edge Functions → Secrets → `RIOT_API_KEY`). Las claves de desarrollo caducan cada 24 horas.

**Cambios:** ninguno en el código. La titular borró la cuenta de prueba y cambió el secreto.

**Verificación:**
- Base de producción: 3 cuentas, 3 perfiles y 3 identidades de Riot, como antes de la prueba. Sin historial de karma, sin hashes de Riot ID y sin aceptaciones de términos huérfanas.
- `riot-validate` con MattZ#Hana responde 200 (`valid: true`, `taken: true`): la clave nueva funciona.

**Pendiente:** la clave de desarrollo caduca en 24 horas; hasta tener la de producción hay que renovarla para que funcione vincular Riot ID.

---

## 2026-11-19 · Se acepta por ahora el plan gratuito de Vercel sin DPA

**Commit:** este commit

**Qué y por qué:** la titular decide mantener el plan Hobby de Vercel, sin DPA, mientras el proyecto no tenga ingresos. Es de riesgo bajo: solo archivos estáticos y registros con IP.

**Cambios:**
- `REGISTRO-ACTIVIDADES.md`: el pendiente de Vercel pasa a ser una decisión escrita, que se revisará al poner anuncios.

**Verificación:** solo documentación.

**Pendiente:** pasar a Vercel Pro antes de poner anuncios (ya está en `BACKLOG.md`).

---

## 2026-11-19 · DPA de Supabase y Vercel comprobados

**Commit:** este commit

**Qué y por qué:** en `REGISTRO-ACTIVIDADES.md` quedaba pendiente comprobar el acuerdo de tratamiento de datos (DPA) de los dos proveedores principales.

**Cambios:**
- `REGISTRO-ACTIVIDADES.md`:
  - **Supabase:** su DPA forma parte de las condiciones del servicio e incluye las cláusulas contractuales tipo; aceptar las condiciones equivale a firmarlas (cláusula 12.2). No hay que firmar nada.
  - **Vercel:** su DPA dice que se aplica a los planes Pro y Enterprise. El plan gratuito (Hobby) queda sin DPA y sus condiciones lo limitan a uso personal y no comercial. Se anota como hueco conocido de riesgo bajo (solo archivos estáticos y registros con IP), con las tres salidas posibles.
- `BACKLOG.md`: antes de poner anuncios hay que pasar Vercel a Pro.

**Verificación:** leídos supabase.com/legal/dpa y vercel.com/legal/dpa el 2026-11-19. Que el plan Hobby quede fuera se deduce del alcance del DPA ("Pro and Enterprise"): Vercel no lo excluye con una frase expresa.

**Pendiente:** que la titular confirme en qué plan está Vercel y decida qué hacer con el hueco.

---

## 2026-11-19 · Publicación de la privacidad con Gmail como envío de emails

**Commit:** este commit (publica `906fac3`, `6ccaedb` y `a8485af`)

**Qué y por qué:** llevar a producción la política de privacidad que nombra a Gmail como envío de los emails de la cuenta, junto con los registros de la moderadora y de la prueba del email, con la confirmación de la titular.

**Cambios:**
- Git: push de `migrate-supabase` y avance rápido de `main` a `a8485af`; Vercel desplegó la web. Sin cambios en Supabase.

**Verificación:** en producción, con Edge sin interfaz, `/privacidad` muestra "Última actualización: 19 de noviembre de 2026" y Google LLC con el envío de los emails de la cuenta, y ya no aparece "configurado en Supabase".

---

## 2026-11-19 · Comprobado el email de confirmación en producción

**Commit:** este commit

**Qué y por qué:** quedaba pendiente confirmar que el SMTP de Gmail sigue enviando después de activar la verificación en dos pasos. Si no, nadie de fuera (tampoco Riot) podría confirmar su cuenta.

**Cambios:** ninguno en el código.

**Verificación:** la titular se registró en producción con un email distinto de `premagegg.app@gmail.com` y le llegó el correo de confirmación.

**Pendiente:** borrar esa cuenta de prueba (Ajustes de cuenta → Borrar cuenta) para que no quede una cuenta falsa en producción.

---

## 2026-11-19 · Gmail como envío de los emails de la cuenta en la privacidad

**Commit:** este commit (sin publicar)

**Qué y por qué:** la titular comprobó en el panel de Supabase (Authentication → SMTP Settings) que los emails de la cuenta salen por Gmail: SMTP propio activado, `smtp.gmail.com:587`, remitente `premagegg.app@gmail.com`. La política decía solo "el proveedor configurado en Supabase", sin nombrarlo.

**Cambios:**
- `privacy.component.html`, apartado 8: Google LLC (Gmail) figura como buzón de contacto y como envío de los emails de la cuenta. Se quita la línea genérica del proveedor de emails.
- `legal-info.ts`: `privacyUpdatedAt` pasa al 19 de noviembre. Los términos no cambian (`2026-11-09`).
- `REGISTRO-ACTIVIDADES.md`: el encargado E es Google (Gmail) como SMTP. Se anota el aviso de Supabase sobre la entrega y el límite diario de Gmail.

**Verificación:** navegador en local: `/privacidad` lista Supabase, Vercel y Google LLC con los dos usos, y ya no aparece "configurado en Supabase".

**Pendiente:**
- Publicar con la confirmación de la titular.
- Registro de prueba en producción con un email de fuera para confirmar que el correo de confirmación llega. La contraseña de aplicación de Gmail puede haber dejado de valer al activar la verificación en dos pasos.

---

## 2026-11-19 · Primera moderadora en producción

**Commit:** este commit

**Qué y por qué:** no había ningún moderador en producción, así que nadie podía revisar las denuncias. La titular pidió que su cuenta lo sea.

**Cambios:**
- Producción (MCP de Supabase, `execute_sql`): `insert into public.moderators (user_id) select id from public.profiles where riot_id = 'MattZ#Hana' on conflict do nothing;`.

**Verificación:** `public.moderators` tiene una fila y es MattZ#Hana. Antes había 0.

**Pendiente:** que la titular recargue la web y compruebe que le aparece Moderación (`/moderacion`).

---

## 2026-11-17 · Publicación del arreglo de Ajustes de cuenta y de las capturas

**Commit:** este commit (publica `0cab8c6`)

**Qué y por qué:** llevar a producción el margen corregido de los textos de ayuda en Ajustes de cuenta, con la confirmación de la titular. Las capturas van en el mismo push.

**Cambios:**
- Git: push de `migrate-supabase` y avance rápido de `main` a `0cab8c6`; Vercel desplegó la web. Sin cambios en Supabase.

**Verificación:** el chunk de Ajustes de cuenta servido en producción tiene `.c-account__hint{margin-top:.5rem}` y la regla `.c-account__form .c-account__hint{margin-top:-.5rem}`. La página necesita sesión y no se ha visto en producción; en local se comprobó con medidas del DOM.

**Pendiente:** que la titular abra Ajustes de cuenta en producción con su cuenta y confirme que la sección Riot ID ya no tiene textos montados.

---

## 2026-11-17 · Capturas con sesión para Riot y textos solapados en Ajustes de cuenta

**Commit:** este commit (sin publicar)

**Qué y por qué:** faltaban las cinco capturas con sesión de la lista de `RIOT-REGISTRO.md`. Al hacerlas apareció un fallo en Ajustes de cuenta: en la sección Riot ID, los textos de ayuda se montaban 8 px sobre el texto y el botón de encima.

**Cambios:**
- Docker Desktop no arrancaba ni después de reiniciar el PC: "remove ...\Docker\run\dockerInference: The file cannot be accessed by the system". Se renombró la carpeta `%LOCALAPPDATA%\Docker\run` a `run.roto-20261117` (Docker la vuelve a crear) y arrancó. Ya se había hecho otras veces (`run.old-*`). Es un archivo de socket roto, no un bloqueo, así que reiniciar no lo arregla.
- Capturas nuevas en `screenshots/`, en local con el seed, 1440 px y tema oscuro:
  - `2026-11-valoracion.png`: TestUser2 valora a TestUser3 con 4 y un comentario.
  - `2026-11-denuncia.png`: diálogo de denuncia del perfil de TestUser3 por spam en la biografía.
  - `2026-11-moderacion-cola.png`: TestUser1, como moderador, retira la biografía con el motivo escrito.
  - `2026-11-decision-moderacion.png`: lo que ve TestUser3, con el motivo, el contenido revisado y el formulario de recurso.
  - `2026-11-ajustes-cuenta.png`: Riot ID sin verificar, desvincular y borrar cuenta.
  - `2026-11-onboarding.png`: la cuenta Borrame desvincula su Riot ID y llega al onboarding con el aviso de datos públicos.
- Datos solo en la base local, para poder hacer las capturas: aceptación de términos, parejas de juego confirmadas (TestUser1 con TestUser2 y TestUser2 con TestUser3), TestUser1 como moderador y una biografía con spam para TestUser3. `npx supabase db reset` lo deja todo como en el seed.
- `account-settings.component.scss`: `.c-account__hint` tiene ahora `margin-top` de `$spacing-sm`. El `-0.5rem` solo se aplica dentro de `.c-account__form`, donde el aviso va pegado al campo.
- `RIOT-REGISTRO.md`: las 10 capturas con su archivo.

**Verificación:**
- Las seis capturas revisadas una a una.
- Navegador en local, con medidas del DOM a 1024 px: en la sección Riot ID cada texto empieza 8 px por debajo de lo anterior (antes, 8 px por encima). En el formulario de email, el aviso sigue a 8 px del campo.

**Pendiente:**
- Publicar el arreglo del margen (push a `migrate-supabase` y `main`) con la confirmación de la titular.
- Las capturas del README que necesitan sesión (mensajes, notificaciones, editar perfil y equipos) siguen siendo de la versión 1.0.

---

## 2026-11-13 · Publicación de la privacidad con el buzón y de los documentos del RGPD

**Commit:** este commit (publica `a627c17` y `e83884d`)

**Qué y por qué:** llevar a producción la política de privacidad corregida y los botones de Google y Discord ocultos, con la confirmación de la titular. Los documentos internos del RGPD van en el mismo push.

**Cambios:**
- Git: push de `migrate-supabase` y avance rápido de `main` a `e83884d`; Vercel desplegó la web. Sin cambios en Supabase.

**Verificación:** en producción, con Edge sin interfaz:
- `/privacidad` muestra "13 de noviembre de 2026", "Lo que nos escribes", Google LLC como proveedor y el plazo de 3 años, y no nombra a Discord;
- `/login` y `/register` tienen el formulario y ningún botón de Google ni Discord.

---

## 2026-11-13 · Privacidad: buzón de contacto y sin botones de Google y Discord

**Commit:** este commit (sin publicar)

**Qué y por qué:** la revisión del registro de actividades encontró dos fallos en la política de privacidad publicada. No decía nada del buzón de contacto (Gmail), que recibe datos personales. Y describía el inicio de sesión con Google y Discord: la web mostraba esos botones, pero producción solo tiene activo el email (comprobado en `/auth/v1/settings`), así que fallaban al pulsarlos.

**Cambios:**
- `privacy.component.html`:
  - apartado 2: "Lo que nos escribes" al email de contacto; la cuenta se crea solo con email;
  - apartado 3: fila nueva para responder al email de contacto (obligación legal al ejercer derechos, interés legítimo para el resto);
  - apartado 7: los emails se guardan hasta resolver la petición y, como máximo, 3 años después;
  - apartado 8: Google LLC (Gmail) como proveedor; fuera "Google o Discord, si eliges entrar con ellos".
- `environment.ts` y `environment.prod.ts`: `oauthEnabled: false`.
- `oauth-buttons.component`: no se muestra mientras `oauthEnabled` sea `false` (login y registro quedan solo con email).
- `REGISTRO-ACTIVIDADES.md` y `BACKLOG.md`: quitados los pendientes resueltos; plazo del buzón.

No cambia la versión de los términos (`2026-11-09`): la política explica tratamientos que ya existían y quita uno que no funcionaba. La fecha de la privacidad sigue en el 13 de noviembre.

**Verificación:**
- `npm --prefix client run build` sin errores (sigue el aviso del presupuesto de tamaño, que ya existía).
- Navegador en local:
  - `/login` y `/register` sin botones de Google ni Discord y sin huecos;
  - `/privacidad` muestra el buzón en los apartados 2, 3, 7 y 8 y no nombra a Discord;
  - los errores de consola son de Supabase local apagado (Docker no arranca).

**Pendiente:** publicar (push a `migrate-supabase` y `main`) con la confirmación de la titular.

---

## 2026-11-13 · Registro de actividades (art. 30) y procedimiento de brechas

**Commit:** este commit

**Qué y por qué:** el RGPD pide un registro de actividades de tratamiento (art. 30) y documentar las brechas (arts. 33 y 34). Faltaban (P2 de `AUDITORIA-2026-11-05.md`) y Riot puede preguntar por la protección de datos.

**Cambios:**
- `REGISTRO-ACTIVIDADES.md` (nuevo):
  - responsable, sin delegado de protección de datos;
  - destinatarios y transferencias por proveedor, con país y garantía (Supabase, Vercel, email de Auth, Gmail, Riot, HenrikDev, valorant-api.com y el público);
  - ocho actividades: cuentas, Riot ID, karma, grupos y mensajes, moderación, seguridad, aceptación de los términos y contacto. Cada una con finalidad, base legal, interesados, datos, destinatarios, plazo y tablas;
  - medidas de seguridad.
- `PROCEDIMIENTO-BRECHAS.md` (nuevo):
  - qué es una brecha en PremadeGG y los plazos (72 h a la AEPD, aviso a los afectados si el riesgo es alto);
  - pasos: contener (rotar cada secreto, cuentas de administración, sesiones, clave del HMAC), guardar pruebas, evaluar, notificar por la sede de la AEPD, avisar con plantilla, avisar a Riot y a proveedores, y registro privado;
  - el incidente ya conocido del PUUID legible hasta el 9 de noviembre, con una evaluación propuesta;
  - prevención.
- `INDICE.md`: enlaces a los dos documentos.
- `BACKLOG.md`: el punto de los documentos internos del RGPD se marca como hecho.

**Verificación:** `auditor-legal` revisó los borradores contra la política de privacidad y el código. Confirmó que los plazos coinciden con la política y los cron, que todas las tablas tienen RLS y lo de la IP, la CSP y el borrado de cuenta. Se aplicaron sus hallazgos:
- destinatarios y transferencias en todas las actividades;
- país y garantía por proveedor;
- interesados y datos que faltaban;
- `reports` sin vínculo con la cuenta al borrarla;
- HSTS, que lo pone Vercel y no `vercel.json`;
- en brechas:
  - regla de "visible en la web" en vez de "accesible por la API";
  - plantilla con consecuencias y contacto;
  - excepción del cifrado bien planteada;
  - plazo cuando la brecha es de un encargado;
  - cuenta del portal de Riot;
  - qué hacer si el comprometido es el Gmail o Supabase Auth;
  - la pérdida de datos sin copias como riesgo aceptado.

La copia aparte de los emails que propuso el auditor no se adoptó: contradice la política de privacidad.

**Pendiente:**
- Los `[PENDIENTE]` de los dos documentos:
  - DPA aceptados y certificación en el Marco de Privacidad de Supabase, Vercel, Google y Riot;
  - SMTP de Supabase Auth;
  - dónde está HenrikDev y su garantía;
  - plazos de los registros técnicos;
  - plazo del buzón;
  - verificación en dos pasos en las cuentas de administración;
  - existencia de las herramientas de la AEPD;
  - si los términos de Riot obligan a avisarles de una brecha.
- La titular tiene que anotar en su registro privado de brechas el incidente del PUUID, después de revisar la evaluación propuesta.
- Política de privacidad (cambio público, pide confirmación):
  - añadir el buzón de contacto (datos de los mensajes, base legal, plazo y Google como proveedor);
  - aclarar el inicio de sesión con Google y Discord, que la política describe y el cliente muestra aunque no está configurado en producción.

---

## 2026-11-13 · Anuncios futuros en el registro de Riot y pendientes legales en el backlog

**Commit:** este commit

**Qué y por qué:** la titular quiere poner anuncios cuando Riot apruebe el producto. La solicitud decía que no había planes, así que se cambia para que sea honesta desde el principio. También se apuntan en el backlog los pendientes legales que no estaban.

**Cambios:**
- `RIOT-REGISTRO.md`: en "Detailed description" y "Current status", hoy no hay anuncios, quizá en el futuro anuncios no personalizados, siempre con aprobación previa de Riot y sin cobrar por los datos de Riot. Nota interna con lo que hay que hacer antes de activarlos.
- `BACKLOG.md`: sección "Legal y Riot" con el registro de actividades y el procedimiento de brechas, la revisión de los textos sin abogado y los pasos previos a los anuncios.

**Verificación:** solo documentación; diff revisado.

**Pendiente:** que la aprobación previa de Riot para monetizar sigue vigente sale de la auditoría del 2026-11-05; hay que confirmarlo en la política actual.

---

## 2026-11-13 · Publicación de las copias de seguridad en la privacidad y del límite en riot-refresh

**Commit:** este commit (publica `67fd2d7`)

**Qué y por qué:** llevar a producción la política de privacidad con el plazo de las copias de seguridad, el espacio del email de contacto y el límite por usuario de `riot-refresh`, con la confirmación de la titular.

**Cambios:**
- Git: push de `migrate-supabase` y avance rápido de `main` a `67fd2d7`; Vercel desplegó la web.
- Producción: `npx supabase functions deploy riot-refresh --no-verify-jwt` (proyecto `taprgsiozhwralnzqxri`).
- `screenshots/2026-11-privacidad.png` rehecha con la fecha nueva; `RIOT-REGISTRO.md` lo anota.

**Verificación:**
- `riot-refresh` sin sesión responde 401.
- En producción, `/privacidad` muestra "Última actualización: 13 de noviembre de 2026", el punto "Copias de seguridad" y "Email de contacto: premagegg.app@gmail.com" con espacio; `/aviso-legal` sigue con el 9 de noviembre y también tiene el espacio.

**Pendiente:**
- Las capturas con sesión (5 a 9 de la lista de Riot) y las del README que necesitan sesión, como dice la entrada anterior.
- Comprobar con sesión que `riot-refresh` sigue actualizando el rango (no se pudo probar en local porque Docker no arranca).

---

## 2026-11-13 · Copias de seguridad en la privacidad, backlog, capturas para Riot y límite en riot-refresh

**Commit:** este commit (sin publicar)

**Qué y por qué:** cerrar pendientes del registro en Riot. La política de privacidad decía que las copias de seguridad se guardaban "según los plazos del proveedor" sin dar un número; el backlog tenía puntos ya hechos y uno que ya no aplica (la clave personal de Riot); faltaban capturas actuales; y `riot-refresh` era la única función de Riot sin límite por usuario.

**Cambios:**
- Git: push de `b636c46` a `migrate-supabase` y avance rápido de `main` (solo documentos).
- Copias de seguridad, comprobado con el MCP de Supabase: la organización está en el plan **Free** y, según la documentación de Supabase (Database Backups), solo Pro, Team y Enterprise tienen copias diarias (7, 14 y 30 días).
  - `privacy.component.html`, apartado 7: punto nuevo "Copias de seguridad" (el plan gratuito no tiene copias automáticas; con un plan de pago serían 7 días y se avisará antes). Los registros técnicos quedan en su propio punto.
  - `legal-info.ts`: `privacyUpdatedAt` (13 de noviembre) para la fecha de la privacidad, sin cambiar la de los términos ni la versión `2026-11-09` (no hace falta volver a aceptar).
  - `PROCEDIMIENTO-BORRADO-RIOT.md`, paso 7: el plan y los plazos, no guardar volcados propios de producción y qué hacer si se cambia de plan.
  - `RIOT-REGISTRO.md`: línea "Backups" en "Data protection".
- Privacidad y aviso legal: faltaba el espacio entre "Email de contacto:" y el enlace (Angular quita los espacios entre etiquetas); se usa `&ngsp;`.
- `BACKLOG.md`: la clave personal de Riot ya no aplica (la página de VALORANT no admite solicitudes de clave personal; se pide directamente la de producción) y se añade el registro en el portal; marcados como publicados los puntos 5, 12, 6 y los errores de perfil (2026-11-05); `riot-link` en una transacción, hecho con `link_riot_account`; estado de las capturas del README.
- Capturas en `screenshots/` (producción, 1440 px, tema oscuro, con Edge sin interfaz por el protocolo de depuración): `2026-11-inicio.png`, `2026-11-inicio-pie.png` (pie con los dos avisos de Riot), `2026-11-tablon-lfg.png`, `2026-11-jugadores.png`, `2026-11-perfil-publico.png` y `2026-11-privacidad.png`. `RIOT-REGISTRO.md` dice qué archivo va con cada punto de la lista. El `README.md` usa las cuatro nuevas y avisa de que las demás son de la versión 1.0. Las capturas antiguas se conservan.
- `riot-refresh`: `rateLimit(user.id, 'riot_refresh', 6, 3600)` justo antes de llamar a HenrikDev. Las llamadas que corta la espera de 1 h no cuentan. Sin el límite, un perfil sin tarjeta o sin nivel se salta la espera y cada carga de página volvía a llamar a HenrikDev. `RIOT-REGISTRO.md` lo recoge.

**Verificación:**
- `npm --prefix client run build` sin errores.
- Navegador en local (`localhost:4200`): `/privacidad` muestra "Última actualización: 13 de noviembre de 2026", el punto de copias de seguridad y "Email de contacto: premagegg.app@gmail.com" con espacio; `/aviso-legal` sigue con el 9 de noviembre y también tiene el espacio. Sin errores de consola.
- Capturas revisadas una a una.
- `riot-refresh`: revisado por `revisor-supabase`. No se pudo probar con `functions serve`: Docker Desktop no arranca en este equipo (error al crear el socket `dockerInference`, que está bloqueado; suele arreglarse reiniciando Windows).

**Pendiente:**
- Publicar (pide confirmación): push a `migrate-supabase` y `main` para la privacidad, y `npx supabase functions deploy riot-refresh --no-verify-jwt` para el límite. Después, rehacer `2026-11-privacidad.png`.
- Capturas con sesión para Riot (5 a 9 de la lista). Con Docker funcionando, en local con el seed (`npm run db:start`, `npm --prefix client start`, usuarios `test1@premade.gg`, `test2@…` y `test3@…`, contraseña `password123`):
  - Onboarding: registrar una cuenta nueva en `/register`; sale el aviso de que los datos serán públicos.
  - Ajustes de cuenta: con test1, `/settings/account`, sección Riot ID ("Desvincular Riot ID") y "Borrar cuenta".
  - Denuncia: con test1, abrir el perfil de otro jugador y pulsar Denunciar; captura del diálogo con los motivos.
  - Valoración: con test1, perfil de un jugador con el que haya coincidido; captura del formulario con comentario.
  - Decisión de moderación: hacer moderadora a test1 en la base local (`insert into public.moderators (user_id) select id from auth.users where email = 'test1@premade.gg';`), denunciar con test2 el perfil de test3, decidir con test1 en `/moderacion` y abrir con test3 el aviso, que lleva a `/moderacion/decision/:id` con el botón de recurso.
  - También en producción con su cuenta, salvo la decisión de moderación, que necesita a otra persona.
- Capturas del README que necesitan sesión: mensajes, notificaciones, editar perfil y equipos.
- Que la titular confirme que no guarda volcados de la base de producción fuera de Supabase; la política ahora dice que no hay copias.

---

## 2026-11-09 · Procedimiento para las solicitudes de borrado de Riot

**Commit:** este commit

**Qué y por qué:** faltaba en el registro del producto: qué hacer cuando Riot reenvía una solicitud de supresión de un jugador o si se pierde el acceso a la API. Los términos de la API de Riot dicen que Riot pasa listas de identificadores (ejemplo: `accountId`) y que al terminar el acceso hay que borrar toda la información del juego; no fijan plazo, así que se usa el del RGPD (un mes).

**Cambios:**
- `PROCEDIMIENTO-BORRADO-RIOT.md` (nuevo): responsable, buzones y plazo; qué identificador llega; qué se borra (PUUID, Riot ID, rango, nivel, tarjeta, retos y hash contra la evasión) y qué no (la cuenta de PremadeGG); SQL para buscar, borrar en una transacción y comprobar; texto libre con el Riot ID (avisos y denuncias); email al usuario; registro fuera del repositorio; copias de seguridad; y borrado total si se pierde el acceso a la API.
- `RIOT-REGISTRO.md`: la sección "Data protection" describe el procedimiento y pregunta a Riot qué identificador mandan.
- `INDICE.md`: enlace al procedimiento.

**Verificación:** los bloques SQL se ejecutaron en la base local con TestUser1: el borrado deja a 0 identidades, retos, hashes e historial, y la cuenta queda sin Riot ID y sin onboarding. El bloque de pérdida de acceso también se ejecutó (por error, sin transacción externa) y borró los datos de Riot de la base local; se restauró con `db reset`. Producción no se tocó.

**Pendiente:**
- Confirmar con Riot qué identificador mandan para VALORANT (no guardamos `accountId`).
- Comprobar cuántos días guarda Supabase las copias de seguridad y ponerlo en la política de privacidad.

---

## 2026-11-09 · Borrador del registro en el Riot Developer Portal

**Commit:** este commit

**Qué y por qué:** preparar el texto en inglés para registrar el producto y pedir la clave de producción, con notas internas en español.

**Cambios:**
- `RIOT-REGISTRO.md` (nuevo): notas internas, texto campo a campo y lista de lo que no se pudo verificar.
- `INDICE.md`: enlace `[[RIOT-REGISTRO]]`.

**Verificación:** afirmaciones contrastadas con las Edge Functions `riot-*`, las migraciones de moderación y karma, `app.routes.ts` y las páginas de Riot (docs de Valorant y políticas generales), leídas el 2026-11-09. Revisado después contra el código y corregido: el login con Google y Discord no está en producción (quitado del texto), el orden y los requisitos usan el karma ajustado, el bloqueo cubre mensajes, chats, grupos, equipos, valoraciones y notificaciones, el borrado de cuenta guarda el historial de 90 días, y HenrikDev figura como origen de datos, no como encargado. El titular decidió mantener el orden de `/players` por karma; el texto lo justifica como orden por reputación. Comprobados en el SQL: caducidad de 24 h de los grupos, un recurso por decisión en 6 meses y valorar solo con pareja de los últimos 30 días.

**Pendiente:** capturas, procedimiento de borrado pedido por Riot, comprobar que el buzón de contacto existe y las comprobaciones de la sección "Sin verificar". No se ha enviado nada a Riot.

---

## 2026-11-09 · Publicación del PUUID privado y el desvincular

**Commit:** este commit (publica `d20a7e2`)

**Qué y por qué:** llevar a producción el PUUID privado, el vínculo en una sola transacción y el botón para desvincular el Riot ID.

**Cambios:**
- Producción: `supabase db push --linked` de `20261109000004_riot_identities.sql`. Justo después, `functions deploy --no-verify-jwt` de `riot-link`, `riot-verify`, `riot-validate`, `riot-refresh` y `delete-account`.
- Git: push de `migrate-supabase` y avance rápido de `main` a `d20a7e2`; Vercel desplegó la web.

**Verificación:**
- `db push --dry-run` antes: solo la migración nueva.
- Base de producción: 3 cuentas vinculadas y 3 PUUID copiados a `riot_identities`, ninguna sin PUUID; los crons de limpieza existen.
- Con la clave publicable:
  - `profiles?select=puuid` responde 42703 (la columna ya no existe);
  - `riot_identities` y `riot_identity_hashes`, 401;
  - `unlink_my_riot_account` y `link_riot_account` sin sesión, "permission denied";
  - `get_users`, 200;
  - `riot-link` sin sesión, 401.
- Navegador en producción: `/privacidad` con los textos nuevos y `/players` con 3 jugadores, sin errores de consola.

**Pendiente:**
- Probar con sesión en producción: desvincular y volver a vincular un Riot ID real.

---

## 2026-11-09 · PUUID privado, vincular en una transacción y desvincular el Riot ID sin borrar la cuenta

**Commit:** este commit

**Qué y por qué:** dos pendientes de `AUDITORIA-2026-11-05.md` antes de presentar el producto a Riot. El PUUID se podía leer con un `select` directo a `profiles` (P1 16) y la política de privacidad prometía restringirlo. Además, solo se podía desvincular la cuenta de Riot borrando la cuenta entera (P0 3c), y Riot espera que el jugador pueda desvincularse y que se borren sus datos de Riot.

**Cambios:**
- `20261109000004_riot_identities.sql` (nueva):
  - Tabla privada `riot_identities` (`user_id`, `puuid` único; RLS sin políticas y `revoke all`). Se copian los PUUID y se borra `profiles.puuid`. Revocar solo la columna no servía: las RPC de lectura usan la fila entera de `profiles`.
  - Tabla privada `riot_identity_hashes`: HMAC de los PUUID que la cuenta tuvo vinculados en los últimos 90 días, al desvincular o al cambiar de Riot ID. Al borrar la cuenta, el historial de karma se guarda con el PUUID actual y con todos esos hashes, así que cambiar de Riot ID o desvincular antes de borrar no limpia el karma del anterior.
  - `link_riot_account` (solo `service_role`): todo el vínculo en una transacción. Vuelve a comprobar los dueños del Riot ID y del PUUID (errores con `hint` `riot_id_claimable`, `riot_id_verified` o `riot_id_stale`), quita el Riot ID a las cuentas sin verificar si hay reto superado, guarda la aceptación de los términos, guarda el PUUID, actualiza el perfil, borra el reto y recupera el historial. Antes eran varias llamadas desde `riot-link` y un fallo a mitad podía dejar a alguien sin Riot ID o un PUUID sin perfil.
  - `unlink_my_riot_account` (con sesión):
    - borra el Riot ID, el PUUID, el rango, el nivel, la tarjeta y la verificación;
    - cierra sus grupos LFG abiertos y su reto de verificación;
    - guarda el hash del PUUID 90 días;
    - la cuenta vuelve al onboarding y conserva perfil, karma, valoraciones y mensajes;
    - funciona también con un perfil antiguo que tenga Riot ID sin PUUID guardado.
  - `remember_deleted_riot_account` y `release_unverified_riot_id` leen `riot_identities`.
  - Cron `premadegg-riot-identities-cleanup`: borra los hashes de más de 90 días.
- Edge Functions:
  - `getPuuid` y `getPuuidOwner` en `_shared/supabase.ts`.
  - `riot-link` hace una comprobación previa (para no gastar llamadas a HenrikDev) y después llama a `link_riot_account`.
  - `riot-verify` lee el PUUID de `riot_identities`.
- `seed.sql`, `security.test.sql` y `riot_verification.test.sql` usan `riot_identities`. Tests nuevos:
  - el PUUID y los hashes no se leen desde la API, y `profiles` ya no tiene la columna;
  - desvincular borra los datos de Riot y conserva el karma, y no se puede desvincular dos veces;
  - desvincular, vincular otro Riot ID y borrar la cuenta guarda el historial con los dos;
  - sin reto superado `link_riot_account` no quita el Riot ID a otra cuenta ni toca nada; con el reto, sí, y el Riot ID anterior queda como hash.
- Cliente:
  - Ajustes de cuenta: botón "Desvincular Riot ID" con un diálogo que explica qué se borra; después lleva al onboarding.
  - `auth.service.unlinkRiotAccount`.
- Textos:
  - La privacidad dice que el PUUID no es público desde el 9 de noviembre (antes sí se podía leer), y añade el plazo de los datos de la cuenta de Riot, el desvincular y el hash (seudonimizado) del Riot ID anterior.
  - Los términos mencionan el desvincular en "Baja y cambios".

**Verificación:**
- `npx supabase db reset` y `npm run db:test`: 147 de 147.
- Prueba de punta a punta con el servidor falso de Riot y HenrikDev: 19 de 19.
- Navegador en local con TestUser3:
  - desvincula desde Ajustes de cuenta (el foco va a Cancelar) y acaba en el onboarding;
  - en la base: sin Riot ID ni rango, karma intacto, PUUID borrado con su hash y grupos LFG cerrados;
  - vuelve a vincular desde el onboarding y queda con el PUUID nuevo y el hash del anterior.
- `npm --prefix client run build` sin errores.
- `revisor-supabase` y `auditor-seguridad` revisaron la primera versión. Se aplicaron:
  - los hashes de todos los Riot ID anteriores: con un solo hash, vincular otro lo borraba;
  - `link_riot_account` en una transacción, con el mismo orden de bloqueos que desvincular;
  - desvincular sin fila de PUUID;
  - el aviso de que el PUUID fue legible hasta hoy.

**Pendiente:**
- Publicar: aplicar la migración y desplegar enseguida `riot-link` y `riot-verify` (y las demás funciones que usan `_shared`). Las versiones publicadas leen `profiles.puuid` y fallan entre los dos pasos.
- Quien tenga dos cuentas de Riot puede borrar la cuenta y volver con la otra: es lo mismo que crear una cuenta de Riot nueva y no se cubre. Desvincular y esperar 90 días antes de borrar tampoco deja historial.
- Ya existía y no cambia: el aviso de aceptar los términos solo bloquea las escrituras de las cuentas con onboarding; una cuenta desvinculada puede seguir mandando mensajes sin aceptar la versión nueva.
- `scripts/migrate-mongo-to-supabase.mjs` sigue escribiendo `profiles.puuid`. Es el script de la migración de octubre y ya no se usa.

---

## 2026-11-09 · Publicación de la verificación del Riot ID

**Commit:** este commit (publica `42f4015`)

**Qué y por qué:** llevar a producción la verificación del Riot ID, el karma que se conserva al borrar la cuenta y la versión `2026-11-09` de los términos.

**Cambios:**
- Producción: `supabase db push --linked` de `20261109000001_verificacion_tipos.sql`, `20261109000002_verificacion_riot_id.sql` y `20261109000003_terminos_version.sql`.
- `supabase functions deploy --no-verify-jwt` de `riot-verify` (nueva), `riot-link`, `riot-validate`, `riot-refresh` y `delete-account` (todas usan `_shared`, que cambió).
- Git: push de `migrate-supabase` y avance rápido de `main` a `42f4015`; Vercel desplegó la web.

**Verificación:**
- `db push --dry-run` antes: solo las tres migraciones nuevas.
- Con la clave publicable de producción: `riot_challenges`, `riot_account_history` y `app_secrets` responden 401; `restore_riot_account`, `release_unverified_riot_id` y `puuid_hash`, "permission denied"; `riot-verify` sin sesión, 401; `profiles.riot_verified_at` existe.
- `supabase secrets list`: no hay `RIOT_BASE_URL` ni `HENRIK_BASE_URL` en producción.
- Navegador en producción: `/privacidad` muestra la fecha del 9 de noviembre y los textos nuevos, sin errores de consola.

**Pendiente:**
- Todas las cuentas, también la del titular, tienen que aceptar los términos nuevos desde el aviso de arriba.
- Probar el reto con una cuenta real de Valorant (lo demás sigue en la entrada anterior).

---

## 2026-11-09 · Verificación del Riot ID con la tarjeta de jugador y karma que no se limpia al borrar la cuenta

**Commit:** este commit

**Qué y por qué:** dos bloqueantes de `AUDITORIA-2026-11-05.md`: el Riot ID no se verificaba (cualquiera podía vincular el de otro) y borrar la cuenta limpiaba el karma y las suspensiones. Decisiones del titular: verificar con la tarjeta de jugador mientras no haya RSO y guardar 90 días un hash del PUUID con el karma y la suspensión.

**Cambios:**
- `20261109000001_verificacion_tipos.sql` (nueva): notificaciones `riot_id_claimed` y `riot_history_restored`.
- `20261109000002_verificacion_riot_id.sql` (nueva):
  - `profiles.riot_verified_at` y `riotVerified` en `user_json`.
  - `riot_challenges` (privada): reto de verificación por usuario, con la tarjeta de la última partida (`baseline_card`), el primer paso cumplido y la caducidad (24 h).
  - `riot_account_history` (privada): al borrar un perfil con valoraciones o suspensión vigente (trigger `remember_deleted_riot_account`) se guardan 90 días la suma y el número de valoraciones y el fin de la suspensión, con un HMAC del PUUID. La clave está en `app_secrets` (privada), se genera en cada base de datos y no está en el repositorio.
  - `restore_riot_account`: al vincular se hereda siempre la suspensión y el karma por debajo del neutro (3,5); el karma alto solo si quien vincula verifica. Si no, el historial se guarda para el dueño. Avisa con una notificación.
  - `profiles.karma_carry_sum` y `karma_carry_count`, y `refresh_karma`. `recalculate_karma` cuenta lo heredado, así que `trust_karma` también.
  - `suspensions.carried_until` y nueva `resolve_appeal`: revocar un recurso ya no borra la suspensión heredada.
  - `release_unverified_riot_id`: quita el Riot ID a una cuenta sin verificar. La cuenta vuelve al onboarding sin los datos de esa cuenta de Riot, se cierran sus grupos LFG y recibe un aviso. Es idempotente y no toca cuentas verificadas.
  - Cron `premadegg-riot-verification-cleanup`.
- Edge Function `riot-verify` (nueva), con las acciones `status`, `start` y `check`. El reto pide dos partidas empezadas después de crearlo: una con otra tarjeta (la de por defecto o, si ya la llevabas, cualquier otra) y otra posterior con la de siempre. Usa las partidas v4 de HenrikDev por PUUID. Límites por usuario y por IP.
- `riot-link`:
  - Si el Riot ID lo tiene una cuenta sin verificar, responde `409 riot_id_claimable`; con el reto superado se lo quita a esa cuenta y vincula verificado.
  - Primero pide los datos a HenrikDev y después libera, para que un fallo no deje a nadie sin Riot ID.
  - Un verificado con otro PUUID (nombre antiguo) da `riot_id_stale`.
  - Llama a `restore_riot_account` y borra el reto.
- `_shared/http.ts`: los errores pueden llevar `code`. `_shared/riot.ts`: `getRecentMatchCards` y `DEFAULT_CARD`. `RIOT_BASE_URL` y `HENRIK_BASE_URL` solo se aceptan si apuntan a una dirección local (pruebas con un servidor falso).
- Cliente:
  - Componente `app-riot-verify`: pasos del reto, progreso y retomar el reto después de jugar.
  - Ajustes de cuenta: sección "Riot ID".
  - Onboarding: "Recupera tu Riot ID" cuando el Riot ID está ocupado sin verificar, y al superarlo vincula solo.
  - El registro ya no bloquea un Riot ID ocupado.
  - Sello "Riot ID verificado" en el perfil (`c-badge--riot-verified`) e icono en la tarjeta de jugador.
  - Notificaciones nuevas en la campana.
- Textos: privacidad (finalidades y bases, decisiones automáticas, conservación con la huella seudonimizada, supresión con excepciones, HenrikDev), términos (verificación, pérdida del Riot ID con revisión humana, reputación tras borrar), Ajustes de cuenta, modal de borrado y onboarding.
- `config.toml` y `DEPLOY.md`: `riot-verify`.
- Versión nueva de los términos y la privacidad, `2026-11-09`: `20261109000003_terminos_version.sql` (`current_terms_version()`), `legal-info.ts` (también la fecha mostrada), `_shared/legal.ts` y `terms.test.sql`. Todas las cuentas tienen que volver a aceptar. Sin los 15 días de aviso que prometen los términos, por decisión del titular: los únicos usuarios son amigos suyos y el producto aún no está lanzado.
- El aviso de aceptar los términos (`app.html`) dice "Hemos actualizado…" y resume los cambios a quien ya había aceptado una versión anterior.
- Arreglo de un fallo anterior: `riot-refresh` (cada hora) y editar el perfil sustituían el usuario entero en el cliente y se perdían `termsVersion`, `isModerator` y `suspendedUntil`, que solo da `get_me`. Volvía a salir el aviso de los términos a quien ya los había aceptado y desaparecía el enlace de moderación. Ahora se fusionan (`auth.service.ts`).

**Verificación:**
- `npx supabase db reset` y `npm run db:test`: 132 de 132. `riot_verification.test.sql` (nuevo, 31 tests):
  - liberar el Riot ID, que repetirlo no avisa dos veces y que un verificado no se libera;
  - el historial al borrar y que el hash lleva clave;
  - restaurar con y sin verificar, y el karma heredado con valoraciones nuevas y borradas;
  - revocar un recurso con suspensión heredada;
  - el karma alto que no hereda un suplantador;
  - el historial caducado y los permisos desde la API.
- Prueba de punta a punta con un servidor falso de Riot y HenrikDev (`supabase functions serve` con las URL locales): 19 de 19 (verificar el propio Riot ID en dos pasos, recuperar un Riot ID ocupado, que el reto a medias no basta, y Riot ID verificado bloqueado).
- Navegador en local:
  - Ajustes de cuenta: reto, paso 1 "Hecho" y verificado.
  - Onboarding: Riot ID ocupado → reto → vinculado y verificado; la cuenta anterior queda sin Riot ID y con aviso.
  - El sello en el perfil (#ece8e1 sobre #16232f) y en la lista de jugadores. Sin scroll horizontal a 375 px.
  - Una cuenta que había aceptado `2026-11-07` ve "Hemos actualizado…"; al aceptar desaparece y no vuelve tras recargar, aunque `riot-refresh` actualice el perfil.
- `npm --prefix client run build` sin errores.
- `revisor-supabase`, `auditor-seguridad` y `auditor-legal` revisaron la primera versión. Se aplicaron:
  - el reto en dos partidas: con una bastaba con que el dueño ya hubiera cambiado de tarjeta;
  - restaurar también a quien verifica, porque si no verificarse limpiaba el historial;
  - que el karma alto ajeno no lo herede un suplantador;
  - la suspensión heredada frente a `resolve_appeal`;
  - el HMAC con clave secreta;
  - la liberación idempotente y después de pedir los datos;
  - la caducidad del reto superado;
  - el override de URL solo local;
  - el límite por IP;
  - el reto de un PUUID distinto al vinculado;
  - los nombres antiguos;
  - las notificaciones y los textos legales.

**Pendiente:**
- Probar con una cuenta real de Valorant cuánto tarda HenrikDev en mostrar una partida, si `started_at` es el inicio real y si incluye todos los modos (combate a muerte).
- Ponderación del interés legítimo por escrito (documento interno; borrador en el informe de `auditor-legal`).
- La respuesta de `start` dice si el jugador lleva la tarjeta por defecto: un dato menor sobre terceros, necesario para dar las instrucciones.
- Riot ID verificado con un nombre antiguo: hoy hay que resolverlo a mano (`riot_id_stale`).
- `riot-link` no es una sola transacción: si falla la actualización del perfil después de liberar, quien reclama tiene que reintentarlo.

---

## 2026-11-07 · Publicación de los textos legales

**Commit:** este commit (publica `da3c702`)

**Qué y por qué:** llevar a producción los textos legales y la aceptación obligatoria de los términos.

**Cambios:**
- Producción: `supabase db push --linked` de `20261107000003_aceptacion_terminos.sql` y `supabase functions deploy riot-link --no-verify-jwt`.
- Git: push de `migrate-supabase` y avance rápido de `main` a `da3c702`; Vercel desplegó la web.
- Antes de subir se rehízo el commit de los textos (`9181ff7` → `da3c702`) para que el NIF y el domicilio no llegaran al repositorio, que es público.

**Verificación:**
- `supabase migration list --linked`: la migración consta en remoto. `consents` responde 401 sin sesión y `riot-link` sin sesión, 401.
- Navegador en producción: `/aviso-legal` muestra titular y email, sin NIF ni domicilio (tampoco en el `main-*.js`); el pie enlaza a términos, privacidad, cookies, aviso legal y contacto; `/privacidad`, `/terminos` y `/cookies` se sirven.

**Pendiente:**
- Todas las cuentas de producción, también la del titular, tienen que aceptar los términos desde el aviso de arriba para volver a escribir.
- Lo demás sigue en la entrada de los textos legales (revisión por un abogado, buzón de contacto, proveedor de email, DPA y documentos internos).

---

## 2026-11-07 · Textos legales y aceptación de los términos

**Commit:** `da3c702`

**Qué y por qué:** el bloqueante "no hay ningún texto legal" de `AUDITORIA-2026-11-05.md`, también exigido para el registro del producto en Riot. Son borradores pendientes de revisión por un abogado.

**Cambios:**
- `client/src/app/legal/legal-info.ts` (nuevo): titular (nombre) y email de contacto, edad mínima (16), versión de los términos (`2026-11-07`) y fecha. Es el único sitio donde se cambian. Por decisión del titular no se publican NIF ni domicilio (sin actividad económica no los exige la LSSI) y no están en el código, porque el repositorio es público.
- `pages/legal/` (nuevo): `/privacidad`, `/terminos`, `/aviso-legal` y `/cookies`, con índice y estilos comunes (`legal.scss`).
  - Privacidad (RGPD 13 y 14): responsable, datos y su origen, qué datos son obligatorios, bases legales, qué es público (incluido el PUUID, que hoy sigue legible), karma y decisiones automáticas con revisión humana, denuncias y bloqueos, plazos reales de conservación, encargados (Supabase en París, Vercel, proveedor de email) y comunicaciones (Riot, HenrikDev, Google/Discord, imágenes externas), transferencias, derechos, AEPD, edad mínima y cambios con 15 días de aviso.
  - Términos: punto de contacto, requisitos, normas de la comunidad, valoraciones y karma, denuncias, medidas (retirar y suspender de 1 a 365 días), decisión motivada, recurso en 6 meses, denuncias abusivas, bloqueos, licencia sobre el contenido, Riot, responsabilidad, baja, cambios y ley aplicable.
  - Aviso legal (LSSI art. 10 y DSA arts. 11 y 12) y cookies (solo almacenamiento técnico, sin banner; si se añaden analítica o anuncios, banner con consentimiento previo).
- Pie: enlaces a términos, privacidad, cookies, aviso legal y contacto. `sitemap.xml` con las cuatro páginas. `app.config.ts`: `withInMemoryScrolling` para que el índice lleve a cada apartado.
- Registro y onboarding: casilla obligatoria "Acepto los términos de uso, he leído la política de privacidad y tengo 16 años o más". El onboarding avisa de que el Riot ID, el rango, el nivel, la tarjeta y el karma serán públicos. El formulario de valoración avisa de que se publica con tu Riot ID.
- `20261107000003_aceptacion_terminos.sql` (nueva):
  - tabla privada `consents` (usuario, versión, fecha), `current_terms_version()`, `accept_terms` (solo la versión vigente) y `termsVersion` en `get_me`;
  - `assert_not_suspended` ahora también exige haber aceptado la versión vigente, así que sin aceptar no se puede publicar, escribir ni valorar.
- `riot-link`: exige `acceptTerms` y guarda la aceptación antes de activar la cuenta. `_shared/legal.ts` con la versión.
- Aviso para las cuentas que ya existían: "Acepto y tengo 16 años o más" (`app.html`, `auth.service.acceptTerms`).
- `seed.sql` y los tests: los usuarios de prueba han aceptado la versión vigente. `terms.test.sql` (nuevo, 7 tests).

**Verificación:**
- `npx supabase db reset` y `npm run db:test`: 101 de 101.
- Navegador en local:
  - las cuatro páginas se ven, el índice lleva a cada apartado y el pie enlaza a todas y al email;
  - el registro no deja seguir sin la casilla y lo explica;
  - Player1 (cuenta anterior) ve el aviso, acepta y la aceptación queda guardada con versión y fecha;
  - sin scroll horizontal.
- `npm --prefix client run build` sin errores.
- `auditor-legal` revisó los textos frente al código. Se corrigieron:
  - la obligatoriedad del aviso;
  - los plazos de notificaciones y denuncias abiertas;
  - los chats directos que se borran;
  - el PUUID público;
  - el "cierre de cuenta" que no existía;
  - el preaviso de cambios;
  - la información del art. 13;
  - la licencia sobre el contenido;
  - la vía para quien vea su Riot ID usado por otro;
  - la redacción de la casilla.

**Pendiente:**
- Revisión por un abogado.
- Comprobar que el buzón `premagegg.app@gmail.com` existe y se revisa (el titular confirmó que la dirección es así).
- Si llegan anuncios o ingresos: añadir NIF y domicilio al aviso legal y quitar "sin ánimo de lucro".
- Nombrar el proveedor de email en la privacidad cuando se confirme cuál es (¿Brevo?).
- Aceptar los DPA de Supabase, Vercel y el proveedor de email.
- Documentos internos: registro de actividades (art. 30), procedimiento de brechas (72 h) y procedimiento para las solicitudes de borrado que reenvíe Riot.
- No implementado:
  - mover el PUUID a una tabla privada;
  - borrar cuentas sin onboarding o inactivas;
  - caducidad de las denuncias abiertas;
  - informar al denunciante de la vía de revisión dentro de la propia notificación.
- Antes de activar anuncios o Google Analytics: banner de cookies con Aceptar y Rechazar del mismo peso y actualizar privacidad y cookies.
- Riot: RSO y verificar la propiedad del Riot ID; preguntar por HenrikDev.

---

## 2026-11-07 · Publicación de denuncias y moderación

**Commit:** `3eb171b` (publica `b0a1955`)

**Qué y por qué:** llevar a producción las denuncias, la moderación, los bloqueos y las suspensiones.

**Cambios:**
- Producción: `supabase db push --linked` de `20261107000001_moderacion_tipos.sql` y `20261107000002_denuncias_moderacion.sql`.
- Git: push de `migrate-supabase` y avance rápido de `main` a `b0a1955`; Vercel desplegó la web.

**Verificación:**
- `supabase migration list --linked`: las dos migraciones constan en remoto.
- Con la clave publicable de producción: `reports`, `blocks`, `moderators` y `suspensions` responden 401; `rpc/get_reports` 401; `is_blocked_between`, `report_json` y `create_report` sin sesión no son invocables; `profiles.suspended_until` ya no existe; `get_lfg_posts` 200.
- Navegador en producción: el `main-*.js` servido incluye `/moderacion` y la recarga de chunks; `/moderacion` sin sesión lleva al login; `/players` sin errores de consola.

**Pendiente:**
- Dar de alta al titular como moderador en el editor SQL de Supabase: `insert into public.moderators (user_id) select id from auth.users where email = '<email del titular>';`
- Probar en producción con sesión: denunciar, resolver y recurrir.
- Durante la comprobación, Vercel empezó a responder 403 con su "Security Checkpoint" a todas las peticiones de `curl` desde este equipo, también con el user agent de Googlebot, Discord o WhatsApp (en el navegador el reto se pasa solo). Lo más probable es una mitigación temporal por IP tras cientos de peticiones automáticas, pero hay que revisar en Vercel (Firewall: Attack Challenge Mode y Bot Protection) que no esté activa para todo el tráfico: bloquearía a Google y las vistas previas de enlaces.

---

## 2026-11-07 · Denuncias, moderación, bloqueos y suspensiones

**Commit:** `b0a1955`

**Qué y por qué:** el bloqueante "no hay denuncias ni moderación" de `AUDITORIA-2026-11-05.md`. Pensado para la DSA: cualquiera puede denunciar con un motivo, la persona afectada recibe la decisión motivada y puede recurrirla, y el denunciante recibe el resultado. Modera el titular (tabla `moderators`, se añaden a mano).

**Cambios:**
- `20261107000001_moderacion_tipos.sql` (nueva): enums `report_target`, `report_reason`, `report_status` y `appeal_status`, y los tipos de notificación `report_update`, `moderation_notice` y `appeal_update`.
- `20261107000002_denuncias_moderacion.sql` (nueva):
  - Tablas privadas (RLS sin políticas y `revoke all`): `moderators`, `reports` (con copia del contenido al denunciarlo), `blocks` y `suspensions`. `notifications.report_id`, y `sender_id` admite null para no identificar al moderador.
  - Denunciar (`create_report`): perfil, valoración, mensaje (solo de un chat en el que estás), equipo o grupo LFG, con motivo de una lista y detalles. Exige perfil completo, una denuncia abierta por persona y contenido, y 10 al día. Avisa a los moderadores salvo al denunciado.
  - Moderar (`get_reports`, `resolve_report`): desestimar, retirar el contenido y/o suspender de 1 a 365 días, con un motivo obligatorio que reciben el denunciante y el afectado. Un moderador no ve ni resuelve denuncias sobre él ni las que ha puesto él. Retirar un mensaje también limpia la vista previa del chat.
  - Decisión y recurso (`get_moderation_decision`, `get_my_moderation_decisions`, `appeal_report`, `resolve_appeal`): el afectado ve qué se hizo, por qué y sobre qué contenido, y puede recurrir una vez en 6 meses. Al revocar se recalcula la suspensión con las demás decisiones que siguen en pie.
  - Suspensión: una cuenta suspendida no puede crear, editar, unirse, aceptar, escribir ni valorar (`enforce_rate_limits` y el trigger nuevo `enforce_not_suspended`); sí denunciar y recurrir. `get_me` devuelve `isModerator` y `suspendedUntil`.
  - Bloqueos (`set_block`, `get_block_status`, `get_my_blocks`): sin chats directos, invitaciones, solicitudes ni notificaciones entre los dos. Bloquear cancela las invitaciones y solicitudes pendientes. Los errores son genéricos para no delatar el bloqueo, no afectan a las valoraciones (si no, bloquear serviría para que no te valoren) ni a los chats de equipo. 30 bloqueos al día. Nadie puede saber quién le ha bloqueado.
  - Limpieza diaria: denuncias resueltas hace más de 12 meses y suspensiones cumplidas. Los avisos de decisión duran 7 meses (más que el plazo de recurso).
- `supabase/tests/database/moderation.test.sql` (nuevo, 25 tests).
- Cliente:
  - `shared/report-button` (nuevo): botón "Denunciar" con diálogo accesible, en perfiles, valoraciones, mensajes de otros, equipos y grupos LFG.
  - Perfil: "Bloquear" / "Desbloquear".
  - `pages/moderation` (nueva, `/moderacion`, solo moderadores con `moderatorGuard`): denuncias abiertas, recursos y resueltas, con la copia del contenido y el formulario de decisión.
  - `pages/moderation-decision` (nueva, `/moderacion/decision/:id`): decisión motivada y recurso.
  - Ajustes de cuenta: lista de decisiones de moderación sobre la cuenta, para no depender de la notificación.
  - Campana: enlaces "Ver la decisión y recurrir" y "Abrir moderación". Menú: "Moderación" para moderadores. Aviso fijo cuando la cuenta está suspendida.
  - `team-detail`: "Eliminar equipo", "Solicitud pendiente" y "Solicitar unirse" con mayúscula solo al inicio.
  - `/moderacion` con `noindex` en `vercel.json` y `Disallow` en `robots.txt`.

**Verificación:**
- `npx supabase db reset` y `npm run db:test`: 94 de 94 (25 nuevos).
- Navegador en local:
  - test2 denuncia a Player1 desde su perfil: el diálogo avisa si falta el motivo y confirma el envío. "Bloquear" y "Desbloquear" funcionan.
  - test1 (moderador) ve la denuncia en `/moderacion` con la copia del perfil y la suspende 1 día.
  - Player1 ve el aviso de suspensión, la notificación con "Ver la decisión y recurrir", la decisión completa y la lista en Ajustes de cuenta, y envía un recurso. Por la API, editar su perfil devuelve 403 con el mensaje de suspensión.
  - `profiles?select=suspended_until` ya no existe para nadie.
- `npm --prefix client run build` sin errores.
- `revisor-supabase`, `auditor-seguridad` y `auditor-legal` revisaron el diff. Se aplicó:
  - suspensión en tabla privada y aplicada también a ediciones y aceptaciones;
  - errores de bloqueo genéricos y fuera de las valoraciones;
  - avisos sin el nombre del moderador;
  - el moderador no resuelve lo que ha denunciado él;
  - acceso a la decisión durante todo el plazo de recurso;
  - textos sin promesas de "equipo" ni de anonimato garantizado.

**Pendiente:**
- Publicar (`db push`, push a `migrate-supabase` y `main`) y añadir al titular como moderador en producción.
- Lo legal, según `auditor-legal`, va con los textos legales:
  - punto de contacto (DSA 11 y 12);
  - términos con las normas, las medidas, su duración, el recurso y las denuncias abusivas (DSA 14);
  - política de privacidad con denuncias, bloqueos, copia del contenido y retención (RGPD 13 y 14);
  - protocolo de delitos graves (DSA 18);
  - registro de actividades.
- No hecho:
  - el denunciante no puede reclamar una desestimación (DSA 20 no aplica a microempresas, pero sería buena práctica);
  - el motivo en la notificación al denunciante se corta a 300 caracteres;
  - sin plazo de respuesta comprometido;
  - con un solo moderador, el recurso lo revisa la misma persona que decidió;
  - borrar la cuenta evita una suspensión;
  - un tercero puede juntar a dos bloqueados en un chat de grupo;
  - en chats de grupo y equipo los bloqueos no impiden ver mensajes;
  - `get_reports` no pagina.

---

## 2026-11-05 · Prueba descartada: quitar el preset angular de Vercel

**Commit:** `89e15a9` (la prueba está en `d80664a`, solo en la rama `prueba/vercel-sin-preset`)

**Qué y por qué:** comprobar si con `"framework": null` en `client/vercel.json` un chunk que no existe pasaba a dar 404 en lugar de `index.html`.

**Cambios:**
- Ninguno en `migrate-supabase` ni en producción: `client/vercel.json` sigue con `"framework": "angular"`.
- Rama `prueba/vercel-sin-preset` subida a GitHub; Vercel creó su preview y la compiló bien.

**Verificación:** en el preview (con la sesión de Vercel del titular, porque los previews están protegidos), las rutas de la app, `robots.txt`, `sitemap.xml`, la imagen OG, la CSP y `X-Robots-Tag` funcionan igual que en producción. Pero `/chunk-NOEXISTE123.js` y `/styles-NOEXISTE.css` siguen respondiendo 200 con `index.html`. El preset no era la causa, o no la única: Vercel aplica alguna regla de respaldo más que no se ve desde el repositorio.

**Pendiente:** nada urgente. Para el usuario el problema ya lo resuelve la recarga del router (`stale-chunk-reload.ts`). Si se quiere el 404, mirar en el panel de Vercel la configuración del proyecto (Framework Preset y Root Directory) o la salida de la build. Se puede borrar la rama `prueba/vercel-sin-preset`.

---

## 2026-11-05 · Publicación del arreglo de chunks: la regla de vercel.json no tiene efecto

**Commit:** `79d4316` (publica `944373b`)

**Qué y por qué:** al publicar el arreglo de las pestañas abiertas durante un despliegue se vio que la mitad de `vercel.json` no funciona en Vercel.

**Cambios:**
- Git: push de `migrate-supabase` y avance rápido de `main` a `944373b`; Vercel desplegó la web.
- Nada más. Este registro corrige lo que decía la entrada anterior sobre `vercel.json`.

**Verificación:**
- Vercel sirve el mismo `main-*.js` que la build local, así que la recarga del router (`stale-chunk-reload.ts`) está en producción.
- `curl` a producción: las rutas de la app responden 200 con HTML, y `robots.txt`, `sitemap.xml`, la imagen OG y `main-*.js` con su tipo. Pero `/chunk-NOEXISTE123.js` y `/styles-NOEXISTE.css` siguen respondiendo 200 con `index.html`, no 404.
- Causa: el preset `angular` de Vercel (`"framework": "angular"` en `vercel.json`) añade sus propias rutas por defecto (`handle: filesystem` y después `/(.*)` → `/index.html`) detrás de las reescrituras del proyecto. Comprobado en `packages/frameworks/src/frameworks.ts` del repositorio de Vercel. La exclusión de extensiones es correcta (probada con `path-to-regexp` 6, el que usa Vercel), pero esa ruta por defecto la recoge igualmente.
- No afecta al arreglo para el usuario: con HTML en lugar del chunk, el navegador da el mismo error ("Failed to fetch dynamically imported module") y el router recarga la página.

**Pendiente:** para que un chunk inexistente responda 404 de verdad haría falta quitar el preset (`"framework": null`, con `buildCommand` y `outputDirectory`, que ya están puestos) y comprobarlo en un despliegue de prueba antes de producción.

---

## 2026-11-05 · Pestañas abiertas durante un despliegue

**Commit:** `944373b`

**Qué y por qué:** tras cada despliegue, una pestaña que ya estaba abierta seguía con el JavaScript anterior y, al navegar a una ruta con carga diferida, pedía un chunk que ya no existía. La reescritura de `vercel.json` devolvía `index.html` en su lugar y la navegación fallaba ("Failed to fetch dynamically imported module"). Se vio al comprobar la publicación de la fase 2.

**Cambios:**
- `client/vercel.json`: la reescritura a `index.html` deja fuera las rutas que acaban en una extensión de archivo (`js`, `mjs`, `css`, `map`, fuentes, imágenes, `txt`, `xml`, `json`). Un chunk que no existe responde 404 en vez de HTML.
- `services/stale-chunk-reload.ts` (nuevo) y `app.config.ts`: `withNavigationErrorHandler` recarga la página en la URL de destino cuando falla la carga de un chunk (mensajes de Chrome, Firefox y Safari). Si vuelve a fallar en menos de 10 segundos no reintenta, para no entrar en bucle.

**Verificación:**
- El patrón nuevo, probado con Node: `/`, `/lfg`, `/profile/abc`, `/settings/account` y `/lfg/a.b` van a `index.html`; `/chunk-*.js`, `/styles-*.css`, `/media/*.woff2`, `/robots.txt` y `/assets/*` no.
- Build de producción servida en local con las reglas de Vercel (archivo, reescritura o 404): con la web abierta se quitó el chunk de `/players`. Al pulsar el enlace, el chunk respondió 404 y la página se recargó una sola vez en `/players`. Al restaurar el chunk, la recarga cargó "Jugadores · PremadeGG".
- `npm --prefix client run build` sin errores.

**Pendiente:** publicar (push a `migrate-supabase` y `main`) y comprobar con `curl` en producción que un chunk inexistente responde 404.

---

## 2026-11-05 · Publicación de la fase 2

**Commit:** `c3fd59b` (publica `3c34593`)

**Qué y por qué:** llevar a producción la fase 2 (karma no manipulable).

**Cambios:**
- Producción: `supabase db push --linked` de `20261105000002_invitaciones_tipos.sql` y `20261105000003_anti_abuso_karma.sql`.
- Producción: `supabase functions deploy riot-validate riot-link delete-account --no-verify-jwt`.
- Git: push de `migrate-supabase` y avance rápido de `main` a `3c34593`; Vercel desplegó la web.

**Verificación:**
- `supabase migration list --linked`: las dos migraciones constan en remoto.
- Con la clave publicable de producción: `played_pairs`, `team_invites`, `rate_counters`, `rpc/rl_check` y `rpc/played_together` responden 401; `lfg_members?status=eq.invited` devuelve `[]`; `get_lfg_posts` responde 200.
- `riot-validate` con el cuerpo vacío pasa por el límite de frecuencia y devuelve el mensaje de validación; `delete-account` sin sesión, 401.
- Vercel sirve el mismo `main-*.js` que la build local. En una pestaña nueva, la home (con el texto nuevo del paso 3), `/players` y `/teams` cargan sin errores de consola.

**Pendiente:**
- `RATE_LIMIT_SECRET` no está definido: `ipKey` usa la service role key como clave del HMAC. Funciona, pero conviene un secreto propio (`supabase secrets set RATE_LIMIT_SECRET=...`).
- Probar en producción con sesión: una invitación de verdad y una valoración tras 15 minutos juntos.
- Fallo anterior a esta fase: una pestaña abierta durante un despliegue pide chunks que ya no existen; la reescritura de `vercel.json` devuelve `index.html` y la navegación falla ("Failed to fetch dynamically imported module"). Arreglo: no reescribir las rutas `*.js` y recargar la página ante ese error del router.

---

## 2026-11-05 · Fase 2: que el karma no se pueda manipular

**Commit:** `3c34593`

**Qué y por qué:** el bloqueante "karma manipulable" de `AUDITORIA-2026-11-05.md`. Decisiones del titular: solo se puede valorar a quien coincidió contigo, aceptado por los dos, y los miembros que añade el creador de un grupo o el propietario de un equipo pasan a ser invitaciones que hay que aceptar.

**Cambios:**
- `20261105000002_invitaciones_tipos.sql` (nueva): `member_status` admite `invited` y `notification_type` admite `lfg_invite` y `team_invite`. Va aparte porque un valor nuevo de un enum no se puede usar en la misma transacción.
- `20261105000003_anti_abuso_karma.sql` (nueva):
  - `recalculate_karma` bloquea la fila del perfil con `for no key update` antes de recalcular. Con dos valoraciones simultáneas al mismo jugador, la segunda no veía la primera.
  - `played_pairs`: registro persistente de quién ha coincidido con quién (los grupos LFG se borran a las 24 h y con ellos la prueba). La pareja se forma al aceptar y el cron `confirm_played_pairs` (cada 5 min) solo la confirma si siguen juntos 15 minutos después; si se forma de nuevo sin confirmar, el reloj vuelve a empezar. Se rellenó con los grupos y equipos actuales, ya confirmados.
  - `played_together`: pareja confirmada y renovada en los últimos 30 días. Es `security definer` y solo responde si quien pregunta es uno de los dos; `anon` no puede llamarla.
  - `create_review` exige `played_together` y perfil completo. `get_review_eligibility` devuelve `reason: 'not_played_together'`. Las valoraciones que ya existían se conservan.
  - Grupos LFG: `create_lfg_post` deja a los añadidos como `invited` y les manda una notificación. Nueva `respond_lfg_invite`. `join_lfg_post` acepta la invitación si ya estabas invitado. `handle_lfg_member` solo actúa sobre solicitudes `pending` (el creador no puede "aceptar" a un invitado por él). `leave_lfg_post` cancela una invitación sin aviso de expulsión. Los invitados solo los ven el creador y el invitado, también leyendo `lfg_members` directamente (política nueva).
  - Equipos: tabla `team_invites`. `create_team` y `add_team_player` invitan en lugar de añadir. Nueva `respond_team_invite`. `notifications.team_id` y `notification_json` con el equipo.
  - Límites de frecuencia: tabla `unlogged` `rate_counters`, `rl_check` (ventana fija, error `PT429` → HTTP 429, solo para `service_role`) y el trigger `enforce_rate_limits` para las peticiones con usuario: 10 valoraciones al día; 5 grupos por hora, 15 al día y máximo 3 abiertos; 20 solicitudes a grupos por hora; 30 invitaciones al día; 20 solicitudes a equipos al día; 2 equipos al día; 5 chats de grupo y 20 directos por hora; 20 mensajes por minuto y 300 por hora; 30 ediciones de perfil por hora.
  - Cron `premadegg-anti-abuse-cleanup`: contadores de más de 2 días, parejas sin coincidir en 12 meses e invitaciones a equipo de más de 30 días.
- Edge Functions: `rateLimit` e `ipKey` en `_shared/supabase.ts`. `riot-validate` 30 por hora por IP (HMAC de la IP de `cf-connecting-ip` o de la última entrada de `x-forwarded-for`, con la fecha y un secreto: `RATE_LIMIT_SECRET` o, si no existe, la service role key). `riot-link` 10 por hora y `delete-account` 5 al día por usuario. `riot-refresh` ya tenía una espera de 1 hora.
- Cliente:
  - Campana con Aceptar y Rechazar en las invitaciones, enlace "Ver equipo" e icono propio (`notification-bell`, `notification.service.ts`, `_notifications.scss`).
  - Detalle del grupo: el invitado ve "Aceptar invitación" y "Rechazar"; el creador ve "Invitaciones sin responder" y puede cancelarlas (`lfg-detail`).
  - Perfil: aviso de que solo se valora a quien estuvo contigo al menos 15 minutos, y el sello "Verificado" pasa a "Jugaron juntos".
  - Textos de "Invitar a jugadores" al crear grupos y equipos, paso 3 de la home y `README.md`.
  - Modelos: `invited`, `lfg_invite`, `team_invite`, `team` y `not_played_together`.

**Verificación:**
- `npx supabase db reset` con la cadena completa de migraciones en orden y `npm run db:test`: 69 de 69. Tests nuevos: no se valora sin haber coincidido, el invitado no cuenta hasta aceptar, el creador no acepta por el invitado, `anon` no ve invitaciones, la pareja no cuenta hasta 15 minutos juntos, invitación a equipo, `rl_check` no se puede llamar desde la API, corte con `PT429` y más de 20 mensajes por minuto cortados por el trigger.
- Carrera del karma reproducida en local: con la función antigua, dos valoraciones simultáneas dejaban `review_count` en 1 con 2 filas; con la nueva, 2 de 2 en tres pasadas y sin interbloqueos.
- PostgREST local: `rl_check` responde 204 y luego 429 con código `PT429`; con la clave publicable, 401; `played_pairs` no se puede leer.
- Navegador en local: Player1 invita a TestUser2; la campana de TestUser2 muestra la invitación con Aceptar y Rechazar; al aceptar desaparece y el grupo dice "Estás en este grupo". En el perfil de alguien con quien no ha coincidido sale el aviso y no hay botón Valorar.
- `npm --prefix client run build` sin errores.
- `revisor-supabase` y `auditor-seguridad` revisaron el diff. Se aplicaron: `for no key update` (el `for update` podía interbloquearse con el `key share` de la FK), `played_together` restringida a la pareja, política de `lfg_members`, 15 minutos de coexistencia, IP fiable con HMAC, límite a `team_join_requests` y caducidad de parejas e invitaciones.

**Pendiente:**
- Publicar: `db push --linked` de las dos migraciones, `functions deploy riot-validate riot-link delete-account --no-verify-jwt` y push. Opcional: `supabase secrets set RATE_LIMIT_SECRET=...`.
- Sigue abierto (fase 3), según `auditor-seguridad`:
  - colusión entre cuentas propias (dos cuentas que estén juntas 15 minutos pueden valorarse);
  - cuentas desechables (confirmación de email desactivada en local, falta verlo en producción);
  - Riot ID sin verificar;
  - borrar la cuenta y volver con el mismo Riot ID limpia el karma;
  - no hay bloquear ni denunciar;
  - los chats de grupo, el coach y el staff se asignan sin aceptación.

  El arreglo de fondo de "habéis jugado juntos" es comprobar partidas reales con la API de Riot cuando haya clave de producción.
- El coach y el staff de un equipo ya no forman pareja para valorar, porque se asignan sin que acepten. Antes sí contaban.
- No hay forma de que el propietario cancele una invitación a equipo, y las invitaciones a un grupo que se llena se quedan hasta que el grupo caduca.

---

## 2026-11-05 · Publicación de la fase 1

**Commit:** `8916b86` (publica `edf03ca`)

**Qué y por qué:** llevar a producción la fase 1 antes de presentar a Riot.

**Cambios:**
- Producción: `supabase db push --linked` de `20261105000001_user_json_sin_puuid.sql`.
- Producción: `supabase functions deploy riot-validate riot-link riot-refresh delete-account --no-verify-jwt`.
- Git: push de `migrate-supabase` y avance rápido de `main` a `edf03ca`; Vercel desplegó la web.

**Verificación:**
- `curl -I https://premade-gg.vercel.app/`: llegan `Content-Security-Policy`, `Referrer-Policy`, `Permissions-Policy`, `X-Frame-Options`, `X-Content-Type-Options` y HSTS. `/login` lleva `X-Robots-Tag: noindex` y `/lfg` no.
- `robots.txt` se sirve como `text/plain`, `sitemap.xml` como `application/xml` y `og-premadegg-v1.png` como `image/png`; el HTML inicial lleva `og:image` y ya no carga Google Fonts.
- CORS de `riot-validate`: el preflight desde `https://premade-gg.vercel.app` devuelve ese origen y desde un origen ajeno no devuelve ninguno. `delete-account` sin sesión da 401; `riot-validate` con el cuerpo vacío da el mensaje nuevo.
- Navegador en producción: home, `/players` y una ruta inexistente sin errores de consola; el CSS en `media=all`, 4 fuentes cargadas desde el propio dominio, las RPC de Supabase con 200 y un `fetch` a `valorant-api.com` permitido por la CSP (200).

**Pendiente:** probar en producción con sesión (chat, campana, onboarding) y la vista previa al pegar el enlace en Discord o WhatsApp.

---

## 2026-11-05 · Fase 1 antes de presentar a Riot: avisos, textos, SEO, cabeceras y accesibilidad

**Commit:** `edf03ca`

**Qué y por qué:** primera tanda del orden de trabajo de `AUDITORIA-2026-11-05.md`: lo que se podía hacer sin datos del titular ni cambios de producto. Quitar lo que hace parecer el producto oficial de Riot o un trabajo académico, enseñar algo útil al compartir el enlace, endurecer cabeceras y CORS, y arreglar los incumplimientos AA del chat.

**Cambios:**
- Avisos y textos:
  - `app.html`: fuera "Proyecto Final de Grado". El pie lleva una frase en español y los dos avisos de Riot en inglés (`lang="en"`): el de las políticas del portal y el de "Legal Jibber Jabber". El lema ya no dice "reputación real". El `<nav>` del pie tiene `aria-label`.
  - `home.component.html` y `onboarding.component.html`: fuera "los jugadores tóxicos se quedan fuera", "se sincronizan con tu cuenta real" y "así el matchmaking es real". El onboarding avisa de que el Riot ID y el rango serán visibles para los demás.
  - `README.md`: el proyecto se presenta como independiente (empezó como TFG), sin "matchmaking", y con el aviso de Riot.
  - `_shared/riot.ts`, `riot-validate` y `riot-link`: los errores ya no nombran la API key, HenrikDev, `gameName`/`tagLine` ni los códigos de región. Los fallos de la clave y el 429 de HenrikDev se registran solo en los logs.
  - Unos 25 mensajes "Error al…" o "Por favor…" de las páginas pasan a "No se pudo X. Inténtalo de nuevo." o a qué campo rellenar.
  - `db-errors.ts`: los mensajes de las RPC se ajustan al vocabulario de la UI ("post LFG" → grupo, "review" → valoración, "dueño" → propietario, "remover" → quitar, "agregar" → añadir, decimales con coma) sin redefinir las RPC.
- SEO y vista previa:
  - `index.html`: description de 150 caracteres, `theme-color`, Open Graph, Twitter Card e imagen `og-premadegg-v1.png` (1200x630, generada con Edge sin interfaz a partir de los colores y fuentes de la marca). Sin `canonical` ni `og:url` estáticos: sin SSR marcarían todas las páginas como la home.
  - `client/public/robots.txt` y `sitemap.xml` (`/`, `/lfg`, `/players`, `/teams`).
  - `pages/not-found` (nuevo): la ruta `**` muestra "Esta página no existe" con `noindex` en lugar de redirigir a la home. Vercel sigue respondiendo 200 (sin SSR no hay 404 HTTP).
- Cabeceras y Edge Functions:
  - `client/vercel.json`: `Content-Security-Policy`, `Referrer-Policy`, `Permissions-Policy` y `X-Robots-Tag: noindex` en login, registro, onboarding, contraseñas, mensajes y ajustes. La CSP permite por hash (`'unsafe-hashes'`) el `onload="this.media='all'"` que Angular pone en el CSS; `img-src` admite cualquier `https:` porque los logos y avatares pueden venir de cualquier dominio. La caché `immutable` queda solo para JS, CSS y fuentes con hash (ya no para `favicon.ico` ni la imagen OG).
  - `_shared/http.ts`: CORS con lista de orígenes (producción, localhost y el secreto opcional `ALLOWED_ORIGINS`) en lugar de `*`, con `Vary: Origin`; a un origen ajeno no se le devuelve cabecera.
  - `riot-validate` ya no devuelve el `puuid`. Sigue siendo pública porque el registro la llama antes de que haya sesión.
  - `verify_jwt` sigue en `false`, como explica `config.toml` (las funciones validan el token dentro).
- Datos:
  - `20261105000001_user_json_sin_puuid.sql` (nueva): `user_json` deja de incluir el `puuid`, así que ninguna RPC lo devuelve. Test nuevo en `security.test.sql`.
  - `user.model.ts` y `riot.model.ts`: fuera el campo `puuid`.
- Fuentes: Anton, Barlow y Barlow Condensed se sirven desde el propio dominio con `@fontsource/*` (OFL, solo el subconjunto latino, en `angular.json`). Fuera Google Fonts de `index.html`: ya no se envía la IP de los visitantes a Google.
- Accesibilidad:
  - `messages.component.html`: el botón de enviar tiene nombre; los tres campos tienen `aria-label`; la lista de mensajes es `role="log"` con `aria-live`; "escribiendo…" va en un `role="status"` que existe siempre; los resultados de búsqueda y las etiquetas de usuarios elegidos son botones (antes `li` y `span` con `click`).
  - `notification-bell` y `message-panel`: `aria-expanded`, `aria-controls`, el número sin leer en el nombre del botón, Esc cierra el panel y devuelve el foco, `type="button"` y SVG con `aria-hidden`. "Ver grupo" también marca la notificación como leída.
  - Nuevo `$color-border-input` (`#667a8c`): 3,26:1 sobre elevated, 3,59:1 sobre card y 4,21:1 sobre el fondo del campo. Lo usan el mixin `form-control` y los campos de login, registro, contraseñas, chat, perfil, edición de perfil y equipos (antes 1,2–2,0:1).
- Angular de 21.1.4 a 21.2.26 (`@angular/build` y `cli` a 21.2.29) con `ng update`.

**Verificación:**
- `npm --prefix client run build` sin errores; el aviso de presupuesto sube de 554 a 569 kB.
- `npm audit --omit=dev` en `client/`: 0 vulnerabilidades (antes 6 altas).
- `npx supabase migration up` en local y `npm run db:test`: 53 de 53.
- Build de producción servida en local con las cabeceras de `vercel.json`: sin errores de CSP en consola, el CSS pasa a `media=all`, las fuentes se cargan desde el propio dominio, `get_lfg_posts` responde 200 y una ruta inexistente muestra la página nueva con `noindex`.
- Navegador en local con `test1@premade.gg`: botones del chat y de la búsqueda con nombre y 44 px de alto, Esc cierra la campana y el foco vuelve a ella, borde de los campos `#667a8c`. A 375 px el pie no provoca scroll horizontal.
- `revisor-supabase`: sin bloqueantes. `auditor-seguridad`: detectó que la CSP bloqueaba el `fetch` de `agent-icons.service.ts` a `valorant-api.com`; se añadió a `connect-src`.

**Pendiente:**
- Publicar: `npx supabase db push --linked`, `supabase functions deploy riot-validate riot-link riot-refresh delete-account --no-verify-jwt` y push a `migrate-supabase` y `main`. Si se usa un dominio propio o las previews de Vercel, definir antes `ALLOWED_ORIGINS`.
- Comprobar en producción las cabeceras reales (`curl -I`) y la vista previa al compartir el enlace.
- `profiles.puuid` sigue siendo legible con un `select` directo a la tabla. No se puede revocar la columna porque las RPC de lectura usan la fila entera; el arreglo completo es moverlo a una tabla privada (fase 2). No está resuelto del todo.
- `riot-validate` sigue sin límite de frecuencia (fase 2).
- `account_level` no se ha dejado de guardar: se muestra en la tarjeta del jugador ("Nv."), así que la auditoría se equivocaba al decir que no se usa.
- No hay enlaces a privacidad ni a términos: faltan los textos legales (fase 3).

---

## 2026-11-05 · Anexo de la re-auditoría con agentes de VoltAgent

**Commit:** `55fed06`

**Qué y por qué:** completar la re-auditoría con lo que no se había mirado (accesibilidad, rendimiento, diseño de la base de datos contra el abuso, calidad del cliente Angular y textos de la UI), usando cinco agentes del repositorio VoltAgent/awesome-claude-code-subagents.

**Cambios:**
- `AUDITORIA-2026-11-05.md`: nuevo anexo con los informes de `ux-microcopy-reviewer`, `postgres-pro`, `accessibility-tester`, `performance-engineer` y `angular-architect`.
- Los agentes no se instalaron en `.claude/agents/`: corrieron como agentes genéricos con la definición del repositorio como guía, en solo lectura.

**Verificación:** antes de usarlas se leyeron las cinco definiciones (solo instrucciones de rol, sin scripts). Se comprobaron con grep los textos de alta severidad (`onboarding.component.html:6`, `home.component.html:15`, `riot.ts:55` y `:94`), que el botón de enviar del chat no tiene `aria-label` y que el cliente no usa zone.js (los agentes se contradecían en esto). Ninguno de estos frentes bloquea la presentación a Riot.

**Pendiente:** la posible carrera en el recálculo del karma (`recalculate_karma`) está sin reproducir. El resto de los arreglos del anexo están sin hacer.

---

## 2026-11-05 · Re-auditoría antes de presentar a Riot

**Commit:** `f4270b1`

**Qué y por qué:** comprobar si PremadeGG está listo para el registro del producto en Riot y la clave de producción. Los agentes `auditor-legal`, `auditor-seguridad` y `auditor-seo` revisaron el commit `1b0a4d9` y producción frente a la auditoría del 2026-11-03.

**Cambios:**
- `AUDITORIA-2026-11-05.md` (nuevo): informe conjunto con el estado de cada punto anterior, hallazgos nuevos, lo que pedirá Riot en el registro y el orden de trabajo.
- `INDICE.md`: enlace a la nueva auditoría.

**Verificación:** los agentes son de solo lectura; en producción solo hicieron peticiones sin sesión. Veredicto: no está listo. Los cuatro bloqueantes P0 siguen abiertos (Riot ID sin verificar, sin textos legales, sin denuncias, karma manipulable) y el borrado de cuenta permite limpiar el karma volviendo a registrarse con el mismo Riot ID.

**Pendiente:** todo el orden de trabajo de la auditoría. Hacen falta los datos del titular para los textos legales y comprobar en los paneles la región de Supabase, la confirmación de email y el SMTP.

---

## 2026-11-05 · Fuera las skills que no encajan con el stack

**Commit:** `1b0a4d9`

**Qué y por qué:** cada skill añade su descripción al contexto de cada sesión. Cuatro no sirven para PremadeGG: `resend` (los correos los manda Supabase Auth), `vercel-react-best-practices` (el frontend es Angular) y `mongodb-schema-design` y `mongodb-query-optimizer` (la base de datos es Postgres desde la migración a Supabase).

**Cambios:**
- `.claude/skills/`: borradas las cuatro carpetas. Siguen en el historial de git (commit `54cfb68`).
- `.claude/skills/README.md`: nota con el borrado, fuera sus filas de las tablas y el punto del pendiente que proponía quitarlas.

**Verificación:** ningún agente, `CLAUDE.md` ni otra skill las menciona (búsqueda en `*.md` y `*.json`). Quedan 17 skills de terceros y las 2 propias.

---

## 2026-11-05 · Publicación del filtro de palabras y del borrado de cuenta

**Commit:** este commit (publicación de lo fusionado el 2026-11-03)

**Qué y por qué:** quedaba pendiente llevar a producción las dos migraciones del 2026-11-03, la Edge Function `delete-account` y los commits sin subir de `migrate-supabase`.

**Cambios:**
- Supabase local: `db reset` con la cadena completa de migraciones en orden (las del 2026-11-03 se habían aplicado al revés en local). Aplican sin errores y el seed carga.
- Producción: `supabase db push --linked` de `20261103000001_profanity_filter.sql` y `20261103000002_delete_account.sql`.
- Producción: `supabase functions deploy delete-account --no-verify-jwt` (versión 1, activa).
- Git: push de `migrate-supabase` y avance rápido de `main` hasta el mismo commit.
- Docker Desktop 4.41.2 no arrancaba ("initializing Inference manager… The file cannot be accessed by the system") por un socket viejo `dockerInference`. Se renombró `%LOCALAPPDATA%\Docker\run` a `run.old-20261105` y arrancó. Es un problema del equipo, no del repositorio.

**Verificación:**
- `npm run db:test`: 52 de 52 en verde tras el `db reset`.
- `npm --prefix client run build` sin errores (solo el aviso de presupuesto del bundle inicial, que ya existía).
- `supabase migration list --linked`: las dos migraciones constan en remoto.
- `delete-account` en producción con curl: 405 con GET y 401 con POST sin sesión.

**Pendiente:**
- Pegar `supabase/templates/email_change.html` en el panel de Supabase (Authentication → Email Templates → Change Email Address). No se hizo con `supabase config push` porque sube toda la configuración de auth local y podría pisar la de producción.
- Comprobar en `premade-gg.vercel.app` el despliegue de `main` (Copiar Riot ID, ajustes de cuenta y censura en el chat).
- Borrar `%LOCALAPPDATA%\Docker\run.old-20261105` cuando Windows lo permita (contiene el socket bloqueado).

---

## 2026-11-05 · Skills de terceros versionadas

**Commit:** `54cfb68`

**Qué y por qué:** `.claude/skills/` tenía 21 skills importadas el 2026-10-24 sin versionar. Los agentes `auditor-seo` y `auditor-seguridad` cargan `seo-audit`, `schema`, `security-and-hardening` y `security-best-practices`, así que sin ellas un clon del repositorio deja a los agentes cojos.

**Cambios:**
- `.claude/skills/` (288 archivos, ~4 MB): las 21 skills entran en git tal como estaban.
- `.claude/skills/README.md`: nota de que el registro es de la época Express + MongoDB, columna "¿Encaja?" puesta al día con Supabase, qué agente usa cada skill, las dos skills de MongoDB marcadas como que ya no aplican y nueva sección con las skills propias (`cumplimiento-legal` y `politicas-riot`).

**Verificación:** búsqueda de claves y secretos en `.claude/skills/` sin resultados. El archivo más grande es `impeccable/scripts/data/font-index.json` (1,1 MB); no hay binarios.

**Pendiente:** decidir si se borran `resend`, `vercel-react-best-practices` y las dos de MongoDB, que no encajan con el stack y añaden su descripción al contexto de cada sesión.

---

## 2026-11-03 · Fusión de los puntos 5, 12 y 6 y arreglo de un test

**Commit:** este commit (fusiones `e82c177`, `f937a19` y `1f5c0fc`)

**Qué y por qué:** juntar en `migrate-supabase` las tres ramas hechas en paralelo (Copiar Riot ID, filtro de palabras malsonantes y ajustes de cuenta).

**Cambios:**
- Fusionadas `claude/copiar-riot-id-4036b5`, `claude/filtro-palabrotas-df927d` y `claude/ajustes-cuenta-ee319b`. El código entró sin conflictos. En `CAMBIOS.md`, `BACKLOG.md` e `INDICE.md` se conservaron las entradas de todas las ramas. En el backlog, el punto 12 pasa a la lista de hechas.
- En las entradas de esta tanda, "este commit" se cambia por el hash real de cada commit.
- `supabase/tests/database/profanity.test.sql`: el test de la vista previa censurada leía `conversations limit 1` y, con los datos de prueba que añade el seed de ajustes de cuenta, cogía otra conversación (`NULL`). Ahora lee la conversación del propio test.

**Verificación:**
- `npm --prefix client run build` sin errores (solo el aviso de presupuesto del bundle inicial, que ya existía).
- `npm run db:test`: 52 de 52 en verde tras el arreglo (antes fallaba el 25).
- Navegador en local: el perfil de Player10 muestra "Copiar Riot ID", `/settings/account` sin sesión lleva al login y la consola no da errores.

**Pendiente:**
- En el Supabase local las dos migraciones nuevas se aplicaron en orden inverso (`000002` antes que `000001`). No se ha probado la cadena completa en orden con `db reset`, porque borra los datos locales; en producción `db push` las aplicará en orden.
- Publicar: `npx supabase db push --linked`, `supabase functions deploy delete-account --no-verify-jwt`, plantilla `email_change.html` en el panel de Supabase y push a `migrate-supabase` y `main`.

---

## 2026-11-03 · Enlaces entre Editar perfil y Ajustes de cuenta

**Commit:** `0c331d2`

**Qué y por qué:** la sesión coordinadora pidió dejar los ajustes en `settings/account`, junto a `settings/profile`, y enlazar las dos pantallas. La ruta ya era esa. El enlace a Editar perfil iba dentro de la descripción de la cabecera, que se oculta en móvil.

**Cambios:**
- `account-settings.component.html`: botón "Editar perfil" en `c-page-header__actions`. La descripción queda solo como texto.
- `profile-edit.component.html`: botón "Ajustes de cuenta" en la misma posición.
- `account-settings.component.scss`: fuera el estilo `c-account__link`, que ya no se usa.

**Verificación:** `ng build` sin errores. En el navegador (puerto 4303) los dos botones llevan a la otra pantalla. A 375 px se ven bajo el título, miden 44 px y no hay scroll horizontal.

---

## 2026-11-03 · Ajustes de cuenta: email, contraseña y borrado

**Commit:** `9564fc7`

**Qué y por qué:** punto 6 del backlog. La usuaria no podía cambiar su email o su contraseña ni borrar su cuenta desde la web.

**Cambios:**
- Ruta nueva `/settings/account` (protegida, junto a `/settings/profile`): `pages/account-settings/` con tres bloques.
  - **Email:** `supabase.auth.updateUser({ email })` con vuelta a la misma página. Avisa de que llega un correo de confirmación y muestra el cambio pendiente (`new_email`).
  - **Contraseña:** pide la actual, la nueva y su repetición. La actual se comprueba volviendo a iniciar sesión con ella antes de `updateUser({ password })`. Si la cuenta solo entra con Google o Discord, explica que no hay contraseña de PremadeGG en vez de mostrar el formulario.
  - **Borrar cuenta:** botón con `$color-brand` (aviso de peligro) que abre un `alertdialog` con `appDialog`. Hay que escribir el Riot ID (sin distinguir mayúsculas) o `BORRAR`; el botón final está desactivado hasta entonces.
- `AuthService`: `getAccountInfo`, `changeEmail`, `changePassword` y `deleteAccount` (cierra la sesión local al terminar). Dos errores de Auth más traducidos.
- Menú del usuario: "Configuración" pasa a llamarse "Editar perfil" y se añade "Ajustes de cuenta".
- Edge Function nueva `delete-account` (`requireUser`): repite la comprobación del Riot ID o `BORRAR`, borra los avatares de `avatars/<uid>/` (en bucle, porque `list` no pagina) y después `auth.admin.deleteUser`. Storage va primero a propósito: si falla `deleteUser`, como mucho se pierde la foto y se reintenta; al revés quedarían fotos públicas de una cuenta que ya no existe.
- Migración `20261103000002_delete_account.sql`: decisión de **borrar en cascada, sin anonimizar**. Una valoración o un mensaje de una cuenta que ya no existe no aporta nada y el karma de los demás no debe depender de ella. Las FK ya eran `on delete cascade`; el trigger `on_profile_deleted` (antes del borrado del perfil) arregla lo que la cascada deja incoherente:
  - grupos LFG ajenos llenos en los que estaba aceptado vuelven a `open`;
  - los equipos que creó pasan al jugador más antiguo (si no, al coach; si no, al staff más antiguo), también como admin del chat del equipo. Solo se borran si no queda nadie;
  - sus chats directos se borran;
  - los chats de grupo que administraba pasan al participante más antiguo, o se borran si no queda nadie;
  - la vista previa del último mensaje se recalcula sin sus mensajes;
  - avisa por Realtime (`conversation:removed` / `conversation:updated`) a los demás participantes, igual que las RPC de equipo.
  - El karma de los jugadores que valoró ya lo recalculaba el trigger de reputación.
  - La función del trigger no se puede ejecutar desde fuera (`revoke execute`) y hay índices nuevos en `messages.sender_id`, `conversations.admin_id` y `conversations.last_message_sender` para que el borrado no recorra tablas enteras.
- `supabase/templates/email_change.html` y su entrada en `config.toml`: correo de cambio de email en español. `config.toml` también declara `delete-account` con `verify_jwt = false`, como las otras funciones.
- `seed.sql`: cuenta de prueba `borrame@premade.gg` (contraseña del seed) con datos en todo lo que limpia el trigger.
- `DEPLOY.md`: despliegue de `delete-account` y la plantilla nueva.

**Verificación:**
- `ng build` sin errores (solo el aviso de presupuesto del bundle inicial, que ya existía; la página va en un chunk aparte de 16,8 kB).
- En el navegador (puerto 4303) con `borrame@premade.gg`: cambio de email con los dos correos en Mailpit y el enlace aplicado; contraseña actual errónea (error con `role="alert"` y foco en el campo), cambio correcto y login con la nueva; rama OAuth simulando `providers = [discord, google]`; borrado escribiendo el Riot ID en minúsculas, que cierra la sesión y lleva a la portada.
- En la base de datos tras borrar: usuario y avatar fuera, karma de TestUser1 de 1,0 a 5,0, dúo de nuevo `open`, equipo y su chat pasados a TestUser3, chat directo eliminado, admin del grupo pasado a TestUser2, vista previa recalculada y cuatro eventos en `realtime.messages` para los afectados. El segundo borrado se hizo escribiendo `BORRAR`.
- `delete-account` con curl: 401 sin sesión, 400 con confirmación incorrecta, 405 con GET.
- Modal: foco al abrir en el campo, Tab cíclico, Esc cierra y devuelve el foco al botón. Móvil a 375 px sin scroll horizontal y controles de 44 px.
- Contraste medido: título de peligro 5,8:1, error 5,5:1, éxito 7,8:1, aviso pendiente 9,4:1, botón de borrar 5,3:1.
- Subagente `revisor-supabase` sobre la migración y la función. Sin fallos de seguridad (el `id` sale siempre del token). Se aplicaron sus propuestas de traspasar equipos, avisar por Realtime, índices, `revoke` y paginar Storage.

**Pendiente:**
- La confirmación es contra accidentes, no autenticación: con una sesión robada se puede borrar la cuenta. Se podría exigir haber iniciado sesión hace pocos minutos.
- Las notificaciones que envió desaparecen de las bandejas de los demás sin aviso por Realtime (se ven bien al recargar).
- Publicar: `db push --linked` de la migración, `functions deploy delete-account --no-verify-jwt` y pegar la plantilla de cambio de email en el panel de Supabase.
- En local, la plantilla nueva se aplica al reiniciar Supabase (no lo he reiniciado porque el entorno es compartido).
- La migración se aplicó en local con `psql` y se registró a mano en `schema_migrations`: `migration up` se negaba porque `20261103000001` (filtro de palabrotas, otra rama) aún no está en esta carpeta.

---

## 2026-11-03 · Filtro de palabras malsonantes y errores de perfil en español

**Commit:** `616e1e1`

**Qué y por qué:** punto 12 del backlog y el pendiente "traducir los errores de base de datos al editar el perfil", que tocan el mismo formulario. Decisión de la usuaria: censurar con asteriscos en general y bloquear el guardado en la biografía y en los comentarios de valoraciones.

**Cambios:**
- `supabase/migrations/20261103000001_profanity_filter.sql` (nueva):
  - `has_profanity` y `censor_profanity`: lista de palabras en español e inglés. Detecta mayúsculas, tildes, letras repetidas ("puuuta") y sustituciones típicas (0→o, 1→i, 3→e, 4/@→a, 5/$→s, 7→t) en palabras con al menos una letra, así que "455" no cuenta. Solo palabras completas: "computadora" o "disputa" no se tocan.
  - El texto se parte en palabras en una sola pasada (`profanity_tokens`): censurar un mensaje de 2000 caracteres lleno de palabrotas tarda unos 9 ms.
  - La regla se aplica con triggers en las tablas que escriben las RPC, así cubre también las RPC futuras sin copiar sus cuerpos. Los triggers solo miran un texto si cambia: lo guardado antes de la migración no se modifica ni impide guardar el resto de la fila.
  - Bloqueo (error `23514`, detalle `profanity:<campo>`): `profiles.bio`, `reputations.comment` y los nombres visibles que no admiten asteriscos (nombre y tag de equipo, nombre de chat de grupo; con asteriscos chocarían con el `unique` del nombre).
  - Censura con asteriscos: detalles LFT y coach, horario, título y descripción de grupos LFG, descripción y reclutamiento de equipos, solicitudes a equipos, mensajes y la vista previa del último mensaje de cada conversación.
  - Las funciones auxiliares no se exponen por la API (`revoke execute`); los dos triggers genéricos son `security definer`.
- `supabase/tests/database/profanity.test.sql` (nuevo): 26 tests (detección, números, ñ, censura, texto largo, bloqueo de bio, comentario y nombre de equipo, censura en LFG, equipos y mensajes, funciones no expuestas). Archivo aparte de `security.test.sql` para no chocar con otras ramas.
- `client/src/app/services/db-errors.ts` (nuevo): `translateDbError` traduce los errores en inglés de Postgres, PostgREST y Storage (restricciones del perfil, enums, booleanos, sesión caducada, sin conexión, imagen demasiado grande o de formato no admitido). Los mensajes de las RPC, que ya están en español, pasan tal cual.
- `supabase.client.ts`: `toApiError` traduce el mensaje y conserva `details`. `auth.service`: la subida de avatar también traduce el error.
- `profile-edit`: el bloqueo de la biografía se muestra junto al campo (borde rojo, `aria-invalid`, mensaje con `role="alert"`) y el foco vuelve a la biografía. El error se borra al escribir. Tras guardar, los detalles LFT y coach se muestran tal como quedaron (censurados).

**Verificación:**
- `npm run db:test`: 52 tests en verde (26 de seguridad y 26 del filtro).
- Subagente `revisor-supabase` sobre la migración. Corregido lo que encontró: censura cuadrática (3 s con un mensaje largo), "455" leído como "ass", nombres de equipo censurados que chocaban con el `unique`, lista de palabras legible por la API, censura de textos antiguos al guardar otra cosa y falsos positivos (`mongolo`, `dick`, `pinche`).
- Navegador en local (puerto 4302): una biografía con "gilipollas" o "m13rd4" no se guarda y sale el mensaje bajo el campo; con una biografía limpia guarda. Los detalles LFT con "pendejos" se guardan como "********". Un grupo "Duo ranked sin pendejos" / "Nada de shit talk" se publica como "Duo ranked sin ********" / "Nada de **** talk".
- Contraste del error: texto `#ff6b76` sobre la sección `#16232f` 5,79:1; borde sobre el campo `#0b131b` 6,78:1.
- `translateDbError` probado con los mensajes reales que devuelve Postgres local (agentes favoritos, enum de rol, booleano, longitud de detalles LFT).

**Pendiente:**
- Publicar: `npx supabase db push --linked` de la migración antes del push.
- El comentario de valoración bloqueado solo se probó en los tests de BD; en el navegador hace falta haber jugado con el jugador para poder valorarlo. El mensaje sale en el aviso que ya había bajo el comentario.
- No se cubren los logros de equipo (`teams.achievements`) ni las redes sociales (`social_links`), que son JSON, ni separaciones con espacios o puntos ("p u t a"), sufijos fuera de la lista ("puta2") u homoglifos.
- En la BD local la migración se aplicó con `psql` y se registró a mano en `schema_migrations`, porque otra rama ya había aplicado `20261103000002` y `migration up` se negaba.

---

## 2026-11-03 · Botón "Copiar Riot ID" para agregar en el juego

**Commit:** `07ffdec`

**Qué y por qué:** punto 5 del backlog. Riot no tiene API de amigos, así que para agregar a alguien en Valorant se copia su Riot ID (`Nombre#TAG`) al portapapeles.

**Cambios:**
- `shared/copy-riot-id` (nuevo): componente `app-copy-riot-id` con dos variantes.
  - `button`: botón secundario con texto; al copiar cambia a "Riot ID copiado" con un check en `$color-positive`.
  - `icon`: botón de icono (30px, 44px con pantalla táctil vía `m.touch`) con aviso flotante "Riot ID copiado".
  - Copia con `navigator.clipboard.writeText` y, si falla (sin permiso o http en la red local), con un textarea oculto y `execCommand('copy')`. Si fallan los dos dice "No se pudo copiar".
  - Región `role="status"` / `aria-live="polite"` siempre presente que anuncia el resultado; sin `alert()`. El foco vuelve al botón.
- Perfil (`pages/profile`): "Copiar Riot ID" en una fila nueva `c-profile__actions` junto a "Enviar mensaje" o "Editar perfil". Es el sitio principal: donde se decide agregar a alguien.
- Tarjeta de jugador (`shared/player-card`): icono de copiar al lado del de mensaje, en el pie. No añade texto, así que no satura la tarjeta; el clic no abre el perfil. El botón de mensaje gana `aria-label`.
- Detalle LFG (`pages/lfg-detail`): icono de copiar en cada miembro aceptado salvo uno mismo, porque es justo donde hay que agregar al resto del grupo. En las solicitudes pendientes no se pone.

**Verificación:**
- `npm --prefix client run build` sin errores (sigue el aviso de presupuesto inicial, que ya existía; el componente solo va en chunks lazy).
- Navegador en local (puerto 4301), con y sin sesión: el portapapeles del sistema recibe `TestUser1#EUW`, `Player10#EUW` y `Borrame#TEST`; el estado anuncia "Riot ID copiado". Con `writeText` forzado a fallar, el respaldo copia igual con un clic real; con los dos fallando sale "No se pudo copiar".
- 375px: botones de 44×44, fila de acciones del perfil en una línea, sin scroll horizontal en perfil, `/players` ni detalle LFG.
- Contraste medido: icono en reposo 5,30:1 (tarjeta) y 4,80:1 (fila de miembro); copiado 8,79:1 y 7,97:1; aviso "copiado" 7,97:1 y "no se pudo copiar" 5,25:1; texto del botón 13,07:1.

**Pendiente:** el borde del botón secundario global (`.c-btn--secondary`) da 2,82:1 sobre la tarjeta; no es de esta tarea y el texto ya identifica el botón, pero conviene subirlo a 3:1.

---

## 2026-11-03 · Primera auditoría de seguridad, SEO y cumplimiento

**Commit:** `c806047`

**Qué y por qué:** primera pasada de los agentes `auditor-seguridad`, `auditor-seo` y `auditor-legal` para saber qué falta antes de presentar PremadeGG a Riot.

**Cambios:**
- `AUDITORIA-2026-11-03.md`: informe que junta los tres análisis, con prioridades (P0 bloquea a Riot, P1 seguridad y SEO, P2 datos), los textos legales que faltan, los datos que debe aportar el titular y un orden de trabajo.
- `INDICE.md`: enlace a la auditoría, agentes y skills nuevos, y el proyecto descrito como personal (ya no TFG).

**Verificación:** los agentes leyeron el código, las migraciones y las Edge Functions; comprobaron las cabeceras reales de producción con `curl -I`, pasaron `npm audit` en la raíz y en `client/`, y leyeron con WebFetch las políticas vigentes de Riot. No se tocó código de la aplicación.

**Pendiente:**
- Nada del informe está arreglado todavía.
- No se revisaron los paneles de Supabase cloud ni de Vercel.
- Faltan los datos del titular para los textos legales.
- Conviene pasar los puntos al `BACKLOG.md`.

---

## 2026-11-03 · Agentes y skills para Riot, SEO, seguridad y cumplimiento legal

**Commit:** `c806047`

**Qué y por qué:** PremadeGG deja de ser un TFG y pasa a ser un proyecto personal que se quiere presentar a Riot Games. Hacen falta agentes que preparen ese material y auditen el SEO, la seguridad y el cumplimiento legal de la web.

**Cambios:**
- `.claude/agents/redactor-riot.md`: redacta en inglés el material para Riot (registro del producto, clave de producción, pitch) y lo guarda en `presentacion-riot/`. Solo afirma lo que puede comprobar en el código.
- `.claude/agents/auditor-seo.md` (solo lectura): SEO de la SPA de Angular (prerender, título y meta por ruta, `noindex` en rutas privadas, 404 blandos, sitemap, JSON-LD, rendimiento). Carga las skills `seo-audit` y `schema`.
- `.claude/agents/auditor-seguridad.md` (solo lectura): secretos, cabeceras de `vercel.json`, Edge Functions, auth, XSS, Storage, abuso del karma y `npm audit`. Carga las skills `security-and-hardening` y `security-best-practices`.
- `.claude/agents/auditor-legal.md` (solo lectura): RGPD, LOPDGDD, LSSI-CE, cookies, DSA y políticas de Riot. Devuelve tablas de cumplimiento y borradores de textos legales.
- `.claude/skills/cumplimiento-legal/SKILL.md`: checklist legal española y europea adaptada a PremadeGG.
- `.claude/skills/politicas-riot/SKILL.md`: checklist de políticas de Riot (claves, RSO, datos de jugadores, riesgo de acoso con el karma, aviso "Legal Jibber Jabber") y guion para el registro del producto.
- `CLAUDE.md`: el proyecto ya no es un TFG. Nueva sección "Agentes y skills" que dice qué agente usar según lo que toque la tarea.

**Verificación:** frontmatter revisado (nombres, `tools`, `skills` y descripciones sin secuencias que rompan el YAML). Las dos skills nuevas aparecen como disponibles en la sesión. Los agentes no se han lanzado todavía.

**Pendiente:**
- Lanzar los auditores por primera vez y priorizar sus hallazgos.
- El pie de `client/src/app/app.html` aún dice "Proyecto Final de Grado".
- La web no tiene todavía política de privacidad, aviso legal ni términos de uso.
- Las skills legal y de Riot resumen normas que cambian: los agentes deben contrastarlas con la fuente oficial, y los textos legales finales debería revisarlos un abogado.

---

## 2026-11-03 · README del frontend al día con Supabase

**Commit:** `65a948d`

**Qué y por qué:** `client/README.md` seguía describiendo la API Express de `/server`, Socket.IO y el proxy al puerto 4000, que ya no existen desde la migración a Supabase.

**Cambios:**
- `client/README.md`: introducción y sección "Relación con el Backend" reescritas para Supabase (entornos local y cloud, RPC de lectura y escritura, Realtime, `supabase.client.ts`, enlace a `DEPLOY.md`).
- Tabla de componentes compartidos con `oauth-buttons`, `user-picker`, `dialog` y `pipes`. Tabla de páginas con `onboarding`, `/messages/:id` y la ruta real de edición de perfil (`/settings/profile`).
- Lista de mixins sin `gradient-text` (prohibido en `CLAUDE.md`) y con `touch` y `touch-hit`. Instalación local: requiere el Supabase local en vez del backend en el 4000.

**Verificación:** rutas cotejadas con `app.routes.ts`, mixins con `_mixins.scss`, servicios y componentes con sus carpetas, y el uso de `rpc()` con `api.service.ts`.

**Pendiente:** en paralelo hay tres sesiones en sus propios worktrees con los puntos 5 (Copiar Riot ID), 12 (palabras malsonantes y errores de BD traducidos) y 6 (ajustes de cuenta) de `BACKLOG.md`. Cada una commitea en su rama; falta revisarlas y fusionarlas en `migrate-supabase`.

---

## 2026-11-03 · Vault de Obsidian, backlog y agentes de Claude Code

**Commit:** `ba9206c`

**Qué y por qué:** petición de la usuaria: retomar lo que quedaba sin confirmar, vincular la documentación con Obsidian y preparar el trabajo con varios agentes.

**Cambios:**
- `INDICE.md` (nuevo): nota de entrada del vault. Estado actual, documentos vivos e históricos, críticas de impeccable, migraciones, Edge Functions y agentes, con wikilinks `[[…]]`.
- `BACKLOG.md` (nuevo): mejoras hechas y pendientes en el orden acordado, pendientes técnicos y flujo de publicación. Hasta ahora solo estaba en la memoria de Claude, fuera del repositorio.
- `.obsidian/app.json` (nuevo): la raíz del repositorio es el vault. Oculta `node_modules`, `.angular`, `dist`, `public` y las carpetas temporales de Supabase, y usa wikilinks.
- `.gitignore`: ignora `.claude/settings.local.json` y el estado personal de Obsidian (`workspace*.json`, caché, `data.json` de plugins, `.trash/`).
- `.claude/agents/` (nuevo): tres subagentes de proyecto: `revisor-supabase` (revisa SQL y RLS, solo lectura), `verificador-ui` (comprueba en el navegador) y `documentador` (mantiene este registro, el backlog y el índice).
- `TRASPASO.md`: aviso al principio de que está obsoleto. La migración se commiteó en `c3aa6ba`, el índice de git está vacío y no hay archivos mixtos.
- La regla del modo caveman (entrada del 2026-10-25 más abajo) queda comprobada: esta sesión la aplicó desde el primer mensaje.

**Verificación:** los wikilinks de `INDICE.md`, `BACKLOG.md` y `TRASPASO.md` apuntan a archivos existentes (comprobado con un script). El inventario de documentos y la comparación de `TRASPASO.md` con `git log` los hizo un subagente de exploración. Las opciones de Obsidian se investigaron con otro subagente. No se ha abierto en Obsidian porque no está instalado en este equipo.

**Pendiente:**
- Instalar Obsidian y abrir `D:\premade-gg` como vault. Si va lento por `node_modules` (Obsidian lo lee aunque lo oculte), mover las notas a una subcarpeta `docs/`.
- En este commit se versionan también `.claude/launch.json`, las críticas de `.impeccable/critique/`, `REDISENO-VALORANT.md` y `TRASPASO.md`, que estaban sin versionar. `.claude/skills/` (288 archivos de skills importadas de otro proyecto) sigue fuera: falta decidir si se versiona.
- `MIGRACION-SUPABASE.md` y `client/README.md` siguen diciendo cosas que ya no son ciertas (sin commitear, backend Express).

---

## 2026-10-25 · Emblema de rango más grande

**Commit:** `6cf8b3c`

**Qué y por qué:** petición de la usuaria: el emblema de rango se veía pequeño.

**Cambios:** `_badges.scss`, `.c-rank-icon`: `md` (tarjetas y filas) de 26 a 32px, `lg` (perfil) de 40 a 52px y `sm` de 22 a 26px (sin uso ahora).

**Verificación:** navegador en local.
- `/players`: emblema de 32px y la fila rango + karma mide lo mismo que el emblema (32px).
- Perfil: emblema de 52px alineado con el karma.
- `/lfg` a 375px: la fila "Creador" (emblema, karma, región) sigue en una línea, sin scroll horizontal.

---

## 2026-10-25 · Editar grupo: cambiar Dúo, Trío o 5-Stack

**Commit:** `bce677c`

**Qué y por qué:** la usuaria vio que al editar un grupo no se podía cambiar el tamaño. Se había dejado fuera porque afecta a los miembros; ahora se permite con una regla que lo hace seguro.

**Cambios:**
- `supabase/migrations/20261025000008_lfg_edit_size.sql` (nueva): `update_lfg_post` acepta `teamSize`.
  - Solo 2, 3 o 5.
  - No puede quedar por debajo de los miembros aceptados: "El grupo ya tiene N miembros: saca a alguien antes de reducirlo a M".
  - El estado se recalcula con el tamaño final: cerrado se queda cerrado; si no, lleno o abierto según las plazas.
- `tests/database/security.test.sql`: 2 tests nuevos (cambio de tamaño y tamaño inválido). En total, 26.
- `api.service`: `updateLfgPost` admite `teamSize`.
- `lfg-detail`:
  - El modal de edición empieza con el segmentado Dúo / Trío / 5-Stack.
  - Los tamaños donde no caben los miembros actuales salen desactivados, con el aviso "Ya sois N: para un grupo más pequeño, saca antes a alguien".
  - Fuera el subtítulo que decía que el tamaño no se podía cambiar.
- `_page.scss`: estilo desactivado para `.c-segmented__btn:disabled` (no existía).

**Verificación:**
- `npm run db:test`: 26/26.
- Navegador en local con `test1@premade.gg`, en su grupo 5-Stack con 3 miembros (2 añadidos para la prueba):
  - Dúo sale desactivado con el aviso.
  - Pasar a Trío deja "Trío · Lleno" y 3/3; volver a 5-Stack lo reabre con 3/5.
- La RPC rechaza reducir a Dúo con 3 miembros (probado con rollback).

**Pendiente:**
- Aplicar la migración en Supabase cloud antes de publicar.
- En la base local, el grupo de test1 se queda con 3 miembros de prueba.

---

## 2026-10-25 · Perfil sin nivel de cuenta

**Commit:** `6240606`

**Qué y por qué:** petición de la usuaria: quitar el nivel de cuenta de Valorant del perfil.

**Cambios:** `profile.component.html`: fuera el badge "Nivel N" del pie del perfil; queda "Miembro desde …". La tarjeta de jugador (`player-card`) sigue mostrando "Nv. N".

**Verificación:** navegador en local, perfil de Player10: el pie muestra solo "Miembro desde octubre 2026" y la palabra "nivel" ya no aparece en la página.

---

## 2026-10-25 · Varios roles por jugador

**Commit:** `6240606`

**Qué y por qué:** petición de la usuaria: poder poner más de un rol. Cada jugador tenía un solo `role` y, aparte, un "rol favorito".

**Cambios:**
- `supabase/migrations/20261025000007_multi_roles.sql` (nueva):
  - `profiles.roles` (`valorant_role[]`, máximo 5) con índice GIN.
  - Datos existentes: `{role}` y, si había un rol favorito distinto, se añade.
  - Trigger `sync_profile_roles`: si cambia `roles`, `role` pasa a ser el primero. Si se escribe solo `role` (onboarding con la Edge Function `riot-link`, que no cambia), ese rol encabeza `roles`.
  - `user_json` expone `roles`.
  - El filtro de rol de `get_users` busca dentro de `roles` (`roles @> array[rol]`).
  - `update_my_profile` acepta `roles`: sin repetir, en el orden del enum y al menos uno ("Elige al menos un rol").
- `tests/database/security.test.sql`: 3 tests nuevos (orden y duplicados, `role` = primero, lista vacía rechazada). En total, 24.
- `user.model.ts`: `roles?` y helper `rolesOf()`, que si el perfil no trae `roles` cae al rol principal.
- Editar perfil: el selector "Rol favorito" pasa a chips multiselección "Roles que juegas". Al quitar el último aparece "Necesitas al menos un rol".
- Perfil: todos los roles como etiquetas junto a la región; fuera la sección "Rol favorito".
- `player-card`: "Duelista / Iniciador / Centinela". Con más de un rol van en su línea y región · nivel bajan sin un "·" suelto delante.
- `user-picker`: muestra todos los roles.
- Registro y onboarding siguen pidiendo un rol principal; los demás se añaden en el perfil.

**Verificación:**
- `npm run db:test`: 24/24.
- Trigger probado con rollback: cambiar `roles` a Controlador + Centinela deja `role` = Controller; escribir `role` = Duelist deja `{Duelist,Controller,Sentinel}`.
- Navegador en local con `test3@premade.gg`:
  - Quitar el único rol muestra el aviso.
  - Marcar Duelista + Centinela y guardar deja `role` = Duelist y `roles` = `{Duelist,Initiator,Sentinel}` en la base.
  - El perfil muestra las tres etiquetas.
  - `/players?role=Sentinel` encuentra a TestUser3 aunque su rol principal sea Duelista.
  - A 375px la tarjeta queda en dos líneas sin scroll horizontal.

**Pendiente:**
- Aplicar la migración en Supabase cloud antes de publicar.
- `favorite_role` sigue en la base pero ya no se edita ni se muestra.

---

## 2026-10-25 · Editar, cerrar y eliminar grupos LFG

**Commit:** `792ec26`

**Qué y por qué:** petición de la usuaria: no se podían editar ni borrar los grupos publicados. La crítica final también señaló que el creador no podía cerrar su grupo, aunque existe el filtro "Cerrados". Las RPC existían, pero no había forma de usarlas desde la app.

**Cambios:**
- `supabase/migrations/20261025000006_lfg_edit.sql` (nueva):
  - `update_lfg_post` solo acepta `open` o `closed` como estado (antes cualquiera). Al reabrir un grupo completo queda `full`. Ya no se edita un grupo caducado.
  - Mensajes en español ("Grupo no encontrado", "Solo el creador puede editar este grupo").
  - `delete_lfg_post` igual.
- `tests/database/security.test.sql`: 3 tests nuevos (estado arbitrario rechazado, el creador cierra, otro usuario no puede editar). En total, 21.
- `api.service`: `updateLfgPost()` y `deleteLfgPost()`, que invalidan la caché del tablero.
- `lfg-detail`:
  - Para el creador, botones Editar · Cerrar grupo / Reabrir grupo · Eliminar en el bloque de requisitos, con el resultado en `role="status"`.
  - Modal de edición (título, descripción, rango mínimo y karma mínimo; el tamaño no, porque afecta a los miembros) con `appDialog`.
  - Confirmación de borrado (`role="alertdialog"`) que sugiere cerrar en vez de borrar; tras borrar vuelve a `/lfg`.
- `_modal.scss`: `c-modal--small` y `c-modal__text` pasan a ser globales (antes solo existían dentro de `team-detail`).

**Verificación:**
- `npm run db:test`: 21/21.
- Navegador en local con `test3@premade.gg` (creador de "Buscando duo de prueba"):
  - Editar título y karma (3 → 4) actualiza el `h1`, el título de la pestaña y los requisitos, y muestra "Grupo actualizado".
  - Cerrar muestra el badge "Cerrado" y el botón "Reabrir grupo"; reabrir lo devuelve a abierto.
  - Eliminar abre el diálogo con el foco dentro; al confirmar vuelve a `/lfg` y en la base no quedan ni el grupo ni sus miembros.

**Pendiente:**
- Aplicar la migración en Supabase cloud antes de publicar.
- No probado a 375px con sesión de creador.
- En la base local ya no está el grupo "Buscando duo de prueba" del seed.

---

## 2026-10-25 · Respuestas de Claude en modo caveman por defecto

**Commit:** el mismo que la entrada "Vault de Obsidian, backlog y agentes de Claude Code" (2026-11-03)

**Qué y por qué:** reducir los tokens de salida de Claude en el proyecto. Se creó la skill de usuario `caveman`, que comprime las respuestas, y se activó por defecto.

**Cambios:**
- `CLAUDE.md`: nueva sección "Estilo de respuesta". Ordena responder en modo caveman (nivel full) desde el inicio de cada sesión y se desactiva con "modo normal". Commits, PRs, `CAMBIOS.md`, documentación y UI siguen en español normal.
- Skill `caveman` creada a mano en `~/.claude/skills/caveman/SKILL.md` (fuera del repositorio), sin descargar la versión de terceros.

**Verificación:** ninguna todavía. La regla se aplica a partir de la próxima sesión.

---

## 2026-10-25 · Perfil: disponibilidad alineada con muchas franjas

**Commit:** `cc4ebac`

**Qué y por qué:** la usuaria vio que, con muchas franjas, el cuadro de disponibilidad se descuadraba: el texto ("Mañana, Tarde, Noche, Madrugada") partía en dos líneas junto al día y las tarjetas quedaban desiguales.

**Cambios:**
- `profile.component.scss`: `.c-profile__day` pasa a columna (día arriba, franjas debajo).
- `profile.component.ts`: con las 4 franjas, `slotsLabel()` devuelve "Todo el día".

**Verificación:** navegador en local, con test2 con 2, 3 y 4 franjas según el día. Las 7 tarjetas miden 62px; Viernes y Sábado muestran "Todo el día" y Domingo "Mañana, Noche, Madrugada" sin partir.

---

## 2026-10-25 · Perfil: rango junto al karma y favoritos en orden alfabético

**Commit:** `cc4ebac`

**Qué y por qué:** petición de la usuaria: el emblema de rango tenía que ir al lado del karma, no entre las etiquetas de rol y región. Además, los agentes tenían que verse en orden alfabético; los favoritos salían en el orden en que se eligieron.

**Cambios:**
- `profile`:
  - Nuevo bloque `.c-profile__standing` con el emblema (`lg`) a la izquierda del karma (`lg`), con el fondo y las esquinas que antes tenía `.c-profile__karma`. El emblema sale de `.c-profile__badges`.
  - Los agentes favoritos se muestran por orden alfabético (`favoriteAgentsSorted`).
- `profile-edit`: al marcar un favorito se ordena la lista, así que se guarda ya ordenada. Los selectores de avatar y de favoritos ya eran alfabéticos (catálogo de la entrada anterior); en producción todavía está la lista antigua.

**Verificación:** navegador en local con `test2@premade.gg`.
- Emblema y karma en la misma fila, a 24px.
- La fila de etiquetas ya no tiene el rango.
- Favoritos guardados como Omen, Brimstone, Miks se muestran como Brimstone, Miks, Omen.
- A 375px el bloque queda centrado bajo el nombre y no hay scroll horizontal.

---

## 2026-10-25 · Agentes desde valorant-api: avatares y favoritos con filtros

**Commit:** `1c52b96`

**Qué y por qué:** petición de la usuaria: faltaban personajes para la foto de perfil y para elegir como favoritos, y el selector de imágenes no tenía filtros. Las dos listas estaban escritas a mano con 28 agentes y faltaba Miks.

**Cambios:**
- `AgentIconsService`: pasa de "nombre → icono" a catálogo completo `AgentInfo` (nombre, rol, icono) desde valorant-api.com.
  - Orden alfabético y caché en `localStorage` (`premadegg:agents:v2`).
  - Lista de respaldo con los 29 agentes de hoy por si la API no responde.
  - `iconFor()` sigue igual para el perfil.
- Editar perfil:
  - Avatares y favoritos salen del catálogo, así que un agente nuevo aparece solo.
  - Selector de avatar con chips de rol (Todos, Duelista, Controlador, Iniciador, Centinela), búsqueda por nombre y estado vacío "Ningún agente coincide con «…»". El avatar elegido lleva `aria-pressed`.
  - Favoritos con icono, el mismo filtro por rol y `aria-pressed`.
- Fuera la lista fija `PRESET_AVATARS` (`profile-edit`) y la constante sin uso `VALORANT_AGENTS` (`user.model.ts`). Los avatares ya guardados siguen valiendo: es la misma URL de valorant-api.
- `supabase/migrations/20261025000005_favorite_agents_open.sql` (nueva):
  - El `CHECK` de `profiles.favorite_agents` enumeraba los 28 agentes y rechazaba Miks al guardar; lo destapó la prueba en el navegador.
  - Ahora exige como mucho 3 nombres y un formato razonable por nombre (función `valid_agent_names`).

**Verificación:**
- Navegador en local con `test2@premade.gg`:
  - 29 agentes en avatares y en favoritos, Miks incluido.
  - "Controlador" deja 7 (Astra, Brimstone, Clove, Harbor, Miks, Omen, Viper); la búsqueda "je" deja Jett.
  - Avatar de Miks + Miks como favorito → "Guardado con éxito" y en la base `profile_image_type = avatar` y `{Omen,Brimstone,Miks}`.
  - El perfil público muestra el avatar de Miks.
- Las 58 imágenes cargan. A 375px, chips de 44px y sin scroll horizontal.
- Restricción probada en transacciones con rollback: `{Miks,KAY/O,Omen}` pasa; 4 agentes o `<script>` se rechazan. `npm run db:test`: 18/18.

**Pendiente:**
- Aplicar la migración en Supabase cloud antes de publicar: sin ella, guardar Miks como favorito falla en producción.
- El error de la base se muestra tal cual al usuario ("violates check constraint…"); habría que traducir los errores de `update_my_profile`.

---

## 2026-10-25 · Rango solo con emblema, sin nombre

**Commit:** `51a8828`

**Qué y por qué:** petición de la usuaria: quitar el texto que acompañaba al emblema en las cabeceras (perfil, detalle de equipo, creador en el detalle LFG) y dejar solo el icono en toda la app. Corrige parte de la entrada `4422c1d`.

**Cambios:**
- `app-rank-badge`: fuera la entrada `showLabel` y su `<span>`.
  - El nombre sigue en `aria-label` ("Rango Bronce") para lectores de pantalla y en `title` como tooltip.
  - Si el emblema no carga, se mantiene la pastilla de texto de respaldo.
- `_badges.scss`: fuera `.c-rank-icon__label`, sus colores por tier y el `gap`.
- `profile`, `team-detail` y `lfg-detail`: sin `[showLabel]`. El perfil mantiene el emblema grande (`size="lg"`, 40px).

**Verificación:** navegador en local.
- Perfil: emblema de 40px sin texto y `aria-label` "Rango Bronce".
- Detalle LFG: los dos rangos "Rango Diamante" sin texto visible.
- Sin errores nuevos en consola (los 503 son `riot-refresh` sin levantar en local).

---

## 2026-10-25 · Disponibilidad por franjas, sin horas

**Commit:** `d189e22`

**Qué y por qué:** petición de la usuaria: quitar las horas de la disponibilidad. Cada día pedía una hora de inicio y otra de fin; ahora basta con marcar en qué franjas sueles jugar.

**Cambios:**
- `supabase/migrations/20261025000004_availability_slots.sql` (nueva):
  - `profiles.availability` pasa de `{"monday": {"from", "to", "available"}}` a `{"monday": ["afternoon", "evening"]}`.
  - Convierte los perfiles existentes según las franjas que tocaba su horario: madrugada 00–08, mañana 08–14, tarde 14–20, noche 20–24. Un horario que cruza la medianoche cuenta también al día siguiente.
  - Los días marcados como no disponibles desaparecen.
- `user.model.ts`: `DAY_SLOTS`, `DAY_SLOT_LABELS` (Mañana, Tarde, Noche, Madrugada), tipo `Availability` y `normalizeAvailability()`, que descarta el formato antiguo si aún llegara alguno.
- Editar perfil (`/settings/profile`):
  - Cada día es un grupo con 4 chips conmutables (`aria-pressed`), en lugar de casilla + dos campos de hora. Un día sin franjas no aparece en el perfil.
  - Fuera los estilos de casilla y hora.
- Perfil: "Lunes · Tarde, Noche" en vez de "18:00 - 23:00".

**Verificación:**
- Migración aplicada en local con datos antiguos de prueba:
  - 18:00–23:00 → tarde y noche.
  - 22:00–02:00 → noche y madrugada.
  - 09:00–21:00 → mañana, tarde y noche.
  - El día no disponible desaparece.
- `npm run db:test`: 18/18.
- Navegador con `test2@premade.gg`: marcar Viernes → Noche + Madrugada y guardar deja `{"friday": ["evening", "night"]}` en la base.
- El perfil de Player10 muestra "Lunes · Tarde, Noche" y "Viernes · Noche, Madrugada".
- A 375px, chips de 44px sin scroll horizontal. Consola limpia.

**Pendiente:**
- Aplicar la migración en Supabase cloud (`npx supabase db push --linked`) antes de publicar el frontend.
- `scripts/migrate-mongo-to-supabase.mjs` sigue copiando el formato antiguo (no hay usuarios que migrar).
- En la base local, Player10, Player19 y test2 se quedan con disponibilidad de prueba.

---

## 2026-10-25 · Rango con emblema en vez de texto

**Commit:** `4422c1d`

**Qué y por qué:** petición de la usuaria: mostrar el rango con su icono del juego, no escrito. Es lo que reconoce de un vistazo cualquier jugador de Valorant.

**Cambios:**
- `app-rank-badge`:
  - Muestra el emblema de valorant-api.com, la misma fuente que los iconos de agentes. La URL es fija por episodio y nº de tier (`media.valorant-api.com/competitivetiers/<episodio>/<tier>/smallicon.png`), así que no hay petición a la API.
  - Accesibilidad: `role="img"` con `aria-label` "Rango Oro" y `title` con el nombre como tooltip.
  - Nuevas entradas `size` (`sm` 22px, `md` 26px, `lg` 40px) y `showLabel` (emblema + nombre).
  - Si la imagen no carga, vuelve la pastilla de texto de antes (`.c-rank`).
  - La base de datos guarda solo el tier: sin división se usa el emblema de la división 1. Si el valor trae división ("Gold 2"), se respeta.
- `_badges.scss`: nuevo `.c-rank-icon`. El nombre usa `$rank-colors`.
- Con nombre visible: cabecera del perfil (`lg`), rango objetivo en el detalle de equipo y creador en el detalle LFG. En tarjetas, filas y miembros va solo el emblema.

**Verificación:**
- `/players`: 12 emblemas cargados (Bronce → tier 6, Plata → 9, Radiante → 27) y 0 respaldos.
- Perfil: emblema de 40px + "BRONCE".
- Detalle LFG a 375px: emblema + "DIAMANTE" en el creador y solo emblema en miembros, sin scroll horizontal.
- Contraste de los nombres sobre `bg-card`: de 5,17:1 (Hierro) a 13,28:1 (Radiante); sobre `bg-elevated`, mínimo 4,68:1.
- Consola limpia.

**Pendiente:**
- El icono de división 1 cuando no hay división puede inducir a error. Guardar la división exige cambiar el enum `valorant_rank` y la Edge Function de Riot.
- Los selectores de rango (filtros, crear grupo) siguen en texto.

---

## 2026-10-25 · Ignorar la carpeta .vercel

**Commit:** `d05c54e`

**Qué y por qué:** el CLI de Vercel crea `.vercel/` al enlazar el proyecto (ID del proyecto y de la organización). Es configuración local y no debe entrar en el repositorio.

**Cambios:**
- `.gitignore`: añade `.vercel`.

**Verificación:** `git check-ignore .vercel` lo marca como ignorado.

---

## 2026-10-25 · Fusión de main en migrate-supabase (capturas del README)

**Commit:** `efc20a8`

**Qué y por qué:** `main` tenía un commit que no estaba en la rama (`a577b89`, capturas en el README). Hay que integrarlo para que `main` pueda avanzar hasta la rama sin perder nada.

**Cambios:**
- `README.md`: conflicto resuelto.
  - Se mantiene el stack nuevo (Angular + Supabase) y se añade la sección de capturas de `main`.
  - Una nota avisa de que las capturas son de la versión 1.0 (MEAN) y que el diseño ha cambiado.
- `screenshots/` (10 imágenes) entra desde `main`.

**Verificación:** sin marcadores de conflicto; la sección "Stack Tecnológico" aparece una sola vez, con el de Supabase.

**Pendiente:** rehacer las capturas con el diseño actual.

---

## 2026-10-25 · Producción apuntando a Supabase cloud

**Commit:** `66ad5ed`

**Qué y por qué:** el proyecto de Supabase cloud (`taprgsiozhwralnzqxri`, West EU) ya tiene el esquema; el frontend de producción tiene que apuntar a él para poder desplegar en Vercel.

**Cambios:**
- `client/src/environments/environment.prod.ts`: Project URL y publishable key del proyecto. La clave es pública por diseño; la seguridad la dan las políticas RLS y las RPC `security definer`.
- Fuera del repositorio, en el proyecto cloud:
  - `supabase db push` con las 9 migraciones, sin seed.
  - Despliegue de `riot-validate`, `riot-link` y `riot-refresh` con `--no-verify-jwt`.

**Verificación:**
- `migration list` muestra las 9 migraciones aplicadas.
- Con la publishable key, `get_users` y `get_lfg_posts` responden (base vacía).
- Un `PATCH` directo sobre `profiles` devuelve 401.

**Pendiente:**
- Secrets `RIOT_API_KEY` y `HENRIK_API_KEY`: sin ellos no funciona vincular el Riot ID.
- En el panel: URLs de Auth, SMTP de Brevo, plantillas de email y proveedores Google/Discord.
- Migración de datos desde MongoDB.

---

## 2026-10-25 · DEPLOY.md: dominio real y despliegue por preview

**Commit:** `b5e07e3`

**Qué y por qué:** `DEPLOY.md` apuntaba a `premadegg.vercel.app`, que da `404 DEPLOYMENT_NOT_FOUND`; la producción está en `premade-gg.vercel.app`. Además mandaba importar un proyecto de Vercel que ya existe, y no tenía en cuenta que las previews necesitan estar en Redirect URLs.

**Cambios:**
- Site URL y Redirect URLs con `premade-gg.vercel.app` y el comodín de previews `premade-*-mattis-projects-43eade79.vercel.app/**`. Nota de por qué: el cliente redirige a `window.location.origin`.
- Paso 5b: revisar el proyecto existente (Root Directory `client`, Node 20+), probar en el preview de la rama y fusionar en `main` para producción.

**Verificación:** dominios comprobados en el navegador (`premade-gg.vercel.app` responde con la versión de febrero; `premadegg.vercel.app`, 404) y despliegues leídos de la API de GitHub.

---

## 2026-10-25 · Migración a Supabase (commit)

**Commit:** `c3aa6ba`

**Qué y por qué:** dejar en git la migración de MEAN (Express + MongoDB en Render) a Angular + Supabase, que llevaba sin commitear desde el 2026-10-24. Sobre esa base se han ido commiteando por separado los cambios de diseño, y sin ella no se puede desplegar. El detalle de la migración está en `MIGRACION-SUPABASE.md`.

**Cambios:**
- Fuera `server/`, `docker-compose.yml`, los Dockerfile, `nginx.conf`, `proxy.conf.json`, `socket.service`, `auth.interceptor` y `environment.docker`.
- `supabase/`:
  - `config.toml` con puertos 443xx.
  - 9 migraciones: esquema, RLS, RPC de lectura y escritura, triggers y cron, storage, `review_count`, filtros LFG y `trust_karma`.
  - `seed.sql`, tests pgTAP, plantillas de email y las Edge Functions `riot-validate`, `riot-link` y `riot-refresh`.
- Cliente:
  - `supabase.client`, `realtime.service` y `auth.service` con Supabase Auth (email, Google y Discord).
  - Página `onboarding`, componente `oauth-buttons` y `api.service` sobre RPC.
  - `environment.prod.ts` con marcadores para la URL y la clave publicable.
- `scripts/migrate-mongo-to-supabase.mjs`, `package.json` raíz con `db:*`, workflow `supabase-keepalive` y `.env.example` por ámbito.
- `DEPLOY.md`, `README.md`, `.gitignore` y `MIGRACION-SUPABASE.md`.
- En `_navbar.scss` y `_typography.scss`, los bloques de la migración: cajón móvil con `transform` y `font-synthesis: none`.

**Verificación:**
- `ng build --configuration=production` sin errores. Aviso: el bundle inicial pesa 549,6 kB, 49,6 kB por encima del presupuesto de 500 kB.
- `npm run db:test`: 18/18.
- Búsqueda de secretos en los archivos del commit: solo marcadores y la clave publicable de demostración del CLI local.

**Pendiente:**
- Configurar Supabase cloud y Vercel antes de subir la rama (ver `DEPLOY.md`).
- Probar `riot-link` con una `RIOT_API_KEY` vigente.
- No entran en este commit: `CLAUDE.md` y la entrada "caveman" (otra tarea), `TRASPASO.md`, `REDISENO-VALORANT.md`, `.claude/` y `.impeccable/`.

---

## 2026-10-25 · Flujo de unirse: requisitos a la vista y sin recarga (tercera ronda, paso 2)

**Commit:** `c6f11cc`

**Qué y por qué:** la crítica final encontró varios fallos en el flujo de unirse:
- El botón "Solicitar unirse" quedaba bajo el pliegue (y≈760 a 1366×768).
- No decía si cumplías los requisitos: el error llegaba del servidor después del clic.
- Al enviar, la página volvía al esqueleto y el foco caía al `body`.

**Cambios:**
- `lfg-detail` (HTML, TS y SCSS): nuevo bloque `.c-join` en la cabecera, debajo del creador.
  - Lista los requisitos (rango y karma). Si puedes pedir unirte, marca cada uno con ✓/✕ (con texto para lectores de pantalla) y muestra lo tuyo: "tienes Ascendente", "tienes 3,5 ajustado".
  - Si te falta algo, el botón se desactiva y lo explica, enlazado con `aria-describedby`: "Te falta karma para unirte a este grupo. El karma sube con las valoraciones de tus compañeros."
  - La comprobación usa `trustKarma`; si el perfil en memoria no lo trae, lo calcula igual que la columna generada. El rango se compara por el orden de `VALORANT_RANKS`.
  - Tras enviar, el estado pendiente lo dice todo: "Solicitud enviada. El creador la verá en sus notificaciones y te avisaremos cuando responda." Lleva `role="status"` y recibe el foco.
  - Otros estados: "Estás en este grupo" y "Este grupo ya no acepta solicitudes".
  - Texto para invitados corregido: "Una cuenta nueva cuenta como karma 3,5 hasta recibir valoraciones" (antes decía que todas empiezan con 5).
  - En móvil el botón ocupa todo el ancho.
- `loadPost(id, silent, focusStatus)`: tras unirse, aceptar, rechazar, expulsar o abandonar, la página se refresca sin el esqueleto.
- Los mensajes de resultado salen junto a su acción (`feedbackAt`): los de unirse en el bloque nuevo; los de gestionar miembros al final, con `role="status"`.
- Fuera el bloque "Requisitos" de la info y las acciones del final, que estaban duplicados. También sus estilos sin uso.
- "No se pudo cargar el post LFG" pasa a "No se pudo cargar el grupo".
- **Corrección del paso 4:** la regla que quita el anillo del `h1` enfocado por código estaba en `app.scss`, que está encapsulado y no llegaba a las páginas. Pasa a `scss/global/_reset.scss`.

**Verificación:**
- Navegador, como invitado: el botón de iniciar sesión queda en y=406 (antes ≈760).
- Con `test2@premade.gg` del seed, en la base local:
  - En "Reclutando…" (Platino, karma 4): rango ✓, karma ✕ con 3,5, botón desactivado y motivo enlazado.
  - En "Buscando duo de prueba" (Oro, karma 3): ambos ✓. Al enviar no aparece el esqueleto, la página no se mueve y el foco pasa al mensaje con `role="status"`.
  - A 375px el botón mide 309×44 en y=386, sin scroll horizontal.
- El `h1` enfocado ya no muestra el anillo.
- Build sin errores.

**Pendiente:**
- La prueba dejó en la base local una solicitud pendiente de test2 en "Buscando duo de prueba" (útil para ver el panel del creador con test3).
- Los 503 de consola son de la Edge Function `riot-refresh`, que no está levantada en local; no vienen de este cambio.
- El panel de aceptar o rechazar del creador no se ha probado con sesión de creador.

---

## 2026-10-25 · Karma ajustado con media bayesiana (tercera ronda, paso 1)

**Commit:** `0d6c7e2` (solo frontend; la migración y los tests SQL van con el commit de la migración a Supabase)

**Qué y por qué:** la crítica final (22/40) vio que las cuentas nuevas, con un 5,0 implícito, pasaban cualquier filtro o requisito de karma. En `/players`, "4,5+" devolvía 8 jugadores y 4 no tenían ninguna valoración. Además, en tarjetas y filas no se veía en cuántas valoraciones se basaba el karma. Se eligió la media bayesiana.

**Cambios:**
- Skill `supabase-postgres-best-practices` (Supabase) instalado con `npx skills add` y usado para la migración.
- `supabase/migrations/20261025000003_trust_karma.sql` (nueva):
  - Columna generada `profiles.trust_karma` = `(3·3,5 + karma·n) / (3 + n)`. Una cuenta nueva vale 3,50, un solo 5 da 3,88 y 4,7 con 3 valoraciones da 4,10.
  - Índices: los tres de `karma` pasan a `trust_karma` (orden, rango+rol, LFT).
  - `user_json` expone `trustKarma`.
  - `get_users` ordena, pagina (cursor `<trust>_<id>`) y filtra el karma mínimo sobre `trust_karma`.
  - `get_lfg_posts` filtra el karma del creador sobre `trust_karma`.
  - `create_lfg_post` exige `trust_karma` ≥ 3 y `join_lfg_post` exige `trust_karma` ≥ el mínimo del grupo. Los mensajes dicen "karma ajustado" y cuántas valoraciones hay; "posts LFG" pasa a "grupos".
- `tests/database/security.test.sql`:
  - El fixture de B lleva 5 valoraciones (karma 2 → ajustado 2,56).
  - Mensaje esperado actualizado.
  - Dos tests nuevos: karma ajustado de C y una cuenta nueva = 3,5. En total, 18.
- En pantalla se sigue mostrando la media real:
  - `karma-badge` en tamaño sm añade el recuento: "4,7 (3)".
  - El `title` explica el ajuste.
- Filtros de karma en `/players` y `/lfg`:
  - Las opciones pasan a Cualquiera / 3+ / 3,5+ / 4+. Con tan pocas valoraciones, "4,5+" siempre salía vacío.
  - Debajo, la explicación "Ajustado por nº de valoraciones: una cuenta nueva cuenta como 3,5", enlazada con `aria-describedby`.
- Portada: "Top jugadores" usa el orden del servidor; desaparece la ordenación en el cliente.
- `User.trustKarma` en el modelo.

**Verificación:**
- `npx supabase migration up` sin borrar datos y `npm run db:test`: 18/18.
- Datos locales:
  - "4,5+" pasa de 8 jugadores a 0.
  - "4+" deja 2 (Player10 4,7 (3), ajustado 4,10; Player19 4,5 (4), ajustado 4,07).
  - Las 4 cuentas nuevas ya no pasan un requisito de 4.
- Navegador:
  - `/players?karma=4` muestra esos 2.
  - "Top jugadores": Player10, Player19, Player1 (antes Player4, 5,0 con una valoración, iba primero).
  - `/lfg?karma=3.5` a 375px: 6 grupos, explicación visible y sin scroll horizontal.
- Build sin errores y consola limpia.

**Pendiente:**
- La migración va con el commit de la migración a Supabase, porque depende de sus migraciones base.
- Las constantes (3,5 y 3) están en la columna generada: cambiarlas exige otra migración.

---

## 2026-10-25 · Crítica final de la segunda ronda (22/40)

**Commit:** sin commitear (`.impeccable/` no está en git)

**Qué y por qué:** medir el resultado de los pasos 1 a 6 con el mismo método que la crítica anterior (26/40): dos subagentes aislados, uno para la revisión de diseño y otro para el detector con el navegador.

**Cambios:**
- `.impeccable/critique/2026-10-25T15-38-38Z__client-src-app.md` (nuevo): informe completo. Tendencia: 24 → 26 → 22.
- `TRASPASO.md`: segunda ronda cerrada y siguientes pasos.

**Verificación:**
- Detector CLI: 16 hallazgos, todos falsos positivos (`[src]` de Angular y el indicador de escritura).
- Overlay en 6 páginas, en escritorio y a 375px:
  - Mínimo de 12px en todas, sin scroll horizontal.
  - Un contraste de 4,46:1: `c-rank--immortal` sobre el degradado de `player-card`.
- Comprobados en el código los tres problemas P1 que más pesan en la nota:
  - `canJoin` no mira requisitos.
  - No hay filtro de región en `/lfg` ni en `/players`.
  - 4 de 8 perfiles con karma ≥ 4,5 no tienen valoraciones.

**Pendiente:**
- La nota baja porque este revisor recorrió flujos que la crítica anterior no penalizó (unirse, confirmaciones, región, prevención de errores). No hay regresiones: lo que corrigieron los pasos 1 a 6 consta como resuelto.
- Quedan 3 P1 y 2 P2 por decidir.

---

## 2026-10-25 · Detalles menores (segunda ronda, paso 6)

**Commit:** `721802b` (los cambios de `oauth-buttons` van con el commit de la migración)

**Qué y por qué:** cerrar las observaciones menores de la segunda crítica. Unas incumplían `CLAUDE.md` (brillo decorativo, franja lateral de 2px); otras pesaban más de la cuenta en la jerarquía o eran textos en inglés o en masculino.

**Cambios:**
- **Estilo:**
  - Hero de la portada: fuera el degradado rojo; queda el fondo liso y el bloque diagonal.
  - `team-detail`: el mensaje de las solicitudes pasa de `border-left: 2px` a un borde completo de 1px.
  - `oauth-buttons`: Discord deja de ser un botón relleno de su color de marca. Los dos proveedores son botones secundarios iguales y solo el icono de Discord lleva su color; así el CTA rojo "Iniciar sesión" es lo que más pesa. El foco usa `$color-focus` y el error `$color-danger-text`.
  - Detalle LFG: el badge de tamaño (Dúo/Trío) pasa del morado de equipos a un badge neutro nuevo, `.c-badge--neutral`; el `--team` local desaparece.
- **Textos:**
  - Login: "Bienvenido de vuelta a PremadeGG" pasa a "Entra en tu cuenta de PremadeGG" (sin género).
  - `TEAM_SIZE_LABELS`: "Dúo" y "Trío" con tilde. Afecta a pestañas, chips, títulos sugeridos y badges. En la portada, "Dúo, trío o 5-stack".
  - Perfil: "Posts LFG" pasa a "Grupos LFG".
  - Equipos: "Remover" y "Remover coach" pasan a "Quitar" y "Quitar coach".
  - "Coach" se mantiene: es el término habitual en los esports en español y no tiene género.
  - `alt=""` en los avatares de `player-card` y de las solicitudes de equipo (antes "… avatar" y "Avatar"), porque el nombre está al lado. La inicial que sustituye al avatar lleva `aria-hidden`.
- **Estados vacíos de `/lfg`:**
  - "Llenos" y "Cerrados" explican qué se lista y ofrecen "Ver grupos abiertos" en lugar de "Crear grupo".
  - "Abiertos" con filtros activos añade "Limpiar filtros".

**Verificación:**
- Login: los dos botones de proveedor se ven iguales y el CTA rojo destaca. Icono de Discord sobre `bg-input`: 4,06:1 (gráfico, mínimo 3:1).
- `/lfg?status=closed`: el estado vacío muestra el texto nuevo y "Ver grupos abiertos" lleva a los 10 grupos abiertos.
- Pestañas "Dúo", "Trío"; badge neutro "Trío" en el detalle; "Grupos LFG (1)" en el perfil de Player1#KR1; hero sin degradado.
- Build sin errores y consola limpia.

**Pendiente:**
- El mensaje de solicitud de `team-detail` necesita sesión de capitán para verse; solo se ha comprobado compilando.
- `oauth-buttons` es un archivo nuevo de la migración: estos cambios irán con su commit.
- `login.component.html` mezcla cambios de la migración: al commitear, preparar solo la línea del subtítulo.
- Falta volver a lanzar `/impeccable critique` y compararlo con el 26/40.

---

## 2026-10-25 · Escala tipográfica y roles de color (segunda ronda, paso 5)

**Commit:** `d809070`

**Qué y por qué:** había unos 38 tamaños de letra distintos (22 solo en la portada, alguno de 9,6 a 11,5px) y 39 colores hex sueltos fuera de `_variables.scss`. Además, los Riot ID y los nombres de equipo salían en mayúsculas y se perdía cómo se escriben.

**Cambios:**
- `_variables.scss`:
  - Escala `$font-size-2xs` … `$font-size-6xl`: 12, 13, 14, 15, 16, 18, 20, 24, 28, 32, 36 y 52px. Para el hero, `$font-size-display` (72px) y `$font-size-display-lg` (96px).
  - El mínimo es 12px.
  - Roles nuevos: `$color-danger-text` (#ff6b76), `$color-warning`, `$color-info`, `$color-team` y `$color-text-bright`.
- 268 `font-size` en rem pasan al paso más cercano de la escala, en 28 SCSS (componentes, páginas, `_mixins` y `_typography`). Todo lo que bajaba de 12px sube a 12px. `ui-label` pasa de 0,78 a 0,8125rem.
- 39 hex sueltos pasan a roles: #ff6b76, #9a8cff, #2fd8b0, #f5c451, #5aa9ff, #8a96a3 y los `#fff` de hover. El fondo de `styles.scss` usa `$color-bg-dark`.
- `text-transform: none` en los nombres propios: `.c-player-card__name`, `.c-team-card__name`, `.c-profile__name`, `.c-team-detail__name` y los títulos de grupo (`.c-lfg-card__title`, `.c-detail__title`).
- `.c-detail__title`: con la escala, móvil y escritorio quedaban iguales; en escritorio sube a 28px para mantener la jerarquía.

**Verificación:**
- Portada: de 22 tamaños distintos (mínimo 10,88px) a 12 (mínimo 12px).
- A 375px, en 10 páginas (portada, listados, perfil, detalle LFG, detalle de equipo y acceso): sin scroll horizontal y ningún texto por debajo de 12px.
- "Player10#EUW", "Test Team Alpha" y "Busco trío chill" conservan sus mayúsculas y minúsculas.
- Contraste medido sobre `bg-card` (#16232f):
  - `danger-text` 5,79:1 (6,11:1 sobre el fondo de `.c-error`)
  - `team` 5,75:1
  - `warning` 9,8:1
  - `info` 6,5:1
- Build sin errores y consola limpia.

**Pendiente:**
- Quedan sin tocar los archivos nuevos de la migración (`oauth-buttons`, que tiene los colores de marca de Discord) y el `#fff` de la máscara de `gradient-border` (`_mixins.scss`), que es funcional.
- `_navbar.scss` y `_typography.scss` también tienen cambios de la migración: al commitear, preparar solo los bloques de este paso.

---

## 2026-10-25 · Lectores de pantalla y teclado (segunda ronda, paso 4)

**Commit:** `3129148`

**Qué y por qué:** al cambiar de página el foco se quedaba en el enlace pulsado, los títulos eran genéricos ("Perfil · PremadeGG"), los mini-avatares de las tarjetas LFG se anunciaban como "T", las pestañas de tamaño medían 9,6px en móvil y los errores no se anunciaban.

**Cambios:**
- `app.ts` y `app.scss`: al cambiar de ruta (no al cambiar filtros), el foco pasa al `h1` de `main` con `tabindex="-1"`. Si la página aún carga datos, espera en `#contenido` y pasa al `h1` cuando aparece, salvo que el usuario ya haya movido el foco. Sin anillo en ese `h1`, que no es un control.
- Títulos con nombre (`Title`): "Busco trío chill · PremadeGG", "Player1#KR1 · Jugadores · PremadeGG", "Test Team Alpha · Equipos · PremadeGG" (`lfg-detail`, `profile`, `team-detail`).
- `lfg-card`:
  - Los mini-avatares llevan `tabindex="-1"` y `aria-hidden="true"`; siguen siendo clicables con ratón.
  - El recuento se lee "1/5 jugadores" (texto `u-sr-only`).
- `lfg-board`:
  - Las pestañas de tamaño pasan de `<nav>` a `<div role="group" aria-label="Tamaño de grupo">`, porque filtran y no navegan.
  - `.c-tabs__size` sube a 0,75rem (12px) también en móvil.
- `role="alert"` en `.c-auth-card__error`, `.c-error`, `.c-detail__feedback--err` y `.c-modal__error` (login, registro, recuperar y nueva contraseña, portada, listados, detalle LFG, perfil y modales de equipos). Se deja fuera el aviso fijo de "Enlace inválido".

**Verificación:**
- Navegador a 375px:
  - Tarjeta → detalle, detalle → perfil y listado → equipo: el foco acaba en el `h1` con el nombre y el título de la pestaña cambia.
  - Del pie a `/lfg`: el foco va al `h1` "Grupos LFG". Al pulsar una pestaña de tamaño el foco se queda en ella.
  - Las 4 pestañas caben a 12px (86px cada una, sin desbordar). Contraste del texto de tamaño: 5,03:1.
  - Avatares con `tabIndex` -1 y `aria-hidden`.
- Build sin errores y consola limpia.

**Pendiente:** los `role="alert"` no se han visto disparar: los errores necesitan forzar un fallo del servidor o iniciar sesión.

---

## 2026-10-25 · Móvil: filtros plegables y cabecera compacta (segunda ronda, paso 3)

**Commit:** `8195eee` (solo frontend; las migraciones SQL van con el commit de la migración a Supabase)

**Qué y por qué:** a 375px los filtros y la cabecera ocupaban casi toda la primera pantalla: la primera tarjeta de `/players` empezaba en y≈712 y el panel de filtros de `/lfg` terminaba en y=673.

**Cambios:**
- `scss/components/_page.scss`, por debajo de `sm` (576px):
  - `.c-page-header`: título y acción ("Crear grupo", "Crear equipo") en la misma fila; se oculta `__desc`.
  - `.c-filters`: el contenido va en `__body` y se pliega. El pie (recuento) pasa arriba con el botón `__toggle` "Filtros (n)", con `aria-expanded` y `aria-controls`.
  - Plegado se oculta "Limpiar filtros" (el botón ya dice cuántos hay); abierto baja a su propia línea.
  - `.c-filters .c-chips`: una sola fila con scroll horizontal que llega al borde del panel, con 4px de relleno vertical para no recortar el anillo de foco. Los chips de la portada no cambian.
- `lfg-board`, `players` y `teams`: `<div class="c-filters__body">` alrededor de las filas, botón en el pie y propiedad `filtersOpen`.
- En escritorio no cambia nada: el botón no se muestra y el cuerpo siempre está abierto.

**Verificación:**
- Navegador a 375px, sin scroll horizontal:
  - `/players`: la primera tarjeta empieza en y=252 (antes ≈712); el panel plegado mide 71px. Abierto, los roles van en una fila con scroll.
  - `/lfg?rank=Silver&karma=3`: "Filtros (2)" y la primera tarjeta en y=305 (antes el panel acababa en y=673).
  - `/teams?region=eu&recruiting=1`: "Filtros (2)" en la misma fila que el recuento.
- A 1024px el panel se ve como antes, con la descripción de la cabecera.
- Build sin errores y consola limpia.
- Para probar `/lfg` se reinsertaron en la base local los 10 grupos del seed: el cron `delete … where expires_at < now()` los había borrado al caducar (24 h).

**Pendiente:** el panel se pliega de nuevo al cambiar de página; no se guarda el estado.

---

## 2026-10-25 · Documento de traspaso

**Commit:** no se commitea (documento de trabajo local)

**Qué y por qué:** pasar la segunda ronda de la revisión de diseño a otro agente.

**Cambios:**
- `TRASPASO.md` (nuevo) recoge:
  - El estado de git y cómo no mezclar la migración a Supabase.
  - El trabajo sin commitear de los pasos 1 y 2.
  - Los pasos 3 a 6 pendientes.
  - Cómo verificar y las trampas conocidas (CRLF, archivos mezclados, Docker).

---

## 2026-10-25 · Karma donde se decide (segunda ronda, paso 2)

**Commit:** `8195eee` (solo frontend; las migraciones SQL van con el commit de la migración a Supabase)

**Qué y por qué:** el karma no aparecía en los momentos de decidir. Faltaba en el detalle LFG, el tablero no filtraba por él y en la tarjeta LFG iba en el pie. Además, el rango del creador salía junto a "Mín. Oro" y no se sabía de quién era cada dato. Se pidió karma y rango al mismo nivel.

**Cambios:**
- `supabase/migrations/20261025000002_lfg_filters.sql` (nueva): `get_lfg_posts` gana dos filtros, con el mismo orden y cursor.
  - `p_my_rank`: grupos sin rango mínimo o con un mínimo igual o inferior a ese rango (el enum está ordenado).
  - `p_min_author_karma`: karma mínimo del creador.
  - Se mantiene `p_min_rank` (igualdad) por compatibilidad.
- Tablero `/lfg`:
  - Filtros "Tu rango" (select) y "Karma del creador" (Cualquiera / 3+ / 4+ / 4,5+), sincronizados con la URL (`?rank=` y `?karma=`).
  - "Limpiar filtros (n)".
- `lfg-card`:
  - La fila "Creador" muestra rango, karma (sm) y región juntos.
  - Los requisitos van aparte: "Exige Bronce o más · karma 3+".
  - El karma sale del pie.
  - Nuevo `@Input() showStatus`: el badge "Abierto" se oculta cuando el contexto ya lo dice (filtro "Abiertos" y portada).
- `player-card`: rango y karma en la misma fila (`__standing`). El karma grande de la derecha desaparece.
- `lfg-detail`:
  - Rango y karma del creador juntos en la cabecera.
  - Cada miembro aceptado muestra su karma.
  - Fuera el bloque "Rango" suelto, que no decía de quién era.
- `karma-badge`: en tamaño sm, una cuenta sin valoraciones muestra "Nuevo" (antes un guion).
- `/players`: "4.5+" pasa a "4,5+".

**Verificación:**
- Migración aplicada y `npm run db:test` en verde (16/16).
- RPC: con "Tu rango Plata" salen 5 de 10 grupos (los que exigen Hierro, Bronce o Plata); con karma ≥ 4, 5.
- Navegador:
  - `/lfg?rank=Silver&karma=3` recupera los filtros de la URL, muestra 4 grupos, "Limpiar filtros (2)" y ningún badge "Abierto".
  - Detalle: "Radiante · Karma 4,5 · 2 valoraciones" en el creador y karma en los miembros.
  - En `/players`, rango y karma en la misma fila.
  - Sin desbordamiento a 375px.
- Build sin errores.

**Pendiente:** en móvil el panel de filtros de `/lfg` es más alto (termina en y=673); los filtros plegables del paso 3 lo resuelven.

---

## 2026-10-25 · Karma con pruebas (segunda ronda, paso 1)

**Commit:** `8195eee` (solo frontend; las migraciones SQL van con el commit de la migración a Supabase)

**Qué y por qué:** la segunda crítica (26/40) detectó que el karma no demostraba nada. Todas las cuentas empiezan con 5,0, así que "Top jugadores" eran en realidad jugadores sin valorar, y las valoraciones usaban otro lenguaje visual (estrellas).

**Cambios:**
- `supabase/migrations/20261025000001_review_count.sql` (nueva):
  - Columna `profiles.review_count`, rellenada con las valoraciones existentes.
  - `recalculate_karma()` mantiene karma y recuento juntos.
  - `user_json` expone `reviewCount`.
  - `get_users` gana el filtro opcional `p_min_reviews` (mismo orden y cursor).
  - Es una migración aparte para aplicarla con `migration up` sin borrar la base local.
- `karma-badge`:
  - Nuevo `@Input() count`.
  - Con 0 valoraciones muestra "Nuevo" / "Sin valoraciones": sin número, segmentos vacíos y color neutro.
  - Con alguna valoración añade "N valoraciones" en los tamaños md y lg.
  - El `aria-label` incluye el recuento.
  - Los segmentos vacíos llevan un contorno de 1px en `$color-text-subtle` (antes 1,4:1).
- `[count]` se pasa en la tarjeta de jugador, el perfil, la tarjeta LFG y los miembros del detalle LFG. `User.reviewCount` es opcional en el modelo.
- `api.service`: `getUsers({ minReviews })`. Solo envía `p_min_reviews` si se usa.
- Portada:
  - "Top jugadores" pide solo jugadores con al menos una valoración y desempata por número de valoraciones.
  - El total del hero sale de otra petición.
  - Textos más claros: "Tus compañeros te puntúan de 1 a 5 y tu karma es la media…", "Mejor karma con al menos una valoración".
  - Nuevo estado vacío para cuando nadie tiene valoraciones.
- Perfil:
  - Las estrellas pasan a segmentos (`.c-rating`) con los colores del karma y `aria-label` "Puntuación N de 5".
  - El formulario usa 5 botones numerados (`.c-rating-input`) con `aria-pressed` y 44px en táctil.
  - "Eliminar mi review" pasa a "Eliminar mi valoración".

**Verificación:**
- Migración aplicada con `npx supabase migration up`.
- `npm run db:test`: 16/16 en verde.
- `review_count` cuadra con las 50 valoraciones: 0 descuadres en 23 jugadores, 19 con alguna valoración.
- Trigger probado en una transacción con rollback: karma 5,0 y 0 valoraciones → 2,0 y 1 tras insertar una de 2 → 5,0 y 0 tras borrarla.
- Navegador:
  - "Top jugadores" muestra solo jugadores valorados, con "1 valoración" / "3 valoraciones"; el hero sigue en 23 jugadores.
  - En `/players` las cuentas sin valoraciones salen como "Nuevo" con segmentos huecos.
  - El perfil muestra las valoraciones como segmentos con `aria-label` "Puntuación N de 5".
- Build sin errores.

**Pendiente:** el selector de puntuación del formulario necesita sesión iniciada; solo está comprobado compilando.

---

## 2026-10-24 · Repaso final (paso 7 de la revisión de diseño)

**Commit:** `bdaa01c`

**Qué y por qué:** cerrar las observaciones menores de la revisión de diseño.

**Cambios:**
- **Fuentes:** el `@import` de Google Fonts sale de `_typography.scss` (bloqueaba el render) y pasa a `<link>` con `preconnect` en `index.html`.
- **Títulos de página:**
  - Cada ruta tiene el suyo en `app.routes.ts` ("Grupos LFG · PremadeGG", "Perfil · PremadeGG"…).
  - El título por defecto pasa a "PremadeGG · Grupos de Valorant con reputación".
- **Etiquetas sobre los títulos:**
  - Fuera las que solo repetían el título: "Busca grupo", "Comunidad", "Competitivo", "En directo" y "Fichajes".
  - "Mejor karma" pasa a descripción bajo "Top jugadores" ("Ordenados por karma").
  - Se mantiene la del hero, que da contexto ("Valorant · Busca grupo" / "Hola, …").
- **`transition: all`:** se sustituye por las propiedades concretas en los inputs de las páginas de acceso, perfil, editar perfil, team-detail, `.c-badge` y las líneas del menú.
- **Tarjetas LFG llenas o cerradas:**
  - Dejan de usar `opacity`, que bajaba el contraste de todo el texto.
  - La cerrada usa un fondo más apagado y el título atenuado.
- **Badge de región en `lfg-detail`:** fuera su versión morada local; usa el badge neutro del sistema.
- **Registro y onboarding:** los `style="flex: 2"` en línea pasan al modificador `.c-auth-card__field--wide`.
- **Footer:** "Conecta. Juega. Gana." pasa a "Grupos de Valorant con reputación real.".

**Verificación:**
- Navegador: `document.title` cambia por ruta.
- `document.fonts.check` confirma que Anton y Barlow Condensed cargan desde el `<link>`.
- Solo queda la etiqueta del hero.
- Sin errores en consola.
- Detector: solo falsos positivos.
- Build sin errores.

**Pendiente:**
- No hay grupos cerrados en los datos de prueba, así que el nuevo estilo de tarjeta cerrada no se ha visto en pantalla.
- El estado vacío del filtro "Cerrados" invita a crear un grupo, cosa que no encaja con ese filtro.

---

## 2026-10-24 · Textos e idioma (paso 6 de la revisión de diseño)

**Commit:** `2fd7f48`

**Qué y por qué:** la UI mezclaba inglés y español: rangos ("Platinum"), roles ("Duelist"), horarios ("Evenings"), meses ("October 2026"), "Reviews", "Lv.", "LFT", "Looking for group"… y un texto de desarrollo en un estado vacío.

**Cambios:**
- `shared/pipes/label.pipe.ts` (nuevo): el pipe `label` traduce rango, rol y horario solo al mostrarlos. Los valores de la base de datos y de los filtros siguen en inglés, así que el backend no cambia.
  - Ejemplos: "Gold 2" → "Oro 2"; "Duelist" → "Duelista"; "Late Night" → "Noches".
  - Los valores desconocidos se muestran tal cual.
- Se aplica en: `rank-badge`, tarjetas de jugador y LFG, perfil, editar perfil, registro, onboarding, team-detail, `user-picker` y los selectores y chips de filtro de portada, LFG, jugadores y equipos.
- `app.config.ts`: `LOCALE_ID 'es'` con `registerLocaleData`. Las fechas salen en español ("octubre 2026") y los decimales con coma (karma "4,7").
- Textos:
  - "Reviews" pasa a "Valoraciones" en el título, los botones, los avisos y los mensajes de éxito y error.
  - "Lv." pasa a "Nv." y "Min:" a "Mín.".
  - El badge "LFT" pasa a "Busca equipo", en la tarjeta y en el perfil.
  - "Looking For Team (LFT)" pasa a "Busco equipo" en editar perfil.
  - El eyebrow "Looking for group" pasa a "Busca grupo".
  - El estado vacío de jugadores ya no dice "ejecuta el seed…".

**Verificación:**
- Navegador: chips "Duelista, Controlador, Iniciador, Centinela, Flex"; opciones de rango "Hierro…" con `value` en inglés; rango "Platino"/"Radiante"; "Busca equipo"; "Nv. 80".
- Perfil: "Miembro desde octubre 2026", "Valoraciones (1)", karma "2,0" con `aria-label` "Karma 2,0 de 5".
- Build sin errores.

**Pendiente:** los nombres de los agentes y "Duo/Trio/5-Stack" se dejan como en el juego.

---

## 2026-10-24 · Invitados y primer uso (paso 5 de la revisión de diseño)

**Commit:** `7ad796d`

**Qué y por qué:** quien entraba sin cuenta se encontraba con varios tropiezos:
- El detalle de un grupo LFG era un callejón sin salida, sin ningún botón.
- Las páginas nuevas se abrían con el scroll de la anterior.
- "Cómo funciona" estaba al final de la portada.
- El registro pedía 8 campos.

**Cambios:**
- `lfg-detail`: bloque para invitados cuando el grupo está abierto.
  - Explica que hace falta una cuenta y el karma mínimo del grupo, y que todas las cuentas empiezan con 5.
  - Botones "Inicia sesión para unirte" (principal) y "Crear cuenta", los dos con `returnUrl` al mismo grupo.
- `app.ts`: al cambiar de ruta se vuelve arriba al instante. Solo si cambia la ruta: los filtros cambian los query params y no mueven el scroll.
  - Se descartó `withInMemoryScrolling`, porque también subía la página con cada clic en un filtro.
- `home`:
  - "Cómo funciona" pasa justo detrás del hero, con un título visible.
  - Su botón "Crear cuenta gratis" pasa a secundario, para no competir con "Buscar grupos".
- `register`:
  - Fuera el campo "Horario de juego": por defecto es "Flexible" y se cambia en el perfil.
  - Se mantiene "Rol principal": no se puede editar después (el RPC `update_profile` no acepta `role`).
  - Tras registrarse se respeta `returnUrl` (solo rutas internas, contra redirecciones abiertas), también cuando termina en `/onboarding`.
- `login` ↔ `register`: los enlaces entre ambas páginas conservan `returnUrl` (`queryParamsHandling="preserve"`).

**Verificación:**
- Navegador: un invitado en `/lfg/:id` ve el bloque y los enlaces llevan a `/login?returnUrl=%2Flfg%2F…` y `/register?returnUrl=…`.
- Scroll medido: al abrir un perfil desde y=400 se pasa a y=0; un filtro de jugadores mantiene y=400.
- Portada: "Cómo funciona" está a 683px (antes, unos 1900).
- Registro: 7 campos y el enlace a login conserva `returnUrl`.
- Build sin errores.

**Pendiente:** no se ha probado un registro real de principio a fin (crea una cuenta en Supabase local); se ha revisado el código y la compilación.

---

## 2026-10-24 · Accesibilidad (paso 4 de la revisión de diseño)

**Commit:** `e48f476`

**Qué y por qué:** las tarjetas no se podían abrir con el teclado y no había forma de saltarse el navbar. Además, nada respetaba `prefers-reduced-motion`, los filtros no anunciaban su estado y los menús y modales no se cerraban con Esc.

**Cambios:**
- Tarjetas LFG, de jugador y de equipo:
  - El `routerLink` sale del `<article>` y pasa a un `<a class="c-card__link">` en el título. Su `::after` cubre toda la tarjeta (`_cards.scss`).
  - Ahora funcionan Enter, el clic central y "abrir en pestaña nueva".
  - La tarjeta muestra el anillo de foco cuando su enlace lo recibe.
  - Los enlaces y botones internos quedan por encima.
- `app.html` / `app.ts`: enlace "Saltar al contenido", visible solo con foco. Mueve el foco con JS porque `<base href>` haría que `#contenido` navegase a la portada.
- `_reset.scss`:
  - `prefers-reduced-motion: reduce` desactiva animaciones, transiciones y el scroll suave.
  - Nueva utilidad `.u-sr-only`.
- `aria-pressed` en todos los chips, segmentos y pestañas de filtro (portada, LFG, jugadores, equipos). El buscador de la portada deja de usar `role="tab"` sin paneles.
- Navbar:
  - Esc cierra el menú de usuario o el cajón móvil y devuelve el foco a su botón.
  - La etiqueta del botón alterna entre "Abrir menú" y "Cerrar menú".
- `shared/dialog/dialog.directive.ts` (nuevo, `appDialog`): al abrir un modal mete el foco dentro y lo atrapa con Tab. Esc lo cierra y, al cerrarse, el foco vuelve a donde estaba.
  - Se aplica a los modales de crear grupo, crear equipo, unirse a un equipo y eliminar equipo.
  - Los dos de team-detail ganan `role="dialog"` / `alertdialog` y `aria-modal`.
- `h2` solo para lectores de pantalla en las listas de LFG, jugadores y equipos, para no saltar del h1 al h3.
- Fuera las curvas con rebote: `$transition-spring` y el modal de team-detail usan `$ease-out-expo`.
- El título "Eliminar equipo" deja el `style` en línea y usa `.c-modal__title--danger`.

**Verificación:**
- Navegador, con el teclado:
  - El primer Tab muestra "Saltar al contenido". Enter lo activa sin cambiar de ruta y el siguiente Tab cae en "Crear grupo".
  - Tab llega al enlace de la tarjeta, la tarjeta muestra el anillo y Enter abre `/lfg/:id`.
  - Con `elementFromPoint` se comprobó que un clic en zonas vacías de la tarjeta va al enlace principal, y que el creador y los avatares siguen siendo enlaces propios.
  - Esc en el cajón móvil lo cierra y devuelve el foco.
- Detector: solo quedan falsos positivos (los `[src]` de Angular y la animación de "escribiendo…").
- Build sin errores.

**Pendiente:** los modales y el menú de usuario necesitan sesión iniciada; están comprobados compilando, no en pantalla. Tampoco se ha probado con un lector de pantalla real (NVDA o VoiceOver).

---

## 2026-10-24 · Móvil y tablet (paso 3 de la revisión de diseño)

**Commit:** `e48f476`

**Qué y por qué:** a 375px la página se desbordaba y se recortaba por la derecha. Además, la pestaña 5-STACK quedaba oculta, el CTA de la portada salía de la pantalla y había 29 áreas táctiles por debajo de 44px.

**Cambios:**
- `scss/global/_grid.scss`: las columnas usan `minmax(0, 1fr)`, así que un título largo ya no ensancha la columna (era la causa del desbordamiento). El margen lateral mínimo pasa de 8px a 16px.
- `scss/utilities/_mixins.scss`: nuevos mixins `touch` (`@media (pointer: coarse)`) y `touch-hit` (amplía la zona pulsable de un enlace sin mover el layout).
- En pantallas táctiles (`pointer: coarse`), 44px como mínimo en:
  - botones, chips y segmentos;
  - el botón de menú (antes 28×28) y el logo;
  - el botón de mensaje de la tarjeta de jugador;
  - los enlaces "por X" de las tarjetas, los del footer y "o publica tu propio grupo".
- En escritorio no cambia nada.
- `lfg-board`: por debajo de 576px las 4 pestañas (Todos/Duo/Trio/5-Stack) van en una rejilla de 4 columnas y siempre se ven.
- `home`:
  - En móvil, las tres cifras del hero van en una fila y los chips de tamaño en una rejilla de 4.
  - El hero tiene menos padding.
  - El botón "Buscar grupos" pasa de y=831 (fuera de pantalla) a y=706 en 375×812.
- `_navbar.scss`: entre 768 y 1023px los enlaces no se parten ("GRUPOS LFG" ya no salta de línea) y tienen menos aire.

**Verificación:**
- Navegador a 375×812 (móvil emulado con `pointer: coarse`): sin desbordamiento horizontal en `/`, `/lfg`, `/players`, `/teams`, `/login`, `/register` ni un perfil.
- Áreas táctiles medidas con JavaScript.
- Navbar comprobado a 800px.
- Escritorio a 1280px sin cambios (chips 35px, botones 33px).
- Build sin errores.

**Pendiente:**
- Los mini-avatares de 28px de la tarjeta LFG siguen por debajo de 44px. Se solapan entre sí y la tarjeta entera ya es pulsable.
- Falta probar en un móvil real (iOS/Android): esto es emulación de Chromium.

---

## 2026-10-24 · Reglas para Claude y registro de cambios

**Commit:** el mismo que añade este archivo.

**Qué y por qué:** dejar por escrito las convenciones del proyecto y obligar a documentar cada cambio en un solo sitio.

**Cambios:**
- `CLAUDE.md`: contexto del proyecto, la regla de mantener este registro, los roles de color y las normas de contraste, y la forma de trabajar (CRLF, commits limpios).
- `CAMBIOS.md`: este archivo, con las entradas del rediseño de color e identidad.

---

## 2026-10-24 · Identidad visual: karma y rangos (paso 2 de la revisión de diseño)

**Commit:** `ffdfd2c`

**Qué y por qué:** la revisión de diseño concluyó que la web parecía un kit genérico de Valorant y que el karma, que es la razón de ser del producto, era lo menos visible de cada tarjeta. Se convierte el karma en la firma visual de PremadeGG.

**Cambios:**
- `shared/karma-badge`: nuevo medidor con la etiqueta "KARMA", el valor en Anton y 5 segmentos inclinados que se rellenan en proporción (escala 0–5).
  - Colores por nivel: cian ≥3,5, oro ≥2,5 y rojo por debajo.
  - Tamaños `sm`, `md` y `lg`.
  - Lleva `aria-label` ("Karma 4,6 de 5") y un tooltip explicativo.
- `shared/rank-badge`: un color por tier (`$rank-colors`, de Hierro a Radiante, todos ≥4,4:1) con un rombo. Los valores desconocidos se muestran como "unranked".
- Tarjeta de jugador:
  - El karma pasa arriba a la derecha.
  - Rol, región y nivel quedan en una sola línea de datos.
  - Solo "LFT" se mantiene como etiqueta, ahora en cian.
- Tarjeta LFG: muestra el karma del creador en el pie.
- Perfil:
  - El karma va en un bloque grande aparte.
  - Los agentes favoritos muestran su retrato (`services/agent-icons.service.ts`, desde valorant-api.com, con caché en localStorage y vuelta al texto si falla).
- Las etiquetas de rol y región pasan a ser neutras en toda la app.

**Verificación:**
- Navegador: `/players`, `/lfg` y un perfil con karma 2.0.
- Los niveles oro y rojo y el relleno parcial se comprobaron con datos reales y simulados en el DOM.
- Build sin errores.

**Pendiente:** los nombres de rango y rol siguen en inglés (se traducen en el paso de textos).

---

## 2026-10-24 · Color y contraste (paso 1 de la revisión de diseño)

**Commit:** `ffdfd2c`

**Qué y por qué:**
- La revisión con `/impeccable critique` dio 24/40.
- El rojo `#ff4655` significaba marca, CTA, seleccionado, abierto, foco y error a la vez.
- El texto blanco sobre rojo (3,4:1) y `$color-text-subtle` (2,6–3,1:1) no pasaban AA.

**Cambios:**
- `_variables.scss`: roles semánticos `$color-brand`, `$color-on-brand`, `$color-selected`, `$color-on-selected`, `$color-focus`, `$color-positive`, `$color-danger` y `$color-hover-border`.
- Rojo reservado para el logo, el CTA principal, los errores, el peligro y los contadores de avisos.
- Botón primario con texto navy: 5,29:1.
- Selección (chips, segmentos, pestañas, enlace activo del navbar) y foco en hueso `#ece8e1`: 14,5:1.
- Estado "abierto" y barras de progreso en cian.
- `$color-text-subtle` de `#56646f` a `#7d8a96` (4,5–5,3:1 sobre los fondos oscuros).
- Fuera los elementos decorativos en rojo:
  - la franja bajo los títulos y el borde izquierdo de los filtros;
  - la barra superior de login, registro, recuperar contraseña y modales;
  - las franjas laterales de mensajes y notificaciones;
  - el brillo rojo al pasar el ratón por las tarjetas;
  - el "GG" con degradado;
  - los avatares de inicial en rojo.
- Tarjetas de auth con esquinas cortadas, como el resto del sistema.
- En el navbar, "Registrarse" y "Crear grupo" pasan a botón secundario para no competir con el CTA de cada página.
- La franja roja final de la portada pasa a ser neutra con un botón primario dentro.

**Verificación:**
- Contrastes medidos en el navegador con JavaScript.
- Foco visible comprobado con el teclado.
- Detector de impeccable: de 24 a 18 hallazgos (los restantes son falsos positivos o animaciones).
- Build sin errores.

**Pendiente:** mensajes, editar perfil y los modales solo se comprobaron compilando, porque necesitan sesión iniciada.
