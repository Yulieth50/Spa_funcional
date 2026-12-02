import { apiRequest } from "./client";
import type { Service } from "./services";

export interface AppointmentInput {
  servicio_id: number;
  cliente_nombre: string;
  cliente_email: string;
  cliente_telefono: string;
  fecha: string;
  hora: string;
}

export interface Appointment extends AppointmentInput {
  id: number;
  estado: string;
}

export function createAppointment(
  appointment: AppointmentInput,
): Promise<Appointment> {
  return apiRequest<Appointment>("/appointments", {
    method: "POST",
    body: JSON.stringify(appointment),
  });
}

export function fetchBookingServices(signal?: AbortSignal): Promise<Service[]> {
  return apiRequest<Service[]>("/services", { signal });
}
