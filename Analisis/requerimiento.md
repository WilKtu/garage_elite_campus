# Solicitud del cliente

Se necesita desarrollar un sistema para gestionar los clientes de un taller mecánico, los vehículos registrados y las citas de servicio.

El sistema debe permitir:

* Registrar clientes.
* Registrar los vehículos pertenecientes a cada cliente.
* Programar citas de servicio para los vehículos.
* Asignar un mecánico responsable de cada servicio.
* Registrar el tipo de servicio solicitado.
* Establecer un precio estimado para el servicio.
* Definir la fecha y hora programadas de la cita.
* Controlar el estado de cada cita.

Además, el sistema debe permitir realizar las siguientes operaciones:

* Crear nuevas citas de servicio.
* Consultar las citas registradas.
* Actualizar la información de una cita existente.
* Cancelar una cita sin eliminar el historial, con el fin de conservar la información para futuras consultas.

---

# Entidades detectadas

## Clientes

Almacena la información de cada cliente del taller.

**Datos principales:**

* Nombre completo
* Teléfono
* Correo electrónico
* Estado (Activo/Inactivo)

---

## Vehículos

Registra los vehículos pertenecientes a cada cliente que ingresan al taller para mantenimiento o reparación.

**Datos principales:**

* Cliente propietario
* Tipo de vehículo
* Marca
* Modelo
* Año
* Placa

---

## Servicios

Contiene el catálogo de servicios que ofrece el taller.

**Datos principales:**

* Nombre del servicio
* Categoría del servicio
* Descripción
* Precio base
* Tiempo estimado de realización

---

## Mecánicos

Almacena la información de los mecánicos encargados de realizar los servicios.

**Datos principales:**

* Nombre
* Teléfono
* Especialidad
* Estado (Disponible/No disponible)

---

## Citas de Servicio

Representa cada reserva realizada por un cliente para atender un vehículo.

Cada cita debe registrar:

* Cliente
* Vehículo
* Servicio solicitado
* Mecánico asignado
* Precio estimado
* Fecha y hora programadas
* Estado de la cita

**Estados sugeridos:**

* Programada
* En proceso
* Finalizada
* Cancelada

> **Importante:** Cuando una cita sea cancelada, únicamente debe cambiar su estado a **Cancelada**. No debe eliminarse del sistema, ya que forma parte del historial de servicios del taller.
