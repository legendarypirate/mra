import type { NextConfig } from "next";

const nextConfig: NextConfig = {
  // Every page loads its data in the browser with the admin's token,
  // so server-side Cache Components is not used.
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
