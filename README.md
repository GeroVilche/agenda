# Mi agenda

Agenda personal instalable (PWA) en celular y compu. Los datos viven en Supabase.

- `index.html`: la app (diseño original + login + guardado en Supabase).
- `config.js`: URL y publishable key de Supabase, y los límites (15 días atrás / 30 adelante).
- `sw.js` y `manifest.webmanifest`: lo que permite instalarla y abrirla sin señal.
- `supabase/01_setup.sql`: tablas, seguridad (RLS), tiempo real y la limpieza diaria.
- `supabase/02_importar_datos.sql`: los datos de la agenda vieja.

Publicada en Render (sitio estático): https://agenda-boie.onrender.com — cada `git push` a `main` actualiza la app.
Los backups diarios están en el repo privado `agenda-backups`.
