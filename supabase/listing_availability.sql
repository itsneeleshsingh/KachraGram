-- Let an owner close or reopen their own listing without interfering with requests.
create function public.set_listing_availability(p_post_id uuid,p_available boolean) returns public.posts language plpgsql security definer set search_path=public as $$
declare actor uuid:=auth.uid(); p public.posts;
begin
 if actor is null then raise exception 'Please sign in.'; end if;
 select * into p from public.posts where id=p_post_id for update;
 if not found or p.author_id<>actor or p.category<>'Available' then raise exception 'Listing not found.'; end if;
 if exists(select 1 from public.collection_requests where post_id=p.id and status in ('pending','accepted')) then raise exception 'Resolve active requests before changing availability.'; end if;
 if p.listing_status not in ('available','closed') then raise exception 'This listing is managed by its request history.'; end if;
 perform set_config('app.request_transition','yes',true);
 update public.posts set listing_status=case when p_available then 'available' else 'closed' end,is_active=p_available,updated_at=now() where id=p.id returning * into p;
 return p;
end $$;
revoke all on function public.set_listing_availability(uuid,boolean) from public,anon;
grant execute on function public.set_listing_availability(uuid,boolean) to authenticated;
