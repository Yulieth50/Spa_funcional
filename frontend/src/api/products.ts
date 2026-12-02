import { apiRequest } from "./client";

export interface Product {
  id: number;
  nombre: string;
  marca: string | null;
  categoria: string | null;
  presentacion: string | null;
  imagen: string | null;
  precio: number;
  stock: number;
  activo: boolean;
}

export function fetchProducts(signal?: AbortSignal): Promise<Product[]> {
  return apiRequest<Product[]>("/products", { signal });
}
