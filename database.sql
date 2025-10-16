CREATE TABLE autor (
  id_autor INTEGER PRIMARY KEY,
  nombre TEXT NOT NULL
);

CREATE TABLE libro (
  id_libro INTEGER PRIMARY KEY,
  titulo TEXT NOT NULL
);

CREATE TABLE autor_libro (
  id_autor INTEGER,
  id_libro INTEGER,
  PRIMARY KEY (id_autor, id_libro),
  FOREIGN KEY (id_autor) REFERENCES autor(id_autor),
  FOREIGN KEY (id_libro) REFERENCES libro(id_libro)
);