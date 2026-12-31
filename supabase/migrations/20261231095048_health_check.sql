create function public.health()
returns text
language sql
stable
as $$ select 'ok'::text $$;

grant execute on function public.health() to anon, authenticated;