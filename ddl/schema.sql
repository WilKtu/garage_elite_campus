USE campuslands_mysql;

CREATE TABLE cliente(
    Id INT AUTO_INCREMENT NOT NULL PRIMARY KEY,
    nombre VARCHAR(50) NOT NULL,
    telefono VARCHAR(12) NOT NULL,
    email VARCHAR(30) NOT NULL,
    estado VARCHAR(15) NOT NULL DEFAULT 'Activo' 
)ENGINE=InnoDB; 

CREATE TABLE vehiculos(
    Id INT PRIMARY KEY AUTO_INCREMENT NOT NULL,
    cliente INT NOT NULL,
    tipo VARCHAR(40) NOT NULL,
    marca VARCHAR(30) NOT NULL,
    modelo VARCHAR(30) NOT NULL,
    placa VARCHAR(10) NOT NULL UNIQUE,
    anio DATE,
    CONSTRAINT fk_vehiculo_cliente 
        FOREIGN KEY (cliente) REFERENCES cliente(Id)
)ENGINE=InnoDB;

CREATE TABLE mecanicio(
    Id INT NOT NULL AUTO_INCREMENT PRIMARY KEY,
    nombre VARCHAR(30) NOT NULL,
    especialidad VARCHAR(40) NOT NULL
)ENGINE=InnoDB;