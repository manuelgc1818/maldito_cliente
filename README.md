# Maldito Cliente AI

Infraestructura inicial de una plataforma SaaS B2B para explorar futuros recorridos de compra con clientes virtuales. Esta version no ejecuta simulaciones ni analitica real.

## Tecnologias

- React, Vite y TypeScript.
- Tailwind CSS y CSS propio.
- React Router, React Hook Form, Zod y Lucide.
- Supabase local: PostgreSQL, Auth, RLS y Edge Functions.

## Inicio local

1. Instala dependencias: `npm install`.
2. Inicia PostgreSQL y servicios locales: `npx supabase start`.
3. Copia los valores publicos de `npx supabase status -o env` a `.env.local`. Nunca uses claves secretas con prefijo `VITE_`.
4. Inicia el frontend: `npm run dev`.
5. Abre `http://127.0.0.1:5173`.

Supabase aplica las migraciones de `supabase/migrations/` al iniciar una instancia local nueva. Consulta las tablas con Studio en `http://127.0.0.1:54323`; Mailpit local esta en `http://127.0.0.1:54324`.

## Comprobaciones

```bash
npm run typecheck
npm run lint
npm run build
npx supabase status
npx supabase migration list
```

## Funcionalidades incluidas

- Landing responsive con tema claro/oscuro, FAQ y vista conceptual con datos ficticios.
- Registro por Supabase Auth: el trigger crea una empresa y un perfil en la misma transaccion.
- Login, persistencia de sesion, logout, recuperacion de contrasena y ruta privada.
- Dashboard que lee y actualiza el perfil y la empresa propios bajo RLS.
- Esquema PostgreSQL con restricciones, indices, timestamps y politicas RLS.
- Edge Function inicial para solicitudes de contacto; requiere una nueva carga de la pila local tras modificar la configuracion.

## Limitaciones actuales

- Los modulos de clientes virtuales, simulaciones, analisis e informes son estados visuales de "Proximamente".
- La proteccion antispam de produccion requiere configurar Turnstile y textos legales revisados antes de exponer formularios publicos.
- Los plugins y MCP configurados en `opencode.json` requieren reiniciar OpenCode para una nueva sesion que los cargue.
