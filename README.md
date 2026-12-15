# PDV – Sistema de Punto de Venta

Sistema de punto de venta de escritorio para negocios pequeños, desarrollado en **C# (.NET 8, Windows Forms)** con base de datos **MySQL**. Cubre ventas, inventario, corte de caja y reportes, con control de usuarios por roles.

> Desarrollado como práctica profesional para un negocio local.

## Capturas de pantalla

[Pantalla de ventas](docs/ventas.png) -->
[Pantalla de prodcutos](docs/productos.png) -->
[Reportes](docs/reportes.png) -->
[Inventario](docs/inventario.png) -->
[Pantalla de corte de caja](docs/cortecaja.png) -->
[Pantalla de configuración](docs/configuracion.png)

## Características

### Ventas
- Carrito de compra con búsqueda inteligente por nombre parcial o código de barras (compatible con lector de código de barras).
- Validación de stock: no permite vender más piezas de las que hay en existencia.
- Ajuste de cantidades con botones + y –, y cálculo de cambio.
- Ticket en PDF (58 u 80 mm) generado al cobrar.
- Cancelación de ventas completas con devolución de piezas al inventario.

### Inventario y productos
- CRUD de productos y categorías, con validación estricta (código de barras único, precios y stock válidos).
- Entradas de stock con historial de movimientos (entradas, ventas y cancelaciones).
- Alertas de stock bajo en la pantalla principal y en la tabla de productos.
- Exportación a Excel del inventario valorizado y hoja de conteo físico para imprimir.

### Caja
- Corte de caja por turno y por cajero: efectivo inicial, total vendido, efectivo esperado y diferencia contra efectivo contado.
- Historial de cortes con filtros por fecha y cajero, exportable a Excel (solo administrador).

### Reportes
- Reporte por rango de fechas: total vendido, número de ventas y lista de ventas.
- Top 10 de productos más vendidos, con utilidad y margen por producto.
- Exportación a Excel con hojas de resumen, ventas y más vendidos.

### Seguridad y administración
- Inicio de sesión con contraseñas cifradas con **BCrypt**.
- Roles **ADMIN** y **CAJERO**: el cajero solo ve las funciones de venta y caja.
- Gestión de usuarios (crear, editar, activar y desactivar).
- Respaldos de la base de datos con `mysqldump`: manual y automático al iniciar sesión, conservando los más recientes.
- Configuración por negocio desde el sistema: nombre, dirección, teléfono, RFC, leyenda y ancho del ticket, y ajustes de respaldos.

## Tecnologías

| Área | Tecnología |
| --- | --- |
| Lenguaje y framework | C#, .NET 8 (Windows Forms) |
| Base de datos | MySQL |
| Seguridad | BCrypt |
| Tickets PDF | QuestPDF (licencia Community) |
| Exportación a Excel | ClosedXML |
| IDE | Visual Studio 2022 |

## Estructura de la solución

| Proyecto | Descripción |
| --- | --- |
| `PDV` | Aplicación Windows Forms (formularios y lógica de interfaz) |
| `PDV.Data` | Biblioteca de clases con acceso a datos y entidades |

## Requisitos

- Windows 10 u 11
- .NET 8 Desktop Runtime
- MySQL Server
- `mysqldump` disponible (para los respaldos)

Para compilar el proyecto: Visual Studio 2022 con la carga de trabajo de desarrollo de escritorio con .NET.

## Instalación

1. Clona el repositorio:
   ```bash
   git clone https://github.com/lmac2701/PDV.git
   ```
2. Crea la base de datos ejecutando el script `instalacion_pos_db.sql` en MySQL.
3. Copia `appsettings.example.json` como `appsettings.json` y escribe los datos de conexión a tu servidor MySQL.
4. Abre la solución en Visual Studio 2022, restaura los paquetes y ejecuta el proyecto `PDV`.
5. Inicia sesión con el usuario administrador y personaliza los datos del negocio en **Configuración**.

> No subas a GitHub tu `appsettings.json` real. Contiene credenciales de la base de datos.

## Documentación

- **Manual de usuario:** `Manual_PDV.pdf` (también se abre desde el botón de la pantalla principal).
- **Guía de instalación** para instalar el sistema en otros equipos o negocios.

## Próximas mejoras

- Ventas a crédito (fiado)
- Devoluciones parciales
- Impresión directa en impresora térmica

## Autor

**Macario López**
Estudiante de Ingeniería de Software, Universidad Autónoma de Occidente
luismacario2701@gmail.com
