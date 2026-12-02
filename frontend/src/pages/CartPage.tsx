import { useState, type FormEvent } from "react";
import { createOrder, type Order } from "../api/orders";
import { useCart } from "../cart/CartContext";
import { formatPrice } from "../components/CatalogGrid";

export default function CartPage() {
  const { items, total, setQuantity, remove, clear } = useCart();
  const [error, setError] = useState<string | null>(null);
  const [order, setOrder] = useState<Order | null>(null);
  const [saving, setSaving] = useState(false);

  async function submit(event: FormEvent<HTMLFormElement>) {
    event.preventDefault();
    setError(null);
    setSaving(true);
    const form = new FormData(event.currentTarget);
    try {
      const created = await createOrder({
        cliente_nombre: String(form.get("nombre") ?? ""),
        cliente_email: String(form.get("email") ?? ""),
        cliente_telefono: String(form.get("telefono") ?? ""),
        items: items.map(({ product, quantity }) => ({
          producto_id: product.id,
          cantidad: quantity,
        })),
      });
      setOrder(created);
      clear();
    } catch (cause) {
      setError(cause instanceof Error ? cause.message : "No se pudo registrar el pedido.");
    } finally {
      setSaving(false);
    }
  }

  if (order) {
    return (
      <section className="message">
        <p className="eyebrow">Pedido registrado</p>
        <h1>Gracias, {order.cliente_nombre}.</h1>
        <p>Pedido #{order.id} · {formatPrice(order.total)} · {order.estado}</p>
        <p>El pedido quedó pendiente de pago. Contáctanos para completar el pago.</p>
      </section>
    );
  }

  return (
    <section className="content">
      <p className="eyebrow">Tu selección</p>
      <h1>Carrito de compras</h1>
      {items.length === 0 ? <p>Tu carrito está vacío.</p> : (
        <div className="cart-layout">
          <div className="cart-lines">
            {items.map(({ product, quantity }) => (
              <article className="cart-line" key={product.id}>
                <div><h2>{product.nombre}</h2><p>{formatPrice(product.precio)} c/u</p></div>
                <input aria-label={`Cantidad de ${product.nombre}`} type="number" min="1" max={Math.min(product.stock, 20)} value={quantity} onChange={(event) => setQuantity(product.id, Number(event.target.value))} />
                <strong>{formatPrice(product.precio * quantity)}</strong>
                <button className="text-button" onClick={() => remove(product.id)}>Quitar</button>
              </article>
            ))}
            <p className="cart-total">Total: <strong>{formatPrice(total)}</strong></p>
          </div>
          <form className="booking-card checkout-form" onSubmit={submit}>
            <h2>Datos del pedido</h2>
            {error && <p className="error" role="alert">{error}</p>}
            <label>Nombre completo<input name="nombre" required minLength={2} /></label>
            <label>Correo electrónico<input name="email" type="email" required /></label>
            <label>Teléfono<input name="telefono" type="tel" required minLength={7} /></label>
            <button className="button" disabled={saving}>{saving ? "Registrando…" : "Registrar pedido"}</button>
            <p className="help-text">El pedido se registra pendiente de pago; no se realiza ningún cobro en línea.</p>
          </form>
        </div>
      )}
    </section>
  );
}
