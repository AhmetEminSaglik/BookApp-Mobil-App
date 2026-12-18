import react from "@vitejs/plugin-react";
import { defineConfig } from "vite";

export default defineConfig({
  plugins: [react()],
  server: {
    // `npm run dev` with the backend running locally.
    proxy: { "/public": "http://localhost:8080" },
  },
});
