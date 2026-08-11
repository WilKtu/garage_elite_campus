# Garage Elite Campus — CRUD con procedimientos almacenados

Resolución del ejercicio de clase "MySQL CRUD con procedimientos almacenados" (Campuslands, 07 de agosto de
2026), aplicado al caso de un taller de motos de alto cilindraje, autos de lujo e hiperdeportivos.

## Cómo ejecutar la solución

Ejecutar en este orden, desde el cliente de MySQL (por ejemplo `mysql -u root -p`):

```bash
mysql -u root -p < ddl/schema.sql
mysql -u root -p < dml/inserts.sql
mysql -u root -p < procedures/crud_citas.sql
mysql -u root -p < dql/consultas.sql
```

O bien, dentro de una sesión interactiva de MySQL:

```sql
SOURCE ddl/schema.sql;
SOURCE dml/inserts.sql;
SOURCE procedures/crud_citas.sql;
SOURCE dql/consultas.sql;
```

Las pruebas con `CALL` descritas en `evidencias/resultados.md` se ejecutan después de cargar los
procedimientos.

## Estructura de la entrega

```
analisis/requerimiento.md   -> entidades, relaciones, reglas y supuestos
ddl/schema.sql               -> base de datos, tablas, llaves y restricciones
dml/inserts.sql               -> datos de prueba (5 clientes, 7 vehiculos, 4 mecanicos, 5 servicios, 10 citas)
procedures/crud_citas.sql     -> procedimientos almacenados del CRUD
dql/consultas.sql             -> 5 consultas de reporte obligatorias
evidencias/resultados.md      -> CALL de prueba, resultados esperados y casos de error
```

## Decisiones de diseño

- **Motor InnoDB** en todas las tablas para soportar `FOREIGN KEY` y transacciones.
- **`citas_servicio` como tabla transaccional central**: conecta vehículo, servicio y mecánico, y ya
  tiene atributos propios (fecha, estado, precio, notas), por lo que no se necesitó una tabla puente
  adicional para resolver relaciones muchos-a-muchos.
- **Cancelación como borrado lógico**: `sp_cancelar_cita_servicio` nunca usa `DELETE`; solo cambia
  `estado` a `cancelada` y registra el motivo en `notas`, preservando el historial pedido por el cliente.
- **Borrado físico controlado**: `sp_eliminar_cita_borrador` solo permite eliminar citas en estado
  `pendiente`, porque son las únicas que no representan trabajo realizado o comprometido con el cliente.
  Cualquier cita `en_proceso`, `completada` o `cancelada` es historial y no se puede borrar.
- **Validaciones con `SIGNAL SQLSTATE '45000'`** en los cuatro procedimientos de escritura: existencia de
  vehículo/servicio/mecánico, mecánico activo, precio no negativo, fecha no nula y estados permitidos.
- **Transacciones explícitas** (`START TRANSACTION` / `COMMIT`) junto con un `EXIT HANDLER FOR
  SQLEXCEPTION` que hace `ROLLBACK` y relanza el error (`RESIGNAL`), para que ninguna operación quede a
  medias si una validación falla a mitad de camino.
- Se agregó un mecánico inactivo (`Santiago Peña`) a propósito en los datos de prueba, para poder probar
  la validación de "mecánico activo" sin tener que modificar datos manualmente antes de la prueba.
- Se agregaron `CHECK` para `estado`, `tipo` de vehículo y valores numéricos, como capa adicional de
  integridad a nivel de base de datos (además de las validaciones de negocio en los procedimientos).

## Notas para el Pull Request

Este contenido corresponde únicamente a la carpeta de resolución personal
`intermedio/ejercicio-clase-crud-procedimientos/resoluciones/will-ktu/`. El Pull Request debe apuntar a
`dev`, nunca a `main`, y no debe incluir archivos fuera de esta carpeta.

```bash
git status
git add intermedio/ejercicio-clase-crud-procedimientos/resoluciones/will-ktu
git commit -m "feat(mysql): resolver crud con procedimientos"
git push -u origin alumno/will-ktu/crud-procedimientos-mysql
```