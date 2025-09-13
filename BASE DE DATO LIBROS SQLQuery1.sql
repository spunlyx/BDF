CREATE DATABASE TiendaLibros;

USE TiendaLibros;
CREATE TABLE Autores (
    id_autor INT PRIMARY KEY IDENTITY(1,1),
    nombre VARCHAR(100) NOT NULL,
    apellido VARCHAR(100) NOT NULL,
    nacionalidad VARCHAR(50) NOT NULL,
    fecha_nacimiento DATE NOT NULL
);

CREATE TABLE Usuarios (
    id_usuario INT PRIMARY KEY IDENTITY(1,1),
    nombre VARCHAR(100) NOT NULL,
    apellido VARCHAR(100) NOT NULL,
    correo VARCHAR(150) UNIQUE NOT NULL,
    tipo_usuario VARCHAR(50), 
    fecha_registro DATE DEFAULT GETDATE()
);

CREATE TABLE Libros (
    id_libro INT PRIMARY KEY IDENTITY(1,1),
    titulo VARCHAR(200) NOT NULL,
    id_autor INT NOT NULL,
    editorial VARCHAR(100) NOT NULL,
    anio_publicacion INT NOT NULL,
    cantidad_disponible INT NOT NULL,
    FOREIGN KEY (id_autor) REFERENCES Autores(id_autor)
);

CREATE TABLE Prestamos (
    id_prestamo INT PRIMARY KEY IDENTITY(1,1),
    id_libro INT NOT NULL,
    id_usuario INT NOT NULL,
    fecha_prestamo DATE NOT NULL,
    fecha_devolucion DATE NOT NULL,
    devuelto BIT DEFAULT 0 NOT NULL,
    FOREIGN KEY (id_libro) REFERENCES Libros(id_libro),
    FOREIGN KEY (id_usuario) REFERENCES Usuarios(id_usuario)
);


INSERT INTO Autores (nombre, apellido, nacionalidad, fecha_nacimiento) VALUES
('Gabriel', 'García Márquez', 'Colombiano', '1927-03-06'),
('Jane', 'Austen', 'Británica', '1775-12-16'),
('Stephen', 'King', 'Estadounidense', '1947-09-21'),
('Isabel', 'Allende', 'Chilena', '1942-08-02'),
('Haruki', 'Murakami', 'Japonés', '1949-01-12'),
('George', 'Orwell', 'Británico', '1903-06-25'),
('J.K.', 'Rowling', 'Británica', '1965-07-31'),
('Virginia', 'Woolf', 'Británica', '1882-01-25'),
('Mario', 'Vargas Llosa', 'Peruano', '1936-03-28'),
('Agatha', 'Christie', 'Británica', '1890-09-15');


INSERT INTO Usuarios (nombre, apellido, correo, tipo_usuario) VALUES
('Ana', 'Pérez', 'ana.perez@example.com', 'Estudiante'),
('Luis', 'Gómez', 'luis.gomez@example.com', 'Profesor'),
('Marta', 'Ramírez', 'marta.ramirez@example.com', 'Estudiante'),
('David', 'López', 'david.lopez@example.com', 'Administrativo'),
('Sofía', 'Martínez', 'sofia.martinez@example.com', 'Estudiante'),
('Carlos', 'Fernández', 'carlos.f@example.com', 'Estudiante'),
('Elena', 'García', 'elena.g@example.com', 'Profesor'),
('Pablo', 'Sánchez', 'pablo.s@example.com', 'Estudiante'),
('Laura', 'Díaz', 'laura.d@example.com', 'Estudiante'),
('Miguel', 'Hernández', 'miguel.h@example.com', 'Estudiante');



INSERT INTO Libros (titulo, id_autor, editorial, anio_publicacion, cantidad_disponible) VALUES
('Cien años de soledad', 1, 'Sudamericana', 1967, 5),
('Orgullo y prejuicio', 2, 'T. Egerton, Whitehall', 1813, 3),
('El resplandor', 3, 'Doubleday', 1977, 2),
('La casa de los espíritus', 4, 'Plaza & Janés', 1982, 4),
('Tokio Blues (Norwegian Wood)', 5, 'Kodansha', 1987, 6),
('1984', 6, 'Secker & Warburg', 1949, 1),
('Harry Potter y la piedra filosofal', 7, 'Bloomsbury', 1997, 8),
('La señora Dalloway', 8, 'Hogarth Press', 1925, 3),
('La ciudad y los perros', 9, 'Seix Barral', 1963, 2),
('Diez negritos', 10, 'Collins Crime Club', 1939, 5),
('El amor en los tiempos del cólera', 1, 'Oveja Negra', 1985, 3),
('Harry Potter y la cámara secreta', 7, 'Bloomsbury', 1998, 7),
('Crimen en el Orient Express', 10, 'Collins Crime Club', 1934, 4);



INSERT INTO Prestamos (id_libro, id_usuario, fecha_prestamo, fecha_devolucion) VALUES
(1, 1, '2023-05-10', '2023-05-25'),
(3, 2, '2023-06-01', '2023-06-15'),
(5, 3, '2023-06-05', '2023-06-20'),
(2, 1, '2023-06-12', '2023-06-27'),
(7, 4, '2023-07-01', '2023-07-16'),
(10, 5, '2023-07-05', '2023-07-20'),
(1, 6, '2023-07-15', '2023-07-30'),
(4, 7, '2023-07-20', '2023-08-04'),
(9, 8, '2023-08-01', '2023-08-16'),
(6, 9, '2023-08-05', '2023-08-20'),
(12, 10, '2023-08-10', '2023-08-25');

CREATE PROCEDURE usp_RestarExistencia
    @id_libro INT,
    @cantidad_disponible INT
AS
BEGIN
    SET NOCOUNT ON;
    
    IF EXISTS (SELECT 1
               FROM Libros
               WHERE id_libro = @id_libro
                 AND cantidad_disponible >= @cantidad_disponible)
    BEGIN
        UPDATE Libros
        SET cantidad_disponible = cantidad_disponible - @cantidad_disponible
        WHERE id_libro = @id_libro;
    END
END;
GO
EXEC usp_RestarExistencia @id_libro = 1 @cantidad_disponible = 1;
//////////////////////////////////////////////
USE TiendaLibros

-- Ver libros disponibles
CREATE PROCEDURE dispo
AS
BEGIN
    SELECT 
        Libros.id_libro,
        Libros.titulo,
        CONCAT(Autores.nombre, ' ', Autores.apellido) AS autor,
        Libros.editorial,
        Libros.anio_publicacion,
        Libros.cantidad_disponible
    FROM Libros
    JOIN Autores ON Libros.id_autor = Autores.id_autor
    WHERE Libros.cantidad_disponible > 0;
END;
GO

-- Agregar préstamo
CREATE PROCEDURE prestamo
    @id_libro INT,
    @id_usuario INT,
    @fecha_prestamo DATE,
    @fecha_devolucion DATE
AS
BEGIN
    INSERT INTO Prestamos (id_libro, id_usuario, fecha_prestamo, fecha_devolucion, devuelto)
    VALUES (@id_libro, @id_usuario, @fecha_prestamo, @fecha_devolucion, 0);

    UPDATE Libros
    SET cantidad_disponible = cantidad_disponible - 1
    WHERE id_libro = @id_libro;
END;
GO

EXEC dispo;
EXEC prestamo 1, 2, '2023-09-15', '2023-09-30';

/////////////////////////////////////////////////////////////////7
CREATE PROCEDURE sp_InsertarLibro
    @titulo VARCHAR(200),
    @id_autor INT,
    @editorial VARCHAR(100),
    @anio_publicacion INT,
    @cantidad_disponible INT
AS
BEGIN
    SET NOCOUNT ON;

    BEGIN TRANSACTION;
    BEGIN TRY
        -- Verificar si el autor existe
        IF NOT EXISTS (SELECT 1 FROM Autores WHERE id_autor = @id_autor)
        BEGIN
            RAISERROR('El autor especificado no existe.', 16, 1);
            ROLLBACK TRANSACTION;
            RETURN;
        END;

        -- Insertar el nuevo libro
        INSERT INTO Libros (titulo, id_autor, editorial, anio_publicacion, cantidad_disponible)
        VALUES (@titulo, @id_autor, @editorial, @anio_publicacion, @cantidad_disponible);

        COMMIT TRANSACTION;
        PRINT 'Libro insertado exitosamente.';
END TRY
BEGIN CATCH
IF @@TRANCOUNT > 0
ROLLBACK TRANSACTION;
THROW;
END CATCH;
END;
GO

EXECUTE sp_InsertarLibro 
    @titulo = 'Vanya', 
    @id_autor = 7, 
    @editorial = 'Libreria', 
    @anio_publicacion = 1975, 
    @cantidad_disponible = 7;





