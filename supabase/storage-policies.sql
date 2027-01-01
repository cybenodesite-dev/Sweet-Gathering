-- Sweet Gathering media bucket + policies
insert into storage.buckets (id, name, public, file_size_limit, allowed_mime_types)
values ('sweet-gathering-media','sweet-gathering-media',true,10485760,array['image/jpeg','image/png','image/webp'])
on conflict (id) do update set public=true, file_size_limit=10485760, allowed_mime_types=array['image/jpeg','image/png','image/webp'];

drop policy if exists "Sweet Gathering public read" on storage.objects;
create policy "Sweet Gathering public read" on storage.objects for select to public
using (bucket_id='sweet-gathering-media');

drop policy if exists "Sweet Gathering authenticated upload" on storage.objects;
create policy "Sweet Gathering authenticated upload" on storage.objects for insert to authenticated
with check (bucket_id='sweet-gathering-media' and (storage.foldername(name))[1] in ('posts','profiles'));

drop policy if exists "Sweet Gathering authenticated update" on storage.objects;
create policy "Sweet Gathering authenticated update" on storage.objects for update to authenticated
using (bucket_id='sweet-gathering-media') with check (bucket_id='sweet-gathering-media');

drop policy if exists "Sweet Gathering authenticated delete" on storage.objects;
create policy "Sweet Gathering authenticated delete" on storage.objects for delete to authenticated
using (bucket_id='sweet-gathering-media');
