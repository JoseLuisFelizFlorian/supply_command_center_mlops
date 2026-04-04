--PRIMERA VISTA CREADA
IF OBJECT_ID('V_DATASET_DEMANDA', 'V')
IS NOT NULL DROP VIEW V_DATASET_DEMANDA
GO
 
CREATE VIEW V_DATASET_DEMANDA AS
SELECT 
   CAST(H.Fecha_Transaccion AS DATE) AS Fecha,
   A.Clase_Articulo, 
    A.Descripcion AS Nombre_Clase,
    SUM(D.Cantidad) AS Cantidad_Items_Salida
FROM FLA13A_Voucher_H H
INNER JOIN FLA13B_Voucher_D D 
   ON H.Sucursal = D.Sucursal 
   AND H.Numero_Voucher = D.Numero_Voucher
INNER JOIN INV08A_Articulo A 
   ON D.Articulo = A.Codigo_Articulo 
    AND D.Sucursal = A.Sucursal
WHERE 
   H.Sucursal = '01' 
    AND H.Estatus_Tranferencia = 'T' -- Solo vouchers efectivamente procesados
    AND A.Numero_Departamento = '01' -- Filtro Maestro: Solo Catering
GROUP BY 
   CAST(H.Fecha_Transaccion AS DATE), 
   A.Clase_Articulo, 
    A.Descripcion
GO


/*
================================================================================
PROYECTO:	Optimización de Aprovisionamiento - Sky Catering and Service Food
VERSION:    1.0
MÓDULO:		Auditoría de Datos (Data Profiling)
OBJETIVO:	Realizar un análisis estructural de las tablas críticas del modelo para validar
			su volumetría, integridad y estructura antes de la fase de ETL.
AUTOR:		Jose Luis Feliz Florian
FECHA:		Marzo 2026
================================================================================
*/


-- ==============================================================================
-- MÓDULO: FACTURACION LINEA AEREA (VENTAS / DEMANDA / SALIDAS)
-- ==============================================================================



---PREVIEW DE LOS DATOS

-- Inspección de Cabecera (Voucher Header)
SELECT 
	TOP 10
	*
FROM
	FLA13A_Voucher_H
WHERE
	Sucursal = '01'

-- Inspección de Detalle (Voucher Detail)
SELECT 
	TOP 10
	*
FROM
	FLA13B_Voucher_D
WHERE
	Sucursal = '01'

-- Verificación de Clases Genéricas
SELECT *
  FROM FLA07A_Clase_Pasajero
  WHERE
	Sucursal = '01'
	AND
	Linea_Aerea = '00'

-- Verificación de Categorías de Servicio
SELECT *
  FROM FLA22A_Categoria
  WHERE
	Sucural = '01'

-- Verificación de Directorio de Aerolíneas
SELECT*
  FROM FLA04A_Linea_Aerea
  WHERE
  Sucursal = '01'



/*
-------------------------------------------------------------------------------------------------
TABLA: FLA13A_Voucher_H (Cabecera de Demanda)
	
RESUMEN: Tabla maestra que registra cada evento de vuelo (voucher). Es el punto de partida para
         entender la demanda histórica. Contiene fechas, aerolíneas y códigos de vuelo.
-------------------------------------------------------------------------------------------------
*/

-- Volumen de datos
SELECT
	'FLA13A_Voucher_H' AS Tabla,
    COUNT(Numero_Voucher) AS 'Total Registros'
FROM 
    FLA13A_Voucher_H

-- Cantidad de columnas
SELECT 
    COUNT(COLUMN_NAME) AS 'Total Columnas'
FROM 
    INFORMATION_SCHEMA.COLUMNS
WHERE 
    TABLE_NAME = 'FLA13A_Voucher_H'

-- Inspección de índices
EXEC sp_helpindex 'FLA13A_Voucher_H'

-- Restricciones y Verificación de reglas de integridad de datos
EXEC sp_helpconstraint 'FLA13A_Voucher_H'

-- Estructura y tipos de datos
SELECT 
    COLUMN_NAME, 
    DATA_TYPE, 
    CHARACTER_MAXIMUM_LENGTH, 
    IS_NULLABLE
FROM 
    INFORMATION_SCHEMA.COLUMNS
WHERE 
    TABLE_NAME = 'FLA13A_Voucher_H'
GO


/*
------------------------------------------------------------------------------------------------------------
TABLA: FLA13B_Voucher_D (Detalle de la Demanda)
	
RESUMEN: Tabla transaccional que contiene el desglose de cada artículo y la cantidad servida en cada vuelo.
------------------------------------------------------------------------------------------------------------
*/

-- Volumen de datos
SELECT
	'FLA13B_Voucher_D' AS Tabla,
    COUNT(Numero_Voucher) AS 'Total Registros'
FROM 
    FLA13B_Voucher_D

-- Cantidad de columnas
SELECT 
    COUNT(COLUMN_NAME) AS 'Total Columnas'
FROM 
    INFORMATION_SCHEMA.COLUMNS
WHERE 
    TABLE_NAME = 'FLA13B_Voucher_D'

-- Inspección de índices
EXEC sp_helpindex 'FLA13B_Voucher_D'

-- Restricciones y Verificación de reglas de integridad de datos
EXEC sp_helpconstraint 'FLA13B_Voucher_D'

-- Estructura y tipos de datos
SELECT 
    COLUMN_NAME, 
    DATA_TYPE, 
    CHARACTER_MAXIMUM_LENGTH, 
    IS_NULLABLE
FROM 
    INFORMATION_SCHEMA.COLUMNS
WHERE 
    TABLE_NAME = 'FLA13B_Voucher_D'
GO


/*
------------------------------------------------------------------------------------------------------------
TABLA: FLA07A_Clase_Pasajero (Catálogo de Clases)

RESUMEN: Tabla maestra que define las distintas clases de pasajeros (Ej. Business, Turista, Tripulación) para la segmentación del servicio.
------------------------------------------------------------------------------------------------------------
*/

-- Volumen de datos
SELECT
	'FLA07A_Clase_Pasajero' AS Tabla,
    COUNT(Clase) AS 'Total Registros'
FROM 
    FLA07A_Clase_Pasajero

-- Cantidad de columnas
SELECT 
    COUNT(COLUMN_NAME) AS 'Total Columnas'
FROM 
    INFORMATION_SCHEMA.COLUMNS
WHERE 
    TABLE_NAME = 'FLA07A_Clase_Pasajero'

-- Inspección de índices
EXEC sp_helpindex 'FLA07A_Clase_Pasajero'

-- Restricciones y Verificación de reglas de integridad de datos
EXEC sp_helpconstraint 'FLA07A_Clase_Pasajero'

-- Estructura y tipos de datos
SELECT 
    COLUMN_NAME, 
    DATA_TYPE, 
    CHARACTER_MAXIMUM_LENGTH, 
    IS_NULLABLE
FROM 
    INFORMATION_SCHEMA.COLUMNS
WHERE 
    TABLE_NAME = 'FLA07A_Clase_Pasajero'
GO

/*
------------------------------------------------------------------------------------------------------------
TABLA: FLA22A_Categoria (Categorías de Servicio)

RESUMEN: Tabla de referencia que clasifica los artículos o servicios en grupos lógicos para el control de costos y reportes de inventario.
------------------------------------------------------------------------------------------------------------
*/

-- Volumen de datos
SELECT
	'FLA22A_Categoria' AS Tabla,
    COUNT(Codigo) AS 'Total Registros'
FROM 
    FLA22A_Categoria

-- Cantidad de columnas
SELECT 
    COUNT(COLUMN_NAME) AS 'Total Columnas'
FROM 
    INFORMATION_SCHEMA.COLUMNS
WHERE 
    TABLE_NAME = 'FLA22A_Categoria'

-- Inspección de índices
EXEC sp_helpindex 'FLA22A_Categoria'

-- Restricciones y Verificación de reglas de integridad de datos
EXEC sp_helpconstraint 'FLA22A_Categoria'

-- Estructura y tipos de datos
SELECT 
    COLUMN_NAME, 
    DATA_TYPE, 
    CHARACTER_MAXIMUM_LENGTH, 
    IS_NULLABLE
FROM 
    INFORMATION_SCHEMA.COLUMNS
WHERE 
    TABLE_NAME = 'FLA22A_Categoria'
GO


/*
------------------------------------------------------------------------------------------------------------
TABLA: FLA04A_Linea_Aerea (Maestro de Clientes Aerolíneas)

RESUMEN: Tabla principal que contiene el catálogo de aerolíneas clientes, sus códigos identificadores y datos generales de facturación.
------------------------------------------------------------------------------------------------------------
*/

-- Volumen de datos
SELECT
	'FLA04A_Linea_Aerea' AS Tabla,
    COUNT(Linea_Aerea) AS 'Total Registros'
FROM 
    FLA04A_Linea_Aerea

-- Cantidad de columnas
SELECT 
    COUNT(COLUMN_NAME) AS 'Total Columnas'
FROM 
    INFORMATION_SCHEMA.COLUMNS
WHERE 
    TABLE_NAME = 'FLA04A_Linea_Aerea'

-- Inspección de índices
EXEC sp_helpindex 'FLA04A_Linea_Aerea'

-- Restricciones y Verificación de reglas de integridad de datos
EXEC sp_helpconstraint 'FLA04A_Linea_Aerea'

-- Estructura y tipos de datos
SELECT 
    COLUMN_NAME, 
    DATA_TYPE, 
    CHARACTER_MAXIMUM_LENGTH, 
    IS_NULLABLE
FROM 
    INFORMATION_SCHEMA.COLUMNS
WHERE 
    TABLE_NAME = 'FLA04A_Linea_Aerea'
GO



/*
================================================================================
ARCHIVO:	raw_fla_demand_full.csv - FACTURACION LINEA AEREA (VENTAS / DEMANDA / SALIDAS)
VERSION:    2.0 - EXTRACCIÓN MAESTRA (RAW DATA)
RESUMEN:	Captura masiva de 3,510,278 registros crudos sin filtros para 
            análisis de calidad y detección de nulos.
AUTOR:		Jose Luis Feliz Florian
FECHA:		Marzo 2026
================================================================================
*/
SELECT
	FH.Sucursal,
	FD.Numero_Voucher,
	FH.Tipo_Documento,
	FH.Fecha_Impresion,
	FD.Linea,
	FLA.Nombre_Linea,
	FD.Secuencia,
	FD.Tipo,
	FD.Clase_Pasajero,
	FCP.Descripcion,
	FD.Categoria,
	FC.Nombre,
	FD.Articulo,
	FD.Unidad_Medida,
	FD.Factor_Convercion,
	FD.Descripcion,
	FD.Cantidad,
	FD.Precio,
	FH.Tasa_Libre,
	FH.Alimento_Bebida,
	FH.Servicio_Equipo,
	FH.Descuento,
	FH.Portfee,
	FH.Estatus_Tranferencia
FROM 
	FLA13B_Voucher_D FD
	LEFT JOIN
		FLA13A_Voucher_H FH
		ON 
			FD.Sucursal = FH.Sucursal
			AND
			FD.Numero_Voucher = FH.Numero_Voucher
	LEFT JOIN
	FLA04A_Linea_Aerea FLA
		ON
			FD.Sucursal = FLA.Sucursal
			AND
			FD.Linea = FLA.Linea_Aerea
	LEFT JOIN
	FLA07A_Clase_Pasajero FCP
		ON
			FD.Sucursal = FCP.Sucursal
			AND
			FD.Linea = FCP.Linea_Aerea
			AND
			FD.Clase_Pasajero = FCP.Clase
	LEFT JOIN
	FLA22A_Categoria FC
		ON
			FD.Sucursal = FC.Sucural
			AND
			FD.Categoria = FC.Codigo


-- CANTIDAD TOTAL DE VALORES NULO POR LINEA AEREA
SELECT 
	COUNT(FD.Linea) AS 'Total Nulos Linea Aerea'
FROM 
	FLA13B_Voucher_D FD
	LEFT JOIN 
	FLA04A_Linea_Aerea FLA 
		ON 
			FD.Sucursal = FLA.Sucursal 
			AND 
			FD.Linea = FLA.Linea_Aerea
WHERE 
	FLA.Linea_Aerea IS NULL

-- CANTIDAD TOTAL DE VALORES NULO POR CATEGORIA
SELECT 
	COUNT(FD.Categoria) AS 'Total Nulos Categoria'
FROM 
	FLA13B_Voucher_D FD
	LEFT JOIN 
	FLA22A_Categoria FC 
		ON 
			FD.Sucursal = FC.Sucural 
			AND 
			FD.Categoria = FC.Codigo
WHERE 
	FC.Codigo IS NULL

-- CANTIDAD TOTAL DE VALORES NULO POR CLASE DE PASAJEROS
SELECT 
	COUNT(FD.Clase_Pasajero) AS 'Total Nulos Clase Pasajeros'
FROM 
	FLA13B_Voucher_D FD
LEFT JOIN 
	FLA07A_Clase_Pasajero FCP
		ON
			FD.Sucursal = FCP.Sucursal
			AND
			FD.Linea = FCP.Linea_Aerea
			AND
			FD.Clase_Pasajero = FCP.Clase
WHERE 
	FCP.Clase_Linea IS NULL

/*
================================================================================
ARCHIVO:	raw_demanda.csv - FACTURACION LINEA AEREA (VENTAS / DEMANDA / SALIDAS)
VERSION:    2.1 - TRANSFORMACIÓN Y LIMPIEZA 
RESUMEN:	Optimizado para 3.5MM de registros con imputación de nulos. 
		    Total registros 192,471
AUTOR:		Jose Luis Feliz Florian
FECHA:		Marzo 2026
================================================================================
*/

SELECT
	CAST(FH.Fecha_Impresion AS DATE) AS Fecha, --FECHA FINAL QUE CAMBIA EL ESTATUS A 'T' TERMINADO
	ISNULL(TRIM(FD.Linea), 'LIN-99') AS IATA, -- Evita nulos en el grupo
	ISNULL(TRIM(FLA.Nombre_Linea), 'CLIENTE DESCONOCIDO') AS Nombre_Linea,
	COALESCE(FCP1.Descripcion, FCP2.Descripcion, 'CLASE NO DEFINIDA') AS Clase_Pasajero, -- Si FCP1 específico es nulo, usa FCP2 genérico
    SUM(CASE  -- Aplicación de la Regla I= Ingresos, A= Aumento, E= Extras, D=Deduccion [I+A+E-D
        WHEN FD.Tipo IN ('I', 'A', 'E') THEN FD.Cantidad 
        WHEN FD.Tipo = 'D' THEN - FD.Cantidad 
        ELSE 0 END) AS Cantidad_Neta
FROM 
	FLA13B_Voucher_D FD
	LEFT JOIN
		FLA13A_Voucher_H FH
		ON 
			FD.Sucursal = FH.Sucursal
			AND
			FD.Numero_Voucher = FH.Numero_Voucher
	LEFT JOIN
	FLA04A_Linea_Aerea FLA
		ON
			FD.Sucursal = FLA.Sucursal
			AND
			FD.Linea = FLA.Linea_Aerea
	LEFT JOIN  -- Intento de cruce específico (Aerolínea + Clase)
    FLA07A_Clase_Pasajero FCP1 
        ON 
			FD.Sucursal = FCP1.Sucursal 
			AND 
			FD.Linea = FCP1.Linea_Aerea 
			AND 
			FD.Clase_Pasajero = FCP1.Clase
	LEFT JOIN -- Intento de cruce genérico (Línea '00' + Clase)
    FLA07A_Clase_Pasajero FCP2 
        ON 
			FD.Sucursal = FCP2.Sucursal 
			AND
			FCP2.Linea_Aerea = '00' 
			AND
			FD.Clase_Pasajero = FCP2.Clase
WHERE
	FH.Sucursal = '01' -- Sucursal principal que tiene mas volumen
	AND
	FH.Estatus_Tranferencia = 'T' --A= ABIERTO, C= CANCELADO, T= TERMINADO
	AND
	FH.Fecha_Impresion > '1901-01-01'
	AND
	FD.Categoria = '0101' -- Solo Alimentos
GROUP BY 
    CAST(FH.Fecha_Impresion AS DATE),
	FD.Linea, 
	FLA.Nombre_Linea,
	COALESCE(FCP1.Descripcion, FCP2.Descripcion, 'CLASE NO DEFINIDA')
ORDER BY 
	Fecha ASC


/*
================================================================================
ARCHIVO:	View_Dataset_Demanda - FACTURACION LINEA AEREA (VENTAS / DEMANDA / SALIDAS)
VERSION:    3.0 - PERSISTENCIA (DATASET FINAL)
RESUMEN:	Creación de la Vista Analítica optimizada para consumo de BI 
            y Data Science basada en el modelo de 3.5MM de registros.
AUTOR:		Jose Luis Feliz Florian
FECHA:		Marzo 2026
================================================================================
*/
-- Creación de la Vista Analítica de Demanda
DROP VIEW IF EXISTS View_Dataset_Demanda
GO

CREATE 
	VIEW 
		View_Dataset_Demanda 
	AS
		SELECT
			CAST(FH.Fecha_Impresion AS DATE) AS Fecha, --FECHA FINAL QUE CAMBIA EL ESTATUS A 'T' TERMINADO
			ISNULL(FD.Linea, 'LIN-99') AS IATA, -- Evita nulos en el grupo
			ISNULL(FLA.Nombre_Linea, 'CLIENTE DESCONOCIDO') AS Nombre_Linea,
			COALESCE(FCP1.Descripcion, FCP2.Descripcion, 'CLASE NO DEFINIDA') AS Clase_Pasajero, -- Si FCP1 específico es nulo, usa FCP2 genérico
			SUM(CASE  -- Aplicación de la Regla I= Ingresos, A= Aumento, E= Extras, D=Deduccion [I+A+E-D
				WHEN FD.Tipo IN ('I', 'A', 'E') THEN FD.Cantidad 
				WHEN FD.Tipo = 'D' THEN - FD.Cantidad 
				ELSE 0 END) AS Cantidad_Neta
		FROM 
			FLA13B_Voucher_D FD
			LEFT JOIN
				FLA13A_Voucher_H FH
				ON 
					FD.Sucursal = FH.Sucursal
					AND
					FD.Numero_Voucher = FH.Numero_Voucher
			LEFT JOIN
			FLA04A_Linea_Aerea FLA
				ON
					FD.Sucursal = FLA.Sucursal
					AND
					FD.Linea = FLA.Linea_Aerea
			LEFT JOIN  -- Intento de cruce específico (Aerolínea + Clase)
			FLA07A_Clase_Pasajero FCP1 
				ON 
					FD.Sucursal = FCP1.Sucursal 
					AND 
					FD.Linea = FCP1.Linea_Aerea 
					AND 
					FD.Clase_Pasajero = FCP1.Clase
			LEFT JOIN -- Intento de cruce genérico (Línea '00' + Clase)
			FLA07A_Clase_Pasajero FCP2 
				ON 
					FD.Sucursal = FCP2.Sucursal 
					AND
					FCP2.Linea_Aerea = '00' 
					AND
					FD.Clase_Pasajero = FCP2.Clase
		WHERE
			FH.Sucursal = '01' -- Sucursal principal que tiene mas volumen
			AND
			FH.Estatus_Tranferencia = 'T' --A= ABIERTO, C= CANCELADO, T= TERMINADO
			AND
			FH.Fecha_Impresion > '1901-01-01'
			AND
			FD.Categoria = '0101' -- Solo Alimentos
		GROUP BY 
			CAST(FH.Fecha_Impresion AS DATE),
			FD.Linea, 
			FLA.Nombre_Linea,
			COALESCE(FCP1.Descripcion, FCP2.Descripcion, 'CLASE NO DEFINIDA')
GO


/*
================================================================================
SCRIPTS:	PRUEBAS DE CALIDAD - FACTURACION LINEA AEREA (VENTAS / DEMANDA / SALIDAS)
RESUMEN:	Validar, identificar y evaluar los datos
AUTOR:		Jose Luis Feliz Florian
FECHA:		Marzo 2026
================================================================================
*/

/*
------------------------------------------------------------------------------------------------------------
PRUEBA 1: VALIDACIÓN DE INTEGRIDAD REFERENCIAL Y MAPEO DE NULOS
RESUMEN: Detectar huérfanos e imputaciones por defecto (LIN-99 / NO DEFINIDA)
------------------------------------------------------------------------------------------------------------
*/

SELECT 
    COUNT(*) AS Registros_Nulos,
    SUM(CASE 
			WHEN IATA = 'LIN-99' THEN 1 
		ELSE 
		0 
		END) AS Registros_IATA_Desconocida,

    SUM(CASE 
			WHEN Clase_Pasajero = 'CLASE NO DEFINIDA' THEN 1 
		ELSE 
		0 
		END) AS Registros_Clase_Huerfana
FROM 
    View_Dataset_Demanda
WHERE 
    IATA IS NULL 
    OR 
	Clase_Pasajero IS NULL


/*
------------------------------------------------------------------------------------------------------------
PRUEBA 2: RECONCILIACIÓN DE DATOS (VISTA ANALÍTICA VS. TRANSACCIONAL CRUDA)
RESUMEN: Comparar la Vista contra el origen sin aplicar filtros de negocio
------------------------------------------------------------------------------------------------------------
*/
SELECT 
    (SELECT 
		SUM(Cantidad_Neta) 
	FROM 
		View_Dataset_Demanda) AS Suma_Vista,

    (SELECT 
		SUM(CASE  -- Aplicación de la Regla I= Ingresos, A= Aumento, E= Extras, D=Deduccion [I+A+E-D
                WHEN Tipo IN ('I', 'A', 'E') THEN Cantidad 
                WHEN Tipo = 'D' THEN -Cantidad 
                ELSE 0 END) 
     FROM 
		FLA13B_Voucher_D 
     WHERE 
		Sucursal = '01' 
		AND 
		Categoria = '0101') 
AS 
	Suma_Detalle_Origen


/*
------------------------------------------------------------------------------------------------------------
PRUEBA 2.1: RECONCILIACIÓN DE DATOS (VISTA ANALÍTICA VS. ORIGEN FILTRADO)
RESUMEN: Validar que los registros coincidan aplicando los mismos filtros de la Vista
------------------------------------------------------------------------------------------------------------
*/
SELECT 
    (SELECT 
		SUM(Cantidad_Neta) 
	FROM 
		View_Dataset_Demanda) AS Suma_Vista,
    
	(SELECT SUM(CASE  -- Aplicación de la Regla I= Ingresos, A= Aumento, E= Extras, D=Deduccion [I+A+E-D
				WHEN FD.Tipo IN ('I', 'A', 'E') THEN FD.Cantidad 
				WHEN FD.Tipo = 'D' THEN - FD.Cantidad 
				ELSE 0 END) AS Cantidad_Neta 
     FROM 
			FLA13B_Voucher_D FD
			LEFT JOIN
				FLA13A_Voucher_H FH
				ON 
					FD.Sucursal = FH.Sucursal
					AND
					FD.Numero_Voucher = FH.Numero_Voucher
     WHERE 			
	 FH.Sucursal = '01' -- Sucursal principal que tiene mas volumen
			AND
			FH.Estatus_Tranferencia = 'T' --A= ABIERTO, C= CANCELADO, T= TERMINADO
			AND
			FH.Fecha_Impresion > '1901-01-01'
			AND
			FD.Categoria = '0101' -- Solo Alimentos
) 
AS 
	Suma_Detalle_Original

GO

/*
------------------------------------------------------------------------------------------------------------
PRUEBA 3: CONTROL DE CALIDAD CRONOLÓGICO
RESUMEN: Identificar registros fuera de rango o con fechas futuras, corruptas
------------------------------------------------------------------------------------------------------------
*/
SELECT 
    COUNT(*) AS Registros_Error_Fecha
FROM 
    View_Dataset_Demanda
WHERE 
    Fecha <= '1901-01-01' 
    OR Fecha > GETDATE()

/*
------------------------------------------------------------------------------------------------------------
PRUEBA 4: ANÁLISIS DE DISCREPANCIA: BRECHA DE 605,302 UNIDADES
RESUMEN: Diagnóstico de registros excluidos por reglas de negocio (Estatus <> 'T')
------------------------------------------------------------------------------------------------------------
*/

SELECT 
    FH.Estatus_Tranferencia,
    COUNT(*) AS Numero_Registros,
    SUM(CASE  -- Aplicación de la Regla I= Ingresos, A= Aumento, E= Extras, D=Deduccion [I+A+E-D
        WHEN FD.Tipo IN ('I', 'A', 'E') THEN FD.Cantidad 
        WHEN FD.Tipo = 'D' THEN -FD.Cantidad 
        ELSE 0 END) AS Datos_Diferencia
FROM 
    FLA13B_Voucher_D FD
LEFT JOIN 
    FLA13A_Voucher_H FH 
		ON 
			FD.Sucursal = FH.Sucursal 
			AND 
			FD.Numero_Voucher = FH.Numero_Voucher
WHERE 
    FD.Sucursal = '01' 
    AND 
	FD.Categoria = '0101'
    AND 
		(FH.Estatus_Tranferencia <> 'T' 
			OR 
		FH.Estatus_Tranferencia IS NULL) -- Lo que la vista excluye
GROUP BY 
    FH.Estatus_Tranferencia



-- ==============================================================================
-- MÓDULO: INVENTARIO (COMPRAS / SUMINISTROS / ENTRADAS)
-- ==============================================================================

/*
-------------------------------------------------------------------------------------------------
TABLA: INV15A_Transaccion_H (Cabecera de Suministro)
	
RESUMEN: Tabla maestra que registra todas las entradas de inventario (compras locales e 
		 internacionales). Fuente principal para el análisis del suministro.
-------------------------------------------------------------------------------------------------
*/

-- Volumen de datos
SELECT
	'INV15A_Transaccion_H' AS Tabla,
    COUNT(Numero_Documento) AS 'Total Registros'
FROM 
    INV15A_Transaccion_H

-- Cantidad de columnas
SELECT 
    COUNT(COLUMN_NAME) AS 'Total Columnas'
FROM 
    INFORMATION_SCHEMA.COLUMNS
WHERE 
    TABLE_NAME = 'INV15A_Transaccion_H'

-- Inspección de índices
EXEC sp_helpindex 'INV15A_Transaccion_H'

-- Restricciones y Verificación de reglas de integridad de datos
EXEC sp_helpconstraint 'INV15A_Transaccion_H'

-- Estructura y tipos de datos
SELECT 
    COLUMN_NAME, 
    DATA_TYPE, 
    CHARACTER_MAXIMUM_LENGTH, 
    IS_NULLABLE
FROM 
    INFORMATION_SCHEMA.COLUMNS
WHERE 
    TABLE_NAME = 'INV15A_Transaccion_H'
GO



/*
-------------------------------------------------------------------------------------------------
TABLA: INV15B_Transaccion_D (Detalle de Suministro)
	
RESUMEN: Tabla transaccional que detalla los artículos, cantidades y costos de cada compra.
-------------------------------------------------------------------------------------------------
*/

-- Volumen de datos
SELECT
	'INV15B_Transaccion_D' AS Tabla,
    COUNT(Numero_Documento) AS 'Total Registros'
FROM 
    INV15B_Transaccion_D

-- Cantidad de columnas
SELECT 
    COUNT(COLUMN_NAME) AS 'Total Columnas'
FROM 
    INFORMATION_SCHEMA.COLUMNS
WHERE 
    TABLE_NAME = 'INV15B_Transaccion_D'

-- Inspección de índices
EXEC sp_helpindex 'INV15B_Transaccion_D'

-- Restricciones y Verificación de reglas de integridad de datos
EXEC sp_helpconstraint 'INV15B_Transaccion_D'

-- Estructura y tipos de datos
SELECT 
    COLUMN_NAME, 
    DATA_TYPE, 
    CHARACTER_MAXIMUM_LENGTH, 
    IS_NULLABLE
FROM 
    INFORMATION_SCHEMA.COLUMNS
WHERE 
    TABLE_NAME = 'INV15B_Transaccion_D'
GO


/*
-------------------------------------------------------------------------------------------------
TABLA: INV08A_Articulo (Maestro de Artículos)
	
RESUMEN: Tabla que contiene todos los productos
-------------------------------------------------------------------------------------------------
*/

-- Volumen de datos
SELECT
	'INV08A_Articulo' AS Tabla,
    COUNT(Codigo_Articulo) AS 'Total Registros'
FROM 
    INV08A_Articulo

-- Cantidad de columnas
SELECT 
    COUNT(COLUMN_NAME) AS 'Total Columnas'
FROM 
    INFORMATION_SCHEMA.COLUMNS
WHERE 
    TABLE_NAME = 'INV08A_Articulo'

-- Inspección de índices
EXEC sp_helpindex 'INV08A_Articulo'

-- Restricciones y Verificación de reglas de integridad de datos
EXEC sp_helpconstraint 'INV08A_Articulo'

-- Estructura y tipos de datos
SELECT 
    COLUMN_NAME, 
    DATA_TYPE, 
    CHARACTER_MAXIMUM_LENGTH, 
    IS_NULLABLE
FROM 
    INFORMATION_SCHEMA.COLUMNS
WHERE 
    TABLE_NAME = 'INV08A_Articulo'
GO

/*
-------------------------------------------------------------------------------------------------
TABLA: INV06A_Unidad_Medida (Maestro de Unidades de Medida)
	
RESUMEN: Tabla de conversión. Contiene el 'Factor_Conversion' que permite implementar la
         regla de normalización para homogeneizar unidades (Cajas, Libras, Onza, etc.)
-------------------------------------------------------------------------------------------------
*/

-- Volumen de datos
SELECT
	'INV06A_Unidad_Medida' AS Tabla,
    COUNT(Codigo_Medida) AS 'Total Registros'
FROM 
    INV06A_Unidad_Medida

-- Cantidad de columnas
SELECT 
    COUNT(COLUMN_NAME) AS 'Total Columnas'
FROM 
    INFORMATION_SCHEMA.COLUMNS
WHERE 
    TABLE_NAME = 'INV06A_Unidad_Medida'

-- Inspección de índices
EXEC sp_helpindex 'INV06A_Unidad_Medida'

-- Restricciones y Verificación de reglas de integridad de datos
EXEC sp_helpconstraint 'INV06A_Unidad_Medida'

-- Estructura y tipos de datos
SELECT 
    COLUMN_NAME, 
    DATA_TYPE, 
    CHARACTER_MAXIMUM_LENGTH, 
    IS_NULLABLE
FROM 
    INFORMATION_SCHEMA.COLUMNS
WHERE 
    TABLE_NAME = 'INV06A_Unidad_Medida'
GO





--PRIMERA VISTA CREADA
IF OBJECT_ID('V_DATASET_SUMINISTRO', 'V') IS NOT NULL DROP VIEW V_DATASET_SUMINISTRO
GO

CREATE VIEW V_DATASET_SUMINISTRO AS
SELECT 
    -- CORRECCIÓN DE FECHA: Usamos Año/Periodo contable para crear fecha mensual
    DATEFROMPARTS(H.Ano, H.Periodo, 1) AS Fecha,
    
    A.Clase_Articulo,
    A.Descripcion AS Nombre_Clase,
    
    -- NORMALIZACIÓN MATEMÁTICA: (Cajas * Factor = Libras Reales)
    SUM(D.Cantidad_Facturada * ISNULL(UM.Factor_Conversion, 1)) AS Cantidad_Normalizada,
    
    -- COSTO TOTAL
    SUM(D.Costo_Unitario * D.Cantidad_Facturada) AS Costo_Total_Compra

FROM INV15A_Transaccion_H H
INNER JOIN INV15B_Transaccion_D D
    ON H.Sucursal = D.Sucursal
    AND H.Almacen = D.Almacen
    AND H.Tipo_Transaccion = D.Tipo_Transaccion
    AND H.Tipo_Documento = D.Tipo_Documento
    AND H.Numero_Documento = D.Numero_Documento -- Llave Compuesta Total
INNER JOIN INV08A_Articulo A
    ON D.Codigo_Articulo = A.Codigo_Articulo
    AND D.Sucursal = A.Sucursal
LEFT JOIN INV06A_Unidad_Medida UM
    ON D.Unidad_Medida = UM.Codigo_Medida
WHERE 
    H.Sucursal = '01'
    AND H.Tipo_Transaccion = 'E'          -- Solo Entradas
    AND H.Tipo_Documento IN ('OI', 'OS')  -- Compras Int. y Locales
    AND H.Estatus = 'T'                   -- Solo Transacciones Válidas
    AND A.Numero_Departamento = '01'      -- Solo Alimentos/Bebidas
GROUP BY 
    H.Ano, H.Periodo, 
    A.Clase_Articulo, 
    A.Descripcion
GO




-- ==============================================================================
-- MÓDULO: INVETARIO DE MERCANCIA (COMPRAS / SUMINITROS / ENTRADA)
-- ==============================================================================


---PREVIEW DE LOS DATOS

-- Inspección de Cabecera (Inventario Header)
SELECT 
	TOP 10
	*
FROM
	INV15A_Transaccion_H
WHERE
	Sucursal = '01'

-- Inspección de Detalle (Inventario Detail)
SELECT 
	TOP 10
	*
FROM
	INV15B_Transaccion_D
WHERE
	Sucursal = '01'

-- Verificación de Articulos
SELECT TOP 10 *
  FROM INV08A_Articulo
  WHERE
	Sucursal = '01'


-- Verificación de la Unidad de Medida
SELECT TOP 10 *
  FROM INV06A_Unidad_Medida


-- Verificación de Departamento
SELECT*
  FROM INV04A_Departamento
  WHERE
  Sucursal = '01'

-- Verificación de Clase de Articulo
SELECT *
  FROM INV05A_Clase_Articulo
  WHERE
  Sucursal = '01'

-- Verificación de Unidad Valida
SELECT TOP 10 *
  FROM INV26A_Unidad_Valida
  WHERE
  Sucursal = '01'


/*
------------------------------------------------------------------------------------------------------------
TABLA: INV15A_Transaccion_H (Cabecera de Transacciones de Inventario)
	
RESUMEN: Registro principal de movimientos de almacén, entradas, salidas y transferencias.
------------------------------------------------------------------------------------------------------------
*/

-- Volumen de datos
SELECT
	'INV15A_Transaccion_H' AS Tabla,
    COUNT(*) AS 'Total Registros'
FROM 
    INV15A_Transaccion_H

-- Cantidad de columnas
SELECT 
    COUNT(COLUMN_NAME) AS 'Total Columnas'
FROM 
    INFORMATION_SCHEMA.COLUMNS
WHERE 
    TABLE_NAME = 'INV15A_Transaccion_H'

-- Inspección de índices
EXEC sp_helpindex 'INV15A_Transaccion_H'

-- Restricciones y Verificación de reglas de integridad de datos
EXEC sp_helpconstraint 'INV15A_Transaccion_H'

-- Estructura y tipos de datos
SELECT 
    COLUMN_NAME, 
    DATA_TYPE, 
    CHARACTER_MAXIMUM_LENGTH, 
    IS_NULLABLE
FROM 
    INFORMATION_SCHEMA.COLUMNS
WHERE 
    TABLE_NAME = 'INV15A_Transaccion_H'
GO

/*
------------------------------------------------------------------------------------------------------------
TABLA: INV15B_Transaccion_D (Detalle de Transacciones de Inventario)
	
RESUMEN: Desglose por artículo, cantidad y costo de los movimientos registrados en la cabecera.
------------------------------------------------------------------------------------------------------------
*/

-- Volumen de datos
SELECT
	'INV15B_Transaccion_D' AS Tabla,
    COUNT(*) AS 'Total Registros'
FROM 
    INV15B_Transaccion_D

-- Cantidad de columnas
SELECT 
    COUNT(COLUMN_NAME) AS 'Total Columnas'
FROM 
    INFORMATION_SCHEMA.COLUMNS
WHERE 
    TABLE_NAME = 'INV15B_Transaccion_D'

-- Inspección de índices
EXEC sp_helpindex 'INV15B_Transaccion_D'

-- Restricciones y Verificación de reglas de integridad de datos
EXEC sp_helpconstraint 'INV15B_Transaccion_D'

-- Estructura y tipos de datos
SELECT 
    COLUMN_NAME, 
    DATA_TYPE, 
    CHARACTER_MAXIMUM_LENGTH, 
    IS_NULLABLE
FROM 
    INFORMATION_SCHEMA.COLUMNS
WHERE 
    TABLE_NAME = 'INV15B_Transaccion_D'
GO

/*
------------------------------------------------------------------------------------------------------------
TABLA: INV08A_Articulo (Maestro de Artículos)
	
RESUMEN: Catálogo centralizado de productos, materias primas y suministros.
------------------------------------------------------------------------------------------------------------
*/

-- Volumen de datos
SELECT
	'INV08A_Articulo' AS Tabla,
    COUNT(*) AS 'Total Registros'
FROM 
    INV08A_Articulo

-- Cantidad de columnas
SELECT 
    COUNT(COLUMN_NAME) AS 'Total Columnas'
FROM 
    INFORMATION_SCHEMA.COLUMNS
WHERE 
    TABLE_NAME = 'INV08A_Articulo'

-- Inspección de índices
EXEC sp_helpindex 'INV08A_Articulo'

-- Restricciones y Verificación de reglas de integridad de datos
EXEC sp_helpconstraint 'INV08A_Articulo'

-- Estructura y tipos de datos
SELECT 
    COLUMN_NAME, 
    DATA_TYPE, 
    CHARACTER_MAXIMUM_LENGTH, 
    IS_NULLABLE
FROM 
    INFORMATION_SCHEMA.COLUMNS
WHERE 
    TABLE_NAME = 'INV08A_Articulo'
GO

/*
------------------------------------------------------------------------------------------------------------
TABLA: INV06A_Unidad_Medida (Catálogo de Unidades)
	
RESUMEN: Definición de magnitudes físicas y unidades de despacho (KG, LT, UN, etc.).
------------------------------------------------------------------------------------------------------------
*/

-- Volumen de datos
SELECT
	'INV06A_Unidad_Medida' AS Tabla,
    COUNT(*) AS 'Total Registros'
FROM 
    INV06A_Unidad_Medida

-- Cantidad de columnas
SELECT 
    COUNT(COLUMN_NAME) AS 'Total Columnas'
FROM 
    INFORMATION_SCHEMA.COLUMNS
WHERE 
    TABLE_NAME = 'INV06A_Unidad_Medida'

-- Inspección de índices
EXEC sp_helpindex 'INV06A_Unidad_Medida'

-- Restricciones y Verificación de reglas de integridad de datos
EXEC sp_helpconstraint 'INV06A_Unidad_Medida'

-- Estructura y tipos de datos
SELECT 
    COLUMN_NAME, 
    DATA_TYPE, 
    CHARACTER_MAXIMUM_LENGTH, 
    IS_NULLABLE
FROM 
    INFORMATION_SCHEMA.COLUMNS
WHERE 
    TABLE_NAME = 'INV06A_Unidad_Medida'
GO

/*
------------------------------------------------------------------------------------------------------------
TABLA: INV04A_Departamento (Estructura de Centros de Costo)
	
RESUMEN: Catálogo de departamentos institucionales asociados al consumo de inventario.
------------------------------------------------------------------------------------------------------------
*/

-- Volumen de datos
SELECT
	'INV04A_Departamento' AS Tabla,
    COUNT(*) AS 'Total Registros'
FROM 
    INV04A_Departamento

-- Cantidad de columnas
SELECT 
    COUNT(COLUMN_NAME) AS 'Total Columnas'
FROM 
    INFORMATION_SCHEMA.COLUMNS
WHERE 
    TABLE_NAME = 'INV04A_Departamento'

-- Inspección de índices
EXEC sp_helpindex 'INV04A_Departamento'

-- Restricciones y Verificación de reglas de integridad de datos
EXEC sp_helpconstraint 'INV04A_Departamento'

-- Estructura y tipos de datos
SELECT 
    COLUMN_NAME, 
    DATA_TYPE, 
    CHARACTER_MAXIMUM_LENGTH, 
    IS_NULLABLE
FROM 
    INFORMATION_SCHEMA.COLUMNS
WHERE 
    TABLE_NAME = 'INV04A_Departamento'
GO

/*
------------------------------------------------------------------------------------------------------------
TABLA: INV05A_Clase_Articulo (Clasificación por Familia)
	
RESUMEN: Agrupación lógica de artículos por categorías o familias para análisis financiero.
------------------------------------------------------------------------------------------------------------
*/

-- Volumen de datos
SELECT
	'INV05A_Clase_Articulo' AS Tabla,
    COUNT(*) AS 'Total Registros'
FROM 
    INV05A_Clase_Articulo

-- Cantidad de columnas
SELECT 
    COUNT(COLUMN_NAME) AS 'Total Columnas'
FROM 
    INFORMATION_SCHEMA.COLUMNS
WHERE 
    TABLE_NAME = 'INV05A_Clase_Articulo'

-- Inspección de índices
EXEC sp_helpindex 'INV05A_Clase_Articulo'

-- Restricciones y Verificación de reglas de integridad de datos
EXEC sp_helpconstraint 'INV05A_Clase_Articulo'

-- Estructura y tipos de datos
SELECT 
    COLUMN_NAME, 
    DATA_TYPE, 
    CHARACTER_MAXIMUM_LENGTH, 
    IS_NULLABLE
FROM 
    INFORMATION_SCHEMA.COLUMNS
WHERE 
    TABLE_NAME = 'INV05A_Clase_Articulo'
GO

/*
------------------------------------------------------------------------------------------------------------
TABLA: INV26A_Unidad_Valida (Configuración de Conversión)
	
RESUMEN: Reglas de validación de unidades permitidas y factores de conversión por artículo.
------------------------------------------------------------------------------------------------------------
*/

-- Volumen de datos
SELECT
	'INV26A_Unidad_Valida' AS Tabla,
    COUNT(*) AS 'Total Registros'
FROM 
    INV26A_Unidad_Valida

-- Cantidad de columnas
SELECT 
    COUNT(COLUMN_NAME) AS 'Total Columnas'
FROM 
    INFORMATION_SCHEMA.COLUMNS
WHERE 
    TABLE_NAME = 'INV26A_Unidad_Valida'

-- Inspección de índices
EXEC sp_helpindex 'INV26A_Unidad_Valida'

-- Restricciones y Verificación de reglas de integridad de datos
EXEC sp_helpconstraint 'INV26A_Unidad_Valida'

-- Estructura y tipos de datos
SELECT 
    COLUMN_NAME, 
    DATA_TYPE, 
    CHARACTER_MAXIMUM_LENGTH, 
    IS_NULLABLE
FROM 
    INFORMATION_SCHEMA.COLUMNS
WHERE 
    TABLE_NAME = 'INV26A_Unidad_Valida'
GO



/*
================================================================================
ARCHIVO:	raw_inv_suministros_full.csv - INVETARIO DE MERCANCIA (COMPRAS / SUMINITROS / ENTRADAS)
VERSION:    2.0 - EXTRACCIÓN MAESTRA (RAW DATA)
RESUMEN:	Captura masiva de 360,153 registros crudos sin filtros para 
            análisis de calidad y detección de nulos.
AUTOR:		Jose Luis Feliz Florian
FECHA:		Marzo 2026
================================================================================
*/

SELECT
	D.Sucursal,
	D.Ano,
	D.Periodo,
	H.Fecha_Transaccion,
	D.Tipo_Transaccion, --E= ENTRADA, S= SALIDA
	D.Tipo_Documento, --OS = ORDEN LOCAL, FT = TRANSFERENCIA FISICA, EF= ENTRADA FISICA, OI = ORDEN INTERNACIONAL, OP = ORDEN LOCAL POP, OJ= ORDEN INTERNACIONA POP
	D.Numero_Documento,
	D.Secuencia_Transaccion, -- ORDERN QUE SE REGISTRAN LOS ARTICULOS SEGUN NUMERO DE DOCUMENTO
	D.Tipo_Linea,
	D.Departamento,
	DP.Nombre,
	D.Clase_Articulo,
	CA.Nombre,
	D.Codigo_Articulo,
	A.Descripcion,
	A.Descripcion_Corta,
	A.Descripcion_Larga,
	D.Numero_Cliente,
	SP.Nombre,
	SP.Nombre_Comercial,
	H.Cliente,
	H.Nombre,
	D.Unidad_Medida,
	UM.Descripcion,
	UM.Factor_Conversion,
	UV.Unidad_Medida,
	UV.Peso_Bruto,
	UV.Peso_Contenido,
	UV.Peso_Neto,
	D.Factor_Conversion,
	D.Cantidad_Facturada,
	D.Costo_Unitario,
	D.Precio,
	D.Total,
	H.Valor_Bruto,
	H.Total_Cantidad,
	H.Costo_Total,
	H.Total_General,
	H.Estatus,
	H.Estatus_Impresion,
	H.Transferido_SCC,
	H.Transferido_SCG,
	H.Transferido_SCP,
	H.Moneda,
	H.Tasa
FROM 
		INV15B_Transaccion_D D
	LEFT JOIN 
		INV15A_Transaccion_H H
		ON 
			D.Sucursal = H.Sucursal
			AND 
			D.Almacen = H.Almacen
			AND
			D.Ano = H.Ano
			AND
			D.Periodo = H.Periodo
			AND
			D.Tipo_Transaccion = H.Tipo_Transaccion
			AND
			D.Tipo_Documento = H.Tipo_Documento
			AND
			D.Numero_Documento = H.Numero_Documento
	LEFT JOIN 
		INV08A_Articulo A
			ON 
				D.Sucursal = A.Sucursal
				AND
				D.Almacen = A.Almacen
				AND
				D.Codigo_Articulo = A.Codigo_Articulo
	LEFT JOIN 
		INV04A_Departamento DP
			ON
				D.Sucursal = DP.Sucursal
				AND
				D.Almacen = DP.Almacen
				AND
				D.Departamento = DP.Departamento
	LEFT JOIN 
		INV05A_Clase_Articulo CA
			ON
				D.Sucursal = CA.Sucursal
				AND
				D.Almacen = CA.Almacen
				AND
				D.Departamento = CA.Departamento
				AND
				D.Clase_Articulo = CA.Clase_Articulo
	LEFT JOIN 
		INV06A_Unidad_Medida UM
			ON
				D.Unidad_Medida = UM.Codigo_Medida
	LEFT JOIN 
		INV26A_Unidad_Valida UV
			ON
				D.Sucursal = UV.Sucursal
				AND
				D.Almacen = UV.Almacen
				AND
				D.Unidad_Medida= UV.Articulo
	LEFT JOIN
		SCP02A_Suplidor SP
			ON
				D.Sucursal = SP.Sucursal
				AND
				D.Numero_Cliente = SP.Suplidor
		


select top 10 * from INV15A_Transaccion_H
select top 10 * from INV15B_Transaccion_D
--select * from INV15B_Transaccion_D
select top 10 * from INV08A_Articulo
select top 10 * from INV04A_Departamento
select top 10 * from INV05A_Clase_Articulo
SELECT top 10 *  FROM FLA26A_Unidad_Medida
SELECT TOP 10 * FROM INV26A_Unidad_Valida
SELECT TOP 10 * FROM SCP02A_Suplidor



/*
================================================================================
ARCHIVO:	raw_suministros.csv - INVETARIO DE MERCANCIA (COMPRAS / SUMINITROS / ENTRADAS)
VERSION:    2.1 - TRANSFORMACIÓN Y LIMPIEZA 
RESUMEN:	Optimizado para 360,153 de registros con imputación de nulos. 
		    Total registros agrupado 2,202 
AUTOR:		Jose Luis Feliz Florian
FECHA:		Marzo 2026
================================================================================
*/
 
SELECT
        
        DATEFROMPARTS(-- Reconstrucción de la dimensión temporal (Día 1 del periodo)
            CAST(D.Ano AS INT), 
            CAST(D.Periodo AS INT), 
            1
        ) AS Fecha,
        TRIM(D.Clase_Articulo) AS Codigo_Clase,
        TRIM(CA.Nombre) AS Clase_Articulo,

		SUM(CAST(D.Cantidad_Facturada * ISNULL(UM.Factor_Conversion, 1) AS DECIMAL(18,4))) AS Cantidad_Normalizada_Total,
		SUM(CAST(D.Cantidad_Facturada * D.Costo_Unitario AS DECIMAL(18,2))) AS Costo_Total_Mensual
FROM 
		INV15B_Transaccion_D D
	LEFT JOIN 
		INV15A_Transaccion_H H
		ON 
			D.Sucursal = H.Sucursal
			AND 
			D.Almacen = H.Almacen
			AND
			D.Ano = H.Ano
			AND
			D.Periodo = H.Periodo
			AND
			D.Tipo_Transaccion = H.Tipo_Transaccion
			AND
			D.Tipo_Documento = H.Tipo_Documento
			AND
			D.Numero_Documento = H.Numero_Documento
	LEFT JOIN 
		INV08A_Articulo A
			ON 
				D.Sucursal = A.Sucursal
				AND
				D.Almacen = A.Almacen
				AND
				D.Codigo_Articulo = A.Codigo_Articulo
	LEFT JOIN 
		INV05A_Clase_Articulo CA
			ON
				D.Sucursal = CA.Sucursal
				AND
				D.Almacen = CA.Almacen
				AND
				D.Departamento = CA.Departamento
				AND
				D.Clase_Articulo = CA.Clase_Articulo
	LEFT JOIN 
		INV06A_Unidad_Medida UM
			ON
				D.Unidad_Medida = UM.Codigo_Medida
	LEFT JOIN
		SCP02A_Suplidor SP
			ON
				D.Sucursal = SP.Sucursal
				AND
				D.Numero_Cliente = SP.Suplidor
		
WHERE 
    D.Sucursal = '01'
    AND 
	D.Tipo_Transaccion = 'E'          -- Solo Entradas
    AND 
	D.Tipo_Documento IN ('OI', 'OS')  -- Compras Int. y Locales
    AND 
	H.Estatus = 'T'                   -- Solo Transacciones Válidas
    AND 
	A.Numero_Departamento = '01'      -- Solo Alimentos/Bebidas

GROUP BY 
    D.Ano, 
    D.Periodo, 
    D.Clase_Articulo, 
    CA.Nombre

ORDER BY 
    Fecha
ASC

/*
================================================================================
ARCHIVO:	raw_suministros.csv - INVETARIO DE MERCANCIA (COMPRAS / SUMINITROS / ENTRADAS)
VERSION:    2.2 - TRANSFORMACIÓN Y LIMPIEZA 
RESUMEN:	Consolidar suministros agregados filtrando registros 'A' vía contabilidad. 
			Optimizado para 360,153 de registros con imputación de nulos. 
		    Total registros agrupado 3048
AUTOR:		Jose Luis Feliz Florian
FECHA:		Marzo 2026
================================================================================
*/

SELECT
    DATEFROMPARTS(
        CAST(D.Ano AS INT), 
        CAST(D.Periodo AS INT), 
        1
    ) AS Fecha,
    TRIM(D.Clase_Articulo) AS Codigo_Clase,
    TRIM(CA.Nombre) AS Clase_Articulo,

    SUM(CAST(D.Cantidad_Facturada * ISNULL(UM.Factor_Conversion, 1) AS DECIMAL(18,4))) AS Cantidad_Normalizada_Total,
    SUM(CAST(D.Cantidad_Facturada * D.Costo_Unitario AS DECIMAL(18,2))) AS Costo_Total_Mensual
FROM 
    INV15B_Transaccion_D D
LEFT JOIN 
    INV15A_Transaccion_H H 
    ON  D.Sucursal = H.Sucursal
    AND D.Almacen = H.Almacen
    AND D.Ano = H.Ano
    AND D.Periodo = H.Periodo
    AND D.Tipo_Transaccion = H.Tipo_Transaccion
    AND D.Tipo_Documento = H.Tipo_Documento
    AND D.Numero_Documento = H.Numero_Documento
LEFT JOIN 
    INV05A_Clase_Articulo CA 
    ON  D.Sucursal = CA.Sucursal
    AND D.Almacen = CA.Almacen
    AND D.Departamento = CA.Departamento
    AND D.Clase_Articulo = CA.Clase_Articulo
LEFT JOIN 
    INV06A_Unidad_Medida UM 
    ON  D.Unidad_Medida = UM.Codigo_Medida
LEFT JOIN 
    INV08A_Articulo A 
    ON  D.Sucursal = A.Sucursal
    AND D.Almacen = A.Almacen
    AND D.Codigo_Articulo = A.Codigo_Articulo

WHERE 
	D.ano <> '1901'and
    D.Sucursal = '01'
    AND D.Tipo_Transaccion = 'E'
    AND D.Tipo_Documento IN ('OI', 'OS')
    AND A.Numero_Departamento = '01'
    -- LÓGICA DE VALIDACIÓN CONTABLE
    AND (
        H.Estatus = 'T' 
        OR (
            H.Estatus = 'A' 
            AND EXISTS (
                SELECT 1 
                FROM [MagicDB].[dbo].[SCG10A_General_Enlace] G
                WHERE G.Numero_Documento = H.Numero_Documento
                  AND G.Tipo_Documento = H.Tipo_Documento

            )
        )
    )
	
GROUP BY 
    D.Ano, 
    D.Periodo, 
    D.Clase_Articulo, 
    CA.Nombre
ORDER BY 
    Fecha ASC


/*
================================================================================
ARCHIVO:	View_Dataset_Suministros - INVETARIO DE MERCANCIA (COMPRAS / SUMINITROS / ENTRADAS)
VERSION:    3.0 - PERSISTENCIA (DATASET FINAL)
RESUMEN:	Creación de la Vista Analítica optimizada para consumo de BI 
            y Data Science basada en el modelo de 360,153 de registros.
AUTOR:		Jose Luis Feliz Florian
FECHA:		Marzo 2026
================================================================================
*/

DROP VIEW IF EXISTS View_Dataset_Suministros
GO

CREATE 
	VIEW 
		View_Dataset_Suministros
	AS
		SELECT
			DATEFROMPARTS(
				CAST(D.Ano AS INT), 
				CAST(D.Periodo AS INT), 
				1
			) AS Fecha,
			TRIM(D.Clase_Articulo) AS Codigo_Clase,
			TRIM(CA.Nombre) AS Clase_Articulo,

			SUM(CAST(D.Cantidad_Facturada * ISNULL(UM.Factor_Conversion, 1) AS DECIMAL(18,4))) AS Cantidad_Normalizada_Total,
			SUM(CAST(D.Cantidad_Facturada * D.Costo_Unitario AS DECIMAL(18,2))) AS Costo_Total_Mensual
		FROM 
			INV15B_Transaccion_D D
		LEFT JOIN 
			INV15A_Transaccion_H H 
			ON  D.Sucursal = H.Sucursal
			AND D.Almacen = H.Almacen
			AND D.Ano = H.Ano
			AND D.Periodo = H.Periodo
			AND D.Tipo_Transaccion = H.Tipo_Transaccion
			AND D.Tipo_Documento = H.Tipo_Documento
			AND D.Numero_Documento = H.Numero_Documento
		LEFT JOIN 
			INV05A_Clase_Articulo CA 
			ON  D.Sucursal = CA.Sucursal
			AND D.Almacen = CA.Almacen
			AND D.Departamento = CA.Departamento
			AND D.Clase_Articulo = CA.Clase_Articulo
		LEFT JOIN 
			INV06A_Unidad_Medida UM 
			ON  D.Unidad_Medida = UM.Codigo_Medida
		LEFT JOIN 
			INV08A_Articulo A 
			ON  D.Sucursal = A.Sucursal
			AND D.Almacen = A.Almacen
			AND D.Codigo_Articulo = A.Codigo_Articulo

		WHERE 
			D.ano <> '1901'and
			D.Sucursal = '01'
			AND D.Tipo_Transaccion = 'E'
			AND D.Tipo_Documento IN ('OI', 'OS')
			AND A.Numero_Departamento = '01'
			-- LÓGICA DE VALIDACIÓN CONTABLE
			AND (
				H.Estatus = 'T' 
				OR (
					H.Estatus = 'A' 
					AND EXISTS (
						SELECT 1 
						FROM [MagicDB].[dbo].[SCG10A_General_Enlace] G
						WHERE G.Numero_Documento = H.Numero_Documento
						  AND G.Tipo_Documento = H.Tipo_Documento

					)
				)
			)
	
		GROUP BY 
			D.Ano, 
			D.Periodo, 
			D.Clase_Articulo, 
			CA.Nombre

GO


/*
================================================================================
SCRIPTS:	PRUEBAS DE CALIDAD - INVETARIO DE MERCANCIA (COMPRAS / SUMINITROS / ENTRADAS)
RESUMEN:	Validar integridad de normalización y consistencia cronológica
AUTOR:		Jose Luis Feliz Florian
FECHA:		Marzo 2026
================================================================================
*/

/*
--------------------------------------------------------------------------------
PRUEBA 1: INTEGRIDAD DE NORMALIZACIÓN Y MAESTROS
RESUMEN: Detectar factores de conversión nulos que anulan la métrica física
--------------------------------------------------------------------------------
*/
SELECT 
    COUNT(*) AS Total_Registros,
    SUM(CASE WHEN Codigo_Clase IS NULL OR Codigo_Clase = '' THEN 1 ELSE 0 END) AS Clases_Nulos,
    SUM(CASE WHEN Cantidad_Normalizada_Total IS NULL OR Cantidad_Normalizada_Total = 0 THEN 1 ELSE 0 END) AS Cantidad_Error
FROM 
    (
      -- Subquery o referencia a la vista agrupada
      SELECT * FROM View_Dataset_Suministros 
    ) AS Prueba_Calidad_Vista
WHERE 
    Codigo_Clase IS NULL OR Cantidad_Normalizada_Total IS NULL


/*
--------------------------------------------------------------------------------
PRUEBA 2: RECONCILIACIÓN FINANCIERA (VISTA VS ORIGEN)
RESUMEN: Validar que el Costo Total Mensual coincida con el detalle transaccional
--------------------------------------------------------------------------------
*/
SELECT 
    (SELECT SUM(Costo_Total_Mensual) FROM View_Dataset_Suministros) AS Suma_Vista,
    (SELECT 
        SUM(D.Cantidad_Facturada * D.Costo_Unitario) 
     FROM 
        INV15B_Transaccion_D D
     INNER JOIN 
        INV15A_Transaccion_H H ON D.Numero_Documento = H.Numero_Documento
        AND D.Sucursal = H.Sucursal 
        AND D.Tipo_Transaccion = H.Tipo_Transaccion
     INNER JOIN 
        INV08A_Articulo A ON D.Codigo_Articulo = A.Codigo_Articulo 
        AND D.Sucursal = A.Sucursal
     WHERE 
        D.Sucursal = '01' 
        AND D.Tipo_Transaccion = 'E'            -- Solo Entradas
        AND D.Tipo_Documento IN ('OI', 'OS')    -- Solo Compras
        AND H.Estatus = 'T'                     -- Solo Terminados
        AND A.Numero_Departamento = '01')        -- Solo Catering
AS Suma_Origen_Filtrado


/*
--------------------------------------------------------------------------------
PRUEBA 3: CONTROL DE CALIDAD CRONOLÓGICO
RESUMEN: Identificar registros fuera de rango o con fechas futuras/corruptas
--------------------------------------------------------------------------------
*/
SELECT 
    COUNT(*) AS Registros_Error_Fecha,
    MIN(Fecha) AS Fecha_Inicio_Data,
    MAX(Fecha) AS Fecha_Fin_Data
FROM 
    View_Dataset_Suministros
WHERE 
    Fecha <= '1901-01-01' 
    OR Fecha > GETDATE()


/*
--------------------------------------------------------------------------------
PRUEBA 4: ANÁLISIS DE EXCLUSIÓN (EL "GAP")
RESUMEN: Diagnóstico de registros eliminados por reglas de negocio
--------------------------------------------------------------------------------
*/
SELECT 
    H.Estatus,
    A.Numero_Departamento,
    COUNT(*) AS Numero_Registros,
    SUM(D.Cantidad_Facturada * D.Costo_Unitario) AS Valor_Financiero_Excluido
FROM 
    INV15B_Transaccion_D D
LEFT JOIN 
    INV15A_Transaccion_H H ON D.Numero_Documento = H.Numero_Documento
LEFT JOIN 
    INV08A_Articulo A ON D.Codigo_Articulo = A.Codigo_Articulo
WHERE 
    D.Sucursal = '01' 
    AND (H.Estatus <> 'T' OR A.Numero_Departamento <> '01')
GROUP BY 
    H.Estatus, A.Numero_Departamento

