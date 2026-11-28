-- Run after demo_examples.sql and demo_interactions.sql. Safe to re-run.
-- Existing example records are hidden, not deleted; real posts and interactions remain untouched.
alter table public.feed_demo_examples add column if not exists is_visible boolean not null default true;
alter table public.feed_demo_examples add column if not exists quantity numeric check(quantity > 0);
alter table public.feed_demo_examples add column if not exists unit text;
alter table public.feed_demo_examples add column if not exists moisture text;
alter table public.feed_demo_examples add column if not exists sorting text;
alter table public.feed_demo_examples add column if not exists place_id text references public.general_places(id);
alter table public.feed_demo_examples add column if not exists relevant_date date;
alter table public.feed_demo_examples add column if not exists image_path text;
alter table public.feed_demo_examples add column if not exists seeded_likes integer not null default 0 check(seeded_likes >= 0);
alter table public.feed_demo_examples add column if not exists created_at timestamptz not null default now();
update public.feed_demo_examples set is_visible=false where id in ('demo1','demo2','demo3','demo4','sample-1','sample-2','sample-3','sample-4');
insert into public.feed_demo_examples(id,category,title,description,material,quantity,unit,moisture,sorting,place_id,location,relevant_date,name,role,seeded_likes,is_visible) values
('seed-v1-01','Available','Coconut husks after harvest','We have dry coconut husks left after this month’s harvest. They are kept under cover and can be collected in a small load.','Coconut husk',80,'kg','Dry','Sorted','alappuzha','Alappuzha, Kerala','2027-12-31','Anu Nair','Farmer / Material Owner',7,true),
('seed-v1-02','Available','More husks from our coconut grove','A few bags of coconut husks are ready to be picked up. Please check the condition with me before making plans.','Coconut husk',55,'kg','Dry','Sorted','cherthala','Cherthala, Kerala','2027-12-31','Ramesh Menon','Farmer / Material Owner',5,true),
('seed-v1-03','Available','Rice straw after threshing','Clean rice straw from our recent harvest is bundled and kept dry. Looking for someone nearby who can use it.','Rice straw',120,'kg','Dry','Sorted','kottayam','Kottayam, Kerala','2027-12-31','Leela Joseph','Farmer / Material Owner',6,true),
('seed-v1-04','Available','केले के तने उपलब्ध हैं','फल की कटाई के बाद केले के तने बचे हैं। इन्हें खेत के पास रखा है। लेने से पहले मात्रा और स्थिति की पुष्टि कर लें।','Banana pseudostem',200,'kg','Wet','Sorted','mysuru','Mysuru, Karnataka','2027-12-31','Suman Rao','Farmer / Material Owner',4,true),
('seed-v1-05','Wanted','Looking for dry rice straw','We are looking for dry rice straw for a small mushroom-growing trial. Please share the condition and approximate quantity.','Rice straw',60,'kg',null,null,'kochi','Kochi, Kerala','2027-12-31','Maya Thomas','Buyer / Processor',3,true),
('seed-v1-06','Wanted','Coconut husk chahiye','Coir ke kaam ke liye coconut husk chahiye. Agar aapke paas hai toh quantity aur condition bata dijiye.','Coconut husk',100,'kg',null,null,'ambalappuzha','Ambalappuzha, Kerala','2027-12-31','Kiran Das','Buyer / Processor',3,true),
('seed-v1-07','Made from Waste','A basket made with leftover cloth','Our group used clean fabric offcuts to make a small storage basket. We cut the cloth into strips and wove them around a simple frame.','Fabric scraps',null,null,null,null,'pune','Pune, Maharashtra',null,'Sakhi Group','Community Member / Entrepreneur',9,true),
('seed-v1-08','Learn','Keeping rice straw ready for use','We keep bundled rice straw under a cover and away from standing water. It helps to check the straw for dampness before passing it on.','Rice straw',null,null,null,null,'haripad','Haripad, Kerala',null,'Meera Pillai','Community Member / Entrepreneur',8,true)
on conflict (id) do update set category=excluded.category,title=excluded.title,description=excluded.description,material=excluded.material,quantity=excluded.quantity,unit=excluded.unit,moisture=excluded.moisture,sorting=excluded.sorting,place_id=excluded.place_id,location=excluded.location,relevant_date=excluded.relevant_date,name=excluded.name,role=excluded.role,seeded_likes=excluded.seeded_likes,is_visible=true;
create table if not exists public.seeded_example_comments(example_id text not null references public.feed_demo_examples(id) on delete cascade, ordinal integer not null, author_name text not null, body text not null, primary key(example_id,ordinal));
alter table public.seeded_example_comments enable row level security;
drop policy if exists "Members read seeded example comments" on public.seeded_example_comments;
create policy "Members read seeded example comments" on public.seeded_example_comments for select to authenticated using (true);
revoke all on public.seeded_example_comments from public,anon,authenticated;
grant select on public.seeded_example_comments to authenticated;
insert into public.seeded_example_comments(example_id,ordinal,author_name,body) values
('seed-v1-01',1,'Venu','Are the husks already separated from the shells?'),
('seed-v1-02',1,'Divya','Thanks for sharing. Is there a convenient time to collect?'),
('seed-v1-03',1,'Farah','This could be useful for a mushroom grower.'),
('seed-v1-07',1,'Nisha','The fabric strips are a nice way to use the smaller pieces.'),
('seed-v1-08',1,'Arun','Keeping the bundles off the floor helps at our place too.')
on conflict(example_id,ordinal) do update set author_name=excluded.author_name,body=excluded.body;
