# Maldito Cliente AI

## Continuidad obligatoria

1. Lee `docs/DIARIO_DESARROLLO.md` al iniciar cada sesion.
2. Actualiza el diario despues de cada hito verificado con resultados reales.
3. No guardes secretos, claves ni contrasenas en el repositorio o la documentacion.
4. Usa React + Supabase + PostgreSQL como unica arquitectura.
5. No ejecutes `supabase db reset` ni operaciones destructivas sin autorizacion.
6. Ejecuta las comprobaciones relacionadas antes de marcar una tarea como completada.

## Calidad y seguridad

- Usa una unica instancia de cliente Supabase y un unico contexto de autenticacion.
- Aplica RLS en todas las tablas publicas y no uses `service_role` en el frontend.
- Mantiene las funcionalidades futuras en estados visuales de "Proximamente".
- Conserva la accesibilidad: HTML semantico, foco visible, etiquetas y mensajes de error asociados.
