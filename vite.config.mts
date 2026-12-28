import react from "@vitejs/plugin-react";
import { defineConfig } from "vite";
import { nodePolyfills } from "vite-plugin-node-polyfills";

// https://vitejs.dev/config/
export default defineConfig({
  define: {
    APP_VERSION: JSON.stringify(process.env.npm_package_version),
    "process.env": {},
  },
  server: {
    port: 3000,
  },
  test: {
    globals: true,
    environment: "jsdom",
    setupFiles: ["./src/setupTests.ts"],
    exclude: ["**/node_modules/**", "test/e2e/**"],
    // gridplus-sdk's ESM build imports a directory, which Node's loader rejects.
    server: { deps: { inline: ["gridplus-sdk"] } },
  },
  plugins: [react(), nodePolyfills()],
  optimizeDeps: {
    rolldownOptions: {
      transform: {
        define: {
          global: "globalThis",
        },
      },
    },
  },
  build: {
    outDir: "build",
  },
});
