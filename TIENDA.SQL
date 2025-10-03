
/*CREACIÓN DE TABLAS*/

/* Creamos la tabla de categorías de productos.
Cada categoría Lácteos, Panadería, Granos tiene un id único PK y un nombre.*/
CREATE TABLE tienda.categorias (
    id_categoria SERIAL PRIMARY KEY,
    nombre TEXT NOT NULL
);

/*Creamos la tabla de proveedores.
Cada proveedor tiene un id único, un nombre y un teléfono de contacto.*/
CREATE TABLE tienda.proveedores (
    id_proveedor SERIAL PRIMARY KEY,
    nombre TEXT NOT NULL,
    telefono TEXT
);

/*Creamos la tabla de productos.
Cada producto tiene id, nombre, precio, stock inventario, 
y además pertenece a una categoría y un proveedor FK.*/
CREATE TABLE tienda.productos (
    id_producto SERIAL PRIMARY KEY,
    nombre TEXT NOT NULL,
    precio NUMERIC(12,2) NOT NULL,
    stock INTEGER NOT NULL DEFAULT 0,
    id_categoria INT REFERENCES tienda.categorias(id_categoria),
    id_proveedor INT REFERENCES tienda.proveedores(id_proveedor)
);

/*Creamos la tabla de clientes.
Guardaremos id, nombre y teléfono de cada cliente.*/
CREATE TABLE tienda.clientes (
    id_cliente SERIAL PRIMARY KEY,
    nombre TEXT NOT NULL,
    telefono TEXT
);

/*Creamos la tabla de ventas (encabezado).
Cada venta tiene un id, la fecha (por defecto la actual) y el cliente que la realizó.*/
CREATE TABLE tienda.ventas (
    id_venta SERIAL PRIMARY KEY,
    fecha TIMESTAMP DEFAULT now(),
    id_cliente INT REFERENCES tienda.clientes(id_cliente)
);

/*Creamos la tabla de detalle de ventas.
Aquí se guarda qué productos se vendieron en cada venta, con cantidad y precio.*/
CREATE TABLE tienda.detalle_ventas (
    id_detalle SERIAL PRIMARY KEY,
    id_venta INT REFERENCES tienda.ventas(id_venta),
    id_producto INT REFERENCES tienda.productos(id_producto),
    cantidad INTEGER NOT NULL,
    precio_unitario NUMERIC(12,2) NOT NULL
);


/*INSERCIÓN DE DATOS INICIALES*/


/*Insertamos categorías básicas en la tabla categorias.*/
INSERT INTO tienda.categorias (nombre) 
VALUES ('Lácteos'), ('Panadería'), ('Granos');

/*Insertamos un proveedor.*/
INSERT INTO tienda.proveedores (nombre, telefono) 
VALUES ('Proveedor Mayorista', '3101234567');

/*Insertamos productos con su precio inicial, stock, categoría y proveedor.*/
INSERT INTO tienda.productos (nombre, precio, stock, id_categoria, id_proveedor)
VALUES
    ('Leche', 4000, 50, 1, 1),
    ('Pan', 1000, 30, 2, 1),
    ('Arroz', 3000, 100, 3, 1);

/*Insertamos dos clientes: uno que comprará (Juan Pérez) y otro sin compras.*/
INSERT INTO tienda.clientes (nombre, telefono) 
VALUES ('Juan Pérez', '3117654321'), ('Cliente Sin Compras', '3209876543');


/*ACTUALIZACIONES SEGÚN LA ACTIVIDAD*/


/*1. Subimos el precio de TODOS los productos en un 10%.
Ejemplo: Leche 4000 → 4400, Pan 1000 → 1100, Arroz 3000 → 3300.*/
UPDATE tienda.productos
SET precio = precio * 1.10;

/*2. Subimos el precio del arroz en 4000 pesos más.
Ejemplo: Arroz 3300 → 7300.*/
UPDATE tienda.productos
SET precio = precio + 4000
WHERE nombre ILIKE 'Arroz';

/*3. Aumentamos el stock del pan en 10 unidades.
Ejemplo: Pan tenía 30, ahora queda en 40.*/
UPDATE tienda.productos
SET stock = stock + 10
WHERE nombre ILIKE 'Pan';

/*4. Cambiamos el teléfono del proveedor mayorista.*/
UPDATE tienda.proveedores
SET telefono = '3100000000'
WHERE nombre ILIKE 'Proveedor Mayorista';

/*5. Corregimos el nombre del producto Pan → Pan Blanco.*/
UPDATE tienda.productos
SET nombre = 'Pan Blanco'
WHERE nombre ILIKE 'Pan';


/*REGISTRAR UNA VENTA*/


/*6. Registramos una venta para el cliente Juan Pérez (id_cliente=1).
La función RETURNING devuelve el id_venta generado automáticamente.*/
INSERT INTO tienda.ventas (id_cliente) 
VALUES (1)
RETURNING id_venta;

/*Supongamos que el id_venta devuelto fue 1.*/

/*7. Insertamos el detalle de la venta:
Juan Pérez compró 2 Leches (id_producto=1) y 1 Arroz (id_producto=3).*/
INSERT INTO tienda.detalle_ventas (id_venta, id_producto, cantidad, precio_unitario)
VALUES
    (1, 1, 2, (SELECT precio FROM tienda.productos WHERE id_producto=1)), -- Leche
    (1, 3, 1, (SELECT precio FROM tienda.productos WHERE id_producto=3)); -- Arroz

/*8. Agregamos otra línea al detalle: 5 Panes (Pan Blanco).*/
INSERT INTO tienda.detalle_ventas (id_venta, id_producto, cantidad, precio_unitario)
VALUES
    (1, 2, 5, (SELECT precio FROM tienda.productos WHERE id_producto=2));


/*PROBAR BORRADOS*/


/*9. Intentamos eliminar un cliente que SÍ tiene ventas (Juan Pérez).
Esto dará error porque ventas.id_cliente depende de clientes.id_cliente.*/
DELETE FROM tienda.clientes WHERE id_cliente = 1;

-- 10. Eliminamos un cliente que NO tiene ventas (Cliente Sin Compras).
-- Este sí se elimina sin problema.
DELETE FROM tienda.clientes WHERE id_cliente = 2;


/*CONSULTAS DE VERIFICACIÓN*/


/*Ver todos los productos con precios y stock actualizados.*/
SELECT * FROM tienda.productos;

/*Ver clientes restantes en la base de datos.*/
SELECT * FROM tienda.clientes;

/*Ver las ventas con sus detalles (cliente, producto, cantidad, precio).*/
SELECT v.id_venta, v.fecha, c.nombre AS cliente,
       d.id_producto, p.nombre AS producto, d.cantidad, d.precio_unitario
FROM tienda.ventas v
JOIN tienda.clientes c ON v.id_cliente = c.id_cliente
JOIN tienda.detalle_ventas d ON v.id_venta = d.id_venta
JOIN tienda.productos p ON d.id_producto = p.id_producto
ORDER BY v.id_venta, d.id_detalle;
