import { useEffect, useState, type FormEvent } from "react";
import { createAppointment } from "../api/appointments";
import { fetchServices, type Service } from "../api/services";
import { formatPrice } from "../components/CatalogGrid";

interface BookingPageProps {
  initialService?: Service | null;
  onClose?: () => void;
}

function localDateString(date: Date): string {
  const year = date.getFullYear();
  const month = String(date.getMonth() + 1).padStart(2, "0");
  const day = String(date.getDate()).padStart(2, "0");
  return `${year}-${month}-${day}`;
}

export default function BookingPage({ initialService, onClose }: BookingPageProps) {
  const isDialog = Boolean(onClose);
  const [services, setServices] = useState<Service[]>([]);
  const [serviceId, setServiceId] = useState(initialService?.id.toString() ?? "");
  const [error, setError] = useState<string | null>(null);
  const [success, setSuccess] = useState<string | null>(null);
  const [saving, setSaving] = useState(false);

  useEffect(() => {
    if (initialService) setServiceId(initialService.id.toString());
  }, [initialService]);

  useEffect(() => {
    if (onClose && !initialService) return;
    const controller = new AbortController();
    fetchServices(controller.signal)
      .then(setServices)
      .catch((cause: unknown) => {
        if (!controller.signal.aborted) {
          setError(cause instanceof Error ? cause.message : "No se pudieron cargar los servicios.");
        }
      });
    return () => controller.abort();
  }, [initialService, isDialog]);

  const selected = services.find((service) => service.id.toString() === serviceId);

  async function submit(event: FormEvent<HTMLFormElement>) {
    event.preventDefault();
    setError(null);
    setSuccess(null);
    setSaving(true);
    const formElement = event.currentTarget;
    const form = new FormData(formElement);
    try {
      const appointment = await createAppointment({
        servicio_id: Number(serviceId),
        cliente_nombre: String(form.get("nombre") ?? ""),
        cliente_email: String(form.get("email") ?? ""),
        cliente_telefono: String(form.get("telefono") ?? ""),
        fecha: String(form.get("fecha") ?? ""),
        hora: String(form.get("hora") ?? ""),
      });
      setSuccess(`Tu solicitud de cita quedó registrada con el número ${appointment.id}.`);
      formElement.reset();
    } catch (cause) {
      setError(cause instanceof Error ? cause.message : "No se pudo registrar la cita.");
    } finally {
      setSaving(false);
    }
  }

  const times = Array.from({ length: 19 }, (_, index) => {
    const minutes = 10 * 60 + 30 + index * 30;
    return `${String(Math.floor(minutes / 60)).padStart(2, "0")}:${String(minutes % 60).padStart(2, "0")}`;
  }).filter((time) => time <= "19:30");

  return (
    <section className={isDialog ? "booking-backdrop" : "content"}>
      <div className={isDialog ? "booking-dialog" : "booking-card"}>
        {isDialog && <button className="dialog-close" onClick={onClose} aria-label="Cerrar">×</button>}
        <p className="eyebrow">Reserva tu momento</p>
        <h2>Agenda una cita</h2>
        {selected && <p>{selected.nombre} · {formatPrice(selected.precio)}</p>}
        {error && <p className="error" role="alert">{error}</p>}
        {success && <p className="success" role="status">{success}</p>}
        <form className="booking-form" onSubmit={submit}>
          <label>Servicio
            <select required value={serviceId} onChange={(event) => setServiceId(event.target.value)}>
              <option value="">Selecciona un servicio</option>
              {services.map((service) => <option value={service.id} key={service.id}>{service.nombre}</option>)}
            </select>
          </label>
          <label>Nombre completo<input name="nombre" required minLength={2} maxLength={160} /></label>
          <label>Teléfono<input name="telefono" required minLength={7} maxLength={30} type="tel" /></label>
          <label>Correo electrónico<input name="email" type="email" /></label>
          <div className="form-row">
            <label>Fecha<input name="fecha" type="date" min={localDateString(new Date())} required /></label>
            <label>Hora<select name="hora" required defaultValue=""><option value="" disabled>Elige una hora</option>{times.map((time) => <option value={time} key={time}>{time}</option>)}</select></label>
          </div>
          <button className="button" type="submit" disabled={saving || services.length === 0}>
            {saving ? "Registrando…" : "Solicitar cita"}
          </button>
        </form>
      </div>
    </section>
  );
}
