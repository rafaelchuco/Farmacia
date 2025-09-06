-- =========================================================
-- Base de datos: farmacia
-- Esquema según el diagrama (ventas, compras y maestros)
-- Probado para MySQL 8+
-- =========================================================

-- Limpieza opcional
DROP DATABASE IF EXISTS farmacia;
CREATE DATABASE farmacia CHARACTER SET utf8mb4 COLLATE utf8mb4_spanish_ci;
USE farmacia;

-- =======================
-- Tablas maestras
-- =======================

CREATE TABLE Laboratorio (
  CodLab        INT PRIMARY KEY AUTO_INCREMENT,
  razonSocial   VARCHAR(120) NOT NULL,
  direccion     VARCHAR(180),
  telefono      VARCHAR(30),
  email         VARCHAR(120),
  contacto      VARCHAR(120)
) ENGINE=InnoDB;

CREATE TABLE Especialidad (
  CodEspec        INT PRIMARY KEY AUTO_INCREMENT,
  descripcionEsp  VARCHAR(100) NOT NULL
) ENGINE=InnoDB;

CREATE TABLE TipoMedic (
  CodTipoMed   INT PRIMARY KEY AUTO_INCREMENT,
  descripcion  VARCHAR(100) NOT NULL
) ENGINE=InnoDB;

CREATE TABLE Medicamento (
  CodMedicamento   INT PRIMARY KEY AUTO_INCREMENT,
  descripcionMed   VARCHAR(150) NOT NULL,
  fechaFabricacion DATE,
  fechaVencimiento DATE,
  Presentacion     VARCHAR(80),
  stock            INT NOT NULL DEFAULT 0,
  precioVentaUni   DECIMAL(10,2) NOT NULL DEFAULT 0.00,
  precioVentaPres  DECIMAL(10,2) NULL,          -- (precio por presentación, si aplica)
  CodTipoMed       INT,
  Marca            VARCHAR(80),
  CodEspec         INT,
  CONSTRAINT fk_med_tipomed   FOREIGN KEY (CodTipoMed) REFERENCES TipoMedic(CodTipoMed),
  CONSTRAINT fk_med_espec     FOREIGN KEY (CodEspec)   REFERENCES Especialidad(CodEspec)
) ENGINE=InnoDB;

-- =======================
-- Ventas
-- =======================

CREATE TABLE OrdenVenta (
  NroOrdenVta   INT PRIMARY KEY AUTO_INCREMENT,
  fechaEmision  DATE NOT NULL,
  Motivo        VARCHAR(150),
  Situacion     ENUM('PENDIENTE','PAGADA','ANULADA') NOT NULL DEFAULT 'PENDIENTE'
) ENGINE=InnoDB;

CREATE TABLE DetalleOrdenVta (
  NroOrdenVta       INT,
  CodMedicamento    INT,
  descripcionMed    VARCHAR(150),
  cantidadRequerida INT NOT NULL CHECK (cantidadRequerida > 0),
  PRIMARY KEY (NroOrdenVta, CodMedicamento),
  CONSTRAINT fk_dv_ov   FOREIGN KEY (NroOrdenVta)    REFERENCES OrdenVenta(NroOrdenVta),
  CONSTRAINT fk_dv_med  FOREIGN KEY (CodMedicamento) REFERENCES Medicamento(CodMedicamento)
) ENGINE=InnoDB;

-- =======================
-- Compras
-- =======================

CREATE TABLE OrdenCompra (
  NroOrdenC      INT PRIMARY KEY AUTO_INCREMENT,
  fechaEmision   DATE NOT NULL,
  Situacion      ENUM('PENDIENTE','RECEPCIONADA','ANULADA') NOT NULL DEFAULT 'PENDIENTE',
  Total          DECIMAL(12,2) NOT NULL DEFAULT 0.00,
  CodLab         INT NOT NULL,
  NroFacturaProv VARCHAR(60),
  CONSTRAINT fk_oc_lab FOREIGN KEY (CodLab) REFERENCES Laboratorio(CodLab)
) ENGINE=InnoDB;

CREATE TABLE DetalleOrdenCompra (
  NroOrdenC     INT,
  CodMedicamento INT,
  descripcion    VARCHAR(150),
  cantidad       INT NOT NULL CHECK (cantidad > 0),
  precio         DECIMAL(10,2) NOT NULL CHECK (precio >= 0),
  montouni       DECIMAL(12,2) GENERATED ALWAYS AS (cantidad * precio) STORED,
  PRIMARY KEY (NroOrdenC, CodMedicamento),
  CONSTRAINT fk_dc_oc  FOREIGN KEY (NroOrdenC)     REFERENCES OrdenCompra(NroOrdenC),
  CONSTRAINT fk_dc_med FOREIGN KEY (CodMedicamento) REFERENCES Medicamento(CodMedicamento)
) ENGINE=InnoDB;

-- =========================================================
-- Datos de ejemplo
-- =========================================================

-- Laboratorios
INSERT INTO Laboratorio (razonSocial, direccion, telefono, email, contacto) VALUES
('Farmalab S.A.', 'Av. Salud 123, Lima',  '01-5551111', 'contacto@farmalab.pe', 'María Gómez'),
('BioVida SAC',   'Jr. Bienestar 456',    '01-5552222', 'ventas@biovida.pe',    'Luis Rojas'),
('Quimedic SRL',  'Calle Medic 789',      '01-5553333', 'info@quimedic.pe',     'Ana Torres');

-- Especialidades
INSERT INTO Especialidad (descripcionEsp) VALUES
('Cardiología'), ('Pediatría'), ('Dermatología'), ('Medicina General');

-- Tipos de medicamento
INSERT INTO TipoMedic (descripcion) VALUES
('Antibiótico'), ('Analgésico'), ('Antiinflamatorio'), ('Antihistamínico');

-- Medicamentos
INSERT INTO Medicamento
(descripcionMed, fechaFabricacion, fechaVencimiento, Presentacion, stock, precioVentaUni, precioVentaPres, CodTipoMed, Marca, CodEspec)
VALUES
('Amoxicilina 500mg', '2025-04-10', '2027-04-10', 'Caja x 10 cápsulas',  120, 3.50,  32.00, 1, 'Genfar',     4),
('Ibuprofeno 400mg',  '2025-03-05', '2027-03-05', 'Blíster x 10',        200, 2.00,  18.00, 3, 'MK',         4),
('Paracetamol 500mg', '2025-02-15', '2027-02-15', 'Caja x 10 tabletas',  180, 1.80,  16.00, 2, 'IFASA',      4),
('Cetirizina 10mg',   '2025-01-20', '2027-01-20', 'Caja x 10 tabletas',   90, 2.50,  20.00, 4, 'Siegfried',  2),
('Clotrimazol crema', '2025-05-01', '2027-05-01', 'Tubo 20g',             40, 8.90,  NULL,   1, 'Bayer',      3),
('Aspirina 100mg',    '2025-03-22', '2028-03-22', 'Blíster x 14',        160, 1.50,  19.00, 2, 'Bayer',      1),
('Naproxeno 500mg',   '2025-04-30', '2027-04-30', 'Caja x 10 tabletas',   75, 3.20,  28.50, 3, 'Teva',       1),
('Jarabe pediátrico', '2025-02-28', '2027-08-28', 'Frasco 120ml',         55, 9.50,  NULL,   2, 'La Santé',   2);

-- Compras (a laboratorios)
INSERT INTO OrdenCompra (fechaEmision, Situacion, Total, CodLab, NroFacturaProv) VALUES
('2025-08-20', 'RECEPCIONADA', 0, 1, 'F001-000345'),
('2025-08-28', 'RECEPCIONADA', 0, 2, 'F002-000198');

-- Detalle de compras (calcula montouni automáticamente)
-- OC 1
INSERT INTO DetalleOrdenCompra (NroOrdenC, CodMedicamento, descripcion, cantidad, precio) VALUES
(1, 1, 'Amoxicilina 500mg', 100, 3.50),   -- 350.00
(1, 2, 'Ibuprofeno 400mg',  200, 2.00);   -- 400.00

-- OC 2
INSERT INTO DetalleOrdenCompra (NroOrdenC, CodMedicamento, descripcion, cantidad, precio) VALUES
(2, 3, 'Paracetamol 500mg', 150, 1.60),   -- 240.00
(2, 4, 'Cetirizina 10mg',    80, 2.20),   -- 176.00
(2, 8, 'Jarabe pediátrico',  60, 7.90);   -- 474.00

-- Actualizamos el Total de la orden de compra con la suma de sus detalles
UPDATE OrdenCompra oc
JOIN (
  SELECT NroOrdenC, SUM(montouni) AS total
  FROM DetalleOrdenCompra
  GROUP BY NroOrdenC
) t ON t.NroOrdenC = oc.NroOrdenC
SET oc.Total = t.total;

-- Ajustamos stock tras compras (entrada de almacén simple)
UPDATE Medicamento m
JOIN (
  SELECT CodMedicamento, SUM(cantidad) qty
  FROM DetalleOrdenCompra GROUP BY CodMedicamento
) d ON d.CodMedicamento = m.CodMedicamento
SET m.stock = m.stock + d.qty;

-- Ventas
INSERT INTO OrdenVenta (fechaEmision, Motivo, Situacion) VALUES
('2025-09-02', 'Venta mostrador', 'PAGADA'),
('2025-09-05', 'Receta médica',   'PENDIENTE');

INSERT INTO DetalleOrdenVta (NroOrdenVta, CodMedicamento, descripcionMed, cantidadRequerida) VALUES
(1, 3, 'Paracetamol 500mg',  5),
(1, 2, 'Ibuprofeno 400mg',   3),
(2, 1, 'Amoxicilina 500mg', 10),
(2, 4, 'Cetirizina 10mg',    2);

-- Disminuimos stock por ventas (salida de almacén simple)
UPDATE Medicamento m
JOIN (
  SELECT CodMedicamento, SUM(cantidadRequerida) qty
  FROM DetalleOrdenVta GROUP BY CodMedicamento
) v ON v.CodMedicamento = m.CodMedicamento
SET m.stock = GREATEST(0, m.stock - v.qty);

-- =======================
-- Vistas útiles (opcionales)
-- =======================
CREATE OR REPLACE VIEW v_inventario AS
SELECT CodMedicamento, descripcionMed, Presentacion, Marca, stock, precioVentaUni
FROM Medicamento;

CREATE OR REPLACE VIEW v_detalle_compra AS
SELECT oc.NroOrdenC, oc.fechaEmision, l.razonSocial,
       dc.CodMedicamento, dc.descripcion, dc.cantidad, dc.precio, dc.montouni,
       oc.Total
FROM OrdenCompra oc
JOIN Laboratorio l       ON l.CodLab = oc.CodLab
JOIN DetalleOrdenCompra dc ON dc.NroOrdenC = oc.NroOrdenC;

CREATE OR REPLACE VIEW v_detalle_venta AS
SELECT ov.NroOrdenVta, ov.fechaEmision, ov.Situacion,
       dv.CodMedicamento, dv.descripcionMed, dv.cantidadRequerida
FROM OrdenVenta ov
JOIN DetalleOrdenVta dv ON dv.NroOrdenVta = ov.NroOrdenVta;

-- =======================
-- Pruebas rápidas
-- =======================
-- SELECT * FROM v_inventario;
-- SELECT * FROM v_detalle_compra;
-- SELECT * FROM v_detalle_venta;
