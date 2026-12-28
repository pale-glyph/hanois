import solid from "vite-plugin-solid";
import tailwind from "@tailwindcss/vite";
import { defineConfig } from "vite";
export default defineConfig({
  plugins: [solid(), tailwind()],
  server: { proxy: { "/api": "http://localhost:8080" } },
});
