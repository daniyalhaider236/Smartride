"""Public SOS live-tracking page, `/t/{alert_id}` (Task-3.5, FR12-03 "live tracking link").

Opened by emergency contacts from the SOS text, without signing in. It polls `/api/v1/track/{alert_id}` every 5 s
and shows where the SOS was raised and where the car is now, on MapLibre with OpenFreeMap tiles (ADR-0008).
"""

import re

from fastapi import APIRouter
from fastapi.responses import HTMLResponse

from app.core.config import get_settings

router = APIRouter(include_in_schema=False)
_ID = re.compile(r"^[A-Za-z0-9-]{8,64}$")
DEFAULT_STYLE = "https://tiles.openfreemap.org/styles/liberty"

_PAGE = """<!doctype html>
<html lang="en"><head><meta charset="utf-8"><meta name="viewport" content="width=device-width, initial-scale=1">
<title>SmartRide SOS live location</title>
<link rel="stylesheet" href="https://unpkg.com/maplibre-gl@4.7.1/dist/maplibre-gl.css">
<style>
 html,body{height:100%}
 body{margin:0;font-family:system-ui,-apple-system,Segoe UI,Roboto,sans-serif;background:#0B0F19;color:#F1F5F9;
      display:flex;flex-direction:column}
 header{padding:14px 16px;background:#D92D20}
 header.safe{background:#067647} header.gone{background:#475467}
 h1{margin:0;font-size:20px} p{margin:4px 0 0;font-size:14px}
 #map{flex:1;min-height:0}
 footer{flex:none;height:56px;display:flex;gap:8px;padding:8px;box-sizing:border-box}
 a.btn{flex:1;display:flex;align-items:center;justify-content:center;border-radius:12px;font-weight:700;
       text-decoration:none;color:#fff;background:#07546A} a.btn.red{background:#D92D20}
</style></head><body>
<header id="h"><h1 id="t">SOS: loading</h1><p id="s">Getting the live location...</p></header>
<div id="map"></div>
<footer><a class="btn red" href="tel:15">Call police 15</a><a class="btn" href="tel:1122">Call rescue 1122</a></footer>
<script src="https://unpkg.com/maplibre-gl@4.7.1/dist/maplibre-gl.js"></script>
<script>
const ID = "__ID__";
const map = new maplibregl.Map({container: "map", style: "__STYLE__", center: [74.3436, 31.5204], zoom: 11});
let sosMarker = null, carMarker = null, fitted = false;
function dot(color){const d=document.createElement("div");d.style.cssText=
  "width:18px;height:18px;border-radius:50%;border:3px solid #fff;box-shadow:0 0 6px #000;background:"+color;return d;}
function hhmm(iso){return new Date(iso).toLocaleTimeString([], {hour:"2-digit", minute:"2-digit"});}
async function tick(){
  try {
    const r = await fetch("/api/v1/track/" + ID, {cache: "no-store"});
    if (!r.ok) { document.getElementById("h").className = "gone";
      document.getElementById("t").textContent = "This SOS link is no longer active";
      document.getElementById("s").textContent = "Links work for 24 hours after an SOS."; return; }
    const d = (await r.json()).data;
    document.getElementById("h").className = d.safe ? "safe" : "";
    document.getElementById("t").textContent = d.safe ? d.name + " reported they are safe"
                                                       : "SOS from " + d.name + " at " + hhmm(d.raised_at);
    const v = d.vehicle;
    document.getElementById("s").textContent = v ? "Car last seen " + hhmm(v.at) + (d.escalated && !d.safe ?
      " - SmartRide safety team alerted" : "") : "Showing where the SOS was raised.";
    const pts = [];
    if (d.sos_location) { const p=[d.sos_location.lng,d.sos_location.lat]; pts.push(p);
      sosMarker = sosMarker || new maplibregl.Marker({element: dot("#D92D20")}).setLngLat(p).addTo(map); }
    if (v) { const p=[v.lng,v.lat]; pts.push(p);
      if (carMarker) carMarker.setLngLat(p); else carMarker = new maplibregl.Marker({element: dot("#34D399")}).setLngLat(p).addTo(map); }
    if (pts.length && !fitted) { fitted = true; map.jumpTo({center: pts[pts.length-1], zoom: 15}); }
  } catch (e) { document.getElementById("s").textContent = "Reconnecting..."; }
}
tick(); setInterval(tick, 5000);
</script></body></html>"""


@router.get("/t/{alert_id}", response_class=HTMLResponse)
async def tracking_page(alert_id: str) -> HTMLResponse:
    if not _ID.match(alert_id):  # the id goes into the page, so only plain id characters are accepted
        return HTMLResponse("<h1>Link not valid</h1>", status_code=404)
    style = get_settings().map_style_url or DEFAULT_STYLE
    return HTMLResponse(_PAGE.replace("__ID__", alert_id).replace("__STYLE__", style),
                        headers={"Cache-Control": "no-store", "Referrer-Policy": "no-referrer"})
