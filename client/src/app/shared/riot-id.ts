/**
 * Formato del Riot ID, igual que en la RPC declare_riot_account: se avisa antes de crear la cuenta.
 * Devuelve el mensaje de error o una cadena vacía si es válido.
 */
export function riotIdError(gameName: string, tagLine: string): string {
  const name = gameName.trim();
  const tag = tagLine.trim();
  if (!name || !tag) return 'Introduce tu nombre de juego y tag';
  if (name.length < 3 || name.length > 16 || !/^[\p{L}\p{N}\p{M} ._'-]+$/u.test(name)) {
    return 'Escribe tu nombre de juego tal como sale en Valorant, sin el tag (de 3 a 16 caracteres).';
  }
  if (!/^[\p{L}\p{N}]{3,5}$/u.test(tag)) {
    return 'El tag tiene de 3 a 5 letras o números, sin la almohadilla (por ejemplo, EUW).';
  }
  return '';
}
