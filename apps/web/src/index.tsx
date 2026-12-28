import { createResource } from "solid-js";
import { render } from "solid-js/web";
import { checkApi } from "./api";
import "./style.css";
function App() {
  const [online, { refetch }] = createResource(checkApi);
  return (
    <main class="mx-auto max-w-lg p-8">
      <h1 class="text-3xl font-semibold">Hanois</h1>
      <section class="mt-8 rounded-xl bg-surface p-6">
        <p role="status">
          {online.loading ? "Checking API…" : online() ? "API connected" : "API unavailable"}
        </p>
        <button
          class="mt-4 text-accent underline"
          disabled={online.loading}
          onClick={() => refetch()}
        >
          Check again
        </button>
      </section>
    </main>
  );
}
const root = document.getElementById("root");
if (root) render(() => <App />, root);
