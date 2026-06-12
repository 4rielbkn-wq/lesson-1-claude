create table takes (
  id uuid default gen_random_uuid() primary key,
  text text not null check (char_length(text) <= 120),
  tag text,
  created_at timestamptz default now(),
  agree_count integer default 0,
  disagree_count integer default 0,
  spicy_count integer default 0
);

alter table takes enable row level security;

create policy "anyone can read takes"
  on takes for select using (true);

create policy "anyone can insert takes"
  on takes for insert with check (true);

create policy "anyone can update takes"
  on takes for update using (true);

create or replace function increment_reaction(take_id uuid, reaction text)
returns void language plpgsql security definer as $$
begin
  if reaction = 'agree' then
    update takes set agree_count = agree_count + 1 where id = take_id;
  elsif reaction = 'disagree' then
    update takes set disagree_count = disagree_count + 1 where id = take_id;
  elsif reaction = 'spicy' then
    update takes set spicy_count = spicy_count + 1 where id = take_id;
  end if;
end;
$$;

grant execute on function increment_reaction(uuid, text) to anon;
