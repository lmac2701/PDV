-- ============================================================
-- Instalación de la base de datos del sistema PDV (punto de venta)
-- Pensado para MySQL 8.x; la sintaxis también la acepta MariaDB (XAMPP).
--
-- EJECUTAR UNA SOLA VEZ en una computadora nueva.
--
-- Qué hace:
--   1. Crea la base de datos pos_db.
--   2. Crea todas las tablas que usa el sistema.
--   3. Crea el usuario inicial:   admin  /  admin123
--
-- IMPORTANTE: cambia la contraseña de "admin" desde el sistema
-- (menú Usuarios) en el primer inicio de sesión.
--
-- El script se puede volver a ejecutar sin borrar datos: solo crea
-- lo que falte (usa IF NOT EXISTS).
-- ============================================================

CREATE DATABASE IF NOT EXISTS pos_db
    CHARACTER SET utf8mb4
    COLLATE utf8mb4_unicode_ci;

USE pos_db;

-- ------------------------------------------------------------
-- Categorías de productos
-- ------------------------------------------------------------
CREATE TABLE IF NOT EXISTS categorias (
    id_categoria    INT AUTO_INCREMENT PRIMARY KEY,
    nombre          VARCHAR(100) NOT NULL,
    descripcion     VARCHAR(255),
    activo          BOOLEAN NOT NULL DEFAULT TRUE,
    fecha_creacion  DATETIME NOT NULL DEFAULT CURRENT_TIMESTAMP
);

-- ------------------------------------------------------------
-- Productos
-- ------------------------------------------------------------
CREATE TABLE IF NOT EXISTS productos (
    id_producto         INT AUTO_INCREMENT PRIMARY KEY,
    codigo_barras       VARCHAR(50) UNIQUE,
    nombre              VARCHAR(150) NOT NULL,
    descripcion         VARCHAR(255),
    id_categoria        INT,
    precio_compra       DECIMAL(10,2) NOT NULL DEFAULT 0,
    precio_venta        DECIMAL(10,2) NOT NULL DEFAULT 0,
    stock_actual        DECIMAL(10,2) NOT NULL DEFAULT 0,
    stock_minimo        DECIMAL(10,2) NOT NULL DEFAULT 0,
    unidad_medida       VARCHAR(20) NOT NULL DEFAULT 'PZA',
    activo              BOOLEAN NOT NULL DEFAULT TRUE,
    fecha_creacion      DATETIME NOT NULL DEFAULT CURRENT_TIMESTAMP,
    fecha_actualizacion DATETIME NOT NULL DEFAULT CURRENT_TIMESTAMP ON UPDATE CURRENT_TIMESTAMP,
    CONSTRAINT fk_producto_categoria
        FOREIGN KEY (id_categoria) REFERENCES categorias(id_categoria)
        ON DELETE SET NULL,
    INDEX idx_nombre (nombre)
);

-- ------------------------------------------------------------
-- Usuarios del sistema (administradores y cajeros)
-- ------------------------------------------------------------
CREATE TABLE IF NOT EXISTS usuarios (
    id_usuario      INT AUTO_INCREMENT PRIMARY KEY,
    nombre_usuario  VARCHAR(50) NOT NULL UNIQUE,
    nombre_completo VARCHAR(150) NOT NULL,
    password_hash   VARCHAR(255) NOT NULL,
    rol             ENUM('ADMIN', 'CAJERO') NOT NULL DEFAULT 'CAJERO',
    activo          BOOLEAN NOT NULL DEFAULT TRUE,
    fecha_creacion  DATETIME NOT NULL DEFAULT CURRENT_TIMESTAMP
);

-- ------------------------------------------------------------
-- Clientes
-- ------------------------------------------------------------
CREATE TABLE IF NOT EXISTS clientes (
    id_cliente      INT AUTO_INCREMENT PRIMARY KEY,
    nombre          VARCHAR(150) NOT NULL,
    telefono        VARCHAR(20),
    email           VARCHAR(150),
    direccion       VARCHAR(255),
    activo          BOOLEAN NOT NULL DEFAULT TRUE,
    fecha_creacion  DATETIME NOT NULL DEFAULT CURRENT_TIMESTAMP
);

-- ------------------------------------------------------------
-- Ventas (encabezado)
-- ------------------------------------------------------------
CREATE TABLE IF NOT EXISTS ventas (
    id_venta        INT AUTO_INCREMENT PRIMARY KEY,
    folio           VARCHAR(30) NOT NULL UNIQUE,
    id_usuario      INT NOT NULL,
    id_cliente      INT,
    fecha_venta     DATETIME NOT NULL DEFAULT CURRENT_TIMESTAMP,
    subtotal        DECIMAL(10,2) NOT NULL DEFAULT 0,
    descuento       DECIMAL(10,2) NOT NULL DEFAULT 0,
    total           DECIMAL(10,2) NOT NULL DEFAULT 0,
    metodo_pago     ENUM('EFECTIVO', 'TARJETA', 'TRANSFERENCIA', 'MIXTO') NOT NULL DEFAULT 'EFECTIVO',
    monto_recibido  DECIMAL(10,2) NOT NULL DEFAULT 0,
    cambio          DECIMAL(10,2) NOT NULL DEFAULT 0,
    estado          ENUM('COMPLETADA', 'CANCELADA') NOT NULL DEFAULT 'COMPLETADA',
    CONSTRAINT fk_venta_usuario
        FOREIGN KEY (id_usuario) REFERENCES usuarios(id_usuario),
    CONSTRAINT fk_venta_cliente
        FOREIGN KEY (id_cliente) REFERENCES clientes(id_cliente)
        ON DELETE SET NULL,
    INDEX idx_fecha_venta (fecha_venta)
);

-- ------------------------------------------------------------
-- Detalle de ventas (una fila por producto vendido)
-- costo_unitario guarda el precio de compra al momento de vender,
-- para calcular la utilidad sin que cambie si el costo se modifica.
-- ------------------------------------------------------------
CREATE TABLE IF NOT EXISTS detalle_ventas (
    id_detalle      INT AUTO_INCREMENT PRIMARY KEY,
    id_venta        INT NOT NULL,
    id_producto     INT NOT NULL,
    cantidad        DECIMAL(10,2) NOT NULL,
    precio_unitario DECIMAL(10,2) NOT NULL,
    costo_unitario  DECIMAL(10,2) NOT NULL DEFAULT 0,
    descuento       DECIMAL(10,2) NOT NULL DEFAULT 0,
    subtotal        DECIMAL(10,2) NOT NULL,
    CONSTRAINT fk_detalle_venta
        FOREIGN KEY (id_venta) REFERENCES ventas(id_venta)
        ON DELETE CASCADE,
    CONSTRAINT fk_detalle_producto
        FOREIGN KEY (id_producto) REFERENCES productos(id_producto)
);

-- ------------------------------------------------------------
-- Movimientos de inventario (entradas, cancelaciones, ajustes)
-- ------------------------------------------------------------
CREATE TABLE IF NOT EXISTS movimientos_inventario (
    id_movimiento    INT AUTO_INCREMENT PRIMARY KEY,
    id_producto      INT NOT NULL,
    tipo_movimiento  ENUM('ENTRADA', 'SALIDA', 'AJUSTE', 'VENTA') NOT NULL,
    cantidad         DECIMAL(10,2) NOT NULL,
    stock_anterior   DECIMAL(10,2) NOT NULL,
    stock_nuevo      DECIMAL(10,2) NOT NULL,
    motivo           VARCHAR(255),
    id_usuario       INT,
    id_venta         INT,
    fecha_movimiento DATETIME NOT NULL DEFAULT CURRENT_TIMESTAMP,
    CONSTRAINT fk_movimiento_producto
        FOREIGN KEY (id_producto) REFERENCES productos(id_producto),
    CONSTRAINT fk_movimiento_usuario
        FOREIGN KEY (id_usuario) REFERENCES usuarios(id_usuario)
        ON DELETE SET NULL,
    CONSTRAINT fk_movimiento_venta
        FOREIGN KEY (id_venta) REFERENCES ventas(id_venta)
        ON DELETE SET NULL,
    INDEX idx_fecha_movimiento (fecha_movimiento)
);

-- ------------------------------------------------------------
-- Cortes de caja (turnos)
-- ------------------------------------------------------------
CREATE TABLE IF NOT EXISTS cortes_caja (
    id_corte        INT AUTO_INCREMENT PRIMARY KEY,
    id_usuario      INT NOT NULL,
    fecha_apertura  DATETIME NOT NULL,
    fecha_cierre    DATETIME,
    monto_inicial   DECIMAL(10,2) NOT NULL DEFAULT 0,
    monto_final     DECIMAL(10,2),
    diferencia      DECIMAL(10,2),
    total_ventas    DECIMAL(10,2) NOT NULL DEFAULT 0,
    estado          ENUM('ABIERTO', 'CERRADO') NOT NULL DEFAULT 'ABIERTO',
    CONSTRAINT fk_corte_usuario
        FOREIGN KEY (id_usuario) REFERENCES usuarios(id_usuario)
);

-- ------------------------------------------------------------
-- Configuración del negocio (pares clave / valor)
-- ------------------------------------------------------------
CREATE TABLE IF NOT EXISTS configuracion (
    clave VARCHAR(50)  NOT NULL PRIMARY KEY,
    valor VARCHAR(500) NOT NULL DEFAULT ''
);

-- ------------------------------------------------------------
-- Datos iniciales
-- Usuario:     admin
-- Contraseña:  admin123   (CAMBIARLA en el primer inicio de sesión)
-- ------------------------------------------------------------
INSERT INTO usuarios (nombre_usuario, nombre_completo, password_hash, rol)
SELECT 'admin', 'Administrador', '$2a$11$eE3jTTbCcaGo..9KVrtlBevX6aQ77dbGu8h/pOh64vVTdA/zRbWP2', 'ADMIN'
FROM DUAL
WHERE NOT EXISTS (SELECT 1 FROM usuarios WHERE nombre_usuario = 'admin');

INSERT INTO categorias (nombre, descripcion)
SELECT 'General', 'Categoría por defecto'
FROM DUAL
WHERE NOT EXISTS (SELECT 1 FROM categorias WHERE nombre = 'General');

-- ------------------------------------------------------------
-- OPCIONAL (recomendado): usuario de MySQL propio para el programa,
-- en lugar de usar "root". Quita los "-- " del inicio de las líneas,
-- cambia la contraseña y ejecuta SOLO este bloque.
--
-- CREATE USER 'pdv_app'@'localhost' IDENTIFIED BY 'CAMBIA_ESTA_CONTRASENA';
-- GRANT ALL PRIVILEGES ON pos_db.* TO 'pdv_app'@'localhost';
-- GRANT PROCESS ON *.* TO 'pdv_app'@'localhost';   -- lo necesitan los respaldos
-- FLUSH PRIVILEGES;
--
-- Después, en appsettings.json usa User=pdv_app y esa contraseña.
-- ------------------------------------------------------------

-- ------------------------------------------------------------
-- Comprobación (opcional): ejecuta estas dos líneas por separado.
-- Deben salir 9 tablas y un usuario "admin" con rol ADMIN.
--
--   SHOW TABLES;
--   SELECT nombre_usuario, rol FROM usuarios;
-- ------------------------------------------------------------
