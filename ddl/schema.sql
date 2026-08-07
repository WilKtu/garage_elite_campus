USE campuslands_mysql;

CREATE TABLE cliente(
    Id INT AUTO_INCREMENT NOT NULL PRIMARY KEY,
    nombre VARCHAR(50) NOT NULL,
    telefono VARCHAR(12) NOT NULL,
    email VARCHAR(30) NOT NULL,
    estado VARCHAR(15) NOT NULL DEFAULT 'Activo' 
)ENGINE=InnoDB;