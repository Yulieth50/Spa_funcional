import { apiRequest } from "./client";

export interface OrderInput {
  cliente_nombre: string;
  cliente_email: string;
  cliente_telefono: string;
  items: Array<{ producto_id: number; cantidad: number }>;
}

export interface Order {
  id: number;
  cliente_nombre: string;
  total: number;
  estado: string;
  items: Array<{
    producto_id: number;
    nombre_producto: string;
    precio_unitario: number;
    cantidad: number;
  }>;
}

export function createOrder(order: OrderInput): Promise<Order> {
  return apiRequest<Order>("/orders", {
    method: "POST",
    body: JSON.stringify(order),
  });
}
