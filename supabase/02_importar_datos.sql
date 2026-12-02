-- Importa los datos exportados de la agenda vieja (datos-agenda.json).
-- Correr DESPUÉS de crear el usuario de ella. Se puede correr varias veces sin duplicar.
insert into public.items (id, user_id, date, time, text, cat, kind, done, created)
select v.id, u.id, v.date::date, v.time, v.text, v.cat, v.kind, v.done, v.created
from (values
  ('mx4lff877t3c7', '2026-12-01', '08:00', 'Subir historia', 'thai', 'tarea', true, 1796123283415),
  ('mx4lga6fyyq2i', '2026-12-01', '08:10', 'Subir historia Verde Bonito y hacer la de las semanas dejandola en borradores', 'verde', 'tarea', true, 1796123323527),
  ('mx4li1de5h4kj', '2026-12-01', '08:20', 'Subir historia Esencia Nuesta', 'esencia', 'tarea', true, 1796123405427),
  ('mx4liiu60xidt', '2026-12-01', '08:30', 'Hacer metricas Esencia', 'esencia', 'tarea', true, 1796123428062),
  ('mx4liyjbw7dm0', '2026-12-01', '10:30', 'Hacer planificacion', 'esencia', 'tarea', true, 1796123448407),
  ('mx516encpbglh', '2026-12-01', '15:00', 'Editar reel de MMA', 'prometeo', 'tarea', true, 1796149736616),
  ('mx516y8oftnuc', '2026-12-01', '12:00', 'Reporte de Metricas', 'prometeo', 'tarea', true, 1796149762008),
  ('mx517nrcmf7h7', '2026-12-02', '15:30', 'Planificación de Verde Bonito', 'verde', 'tarea', false, 1796149795080),
  ('mx6068l22us9d', '2026-12-02', '08:00', 'Subir historias PROMETEO MMA', 'prometeo', 'tarea', true, 1796208515319),
  ('mx60a1loze9ui', '2026-12-02', '08:20', 'Editar reel "La silla" y programarlo para 21hs', 'esencia', 'tarea', true, 1796208692892),
  ('mx60b1d08bayo', '2026-12-02', '08:50', 'Hacer portada Reel', 'esencia', 'tarea', true, 1796208739236),
  ('mx60g7w4fsdq5', '2026-12-02', '09:00', 'Subir historias', 'verde', 'tarea', false, 1796208980980),
  ('mx67evrfd6uqp', '2026-12-02', '08:11', 'Editar reel lo que se ve vs lo que se escuha y programarlo para', 'thai', 'tarea', true, 1796220675915),
  ('mx67fff7jlspc', '2026-12-02', '', 'Reunion  con Diego tatuador', 'otro', 'evento', false, 1796220701395),
  ('mx67futf60xye', '2026-12-02', '13:11', 'Reunion con Migue', 'thai', 'evento', false, 1796220721347)
) as v(id, date, time, text, cat, kind, done, created)
cross join (select id from auth.users order by created_at limit 1) u
on conflict (id) do update set date = excluded.date, time = excluded.time, text = excluded.text,
  cat = excluded.cat, kind = excluded.kind, done = excluded.done;
