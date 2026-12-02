import { useEffect, useState } from "react";
import { fetchProducts, type Product } from "../api/products";
import { fetchServices, type Service } from "../api/services";
import { useCart } from "../cart/CartContext";

export function formatPrice(value: number): string {
  return new Intl.NumberFormat("es-CO", {
    style: "currency",
    currency: "COP",
    maximumFractionDigits: 0,
  }).format(value);
}

function useCatalog<T>(load: (signal: AbortSignal) => Promise<T[]>) {
  const [items, setItems] = useState<T[]>([]);
  const [error, setError] = useState<string | null>(null);
  const [loading, setLoading] = useState(true);

  useEffect(() => {
    const controller = new AbortController();
    load(controller.signal)
      .then(setItems)
      .catch((cause: unknown) => {
        if (!controller.signal.aborted) {
          setError(cause instanceof Error ? cause.message : "Error inesperado.");
        }
      })
      .finally(() => {
        if (!controller.signal.aborted) setLoading(false);
      });
    return () => controller.abort();
  }, [load]);

  return { items, error, loading };
}

export function ServicesGrid({
  onBook,
  limit,
}: {
  onBook: (service: Service) => void;
  limit?: number;
}) {
  const { items, error, loading } = useCatalog<Service>(fetchServices);
  const services = limit ? items.slice(0, limit) : items;

  if (loading) return <p role="status">Cargando servicios…</p>;
  if (error) return <p className="error" role="alert">{error}</p>;
  if (services.length === 0) return <p>No hay servicios disponibles por ahora.</p>;

  return (
    <div className="service-grid">
      {services.map((service) => (
        <article className="service-card" key={service.id}>
          <p className="eyebrow">{service.categoria ?? "Bienestar"}</p>
          <h3>{service.nombre}</h3>
          {service.descripcion && <p>{service.descripcion}</p>}
          <div className="service-meta">
            <strong>{formatPrice(service.precio)}</strong>
            <span>{service.duracion_minutos} min</span>
          </div>
          <button className="button button-outline" onClick={() => onBook(service)}>
            Agendar
          </button>
        </article>
      ))}
    </div>
  );
}

export function ProductsGrid({ limit }: { limit?: number }) {
  const { items, error, loading } = useCatalog<Product>(fetchProducts);
  const { add } = useCart();
  const products = limit ? items.slice(0, limit) : items;

  if (loading) return <p role="status">Cargando productos…</p>;
  if (error) return <p className="error" role="alert">{error}</p>;
  if (products.length === 0) return <p>No hay productos disponibles por ahora.</p>;

  return (
    <div className="product-grid">
      {products.map((product) => (
        <article className="product-card" key={product.id}>
          {product.imagen && <img src={product.imagen} alt="" loading="lazy" />}
          <p className="eyebrow">{product.categoria ?? "Cuidado personal"}</p>
          <h3>{product.nombre}</h3>
          <p>{[product.marca, product.presentacion].filter(Boolean).join(" · ")}</p>
          <div className="service-meta">
            <strong>{formatPrice(product.precio)}</strong>
            <span>{product.stock} disponibles</span>
          </div>
          <button className="button" onClick={() => add(product)}>
            Añadir al carrito
          </button>
        </article>
      ))}
    </div>
  );
}
