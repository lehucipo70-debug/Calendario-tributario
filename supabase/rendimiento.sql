-- ═══════════════════════════════════════════════════════════════════
-- RENDIMIENTO: sincronización incremental de la página
-- Ejecutar en Supabase → SQL Editor (se puede volver a ejecutar sin problema).
--
-- La página pregunta cada minuto "¿cambió algo?" (cuántas filas hay y la última
-- modificación) y solo baja las filas con updated_at más reciente. Este archivo:
--   · crea los índices para que esas consultas sean instantáneas;
--   · garantiza que tareas.updated_at se actualice en cada cambio (clientes ya
--     lo hace con su trigger clientes_versionar).
-- La página funciona sin esto, pero con él detecta antes los cambios de otros.
-- ═══════════════════════════════════════════════════════════════════

alter table public.tareas add column if not exists updated_at timestamptz not null default now();

create index if not exists tareas_updated_at_idx on public.tareas (updated_at desc);
create index if not exists clientes_updated_at_idx on public.clientes (updated_at desc);

create or replace function public.tareas_tocar_updated_at()
returns trigger
language plpgsql
as $$
begin
  new.updated_at := now();
  return new;
end;
$$;

drop trigger if exists tareas_tocar_updated_at on public.tareas;
create trigger tareas_tocar_updated_at
  before update on public.tareas
  for each row execute function public.tareas_tocar_updated_at();
