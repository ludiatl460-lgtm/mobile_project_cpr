"use client";

import { useCallback, useEffect, useRef, useState } from "react";
import type { Map as LeafletMap, Marker, Circle } from "leaflet";
import "leaflet/dist/leaflet.css";
import { CheckCircle2, Loader2, LocateFixed } from "lucide-react";

type Point = { lat: number; lng: number };

const DEFAULT_CENTER: Point = { lat: 17.9757, lng: 102.6331 }; // ວຽງຈັນ (ໃຊ້ຕອນຍັງບໍ່ມີໝຸດ)
const WARN_ACCURACY = 100; // ແມັດ
const GOOD_ACCURACY = 20; // ແມ່ນພໍແລ້ວ ຢຸດອ່ານໄດ້ເລີຍ
const COLLECT_MS = 10000; // ອ່ານຕໍ່ອີກ 10 ວິນາທີ ຫຼັງໄດ້ຄ່າທຳອິດ

const toLink = (p: Point) =>
  `https://www.google.com/maps?q=${p.lat.toFixed(6)},${p.lng.toFixed(6)}`;

// ອ່ານພິກັດຈາກລິ້ງທີ່ມີ ?q=lat,lng (ລິ້ງສັ້ນຈະໄດ້ null)
const parseLink = (value: string): Point | null => {
  try {
    const u = new URL(value.trim());
    const q = u.searchParams.get("q") ?? u.searchParams.get("query") ?? "";
    const m = q.match(/^(-?\d+(?:\.\d+)?),\s*(-?\d+(?:\.\d+)?)$/);
    if (!m) return null;
    const lat = Number(m[1]);
    const lng = Number(m[2]);
    return Math.abs(lat) <= 90 && Math.abs(lng) <= 180 ? { lat, lng } : null;
  } catch {
    return null;
  }
};

type Props = {
  value: string; // ລິ້ງທີ່ຢືນຢັນແລ້ວ (ຫຼື ວາງເອງ)
  error?: string;
  inputClassName: string;
  isValidLink: (v: string) => boolean;
  onChange: (v: string) => void;
};

export default function LocationPicker({
  value,
  error,
  inputClassName,
  isValidLink,
  onChange,
}: Props) {
  const [point, setPoint] = useState<Point | null>(() => parseLink(value));
  const [accuracy, setAccuracy] = useState<number | null>(null);
  const [adjusted, setAdjusted] = useState(false); // ຜູ້ໃຊ້ແຕະ/ລາກໝຸດແລ້ວ
  const [locating, setLocating] = useState(false);
  const [message, setMessage] = useState("");
  const [ready, setReady] = useState(false);

  const boxRef = useRef<HTMLDivElement>(null);
  const leafletRef = useRef<typeof import("leaflet") | null>(null);
  const mapRef = useRef<LeafletMap | null>(null);
  const markerRef = useRef<Marker | null>(null);
  const circleRef = useRef<Circle | null>(null);
  const watchRef = useRef<number | null>(null);
  const timerRef = useRef<ReturnType<typeof setTimeout> | null>(null);
  const onChangeRef = useRef(onChange);
  onChangeRef.current = onChange;

  const stopWatch = useCallback(() => {
    if (watchRef.current !== null) navigator.geolocation.clearWatch(watchRef.current);
    if (timerRef.current !== null) clearTimeout(timerRef.current);
    watchRef.current = null;
    timerRef.current = null;
    setLocating(false);
  }, []);

  // ຜູ້ໃຊ້ເລືອກຈຸດເອງ → ຕ້ອງກົດຢືນຢັນໃໝ່
  const pickManually = useCallback(
    (p: Point) => {
      stopWatch();
      setPoint(p);
      setAdjusted(true);
      setMessage("");
      onChangeRef.current("");
    },
    [stopWatch]
  );

  // ສ້າງແຜນທີ່ (import ໃນ effect ເພາະ Leaflet ໃຊ້ window ຈຶ່ງລັນຝັ່ງ server ບໍ່ໄດ້)
  useEffect(() => {
    let cancelled = false;
    let observer: ResizeObserver | null = null;

    import("leaflet").then((mod) => {
      if (cancelled || !boxRef.current) return;
      const L = ((mod as unknown as { default?: typeof mod }).default ?? mod) as typeof mod;
      leafletRef.current = L;

      const map = L.map(boxRef.current).setView(
        [DEFAULT_CENTER.lat, DEFAULT_CENTER.lng],
        12
      );
      L.tileLayer("https://tile.openstreetmap.org/{z}/{x}/{y}.png", {
        maxZoom: 19,
        attribution:
          '&copy; <a href="https://www.openstreetmap.org/copyright">OpenStreetMap</a> contributors',
      }).addTo(map);
      map.on("click", (e) => {
        const p = e.latlng.wrap();
        pickManually({ lat: p.lat, lng: p.lng });
      });

      mapRef.current = map;
      // modal ມີ animation ຈຶ່ງຕ້ອງຄິດຂະໜາດແຜນທີ່ໃໝ່
      observer = new ResizeObserver(() => map.invalidateSize());
      observer.observe(boxRef.current);
      setReady(true);
    });

    return () => {
      cancelled = true;
      observer?.disconnect();
      mapRef.current?.remove();
      mapRef.current = null;
      markerRef.current = null;
      circleRef.current = null;
    };
  }, [pickManually]);

  // ຢຸດອ່ານ GPS ເມື່ອປິດຟອມ
  useEffect(() => stopWatch, [stopWatch]);

  // ວາງລິ້ງເອງ → ຍ້າຍໝຸດຕາມ
  useEffect(() => {
    const p = parseLink(value);
    if (!p) return;
    if (point && toLink(point) === toLink(p)) return;
    stopWatch();
    setPoint(p);
    setAccuracy(null);
    setAdjusted(false);
    // ຕິດຕາມສະເພາະ value ເພື່ອບໍ່ໃຫ້ການລາກໝຸດຖືກດຶງກັບ
    // eslint-disable-next-line react-hooks/exhaustive-deps
  }, [value]);

  // ແຕ້ມໝຸດ ແລະ ວົງຄວາມຄາດເຄື່ອນ
  useEffect(() => {
    const L = leafletRef.current;
    const map = mapRef.current;
    if (!ready || !L || !map) return;

    if (!point) {
      markerRef.current?.remove();
      markerRef.current = null;
    } else if (!markerRef.current) {
      const icon = L.divIcon({
        className: "",
        html: '<div style="width:26px;height:26px;border-radius:50% 50% 50% 0;background:#dc2626;border:3px solid #fff;box-shadow:0 2px 8px rgba(0,0,0,.45);transform:rotate(-45deg)"></div>',
        iconSize: [26, 26],
        iconAnchor: [13, 31],
      });
      const marker = L.marker([point.lat, point.lng], { icon, draggable: true }).addTo(map);
      marker.on("dragend", () => {
        const p = marker.getLatLng().wrap();
        pickManually({ lat: p.lat, lng: p.lng });
      });
      markerRef.current = marker;
    } else {
      markerRef.current.setLatLng([point.lat, point.lng]);
    }

    circleRef.current?.remove();
    circleRef.current = null;
    // ວົງສະແດງສະເພາະຄ່າຈາກ browser ທີ່ຍັງບໍ່ໄດ້ຍ້າຍໝຸດ
    if (point && accuracy !== null && !adjusted) {
      circleRef.current = L.circle([point.lat, point.lng], {
        radius: accuracy,
        color: "#4f46e5",
        weight: 1,
        fillOpacity: 0.12,
        interactive: false,
      }).addTo(map);
    }
  }, [ready, point, accuracy, adjusted, pickManually]);

  // ເລື່ອນແຜນທີ່ໄປຫາໝຸດ (ບໍ່ເລື່ອນຕອນຜູ້ໃຊ້ເລືອກເອງ)
  useEffect(() => {
    const L = leafletRef.current;
    const map = mapRef.current;
    if (!ready || !L || !map || !point || adjusted) return;
    if (accuracy !== null && accuracy > WARN_ACCURACY) {
      map.fitBounds(L.latLng(point.lat, point.lng).toBounds(accuracy * 2), { maxZoom: 17 });
    } else {
      map.setView([point.lat, point.lng], 17);
    }
  }, [ready, point, accuracy, adjusted]);

  const locate = () => {
    if (!navigator.geolocation) {
      setMessage("Browser ນີ້ບໍ່ຮອງຮັບການຫາຕຳແໜ່ງ ກະລຸນາແຕະເລືອກຈຸດໃນແຜນທີ່");
      return;
    }
    stopWatch();
    setLocating(true);
    setMessage("");
    setPoint(null);
    setAccuracy(null);
    setAdjusted(false);
    onChange("");

    let best = Infinity;
    watchRef.current = navigator.geolocation.watchPosition(
      ({ coords }) => {
        // ເກັບສະເພາະຄ່າທີ່ຄາດເຄື່ອນຕ່ຳສຸດ
        if (coords.accuracy < best) {
          best = coords.accuracy;
          setPoint({ lat: coords.latitude, lng: coords.longitude });
          setAccuracy(coords.accuracy);
        }
        if (best <= GOOD_ACCURACY) stopWatch();
        else if (timerRef.current === null)
          timerRef.current = setTimeout(stopWatch, COLLECT_MS);
      },
      (err) => {
        const denied = err.code === err.PERMISSION_DENIED;
        // ຖ້າໄດ້ຄ່າແລ້ວ ໃຫ້ລໍຖ້າຈົນໝົດເວລາ
        if (!denied && best !== Infinity) return;
        stopWatch();
        setMessage(
          denied
            ? "ທ່ານບໍ່ໄດ້ອະນຸຍາດຕຳແໜ່ງ ກະລຸນາແຕະເລືອກຈຸດໃນແຜນທີ່"
            : "ຫາຕຳແໜ່ງບໍ່ສຳເລັດ ກະລຸນາລອງໃໝ່ ຫຼື ແຕະເລືອກຈຸດໃນແຜນທີ່"
        );
      },
      { enableHighAccuracy: true, timeout: 20000, maximumAge: 0 }
    );
  };

  const lowAccuracy = accuracy !== null && accuracy > WARN_ACCURACY && !adjusted;
  const confirmed = !!point && value === toLink(point);

  return (
    <div className="rounded-2xl border border-indigo-100 bg-indigo-50/30 p-4">
      <span className="mb-3 flex items-center gap-1.5 text-sm font-bold text-indigo-950">
        <LocateFixed className="h-4 w-4 text-red-600" />
        ຕຳແໜ່ງທີ່ຢູ່ປັດຈຸບັນໃນແຜນທີ່ <span className="text-red-600">*</span>
      </span>

      <button
        type="button"
        onClick={locating ? stopWatch : locate}
        className="mb-3 inline-flex w-full items-center justify-center gap-2 rounded-xl bg-indigo-950 px-4 py-3 text-sm font-semibold text-white transition hover:bg-indigo-800 active:scale-95"
      >
        {locating ? <Loader2 className="h-4 w-4 animate-spin" /> : <LocateFixed className="h-4 w-4" />}
        {locating ? "ກຳລັງຊອກຫາ... (ກົດເພື່ອຢຸດ)" : "ໃຊ້ຕຳແໜ່ງປັດຈຸບັນ"}
      </button>

      <div className="relative isolate z-0 overflow-hidden rounded-xl ring-1 ring-indigo-100">
        <div ref={boxRef} style={{ height: 320, width: "100%" }} />
      </div>
      <p className="mt-2 text-xs text-gray-500">
        ຖ້າໝຸດຜິດບ່ອນ ໃຫ້ແຕະຈຸດທີ່ຖືກ ຫຼື ລາກໝຸດ ແລ້ວກົດຢືນຢັນ
      </p>

      {accuracy !== null && !adjusted && (
        <p className="mt-1 text-sm text-indigo-900">
          ຄວາມຄາດເຄື່ອນປະມານ {Math.round(accuracy)} ແມັດ
        </p>
      )}
      {lowAccuracy && !locating && !confirmed && (
        <p role="alert" className="mt-2 rounded-xl bg-amber-50 px-3 py-2 text-sm text-amber-800">
          ຕຳແໜ່ງອາດບໍ່ຖືກຕ້ອງ ກະລຸນາແຕະ ຫຼື ລາກໝຸດໄປຈຸດຂອງທ່ານກ່ອນຢືນຢັນ
        </p>
      )}
      {message && <p role="alert" className="mt-2 text-sm text-red-600">{message}</p>}

      {point && (
        <button
          type="button"
          onClick={() => onChange(toLink(point))}
          disabled={locating || lowAccuracy || confirmed}
          className={`mt-3 inline-flex w-full items-center justify-center gap-2 rounded-xl px-4 py-3 text-sm font-semibold text-white transition disabled:cursor-not-allowed ${
            confirmed ? "bg-emerald-600" : "bg-red-600 hover:bg-red-700 disabled:opacity-50"
          }`}
        >
          <CheckCircle2 className="h-4 w-4" />
          {confirmed ? "ຢືນຢັນຈຸດນີ້ແລ້ວ" : "ຢືນຢັນຈຸດນີ້"}
        </button>
      )}

      <label className="mt-3 block">
        <span className="mb-1 block text-xs font-semibold text-gray-600">
          ລິ້ງແຜນທີ່ (ໃສ່ອັດຕະໂນມັດ ຫຼື ວາງເອງ)
        </span>
        <input
          type="url"
          inputMode="url"
          className={inputClassName}
          value={value}
          onChange={(e) => {
            stopWatch();
            // ລຶບລິ້ງເກົ່າ/ພິມໃໝ່ → ເອົາໝຸດເກົ່າອອກ ຖ້າລິ້ງໃໝ່ບໍ່ມີພິກັດ
            if (!parseLink(e.target.value)) {
              setPoint(null);
              setAccuracy(null);
            }
            onChange(e.target.value);
          }}
          placeholder="ຈະຂຶ້ນຫຼັງກົດຢືນຢັນ"
        />
      </label>
      {isValidLink(value) && (
        <a
          href={value.trim()}
          target="_blank"
          rel="noopener noreferrer"
          className="mt-1 inline-block text-sm font-semibold text-red-600 underline"
        >
          ເປີດໃນ Google Maps
        </a>
      )}
      {error && <span className="mt-1 block text-sm text-red-600">{error}</span>}
    </div>
  );
}