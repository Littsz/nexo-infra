USE nexo_db;
INSERT INTO clientes (nombre, correo, ciudad) VALUES
 ('Comercial Aguascalientes SA','compras@comagu.test','Aguascalientes'),
 ('Papeleria El Roble','contacto@elroble.test','Jesus Maria'),
 ('Tecno Hogar','ventas@tecnohogar.test','Leon'),
 ('Ferreteria Central','pedidos@ferrocentral.test','Zacatecas'),
 ('Distribuidora del Bajio','info@disbajio.test','Queretaro');
INSERT INTO productos (sku, nombre, precio, stock) VALUES
 ('LAP-001','Laptop 14 pulgadas',11500.00,15),
 ('MON-024','Monitor 24 pulgadas',2800.00,30),
 ('TEC-010','Teclado mecanico',950.00,50),
 ('MOU-005','Mouse inalambrico',320.00,80),
 ('IMP-200','Impresora laser',4200.00,10),
 ('ROU-100','Router WiFi 6',1450.00,25),
 ('DIS-512','Disco SSD 512 GB',1100.00,40),
 ('CAB-HDM','Cable HDMI 2 m',120.00,120);
INSERT INTO pedidos (cliente_id, fecha, estado) VALUES
 (1,'2026-11-03','pagado'),(2,'2026-11-05','enviado'),(3,'2026-11-10','pendiente'),
 (1,'2026-11-18','pagado'),(4,'2026-11-21','cancelado'),(5,'2026-11-25','enviado');
INSERT INTO detalle_pedido (pedido_id, producto_id, cantidad, precio_unit) VALUES
 (1,1,2,11500.00),(1,4,2,320.00),(2,3,5,950.00),(2,4,5,320.00),
 (3,2,3,2800.00),(3,8,6,120.00),(4,6,4,1450.00),(4,7,4,1100.00),
 (5,5,1,4200.00),(6,1,1,11500.00),(6,2,1,2800.00),(6,3,1,950.00);
