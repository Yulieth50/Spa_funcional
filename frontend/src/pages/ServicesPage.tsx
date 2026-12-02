import { useEffect, useState } from "react";
import { fetchServices, type Service } from "../api/services";

function formatPrice(value: number): string {
  return new Intl.NumberFormat("es-CO", {
    style: "currency",
    currency: "COP",
    maximumFractionDigits: 0,
  }).format(value);
}

export default function ServicesPage() {
  const [services, setServices] = useState<Service[]>([]);
  const [error, setError] = useState<string | null>(null);
  const [loading, setLoading] = useState(true);

  useEffect(() => {
    const controller = new AbortController();
    fetchServices(controller.signal)
      .then(setServices)
      .catch((cause: unknown) => {
        if (!controller.signal.aborted) {
          setError(cause instanceof Error ? cause.message : "Error inesperado.");
        }
      })
      .finally(() => {
        if (!controller.signal.aborted) setLoading(false);
      });
    return () => controller.abort();
  }, []);

  return (
    <section className="content">
      <p className="eyebrow">Nuestros servicios</p>
      <h1>Encuentra tu momento de cuidado</h1>
      {loading && <p role="status">Cargando servicios…</p>}
      {error && <p className="error" role="alert">{error}</p>}
      {!loading && !error && services.length === 0 && (
        <p>Aún no hay servicios publicados.</p>
      )}
      <div className="service-grid">
        {services.map((service) => (
          <article className="service-card" key={service.id}>
            {service.categoria && <p className="eyebrow">{service.categoria}</p>}
            <h2>{service.nombre}</h2>
            {service.descripcion && <p>{service.descripcion}</p>}
            <div className="service-meta">
              <strong>{formatPrice(service.precio)}</strong>
              <span>{service.duracion_minutos} min</span>
            </div>
          </article>
        ))}
      </div>
    </section>
  );
}
