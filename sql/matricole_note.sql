-- Elenco delle matricole già note (solo i codici, nessun altro dato): lavorazioni Reggiano/Padano + lotti già registrati.
-- Serve al Carico merce di Stagionatura per avvisare (senza bloccare) quando la matricola è nuova.
create or replace function public.lotti_matricole_note()
returns text[] language plpgsql stable security definer set search_path = public as $$
begin
  if public.lotti_ruolo() is null then raise exception 'Accesso non consentito.'; end if;
  return coalesce((
    select array_agg(distinct m) from (
      select upper(regexp_replace(e->>'matr','\s','','g')) m from public.dp_lavaggi, jsonb_array_elements(dati) e
      union select upper(regexp_replace(e->>'matr','\s','','g')) from public.dp_giornate, jsonb_array_elements(dati) e
      union select upper(regexp_replace(matricola,'\s','','g')) from public.lotti where eliminato_il is null
    ) x where m is not null and m <> ''
  ), '{}');
end $$;
grant execute on function public.lotti_matricole_note() to authenticated;
