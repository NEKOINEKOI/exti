grant select on public.ex_result_counts to anon;
grant select on public.ex_decision_counts to anon;

revoke insert, update, delete on public.ex_result_counts from anon;
revoke insert, update, delete on public.ex_decision_counts from anon;

create or replace function public.increment_ex_result(p_type_id text)
returns void
language plpgsql
security definer
set search_path = public
as $$
begin
  if p_type_id not in (
    'TMG','RSG','CGB','HPP',
    'XPC','XCZ','WDH','KXQ',
    'XJY','BYG','CDD','GCS',
    'ZSR','QWB','HDG','DGP','BQG','YHG'
  ) then
    raise exception 'Invalid EXTI result type';
  end if;

  insert into public.ex_result_counts (type_id, count, updated_at)
  values (p_type_id, 1, now())
  on conflict (type_id)
  do update set
    count = public.ex_result_counts.count + 1,
    updated_at = now();
end;
$$;

create or replace function public.increment_ex_decision(p_decision_id text)
returns void
language plpgsql
security definer
set search_path = public
as $$
begin
  if p_decision_id not in (
    'recycle',
    'retry',
    'coin_recycle',
    'coin_retry',
    'coin_blocked'
  ) then
    raise exception 'Invalid EXTI decision type';
  end if;

  insert into public.ex_decision_counts (decision_id, count, updated_at)
  values (p_decision_id, 1, now())
  on conflict (decision_id)
  do update set
    count = public.ex_decision_counts.count + 1,
    updated_at = now();
end;
$$;

grant execute on function public.increment_ex_result(text) to anon;
grant execute on function public.increment_ex_decision(text) to anon;
