import { useCallback, useEffect, useState, type FormEvent } from "react";
import { Link } from "react-router-dom";
import { apiRequest } from "../api/client";
import type { Product } from "../api/products";
import type { Service } from "../api/services";
import { useAuth } from "../auth/AuthContext";

interface Overview {
  servicios: number;
  productos: number;
  empleados: number;
  citas_pendientes: number;
  pedidos_pendientes: number;
}

interface AdminAppointment {
  id: number;
  servicio_nombre: string;
  cliente_nombre: string;
  cliente_telefono: string;
  fecha: string;
  hora: string;
  estado: string;
  empleado_id: number | null;
}

interface Employee {
  id: number;
  nombre: string;
  especialidad: string;
  activo: boolean;
}

export default function AdminPage() {
  const { user } = useAuth();
  const [summary, setSummary] = useState<Overview | null>(null);
  const [appointments, setAppointments] = useState<AdminAppointment[]>([]);
  const [employees, setEmployees] = useState<Employee[]>([]);
  const [services, setServices] = useState<Service[]>([]);
  const [products, setProducts] = useState<Product[]>([]);
  const [error, setError] = useState<string | null>(null);
  const [notice, setNotice] = useState<string | null>(null);
  const [busy, setBusy] = useState(false);

  const load = useCallback(async () => {
    setError(null);
    try {
      const [overview, visits, team, catalogServices, catalogProducts] = await Promise.all([
        apiRequest<Overview>("/admin/overview"),
        apiRequest<AdminAppointment[]>("/admin/appointments"),
        apiRequest<Employee[]>("/admin/employees"),
        apiRequest<Service[]>("/admin/services"),
        apiRequest<Product[]>("/admin/products"),
      ]);
      setSummary(overview);
      setAppointments(visits);
      setEmployees(team);
      setServices(catalogServices);
      setProducts(catalogProducts);
    } catch (cause) {
      setError(cause instanceof Error ? cause.message : "No se pudo cargar el panel.");
    }
  }, []);

  useEffect(() => {
    if (user?.rol === "admin" || user?.rol === "administrador") void load();
  }, [user, load]);

  if (!user) return <AccessMessage />;
  if (user.rol !== "admin" && user.rol !== "administrador") return <AccessMessage message="Esta cuenta no tiene acceso de administración." />;

  async function updateAppointment(
    appointment: AdminAppointment,
    status: string,
    employeeId?: number | null,
  ) {
    setBusy(true);
    setError(null);
    try {
      await apiRequest(`/admin/appointments/${appointment.id}`, {
        method: "PATCH",
        body: JSON.stringify({
          estado: status,
          ...(employeeId !== undefined ? { empleado_id: employeeId } : {}),
        }),
      });
      setNotice(`Cita #${appointment.id} actualizada.`);
      await load();
    } catch (cause) {
      setError(cause instanceof Error ? cause.message : "No se pudo actualizar la cita.");
    } finally {
      setBusy(false);
    }
  }

  async function createEmployee(event: FormEvent<HTMLFormElement>) {
    event.preventDefault();
    setBusy(true);
    setError(null);
    const form = event.currentTarget;
    const data = new FormData(form);
    try {
      await apiRequest("/admin/employees", {
        method: "POST",
        body: JSON.stringify({
          nombre: data.get("nombre"),
          especialidad: data.get("especialidad"),
          email: data.get("email"),
          password: data.get("password"),
        }),
      });
      form.reset();
      setNotice("Cuenta de trabajadora creada.");
      await load();
    } catch (cause) {
      setError(cause instanceof Error ? cause.message : "No se pudo crear la cuenta.");
    } finally {
      setBusy(false);
    }
  }

  async function saveCatalog(
    event: FormEvent<HTMLFormElement>,
    endpoint: string,
    method: "POST" | "PATCH",
  ) {
    event.preventDefault();
    setBusy(true);
    setError(null);
    const form = event.currentTarget;
    const raw = Object.fromEntries(new FormData(form).entries());
    const payload = Object.fromEntries(
      Object.entries(raw).map(([key, value]) => [
        key,
        ["precio", "duracion_minutos", "stock"].includes(key) ? Number(value) : value,
      ]),
    );
    try {
      await apiRequest(endpoint, { method, body: JSON.stringify(payload) });
      if (method === "POST") form.reset();
      setNotice(method === "POST" ? "Elemento creado." : "Cambios guardados.");
      await load();
    } catch (cause) {
      setError(cause instanceof Error ? cause.message : "No se pudo guardar el catálogo.");
    } finally {
      setBusy(false);
    }
  }

  async function archiveCatalog(endpoint: string, label: string) {
    if (!window.confirm(`¿Archivar ${label}?`)) return;
    setBusy(true);
    setError(null);
    try {
      await apiRequest(endpoint, { method: "DELETE" });
      setNotice(`${label} archivado.`);
      await load();
    } catch (cause) {
      setError(cause instanceof Error ? cause.message : "No se pudo archivar el elemento.");
    } finally {
      setBusy(false);
    }
  }

  async function restoreCatalog(endpoint: string, label: string) {
    setBusy(true);
    setError(null);
    try {
      await apiRequest(endpoint, {
        method: "PATCH",
        body: JSON.stringify({ activo: true }),
      });
      setNotice(`${label} restaurado.`);
      await load();
    } catch (cause) {
      setError(cause instanceof Error ? cause.message : "No se pudo restaurar el elemento.");
    } finally {
      setBusy(false);
    }
  }

  return (
    <section className="content dashboard">
      <div className="section-heading">
        <div><p className="eyebrow">Administración</p><h1>Hola, {user.nombre}</h1></div>
        <Link to="/">Volver a la tienda</Link>
      </div>
      {error && <p className="error" role="alert">{error}</p>}
      {notice && <p className="success" role="status">{notice}</p>}
      {summary && (
        <div className="stat-grid">
          {Object.entries({
            "Servicios": summary.servicios,
            "Productos": summary.productos,
            "Equipo": summary.empleados,
            "Citas pendientes": summary.citas_pendientes,
            "Pedidos por pagar": summary.pedidos_pendientes,
          }).map(([label, value]) => <article className="stat-card" key={label}><span>{label}</span><strong>{value}</strong></article>)}
        </div>
      )}
      <div className="admin-columns">
        <section>
          <h2>Citas</h2>
          {appointments.length === 0 ? <p>No hay citas registradas.</p> : (
            <div className="table-scroll"><table className="data-table">
              <thead><tr><th>Fecha</th><th>Clienta</th><th>Servicio</th><th>Estado</th><th>Acción</th></tr></thead>
              <tbody>{appointments.map((appointment) => (
                <tr key={appointment.id}>
                  <td>{appointment.fecha} {appointment.hora.slice(0, 5)}</td>
                  <td>{appointment.cliente_nombre}<small>{appointment.cliente_telefono}</small></td>
                  <td>{appointment.servicio_nombre}</td>
                  <td>
                    <select disabled={busy} aria-label={`Estado cita ${appointment.id}`} value={appointment.estado} onChange={(event) => void updateAppointment(appointment, event.target.value)}>
                      {["Pendiente", "Confirmada", "En curso", "Completada", "Cancelada"].map((state) => <option key={state}>{state}</option>)}
                    </select>
                    <select disabled={busy} aria-label={`Asignar cita ${appointment.id}`} value={appointment.empleado_id ?? ""} onChange={(event) => void updateAppointment(appointment, appointment.estado, event.target.value ? Number(event.target.value) : null)}>
                      <option value="">Sin asignar</option>
                      {employees.filter((employee) => employee.activo).map((employee) => <option value={employee.id} key={employee.id}>{employee.nombre}</option>)}
                    </select>
                  </td>
                </tr>
              ))}</tbody>
            </table></div>
          )}
        </section>
      </div>
      <div className="admin-columns catalog-columns">
        <section className="booking-card">
          <h2>Servicios</h2>
          <form className="booking-form catalog-create" onSubmit={(event) => void saveCatalog(event, "/admin/services", "POST")}>
            <label>Nombre<input name="nombre" required minLength={2} /></label>
            <label>Categoría<input name="categoria" /></label>
            <label>Descripción<input name="descripcion" /></label>
            <label>Precio<input name="precio" type="number" min="0" required /></label>
            <label>Duración (min)<input name="duracion_minutos" type="number" min="1" max="720" required /></label>
            <button className="button" disabled={busy}>Agregar servicio</button>
          </form>
          {services.map((service) => (
            <form className={`catalog-row${service.activo ? "" : " archived-row"}`} key={service.id} onSubmit={(event) => void saveCatalog(event, `/admin/services/${service.id}`, "PATCH")}>
              <input aria-label="Nombre del servicio" name="nombre" defaultValue={service.nombre} required />
              <input aria-label="Precio del servicio" name="precio" type="number" min="0" defaultValue={service.precio} required />
              <input aria-label="Duración del servicio" name="duracion_minutos" type="number" min="1" max="720" defaultValue={service.duracion_minutos} required />
              {!service.activo && <span>Archivado</span>}
              <button className="text-button" disabled={busy}>Guardar</button>
              {service.activo
                ? <button className="text-button" type="button" disabled={busy} onClick={() => void archiveCatalog(`/admin/services/${service.id}`, service.nombre)}>Archivar</button>
                : <button className="text-button" type="button" disabled={busy} onClick={() => void restoreCatalog(`/admin/services/${service.id}`, service.nombre)}>Restaurar</button>}
            </form>
          ))}
        </section>
        <section className="booking-card">
          <h2>Productos</h2>
          <form className="booking-form catalog-create" onSubmit={(event) => void saveCatalog(event, "/admin/products", "POST")}>
            <label>Nombre<input name="nombre" required minLength={2} /></label>
            <label>Marca<input name="marca" /></label>
            <label>Categoría<input name="categoria" /></label>
            <label>Presentación<input name="presentacion" /></label>
            <label>Imagen<input name="imagen" placeholder="/img/Productos/imagen.png" /></label>
            <label>Precio<input name="precio" type="number" min="0" required /></label>
            <label>Existencias<input name="stock" type="number" min="0" required /></label>
            <button className="button" disabled={busy}>Agregar producto</button>
          </form>
          {products.map((product) => (
            <form className={`catalog-row${product.activo ? "" : " archived-row"}`} key={product.id} onSubmit={(event) => void saveCatalog(event, `/admin/products/${product.id}`, "PATCH")}>
              <input aria-label="Nombre del producto" name="nombre" defaultValue={product.nombre} required />
              <input aria-label="Precio del producto" name="precio" type="number" min="0" defaultValue={product.precio} required />
              <input aria-label="Existencias del producto" name="stock" type="number" min="0" defaultValue={product.stock} required />
              {!product.activo && <span>Archivado</span>}
              <button className="text-button" disabled={busy}>Guardar</button>
              {product.activo
                ? <button className="text-button" type="button" disabled={busy} onClick={() => void archiveCatalog(`/admin/products/${product.id}`, product.nombre)}>Archivar</button>
                : <button className="text-button" type="button" disabled={busy} onClick={() => void restoreCatalog(`/admin/products/${product.id}`, product.nombre)}>Restaurar</button>}
            </form>
          ))}
        </section>
      </div>
      <section className="booking-card employee-management">
        <h2>Equipo</h2>
        <form className="employee-create" onSubmit={createEmployee}>
          <label>Nombre<input name="nombre" required minLength={2} /></label>
          <label>Especialidad<input name="especialidad" required minLength={2} /></label>
          <label>Correo<input name="email" type="email" required /></label>
          <label>Contraseña temporal<input name="password" type="password" minLength={10} required /></label>
          <button className="button" disabled={busy}>Crear cuenta de trabajadora</button>
        </form>
        <div className="employee-list">{employees.map((employee) => <p key={employee.id}>{employee.nombre} · {employee.especialidad}</p>)}</div>
      </section>
    </section>
  );
}

function AccessMessage({ message = "Inicia sesión con tu cuenta para continuar." }: { message?: string }) {
  return <section className="message"><h1>Acceso restringido</h1><p>{message}</p><Link className="button" to="/login">Iniciar sesión</Link></section>;
}
