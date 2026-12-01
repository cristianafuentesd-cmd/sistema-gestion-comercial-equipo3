# Sistema de Gestión Comercial — Equipo #3: Proveedores y Compras

Módulo funcional desarrollado para la asignatura **Programación Avanzada** (entrega: 3 de diciembre de 2026).

## Integrantes y Roles
1. **Integrante N#1 (Base de Datos y Arquitectura):** Script SQL estandarizado (`PC`), claves primarias/foráneas/CHECK, datos de prueba, diagrama ER y arquitectura base del repositorio.
2. **Integrante N#2 (Backend - Catálogos):** Endpoints REST de proveedores y productos auxiliares.
3. **Integrante N#3 (Backend - Transacciones):** Registro transaccional de compras y detalles con cálculo de totales en servidor.
4. **Integrante N#4 (Backend - Consultas y Anulaciones):** Filtros por proveedor, fecha y estado, y anulación conservando historial.
5. **Integrantes N#5 – N#8 (Frontend React):** Interfaz web responsiva conectada a la API REST.

## Requisitos Previos
- **MySQL 8.0+** o **MariaDB 10.5+**
- **Node.js 18+** y **npm**

## Instalación y Configuración

### 1. Base de Datos
Ejecuta el script `database/01_schema_y_datos.sql` en tu servidor MySQL/MariaDB:
```bash
mysql -u root -p < database/01_schema_y_datos.sql
```

### 2. Backend (API REST)
```bash
cd backend
cp .env.example .env
# Edita .env con tus credenciales locales de MySQL
npm install
npm run dev
```

### 3. Frontend (React)
```bash
cd frontend
cp .env.example .env
npm install
npm run dev
```

## Modelo Entidad-Relación (Esquema `PC`)

```mermaid
erDiagram
    PC_PROVEEDOR ||--o{ PC_COMPRA : "registra"
    PC_COMPRA ||--|{ PC_DETALLE_COMPRA : "contiene"
    PC_PRODUCTO ||--o{ PC_DETALLE_COMPRA : "se_incluye_en"

    PC_PROVEEDOR {
        int COD_PROVEEDOR PK
        varchar NOM_PROVEEDOR
        varchar NOM_CONTACTO
        varchar NUM_TELEFONO
        varchar DES_CORREO
        varchar DIR_PROVEEDOR
        char IND_ESTADO
    }

    PC_PRODUCTO {
        int COD_PRODUCTO PK
        varchar COD_SKU UK
        varchar NOM_PRODUCTO
        varchar DES_PRODUCTO
        decimal MON_COSTO_REF
        char IND_ESTADO
    }

    PC_COMPRA {
        int COD_COMPRA PK
        int COD_PROVEEDOR FK
        date FEC_COMPRA
        char IND_ESTADO
        decimal TOT_COMPRA
        varchar DES_OBSERVACION
    }

    PC_DETALLE_COMPRA {
        int COD_DETALLE PK
        int COD_COMPRA FK
        int COD_PRODUCTO FK
        int CAN_COMPRADA
        decimal MON_COSTO_UNIT
        decimal TOT_SUBTOTAL
    }
```
