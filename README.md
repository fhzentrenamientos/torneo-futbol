# Torneo de fútbol

App web mobile-first para organizar un torneo interno de fútbol: equipos, fixture todos contra todos, cronómetro, marcador en vivo, tabla de posiciones, goleadores y podio.

- `index.html`: toda la app (HTML, CSS y JS sin build).
- `config.js`: URL y clave pública (anon) de Supabase.
- `supabase.sql`: tabla, permisos (todos leen, solo organizadores editan) y tiempo real.

Se publica con GitHub Pages. Los organizadores entran con mail y contraseña (Supabase Auth); sus mails van en la tabla `organizadores`.
