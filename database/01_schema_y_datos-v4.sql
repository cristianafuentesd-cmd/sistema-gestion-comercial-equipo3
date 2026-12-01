-- ============================================================================
-- PROYECTO: Sistema de Gestión Comercial - Módulo #3: Proveedores y Compras
-- MOTOR: MySQL 5.6/5.7/8.0+ / MariaDB (Compatible con WampServer / phpMyAdmin)
-- ESTÁNDAR: Nomenclatura y Restricciones adaptadas (Esquema: PC)
-- ============================================================================

DROP DATABASE IF EXISTS db_gestion_comercial_pc;
CREATE DATABASE db_gestion_comercial_pc
  CHARACTER SET utf8mb4
  COLLATE utf8mb4_unicode_ci;

USE db_gestion_comercial_pc;

-- ----------------------------------------------------------------------------
-- 1. TABLA: PC_PROVEEDOR (Catálogo principal de proveedores)
-- ----------------------------------------------------------------------------
CREATE TABLE PC_PROVEEDOR (
    COD_PROVEEDOR     INT AUTO_INCREMENT COMMENT 'Codigo identificador del proveedor [ABR:CODPROVE]',
    NOM_PROVEEDOR     VARCHAR(120) NOT NULL COMMENT 'Nombre o razon social del proveedor [ABR:NOMPROVE]',
    NOM_CONTACTO      VARCHAR(100) NOT NULL COMMENT 'Nombre de la persona de contacto [ABR:NOMCONTA]',
    NUM_TELEFONO      VARCHAR(25)  NOT NULL COMMENT 'Numero telefonico de contacto [ABR:NUMTELEF]',
    DES_CORREO        VARCHAR(120) NULL     COMMENT 'Correo electronico del proveedor [ABR:DESCORRE]',
    DIR_PROVEEDOR     VARCHAR(250) NULL     COMMENT 'Direccion fisica del proveedor [ABR:DIRPROVE]',
    IND_ESTADO        CHAR(1)      NOT NULL DEFAULT 'A' COMMENT 'Indicador de estado: A=Activo, I=Inactivo [ABR:INDESTAD]',
    USR_ADICION       VARCHAR(30)  NOT NULL DEFAULT 'SISTEMA' COMMENT 'Usuario que registro la fila [ABR:USRADICI]',
    FEC_ADICION       TIMESTAMP    NOT NULL DEFAULT CURRENT_TIMESTAMP COMMENT 'Fecha y hora de creacion [ABR:FECADICI]',
    USR_MODIFICACION  VARCHAR(30)  NULL     COMMENT 'Usuario que modifico la fila [ABR:USRMODIF]',
    FEC_MODIFICACION  DATETIME     NULL     DEFAULT NULL COMMENT 'Fecha y hora de modificacion [ABR:FECMODIF]',

    CONSTRAINT PK_PCPROVEEDOR PRIMARY KEY (COD_PROVEEDOR),
    CONSTRAINT CK_PCPROVEEDOR_INDESTAD CHECK (IND_ESTADO IN ('A', 'I'))
) ENGINE=InnoDB COMMENT='Catalogo de proveedores comerciales [ABR:PCPROVEEDOR]';

-- ----------------------------------------------------------------------------
-- 2. TABLA: PC_PRODUCTO (Tabla auxiliar de productos con datos de prueba)
-- ----------------------------------------------------------------------------
CREATE TABLE PC_PRODUCTO (
    COD_PRODUCTO      INT AUTO_INCREMENT COMMENT 'Codigo identificador del producto [ABR:CODPRODU]',
    COD_SKU           VARCHAR(30)  NOT NULL COMMENT 'Codigo unico de referencia del producto [ABR:CODSKUPR]',
    NOM_PRODUCTO      VARCHAR(120) NOT NULL COMMENT 'Nombre descriptivo del producto [ABR:NOMPRODU]',
    DES_PRODUCTO      VARCHAR(250) NULL     COMMENT 'Descripcion general del producto [ABR:DESPRODU]',
    MON_COSTO_REF     DECIMAL(12,2) NOT NULL DEFAULT 0.00 COMMENT 'Costo unitario de referencia en lempiras [ABR:MONCOSTR]',
    IND_ESTADO        CHAR(1)      NOT NULL DEFAULT 'A' COMMENT 'Indicador de estado: A=Activo, I=Inactivo [ABR:INDESTAD]',
    USR_ADICION       VARCHAR(30)  NOT NULL DEFAULT 'SISTEMA' COMMENT 'Usuario que registro la fila [ABR:USRADICI]',
    FEC_ADICION       TIMESTAMP    NOT NULL DEFAULT CURRENT_TIMESTAMP COMMENT 'Fecha y hora de creacion [ABR:FECADICI]',
    USR_MODIFICACION  VARCHAR(30)  NULL     COMMENT 'Usuario que modifico la fila [ABR:USRMODIF]',
    FEC_MODIFICACION  DATETIME     NULL     DEFAULT NULL COMMENT 'Fecha y hora de modificacion [ABR:FECMODIF]',

    CONSTRAINT PK_PCPRODUCTOS PRIMARY KEY (COD_PRODUCTO),
    CONSTRAINT UK_PCPRODUCTOS_CODSKUPR UNIQUE (COD_SKU),
    CONSTRAINT CK_PCPRODUCTOS_MONCOSTR CHECK (MON_COSTO_REF >= 0),
    CONSTRAINT CK_PCPRODUCTOS_INDESTAD CHECK (IND_ESTADO IN ('A', 'I'))
) ENGINE=InnoDB COMMENT='Catalogo auxiliar de productos para compras [ABR:PCPRODUCTOS]';

-- ----------------------------------------------------------------------------
-- 3. TABLA: PC_COMPRA (Cabecera de compras)
-- ----------------------------------------------------------------------------
CREATE TABLE PC_COMPRA (
    COD_COMPRA        INT AUTO_INCREMENT COMMENT 'Codigo identificador de la compra [ABR:CODCOMPR]',
    COD_PROVEEDOR     INT          NOT NULL COMMENT 'Codigo del proveedor asociado [ABR:CODPROVE]',
    FEC_COMPRA        DATE         NOT NULL COMMENT 'Fecha de emision de la compra [ABR:FECCOMPR]',
    IND_ESTADO        CHAR(1)      NOT NULL DEFAULT 'V' COMMENT 'Estado de compra: V=Vigente, A=Anulada [ABR:INDESTAD]',
    TOT_COMPRA        DECIMAL(12,2) NOT NULL DEFAULT 0.00 COMMENT 'Monto total de la compra en lempiras [ABR:TOTCOMPR]',
    DES_OBSERVACION   VARCHAR(250) NULL     COMMENT 'Observaciones o motivo de anulacion [ABR:DESOBSER]',
    USR_ADICION       VARCHAR(30)  NOT NULL DEFAULT 'SISTEMA' COMMENT 'Usuario que registro la compra [ABR:USRADICI]',
    FEC_ADICION       TIMESTAMP    NOT NULL DEFAULT CURRENT_TIMESTAMP COMMENT 'Fecha y hora de creacion [ABR:FECADICI]',
    USR_MODIFICACION  VARCHAR(30)  NULL     COMMENT 'Usuario que modifico o anulo [ABR:USRMODIF]',
    FEC_MODIFICACION  DATETIME     NULL     DEFAULT NULL COMMENT 'Fecha y hora de modificacion [ABR:FECMODIF]',

    CONSTRAINT PK_PCCOMPRACAB PRIMARY KEY (COD_COMPRA),
    CONSTRAINT FK_PCCOMPRACAB_PCPROVEEDOR FOREIGN KEY (COD_PROVEEDOR)
        REFERENCES PC_PROVEEDOR (COD_PROVEEDOR)
        ON UPDATE RESTRICT
        ON DELETE RESTRICT,
    CONSTRAINT CK_PCCOMPRACAB_INDESTAD CHECK (IND_ESTADO IN ('V', 'A')),
    CONSTRAINT CK_PCCOMPRACAB_TOTCOMPR CHECK (TOT_COMPRA >= 0)
) ENGINE=InnoDB COMMENT='Cabecera de ordenes y registros de compra [ABR:PCCOMPRACAB]';

CREATE INDEX IDX_PCCOMPRACAB_1 ON PC_COMPRA (COD_PROVEEDOR);
CREATE INDEX IDX_PCCOMPRACAB_2 ON PC_COMPRA (FEC_COMPRA);
CREATE INDEX IDX_PCCOMPRACAB_3 ON PC_COMPRA (IND_ESTADO);

-- ----------------------------------------------------------------------------
-- 4. TABLA: PC_DETALLE_COMPRA (Líneas de detalle por compra)
-- ----------------------------------------------------------------------------
CREATE TABLE PC_DETALLE_COMPRA (
    COD_DETALLE       INT AUTO_INCREMENT COMMENT 'Codigo identificador de la linea de detalle [ABR:CODDETAL]',
    COD_COMPRA        INT           NOT NULL COMMENT 'Codigo de la compra cabecera [ABR:CODCOMPR]',
    COD_PRODUCTO      INT           NOT NULL COMMENT 'Codigo del producto comprado [ABR:CODPRODU]',
    CAN_COMPRADA      INT           NOT NULL COMMENT 'Cantidad de unidades compradas [ABR:CANCOMPR]',
    MON_COSTO_UNIT    DECIMAL(12,2) NOT NULL COMMENT 'Costo unitario en lempiras [ABR:MONCOSTO]',
    TOT_SUBTOTAL      DECIMAL(12,2) NOT NULL COMMENT 'Subtotal de linea (cantidad por costo) [ABR:TOTSUBTO]',

    CONSTRAINT PK_PCDETCOMPRA PRIMARY KEY (COD_DETALLE),
    CONSTRAINT FK_PCDETCOMPRA_PCCOMPRACAB FOREIGN KEY (COD_COMPRA)
        REFERENCES PC_COMPRA (COD_COMPRA)
        ON UPDATE RESTRICT
        ON DELETE RESTRICT,
    CONSTRAINT FK_PCDETCOMPRA_PCPRODUCTOS FOREIGN KEY (COD_PRODUCTO)
        REFERENCES PC_PRODUCTO (COD_PRODUCTO)
        ON UPDATE RESTRICT
        ON DELETE RESTRICT,
    CONSTRAINT UK_PCDETCOMPRA_COMPRPRD UNIQUE (COD_COMPRA, COD_PRODUCTO),
    CONSTRAINT CK_PCDETCOMPRA_CANCOMPR CHECK (CAN_COMPRADA > 0),
    CONSTRAINT CK_PCDETCOMPRA_MONCOSTO CHECK (MON_COSTO_UNIT >= 0),
    CONSTRAINT CK_PCDETCOMPRA_TOTSUBTO CHECK (TOT_SUBTOTAL >= 0)
) ENGINE=InnoDB COMMENT='Detalle de productos por compra [ABR:PCDETCOMPRA]';

CREATE INDEX IDX_PCDETCOMPRA_1 ON PC_DETALLE_COMPRA (COD_COMPRA);
CREATE INDEX IDX_PCDETCOMPRA_2 ON PC_DETALLE_COMPRA (COD_PRODUCTO);

-- ============================================================================
-- DATOS DE PRUEBA (Mínimo 5 proveedores, 5 productos y 3 compras completas)
-- ============================================================================

INSERT INTO PC_PROVEEDOR (NOM_PROVEEDOR, NOM_CONTACTO, NUM_TELEFONO, DES_CORREO, DIR_PROVEEDOR, IND_ESTADO) VALUES
('Distribuidora Industrial Sula S.A.', 'Carlos Mendoza',    '2550-1122', 'ventas@distrisula.hn',    'Blvd. del Norte, San Pedro Sula', 'A'),
('Suministros Tecnológicos del Valle', 'Andrea Castellanos', '2552-3344', 'acastellanos@sumitec.hn', 'Barrio Guamilito, 4 Ave, SPS',    'A'),
('Importadora Comercial Cortés',       'Roberto Zelaya',     '2557-8899', 'rzelaya@imporcortes.hn',  'Col. Universidad, San Pedro Sula','A'),
('Papelería y Oficina Honduras',       'Elena Martínez',     '2231-4455', 'pedidos@papeleriahn.com', 'Blvd. Morazán, Tegucigalpa',      'A'),
('Mayorista de Abarrotes El Centro',   'Jorge Pineda',       '2553-7766', 'jpineda@elcentro.hn',     '3 Calle SO, San Pedro Sula',      'A');

INSERT INTO PC_PRODUCTO (COD_SKU, NOM_PRODUCTO, DES_PRODUCTO, MON_COSTO_REF, IND_ESTADO) VALUES
('PRD-001', 'Monitor LED 24 Pulgadas Full HD', 'Monitor IPS 75Hz HDMI/VGA',           3200.00, 'A'),
('PRD-002', 'Teclado Mecánico USB Español',    'Teclado retroiluminado distribución LA', 850.00, 'A'),
('PRD-003', 'Mouse Óptico Inalámbrico',        'Mouse ergonómico 1600 DPI',             320.00, 'A'),
('PRD-004', 'Resma Papel Bond Carta 75g',      'Paquete de 500 hojas blancas',          115.00, 'A'),
('PRD-005', 'Impresora Multifuncional Wi-Fi',  'Sistema de tinta continua a color',    4800.00, 'A');

INSERT INTO PC_COMPRA (COD_PROVEEDOR, FEC_COMPRA, IND_ESTADO, TOT_COMPRA, DES_OBSERVACION) VALUES
(2, '2026-11-20', 'V', 10650.00, 'Reposición de equipo de cómputo oficina');

INSERT INTO PC_DETALLE_COMPRA (COD_COMPRA, COD_PRODUCTO, CAN_COMPRADA, MON_COSTO_UNIT, TOT_SUBTOTAL) VALUES
(1, 1, 2, 3200.00, 6400.00),
(1, 2, 5,  850.00, 4250.00);

INSERT INTO PC_COMPRA (COD_PROVEEDOR, FEC_COMPRA, IND_ESTADO, TOT_COMPRA, DES_OBSERVACION) VALUES
(4, '2026-11-24', 'V', 2430.00, 'Insumos mensuales de papelería y periféricos');

INSERT INTO PC_DETALLE_COMPRA (COD_COMPRA, COD_PRODUCTO, CAN_COMPRADA, MON_COSTO_UNIT, TOT_SUBTOTAL) VALUES
(2, 4, 10, 115.00, 1150.00),
(2, 3,  4, 320.00, 1280.00);

INSERT INTO PC_COMPRA (COD_PROVEEDOR, FEC_COMPRA, IND_ESTADO, TOT_COMPRA, DES_OBSERVACION) VALUES
(3, '2026-11-26', 'A', 6500.00, 'Compra anulada por duplicidad de orden con proveedor');

INSERT INTO PC_DETALLE_COMPRA (COD_COMPRA, COD_PRODUCTO, CAN_COMPRADA, MON_COSTO_UNIT, TOT_SUBTOTAL) VALUES
(3, 5, 1, 4800.00, 4800.00),
(3, 2, 2,  850.00, 1700.00);
