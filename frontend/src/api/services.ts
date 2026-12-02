export interface Service {
  id: number;
  nombre: string;
  descripcion: string | null;
  categoria: string | null;
  precio: number;
  duracion_minutos: number;
  activo: boolean;
}

export async function fetchServices(signal?: AbortSignal): Promise<Service[]> {
  const response = await fetch("/api/v1/services", { signal });
  if (!response.ok) {
    throw new Error(`No se pudieron cargar los servicios (${response.status}).`);
  }
  return response.json() as Promise<Service[]>;
}
