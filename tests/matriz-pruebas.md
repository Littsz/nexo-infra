# Matriz de pruebas (P01 a P10)

Resultados obtenidos en la VM `srv-nexo` con cliente Windows. Evidencia (capturas) en el informe técnico.

| ID | Requisito | Procedimiento | Resultado esperado | Resultado obtenido | Estado |
|---|---|---|---|---|---|
| P01 | Arranque y conectividad | Iniciar VM; `systemctl is-active`; `curl` desde Windows a 192.168.56.10 | Servicios activos; respuesta 200 | 9 servicios `active`; web 200 (HTTP, HTTPS, catálogo, contenedor) | Aprobada |
| P02 | Usuarios y permisos | `sudo -u ana/tecnico/marta` con `touch` y `ls` | Escritura propia; denegación a ajenos | `ana` y `tecnico` escriben donde corresponde; `marta` y `ana` reciben "Permission denied" en áreas ajenas | Aprobada |
| P03 | Samba | `smbclient` y `net use Z:` desde Windows | Archivo creado y listado con permisos de grupo | Archivo creado y listado desde Windows y Linux; `publico` rechaza escritura a `ana` | Aprobada |
| P04 | CUPS | `cupsdisable`, `lp`, `lpstat -o`, `cupsenable` | Trabajo en cola y luego PDF | PDF-2 encolado, procesado y archivado en `~/PDF` | Aprobada |
| P05 | MariaDB | SELECT con lectura; INSERT/DELETE/DROP restringidos; FK | Lectura OK; ERROR 1142 y 1452 | ERROR 1142 (INSERT, DELETE, DROP) y 1452 (llave foránea) | Aprobada |
| P06 | Apache | `curl -H "Host: nexocomercial.test"`; HTTPS con `-k` | 200 y catálogo con datos | 200; 7 pedidos; certificado CN correcto | Aprobada |
| P07 | Firewall | Puerto 8000 con UFW desactivado y activo | Abierto sin UFW; bloqueado con UFW | 200 sin UFW; bloqueo con UFW y `[UFW BLOCK]` | Aprobada |
| P08 | Respaldo | Respaldo, `sha256sum -c`, borrado y restauración | sha256 OK; filas recuperadas | OK en ambos archivos; 12→9→12 en 1.35 s | Aprobada |
| P09 | Contenedor | `docker run -p`, stop/start/restart, volumen | 200 en el puerto; dato persiste | 8081 responde; el dato persistió tras eliminar y recrear el contenedor | Aprobada |
| P10 | Integración | Windows: `net use`, `dir`, catálogo, `/portal-interno/` | Todo responde desde el cliente | Recurso Samba, catálogo con datos y portal del contenedor (200 por 192.168.56.10; 403 desde NAT) | Aprobada |
