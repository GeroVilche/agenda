// Conexión con Supabase. La "publishable key" es pública a propósito:
// los datos están protegidos por login + Row Level Security en la base.
window.AGENDA_CONFIG = {
  supabaseUrl: 'https://lzdczbqgmxcxdykwlpak.supabase.co',
  supabaseKey: 'sb_publishable_7Xt_46jmtAsW7QWpwsAkEA_cRTQzKXh',
  diasAtras: 15,     // historial que se conserva (la base borra lo más viejo cada noche)
  diasAdelante: 30   // hasta cuántos días para adelante se puede anotar
};
