# FinTrack — Trabajo Final INF662

Aplicación móvil en **Flutter** para controlar finanzas personales o del hogar (ingresos y egresos por categoría). Consume una **API REST propia en Laravel**, desarrollada en INF560 y alojada en otro repositorio:

**API (backend):** https://github.com/Remmy002/fintrack-api


## ¿Qué hace la app?

- Registro e inicio de sesión con token (Laravel Sanctum).
- CRUD de **categorías** (ingreso o egreso) y de **movimientos** (transacciones) asociados a una categoría.
- Lista de movimientos con **filtros** por tipo y por categoría, **paginación** y actualización con gesto de arrastre.
- Pantalla de detalle, formularios con validación y retroalimentación con `SnackBar` y diálogos.
- **Resumen** de ingresos, egresos y balance, con filtro por rango de fechas.
- **Favoritos** guardados en **SQLite**, disponibles sin conexión.
- Estados de interfaz: carga, lista vacía, error de red o servidor y botón **Reintentar**.

## Capturas

| Login | Movimientos | Detalle |
|---|---|---|
| ![Login](capturas/01_login.png) | ![Movimientos](capturas/02_movimientos.png) | ![Detalle](capturas/03_detalle.png) |

| Validación | Categorías | Resumen |
|---|---|---|
| ![Validación](capturas/04_formulario_validacion.png) | ![Categorías](capturas/05_categorias.png) | ![Resumen](capturas/06_resumen.png) |

| Favoritos | Error y reintentar | Estado vacío |
|---|---|---|
| ![Favoritos](capturas/07_favoritos.png) | ![Error](capturas/08_error_reintentar.png) | ![Vacío](capturas/09_estado_vacio.png) |

## Arquitectura de la app

```
lib/
├── main.dart         # MultiProvider y MaterialApp
├── config/           # api_config.dart (URL base, único lugar)
├── models/           # fromJson / toJson
├── services/         # cliente HTTP, un servicio por recurso y SQLite local
├── providers/        # ChangeNotifier: estado de cada módulo
├── screens/          # pantallas
├── widgets/          # componentes reutilizables
└── utils/            # formato de montos y fechas
```

Flujo de una petición:
**Pantalla → Provider → Service → ApiClient (HTTP) → API Laravel → PostgreSQL**, y la respuesta vuelve como JSON que se convierte en modelos con `fromJson`. Las pantallas nunca hacen peticiones HTTP directamente.

### Modelo de datos (en la API)

```mermaid
erDiagram
    USERS ||--o{ CATEGORIES : tiene
    USERS ||--o{ TRANSACTIONS : registra
    CATEGORIES ||--o{ TRANSACTIONS : clasifica
    CATEGORIES {
        int id PK
        string name
        string type
        string color
    }
    TRANSACTIONS {
        int id PK
        int category_id FK
        decimal amount
        string description
        date transaction_date
    }
```

El tipo (`ingreso` o `egreso`) pertenece a la categoría. Cada usuario solo ve sus propios datos.

## Endpoints consumidos

Base: `http://<host>:8000/api`. Todas las rutas, excepto registro y login, requieren la cabecera `Authorization: Bearer <token>`.

| Método | Endpoint | Uso en la app |
|---|---|---|
| POST | `/register` | Crear cuenta |
| POST | `/login` | Iniciar sesión |
| POST | `/logout` | Cerrar sesión |
| GET | `/categories` | Listar categorías |
| POST | `/categories` | Crear categoría |
| PUT | `/categories/{id}` | Editar categoría |
| DELETE | `/categories/{id}` | Eliminar categoría (borra también sus movimientos) |
| GET | `/transactions?page=&type=&category_id=` | Listar movimientos con filtros y paginación |
| GET | `/transactions/{id}` | Detalle de un movimiento |
| POST | `/transactions` | Crear movimiento |
| PUT | `/transactions/{id}` | Editar movimiento |
| DELETE | `/transactions/{id}` | Eliminar movimiento |
| GET | `/summary?from=&to=` | Resumen de ingresos, egresos y balance |

Manejo de respuestas: `200/201/204` éxito, `401` sesión inválida (cierra la sesión local), `403` sin permiso, `404` no encontrado, `422` errores de validación (se muestra el mensaje del campo), `429` demasiadas peticiones y `5xx` error del servidor. Los fallos de red y el tiempo de espera agotado se muestran con opción de reintentar.

## Persistencia local (SQLite)

- **Favoritos:** copia local del movimiento marcado con estrella, visible sin conexión.
- **Sesión:** token y datos del usuario, para no iniciar sesión cada vez que se abre la app.

## Instalación y ejecución

### Requisitos

- Flutter (canal estable) y Android Studio con un emulador Android
- Para la API: PHP 8.2 o superior, Composer y PostgreSQL

### 1. Levantar la API

La app necesita la API en ejecución. Clónala y sigue estos pasos (también están en el README de su repositorio):

```bash
git clone https://github.com/Remmy002/fintrack-api.git
cd fintrack-api
composer install
cp .env.example .env
php artisan key:generate
```

Edita `.env` con los datos de tu PostgreSQL (`DB_DATABASE`, `DB_USERNAME`, `DB_PASSWORD`), crea la base de datos y migra:

```bash
psql -U postgres -h localhost -c "CREATE DATABASE fintrack_api;"
php artisan migrate
php artisan serve --host=0.0.0.0
```

> `--host=0.0.0.0` permite que también se conecte un celular real de la misma red WiFi. Con el emulador basta `php artisan serve`.

### 2. Ejecutar la app

La URL de la API se define en un único lugar: `lib/config/api_config.dart`.

- **Emulador Android:** `http://10.0.2.2:8000/api` (valor por defecto; `10.0.2.2` es el alias del `localhost` de la PC).
- **Celular real:** usa la IP de tu PC en la red local, por ejemplo `http://192.168.1.10:8000/api`.

```bash
git clone https://github.com/Remmy002/inf662-final-fintrack.git
cd inf662-final-fintrack
flutter pub get
flutter run
```

Desde la pantalla de login, toca **No tengo cuenta, registrarme** para crear un usuario de prueba.

### Notas de seguridad

- Ni el archivo `.env` ni credenciales reales se suben a ningún repositorio.
- No hay contraseñas ni tokens reales en el código.
- El tráfico `http` sin cifrar se permite solo para desarrollo local (`usesCleartextTraffic` en el `AndroidManifest.xml`).