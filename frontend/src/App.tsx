import { Link, Route, Routes } from "react-router-dom";
import { AuthProvider, useAuth } from "./auth/AuthContext";
import { CartProvider, useCart } from "./cart/CartContext";
import ServicesPage from "./pages/ServicesPage";
import HomePage from "./pages/HomePage";
import ShopPage from "./pages/ShopPage";
import CartPage from "./pages/CartPage";
import BookingPage from "./pages/BookingPage";
import LoginPage from "./pages/LoginPage";
import AccountPage from "./pages/AccountPage";
import AdminPage from "./pages/AdminPage";
import StaffPage from "./pages/StaffPage";

function Layout() {
  const { itemCount } = useCart();
  const { user, logout } = useAuth();

  return (
    <>
      <header className="site-header">
        <Link className="brand" to="/">Spa Lili Stilo <span>SPA</span></Link>
        <nav aria-label="Navegación principal">
          <Link to="/#servicios">Servicios</Link>
          <Link to="/tienda">Tienda</Link>
          <Link to="/reservas">Agendar cita</Link>
          <Link to="/carrito">Carrito ({itemCount})</Link>
          {user && (user.rol === "admin" || user.rol === "administrador") && <Link to="/admin">Administración</Link>}
          {user && ["empleada", "trabajadora", "trabajador"].includes(user.rol) && <Link to="/trabajadora">Mi panel</Link>}
          {user && ["cliente", "clienta"].includes(user.rol) && <Link to="/cuenta">Mi cuenta</Link>}
          {user ? <button className="nav-action" onClick={logout}>Cerrar sesión</button> : <Link to="/login">Iniciar sesión</Link>}
        </nav>
      </header>
      <main>
        <Routes>
          <Route path="/" element={<HomePage />} />
          <Route path="/servicios" element={<ServicesPage />} />
          <Route path="/tienda" element={<ShopPage />} />
          <Route path="/carrito" element={<CartPage />} />
          <Route path="/reservas" element={<BookingPage />} />
          <Route path="/login" element={<LoginPage />} />
          <Route path="/cuenta" element={<AccountPage />} />
          <Route path="/admin" element={<AdminPage />} />
          <Route path="/trabajadora" element={<StaffPage />} />
          <Route path="*" element={<NotFoundPage />} />
        </Routes>
      </main>
      <footer>
        <p>Spa Lili Stilo · Belleza y bienestar</p>
        <a href="mailto:contacto@lilistilo.com">Contáctanos</a>
      </footer>
    </>
  );
}

function NotFoundPage() {
  return (
    <section className="message">
      <h1>Página no encontrada</h1>
      <Link to="/">Volver al inicio</Link>
    </section>
  );
}

export default function App() {
  return (
    <CartProvider>
      <AuthProvider>
        <Layout />
      </AuthProvider>
    </CartProvider>
  );
}
