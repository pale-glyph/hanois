export async function checkApi() {
  try {
    const response = await fetch("/api/health", { cache: "no-store" });
    const body: unknown = await response.json();
    return (
      response.ok &&
      typeof body === "object" &&
      body !== null &&
      "status" in body &&
      body.status === "ok"
    );
  } catch {
    return false;
  }
}
