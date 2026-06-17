CREATE DATABASE DWH_SCORPIONS;
GO

USE DWH_SCORPIONS;
GO

CREATE TABLE Dim_Tiempo (
    IdTiempo INT IDENTITY(1,1) PRIMARY KEY,
    Fecha DATE NOT NULL,
    Dia INT NOT NULL,
    Mes INT NOT NULL,
    NombreMes VARCHAR(20) NOT NULL, 
    Trimestre INT NOT NULL,
    Anio INT NOT NULL
);

CREATE TABLE Dim_Cliente (
    IdClienteDW INT IDENTITY(1,1) PRIMARY KEY,
    IdClienteOrigen BIGINT NOT NULL,
    NombreCliente NVARCHAR(150),  
    NitCi NVARCHAR(50),           
    Telefono NVARCHAR(30),         
    Direccion NVARCHAR(255)
);

CREATE TABLE Dim_Usuario (
    IdUsuarioDW INT IDENTITY(1,1) PRIMARY KEY,
    IdUsuarioOrigen BIGINT NOT NULL,
    NombreUsuario NVARCHAR(150),  
    Usuario NVARCHAR(50),        
    Rol NVARCHAR(50)              
);

CREATE TABLE Dim_Producto (
    IdProductoDW INT IDENTITY(1,1) PRIMARY KEY,
    IdProductoOrigen BIGINT NOT NULL,
    Codigo NVARCHAR(50),          
    NombreProducto NVARCHAR(150),  
    Categoria NVARCHAR(100),       
    PrecioVenta DECIMAL(12,2),
    Estado NVARCHAR(20)            
);

CREATE TABLE Fact_Ventas (
    IdFactVenta BIGINT IDENTITY(1,1) PRIMARY KEY,
    IdTiempo INT NOT NULL,
    IdClienteDW INT NOT NULL,
    IdUsuarioDW INT NOT NULL,
    IdProductoDW INT NOT NULL,
    Cantidad INT NOT NULL,
    PrecioUnitario DECIMAL(12,2) NOT NULL,
    Subtotal DECIMAL(14,2) NOT NULL,

    FOREIGN KEY (IdTiempo) REFERENCES Dim_Tiempo(IdTiempo),
    FOREIGN KEY (IdClienteDW) REFERENCES Dim_Cliente(IdClienteDW),
    FOREIGN KEY (IdUsuarioDW) REFERENCES Dim_Usuario(IdUsuarioDW),
    FOREIGN KEY (IdProductoDW) REFERENCES Dim_Producto(IdProductoDW)
);
GO

-- PROCEDIMIENTO PARA LA DIM TIEMPO
USE DWH_SCORPIONS;
GO

CREATE PROCEDURE SP_CargarTiempo
AS
BEGIN
    SET NOCOUNT ON; 
    DECLARE @Fecha DATE = '2025-01-01';
    WHILE @Fecha <= '2030-12-31'
    BEGIN
        INSERT INTO Dim_Tiempo
        (
            Fecha,
            Dia,
            Mes,
            NombreMes,
            Trimestre,
            Anio
        )
        VALUES
        (
            @Fecha,
            DAY(@Fecha),
            MONTH(@Fecha),
            DATENAME(MONTH, @Fecha),
            DATEPART(QUARTER, @Fecha),
            YEAR(@Fecha)
        );

        SET @Fecha = DATEADD(DAY, 1, @Fecha);
    END
END;
GO

-- CRAGA DE DATOS DIM TIEMPO
USE DWH_SCORPIONS;
GO
DELETE FROM Dim_Tiempo;
DECLARE @FechaInicio DATE = '2025-01-01';
DECLARE @FechaFin    DATE = '2030-12-31';
WHILE @FechaInicio <= @FechaFin
BEGIN
    INSERT INTO Dim_Tiempo
    (
        Fecha,
        Dia,
        Mes,
        NombreMes,
        Trimestre,
        Anio
    )
    VALUES
    (
        @FechaInicio,
        DAY(@FechaInicio),
        MONTH(@FechaInicio),
        UPPER(LEFT(DATENAME(MONTH, @FechaInicio), 1)) + LOWER(SUBSTRING(DATENAME(MONTH, @FechaInicio), 2, 20)),
        DATEPART(QUARTER, @FechaInicio),
        YEAR(@FechaInicio)
    );
    SET @FechaInicio = DATEADD(DAY, 1, @FechaInicio);
END;
GO
SELECT TOP 10 * FROM Dim_Tiempo;



-- TABLA DE ERRORES DE FACT VENTAS
USE DWH_SCORPIONS;
GO

CREATE TABLE Fact_Ventas_Error (
    IdError BIGINT IDENTITY(1,1) PRIMARY KEY,
    IdVentaOrigen INT,
    Cantidad INT,
    PrecioUnitario DECIMAL(12,2),
    Subtotal DECIMAL(14,2),
    Motivo VARCHAR(200),
    FechaCarga DATETIME DEFAULT GETDATE()
);
GO
 
