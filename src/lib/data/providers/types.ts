export type ProviderName = "the-odds-api" | "football-data";

export interface ProviderSport {
  key: string;
  group?: string;
  title: string;
  description?: string;
  active: boolean;
  has_outrights?: boolean;
}

export interface ProviderError {
  message: string;
  status?: number;
  code?: string;
}

export interface ProviderRequestResult<T> {
  data: T;
  provider: ProviderName;
  fetchedAt: string;
  remainingRequests?: number;
  usedRequests?: number;
}
