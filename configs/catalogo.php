<?php
$c = parse_ini_file('/etc/nexo/db.ini');
mysqli_report(MYSQLI_REPORT_OFF);
$db = @new mysqli($c['host'], $c['user'], $c['pass'], $c['db']);
?>
<!doctype html>
<html lang="es"><head><meta charset="utf-8"><title>Catálogo NexoComercial</title>
<style>body{font-family:Arial,sans-serif;margin:2rem}table{border-collapse:collapse}td,th{border:1px solid #888;padding:.4rem .8rem}th{background:#dde6f3}</style></head>
<body>
<h1>Catálogo de productos</h1>
<?php
if ($db->connect_errno) {
    http_response_code(500);
    echo '<p>Error de conexión con la base de datos.</p>';
} else {
    $r = $db->query('SELECT sku, nombre, precio, stock FROM productos ORDER BY nombre');
    echo '<table><tr><th>SKU</th><th>Producto</th><th>Precio</th><th>Stock</th></tr>';
    while ($f = $r->fetch_assoc()) {
        printf('<tr><td>%s</td><td>%s</td><td>$%s</td><td>%d</td></tr>',
            htmlspecialchars($f['sku']), htmlspecialchars($f['nombre']),
            number_format($f['precio'], 2), $f['stock']);
    }
    echo '</table>';
    $t = $db->query('SELECT COUNT(*) AS n FROM pedidos')->fetch_assoc();
    echo '<p>Pedidos registrados: ' . (int)$t['n'] . '</p>';
}
?>
<p>Consulta realizada con el usuario de solo lectura.</p>
</body></html>
