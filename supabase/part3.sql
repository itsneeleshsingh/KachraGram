create table public.general_places (id text primary key, name text not null, latitude double precision not null check(latitude between -90 and 90), longitude double precision not null check(longitude between -180 and 180));
alter table public.general_places enable row level security;
create policy "Members can read general places" on public.general_places for select to authenticated using (true);
insert into public.general_places values ('alappuzha','Alappuzha, Kerala',9.4981,76.3388),('cherthala','Cherthala, Kerala',9.6858,76.3397),('haripad','Haripad, Kerala',9.3065,76.4605),('ambalappuzha','Ambalappuzha, Kerala',9.3874,76.3647),('kottayam','Kottayam, Kerala',9.5916,76.5222),('kochi','Kochi, Kerala',9.9312,76.2673),('mysuru','Mysuru, Karnataka',12.2958,76.6394),('pune','Pune, Maharashtra',18.5204,73.8567);
alter table public.posts add column place_id text references public.general_places(id), add column is_active boolean not null default true;
create index posts_discovery_idx on public.posts(category, is_active, place_id);
