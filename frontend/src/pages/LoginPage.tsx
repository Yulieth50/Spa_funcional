import { useEffect, useState, type FormEvent } from "react";
import { Link, useNavigate } from "react-router-dom";
import { useAuth } from "../auth/AuthContext";

function destination(role: string): string {
  if (role === "admin" || role === "administrador") return "/admin";
  if (role === "empleada" || role === "trabajadora" || role === "trabajador") return "/trabajadora";
  return "/cuenta";
}

export default function LoginPage() {
  const { user, login, register, error: sessionError } = useAuth();
  const navigate = useNavigate();
  const [isRegister, setIsRegister] = useState(false);
  const [error, setError] = useState<string | null>(sessionError);
  const [saving, setSaving] = useState(false);

  useEffect(() => {
    if (user) navigate(destination(user.rol), { replace: true });
  }, [user, navigate]);

  async function submit(event: FormEvent<HTMLFormElement>) {
    event.preventDefault();
    setError(null);
    setSaving(true);
    const data = new FormData(event.currentTarget);
    try {
      if (isRegister) {
        await register(
          String(data.get("nombre") ?? ""),
          String(data.get("email") ?? ""),
          String(data.get("password") ?? ""),
        );
      } else {
        await login(
          String(data.get("email") ?? ""),
          String(data.get("password") ?? ""),
        );
      }
    } catch (cause) {
      setError(cause instanceof Error ? cause.message : "No se pudo iniciar sesión.");
    } finally {
      setSaving(false);
    }
  }

  return (
    <section className="content auth-page">
      <form className="booking-card auth-card" onSubmit={submit}>
        <p className="eyebrow">Spa Lili Stilo</p>
        <h1>{isRegister ? "Crear cuenta" : "Iniciar sesión"}</h1>
        {error && <p className="error" role="alert">{error}</p>}
        {sessionError && !error && <p className="error" role="alert">{sessionError}</p>}
        {isRegister && <label>Nombre completo<input name="nombre" required minLength={2} maxLength={160} /></label>}
        <label>Correo electrónico<input name="email" type="email" autoComplete="email" required /></label>
        <label>Contraseña<input name="password" type="password" autoComplete={isRegister ? "new-password" : "current-password"} minLength={isRegister ? 10 : 1} required /></label>
        <button className="button" disabled={saving}>{saving ? "Un momento…" : isRegister ? "Crear cuenta" : "Entrar"}</button>
        <button className="text-button" type="button" onClick={() => { setIsRegister(!isRegister); setError(null); }}>
          {isRegister ? "Ya tengo una cuenta" : "Crear cuenta de clienta"}
        </button>
        <Link to="/">Volver al inicio</Link>
      </form>
    </section>
  );
}
