import { useCallback, useEffect, useState } from "react";
import { Link } from "react-router-dom";
import { apiRequest } from "../api/client";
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
  const [error, setError] = useState<string | null>(null);
  const [notice, setNotice] = useState<string | null>(null);
  const [busy, setBusy] = useState(false);

  const load = useCallback(async () => {
    setError(null);
    try {
      const [overview, visits, team] = await Promise.all([
        apiRequest<Overview>("/admin/overview"),
        apiRequest<AdminAppointment[]>("/admin/appointments"),
        apiRequest<Employee[]>("/admin/employees"),
      ]);
      setSummary(overview);
      setAppointments(visits);
      setEmployees(team);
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

  async function createEmployee(event: React.FormEvent<HTMLFormElement>) {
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
        <section className="booking-card">
          <h2>Crear cuenta de trabajadora</h2>
          <form className="booking-form" onSubmit={createEmployee}>
            <label>Nombre<input name="nombre" required minLength={2} /></label>
            <label>Especialidad<input name="especialidad" required minLength={2} /></label>
            <label>Correo<input name="email" type="email" required /></label>
            <label>Contraseña temporal<input name="password" type="password" minLength={10} required /></label>
            <button className="button" disabled={busy}>Crear cuenta</button>
          </form>
          <h3>Equipo</h3>
          {employees.map((employee) => <p key={employee.id}>{employee.nombre} · {employee.especialidad}</p>)}
        </section>
      </div>
    </section>
  );
}

function AccessMessage({ message = "Inicia sesión con tu cuenta para continuar." }: { message?: string }) {
  return <section className="message"><h1>Acceso restringido</h1><p>{message}</p><Link className="button" to="/login">Iniciar sesión</Link></section>;
}
