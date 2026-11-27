alter table public.posts add column listing_status text not null default 'available' check (listing_status in ('available','accepted','collected','closed'));
create table public.collection_requests (
 id uuid primary key, post_id uuid not null references public.posts(id) on delete restrict,
 buyer_id uuid not null references public.community_profiles(id), owner_id uuid not null references public.community_profiles(id),
 message text not null default '' check (char_length(message)<=1000), preferred_date date,
 status text not null default 'pending' check(status in ('pending','accepted','declined','collected','cancelled')),
 resolution text, created_at timestamptz not null default now(), updated_at timestamptz not null default now(),
 check (buyer_id<>owner_id)
);
create unique index collection_requests_one_open_per_buyer on public.collection_requests(post_id,buyer_id) where status in ('pending','accepted');
create unique index collection_requests_one_accepted on public.collection_requests(post_id) where status in ('accepted','collected');
create index collection_requests_owner_idx on public.collection_requests(owner_id, created_at desc);
create index collection_requests_buyer_idx on public.collection_requests(buyer_id, created_at desc);
alter table public.collection_requests enable row level security;
create policy "Participants read requests" on public.collection_requests for select to authenticated using ((select auth.uid()) in (buyer_id,owner_id));
revoke insert,update,delete on public.collection_requests from public,anon,authenticated;

create function public.guard_listing_with_requests() returns trigger language plpgsql security definer set search_path=public as $$
begin
 if tg_op='DELETE' then
   if exists(select 1 from public.collection_requests where post_id=old.id) then raise exception 'This post has request history and cannot be deleted.'; end if;
   return old;
 end if;
 if exists(select 1 from public.collection_requests where post_id=old.id and status in ('pending','accepted')) and
    (new.title,new.description,new.category,new.material,new.quantity,new.unit,new.moisture,new.sorting,new.location,new.relevant_date,new.place_id,new.image_path) is distinct from
    (old.title,old.description,old.category,old.material,old.quantity,old.unit,old.moisture,old.sorting,old.location,old.relevant_date,old.place_id,old.image_path) then
   raise exception 'This listing has an active request. Its details cannot be edited until the request is resolved.';
 end if;
 if (new.listing_status,new.is_active) is distinct from (old.listing_status,old.is_active) and coalesce(current_setting('app.request_transition',true),'') <> 'yes' then
   raise exception 'Listing availability can only be changed through the request workflow.';
 end if;
 return new;
end $$;
create trigger guard_listing_requests before update or delete on public.posts for each row execute function public.guard_listing_with_requests();
revoke execute on function public.guard_listing_with_requests() from public,anon,authenticated;

create function public.send_collection_request(p_id uuid,p_post_id uuid,p_message text default '',p_preferred_date date default null) returns public.collection_requests language plpgsql security definer set search_path=public as $$
declare p public.posts; r public.collection_requests; actor uuid:=auth.uid();
begin
 if actor is null then raise exception 'Please sign in to send a request.'; end if;
 select * into r from public.collection_requests where id=p_id;
 if found then if r.buyer_id=actor and r.post_id=p_post_id then return r; else raise exception 'Request identifier already used.'; end if; end if;
 select * into p from public.posts where id=p_post_id for update;
 if not found or p.category<>'Available' or not p.is_active or p.listing_status<>'available' or (p.relevant_date is not null and p.relevant_date < (now() at time zone 'Asia/Kolkata')::date) then raise exception 'This listing is no longer available.'; end if;
 if p.author_id=actor then raise exception 'You cannot request your own listing.'; end if;
 if length(coalesce(p_message,''))>1000 then raise exception 'Message must be 1000 characters or less.'; end if;
 if exists(select 1 from public.collection_requests where post_id=p.id and buyer_id=actor and status in ('pending','accepted')) then raise exception 'You already have an active request for this listing.'; end if;
 insert into public.collection_requests(id,post_id,buyer_id,owner_id,message,preferred_date) values(p_id,p.id,actor,p.author_id,trim(coalesce(p_message,'')),p_preferred_date) returning * into r;
 return r;
end $$;
revoke all on function public.send_collection_request(uuid,uuid,text,date) from public,anon;
grant execute on function public.send_collection_request(uuid,uuid,text,date) to authenticated;

create function public.transition_collection_request(p_id uuid,p_action text) returns public.collection_requests language plpgsql security definer set search_path=public as $$
declare r public.collection_requests; p public.posts; actor uuid:=auth.uid();
begin
 if actor is null then raise exception 'Please sign in.'; end if;
 select * into r from public.collection_requests where id=p_id and actor in (buyer_id,owner_id);
 if not found then raise exception 'Request not found.'; end if;
 select * into p from public.posts where id=r.post_id for update;
 select * into r from public.collection_requests where id=p_id for update;
 if p_action in ('accept','decline') then
   if actor<>r.owner_id or r.status<>'pending' then raise exception 'This request can no longer be updated.'; end if;
   if p_action='accept' then
     if not p.is_active or p.listing_status<>'available' or (p.relevant_date is not null and p.relevant_date < (now() at time zone 'Asia/Kolkata')::date) then raise exception 'This listing is no longer available. Refresh to see its latest status.'; end if;
     perform set_config('app.request_transition','yes',true);
     update public.posts set is_active=false,listing_status='accepted',updated_at=now() where id=p.id;
     update public.collection_requests set status='declined',resolution='Another request was accepted.',updated_at=now() where post_id=p.id and status='pending' and id<>r.id;
     update public.collection_requests set status='accepted',updated_at=now() where id=r.id returning * into r;
   else update public.collection_requests set status='declined',updated_at=now() where id=r.id returning * into r; end if;
 elsif p_action='cancel' then
   if actor<>r.buyer_id or r.status<>'pending' then raise exception 'Only the buyer can cancel a pending request.'; end if;
   update public.collection_requests set status='cancelled',updated_at=now() where id=r.id returning * into r;
 elsif p_action='collect' then
   if actor not in (r.buyer_id,r.owner_id) or r.status<>'accepted' then raise exception 'Only participants can mark an accepted request collected.'; end if;
   perform set_config('app.request_transition','yes',true);
   update public.posts set listing_status='collected',is_active=false,updated_at=now() where id=p.id;
   update public.collection_requests set status='collected',updated_at=now() where id=r.id returning * into r;
 else raise exception 'Invalid action.'; end if;
 return r;
end $$;
revoke all on function public.transition_collection_request(uuid,text) from public,anon;
grant execute on function public.transition_collection_request(uuid,text) to authenticated;
