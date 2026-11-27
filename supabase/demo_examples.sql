-- Fictional examples are separate from real posts and cannot receive interactions.
create table public.feed_demo_examples (id text primary key, category text not null check (category in ('Available','Wanted','Made from Waste','Learn')), title text not null, description text not null, material text, location text, name text not null, role text not null);
alter table public.feed_demo_examples enable row level security;
create policy "Members can view demo examples" on public.feed_demo_examples for select to authenticated using (true);
insert into public.feed_demo_examples (id,category,title,description,material,location,name,role) values
('demo1','Available','Coconut husk after harvest','An illustrative example of a farmer sharing leftover coconut husk with the community.','Coconut husk','Alappuzha','Anita Nair','Farmer / Material Owner'),
('demo2','Wanted','Looking for plant material','An illustrative example of a processor looking for locally available plant material.','Plant material','Mysuru','Ravi Kumar','Buyer / Processor'),
('demo3','Made from Waste','A new use for fabric scraps','An illustrative example of a local group sharing a useful item made from leftover fabric.','Fabric scraps','Pune','Sakhi group','Community Member / Entrepreneur'),
('demo4','Learn','Keeping materials organised','An illustrative reminder to label and keep materials organised before sharing them.','Mixed materials',null,'Meera Patil','Community Member / Entrepreneur');
