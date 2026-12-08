PRAGMA foreign_keys = ON;


CREATE TABLE PROVEEDORES (
    proveedor_id INTEGER PRIMARY KEY AUTOINCREMENT,
    nombre_proveedor TEXT NOT NULL UNIQUE,
    tiempo_entrega_dias INTEGER NOT NULL CHECK (tiempo_entrega_dias >= 1),
    telefono TEXT
);

CREATE TABLE PRODUCTOS (
    producto_id INTEGER PRIMARY KEY AUTOINCREMENT,
    sku TEXT NOT NULL UNIQUE,
    nombre_producto TEXT NOT NULL,
    categoria TEXT NOT NULL CHECK (categoria IN ('ELECTRONICA', 'ABARROTES', 'BEBIDAS', 'FERRETERIA', 'PAPELERIA')),
    proveedor_id INTEGER NOT NULL REFERENCES PROVEEDORES(proveedor_id) ON DELETE RESTRICT,
    costo_unitario REAL NOT NULL CHECK (costo_unitario > 0),
    precio_venta REAL NOT NULL CHECK (precio_venta >= costo_unitario),
    stock_actual INTEGER NOT NULL DEFAULT 0 CHECK (stock_actual >= 0),
    punto_reorden INTEGER NOT NULL DEFAULT 20 CHECK (punto_reorden >= 0)
);

CREATE TABLE MOVIMIENTOS_INVENTARIO (
    movimiento_id INTEGER PRIMARY KEY AUTOINCREMENT,
    producto_id INTEGER NOT NULL REFERENCES PRODUCTOS(producto_id) ON DELETE RESTRICT,
    tipo_movimiento TEXT NOT NULL CHECK (tipo_movimiento IN ('ENTRADA', 'SALIDA', 'MERMA')),
    cantidad INTEGER NOT NULL CHECK (cantidad > 0),
    fecha_movimiento TEXT NOT NULL DEFAULT (datetime('now', 'localtime')),
    referencia TEXT
);

CREATE TABLE HISTORICO_DEMANDA (
    historico_id INTEGER PRIMARY KEY AUTOINCREMENT,
    producto_id INTEGER NOT NULL REFERENCES PRODUCTOS(producto_id) ON DELETE CASCADE,
    fecha TEXT NOT NULL CHECK (strftime('%Y', fecha) = '2026'),
    unidades_vendidas INTEGER NOT NULL CHECK (unidades_vendidas >= 0),
    ingreso_total REAL NOT NULL CHECK (ingreso_total >= 0),
    stock_cierre INTEGER NOT NULL CHECK (stock_cierre >= 0),
    UNIQUE (producto_id, fecha)
);

CREATE TABLE MODELOS_PREDICTIVOS (
    modelo_id INTEGER PRIMARY KEY AUTOINCREMENT,
    nombre_modelo TEXT NOT NULL UNIQUE,
    tipo_modelo TEXT NOT NULL CHECK (tipo_modelo IN ('ARIMA', 'SARIMA', 'XGBOOST', 'SUAVIZADO_EXPONENCIAL')),
    hiperparametros TEXT CHECK (hiperparametros IS NULL OR json_valid(hiperparametros)),
    fecha_creacion TEXT NOT NULL,
    estado TEXT NOT NULL DEFAULT 'ACTIVO' CHECK (estado IN ('ACTIVO', 'INACTIVO', 'EN_PRUEBA'))
);

CREATE TABLE PRONOSTICOS_DEMANDA (
    pronostico_id INTEGER PRIMARY KEY AUTOINCREMENT,
    modelo_id INTEGER NOT NULL REFERENCES MODELOS_PREDICTIVOS(modelo_id) ON DELETE CASCADE,
    producto_id INTEGER NOT NULL REFERENCES PRODUCTOS(producto_id) ON DELETE CASCADE,
    fecha_generacion TEXT NOT NULL,
    fecha_horizonte TEXT NOT NULL CHECK (fecha_horizonte > fecha_generacion),
    demanda_predicha REAL NOT NULL CHECK (demanda_predicha >= 0),
    intervalo_inferior REAL,
    intervalo_superior REAL,
    confianza REAL NOT NULL CHECK (confianza > 0 AND confianza <= 1),
    CHECK (intervalo_inferior <= demanda_predicha AND demanda_predicha <= intervalo_superior)
);

CREATE TABLE METRICAS_MODELOS (
    metrica_id INTEGER PRIMARY KEY AUTOINCREMENT,
    modelo_id INTEGER NOT NULL REFERENCES MODELOS_PREDICTIVOS(modelo_id) ON DELETE CASCADE,
    fecha_evaluacion TEXT NOT NULL,
    mae REAL NOT NULL CHECK (mae >= 0),
    rmse REAL NOT NULL CHECK (rmse >= 0),
    mape REAL NOT NULL CHECK (mape >= 0),
    r2_score REAL CHECK (r2_score <= 1)
);


-- ======================
-- INSERCION DE DATOS --
-- ======================


INSERT INTO PROVEEDORES (nombre_proveedor, tiempo_entrega_dias, telefono) VALUES
('TechDistribuidora del Bajío', 3, '443-312-4501'),
('Alimentos Integrales MX', 2, '443-318-9920'),
('Bebidas del Centro S.A.', 1, '443-320-1144'),
('Suministros Industriales Michoacán', 5, '443-315-7788'),
('Corporativo Papelero Nacional', 4, '55-5412-8890');


INSERT INTO PRODUCTOS (sku, nombre_producto, categoria, proveedor_id, costo_unitario, precio_venta, stock_actual, punto_reorden) VALUES
('ELEC-001', 'Monitor LED 24" Full HD', 'ELECTRONICA', 1, 2150.00, 2990.00, 48, 30),
('ELEC-002', 'Teclado Mecánico RGB', 'ELECTRONICA', 1, 680.00, 1050.00, 18, 35),
('ELEC-003', 'Disco SSD NVMe 1TB', 'ELECTRONICA', 1, 920.00, 1390.00, 65, 40),
('ABAR-001', 'Café Molido Gourmet 1kg', 'ABARROTES', 2, 145.00, 225.00, 25, 60),
('ABAR-002', 'Aceite Vegetal Caja 12x1L', 'ABARROTES', 2, 360.00, 465.00, 90, 50),
('BEB-001', 'Agua Purificada 24x600ml', 'BEBIDAS', 3, 78.00, 115.00, 75, 110),
('FERR-001', 'Taladro Percutor 20V', 'FERRETERIA', 4, 1450.00, 2190.00, 9, 20),
('PAP-001', 'Caja Papel Bond 5000 Hojas', 'PAPELERIA', 5, 540.00, 730.00, 80, 45);


INSERT INTO MOVIMIENTOS_INVENTARIO (producto_id, tipo_movimiento, cantidad, fecha_movimiento, referencia) VALUES
(1, 'ENTRADA', 60, '2026-11-01 09:30:00', 'OC-101'),
(1, 'SALIDA', 12, '2026-11-05 14:20:00', 'FAC-801'),
(2, 'SALIDA', 22, '2026-11-06 16:45:00', 'FAC-802'),
(4, 'SALIDA', 40, '2026-11-10 11:10:00', 'FAC-815'),
(4, 'MERMA', 5, '2026-11-12 18:00:00', 'MER-004'),
(6, 'SALIDA', 65, '2026-11-15 13:05:00', 'FAC-830'),
(7, 'SALIDA', 11, '2026-11-18 12:15:00', 'FAC-842');

INSERT INTO HISTORICO_DEMANDA (producto_id, fecha, unidades_vendidas, ingreso_total, stock_cierre) VALUES
(1, '2026-11-24', 10, 29900.00, 50),
(1, '2026-11-25', 14, 41860.00, 48),
(2, '2026-11-25', 22, 23100.00, 18),
(4, '2026-11-25', 45, 10125.00, 25),
(6, '2026-11-25', 85, 9775.00, 75),
(7, '2026-11-25', 11, 24090.00, 9),
(8, '2026-11-25', 18, 13140.00, 80);


INSERT INTO MODELOS_PREDICTIVOS (nombre_modelo, tipo_modelo, hiperparametros, fecha_creacion, estado) VALUES
('ARIMA_Base', 'ARIMA', '{"p": 1, "d": 1, "q": 1}', '2026-01-15', 'ACTIVO'),
('SARIMA_Estacional', 'SARIMA', '{"p": 1, "d": 1, "q": 1, "s": 12}', '2026-02-01', 'ACTIVO'),
('XGBoost_Demanda', 'XGBOOST', '{"n_estimators": 200, "max_depth": 6}', '2026-03-10', 'ACTIVO'),
('HoltWinters_Exp', 'SUAVIZADO_EXPONENCIAL', '{"alpha": 0.3, "beta": 0.1}', '2026-04-05', 'EN_PRUEBA');


INSERT INTO PRONOSTICOS_DEMANDA (modelo_id, producto_id, fecha_generacion, fecha_horizonte, demanda_predicha, intervalo_inferior, intervalo_superior, confianza) VALUES
(2, 1, '2026-11-20', '2026-11-25', 13.5, 11.0, 16.0, 0.95),
(3, 1, '2026-11-20', '2026-11-25', 14.2, 12.0, 16.5, 0.95),
(3, 2, '2026-11-20', '2026-11-25', 24.0, 20.0, 28.0, 0.95),
(2, 4, '2026-11-20', '2026-11-25', 43.0, 38.0, 48.0, 0.95),
(1, 6, '2026-11-20', '2026-11-25', 80.0, 70.0, 90.0, 0.90),
(3, 4, '2026-11-26', '2026-12-10', 55.0, 48.0, 62.0, 0.95),
(3, 7, '2026-11-26', '2026-12-10', 15.0, 11.0, 19.0, 0.90);


INSERT INTO METRICAS_MODELOS (modelo_id, fecha_evaluacion, mae, rmse, mape, r2_score) VALUES
(1, '2026-10-31', 4.85, 6.12, 0.089, 0.842),
(2, '2026-10-31', 3.21, 4.05, 0.054, 0.915),
(3, '2026-10-31', 2.74, 3.48, 0.043, 0.938),
(1, '2026-11-26', 4.52, 5.89, 0.081, 0.856),
(2, '2026-11-26', 2.95, 3.72, 0.049, 0.924),
(3, '2026-11-26', 2.41, 3.11, 0.038, 0.949),
(4, '2026-11-26', 5.60, 7.15, 0.112, 0.789);



DROP VIEW IF EXISTS VW_HISTORICO_PARTICIONADO;
DROP VIEW IF EXISTS VW_RENDIMIENTO_MODELOS;
DROP VIEW IF EXISTS VW_ALERTAS_INVENTARIO;

DROP TABLE IF EXISTS METRICAS_MODELOS;
DROP TABLE IF EXISTS PRONOSTICOS_DEMANDA;
DROP TABLE IF EXISTS HISTORICO_DEMANDA_2025;
DROP TABLE IF EXISTS HISTORICO_DEMANDA;
DROP TABLE IF EXISTS MOVIMIENTOS_INVENTARIO;
DROP TABLE IF EXISTS MODELOS_PREDICTIVOS;
DROP TABLE IF EXISTS PRODUCTOS;
DROP TABLE IF EXISTS PROVEEDORES;


-- ======================
-- CONSULTAS BASICAS (15) --
-- ======================

-- Consulta 1 
SELECT p.sku, p.nombre_producto, p.stock_actual, p.punto_reorden,
    pr.nombre_proveedor, pr.tiempo_entrega_dias AS lead_time,
    (p.punto_reorden * 2 - p.stock_actual) AS pedido_sugerido
FROM PRODUCTOS p
JOIN PROVEEDORES pr ON p.proveedor_id = pr.proveedor_id
WHERE p.stock_actual <= p.punto_reorden
ORDER BY p.stock_actual ASC;


-- Consulta 2 
SELECT p.sku, p.nombre_producto, mp.nombre_modelo,
    pd.fecha_generacion, pd.fecha_horizonte, pd.demanda_predicha,
    ROUND(pd.confianza * 100.0, 1) AS confianza_pct
FROM PRONOSTICOS_DEMANDA pd
JOIN PRODUCTOS p ON pd.producto_id = p.producto_id
JOIN MODELOS_PREDICTIVOS mp ON pd.modelo_id = mp.modelo_id
WHERE mp.estado = 'ACTIVO'
ORDER BY pd.fecha_horizonte DESC, pd.confianza DESC;


-- Consulta 3
SELECT p.sku, mp.nombre_modelo, pd.fecha_horizonte,
    pd.demanda_predicha, hd.unidades_vendidas AS demanda_real,
    ROUND(ABS(pd.demanda_predicha - hd.unidades_vendidas), 2) AS error_abs,
    ROUND((ABS(pd.demanda_predicha - hd.unidades_vendidas) / NULLIF(hd.unidades_vendidas, 0)) * 100.0, 2) AS mape_pct
FROM PRONOSTICOS_DEMANDA pd
JOIN HISTORICO_DEMANDA hd ON pd.producto_id = hd.producto_id AND pd.fecha_horizonte = hd.fecha
JOIN PRODUCTOS p ON pd.producto_id = p.producto_id
JOIN MODELOS_PREDICTIVOS mp ON pd.modelo_id = mp.modelo_id
ORDER BY mape_pct ASC;


-- Consulta 4
SELECT mp.nombre_modelo, mp.tipo_modelo, mm.fecha_evaluacion,
       mm.mae, mm.rmse, ROUND(mm.mape * 100.0, 2) AS mape_pct, mm.r2_score
FROM METRICAS_MODELOS mm
JOIN MODELOS_PREDICTIVOS mp ON mm.modelo_id = mp.modelo_id
WHERE mm.fecha_evaluacion = (
    SELECT MAX(fecha_evaluacion) FROM METRICAS_MODELOS WHERE modelo_id = mp.modelo_id)
ORDER BY mm.rmse ASC;


-- Consulta 5 
SELECT categoria,
    COUNT(*) AS total_skus,
    SUM(stock_actual) AS unidades_totales,
    ROUND(SUM(stock_actual * costo_unitario), 2) AS valor_costo,
    ROUND(SUM(stock_actual * (precio_venta - costo_unitario)), 2) AS utilidad_potencial
FROM PRODUCTOS
GROUP BY categoria
ORDER BY valor_costo DESC;


-- Consulta 6 
SELECT p.sku, p.nombre_producto, p.stock_actual,
    pd.fecha_horizonte, pd.demanda_predicha,
    ROUND(p.stock_actual - pd.demanda_predicha, 2) AS balance_proyectado,
    CASE WHEN p.stock_actual < pd.demanda_predicha THEN 'DÉFICIT PROYECTADO'
        ELSE 'COBERTURA SUFICIENTE' END AS diagnostico
FROM PRONOSTICOS_DEMANDA pd
JOIN PRODUCTOS p ON pd.producto_id = p.producto_id
WHERE pd.fecha_horizonte > '2026-11-26'
ORDER BY balance_proyectado ASC;


-- Consulta 7
SELECT mp.nombre_modelo, mm.fecha_evaluacion, mm.mae, mm.rmse, mm.r2_score
FROM METRICAS_MODELOS mm
JOIN MODELOS_PREDICTIVOS mp ON mm.modelo_id = mp.modelo_id
WHERE mp.estado = 'ACTIVO'
ORDER BY mp.nombre_modelo, mm.fecha_evaluacion ASC;


-- Consulta 8 
SELECT tipo_movimiento,
    COUNT(*) AS total_operaciones,
    SUM(cantidad) AS unidades_movidas,
    ROUND(SUM(mi.cantidad * p.costo_unitario), 2) AS valor_movimiento
FROM MOVIMIENTOS_INVENTARIO mi
JOIN PRODUCTOS p ON mi.producto_id = p.producto_id
GROUP BY tipo_movimiento
ORDER BY unidades_movidas DESC;


-- Consulta 9 
SELECT p.sku, p.nombre_producto,
    COUNT(hd.historico_id) AS dias_registrados,
    SUM(hd.unidades_vendidas) AS demanda_acumulada,
    ROUND(AVG(hd.unidades_vendidas), 2) AS promedio_diario,
    ROUND(SUM(hd.ingreso_total), 2) AS ingresos_totales
FROM HISTORICO_DEMANDA hd
JOIN PRODUCTOS p ON hd.producto_id = p.producto_id
GROUP BY p.producto_id, p.sku, p.nombre_producto
ORDER BY ingresos_totales DESC;


|-- Consulta 10
WITH Ventas AS (
    SELECT p.sku, p.nombre_producto, SUM(hd.ingreso_total) AS ingreso
    FROM HISTORICO_DEMANDA hd
    JOIN PRODUCTOS p ON hd.producto_id = p.producto_id
    GROUP BY p.producto_id, p.sku, p.nombre_producto
)
SELECT sku, nombre_producto, ROUND(ingreso, 2) AS ingreso_total,
    ROUND((SUM(ingreso) OVER (ORDER BY ingreso DESC) / SUM(ingreso) OVER ()) * 100.0, 2) AS acumulado_pct,
    CASE WHEN (SUM(ingreso) OVER (ORDER BY ingreso DESC) / SUM(ingreso) OVER ()) <= 0.80 THEN 'CLASE A'
        WHEN (SUM(ingreso) OVER (ORDER BY ingreso DESC) / SUM(ingreso) OVER ()) <= 0.95 THEN 'CLASE B'
        ELSE 'CLASE C' END AS clase_abc
FROM Ventas
ORDER BY ingreso DESC;


-- Consulta 11
SELECT p.categoria, mp.nombre_modelo,
    COUNT(pd.pronostico_id) AS pronosticos,
    ROUND(AVG(pd.demanda_predicha), 2) AS demanda_media,
    ROUND(AVG(pd.confianza) * 100.0, 2) AS confianza_media_pct
FROM PRONOSTICOS_DEMANDA pd
JOIN PRODUCTOS p ON pd.producto_id = p.producto_id
JOIN MODELOS_PREDICTIVOS mp ON pd.modelo_id = mp.modelo_id
GROUP BY p.categoria, mp.nombre_modelo
ORDER BY p.categoria, confianza_media_pct DESC;


-- Consulta 12
SELECT p.categoria,
    COUNT(DISTINCT p.producto_id) AS total_productos,
    COUNT(DISTINCT pd.producto_id) AS productos_pronosticados,
    ROUND((COUNT(DISTINCT pd.producto_id) * 100.0) / COUNT(DISTINCT p.producto_id), 2) AS cobertura_pct
FROM PRODUCTOS p
LEFT JOIN PRONOSTICOS_DEMANDA pd ON p.producto_id = pd.producto_id
GROUP BY p.categoria
ORDER BY cobertura_pct DESC;


-- Consulta 13
SELECT p.sku, mp.nombre_modelo, pd.fecha_horizonte,
    pd.demanda_predicha, hd.unidades_vendidas AS real,
    ROUND((ABS(pd.demanda_predicha - hd.unidades_vendidas) / hd.unidades_vendidas) * 100.0, 2) AS error_pct
FROM PRONOSTICOS_DEMANDA pd
JOIN PRODUCTOS p ON pd.producto_id = p.producto_id
JOIN MODELOS_PREDICTIVOS mp ON pd.modelo_id = mp.modelo_id
JOIN HISTORICO_DEMANDA hd ON pd.producto_id = hd.producto_id AND pd.fecha_horizonte = hd.fecha
ORDER BY error_pct DESC
LIMIT 3;


-- Consulta 14
SELECT pr.nombre_proveedor, pr.tiempo_entrega_dias AS lead_time,
    COUNT(p.producto_id) AS skus_suministrados,
    SUM(CASE WHEN p.stock_actual <= p.punto_reorden THEN 1 ELSE 0 END) AS skus_en_alerta
FROM PROVEEDORES pr
LEFT JOIN PRODUCTOS p ON pr.proveedor_id = p.proveedor_id
GROUP BY pr.proveedor_id, pr.nombre_proveedor, pr.tiempo_entrega_dias
ORDER BY skus_en_alerta DESC, pr.tiempo_entrega_dias DESC;


-- Consulta 15
SELECT (SELECT COUNT(*) FROM PRODUCTOS) AS total_productos,
    (SELECT SUM(stock_actual) FROM PRODUCTOS) AS unidades_en_stock,
    (SELECT ROUND(SUM(stock_actual * costo_unitario), 2) FROM PRODUCTOS) AS valor_inventario,
    (SELECT COUNT(*) FROM PRODUCTOS WHERE stock_actual <= punto_reorden) AS alertas_reorden,
    (SELECT COUNT(*) FROM MODELOS_PREDICTIVOS WHERE estado = 'ACTIVO') AS modelos_activos,
    (SELECT COUNT(*) FROM PRONOSTICOS_DEMANDA) AS pronosticos_totales,
    (SELECT ROUND(MIN(mape) * 100.0, 2) FROM METRICAS_MODELOS) AS mejor_mape_pct;




-- ======================
--   INDICES COMPUESTOS   --
-- ======================


-- 1. Índices compuestos estratégicos
CREATE INDEX idx_mov_prod_fecha ON MOVIMIENTOS_INVENTARIO(producto_id, fecha_movimiento);
CREATE INDEX idx_hist_prod_fecha ON HISTORICO_DEMANDA(producto_id, fecha);
CREATE INDEX idx_pron_prod_horizonte ON PRONOSTICOS_DEMANDA(producto_id, fecha_horizonte);



-- 2. Particionamiento por Año (Tabla histórica 2025 + Tabla activa 2026 + Vista unificada)
CREATE TABLE HISTORICO_DEMANDA_2025 (
    historico_id INTEGER PRIMARY KEY AUTOINCREMENT,
    producto_id INTEGER NOT NULL REFERENCES PRODUCTOS(producto_id) ON DELETE CASCADE,
    fecha TEXT NOT NULL CHECK (strftime('%Y', fecha) = '2025'),
    unidades_vendidas INTEGER NOT NULL CHECK (unidades_vendidas >= 0),
    ingreso_total REAL NOT NULL CHECK (ingreso_total >= 0),
    stock_cierre INTEGER NOT NULL CHECK (stock_cierre >= 0),
    UNIQUE (producto_id, fecha)
);


INSERT INTO HISTORICO_DEMANDA_2025 (producto_id, fecha, unidades_vendidas, ingreso_total, stock_cierre) VALUES
(1, '2025-11-25', 11, 32890.00, 42),
(4, '2025-11-25', 38, 8550.00, 30);


CREATE VIEW VW_HISTORICO_PARTICIONADO AS
SELECT 'p2025' AS particion, historico_id, producto_id, fecha, unidades_vendidas, ingreso_total, stock_cierre
FROM HISTORICO_DEMANDA_2025
UNION ALL
SELECT 'p2026' AS particion, historico_id, producto_id, fecha, unidades_vendidas, ingreso_total, stock_cierre
FROM HISTORICO_DEMANDA;



-- 3. Vistas Analíticas para Consulta Rápida
CREATE VIEW VW_ALERTAS_INVENTARIO AS
SELECT p.sku, p.nombre_producto, p.categoria, p.stock_actual, p.punto_reorden,
    pr.nombre_proveedor, pr.tiempo_entrega_dias AS lead_time,
    CASE WHEN p.stock_actual <= p.punto_reorden THEN 'REORDENAR' ELSE 'OK' END AS estado_stock
FROM PRODUCTOS p
JOIN PROVEEDORES pr ON p.proveedor_id = pr.proveedor_id;


CREATE VIEW VW_RENDIMIENTO_MODELOS AS
SELECT mp.modelo_id, mp.nombre_modelo, mp.tipo_modelo, mp.estado,
    COUNT(DISTINCT pd.pronostico_id) AS total_pronosticos,
    ROUND(AVG(pd.confianza) * 100.0, 2) AS confianza_promedio_pct,
    ROUND(MIN(mm.mape) * 100.0, 2) AS mejor_mape_pct
FROM MODELOS_PREDICTIVOS mp
LEFT JOIN PRONOSTICOS_DEMANDA pd ON mp.modelo_id = pd.modelo_id
LEFT JOIN METRICAS_MODELOS mm ON mp.modelo_id = mm.modelo_id
GROUP BY mp.modelo_id, mp.nombre_modelo, mp.tipo_modelo, mp.estado;



-- Verificacion de uso de indices y planes de consulta
EXPLAIN QUERY PLAN SELECT * FROM HISTORICO_DEMANDA WHERE producto_id = 1 AND fecha >= '2026-11-01';


-- Consultas de vistas analíticas
SELECT * FROM VW_ALERTAS_INVENTARIO WHERE estado_stock = 'REORDENAR' ORDER BY stock_actual ASC;

SELECT * FROM VW_RENDIMIENTO_MODELOS WHERE estado = 'ACTIVO' ORDER BY mejor_mape_pct ASC;




-- =========================
--  TRANSACCIONES Y ERRORES  --
-- =========================


-- Trigger 1: Impide salidas o mermas superiores al stock disponible
CREATE TRIGGER trg_validar_movimiento
BEFORE INSERT ON MOVIMIENTOS_INVENTARIO
FOR EACH ROW
BEGIN
    SELECT CASE
        WHEN NEW.tipo_movimiento IN ('SALIDA', 'MERMA')
            AND (SELECT stock_actual FROM PRODUCTOS WHERE producto_id = NEW.producto_id) < NEW.cantidad
        THEN RAISE(ABORT, 'Error: Stock insuficiente para realizar la salida o merma')
    END;
END;



-- Trigger 2: Impide pronósticos de modelos inactivos o fechas inválidas
CREATE TRIGGER trg_validar_pronostico
BEFORE INSERT ON PRONOSTICOS_DEMANDA
FOR EACH ROW
BEGIN
    SELECT CASE
        WHEN (SELECT estado FROM MODELOS_PREDICTIVOS WHERE modelo_id = NEW.modelo_id) != 'ACTIVO'
        THEN RAISE(ABORT, 'Error: El modelo predictivo no está en estado ACTIVO')
    END;
    SELECT CASE
        WHEN NEW.fecha_horizonte <= NEW.fecha_generacion
        THEN RAISE(ABORT, 'Error: La fecha horizonte debe ser posterior a la generación')
    END;
END;



-- COMMIT 1: Compra de mercancía 
BEGIN TRANSACTION;
INSERT INTO MOVIMIENTOS_INVENTARIO (producto_id, tipo_movimiento, cantidad, referencia) VALUES (2, 'ENTRADA', 30, 'OC-205');
UPDATE PRODUCTOS SET stock_actual = stock_actual + 30 WHERE producto_id = 2;
COMMIT;


-- COMMIT 2: Venta válida
BEGIN TRANSACTION;
INSERT INTO MOVIMIENTOS_INVENTARIO (producto_id, tipo_movimiento, cantidad, referencia) VALUES (1, 'SALIDA', 8, 'FAC-901');
UPDATE PRODUCTOS SET stock_actual = stock_actual - 8 WHERE producto_id = 1;
COMMIT;


-- COMMIT 3: Promoción de modelo y registro de métricas
BEGIN TRANSACTION;
UPDATE MODELOS_PREDICTIVOS SET estado = 'ACTIVO' WHERE modelo_id = 4;
INSERT INTO METRICAS_MODELOS (modelo_id, fecha_evaluacion, mae, rmse, mape, r2_score)
VALUES (4, '2026-11-29', 3.45, 4.30, 0.058, 0.902);
COMMIT;



-- PRUEBAS DE ERROR CONTROLADO (ROLLBACK)

-- Error 1: Venta mayor al stock disponible
BEGIN TRANSACTION;
INSERT INTO MOVIMIENTOS_INVENTARIO (producto_id, tipo_movimiento, cantidad, referencia) VALUES (7, 'SALIDA', 500, 'FAC-ERR');
ROLLBACK;


-- Error 2: Pronóstico con fecha horizonte anterior a generación 
BEGIN TRANSACTION;
INSERT INTO PRONOSTICOS_DEMANDA (modelo_id, producto_id, fecha_generacion, fecha_horizonte, demanda_predicha, intervalo_inferior, intervalo_superior, confianza)
VALUES (1, 1, '2026-11-28', '2026-11-20', 15.0, 12.0, 18.0, 0.90);
ROLLBACK;



-- ===============================
--  VERIFICACIÓN POST-TRANSACCIÓN  --
-- ===============================


-- Pronosticos activos
SELECT pd.pronostico_id, p.sku, mp.nombre_modelo, pd.fecha_horizonte,
       pd.demanda_predicha, ROUND(pd.confianza * 100.0, 1) AS confianza_pct
FROM PRONOSTICOS_DEMANDA pd
JOIN PRODUCTOS p ON pd.producto_id = p.producto_id
JOIN MODELOS_PREDICTIVOS mp ON pd.modelo_id = mp.modelo_id
ORDER BY pd.pronostico_id DESC LIMIT 5;


-- Registros historicos
SELECT particion, COUNT(*) AS registros, SUM(unidades_vendidas) AS unidades,
    ROUND(SUM(ingreso_total), 2) AS ingresos
FROM VW_HISTORICO_PARTICIONADO
GROUP BY particion
ORDER BY particion ASC;


-- Metricas actualizadas
SELECT mm.metrica_id, mp.nombre_modelo, mp.estado, mm.fecha_evaluacion,
       mm.mae, mm.rmse, ROUND(mm.mape * 100.0, 2) AS mape_pct, mm.r2_score
FROM METRICAS_MODELOS mm
JOIN MODELOS_PRONOSTICO mp ON mm.modelo_id = mp.modelo_id
ORDER BY mm.fecha_evaluacion DESC, mm.mape ASC LIMIT 5;


-- Efectividad de Pronosticos
SELECT p.categoria, COUNT(pd.pronostico_id) AS total_pronosticos,
    ROUND(AVG(pd.demanda_predicha), 2) AS demanda_media,
    ROUND(AVG(pd.confianza) * 100.0, 2) AS confianza_pct
FROM PRONOSTICOS_DEMANDA pd
JOIN PRODUCTOS p ON pd.producto_id = p.producto_id
GROUP BY p.categoria
ORDER BY confianza_pct DESC;
