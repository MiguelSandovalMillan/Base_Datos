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


