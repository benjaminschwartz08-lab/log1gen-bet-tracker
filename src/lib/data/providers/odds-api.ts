import type { ProviderRequestResult, ProviderSport } from "./types";

const API_BASE_URL = "https://api.the-odds-api.com/v4";

function getApiKey(): string {
  const apiKey = process.env.ODDS_API_KEY;
  if (!apiKey) {
    throw new Error("Missing ODDS_API_KEY. Add it as a server-side environment variable.");
  }
  return apiKey;
}

async function request<T>(path: string): Promise<ProviderRequestResult<T>> {
  const url = new URL(`${API_BASE_URL}/${path.replace(/^\\/+/, "")}`);
  url.searchParams.set("apiKey", getApiKey());

  const response = await fetch(url, {
    method: "GET",
    headers: { Accept: "application/json" },
    next: { revalidate: 300 },
  });

  if (!response.ok) {
    const detail = await response.text().catch(() => "");
    throw new Error(`The Odds API request failed (${response.status}): ${detail.slice(0, 300)}`);
  }

  return {
    data: (await response.json()) as T,
    provider: "the-odds-api",
    fetchedAt: new Date().toISOString(),
    remainingRequests: parseHeader(response.headers.get("x-requests-remaining")),
    usedRequests: parseHeader(response.headers.get("x-requests-used")),
  };
}

function parseHeader(value: string | null): number | undefined {
  if (value === null) return undefined;
  const parsed = Number(value);
  return Number.isFinite(parsed) ? parsed : undefined;
}

/** Fetch available sports. Call only from server-side code. */
export function getAvailableSports() {
  return request<ProviderSport[]>("sports");
}
