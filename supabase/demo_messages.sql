-- Practice conversations are private to each member and refer only to fictional examples.
create table public.demo_conversations (
 id uuid primary key default gen_random_uuid(),
 user_id uuid not null references public.community_profiles(id) on delete cascade,
 example_id text not null references public.feed_demo_examples(id) on delete cascade,
 created_at timestamptz not null default now(),
 unique(user_id,example_id)
);
create table public.demo_messages (
 id uuid primary key default gen_random_uuid(),
 conversation_id uuid not null references public.demo_conversations(id) on delete cascade,
 sender_id uuid not null references public.community_profiles(id) on delete cascade,
 body text not null check(length(btrim(body)) between 1 and 2000),
 created_at timestamptz not null default now()
);
create index demo_messages_conversation_time on public.demo_messages(conversation_id,created_at,id);
alter table public.demo_conversations enable row level security;
alter table public.demo_messages enable row level security;
create policy "Members read own example conversations" on public.demo_conversations for select to authenticated using(user_id=(select auth.uid()));
create policy "Members read own example messages" on public.demo_messages for select to authenticated using(exists(select 1 from public.demo_conversations c where c.id=conversation_id and c.user_id=(select auth.uid())));
create policy "Members send own example messages" on public.demo_messages for insert to authenticated with check(sender_id=(select auth.uid()) and exists(select 1 from public.demo_conversations c where c.id=conversation_id and c.user_id=(select auth.uid())));
revoke all on public.demo_conversations,public.demo_messages from public,anon;
grant select on public.demo_conversations to authenticated;
grant select,insert on public.demo_messages to authenticated;
create function public.open_demo_conversation(p_example_id text) returns uuid language plpgsql security definer set search_path=public as $$
declare actor uuid:=auth.uid(); result uuid;
begin
 if actor is null or not exists(select 1 from public.community_profiles where id=actor) then raise exception 'Please sign in.'; end if;
 if not exists(select 1 from public.feed_demo_examples where id=p_example_id and is_visible=true) then raise exception 'Example not found.'; end if;
 insert into public.demo_conversations(user_id,example_id) values(actor,p_example_id) on conflict(user_id,example_id) do update set example_id=excluded.example_id returning id into result;
 return result;
end $$;
revoke all on function public.open_demo_conversation(text) from public,anon;
grant execute on function public.open_demo_conversation(text) to authenticated;
