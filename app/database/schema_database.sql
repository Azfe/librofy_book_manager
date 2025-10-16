-- ============================================================================
-- SCHEMA BASE DE DATOS - SISTEMA DE GESTIÓN DE LIBROS Y AUTORES
-- Base de datos: SQLite
-- Versión: 1.0
-- ============================================================================

-- ============================================================================
-- TABLA: libros
-- Descripción: Almacena información de los libros del catálogo
-- ============================================================================
CREATE TABLE IF NOT EXISTS libros (
    id_libro INTEGER PRIMARY KEY AUTOINCREMENT,
    isbn VARCHAR(13) NOT NULL UNIQUE,
    titulo VARCHAR(500) NOT NULL,
    editorial VARCHAR(200),
    anio_publicacion INTEGER,
    genero VARCHAR(100),
    numero_paginas INTEGER,
    idioma VARCHAR(50) DEFAULT 'Español',
    descripcion TEXT,
    fecha_creacion DATETIME NOT NULL DEFAULT CURRENT_TIMESTAMP,
    fecha_actualizacion DATETIME DEFAULT CURRENT_TIMESTAMP,
    
    -- Constraints
    CONSTRAINT chk_isbn_length CHECK (LENGTH(isbn) IN (10, 13)),
    CONSTRAINT chk_anio_publicacion CHECK (anio_publicacion >= 1000 AND anio_publicacion <= 2025),
    CONSTRAINT chk_numero_paginas CHECK (numero_paginas > 0)
);

-- ============================================================================
-- TABLA: autores
-- Descripción: Almacena información de los autores
-- ============================================================================
CREATE TABLE IF NOT EXISTS autores (
    id_autor INTEGER PRIMARY KEY AUTOINCREMENT,
    nombre VARCHAR(100) NOT NULL,
    apellido VARCHAR(100) NOT NULL,
    fecha_nacimiento DATE,
    nacionalidad VARCHAR(100),
    biografia TEXT,
    email VARCHAR(255),
    fecha_creacion DATETIME NOT NULL DEFAULT CURRENT_TIMESTAMP,
    fecha_actualizacion DATETIME DEFAULT CURRENT_TIMESTAMP,
    
    -- Constraints
    CONSTRAINT chk_nombre_length CHECK (LENGTH(TRIM(nombre)) >= 2),
    CONSTRAINT chk_apellido_length CHECK (LENGTH(TRIM(apellido)) >= 2),
    CONSTRAINT chk_email_format CHECK (email IS NULL OR email LIKE '%_@__%.__%')
);

-- ============================================================================
-- TABLA: libro_autor (Tabla intermedia - Relación muchos a muchos)
-- Descripción: Relaciona libros con autores, incluyendo rol y orden
-- ============================================================================
CREATE TABLE IF NOT EXISTS libro_autor (
    id_libro INTEGER NOT NULL,
    id_autor INTEGER NOT NULL,
    rol VARCHAR(50) NOT NULL DEFAULT 'Autor',
    orden INTEGER NOT NULL DEFAULT 1,
    fecha_asociacion DATETIME NOT NULL DEFAULT CURRENT_TIMESTAMP,
    
    -- Clave primaria compuesta
    PRIMARY KEY (id_libro, id_autor),
    
    -- Claves foráneas
    FOREIGN KEY (id_libro) REFERENCES libros(id_libro) ON DELETE CASCADE,
    FOREIGN KEY (id_autor) REFERENCES autores(id_autor) ON DELETE CASCADE,
    
    -- Constraints
    CONSTRAINT chk_rol_valido CHECK (
        rol IN ('Autor principal', 'Coautor', 'Editor', 'Traductor', 'Ilustrador', 'Compilador', 'Autor')
    ),
    CONSTRAINT chk_orden_positivo CHECK (orden > 0)
);

-- ============================================================================
-- ÍNDICES PARA OPTIMIZACIÓN DE CONSULTAS
-- ============================================================================

-- Índices para tabla libros
CREATE INDEX IF NOT EXISTS idx_libros_isbn ON libros(isbn);
CREATE INDEX IF NOT EXISTS idx_libros_titulo ON libros(titulo);
CREATE INDEX IF NOT EXISTS idx_libros_genero ON libros(genero);
CREATE INDEX IF NOT EXISTS idx_libros_anio ON libros(anio_publicacion);
CREATE INDEX IF NOT EXISTS idx_libros_editorial ON libros(editorial);
CREATE INDEX IF NOT EXISTS idx_libros_idioma ON libros(idioma);

-- Índices para tabla autores
CREATE INDEX IF NOT EXISTS idx_autores_apellido ON autores(apellido);
CREATE INDEX IF NOT EXISTS idx_autores_nombre ON autores(nombre);
CREATE INDEX IF NOT EXISTS idx_autores_nacionalidad ON autores(nacionalidad);
CREATE INDEX IF NOT EXISTS idx_autores_nombre_completo ON autores(apellido, nombre);

-- Índices para tabla libro_autor
CREATE INDEX IF NOT EXISTS idx_libro_autor_libro ON libro_autor(id_libro);
CREATE INDEX IF NOT EXISTS idx_libro_autor_autor ON libro_autor(id_autor);
CREATE INDEX IF NOT EXISTS idx_libro_autor_rol ON libro_autor(rol);

-- ============================================================================
-- TRIGGERS PARA ACTUALIZACIÓN AUTOMÁTICA DE TIMESTAMPS
-- ============================================================================

-- Trigger para actualizar fecha_actualizacion en libros
CREATE TRIGGER IF NOT EXISTS trg_libros_update_timestamp
AFTER UPDATE ON libros
FOR EACH ROW
BEGIN
    UPDATE libros 
    SET fecha_actualizacion = CURRENT_TIMESTAMP 
    WHERE id_libro = NEW.id_libro;
END;

-- Trigger para actualizar fecha_actualizacion en autores
CREATE TRIGGER IF NOT EXISTS trg_autores_update_timestamp
AFTER UPDATE ON autores
FOR EACH ROW
BEGIN
    UPDATE autores 
    SET fecha_actualizacion = CURRENT_TIMESTAMP 
    WHERE id_autor = NEW.id_autor;
END;

-- ============================================================================
-- VISTAS ÚTILES
-- ============================================================================

-- Vista: Libros con conteo de autores
CREATE VIEW IF NOT EXISTS v_libros_con_autores AS
SELECT 
    l.id_libro,
    l.isbn,
    l.titulo,
    l.editorial,
    l.anio_publicacion,
    l.genero,
    l.numero_paginas,
    l.idioma,
    COUNT(la.id_autor) as total_autores,
    GROUP_CONCAT(a.apellido || ', ' || a.nombre, ' | ') as autores
FROM libros l
LEFT JOIN libro_autor la ON l.id_libro = la.id_libro
LEFT JOIN autores a ON la.id_autor = a.id_autor
GROUP BY l.id_libro;

-- Vista: Autores con conteo de libros
CREATE VIEW IF NOT EXISTS v_autores_con_libros AS
SELECT 
    a.id_autor,
    a.nombre,
    a.apellido,
    a.nombre || ' ' || a.apellido as nombre_completo,
    a.nacionalidad,
    a.email,
    COUNT(la.id_libro) as total_libros,
    MIN(l.anio_publicacion) as primera_publicacion,
    MAX(l.anio_publicacion) as ultima_publicacion
FROM autores a
LEFT JOIN libro_autor la ON a.id_autor = la.id_autor
LEFT JOIN libros l ON la.id_libro = l.id_libro
GROUP BY a.id_autor;

-- Vista: Detalle completo de libros con autores
CREATE VIEW IF NOT EXISTS v_libros_detalle AS
SELECT 
    l.id_libro,
    l.isbn,
    l.titulo,
    l.editorial,
    l.anio_publicacion,
    l.genero,
    l.numero_paginas,
    l.idioma,
    l.descripcion,
    a.id_autor,
    a.nombre || ' ' || a.apellido as nombre_autor,
    la.rol,
    la.orden,
    l.fecha_creacion,
    l.fecha_actualizacion
FROM libros l
LEFT JOIN libro_autor la ON l.id_libro = la.id_libro
LEFT JOIN autores a ON la.id_autor = a.id_autor
ORDER BY l.titulo, la.orden;

-- ============================================================================
-- DATOS DE PRUEBA (SEEDS)
-- ============================================================================

-- Insertar autores de ejemplo
INSERT INTO autores (nombre, apellido, fecha_nacimiento, nacionalidad, biografia) VALUES
('Gabriel', 'García Márquez', '1927-03-06', 'Colombiana', 'Escritor y periodista colombiano, Premio Nobel de Literatura 1982.'),
('Isabel', 'Allende', '1942-08-02', 'Chilena', 'Escritora chilena, reconocida por sus novelas de realismo mágico.'),
('Jorge', 'Luis Borges', '1899-08-24', 'Argentina', 'Escritor argentino, uno de los autores más destacados de la literatura del siglo XX.'),
('Mario', 'Vargas Llosa', '1936-03-28', 'Peruana', 'Escritor peruano, Premio Nobel de Literatura 2010.'),
('Julio', 'Cortázar', '1914-08-26', 'Argentina', 'Escritor, traductor e intelectual argentino.'),
('Pablo', 'Neruda', '1904-07-12', 'Chilena', 'Poeta chileno, Premio Nobel de Literatura 1971.'),
('Octavio', 'Paz', '1914-03-31', 'Mexicana', 'Poeta, escritor y diplomático mexicano, Premio Nobel de Literatura 1990.');

-- Insertar libros de ejemplo
INSERT INTO libros (isbn, titulo, editorial, anio_publicacion, genero, numero_paginas, idioma, descripcion) VALUES
('9780307474728', 'Cien años de soledad', 'Sudamericana', 1967, 'Novela', 471, 'Español', 'Obra maestra de Gabriel García Márquez que narra la historia de la familia Buendía.'),
('9788497592208', 'La casa de los espíritus', 'Plaza & Janés', 1982, 'Novela', 453, 'Español', 'Primera novela de Isabel Allende que cuenta la historia de la familia Trueba.'),
('9788499089515', 'El Aleph', 'Emecé', 1949, 'Cuento', 200, 'Español', 'Colección de cuentos de Jorge Luis Borges.'),
('9788420412146', 'La ciudad y los perros', 'Seix Barral', 1963, 'Novela', 408, 'Español', 'Primera novela de Mario Vargas Llosa ambientada en el Colegio Militar Leoncio Prado.'),
('9788420633138', 'Rayuela', 'Sudamericana', 1963, 'Novela', 600, 'Español', 'Novela experimental de Julio Cortázar.'),
('9788432217371', 'Veinte poemas de amor y una canción desesperada', 'Nascimento', 1924, 'Poesía', 132, 'Español', 'Colección de poemas de Pablo Neruda.'),
('9788432248104', 'El laberinto de la soledad', 'Fondo de Cultura Económica', 1950, 'Ensayo', 192, 'Español', 'Ensayo de Octavio Paz sobre la identidad mexicana.'),
('9788497592444', 'Crónica de una muerte anunciada', 'Oveja Negra', 1981, 'Novela', 120, 'Español', 'Novela corta de Gabriel García Márquez basada en un hecho real.'),
('9788420471839', 'Ficciones', 'Sur', 1944, 'Cuento', 174, 'Español', 'Colección de cuentos de Jorge Luis Borges.'),
('9788466331876', 'Eva Luna', 'Plaza & Janés', 1987, 'Novela', 292, 'Español', 'Novela de Isabel Allende sobre una niña huérfana.');

-- Relacionar autores con libros
INSERT INTO libro_autor (id_libro, id_autor, rol, orden) VALUES
-- Cien años de soledad - Gabriel García Márquez
(1, 1, 'Autor principal', 1),
-- La casa de los espíritus - Isabel Allende
(2, 2, 'Autor principal', 1),
-- El Aleph - Jorge Luis Borges
(3, 3, 'Autor principal', 1),
-- La ciudad y los perros - Mario Vargas Llosa
(4, 4, 'Autor principal', 1),
-- Rayuela - Julio Cortázar
(5, 5, 'Autor principal', 1),
-- Veinte poemas de amor - Pablo Neruda
(6, 6, 'Autor principal', 1),
-- El laberinto de la soledad - Octavio Paz
(7, 7, 'Autor principal', 1),
-- Crónica de una muerte anunciada - Gabriel García Márquez
(8, 1, 'Autor principal', 1),
-- Ficciones - Jorge Luis Borges
(9, 3, 'Autor principal', 1),
-- Eva Luna - Isabel Allende
(10, 2, 'Autor principal', 1);

-- ============================================================================
-- CONSULTAS ÚTILES PARA VERIFICACIÓN
-- ============================================================================

-- Ver todos los libros con sus autores
-- SELECT * FROM v_libros_con_autores;

-- Ver todos los autores con conteo de libros
-- SELECT * FROM v_autores_con_libros;

-- Ver detalle completo
-- SELECT * FROM v_libros_detalle;

-- Buscar libros por autor
-- SELECT l.* FROM libros l
-- JOIN libro_autor la ON l.id_libro = la.id_libro
-- JOIN autores a ON la.id_autor = a.id_autor
-- WHERE a.apellido LIKE '%García%';

-- Buscar autores por libro
-- SELECT a.* FROM autores a
-- JOIN libro_autor la ON a.id_autor = la.id_autor
-- JOIN libros l ON la.id_libro = l.id_libro
-- WHERE l.titulo LIKE '%Cien años%';

-- Libros sin autores
-- SELECT * FROM libros l
-- WHERE NOT EXISTS (
--     SELECT 1 FROM libro_autor la WHERE la.id_libro = l.id_libro
-- );

-- Autores sin libros
-- SELECT * FROM autores a
-- WHERE NOT EXISTS (
--     SELECT 1 FROM libro_autor la WHERE la.id_autor = a.id_autor
-- );

-- ============================================================================
-- ESTADÍSTICAS
-- ============================================================================

-- Total de libros por género
-- SELECT genero, COUNT(*) as total
-- FROM libros
-- GROUP BY genero
-- ORDER BY total DESC;

-- Total de libros por año
-- SELECT anio_publicacion, COUNT(*) as total
-- FROM libros
-- GROUP BY anio_publicacion
-- ORDER BY anio_publicacion DESC;

-- Autores más prolíficos
-- SELECT 
--     a.nombre || ' ' || a.apellido as autor,
--     COUNT(la.id_libro) as total_libros
-- FROM autores a
-- JOIN libro_autor la ON a.id_autor = la.id_autor
-- GROUP BY a.id_autor
-- ORDER BY total_libros DESC
-- LIMIT 10;

-- ============================================================================
-- FIN DEL SCHEMA
-- ============================================================================