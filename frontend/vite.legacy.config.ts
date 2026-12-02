import { defineConfig } from "vite";

// Sirve el sitio original completo que vive en `frontend/public`.
// Se ejecuta con `npm run dev` desde la raíz del proyecto.
export default defineConfig({
  root: "public",
  publicDir: false,
  appType: "mpa",
  server: {
    host: "127.0.0.1",
    port: 5173,
    open: "/inicio.html",
  },
  plugins: [
    {
      name: "legacy-root-redirect",
      configureServer(server) {
        server.middlewares.use((req, res, next) => {
          if (req.url === "/" || req.url === "/index.html") {
            res.writeHead(302, { Location: "/inicio.html" });
            res.end();
            return;
          }
          next();
        });
      },
    },
  ],
});
