import { useState } from "react";
import { Link } from "react-router-dom";
import type { Service } from "../api/services";
import { ProductsGrid, ServicesGrid } from "../components/CatalogGrid";
import BookingPage from "./BookingPage";

export default function HomePage() {
  const [selectedService, setSelectedService] = useState<Service | null>(null);

  return (
    <>
      <section className="hero">
        <p className="eyebrow">Spa Lili Stilo · Belleza y bienestar</p>
        <h1>El espacio donde te transformas.</h1>
        <p>Regálate un momento para ti. Agenda tus servicios y encuentra tus productos favoritos.</p>
        <a className="button" href="#servicios">Descubrir servicios</a>
      </section>
      <section className="content" id="servicios">
        <div className="section-heading">
          <div><p className="eyebrow">Cuidado personalizado</p><h2>Nuestros servicios</h2></div>
          <Link to="/servicios">Ver todos</Link>
        </div>
        <ServicesGrid onBook={setSelectedService} limit={3} />
      </section>
      <section className="content soft-section" id="productos">
        <div className="section-heading">
          <div><p className="eyebrow">Cuídate también en casa</p><h2>Tienda de belleza</h2></div>
          <Link to="/tienda">Ver tienda</Link>
        </div>
        <ProductsGrid limit={4} />
      </section>
      {selectedService && (
        <BookingPage
          initialService={selectedService}
          onClose={() => setSelectedService(null)}
        />
      )}
      <section className="contact-banner">
        <p className="eyebrow">Tu momento empieza aquí</p>
        <h2>Estamos listas para recibirte.</h2>
        <Link className="button" to="/reservas">Agendar cita</Link>
      </section>
    </>
  );
}
