import 'maplibre-gl/dist/maplibre-gl.css'
import { useEffect, useRef } from 'react'
import Map, { Marker, NavigationControl, type MapRef } from 'react-map-gl/maplibre'

import type { Alert, FleetTrip } from '../api'

const STYLE = 'https://tiles.openfreemap.org/styles/liberty' // ADR-0008/ADR-0004: open tiles, no billing
const LAHORE = { longitude: 74.3436, latitude: 31.5204, zoom: 11 }

export default function FleetMap({ fleet, alerts, focus, onPick }: {
  fleet: FleetTrip[]; alerts: Alert[]; focus: Alert | null; onPick: (id: string) => void
}) {
  const map = useRef<MapRef>(null)
  useEffect(() => {
    if (focus?.location) map.current?.flyTo({ center: [focus.location.lng, focus.location.lat], zoom: 15 })
  }, [focus?.id, focus?.location])

  return (
    <div className="relative min-h-0">
      <Map ref={map} initialViewState={LAHORE} mapStyle={STYLE} style={{ position: 'absolute', inset: 0 }}>
        <NavigationControl position="top-left" />
        {fleet.filter((f) => f.position).map((f) => (
          <Marker key={f.trip_id} longitude={f.position!.lng} latitude={f.position!.lat}>
            <div title={`${f.driver} · ${f.onboard}/${f.riders} on board`}
              className={`h-4 w-4 rounded-pill border-2 border-text shadow-lg ${f.open_alerts ? 'bg-sos' : 'bg-primary'}`} />
          </Marker>
        ))}
        {alerts.filter((a) => a.location).map((a) => (
          <Marker key={a.id} longitude={a.location!.lng} latitude={a.location!.lat} onClick={() => onPick(a.id)}>
            <button aria-label={`Alert ${a.type}`} className="h-5 w-5 animate-pulse rounded-pill border-2 border-text bg-sos" />
          </Marker>
        ))}
      </Map>
      <p className="pointer-events-none absolute bottom-md left-md rounded-inner bg-card/90 px-md py-xs text-xs text-text-muted">
        Green: trips live · red: alerts · updates every 5 s
      </p>
    </div>
  )
}
