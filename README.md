# INDEC website + admin

- `index.html`  : laman awam (data dibaca dari Supabase)
- `admin.html`  : laman admin (edit teks laman, urus penerbitan, baca mesej)
- `config.js`   : URL dan kunci anon Supabase (sudah diisi untuk projek indec-malaysia)
- `images/`     : logo INDEC
- `supabase.sql`: skema pangkalan data (sudah dijalankan)

## Aktifkan admin (sekali sahaja)
1. Supabase > SQL Editor: `insert into public.admins (email) values ('EMEL-ANDA');`
2. Supabase > Authentication > Users > Add user (e-mel yang sama + kata laluan).
3. Authentication > Sign In / Providers: matikan "Allow new users to sign up".

## Deploy (GitHub + Netlify)
Upload semua fail ke repo GitHub, kemudian di Netlify: Add new site > Import from Git.
Build command kosong, Publish directory `.`. Admin di `alamat-anda/admin.html`.

## Nota
Setiap teks yang boleh diedit ditanda `data-c="bahagian.nombor"` dalam index.html.
Jangan susun semula elemen bertanda itu kerana kunci disimpan mengikut nombor.
