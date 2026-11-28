-- Private one-to-one conversations. Only participants can read or send messages.
create table public.conversations (
 id uuid primary key default gen_random_uuid(),
 participant_a uuid not null references public.community_profiles(id) on delete cascade,
 participant_b uuid not null references public.community_profiles(id) on delete cascade,
 created_at timestamptz not null default now(),
 constraint conversation_order check (participant_a < participant_b),
 unique (participant_a, participant_b)
);
create table public.direct_messages (
 id uuid primary key default gen_random_uuid(),
 conversation_id uuid not null references public.conversations(id) on delete cascade,
 sender_id uuid not null references public.community_profiles(id) on delete cascade,
 body text not null check (length(btrim(body)) between 1 and 2000),
 created_at timestamptz not null default now()
);
create index direct_messages_conversation_time on public.direct_messages(conversation_id, created_at, id);
create index conversations_participant_b on public.conversations(participant_b);
alter table public.conversations enable row level security;
alter table public.direct_messages enable row level security;
create policy "Participants read conversations" on public.conversations for select to authenticated using ((select auth.uid()) in (participant_a, participant_b));
create policy "Participants read messages" on public.direct_messages for select to authenticated using (exists (select 1 from public.conversations c where c.id=conversation_id and (select auth.uid()) in (c.participant_a,c.participant_b)));
create policy "Participants send messages" on public.direct_messages for insert to authenticated with check (sender_id=(select auth.uid()) and exists (select 1 from public.conversations c where c.id=conversation_id and (select auth.uid()) in (c.participant_a,c.participant_b)));
revoke all on public.conversations, public.direct_messages from anon, public;
grant select on public.conversations to authenticated;
grant select, insert on public.direct_messages to authenticated;
create function public.open_conversation(p_other uuid) returns uuid language plpgsql security definer set search_path=public as $$
declare actor uuid:=auth.uid(); result uuid;
begin
 if actor is null or p_other is null or actor=p_other then raise exception 'Choose another community member.'; end if;
 if not exists(select 1 from public.community_profiles where id=actor) or not exists(select 1 from public.community_profiles where id=p_other) then raise exception 'Community member not found.'; end if;
 insert into public.conversations(participant_a,participant_b) values(least(actor,p_other),greatest(actor,p_other))
 on conflict(participant_a,participant_b) do update set participant_a=excluded.participant_a returning id into result;
 return result;
end $$;
revoke all on function public.open_conversation(uuid) from public, anon;
grant execute on function public.open_conversation(uuid) to authenticated;
