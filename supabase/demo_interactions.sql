-- Interactions on fictional examples are kept separate from real posts and requests.
-- Run once after demo_examples.sql and part2.sql.
insert into public.feed_demo_examples(id,category,title,description,material,location,name,role) values
('sample-1','Available','Coconut husk after harvest','A fictional example of coconut husk offered after harvest.','Coconut husk','Alappuzha, Kerala','Anita Nair','Farmer / Material Owner'),
('sample-2','Available','Dry coconut husk','An illustrative small quantity of sorted coconut husk.','Coconut husk','Cherthala, Kerala','Dev Menon','Farmer / Material Owner'),
('sample-3','Available','Husk from a village collection','A fictional example showing how smaller quantities could be explored together.','Coconut husk','Ambalappuzha, Kerala','Leela Das','Farmer / Material Owner'),
('sample-4','Available','Coconut husk for reuse','A fictional example located at the same town as another example.','Coconut husk','Alappuzha, Kerala','Hari Kumar','Farmer / Material Owner') on conflict (id) do nothing;
create table public.demo_post_likes (
 post_id text not null references public.feed_demo_examples(id) on delete cascade,
 user_id uuid not null references public.community_profiles(id) on delete cascade,
 created_at timestamptz not null default now(), primary key(post_id,user_id)
);
create table public.demo_post_comments (
 id uuid primary key default gen_random_uuid(),
 post_id text not null references public.feed_demo_examples(id) on delete cascade,
 author_id uuid not null references public.community_profiles(id) on delete cascade,
 body text not null check(char_length(trim(body)) between 1 and 2000),
 created_at timestamptz not null default now()
);
create index demo_post_comments_post_id_created_at_idx on public.demo_post_comments(post_id,created_at);
alter table public.demo_post_likes enable row level security;
alter table public.demo_post_comments enable row level security;
create policy "Members read demo likes" on public.demo_post_likes for select to authenticated using (true);
create policy "Members add their own demo likes" on public.demo_post_likes for insert to authenticated with check ((select auth.uid())=user_id);
create policy "Members remove their own demo likes" on public.demo_post_likes for delete to authenticated using ((select auth.uid())=user_id);
create policy "Members read demo comments" on public.demo_post_comments for select to authenticated using (true);
create policy "Members add their own demo comments" on public.demo_post_comments for insert to authenticated with check ((select auth.uid())=author_id);
create policy "Members delete their own demo comments" on public.demo_post_comments for delete to authenticated using ((select auth.uid())=author_id);

revoke all on public.demo_post_likes, public.demo_post_comments from public, anon, authenticated;
grant select, insert, delete on public.demo_post_likes, public.demo_post_comments to authenticated;
