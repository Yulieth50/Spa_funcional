// Edge Function: wompi-webhook
// Recibe los eventos de Wompi, valida la firma y actualiza el estado real del
// pago en Supabase. Es la única vía que puede marcar un pago como aprobado.
//
// Despliegue:
//   supabase functions deploy wompi-webhook --no-verify-jwt
//
// Variables de entorno (supabase secrets set ...):
//   WOMPI_EVENTS_SECRET=prod_events_...
//   SUPABASE_URL=https://TU-PROYECTO.supabase.co
//   SUPABASE_SERVICE_ROLE_KEY=...   (la inyecta Supabase automáticamente)
//
// En Wompi configura la URL del evento:
//   https://TU-PROYECTO.supabase.co/functions/v1/wompi-webhook

import { createClient } from 'https://esm.sh/@supabase/supabase-js@2';

const encoder = new TextEncoder();

async function sha256Hex(text: string): Promise<string> {
  const hash = await crypto.subtle.digest('SHA256', encoder.encode(text));
  return Array.from(new Uint8Array(hash))
    .map((b) => b.toString(16).padStart(2, '0'))
    .join('');
}

function valorPorRuta(obj: unknown, ruta: string): string {
  return ruta.split('.').reduce<unknown>((acc, parte) => {
    if (acc && typeof acc === 'object' && parte in (acc as Record<string, unknown>)) {
      return (acc as Record<string, unknown>)[parte];
    }
    return '';
  }, obj) as string ?? '';
}

function estadoEnEspanol(status: string): string {
  switch (String(status || '').toUpperCase()) {
    case 'APPROVED': return 'Aprobado';
    case 'DECLINED': return 'Rechazado';
    case 'VOIDED': return 'Anulado';
    case 'ERROR': return 'Error';
    case 'PENDING': return 'Pendiente';
    default: return 'Pendiente';
  }
}

Deno.serve(async (req) => {
  if (req.method === 'OPTIONS') {
    return new Response('ok', { headers: { 'Access-Control-Allow-Origin': '*' } });
  }
  if (req.method !== 'POST') {
    return new Response(JSON.stringify({ ok: false, error: 'Método no permitido' }), {
      status: 405,
      headers: { 'Content-Type': 'application/json' },
    });
  }

  try {
    const evento = await req.json();
    const secreto = Deno.env.get('WOMPI_EVENTS_SECRET') || '';
    if (!secreto) {
      console.error('Falta WOMPI_EVENTS_SECRET');
      return new Response(JSON.stringify({ ok: false, error: 'Webhook sin configurar' }), {
        status: 500,
        headers: { 'Content-Type': 'application/json' },
      });
    }

    const propiedades: string[] = evento?.signature?.properties || [];
    const checksumRecibido = String(evento?.signature?.checksum || '').toLowerCase();
    const timestamp = String(evento?.timestamp ?? '');
    const cadena = propiedades.map((p) => valorPorRuta(evento?.data, p)).join('') + timestamp + secreto;
    const checksumCalculado = await sha256Hex(cadena);

    if (!checksumRecibido || checksumRecibido !== checksumCalculado) {
      console.warn('Firma de evento Wompi inválida');
      return new Response(JSON.stringify({ ok: false, error: 'Firma inválida' }), {
        status: 401,
        headers: { 'Content-Type': 'application/json' },
      });
    }

    const transaccion = evento?.data?.transaction;
    const referencia = String(transaccion?.reference || '');
    if (!referencia) {
      return new Response(JSON.stringify({ ok: false, error: 'Evento sin referencia' }), {
        status: 400,
        headers: { 'Content-Type': 'application/json' },
      });
    }

    const estado = estadoEnEspanol(transaccion?.status);
    const wompiId = transaccion?.id ? String(transaccion.id) : null;

    const supabaseUrl = Deno.env.get('SUPABASE_URL') || '';
    const serviceKey = Deno.env.get('SUPABASE_SERVICE_ROLE_KEY') || '';
    if (!supabaseUrl || !serviceKey) {
      return new Response(JSON.stringify({ ok: false, error: 'Supabase sin configurar' }), {
        status: 500,
        headers: { 'Content-Type': 'application/json' },
      });
    }

    const supabase = createClient(supabaseUrl, serviceKey);
    const { error } = await supabase.rpc('confirmar_pago_referencia', {
      p_reference: referencia,
      p_estado: estado,
      p_wompi_id: wompiId,
    });

    if (error) {
      console.error('Error actualizando el pago:', error);
      return new Response(JSON.stringify({ ok: false, error: error.message }), {
        status: 500,
        headers: { 'Content-Type': 'application/json' },
      });
    }

    return new Response(JSON.stringify({ ok: true, referencia, estado }), {
      status: 200,
      headers: { 'Content-Type': 'application/json' },
    });
  } catch (e) {
    console.error('Webhook Wompi:', e);
    const msg = e instanceof Error ? e.message : String(e);
    return new Response(JSON.stringify({ ok: false, error: 'Evento inválido', detail: msg }), {
      status: 400,
      headers: { 'Content-Type': 'application/json' },
    });
  }
});
