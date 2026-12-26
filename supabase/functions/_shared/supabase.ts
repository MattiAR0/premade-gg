// Cliente admin (service role) y verificación del usuario que llama.
import { createClient, type SupabaseClient } from 'npm:@supabase/supabase-js@2.118.0';
import { HttpError } from './http.ts';

export const admin: SupabaseClient = createClient(
  Deno.env.get('SUPABASE_URL')!,
  Deno.env.get('SUPABASE_SERVICE_ROLE_KEY')!,
  { auth: { persistSession: false, autoRefreshToken: false } },
);

/** Devuelve el usuario autenticado a partir del header Authorization: Bearer <jwt>. */
export const requireUser = async (req: Request) => {
  const token = req.headers.get('Authorization')?.replace(/^Bearer\s+/i, '');
  if (!token) throw new HttpError(401, 'Debes iniciar sesión');
  const { data, error } = await admin.auth.getUser(token);
  if (error || !data.user) throw new HttpError(401, 'Sesión inválida o expirada');
  return data.user;
};

/**
 * Límite de frecuencia con la RPC rl_check (solo service_role). Se pasa del límite → 429.
 * Ver 20261105000003_anti_abuso_karma.sql.
 */
export const rateLimit = async (key: string, action: string, limit: number, windowSecs: number) => {
  const { error } = await admin.rpc('rl_check', {
    p_key: key, p_action: action, p_limit: limit, p_secs: windowSecs,
  });
  if (!error) return;
  if (error.code === 'PT429') {
    throw new HttpError(429, 'Has hecho demasiados intentos. Espera unos minutos y vuelve a probar.');
  }
  throw error;
};
