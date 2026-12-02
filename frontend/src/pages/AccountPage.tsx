import { useCallback, useEffect, useState } from "react";
import { Link } from "react-router-dom";
import { apiRequest } from "../api/client";
import { useAuth } from "../auth/AuthContext";

interface Appointment {
  id: number;
  servicio_nombre: string;
  fecha: string;
  hora: string;
  estado: string;
}

export default function AccountPage() {
  const { user } = useAuth();
  const [appointments, setAppointments] = useState<Appointment[]>([]);
  const [error, setError] = useState<string | null>(null);

  const load = useCallback(async () => {
    try {
      setAppointments(await apiRequest<Appointment[]>("/account/appointments"));
    } catch (cause) {
      setError(cause instanceof Error ? cause.message : "No se pudieron cargar tus citas.");
    }
  }, []);

  useEffect(() => {
    if (user?.rol === "cliente" || user?.rol === "clienta") void load();
  }, [user, load]);

  if (!user) return <section className="message"><h1>Mi cuenta</h1><p>Inicia sesión para consultar tus citas.</p><Link className="button" to="/login">Iniciar sesión</Link></section>;
  if (user.rol !== "cliente" && user.rol !== "clienta") return <section className="message"><h1>Esta sección es para clientas</h1><Link to="/admin">Abrir mi panel</Link></section>;

  return (
    <section className="content dashboard">
      <p className="eyebrow">Mi cuenta</p>
      <h1>Hola, {user.nombre}</h1>
      <p>{user.email}</p>
      {error && <p className="error" role="alert">{error}</p>}
      <h2>Mis citas</h2>
      {appointments.length === 0 ? <p>Aún no tienes citas. <Link to="/reservas">Agenda la primera</Link>.</p> : (
        <div className="staff-grid">{appointments.map((appointment) => (
          <article className="service-card" key={appointment.id}>
            <p className="eyebrow">{appointment.estado}</p>
            <h3>{appointment.servicio_nombre}</h3>
            <p>{appointment.fecha} · {appointment.hora.slice(0, 5)}</p>
          </article>
        ))}</div>
      )}
    </section>
  );
}
