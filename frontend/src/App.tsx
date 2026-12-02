import { Link, Route, Routes } from "react-router-dom";
import ServicesPage from "./pages/ServicesPage";

function Layout() {
  return (
    <>
      <header className="site-header">
        <Link className="brand" to="/">Lili Stilo <span>SPA</span></Link>
        <nav aria-label="Navegación principal">
          <Link to="/servicios">Servicios</Link>
          <Link to="/carrito">Carrito</Link>
          <Link to="/cuenta">Mi cuenta</Link>
          <Link to="/admin">Administración</Link>
          <Link to="/trabajadora">Trabajadora</Link>
        </nav>
      </header>
      <main>
        <Routes>
          <Route path="/" element={<HomePage />} />
          <Route path="/servicios" element={<ServicesPage />} />
          <Route path="*" element={<NotFoundPage />} />
        </Routes>
      </main>
      <footer>Lili Stilo SPA · Belleza y bienestar</footer>
    </>
  );
}

function HomePage() {
  return (
    <section className="hero">
      <p className="eyebrow">Belleza · Cuidado · Bienestar</p>
      <h1>Un momento para sentirte bien.</h1>
      <p>Descubre nuestros servicios y encuentra el cuidado ideal para ti.</p>
      <Link className="button" to="/servicios">Explorar servicios</Link>
    </section>
  );
}

function NotFoundPage() {
  return (
    <section className="message">
      <h1>Esta sección aún no está migrada</h1>
      <p>La versión anterior sigue disponible mientras se trasladan sus funciones.</p>
      <Link to="/">Volver al inicio</Link>
    </section>
  );
}

export default function App() {
  return <Layout />;
}
