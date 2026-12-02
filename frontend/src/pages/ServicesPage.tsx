import { useState } from "react";
import type { Service } from "../api/services";
import { ServicesGrid } from "../components/CatalogGrid";
import BookingPage from "./BookingPage";

export default function ServicesPage() {
  const [selectedService, setSelectedService] = useState<Service | null>(null);

  return (
    <section className="content">
      <p className="eyebrow">Nuestros servicios</p>
      <h1>Encuentra tu momento de cuidado</h1>
      <ServicesGrid onBook={setSelectedService} />
      {selectedService && (
        <BookingPage
          initialService={selectedService}
          onClose={() => setSelectedService(null)}
        />
      )}
    </section>
  );
}
