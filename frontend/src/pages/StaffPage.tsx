import { useCallback, useEffect, useState } from "react";
import { Link } from "react-router-dom";
import { apiRequest } from "../api/client";
import { useAuth } from "../auth/AuthContext";

interface Appointment {
  id: number;
  servicio_nombre: string;
  cliente_nombre: string;
  cliente_telefono: string;
  fecha: string;
  hora: string;
  estado: string;
}

const STAFF_ROLES = new Set(["empleada", "trabajadora", "trabajador"]);

export default function StaffPage() {
  const { user } = useAuth();
  const [appointments, setAppointments] = useState<Appointment[]>([]);
  const [error, setError] = useState<string | null>(null);
  const [notice, setNotice] = useState<string | null>(null);
  const [busyId, setBusyId] = useState<number | null>(null);

  const load = useCallback(async () => {
    setError(null);
    try {
      setAppointments(await apiRequest<Appointment[]>("/staff/appointments"));
    } catch (cause) {
      setError(cause instanceof Error ? cause.message : "No se pudieron cargar tus citas.");
    }
  }, []);

  useEffect(() => {
    if (user && STAFF_ROLES.has(user.rol)) void load();
  }, [user, load]);

  if (!user || !STAFF_ROLES.has(user.rol)) {
    return <section className="message"><h1>Panel de trabajadora</h1><p>Inicia sesión con una cuenta de trabajadora para ver tus citas asignadas.</p><Link className="button" to="/login">Iniciar sesión</Link></section>;
  }

  async function setStatus(appointmentId: number, status: string) {
    setBusyId(appointmentId);
    setError(null);
    try {
      await apiRequest(`/staff/appointments/${appointmentId}`, {
        method: "PATCH",
        body: JSON.stringify({ estado: status }),
      });
      setNotice("Estado de cita actualizado.");
      await load();
    } catch (cause) {
      setError(cause instanceof Error ? cause.message : "No se pudo actualizar la cita.");
    } finally {
      setBusyId(null);
    }
  }

  return (
    <section className="content dashboard">
      <div className="section-heading">
        <div><p className="eyebrow">Panel de trabajadora</p><h1>Hola, {user.nombre}</h1></div>
        <Link to="/">Volver a la tienda</Link>
      </div>
      {error && <p className="error" role="alert">{error}</p>}
      {notice && <p className="success" role="status">{notice}</p>}
      <h2>Mis citas asignadas</h2>
      {appointments.length === 0 ? <p>No tienes citas asignadas por ahora.</p> : (
        <div className="staff-grid">
          {appointments.map((appointment) => (
            <article className="service-card" key={appointment.id}>
              <p className="eyebrow">{appointment.estado}</p>
              <h3>{appointment.servicio_nombre}</h3>
              <p>{appointment.fecha} · {appointment.hora.slice(0, 5)}</p>
              <p>{appointment.cliente_nombre} · {appointment.cliente_telefono}</p>
              <label>Estado
                <select disabled={busyId === appointment.id} value={appointment.estado} onChange={(event) => void setStatus(appointment.id, event.target.value)}>
                  {["Confirmada", "En curso", "Completada", "Cancelada"].map((state) => <option key={state}>{state}</option>)}
                </select>
              </label>
            </article>
          ))}
        </div>
      )}
    </section>
  );
}
