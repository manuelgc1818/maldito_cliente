# Arquitectura

Maldito Cliente AI usa una unica arquitectura local: React + Vite + TypeScript en el cliente y Supabase local (PostgreSQL, Auth y Edge Functions) en servicios.

```mermaid
erDiagram
  auth_users ||--|| profiles : tiene
  auth_users ||--|| companies : posee
  companies ||--o{ profiles : agrupa
  companies {
    uuid id PK
    varchar name
    uuid owner_user_id FK
  }
  profiles {
    uuid id PK
    uuid company_id FK
    varchar full_name
  }
  contact_requests {
    uuid id PK
    varchar email
    text message
    varchar status
  }
  access_requests {
    uuid id PK
    varchar email
    varchar status
  }
```

El trigger de `auth.users` crea transaccionalmente la empresa y el perfil durante el registro. RLS limita las lecturas y actualizaciones al usuario autenticado y su propia empresa.
