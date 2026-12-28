import { it, expect, vi, afterEach } from "vitest";
import { checkApi } from "./api";
afterEach(() => {
  vi.unstubAllGlobals();
});
it.each([
  ["ok", true],
  ["unknown", false],
])("checks %s", async (status, expected) => {
  vi.stubGlobal("fetch", async () => Response.json({ status }));
  expect(await checkApi()).toBe(expected);
});
