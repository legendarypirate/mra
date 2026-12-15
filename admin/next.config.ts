import type { NextConfig } from "next";

const nextConfig: NextConfig = {
  // Every page loads its data in the browser with the admin's token,
  // so server-side Cache Components is not used.
  allowedDevOrigins: ["192.168.0.20"],
  turbopack: {
    rules: {
      "*.css": {
        loaders: ["@tailwindcss/turbopack"],
        as: "*.css",
      },
    },
  },
};

export default nextConfig;
