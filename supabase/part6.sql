-- Apply only after approval. A fixed hourly per-user quota shared across function instances.
create table public.ai_usage_windows (
 user_id uuid not null references auth.users(id) on delete cascade,
 window_start timestamptz not null,
 request_count integer not null check (request_count between 1 and 20),
 primary key (user_id, window_start)
);
alter table public.ai_usage_windows enable row level security;
revoke all on public.ai_usage_windows from public, anon, authenticated;
create function public.consume_ai_quota() returns boolean language plpgsql security definer set search_path=public as $$
declare actor uuid:=auth.uid(); bucket timestamptz:=date_trunc('hour',now() at time zone 'UTC') at time zone 'UTC'; accepted integer;
begin
 if actor is null then raise exception 'Authentication required'; end if;
 insert into public.ai_usage_windows(user_id,window_start,request_count) values(actor,bucket,1)
 on conflict(user_id,window_start) do update set request_count=public.ai_usage_windows.request_count+1
 where public.ai_usage_windows.request_count<20 returning request_count into accepted;
 return accepted is not null;
end $$;
revoke all on function public.consume_ai_quota() from public,anon;
grant execute on function public.consume_ai_quota() to authenticated;
