"use client";

import { useRef, useState } from "react";

export type Place = {
  id: string;
  formattedAddress: string;
  location: { latitude: number; longitude: number };
};
type Prediction = { placeId: string; text: { text: string } };

export function AddressSearch({ current }: { current?: string }) {
  const token = useRef("");
  const pending = useRef<AbortController | null>(null);
  const [place, setPlace] = useState<Place>();
  const [options, setOptions] = useState<Prediction[]>([]);
  const [message, setMessage] = useState("");
  const [loading, setLoading] = useState(false);
  const [query, setQuery] = useState("");

  function search(value: string) {
    pending.current?.abort();
    setQuery(value);
    setOptions([]);
    setMessage("");
    const input = value.trim();
    if (input.length < 3) return;
    const controller = new AbortController();
    pending.current = controller;
    const sessionToken = token.current ||= crypto.randomUUID();
    const timer = setTimeout(async () => {
      try {
        const result = await fetch("/api/places/autocomplete", {
          method: "POST", signal: controller.signal,
          headers: { "Content-Type": "application/json" },
          body: JSON.stringify({ input, sessionToken }),
        });
        if (!result.ok) throw new Error();
        const { suggestions = [] } = await result.json();
        if (controller.signal.aborted) return;
        const matches = suggestions.flatMap((s: { placePrediction?: Prediction }) =>
          s.placePrediction ? [s.placePrediction] : []);
        setOptions(matches);
        if (!matches.length) setMessage("No UAE addresses found.");
      } catch {
        if (!controller.signal.aborted) setMessage("Search unavailable. Try again.");
      }
    }, 300);
    controller.signal.addEventListener("abort", () => clearTimeout(timer));
  }

  async function select(placeId: string) {
    if (!token.current) return;
    const params = new URLSearchParams({ placeId, sessionToken: token.current });
    token.current = "";
    setOptions([]);
    setLoading(true);
    try {
      const response = await fetch("/api/places/details?" + params);
      const data = await response.json();
      if (!response.ok || data.id !== placeId || !data.formattedAddress ||
          !Number.isFinite(data.location?.latitude) || !Number.isFinite(data.location.longitude)) {
        throw new Error();
      }
      setPlace(data);
      setQuery("");
      setMessage("");
    } catch {
      setMessage("Could not load that address. Search again.");
    } finally {
      setLoading(false);
    }
  }

  return <div className="space-y-2">
    <label htmlFor="address">UAE address</label>
    <input id="address" type="search" autoComplete="off" value={query}
      className="w-full rounded-xl border px-3 py-2" required={!place && !current} pattern="^$"
      title="Select an address from the results or clear your search."
      placeholder={place || current ? "Search to change address" : "Type at least 3 characters"}
      onFocus={() => { token.current ||= crypto.randomUUID(); }}
      onChange={event => { if (!loading) search(event.target.value); }} />
    {options.length > 0 && <div className="rounded-xl border p-2">
      {options.map(option => <button type="button" key={option.placeId}
        className="block w-full rounded-lg p-2 text-left hover:bg-accent"
        onClick={() => select(option.placeId)}>{option.text.text}</button>)}
      <small className="block text-right">Google Maps</small>
    </div>}
    <div role="status">{loading ? "Loading address…" : message}</div>
    {!place && current && <p>{current}</p>}
    {place && <div className="rounded-xl bg-accent p-3">
      {place.formattedAddress}
      <p className="text-xs">{place.location.latitude}, {place.location.longitude} · Google Maps</p>
    </div>}
    <input type="hidden" name="place" value={JSON.stringify(place) ?? ""} />
  </div>;
}
